class_name DamageCalculator
extends RefCounted

## 统一伤害与护甲计算器（战斗结算与 UI 实时预览 100% 同源）：
## 支持力量、活力、致死性、奥斯提钙化、君王之剑铸造加成、虚弱（×0.75）、易伤（×1.5 + 残酷追加 + 摧残翻倍）、
## 巨像、缓慢、无实体及多段意图预览。


static func calculate_attack_damage(base_damage: int, attacker: UnitState, defender: UnitState, card_inst: CardInstance = null, state: CombatState = null) -> int:
	var eff_base: int = base_damage
	# 符文铁匠【强化（Enhance）】：每层强化使卡牌基础伤害提升 +50%
	if attacker != null and attacker.is_player and card_inst != null and card_inst.enhance_stacks > 0:
		eff_base = int(round(float(eff_base) * (1.0 + 0.5 * float(card_inst.enhance_stacks))))
	# 敌人难度攻击倍率（与意图显示 & 战斗结算 100% 同源）
	if attacker != null and not attacker.is_player and eff_base > 0 and not is_equal_approx(attacker.attack_scale, 1.0):
		eff_base = maxi(1, int(round(float(eff_base) * attacker.attack_scale)))

	var is_osty: bool = (card_inst != null and card_inst.definition.is_osty_attack)
	var strength: int = attacker.get_status("strength") if (attacker != null and not is_osty) else 0
	var osty_bonus: int = attacker.get_status("calcify") if (attacker != null and attacker.is_player and is_osty) else 0
	var vigor_mult: int = card_inst.definition.get_vigor_multiplier(card_inst.is_effectively_upgraded(state)) if (card_inst != null and card_inst.definition != null) else 1
	var vigor_bonus: int = (attacker.get_status("vigor") * vigor_mult) if (attacker != null and attacker.is_player and not is_osty) else 0
	var aim_bonus: int = 0
	if attacker != null and attacker.is_player and card_inst != null and _card_uses_arrow_aim(card_inst, state):
		aim_bonus = attacker.get_status("aim")
	var shiv_bonus: int = 0
	if attacker != null and attacker.is_player and card_inst != null and card_inst.definition.name.contains("小刀"):
		shiv_bonus += attacker.get_status("accuracy")
		if attacker.get_status("phantom_blades") > 0 and (state == null or state.shivs_played_this_turn == 0):
			shiv_bonus += attacker.get_status("phantom_blades")
	var claw_bonus: int = 0
	if attacker != null and attacker.is_player and card_inst != null and card_inst.definition.id == "claw" and state != null:
		claw_bonus = state.claw_bonus_combat
	var blade_bonus: int = 0
	if attacker != null and attacker.is_player and card_inst != null and card_inst.definition.id == "sovereign_blade" and state != null:
		blade_bonus = state.sovereign_blade_bonus
	var relic_flat_bonus: int = 0
	if attacker != null and attacker.is_player and card_inst != null and state != null:
		if card_inst.definition.name.contains("打击"):
			relic_flat_bonus += state.get_relic_effect_int("strike_bonus_damage")
		if card_inst.is_effectively_upgraded(state) and card_inst.definition.type == "attack":
			relic_flat_bonus += state.get_relic_effect_int("upgraded_attack_bonus_damage")
		if card_inst.get_effective_cost(state) == 0 and not card_inst.definition.is_x_cost and card_inst.definition.type == "attack":
			relic_flat_bonus += state.get_relic_effect_int("zero_cost_bonus_damage")

	var raw_damage: float = float(eff_base + strength + osty_bonus + vigor_bonus + aim_bonus + shiv_bonus + claw_bonus + blade_bonus + relic_flat_bonus)
	if attacker != null and not attacker.is_player:
		var stasis_red: int = attacker.get_status("stasis") * 3
		var frost_red: int = int(ceil(float(attacker.get_status("frost_mark")) * 0.5))
		var tremor_red: int = attacker.get_status("tremor") * 2
		raw_damage -= float(stasis_red + frost_red + tremor_red)
	if raw_damage < 0.0:
		raw_damage = 0.0

	# 攻击者虚弱：造成伤害降低 25%（若敌人处于摧残状态则降低 50%；玩家持有纸鹤再额外降低敌伤）
	if attacker != null and attacker.get_status("weak") > 0:
		var weak_mult: float = 0.50 if (not attacker.is_player and attacker.get_status("debilitate") > 0) else 0.75
		if not attacker.is_player and state != null:
			weak_mult = maxf(0.25, weak_mult - state.get_relic_effect_float("weak_extra_pct"))
		raw_damage *= weak_mult

	# 致死性（lethality）：每回合第一张攻击牌造成 +50%/+75% 额外伤害
	if attacker != null and attacker.is_player and attacker.get_status("lethality") > 0:
		if state == null or state.attacks_played_this_turn == 0:
			raw_damage *= (1.0 + float(attacker.get_status("lethality")) / 100.0)

	# 征服者（conqueror_double）：本回合君王之剑双倍伤害
	if attacker != null and attacker.is_player and card_inst != null and card_inst.definition.id == "sovereign_blade":
		if attacker.get_status("conqueror_double") > 0:
			raw_damage *= 2.0

	# 吊杀（hang）：目标身上每被吊杀过一次，吊杀伤害翻倍
	if attacker != null and attacker.is_player and defender != null and card_inst != null and card_inst.definition.id == "hang" and state != null:
		var h_cnt: int = int(state.hang_multipliers.get(defender.id, 0))
		if h_cnt > 0:
			raw_damage *= pow(2.0, float(mini(h_cnt, 8)))

	# 攻击者暗影步（double_damage）或钢笔尖第 10 张攻击双倍
	if attacker != null and attacker.get_status("double_damage") > 0:
		raw_damage *= 2.0
	if attacker != null and attacker.is_player and card_inst != null and card_inst.definition.type == "attack" and state != null and state.pen_nib_double_ready:
		raw_damage *= 2.0

	# 防御者巨像：易伤状态的敌人对玩家造成的伤害降低 50%
	if attacker != null and defender != null and defender.is_player:
		if defender.get_status("colossus") > 0 and attacker.get_status("vulnerable") > 0:
			raw_damage *= 0.50

	# 防御者缓慢（旧日雕像特性）：本回合玩家每打出 1 张牌，受到攻击伤害 +10%
	if defender != null and defender.get_status("slow") > 0 and defender.slow_plays_this_turn > 0:
		raw_damage *= (1.0 + 0.10 * float(defender.slow_plays_this_turn))

	# 防御者易伤：受到攻击伤害提高 50%（摧残翻倍为 +100%；玩家持有残酷/纸蛙额外增伤）
	if defender != null and defender.get_status("vulnerable") > 0:
		var vuln_bonus: float = 1.0 if (not defender.is_player and defender.get_status("debilitate") > 0) else 0.5
		if attacker != null and attacker.is_player:
			vuln_bonus += 0.25 * float(attacker.get_status("cruelty"))
			if state != null:
				vuln_bonus += state.get_relic_effect_float("vulnerable_extra_pct")
		raw_damage *= (1.0 + vuln_bonus)

	# 跟踪（tracking）：处于虚弱状态的敌人受到的攻击伤害 +50%
	if attacker != null and attacker.is_player and attacker.get_status("tracking") > 0 and defender != null and defender.get_status("weak") > 0:
		raw_damage *= 1.5

	# 防御者肉盾状态 & 地壳行者【地壳（crust）】减伤（最多减免 50%）
	if defender != null and defender.is_player and defender.get_status("tank_vuln") > 0:
		raw_damage *= 1.5
	if attacker != null and not attacker.is_player and defender != null and defender.is_player and defender.get_status("crust") > 0 and raw_damage > 0.0:
		var crust_v: float = float(defender.get_status("crust"))
		raw_damage = maxf(ceil(raw_damage * 0.5), raw_damage - crust_v)

	var final_dmg: int = maxi(0, int(floor(raw_damage)))
	# 防御者无实体（天罚三头蜥蜴 / 幽魂形态特性）：所有大于 1 的伤害降为 1
	if defender != null and defender.get_status("intangible") > 0 and final_dmg > 1:
		final_dmg = 1
	return final_dmg


static func calculate_block_gain(base_block: int, unit: UnitState) -> int:
	if base_block <= 0:
		return 0
	var dex: int = unit.get_status("dexterity") if unit != null else 0
	var val: int = maxi(0, base_block + dex)
	# 脆弱（Frail）：从卡牌获得的格挡降低 25%
	if unit != null and unit.get_status("frail") > 0:
		val = int(floor(float(val) * 0.75))
	if unit != null and unit.get_status("double_block_turn") > 0:
		val *= 2
	return val


static func format_card_description(
		def: CardDefinition,
		attacker: UnitState,
		defender: UnitState,
		state: CombatState = null,
		card_inst: CardInstance = null,
		force_upgraded: bool = false,
		use_bbcode: bool = true,
		include_non_target_actual: bool = false
	) -> String:
	var is_upg: bool = force_upgraded or (card_inst != null and card_inst.is_effectively_upgraded(state))
	var raw_template: String = def.get_description_template(is_upg)
	var text: String = raw_template
	var ctx: Dictionary = {
		"card": card_inst,
		"target_enemy": defender,
		"no_fallback_target": (defender == null)
	}
	if text.contains("{damage}"):
		var spec: Variant = def.get_first_damage_spec(is_upg)
		var base_static: int = def.get_base_damage(is_upg)
		var eff_tgt: String = card_inst.get_effective_target(state) if card_inst != null else def.target
		var dmg_str: String = ""
		if include_non_target_actual and defender == null and state != null and eff_tgt != "enemy":
			var target_vals: Array[int] = []
			for e in state.enemies:
				if e != null and e.is_targetable():
					var e_ctx: Dictionary = {
						"card": card_inst,
						"target_enemy": e,
						"no_fallback_target": false
					}
					var b_d: int = ValueResolver.resolve_int(spec, state, e_ctx)
					if card_inst != null and not (spec is Dictionary and str((spec as Dictionary).get("source", "")) == "card_bonus_damage"):
						b_d += card_inst.bonus_damage
					target_vals.append(calculate_attack_damage(b_d, attacker, e, card_inst, state))
			if not target_vals.is_empty():
				var all_same: bool = true
				for tv in target_vals:
					if tv != target_vals[0]:
						all_same = false
						break
				if all_same:
					dmg_str = _format_dynamic_number(target_vals[0], base_static, attacker != null and use_bbcode)
				else:
					var segs: Array[String] = []
					for tv in target_vals:
						segs.append(_format_dynamic_number(tv, base_static, attacker != null and use_bbcode))
					dmg_str = "/".join(segs)
		if dmg_str.is_empty():
			var base_dmg: int = ValueResolver.resolve_int(spec, state, ctx) if state != null else base_static
			if card_inst != null:
				if not (spec is Dictionary and str((spec as Dictionary).get("source", "")) == "card_bonus_damage"):
					base_dmg += card_inst.bonus_damage
			var final_dmg: int = calculate_attack_damage(base_dmg, attacker, defender, card_inst, state)
			dmg_str = _format_dynamic_number(final_dmg, base_static, attacker != null and use_bbcode)
		text = text.replace("{damage}", dmg_str)
	if text.contains("{block}"):
		var bspec: Variant = def.get_first_block_spec(is_upg)
		var base_static_blk: int = def.get_base_block(is_upg)
		var base_blk: int = ValueResolver.resolve_int(bspec, state, ctx) if state != null else base_static_blk
		if card_inst != null and not (bspec is Dictionary and str((bspec as Dictionary).get("source", "")) == "card_bonus_block"):
			base_blk += card_inst.bonus_block
		if card_inst != null and card_inst.enhance_stacks > 0:
			base_blk = int(round(float(base_blk) * (1.0 + 0.5 * float(card_inst.enhance_stacks))))
		var final_blk: int = calculate_block_gain(base_blk, attacker)
		if state != null and state.player != null and state.player.get_status("unmovable") > 0 and not state.first_card_block_used_this_turn:
			final_blk *= 2
		var blk_str: String = _format_dynamic_number(final_blk, base_static_blk, attacker != null and use_bbcode)
		text = text.replace("{block}", blk_str)
	if state != null and not def.unplayable:
		var hint_line: String = _format_dynamic_runtime_hint(def, attacker, defender, state, card_inst, is_upg, use_bbcode, raw_template, include_non_target_actual)
		if not hint_line.is_empty():
			text += "\n" + hint_line
	if state != null and state.player != null and state.player.get_status("hex") > 0 and not text.contains("虚无"):
		text += "\n[恶咒：虚无]"
	return text


static func _format_dynamic_runtime_hint(
		def: CardDefinition,
		attacker: UnitState,
		defender: UnitState,
		state: CombatState,
		card_inst: CardInstance,
		is_upg: bool,
		use_bbcode: bool,
		raw_template: String,
		include_non_target_actual: bool = false
	) -> String:
	## 通用战斗卡面实时动态次数/张数/条件提示引擎（零单卡硬编码，100% 复用 ECA 结构与结算规则）：
	## 仅在战斗内（state != null）生效，自动推导并展示当前状态下卡牌实际可触发的次数、消耗/弃牌张数或条件就绪状态。
	if def == null or state == null:
		return ""
	var effs: Array[Dictionary] = card_inst.get_active_effects(state) if card_inst != null else def.get_effects(is_upg)
	var targetable_enemies: Array[UnitState] = []
	for e in state.enemies:
		if e != null and e.is_targetable():
			targetable_enemies.append(e)
	var single_enemy: UnitState = defender
	if single_enemy == null and targetable_enemies.size() == 1:
		single_enemy = targetable_enemies[0]

	var in_hand: bool = (card_inst != null and state.hand.has(card_inst))
	var eff_cost: int = card_inst.get_effective_cost(state) if card_inst != null else def.get_cost(is_upg)
	var is_free_play: bool = (state.free_plays_left_this_turn > 0 and not def.is_x_cost and not def.is_x_star_cost)
	if card_inst != null and card_inst.free_this_turn:
		is_free_play = true
	if def.type == "attack" and state.player != null and state.player.get_status("next_attack_free") > 0 and not def.is_x_cost:
		is_free_play = true
	var actual_energy_cost: int = 0 if (is_free_play or def.is_x_cost) else maxi(0, eff_cost)

	var hints: Array[Dictionary] = [] # 每项: {"text": String, "active": bool}
	if card_inst != null:
		var ch_max: int = card_inst.get_charge_max(state)
		if ch_max > 0:
			var ch_cur: int = card_inst.charge_current
			hints.append({"text": "充能 %d/%d" % [ch_cur, ch_max], "active": ch_cur >= ch_max})
		if card_inst.enhance_stacks > 0:
			hints.append({"text": "强化 +%d%%" % (card_inst.enhance_stacks * 50), "active": true})
		if card_inst.is_blood_stained(state) and actual_energy_cost > state.energy:
			hints.append({"text": "血染：付 %d 最大生命" % (actual_energy_cost - state.energy), "active": true})

	# 0. 出牌前置条件（如华丽收场：抽牌堆为空才可打出）
	for pcond in def.play_conditions:
		if pcond is Dictionary and str((pcond as Dictionary).get("type", "")) == "draw_pile_empty":
			var rem: int = state.draw_pile.size()
			if rem == 0:
				hints.append({"text": "抽牌堆 0 张，可打出", "active": true})
			else:
				hints.append({"text": "抽牌堆剩 %d 张" % rem, "active": false})

	# 模拟顺序执行上下文（与 ActionExecutor 结算顺序严格同源）
	var sim_ctx: Dictionary = {
		"card": card_inst,
		"target_enemy": single_enemy,
		"no_fallback_target": (single_enemy == null),
		"x_paid": state.energy,
		"x_star_paid": state.stars
	}
	var sim_exhausted_cnt: int = -1
	var sim_exhausted_consumed: bool = false
	var sim_discarded_cnt: int = -1
	var sim_discarded_consumed: bool = false
	var pre_enemy_status_added: Dictionary = {} # sid -> int（例如主宰先施易伤再按目标易伤加力量）
	var pre_enemy_hits_added: int = 0           # 例如锻打成型先攻击 1 次再按本回合击中次数铸造
	var x_hint_added: bool = false

	for eff in effs:
		if not (eff is Dictionary):
			continue
		var etype: String = str(eff.get("type", ""))
		match etype:
			"exhaust_all_status_and_damage":
				var st_cnt: int = _count_status_cards_in_active_piles(state, card_inst)
				var per_dmg: int = ValueResolver.resolve_int(eff.get("amount", 8), state, sim_ctx)
				var dmg_def_u: UnitState = defender if defender != null else (single_enemy if include_non_target_actual else null)
				var actual_dmg: int = calculate_attack_damage(per_dmg, attacker, dmg_def_u, card_inst, state)
				var msg_s: String = "当前攻击 %d 次" % st_cnt
				if st_cnt > 0 and actual_dmg != per_dmg:
					msg_s = "当前攻击 %d 次，每次 %d 伤" % [st_cnt, actual_dmg]
				hints.append({"text": msg_s, "active": st_cnt > 0})

			"exhaust_hand":
				var emode: String = str(eff.get("mode", "choose"))
				if emode == "all" or emode == "non_attack":
					sim_exhausted_cnt = _count_hand_cards_for_mode(state, card_inst, emode)
					sim_ctx["last_exhausted_count"] = sim_exhausted_cnt

			"discard_hand":
				var dmode: String = str(eff.get("mode", "choose"))
				if dmode == "all":
					sim_discarded_cnt = _count_hand_cards_for_mode(state, card_inst, "all")
					sim_ctx["last_discarded_count"] = sim_discarded_cnt

			"damage", "osty_damage":
				pre_enemy_hits_added += 1
				var hits_spec: Variant = eff.get("hits", 1)
				if hits_spec is Dictionary:
					var h_dict: Dictionary = hits_spec
					var h_src: String = str(h_dict.get("source", ""))
					if h_src == "last_exhausted_count":
						sim_exhausted_consumed = true
					elif h_src == "last_discarded_count":
						sim_discarded_consumed = true
					if h_src in ["x_cost", "x_cost_double_if_4", "x_star_cost"]:
						x_hint_added = true
					var h_cnt: int = _resolve_preview_dynamic_int(h_dict, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, etype == "osty_damage")
					var msg_d: String = "当前攻击 %d 次" % h_cnt
					if not raw_template.contains("{damage}") and h_cnt > 0:
						var base_d: int = ValueResolver.resolve_int(eff.get("amount", 0), state, sim_ctx)
						if card_inst != null:
							base_d += card_inst.bonus_damage
						var dmg_def_u2: UnitState = defender if defender != null else (single_enemy if include_non_target_actual else null)
						var act_d: int = calculate_attack_damage(base_d, attacker, dmg_def_u2, card_inst, state)
						if act_d != base_d:
							msg_d = "当前攻击 %d 次，每次 %d 伤" % [h_cnt, act_d]
					hints.append({"text": msg_d, "active": h_cnt > 0})

			"block":
				var bspec: Variant = eff.get("amount", 0)
				if bspec is Dictionary:
					var b_dict: Dictionary = bspec
					var b_src: String = str(b_dict.get("source", ""))
					if b_src == "last_exhausted_count":
						sim_exhausted_consumed = true
						var ex_n: int = maxi(0, sim_exhausted_cnt)
						var raw_b: int = ValueResolver.resolve_int(b_dict, state, sim_ctx)
						var fin_b: int = calculate_block_gain(raw_b, attacker)
						if state.player != null and state.player.get_status("unmovable") > 0 and not state.first_card_block_used_this_turn:
							fin_b *= 2
						hints.append({"text": "当前消耗 %d 张，获 %d 格挡" % [ex_n, fin_b], "active": ex_n > 0})
					elif not raw_template.contains("{block}"):
						var raw_b2: int = _resolve_preview_dynamic_int(b_dict, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, false)
						var fin_b2: int = calculate_block_gain(raw_b2, attacker)
						if state.player != null and state.player.get_status("unmovable") > 0 and not state.first_card_block_used_this_turn:
							fin_b2 *= 2
						hints.append({"text": "当前获 %d 格挡" % fin_b2, "active": fin_b2 > 0})

			"draw":
				var dspec: Variant = eff.get("amount", 0)
				if dspec is Dictionary:
					var d_src: String = str((dspec as Dictionary).get("source", ""))
					if d_src == "last_discarded_count":
						sim_discarded_consumed = true
						var dn: int = maxi(0, sim_discarded_cnt)
						hints.append({"text": "当前弃抽 %d 张" % dn, "active": dn > 0})
					else:
						var draw_n: int = _resolve_preview_dynamic_int(dspec as Dictionary, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, false)
						hints.append({"text": "当前抽 %d 张" % draw_n, "active": draw_n > 0})

			"add_named_card_to_hand":
				var acspec: Variant = eff.get("count", 1)
				if acspec is Dictionary:
					var ac_src: String = str((acspec as Dictionary).get("source", ""))
					if ac_src == "last_discarded_count":
						sim_discarded_consumed = true
						var disc_n: int = maxi(0, sim_discarded_cnt)
						hints.append({"text": "当前弃 %d 张，造 %d 张" % [disc_n, disc_n], "active": disc_n > 0})
					else:
						var add_n: int = _resolve_preview_dynamic_int(acspec as Dictionary, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, false)
						hints.append({"text": "当前生成 %d 张" % add_n, "active": add_n > 0})

			"generate_random_card":
				var gspec: Variant = eff.get("count", 1)
				if gspec is Dictionary:
					var g_src: String = str((gspec as Dictionary).get("source", ""))
					if g_src == "last_exhausted_count":
						sim_exhausted_consumed = true
						var ex_g: int = maxi(0, sim_exhausted_cnt)
						hints.append({"text": "当前消耗 %d 张，造 %d 张" % [ex_g, ex_g], "active": ex_g > 0})
					else:
						var gen_n: int = _resolve_preview_dynamic_int(gspec as Dictionary, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, false)
						hints.append({"text": "当前生成 %d 张" % gen_n, "active": gen_n > 0})

			"play_top_draw":
				var pspec: Variant = eff.get("count", 1)
				if pspec is Dictionary:
					if str((pspec as Dictionary).get("source", "")) in ["x_cost", "x_cost_double_if_4", "x_star_cost"]:
						x_hint_added = true
					var play_n: int = _resolve_preview_dynamic_int(pspec as Dictionary, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, false)
					hints.append({"text": "当前打出 %d 张" % play_n, "active": play_n > 0})

			"channel_orb":
				var cspec: Variant = eff.get("count", 1)
				if cspec is Dictionary:
					if str((cspec as Dictionary).get("source", "")) in ["x_cost", "x_cost_double_if_4", "x_star_cost"]:
						x_hint_added = true
					var orb_n: int = _resolve_preview_dynamic_int(cspec as Dictionary, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, false)
					hints.append({"text": "当前生成 %d 个" % orb_n, "active": orb_n > 0})

			"evoke_orb":
				var espec: Variant = eff.get("times", 1)
				if espec is Dictionary:
					if str((espec as Dictionary).get("source", "")) in ["x_cost", "x_cost_double_if_4", "x_star_cost"]:
						x_hint_added = true
					var ev_n: int = _resolve_preview_dynamic_int(espec as Dictionary, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, false)
					if state.orbs.is_empty():
						hints.append({"text": "当前无充能球", "active": false})
					else:
						hints.append({"text": "当前激发 %d 次" % ev_n, "active": ev_n > 0})

			"evoke_all_orbs":
				var o_cnt: int = state.orbs.size()
				if o_cnt <= 0:
					hints.append({"text": "当前无充能球", "active": false})
				else:
					hints.append({"text": "当前 %d 个充能球" % o_cnt, "active": true})

			"summon_osty":
				var stimes: Variant = eff.get("times", 1)
				var samt: Variant = eff.get("amount", 0)
				if stimes is Dictionary:
					if str((stimes as Dictionary).get("source", "")) in ["x_cost", "x_cost_double_if_4", "x_star_cost"]:
						x_hint_added = true
					var sn: int = _resolve_preview_dynamic_int(stimes as Dictionary, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, false)
					hints.append({"text": "当前触发 %d 次" % sn, "active": sn > 0})
				elif samt is Dictionary and str((samt as Dictionary).get("source", "")) in ["x_cost", "x_star_cost"]:
					x_hint_added = true
					var xv: int = state.energy if str((samt as Dictionary).get("source", "")) == "x_cost" else state.stars
					hints.append({"text": "当前触发 %d 次" % xv, "active": xv > 0})

			"forge":
				var fspec: Variant = eff.get("amount", 0)
				if fspec is Dictionary:
					var f_dict: Dictionary = fspec
					if str(f_dict.get("source", "")) == "enemy_hits_this_turn":
						var f_hint: Dictionary = _build_target_range_hint(
							f_dict, state, defender, targetable_enemies,
							func(e_u: UnitState) -> int:
								var base_f: int = int(f_dict.get("base", 0))
								var mult_f: int = int(f_dict.get("mult", 1))
								var hits_now: int = int(state.enemy_hits_this_turn.get(e_u.id, 0)) + pre_enemy_hits_added
								return maxi(0, base_f + hits_now * mult_f),
							"当前铸造 %s"
						)
						if not f_hint.is_empty():
							hints.append(f_hint)
					else:
						var f_val: int = _resolve_preview_dynamic_int(f_dict, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, false)
						hints.append({"text": "当前铸造 %d" % f_val, "active": f_val > 0})

			"apply_status":
				var sid: String = str(eff.get("status", ""))
				var tgt_s: String = str(eff.get("target", "self"))
				var aspec: Variant = eff.get("amount", 0)
				if aspec is int or aspec is float:
					if tgt_s == "enemy" and not sid.is_empty():
						pre_enemy_status_added[sid] = int(pre_enemy_status_added.get(sid, 0)) + int(aspec)
				elif aspec is Dictionary:
					var a_dict: Dictionary = aspec
					var a_src: String = str(a_dict.get("source", ""))
					if a_src in ["x_cost", "x_star_cost"]:
						if not x_hint_added:
							x_hint_added = true
							var xv2: int = state.energy if a_src == "x_cost" else state.stars
							hints.append({"text": "当前 X = %d" % xv2, "active": xv2 > 0})
					elif a_src == "target_status" or a_src == "target_status_div":
						var ref_sid: String = str(a_dict.get("status", ""))
						var pre_add: int = int(pre_enemy_status_added.get(ref_sid, 0))
						var st_cn: String = _status_cn_name(sid)
						var fmt_tpl: String = ("当前 +%s " + st_cn) if tgt_s == "self" else ("当前共 %s 层" + st_cn)
						var s_hint: Dictionary = _build_target_range_hint(
							a_dict, state, defender, targetable_enemies,
							func(e_u: UnitState) -> int:
								var cur_st: int = e_u.get_status(ref_sid) + pre_add
								var base_a: int = int(a_dict.get("base", 0))
								var mult_a: int = int(a_dict.get("mult", 1))
								if a_src == "target_status_div":
									var dv_a: int = maxi(1, int(a_dict.get("divisor", 10)))
									return maxi(0, base_a + (cur_st / dv_a) * mult_a)
								return maxi(0, base_a + cur_st * mult_a),
							fmt_tpl
						)
						if not s_hint.is_empty():
							hints.append(s_hint)
					else:
						var s_val: int = _resolve_preview_dynamic_int(a_dict, def, state, card_inst, sim_ctx, actual_energy_cost, in_hand, false)
						var st_cn2: String = _status_cn_name(sid)
						if tgt_s == "self":
							hints.append({"text": "当前 +%d %s" % [s_val, st_cn2], "active": s_val > 0})
						else:
							hints.append({"text": "当前 %d 层%s" % [s_val, st_cn2], "active": s_val > 0})

			"play_exhausted_by_name":
				var kw_n: String = str(eff.get("keyword", "小刀"))
				var m_cnt: int = 0
				for ec in state.exhaust_pile:
					if ec.definition.name.contains(kw_n):
						m_cnt += 1
				hints.append({"text": "当前触发 %d 次" % m_cnt, "active": m_cnt > 0})

			"play_exhausted_ethereal":
				var eth_cnt: int = 0
				for ec in state.exhaust_pile:
					if ec.is_ethereal(state) and not ec.definition.unplayable:
						eth_cnt += 1
				hints.append({"text": "当前触发 %d 次" % eth_cnt, "active": eth_cnt > 0})

			"return_zero_cost_from_discard":
				var z_cnt: int = 0
				for dc in state.discard_pile:
					if dc.get_effective_cost(state) == 0 and not dc.definition.unplayable:
						z_cnt += 1
				var room_z: int = maxi(0, CombatState.MAX_HAND_SIZE - (state.hand.size() - (1 if in_hand else 0)))
				var take_z: int = mini(z_cnt, room_z)
				hints.append({"text": "当前取回 %d 张" % take_z, "active": take_z > 0})

			"transform_status_in_hand":
				var sh_cnt: int = 0
				for hc in state.hand:
					if hc != card_inst and (hc.definition.type == "status" or hc.definition.id in ["m2_tok_slag", "m2_tok_omen"]):
						sh_cnt += 1
				hints.append({"text": "当前转化 %d 张" % sh_cnt, "active": sh_cnt > 0})

			"transform_hand_cards":
				var mt: String = str(eff.get("match_type", "attack"))
				var mh_cnt: int = 0
				for hc in state.hand:
					if hc != card_inst and hc.definition.type == mt:
						mh_cnt += 1
				hints.append({"text": "当前转化 %d 张" % mh_cnt, "active": mh_cnt > 0})

			"fill_hand_with_card":
				var cur_h: int = state.hand.size() - (1 if in_hand else 0)
				var fill_n: int = maxi(0, CombatState.MAX_HAND_SIZE - cur_h)
				hints.append({"text": "当前填充 %d 张" % fill_n, "active": fill_n > 0})

			"double_energy":
				var gain_e: int = maxi(0, state.energy - actual_energy_cost)
				hints.append({"text": "当前 +%d 能量" % gain_e, "active": gain_e > 0})

			"conditional":
				var c_hint: Dictionary = _build_conditional_preview_hint(eff, attacker, defender, targetable_enemies, state, card_inst, sim_ctx, raw_template)
				if not c_hint.is_empty():
					hints.append(c_hint)

	# 若存在 exhaust_hand(all/non_attack) 或 discard_hand(all) 但没有后续消费其张数（例如暗影步丢弃所有手牌）
	if sim_exhausted_cnt >= 0 and not sim_exhausted_consumed:
		hints.append({"text": "当前消耗 %d 张" % sim_exhausted_cnt, "active": sim_exhausted_cnt > 0})
	if sim_discarded_cnt >= 0 and not sim_discarded_consumed:
		hints.append({"text": "当前丢弃 %d 张" % sim_discarded_cnt, "active": sim_discarded_cnt > 0})

	if hints.is_empty():
		return ""

	var parts: Array[String] = []
	var any_active: bool = false
	for h in hints:
		var t: String = str(h.get("text", ""))
		if not t.is_empty() and not parts.has(t):
			parts.append(t)
			if bool(h.get("active", false)):
				any_active = true
	if parts.is_empty():
		return ""
	var joined: String = "（%s）" % " · ".join(parts)
	if not use_bbcode:
		return joined
	var col_hex: String = "#38bdf8" if any_active else "#94a3b8"
	return "[color=%s]%s[/color]" % [col_hex, joined]


static func _count_status_cards_in_active_piles(state: CombatState, exclude_card: CardInstance) -> int:
	var total: int = 0
	for pile in [state.hand, state.draw_pile, state.discard_pile]:
		for item in pile:
			var ci: CardInstance = item
			if ci != exclude_card and (ci.definition.type == "status" or ci.definition.id in ["m2_tok_slag", "m2_tok_omen"]):
				total += 1
	return total


static func _count_hand_cards_for_mode(state: CombatState, exclude_card: CardInstance, mode: String) -> int:
	var total: int = 0
	for hc in state.hand:
		if hc == exclude_card:
			continue
		if mode == "non_attack" and hc.definition.type == "attack":
			continue
		total += 1
	return total


static func _resolve_preview_dynamic_int(
		spec: Dictionary,
		def: CardDefinition,
		state: CombatState,
		card_inst: CardInstance,
		sim_ctx: Dictionary,
		actual_energy_cost: int,
		in_hand: bool,
		is_osty_action: bool
	) -> int:
	## 按战斗打出管线的真实递增时机做 100% 同源预估：
	## - attacks_played_this_turn / skills_played_this_turn / ethereal_played_combat 在 execute_actions 前已计入当前牌；
	## - energy_spent_this_turn 在 play_card 扣费后已计入当前牌实付能耗；
	## - hand_skill_count 在打牌时当前牌已离手；
	## - osty_attacks_this_turn 在 osty_damage 读取 hits 之后才自增，故不加自身。
	var src: String = str(spec.get("source", "const"))
	var base_val: int = int(spec.get("base", spec.get("value", 0)))
	var mult: int = int(spec.get("mult", 1))
	match src:
		"attacks_played_this_turn":
			var cnt_a: int = state.attacks_played_this_turn + (1 if def.type == "attack" else 0)
			return maxi(0, base_val + cnt_a * mult)
		"skills_played_this_turn":
			var cnt_s: int = state.skills_played_this_turn + (1 if def.type == "skill" else 0)
			return maxi(0, base_val + cnt_s * mult)
		"ethereal_played_combat":
			var is_eth_now: bool = card_inst.is_ethereal(state) if card_inst != null else def.is_ethereal(false)
			var cnt_e: int = state.ethereal_played_combat + (1 if is_eth_now else 0)
			return maxi(0, base_val + cnt_e * mult)
		"energy_spent_this_turn":
			var cnt_en: int = state.energy_spent_this_turn + actual_energy_cost
			return maxi(0, base_val + cnt_en * mult)
		"hand_skill_count":
			var cnt_hs: int = 0
			for hc in state.hand:
				if in_hand and hc == card_inst:
					continue
				if hc.definition.type == "skill":
					cnt_hs += 1
			return maxi(0, base_val + cnt_hs * mult)
		"osty_attacks_this_turn":
			var cnt_o: int = state.osty_attacks_this_turn
			if not is_osty_action and def.is_osty_attack:
				cnt_o += 1
			return maxi(0, base_val + cnt_o * mult)
		"zero_cost_played_this_turn":
			var cnt_z: int = state.zero_cost_played_this_turn + (1 if actual_energy_cost == 0 else 0)
			return maxi(0, base_val + cnt_z * mult)
		_:
			return maxi(0, ValueResolver.resolve_int(spec, state, sim_ctx))


static func _build_target_range_hint(
		_spec: Dictionary,
		_state: CombatState,
		defender: UnitState,
		targetable_enemies: Array[UnitState],
		eval_fn: Callable,
		fmt_tpl: String
	) -> Dictionary:
	if defender != null and defender.is_targetable():
		var v: int = int(eval_fn.call(defender))
		return {"text": fmt_tpl % str(v), "active": v > 0}
	if targetable_enemies.is_empty():
		return {}
	if targetable_enemies.size() == 1:
		var v1: int = int(eval_fn.call(targetable_enemies[0]))
		return {"text": fmt_tpl % str(v1), "active": v1 > 0}
	var min_v: int = 999999
	var max_v: int = -999999
	for e in targetable_enemies:
		var ve: int = int(eval_fn.call(e))
		if ve < min_v:
			min_v = ve
		if ve > max_v:
			max_v = ve
	if min_v == max_v:
		return {"text": fmt_tpl % str(min_v), "active": min_v > 0}
	return {"text": fmt_tpl % ("%d~%d" % [min_v, max_v]), "active": max_v > 0}


static func _build_conditional_preview_hint(
		eff: Dictionary,
		attacker: UnitState,
		defender: UnitState,
		targetable_enemies: Array[UnitState],
		state: CombatState,
		card_inst: CardInstance,
		sim_ctx: Dictionary,
		raw_template: String
	) -> Dictionary:
	var conds: Variant = eff.get("conditions", [])
	if not (conds is Array) or (conds as Array).is_empty():
		return {}
	var cond_arr: Array = conds
	var then_acts: Array = eff.get("then_actions", eff.get("then", []))
	var else_acts: Array = eff.get("else_actions", eff.get("else", []))

	var needs_enemy: bool = false
	for c in cond_arr:
		if c is Dictionary and str((c as Dictionary).get("type", "")) in ["target_has_status", "enemy_intent_is_attack", "target_debuff_types_gte"]:
			needs_enemy = true
			break

	# 1. 精确求值条件（注意 cards_played_lt 与 card_first_play_this_turn 在打出时已先 +1，故预览前需精确对齐！）
	var eval_conds_for := func(target_u: UnitState) -> bool:
		for c in cond_arr:
			if not (c is Dictionary):
				continue
			var cd: Dictionary = c
			var ct: String = str(cd.get("type", ""))
			if ct == "cards_played_lt":
				var max_v: int = int(cd.get("max", 3))
				if not (state.cards_played_this_turn < max_v):
					return false
			elif ct == "card_first_play_this_turn":
				if card_inst == null or card_inst.played_count_this_turn > 0:
					return false
			else:
				if not ConditionEvaluator.evaluate_one(cd, state, {"card": card_inst, "target_enemy": target_u}):
					return false
		return true

	var cond_met: bool = false
	var any_enemy_met: bool = false
	var all_enemy_met: bool = true
	if needs_enemy:
		if defender != null and defender.is_targetable():
			cond_met = bool(eval_conds_for.call(defender))
			any_enemy_met = cond_met
			all_enemy_met = cond_met
		elif targetable_enemies.size() == 1:
			cond_met = bool(eval_conds_for.call(targetable_enemies[0]))
			any_enemy_met = cond_met
			all_enemy_met = cond_met
		else:
			if targetable_enemies.is_empty():
				all_enemy_met = false
			for e in targetable_enemies:
				if bool(eval_conds_for.call(e)):
					any_enemy_met = true
				else:
					all_enemy_met = false
			cond_met = all_enemy_met
	else:
		cond_met = bool(eval_conds_for.call(null))
		any_enemy_met = cond_met
		all_enemy_met = cond_met

	# 2. 特化可读提示：攻击段数切换（如怨恨：1次 vs 2/3次；拆卸：1次 vs 2次）
	var then_hits: int = _extract_action_hits(then_acts)
	var else_hits: int = _extract_action_hits(else_acts)
	if then_hits > 0 and else_hits > 0 and then_hits != else_hits:
		if needs_enemy and defender == null and targetable_enemies.size() > 1 and any_enemy_met and not all_enemy_met:
			return {"text": "当前攻击 %d~%d 次" % [mini(then_hits, else_hits), maxi(then_hits, else_hits)], "active": true}
		var cur_hits: int = then_hits if cond_met else else_hits
		return {"text": "当前攻击 %d 次" % cur_hits, "active": cond_met}

	# 3. 特化可读提示：条件额外格挡次数（如死亡之门：额外获得 2 次格挡）
	if else_acts.is_empty() and then_acts.size() >= 2:
		var all_blk: bool = true
		for ta in then_acts:
			if not (ta is Dictionary) or str((ta as Dictionary).get("type", "")) != "block":
				all_blk = false
				break
		if all_blk:
			var total_blk_times: int = (1 + then_acts.size()) if cond_met else 1
			return {"text": "当前格挡 %d 次" % total_blk_times, "active": cond_met}

	# 4. 特化可读提示：消耗堆门槛（契约终结）、打牌数上限（超越光速）、奥斯提存活（牺牲/碎骨）
	for c in cond_arr:
		if not (c is Dictionary):
			continue
		var cd2: Dictionary = c
		var ct2: String = str(cd2.get("type", ""))
		if ct2 == "exhaust_pile_gte":
			var req_ex: int = int(cd2.get("min", 3))
			var cur_ex: int = state.exhaust_pile.size()
			if cond_met:
				return {"text": "消耗堆 %d/%d，可触发" % [cur_ex, req_ex], "active": true}
			return {"text": "消耗堆 %d/%d" % [cur_ex, req_ex], "active": false}
		if ct2 == "cards_played_lt":
			var max_p: int = int(cd2.get("max", 3))
			var cur_p: int = state.cards_played_this_turn
			if cond_met:
				return {"text": "已打 %d/%d 张，可触发" % [cur_p, max_p], "active": true}
			return {"text": "已打 %d/%d 张，不触发" % [cur_p, max_p], "active": false}
		if ct2 == "self_block_gte":
			var req_b: int = int(cd2.get("min", 10))
			var cur_b: int = state.player.block if state.player != null else 0
			if cond_met:
				return {"text": "格挡 %d/%d，可触发" % [cur_b, req_b], "active": true}
			return {"text": "格挡 %d/%d" % [cur_b, req_b], "active": false}
		if ct2 == "hand_size_lte":
			var max_h: int = int(cd2.get("max", 3))
			var cur_h2: int = state.hand.size()
			if cond_met:
				return {"text": "手牌 %d/%d，可触发" % [cur_h2, max_h], "active": true}
			return {"text": "手牌 %d/%d" % [cur_h2, max_h], "active": false}
		if ct2 == "hand_size_gte":
			var min_h: int = int(cd2.get("min", 5))
			var cur_h3: int = state.hand.size()
			if cond_met:
				return {"text": "手牌 %d/%d，可触发" % [cur_h3, min_h], "active": true}
			return {"text": "手牌 %d/%d" % [cur_h3, min_h], "active": false}
		if ct2 == "played_was_edge":
			if cond_met:
				return {"text": "边缘位，可触发", "active": true}
			return {"text": "需置手牌最左/最右", "active": false}
		if ct2 == "is_first_card_this_turn":
			if cond_met:
				return {"text": "本回合首牌，可触发", "active": true}
			return {"text": "已非首牌", "active": false}
		if ct2 == "draw_pile_lte":
			var max_d: int = int(cd2.get("max", 3))
			var cur_d: int = state.draw_pile.size()
			if cond_met:
				return {"text": "抽牌堆 %d/%d，可触发" % [cur_d, max_d], "active": true}
			return {"text": "抽牌堆剩 %d 张" % cur_d, "active": false}
		if ct2 == "self_has_debt":
			var cur_db: int = state.player.get_status("debt") if state.player != null else 0
			if cond_met:
				return {"text": "透支 %d，可触发" % cur_db, "active": true}
			return {"text": "当前无透支", "active": false}
		if ct2 == "alt_chain_gte":
			var req_ac: int = int(cd2.get("min", 2))
			var cur_ac: int = state.alt_chain_this_turn
			if cond_met:
				return {"text": "交替连段 %d/%d，可触发" % [cur_ac, req_ac], "active": true}
			return {"text": "交替连段 %d/%d" % [cur_ac, req_ac], "active": false}
		if ct2 == "osty_alive":
			if not cond_met:
				return {"text": "当前奥斯提未存活", "active": false}
			# 若 then_actions 含无 {block} 的动态格挡（如牺牲：奥斯提最大生命值 3 倍格挡），直接报精确格挡值
			if not raw_template.contains("{block}"):
				for ta in then_acts:
					if ta is Dictionary and str((ta as Dictionary).get("type", "")) == "block":
						var bspec2: Variant = (ta as Dictionary).get("amount", 0)
						if bspec2 is Dictionary:
							var raw_sb: int = ValueResolver.resolve_int(bspec2, state, sim_ctx)
							var fin_sb: int = calculate_block_gain(raw_sb, attacker)
							if state.player != null and state.player.get_status("unmovable") > 0 and not state.first_card_block_used_this_turn:
								fin_sb *= 2
							return {"text": "当前获 %d 格挡" % fin_sb, "active": fin_sb > 0}
			return {"text": "当前可触发", "active": true}

	# 5. 通用条件状态提示（如邪眼、咕嘟冒泡、眼部攻击、取回等）
	if needs_enemy and defender == null and targetable_enemies.size() > 1:
		if any_enemy_met and not all_enemy_met:
			return {"text": "有目标可触发", "active": true}
		if not any_enemy_met:
			return {"text": "无目标可触发", "active": false}
	if cond_met:
		return {"text": "当前可触发", "active": true}
	return {"text": "当前未满足", "active": false}


static func _extract_action_hits(actions: Array) -> int:
	for act in actions:
		if act is Dictionary:
			var t: String = str((act as Dictionary).get("type", ""))
			if t == "damage" or t == "osty_damage":
				var h: Variant = (act as Dictionary).get("hits", 1)
				if h is int or h is float:
					return maxi(1, int(h))
	return 0


static func _format_dynamic_number(current_val: int, base_val: int, colored: bool) -> String:
	if not colored:
		return str(current_val)
	if current_val > base_val:
		return "[color=#4dff79]%d[/color]" % current_val
	if current_val < base_val:
		return "[color=#ff6b6b]%d[/color]" % current_val
	return str(current_val)


static func format_enemy_intent(enemy: UnitState, player: UnitState) -> String:
	var intent: Dictionary = enemy.current_intent
	if intent.is_empty():
		return "准备行动"
	var move_name: String = str(intent.get("name", "行动"))
	var itype: String = str(intent.get("intent_type", ""))
	if itype == "sleep":
		return "%s（无行动）" % move_name
	if itype == "stun":
		return "%s（本回合无法行动）" % move_name
	var actions: Variant = intent.get("actions", [])
	var parts: Array[String] = []
	if actions is Array:
		for act in actions:
			if not (act is Dictionary):
				continue
			var atype: String = str(act.get("type", ""))
			match atype:
				"damage":
					var dmg: int = calculate_attack_damage(int(act.get("amount", 0)), enemy, player)
					var hits: int = maxi(1, int(act.get("hits", 1)))
					if bool(act.get("scaling_hits", false)):
						hits += enemy.multi_claw_uses
					if hits > 1:
						parts.append("攻击 %d×%d" % [dmg, hits])
					else:
						parts.append("攻击 %d" % dmg)
				"block":
					var blk_e: int = calculate_block_gain(int(act.get("amount", 0)), enemy)
					var b_tgt: String = str(act.get("target", "self"))
					parts.append(("全体护甲 +%d" if b_tgt == "all_enemies" else "护甲 +%d") % blk_e)
				"heal_self":
					parts.append("回复 %d 生命" % int(act.get("amount", 0)))
				"apply_status":
					var status_id: String = str(act.get("status", ""))
					if status_id.ends_with("_aura"):
						continue
					var amt: int = int(act.get("amount", 0))
					var target_str: String = str(act.get("target", "self"))
					var label: String = _status_cn_name(status_id)
					if target_str == "self":
						parts.append("自身%s %s%d" % [label, "+" if amt >= 0 else "", amt])
					elif target_str == "all_enemies":
						parts.append("全体敌方%s %s%d" % [label, "+" if amt >= 0 else "", amt])
					else:
						parts.append(("施加%s %d" if amt >= 0 else "削减%s %d") % [label, absi(amt)])
				"add_status_card":
					var cnt: int = maxi(1, int(act.get("count", act.get("amount", 1))))
					var cname: String = _status_card_cn_name(str(act.get("card_id", "wound")))
					var spile: String = str(act.get("pile", "discard"))
					var pile_cn: String = "手牌加入" if spile == "hand" else ("抽牌堆洗入" if spile == "draw" else "弃牌堆洗入")
					parts.append("%s%d张%s" % [pile_cn, cnt, cname])
				"boss_respawn":
					parts.append("下回合满血进化重生！")
				"reattach_revive":
					parts.append("恢复 %d 生命复活！" % int(act.get("amount", 25)))
				"dormant_wait":
					parts.append("倒地休眠（下回合复活）")
	if parts.is_empty():
		return move_name
	return "%s（%s）" % [move_name, " / ".join(parts)]


static func _status_card_cn_name(card_id: String) -> String:
	match card_id:
		"burn":
			return "灼伤"
		"wound":
			return "伤口"
		"slimed":
			return "黏液"
		"dazed":
			return "晕眩"
		"void":
			return "虚空"
		"debris":
			return "碎片"
		_:
			return "状态牌"


static func _status_cn_name(status_id: String) -> String:
	match status_id:
		"strength":
			return "力量"
		"dexterity":
			return "敏捷"
		"vulnerable":
			return "易伤"
		"weak":
			return "虚弱"
		"frail":
			return "脆弱"
		"dampen":
			return "抑制降级"
		"hex":
			return "恶咒虚无"
		"intangible":
			return "无实体"
		"slow":
			return "缓慢"
		"doom":
			return "灾厄"
		"focus":
			return "集中"
		"vigor":
			return "活力"
		"poison":
			return "中毒"
		"buffer":
			return "缓冲"
		"thorns":
			return "荆棘"
		"ritual":
			return "仪式"
		"metallicize":
			return "金属化"
		"plating":
			return "镀层"
		"artifact":
			return "人工制品"
		"plow":
			return "猛冲护势"
		"ringing":
			return "鸣响"
		"sloth":
			return "懒惰"
		"mind_rot":
			return "心智腐化"
		"disintegration":
			return "衰败"
		"sandpit":
			return "流沙陷阱"
		"steam_eruption":
			return "蒸汽蓄压"
		"slippery":
			return "滑溜"
		"enrage":
			return "激怒"
		"painful_stabs":
			return "疼痛戳刺"
		"asleep":
			return "沉睡"
		"withering_presence":
			return "枯萎光环"
		"adaptable":
			return "适者生存"
		"reattach":
			return "接续重生"
		"nemesis":
			return "天罚"
		"debt":
			return "透支债务"
		"next_card_double":
			return "双发回响"
		"aim":
			return "瞄准"
		"impaled_arrows":
			return "穿刺箭矢"
		"oil":
			return "石油"
		"potency":
			return "潜能"
		"combat_gold":
			return "赌金"
		"know_fate":
			return "知命"
		"prophecy":
			return "预言"
		"crust":
			return "地壳"
		"tremor":
			return "震荡"
		_:
			return status_id


static func _card_uses_arrow_aim(card_inst: CardInstance, state: CombatState) -> bool:
	if card_inst == null or card_inst.definition == null:
		return false
	if card_inst.requires_arrow(state):
		return true
	for eff in card_inst.get_active_effects(state):
		if eff is Dictionary and str((eff as Dictionary).get("type", "")) == "shoot_arrow":
			return true
	return false
