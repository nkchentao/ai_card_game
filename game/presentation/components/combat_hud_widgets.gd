class_name CombatHudWidgets
extends RefCounted

## 《杀戮尖塔 2》风格成熟商业级战斗 HUD 自定义矢量手绘控件集：
## 1. EnergyOrbWidget: 锻铁焰轮动态能量球（旋转齿轮火焰外环 + 熔岩呼吸内核 + 醒目描边数字）
## 2. PileBadgeWidget: 立体叠卡抽牌堆 / 弃牌堆 / 幽紫灵魂火焰消耗堆 / 右上角牌组图标
## 3. EndTurnMetalButton: 金属斜切六角锻铁结束回合铭牌按钮
## 4. TopIconButton: 顶部暗金石板栏高清矢量图标按钮（战报 / 重开 / 换牌 / 全屏）


class EnergyOrbWidget extends Control:
	var _energy: int = 3
	var _max_energy: int = 3
	var _time: float = 0.0
	var _lbl: Label = null

	func _init() -> void:
		custom_minimum_size = Vector2(106, 106)
		size = Vector2(106, 106)
		pivot_offset = Vector2(53, 53)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

		_lbl = Label.new()
		_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lbl.text = "3/3"
		_lbl.add_theme_font_size_override("font_size", 26)
		_lbl.add_theme_color_override("font_color", Color("#fffbeb"))
		_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.04, 0.02, 1.0))
		_lbl.add_theme_constant_override("outline_size", 6)
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)

	func set_energy(cur: int, max_val: int) -> void:
		_energy = cur
		_max_energy = max_val
		_lbl.text = "%d/%d" % [cur, max_val]
		if cur > 0:
			_lbl.add_theme_color_override("font_color", Color("#fffbeb"))
		else:
			_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
		queue_redraw()

	func play_pulse() -> void:
		if not is_inside_tree():
			return
		pivot_offset = size * 0.5
		scale = Vector2(1.26, 1.26)
		var tw: Tween = create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void:
		_time += delta * (1.25 if _energy > 0 else 0.25)
		queue_redraw()

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var active: bool = (_energy > 0)
		var pulse: float = 0.5 + 0.5 * sin(_time * 2.8)

		# 1. 外圈暖焰柔和辉光
		if active:
			draw_circle(c, 51.0 + pulse * 2.2, Color(0.98, 0.52, 0.14, 0.18 + pulse * 0.08))
		draw_circle(c + Vector2(0, 4), 45.0, Color(0.02, 0.03, 0.06, 0.52))

		# 2. 缓慢旋转的 12 齿锻铁焰轮外环
		var spikes: int = 12
		var gear := PackedVector2Array()
		for i in range(spikes * 2):
			var a: float = _time * 0.45 + (TAU / float(spikes * 2)) * float(i)
			var r: float = 47.0 if (i % 2 == 0) else 40.5
			gear.append(c + Vector2(cos(a) * r, sin(a) * r))
		var gear_col: Color = Color("#7c2d12") if active else Color("#334155")
		var gear_rim: Color = Color("#f59e0b") if active else Color("#64748b")
		draw_colored_polygon(gear, gear_col)
		var gear_closed := PackedVector2Array(gear)
		gear_closed.append(gear[0])
		draw_polyline(gear_closed, gear_rim, 2.2, false)

		# 3. 立体青铜倒角外环 + 内层熔岩能量核
		draw_circle(c, 37.5, Color("#b45309") if active else Color("#475569"))
		draw_circle(c, 33.5, Color("#dc2626") if active else Color("#1e293b"))
		draw_circle(c, 28.5, Color("#ea580c") if active else Color("#334155"))
		draw_circle(c, 22.0 + pulse * 2.0, Color(0.99, 0.72, 0.22, 0.75 if active else 0.18))

		# 4. 顶部新月金属高光与装饰铆钉
		draw_arc(c, 34.0, -PI * 0.85, -PI * 0.15, 20, Color(1.0, 0.94, 0.72, 0.78 if active else 0.30), 3.0, false)
		draw_arc(c, 37.5, 0.0, TAU, 36, Color("#fde68a") if active else Color("#94a3b8"), 2.4, false)
		if active:
			for k in range(3):
				var ka: float = -_time * 1.4 + float(k) * (TAU / 3.0)
				var kp: Vector2 = c + Vector2(cos(ka), sin(ka)) * 25.0
				draw_circle(kp, 3.2, Color(1.0, 0.95, 0.75, 0.72))


class PileBadgeWidget extends Control:
	## 立体手绘风卡堆徽章：draw（红金叠卡）、discard（蓝银叠卡）、exhaust（紫焰魂章）、deck（右上精巧牌组）
	signal pressed()

	var mode: String = "draw"
	var _count: int = 0
	var _hovered: bool = false
	var _pressed_down: bool = false
	var _time: float = 0.0
	var _count_lbl: Label = null
	var _title_lbl: Label = null

	func _init(p_mode: String = "draw") -> void:
		mode = p_mode
		if mode == "deck":
			custom_minimum_size = Vector2(68, 42)
			size = Vector2(68, 42)
		elif mode == "exhaust":
			custom_minimum_size = Vector2(66, 74)
			size = Vector2(66, 74)
		else:
			custom_minimum_size = Vector2(82, 88)
			size = Vector2(82, 88)
		pivot_offset = size * 0.5
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void: _hovered = true; queue_redraw())
		mouse_exited.connect(func() -> void: _hovered = false; _pressed_down = false; queue_redraw())

		_count_lbl = Label.new()
		_count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_count_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_count_lbl.text = "0"
		_count_lbl.add_theme_font_size_override("font_size", 15 if mode == "deck" else 17)
		_count_lbl.add_theme_color_override("font_color", Color("#ffffff"))
		_count_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.04, 0.08, 1.0))
		_count_lbl.add_theme_constant_override("outline_size", 4)
		_count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_count_lbl)

		if mode != "deck":
			_title_lbl = Label.new()
			_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_title_lbl.text = "抽牌堆" if mode == "draw" else ("弃牌堆" if mode == "discard" else "消耗")
			_title_lbl.add_theme_font_size_override("font_size", 12)
			_title_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
			_title_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.10, 0.95))
			_title_lbl.add_theme_constant_override("outline_size", 3)
			_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(_title_lbl)

		_layout_labels()

	func _layout_labels() -> void:
		if mode == "deck":
			_count_lbl.position = Vector2(36, 16)
			_count_lbl.size = Vector2(28, 22)
		elif mode == "exhaust":
			_count_lbl.position = Vector2(36, 30)
			_count_lbl.size = Vector2(28, 24)
			_title_lbl.position = Vector2(0, 56)
			_title_lbl.size = Vector2(size.x, 18)
		elif mode == "draw":
			_count_lbl.position = Vector2(46, 40)
			_count_lbl.size = Vector2(32, 26)
			_title_lbl.position = Vector2(0, 68)
			_title_lbl.size = Vector2(size.x, 18)
		else:
			_count_lbl.position = Vector2(4, 40)
			_count_lbl.size = Vector2(32, 26)
			_title_lbl.position = Vector2(0, 68)
			_title_lbl.size = Vector2(size.x, 18)

	func set_count(cnt: int) -> void:
		_count = cnt
		_count_lbl.text = str(cnt)
		if mode == "exhaust":
			modulate.a = 1.0 if (cnt > 0 or _hovered) else 0.56
		queue_redraw()

	func play_pulse() -> void:
		if not is_inside_tree():
			return
		pivot_offset = size * 0.5
		scale = Vector2(1.22, 1.22)
		var tw: Tween = create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var mb: InputEventMouseButton = event
			if mb.pressed:
				_pressed_down = true
				queue_redraw()
			else:
				var was_down: bool = _pressed_down
				_pressed_down = false
				queue_redraw()
				if was_down and Rect2(Vector2.ZERO, size).has_point(mb.position):
					pressed.emit()
					accept_event()

	func _process(delta: float) -> void:
		if mode == "exhaust" and _count > 0:
			_time += delta * 3.0
			queue_redraw()

	func _draw() -> void:
		var lift: float = -3.0 if (_hovered and not _pressed_down) else (1.5 if _pressed_down else 0.0)
		var hi: float = 0.14 if _hovered else 0.0

		if mode == "deck":
			# 右上角成熟牌组图标：精致三张叠卡剪影 + 暖金角标
			var bg_col: Color = Color(0.16, 0.22, 0.32, 0.90) if not _hovered else Color(0.24, 0.34, 0.48, 0.96)
			draw_rect(Rect2(2, 2 + lift, size.x - 4, size.y - 4), bg_col)
			draw_rect(Rect2(2, 2 + lift, size.x - 4, size.y - 4), Color("#fbbf24") if _hovered else Color("#64748b"), false, 2.0)
			# 叠卡小图标（左侧）
			_draw_mini_card(Vector2(14, 21 + lift), -0.18, Vector2(18, 25), Color("#6d2828"), Color("#d97706"))
			_draw_mini_card(Vector2(21, 20 + lift), 0.02, Vector2(18, 25), Color("#9f2d2d"), Color("#fde047"))
			# 右下角数字底丸
			draw_circle(Vector2(50, 27 + lift), 12.5, Color("#1e293b"))
			draw_arc(Vector2(50, 27 + lift), 12.5, 0.0, TAU, 24, Color("#fbbf24"), 2.0, true)
			return

		if mode == "exhaust":
			# 幽紫灵魂火焰消耗堆徽章
			var c := Vector2(30, 32 + lift)
			var wave: float = sin(_time) * 2.0 if _count > 0 else 0.0
			draw_circle(c + Vector2(0, 3), 24.0, Color(0.02, 0.02, 0.05, 0.52))
			if _count > 0 or _hovered:
				draw_circle(c, 26.0 + wave, Color(0.76, 0.22, 0.85, 0.26))
			draw_circle(c, 22.0, Color("#4a154b").lightened(hi))
			draw_arc(c, 22.0, 0.0, TAU, 32, Color("#f0abfc") if _hovered else Color("#c084fc"), 2.8, true)
			# 中心燃烧紫炎图标
			var flame := PackedVector2Array([
				c + Vector2(0, -14 - wave * 0.4),
				c + Vector2(10, 2),
				c + Vector2(5, 11),
				c + Vector2(0, 7),
				c + Vector2(-5, 11),
				c + Vector2(-10, 2)
			])
			draw_colored_polygon(flame, Color("#e879f9"))
			var core := PackedVector2Array([c + Vector2(0, -6), c + Vector2(5, 4), c + Vector2(0, 9), c + Vector2(-5, 4)])
			draw_colored_polygon(core, Color("#fdf4ff"))
			# 右下数字圆标
			var bc := Vector2(50, 42 + lift)
			draw_circle(bc, 13.0, Color("#3b0764"))
			draw_arc(bc, 13.0, 0.0, TAU, 24, Color("#f0abfc"), 2.2, true)
			return

		# draw / discard：立体双叠手绘卡背 + 高对比数字圆标
		var is_draw: bool = (mode == "draw")
		var base_c := Vector2(36 if is_draw else 46, 36 + lift)
		var card_main: Color = (Color("#9f2d2d") if is_draw else Color("#1e4e79")).lightened(hi)
		var card_back: Color = (Color("#691c1c") if is_draw else Color("#143554")).lightened(hi)
		var card_rim: Color = Color("#fbbf24") if is_draw else Color("#7dd3fc")
		var tilt_back: float = -0.22 if is_draw else 0.22
		var tilt_front: float = -0.05 if is_draw else 0.05

		# 底层投影
		draw_circle(base_c + Vector2(0, 12), 27.0, Color(0.02, 0.04, 0.08, 0.48))
		# 背面下层卡牌 + 顶层卡牌
		_draw_mini_card(base_c + Vector2(-6 if is_draw else 6, 3), tilt_back, Vector2(40, 54), card_back, card_rim.darkened(0.2))
		_draw_mini_card(base_c, tilt_front, Vector2(42, 56), card_main, Color("#fef08a") if _hovered else card_rim)

		# 卡背中心尖塔徽章纹样
		var emblem := PackedVector2Array([
			base_c + Vector2(0, -13), base_c + Vector2(10, 0),
			base_c + Vector2(0, 13), base_c + Vector2(-10, 0)
		])
		draw_colored_polygon(emblem, Color(card_rim.r, card_rim.g, card_rim.b, 0.85))
		draw_circle(base_c, 4.0, card_main)

		# 醒目金属圆角数字角标
		var badge_c := Vector2(62 if is_draw else 20, 53 + lift)
		draw_circle(badge_c, 15.5, Color("#111827"))
		draw_circle(badge_c, 13.5, Color("#7f1d1d") if is_draw else Color("#1e3a5f"))
		draw_arc(badge_c, 15.0, 0.0, TAU, 28, Color("#fde047") if _hovered else card_rim, 2.6, true)

	func _draw_mini_card(center: Vector2, rot: float, sz: Vector2, fill: Color, rim: Color) -> void:
		var hw: float = sz.x * 0.5
		var hh: float = sz.y * 0.5
		var pts := PackedVector2Array([
			center + Vector2(-hw, -hh).rotated(rot),
			center + Vector2(hw, -hh).rotated(rot),
			center + Vector2(hw, hh).rotated(rot),
			center + Vector2(-hw, hh).rotated(rot)
		])
		draw_colored_polygon(pts, fill)
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		draw_polyline(closed, rim, 2.4, true)


class EndTurnMetalButton extends Control:
	## 《杀戮尖塔 2》风格金属斜切六角锻铁「结束回合」铭牌按钮
	signal pressed()

	var disabled: bool = false
	var _hovered: bool = false
	var _pressed_down: bool = false
	var _scale_tween: Tween = null
	var _main_lbl: Label = null
	var _sub_lbl: Label = null

	func _init() -> void:
		custom_minimum_size = Vector2(170, 60)
		size = Vector2(170, 60)
		pivot_offset = size * 0.5
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(_on_hover_enter)
		mouse_exited.connect(_on_hover_exit)

		_main_lbl = Label.new()
		_main_lbl.position = Vector2(12, 8)
		_main_lbl.size = Vector2(142, 28)
		_main_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_main_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_main_lbl.text = "结束回合"
		_main_lbl.add_theme_font_size_override("font_size", 19)
		_main_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
		_main_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.14, 1.0))
		_main_lbl.add_theme_constant_override("outline_size", 5)
		_main_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_main_lbl)

		_sub_lbl = Label.new()
		_sub_lbl.position = Vector2(12, 34)
		_sub_lbl.size = Vector2(142, 18)
		_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_sub_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_sub_lbl.text = "第 1 回合"
		_sub_lbl.add_theme_font_size_override("font_size", 11)
		_sub_lbl.add_theme_color_override("font_color", Color("#bae6fd"))
		_sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_sub_lbl)

	func set_turn_number(turn: int) -> void:
		_sub_lbl.text = "第 %d 回合" % turn

	func set_disabled_state(is_disabled: bool) -> void:
		disabled = is_disabled
		mouse_default_cursor_shape = Control.CURSOR_ARROW if disabled else Control.CURSOR_POINTING_HAND
		_main_lbl.text = "敌方行动" if disabled else "结束回合"
		_main_lbl.add_theme_color_override("font_color", Color("#94a3b8") if disabled else Color("#fef3c7"))
		queue_redraw()

	func _animate_scale(target_s: float, dur: float = 0.12) -> void:
		if not is_inside_tree():
			return
		pivot_offset = size * 0.5
		if _scale_tween != null and _scale_tween.is_valid():
			_scale_tween.kill()
		_scale_tween = create_tween()
		_scale_tween.tween_property(self, "scale", Vector2(target_s, target_s), dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _on_hover_enter() -> void:
		_hovered = true
		if not disabled:
			_animate_scale(1.06, 0.12)
		queue_redraw()

	func _on_hover_exit() -> void:
		_hovered = false
		_pressed_down = false
		_animate_scale(1.0, 0.12)
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if disabled:
			return
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var mb: InputEventMouseButton = event
			if mb.pressed:
				_pressed_down = true
				_animate_scale(0.95, 0.06)
				queue_redraw()
			else:
				var was_down: bool = _pressed_down
				_pressed_down = false
				_animate_scale(1.06 if _hovered else 1.0, 0.12)
				queue_redraw()
				if was_down and Rect2(Vector2.ZERO, size).has_point(mb.position):
					pressed.emit()
					accept_event()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var y_off: float = 2.0 if _pressed_down else (-2.0 if (_hovered and not disabled) else 0.0)
		var cut: float = 16.0

		# 底层金属投影
		var sh := _hex_plate(w, h, cut, Vector2(0, 5))
		draw_colored_polygon(sh, Color(0.04, 0.06, 0.10, 0.52))

		# 外层锻金明快钴蓝斜切翼板
		var outer := _hex_plate(w, h, cut, Vector2(0, y_off))
		var bg_col: Color
		var rim_col: Color
		if disabled:
			bg_col = Color("#334155")
			rim_col = Color("#64748b")
		elif _hovered:
			bg_col = Color("#1d6fa5")
			rim_col = Color("#fef08a")
		else:
			bg_col = Color("#185a8a")
			rim_col = Color("#eab308")
		draw_colored_polygon(outer, bg_col)

		# 内层上半明亮光泽切面
		var inner_top := PackedVector2Array([
			Vector2(cut + 3, 5 + y_off), Vector2(w - cut - 3, 5 + y_off),
			Vector2(w - 7, h * 0.48 + y_off), Vector2(7, h * 0.48 + y_off)
		])
		draw_colored_polygon(inner_top, Color(0.68, 0.90, 1.0, 0.22 if not disabled else 0.06))

		# 双层锻造金属镶边（外深轮廓 + 明亮暖金镶边 + 内细线）
		var outer_edge := PackedVector2Array(outer)
		outer_edge.append(outer[0])
		draw_polyline(outer_edge, Color(0.06, 0.08, 0.14, 0.92), 5.0, false)
		draw_polyline(outer_edge, rim_col, 3.0, false)
		var inner := _hex_plate(w - 10, h - 10, cut - 3, Vector2(5, 5 + y_off))
		var inner_edge := PackedVector2Array(inner)
		inner_edge.append(inner[0])
		draw_polyline(inner_edge, Color(rim_col.r, rim_col.g, rim_col.b, 0.58), 1.4, false)

		# 左右金属铆钉点缀
		draw_circle(Vector2(13, h * 0.5 + y_off), 3.6, rim_col)
		draw_circle(Vector2(w - 13, h * 0.5 + y_off), 3.6, rim_col)

	static func _hex_plate(w: float, h: float, cut: float, off: Vector2) -> PackedVector2Array:
		return PackedVector2Array([
			off + Vector2(cut, 2),
			off + Vector2(w - cut, 2),
			off + Vector2(w - 2, h * 0.5),
			off + Vector2(w - cut, h - 2),
			off + Vector2(cut, h - 2),
			off + Vector2(2, h * 0.5)
		])


class TopIconButton extends Control:
	## 顶部暗金石板栏精致图标按钮（支持 log / retry / draft / fullscreen）
	signal pressed()
	signal pressed_down()

	var icon_kind: String = "log"
	var label_text: String = ""
	var _hovered: bool = false
	var _pressed_down: bool = false
	var _active_highlight: bool = false
	var _lbl: Label = null

	func _init(p_kind: String, p_text: String) -> void:
		icon_kind = p_kind
		label_text = p_text
		var btn_w: float = 70.0 if p_kind == "ai" else 60.0
		custom_minimum_size = Vector2(btn_w, 34)
		size = Vector2(btn_w, 34)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void: _hovered = true; queue_redraw())
		mouse_exited.connect(func() -> void: _hovered = false; _pressed_down = false; queue_redraw())

		_lbl = Label.new()
		_lbl.position = Vector2(23, 0)
		_lbl.size = Vector2(btn_w - 25.0, 34)
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lbl.text = p_text
		_lbl.add_theme_font_size_override("font_size", 12)
		_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)

	func set_label(txt: String) -> void:
		label_text = txt
		_lbl.text = txt

	func set_active_highlight(active: bool) -> void:
		_active_highlight = active
		if _lbl != null:
			_lbl.add_theme_color_override("font_color", Color("#fef08a") if active else Color("#e2e8f0"))
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var mb: InputEventMouseButton = event
			if mb.pressed:
				_pressed_down = true
				queue_redraw()
				pressed_down.emit()
			else:
				var was_down: bool = _pressed_down
				_pressed_down = false
				queue_redraw()
				if was_down and Rect2(Vector2.ZERO, size).has_point(mb.position):
					pressed.emit()
					accept_event()

	func _draw() -> void:
		var r := Rect2(1, 1, size.x - 2, size.y - 2)
		var bg: Color
		var rim: Color
		if _active_highlight:
			bg = Color(0.08, 0.42, 0.30, 0.96) if not _hovered else Color(0.11, 0.52, 0.36, 0.98)
			rim = Color("#fde047")
		else:
			bg = Color(0.22, 0.30, 0.42, 0.92) if _hovered else Color(0.12, 0.16, 0.24, 0.85)
			rim = Color("#fde047") if _hovered else Color("#4b627f")
		draw_rect(r, bg)
		draw_rect(r, rim, false, 2.0 if _active_highlight else 1.8)

		var ic := Vector2(14, size.y * 0.5)
		var col: Color = Color("#4ade80") if _active_highlight else (Color("#fde047") if _hovered else Color("#cbd5e1"))
		match icon_kind:
			"ai":
				# 芯片星脑矢量图标（全程 antialiased=false，兼容移动 WebGL2）
				draw_rect(Rect2(ic.x - 5.5, ic.y - 5.5, 11.0, 11.0), col, false, 1.8)
				draw_circle(ic, 2.4, Color("#fde047") if _active_highlight else col)
				draw_line(ic + Vector2(-8.0, -2.5), ic + Vector2(-5.5, -2.5), col, 1.5, false)
				draw_line(ic + Vector2(-8.0, 2.5), ic + Vector2(-5.5, 2.5), col, 1.5, false)
				draw_line(ic + Vector2(5.5, -2.5), ic + Vector2(8.0, -2.5), col, 1.5, false)
				draw_line(ic + Vector2(5.5, 2.5), ic + Vector2(8.0, 2.5), col, 1.5, false)
				draw_line(ic + Vector2(0.0, -8.0), ic + Vector2(0.0, -5.5), col, 1.5, false)
				draw_line(ic + Vector2(0.0, 5.5), ic + Vector2(0.0, 8.0), col, 1.5, false)
			"log":
				draw_rect(Rect2(ic.x - 6, ic.y - 7, 12, 14), col, false, 1.8)
				draw_line(ic + Vector2(-3, -3), ic + Vector2(3, -3), col, 1.6)
				draw_line(ic + Vector2(-3, 1), ic + Vector2(3, 1), col, 1.6)
				draw_line(ic + Vector2(-3, 4), ic + Vector2(1, 4), col, 1.6)
			"retry":
				draw_arc(ic, 6.5, 0.4, TAU - 0.5, 16, col, 2.0, true)
				draw_polyline(PackedVector2Array([ic + Vector2(3, -7), ic + Vector2(7, -4), ic + Vector2(3, -1)]), col, 2.0, true)
			"draft":
				draw_polyline(PackedVector2Array([ic + Vector2(3, -6), ic + Vector2(-4, 0), ic + Vector2(3, 6)]), col, 2.2, true)
				draw_line(ic + Vector2(-3, 0), ic + Vector2(6, 0), col, 2.0)
			"map":
				# 折页路线图矢量图标
				draw_polyline(PackedVector2Array([
					ic + Vector2(-7, -5), ic + Vector2(-2, -7), ic + Vector2(2, -5), ic + Vector2(7, -7),
					ic + Vector2(7, 5), ic + Vector2(2, 7), ic + Vector2(-2, 5), ic + Vector2(-7, 7), ic + Vector2(-7, -5)
				]), col, 1.7, true)
				draw_line(ic + Vector2(-2, -7), ic + Vector2(-2, 5), col, 1.3)
				draw_line(ic + Vector2(2, -5), ic + Vector2(2, 7), col, 1.3)
			"fullscreen":
				draw_polyline(PackedVector2Array([ic + Vector2(-6, -2), ic + Vector2(-6, -6), ic + Vector2(-2, -6)]), col, 1.8)
				draw_polyline(PackedVector2Array([ic + Vector2(2, -6), ic + Vector2(6, -6), ic + Vector2(6, -2)]), col, 1.8)
				draw_polyline(PackedVector2Array([ic + Vector2(6, 2), ic + Vector2(6, 6), ic + Vector2(2, 6)]), col, 1.8)
				draw_polyline(PackedVector2Array([ic + Vector2(-2, 6), ic + Vector2(-6, 6), ic + Vector2(-6, 2)]), col, 1.8)


class StarCounterWidget extends Control:
	## 储君（Regent）专属动态星星计数器：平时隐藏，角色首次拿到星星牌或获得星星后立刻显现！
	var _stars: int = 0
	var _time: float = 0.0
	var _lbl: Label = null

	func _init() -> void:
		custom_minimum_size = Vector2(72, 72)
		size = Vector2(72, 72)
		pivot_offset = Vector2(36, 36)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

		_lbl = Label.new()
		_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lbl.text = "0"
		_lbl.add_theme_font_size_override("font_size", 22)
		_lbl.add_theme_color_override("font_color", Color("#fef08a"))
		_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.06, 0.22, 1.0))
		_lbl.add_theme_constant_override("outline_size", 5)
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)

	func set_stars(val: int) -> void:
		var changed: bool = (_stars != val)
		_stars = maxi(0, val)
		_lbl.text = str(_stars)
		_lbl.add_theme_color_override("font_color", Color("#fef08a") if _stars > 0 else Color("#cbd5e1"))
		if changed and visible:
			play_pulse()
		queue_redraw()

	func play_pulse() -> void:
		if not is_inside_tree():
			return
		pivot_offset = size * 0.5
		scale = Vector2(1.28, 1.28)
		var tw: Tween = create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void:
		if not visible:
			return
		_time += delta * (1.4 if _stars > 0 else 0.4)
		queue_redraw()

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var active: bool = (_stars > 0)
		var pulse: float = 0.5 + 0.5 * sin(_time * 3.0)
		if active:
			draw_circle(c, 34.0 + pulse * 2.5, Color(0.98, 0.80, 0.16, 0.22 + pulse * 0.10))
		draw_circle(c + Vector2(0, 3), 29.0, Color(0.02, 0.03, 0.08, 0.55))
		draw_circle(c, 27.0, Color("#1e1b4b") if active else Color("#1e293b"))
		draw_arc(c, 27.0, 0.0, TAU, 32, Color("#fbbf24") if active else Color("#64748b"), 2.4, true)
		# 绘制五角星璀璨主体
		var pts := PackedVector2Array()
		for i in range(10):
			var a: float = -PI * 0.5 + _time * 0.35 + float(i) * (TAU / 10.0)
			var r: float = 24.0 if (i % 2 == 0) else 12.0
			pts.append(c + Vector2(cos(a) * r, sin(a) * r))
		draw_colored_polygon(pts, Color("#f59e0b") if active else Color("#475569"))
		var pts_c := PackedVector2Array(pts)
		pts_c.append(pts[0])
		draw_polyline(pts_c, Color("#fef08a") if active else Color("#94a3b8"), 1.8, true)
		draw_circle(c, 11.0, Color(0.18, 0.12, 0.36, 0.86))


class OstyCompanionWidget extends Control:
	## 亡灵契约师（Necrobinder）奥斯提骷髅手动态伴随舞台控件：
	## 严格默认隐藏；当任意角色首次打出「召唤」卡牌后立刻浮现于英雄身前，带独立血条与受击/攻击表现！
	var _hp: int = 0
	var _max_hp: int = 0
	var _time: float = 0.0
	var _tex_rect: TextureRect = null
	var _hp_bar_bg: Panel = null
	var _hp_bar_fill: ColorRect = null
	var _hp_lbl: Label = null
	var _name_lbl: Label = null
	var _base_tex_y: float = 6.0

	func _init() -> void:
		custom_minimum_size = Vector2(124, 176)
		size = Vector2(124, 176)
		pivot_offset = Vector2(62, 100)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

		_tex_rect = TextureRect.new()
		_tex_rect.position = Vector2(10, _base_tex_y)
		_tex_rect.size = Vector2(104, 126)
		_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if ResourceLoader.exists("res://assets/art/osty_hand.svg"):
			_tex_rect.texture = load("res://assets/art/osty_hand.svg")
		add_child(_tex_rect)

		_name_lbl = Label.new()
		_name_lbl.position = Vector2(0, 132)
		_name_lbl.size = Vector2(124, 18)
		_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_name_lbl.text = "奥斯提"
		_name_lbl.add_theme_font_size_override("font_size", 12)
		_name_lbl.add_theme_color_override("font_color", Color("#e9d5ff"))
		_name_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.10, 0.95))
		_name_lbl.add_theme_constant_override("outline_size", 3)
		_name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_name_lbl)

		_hp_bar_bg = Panel.new()
		_hp_bar_bg.position = Vector2(14, 152)
		_hp_bar_bg.size = Vector2(96, 12)
		_hp_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bg_st := StyleBoxFlat.new()
		bg_st.bg_color = Color("#1b1328")
		bg_st.border_color = Color("#a855f7")
		bg_st.set_border_width_all(1)
		bg_st.set_corner_radius_all(4)
		_hp_bar_bg.add_theme_stylebox_override("panel", bg_st)
		add_child(_hp_bar_bg)

		_hp_bar_fill = ColorRect.new()
		_hp_bar_fill.position = Vector2(1, 1)
		_hp_bar_fill.size = Vector2(94, 10)
		_hp_bar_fill.color = Color("#34d399")
		_hp_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hp_bar_bg.add_child(_hp_bar_fill)

		_hp_lbl = Label.new()
		_hp_lbl.position = Vector2(14, 149)
		_hp_lbl.size = Vector2(96, 18)
		_hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_hp_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_hp_lbl.text = "0/0"
		_hp_lbl.add_theme_font_size_override("font_size", 11)
		_hp_lbl.add_theme_color_override("font_color", Color("#ffffff"))
		_hp_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.02, 0.08, 1.0))
		_hp_lbl.add_theme_constant_override("outline_size", 3)
		_hp_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_hp_lbl)

	func sync_osty(summoned: bool, hp: int, max_hp: int) -> void:
		var newly_shown: bool = (summoned and not visible)
		visible = summoned
		_hp = maxi(0, hp)
		_max_hp = maxi(1, max_hp)
		var ratio: float = clampf(float(_hp) / float(_max_hp), 0.0, 1.0)
		_hp_bar_fill.size.x = 94.0 * ratio
		var alive: bool = (_hp > 0)
		_hp_bar_fill.color = Color("#34d399") if alive else Color("#475569")
		_hp_lbl.text = ("%d/%d" % [_hp, max_hp]) if alive else ("已阵亡 (0/%d)" % max_hp)
		_tex_rect.modulate = Color(1.0, 1.0, 1.0, 1.0) if alive else Color(0.55, 0.52, 0.62, 0.48)
		if newly_shown:
			play_summon_pop()

	func play_summon_pop() -> void:
		if not is_inside_tree():
			return
		scale = Vector2(0.35, 0.35)
		modulate = Color(1.2, 0.9, 1.4, 0.0)
		var tw: Tween = create_tween()
		tw.set_parallel(true)
		tw.tween_property(self, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "modulate", Color.WHITE, 0.28)

	func play_hit_flash() -> void:
		if not is_inside_tree() or not visible:
			return
		var orig_x: float = _tex_rect.position.x
		_tex_rect.modulate = Color(1.8, 0.55, 0.55, 1.0)
		var tw: Tween = create_tween()
		tw.tween_property(_tex_rect, "position:x", orig_x - 10.0, 0.06)
		tw.tween_property(_tex_rect, "position:x", orig_x + 6.0, 0.07)
		tw.tween_property(_tex_rect, "position:x", orig_x, 0.08)
		tw.tween_property(_tex_rect, "modulate", Color.WHITE if _hp > 0 else Color(0.55, 0.52, 0.62, 0.48), 0.14)

	func play_lunge() -> void:
		if not is_inside_tree() or not visible:
			return
		var orig_x: float = _tex_rect.position.x
		var tw: Tween = create_tween()
		tw.tween_property(_tex_rect, "position:x", orig_x + 26.0, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(_tex_rect, "position:x", orig_x, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

	func _process(delta: float) -> void:
		if not visible:
			return
		_time += delta
		if _hp > 0:
			_tex_rect.position.y = _base_tex_y + sin(_time * 2.6) * 5.0


class OrbSlotsWidget extends Control:
	## 故障机器人（Defect）周身环绕充能球轨道控件（1:1 复刻《杀戮尖塔 2》故障机器人环绕视觉）：
	## - 平时隐藏；角色持有充能球牌或首次生成充能球时自动显现（每名英雄默认初始 1 个充能球槽位）；
	## - 挂载于英雄舞台自由定位锚点之上，充能球以英雄躯干为中心呈大圆弧环绕周身，0 号即将激发位位于最右前方带金环高亮！
	var _slots: int = 0
	var _orbs: Array[Dictionary] = []
	var _focus: int = 0
	var _time: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(264, 248)
		size = Vector2(264, 248)
		clip_contents = false
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func sync_orbs(unlocked: bool, slot_count: int, orbs_arr: Array[Dictionary], focus_val: int) -> void:
		visible = unlocked and slot_count > 0
		_slots = maxi(0, slot_count)
		_orbs = orbs_arr.duplicate(true)
		_focus = focus_val
		queue_redraw()

	func _process(delta: float) -> void:
		if not visible:
			return
		_time += delta
		queue_redraw()

	func _draw() -> void:
		if _slots <= 0:
			return
		var n: int = _slots
		var center := Vector2(size.x * 0.5, size.y * 0.52)
		var rx: float = 132.0
		var ry: float = 114.0
		var font: Font = ThemeDB.fallback_font

		# 淡淡的半环绕科技星轨（勾勒《杀戮尖塔 2》环绕英雄的轨道层次感）
		var arc_pts: PackedVector2Array = PackedVector2Array()
		for seg in range(33):
			var a: float = lerpf(-PI * 0.04, -PI * 0.96, float(seg) / 32.0)
			arc_pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(arc_pts, Color(0.28, 0.72, 0.96, 0.24), 1.6, true)

		# 1:1 复刻故障机器人：0 号（下一次将被激发）位于右前上方，其余槽位逆时针环绕过头顶延伸至左后侧
		var start_angle: float = -PI * 0.50
		var end_angle: float = -PI * 0.50
		if n == 2:
			start_angle = -PI * 0.28
			end_angle = -PI * 0.72
		elif n == 3:
			start_angle = -PI * 0.18
			end_angle = -PI * 0.82
		elif n <= 6:
			start_angle = -PI * 0.10
			end_angle = -PI * 0.90
		elif n > 6:
			start_angle = -PI * 0.02
			end_angle = -PI * 0.98

		for i in range(n):
			var t: float = 0.5 if n == 1 else (float(i) / float(n - 1))
			var ang: float = lerpf(start_angle, end_angle, t)
			var bob: float = sin(_time * 2.5 + float(i) * 0.95) * 3.5
			var pos := center + Vector2(cos(ang) * rx, sin(ang) * ry + bob)
			var r: float = 17.5 if n <= 5 else (15.0 if n <= 7 else 13.0)

			# 槽位底环（0 号首发激发位金边高亮脉冲）
			var slot_rim: Color = Color("#fde047") if i == 0 else Color(0.45, 0.76, 0.96, 0.72)
			draw_circle(pos, r + 4.5, Color(0.10, 0.22, 0.36, 0.32))
			draw_circle(pos, r + 2.0, Color(0.05, 0.11, 0.20, 0.78))
			draw_arc(pos, r + 2.0, 0.0, TAU, 28, slot_rim, 2.3 if i == 0 else 1.5, true)
			if i < _orbs.size():
				var orb: Dictionary = _orbs[i]
				var ot: String = str(orb.get("type", "lightning"))
				var fill_c := Color("#facc15")
				var core_c := Color("#fef9c3")
				var glow_c := Color(0.98, 0.80, 0.12, 0.28)
				var val_txt: String = ""
				match ot:
					"lightning":
						fill_c = Color("#eab308")
						core_c = Color("#fef08a")
						glow_c = Color(0.98, 0.82, 0.14, 0.30)
						val_txt = str(maxi(0, 3 + _focus))
					"frost":
						fill_c = Color("#38bdf8")
						core_c = Color("#e0f2fe")
						glow_c = Color(0.22, 0.76, 0.98, 0.30)
						val_txt = str(maxi(0, 2 + _focus))
					"dark":
						fill_c = Color("#9333ea")
						core_c = Color("#f3e8ff")
						glow_c = Color(0.62, 0.26, 0.95, 0.32)
						val_txt = str(int(orb.get("charge", 6)))
					"plasma":
						fill_c = Color("#06b6d4")
						core_c = Color("#cffafe")
						glow_c = Color(0.10, 0.85, 0.92, 0.32)
						val_txt = "+1"
					"glass":
						fill_c = Color("#cbd5e1")
						core_c = Color("#ffffff")
						glow_c = Color(0.88, 0.94, 1.0, 0.30)
						val_txt = str(int(orb.get("charge", 4)))
					"miner_orb":
						fill_c = Color("#d97706")
						core_c = Color("#fef3c7")
						glow_c = Color(0.96, 0.65, 0.14, 0.32)
						val_txt = "材"
					"turret":
						fill_c = Color("#dc2626")
						core_c = Color("#fecaca")
						glow_c = Color(0.95, 0.24, 0.24, 0.34)
						val_txt = str(maxi(1, 9 + _focus))
					"land_mine":
						fill_c = Color("#ea580c")
						core_c = Color("#fde047")
						glow_c = Color(0.98, 0.52, 0.12, 0.34)
						val_txt = "雷"
				draw_circle(pos, r + 6.5, glow_c)
				draw_circle(pos, r - 1.2, fill_c)
				draw_circle(pos + Vector2(-3.5, -3.5), r * 0.42, core_c)
				if font != null and not val_txt.is_empty():
					draw_string(font, pos + Vector2(-9.0, 5.0), val_txt, HORIZONTAL_ALIGNMENT_CENTER, 18.0, 12, Color("#0f172a"))


class FoolQuiverWidget extends Control:
	## 愚者（Fool）实体羽箭箭袋舞台挂件：
	## - 平时隐藏；牌组含射箭体系或解锁 arrows_ui_unlocked 后显现于英雄身侧；
	## - 直观展示每一支可用实体翠羽金箭（箭在袋中时插着发光羽箭上下微浮，射出钉在怪物身上时显示空箭位），射出/飞回均有脉冲反馈！
	var _avail: int = 1
	var _max_arrows: int = 1
	var _time: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(68, 96)
		size = Vector2(68, 96)
		pivot_offset = Vector2(34, 48)
		clip_contents = false
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func sync_quiver(unlocked: bool, avail: int, max_arrows: int) -> void:
		var prev_avail: int = _avail
		visible = unlocked and max_arrows > 0
		_max_arrows = maxi(1, max_arrows)
		_avail = clampi(avail, 0, _max_arrows)
		if visible and _avail != prev_avail:
			play_pulse()
		queue_redraw()

	func get_quiver_global_center() -> Vector2:
		return global_position + Vector2(size.x * 0.5, 28.0)

	func play_pulse() -> void:
		if not is_inside_tree():
			return
		pivot_offset = size * 0.5
		scale = Vector2(1.24, 1.24)
		var tw: Tween = create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void:
		if not visible:
			return
		_time += delta * 2.8
		queue_redraw()

	func _draw() -> void:
		var cx: float = size.x * 0.5
		var slot_n: int = mini(_max_arrows, 4)

		# 1. 底部柔和阴影
		draw_circle(Vector2(cx, 74.0), 21.0, Color(0.02, 0.04, 0.08, 0.46))

		# 2. 箭位中的实体翠羽金箭（插在箭袋口上方，有箭时发光悬浮，无箭时显示暗虚槽位）
		for i in range(slot_n):
			var spread: float = (float(i) - float(slot_n - 1) * 0.5) * 11.0
			var tilt: float = (float(i) - float(slot_n - 1) * 0.5) * 0.13 - 0.08
			var has_arrow: bool = (i < _avail)
			var bob: float = sin(_time + float(i) * 1.1) * 2.5 if has_arrow else 0.0
			var base_pt := Vector2(cx + spread * 0.55, 50.0 + bob)
			var dir := Vector2(sin(tilt), -cos(tilt)) # 向上斜指
			var perp := Vector2(-dir.y, dir.x)
			var top_pt: Vector2 = base_pt + dir * 38.0

			if has_arrow:
				# 箭杆与箭尾翠羽（箭头朝下插在筒内，翠绿尾羽与金尾扣露在箭筒上方，一目了然！）
				draw_line(base_pt, top_pt, Color(0.04, 0.06, 0.10, 0.90), 5.0, false)
				draw_line(base_pt, top_pt, Color("#fbbf24"), 2.6, false)
				var f_low: Vector2 = top_pt - dir * 15.0
				var fl1 := PackedVector2Array([f_low, top_pt + perp * 8.5 + dir * 2.0, top_pt + dir * 2.0])
				var fl2 := PackedVector2Array([f_low, top_pt - perp * 8.5 + dir * 2.0, top_pt + dir * 2.0])
				draw_colored_polygon(fl1, Color("#34d399"))
				draw_colored_polygon(fl2, Color("#10b981"))
				draw_circle(top_pt + dir * 3.0, 2.8, Color("#fef08a"))
			else:
				# 空箭槽暗影指示线（告诉玩家那支箭飞出去了！）
				draw_line(base_pt, base_pt + dir * 28.0, Color(0.38, 0.46, 0.58, 0.42), 2.2, false)
				draw_circle(base_pt + dir * 28.0, 3.0, Color(0.38, 0.46, 0.58, 0.42))

		# 3. 精致皮质金箍箭筒主体（盖在箭杆下半段之上）
		var quiver_poly := PackedVector2Array([
			Vector2(cx - 16.0, 38.0),
			Vector2(cx + 16.0, 36.0),
			Vector2(cx + 12.0, 74.0),
			Vector2(cx - 12.0, 74.0)
		])
		draw_colored_polygon(quiver_poly, Color("#451a03") if _avail > 0 else Color("#1e293b"))
		var q_edge := PackedVector2Array(quiver_poly)
		q_edge.append(quiver_poly[0])
		var rim_col: Color = Color("#34d399") if _avail > 0 else Color("#64748b")
		draw_polyline(q_edge, Color("#d97706") if _avail > 0 else Color("#475569"), 2.2, false)
		# 箭筒口翡翠金镶边箍带
		draw_line(Vector2(cx - 17.0, 39.0), Vector2(cx + 17.0, 37.0), rim_col, 3.6, false)

		# 4. 底部羽箭计数铭牌（如 "箭 1/1" 或 "空 0/1"）
		var pill := Rect2(4.0, 76.0, size.x - 8.0, 17.0)
		draw_rect(pill, Color(0.05, 0.08, 0.14, 0.88), true)
		draw_rect(pill, rim_col, false, 1.3)
		var font: Font = ThemeDB.fallback_font
		if font != null:
			var txt: String = ("箭 %d/%d" % [_avail, _max_arrows]) if _avail > 0 else ("射出 0/%d" % _max_arrows)
			var t_col: Color = Color("#a7f3d0") if _avail > 0 else Color("#fca5a5")
			draw_string(font, Vector2(4.0, 89.0), txt, HORIZONTAL_ALIGNMENT_CENTER, size.x - 8.0, 11, t_col)


class FoolMelodyWidget extends Control:
	## 愚者（Fool）专属「哇 · 啾 · 叽」三音符旋律可视化灯谱架：
	## - 平时隐藏；牌组含旋律牌或任一音符 > 0 时显现于英雄头顶左上方；
	## - 打出哪个音立即点亮对应彩色跳动音符（哇=绯红 #fb7185、啾=翠绿 #34d399、叽=天蓝 #38bdf8），三音全亮时绽放金色满和弦光环！
	var _wah: int = 0
	var _cho: int = 0
	var _ki: int = 0
	var _time: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(132, 42)
		size = Vector2(132, 42)
		pivot_offset = Vector2(66, 21)
		clip_contents = false
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func sync_melody(unlocked: bool, wah: int, cho: int, ki: int) -> void:
		var any_lit: bool = (wah > 0 or cho > 0 or ki > 0)
		var changed: bool = (wah != _wah or cho != _cho or ki != _ki)
		visible = unlocked or any_lit
		_wah = maxi(0, wah)
		_cho = maxi(0, cho)
		_ki = maxi(0, ki)
		if visible and changed and any_lit:
			play_pulse()
		queue_redraw()

	func play_pulse() -> void:
		if not is_inside_tree():
			return
		pivot_offset = size * 0.5
		scale = Vector2(1.18, 1.18)
		var tw: Tween = create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void:
		if not visible:
			return
		if _wah > 0 or _cho > 0 or _ki > 0:
			_time += delta * 4.2
			queue_redraw()

	func _draw() -> void:
		var full_chord: bool = (_wah > 0 and _cho > 0 and _ki > 0)
		var bg_r := Rect2(2.0, 4.0, size.x - 4.0, size.y - 8.0)
		if full_chord:
			draw_rect(Rect2(0.0, 2.0, size.x, size.y - 4.0), Color(0.98, 0.80, 0.14, 0.26 + 0.10 * sin(_time)), true)
		draw_rect(bg_r, Color(0.06, 0.09, 0.16, 0.88), true)
		draw_rect(bg_r, Color("#fde047") if full_chord else Color("#475569"), false, 2.0 if full_chord else 1.4)

		# 五线谱暗纹横线
		for l in range(3):
			var ly: float = 13.0 + float(l) * 8.0
			draw_line(Vector2(8.0, ly), Vector2(size.x - 8.0, ly), Color(0.62, 0.72, 0.86, 0.18), 1.0, false)

		var labels: Array[String] = ["哇", "啾", "叽"]
		var vals: Array[int] = [_wah, _cho, _ki]
		var cols: Array[Color] = [Color("#fb7185"), Color("#34d399"), Color("#38bdf8")]
		var font: Font = ThemeDB.fallback_font

		for i in range(3):
			var lit: bool = (vals[i] > 0)
			var bob: float = sin(_time + float(i) * 1.4) * 2.4 if lit else 0.0
			var cx: float = 24.0 + float(i) * 42.0
			var cy: float = 21.0 + bob
			var c_col: Color = cols[i]

			if lit:
				draw_circle(Vector2(cx, cy), 15.5, Color(c_col.r, c_col.g, c_col.b, 0.28))
			draw_circle(Vector2(cx, cy), 13.0, c_col.darkened(0.55) if lit else Color(0.12, 0.16, 0.24, 0.90))
			draw_arc(Vector2(cx, cy), 13.0, 0.0, TAU, 20, Color("#fef08a") if full_chord else (c_col if lit else Color("#334155")), 2.0 if lit else 1.2, false)

			# 左上迷你八分音符小锤头与符干
			var n_pt := Vector2(cx - 8.5, cy - 5.5)
			var n_col: Color = Color("#ffffff") if lit else Color("#64748b")
			draw_circle(n_pt + Vector2(0, 4.0), 2.2, n_col)
			draw_line(n_pt + Vector2(1.8, 4.0), n_pt + Vector2(1.8, -3.5), n_col, 1.4, false)
			draw_line(n_pt + Vector2(1.8, -3.5), n_pt + Vector2(5.2, -1.5), n_col, 1.4, false)

			if font != null:
				var txt_col: Color = Color("#ffffff") if lit else Color("#64748b")
				draw_string(font, Vector2(cx - 11.0, cy + 5.0), labels[i], HORIZONTAL_ALIGNMENT_CENTER, 24.0, 13, txt_col)


class RunesmithRunesWidget extends Control:
	## 符文铁匠（Runesmith）7 槽发光几何符文环 + 火/地/水三元素晶点舞台挂件：
	## - 平时隐藏；牌组含符文体系或铸造符文后显现于英雄头顶弧线
	var _runes: Array[Dictionary] = []
	var _ignis: int = 0
	var _terra: int = 0
	var _aqua: int = 0
	var _time: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(216, 48)
		size = Vector2(216, 48)
		clip_contents = false
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func sync_runes(unlocked: bool, runes_arr: Array[Dictionary], ignis: int, terra: int, aqua: int) -> void:
		var has_any: bool = (not runes_arr.is_empty()) or ignis > 0 or terra > 0 or aqua > 0
		visible = unlocked and has_any
		_runes = runes_arr.duplicate(true)
		_ignis = maxi(0, ignis)
		_terra = maxi(0, terra)
		_aqua = maxi(0, aqua)
		queue_redraw()

	func _process(delta: float) -> void:
		if not visible:
			return
		_time += delta * 2.6
		queue_redraw()

	func _draw() -> void:
		var font: Font = ThemeDB.fallback_font
		# 顶部 7 槽符文石弧列
		for i in range(7):
			var t: float = float(i) / 6.0
			var sx: float = lerpf(20.0, size.x - 20.0, t)
			var sy: float = 20.0 - sin(t * PI) * 8.0
			var pos := Vector2(sx, sy)
			if i < _runes.size():
				var r_dict: Dictionary = _runes[i]
				var r_type: String = str(r_dict.get("type", "firestone"))
				var pot: int = int(r_dict.get("potency", 0))
				var bob: float = sin(_time + float(i) * 0.9) * 2.0
				var rp := pos + Vector2(0, bob)
				var col := Color("#ef4444")
				match r_type:
					"firestone":
						col = Color("#ef4444")
					"protectio":
						col = Color("#f59e0b")
					"spiculum":
						col = Color("#cbd5e1")
					"industria":
						col = Color("#10b981")
					"medicina":
						col = Color("#38bdf8")
				# 棱角六边符文石
				var stone := PackedVector2Array([
					rp + Vector2(0, -12), rp + Vector2(10, -5), rp + Vector2(10, 5),
					rp + Vector2(0, 12), rp + Vector2(-10, 5), rp + Vector2(-10, -5)
				])
				draw_colored_polygon(stone, col.darkened(0.35))
				var s_edge := PackedVector2Array(stone)
				s_edge.append(stone[0])
				draw_polyline(s_edge, col.lightened(0.38), 1.8, false)
				if font != null and pot > 0:
					draw_string(font, rp + Vector2(-10.0, 4.5), str(pot), HORIZONTAL_ALIGNMENT_CENTER, 20.0, 11, Color("#ffffff"))
			else:
				draw_circle(pos, 5.5, Color(0.08, 0.12, 0.20, 0.62))
				draw_arc(pos, 5.5, 0.0, TAU, 12, Color(0.38, 0.48, 0.62, 0.45), 1.2, false)

		# 下方火/地/水三元素微型晶标（仅当有元素库存时绘出）
		if (_ignis > 0 or _terra > 0 or _aqua > 0) and font != null:
			var elem_txt: String = "火%d 地%d 水%d" % [_ignis, _terra, _aqua]
			var er := Rect2(size.x * 0.5 - 52.0, 31.0, 104.0, 15.0)
			draw_rect(er, Color(0.05, 0.08, 0.14, 0.84), true)
			draw_rect(er, Color("#d97706"), false, 1.1)
			draw_string(font, Vector2(er.position.x, 42.5), elem_txt, HORIZONTAL_ALIGNMENT_CENTER, er.size.x, 10, Color("#fde68a"))


class GamblerTableWidget extends Control:
	## 蛇教赌徒（Gambler）扑克四花色连击灯牌 & 活跃赌约进度条挂件：
	## - 平时隐藏；牌组含四花色赌徒牌或签有赌约时显现于英雄上方；
	## - 实时显示本回合已打出的 ♠ ♥ ♣ ♦ 张数（3 张同花点亮金边【同花】，4 花齐聚点亮【大满贯】），下方附带当前赌约进度！
	var _suit_counts: Dictionary = {"spade": 0, "heart": 0, "club": 0, "diamond": 0}
	var _royal_done: bool = false
	var _contract_summary: String = ""

	func _init() -> void:
		custom_minimum_size = Vector2(156, 52)
		size = Vector2(156, 52)
		clip_contents = false
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func sync_gambler_table(unlocked: bool, suits_played: Array[String], royal_done: bool, contracts: Array[Dictionary]) -> void:
		visible = unlocked or (not suits_played.is_empty()) or (not contracts.is_empty())
		_suit_counts = {"spade": 0, "heart": 0, "club": 0, "diamond": 0}
		for s in suits_played:
			if _suit_counts.has(s):
				_suit_counts[s] = int(_suit_counts[s]) + 1
		_royal_done = royal_done
		if not contracts.is_empty():
			var c0: Dictionary = contracts[0]
			var cond_cn: String = "出牌"
			match str(c0.get("cond", "")):
				"play_cards":
					cond_cn = "出牌"
				"spend_gold":
					cond_cn = "花金"
				"draw_cards":
					cond_cn = "抽牌"
				"deal_hits":
					cond_cn = "命中"
			_contract_summary = "契约 %s %d/%d" % [cond_cn, int(c0.get("progress", 0)), int(c0.get("target_val", 1))]
			if contracts.size() > 1:
				_contract_summary += " (+%d)" % (contracts.size() - 1)
		else:
			_contract_summary = ""
		queue_redraw()

	func _draw() -> void:
		var order: Array[String] = ["spade", "heart", "club", "diamond"]
		var font: Font = ThemeDB.fallback_font
		var bar_h: float = 30.0
		var r := Rect2(2.0, 2.0, size.x - 4.0, bar_h)
		draw_rect(r, Color(0.06, 0.08, 0.13, 0.90), true)
		draw_rect(r, Color("#fde047") if _royal_done else Color("#64748b"), false, 2.0 if _royal_done else 1.3)

		for i in range(4):
			var st_key: String = order[i]
			var cnt: int = int(_suit_counts.get(st_key, 0))
			var flushed: bool = (cnt >= 3)
			var card_r := Rect2(7.0 + float(i) * 36.5, 5.0, 33.0, 24.0)
			var card_bg: Color = Color("#fef9c3") if flushed else (Color("#f8fafc") if cnt > 0 else Color(0.15, 0.20, 0.28, 0.88))
			draw_rect(card_r, card_bg, true)
			draw_rect(card_r, Color("#f59e0b") if flushed else (Color("#94a3b8") if cnt > 0 else Color("#334155")), false, 1.8 if flushed else 1.0)

			var sym_c := card_r.position + Vector2(10.0, 12.0)
			var is_red: bool = (st_key == "heart" or st_key == "diamond")
			var sym_col: Color = (Color("#dc2626") if is_red else Color("#0f172a")) if cnt > 0 else (Color(0.86, 0.32, 0.36, 0.50) if is_red else Color(0.58, 0.66, 0.78, 0.50))
			_draw_mini_suit_icon(st_key, sym_c, sym_col)

			if font != null:
				var num_col: Color = Color("#b45309") if flushed else (Color("#0f172a") if cnt > 0 else Color("#64748b"))
				draw_string(font, card_r.position + Vector2(17.5, 16.5), str(cnt), HORIZONTAL_ALIGNMENT_CENTER, 14.0, 12, num_col)

		if not _contract_summary.is_empty() and font != null:
			var cr := Rect2(8.0, 34.0, size.x - 16.0, 16.0)
			draw_rect(cr, Color(0.22, 0.12, 0.04, 0.90), true)
			draw_rect(cr, Color("#f59e0b"), false, 1.2)
			draw_string(font, Vector2(cr.position.x, 46.0), _contract_summary, HORIZONTAL_ALIGNMENT_CENTER, cr.size.x, 10, Color("#fef08a"))

	func _draw_mini_suit_icon(st_key: String, c: Vector2, col: Color) -> void:
		match st_key:
			"diamond":
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5.5), c + Vector2(4.5, 0), c + Vector2(0, 5.5), c + Vector2(-4.5, 0)]), col)
			"heart":
				draw_circle(c + Vector2(-2.2, -1.8), 2.5, col)
				draw_circle(c + Vector2(2.2, -1.8), 2.5, col)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-4.6, -0.6), c + Vector2(4.6, -0.6), c + Vector2(0, 5.5)]), col)
			"spade":
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5.8), c + Vector2(4.6, 0.2), c + Vector2(-4.6, 0.2)]), col)
				draw_circle(c + Vector2(-2.1, 1.0), 2.2, col)
				draw_circle(c + Vector2(2.1, 1.0), 2.2, col)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, 1.5), c + Vector2(2.4, 5.5), c + Vector2(-2.4, 5.5)]), col)
			"club":
				draw_circle(c + Vector2(0, -2.6), 2.3, col)
				draw_circle(c + Vector2(-2.4, 0.8), 2.3, col)
				draw_circle(c + Vector2(2.4, 0.8), 2.3, col)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, 1.2), c + Vector2(2.2, 5.5), c + Vector2(-2.2, 5.5)]), col)


class SwordboxWidget extends Control:
	## 剑匣剑尊 · 藏锋（标准模式二原创单精品角色）专属青铜剑匣 & 出鞘悬浮飞剑阵实体舞台挂件：
	## - 平时隐藏；仅当角色持有剑匣机制卡牌或进入藏锋战斗（st.swordbox_ui_unlocked）时显现于英雄舞台；
	## - 左侧（英雄背后）：绘制青铜饕餮纹剑匣及 max_swords 个剑槽，在匣飞剑露出璀璨青金剑柄与剑穗，空槽显示暗孔，下方铭牌「匣 X/M · 护+2X」；
	## - 右前上方（英雄肩前空中）：弧形悬浮绘制 unsheathed_swords 把呼吸浮动、剑尖斜指敌阵的发光青金实体飞剑，附带「出鞘 Y · 追击」微标！
	var _sheathed: int = 3
	var _unsheathed: int = 0
	var _max_swords: int = 3
	var _chase_dmg: int = 2
	var _time: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(290, 210)
		size = Vector2(290, 210)
		clip_contents = false
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func sync_swordbox(unlocked: bool, sheathed_cnt: int, unsheathed_cnt: int, max_cnt: int, chase_bonus: int = 0) -> void:
		visible = unlocked
		_max_swords = clampi(max_cnt, 1, 6)
		_sheathed = clampi(sheathed_cnt, 0, _max_swords)
		_unsheathed = clampi(unsheathed_cnt, 0, _max_swords)
		_chase_dmg = maxi(1, 2 + chase_bonus)
		queue_redraw()

	func get_unsheathed_launch_global() -> Vector2:
		return global_position + Vector2(226.0, 58.0)

	func play_pulse() -> void:
		if not is_inside_tree() or not visible:
			return
		pivot_offset = Vector2(40.0, 118.0)
		scale = Vector2(1.16, 1.16)
		var tw: Tween = create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void:
		if not visible:
			return
		_time += delta
		queue_redraw()

	func _draw() -> void:
		var font: Font = ThemeDB.fallback_font
		var box_origin := Vector2(8.0, 68.0)
		var box_w: float = 54.0
		var box_h: float = 96.0

		# 1. 左侧青铜饕餮纹剑匣与 max_swords 剑槽
		var slot_step: float = (box_w - 10.0) / float(maxi(1, _max_swords))
		for i in range(_max_swords):
			var sx: float = box_origin.x + 5.0 + slot_step * (float(i) + 0.5)
			if i < _sheathed:
				# 匣中飞剑露出的发光青金剑柄与护手
				var hilt_top := Vector2(sx, box_origin.y - 22.0 - float(i % 2) * 4.0)
				var hilt_bot := Vector2(sx, box_origin.y + 2.0)
				draw_line(hilt_top, hilt_bot, Color("#050b10"), 5.2, false)
				draw_line(hilt_top, hilt_bot, Color("#d97706"), 2.8, false)
				draw_line(Vector2(sx - 5.5, box_origin.y - 2.0), Vector2(sx + 5.5, box_origin.y - 2.0), Color("#fde047"), 2.6, false)
				draw_circle(hilt_top, 3.2, Color("#2dd4bf"))
			else:
				# 空剑槽暗色插孔（已出鞘或已震碎）
				draw_circle(Vector2(sx, box_origin.y - 3.0), 3.0, Color(0.06, 0.10, 0.14, 0.85))
				draw_arc(Vector2(sx, box_origin.y - 3.0), 3.0, 0.0, TAU, 10, Color(0.35, 0.45, 0.55, 0.55), 1.0, false)

		# 青铜剑匣箱体与金箍阵眼
		var box_r := Rect2(box_origin, Vector2(box_w, box_h))
		draw_rect(box_r, Color(0.07, 0.15, 0.18, 0.94), true)
		draw_rect(box_r, Color("#d97706"), false, 2.2)
		draw_rect(Rect2(box_origin + Vector2(-2.0, 18.0), Vector2(box_w + 4.0, 6.0)), Color("#b45309"), true)
		draw_rect(Rect2(box_origin + Vector2(-2.0, 64.0), Vector2(box_w + 4.0, 6.0)), Color("#b45309"), true)
		var core_c := box_origin + Vector2(box_w * 0.5, 44.0)
		draw_colored_polygon(PackedVector2Array([
			core_c + Vector2(0, -8), core_c + Vector2(7, 0), core_c + Vector2(0, 8), core_c + Vector2(-7, 0)
		]), Color("#2dd4bf") if _sheathed > 0 else Color("#475569"))
		# 飘动青金剑穗
		var sway: float = sin(_time * 2.8) * 3.5
		draw_polyline(PackedVector2Array([
			box_origin + Vector2(box_w, 20.0),
			box_origin + Vector2(box_w + 7.0 + sway * 0.5, 34.0),
			box_origin + Vector2(box_w + 5.0 + sway, 52.0)
		]), Color("#2dd4bf"), 2.0, false)

		# 剑匣下方铭牌：「匣 X/M · 护+2X」
		if font != null:
			var tag_r := Rect2(box_origin.x - 12.0, box_origin.y + box_h + 4.0, box_w + 24.0, 18.0)
			draw_rect(tag_r, Color(0.04, 0.09, 0.12, 0.90), true)
			draw_rect(tag_r, Color("#2dd4bf") if _sheathed > 0 else Color("#475569"), false, 1.2)
			var box_txt: String = "匣%d/%d 护+%d" % [_sheathed, _max_swords, _sheathed * 2]
			draw_string(font, Vector2(tag_r.position.x, tag_r.position.y + 13.0), box_txt, HORIZONTAL_ALIGNMENT_CENTER, tag_r.size.x, 10, Color("#99f6e4") if _sheathed > 0 else Color("#94a3b8"))

		# 2. 英雄右前上方：弧形悬浮的出鞘青金实体飞剑阵
		if _unsheathed > 0:
			var arc_center := Vector2(188.0, 96.0)
			for j in range(_unsheathed):
				var frac: float = 0.5 if _unsheathed == 1 else (float(j) / float(_unsheathed - 1))
				var ang_pos: float = lerpf(-PI * 0.62, -PI * 0.12, frac)
				var bob: float = sin(_time * 3.6 + float(j) * 1.15) * 4.5
				var spos: Vector2 = arc_center + Vector2(cos(ang_pos) * 64.0, sin(ang_pos) * 58.0 + bob)
				var dir := Vector2(0.97, 0.10 + (frac - 0.5) * 0.28).normalized()
				var perp := Vector2(-dir.y, dir.x)

				# 飞剑护体灵气柔光与青金剑身（剑尖朝右直指怪物）
				var tip: Vector2 = spos + dir * 24.0
				var hilt_base: Vector2 = spos - dir * 14.0
				draw_line(hilt_base - dir * 6.0, tip, Color(0.18, 0.83, 0.75, 0.28), 8.0, false)
				draw_colored_polygon(PackedVector2Array([
					tip,
					spos + dir * 8.0 + perp * 4.2,
					hilt_base + perp * 3.0,
					hilt_base - perp * 3.0,
					spos + dir * 8.0 - perp * 4.2
				]), Color("#5eead4"))
				draw_line(hilt_base, tip - dir * 2.0, Color("#ffffff"), 1.6, false)
				# 青铜剑格与剑柄
				draw_line(hilt_base + perp * 7.0, hilt_base - perp * 7.0, Color("#fbbf24"), 2.6, false)
				draw_line(hilt_base, hilt_base - dir * 8.0, Color("#78350f"), 2.8, false)
				draw_circle(hilt_base - dir * 9.0, 2.2, Color("#fde047"))

			if font != null:
				var u_r := Rect2(168.0, 8.0, 102.0, 18.0)
				draw_rect(u_r, Color(0.04, 0.14, 0.16, 0.88), true)
				draw_rect(u_r, Color("#2dd4bf"), false, 1.3)
				var u_txt: String = "出鞘×%d 追击%d" % [_unsheathed, _unsheathed * _chase_dmg]
				draw_string(font, Vector2(u_r.position.x, u_r.position.y + 13.0), u_txt, HORIZONTAL_ALIGNMENT_CENTER, u_r.size.x, 10, Color("#fef08a"))
