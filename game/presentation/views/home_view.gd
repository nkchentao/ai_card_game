class_name HomeView
extends Control

## Phase 5.0 首页双模式入口：
## - 【标准模式】：先从 6 大胜率聚类角色中选择角色，携 4 打击 + 4 防御 + 2 张代表性白卡出发爬塔；
## - 【套牌模式】：进入全 172 张牌库自由选牌购物车，并可通过下拉框一键加载任意角色的初始卡牌。
signal standard_mode_requested()
signal deck_mode_requested()

var _synergy_svc: CardSynergyService = null
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0
var _standard_btn: Button = null
var _deck_btn: Button = null


func setup(synergy_svc: CardSynergyService = null) -> void:
	_synergy_svc = synergy_svc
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

	var sub_lbl := Label.new()
	sub_lbl.text = "三幕四版尖塔征程  ·  6 大胜率聚类角色  ·  172 张开放牌库与三层协同发牌"
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 16)
	sub_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	header_box.add_child(sub_lbl)

	# 两大模式入口卡片并排展示
	var cards_row := HBoxContainer.new()
	cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_row.add_theme_constant_override("separation", 34)
	main_vbox.add_child(cards_row)

	var standard_card: PanelContainer = _build_standard_mode_card()
	cards_row.add_child(standard_card)

	var deck_card: PanelContainer = _build_deck_mode_card()
	cards_row.add_child(deck_card)


func _build_standard_mode_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 405)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.11, 0.18, 0.94)
	st.border_color = Color("#eab308")
	st.set_border_width_all(3)
	st.set_corner_radius_all(14)
	st.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	st.shadow_size = 14
	st.content_margin_left = 20
	st.content_margin_right = 20
	st.content_margin_top = 18
	st.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", st)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var badge := Label.new()
	badge.text = "经典爬塔 · 推荐体验"
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 13)
	badge.add_theme_color_override("font_color", Color("#fde047"))
	vbox.add_child(badge)

	var title := Label.new()
	title.text = "标准模式"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("#fffbeb"))
	vbox.add_child(title)

	# 6 位胜率聚类英雄肖像缩略横廊
	var portrait_strip := HBoxContainer.new()
	portrait_strip.alignment = BoxContainer.ALIGNMENT_CENTER
	portrait_strip.add_theme_constant_override("separation", 6)
	portrait_strip.custom_minimum_size = Vector2(0, 128)
	vbox.add_child(portrait_strip)

	var roles: Array[Dictionary] = _synergy_svc.get_roles() if _synergy_svc != null else []
	for role in roles:
		var frame := PanelContainer.new()
		frame.custom_minimum_size = Vector2(64, 122)
		var fst := StyleBoxFlat.new()
		fst.bg_color = Color("#0f172a")
		fst.border_color = Color(str(role.get("theme_color", "#eab308")))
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
		portrait_strip.add_child(frame)

	var desc := Label.new()
	desc.text = "从 6 位胜率聚类涌现的专属角色中择一登场。\n每位角色携 4 打击 + 4 防御 + 2 张代表性白卡起手，\n战后奖励与商店自动结合当前牌组小/中/大聚类发牌！"
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", Color("#cbd5e1"))
	vbox.add_child(desc)

	_standard_btn = _make_styled_button("选择角色出发爬塔 →", Vector2(0, 50), Color("#b91c1c"), Color("#fde047"))
	_standard_btn.add_theme_font_size_override("font_size", 18)
	_standard_btn.pressed.connect(func() -> void: standard_mode_requested.emit())
	vbox.add_child(_standard_btn)

	return panel


func _build_deck_mode_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 405)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.11, 0.18, 0.94)
	st.border_color = Color("#38bdf8")
	st.set_border_width_all(3)
	st.set_corner_radius_all(14)
	st.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	st.shadow_size = 14
	st.content_margin_left = 20
	st.content_margin_right = 20
	st.content_margin_top = 18
	st.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", st)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var badge := Label.new()
	badge.text = "开放沙盒 · 自由构筑"
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 13)
	badge.add_theme_color_override("font_color", Color("#7dd3fc"))
	vbox.add_child(badge)

	var title := Label.new()
	title.text = "套牌模式"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("#f0f9ff"))
	vbox.add_child(title)

	# 自由构筑功能亮点卡片预览
	var feature_box := PanelContainer.new()
	feature_box.custom_minimum_size = Vector2(0, 128)
	var fst := StyleBoxFlat.new()
	fst.bg_color = Color(0.05, 0.09, 0.16, 0.92)
	fst.border_color = Color("#1e40af")
	fst.set_border_width_all(1)
	fst.set_corner_radius_all(8)
	fst.content_margin_left = 16
	fst.content_margin_right = 16
	fst.content_margin_top = 12
	fst.content_margin_bottom = 12
	feature_box.add_theme_stylebox_override("panel", fst)
	vbox.add_child(feature_box)

	var f_lbl := Label.new()
	f_lbl.text = "• 铁甲战士 + 静默猎手 172 张全牌库混搭选购\n• 支持角色初始套牌下拉菜单一键载入模板\n• 支持普通版 / 升级版（+）自由预配与即时试战"
	f_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	f_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	f_lbl.add_theme_font_size_override("font_size", 15)
	f_lbl.add_theme_color_override("font_color", Color("#bae6fd"))
	feature_box.add_child(f_lbl)

	var desc := Label.new()
	desc.text = "像逛购物车一样亲手拼装梦想套牌，\n跨流派测试血怒、消耗、铁壁、剧毒、小刀、弃牌神级联动，\n同样享受三层胜率聚类动态发牌与完整三幕爬塔！"
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", Color("#cbd5e1"))
	vbox.add_child(desc)

	_deck_btn = _make_styled_button("进入自由套牌构筑 →", Vector2(0, 50), Color("#0369a1"), Color("#7dd3fc"))
	_deck_btn.add_theme_font_size_override("font_size", 18)
	_deck_btn.pressed.connect(func() -> void: deck_mode_requested.emit())
	vbox.add_child(_deck_btn)

	return panel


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
