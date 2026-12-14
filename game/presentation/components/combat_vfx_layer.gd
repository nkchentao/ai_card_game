class_name CombatVFXLayer
extends Control

## 高质感纯数据可配置 2D 战斗特效层：
## 1) 保留基础通用受击/格挡/破盾/放血/战意/消耗焚烧接口；
## 2) 新增 play_preset(preset_def, anchors) 数据驱动组合渲染器，支持 12 种通用原语 + 柔和闪屏 + 震屏信号。

signal screen_shake_requested(intensity: float, duration: float)

var _fx_list: Array[Dictionary] = []
var _flash_list: Array[Dictionary] = []


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 190


func _process(delta: float) -> void:
	if _fx_list.is_empty() and _flash_list.is_empty():
		return
	var i: int = _fx_list.size() - 1
	while i >= 0:
		var fx: Dictionary = _fx_list[i]
		fx["elapsed"] = float(fx["elapsed"]) + delta
		var total_time: float = float(fx.get("delay", 0.0)) + float(fx["duration"])
		if float(fx["elapsed"]) >= total_time:
			_fx_list.remove_at(i)
		i -= 1

	var j: int = _flash_list.size() - 1
	while j >= 0:
		var fl: Dictionary = _flash_list[j]
		fl["elapsed"] = float(fl["elapsed"]) + delta
		if float(fl["elapsed"]) >= float(fl["duration"]):
			_flash_list.remove_at(j)
		j -= 1

	queue_redraw()


func get_active_effect_count() -> int:
	return _fx_list.size() + _flash_list.size()


func has_active_effect_kind(kind_name: String, expected_style: String = "") -> bool:
	for fx in _fx_list:
		if str(fx.get("kind", "")) == kind_name:
			if expected_style.is_empty() or str(fx.get("style", "")) == expected_style:
				return true
	return false


## === 数据驱动组合特效预设入口（卡牌与特效完全分离） ===

func play_preset(preset: Dictionary, anchors: Dictionary, extra_delay: float = 0.0) -> void:
	if preset.is_empty():
		return

	# 1. 可选震屏信号
	var shake_cfg: Variant = preset.get("screen_shake", null)
	if shake_cfg is Dictionary:
		var intensity: float = float((shake_cfg as Dictionary).get("intensity", 0.0))
		var dur: float = float((shake_cfg as Dictionary).get("duration", 0.2))
		if intensity > 0.0:
			screen_shake_requested.emit(intensity, dur)

	# 2. 可选柔和氛围闪屏
	var flash_cfg: Variant = preset.get("screen_flash", null)
	if flash_cfg is Dictionary:
		var col_str: String = str((flash_cfg as Dictionary).get("color", "#ffffff"))
		var fl_alpha: float = clampf(float((flash_cfg as Dictionary).get("alpha", 0.16)), 0.0, 0.38)
		var fl_dur: float = maxf(0.08, float((flash_cfg as Dictionary).get("duration", 0.22)))
		_flash_list.append({
			"color": Color(col_str),
			"alpha": fl_alpha,
			"elapsed": 0.0,
			"duration": fl_dur
		})

	# 3. 按配置图层批量实例化通用视觉原语
	var layers: Variant = preset.get("layers", [])
	if not (layers is Array):
		return
	for raw_layer in (layers as Array):
		if not (raw_layer is Dictionary):
			continue
		var layer: Dictionary = raw_layer
		var prim: String = str(layer.get("primitive", ""))
		var anchor_name: String = str(layer.get("anchor", "target"))
		var gpos: Vector2 = _resolve_anchor_pos(anchor_name, anchors)
		var local_pos: Vector2 = gpos - global_position
		_spawn_primitive(prim, local_pos, layer, maxf(0.0, extra_delay))
	queue_redraw()


func _resolve_anchor_pos(anchor_name: String, anchors: Dictionary) -> Vector2:
	if anchors.has(anchor_name):
		return anchors[anchor_name]
	if anchor_name == "target_feet" and anchors.has("target"):
		return (anchors["target"] as Vector2) + Vector2(0.0, 96.0)
	if anchor_name == "self_feet" and anchors.has("self"):
		return (anchors["self"] as Vector2) + Vector2(0.0, 96.0)
	if anchors.has("arena"):
		return anchors["arena"]
	return global_position + size * 0.5


func _spawn_primitive(prim: String, local_pos: Vector2, cfg: Dictionary, extra_delay: float = 0.0) -> void:
	var fx: Dictionary = {
		"kind": "prim_" + prim,
		"pos": local_pos,
		"delay": maxf(0.0, float(cfg.get("delay", 0.0))) + extra_delay,
		"elapsed": 0.0,
		"duration": maxf(0.12, float(cfg.get("duration", 0.55))),
		"radius": float(cfg.get("radius", 130.0)),
		"height": float(cfg.get("height", 280.0)),
		"flatten_y": clampf(float(cfg.get("flatten_y", 1.0)), 0.25, 1.2),
		"count": maxi(1, int(cfg.get("count", 8))),
		"rings": maxi(1, int(cfg.get("rings", 2))),
		"mode": str(cfg.get("mode", "burst")),
		"color": Color(str(cfg.get("color", "#fb923c"))),
		"accent": Color(str(cfg.get("accent_color", "#fef08a")))
	}

	match prim:
		"ground_quake":
			var cracks: Array[Dictionary] = []
			var rocks: Array[Dictionary] = []
			var cnt: int = int(fx["count"])
			var rad: float = float(fx["radius"])
			for i in range(cnt):
				var ang: float = (TAU / float(cnt)) * float(i) + randf_range(-0.22, 0.22)
				var len_scale: float = randf_range(0.75, 1.15)
				var pts: Array[Vector2] = [Vector2.ZERO]
				var segs: int = 4
				for s in range(1, segs + 1):
					var frac: float = float(s) / float(segs)
					var jitter: float = randf_range(-16.0, 16.0) * (1.0 - frac * 0.35)
					var px: float = cos(ang) * rad * len_scale * frac + sin(ang) * jitter
					var py: float = (sin(ang) * rad * len_scale * frac - cos(ang) * jitter) * 0.44
					pts.append(Vector2(px, py))
				cracks.append({"pts": pts, "width": randf_range(3.5, 6.2)})
			for _r in range(cnt + 4):
				var a2: float = randf_range(0.0, TAU)
				var spd: float = randf_range(120.0, 290.0)
				rocks.append({
					"offset": Vector2(cos(a2) * randf_range(12.0, rad * 0.55), sin(a2) * randf_range(6.0, rad * 0.25)),
					"vel": Vector2(cos(a2) * spd * 0.72, -randf_range(190.0, 360.0)),
					"rot": randf_range(0.0, TAU),
					"rot_spd": randf_range(-10.0, 10.0),
					"sz": randf_range(8.0, 16.0)
				})
			fx["cracks"] = cracks
			fx["rocks"] = rocks

		"fire_pillar":
			var tongues: Array[Dictionary] = []
			var cnt: int = int(fx["count"])
			var rad: float = float(fx["radius"])
			for i in range(cnt):
				var frac: float = (float(i) / maxf(1.0, float(cnt - 1))) - 0.5 if cnt > 1 else 0.0
				tongues.append({
					"x_off": frac * rad * 1.15 + randf_range(-8.0, 8.0),
					"w": randf_range(rad * 0.26, rad * 0.46),
					"h_scale": randf_range(0.76, 1.16),
					"phase": randf_range(0.0, TAU),
					"freq": randf_range(7.0, 12.0)
				})
			fx["tongues"] = tongues

		"lightning_strike":
			var bolts: Array[Dictionary] = []
			var cnt: int = int(fx["count"])
			var h: float = float(fx["height"])
			for b in range(cnt):
				var x_top: float = randf_range(-70.0, 70.0)
				var segs: int = 8
				var pts: Array[Vector2] = []
				for s in range(segs + 1):
					var frac: float = float(s) / float(segs)
					var x_base: float = lerpf(x_top, randf_range(-14.0, 14.0), frac)
					var jitter: float = 0.0 if (s == 0 or s == segs) else randf_range(-28.0, 28.0)
					pts.append(Vector2(x_base + jitter, lerpf(-h, 24.0, frac)))
				bolts.append({
					"pts": pts,
					"delay_frac": float(b) * 0.14,
					"width": 9.0 if b == 0 else 5.5
				})
			fx["bolts"] = bolts

		"slash_flurry":
			var slashes: Array[Dictionary] = []
			var cnt: int = int(fx["count"])
			var base_angles: Array[float] = [-0.62, 0.58, -0.18, 0.92, -0.98]
			for i in range(cnt):
				slashes.append({
					"tilt": base_angles[i % base_angles.size()] + randf_range(-0.14, 0.14),
					"flip": 1.0 if (i % 2 == 0) else -1.0,
					"offset": Vector2(randf_range(-26.0, 26.0), randf_range(-28.0, 28.0)),
					"delay_frac": float(i) * (0.36 / float(maxi(1, cnt)))
				})
			fx["slashes"] = slashes

		"ember_nova":
			var particles: Array[Dictionary] = []
			var cnt: int = int(fx["count"])
			var rad: float = float(fx["radius"])
			var mode: String = str(fx["mode"])
			for _i in range(cnt):
				var ang: float = randf_range(0.0, TAU)
				var vel: Vector2
				var start_off: Vector2
				if mode == "rise":
					start_off = Vector2(randf_range(-rad * 0.72, rad * 0.72), randf_range(-20.0, 48.0))
					vel = Vector2(randf_range(-42.0, 42.0), -randf_range(160.0, 340.0))
				elif mode == "fountain":
					start_off = Vector2(randf_range(-rad * 0.45, rad * 0.45), randf_range(-10.0, 12.0))
					vel = Vector2(randf_range(-220.0, 220.0), -randf_range(190.0, 390.0))
				else:
					start_off = Vector2.ZERO
					vel = Vector2(cos(ang), sin(ang)) * randf_range(rad * 0.9, rad * 2.2)
				particles.append({
					"off": start_off,
					"vel": vel,
					"r": randf_range(3.5, 8.8),
					"hot": randf() > 0.42
				})
			fx["particles"] = particles

		"card_shatter":
			var shards: Array[Dictionary] = []
			var cnt: int = int(fx["count"])
			for i in range(cnt):
				var gx: float = (float(i % 4) - 1.5) * 28.0 + randf_range(-8.0, 8.0)
				var gy: float = (float(int(i / 4)) - 1.5) * 38.0 + randf_range(-10.0, 10.0)
				var out_dir: Vector2 = Vector2(gx, gy).normalized()
				if out_dir.length() < 0.1:
					out_dir = Vector2(randf_range(-1.0, 1.0), -1.0).normalized()
				shards.append({
					"off": Vector2(gx, gy),
					"vel": out_dir * randf_range(75.0, 210.0) + Vector2(0.0, -randf_range(85.0, 220.0)),
					"rot": randf_range(0.0, TAU),
					"rot_spd": randf_range(-10.0, 10.0),
					"sz": randf_range(10.0, 19.0),
					"ember": randf() > 0.45
				})
			fx["shards"] = shards

	_fx_list.append(fx)


## === 基础战斗通用接口（向后兼容） ===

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
		"delay": 0.0,
		"elapsed": 0.0,
		"duration": 0.42 if heavy else 0.34,
		"heavy": heavy,
		"from_left": from_left,
		"sparks": sparks
	})
	queue_redraw()


func play_attack_projectile(from_global: Vector2, to_global: Vector2, style: String = "sword_wave", heavy: bool = false, duration: float = 0.24) -> void:
	## 强视觉关联的连贯攻击飞行特效：
	## - "sword_wave": 英雄挥斩发出的弯月剑气波（带多层残影与火花）从攻击者劈向受击者；
	## - "enemy_claw": 怪物近战挥出的猩红三连爪气波从怪物扑斩向英雄；
	## - "enemy_ranged": 怪物远程发射的高能激光/魔法弹道（带能量流束与拖尾火星）直击英雄！
	var p_from: Vector2 = from_global - global_position
	var p_to: Vector2 = to_global - global_position
	var sparks: Array[Dictionary] = []
	var sp_cnt: int = 12 if heavy else 8
	for i in range(sp_cnt):
		sparks.append({
			"t_off": float(i) / float(maxi(1, sp_cnt)),
			"lat": randf_range(-24.0, 24.0),
			"r": randf_range(2.5, 5.5 if heavy else 4.2)
		})
	_fx_list.append({
		"kind": "attack_projectile",
		"pos": p_to,
		"from_pos": p_from,
		"to_pos": p_to,
		"style": style,
		"heavy": heavy,
		"delay": 0.0,
		"elapsed": 0.0,
		"duration": maxf(0.16, duration),
		"sparks": sparks
	})
	queue_redraw()


func play_arrow_flight(from_global: Vector2, to_global: Vector2, is_return: bool = false, delay_sec: float = 0.0) -> void:
	## 愚者实体翠金羽箭专属破空射出（is_return=false）与高抛弧线拔箭飞回箭袋（is_return=true）动画
	var p_from: Vector2 = from_global - global_position
	var p_to: Vector2 = to_global - global_position
	_fx_list.append({
		"kind": "arrow_flight",
		"pos": p_to,
		"from_pos": p_from,
		"to_pos": p_to,
		"is_return": is_return,
		"delay": maxf(0.0, delay_sec),
		"elapsed": 0.0,
		"duration": 0.30 if is_return else 0.20
	})
	queue_redraw()


func play_shield_gain(global_pos: Vector2) -> void:
	var local_pos: Vector2 = global_pos - global_position
	_fx_list.append({
		"kind": "shield_gain",
		"pos": local_pos,
		"delay": 0.0,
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
		"delay": 0.0,
		"elapsed": 0.0,
		"duration": 0.40,
		"sparks": sparks
	})
	queue_redraw()


func play_shield_shatter(global_pos: Vector2) -> void:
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
		"delay": 0.0,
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
		"delay": 0.0,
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
		"delay": 0.0,
		"elapsed": 0.0,
		"duration": 0.68 if intense else 0.56,
		"intense": intense,
		"embers": embers
	})
	queue_redraw()


func play_exhaust_burn(global_pos: Vector2) -> void:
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
		"delay": 0.0,
		"elapsed": 0.0,
		"duration": 0.58,
		"ashes": ashes
	})
	queue_redraw()


func play_aoe_sweep(
		origin_global: Vector2,
		target_globals: Array[Vector2],
		style: String = "cleave",
		heavy: bool = false,
		wave_idx: int = 0
	) -> void:
	## Phase 6.3.8 群杀卡牌专属全敌阵同步大特效（彻底告别单体剑气挨个打怪！）：
	## 支持 5 种风格：cleave(旋风巨刃横扫) / dagger_rain(暴雨飞刀齐射) / thunder(天罚连锁雷霆) / fire_wave(烈焰焚天爆浪) / poison_wave(剧毒瘴气风暴)
	var origin_local: Vector2 = origin_global - global_position
	var locals: Array[Vector2] = []
	var min_x: float = 99999.0
	var max_x: float = -99999.0
	var sum_y: float = 0.0
	for g in target_globals:
		var lp: Vector2 = g - global_position
		locals.append(lp)
		min_x = minf(min_x, lp.x)
		max_x = maxf(max_x, lp.x)
		sum_y += lp.y
	if locals.is_empty():
		var fallback := Vector2(size.x * 0.72, size.y * 0.44)
		locals.append(fallback)
		min_x = fallback.x - 100.0
		max_x = fallback.x + 100.0
		sum_y = fallback.y

	var avg_y: float = sum_y / float(locals.size())
	var span_left: float = minf(min_x - 120.0, origin_local.x + 90.0)
	var span_right: float = maxf(max_x + 135.0, min_x + 260.0)
	var center := Vector2((span_left + span_right) * 0.5, avg_y)

	# 1. 专属柔和瞬时氛围闪屏，立刻拉开群杀大招气场
	var flash_col: Color = Color("#fb923c")
	match style:
		"dagger_rain":
			flash_col = Color("#67e8f9")
		"thunder":
			flash_col = Color("#93c5fd")
		"fire_wave":
			flash_col = Color("#f97316")
		"poison_wave":
			flash_col = Color("#4ade80")
		_:
			flash_col = Color("#f87171") if heavy else Color("#fbbf24")
	_flash_list.append({
		"color": flash_col,
		"alpha": 0.22 if heavy else 0.14,
		"elapsed": 0.0,
		"duration": 0.22
	})

	# 2. 预生成随机粒子 / 飞刀 / 闪电折线 / 火柱数据（保证每帧丝滑稳定不闪烁）
	var extras: Dictionary = {}
	match style:
		"dagger_rain":
			var daggers: Array[Dictionary] = []
			var d_cnt: int = 16 if heavy else 12
			for i in range(d_cnt):
				var tgt_p: Vector2 = locals[i % locals.size()] + Vector2(randf_range(-62.0, 62.0), randf_range(-58.0, 52.0))
				var start_p: Vector2 = origin_local + Vector2(randf_range(-20.0, 40.0), randf_range(-110.0, 70.0))
				daggers.append({
					"start": start_p,
					"end": tgt_p + Vector2(randf_range(28.0, 64.0), randf_range(-12.0, 12.0)),
					"delay_frac": randf_range(0.0, 0.18),
					"len": randf_range(44.0, 68.0)
				})
			extras["daggers"] = daggers
		"thunder":
			var bolts: Array = []
			for tp in locals:
				var pts: Array[Vector2] = []
				var segs: int = 9
				var top_x: float = tp.x + randf_range(-44.0, 44.0)
				for s in range(segs + 1):
					var f: float = float(s) / float(segs)
					var jx: float = 0.0 if (s == 0 or s == segs) else randf_range(-30.0, 30.0)
					pts.append(Vector2(lerpf(top_x, tp.x, f) + jx, lerpf(-30.0, tp.y + 42.0, f)))
				bolts.append(pts)
			extras["bolts"] = bolts
		"fire_wave":
			var pillars: Array[Dictionary] = []
			var embers: Array[Dictionary] = []
			for i in range(10):
				var f: float = float(i) / 9.0
				pillars.append({
					"x": lerpf(span_left + 30.0, span_right - 20.0, f) + randf_range(-16.0, 16.0),
					"y": avg_y + 78.0 + randf_range(-12.0, 12.0),
					"w": randf_range(44.0, 74.0),
					"h": randf_range(190.0, 310.0 if heavy else 260.0),
					"phase": randf_range(0.0, TAU)
				})
			for _k in range(28):
				embers.append({
					"x": randf_range(span_left, span_right),
					"y": avg_y + randf_range(-50.0, 80.0),
					"vel": Vector2(randf_range(70.0, 220.0), -randf_range(130.0, 290.0)),
					"r": randf_range(3.5, 8.5)
				})
			extras["pillars"] = pillars
			extras["embers"] = embers
		"poison_wave":
			var bubbles: Array[Dictionary] = []
			for _k in range(28):
				bubbles.append({
					"x": randf_range(span_left, span_right),
					"y": avg_y + randf_range(-55.0, 75.0),
					"vel": Vector2(randf_range(40.0, 140.0), -randf_range(80.0, 210.0)),
					"r": randf_range(6.0, 16.0)
				})
			extras["bubbles"] = bubbles
		_:
			var sparks: Array[Dictionary] = []
			for _k in range(26):
				sparks.append({
					"x": randf_range(span_left + 30.0, span_right - 10.0),
					"y": avg_y + randf_range(-42.0, 42.0),
					"vel": Vector2(randf_range(90.0, 260.0), randf_range(-150.0, 150.0)),
					"r": randf_range(3.0, 7.5)
				})
			extras["sparks"] = sparks

	_fx_list.append({
		"kind": "aoe_sweep",
		"pos": center,
		"origin": origin_local,
		"targets": locals,
		"span_left": span_left,
		"span_right": span_right,
		"avg_y": avg_y,
		"style": style,
		"heavy": heavy,
		"wave_idx": wave_idx,
		"extras": extras,
		"delay": 0.0,
		"elapsed": 0.0,
		"duration": 0.56 if heavy else 0.46
	})
	queue_redraw()


## === 统一绘制调度 ===

func _draw() -> void:
	# 1. 柔和瞬时氛围光晕闪屏（置于底层不遮挡清晰主效）
	for fl in _flash_list:
		var ft: float = clampf(float(fl["elapsed"]) / maxf(0.001, float(fl["duration"])), 0.0, 1.0)
		var env: float = sin(ft * PI)
		var col: Color = fl["color"]
		col.a = float(fl["alpha"]) * env
		draw_rect(Rect2(Vector2.ZERO, size), col)

	# 2. 绘制全部活跃特效
	for fx in _fx_list:
		var delay: float = float(fx.get("delay", 0.0))
		var local_elapsed: float = float(fx["elapsed"]) - delay
		if local_elapsed < 0.0:
			continue
		var t: float = clampf(local_elapsed / maxf(0.001, float(fx["duration"])), 0.0, 1.0)
		var pos: Vector2 = fx["pos"]
		var kind: String = str(fx["kind"])
		match kind:
			"attack_projectile":
				_draw_attack_projectile(t, fx)
			"arrow_flight":
				_draw_arrow_flight(t, fx)
			"flying_sword_chase":
				_draw_flying_sword_chase(t, fx)
			"aoe_sweep":
				_draw_aoe_sweep(t, fx)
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
			# 12 种纯数据可组合通用视觉原语
			"prim_ground_quake":
				_draw_prim_ground_quake(pos, t, fx)
			"prim_meteor_slam":
				_draw_prim_meteor_slam(pos, t, fx)
			"prim_fire_pillar":
				_draw_prim_fire_pillar(pos, t, fx)
			"prim_demonic_sigil":
				_draw_prim_demonic_sigil(pos, t, fx)
			"prim_cyclone_blades":
				_draw_prim_cyclone_blades(pos, t, fx)
			"prim_lightning_strike":
				_draw_prim_lightning_strike(pos, t, fx)
			"prim_shockwave_ring":
				_draw_prim_shockwave_ring(pos, t, fx)
			"prim_slash_flurry":
				_draw_prim_slash_flurry(pos, t, fx)
			"prim_flame_ring":
				_draw_prim_flame_ring(pos, t, fx)
			"prim_fortress_dome":
				_draw_prim_fortress_dome(pos, t, fx)
			"prim_blood_vortex":
				_draw_prim_blood_vortex(pos, t, fx)
			"prim_ember_nova":
				_draw_prim_ember_nova(pos, t, fx)
			"prim_card_shatter":
				_draw_prim_card_shatter(pos, t, fx)
			"prim_card_morph":
				_draw_prim_card_morph(pos, t, fx)


## === 12 种通用可组合原语渲染实现 ===

func _draw_prim_ground_quake(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var open_t: float = clampf(t * 4.2, 0.0, 1.0)
	var fade: float = clampf(1.0 - pow(maxf(0.0, t - 0.25) / 0.75, 1.5), 0.0, 1.0)

	# 地面中心熔岩裂坑光晕
	var pit_pts: PackedVector2Array = _make_ellipse_points(pos, rad * 0.52 * open_t, rad * 0.22 * open_t, 28)
	draw_colored_polygon(pit_pts, Color(col.r, col.g, col.b, fade * 0.34))

	# 放射状发光地面裂纹
	for cr in fx["cracks"]:
		var pts_arr: Array = cr["pts"]
		var draw_cnt: int = maxi(2, int(ceil(float(pts_arr.size()) * open_t)))
		var poly := PackedVector2Array()
		for i in range(mini(draw_cnt, pts_arr.size())):
			poly.append(pos + (pts_arr[i] as Vector2))
		if poly.size() >= 2:
			var w: float = float(cr["width"])
			draw_polyline(poly, Color(0.18, 0.10, 0.06, fade * 0.85), w + 5.0, true)
			draw_polyline(poly, Color(col.r, col.g, col.b, fade * 0.95), w + 1.5, true)
			draw_polyline(poly, Color(acc.r, acc.g, acc.b, fade * 0.92), maxf(1.6, w * 0.42), true)

	# 弹飞的棱角岩石块
	var rock_alpha: float = clampf(1.0 - pow(t, 1.7), 0.0, 1.0)
	for rk in fx["rocks"]:
		var vel: Vector2 = rk["vel"]
		var cur: Vector2 = pos + (rk["offset"] as Vector2) + vel * t + Vector2(0.0, 560.0 * t * t)
		var rot: float = float(rk["rot"]) + float(rk["rot_spd"]) * t
		var sz: float = float(rk["sz"]) * (0.55 + 0.45 * rock_alpha)
		var poly := PackedVector2Array([
			cur + Vector2(0.0, -sz).rotated(rot),
			cur + Vector2(sz * 0.85, -sz * 0.1).rotated(rot),
			cur + Vector2(sz * 0.42, sz * 0.82).rotated(rot),
			cur + Vector2(-sz * 0.78, sz * 0.45).rotated(rot)
		])
		draw_colored_polygon(poly, Color(0.36, 0.30, 0.26, rock_alpha * 0.92))
		var edge := PackedVector2Array(poly)
		edge.append(poly[0])
		draw_polyline(edge, Color(col.r, col.g, col.b, rock_alpha * 0.90), 2.0, true)


func _draw_prim_meteor_slam(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var h: float = float(fx["height"])
	var impact_t: float = 0.28

	if t <= impact_t:
		var p: float = t / impact_t
		var ease_in: float = p * p
		var cur_y: float = lerpf(pos.y - h, pos.y, ease_in)
		var head := Vector2(pos.x, cur_y)
		# 下坠巨型光柱尾迹
		var tail_top := Vector2(pos.x, cur_y - 165.0)
		draw_line(tail_top, head, Color(col.r, col.g, col.b, 0.78), rad * 0.68, true)
		draw_line(tail_top + Vector2(0.0, 35.0), head, Color(acc.r, acc.g, acc.b, 0.92), rad * 0.30, true)
		draw_circle(head, rad * 0.42, Color(col.r, col.g, col.b, 0.92))
		draw_circle(head, rad * 0.22, Color(acc.r, acc.g, acc.b, 1.0))
	else:
		var post: float = (t - impact_t) / (1.0 - impact_t)
		var alpha: float = clampf(1.0 - post, 0.0, 1.0)
		var blast_r: float = lerpf(rad * 0.45, rad * 1.65, 1.0 - pow(1.0 - post, 2.5))
		draw_circle(pos, blast_r * 0.65, Color(col.r, col.g, col.b, alpha * 0.38))
		draw_circle(pos, blast_r * 0.30, Color(acc.r, acc.g, acc.b, alpha * 0.85))
		# 放射状重击星芒射线
		for i in range(8):
			var a: float = (TAU / 8.0) * float(i) + 0.2
			var p2: Vector2 = pos + Vector2(cos(a), sin(a)) * blast_r
			draw_line(pos, p2, Color(acc.r, acc.g, acc.b, alpha * 0.92), 6.0 * alpha + 1.5, true)


func _draw_prim_fire_pillar(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var h: float = float(fx["height"])
	var rise_t: float = clampf(t * 3.6, 0.0, 1.0)
	var env: float = clampf(sin(t * PI) * 1.45, 0.0, 1.0)
	var cur_h: float = h * (0.35 + 0.65 * rise_t)

	# 底部热浪椭圆底座
	var base_pts: PackedVector2Array = _make_ellipse_points(pos, rad * 1.08, rad * 0.36, 28)
	draw_colored_polygon(base_pts, Color(col.r, col.g, col.b, env * 0.42))

	# 主炎柱外层辉光 + 炽白内芯
	var outer_w: float = rad * 1.45 * (0.78 + 0.22 * sin(t * 18.0))
	var outer_rect := Rect2(pos.x - outer_w * 0.5, pos.y - cur_h, outer_w, cur_h)
	draw_rect(outer_rect, Color(col.r, col.g, col.b, env * 0.28))

	# 多条摇曳升腾火焰舌
	for tg in fx["tongues"]:
		var x_base: float = pos.x + float(tg["x_off"])
		var w: float = float(tg["w"]) * (0.65 + 0.35 * env)
		var th: float = cur_h * float(tg["h_scale"])
		var phase: float = float(tg["phase"])
		var freq: float = float(tg["freq"])
		var sway1: float = sin(t * freq + phase) * 18.0
		var sway2: float = cos(t * freq * 1.2 + phase) * 22.0
		var poly := PackedVector2Array([
			Vector2(x_base - w * 0.5, pos.y),
			Vector2(x_base - w * 0.36 + sway1, pos.y - th * 0.48),
			Vector2(x_base + sway2, pos.y - th),
			Vector2(x_base + w * 0.36 + sway1, pos.y - th * 0.48),
			Vector2(x_base + w * 0.5, pos.y)
		])
		draw_colored_polygon(poly, Color(col.r, col.g, col.b, env * 0.62))
		var inner_poly := PackedVector2Array([
			Vector2(x_base - w * 0.22, pos.y),
			Vector2(x_base - w * 0.14 + sway1 * 0.7, pos.y - th * 0.42),
			Vector2(x_base + sway2 * 0.65, pos.y - th * 0.78),
			Vector2(x_base + w * 0.14 + sway1 * 0.7, pos.y - th * 0.42),
			Vector2(x_base + w * 0.22, pos.y)
		])
		draw_colored_polygon(inner_poly, Color(acc.r, acc.g, acc.b, env * 0.78))


func _draw_prim_demonic_sigil(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var fy: float = float(fx["flatten_y"])
	var open_t: float = 1.0 - pow(1.0 - clampf(t * 2.8, 0.0, 1.0), 3.0)
	var alpha: float = clampf(sin(t * PI) * 1.55, 0.0, 1.0)
	var cur_r: float = rad * (0.45 + 0.58 * open_t)
	var rot1: float = t * 2.1
	var rot2: float = -t * 1.65

	# 内层暗红/幽紫光盘
	var disc: PackedVector2Array = _make_ellipse_points(pos, cur_r * 0.94, cur_r * 0.94 * fy, 36)
	draw_colored_polygon(disc, Color(col.r * 0.55, col.g * 0.35, col.b * 0.55, alpha * 0.24))

	# 双重外圈符文环
	var outer_ring: PackedVector2Array = _make_ellipse_points(pos, cur_r, cur_r * fy, 40)
	outer_ring.append(outer_ring[0])
	draw_polyline(outer_ring, Color(col.r, col.g, col.b, alpha * 0.95), 4.8, true)

	var inner_ring: PackedVector2Array = _make_ellipse_points(pos, cur_r * 0.76, cur_r * 0.76 * fy, 32)
	inner_ring.append(inner_ring[0])
	draw_polyline(inner_ring, Color(acc.r, acc.g, acc.b, alpha * 0.82), 2.5, true)

	# 反向旋转六芒星（两个交错正三角形）
	for tri in range(2):
		var r_ang: float = rot1 if tri == 0 else (rot2 + PI)
		var tri_pts := PackedVector2Array()
		for v in range(4):
			var a: float = r_ang + (TAU / 3.0) * float(v % 3)
			tri_pts.append(pos + Vector2(cos(a) * cur_r * 0.86, sin(a) * cur_r * 0.86 * fy))
		draw_polyline(tri_pts, Color(acc.r, acc.g, acc.b, alpha * 0.92), 3.4, true)
		draw_polyline(tri_pts, Color(col.r, col.g, col.b, alpha * 0.65), 6.5, true)


func _draw_prim_cyclone_blades(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var cnt: int = int(fx["count"])
	var alpha: float = clampf(sin(t * PI) * 1.4, 0.0, 1.0)
	var spin: float = t * 9.5

	for i in range(cnt):
		var band_y: float = (float(i) - float(cnt - 1) * 0.5) * 34.0
		var band_r: float = rad * (0.68 + 0.42 * (1.0 - absf(float(i) - float(cnt - 1) * 0.5) / maxf(1.0, float(cnt))))
		var start_a: float = spin + float(i) * 1.45
		var pts := PackedVector2Array()
		var steps: int = 18
		for s in range(steps + 1):
			var a: float = start_a + (float(s) / float(steps)) * 2.55
			pts.append(pos + Vector2(cos(a) * band_r, band_y + sin(a) * band_r * 0.34))
		draw_polyline(pts, Color(col.r, col.g, col.b, alpha * 0.82), 11.0, true)
		draw_polyline(pts, Color(acc.r, acc.g, acc.b, alpha * 0.96), 4.2, true)


func _draw_prim_lightning_strike(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var bolts: Array = fx["bolts"]

	for b in bolts:
		var dfrac: float = float(b["delay_frac"])
		if t < dfrac:
			continue
		var lt: float = clampf((t - dfrac) / maxf(0.2, 1.0 - dfrac), 0.0, 1.0)
		var alpha: float = clampf(1.0 - pow(lt, 1.35), 0.0, 1.0)
		# 微闪烁电脉冲
		var flicker: float = 0.72 + 0.28 * sin(lt * 46.0)
		var poly := PackedVector2Array()
		for p in (b["pts"] as Array):
			var jitter := Vector2(randf_range(-3.0, 3.0), 0.0) if lt < 0.45 else Vector2.ZERO
			poly.append(pos + (p as Vector2) + jitter)
		if poly.size() >= 2:
			var w: float = float(b["width"])
			draw_polyline(poly, Color(col.r, col.g, col.b, alpha * 0.55 * flicker), w * 2.6, true)
			draw_polyline(poly, Color(col.r, col.g, col.b, alpha * 0.92 * flicker), w * 1.25, true)
			draw_polyline(poly, Color(acc.r, acc.g, acc.b, alpha * flicker), maxf(2.4, w * 0.48), true)

	# 落雷点电光核心闪爆
	if t < 0.45:
		var flash: float = 1.0 - (t / 0.45)
		draw_circle(pos, rad * 0.55 * (1.0 - flash * 0.35), Color(col.r, col.g, col.b, flash * 0.45))
		draw_circle(pos, rad * 0.26, Color(acc.r, acc.g, acc.b, flash * 0.95))


func _draw_prim_shockwave_ring(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var fy: float = float(fx["flatten_y"])
	var rings: int = int(fx["rings"])

	for r_idx in range(rings):
		var offset_t: float = float(r_idx) * 0.14
		if t < offset_t:
			continue
		var rt: float = clampf((t - offset_t) / maxf(0.15, 1.0 - offset_t), 0.0, 1.0)
		var ease_out: float = 1.0 - pow(1.0 - rt, 2.6)
		var alpha: float = clampf(1.0 - rt, 0.0, 1.0)
		var cur_r: float = lerpf(24.0, rad, ease_out)
		var pts: PackedVector2Array = _make_ellipse_points(pos, cur_r, cur_r * fy, 40)
		pts.append(pts[0])
		draw_polyline(pts, Color(col.r, col.g, col.b, alpha * 0.92), (9.0 - float(r_idx) * 2.0) * alpha + 2.0, true)
		draw_polyline(pts, Color(acc.r, acc.g, acc.b, alpha * 0.85), 3.0 * alpha + 1.0, true)


func _draw_prim_slash_flurry(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	for sl in fx["slashes"]:
		var df: float = float(sl["delay_frac"])
		if t < df:
			continue
		var st: float = clampf((t - df) / maxf(0.25, 1.0 - df), 0.0, 1.0)
		var alpha: float = clampf(1.0 - st * 1.12, 0.0, 1.0)
		var sweep: float = clampf(st * 4.8, 0.14, 1.0)
		var center: Vector2 = pos + (sl["offset"] as Vector2)
		var x_flip: float = float(sl["flip"])
		var tilt: float = float(sl["tilt"])
		var pts := PackedVector2Array()
		var steps: int = 16
		for i in range(steps + 1):
			var frac: float = (float(i) / float(steps)) * sweep
			var a: float = lerpf(-1.22, 1.22, frac)
			var p := Vector2(cos(a) * rad * 0.74 * x_flip, sin(a) * rad)
			pts.append(center + p.rotated(tilt))
		if pts.size() >= 2:
			draw_polyline(pts, Color(col.r, col.g, col.b, alpha * 0.86), 16.0, true)
			draw_polyline(pts, Color(acc.r, acc.g, acc.b, alpha), 6.0, true)


func _draw_prim_flame_ring(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var cnt: int = int(fx["count"])
	var alpha: float = clampf(sin(t * PI) * 1.5, 0.0, 1.0)
	var cur_r: float = rad * (0.76 + 0.28 * sin(t * PI))
	var spin: float = t * 5.2

	# 外圈烈焰环
	draw_arc(pos, cur_r, 0.0, TAU, 40, Color(col.r, col.g, col.b, alpha * 0.82), 6.5, true)
	draw_arc(pos, cur_r, 0.0, TAU, 36, Color(acc.r, acc.g, acc.b, alpha * 0.65), 2.4, true)

	# 环绕公转的火球与拖尾
	for i in range(cnt):
		var ang: float = spin + (TAU / float(cnt)) * float(i)
		var orb: Vector2 = pos + Vector2(cos(ang), sin(ang)) * cur_r
		var tail_pts := PackedVector2Array()
		for s in range(6):
			var ta: float = ang - float(s) * 0.14
			tail_pts.append(pos + Vector2(cos(ta), sin(ta)) * cur_r)
		draw_polyline(tail_pts, Color(col.r, col.g, col.b, alpha * 0.72), 9.0, true)
		draw_circle(orb, 13.0 * alpha + 3.0, Color(col.r, col.g, col.b, alpha * 0.90))
		draw_circle(orb, 6.5 * alpha + 1.5, Color(acc.r, acc.g, acc.b, alpha))


func _draw_prim_fortress_dome(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var ease_out: float = 1.0 - pow(1.0 - clampf(t * 2.4, 0.0, 1.0), 3.0)
	var alpha: float = clampf(sin(t * PI) * 1.5, 0.0, 1.0)
	var cur_r: float = lerpf(rad * 0.50, rad, ease_out)

	# 外层大六边形圣盾晶罩
	var outer_hex: PackedVector2Array = _make_hex_points(pos, cur_r)
	draw_colored_polygon(outer_hex, Color(col.r, col.g, col.b, alpha * 0.24))
	var outer_edge := PackedVector2Array(outer_hex)
	outer_edge.append(outer_hex[0])
	draw_polyline(outer_edge, Color(col.r, col.g, col.b, alpha * 0.95), 6.5, true)
	draw_polyline(outer_edge, Color(acc.r, acc.g, acc.b, alpha * 0.90), 2.5, true)

	# 内部反向微旋金色六角符文网
	var inner_hex := PackedVector2Array()
	var rot: float = t * 0.85
	for i in range(6):
		var a: float = rot + (TAU / 6.0) * float(i)
		inner_hex.append(pos + Vector2(cos(a), sin(a)) * cur_r * 0.68)
	var inner_edge := PackedVector2Array(inner_hex)
	inner_edge.append(inner_hex[0])
	draw_polyline(inner_edge, Color(acc.r, acc.g, acc.b, alpha * 0.85), 3.4, true)
	for i in range(6):
		draw_line(inner_hex[i], outer_hex[i], Color(acc.r, acc.g, acc.b, alpha * 0.45), 2.0, true)


func _draw_prim_blood_vortex(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var cnt: int = int(fx["count"])
	var alpha: float = clampf(sin(t * PI) * 1.45, 0.0, 1.0)
	var spin: float = t * 6.5

	draw_circle(pos, rad * 0.58 * (0.4 + 0.6 * t), Color(col.r, col.g, col.b, alpha * 0.26))
	for i in range(cnt):
		var base_a: float = spin + (TAU / float(cnt)) * float(i)
		var pts := PackedVector2Array()
		var steps: int = 12
		for s in range(steps + 1):
			var frac: float = float(s) / float(steps)
			var a: float = base_a + frac * 1.8
			var r: float = lerpf(rad * 0.20, rad * (0.75 + 0.40 * t), frac)
			pts.append(pos + Vector2(cos(a), sin(a)) * r)
		draw_polyline(pts, Color(col.r, col.g, col.b, alpha * 0.90), 7.5 * alpha + 1.5, true)
		draw_polyline(pts, Color(acc.r, acc.g, acc.b, alpha * 0.78), 2.5, true)


func _draw_prim_ember_nova(pos: Vector2, t: float, fx: Dictionary) -> void:
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var mode: String = str(fx["mode"])
	var alpha: float = clampf(1.0 - pow(t, 1.4), 0.0, 1.0)
	var gravity: float = 440.0 if mode == "fountain" else (120.0 if mode == "burst" else 0.0)

	for p in fx["particles"]:
		var off: Vector2 = p["off"]
		var vel: Vector2 = p["vel"]
		var cur: Vector2 = pos + off + vel * t + Vector2(0.0, gravity * t * t)
		var r: float = float(p["r"]) * (0.35 + 0.65 * alpha)
		var pcol: Color = acc if bool(p["hot"]) else col
		pcol.a = alpha
		draw_circle(cur, r, pcol)


func _draw_prim_card_shatter(pos: Vector2, t: float, fx: Dictionary) -> void:
	## 卡牌消耗销毁解体特效：牌框瞬灼裂纹 + 16 块燃烧焦边卡牌碎屑被热气流卷起消散
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]

	# 前 0.24：牌面轮廓焦化闪裂
	if t < 0.28:
		var crack_a: float = 1.0 - (t / 0.28)
		var card_rect := Rect2(pos - Vector2(68.0, 96.0), Vector2(136.0, 192.0))
		draw_rect(card_rect, Color(col.r, col.g, col.b, crack_a * 0.34))
		draw_rect(card_rect, Color(acc.r, acc.g, acc.b, crack_a * 0.95), false, 4.0)
		draw_line(pos + Vector2(-56.0, -72.0), pos + Vector2(52.0, 68.0), Color(acc.r, acc.g, acc.b, crack_a), 3.6, true)
		draw_line(pos + Vector2(54.0, -64.0), pos + Vector2(-48.0, 74.0), Color(col.r, col.g, col.b, crack_a), 3.2, true)

	# 全程：焦边碎屑卷曲飞散升腾
	var alpha: float = clampf(1.0 - pow(t, 1.45), 0.0, 1.0)
	for sh in fx["shards"]:
		var off: Vector2 = sh["off"]
		var vel: Vector2 = sh["vel"]
		var rot: float = float(sh["rot"]) + float(sh["rot_spd"]) * t
		var sz: float = float(sh["sz"]) * (0.45 + 0.55 * alpha)
		var cur: Vector2 = pos + off + vel * t
		var poly := PackedVector2Array([
			cur + Vector2(-sz * 0.65, -sz * 0.85).rotated(rot),
			cur + Vector2(sz * 0.78, -sz * 0.32).rotated(rot),
			cur + Vector2(sz * 0.42, sz * 0.82).rotated(rot),
			cur + Vector2(-sz * 0.72, sz * 0.45).rotated(rot)
		])
		var fill_col: Color = Color(col.r, col.g, col.b, alpha * 0.88) if bool(sh["ember"]) else Color(0.24, 0.16, 0.24, alpha * 0.92)
		draw_colored_polygon(poly, fill_col)
		var edge := PackedVector2Array(poly)
		edge.append(poly[0])
		draw_polyline(edge, Color(acc.r, acc.g, acc.b, alpha * 0.96), 2.2, true)


func _draw_prim_card_morph(pos: Vector2, t: float, fx: Dictionary) -> void:
	## 卡牌变形转化特效：青金双螺旋光弧缠绕 + 中心垂直白金切换十字星芒
	var col: Color = fx["color"]
	var acc: Color = fx["accent"]
	var rad: float = float(fx["radius"])
	var cnt: int = int(fx["count"])
	var env: float = clampf(sin(t * PI) * 1.5, 0.0, 1.0)
	var spin: float = t * 7.5

	# 环绕收束再绽放的双螺旋炼金光弧
	var cur_r: float = rad * (1.08 - 0.55 * sin(clampf(t * 2.0, 0.0, 1.0) * PI * 0.5) + 0.50 * maxf(0.0, t - 0.42))
	for i in range(cnt):
		var a0: float = spin + (TAU / float(cnt)) * float(i)
		var pts := PackedVector2Array()
		for s in range(11):
			var frac: float = float(s) / 10.0
			var a: float = a0 + frac * 1.45
			var r: float = cur_r * (0.72 + 0.28 * frac)
			pts.append(pos + Vector2(cos(a) * r, sin(a) * r * 1.15))
		draw_polyline(pts, Color(col.r, col.g, col.b, env * 0.88), 6.5, true)
		draw_polyline(pts, Color(acc.r, acc.g, acc.b, env * 0.96), 2.6, true)

	# 中段瞬闪白金变形光柱与十字星芒（配合卡牌 3D 翻面切图瞬间！）
	if t > 0.16 and t < 0.72:
		var mt: float = sin(((t - 0.16) / 0.56) * PI)
		draw_circle(pos, rad * 0.62 * mt, Color(acc.r, acc.g, acc.b, mt * 0.42))
		draw_circle(pos, rad * 0.28 * mt, Color(1.0, 1.0, 1.0, mt * 0.92))
		var arm: float = rad * 1.35 * mt
		draw_line(pos + Vector2(-arm, 0.0), pos + Vector2(arm, 0.0), Color(acc.r, acc.g, acc.b, mt * 0.96), 5.5, true)
		draw_line(pos + Vector2(0.0, -arm * 1.25), pos + Vector2(0.0, arm * 1.25), Color(1.0, 1.0, 1.0, mt), 6.0, true)


## === 原有基础特效绘制 ===

func _draw_slash(pos: Vector2, t: float, fx: Dictionary) -> void:
	var heavy: bool = bool(fx["heavy"])
	var from_left: bool = bool(fx["from_left"])
	var alpha: float = clampf(1.0 - t * 1.15, 0.0, 1.0)

	if t < 0.28:
		var flash_t: float = 1.0 - (t / 0.28)
		var r: float = (78.0 if heavy else 54.0) * (0.4 + 0.6 * (1.0 - flash_t))
		draw_circle(pos, r, Color(1.0, 0.92, 0.72, flash_t * 0.45))
		draw_circle(pos, r * 0.45, Color(1.0, 1.0, 1.0, flash_t * 0.85))

	var slash_dir: float = 1.0 if from_left else -1.0
	_draw_single_slash_arc(pos, slash_dir, -0.58, 124.0 if heavy else 96.0, t, alpha, heavy)
	if heavy:
		_draw_single_slash_arc(pos + Vector2(0.0, 10.0), -slash_dir, 0.52, 118.0, maxf(0.0, t - 0.08), alpha, true)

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


func _draw_attack_projectile(t: float, fx: Dictionary) -> void:
	## 绘制从攻击者飞向受击者的连贯剑气斩击波 / 猩红爪气 / 远程能量弹道
	var p_from: Vector2 = fx["from_pos"]
	var p_to: Vector2 = fx["to_pos"]
	var style: String = str(fx.get("style", "sword_wave"))
	var heavy: bool = bool(fx.get("heavy", false))

	var vec: Vector2 = p_to - p_from
	var dist: float = vec.length()
	if dist < 4.0:
		return
	var dir: Vector2 = vec / dist
	var perp: Vector2 = Vector2(-dir.y, dir.x)

	# 飞行阶段 [0.0 ~ 0.80] 疾驰抵近，最后 [0.80 ~ 1.0] 在目标身上斩透消散
	var travel_t: float = clampf(t / 0.80, 0.0, 1.0)
	var ease_t: float = 1.0 - pow(1.0 - travel_t, 2.2)
	var fade: float = 1.0 if t < 0.72 else clampf(1.0 - (t - 0.72) / 0.28, 0.0, 1.0)
	var head: Vector2 = p_from.lerp(p_to, ease_t)

	if style == "enemy_ranged":
		# 远程能量弹道 / 激光流束：清晰连线 + 灼热核心弹头 + 拖尾粒子
		var tail: Vector2 = p_from.lerp(p_to, maxf(0.0, ease_t - 0.42))
		var outer_c := Color(0.68, 0.28, 0.98, fade * 0.48)
		var mid_c := Color(0.96, 0.36, 0.72, fade * 0.88)
		var core_c := Color(1.0, 0.96, 0.88, fade)
		draw_line(p_from, head, Color(0.74, 0.34, 1.0, fade * 0.28), 5.0 if heavy else 3.2, false)
		draw_line(tail, head, outer_c, 20.0 if heavy else 14.0, false)
		draw_line(tail.lerp(head, 0.30), head, mid_c, 11.0 if heavy else 7.5, false)
		draw_line(tail.lerp(head, 0.55), head, core_c, 4.8 if heavy else 3.2, false)
		var orb_r: float = (22.0 if heavy else 16.0) * (0.85 + 0.25 * sin(t * PI))
		draw_circle(head, orb_r * 1.45, Color(0.72, 0.24, 0.98, fade * 0.32))
		draw_circle(head, orb_r, mid_c)
		draw_circle(head, orb_r * 0.52, core_c)
		for sp in fx["sparks"]:
			var st_frac: float = clampf(ease_t - float(sp["t_off"]) * 0.36, 0.0, 1.0)
			var sp_pos: Vector2 = p_from.lerp(p_to, st_frac) + perp * float(sp["lat"]) * (1.0 - st_frac * 0.4)
			draw_circle(sp_pos, float(sp["r"]) * fade, Color(0.98, 0.76, 1.0, fade * 0.85))
	elif style == "hero_ranged_poison":
		# 幽冥毒主·墨菲斯专属远程：抛物弧线翡翠剧毒弹 + 冒泡毒雾尾迹！
		var arc_lift: float = -sin(ease_t * PI) * 58.0
		var p_head: Vector2 = head + Vector2(0.0, arc_lift)
		var pts := PackedVector2Array()
		for s in range(11):
			var u: float = maxf(0.0, ease_t - float(10 - s) * 0.042)
			pts.append(p_from.lerp(p_to, u) + Vector2(0.0, -sin(u * PI) * 58.0))
		if pts.size() >= 2:
			draw_polyline(pts, Color(0.13, 0.78, 0.36, fade * 0.42), 18.0 if heavy else 12.0, false)
			draw_polyline(pts, Color(0.56, 0.98, 0.58, fade * 0.88), 6.0 if heavy else 4.2, false)
		var orb_r: float = 20.0 if heavy else 15.0
		draw_circle(p_head, orb_r * 1.55, Color(0.16, 0.84, 0.38, fade * 0.30))
		draw_circle(p_head, orb_r, Color(0.22, 0.88, 0.44, fade * 0.94))
		draw_circle(p_head + Vector2(-4, -4), orb_r * 0.48, Color(0.92, 1.0, 0.86, fade))
		for sp in fx["sparks"]:
			var st_frac: float = clampf(ease_t - float(sp["t_off"]) * 0.38, 0.0, 1.0)
			var b_pos: Vector2 = p_from.lerp(p_to, st_frac) + Vector2(0.0, -sin(st_frac * PI) * 58.0) + perp * float(sp["lat"]) * 0.75
			draw_circle(b_pos, float(sp["r"]) * 1.25 * fade, Color(0.52, 0.98, 0.56, fade * 0.72))
	elif style == "hero_ranged_dagger":
		# 苍蛇影皇·凛夜专属远程：三连交错幽紫银光飞刀/苦无齐射！
		for k in [-1, 0, 1]:
			var kt: float = clampf(ease_t - float(k + 1) * 0.06, 0.0, 1.0)
			if kt <= 0.01:
				continue
			var kh: Vector2 = p_from.lerp(p_to, kt) + perp * float(k) * (20.0 * (1.0 - kt * 0.55))
			var ktail: Vector2 = p_from.lerp(p_to, maxf(0.0, kt - 0.30)) + perp * float(k) * (20.0 * (1.0 - kt * 0.55))
			draw_line(ktail, kh, Color(0.68, 0.32, 0.98, fade * 0.52), 8.0 if heavy else 5.5, false)
			draw_line(ktail.lerp(kh, 0.45), kh, Color(0.96, 0.92, 1.0, fade * 0.95), 3.0, false)
			var tip: Vector2 = kh + dir * 24.0
			var back: Vector2 = kh - dir * 16.0
			var blade := PackedVector2Array([tip, kh + perp * 7.0, back, kh - perp * 7.0])
			draw_colored_polygon(blade, Color(0.95, 0.96, 1.0, fade))
			draw_polyline(blade, Color(0.75, 0.38, 0.98, fade), 2.5, false)
	elif style == "hero_ranged_arcane":
		# 玄甲幻影·苍穹专属远程：冰蓝符文星芒穿刺光矢 + 星轨能量束！
		var tail: Vector2 = p_from.lerp(p_to, maxf(0.0, ease_t - 0.48))
		draw_line(p_from, head, Color(0.22, 0.74, 0.98, fade * 0.30), 6.0 if heavy else 3.8, false)
		draw_line(tail, head, Color(0.14, 0.68, 0.98, fade * 0.62), 18.0 if heavy else 12.0, false)
		draw_line(tail.lerp(head, 0.35), head, Color(0.86, 0.96, 1.0, fade), 5.0 if heavy else 3.4, false)
		var star_r: float = 24.0 if heavy else 18.0
		var star := PackedVector2Array()
		for i in range(8):
			var a: float = (TAU / 8.0) * float(i) + t * 8.0
			var rr: float = star_r if i % 2 == 0 else star_r * 0.42
			star.append(head + Vector2(cos(a), sin(a)) * rr)
		draw_colored_polygon(star, Color(0.90, 0.98, 1.0, fade))
		draw_arc(head, star_r * 1.15, 0.0, TAU, 20, Color(0.38, 0.84, 1.0, fade * 0.75), 3.0, false)
	elif style == "hero_melee_heavy":
		# 狱焰血壁·阿修罗专属近战：厚重熔岩血红震荡冲击弧！
		var tail: Vector2 = p_from.lerp(p_to, maxf(0.0, ease_t - 0.36))
		draw_line(tail, head, Color(0.86, 0.16, 0.14, fade * 0.56), 24.0 if heavy else 16.0, false)
		var arc_h: float = 104.0 if heavy else 82.0
		for g in [1, 0]:
			var gh: Vector2 = p_from.lerp(p_to, maxf(0.0, ease_t - float(g) * 0.10))
			var ga: float = fade * (1.0 if g == 0 else 0.46)
			var pts := PackedVector2Array()
			for s in range(11):
				var u: float = (float(s) / 10.0) * 2.0 - 1.0
				pts.append(gh + perp * (u * arc_h) + dir * ((1.0 - u * u) * 34.0))
			draw_polyline(pts, Color(0.92, 0.18, 0.12, ga * 0.92), 18.0 if heavy else 13.0, false)
			draw_polyline(pts, Color(1.0, 0.84, 0.34, ga), 6.0 if heavy else 4.2, false)
	elif style == "hero_melee_slash":
		# 魔影剑尊·刹那专属近战：极速绯红电光双轨瞬影太刀斩！
		var tail: Vector2 = p_from.lerp(p_to, maxf(0.0, ease_t - 0.52))
		draw_line(tail, head, Color(0.96, 0.22, 0.46, fade * 0.48), 14.0 if heavy else 9.0, false)
		for k in [-1, 1]:
			var pts := PackedVector2Array()
			var arc_h: float = 92.0 if heavy else 70.0
			for s in range(9):
				var u: float = (float(s) / 8.0) * 2.0 - 1.0
				pts.append(head + perp * (u * arc_h + float(k) * 14.0) + dir * ((1.0 - u * u) * 40.0 + u * float(k) * 18.0))
			draw_polyline(pts, Color(0.96, 0.20, 0.44, fade * 0.92), 10.0 if heavy else 7.0, false)
			draw_polyline(pts, Color(1.0, 0.94, 0.96, fade), 3.6, false)
	elif style == "enemy_claw":
		# 怪物猩红爪气斩击波：三道并行弯曲血红月牙爪芒从怪物扑向英雄
		var arc_h: float = 78.0 if heavy else 58.0
		var bow: float = 28.0 if heavy else 20.0
		for k in [-1, 0, 1]:
			var off_p: Vector2 = perp * float(k) * 18.0 - dir * absf(float(k)) * 14.0
			var pts := PackedVector2Array()
			for s in range(9):
				var u: float = (float(s) / 8.0) * 2.0 - 1.0
				var p_pt: Vector2 = head + off_p + perp * (u * arc_h) + dir * ((1.0 - u * u) * bow)
				pts.append(p_pt)
			draw_polyline(pts, Color(0.96, 0.16, 0.24, fade * 0.90), 8.0 if heavy else 5.5, false)
			draw_polyline(pts, Color(1.0, 0.84, 0.78, fade * 0.92), 2.8, false)
		# 残影血痕连线
		var trail_p: Vector2 = p_from.lerp(p_to, maxf(0.0, ease_t - 0.34))
		draw_line(trail_p, head, Color(0.92, 0.14, 0.24, fade * 0.42), 14.0 if heavy else 9.0, false)
	else:
		# 英雄弯月剑气斩击波（sword_wave）：炽金白锋弯月剑气 + 3 层高速残影 + 剑意流光
		var arc_h: float = 96.0 if heavy else 72.0
		var bow: float = 38.0 if heavy else 28.0
		# 1. 从英雄到剑气前锋的空气撕裂流光
		var tail: Vector2 = p_from.lerp(p_to, maxf(0.0, ease_t - 0.45))
		draw_line(p_from, head, Color(1.0, 0.76, 0.28, fade * 0.22), 6.0 if heavy else 3.5, false)
		draw_line(tail, head, Color(1.0, 0.62, 0.18, fade * 0.44), 16.0 if heavy else 11.0, false)
		# 2. 三层递减残影月牙剑气
		for ghost in [2, 1, 0]:
			var g_t: float = maxf(0.0, ease_t - float(ghost) * 0.085)
			var g_head: Vector2 = p_from.lerp(p_to, g_t)
			var g_alpha: float = fade * (1.0 if ghost == 0 else (0.50 if ghost == 1 else 0.24))
			var g_scale: float = 1.0 - float(ghost) * 0.12
			var outer_pts := PackedVector2Array()
			var inner_pts := PackedVector2Array()
			var steps: int = 10
			for s in range(steps + 1):
				var u: float = (float(s) / float(steps)) * 2.0 - 1.0
				var edge_curve: float = 1.0 - u * u
				outer_pts.append(g_head + perp * (u * arc_h * g_scale) + dir * (edge_curve * bow * g_scale))
				inner_pts.append(g_head + perp * (u * arc_h * g_scale * 0.92) + dir * (edge_curve * (bow * 0.42) * g_scale - 12.0 * g_scale))
			# 拼接闭合月牙剑气刃片
			var crescent := PackedVector2Array()
			for pt in outer_pts:
				crescent.append(pt)
			for idx in range(inner_pts.size() - 1, -1, -1):
				crescent.append(inner_pts[idx])
			var blade_col := Color(1.0, 0.56, 0.14, g_alpha * 0.85) if heavy else Color(0.98, 0.76, 0.26, g_alpha * 0.82)
			draw_colored_polygon(crescent, blade_col)
			if ghost == 0:
				draw_polyline(outer_pts, Color(1.0, 0.98, 0.88, g_alpha), 5.5 if heavy else 4.0, false)
		# 3. 剑气飞溅火星
		for sp in fx["sparks"]:
			var st_frac: float = clampf(ease_t - float(sp["t_off"]) * 0.30, 0.0, 1.0)
			var sp_pos: Vector2 = p_from.lerp(p_to, st_frac) + perp * float(sp["lat"])
			draw_circle(sp_pos, float(sp["r"]) * fade, Color(1.0, 0.92, 0.55, fade * 0.90))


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
	if t < 0.26:
		var crack_alpha: float = 1.0 - (t / 0.26)
		var hex: PackedVector2Array = _make_hex_points(pos, 96.0)
		draw_colored_polygon(hex, Color(0.45, 0.86, 1.0, crack_alpha * 0.42))
		var closed := PackedVector2Array(hex)
		closed.append(hex[0])
		draw_polyline(closed, Color(0.90, 0.98, 1.0, crack_alpha), 5.0, true)
		for i in range(6):
			var mid_p: Vector2 = pos.lerp(hex[i], 0.5) + Vector2(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0))
			draw_line(pos, mid_p, Color(1.0, 1.0, 1.0, crack_alpha), 3.5, true)
			draw_line(mid_p, hex[i], Color(0.75, 0.95, 1.0, crack_alpha), 2.5, true)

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

	var ring_r: float = lerpf(36.0, 138.0 if intense else 108.0, t)
	draw_arc(pos + Vector2(0.0, 56.0), ring_r, 0.0, TAU, 32, Color(1.0, 0.78, 0.22, (1.0 - t) * 0.9), 4.0, true)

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


func _draw_aoe_sweep(t: float, fx: Dictionary) -> void:
	## 渲染 5 种专属群杀全敌阵大特效：横扫巨刃 / 暴雨飞刀 / 天罚雷链 / 烈焰焚天 / 剧毒瘴浪
	var style: String = str(fx.get("style", "cleave"))
	var heavy: bool = bool(fx.get("heavy", false))
	var wave_idx: int = int(fx.get("wave_idx", 0))
	var span_l: float = float(fx.get("span_left", 360.0))
	var span_r: float = float(fx.get("span_right", 1180.0))
	var avg_y: float = float(fx.get("avg_y", 300.0))
	var targets: Array = fx.get("targets", [])
	var extras: Dictionary = fx.get("extras", {})
	var fade: float = clampf(1.0 - pow(t, 1.85), 0.0, 1.0)

	match style:
		"dagger_rain":
			var daggers: Array = extras.get("daggers", [])
			for dg in daggers:
				var d0: float = float(dg["delay_frac"])
				var lt: float = clampf((t - d0) / maxf(0.12, 0.52 - d0), 0.0, 1.0)
				if lt <= 0.0:
					continue
				var sp: Vector2 = dg["start"]
				var ep: Vector2 = dg["end"]
				var head: Vector2 = sp.lerp(ep, minf(1.0, lt * 1.45))
				var dir: Vector2 = (ep - sp).normalized()
				var tail: Vector2 = head - dir * float(dg["len"]) * (1.25 - 0.5 * lt)
				var a: float = clampf(1.0 - maxf(0.0, lt - 0.48) / 0.52, 0.0, 1.0)
				draw_line(tail, head, Color(0.22, 0.88, 0.98, a * 0.65), 6.0, true)
				draw_line(tail.lerp(head, 0.25), head, Color(0.95, 0.99, 1.0, a * 0.98), 2.8, true)
				var perp := Vector2(-dir.y, dir.x)
				var tip := PackedVector2Array([head + dir * 10.0, head - dir * 12.0 + perp * 5.0, head - dir * 12.0 - perp * 5.0])
				draw_colored_polygon(tip, Color(0.96, 1.0, 1.0, a))
			# 全体目标同步青白十字斩痕爆发
			if t >= 0.16:
				var bt: float = clampf((t - 0.16) / 0.84, 0.0, 1.0)
				var ba: float = 1.0 - bt
				var sz: float = lerpf(26.0, 84.0 if heavy else 66.0, 1.0 - pow(1.0 - bt, 2.0))
				for tp in targets:
					var p: Vector2 = tp
					draw_line(p + Vector2(-sz, -sz * 0.45), p + Vector2(sz, sz * 0.45), Color(0.55, 0.96, 1.0, ba * 0.92), 6.0 * ba + 1.5, true)
					draw_line(p + Vector2(-sz * 0.8, sz * 0.55), p + Vector2(sz * 0.8, -sz * 0.55), Color(0.96, 1.0, 1.0, ba * 0.95), 4.0 * ba + 1.0, true)
					draw_arc(p, sz * 0.72, 0.0, TAU, 24, Color(0.40, 0.86, 1.0, ba * 0.65), 3.0 * ba, true)

		"thunder":
			var bolts: Array = extras.get("bolts", [])
			var flash_env: float = clampf(1.0 - pow(t, 1.4), 0.0, 1.0)
			for pts_raw in bolts:
				var pts: Array = pts_raw
				var pva := PackedVector2Array()
				for pt in pts:
					pva.append(pt)
				if pva.size() >= 2:
					draw_polyline(pva, Color(0.28, 0.68, 1.0, flash_env * 0.55), 16.0 * flash_env + 3.0, true)
					draw_polyline(pva, Color(0.86, 0.96, 1.0, flash_env * 0.98), 6.0 * flash_env + 1.5, true)
			# 怪物之间高压连锁电弧贯通全阵
			if targets.size() >= 2:
				for i in range(targets.size() - 1):
					var a_p: Vector2 = targets[i]
					var b_p: Vector2 = targets[i + 1]
					var arc_pts := PackedVector2Array()
					for s in range(7):
						var f: float = float(s) / 6.0
						var mid: Vector2 = a_p.lerp(b_p, f)
						if s > 0 and s < 6:
							mid.y += sin(float(s) * 2.7 + t * 32.0) * 24.0
						arc_pts.append(mid)
					draw_polyline(arc_pts, Color(0.45, 0.82, 1.0, flash_env * 0.75), 9.0 * flash_env + 2.0, true)
					draw_polyline(arc_pts, Color(0.98, 1.0, 1.0, flash_env), 3.4 * flash_env + 1.0, true)
			# 每只怪脚底电环同步震荡
			for tp in targets:
				var p: Vector2 = tp
				var rr: float = lerpf(22.0, 102.0, 1.0 - pow(1.0 - t, 2.0))
				draw_arc(p + Vector2(0.0, 48.0), rr, 0.0, TAU, 28, Color(0.55, 0.88, 1.0, flash_env * 0.88), 4.5 * flash_env, true)

		"fire_wave":
			var sweep_x: float = lerpf(span_l, span_r, minf(1.0, t * 2.1))
			# 横贯整片敌阵的炽热火浪光带
			var band_h: float = lerpf(56.0, 130.0 if heavy else 102.0, sin(minf(1.0, t * 1.4) * PI))
			var band := Rect2(span_l, avg_y - band_h * 0.45, maxf(10.0, sweep_x - span_l), band_h)
			draw_rect(band, Color(0.98, 0.34, 0.08, fade * 0.34))
			draw_rect(Rect2(band.position.x, avg_y - band_h * 0.16, band.size.x, band_h * 0.32), Color(1.0, 0.90, 0.38, fade * 0.56))
			var pillars: Array = extras.get("pillars", [])
			for pl in pillars:
				var px: float = float(pl["x"])
				if px > sweep_x + 30.0:
					continue
				var py: float = float(pl["y"])
				var pw: float = float(pl["w"]) * (0.7 + 0.4 * fade)
				var ph: float = float(pl["h"]) * sin(minf(1.0, t * 1.35) * PI)
				if ph <= 4.0:
					continue
				var sway: float = sin(t * 14.0 + float(pl["phase"])) * 14.0
				var outer := PackedVector2Array([
					Vector2(px - pw * 0.5, py),
					Vector2(px - pw * 0.36, py - ph * 0.55),
					Vector2(px + sway, py - ph),
					Vector2(px + pw * 0.36, py - ph * 0.55),
					Vector2(px + pw * 0.5, py)
				])
				draw_colored_polygon(outer, Color(0.96, 0.28, 0.06, fade * 0.68))
				var inner := PackedVector2Array([
					Vector2(px - pw * 0.24, py),
					Vector2(px + sway * 0.6, py - ph * 0.72),
					Vector2(px + pw * 0.24, py)
				])
				draw_colored_polygon(inner, Color(1.0, 0.92, 0.42, fade * 0.85))
			for em in extras.get("embers", []):
				var ep := Vector2(float(em["x"]), float(em["y"])) + (em["vel"] as Vector2) * t
				draw_circle(ep, float(em["r"]) * fade, Color(1.0, 0.80, 0.24, fade))

		"poison_wave":
			var sweep_x: float = lerpf(span_l, span_r, minf(1.0, t * 2.0))
			var wave_h: float = 110.0 * sin(minf(1.0, t * 1.3) * PI)
			draw_rect(Rect2(span_l, avg_y - wave_h * 0.45, maxf(10.0, sweep_x - span_l), wave_h), Color(0.16, 0.86, 0.36, fade * 0.30))
			for tp in targets:
				var p: Vector2 = tp
				var rr: float = lerpf(24.0, 108.0, 1.0 - pow(1.0 - t, 2.0))
				draw_arc(p, rr, 0.0, TAU, 28, Color(0.32, 0.98, 0.48, fade * 0.88), 6.0 * fade + 1.5, true)
				draw_circle(p, rr * 0.48, Color(0.14, 0.72, 0.28, fade * 0.24))
			for bb in extras.get("bubbles", []):
				var bp := Vector2(float(bb["x"]), float(bb["y"])) + (bb["vel"] as Vector2) * t
				var br: float = float(bb["r"]) * (0.55 + 0.55 * fade)
				draw_circle(bp, br, Color(0.24, 0.92, 0.42, fade * 0.42))
				draw_arc(bp, br, 0.0, TAU, 16, Color(0.76, 1.0, 0.82, fade * 0.85), 2.0, true)

		_:
			# 旋风巨刃全屏横扫（cleave）：超宽赤金月牙巨弧一次性横切整片敌阵！
			var rev: bool = (wave_idx % 2 == 1)
			var progress: float = minf(1.0, t * 2.45)
			var p_start_x: float = span_r if rev else span_l
			var p_end_x: float = span_l if rev else span_r
			var cur_x: float = lerpf(p_start_x, p_end_x, progress)
			var tail_x: float = lerpf(p_start_x, p_end_x, maxf(0.0, progress - 0.62))
			var tilt_y: float = -34.0 if not rev else 34.0
			var arc_bow: float = -48.0 if not rev else 48.0
			var segs: int = 18
			var blade_outer := PackedVector2Array()
			var blade_core := PackedVector2Array()
			for s in range(segs + 1):
				var f: float = float(s) / float(segs)
				var bx: float = lerpf(tail_x, cur_x, f)
				var by: float = avg_y + lerpf(-tilt_y, tilt_y, f) + sin(f * PI) * arc_bow
				blade_outer.append(Vector2(bx, by))
				blade_core.append(Vector2(bx, by + (4.0 if not rev else -4.0)))
			var outer_col: Color = Color(0.98, 0.24, 0.16, fade * 0.86) if heavy else Color(0.98, 0.58, 0.14, fade * 0.84)
			var mid_col: Color = Color(1.0, 0.82, 0.30, fade * 0.95)
			var core_col: Color = Color(1.0, 0.99, 0.92, fade)
			if blade_outer.size() >= 2:
				draw_polyline(blade_outer, outer_col, (30.0 if heavy else 22.0) * fade + 4.0, true)
				draw_polyline(blade_outer, mid_col, (14.0 if heavy else 10.0) * fade + 2.5, true)
				draw_polyline(blade_core, core_col, 5.5 * fade + 1.5, true)
			# 每只怪物身上同步爆出横向斩痕与冲击环
			if t >= 0.14:
				var ht: float = clampf((t - 0.14) / 0.86, 0.0, 1.0)
				var ha: float = 1.0 - ht
				var rad: float = lerpf(24.0, 96.0 if heavy else 78.0, 1.0 - pow(1.0 - ht, 2.0))
				for tp in targets:
					var p: Vector2 = tp
					draw_arc(p, rad, 0.0, TAU, 24, Color(1.0, 0.72, 0.24, ha * 0.78), 4.5 * ha + 1.0, true)
					draw_line(p + Vector2(-rad * 0.95, -14.0), p + Vector2(rad * 0.95, 14.0), Color(1.0, 0.96, 0.86, ha * 0.95), 6.0 * ha + 1.5, true)
			for sp in extras.get("sparks", []):
				var sp_pos := Vector2(float(sp["x"]), float(sp["y"])) + (sp["vel"] as Vector2) * t
				draw_circle(sp_pos, float(sp["r"]) * fade, Color(1.0, 0.86, 0.34, fade))


static func _make_hex_points(center: Vector2, radius: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(6):
		var a: float = -PI * 0.5 + (TAU / 6.0) * float(i)
		pts.append(center + Vector2(cos(a), sin(a)) * radius)
	return pts


static func _make_ellipse_points(center: Vector2, rx: float, ry: float, steps: int = 32) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(steps):
		var a: float = (TAU / float(steps)) * float(i)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _draw_arrow_flight(t: float, fx: Dictionary) -> void:
	## 愚者实体翠金羽箭破空飞行（is_return=false）与高抛拔箭飞回箭袋（is_return=true）动画
	var p0: Vector2 = fx["from_pos"]
	var p2: Vector2 = fx["to_pos"]
	var is_ret: bool = bool(fx.get("is_return", false))
	var mid: Vector2 = (p0 + p2) * 0.5
	var lift: float = 135.0 if is_ret else 34.0
	var p1 := Vector2(mid.x, minf(p0.y, p2.y) - lift)

	# 二次贝塞尔位置与切线方向
	var u: float = 1.0 - t
	var cur: Vector2 = (u * u) * p0 + (2.0 * u * t) * p1 + (t * t) * p2
	var t_prev: float = maxf(0.0, t - 0.14)
	var u_prev: float = 1.0 - t_prev
	var prev: Vector2 = (u_prev * u_prev) * p0 + (2.0 * u_prev * t_prev) * p1 + (t_prev * t_prev) * p2
	var dir: Vector2 = (cur - prev).normalized()
	if dir.length_squared() < 0.001:
		dir = (p2 - p0).normalized()
	if dir.length_squared() < 0.001:
		dir = Vector2.RIGHT
	var perp := Vector2(-dir.y, dir.x)

	# 1. 翠金破风流光尾迹
	var trail_pts := PackedVector2Array()
	var steps: int = 8
	for s in range(steps + 1):
		var ts: float = lerpf(maxf(0.0, t - 0.28), t, float(s) / float(steps))
		var us: float = 1.0 - ts
		trail_pts.append((us * us) * p0 + (2.0 * us * ts) * p1 + (ts * ts) * p2)
	if trail_pts.size() >= 2:
		draw_polyline(trail_pts, Color(0.20, 0.83, 0.60, 0.48), 8.0, false)
		draw_polyline(trail_pts, Color(0.99, 0.94, 0.54, 0.85), 3.2, false)

	# 2. 实体羽箭箭身、金箭簇与翠绿尾羽
	var tip: Vector2 = cur + dir * 20.0
	var tail: Vector2 = cur - dir * 32.0
	draw_line(tail, tip, Color(0.04, 0.05, 0.08, 0.92), 6.2, false)
	draw_line(tail, tip, Color("#fbbf24"), 3.4, false)

	var head := PackedVector2Array([
		tip + dir * 8.0,
		tip - dir * 10.0 + perp * 7.5,
		tip - dir * 6.0,
		tip - dir * 10.0 - perp * 7.5
	])
	draw_colored_polygon(head, Color("#fef08a"))

	var f_front: Vector2 = tail + dir * 14.0
	var fletch1 := PackedVector2Array([f_front, tail + perp * 10.0 - dir * 3.0, tail - dir * 2.0])
	var fletch2 := PackedVector2Array([f_front, tail - perp * 10.0 - dir * 3.0, tail - dir * 2.0])
	draw_colored_polygon(fletch1, Color("#34d399"))
	draw_colored_polygon(fletch2, Color("#059669"))

	# 3. 抵达终点瞬间的命中星火 / 归袋翠金光环
	if t >= 0.78:
		var et: float = clampf((t - 0.78) / 0.22, 0.0, 1.0)
		var ea: float = 1.0 - et
		var ring_r: float = lerpf(10.0, 36.0, et)
		var ring_col: Color = Color(0.20, 0.83, 0.60, ea * 0.88) if is_ret else Color(0.99, 0.88, 0.28, ea * 0.92)
		draw_arc(p2, ring_r, 0.0, TAU, 20, ring_col, 3.0, false)


func play_flying_sword_chase(from_global: Vector2, to_global: Vector2, sword_count: int = 1) -> void:
	## 剑匣剑尊 · 藏锋：出鞘悬浮飞剑随攻击自动错峰破空穿刺追击特效（全程 antialiased=false 严守移动 WebGL2 规范）
	var n: int = clampi(sword_count, 1, 6)
	var p0: Vector2 = from_global - global_position
	var p2: Vector2 = to_global - global_position
	for i in range(n):
		var arc_off: float = (float(i) - float(n - 1) * 0.5) * 34.0
		_fx_list.append({
			"kind": "flying_sword_chase",
			"pos": p2,
			"from_pos": p0 + Vector2(0.0, arc_off * 0.45),
			"to_pos": p2 + Vector2(0.0, arc_off * 0.28),
			"arc_lift": -arc_off * 1.15 - 24.0,
			"delay": float(i) * 0.045,
			"elapsed": 0.0,
			"duration": 0.28
		})
	queue_redraw()


func _draw_flying_sword_chase(t: float, fx: Dictionary) -> void:
	var p0: Vector2 = fx["from_pos"]
	var p2: Vector2 = fx["to_pos"]
	var mid: Vector2 = (p0 + p2) * 0.5
	var p1 := Vector2(mid.x, mid.y + float(fx.get("arc_lift", -28.0)))

	var u: float = 1.0 - t
	var cur: Vector2 = (u * u) * p0 + (2.0 * u * t) * p1 + (t * t) * p2
	var t_prev: float = maxf(0.0, t - 0.16)
	var u_prev: float = 1.0 - t_prev
	var prev: Vector2 = (u_prev * u_prev) * p0 + (2.0 * u_prev * t_prev) * p1 + (t_prev * t_prev) * p2
	var dir: Vector2 = (cur - prev).normalized()
	if dir.length_squared() < 0.001:
		dir = (p2 - p0).normalized()
	if dir.length_squared() < 0.001:
		dir = Vector2.RIGHT
	var perp := Vector2(-dir.y, dir.x)

	# 1. 青金剑气拖尾流光
	var trail_pts := PackedVector2Array()
	for s in range(7):
		var ts: float = lerpf(maxf(0.0, t - 0.34), t, float(s) / 6.0)
		var us: float = 1.0 - ts
		trail_pts.append((us * us) * p0 + (2.0 * us * ts) * p1 + (ts * ts) * p2)
	if trail_pts.size() >= 2:
		draw_polyline(trail_pts, Color(0.18, 0.83, 0.75, 0.52), 10.0, false)
		draw_polyline(trail_pts, Color(0.94, 0.99, 0.98, 0.92), 3.4, false)

	# 2. 破空实体青金飞剑
	var tip: Vector2 = cur + dir * 24.0
	var base: Vector2 = cur - dir * 16.0
	draw_colored_polygon(PackedVector2Array([
		tip,
		cur + dir * 6.0 + perp * 5.0,
		base + perp * 3.2,
		base - perp * 3.2,
		cur + dir * 6.0 - perp * 5.0
	]), Color("#5eead4"))
	draw_line(base, tip, Color("#ffffff"), 2.0, false)
	draw_line(base + perp * 8.0, base - perp * 8.0, Color("#fbbf24"), 2.8, false)

	# 3. 穿刺命中瞬间的青金十字剑星爆裂
	if t >= 0.74:
		var et: float = clampf((t - 0.74) / 0.26, 0.0, 1.0)
		var ea: float = 1.0 - et
		var sl: float = lerpf(12.0, 34.0, et)
		draw_line(p2 + Vector2(-sl, -sl * 0.6), p2 + Vector2(sl, sl * 0.6), Color(0.37, 0.92, 0.83, ea), 3.2, false)
		draw_line(p2 + Vector2(sl * 0.6, -sl), p2 + Vector2(-sl * 0.6, sl), Color(0.99, 0.94, 0.54, ea), 2.8, false)
		draw_arc(p2, lerpf(8.0, 30.0, et), 0.0, TAU, 18, Color(0.18, 0.83, 0.75, ea * 0.88), 2.4, false)
