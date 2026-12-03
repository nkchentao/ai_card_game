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
		draw_polyline(gear_closed, gear_rim, 2.2, true)

		# 3. 立体青铜倒角外环 + 内层熔岩能量核
		draw_circle(c, 37.5, Color("#b45309") if active else Color("#475569"))
		draw_circle(c, 33.5, Color("#dc2626") if active else Color("#1e293b"))
		draw_circle(c, 28.5, Color("#ea580c") if active else Color("#334155"))
		draw_circle(c, 22.0 + pulse * 2.0, Color(0.99, 0.72, 0.22, 0.75 if active else 0.18))

		# 4. 顶部新月金属高光与装饰铆钉
		draw_arc(c, 34.0, -PI * 0.85, -PI * 0.15, 20, Color(1.0, 0.94, 0.72, 0.78 if active else 0.30), 3.0, true)
		draw_arc(c, 37.5, 0.0, TAU, 36, Color("#fde68a") if active else Color("#94a3b8"), 2.4, true)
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
	var _main_lbl: Label = null
	var _sub_lbl: Label = null

	func _init() -> void:
		custom_minimum_size = Vector2(166, 58)
		size = Vector2(166, 58)
		pivot_offset = size * 0.5
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void: _hovered = true; queue_redraw())
		mouse_exited.connect(func() -> void: _hovered = false; _pressed_down = false; queue_redraw())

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

	func _gui_input(event: InputEvent) -> void:
		if disabled:
			return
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

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var y_off: float = 2.0 if _pressed_down else (-2.0 if (_hovered and not disabled) else 0.0)
		var cut: float = 16.0

		# 底层金属投影
		var sh := _hex_plate(w, h, cut, Vector2(0, 5))
		draw_colored_polygon(sh, Color(0.02, 0.04, 0.08, 0.56))

		# 外层锻金斜切翼板
		var outer := _hex_plate(w, h, cut, Vector2(0, y_off))
		var bg_col: Color
		var rim_col: Color
		if disabled:
			bg_col = Color("#1e293b")
			rim_col = Color("#475569")
		elif _hovered:
			bg_col = Color("#24527a")
			rim_col = Color("#fde047")
		else:
			bg_col = Color("#1a3c5c")
			rim_col = Color("#d4a24c")
		draw_colored_polygon(outer, bg_col)

		# 内层上半微亮金属高光区
		var inner_top := PackedVector2Array([
			Vector2(cut + 3, 5 + y_off), Vector2(w - cut - 3, 5 + y_off),
			Vector2(w - 7, h * 0.48 + y_off), Vector2(7, h * 0.48 + y_off)
		])
		draw_colored_polygon(inner_top, Color(0.55, 0.78, 1.0, 0.14 if not disabled else 0.05))

		# 双层锻造金属镶边
		var outer_edge := PackedVector2Array(outer)
		outer_edge.append(outer[0])
		draw_polyline(outer_edge, rim_col, 3.2, true)
		var inner := _hex_plate(w - 10, h - 10, cut - 3, Vector2(5, 5 + y_off))
		var inner_edge := PackedVector2Array(inner)
		inner_edge.append(inner[0])
		draw_polyline(inner_edge, Color(rim_col.r, rim_col.g, rim_col.b, 0.48), 1.4, true)

		# 左右金属铆钉点缀
		draw_circle(Vector2(13, h * 0.5 + y_off), 3.4, rim_col)
		draw_circle(Vector2(w - 13, h * 0.5 + y_off), 3.4, rim_col)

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
	var _lbl: Label = null

	func _init(p_kind: String, p_text: String) -> void:
		icon_kind = p_kind
		label_text = p_text
		custom_minimum_size = Vector2(74, 34)
		size = Vector2(74, 34)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void: _hovered = true; queue_redraw())
		mouse_exited.connect(func() -> void: _hovered = false; _pressed_down = false; queue_redraw())

		_lbl = Label.new()
		_lbl.position = Vector2(26, 0)
		_lbl.size = Vector2(46, 34)
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lbl.text = p_text
		_lbl.add_theme_font_size_override("font_size", 13)
		_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)

	func set_label(txt: String) -> void:
		label_text = txt
		_lbl.text = txt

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
		var bg: Color = Color(0.22, 0.30, 0.42, 0.92) if _hovered else Color(0.12, 0.16, 0.24, 0.85)
		var rim: Color = Color("#fde047") if _hovered else Color("#4b627f")
		draw_rect(r, bg)
		draw_rect(r, rim, false, 1.8)

		var ic := Vector2(14, size.y * 0.5)
		var col: Color = Color("#fde047") if _hovered else Color("#cbd5e1")
		match icon_kind:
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
