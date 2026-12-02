class_name EnemyDefinition
extends RefCounted

## 敌人静态配置定义（数据驱动，支持多招式与确定性行动序列）。
var id: String = ""
var name: String = ""
var max_hp: int = 50
var portrait_path: String = ""
var description: String = ""
var moves_by_id: Dictionary = {}
var pattern_opening: Array[String] = []
var pattern_loop: Array[String] = []


static func from_dict(raw: Dictionary) -> EnemyDefinition:
	var def := EnemyDefinition.new()
	def.id = str(raw.get("id", ""))
	def.name = str(raw.get("name", ""))
	def.max_hp = int(raw.get("max_hp", 50))
	def.portrait_path = str(raw.get("portrait_path", ""))
	def.description = str(raw.get("description", ""))

	var raw_moves: Variant = raw.get("moves", [])
	if raw_moves is Array:
		for m in raw_moves:
			if m is Dictionary:
				var mid: String = str(m.get("id", ""))
				if not mid.is_empty():
					def.moves_by_id[mid] = m.duplicate(true)

	var raw_opening: Variant = raw.get("pattern_opening", [])
	if raw_opening is Array:
		for mid in raw_opening:
			def.pattern_opening.append(str(mid))

	var raw_loop: Variant = raw.get("pattern_loop", [])
	if raw_loop is Array:
		for mid in raw_loop:
			def.pattern_loop.append(str(mid))

	return def


func get_move(move_id: String) -> Dictionary:
	if moves_by_id.has(move_id):
		return (moves_by_id[move_id] as Dictionary).duplicate(true)
	return {}
