class_name CardDefinition
extends RefCounted

## 卡牌只读静态定义（无职业硬编码，纯标签与原子效果数据驱动）。
var id: String = ""
var name: String = ""
var type: String = "attack" # attack | skill | power
var cost: int = 1
var target: String = "enemy" # enemy | self
var exhaust_self: bool = false
var art_path: String = ""
var mechanic_tags: Array[String] = []
var keywords: Array[String] = []
var description_template: String = ""
var effects: Array[Dictionary] = []


static func from_dict(raw: Dictionary) -> CardDefinition:
	var def := CardDefinition.new()
	def.id = str(raw.get("id", ""))
	def.name = str(raw.get("name", ""))
	def.type = str(raw.get("type", "attack"))
	def.cost = int(raw.get("cost", 1))
	def.target = str(raw.get("target", "enemy"))
	def.exhaust_self = bool(raw.get("exhaust_self", false))
	def.art_path = str(raw.get("art_path", ""))
	def.description_template = str(raw.get("description_template", ""))

	var raw_tags: Variant = raw.get("mechanic_tags", [])
	if raw_tags is Array:
		for t in raw_tags:
			def.mechanic_tags.append(str(t))

	var raw_kw: Variant = raw.get("keywords", [])
	if raw_kw is Array:
		for k in raw_kw:
			def.keywords.append(str(k))

	var raw_effects: Variant = raw.get("effects", [])
	if raw_effects is Array:
		for e in raw_effects:
			if e is Dictionary:
				def.effects.append(e.duplicate(true))
	return def


func get_base_damage() -> int:
	for eff in effects:
		if str(eff.get("type", "")) == "damage":
			return int(eff.get("amount", 0))
	return 0


func get_base_block() -> int:
	for eff in effects:
		if str(eff.get("type", "")) == "block":
			return int(eff.get("amount", 0))
	return 0


func has_tag(tag_id: String) -> bool:
	return mechanic_tags.has(tag_id)
