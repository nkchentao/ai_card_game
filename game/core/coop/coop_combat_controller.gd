class_name CoopCombatController
extends RefCounted

## Phase 8.1 《杀戮尖塔 2》1:1 局域网联机多英雄同步战斗引擎（纯逻辑，零 UI 依赖，房主权威）：
## 1. 官方精确敌人缩放：
##    - HP & Block = floor(base × playerCount × actMultiplier)（Act1=1.1x / Act2-3=1.2x / Act3 Boss=1.3x）
##    - 防御/阈值特性（artifact/plating/buffer/slippery/plow/skittish/metallicize）= base × (2N - 1)
## 2. 全员同步出牌（Simultaneous Turns）：存活玩家同时抽牌、自由出牌，易伤/虚弱/毒/灾厄实时跨玩家共享；
##    全员存活者均点击【结束回合】后（未全员锁定前支持取消）才统一进入敌人回合；
## 3. 敌人全体攻击 + Tank 分伤光环 + 奥斯提替主抗伤 + 倒地阵亡 + 胜利后阵亡队友 1 HP 自动复活；
## 4. 完整支持 20 张《杀戮尖塔 2》官方联机专属协作卡牌（ally / all_allies / 全队联动被动）。

signal state_changed(events: Array[Dictionary])

const SCALED_DEFENSE_STATUSES: Array[String] = [
	"artifact", "plating", "buffer", "slippery", "plow", "skittish", "metallicize"
]

var card_db: CardDatabase = null
var enemy_db: EnemyDatabase = null
var state: CoopCombatState = null


func _init(p_card_db: CardDatabase, p_enemy_db: EnemyDatabase) -> void:
	card_db = p_card_db
	enemy_db = p_enemy_db


static func get_act_hp_multiplier(act_index: int, is_boss: bool = false) -> float:
	## 1:1 《杀戮尖塔 2》官方联机幕系数：Act1=1.1x / Act2=1.2x / Act3常规=1.2x / Act3 Boss=1.3x
	if act_index <= 0:
		return 1.1
	if act_index == 1:
		return 1.2
	return 1.3 if is_boss else 1.2


static func calc_scaled_enemy_hp(base_hp: int, player_count: int, act_index: int, is_boss: bool = false) -> int:
	var n: int = clampi(player_count, 1, 4)
	if n <= 1:
		return base_hp
	var mult: float = float(n) * get_act_hp_multiplier(act_index, is_boss)
	return maxi(1, int(floor(float(base_hp) * mult + 1e-6)))


static func calc_scaled_enemy_block(base_block: int, player_count: int, act_index: int, is_boss: bool = false) -> int:
	var n: int = clampi(player_count, 1, 4)
	if n <= 1 or base_block <= 0:
		return base_block
	var mult: float = float(n) * get_act_hp_multiplier(act_index, is_boss)
	return maxi(1, int(floor(float(base_block) * mult + 1e-6)))


static func calc_scaled_defense_status(base_stacks: int, player_count: int) -> int:
	## 1:1 《杀戮尖塔 2》防御/阈值特性倍率：1P=1x / 2P=3x / 3P=5x / 4P=7x（即 2N - 1）
	var n: int = clampi(player_count, 1, 4)
	if n <= 1 or base_stacks <= 0:
		return base_stacks
	return base_stacks * (2 * n - 1)


func start_coop_combat(
		player_configs: Array[Dictionary],
		enemy_ids: Array[String],
		seed_val: int = 20261206,
		difficulty_level: int = 3,
		act_index: int = 0,
		is_boss: bool = false
	) -> Array[Dictionary]:
	## player_configs 每项格式：
	## {peer_id, name, role_id, theme_color, deck_ids, hp, max_hp, bonuses, is_ai_bot}
	state = CoopCombatState.new()
	state.phase = CoopCombatState.Phase.PLAYER_TURN
	state.turn_number = 1
	state.act_index = act_index
	state.is_boss_encounter = is_boss
	state.difficulty_level = clampi(difficulty_level, 1, 5)
	state.battle_seed = seed_val
	state.rng = SeededRNG.new(seed_val)

	var p_count: int = maxi(1, player_configs.size())
	var events: Array[Dictionary] = []

	# 1. 创建第一名队员的控制器以复用标准敌人生成与难度缩放，随后应用官方联机人数缩放
	var shared_enemies: Array[UnitState] = []
	for i in range(player_configs.size()):
		var cfg: Dictionary = player_configs[i]
		var ps := CoopPlayerState.new()
		ps.player_index = i
		ps.peer_id = int(cfg.get("peer_id", i + 1))
		ps.player_name = str(cfg.get("name", "旅者 %d" % (i + 1)))
		ps.role_id = str(cfg.get("role_id", "cinder_breaker"))
		ps.theme_color = str(cfg.get("theme_color", "#f97316"))
		ps.is_ai_bot = bool(cfg.get("is_ai_bot", false))

		var deck_ids: Array[String] = []
		var raw_deck: Variant = cfg.get("deck_ids", ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend", "bash", "shrug_it_off"])
		if raw_deck is Array:
			for cid in raw_deck:
				deck_ids.append(str(cid))
		var hp_val: int = int(cfg.get("hp", 80))
		var mhp_val: int = int(cfg.get("max_hp", 80))
		var bonuses: Dictionary = cfg.get("bonuses", {}) if (cfg.get("bonuses", {}) is Dictionary) else {}

		var p_ctrl := CombatController.new(card_db, enemy_db)
		p_ctrl.start_combat(deck_ids, enemy_ids, seed_val + i * 977, ps.player_name, state.difficulty_level, hp_val, mhp_val, bonuses)
		ps.ctrl = p_ctrl
		ps.is_downed = (p_ctrl.state.player.hp <= 0)
		ps.turn_ended = ps.is_downed

		if i == 0:
			shared_enemies = p_ctrl.state.enemies
			# 应用《杀戮尖塔 2》官方联机缩放公式到共享敌人！
			for e_unit in shared_enemies:
				var scaled_hp: int = calc_scaled_enemy_hp(e_unit.max_hp, p_count, act_index, is_boss)
				e_unit.max_hp = scaled_hp
				e_unit.hp = scaled_hp
				for st_k in SCALED_DEFENSE_STATUSES:
					var base_st: int = e_unit.get_status(st_k)
					if base_st > 0:
						e_unit.set_status(st_k, calc_scaled_defense_status(base_st, p_count))
		else:
			# 所有队员共享同一批敌人 UnitState 引用，确保易伤/中毒/灾厄/扣血 100% 实时互通！
			p_ctrl.state.enemies = shared_enemies

		state.players.append(ps)

	state.enemies = shared_enemies
	events.append({
		"type": "coop_combat_started",
		"player_count": p_count,
		"act_index": act_index,
		"is_boss": is_boss,
		"enemy_count": shared_enemies.size()
	})
	state.event_log.append_array(events)
	state_changed.emit(events)
	return events


func get_card_effective_cost_for_player(player_idx: int, card: CardInstance) -> int:
	if card == null or state == null:
		return 0
	var base_cost: int = card.get_effective_cost()
	if card.definition.id == "coop_midnight":
		return maxi(0, base_cost - state.team_exhaust_count)
	return base_cost


func can_player_play_card(player_idx: int, card_uid: int, target_ally_idx: int = -1) -> bool:
	if state == null or state.phase != CoopCombatState.Phase.PLAYER_TURN:
		return false
	if player_idx < 0 or player_idx >= state.players.size():
		return false
	var ps: CoopPlayerState = state.players[player_idx]
	if not ps.is_alive() or ps.turn_ended:
		return false
	var card: CardInstance = _find_hand_card(ps, card_uid)
	if card == null:
		return false
	# 指向队友的联机卡必须存在至少 1 名存活队友（若未指定目标且仅 1 名其他存活队友可自动补全）
	if card.definition.target == "ally":
		var resolved_ally: int = _resolve_ally_target(player_idx, target_ally_idx)
		if resolved_ally == -1:
			return false
	# 特殊检查午夜全队消耗减费
	if card.definition.id == "coop_midnight":
		return ps.ctrl.state.energy >= get_card_effective_cost_for_player(player_idx, card)
	return ps.ctrl.can_play_card(card_uid)


func play_card(player_idx: int, card_uid: int, target_enemy_idx: int = 0, target_ally_idx: int = -1) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not can_player_play_card(player_idx, card_uid, target_ally_idx):
		return events

	var ps: CoopPlayerState = state.players[player_idx]
	var card: CardInstance = _find_hand_card(ps, card_uid)
	if card == null:
		return events

	var def: CardDefinition = card.definition
	var is_coop_custom: bool = def.multiplayer_only or def.get_card_pool() == "coop"
	var prev_exhaust_n: int = ps.ctrl.state.exhaust_pile.size()
	var prev_enemy_hp: Array[int] = []
	for e in state.enemies:
		prev_enemy_hp.append(e.hp)
	var prev_block: int = ps.get_unit().block
	var prev_orbs_had_frost: bool = _player_has_frost_orb(ps)

	if is_coop_custom:
		events.append_array(_execute_coop_exclusive_card(player_idx, card, target_enemy_idx, target_ally_idx))
	else:
		# 100% 复用单人 CombatController 完整 ECA 引擎结算该卡牌对共享敌人的全部效果！
		var raw_evs: Array[Dictionary] = ps.ctrl.play_card(card_uid, target_enemy_idx)
		# 若进入单人待选牌且是 AI 或联机简化自动补选（真人玩家仍可调用 submit_hand_selection）
		for ev in raw_evs:
			var e2: Dictionary = ev.duplicate(true)
			e2["actor_player_idx"] = player_idx
			events.append(e2)

	# 1. 追踪全队消耗计数（供 Midnight 午夜全队消耗减费）
	var delta_exhaust: int = maxi(0, ps.ctrl.state.exhaust_pile.size() - prev_exhaust_n)
	if delta_exhaust > 0:
		state.team_exhaust_count += delta_exhaust

	# 2. 追踪本回合玩家攻击伤害 & 联动 Sneaky（暗影掩护）与 Concoct（涂毒调配）
	var dealt_to_enemies: int = 0
	for ei in range(mini(prev_enemy_hp.size(), state.enemies.size())):
		var diff: int = maxi(0, prev_enemy_hp[ei] - state.enemies[ei].hp)
		if diff > 0:
			dealt_to_enemies += diff

	if def.type == "attack":
		ps.turn_attack_damage_dealt += dealt_to_enemies
		state.team_turn_attack_damage += dealt_to_enemies
		# 联动 A：暗影掩护（coop_sneaky）——其他队友打攻击牌时，拥有者立获格挡！
		for oi in range(state.players.size()):
			if oi == player_idx:
				continue
			var ally_p: CoopPlayerState = state.players[oi]
			if ally_p.is_alive():
				var sneaky_lv: int = ally_p.get_unit().get_status("coop_sneaky")
				if sneaky_lv > 0:
					ally_p.get_unit().block += sneaky_lv
					events.append({"type": "coop_sneaky_block", "player_idx": oi, "amount": sneaky_lv})
		# 联动 B：涂毒调配（coop_concoct）——当前攻击者携带涂毒调配时，对受击敌人附加中毒！
		var conc_lv: int = ps.get_unit().get_status("coop_concoct")
		if conc_lv > 0:
			var hit_enemy: UnitState = _resolve_enemy_target(target_enemy_idx)
			if hit_enemy != null and hit_enemy.is_still_in_fight():
				ps.ctrl.apply_status_to_unit(hit_enemy, "poison", conc_lv, "coop_concoct", events)

	# 3. 联动 C：冬眠（coop_hibernate）——拥有者本牌触发冰霜球激发/加甲时，将增量格挡共享给所有其他存活队友
	if ps.get_unit().get_status("coop_hibernate") > 0 and prev_orbs_had_frost:
		var blk_gain: int = maxi(0, ps.get_unit().block - prev_block)
		if blk_gain > 0 and (def.id in ["evoke", "dualcast", "multicast", "fission", "glacier", "coolheaded", "chill"]):
			for oi in range(state.players.size()):
				if oi != player_idx and state.players[oi].is_alive():
					state.players[oi].get_unit().block += blk_gain
					events.append({"type": "coop_hibernate_block", "player_idx": oi, "amount": blk_gain})

	# 4. 联动 D：灵魂绑定（coop_soulbound）——每当玩家打出含 soul 衍生牌效果的牌时，同步向绑定队友抽牌堆加入 1 张灵魂
	if ps.get_unit().get_status("coop_soulbound") > 0 and ps.soulbound_ally_idx >= 0 and ps.soulbound_ally_idx < state.players.size():
		if def.id != "coop_soulbound" and (def.description_template.contains("灵魂") or def.id == "soul"):
			var bound_p: CoopPlayerState = state.players[ps.soulbound_ally_idx]
			if bound_p.is_alive():
				_add_named_card_to_player(bound_p, "soul", "draw", 1, false, events)

	# 5. 检查是否全体敌人已击杀 -> 胜利并 1 HP 复活所有阵亡队友！
	_check_battle_resolution(events)
	state.event_log.append_array(events)
	state_changed.emit(events)
	return events


func set_player_turn_ended(player_idx: int, ended: bool) -> Array[Dictionary]:
	## 1:1 《杀戮尖塔 2》同步结束回合闸门：
	## - 允许玩家在最后一名存活队友锁定前取消结束回合；
	## - 当所有存活玩家均确认结束回合时，立即统一结算玩家回合末 + 敌人全体回合 + 新回合！
	var events: Array[Dictionary] = []
	if state == null or state.phase != CoopCombatState.Phase.PLAYER_TURN:
		return events
	if player_idx < 0 or player_idx >= state.players.size():
		return events
	var ps: CoopPlayerState = state.players[player_idx]
	if not ps.is_alive():
		return events
	ps.turn_ended = ended
	events.append({"type": "coop_turn_ready_changed", "player_idx": player_idx, "turn_ended": ended})

	if _all_living_players_ended_turn():
		events.append_array(_resolve_enemy_turn_and_start_next())
	state.event_log.append_array(events)
	state_changed.emit(events)
	return events


func run_ai_teammate_turns() -> Array[Dictionary]:
	## 用于 Web 演练模式与自动化测试：让所有标记为 is_ai_bot 的存活队友智能打出手中可用牌并点击结束回合
	var events: Array[Dictionary] = []
	if state == null or state.phase != CoopCombatState.Phase.PLAYER_TURN:
		return events
	for i in range(state.players.size()):
		var ps: CoopPlayerState = state.players[i]
		if not ps.is_ai_bot or not ps.is_alive() or ps.turn_ended:
			continue
		var guard: int = 0
		while guard < 12 and state.phase == CoopCombatState.Phase.PLAYER_TURN and ps.is_alive():
			guard += 1
			var played_one: bool = false
			var hand_copy: Array[CardInstance] = ps.ctrl.state.hand.duplicate()
			for hc in hand_copy:
				var ally_t: int = _pick_best_ally_for_bot(i)
				var enemy_t: int = _pick_first_living_enemy_idx()
				if can_player_play_card(i, hc.uid, ally_t):
					events.append_array(play_card(i, hc.uid, enemy_t, ally_t))
					played_one = true
					break
			if not played_one:
				break
		if state.phase == CoopCombatState.Phase.PLAYER_TURN and ps.is_alive() and not ps.turn_ended:
			events.append_array(set_player_turn_ended(i, true))
	return events


func _execute_coop_exclusive_card(player_idx: int, card: CardInstance, target_enemy_idx: int, target_ally_idx: int) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	var ps: CoopPlayerState = state.players[player_idx]
	var def: CardDefinition = card.definition
	var cost: int = get_card_effective_cost_for_player(player_idx, card)
	ps.ctrl.state.energy = maxi(0, ps.ctrl.state.energy - cost)
	ps.ctrl.state.hand.erase(card)

	var resolved_ally: int = _resolve_ally_target(player_idx, target_ally_idx)
	var effs: Array[Dictionary] = def.get_effects(card.upgraded)
	for eff in effs:
		var et: String = str(eff.get("type", ""))
		var scope: String = str(eff.get("scope", "ally"))
		var amount: int = int(eff.get("amount", 0))
		match et:
			"damage":
				var target_e: UnitState = _resolve_enemy_target(target_enemy_idx)
				if target_e != null and target_e.is_still_in_fight():
					var dmg: int = DamageCalculator.calculate_attack_damage(amount, ps.get_unit(), target_e)
					ps.ctrl.apply_attack_damage(ps.get_unit(), target_e, dmg, events)
			"apply_status":
				var target_e: UnitState = _resolve_enemy_target(target_enemy_idx)
				if target_e != null and target_e.is_still_in_fight():
					var final_amt: int = amount
					if bool(eff.get("scale_team_turn_damage", false)):
						var other_dmg: int = maxi(0, state.team_turn_attack_damage - ps.turn_attack_damage_dealt)
						final_amt = maxi(amount, other_dmg + (6 if card.upgraded else 0))
					ps.ctrl.apply_status_to_unit(target_e, str(eff.get("status", "")), final_amt, def.id, events)
					if str(eff.get("status", "")) == "doom":
						ps.ctrl.check_doom_executions(events)
			"channel_orb":
				var orb_t: String = str(eff.get("orb_type", "frost"))
				var cnt: int = int(eff.get("count", 1))
				for _k in range(cnt):
					ps.ctrl.channel_orb(orb_t, events)
			"coop_apply_status_ally":
				var st_id: String = str(eff.get("status", ""))
				if st_id == "coop_soulbound" and resolved_ally >= 0:
					ps.soulbound_ally_idx = resolved_ally
				for ti in _collect_scope_players(player_idx, scope, resolved_ally):
					var tp: CoopPlayerState = state.players[ti]
					if tp.is_alive():
						tp.get_unit().add_status(st_id, amount)
						events.append({"type": "coop_status_ally", "player_idx": ti, "status": st_id, "amount": amount})
			"coop_block_ally":
				for ti in _collect_scope_players(player_idx, scope, resolved_ally):
					var tp: CoopPlayerState = state.players[ti]
					if tp.is_alive():
						var blk: int = DamageCalculator.calculate_block_gain(amount, tp.get_unit())
						tp.get_unit().block += blk
						events.append({"type": "coop_block_ally", "player_idx": ti, "amount": blk})
			"coop_energy_ally":
				for ti in _collect_scope_players(player_idx, scope, resolved_ally):
					var tp: CoopPlayerState = state.players[ti]
					if tp.is_alive():
						tp.ctrl.state.energy += amount
						events.append({"type": "coop_energy_ally", "player_idx": ti, "amount": amount})
			"coop_draw_ally":
				for ti in _collect_scope_players(player_idx, scope, resolved_ally):
					var tp: CoopPlayerState = state.players[ti]
					if tp.is_alive():
						tp.ctrl.draw_cards(amount, events)
			"coop_add_card_allies":
				var cid: String = str(eff.get("card_id", "shiv"))
				var pile: String = str(eff.get("pile", "hand"))
				var cnt: int = int(eff.get("count", 1))
				var upg_copy: bool = bool(eff.get("upgraded", false))
				for ti in _collect_scope_players(player_idx, scope, resolved_ally):
					var tp: CoopPlayerState = state.players[ti]
					if tp.is_alive():
						_add_named_card_to_player(tp, cid, pile, cnt, upg_copy, events)
			"coop_summon_allies":
				for ti in _collect_scope_players(player_idx, scope, resolved_ally):
					var tp: CoopPlayerState = state.players[ti]
					if tp.is_alive():
						tp.ctrl.summon_osty(amount, events)
						events.append({"type": "coop_summon_ally", "player_idx": ti, "amount": amount})
			"coop_channel_orb_ally":
				var orb_t: String = str(eff.get("orb_type", "plasma"))
				var cnt: int = int(eff.get("count", 1))
				for ti in _collect_scope_players(player_idx, scope, resolved_ally):
					var tp: CoopPlayerState = state.players[ti]
					if tp.is_alive():
						for _k in range(cnt):
							tp.ctrl.channel_orb(orb_t, events)
			"coop_heal_ally":
				for ti in _collect_scope_players(player_idx, scope, resolved_ally):
					var tp: CoopPlayerState = state.players[ti]
					if tp.is_alive():
						var u: UnitState = tp.get_unit()
						var before: int = u.hp
						u.hp = mini(u.max_hp, u.hp + amount)
						events.append({"type": "coop_heal_ally", "player_idx": ti, "amount": u.hp - before})

	# 牌去向：能力牌进生效区、消耗牌进消耗堆、其余进弃牌堆
	if def.type == "power":
		pass
	elif def.is_exhaust_self(card.upgraded):
		ps.ctrl.state.exhaust_pile.append(card)
	else:
		ps.ctrl.state.discard_pile.append(card)

	events.append({
		"type": "coop_card_played",
		"player_idx": player_idx,
		"card_id": def.id,
		"card_name": def.name,
		"target_enemy_idx": target_enemy_idx,
		"target_ally_idx": resolved_ally
	})
	return events


func _resolve_enemy_turn_and_start_next() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	state.phase = CoopCombatState.Phase.ENEMY_TURN
	var p_count: int = maxi(1, state.players.size())

	# 1. 各存活玩家回合末被动结算（充能球含冬眠全队冰霜、金属化含希望灯塔、临时力敏衰减、手牌弃置/虚无/保留）
	for i in range(state.players.size()):
		var ps: CoopPlayerState = state.players[i]
		if not ps.is_alive():
			continue
		var u: UnitState = ps.get_unit()
		# 触发充能球回合末被动；若持有冬眠(coop_hibernate)，每个冰霜球同时给所有队友加格挡！
		var focus_v: int = u.get_status("focus")
		var frost_shared_blk: int = 0
		for orb in ps.ctrl.state.orbs:
			var ot: String = str((orb as Dictionary).get("type", ""))
			if ot == "lightning":
				var t_e: UnitState = _pick_random_living_enemy()
				if t_e != null:
					var ld: int = maxi(0, 3 + focus_v)
					ps.ctrl.apply_attack_damage(u, t_e, ld, events)
			elif ot == "frost":
				var fb: int = maxi(0, 2 + focus_v)
				u.block += fb
				if u.get_status("coop_hibernate") > 0:
					frost_shared_blk += fb
			elif ot == "dark":
				(orb as Dictionary)["value"] = int((orb as Dictionary).get("value", 6)) + maxi(0, 6 + focus_v)
			elif ot == "plasma":
				ps.ctrl.state.energy += 1
		if frost_shared_blk > 0:
			for oi in range(state.players.size()):
				if oi != i and state.players[oi].is_alive():
					state.players[oi].get_unit().block += frost_shared_blk
					events.append({"type": "coop_hibernate_block", "player_idx": oi, "amount": frost_shared_blk})

		# 金属化 / 希望灯塔回合末格挡
		var met: int = u.get_status("metallicize")
		if met > 0:
			u.block += met

		# 临时力敏与涂毒调配回合末衰减
		var temp_str: int = u.get_status("temp_strength_loss")
		if temp_str > 0:
			u.add_status("strength", -temp_str)
			u.set_status("temp_strength_loss", 0)
		var temp_dex: int = u.get_status("temp_dexterity_loss")
		if temp_dex > 0:
			u.add_status("dexterity", -temp_dex)
			u.set_status("temp_dexterity_loss", 0)
		u.set_status("coop_concoct", 0)

		# 弃置非保留手牌（虚无牌消耗）
		var kept: Array[CardInstance] = []
		for hc in ps.ctrl.state.hand:
			if hc.definition.is_ethereal(hc.upgraded):
				ps.ctrl.state.exhaust_pile.append(hc)
				state.team_exhaust_count += 1
			elif hc.definition.is_retain(hc.upgraded) or hc.retain_this_turn:
				hc.retain_this_turn = false
				kept.append(hc)
			else:
				ps.ctrl.state.discard_pile.append(hc)
		ps.ctrl.state.hand = kept

	_check_battle_resolution(events)
	if state.is_combat_over():
		return events

	# 2. 敌人统一回合：中毒扣血 -> 灾厄斩杀 -> 按意图行动（攻击同时命中所有存活玩家！）
	var first_ctrl: CombatController = state.players[0].ctrl
	for e_unit in state.enemies:
		if not e_unit.is_still_in_fight():
			continue
		# 回合开始清空敌人上回合非壁垒格挡
		if e_unit.get_status("barricade") <= 0:
			e_unit.block = 0
		# 中毒结算
		var poi: int = e_unit.get_status("poison")
		if poi > 0:
			e_unit.hp = maxi(0, e_unit.hp - poi)
			e_unit.set_status("poison", maxi(0, poi - 1))
			events.append({"type": "enemy_poison_tick", "enemy_id": e_unit.id, "damage": poi})
			if e_unit.hp <= 0:
				continue
		# 灾厄斩杀检查
		var dm: int = e_unit.get_status("doom")
		if dm > 0 and dm >= e_unit.hp:
			e_unit.hp = 0
			events.append({"type": "doom_execute", "enemy_id": e_unit.id})
			continue

		# 执行敌人当前意图动作
		var actions: Variant = e_unit.current_intent.get("actions", [])
		if actions is Array:
			for raw_act in actions:
				if not (raw_act is Dictionary):
					continue
				var act: Dictionary = raw_act
				var atype: String = str(act.get("type", ""))
				match atype:
					"attack":
						var base_dmg: int = int(act.get("amount", 0))
						var hits: int = maxi(1, int(act.get("hits", 1)))
						# 《杀戮尖塔 2》联机官方规则：敌人攻击同时命中全部存活玩家！
						for pi in range(state.players.size()):
							var ps_t: CoopPlayerState = state.players[pi]
							if not ps_t.is_alive():
								continue
							for _h in range(hits):
								if not ps_t.is_alive():
									break
								_apply_enemy_hit_to_coop_player(e_unit, pi, base_dmg, events)
					"block":
						var blk_base: int = int(act.get("amount", 0))
						var blk_scaled: int = calc_scaled_enemy_block(blk_base, p_count, state.act_index, state.is_boss_encounter)
						e_unit.block += blk_scaled
						events.append({"type": "enemy_block", "enemy_id": e_unit.id, "amount": blk_scaled})
					"apply_status":
						var st_k: String = str(act.get("status", ""))
						var st_amt: int = int(act.get("amount", 1))
						var tgt_str: String = str(act.get("target", "player"))
						if tgt_str == "self":
							if st_k in SCALED_DEFENSE_STATUSES:
								st_amt = calc_scaled_defense_status(st_amt, p_count)
							e_unit.add_status(st_k, st_amt)
						else:
							for pi in range(state.players.size()):
								if state.players[pi].is_alive():
									state.players[pi].ctrl.apply_status_to_unit(state.players[pi].get_unit(), st_k, st_amt, e_unit.id, events)
					"heal_self":
						var heal_a: int = int(act.get("amount", 0))
						e_unit.hp = mini(e_unit.max_hp, e_unit.hp + heal_a)
					"add_status_card":
						var scid: String = str(act.get("card_id", "wound"))
						var scnt: int = maxi(1, int(act.get("count", 1)))
						var spile: String = str(act.get("pile", "discard"))
						for pi in range(state.players.size()):
							if state.players[pi].is_alive():
								_add_named_card_to_player(state.players[pi], scid, spile, scnt, false, events)

		# 敌人回合末状态衰减 + 抽取下回合意图
		for dk in ["vulnerable", "weak", "frail"]:
			var dv: int = e_unit.get_status(dk)
			if dv > 0:
				e_unit.set_status(dk, dv - 1)
		e_unit.enemy_action_index += 1
		var edef: EnemyDefinition = first_ctrl._enemy_defs.get(e_unit.id, null) as EnemyDefinition
		if edef != null:
			e_unit.current_intent = EnemyAIBrain.roll_next_intent(edef, e_unit.enemy_action_index, state.rng, e_unit)

	# 3. 检查胜负（全员阵亡 -> DEFEAT；全敌阵亡 -> VICTORY + 1 HP 复活）
	_check_battle_resolution(events)
	if state.is_combat_over():
		return events

	# 4. 开启全队下一同步回合
	state.turn_number += 1
	state.phase = CoopCombatState.Phase.PLAYER_TURN
	state.team_turn_attack_damage = 0
	for i in range(state.players.size()):
		var ps: CoopPlayerState = state.players[i]
		ps.turn_attack_damage_dealt = 0
		if not ps.is_alive():
			ps.turn_ended = true
			continue
		ps.turn_ended = false
		var u: UnitState = ps.get_unit()
		if u.get_status("barricade") <= 0 and u.get_status("blur") <= 0:
			u.block = 0
		for dk in ["vulnerable", "weak", "frail", "intangible", "blur"]:
			var dv: int = u.get_status(dk)
			if dv > 0:
				u.set_status(dk, dv - 1)
		ps.ctrl.state.turn_number = state.turn_number
		ps.ctrl.state.energy = ps.ctrl.state.max_energy
		var relic_osty_sum: int = ps.ctrl.state.get_relic_effect_int("start_turn_summon_osty")
		if relic_osty_sum > 0:
			ps.ctrl.summon_osty(relic_osty_sum, events)
		var extra_draw: int = u.get_status("draw_card_next_turn")
		if extra_draw > 0:
			u.set_status("draw_card_next_turn", 0)
		ps.ctrl.draw_cards(5 + extra_draw, events)

	events.append({"type": "coop_turn_started", "turn_number": state.turn_number})
	return events


func _apply_enemy_hit_to_coop_player(attacker: UnitState, player_idx: int, base_dmg: int, events: Array[Dictionary]) -> void:
	var ps: CoopPlayerState = state.players[player_idx]
	var defender: UnitState = ps.get_unit()
	if defender == null or not ps.is_alive():
		return

	var dmg: int = DamageCalculator.calculate_attack_damage(base_dmg, attacker, defender)

	# 1:1 《杀戮尖塔 2》联机核心卡 Tank（坦克）承伤调节：
	# 拥有 Tank 的玩家自身承伤 +50%；场上只要有其他存活队友开启了 Tank，自己承伤 -50%！
	if defender.get_status("coop_tank") > 0:
		dmg = int(floor(float(dmg) * 1.5))
	elif _any_other_living_ally_has_tank(player_idx):
		dmg = int(floor(float(dmg) * 0.5))

	if defender.get_status("intangible") > 0 and dmg > 1:
		dmg = 1

	# 1. 奥斯提骷髅手优先替主人承伤
	if ps.ctrl.state.osty_summoned and ps.ctrl.state.osty_hp > 0 and dmg > 0:
		var absorbed: int = mini(ps.ctrl.state.osty_hp, dmg)
		ps.ctrl.state.osty_hp -= absorbed
		dmg -= absorbed
		events.append({"type": "osty_absorbed", "player_idx": player_idx, "amount": absorbed, "osty_hp": ps.ctrl.state.osty_hp})

	# 2. 玩家格挡抵挡
	var blk_abs: int = mini(defender.block, dmg)
	defender.block -= blk_abs
	var hp_loss: int = maxi(0, dmg - blk_abs)
	defender.hp = maxi(0, defender.hp - hp_loss)
	events.append({
		"type": "coop_enemy_hit_player",
		"enemy_id": attacker.id,
		"player_idx": player_idx,
		"blocked": blk_abs,
		"hp_loss": hp_loss,
		"hp_after": defender.hp
	})

	# 3. HP 归 0 进入阵亡倒地态（不立即团灭，只要有队友打赢战后自动 1 HP 复活！）
	if defender.hp <= 0:
		ps.is_downed = true
		ps.turn_ended = true
		defender.block = 0
		ps.ctrl.state.hand.clear()
		events.append({"type": "coop_player_downed", "player_idx": player_idx, "player_name": ps.player_name})


func _check_battle_resolution(events: Array[Dictionary]) -> void:
	if state == null or state.is_combat_over():
		return
	var enemies_alive: int = state.get_living_enemies().size()
	if enemies_alive == 0:
		state.phase = CoopCombatState.Phase.VICTORY
		state.revived_player_indices.clear()
		# 1:1 《杀戮尖塔 2》复活铁律：只要至少 1 位队友活下来打赢，所有倒地队友战后自动以 1 HP 复活！
		for i in range(state.players.size()):
			var ps: CoopPlayerState = state.players[i]
			if ps.is_downed or ps.get_unit().hp <= 0:
				ps.is_downed = false
				ps.revived_after_battle = true
				ps.get_unit().hp = 1
				state.revived_player_indices.append(i)
				events.append({"type": "coop_player_revived_1hp", "player_idx": i, "player_name": ps.player_name})
		events.append({"type": "coop_combat_victory", "revived": state.revived_player_indices.duplicate()})
		return

	if state.get_living_player_count() == 0:
		state.phase = CoopCombatState.Phase.DEFEAT
		events.append({"type": "coop_combat_defeat"})


func _all_living_players_ended_turn() -> bool:
	var has_living: bool = false
	for ps in state.players:
		if ps.is_alive():
			has_living = true
			if not ps.turn_ended:
				return false
	return has_living


func _any_other_living_ally_has_tank(player_idx: int) -> bool:
	for i in range(state.players.size()):
		if i != player_idx and state.players[i].is_alive() and state.players[i].get_unit().get_status("coop_tank") > 0:
			return true
	return false


func _player_has_frost_orb(ps: CoopPlayerState) -> bool:
	for o in ps.ctrl.state.orbs:
		if str((o as Dictionary).get("type", "")) == "frost":
			return true
	return false


func _find_hand_card(ps: CoopPlayerState, card_uid: int) -> CardInstance:
	if ps == null or ps.ctrl == null or ps.ctrl.state == null:
		return null
	for hc in ps.ctrl.state.hand:
		if hc.uid == card_uid:
			return hc
	return null


func _resolve_enemy_target(idx: int) -> UnitState:
	if idx >= 0 and idx < state.enemies.size() and state.enemies[idx].is_still_in_fight():
		return state.enemies[idx]
	for e in state.enemies:
		if e.is_still_in_fight():
			return e
	return null


func _pick_first_living_enemy_idx() -> int:
	for i in range(state.enemies.size()):
		if state.enemies[i].is_still_in_fight():
			return i
	return 0


func _pick_random_living_enemy() -> UnitState:
	var liv: Array[UnitState] = state.get_living_enemies()
	if liv.is_empty():
		return null
	return liv[state.rng.randi_range(0, liv.size() - 1)]


func _resolve_ally_target(actor_idx: int, req_ally_idx: int) -> int:
	if req_ally_idx >= 0 and req_ally_idx < state.players.size() and req_ally_idx != actor_idx and state.players[req_ally_idx].is_alive():
		return req_ally_idx
	for i in range(state.players.size()):
		if i != actor_idx and state.players[i].is_alive():
			return i
	return -1


func _pick_best_ally_for_bot(bot_idx: int) -> int:
	var best_idx: int = -1
	var min_hp: int = 99999
	for i in range(state.players.size()):
		if i != bot_idx and state.players[i].is_alive():
			var hp_v: int = state.players[i].get_unit().hp
			if hp_v < min_hp:
				min_hp = hp_v
				best_idx = i
	return best_idx


func _collect_scope_players(actor_idx: int, scope: String, resolved_ally: int) -> Array[int]:
	var out: Array[int] = []
	match scope:
		"self":
			out.append(actor_idx)
		"ally":
			if resolved_ally >= 0:
				out.append(resolved_ally)
		"other_allies":
			for i in range(state.players.size()):
				if i != actor_idx and state.players[i].is_alive():
					out.append(i)
		"all_players", _:
			for i in range(state.players.size()):
				if state.players[i].is_alive():
					out.append(i)
	return out


func _add_named_card_to_player(ps: CoopPlayerState, card_id: String, pile: String, count: int, upgraded: bool, events: Array[Dictionary]) -> void:
	var cdef: CardDefinition = card_db.get_card(card_id) if card_db != null else null
	if cdef == null:
		return
	for _k in range(count):
		ps.ctrl._next_card_uid += 1
		var inst := CardInstance.new(ps.ctrl._next_card_uid, cdef, upgraded)
		match pile:
			"hand":
				if ps.ctrl.state.hand.size() < 10:
					ps.ctrl.state.hand.append(inst)
				else:
					ps.ctrl.state.discard_pile.append(inst)
			"draw":
				ps.ctrl.state.draw_pile.append(inst)
				ps.ctrl.rng.shuffle_array(ps.ctrl.state.draw_pile)
			_:
				ps.ctrl.state.discard_pile.append(inst)
		ps.ctrl.on_card_generated_in_combat(cdef, events)
	events.append({"type": "coop_cards_added", "player_idx": ps.player_index, "card_id": card_id, "pile": pile, "count": count})
