class_name UnitState
extends RefCounted

## 战斗单位权威状态（玩家与敌人复用同一通用状态容器）。
var id: String = ""
var name: String = ""
var is_player: bool = false
var max_hp: int = 80
var hp: int = 80
var block: int = 0
## 通用状态表：strength, vulnerable, weak, plating, barricade, cruelty, corruption,
## colossus, unmovable, no_draw, temp_strength, enemy_temp_strength_down, next_attack_free, tank_vuln, rupture 等
var statuses: Dictionary = {}
var current_intent: Dictionary = {}
var enemy_action_index: int = 0
var portrait_path: String = ""


func is_alive() -> bool:
	return hp > 0


func get_status(status_id: String) -> int:
	return int(statuses.get(status_id, 0))


func add_status(status_id: String, delta: int) -> int:
	var new_val: int = get_status(status_id) + delta
	if status_id in ["vulnerable", "weak", "plating", "barricade", "corruption", "unmovable", "colossus", "no_draw", "next_attack_free", "cruelty", "tank_vuln", "rupture"]:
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
	## 回合结束通用状态衰减与单回合 Buff 清理
	var changed: Dictionary = {}

	# 易伤 / 虚弱每回合 -1
	for sid in ["vulnerable", "weak"]:
		if get_status(sid) > 0:
			changed[sid] = add_status(sid, -1)

	# 临时力量（如预备打击）回合结束扣除
	var tmp_str: int = get_status("temp_strength")
	if tmp_str != 0:
		set_status("temp_strength", 0)
		changed["strength"] = add_status("strength", -tmp_str)

	# 敌人本回合失去力量（如凌虐）在敌人回合结束恢复
	var tmp_down: int = get_status("enemy_temp_strength_down")
	if tmp_down != 0:
		set_status("enemy_temp_strength_down", 0)
		changed["strength"] = add_status("strength", tmp_down)

	# 玩家行动阶段结束即清空的状态（colossus 需覆盖敌人回合，改为下回合开始清空）
	for one_turn in ["no_draw", "next_attack_free"]:
		if get_status(one_turn) > 0:
			set_status(one_turn, 0)
			changed[one_turn] = 0

	return changed
