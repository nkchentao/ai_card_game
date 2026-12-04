class_name CharacterSelectView
extends Control

## Phase 5.3 标准模式全屏 6 英雄横排选角殿堂：
## - 上方主体：6 位基于 18,000 场真战模块度聚类涌现的酷帅角色高清立绘从左到右铺满全屏；
## - 底部三段式操作区：最左【← 返回主菜单】｜ 中间（上：英雄简洁描述，不介绍卡牌；下：1~5 级难度选择条）｜ 最右【开始战斗 →】；
## - 右上角悬浮精巧【全屏】按钮不遮挡立绘。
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
var _diff_buttons: Array[Button] = []

var _hero_headline_lbl: Label = null
var _hero_desc_lbl: Label = null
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
	shade.color = Color(0.03, 0.05, 0.10, 0.82)
	add_child(shade)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 12)
	root_margin.add_theme_constant_override("margin_right", 12)
	root_margin.add_theme_constant_override("margin_top", 10)
	root_margin.add_theme_constant_override("margin_bottom", 12)
	add_child(root_margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	root_margin.add_child(root_vbox)

	# === 上方主体：6 个英雄立绘从左到右一字排开铺满全屏 ===
	var heroes_row := HBoxContainer.new()
	heroes_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heroes_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	heroes_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(heroes_row)

	_role_card_panels.clear()
	_role_textures.clear()
	for i in range(_roles.size()):
		var role: Dictionary = _roles[i]
		var tile: PanelContainer = _build_role_tile(role, i)
		heroes_row.add_child(tile)
		_role_card_panels.append(tile)

	# === 底部三段式操作条：最左返回主菜单 | 中间(英雄描述 + 难度选择条) | 最右开始战斗 ===
	var bottom_panel := PanelContainer.new()
	bottom_panel.custom_minimum_size = Vector2(0, 134)
	bottom_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color(0.07, 0.10, 0.17, 0.95)
	bst.border_color = Color("#c6973f")
	bst.set_border_width_all(2)
	bst.set_corner_radius_all(12)
	bst.content_margin_left = 16
	bst.content_margin_right = 16
	bst.content_margin_top = 10
	bst.content_margin_bottom = 10
	bottom_panel.add_theme_stylebox_override("panel", bst)
	root_vbox.add_child(bottom_panel)

	var bottom_hbox := HBoxContainer.new()
	bottom_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_hbox.add_theme_constant_override("separation", 18)
	bottom_panel.add_child(bottom_hbox)

	# 最左边：【← 返回主菜单】
	var back_wrap := CenterContainer.new()
	back_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_hbox.add_child(back_wrap)

	var back_btn := _make_styled_button("← 返回主菜单", Vector2(168, 56), Color("#1e293b"), Color("#64748b"))
	back_btn.add_theme_font_size_override("font_size", 16)
	back_btn.pressed.connect(func() -> void: back_to_home_requested.emit())
	back_wrap.add_child(back_btn)

	# 正中间：上方英雄描述（不介绍卡牌）+ 下方难度选择条
	var mid_vbox := VBoxContainer.new()
	mid_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_vbox.add_theme_constant_override("separation", 6)
	bottom_hbox.add_child(mid_vbox)

	var head_row := HBoxContainer.new()
	head_row.alignment = BoxContainer.ALIGNMENT_CENTER
	head_row.add_theme_constant_override("separation", 12)
	mid_vbox.add_child(head_row)

	_hero_headline_lbl = Label.new()
	_hero_headline_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_headline_lbl.add_theme_font_size_override("font_size", 19)
	_hero_headline_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	head_row.add_child(_hero_headline_lbl)

	_diff_info_lbl = Label.new()
	_diff_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_diff_info_lbl.add_theme_font_size_override("font_size", 13)
	_diff_info_lbl.add_theme_color_override("font_color", Color("#fde68a"))
	head_row.add_child(_diff_info_lbl)

	_hero_desc_lbl = Label.new()
	_hero_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hero_desc_lbl.add_theme_font_size_override("font_size", 13)
	_hero_desc_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	mid_vbox.add_child(_hero_desc_lbl)

	var diff_row := HBoxContainer.new()
	diff_row.alignment = BoxContainer.ALIGNMENT_CENTER
	diff_row.add_theme_constant_override("separation", 8)
	mid_vbox.add_child(diff_row)

	var diff_labels: Array[String] = ["1级 · 轻松", "2级 · 进阶", "3级 · 标准", "4级 · 硬核", "5级 · 噩梦"]
	_diff_buttons.clear()
	for lvl in range(1, 6):
		var dbtn := _make_styled_button(diff_labels[lvl - 1], Vector2(0, 36), Color("#1e293b"), Color("#475569"))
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

	# 最右边：【开始战斗 →】（进入地图开战）
	var start_wrap := CenterContainer.new()
	start_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_hbox.add_child(start_wrap)

	_start_btn = _make_styled_button("开始战斗 →", Vector2(196, 56), Color("#b91c1c"), Color("#fde047"))
	_start_btn.add_theme_font_size_override("font_size", 18)
	_start_btn.pressed.connect(_on_confirm_pressed)
	start_wrap.add_child(_start_btn)

	# 右上角悬浮精巧全屏按钮（不额外占用整行顶部高度，最大化英雄立绘展示面积）
	_fullscreen_btn = _make_styled_button("全屏", Vector2(78, 32), Color(0.08, 0.12, 0.20, 0.88), Color("#94a3b8"))
	_fullscreen_btn.anchor_left = 1.0
	_fullscreen_btn.anchor_right = 1.0
	_fullscreen_btn.anchor_top = 0.0
	_fullscreen_btn.anchor_bottom = 0.0
	_fullscreen_btn.offset_left = -96.0
	_fullscreen_btn.offset_right = -18.0
	_fullscreen_btn.offset_top = 16.0
	_fullscreen_btn.offset_bottom = 48.0
	_fullscreen_btn.z_index = 15
	_fullscreen_btn.add_theme_font_size_override("font_size", 13)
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

	# 底部精简半透明角色名牌条（清晰展示角色名称与流派定位，不挡人物立绘主体）
	var banner := PanelContainer.new()
	banner.anchor_left = 0.0
	banner.anchor_right = 1.0
	banner.anchor_top = 1.0
	banner.anchor_bottom = 1.0
	banner.offset_top = -66.0
	banner.offset_bottom = 0.0
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color(0.03, 0.05, 0.10, 0.86)
	bst.content_margin_left = 6
	bst.content_margin_right = 6
	bst.content_margin_top = 6
	bst.content_margin_bottom = 6
	banner.add_theme_stylebox_override("panel", bst)
	box.add_child(banner)

	var b_vbox := VBoxContainer.new()
	b_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	b_vbox.add_theme_constant_override("separation", 2)
	b_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(b_vbox)

	var n_lbl := Label.new()
	n_lbl.text = str(role.get("name", "角色"))
	n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n_lbl.clip_text = true
	n_lbl.add_theme_font_size_override("font_size", 16)
	n_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	b_vbox.add_child(n_lbl)

	var s_lbl := Label.new()
	s_lbl.text = str(role.get("playstyle", ""))
	s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s_lbl.clip_text = true
	s_lbl.add_theme_font_size_override("font_size", 12)
	s_lbl.add_theme_color_override("font_color", Color(str(role.get("theme_color", "#fde047"))))
	b_vbox.add_child(s_lbl)

	# 整张立绘卡片点击热区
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

	for i in range(_role_card_panels.size()):
		var p: PanelContainer = _role_card_panels[i]
		var r_col := Color(str(_roles[i].get("theme_color", "#64748b")))
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#0f172a")
		st.set_corner_radius_all(10)
		if i == idx:
			st.border_color = r_col
			st.set_border_width_all(4)
			st.shadow_color = Color(r_col.r, r_col.g, r_col.b, 0.65)
			st.shadow_size = 12
		else:
			st.border_color = Color("#334155")
			st.set_border_width_all(2)
		p.add_theme_stylebox_override("panel", st)
		if i < _role_textures.size():
			_role_textures[i].modulate = Color.WHITE if i == idx else Color(0.76, 0.78, 0.84, 1.0)

	# 中间难度条上方仅呈现英雄定位与简洁描述，绝不堆砌卡牌介绍
	_hero_headline_lbl.text = "%s  ·  %s" % [str(role.get("name", "角色")), str(role.get("title", ""))]
	_hero_headline_lbl.add_theme_color_override("font_color", theme_col.lightened(0.28))
	_hero_desc_lbl.text = str(role.get("description", ""))


func _refresh_difficulty_buttons() -> void:
	var hp_pcts: Array[int] = [75, 88, 100, 118, 138]
	var dmg_pcts: Array[int] = [80, 90, 100, 115, 130]
	var di: int = clampi(_selected_difficulty - 1, 0, 4)
	if _diff_info_lbl != null:
		_diff_info_lbl.text = "（怪物血量 %d%% / 攻击 %d%%）" % [hp_pcts[di], dmg_pcts[di]]
	for i in range(_diff_buttons.size()):
		var btn: Button = _diff_buttons[i]
		var active: bool = ((i + 1) == _selected_difficulty)
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#991b1b") if active else Color("#1e293b")
		st.border_color = Color("#fde047") if active else Color("#475569")
		st.set_border_width_all(2)
		st.set_corner_radius_all(7)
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
