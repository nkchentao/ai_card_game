class_name DamageCalculator
extends RefCounted

## 统一伤害与护甲计算器：战斗实际结算与 UI 卡面预览必须 100% 调用本类。


static func calculate_attack_damage(base_damage: int, attacker: UnitState, defender: UnitState) -> int:
	var strength: int = attacker.get_status("strength") if attacker != null else 0
	var raw_damage: float = float(base_damage + strength)
	if raw_damage < 0.0:
		raw_damage = 0.0
	if defender != null and defender.get_status("vulnerable") > 0:
		raw_damage = raw_damage * 1.5
	return maxi(0, int(floor(raw_damage)))


static func calculate_block_gain(base_block: int, _unit: UnitState) -> int:
	return maxi(0, base_block)


static func format_card_description(def: CardDefinition, attacker: UnitState, defender: UnitState) -> String:
	var text: String = def.description_template
	if text.contains("{damage}"):
		var base_dmg: int = def.get_base_damage()
		var final_dmg: int = calculate_attack_damage(base_dmg, attacker, defender)
		if final_dmg != base_dmg:
			text = text.replace("{damage}", "%d*" % final_dmg)
		else:
			text = text.replace("{damage}", "%d" % final_dmg)
	if text.contains("{block}"):
		var base_blk: int = def.get_base_block()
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
		"rupture":
			return "撕裂"
		_:
			return status_id
