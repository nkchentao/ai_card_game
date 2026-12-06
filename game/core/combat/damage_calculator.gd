class_name DamageCalculator
extends RefCounted

## 统一伤害与护甲计算器（战斗结算与 UI 实时预览 100% 同源）：
## 支持力量、活力、致死性、奥斯提钙化、君王之剑铸造加成、虚弱（×0.75）、易伤（×1.5 + 残酷追加 + 摧残翻倍）、
## 巨像、缓慢、无实体及多段意图预览。


static func calculate_attack_damage(base_damage: int, attacker: UnitState, defender: UnitState, card_inst: CardInstance = null, state: CombatState = null) -> int:
	var eff_base: int = base_damage
	# 敌人难度攻击倍率（与意图显示 & 战斗结算 100% 同源）
	if attacker != null and not attacker.is_player and eff_base > 0 and not is_equal_approx(attacker.attack_scale, 1.0):
		eff_base = maxi(1, int(round(float(eff_base) * attacker.attack_scale)))

	var is_osty: bool = (card_inst != null and card_inst.definition.is_osty_attack)
	var strength: int = attacker.get_status("strength") if (attacker != null and not is_osty) else 0
	var osty_bonus: int = attacker.get_status("calcify") if (attacker != null and attacker.is_player and is_osty) else 0
	var vigor_bonus: int = attacker.get_status("vigor") if (attacker != null and attacker.is_player and not is_osty) else 0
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

	var raw_damage: float = float(eff_base + strength + osty_bonus + vigor_bonus + shiv_bonus + claw_bonus + blade_bonus)
	if raw_damage < 0.0:
		raw_damage = 0.0

	# 攻击者虚弱：造成伤害降低 25%（若敌人处于摧残状态则降低 50%）
	if attacker != null and attacker.get_status("weak") > 0:
		var weak_mult: float = 0.50 if (not attacker.is_player and attacker.get_status("debilitate") > 0) else 0.75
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

	# 攻击者暗影步（double_damage）：本回合所有攻击伤害翻倍
	if attacker != null and attacker.get_status("double_damage") > 0:
		raw_damage *= 2.0

	# 防御者巨像：易伤状态的敌人对玩家造成的伤害降低 50%
	if attacker != null and defender != null and defender.is_player:
		if defender.get_status("colossus") > 0 and attacker.get_status("vulnerable") > 0:
			raw_damage *= 0.50

	# 防御者缓慢（旧日雕像特性）：本回合玩家每打出 1 张牌，受到攻击伤害 +10%
	if defender != null and defender.get_status("slow") > 0 and defender.slow_plays_this_turn > 0:
		raw_damage *= (1.0 + 0.10 * float(defender.slow_plays_this_turn))

	# 防御者易伤：受到攻击伤害提高 50%（摧残翻倍为 +100%；玩家持有残酷时每层额外 +25%）
	if defender != null and defender.get_status("vulnerable") > 0:
		var vuln_bonus: float = 1.0 if (not defender.is_player and defender.get_status("debilitate") > 0) else 0.5
		if attacker != null and attacker.is_player:
			vuln_bonus += 0.25 * float(attacker.get_status("cruelty"))
		raw_damage *= (1.0 + vuln_bonus)

	# 跟踪（tracking）：处于虚弱状态的敌人受到的攻击伤害 +50%
	if attacker != null and attacker.is_player and attacker.get_status("tracking") > 0 and defender != null and defender.get_status("weak") > 0:
		raw_damage *= 1.5

	# 防御者肉盾状态
	if defender != null and defender.is_player and defender.get_status("tank_vuln") > 0:
		raw_damage *= 1.5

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
	var text: String = def.get_description_template(is_upg)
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
		var final_blk: int = calculate_block_gain(base_blk, attacker)
		if state != null and state.player != null and state.player.get_status("unmovable") > 0 and not state.first_card_block_used_this_turn:
			final_blk *= 2
		var blk_str: String = _format_dynamic_number(final_blk, base_static_blk, attacker != null and use_bbcode)
		text = text.replace("{block}", blk_str)
	if state != null and state.player != null and state.player.get_status("hex") > 0 and not text.contains("虚无"):
		text += "\n[恶咒：虚无]"
	return text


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
					parts.append("护甲 +%d" % int(act.get("amount", 0)))
				"apply_status":
					var status_id: String = str(act.get("status", ""))
					if status_id.ends_with("_aura"):
						continue
					var amt: int = int(act.get("amount", 0))
					var target_str: String = str(act.get("target", "self"))
					var label: String = _status_cn_name(status_id)
					if target_str == "self":
						parts.append("自身%s +%d" % [label, amt])
					else:
						parts.append("施加%s %d" % [label, amt])
				"add_status_card":
					var cnt: int = int(act.get("count", 1))
					var cname: String = "灼伤" if str(act.get("card_id", "")) == "burn" else "伤口"
					parts.append("洗入%d张%s" % [cnt, cname])
				"boss_respawn":
					parts.append("下回合满血进化重生！")
				"reattach_revive":
					parts.append("恢复 %d 生命复活！" % int(act.get("amount", 25)))
				"dormant_wait":
					parts.append("倒地休眠（下回合复活）")
	if parts.is_empty():
		return move_name
	return "%s（%s）" % [move_name, " / ".join(parts)]


static func _status_cn_name(status_id: String) -> String:
	match status_id:
		"strength":
			return "力量"
		"vulnerable":
			return "易伤"
		"weak":
			return "虚弱"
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
		"buffer":
			return "缓冲"
		_:
			return status_id
