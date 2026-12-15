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

const MAX_AUTO_PLAYS_PER_BATCH: int = 35

var _enemy_defs: Dictionary = {}
var _synced_rule_status_keys: Dictionary = {}
var _next_card_uid: int = 1
var _is_initial_turn_draw: bool = false
var _draw_batch_depth: int = 0
var _queued_auto_plays: Array[CardInstance] = []
var _resolving_auto_play_queue: bool = false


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
	_is_initial_turn_draw = false
	_draw_batch_depth = 0
	_queued_auto_plays.clear()
	_resolving_auto_play_queue = false
	_enemy_defs.clear()
	_synced_rule_status_keys.clear()
	rule_engine.clear()

	var diff_cfg: Dictionary = enemy_db.get_difficulty_config(difficulty_level) if enemy_db != null else {"level": 3, "hp_mult": 1.0, "atk_mult": 1.0}
	var hp_mult: float = float(diff_cfg.get("hp_mult", 1.0))
	var atk_mult: float = float(diff_cfg.get("atk_mult", 1.0))

	state = CombatState.new()
	state.turn_number = 0
	state.encounter_tier = str(run_bonuses.get("encounter_tier", "normal"))
	state.max_energy = maxi(3, int(run_bonuses.get("max_energy", 3)))
	# 冰淇淋（conserve_energy）：多余能量跨回合保留！
	if state.turn_number > 1 and state.has_relic_effect_flag("conserve_energy"):
		state.energy += state.max_energy
	else:
		state.energy = state.max_energy
	var raw_relics: Variant = run_bonuses.get("relics", [])
	if raw_relics is Array:
		for r_item in raw_relics:
			if r_item is Dictionary:
				state.active_relics.append((r_item as Dictionary).duplicate(true))
	var raw_pots: Variant = run_bonuses.get("potions", [])
	if raw_pots is Array:
		for pot_it in raw_pots:
			if pot_it is Dictionary:
				state.active_potions.append((pot_it as Dictionary).duplicate(true))
	state.max_potion_slots = PotionDatabase.calc_max_potion_slots(state.active_relics)
	var raw_pools: Variant = run_bonuses.get("allowed_card_pools", [])
	if raw_pools is Array:
		for p_item in raw_pools:
			state.allowed_card_pools.append(str(p_item))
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
	var start_rit: int = int(run_bonuses.get("start_ritual", 0))
	if start_rit > 0:
		hero.set_status("ritual", start_rit)
	state.player = hero

	var same_kind_seen: Dictionary = {}
	for i in range(enemy_ids.size()):
		var eid: String = enemy_ids[i]
		var edef: EnemyDefinition = enemy_db.get_enemy(eid)
		if edef == null:
			continue
		var kind_idx: int = int(same_kind_seen.get(eid, 0))
		same_kind_seen[eid] = kind_idx + 1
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
		# 同种多怪（如 4 只外骨骼虫、3 只噬尸蛞蝓、4 只咬人卷轴、3 只双尾鼠）开局自动错开招式相位，杜绝千篇一律齐步走！
		var init_act_idx: int = 0
		if kind_idx > 0 and edef.pattern_opening.is_empty() and edef.pattern_loop.size() >= 2:
			init_act_idx = kind_idx % edef.pattern_loop.size()
		enemy.enemy_action_index = init_act_idx
		enemy.current_intent = EnemyAIBrain.roll_next_intent(edef, init_act_idx, rng, enemy)
		state.enemies.append(enemy)
		_enemy_defs[enemy.id] = edef

	# 构建抽牌堆（支持 "card_id+" 升级后缀与固有牌置顶），并自动检测是否解锁星星/充能球界面
	# 注意：奥斯提（Osty）骷髅手严格遵循“首次打出召唤牌后才显现”，进战绝不提前开启！
	var innate_cards: Array[CardInstance] = []
	var normal_cards: Array[CardInstance] = []
	var has_gambler_card: bool = false
	for raw_cid in deck_ids:
		var is_upg: bool = raw_cid.ends_with("+")
		var clean_cid: String = raw_cid.substr(0, raw_cid.length() - 1) if is_upg else raw_cid
		var cdef: CardDefinition = card_db.get_card(clean_cid)
		if cdef != null:
			if cdef.uses_stars():
				state.stars_ui_unlocked = true
			if cdef.uses_orbs():
				state.orb_ui_unlocked = true
				if state.orb_slots <= 0:
					state.orb_slots = CombatState.DEFAULT_ORB_SLOTS
			if cdef.requires_arrow or cdef.has_tag("arrow") or cdef.is_arrow_shot_card():
				state.arrows_ui_unlocked = true
			if cdef.uses_melody():
				state.melody_ui_unlocked = true
			if cdef.uses_runes():
				state.runes_ui_unlocked = true
			if cdef.uses_swordbox():
				state.swordbox_ui_unlocked = true
			if cdef.get_card_pool() == "gambler" or not cdef.suit.is_empty() or cdef.has_tag("gold_bet") or cdef.has_tag("contract"):
				has_gambler_card = true
				state.gambler_ui_unlocked = true
			var inst := CardInstance.new(_next_card_uid, cdef, is_upg)
			_next_card_uid += 1
			if inst.is_innate():
				innate_cards.append(inst)
			else:
				normal_cards.append(inst)
	if state.arrows_ui_unlocked:
		_sync_arrows_badge(events)
	if has_gambler_card and state.player != null:
		state.player.add_status("combat_gold", 6)
	rng.shuffle_array(normal_cards)
	state.draw_pile.append_array(normal_cards)
	state.draw_pile.append_array(innate_cards)

	# 初始宝物预设下限充能球槽位（如零号机「寒霜核芯」确保开局拥有至少 3 个槽位）
	for relic in state.active_relics:
		var reffs: Dictionary = relic.get("effects", {})
		var min_slots: int = int(reffs.get("orb_slots_min", 0))
		if min_slots > 0:
			state.orb_ui_unlocked = true
			state.orb_slots = maxi(state.orb_slots, min_slots)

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
	if card.requires_arrow(state) and state.arrows_available <= 0:
		return "没有可用箭矢"
	var eff_cost: int = card.get_effective_cost(state)
	if not card.definition.is_x_cost and eff_cost > state.energy:
		if card.is_blood_stained(state):
			var missing_hp_cost: int = eff_cost - state.energy
			if state.player == null or state.player.max_hp <= missing_hp_cost:
				return "最大生命不足以血染"
		else:
			return "能量不足"
	var eff_star: int = card.get_effective_star_cost(state)
	if not card.definition.is_x_star_cost and eff_star > state.stars:
		return "星星不足"
	var primary: UnitState = state.get_primary_enemy()
	if card.definition.needs_enemy_target() and card.get_effective_target(state) == "enemy" and (primary == null or not primary.is_targetable()):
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
	if card.definition.needs_enemy_target() and card.get_effective_target(state) == "enemy" and (target_enemy == null or not target_enemy.is_alive()):
		return events

	var used_void_free: bool = (state.free_plays_left_this_turn > 0 and not card.definition.is_x_cost and not card.definition.is_x_star_cost)
	var x_paid: int = 0
	var x_star_paid: int = 0
	var cost: int = 0
	if card.definition.is_x_cost:
		x_paid = state.energy
		cost = state.energy
		state.energy = 0
	else:
		cost = card.get_effective_cost(state)
		if used_void_free:
			state.free_plays_left_this_turn = maxi(0, state.free_plays_left_this_turn - 1)
		else:
			# 若消耗了“下一张攻击/技能/能力/虚无牌免费”状态，在此扣减 1 层
			if card.definition.type == "attack" and not card.free_this_turn and state.player.get_status("next_attack_free") > 0:
				state.player.add_status("next_attack_free", -1)
			elif card.definition.type == "skill" and not card.free_this_turn and state.player.get_status("next_skill_free") > 0:
				state.player.add_status("next_skill_free", -1)
			elif card.definition.type == "power" and not card.free_this_turn and state.player.get_status("next_power_free") > 0:
				state.player.add_status("next_power_free", -1)
			elif card.is_ethereal(state) and not card.free_this_turn and state.player.get_status("next_ethereal_free") > 0:
				state.player.add_status("next_ethereal_free", -1)
		if cost > state.energy and card.is_blood_stained(state) and not used_void_free:
			var blood_missing: int = cost - state.energy
			state.energy = 0
			pay_blood_stained_max_hp(blood_missing, events)
		else:
			state.energy = maxi(0, state.energy - cost)

	if cost > 0:
		state.energy_spent_this_turn += cost
		var orb_en_pwr: int = state.player.get_status("orbit")
		if orb_en_pwr > 0:
			state.energy_spent_orbit_acc += cost
			while state.energy_spent_orbit_acc >= 4:
				state.energy_spent_orbit_acc -= 4
				state.energy += orb_en_pwr
				events.append({"type": "energy_changed", "delta": orb_en_pwr, "energy": state.energy})

	if card.definition.is_x_star_cost:
		x_star_paid = state.stars
		if x_star_paid > 0:
			spend_stars(x_star_paid, events)
	else:
		var star_c: int = 0 if used_void_free else card.get_effective_star_cost(state)
		if star_c > 0:
			spend_stars(star_c, events)

	var played_idx: int = state.hand.find(card)
	var hand_n_before: int = state.hand.size()
	state.last_played_hand_index = played_idx
	state.last_played_was_edge = (played_idx == 0 or played_idx == hand_n_before - 1)
	state.hand.erase(card)
	_execute_card_play_pipeline(card, target_enemy, cost, x_paid, false, events, x_star_paid, played_idx, state.last_played_was_edge)
	_check_combat_end(events)
	events_emitted.emit(events)
	return events


func play_card_free_from_hand(card: CardInstance, events: Array[Dictionary], force_exhaust: bool = false, is_auto_played: bool = false) -> void:
	if card == null or state.is_combat_over() or not state.hand.has(card):
		return
	state.hand.erase(card)
	var target_enemy: UnitState = _pick_random_alive_enemy()
	_execute_card_play_pipeline(card, target_enemy, 0, state.energy if card.definition.is_x_cost else 0, force_exhaust, events, 0, -1, false, is_auto_played)


func has_pending_draws_or_auto_plays() -> bool:
	return _is_initial_turn_draw or _draw_batch_depth > 0 or not _queued_auto_plays.is_empty()


func begin_draw_batch() -> void:
	_draw_batch_depth += 1


func end_draw_batch(events: Array[Dictionary]) -> void:
	_draw_batch_depth = maxi(0, _draw_batch_depth - 1)
	if _draw_batch_depth == 0 and not _resolving_auto_play_queue and not _queued_auto_plays.is_empty():
		_drain_auto_play_queue(events)


func queue_or_play_triggered_card(card: CardInstance, events: Array[Dictionary]) -> void:
	## 严格还原《杀戮尖塔 2》底层 FIFO 动作队列：
	## 批次抽牌（如回合初抽 5 张、战斗专注抽 3 张）先把整批牌全部抽进手牌，再按抽到先后顺序依次自动打出，
	## 杜绝单张回牌顶卡牌（如明耀打击）或洗牌提前抢占并吞没同批次其余抽牌名额！
	if card == null or state.is_combat_over() or not state.hand.has(card):
		return
	if not _queued_auto_plays.has(card):
		_queued_auto_plays.append(card)
	if _draw_batch_depth == 0 and not _resolving_auto_play_queue:
		_drain_auto_play_queue(events)


func _drain_auto_play_queue(events: Array[Dictionary]) -> void:
	if _resolving_auto_play_queue:
		return
	_resolving_auto_play_queue = true
	var guard: int = 0
	while not _queued_auto_plays.is_empty() and guard < MAX_AUTO_PLAYS_PER_BATCH:
		if state.is_combat_over() or _check_combat_end(events):
			_queued_auto_plays.clear()
			break
		if state.phase == CombatState.Phase.PENDING_HAND_CHOICE:
			break
		var next_card: CardInstance = _queued_auto_plays.pop_front()
		if next_card == null or not state.hand.has(next_card):
			continue
		guard += 1
		play_card_free_from_hand(next_card, events, false, true)
		_check_combat_end(events)
	if guard >= MAX_AUTO_PLAYS_PER_BATCH:
		_queued_auto_plays.clear()
	_resolving_auto_play_queue = false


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
	var choice_source: String = str(pending.get("choice_source", "hand"))
	var selected: CardInstance = state.find_card_in_source(choice_source, selected_card_uid)
	if selected == null:
		return []
	var events: Array[Dictionary] = []
	var choice_kind: String = str(pending.get("choice_kind", "discard"))
	var ctx: Dictionary = pending.get("ctx", {})
	_apply_single_hand_choice(selected, choice_kind, pending, ctx, events)
	pending["select_count"] = need - 1
	pending["prompt"] = "请选择 %d 张手牌丢弃" % (need - 1) if choice_kind == "discard" else str(pending.get("prompt", "请选择卡牌"))
	var src_empty: bool = (state.discard_pile.is_empty() if choice_source == "discard" else (state.draw_pile.is_empty() if choice_source == "draw" else state.hand.is_empty()))
	if src_empty:
		var rem: Array = pending.get("remaining_actions", [])
		var src_c: CardInstance = pending.get("source_card", null)
		state.pending_hand_choice.clear()
		state.phase = CombatState.Phase.PLAYER_TURN
		if not rem.is_empty():
			ActionExecutor.execute_actions(rem, self, ctx, events)
		if src_c != null and state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
			_finalize_played_card_destination(src_c, false, events)
		if state.phase == CombatState.Phase.PLAYER_TURN and _draw_batch_depth == 0 and not _queued_auto_plays.is_empty():
			_drain_auto_play_queue(events)
	_check_combat_end(events)
	events_emitted.emit(events)
	return events


func submit_hand_selections(selected_card_uids: Array[int]) -> Array[Dictionary]:
	## 《杀戮尖塔》批量卡牌选择确认（统一支持手牌原位选择 + 弃牌堆/抽牌堆全屏选牌网格）
	var events: Array[Dictionary] = []
	if state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
		return events
	var pending: Dictionary = state.pending_hand_choice
	var choice_source: String = str(pending.get("choice_source", "hand"))
	var chosen: Array[CardInstance] = []
	var seen: Dictionary = {}
	for uid in selected_card_uids:
		if seen.has(uid):
			continue
		var c: CardInstance = state.find_card_in_source(choice_source, uid)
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
		var still_present: bool = (
			state.discard_pile.has(selected) if choice_source == "discard"
			else (state.draw_pile.has(selected) if choice_source == "draw" else state.hand.has(selected))
		)
		if still_present:
			_apply_single_hand_choice(selected, choice_kind, pending, ctx, events)

	if not remaining_actions.is_empty() and not state.is_combat_over():
		ActionExecutor.execute_actions(remaining_actions, self, ctx, events)

	if source_card != null and state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
		_finalize_played_card_destination(source_card, false, events)
	if state.phase == CombatState.Phase.PLAYER_TURN and _draw_batch_depth == 0 and not _queued_auto_plays.is_empty():
		_drain_auto_play_queue(events)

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
	match choice_kind:
		"upgrade":
			selected.upgrade_in_combat()
			events.append({
				"type": "card_upgraded",
				"card_uid": selected.uid,
				"card_name": selected.get_display_name()
			})
		"discard":
			discard_card_from_hand(selected, events)
			ctx["last_discarded_count"] = int(ctx.get("last_discarded_count", 0)) + 1
		"grant_sly":
			selected.sly_this_turn = true
		"nightmare":
			var c_cnt: int = maxi(1, int(pending.get("copy_count", 3)))
			state.next_turn_pending_cards.append({
				"card_id": selected.definition.id,
				"upgraded": selected.upgraded,
				"count": c_cnt
			})
		"transform":
			var into_id: String = str(pending.get("into_card_id", "minion_strike"))
			var into_upg: bool = bool(pending.get("into_upgraded", false))
			var into_def: CardDefinition = card_db.get_card(into_id)
			var h_idx: int = state.hand.find(selected)
			if into_def != null and h_idx >= 0:
				var old_name: String = selected.get_display_name()
				var new_inst := CardInstance.new(selected.uid, into_def, into_upg)
				state.hand[h_idx] = new_inst
				events.append({
					"type": "card_transformed",
					"card_uid": selected.uid,
					"from_card_name": old_name,
					"into_card_id": into_def.id,
					"into_card_name": new_inst.get_display_name()
				})
				on_card_generated_in_combat(into_def, events)
		"put_to_top_draw":
			if state.hand.has(selected):
				var cd_top: int = int(pending.get("cost_delta", 0))
				if cd_top != 0 and not selected.definition.unplayable:
					selected.combat_cost_modifier += cd_top
				state.hand.erase(selected)
				state.draw_pile.append(selected)
				events.append({"type": "card_moved_to_draw_top", "card_id": selected.definition.id, "card_name": selected.get_display_name()})
				dispatch_trigger("on_card_put_on_top_draw", {"card_id": selected.definition.id, "card_uid": selected.uid}, events)
		"copy_to_hand":
			var copy_n: int = maxi(1, int(pending.get("copy_count", 1)))
			for _ci in range(copy_n):
				create_card_into_pile(selected.definition, "hand", false, events, selected.upgraded)
		"play_skill_times":
			var rep_sk: int = maxi(1, int(pending.get("play_times", 3)))
			if state.hand.has(selected):
				state.hand.erase(selected)
				for _rs in range(rep_sk):
					if state.is_combat_over():
						break
					var rctx: Dictionary = {
						"card": selected,
						"target_enemy": _pick_random_alive_enemy(),
						"x_paid": state.energy if selected.definition.is_x_cost else 0,
						"is_repeat": true
					}
					ActionExecutor.execute_actions(selected.get_active_effects(state), self, rctx, events)
				_finalize_played_card_destination(selected, false, events)
		"discard_to_hand":
			if state.discard_pile.has(selected) and state.hand.size() < CombatState.MAX_HAND_SIZE:
				state.discard_pile.erase(selected)
				state.hand.append(selected)
				events.append({"type": "card_drawn", "card_id": selected.definition.id, "card_name": selected.get_display_name(), "card_uid": selected.uid})
		"discard_to_top_draw":
			if state.discard_pile.has(selected):
				state.discard_pile.erase(selected)
				state.draw_pile.append(selected)
				events.append({"type": "card_moved_to_draw_top", "card_id": selected.definition.id, "card_name": selected.get_display_name()})
		"transform_draw":
			var td_id: String = str(pending.get("into_card_id", "minion_dive_bomb"))
			var td_upg: bool = bool(pending.get("into_upgraded", false))
			var td_def: CardDefinition = card_db.get_card(td_id)
			var d_idx: int = state.draw_pile.find(selected)
			if td_def != null and d_idx >= 0:
				var old_dn: String = selected.get_display_name()
				var new_d := CardInstance.new(selected.uid, td_def, td_upg)
				state.draw_pile[d_idx] = new_d
				events.append({
					"type": "card_transformed",
					"card_uid": selected.uid,
					"from_card_name": old_dn,
					"into_card_id": td_def.id,
					"into_card_name": new_d.get_display_name()
				})
				on_card_generated_in_combat(td_def, events)
		"exhaust_draw":
			if state.draw_pile.has(selected):
				state.draw_pile.erase(selected)
				_move_card_to_exhaust(selected, "cleanse", events)
		"draw_to_hand":
			if state.draw_pile.has(selected) and state.hand.size() < CombatState.MAX_HAND_SIZE:
				state.draw_pile.erase(selected)
				state.hand.append(selected)
				events.append({"type": "card_drawn", "card_id": selected.definition.id, "card_name": selected.get_display_name(), "card_uid": selected.uid})
		_:
			exhaust_card_from_hand(selected, "hand_choice", events)
			ctx["last_exhausted_count"] = int(ctx.get("last_exhausted_count", 0)) + 1


func end_player_turn() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if state.phase != CombatState.Phase.PLAYER_TURN:
		return events

	events.append({"type": "player_turn_ended", "turn": state.turn_number})

	# 1. 回合结束前触发通用规则（惊逃随机打手牌攻击等）
	dispatch_trigger("on_turn_end", {"turn": state.turn_number}, events)

	# 1.5 故障机器人充能球回合末被动（闪电/冰霜/黑暗/玻璃）+ 冰雹风暴 + 吞噬暗影
	if not state.is_combat_over():
		_trigger_end_of_turn_orbs(events)
		var hail_v: int = state.player.get_status("hailstorm")
		if hail_v > 0 and state.has_orb_type("frost"):
			for e_h in state.enemies:
				if e_h.is_alive():
					apply_attack_damage(state.player, e_h, hail_v, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "hailstorm"})
		var cs_v: int = state.player.get_status("consuming_shadow")
		if cs_v > 0 and not state.orbs.is_empty():
			for _csi in range(cs_v):
				if not state.orbs.is_empty() and not state.is_combat_over():
					evoke_front_orb(1, events, true)
		# 所向无敌（i_am_invincible）：回合结束时若位于抽牌堆顶部，自动打出
		if not state.draw_pile.is_empty() and not state.is_combat_over():
			var top_d: CardInstance = state.draw_pile[state.draw_pile.size() - 1]
			if top_d.definition.id == "i_am_invincible":
				state.draw_pile.pop_back()
				_execute_card_play_pipeline(top_d, _pick_random_alive_enemy(), 0, 0, false, events)
		# 暗淡蓝点（pale_blue_dot）：本回合打牌 >= 5 下回合多抽
		var pbd_v: int = state.player.get_status("pale_blue_dot")
		if pbd_v > 0 and state.cards_played_this_turn >= 5:
			state.player.add_status("next_turn_draw", pbd_v)
		# 玩家自身灾厄（精神过载 Neurosurge）：回合末若灾厄 >= 当前生命则被斩杀
		var p_doom: int = state.player.get_status("doom")
		if p_doom > 0 and state.player.is_alive() and p_doom >= state.player.hp:
			apply_direct_hp_loss(state.player, state.player.hp, false, events)

	# 2. 覆甲（Plating）、金属化（Metallicize）、地壳（Crust）、星界姿态（Astral Stance）与符文铁匠符文在回合结束时结算
	if not state.runes.is_empty() and not state.is_combat_over():
		_trigger_end_of_turn_runes(events)
	if state.swordbox_ui_unlocked and not state.is_combat_over():
		_trigger_end_of_turn_swordbox(events)
	var p_crust_blk: int = state.player.get_status("crust")
	if p_crust_blk > 0 and not state.is_combat_over():
		state.player.block += p_crust_blk
		events.append({"type": "block_gained", "unit_id": state.player.id, "amount": p_crust_blk, "total_block": state.player.block})
	var p_astral: int = state.player.get_status("astral_stance")
	if p_astral > 0 and not state.is_combat_over():
		state.player.block += p_astral
		events.append({"type": "block_gained", "unit_id": state.player.id, "amount": p_astral, "total_block": state.player.block})
	var plating: int = state.player.get_status("plating")
	if plating > 0 and not state.is_combat_over():
		state.player.block += plating
		events.append({
			"type": "block_gained",
			"unit_id": state.player.id,
			"amount": plating,
			"total_block": state.player.block
		})
	var p_metal: int = state.player.get_status("metallicize")
	if p_metal > 0 and not state.is_combat_over():
		state.player.block += p_metal
		events.append({
			"type": "block_gained",
			"unit_id": state.player.id,
			"amount": p_metal,
			"total_block": state.player.block
		})

	# 2.5 知识恶魔「衰败」(Disintegration)、无厌沙虫「流沙倒计时」(Sandpit) 与 时砂「时滞账本」(deferred_dmg) 回合末结算
	var def_dmg_v: int = state.player.get_status("deferred_dmg")
	if def_dmg_v > 0 and state.player.is_alive():
		state.player.set_status("deferred_dmg", 0)
		events.append({"type": "status_changed", "unit_id": state.player.id, "status": "deferred_dmg", "delta": -def_dmg_v, "value": 0, "trigger": "deferred_settle"})
		apply_direct_hp_loss(state.player, def_dmg_v, false, events)
	var disint: int = state.player.get_status("disintegration")
	if disint > 0 and state.player.is_alive():
		apply_direct_hp_loss(state.player, disint, false, events)
	var sandpit_v: int = state.player.get_status("sandpit")
	if sandpit_v > 0 and state.player.is_alive():
		var next_sp: int = state.player.add_status("sandpit", -1)
		events.append({"type": "status_changed", "unit_id": state.player.id, "status": "sandpit", "delta": -1, "value": next_sp, "trigger": "sandpit_tick"})
		if next_sp <= 0:
			apply_direct_hp_loss(state.player, 999, false, events)

	# 3. 消耗堆中携带回合末被动规则的卡牌（如彼岸咆哮）+ 全量宝物回合结束钩子
	_trigger_exhaust_pile_end_turn_passives(events)
	RelicEffectEngine.on_turn_end(self, events)

	if _check_combat_end(events):
		events_emitted.emit(events)
		return events

	# 4. 剩余手牌处理（灼伤回合末扣血、虚无/恶咒牌消耗、保留/汇流/计划妥当/星界姿态留手，其余进弃牌堆）
	var keep_all: bool = (state.player.get_status("well_laid_plans") > 0 or state.retain_hand_this_turn or state.player.get_status("astral_stance") > 0)
	var retained_hand: Array[CardInstance] = []
	while not state.hand.is_empty():
		var c: CardInstance = state.hand.pop_back()
		c.free_this_turn = false
		c.sly_this_turn = false
		if state.extra_turn_queued:
			_move_card_to_exhaust(c, "extra_turn", events)
			continue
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

	# 6. 敌人回合（若触发佩尔之眼额外回合则跳过敌人回合直接开启新玩家回合！）
	if state.extra_turn_queued:
		state.extra_turn_queued = false
	else:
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

	# 0. 若卡牌带有特殊出牌前置条件（如华丽收场：抽牌堆为空）且当前已满足可打出，或已蓄满充能/已被强化，亮金黄边框提示最佳时机
	if not card.definition.play_conditions.is_empty():
		return true
	if card.is_charged(state) or card.enhance_stacks > 0:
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
		state.player.status_meta[str(sid)] = {
			"name": str(info["name"]),
			"icon_template": str(info.get("icon_template", str(sid)))
		}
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
	var prev_def_block: int = defender.block
	var blocked: int = mini(defender.block, eff_amount)
	defender.block -= blocked
	var hp_damage: int = eff_amount - blocked
	if not defender.is_player and prev_def_block > 0 and defender.block == 0 and attacker != null and attacker.is_player:
		RelicEffectEngine.on_enemy_block_broken(self, defender, events)

	# 倒映（Reflect）：玩家格挡掉的攻击伤害反弹给攻击者
	if defender.is_player and blocked > 0 and defender.get_status("reflect") > 0 and attacker != null and not attacker.is_player and attacker.is_alive():
		apply_attack_damage(defender, attacker, blocked, events)

	# 亡灵契约师奥斯提（Die For You）：存活的奥斯提优先替玩家承受未格挡攻击伤害，溢出部分才扣到玩家身上！
	if defender.is_player and hp_damage > 0 and attacker != null and not attacker.is_player and state.is_osty_alive():
		var osty_take: int = mini(state.osty_hp, hp_damage)
		state.osty_hp -= osty_take
		hp_damage -= osty_take
		events.append({
			"type": "osty_damaged",
			"amount": osty_take,
			"osty_hp": state.osty_hp,
			"osty_max_hp": state.osty_max_hp,
			"osty_died": (state.osty_hp <= 0)
		})
		if state.osty_hp <= 0:
			state.any_death_combat += 1
		# 亡灵精通（necro_mastery）：奥斯提失去生命时，所有敌人失去等量生命
		if osty_take > 0 and defender.get_status("necro_mastery") > 0:
			for e_nm in state.enemies:
				if e_nm.is_alive():
					e_nm.hp = maxi(0, e_nm.hp - osty_take)
					events.append({
						"type": "damage_dealt",
						"source_id": "osty",
						"target_id": e_nm.id,
						"raw_amount": osty_take,
						"blocked": 0,
						"hp_damage": osty_take,
						"target_hp": e_nm.hp,
						"target_block": e_nm.block,
						"is_aoe": true,
						"aoe_wave": 0,
						"aoe_card_id": "necro_mastery"
					})
					if e_nm.hp <= 0:
						_handle_enemy_zero_hp(e_nm, events)

	# 缓冲（Buffer）：阻止下 1 次玩家受到的生命值损伤
	if defender.is_player and hp_damage > 0 and defender.get_status("buffer") > 0:
		var next_buf: int = defender.add_status("buffer", -1)
		hp_damage = 0
		events.append({"type": "status_changed", "unit_id": defender.id, "status": "buffer", "delta": -1, "value": next_buf, "trigger": "buffer_blocked"})

	# 缓释（stagger_shield）：将未格挡伤害推迟转入【时滞（deferred_dmg）】账本，当回合不直接扣血！
	if defender.is_player and hp_damage > 0 and defender.get_status("stagger_shield") > 0:
		var stg_cur: int = defender.get_status("stagger_shield")
		var stg_abs: int = mini(stg_cur, hp_damage)
		var stg_left: int = defender.add_status("stagger_shield", -stg_abs)
		hp_damage -= stg_abs
		var new_def_d: int = defender.add_status("deferred_dmg", stg_abs)
		events.append({"type": "status_changed", "unit_id": defender.id, "status": "stagger_shield", "delta": -stg_abs, "value": stg_left, "trigger": "stagger_absorb"})
		events.append({"type": "status_changed", "unit_id": defender.id, "status": "deferred_dmg", "delta": stg_abs, "value": new_def_d, "trigger": "stagger_absorb"})
		dispatch_trigger("on_deferred_gained", {"amount": stg_abs, "total": new_def_d}, events)

	# 律动残余：单回合最大失血上限保护
	if defender.is_player and hp_damage > 0:
		hp_damage = RelicEffectEngine.clamp_player_hp_loss(state, hp_damage)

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
					events.append({"type": "status_card_added", "card_id": "wound", "card_name": "伤口", "count": 1, "pile": "discard"})
			dispatch_trigger("on_hp_lost", {
				"amount": hp_damage,
				"from_card": false,
				"is_player_turn": state.phase == CombatState.Phase.PLAYER_TURN
			}, events)
			RelicEffectEngine.on_player_hp_lost(self, hp_damage, events)
		# 触发玩家受击规则（如火焰屏障反伤）、荆棘反伤、棘刺符文反伤与地壳剥落反震
		if attacker != null and not attacker.is_player:
			var thorns: int = defender.get_status("thorns")
			if thorns > 0 and attacker.is_alive():
				apply_attack_damage(defender, attacker, thorns, events)
			for rn_sp in state.runes:
				if str(rn_sp.get("type", "")) == "spiculum" and attacker.is_alive():
					var sp_pot: int = maxi(1, int(rn_sp.get("potency", 3)))
					apply_attack_damage(defender, attacker, sp_pot, events)
			if amount >= 8 and defender.get_status("crust") > 0:
				var next_cr: int = defender.add_status("crust", -1)
				state.crust_consumed_combat += 1
				events.append({"type": "status_changed", "unit_id": defender.id, "status": "crust", "delta": -1, "value": next_cr, "trigger": "crust_shed"})
				if attacker.is_alive():
					apply_attack_damage(defender, attacker, 4, events)
				var sc_v: int = defender.get_status("seismic_core")
				if sc_v > 0:
					for ec_s in state.enemies:
						if ec_s.is_alive():
							apply_attack_damage(defender, ec_s, sc_v, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "seismic_core"})
				dispatch_trigger("on_crust_consumed", {"amount": 1}, events)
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
					"source_id": "thorns",
					"attacker_unit_id": defender.id,
					"target_id": attacker.id,
					"raw_amount": e_thorns,
					"blocked": t_blk,
					"hp_damage": t_hp,
					"target_hp": attacker.hp,
					"target_block": attacker.block,
					"indirect_kind": "thorns"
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
		# 愚者插箭三击自动震落（3-hit Dislodge）：攻击插有箭矢的存活敌人累计每满 3 次自动震落归还 1 支箭！
		elif attacker != null and attacker.is_player and eff_amount > 0 and defender.get_status("impaled_arrows") > 0:
			var imp_hits: int = int(state.enemy_impaled_hit_counter.get(defender.id, 0)) + 1
			if imp_hits >= 3:
				state.enemy_impaled_hit_counter[defender.id] = 0
				dislodge_arrows_from_enemy(defender, 1, events, "three_hits")
			else:
				state.enemy_impaled_hit_counter[defender.id] = imp_hits
		# 磁极力场（magnetized）：命中磁化敌人时吸取 2 点护甲并对其余磁化敌人传导 50% 溅射伤害！
		if attacker != null and attacker.is_player and eff_amount > 0 and defender.get_status("magnetized") > 0 and not bool(extra_event_meta.get("is_magnetic_splash", false)):
			var drain_b: int = 2
			if defender.block > 0:
				defender.block = maxi(0, defender.block - mini(defender.block, drain_b))
			if attacker.is_alive():
				attacker.block += drain_b
				events.append({"type": "block_gained", "unit_id": attacker.id, "amount": drain_b, "total_block": attacker.block})
			var splash_dmg: int = maxi(1, int(eff_amount / 2))
			for m_ally in state.enemies:
				if m_ally != defender and m_ally.is_alive() and m_ally.get_status("magnetized") > 0:
					apply_attack_damage(attacker, m_ally, splash_dmg, events, {"is_magnetic_splash": true})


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
	advance_gambler_contracts("discards", 1, events)
	if state.phase == CombatState.Phase.PLAYER_TURN:
		RelicEffectEngine.on_card_discarded(self, events)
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
	var eff_loss: int = RelicEffectEngine.clamp_player_hp_loss(state, amount) if unit.is_player else amount
	if eff_loss <= 0:
		return
	unit.hp = maxi(0, unit.hp - eff_loss)
	events.append({
		"type": "hp_lost",
		"unit_id": unit.id,
		"amount": eff_loss,
		"from_card": from_card,
		"unit_hp": unit.hp
	})

	if unit.is_player and unit.is_alive():
		state.hp_loss_count_turn += 1
		state.hp_loss_count_combat += 1
		# 通过通用 ECA 规则总线派发失血事件（撕裂/狱火等全由配置驱动，零硬编码！）
		dispatch_trigger("on_hp_lost", {
			"amount": eff_loss,
			"from_card": from_card,
			"is_player_turn": state.phase == CombatState.Phase.PLAYER_TURN or state.phase == CombatState.Phase.PENDING_HAND_CHOICE
		}, events)
		RelicEffectEngine.on_player_hp_lost(self, eff_loss, events)


static func _is_negative_status(status_id: String, delta: int) -> bool:
	if status_id == "temp_strength_down":
		return delta > 0
	if status_id in ["strength", "dexterity", "focus"]:
		return delta < 0
	if delta <= 0:
		return false
	return status_id in [
		"vulnerable", "weak", "frail", "poison", "doom", "debilitate", "strangle", "no_draw",
		"sic_em", "oblivion",
		"ringing", "sloth", "mind_rot", "disintegration", "sandpit",
		"dampen", "hex", "slow",
		"stasis", "resonance", "magnetized", "trick_bomb", "burn_mark", "frost_mark", "deferred_dmg",
		"impaled_arrows", "oil", "tremor"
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

	# 特殊语义：本回合降低敌人力量（如弱化之触 / 凌虐 / 尖啸 / 下砸 / 星灭）需同时记录回合末恢复量，
	# 并与所有其他负面状态一样统一触发血肉戏法（Sleight of Flesh）与 on_status_applied 事件！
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
		_trigger_sleight_of_flesh(unit, status_id, delta, events)
		if delta > 0:
			dispatch_trigger("on_status_applied", {
				"unit_id": unit.id,
				"target_side": "player" if unit.is_player else "enemy",
				"status": status_id,
				"amount": delta,
				"value": next_s
			}, events)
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

	if status_id == "temp_focus":
		var next_f: int = unit.add_status("focus", delta)
		unit.add_status("temp_focus", delta)
		events.append({
			"type": "status_changed",
			"unit_id": unit.id,
			"status": "focus",
			"delta": delta,
			"value": next_f,
			"trigger": trigger_tag
		})
		return

	# 异蛇头骨（中毒 +1）/ 损毁头盔（首次力量翻倍）/ 不安油灯（首次敌方负面翻倍）
	if trigger_tag != "relic":
		if status_id == "poison" and delta > 0 and not unit.is_player:
			delta += state.get_relic_effect_int("bonus_poison_applied")
		if status_id == "strength" and delta > 0 and unit.is_player:
			if RelicEffectEngine.consume_first_strength_double(state, events):
				delta *= 2
		if _is_negative_status(status_id, delta) and not unit.is_player and delta > 0:
			if RelicEffectEngine.consume_first_debuff_double(state, events):
				delta *= 2

	var new_val: int = unit.add_status(status_id, delta)
	events.append({
		"type": "status_changed",
		"unit_id": unit.id,
		"status": status_id,
		"delta": delta,
		"value": new_val,
		"trigger": trigger_tag
	})

	# 灾厄（Doom）施加联动：标记本回合施加过灾厄 + 厄运之衣(Shroud)加格挡
	if status_id == "doom" and delta > 0 and not unit.is_player:
		state.doom_applied_this_turn = true
		var shroud_v: int = state.player.get_status("shroud")
		if shroud_v > 0:
			state.player.block += shroud_v
			events.append({"type": "block_gained", "unit_id": state.player.id, "amount": shroud_v, "total_block": state.player.block})

	# 共振过载（resonance）：叠满 10 层当场震碎敌方全部护甲并炸出 20(+增幅) 点音爆伤害！
	if status_id == "resonance" and delta > 0 and not unit.is_player and unit.is_alive():
		_check_and_trigger_resonance_burst(unit, events)

	# 冰火融毁（burn_mark + frost_mark）：敌人同时拥有火印与霜印时 1:1 碰撞抵消发生穿甲爆炸！
	if (status_id == "burn_mark" or status_id == "frost_mark") and delta > 0 and not unit.is_player and unit.is_alive():
		_check_and_trigger_elemental_meltdown(unit, events)

	if status_id in ["melody_wah", "melody_cho", "melody_ki"] and delta > 0 and unit.is_player:
		state.melody_ui_unlocked = true
	if status_id in ["elem_ignis", "elem_terra", "elem_aqua"] and delta > 0 and unit.is_player:
		state.runes_ui_unlocked = true
	if status_id in ["combat_gold", "active_contracts"] and delta > 0 and unit.is_player:
		state.gambler_ui_unlocked = true

	# 【剑匣剑尊 · 藏锋】剑痕破绽（sword_mark）：敌人身上叠满 5 层当场崩裂，造成 12(+deep_scar) 点无视格挡直伤并恢复 1 点能量！
	if status_id == "sword_mark" and delta > 0 and not unit.is_player and unit.is_alive() and unit.get_status("sword_mark") >= 5:
		while unit.is_alive() and unit.get_status("sword_mark") >= 5 and not state.is_combat_over():
			var cur_sm: int = unit.get_status("sword_mark")
			var rem_sm: int = cur_sm - 5
			unit.set_status("sword_mark", rem_sm)
			events.append({"type": "status_changed", "unit_id": unit.id, "status": "sword_mark", "delta": -5, "value": rem_sm, "trigger": "sword_mark_burst"})
			var burst_dmg: int = 12 + (state.player.get_status("deep_scar") if state.player != null else 0)
			unit.hp = maxi(0, unit.hp - burst_dmg)
			events.append({
				"type": "damage_dealt",
				"source_id": "sword_mark",
				"target_id": unit.id,
				"raw_amount": burst_dmg,
				"blocked": 0,
				"hp_damage": burst_dmg,
				"target_hp": unit.hp,
				"target_block": unit.block
			})
			state.energy += 1
			events.append({"type": "energy_changed", "delta": 1, "energy": state.energy})
			events.append({"type": "sword_mark_burst", "target_id": unit.id, "damage": burst_dmg})
			if unit.hp <= 0:
				_handle_enemy_zero_hp(unit, events)
			if not state.is_combat_over():
				dispatch_trigger("on_sword_mark_burst", {"enemy_id": unit.id, "damage": burst_dmg}, events)

	# 先知预言天罚（prophecy）：叠满 10 层当场自动降下终命神罚（每层 4 点全体伤害）并赐予 1 张《启示》！
	if status_id == "prophecy" and delta > 0 and unit.is_player and unit.get_status("prophecy") >= 10:
		var pr_now: int = unit.get_status("prophecy")
		unit.set_status("prophecy", 0)
		events.append({"type": "status_changed", "unit_id": unit.id, "status": "prophecy", "delta": -pr_now, "value": 0, "trigger": "prophecy_judgment"})
		var judge_d: int = pr_now * 4
		for ep_j in state.enemies:
			if ep_j.is_alive():
				apply_attack_damage(state.player, ep_j, judge_d, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "prophecy"})
		if card_db != null:
			var rev_d: CardDefinition = card_db.get_card("prophet_revelation")
			if rev_d != null:
				create_card_into_pile(rev_d, "hand", false, events, false)

	# 血肉戏法（Sleight of Flesh）：每当你给予敌人负面状态时，使其受到非攻击直接伤害（受格挡吸收，不吃力量/易伤/荆棘/涂毒递归！）
	_trigger_sleight_of_flesh(unit, status_id, delta, events)

	# 派发通用 on_status_applied 事件（例如凶恶：怪物得易伤 -> 抽牌，或任意配置动作！）
	if delta > 0:
		dispatch_trigger("on_status_applied", {
			"unit_id": unit.id,
			"target_side": "player" if unit.is_player else "enemy",
			"status": status_id,
			"amount": delta,
			"value": new_val
		}, events)


func _trigger_sleight_of_flesh(unit: UnitState, status_id: String, delta: int, events: Array[Dictionary]) -> void:
	if unit == null or unit.is_player or not unit.is_alive():
		return
	if not _is_negative_status(status_id, delta):
		return
	if state.player == null or not state.player.is_alive():
		return
	var sof_dmg: int = state.player.get_status("sleight_of_flesh")
	if sof_dmg <= 0:
		return
	var dmg: int = sof_dmg
	if unit.get_status("intangible") > 0 and dmg > 1:
		dmg = 1
	var blocked: int = mini(unit.block, dmg)
	unit.block -= blocked
	var hp_dmg: int = maxi(0, dmg - blocked)
	unit.hp = maxi(0, unit.hp - hp_dmg)
	events.append({
		"type": "damage_dealt",
		"source_id": "sleight_of_flesh",
		"indirect_kind": "sleight_of_flesh",
		"target_id": unit.id,
		"raw_amount": dmg,
		"blocked": blocked,
		"hp_damage": hp_dmg,
		"target_hp": unit.hp,
		"target_block": unit.block,
		"trigger_status": status_id
	})
	if hp_dmg > 0 and unit.hp > 0:
		_check_enemy_plow_stun_threshold(unit, events)
	if unit.hp <= 0:
		_handle_enemy_zero_hp(unit, events)


func draw_cards(count: int, events: Array[Dictionary]) -> void:
	if count <= 0:
		return
	begin_draw_batch()
	for _i in range(count):
		if _draw_single_card_raw(events) == null:
			break
	end_draw_batch(events)


func draw_single_card(events: Array[Dictionary]) -> CardInstance:
	begin_draw_batch()
	var drawn: CardInstance = _draw_single_card_raw(events)
	end_draw_batch(events)
	return drawn


func _draw_single_card_raw(events: Array[Dictionary]) -> CardInstance:
	if state.player.get_status("no_draw") > 0:
		return null
	if state.hand.size() >= CombatState.MAX_HAND_SIZE:
		return null
	var drawn: CardInstance = _pop_top_draw_card(events)
	if drawn == null:
		return null
	state.hand.append(drawn)
	state.cards_drawn_this_combat += 1
	if not _is_initial_turn_draw:
		state.cards_drawn_this_turn += 1
	if drawn.definition.uses_stars():
		state.stars_ui_unlocked = true
	if drawn.definition.uses_orbs():
		_ensure_orb_slots_unlocked()
	# 虚空（Void）状态牌抽到时失去 1 点能量
	if drawn.definition.id == "void":
		state.energy = maxi(0, state.energy - 1)
		events.append({"type": "energy_changed", "delta": -1, "energy": state.energy})
	# 王者之拳（Kingly Punch）：每次抽到伤害永久 +4/+6；王者之踢（Kingly Kick）：每次抽到耗能 -1
	if drawn.definition.id == "kingly_punch":
		drawn.bonus_damage += (6 if drawn.is_effectively_upgraded(state) else 4)
	elif drawn.definition.id == "kingly_kick":
		drawn.combat_cost_modifier -= 1
	# 混乱（Confused，如异蛇之眼）：抽到可打出的非 X 费卡牌时，将其基础耗能随机变为 0~3 点
	if state.player.get_status("confused") > 0 and not drawn.definition.unplayable and not drawn.definition.is_x_cost and drawn.get_base_cost(state) >= 0:
		drawn.confused_cost_override = rng.randi_range(0, 3)
	events.append({
		"type": "card_drawn",
		"card_id": drawn.definition.id,
		"card_name": drawn.get_display_name(),
		"card_uid": drawn.uid
	})
	# 迭代（Iteration）：每回合第一次抽到状态牌时抽 N 张牌；同时对状态牌与废渣衍生牌派发一等公民事件 on_status_drawn！
	if drawn.definition.type == "status" or drawn.definition.id in ["m2_tok_slag", "m2_tok_omen"]:
		state.status_drawn_this_turn += 1
		var iter_v: int = state.player.get_status("iteration")
		if iter_v > 0 and state.status_drawn_this_turn == 1 and drawn.definition.type == "status":
			draw_cards(iter_v, events)
		dispatch_trigger("on_status_drawn", {
			"card_id": drawn.definition.id,
			"card_uid": drawn.uid,
			"count_turn": state.status_drawn_this_turn
		}, events)
	# 书页风暴（Pagestorm）：每当抽到虚无牌时抽 N 张牌
	if drawn.is_ethereal(state):
		var ps_v: int = state.player.get_status("pagestorm")
		if ps_v > 0:
			draw_cards(ps_v, events)
	# 派发抽牌触发（如地狱狂徒抽到含“打击”牌自动打出、速行者回合进行中抽牌群伤、腐蚀波抽牌上毒）
	dispatch_trigger("on_card_drawn", {
		"card_id": drawn.definition.id,
		"card_uid": drawn.uid,
		"card_type": drawn.definition.type,
		"card_name": drawn.definition.name,
		"card_instance": drawn,
		"is_ethereal": drawn.is_ethereal(state),
		"during_turn": not _is_initial_turn_draw
	}, events)
	return drawn


func exhaust_card_from_hand(card: CardInstance, reason: String, events: Array[Dictionary]) -> void:
	if card == null:
		return
	state.hand.erase(card)
	_move_card_to_exhaust(card, reason, events)


func create_card_into_pile(def: CardDefinition, pile: String, free_this_turn: bool, events: Array[Dictionary], is_upgraded: bool = false, is_ethereal_override: bool = false) -> CardInstance:
	var inst := CardInstance.new(_next_card_uid, def, is_upgraded)
	_next_card_uid += 1
	inst.free_this_turn = free_this_turn
	if is_ethereal_override:
		inst.ethereal_combat = true
	var actual_pile: String = "discard"
	match pile:
		"hand":
			if state.hand.size() < CombatState.MAX_HAND_SIZE:
				state.hand.append(inst)
				actual_pile = "hand"
				events.append({"type": "card_drawn", "card_id": def.id, "card_name": inst.get_display_name(), "card_uid": inst.uid})
			else:
				state.discard_pile.append(inst)
				actual_pile = "discard"
		"draw", "draw_top":
			state.draw_pile.append(inst)
			actual_pile = "draw"
		_:
			state.discard_pile.append(inst)
			actual_pile = "discard"
	events.append({
		"type": "card_created",
		"card_id": def.id,
		"card_name": inst.get_display_name(state),
		"card_type": def.type,
		"card_uid": inst.uid,
		"upgraded": is_upgraded,
		"pile": actual_pile,
		"requested_pile": pile
	})
	on_card_generated_in_combat(def, events)
	return inst


func on_card_generated_in_combat(def: CardDefinition, events: Array[Dictionary]) -> void:
	## 统一「战斗中生成/变化出新牌」权威回调：
	## 无论直接造牌（create_card_into_pile）还是变化牌（下去！/冲锋！！/原始力量等），均视为生成新牌，
	## 统一累计 cards_generated_combat（超质量体伤害加成）并触发创世之柱、武器库、烟囱、化废为宝、火箭飞拳联动！
	if def == null:
		return
	if def.uses_stars():
		state.stars_ui_unlocked = true
	if def.uses_orbs():
		_ensure_orb_slots_unlocked()
	state.cards_generated_combat += 1
	if state.player != null and state.player.is_alive():
		var poc_v: int = state.player.get_status("pillar_of_creation")
		if poc_v > 0:
			state.player.block += poc_v
			events.append({"type": "block_gained", "unit_id": state.player.id, "amount": poc_v, "total_block": state.player.block})
		var ars_v: int = state.player.get_status("arsenal")
		if ars_v > 0:
			apply_status_to_unit(state.player, "strength", ars_v, "arsenal", events)
		# 生成状态牌联动：烟囱(Smokestack)群伤 / 化废为宝(Trash to Treasure)生成随机球 / 火箭飞拳减费
		if def.type == "status":
			var sm_v: int = state.player.get_status("smokestack")
			if sm_v > 0:
				for e_s in state.enemies:
					if e_s.is_alive():
						apply_attack_damage(state.player, e_s, sm_v, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "smokestack"})
			var ttt_v: int = state.player.get_status("trash_to_treasure")
			if ttt_v > 0:
				var pool_o: Array[String] = ["lightning", "frost", "dark", "plasma", "glass"]
				for _ti in range(ttt_v):
					channel_orb(pool_o[rng.randi_range(0, pool_o.size() - 1)], events)
			for p_ref in [state.hand, state.draw_pile, state.discard_pile]:
				for rp_c in p_ref:
					if (rp_c as CardInstance).definition.id == "rocket_punch":
						(rp_c as CardInstance).temp_cost_modifier -= 1


func pick_random_card_def(card_type_filter: String = "any") -> CardDefinition:
	## 战斗内随机生成卡牌（光谱偏移/虚空之唤/创造性AI/类星体等）：
	## 仅从合法可打出的单人正式卡牌池抽取（排除状态牌、诅咒、基础打击/防御、先古牌与联机专属卡）
	var raw_pool: Array[CardDefinition] = card_db.get_all_cards(false) if card_type_filter == "any" else card_db.get_cards_by_type(card_type_filter, false)
	var pool: Array[CardDefinition] = []
	var filter_pools: Array[String] = state.allowed_card_pools if (state != null and not state.allowed_card_pools.is_empty()) else CardSynergyService.STANDARD_ALLOWED_POOLS
	for def in raw_pool:
		if def == null or def.unplayable:
			continue
		var cpool: String = def.get_card_pool()
		if def.multiplayer_only or cpool == "coop":
			continue
		if not (cpool in filter_pools):
			continue
		if def.rarity in ["starter", "basic", "status", "token", "ancient"]:
			continue
		if CardSynergyService.is_basic_excluded_card(def.id):
			continue
		pool.append(def)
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
		events: Array[Dictionary],
		x_star_paid: int = 0,
		played_hand_idx: int = -1,
		played_was_edge: bool = false,
		is_auto_played: bool = false
	) -> void:
	var prev_cards_played: int = state.cards_played_this_turn
	var prev_type: String = state.last_played_type
	var is_eth: bool = card.is_ethereal(state)
	state.cards_played_this_turn += 1
	card.played_count_this_turn += 1
	if card.definition.id == "m2_broken_blade":
		state.broken_blades_played_turn += 1
	if card.definition.type == "attack":
		state.attacks_played_this_turn += 1
		if prev_type == "skill":
			state.alt_chain_this_turn += 1
		elif prev_type.is_empty():
			state.alt_chain_this_turn = 1
		else:
			state.alt_chain_this_turn = 1
	elif card.definition.type == "skill":
		state.skills_played_this_turn += 1
		if prev_type == "attack":
			state.alt_chain_this_turn += 1
		elif prev_type.is_empty():
			state.alt_chain_this_turn = 1
		else:
			state.alt_chain_this_turn = 1
	elif card.definition.type == "power":
		state.powers_played_this_turn += 1
	if is_eth:
		state.ethereal_played_combat += 1
	if card.definition.id == "rocket_punch":
		card.temp_cost_modifier = 0
	var alt_triggered: bool = (card.definition.type == "attack" and prev_type == "skill") or (card.definition.type == "skill" and prev_type == "attack")
	var pair_triggered: bool = (not state.recent_played_costs.is_empty() and state.recent_played_costs[state.recent_played_costs.size() - 1] == cost)
	var straight_triggered: bool = false
	if state.recent_played_costs.size() >= 2:
		var c_m2: int = state.recent_played_costs[state.recent_played_costs.size() - 2]
		var c_m1: int = state.recent_played_costs[state.recent_played_costs.size() - 1]
		if (c_m1 - c_m2 == 1 and cost - c_m1 == 1) or (c_m2 - c_m1 == 1 and c_m1 - cost == 1):
			straight_triggered = true
	state.recent_played_costs.append(cost)
	state.last_play_was_pair = pair_triggered
	state.last_play_was_straight = straight_triggered
	if pair_triggered:
		state.poker_pairs_this_turn += 1
	if straight_triggered:
		state.poker_straights_this_turn += 1

	events.append({
		"type": "card_played",
		"card_id": card.definition.id,
		"card_name": card.get_display_name(),
		"card_uid": card.uid,
		"card_type": card.definition.type,
		"card_target": card.get_effective_target(state),
		"target_enemy_id": target_enemy.id if target_enemy != null else "",
		"vfx_preset": card.definition.vfx_preset,
		"cost": cost,
		"energy_left": state.energy,
		"auto_played": is_auto_played,
		"will_exhaust": force_exhaust or card.is_exhaust_self(state) or (card.definition.type == "skill" and state.player != null and state.player.get_status("corruption") > 0)
	})

	var ctx: Dictionary = {
		"card": card,
		"target_enemy": target_enemy,
		"x_paid": x_paid,
		"x_star_paid": x_star_paid,
		"prev_cards_played": prev_cards_played,
		"played_hand_idx": played_hand_idx,
		"played_was_edge": played_was_edge,
		"played_is_pair": pair_triggered,
		"played_is_straight": straight_triggered
	}
	var suspended: bool = ActionExecutor.execute_actions(card.get_active_effects(state), self, ctx, events)
	_apply_card_oil_infusions(card, target_enemy, events)
	_process_card_poker_suit(card, target_enemy, events)
	if card.definition.type == "attack" and state.unsheathed_swords > 0 and not state.is_combat_over():
		_trigger_unsheathed_sword_chase(target_enemy, events)

	# 招架（Parry）：打出君王之剑时获得格挡
	if card.definition.id == "sovereign_blade" and state.player.get_status("parry") > 0:
		var parry_blk: int = state.player.get_status("parry")
		state.player.block += parry_blk
		events.append({"type": "block_gained", "unit_id": state.player.id, "amount": parry_blk, "total_block": state.player.block})

	# 重放（Replay / 剑圣 / 回响形态 / 信号增强 / 通用下牌双发 next_card_double）：自动额外执行一次卡牌效果
	if not suspended and not state.is_combat_over():
		var extra_replays: int = card.replay_count
		if card.definition.id == "sovereign_blade":
			extra_replays += state.player.get_status("sword_sage")
		if prev_cards_played < state.player.get_status("echo_form"):
			extra_replays += 1
		if card.definition.type == "power" and state.player.get_status("signal_boost") > 0:
			extra_replays += 1
			state.player.add_status("signal_boost", -1)
		if state.player.get_status("next_card_double") > 0:
			extra_replays += 1
			var ncd_left: int = state.player.add_status("next_card_double", -1)
			events.append({"type": "status_changed", "unit_id": state.player.id, "status": "next_card_double", "delta": -1, "value": ncd_left})
		for _rp in range(extra_replays):
			if state.is_combat_over():
				break
			var rep_tgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else _pick_random_alive_enemy()
			var rctx: Dictionary = {"card": card, "target_enemy": rep_tgt, "x_paid": x_paid, "x_star_paid": x_star_paid, "is_repeat": true, "prev_cards_played": prev_cards_played, "played_hand_idx": played_hand_idx, "played_was_edge": played_was_edge}
			ActionExecutor.execute_actions(card.get_active_effects(state), self, rctx, events)
			if card.definition.id == "sovereign_blade" and state.player.get_status("parry") > 0:
				var pb2: int = state.player.get_status("parry")
				state.player.block += pb2
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": pb2, "total_block": state.player.block})

	# 符文铁匠强化消耗与滞留锁：打出后若有滞留锁则消耗锁保留强化，否则消耗强化层数
	if card.enhance_stacks > 0:
		if card.stasis_locked:
			card.stasis_locked = false
		else:
			card.enhance_stacks = 0
	# 蛇教赌徒出牌契约推进
	advance_gambler_contracts("cards_played", 1, events)

	# 记录本张已打出的卡牌类型与费用，供后续节奏连段与倒带牌查询
	state.last_played_type = card.definition.type
	state.last_played_cost = cost
	if card.definition.type != "power" and card.definition.type != "status" and not card.definition.unplayable:
		state.last_non_power_played_id = card.definition.id
		state.last_non_power_played_upg = card.upgraded
	# 时间闭环（time_loop）：每回合打出的第 1 张非能力非消耗牌自动倒带放回抽牌堆顶并本场耗能 -1
	if state.player != null and state.player.get_status("time_loop") > 0 and not state.time_loop_used_this_turn:
		if card.definition.type in ["attack", "skill"] and not force_exhaust and not card.is_exhaust_self(state):
			state.time_loop_used_this_turn = true
			card.combat_cost_modifier -= 1
			ctx["put_self_to_top_draw"] = true

	# 首张小刀伤害结算后再递增 shivs_played_this_turn，确保幻影之刃首刀增伤与预览 100% 同源
	if card.definition.type == "attack" and card.definition.name.contains("小刀"):
		state.shivs_played_this_turn += 1

	# 三大新职业全局出牌被动联动
	if not state.is_combat_over() and state.player != null and state.player.is_alive():
		if card.definition.type == "power":
			var sub_v: int = state.player.get_status("subroutine")
			if sub_v > 0:
				state.energy += sub_v
				events.append({"type": "energy_changed", "delta": sub_v, "energy": state.energy})
			var stm_v: int = state.player.get_status("storm")
			for _si in range(stm_v):
				channel_orb("lightning", events)
		var st_v: int = state.player.get_status("the_sealed_throne")
		if st_v > 0:
			gain_stars(st_v, events)
		var mono_v: int = state.player.get_status("monologue")
		if mono_v > 0:
			apply_status_to_unit(state.player, "temp_strength", mono_v, "monologue", events)
		var dm_v: int = state.player.get_status("danse_macabre")
		if dm_v > 0 and cost >= 2:
			state.player.block += dm_v
			events.append({"type": "block_gained", "unit_id": state.player.id, "amount": dm_v, "total_block": state.player.block})
		var soa_v: int = state.player.get_status("spirit_of_ash")
		if soa_v > 0 and is_eth:
			state.player.block += soa_v
			events.append({"type": "block_gained", "unit_id": state.player.id, "amount": soa_v, "total_block": state.player.block})
		if card.definition.id == "soul":
			var dl_v: int = state.player.get_status("devour_life")
			if dl_v > 0:
				summon_osty(dl_v, events)
			var hnt_v: int = state.player.get_status("haunt")
			if hnt_v > 0:
				var rnd_e_h: UnitState = _pick_random_alive_enemy()
				if rnd_e_h != null:
					rnd_e_h.hp = maxi(0, rnd_e_h.hp - hnt_v)
					events.append({"type": "damage_dealt", "source_id": "haunt", "target_id": rnd_e_h.id, "raw_amount": hnt_v, "blocked": 0, "hp_damage": hnt_v, "target_hp": rnd_e_h.hp, "target_block": rnd_e_h.block})
					if rnd_e_h.hp <= 0:
						_handle_enemy_zero_hp(rnd_e_h, events)
		# 湮灭（Oblivion）：本回合每打出一张牌给带湮灭标记的敌人加灾厄
		for e_ob in state.enemies:
			if e_ob.is_alive() and e_ob.get_status("oblivion") > 0:
				apply_status_to_unit(e_ob, "doom", e_ob.get_status("oblivion"), "oblivion", events)
		# 如此甚好（Make It So）：本回合每打出 3 张技能牌，从弃牌堆/抽牌堆回手
		if card.definition.type == "skill" and state.skills_played_this_turn > 0 and state.skills_played_this_turn % 3 == 0:
			_recall_cards_by_id_to_hand("make_it_so", events)
		# 得力助手（Right Hand Hand）：每打出 >= 2 费牌，从弃牌堆放回手牌
		if cost >= 2:
			_recall_cards_by_id_to_hand("right_hand_hand", events)
		# 野性（Feral）：每回合第一张 0 费攻击牌放回手牌
		if card.definition.type == "attack" and cost == 0 and state.player.get_status("feral") > 0 and not state.feral_used_this_turn:
			state.feral_used_this_turn = true
			ctx["return_self_to_hand"] = true
		# 初始宝物通用出牌钩子（如零域指虎：每回合打出的第 1 张 0 费牌额外抽 1 张牌）
		if cost == 0:
			var prev_zero_plays: int = state.zero_cost_played_this_turn
			state.zero_cost_played_this_turn += 1
			if prev_zero_plays == 0:
				for relic in state.active_relics:
					var effs: Dictionary = relic.get("effects", {})
					var z_draw: int = int(effs.get("first_zero_cost_draw_per_turn", 0))
					if z_draw > 0:
						draw_cards(z_draw, events)
						events.append({
							"type": "relic_triggered",
							"relic_id": str(relic.get("id", "")),
							"relic_name": str(relic.get("name", "")),
							"text": "+%d 抽牌" % z_draw
						})
		# 全量《杀戮尖塔 2》宝物出牌反应钩子（手里剑/苦无/折扇/开信刀/钢笔尖/音叉/干瘪之手/彩虹戒指/不休陀螺等）
		RelicEffectEngine.on_card_played(self, card, cost, events)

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
					events.append({"type": "status_card_added", "card_id": "burn", "card_name": w_def.name, "count": 1, "pile": "hand"})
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
			"cost": cost,
			"turn_type_count": type_cnt,
			"card_instance": card,
			"x_paid": x_paid,
			"is_repeat": false
		}, events)
		if played_was_edge and not state.is_combat_over():
			dispatch_trigger("on_edge_card_played", {
				"card_id": card.definition.id,
				"card_uid": card.uid,
				"card_type": card.definition.type,
				"hand_index": played_hand_idx
			}, events)
		if alt_triggered and not state.is_combat_over():
			dispatch_trigger("on_alt_chain", {
				"card_id": card.definition.id,
				"card_type": card.definition.type,
				"chain": state.alt_chain_this_turn
			}, events)
		if pair_triggered and not state.is_combat_over():
			dispatch_trigger("on_poker_pair", {
				"card_id": card.definition.id,
				"cost": cost,
				"pairs_turn": state.poker_pairs_this_turn
			}, events)
		if straight_triggered and not state.is_combat_over():
			dispatch_trigger("on_poker_straight", {
				"card_id": card.definition.id,
				"cost": cost,
				"straights_turn": state.poker_straights_this_turn
			}, events)

	if not suspended:
		var corrupt_exhaust: bool = (card.definition.type == "skill" and state.player.get_status("corruption") > 0)
		if bool(ctx.get("return_self_to_hand", false)) and not force_exhaust and not corrupt_exhaust and state.hand.size() < CombatState.MAX_HAND_SIZE:
			card.free_this_turn = false
			state.hand.append(card)
			events.append({"type": "card_drawn", "card_id": card.definition.id, "card_name": card.get_display_name(), "card_uid": card.uid})
		elif bool(ctx.get("put_self_to_top_draw", false)) and not force_exhaust and not corrupt_exhaust:
			card.free_this_turn = false
			state.draw_pile.append(card)
			events.append({"type": "card_moved_to_draw_top", "card_id": card.definition.id, "card_name": card.get_display_name()})
			if not state.is_combat_over():
				dispatch_trigger("on_card_put_on_top_draw", {"card_id": card.definition.id, "card_uid": card.uid}, events)
		else:
			_finalize_played_card_destination(card, force_exhaust or corrupt_exhaust, events)
		if bool(ctx.get("end_turn_after_play", false)) and not state.is_combat_over():
			end_player_turn()


func _begin_player_turn(events: Array[Dictionary]) -> void:
	state.turn_number += 1
	state.phase = CombatState.Phase.PLAYER_TURN
	state.reset_turn_counters()
	rule_engine.on_turn_started()
	sync_rule_status_icons(events)

	# 壁垒（Barricade）或残影（Blur）生效时护甲不消失；坚固钳子跨回合保留最多 N 点格挡；共振铁卫未破损余甲动能回收！
	var keep_block: bool = (state.player.get_status("barricade") > 0 or state.player.get_status("blur") > 0)
	if state.player.get_status("blur") > 0:
		state.player.add_status("blur", -1)
	state.unbroken_block_last_turn = 0
	if not keep_block:
		var prev_unbroken: int = state.player.block
		var retain_cap: int = state.get_relic_effect_int("retain_block_cap")
		state.player.block = mini(state.player.block, retain_cap) if retain_cap > 0 else 0
		var lost_unbroken: int = maxi(0, prev_unbroken - state.player.block)
		if lost_unbroken > 0:
			state.unbroken_block_last_turn = lost_unbroken
			var kin_v: int = state.player.get_status("kinetic_recycle")
			if kin_v > 0 and lost_unbroken >= 3:
				var res_stacks: int = int(lost_unbroken / 3) * kin_v
				for ek in state.enemies:
					if ek.is_alive():
						apply_status_to_unit(ek, "resonance", res_stacks, "kinetic_recycle", events)
			if not state.is_combat_over():
				dispatch_trigger("on_unbroken_block_recycled", {"amount": lost_unbroken, "div3": int(lost_unbroken / 3)}, events)
	# 时砂缓释（stagger_shield）跨过敌方回合后清零，并刷新时空缓冲（time_buffer）与推进延时法阵倒计时！
	if state.player.get_status("stagger_shield") > 0:
		state.player.set_status("stagger_shield", 0)
		events.append({"type": "status_changed", "unit_id": state.player.id, "status": "stagger_shield", "delta": 0, "value": 0})
	var tbuf_v: int = state.player.get_status("time_buffer")
	if tbuf_v > 0:
		apply_status_to_unit(state.player, "stagger_shield", tbuf_v, "time_buffer", events)
	if not state.delayed_effects.is_empty() and not state.is_combat_over():
		advance_delayed_effects(1, 0, events)
		if _check_combat_end(events):
			return
	if state.player.get_status("colossus") > 0:
		state.player.set_status("colossus", 0)
	if state.player.get_status("reflect") > 0:
		state.player.set_status("reflect", 0)
	state.free_plays_left_this_turn = state.player.get_status("void_form")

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

	# 冰淇淋（conserve_energy）：多余能量跨回合保留！
	if state.turn_number > 1 and state.has_relic_effect_flag("conserve_energy"):
		state.energy += state.max_energy
	else:
		state.energy = state.max_energy
	# 透支债务（debt）：偿还上回合借贷的能源，每 1 层少获 1 点本回合能量
	var debt_v: int = state.player.get_status("debt")
	if debt_v > 0:
		state.player.set_status("debt", 0)
		var paid_d: int = mini(state.energy, debt_v)
		state.energy = maxi(0, state.energy - debt_v)
		events.append({"type": "status_changed", "unit_id": state.player.id, "status": "debt", "delta": -debt_v, "value": 0, "trigger": "debt_repaid"})
		if paid_d > 0:
			events.append({"type": "energy_changed", "delta": -paid_d, "energy": state.energy})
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

	# 玩家自身中毒（如活雾先进毒气）：回合开始扣除等同层数生命并衰减 1 层
	var p_poison: int = state.player.get_status("poison")
	if p_poison > 0 and state.player.is_alive():
		var p_dmg: int = p_poison
		if state.player.get_status("intangible") > 0 and p_dmg > 1:
			p_dmg = 1
		state.player.hp = maxi(0, state.player.hp - p_dmg)
		state.hp_loss_count_turn += 1
		state.hp_loss_count_combat += 1
		events.append({
			"type": "damage_dealt",
			"source_id": "poison",
			"target_id": state.player.id,
			"raw_amount": p_dmg,
			"blocked": 0,
			"hp_damage": p_dmg,
			"target_hp": state.player.hp,
			"target_block": state.player.block
		})
		var next_pp: int = state.player.add_status("poison", -1)
		events.append({
			"type": "status_changed",
			"unit_id": state.player.id,
			"status": "poison",
			"delta": -1,
			"value": next_pp,
			"trigger": "poison_tick"
		})
		if _check_combat_end(events):
			return

	# 回合开始通用触发（恶魔形态、绯红披风、狱火、薪火之源、毒雾、无尽刀刃、必备工具、幽魂形态降敏等）
	dispatch_trigger("on_turn_start", {"turn": state.turn_number}, events)
	if _check_combat_end(events):
		return
	# 第 1 回合开局初始宝物前置效果（充能球、星星、全体敌人初始状态）
	if state.turn_number == 1:
		_apply_combat_start_relics_pre_draw(events)
		if _check_combat_end(events):
			return
	# 玩家自身仪式（Ritual，如烘焙手套 / 硫磺）：每回合开始获得对应层数的力量
	var p_ritual: int = state.player.get_status("ritual")
	if p_ritual > 0 and state.player.is_alive():
		apply_status_to_unit(state.player, "strength", p_ritual, "ritual", events)
	# 三大新职业回合开始能力与预约结算（含维克托初始宝物「缚魂匣」每回合自动召唤 1）
	_run_start_of_turn_class_passives(events)
	# 全量 STS2 宝物回合开始钩子（开心小花/灯笼/烛台/吊灯/船夹板/水银沙漏/抱抱先生/准备背包/怀表/孙子兵法等）
	var turn_relic_bonus: Dictionary = RelicEffectEngine.on_turn_start_energy_and_draw_bonus(self, events)
	var tr_eng: int = int(turn_relic_bonus.get("energy", 0))
	if tr_eng != 0:
		state.energy = maxi(0, state.energy + tr_eng)
		events.append({"type": "energy_changed", "delta": tr_eng, "energy": state.energy})
	if _check_combat_end(events):
		return
	if not state.is_combat_over():
		var choose_draw_cnt: int = state.next_turn_choose_draw
		state.next_turn_choose_draw = 0
		var extra_draw: int = state.player.get_status("next_turn_draw") + state.player.get_status("machine_learning") + state.player.get_status("demesne") + int(turn_relic_bonus.get("draw", 0))
		if state.player.get_status("next_turn_draw") > 0:
			state.player.set_status("next_turn_draw", 0)
		var mind_rot: int = state.player.get_status("mind_rot")
		var draw_cnt: int = maxi(1, state.base_turn_draw + extra_draw - mind_rot)
		begin_draw_batch()
		_is_initial_turn_draw = true
		draw_cards(draw_cnt, events)
		_is_initial_turn_draw = false
		end_draw_batch(events)
		# 第 1 回合开局初始宝物手牌衍生与铸造效果（抽牌完成后补入，不挤占固有牌）
		if state.turn_number == 1 and not state.is_combat_over():
			_apply_combat_start_relics_post_draw(events)
		# 暴政（Tyranny）：回合开始抽 1 张并消耗 1 张手牌
		var tyr_v: int = state.player.get_status("tyranny")
		for _tyi in range(tyr_v):
			begin_draw_batch()
			draw_single_card(events)
			if not state.hand.is_empty():
				exhaust_card_from_hand(state.hand[state.hand.size() - 1], "tyranny", events)
			end_draw_batch(events)
		# 既定事项（foregone_conclusion）：从抽牌堆亲自挑选 N 张牌放入手牌
		if choose_draw_cnt > 0 and not state.is_combat_over() and state.phase == CombatState.Phase.PLAYER_TURN:
			var cd_room: int = maxi(0, CombatState.MAX_HAND_SIZE - state.hand.size())
			var cd_take: int = mini(choose_draw_cnt, mini(state.draw_pile.size(), cd_room))
			if cd_take > 0:
				if state.draw_pile.size() <= cd_take:
					for _cdi in range(cd_take):
						var dp_c: CardInstance = state.draw_pile.pop_back()
						state.hand.append(dp_c)
						events.append({"type": "card_drawn", "card_id": dp_c.definition.id, "card_name": dp_c.get_display_name(), "card_uid": dp_c.uid})
				else:
					state.phase = CombatState.Phase.PENDING_HAND_CHOICE
					state.pending_hand_choice = {
						"choice_source": "draw",
						"choice_kind": "draw_to_hand",
						"select_count": cd_take,
						"source_card": null,
						"remaining_actions": [],
						"ctx": {},
						"prompt": "既定事项：请从抽牌堆中选择 %d 张牌放入你的手牌" % cd_take
					}
					events.append({"type": "hand_choice_required", "choice_source": "draw", "choice_kind": "draw_to_hand", "select_count": cd_take})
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

	# 派发全局消耗触发（黑暗之拥、无惧疼痛等）+ 全量宝物消耗钩子（卡戎之灰/遗忘之魂/金纸/燃烧木棍）
	dispatch_trigger("on_card_exhausted", {
		"card_id": card.definition.id,
		"card_uid": card.uid,
		"card_type": card.definition.type,
		"reason": reason
	}, events)
	RelicEffectEngine.on_card_exhausted(self, card, events)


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


func force_shuffle_discard_into_draw(events: Array[Dictionary]) -> int:
	## 将弃牌堆全部洗回抽牌堆并派发 on_deck_shuffled（支持洗牌爆发引擎）
	if state.discard_pile.is_empty():
		return 0
	var moved: int = state.discard_pile.size()
	while not state.discard_pile.is_empty():
		state.draw_pile.append(state.discard_pile.pop_back())
	rng.shuffle_array(state.draw_pile)
	state.shuffles_this_combat += 1
	events.append({"type": "deck_reshuffled", "draw_pile_size": state.draw_pile.size(), "shuffles": state.shuffles_this_combat})
	if not state.is_combat_over():
		dispatch_trigger("on_deck_shuffled", {"shuffles": state.shuffles_this_combat, "moved": moved}, events)
		RelicEffectEngine.on_deck_shuffled(self, events)
	return moved


func _pop_top_draw_card(events: Array[Dictionary]) -> CardInstance:
	if state.draw_pile.is_empty():
		if state.discard_pile.is_empty():
			return null
		force_shuffle_discard_into_draw(events)
	if state.draw_pile.is_empty():
		return null
	return state.draw_pile.pop_back()


func _handle_enemy_zero_hp(enemy: UnitState, events: Array[Dictionary]) -> void:
	state.any_death_combat += 1
	if enemy.get_status("impaled_arrows") > 0:
		dislodge_arrows_from_enemy(enemy, 99, events, "kill")
	RelicEffectEngine.on_enemy_killed(self, events)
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
		apply_attack_damage(enemy, state.player, steam_v, events, {"indirect_kind": "steam_eruption"})

	# 2. 多形态 Boss「适者生存」(Adaptable)：仍有剩余进化阶段时，清空上一阶段全部状态与能力并进入待重生状态（下回合满血进化为全新独立形态！）
	var adapt_left: int = enemy.get_status("adaptable")
	if adapt_left > 0 and _enemy_defs.has(enemy.id):
		var edef: EnemyDefinition = _enemy_defs[enemy.id]
		if enemy.respawn_count < edef.respawn_phases.size():
			enemy.is_dormant = true
			enemy.hp = 0
			enemy.block = 0
			var prev_sids: Array = enemy.statuses.keys()
			for sid_raw in prev_sids:
				var sid: String = str(sid_raw)
				if sid == "adaptable":
					continue
				var old_v: int = enemy.get_status(sid)
				enemy.set_status(sid, 0)
				if old_v != 0:
					events.append({"type": "status_changed", "unit_id": enemy.id, "status": sid, "delta": -old_v, "value": 0, "trigger": "boss_phase_reset"})
			enemy.status_meta.clear()
			enemy.multi_claw_uses = 0
			enemy.nemesis_turn_count = 0
			enemy.slow_plays_this_turn = 0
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

	# 3.5 亡语寄生分裂（如异蛙寄生虫 Phrog Parasite 被击杀时爆裂涌出 4 只首回合眩晕的扭动虫！）
	if _enemy_defs.has(enemy.id) and not bool(enemy.status_meta.get("_split_triggered", false)):
		var split_def: EnemyDefinition = _enemy_defs[enemy.id]
		if not split_def.split_on_death.is_empty() and enemy_db != null:
			enemy.status_meta["_split_triggered"] = true
			var spawned_ids: Array[String] = []
			var spawned_names: Array[String] = []
			for sp_i in range(split_def.split_on_death.size()):
				var child_eid: String = split_def.split_on_death[sp_i]
				var child_def: EnemyDefinition = enemy_db.get_enemy(child_eid)
				if child_def == null:
					continue
				var child := UnitState.new()
				child.id = "%s_sp%d" % [child_eid, state.enemies.size()]
				child.name = child_def.name
				child.is_player = false
				child.hp_scale = enemy.hp_scale
				child.attack_scale = enemy.attack_scale
				child.max_hp = maxi(1, int(round(float(child_def.max_hp) * enemy.hp_scale)))
				child.hp = child.max_hp
				child.block = 0
				child.portrait_path = child_def.portrait_path
				for csid in child_def.innate_statuses.keys():
					var csv: int = int(child_def.innate_statuses[csid])
					child.set_status(str(csid), csv)
				child.enemy_action_index = 0
				child.current_intent = EnemyAIBrain.roll_next_intent(child_def, 0, rng, child)
				state.enemies.append(child)
				_enemy_defs[child.id] = child_def
				spawned_ids.append(child.id)
				spawned_names.append(child.name)
			if not spawned_ids.is_empty():
				events.append({
					"type": "enemies_spawned",
					"source_id": enemy.id,
					"source_name": enemy.name,
					"spawned_ids": spawned_ids,
					"spawned_names": spawned_names,
					"count": spawned_ids.size()
				})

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
	events.append({"type": "enemy_turn_started"})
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
					var next_adaptable: int = maxi(0, enemy.get_status("adaptable") - 1)
					enemy.respawn_count += 1
					enemy.is_dormant = false
					enemy.max_hp = maxi(1, int(round(float(int(ph.get("max_hp", enemy.max_hp))) * enemy.hp_scale)))
					enemy.hp = enemy.max_hp
					enemy.block = 0
					# 三阶段互相完全独立（相当于重新打一只新怪物）：彻底清空上一阶段所有状态、能力与计数器，仅保留剩余重生次数 adaptable
					var old_keys: Array = enemy.statuses.keys()
					for sid_raw in old_keys:
						var sid: String = str(sid_raw)
						var old_v: int = enemy.get_status(sid)
						enemy.set_status(sid, 0)
						if old_v != 0:
							events.append({"type": "status_changed", "unit_id": enemy.id, "status": sid, "delta": -old_v, "value": 0, "trigger": "boss_phase_reset"})
					enemy.statuses.clear()
					enemy.status_meta.clear()
					enemy.multi_claw_uses = 0
					enemy.nemesis_turn_count = 0
					enemy.slow_plays_this_turn = 0
					if next_adaptable > 0:
						enemy.set_status("adaptable", next_adaptable)
						events.append({"type": "status_changed", "unit_id": enemy.id, "status": "adaptable", "delta": next_adaptable, "value": next_adaptable, "trigger": "boss_respawn"})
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

		if enemy.block > 0:
			enemy.block = 0
			events.append({"type": "unit_block_cleared", "unit_id": enemy.id})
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
		# 嫁祸诡牌（trick_bomb）：敌人准备出手时引爆口袋里的全部诡牌炸伤自身！
		if enemy.get_status("trick_bomb") > 0 and enemy.is_alive():
			detonate_enemy_trick_bombs(enemy, events)
			if not enemy.is_alive() or state.is_combat_over():
				continue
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
						var base_blk_e: int = int(act.get("amount", 0))
						var b_tgt: String = str(act.get("target", "self"))
						if b_tgt == "all_enemies":
							for ally in state.enemies:
								if ally.is_alive():
									var blk_ally: int = DamageCalculator.calculate_block_gain(base_blk_e, ally)
									if blk_ally > 0:
										ally.block += blk_ally
										events.append({"type": "block_gained", "unit_id": ally.id, "amount": blk_ally, "total_block": ally.block})
						else:
							var blk_self: int = DamageCalculator.calculate_block_gain(base_blk_e, enemy)
							if blk_self > 0:
								enemy.block += blk_self
								events.append({
									"type": "block_gained",
									"unit_id": enemy.id,
									"amount": blk_self,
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
							events.append({"type": "status_card_added", "card_id": scid, "card_name": scdef.name, "count": scnt, "pile": spile})

		# 敌人回合末通用被动：金属化（metallicize）/ 镀层（plating）加格挡、仪式（ritual）加力量
		if enemy.is_alive():
			var e_met: int = enemy.get_status("metallicize") + enemy.get_status("plating")
			if e_met > 0:
				enemy.block += e_met
				events.append({"type": "block_gained", "unit_id": enemy.id, "amount": e_met, "total_block": enemy.block})
			var e_rit: int = enemy.get_status("ritual")
			if e_rit > 0:
				apply_status_to_unit(enemy, "strength", e_rit, "ritual", events)
			# 炼金火印（burn_mark）回合末灼烧与霜印（frost_mark）自然衰减
			var e_bm: int = enemy.get_status("burn_mark")
			if e_bm > 0 and enemy.is_alive():
				enemy.hp = maxi(0, enemy.hp - e_bm)
				events.append({"type": "damage_dealt", "source_id": "burn_mark", "target_id": enemy.id, "raw_amount": e_bm, "blocked": 0, "hp_damage": e_bm, "target_hp": enemy.hp, "target_block": enemy.block})
				var next_bm: int = enemy.add_status("burn_mark", -1)
				events.append({"type": "status_changed", "unit_id": enemy.id, "status": "burn_mark", "delta": -1, "value": next_bm})
				if enemy.hp <= 0:
					_handle_enemy_zero_hp(enemy, events)
			if enemy.is_alive() and enemy.get_status("frost_mark") > 0:
				var next_fm: int = enemy.add_status("frost_mark", -1)
				events.append({"type": "status_changed", "unit_id": enemy.id, "status": "frost_mark", "delta": -1, "value": next_fm})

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

	# 敌人回合末：灾厄（Doom）斩杀判定（敌人身上灾厄 >= 当前生命值时直接死亡！）
	check_doom_executions(events)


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


func pick_random_alive_enemy_public() -> UnitState:
	return _pick_random_alive_enemy()


func deal_direct_damage(target: UnitState, amount: int, events: Array[Dictionary], _source_tag: String = "relic") -> void:
	if target == null or not target.is_alive() or amount <= 0:
		return
	apply_attack_damage(state.player, target, amount, events)


func check_combat_end(events: Array[Dictionary]) -> bool:
	return _check_combat_end(events)


func _check_combat_end(events: Array[Dictionary]) -> bool:
	if state.is_combat_over():
		return true
	if state.player != null and not state.player.is_alive():
		# Phase 21.0：瓶装精灵（fairy_in_a_bottle）被动免死判定！
		for pi in range(state.active_potions.size()):
			var p_dict: Dictionary = state.active_potions[pi]
			if str(p_dict.get("id", "")) == "fairy_in_a_bottle":
				var mult_f: int = PotionDatabase.get_potion_potency_mult(state.active_relics)
				var revive_pct: int = mini(100, 30 * mult_f)
				var revive_hp: int = maxi(1, int(round(float(state.player.max_hp) * float(revive_pct) / 100.0)))
				state.active_potions.remove_at(pi)
				state.player.hp = mini(state.player.max_hp, revive_hp)
				events.append({
					"type": "potion_used",
					"potion_id": "fairy_in_a_bottle",
					"potion_name": str(p_dict.get("name", "瓶装精灵")),
					"passive_revive": true,
					"healed": state.player.hp
				})
				events.append({
					"type": "hp_healed",
					"target": "player",
					"amount": state.player.hp,
					"unit_hp": state.player.hp
				})
				return false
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
		if state.player != null and state.player.get_status("royalties") > 0:
			state.bonus_gold_at_end += state.player.get_status("royalties")
		if state.player != null and state.player.get_status("combat_gold") > 0:
			state.bonus_gold_at_end += mini(25, int(state.player.get_status("combat_gold") / 2))
		# 战后胜利宝物统一结算（燃烧之血/黑暗之血/带骨肉/天选芝士等，幂等仅结算一次）
		if not state.post_combat_relics_applied and state.player != null and state.player.is_alive():
			state.post_combat_relics_applied = true
			RelicEffectEngine.on_post_combat_victory(self, events)
		events.append({"type": "combat_ended", "result": "victory", "bonus_gold": state.bonus_gold_at_end})
		return true
	return false


# === Phase 7.0：故障机器人充能球 / 储君星星与君王之剑 / 亡灵契约师奥斯提与灾厄 ===

func _ensure_orb_slots_unlocked() -> void:
	state.orb_ui_unlocked = true
	if state.orb_slots <= 0:
		state.orb_slots = CombatState.DEFAULT_ORB_SLOTS


func modify_orb_slots(delta: int, events: Array[Dictionary]) -> void:
	_ensure_orb_slots_unlocked()
	state.orb_slots = clampi(state.orb_slots + delta, 0, CombatState.MAX_ORB_SLOTS)
	while state.orbs.size() > state.orb_slots:
		state.orbs.pop_back()
	events.append({"type": "orbs_changed", "orb_slots": state.orb_slots, "orbs": state.orbs.duplicate(true)})


func channel_orb(orb_type: String, events: Array[Dictionary]) -> void:
	_ensure_orb_slots_unlocked()
	if state.orb_slots <= 0:
		return
	if state.orbs.size() >= state.orb_slots:
		evoke_front_orb(1, events, false)
	var focus: int = state.player.get_status("focus") if state.player != null else 0
	var init_charge: int = 0
	if orb_type == "dark":
		init_charge = maxi(0, 6 + focus)
	elif orb_type == "glass":
		init_charge = maxi(1, 4 + focus)
	state.orbs.append({"type": orb_type, "charge": init_charge})
	state.channeled_orbs_combat += 1
	if orb_type == "lightning":
		state.lightning_channeled_combat += 1
	events.append({"type": "orb_channeled", "orb_type": orb_type, "orb_slots": state.orb_slots, "orbs": state.orbs.duplicate(true)})
	RelicEffectEngine.on_orb_channeled(self, events)


func evoke_front_orb(times: int, events: Array[Dictionary], from_left: bool = false) -> void:
	if state.orbs.is_empty() or times <= 0:
		return
	var idx: int = (state.orbs.size() - 1) if from_left else 0
	var orb: Dictionary = state.orbs[idx]
	state.orbs.remove_at(idx)
	for _t in range(times):
		if state.is_combat_over():
			break
		_execute_orb_evoke_effect(orb, events)
	events.append({"type": "orbs_changed", "orb_slots": state.orb_slots, "orbs": state.orbs.duplicate(true)})


func evoke_all_orbs(times: int, events: Array[Dictionary]) -> void:
	while not state.orbs.is_empty() and not state.is_combat_over():
		evoke_front_orb(times, events, false)


func _execute_orb_evoke_effect(orb: Dictionary, events: Array[Dictionary]) -> void:
	var ot: String = str(orb.get("type", "lightning"))
	var focus: int = state.player.get_status("focus") if state.player != null else 0
	match ot:
		"lightning":
			var dmg: int = maxi(0, 8 + focus + state.get_relic_effect_int("lightning_bonus_damage"))
			var tgt: UnitState = _pick_random_alive_enemy()
			if tgt != null and dmg > 0:
				apply_attack_damage(state.player, tgt, dmg, events)
				var th_v: int = state.player.get_status("thunder")
				if th_v > 0 and tgt.is_alive():
					apply_attack_damage(state.player, tgt, th_v, events)
		"frost":
			var blk: int = maxi(0, 5 + focus)
			if blk > 0:
				state.player.block += blk
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": blk, "total_block": state.player.block})
		"dark":
			var dk_dmg: int = maxi(0, int(orb.get("charge", 6)))
			var lowest: UnitState = _pick_lowest_hp_enemy()
			if lowest != null and dk_dmg > 0:
				apply_attack_damage(state.player, lowest, dk_dmg, events)
		"plasma":
			state.energy += 2
			events.append({"type": "energy_changed", "delta": 2, "energy": state.energy})
		"glass":
			var gl_dmg: int = maxi(0, int(orb.get("charge", 4)) * 2)
			if gl_dmg > 0:
				for e in state.enemies:
					if e.is_alive():
						apply_attack_damage(state.player, e, gl_dmg, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "glass_orb"})
		"miner_orb":
			produce_engineer_material(2, "hand", events)
			var m_blk: int = maxi(0, 3 + focus)
			if m_blk > 0:
				state.player.block += m_blk
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": m_blk, "total_block": state.player.block})
		"turret":
			var t_mod: int = state.player.get_status("auto_turret_mod") if state.player != null else 0
			var t_dmg: int = maxi(1, 9 + focus + t_mod)
			for _ti in range(2):
				if state.is_combat_over():
					break
				var ttgt: UnitState = _pick_random_alive_enemy()
				if ttgt != null:
					apply_attack_damage(state.player, ttgt, t_dmg, events)
		"land_mine":
			var lm_mod: int = state.player.get_status("auto_turret_mod") if state.player != null else 0
			var lm_blk: int = maxi(0, 7 + focus + lm_mod)
			if lm_blk > 0:
				state.player.block += lm_blk
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": lm_blk, "total_block": state.player.block})
			var lm_oil: int = maxi(2, 2 + state.materials_consumed_combat + focus)
			for e_lm in state.enemies:
				if e_lm.is_alive():
					apply_status_to_unit(e_lm, "oil", lm_oil, "land_mine", events)
	events.append({"type": "orb_evoked", "orb_type": ot})


func trigger_orb_passives(filter_mode: String, preferred_enemy: UnitState, events: Array[Dictionary]) -> void:
	if state.orbs.is_empty():
		return
	if filter_mode == "front":
		_execute_orb_passive_effect(state.orbs[0], preferred_enemy, events)
		if str(state.orbs[0].get("type", "")) == "glass" and int(state.orbs[0].get("charge", 0)) <= 0:
			state.orbs.remove_at(0)
	else:
		var i: int = 0
		while i < state.orbs.size():
			if state.is_combat_over():
				break
			var orb: Dictionary = state.orbs[i]
			var ot: String = str(orb.get("type", ""))
			if filter_mode == "all" or filter_mode == ot:
				_execute_orb_passive_effect(orb, preferred_enemy, events)
				if ot == "glass" and int(orb.get("charge", 0)) <= 0:
					state.orbs.remove_at(i)
					continue
			i += 1
	events.append({"type": "orbs_changed", "orb_slots": state.orb_slots, "orbs": state.orbs.duplicate(true)})


func _execute_orb_passive_effect(orb: Dictionary, preferred_enemy: UnitState, events: Array[Dictionary]) -> void:
	var ot: String = str(orb.get("type", "lightning"))
	var focus: int = state.player.get_status("focus") if state.player != null else 0
	match ot:
		"lightning":
			var dmg: int = maxi(0, 3 + focus + state.get_relic_effect_int("lightning_bonus_damage"))
			var tgt: UnitState = preferred_enemy if (preferred_enemy != null and preferred_enemy.is_alive()) else _pick_random_alive_enemy()
			if tgt != null and dmg > 0:
				apply_attack_damage(state.player, tgt, dmg, events)
		"frost":
			var blk: int = maxi(0, 2 + focus)
			if blk > 0:
				state.player.block += blk
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": blk, "total_block": state.player.block})
		"dark":
			var inc: int = maxi(0, 6 + focus)
			orb["charge"] = int(orb.get("charge", 6)) + inc
		"plasma":
			state.energy += 1
			events.append({"type": "energy_changed", "delta": 1, "energy": state.energy})
		"glass":
			var gd: int = maxi(0, int(orb.get("charge", 4)))
			if gd > 0:
				for e in state.enemies:
					if e.is_alive():
						apply_attack_damage(state.player, e, gd, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "glass_orb"})
			orb["charge"] = maxi(0, gd - 1)
		"miner_orb":
			var m_cnt: int = 2 if focus >= 3 else 1
			produce_engineer_material(m_cnt, "hand", events)
		"turret":
			var t_mod2: int = state.player.get_status("auto_turret_mod") if state.player != null else 0
			var consumed_m: int = consume_engineer_materials(1, true, events)
			var tp_dmg: int = maxi(1, (9 if consumed_m > 0 else 4) + focus + t_mod2)
			var tpt: UnitState = preferred_enemy if (preferred_enemy != null and preferred_enemy.is_alive()) else _pick_random_alive_enemy()
			if tpt != null:
				apply_attack_damage(state.player, tpt, tp_dmg, events)
		"land_mine":
			var lm_p_blk: int = maxi(0, 2 + focus)
			if lm_p_blk > 0:
				state.player.block += lm_p_blk
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": lm_p_blk, "total_block": state.player.block})


func _trigger_end_of_turn_orbs(events: Array[Dictionary]) -> void:
	var any_enemy_attacking: bool = _any_alive_enemy_intends_attack()
	var i: int = 0
	while i < state.orbs.size():
		if state.is_combat_over():
			break
		var orb: Dictionary = state.orbs[i]
		var ot: String = str(orb.get("type", ""))
		if ot == "land_mine" and any_enemy_attacking:
			state.orbs.remove_at(i)
			_execute_orb_evoke_effect(orb, events)
			continue
		if ot != "plasma":
			_execute_orb_passive_effect(orb, null, events)
			if ot == "glass" and int(orb.get("charge", 0)) <= 0:
				state.orbs.remove_at(i)
				continue
		i += 1
	events.append({"type": "orbs_changed", "orb_slots": state.orb_slots, "orbs": state.orbs.duplicate(true)})


func _pick_lowest_hp_enemy() -> UnitState:
	var best: UnitState = null
	for e in state.enemies:
		if e.is_alive():
			if best == null or e.hp < best.hp:
				best = e
	return best


func gain_stars(amount: int, events: Array[Dictionary]) -> void:
	state.stars_ui_unlocked = true
	state.stars = maxi(0, state.stars + amount)
	if amount > 0:
		state.stars_gained_this_turn += amount
	events.append({"type": "stars_changed", "delta": amount, "stars": state.stars})
	if amount > 0 and state.player != null and state.player.is_alive() and state.player.get_status("black_hole") > 0:
		# 1:1 《杀戮尖塔 2》储君【黑洞】：每获得 1 颗星星独立触发 1 次全体 3/4 点伤害（一次获得多星触发多次独立伤害！）
		var bh_d: int = state.player.get_status("black_hole")
		for star_wave in range(amount):
			var any_alive: bool = false
			for e in state.enemies:
				if e.is_alive():
					any_alive = true
					apply_attack_damage(state.player, e, bh_d, events, {"is_aoe": true, "aoe_wave": star_wave, "aoe_card_id": "black_hole"})
			if not any_alive:
				break


func spend_stars(amount: int, events: Array[Dictionary]) -> void:
	if amount <= 0:
		return
	state.stars_ui_unlocked = true
	var actual: int = mini(state.stars, amount)
	state.stars -= actual
	state.stars_spent_this_turn += actual
	state.stars_spent_this_combat += actual
	events.append({"type": "stars_changed", "delta": -actual, "stars": state.stars})
	if actual > 0 and state.player != null and state.player.is_alive():
		RelicEffectEngine.on_star_spent(self, events)
		var cos_v: int = state.player.get_status("child_of_stars")
		if cos_v > 0:
			var blk_s: int = cos_v * actual
			state.player.block += blk_s
			events.append({"type": "block_gained", "unit_id": state.player.id, "amount": blk_s, "total_block": state.player.block})
		var bh_v: int = state.player.get_status("black_hole")
		if bh_v > 0:
			# 1:1 《杀戮尖塔 2》储君【黑洞】：每花费 1 颗星星独立触发 1 次全体 3/4 点伤害（一张消耗多星的牌触发多次独立伤害！）
			for star_wave in range(actual):
				var any_alive: bool = false
				for e in state.enemies:
					if e.is_alive():
						any_alive = true
						apply_attack_damage(state.player, e, bh_v, events, {"is_aoe": true, "aoe_wave": star_wave, "aoe_card_id": "black_hole"})
				if not any_alive:
					break


func forge_sovereign_blade(amount: int, events: Array[Dictionary]) -> void:
	state.sovereign_blade_bonus += amount
	state.forge_count_combat += 1
	var has_blade: bool = false
	for pile in [state.hand, state.draw_pile, state.discard_pile]:
		for ci in pile:
			if (ci as CardInstance).definition.id == "sovereign_blade":
				has_blade = true
				break
		if has_blade:
			break
	if not has_blade:
		var sb_def: CardDefinition = card_db.get_card("sovereign_blade")
		if sb_def != null:
			create_card_into_pile(sb_def, "hand", false, events)
	events.append({"type": "blade_forged", "amount": amount, "total_bonus": state.sovereign_blade_bonus})


func bring_sovereign_blade_to_hand(events: Array[Dictionary]) -> void:
	for ci in state.hand:
		if ci.definition.id == "sovereign_blade":
			return
	for pile in [state.draw_pile, state.discard_pile, state.exhaust_pile]:
		for ci in pile:
			if (ci as CardInstance).definition.id == "sovereign_blade":
				pile.erase(ci)
				if state.hand.size() < CombatState.MAX_HAND_SIZE:
					state.hand.append(ci)
					events.append({"type": "card_drawn", "card_id": ci.definition.id, "card_name": ci.get_display_name(), "card_uid": ci.uid})
				return
	var sb_def: CardDefinition = card_db.get_card("sovereign_blade")
	if sb_def != null:
		create_card_into_pile(sb_def, "hand", false, events)


func summon_osty(amount: int, events: Array[Dictionary]) -> void:
	if amount <= 0:
		return
	var first_appear: bool = not state.osty_summoned
	var was_dead: bool = (state.osty_summoned and state.osty_hp <= 0)
	state.osty_summoned = true
	if was_dead:
		# 1:1 《杀戮尖塔 2》亡灵契约师奥斯提复活规则：阵亡后重新召唤时重置血量基数（下回合自动召唤 1 即以 1/1 复活！）
		state.osty_max_hp = amount
		state.osty_hp = amount
	else:
		state.osty_max_hp += amount
		state.osty_hp += amount
	events.append({
		"type": "osty_summoned",
		"amount": amount,
		"osty_hp": state.osty_hp,
		"osty_max_hp": state.osty_max_hp,
		"first_appear": first_appear,
		"revived": was_dead
	})


func heal_osty(amount: int, events: Array[Dictionary]) -> void:
	if not state.osty_summoned or amount <= 0:
		return
	var before: int = state.osty_hp
	state.osty_hp = mini(state.osty_max_hp, state.osty_hp + amount)
	events.append({"type": "osty_healed", "amount": state.osty_hp - before, "osty_hp": state.osty_hp, "osty_max_hp": state.osty_max_hp})


func kill_osty(events: Array[Dictionary]) -> void:
	if not state.is_osty_alive():
		return
	var lost: int = state.osty_hp
	state.osty_hp = 0
	state.any_death_combat += 1
	events.append({"type": "osty_damaged", "amount": lost, "osty_hp": 0, "osty_max_hp": state.osty_max_hp, "osty_died": true})


func check_doom_executions(events: Array[Dictionary]) -> void:
	for e in state.enemies:
		if e.is_alive():
			var d_val: int = e.get_status("doom")
			if d_val > 0 and d_val >= e.hp:
				var kill_hp: int = e.hp
				e.hp = 0
				events.append({
					"type": "damage_dealt",
					"source_id": "doom",
					"target_id": e.id,
					"raw_amount": kill_hp,
					"blocked": 0,
					"hp_damage": kill_hp,
					"target_hp": 0,
					"target_block": e.block,
					"is_doom_execute": true
				})
				_handle_enemy_zero_hp(e, events)


func _recall_cards_by_id_to_hand(target_card_id: String, events: Array[Dictionary]) -> void:
	var found: Array[CardInstance] = []
	for dc in state.discard_pile:
		if dc.definition.id == target_card_id:
			found.append(dc)
	for c in found:
		if state.hand.size() >= CombatState.MAX_HAND_SIZE:
			break
		state.discard_pile.erase(c)
		state.hand.append(c)
		events.append({"type": "card_drawn", "card_id": c.definition.id, "card_name": c.get_display_name(), "card_uid": c.uid})


func _run_start_of_turn_class_passives(events: Array[Dictionary]) -> void:
	if state.player == null or not state.player.is_alive():
		return
	# 等离子充能球回合开始产能量
	for orb in state.orbs:
		if str(orb.get("type", "")) == "plasma":
			_execute_orb_passive_effect(orb, null, events)
	# 偏差认知（Biased Cognition）：回合开始失集中
	var bc_v: int = state.player.get_status("biased_cognition")
	if bc_v > 0:
		apply_status_to_unit(state.player, "focus", -bc_v, "biased_cognition", events)
	# 循环（Loop）：回合开始触发最右侧球被动 N 次
	var lp_v: int = state.player.get_status("loop")
	if lp_v > 0 and not state.orbs.is_empty():
		for _li in range(lp_v):
			if not state.orbs.is_empty() and not state.is_combat_over():
				trigger_orb_passives("front", null, events)
	# 冷却剂（Coolant）：每种不同球获得格挡
	var cl_v: int = state.player.get_status("coolant")
	if cl_v > 0:
		var u_o: int = state.get_unique_orb_types_count()
		if u_o > 0:
			var c_blk: int = cl_v * u_o
			state.player.block += c_blk
			events.append({"type": "block_gained", "unit_id": state.player.id, "amount": c_blk, "total_block": state.player.block})
	# 旋转工艺（Spinner）：回合开始生成玻璃球
	var sp_v: int = state.player.get_status("spinner")
	for _spi in range(sp_v):
		channel_orb("glass", events)
	# 引雷针（Lightning Rod）：下 N 回合生成闪电球
	var lr_v: int = state.player.get_status("lightning_rod")
	if lr_v > 0:
		state.player.add_status("lightning_rod", -1)
		channel_orb("lightning", events)
	# 创造性 AI（Creative AI）：回合开始随机生成能力牌
	var cai_v: int = state.player.get_status("creative_ai")
	for _ci in range(cai_v):
		var rp: CardDefinition = pick_random_card_def("power")
		if rp != null:
			create_card_into_pile(rp, "hand", false, events)
	# 预约星星 / 创世纪（Genesis）
	var gen_stars: int = state.next_turn_stars + state.player.get_status("genesis")
	state.next_turn_stars = 0
	if gen_stars > 0:
		gain_stars(gen_stars, events)
	# 熔炉（Furnace）：回合开始铸造
	var fur_v: int = state.player.get_status("furnace")
	if fur_v > 0:
		forge_sovereign_blade(fur_v, events)
	# 光谱偏移（Spectrum Shift）：回合开始加入随机衍生/无色牌
	var ss_v: int = state.player.get_status("spectrum_shift")
	for _ssi in range(ss_v):
		var rc: CardDefinition = pick_random_card_def("any")
		if rc != null:
			create_card_into_pile(rc, "hand", false, events)
	# 轰击（Bombardment）：在消耗堆中时回合开始自动打出
	var bomb_list: Array[CardInstance] = []
	for ec in state.exhaust_pile:
		if ec.definition.id == "bombardment":
			bomb_list.append(ec)
	for bc in bomb_list:
		if state.is_combat_over():
			break
		var bctx: Dictionary = {"card": bc, "target_enemy": _pick_random_alive_enemy(), "x_paid": 0}
		ActionExecutor.execute_actions(bc.get_active_effects(state), self, bctx, events)
	# 1:1 《杀戮尖塔 2》亡灵契约师专属初始宝物「缚魂匣」(Bound Phylactery)：
	# 战斗开始及每回合开始自动召唤 1（唤醒/强化 +1/+1，阵亡则以 1/1 复活）；该规则完全收归为宝物效果！
	for relic in state.active_relics:
		var effs: Dictionary = relic.get("effects", {})
		var osty_sum: int = int(effs.get("start_turn_summon_osty", effs.get("turn_start_summon_osty", 0)))
		if osty_sum > 0:
			summon_osty(osty_sum, events)
			events.append({
				"type": "relic_triggered",
				"relic_id": str(relic.get("id", "")),
				"relic_name": str(relic.get("name", "")),
				"text": "召唤 %d" % osty_sum
			})
	# 预约召唤（Invoke）
	if state.next_turn_summon > 0:
		var ns_v: int = state.next_turn_summon
		state.next_turn_summon = 0
		summon_osty(ns_v, events)
	# 倒数计时（Countdown）：随机敌人加灾厄
	var cd_v: int = state.player.get_status("countdown")
	if cd_v > 0:
		var rnd_e_cd: UnitState = _pick_random_alive_enemy()
		if rnd_e_cd != null:
			apply_status_to_unit(rnd_e_cd, "doom", cd_v, "countdown", events)
	# 领域（Demesne）：回合开始 +1 能量
	var dem_v: int = state.player.get_status("demesne")
	if dem_v > 0:
		state.energy += dem_v
		events.append({"type": "energy_changed", "delta": dem_v, "energy": state.energy})
	# 虚空之唤（Call of the Void）：回合开始加随机虚无牌
	var cov_v: int = state.player.get_status("call_of_the_void")
	for _covi in range(cov_v):
		var rcv: CardDefinition = pick_random_card_def("any")
		if rcv != null:
			create_card_into_pile(rcv, "hand", false, events, false, true)
	# 精神过载（Neurosurge）：回合开始给自己加灾厄
	var ns_doom: int = state.player.get_status("neurosurge")
	if ns_doom > 0:
		apply_status_to_unit(state.player, "doom", ns_doom, "neurosurge", events)
	# 哨卫模式（Sentry Mode）：回合开始加扫荡凝视
	var smode_v: int = state.player.get_status("sentry_mode")
	if smode_v > 0:
		var sg_def: CardDefinition = card_db.get_card("sweeping_gaze")
		if sg_def != null:
			for _smi in range(smode_v):
				create_card_into_pile(sg_def, "hand", false, events)
	# Phase 18.0 《愚者》与六大经典角色 Mod 回合初被动结算
	_run_phase18_start_of_turn_passives(events)


func _apply_combat_start_relics_pre_draw(events: Array[Dictionary]) -> void:
	RelicEffectEngine.on_combat_start_pre_draw(self, events)


func _apply_combat_start_relics_post_draw(events: Array[Dictionary]) -> void:
	RelicEffectEngine.on_combat_start_post_draw(self, events)


## ==================== 标准模式二 4 大原创角色核心机制内核方法 ====================

func _sync_delayed_count_badge(events: Array[Dictionary]) -> void:
	if state == null or state.player == null:
		return
	var cnt: int = state.delayed_effects.size()
	var prev: int = state.player.get_status("delayed_count")
	if cnt != prev:
		state.player.set_status("delayed_count", cnt)
		events.append({"type": "status_changed", "unit_id": state.player.id, "status": "delayed_count", "delta": cnt - prev, "value": cnt})


func queue_delayed_effect(turns: int, kind: String, amount: int, target_id: String, events: Array[Dictionary], is_echo: bool = false) -> void:
	if state == null or amount <= 0:
		return
	state.delayed_effects.append({
		"turns_left": maxi(1, turns),
		"kind": kind,
		"amount": amount,
		"target_id": target_id,
		"is_echo": is_echo
	})
	_sync_delayed_count_badge(events)
	if not is_echo and not state.is_combat_over():
		dispatch_trigger("on_delayed_queued", {"turns": turns, "kind": kind, "amount": amount, "count": state.delayed_effects.size()}, events)


func advance_delayed_effects(turns: int, bonus_amount: int, events: Array[Dictionary]) -> void:
	if state == null or state.delayed_effects.is_empty():
		return
	var steps: int = maxi(1, turns)
	var compound_v: int = state.player.get_status("time_compound") if state.player != null else 0
	var remaining: Array[Dictionary] = []
	var triggered_list: Array[Dictionary] = []
	for item in state.delayed_effects:
		var de: Dictionary = (item as Dictionary).duplicate(true)
		var k: String = str(de.get("kind", "damage"))
		if bonus_amount > 0 and k in ["damage", "aoe_damage", "block"]:
			de["amount"] = int(de.get("amount", 0)) + bonus_amount
		var cur_t: int = int(de.get("turns_left", 1))
		var ticks: int = mini(cur_t, steps)
		if compound_v > 0 and ticks > 0 and k in ["damage", "aoe_damage", "block"]:
			de["amount"] = int(de.get("amount", 0)) + compound_v * ticks
		cur_t -= steps
		de["turns_left"] = cur_t
		if cur_t <= 0:
			triggered_list.append(de)
		else:
			remaining.append(de)
	state.delayed_effects = remaining
	_sync_delayed_count_badge(events)

	var echo_on: bool = (state.player != null and state.player.get_status("delayed_echo") > 0)
	for trig in triggered_list:
		if state.is_combat_over():
			break
		var tk: String = str(trig.get("kind", "damage"))
		var tamt: int = maxi(1, int(trig.get("amount", 0)))
		var tid: String = str(trig.get("target_id", ""))
		match tk:
			"damage":
				var dtgt: UnitState = null
				for e in state.enemies:
					if e.id == tid and e.is_alive():
						dtgt = e
						break
				if dtgt == null:
					dtgt = _pick_random_alive_enemy()
				if dtgt != null:
					var fd: int = DamageCalculator.calculate_attack_damage(tamt, state.player, dtgt, null, state)
					apply_attack_damage(state.player, dtgt, fd, events)
			"aoe_damage":
				for ae in state.enemies:
					if ae.is_alive():
						var fda: int = DamageCalculator.calculate_attack_damage(tamt, state.player, ae, null, state)
						apply_attack_damage(state.player, ae, fda, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "delayed_aoe"})
			"block":
				if state.player != null and state.player.is_alive():
					var fb: int = DamageCalculator.calculate_block_gain(tamt, state.player)
					state.player.block += fb
					events.append({"type": "block_gained", "unit_id": state.player.id, "amount": fb, "total_block": state.player.block})
			"energy":
				state.energy += tamt
				events.append({"type": "energy_changed", "delta": tamt, "energy": state.energy})
			"draw":
				draw_cards(tamt, events)
		if echo_on and not bool(trig.get("is_echo", false)) and tamt >= 2 and not state.is_combat_over():
			queue_delayed_effect(1, tk, maxi(1, int(tamt / 2)), tid, events, true)
		if not state.is_combat_over():
			dispatch_trigger("on_delayed_triggered", {"kind": tk, "amount": tamt}, events)
		_check_combat_end(events)
	_sync_delayed_count_badge(events)


func _check_and_trigger_resonance_burst(enemy: UnitState, events: Array[Dictionary]) -> void:
	if enemy == null or not enemy.is_alive():
		return
	var guard: int = 0
	while enemy.is_alive() and enemy.get_status("resonance") >= 10 and guard < 8:
		guard += 1
		var keep_after: int = mini(6, state.player.get_status("aftershock")) if state.player != null else 0
		var next_r: int = enemy.add_status("resonance", -10 + keep_after)
		events.append({"type": "status_changed", "unit_id": enemy.id, "status": "resonance", "delta": -10 + keep_after, "value": next_r, "trigger": "resonance_burst"})
		if enemy.block > 0:
			enemy.block = 0
			events.append({"type": "block_stripped", "unit_id": enemy.id})
		var amp: int = state.player.get_status("resonance_amp") if state.player != null else 0
		var burst_dmg: int = 20 + amp
		apply_attack_damage(state.player, enemy, burst_dmg, events)
		if not state.is_combat_over():
			dispatch_trigger("on_resonance_burst", {"enemy_id": enemy.id, "damage": burst_dmg}, events)
		_check_combat_end(events)


func _check_and_trigger_elemental_meltdown(enemy: UnitState, events: Array[Dictionary]) -> void:
	if enemy == null or not enemy.is_alive():
		return
	var bm: int = enemy.get_status("burn_mark")
	var fm: int = enemy.get_status("frost_mark")
	if bm <= 0 or fm <= 0:
		return
	var react: int = mini(bm, fm)
	var n_bm: int = enemy.add_status("burn_mark", -react)
	var n_fm: int = enemy.add_status("frost_mark", -react)
	events.append({"type": "status_changed", "unit_id": enemy.id, "status": "burn_mark", "delta": -react, "value": n_bm, "trigger": "meltdown"})
	events.append({"type": "status_changed", "unit_id": enemy.id, "status": "frost_mark", "delta": -react, "value": n_fm, "trigger": "meltdown"})
	var m_amp: int = state.player.get_status("meltdown_amp") if state.player != null else 0
	var pierce_dmg: int = react * (5 + m_amp)
	enemy.hp = maxi(0, enemy.hp - pierce_dmg)
	events.append({"type": "damage_dealt", "source_id": "meltdown", "target_id": enemy.id, "raw_amount": pierce_dmg, "blocked": 0, "hp_damage": pierce_dmg, "target_hp": enemy.hp, "target_block": enemy.block})
	if enemy.hp <= 0:
		_handle_enemy_zero_hp(enemy, events)
	if state.player != null and state.player.is_alive():
		var m_blk: int = react * 2
		state.player.block += m_blk
		events.append({"type": "block_gained", "unit_id": state.player.id, "amount": m_blk, "total_block": state.player.block})
	if not state.is_combat_over():
		dispatch_trigger("on_meltdown_triggered", {"enemy_id": enemy.id, "stacks": react, "damage": pierce_dmg}, events)
	_check_combat_end(events)


func detonate_enemy_trick_bombs(enemy: UnitState, events: Array[Dictionary], mult: int = 1) -> void:
	if enemy == null or not enemy.is_alive():
		return
	var tb: int = enemy.get_status("trick_bomb")
	if tb <= 0:
		return
	enemy.set_status("trick_bomb", 0)
	events.append({"type": "status_changed", "unit_id": enemy.id, "status": "trick_bomb", "delta": -tb, "value": 0, "trigger": "trick_detonate"})
	var t_amp: int = state.player.get_status("trick_amp") if state.player != null else 0
	var tdmg: int = tb * (5 + t_amp) * maxi(1, mult)
	apply_attack_damage(state.player, enemy, tdmg, events)
	if not state.is_combat_over():
		dispatch_trigger("on_trick_detonated", {"enemy_id": enemy.id, "stacks": tb, "damage": tdmg}, events)
	_check_combat_end(events)


func _apply_card_oil_infusions(card: CardInstance, target_enemy: UnitState, events: Array[Dictionary]) -> void:
	if card == null or state == null or state.is_combat_over():
		return
	if card.oil_block_on_play > 0 and state.player != null and state.player.is_alive():
		state.player.block += card.oil_block_on_play
		events.append({"type": "block_gained", "unit_id": state.player.id, "amount": card.oil_block_on_play, "total_block": state.player.block})
	var etgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else _pick_random_alive_enemy()
	if etgt != null and etgt.is_alive():
		if card.oil_burn_mark > 0:
			apply_status_to_unit(etgt, "burn_mark", card.oil_burn_mark, "oil_infusion", events)
		if etgt.is_alive() and card.oil_frost_mark > 0:
			apply_status_to_unit(etgt, "frost_mark", card.oil_frost_mark, "oil_infusion", events)


## ==================== Phase 18.0 《愚者》与六大经典角色 Mod 内核方法 ====================

func _sync_arrows_badge(events: Array[Dictionary]) -> void:
	if state == null or state.player == null:
		return
	if not state.arrows_ui_unlocked:
		return
	var cur_a: int = state.arrows_available
	var prev_a: int = state.player.get_status("arrows_available")
	if cur_a != prev_a:
		state.player.set_status("arrows_available", cur_a)
		events.append({"type": "status_changed", "unit_id": state.player.id, "status": "arrows_available", "delta": cur_a - prev_a, "value": cur_a})


func dislodge_arrows_from_enemy(enemy: UnitState, max_count: int, events: Array[Dictionary], reason: String = "card") -> int:
	if enemy == null or state == null:
		return 0
	var cur_imp: int = enemy.get_status("impaled_arrows")
	if cur_imp <= 0:
		return 0
	state.arrows_ui_unlocked = true
	var pulled: int = mini(cur_imp, maxi(1, max_count))
	var left_imp: int = enemy.add_status("impaled_arrows", -pulled)
	if left_imp <= 0:
		state.enemy_impaled_hit_counter.erase(enemy.id)
	events.append({"type": "status_changed", "unit_id": enemy.id, "status": "impaled_arrows", "delta": -pulled, "value": left_imp, "trigger": "dislodge_" + reason})
	events.append({"type": "arrow_returned", "from_enemy_id": enemy.id, "count": pulled, "reason": reason})
	state.arrows_available = mini(state.max_arrows, state.arrows_available + pulled)
	state.arrows_dislodged_this_turn += pulled
	state.arrows_dislodged_combat += pulled
	_sync_arrows_badge(events)
	if state.player != null and state.player.is_alive():
		var je_v: int = state.player.get_status("joyful_echo")
		if je_v > 0:
			var je_blk: int = je_v * pulled
			state.player.block += je_blk
			events.append({"type": "block_gained", "unit_id": state.player.id, "amount": je_blk, "total_block": state.player.block})
	if not state.is_combat_over():
		dispatch_trigger("on_arrow_dislodged", {"enemy_id": enemy.id, "count": pulled, "reason": reason}, events)
	return pulled


func pay_blood_stained_max_hp(amount: int, events: Array[Dictionary]) -> void:
	if state == null or state.player == null or amount <= 0:
		return
	var actual_loss: int = mini(amount, maxi(0, state.player.max_hp - 1))
	if actual_loss <= 0:
		return
	state.player.max_hp -= actual_loss
	if state.player.hp > state.player.max_hp:
		state.player.hp = state.player.max_hp
	state.blood_stained_paid_combat += actual_loss
	events.append({
		"type": "max_hp_lost",
		"unit_id": state.player.id,
		"amount": actual_loss,
		"max_hp": state.player.max_hp,
		"unit_hp": state.player.hp
	})
	var ba_v: int = state.player.get_status("blood_altar")
	if ba_v > 0 and state.player.is_alive():
		for e_ba in state.enemies:
			if e_ba.is_alive():
				apply_attack_damage(state.player, e_ba, ba_v, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "blood_altar"})
		draw_cards(1, events)
	if not state.is_combat_over():
		dispatch_trigger("on_blood_stained_paid", {"amount": actual_loss, "total": state.blood_stained_paid_combat}, events)


func produce_engineer_material(count: int, pile: String, events: Array[Dictionary]) -> void:
	if count <= 0 or card_db == null:
		return
	var m_def: CardDefinition = card_db.get_card("eng_material")
	if m_def == null:
		return
	for _mi in range(count):
		create_card_into_pile(m_def, pile, false, events)


func consume_engineer_materials(max_count: int, allow_stock: bool, events: Array[Dictionary]) -> int:
	if state == null or max_count <= 0:
		return 0
	var consumed: int = 0
	var piles: Array = [state.hand, state.discard_pile, state.draw_pile] if allow_stock else [state.hand]
	for p_idx in range(piles.size()):
		if consumed >= max_count:
			break
		var p_arr: Array[CardInstance] = piles[p_idx]
		var found_m: Array[CardInstance] = []
		for ci_m in p_arr:
			if ci_m.definition.id == "eng_material":
				found_m.append(ci_m)
				if consumed + found_m.size() >= max_count:
					break
		for rm_m in found_m:
			p_arr.erase(rm_m)
			_move_card_to_exhaust(rm_m, "consume_material", events)
			consumed += 1
	if consumed > 0:
		state.materials_consumed_this_turn += consumed
		state.materials_consumed_combat += consumed
		for p_ch in [state.hand, state.draw_pile, state.discard_pile]:
			for ci_ch in p_ch:
				var c_inst: CardInstance = ci_ch
				if c_inst.get_charge_max(state) > 0:
					c_inst.charge_current += consumed
		if state.player != null and state.player.is_alive():
			var oc_v: int = state.player.get_status("overcharge_core")
			if oc_v > 0:
				var oc_blk: int = oc_v * consumed
				state.player.block += oc_blk
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": oc_blk, "total_block": state.player.block})
				for _oci in range(consumed):
					var oc_tgt: UnitState = _pick_random_alive_enemy()
					if oc_tgt != null:
						apply_attack_damage(state.player, oc_tgt, oc_v, events)
		if not state.is_combat_over():
			dispatch_trigger("on_material_consumed", {"count": consumed, "total": state.materials_consumed_combat}, events)
	return consumed


func _any_alive_enemy_intends_attack() -> bool:
	for e in state.enemies:
		if not e.is_alive():
			continue
		var acts: Variant = e.current_intent.get("actions", [])
		if acts is Array:
			for act in acts:
				if act is Dictionary and str((act as Dictionary).get("type", "")) == "damage":
					return true
	return false


func _sync_runes_badge(events: Array[Dictionary]) -> void:
	if state == null or state.player == null:
		return
	if not state.runes.is_empty():
		state.runes_ui_unlocked = true
	var cnt: int = state.runes.size()
	var prev: int = state.player.get_status("active_runes")
	if cnt != prev:
		state.player.set_status("active_runes", cnt)
		events.append({"type": "status_changed", "unit_id": state.player.id, "status": "active_runes", "delta": cnt - prev, "value": cnt})


func craft_runesmith_rune(
		rune_type: String,
		base_potency: int,
		ignis_cost: int,
		terra_cost: int,
		aqua_cost: int,
		fb_ignis: int,
		fb_terra: int,
		fb_aqua: int,
		source_card: CardInstance,
		events: Array[Dictionary]
	) -> bool:
	if state == null or state.player == null:
		return false
	var cur_i: int = state.player.get_status("elem_ignis")
	var cur_t: int = state.player.get_status("elem_terra")
	var cur_a: int = state.player.get_status("elem_aqua")
	var has_elems: bool = (cur_i >= ignis_cost and cur_t >= terra_cost and cur_a >= aqua_cost)
	var has_slot: bool = (state.runes.size() < CombatState.MAX_RUNE_SLOTS)
	if has_elems and has_slot:
		if ignis_cost > 0:
			apply_status_to_unit(state.player, "elem_ignis", -ignis_cost, "craft_rune", events)
		if terra_cost > 0:
			apply_status_to_unit(state.player, "elem_terra", -terra_cost, "craft_rune", events)
		if aqua_cost > 0:
			apply_status_to_unit(state.player, "elem_aqua", -aqua_cost, "craft_rune", events)
		var pot: int = maxi(1, base_potency + state.player.get_status("potency"))
		if source_card != null and source_card.enhance_stacks > 0:
			pot = int(round(float(pot) * (1.0 + 0.5 * float(source_card.enhance_stacks))))
		state.runes.append({"type": rune_type, "potency": pot})
		_sync_runes_badge(events)
		_trigger_master_anvil(events)
		if not state.is_combat_over():
			dispatch_trigger("on_rune_crafted", {"rune_type": rune_type, "potency": pot}, events)
		return true
	else:
		# 永不卡手配方铁律：元素不足或符文槽满时直接反向获得对应元素！
		var gi: int = fb_ignis if fb_ignis > 0 else ignis_cost
		var gt: int = fb_terra if fb_terra > 0 else terra_cost
		var ga: int = fb_aqua if fb_aqua > 0 else aqua_cost
		if gi == 0 and gt == 0 and ga == 0:
			gi = 1
		if gi > 0:
			apply_status_to_unit(state.player, "elem_ignis", gi, "craft_fallback", events)
		if gt > 0:
			apply_status_to_unit(state.player, "elem_terra", gt, "craft_fallback", events)
		if ga > 0:
			apply_status_to_unit(state.player, "elem_aqua", ga, "craft_fallback", events)
		return false


func break_runesmith_runes(mode: String, count: int, mult: int, preferred_enemy: UnitState, events: Array[Dictionary]) -> int:
	if state == null or state.runes.is_empty():
		return 0
	var eff_mult: int = maxi(1, mult)
	var broken: int = 0
	var max_b: int = state.runes.size() if mode == "all" else maxi(1, count)
	while not state.runes.is_empty() and broken < max_b and not state.is_combat_over():
		var idx: int = (state.runes.size() - 1) if mode == "back" else 0
		var rn: Dictionary = state.runes[idx]
		state.runes.remove_at(idx)
		broken += 1
		state.runes_broken_combat += 1
		var rtype: String = str(rn.get("type", "firestone"))
		var pot: int = maxi(1, int(rn.get("potency", 4))) * eff_mult
		match rtype:
			"firestone":
				var ftgt: UnitState = preferred_enemy if (preferred_enemy != null and preferred_enemy.is_alive()) else _pick_random_alive_enemy()
				if ftgt != null:
					apply_attack_damage(state.player, ftgt, pot, events)
			"protectio":
				state.player.block += pot
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": pot, "total_block": state.player.block})
			"spiculum":
				for es in state.enemies:
					if es.is_alive():
						apply_attack_damage(state.player, es, pot, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "rune_spiculum"})
						if es.is_alive():
							apply_status_to_unit(es, "vulnerable", 2, "rune_spiculum", events)
			"industria":
				var en_gain: int = maxi(1, eff_mult)
				state.energy += en_gain
				events.append({"type": "energy_changed", "delta": en_gain, "energy": state.energy})
				draw_cards(eff_mult, events)
			"medicina":
				var heal_v: int = maxi(3, int(pot / 2))
				var before_h: int = state.player.hp
				state.player.hp = mini(state.player.max_hp, state.player.hp + heal_v)
				if state.player.hp > before_h:
					events.append({"type": "hp_healed", "unit_id": state.player.id, "amount": state.player.hp - before_h, "unit_hp": state.player.hp})
				state.player.block += pot
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": pot, "total_block": state.player.block})
		_trigger_master_anvil(events)
		if not state.is_combat_over():
			dispatch_trigger("on_rune_broken", {"rune_type": rtype, "potency": pot}, events)
	_sync_runes_badge(events)
	return broken


func _trigger_master_anvil(events: Array[Dictionary]) -> void:
	if state.player == null or not state.player.is_alive():
		return
	var ma_v: int = state.player.get_status("master_anvil")
	if ma_v <= 0:
		return
	state.player.block += ma_v
	events.append({"type": "block_gained", "unit_id": state.player.id, "amount": ma_v, "total_block": state.player.block})
	var enh_cands: Array[CardInstance] = []
	for hc in state.hand:
		if not hc.definition.unplayable:
			enh_cands.append(hc)
	if not enh_cands.is_empty():
		var pick_c: CardInstance = enh_cands[rng.randi_range(0, enh_cands.size() - 1)]
		pick_c.enhance_stacks += 1


func _trigger_end_of_turn_runes(events: Array[Dictionary]) -> void:
	for rn in state.runes:
		if state.is_combat_over():
			break
		var rtype: String = str(rn.get("type", "firestone"))
		var pot: int = maxi(1, int(rn.get("potency", 4)))
		match rtype:
			"firestone":
				var ft: UnitState = _pick_random_alive_enemy()
				if ft != null:
					apply_attack_damage(state.player, ft, pot, events)
			"protectio":
				state.player.block += pot
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": pot, "total_block": state.player.block})
			"medicina":
				var mb: int = maxi(2, pot)
				state.player.block += mb
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": mb, "total_block": state.player.block})


func _sync_contracts_badge(events: Array[Dictionary]) -> void:
	if state == null or state.player == null:
		return
	var cnt: int = state.contracts.size()
	var prev: int = state.player.get_status("active_contracts")
	if cnt != prev:
		state.player.set_status("active_contracts", cnt)
		events.append({"type": "status_changed", "unit_id": state.player.id, "status": "active_contracts", "delta": cnt - prev, "value": cnt})


func sign_gambler_contract(cond: String, target_val: int, reward_kind: String, reward_amt: int, events: Array[Dictionary]) -> void:
	state.gambler_ui_unlocked = true
	state.contracts.append({
		"cond": cond,
		"target_val": maxi(1, target_val),
		"progress": 0,
		"reward_kind": reward_kind,
		"reward_amt": maxi(1, reward_amt)
	})
	_sync_contracts_badge(events)


func advance_gambler_contracts(cond: String, delta: int, events: Array[Dictionary]) -> void:
	if state == null or state.contracts.is_empty() or delta <= 0:
		return
	var remaining: Array[Dictionary] = []
	var fulfilled: Array[Dictionary] = []
	for ct_raw in state.contracts:
		var ct: Dictionary = ct_raw
		if str(ct.get("cond", "")) == cond:
			ct["progress"] = int(ct.get("progress", 0)) + delta
			if int(ct["progress"]) >= int(ct.get("target_val", 1)):
				fulfilled.append(ct)
			else:
				remaining.append(ct)
		else:
			remaining.append(ct)
	if fulfilled.is_empty():
		return
	state.contracts = remaining
	_sync_contracts_badge(events)
	for fct in fulfilled:
		if state.is_combat_over():
			break
		state.contracts_fulfilled_combat += 1
		var rk: String = str(fct.get("reward_kind", "damage_all"))
		var ramt: int = maxi(1, int(fct.get("reward_amt", 12)))
		match rk:
			"damage_all":
				for ec in state.enemies:
					if ec.is_alive():
						apply_attack_damage(state.player, ec, ramt, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "contract"})
			"block_draw":
				state.player.block += ramt
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": ramt, "total_block": state.player.block})
				draw_cards(2, events)
			"gold_energy":
				apply_status_to_unit(state.player, "combat_gold", ramt, "contract", events)
				state.energy += 2
				events.append({"type": "energy_changed", "delta": 2, "energy": state.energy})
		var he_v: int = state.player.get_status("house_edge")
		if he_v > 0:
			for ehe in state.enemies:
				if ehe.is_alive():
					apply_attack_damage(state.player, ehe, he_v, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "house_edge"})
		if not state.is_combat_over():
			dispatch_trigger("on_contract_fulfilled", {"reward_kind": rk, "amount": ramt}, events)


func _process_card_poker_suit(card: CardInstance, target_enemy: UnitState, events: Array[Dictionary]) -> void:
	if card == null or state == null or state.player == null or state.is_combat_over():
		return
	var s: String = card.definition.get_suit(card.is_effectively_upgraded(state))
	if s.is_empty():
		return
	state.gambler_ui_unlocked = true
	state.suits_played_this_turn.append(s)

	# 1. 同花三连（Flush）：本回合累计打出 3 张同一花色牌（每种花色每回合触发 1 次）
	var same_cnt: int = 0
	var distinct_suits: Dictionary = {}
	for ps in state.suits_played_this_turn:
		distinct_suits[ps] = true
		if ps == s:
			same_cnt += 1
	if same_cnt >= 3 and not state.flushed_suits_this_turn.has(s):
		state.flushed_suits_this_turn[s] = true
		match s:
			"spade":
				var sp_tgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else _pick_random_alive_enemy()
				if sp_tgt != null:
					apply_attack_damage(state.player, sp_tgt, 8, events)
				events.append({"type": "poker_suit_bonus", "kind": "flush", "suit": "spade", "label": "♠黑桃同花！8点飞牌穿刺"})
			"heart":
				state.player.block += 7
				events.append({"type": "block_gained", "unit_id": state.player.id, "amount": 7, "total_block": state.player.block})
				events.append({"type": "poker_suit_bonus", "kind": "flush", "suit": "heart", "label": "♥红桃同花！+7格挡"})
			"club":
				for p_arr in [state.hand, state.draw_pile, state.discard_pile]:
					for ci_t in p_arr:
						if (ci_t as CardInstance).definition.id == "gambler_tool":
							(ci_t as CardInstance).bonus_damage += 2
				draw_cards(1, events)
				events.append({"type": "poker_suit_bonus", "kind": "flush", "suit": "club", "label": "♣梅花同花！抽1牌&诡器+2伤"})
			"diamond":
				apply_status_to_unit(state.player, "combat_gold", 4, "diamond_flush", events)
				state.energy += 1
				events.append({"type": "energy_changed", "delta": 1, "energy": state.energy})
				events.append({"type": "poker_suit_bonus", "kind": "flush", "suit": "diamond", "label": "♦方块同花！+4赌金&+1能量"})

	# 2. 四花大满贯（Royal Four Suits）：单回合集齐 ♠ ♥ ♣ ♦ 全部四种花色（每回合限 1 次）
	if not state.royal_suits_triggered_turn and distinct_suits.size() >= 4 and not state.is_combat_over():
		state.royal_suits_triggered_turn = true
		apply_status_to_unit(state.player, "combat_gold", 5, "royal_suits", events)
		state.energy += 1
		events.append({"type": "energy_changed", "delta": 1, "energy": state.energy})
		draw_cards(2, events)
		events.append({"type": "poker_suit_bonus", "kind": "royal_four", "suit": "all", "label": "♠♥♣♦四花大满贯！+1费+5赌金+抽2牌"})


func perform_prophet_foresight(amount: int, events: Array[Dictionary]) -> int:
	if state == null or amount <= 0:
		return 0
	var extra_scry: int = 1 if (state.player != null and state.player.get_status("astral_stance") > 0) else 0
	var look_n: int = mini(state.draw_pile.size(), amount + extra_scry)
	state.foresight_count_this_turn += 1
	state.foresight_count_combat += 1
	var discarded_n: int = 0
	if look_n > 0:
		var top_slice: Array[CardInstance] = []
		for _li in range(look_n):
			top_slice.append(state.draw_pile.pop_back())
		var keep_stack: Array[CardInstance] = []
		for sc_c in top_slice:
			var want_discard: bool = false
			if sc_c.definition.type == "status" or sc_c.definition.unplayable or sc_c.is_sly(state):
				want_discard = true
			else:
				for pr in sc_c.get_active_passive_rules(state):
					if str(pr.get("trigger", "")) == "on_foresight_discarded":
						want_discard = true
						break
				if not want_discard and (sc_c.definition.rarity in ["starter", "basic"] or CardSynergyService.is_basic_excluded_card(sc_c.definition.id)) and state.draw_pile.size() + keep_stack.size() >= 2:
					want_discard = true
			if want_discard:
				discarded_n += 1
				state.foresight_discarded_this_turn += 1
				var sly_on: bool = sc_c.is_sly(state)
				if sly_on and not state.is_combat_over():
					_execute_card_play_pipeline(sc_c, _pick_random_alive_enemy(), 0, 0, false, events)
				else:
					state.discard_pile.append(sc_c)
				for pr2 in sc_c.get_active_passive_rules(state):
					if str(pr2.get("trigger", "")) == "on_foresight_discarded":
						var fctx: Dictionary = {"card": sc_c, "target_enemy": state.get_primary_enemy()}
						ActionExecutor.execute_actions(pr2.get("actions", []), self, fctx, events)
				if state.player != null and state.player.get_status("divine_scale") > 0:
					var ds_cap: int = state.player.get_status("divine_scale")
					if state.divine_scale_procs_this_turn < ds_cap:
						state.divine_scale_procs_this_turn += 1
						state.energy += 1
						events.append({"type": "energy_changed", "delta": 1, "energy": state.energy})
						draw_cards(1, events)
			else:
				keep_stack.append(sc_c)
		keep_stack.reverse()
		for kc in keep_stack:
			state.draw_pile.append(kc)
	if state.player != null and state.player.is_alive():
		var kf_v: int = state.player.get_status("know_fate")
		if kf_v > 0:
			state.player.block += kf_v
			events.append({"type": "block_gained", "unit_id": state.player.id, "amount": kf_v, "total_block": state.player.block})
			var kft: UnitState = _pick_random_alive_enemy()
			if kft != null:
				apply_attack_damage(state.player, kft, kf_v, events)
	if not state.is_combat_over():
		dispatch_trigger("on_foresight", {"looked": look_n, "discarded": discarded_n}, events)
	return discarded_n


func _run_phase18_start_of_turn_passives(events: Array[Dictionary]) -> void:
	if state.player == null or not state.player.is_alive():
		return
	# 1. 愚者：神话形态（随机生成塔罗衍生牌）
	var mf_v: int = state.player.get_status("mythic_form")
	if mf_v > 0:
		var tarots: Array[String] = ["tarot_chariot", "tarot_tower", "tarot_star", "tarot_judgement"]
		for _mfi in range(mf_v):
			var t_def: CardDefinition = card_db.get_card(tarots[rng.randi_range(0, tarots.size() - 1)])
			if t_def != null:
				create_card_into_pile(t_def, "hand", false, events)
	# 2. 邪教徒：暗黑咏唱（加仪式）+ 羽翼风暴（随机三色羽毛）
	var dc_v: int = state.player.get_status("dark_chant")
	if dc_v > 0:
		apply_status_to_unit(state.player, "ritual", dc_v, "dark_chant", events)
	var fs_v: int = state.player.get_status("feather_storm")
	if fs_v > 0:
		var f_ids: Array[String] = ["feather_black", "feather_blue", "feather_gold"]
		for _fsi in range(fs_v):
			var f_def: CardDefinition = card_db.get_card(f_ids[rng.randi_range(0, f_ids.size() - 1)])
			if f_def != null:
				create_card_into_pile(f_def, "hand", false, events)
	# 3. 工程师：流水线（生产材料）
	var al_v: int = state.player.get_status("assembly_line")
	if al_v > 0:
		produce_engineer_material(al_v, "hand", events)
	# 4. 符文铁匠：勤勉符文（industria）抽牌/产费 + 元素熔炉（各加三元素）
	for rn_i in state.runes:
		if str(rn_i.get("type", "")) == "industria":
			var ipot: int = int(rn_i.get("potency", 1))
			if ipot >= 3:
				state.energy += 1
				events.append({"type": "energy_changed", "delta": 1, "energy": state.energy})
			draw_cards(1, events)
	var ef_v: int = state.player.get_status("elemental_furnace")
	if ef_v > 0:
		apply_status_to_unit(state.player, "elem_ignis", ef_v, "elemental_furnace", events)
		apply_status_to_unit(state.player, "elem_terra", ef_v, "elemental_furnace", events)
		apply_status_to_unit(state.player, "elem_aqua", ef_v, "elemental_furnace", events)
	# 5. 蛇教赌徒：无伤契约跨回合结算 + 灌铅骰子（筹码+抽牌）
	if not state.contracts.is_empty():
		if not state.took_damage_last_turn and state.turn_number > 1:
			advance_gambler_contracts("no_damage_turn", 1, events)
		else:
			var kept_ct: Array[Dictionary] = []
			for c_chk in state.contracts:
				if str((c_chk as Dictionary).get("cond", "")) != "no_damage_turn" or state.turn_number <= 1:
					kept_ct.append(c_chk)
			state.contracts = kept_ct
			_sync_contracts_badge(events)
	var ld_v: int = state.player.get_status("loaded_dice")
	if ld_v > 0:
		apply_status_to_unit(state.player, "combat_gold", ld_v, "loaded_dice", events)
		draw_cards(1, events)
	# 6. 先知：预言自然蓄满 10 层时自动降下终命神罚（每层 4 点全体伤害）
	var pr_v: int = state.player.get_status("prophecy")
	if pr_v >= 10:
		state.player.set_status("prophecy", 0)
		events.append({"type": "status_changed", "unit_id": state.player.id, "status": "prophecy", "delta": -pr_v, "value": 0, "trigger": "prophecy_judgment"})
		var judge_dmg: int = pr_v * 4
		for ep in state.enemies:
			if ep.is_alive():
				apply_attack_damage(state.player, ep, judge_dmg, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "prophecy"})
	# 7. 地壳行者：板块构造（回合初获地壳）
	var tp_v: int = state.player.get_status("tectonic_plate")
	if tp_v > 0:
		apply_status_to_unit(state.player, "crust", tp_v, "tectonic_plate", events)


## === Phase 19.0 【剑匣剑尊 · 藏锋】剑匣核心引擎 ===

func unsheathe_swords(count: int, events: Array[Dictionary]) -> int:
	if state == null or count <= 0:
		return 0
	state.swordbox_ui_unlocked = true
	var moved: int = mini(count, maxi(0, state.sheathed_swords))
	if moved <= 0:
		return 0
	state.sheathed_swords -= moved
	state.unsheathed_swords += moved
	state.swords_unsheathed_turn += moved
	events.append({
		"type": "swordbox_changed",
		"action": "unsheathe",
		"count": moved,
		"sheathed": state.sheathed_swords,
		"unsheathed": state.unsheathed_swords,
		"max_swords": state.max_swords
	})
	if state.player != null:
		var sq_v: int = state.player.get_status("sword_qi_surge")
		if sq_v > 0 and not state.is_combat_over():
			for eq in state.enemies:
				if eq.is_alive():
					apply_status_to_unit(eq, "sword_mark", sq_v * moved, "sword_qi_surge", events)
	if not state.is_combat_over():
		dispatch_trigger("on_sword_unsheathed", {"count": moved}, events)
	return moved


func sheathe_swords(count: int, events: Array[Dictionary]) -> int:
	if state == null:
		return 0
	state.swordbox_ui_unlocked = true
	var req: int = state.unsheathed_swords if count < 0 else count
	if req <= 0:
		return 0
	var moved: int = mini(req, maxi(0, state.unsheathed_swords))
	if moved <= 0:
		return 0
	state.unsheathed_swords -= moved
	state.sheathed_swords += moved
	state.swords_sheathed_turn += moved
	events.append({
		"type": "swordbox_changed",
		"action": "sheathe",
		"count": moved,
		"sheathed": state.sheathed_swords,
		"unsheathed": state.unsheathed_swords,
		"max_swords": state.max_swords
	})
	if state.player != null and not state.is_combat_over():
		var res_v: int = state.player.get_status("swordbox_resonance")
		if res_v > 0:
			apply_status_to_unit(state.player, "vigor", res_v * moved, "swordbox_resonance", events)
			if state.resonance_draws_this_turn < 2:
				state.resonance_draws_this_turn += 1
				draw_cards(1, events)
	if not state.is_combat_over():
		dispatch_trigger("on_sword_sheathed", {"count": moved}, events)
	return moved


func forge_new_swords(count: int, unsheathe_now: bool, events: Array[Dictionary]) -> int:
	if state == null or count <= 0:
		return 0
	state.swordbox_ui_unlocked = true
	var forged: int = 0
	for _fi in range(count):
		var cur_total: int = state.get_total_intact_swords()
		if cur_total >= state.max_swords and state.max_swords < CombatState.MAX_SWORDBOX_SLOTS:
			state.max_swords += 1
		if state.get_total_intact_swords() < state.max_swords:
			if unsheathe_now:
				state.unsheathed_swords += 1
				state.swords_unsheathed_turn += 1
			else:
				state.sheathed_swords += 1
			forged += 1
	if forged > 0:
		events.append({
			"type": "swordbox_changed",
			"action": "forge",
			"count": forged,
			"sheathed": state.sheathed_swords,
			"unsheathed": state.unsheathed_swords,
			"max_swords": state.max_swords
		})
	return forged


func shatter_swords(count: int, fragment_pile: String, fragment_count: int, events: Array[Dictionary]) -> int:
	if state == null or count <= 0:
		return 0
	state.swordbox_ui_unlocked = true
	var broken: int = 0
	for _si in range(count):
		if state.unsheathed_swords > 0:
			state.unsheathed_swords -= 1
			broken += 1
		elif state.sheathed_swords > 0:
			state.sheathed_swords -= 1
			broken += 1
		else:
			break
	if broken <= 0:
		return 0
	state.swords_shattered_turn += broken
	state.swords_shattered_combat += broken
	events.append({
		"type": "swordbox_changed",
		"action": "shatter",
		"count": broken,
		"sheathed": state.sheathed_swords,
		"unsheathed": state.unsheathed_swords,
		"max_swords": state.max_swords
	})
	if card_db != null and fragment_count > 0:
		var frag_def: CardDefinition = card_db.get_card("m2_broken_blade")
		if frag_def != null:
			for _fk in range(broken * fragment_count):
				create_card_into_pile(frag_def, fragment_pile, false, events, false)
	if state.player != null and not state.is_combat_over():
		var st_dmg: int = state.player.get_status("shatter_storm")
		if st_dmg > 0:
			for esh in state.enemies:
				if esh.is_alive():
					apply_attack_damage(state.player, esh, st_dmg * broken, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "shatter_storm"})
					if esh.is_alive():
						apply_status_to_unit(esh, "sword_mark", 2 * broken, "shatter_storm", events)
	if not state.is_combat_over():
		dispatch_trigger("on_sword_shattered", {"count": broken}, events)
	return broken


func _trigger_unsheathed_sword_chase(preferred_target: UnitState, events: Array[Dictionary]) -> void:
	if state == null or state.unsheathed_swords <= 0 or state.player == null or state.is_combat_over():
		return
	var chase_cnt: int = state.unsheathed_swords
	var base_chase: int = 2 + state.player.get_status("sword_chase_bonus")
	var seeker_v: int = state.player.get_status("sword_seeker")
	var first_tid: String = ""
	for i in range(chase_cnt):
		if state.is_combat_over():
			break
		var tgt: UnitState = preferred_target if (preferred_target != null and preferred_target.is_alive()) else _pick_random_alive_enemy()
		if tgt == null:
			break
		if first_tid.is_empty():
			first_tid = tgt.id
		var dmg: float = float(maxi(1, base_chase))
		if tgt.get_status("vulnerable") > 0:
			var vuln_mult: float = 1.5 + float(state.get_relic_effect_int("vulnerable_extra_pct")) / 100.0
			dmg *= vuln_mult
		var final_chase: int = maxi(1, int(floor(dmg)))
		apply_attack_damage(state.player, tgt, final_chase, events, {"is_sword_chase": true, "sword_idx": i})
		if seeker_v > 0 and tgt.is_alive() and not state.is_combat_over():
			apply_status_to_unit(tgt, "sword_mark", seeker_v, "sword_seeker", events)
	if not first_tid.is_empty():
		events.append({"type": "flying_sword_chase", "target_id": first_tid, "sword_count": chase_cnt})


func _trigger_end_of_turn_swordbox(events: Array[Dictionary]) -> void:
	if state == null or state.player == null or state.is_combat_over():
		return
	var boundless: bool = (state.player.get_status("boundless_sword_domain") > 0)
	var eff_sheathed: int = state.sheathed_swords + (state.unsheathed_swords if boundless else 0)
	if eff_sheathed > 0:
		var hid_v: int = state.player.get_status("hidden_edge")
		var ward_blk: int = eff_sheathed * 2 + (eff_sheathed if hid_v > 0 else 0)
		state.player.block += ward_blk
		events.append({"type": "block_gained", "unit_id": state.player.id, "amount": ward_blk, "total_block": state.player.block})
		if hid_v > 0:
			apply_status_to_unit(state.player, "vigor", eff_sheathed * hid_v, "hidden_edge", events)
	var furnace_v: int = state.player.get_status("furnace_sword_heart")
	if furnace_v > 0 and state.swords_shattered_turn > 0:
		var missing_s: int = maxi(0, state.max_swords - state.get_total_intact_swords())
		if missing_s > 0:
			forge_new_swords(mini(furnace_v, missing_s), false, events)


func discard_potion(slot_idx: int) -> bool:
	if state == null or slot_idx < 0 or slot_idx >= state.active_potions.size():
		return false
	state.active_potions.remove_at(slot_idx)
	return true


func use_potion(slot_idx: int, target_idx: int = 0, potion_db: PotionDatabase = null) -> Array[Dictionary]:
	## Phase 21.0：战斗内使用药水（支持全部 34 瓶 STS2 通用与职业药水、神圣树皮翻倍与击杀/胜负即时校验）
	var events: Array[Dictionary] = []
	if state == null or state.is_combat_over() or state.phase != CombatState.Phase.PLAYER_TURN:
		return events
	if slot_idx < 0 or slot_idx >= state.active_potions.size():
		return events
	var pot: Dictionary = state.active_potions[slot_idx].duplicate(true)
	if str(pot.get("target", "")) == "passive":
		return events

	state.active_potions.remove_at(slot_idx)
	var mult: int = PotionDatabase.get_potion_potency_mult(state.active_relics)
	var p_name: String = str(pot.get("name", "药水"))
	events.append({
		"type": "potion_used",
		"potion_id": str(pot.get("id", "")),
		"potion_name": p_name
	})

	# 解析有效目标敌人
	var tgt_enemy: UnitState = null
	if target_idx >= 0 and target_idx < state.enemies.size() and state.enemies[target_idx].is_targetable():
		tgt_enemy = state.enemies[target_idx]
	else:
		for e in state.enemies:
			if e.is_targetable():
				tgt_enemy = e
				break

	for ef in pot.get("effects", []):
		if not (ef is Dictionary):
			continue
		var d: Dictionary = ef as Dictionary
		var et: String = str(d.get("type", ""))
		var amt: int = int(d.get("amount", 0)) * mult
		match et:
			"damage":
				if tgt_enemy != null and tgt_enemy.is_alive():
					var absorbed: int = mini(tgt_enemy.block, amt)
					tgt_enemy.block -= absorbed
					var hp_dmg: int = maxi(0, amt - absorbed)
					tgt_enemy.hp = maxi(0, tgt_enemy.hp - hp_dmg)
					events.append({
						"type": "damage_dealt",
						"source": "player",
						"target_id": tgt_enemy.id,
						"amount": hp_dmg,
						"blocked": absorbed,
						"unit_hp": tgt_enemy.hp
					})
					if tgt_enemy.hp <= 0:
						_handle_enemy_zero_hp(tgt_enemy, events)
			"damage_all":
				for e_all in state.enemies:
					if not e_all.is_alive() or e_all.is_dormant:
						continue
					var abs2: int = mini(e_all.block, amt)
					e_all.block -= abs2
					var hd2: int = maxi(0, amt - abs2)
					e_all.hp = maxi(0, e_all.hp - hd2)
					events.append({
						"type": "damage_dealt",
						"source": "player",
						"target_id": e_all.id,
						"amount": hd2,
						"blocked": abs2,
						"unit_hp": e_all.hp
					})
					if e_all.hp <= 0:
						_handle_enemy_zero_hp(e_all, events)
			"block":
				if state.player != null:
					state.player.block += amt
					events.append({"type": "block_gained", "target": "player", "amount": amt, "total_block": state.player.block})
			"gain_energy":
				state.energy += amt
				events.append({"type": "energy_changed", "energy": state.energy, "max_energy": state.max_energy})
			"draw":
				draw_cards(amt, events)
			"apply_status":
				var sid: String = str(d.get("status", ""))
				var st_tgt: String = str(d.get("target", "self"))
				if st_tgt == "enemy":
					if tgt_enemy != null and tgt_enemy.is_alive():
						apply_status_to_unit(tgt_enemy, sid, amt, "potion", events)
				elif st_tgt == "all_enemies":
					for e_st in state.enemies:
						if e_st.is_alive() and not e_st.is_dormant:
							apply_status_to_unit(e_st, sid, amt, "potion", events)
				else:
					if state.player != null:
						apply_status_to_unit(state.player, sid, amt, "potion", events)
			"heal_hp":
				if state.player != null:
					var old_h: int = state.player.hp
					state.player.hp = mini(state.player.max_hp, state.player.hp + amt)
					events.append({"type": "hp_healed", "target": "player", "amount": state.player.hp - old_h, "unit_hp": state.player.hp})
			"heal_pct":
				if state.player != null:
					var h_v: int = maxi(1, int(round(float(state.player.max_hp) * float(amt) / 100.0)))
					var old_h2: int = state.player.hp
					state.player.hp = mini(state.player.max_hp, state.player.hp + h_v)
					events.append({"type": "hp_healed", "target": "player", "amount": state.player.hp - old_h2, "unit_hp": state.player.hp})
			"gain_max_hp":
				if state.player != null:
					state.player.max_hp += amt
					state.player.hp = mini(state.player.max_hp, state.player.hp + amt)
					events.append({"type": "hp_healed", "target": "player", "amount": amt, "unit_hp": state.player.hp})
			"add_cards_to_hand":
				var cid_a: String = str(d.get("card_id", ""))
				var upg_a: bool = bool(d.get("upgraded", false))
				var cdef_a: CardDefinition = card_db.get_card(cid_a) if card_db != null else null
				if cdef_a != null:
					for _k in range(amt):
						if state.hand.size() < CombatState.MAX_HAND_SIZE:
							create_card_into_pile(cdef_a, "hand", false, events, upg_a)
			"add_random_type_card_zero":
				var want_type: String = str(d.get("card_type", "attack"))
				if card_db != null:
					var pool_defs: Array[CardDefinition] = []
					for cd in card_db.get_all_cards():
						if cd.type != want_type or cd.unplayable or cd.rarity == "basic":
							continue
						if not state.allowed_card_pools.is_empty() and not state.allowed_card_pools.has(cd.get_card_pool()):
							continue
						pool_defs.append(cd)
					if not pool_defs.is_empty():
						for _k2 in range(amt):
							if state.hand.size() < CombatState.MAX_HAND_SIZE:
								var picked_cd: CardDefinition = pool_defs[rng.randi_range(0, pool_defs.size() - 1)]
								create_card_into_pile(picked_cd, "hand", true, events, false)
			"upgrade_all_hand":
				for hc in state.hand:
					if hc.definition != null and hc.definition.has_upgrade():
						hc.upgraded = true
			"gamble_redraw":
				var extra_d: int = int(d.get("extra_draw", 1)) * mult
				var disc_n: int = state.hand.size()
				while not state.hand.is_empty():
					var rm_c: CardInstance = state.hand.pop_back()
					state.discard_pile.append(rm_c)
				draw_cards(disc_n + extra_d, events)
			"retrieve_best_discard_zero":
				if not state.discard_pile.is_empty() and state.hand.size() < CombatState.MAX_HAND_SIZE:
					var best_di: int = 0
					var best_ds: int = -99
					for di in range(state.discard_pile.size()):
						var dci: CardInstance = state.discard_pile[di]
						if dci.definition == null or dci.definition.unplayable:
							continue
						var ds: int = 30 if dci.definition.rarity == "rare" else (20 if dci.definition.rarity == "uncommon" else (10 if dci.definition.rarity == "common" else 2))
						if ds > best_ds:
							best_ds = ds
							best_di = di
					var got_ci: CardInstance = state.discard_pile.pop_at(best_di)
					got_ci.free_this_turn = true
					state.hand.append(got_ci)
			"channel_orb":
				var ot: String = str(d.get("orb_type", "dark"))
				for _ko in range(amt):
					channel_orb(ot, events)
			"gain_stars":
				gain_stars(amt, events)
			"forge_blade":
				forge_sovereign_blade(amt, events)
			"summon_osty":
				summon_osty(amt, events)
			"play_top_draw_cards":
				for _kp in range(amt):
					if state.is_combat_over():
						break
					if state.draw_pile.is_empty() and not state.discard_pile.is_empty():
						state.draw_pile.append_array(state.discard_pile)
						state.discard_pile.clear()
						rng.shuffle_array(state.draw_pile)
					if state.draw_pile.is_empty():
						break
					var top_c: CardInstance = state.draw_pile.pop_back()
					if top_c.definition == null or top_c.definition.unplayable:
						state.discard_pile.append(top_c)
						continue
					top_c.free_this_turn = true
					state.hand.append(top_c)
					var auto_ti: int = 0
					for ei_a in range(state.enemies.size()):
						if state.enemies[ei_a].is_targetable():
							auto_ti = ei_a
							break
					if can_play_card(top_c.uid):
						play_card(top_c.uid, auto_ti)
			"fill_empty_potions":
				if potion_db != null:
					while state.active_potions.size() < state.max_potion_slots:
						var np: Dictionary = potion_db.roll_random_potion(rng, state.allowed_card_pools)
						if np.is_empty():
							break
						state.active_potions.append(np)

	_check_combat_end(events)
	events_emitted.emit(events)
	return events


func clone_for_search() -> CombatController:
	## 确定性无 UI 战斗快照克隆，专供离线评测器的单回合出牌序列束搜索（Turn Beam Search）使用。
	var c := CombatController.new(card_db, enemy_db)
	c.state = state.clone() if state != null else CombatState.new()
	c.rule_engine = rule_engine.clone() if rule_engine != null else RuleEngine.new()
	c.rng = rng.clone() if rng != null else SeededRNG.new(12345)
	c._enemy_defs = _enemy_defs.duplicate()
	c._synced_rule_status_keys = _synced_rule_status_keys.duplicate(true)
	c._next_card_uid = _next_card_uid
	c._is_initial_turn_draw = _is_initial_turn_draw
	c._draw_batch_depth = 0
	c._queued_auto_plays = []
	c._resolving_auto_play_queue = false
	return c
