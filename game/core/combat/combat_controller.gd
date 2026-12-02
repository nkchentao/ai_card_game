class_name CombatController
extends RefCounted

## 纯逻辑战斗引擎主控制器（零 UI/Timer 依赖，100% 支持云端无头自动化测试）。
signal events_emitted(events: Array)

var state: CombatState = CombatState.new()
var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _enemy_defs: Dictionary = {} # enemy_unit_id -> EnemyDefinition
var _rng: SeededRNG = SeededRNG.new(12345)
var _next_card_uid: int = 1


func _init(card_db: CardDatabase, enemy_db: EnemyDatabase) -> void:
	_card_db = card_db
	_enemy_db = enemy_db


func start_combat(deck_ids: Array[String], enemy_ids: Array[String], seed_value: int = 12345, hero_title: String = "无名旅者") -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	_rng = SeededRNG.new(seed_value)
	_next_card_uid = 1
	_enemy_defs.clear()

	state = CombatState.new()
	state.turn_number = 0
	state.max_energy = 3
	state.energy = 3

	# 初始化开放起步英雄
	var hero := UnitState.new()
	hero.id = "player"
	hero.name = hero_title
	hero.is_player = true
	hero.max_hp = 80
	hero.hp = 80
	hero.block = 0
	hero.portrait_path = "res://assets/art/hero_wanderer.jpg"
	state.player = hero

	# 初始化关卡敌人
	for i in range(enemy_ids.size()):
		var eid: String = enemy_ids[i]
		var edef: EnemyDefinition = _enemy_db.get_enemy(eid)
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
		enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, 0, _rng)
		state.enemies.append(enemy)
		_enemy_defs[enemy.id] = edef

	# 构建初始抽牌堆并确定性洗牌
	for cid in deck_ids:
		var cdef: CardDefinition = _card_db.get_card(cid)
		if cdef != null:
			state.draw_pile.append(CardInstance.new(_next_card_uid, cdef))
			_next_card_uid += 1
	_rng.shuffle_array(state.draw_pile)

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
	if card.get_effective_cost() > state.energy:
		return false
	if card.definition.target == "enemy" and state.get_primary_enemy() == null:
		return false
	return true


func play_card(card_uid: int, target_enemy_index: int = 0) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not can_play_card(card_uid):
		return events

	var card: CardInstance = state.find_hand_card(card_uid)
	var target_enemy: UnitState = _resolve_target_enemy(target_enemy_index)
	if card.definition.target == "enemy" and (target_enemy == null or not target_enemy.is_alive()):
		return events

	# 扣费并从手牌移出进入解析
	var cost: int = card.get_effective_cost()
	state.energy -= cost
	state.hand.erase(card)

	events.append({
		"type": "card_played",
		"card_id": card.definition.id,
		"card_name": card.definition.name,
		"card_uid": card.uid,
		"cost": cost,
		"energy_left": state.energy
	})

	var suspended: bool = _execute_card_effects(card, target_enemy, events)
	if not suspended:
		_finalize_played_card_destination(card, events)

	_check_combat_end(events)
	events_emitted.emit(events)
	return events


func submit_hand_selection(selected_card_uid: int) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
		return events
	var ctx: Dictionary = state.pending_hand_choice
	var selected: CardInstance = state.find_hand_card(selected_card_uid)
	if selected == null:
		return events

	# 消耗被选中的手牌
	state.hand.erase(selected)
	state.exhaust_pile.append(selected)
	events.append({
		"type": "card_exhausted",
		"card_id": selected.definition.id,
		"card_name": selected.definition.name,
		"card_uid": selected.uid,
		"reason": "hand_choice"
	})

	var draw_count: int = int(ctx.get("draw_count", 0))
	var source_card: CardInstance = ctx.get("source_card", null)
	state.pending_hand_choice.clear()
	state.phase = CombatState.Phase.PLAYER_TURN

	if draw_count > 0:
		_draw_cards(draw_count, events)

	if source_card != null:
		_finalize_played_card_destination(source_card, events)

	_check_combat_end(events)
	events_emitted.emit(events)
	return events


func end_player_turn() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if state.phase != CombatState.Phase.PLAYER_TURN:
		return events

	events.append({"type": "player_turn_ended", "turn": state.turn_number})

	# 剩余手牌全部进入弃牌堆
	while not state.hand.is_empty():
		var c: CardInstance = state.hand.pop_back()
		state.discard_pile.append(c)

	# 玩家回合结束状态衰减
	var player_decayed: Dictionary = state.player.decrement_end_of_turn_statuses()
	for sid in player_decayed.keys():
		events.append({
			"type": "status_changed",
			"unit_id": state.player.id,
			"status": str(sid),
			"value": int(player_decayed[sid])
		})

	# 执行敌人回合
	state.phase = CombatState.Phase.ENEMY_TURN
	_run_enemy_turn(events)

	if not _check_combat_end(events):
		_begin_player_turn(events)

	events_emitted.emit(events)
	return events


func preview_card_description(card: CardInstance, target_enemy_index: int = 0) -> String:
	var enemy: UnitState = _resolve_target_enemy(target_enemy_index)
	return DamageCalculator.format_card_description(card.definition, state.player, enemy)


func _begin_player_turn(events: Array[Dictionary]) -> void:
	state.turn_number += 1
	state.phase = CombatState.Phase.PLAYER_TURN
	state.player.block = 0
	state.energy = state.max_energy

	events.append({
		"type": "turn_started",
		"turn": state.turn_number,
		"energy": state.energy
	})
	_draw_cards(CombatState.DEFAULT_HAND_DRAW, events)


func _execute_card_effects(card: CardInstance, target_enemy: UnitState, events: Array[Dictionary]) -> bool:
	for eff in card.definition.effects:
		if _is_victory_or_defeat_reached():
			return false
		var etype: String = str(eff.get("type", ""))
		match etype:
			"damage":
				var base_dmg: int = int(eff.get("amount", 0))
				if target_enemy != null and target_enemy.is_alive():
					var final_dmg: int = DamageCalculator.calculate_attack_damage(base_dmg, state.player, target_enemy)
					_apply_attack_damage(state.player, target_enemy, final_dmg, events)
			"block":
				var blk: int = DamageCalculator.calculate_block_gain(int(eff.get("amount", 0)), state.player)
				state.player.block += blk
				events.append({
					"type": "block_gained",
					"unit_id": state.player.id,
					"amount": blk,
					"total_block": state.player.block
				})
			"apply_status":
				var status_id: String = str(eff.get("status", ""))
				var amt: int = int(eff.get("amount", 0))
				var target_unit: UnitState = state.player if str(eff.get("target", "self")) == "self" else target_enemy
				if target_unit != null and target_unit.is_alive():
					var new_val: int = target_unit.add_status(status_id, amt)
					events.append({
						"type": "status_changed",
						"unit_id": target_unit.id,
						"status": status_id,
						"delta": amt,
						"value": new_val
					})
			"lose_hp":
				var loss: int = maxi(0, int(eff.get("amount", 0)))
				_apply_direct_hp_loss(state.player, loss, true, events)
			"gain_energy":
				var gain: int = int(eff.get("amount", 0))
				state.energy += gain
				events.append({
					"type": "energy_changed",
					"delta": gain,
					"energy": state.energy
				})
			"draw":
				var cnt: int = int(eff.get("amount", 0))
				_draw_cards(cnt, events)
			"multiply_status":
				var status_id: String = str(eff.get("status", ""))
				var factor: int = int(eff.get("factor", 2))
				var target_unit: UnitState = state.player if str(eff.get("target", "self")) == "self" else target_enemy
				if target_unit != null and target_unit.is_alive():
					var cur_val: int = target_unit.get_status(status_id)
					if cur_val > 0 and factor > 1:
						var next_val: int = cur_val * factor
						target_unit.set_status(status_id, next_val)
						events.append({
							"type": "status_changed",
							"unit_id": target_unit.id,
							"status": status_id,
							"delta": next_val - cur_val,
							"value": next_val
						})
			"exhaust_hand_and_draw":
				var draw_cnt: int = int(eff.get("draw_count", 2))
				if state.hand.is_empty():
					# 手牌已空，跳过消耗直接抽牌
					_draw_cards(draw_cnt, events)
				else:
					# 挂起等待玩家/测试选择要消耗的 1 张手牌
					state.phase = CombatState.Phase.PENDING_HAND_CHOICE
					state.pending_hand_choice = {
						"source_card": card,
						"exhaust_count": int(eff.get("exhaust_count", 1)),
						"draw_count": draw_cnt,
						"prompt": "请选择 1 张手牌进行消耗（随后抽 %d 张牌）" % draw_cnt
					}
					events.append({
						"type": "hand_choice_required",
						"source_card_name": card.definition.name,
						"draw_count": draw_cnt
					})
					return true
	return false


func _finalize_played_card_destination(card: CardInstance, events: Array[Dictionary]) -> void:
	if card.definition.type == "power":
		state.active_powers.append(card.definition)
		events.append({
			"type": "power_activated",
			"card_id": card.definition.id,
			"card_name": card.definition.name
		})
	elif card.definition.exhaust_self:
		state.exhaust_pile.append(card)
		events.append({
			"type": "card_exhausted",
			"card_id": card.definition.id,
			"card_name": card.definition.name,
			"card_uid": card.uid,
			"reason": "exhaust_self"
		})
	else:
		state.discard_pile.append(card)


func _apply_attack_damage(attacker: UnitState, defender: UnitState, amount: int, events: Array[Dictionary]) -> void:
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


func _apply_direct_hp_loss(unit: UnitState, amount: int, from_card: bool, events: Array[Dictionary]) -> void:
	if amount <= 0 or not unit.is_alive():
		return
	# 直接失去生命无视护甲与易伤
	unit.hp = maxi(0, unit.hp - amount)
	events.append({
		"type": "hp_lost",
		"unit_id": unit.id,
		"amount": amount,
		"from_card": from_card,
		"unit_hp": unit.hp
	})

	# 触发【撕裂（Rupture）】联动：因卡牌失去生命时叠加力量
	if from_card and unit.is_alive():
		var rupture_stacks: int = unit.get_status("rupture")
		if rupture_stacks > 0:
			var next_str: int = unit.add_status("strength", rupture_stacks)
			events.append({
				"type": "status_changed",
				"unit_id": unit.id,
				"status": "strength",
				"delta": rupture_stacks,
				"value": next_str,
				"trigger": "rupture"
			})


func _draw_cards(count: int, events: Array[Dictionary]) -> void:
	for _i in range(count):
		if state.hand.size() >= CombatState.MAX_HAND_SIZE:
			break
		if state.draw_pile.is_empty():
			if state.discard_pile.is_empty():
				break
			while not state.discard_pile.is_empty():
				state.draw_pile.append(state.discard_pile.pop_back())
			_rng.shuffle_array(state.draw_pile)
			events.append({"type": "deck_reshuffled", "draw_pile_size": state.draw_pile.size()})

		var drawn: CardInstance = state.draw_pile.pop_back()
		state.hand.append(drawn)
		events.append({
			"type": "card_drawn",
			"card_id": drawn.definition.id,
			"card_name": drawn.definition.name,
			"card_uid": drawn.uid
		})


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
				if not state.player.is_alive() or not (act is Dictionary):
					break
				var atype: String = str(act.get("type", ""))
				match atype:
					"damage":
						var base_dmg: int = int(act.get("amount", 0))
						var final_dmg: int = DamageCalculator.calculate_attack_damage(base_dmg, enemy, state.player)
						_apply_attack_damage(enemy, state.player, final_dmg, events)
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
						var next_val: int = target_unit.add_status(sid, amt)
						events.append({
							"type": "status_changed",
							"unit_id": target_unit.id,
							"status": sid,
							"delta": amt,
							"value": next_val
						})

		# 敌人回合结束状态衰减
		var decayed: Dictionary = enemy.decrement_end_of_turn_statuses()
		for sid in decayed.keys():
			events.append({
				"type": "status_changed",
				"unit_id": enemy.id,
				"status": str(sid),
				"value": int(decayed[sid])
			})

		# 为敌人抽取下回合明牌意图
		if enemy.is_alive() and _enemy_defs.has(enemy.id):
			enemy.enemy_action_index += 1
			var edef: EnemyDefinition = _enemy_defs[enemy.id]
			enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, enemy.enemy_action_index, _rng)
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


func _is_victory_or_defeat_reached() -> bool:
	if state.player != null and not state.player.is_alive():
		return true
	var any_enemy_alive: bool = false
	for e in state.enemies:
		if e.is_alive():
			any_enemy_alive = true
			break
	return not any_enemy_alive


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
