class_name CardInstance
extends RefCounted

## 战斗内单张卡牌运行时实例（支持纯 JSON 升级态覆写、动态降费、本场成长伤害、临时 0 费等）。
var uid: int = 0
var definition: CardDefinition = null
var upgraded: bool = false
var bonus_damage: int = 0
var temp_cost_modifier: int = 0
var free_this_turn: bool = false


func _init(p_uid: int, p_definition: CardDefinition, p_upgraded: bool = false) -> void:
	uid = p_uid
	definition = p_definition
	upgraded = p_upgraded


func get_display_name() -> String:
	return definition.name + ("+" if upgraded else "")


func get_base_cost() -> int:
	return definition.get_cost(upgraded)


func is_cost_reduced_by_upgrade() -> bool:
	return upgraded and definition.get_cost(true) < definition.cost


func is_exhaust_self() -> bool:
	return definition.is_exhaust_self(upgraded)


func is_innate() -> bool:
	return definition.is_innate(upgraded)


func is_ethereal() -> bool:
	return definition.is_ethereal(upgraded)


func get_active_effects() -> Array[Dictionary]:
	return definition.get_effects(upgraded)


func get_active_passive_rules() -> Array[Dictionary]:
	return definition.get_passive_rules(upgraded)


func get_effective_cost(state: CombatState = null) -> int:
	if definition.is_x_cost:
		return state.energy if state != null else 0
	if free_this_turn:
		return 0
	if state != null and state.player != null:
		# 腐化状态：所有技能牌耗能变为 0
		if definition.type == "skill" and state.player.get_status("corruption") > 0:
			return 0
		# 下一张攻击牌免费（如无情猛攻）
		if definition.type == "attack" and state.player.get_status("next_attack_free") > 0:
			return 0

	var cost_val: int = get_base_cost() + temp_cost_modifier
	if state != null and not definition.cost_modifiers.is_empty():
		for mod in definition.cost_modifiers:
			var src: String = str(mod.get("source", ""))
			var per_unit: int = int(mod.get("per_unit", -1))
			match src:
				"attacks_played_this_turn":
					cost_val += state.attacks_played_this_turn * per_unit
				"exhaust_pile_count":
					cost_val += state.exhaust_pile.size() * per_unit
				"hp_loss_count_combat":
					cost_val += state.hp_loss_count_combat * per_unit
	return maxi(0, cost_val)


func upgrade_in_combat() -> void:
	if not upgraded:
		upgraded = true
		# 若该牌尚未配置纯数据 upgrade 覆写，兜底给予基础伤害成长
		if not definition.has_upgrade() and definition.type == "attack":
			bonus_damage += 3
