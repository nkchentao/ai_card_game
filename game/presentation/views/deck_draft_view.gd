class_name DeckDraftView
extends Control

## Phase 1 战前自由选牌与开放角色成长倾向展示界面。
signal start_battle_requested(deck_ids: Array, hero_title: String)

var _card_db: CardDatabase = null
var _draft_service: DeckDraftService = null

var _identity_title_label: Label = null
var _identity_desc_label: Label = null
var _deck_count_label: Label = null
var _tags_summary_label: Label = null
var _pool_grid: GridContainer = null
var _deck_list_box: VBoxContainer = null
var _start_button: Button = null
var _card_count_labels: Dictionary = {} # card_id -> Label


func setup(card_db: CardDatabase) -> void:
	_card_db = card_db
	_draft_service = DeckDraftService.new(card_db)
	_build_ui()
	_refresh_all()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 暗黑背景图
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg_spire_arena.jpg"):
		bg.texture = load("res://assets/art/bg_spire_arena.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.08, 0.14, 0.22, 0.44)
	add_child(shade)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 12)
	margin.add_child(root_vbox)

	# 顶部栏：项目概念 + 开放英雄动态称号
	var top_panel := _make_panel(Color(0.10, 0.12, 0.17, 0.92), Color("#3b4254"))
	root_vbox.add_child(top_panel)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 14)
	top_panel.add_child(top_hbox)

	var avatar := TextureRect.new()
	avatar.custom_minimum_size = Vector2(64, 64)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/hero_wanderer.jpg"):
		avatar.texture = load("res://assets/art/hero_wanderer.jpg")
	top_hbox.add_child(avatar)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 4)
	top_hbox.add_child(title_col)

	_identity_title_label = Label.new()
	_identity_title_label.add_theme_font_size_override("font_size", 22)
	_identity_title_label.add_theme_color_override("font_color", Color("#fbbf24"))
	title_col.add_child(_identity_title_label)

	_identity_desc_label = Label.new()
	_identity_desc_label.add_theme_font_size_override("font_size", 13)
	_identity_desc_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	_identity_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_col.add_child(_identity_desc_label)

	var badge_label := Label.new()
	badge_label.text = "开放探索原型 v0.2\n点击卡牌直接加入牌组"
	badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	badge_label.add_theme_font_size_override("font_size", 13)
	badge_label.add_theme_color_override("font_color", Color("#94a3b8"))
	top_hbox.add_child(badge_label)

	var fs_btn := Button.new()
	fs_btn.text = "全屏"
	fs_btn.custom_minimum_size = Vector2(88, 38)
	fs_btn.pressed.connect(func() -> void:
		var now_fs: bool = FullscreenHelper.toggle_fullscreen()
		fs_btn.text = "退出全屏" if now_fs else "全屏"
	)
	top_hbox.add_child(fs_btn)

	# 主体区：左 8 卡探索池 + 右侧当前卡组与开战
	var body_hbox := HBoxContainer.new()
	body_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hbox.add_theme_constant_override("separation", 16)
	root_vbox.add_child(body_hbox)

	# 左侧卡牌池
	var left_panel := _make_panel(Color(0.08, 0.10, 0.14, 0.88), Color("#2d3545"))
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 2.35
	body_hbox.add_child(left_panel)

	var left_vbox := VBoxContainer.new()
	left_vbox.add_theme_constant_override("separation", 10)
	left_panel.add_child(left_vbox)

	var pool_title := Label.new()
	pool_title.text = "首批可探索机制牌池（铁血 · 自残 · 力量 · 消耗）"
	pool_title.add_theme_font_size_override("font_size", 16)
	pool_title.add_theme_color_override("font_color", Color("#f8fafc"))
	left_vbox.add_child(pool_title)

	var pool_scroll := ScrollContainer.new()
	pool_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.add_child(pool_scroll)

	_pool_grid = GridContainer.new()
	_pool_grid.columns = 4
	_pool_grid.add_theme_constant_override("h_separation", 12)
	_pool_grid.add_theme_constant_override("v_separation", 12)
	_pool_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pool_scroll.add_child(_pool_grid)

	_populate_card_pool()

	# 右侧卡组面板
	var right_panel := _make_panel(Color(0.10, 0.12, 0.17, 0.92), Color("#3b4254"))
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 1.0
	body_hbox.add_child(right_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 8)
	right_panel.add_child(right_vbox)

	_deck_count_label = Label.new()
	_deck_count_label.add_theme_font_size_override("font_size", 18)
	_deck_count_label.add_theme_color_override("font_color", Color("#f8fafc"))
	right_vbox.add_child(_deck_count_label)

	_tags_summary_label = Label.new()
	_tags_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tags_summary_label.add_theme_font_size_override("font_size", 12)
	_tags_summary_label.add_theme_color_override("font_color", Color("#93c5fd"))
	right_vbox.add_child(_tags_summary_label)

	var deck_scroll := ScrollContainer.new()
	deck_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_child(deck_scroll)

	_deck_list_box = VBoxContainer.new()
	_deck_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_deck_list_box.add_theme_constant_override("separation", 6)
	deck_scroll.add_child(_deck_list_box)

	# 快捷按钮行
	var tool_row := HBoxContainer.new()
	tool_row.add_theme_constant_override("separation", 8)
	right_vbox.add_child(tool_row)

	var preset_btn := Button.new()
	preset_btn.text = "推荐套牌"
	preset_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preset_btn.custom_minimum_size = Vector2(0, 38)
	preset_btn.pressed.connect(func() -> void:
		_draft_service.apply_recommended_starter_deck()
		_refresh_all()
	)
	tool_row.add_child(preset_btn)

	var clear_btn := Button.new()
	clear_btn.text = "清空重选"
	clear_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_btn.custom_minimum_size = Vector2(0, 38)
	clear_btn.pressed.connect(func() -> void:
		_draft_service.clear_deck()
		_refresh_all()
	)
	tool_row.add_child(clear_btn)

	_start_button = Button.new()
	_start_button.text = "进入第 1 关：挑战铁颚守卫"
	_start_button.custom_minimum_size = Vector2(0, 48)
	_start_button.add_theme_font_size_override("font_size", 16)
	var start_style := StyleBoxFlat.new()
	start_style.bg_color = Color("#b91c1c")
	start_style.set_corner_radius_all(8)
	_start_button.add_theme_stylebox_override("normal", start_style)
	var start_hover := StyleBoxFlat.new()
	start_hover.bg_color = Color("#dc2626")
	start_hover.set_corner_radius_all(8)
	_start_button.add_theme_stylebox_override("hover", start_hover)
	_start_button.pressed.connect(_on_start_battle_pressed)
	right_vbox.add_child(_start_button)


func _populate_card_pool() -> void:
	_card_count_labels.clear()
	for def in _draft_service.get_available_cards():
		var slot := VBoxContainer.new()
		slot.add_theme_constant_override("separation", 6)
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_pool_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.custom_minimum_size = Vector2(164, 232)
		cv.size = Vector2(164, 232)
		cv.setup(def, _card_db)
		var cid: String = def.id
		cv.card_clicked.connect(func(_v: CardView) -> void:
			_draft_service.add_card(cid)
			_refresh_all()
		)
		slot.add_child(cv)

		var ctrl_row := HBoxContainer.new()
		ctrl_row.alignment = BoxContainer.ALIGNMENT_CENTER
		ctrl_row.add_theme_constant_override("separation", 8)
		slot.add_child(ctrl_row)

		var minus_btn := Button.new()
		minus_btn.text = " - "
		minus_btn.custom_minimum_size = Vector2(36, 30)
		minus_btn.pressed.connect(func() -> void:
			_draft_service.remove_card(cid)
			_refresh_all()
		)
		ctrl_row.add_child(minus_btn)

		var cnt_label := Label.new()
		cnt_label.text = "已选 0"
		cnt_label.add_theme_font_size_override("font_size", 13)
		cnt_label.add_theme_color_override("font_color", Color("#e2e8f0"))
		ctrl_row.add_child(cnt_label)
		_card_count_labels[cid] = cnt_label

		var plus_btn := Button.new()
		plus_btn.text = " + "
		plus_btn.custom_minimum_size = Vector2(36, 30)
		plus_btn.pressed.connect(func() -> void:
			_draft_service.add_card(cid)
			_refresh_all()
		)
		ctrl_row.add_child(plus_btn)


func _refresh_all() -> void:
	var deck_ids: Array[String] = _draft_service.get_deck_ids()
	var profile: BuildProfile = _draft_service.analyze_build()

	_identity_title_label.text = "英雄当前演化形态：【%s】" % profile.identity_title
	_identity_desc_label.text = profile.identity_summary
	_deck_count_label.text = "当前卡组：%d / %d（至少 %d 张开战）" % [
		deck_ids.size(),
		DeckDraftService.MAX_DECK_SIZE,
		DeckDraftService.MIN_DECK_SIZE
	]

	# 更新机制标签统计
	var tag_parts: Array[String] = []
	for tid in profile.tag_counts.keys():
		tag_parts.append("%s×%d" % [_card_db.get_tag_name(str(tid)), int(profile.tag_counts[tid])])
	_tags_summary_label.text = "机制倾向：" + ("  ".join(tag_parts) if not tag_parts.is_empty() else "暂无")

	# 更新每个池卡片计数
	for cid in _card_count_labels.keys():
		var lbl: Label = _card_count_labels[cid]
		var cnt: int = _draft_service.get_card_count(str(cid))
		lbl.text = "已选 %d" % cnt
		lbl.add_theme_color_override("font_color", Color("#fde047") if cnt > 0 else Color("#94a3b8"))

	# 更新右侧已选列表
	for child in _deck_list_box.get_children():
		child.queue_free()

	for def in _draft_service.get_available_cards():
		var cnt: int = _draft_service.get_card_count(def.id)
		if cnt <= 0:
			continue
		var item_btn := Button.new()
		item_btn.text = "[%d费] %s  × %d（点此减 1）" % [def.cost, def.name, cnt]
		item_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		item_btn.custom_minimum_size = Vector2(0, 32)
		var cid: String = def.id
		item_btn.pressed.connect(func() -> void:
			_draft_service.remove_card(cid)
			_refresh_all()
		)
		_deck_list_box.add_child(item_btn)

	_start_button.disabled = not _draft_service.can_start_battle()


func _on_start_battle_pressed() -> void:
	if not _draft_service.can_start_battle():
		return
	var profile: BuildProfile = _draft_service.analyze_build()
	start_battle_requested.emit(_draft_service.get_deck_ids(), profile.identity_title)


func _make_panel(bg_color: Color, border_color: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	return panel
