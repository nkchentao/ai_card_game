class_name CombatView
extends Control

## Phase 1.1 单关战斗表现层（对齐《杀戮尖塔》手机版：通透战场 + 底部半弧形手牌 + 选中放大 + 贝塞尔箭头拖拽/点选双模出牌）。
signal return_to_draft_requested()
signal retry_battle_requested()

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _controller: CombatController = null

var _log_lines: Array[String] = []
var _is_targeting_drag: bool = false
var _targeting_card_uid: int = -1

# 顶部极简栏
var _turn_label: Label = null

# 战场释放提示与点击区
var _arena_click_catcher: Control = null
var _play_zone_panel: PanelContainer = null
var _play_zone_label: Label = null

# 英雄节点
var _hero_name_label: Label = null
var _hero_hp_bar: ProgressBar = null
var _hero_hp_label: Label = null
var _hero_status_label: Label = null
var _hero_portrait_frame: PanelContainer = null

# 敌人节点与瞄准准星
var _enemy_hit_area: Control = null
var _enemy_reticle_panel: PanelContainer = null
var _enemy_reticle_style: StyleBoxFlat = null
var _enemy_reticle_label: Label = null
var _enemy_name_label: Label = null
var _enemy_intent_label: Label = null
var _enemy_hp_bar: ProgressBar = null
var _enemy_hp_label: Label = null
var _enemy_status_label: Label = null
var _enemy_portrait_frame: PanelContainer = null

# 四角按钮与手牌/箭头/飘字子模块
var _energy_label: Label = null
var _draw_pile_btn: Button = null
var _discard_pile_btn: Button = null
var _exhaust_pile_btn: Button = null
var _end_turn_btn: Button = null

var _hand_arc: HandArcLayout = null
var _targeting_arrow: TargetingArrow = null
var _floating_text: FloatingTextLayer = null

# 遮罩弹窗
var _choice_overlay: ColorRect = null
var _choice_prompt_label: Label = null
var _choice_cards_box: HBoxContainer = null

var _pile_overlay: ColorRect = null
var _pile_title_label: Label = null
var _pile_content_label: Label = null

var _result_overlay: ColorRect = null
var _result_title_label: Label = null
var _result_detail_label: Label = null


func setup(card_db: CardDatabase, enemy_db: EnemyDatabase) -> void:
	_card_db = card_db
	_enemy_db = enemy_db
	_controller = CombatController.new(card_db, enemy_db)
	_controller.events_emitted.connect(_on_combat_events)
	_build_ui()


func start_encounter(deck_ids: Array[String], enemy_ids: Array[String], seed_value: int, hero_title: String) -> void:
	_log_lines.clear()
	_is_targeting_drag = false
	_targeting_card_uid = -1
	_targeting_arrow.stop_arrow()
	_choice_overlay.visible = false
	_pile_overlay.visible = false
	_result_overlay.visible = false
	_play_zone_panel.visible = false
	_controller.start_combat(deck_ids, enemy_ids, seed_value, hero_title)
	_refresh_all()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 1. 通透尖塔战斗大厅背景
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg_spire_arena.jpg"):
		bg.texture = load("res://assets/art/bg_spire_arena.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.05, 0.09, 0.44)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	# 底部微暗托底渐变带，突出半弧形手牌轮廓
	var bottom_vignette := ColorRect.new()
	bottom_vignette.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_vignette.offset_top = -230
	bottom_vignette.offset_bottom = 0
	bottom_vignette.color = Color(0.03, 0.04, 0.07, 0.62)
	bottom_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bottom_vignette)

	# 2. 战场空白点击捕获层（用于单手点选非指向牌确认释放，或取消选中）
	_arena_click_catcher = Control.new()
	_arena_click_catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_arena_click_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_arena_click_catcher.gui_input.connect(_on_arena_background_input)
	add_child(_arena_click_catcher)

	# 3. 顶部极简半透明状态栏
	var top_bar_bg := PanelContainer.new()
	top_bar_bg.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar_bg.offset_bottom = 48
	var top_style := StyleBoxFlat.new()
	top_style.bg_color = Color(0.06, 0.08, 0.12, 0.78)
	top_style.content_margin_left = 18
	top_style.content_margin_right = 18
	top_style.content_margin_top = 6
	top_style.content_margin_bottom = 6
	top_bar_bg.add_theme_stylebox_override("panel", top_style)
	add_child(top_bar_bg)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 10)
	top_bar_bg.add_child(top_hbox)

	_turn_label = Label.new()
	_turn_label.text = "第 1 回合"
	_turn_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_turn_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_turn_label.add_theme_font_size_override("font_size", 17)
	_turn_label.add_theme_color_override("font_color", Color("#fde68a"))
	top_hbox.add_child(_turn_label)

	var log_btn := Button.new()
	log_btn.text = "战斗记录"
	log_btn.custom_minimum_size = Vector2(96, 32)
	log_btn.pressed.connect(_show_combat_log_modal)
	top_hbox.add_child(log_btn)

	var back_btn := Button.new()
	back_btn.text = "返回选牌"
	back_btn.custom_minimum_size = Vector2(96, 32)
	back_btn.pressed.connect(func() -> void: return_to_draft_requested.emit())
	top_hbox.add_child(back_btn)

	# 4. 中央战场双雄对峙区（占屏幕上半部 58%~62%，宽敞通透）
	var arena_stage := HBoxContainer.new()
	arena_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	arena_stage.offset_left = 68
	arena_stage.offset_right = -68
	arena_stage.offset_top = 64
	arena_stage.offset_bottom = -238
	arena_stage.alignment = BoxContainer.ALIGNMENT_CENTER
	arena_stage.add_theme_constant_override("separation", 40)
	arena_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(arena_stage)

	# === 左侧：开放英雄 ===
	var hero_col := VBoxContainer.new()
	hero_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_col.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_col.add_theme_constant_override("separation", 8)
	hero_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arena_stage.add_child(hero_col)

	_hero_name_label = Label.new()
	_hero_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_name_label.add_theme_font_size_override("font_size", 19)
	_hero_name_label.add_theme_color_override("font_color", Color("#f8fafc"))
	_hero_name_label.add_theme_constant_override("outline_size", 4)
	_hero_name_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_hero_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_col.add_child(_hero_name_label)

	var hero_center := CenterContainer.new()
	hero_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_col.add_child(hero_center)

	_hero_portrait_frame = _make_portrait_frame("res://assets/art/hero_wanderer.jpg", Color("#d97706"))
	_hero_portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_center.add_child(_hero_portrait_frame)

	var hero_hp_center := CenterContainer.new()
	hero_hp_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_col.add_child(hero_hp_center)
	_hero_hp_bar = _make_hp_bar(Color("#16a34a"))
	hero_hp_center.add_child(_hero_hp_bar)

	_hero_hp_label = Label.new()
	_hero_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_hp_label.add_theme_font_size_override("font_size", 15)
	_hero_hp_label.add_theme_constant_override("outline_size", 4)
	_hero_hp_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_hero_hp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_col.add_child(_hero_hp_label)

	_hero_status_label = Label.new()
	_hero_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hero_status_label.add_theme_font_size_override("font_size", 14)
	_hero_status_label.add_theme_color_override("font_color", Color("#93c5fd"))
	_hero_status_label.add_theme_constant_override("outline_size", 4)
	_hero_status_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_hero_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_col.add_child(_hero_status_label)

	# === 中间：释放区动态光环提示（平时隐藏，完全通透！） ===
	var center_col := VBoxContainer.new()
	center_col.custom_minimum_size = Vector2(260, 0)
	center_col.alignment = BoxContainer.ALIGNMENT_CENTER
	center_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arena_stage.add_child(center_col)

	_play_zone_panel = _make_panel(Color(0.06, 0.24, 0.30, 0.86), Color("#22d3ee"))
	_play_zone_panel.visible = false
	_play_zone_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center_col.add_child(_play_zone_panel)

	_play_zone_label = Label.new()
	_play_zone_label.text = "松手立即打出"
	_play_zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_play_zone_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_play_zone_label.add_theme_font_size_override("font_size", 17)
	_play_zone_label.add_theme_color_override("font_color", Color("#ecfeff"))
	_play_zone_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_play_zone_panel.add_child(_play_zone_label)

	# === 右侧：敌人受击与目标选择区 ===
	var enemy_col := VBoxContainer.new()
	enemy_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_col.alignment = BoxContainer.ALIGNMENT_CENTER
	enemy_col.add_theme_constant_override("separation", 6)
	enemy_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arena_stage.add_child(enemy_col)

	var intent_center := CenterContainer.new()
	intent_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_col.add_child(intent_center)

	var intent_panel := _make_panel(Color(0.32, 0.08, 0.10, 0.92), Color("#f87171"))
	intent_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intent_center.add_child(intent_panel)

	_enemy_intent_label = Label.new()
	_enemy_intent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_intent_label.add_theme_font_size_override("font_size", 14)
	_enemy_intent_label.add_theme_color_override("font_color", Color("#fee2e2"))
	_enemy_intent_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intent_panel.add_child(_enemy_intent_label)

	_enemy_reticle_label = Label.new()
	_enemy_reticle_label.text = ""
	_enemy_reticle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_reticle_label.add_theme_font_size_override("font_size", 14)
	_enemy_reticle_label.add_theme_color_override("font_color", Color("#fca5a5"))
	_enemy_reticle_label.add_theme_constant_override("outline_size", 4)
	_enemy_reticle_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_enemy_reticle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_col.add_child(_enemy_reticle_label)

	var enemy_center := CenterContainer.new()
	enemy_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_col.add_child(enemy_center)

	# 敌人可点击热区与准星高亮框
	_enemy_reticle_panel = PanelContainer.new()
	_enemy_reticle_style = StyleBoxFlat.new()
	_enemy_reticle_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	_enemy_reticle_style.border_color = Color(1.0, 0.25, 0.25, 0.0)
	_enemy_reticle_style.set_border_width_all(4)
	_enemy_reticle_style.set_corner_radius_all(14)
	_enemy_reticle_style.content_margin_left = 8
	_enemy_reticle_style.content_margin_right = 8
	_enemy_reticle_style.content_margin_top = 8
	_enemy_reticle_style.content_margin_bottom = 8
	_enemy_reticle_panel.add_theme_stylebox_override("panel", _enemy_reticle_style)
	_enemy_reticle_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_enemy_reticle_panel.gui_input.connect(_on_enemy_area_input)
	enemy_center.add_child(_enemy_reticle_panel)
	_enemy_hit_area = _enemy_reticle_panel

	_enemy_portrait_frame = _make_portrait_frame("res://assets/art/enemy_maw_guardian.jpg", Color("#dc2626"))
	_enemy_portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_enemy_reticle_panel.add_child(_enemy_portrait_frame)

	_enemy_name_label = Label.new()
	_enemy_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_name_label.add_theme_font_size_override("font_size", 18)
	_enemy_name_label.add_theme_color_override("font_color", Color("#fecaca"))
	_enemy_name_label.add_theme_constant_override("outline_size", 4)
	_enemy_name_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_enemy_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_col.add_child(_enemy_name_label)

	var enemy_hp_center := CenterContainer.new()
	enemy_hp_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_col.add_child(enemy_hp_center)
	_enemy_hp_bar = _make_hp_bar(Color("#dc2626"))
	enemy_hp_center.add_child(_enemy_hp_bar)

	_enemy_hp_label = Label.new()
	_enemy_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_hp_label.add_theme_font_size_override("font_size", 15)
	_enemy_hp_label.add_theme_constant_override("outline_size", 4)
	_enemy_hp_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_enemy_hp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_col.add_child(_enemy_hp_label)

	_enemy_status_label = Label.new()
	_enemy_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_enemy_status_label.add_theme_font_size_override("font_size", 14)
	_enemy_status_label.add_theme_color_override("font_color", Color("#fdba74"))
	_enemy_status_label.add_theme_constant_override("outline_size", 4)
	_enemy_status_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_enemy_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_col.add_child(_enemy_status_label)

	# 5. 左下角：经典圆形能量球 + 抽牌堆
	var left_corner := VBoxContainer.new()
	left_corner.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left_corner.offset_left = 18
	left_corner.offset_right = 136
	left_corner.offset_top = -178
	left_corner.offset_bottom = -16
	left_corner.alignment = BoxContainer.ALIGNMENT_END
	left_corner.add_theme_constant_override("separation", 10)
	add_child(left_corner)

	var orb_center := CenterContainer.new()
	left_corner.add_child(orb_center)

	var energy_orb := PanelContainer.new()
	energy_orb.custom_minimum_size = Vector2(92, 92)
	var orb_style := StyleBoxFlat.new()
	orb_style.bg_color = Color("#b45309")
	orb_style.border_color = Color("#fef08a")
	orb_style.set_border_width_all(3)
	orb_style.set_corner_radius_all(46)
	orb_style.shadow_color = Color(0.95, 0.65, 0.10, 0.45)
	orb_style.shadow_size = 10
	energy_orb.add_theme_stylebox_override("panel", orb_style)
	orb_center.add_child(energy_orb)

	_energy_label = Label.new()
	_energy_label.text = "3 / 3"
	_energy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_energy_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_energy_label.add_theme_font_size_override("font_size", 24)
	_energy_label.add_theme_color_override("font_color", Color("#fffbeb"))
	energy_orb.add_child(_energy_label)

	_draw_pile_btn = Button.new()
	_draw_pile_btn.text = "抽牌 0"
	_draw_pile_btn.custom_minimum_size = Vector2(108, 40)
	_draw_pile_btn.pressed.connect(func() -> void: _show_pile_modal("抽牌堆", _controller.state.draw_pile))
	left_corner.add_child(_draw_pile_btn)

	# 6. 右下角：结束回合大按钮 + 弃牌/消耗堆
	var right_corner := VBoxContainer.new()
	right_corner.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right_corner.offset_left = -146
	right_corner.offset_right = -18
	right_corner.offset_top = -182
	right_corner.offset_bottom = -16
	right_corner.alignment = BoxContainer.ALIGNMENT_END
	right_corner.add_theme_constant_override("separation", 8)
	add_child(right_corner)

	_end_turn_btn = Button.new()
	_end_turn_btn.text = "结束回合"
	_end_turn_btn.custom_minimum_size = Vector2(124, 56)
	_end_turn_btn.add_theme_font_size_override("font_size", 17)
	var end_style := StyleBoxFlat.new()
	end_style.bg_color = Color("#1d4ed8")
	end_style.border_color = Color("#93c5fd")
	end_style.set_border_width_all(2)
	end_style.set_corner_radius_all(10)
	_end_turn_btn.add_theme_stylebox_override("normal", end_style)
	var end_hover := end_style.duplicate()
	end_hover.bg_color = Color("#2563eb")
	_end_turn_btn.add_theme_stylebox_override("hover", end_hover)
	_end_turn_btn.pressed.connect(_on_end_turn_pressed)
	right_corner.add_child(_end_turn_btn)

	_discard_pile_btn = Button.new()
	_discard_pile_btn.text = "弃牌 0"
	_discard_pile_btn.custom_minimum_size = Vector2(124, 36)
	_discard_pile_btn.pressed.connect(func() -> void: _show_pile_modal("弃牌堆", _controller.state.discard_pile))
	right_corner.add_child(_discard_pile_btn)

	_exhaust_pile_btn = Button.new()
	_exhaust_pile_btn.text = "消耗 0"
	_exhaust_pile_btn.custom_minimum_size = Vector2(124, 36)
	_exhaust_pile_btn.pressed.connect(func() -> void: _show_pile_modal("消耗堆", _controller.state.exhaust_pile))
	right_corner.add_child(_exhaust_pile_btn)

	# 7. 底部正中：半弧形扇面手牌容器
	_hand_arc = HandArcLayout.new()
	_hand_arc.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hand_arc.offset_top = -340
	_hand_arc.offset_bottom = 0
	_hand_arc.enemy_hit_test = Callable(self, "_hit_test_enemy")
	_hand_arc.card_selected.connect(_on_hand_card_selected)
	_hand_arc.selection_cleared.connect(_on_hand_selection_cleared)
	_hand_arc.card_play_requested.connect(_on_hand_card_play_requested)
	_hand_arc.targeting_started.connect(_on_targeting_started)
	_hand_arc.targeting_moved.connect(_on_targeting_moved)
	_hand_arc.targeting_ended.connect(_on_targeting_ended)
	_hand_arc.play_zone_highlight_changed.connect(_on_play_zone_highlight_changed)
	add_child(_hand_arc)

	# 8. 战场浮动飘字层 & 贝塞尔瞄准箭头层
	_floating_text = FloatingTextLayer.new()
	add_child(_floating_text)

	_targeting_arrow = TargetingArrow.new()
	add_child(_targeting_arrow)

	# 9. 弹出遮罩（燃烧契约选牌 / 牌堆与记录 / 胜负结算）
	_build_overlays()


func _build_overlays() -> void:
	# 1. 燃烧契约：选择手牌消耗弹窗
	_choice_overlay = ColorRect.new()
	_choice_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_choice_overlay.color = Color(0.0, 0.0, 0.0, 0.80)
	_choice_overlay.z_index = 250
	_choice_overlay.visible = false
	add_child(_choice_overlay)

	var choice_center := CenterContainer.new()
	choice_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_choice_overlay.add_child(choice_center)

	var choice_panel := _make_panel(Color("#151926"), Color("#fb7185"))
	choice_panel.custom_minimum_size = Vector2(920, 340)
	choice_center.add_child(choice_panel)

	var choice_vbox := VBoxContainer.new()
	choice_vbox.add_theme_constant_override("separation", 14)
	choice_panel.add_child(choice_vbox)

	_choice_prompt_label = Label.new()
	_choice_prompt_label.text = "请选择 1 张手牌消耗"
	_choice_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_choice_prompt_label.add_theme_font_size_override("font_size", 20)
	_choice_prompt_label.add_theme_color_override("font_color", Color("#fda4af"))
	choice_vbox.add_child(_choice_prompt_label)

	var choice_scroll := ScrollContainer.new()
	choice_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	choice_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	choice_vbox.add_child(choice_scroll)

	_choice_cards_box = HBoxContainer.new()
	_choice_cards_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choice_cards_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_choice_cards_box.add_theme_constant_override("separation", 12)
	choice_scroll.add_child(_choice_cards_box)

	# 2. 牌堆 / 战报查看弹窗
	_pile_overlay = ColorRect.new()
	_pile_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pile_overlay.color = Color(0.0, 0.0, 0.0, 0.74)
	_pile_overlay.z_index = 260
	_pile_overlay.visible = false
	add_child(_pile_overlay)

	var pile_center := CenterContainer.new()
	pile_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pile_overlay.add_child(pile_center)

	var pile_panel := _make_panel(Color("#151926"), Color("#64748b"))
	pile_panel.custom_minimum_size = Vector2(580, 400)
	pile_center.add_child(pile_panel)

	var pile_vbox := VBoxContainer.new()
	pile_vbox.add_theme_constant_override("separation", 10)
	pile_panel.add_child(pile_vbox)

	_pile_title_label = Label.new()
	_pile_title_label.add_theme_font_size_override("font_size", 20)
	_pile_title_label.add_theme_color_override("font_color", Color("#f8fafc"))
	pile_vbox.add_child(_pile_title_label)

	var pile_scroll := ScrollContainer.new()
	pile_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pile_vbox.add_child(pile_scroll)

	_pile_content_label = Label.new()
	_pile_content_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pile_content_label.add_theme_font_size_override("font_size", 15)
	_pile_content_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	pile_scroll.add_child(_pile_content_label)

	var close_pile_btn := Button.new()
	close_pile_btn.text = "关闭"
	close_pile_btn.custom_minimum_size = Vector2(0, 42)
	close_pile_btn.pressed.connect(func() -> void:
		_pile_overlay.visible = false
		_sync_hand_interaction_lock()
	)
	pile_vbox.add_child(close_pile_btn)

	# 3. 战斗胜负结算弹窗
	_result_overlay = ColorRect.new()
	_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.color = Color(0.0, 0.0, 0.0, 0.80)
	_result_overlay.z_index = 270
	_result_overlay.visible = false
	add_child(_result_overlay)

	var res_center := CenterContainer.new()
	res_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.add_child(res_center)

	var res_panel := _make_panel(Color("#151926"), Color("#f59e0b"))
	res_panel.custom_minimum_size = Vector2(460, 270)
	res_center.add_child(res_panel)

	var res_vbox := VBoxContainer.new()
	res_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	res_vbox.add_theme_constant_override("separation", 16)
	res_panel.add_child(res_vbox)

	_result_title_label = Label.new()
	_result_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_title_label.add_theme_font_size_override("font_size", 28)
	res_vbox.add_child(_result_title_label)

	_result_detail_label = Label.new()
	_result_detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_detail_label.add_theme_font_size_override("font_size", 15)
	_result_detail_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	res_vbox.add_child(_result_detail_label)

	var res_btns := HBoxContainer.new()
	res_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	res_btns.add_theme_constant_override("separation", 16)
	res_vbox.add_child(res_btns)

	var retry_btn := Button.new()
	retry_btn.text = "再战一局"
	retry_btn.custom_minimum_size = Vector2(150, 44)
	retry_btn.pressed.connect(func() -> void: retry_battle_requested.emit())
	res_btns.add_child(retry_btn)

	var draft_btn := Button.new()
	draft_btn.text = "重新选牌"
	draft_btn.custom_minimum_size = Vector2(150, 44)
	draft_btn.pressed.connect(func() -> void: return_to_draft_requested.emit())
	res_btns.add_child(draft_btn)


# === 双模交互与目标瞄准处理 ===

func _hit_test_enemy(global_pos: Vector2) -> int:
	var enemy: UnitState = _controller.state.get_primary_enemy()
	if enemy == null or not enemy.is_alive() or _enemy_hit_area == null:
		return -1
	var rect: Rect2 = _enemy_hit_area.get_global_rect().grow(38.0)
	return 0 if rect.has_point(global_pos) else -1


func _on_arena_background_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event
	if mb.button_index != MOUSE_BUTTON_LEFT or not mb.pressed:
		return
	if _controller.state.phase != CombatState.Phase.PLAYER_TURN:
		return
	# 单手点选非指向牌后，点击战场释放区直接打出；否则点击空白处取消选中
	var sel: Dictionary = _hand_arc.get_selected_entry()
	if not sel.is_empty() and bool(sel["playable"]) and str(sel["target_type"]) != "enemy":
		if mb.global_position.y < get_viewport_rect().size.y * HandArcLayout.PLAY_LINE_RATIO:
			_hand_arc.try_play_selected_non_target()
			return
	_hand_arc.clear_selection()


func _on_enemy_area_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event
	if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
		if _hand_arc.try_play_selected_on_enemy(0):
			accept_event()


func _on_hand_card_selected(card_uid: int) -> void:
	var sel: Dictionary = _hand_arc.get_selected_entry()
	if sel.is_empty():
		_refresh_target_reticle(false, false)
		return
	var playable: bool = bool(sel["playable"])
	var is_enemy_target: bool = (str(sel["target_type"]) == "enemy")
	var def: CardDefinition = sel["def"]

	if playable and is_enemy_target:
		_refresh_target_reticle(true, false)
		_play_zone_panel.visible = false
	elif playable:
		_refresh_target_reticle(false, false)
		_play_zone_label.text = "向上拖入战场 或 点击此处打出【%s】" % def.name
		_play_zone_panel.visible = true
	else:
		_refresh_target_reticle(false, false)
		_play_zone_panel.visible = false
	# 选中时确保实时预览文案同步
	var inst: CardInstance = _controller.state.find_hand_card(card_uid)
	if inst != null:
		_hand_arc.update_card_description(card_uid, _controller.preview_card_description(inst, 0))


func _on_hand_selection_cleared() -> void:
	_refresh_target_reticle(false, false)
	_play_zone_panel.visible = false


func _on_hand_card_play_requested(card_uid: int, target_enemy_index: int) -> void:
	_refresh_target_reticle(false, false)
	_play_zone_panel.visible = false
	_targeting_arrow.stop_arrow()
	_is_targeting_drag = false
	_targeting_card_uid = -1
	_controller.play_card(card_uid, target_enemy_index)
	_refresh_all()


func _on_targeting_started(card_uid: int, origin_global: Vector2) -> void:
	_is_targeting_drag = true
	_targeting_card_uid = card_uid
	_play_zone_panel.visible = false
	_targeting_arrow.start_arrow(origin_global, get_viewport().get_mouse_position())
	_refresh_target_reticle(true, false)


func _on_targeting_moved(pointer_global: Vector2) -> void:
	if not _is_targeting_drag:
		return
	var hit_idx: int = _hit_test_enemy(pointer_global)
	var locked: bool = (hit_idx >= 0)
	_targeting_arrow.update_arrow(pointer_global, locked)
	_refresh_target_reticle(true, locked)
	if locked:
		var inst: CardInstance = _controller.state.find_hand_card(_targeting_card_uid)
		if inst != null:
			_hand_arc.update_card_description(_targeting_card_uid, _controller.preview_card_description(inst, hit_idx))


func _on_targeting_ended() -> void:
	_is_targeting_drag = false
	_targeting_card_uid = -1
	_targeting_arrow.stop_arrow()
	_refresh_target_reticle(false, false)


func _on_play_zone_highlight_changed(active: bool, card_name: String) -> void:
	if active:
		_play_zone_label.text = "松手立即打出【%s】！" % card_name
		_play_zone_panel.visible = true
	else:
		_play_zone_panel.visible = false


func _refresh_target_reticle(can_target: bool, locked_on: bool) -> void:
	if _enemy_reticle_style == null:
		return
	var enemy: UnitState = _controller.state.get_primary_enemy()
	if enemy == null or not enemy.is_alive() or not can_target:
		_enemy_reticle_style.border_color = Color(1.0, 0.25, 0.25, 0.0)
		_enemy_reticle_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		_enemy_reticle_label.text = ""
	elif locked_on:
		_enemy_reticle_style.border_color = Color("#ef4444")
		_enemy_reticle_style.bg_color = Color(0.85, 0.12, 0.12, 0.22)
		_enemy_reticle_label.text = "▼ 松手攻击：%s ▼" % enemy.name
		_enemy_reticle_label.add_theme_color_override("font_color", Color("#fecaca"))
	else:
		_enemy_reticle_style.border_color = Color(0.96, 0.62, 0.04, 0.80)
		_enemy_reticle_style.bg_color = Color(0.96, 0.62, 0.04, 0.08)
		_enemy_reticle_label.text = "拖向此处 或 点击攻击"
		_enemy_reticle_label.add_theme_color_override("font_color", Color("#fde68a"))


func _on_end_turn_pressed() -> void:
	_hand_arc.clear_selection()
	_controller.end_player_turn()
	_refresh_all()


# === 战斗事件演出与浮动飘字 ===

func _on_combat_events(events: Array) -> void:
	for ev in events:
		if not (ev is Dictionary):
			continue
		var etype: String = str(ev.get("type", ""))
		match etype:
			"turn_started":
				_push_log("--- 第 %d 回合开始 ---" % int(ev.get("turn", 1)))
			"card_played":
				_push_log("打出【%s】（%d费）" % [str(ev.get("card_name", "")), int(ev.get("cost", 0))])
			"damage_dealt":
				var target_id: String = str(ev.get("target_id", ""))
				var raw_amt: int = int(ev.get("raw_amount", 0))
				var blocked: int = int(ev.get("blocked", 0))
				var hp_dmg: int = int(ev.get("hp_damage", 0))
				if target_id == "player":
					_push_log("你受到 %d 伤害（格挡 %d，扣血 %d）" % [raw_amt, blocked, hp_dmg])
					_flash_unit(_hero_portrait_frame, Color(1.0, 0.32, 0.32, 1.0))
					var txt: String = "格挡!" if hp_dmg == 0 else "-%d" % hp_dmg
					var col: Color = Color("#60a5fa") if hp_dmg == 0 else Color("#f87171")
					_spawn_unit_float(_hero_portrait_frame, txt, col, 28)
				else:
					_push_log("对铁颚守卫造成 %d 伤害（格挡 %d，扣血 %d）" % [raw_amt, blocked, hp_dmg])
					_flash_unit(_enemy_portrait_frame, Color(1.0, 0.50, 0.30, 1.0))
					var etxt: String = "格挡!" if hp_dmg == 0 else "-%d!" % hp_dmg
					var ecol: Color = Color("#93c5fd") if hp_dmg == 0 else Color("#fb923c")
					_spawn_unit_float(_enemy_portrait_frame, etxt, ecol, 30)
			"hp_lost":
				var amt: int = int(ev.get("amount", 0))
				_push_log("自残失去 %d 点生命（无视护甲）" % amt)
				_flash_unit(_hero_portrait_frame, Color(0.95, 0.15, 0.42, 1.0))
				_spawn_unit_float(_hero_portrait_frame, "-%d 自残" % amt, Color("#fb7185"), 24)
			"block_gained":
				var uid: String = str(ev.get("unit_id", ""))
				var blk: int = int(ev.get("amount", 0))
				if uid == "player":
					_push_log("获得 %d 点护甲" % blk)
					_spawn_unit_float(_hero_portrait_frame, "+%d 护甲" % blk, Color("#38bdf8"), 24)
				else:
					_push_log("敌人获得 %d 点护甲" % blk)
					_spawn_unit_float(_enemy_portrait_frame, "+%d 护甲" % blk, Color("#60a5fa"), 22)
			"status_changed":
				var sid: String = str(ev.get("status", ""))
				var delta: int = int(ev.get("delta", 0))
				var val: int = int(ev.get("value", 0))
				var trig: String = str(ev.get("trigger", ""))
				var is_p: bool = (str(ev.get("unit_id", "")) == "player")
				var anchor: Control = _hero_portrait_frame if is_p else _enemy_portrait_frame
				if trig == "rupture":
					_push_log("【撕裂】触发！你获得 +%d 力量（当前 %d）" % [delta, val])
					_spawn_unit_float(anchor, "撕裂 力量 +%d!" % delta, Color("#facc15"), 26)
				elif delta > 0:
					var unit_label: String = "你" if is_p else "敌人"
					_push_log("%s获得 %s +%d（当前 %d）" % [unit_label, _status_cn(sid), delta, val])
					var scol: Color = Color("#fde047") if sid == "strength" else Color("#c084fc")
					_spawn_unit_float(anchor, "%s +%d" % [_status_cn(sid), delta], scol, 24)
			"card_exhausted":
				_push_log("【%s】已被消耗" % str(ev.get("card_name", "")))
			"power_activated":
				var pname: String = str(ev.get("card_name", ""))
				_push_log("能力【%s】已持续生效！" % pname)
				_spawn_unit_float(_hero_portrait_frame, "【%s】激活!" % pname, Color("#fbbf24"), 24)
			"enemy_action_started":
				_push_log("敌人施展【%s】！" % str(ev.get("move_name", "")))
			"combat_ended":
				var res: String = str(ev.get("result", ""))
				_push_log("战斗胜利！" if res == "victory" else "战斗失败...")


func _spawn_unit_float(anchor: Control, text: String, color: Color, font_size: int) -> void:
	if _floating_text == null or anchor == null or not anchor.is_inside_tree():
		return
	var r: Rect2 = anchor.get_global_rect()
	var pos: Vector2 = Vector2(r.position.x + r.size.x * 0.5, r.position.y + 18.0)
	_floating_text.spawn_text(pos, text, color, font_size)


func _refresh_all() -> void:
	var st: CombatState = _controller.state
	var hero: UnitState = st.player
	var enemy: UnitState = st.get_primary_enemy()

	_turn_label.text = "第 %d 回合  ·  尖塔底层  ·  %s" % [st.turn_number, hero.name]

	# 刷新英雄
	_hero_name_label.text = hero.name
	_hero_hp_bar.max_value = hero.max_hp
	_hero_hp_bar.value = hero.hp
	var hero_blk_txt: String = "  |  护甲 %d" % hero.block if hero.block > 0 else ""
	_hero_hp_label.text = "HP %d / %d%s" % [hero.hp, hero.max_hp, hero_blk_txt]
	_hero_status_label.text = _format_statuses(hero)

	# 刷新敌人
	if enemy != null:
		_enemy_name_label.text = enemy.name
		_enemy_intent_label.text = "下回合意图：" + DamageCalculator.format_enemy_intent(enemy, hero)
		_enemy_hp_bar.max_value = enemy.max_hp
		_enemy_hp_bar.value = enemy.hp
		var enemy_blk_txt: String = "  |  护甲 %d" % enemy.block if enemy.block > 0 else ""
		_enemy_hp_label.text = "HP %d / %d%s" % [enemy.hp, enemy.max_hp, enemy_blk_txt]
		_enemy_status_label.text = _format_statuses(enemy)

	# 刷新能量与牌堆
	_energy_label.text = "%d / %d" % [st.energy, st.max_energy]
	_draw_pile_btn.text = "抽牌 %d" % st.draw_pile.size()
	_discard_pile_btn.text = "弃牌 %d" % st.discard_pile.size()
	_exhaust_pile_btn.text = "消耗 %d" % st.exhaust_pile.size()
	_end_turn_btn.disabled = (st.phase != CombatState.Phase.PLAYER_TURN)

	# 刷新底部半弧形手牌
	var payloads: Array[Dictionary] = []
	for card_inst in st.hand:
		payloads.append({
			"uid": card_inst.uid,
			"def": card_inst.definition,
			"cost": card_inst.get_effective_cost(),
			"description": _controller.preview_card_description(card_inst, 0),
			"playable": _controller.can_play_card(card_inst.uid)
		})
	_hand_arc.set_hand_cards(payloads, _card_db)
	_refresh_target_reticle(false, false)
	_play_zone_panel.visible = false

	# 挂起手牌选择（燃烧契约）
	if st.phase == CombatState.Phase.PENDING_HAND_CHOICE:
		_show_hand_choice_modal()
	else:
		_choice_overlay.visible = false

	# 胜负结算
	if st.is_combat_over():
		_show_result_modal()
	else:
		_result_overlay.visible = false

	_sync_hand_interaction_lock()


func _sync_hand_interaction_lock() -> void:
	var blocked: bool = (
		_controller.state.phase != CombatState.Phase.PLAYER_TURN
		or _choice_overlay.visible
		or _pile_overlay.visible
		or _result_overlay.visible
	)
	_hand_arc.interaction_enabled = not blocked


func _show_hand_choice_modal() -> void:
	_choice_overlay.visible = true
	_choice_prompt_label.text = str(_controller.state.pending_hand_choice.get("prompt", "请选择 1 张手牌消耗"))
	for child in _choice_cards_box.get_children():
		child.queue_free()

	for card_inst in _controller.state.hand:
		var cv := CardView.new()
		cv.custom_minimum_size = Vector2(158, 224)
		var desc: String = _controller.preview_card_description(card_inst, 0)
		cv.setup(card_inst.definition, _card_db, desc, card_inst.uid, card_inst.get_effective_cost())
		cv.set_card_state(false, true, "点击消耗此牌")
		cv.card_clicked.connect(func(clicked: CardView) -> void:
			_controller.submit_hand_selection(clicked.card_uid)
			_refresh_all()
		)
		_choice_cards_box.add_child(cv)


func _show_pile_modal(title: String, pile: Array[CardInstance]) -> void:
	_hand_arc.clear_selection()
	_pile_overlay.visible = true
	_sync_hand_interaction_lock()
	_pile_title_label.text = "%s（共 %d 张）" % [title, pile.size()]
	if pile.is_empty():
		_pile_content_label.text = "当前为空。"
		return
	var lines: Array[String] = []
	for i in range(pile.size()):
		var c: CardInstance = pile[i]
		lines.append("%d. [%d费] %s —— %s" % [
			i + 1,
			c.get_effective_cost(),
			c.definition.name,
			c.definition.description_template.replace("\n", " ")
		])
	_pile_content_label.text = "\n".join(lines)


func _show_combat_log_modal() -> void:
	_hand_arc.clear_selection()
	_pile_overlay.visible = true
	_sync_hand_interaction_lock()
	_pile_title_label.text = "本场战斗记录"
	_pile_content_label.text = "\n".join(_log_lines) if not _log_lines.is_empty() else "暂无战斗记录。"


func _show_result_modal() -> void:
	_result_overlay.visible = true
	var st: CombatState = _controller.state
	var is_win: bool = (st.phase == CombatState.Phase.VICTORY)
	_result_title_label.text = "战斗胜利！" if is_win else "战斗失败"
	_result_title_label.add_theme_color_override("font_color", Color("#fde047") if is_win else Color("#f87171"))
	_result_detail_label.text = "本场耗时 %d 回合\n英雄剩余生命：%d / %d\n最终力量：%d  |  已消耗卡牌：%d 张" % [
		st.turn_number,
		st.player.hp,
		st.player.max_hp,
		st.player.get_status("strength"),
		st.exhaust_pile.size()
	]


func _flash_unit(frame: PanelContainer, tint: Color) -> void:
	if frame == null or not frame.is_inside_tree():
		return
	frame.modulate = tint
	var tween: Tween = create_tween()
	tween.tween_property(frame, "modulate", Color.WHITE, 0.24)


func _push_log(msg: String) -> void:
	_log_lines.append(msg)
	while _log_lines.size() > 40:
		_log_lines.pop_front()


func _format_statuses(unit: UnitState) -> String:
	var parts: Array[String] = []
	for sid in unit.statuses.keys():
		parts.append("[%s %d]" % [_status_cn(str(sid)), int(unit.statuses[sid])])
	if parts.is_empty():
		return ""
	return "  ".join(parts)


func _status_cn(sid: String) -> String:
	match sid:
		"strength":
			return "力量"
		"vulnerable":
			return "易伤"
		"rupture":
			return "撕裂"
		_:
			return sid


func _make_portrait_frame(tex_path: String, border_color: Color) -> PanelContainer:
	var frame := _make_panel(Color("#0f131c"), border_color)
	frame.custom_minimum_size = Vector2(184, 184)
	var tex_rect := TextureRect.new()
	tex_rect.custom_minimum_size = Vector2(164, 164)
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(tex_path):
		tex_rect.texture = load(tex_path)
	frame.add_child(tex_rect)
	return frame


func _make_hp_bar(fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(216, 20)
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#1f2937")
	bg.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


func _make_panel(bg_color: Color, border_color: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	return panel
