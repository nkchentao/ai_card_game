class_name CardFlightLayer
extends Control

## 卡牌全轨迹飞行演出层（非阻塞替身卡牌）：
## 1. 打出攻击/技能牌 -> 飞向战场闪光 -> 旋缩飞入右下角弃牌堆
## 2. 自身消耗 / 燃烧契约选牌消耗 -> 紫红焚烧灰烬 -> 飞入右下角消耗堆
## 3. 能力牌（如撕裂） -> 放大闪金飞向英雄融入吸收
## 4. 回合结束 -> 剩余手牌依次错峰划弧飞入右下角弃牌堆
## 5. 洗牌重洗 -> 暗金卡背队列从弃牌堆划高弧线飞回左下抽牌堆
## 6. 状态牌生成 -> 屏幕中央弹性弹出清晰亮相停留 -> 弧线飞入抽牌堆 / 弃牌堆 / 手牌

const CREATED_SHOWCASE_DURATION: float = 0.96

var _active_flights: Array[Dictionary] = []


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 210


func get_active_flight_count() -> int:
	return _active_flights.size()


func _process(delta: float) -> void:
	if _active_flights.is_empty():
		return
	var i: int = _active_flights.size() - 1
	while i >= 0:
		var fl: Dictionary = _active_flights[i]
		var delay_left: float = float(fl["delay"])
		if delay_left > 0.0:
			fl["delay"] = delay_left - delta
			i -= 1
			continue

		var node: Control = fl["node"]
		if not is_instance_valid(node):
			_active_flights.remove_at(i)
			i -= 1
			continue

		if not bool(fl["started"]):
			fl["started"] = true
			node.visible = true

		fl["elapsed"] = float(fl["elapsed"]) + delta
		var dur: float = maxf(0.01, float(fl["duration"]))
		var raw_t: float = clampf(float(fl["elapsed"]) / dur, 0.0, 1.0)
		var kind: String = str(fl["kind"])

		if kind == "play_to_discard":
			_step_two_stage_flight(fl, node, raw_t)
		elif kind == "exhaust":
			_step_exhaust_flight(fl, node, raw_t)
		elif kind == "power_absorb":
			_step_power_flight(fl, node, raw_t)
		elif kind == "created_showcase":
			_step_created_showcase_flight(fl, node, raw_t)
		else:
			_step_bezier_flight(fl, node, raw_t)

		if raw_t >= 1.0:
			var cb: Callable = fl.get("on_arrive", Callable())
			if cb.is_valid():
				cb.call()
			node.queue_free()
			_active_flights.remove_at(i)
		i -= 1


func fly_play_to_discard(
		def: CardDefinition,
		card_db: CardDatabase,
		desc: String,
		start_global: Vector2,
		start_rot: float,
		start_scale: Vector2,
		mid_global: Vector2,
		discard_global: Vector2,
		on_arrive: Callable = Callable(),
		delay_sec: float = 0.0
	) -> void:
	var ghost: CardView = _spawn_ghost_card(def, card_db, desc, start_global, start_rot, start_scale)
	ghost.set_card_state(false, true, "", true)
	var d: float = maxf(0.0, delay_sec)
	if d > 0.001:
		ghost.visible = false
	_active_flights.append({
		"kind": "play_to_discard",
		"node": ghost,
		"delay": d,
		"started": d <= 0.001,
		"elapsed": 0.0,
		"duration": 0.44,
		"p0": start_global - global_position,
		"pm": mid_global - global_position,
		"p2": discard_global - global_position,
		"start_rot": start_rot,
		"end_rot": 26.0,
		"start_scale": start_scale,
		"on_arrive": on_arrive
	})


func fly_to_exhaust(
		def: CardDefinition,
		card_db: CardDatabase,
		desc: String,
		start_global: Vector2,
		start_rot: float,
		start_scale: Vector2,
		exhaust_global: Vector2,
		on_arrive: Callable = Callable(),
		delay_sec: float = 0.0
	) -> void:
	var ghost: CardView = _spawn_ghost_card(def, card_db, desc, start_global, start_rot, start_scale)
	var d: float = maxf(0.0, delay_sec)
	if d > 0.001:
		ghost.visible = false
	var p0: Vector2 = start_global - global_position
	var p2: Vector2 = exhaust_global - global_position
	var pm: Vector2 = p0 + Vector2(0.0, -78.0)
	_active_flights.append({
		"kind": "exhaust",
		"node": ghost,
		"delay": d,
		"started": d <= 0.001,
		"elapsed": 0.0,
		"duration": 0.50,
		"p0": p0,
		"pm": pm,
		"p2": p2,
		"start_rot": start_rot,
		"start_scale": start_scale,
		"on_arrive": on_arrive
	})


func fly_power_to_hero(
		def: CardDefinition,
		card_db: CardDatabase,
		desc: String,
		start_global: Vector2,
		start_rot: float,
		start_scale: Vector2,
		hero_global: Vector2,
		on_arrive: Callable = Callable(),
		delay_sec: float = 0.0
	) -> void:
	var ghost: CardView = _spawn_ghost_card(def, card_db, desc, start_global, start_rot, start_scale)
	ghost.set_card_state(true, true, "能力激活")
	var d: float = maxf(0.0, delay_sec)
	if d > 0.001:
		ghost.visible = false
	var p0: Vector2 = start_global - global_position
	var p2: Vector2 = hero_global - global_position
	_active_flights.append({
		"kind": "power_absorb",
		"node": ghost,
		"delay": d,
		"started": d <= 0.001,
		"elapsed": 0.0,
		"duration": 0.54,
		"p0": p0,
		"p2": p2,
		"start_rot": start_rot,
		"start_scale": start_scale,
		"on_arrive": on_arrive
	})


func fly_discard_batch(
		snapshots: Array[Dictionary],
		card_db: CardDatabase,
		discard_global: Vector2,
		on_each_arrive: Callable = Callable()
	) -> void:
	for idx in range(snapshots.size()):
		var snap: Dictionary = snapshots[idx]
		var def: CardDefinition = snap["def"]
		var desc: String = str(snap.get("desc", ""))
		var start_g: Vector2 = snap["center_global"]
		var start_r: float = float(snap.get("rotation_deg", 0.0))
		var start_s: Vector2 = snap.get("scale", Vector2.ONE)
		var ghost: CardView = _spawn_ghost_card(def, card_db, desc, start_g, start_r, start_s)
		ghost.visible = true

		var p0: Vector2 = start_g - global_position
		var p2: Vector2 = discard_global - global_position
		var p1: Vector2 = p0.lerp(p2, 0.45) + Vector2(0.0, -90.0)
		_active_flights.append({
			"kind": "bezier",
			"node": ghost,
			"delay": float(idx) * 0.045,
			"started": false,
			"elapsed": 0.0,
			"duration": 0.34,
			"p0": p0,
			"p1": p1,
			"p2": p2,
			"start_rot": start_r,
			"end_rot": 34.0,
			"start_scale": start_s,
			"end_scale": Vector2(0.18, 0.18),
			"fade_end": true,
			"on_arrive": on_each_arrive
		})


func fly_reshuffle_discard_to_draw(
		discard_global: Vector2,
		draw_global: Vector2,
		count: int = 5,
		on_arrive: Callable = Callable(),
		delay_sec: float = 0.0
	) -> void:
	var n: int = clampi(count, 3, 7)
	var base_d: float = maxf(0.0, delay_sec)
	var p0: Vector2 = discard_global - global_position
	var p2: Vector2 = draw_global - global_position
	var mid: Vector2 = (p0 + p2) * 0.5
	for i in range(n):
		var back := _CardBackMini.new()
		add_child(back)
		back.visible = false
		back.position = p0 - back.size * 0.5
		var arch: float = 135.0 + float(i % 3) * 26.0
		var p1 := Vector2(mid.x, minf(p0.y, p2.y) - arch)
		_active_flights.append({
			"kind": "bezier",
			"node": back,
			"delay": base_d + float(i) * 0.05,
			"started": false,
			"elapsed": 0.0,
			"duration": 0.42,
			"p0": p0,
			"p1": p1,
			"p2": p2,
			"start_rot": 24.0,
			"end_rot": -28.0,
			"start_scale": Vector2(0.72, 0.72),
			"end_scale": Vector2(0.55, 0.55),
			"fade_end": false,
			"on_arrive": on_arrive if i == n - 1 else Callable()
		})


func fly_created_card_showcase(
		def: CardDefinition,
		card_db: CardDatabase,
		desc: String,
		showcase_global: Vector2,
		dest_global: Vector2,
		dest_pile: String = "discard",
		on_arrive: Callable = Callable(),
		delay_sec: float = 0.0,
		is_upgraded: bool = false
	) -> void:
	## 1:1 复刻《杀戮尖塔》生成状态牌演出：先在屏幕中央清晰亮相停留片刻，再沿弧线飞入抽牌堆 / 弃牌堆 / 手牌！
	if def == null:
		return
	var ghost: CardView = _spawn_ghost_card(def, card_db, desc, showcase_global, 0.0, Vector2(0.24, 0.24), is_upgraded)
	var d: float = maxf(0.0, delay_sec)
	if d > 0.001:
		ghost.visible = false
	var p_mid: Vector2 = showcase_global - global_position
	var p_dest: Vector2 = dest_global - global_position
	var end_rot: float = 0.0
	var end_sc := Vector2(0.90, 0.90)
	if dest_pile == "draw":
		end_rot = -30.0
		end_sc = Vector2(0.16, 0.16)
	elif dest_pile == "discard":
		end_rot = 30.0
		end_sc = Vector2(0.16, 0.16)
	_active_flights.append({
		"kind": "created_showcase",
		"node": ghost,
		"delay": d,
		"started": d <= 0.001,
		"elapsed": 0.0,
		"duration": CREATED_SHOWCASE_DURATION,
		"pm": p_mid,
		"p2": p_dest,
		"dest_pile": dest_pile,
		"end_rot": end_rot,
		"end_scale": end_sc,
		"is_status": (def.type == "status"),
		"on_arrive": on_arrive
	})


func _spawn_ghost_card(def: CardDefinition, card_db: CardDatabase, desc: String, center_global: Vector2, rot_deg: float, sc: Vector2, is_upgraded: bool = false) -> CardView:
	var cv := CardView.new()
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.custom_minimum_size = HandArcLayout.CARD_SIZE
	cv.size = HandArcLayout.CARD_SIZE
	cv.pivot_offset = HandArcLayout.CARD_SIZE * 0.5
	cv.setup(def, card_db, desc, -1, -1, "", is_upgraded)
	add_child(cv)
	cv.position = (center_global - global_position) - cv.size * 0.5
	cv.rotation_degrees = rot_deg
	cv.scale = sc
	return cv


func _step_two_stage_flight(fl: Dictionary, node: Control, t: float) -> void:
	var p0: Vector2 = fl["p0"]
	var pm: Vector2 = fl["pm"]
	var p2: Vector2 = fl["p2"]
	var start_rot: float = float(fl["start_rot"])
	var start_scale: Vector2 = fl["start_scale"]

	if t < 0.36:
		# 阶段 1：高速飞抵战场中央并放大亮显
		var u: float = 1.0 - pow(1.0 - (t / 0.36), 3.0)
		var pos: Vector2 = p0.lerp(pm, u)
		node.position = pos - node.size * 0.5
		node.scale = start_scale.lerp(Vector2(1.06, 1.06), u)
		node.rotation_degrees = lerpf(start_rot, 0.0, u)
		node.modulate = Color(1.18, 1.15, 1.05, 1.0)
	else:
		# 阶段 2：划弧线旋缩飞入右下角弃牌堆
		var u: float = clampf((t - 0.36) / 0.64, 0.0, 1.0)
		var ease_in: float = u * u
		var ctrl: Vector2 = pm.lerp(p2, 0.5) + Vector2(60.0, -70.0)
		var pos: Vector2 = _quad_bezier(pm, ctrl, p2, ease_in)
		node.position = pos - node.size * 0.5
		node.scale = Vector2(1.06, 1.06).lerp(Vector2(0.16, 0.16), ease_in)
		node.rotation_degrees = lerpf(0.0, float(fl["end_rot"]), ease_in)
		node.modulate = Color(1.0, 1.0, 1.0, 1.0 - maxf(0.0, (u - 0.65) / 0.35))


func _step_exhaust_flight(fl: Dictionary, node: Control, t: float) -> void:
	var p0: Vector2 = fl["p0"]
	var pm: Vector2 = fl["pm"]
	var p2: Vector2 = fl["p2"]
	var start_rot: float = float(fl["start_rot"])
	var start_scale: Vector2 = fl["start_scale"]

	if t < 0.35:
		var u: float = t / 0.35
		var pos: Vector2 = p0.lerp(pm, 1.0 - pow(1.0 - u, 2.0))
		var shake := Vector2(sin(u * 42.0) * 5.0, 0.0)
		node.position = pos + shake - node.size * 0.5
		node.scale = start_scale.lerp(Vector2(1.08, 1.08), u)
		node.rotation_degrees = lerpf(start_rot, 0.0, u)
		node.modulate = Color(1.0, 1.0, 1.0, 1.0).lerp(Color(1.45, 0.42, 0.72, 1.0), u)
	else:
		var u: float = clampf((t - 0.35) / 0.65, 0.0, 1.0)
		var ease_in: float = u * u
		var ctrl: Vector2 = pm.lerp(p2, 0.45) + Vector2(40.0, -90.0)
		var pos: Vector2 = _quad_bezier(pm, ctrl, p2, ease_in)
		node.position = pos - node.size * 0.5
		node.scale = Vector2(1.08, 1.08).lerp(Vector2(0.12, 0.12), ease_in)
		node.rotation_degrees = lerpf(0.0, -38.0, ease_in)
		node.modulate = Color(1.35, 0.35, 0.65, 1.0 - u * 0.85)


func _step_power_flight(fl: Dictionary, node: Control, t: float) -> void:
	var p0: Vector2 = fl["p0"]
	var p2: Vector2 = fl["p2"]
	var ctrl: Vector2 = p0.lerp(p2, 0.5) + Vector2(0.0, -110.0)
	var ease_t: float = 1.0 - pow(1.0 - t, 2.4)
	var pos: Vector2 = _quad_bezier(p0, ctrl, p2, ease_t)
	node.position = pos - node.size * 0.5
	var sc_val: float = lerpf(1.18, 0.14, pow(t, 1.6))
	node.scale = Vector2(sc_val, sc_val)
	node.rotation_degrees = lerpf(float(fl["start_rot"]), 0.0, ease_t)
	node.modulate = Color(1.45, 1.25, 0.55, clampf(1.0 - maxf(0.0, (t - 0.55) / 0.45), 0.0, 1.0))


func _step_created_showcase_flight(fl: Dictionary, node: Control, t: float) -> void:
	## 三段式中央亮相飞行：0.00~0.22 弹性弹出 -> 0.22~0.62 清晰定格展示 -> 0.62~1.00 划弧飞入抽/弃牌堆或手牌
	var pm: Vector2 = fl["pm"]
	var p2: Vector2 = fl["p2"]
	var dest_pile: String = str(fl.get("dest_pile", "discard"))
	var end_rot: float = float(fl.get("end_rot", 0.0))
	var end_sc: Vector2 = fl.get("end_scale", Vector2(0.16, 0.16))
	var is_status: bool = bool(fl.get("is_status", true))

	if t < 0.22:
		var u: float = clampf(t / 0.22, 0.0, 1.0)
		# EaseOutBack 柔和弹性亮相，快速放大至 1.06 再回弹到 1.00
		var c1: float = 1.65
		var c3: float = c1 + 1.0
		var back_u: float = 1.0 + c3 * pow(u - 1.0, 3.0) + c1 * pow(u - 1.0, 2.0)
		var sc_v: float = lerpf(0.24, 1.02, back_u)
		var rise_y: float = lerpf(26.0, 0.0, 1.0 - pow(1.0 - u, 3.0))
		node.position = (pm + Vector2(0.0, rise_y)) - node.size * 0.5
		node.scale = Vector2(sc_v, sc_v)
		node.rotation_degrees = lerpf(-8.0, 0.0, u)
		var tint: Color = Color(1.22, 0.92, 1.15, u) if is_status else Color(1.12, 1.12, 1.05, u)
		node.modulate = tint.lerp(Color.WHITE, u * 0.7)
		node.modulate.a = clampf(u * 2.4, 0.0, 1.0)
	elif t < 0.62:
		var u: float = clampf((t - 0.22) / 0.40, 0.0, 1.0)
		var float_y: float = sin(u * PI) * -5.0
		node.position = (pm + Vector2(0.0, float_y)) - node.size * 0.5
		node.scale = Vector2(1.02, 1.02)
		node.rotation_degrees = 0.0
		node.modulate = Color(1.06, 0.98, 1.04, 1.0) if is_status else Color.WHITE
	else:
		var u: float = clampf((t - 0.62) / 0.38, 0.0, 1.0)
		var ease_in: float = u * u
		var arch_x: float = -70.0 if dest_pile == "draw" else (70.0 if dest_pile == "discard" else 0.0)
		var arch_y: float = -85.0 if dest_pile != "hand" else -35.0
		var ctrl: Vector2 = pm.lerp(p2, 0.48) + Vector2(arch_x, arch_y)
		var pos: Vector2 = _quad_bezier(pm, ctrl, p2, ease_in)
		node.position = pos - node.size * 0.5
		node.scale = Vector2(1.02, 1.02).lerp(end_sc, ease_in)
		node.rotation_degrees = lerpf(0.0, end_rot, ease_in)
		if dest_pile == "hand":
			node.modulate = Color(1.0, 1.0, 1.0, 1.0 - maxf(0.0, (u - 0.80) / 0.20))
		else:
			node.modulate = Color(1.0, 1.0, 1.0, 1.0 - maxf(0.0, (u - 0.68) / 0.32))


func _step_bezier_flight(fl: Dictionary, node: Control, t: float) -> void:
	var ease_t: float = t * t * (3.0 - 2.0 * t)
	var pos: Vector2 = _quad_bezier(fl["p0"], fl["p1"], fl["p2"], ease_t)
	node.position = pos - node.size * 0.5
	node.rotation_degrees = lerpf(float(fl["start_rot"]), float(fl["end_rot"]), ease_t)
	node.scale = (fl["start_scale"] as Vector2).lerp(fl["end_scale"], ease_t)
	if bool(fl.get("fade_end", false)):
		node.modulate.a = clampf(1.0 - maxf(0.0, (t - 0.72) / 0.28), 0.0, 1.0)


static func _quad_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var u: float = 1.0 - t
	return (u * u) * p0 + (2.0 * u * t) * p1 + (t * t) * p2


class _CardBackMini extends Control:
	## 洗牌重洗时从弃牌堆飞回抽牌堆的暗金纹章卡背（全矢量绘制，零字体依赖）
	func _init() -> void:
		custom_minimum_size = Vector2(68, 96)
		size = Vector2(68, 96)
		pivot_offset = Vector2(34, 48)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("#1e1b2e")
		bg.border_color = Color("#f59e0b")
		bg.set_border_width_all(2)
		bg.set_corner_radius_all(8)
		bg.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
		bg.shadow_size = 6
		draw_style_box(bg, rect)
		var c: Vector2 = size * 0.5
		var star := PackedVector2Array([
			c + Vector2(0, -16), c + Vector2(5, -5), c + Vector2(14, 0), c + Vector2(5, 5),
			c + Vector2(0, 16), c + Vector2(-5, 5), c + Vector2(-14, 0), c + Vector2(-5, -5),
		])
		draw_colored_polygon(star, Color("#fbbf24"))
		draw_polyline(star + PackedVector2Array([star[0]]), Color("#fef3c7"), 1.5, true)
