class_name CardDatabase
extends RefCounted

## 千卡数据仓库与机制标签注册表，支持多 JSON 卡表加载与 CI 全量结构校验。
const VALID_CARD_TYPES: Array[String] = ["attack", "skill", "power", "status"]
const VALID_TARGETS: Array[String] = ["enemy", "all_enemies", "random_enemy", "self"]
const VALID_EFFECT_TYPES: Array[String] = [
	"damage",
	"block",
	"apply_status",
	"multiply_status",
	"lose_hp",
	"heal_hp",
	"gain_max_hp",
	"gain_energy",
	"draw",
	"draw_until_non_attack",
	"exhaust_hand",
	"exhaust_hand_and_draw",
	"play_top_draw",
	"add_copy_to_pile",
	"generate_random_card",
	"transform_hand_cards",
	"move_discard_to_top_draw",
	"move_discard_random_to_hand",
	"upgrade_hand",
	"modify_self_bonus_damage",
	"register_rule",
	"conditional",
	"play_random_hand_attack",
	"play_self_from_exhaust",
	"play_triggered_card",
	"repeat_triggered_card"
]

var _cards_by_id: Dictionary = {}
var _card_order: Array[String] = []
var _tags_by_id: Dictionary = {}
var _compatibility: Dictionary = {}


func load_default_data() -> bool:
	var tags_ok: bool = load_tags_from_json("res://data/mechanic_tags.json")
	var main_ok: bool = false
	if FileAccess.file_exists("res://data/cards_ironclad.json"):
		main_ok = load_cards_from_json("res://data/cards_ironclad.json")
	elif FileAccess.file_exists("res://data/cards_starter.json"):
		main_ok = load_cards_from_json("res://data/cards_starter.json")
	if FileAccess.file_exists("res://data/cards_tokens.json"):
		load_cards_from_json("res://data/cards_tokens.json")
	return tags_ok and main_ok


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


func get_all_cards(include_tokens: bool = false) -> Array[CardDefinition]:
	var result: Array[CardDefinition] = []
	for cid in _card_order:
		var def: CardDefinition = _cards_by_id[cid]
		if not include_tokens and def.rarity == "token":
			continue
		result.append(def)
	return result


func get_cards_by_type(card_type: String, include_tokens: bool = false) -> Array[CardDefinition]:
	var result: Array[CardDefinition] = []
	for def in get_all_cards(include_tokens):
		if def.type == card_type:
			result.append(def)
	return result


func get_all_tag_ids() -> Array[String]:
	var out: Array[String] = []
	for k in _tags_by_id.keys():
		out.append(str(k))
	return out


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


func validate_all(vfx_db: VfxDatabase = null) -> Array[String]:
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
		if not def.is_x_cost and def.cost < 0:
			errors.append("卡牌 %s 非 X 费牌费用不能为负" % cid)
		if vfx_db != null and not def.vfx_preset.is_empty() and not vfx_db.has_preset(def.vfx_preset):
			errors.append("卡牌 %s 引用了未注册特效预设: %s" % [cid, def.vfx_preset])
		if def.mechanic_tags.is_empty():
			errors.append("卡牌 %s 未配置任何机制标签" % cid)
		for tag_id in def.mechanic_tags:
			if not _tags_by_id.has(tag_id):
				errors.append("卡牌 %s 引用了未注册机制标签: %s" % [cid, tag_id])
		if not def.unplayable and def.effects.is_empty() and def.passive_rules.is_empty():
			errors.append("卡牌 %s 没有任何原子效果或被动规则" % cid)
		_validate_action_list(cid, def.effects, errors)
		for pr in def.passive_rules:
			_validate_action_list(cid, pr.get("actions", []), errors)
		if def.has_upgrade():
			if def.upgrade.has("effects"):
				_validate_action_list(cid + "+", def.upgrade["effects"], errors)
			if def.upgrade.has("passive_rules") and def.upgrade["passive_rules"] is Array:
				for upr in def.upgrade["passive_rules"]:
					if upr is Dictionary:
						_validate_action_list(cid + "+", (upr as Dictionary).get("actions", []), errors)
	return errors


func _validate_action_list(cid: String, actions: Variant, errors: Array[String]) -> void:
	if not (actions is Array):
		return
	for eff in actions:
		if not (eff is Dictionary):
			errors.append("卡牌 %s 存在非字典效果项" % cid)
			continue
		var etype: String = str(eff.get("type", ""))
		if not VALID_EFFECT_TYPES.has(etype):
			errors.append("卡牌 %s 包含不支持的原子动作: %s" % [cid, etype])
		if etype == "register_rule":
			_validate_action_list(cid, eff.get("actions", []), errors)
		elif etype == "conditional":
			_validate_action_list(cid, eff.get("then_actions", []), errors)
			_validate_action_list(cid, eff.get("else_actions", []), errors)
		elif etype == "damage":
			_validate_action_list(cid, eff.get("on_kill_actions", []), errors)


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
