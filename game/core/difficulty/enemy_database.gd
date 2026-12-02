class_name EnemyDatabase
extends RefCounted

## 敌人配置仓库与数据校验器。
var _enemies_by_id: Dictionary = {}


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
	var raw_enemies: Variant = data.get("enemies", [])
	if not (raw_enemies is Array):
		return false
	for item in raw_enemies:
		if item is Dictionary:
			var def: EnemyDefinition = EnemyDefinition.from_dict(item)
			if not def.id.is_empty():
				_enemies_by_id[def.id] = def
	return not _enemies_by_id.is_empty()


func get_enemy(enemy_id: String) -> EnemyDefinition:
	if _enemies_by_id.has(enemy_id):
		return _enemies_by_id[enemy_id]
	return null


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
	return errors
