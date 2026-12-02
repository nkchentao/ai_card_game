class_name CombatView
extends Control

## Phase 1 单关战斗表现层（纯被动订阅 CombatController 事件，零规则计算，移动端友好点选出牌）。
signal return_to_draft_requested()
signal retry_battle_requested()

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _controller: CombatController = null

var _selected_card_uid: int = -1
var _log_lines: Array[String] = []

# 顶部与战场节点
var _turn_label: Label = null
var _hero_name_label: Label = null
var _hero_hp_bar: ProgressBar = null
var _hero_hp_label: Label = null
var _hero_status_label: Label = null
var _hero_portrait_frame: PanelContainer = null

var _enemy_name_label: Label = null
var _enemy_intent_label: Label = null
var _enemy_hp_bar: ProgressBar = null
var _enemy_hp_label: Label = null
var _enemy_status_label: Label = null
var _enemy_portrait_frame: PanelContainer = null

var _combat_log_label: Label = null
var _energy_label: Label = null
var _draw_pile_btn: Button = null
var _discard_pile_btn: Button = null
var _exhaust_pile_btn: Button = null
var _play_selected_btn: Button = null
var _end_turn_btn: Button = null
var _hand_hbox: HBoxContainer = null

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
	_selected_card_uid = -1
	_log_lines.clear()
	_choice_overlay.visible = false
	_pile_overlay.visible = false
	_result_overlay.visible = false
	_controller.start_combat(deck_ids, enemy_ids, seed_value, hero_title)
	_refresh_all()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 战斗大厅背景
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg_spire_arena.jpg"):
		bg.texture = load("res://assets/art/bg_spire_arena.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.05, 0.08, 0.56)
	add_child(shade)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	margin.add_child(root_vbox)

	# === 顶部信息栏 ===
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	root_vbox.add_child(top_bar)

	_turn_label = Label.new()
	_turn_label.text = "第 1 回合"
	_turn_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_turn_label.add_theme_font_size_override("font_size", 18)
	_turn_label.add_theme_color_override("font_color", Color("#fde68a"))
	top_bar.add_child(_turn_label)

	var back_btn := Button.new()
	back_btn.text = "返回选牌"
	back_btn.custom_minimum_size = Vector2(108, 34)
	back_btn.pressed.connect(func() -> void: return_to_draft_requested.emit())
	top_bar.add_child(back_btn)

	# === 中间战场对峙区 ===
	var arena_hbox := HBoxContainer.new()
	arena_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena_hbox.add_theme_constant_override("separation", 16)
	root_vbox.add_child(arena_hbox)

	# 左侧英雄面板
	var hero_col := VBoxContainer.new()
	hero_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_col.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_col.add_theme_constant_override("separation", 8)
	arena_hbox.add_child(hero_col)

	_hero_name_label = Label.new()
	_hero_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_name_label.add_theme_font_size_override("font_size", 18)
	_hero_name_label.add_theme_color_override("font_color", Color("#f8fafc"))
	hero_col.add_child(_hero_name_label)

	var hero_center := CenterContainer.new()
	hero_col.add_child(hero_center)

	_hero_portrait_frame = _make_portrait_frame("res://assets/art/hero_wanderer.jpg", Color("#d97706"))
	hero_center.add_child(_hero_portrait_frame)

	_hero_hp_bar = _make_hp_bar(Color("#16a34a"))
	hero_col.add_child(_hero_hp_bar)

	_hero_hp_label = Label.new()
	_hero_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_hp_label.add_theme_font_size_override("font_size", 15)
	hero_col.add_child(_hero_hp_label)

	_hero_status_label = Label.new()
	_hero_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hero_status_label.add_theme_font_size_override("font_size", 13)
	_hero_status_label.add_theme_color_override("font_color", Color("#93c5fd"))
	hero_col.add_child(_hero_status_label)

	# 中间战斗播报与快捷打出区
	var mid_col := VBoxContainer.new()
	mid_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_col.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_col.add_theme_constant_override("separation", 10)
	arena_hbox.add_child(mid_col)

	var log_panel := _make_panel(Color(0.07, 0.09, 0.13, 0.84), Color("#334155"))
	log_panel.custom_minimum_size = Vector2(280, 140)
	mid_col.add_child(log_panel)

	_combat_log_label = Label.new()
	_combat_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_combat_log_label.add_theme_font_size_override("font_size", 13)
	_combat_log_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	log_panel.add_child(_combat_log_label)

	_play_selected_btn = Button.new()
	_play_selected_btn.text = "点击下方手牌查看 / 再次点击打出"
	_play_selected_btn.custom_minimum_size = Vector2(260, 44)
	_play_selected_btn.disabled = true
	var play_style := StyleBoxFlat.new()
	play_style.bg_color = Color("#b45309")
	play_style.set_corner_radius_all(8)
	_play_selected_btn.add_theme_stylebox_override("normal", play_style)
	_play_selected_btn.pressed.connect(_on_play_selected_pressed)
	mid_col.add_child(_play_selected_btn)

	# 右侧怪物面板
	var enemy_col := VBoxContainer.new()
	enemy_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_col.alignment = BoxContainer.ALIGNMENT_CENTER
	enemy_col.add_theme_constant_override("separation", 8)
	arena_hbox.add_child(enemy_col)

	var intent_panel := _make_panel(Color(0.28, 0.09, 0.11, 0.92), Color("#ef4444"))
	enemy_col.add_child(intent_panel)

	_enemy_intent_label = Label.new()
	_enemy_intent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_intent_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_enemy_intent_label.add_theme_font_size_override("font_size", 14)
	_enemy_intent_label.add_theme_color_override("font_color", Color("#fecaca"))
	intent_panel.add_child(_enemy_intent_label)

	_enemy_name_label = Label.new()
	_enemy_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_name_label.add_theme_font_size_override("font_size", 18)
	_enemy_name_label.add_theme_color_override("font_color", Color("#fca5a5"))
	enemy_col.add_child(_enemy_name_label)

	var enemy_center := CenterContainer.new()
	enemy_col.add_child(enemy_center)

	_enemy_portrait_frame = _make_portrait_frame("res://assets/art/enemy_maw_guardian.jpg", Color("#dc2626"))
	enemy_center.add_child(_enemy_portrait_frame)

	_enemy_hp_bar = _make_hp_bar(Color("#dc2626"))
	enemy_col.add_child(_enemy_hp_bar)

	_enemy_hp_label = Label.new()
	_enemy_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_hp_label.add_theme_font_size_override("font_size", 15)
	enemy_col.add_child(_enemy_hp_label)

	_enemy_status_label = Label.new()
	_enemy_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_enemy_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_enemy_status_label.add_theme_font_size_override("font_size", 13)
	_enemy_status_label.add_theme_color_override("font_color", Color("#fdba74"))
	enemy_col.add_child(_enemy_status_label)

	# === 底部手牌与能量操作区 ===
	var bottom_panel := _make_panel(Color(0.07, 0.08, 0.12, 0.90), Color("#334155"))
	bottom_panel.custom_minimum_size = Vector2(0, 246)
	root_vbox.add_child(bottom_panel)

	var bottom_hbox := HBoxContainer.new()
	bottom_hbox.add_theme_constant_override("separation", 12)
	bottom_panel.add_child(bottom_hbox)

	# 左：能量球 + 抽牌堆
	var left_ctrl := VBoxContainer.new()
	left_ctrl.custom_minimum_size = Vector2(116, 0)
	left_ctrl.alignment = BoxContainer.ALIGNMENT_CENTER
	left_ctrl.add_theme_constant_override("separation", 12)
	bottom_hbox.add_child(left_ctrl)

	var energy_panel := _make_panel(Color("#b45309"), Color("#fde047"))
	energy_panel.custom_minimum_size = Vector2(96, 86)
	left_ctrl.add_child(energy_panel)

	_energy_label = Label.new()
	_energy_label.text = "能量\n3 / 3"
	_energy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_energy_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_energy_label.add_theme_font_size_override("font_size", 19)
	_energy_label.add_theme_color_override("font_color", Color("#fffbeb"))
	energy_panel.add_child(_energy_label)

	_draw_pile_btn = Button.new()
	_draw_pile_btn.text = "抽牌堆 (0)"
	_draw_pile_btn.custom_minimum_size = Vector2(108, 42)
	_draw_pile_btn.pressed.connect(func() -> void: _show_pile_modal("抽牌堆", _controller.state.draw_pile))
	left_ctrl.add_child(_draw_pile_btn)

	# 中：手牌横向滚动区
	var hand_scroll := ScrollContainer.new()
	hand_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	bottom_hbox.add_child(hand_scroll)

	_hand_hbox = HBoxContainer.new()
	_hand_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hand_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hand_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_hand_hbox.add_theme_constant_override("separation", 10)
	hand_scroll.add_child(_hand_hbox)

	# 右：结束回合 + 弃牌/消耗堆
	var right_ctrl := VBoxContainer.new()
	right_ctrl.custom_minimum_size = Vector2(124, 0)
	right_ctrl.alignment = BoxContainer.ALIGNMENT_CENTER
	right_ctrl.add_theme_constant_override("separation", 10)
	bottom_hbox.add_child(right_ctrl)

	_end_turn_btn = Button.new()
	_end_turn_btn.text = "结束回合"
	_end_turn_btn.custom_minimum_size = Vector2(118, 62)
	_end_turn_btn.add_theme_font_size_override("font_size", 17)
	var end_style := StyleBoxFlat.new()
	end_style.bg_color = Color("#1d4ed8")
	end_style.set_corner_radius_all(8)
	_end_turn_btn.add_theme_stylebox_override("normal", end_style)
	_end_turn_btn.pressed.connect(_on_end_turn_pressed)
	right_ctrl.add_child(_end_turn_btn)

	_discard_pile_btn = Button.new()
	_discard_pile_btn.text = "弃牌堆 (0)"
	_discard_pile_btn.custom_minimum_size = Vector2(118, 38)
	_discard_pile_btn.pressed.connect(func() -> void: _show_pile_modal("弃牌堆", _controller.state.discard_pile))
	right_ctrl.add_child(_discard_pile_btn)

	_exhaust_pile_btn = Button.new()
	_exhaust_pile_btn.text = "消耗堆 (0)"
	_exhaust_pile_btn.custom_minimum_size = Vector2(118, 38)
	_exhaust_pile_btn.pressed.connect(func() -> void: _show_pile_modal("消耗堆", _controller.state.exhaust_pile))
	right_ctrl.add_child(_exhaust_pile_btn)

	_build_overlays()


func _build_overlays() -> void:
	# 1. 燃烧契约：选择手牌消耗弹窗
	_choice_overlay = ColorRect.new()
	_choice_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_choice_overlay.color = Color(0.0, 0.0, 0.0, 0.78)
	_choice_overlay.visible = false
	add_child(_choice_overlay)

	var choice_center := CenterContainer.new()
	choice_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_choice_overlay.add_child(choice_center)

	var choice_panel := _make_panel(Color("#151926"), Color("#fb7185"))
	choice_panel.custom_minimum_size = Vector2(860, 320)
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

	# 2. 牌堆查看弹窗
	_pile_overlay = ColorRect.new()
	_pile_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pile_overlay.color = Color(0.0, 0.0, 0.0, 0.72)
	_pile_overlay.visible = false
	add_child(_pile_overlay)

	var pile_center := CenterContainer.new()
	pile_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pile_overlay.add_child(pile_center)

	var pile_panel := _make_panel(Color("#151926"), Color("#64748b"))
	pile_panel.custom_minimum_size = Vector2(560, 380)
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
	close_pile_btn.custom_minimum_size = Vector2(0, 40)
	close_pile_btn.pressed.connect(func() -> void: _pile_overlay.visible = false)
	pile_vbox.add_child(close_pile_btn)

	# 3. 战斗胜负结算弹窗
	_result_overlay = ColorRect.new()
	_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.color = Color(0.0, 0.0, 0.0, 0.80)
	_result_overlay.visible = false
	add_child(_result_overlay)

	var res_center := CenterContainer.new()
	res_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.add_child(res_center)

	var res_panel := _make_panel(Color("#151926"), Color("#f59e0b"))
	res_panel.custom_minimum_size = Vector2(460, 260)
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


func _on_combat_events(events: Array) -> void:
	for ev in events:
		if not (ev is Dictionary):
			continue
		var etype: String = str(ev.get("type", ""))
		match etype:
			"turn_started":
				_push_log("--- 第 %d 回合开始 ---" % int(ev.get("turn", 1)))
			"card_played":
				_push_log("打出【%s】（消耗 %d 费）" % [str(ev.get("card_name", "")), int(ev.get("cost", 0))])
			"damage_dealt":
				var target_id: String = str(ev.get("target_id", ""))
				var raw_amt: int = int(ev.get("raw_amount", 0))
				var blocked: int = int(ev.get("blocked", 0))
				var hp_dmg: int = int(ev.get("hp_damage", 0))
				if target_id == "player":
					_push_log("你受到 %d 伤害（格挡 %d，扣血 %d）" % [raw_amt, blocked, hp_dmg])
					_flash_unit(_hero_portrait_frame, Color(1.0, 0.35, 0.35, 1.0))
				else:
					_push_log("对铁颚守卫造成 %d 伤害（格挡 %d，扣血 %d）" % [raw_amt, blocked, hp_dmg])
					_flash_unit(_enemy_portrait_frame, Color(1.0, 0.55, 0.35, 1.0))
			"hp_lost":
				_push_log("自残失去 %d 点生命（无视护甲）" % int(ev.get("amount", 0)))
				_flash_unit(_hero_portrait_frame, Color(0.95, 0.20, 0.45, 1.0))
			"block_gained":
				var uid: String = str(ev.get("unit_id", ""))
				if uid == "player":
					_push_log("获得 %d 点护甲" % int(ev.get("amount", 0)))
				else:
					_push_log("敌人获得 %d 点护甲" % int(ev.get("amount", 0)))
			"status_changed":
				var sid: String = str(ev.get("status", ""))
				var delta: int = int(ev.get("delta", 0))
				var val: int = int(ev.get("value", 0))
				var trig: String = str(ev.get("trigger", ""))
				var unit_label: String = "你" if str(ev.get("unit_id", "")) == "player" else "敌人"
				if trig == "rupture":
					_push_log("【撕裂】触发！%s获得 +%d 力量（当前 %d）" % [unit_label, delta, val])
				elif delta > 0:
					_push_log("%s获得 %s +%d（当前 %d）" % [unit_label, _status_cn(sid), delta, val])
			"card_exhausted":
				_push_log("【%s】已被消耗" % str(ev.get("card_name", "")))
			"power_activated":
				_push_log("能力【%s】已持续生效！" % str(ev.get("card_name", "")))
			"enemy_action_started":
				_push_log("敌人施展【%s】！" % str(ev.get("move_name", "")))
			"combat_ended":
				var res: String = str(ev.get("result", ""))
				_push_log("战斗胜利！" if res == "victory" else "战斗失败...")


func _refresh_all() -> void:
	var st: CombatState = _controller.state
	var hero: UnitState = st.player
	var enemy: UnitState = st.get_primary_enemy()

	_turn_label.text = "第 %d 回合  |  第 1 关：尖塔底层" % st.turn_number

	# 刷新英雄
	_hero_name_label.text = hero.name
	_hero_hp_bar.max_value = hero.max_hp
	_hero_hp_bar.value = hero.hp
	var hero_blk_txt: String = "  |  护甲: %d" % hero.block if hero.block > 0 else ""
	_hero_hp_label.text = "HP: %d / %d%s" % [hero.hp, hero.max_hp, hero_blk_txt]
	_hero_status_label.text = _format_statuses(hero)

	# 刷新敌人
	if enemy != null:
		_enemy_name_label.text = enemy.name
		_enemy_intent_label.text = "下回合意图：" + DamageCalculator.format_enemy_intent(enemy, hero)
		_enemy_hp_bar.max_value = enemy.max_hp
		_enemy_hp_bar.value = enemy.hp
		var enemy_blk_txt: String = "  |  护甲: %d" % enemy.block if enemy.block > 0 else ""
		_enemy_hp_label.text = "HP: %d / %d%s" % [enemy.hp, enemy.max_hp, enemy_blk_txt]
		_enemy_status_label.text = _format_statuses(enemy)

	# 刷新能量与牌堆
	_energy_label.text = "能量\n%d / %d" % [st.energy, st.max_energy]
	_draw_pile_btn.text = "抽牌堆 (%d)" % st.draw_pile.size()
	_discard_pile_btn.text = "弃牌堆 (%d)" % st.discard_pile.size()
	_exhaust_pile_btn.text = "消耗堆 (%d)" % st.exhaust_pile.size()
	_end_turn_btn.disabled = (st.phase != CombatState.Phase.PLAYER_TURN)

	# 刷新战斗日志（显示最近 6 条）
	_combat_log_label.text = "\n".join(_log_lines)

	# 刷新手牌
	_refresh_hand()

	# 处理挂起选牌（燃烧契约）
	if st.phase == CombatState.Phase.PENDING_HAND_CHOICE:
		_show_hand_choice_modal()
	else:
		_choice_overlay.visible = false

	# 处理胜负结算
	if st.is_combat_over():
		_show_result_modal()
	else:
		_result_overlay.visible = false


func _refresh_hand() -> void:
	for child in _hand_hbox.get_children():
		child.queue_free()

	var st: CombatState = _controller.state
	# 若之前选中的卡不在手牌中了，清除选中
	if st.find_hand_card(_selected_card_uid) == null:
		_selected_card_uid = -1

	for card_inst in st.hand:
		var cv := CardView.new()
		cv.custom_minimum_size = Vector2(154, 214)
		var desc: String = _controller.preview_card_description(card_inst, 0)
		cv.setup(card_inst.definition, _card_db, desc, card_inst.uid, card_inst.get_effective_cost())

		var playable: bool = _controller.can_play_card(card_inst.uid)
		var selected: bool = (card_inst.uid == _selected_card_uid)
		var hint: String = ""
		if selected:
			hint = "再次点击打出" if playable else "能量不足"
		cv.set_card_state(selected, playable, hint)
		cv.card_clicked.connect(_on_hand_card_clicked)
		_hand_hbox.add_child(cv)

	var sel_card: CardInstance = st.find_hand_card(_selected_card_uid)
	if sel_card != null and _controller.can_play_card(sel_card.uid):
		_play_selected_btn.disabled = false
		_play_selected_btn.text = "确认打出：【%s】（%d 费）" % [sel_card.definition.name, sel_card.get_effective_cost()]
	elif sel_card != null:
		_play_selected_btn.disabled = true
		_play_selected_btn.text = "【%s】当前能量不足" % sel_card.definition.name
	else:
		_play_selected_btn.disabled = true
		_play_selected_btn.text = "点击下方手牌查看 / 再次点击打出"


func _on_hand_card_clicked(card_view: CardView) -> void:
	if _controller.state.phase != CombatState.Phase.PLAYER_TURN:
		return
	var uid: int = card_view.card_uid
	if _selected_card_uid == uid and _controller.can_play_card(uid):
		_selected_card_uid = -1
		_controller.play_card(uid, 0)
		_refresh_all()
	else:
		_selected_card_uid = uid
		_refresh_hand()


func _on_play_selected_pressed() -> void:
	if _selected_card_uid != -1 and _controller.can_play_card(_selected_card_uid):
		var uid: int = _selected_card_uid
		_selected_card_uid = -1
		_controller.play_card(uid, 0)
		_refresh_all()


func _on_end_turn_pressed() -> void:
	_selected_card_uid = -1
	_controller.end_player_turn()
	_refresh_all()


func _show_hand_choice_modal() -> void:
	_choice_overlay.visible = true
	_choice_prompt_label.text = str(_controller.state.pending_hand_choice.get("prompt", "请选择 1 张手牌消耗"))
	for child in _choice_cards_box.get_children():
		child.queue_free()

	for card_inst in _controller.state.hand:
		var cv := CardView.new()
		cv.custom_minimum_size = Vector2(154, 214)
		var desc: String = _controller.preview_card_description(card_inst, 0)
		cv.setup(card_inst.definition, _card_db, desc, card_inst.uid, card_inst.get_effective_cost())
		cv.set_card_state(false, true, "点击消耗此牌")
		cv.card_clicked.connect(func(clicked: CardView) -> void:
			_controller.submit_hand_selection(clicked.card_uid)
			_refresh_all()
		)
		_choice_cards_box.add_child(cv)


func _show_pile_modal(title: String, pile: Array[CardInstance]) -> void:
	_pile_overlay.visible = true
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
	if frame == null or not is_inside_tree():
		return
	frame.modulate = tint
	var tween: Tween = create_tween()
	tween.tween_property(frame, "modulate", Color.WHITE, 0.24)


func _push_log(msg: String) -> void:
	_log_lines.append(msg)
	while _log_lines.size() > 6:
		_log_lines.pop_front()


func _format_statuses(unit: UnitState) -> String:
	var parts: Array[String] = []
	for sid in unit.statuses.keys():
		parts.append("[%s %d]" % [_status_cn(str(sid)), int(unit.statuses[sid])])
	if parts.is_empty():
		return "状态：无"
	return "状态：" + "  ".join(parts)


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
	frame.custom_minimum_size = Vector2(186, 186)
	var tex_rect := TextureRect.new()
	tex_rect.custom_minimum_size = Vector2(166, 166)
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists(tex_path):
		tex_rect.texture = load(tex_path)
	frame.add_child(tex_rect)
	return frame


func _make_hp_bar(fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(220, 20)
	bar.show_percentage = false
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
