class_name CharacterSelectView
extends Control

## Phase 7.1 极简原版风标准模式 12 英雄全屏矩阵选角：
## - 12 张高清英雄立绘采用 2 行 × 6 列全屏无缝矩阵铺满整个屏幕，立绘本身零文字遮罩；
## - 底部仅保留极简悬浮控件：左下【← 返回】、中下当前选中角色与代表牌微标 + 【◀ 难度 X ▶】、右下【战斗 →】、右上【全屏】。
signal back_to_home_requested()
signal character_confirmed(role_id: String, deck_ids: Array, hero_title: String, difficulty_level: int)

var _card_db: CardDatabase = null
var _synergy_svc: CardSynergyService = null
var _relic_db: RelicDatabase = null
var _roles: Array[Dictionary] = []
var _selected_role_idx: int = 0
var _selected_difficulty: int = 3

var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0
var hotspot_key: String = "char_select"
var mode_badge_text: String = ""
var _role_card_panels: Array[PanelContainer] = []
var _role_textures: Array[TextureRect] = []
var _selected_role_lbl: Label = null
var _relic_pill: PanelContainer = null
var _relic_badge: RelicBadgeWidget = null
var _relic_info_lbl: Label = null
var _diff_value_lbl: Label = null
var _diff_prev_btn: Button = null
var _diff_next_btn: Button = null
var _back_btn: Button = null
var _start_btn: Button = null


func setup(card_db: CardDatabase, synergy_svc: CardSynergyService, relic_db: RelicDatabase = null) -> void:
	_card_db = card_db
	_synergy_svc = synergy_svc
	if relic_db != null:
		_relic_db = relic_db
	else:
		_relic_db = RelicDatabase.new()
		_relic_db.load_default_data()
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
		FullscreenHelper.sync_web_button_hotspot(hotspot_key, _fullscreen_btn, false)
		return
	FullscreenHelper.sync_web_button_hotspot(hotspot_key, _fullscreen_btn, true)
	_fs_poll_accum += delta
	if _fs_poll_accum >= 0.20:
		_fs_poll_accum = 0.0
		_refresh_fullscreen_btn_text()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 单精品角色时铺设深青玄墨尖塔大厅底衬，完整居中展现全身竖幅立绘不裁切头脚
	if _roles.size() == 1:
		var single_bg := TextureRect.new()
		single_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		single_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		single_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		if ResourceLoader.exists("res://assets/art/bg_spire_arena.jpg"):
			single_bg.texture = load("res://assets/art/bg_spire_arena.jpg")
		add_child(single_bg)
		var single_shade := ColorRect.new()
		single_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		single_shade.color = Color(0.02, 0.06, 0.09, 0.84)
		add_child(single_shade)

	# 1. 高清英雄立绘无缝矩阵 100% 铺满整个屏幕（12 英雄为 2×6，10 英雄为 2×5，立绘上零遮挡文字）
	var heroes_grid := GridContainer.new()
	heroes_grid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	heroes_grid.columns = 5 if _roles.size() == 10 else (6 if _roles.size() > 6 else maxi(1, _roles.size()))
	heroes_grid.add_theme_constant_override("h_separation", 0)
	heroes_grid.add_theme_constant_override("v_separation", 0)
	add_child(heroes_grid)

	_role_card_panels.clear()
	_role_textures.clear()
	for i in range(_roles.size()):
		var role: Dictionary = _roles[i]
		var tile: PanelContainer = _build_role_tile(role, i)
		heroes_grid.add_child(tile)
		_role_card_panels.append(tile)

	# 2. 左下角悬浮极简【← 返回】按钮（无底部大框，直接浮于画幅之上）
	if not mode_badge_text.is_empty():
		var badge_panel := PanelContainer.new()
		badge_panel.position = Vector2(16.0, 14.0)
		badge_panel.z_index = 20
		badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bp_st := StyleBoxFlat.new()
		bp_st.bg_color = Color(0.05, 0.08, 0.14, 0.82)
		bp_st.border_color = Color(0.96, 0.78, 0.26, 0.78)
		bp_st.set_border_width_all(1)
		bp_st.set_corner_radius_all(12)
		bp_st.content_margin_left = 12
		bp_st.content_margin_right = 12
		bp_st.content_margin_top = 4
		bp_st.content_margin_bottom = 4
		badge_panel.add_theme_stylebox_override("panel", bp_st)
		var badge_lbl := Label.new()
		badge_lbl.text = mode_badge_text
		badge_lbl.add_theme_font_size_override("font_size", 13)
		badge_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
		badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_panel.add_child(badge_lbl)
		add_child(badge_panel)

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

	# 3. 底部正中央悬浮极简当前选中角色微标 + 专属初始宝物简介 + 紧凑难度切换
	var center_bottom := VBoxContainer.new()
	center_bottom.anchor_left = 0.5
	center_bottom.anchor_right = 0.5
	center_bottom.anchor_top = 1.0
	center_bottom.anchor_bottom = 1.0
	center_bottom.offset_left = -360.0
	center_bottom.offset_right = 360.0
	center_bottom.offset_top = -126.0
	center_bottom.offset_bottom = -16.0
	center_bottom.z_index = 20
	center_bottom.alignment = BoxContainer.ALIGNMENT_END
	center_bottom.add_theme_constant_override("separation", 5)
	center_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center_bottom)

	_selected_role_lbl = Label.new()
	_selected_role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_selected_role_lbl.add_theme_font_size_override("font_size", 16)
	_selected_role_lbl.add_theme_color_override("font_color", Color("#fffbeb"))
	_selected_role_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.98))
	_selected_role_lbl.add_theme_constant_override("outline_size", 5)
	_selected_role_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_bottom.add_child(_selected_role_lbl)

	var relic_center := CenterContainer.new()
	relic_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_bottom.add_child(relic_center)

	_relic_pill = PanelContainer.new()
	var rp_st := StyleBoxFlat.new()
	rp_st.bg_color = Color(0.05, 0.07, 0.12, 0.84)
	rp_st.border_color = Color(0.92, 0.72, 0.28, 0.72)
	rp_st.set_border_width_all(1)
	rp_st.set_corner_radius_all(14)
	rp_st.content_margin_left = 10
	rp_st.content_margin_right = 12
	rp_st.content_margin_top = 3
	rp_st.content_margin_bottom = 3
	_relic_pill.add_theme_stylebox_override("panel", rp_st)
	_relic_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	relic_center.add_child(_relic_pill)

	var relic_hbox := HBoxContainer.new()
	relic_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	relic_hbox.add_theme_constant_override("separation", 7)
	relic_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_relic_pill.add_child(relic_hbox)

	_relic_badge = RelicBadgeWidget.new()
	_relic_badge.custom_minimum_size = Vector2(26, 26)
	_relic_badge.size = Vector2(26, 26)
	_relic_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	relic_hbox.add_child(_relic_badge)

	_relic_info_lbl = Label.new()
	_relic_info_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_relic_info_lbl.add_theme_font_size_override("font_size", 13)
	_relic_info_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	_relic_info_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.94))
	_relic_info_lbl.add_theme_constant_override("outline_size", 3)
	_relic_info_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	relic_hbox.add_child(_relic_info_lbl)

	var diff_bar := HBoxContainer.new()
	diff_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	diff_bar.add_theme_constant_override("separation", 8)
	center_bottom.add_child(diff_bar)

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
	var p_path: String = str(role.get("portrait_path", ""))
	var is_clean_standee: bool = p_path.begins_with(AssetRegistry.DIR_CHARACTERS)
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if (_roles.size() == 1 or is_clean_standee) else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var loaded_p: Texture2D = AssetRegistry.load_texture_safe(p_path)
	if loaded_p != null:
		tex.texture = loaded_p
	if is_clean_standee and ResourceLoader.exists(UnitStageCard.STANDEE_SHADER_PATH):
		var sh: Shader = load(UnitStageCard.STANDEE_SHADER_PATH)
		if sh != null:
			var sm := ShaderMaterial.new()
			sm.shader = sh
			sm.set_shader_parameter("key_mode", 3)
			sm.set_shader_parameter("key_threshold", 0.12)
			sm.set_shader_parameter("key_softness", 0.10)
			sm.set_shader_parameter("breathe_strength", 0.0)
			sm.set_shader_parameter("brightness_boost", 1.06)
			sm.set_shader_parameter("saturation_boost", 1.12)
			tex.material = sm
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
		var r_col := Color(str(_roles[i].get("theme_color", _roles[i].get("accent_color", "#fde047"))))
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.01, 0.03, 0.06, 0.35) if _roles.size() == 1 else Color("#020617")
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
	_refresh_selected_role_label()


func _refresh_selected_role_label() -> void:
	if _selected_role_lbl == null or _selected_role_idx < 0 or _selected_role_idx >= _roles.size():
		return
	var role: Dictionary = _roles[_selected_role_idx]
	var r_name: String = str(role.get("name", ""))
	var r_col := Color(str(role.get("theme_color", role.get("accent_color", "#fef08a")))).lightened(0.28)
	var sig_names: PackedStringArray = PackedStringArray()
	var raw_sigs: Variant = role.get("signature_cards", [])
	if raw_sigs is Array:
		for sc in raw_sigs:
			var sid: String = str(sc)
			var cdef: CardDefinition = _card_db.get_card(sid) if _card_db != null else null
			sig_names.append(cdef.name if cdef != null else sid)
	if sig_names.is_empty():
		_selected_role_lbl.text = r_name
	else:
		_selected_role_lbl.text = "%s   ·   %s" % [r_name, " + ".join(sig_names)]
	_selected_role_lbl.add_theme_color_override("font_color", r_col)

	if _relic_pill != null and _relic_badge != null and _relic_info_lbl != null:
		var role_id: String = str(role.get("id", ""))
		var relic: Dictionary = _relic_db.get_relic_for_role(role_id) if _relic_db != null else {}
		if relic.is_empty():
			_relic_pill.visible = false
		else:
			_relic_pill.visible = true
			_relic_badge.setup(relic)
			_relic_info_lbl.text = "初始宝物【%s】：%s" % [str(relic.get("name", "")), str(relic.get("description", ""))]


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
	FullscreenHelper.sync_web_button_hotspot(hotspot_key, _fullscreen_btn, visible)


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
