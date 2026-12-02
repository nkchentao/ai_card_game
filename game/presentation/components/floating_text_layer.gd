class_name FloatingTextLayer
extends Control

## 战场物理抛物线弹跳飘字层（《杀戮尖塔 2》同款打击感）：
## 伤害/破盾/力量数字以初速度斜向弹射，伴随缩放冲击波与重力弧线自然消散。

var _items: Array[Dictionary] = []


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 180


func spawn_text(global_pos: Vector2, text: String, color: Color, font_size: int = 26) -> void:
	if not is_inside_tree():
		return
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.07, 0.98))
	lbl.add_theme_constant_override("outline_size", 6 if font_size >= 28 else 5)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.custom_minimum_size = Vector2(240, 44)
	lbl.size = Vector2(240, 44)
	lbl.pivot_offset = Vector2(120, 22)
	add_child(lbl)

	var is_heavy: bool = (font_size >= 30)
	var start_pos: Vector2 = global_pos - global_position - Vector2(120.0, 22.0) + Vector2(randf_range(-24.0, 24.0), randf_range(-10.0, 8.0))
	var vx: float = randf_range(-68.0, 68.0) if is_heavy else randf_range(-40.0, 40.0)
	var vy: float = -randf_range(165.0, 215.0) if is_heavy else -randf_range(118.0, 156.0)
	lbl.position = start_pos
	lbl.scale = Vector2(0.45, 0.45)

	_items.append({
		"node": lbl,
		"pos": start_pos,
		"vel": Vector2(vx, vy),
		"gravity": 310.0 if is_heavy else 185.0,
		"elapsed": 0.0,
		"duration": 1.05 if is_heavy else 0.92,
		"peak_scale": 1.34 if is_heavy else 1.15
	})


func _process(delta: float) -> void:
	if _items.is_empty():
		return
	var i: int = _items.size() - 1
	while i >= 0:
		var it: Dictionary = _items[i]
		var node: Label = it["node"]
		if not is_instance_valid(node):
			_items.remove_at(i)
			i -= 1
			continue

		it["elapsed"] = float(it["elapsed"]) + delta
		var dur: float = maxf(0.01, float(it["duration"]))
		var t: float = clampf(float(it["elapsed"]) / dur, 0.0, 1.0)
		var vel: Vector2 = it["vel"]
		vel.y += float(it["gravity"]) * delta
		vel.x *= maxf(0.0, 1.0 - delta * 1.4)
		it["vel"] = vel
		var pos: Vector2 = (it["pos"] as Vector2) + vel * delta
		it["pos"] = pos
		node.position = pos

		# 前 16% 瞬间弹射放大，中段回落至 1.0，后 32% 柔和淡出
		var peak: float = float(it["peak_scale"])
		var sc: float = 1.0
		if t < 0.16:
			var u: float = 1.0 - pow(1.0 - (t / 0.16), 3.0)
			sc = lerpf(0.45, peak, u)
		elif t < 0.34:
			var u: float = (t - 0.16) / 0.18
			sc = lerpf(peak, 1.0, u)
		else:
			sc = lerpf(1.0, 0.92, (t - 0.34) / 0.66)
		node.scale = Vector2(sc, sc)

		if t > 0.64:
			node.modulate.a = clampf(1.0 - (t - 0.64) / 0.36, 0.0, 1.0)

		if t >= 1.0:
			node.queue_free()
			_items.remove_at(i)
		i -= 1
