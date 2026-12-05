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
var _synced_rule_status_keys: Dictionary = {}
var _next_card_uid: int = 1
var _is_initial_turn_draw: bool = false


func _init(p_card_db: CardDatabase, p_enemy_db: EnemyDatabase) -> void:
	card_db = p_card_db
	enemy_db = p_enemy_db


func start_combat(
		deck_ids: Array[String],
		enemy_ids: Array[String],
		seed_value: int = 12345,
		hero_title: String = "无名旅者",
		difficulty_level: int = 3,
		initial_hp: int = -1,
		initial_max_hp: int = -1,
		run_bonuses: Dictionary = {}
	) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	rng = SeededRNG.new(seed_value)
	_next_card_uid = 1
	_enemy_defs.clear()
	_synced_rule_status_keys.clear()
	rule_engine.clear()

	var diff_cfg: Dictionary = enemy_db.get_difficulty_config(difficulty_level) if enemy_db != null else {"level": 3, "hp_mult": 1.0, "atk_mult": 1.0}
	var hp_mult: float = float(diff_cfg.get("hp_mult", 1.0))
	var atk_mult: float = float(diff_cfg.get("atk_mult", 1.0))

	state = CombatState.new()
	state.turn_number = 0
	state.max_energy = maxi(3, int(run_bonuses.get("max_energy", 3)))
	state.energy = state.max_energy
	var draw_override: int = int(run_bonuses.get("base_turn_draw_override", 0))
	if draw_override > 0:
		state.base_turn_draw = draw_override
	else:
		state.base_turn_draw = CombatState.DEFAULT_HAND_DRAW + maxi(0, int(run_bonuses.get("bonus_draw", 0)))

	var hero := UnitState.new()
	hero.id = "player"
	hero.name = hero_title
	hero.is_player = true
	hero.max_hp = initial_max_hp if initial_max_hp > 0 else 80
	hero.hp = clampi(initial_hp, 1, hero.max_hp) if initial_hp > 0 else hero.max_hp
	hero.block = 0
	hero.portrait_path = "res://assets/art/hero_wanderer_body.jpg"
	var start_str: int = int(run_bonuses.get("start_strength", 0))
	if start_str != 0:
		hero.set_status("strength", start_str)
	var start_dex: int = int(run_bonuses.get("start_dexterity", 0))
	if start_dex != 0:
		hero.set_status("dexterity", start_dex)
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
		enemy.hp_scale = hp_mult
		enemy.attack_scale = atk_mult
		enemy.max_hp = maxi(1, int(round(float(edef.max_hp) * hp_mult)))
		enemy.hp = enemy.max_hp
		enemy.block = 0
		enemy.portrait_path = edef.portrait_path
		for sid in edef.innate_statuses.keys():
			var sv: int = int(edef.innate_statuses[sid])
			if str(sid) == "reattach":
				sv = maxi(1, int(round(float(sv) * hp_mult)))
			enemy.set_status(str(sid), sv)
		enemy.enemy_action_index = 0
		enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, 0, rng, enemy)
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
	_check_combat_end(events)
	events_emitted.emit(events)
	return events


func get_unplayable_reason(card_uid: int) -> String:
	## 精确返回手牌不可打出的真实原因（空字符串表示可以打出），彻底消除将鸣响/懒惰/条件不满足/不可打出误报为“能量不足”！
	if state.phase != CombatState.Phase.PLAYER_TURN:
		return "当前非出牌阶段"
	var card: CardInstance = state.find_hand_card(card_uid)
	if card == null:
		return "卡牌不存在"
	if card.definition.unplayable:
		return "无法打出"
	# 鸣响（Ringing，仪式兽二阶段特性）：每回合最多只能打出 1 张牌！
	if state.player.get_status("ringing") > 0 and state.cards_played_this_turn >= 1:
		return "鸣响：本回合限打1牌"
	# 懒惰（Sloth，知识恶魔诅咒特性）：每回合最多只能打出 3 张牌！
	if state.player.get_status("sloth") > 0 and state.cards_played_this_turn >= 3:
		return "懒惰：本回合限打3牌"
	var eff_cost: int = card.get_effective_cost(state)
	if not card.definition.is_x_cost and eff_cost > state.energy:
		return "能量不足"
	var primary: UnitState = state.get_primary_enemy()
	if card.definition.needs_enemy_target() and (primary == null or not primary.is_targetable()):
		return "无可选目标"
	if not card.definition.play_conditions.is_empty():
		var ctx: Dictionary = {"card": card, "target_enemy": state.get_primary_enemy()}
		if not ConditionEvaluator.evaluate_all(card.definition.play_conditions, state, ctx):
			for cond in card.definition.play_conditions:
				if str(cond.get("type", "")) == "draw_pile_empty":
					return "需抽牌堆为空"
			return "未满足打出条件"
	return ""


func can_play_card(card_uid: int) -> bool:
	return get_unplayable_reason(card_uid).is_empty()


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
		# 若消耗了“下一张攻击牌免费”或“下一张技能牌免费”状态，在此扣减 1 层
		if card.definition.type == "attack" and not card.free_this_turn and state.player.get_status("next_attack_free") > 0:
			state.player.add_status("next_attack_free", -1)
		elif card.definition.type == "skill" and not card.free_this_turn and state.player.get_status("next_skill_free") > 0:
			state.player.add_status("next_skill_free", -1)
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
	## 兼容单张提交：若当前需要多选（select_count > 1），自动先处理这一张并将剩余张数继续保持待选态
	if state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
		return []
	var need: int = maxi(1, int(state.pending_hand_choice.get("select_count", 1)))
	if need <= 1:
		return submit_hand_selections([selected_card_uid])
	var pending: Dictionary = state.pending_hand_choice
	var selected: CardInstance = state.find_hand_card(selected_card_uid)
	if selected == null:
		return []
	var events: Array[Dictionary] = []
	var choice_kind: String = str(pending.get("choice_kind", "discard"))
	var ctx: Dictionary = pending.get("ctx", {})
	_apply_single_hand_choice(selected, choice_kind, pending, ctx, events)
	pending["select_count"] = need - 1
	pending["prompt"] = "请选择 %d 张手牌丢弃" % (need - 1) if choice_kind == "discard" else str(pending.get("prompt", "请选择手牌"))
	if state.hand.is_empty():
		var rem: Array = pending.get("remaining_actions", [])
		var src_c: CardInstance = pending.get("source_card", null)
		state.pending_hand_choice.clear()
		state.phase = CombatState.Phase.PLAYER_TURN
		if not rem.is_empty():
			ActionExecutor.execute_actions(rem, self, ctx, events)
		if src_c != null and state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
			_finalize_played_card_destination(src_c, false, events)
	_check_combat_end(events)
	events_emitted.emit(events)
	return events


func submit_hand_selections(selected_card_uids: Array[int]) -> Array[Dictionary]:
	## 《杀戮尖塔》批量原位手牌选择确认：一次性提交全部选中卡牌并继续后续动作结算
	var events: Array[Dictionary] = []
	if state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
		return events
	var pending: Dictionary = state.pending_hand_choice
	var chosen: Array[CardInstance] = []
	var seen: Dictionary = {}
	for uid in selected_card_uids:
		if seen.has(uid):
			continue
		var c: CardInstance = state.find_hand_card(uid)
		if c != null:
			seen[uid] = true
			chosen.append(c)
	if chosen.is_empty():
		return events

	var choice_kind: String = str(pending.get("choice_kind", "exhaust"))
	var source_card: CardInstance = pending.get("source_card", null)
	var remaining_actions: Array = pending.get("remaining_actions", [])
	var ctx: Dictionary = pending.get("ctx", {})

	state.pending_hand_choice.clear()
	state.phase = CombatState.Phase.PLAYER_TURN

	for selected in chosen:
		if state.hand.has(selected):
			_apply_single_hand_choice(selected, choice_kind, pending, ctx, events)

	if not remaining_actions.is_empty() and not state.is_combat_over():
		ActionExecutor.execute_actions(remaining_actions, self, ctx, events)

	if source_card != null and state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
		_finalize_played_card_destination(source_card, false, events)

	_check_combat_end(events)
	events_emitted.emit(events)
	return events


func _apply_single_hand_choice(
		selected: CardInstance,
		choice_kind: String,
		pending: Dictionary,
		ctx: Dictionary,
		events: Array[Dictionary]
	) -> void:
	if choice_kind == "upgrade":
		selected.upgrade_in_combat()
		events.append({
			"type": "card_upgraded",
			"card_uid": selected.uid,
			"card_name": selected.get_display_name()
		})
	elif choice_kind == "discard":
		discard_card_from_hand(selected, events)
		ctx["last_discarded_count"] = int(ctx.get("last_discarded_count", 0)) + 1
	elif choice_kind == "grant_sly":
		selected.sly_this_turn = true
	elif choice_kind == "nightmare":
		var c_cnt: int = maxi(1, int(pending.get("copy_count", 3)))
		state.next_turn_pending_cards.append({
			"card_id": selected.definition.id,
			"upgraded": selected.upgraded,
			"count": c_cnt
		})
	else:
		exhaust_card_from_hand(selected, "hand_choice", events)
		ctx["last_exhausted_count"] = int(ctx.get("last_exhausted_count", 0)) + 1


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

	# 2.5 知识恶魔「衰败」(Disintegration) 与 无厌沙虫「流沙倒计时」(Sandpit) 回合末结算
	var disint: int = state.player.get_status("disintegration")
	if disint > 0 and state.player.is_alive():
		apply_direct_hp_loss(state.player, disint, false, events)
	var sandpit_v: int = state.player.get_status("sandpit")
	if sandpit_v > 0 and state.player.is_alive():
		var next_sp: int = state.player.add_status("sandpit", -1)
		events.append({"type": "status_changed", "unit_id": state.player.id, "status": "sandpit", "delta": -1, "value": next_sp, "trigger": "sandpit_tick"})
		if next_sp <= 0:
			apply_direct_hp_loss(state.player, 999, false, events)

	# 3. 消耗堆中携带回合末被动规则的卡牌（如彼岸咆哮）
	_trigger_exhaust_pile_end_turn_passives(events)

	if _check_combat_end(events):
		events_emitted.emit(events)
		return events

	# 4. 剩余手牌处理（灼伤回合末扣血、虚无/恶咒牌消耗、保留/计划妥当留手，其余进弃牌堆）
	var keep_all: bool = (state.player.get_status("well_laid_plans") > 0)
	var retained_hand: Array[CardInstance] = []
	while not state.hand.is_empty():
		var c: CardInstance = state.hand.pop_back()
		c.free_this_turn = false
		c.sly_this_turn = false
		if c.definition.end_turn_damage > 0 and state.player.is_alive():
			var burn_dmg: int = c.definition.end_turn_damage
			apply_attack_damage(state.player, state.player, burn_dmg, events)
		if c.is_ethereal(state):
			_move_card_to_exhaust(c, "ethereal", events)
		elif keep_all or c.is_retain(state):
			c.retain_this_turn = false
			retained_hand.append(c)
		else:
			state.discard_pile.append(c)
	retained_hand.reverse()
	state.hand.append_array(retained_hand)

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
	sync_rule_status_icons(events)

	# 6. 敌人回合
	state.phase = CombatState.Phase.ENEMY_TURN
	_run_enemy_turn(events)

	if not _check_combat_end(events):
		_begin_player_turn(events)
		_check_combat_end(events)

	events_emitted.emit(events)
	return events


func preview_card_description(card: CardInstance, target_enemy_index: int = -1, use_bbcode: bool = true, include_non_target_actual: bool = false) -> String:
	## 实时预览卡牌描述：
	## - target_enemy_index < 0 且 include_non_target_actual == false：仅计算玩家自身修正；
	## - target_enemy_index < 0 且 include_non_target_actual == true（选中非单体目标牌）：直接将作用在真实目标上的数字显示在卡面上；
	## - target_enemy_index >= 0（指向某只敌人）：按该具体敌人动态重算伤害与绿/红颜色。
	var enemy: UnitState = null
	if target_enemy_index >= 0 and target_enemy_index < state.enemies.size():
		var candidate: UnitState = state.enemies[target_enemy_index]
		if candidate != null and candidate.is_targetable():
			enemy = candidate
	return DamageCalculator.format_card_description(card.definition, state.player, enemy, state, card, false, use_bbcode, include_non_target_actual)


func is_card_bonus_ready(card: CardInstance, target_enemy_index: int = -1) -> bool:
	## 纯数据通用条件高亮判定（零单卡硬编码）：
	## 扫描卡牌 ECA 条件分支与当前触发增益，若处于最佳触发时机则亮金黄边框提示玩家！
	if card == null or state == null or state.player == null:
		return false
	if not can_play_card(card.uid):
		return false

	# 0. 若卡牌带有特殊出牌前置条件（如华丽收场：抽牌堆为空）且当前已满足可打出，亮金黄边框提示最佳时机
	if not card.definition.play_conditions.is_empty():
		return true

	# 1. 扫描卡牌自身 ECA conditional 条件（如邪眼：本回合消耗过牌；怨恨：本回合失血；契约终结：消耗堆>=3；拆卸：目标有易伤）
	var effs: Array[Dictionary] = card.get_active_effects(state)
	for act in effs:
		if not (act is Dictionary):
			continue
		if str(act.get("type", "")) != "conditional":
			continue
		var conds: Variant = act.get("conditions", [])
		if not (conds is Array) or (conds as Array).is_empty():
			continue
		var cond_arr: Array = conds
		var needs_enemy: bool = false
		for c in cond_arr:
			if c is Dictionary and str((c as Dictionary).get("type", "")) in ["target_has_status", "enemy_intent_is_attack"]:
				needs_enemy = true
				break
		if needs_enemy:
			if target_enemy_index >= 0 and target_enemy_index < state.enemies.size():
				var t_enemy: UnitState = state.enemies[target_enemy_index]
				if t_enemy != null and t_enemy.is_targetable():
					if ConditionEvaluator.evaluate_all(cond_arr, state, {"card": card, "target_enemy": t_enemy}):
						return true
			else:
				for e in state.enemies:
					if e.is_targetable() and ConditionEvaluator.evaluate_all(cond_arr, state, {"card": card, "target_enemy": e}):
						return true
		else:
			if ConditionEvaluator.evaluate_all(cond_arr, state, {"card": card}):
				return true

	# 2. 通用主动增益时机高亮：坚定不移本回合首次卡牌格挡翻倍 / 下次攻击免费或连环拳双打
	if card.definition.get_base_block(card.is_effectively_upgraded(state)) > 0:
		if state.player.get_status("unmovable") > 0 and not state.first_card_block_used_this_turn:
			return true
	if card.definition.type == "attack":
		if state.player.get_status("next_attack_free") > 0:
			return true
		if rule_engine.get_rule_stacks("one_two_punch") > 0:
			return true
	return false


# === 供 ActionExecutor & RuleEngine 调用的标准化内核原语 ===

func dispatch_trigger(trigger_name: String, payload: Dictionary, events: Array[Dictionary]) -> void:
	rule_engine.dispatch(trigger_name, payload, self, events)
	sync_rule_status_icons(events)


func sync_rule_status_icons(events: Array[Dictionary] = []) -> void:
	## 将 RuleEngine 中所有活跃能力规则实时同步到英雄血条下方状态栏（核心数值自动累加，到期/耗尽自动移除）
	if state == null or state.player == null:
		return
	var summary: Dictionary = rule_engine.get_status_icon_summary()
	var prev_keys: Array = _synced_rule_status_keys.keys()
	for old_sid in prev_keys:
		if not summary.has(old_sid):
			state.player.set_status(str(old_sid), 0)
			state.player.status_meta.erase(str(old_sid))
			_synced_rule_status_keys.erase(old_sid)
			events.append({
				"type": "status_changed",
				"unit_id": state.player.id,
				"status": str(old_sid),
				"delta": 0,
				"value": 0,
				"trigger": "rule_expired"
			})
	for sid in summary.keys():
		var info: Dictionary = summary[sid]
		var new_val: int = int(info["value"])
		var old_val: int = state.player.get_status(str(sid))
		state.player.status_meta[str(sid)] = {"name": str(info["name"])}
		_synced_rule_status_keys[str(sid)] = true
		if new_val != old_val:
			state.player.set_status(str(sid), new_val)
			events.append({
				"type": "status_changed",
				"unit_id": state.player.id,
				"status": str(sid),
				"delta": new_val - old_val,
				"value": new_val,
				"trigger": "rule"
			})


func apply_attack_damage(attacker: UnitState, defender: UnitState, amount: int, events: Array[Dictionary], extra_event_meta: Dictionary = {}) -> void:
	# 墨影幻灵「滑溜」(Slippery)：每次受到 > 1 点攻击伤害时，消耗 1 层滑溜并将本次伤害压制为 1 点！
	var eff_amount: int = amount
	if not defender.is_player and eff_amount > 1 and defender.get_status("slippery") > 0:
		var next_slip: int = defender.add_status("slippery", -1)
		eff_amount = 1
		events.append({
			"type": "status_changed",
			"unit_id": defender.id,
			"status": "slippery",
			"delta": -1,
			"value": next_slip,
			"trigger": "slippery_mitigate"
		})
	var blocked: int = mini(defender.block, eff_amount)
	defender.block -= blocked
	var hp_damage: int = eff_amount - blocked
	defender.hp = maxi(0, defender.hp - hp_damage)
	var dmg_ev: Dictionary = {
		"type": "damage_dealt",
		"source_id": attacker.id,
		"target_id": defender.id,
		"raw_amount": eff_amount,
		"blocked": blocked,
		"hp_damage": hp_damage,
		"target_hp": defender.hp,
		"target_block": defender.block
	}
	for mk in extra_event_meta.keys():
		dmg_ev[mk] = extra_event_meta[mk]
	events.append(dmg_ev)

	if defender.is_player:
		if hp_damage > 0:
			state.hp_loss_count_turn += 1
			state.hp_loss_count_combat += 1
			# 疼痛戳刺（实验体 #C14 形态2）：未格挡生命伤害往玩家弃牌堆塞 1 张伤口
			if attacker != null and not attacker.is_player and attacker.get_status("painful_stabs") > 0:
				var wound_def: CardDefinition = card_db.get_card("wound")
				if wound_def != null:
					create_card_into_pile(wound_def, "discard", false, events)
					events.append({"type": "status_card_added", "card_id": "wound", "card_name": "伤口", "count": 1})
			dispatch_trigger("on_hp_lost", {
				"amount": hp_damage,
				"from_card": false,
				"is_player_turn": state.phase == CombatState.Phase.PLAYER_TURN
			}, events)
		# 触发玩家受击规则（如火焰屏障反伤）与荆棘反伤
		if attacker != null and not attacker.is_player:
			var thorns: int = defender.get_status("thorns")
			if thorns > 0 and attacker.is_alive():
				apply_attack_damage(defender, attacker, thorns, events)
			dispatch_trigger("on_attacked", {
				"attacker_id": attacker.id,
				"raw_amount": amount,
				"hp_damage": hp_damage
			}, events)
	else:
		# 涂毒（envenom）：玩家攻击造成未被格挡的伤害时，给予目标中毒
		if attacker != null and attacker.is_player and hp_damage > 0 and defender.is_alive():
			var env: int = attacker.get_status("envenom")
			if env > 0:
				apply_status_to_unit(defender, "poison", env, "envenom", events)
		# 敌人荆棘（thorns）：玩家攻击命中带荆棘的敌人时受到反伤（直接扣护甲/血量，避免与玩家荆棘互弹死循环）
		if attacker != null and attacker.is_player:
			var e_thorns: int = defender.get_status("thorns")
			if e_thorns > 0 and attacker.is_alive():
				var t_blk: int = mini(attacker.block, e_thorns)
				attacker.block -= t_blk
				var t_hp: int = e_thorns - t_blk
				attacker.hp = maxi(0, attacker.hp - t_hp)
				events.append({
					"type": "damage_dealt",
					"source_id": defender.id,
					"target_id": attacker.id,
					"raw_amount": e_thorns,
					"blocked": t_blk,
					"hp_damage": t_hp,
					"target_hp": attacker.hp,
					"target_block": attacker.block
				})
		# 敌方受未格挡生命伤害后的通用被动：乐加维林惊醒、护甲镀层 -1、仪式兽猛冲破防眩晕阈值检查
		if hp_damage > 0 and defender.is_alive():
			if defender.get_status("asleep") > 0:
				defender.set_status("asleep", 0)
				events.append({"type": "status_changed", "unit_id": defender.id, "status": "asleep", "delta": -1, "value": 0, "trigger": "awakened"})
				if _enemy_defs.has(defender.id):
					defender.current_intent = EnemyAIBrain.roll_next_intent(_enemy_defs[defender.id], defender.enemy_action_index, rng, defender)
			if defender.get_status("plating") > 0:
				var next_pl: int = defender.add_status("plating", -1)
				events.append({"type": "status_changed", "unit_id": defender.id, "status": "plating", "delta": -1, "value": next_pl, "trigger": "plating_crack"})
			_check_enemy_plow_stun_threshold(defender, events)
		# 敌人血量归 0：触发千足虫接续休眠 / Boss 三形态进化重生 / 瀑布巨兽蒸汽亡语自爆 / 骑士光环解除
		if defender.hp <= 0:
			_handle_enemy_zero_hp(defender, events)


func discard_card_from_hand(card: CardInstance, events: Array[Dictionary]) -> void:
	## 通用手牌弃置原语：支持《杀戮尖塔 2》「奇巧(Sly)」被丢弃时免费自动打出！
	if card == null or not state.hand.has(card):
		return
	var trigger_sly: bool = card.is_sly(state) and state.phase == CombatState.Phase.PLAYER_TURN
	state.hand.erase(card)
	state.discards_this_turn += 1
	events.append({
		"type": "card_discarded",
		"card_id": card.definition.id,
		"card_name": card.get_display_name(),
		"card_uid": card.uid,
		"sly_triggered": trigger_sly
	})
	dispatch_trigger("on_card_discarded", {
		"card_id": card.definition.id,
		"card_uid": card.uid,
		"card_type": card.definition.type
	}, events)
	if trigger_sly and not state.is_combat_over():
		var tgt: UnitState = _pick_random_alive_enemy()
		_execute_card_play_pipeline(card, tgt, 0, state.energy if card.definition.is_x_cost else 0, false, events)
	else:
		state.discard_pile.append(card)


func trigger_enemy_poison_once(enemy: UnitState, decay: bool, events: Array[Dictionary], extra_event_meta: Dictionary = {}) -> void:
	if enemy == null or not enemy.is_alive():
		return
	var p_val: int = enemy.get_status("poison")
	if p_val <= 0:
		return
	enemy.hp = maxi(0, enemy.hp - p_val)
	var p_ev: Dictionary = {
		"type": "damage_dealt",
		"source_id": "poison",
		"target_id": enemy.id,
		"raw_amount": p_val,
		"blocked": 0,
		"hp_damage": p_val,
		"target_hp": enemy.hp,
		"target_block": enemy.block
	}
	for mk in extra_event_meta.keys():
		p_ev[mk] = extra_event_meta[mk]
	events.append(p_ev)
	if enemy.hp <= 0:
		_handle_enemy_zero_hp(enemy, events)
		return
	_check_enemy_plow_stun_threshold(enemy, events)
	if decay:
		var next_p: int = enemy.add_status("poison", -1)
		events.append({
			"type": "status_changed",
			"unit_id": enemy.id,
			"status": "poison",
			"delta": -1,
			"value": next_p,
			"trigger": "poison_tick"
		})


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


static func _is_negative_status(status_id: String, delta: int) -> bool:
	if status_id == "temp_strength_down":
		return delta > 0
	if status_id in ["strength", "dexterity"]:
		return delta < 0
	if delta <= 0:
		return false
	return status_id in [
		"vulnerable", "weak", "frail", "poison", "strangle", "no_draw",
		"ringing", "sloth", "mind_rot", "disintegration", "sandpit",
		"dampen", "hex", "slow"
	]


func _check_enemy_plow_stun_threshold(enemy: UnitState, events: Array[Dictionary]) -> void:
	## 仪式兽「猛冲护势」(Plow) 破防眩晕机制：血量降至 <= plow 阈值时立刻打断眩晕、清除临时降力并切入第二阶段！
	if enemy == null or enemy.is_player or not enemy.is_alive():
		return
	var plow_threshold: int = enemy.get_status("plow")
	if plow_threshold <= 0 or enemy.hp > plow_threshold:
		return
	enemy.set_status("plow", 0)
	events.append({"type": "status_changed", "unit_id": enemy.id, "status": "plow", "delta": -plow_threshold, "value": 0, "trigger": "plow_broken"})
	# 按《杀戮尖塔 2》原版规则：破防眩晕时清除敌人当前临时降力状态
	var tmp_down: int = enemy.get_status("enemy_temp_strength_down")
	if tmp_down > 0:
		enemy.set_status("enemy_temp_strength_down", 0)
		var restored_str: int = enemy.add_status("strength", tmp_down)
		events.append({"type": "status_changed", "unit_id": enemy.id, "status": "strength", "delta": tmp_down, "value": restored_str, "trigger": "plow_broken"})
	# 立刻将本回合意图强制切换为「眩晕」（失去本回合行动）并准备下回合进入第二阶段（野兽咆哮+鸣响）
	enemy.current_intent = {"id": "stun", "name": "眩晕", "intent_type": "stun", "actions": []}
	if _enemy_defs.has(enemy.id):
		var edef: EnemyDefinition = _enemy_defs[enemy.id]
		if not edef.respawn_phases.is_empty() and enemy.respawn_count < 1:
			enemy.respawn_count = 1
			enemy.enemy_action_index = -1 # 下回合递增至 0，精确打出第二阶段首招「野兽咆哮(鸣响)」！
	events.append({"type": "enemy_intent_updated", "enemy_id": enemy.id, "move_name": "眩晕"})


func apply_status_to_unit(unit: UnitState, status_id: String, delta: int, trigger_tag: String, events: Array[Dictionary]) -> void:
	if unit == null or not unit.is_alive() or delta == 0:
		return

	# 《杀戮尖塔 2》核心被动「人工制品」(Artifact)：抵消下一次受到的负面状态并消耗 1 层！
	if _is_negative_status(status_id, delta) and unit.get_status("artifact") > 0:
		var next_art: int = unit.add_status("artifact", -1)
		events.append({
			"type": "artifact_blocked",
			"unit_id": unit.id,
			"blocked_status": status_id,
			"artifact_left": next_art
		})
		events.append({
			"type": "status_changed",
			"unit_id": unit.id,
			"status": "artifact",
			"delta": -1,
			"value": next_art,
			"trigger": "artifact_blocked"
		})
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

	if status_id == "temp_dexterity":
		var next_d: int = unit.add_status("dexterity", delta)
		unit.add_status("temp_dexterity", delta)
		events.append({
			"type": "status_changed",
			"unit_id": unit.id,
			"status": "dexterity",
			"delta": delta,
			"value": next_d,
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
	state.cards_drawn_this_combat += 1
	events.append({
		"type": "card_drawn",
		"card_id": drawn.definition.id,
		"card_name": drawn.get_display_name(),
		"card_uid": drawn.uid
	})
	# 派发抽牌触发（如地狱狂徒抽到含“打击”牌自动打出、速行者回合进行中抽牌群伤、腐蚀波抽牌上毒）
	dispatch_trigger("on_card_drawn", {
		"card_id": drawn.definition.id,
		"card_uid": drawn.uid,
		"card_type": drawn.definition.type,
		"card_name": drawn.definition.name,
		"card_instance": drawn,
		"during_turn": not _is_initial_turn_draw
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
	state.cards_played_this_turn += 1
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
	var suspended: bool = ActionExecutor.execute_actions(card.get_active_effects(state), self, ctx, events)
	# 首张小刀伤害结算后再递增 shivs_played_this_turn，确保幻影之刃首刀增伤与预览 100% 同源
	if card.definition.type == "attack" and card.definition.name.contains("小刀"):
		state.shivs_played_this_turn += 1

	# 通用敌人被动响应：旧日雕像「缓慢」(Slow)、三头蜥蜴「激怒」(Enrage)、紧勒「strangle」出牌失血
	for e in state.enemies:
		if not e.is_targetable():
			continue
		if e.get_status("slow") > 0:
			e.slow_plays_this_turn += 1
			e.set_status("slow", e.slow_plays_this_turn + 1)
		if card.definition.type == "skill" and e.get_status("enrage") > 0:
			var enr: int = e.get_status("enrage")
			apply_status_to_unit(e, "strength", enr, "enrage", events)
		# 永世沙漏「枯萎光环」(Withering Presence)：每打出 4 张非状态牌，立刻向手牌塞入 1 张灼伤状态牌
		if e.get_status("withering_presence") > 0 and card.definition.type != "status" and not card.definition.unplayable:
			var next_wp: int = e.add_status("withering_presence", -1)
			if next_wp <= 0:
				e.set_status("withering_presence", 4)
				var w_def: CardDefinition = card_db.get_card("burn")
				if w_def != null:
					create_card_into_pile(w_def, "hand", false, events)
					events.append({"type": "status_card_added", "card_id": "burn", "card_name": w_def.name, "count": 1})
			events.append({"type": "status_changed", "unit_id": e.id, "status": "withering_presence", "delta": 0, "value": e.get_status("withering_presence"), "trigger": "withering_presence"})
		var strangle_v: int = e.get_status("strangle")
		if strangle_v > 0 and e.is_alive():
			e.hp = maxi(0, e.hp - strangle_v)
			events.append({
				"type": "damage_dealt",
				"source_id": "strangle",
				"target_id": e.id,
				"raw_amount": strangle_v,
				"blocked": 0,
				"hp_damage": strangle_v,
				"target_hp": e.hp,
				"target_block": e.block
			})
			if e.hp <= 0:
				_handle_enemy_zero_hp(e, events)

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
	sync_rule_status_icons(events)

	# 壁垒（Barricade）或残影（Blur）生效时护甲不消失；覆盖敌人回合的巨像状态在下回合开始清理
	var keep_block: bool = (state.player.get_status("barricade") > 0 or state.player.get_status("blur") > 0)
	if state.player.get_status("blur") > 0:
		state.player.add_status("blur", -1)
	if not keep_block:
		state.player.block = 0
	if state.player.get_status("colossus") > 0:
		state.player.set_status("colossus", 0)

	# 闪躲翻滚（next_turn_block）：下回合开始获得格挡
	var nt_blk: int = state.player.get_status("next_turn_block")
	if nt_blk > 0:
		state.player.set_status("next_turn_block", 0)
		state.player.block += nt_blk
		events.append({"type": "block_gained", "unit_id": state.player.id, "amount": nt_blk, "total_block": state.player.block})

	# 暗影步（next_turn_double_damage）：下回合转化为本回合双倍攻击伤害
	var nt_dd: int = state.player.get_status("next_turn_double_damage")
	if nt_dd > 0:
		state.player.set_status("next_turn_double_damage", 0)
		state.player.set_status("double_damage", 1)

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
	# 侧步（next_turn_energy）：下回合开始额外加能量
	var nt_en: int = state.player.get_status("next_turn_energy")
	if nt_en > 0:
		state.player.set_status("next_turn_energy", 0)
		state.energy += nt_en
		events.append({"type": "energy_changed", "delta": nt_en, "energy": state.energy})

	# 重置所有敌人的「缓慢」(Slow) 本回合出牌计数
	for e in state.enemies:
		e.slow_plays_this_turn = 0
		if e.get_status("slow") > 0:
			e.set_status("slow", 1)
	events.append({
		"type": "turn_started",
		"turn": state.turn_number,
		"energy": state.energy
	})

	# 夜魇（next_turn_pending_cards）：下回合将指定复制品加入手牌
	if not state.next_turn_pending_cards.is_empty():
		var pending_copy: Array[Dictionary] = state.next_turn_pending_cards.duplicate(true)
		state.next_turn_pending_cards.clear()
		for item in pending_copy:
			var pdef: CardDefinition = card_db.get_card(str(item.get("card_id", "")))
			var pupg: bool = bool(item.get("upgraded", false))
			var pcnt: int = int(item.get("count", 1))
			if pdef != null:
				for _pc in range(pcnt):
					create_card_into_pile(pdef, "hand", false, events, pupg)

	# 回合开始通用触发（恶魔形态、绯红披风、狱火、薪火之源、毒雾、无尽刀刃、必备工具、幽魂形态降敏等）
	dispatch_trigger("on_turn_start", {"turn": state.turn_number}, events)
	if _check_combat_end(events):
		return
	if not state.is_combat_over():
		var extra_draw: int = state.player.get_status("next_turn_draw")
		if extra_draw > 0:
			state.player.set_status("next_turn_draw", 0)
		var mind_rot: int = state.player.get_status("mind_rot")
		var draw_cnt: int = maxi(1, state.base_turn_draw + extra_draw - mind_rot)
		_is_initial_turn_draw = true
		draw_cards(draw_cnt, events)
		_is_initial_turn_draw = false
		_check_combat_end(events)


func _finalize_played_card_destination(card: CardInstance, force_exhaust: bool, events: Array[Dictionary]) -> void:
	card.free_this_turn = false
	if card.definition.type == "power":
		state.active_powers.append(card.definition)
		events.append({
			"type": "power_activated",
			"card_id": card.definition.id,
			"card_name": card.get_display_name()
		})
	elif force_exhaust or card.is_exhaust_self(state):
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


func _handle_enemy_zero_hp(enemy: UnitState, events: Array[Dictionary]) -> void:
	# 1. 魔法骑士 / 幽灵骑士阵亡时，立即解除其施加给玩家的「抑制」或「恶咒」光环
	if enemy.get_status("dampen_aura") > 0:
		enemy.set_status("dampen_aura", 0)
		var other_dampen: bool = false
		for e in state.enemies:
			if e != enemy and e.is_alive() and e.get_status("dampen_aura") > 0:
				other_dampen = true
		if not other_dampen:
			state.player.set_status("dampen", 0)
			events.append({"type": "status_changed", "unit_id": state.player.id, "status": "dampen", "delta": -1, "value": 0, "trigger": "aura_cleared"})
	if enemy.get_status("hex_aura") > 0:
		enemy.set_status("hex_aura", 0)
		var other_hex: bool = false
		for e in state.enemies:
			if e != enemy and e.is_alive() and e.get_status("hex_aura") > 0:
				other_hex = true
		if not other_hex:
			state.player.set_status("hex", 0)
			events.append({"type": "status_changed", "unit_id": state.player.id, "status": "hex", "delta": -1, "value": 0, "trigger": "aura_cleared"})

	# 1.5 瀑布巨兽「蒸汽喷发」(Steam Eruption) 亡语自爆：阵亡时引爆全部累积蒸汽层数攻击玩家！
	var steam_v: int = enemy.get_status("steam_eruption")
	if steam_v > 0 and state.player != null and state.player.is_alive():
		enemy.set_status("steam_eruption", 0)
		apply_attack_damage(enemy, state.player, steam_v, events)

	# 2. 多形态 Boss「适者生存」(Adaptable)：仍有剩余进化阶段时，进入待重生状态（下回合满血进化！）
	var adapt_left: int = enemy.get_status("adaptable")
	if adapt_left > 0 and _enemy_defs.has(enemy.id):
		var edef: EnemyDefinition = _enemy_defs[enemy.id]
		if enemy.respawn_count < edef.respawn_phases.size():
			enemy.is_dormant = true
			enemy.hp = 0
			enemy.block = 0
			enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, enemy.enemy_action_index, rng, enemy)
			events.append({"type": "enemy_dormant", "enemy_id": enemy.id, "enemy_name": enemy.name, "reason": "boss_respawn"})
			return

	# 3. 残杀千足虫「接续」(Reattach)：若仍有其他节存活，则进入 2 回合假死休眠；若全部节都已归 0 则不复活直接判胜
	var reattach_hp: int = enemy.get_status("reattach")
	if reattach_hp > 0:
		var any_other_alive: bool = false
		for other in state.enemies:
			if other != enemy and other.is_alive():
				any_other_alive = true
				break
		if any_other_alive:
			enemy.is_dormant = true
			enemy.dormant_turns_left = 2
			enemy.hp = 0
			enemy.block = 0
			if _enemy_defs.has(enemy.id):
				enemy.current_intent = EnemyAIBrain.roll_next_intent(_enemy_defs[enemy.id], enemy.enemy_action_index, rng, enemy)
			events.append({"type": "enemy_dormant", "enemy_id": enemy.id, "enemy_name": enemy.name, "reason": "reattach"})
		else:
			# 所有节都已倒地，清除全部假死节的休眠标记以便立即胜利
			for seg in state.enemies:
				seg.is_dormant = false

	# 4. 全局兜底：若场上已经没有任何血量 > 0 的敌人，且没有待进化的多形态 Boss，则立刻解除所有残余接续休眠标记，确保立即判胜
	var any_hp_positive: bool = false
	for e_chk in state.enemies:
		if e_chk.hp > 0:
			any_hp_positive = true
			break
	if not any_hp_positive:
		for seg_chk in state.enemies:
			if not seg_chk.is_dormant:
				continue
			var can_boss_respawn: bool = false
			if seg_chk.get_status("adaptable") > 0 and _enemy_defs.has(seg_chk.id):
				var bdef: EnemyDefinition = _enemy_defs[seg_chk.id]
				if seg_chk.respawn_count < bdef.respawn_phases.size():
					can_boss_respawn = true
			if not can_boss_respawn:
				seg_chk.is_dormant = false


func _run_enemy_turn(events: Array[Dictionary]) -> void:
	for enemy in state.enemies:
		if not enemy.is_still_in_fight() or not state.player.is_alive():
			continue
		var edef: EnemyDefinition = _enemy_defs.get(enemy.id, null)

		# 休眠 / 等待重生的敌人执行专属复活流程
		if enemy.is_dormant:
			var d_intent: Dictionary = enemy.current_intent
			var d_acts: Variant = d_intent.get("actions", [])
			if d_acts is Array and not (d_acts as Array).is_empty():
				var act0: Dictionary = (d_acts as Array)[0]
				var at: String = str(act0.get("type", ""))
				if at == "boss_respawn" and edef != null and enemy.respawn_count < edef.respawn_phases.size():
					var ph: Dictionary = edef.respawn_phases[enemy.respawn_count]
					enemy.respawn_count += 1
					enemy.add_status("adaptable", -1)
					enemy.is_dormant = false
					enemy.max_hp = maxi(1, int(round(float(int(ph.get("max_hp", enemy.max_hp))) * enemy.hp_scale)))
					enemy.hp = enemy.max_hp
					enemy.block = 0
					if ph.has("phase_name"):
						enemy.name = str(ph["phase_name"])
					var add_st: Variant = ph.get("add_statuses", {})
					if add_st is Dictionary:
						for sid in (add_st as Dictionary).keys():
							apply_status_to_unit(enemy, str(sid), int((add_st as Dictionary)[sid]), "boss_respawn", events)
					enemy.enemy_action_index = 0
					enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, 0, rng, enemy)
					events.append({
						"type": "enemy_revived",
						"enemy_id": enemy.id,
						"enemy_name": enemy.name,
						"hp": enemy.hp,
						"is_boss_phase": true
					})
				elif at == "reattach_revive":
					var rev_hp: int = mini(enemy.max_hp, maxi(1, int(act0.get("amount", 25))))
					enemy.is_dormant = false
					enemy.dormant_turns_left = 0
					enemy.hp = rev_hp
					enemy.block = 0
					if edef != null:
						enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, enemy.enemy_action_index, rng, enemy)
					events.append({
						"type": "enemy_revived",
						"enemy_id": enemy.id,
						"enemy_name": enemy.name,
						"hp": enemy.hp,
						"is_boss_phase": false
					})
				elif at == "dormant_wait":
					enemy.dormant_turns_left = maxi(1, enemy.dormant_turns_left - 1)
					if edef != null:
						enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, enemy.enemy_action_index, rng, enemy)
			continue

		enemy.block = 0
		# 中毒（Poison）：敌方回合开始失去等同层数生命并衰减 1 层；若玩家持有触媒(Accelerant)则按官方规则额外触发对应次数
		if enemy.get_status("poison") > 0 and enemy.is_alive():
			var total_ticks: int = 1 + state.player.get_status("accelerant")
			for _et in range(total_ticks):
				if enemy.is_alive() and enemy.get_status("poison") > 0:
					trigger_enemy_poison_once(enemy, true, events)
			if not enemy.is_alive():
				continue
		# 沉睡态（Asleep，乐加维林族母）：跳过本次攻击，倒计时 -1，归 0 后自然苏醒
		if enemy.get_status("asleep") > 0:
			var next_slp: int = enemy.add_status("asleep", -1)
			events.append({"type": "status_changed", "unit_id": enemy.id, "status": "asleep", "delta": -1, "value": next_slp, "trigger": "sleep_tick"})
			var e_pl0: int = enemy.get_status("plating")
			if e_pl0 > 0:
				enemy.block += e_pl0
				events.append({"type": "block_gained", "unit_id": enemy.id, "amount": e_pl0, "total_block": enemy.block})
			if edef != null:
				enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, enemy.enemy_action_index, rng, enemy)
			continue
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
						var hits: int = maxi(1, int(act.get("hits", 1)))
						var is_scaling: bool = bool(act.get("scaling_hits", false))
						if is_scaling:
							hits += enemy.multi_claw_uses
							enemy.multi_claw_uses += 1
						for _h in range(hits):
							if not state.player.is_alive() or not enemy.is_alive():
								break
							var final_dmg: int = DamageCalculator.calculate_attack_damage(base_dmg, enemy, state.player)
							apply_attack_damage(enemy, state.player, final_dmg, events)
					"block":
						var blk: int = int(act.get("amount", 0))
						var b_tgt: String = str(act.get("target", "self"))
						if b_tgt == "all_enemies":
							for ally in state.enemies:
								if ally.is_alive():
									ally.block += blk
									events.append({"type": "block_gained", "unit_id": ally.id, "amount": blk, "total_block": ally.block})
						else:
							enemy.block += blk
							events.append({
								"type": "block_gained",
								"unit_id": enemy.id,
								"amount": blk,
								"total_block": enemy.block
							})
					"heal_self":
						var h_amt: int = maxi(1, int(act.get("amount", 0)))
						var before_hp: int = enemy.hp
						enemy.hp = mini(enemy.max_hp, enemy.hp + h_amt)
						var healed: int = enemy.hp - before_hp
						if healed > 0:
							events.append({
								"type": "hp_healed",
								"unit_id": enemy.id,
								"amount": healed,
								"unit_hp": enemy.hp
							})
					"apply_status":
						var sid: String = str(act.get("status", ""))
						var amt: int = int(act.get("amount", 0))
						var st_tgt: String = str(act.get("target", "self"))
						if st_tgt == "all_enemies":
							for ally in state.enemies:
								if ally.is_alive():
									apply_status_to_unit(ally, sid, amt, "enemy_action", events)
						else:
							var target_unit: UnitState = enemy if st_tgt == "self" else state.player
							apply_status_to_unit(target_unit, sid, amt, "enemy_action", events)
					"add_status_card":
						var scid: String = str(act.get("card_id", "burn"))
						var scnt: int = maxi(1, int(act.get("count", act.get("amount", 1))))
						var spile: String = str(act.get("pile", "discard"))
						var scdef: CardDefinition = card_db.get_card(scid)
						if scdef != null:
							for _k in range(scnt):
								create_card_into_pile(scdef, spile, false, events)
							events.append({"type": "status_card_added", "card_id": scid, "card_name": scdef.name, "count": scnt})

		# 敌人回合末通用被动：金属化（metallicize）/ 镀层（plating）加格挡、仪式（ritual）加力量
		if enemy.is_alive():
			var e_met: int = enemy.get_status("metallicize") + enemy.get_status("plating")
			if e_met > 0:
				enemy.block += e_met
				events.append({"type": "block_gained", "unit_id": enemy.id, "amount": e_met, "total_block": enemy.block})
			var e_rit: int = enemy.get_status("ritual")
			if e_rit > 0:
				apply_status_to_unit(enemy, "strength", e_rit, "ritual", events)

		var decayed: Dictionary = enemy.decrement_end_of_turn_statuses()
		for sid in decayed.keys():
			events.append({
				"type": "status_changed",
				"unit_id": enemy.id,
				"status": str(sid),
				"value": int(decayed[sid])
			})

		# 天罚（Nemesis，三头蜥蜴形态3）：每 2 回合结束获得 1 层无实体
		if enemy.is_alive() and enemy.get_status("nemesis") > 0:
			enemy.nemesis_turn_count += 1
			if enemy.nemesis_turn_count % 2 == 1:
				apply_status_to_unit(enemy, "intangible", 1, "nemesis", events)

		if enemy.is_alive() and edef != null:
			enemy.enemy_action_index += 1
			enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, enemy.enemy_action_index, rng, enemy)
			events.append({
				"type": "enemy_intent_updated",
				"enemy_id": enemy.id,
				"move_name": str(enemy.current_intent.get("name", ""))
			})


func _resolve_target_enemy(target_enemy_index: int) -> UnitState:
	if target_enemy_index >= 0 and target_enemy_index < state.enemies.size():
		var candidate: UnitState = state.enemies[target_enemy_index]
		if candidate.is_targetable():
			return candidate
	return state.get_primary_enemy()


func _pick_random_alive_enemy() -> UnitState:
	var alive: Array[UnitState] = []
	for e in state.enemies:
		if e.is_targetable():
			alive.append(e)
	if alive.is_empty():
		return null
	return alive[rng.randi_range(0, alive.size() - 1)]


func check_combat_end(events: Array[Dictionary]) -> bool:
	return _check_combat_end(events)


func _check_combat_end(events: Array[Dictionary]) -> bool:
	if state.is_combat_over():
		return true
	if state.player != null and not state.player.is_alive():
		state.phase = CombatState.Phase.DEFEAT
		state.pending_hand_choice.clear()
		events.append({"type": "combat_ended", "result": "defeat"})
		return true
	var any_enemy_remaining: bool = false
	for e in state.enemies:
		if e.is_still_in_fight():
			any_enemy_remaining = true
			break
	if not any_enemy_remaining:
		state.phase = CombatState.Phase.VICTORY
		state.pending_hand_choice.clear()
		events.append({"type": "combat_ended", "result": "victory"})
		return true
	return false
