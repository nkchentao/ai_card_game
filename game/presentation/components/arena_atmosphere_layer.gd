class_name ArenaAtmosphereLayer
extends Control

## 战场 2D 活态远近景深与环境光效层（对标《杀戮尖塔 2》鲜亮明快奇幻舞台）：
## 1. 远景柔和晨雾高光过渡带，增强背景纵深感而不抢前景角色焦点；
## 2. 温暖阳光斜射天光柱，缓慢呼吸营造通透空间感；
## 3. 轻盈飘浮的微金阳光尘粒与零星翠绿浮叶，纯 2D 绘制零 WebGL2 隐患。

var _time: float = 0.0
var _motes: Array[Dictionary] = []


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 2
	for i in range(28):
		var is_gold: bool = (i % 3 != 0)
		_motes.append({
			"nx": randf(),
			"ny": randf(),
			"vx": randf_range(-0.006, 0.012),
			"vy": -randf_range(0.010, 0.026) if is_gold else -randf_range(0.005, 0.015),
			"r": randf_range(1.6, 3.4) if is_gold else randf_range(1.4, 2.6),
			"phase": randf_range(0.0, TAU),
			"gold": is_gold
		})


func _process(delta: float) -> void:
	_time += delta
	for m in _motes:
		var nx: float = float(m["nx"]) + float(m["vx"]) * delta + sin(_time * 0.8 + float(m["phase"])) * 0.004 * delta
		var ny: float = float(m["ny"]) + float(m["vy"]) * delta
		if ny < -0.05:
			ny = 1.04
			nx = randf()
		if nx < -0.04:
			nx = 1.03
		elif nx > 1.04:
			nx = -0.03
		m["nx"] = nx
		m["ny"] = ny
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w <= 1.0 or h <= 1.0:
		return

	# 1. 远近景深柔和大气透视层（中上部清透暖金天光柔雾，让中景建筑柔退、前景角色更立体突出）
	draw_rect(Rect2(0.0, 0.0, w, h * 0.42), Color(1.0, 0.97, 0.86, 0.055))
	draw_rect(Rect2(0.0, h * 0.42, w, h * 0.24), Color(0.84, 0.96, 1.0, 0.040))

	# 2. 三道温暖明快斜射日光柱（缓慢柔光呼吸）
	var shafts: Array[Dictionary] = [
		{"x": 0.22, "top_w": 0.09, "bot_w": 0.19, "drift": 0.08, "col": Color(1.0, 0.96, 0.80, 0.072)},
		{"x": 0.50, "top_w": 0.12, "bot_w": 0.24, "drift": 0.09, "col": Color(1.0, 0.98, 0.88, 0.085)},
		{"x": 0.77, "top_w": 0.08, "bot_w": 0.17, "drift": 0.06, "col": Color(0.88, 0.98, 0.94, 0.060)}
	]
	for idx in range(shafts.size()):
		var sh: Dictionary = shafts[idx]
		var breath: float = 0.74 + 0.26 * sin(_time * 0.55 + float(idx) * 2.1)
		var cx: float = w * float(sh["x"])
		var tw: float = w * float(sh["top_w"])
		var bw: float = w * float(sh["bot_w"])
		var dx: float = w * float(sh["drift"])
		var col: Color = sh["col"]
		col.a *= breath
		var poly := PackedVector2Array([
			Vector2(cx - tw * 0.5, 0.0),
			Vector2(cx + tw * 0.5, 0.0),
			Vector2(cx + dx + bw * 0.5, h * 0.82),
			Vector2(cx + dx - bw * 0.5, h * 0.82)
		])
		draw_colored_polygon(poly, col)

	# 3. 轻盈暖金阳光浮尘与微青光点（绝不杂乱、绝不抢夺前景视觉重心）
	for m in _motes:
		var px: float = float(m["nx"]) * w
		var py: float = float(m["ny"]) * h
		var twinkle: float = 0.42 + 0.58 * sin(_time * 2.2 + float(m["phase"]))
		var r: float = float(m["r"])
		if bool(m["gold"]):
			draw_circle(Vector2(px, py), r * 2.2, Color(1.0, 0.90, 0.52, 0.14 * twinkle))
			draw_circle(Vector2(px, py), r * 0.95, Color(1.0, 0.97, 0.80, 0.52 * twinkle))
		else:
			draw_circle(Vector2(px, py), r * 2.0, Color(0.72, 0.96, 0.84, 0.11 * twinkle))
			draw_circle(Vector2(px, py), r * 0.85, Color(0.92, 1.0, 0.94, 0.42 * twinkle))
