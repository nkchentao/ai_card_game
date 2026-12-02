class_name CardInstance
extends RefCounted

## 战斗内单张卡牌运行时实例（为后续临时降费、升级与附魔预留字段）。
var uid: int = 0
var definition: CardDefinition = null
var temp_cost_modifier: int = 0


func _init(p_uid: int, p_definition: CardDefinition) -> void:
	uid = p_uid
	definition = p_definition


func get_effective_cost() -> int:
	return maxi(0, definition.cost + temp_cost_modifier)
