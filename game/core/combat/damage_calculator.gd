class_name DamageCalculator
extends RefCounted

## 统一伤害与护甲计算器（战斗结算与 UI 实时预览 100% 同源）：
## 支持力量、虚弱（×0.75）、易伤（×1.5 + 残酷追加 0.25/层）、巨像（易伤敌减伤 50%）、
## 缓慢（Slow：本回合每打 1 张牌受伤 +10%）、无实体（Intangible：伤害强制降为 1）及多段意图预览。


static func calculate_attack_damage(base_damage: int, attacker: UnitState, defender: UnitState) -> int:
	var eff_base: int = base_damage
	# 敌人难度攻击倍率（与意图显示 & 战斗结算 100% 同源）
	if attacker != null and not attacker.is_player and eff_base > 0 and not is_equal_approx(attacker.attack_scale, 1.0):
		eff_base = maxi(1, int(round(float(eff_base) * attacker.attack_scale)))
	var strength: int = attacker.get_status("strength") if attacker != null else 0
	var raw_damage: float = float(eff_base + strength)
	if raw_damage < 0.0:
		raw_damage = 0.0

	# 攻击者虚弱：造成伤害降低 25%
	if attacker != null and attacker.get_status("weak") > 0:
		raw_damage *= 0.75

	# 防御者巨像：易伤状态的敌人对玩家造成的伤害降低 50%
	if attacker != null and defender != null and defender.is_player:
		if defender.get_status("colossus") > 0 and attacker.get_status("vulnerable") > 0:
			raw_damage *= 0.50

	# 防御者缓慢（旧日雕像特性）：本回合玩家每打出 1 张牌，受到攻击伤害 +10%
	if defender != null and defender.get_status("slow") > 0 and defender.slow_plays_this_turn > 0:
		raw_damage *= (1.0 + 0.10 * float(defender.slow_plays_this_turn))

	# 防御者易伤：受到攻击伤害提高 50%（玩家持有残酷时每层额外 +25%）
	if defender != null and defender.get_status("vulnerable") > 0:
		var vuln_mult: float = 1.5
		if attacker != null and attacker.is_player:
			vuln_mult += 0.25 * float(attacker.get_status("cruelty"))
		raw_damage *= vuln_mult

	# 防御者肉盾状态
	if defender != null and defender.is_player and defender.get_status("tank_vuln") > 0:
		raw_damage *= 1.5

	var final_dmg: int = maxi(0, int(floor(raw_damage)))
	# 防御者无实体（天罚三头蜥蜴特性）：所有大于 1 的伤害降为 1
	if defender != null and defender.get_status("intangible") > 0 and final_dmg > 1:
		final_dmg = 1
	return final_dmg


static func calculate_block_gain(base_block: int, _unit: UnitState) -> int:
	return maxi(0, base_block)


static func format_card_description(def: CardDefinition, attacker: UnitState, defender: UnitState, state: CombatState = null, card_inst: CardInstance = null, force_upgraded: bool = false) -> String:
	var is_upg: bool = force_upgraded or (card_inst != null and card_inst.is_effectively_upgraded(state))
	var text: String = def.get_description_template(is_upg)
	var ctx: Dictionary = {"card": card_inst, "target_enemy": defender}
	if text.contains("{damage}"):
		var spec: Variant = def.get_first_damage_spec(is_upg)
		var base_static: int = def.get_base_damage(is_upg)
		var base_dmg: int = ValueResolver.resolve_int(spec, state, ctx) if state != null else base_static
		if card_inst != null:
			if not (spec is Dictionary and str((spec as Dictionary).get("source", "")) == "card_bonus_damage"):
				base_dmg += card_inst.bonus_damage
		var final_dmg: int = calculate_attack_damage(base_dmg, attacker, defender)
		if final_dmg != base_static and attacker != null:
			text = text.replace("{damage}", "%d*" % final_dmg)
		else:
			text = text.replace("{damage}", "%d" % final_dmg)
	if text.contains("{block}"):
		var bspec: Variant = def.get_first_block_spec(is_upg)
		var base_blk: int = ValueResolver.resolve_int(bspec, state, ctx) if state != null else def.get_base_block(is_upg)
		var final_blk: int = calculate_block_gain(base_blk, attacker)
		text = text.replace("{block}", "%d" % final_blk)
	if state != null and state.player != null and state.player.get_status("hex") > 0 and not text.contains("虚无"):
		text += "\n[恶咒：虚无]"
	return text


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
		_:
			return status_id
