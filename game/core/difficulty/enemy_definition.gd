class_name EnemyDefinition
extends RefCounted

## 敌人静态配置定义（纯数据驱动，支持多招式、官方严格循环、开局特性与多形态 Boss 进化）。
var id: String = ""
var name: String = ""
var tier: String = "normal" # normal | elite | boss
var max_hp: int = 50
var portrait_path: String = ""
var description: String = ""
var strict_cycle: bool = true
var innate_statuses: Dictionary = {}
var moves_by_id: Dictionary = {}
var pattern_opening: Array[String] = []
var pattern_loop: Array[String] = []
var respawn_phases: Array[Dictionary] = []
var split_on_death: Array[String] = []


static func from_dict(raw: Dictionary) -> EnemyDefinition:
	var def := EnemyDefinition.new()
	def.id = str(raw.get("id", ""))
	def.name = str(raw.get("name", ""))
	def.tier = str(raw.get("tier", "normal"))
	def.max_hp = int(raw.get("max_hp", 50))
	def.portrait_path = str(raw.get("portrait_path", ""))
	def.description = str(raw.get("description", ""))
	def.strict_cycle = bool(raw.get("strict_cycle", true))

	var raw_innate: Variant = raw.get("innate_statuses", {})
	if raw_innate is Dictionary:
		def.innate_statuses = (raw_innate as Dictionary).duplicate(true)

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

	var raw_phases: Variant = raw.get("respawn_phases", [])
	if raw_phases is Array:
		for ph in raw_phases:
			if ph is Dictionary:
				def.respawn_phases.append((ph as Dictionary).duplicate(true))

	var raw_split: Variant = raw.get("split_on_death", [])
	if raw_split is Array:
		for sid in raw_split:
			var s_str: String = str(sid)
			if not s_str.is_empty():
				def.split_on_death.append(s_str)

	return def


func get_move(move_id: String) -> Dictionary:
	if moves_by_id.has(move_id):
		return (moves_by_id[move_id] as Dictionary).duplicate(true)
	return {}
