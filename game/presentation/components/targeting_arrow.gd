class_name TargetingArrow
extends Control

## 经典《杀戮尖塔》二次贝塞尔弧线瞄准箭头（跟随手指/鼠标，命中敌人时炽红脉冲）。
const NODE_COUNT: int = 18

var _active: bool = false
var _origin_global: Vector2 = Vector2.ZERO
var _tip_global: Vector2 = Vector2.ZERO
var _is_locked_on: bool = false
var _pulse_time: float = 0.0


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 200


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
	_is_locked_on = false
	visible = false
	queue_redraw()


func _process(delta: float) -> void:
	if not _active:
		return
	_pulse_time += delta * 6.5
	if _is_locked_on:
		queue_redraw()


func _draw() -> void:
	if not _active:
		return

	var p0: Vector2 = _origin_global - global_position
	var p2: Vector2 = _tip_global - global_position
	var dist: float = p0.distance_to(p2)
	if dist < 12.0:
		return

	# 控制点向上拱起形成经典弧线
	var mid: Vector2 = (p0 + p2) * 0.5
	var arch_lift: float = clampf(dist * 0.34, 65.0, 210.0)
	var p1: Vector2 = Vector2(mid.x, minf(p0.y, p2.y) - arch_lift)

	var main_color: Color = Color("#ef4444") if _is_locked_on else Color("#f59e0b")
	var core_color: Color = Color("#fee2e2") if _is_locked_on else Color("#fef3c7")
	var pulse: float = 1.0 + (0.12 * sin(_pulse_time) if _is_locked_on else 0.0)

	# 绘制沿贝塞尔曲线渐进放大的箭节
	for i in range(1, NODE_COUNT):
		var t: float = float(i) / float(NODE_COUNT)
		var pt: Vector2 = _quad_bezier(p0, p1, p2, t)
		var radius: float = lerpf(4.5, 11.5, t) * pulse
		draw_circle(pt, radius + 2.2, Color(0.05, 0.05, 0.08, 0.85))
		draw_circle(pt, radius, main_color)
		draw_circle(pt, radius * 0.42, core_color)

	# 绘制末端旋转对齐切线方向的尖锐箭头
	var prev_pt: Vector2 = _quad_bezier(p0, p1, p2, 0.94)
	var dir: Vector2 = (p2 - prev_pt).normalized()
	if dir.length_squared() < 0.001:
		dir = Vector2.UP
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var head_len: float = 28.0 * pulse
	var head_half_w: float = 17.0 * pulse

	var tip: Vector2 = p2 + dir * 6.0
	var base_center: Vector2 = tip - dir * head_len
	var left_pt: Vector2 = base_center + perp * head_half_w
	var right_pt: Vector2 = base_center - perp * head_half_w
	var notch_pt: Vector2 = base_center + dir * 6.0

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


static func _quad_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var u: float = 1.0 - t
	return (u * u) * p0 + (2.0 * u * t) * p1 + (t * t) * p2
