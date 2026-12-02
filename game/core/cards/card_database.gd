class_name CardDatabase
extends RefCounted

## 千卡数据仓库与机制标签注册表，提供纯数据加载与 CI 级完整性校验。
const VALID_CARD_TYPES: Array[String] = ["attack", "skill", "power"]
const VALID_TARGETS: Array[String] = ["enemy", "self"]
const VALID_EFFECT_TYPES: Array[String] = [
	"damage",
	"block",
	"apply_status",
	"lose_hp",
	"gain_energy",
	"draw",
	"exhaust_hand_and_draw",
	"multiply_status"
]

var _cards_by_id: Dictionary = {}
var _card_order: Array[String] = []
var _tags_by_id: Dictionary = {}
var _compatibility: Dictionary = {}


func load_default_data() -> bool:
	var tags_ok: bool = load_tags_from_json("res://data/mechanic_tags.json")
	var cards_ok: bool = load_cards_from_json("res://data/cards_starter.json")
	return tags_ok and cards_ok


func load_tags_from_json(path: String) -> bool:
	var parsed: Variant = _read_json_file(path)
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed
	_tags_by_id.clear()
	_compatibility.clear()

	var raw_tags: Variant = data.get("tags", [])
	if raw_tags is Array:
		for item in raw_tags:
			if item is Dictionary:
				var tid: String = str(item.get("id", ""))
				if not tid.is_empty():
					_tags_by_id[tid] = item.duplicate(true)

	var raw_compat: Variant = data.get("compatibility", {})
	if raw_compat is Dictionary:
		_compatibility = raw_compat.duplicate(true)
	return not _tags_by_id.is_empty()


func load_cards_from_json(path: String) -> bool:
	var parsed: Variant = _read_json_file(path)
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed
	var raw_cards: Variant = data.get("cards", [])
	if not (raw_cards is Array):
		return false

	for item in raw_cards:
		if item is Dictionary:
			var def: CardDefinition = CardDefinition.from_dict(item)
			if not def.id.is_empty():
				if not _cards_by_id.has(def.id):
					_card_order.append(def.id)
				_cards_by_id[def.id] = def
	return not _cards_by_id.is_empty()


func get_card(card_id: String) -> CardDefinition:
	if _cards_by_id.has(card_id):
		return _cards_by_id[card_id]
	return null


func get_all_cards() -> Array[CardDefinition]:
	var result: Array[CardDefinition] = []
	for cid in _card_order:
		result.append(_cards_by_id[cid])
	return result


func get_tag_info(tag_id: String) -> Dictionary:
	if _tags_by_id.has(tag_id):
		return _tags_by_id[tag_id]
	return {"id": tag_id, "name": tag_id, "color": "#9aa4b2", "description": ""}


func get_tag_name(tag_id: String) -> String:
	return str(get_tag_info(tag_id).get("name", tag_id))


func get_compatible_tags(tag_id: String) -> Array[String]:
	var result: Array[String] = []
	if _compatibility.has(tag_id) and _compatibility[tag_id] is Array:
		for t in _compatibility[tag_id]:
			result.append(str(t))
	return result


func validate_all() -> Array[String]:
	var errors: Array[String] = []
	if _tags_by_id.is_empty():
		errors.append("机制标签注册表为空")
	if _cards_by_id.is_empty():
		errors.append("卡牌仓库为空")

	for cid in _card_order:
		var def: CardDefinition = _cards_by_id[cid]
		if def.name.is_empty():
			errors.append("卡牌 %s 缺少名称" % cid)
		if not VALID_CARD_TYPES.has(def.type):
			errors.append("卡牌 %s 存在非法类型: %s" % [cid, def.type])
		if not VALID_TARGETS.has(def.target):
			errors.append("卡牌 %s 存在非法目标: %s" % [cid, def.target])
		if def.cost < 0:
			errors.append("卡牌 %s 费用不能为负" % cid)
		if def.mechanic_tags.is_empty():
			errors.append("卡牌 %s 未配置任何机制标签" % cid)
		for tag_id in def.mechanic_tags:
			if not _tags_by_id.has(tag_id):
				errors.append("卡牌 %s 引用了未注册机制标签: %s" % [cid, tag_id])
		if def.effects.is_empty():
			errors.append("卡牌 %s 没有任何原子效果" % cid)
		for eff in def.effects:
			var etype: String = str(eff.get("type", ""))
			if not VALID_EFFECT_TYPES.has(etype):
				errors.append("卡牌 %s 包含不支持的原子效果: %s" % [cid, etype])
	return errors


func _read_json_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var text: String = file.get_as_text()
	file.close()
	var json := JSON.new()
	var err: int = json.parse(text)
	if err != OK:
		return null
	return json.data
