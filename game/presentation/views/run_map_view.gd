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
signal reenter_last_room_requested()
signal return_to_draft_requested()
signal close_peek_requested()

const NODE_SIZE: float = 64.0
const BOSS_SIZE: float = 118.0
const FLOOR_STEP: float = 106.0
const MAP_PAD_TOP: float = 76.0
const MAP_PAD_BOTTOM: float = 96.0

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _synergy_svc: CardSynergyService = null
var _active_role_id: String = ""
var _allowed_card_pools: Array[String] = CardSynergyService.STANDARD_ALLOWED_POOLS.duplicate()

var _graph: Dictionary = {}
var _visited_ids: Array[int] = []
var _last_cleared_id: int = -1
var _reenterable_node_id: int = -1
var _reenterable_kind: String = ""
var _available_ids: Array[int] = []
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
var _enter_btn: Button = null
var _active_node_panel: Control = null
var _node_glyphs_by_id: Dictionary = {}
var _node_centers_by_id: Dictionary = {}
var _node_cards: Array[Control] = []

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
		var card := _make_selectable_choice_tile(
			str(opt_copy.get("title", "祝福")),
			str(opt_copy.get("desc", "")),
			accent,
			Vector2(276, 196),
			func() -> void: _select_growth_option(i)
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
	_treasure_subtitle.text = "+%dG" % gold_bonus
	for c in _treasure_body.get_children():
		c.queue_free()

	var choices_row := HBoxContainer.new()
	choices_row.alignment = BoxContainer.ALIGNMENT_CENTER
	choices_row.add_theme_constant_override("separation", 28)
	_treasure_body.add_child(choices_row)

	var opt1 := _make_selectable_choice_tile(
		"遗迹秘匣",
		"5 选 1 蓝/金卡",
		Color("#38bdf8"),
		Vector2(276, 174),
		func() -> void: _select_treasure_choice(0)
	)
	choices_row.add_child(opt1)
	_treasure_choice_panels.append(opt1)

	var opt2 := _make_selectable_choice_tile(
		"生命泉水",
		"最大生命 +6 · 回复 22",
		Color("#4ade80"),
		Vector2(276, 174),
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
	var accents: Array[Color] = [Color("#38bdf8"), Color("#4ade80")]
	for i in range(_treasure_choice_panels.size()):
		var p: PanelContainer = _treasure_choice_panels[i]
		var is_sel: bool = (i == idx)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.11, 0.16, 0.24, 0.96) if is_sel else Color(0.06, 0.08, 0.13, 0.84)
		st.border_color = Color("#fde047") if is_sel else accents[i].darkened(0.25)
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
	_treasure_subtitle.text = ""
	_treasure_picked_entry = ""
	_treasure_card_views.clear()

	var rng := SeededRNG.new(seed_value)
	var rolled: Array[Dictionary] = CardRewardService.roll_reward_cards(_card_db, rng, 3, _difficulty_level, 5, _deck_ids, _synergy_svc, _active_role_id, true, false, _allowed_card_pools)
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
		cv.set_cluster_tier_badge(str(item.get("source_tier", "")))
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


func _make_selectable_choice_tile(title: String, desc: String, accent: Color, min_sz: Vector2, on_select: Callable) -> PanelContainer:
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
	m.add_theme_constant_override("margin_left", 18)
	m.add_theme_constant_override("margin_right", 18)
	m.add_theme_constant_override("margin_top", 18)
	m.add_theme_constant_override("margin_bottom", 18)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(m)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(vb)

	var tl := Label.new()
	tl.text = title
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 22)
	tl.add_theme_color_override("font_color", accent.lightened(0.20))
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(tl)

	var dl := Label.new()
	dl.text = desc
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dl.add_theme_font_size_override("font_size", 15)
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


func should_enable_fullscreen_hotspot() -> bool:
	if not visible:
		return false
	var has_full_modal: bool = (_deck_overlay != null and _deck_overlay.visible) or (_growth_overlay != null and _growth_overlay.visible) or (_treasure_overlay != null and _treasure_overlay.visible)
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

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	_reenter_room_btn = _make_btn("返回商店", Vector2(106, 30), Color("#78350f"), Color("#fde047"))
	_reenter_room_btn.add_theme_font_size_override("font_size", 13)
	_reenter_room_btn.visible = false
	_reenter_room_btn.pressed.connect(func() -> void: reenter_last_room_requested.emit())
	top_bar.add_child(_reenter_room_btn)

	_deck_btn = _make_btn("卡组(10)", Vector2(88, 30), Color("#1e293b"), Color("#60a5fa"))
	_deck_btn.add_theme_font_size_override("font_size", 13)
	_deck_btn.pressed.connect(_open_deck_modal)
	top_bar.add_child(_deck_btn)

	_back_btn = _make_btn("返回", Vector2(68, 30), Color("#291a20"), Color("#94a3b8"))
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

	var treasure_retry_btn := _make_btn("重选", Vector2(94, 38), Color("#78350f"), Color("#fbbf24"))
	treasure_retry_btn.anchor_left = 1.0
	treasure_retry_btn.anchor_right = 1.0
	treasure_retry_btn.anchor_top = 0.0
	treasure_retry_btn.anchor_bottom = 0.0
	treasure_retry_btn.offset_left = -122.0
	treasure_retry_btn.offset_right = -28.0
	treasure_retry_btn.offset_top = 20.0
	treasure_retry_btn.offset_bottom = 58.0
	treasure_retry_btn.add_theme_font_size_override("font_size", 15)
	treasure_retry_btn.pressed.connect(func() -> void:
		open_treasure_overlay(_treasure_gold_bonus, _treasure_seed_cache)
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
	_deck_btn.text = "卡组(%d)" % _deck_ids.size()
	_back_btn.text = "返回战斗" if _peek_mode else "返回"
	if _reenter_room_btn != null:
		var can_reenter: bool = (not _peek_mode and not _is_run_victory and _reenterable_node_id >= 0 and _reenterable_kind in ["shop", "rest", "treasure"])
		_reenter_room_btn.visible = can_reenter
		if can_reenter:
			if _reenterable_kind == "shop":
				_reenter_room_btn.text = "返回商店"
			elif _reenterable_kind == "rest":
				_reenter_room_btn.text = "返回休息处"
			else:
				_reenter_room_btn.text = "返回宝箱"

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

	_branch_canvas.configure(nodes, _node_centers_by_id, _visited_ids, _last_cleared_id, _available_ids, theme_c)
	_refresh_floating_action_btn()
	call_deferred("_scroll_to_active_column")


func _build_pure_icon_node(node: Dictionary, sz: float) -> Control:
	## 1:1 复刻《杀戮尖塔》纯图标地图节点：无方框、无怪物名字、无任何文字！
	var nid: int = int(node.get("id", 0))
	var kind: String = str(node.get("kind", "combat"))
	var tier: String = str(node.get("tier", "normal"))
	var is_visited: bool = _visited_ids.has(nid)
	var is_avail: bool = (not _peek_mode and _available_ids.has(nid))
	var is_reenterable: bool = (not _peek_mode and not _is_run_victory and nid == _reenterable_node_id and _reenterable_kind in ["shop", "rest", "treasure"])

	var icon_type: String = kind
	if kind == "combat":
		icon_type = tier # "normal" | "elite" | "boss"

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(sz, sz)
	holder.size = Vector2(sz, sz)
	holder.mouse_filter = Control.MOUSE_FILTER_PASS

	var glyph := _NodeGlyphIcon.new(icon_type, sz, is_visited, is_avail or is_reenterable)
	glyph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.add_child(glyph)
	_node_glyphs_by_id[nid] = glyph

	if is_avail or is_reenterable:
		var click_btn := Button.new()
		click_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		click_btn.flat = true
		click_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		click_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var empty_st := StyleBoxEmpty.new()
		click_btn.add_theme_stylebox_override("normal", empty_st)
		click_btn.add_theme_stylebox_override("hover", empty_st)
		click_btn.add_theme_stylebox_override("pressed", empty_st)
		click_btn.add_theme_stylebox_override("focus", empty_st)
		click_btn.pressed.connect(func() -> void:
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


class _BranchMapCanvas extends Control:
	var _nodes: Array = []
	var _centers: Dictionary = {}
	var _visited: Array[int] = []
	var _last_cleared: int = -1
	var _available: Array[int] = []
	var _theme_c: Color = Color("#eab308")

	func configure(nodes: Array, centers: Dictionary, visited: Array[int], last_cleared: int, available: Array[int], theme_c: Color) -> void:
		_nodes = nodes
		_centers = centers
		_visited = visited
		_last_cleared = last_cleared
		_available = available
		_theme_c = theme_c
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

	func _cubic_bezier(p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, t: float) -> Vector2:
		var u: float = 1.0 - t
		return (u * u * u) * p0 + (3.0 * u * u * t) * p1 + (3.0 * u * t * t) * p2 + (t * t * t) * p3


class _NodeGlyphIcon extends Control:
	## 1:1 复刻《杀戮尖塔》地图纯图标（普通怪/精英怪/Boss/火堆/商店/宝箱），彻底零文字！
	var _icon_type: String = "normal"
	var _sz: float = 68.0
	var _is_visited: bool = false
	var _is_avail: bool = false
	var _pulse: float = 0.0

	func _init(p_type: String, p_sz: float, p_visited: bool, p_avail: bool) -> void:
		_icon_type = p_type
		_sz = p_sz
		_is_visited = p_visited
		_is_avail = p_avail
		custom_minimum_size = Vector2(p_sz, p_sz)
		size = Vector2(p_sz, p_sz)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_pulse(v: float) -> void:
		_pulse = v
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.5)
		var r: float = minf(size.x, size.y) * 0.42
		var alpha: float = 1.0 if (_is_avail or _is_visited or _icon_type == "boss") else 0.72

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
