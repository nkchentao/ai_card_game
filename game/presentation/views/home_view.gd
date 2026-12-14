class_name HomeView
extends Control

## Phase 9.0 首页四大模式入口：
## - 【标准模式一】：从 12 大全职业胜率聚类涌现角色中选择角色，全 5 职业 STS2 卡牌融合爬塔；
## - 【标准模式二】：独立 500 张全新原创平衡卡牌 + 独立 500×500 胜率矩阵与 K=10 谱聚类涌现角色，与模式一 100% 物理隔离；
## - 【套牌模式】：进入全 5 职业全牌库自由选牌购物车，并可通过下拉框一键加载任意 12 位角色的初始卡牌；
## - 【联机对战】：2~4 人局域网 IP+端口直连合作爬塔（仅标准选角，1:1 复刻《杀戮尖塔 2》官方联机规则）。
signal standard_mode_requested()
signal standard_classic_mode_requested()
signal standard_mode2_requested()
signal deck_mode_requested()
signal coop_mode_requested()

var _synergy_svc: CardSynergyService = null
var _synergy_svc_mode2: CardSynergyService = null
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0
var _standard_btn: Button = null
var _standard_classic_btn: Button = null
var _standard2_btn: Button = null
var _standard2_card: PanelContainer = null
var _deck_btn: Button = null
var _coop_btn: Button = null


func setup(synergy_svc: CardSynergyService = null, synergy_svc_mode2: CardSynergyService = null) -> void:
	_synergy_svc = synergy_svc
	_synergy_svc_mode2 = synergy_svc_mode2
	_build_ui()


func _process(delta: float) -> void:
	if not visible:
		FullscreenHelper.sync_web_button_hotspot("home", _fullscreen_btn, false)
		return
	FullscreenHelper.sync_web_button_hotspot("home", _fullscreen_btn, true)
	_fs_poll_accum += delta
	if _fs_poll_accum >= 0.20:
		_fs_poll_accum = 0.0
		_refresh_fullscreen_btn_text()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 1. 史诗暗黑尖塔大厅背景
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg_spire_arena.jpg"):
		bg.texture = load("res://assets/art/bg_spire_arena.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.06, 0.11, 0.72)
	add_child(shade)

	# 2. 右上角全屏按钮
	_fullscreen_btn = _make_styled_button("全屏", Vector2(96, 36), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.anchor_left = 1.0
	_fullscreen_btn.anchor_right = 1.0
	_fullscreen_btn.anchor_top = 0.0
	_fullscreen_btn.anchor_bottom = 0.0
	_fullscreen_btn.offset_left = -114.0
	_fullscreen_btn.offset_right = -18.0
	_fullscreen_btn.offset_top = 16.0
	_fullscreen_btn.offset_bottom = 52.0
	_fullscreen_btn.add_theme_font_size_override("font_size", 14)
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)
	_refresh_fullscreen_btn_text()

	# 3. 居中主内容区
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var main_vbox := VBoxContainer.new()
	main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_theme_constant_override("separation", 22)
	center.add_child(main_vbox)

	# 顶部主标题
	var header_box := VBoxContainer.new()
	header_box.alignment = BoxContainer.ALIGNMENT_CENTER
	header_box.add_theme_constant_override("separation", 6)
	main_vbox.add_child(header_box)

	var title_lbl := Label.new()
	title_lbl.text = "尖塔构筑者"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 46)
	title_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	title_lbl.add_theme_color_override("font_outline_color", Color("#451a03"))
	title_lbl.add_theme_constant_override("outline_size", 6)
	header_box.add_child(title_lbl)

	# 四大模式入口卡片并排展示（标准模式一 / 标准模式二 / 套牌模式 / 联机对战）
	var cards_row := HBoxContainer.new()
	cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_row.add_theme_constant_override("separation", 10)
	main_vbox.add_child(cards_row)

	var standard_card: PanelContainer = _build_standard_mode_card()
	cards_row.add_child(standard_card)

	_standard2_card = _build_standard_mode2_card()
	_standard2_card.visible = true
	cards_row.add_child(_standard2_card)

	var deck_card: PanelContainer = _build_deck_mode_card()
	cards_row.add_child(deck_card)

	var coop_card: PanelContainer = _build_coop_mode_card()
	cards_row.add_child(coop_card)


func _build_standard_mode_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(346, 290)
	var st := StyleBoxEmpty.new()
	st.content_margin_left = 12
	st.content_margin_right = 12
	st.content_margin_top = 16
	st.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", st)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "标准模式一"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#fffbeb"))
	title.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	title.add_theme_constant_override("outline_size", 5)
	vbox.add_child(title)

	# 12 位英雄肖像缩略矩阵（2 行 × 6 列整齐展示全部经典涌现角色）
	var portrait_grid := GridContainer.new()
	portrait_grid.columns = 6
	portrait_grid.add_theme_constant_override("h_separation", 5)
	portrait_grid.add_theme_constant_override("v_separation", 4)
	portrait_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	portrait_grid.custom_minimum_size = Vector2(0, 122)
	vbox.add_child(portrait_grid)

	var roles: Array[Dictionary] = _synergy_svc.get_roles() if _synergy_svc != null else []
	var cell_sz: Vector2 = Vector2(46, 56) if roles.size() > 6 else Vector2(56, 114)
	for role in roles:
		var frame := PanelContainer.new()
		frame.custom_minimum_size = cell_sz
		var fst := StyleBoxFlat.new()
		fst.bg_color = Color("#0f172a")
		fst.border_color = Color(str(role.get("theme_color", "#eab308")))
		fst.set_border_width_all(2)
		fst.set_corner_radius_all(5)
		frame.add_theme_stylebox_override("panel", fst)

		var tex := TextureRect.new()
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var p_path: String = str(role.get("portrait_path", ""))
		if not p_path.is_empty() and ResourceLoader.exists(p_path):
			tex.texture = load(p_path)
		frame.add_child(tex)
		portrait_grid.add_child(frame)

	var sub_hint := Label.new()
	sub_hint.text = "12 跨界聚类英雄   ·   12 原版职业卡组"
	sub_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_hint.add_theme_font_size_override("font_size", 13)
	sub_hint.add_theme_color_override("font_color", Color("#fde68a"))
	sub_hint.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.94))
	sub_hint.add_theme_constant_override("outline_size", 3)
	vbox.add_child(sub_hint)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	vbox.add_child(btn_row)

	_standard_btn = _make_styled_button("聚类角色", Vector2(162, 48), Color("#b91c1c"), Color("#fde047"))
	_standard_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_standard_btn.add_theme_font_size_override("font_size", 17)
	_standard_btn.pressed.connect(func() -> void: standard_mode_requested.emit())
	btn_row.add_child(_standard_btn)

	_standard_classic_btn = _make_styled_button("原有角色", Vector2(162, 48), Color("#0f766e"), Color("#99f6e4"))
	_standard_classic_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_standard_classic_btn.add_theme_font_size_override("font_size", 17)
	_standard_classic_btn.pressed.connect(func() -> void: standard_classic_mode_requested.emit())
	btn_row.add_child(_standard_classic_btn)

	return panel


func _build_standard_mode2_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(246, 290)
	var st := StyleBoxEmpty.new()
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 16
	st.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", st)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "标准模式二"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#ccfbf1"))
	title.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	title.add_theme_constant_override("outline_size", 5)
	vbox.add_child(title)

	var roles2: Array[Dictionary] = []
	if _synergy_svc_mode2 != null:
		roles2 = _synergy_svc_mode2.get_roles()

	# 模式二原创英雄展示（单精品角色【剑匣剑尊 · 藏锋】居中大幅特写肖像框；多角色自适应网格）
	var portrait_grid := GridContainer.new()
	var cols2: int = 2 if roles2.size() == 4 else maxi(1, mini(5, roles2.size()))
	portrait_grid.columns = cols2
	portrait_grid.add_theme_constant_override("h_separation", 8 if cols2 <= 3 else 5)
	portrait_grid.add_theme_constant_override("v_separation", 6 if roles2.size() == 4 else 4)
	portrait_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	portrait_grid.custom_minimum_size = Vector2(0, 122)
	vbox.add_child(portrait_grid)

	var frame_sz: Vector2 = Vector2(112, 118) if roles2.size() <= 1 else (Vector2(96, 58) if roles2.size() == 4 else (Vector2(82, 114) if cols2 <= 3 else Vector2(50, 56)))
	for role in roles2:
		var frame := PanelContainer.new()
		frame.custom_minimum_size = frame_sz
		var fst := StyleBoxFlat.new()
		fst.bg_color = Color("#082026")
		fst.border_color = Color(str(role.get("theme_color", role.get("accent_color", "#2dd4bf"))))
		fst.set_border_width_all(2)
		fst.set_corner_radius_all(6)
		frame.add_theme_stylebox_override("panel", fst)

		var tex := TextureRect.new()
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var p_path: String = str(role.get("portrait_path", ""))
		if not p_path.is_empty() and ResourceLoader.exists(p_path):
			tex.texture = load(p_path)
		frame.add_child(tex)
		portrait_grid.add_child(frame)

	var sub_hint2 := Label.new()
	sub_hint2.text = "青铜剑匣 · 居合剑意 · 碎剑重铸"
	sub_hint2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_hint2.add_theme_font_size_override("font_size", 13)
	sub_hint2.add_theme_color_override("font_color", Color("#99f6e4"))
	sub_hint2.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.94))
	sub_hint2.add_theme_constant_override("outline_size", 3)
	vbox.add_child(sub_hint2)

	var btn_label2: String = "剑匣剑尊 · 62 专属卡" if roles2.size() <= 1 else ("原创精品 · %d 英雄" % roles2.size())
	_standard2_btn = _make_styled_button(btn_label2, Vector2(0, 48), Color("#115e59"), Color("#5eead4"))
	_standard2_btn.add_theme_font_size_override("font_size", 17)
	_standard2_btn.pressed.connect(func() -> void: standard_mode2_requested.emit())
	vbox.add_child(_standard2_btn)

	return panel


func _build_deck_mode_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(236, 290)
	var st := StyleBoxEmpty.new()
	st.content_margin_left = 12
	st.content_margin_right = 12
	st.content_margin_top = 16
	st.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", st)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "套牌模式"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#f0f9ff"))
	title.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	title.add_theme_constant_override("outline_size", 5)
	vbox.add_child(title)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 128)
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	var sub := Label.new()
	sub.text = "全 12 职业 820+ 卡牌\n自由构筑"
	sub.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", Color("#e0f2fe"))
	sub.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	sub.add_theme_constant_override("outline_size", 4)
	spacer.add_child(sub)

	_deck_btn = _make_styled_button("自由构筑", Vector2(0, 48), Color("#0369a1"), Color("#7dd3fc"))
	_deck_btn.add_theme_font_size_override("font_size", 17)
	_deck_btn.pressed.connect(func() -> void: deck_mode_requested.emit())
	vbox.add_child(_deck_btn)

	return panel


func _build_coop_mode_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(236, 290)
	var st := StyleBoxEmpty.new()
	st.content_margin_left = 12
	st.content_margin_right = 12
	st.content_margin_top = 16
	st.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", st)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "联机对战"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#ecfdf5"))
	title.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	title.add_theme_constant_override("outline_size", 5)
	vbox.add_child(title)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 128)
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	var sub := Label.new()
	sub.text = "2~4 人局域网合作爬塔\n同步出牌 · 专属协作卡"
	sub.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", Color("#a7f3d0"))
	sub.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	sub.add_theme_constant_override("outline_size", 4)
	spacer.add_child(sub)

	_coop_btn = _make_styled_button("局域网联机", Vector2(0, 48), Color("#047857"), Color("#6ee7b7"))
	_coop_btn.add_theme_font_size_override("font_size", 17)
	_coop_btn.pressed.connect(func() -> void: coop_mode_requested.emit())
	vbox.add_child(_coop_btn)

	return panel


func _on_fullscreen_pressed() -> void:
	FullscreenHelper.toggle_fullscreen()
	_refresh_fullscreen_btn_text()


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = FullscreenHelper.get_button_text()
	FullscreenHelper.sync_web_button_hotspot("home", _fullscreen_btn, visible)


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
