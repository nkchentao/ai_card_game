class_name DamageCalculator
extends RefCounted

## 统一伤害与护甲计算器（战斗结算与 UI 实时预览 100% 同源）：
## 支持力量、虚弱（×0.75）、易伤（×1.5 + 残酷追加 0.25/层）、巨像（易伤敌减伤 50%）、肉盾（承伤 +50%）。


static func calculate_attack_damage(base_damage: int, attacker: UnitState, defender: UnitState) -> int:
	var strength: int = attacker.get_status("strength") if attacker != null else 0
	var raw_damage: float = float(base_damage + strength)
	if raw_damage < 0.0:
		raw_damage = 0.0

	# 攻击者虚弱：造成伤害降低 25%
	if attacker != null and attacker.get_status("weak") > 0:
		raw_damage *= 0.75

	# 防御者巨像：易伤状态的敌人对玩家造成的伤害降低 50%
	if attacker != null and defender != null and defender.is_player:
		if defender.get_status("colossus") > 0 and attacker.get_status("vulnerable") > 0:
			raw_damage *= 0.50

	# 防御者易伤：受到攻击伤害提高 50%（玩家持有残酷时每层额外 +25%）
	if defender != null and defender.get_status("vulnerable") > 0:
		var vuln_mult: float = 1.5
		if attacker != null and attacker.is_player:
			vuln_mult += 0.25 * float(attacker.get_status("cruelty"))
		raw_damage *= vuln_mult

	# 防御者肉盾状态：受到敌人伤害提高 50%
	if defender != null and defender.is_player and defender.get_status("tank_vuln") > 0:
		raw_damage *= 1.5

	return maxi(0, int(floor(raw_damage)))


static func calculate_block_gain(base_block: int, _unit: UnitState) -> int:
	return maxi(0, base_block)


static func format_card_description(def: CardDefinition, attacker: UnitState, defender: UnitState, state: CombatState = null, card_inst: CardInstance = null, force_upgraded: bool = false) -> String:
	var is_upg: bool = force_upgraded or (card_inst != null and card_inst.upgraded)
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
	return text


static func format_enemy_intent(enemy: UnitState, player: UnitState) -> String:
	var intent: Dictionary = enemy.current_intent
	if intent.is_empty():
		return "准备行动"
	var move_name: String = str(intent.get("name", "行动"))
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
					parts.append("攻击 %d" % dmg)
				"block":
					parts.append("护甲 +%d" % int(act.get("amount", 0)))
				"apply_status":
					var status_id: String = str(act.get("status", ""))
					var amt: int = int(act.get("amount", 0))
					var target_str: String = str(act.get("target", "self"))
					var label: String = _status_cn_name(status_id)
					if target_str == "self":
						parts.append("自身%s +%d" % [label, amt])
					else:
						parts.append("施加%s %d" % [label, amt])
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
		"plating":
			return "覆甲"
		"barricade":
			return "壁垒"
		"rupture":
			return "撕裂"
		_:
			return status_id
