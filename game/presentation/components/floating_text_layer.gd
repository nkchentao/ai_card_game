class_name FloatingTextLayer
extends Control

## 商业级高冲击力伤害跳字层（对标《杀戮尖塔 2》）：
## 厚重深色描边 + 鲜明高饱和伤害配色 + 弹性缩放冲击曲线（0.38 -> 1.42 -> 1.0）+ 抛物线重力弧线自然消散。

var _items: Array[Dictionary] = []


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 290


func spawn_text(global_pos: Vector2, text: String, color: Color, font_size: int = 28) -> void:
	if not is_inside_tree():
		return
	var is_heavy: bool = (font_size >= 30)
	var final_size: int = font_size + (4 if is_heavy else 2)

	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", final_size)
	lbl.add_theme_color_override("font_color", color.lightened(0.10))
	lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.02, 1.0))
	lbl.add_theme_constant_override("outline_size", 8 if is_heavy else 6)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.62))
	lbl.add_theme_constant_override("shadow_offset_x", 2)
	lbl.add_theme_constant_override("shadow_offset_y", 3)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.custom_minimum_size = Vector2(260, 52)
	lbl.size = Vector2(260, 52)
	lbl.pivot_offset = Vector2(130, 26)
	add_child(lbl)

	var start_pos: Vector2 = global_pos - global_position - Vector2(130.0, 26.0) + Vector2(randf_range(-20.0, 20.0), randf_range(-10.0, 6.0))
	var vx: float = randf_range(-72.0, 72.0) if is_heavy else randf_range(-44.0, 44.0)
	var vy: float = -randf_range(180.0, 232.0) if is_heavy else -randf_range(132.0, 168.0)
	lbl.position = start_pos
	lbl.scale = Vector2(0.38, 0.38)

	_items.append({
		"node": lbl,
		"pos": start_pos,
		"vel": Vector2(vx, vy),
		"gravity": 340.0 if is_heavy else 210.0,
		"elapsed": 0.0,
		"duration": 1.02 if is_heavy else 0.90,
		"peak_scale": 1.44 if is_heavy else 1.24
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
		vel.x *= maxf(0.0, 1.0 - delta * 1.5)
		it["vel"] = vel
		var pos: Vector2 = (it["pos"] as Vector2) + vel * delta
		it["pos"] = pos
		node.position = pos

		# 强弹性冲击曲线：0~14% 瞬间弹出至峰值 -> 14~32% 弹性回落过冲至 0.96 -> 32~42% 稳于 1.0 -> 尾段淡出
		var peak: float = float(it["peak_scale"])
		var sc: float = 1.0
		if t < 0.14:
			var u: float = 1.0 - pow(1.0 - (t / 0.14), 3.0)
			sc = lerpf(0.38, peak, u)
		elif t < 0.30:
			var u: float = (t - 0.14) / 0.16
			sc = lerpf(peak, 0.94, u)
		elif t < 0.42:
			var u: float = (t - 0.30) / 0.12
			sc = lerpf(0.94, 1.02, u)
		else:
			sc = lerpf(1.02, 0.90, (t - 0.42) / 0.58)
		node.scale = Vector2(sc, sc)

		if t > 0.66:
			node.modulate.a = clampf(1.0 - (t - 0.66) / 0.34, 0.0, 1.0)

		if t >= 1.0:
			node.queue_free()
			_items.remove_at(i)
		i -= 1
