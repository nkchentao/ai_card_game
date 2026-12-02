class_name TurnBannerOverlay
extends Control

## 《杀戮尖塔 2》风格非阻塞回合切换卷轴横幅演出：
## 玩家回合暖金长卷轴、敌方回合深红警示横幅，丝滑滑入停留后淡出，绝不阻塞交互。

var _active: bool = false
var _elapsed: float = 0.0
var _duration: float = 1.05
var _main_text: String = ""
var _sub_text: String = ""
var _accent_color: Color = Color("#fbbf24")
var _bg_color: Color = Color(0.06, 0.10, 0.16, 0.84)

var _main_lbl: Label = null
var _sub_lbl: Label = null


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 225
	visible = false

	_main_lbl = Label.new()
	_main_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_main_lbl.add_theme_font_size_override("font_size", 34)
	_main_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	_main_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.08, 1.0))
	_main_lbl.add_theme_constant_override("outline_size", 6)
	_main_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_main_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sub_lbl.add_theme_font_size_override("font_size", 15)
	_sub_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
	_sub_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.06, 0.95))
	_sub_lbl.add_theme_constant_override("outline_size", 4)
	_sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sub_lbl)


func show_banner(main_title: String, sub_title: String, is_enemy: bool = false) -> void:
	_main_text = main_title
	_sub_text = sub_title
	_accent_color = Color("#f87171") if is_enemy else Color("#fbbf24")
	_bg_color = Color(0.22, 0.05, 0.08, 0.86) if is_enemy else Color(0.06, 0.11, 0.18, 0.84)
	_main_lbl.text = main_title
	_main_lbl.add_theme_color_override("font_color", Color("#fee2e2") if is_enemy else Color("#fef3c7"))
	_sub_lbl.text = sub_title
	_sub_lbl.add_theme_color_override("font_color", Color("#fca5a5") if is_enemy else Color("#fde68a"))
	_elapsed = 0.0
	_duration = 0.86 if is_enemy else 1.05
	_active = true
	visible = true
	_sync_label_layout(0.0)
	queue_redraw()


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	if _elapsed >= _duration:
		_active = false
		visible = false
		return
	_sync_label_layout(_elapsed / _duration)
	queue_redraw()


func _sync_label_layout(t: float) -> void:
	var w: float = size.x
	var h: float = size.y
	if w <= 1.0 or h <= 1.0:
		return
	var cy: float = h * 0.36
	var slide_x: float = 0.0
	var alpha: float = 1.0
	if t < 0.22:
		var u: float = 1.0 - pow(1.0 - (t / 0.22), 3.0)
		slide_x = lerpf(-90.0, 0.0, u)
		alpha = u
	elif t > 0.72:
		var u: float = (t - 0.72) / 0.28
		slide_x = lerpf(0.0, 75.0, u * u)
		alpha = 1.0 - u
	_main_lbl.position = Vector2(slide_x, cy - 34.0)
	_main_lbl.size = Vector2(w, 42.0)
	_main_lbl.modulate.a = alpha
	_sub_lbl.position = Vector2(slide_x, cy + 8.0)
	_sub_lbl.size = Vector2(w, 24.0)
	_sub_lbl.modulate.a = alpha


func _draw() -> void:
	if not _active:
		return
	var w: float = size.x
	var h: float = size.y
	if w <= 1.0 or h <= 1.0:
		return
	var t: float = clampf(_elapsed / maxf(0.01, _duration), 0.0, 1.0)
	var alpha: float = 1.0
	var half_w_ratio: float = 0.34
	if t < 0.22:
		var u: float = 1.0 - pow(1.0 - (t / 0.22), 3.0)
		alpha = u
		half_w_ratio = lerpf(0.14, 0.36, u)
	elif t > 0.72:
		var u: float = (t - 0.72) / 0.28
		alpha = 1.0 - u
		half_w_ratio = lerpf(0.36, 0.42, u)

	var cy: float = h * 0.36
	var half_h: float = 44.0
	var cx: float = w * 0.5
	var hw: float = w * half_w_ratio
	var cut: float = 34.0

	var banner := PackedVector2Array([
		Vector2(cx - hw + cut, cy - half_h),
		Vector2(cx + hw - cut, cy - half_h),
		Vector2(cx + hw, cy),
		Vector2(cx + hw - cut, cy + half_h),
		Vector2(cx - hw + cut, cy + half_h),
		Vector2(cx - hw, cy)
	])
	var bg := Color(_bg_color.r, _bg_color.g, _bg_color.b, _bg_color.a * alpha)
	var rim := Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.92 * alpha)
	draw_colored_polygon(banner, bg)
	draw_line(Vector2(cx - hw + cut, cy - half_h), Vector2(cx + hw - cut, cy - half_h), rim, 2.8, true)
	draw_line(Vector2(cx - hw + cut, cy + half_h), Vector2(cx + hw - cut, cy + half_h), rim, 2.8, true)
	# 左右两侧精致金菱点缀
	for side in [-1.0, 1.0]:
		var dc := Vector2(cx + side * (hw - cut * 0.75), cy)
		var dia := PackedVector2Array([dc + Vector2(0, -8), dc + Vector2(8, 0), dc + Vector2(0, 8), dc + Vector2(-8, 0)])
		draw_colored_polygon(dia, rim)
