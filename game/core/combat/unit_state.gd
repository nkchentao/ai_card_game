class_name UnitState
extends RefCounted

## 战斗单位权威状态（玩家与敌人复用同一数据模型）。
var id: String = ""
var name: String = ""
var is_player: bool = false
var max_hp: int = 80
var hp: int = 80
var block: int = 0
var statuses: Dictionary = {} # {"strength": int, "vulnerable": int, "rupture": int}
var current_intent: Dictionary = {}
var enemy_action_index: int = 0
var portrait_path: String = ""


func is_alive() -> bool:
	return hp > 0


func get_status(status_id: String) -> int:
	return int(statuses.get(status_id, 0))


func add_status(status_id: String, delta: int) -> int:
	var new_val: int = get_status(status_id) + delta
	if status_id == "vulnerable":
		new_val = maxi(0, new_val)
	if new_val == 0:
		statuses.erase(status_id)
	else:
		statuses[status_id] = new_val
	return new_val


func set_status(status_id: String, value: int) -> int:
	if value == 0:
		statuses.erase(status_id)
		return 0
	statuses[status_id] = value
	return value


func decrement_end_of_turn_statuses() -> Dictionary:
	## 回合结束衰减临时负面状态（Phase 1：易伤 -1），返回发生变化的状态表
	var changed: Dictionary = {}
	var vuln: int = get_status("vulnerable")
	if vuln > 0:
		var next_vuln: int = add_status("vulnerable", -1)
		changed["vulnerable"] = next_vuln
	return changed
