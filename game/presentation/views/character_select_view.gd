class_name CharacterSelectView
extends Control

## Phase 5.5 极简原版风标准模式选角：
## - 6 张高清英雄立绘无缝从左到右 100% 铺满全屏，图片上绝无任何覆盖文字与名牌遮罩；
## - 彻底移除底部大框与描述文案；
## - 严格参考《杀戮尖塔》：左下角小巧【← 返回】、正中底边小巧【◀ 难度 X ▶】、右下角小巧【战斗 →】直接悬浮于全屏画幅之上。
signal back_to_home_requested()
signal character_confirmed(role_id: String, deck_ids: Array, hero_title: String, difficulty_level: int)

var _card_db: CardDatabase = null
var _synergy_svc: CardSynergyService = null
var _roles: Array[Dictionary] = []
var _selected_role_idx: int = 0
var _selected_difficulty: int = 3

var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0
var _role_card_panels: Array[PanelContainer] = []
var _role_textures: Array[TextureRect] = []
var _diff_value_lbl: Label = null
var _diff_prev_btn: Button = null
var _diff_next_btn: Button = null
var _back_btn: Button = null
var _start_btn: Button = null


func setup(card_db: CardDatabase, synergy_svc: CardSynergyService) -> void:
	_card_db = card_db
	_synergy_svc = synergy_svc
	_roles = _synergy_svc.get_roles() if _synergy_svc != null else []
	_build_ui()
	if not _roles.is_empty():
		_select_role(0)


func get_selected_role_id() -> String:
	if _selected_role_idx >= 0 and _selected_role_idx < _roles.size():
		return str(_roles[_selected_role_idx].get("id", ""))
	return ""


func _process(delta: float) -> void:
	if not visible:
		FullscreenHelper.sync_web_button_hotspot("char_select", _fullscreen_btn, false)
		return
	FullscreenHelper.sync_web_button_hotspot("char_select", _fullscreen_btn, true)
	_fs_poll_accum += delta
	if _fs_poll_accum >= 0.20:
		_fs_poll_accum = 0.0
		_refresh_fullscreen_btn_text()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 1. 6 张高清英雄立绘从左到右无缝 100% 铺满整个屏幕（零外边距、零文字遮挡）
	var heroes_row := HBoxContainer.new()
	heroes_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heroes_row.add_theme_constant_override("separation", 0)
	add_child(heroes_row)

	_role_card_panels.clear()
	_role_textures.clear()
	for i in range(_roles.size()):
		var role: Dictionary = _roles[i]
		var tile: PanelContainer = _build_role_tile(role, i)
		heroes_row.add_child(tile)
		_role_card_panels.append(tile)

	# 2. 左下角悬浮极简【← 返回】按钮（无底部大框，直接浮于画幅之上）
	_back_btn = _make_styled_button("← 返回", Vector2(104, 38), Color(0.06, 0.09, 0.14, 0.78), Color("#94a3b8"))
	_back_btn.anchor_left = 0.0
	_back_btn.anchor_right = 0.0
	_back_btn.anchor_top = 1.0
	_back_btn.anchor_bottom = 1.0
	_back_btn.offset_left = 20.0
	_back_btn.offset_right = 124.0
	_back_btn.offset_top = -56.0
	_back_btn.offset_bottom = -18.0
	_back_btn.z_index = 20
	_back_btn.add_theme_font_size_override("font_size", 15)
	_back_btn.pressed.connect(func() -> void: back_to_home_requested.emit())
	add_child(_back_btn)

	# 3. 底部正中央悬浮极简紧凑难度切换（参考《杀戮尖塔》进阶箭头，无多余框与文字）
	var diff_bar := HBoxContainer.new()
	diff_bar.anchor_left = 0.5
	diff_bar.anchor_right = 0.5
	diff_bar.anchor_top = 1.0
	diff_bar.anchor_bottom = 1.0
	diff_bar.offset_left = -82.0
	diff_bar.offset_right = 82.0
	diff_bar.offset_top = -54.0
	diff_bar.offset_bottom = -18.0
	diff_bar.z_index = 20
	diff_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	diff_bar.add_theme_constant_override("separation", 8)
	add_child(diff_bar)

	_diff_prev_btn = _make_styled_button("◀", Vector2(34, 34), Color(0.06, 0.09, 0.14, 0.78), Color("#d97706"))
	_diff_prev_btn.add_theme_font_size_override("font_size", 14)
	_diff_prev_btn.pressed.connect(func() -> void:
		_selected_difficulty = maxi(1, _selected_difficulty - 1)
		_refresh_difficulty_ui()
	)
	diff_bar.add_child(_diff_prev_btn)

	_diff_value_lbl = Label.new()
	_diff_value_lbl.custom_minimum_size = Vector2(76, 34)
	_diff_value_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_diff_value_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_diff_value_lbl.add_theme_font_size_override("font_size", 17)
	_diff_value_lbl.add_theme_color_override("font_color", Color("#fef08a"))
	_diff_value_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	_diff_value_lbl.add_theme_constant_override("outline_size", 5)
	diff_bar.add_child(_diff_value_lbl)

	_diff_next_btn = _make_styled_button("▶", Vector2(34, 34), Color(0.06, 0.09, 0.14, 0.78), Color("#d97706"))
	_diff_next_btn.add_theme_font_size_override("font_size", 14)
	_diff_next_btn.pressed.connect(func() -> void:
		_selected_difficulty = mini(5, _selected_difficulty + 1)
		_refresh_difficulty_ui()
	)
	diff_bar.add_child(_diff_next_btn)
	_refresh_difficulty_ui()

	# 4. 右下角悬浮极简【战斗 →】按钮（直接浮于画幅之上）
	_start_btn = _make_styled_button("战斗 →", Vector2(118, 40), Color(0.70, 0.11, 0.11, 0.92), Color("#fde047"))
	_start_btn.anchor_left = 1.0
	_start_btn.anchor_right = 1.0
	_start_btn.anchor_top = 1.0
	_start_btn.anchor_bottom = 1.0
	_start_btn.offset_left = -138.0
	_start_btn.offset_right = -20.0
	_start_btn.offset_top = -58.0
	_start_btn.offset_bottom = -18.0
	_start_btn.z_index = 20
	_start_btn.add_theme_font_size_override("font_size", 16)
	_start_btn.pressed.connect(_on_confirm_pressed)
	add_child(_start_btn)

	# 5. 右上角悬浮极小【全屏】按钮
	_fullscreen_btn = _make_styled_button("全屏", Vector2(68, 30), Color(0.06, 0.09, 0.14, 0.72), Color("#94a3b8"))
	_fullscreen_btn.anchor_left = 1.0
	_fullscreen_btn.anchor_right = 1.0
	_fullscreen_btn.anchor_top = 0.0
	_fullscreen_btn.anchor_bottom = 0.0
	_fullscreen_btn.offset_left = -84.0
	_fullscreen_btn.offset_right = -16.0
	_fullscreen_btn.offset_top = 14.0
	_fullscreen_btn.offset_bottom = 44.0
	_fullscreen_btn.z_index = 20
	_fullscreen_btn.add_theme_font_size_override("font_size", 12)
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)
	_refresh_fullscreen_btn_text()


func _build_role_tile(role: Dictionary, idx: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var box := Control.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.add_child(box)

	var tex := TextureRect.new()
	tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p_path: String = str(role.get("portrait_path", ""))
	if not p_path.is_empty() and ResourceLoader.exists(p_path):
		tex.texture = load(p_path)
	box.add_child(tex)
	_role_textures.append(tex)

	# 整张立绘透明点击热区（图片上彻底零文字！）
	var hit_btn := Button.new()
	hit_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hit_btn.flat = true
	hit_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty_st := StyleBoxEmpty.new()
	hit_btn.add_theme_stylebox_override("normal", empty_st)
	hit_btn.add_theme_stylebox_override("hover", empty_st)
	hit_btn.add_theme_stylebox_override("pressed", empty_st)
	hit_btn.add_theme_stylebox_override("focus", empty_st)
	var cap_idx: int = idx
	hit_btn.pressed.connect(func() -> void: _select_role(cap_idx))
	box.add_child(hit_btn)

	return panel


func _select_role(idx: int) -> void:
	if idx < 0 or idx >= _roles.size():
		return
	_selected_role_idx = idx
	for i in range(_role_card_panels.size()):
		var p: PanelContainer = _role_card_panels[i]
		var r_col := Color(str(_roles[i].get("theme_color", "#fde047")))
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#020617")
		if i == idx:
			st.border_color = r_col.lightened(0.18)
			st.set_border_width_all(4)
			p.z_index = 5
		else:
			st.border_color = Color(0.05, 0.08, 0.14, 0.9)
			st.set_border_width_all(1)
			p.z_index = 1
		p.add_theme_stylebox_override("panel", st)
		if i < _role_textures.size():
			_role_textures[i].modulate = Color.WHITE if i == idx else Color(0.68, 0.70, 0.76, 1.0)


func _refresh_difficulty_ui() -> void:
	if _diff_value_lbl != null:
		_diff_value_lbl.text = "难度 %d" % _selected_difficulty
	if _diff_prev_btn != null:
		_diff_prev_btn.disabled = (_selected_difficulty <= 1)
	if _diff_next_btn != null:
		_diff_next_btn.disabled = (_selected_difficulty >= 5)


func _on_confirm_pressed() -> void:
	if _selected_role_idx < 0 or _selected_role_idx >= _roles.size():
		return
	var role: Dictionary = _roles[_selected_role_idx]
	var role_id: String = str(role.get("id", ""))
	var starter: Array[String] = _synergy_svc.get_role_starter_deck(role_id) if _synergy_svc != null else []
	character_confirmed.emit(role_id, starter, str(role.get("name", "无名旅者")), _selected_difficulty)


func _on_fullscreen_pressed() -> void:
	FullscreenHelper.toggle_fullscreen()
	_refresh_fullscreen_btn_text()


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = FullscreenHelper.get_button_text()
	FullscreenHelper.sync_web_button_hotspot("char_select", _fullscreen_btn, visible)


func _make_styled_button(text_val: String, min_sz: Vector2, bg_col: Color, border_col: Color) -> Button:
	var btn := Button.new()
	btn.text = text_val
	btn.custom_minimum_size = min_sz
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg_col
	normal.border_color = border_col
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(8)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg_col.lightened(0.16)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg_col.darkened(0.12)
	var dis := normal.duplicate() as StyleBoxFlat
	dis.bg_color = Color(0.08, 0.10, 0.14, 0.45)
	dis.border_color = Color("#334155")
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", dis)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	btn.add_theme_color_override("font_disabled_color", Color("#64748b"))
	return btn
