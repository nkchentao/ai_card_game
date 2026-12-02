class_name DeckDraftView
extends Control

## Phase 2.0 开放构筑选牌界面：支持全部 91 张《杀戮尖塔 2》铁甲战士纯 JSON 卡池，按类型与机制标签快速筛选组卡。
signal start_battle_requested(deck_ids: Array, hero_title: String)

var _card_db: CardDatabase = null
var _draft_service: DeckDraftService = null

var _filter_type: String = "all" # all | attack | skill | power
var _filter_tag: String = "all"
var _preview_upgraded: bool = false
var _upgrade_toggle_btn: Button = null

var _identity_title_label: Label = null
var _identity_desc_label: Label = null
var _pool_title_label: Label = null
var _deck_count_label: Label = null
var _tags_summary_label: Label = null
var _pool_grid: GridContainer = null
var _deck_list_box: VBoxContainer = null
var _start_button: Button = null
var _card_count_labels: Dictionary = {} # card_id -> Label
var _type_buttons: Dictionary = {}
var _tag_buttons: Dictionary = {}


func setup(card_db: CardDatabase) -> void:
	_card_db = card_db
	_draft_service = DeckDraftService.new(card_db)
	_build_ui()
	_rebuild_card_pool()
	_refresh_all()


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
	shade.color = Color(0.08, 0.14, 0.22, 0.44)
	add_child(shade)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	margin.add_child(root_vbox)

	# 顶部栏：开放英雄演化身份 + 全屏按钮
	var top_panel := _make_panel(Color(0.11, 0.15, 0.22, 0.90), Color("#5b7496"))
	root_vbox.add_child(top_panel)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 12)
	top_panel.add_child(top_hbox)

	var avatar := TextureRect.new()
	avatar.custom_minimum_size = Vector2(56, 56)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/hero_wanderer.jpg"):
		avatar.texture = load("res://assets/art/hero_wanderer.jpg")
	top_hbox.add_child(avatar)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 3)
	top_hbox.add_child(title_col)

	_identity_title_label = Label.new()
	_identity_title_label.add_theme_font_size_override("font_size", 20)
	_identity_title_label.add_theme_color_override("font_color", Color("#fbbf24"))
	title_col.add_child(_identity_title_label)

	_identity_desc_label = Label.new()
	_identity_desc_label.add_theme_font_size_override("font_size", 12)
	_identity_desc_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	_identity_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_col.add_child(_identity_desc_label)

	var fs_btn := Button.new()
	fs_btn.text = "全屏"
	fs_btn.custom_minimum_size = Vector2(88, 36)
	fs_btn.pressed.connect(func() -> void:
		var now_fs: bool = FullscreenHelper.toggle_fullscreen()
		fs_btn.text = "退出全屏" if now_fs else "全屏"
	)
	top_hbox.add_child(fs_btn)

	# 主体区：左 91 卡筛选池 + 右侧当前卡组与开战
	var body_hbox := HBoxContainer.new()
	body_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hbox.add_theme_constant_override("separation", 14)
	root_vbox.add_child(body_hbox)

	# 左侧卡牌池
	var left_panel := _make_panel(Color(0.09, 0.13, 0.19, 0.86), Color("#465d7a"))
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 2.45
	body_hbox.add_child(left_panel)

	var left_vbox := VBoxContainer.new()
	left_vbox.add_theme_constant_override("separation", 8)
	left_panel.add_child(left_vbox)

	# 筛选工具行 1：按类型筛选
	var filter_row_1 := HBoxContainer.new()
	filter_row_1.add_theme_constant_override("separation", 6)
	left_vbox.add_child(filter_row_1)

	_pool_title_label = Label.new()
	_pool_title_label.text = "铁甲战士全卡池"
	_pool_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pool_title_label.add_theme_font_size_override("font_size", 15)
	_pool_title_label.add_theme_color_override("font_color", Color("#f8fafc"))
	filter_row_1.add_child(_pool_title_label)

	for pair in [["all", "全部"], ["attack", "攻击"], ["skill", "技能"], ["power", "能力"]]:
		var tid: String = pair[0]
		var btn := Button.new()
		btn.text = pair[1]
		btn.custom_minimum_size = Vector2(60, 30)
		btn.pressed.connect(func() -> void:
			_filter_type = tid
			_rebuild_card_pool()
			_refresh_all()
		)
		filter_row_1.add_child(btn)
		_type_buttons[tid] = btn

	_upgrade_toggle_btn = Button.new()
	_upgrade_toggle_btn.text = "✦ 切换升级版(+)"
	_upgrade_toggle_btn.custom_minimum_size = Vector2(126, 30)
	_upgrade_toggle_btn.pressed.connect(func() -> void:
		_preview_upgraded = not _preview_upgraded
		_rebuild_card_pool()
		_refresh_all()
	)
	filter_row_1.add_child(_upgrade_toggle_btn)

	# 筛选工具行 2：按机制标签横向滚动筛选
	var tag_scroll := ScrollContainer.new()
	tag_scroll.custom_minimum_size = Vector2(0, 34)
	tag_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_vbox.add_child(tag_scroll)

	var tag_row := HBoxContainer.new()
	tag_row.add_theme_constant_override("separation", 6)
	tag_scroll.add_child(tag_row)

	var all_tag_btn := Button.new()
	all_tag_btn.text = "全部机制"
	all_tag_btn.custom_minimum_size = Vector2(76, 28)
	all_tag_btn.pressed.connect(func() -> void:
		_filter_tag = "all"
		_rebuild_card_pool()
		_refresh_all()
	)
	tag_row.add_child(all_tag_btn)
	_tag_buttons["all"] = all_tag_btn

	for tag_id in _card_db.get_all_tag_ids():
		var tbtn := Button.new()
		tbtn.text = _card_db.get_tag_name(tag_id)
		tbtn.custom_minimum_size = Vector2(76, 28)
		var captured_id: String = tag_id
		tbtn.pressed.connect(func() -> void:
			_filter_tag = captured_id
			_rebuild_card_pool()
			_refresh_all()
		)
		tag_row.add_child(tbtn)
		_tag_buttons[tag_id] = tbtn

	var pool_scroll := ScrollContainer.new()
	pool_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.add_child(pool_scroll)

	_pool_grid = GridContainer.new()
	_pool_grid.columns = 4
	_pool_grid.add_theme_constant_override("h_separation", 14)
	_pool_grid.add_theme_constant_override("v_separation", 14)
	_pool_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pool_scroll.add_child(_pool_grid)

	# 右侧卡组面板
	var right_panel := _make_panel(Color(0.11, 0.15, 0.22, 0.92), Color("#5b7496"))
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 1.0
	body_hbox.add_child(right_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 8)
	right_panel.add_child(right_vbox)

	_deck_count_label = Label.new()
	_deck_count_label.add_theme_font_size_override("font_size", 17)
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
	_deck_list_box.add_theme_constant_override("separation", 5)
	deck_scroll.add_child(_deck_list_box)

	var tool_row := HBoxContainer.new()
	tool_row.add_theme_constant_override("separation", 8)
	right_vbox.add_child(tool_row)

	var preset_btn := Button.new()
	preset_btn.text = "推荐套牌"
	preset_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preset_btn.custom_minimum_size = Vector2(0, 36)
	preset_btn.pressed.connect(func() -> void:
		_draft_service.apply_recommended_starter_deck()
		_refresh_all()
	)
	tool_row.add_child(preset_btn)

	var clear_btn := Button.new()
	clear_btn.text = "清空重选"
	clear_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_btn.custom_minimum_size = Vector2(0, 36)
	clear_btn.pressed.connect(func() -> void:
		_draft_service.clear_deck()
		_refresh_all()
	)
	tool_row.add_child(clear_btn)

	_start_button = Button.new()
	_start_button.text = "进入第 1 关：挑战铁颚守卫"
	_start_button.custom_minimum_size = Vector2(0, 46)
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


func _rebuild_card_pool() -> void:
	for child in _pool_grid.get_children():
		child.queue_free()
	_card_count_labels.clear()

	var all_cards: Array[CardDefinition] = _draft_service.get_available_cards()
	var shown: int = 0
	for def in all_cards:
		if _filter_type != "all" and def.type != _filter_type:
			continue
		if _filter_tag != "all" and not def.has_tag(_filter_tag):
			continue
		shown += 1

		var slot := VBoxContainer.new()
		slot.add_theme_constant_override("separation", 6)
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_pool_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.custom_minimum_size = Vector2(164, 232)
		cv.size = Vector2(164, 232)
		var entry_id: String = def.id + ("+" if _preview_upgraded else "")
		var cost_show: int = def.get_cost(_preview_upgraded)
		var desc_show: String = DamageCalculator.format_card_description(def, null, null, null, null, _preview_upgraded)
		cv.setup(def, _card_db, desc_show, -1, cost_show, def.name + ("+" if _preview_upgraded else ""), _preview_upgraded, _preview_upgraded and cost_show < def.cost)
		cv.card_clicked.connect(func(_v: CardView) -> void:
			_draft_service.add_card(entry_id)
			_refresh_all()
		)
		slot.add_child(cv)

		var ctrl_row := HBoxContainer.new()
		ctrl_row.alignment = BoxContainer.ALIGNMENT_CENTER
		ctrl_row.add_theme_constant_override("separation", 8)
		slot.add_child(ctrl_row)

		var minus_btn := Button.new()
		minus_btn.text = " - "
		minus_btn.custom_minimum_size = Vector2(36, 28)
		minus_btn.pressed.connect(func() -> void:
			_draft_service.remove_card(entry_id)
			_refresh_all()
		)
		ctrl_row.add_child(minus_btn)

		var cnt_label := Label.new()
		cnt_label.text = "已选 0"
		cnt_label.add_theme_font_size_override("font_size", 13)
		cnt_label.add_theme_color_override("font_color", Color("#e2e8f0"))
		ctrl_row.add_child(cnt_label)
		_card_count_labels[entry_id] = cnt_label

		var plus_btn := Button.new()
		plus_btn.text = " + "
		plus_btn.custom_minimum_size = Vector2(36, 28)
		plus_btn.pressed.connect(func() -> void:
			_draft_service.add_card(entry_id)
			_refresh_all()
		)
		ctrl_row.add_child(plus_btn)

	_pool_title_label.text = "铁甲战士全卡池%s（%d / %d 张）" % ["【升级版+】" if _preview_upgraded else "", shown, all_cards.size()]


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

	for tid in _type_buttons.keys():
		var b: Button = _type_buttons[tid]
		b.modulate = Color("#fde047") if str(tid) == _filter_type else Color.WHITE
	if _upgrade_toggle_btn != null:
		_upgrade_toggle_btn.text = "✦ 升级版(+)开启" if _preview_upgraded else "✦ 查看升级版(+)"
		_upgrade_toggle_btn.modulate = Color("#7dff9b") if _preview_upgraded else Color.WHITE
	for gid in _tag_buttons.keys():
		var tb: Button = _tag_buttons[gid]
		tb.modulate = Color("#7dd3fc") if str(gid) == _filter_tag else Color.WHITE

	var tag_parts: Array[String] = []
	for tid in profile.tag_counts.keys():
		tag_parts.append("%s×%d" % [_card_db.get_tag_name(str(tid)), int(profile.tag_counts[tid])])
	_tags_summary_label.text = "机制倾向：" + ("  ".join(tag_parts) if not tag_parts.is_empty() else "暂无")

	for cid in _card_count_labels.keys():
		var lbl: Label = _card_count_labels[cid]
		var cnt: int = _draft_service.get_card_count(str(cid))
		lbl.text = "已选 %d" % cnt
		lbl.add_theme_color_override("font_color", Color("#7dff9b") if (cnt > 0 and str(cid).ends_with("+")) else (Color("#fde047") if cnt > 0 else Color("#94a3b8")))

	for child in _deck_list_box.get_children():
		child.queue_free()

	for def in _draft_service.get_available_cards():
		for is_upg in [false, true]:
			var entry_id: String = def.id + ("+" if is_upg else "")
			var cnt: int = _draft_service.get_card_count(entry_id)
			if cnt <= 0:
				continue
			var cost_str: String = "X" if def.is_x_cost else str(def.get_cost(is_upg))
			var item_btn := Button.new()
			item_btn.text = "[%s费] %s%s  × %d（点此减 1）" % [cost_str, def.name, "+" if is_upg else "", cnt]
			item_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			item_btn.custom_minimum_size = Vector2(0, 30)
			if is_upg:
				item_btn.add_theme_color_override("font_color", Color("#7dff9b"))
			var captured_eid: String = entry_id
			item_btn.pressed.connect(func() -> void:
				_draft_service.remove_card(captured_eid)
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
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	return panel
