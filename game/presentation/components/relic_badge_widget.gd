class_name RelicBadgeWidget
extends Control

## 纯手绘暗金风格初始宝物（遗物）矢量徽章组件：
## - 严格禁用 antialiased=true（所有 draw_line/draw_arc/draw_polyline 末参均为 false），100% 兼容移动端 WebGL2；
## - 支持全部 12 种涌现英雄初始宝物专属矢量图腾，点击发出 relic_clicked(relic_data)，触发时支持金光脉冲弹跳。
signal relic_clicked(relic_data: Dictionary)

var _relic: Dictionary = {}
var _accent: Color = Color("#f59e0b")
var _hovered: bool = false
var _pulse_alpha: float = 0.0
var _pulse_tween: Tween = null


func _init(p_relic: Dictionary = {}) -> void:
	custom_minimum_size = Vector2(34, 34)
	size = Vector2(34, 34)
	pivot_offset = Vector2(17, 17)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if not p_relic.is_empty():
		setup(p_relic)


func setup(p_relic: Dictionary) -> void:
	_relic = p_relic.duplicate(true)
	_accent = Color(str(_relic.get("color", "#f59e0b")))
	var rname: String = str(_relic.get("name", "宝物"))
	var rdesc: String = str(_relic.get("description", ""))
	tooltip_text = "%s\n%s" % [rname, rdesc]
	queue_redraw()


func get_relic_id() -> String:
	return str(_relic.get("id", ""))


func get_relic_data() -> Dictionary:
	return _relic.duplicate(true)


func play_trigger_pulse() -> void:
	if not is_inside_tree():
		return
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
	pivot_offset = size * 0.5
	_pulse_alpha = 1.0
	queue_redraw()
	_pulse_tween = create_tween()
	_pulse_tween.set_parallel(true)
	_pulse_tween.tween_property(self, "scale", Vector2(1.26, 1.26), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pulse_tween.tween_method(_set_pulse_alpha, 1.0, 0.0, 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pulse_tween.chain().tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _set_pulse_alpha(v: float) -> void:
	_pulse_alpha = v
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER:
		_hovered = true
		queue_redraw()
	elif what == NOTIFICATION_MOUSE_EXIT:
		_hovered = false
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			relic_clicked.emit(_relic.duplicate(true))
			accept_event()
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			relic_clicked.emit(_relic.duplicate(true))
			accept_event()


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.46
	var hi_col: Color = _accent.lightened(0.28)
	var mid_col: Color = _accent
	var dark_bg: Color = Color(0.08, 0.09, 0.14, 0.96) if not _hovered else Color(0.14, 0.16, 0.23, 0.98)

	# 触发时外环金光脉冲
	if _pulse_alpha > 0.01:
		draw_circle(c, r + 4.0 * _pulse_alpha, Color(hi_col.r, hi_col.g, hi_col.b, 0.38 * _pulse_alpha))
		draw_arc(c, r + 2.5, 0.0, TAU, 24, Color(1.0, 0.95, 0.65, 0.85 * _pulse_alpha), 2.2, false)

	# 暗金圆盾底座与内圈微光
	draw_circle(c, r, dark_bg)
	draw_circle(c, r * 0.82, Color(mid_col.r, mid_col.g, mid_col.b, 0.18 if not _hovered else 0.30))
	draw_arc(c, r, 0.0, TAU, 24, Color("#fde68a") if _hovered else Color(mid_col.r, mid_col.g, mid_col.b, 0.88), 2.0, false)
	draw_arc(c, r - 2.4, 0.0, TAU, 20, Color(1.0, 0.96, 0.80, 0.28), 1.0, false)

	var kind: String = str(_relic.get("icon_kind", "star_crown"))
	_draw_relic_emblem(kind, c, r * 0.64, hi_col, mid_col)


func _draw_relic_emblem(kind: String, c: Vector2, s: float, hi: Color, mid: Color) -> void:
	var white_hi := Color(1.0, 0.98, 0.92, 0.95)
	match kind:
		"marble":
			# 破誓弹珠：燃烧裂纹球体
			draw_circle(c, s * 0.86, mid)
			draw_circle(c + Vector2(-s * 0.26, -s * 0.26), s * 0.26, white_hi)
			draw_line(c + Vector2(-s * 0.52, -s * 0.10), c + Vector2(0.0, s * 0.15), Color("#1e1b4b"), 2.0, false)
			draw_line(c + Vector2(0.0, s * 0.15), c + Vector2(s * 0.56, -s * 0.28), Color("#1e1b4b"), 1.8, false)
			draw_line(c + Vector2(0.0, s * 0.15), c + Vector2(s * 0.25, s * 0.64), Color("#1e1b4b"), 1.6, false)
		"skull":
			# 毒蛇颅骨：翠绿毒眼骷髅
			draw_circle(c + Vector2(0, -s * 0.14), s * 0.68, Color("#dcfce7"))
			draw_rect(Rect2(c + Vector2(-s * 0.36, s * 0.24), Vector2(s * 0.72, s * 0.42)), Color("#dcfce7"))
			draw_circle(c + Vector2(-s * 0.24, -s * 0.12), s * 0.18, Color("#14532d"))
			draw_circle(c + Vector2(s * 0.24, -s * 0.12), s * 0.18, Color("#14532d"))
			draw_circle(c + Vector2(-s * 0.24, -s * 0.12), s * 0.08, mid)
			draw_circle(c + Vector2(s * 0.24, -s * 0.12), s * 0.08, mid)
			draw_line(c + Vector2(-s * 0.14, s * 0.42), c + Vector2(-s * 0.14, s * 0.64), Color("#14532d"), 1.4, false)
			draw_line(c + Vector2(s * 0.14, s * 0.42), c + Vector2(s * 0.14, s * 0.64), Color("#14532d"), 1.4, false)
		"dagger":
			# 隐刃袖囊：交叉双匕首
			draw_line(c + Vector2(-s * 0.72, s * 0.68), c + Vector2(s * 0.72, -s * 0.72), hi, 2.4, false)
			draw_line(c + Vector2(s * 0.72, s * 0.68), c + Vector2(-s * 0.72, -s * 0.72), white_hi, 2.4, false)
			draw_line(c + Vector2(-s * 0.56, s * 0.22), c + Vector2(-s * 0.18, s * 0.60), Color("#f59e0b"), 2.0, false)
			draw_line(c + Vector2(s * 0.56, s * 0.22), c + Vector2(s * 0.18, s * 0.60), Color("#f59e0b"), 2.0, false)
		"ring":
			# 蛇之戒指：盘蛇镶翠宝石指环
			draw_arc(c + Vector2(0, s * 0.14), s * 0.64, 0.0, TAU, 20, hi, 2.6, false)
			var gem := PackedVector2Array([
				c + Vector2(0, -s * 0.86),
				c + Vector2(s * 0.34, -s * 0.48),
				c + Vector2(0, -s * 0.16),
				c + Vector2(-s * 0.34, -s * 0.48)
			])
			draw_colored_polygon(gem, Color("#34d399"))
		"blood":
			# 燃烧之血：绯红燃焰血滴
			var drop := PackedVector2Array([
				c + Vector2(0, -s * 0.92),
				c + Vector2(s * 0.62, s * 0.12),
				c + Vector2(s * 0.44, s * 0.70),
				c + Vector2(0, s * 0.90),
				c + Vector2(-s * 0.44, s * 0.70),
				c + Vector2(-s * 0.62, s * 0.12)
			])
			draw_colored_polygon(drop, mid)
			draw_circle(c + Vector2(-s * 0.16, s * 0.20), s * 0.20, Color("#fde047"))
		"claw":
			# 零域指虎：三道霓虹利爪斩痕
			draw_line(c + Vector2(-s * 0.68, -s * 0.46), c + Vector2(s * 0.18, s * 0.68), hi, 2.2, false)
			draw_line(c + Vector2(-s * 0.18, -s * 0.76), c + Vector2(s * 0.56, s * 0.46), white_hi, 2.4, false)
			draw_line(c + Vector2(s * 0.30, -s * 0.68), c + Vector2(s * 0.78, s * 0.06), hi, 2.0, false)
		"anvil":
			# 王庭火砧：金色锻造铁砧
			var top_bar := PackedVector2Array([
				c + Vector2(-s * 0.88, -s * 0.22),
				c + Vector2(s * 0.86, -s * 0.22),
				c + Vector2(s * 0.52, s * 0.18),
				c + Vector2(-s * 0.52, s * 0.18)
			])
			draw_colored_polygon(top_bar, hi)
			draw_rect(Rect2(c + Vector2(-s * 0.34, s * 0.16), Vector2(s * 0.68, s * 0.38)), mid)
			draw_rect(Rect2(c + Vector2(-s * 0.62, s * 0.50), Vector2(s * 1.24, s * 0.24)), Color("#fef08a"))
			draw_circle(c + Vector2(0, -s * 0.56), s * 0.16, Color("#fef08a"))
		"frost_core":
			# 寒霜核芯：六角冰晶能量核
			for k in range(3):
				var ang: float = float(k) * PI / 3.0
				var d: Vector2 = Vector2(cos(ang), sin(ang)) * (s * 0.86)
				draw_line(c - d, c + d, hi, 2.0, false)
			draw_circle(c, s * 0.32, white_hi)
			draw_arc(c, s * 0.58, 0.0, TAU, 16, mid, 1.5, false)
		"bell":
			# 冥钟挂坠：暗紫丧钟
			var bell_poly := PackedVector2Array([
				c + Vector2(0, -s * 0.78),
				c + Vector2(s * 0.48, -s * 0.26),
				c + Vector2(s * 0.72, s * 0.48),
				c + Vector2(-s * 0.72, s * 0.48),
				c + Vector2(-s * 0.48, -s * 0.26)
			])
			draw_colored_polygon(bell_poly, mid)
			draw_arc(c + Vector2(0, -s * 0.78), s * 0.18, 0.0, TAU, 12, hi, 1.6, false)
			draw_circle(c + Vector2(0, s * 0.66), s * 0.20, Color("#fde047"))
		"prism":
			# 万花星镜：星辉棱镜三角
			var tri := PackedVector2Array([
				c + Vector2(0, -s * 0.86),
				c + Vector2(s * 0.80, s * 0.64),
				c + Vector2(-s * 0.80, s * 0.64)
			])
			draw_colored_polygon(tri, Color(mid.r, mid.g, mid.b, 0.42))
			var outline := PackedVector2Array([tri[0], tri[1], tri[2], tri[0]])
			draw_polyline(outline, hi, 2.2, false)
			draw_line(c + Vector2(-s * 0.88, 0), c + Vector2(0, -s * 0.12), white_hi, 1.6, false)
			draw_line(c + Vector2(0, -s * 0.12), c + Vector2(s * 0.86, -s * 0.34), Color("#38bdf8"), 1.6, false)
			draw_line(c + Vector2(0, -s * 0.12), c + Vector2(s * 0.86, s * 0.18), Color("#f472b6"), 1.6, false)
		"star_crown":
			# 圣辉星冠：闪耀双芒圣星
			var pts := PackedVector2Array()
			for i in range(8):
				var a: float = -PI * 0.5 + float(i) * PI * 0.25
				var rad: float = s * 0.90 if (i % 2 == 0) else s * 0.34
				pts.append(c + Vector2(cos(a), sin(a)) * rad)
			draw_colored_polygon(pts, hi)
			draw_circle(c, s * 0.22, white_hi)
		"phylactery":
			# 缚魂匣：翡翠魂火骨匣
			var box := PackedVector2Array([
				c + Vector2(0, -s * 0.90),
				c + Vector2(s * 0.66, -s * 0.24),
				c + Vector2(s * 0.52, s * 0.72),
				c + Vector2(0, s * 0.92),
				c + Vector2(-s * 0.52, s * 0.72),
				c + Vector2(-s * 0.66, -s * 0.24)
			])
			draw_colored_polygon(box, Color("#064e3b"))
			var b_line := PackedVector2Array([box[0], box[1], box[2], box[3], box[4], box[5], box[0]])
			draw_polyline(b_line, hi, 2.0, false)
			draw_circle(c + Vector2(0, s * 0.04), s * 0.32, mid)
			draw_circle(c + Vector2(0, -s * 0.06), s * 0.15, white_hi)
		_:
			draw_circle(c, s * 0.55, hi)
