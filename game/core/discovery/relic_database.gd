class_name RelicDatabase
extends RefCounted

## 纯数据初始宝物（遗物）仓库：
## 为全部 12 位涌现英雄提供纯 JSON 配置的专属初始宝物，驱动开局启动体验与战后续航。

const DEFAULT_PATH: String = "res://data/starter_relics.json"
const MODE2_PATH: String = "res://data/starter_relics_mode2.json"

var _relics_by_id: Dictionary = {}      # relic_id -> Dictionary
var _relics_by_role_id: Dictionary = {} # role_id -> Dictionary
var _ordered_relics: Array[Dictionary] = []


func load_default_data() -> bool:
	return load_from_json(DEFAULT_PATH)


func load_from_json(path: String) -> bool:
	_relics_by_id.clear()
	_relics_by_role_id.clear()
	_ordered_relics.clear()
	if not FileAccess.file_exists(path):
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var raw_txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw_txt)
	if not (parsed is Dictionary):
		return false
	var list: Variant = (parsed as Dictionary).get("relics", [])
	if not (list is Array):
		return false
	for item in list:
		if not (item is Dictionary):
			continue
		var d: Dictionary = (item as Dictionary).duplicate(true)
		var rid: String = str(d.get("id", ""))
		var role_id: String = str(d.get("role_id", ""))
		if rid.is_empty():
			continue
		_relics_by_id[rid] = d
		if not role_id.is_empty():
			_relics_by_role_id[role_id] = d
		_ordered_relics.append(d)
	return not _ordered_relics.is_empty()


func get_relic(relic_id: String) -> Dictionary:
	if _relics_by_id.has(relic_id):
		return (_relics_by_id[relic_id] as Dictionary).duplicate(true)
	return {}


func get_relic_for_role(role_id: String) -> Dictionary:
	if _relics_by_role_id.has(role_id):
		return (_relics_by_role_id[role_id] as Dictionary).duplicate(true)
	return {}


func get_all_relics() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in _ordered_relics:
		out.append(r.duplicate(true))
	return out


func validate_all(expected_role_ids: Array[String] = []) -> Array[String]:
	var errs: Array[String] = []
	if _ordered_relics.is_empty():
		errs.append("starter_relics.json 未加载到任何初始宝物")
		return errs
	for r in _ordered_relics:
		var rid: String = str(r.get("id", ""))
		if str(r.get("name", "")).is_empty():
			errs.append("宝物 %s 缺少 name" % rid)
		if str(r.get("description", "")).is_empty():
			errs.append("宝物 %s 缺少 description" % rid)
		var effs: Variant = r.get("effects", {})
		if not (effs is Dictionary) or (effs as Dictionary).is_empty():
			errs.append("宝物 %s 缺少 effects 声明" % rid)
	for role_id in expected_role_ids:
		if not _relics_by_role_id.has(role_id):
			errs.append("英雄角色 %s 缺少对应的初始宝物配置" % role_id)
	return errs
