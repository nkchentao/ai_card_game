class_name RestSiteView
extends Control

## Phase 4.1：1:1 复刻《杀戮尖塔》营火休息处 UI 与交互流程：
## - 主屏居中提问「你想要做什么？」，中央并排两个经典动作按钮：【休息】（回 30% 最大生命）与【锻造】（升级 1 张牌）；
## - 锻造严格遵循《杀戮尖塔》两步确认：全屏选牌网格（左下【取消】）→ 中央【原版 → 升级版+】对比确认屏（左下【取消】/ 右下【确认】）；
## - 动作完成后，右下角直接亮出经典【前进 →】按钮返回地图。
signal rest_completed(new_hp: int, new_deck_ids: Array[String])
signal retry_rest_requested()

const GIRYA_MAX_LIFTS: int = 3
const SACRIFICE_MAX_HP_COST: int = 5
const SACRIFICE_MIN_MAX_HP: int = 10
const SACRIFICE_MIN_DECK_SIZE: int = 5

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _act_boss_enemy_ids: Array[String] = []
var _floor_num: int = 6
var _difficulty_level: int = 5
var _deck_ids: Array[String] = []
var _hp: int = 80
var _max_hp: int = 80
var _gold: int = 99
var _extra_heal_bonus: int = 0
var _run_bonuses: Dictionary = {}
var _owned_relics: Array = []
var _action_done: bool = false
var _last_action_kind: String = ""
var _pending_strength_gain: int = 0
var _pending_girya_lift_delta: int = 0
var _pending_max_hp_delta: int = 0
var _pending_ritual_gain: int = 0
var _selected_upgrade_deck_idx: int = -1
var _selected_sacrifice_deck_idx: int = -1

var _hp_label: Label = null
var _gold_label: Label = null
var _strength_pill_box: PanelContainer = null
var _strength_label: Label = null
var _ritual_pill_box: PanelContainer = null
var _ritual_label: Label = null
var _relics_bar: HBoxContainer = null
var _relic_toast_panel: PanelContainer = null
var _relic_toast_label: Label = null
var _retry_btn: Button = null
var _deck_btn: Button = null
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0

var _prompt_label: Label = null
var _choices_row: HBoxContainer = null
var _rest_btn: Button = null
var _rest_ai_badge: PanelContainer = null
var _rest_sub_label: Label = null
var _smith_btn: Button = null
var _smith_ai_badge: PanelContainer = null
var _smith_sub_label: Label = null
var _lift_col: VBoxContainer = null
var _lift_btn: Button = null
var _lift_sub_label: Label = null
var _sacrifice_col: VBoxContainer = null
var _sacrifice_btn: Button = null
var _sacrifice_sub_label: Label = null
var _done_box: VBoxContainer = null
var _done_label: Label = null
var _proceed_btn: Button = null

# 休息两步确认层
var _rest_confirm_overlay: ColorRect = null
var _rest_confirm_detail: Label = null
var _rest_confirm_btn: Button = null

# 举重两步确认层
var _lift_confirm_overlay: ColorRect = null
var _lift_confirm_detail: Label = null
var _lift_confirm_btn: Button = null

# 锻造选牌全屏网格
var _smith_overlay: ColorRect = null
var _smith_grid: GridContainer = null

# 锻造升级对比确认屏（原版 → 升级版+）
var _preview_overlay: ColorRect = null
var _preview_before_holder: Control = null
var _preview_after_holder: Control = null

# 邪教徒营火【献祭】选牌网格与二次确认屏（移除 1 牌 → 获赠金羽+ & 永久开局仪式 +1）
var _sacrifice_overlay: ColorRect = null
var _sacrifice_grid: GridContainer = null
var _sacrifice_preview_overlay: ColorRect = null
var _sacrifice_detail_label: Label = null
var _sacrifice_before_holder: Control = null
var _sacrifice_after_holder: Control = null

# 当前卡组只读查看层
var _deck_overlay: ColorRect = null
var _deck_grid: GridContainer = null


func setup(card_db: CardDatabase, enemy_db: EnemyDatabase = null) -> void:
	_card_db = card_db
	_enemy_db = enemy_db
	_build_ui()


func set_act_boss_enemy_ids(boss_ids: Array[String]) -> void:
	_act_boss_enemy_ids = boss_ids.duplicate()


func set_ai_context(floor_num: int, difficulty_level: int = 5) -> void:
	_floor_num = maxi(0, floor_num)
	_difficulty_level = clampi(difficulty_level, 1, 5)


func open_rest_site(
		_site_title: String,
		deck_ids: Array[String],
		hp: int,
		max_hp: int,
		gold: int,
		extra_heal_bonus: int = 0,
		run_bonuses: Dictionary = {}
	) -> void:
	_deck_ids = deck_ids.duplicate()
	_max_hp = maxi(1, max_hp)
	_hp = clampi(hp, 1, _max_hp)
	_gold = maxi(0, gold)
	_extra_heal_bonus = maxi(0, extra_heal_bonus)
	_run_bonuses = run_bonuses.duplicate(true)
	_owned_relics = (_run_bonuses.get("relics", []) as Array).duplicate(true) if (_run_bonuses.get("relics", []) is Array) else []
	_action_done = false
	_last_action_kind = ""
	_pending_strength_gain = 0
	_pending_girya_lift_delta = 0
	_pending_max_hp_delta = 0
	_pending_ritual_gain = 0
	_selected_upgrade_deck_idx = -1
	_selected_sacrifice_deck_idx = -1
	_rest_confirm_overlay.visible = false
	if _lift_confirm_overlay != null:
		_lift_confirm_overlay.visible = false
	if _sacrifice_overlay != null:
		_sacrifice_overlay.visible = false
	if _sacrifice_preview_overlay != null:
		_sacrifice_preview_overlay.visible = false
	if _relic_toast_panel != null:
		_relic_toast_panel.visible = false
	_smith_overlay.visible = false
	_preview_overlay.visible = false
	_deck_overlay.visible = false
	_rebuild_relics_bar()
	_refresh_ui()
	_refresh_fullscreen_btn_text()


func get_pending_strength_gain() -> int:
	return _pending_strength_gain


func get_pending_girya_lift_delta() -> int:
	return _pending_girya_lift_delta


func get_pending_max_hp_delta() -> int:
	return _pending_max_hp_delta


func get_pending_ritual_gain() -> int:
	return _pending_ritual_gain


func get_last_action_kind() -> String:
	return _last_action_kind


func reopen_existing_state() -> void:
	## 从地图返回尚未进入下一关的休息处：展示当前状态，玩家可随时点击顶栏【重选】撤销刚才的休息/锻造/举重/献祭重新选择
	_selected_upgrade_deck_idx = -1
	_selected_sacrifice_deck_idx = -1
	_rest_confirm_overlay.visible = false
	if _lift_confirm_overlay != null:
		_lift_confirm_overlay.visible = false
	if _sacrifice_overlay != null:
		_sacrifice_overlay.visible = false
	if _sacrifice_preview_overlay != null:
		_sacrifice_preview_overlay.visible = false
	_smith_overlay.visible = false
	_preview_overlay.visible = false
	_deck_overlay.visible = false
	_refresh_ui()
	_refresh_fullscreen_btn_text()


func should_enable_fullscreen_hotspot() -> bool:
	# 休息处所有子遮罩均 offset_top = 46，顶栏 [全屏] 按钮始终暴露可点，只要页面可见即保持热区启用
	return visible


func _process(delta: float) -> void:
	FullscreenHelper.sync_web_button_hotspot("rest", _fullscreen_btn, should_enable_fullscreen_hotspot())
	if not visible:
		return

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
	shade.color = Color(0.05, 0.04, 0.07, 0.84)
	add_child(shade)

	# 顶部统一精简信息栏（与《杀戮尖塔》顶部状态条一致）
	var top_bar_bg := PanelContainer.new()
	top_bar_bg.anchor_left = 0.0
	top_bar_bg.anchor_right = 1.0
	top_bar_bg.offset_bottom = 46.0
	var tb_st := StyleBoxFlat.new()
	tb_st.bg_color = Color(0.07, 0.09, 0.14, 0.94)
	tb_st.border_color = Color("#475569")
	tb_st.border_width_bottom = 1
	tb_st.content_margin_left = 16
	tb_st.content_margin_right = 16
	tb_st.content_margin_top = 6
	tb_st.content_margin_bottom = 6
	top_bar_bg.add_theme_stylebox_override("panel", tb_st)
	add_child(top_bar_bg)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	top_bar_bg.add_child(top_bar)

	var title_lbl := Label.new()
	title_lbl.text = "休息处"
	title_lbl.add_theme_font_size_override("font_size", 18)
	title_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	top_bar.add_child(title_lbl)

	_hp_label = _make_pill("生命 80 / 80", Color(0.24, 0.08, 0.11, 0.92), Color("#f87171"), Color("#fecaca"), top_bar)
	_gold_label = _make_pill("金币 99 G", Color(0.24, 0.18, 0.06, 0.92), Color("#facc15"), Color("#fef08a"), top_bar)
	_strength_label = _make_pill("永久力量 +0", Color(0.28, 0.09, 0.07, 0.94), Color("#ef4444"), Color("#fecaca"), top_bar)
	_strength_pill_box = _strength_label.get_parent() as PanelContainer
	_strength_pill_box.visible = false

	_ritual_label = _make_pill("开局仪式 +0", Color(0.24, 0.08, 0.30, 0.94), Color("#e879f9"), Color("#f5d0fe"), top_bar)
	_ritual_pill_box = _ritual_label.get_parent() as PanelContainer
	_ritual_pill_box.visible = false

	var relic_scroll := ScrollContainer.new()
	relic_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	relic_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	relic_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	relic_scroll.custom_minimum_size = Vector2(80, 32)
	top_bar.add_child(relic_scroll)

	_relics_bar = HBoxContainer.new()
	_relics_bar.alignment = BoxContainer.ALIGNMENT_BEGIN
	_relics_bar.add_theme_constant_override("separation", 6)
	relic_scroll.add_child(_relics_bar)

	_retry_btn = _make_btn("重开", Vector2(78, 32), Color("#78350f"), Color("#fbbf24"))
	_retry_btn.pressed.connect(func() -> void: retry_rest_requested.emit())
	top_bar.add_child(_retry_btn)

	_deck_btn = _make_btn("卡组 (12)", Vector2(114, 32), Color("#1e3450"), Color("#60a5fa"))
	_deck_btn.pressed.connect(_open_deck_modal)
	top_bar.add_child(_deck_btn)

	_fullscreen_btn = _make_btn("全屏", Vector2(78, 32), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	top_bar.add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)

	# 中央《杀戮尖塔》经典营火提问与双圆角大按钮
	var center := CenterContainer.new()
	center.anchor_left = 0.0
	center.anchor_right = 1.0
	center.anchor_top = 0.0
	center.anchor_bottom = 1.0
	center.offset_top = 46.0
	add_child(center)

	var main_vb := VBoxContainer.new()
	main_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vb.add_theme_constant_override("separation", 28)
	center.add_child(main_vb)

	_prompt_label = Label.new()
	_prompt_label.text = "你想要做什么？"
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 32)
	_prompt_label.add_theme_color_override("font_color", Color("#fef3c7"))
	_prompt_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_prompt_label.add_theme_constant_override("outline_size", 6)
	main_vb.add_child(_prompt_label)

	_choices_row = HBoxContainer.new()
	_choices_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_choices_row.add_theme_constant_override("separation", 72)
	main_vb.add_child(_choices_row)

	# 选项 1：休息（经典大图标按钮 + 下方极简数值说明）
	var rest_col := VBoxContainer.new()
	rest_col.alignment = BoxContainer.ALIGNMENT_CENTER
	rest_col.add_theme_constant_override("separation", 10)
	_choices_row.add_child(rest_col)

	_rest_btn = _make_campfire_option_btn("rest", "休息", Color("#166534"), Color("#4ade80"))
	_rest_btn.pressed.connect(_open_rest_confirm)
	_rest_ai_badge = _make_rest_ai_pill("★ AI推荐")
	_rest_btn.add_child(_rest_ai_badge)
	rest_col.add_child(_rest_btn)

	_rest_sub_label = Label.new()
	_rest_sub_label.text = "回复 30% 最大生命 (+24)"
	_rest_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rest_sub_label.add_theme_font_size_override("font_size", 15)
	_rest_sub_label.add_theme_color_override("font_color", Color("#bbf7d0"))
	rest_col.add_child(_rest_sub_label)

	# 选项 2：锻造
	var smith_col := VBoxContainer.new()
	smith_col.alignment = BoxContainer.ALIGNMENT_CENTER
	smith_col.add_theme_constant_override("separation", 10)
	_choices_row.add_child(smith_col)

	_smith_btn = _make_campfire_option_btn("smith", "锻造", Color("#9a3412"), Color("#fb923c"))
	_smith_btn.pressed.connect(_open_smith_overlay)
	_smith_ai_badge = _make_rest_ai_pill("★ AI推荐")
	_smith_btn.add_child(_smith_ai_badge)
	smith_col.add_child(_smith_btn)

	_smith_sub_label = Label.new()
	_smith_sub_label.text = "升级牌组中的一张牌"
	_smith_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_smith_sub_label.add_theme_font_size_override("font_size", 15)
	_smith_sub_label.add_theme_color_override("font_color", Color("#fed7aa"))
	smith_col.add_child(_smith_sub_label)

	# 选项 3：举重（持有【壶铃 / 杠铃 girya】或【微型帐篷 miniature_tent】时解锁！）
	_lift_col = VBoxContainer.new()
	_lift_col.alignment = BoxContainer.ALIGNMENT_CENTER
	_lift_col.add_theme_constant_override("separation", 10)
	_lift_col.visible = false
	_choices_row.add_child(_lift_col)

	_lift_btn = _make_campfire_option_btn("lift", "举重", Color("#991b1b"), Color("#f87171"))
	_lift_btn.pressed.connect(_open_lift_confirm)
	_lift_col.add_child(_lift_btn)

	_lift_sub_label = Label.new()
	_lift_sub_label.text = "永久获得 +1 力量 (已举 0/3 次)"
	_lift_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lift_sub_label.add_theme_font_size_override("font_size", 15)
	_lift_sub_label.add_theme_color_override("font_color", Color("#fecaca"))
	_lift_col.add_child(_lift_sub_label)

	# 选项 4：献祭（牌组含邪教徒 / 血染 / 仪式体系时解锁：消耗最大生命移除 1 牌，永久开局仪式 +1 并获赠《金羽+》！）
	_sacrifice_col = VBoxContainer.new()
	_sacrifice_col.alignment = BoxContainer.ALIGNMENT_CENTER
	_sacrifice_col.add_theme_constant_override("separation", 10)
	_sacrifice_col.visible = false
	_choices_row.add_child(_sacrifice_col)

	_sacrifice_btn = _make_campfire_option_btn("sacrifice", "献祭", Color("#581c87"), Color("#e879f9"))
	_sacrifice_btn.pressed.connect(_open_sacrifice_overlay)
	_sacrifice_col.add_child(_sacrifice_btn)

	_sacrifice_sub_label = Label.new()
	_sacrifice_sub_label.text = "-5 最大生命 · 删 1 牌 · 开局仪式+1 & 金羽+"
	_sacrifice_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sacrifice_sub_label.add_theme_font_size_override("font_size", 14)
	_sacrifice_sub_label.add_theme_color_override("font_color", Color("#f5d0fe"))
	_sacrifice_col.add_child(_sacrifice_sub_label)

	# 完成态简短文字提示（保留 _done_box 兼容既有测试）
	_done_box = VBoxContainer.new()
	_done_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_done_box.visible = false
	main_vb.add_child(_done_box)

	_done_label = Label.new()
	_done_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_done_label.add_theme_font_size_override("font_size", 22)
	_done_label.add_theme_color_override("font_color", Color("#86efac"))
	_done_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_done_label.add_theme_constant_override("outline_size", 4)
	_done_box.add_child(_done_label)

	# 严格还原《杀戮尖塔》右下角【前进 →】按钮
	_proceed_btn = _make_btn("前进 →", Vector2(198, 54), Color("#166534"), Color("#fde047"))
	_proceed_btn.anchor_left = 1.0
	_proceed_btn.anchor_right = 1.0
	_proceed_btn.anchor_top = 1.0
	_proceed_btn.anchor_bottom = 1.0
	_proceed_btn.offset_left = -226.0
	_proceed_btn.offset_right = -28.0
	_proceed_btn.offset_top = -82.0
	_proceed_btn.offset_bottom = -28.0
	_proceed_btn.add_theme_font_size_override("font_size", 19)
	_proceed_btn.visible = false
	_proceed_btn.pressed.connect(func() -> void: rest_completed.emit(_hp, _deck_ids.duplicate()))
	add_child(_proceed_btn)

	_build_rest_confirm_overlay()
	_build_lift_confirm_overlay()
	_build_smith_overlay()
	_build_preview_overlay()
	_build_sacrifice_overlays()
	_build_deck_overlay()
	_build_relic_toast()


func _build_rest_confirm_overlay() -> void:
	## 营火休息两步确认层：左下【取消】+ 右下【确认】，防误触消耗唯一营火机会
	_rest_confirm_overlay = ColorRect.new()
	_rest_confirm_overlay.anchor_left = 0.0
	_rest_confirm_overlay.anchor_right = 1.0
	_rest_confirm_overlay.anchor_top = 0.0
	_rest_confirm_overlay.anchor_bottom = 1.0
	_rest_confirm_overlay.offset_top = 46.0
	_rest_confirm_overlay.color = Color(0.02, 0.04, 0.08, 0.90)
	_rest_confirm_overlay.visible = false
	_rest_confirm_overlay.z_index = 90
	add_child(_rest_confirm_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rest_confirm_overlay.add_child(center)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 18)
	center.add_child(vb)

	var icon := _RestIconCanvas.new("rest")
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(icon)

	var tl := Label.new()
	tl.text = "确认在营火旁休息？"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 28)
	tl.add_theme_color_override("font_color", Color("#fef3c7"))
	tl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	tl.add_theme_constant_override("outline_size", 5)
	vb.add_child(tl)

	_rest_confirm_detail = Label.new()
	_rest_confirm_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rest_confirm_detail.add_theme_font_size_override("font_size", 18)
	_rest_confirm_detail.add_theme_color_override("font_color", Color("#86efac"))
	vb.add_child(_rest_confirm_detail)

	var cancel_btn := _make_btn("取消", Vector2(154, 50), Color("#7f1d1d"), Color("#fca5a5"))
	cancel_btn.anchor_left = 0.0
	cancel_btn.anchor_right = 0.0
	cancel_btn.anchor_top = 1.0
	cancel_btn.anchor_bottom = 1.0
	cancel_btn.offset_left = 26.0
	cancel_btn.offset_right = 180.0
	cancel_btn.offset_top = -76.0
	cancel_btn.offset_bottom = -26.0
	cancel_btn.add_theme_font_size_override("font_size", 18)
	cancel_btn.pressed.connect(func() -> void: _rest_confirm_overlay.visible = false)
	_rest_confirm_overlay.add_child(cancel_btn)

	_rest_confirm_btn = _make_btn("确认", Vector2(180, 52), Color("#15803d"), Color("#86efac"))
	_rest_confirm_btn.anchor_left = 1.0
	_rest_confirm_btn.anchor_right = 1.0
	_rest_confirm_btn.anchor_top = 1.0
	_rest_confirm_btn.anchor_bottom = 1.0
	_rest_confirm_btn.offset_left = -208.0
	_rest_confirm_btn.offset_right = -28.0
	_rest_confirm_btn.offset_top = -78.0
	_rest_confirm_btn.offset_bottom = -26.0
	_rest_confirm_btn.add_theme_font_size_override("font_size", 19)
	_rest_confirm_btn.pressed.connect(func() -> void:
		_rest_confirm_overlay.visible = false
		_do_rest_heal()
	)
	_rest_confirm_overlay.add_child(_rest_confirm_btn)


func _build_lift_confirm_overlay() -> void:
	## 营火【举重】两步确认层：左下【取消】+ 右下【确认】，防误触消耗唯一营火机会
	_lift_confirm_overlay = ColorRect.new()
	_lift_confirm_overlay.anchor_left = 0.0
	_lift_confirm_overlay.anchor_right = 1.0
	_lift_confirm_overlay.anchor_top = 0.0
	_lift_confirm_overlay.anchor_bottom = 1.0
	_lift_confirm_overlay.offset_top = 46.0
	_lift_confirm_overlay.color = Color(0.02, 0.04, 0.08, 0.90)
	_lift_confirm_overlay.visible = false
	_lift_confirm_overlay.z_index = 92
	add_child(_lift_confirm_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lift_confirm_overlay.add_child(center)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 18)
	center.add_child(vb)

	var icon := _RestIconCanvas.new("lift")
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(icon)

	var tl := Label.new()
	tl.text = "确认在营火旁举重锻炼？"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 28)
	tl.add_theme_color_override("font_color", Color("#fef3c7"))
	tl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	tl.add_theme_constant_override("outline_size", 5)
	vb.add_child(tl)

	_lift_confirm_detail = Label.new()
	_lift_confirm_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lift_confirm_detail.add_theme_font_size_override("font_size", 18)
	_lift_confirm_detail.add_theme_color_override("font_color", Color("#fca5a5"))
	vb.add_child(_lift_confirm_detail)

	var cancel_btn := _make_btn("取消", Vector2(154, 50), Color("#7f1d1d"), Color("#fca5a5"))
	cancel_btn.anchor_left = 0.0
	cancel_btn.anchor_right = 0.0
	cancel_btn.anchor_top = 1.0
	cancel_btn.anchor_bottom = 1.0
	cancel_btn.offset_left = 26.0
	cancel_btn.offset_right = 180.0
	cancel_btn.offset_top = -76.0
	cancel_btn.offset_bottom = -26.0
	cancel_btn.add_theme_font_size_override("font_size", 18)
	cancel_btn.pressed.connect(func() -> void: _lift_confirm_overlay.visible = false)
	_lift_confirm_overlay.add_child(cancel_btn)

	_lift_confirm_btn = _make_btn("确认", Vector2(180, 52), Color("#991b1b"), Color("#fca5a5"))
	_lift_confirm_btn.anchor_left = 1.0
	_lift_confirm_btn.anchor_right = 1.0
	_lift_confirm_btn.anchor_top = 1.0
	_lift_confirm_btn.anchor_bottom = 1.0
	_lift_confirm_btn.offset_left = -208.0
	_lift_confirm_btn.offset_right = -28.0
	_lift_confirm_btn.offset_top = -78.0
	_lift_confirm_btn.offset_bottom = -26.0
	_lift_confirm_btn.add_theme_font_size_override("font_size", 19)
	_lift_confirm_btn.pressed.connect(func() -> void:
		_lift_confirm_overlay.visible = false
		_do_lift_strength()
	)
	_lift_confirm_overlay.add_child(_lift_confirm_btn)


func _build_relic_toast() -> void:
	_relic_toast_panel = PanelContainer.new()
	_relic_toast_panel.anchor_left = 0.5
	_relic_toast_panel.anchor_right = 0.5
	_relic_toast_panel.offset_left = -220.0
	_relic_toast_panel.offset_right = 220.0
	_relic_toast_panel.offset_top = 54.0
	_relic_toast_panel.offset_bottom = 128.0
	_relic_toast_panel.z_index = 180
	_relic_toast_panel.visible = false
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.06, 0.08, 0.14, 0.96)
	st.border_color = Color("#fbbf24")
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	_relic_toast_panel.add_theme_stylebox_override("panel", st)
	_relic_toast_panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			_relic_toast_panel.visible = false
	)
	add_child(_relic_toast_panel)

	_relic_toast_label = Label.new()
	_relic_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_relic_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_relic_toast_label.add_theme_font_size_override("font_size", 13)
	_relic_toast_label.add_theme_color_override("font_color", Color("#fef3c7"))
	_relic_toast_panel.add_child(_relic_toast_label)


func _rebuild_relics_bar() -> void:
	if _relics_bar == null:
		return
	for c in _relics_bar.get_children():
		c.queue_free()
	for item in _owned_relics:
		if not (item is Dictionary):
			continue
		var rw := RelicBadgeWidget.new(item as Dictionary)
		rw.custom_minimum_size = Vector2(30, 30)
		rw.size = Vector2(30, 30)
		rw.relic_clicked.connect(_on_relic_badge_clicked)
		_relics_bar.add_child(rw)


func _on_relic_badge_clicked(relic_data: Dictionary) -> void:
	if _relic_toast_panel == null or _relic_toast_label == null:
		return
	var rid: String = str(relic_data.get("id", ""))
	var rar_lbl: String = RelicDatabase.get_rarity_label(str(relic_data.get("rarity", "starter")))
	var extra_note: String = ""
	if rid == "girya":
		var used: int = clampi(int(_run_bonuses.get("_girya_lifts", 0)) + _pending_girya_lift_delta, 0, GIRYA_MAX_LIFTS)
		extra_note = "\n【当前已举重：%d / %d 次】" % [used, GIRYA_MAX_LIFTS]
	_relic_toast_label.text = "【%s · %s】\n%s%s" % [rar_lbl, str(relic_data.get("name", "宝物")), str(relic_data.get("description", "")), extra_note]
	_relic_toast_panel.visible = true


func _make_campfire_option_btn(kind: String, label_txt: String, bg_c: Color, rim_c: Color) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(210, 168)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(bg_c.r * 0.45, bg_c.g * 0.45, bg_c.b * 0.45, 0.92)
	st.border_color = rim_c
	st.set_border_width_all(3)
	st.set_corner_radius_all(20)
	var st_h := st.duplicate() as StyleBoxFlat
	st_h.bg_color = Color(bg_c.r * 0.72, bg_c.g * 0.72, bg_c.b * 0.72, 0.96)
	btn.add_theme_stylebox_override("normal", st)
	btn.add_theme_stylebox_override("hover", st_h)
	btn.add_theme_stylebox_override("pressed", st_h)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	var icon := _RestIconCanvas.new(kind)
	vb.add_child(icon)

	var lbl := Label.new()
	lbl.text = label_txt
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 24)
	lbl.add_theme_color_override("font_color", Color("#ffffff"))
	lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(lbl)
	return btn


func _build_smith_overlay() -> void:
	_smith_overlay = ColorRect.new()
	_smith_overlay.anchor_left = 0.0
	_smith_overlay.anchor_right = 1.0
	_smith_overlay.anchor_top = 0.0
	_smith_overlay.anchor_bottom = 1.0
	_smith_overlay.offset_top = 46.0
	_smith_overlay.color = Color(0.03, 0.05, 0.09, 0.92)
	_smith_overlay.visible = false
	_smith_overlay.z_index = 40
	add_child(_smith_overlay)

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_right", 24)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 84)
	_smith_overlay.add_child(m)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	m.add_child(vb)

	var tl := Label.new()
	tl.text = "选择一张要升级的牌"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 26)
	tl.add_theme_color_override("font_color", Color("#fef3c7"))
	vb.add_child(tl)

	var scroll := TouchScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(scroll)

	_smith_grid = GridContainer.new()
	_smith_grid.columns = 5
	_smith_grid.add_theme_constant_override("h_separation", 16)
	_smith_grid.add_theme_constant_override("v_separation", 16)
	scroll.add_child(_smith_grid)

	# 严格还原《杀戮尖塔》左下角红底【取消】按钮
	var cancel_btn := _make_btn("取消", Vector2(154, 48), Color("#7f1d1d"), Color("#fca5a5"))
	cancel_btn.anchor_left = 0.0
	cancel_btn.anchor_right = 0.0
	cancel_btn.anchor_top = 1.0
	cancel_btn.anchor_bottom = 1.0
	cancel_btn.offset_left = 26.0
	cancel_btn.offset_right = 180.0
	cancel_btn.offset_top = -74.0
	cancel_btn.offset_bottom = -26.0
	cancel_btn.add_theme_font_size_override("font_size", 18)
	cancel_btn.pressed.connect(func() -> void: _smith_overlay.visible = false)
	_smith_overlay.add_child(cancel_btn)


func _build_preview_overlay() -> void:
	_preview_overlay = ColorRect.new()
	_preview_overlay.anchor_left = 0.0
	_preview_overlay.anchor_right = 1.0
	_preview_overlay.anchor_top = 0.0
	_preview_overlay.anchor_bottom = 1.0
	_preview_overlay.offset_top = 46.0
	_preview_overlay.color = Color(0.02, 0.04, 0.08, 0.94)
	_preview_overlay.visible = false
	_preview_overlay.z_index = 90
	add_child(_preview_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preview_overlay.add_child(center)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 20)
	center.add_child(vb)

	var tl := Label.new()
	tl.text = "确认升级这张牌？"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 26)
	tl.add_theme_color_override("font_color", Color("#fef3c7"))
	vb.add_child(tl)

	var compare_row := HBoxContainer.new()
	compare_row.alignment = BoxContainer.ALIGNMENT_CENTER
	compare_row.add_theme_constant_override("separation", 36)
	vb.add_child(compare_row)

	_preview_before_holder = Control.new()
	_preview_before_holder.custom_minimum_size = Vector2(214, 340)
	compare_row.add_child(_preview_before_holder)

	var arrow := Label.new()
	arrow.text = "→"
	arrow.add_theme_font_size_override("font_size", 46)
	arrow.add_theme_color_override("font_color", Color("#4ade80"))
	compare_row.add_child(arrow)

	_preview_after_holder = Control.new()
	_preview_after_holder.custom_minimum_size = Vector2(214, 340)
	compare_row.add_child(_preview_after_holder)

	# 严格还原《杀戮尖塔》左下角【取消】 + 右下角【确认】
	var cancel_btn := _make_btn("取消", Vector2(154, 50), Color("#7f1d1d"), Color("#fca5a5"))
	cancel_btn.anchor_left = 0.0
	cancel_btn.anchor_right = 0.0
	cancel_btn.anchor_top = 1.0
	cancel_btn.anchor_bottom = 1.0
	cancel_btn.offset_left = 26.0
	cancel_btn.offset_right = 180.0
	cancel_btn.offset_top = -76.0
	cancel_btn.offset_bottom = -26.0
	cancel_btn.add_theme_font_size_override("font_size", 18)
	cancel_btn.pressed.connect(func() -> void: _preview_overlay.visible = false)
	_preview_overlay.add_child(cancel_btn)

	var confirm_btn := _make_btn("确认", Vector2(180, 52), Color("#15803d"), Color("#86efac"))
	confirm_btn.anchor_left = 1.0
	confirm_btn.anchor_right = 1.0
	confirm_btn.anchor_top = 1.0
	confirm_btn.anchor_bottom = 1.0
	confirm_btn.offset_left = -208.0
	confirm_btn.offset_right = -28.0
	confirm_btn.offset_top = -78.0
	confirm_btn.offset_bottom = -26.0
	confirm_btn.add_theme_font_size_override("font_size", 19)
	confirm_btn.pressed.connect(_confirm_smith_upgrade)
	_preview_overlay.add_child(confirm_btn)


func _build_deck_overlay() -> void:
	_deck_overlay = ColorRect.new()
	_deck_overlay.anchor_left = 0.0
	_deck_overlay.anchor_right = 1.0
	_deck_overlay.anchor_top = 0.0
	_deck_overlay.anchor_bottom = 1.0
	_deck_overlay.offset_top = 46.0
	_deck_overlay.color = Color(0.03, 0.05, 0.09, 0.92)
	_deck_overlay.visible = false
	_deck_overlay.z_index = 140
	add_child(_deck_overlay)

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_right", 24)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 84)
	_deck_overlay.add_child(m)

	var scroll := TouchScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m.add_child(scroll)

	_deck_grid = GridContainer.new()
	_deck_grid.columns = 5
	_deck_grid.add_theme_constant_override("h_separation", 14)
	_deck_grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(_deck_grid)

	var close_btn := _make_btn("← 返回", Vector2(154, 48), Color("#7f1d1d"), Color("#fca5a5"))
	close_btn.anchor_left = 0.0
	close_btn.anchor_right = 0.0
	close_btn.anchor_top = 1.0
	close_btn.anchor_bottom = 1.0
	close_btn.offset_left = 26.0
	close_btn.offset_right = 180.0
	close_btn.offset_top = -74.0
	close_btn.offset_bottom = -26.0
	close_btn.add_theme_font_size_override("font_size", 18)
	close_btn.pressed.connect(func() -> void: _deck_overlay.visible = false)
	_deck_overlay.add_child(close_btn)


func _get_girya_strength_each() -> int:
	var total: int = 0
	for item in _owned_relics:
		if item is Dictionary and str((item as Dictionary).get("id", "")) == "girya":
			var ef: Variant = (item as Dictionary).get("effects", {})
			if ef is Dictionary:
				total += maxi(1, int((ef as Dictionary).get("rest_allow_strength", 1)))
	return total


func _get_passive_tent_strength_bonus() -> int:
	## 微型帐篷等非壶铃类「在休息处多重收益额外获得力量」宝物（不受壶铃 3 次封顶限制）
	var total: int = 0
	for item in _owned_relics:
		if not (item is Dictionary):
			continue
		var rid: String = str((item as Dictionary).get("id", ""))
		if rid == "girya":
			continue
		var ef: Variant = (item as Dictionary).get("effects", {})
		if ef is Dictionary:
			total += maxi(0, int((ef as Dictionary).get("rest_allow_strength", 0)))
	return total


func _refresh_ui() -> void:
	_hp_label.text = "生命 %d / %d" % [_hp, _max_hp]
	_gold_label.text = "金币 %d G" % _gold
	_deck_btn.text = "卡组 (%d)" % _deck_ids.size()

	var cur_perm_str: int = int(_run_bonuses.get("start_strength", 0)) + _pending_strength_gain
	if _strength_pill_box != null and _strength_label != null:
		_strength_pill_box.visible = (cur_perm_str > 0 or _get_girya_strength_each() > 0 or _get_passive_tent_strength_bonus() > 0)
		_strength_label.text = "永久力量 +%d" % cur_perm_str

	var has_sac_opt: bool = _has_cultist_sacrifice_option()
	var cur_perm_rit: int = int(_run_bonuses.get("start_ritual", 0)) + _pending_ritual_gain
	if _ritual_pill_box != null and _ritual_label != null:
		_ritual_pill_box.visible = (cur_perm_rit > 0 or has_sac_opt)
		_ritual_label.text = "开局仪式 +%d" % cur_perm_rit

	var tent_str: int = _get_passive_tent_strength_bonus()
	var heal_amt: int = RunMapService.calc_rest_heal_amount(_max_hp) + _extra_heal_bonus
	if tent_str > 0:
		_rest_sub_label.text = "回复 +%d 生命 · 额外 +%d 永久力量" % [heal_amt, tent_str]
	elif _extra_heal_bonus > 0:
		_rest_sub_label.text = "回复 30%% 最大生命 + 宝物加成 (+%d)" % heal_amt
	else:
		_rest_sub_label.text = "回复 30%% 最大生命 (+%d)" % heal_amt

	var upg_cnt: int = _get_upgradeable_indices().size()
	_smith_btn.disabled = (upg_cnt == 0)
	if upg_cnt == 0:
		_smith_sub_label.text = "暂无可升级的卡牌"
	elif tent_str > 0:
		_smith_sub_label.text = "升级 1 张牌 · 额外 +%d 永久力量" % tent_str
	else:
		_smith_sub_label.text = "升级牌组中的一张牌"

	# 选项 3：【举重】（持有壶铃/杠铃或微型帐篷时展现）
	var girya_str: int = _get_girya_strength_each()
	var has_lift_relic: bool = (girya_str > 0 or tent_str > 0)
	if _lift_col != null:
		_lift_col.visible = has_lift_relic
		if has_lift_relic:
			var used_lifts: int = clampi(int(_run_bonuses.get("_girya_lifts", 0)) + _pending_girya_lift_delta, 0, GIRYA_MAX_LIFTS)
			var girya_avail: bool = (girya_str > 0 and used_lifts < GIRYA_MAX_LIFTS)
			var lift_gain: int = (girya_str if girya_avail else 0) + tent_str
			_lift_btn.disabled = (lift_gain <= 0)
			if girya_str > 0:
				if girya_avail:
					_lift_sub_label.text = "永久获得 +%d 力量 (已举 %d/%d 次)" % [lift_gain, used_lifts, GIRYA_MAX_LIFTS]
				elif tent_str > 0:
					_lift_sub_label.text = "壶铃已满 (%d/%d) · 帐篷 +%d 力量" % [GIRYA_MAX_LIFTS, GIRYA_MAX_LIFTS, tent_str]
				else:
					_lift_sub_label.text = "举重次数已达上限 (%d/%d)" % [GIRYA_MAX_LIFTS, GIRYA_MAX_LIFTS]
			else:
				_lift_sub_label.text = "永久获得 +%d 力量" % lift_gain

	# 选项 4：【献祭】（邪教徒专属营火行动）
	if _sacrifice_col != null:
		_sacrifice_col.visible = has_sac_opt
		if has_sac_opt:
			var can_pay_hp: bool = (_max_hp >= SACRIFICE_MIN_MAX_HP + SACRIFICE_MAX_HP_COST)
			var can_trim_deck: bool = (_deck_ids.size() > SACRIFICE_MIN_DECK_SIZE)
			_sacrifice_btn.disabled = not (can_pay_hp and can_trim_deck)
			if not can_pay_hp:
				_sacrifice_sub_label.text = "生命上限不足（需至少 %d）" % (SACRIFICE_MIN_MAX_HP + SACRIFICE_MAX_HP_COST)
			elif not can_trim_deck:
				_sacrifice_sub_label.text = "牌组过精简（需多于 %d 张）" % SACRIFICE_MIN_DECK_SIZE
			else:
				_sacrifice_sub_label.text = "-%d 最大生命 · 删1牌 · 开局仪式+1 & 金羽+" % SACRIFICE_MAX_HP_COST

	# 根据可见选项数（2 / 3 / 4 个）自适应横排间距与按钮宽度，保证横屏完美居中不挤出边界
	var vis_opts: int = 2 + (1 if has_lift_relic else 0) + (1 if has_sac_opt else 0)
	if vis_opts >= 4:
		_choices_row.add_theme_constant_override("separation", 26)
	elif vis_opts == 3:
		_choices_row.add_theme_constant_override("separation", 46)
	else:
		_choices_row.add_theme_constant_override("separation", 72)
	var btn_min_w: float = 194.0 if vis_opts >= 4 else 210.0
	for b in [_rest_btn, _smith_btn, _lift_btn, _sacrifice_btn]:
		if b != null:
			b.custom_minimum_size.x = btn_min_w

	# 营火 AI 唯一推荐行动标识（严格只给 AI 会做的那 1 项挂红标，其余零标记！）
	var rest_rec: Dictionary = DeckDraftAdvisor.recommend_rest_action(_hp, _max_hp, _floor_num, _owned_relics, upg_cnt > 0)
	var rec_act: String = str(rest_rec.get("action", "smith"))
	if _rest_ai_badge != null:
		_rest_ai_badge.visible = (not _action_done and rec_act == "rest")
	if _smith_ai_badge != null:
		_smith_ai_badge.visible = (not _action_done and rec_act == "smith" and upg_cnt > 0)

	_prompt_label.visible = not _action_done
	_choices_row.visible = not _action_done
	_done_box.visible = _action_done
	_proceed_btn.visible = _action_done


func _get_upgradeable_indices() -> Array[int]:
	var out: Array[int] = []
	for i in range(_deck_ids.size()):
		var raw_id: String = _deck_ids[i]
		if raw_id.ends_with("+"):
			continue
		var def: CardDefinition = _card_db.get_card(raw_id)
		if def != null and def.has_upgrade():
			out.append(i)
	return out


func _open_rest_confirm() -> void:
	if _action_done:
		return
	var heal_amt: int = RunMapService.calc_rest_heal_amount(_max_hp) + _extra_heal_bonus
	var after_hp: int = mini(_max_hp, _hp + heal_amt)
	var tent_str: int = _get_passive_tent_strength_bonus()
	var str_tail: String = ("\n并因【微型帐篷】永久获得 +%d 力量！" % tent_str) if tent_str > 0 else ""
	_rest_confirm_detail.text = "回复 +%d 生命（%d → %d / %d）%s" % [after_hp - _hp, _hp, after_hp, _max_hp, str_tail]
	move_child(_rest_confirm_overlay, get_child_count() - 1)
	_rest_confirm_overlay.visible = true


func _do_rest_heal() -> void:
	if _action_done:
		return
	var heal_amt: int = RunMapService.calc_rest_heal_amount(_max_hp) + _extra_heal_bonus
	var before: int = _hp
	_hp = mini(_max_hp, _hp + heal_amt)
	var gained: int = _hp - before
	var tent_str: int = _get_passive_tent_strength_bonus()
	_pending_strength_gain = tent_str
	_pending_girya_lift_delta = 0
	_last_action_kind = "rest"
	_action_done = true
	var str_msg: String = ("，并额外获得 +%d 点永久力量！" % tent_str) if tent_str > 0 else ""
	_done_label.text = "在温暖的营火旁稍作休整，回复了 %d 点生命（当前 %d / %d）%s" % [gained, _hp, _max_hp, str_msg]
	_refresh_ui()


func _open_lift_confirm() -> void:
	if _action_done:
		return
	var girya_str: int = _get_girya_strength_each()
	var tent_str: int = _get_passive_tent_strength_bonus()
	var used_lifts: int = clampi(int(_run_bonuses.get("_girya_lifts", 0)), 0, GIRYA_MAX_LIFTS)
	var girya_avail: bool = (girya_str > 0 and used_lifts < GIRYA_MAX_LIFTS)
	var gain: int = (girya_str if girya_avail else 0) + tent_str
	if gain <= 0:
		return
	var cur_str: int = int(_run_bonuses.get("start_strength", 0))
	if girya_avail:
		_lift_confirm_detail.text = "永久获得 +%d 力量（开局力量 %d → %d，壶铃进度 %d/%d）" % [gain, cur_str, cur_str + gain, used_lifts + 1, GIRYA_MAX_LIFTS]
	else:
		_lift_confirm_detail.text = "永久获得 +%d 力量（开局力量 %d → %d）" % [gain, cur_str, cur_str + gain]
	move_child(_lift_confirm_overlay, get_child_count() - 1)
	_lift_confirm_overlay.visible = true


func _do_lift_strength() -> void:
	if _action_done:
		return
	var girya_str: int = _get_girya_strength_each()
	var tent_str: int = _get_passive_tent_strength_bonus()
	var used_lifts: int = clampi(int(_run_bonuses.get("_girya_lifts", 0)), 0, GIRYA_MAX_LIFTS)
	var girya_avail: bool = (girya_str > 0 and used_lifts < GIRYA_MAX_LIFTS)
	var gain: int = (girya_str if girya_avail else 0) + tent_str
	if gain <= 0:
		return
	SoundManager.sfx("relic_trigger", 1.02, -1.0)
	_pending_girya_lift_delta = 1 if girya_avail else 0
	_pending_strength_gain = gain
	_last_action_kind = "lift"
	_action_done = true
	var total_after: int = int(_run_bonuses.get("start_strength", 0)) + gain
	if girya_avail:
		_done_label.text = "在营火旁挥汗举重！永久获得 +%d 点力量（当前永久力量 +%d，已举 %d/%d 次）！" % [gain, total_after, used_lifts + 1, GIRYA_MAX_LIFTS]
	else:
		_done_label.text = "在营火旁完成力量特训！永久获得 +%d 点力量（当前永久力量 +%d）！" % [gain, total_after]
	_refresh_ui()


func _open_smith_overlay() -> void:
	if _action_done:
		return
	for c in _smith_grid.get_children():
		c.queue_free()
	var vp_w: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_smith_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.98, 1.32)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 16.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)
	var ai_upg_idx: int = DeckDraftAdvisor.choose_best_upgrade_by_sim(
		_deck_ids, _card_db, _enemy_db,
		{
			"difficulty_level": _difficulty_level,
			"max_hp": _max_hp,
			"owned_relics": _owned_relics,
			"run_bonuses": _run_bonuses,
			"act_boss_enemy_ids": _act_boss_enemy_ids
		}
	)
	for deck_idx in _get_upgradeable_indices():
		var cid: String = _deck_ids[deck_idx]
		var def: CardDefinition = _card_db.get_card(cid)
		if def == null:
			continue
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_smith_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 10.0)
		cv.setup_static(def, false)
		if deck_idx == ai_upg_idx:
			cv.set_ai_recommend_badge(DeckDraftAdvisor.TIER_STRONG, "反事实模拟最优升级")
		var cap_idx: int = deck_idx
		cv.card_clicked.connect(func(_v: CardView) -> void: _show_upgrade_preview(cap_idx))
		slot.add_child(cv)
	move_child(_smith_overlay, get_child_count() - 1)
	_smith_overlay.visible = true


func _make_rest_ai_pill(txt: String) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.anchor_left = 0.5
	pill.anchor_right = 0.5
	pill.anchor_top = 0.0
	pill.anchor_bottom = 0.0
	pill.offset_left = -48.0
	pill.offset_right = 48.0
	pill.offset_top = 8.0
	pill.offset_bottom = 32.0
	pill.visible = false
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#dc2626")
	st.border_color = Color("#fef08a")
	st.set_border_width_all(2)
	st.set_corner_radius_all(9)
	st.content_margin_left = 8
	st.content_margin_right = 8
	st.content_margin_top = 1
	st.content_margin_bottom = 1
	pill.add_theme_stylebox_override("panel", st)
	var lb := Label.new()
	lb.text = txt
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lb.add_theme_font_size_override("font_size", 12)
	lb.add_theme_color_override("font_color", Color("#ffffff"))
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(lb)
	return pill


func _show_upgrade_preview(deck_idx: int) -> void:
	if deck_idx < 0 or deck_idx >= _deck_ids.size():
		return
	var cid: String = _deck_ids[deck_idx]
	var def: CardDefinition = _card_db.get_card(cid)
	if def == null:
		return
	_selected_upgrade_deck_idx = deck_idx
	for c in _preview_before_holder.get_children():
		c.queue_free()
	for c in _preview_after_holder.get_children():
		c.queue_free()

	var cv_before := CardView.new()
	cv_before.setup_static(def, false)
	cv_before.scale = Vector2(1.12, 1.12)
	cv_before.position = Vector2(4, 4)
	_preview_before_holder.add_child(cv_before)

	var cv_after := CardView.new()
	cv_after.setup_static(def, true)
	cv_after.scale = Vector2(1.12, 1.12)
	cv_after.position = Vector2(4, 4)
	_preview_after_holder.add_child(cv_after)

	move_child(_preview_overlay, get_child_count() - 1)
	_preview_overlay.visible = true


func _confirm_smith_upgrade() -> void:
	if _selected_upgrade_deck_idx < 0 or _selected_upgrade_deck_idx >= _deck_ids.size():
		return
	var cid: String = _deck_ids[_selected_upgrade_deck_idx]
	var def: CardDefinition = _card_db.get_card(cid)
	if def == null:
		return
	_deck_ids[_selected_upgrade_deck_idx] = cid + "+"
	_preview_overlay.visible = false
	_smith_overlay.visible = false
	var tent_str: int = _get_passive_tent_strength_bonus()
	_pending_strength_gain = tent_str
	_pending_girya_lift_delta = 0
	_last_action_kind = "smith"
	_action_done = true
	var str_msg: String = ("，并因【微型帐篷】永久获得 +%d 力量！" % tent_str) if tent_str > 0 else "！"
	_done_label.text = "已将【%s】锻造升级为【%s+】%s" % [def.name, def.name, str_msg]
	_refresh_ui()


func _has_cultist_sacrifice_option() -> bool:
	if int(_run_bonuses.get("start_ritual", 0)) > 0 or _pending_ritual_gain > 0:
		return true
	if _card_db == null:
		return false
	for raw_id in _deck_ids:
		var is_upg: bool = raw_id.ends_with("+")
		var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if is_upg else raw_id
		var def: CardDefinition = _card_db.get_card(clean_id)
		if def == null:
			continue
		if def.card_pool == "cultist" or def.is_blood_stained(is_upg) or def.mechanic_tags.has("ritual"):
			return true
	return false


func _build_sacrifice_overlays() -> void:
	# 1. 献祭选牌全屏网格
	_sacrifice_overlay = ColorRect.new()
	_sacrifice_overlay.anchor_left = 0.0
	_sacrifice_overlay.anchor_right = 1.0
	_sacrifice_overlay.anchor_top = 0.0
	_sacrifice_overlay.anchor_bottom = 1.0
	_sacrifice_overlay.offset_top = 46.0
	_sacrifice_overlay.color = Color(0.05, 0.02, 0.08, 0.93)
	_sacrifice_overlay.visible = false
	_sacrifice_overlay.z_index = 42
	add_child(_sacrifice_overlay)

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_right", 24)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 84)
	_sacrifice_overlay.add_child(m)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	m.add_child(vb)

	var tl := Label.new()
	tl.text = "选择一张要献祭给血羽圣坛的卡牌（移除该牌 · 获赠《金羽+》 · 永久开局仪式 +1）"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 23)
	tl.add_theme_color_override("font_color", Color("#f5d0fe"))
	vb.add_child(tl)

	var scroll := TouchScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(scroll)

	_sacrifice_grid = GridContainer.new()
	_sacrifice_grid.columns = 5
	_sacrifice_grid.add_theme_constant_override("h_separation", 16)
	_sacrifice_grid.add_theme_constant_override("v_separation", 16)
	scroll.add_child(_sacrifice_grid)

	var cancel_grid_btn := _make_btn("取消", Vector2(154, 48), Color("#7f1d1d"), Color("#fca5a5"))
	cancel_grid_btn.anchor_left = 0.0
	cancel_grid_btn.anchor_right = 0.0
	cancel_grid_btn.anchor_top = 1.0
	cancel_grid_btn.anchor_bottom = 1.0
	cancel_grid_btn.offset_left = 26.0
	cancel_grid_btn.offset_right = 180.0
	cancel_grid_btn.offset_top = -74.0
	cancel_grid_btn.offset_bottom = -26.0
	cancel_grid_btn.add_theme_font_size_override("font_size", 18)
	cancel_grid_btn.pressed.connect(func() -> void: _sacrifice_overlay.visible = false)
	_sacrifice_overlay.add_child(cancel_grid_btn)

	# 2. 献祭对比二次确认屏（待献祭移除卡牌 → 获赠《金羽+》 + 永久仪式 +1）
	_sacrifice_preview_overlay = ColorRect.new()
	_sacrifice_preview_overlay.anchor_left = 0.0
	_sacrifice_preview_overlay.anchor_right = 1.0
	_sacrifice_preview_overlay.anchor_top = 0.0
	_sacrifice_preview_overlay.anchor_bottom = 1.0
	_sacrifice_preview_overlay.offset_top = 46.0
	_sacrifice_preview_overlay.color = Color(0.03, 0.01, 0.06, 0.95)
	_sacrifice_preview_overlay.visible = false
	_sacrifice_preview_overlay.z_index = 94
	add_child(_sacrifice_preview_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sacrifice_preview_overlay.add_child(center)

	var p_vb := VBoxContainer.new()
	p_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	p_vb.add_theme_constant_override("separation", 16)
	center.add_child(p_vb)

	var p_tl := Label.new()
	p_tl.text = "确认向血羽祭坛献祭这张牌？"
	p_tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_tl.add_theme_font_size_override("font_size", 26)
	p_tl.add_theme_color_override("font_color", Color("#f5d0fe"))
	p_vb.add_child(p_tl)

	_sacrifice_detail_label = Label.new()
	_sacrifice_detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sacrifice_detail_label.add_theme_font_size_override("font_size", 17)
	_sacrifice_detail_label.add_theme_color_override("font_color", Color("#fde047"))
	p_vb.add_child(_sacrifice_detail_label)

	var compare_row := HBoxContainer.new()
	compare_row.alignment = BoxContainer.ALIGNMENT_CENTER
	compare_row.add_theme_constant_override("separation", 36)
	p_vb.add_child(compare_row)

	_sacrifice_before_holder = Control.new()
	_sacrifice_before_holder.custom_minimum_size = Vector2(214, 340)
	compare_row.add_child(_sacrifice_before_holder)

	var arrow := Label.new()
	arrow.text = "献祭\n→"
	arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrow.add_theme_font_size_override("font_size", 28)
	arrow.add_theme_color_override("font_color", Color("#e879f9"))
	compare_row.add_child(arrow)

	_sacrifice_after_holder = Control.new()
	_sacrifice_after_holder.custom_minimum_size = Vector2(214, 340)
	compare_row.add_child(_sacrifice_after_holder)

	var cancel_prev_btn := _make_btn("取消", Vector2(154, 50), Color("#7f1d1d"), Color("#fca5a5"))
	cancel_prev_btn.anchor_left = 0.0
	cancel_prev_btn.anchor_right = 0.0
	cancel_prev_btn.anchor_top = 1.0
	cancel_prev_btn.anchor_bottom = 1.0
	cancel_prev_btn.offset_left = 26.0
	cancel_prev_btn.offset_right = 180.0
	cancel_prev_btn.offset_top = -76.0
	cancel_prev_btn.offset_bottom = -26.0
	cancel_prev_btn.add_theme_font_size_override("font_size", 18)
	cancel_prev_btn.pressed.connect(func() -> void: _sacrifice_preview_overlay.visible = false)
	_sacrifice_preview_overlay.add_child(cancel_prev_btn)

	var confirm_sac_btn := _make_btn("确认献祭", Vector2(188, 52), Color("#6b21a8"), Color("#f0abfc"))
	confirm_sac_btn.anchor_left = 1.0
	confirm_sac_btn.anchor_right = 1.0
	confirm_sac_btn.anchor_top = 1.0
	confirm_sac_btn.anchor_bottom = 1.0
	confirm_sac_btn.offset_left = -216.0
	confirm_sac_btn.offset_right = -28.0
	confirm_sac_btn.offset_top = -78.0
	confirm_sac_btn.offset_bottom = -26.0
	confirm_sac_btn.add_theme_font_size_override("font_size", 19)
	confirm_sac_btn.pressed.connect(_confirm_cultist_sacrifice)
	_sacrifice_preview_overlay.add_child(confirm_sac_btn)


func _open_sacrifice_overlay() -> void:
	if _action_done:
		return
	if _max_hp < SACRIFICE_MIN_MAX_HP + SACRIFICE_MAX_HP_COST or _deck_ids.size() <= SACRIFICE_MIN_DECK_SIZE:
		return
	for c in _sacrifice_grid.get_children():
		c.queue_free()
	var vp_w: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_sacrifice_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.98, 1.32)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 16.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)
	for deck_idx in range(_deck_ids.size()):
		var raw_id: String = _deck_ids[deck_idx]
		var is_upg: bool = raw_id.ends_with("+")
		var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if is_upg else raw_id
		var def: CardDefinition = _card_db.get_card(clean_id)
		if def == null:
			continue
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_sacrifice_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 10.0)
		cv.setup_static(def, is_upg)
		var cap_idx: int = deck_idx
		cv.card_clicked.connect(func(_v: CardView) -> void: _show_sacrifice_preview(cap_idx))
		slot.add_child(cv)
	move_child(_sacrifice_overlay, get_child_count() - 1)
	_sacrifice_overlay.visible = true


func _show_sacrifice_preview(deck_idx: int) -> void:
	if deck_idx < 0 or deck_idx >= _deck_ids.size():
		return
	var raw_id: String = _deck_ids[deck_idx]
	var is_upg: bool = raw_id.ends_with("+")
	var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if is_upg else raw_id
	var def: CardDefinition = _card_db.get_card(clean_id)
	if def == null:
		return
	_selected_sacrifice_deck_idx = deck_idx
	for c in _sacrifice_before_holder.get_children():
		c.queue_free()
	for c in _sacrifice_after_holder.get_children():
		c.queue_free()

	var cv_victim := CardView.new()
	cv_victim.setup_static(def, is_upg)
	cv_victim.scale = Vector2(1.10, 1.10)
	cv_victim.position = Vector2(4, 4)
	_sacrifice_before_holder.add_child(cv_victim)

	var feather_def: CardDefinition = _card_db.get_card("feather_gold")
	if feather_def != null:
		var cv_gift := CardView.new()
		cv_gift.setup_static(feather_def, true)
		cv_gift.scale = Vector2(1.10, 1.10)
		cv_gift.position = Vector2(4, 4)
		_sacrifice_after_holder.add_child(cv_gift)

	var after_max: int = maxi(SACRIFICE_MIN_MAX_HP, _max_hp - SACRIFICE_MAX_HP_COST)
	var cur_rit: int = int(_run_bonuses.get("start_ritual", 0))
	_sacrifice_detail_label.text = "代价：最大生命 %d → %d（-%d）并移除【%s%s】\n恩赐：永久获得整局每战开局仪式 +1（%d → %d），并将 1 张《金羽+》加入牌组！" % [
		_max_hp, after_max, _max_hp - after_max, def.name, ("+" if is_upg else ""), cur_rit, cur_rit + 1
	]
	move_child(_sacrifice_preview_overlay, get_child_count() - 1)
	_sacrifice_preview_overlay.visible = true


func _confirm_cultist_sacrifice() -> void:
	if _selected_sacrifice_deck_idx < 0 or _selected_sacrifice_deck_idx >= _deck_ids.size():
		return
	var raw_id: String = _deck_ids[_selected_sacrifice_deck_idx]
	var is_upg: bool = raw_id.ends_with("+")
	var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if is_upg else raw_id
	var def: CardDefinition = _card_db.get_card(clean_id)
	var victim_name: String = (def.name + ("+" if is_upg else "")) if def != null else raw_id

	_deck_ids.remove_at(_selected_sacrifice_deck_idx)
	if _card_db != null and _card_db.get_card("feather_gold") != null:
		_deck_ids.append("feather_gold+")

	var prev_max: int = _max_hp
	_max_hp = maxi(SACRIFICE_MIN_MAX_HP, _max_hp - SACRIFICE_MAX_HP_COST)
	_hp = clampi(_hp, 1, _max_hp)
	_pending_max_hp_delta = _max_hp - prev_max
	_pending_ritual_gain = 1
	var tent_str: int = _get_passive_tent_strength_bonus()
	_pending_strength_gain = tent_str
	_pending_girya_lift_delta = 0
	_last_action_kind = "sacrifice"
	_action_done = true
	_sacrifice_preview_overlay.visible = false
	_sacrifice_overlay.visible = false
	SoundManager.sfx("relic_trigger", 0.94, -0.5)
	var total_rit: int = int(_run_bonuses.get("start_ritual", 0)) + _pending_ritual_gain
	_done_label.text = "向血羽祭坛献祭了【%s】！最大生命 -%d，获赠《金羽+》，永久开局仪式 +%d！" % [
		victim_name, prev_max - _max_hp, total_rit
	]
	_refresh_ui()


func _open_deck_modal() -> void:
	for c in _deck_grid.get_children():
		c.queue_free()
	var vp_w: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_deck_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.98, 1.32)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 16.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)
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
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 10.0)
		cv.setup_static(def, is_upg)
		slot.add_child(cv)
	move_child(_deck_overlay, get_child_count() - 1)
	_deck_overlay.visible = true


func _on_fullscreen_pressed() -> void:
	FullscreenHelper.toggle_fullscreen()
	_refresh_fullscreen_btn_text()


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = "退出全屏" if FullscreenHelper.is_fullscreen() else "全屏"
	FullscreenHelper.sync_web_button_hotspot("rest", _fullscreen_btn, should_enable_fullscreen_hotspot())


func _make_pill(txt: String, bg_c: Color, rim_c: Color, txt_c: Color, parent: Control) -> Label:
	var box := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = bg_c
	st.border_color = rim_c
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 3
	st.content_margin_bottom = 3
	box.add_theme_stylebox_override("panel", st)
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", txt_c)
	box.add_child(lbl)
	parent.add_child(box)
	return lbl


func _make_btn(txt: String, min_sz: Vector2, bg_c: Color, rim_c: Color) -> Button:
	var btn := Button.new()
	btn.text = txt
	btn.custom_minimum_size = min_sz
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	var st := StyleBoxFlat.new()
	st.bg_color = bg_c
	st.border_color = rim_c
	st.set_border_width_all(2)
	st.set_corner_radius_all(9)
	var st_h := st.duplicate() as StyleBoxFlat
	st_h.bg_color = bg_c.lightened(0.14)
	btn.add_theme_stylebox_override("normal", st)
	btn.add_theme_stylebox_override("hover", st_h)
	btn.add_theme_stylebox_override("pressed", st)
	return btn


class _RestIconCanvas extends Control:
	var _kind: String = "rest"

	func _init(p_kind: String) -> void:
		_kind = p_kind
		custom_minimum_size = Vector2(96, 86)
		size = Vector2(96, 86)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.5 + 4.0)
		if _kind == "rest":
			draw_line(c + Vector2(-28, 22), c + Vector2(28, 12), Color("#78350f"), 7.0, false)
			draw_line(c + Vector2(-28, 12), c + Vector2(28, 22), Color("#92400e"), 7.0, false)
			var outer := PackedVector2Array([
				c + Vector2(0, -34), c + Vector2(20, -4), c + Vector2(16, 14),
				c + Vector2(0, 18), c + Vector2(-16, 14), c + Vector2(-20, -4)
			])
			draw_colored_polygon(outer, Color("#f97316"))
			var inner := PackedVector2Array([
				c + Vector2(0, -18), c + Vector2(10, 2), c + Vector2(0, 14), c + Vector2(-10, 2)
			])
			draw_colored_polygon(inner, Color("#fef08a"))
		elif _kind == "lift":
			# 壶铃 / 杠铃矢量图标（WebGL2 兼容：严禁开启 antialiased）
			draw_arc(c + Vector2(0, -16), 15.0, PI * 0.95, TAU + 0.05, 16, Color("#cbd5e1"), 6.5, false)
			draw_circle(c + Vector2(0, 6), 21.0, Color("#dc2626"))
			draw_circle(c + Vector2(-5, 1), 13.0, Color("#ef4444"))
			draw_rect(Rect2(c + Vector2(-15, 22), Vector2(30, 6)), Color("#991b1b"), true)
			# 两侧杠铃配重片与力量金星光泽
			draw_rect(Rect2(c + Vector2(-34, -2), Vector2(7, 18)), Color("#94a3b8"), true)
			draw_rect(Rect2(c + Vector2(27, -2), Vector2(7, 18)), Color("#94a3b8"), true)
			draw_line(c + Vector2(-27, 7), c + Vector2(-20, 7), Color("#e2e8f0"), 4.0, false)
			draw_line(c + Vector2(20, 7), c + Vector2(27, 7), Color("#e2e8f0"), 4.0, false)
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(0, -3), c + Vector2(6, 5), c + Vector2(2.5, 5),
				c + Vector2(2.5, 14), c + Vector2(-2.5, 14), c + Vector2(-2.5, 5), c + Vector2(-6, 5)
			]), Color("#fef08a"))
		elif _kind == "sacrifice":
			# 邪教徒血羽圣杯祭坛矢量图标（WebGL2 兼容：严禁开启 antialiased）
			# 1. 底部紫晶祭坛底座
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-20, 24), c + Vector2(20, 24),
				c + Vector2(13, 15), c + Vector2(-13, 15)
			]), Color("#6b21a8"))
			draw_rect(Rect2(c + Vector2(-4, 4), Vector2(8, 12)), Color("#9333ea"), true)
			# 2. 黄金血纹圣杯碗身
			var chalice := PackedVector2Array([
				c + Vector2(-22, -10), c + Vector2(22, -10),
				c + Vector2(15, 4), c + Vector2(-15, 4)
			])
			draw_colored_polygon(chalice, Color("#c026d3"))
			var ch_rim := PackedVector2Array(chalice)
			ch_rim.append(chalice[0])
			draw_polyline(ch_rim, Color("#fde047"), 2.2, false)
			# 3. 圣杯上方悬浮的猩红献祭血滴与两侧金羽
			var drop_c := c + Vector2(0, -24)
			draw_circle(drop_c + Vector2(0, 4), 8.5, Color("#dc2626"))
			draw_colored_polygon(PackedVector2Array([
				drop_c + Vector2(0, -11), drop_c + Vector2(8.0, 2), drop_c + Vector2(-8.0, 2)
			]), Color("#ef4444"))
			draw_circle(drop_c + Vector2(-2.5, 2.5), 2.6, Color("#fecaca"))
			# 左右两侧上扬金羽翼尖
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-14, -10), c + Vector2(-30, -26), c + Vector2(-22, -8)
			]), Color("#fbbf24"))
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(14, -10), c + Vector2(30, -26), c + Vector2(22, -8)
			]), Color("#fbbf24"))
		else:
			# 铁砧与锻锤矢量图标
			var anvil := PackedVector2Array([
				c + Vector2(-30, 0), c + Vector2(26, 0), c + Vector2(34, -8),
				c + Vector2(18, 12), c + Vector2(24, 24), c + Vector2(-24, 24), c + Vector2(-18, 10)
			])
			draw_colored_polygon(anvil, Color("#94a3b8"))
			draw_line(c + Vector2(-14, -26), c + Vector2(16, -4), Color("#d97706"), 6.0, false)
			draw_rect(Rect2(c + Vector2(-26, -34), Vector2(20, 12)), Color("#cbd5e1"), true)
			draw_circle(c + Vector2(8, -18), 4.0, Color("#fde047"))
			draw_circle(c + Vector2(22, -22), 3.0, Color("#fb923c"))
