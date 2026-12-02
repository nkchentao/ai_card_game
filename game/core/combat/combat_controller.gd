class_name CombatController
extends RefCounted

## 纯逻辑战斗引擎主控（Phase 2.0）：
## 全面委托 ECA 四层规则引擎（RuleEngine + ActionExecutor + ConditionEvaluator + ValueResolver），零卡牌硬编码！
signal events_emitted(events: Array)

var state: CombatState = CombatState.new()
var card_db: CardDatabase = null
var enemy_db: EnemyDatabase = null
var rule_engine: RuleEngine = RuleEngine.new()
var rng: SeededRNG = SeededRNG.new(12345)

var _enemy_defs: Dictionary = {}
var _next_card_uid: int = 1


func _init(p_card_db: CardDatabase, p_enemy_db: EnemyDatabase) -> void:
	card_db = p_card_db
	enemy_db = p_enemy_db


func start_combat(deck_ids: Array[String], enemy_ids: Array[String], seed_value: int = 12345, hero_title: String = "无名旅者") -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	rng = SeededRNG.new(seed_value)
	_next_card_uid = 1
	_enemy_defs.clear()
	rule_engine.clear()

	state = CombatState.new()
	state.turn_number = 0
	state.max_energy = 3
	state.energy = 3

	var hero := UnitState.new()
	hero.id = "player"
	hero.name = hero_title
	hero.is_player = true
	hero.max_hp = 80
	hero.hp = 80
	hero.block = 0
	hero.portrait_path = "res://assets/art/hero_wanderer_body.jpg"
	state.player = hero

	for i in range(enemy_ids.size()):
		var eid: String = enemy_ids[i]
		var edef: EnemyDefinition = enemy_db.get_enemy(eid)
		if edef == null:
			continue
		var enemy := UnitState.new()
		enemy.id = "%s_%d" % [eid, i]
		enemy.name = edef.name
		enemy.is_player = false
		enemy.max_hp = edef.max_hp
		enemy.hp = edef.max_hp
		enemy.block = 0
		enemy.portrait_path = edef.portrait_path
		enemy.enemy_action_index = 0
		enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, 0, rng)
		state.enemies.append(enemy)
		_enemy_defs[enemy.id] = edef

	# 构建抽牌堆（支持 "card_id+" 升级后缀与固有牌置顶）
	var innate_cards: Array[CardInstance] = []
	var normal_cards: Array[CardInstance] = []
	for raw_cid in deck_ids:
		var is_upg: bool = raw_cid.ends_with("+")
		var clean_cid: String = raw_cid.substr(0, raw_cid.length() - 1) if is_upg else raw_cid
		var cdef: CardDefinition = card_db.get_card(clean_cid)
		if cdef != null:
			var inst := CardInstance.new(_next_card_uid, cdef, is_upg)
			_next_card_uid += 1
			if inst.is_innate():
				innate_cards.append(inst)
			else:
				normal_cards.append(inst)
	rng.shuffle_array(normal_cards)
	state.draw_pile.append_array(normal_cards)
	state.draw_pile.append_array(innate_cards)

	events.append({
		"type": "combat_started",
		"hero_name": hero.name,
		"deck_size": state.draw_pile.size()
	})

	_begin_player_turn(events)
	events_emitted.emit(events)
	return events


func can_play_card(card_uid: int) -> bool:
	if state.phase != CombatState.Phase.PLAYER_TURN:
		return false
	var card: CardInstance = state.find_hand_card(card_uid)
	if card == null:
		return false
	var eff_cost: int = card.get_effective_cost(state)
	if not card.definition.is_x_cost and eff_cost > state.energy:
		return false
	if card.definition.needs_enemy_target() and state.get_primary_enemy() == null:
		return false
	if not card.definition.play_conditions.is_empty():
		var ctx: Dictionary = {"card": card, "target_enemy": state.get_primary_enemy()}
		if not ConditionEvaluator.evaluate_all(card.definition.play_conditions, state, ctx):
			return false
	return true


func play_card(card_uid: int, target_enemy_index: int = 0) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not can_play_card(card_uid):
		return events

	var card: CardInstance = state.find_hand_card(card_uid)
	var target_enemy: UnitState = _resolve_target_enemy(target_enemy_index)
	if card.definition.needs_enemy_target() and (target_enemy == null or not target_enemy.is_alive()):
		return events

	var x_paid: int = 0
	var cost: int = 0
	if card.definition.is_x_cost:
		x_paid = state.energy
		cost = state.energy
		state.energy = 0
	else:
		cost = card.get_effective_cost(state)
		# 若消耗了“下一张攻击牌免费”状态，在此扣减 1 层
		if card.definition.type == "attack" and not card.free_this_turn and state.player.get_status("next_attack_free") > 0:
			state.player.add_status("next_attack_free", -1)
		state.energy = maxi(0, state.energy - cost)

	state.hand.erase(card)
	_execute_card_play_pipeline(card, target_enemy, cost, x_paid, false, events)
	_check_combat_end(events)
	events_emitted.emit(events)
	return events


func play_card_free_from_hand(card: CardInstance, events: Array[Dictionary], force_exhaust: bool = false) -> void:
	if card == null or state.is_combat_over():
		return
	state.hand.erase(card)
	var target_enemy: UnitState = _pick_random_alive_enemy()
	_execute_card_play_pipeline(card, target_enemy, 0, state.energy if card.definition.is_x_cost else 0, force_exhaust, events)


func play_top_draw_card(force_exhaust: bool, events: Array[Dictionary]) -> void:
	var top: CardInstance = _pop_top_draw_card(events)
	if top == null or state.is_combat_over():
		return
	var target_enemy: UnitState = _pick_random_alive_enemy()
	_execute_card_play_pipeline(top, target_enemy, 0, state.energy if top.definition.is_x_cost else 0, force_exhaust, events)


func submit_hand_selection(selected_card_uid: int) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
		return events
	var pending: Dictionary = state.pending_hand_choice
	var selected: CardInstance = state.find_hand_card(selected_card_uid)
	if selected == null:
		return events

	var choice_kind: String = str(pending.get("choice_kind", "exhaust"))
	var source_card: CardInstance = pending.get("source_card", null)
	var remaining_actions: Array = pending.get("remaining_actions", [])
	var ctx: Dictionary = pending.get("ctx", {})

	state.pending_hand_choice.clear()
	state.phase = CombatState.Phase.PLAYER_TURN

	if choice_kind == "upgrade":
		selected.upgrade_in_combat()
		events.append({
			"type": "card_upgraded",
			"card_uid": selected.uid,
			"card_name": selected.get_display_name()
		})
	else:
		exhaust_card_from_hand(selected, "hand_choice", events)
		ctx["last_exhausted_count"] = 1

	if not remaining_actions.is_empty():
		ActionExecutor.execute_actions(remaining_actions, self, ctx, events)

	if source_card != null and state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
		_finalize_played_card_destination(source_card, false, events)

	_check_combat_end(events)
	events_emitted.emit(events)
	return events


func end_player_turn() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if state.phase != CombatState.Phase.PLAYER_TURN:
		return events

	events.append({"type": "player_turn_ended", "turn": state.turn_number})

	# 1. 回合结束前触发通用规则（惊逃随机打手牌攻击等）
	dispatch_trigger("on_turn_end", {"turn": state.turn_number}, events)

	# 2. 覆甲（Plating）在回合结束时提供护甲
	var plating: int = state.player.get_status("plating")
	if plating > 0 and not state.is_combat_over():
		state.player.block += plating
		events.append({
			"type": "block_gained",
			"unit_id": state.player.id,
			"amount": plating,
			"total_block": state.player.block
		})

	# 3. 消耗堆中携带回合末被动规则的卡牌（如彼岸咆哮）
	_trigger_exhaust_pile_end_turn_passives(events)

	if _check_combat_end(events):
		events_emitted.emit(events)
		return events

	# 4. 剩余手牌处理（虚无牌消耗，其余进弃牌堆，清除本回合临时免费标记）
	while not state.hand.is_empty():
		var c: CardInstance = state.hand.pop_back()
		c.free_this_turn = false
		if c.is_ethereal():
			_move_card_to_exhaust(c, "ethereal", events)
		else:
			state.discard_pile.append(c)

	# 5. 玩家回合结束状态与单回合规则衰减
	var player_decayed: Dictionary = state.player.decrement_end_of_turn_statuses()
	for sid in player_decayed.keys():
		events.append({
			"type": "status_changed",
			"unit_id": state.player.id,
			"status": str(sid),
			"value": int(player_decayed[sid])
		})
	rule_engine.on_turn_ended()

	# 6. 敌人回合
	state.phase = CombatState.Phase.ENEMY_TURN
	_run_enemy_turn(events)

	if not _check_combat_end(events):
		_begin_player_turn(events)

	events_emitted.emit(events)
	return events


func preview_card_description(card: CardInstance, target_enemy_index: int = 0) -> String:
	var enemy: UnitState = _resolve_target_enemy(target_enemy_index)
	return DamageCalculator.format_card_description(card.definition, state.player, enemy, state, card)


# === 供 ActionExecutor & RuleEngine 调用的标准化内核原语 ===

func dispatch_trigger(trigger_name: String, payload: Dictionary, events: Array[Dictionary]) -> void:
	rule_engine.dispatch(trigger_name, payload, self, events)


func apply_attack_damage(attacker: UnitState, defender: UnitState, amount: int, events: Array[Dictionary]) -> void:
	var blocked: int = mini(defender.block, amount)
	defender.block -= blocked
	var hp_damage: int = amount - blocked
	defender.hp = maxi(0, defender.hp - hp_damage)
	events.append({
		"type": "damage_dealt",
		"source_id": attacker.id,
		"target_id": defender.id,
		"raw_amount": amount,
		"blocked": blocked,
		"hp_damage": hp_damage,
		"target_hp": defender.hp,
		"target_block": defender.block
	})

	if defender.is_player:
		if hp_damage > 0:
			state.hp_loss_count_turn += 1
			state.hp_loss_count_combat += 1
			dispatch_trigger("on_hp_lost", {
				"amount": hp_damage,
				"from_card": false,
				"is_player_turn": state.phase == CombatState.Phase.PLAYER_TURN
			}, events)
		# 触发玩家受击规则（如火焰屏障反伤）
		dispatch_trigger("on_attacked", {
			"attacker_id": attacker.id,
			"raw_amount": amount,
			"hp_damage": hp_damage
		}, events)


func apply_direct_hp_loss(unit: UnitState, amount: int, from_card: bool, events: Array[Dictionary]) -> void:
	if amount <= 0 or not unit.is_alive():
		return
	unit.hp = maxi(0, unit.hp - amount)
	events.append({
		"type": "hp_lost",
		"unit_id": unit.id,
		"amount": amount,
		"from_card": from_card,
		"unit_hp": unit.hp
	})

	if unit.is_player and unit.is_alive():
		state.hp_loss_count_turn += 1
		state.hp_loss_count_combat += 1
		# 通过通用 ECA 规则总线派发失血事件（撕裂/狱火等全由配置驱动，零硬编码！）
		dispatch_trigger("on_hp_lost", {
			"amount": amount,
			"from_card": from_card,
			"is_player_turn": state.phase == CombatState.Phase.PLAYER_TURN or state.phase == CombatState.Phase.PENDING_HAND_CHOICE
		}, events)


func apply_status_to_unit(unit: UnitState, status_id: String, delta: int, trigger_tag: String, events: Array[Dictionary]) -> void:
	if unit == null or not unit.is_alive() or delta == 0:
		return

	# 特殊语义：本回合降低敌人力量（如凌虐）需同时记录回合末恢复量
	if status_id == "temp_strength_down":
		var next_s: int = unit.add_status("strength", -delta)
		unit.add_status("enemy_temp_strength_down", delta)
		events.append({
			"type": "status_changed",
			"unit_id": unit.id,
			"status": "strength",
			"delta": -delta,
			"value": next_s,
			"trigger": trigger_tag
		})
		return

	# 特殊语义：本回合临时力量（如预备打击）立即加力量并记入回合末扣除
	if status_id == "temp_strength":
		var next_s: int = unit.add_status("strength", delta)
		unit.add_status("temp_strength", delta)
		events.append({
			"type": "status_changed",
			"unit_id": unit.id,
			"status": "strength",
			"delta": delta,
			"value": next_s,
			"trigger": trigger_tag
		})
		return

	var new_val: int = unit.add_status(status_id, delta)
	events.append({
		"type": "status_changed",
		"unit_id": unit.id,
		"status": status_id,
		"delta": delta,
		"value": new_val,
		"trigger": trigger_tag
	})

	# 派发通用 on_status_applied 事件（例如凶恶：怪物得易伤 -> 抽牌，或任意配置动作！）
	if delta > 0:
		dispatch_trigger("on_status_applied", {
			"unit_id": unit.id,
			"target_side": "player" if unit.is_player else "enemy",
			"status": status_id,
			"amount": delta,
			"value": new_val
		}, events)


func draw_cards(count: int, events: Array[Dictionary]) -> void:
	for _i in range(count):
		if draw_single_card(events) == null:
			break


func draw_single_card(events: Array[Dictionary]) -> CardInstance:
	if state.player.get_status("no_draw") > 0:
		return null
	if state.hand.size() >= CombatState.MAX_HAND_SIZE:
		return null
	var drawn: CardInstance = _pop_top_draw_card(events)
	if drawn == null:
		return null
	state.hand.append(drawn)
	events.append({
		"type": "card_drawn",
		"card_id": drawn.definition.id,
		"card_name": drawn.get_display_name(),
		"card_uid": drawn.uid
	})
	# 派发抽牌触发（如地狱狂徒抽到含“打击”牌自动打出）
	dispatch_trigger("on_card_drawn", {
		"card_id": drawn.definition.id,
		"card_uid": drawn.uid,
		"card_type": drawn.definition.type,
		"card_name": drawn.definition.name,
		"card_instance": drawn
	}, events)
	return drawn


func exhaust_card_from_hand(card: CardInstance, reason: String, events: Array[Dictionary]) -> void:
	if card == null:
		return
	state.hand.erase(card)
	_move_card_to_exhaust(card, reason, events)


func create_card_into_pile(def: CardDefinition, pile: String, free_this_turn: bool, events: Array[Dictionary], is_upgraded: bool = false) -> CardInstance:
	var inst := CardInstance.new(_next_card_uid, def, is_upgraded)
	_next_card_uid += 1
	inst.free_this_turn = free_this_turn
	match pile:
		"hand":
			if state.hand.size() < CombatState.MAX_HAND_SIZE:
				state.hand.append(inst)
				events.append({"type": "card_drawn", "card_id": def.id, "card_name": inst.get_display_name(), "card_uid": inst.uid})
			else:
				state.discard_pile.append(inst)
		"draw":
			state.draw_pile.append(inst)
		_:
			state.discard_pile.append(inst)
	return inst


func pick_random_card_def(card_type_filter: String = "any") -> CardDefinition:
	var pool: Array[CardDefinition] = card_db.get_all_cards(false) if card_type_filter == "any" else card_db.get_cards_by_type(card_type_filter, false)
	if pool.is_empty():
		return null
	return pool[rng.randi_range(0, pool.size() - 1)]


# === 内部流程辅助 ===

func _execute_card_play_pipeline(
		card: CardInstance,
		target_enemy: UnitState,
		cost: int,
		x_paid: int,
		force_exhaust: bool,
		events: Array[Dictionary]
	) -> void:
	if card.definition.type == "attack":
		state.attacks_played_this_turn += 1
	elif card.definition.type == "skill":
		state.skills_played_this_turn += 1

	events.append({
		"type": "card_played",
		"card_id": card.definition.id,
		"card_name": card.get_display_name(),
		"card_uid": card.uid,
		"card_type": card.definition.type,
		"card_target": card.definition.target,
		"vfx_preset": card.definition.vfx_preset,
		"cost": cost,
		"energy_left": state.energy
	})

	var ctx: Dictionary = {
		"card": card,
		"target_enemy": target_enemy,
		"x_paid": x_paid
	}
	var suspended: bool = ActionExecutor.execute_actions(card.get_active_effects(), self, ctx, events)

	# 派发通用 on_card_played 事件（支持狂怒、杂耍、连环拳等纯配置规则！）
	if not state.is_combat_over():
		var type_cnt: int = state.attacks_played_this_turn if card.definition.type == "attack" else state.skills_played_this_turn
		dispatch_trigger("on_card_played", {
			"card_id": card.definition.id,
			"card_uid": card.uid,
			"card_type": card.definition.type,
			"card_name": card.definition.name,
			"turn_type_count": type_cnt,
			"card_instance": card,
			"x_paid": x_paid,
			"is_repeat": false
		}, events)

	if not suspended:
		var corrupt_exhaust: bool = (card.definition.type == "skill" and state.player.get_status("corruption") > 0)
		_finalize_played_card_destination(card, force_exhaust or corrupt_exhaust, events)


func _begin_player_turn(events: Array[Dictionary]) -> void:
	state.turn_number += 1
	state.phase = CombatState.Phase.PLAYER_TURN
	state.reset_turn_counters()
	rule_engine.on_turn_started()

	# 壁垒（Barricade）生效时护甲不消失；覆盖敌人回合的巨像状态在下回合开始清理
	if state.player.get_status("barricade") <= 0:
		state.player.block = 0
	if state.player.get_status("colossus") > 0:
		state.player.set_status("colossus", 0)

	# 覆甲（Plating）在回合开始时减少 1 层
	if state.player.get_status("plating") > 0:
		var next_p: int = state.player.add_status("plating", -1)
		events.append({
			"type": "status_changed",
			"unit_id": state.player.id,
			"status": "plating",
			"delta": -1,
			"value": next_p
		})

	state.energy = state.max_energy
	events.append({
		"type": "turn_started",
		"turn": state.turn_number,
		"energy": state.energy
	})

	# 回合开始通用触发（恶魔形态、绯红披风、狱火、薪火之源、好勇斗狠等）
	dispatch_trigger("on_turn_start", {"turn": state.turn_number}, events)
	if not state.is_combat_over():
		draw_cards(CombatState.DEFAULT_HAND_DRAW, events)


func _finalize_played_card_destination(card: CardInstance, force_exhaust: bool, events: Array[Dictionary]) -> void:
	card.free_this_turn = false
	if card.definition.type == "power":
		state.active_powers.append(card.definition)
		events.append({
			"type": "power_activated",
			"card_id": card.definition.id,
			"card_name": card.get_display_name()
		})
	elif force_exhaust or card.is_exhaust_self():
		_move_card_to_exhaust(card, "exhaust_self", events)
	else:
		state.discard_pile.append(card)


func _move_card_to_exhaust(card: CardInstance, reason: String, events: Array[Dictionary]) -> void:
	state.exhaust_pile.append(card)
	state.exhaust_count_turn += 1
	events.append({
		"type": "card_exhausted",
		"card_id": card.definition.id,
		"card_name": card.get_display_name(),
		"card_uid": card.uid,
		"reason": reason
	})

	# 触发卡牌自身的 on_self_exhausted 被动配置（如战鼓被消耗回 2/3 费）
	for pr in card.get_active_passive_rules():
		if str(pr.get("trigger", "")) == "on_self_exhausted":
			var pctx: Dictionary = {"card": card, "source_card_uid": card.uid, "target_enemy": state.get_primary_enemy()}
			if ConditionEvaluator.evaluate_all(pr.get("conditions", []), state, pctx):
				ActionExecutor.execute_actions(pr.get("actions", []), self, pctx, events)

	# 派发全局消耗触发（黑暗之拥、无惧疼痛等）
	dispatch_trigger("on_card_exhausted", {
		"card_id": card.definition.id,
		"card_uid": card.uid,
		"card_type": card.definition.type,
		"reason": reason
	}, events)


func _trigger_exhaust_pile_end_turn_passives(events: Array[Dictionary]) -> void:
	var snapshot: Array[CardInstance] = state.exhaust_pile.duplicate()
	for c in snapshot:
		if state.is_combat_over():
			break
		for pr in c.get_active_passive_rules():
			if str(pr.get("trigger", "")) == "on_turn_end_in_exhaust":
				var pctx: Dictionary = {"card": c, "target_enemy": state.get_primary_enemy()}
				if ConditionEvaluator.evaluate_all(pr.get("conditions", []), state, pctx):
					ActionExecutor.execute_actions(c.get_active_effects(), self, pctx, events)


func _pop_top_draw_card(events: Array[Dictionary]) -> CardInstance:
	if state.draw_pile.is_empty():
		if state.discard_pile.is_empty():
			return null
		while not state.discard_pile.is_empty():
			state.draw_pile.append(state.discard_pile.pop_back())
		rng.shuffle_array(state.draw_pile)
		events.append({"type": "deck_reshuffled", "draw_pile_size": state.draw_pile.size()})
	return state.draw_pile.pop_back()


func _run_enemy_turn(events: Array[Dictionary]) -> void:
	for enemy in state.enemies:
		if not enemy.is_alive() or not state.player.is_alive():
			continue
		enemy.block = 0
		var intent: Dictionary = enemy.current_intent
		events.append({
			"type": "enemy_action_started",
			"enemy_id": enemy.id,
			"enemy_name": enemy.name,
			"move_name": str(intent.get("name", "行动"))
		})
		var actions: Variant = intent.get("actions", [])
		if actions is Array:
			for act in actions:
				if not state.player.is_alive() or not enemy.is_alive() or not (act is Dictionary):
					break
				var atype: String = str(act.get("type", ""))
				match atype:
					"damage":
						var base_dmg: int = int(act.get("amount", 0))
						var final_dmg: int = DamageCalculator.calculate_attack_damage(base_dmg, enemy, state.player)
						apply_attack_damage(enemy, state.player, final_dmg, events)
					"block":
						var blk: int = int(act.get("amount", 0))
						enemy.block += blk
						events.append({
							"type": "block_gained",
							"unit_id": enemy.id,
							"amount": blk,
							"total_block": enemy.block
						})
					"apply_status":
						var sid: String = str(act.get("status", ""))
						var amt: int = int(act.get("amount", 0))
						var target_unit: UnitState = enemy if str(act.get("target", "self")) == "self" else state.player
						apply_status_to_unit(target_unit, sid, amt, "enemy_action", events)

		var decayed: Dictionary = enemy.decrement_end_of_turn_statuses()
		for sid in decayed.keys():
			events.append({
				"type": "status_changed",
				"unit_id": enemy.id,
				"status": str(sid),
				"value": int(decayed[sid])
			})

		if enemy.is_alive() and _enemy_defs.has(enemy.id):
			enemy.enemy_action_index += 1
			var edef: EnemyDefinition = _enemy_defs[enemy.id]
			enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, enemy.enemy_action_index, rng)
			events.append({
				"type": "enemy_intent_updated",
				"enemy_id": enemy.id,
				"move_name": str(enemy.current_intent.get("name", ""))
			})


func _resolve_target_enemy(target_enemy_index: int) -> UnitState:
	if target_enemy_index >= 0 and target_enemy_index < state.enemies.size():
		var candidate: UnitState = state.enemies[target_enemy_index]
		if candidate.is_alive():
			return candidate
	return state.get_primary_enemy()


func _pick_random_alive_enemy() -> UnitState:
	var alive: Array[UnitState] = []
	for e in state.enemies:
		if e.is_alive():
			alive.append(e)
	if alive.is_empty():
		return null
	return alive[rng.randi_range(0, alive.size() - 1)]


func _check_combat_end(events: Array[Dictionary]) -> bool:
	if state.is_combat_over():
		return true
	if state.player != null and not state.player.is_alive():
		state.phase = CombatState.Phase.DEFEAT
		state.pending_hand_choice.clear()
		events.append({"type": "combat_ended", "result": "defeat"})
		return true
	var any_enemy_alive: bool = false
	for e in state.enemies:
		if e.is_alive():
			any_enemy_alive = true
			break
	if not any_enemy_alive:
		state.phase = CombatState.Phase.VICTORY
		state.pending_hand_choice.clear()
		events.append({"type": "combat_ended", "result": "victory"})
		return true
	return false
