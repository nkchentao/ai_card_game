class_name FloatingTextLayer
extends Control

## 战场浮动飘字层：在英雄与敌人头顶直接展示伤害、护甲、自残与力量触发反馈。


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
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.08, 0.95))
	lbl.add_theme_constant_override("outline_size", 6)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.custom_minimum_size = Vector2(220, 40)
	lbl.pivot_offset = Vector2(110, 20)
	add_child(lbl)

	var local_start: Vector2 = global_pos - global_position - Vector2(110.0, 20.0)
	var jitter_x: float = randf_range(-26.0, 26.0)
	var jitter_y: float = randf_range(-14.0, 10.0)
	lbl.position = local_start + Vector2(jitter_x, jitter_y)
	lbl.scale = Vector2(0.72, 0.72)

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(lbl, "scale", Vector2(1.12, 1.12), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(lbl, "position:y", lbl.position.y - 68.0, 0.95).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(lbl, "modulate:a", 0.0, 0.35).set_delay(0.60)
	tween.chain().tween_callback(lbl.queue_free)
