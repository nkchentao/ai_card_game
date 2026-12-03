class_name RunMapView
extends Control

## Phase 3.2 横屏单线爬塔地图视图（纯横屏设计）：
## - 按顺序从左到右呈现《杀戮尖塔 2》全部 5 关单线冒险路径（普通 → 精英 → 精英 → 精英 → 终极 Boss）；
## - 清晰区分「已击败」「当前可挑战（金黄呼吸脉动）」「未到达」三种节点状态，支持点击高亮节点进入战斗；
## - 支持两种模式：推进模式（战前/战后点击下一关开战）与战斗中只读查看模式（查看进度后返回当前战斗）；
## - 内置全屏无大框「当前卡组查看」弹窗，刚领取的奖励卡牌立即可见。
signal enter_stage_requested(stage_index: int)
signal return_to_draft_requested()
signal close_peek_requested()

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null

var _deck_ids: Array[String] = []
var _hero_title: String = "无名旅者"
var _difficulty_level: int = 3
var _current_stage_index: int = 0
var _cleared_count: int = 0
var _peek_mode: bool = false
var _player_hp: int = 80
var _player_max_hp: int = 80

var _title_label: Label = null
var _hp_label: Label = null
var _progress_label: Label = null
var _deck_btn: Button = null
var _back_btn: Button = null
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0
var _pulse_t: float = 0.0

var _path_canvas: _LinearMapCanvas = null
var _nodes_hbox: HBoxContainer = null
var _action_hint_label: Label = null
var _enter_btn: Button = null
var _active_node_panel: PanelContainer = null
var _node_cards: Array[Control] = []

var _deck_overlay: ColorRect = null
var _deck_grid: GridContainer = null
var _deck_modal_title: Label = null


func setup(card_db: CardDatabase, enemy_db: EnemyDatabase) -> void:
	_card_db = card_db
	_enemy_db = enemy_db
	_build_ui()


func show_map(
		deck_ids: Array[String],
		hero_title: String,
		difficulty_level: int,
		current_stage_index: int,
		cleared_count: int,
		peek_mode: bool = false,
		player_hp: int = 80,
		player_max_hp: int = 80
	) -> void:
	_deck_ids = deck_ids.duplicate()
	_hero_title = hero_title
	_difficulty_level = clampi(difficulty_level, 1, 5)
	_current_stage_index = current_stage_index
	_cleared_count = cleared_count
	_peek_mode = peek_mode
	_player_max_hp = maxi(1, player_max_hp)
	_player_hp = clampi(player_hp, 0, _player_max_hp)
	_deck_overlay.visible = false
	_rebuild_map()
	_refresh_fullscreen_btn_text()


func _process(delta: float) -> void:
	var has_modal: bool = (_deck_overlay != null and _deck_overlay.visible)
	if not visible or has_modal:
		FullscreenHelper.sync_web_button_hotspot("map", _fullscreen_btn, false)
		if not visible:
			return
	else:
		FullscreenHelper.sync_web_button_hotspot("map", _fullscreen_btn, true)

	_fs_poll_accum += delta
	if _fs_poll_accum >= 0.20:
		_fs_poll_accum = 0.0
		_refresh_fullscreen_btn_text()

	# 当前可挑战节点金黄呼吸脉动反馈
	if _active_node_panel != null and is_instance_valid(_active_node_panel):
		_pulse_t += delta * 4.2
		var glow: float = 0.5 + 0.5 * sin(_pulse_t)
		var st: StyleBoxFlat = _active_node_panel.get_theme_stylebox("panel") as StyleBoxFlat
		if st != null:
			st.border_color = Color("#facc15").lerp(Color("#fffbeb"), glow * 0.65)
			st.shadow_size = int(round(lerpf(12.0, 24.0, glow)))
			st.shadow_color = Color(1.0, 0.84, 0.18, lerpf(0.45, 0.85, glow))


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 1. 背景：暗石羊皮尖塔星图质感
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg_spire_arena.jpg"):
		bg.texture = load("res://assets/art/bg_spire_arena.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.05, 0.07, 0.12, 0.80)
	add_child(shade)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 18)
	root_margin.add_theme_constant_override("margin_right", 18)
	root_margin.add_theme_constant_override("margin_top", 12)
	root_margin.add_theme_constant_override("margin_bottom", 14)
	add_child(root_margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 12)
	root_margin.add_child(root_vbox)

	# 2. 顶部精简信息与操作栏
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	root_vbox.add_child(top_bar)

	_title_label = Label.new()
	_title_label.text = "尖塔路线图"
	_title_label.add_theme_font_size_override("font_size", 22)
	_title_label.add_theme_color_override("font_color", Color("#fef3c7"))
	_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_title_label.add_theme_constant_override("outline_size", 4)
	top_bar.add_child(_title_label)

	var hp_pill := PanelContainer.new()
	var hp_st := StyleBoxFlat.new()
	hp_st.bg_color = Color(0.24, 0.08, 0.11, 0.92)
	hp_st.border_color = Color("#f87171")
	hp_st.set_border_width_all(2)
	hp_st.set_corner_radius_all(8)
	hp_st.content_margin_left = 10
	hp_st.content_margin_right = 10
	hp_st.content_margin_top = 4
	hp_st.content_margin_bottom = 4
	hp_pill.add_theme_stylebox_override("panel", hp_st)
	top_bar.add_child(hp_pill)

	_hp_label = Label.new()
	_hp_label.text = "生命 80 / 80"
	_hp_label.add_theme_font_size_override("font_size", 15)
	_hp_label.add_theme_color_override("font_color", Color("#fecaca"))
	hp_pill.add_child(_hp_label)

	_progress_label = Label.new()
	_progress_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_label.add_theme_font_size_override("font_size", 15)
	_progress_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	top_bar.add_child(_progress_label)

	_deck_btn = _make_btn("当前卡组", Vector2(126, 36), Color("#1e3450"), Color("#60a5fa"))
	_deck_btn.pressed.connect(_open_deck_modal)
	top_bar.add_child(_deck_btn)

	_back_btn = _make_btn("重新选牌", Vector2(110, 36), Color("#3b1d28"), Color("#f87171"))
	_back_btn.pressed.connect(func() -> void:
		if _peek_mode:
			close_peek_requested.emit()
		else:
			return_to_draft_requested.emit()
	)
	top_bar.add_child(_back_btn)

	_fullscreen_btn = _make_btn("全屏", Vector2(88, 36), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	top_bar.add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)

	# 3. 中央横屏单线地图舞台（底层绘制连线，上层排布 5 个大号怪物节点）
	var map_stage := Control.new()
	map_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(map_stage)

	_path_canvas = _LinearMapCanvas.new()
	_path_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_path_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_stage.add_child(_path_canvas)

	var nodes_center := CenterContainer.new()
	nodes_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map_stage.add_child(nodes_center)

	_nodes_hbox = HBoxContainer.new()
	_nodes_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_nodes_hbox.add_theme_constant_override("separation", 22)
	nodes_center.add_child(_nodes_hbox)

	# 4. 底部操作指引与大号开战按钮
	var bottom_bar := HBoxContainer.new()
	bottom_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom_bar.add_theme_constant_override("separation", 16)
	root_vbox.add_child(bottom_bar)

	_action_hint_label = Label.new()
	_action_hint_label.add_theme_font_size_override("font_size", 16)
	_action_hint_label.add_theme_color_override("font_color", Color("#fde68a"))
	_action_hint_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_action_hint_label.add_theme_constant_override("outline_size", 3)
	bottom_bar.add_child(_action_hint_label)

	_enter_btn = _make_btn("迎战当前关卡 →", Vector2(260, 48), Color("#15803d"), Color("#86efac"))
	_enter_btn.add_theme_font_size_override("font_size", 18)
	_enter_btn.pressed.connect(func() -> void:
		if _peek_mode:
			close_peek_requested.emit()
		else:
			enter_stage_requested.emit(_current_stage_index)
	)
	bottom_bar.add_child(_enter_btn)

	# 5. 全屏无大框「当前卡组查看」覆盖层（学《杀戮尖塔》直接铺满暗幕）
	_deck_overlay = ColorRect.new()
	_deck_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_deck_overlay.color = Color(0.03, 0.05, 0.09, 0.90)
	_deck_overlay.visible = false
	_deck_overlay.z_index = 40
	add_child(_deck_overlay)

	var dm := MarginContainer.new()
	dm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dm.add_theme_constant_override("margin_left", 24)
	dm.add_theme_constant_override("margin_right", 24)
	dm.add_theme_constant_override("margin_top", 16)
	dm.add_theme_constant_override("margin_bottom", 16)
	_deck_overlay.add_child(dm)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 10)
	dm.add_child(dv)

	var dh := HBoxContainer.new()
	dv.add_child(dh)

	_deck_modal_title = Label.new()
	_deck_modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_deck_modal_title.add_theme_font_size_override("font_size", 22)
	_deck_modal_title.add_theme_color_override("font_color", Color("#fef3c7"))
	dh.add_child(_deck_modal_title)

	var close_deck_btn := _make_btn("返回地图", Vector2(118, 38), Color("#475569"), Color("#cbd5e1"))
	close_deck_btn.pressed.connect(func() -> void: _deck_overlay.visible = false)
	dh.add_child(close_deck_btn)

	var dscroll := TouchScrollContainer.new()
	dscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dv.add_child(dscroll)

	_deck_grid = GridContainer.new()
	_deck_grid.columns = 6
	_deck_grid.add_theme_constant_override("h_separation", 8)
	_deck_grid.add_theme_constant_override("v_separation", 10)
	_deck_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dscroll.add_child(_deck_grid)


func _rebuild_map() -> void:
	for child in _nodes_hbox.get_children():
		child.queue_free()
	_node_cards.clear()
	_active_node_panel = null

	var encs: Array[Dictionary] = _enemy_db.get_encounters() if _enemy_db != null else []
	var total: int = encs.size()
	var dcfg: Dictionary = _enemy_db.get_difficulty_config(_difficulty_level) if _enemy_db != null else {}
	var dname: String = str(dcfg.get("name", "标准"))

	_title_label.text = "尖塔路线图（单线征程）"
	if _hp_label != null:
		_hp_label.text = "生命 %d / %d" % [_player_hp, _player_max_hp]
	_progress_label.text = "【%s】  |  难度 %d级·%s  |  进度 %d / %d 关" % [_hero_title, _difficulty_level, dname, _cleared_count, total]
	_deck_btn.text = "当前卡组 (%d)" % _deck_ids.size()
	_back_btn.text = "返回战斗" if _peek_mode else "重新选牌"

	for idx in range(total):
		var enc: Dictionary = encs[idx]
		var is_cleared: bool = (idx < _cleared_count)
		var is_current: bool = (idx == _current_stage_index and not is_cleared)
		var is_locked: bool = (idx > _current_stage_index)
		var node_card: Control = _build_stage_node(idx, enc, is_cleared, is_current, is_locked)
		_nodes_hbox.add_child(node_card)
		_node_cards.append(node_card)

	if _peek_mode:
		_action_hint_label.text = "战斗中查看路线图：当前正在挑战第 %d / %d 关" % [_current_stage_index + 1, total]
		_enter_btn.text = "返回当前战斗"
	elif _current_stage_index < total:
		var cur_title: String = str(encs[_current_stage_index].get("title", "第 %d 关" % (_current_stage_index + 1)))
		_action_hint_label.text = "点击高亮节点或下方按钮，进入下一场战斗"
		_enter_btn.text = "迎战 %s →" % cur_title
	else:
		_action_hint_label.text = "你已击败全部 5 关尖塔守卫！"
		_enter_btn.text = "返回选牌开启新征程"

	call_deferred("_sync_path_canvas")


func _sync_path_canvas() -> void:
	if _path_canvas == null or not is_instance_valid(_path_canvas):
		return
	var centers: Array[Vector2] = []
	var canvas_origin: Vector2 = _path_canvas.get_global_rect().position
	for nc in _node_cards:
		if is_instance_valid(nc):
			var r: Rect2 = nc.get_global_rect()
			centers.append(r.position + r.size * 0.5 - canvas_origin)
	_path_canvas.set_path_data(centers, _cleared_count, _current_stage_index)


func _build_stage_node(idx: int, enc: Dictionary, is_cleared: bool, is_current: bool, is_locked: bool) -> Control:
	var tier: String = str(enc.get("tier", "normal"))
	var tier_cn: String = "终极 BOSS" if tier == "boss" else ("精英战" if tier == "elite" else "普通战")
	var tier_col: Color = Color("#f43f5e") if tier == "boss" else (Color("#f59e0b") if tier == "elite" else Color("#38bdf8"))

	# 上下轻微波浪错落，让单线地图更有爬塔路线感
	var holder := VBoxContainer.new()
	holder.alignment = BoxContainer.ALIGNMENT_CENTER
	var offset_top: int = 0 if (idx % 2 == 0) else 34
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, offset_top)
	holder.add_child(spacer)

	var panel := PanelContainer.new()
	var card_w: float = 212.0 if is_current else 192.0
	var card_h: float = 304.0 if is_current else 274.0
	panel.custom_minimum_size = Vector2(card_w, card_h)
	var style := StyleBoxFlat.new()
	if is_current:
		style.bg_color = Color(0.12, 0.17, 0.27, 0.96)
		style.border_color = Color("#facc15")
		style.set_border_width_all(4)
		style.shadow_color = Color(1.0, 0.84, 0.18, 0.70)
		style.shadow_size = 18
		_active_node_panel = panel
	elif is_cleared:
		style.bg_color = Color(0.08, 0.16, 0.14, 0.88)
		style.border_color = Color("#22c55e")
		style.set_border_width_all(2)
	else:
		style.bg_color = Color(0.08, 0.10, 0.16, 0.84)
		style.border_color = tier_col.darkened(0.45)
		style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	holder.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	# 顶部关卡序号 + 类型标签
	var head_row := HBoxContainer.new()
	head_row.alignment = BoxContainer.ALIGNMENT_CENTER
	head_row.add_theme_constant_override("separation", 6)
	vbox.add_child(head_row)

	var stage_lbl := Label.new()
	stage_lbl.text = "第 %d 关" % (idx + 1)
	stage_lbl.add_theme_font_size_override("font_size", 13)
	stage_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	head_row.add_child(stage_lbl)

	var tier_lbl := Label.new()
	tier_lbl.text = "[%s]" % tier_cn
	tier_lbl.add_theme_font_size_override("font_size", 13)
	tier_lbl.add_theme_color_override("font_color", tier_col)
	head_row.add_child(tier_lbl)

	# 怪物立绘预览
	var art_box := Control.new()
	art_box.custom_minimum_size = Vector2(0, 118 if is_current else 102)
	art_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(art_box)

	var enemy_ids: Array[String] = _enemy_db.get_encounter_enemy_ids(idx) if _enemy_db != null else []
	if not enemy_ids.is_empty():
		var e_def: Dictionary = _enemy_db.get_enemy(enemy_ids[0])
		var ppath: String = str(e_def.get("portrait_path", ""))
		if not ppath.is_empty() and ResourceLoader.exists(ppath):
			var tex := TextureRect.new()
			tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tex.texture = load(ppath)
			tex.modulate = Color(0.58, 0.72, 0.62, 0.68) if is_cleared else (Color(0.62, 0.66, 0.74, 0.78) if is_locked else Color.WHITE)
			art_box.add_child(tex)

	# 怪物名
	var raw_title: String = str(enc.get("title", "第 %d 关" % (idx + 1)))
	var short_name: String = raw_title
	if raw_title.contains("·"):
		short_name = raw_title.split("·", false, 1)[1].strip_edges()
	var name_lbl := Label.new()
	name_lbl.text = short_name
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.add_theme_font_size_override("font_size", 17 if is_current else 15)
	name_lbl.add_theme_color_override("font_color", Color("#fef3c7") if is_current else (Color("#86efac") if is_cleared else Color("#cbd5e1")))
	vbox.add_child(name_lbl)

	# 简短机制提示
	var sub_lbl := Label.new()
	sub_lbl.text = str(enc.get("subtitle", ""))
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sub_lbl.add_theme_font_size_override("font_size", 11)
	sub_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	vbox.add_child(sub_lbl)

	# 底部状态徽章或开战按钮
	if is_cleared:
		var done_lbl := Label.new()
		done_lbl.text = "已击败"
		done_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		done_lbl.add_theme_font_size_override("font_size", 15)
		done_lbl.add_theme_color_override("font_color", Color("#4dff79"))
		vbox.add_child(done_lbl)
	elif is_current and not _peek_mode:
		var fight_btn := _make_btn("点击迎战", Vector2(0, 36), Color("#b45309"), Color("#fde047"))
		fight_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fight_btn.add_theme_font_size_override("font_size", 15)
		var captured_idx: int = idx
		fight_btn.pressed.connect(func() -> void: enter_stage_requested.emit(captured_idx))
		vbox.add_child(fight_btn)

		# 整个高亮节点卡片都可直接点击开战，手感与《杀戮尖塔》地图点击节点一致
		panel.mouse_filter = Control.MOUSE_FILTER_STOP
		panel.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb: InputEventMouseButton = ev
				if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
					enter_stage_requested.emit(captured_idx)
		)
	elif is_current and _peek_mode:
		var here_lbl := Label.new()
		here_lbl.text = "当前战斗中"
		here_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		here_lbl.add_theme_font_size_override("font_size", 14)
		here_lbl.add_theme_color_override("font_color", Color("#fde047"))
		vbox.add_child(here_lbl)
	else:
		var lock_lbl := Label.new()
		lock_lbl.text = "待解锁"
		lock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lock_lbl.add_theme_font_size_override("font_size", 13)
		lock_lbl.add_theme_color_override("font_color", Color("#64748b"))
		vbox.add_child(lock_lbl)

	return holder


func _open_deck_modal() -> void:
	_deck_overlay.visible = true
	_deck_modal_title.text = "当前卡组总览（共 %d 张）" % _deck_ids.size()
	for child in _deck_grid.get_children():
		child.queue_free()

	var vp_w: float = get_viewport_rect().size.x
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_deck_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.98, 1.32)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 16.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)

	for raw_eid in _deck_ids:
		var is_upg: bool = raw_eid.ends_with("+")
		var cid: String = raw_eid.substr(0, raw_eid.length() - 1) if is_upg else raw_eid
		var def: CardDefinition = _card_db.get_card(cid)
		if def == null:
			continue
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_deck_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.enable_hover_zoom = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 10.0)
		var cost_show: int = def.get_cost(is_upg)
		var desc_show: String = DamageCalculator.format_card_description(def, null, null, null, null, is_upg)
		cv.setup(def, _card_db, desc_show, -1, cost_show, def.name + ("+" if is_upg else ""), is_upg, is_upg and cost_show < def.cost)
		slot.add_child(cv)


func _on_fullscreen_pressed() -> void:
	if OS.has_feature("web"):
		call_deferred("_refresh_fullscreen_btn_text")
		return
	FullscreenHelper.toggle_fullscreen()
	call_deferred("_refresh_fullscreen_btn_text")


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = "退出全屏" if FullscreenHelper.is_fullscreen() else "全屏"
	var has_modal: bool = (_deck_overlay != null and _deck_overlay.visible)
	FullscreenHelper.sync_web_button_hotspot("map", _fullscreen_btn, visible and not has_modal)


func _make_btn(text_str: String, min_sz: Vector2, bg_col: Color, border_col: Color) -> Button:
	var btn := Button.new()
	btn.text = text_str
	btn.custom_minimum_size = min_sz
	var st := StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = border_col
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 4
	st.content_margin_bottom = 4
	btn.add_theme_stylebox_override("normal", st)
	var st_h := st.duplicate() as StyleBoxFlat
	st_h.bg_color = bg_col.lightened(0.14)
	btn.add_theme_stylebox_override("hover", st_h)
	btn.add_theme_stylebox_override("pressed", st_h)
	btn.add_theme_color_override("font_color", Color("#ffffff"))
	btn.add_theme_font_size_override("font_size", 14)
	return btn


class _LinearMapCanvas extends Control:
	## 底层单线路径绘制器：已通关区段绘制炽金实线，未通关区段绘制虚线星轨，清晰指示单线爬塔路线
	var _pts: Array[Vector2] = []
	var _cleared: int = 0
	var _current: int = 0

	func set_path_data(points: Array[Vector2], cleared: int, current: int) -> void:
		_pts = points
		_cleared = cleared
		_current = current
		queue_redraw()

	func _draw() -> void:
		if _pts.size() < 2:
			return
		for i in range(_pts.size() - 1):
			var a: Vector2 = _pts[i]
			var b: Vector2 = _pts[i + 1]
			var is_done_seg: bool = (i < _cleared)
			if is_done_seg:
				draw_line(a, b, Color(0.98, 0.80, 0.22, 0.35), 14.0, true)
				draw_line(a, b, Color("#facc15"), 5.0, true)
			else:
				var dist: float = a.distance_to(b)
				var steps: int = maxi(4, int(dist / 16.0))
				for s in range(0, steps, 2):
					var t0: float = float(s) / float(steps)
					var t1: float = minf(1.0, float(s + 1) / float(steps))
					draw_line(a.lerp(b, t0), a.lerp(b, t1), Color(0.58, 0.67, 0.80, 0.55), 4.0, true)
