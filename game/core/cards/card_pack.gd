class_name CardPack
extends RefCounted

## 可独立插拔的卡牌包插件（支持内置包、本地 JSON 文件、云端下发 JSON 与 AI 动态生成单卡/卡包）。
## 每张卡牌数据完全自包含，卡牌与卡牌之间零硬编码依赖；卡包还可自带独立机制标签与 VFX 预设。
var pack_id: String = ""
var name: String = ""
var version: String = "1.0.0"
var author: String = "core"
var source: String = "builtin" # builtin | local_file | cloud_json | ai_generated | runtime_plugin
var enabled: bool = true
var description: String = ""

var tags: Array[Dictionary] = []
var tag_compatibility: Dictionary = {}
var vfx_presets: Dictionary = {}
var cards: Array[CardDefinition] = []


static func from_dict(raw: Dictionary, fallback_pack_id: String = "custom_pack", p_source: String = "cloud_json") -> CardPack:
	var pack := CardPack.new()
	pack.pack_id = str(raw.get("pack_id", fallback_pack_id))
	if pack.pack_id.is_empty():
		pack.pack_id = fallback_pack_id
	pack.name = str(raw.get("name", pack.pack_id))
	pack.version = str(raw.get("version", str(raw.get("schema_version", "1.0.0"))))
	pack.author = str(raw.get("author", "core"))
	pack.source = str(raw.get("source", p_source))
	pack.enabled = bool(raw.get("enabled", true))
	pack.description = str(raw.get("description", ""))

	var raw_tags: Variant = raw.get("tags", [])
	if raw_tags is Array:
		for t in raw_tags:
			if t is Dictionary:
				pack.tags.append((t as Dictionary).duplicate(true))

	var raw_compat: Variant = raw.get("compatibility", {})
	if raw_compat is Dictionary:
		pack.tag_compatibility = (raw_compat as Dictionary).duplicate(true)

	var raw_vfx: Variant = raw.get("vfx_presets", {})
	if raw_vfx is Dictionary:
		pack.vfx_presets = (raw_vfx as Dictionary).duplicate(true)

	var raw_cards: Variant = raw.get("cards", [])
	if raw_cards is Array:
		for item in raw_cards:
			if item is Dictionary:
				var def: CardDefinition = CardDefinition.from_dict(item)
				if not def.id.is_empty():
					if def.pack_id.is_empty():
						def.pack_id = pack.pack_id
					pack.cards.append(def)
	return pack


static func from_json_string(json_text: String, fallback_pack_id: String = "cloud_pack", p_source: String = "cloud_json") -> CardPack:
	var json := JSON.new()
	if json.parse(json_text) != OK or not (json.data is Dictionary):
		return null
	return from_dict(json.data as Dictionary, fallback_pack_id, p_source)


static func from_json_file(path: String, fallback_pack_id: String = "", p_source: String = "local_file") -> CardPack:
	if not FileAccess.file_exists(path):
		return null
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var text: String = file.get_as_text()
	file.close()
	var pid: String = fallback_pack_id if not fallback_pack_id.is_empty() else path.get_file().get_basename()
	return from_json_string(text, pid, p_source)


func to_summary_dict() -> Dictionary:
	return {
		"pack_id": pack_id,
		"name": name,
		"version": version,
		"author": author,
		"source": source,
		"enabled": enabled,
		"card_count": cards.size(),
		"tag_count": tags.size(),
		"vfx_count": vfx_presets.size()
	}
