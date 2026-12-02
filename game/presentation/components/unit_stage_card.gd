class_name UnitStageCard
extends VBoxContainer

## 战场单位完整舞台组件（英雄与怪物共用）：
## 地面投影 + 待机呼吸 + 攻击前冲 + 受击后仰震动闪白 + 双层缓冲血条 + 嵌入蓝盾护甲徽章 + 下方矢量状态小图标栏 + 怪物头顶意图徽章。
signal unit_clicked()
signal status_tapped(title: String, detail: String)

var is_player_unit: bool = false

var _intent_badge: IntentBadge = null
var _reticle_hint_label: Label = null
var _reticle_panel: PanelContainer = null
var _reticle_style: StyleBoxFlat = null
var _stage_box: Control = null
var _visual_pivot: Control = null
var _portrait_frame: PanelContainer = null
var _portrait_tex: TextureRect = null
var _name_label: Label = null

# 双层缓冲血条与嵌入蓝盾护甲徽章
var _hp_bar_frame: PanelContainer = null
var _hp_bar_frame_style: StyleBoxFlat = null
var _trail_hp_bar: ProgressBar = null
var _main_hp_bar: ProgressBar = null
var _hp_text_label: Label = null
var _block_badge: _ShieldBlockBadge = null

var _status_bar: StatusBadgeBar = null

var _breath_time: float = 0.0
var _last_hp: int = -1
var _last_block: int = 0
var _trail_tween: Tween = null
var _motion_tween: Tween = null


func setup(p_is_player: bool, portrait_path: String, accent_color: Color) -> void:
	is_player_unit = p_is_player
	_breath_time = 0.0 if p_is_player else 1.7
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 6)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui(portrait_path, accent_color)


func _build_ui(portrait_path: String, accent_color: Color) -> void:
	# 1. 怪物头顶明牌意图徽章（玩家占位保持左右齐平）
	var top_center := CenterContainer.new()
	top_center.custom_minimum_size = Vector2(0, 56)
	top_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_center)

	if not is_player_unit:
		_intent_badge = IntentBadge.new()
		top_center.add_child(_intent_badge)

	_reticle_hint_label = Label.new()
	_reticle_hint_label.text = ""
	_reticle_hint_label.custom_minimum_size = Vector2(0, 20)
	_reticle_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reticle_hint_label.add_theme_font_size_override("font_size", 14)
	_reticle_hint_label.add_theme_color_override("font_color", Color("#fde68a"))
	_reticle_hint_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_reticle_hint_label.add_theme_constant_override("outline_size", 4)
	_reticle_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_reticle_hint_label)

	# 2. 角色立绘舞台 + 地面投影 + 可点击瞄准框
	var stage_center := CenterContainer.new()
	stage_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage_center)

	_reticle_panel = PanelContainer.new()
	_reticle_style = StyleBoxFlat.new()
	_reticle_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	_reticle_style.border_color = Color(1.0, 0.25, 0.25, 0.0)
	_reticle_style.set_border_width_all(4)
	_reticle_style.set_corner_radius_all(16)
	_reticle_style.content_margin_left = 8
	_reticle_style.content_margin_right = 8
	_reticle_style.content_margin_top = 8
	_reticle_style.content_margin_bottom = 8
	_reticle_panel.add_theme_stylebox_override("panel", _reticle_style)
	_reticle_panel.mouse_filter = Control.MOUSE_FILTER_STOP if not is_player_unit else Control.MOUSE_FILTER_IGNORE
	if not is_player_unit:
		_reticle_panel.gui_input.connect(_on_reticle_gui_input)
	stage_center.add_child(_reticle_panel)

	_stage_box = Control.new()
	_stage_box.custom_minimum_size = Vector2(196, 198)
	_stage_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reticle_panel.add_child(_stage_box)

	# 底部立体地面投影
	var shadow := _GroundShadow.new()
	shadow.position = Vector2(18, 174)
	shadow.custom_minimum_size = Vector2(160, 26)
	_stage_box.add_child(shadow)

	# 可动枢纽节点（承载呼吸缩放、前冲攻击、受击震动）
	_visual_pivot = Control.new()
	_visual_pivot.size = Vector2(190, 190)
	_visual_pivot.position = Vector2(3, 0)
	_visual_pivot.pivot_offset = Vector2(95, 178)
	_visual_pivot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_box.add_child(_visual_pivot)

	_portrait_frame = PanelContainer.new()
	_portrait_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color("#0c1018")
	frame_style.border_color = accent_color
	frame_style.set_border_width_all(3)
	frame_style.set_corner_radius_all(14)
	frame_style.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	frame_style.shadow_size = 12
	frame_style.content_margin_left = 6
	frame_style.content_margin_right = 6
	frame_style.content_margin_top = 6
	frame_style.content_margin_bottom = 6
	_portrait_frame.add_theme_stylebox_override("panel", frame_style)
	_portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_visual_pivot.add_child(_portrait_frame)

	_portrait_tex = TextureRect.new()
	_portrait_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(portrait_path):
		_portrait_tex.texture = load(portrait_path)
	_portrait_frame.add_child(_portrait_tex)

	# 3. 单位名称
	_name_label = Label.new()
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.add_theme_font_size_override("font_size", 17)
	_name_label.add_theme_color_override("font_color", Color("#f8fafc") if is_player_unit else Color("#fecaca"))
	_name_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_name_label.add_theme_constant_override("outline_size", 4)
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_name_label)

	# 4. 双层缓冲扣血血条 + 左侧立体蓝盾护甲徽章
	var hp_row := HBoxContainer.new()
	hp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hp_row.add_theme_constant_override("separation", 6)
	hp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hp_row)

	_block_badge = _ShieldBlockBadge.new()
	_block_badge.visible = false
	hp_row.add_child(_block_badge)

	_hp_bar_frame = PanelContainer.new()
	_hp_bar_frame.custom_minimum_size = Vector2(224, 26)
	_hp_bar_frame_style = StyleBoxFlat.new()
	_hp_bar_frame_style.bg_color = Color("#111827")
	_hp_bar_frame_style.border_color = Color("#475569")
	_hp_bar_frame_style.set_border_width_all(2)
	_hp_bar_frame_style.set_corner_radius_all(8)
	_hp_bar_frame_style.content_margin_left = 2
	_hp_bar_frame_style.content_margin_right = 2
	_hp_bar_frame_style.content_margin_top = 2
	_hp_bar_frame_style.content_margin_bottom = 2
	_hp_bar_frame.add_theme_stylebox_override("panel", _hp_bar_frame_style)
	_hp_bar_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_row.add_child(_hp_bar_frame)

	var bar_stack := Control.new()
	bar_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_bar_frame.add_child(bar_stack)

	# 中层：延迟追平的亮黄/白残影缓冲条
	_trail_hp_bar = _make_bar(Color("#facc15"), Color("#1e293b"))
	_trail_hp_bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar_stack.add_child(_trail_hp_bar)

	# 顶层：即时主血条
	_main_hp_bar = _make_bar(Color("#16a34a") if is_player_unit else Color("#dc2626"), Color(0, 0, 0, 0))
	_main_hp_bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar_stack.add_child(_main_hp_bar)

	_hp_text_label = Label.new()
	_hp_text_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hp_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp_text_label.add_theme_font_size_override("font_size", 14)
	_hp_text_label.add_theme_color_override("font_color", Color("#ffffff"))
	_hp_text_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_hp_text_label.add_theme_constant_override("outline_size", 4)
	_hp_text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_stack.add_child(_hp_text_label)

	# 5. 血条下方高清矢量状态图标栏（易伤 / 力量 / 撕裂 + 层数数字）
	_status_bar = StatusBadgeBar.new()
	_status_bar.status_tapped.connect(func(t: String, d: String) -> void: status_tapped.emit(t, d))
	add_child(_status_bar)


func _process(delta: float) -> void:
	if _visual_pivot == null:
		return
	# 柔和生命呼吸起伏（不受动画冲突影响）
	_breath_time += delta * 2.2
	var breath: float = sin(_breath_time) * 0.016
	_visual_pivot.scale = Vector2(1.0 - breath * 0.5, 1.0 + breath)


func sync_unit(unit: UnitState, opponent_for_intent: UnitState = null) -> void:
	if unit == null:
		return
	_name_label.text = unit.name

	_main_hp_bar.max_value = unit.max_hp
	_trail_hp_bar.max_value = unit.max_hp
	_main_hp_bar.value = unit.hp

	if _last_hp < 0 or unit.hp >= _last_hp:
		_trail_hp_bar.value = unit.hp
	elif is_inside_tree():
		if _trail_tween != null and _trail_tween.is_valid():
			_trail_tween.kill()
		_trail_tween = create_tween()
		_trail_tween.tween_interval(0.16)
		_trail_tween.tween_property(_trail_hp_bar, "value", float(unit.hp), 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_trail_hp_bar.value = unit.hp
	_last_hp = unit.hp

	_hp_text_label.text = "%d / %d" % [unit.hp, unit.max_hp]

	# 更新蓝盾护甲徽章与血条冰蓝护盾描边
	var has_block: bool = unit.block > 0
	_block_badge.visible = has_block
	_block_badge.set_block_value(unit.block)
	_hp_bar_frame_style.border_color = Color("#38bdf8") if has_block else Color("#475569")
	if unit.block > _last_block and is_inside_tree():
		_block_badge.pulse()
	_last_block = unit.block

	# 更新血条下方状态图标栏
	_status_bar.update_statuses(unit.statuses)

	# 更新怪物头顶明牌意图徽章
	if _intent_badge != null:
		_intent_badge.update_intent(unit, opponent_for_intent)


func set_target_reticle(can_target: bool, locked_on: bool, enemy_name: String = "") -> void:
	if _reticle_style == null:
		return
	if not can_target:
		_reticle_style.border_color = Color(1.0, 0.25, 0.25, 0.0)
		_reticle_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		_reticle_hint_label.text = ""
	elif locked_on:
		_reticle_style.border_color = Color("#ef4444")
		_reticle_style.bg_color = Color(0.88, 0.10, 0.10, 0.24)
		_reticle_hint_label.text = "▼ 松手攻击：%s ▼" % enemy_name
		_reticle_hint_label.add_theme_color_override("font_color", Color("#fecaca"))
	else:
		_reticle_style.border_color = Color(0.96, 0.62, 0.04, 0.85)
		_reticle_style.bg_color = Color(0.96, 0.62, 0.04, 0.08)
		_reticle_hint_label.text = "拖向此处 或 点击攻击"
		_reticle_hint_label.add_theme_color_override("font_color", Color("#fde68a"))


func get_hit_rect_global(grow_margin: float = 38.0) -> Rect2:
	if _reticle_panel == null:
		return Rect2()
	return _reticle_panel.get_global_rect().grow(grow_margin)


func get_vfx_center_global() -> Vector2:
	if _portrait_frame == null:
		return global_position
	var r: Rect2 = _portrait_frame.get_global_rect()
	return r.position + r.size * 0.5


func play_attack_lunge(dir_x: float) -> void:
	if _visual_pivot == null or not is_inside_tree():
		return
	_kill_motion_tween()
	var base_pos := Vector2(3.0, 0.0)
	_motion_tween = create_tween()
	# 微退蓄力 -> 高速前冲挥击 -> 弹性回位
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(-18.0 * dir_x, 0.0), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", -4.5 * dir_x, 0.06)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(68.0 * dir_x, -6.0), 0.09).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 7.0 * dir_x, 0.09)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 0.0, 0.22)


func play_hit_shake(heavy: bool = false, flash_color: Color = Color(1.6, 1.3, 1.3, 1.0)) -> void:
	if _visual_pivot == null or not is_inside_tree():
		return
	_kill_motion_tween()
	var base_pos := Vector2(3.0, 0.0)
	var amp: float = 20.0 if heavy else 12.0
	var knock_dir: float = -1.0 if is_player_unit else 1.0
	_portrait_frame.modulate = flash_color

	_motion_tween = create_tween()
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(amp * knock_dir, -4.0), 0.045)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(-amp * 0.7 * knock_dir, 3.0), 0.045)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(amp * 0.45 * knock_dir, -2.0), 0.045)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.08)

	var col_tw: Tween = create_tween()
	col_tw.tween_property(_portrait_frame, "modulate", Color.WHITE, 0.26 if heavy else 0.19)


func _kill_motion_tween() -> void:
	if _motion_tween != null and _motion_tween.is_valid():
		_motion_tween.kill()


func _on_reticle_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			unit_clicked.emit()
			accept_event()


func _make_bar(fill_color: Color, bg_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = bg_color
	bg.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


class _GroundShadow extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(80, 13)
		var pts := PackedVector2Array()
		for i in range(24):
			var a: float = (TAU / 24.0) * float(i)
			pts.append(c + Vector2(cos(a) * 76.0, sin(a) * 11.0))
		draw_colored_polygon(pts, Color(0.0, 0.0, 0.0, 0.52))


class _ShieldBlockBadge extends Control:
	var _lbl: Label = null

	func _init() -> void:
		custom_minimum_size = Vector2(36, 38)
		size = Vector2(36, 38)
		pivot_offset = Vector2(18, 19)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

		_lbl = Label.new()
		_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lbl.add_theme_font_size_override("font_size", 15)
		_lbl.add_theme_color_override("font_color", Color("#ffffff"))
		_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
		_lbl.add_theme_constant_override("outline_size", 4)
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)

	func set_block_value(v: int) -> void:
		_lbl.text = str(v)

	func pulse() -> void:
		if not is_inside_tree():
			return
		scale = Vector2(1.48, 1.48)
		var tw: Tween = create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _draw() -> void:
		var c := Vector2(18, 19)
		var poly := PackedVector2Array([
			c + Vector2(0, -16),
			c + Vector2(14, -10),
			c + Vector2(12, 6),
			c + Vector2(0, 17),
			c + Vector2(-12, 6),
			c + Vector2(-14, -10)
		])
		draw_colored_polygon(poly, Color("#0284c7"))
		var outline := PackedVector2Array(poly)
		outline.append(poly[0])
		draw_polyline(outline, Color("#bae6fd"), 2.4, true)
