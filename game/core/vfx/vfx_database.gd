class_name VfxDatabase
extends RefCounted

## 纯数据 VFX 特效预设仓库：加载 game/data/vfx_presets.json 并提供无头 CI 全量校验。
## 特效预设完全独立于卡牌，可被任意卡牌按 ID 配置复用。

const VALID_PRIMITIVES: Array[String] = [
	"ground_quake",
	"meteor_slam",
	"fire_pillar",
	"demonic_sigil",
	"cyclone_blades",
	"lightning_strike",
	"shockwave_ring",
	"slash_flurry",
	"flame_ring",
	"fortress_dome",
	"blood_vortex",
	"ember_nova",
	"card_shatter",
	"card_morph"
]

const VALID_ANCHORS: Array[String] = [
	"self",
	"self_feet",
	"target",
	"target_feet",
	"arena",
	"card"
]

var _presets_by_id: Dictionary = {}
var _preset_order: Array[String] = []


func load_default_data() -> bool:
	return load_from_json("res://data/vfx_presets.json")


func load_from_json(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed
	var raw_presets: Variant = data.get("presets", [])
	if not (raw_presets is Array):
		return false

	_presets_by_id.clear()
	_preset_order.clear()
	for item in raw_presets:
		if item is Dictionary:
			var pid: String = str(item.get("id", ""))
			if not pid.is_empty():
				if not _presets_by_id.has(pid):
					_preset_order.append(pid)
				_presets_by_id[pid] = item.duplicate(true)
	return not _presets_by_id.is_empty()


func has_preset(preset_id: String) -> bool:
	return _presets_by_id.has(preset_id)


func register_preset(preset_id: String, preset_dict: Dictionary) -> void:
	## 支持插件式卡牌包运行时热注册自定义特效预设
	if preset_id.is_empty():
		return
	var copy_dict: Dictionary = preset_dict.duplicate(true)
	copy_dict["id"] = preset_id
	if not _presets_by_id.has(preset_id):
		_preset_order.append(preset_id)
	_presets_by_id[preset_id] = copy_dict


func unregister_preset(preset_id: String) -> void:
	if _presets_by_id.has(preset_id):
		_presets_by_id.erase(preset_id)
		_preset_order.erase(preset_id)


func get_preset(preset_id: String) -> Dictionary:
	if _presets_by_id.has(preset_id):
		return _presets_by_id[preset_id]
	return {}


func get_all_preset_ids() -> Array[String]:
	return _preset_order.duplicate()


func validate_all() -> Array[String]:
	var errors: Array[String] = []
	if _presets_by_id.is_empty():
		errors.append("VFX 预设仓库为空")
		return errors

	for pid in _preset_order:
		var preset: Dictionary = _presets_by_id[pid]
		var layers: Variant = preset.get("layers", [])
		if not (layers is Array) or (layers as Array).is_empty():
			errors.append("VFX 预设 %s 缺少有效的 layers 数组" % pid)
			continue
		for idx in range((layers as Array).size()):
			var layer: Variant = (layers as Array)[idx]
			if not (layer is Dictionary):
				errors.append("VFX 预设 %s 第 %d 层不是字典" % [pid, idx])
				continue
			var prim: String = str((layer as Dictionary).get("primitive", ""))
			if not VALID_PRIMITIVES.has(prim):
				errors.append("VFX 预设 %s 第 %d 层存在未知原语: %s" % [pid, idx, prim])
			var anchor: String = str((layer as Dictionary).get("anchor", "target"))
			if not VALID_ANCHORS.has(anchor):
				errors.append("VFX 预设 %s 第 %d 层存在非法锚点: %s" % [pid, idx, anchor])
			var dur: float = float((layer as Dictionary).get("duration", 0.0))
			if dur <= 0.0:
				errors.append("VFX 预设 %s 第 %d 层 duration 必须大于 0" % [pid, idx])
			if (layer as Dictionary).has("color") and not Color.html_is_valid(str((layer as Dictionary)["color"])):
				errors.append("VFX 预设 %s 第 %d 层 color 非法: %s" % [pid, idx, str((layer as Dictionary)["color"])])
			if (layer as Dictionary).has("accent_color") and not Color.html_is_valid(str((layer as Dictionary)["accent_color"])):
				errors.append("VFX 预设 %s 第 %d 层 accent_color 非法: %s" % [pid, idx, str((layer as Dictionary)["accent_color"])])
	return errors
