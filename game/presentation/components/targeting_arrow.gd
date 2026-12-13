class_name TargetingArrow
extends Control

## 经典《杀戮尖塔》二次贝塞尔弧线瞄准箭头（跟随手指/鼠标，命中敌人时炽红脉冲）。
const NODE_COUNT: int = 18

var _active: bool = false
var _bow_mode: bool = false
var _origin_global: Vector2 = Vector2.ZERO
var _tip_global: Vector2 = Vector2.ZERO
var _is_locked_on: bool = false
var _pulse_time: float = 0.0


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 200


func set_bow_mode(enabled: bool) -> void:
	_bow_mode = enabled
	queue_redraw()


func start_arrow(origin_global: Vector2, tip_global: Vector2) -> void:
	_active = true
	_origin_global = origin_global
	_tip_global = tip_global
	_is_locked_on = false
	visible = true
	queue_redraw()


func update_arrow(tip_global: Vector2, locked_on: bool) -> void:
	if not _active:
		return
	_tip_global = tip_global
	_is_locked_on = locked_on
	queue_redraw()


func stop_arrow() -> void:
	_active = false
	_bow_mode = false
	_is_locked_on = false
	visible = false
	queue_redraw()


func _process(delta: float) -> void:
	if not _active:
		return
	_pulse_time += delta * 6.5
	if _is_locked_on or _bow_mode:
		queue_redraw()


func _draw() -> void:
	if not _active:
		return

	var p0: Vector2 = _origin_global - global_position
	var p2: Vector2 = _tip_global - global_position
	var dist: float = p0.distance_to(p2)
	if dist < 12.0:
		return

	# 控制点向上拱起形成经典弧线（射箭拉弓模式下弹道更凌厉紧绷）
	var mid: Vector2 = (p0 + p2) * 0.5
	var arch_lift: float = clampf(dist * (0.22 if _bow_mode else 0.34), 42.0 if _bow_mode else 65.0, 155.0 if _bow_mode else 210.0)
	var p1: Vector2 = Vector2(mid.x, minf(p0.y, p2.y) - arch_lift)

	var main_color: Color = Color("#ef4444") if _is_locked_on else Color("#f59e0b")
	var core_color: Color = Color("#fee2e2") if _is_locked_on else Color("#fef3c7")
	if _bow_mode:
		main_color = Color("#facc15") if _is_locked_on else Color("#34d399")
		core_color = Color("#ffffff") if _is_locked_on else Color("#fef08a")
	var pulse: float = 1.0 + (0.12 * sin(_pulse_time) if _is_locked_on else (0.05 * sin(_pulse_time) if _bow_mode else 0.0))

	if _bow_mode:
		_draw_stretched_recurve_bow(p0, p2, dist, main_color, core_color, pulse)

	# 绘制沿贝塞尔曲线渐进放大的箭节
	for i in range(1, NODE_COUNT):
		var t: float = float(i) / float(NODE_COUNT)
		var pt: Vector2 = _quad_bezier(p0, p1, p2, t)
		var radius: float = lerpf(4.2 if _bow_mode else 4.5, 10.5 if _bow_mode else 11.5, t) * pulse
		draw_circle(pt, radius + 2.2, Color(0.05, 0.05, 0.08, 0.85))
		draw_circle(pt, radius, main_color)
		draw_circle(pt, radius * 0.42, core_color)

	# 绘制末端旋转对齐切线方向的尖锐箭头
	var prev_pt: Vector2 = _quad_bezier(p0, p1, p2, 0.94)
	var dir: Vector2 = (p2 - prev_pt).normalized()
	if dir.length_squared() < 0.001:
		dir = Vector2.UP
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var head_len: float = (32.0 if _bow_mode else 28.0) * pulse
	var head_half_w: float = (15.5 if _bow_mode else 17.0) * pulse

	var tip: Vector2 = p2 + dir * 6.0
	var base_center: Vector2 = tip - dir * head_len
	var left_pt: Vector2 = base_center + perp * head_half_w
	var right_pt: Vector2 = base_center - perp * head_half_w
	var notch_pt: Vector2 = base_center + dir * 6.0

	if _bow_mode:
		# 箭簇后方附带翠绿双侧羽翼，强化「实体羽箭瞄准」辨识度
		var f_base: Vector2 = base_center - dir * 16.0
		var f_left := PackedVector2Array([
			base_center + perp * 3.0,
			f_base + perp * 13.0,
			f_base - dir * 7.0 + perp * 4.0,
			f_base
		])
		var f_right := PackedVector2Array([
			base_center - perp * 3.0,
			f_base - perp * 13.0,
			f_base - dir * 7.0 - perp * 4.0,
			f_base
		])
		draw_colored_polygon(f_left, Color("#10b981"))
		draw_colored_polygon(f_right, Color("#10b981"))

	var poly := PackedVector2Array([tip, left_pt, notch_pt, right_pt])
	var shadow_poly := PackedVector2Array([
		tip + dir * 3.0,
		left_pt + perp * 3.0 - dir * 2.0,
		notch_pt - dir * 2.0,
		right_pt - perp * 3.0 - dir * 2.0
	])
	draw_colored_polygon(shadow_poly, Color(0.05, 0.05, 0.08, 0.90))
	draw_colored_polygon(poly, main_color)

	var inner_poly := PackedVector2Array([
		tip - dir * 5.0,
		base_center + perp * (head_half_w * 0.42) + dir * 4.0,
		notch_pt + dir * 3.0,
		base_center - perp * (head_half_w * 0.42) + dir * 4.0
	])
	draw_colored_polygon(inner_poly, core_color)


func _draw_stretched_recurve_bow(p0: Vector2, p2: Vector2, dist: float, main_color: Color, core_color: Color, pulse: float) -> void:
	## 愚者射箭专属动态拉弓拉伸视觉：拉距越大，金色反曲弓臂弯曲越深、银白弓弦后拉越紧绷！
	var aim_dir: Vector2 = (p2 - p0).normalized()
	if aim_dir.length_squared() < 0.001:
		aim_dir = Vector2.RIGHT
	var perp: Vector2 = Vector2(-aim_dir.y, aim_dir.x)
	var pull_ratio: float = clampf((dist - 24.0) / 300.0, 0.16, 1.0)

	var grip_center: Vector2 = p0 + aim_dir * lerpf(28.0, 48.0, pull_ratio)
	var half_span: float = lerpf(56.0, 44.0, pull_ratio) * pulse
	var limb_back: float = lerpf(16.0, 38.0, pull_ratio)
	var string_draw: float = lerpf(18.0, 52.0, pull_ratio)

	var top_tip: Vector2 = grip_center + perp * half_span - aim_dir * limb_back
	var bot_tip: Vector2 = grip_center - perp * half_span - aim_dir * limb_back
	var top_mid: Vector2 = grip_center + perp * (half_span * 0.58) + aim_dir * 6.0
	var bot_mid: Vector2 = grip_center - perp * (half_span * 0.58) + aim_dir * 6.0
	var nock_pt: Vector2 = grip_center - aim_dir * string_draw

	# 1. 绷紧的银白弓弦（上下弓梢汇聚至拉弦扣箭点）
	var str_col := Color(0.94, 0.98, 1.0, 0.92)
	draw_line(top_tip, nock_pt, Color(0.04, 0.06, 0.10, 0.80), 4.2, false)
	draw_line(bot_tip, nock_pt, Color(0.04, 0.06, 0.10, 0.80), 4.2, false)
	draw_line(top_tip, nock_pt, str_col, 2.2, false)
	draw_line(bot_tip, nock_pt, str_col, 2.2, false)

	# 2. 金色反曲弓臂（多段折线模拟张紧弯曲弧度）
	var bow_pts := PackedVector2Array([top_tip, top_mid, grip_center + aim_dir * 9.0, bot_mid, bot_tip])
	draw_polyline(bow_pts, Color(0.06, 0.04, 0.02, 0.88), 8.5, false)
	draw_polyline(bow_pts, Color("#d97706"), 5.2, false)
	draw_polyline(bow_pts, Color("#fef08a"), 2.0, false)
	draw_circle(top_tip, 4.0, Color("#fde047"))
	draw_circle(bot_tip, 4.0, Color("#fde047"))

	# 3. 搭在满弦上的实体翠羽金箭杆与满拉蓄力刻度光环
	var arrow_front: Vector2 = grip_center + aim_dir * 26.0
	draw_line(nock_pt, arrow_front, Color(0.05, 0.06, 0.08, 0.88), 5.4, false)
	draw_line(nock_pt, arrow_front, Color("#fde68a"), 3.0, false)
	# 箭尾翠羽
	var f1 := PackedVector2Array([nock_pt, nock_pt + perp * 9.0 - aim_dir * 7.0, nock_pt + aim_dir * 9.0])
	var f2 := PackedVector2Array([nock_pt, nock_pt - perp * 9.0 - aim_dir * 7.0, nock_pt + aim_dir * 9.0])
	draw_colored_polygon(f1, Color("#34d399"))
	draw_colored_polygon(f2, Color("#10b981"))
	# 箭尖小金簇与拉伸蓄力环
	var mini_tip := PackedVector2Array([
		arrow_front + aim_dir * 12.0,
		arrow_front + perp * 6.0,
		arrow_front - perp * 6.0
	])
	draw_colored_polygon(mini_tip, main_color)
	draw_arc(nock_pt, 10.0 + pull_ratio * 6.0, 0.0, TAU * pull_ratio, 18, core_color, 2.2, false)


static func _quad_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var u: float = 1.0 - t
	return (u * u) * p0 + (2.0 * u * t) * p1 + (t * t) * p2
