class_name CombatVFXLayer
extends Control

## 高质感程序化 2D 战斗特效层：斩击刀光、命中火花、护盾展开、格挡弹反、破盾碎裂碎片、放血脉动与战意爆发光柱。
var _fx_list: Array[Dictionary] = []


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 190


func _process(delta: float) -> void:
	if _fx_list.is_empty():
		return
	var i: int = _fx_list.size() - 1
	while i >= 0:
		var fx: Dictionary = _fx_list[i]
		fx["elapsed"] = float(fx["elapsed"]) + delta
		if float(fx["elapsed"]) >= float(fx["duration"]):
			_fx_list.remove_at(i)
		i -= 1
	queue_redraw()


func get_active_effect_count() -> int:
	return _fx_list.size()


func play_slash_impact(global_pos: Vector2, heavy: bool = false, from_left: bool = true) -> void:
	var local_pos: Vector2 = global_pos - global_position
	var sparks: Array[Dictionary] = []
	var spark_count: int = 22 if heavy else 14
	for _i in range(spark_count):
		var ang: float = randf_range(0.0, TAU)
		var spd: float = randf_range(160.0, 420.0 if heavy else 310.0)
		sparks.append({
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"len": randf_range(14.0, 28.0 if heavy else 22.0),
			"hot": randf() > 0.35
		})
	_fx_list.append({
		"kind": "slash",
		"pos": local_pos,
		"elapsed": 0.0,
		"duration": 0.42 if heavy else 0.34,
		"heavy": heavy,
		"from_left": from_left,
		"sparks": sparks
	})
	queue_redraw()


func play_shield_gain(global_pos: Vector2) -> void:
	var local_pos: Vector2 = global_pos - global_position
	_fx_list.append({
		"kind": "shield_gain",
		"pos": local_pos,
		"elapsed": 0.0,
		"duration": 0.52
	})
	queue_redraw()


func play_block_deflect(global_pos: Vector2) -> void:
	var local_pos: Vector2 = global_pos - global_position
	var sparks: Array[Dictionary] = []
	for _i in range(10):
		var ang: float = randf_range(0.0, TAU)
		sparks.append({"vel": Vector2(cos(ang), sin(ang)) * randf_range(150.0, 290.0)})
	_fx_list.append({
		"kind": "block_deflect",
		"pos": local_pos,
		"elapsed": 0.0,
		"duration": 0.40,
		"sparks": sparks
	})
	queue_redraw()


func play_shield_shatter(global_pos: Vector2) -> void:
	## 护甲不足被击破时的震撼破盾碎裂飞溅特效
	var local_pos: Vector2 = global_pos - global_position
	var shards: Array[Dictionary] = []
	for i in range(12):
		var base_ang: float = (TAU / 12.0) * float(i) + randf_range(-0.22, 0.22)
		var spd: float = randf_range(190.0, 390.0)
		shards.append({
			"offset": Vector2(cos(base_ang), sin(base_ang)) * randf_range(16.0, 42.0),
			"vel": Vector2(cos(base_ang), sin(base_ang)) * spd + Vector2(0.0, -90.0),
			"rot": randf_range(0.0, TAU),
			"rot_spd": randf_range(-11.0, 11.0),
			"size": randf_range(13.0, 23.0)
		})
	_fx_list.append({
		"kind": "shield_shatter",
		"pos": local_pos,
		"elapsed": 0.0,
		"duration": 0.65,
		"shards": shards
	})
	queue_redraw()


func play_blood_burst(global_pos: Vector2) -> void:
	var local_pos: Vector2 = global_pos - global_position
	var drops: Array[Dictionary] = []
	for _i in range(14):
		var ang: float = randf_range(0.0, TAU)
		drops.append({
			"vel": Vector2(cos(ang), sin(ang)) * randf_range(110.0, 260.0),
			"radius": randf_range(4.0, 8.5)
		})
	_fx_list.append({
		"kind": "blood_burst",
		"pos": local_pos,
		"elapsed": 0.0,
		"duration": 0.48,
		"drops": drops
	})
	queue_redraw()


func play_power_surge(global_pos: Vector2, intense: bool = false) -> void:
	var local_pos: Vector2 = global_pos - global_position
	var embers: Array[Dictionary] = []
	var count: int = 24 if intense else 16
	for _i in range(count):
		embers.append({
			"x_off": randf_range(-64.0, 64.0),
			"y_off": randf_range(-20.0, 75.0),
			"rise": randf_range(120.0, 260.0 if intense else 210.0),
			"r": randf_range(3.5, 7.5 if intense else 5.5)
		})
	_fx_list.append({
		"kind": "power_surge",
		"pos": local_pos,
		"elapsed": 0.0,
		"duration": 0.68 if intense else 0.56,
		"intense": intense,
		"embers": embers
	})
	queue_redraw()


func play_exhaust_burn(global_pos: Vector2) -> void:
	## 消耗卡牌时的紫红焚烧灰烬与上升火星特效
	var local_pos: Vector2 = global_pos - global_position
	var ashes: Array[Dictionary] = []
	for _i in range(20):
		var ang: float = randf_range(0.0, TAU)
		ashes.append({
			"vel": Vector2(cos(ang), sin(ang)) * randf_range(70.0, 210.0) + Vector2(0.0, -130.0),
			"r": randf_range(3.5, 8.5),
			"is_ember": randf() > 0.45
		})
	_fx_list.append({
		"kind": "exhaust_burn",
		"pos": local_pos,
		"elapsed": 0.0,
		"duration": 0.58,
		"ashes": ashes
	})
	queue_redraw()


func _draw() -> void:
	for fx in _fx_list:
		var kind: String = str(fx["kind"])
		var t: float = clampf(float(fx["elapsed"]) / maxf(0.001, float(fx["duration"])), 0.0, 1.0)
		var pos: Vector2 = fx["pos"]
		match kind:
			"slash":
				_draw_slash(pos, t, fx)
			"shield_gain":
				_draw_shield_gain(pos, t)
			"block_deflect":
				_draw_block_deflect(pos, t, fx)
			"shield_shatter":
				_draw_shield_shatter(pos, t, fx)
			"blood_burst":
				_draw_blood_burst(pos, t, fx)
			"power_surge":
				_draw_power_surge(pos, t, fx)
			"exhaust_burn":
				_draw_exhaust_burn(pos, t, fx)


func _draw_slash(pos: Vector2, t: float, fx: Dictionary) -> void:
	var heavy: bool = bool(fx["heavy"])
	var from_left: bool = bool(fx["from_left"])
	var alpha: float = clampf(1.0 - t * 1.15, 0.0, 1.0)

	# 命中瞬闪星芒
	if t < 0.28:
		var flash_t: float = 1.0 - (t / 0.28)
		var r: float = (78.0 if heavy else 54.0) * (0.4 + 0.6 * (1.0 - flash_t))
		draw_circle(pos, r, Color(1.0, 0.92, 0.72, flash_t * 0.45))
		draw_circle(pos, r * 0.45, Color(1.0, 1.0, 1.0, flash_t * 0.85))

	# 弧形刀光轨迹
	var slash_dir: float = 1.0 if from_left else -1.0
	_draw_single_slash_arc(pos, slash_dir, -0.58, 124.0 if heavy else 96.0, t, alpha, heavy)
	if heavy:
		_draw_single_slash_arc(pos + Vector2(0.0, 10.0), -slash_dir, 0.52, 118.0, maxf(0.0, t - 0.08), alpha, true)

	# 飞溅火花
	var sparks: Array = fx["sparks"]
	var spark_alpha: float = clampf(1.0 - t, 0.0, 1.0)
	for sp in sparks:
		var vel: Vector2 = sp["vel"]
		var cur: Vector2 = pos + vel * t + Vector2(0.0, 260.0 * t * t)
		var dir: Vector2 = vel.normalized()
		var seg_len: float = float(sp["len"]) * spark_alpha
		var col: Color = Color(1.0, 0.94, 0.62, spark_alpha) if bool(sp["hot"]) else Color(0.98, 0.36, 0.18, spark_alpha)
		draw_line(cur, cur - dir * seg_len, col, 3.2 if heavy else 2.5, true)


func _draw_single_slash_arc(center: Vector2, x_flip: float, angle_tilt: float, radius: float, t: float, alpha: float, heavy: bool) -> void:
	if alpha <= 0.02:
		return
	var sweep: float = clampf(t * 4.5, 0.12, 1.0)
	var pts := PackedVector2Array()
	var steps: int = 16
	for i in range(steps + 1):
		var frac: float = (float(i) / float(steps)) * sweep
		var a: float = lerpf(-1.15, 1.15, frac)
		var p := Vector2(cos(a) * radius * 0.72 * x_flip, sin(a) * radius)
		p = p.rotated(angle_tilt)
		pts.append(center + p)
	if pts.size() >= 2:
		var outer_col: Color = Color(0.96, 0.24, 0.14, alpha * 0.85) if heavy else Color(0.98, 0.56, 0.18, alpha * 0.78)
		var inner_col: Color = Color(1.0, 0.98, 0.88, alpha)
		draw_polyline(pts, outer_col, 16.0 if heavy else 11.0, true)
		draw_polyline(pts, inner_col, 6.5 if heavy else 4.5, true)


func _draw_shield_gain(pos: Vector2, t: float) -> void:
	var ease_out: float = 1.0 - pow(1.0 - t, 3.0)
	var alpha: float = clampf(sin(t * PI) * 1.25, 0.0, 1.0)
	var radius: float = lerpf(42.0, 118.0, ease_out)
	var hex: PackedVector2Array = _make_hex_points(pos, radius)
	draw_colored_polygon(hex, Color(0.22, 0.74, 0.97, alpha * 0.24))
	var closed := PackedVector2Array(hex)
	closed.append(hex[0])
	draw_polyline(closed, Color(0.56, 0.90, 1.0, alpha * 0.95), 5.0, true)
	draw_arc(pos, radius * 1.12, 0.0, TAU, 36, Color(0.80, 0.96, 1.0, alpha * 0.55), 2.5, true)


func _draw_block_deflect(pos: Vector2, t: float, fx: Dictionary) -> void:
	var ease_out: float = 1.0 - pow(1.0 - t, 2.0)
	var alpha: float = 1.0 - t
	var r1: float = lerpf(28.0, 115.0, ease_out)
	var r2: float = lerpf(16.0, 82.0, ease_out)
	draw_arc(pos, r1, 0.0, TAU, 32, Color(0.38, 0.82, 1.0, alpha * 0.90), 6.0 * alpha + 1.5, true)
	draw_arc(pos, r2, 0.0, TAU, 28, Color(0.88, 0.98, 1.0, alpha * 0.85), 3.0, true)
	for sp in fx["sparks"]:
		var vel: Vector2 = sp["vel"]
		var cur: Vector2 = pos + vel * t
		draw_circle(cur, 4.0 * alpha + 1.0, Color(0.75, 0.95, 1.0, alpha))


func _draw_shield_shatter(pos: Vector2, t: float, fx: Dictionary) -> void:
	# 前 0.16 进度：绘制瞬间冰蓝裂痕护盾
	if t < 0.26:
		var crack_alpha: float = 1.0 - (t / 0.26)
		var hex: PackedVector2Array = _make_hex_points(pos, 96.0)
		draw_colored_polygon(hex, Color(0.45, 0.86, 1.0, crack_alpha * 0.42))
		var closed := PackedVector2Array(hex)
		closed.append(hex[0])
		draw_polyline(closed, Color(0.90, 0.98, 1.0, crack_alpha), 5.0, true)
		# 多道锯齿断裂线
		for i in range(6):
			var mid_p: Vector2 = pos.lerp(hex[i], 0.5) + Vector2(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0))
			draw_line(pos, mid_p, Color(1.0, 1.0, 1.0, crack_alpha), 3.5, true)
			draw_line(mid_p, hex[i], Color(0.75, 0.95, 1.0, crack_alpha), 2.5, true)

	# 全程：12 块旋转飞溅并受重力下坠的冰蓝发光护盾碎片
	var alpha: float = clampf(1.0 - pow(t, 1.6), 0.0, 1.0)
	for sh in fx["shards"]:
		var offset: Vector2 = sh["offset"]
		var vel: Vector2 = sh["vel"]
		var rot: float = float(sh["rot"]) + float(sh["rot_spd"]) * t
		var sz: float = float(sh["size"]) * (0.65 + 0.35 * alpha)
		var cur: Vector2 = pos + offset + vel * t + Vector2(0.0, 420.0 * t * t)
		var poly := PackedVector2Array([
			cur + Vector2(0.0, -sz).rotated(rot),
			cur + Vector2(sz * 0.72, sz * 0.22).rotated(rot),
			cur + Vector2(-sz * 0.25, sz * 0.85).rotated(rot),
			cur + Vector2(-sz * 0.80, -sz * 0.15).rotated(rot)
		])
		draw_colored_polygon(poly, Color(0.28, 0.78, 1.0, alpha * 0.92))
		var outline := PackedVector2Array(poly)
		outline.append(poly[0])
		draw_polyline(outline, Color(0.92, 0.99, 1.0, alpha), 2.0, true)


func _draw_blood_burst(pos: Vector2, t: float, fx: Dictionary) -> void:
	var alpha: float = 1.0 - t
	var r: float = lerpf(24.0, 108.0, 1.0 - pow(1.0 - t, 2.0))
	draw_arc(pos, r, 0.0, TAU, 32, Color(0.92, 0.14, 0.28, alpha * 0.92), 6.0 * alpha + 1.5, true)
	draw_circle(pos, r * 0.55, Color(0.75, 0.06, 0.18, alpha * 0.25))
	for d in fx["drops"]:
		var vel: Vector2 = d["vel"]
		var cur: Vector2 = pos + vel * t + Vector2(0.0, 190.0 * t * t)
		draw_circle(cur, float(d["radius"]) * alpha, Color(0.98, 0.24, 0.38, alpha))


func _draw_power_surge(pos: Vector2, t: float, fx: Dictionary) -> void:
	var intense: bool = bool(fx["intense"])
	var alpha: float = clampf(sin(t * PI) * 1.3, 0.0, 1.0)
	var col_w: float = (132.0 if intense else 96.0) * (0.7 + 0.3 * sin(t * PI))
	var col_h: float = 250.0 if intense else 200.0
	var rect := Rect2(pos.x - col_w * 0.5, pos.y - col_h * 0.65, col_w, col_h)
	draw_rect(rect, Color(0.98, 0.68, 0.14, alpha * (0.30 if intense else 0.22)))
	draw_rect(Rect2(pos.x - col_w * 0.22, pos.y - col_h * 0.65, col_w * 0.44, col_h), Color(1.0, 0.95, 0.72, alpha * 0.38))

	# 脚底扩散能量环
	var ring_r: float = lerpf(36.0, 138.0 if intense else 108.0, t)
	draw_arc(pos + Vector2(0.0, 56.0), ring_r, 0.0, TAU, 32, Color(1.0, 0.78, 0.22, (1.0 - t) * 0.9), 4.0, true)

	# 升腾火星
	for em in fx["embers"]:
		var p := Vector2(pos.x + float(em["x_off"]), pos.y + float(em["y_off"]) - float(em["rise"]) * t)
		var e_alpha: float = clampf(1.0 - t, 0.0, 1.0)
		draw_circle(p, float(em["r"]) * e_alpha, Color(1.0, 0.88, 0.32, e_alpha))


func _draw_exhaust_burn(pos: Vector2, t: float, fx: Dictionary) -> void:
	var alpha: float = clampf(1.0 - t, 0.0, 1.0)
	var ring_r: float = lerpf(24.0, 96.0, 1.0 - pow(1.0 - t, 2.0))
	draw_arc(pos, ring_r, 0.0, TAU, 28, Color(0.92, 0.26, 0.58, alpha * 0.85), 5.0 * alpha + 1.0, true)
	draw_circle(pos, ring_r * 0.45, Color(0.32, 0.08, 0.24, alpha * 0.32))
	for a in fx["ashes"]:
		var vel: Vector2 = a["vel"]
		var cur: Vector2 = pos + vel * t
		var col: Color = Color(0.98, 0.42, 0.68, alpha) if bool(a["is_ember"]) else Color(0.38, 0.32, 0.42, alpha * 0.9)
		draw_circle(cur, float(a["r"]) * (0.4 + 0.6 * alpha), col)


static func _make_hex_points(center: Vector2, radius: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(6):
		var a: float = -PI * 0.5 + (TAU / 6.0) * float(i)
		pts.append(center + Vector2(cos(a), sin(a)) * radius)
	return pts
