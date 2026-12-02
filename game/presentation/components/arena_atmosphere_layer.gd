class_name ArenaAtmosphereLayer
extends Control

## 战场 2D 活态环境氛围层：柔和斜射尖塔天光柱 + 缓慢飘浮的微金浮尘与零星暖红余烬。
## 极度克制通透、零遮挡、纯程序化 2D 绘制（WebGL2 / 手机浏览器满帧兼容）。

var _time: float = 0.0
var _motes: Array[Dictionary] = []


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 2
	for i in range(30):
		var is_ember: bool = (i % 5 == 0)
		_motes.append({
			"nx": randf(),
			"ny": randf(),
			"vx": randf_range(-0.008, 0.014),
			"vy": -randf_range(0.016, 0.044) if is_ember else -randf_range(0.006, 0.020),
			"r": randf_range(1.6, 3.6) if is_ember else randf_range(1.4, 3.0),
			"phase": randf_range(0.0, TAU),
			"ember": is_ember
		})


func _process(delta: float) -> void:
	_time += delta
	for m in _motes:
		var nx: float = float(m["nx"]) + float(m["vx"]) * delta + sin(_time * 0.9 + float(m["phase"])) * 0.004 * delta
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

	# 1. 三道斜射尖塔天窗光束（缓慢柔和呼吸，营造通透景深感）
	var shafts: Array[Dictionary] = [
		{"x": 0.24, "top_w": 0.08, "bot_w": 0.16, "drift": 0.06, "col": Color(0.82, 0.94, 1.0, 0.055)},
		{"x": 0.52, "top_w": 0.10, "bot_w": 0.20, "drift": 0.08, "col": Color(1.0, 0.95, 0.78, 0.062)},
		{"x": 0.78, "top_w": 0.07, "bot_w": 0.15, "drift": 0.05, "col": Color(0.76, 0.92, 1.0, 0.048)}
	]
	for idx in range(shafts.size()):
		var sh: Dictionary = shafts[idx]
		var breath: float = 0.72 + 0.28 * sin(_time * 0.55 + float(idx) * 2.1)
		var cx: float = w * float(sh["x"])
		var tw: float = w * float(sh["top_w"])
		var bw: float = w * float(sh["bot_w"])
		var dx: float = w * float(sh["drift"])
		var col: Color = sh["col"]
		col.a *= breath
		var poly := PackedVector2Array([
			Vector2(cx - tw * 0.5, 0.0),
			Vector2(cx + tw * 0.5, 0.0),
			Vector2(cx + dx + bw * 0.5, h * 0.84),
			Vector2(cx + dx - bw * 0.5, h * 0.84)
		])
		draw_colored_polygon(poly, col)

	# 2. 缓缓漂浮的微金浮尘与暖红火星
	for m in _motes:
		var px: float = float(m["nx"]) * w
		var py: float = float(m["ny"]) * h
		var twinkle: float = 0.45 + 0.55 * sin(_time * 2.4 + float(m["phase"]))
		var r: float = float(m["r"])
		if bool(m["ember"]):
			draw_circle(Vector2(px, py), r * 2.1, Color(1.0, 0.46, 0.14, 0.18 * twinkle))
			draw_circle(Vector2(px, py), r, Color(1.0, 0.78, 0.34, 0.72 * twinkle))
		else:
			draw_circle(Vector2(px, py), r * 1.8, Color(0.95, 0.98, 1.0, 0.12 * twinkle))
			draw_circle(Vector2(px, py), r * 0.85, Color(1.0, 0.96, 0.82, 0.42 * twinkle))
