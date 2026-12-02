class_name StatusBadgeBar
extends HBoxContainer

## 单位血条下方的高清矢量状态小图标栏（易伤 / 力量 / 撕裂），带层数数字与弹跳反馈。
signal status_tapped(title: String, detail: String)

var _prev_values: Dictionary = {}


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 8)
	custom_minimum_size = Vector2(0, 46)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func update_statuses(statuses: Dictionary) -> void:
	for child in get_children():
		child.queue_free()

	var order: Array[String] = ["strength", "vulnerable", "rupture"]
	for sid in statuses.keys():
		if not order.has(str(sid)):
			order.append(str(sid))

	for sid in order:
		if not statuses.has(sid):
			continue
		var val: int = int(statuses[sid])
		if val == 0:
			continue
		var badge := _StatusIconItem.new(sid, val)
		badge.tapped.connect(func(t: String, d: String) -> void: status_tapped.emit(t, d))
		add_child(badge)

		# 若层数新增或上涨，播放弹性脉冲动效
		if val > int(_prev_values.get(sid, 0)) and is_inside_tree():
			badge.scale = Vector2(1.45, 1.45)
			var tw: Tween = badge.create_tween()
			tw.tween_property(badge, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_prev_values = statuses.duplicate(true)


class _StatusIconItem extends Control:
	signal tapped(title: String, detail: String)

	var status_id: String = ""
	var value: int = 0

	func _init(p_status_id: String, p_value: int) -> void:
		status_id = p_status_id
		value = p_value
		custom_minimum_size = Vector2(44, 44)
		size = Vector2(44, 44)
		pivot_offset = Vector2(22, 22)
		mouse_filter = Control.MOUSE_FILTER_STOP
		tooltip_text = "%s（%d 层）：%s" % [_cn_name(), value, _desc()]

		# 右下角高对比粗描边层数数字
		var num := Label.new()
		num.text = str(value)
		num.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		num.offset_left = -28
		num.offset_top = -22
		num.offset_right = -2
		num.offset_bottom = 2
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		num.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		num.add_theme_font_size_override("font_size", 16)
		num.add_theme_color_override("font_color", Color("#ffffff"))
		num.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
		num.add_theme_constant_override("outline_size", 5)
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(num)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				tapped.emit("%s（%d 层）" % [_cn_name(), value], _desc())
				accept_event()

	func _draw() -> void:
		var rect := Rect2(2, 2, 40, 40)
		var bg_col: Color = _bg_color()
		var border_col: Color = _border_color()
		draw_rect(rect, bg_col, true)
		draw_rect(rect, border_col, false, 2.2)

		var c := Vector2(22, 21)
		match status_id:
			"vulnerable":
				# 紫红碎裂护甲/裂心图标（一眼识别易伤）
				var left_half := PackedVector2Array([
					c + Vector2(-12, -10),
					c + Vector2(-2, -10),
					c + Vector2(-4, -2),
					c + Vector2(-1, 4),
					c + Vector2(-3, 12),
					c + Vector2(-11, 5)
				])
				var right_half := PackedVector2Array([
					c + Vector2(3, -10),
					c + Vector2(12, -10),
					c + Vector2(11, 5),
					c + Vector2(3, 12),
					c + Vector2(4, 3),
					c + Vector2(1, -3)
				])
				draw_colored_polygon(left_half, Color("#e879f9"))
				draw_colored_polygon(right_half, Color("#c026d3"))
				# 中央高亮锯齿裂纹
				draw_polyline(PackedVector2Array([
					c + Vector2(0, -11),
					c + Vector2(-2, -3),
					c + Vector2(2, 3),
					c + Vector2(0, 12)
				]), Color("#fff1f2"), 2.4, true)
			"strength":
				# 炽金向上强袭双刃箭徽（力量）
				var blade := PackedVector2Array([
					c + Vector2(0, -14),
					c + Vector2(9, 1),
					c + Vector2(4, 1),
					c + Vector2(4, 11),
					c + Vector2(-4, 11),
					c + Vector2(-4, 1),
					c + Vector2(-9, 1)
				])
				draw_colored_polygon(blade, Color("#fbbf24"))
				draw_polyline(PackedVector2Array([
					c + Vector2(-11, -3),
					c + Vector2(0, -14),
					c + Vector2(11, -3)
				]), Color("#fef08a"), 2.4, true)
			"rupture":
				# 猩红血刃裂纹图标（撕裂能力）
				draw_circle(c, 11.5, Color("#9f1239"))
				draw_polyline(PackedVector2Array([
					c + Vector2(-10, -8),
					c + Vector2(-2, -1),
					c + Vector2(4, -5),
					c + Vector2(10, 8)
				]), Color("#fda4af"), 3.0, true)
				draw_circle(c + Vector2(6, 7), 3.2, Color("#fb7185"))
			_:
				draw_circle(c, 10.0, Color("#94a3b8"))

	func _bg_color() -> Color:
		match status_id:
			"vulnerable":
				return Color(0.24, 0.08, 0.28, 0.94)
			"strength":
				return Color(0.28, 0.14, 0.06, 0.94)
			"rupture":
				return Color(0.30, 0.06, 0.12, 0.94)
			_:
				return Color(0.14, 0.18, 0.24, 0.92)

	func _border_color() -> Color:
		match status_id:
			"vulnerable":
				return Color("#d946ef")
			"strength":
				return Color("#f59e0b")
			"rupture":
				return Color("#f43f5e")
			_:
				return Color("#64748b")

	func _cn_name() -> String:
		match status_id:
			"vulnerable":
				return "易伤"
			"strength":
				return "力量"
			"rupture":
				return "撕裂"
			_:
				return status_id

	func _desc() -> String:
		match status_id:
			"vulnerable":
				return "受到的攻击伤害提高 50%（×1.5），每回合结束减少 1 层。"
			"strength":
				return "每次攻击造成的伤害提高 %d 点。" % value
			"rupture":
				return "每当你因卡牌效果失去生命时，获得 %d 点力量。" % value
			_:
				return "战斗状态效果。"
