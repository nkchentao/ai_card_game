class_name RunMapView
extends Control

## Phase 4.0 横屏三幕四版分支爬塔地图视图（纯横屏设计，支持手指左右滑动）：
## - 支持《杀戮尖塔 2》全部 3 幕 4 版官方地图（第 1 幕密林废墟 / 暗港水湾双版任选 → 第 2 幕虫巢蜂窝 → 第 3 幕荣耀之殿）；
## - 8 列 × 多轨真实有向无环图（DAG）分叉路线，动态绘制已走路线/可选分支/未来轨迹，含普通/精英/营火/商店/宝箱/守关 BOSS；
## - 内置奇遇宝箱领奖、精英历练三选一、过幕 Boss 祝福三选一与全通凯旋覆盖层，同时保持旧 show_map 兼容。
signal enter_stage_requested(node_index: int)
signal enter_graph_node_requested(node_id: int)
signal switch_act1_variant_requested(act_id: String)
signal growth_option_chosen(option: Dictionary, is_boss_transition: bool)
signal treasure_resolved(gold_gain: int, heal_amount: int, max_hp_bonus: int, picked_card_id: String)
signal return_to_draft_requested()
signal close_peek_requested()

const NODE_W: float = 152.0
const NODE_H: float = 98.0
const BOSS_W: float = 188.0
const BOSS_H: float = 136.0
const COL_STEP: float = 206.0
const MAP_PAD_L: float = 56.0
const MAP_PAD_R: float = 72.0
const STAGE_H: float = 410.0

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null

var _graph: Dictionary = {}
var _visited_ids: Array[int] = []
var _last_cleared_id: int = -1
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
var _bonus_label: Label = null
var _deck_btn: Button = null
var _back_btn: Button = null
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0
var _pulse_t: float = 0.0
var _pulse_accum: float = 0.0
var _monster_tex_cache: Dictionary = {}

var _map_scroll: TouchScrollContainer = null
var _map_content: Control = null
var _branch_canvas: _BranchMapCanvas = null
var _nodes_layer: Control = null
var _action_hint_label: Label = null
var _enter_btn: Button = null
var _node_panels_by_id: Dictionary = {}
var _node_centers_by_id: Dictionary = {}
var _node_cards: Array[Control] = []

# 全屏无框覆盖层：卡组查看 / 成长三选一（精英或Boss过幕）/ 奇遇宝箱
var _deck_overlay: ColorRect = null
var _deck_grid: GridContainer = null
var _deck_modal_title: Label = null

var _growth_overlay: ColorRect = null
var _growth_title: Label = null
var _growth_subtitle: Label = null
var _growth_cards_box: HBoxContainer = null
var _growth_is_boss: bool = false

var _treasure_overlay: ColorRect = null
var _treasure_subtitle: Label = null
var _treasure_body: VBoxContainer = null
var _treasure_gold_bonus: int = 55


func setup(card_db: CardDatabase, enemy_db: EnemyDatabase) -> void:
	_card_db = card_db
	_enemy_db = enemy_db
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
		is_run_victory: bool = false
	) -> void:
	_graph = graph.duplicate(true)
	_visited_ids = visited_ids.duplicate()
	_last_cleared_id = last_cleared_id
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
	## 兼容旧 Phase 3.3 单线地图调用接口：自动封装为单轨图呈现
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
		"act_info": {"id": "overgrowth", "act_num": 1, "name": "尖塔路线图", "theme_color": "#eab308"},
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
	for c in _growth_cards_box.get_children():
		c.queue_free()

	for opt in options:
		var opt_copy: Dictionary = opt.duplicate(true)
		var accent: Color = Color(str(opt_copy.get("color", "#facc15")))
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(280, 230)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.08, 0.11, 0.17, 0.96)
		st.border_color = accent
		st.set_border_width_all(3)
		st.set_corner_radius_all(14)
		st.shadow_color = Color(accent.r, accent.g, accent.b, 0.35)
		st.shadow_size = 12
		card.add_theme_stylebox_override("panel", st)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 10)
		var m := MarginContainer.new()
		m.add_theme_constant_override("margin_left", 16)
		m.add_theme_constant_override("margin_right", 16)
		m.add_theme_constant_override("margin_top", 16)
		m.add_theme_constant_override("margin_bottom", 14)
		card.add_child(m)
		m.add_child(vb)

		var badge := Label.new()
		badge.text = str(opt_copy.get("badge", ""))
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.add_theme_font_size_override("font_size", 15)
		badge.add_theme_color_override("font_color", accent)
		vb.add_child(badge)

		var tl := Label.new()
		tl.text = str(opt_copy.get("title", "成长祝福"))
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 22)
		tl.add_theme_color_override("font_color", Color("#fef3c7"))
		vb.add_child(tl)

		var dl := Label.new()
		dl.text = str(opt_copy.get("desc", ""))
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		dl.add_theme_font_size_override("font_size", 14)
		dl.add_theme_color_override("font_color", Color("#e2e8f0"))
		vb.add_child(dl)

		var pick_btn := _make_btn("选择此祝福", Vector2(0, 42), accent.darkened(0.45), accent)
		pick_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pick_btn.add_theme_font_size_override("font_size", 16)
		pick_btn.pressed.connect(func() -> void:
			_growth_overlay.visible = false
			growth_option_chosen.emit(opt_copy, _growth_is_boss)
		)
		vb.add_child(pick_btn)
		_growth_cards_box.add_child(card)

	_growth_overlay.visible = true


func open_treasure_overlay(gold_bonus: int, seed_value: int) -> void:
	_treasure_gold_bonus = gold_bonus
	_treasure_subtitle.text = "开启遗迹宝箱立即获得 +%d 金币！再从下方两项遗迹馈赠中任选其一：" % gold_bonus
	for c in _treasure_body.get_children():
		c.queue_free()

	# 先展示双选项：直接拿强化补给 或 打开免费蓝金卡 5 选 1
	var choices_row := HBoxContainer.new()
	choices_row.alignment = BoxContainer.ALIGNMENT_CENTER
	choices_row.add_theme_constant_override("separation", 22)
	_treasure_body.add_child(choices_row)

	var opt1 := _make_treasure_choice_card(
		"遗迹秘匣（免费 5 选 1 蓝/金卡）",
		"打开密封的古代秘匣，从 5 张高稀有度卡牌中任选 1 张免费加入卡组！",
		Color("#38bdf8"),
		"打开秘匣选牌",
		func() -> void: _show_treasure_card_picker(seed_value)
	)
	choices_row.add_child(opt1)

	var opt2 := _make_treasure_choice_card(
		"生命泉水（最大生命 +6 · 回复 22 血）",
		"饮下遗迹中涌出的甘冽灵泉，永久提升最大生命 +6 并立即回复 22 点生命！",
		Color("#4ade80"),
		"饮用灵泉并出发",
		func() -> void:
			_treasure_overlay.visible = false
			treasure_resolved.emit(_treasure_gold_bonus, 22, 6, "")
	)
	choices_row.add_child(opt2)
	_treasure_overlay.visible = true


func _show_treasure_card_picker(seed_value: int) -> void:
	for c in _treasure_body.get_children():
		c.queue_free()
	_treasure_subtitle.text = "点击任意 1 张遗迹秘宝卡牌直接收入卡组（已含 +%d 金币）：" % _treasure_gold_bonus

	var rng := SeededRNG.new(seed_value)
	var rolled: Array[Dictionary] = CardRewardService.roll_reward_cards(_card_db, rng, 3, _difficulty_level, 5)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	_treasure_body.add_child(row)

	for item in rolled:
		var def: CardDefinition = item["def"]
		var is_upg: bool = bool(item.get("upgraded", false))
		var entry_id: String = str(item.get("entry_id", def.id))
		var cv := CardView.new()
		cv.custom_minimum_size = Vector2(148, 220)
		cv.setup_static(def, is_upg)
		cv.card_clicked.connect(func(_uid: int) -> void:
			_treasure_overlay.visible = false
			treasure_resolved.emit(_treasure_gold_bonus, 0, 0, entry_id)
		)
		row.add_child(cv)

	var skip_btn := _make_btn("跳过选牌（仅领 +%d 金币）" % _treasure_gold_bonus, Vector2(260, 42), Color("#334155"), Color("#94a3b8"))
	skip_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	skip_btn.pressed.connect(func() -> void:
		_treasure_overlay.visible = false
		treasure_resolved.emit(_treasure_gold_bonus, 0, 0, "")
	)
	_treasure_body.add_child(skip_btn)


func _make_treasure_choice_card(title: String, desc: String, accent: Color, btn_text: String, cb: Callable) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(330, 200)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.11, 0.17, 0.96)
	st.border_color = accent
	st.set_border_width_all(3)
	st.set_corner_radius_all(14)
	card.add_theme_stylebox_override("panel", st)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 18)
	m.add_theme_constant_override("margin_right", 18)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 14)
	card.add_child(m)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	m.add_child(vb)

	var tl := Label.new()
	tl.text = title
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 18)
	tl.add_theme_color_override("font_color", accent)
	vb.add_child(tl)

	var dl := Label.new()
	dl.text = desc
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dl.add_theme_font_size_override("font_size", 14)
	dl.add_theme_color_override("font_color", Color("#e2e8f0"))
	vb.add_child(dl)

	var btn := _make_btn(btn_text, Vector2(0, 42), accent.darkened(0.45), accent)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(cb)
	vb.add_child(btn)
	return card


func _process(delta: float) -> void:
	var has_modal: bool = (_deck_overlay != null and _deck_overlay.visible) or (_growth_overlay != null and _growth_overlay.visible) or (_treasure_overlay != null and _treasure_overlay.visible)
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

	if not _peek_mode and not _available_ids.is_empty():
		_pulse_t += delta * 4.0
		_pulse_accum += delta
		if _pulse_accum >= 0.06:
			_pulse_accum = 0.0
			var glow: float = 0.5 + 0.5 * sin(_pulse_t)
			for aid in _available_ids:
				var p: PanelContainer = _node_panels_by_id.get(aid, null)
				if p != null and is_instance_valid(p):
					var st: StyleBoxFlat = p.get_theme_stylebox("panel") as StyleBoxFlat
					if st != null:
						var is_sel: bool = (aid == _selected_node_id)
						var base_c: Color = Color("#facc15") if is_sel else Color("#f59e0b")
						st.border_color = base_c.lerp(Color("#ffffff"), glow * (0.72 if is_sel else 0.35))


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
	shade.color = Color(0.04, 0.06, 0.11, 0.85)
	add_child(shade)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 14)
	root_margin.add_theme_constant_override("margin_right", 14)
	root_margin.add_theme_constant_override("margin_top", 10)
	root_margin.add_theme_constant_override("margin_bottom", 10)
	add_child(root_margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 8)
	root_margin.add_child(root_vbox)

	# 顶部信息与操作栏
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	root_vbox.add_child(top_bar)

	_title_label = Label.new()
	_title_label.text = "第 1 幕 · 密林废墟"
	_title_label.add_theme_font_size_override("font_size", 20)
	_title_label.add_theme_color_override("font_color", Color("#fef3c7"))
	_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_title_label.add_theme_constant_override("outline_size", 4)
	top_bar.add_child(_title_label)

	_act_switch_btn = _make_btn("切换暗港水湾", Vector2(126, 34), Color("#0c4a6e"), Color("#38bdf8"))
	_act_switch_btn.add_theme_font_size_override("font_size", 13)
	_act_switch_btn.pressed.connect(_on_switch_act1_pressed)
	top_bar.add_child(_act_switch_btn)

	_hp_label = _make_stat_pill("生命 80/80", Color(0.24, 0.08, 0.11, 0.92), Color("#f87171"), Color("#fecaca"), top_bar)
	_gold_label = _make_stat_pill("金币 99G", Color(0.24, 0.18, 0.06, 0.92), Color("#facc15"), Color("#fef08a"), top_bar)
	_bonus_label = _make_stat_pill("能量3 · 抽牌5", Color(0.11, 0.18, 0.30, 0.92), Color("#60a5fa"), Color("#dbeafe"), top_bar)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	_deck_btn = _make_btn("当前卡组", Vector2(114, 34), Color("#1e3450"), Color("#60a5fa"))
	_deck_btn.pressed.connect(_open_deck_modal)
	top_bar.add_child(_deck_btn)

	_back_btn = _make_btn("重新选牌", Vector2(96, 34), Color("#3b1d28"), Color("#f87171"))
	_back_btn.pressed.connect(func() -> void:
		if _peek_mode:
			close_peek_requested.emit()
		else:
			return_to_draft_requested.emit()
	)
	top_bar.add_child(_back_btn)

	_fullscreen_btn = _make_btn("全屏", Vector2(76, 34), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	top_bar.add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)

	# 中央横屏可滑动分支地图舞台
	_map_scroll = TouchScrollContainer.new()
	_map_scroll.enable_vertical_drag = false
	_map_scroll.enable_horizontal_drag = true
	_map_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_map_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(_map_scroll)

	_map_content = Control.new()
	_map_content.custom_minimum_size = Vector2(1780, STAGE_H)
	_map_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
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

	# 底部当前选中节点详情与大号进入按钮
	var bottom_bar := HBoxContainer.new()
	bottom_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom_bar.add_theme_constant_override("separation", 14)
	root_vbox.add_child(bottom_bar)

	_action_hint_label = Label.new()
	_action_hint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_action_hint_label.clip_text = true
	_action_hint_label.add_theme_font_size_override("font_size", 15)
	_action_hint_label.add_theme_color_override("font_color", Color("#fde68a"))
	_action_hint_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_action_hint_label.add_theme_constant_override("outline_size", 3)
	bottom_bar.add_child(_action_hint_label)

	_enter_btn = _make_btn("进入选中节点 →", Vector2(270, 46), Color("#15803d"), Color("#86efac"))
	_enter_btn.add_theme_font_size_override("font_size", 17)
	_enter_btn.pressed.connect(_on_enter_selected_pressed)
	bottom_bar.add_child(_enter_btn)

	_build_deck_overlay()
	_build_growth_overlay()
	_build_treasure_overlay()


func _build_deck_overlay() -> void:
	_deck_overlay = ColorRect.new()
	_deck_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_deck_overlay.color = Color(0.03, 0.05, 0.09, 0.92)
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

	var close_btn := _make_btn("返回地图", Vector2(120, 38), Color("#334155"), Color("#cbd5e1"))
	close_btn.pressed.connect(func() -> void: _deck_overlay.visible = false)
	dh.add_child(close_btn)

	var dscroll := TouchScrollContainer.new()
	dscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dv.add_child(dscroll)

	_deck_grid = GridContainer.new()
	_deck_grid.columns = 6
	_deck_grid.add_theme_constant_override("h_separation", 12)
	_deck_grid.add_theme_constant_override("v_separation", 12)
	dscroll.add_child(_deck_grid)


func _build_growth_overlay() -> void:
	_growth_overlay = ColorRect.new()
	_growth_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_growth_overlay.color = Color(0.03, 0.05, 0.10, 0.93)
	_growth_overlay.visible = false
	_growth_overlay.z_index = 45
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
	_growth_title.add_theme_font_size_override("font_size", 30)
	_growth_title.add_theme_color_override("font_color", Color("#fde047"))
	vb.add_child(_growth_title)

	_growth_subtitle = Label.new()
	_growth_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_growth_subtitle.add_theme_font_size_override("font_size", 16)
	_growth_subtitle.add_theme_color_override("font_color", Color("#cbd5e1"))
	vb.add_child(_growth_subtitle)

	_growth_cards_box = HBoxContainer.new()
	_growth_cards_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_growth_cards_box.add_theme_constant_override("separation", 20)
	vb.add_child(_growth_cards_box)


func _build_treasure_overlay() -> void:
	_treasure_overlay = ColorRect.new()
	_treasure_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_treasure_overlay.color = Color(0.04, 0.06, 0.11, 0.93)
	_treasure_overlay.visible = false
	_treasure_overlay.z_index = 46
	add_child(_treasure_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_treasure_overlay.add_child(center)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	center.add_child(vb)

	var tl := Label.new()
	tl.text = "【遗迹奇遇宝箱】"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 28)
	tl.add_theme_color_override("font_color", Color("#facc15"))
	vb.add_child(tl)

	_treasure_subtitle = Label.new()
	_treasure_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_treasure_subtitle.add_theme_font_size_override("font_size", 16)
	_treasure_subtitle.add_theme_color_override("font_color", Color("#e2e8f0"))
	vb.add_child(_treasure_subtitle)

	_treasure_body = VBoxContainer.new()
	_treasure_body.alignment = BoxContainer.ALIGNMENT_CENTER
	_treasure_body.add_theme_constant_override("separation", 14)
	vb.add_child(_treasure_body)


func _rebuild_branch_map() -> void:
	for c in _nodes_layer.get_children():
		c.queue_free()
	_node_panels_by_id.clear()
	_node_centers_by_id.clear()
	_node_cards.clear()

	var act_id: String = str(_graph.get("act_id", "overgrowth"))
	var act_info: Dictionary = _graph.get("act_info", {})
	var act_name: String = str(act_info.get("name", "尖塔分支地图"))
	var theme_c: Color = Color(str(act_info.get("theme_color", "#eab308")))
	var diff_cfg: Dictionary = _enemy_db.get_difficulty_config(_difficulty_level) if _enemy_db != null else {"name": "标准"}
	var diff_name: String = str(diff_cfg.get("name", "标准"))

	_title_label.text = "%s · %s难度" % [act_name, diff_name]
	_title_label.add_theme_color_override("font_color", theme_c.lightened(0.35))

	# 仅在第 1 幕未出发前允许一键切换密林废墟 / 暗港水湾双版地图
	var can_switch_act1: bool = (not _peek_mode and _visited_ids.is_empty() and (act_id == "overgrowth" or act_id == "underdocks"))
	_act_switch_btn.visible = can_switch_act1
	if can_switch_act1:
		_act_switch_btn.text = "换去暗港水湾" if act_id == "overgrowth" else "换去密林废墟"

	_hp_label.text = "生命 %d / %d" % [_player_hp, _player_max_hp]
	_gold_label.text = "金币 %dG" % _player_gold
	var max_e: int = maxi(3, int(_run_bonuses.get("max_energy", 3)))
	var draw_n: int = CombatState.DEFAULT_HAND_DRAW + maxi(0, int(_run_bonuses.get("bonus_draw", 0)))
	var st_str: int = int(_run_bonuses.get("start_strength", 0))
	var st_dex: int = int(_run_bonuses.get("start_dexterity", 0))
	var bonus_parts: Array[String] = ["能量%d" % max_e, "抽牌%d" % draw_n]
	if st_str > 0:
		bonus_parts.append("力+%d" % st_str)
	if st_dex > 0:
		bonus_parts.append("敏+%d" % st_dex)
	_bonus_label.text = " · ".join(bonus_parts)

	_deck_btn.text = "卡组 (%d)" % _deck_ids.size()
	_back_btn.text = "返回战斗" if _peek_mode else "重新选牌"

	var cols: int = maxi(1, int(_graph.get("cols", 8)))
	var total_w: float = MAP_PAD_L + float(cols - 1) * COL_STEP + BOSS_W + MAP_PAD_R
	var vp_h: float = get_viewport_rect().size.y if is_inside_tree() else 720.0
	var canvas_h: float = maxf(STAGE_H, vp_h - 148.0)
	_map_content.custom_minimum_size = Vector2(maxf(1240.0, total_w), canvas_h)

	var nodes: Array = _graph.get("nodes", [])
	for raw_n in nodes:
		var node: Dictionary = raw_n
		var nid: int = int(node.get("id", 0))
		var col: int = int(node.get("col", 0))
		var row: int = int(node.get("row", 0))
		var rcount: int = maxi(1, int(node.get("row_count", 1)))
		var is_boss: bool = (str(node.get("tier", "")) == "boss")
		var w: float = BOSS_W if is_boss else NODE_W
		var h: float = BOSS_H if is_boss else NODE_H

		var x: float = MAP_PAD_L + float(col) * COL_STEP
		var usable_h: float = canvas_h - 28.0
		var cy: float = 14.0 + usable_h * (float(row) + 0.5) / float(rcount)
		var y: float = cy - h * 0.5

		_node_centers_by_id[nid] = Vector2(x + w * 0.5, y + h * 0.5)
		var card: PanelContainer = _build_graph_node_card(node, w, h, theme_c)
		card.position = Vector2(x, y)
		_nodes_layer.add_child(card)
		_node_panels_by_id[nid] = card
		_node_cards.append(card)

	# 绘制底层有向连线
	_branch_canvas.configure(nodes, _node_centers_by_id, _visited_ids, _last_cleared_id, _available_ids, theme_c)
	_refresh_bottom_bar()
	call_deferred("_scroll_to_active_column")


func _build_graph_node_card(node: Dictionary, w: float, h: float, theme_c: Color) -> PanelContainer:
	var nid: int = int(node.get("id", 0))
	var kind: String = str(node.get("kind", "combat"))
	var tier: String = str(node.get("tier", "normal"))
	var col: int = int(node.get("col", 0))
	var is_visited: bool = _visited_ids.has(nid)
	var is_avail: bool = (not _peek_mode and _available_ids.has(nid))
	var is_selected: bool = (nid == _selected_node_id)

	var accent: Color = Color("#94a3b8")
	var tag_text: String = "战斗"
	match kind:
		"rest":
			accent = Color("#4ade80"); tag_text = "营火休息"
		"shop":
			accent = Color("#facc15"); tag_text = "神秘商店"
		"treasure":
			accent = Color("#38bdf8"); tag_text = "奇遇宝箱"
		_:
			if tier == "boss":
				accent = Color("#ef4444"); tag_text = "守关 BOSS"
			elif tier == "elite":
				accent = Color("#f59e0b"); tag_text = "精英历练"
			else:
				accent = theme_c; tag_text = "弱怪发育" if col == 0 else "普通战斗"

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(w, h)
	panel.size = Vector2(w, h)
	panel.mouse_filter = Control.MOUSE_FILTER_PASS

	var st := StyleBoxFlat.new()
	st.set_corner_radius_all(12)
	if is_avail:
		st.bg_color = Color(0.11, 0.14, 0.22, 0.97)
		st.border_color = Color("#fde047") if is_selected else Color("#facc15")
		st.set_border_width_all(4 if is_selected else 3)
	elif is_visited:
		st.bg_color = Color(0.06, 0.16, 0.12, 0.88)
		st.border_color = Color("#22c55e")
		st.set_border_width_all(2)
	else:
		st.bg_color = Color(0.07, 0.09, 0.14, 0.82)
		st.border_color = accent.darkened(0.45)
		st.set_border_width_all(2)
	panel.add_theme_stylebox_override("panel", st)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 8)
	m.add_theme_constant_override("margin_right", 8)
	m.add_theme_constant_override("margin_top", 6)
	m.add_theme_constant_override("margin_bottom", 6)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(m)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(hb)

	# 左侧缩略立绘或功能徽标
	var p_path: String = str(node.get("portrait_path", ""))
	if kind == "combat" and not p_path.is_empty() and ResourceLoader.exists(p_path):
		var tex := TextureRect.new()
		tex.custom_minimum_size = Vector2(56 if tier == "boss" else 42, 56 if tier == "boss" else 42)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if not _monster_tex_cache.has(p_path):
			_monster_tex_cache[p_path] = load(p_path)
		tex.texture = _monster_tex_cache[p_path]
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(tex)
	else:
		var glyph := _NodeGlyphIcon.new(kind, accent)
		hb.add_child(glyph)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(vb)

	var top_tag := Label.new()
	top_tag.text = "[已通过]" if is_visited else ("%s · L%d" % [tag_text, col + 1])
	top_tag.add_theme_font_size_override("font_size", 11)
	top_tag.add_theme_color_override("font_color", Color("#4ade80") if is_visited else (Color("#fde047") if is_avail else accent))
	top_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(top_tag)

	var name_lbl := Label.new()
	name_lbl.text = str(node.get("title", "未知节点"))
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.max_lines_visible = 2
	name_lbl.add_theme_font_size_override("font_size", 15 if tier == "boss" else 13)
	name_lbl.add_theme_color_override("font_color", Color("#f8fafc") if (is_avail or is_visited) else Color("#cbd5e1"))
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(name_lbl)

	if is_avail:
		var click_btn := Button.new()
		click_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		click_btn.flat = true
		click_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		click_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		click_btn.pressed.connect(func() -> void:
			if _selected_node_id == nid:
				_emit_enter_node(nid)
			else:
				_selected_node_id = nid
				_refresh_selection_visuals()
				_refresh_bottom_bar()
		)
		panel.add_child(click_btn)
	else:
		# 非可选节点也允许轻点在底栏预览其敌人情报，方便规划路线
		var preview_btn := Button.new()
		preview_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		preview_btn.flat = true
		preview_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		preview_btn.pressed.connect(func() -> void:
			_action_hint_label.text = "【路线情报 · 第 %d 层】%s — %s" % [col + 1, str(node.get("title", "")), str(node.get("subtitle", ""))]
		)
		panel.add_child(preview_btn)

	return panel


func _refresh_selection_visuals() -> void:
	for aid in _available_ids:
		var p: PanelContainer = _node_panels_by_id.get(aid, null)
		if p != null and is_instance_valid(p):
			var st: StyleBoxFlat = p.get_theme_stylebox("panel") as StyleBoxFlat
			if st != null:
				st.set_border_width_all(4 if aid == _selected_node_id else 3)


func _refresh_bottom_bar() -> void:
	var nodes: Array = _graph.get("nodes", [])
	var boss_id: int = int(_graph.get("boss_node_id", -1))
	var boss_name: String = ""
	if boss_id >= 0 and boss_id < nodes.size():
		boss_name = str((nodes[boss_id] as Dictionary).get("title", ""))

	if _peek_mode:
		_action_hint_label.text = "战斗中只读查看路线（本幕守关 BOSS：%s）" % boss_name
		_enter_btn.text = "返回当前战斗"
		return

	if _is_run_victory:
		_action_hint_label.text = "恭喜通关全部三幕尖塔征程！你已击败荣耀之殿终极 BOSS，创造传奇构筑！"
		_enter_btn.text = "开启全新征程 →"
		return

	if _selected_node_id >= 0 and _selected_node_id < nodes.size():
		var sel: Dictionary = nodes[_selected_node_id]
		var kind: String = str(sel.get("kind", "combat"))
		_action_hint_label.text = "已选中：%s（%s）｜本幕守关 BOSS：%s" % [str(sel.get("title", "")), str(sel.get("subtitle", "")), boss_name]
		match kind:
			"rest":
				_enter_btn.text = "进入营火休息 →"
			"shop":
				_enter_btn.text = "进入神秘商店 →"
			"treasure":
				_enter_btn.text = "开启奇遇宝箱 →"
			_:
				_enter_btn.text = "迎战：%s →" % str(sel.get("title", ""))
	else:
		_action_hint_label.text = "请点击地图上金黄闪烁的可选节点规划前进路线"
		_enter_btn.text = "选择下一节点"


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
	if _map_scroll == null or _available_ids.is_empty():
		return
	var focus_id: int = _selected_node_id if _selected_node_id >= 0 else _available_ids[0]
	if _node_centers_by_id.has(focus_id):
		var cx: float = (_node_centers_by_id[focus_id] as Vector2).x
		var vp_w: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
		_map_scroll.scroll_horizontal = maxi(0, int(cx - vp_w * 0.34))


func _open_deck_modal() -> void:
	for c in _deck_grid.get_children():
		c.queue_free()
	var vp_w: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	_deck_grid.columns = maxi(4, int((vp_w - 64.0) / 156.0))
	_deck_modal_title.text = "%s · 当前卡组（共 %d 张）" % [_hero_title, _deck_ids.size()]
	for raw_id in _deck_ids:
		var is_upg: bool = raw_id.ends_with("+")
		var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if is_upg else raw_id
		var def: CardDefinition = _card_db.get_card(clean_id)
		if def == null:
			continue
		var cv := CardView.new()
		cv.custom_minimum_size = Vector2(142, 212)
		cv.setup_static(def, is_upg)
		_deck_grid.add_child(cv)
	_deck_overlay.visible = true


func _on_fullscreen_pressed() -> void:
	FullscreenHelper.toggle_fullscreen()
	_refresh_fullscreen_btn_text()


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = "退出全屏" if FullscreenHelper.is_fullscreen() else "全屏"


func _make_stat_pill(text: String, bg_c: Color, border_c: Color, text_c: Color, parent: Control) -> Label:
	var box := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = bg_c
	st.border_color = border_c
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 4
	st.content_margin_bottom = 4
	box.add_theme_stylebox_override("panel", st)
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", text_c)
	box.add_child(lbl)
	parent.add_child(box)
	return lbl


func _make_btn(text: String, min_size: Vector2, bg_c: Color, border_c: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	var st := StyleBoxFlat.new()
	st.bg_color = bg_c
	st.border_color = border_c
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	var st_h := st.duplicate() as StyleBoxFlat
	st_h.bg_color = bg_c.lightened(0.14)
	btn.add_theme_stylebox_override("normal", st)
	btn.add_theme_stylebox_override("hover", st_h)
	btn.add_theme_stylebox_override("pressed", st)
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
				var col: Color = Color(_theme_c.r, _theme_c.g, _theme_c.b, 0.25)
				var width: float = 2.4
				if is_walked:
					col = Color("#4ade80")
					width = 4.6
				elif is_active_edge:
					col = Color("#facc15")
					width = 4.4
				# 用贝塞尔控制点画出丝滑的尖塔路线曲线（WebGL2 移动端禁用 antialiased=true 防驱动丢上下文）
				var mid_x: float = (p1.x + p2.x) * 0.5
				var pts := PackedVector2Array()
				var segs: int = 8
				for s in range(segs + 1):
					var t: float = float(s) / float(segs)
					var u: float = 1.0 - t
					var c1 := Vector2(mid_x, p1.y)
					var c2 := Vector2(mid_x, p2.y)
					var pt: Vector2 = (u * u * u) * p1 + (3.0 * u * u * t) * c1 + (3.0 * u * t * t) * c2 + (t * t * t) * p2
					pts.append(pt)
				draw_polyline(pts, col, width, false)


class _NodeGlyphIcon extends Control:
	## 地图非战斗节点（营火/商店/宝箱）纯矢量图标，彻底杜绝中文字体缺少 Emoji 出现豆腐块
	var _kind: String = "rest"
	var _accent: Color = Color("#4ade80")

	func _init(p_kind: String, p_accent: Color) -> void:
		_kind = p_kind
		_accent = p_accent
		custom_minimum_size = Vector2(40, 42)
		size = Vector2(40, 42)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.5)
		if _kind == "rest":
			# 温暖营火：双交叉木柴 + 外橙内黄火焰
			draw_line(c + Vector2(-12, 12), c + Vector2(12, 6), Color("#92400e"), 4.0, false)
			draw_line(c + Vector2(-12, 6), c + Vector2(12, 12), Color("#b45309"), 4.0, false)
			var outer := PackedVector2Array([
				c + Vector2(0, -15), c + Vector2(10, -2), c + Vector2(8, 8),
				c + Vector2(0, 10), c + Vector2(-8, 8), c + Vector2(-10, -2)
			])
			draw_colored_polygon(outer, Color("#f97316"))
			var inner := PackedVector2Array([
				c + Vector2(0, -8), c + Vector2(5, 1), c + Vector2(0, 8), c + Vector2(-5, 1)
			])
			draw_colored_polygon(inner, Color("#fef08a"))
		elif _kind == "shop":
			# 神秘商店：金色双枚钱币 + 耀眼光环
			draw_circle(c + Vector2(-4, 2), 11.0, Color("#ca8a04"))
			draw_circle(c + Vector2(4, -2), 12.0, Color("#facc15"))
			draw_circle(c + Vector2(4, -2), 7.5, Color("#fef08a"))
			draw_rect(Rect2(c + Vector2(2, -6), Vector2(4, 8)), Color("#b45309"), true)
		elif _kind == "treasure":
			# 奇遇宝箱：海蓝鎏金宝箱 + 菱形秘宝锁扣
			draw_rect(Rect2(c + Vector2(-13, -7), Vector2(26, 18)), Color("#0369a1"), true)
			draw_rect(Rect2(c + Vector2(-13, -11), Vector2(26, 7)), Color("#38bdf8"), true)
			draw_rect(Rect2(c + Vector2(-13, -11), Vector2(26, 22)), Color("#fde047"), false, 2.0)
			var gem := PackedVector2Array([
				c + Vector2(0, -6), c + Vector2(5, -1), c + Vector2(0, 5), c + Vector2(-5, -1)
			])
			draw_colored_polygon(gem, Color("#fef08a"))
		else:
			draw_circle(c, 11.0, _accent)
