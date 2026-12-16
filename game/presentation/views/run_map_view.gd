class_name RunMapView
extends Control

## Phase 5.5 极简原版《杀戮尖塔》风纯图标爬塔地图：
## - 彻底移除节点卡片框与怪物名称/层数等全部冗余文字；
## - 每个节点仅以纯手绘矢量图标区分：普通怪（骷髅）/ 精英怪（双角恶魔头骨）/ 守关BOSS（大号巨兽徽记）/ 火堆（营火）/ 商店（钱袋）/ 宝箱；
## - 单击当前高亮可选图标直接进入节点，彻底删除底部文字说明条，把整个屏幕还给路线图。
signal enter_stage_requested(node_index: int)
signal enter_graph_node_requested(node_id: int)
signal switch_act1_variant_requested(act_id: String)
signal growth_option_chosen(option: Dictionary, is_boss_transition: bool)
signal treasure_resolved(gold_gain: int, heal_amount: int, max_hp_bonus: int, picked_card_id: String)
signal treasure_relic_chosen(gold_gain: int, picked_relic: Dictionary)
signal reenter_last_room_requested()
signal return_to_draft_requested()
signal close_peek_requested()

const NODE_SIZE: float = 64.0
const BOSS_SIZE: float = 118.0
const FLOOR_STEP: float = 106.0
const MAP_PAD_TOP: float = 76.0
const MAP_PAD_BOTTOM: float = 96.0

enum DrawTool { NONE, PEN, ERASER }

const PEN_COLORS: Array[Color] = [
	Color("#ef4444"), # 朱砂红（经典《杀戮尖塔 2》默认规划笔色）
	Color("#facc15"), # 鎏金黄（备选/精英路线）
	Color("#38bdf8")  # 天青蓝（安全火堆/商店路线）
]
const PEN_COLOR_NAMES: Array[String] = ["朱砂红", "鎏金黄", "天青蓝"]

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _synergy_svc: CardSynergyService = null
var _relic_db: RelicDatabase = null
var _treasure_rolled_relic: Dictionary = {}
var _active_role_id: String = ""
var _allowed_card_pools: Array[String] = CardSynergyService.STANDARD_ALLOWED_POOLS.duplicate()

var _graph: Dictionary = {}
var _visited_ids: Array[int] = []
var _last_cleared_id: int = -1
var _reenterable_node_id: int = -1
var _reenterable_kind: String = ""
var _available_ids: Array[int] = []
var _ai_recommended_path: Array[int] = []
var _selected_node_id: int = -1
var _run_bonuses: Dictionary = {}

var _deck_ids: Array[String] = []
var _hero_title: String = "无名旅者"
var _difficulty_level: int = 3
var _peek_mode: bool = false
var _player_hp: int = 80
var _player_max_hp: int = 80
var _player_gold: int = RunMapService.STARTING_GOLD
var _is_run_victory: bool = false

var _title_label: Label = null
var _act_switch_btn: Button = null
var _hp_label: Label = null
var _gold_label: Label = null
var _relics_bar: HBoxContainer = null
var _relic_toast_panel: PanelContainer = null
var _relic_toast_label: Label = null
var _relic_toast_tween: Tween = null
var _reenter_room_btn: Button = null
var _deck_btn: Button = null
var _back_btn: Button = null
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0
var _pulse_t: float = 0.0
var _pulse_accum: float = 0.0

var _map_scroll: TouchScrollContainer = null
var _map_content: Control = null
var _branch_canvas: _BranchMapCanvas = null
var _nodes_layer: Control = null
var _doodle_canvas: _MapDoodleCanvas = null
var _enter_btn: Button = null
var _active_node_panel: Control = null
var _node_glyphs_by_id: Dictionary = {}
var _node_centers_by_id: Dictionary = {}
var _node_cards: Array[Control] = []

# 《杀戮尖塔 2》风格地图画笔与橡皮擦规划工具条
var _active_tool: int = DrawTool.NONE
var _pen_color_idx: int = 0
var _active_graph_sig: String = ""
var _doodle_strokes_by_sig: Dictionary = {} # graph_sig -> Array[Dictionary]
var _tool_dock: PanelContainer = null
var _pen_btn: _MapToolButton = null
var _eraser_btn: _MapToolButton = null
var _undo_btn: _MapToolButton = null
var _clear_btn: _MapToolButton = null
var _color_palette_panel: PanelContainer = null
var _color_swatch_btns: Array[_ColorSwatchButton] = []
var _draw_mode_banner: PanelContainer = null
var _draw_mode_label: Label = null

# 全屏覆盖层：卡组查看 / Boss 过幕成长三选一 / 奇遇宝箱
var _deck_overlay: ColorRect = null
var _deck_grid: GridContainer = null
var _deck_modal_title: Label = null

var _growth_overlay: ColorRect = null
var _growth_title: Label = null
var _growth_subtitle: Label = null
var _growth_cards_box: HBoxContainer = null
var _growth_confirm_btn: Button = null
var _growth_option_panels: Array[PanelContainer] = []
var _growth_options_cache: Array[Dictionary] = []
var _growth_selected_idx: int = -1
var _growth_is_boss: bool = false

var _treasure_overlay: ColorRect = null
var _treasure_subtitle: Label = null
var _treasure_body: VBoxContainer = null
var _treasure_gold_bonus: int = 55
var _treasure_picked_entry: String = ""
var _treasure_card_views: Array[CardView] = []
var _treasure_choice_panels: Array[PanelContainer] = []
var _treasure_selected_choice: int = -1
var _treasure_seed_cache: int = 0
var _treasure_in_picker: bool = false
var _treasure_skip_btn: Button = null
var _treasure_confirm_btn: Button = null

# 神秘事件专属：全屏玩家选牌网格层 + 实体卡牌变化/战利品结果对照展示层
var _event_picker_overlay: ColorRect = null
var _event_picker_title: Label = null
var _event_picker_subtitle: Label = null
var _event_picker_grid: GridContainer = null
var _event_picker_confirm_btn: Button = null
var _event_picker_selected_idx: int = -1
var _event_picker_card_views: Dictionary = {} # deck_idx -> CardView
var _event_picker_confirm_cb: Callable = Callable()
var _event_picker_cancel_cb: Callable = Callable()

var _event_result_overlay: ColorRect = null
var _event_result_title: Label = null
var _event_result_summary: Label = null
var _event_result_body: HBoxContainer = null
var _event_result_continue_cb: Callable = Callable()


func setup(card_db: CardDatabase, enemy_db: EnemyDatabase, synergy_svc: CardSynergyService = null) -> void:
	_card_db = card_db
	_enemy_db = enemy_db
	_synergy_svc = synergy_svc
	_build_ui()


func show_branch_map(
		graph: Dictionary,
		visited_ids: Array[int],
		last_cleared_id: int,
		deck_ids: Array[String],
		hero_title: String,
		difficulty_level: int,
		player_hp: int,
		player_max_hp: int,
		player_gold: int,
		run_bonuses: Dictionary,
		peek_mode: bool = false,
		is_run_victory: bool = false,
		reenterable_node_id: int = -1,
		reenterable_kind: String = ""
	) -> void:
	_graph = graph.duplicate(true)
	_visited_ids = visited_ids.duplicate()
	_last_cleared_id = last_cleared_id
	_reenterable_node_id = reenterable_node_id if (not peek_mode and not is_run_victory) else -1
	_reenterable_kind = reenterable_kind if _reenterable_node_id >= 0 else ""
	_available_ids = [] if is_run_victory else RunMapService.get_available_next_node_ids(_graph, _last_cleared_id)
	_selected_node_id = _available_ids[0] if not _available_ids.is_empty() else -1
	_deck_ids = deck_ids.duplicate()
	_hero_title = hero_title
	_difficulty_level = clampi(difficulty_level, 1, 5)
	_player_max_hp = maxi(1, player_max_hp)
	_player_hp = clampi(player_hp, 0, _player_max_hp)
	_player_gold = maxi(0, player_gold)
	_run_bonuses = run_bonuses.duplicate(true)
	_peek_mode = peek_mode
	_is_run_victory = is_run_victory
	_deck_overlay.visible = false
	_growth_overlay.visible = false
	_treasure_overlay.visible = false
	if _event_picker_overlay != null:
		_event_picker_overlay.visible = false
	if _event_result_overlay != null:
		_event_result_overlay.visible = false
	set_draw_tool(DrawTool.NONE)
	_sync_doodle_for_graph(_graph)
	_rebuild_branch_map()
	_refresh_fullscreen_btn_text()


func show_map(
		deck_ids: Array[String],
		hero_title: String,
		difficulty_level: int,
		current_node_index: int,
		cleared_count: int,
		peek_mode: bool = false,
		player_hp: int = 80,
		player_max_hp: int = 80,
		player_gold: int = RunMapService.STARTING_GOLD,
		nodes: Array[Dictionary] = []
	) -> void:
	var src_nodes: Array[Dictionary] = nodes if not nodes.is_empty() else RunMapService.build_linear_nodes(_enemy_db)
	var compat_nodes: Array[Dictionary] = []
	var visited: Array[int] = []
	for i in range(src_nodes.size()):
		var n: Dictionary = (src_nodes[i] as Dictionary).duplicate(true)
		n["id"] = i
		n["col"] = i
		n["row"] = 0
		n["row_count"] = 1
		n["next_ids"] = [i + 1] if i + 1 < src_nodes.size() else []
		compat_nodes.append(n)
		if i < cleared_count:
			visited.append(i)
	var compat_graph: Dictionary = {
		"act_id": "overgrowth",
		"act_num": 1,
		"act_info": {"id": "overgrowth", "act_num": 1, "name": "密林废墟", "theme_color": "#eab308"},
		"cols": compat_nodes.size(),
		"nodes": compat_nodes,
		"start_ids": [0] if not compat_nodes.is_empty() else [],
		"boss_node_id": maxi(0, compat_nodes.size() - 1)
	}
	var last_id: int = current_node_index - 1
	show_branch_map(compat_graph, visited, last_id, deck_ids, hero_title, difficulty_level, player_hp, player_max_hp, player_gold, {}, peek_mode, current_node_index >= compat_nodes.size())


func open_growth_choice_overlay(title: String, subtitle: String, options: Array[Dictionary], is_boss_transition: bool) -> void:
	_growth_is_boss = is_boss_transition
	_growth_title.text = title
	_growth_subtitle.text = subtitle
	_growth_options_cache.clear()
	_growth_option_panels.clear()
	_growth_selected_idx = -1
	for c in _growth_cards_box.get_children():
		c.queue_free()

	for i in range(options.size()):
		var opt_copy: Dictionary = options[i].duplicate(true)
		_growth_options_cache.append(opt_copy)
		var accent: Color = Color(str(opt_copy.get("color", "#facc15")))
		var relic_opt: Variant = opt_copy.get("relic", null)
		var ai_tag: String = str(opt_copy.get("ai_badge", ""))
		var card_title: String = str(opt_copy.get("title", "祝福"))
		if not ai_tag.is_empty():
			card_title = "%s\n%s" % [ai_tag, card_title]
		var card := _make_selectable_choice_tile(
			card_title,
			str(opt_copy.get("desc", "")),
			accent,
			Vector2(296, 236) if (relic_opt is Dictionary) else Vector2(276, 196),
			func() -> void: _select_growth_option(i),
			relic_opt as Dictionary if (relic_opt is Dictionary) else {}
		)
		_growth_cards_box.add_child(card)
		_growth_option_panels.append(card)

	if _growth_confirm_btn != null:
		_growth_confirm_btn.disabled = true
	_growth_overlay.visible = true


func _select_growth_option(idx: int) -> void:
	if idx < 0 or idx >= _growth_options_cache.size():
		return
	_growth_selected_idx = idx
	for i in range(_growth_option_panels.size()):
		var p: PanelContainer = _growth_option_panels[i]
		var accent := Color(str(_growth_options_cache[i].get("color", "#facc15")))
		var is_sel: bool = (i == idx)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.11, 0.16, 0.24, 0.96) if is_sel else Color(0.06, 0.08, 0.13, 0.84)
		st.border_color = Color("#fde047") if is_sel else accent.darkened(0.25)
		st.set_border_width_all(3 if is_sel else 2)
		st.set_corner_radius_all(12)
		p.add_theme_stylebox_override("panel", st)
		p.modulate = Color.WHITE if is_sel else Color(0.74, 0.76, 0.82, 1.0)
	if _growth_confirm_btn != null:
		_growth_confirm_btn.disabled = false


func open_treasure_overlay(gold_bonus: int, seed_value: int) -> void:
	_treasure_gold_bonus = gold_bonus
	_treasure_seed_cache = seed_value
	_treasure_in_picker = false
	_treasure_selected_choice = -1
	_treasure_choice_panels.clear()
	_treasure_rolled_relic = {}
	if _relic_db != null and _relic_db.get_sts2_relic_count() > 0:
		var owned_ids: Array[String] = []
		var raw_r: Variant = _run_bonuses.get("relics", [])
		if raw_r is Array:
			for rr in (raw_r as Array):
				if rr is Dictionary:
					owned_ids.append(str((rr as Dictionary).get("id", "")))
		var tr_rng := SeededRNG.new(seed_value * 17 + 13)
		_treasure_rolled_relic = _relic_db.roll_treasure_relic(tr_rng, owned_ids, _deck_ids, _card_db)
	_treasure_subtitle.text = "+%dG · 泉水奇遇（选牌同精英蓝金与升级概率）" % gold_bonus
	for c in _treasure_body.get_children():
		c.queue_free()

	var choices_row := HBoxContainer.new()
	choices_row.alignment = BoxContainer.ALIGNMENT_CENTER
	choices_row.add_theme_constant_override("separation", 20)
	_treasure_body.add_child(choices_row)

	var opt1 := _make_selectable_choice_tile(
		"遗迹秘匣",
		"精英级 5 选 1\n高概率蓝/金卡与升级+",
		Color("#38bdf8"),
		Vector2(262, 200),
		func() -> void: _select_treasure_choice(0)
	)
	choices_row.add_child(opt1)
	_treasure_choice_panels.append(opt1)

	if not _treasure_rolled_relic.is_empty():
		var r_rar: String = str(_treasure_rolled_relic.get("rarity", "common"))
		var r_col: Color = RelicDatabase.get_rarity_color(r_rar)
		var opt_rel := _make_selectable_choice_tile(
			str(_treasure_rolled_relic.get("name", "远古宝物")),
			"[%s]\n%s" % [RelicDatabase.get_rarity_label(r_rar), str(_treasure_rolled_relic.get("description", ""))],
			r_col,
			Vector2(278, 200),
			func() -> void: _select_treasure_choice(2),
			_treasure_rolled_relic
		)
		choices_row.add_child(opt_rel)
		_treasure_choice_panels.append(opt_rel)

	var opt2 := _make_selectable_choice_tile(
		"生命泉水",
		"最大生命 +6 · 回复 22",
		Color("#4ade80"),
		Vector2(252, 200),
		func() -> void: _select_treasure_choice(1)
	)
	choices_row.add_child(opt2)
	_treasure_choice_panels.append(opt2)

	if _treasure_skip_btn != null:
		_treasure_skip_btn.visible = false
	if _treasure_confirm_btn != null:
		_treasure_confirm_btn.visible = true
		_treasure_confirm_btn.disabled = true
	_treasure_overlay.visible = true


func _select_treasure_choice(idx: int) -> void:
	_treasure_selected_choice = idx
	# 面板顺序：[0]=秘匣, [1]=宝物(若有), [最后]=泉水
	var panel_choice_ids: Array[int] = []
	var panel_accents: Array[Color] = []
	if not _treasure_rolled_relic.is_empty():
		panel_choice_ids = [0, 2, 1]
		panel_accents = [Color("#38bdf8"), RelicDatabase.get_rarity_color(str(_treasure_rolled_relic.get("rarity", "common"))), Color("#4ade80")]
	else:
		panel_choice_ids = [0, 1]
		panel_accents = [Color("#38bdf8"), Color("#4ade80")]
	for i in range(_treasure_choice_panels.size()):
		var p: PanelContainer = _treasure_choice_panels[i]
		var cid: int = panel_choice_ids[i] if i < panel_choice_ids.size() else i
		var is_sel: bool = (cid == idx)
		var acc: Color = panel_accents[i] if i < panel_accents.size() else Color("#38bdf8")
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.11, 0.16, 0.24, 0.96) if is_sel else Color(0.06, 0.08, 0.13, 0.84)
		st.border_color = Color("#fde047") if is_sel else acc.darkened(0.25)
		st.set_border_width_all(3 if is_sel else 2)
		st.set_corner_radius_all(12)
		p.add_theme_stylebox_override("panel", st)
		p.modulate = Color.WHITE if is_sel else Color(0.74, 0.76, 0.82, 1.0)
	if _treasure_confirm_btn != null:
		_treasure_confirm_btn.disabled = false


func _show_treasure_card_picker(seed_value: int) -> void:
	for c in _treasure_body.get_children():
		c.queue_free()
	_treasure_in_picker = true
	_treasure_subtitle.text = "泉水秘匣（同精英高蓝/金与升级+概率 · 5 选 1）"
	_treasure_picked_entry = ""
	_treasure_card_views.clear()

	var rng := SeededRNG.new(seed_value)
	var rolled: Array[Dictionary] = CardRewardService.roll_reward_cards(_card_db, rng, 2, _difficulty_level, 5, _deck_ids, _synergy_svc, _active_role_id, true, false, _allowed_card_pools, "treasure")
	var owned_relics: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
	for ritem in rolled:
		var rdef: CardDefinition = ritem.get("def", null)
		if rdef != null and rdef.has_upgrade() and RelicEffectEngine.should_auto_upgrade_card(owned_relics, rdef):
			ritem["upgraded"] = true
			ritem["entry_id"] = CardSynergyService.strip_upgrade_suffix(rdef.id) + "+"
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	_treasure_body.add_child(row)

	var t_scale: float = 1.10
	var t_slot_w: float = ceil(CardView.DEFAULT_SIZE.x * t_scale + 14.0)
	var t_slot_h: float = ceil(CardView.DEFAULT_SIZE.y * t_scale + 26.0)
	var t_base_pos := Vector2((t_slot_w - CardView.DEFAULT_SIZE.x) * 0.5, (t_slot_h - CardView.DEFAULT_SIZE.y) * 0.5)
	for i in range(rolled.size()):
		var item: Dictionary = rolled[i]
		var def: CardDefinition = item["def"]
		var is_upg: bool = bool(item.get("upgraded", false))
		var entry_id: String = str(item.get("entry_id", def.id))
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(t_slot_w, t_slot_h)
		holder.size = Vector2(t_slot_w, t_slot_h)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(holder)

		var cv := CardView.new()
		cv.enable_hover_zoom = false
		cv.show_keyword_tooltip_on_select = true
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = CardView.DEFAULT_SIZE * 0.5
		cv.scale = Vector2(t_scale, t_scale)
		cv.position = t_base_pos
		cv.setup_static(def, is_upg)
		cv.set_synergy_rank_badge(int(item.get("synergy_rank", 0)))
		var cap_i: int = i
		var cap_entry: String = entry_id
		cv.card_clicked.connect(func(_v: Variant) -> void:
			_treasure_picked_entry = cap_entry
			for j in range(_treasure_card_views.size()):
				var cview: CardView = _treasure_card_views[j]
				if is_instance_valid(cview):
					var sel: bool = (j == cap_i)
					cview.set_card_state(sel, true)
					cview.z_index = 20 if sel else 1
					cview.scale = Vector2(1.24, 1.24) if sel else Vector2(1.04, 1.04)
					cview.position = t_base_pos + (Vector2(0.0, -20.0) if sel else Vector2(0.0, 6.0))
					cview.modulate = Color.WHITE if sel else Color(0.76, 0.78, 0.84, 1.0)
			if _treasure_confirm_btn != null:
				_treasure_confirm_btn.disabled = false
		)
		holder.add_child(cv)
		_treasure_card_views.append(cv)

	if _treasure_skip_btn != null:
		_treasure_skip_btn.visible = true
	if _treasure_confirm_btn != null:
		_treasure_confirm_btn.visible = true
		_treasure_confirm_btn.disabled = true


func _on_treasure_confirm_pressed() -> void:
	if _treasure_in_picker:
		if _treasure_picked_entry.is_empty():
			return
		_treasure_overlay.visible = false
		treasure_resolved.emit(_treasure_gold_bonus, 0, 0, _treasure_picked_entry)
	else:
		if _treasure_selected_choice == 0:
			_show_treasure_card_picker(_treasure_seed_cache)
		elif _treasure_selected_choice == 1:
			_treasure_overlay.visible = false
			treasure_resolved.emit(_treasure_gold_bonus, 22, 6, "")
		elif _treasure_selected_choice == 2 and not _treasure_rolled_relic.is_empty():
			_treasure_overlay.visible = false
			treasure_relic_chosen.emit(_treasure_gold_bonus, _treasure_rolled_relic.duplicate(true))


func _make_selectable_choice_tile(title: String, desc: String, accent: Color, min_sz: Vector2, on_select: Callable, relic_data: Dictionary = {}) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = min_sz
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.07, 0.10, 0.16, 0.90)
	st.border_color = accent.darkened(0.20)
	st.set_border_width_all(2)
	st.set_corner_radius_all(12)
	card.add_theme_stylebox_override("panel", st)

	var wrap := Control.new()
	wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.add_child(wrap)

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 16)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_top", 14)
	m.add_theme_constant_override("margin_bottom", 14)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(m)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(vb)

	if not relic_data.is_empty():
		var badge_center := CenterContainer.new()
		badge_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rw := RelicBadgeWidget.new(relic_data)
		rw.custom_minimum_size = Vector2(46, 46)
		rw.size = Vector2(46, 46)
		rw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_center.add_child(rw)
		vb.add_child(badge_center)

	var tl := Label.new()
	tl.text = title
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 20 if not relic_data.is_empty() else 22)
	tl.add_theme_color_override("font_color", accent.lightened(0.20))
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(tl)

	var dl := Label.new()
	dl.text = desc
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dl.add_theme_font_size_override("font_size", 13 if not relic_data.is_empty() else 15)
	dl.add_theme_color_override("font_color", Color("#e2e8f0"))
	dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(dl)

	var hit := Button.new()
	hit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hit.flat = true
	hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty_st := StyleBoxEmpty.new()
	hit.add_theme_stylebox_override("normal", empty_st)
	hit.add_theme_stylebox_override("hover", empty_st)
	hit.add_theme_stylebox_override("pressed", empty_st)
	hit.add_theme_stylebox_override("focus", empty_st)
	hit.pressed.connect(on_select)
	wrap.add_child(hit)
	return card


func set_allowed_card_pools(pools: Array[String]) -> void:
	_allowed_card_pools = pools.duplicate()


func set_synergy_service(synergy_svc: CardSynergyService) -> void:
	_synergy_svc = synergy_svc


func set_relic_database(relic_db: RelicDatabase) -> void:
	_relic_db = relic_db


func should_enable_fullscreen_hotspot() -> bool:
	if not visible:
		return false
	var has_full_modal: bool = (_deck_overlay != null and _deck_overlay.visible) or (_growth_overlay != null and _growth_overlay.visible) or (_treasure_overlay != null and _treasure_overlay.visible) or (_event_picker_overlay != null and _event_picker_overlay.visible) or (_event_result_overlay != null and _event_result_overlay.visible)
	return not has_full_modal


func _process(delta: float) -> void:
	FullscreenHelper.sync_web_button_hotspot("map", _fullscreen_btn, should_enable_fullscreen_hotspot())
	if not visible:
		return

	_fs_poll_accum += delta
	if _fs_poll_accum >= 0.20:
		_fs_poll_accum = 0.0
		_refresh_fullscreen_btn_text()

	if not _peek_mode and not _available_ids.is_empty():
		_pulse_t += delta * 4.2
		_pulse_accum += delta
		if _pulse_accum >= 0.05:
			_pulse_accum = 0.0
			var glow: float = 0.5 + 0.5 * sin(_pulse_t)
			for aid in _available_ids:
				var glyph: _NodeGlyphIcon = _node_glyphs_by_id.get(aid, null)
				if glyph != null and is_instance_valid(glyph):
					glyph.set_pulse(glow)


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 羊皮纸/暗石复古地图底色
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#161411")
	add_child(bg)

	var bg_tex := TextureRect.new()
	bg_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_tex.modulate = Color(0.55, 0.48, 0.38, 0.22)
	if ResourceLoader.exists("res://assets/art/bg_spire_arena.jpg"):
		bg_tex.texture = load("res://assets/art/bg_spire_arena.jpg")
	add_child(bg_tex)

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vbox.add_theme_constant_override("separation", 0)
	add_child(root_vbox)

	# 极简顶栏（参考《杀戮尖塔》：仅保留幕名、血量、金币与卡组/返回/全屏按钮，零多余废话）
	var top_panel := PanelContainer.new()
	var tp_st := StyleBoxFlat.new()
	tp_st.bg_color = Color(0.06, 0.07, 0.10, 0.88)
	tp_st.border_color = Color(0.45, 0.38, 0.26, 0.55)
	tp_st.border_width_bottom = 1
	tp_st.content_margin_left = 16
	tp_st.content_margin_right = 16
	tp_st.content_margin_top = 8
	tp_st.content_margin_bottom = 8
	top_panel.add_theme_stylebox_override("panel", tp_st)
	root_vbox.add_child(top_panel)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	top_panel.add_child(top_bar)

	_title_label = Label.new()
	_title_label.text = "密林废墟"
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color("#fef3c7"))
	top_bar.add_child(_title_label)

	_act_switch_btn = _make_btn("换暗港", Vector2(76, 30), Color("#1e293b"), Color("#38bdf8"))
	_act_switch_btn.add_theme_font_size_override("font_size", 12)
	_act_switch_btn.pressed.connect(_on_switch_act1_pressed)
	top_bar.add_child(_act_switch_btn)

	_hp_label = Label.new()
	_hp_label.text = "♥ 80/80"
	_hp_label.add_theme_font_size_override("font_size", 15)
	_hp_label.add_theme_color_override("font_color", Color("#fca5a5"))
	top_bar.add_child(_hp_label)

	_gold_label = Label.new()
	_gold_label.text = "99G"
	_gold_label.add_theme_font_size_override("font_size", 15)
	_gold_label.add_theme_color_override("font_color", Color("#fde047"))
	top_bar.add_child(_gold_label)

	var map_rel_scroll := ScrollContainer.new()
	map_rel_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_rel_scroll.custom_minimum_size = Vector2(120, 32)
	map_rel_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	map_rel_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	top_bar.add_child(map_rel_scroll)

	_relics_bar = HBoxContainer.new()
	_relics_bar.alignment = BoxContainer.ALIGNMENT_BEGIN
	_relics_bar.add_theme_constant_override("separation", 5)
	map_rel_scroll.add_child(_relics_bar)

	_reenter_room_btn = _make_btn("重开", Vector2(96, 30), Color("#78350f"), Color("#fde047"))
	_reenter_room_btn.add_theme_font_size_override("font_size", 13)
	_reenter_room_btn.visible = true
	_reenter_room_btn.pressed.connect(func() -> void: reenter_last_room_requested.emit())
	top_bar.add_child(_reenter_room_btn)

	_deck_btn = _make_btn("卡组(10)", Vector2(88, 30), Color("#1e293b"), Color("#60a5fa"))
	_deck_btn.add_theme_font_size_override("font_size", 13)
	_deck_btn.pressed.connect(_open_deck_modal)
	top_bar.add_child(_deck_btn)

	_back_btn = _make_btn("放弃", Vector2(68, 30), Color("#451a24"), Color("#fca5a5"))
	_back_btn.add_theme_font_size_override("font_size", 13)
	_back_btn.pressed.connect(func() -> void:
		if _peek_mode:
			close_peek_requested.emit()
		else:
			return_to_draft_requested.emit()
	)
	top_bar.add_child(_back_btn)

	_fullscreen_btn = _make_btn("全屏", Vector2(62, 30), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.add_theme_font_size_override("font_size", 12)
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	top_bar.add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)

	# 主体：1:1 《杀戮尖塔》纵向从下往上爬（上下滑动）纯图标分支地图！
	_map_scroll = TouchScrollContainer.new()
	_map_scroll.enable_vertical_drag = true
	_map_scroll.enable_horizontal_drag = false
	_map_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_map_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_map_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(_map_scroll)

	_map_content = Control.new()
	_map_content.custom_minimum_size = Vector2(1200, 1800)
	_map_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_content.mouse_filter = Control.MOUSE_FILTER_PASS
	_map_scroll.add_child(_map_content)

	_branch_canvas = _BranchMapCanvas.new()
	_branch_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_branch_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_content.add_child(_branch_canvas)

	_nodes_layer = Control.new()
	_nodes_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_nodes_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	_map_content.add_child(_nodes_layer)

	_doodle_canvas = _MapDoodleCanvas.new()
	_doodle_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_doodle_canvas.z_index = 12
	_doodle_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doodle_canvas.setup_refs(_map_scroll, func(gpos: Vector2) -> bool: return _is_doodle_input_allowed_at(gpos))
	_doodle_canvas.strokes_changed.connect(_on_doodle_strokes_changed)
	_map_content.add_child(_doodle_canvas)

	_build_draw_toolbar()

	# 左下角极简【AI推荐路线】荧光画笔图例胶囊（不遮挡地图与右侧画笔工具栏）
	var ai_legend := PanelContainer.new()
	ai_legend.anchor_left = 0.0
	ai_legend.anchor_right = 0.0
	ai_legend.anchor_top = 1.0
	ai_legend.anchor_bottom = 1.0
	ai_legend.offset_left = 18.0
	ai_legend.offset_right = 172.0
	ai_legend.offset_top = -50.0
	ai_legend.offset_bottom = -16.0
	ai_legend.z_index = 22
	ai_legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lg_st := StyleBoxFlat.new()
	lg_st.bg_color = Color(0.05, 0.09, 0.14, 0.86)
	lg_st.border_color = Color("#22d3ee")
	lg_st.set_border_width_all(2)
	lg_st.set_corner_radius_all(10)
	lg_st.content_margin_left = 10
	lg_st.content_margin_right = 10
	lg_st.content_margin_top = 4
	lg_st.content_margin_bottom = 4
	ai_legend.add_theme_stylebox_override("panel", lg_st)
	var lg_hb := HBoxContainer.new()
	lg_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	lg_hb.add_theme_constant_override("separation", 8)
	lg_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ai_legend.add_child(lg_hb)
	var lg_swatch := ColorRect.new()
	lg_swatch.custom_minimum_size = Vector2(22, 5)
	lg_swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lg_swatch.color = Color("#22d3ee")
	lg_swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lg_hb.add_child(lg_swatch)
	var lg_lbl := Label.new()
	lg_lbl.text = "AI推荐路线"
	lg_lbl.add_theme_font_size_override("font_size", 13)
	lg_lbl.add_theme_color_override("font_color", Color("#a5f3fc"))
	lg_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lg_hb.add_child(lg_lbl)
	add_child(ai_legend)

	# 仅在战斗中看图（返回战斗）或三幕通关（重新开始）时右下角浮现极简小钮；正常选点时隐藏，直接点节点图标进房！
	_enter_btn = _make_btn("返回战斗", Vector2(132, 40), Color(0.08, 0.12, 0.18, 0.90), Color("#fde047"))
	_enter_btn.anchor_left = 1.0
	_enter_btn.anchor_right = 1.0
	_enter_btn.anchor_top = 1.0
	_enter_btn.anchor_bottom = 1.0
	_enter_btn.offset_left = -152.0
	_enter_btn.offset_right = -20.0
	_enter_btn.offset_top = -58.0
	_enter_btn.offset_bottom = -18.0
	_enter_btn.z_index = 25
	_enter_btn.visible = false
	_enter_btn.pressed.connect(_on_enter_selected_pressed)
	add_child(_enter_btn)

	_build_deck_overlay()
	_build_growth_overlay()
	_build_treasure_overlay()
	_build_event_picker_and_result_overlays()
	_build_relic_toast()


func _build_relic_toast() -> void:
	_relic_toast_panel = PanelContainer.new()
	_relic_toast_panel.anchor_left = 0.5
	_relic_toast_panel.anchor_right = 0.5
	_relic_toast_panel.anchor_top = 0.0
	_relic_toast_panel.anchor_bottom = 0.0
	_relic_toast_panel.offset_left = -220.0
	_relic_toast_panel.offset_right = 220.0
	_relic_toast_panel.offset_top = 56.0
	_relic_toast_panel.offset_bottom = 114.0
	_relic_toast_panel.z_index = 120
	_relic_toast_panel.visible = false
	_relic_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.10, 0.16, 0.95)
	st.border_color = Color("#f59e0b")
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	_relic_toast_panel.add_theme_stylebox_override("panel", st)
	add_child(_relic_toast_panel)

	_relic_toast_label = Label.new()
	_relic_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_relic_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_relic_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_relic_toast_label.add_theme_font_size_override("font_size", 14)
	_relic_toast_label.add_theme_color_override("font_color", Color("#fef3c7"))
	_relic_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_relic_toast_panel.add_child(_relic_toast_label)


func _rebuild_map_relics_bar() -> void:
	if _relics_bar == null:
		return
	for c in _relics_bar.get_children():
		c.queue_free()
	var raw_relics: Variant = _run_bonuses.get("relics", [])
	if not (raw_relics is Array):
		return
	for item in (raw_relics as Array):
		if not (item is Dictionary):
			continue
		var rw := RelicBadgeWidget.new(item as Dictionary)
		rw.custom_minimum_size = Vector2(30, 30)
		rw.size = Vector2(30, 30)
		rw.relic_clicked.connect(_on_map_relic_clicked)
		_relics_bar.add_child(rw)


func _on_map_relic_clicked(relic_data: Dictionary) -> void:
	if _relic_toast_panel == null or _relic_toast_label == null or not is_inside_tree():
		return
	var rar_lbl: String = RelicDatabase.get_rarity_label(str(relic_data.get("rarity", "starter")))
	_relic_toast_label.text = "【%s · %s】\n%s" % [rar_lbl, str(relic_data.get("name", "宝物")), str(relic_data.get("description", ""))]
	_relic_toast_panel.visible = true
	_relic_toast_panel.modulate.a = 1.0
	if _relic_toast_tween != null and _relic_toast_tween.is_valid():
		_relic_toast_tween.kill()
	_relic_toast_tween = create_tween()
	_relic_toast_tween.tween_interval(2.8)
	_relic_toast_tween.tween_property(_relic_toast_panel, "modulate:a", 0.0, 0.35)
	_relic_toast_tween.tween_callback(func() -> void: _relic_toast_panel.visible = false)


func _build_deck_overlay() -> void:
	_deck_overlay = ColorRect.new()
	_deck_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_deck_overlay.color = Color(0.03, 0.05, 0.09, 0.92)
	_deck_overlay.visible = false
	_deck_overlay.z_index = 140
	add_child(_deck_overlay)

	var dm := MarginContainer.new()
	dm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dm.add_theme_constant_override("margin_left", 24)
	dm.add_theme_constant_override("margin_right", 24)
	dm.add_theme_constant_override("margin_top", 16)
	dm.add_theme_constant_override("margin_bottom", 84)
	_deck_overlay.add_child(dm)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 10)
	dm.add_child(dv)

	_deck_modal_title = Label.new()
	_deck_modal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_deck_modal_title.add_theme_font_size_override("font_size", 22)
	_deck_modal_title.add_theme_color_override("font_color", Color("#fef3c7"))
	dv.add_child(_deck_modal_title)

	var dscroll := TouchScrollContainer.new()
	dscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dv.add_child(dscroll)

	_deck_grid = GridContainer.new()
	_deck_grid.columns = 6
	_deck_grid.add_theme_constant_override("h_separation", 12)
	_deck_grid.add_theme_constant_override("v_separation", 12)
	dscroll.add_child(_deck_grid)

	# 全站统一《杀戮尖塔 2》左下角红底【← 返回】按钮
	var close_btn := _make_btn("← 返回", Vector2(154, 48), Color("#7f1d1d"), Color("#fca5a5"))
	close_btn.anchor_left = 0.0
	close_btn.anchor_right = 0.0
	close_btn.anchor_top = 1.0
	close_btn.anchor_bottom = 1.0
	close_btn.offset_left = 26.0
	close_btn.offset_right = 180.0
	close_btn.offset_top = -74.0
	close_btn.offset_bottom = -26.0
	close_btn.z_index = 20
	close_btn.add_theme_font_size_override("font_size", 18)
	close_btn.pressed.connect(func() -> void: _deck_overlay.visible = false)
	_deck_overlay.add_child(close_btn)


func _build_growth_overlay() -> void:
	_growth_overlay = ColorRect.new()
	_growth_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_growth_overlay.color = Color(0.03, 0.05, 0.10, 0.92)
	_growth_overlay.visible = false
	_growth_overlay.z_index = 90
	add_child(_growth_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_growth_overlay.add_child(center)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	center.add_child(vb)

	_growth_title = Label.new()
	_growth_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_growth_title.add_theme_font_size_override("font_size", 28)
	_growth_title.add_theme_color_override("font_color", Color("#fde047"))
	vb.add_child(_growth_title)

	_growth_subtitle = Label.new()
	_growth_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_growth_subtitle.add_theme_font_size_override("font_size", 15)
	_growth_subtitle.add_theme_color_override("font_color", Color("#cbd5e1"))
	vb.add_child(_growth_subtitle)

	_growth_cards_box = HBoxContainer.new()
	_growth_cards_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_growth_cards_box.add_theme_constant_override("separation", 20)
	vb.add_child(_growth_cards_box)

	# 右上角常驻【重开】按钮（位于顶栏高度，避开下方音频胶囊）：回滚并重开前一个 Boss 战房间！
	var growth_retry_btn := _make_btn("重开", Vector2(92, 34), Color("#78350f"), Color("#fbbf24"))
	growth_retry_btn.anchor_left = 1.0
	growth_retry_btn.anchor_right = 1.0
	growth_retry_btn.anchor_top = 0.0
	growth_retry_btn.anchor_bottom = 0.0
	growth_retry_btn.offset_left = -112.0
	growth_retry_btn.offset_right = -20.0
	growth_retry_btn.offset_top = 12.0
	growth_retry_btn.offset_bottom = 46.0
	growth_retry_btn.add_theme_font_size_override("font_size", 15)
	growth_retry_btn.tooltip_text = "回滚并重新挑战刚才的首领战斗"
	growth_retry_btn.pressed.connect(func() -> void:
		_growth_overlay.visible = false
		reenter_last_room_requested.emit()
	)
	_growth_overlay.add_child(growth_retry_btn)

	# 全站统一右下角绿底【确认】按钮（选中祝福后再确认，防误触）
	_growth_confirm_btn = _make_btn("确认", Vector2(180, 52), Color("#15803d"), Color("#86efac"))
	_growth_confirm_btn.anchor_left = 1.0
	_growth_confirm_btn.anchor_right = 1.0
	_growth_confirm_btn.anchor_top = 1.0
	_growth_confirm_btn.anchor_bottom = 1.0
	_growth_confirm_btn.offset_left = -208.0
	_growth_confirm_btn.offset_right = -28.0
	_growth_confirm_btn.offset_top = -78.0
	_growth_confirm_btn.offset_bottom = -26.0
	_growth_confirm_btn.add_theme_font_size_override("font_size", 19)
	_growth_confirm_btn.disabled = true
	_growth_confirm_btn.pressed.connect(func() -> void:
		if _growth_selected_idx >= 0 and _growth_selected_idx < _growth_options_cache.size():
			var opt_copy: Dictionary = _growth_options_cache[_growth_selected_idx]
			_growth_overlay.visible = false
			growth_option_chosen.emit(opt_copy, _growth_is_boss)
	)
	_growth_overlay.add_child(_growth_confirm_btn)


func _build_treasure_overlay() -> void:
	_treasure_overlay = ColorRect.new()
	_treasure_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_treasure_overlay.color = Color(0.04, 0.06, 0.11, 0.92)
	_treasure_overlay.visible = false
	_treasure_overlay.z_index = 90
	add_child(_treasure_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_treasure_overlay.add_child(center)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	center.add_child(vb)

	var tl := Label.new()
	tl.text = "宝箱"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 28)
	tl.add_theme_color_override("font_color", Color("#facc15"))
	vb.add_child(tl)

	_treasure_subtitle = Label.new()
	_treasure_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_treasure_subtitle.add_theme_font_size_override("font_size", 16)
	_treasure_subtitle.add_theme_color_override("font_color", Color("#fde047"))
	vb.add_child(_treasure_subtitle)

	_treasure_body = VBoxContainer.new()
	_treasure_body.alignment = BoxContainer.ALIGNMENT_CENTER
	_treasure_body.add_theme_constant_override("separation", 14)
	vb.add_child(_treasure_body)

	var treasure_retry_btn := _make_btn("重开", Vector2(92, 34), Color("#78350f"), Color("#fbbf24"))
	treasure_retry_btn.anchor_left = 1.0
	treasure_retry_btn.anchor_right = 1.0
	treasure_retry_btn.anchor_top = 0.0
	treasure_retry_btn.anchor_bottom = 0.0
	treasure_retry_btn.offset_left = -112.0
	treasure_retry_btn.offset_right = -20.0
	treasure_retry_btn.offset_top = 12.0
	treasure_retry_btn.offset_bottom = 46.0
	treasure_retry_btn.add_theme_font_size_override("font_size", 15)
	treasure_retry_btn.tooltip_text = "回滚并重新开启本宝箱"
	treasure_retry_btn.pressed.connect(func() -> void:
		_treasure_overlay.visible = false
		reenter_last_room_requested.emit()
	)
	_treasure_overlay.add_child(treasure_retry_btn)

	# 全站统一两角悬浮按钮：左下角红底【跳过】 + 右下角绿底【确认】
	_treasure_skip_btn = _make_btn("跳过", Vector2(154, 50), Color("#7f1d1d"), Color("#fca5a5"))
	_treasure_skip_btn.anchor_left = 0.0
	_treasure_skip_btn.anchor_right = 0.0
	_treasure_skip_btn.anchor_top = 1.0
	_treasure_skip_btn.anchor_bottom = 1.0
	_treasure_skip_btn.offset_left = 26.0
	_treasure_skip_btn.offset_right = 180.0
	_treasure_skip_btn.offset_top = -76.0
	_treasure_skip_btn.offset_bottom = -26.0
	_treasure_skip_btn.add_theme_font_size_override("font_size", 18)
	_treasure_skip_btn.visible = false
	_treasure_skip_btn.pressed.connect(func() -> void:
		_treasure_overlay.visible = false
		treasure_resolved.emit(_treasure_gold_bonus, 0, 0, "")
	)
	_treasure_overlay.add_child(_treasure_skip_btn)

	_treasure_confirm_btn = _make_btn("确认", Vector2(180, 52), Color("#15803d"), Color("#86efac"))
	_treasure_confirm_btn.anchor_left = 1.0
	_treasure_confirm_btn.anchor_right = 1.0
	_treasure_confirm_btn.anchor_top = 1.0
	_treasure_confirm_btn.anchor_bottom = 1.0
	_treasure_confirm_btn.offset_left = -208.0
	_treasure_confirm_btn.offset_right = -28.0
	_treasure_confirm_btn.offset_top = -78.0
	_treasure_confirm_btn.offset_bottom = -26.0
	_treasure_confirm_btn.add_theme_font_size_override("font_size", 19)
	_treasure_confirm_btn.disabled = true
	_treasure_confirm_btn.pressed.connect(_on_treasure_confirm_pressed)
	_treasure_overlay.add_child(_treasure_confirm_btn)


func _build_event_picker_and_result_overlays() -> void:
	# 1. 神秘事件玩家亲手选牌网格（移除 / 变化 / 升级 / 复制，含 AI 唯一推荐红标！）
	_event_picker_overlay = ColorRect.new()
	_event_picker_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_event_picker_overlay.color = Color(0.03, 0.05, 0.09, 0.94)
	_event_picker_overlay.visible = false
	_event_picker_overlay.z_index = 105
	add_child(_event_picker_overlay)

	var pm := MarginContainer.new()
	pm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pm.add_theme_constant_override("margin_left", 24)
	pm.add_theme_constant_override("margin_right", 24)
	pm.add_theme_constant_override("margin_top", 20)
	pm.add_theme_constant_override("margin_bottom", 86)
	_event_picker_overlay.add_child(pm)

	var pvb := VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 8)
	pm.add_child(pvb)

	_event_picker_title = Label.new()
	_event_picker_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_event_picker_title.add_theme_font_size_override("font_size", 24)
	_event_picker_title.add_theme_color_override("font_color", Color("#fef08a"))
	pvb.add_child(_event_picker_title)

	_event_picker_subtitle = Label.new()
	_event_picker_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_event_picker_subtitle.add_theme_font_size_override("font_size", 14)
	_event_picker_subtitle.add_theme_color_override("font_color", Color("#cbd5e1"))
	pvb.add_child(_event_picker_subtitle)

	var pscroll := TouchScrollContainer.new()
	pscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pvb.add_child(pscroll)

	_event_picker_grid = GridContainer.new()
	_event_picker_grid.columns = 6
	_event_picker_grid.add_theme_constant_override("h_separation", 8)
	_event_picker_grid.add_theme_constant_override("v_separation", 10)
	pscroll.add_child(_event_picker_grid)

	var p_cancel := _make_btn("← 返回", Vector2(154, 48), Color("#7f1d1d"), Color("#fca5a5"))
	p_cancel.anchor_left = 0.0
	p_cancel.anchor_right = 0.0
	p_cancel.anchor_top = 1.0
	p_cancel.anchor_bottom = 1.0
	p_cancel.offset_left = 26.0
	p_cancel.offset_right = 180.0
	p_cancel.offset_top = -74.0
	p_cancel.offset_bottom = -26.0
	p_cancel.add_theme_font_size_override("font_size", 18)
	p_cancel.pressed.connect(func() -> void:
		_event_picker_overlay.visible = false
		if _event_picker_cancel_cb.is_valid():
			_event_picker_cancel_cb.call()
	)
	_event_picker_overlay.add_child(p_cancel)

	_event_picker_confirm_btn = _make_btn("确认选择", Vector2(180, 50), Color("#15803d"), Color("#86efac"))
	_event_picker_confirm_btn.anchor_left = 1.0
	_event_picker_confirm_btn.anchor_right = 1.0
	_event_picker_confirm_btn.anchor_top = 1.0
	_event_picker_confirm_btn.anchor_bottom = 1.0
	_event_picker_confirm_btn.offset_left = -208.0
	_event_picker_confirm_btn.offset_right = -28.0
	_event_picker_confirm_btn.offset_top = -76.0
	_event_picker_confirm_btn.offset_bottom = -26.0
	_event_picker_confirm_btn.add_theme_font_size_override("font_size", 18)
	_event_picker_confirm_btn.disabled = true
	_event_picker_confirm_btn.pressed.connect(func() -> void:
		if _event_picker_selected_idx >= 0:
			var picked_i: int = _event_picker_selected_idx
			_event_picker_overlay.visible = false
			if _event_picker_confirm_cb.is_valid():
				_event_picker_confirm_cb.call(picked_i)
	)
	_event_picker_overlay.add_child(_event_picker_confirm_btn)

	# 2. 神秘事件结果展示屏（无论手选还是随机变化/升级/遗物/药水，全部用实体大卡对照清清楚楚展示！）
	_event_result_overlay = ColorRect.new()
	_event_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_event_result_overlay.color = Color(0.03, 0.05, 0.10, 0.94)
	_event_result_overlay.visible = false
	_event_result_overlay.z_index = 110
	add_child(_event_result_overlay)

	var r_center := CenterContainer.new()
	r_center.anchor_left = 0.0
	r_center.anchor_right = 1.0
	r_center.anchor_top = 0.0
	r_center.anchor_bottom = 1.0
	r_center.offset_bottom = -78.0
	_event_result_overlay.add_child(r_center)

	var rvb := VBoxContainer.new()
	rvb.alignment = BoxContainer.ALIGNMENT_CENTER
	rvb.add_theme_constant_override("separation", 18)
	r_center.add_child(rvb)

	_event_result_title = Label.new()
	_event_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_event_result_title.add_theme_font_size_override("font_size", 28)
	_event_result_title.add_theme_color_override("font_color", Color("#fef08a"))
	rvb.add_child(_event_result_title)

	_event_result_summary = Label.new()
	_event_result_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_event_result_summary.add_theme_font_size_override("font_size", 18)
	_event_result_summary.add_theme_color_override("font_color", Color("#86efac"))
	rvb.add_child(_event_result_summary)

	_event_result_body = HBoxContainer.new()
	_event_result_body.alignment = BoxContainer.ALIGNMENT_CENTER
	_event_result_body.add_theme_constant_override("separation", 24)
	rvb.add_child(_event_result_body)

	var cont_btn := _make_btn("继续 →", Vector2(188, 52), Color("#15803d"), Color("#fde047"))
	cont_btn.anchor_left = 1.0
	cont_btn.anchor_right = 1.0
	cont_btn.anchor_top = 1.0
	cont_btn.anchor_bottom = 1.0
	cont_btn.offset_left = -216.0
	cont_btn.offset_right = -28.0
	cont_btn.offset_top = -78.0
	cont_btn.offset_bottom = -26.0
	cont_btn.add_theme_font_size_override("font_size", 19)
	cont_btn.pressed.connect(func() -> void:
		_event_result_overlay.visible = false
		if _event_result_continue_cb.is_valid():
			_event_result_continue_cb.call()
	)
	_event_result_overlay.add_child(cont_btn)


func open_event_card_picker(
		title_txt: String,
		subtitle_txt: String,
		deck_ids: Array[String],
		eligible_indices: Array[int],
		ai_pick_idx: int,
		on_confirm: Callable,
		on_cancel: Callable
	) -> void:
	_event_picker_title.text = title_txt
	_event_picker_subtitle.text = subtitle_txt
	_event_picker_selected_idx = -1
	_event_picker_card_views.clear()
	_event_picker_confirm_cb = on_confirm
	_event_picker_cancel_cb = on_cancel
	_event_picker_confirm_btn.disabled = true
	for c in _event_picker_grid.get_children():
		c.queue_free()

	var vp_w: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_event_picker_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.96, 1.24)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 20.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)

	for deck_idx in eligible_indices:
		if deck_idx < 0 or deck_idx >= deck_ids.size():
			continue
		var raw_id: String = deck_ids[deck_idx]
		var is_upg: bool = raw_id.ends_with("+")
		var clean_id: String = raw_id.trim_suffix("+")
		var def: CardDefinition = _card_db.get_card(clean_id)
		if def == null:
			continue
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_event_picker_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 12.0)
		cv.setup_static(def, is_upg)
		if deck_idx == ai_pick_idx:
			cv.set_ai_recommend_badge(DeckDraftAdvisor.TIER_STRONG, "AI推荐选择此牌")
		var cap_idx: int = deck_idx
		cv.card_clicked.connect(func(_v: CardView) -> void: _select_event_picker_card(cap_idx))
		slot.add_child(cv)
		_event_picker_card_views[deck_idx] = cv

	move_child(_event_picker_overlay, get_child_count() - 1)
	_event_picker_overlay.visible = true


func _select_event_picker_card(deck_idx: int) -> void:
	_event_picker_selected_idx = deck_idx
	for k in _event_picker_card_views.keys():
		var cv_k: CardView = _event_picker_card_views[k]
		if is_instance_valid(cv_k):
			cv_k.set_card_state(int(k) == deck_idx, true)
	if _event_picker_confirm_btn != null:
		_event_picker_confirm_btn.disabled = false


func open_event_result_overlay(event_title: String, detail: Dictionary, on_continue: Callable = Callable()) -> void:
	_event_result_title.text = "【%s · 奇遇结果】" % event_title
	_event_result_summary.text = str(detail.get("summary", "奇遇已完成"))
	_event_result_continue_cb = on_continue
	for c in _event_result_body.get_children():
		c.queue_free()

	var changes: Array = detail.get("card_changes", [])
	var card_scale: float = 0.98 if changes.size() <= 1 else 0.80
	for ch_v in changes:
		if not (ch_v is Dictionary):
			continue
		var ch: Dictionary = ch_v
		var kind: String = str(ch.get("kind", ""))
		var before_id: String = str(ch.get("before_id", ""))
		var after_id: String = str(ch.get("after_id", ""))
		var pair_box := HBoxContainer.new()
		pair_box.alignment = BoxContainer.ALIGNMENT_CENTER
		pair_box.add_theme_constant_override("separation", 14)
		_event_result_body.add_child(pair_box)

		if kind == "removed":
			pair_box.add_child(_make_result_card_block("已移除", before_id, Color("#f87171"), card_scale))
		elif kind == "duplicated":
			pair_box.add_child(_make_result_card_block("镜像复制获得", after_id, Color("#818cf8"), card_scale))
		elif kind == "added":
			pair_box.add_child(_make_result_card_block("获得新牌", after_id, Color("#4ade80"), card_scale))
		elif kind == "cursed":
			pair_box.add_child(_make_result_card_block("塞入代价牌", after_id, Color("#e879f9"), card_scale))
		elif kind in ["transformed", "upgraded"]:
			var lbl_l: String = "原卡牌"
			var lbl_r: String = "嬗变新卡" if kind == "transformed" else "强化升级+"
			pair_box.add_child(_make_result_card_block(lbl_l, before_id, Color("#94a3b8"), card_scale))
			var arr := Label.new()
			arr.text = "➜"
			arr.add_theme_font_size_override("font_size", 34)
			arr.add_theme_color_override("font_color", Color("#fde047"))
			pair_box.add_child(arr)
			pair_box.add_child(_make_result_card_block(lbl_r, after_id, Color("#4ade80"), card_scale))

	var all_rels: Array = []
	var rel_v: Variant = detail.get("gained_relic", {})
	if rel_v is Dictionary and not (rel_v as Dictionary).is_empty():
		all_rels.append(rel_v)
	var extra_rels_v: Variant = detail.get("gained_relics", [])
	if extra_rels_v is Array:
		for er_v in (extra_rels_v as Array):
			if er_v is Dictionary and not (er_v as Dictionary).is_empty():
				all_rels.append(er_v)
	for rv_it in all_rels:
		var rel: Dictionary = rv_it
		var r_tile := _make_selectable_choice_tile(
			"获得宝物 · %s" % str(rel.get("name", "遗物")),
			str(rel.get("description", "")),
			Color("#e879f9"),
			Vector2(280, 200),
			Callable(),
			rel
		)
		_event_result_body.add_child(r_tile)

	var pots_v: Variant = detail.get("gained_potions", [])
	if pots_v is Array:
		for pv in (pots_v as Array):
			if pv is Dictionary and not (pv as Dictionary).is_empty():
				var pd: Dictionary = pv
				var p_tile := _make_selectable_choice_tile(
					"获得药水 · %s" % str(pd.get("name", "药水")),
					str(pd.get("description", "")),
					Color(str(pd.get("color", "#38bdf8"))),
					Vector2(260, 170),
					Callable()
				)
				_event_result_body.add_child(p_tile)

	move_child(_event_result_overlay, get_child_count() - 1)
	_event_result_overlay.visible = true


func _make_result_card_block(tag_txt: String, raw_id: String, tag_col: Color, sc: float) -> VBoxContainer:
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6)
	var tag := Label.new()
	tag.text = tag_txt
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 15)
	tag.add_theme_color_override("font_color", tag_col)
	vb.add_child(tag)

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(ceil(CardView.DEFAULT_SIZE.x * sc + 8.0), ceil(CardView.DEFAULT_SIZE.y * sc + 8.0))
	vb.add_child(holder)

	var is_upg: bool = raw_id.ends_with("+")
	var clean_id: String = raw_id.trim_suffix("+")
	var def: CardDefinition = _card_db.get_card(clean_id) if _card_db != null else null
	if def != null:
		var cv := CardView.new()
		cv.enable_hover_zoom = false
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(sc, sc)
		cv.position = Vector2(4.0, 4.0)
		cv.setup_static(def, is_upg)
		holder.add_child(cv)
	return vb


func _rebuild_branch_map() -> void:
	for c in _nodes_layer.get_children():
		c.queue_free()
	_node_glyphs_by_id.clear()
	_node_centers_by_id.clear()
	_node_cards.clear()
	_active_node_panel = null

	var act_id: String = str(_graph.get("act_id", "overgrowth"))
	var act_info: Dictionary = _graph.get("act_info", {})
	var act_name: String = str(act_info.get("name", "密林废墟"))
	var theme_c: Color = Color(str(act_info.get("theme_color", "#eab308")))

	_title_label.text = act_name
	_title_label.add_theme_color_override("font_color", theme_c.lightened(0.35))

	var can_switch_act1: bool = (not _peek_mode and _visited_ids.is_empty() and (act_id == "overgrowth" or act_id == "underdocks"))
	_act_switch_btn.visible = can_switch_act1
	if can_switch_act1:
		_act_switch_btn.text = "换暗港" if act_id == "overgrowth" else "换密林"

	_hp_label.text = "♥ %d/%d" % [_player_hp, _player_max_hp]
	_gold_label.text = "%dG" % _player_gold
	_rebuild_map_relics_bar()
	_deck_btn.text = "卡组(%d)" % _deck_ids.size()
	_back_btn.text = "返回战斗" if _peek_mode else ("返回" if _is_run_victory else "放弃")
	if _reenter_room_btn != null:
		# 标准模式开局后，在地图任何阶段均提供【重开】按钮：
		# 偷看地图 -> 重开当前战斗；刚离开上一房间 -> 回滚并重开前一个房间；起跑点 -> 重开本局地图！
		_reenter_room_btn.visible = not _is_run_victory
		if _peek_mode:
			_reenter_room_btn.text = "重开战斗"
			_reenter_room_btn.tooltip_text = "放弃当前战局进度，重新挑战本场战斗"
		elif _reenterable_node_id >= 0 and _reenterable_kind in ["combat", "shop", "rest", "treasure", "event"]:
			_reenter_room_btn.text = "重开上房"
			var kind_cn: String = "上一场战斗" if _reenterable_kind == "combat" else ("上一个商店" if _reenterable_kind == "shop" else ("上一个休息处" if _reenterable_kind == "rest" else ("上一个神秘事件" if _reenterable_kind == "event" else "上一个宝箱")))
			_reenter_room_btn.tooltip_text = "回滚状态并重开进入地图前的%s" % kind_cn
		else:
			_reenter_room_btn.text = "重开本局"
			_reenter_room_btn.tooltip_text = "以当前英雄重新开始本局第 1 幕冒险"

	var total_floors: int = maxi(2, int(_graph.get("floors", _graph.get("cols", 16))))
	var total_lanes: int = maxi(1, int(_graph.get("lanes", 7)))
	var vp: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(1280, 720)
	var canvas_w: float = maxf(960.0, vp.x - 16.0)
	var total_h: float = MAP_PAD_TOP + BOSS_SIZE + float(total_floors - 1) * FLOOR_STEP + MAP_PAD_BOTTOM
	_map_content.custom_minimum_size = Vector2(canvas_w, maxf(vp.y - 52.0, total_h))

	# 居中 7 条横向轨道（宽度随横屏舒展铺开，左右留出优雅卷轴呼吸边）
	var lane_band_w: float = clampf(canvas_w * 0.72, 640.0, 960.0)
	var lane_left: float = (canvas_w - lane_band_w) * 0.5
	var lane_step: float = lane_band_w / float(maxi(1, total_lanes - 1)) if total_lanes > 1 else 0.0
	var bottom_y: float = total_h - MAP_PAD_BOTTOM

	var owned_rel_m: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
	_ai_recommended_path = [] if _is_run_victory else DeckDraftAdvisor.compute_ai_recommended_map_path(
		_graph, _last_cleared_id, _player_hp, _player_max_hp, _player_gold, _deck_ids, owned_rel_m, _difficulty_level
	)

	var nodes: Array = _graph.get("nodes", [])
	for raw_n in nodes:
		var node: Dictionary = raw_n
		var nid: int = int(node.get("id", 0))
		var floor_i: int = int(node.get("floor", node.get("col", 0)))
		var lane_i: int = int(node.get("lane", node.get("row", 0)))
		var rcount: int = maxi(1, int(node.get("row_count", total_lanes)))
		var is_boss: bool = (str(node.get("tier", "")) == "boss")
		var sz: float = BOSS_SIZE if is_boss else NODE_SIZE

		var cx: float = canvas_w * 0.5
		if not is_boss:
			if rcount == total_lanes and total_lanes > 1:
				cx = lane_left + float(lane_i) * lane_step
			elif rcount > 1:
				cx = lane_left + lane_band_w * (float(lane_i) + 0.5) / float(rcount)
			cx += float(node.get("jitter_x", 0.0))

		var cy: float = MAP_PAD_TOP + BOSS_SIZE * 0.5 if is_boss else (bottom_y - float(floor_i) * FLOOR_STEP + float(node.get("jitter_y", 0.0)))
		var x: float = cx - sz * 0.5
		var y: float = cy - sz * 0.5

		_node_centers_by_id[nid] = Vector2(cx, cy)
		var icon_node: Control = _build_pure_icon_node(node, sz)
		icon_node.position = Vector2(x, y)
		_nodes_layer.add_child(icon_node)
		_node_cards.append(icon_node)
		if _available_ids.has(nid) and _active_node_panel == null:
			_active_node_panel = icon_node

	_branch_canvas.configure(nodes, _node_centers_by_id, _visited_ids, _last_cleared_id, _available_ids, theme_c, _ai_recommended_path)
	if _doodle_canvas != null:
		_doodle_canvas.queue_redraw()
	_refresh_floating_action_btn()
	call_deferred("_scroll_to_active_column")


func _build_pure_icon_node(node: Dictionary, sz: float) -> Control:
	## 1:1 复刻《杀戮尖塔》纯图标地图节点：无方框、无怪物名字、无任何文字！
	var nid: int = int(node.get("id", 0))
	var kind: String = str(node.get("kind", "combat"))
	var tier: String = str(node.get("tier", "normal"))
	var is_visited: bool = _visited_ids.has(nid)
	var is_avail: bool = (not _peek_mode and _available_ids.has(nid))
	var is_reenterable: bool = (not _peek_mode and not _is_run_victory and nid == _reenterable_node_id and _reenterable_kind in ["shop", "rest", "treasure", "event"])

	var icon_type: String = kind
	if kind == "combat":
		icon_type = tier # "normal" | "elite" | "boss"

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(sz, sz)
	holder.size = Vector2(sz, sz)
	holder.mouse_filter = Control.MOUSE_FILTER_PASS

	var is_ai_path_node: bool = (not _is_run_victory and _ai_recommended_path.has(nid) and nid != _last_cleared_id)
	var is_ai_next_node: bool = (is_ai_path_node and is_avail)
	var glyph := _NodeGlyphIcon.new(icon_type, sz, is_visited, is_avail or is_reenterable, is_ai_path_node, is_ai_next_node)
	glyph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.add_child(glyph)
	_node_glyphs_by_id[nid] = glyph

	if is_avail or is_reenterable:
		holder.pivot_offset = Vector2(sz * 0.5, sz * 0.5)
		var click_btn := Button.new()
		click_btn.anchor_left = 0.0
		click_btn.anchor_right = 1.0
		click_btn.anchor_top = 0.0
		click_btn.anchor_bottom = 1.0
		# 舒适外扩触控热区（上下左右各 +7px），同时防止滚动拖拽松手误触进房
		click_btn.offset_left = -7.0
		click_btn.offset_right = 7.0
		click_btn.offset_top = -7.0
		click_btn.offset_bottom = 7.0
		click_btn.flat = true
		click_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		click_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var empty_st := StyleBoxEmpty.new()
		click_btn.add_theme_stylebox_override("normal", empty_st)
		click_btn.add_theme_stylebox_override("hover", empty_st)
		click_btn.add_theme_stylebox_override("pressed", empty_st)
		click_btn.add_theme_stylebox_override("focus", empty_st)
		click_btn.mouse_entered.connect(func() -> void:
			if _active_tool == DrawTool.NONE and is_instance_valid(holder):
				holder.scale = Vector2(1.10, 1.10)
		)
		click_btn.mouse_exited.connect(func() -> void:
			if is_instance_valid(holder):
				holder.scale = Vector2.ONE
		)
		click_btn.button_down.connect(func() -> void:
			if _active_tool == DrawTool.NONE and is_instance_valid(holder):
				holder.scale = Vector2(0.94, 0.94)
		)
		click_btn.button_up.connect(func() -> void:
			if is_instance_valid(holder):
				holder.scale = Vector2.ONE
		)
		click_btn.pressed.connect(func() -> void:
			if _active_tool != DrawTool.NONE:
				return
			if _map_scroll != null and _map_scroll.was_recently_dragged(180):
				return
			if is_reenterable:
				reenter_last_room_requested.emit()
			else:
				_selected_node_id = nid
				_emit_enter_node(nid)
		)
		holder.add_child(click_btn)

	return holder


func _refresh_floating_action_btn() -> void:
	if _enter_btn == null:
		return
	if _peek_mode:
		_enter_btn.text = "返回战斗"
		_enter_btn.visible = true
	elif _is_run_victory:
		_enter_btn.text = "再来一局 →"
		_enter_btn.visible = true
	else:
		# 正常状态下直接点击地图上的闪烁图标进入节点，隐藏多余底栏按钮
		_enter_btn.visible = false


func _on_enter_selected_pressed() -> void:
	if _peek_mode:
		close_peek_requested.emit()
		return
	if _is_run_victory:
		return_to_draft_requested.emit()
		return
	if _selected_node_id >= 0:
		_emit_enter_node(_selected_node_id)


func _emit_enter_node(nid: int) -> void:
	enter_graph_node_requested.emit(nid)
	enter_stage_requested.emit(nid)


func _on_switch_act1_pressed() -> void:
	var cur_act: String = str(_graph.get("act_id", "overgrowth"))
	var target: String = "underdocks" if cur_act == "overgrowth" else "overgrowth"
	switch_act1_variant_requested.emit(target)


func _scroll_to_active_column() -> void:
	## 纵向爬塔自动滚动定位到当前所在楼层（偏屏幕中下方，方便玩家抬头规划上方多分支路线！）
	if _map_scroll == null or _available_ids.is_empty():
		return
	var focus_id: int = _selected_node_id if _selected_node_id >= 0 else _available_ids[0]
	if _node_centers_by_id.has(focus_id):
		var cy: float = (_node_centers_by_id[focus_id] as Vector2).y
		var vp_h: float = (get_viewport_rect().size.y - 52.0) if is_inside_tree() else 668.0
		_map_scroll.scroll_vertical = maxi(0, int(cy - vp_h * 0.68))


func _open_deck_modal() -> void:
	for c in _deck_grid.get_children():
		c.queue_free()
	# 与战斗内抽牌堆/弃牌堆 100% 同款全屏大卡网格布局：统一按 CardView.DEFAULT_SIZE 等比放大铺满
	var vp_w: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_deck_grid.columns = cols
	_deck_grid.add_theme_constant_override("h_separation", int(h_sep))
	_deck_grid.add_theme_constant_override("v_separation", 10)
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.98, 1.32)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 16.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)

	_deck_modal_title.text = "卡组（%d）" % _deck_ids.size()
	for raw_id in _deck_ids:
		var is_upg: bool = raw_id.ends_with("+")
		var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if is_upg else raw_id
		var def: CardDefinition = _card_db.get_card(clean_id)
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
		cv.setup_static(def, is_upg)
		cv.set_card_state(false, true)
		slot.add_child(cv)
	move_child(_deck_overlay, get_child_count() - 1)
	_deck_overlay.visible = true


func _on_fullscreen_pressed() -> void:
	FullscreenHelper.toggle_fullscreen()
	_refresh_fullscreen_btn_text()


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = "退出全屏" if FullscreenHelper.is_fullscreen() else "全屏"
	FullscreenHelper.sync_web_button_hotspot("map", _fullscreen_btn, should_enable_fullscreen_hotspot())


func _make_btn(text: String, min_size: Vector2, bg_c: Color, border_c: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	btn.add_theme_color_override("font_disabled_color", Color("#64748b"))
	var st := StyleBoxFlat.new()
	st.bg_color = bg_c
	st.border_color = border_c
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	var st_h := st.duplicate() as StyleBoxFlat
	st_h.bg_color = bg_c.lightened(0.14)
	var st_d := st.duplicate() as StyleBoxFlat
	st_d.bg_color = Color("#1e293b")
	st_d.border_color = Color("#475569")
	btn.add_theme_stylebox_override("normal", st)
	btn.add_theme_stylebox_override("hover", st_h)
	btn.add_theme_stylebox_override("pressed", st)
	btn.add_theme_stylebox_override("disabled", st_d)
	return btn


func _build_draw_toolbar() -> void:
	## 1:1 模拟《杀戮尖塔 2》地图右侧极简悬浮画笔/橡皮规划工具条：
	## 右侧垂直居中悬浮，不占顶栏、不遮中间 7 条爬塔路线、不遮右下角按钮。
	_tool_dock = PanelContainer.new()
	_tool_dock.anchor_left = 1.0
	_tool_dock.anchor_right = 1.0
	_tool_dock.anchor_top = 0.5
	_tool_dock.anchor_bottom = 0.5
	_tool_dock.offset_left = -74.0
	_tool_dock.offset_right = -14.0
	_tool_dock.offset_top = -124.0
	_tool_dock.offset_bottom = 124.0
	_tool_dock.z_index = 35
	var dock_st := StyleBoxFlat.new()
	dock_st.bg_color = Color(0.06, 0.07, 0.10, 0.88)
	dock_st.border_color = Color(0.56, 0.46, 0.28, 0.72)
	dock_st.set_border_width_all(2)
	dock_st.set_corner_radius_all(14)
	dock_st.content_margin_left = 5
	dock_st.content_margin_right = 5
	dock_st.content_margin_top = 8
	dock_st.content_margin_bottom = 8
	_tool_dock.add_theme_stylebox_override("panel", dock_st)
	add_child(_tool_dock)

	var dock_vb := VBoxContainer.new()
	dock_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	dock_vb.add_theme_constant_override("separation", 8)
	_tool_dock.add_child(dock_vb)

	_pen_btn = _MapToolButton.new("pen", "画笔", PEN_COLORS[_pen_color_idx])
	_pen_btn.tooltip_text = "地图画笔：点击开启/关闭自由画线（桌面端也可随时按住右键画线）"
	_pen_btn.pressed.connect(func() -> void:
		set_draw_tool(DrawTool.NONE if _active_tool == DrawTool.PEN else DrawTool.PEN)
	)
	dock_vb.add_child(_pen_btn)

	_eraser_btn = _MapToolButton.new("eraser", "橡皮", Color("#38bdf8"))
	_eraser_btn.tooltip_text = "地图橡皮：点击开启/关闭精准擦除笔迹（桌面端也可按住中键擦除）"
	_eraser_btn.pressed.connect(func() -> void:
		set_draw_tool(DrawTool.NONE if _active_tool == DrawTool.ERASER else DrawTool.ERASER)
	)
	dock_vb.add_child(_eraser_btn)

	_undo_btn = _MapToolButton.new("undo", "撤销", Color("#fde047"))
	_undo_btn.tooltip_text = "撤销上一笔或上一次擦除"
	_undo_btn.pressed.connect(func() -> void: undo_doodle())
	dock_vb.add_child(_undo_btn)

	_clear_btn = _MapToolButton.new("clear", "清空", Color("#f87171"))
	_clear_btn.tooltip_text = "清空当前地图全部手绘笔迹"
	_clear_btn.pressed.connect(func() -> void: clear_doodle())
	dock_vb.add_child(_clear_btn)

	# 画笔激活时在画笔按钮正左侧展开 3 枚笔色圆点（朱砂红 / 鎏金黄 / 天青蓝），关闭时收起零占屏
	_color_palette_panel = PanelContainer.new()
	_color_palette_panel.anchor_left = 1.0
	_color_palette_panel.anchor_right = 1.0
	_color_palette_panel.anchor_top = 0.5
	_color_palette_panel.anchor_bottom = 0.5
	_color_palette_panel.offset_left = -202.0
	_color_palette_panel.offset_right = -82.0
	_color_palette_panel.offset_top = -114.0
	_color_palette_panel.offset_bottom = -70.0
	_color_palette_panel.z_index = 36
	_color_palette_panel.visible = false
	var pal_st := StyleBoxFlat.new()
	pal_st.bg_color = Color(0.06, 0.07, 0.10, 0.92)
	pal_st.border_color = Color(0.75, 0.62, 0.34, 0.80)
	pal_st.set_border_width_all(2)
	pal_st.set_corner_radius_all(20)
	pal_st.content_margin_left = 10
	pal_st.content_margin_right = 10
	pal_st.content_margin_top = 6
	pal_st.content_margin_bottom = 6
	_color_palette_panel.add_theme_stylebox_override("panel", pal_st)
	add_child(_color_palette_panel)

	var pal_hb := HBoxContainer.new()
	pal_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	pal_hb.add_theme_constant_override("separation", 10)
	_color_palette_panel.add_child(pal_hb)

	_color_swatch_btns.clear()
	for i in range(PEN_COLORS.size()):
		var sw := _ColorSwatchButton.new(PEN_COLORS[i], i == _pen_color_idx)
		sw.tooltip_text = PEN_COLOR_NAMES[i]
		var cap_i: int = i
		sw.pressed.connect(func() -> void: set_pen_color_index(cap_i))
		pal_hb.add_child(sw)
		_color_swatch_btns.append(sw)

	# 画笔 / 橡皮激活时在底部居中浮现极简提示药丸（含一键【完成】退出按钮，确保手机端零学习成本）
	_draw_mode_banner = PanelContainer.new()
	_draw_mode_banner.anchor_left = 0.5
	_draw_mode_banner.anchor_right = 0.5
	_draw_mode_banner.anchor_top = 1.0
	_draw_mode_banner.anchor_bottom = 1.0
	_draw_mode_banner.offset_left = -196.0
	_draw_mode_banner.offset_right = 196.0
	_draw_mode_banner.offset_top = -54.0
	_draw_mode_banner.offset_bottom = -14.0
	_draw_mode_banner.z_index = 35
	_draw_mode_banner.visible = false
	var ban_st := StyleBoxFlat.new()
	ban_st.bg_color = Color(0.06, 0.08, 0.12, 0.90)
	ban_st.border_color = Color("#facc15")
	ban_st.set_border_width_all(2)
	ban_st.set_corner_radius_all(18)
	ban_st.content_margin_left = 14
	ban_st.content_margin_right = 10
	ban_st.content_margin_top = 4
	ban_st.content_margin_bottom = 4
	_draw_mode_banner.add_theme_stylebox_override("panel", ban_st)
	add_child(_draw_mode_banner)

	var ban_hb := HBoxContainer.new()
	ban_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	ban_hb.add_theme_constant_override("separation", 12)
	_draw_mode_banner.add_child(ban_hb)

	_draw_mode_label = Label.new()
	_draw_mode_label.text = "画笔规划中（双指可滚屏）"
	_draw_mode_label.add_theme_font_size_override("font_size", 13)
	_draw_mode_label.add_theme_color_override("font_color", Color("#fef3c7"))
	ban_hb.add_child(_draw_mode_label)

	var done_btn := _make_btn("完成", Vector2(68, 28), Color("#15803d"), Color("#86efac"))
	done_btn.add_theme_font_size_override("font_size", 13)
	done_btn.pressed.connect(func() -> void: set_draw_tool(DrawTool.NONE))
	ban_hb.add_child(done_btn)

	_refresh_draw_toolbar()


func _is_doodle_input_allowed_at(global_pos: Vector2) -> bool:
	if not visible:
		return false
	if (_deck_overlay != null and _deck_overlay.visible) or (_growth_overlay != null and _growth_overlay.visible) or (_treasure_overlay != null and _treasure_overlay.visible):
		return false
	# 严防吞掉悬浮在地图之上的工具栏、笔色盘、底部完成条与返回战斗按钮的触屏点击！
	var ui_panels: Array[Control] = [_tool_dock, _color_palette_panel, _draw_mode_banner, _enter_btn]
	for p in ui_panels:
		if p != null and p.visible and p.get_global_rect().has_point(global_pos):
			return false
	return true


func set_draw_tool(tool: int) -> void:
	_active_tool = clampi(tool, DrawTool.NONE, DrawTool.ERASER)
	if _map_scroll != null:
		_map_scroll.drag_enabled = (_active_tool == DrawTool.NONE)
	if _doodle_canvas != null:
		_doodle_canvas.set_active_tool(_active_tool, PEN_COLORS[_pen_color_idx])
	_refresh_draw_toolbar()


func get_draw_tool() -> int:
	return _active_tool


func set_pen_color_index(idx: int) -> void:
	_pen_color_idx = clampi(idx, 0, PEN_COLORS.size() - 1)
	if _pen_btn != null:
		_pen_btn.set_accent_color(PEN_COLORS[_pen_color_idx])
	for i in range(_color_swatch_btns.size()):
		_color_swatch_btns[i].set_selected(i == _pen_color_idx)
	if _doodle_canvas != null:
		_doodle_canvas.set_active_tool(_active_tool, PEN_COLORS[_pen_color_idx])
	_refresh_draw_toolbar()


func get_pen_color_index() -> int:
	return _pen_color_idx


func add_doodle_stroke(points: Array[Vector2], color: Color = Color("#ef4444"), width: float = 4.6) -> void:
	if _doodle_canvas != null:
		_doodle_canvas.add_stroke_programmatic(points, color, width)


func erase_doodle_at(local_pos: Vector2, radius: float = 26.0) -> bool:
	if _doodle_canvas == null:
		return false
	return _doodle_canvas.erase_at_programmatic(local_pos, radius)


func undo_doodle() -> bool:
	if _doodle_canvas == null:
		return false
	return _doodle_canvas.undo()


func clear_doodle() -> void:
	if _doodle_canvas != null:
		_doodle_canvas.clear_all()


func get_doodle_stroke_count() -> int:
	if _doodle_canvas == null:
		return 0
	return _doodle_canvas.get_stroke_count()


func _compute_graph_signature(graph: Dictionary) -> String:
	var act_id: String = str(graph.get("act_id", ""))
	var nodes: Array = graph.get("nodes", [])
	var n_cnt: int = nodes.size()
	var head_sig: String = ""
	for i in range(mini(4, n_cnt)):
		var nd: Dictionary = nodes[i]
		head_sig += "%d:%s:%.1f|" % [int(nd.get("id", -1)), str(nd.get("kind", "")), float(nd.get("jitter_x", 0.0))]
	return "%s_%d_%d_%s" % [act_id, n_cnt, int(graph.get("boss_node_id", -1)), head_sig]


func _sync_doodle_for_graph(graph: Dictionary) -> void:
	if _doodle_canvas == null:
		return
	var new_sig: String = _compute_graph_signature(graph)
	if not _active_graph_sig.is_empty() and _active_graph_sig != new_sig:
		# 切换幕或重开新局生成新图时，重置当前幕画布（仅缓存当前幕笔记，防止内存积累）
		_doodle_strokes_by_sig.clear()
	_active_graph_sig = new_sig
	var cached: Array = _doodle_strokes_by_sig.get(_active_graph_sig, [])
	_doodle_canvas.load_strokes(cached)
	_refresh_draw_toolbar()


func _on_doodle_strokes_changed() -> void:
	if _doodle_canvas != null and not _active_graph_sig.is_empty():
		_doodle_strokes_by_sig[_active_graph_sig] = _doodle_canvas.export_strokes()
	_refresh_draw_toolbar()


func _refresh_draw_toolbar() -> void:
	if _pen_btn != null:
		_pen_btn.set_active(_active_tool == DrawTool.PEN)
	if _eraser_btn != null:
		_eraser_btn.set_active(_active_tool == DrawTool.ERASER)
	var has_strokes: bool = (_doodle_canvas != null and _doodle_canvas.get_stroke_count() > 0)
	var can_undo: bool = (_doodle_canvas != null and _doodle_canvas.can_undo())
	if _undo_btn != null:
		_undo_btn.disabled = not can_undo
		_undo_btn.queue_redraw()
	if _clear_btn != null:
		_clear_btn.disabled = not has_strokes
		_clear_btn.queue_redraw()
	if _color_palette_panel != null:
		_color_palette_panel.visible = (_active_tool == DrawTool.PEN)
	if _draw_mode_banner != null:
		_draw_mode_banner.visible = (_active_tool != DrawTool.NONE)
		if _draw_mode_label != null:
			if _active_tool == DrawTool.PEN:
				_draw_mode_label.text = "画笔规划中（%s · 双指可滚屏）" % PEN_COLOR_NAMES[_pen_color_idx]
			elif _active_tool == DrawTool.ERASER:
				_draw_mode_label.text = "橡皮擦除中（拖过笔迹即擦 · 双指可滚屏）"


class _BranchMapCanvas extends Control:
	var _nodes: Array = []
	var _centers: Dictionary = {}
	var _visited: Array[int] = []
	var _last_cleared: int = -1
	var _available: Array[int] = []
	var _ai_path: Array[int] = []
	var _theme_c: Color = Color("#eab308")

	func configure(nodes: Array, centers: Dictionary, visited: Array[int], last_cleared: int, available: Array[int], theme_c: Color, ai_path: Array[int] = []) -> void:
		_nodes = nodes
		_centers = centers
		_visited = visited
		_last_cleared = last_cleared
		_available = available
		_theme_c = theme_c
		_ai_path = ai_path.duplicate()
		queue_redraw()

	func _draw() -> void:
		for raw_n in _nodes:
			var n: Dictionary = raw_n
			var src_id: int = int(n.get("id", 0))
			if not _centers.has(src_id):
				continue
			var p1: Vector2 = _centers[src_id]
			for raw_to in n.get("next_ids", []):
				var dst_id: int = int(raw_to)
				if not _centers.has(dst_id):
					continue
				var p2: Vector2 = _centers[dst_id]
				var is_walked: bool = _visited.has(src_id) and _visited.has(dst_id)
				var is_active_edge: bool = (src_id == _last_cleared and _available.has(dst_id))
				var col: Color = Color(0.68, 0.62, 0.50, 0.34)
				var width: float = 2.6
				if is_walked:
					col = Color("#4ade80")
					width = 4.2
				elif is_active_edge:
					col = Color("#facc15")
					width = 4.0
				# 用纵向贝塞尔短虚线绘制经典《杀戮尖塔》羊皮纸爬塔路径
				var mid_y: float = (p1.y + p2.y) * 0.5
				var segs: int = 10
				for s in range(segs):
					if (not is_walked) and (s % 2 == 1):
						continue
					var t0: float = float(s) / float(segs)
					var t1: float = float(s + 1) / float(segs)
					var q0: Vector2 = _cubic_bezier(p1, Vector2(p1.x, mid_y), Vector2(p2.x, mid_y), p2, t0)
					var q1: Vector2 = _cubic_bezier(p1, Vector2(p1.x, mid_y), Vector2(p2.x, mid_y), p2, t1)
					draw_line(q0, q1, col, width, false)

		# 顶层覆盖：用电光青双层荧光马克笔顺滑勾画出整条 AI 推荐最优路线（从当前位置直达关底 Boss！）
		if _ai_path.size() >= 2:
			var glow_col := Color(0.13, 0.83, 0.93, 0.30)
			var core_col := Color("#22d3ee")
			for pi in range(_ai_path.size() - 1):
				var u_id: int = _ai_path[pi]
				var v_id: int = _ai_path[pi + 1]
				if not _centers.has(u_id) or not _centers.has(v_id):
					continue
				var a1: Vector2 = _centers[u_id]
				var a2: Vector2 = _centers[v_id]
				var mid_ay: float = (a1.y + a2.y) * 0.5
				var segs_a: int = 12
				var pts := PackedVector2Array()
				for sa in range(segs_a + 1):
					var ta: float = float(sa) / float(segs_a)
					pts.append(_cubic_bezier(a1, Vector2(a1.x, mid_ay), Vector2(a2.x, mid_ay), a2, ta))
				# 外层宽荧光笔晕 + 内层实心高亮画笔（严禁 antialiased=true，100% WebGL2 安全）
				draw_polyline(pts, glow_col, 11.0, false)
				draw_polyline(pts, core_col, 4.2, false)
				# 每段中点绘制朝向 Boss 的前进方向小箭头
				var mp: Vector2 = pts[int(segs_a / 2)]
				var mp_next: Vector2 = pts[mini(segs_a, int(segs_a / 2) + 1)]
				var dir_v: Vector2 = (mp_next - mp).normalized()
				if dir_v.length() > 0.1:
					var perp: Vector2 = Vector2(-dir_v.y, dir_v.x)
					var tip: Vector2 = mp + dir_v * 6.5
					var wing1: Vector2 = mp - dir_v * 4.5 + perp * 5.8
					var wing2: Vector2 = mp - dir_v * 4.5 - perp * 5.8
					draw_colored_polygon(PackedVector2Array([tip, wing1, wing2]), Color("#67e8f9"))

	func _cubic_bezier(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
		var u: float = 1.0 - t
		return (u * u * u) * p0 + (3.0 * u * u * t) * p1 + (3.0 * u * t * t) * p2 + (t * t * t) * p3


class _NodeGlyphIcon extends Control:
	## 1:1 复刻《杀戮尖塔》地图纯图标（普通怪/精英怪/Boss/火堆/商店/宝箱），彻底零文字！
	var _icon_type: String = "normal"
	var _sz: float = 68.0
	var _is_visited: bool = false
	var _is_avail: bool = false
	var _is_ai_path: bool = false
	var _is_ai_next: bool = false
	var _pulse: float = 0.0

	func _init(p_type: String, p_sz: float, p_visited: bool, p_avail: bool, p_ai_path: bool = false, p_ai_next: bool = false) -> void:
		_icon_type = p_type
		_sz = p_sz
		_is_visited = p_visited
		_is_avail = p_avail
		_is_ai_path = p_ai_path
		_is_ai_next = p_ai_next
		custom_minimum_size = Vector2(p_sz, p_sz)
		size = Vector2(p_sz, p_sz)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_pulse(v: float) -> void:
		_pulse = v
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.5)
		var r: float = minf(size.x, size.y) * 0.42
		var alpha: float = 1.0 if (_is_avail or _is_visited or _is_ai_path or _icon_type == "boss") else 0.72

		# AI 推荐路线手绘电光青马克圈（经过节点轻柔青圈，下一步推荐节点高亮青色脉冲双环！）
		if _is_ai_path and not _is_visited:
			if _is_ai_next:
				var ai_r: float = r + 6.0 + _pulse * 5.0
				draw_circle(c, r + 4.0, Color(0.13, 0.83, 0.93, 0.22 + _pulse * 0.14))
				draw_arc(c, ai_r, 0.0, TAU, 36, Color(0.13, 0.83, 0.93, 0.65 + _pulse * 0.35), 3.8, false)
			else:
				draw_circle(c, r + 2.5, Color(0.13, 0.83, 0.93, 0.12))
				draw_arc(c, r + 3.5, 0.0, TAU, 32, Color(0.13, 0.83, 0.93, 0.75), 2.8, false)

		# 可选节点：经典脉冲呼吸金光圆环
		if _is_avail:
			var ring_r: float = r + 4.0 + _pulse * 4.5
			draw_arc(c, ring_r, 0.0, TAU, 36, Color(0.99, 0.85, 0.25, 0.45 + _pulse * 0.55), 3.2, false)
			draw_circle(c, r + 2.0, Color(0.99, 0.85, 0.25, 0.14 + _pulse * 0.12))

		# 已通过节点：翡翠墨圈底衬
		if _is_visited:
			draw_arc(c, r + 3.0, 0.0, TAU, 32, Color("#4ade80"), 3.0, false)

		match _icon_type:
			"normal":
				# 普通怪物：经典《杀戮尖塔》怪物骷髅头
				var skull_c := Color(0.92, 0.90, 0.84, alpha)
				var dark_c := Color(0.10, 0.09, 0.08, alpha)
				draw_circle(c + Vector2(0, -3), r * 0.62, skull_c)
				draw_rect(Rect2(c + Vector2(-r * 0.34, r * 0.20), Vector2(r * 0.68, r * 0.34)), skull_c, true)
				draw_circle(c + Vector2(-r * 0.23, -r * 0.08), r * 0.17, dark_c)
				draw_circle(c + Vector2(r * 0.23, -r * 0.08), r * 0.17, dark_c)
				draw_line(c + Vector2(-r * 0.14, r * 0.34), c + Vector2(-r * 0.14, r * 0.52), dark_c, 2.0, false)
				draw_line(c + Vector2(0, r * 0.34), c + Vector2(0, r * 0.52), dark_c, 2.0, false)
				draw_line(c + Vector2(r * 0.14, r * 0.34), c + Vector2(r * 0.14, r * 0.52), dark_c, 2.0, false)
			"elite":
				# 精英怪物：经典《杀戮尖塔》双角獠牙恶魔头骨（烈焰赤金，一眼区分普通怪）
				var horn_c := Color(0.98, 0.58, 0.12, alpha)
				var face_c := Color(0.96, 0.26, 0.24, alpha)
				var eye_c := Color(1.0, 0.94, 0.45, alpha)
				# 左右弯曲牛角
				var lh := PackedVector2Array([
					c + Vector2(-r * 0.42, -r * 0.26), c + Vector2(-r * 0.95, -r * 0.90),
					c + Vector2(-r * 0.32, -r * 0.58)
				])
				var rh := PackedVector2Array([
					c + Vector2(r * 0.42, -r * 0.26), c + Vector2(r * 0.95, -r * 0.90),
					c + Vector2(r * 0.32, -r * 0.58)
				])
				draw_colored_polygon(lh, horn_c)
				draw_colored_polygon(rh, horn_c)
				# 恶魔头骨主体
				draw_circle(c + Vector2(0, -1), r * 0.64, face_c)
				draw_rect(Rect2(c + Vector2(-r * 0.36, r * 0.24), Vector2(r * 0.72, r * 0.34)), face_c, true)
				# 炽热双眼
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-r * 0.36, -r * 0.18), c + Vector2(-r * 0.08, -r * 0.04), c + Vector2(-r * 0.28, r * 0.06)
				]), eye_c)
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(r * 0.36, -r * 0.18), c + Vector2(r * 0.08, -r * 0.04), c + Vector2(r * 0.28, r * 0.06)
				]), eye_c)
			"boss":
				# 守关 BOSS：巨型王冠巨兽徽记
				var crown_c := Color(0.98, 0.78, 0.18, alpha)
				var boss_c := Color(0.86, 0.16, 0.22, alpha)
				var dark_c := Color(0.08, 0.05, 0.06, alpha)
				var crown := PackedVector2Array([
					c + Vector2(-r * 0.68, -r * 0.28), c + Vector2(-r * 0.56, -r * 0.88),
					c + Vector2(-r * 0.22, -r * 0.52), c + Vector2(0, -r * 0.96),
					c + Vector2(r * 0.22, -r * 0.52), c + Vector2(r * 0.56, -r * 0.88),
					c + Vector2(r * 0.68, -r * 0.28)
				])
				draw_colored_polygon(crown, crown_c)
				draw_circle(c + Vector2(0, r * 0.08), r * 0.68, boss_c)
				draw_arc(c + Vector2(0, r * 0.08), r * 0.68, 0.0, TAU, 36, crown_c, 3.0, false)
				draw_circle(c + Vector2(-r * 0.24, r * 0.02), r * 0.16, Color("#fef08a"))
				draw_circle(c + Vector2(r * 0.24, r * 0.02), r * 0.16, Color("#fef08a"))
				draw_circle(c + Vector2(-r * 0.24, r * 0.02), r * 0.07, dark_c)
				draw_circle(c + Vector2(r * 0.24, r * 0.02), r * 0.07, dark_c)
			"rest":
				# 火堆（营火）：木柴 + 熊熊烈焰
				draw_line(c + Vector2(-r * 0.56, r * 0.54), c + Vector2(r * 0.56, r * 0.28), Color(0.60, 0.32, 0.10, alpha), 5.0, false)
				draw_line(c + Vector2(-r * 0.56, r * 0.28), c + Vector2(r * 0.56, r * 0.54), Color(0.74, 0.40, 0.12, alpha), 5.0, false)
				var outer := PackedVector2Array([
					c + Vector2(0, -r * 0.78), c + Vector2(r * 0.48, -r * 0.08), c + Vector2(r * 0.36, r * 0.34),
					c + Vector2(0, r * 0.44), c + Vector2(-r * 0.36, r * 0.34), c + Vector2(-r * 0.48, -r * 0.08)
				])
				draw_colored_polygon(outer, Color(0.98, 0.45, 0.10, alpha))
				var inner := PackedVector2Array([
					c + Vector2(0, -r * 0.42), c + Vector2(r * 0.24, r * 0.06), c + Vector2(0, r * 0.36), c + Vector2(-r * 0.24, r * 0.06)
				])
				draw_colored_polygon(inner, Color(1.0, 0.94, 0.48, alpha))
			"shop":
				# 商店：金色钱袋 / 双金币
				draw_circle(c + Vector2(-r * 0.16, r * 0.10), r * 0.50, Color(0.80, 0.54, 0.04, alpha))
				draw_circle(c + Vector2(r * 0.16, -r * 0.08), r * 0.54, Color(0.98, 0.80, 0.10, alpha))
				draw_circle(c + Vector2(r * 0.16, -r * 0.08), r * 0.34, Color(1.0, 0.95, 0.55, alpha))
				draw_rect(Rect2(c + Vector2(r * 0.08, -r * 0.26), Vector2(r * 0.16, r * 0.36)), Color(0.72, 0.42, 0.04, alpha), true)
			"event":
				# 神秘事件：青紫秘银发光「?」问号徽章（对齐 STS2 未知房间）
				var ev_col := Color(0.56, 0.36, 0.96, alpha)
				var ev_hi := Color(0.84, 0.72, 1.0, alpha)
				draw_circle(c, r * 0.74, Color(0.14, 0.08, 0.28, alpha * 0.88))
				draw_arc(c, r * 0.74, 0.0, TAU, 28, ev_col, 2.6)
				# 手绘高辨识度问号弧线 + 底部圆点（纯线段/圆形，零 antialiased=true 保证 WebGL2 安全）
				draw_arc(c + Vector2(0.0, -r * 0.18), r * 0.26, PI * 0.92, TAU + PI * 0.25, 16, ev_hi, 3.2)
				draw_line(c + Vector2(r * 0.16, r * 0.02), c + Vector2(0.0, r * 0.22), ev_hi, 3.2)
				draw_circle(c + Vector2(0.0, r * 0.42), r * 0.11, ev_hi)
			"treasure":
				# 宝箱：海蓝鎏金宝箱
				draw_rect(Rect2(c + Vector2(-r * 0.60, -r * 0.28), Vector2(r * 1.20, r * 0.82)), Color(0.04, 0.44, 0.68, alpha), true)
				draw_rect(Rect2(c + Vector2(-r * 0.60, -r * 0.50), Vector2(r * 1.20, r * 0.32)), Color(0.22, 0.74, 0.97, alpha), true)
				draw_rect(Rect2(c + Vector2(-r * 0.60, -r * 0.50), Vector2(r * 1.20, r * 1.04)), Color(0.99, 0.88, 0.28, alpha), false, 2.4)
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -r * 0.26), c + Vector2(r * 0.22, -r * 0.04), c + Vector2(0, r * 0.22), c + Vector2(-r * 0.22, -r * 0.04)
				]), Color(1.0, 0.95, 0.55, alpha))
			_:
				draw_circle(c, r * 0.5, Color(0.75, 0.75, 0.75, alpha))

		# 已通关对勾覆盖标记
		if _is_visited:
			draw_line(c + Vector2(-r * 0.42, r * 0.08), c + Vector2(-r * 0.10, r * 0.40), Color("#4ade80"), 4.2, false)
			draw_line(c + Vector2(-r * 0.10, r * 0.40), c + Vector2(r * 0.50, -r * 0.34), Color("#4ade80"), 4.2, false)


class _MapDoodleCanvas extends Control:
	## 《杀戮尖塔 2》风格地图手绘路线规划层：
	## - 支持画笔丝滑手绘、分段精准橡皮擦、双指滚屏、撤销栈与一键清空；
	## - 常规模式下支持桌面鼠标右键直接画笔、中键直接擦除；
	## - 全程禁用 antialiased=true，100% 兼容移动端 WebGL2。
	signal strokes_changed()

	const TOOL_NONE: int = 0
	const TOOL_PEN: int = 1
	const TOOL_ERASER: int = 2
	const MIN_SAMPLE_DIST: float = 4.5
	const ERASER_RADIUS: float = 26.0
	const MAX_UNDO_STEPS: int = 30
	const DEFAULT_STROKE_WIDTH: float = 4.6

	var _map_scroll: TouchScrollContainer = null
	var _allow_input_cb: Callable = Callable()
	var _active_tool: int = TOOL_NONE
	var _pen_color: Color = Color("#ef4444")

	var _strokes: Array[Dictionary] = []
	var _undo_stack: Array[Array] = []

	var _drawing_active: bool = false
	var _erasing_active: bool = false
	var _erased_any_in_gesture: bool = false
	var _gesture_is_shortcut: bool = false
	var _active_stroke_points: PackedVector2Array = PackedVector2Array()
	var _stroke_start_msec: int = 0
	var _eraser_cursor_pos: Vector2 = Vector2(-9999.0, -9999.0)
	var _show_eraser_cursor: bool = false

	# 触屏多指跟踪（支持画笔/橡皮态下双指平滑滚屏 + 防 emulate_mouse_from_touch 双触发）
	var _touch_points: Dictionary = {} # touch_index -> global Vector2
	var _two_finger_scrolling: bool = false
	var _last_pinch_mid: Vector2 = Vector2.ZERO
	var _last_touch_msec: int = -10000

	func setup_refs(scroll_ref: TouchScrollContainer, allow_cb: Callable) -> void:
		_map_scroll = scroll_ref
		_allow_input_cb = allow_cb

	func set_active_tool(tool: int, pen_color: Color) -> void:
		_active_tool = tool
		_pen_color = pen_color
		_finish_all_gestures()
		mouse_filter = Control.MOUSE_FILTER_STOP if _active_tool != TOOL_NONE else Control.MOUSE_FILTER_IGNORE
		if _active_tool == TOOL_PEN:
			mouse_default_cursor_shape = Control.CURSOR_CROSS
		elif _active_tool == TOOL_ERASER:
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		else:
			mouse_default_cursor_shape = Control.CURSOR_ARROW
		_show_eraser_cursor = false
		queue_redraw()

	func get_stroke_count() -> int:
		return _strokes.size()

	func can_undo() -> bool:
		return not _undo_stack.is_empty()

	func export_strokes() -> Array[Dictionary]:
		return _clone_strokes(_strokes)

	func load_strokes(saved: Array) -> void:
		_finish_all_gestures()
		_strokes.clear()
		_undo_stack.clear()
		for item in saved:
			if item is Dictionary:
				var pts_raw: Variant = (item as Dictionary).get("points", PackedVector2Array())
				var pts := PackedVector2Array()
				if pts_raw is PackedVector2Array:
					pts = (pts_raw as PackedVector2Array).duplicate()
				elif pts_raw is Array:
					for p in pts_raw:
						if p is Vector2:
							pts.append(p)
				if not pts.is_empty():
					_strokes.append({
						"color": (item as Dictionary).get("color", Color("#ef4444")),
						"width": float((item as Dictionary).get("width", DEFAULT_STROKE_WIDTH)),
						"points": pts
					})
		queue_redraw()

	func add_stroke_programmatic(points: Array[Vector2], color: Color, width: float = DEFAULT_STROKE_WIDTH) -> void:
		if points.is_empty():
			return
		_push_undo_snapshot()
		var pva := PackedVector2Array()
		for p in points:
			pva.append(p)
		_strokes.append({"color": color, "width": width, "points": pva})
		queue_redraw()
		strokes_changed.emit()

	func erase_at_programmatic(local_pos: Vector2, radius: float = ERASER_RADIUS) -> bool:
		var snap: Array[Dictionary] = _clone_strokes(_strokes)
		if _erase_at_local(local_pos, radius):
			_push_undo_snapshot_raw(snap)
			queue_redraw()
			strokes_changed.emit()
			return true
		return false

	func undo() -> bool:
		if _undo_stack.is_empty():
			return false
		_finish_all_gestures()
		var prev: Array = _undo_stack.pop_back()
		_strokes = _clone_strokes(prev)
		queue_redraw()
		strokes_changed.emit()
		return true

	func clear_all() -> void:
		if _strokes.is_empty():
			return
		_finish_all_gestures()
		_push_undo_snapshot()
		_strokes.clear()
		queue_redraw()
		strokes_changed.emit()

	func _push_undo_snapshot() -> void:
		_push_undo_snapshot_raw(_clone_strokes(_strokes))

	func _push_undo_snapshot_raw(snap: Array[Dictionary]) -> void:
		_undo_stack.append(snap)
		if _undo_stack.size() > MAX_UNDO_STEPS:
			_undo_stack.pop_front()

	func _clone_strokes(src: Array) -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		for item in src:
			if item is Dictionary:
				var d: Dictionary = item
				var pts: PackedVector2Array = d.get("points", PackedVector2Array())
				out.append({
					"color": d.get("color", Color("#ef4444")),
					"width": float(d.get("width", DEFAULT_STROKE_WIDTH)),
					"points": pts.duplicate()
				})
		return out

	func _finish_all_gestures() -> void:
		_drawing_active = false
		_erasing_active = false
		_erased_any_in_gesture = false
		_gesture_is_shortcut = false
		_active_stroke_points = PackedVector2Array()
		_touch_points.clear()
		_two_finger_scrolling = false
		_show_eraser_cursor = false

	func _is_allowed_in_scroll_viewport(global_pos: Vector2) -> bool:
		if not is_visible_in_tree():
			return false
		if _allow_input_cb.is_valid() and not bool(_allow_input_cb.call(global_pos)):
			return false
		if _map_scroll != null:
			return _map_scroll.get_global_rect().has_point(global_pos)
		return get_global_rect().has_point(global_pos)

	func _global_to_canvas_local(global_pos: Vector2) -> Vector2:
		return get_global_transform_with_canvas().affine_inverse() * global_pos

	func _input(event: InputEvent) -> void:
		if not is_visible_in_tree():
			return

		# 桌面端快捷手势（常规模式下：右键随时画笔、中键随时橡皮擦，与《杀戮尖塔 2》PC 原版完全一致！）
		if _active_tool == TOOL_NONE:
			if event is InputEventMouseButton:
				var mb: InputEventMouseButton = event
				if mb.button_index == MOUSE_BUTTON_RIGHT:
					if mb.pressed and _is_allowed_in_scroll_viewport(mb.global_position):
						_gesture_is_shortcut = true
						_begin_pen_stroke(_global_to_canvas_local(mb.global_position))
						get_viewport().set_input_as_handled()
					elif not mb.pressed and _drawing_active and _gesture_is_shortcut:
						_end_pen_stroke()
						_gesture_is_shortcut = false
						get_viewport().set_input_as_handled()
				elif mb.button_index == MOUSE_BUTTON_MIDDLE:
					if mb.pressed and _is_allowed_in_scroll_viewport(mb.global_position):
						_gesture_is_shortcut = true
						_begin_eraser_gesture(_global_to_canvas_local(mb.global_position))
						get_viewport().set_input_as_handled()
					elif not mb.pressed and _erasing_active and _gesture_is_shortcut:
						_end_eraser_gesture()
						_gesture_is_shortcut = false
						get_viewport().set_input_as_handled()
			elif event is InputEventMouseMotion and _gesture_is_shortcut:
				var mm: InputEventMouseMotion = event
				var lp: Vector2 = _global_to_canvas_local(mm.global_position)
				if _drawing_active:
					_append_pen_point(lp)
					get_viewport().set_input_as_handled()
				elif _erasing_active:
					_continue_eraser_gesture(lp)
					get_viewport().set_input_as_handled()
			return

		# 激活画笔 / 橡皮模式下的多指触屏支持（单指画/擦，双指平滑滚屏）
		if event is InputEventScreenTouch:
			var st: InputEventScreenTouch = event
			_last_touch_msec = Time.get_ticks_msec()
			if st.pressed:
				if not _is_allowed_in_scroll_viewport(st.position) and _touch_points.is_empty():
					return
				_touch_points[st.index] = st.position
				if _touch_points.size() >= 2:
					# 第二根手指落下：取消刚刚误落下的半截短笔画，切入双指丝滑滚屏！
					if _drawing_active and (Time.get_ticks_msec() - _stroke_start_msec < 260 or _active_stroke_points.size() <= 4):
						_active_stroke_points = PackedVector2Array()
						_drawing_active = false
					elif _drawing_active:
						_end_pen_stroke()
					if _erasing_active:
						_end_eraser_gesture()
					_two_finger_scrolling = true
					_last_pinch_mid = _compute_touch_midpoint()
					queue_redraw()
					get_viewport().set_input_as_handled()
				elif _touch_points.size() == 1 and not _two_finger_scrolling:
					var lp_t: Vector2 = _global_to_canvas_local(st.position)
					if _active_tool == TOOL_PEN:
						_begin_pen_stroke(lp_t)
					elif _active_tool == TOOL_ERASER:
						_begin_eraser_gesture(lp_t)
					get_viewport().set_input_as_handled()
			else:
				_touch_points.erase(st.index)
				if _two_finger_scrolling:
					if _touch_points.is_empty():
						_two_finger_scrolling = false
					get_viewport().set_input_as_handled()
				else:
					if _drawing_active:
						_end_pen_stroke()
						get_viewport().set_input_as_handled()
					elif _erasing_active:
						_end_eraser_gesture()
						get_viewport().set_input_as_handled()
			return

		if event is InputEventScreenDrag:
			var sd: InputEventScreenDrag = event
			_last_touch_msec = Time.get_ticks_msec()
			if not _touch_points.has(sd.index):
				return
			_touch_points[sd.index] = sd.position
			if _two_finger_scrolling:
				if _touch_points.size() >= 2:
					var mid_now: Vector2 = _compute_touch_midpoint()
					var delta_mid: Vector2 = mid_now - _last_pinch_mid
					_last_pinch_mid = mid_now
					if _map_scroll != null:
						_map_scroll.scroll_by_delta(delta_mid)
				get_viewport().set_input_as_handled()
			else:
				var lp_d: Vector2 = _global_to_canvas_local(sd.position)
				if _drawing_active:
					_append_pen_point(lp_d)
					get_viewport().set_input_as_handled()
				elif _erasing_active:
					_continue_eraser_gesture(lp_d)
					get_viewport().set_input_as_handled()
			return

	func _gui_input(event: InputEvent) -> void:
		if _active_tool == TOOL_NONE:
			return
		# 过滤刚触发原生触屏后的 emulate_mouse_from_touch，防止重复画点
		if not _touch_points.is_empty() or (Time.get_ticks_msec() - _last_touch_msec) < 90:
			return
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					if _active_tool == TOOL_PEN:
						_begin_pen_stroke(mb.position)
					elif _active_tool == TOOL_ERASER:
						_begin_eraser_gesture(mb.position)
					accept_event()
				else:
					if _drawing_active:
						_end_pen_stroke()
						accept_event()
					elif _erasing_active:
						_end_eraser_gesture()
						accept_event()
		elif event is InputEventMouseMotion:
			var mm: InputEventMouseMotion = event
			if _active_tool == TOOL_ERASER:
				_eraser_cursor_pos = mm.position
				_show_eraser_cursor = true
				queue_redraw()
			if _drawing_active:
				_append_pen_point(mm.position)
				accept_event()
			elif _erasing_active:
				_continue_eraser_gesture(mm.position)
				accept_event()

	func _compute_touch_midpoint() -> Vector2:
		if _touch_points.is_empty():
			return Vector2.ZERO
		var acc := Vector2.ZERO
		for v in _touch_points.values():
			acc += (v as Vector2)
		return acc / float(_touch_points.size())

	func _begin_pen_stroke(local_pos: Vector2) -> void:
		_drawing_active = true
		_erasing_active = false
		_show_eraser_cursor = false
		_stroke_start_msec = Time.get_ticks_msec()
		_active_stroke_points = PackedVector2Array([local_pos])
		queue_redraw()

	func _append_pen_point(local_pos: Vector2) -> void:
		if not _drawing_active:
			return
		if _active_stroke_points.is_empty() or _active_stroke_points[_active_stroke_points.size() - 1].distance_to(local_pos) >= MIN_SAMPLE_DIST:
			_active_stroke_points.append(local_pos)
			queue_redraw()

	func _end_pen_stroke() -> void:
		if not _drawing_active:
			return
		_drawing_active = false
		if not _active_stroke_points.is_empty():
			_push_undo_snapshot()
			_strokes.append({
				"color": _pen_color,
				"width": DEFAULT_STROKE_WIDTH,
				"points": _active_stroke_points.duplicate()
			})
			_active_stroke_points = PackedVector2Array()
			queue_redraw()
			strokes_changed.emit()

	func _begin_eraser_gesture(local_pos: Vector2) -> void:
		_erasing_active = true
		_drawing_active = false
		_erased_any_in_gesture = false
		_eraser_cursor_pos = local_pos
		_show_eraser_cursor = true
		var pre_snap: Array[Dictionary] = _clone_strokes(_strokes)
		if _erase_at_local(local_pos, ERASER_RADIUS):
			_push_undo_snapshot_raw(pre_snap)
			_erased_any_in_gesture = true
			strokes_changed.emit()
		queue_redraw()

	func _continue_eraser_gesture(local_pos: Vector2) -> void:
		if not _erasing_active:
			return
		_eraser_cursor_pos = local_pos
		_show_eraser_cursor = true
		if not _erased_any_in_gesture:
			var pre_snap: Array[Dictionary] = _clone_strokes(_strokes)
			if _erase_at_local(local_pos, ERASER_RADIUS):
				_push_undo_snapshot_raw(pre_snap)
				_erased_any_in_gesture = true
				strokes_changed.emit()
		else:
			if _erase_at_local(local_pos, ERASER_RADIUS):
				strokes_changed.emit()
		queue_redraw()

	func _end_eraser_gesture() -> void:
		_erasing_active = false
		_erased_any_in_gesture = false
		if _active_tool != TOOL_ERASER:
			_show_eraser_cursor = false
		queue_redraw()

	func _erase_at_local(pos: Vector2, radius: float) -> bool:
		## 精准分段橡皮擦：擦掉距离橡皮圆心 <= radius 的笔画点与线段，将长笔画平滑拆分为多段！
		if _strokes.is_empty():
			return false
		var changed: bool = false
		var next_strokes: Array[Dictionary] = []
		for item in _strokes:
			var pts: PackedVector2Array = item.get("points", PackedVector2Array())
			var col: Color = item.get("color", Color("#ef4444"))
			var w: float = float(item.get("width", DEFAULT_STROKE_WIDTH))
			if pts.is_empty():
				changed = true
				continue
			if pts.size() == 1:
				if pts[0].distance_to(pos) <= radius:
					changed = true
				else:
					next_strokes.append(item)
				continue

			# 检查该笔画是否被擦到（包含点距与线段最近距检测，避免快拖跨过长线段漏擦）
			var stroke_hit: bool = false
			for i in range(pts.size()):
				if pts[i].distance_to(pos) <= radius:
					stroke_hit = true
					break
				if i + 1 < pts.size():
					var closest: Vector2 = Geometry2D.get_closest_point_to_segment(pos, pts[i], pts[i + 1])
					if closest.distance_to(pos) <= radius:
						stroke_hit = true
						break
			if not stroke_hit:
				next_strokes.append(item)
				continue

			changed = true
			var current_seg := PackedVector2Array()
			for i in range(pts.size()):
				var p_keep: bool = pts[i].distance_to(pos) > radius
				if p_keep:
					if not current_seg.is_empty():
						var prev_p: Vector2 = current_seg[current_seg.size() - 1]
						if Geometry2D.get_closest_point_to_segment(pos, prev_p, pts[i]).distance_to(pos) <= radius:
							if current_seg.size() >= 2:
								next_strokes.append({"color": col, "width": w, "points": current_seg})
							current_seg = PackedVector2Array([pts[i]])
						else:
							current_seg.append(pts[i])
					else:
						current_seg.append(pts[i])
				else:
					if current_seg.size() >= 2:
						next_strokes.append({"color": col, "width": w, "points": current_seg})
					current_seg = PackedVector2Array()
			if current_seg.size() >= 2:
				next_strokes.append({"color": col, "width": w, "points": current_seg})

		if changed:
			_strokes = next_strokes
		return changed

	func _draw() -> void:
		for item in _strokes:
			_draw_one_stroke(item.get("points", PackedVector2Array()), item.get("color", Color("#ef4444")), float(item.get("width", DEFAULT_STROKE_WIDTH)))
		if _drawing_active and not _active_stroke_points.is_empty():
			_draw_one_stroke(_active_stroke_points, _pen_color, DEFAULT_STROKE_WIDTH)
		if _show_eraser_cursor:
			draw_circle(_eraser_cursor_pos, ERASER_RADIUS, Color(0.75, 0.90, 1.0, 0.14))
			draw_arc(_eraser_cursor_pos, ERASER_RADIUS, 0.0, TAU, 28, Color(0.85, 0.95, 1.0, 0.85), 2.2, false)

	func _draw_one_stroke(pts: PackedVector2Array, col: Color, width: float) -> void:
		var n: int = pts.size()
		if n <= 0:
			return
		var ink_c := Color(col.r, col.g, col.b, 0.88)
		var shadow_c := Color(0.05, 0.03, 0.02, 0.42)
		var r_main: float = width * 0.5
		var r_sh: float = (width + 2.6) * 0.5
		if n == 1:
			draw_circle(pts[0], r_sh + 1.0, shadow_c)
			draw_circle(pts[0], r_main + 1.0, ink_c)
			return
		# 第一遍：柔和暗边底衬（使笔迹在羊皮纸与彩色节点图标上都清晰锐利）
		for i in range(n - 1):
			draw_line(pts[i], pts[i + 1], shadow_c, width + 2.6, false)
		# 第二遍：饱满圆润主墨迹 + 端点/拐点圆帽（无 WebGL2 antialiased 风险）
		draw_circle(pts[0], r_main, ink_c)
		for i in range(n - 1):
			draw_line(pts[i], pts[i + 1], ink_c, width, false)
			draw_circle(pts[i + 1], r_main, ink_c)


class _MapToolButton extends Button:
	## 地图右侧悬浮矢量图标按钮（画笔 / 橡皮 / 撤销 / 清空）
	var _kind: String = "pen"
	var _caption: String = ""
	var _accent: Color = Color("#ef4444")
	var _active: bool = false

	func _init(p_kind: String, p_caption: String, p_accent: Color) -> void:
		_kind = p_kind
		_caption = p_caption
		_accent = p_accent
		custom_minimum_size = Vector2(48.0, 50.0)
		size = Vector2(48.0, 50.0)
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var empty_st := StyleBoxEmpty.new()
		add_theme_stylebox_override("normal", empty_st)
		add_theme_stylebox_override("hover", empty_st)
		add_theme_stylebox_override("pressed", empty_st)
		add_theme_stylebox_override("disabled", empty_st)
		add_theme_stylebox_override("focus", empty_st)

	func set_active(v: bool) -> void:
		_active = v
		queue_redraw()

	func set_accent_color(c: Color) -> void:
		_accent = c
		queue_redraw()

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var bg_c: Color = Color(0.18, 0.15, 0.10, 0.96) if _active else (Color(0.13, 0.15, 0.21, 0.90) if is_hovered() and not disabled else Color(0.09, 0.11, 0.15, 0.78))
		var rim_c: Color = Color("#fde047") if _active else (_accent.darkened(0.20) if not disabled else Color(0.32, 0.36, 0.44, 0.45))
		draw_rect(rect, bg_c, true)
		draw_rect(rect.grow(-1.0), rim_c, false, 2.4 if _active else 1.4)

		var alpha: float = 0.36 if disabled else 1.0
		var c := Vector2(size.x * 0.5, 19.0)
		match _kind:
			"pen":
				# 手绘倾斜蘸水钢笔/羽笔矢量图标
				var body_poly := PackedVector2Array([
					c + Vector2(-7, 5), c + Vector2(6, -8),
					c + Vector2(11, -3), c + Vector2(-2, 10)
				])
				draw_colored_polygon(body_poly, Color(0.92, 0.86, 0.72, alpha))
				var tip_poly := PackedVector2Array([
					c + Vector2(-7, 5), c + Vector2(-2, 10), c + Vector2(-11, 12)
				])
				draw_colored_polygon(tip_poly, Color(_accent.r, _accent.g, _accent.b, alpha))
				draw_line(c + Vector2(3, -5), c + Vector2(8, 0), Color(0.30, 0.22, 0.12, alpha), 2.0, false)
				draw_circle(c + Vector2(-11, 12), 2.2, Color(_accent.r, _accent.g, _accent.b, alpha))
			"eraser":
				# 倾斜经典双色橡皮擦矢量图标
				var pink_poly := PackedVector2Array([
					c + Vector2(-10, 2), c + Vector2(-1, -7),
					c + Vector2(6, 0), c + Vector2(-3, 9)
				])
				draw_colored_polygon(pink_poly, Color(0.96, 0.62, 0.72, alpha))
				var sleeve_poly := PackedVector2Array([
					c + Vector2(-1, -7), c + Vector2(5, -13),
					c + Vector2(12, -6), c + Vector2(6, 0)
				])
				draw_colored_polygon(sleeve_poly, Color(0.24, 0.68, 0.96, alpha))
				draw_line(c + Vector2(-12, 11), c + Vector2(10, 11), Color(0.82, 0.90, 0.98, alpha * 0.75), 2.0, false)
			"undo":
				# 左弯撤销回退箭头
				draw_arc(c + Vector2(2, 3), 8.5, -PI * 0.85, PI * 0.35, 16, Color(0.98, 0.88, 0.42, alpha), 2.6, false)
				var arrow := PackedVector2Array([
					c + Vector2(-10, -2), c + Vector2(-3, -7), c + Vector2(-3, 2)
				])
				draw_colored_polygon(arrow, Color(0.98, 0.88, 0.42, alpha))
			"clear":
				# 简洁垃圾桶清扫图标
				var lc := Color(0.96, 0.52, 0.52, alpha)
				draw_line(c + Vector2(-9, -6), c + Vector2(9, -6), lc, 2.4, false)
				draw_rect(Rect2(c + Vector2(-3, -10), Vector2(6, 4)), lc, false, 1.8)
				draw_rect(Rect2(c + Vector2(-7, -5), Vector2(14, 15)), lc, false, 2.0)
				draw_line(c + Vector2(-2.5, -2), c + Vector2(-2.5, 7), lc, 1.8, false)
				draw_line(c + Vector2(2.5, -2), c + Vector2(2.5, 7), lc, 1.8, false)

		var font: Font = get_theme_default_font()
		if font != null and not _caption.is_empty():
			var txt_c: Color = Color("#fde047") if _active else Color(0.88, 0.91, 0.96, alpha)
			draw_string(font, Vector2(0.0, size.y - 5.0), _caption, HORIZONTAL_ALIGNMENT_CENTER, size.x, 10, txt_c)


class _ColorSwatchButton extends Button:
	## 笔色切换圆点按钮
	var _col: Color = Color("#ef4444")
	var _selected: bool = false

	func _init(p_col: Color, p_sel: bool) -> void:
		_col = p_col
		_selected = p_sel
		custom_minimum_size = Vector2(28.0, 28.0)
		size = Vector2(28.0, 28.0)
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var empty_st := StyleBoxEmpty.new()
		add_theme_stylebox_override("normal", empty_st)
		add_theme_stylebox_override("hover", empty_st)
		add_theme_stylebox_override("pressed", empty_st)
		add_theme_stylebox_override("focus", empty_st)

	func set_selected(v: bool) -> void:
		_selected = v
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		if _selected:
			draw_arc(c, 12.5, 0.0, TAU, 24, Color("#fde047"), 2.4, false)
		draw_circle(c, 9.5, _col)
		draw_arc(c, 9.5, 0.0, TAU, 20, Color(1.0, 1.0, 1.0, 0.72), 1.2, false)
