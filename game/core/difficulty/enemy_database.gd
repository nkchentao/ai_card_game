class_name EnemyDatabase
extends RefCounted

## 敌人与 5 关官方连战遭遇配置仓库 + 数据校验器。
var _enemies_by_id: Dictionary = {}
var _encounters: Array[Dictionary] = []


func load_default_data() -> bool:
	return load_from_json("res://data/enemies_starter.json")


func load_from_json(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var text: String = file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		return false
	if not (json.data is Dictionary):
		return false
	var data: Dictionary = json.data
	_enemies_by_id.clear()
	_encounters.clear()

	var raw_enemies: Variant = data.get("enemies", [])
	if not (raw_enemies is Array):
		return false
	for item in raw_enemies:
		if item is Dictionary:
			var def: EnemyDefinition = EnemyDefinition.from_dict(item)
			if not def.id.is_empty():
				_enemies_by_id[def.id] = def

	var raw_encs: Variant = data.get("encounters", [])
	if raw_encs is Array:
		for enc in raw_encs:
			if enc is Dictionary:
				_encounters.append((enc as Dictionary).duplicate(true))

	return not _enemies_by_id.is_empty()


func get_enemy(enemy_id: String) -> EnemyDefinition:
	if _enemies_by_id.has(enemy_id):
		return _enemies_by_id[enemy_id]
	return null


func get_encounters() -> Array[Dictionary]:
	return _encounters.duplicate(true)


func get_encounter_by_index(idx: int) -> Dictionary:
	if idx >= 0 and idx < _encounters.size():
		return _encounters[idx].duplicate(true)
	return {}


func get_encounter_enemy_ids(idx: int) -> Array[String]:
	var out: Array[String] = []
	var enc: Dictionary = get_encounter_by_index(idx)
	var raw_ids: Variant = enc.get("enemy_ids", [])
	if raw_ids is Array:
		for eid in raw_ids:
			out.append(str(eid))
	return out


func validate_all() -> Array[String]:
	var errors: Array[String] = []
	if _enemies_by_id.is_empty():
		errors.append("敌人配置仓库为空")
	for eid in _enemies_by_id.keys():
		var def: EnemyDefinition = _enemies_by_id[eid]
		if def.max_hp <= 0:
			errors.append("敌人 %s 生命值必须大于 0" % eid)
		if def.moves_by_id.is_empty():
			errors.append("敌人 %s 未配置任何行动招式" % eid)
		for mid in def.pattern_opening:
			if not def.moves_by_id.has(mid):
				errors.append("敌人 %s 开场序列引用了不存在的招式: %s" % [eid, mid])
		for mid in def.pattern_loop:
			if not def.moves_by_id.has(mid):
				errors.append("敌人 %s 循环序列引用了不存在的招式: %s" % [eid, mid])
		for ph in def.respawn_phases:
			for mid in ph.get("pattern_loop", []):
				if not def.moves_by_id.has(str(mid)):
					errors.append("敌人 %s 复活阶段引用了不存在的招式: %s" % [eid, str(mid)])
	for enc in _encounters:
		var raw_ids: Variant = enc.get("enemy_ids", [])
		if not (raw_ids is Array) or (raw_ids as Array).is_empty():
			errors.append("遭遇 %s 缺少 enemy_ids" % str(enc.get("id", "")))
		else:
			for eid in raw_ids:
				if not _enemies_by_id.has(str(eid)):
					errors.append("遭遇 %s 引用了不存在的敌人: %s" % [str(enc.get("id", "")), str(eid)])
	return errors
