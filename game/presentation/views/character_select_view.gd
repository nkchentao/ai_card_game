class_name CharacterSelectView
extends Control

## Phase 5.0 标准模式角色选择殿堂：
## - 展示 6 位基于离线牌对胜率相关性宏观聚类涌现的酷帅原创角色；
## - 左侧 3×2 全屏陈列 6 张高清角色立绘卡片，选中发光高亮；
## - 右侧展示选中角色的称号、流派定位、初始 10 张牌详情（4 打击 + 4 防御 + 2 张代表性白卡实体卡预览）与 1~5 级难度选择。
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
var _diff_buttons: Array[Button] = []

var _detail_portrait: TextureRect = null
var _detail_name_lbl: Label = null
var _detail_style_lbl: Label = null
var _detail_desc_lbl: Label = null
var _starter_summary_lbl: Label = null
var _sig_cards_row: HBoxContainer = null
var _diff_info_lbl: Label = null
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

	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg_spire_arena.jpg"):
		bg.texture = load("res://assets/art/bg_spire_arena.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.06, 0.11, 0.80)
	add_child(shade)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 16)
	root_margin.add_theme_constant_override("margin_right", 16)
	root_margin.add_theme_constant_override("margin_top", 12)
	root_margin.add_theme_constant_override("margin_bottom", 14)
	add_child(root_margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	root_margin.add_child(root_vbox)

	# 顶部栏：返回首页 + 标题 + 全屏
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	root_vbox.add_child(top_bar)

	var back_btn := _make_styled_button("← 返回首页", Vector2(116, 36), Color("#1e293b"), Color("#64748b"))
	back_btn.add_theme_font_size_override("font_size", 14)
	back_btn.pressed.connect(func() -> void: back_to_home_requested.emit())
	top_bar.add_child(back_btn)

	var title_lbl := Label.new()
	title_lbl.text = "标准模式 · 选择你的角色"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 24)
	title_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	top_bar.add_child(title_lbl)

	_fullscreen_btn = _make_styled_button("全屏", Vector2(90, 36), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.add_theme_font_size_override("font_size", 14)
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	top_bar.add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)
	_refresh_fullscreen_btn_text()

	# 主体左右双栏：左 3×2 酷帅角色立绘殿堂 + 右选中角色初始套牌与出发确认
	var body_hbox := HBoxContainer.new()
	body_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hbox.add_theme_constant_override("separation", 16)
	root_vbox.add_child(body_hbox)

	# === 左侧：6 位角色 3×2 网格 ===
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.size_flags_stretch_ratio = 1.28
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	body_hbox.add_child(grid)

	_role_card_panels.clear()
	for i in range(_roles.size()):
		var role: Dictionary = _roles[i]
		var card := _build_role_tile(role, i)
		grid.add_child(card)
		_role_card_panels.append(card)

	# === 右侧：角色详情 & 初始套牌实体卡预览 ===
	var detail_panel := PanelContainer.new()
	detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_panel.size_flags_stretch_ratio = 1.0
	var dst := StyleBoxFlat.new()
	dst.bg_color = Color(0.08, 0.11, 0.18, 0.95)
	dst.border_color = Color("#c6973f")
	dst.set_border_width_all(2)
	dst.set_corner_radius_all(12)
	dst.content_margin_left = 18
	dst.content_margin_right = 18
	dst.content_margin_top = 14
	dst.content_margin_bottom = 14
	detail_panel.add_theme_stylebox_override("panel", dst)
	body_hbox.add_child(detail_panel)

	var detail_vbox := VBoxContainer.new()
	detail_vbox.add_theme_constant_override("separation", 10)
	detail_panel.add_child(detail_vbox)

	# 顶部角色头像 + 名称称号简介
	var hero_head := HBoxContainer.new()
	hero_head.add_theme_constant_override("separation", 14)
	detail_vbox.add_child(hero_head)

	var p_frame := PanelContainer.new()
	p_frame.custom_minimum_size = Vector2(96, 128)
	var pf_st := StyleBoxFlat.new()
	pf_st.bg_color = Color("#0f172a")
	pf_st.border_color = Color("#eab308")
	pf_st.set_border_width_all(2)
	pf_st.set_corner_radius_all(8)
	p_frame.add_theme_stylebox_override("panel", pf_st)
	hero_head.add_child(p_frame)

	_detail_portrait = TextureRect.new()
	_detail_portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_detail_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	p_frame.add_child(_detail_portrait)

	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.add_theme_constant_override("separation", 5)
	hero_head.add_child(info_col)

	_detail_name_lbl = Label.new()
	_detail_name_lbl.add_theme_font_size_override("font_size", 24)
	_detail_name_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	info_col.add_child(_detail_name_lbl)

	_detail_style_lbl = Label.new()
	_detail_style_lbl.add_theme_font_size_override("font_size", 14)
	_detail_style_lbl.add_theme_color_override("font_color", Color("#fde047"))
	info_col.add_child(_detail_style_lbl)

	_detail_desc_lbl = Label.new()
	_detail_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc_lbl.add_theme_font_size_override("font_size", 13)
	_detail_desc_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	info_col.add_child(_detail_desc_lbl)

	# 初始套牌构成说明
	_starter_summary_lbl = Label.new()
	_starter_summary_lbl.add_theme_font_size_override("font_size", 14)
	_starter_summary_lbl.add_theme_color_override("font_color", Color("#93c5fd"))
	detail_vbox.add_child(_starter_summary_lbl)

	# 2 张代表性专属白卡实体卡预览
	var sig_center := CenterContainer.new()
	sig_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_vbox.add_child(sig_center)

	_sig_cards_row = HBoxContainer.new()
	_sig_cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_sig_cards_row.add_theme_constant_override("separation", 20)
	sig_center.add_child(_sig_cards_row)

	# 1~5 级难度选择
	_diff_info_lbl = Label.new()
	_diff_info_lbl.add_theme_font_size_override("font_size", 13)
	_diff_info_lbl.add_theme_color_override("font_color", Color("#fde68a"))
	detail_vbox.add_child(_diff_info_lbl)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 6)
	detail_vbox.add_child(diff_row)

	_diff_buttons.clear()
	for lvl in range(1, 6):
		var dbtn := _make_styled_button("%d级" % lvl, Vector2(0, 34), Color("#261926"), Color("#9f5570"))
		dbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dbtn.add_theme_font_size_override("font_size", 13)
		var cap_lvl: int = lvl
		dbtn.pressed.connect(func() -> void:
			_selected_difficulty = cap_lvl
			_refresh_difficulty_buttons()
		)
		diff_row.add_child(dbtn)
		_diff_buttons.append(dbtn)
	_refresh_difficulty_buttons()

	# 出发爬塔主按钮
	_start_btn = _make_styled_button("出发爬塔 →", Vector2(0, 48), Color("#b91c1c"), Color("#fde047"))
	_start_btn.add_theme_font_size_override("font_size", 18)
	_start_btn.pressed.connect(_on_confirm_pressed)
	detail_vbox.add_child(_start_btn)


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

	# 底部半透明名牌条
	var banner := PanelContainer.new()
	banner.anchor_left = 0.0
	banner.anchor_right = 1.0
	banner.anchor_top = 1.0
	banner.anchor_bottom = 1.0
	banner.offset_top = -54.0
	banner.offset_bottom = 0.0
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color(0.04, 0.06, 0.11, 0.86)
	bst.content_margin_left = 8
	bst.content_margin_right = 8
	bst.content_margin_top = 4
	bst.content_margin_bottom = 4
	banner.add_theme_stylebox_override("panel", bst)
	box.add_child(banner)

	var b_vbox := VBoxContainer.new()
	b_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	b_vbox.add_theme_constant_override("separation", 1)
	b_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(b_vbox)

	var n_lbl := Label.new()
	n_lbl.text = str(role.get("name", "角色"))
	n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n_lbl.clip_text = true
	n_lbl.add_theme_font_size_override("font_size", 15)
	n_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	b_vbox.add_child(n_lbl)

	var s_lbl := Label.new()
	s_lbl.text = str(role.get("playstyle", ""))
	s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s_lbl.clip_text = true
	s_lbl.add_theme_font_size_override("font_size", 11)
	s_lbl.add_theme_color_override("font_color", Color(str(role.get("theme_color", "#fde047"))))
	b_vbox.add_child(s_lbl)

	# 透明整卡点击热区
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
	var role: Dictionary = _roles[idx]
	var theme_col := Color(str(role.get("theme_color", "#eab308")))

	# 刷新左侧 6 张卡片选中高亮边框
	for i in range(_role_card_panels.size()):
		var p: PanelContainer = _role_card_panels[i]
		var r_col := Color(str(_roles[i].get("theme_color", "#64748b")))
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#0f172a")
		st.set_corner_radius_all(10)
		if i == idx:
			st.border_color = r_col
			st.set_border_width_all(4)
			st.shadow_color = Color(r_col.r, r_col.g, r_col.b, 0.55)
			st.shadow_size = 10
		else:
			st.border_color = Color("#334155")
			st.set_border_width_all(2)
		p.add_theme_stylebox_override("panel", st)

	# 刷新右侧角色详情
	var p_path: String = str(role.get("portrait_path", ""))
	if not p_path.is_empty() and ResourceLoader.exists(p_path):
		_detail_portrait.texture = load(p_path)
	_detail_name_lbl.text = str(role.get("name", "角色"))
	_detail_style_lbl.text = "【%s】 %s" % [str(role.get("title", "")), str(role.get("playstyle", ""))]
	_detail_style_lbl.add_theme_color_override("font_color", theme_col.lightened(0.18))
	_detail_desc_lbl.text = str(role.get("description", ""))

	var sig_ids: Array = role.get("signature_cards", [])
	var sig_names: Array[String] = []
	for child in _sig_cards_row.get_children():
		child.queue_free()

	var card_scale: float = 0.88
	var slot_sz := Vector2(ceil(CardView.DEFAULT_SIZE.x * card_scale) + 12.0, ceil(CardView.DEFAULT_SIZE.y * card_scale) + 14.0)
	for raw_sid in sig_ids:
		var sid: String = str(raw_sid)
		var cdef: CardDefinition = _card_db.get_card(sid) if _card_db != null else null
		if cdef == null:
			continue
		sig_names.append("「%s」" % cdef.name)
		var holder := Control.new()
		holder.custom_minimum_size = slot_sz
		var cv := CardView.new()
		cv.setup_static(cdef, false, _card_db)
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(6, 8)
		holder.add_child(cv)
		_sig_cards_row.add_child(holder)

	_starter_summary_lbl.text = "初始 10 张牌：4 × 打击  +  4 × 防御  +  代表性白卡 %s" % " / ".join(sig_names)
	_start_btn.text = "以【%s】出发爬塔 →" % str(role.get("name", "角色"))


func _refresh_difficulty_buttons() -> void:
	var diff_names: Array[String] = ["1级·轻松", "2级·进阶", "3级·标准", "4级·硬核", "5级·噩梦"]
	var hp_pcts: Array[int] = [75, 88, 100, 118, 138]
	var dmg_pcts: Array[int] = [80, 90, 100, 115, 130]
	var di: int = clampi(_selected_difficulty - 1, 0, 4)
	if _diff_info_lbl != null:
		_diff_info_lbl.text = "爬塔难度：%s（怪物血%d%% / 攻%d%%）" % [diff_names[di], hp_pcts[di], dmg_pcts[di]]
	for i in range(_diff_buttons.size()):
		var btn: Button = _diff_buttons[i]
		var active: bool = ((i + 1) == _selected_difficulty)
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#991b1b") if active else Color("#1e293b")
		st.border_color = Color("#fde047") if active else Color("#475569")
		st.set_border_width_all(2)
		st.set_corner_radius_all(6)
		btn.add_theme_stylebox_override("normal", st)
		btn.add_theme_stylebox_override("hover", st)
		btn.add_theme_stylebox_override("pressed", st)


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
	hover.bg_color = bg_col.lightened(0.14)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg_col.darkened(0.12)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	return btn
