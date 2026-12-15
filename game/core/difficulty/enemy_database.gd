class_name EnemyDatabase
extends RefCounted

## 敌人、全量三幕四版官方遭遇与 5 级难度配置仓库 + 数据校验器。
var _enemies_by_id: Dictionary = {}
var _encounters: Array[Dictionary] = []
var _acts: Array[Dictionary] = []
var _act_encounters: Array[Dictionary] = []
var _difficulty_levels: Array[Dictionary] = []


func load_default_data() -> bool:
	var ok: bool = load_from_json("res://data/enemies_starter.json")
	if not ok:
		return false
	if FileAccess.file_exists("res://data/enemies_sts2_full.json"):
		merge_from_json("res://data/enemies_sts2_full.json")
	return true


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
	_acts.clear()
	_act_encounters.clear()
	_difficulty_levels.clear()

	var raw_diffs: Variant = data.get("difficulty_levels", [])
	if raw_diffs is Array:
		for d in raw_diffs:
			if d is Dictionary:
				_difficulty_levels.append((d as Dictionary).duplicate(true))
	if _difficulty_levels.is_empty():
		_difficulty_levels = [
			{"level": 1, "name": "轻松", "hp_mult": 0.70, "atk_mult": 0.70, "desc": "敌血 70% · 敌攻 70%"},
			{"level": 2, "name": "进阶", "hp_mult": 0.85, "atk_mult": 0.85, "desc": "敌血 85% · 敌攻 85%"},
			{"level": 3, "name": "标准", "hp_mult": 1.00, "atk_mult": 1.00, "desc": "敌血 100% · 敌攻 100%"},
			{"level": 4, "name": "精英", "hp_mult": 1.08, "atk_mult": 1.08, "desc": "敌血 108% · 敌攻 108%"},
			{"level": 5, "name": "进阶10", "hp_mult": 1.15, "atk_mult": 1.15, "desc": "敌血 115% · 敌攻 115%"}
		]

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


func merge_from_json(path: String) -> bool:
	## 合并加载扩展怪物包与三幕四版官方遭遇库（若怪物 ID 已在 starter 精调库存在，保留精调版）
	if not FileAccess.file_exists(path):
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var text: String = file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return false
	var data: Dictionary = json.data

	var raw_acts: Variant = data.get("acts", [])
	if raw_acts is Array:
		for a in raw_acts:
			if a is Dictionary:
				_acts.append((a as Dictionary).duplicate(true))

	var raw_enemies: Variant = data.get("enemies", [])
	if raw_enemies is Array:
		for item in raw_enemies:
			if item is Dictionary:
				var def: EnemyDefinition = EnemyDefinition.from_dict(item)
				if not def.id.is_empty() and not _enemies_by_id.has(def.id):
					_enemies_by_id[def.id] = def

	var raw_act_encs: Variant = data.get("act_encounters", [])
	if raw_act_encs is Array:
		for enc in raw_act_encs:
			if enc is Dictionary:
				_act_encounters.append((enc as Dictionary).duplicate(true))
	return true


func get_enemy(enemy_id: String) -> EnemyDefinition:
	if _enemies_by_id.has(enemy_id):
		return _enemies_by_id[enemy_id]
	return null


func get_all_enemies() -> Array[EnemyDefinition]:
	var out: Array[EnemyDefinition] = []
	for eid in _enemies_by_id.keys():
		out.append(_enemies_by_id[eid])
	return out


func get_acts() -> Array[Dictionary]:
	return _acts.duplicate(true)


func get_act_info(act_id: String) -> Dictionary:
	for a in _acts:
		if str(a.get("id", "")) == act_id:
			return a.duplicate(true)
	return {"id": act_id, "act_num": 1, "name": "未知区域", "theme_color": "#eab308", "desc": ""}


func get_act_encounters(act_id: String = "", tier_filter: String = "", weak_filter: int = -1) -> Array[Dictionary]:
	## weak_filter: -1=全部, 0=仅非弱池强怪, 1=仅弱池怪
	var out: Array[Dictionary] = []
	for enc in _act_encounters:
		if not act_id.is_empty() and str(enc.get("act", "")) != act_id:
			continue
		if not tier_filter.is_empty() and str(enc.get("tier", "")) != tier_filter:
			continue
		if weak_filter == 1 and not bool(enc.get("is_weak", false)):
			continue
		if weak_filter == 0 and bool(enc.get("is_weak", false)):
			continue
		out.append(enc.duplicate(true))
	return out


func get_encounters() -> Array[Dictionary]:
	return _encounters.duplicate(true)


func get_difficulty_levels() -> Array[Dictionary]:
	return _difficulty_levels.duplicate(true)


func get_difficulty_config(level: int) -> Dictionary:
	for d in _difficulty_levels:
		if int(d.get("level", 3)) == level:
			return d.duplicate(true)
	return {"level": 3, "name": "标准", "hp_mult": 1.0, "atk_mult": 1.0, "desc": "敌血 100% · 敌攻 100%"}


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
	for aenc in _act_encounters:
		var raw_aids: Variant = aenc.get("enemy_ids", [])
		if not (raw_aids is Array) or (raw_aids as Array).is_empty():
			errors.append("分幕遭遇 %s 缺少 enemy_ids" % str(aenc.get("id", "")))
		else:
			for eid in raw_aids:
				if not _enemies_by_id.has(str(eid)):
					errors.append("分幕遭遇 %s 引用了不存在的敌人: %s" % [str(aenc.get("id", "")), str(eid)])
	return errors
