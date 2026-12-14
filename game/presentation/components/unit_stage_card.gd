class_name UnitStageCard
extends VBoxContainer

## 无相框战场活体全身角色舞台组件（英雄与怪物共用）：
## 透明抠图全身形象 + 脚稳胸动活体呼吸 Shader + 地面投影 + 锐利四角瞄准准星 + 攻击前冲 + 剪影受击白闪 + 双层缓冲血条 + 矢量状态/意图图标。
signal unit_clicked()
signal status_tapped(title: String, detail: String)

const STANDEE_SHADER_PATH: String = "res://presentation/vfx/character_standee.gdshader"

var is_player_unit: bool = false

var _intent_badge: IntentBadge = null
var _reticle_hint_label: Label = null
var _stage_box: Control = null
var _ground_shadow: _GroundShadow = null
var _target_brackets: _TargetBrackets = null
var _impaled_arrow_overlay: _ImpaledArrowOverlay = null
var _impaled_hit_counter: int = 0
var _visual_pivot: Control = null
var _character_tex: TextureRect = null
var _ironclad_rig: IroncladSpineRig = null
var _standee_mat: ShaderMaterial = null
var _name_label: Label = null

# 双层缓冲纤细血条（严格锁定 10px 高，不被文字或蓝盾撑粗）与嵌入蓝盾护甲徽章
var _hp_bar_frame: Panel = null
var _hp_bar_frame_style: StyleBoxFlat = null
var _trail_hp_bar: ProgressBar = null
var _main_hp_bar: ProgressBar = null
var _poison_hp_fill: ColorRect = null
var _doom_hp_fill: ColorRect = null
var _doom_edge_mark: ColorRect = null
var _plow_threshold_mark: ColorRect = null
var _hp_text_label: Label = null
var _block_badge: _ShieldBlockBadge = null

var _status_bar: StatusBadgeBar = null

var _last_hp: int = -1
var _last_block: int = 0
var _visual_statuses: Dictionary = {}
var _visual_status_meta: Dictionary = {}
var _death_anim_played: bool = false
var _trail_tween: Tween = null
var _motion_tween: Tween = null
var _flash_tween: Tween = null


func setup(p_is_player: bool, body_tex_path: String, _accent_color: Color = Color.WHITE, compact_mode: bool = false, crowd_count: int = 1) -> void:
	is_player_unit = p_is_player
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 2 if compact_mode else 3)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui(body_tex_path, compact_mode, crowd_count)


func _build_ui(body_tex_path: String, compact_mode: bool = false, crowd_count: int = 1) -> void:
	# 1. 无相框透明全身角色站立舞台（英雄与怪物均支持点击弹出《杀戮尖塔》同款详情浮卡）
	var stage_center := CenterContainer.new()
	stage_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage_center)

	var eff_crowd: int = maxi(crowd_count, 2 if compact_mode else 1)
	var box_w: float = 264.0
	var box_h: float = 248.0
	var bar_w: float = 196.0
	if eff_crowd >= 5:
		box_w = 128.0
		box_h = 172.0
		bar_w = 108.0
	elif eff_crowd == 4:
		box_w = 148.0
		box_h = 186.0
		bar_w = 122.0
	elif eff_crowd == 3:
		box_w = 170.0
		box_h = 198.0
		bar_w = 138.0
	elif eff_crowd == 2:
		box_w = 192.0
		box_h = 208.0
		bar_w = 152.0
	_stage_box = Control.new()
	_stage_box.custom_minimum_size = Vector2(box_w, box_h)
	_stage_box.clip_contents = false
	_stage_box.mouse_filter = Control.MOUSE_FILTER_STOP
	_stage_box.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_stage_box.gui_input.connect(_on_stage_gui_input)
	stage_center.add_child(_stage_box)

	# 脚底柔和地面投影 + 敌人瞄准地面光阵
	_ground_shadow = _GroundShadow.new()
	_ground_shadow.position = Vector2(box_w * 0.13, box_h - 34.0)
	_ground_shadow.custom_minimum_size = Vector2(box_w * 0.74, 32.0)
	_ground_shadow.size = Vector2(box_w * 0.74, 32.0)
	_stage_box.add_child(_ground_shadow)

	# 可动枢纽节点（承载攻击前冲、受击击退震动）
	_visual_pivot = Control.new()
	_visual_pivot.size = Vector2(box_w - 12.0, box_h - 8.0)
	_visual_pivot.position = Vector2(6, 4)
	_visual_pivot.pivot_offset = Vector2((box_w - 12.0) * 0.5, box_h - 18.0)
	_visual_pivot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_box.add_child(_visual_pivot)

	# 全身角色贴图（彻底去除方形边框，通过 Shader 实现透明抠图与活体呼吸；SVG 自带透明通道则跳过绿幕抠图防误抠绿蜥蜴）
	_character_tex = TextureRect.new()
	_character_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_character_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_character_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_character_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(body_tex_path):
		_character_tex.texture = load(body_tex_path)

	if ResourceLoader.exists(STANDEE_SHADER_PATH):
		var sh: Shader = load(STANDEE_SHADER_PATH)
		if sh != null:
			_standee_mat = ShaderMaterial.new()
			_standee_mat.shader = sh
			_standee_mat.set_shader_parameter("breathe_speed", 2.35 if is_player_unit else 1.95)
			_standee_mat.set_shader_parameter("breathe_phase", 0.0 if is_player_unit else randf_range(0.0, TAU))
			_standee_mat.set_shader_parameter("breathe_strength", 0.017 if is_player_unit else 0.020)
			if body_tex_path.ends_with(".svg") or body_tex_path.ends_with(".png"):
				_standee_mat.set_shader_parameter("key_threshold", 2.0)
			_standee_mat.set_shader_parameter("hit_flash", 0.0)
			_standee_mat.set_shader_parameter("target_tint", 0.0)
			_character_tex.material = _standee_mat
	_visual_pivot.add_child(_character_tex)
	_sync_skeletal_rig_mode(body_tex_path)

	# 怪物头顶明牌意图徽章：直接紧贴怪物头顶悬浮，杜绝高高飘在远处
	if not is_player_unit:
		var intent_wrap := CenterContainer.new()
		intent_wrap.anchor_left = 0.0
		intent_wrap.anchor_right = 1.0
		intent_wrap.anchor_top = 0.0
		intent_wrap.anchor_bottom = 0.0
		intent_wrap.offset_top = -14.0 if compact_mode else -6.0
		intent_wrap.offset_bottom = 34.0 if compact_mode else 42.0
		intent_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		intent_wrap.z_index = 12
		_stage_box.add_child(intent_wrap)

		_intent_badge = IntentBadge.new()
		intent_wrap.add_child(_intent_badge)

	# 瞄准攻击牌提示字（悬浮在舞台顶部不占平时垂直空间）
	_reticle_hint_label = Label.new()
	_reticle_hint_label.text = ""
	_reticle_hint_label.anchor_left = 0.0
	_reticle_hint_label.anchor_right = 1.0
	_reticle_hint_label.offset_top = -32.0
	_reticle_hint_label.offset_bottom = -12.0
	_reticle_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reticle_hint_label.add_theme_font_size_override("font_size", 14)
	_reticle_hint_label.add_theme_color_override("font_color", Color("#fde68a"))
	_reticle_hint_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_reticle_hint_label.add_theme_constant_override("outline_size", 4)
	_reticle_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reticle_hint_label.z_index = 14
	_stage_box.add_child(_reticle_hint_label)

	# 锐利红色四角瞄准准星（无方形背景底，平时隐藏）
	_target_brackets = _TargetBrackets.new()
	_target_brackets.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage_box.add_child(_target_brackets)

	# 愚者「钉入羽箭」实体箭矢覆盖层（仅怪物舞台挂载：箭射中怪物后真实斜插在怪物躯干上，带 3 击震落进度星！）
	if not is_player_unit:
		_impaled_arrow_overlay = _ImpaledArrowOverlay.new()
		_impaled_arrow_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_impaled_arrow_overlay.z_index = 11
		_stage_box.add_child(_impaled_arrow_overlay)

	# 2. 单位名称不在战场常驻显示（保留隐藏节点兼容旧接口，改为点击英雄/怪物弹出《杀戮尖塔》详情卡查看）
	_name_label = Label.new()
	_name_label.visible = false
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_name_label)

	# 4. 真正的《杀戮尖塔》纤细双层缓冲血条（严格锁定 10px 高度，文字悬浮不撑粗）+ 左侧精巧蓝盾护甲徽章
	var hp_row := HBoxContainer.new()
	hp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hp_row.add_theme_constant_override("separation", 5)
	hp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hp_row)

	_block_badge = _ShieldBlockBadge.new()
	_block_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_block_badge.visible = false
	hp_row.add_child(_block_badge)

	var bar_h: float = 10.0
	var hp_wrap := Control.new()
	hp_wrap.custom_minimum_size = Vector2(bar_w, 16.0)
	hp_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hp_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_row.add_child(hp_wrap)

	_hp_bar_frame = Panel.new()
	_hp_bar_frame.position = Vector2(0.0, 3.0)
	_hp_bar_frame.size = Vector2(bar_w, bar_h)
	_hp_bar_frame.custom_minimum_size = Vector2(bar_w, bar_h)
	_hp_bar_frame_style = StyleBoxFlat.new()
	_hp_bar_frame_style.bg_color = Color("#111827")
	_hp_bar_frame_style.border_color = Color("#475569")
	_hp_bar_frame_style.set_border_width_all(1)
	_hp_bar_frame_style.set_corner_radius_all(4)
	_hp_bar_frame.add_theme_stylebox_override("panel", _hp_bar_frame_style)
	_hp_bar_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_wrap.add_child(_hp_bar_frame)

	_trail_hp_bar = _make_bar(Color("#facc15"), Color("#1e293b"))
	_trail_hp_bar.position = Vector2(1.0, 1.0)
	_trail_hp_bar.size = Vector2(bar_w - 2.0, bar_h - 2.0)
	_hp_bar_frame.add_child(_trail_hp_bar)

	_main_hp_bar = _make_bar(Color("#dc2626"), Color(0, 0, 0, 0))
	_main_hp_bar.position = Vector2(1.0, 1.0)
	_main_hp_bar.size = Vector2(bar_w - 2.0, bar_h - 2.0)
	_hp_bar_frame.add_child(_main_hp_bar)

	# 《杀戮尖塔》标志性剧毒扣血绿色预测段（严控在 10px 血条内部，绝不撑粗血条）：
	# 精确覆盖 [max(0, hp - 预计下回合毒伤), hp] 区间；若下回合必毒死（如 50血 50毒），整条当前血量全变翠绿！
	_poison_hp_fill = ColorRect.new()
	_poison_hp_fill.color = Color("#22c55e")
	_poison_hp_fill.position = Vector2(1.0, 1.0)
	_poison_hp_fill.size = Vector2(0.0, bar_h - 2.0)
	_poison_hp_fill.visible = false
	_poison_hp_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_bar_frame.add_child(_poison_hp_fill)

	# 1:1 《杀戮尖塔 2》亡灵契约师标志性灾厄（Doom）紫色斩杀覆盖段（从血条最左端向右延伸，与中毒左右对称）：
	# 精确覆盖 [0, min(doom层数, hp)] 区间；当灾厄 >= 当前生命时，整条当前血量全化作亮紫死灵斩杀态！
	_doom_hp_fill = ColorRect.new()
	_doom_hp_fill.color = Color("#9333ea")
	_doom_hp_fill.position = Vector2(1.0, 1.0)
	_doom_hp_fill.size = Vector2(0.0, bar_h - 2.0)
	_doom_hp_fill.visible = false
	_doom_hp_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_bar_frame.add_child(_doom_hp_fill)

	# 灾厄右缘 2px 亮紫高光刻度线（未达斩杀线时清晰勾勒死神逼近位置）
	_doom_edge_mark = ColorRect.new()
	_doom_edge_mark.color = Color("#f0abfc")
	_doom_edge_mark.position = Vector2(1.0, 1.0)
	_doom_edge_mark.size = Vector2(2.0, bar_h - 2.0)
	_doom_edge_mark.visible = false
	_doom_edge_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_bar_frame.add_child(_doom_edge_mark)

	# 仪式兽【猛冲护势(Plow)】破防眩晕血量刻度线（参考《杀戮尖塔 2》血条金线：打过此线立刻破防眩晕！）
	_plow_threshold_mark = ColorRect.new()
	_plow_threshold_mark.color = Color("#fde047")
	_plow_threshold_mark.position = Vector2(1.0, 0.0)
	_plow_threshold_mark.size = Vector2(3.0, bar_h)
	_plow_threshold_mark.visible = false
	_plow_threshold_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_bar_frame.add_child(_plow_threshold_mark)

	# 血量数字独立悬浮在纤细血条正中，字号提升至 13px + 纯黑 4px 描边，绝不撑高血条一像素
	_hp_text_label = Label.new()
	_hp_text_label.position = Vector2(0.0, -2.0)
	_hp_text_label.size = Vector2(bar_w, 19.0)
	_hp_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp_text_label.add_theme_font_size_override("font_size", 13)
	_hp_text_label.add_theme_color_override("font_color", Color("#ffffff"))
	_hp_text_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_hp_text_label.add_theme_constant_override("outline_size", 4)
	_hp_text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_wrap.add_child(_hp_text_label)

	# 5. 血条下方高清矢量状态小图标栏（易伤 / 力量 / 撕裂 + 层数数字）
	_status_bar = StatusBadgeBar.new()
	_status_bar.status_tapped.connect(func(t: String, d: String) -> void: status_tapped.emit(t, d))
	add_child(_status_bar)


func sync_unit(unit: UnitState, opponent_for_intent: UnitState = null, defer_vitals: bool = false) -> void:
	if unit == null:
		return
	_name_label.text = unit.name

	if defer_vitals:
		# 动作时间轴演出期间完整冻结血条、护甲、状态图标栏与怪物头顶意图，严禁在攻击/施法动作做完前提前剧透终态！
		return

	_visual_statuses = unit.statuses.duplicate(true)
	_visual_status_meta = unit.status_meta.duplicate(true)
	apply_visual_vitals(unit.hp, unit.max_hp, unit.block, unit.is_dormant, opponent_for_intent, unit)
	_status_bar.update_statuses(_visual_statuses, _visual_status_meta)
	apply_visual_intent(unit, opponent_for_intent)
	_sync_impaled_arrow_visual(unit.hp > 0)


func set_impaled_hit_counter(hit_cnt: int) -> void:
	_impaled_hit_counter = maxi(0, hit_cnt)
	_sync_impaled_arrow_visual(_last_hp > 0)


func _sync_impaled_arrow_visual(is_alive_vis: bool) -> void:
	if _impaled_arrow_overlay == null:
		return
	var arrows_cnt: int = int(_visual_statuses.get("impaled_arrows", 0))
	_impaled_arrow_overlay.set_impaled_state(arrows_cnt if is_alive_vis else 0, _impaled_hit_counter)


func apply_visual_status_delta(status_id: String, new_value: int, meta: Dictionary = {}, opponent_for_intent: UnitState = null, unit_ref: UnitState = null) -> void:
	## 供战斗时间轴在攻击命中/施法生效那一精准瞬间增量更新单个状态图标与血条毒伤预测段
	if status_id.is_empty():
		return
	if new_value == 0:
		_visual_statuses.erase(status_id)
		_visual_status_meta.erase(status_id)
	else:
		_visual_statuses[status_id] = new_value
		if not meta.is_empty():
			_visual_status_meta[status_id] = meta.duplicate(true)
	if _status_bar != null:
		_status_bar.update_statuses(_visual_statuses, _visual_status_meta)
	if _ironclad_rig != null and _ironclad_rig.visible:
		_ironclad_rig.sync_combat_statuses(_visual_statuses, _last_block)
	if status_id == "impaled_arrows":
		_sync_impaled_arrow_visual(_last_hp > 0)
	if (status_id == "poison" or status_id == "doom") and unit_ref != null and _last_hp >= 0:
		var p_ov: int = maxi(0, new_value) if status_id == "poison" else -1
		var d_ov: int = maxi(0, new_value) if status_id == "doom" else -1
		apply_visual_vitals(_last_hp, unit_ref.max_hp, _last_block, unit_ref.is_dormant and _last_hp <= 0, opponent_for_intent, unit_ref, p_ov, d_ov)


func apply_visual_intent(unit: UnitState, opponent_for_intent: UnitState = null) -> void:
	## 在怪物演完本回合全部动作后，再平滑刷新该怪物头顶下一回合意图
	if _intent_badge == null or unit == null:
		return
	_intent_badge.visible = unit.is_still_in_fight()
	if _intent_badge.visible:
		_intent_badge.update_intent(unit, opponent_for_intent)


static func get_attack_impact_delay(motion_kind: String) -> float:
	## 与下方各动作 Tween 峰值帧 100% 对齐的权威命中时刻（秒）：动作挥到/砸到/射中那一瞬才扣血！
	match motion_kind:
		"melee_heavy_slam":
			return 0.30
		"aoe_whirl":
			return 0.24
		"enemy_ranged":
			return 0.24
		"ranged_attack":
			return 0.22
		"melee_lunge":
			return 0.22
		"melee_flash_dash":
			return 0.16
		_:
			return 0.22


func apply_visual_vitals(
		vis_hp: int,
		vis_max_hp: int,
		vis_block: int,
		is_dormant: bool = false,
		opponent_for_intent: UnitState = null,
		unit_ref: UnitState = null,
		vis_poison_override: int = -1,
		vis_doom_override: int = -1
	) -> void:
	## 表现层逐击实时更新血条、缓降残影条、护甲蓝盾与毒伤预测绿段（严格同步每一次攻击命中！）
	var safe_max: int = maxi(1, vis_max_hp)
	var safe_hp: int = clampi(vis_hp, 0, safe_max)
	var safe_blk: int = maxi(0, vis_block)

	_main_hp_bar.max_value = safe_max
	_trail_hp_bar.max_value = safe_max
	_main_hp_bar.value = safe_hp

	if _last_hp < 0 or safe_hp >= _last_hp:
		_trail_hp_bar.value = safe_hp
	elif is_inside_tree():
		if _trail_tween != null and _trail_tween.is_valid():
			_trail_tween.kill()
		_trail_tween = create_tween()
		_trail_tween.tween_interval(0.18)
		_trail_tween.tween_property(_trail_hp_bar, "value", float(safe_hp), 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_trail_hp_bar.value = safe_hp
	_last_hp = safe_hp

	if is_dormant:
		var is_adapt: bool = (unit_ref != null and unit_ref.get_status("adaptable") > 0)
		_hp_text_label.text = "进化重生中!" if is_adapt else "休眠待复活"
		_character_tex.modulate = Color(0.62, 0.54, 0.84, 0.74)
	elif safe_hp <= 0:
		_hp_text_label.text = "已击倒"
		if not _death_anim_played:
			if is_inside_tree():
				play_death_animation()
			else:
				_character_tex.modulate = Color(0.45, 0.45, 0.50, 0.24)
	else:
		_hp_text_label.text = "%d / %d" % [safe_hp, safe_max]
		if _death_anim_played:
			_death_anim_played = false
			_kill_motion_tween()
			if _visual_pivot != null:
				_visual_pivot.position = Vector2(6.0, 0.0)
				_visual_pivot.rotation_degrees = 0.0
				_visual_pivot.scale = Vector2.ONE
			if _ironclad_rig != null:
				_ironclad_rig.reset_to_idle()
		_character_tex.modulate = Color.WHITE

	if _ironclad_rig != null and _ironclad_rig.visible:
		_ironclad_rig.sync_combat_statuses(_visual_statuses, safe_blk)

	var has_block: bool = safe_blk > 0
	_block_badge.visible = has_block
	_block_badge.set_block_value(safe_blk)

	# 更新血条上的剧毒绿色预测段（从当前血量右端往左延伸，优先使用视觉中毒层数，防止提前剧透！）
	var inner_w: float = _main_hp_bar.size.x
	var inner_h: float = _main_hp_bar.size.y
	var hp_ratio: float = clampf(float(safe_hp) / float(safe_max), 0.0, 1.0)
	var poison_layers_vis: int = vis_poison_override if vis_poison_override >= 0 else int(_visual_statuses.get("poison", unit_ref.get_status("poison") if unit_ref != null else 0))
	var poison_dmg: int = calc_predicted_poison_damage_from_layers(poison_layers_vis, unit_ref, opponent_for_intent) if (unit_ref != null and safe_hp > 0) else 0
	var is_poison_lethal: bool = (safe_hp > 0 and poison_dmg >= safe_hp)
	if _poison_hp_fill != null:
		if safe_hp > 0 and poison_dmg > 0 and safe_max > 0:
			var survive_ratio: float = clampf(float(maxi(0, safe_hp - poison_dmg)) / float(safe_max), 0.0, 1.0)
			_poison_hp_fill.position = Vector2(1.0 + inner_w * survive_ratio, 1.0)
			_poison_hp_fill.size = Vector2(maxf(0.0, inner_w * (hp_ratio - survive_ratio)), inner_h)
			_poison_hp_fill.color = Color("#4ade80") if is_poison_lethal else Color("#22c55e")
			_poison_hp_fill.visible = true
		else:
			_poison_hp_fill.size.x = 0.0
			_poison_hp_fill.visible = false

	# 更新血条上的灾厄（Doom）紫色斩杀覆盖段（1:1 《杀戮尖塔 2》亡灵契约师：从血条最左端向右延伸 [0, min(doom, hp)]）
	var doom_layers_vis: int = vis_doom_override if vis_doom_override >= 0 else int(_visual_statuses.get("doom", unit_ref.get_status("doom") if unit_ref != null else 0))
	var is_doom_lethal: bool = (safe_hp > 0 and doom_layers_vis >= safe_hp)
	if _doom_hp_fill != null:
		if safe_hp > 0 and doom_layers_vis > 0 and safe_max > 0:
			var doom_covered: int = mini(safe_hp, doom_layers_vis)
			var doom_ratio: float = clampf(float(doom_covered) / float(safe_max), 0.0, hp_ratio)
			var doom_w: float = maxf(0.0, inner_w * doom_ratio)
			_doom_hp_fill.position = Vector2(1.0, 1.0)
			_doom_hp_fill.size = Vector2(doom_w, inner_h)
			_doom_hp_fill.color = Color("#c084fc") if is_doom_lethal else Color("#9333ea")
			_doom_hp_fill.visible = true
			if _doom_edge_mark != null:
				if not is_doom_lethal and doom_w >= 2.0:
					_doom_edge_mark.position = Vector2(1.0 + doom_w - 1.5, 1.0)
					_doom_edge_mark.size = Vector2(2.0, inner_h)
					_doom_edge_mark.visible = true
				else:
					_doom_edge_mark.visible = false
		else:
			_doom_hp_fill.size.x = 0.0
			_doom_hp_fill.visible = false
			if _doom_edge_mark != null:
				_doom_edge_mark.visible = false

	# 更新血条上的【猛冲护势】金色破防眩晕刻度线（如仪式兽 150 / 252 处亮金线）
	if _plow_threshold_mark != null:
		var plow_v: int = unit_ref.get_status("plow") if unit_ref != null else 0
		if safe_hp > 0 and plow_v > 0 and safe_max > 0:
			var plow_ratio: float = clampf(float(plow_v) / float(safe_max), 0.04, 0.96)
			_plow_threshold_mark.position = Vector2(1.0 + _main_hp_bar.size.x * plow_ratio - 1.5, 0.0)
			_plow_threshold_mark.visible = true
		else:
			_plow_threshold_mark.visible = false

	_hp_bar_frame_style.border_color = Color("#38bdf8") if has_block else (Color("#d8b4fe") if is_doom_lethal else (Color("#4ade80") if is_poison_lethal else Color("#475569")))
	if safe_blk > _last_block and is_inside_tree():
		_block_badge.pulse()
	_last_block = safe_blk
	_sync_impaled_arrow_visual(safe_hp > 0 and not is_dormant)


static func calc_predicted_poison_damage(unit: UnitState, opponent_for_intent: UnitState = null) -> int:
	## 计算该单位在下回合开始时预计受到的中毒总伤害（支持玩家触媒 accelerant 多次跳毒）
	if unit == null or unit.hp <= 0:
		return 0
	return calc_predicted_poison_damage_from_layers(unit.get_status("poison"), unit, opponent_for_intent)


static func calc_predicted_poison_damage_from_layers(poison_layers: int, unit: UnitState, opponent_for_intent: UnitState = null) -> int:
	if unit == null or poison_layers <= 0:
		return 0
	var ticks: int = 1
	if not unit.is_player and opponent_for_intent != null:
		ticks += maxi(0, opponent_for_intent.get_status("accelerant"))
	var total: int = 0
	var cur_p: int = poison_layers
	for _t in range(ticks):
		if cur_p <= 0:
			break
		total += cur_p
		cur_p -= 1
	return total


func set_target_reticle(can_target: bool, locked_on: bool, enemy_name: String = "") -> void:
	_target_brackets.set_state(can_target, locked_on)
	_ground_shadow.set_lock_ring(can_target, locked_on)
	if _standee_mat != null:
		_standee_mat.set_shader_parameter("target_tint", 1.0 if locked_on else 0.0)

	if not can_target:
		_reticle_hint_label.text = ""
	elif locked_on:
		_reticle_hint_label.text = "▼ 松手攻击：%s ▼" % enemy_name
		_reticle_hint_label.add_theme_color_override("font_color", Color("#fecaca"))
	else:
		_reticle_hint_label.text = "拖向此处 或 点击攻击"
		_reticle_hint_label.add_theme_color_override("font_color", Color("#fde68a"))


func get_hit_rect_global(grow_margin: float = 38.0) -> Rect2:
	if _stage_box == null:
		return Rect2()
	return _stage_box.get_global_rect().grow(grow_margin)


func get_stage_anchor() -> Control:
	## 返回无容器挤压的自由定位英雄舞台节点（供充能球周身环绕轨道、奥斯提正前方护卫站位精确挂载）
	return _stage_box


func get_vfx_center_global() -> Vector2:
	if _stage_box == null:
		return global_position
	var r: Rect2 = _stage_box.get_global_rect()
	return r.position + Vector2(r.size.x * 0.5, r.size.y * 0.48)


static func is_ironclad_rig_texture(tex_path: String) -> bool:
	return tex_path.ends_with("battle_classic_ironclad.svg") or tex_path.find("ironclad_sts2/") != -1


func has_ironclad_spine_rig() -> bool:
	return _ironclad_rig != null and _ironclad_rig.visible


func get_ironclad_spine_rig() -> IroncladSpineRig:
	return _ironclad_rig


func _sync_skeletal_rig_mode(body_tex_path: String) -> void:
	var use_ic_rig: bool = is_player_unit and is_ironclad_rig_texture(body_tex_path)
	if use_ic_rig:
		if _ironclad_rig == null and _visual_pivot != null:
			_ironclad_rig = IroncladSpineRig.new()
			_ironclad_rig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			_visual_pivot.add_child(_ironclad_rig)
		if _ironclad_rig != null:
			_ironclad_rig.visible = true
			_ironclad_rig.reset_to_idle()
			_ironclad_rig.sync_combat_statuses(_visual_statuses, _last_block)
		if _character_tex != null:
			_character_tex.visible = false
	else:
		if _ironclad_rig != null:
			_ironclad_rig.visible = false
		if _character_tex != null:
			_character_tex.visible = true


func set_hero_appearance(body_tex_path: String, accent_color: Color, chroma_key_mode: int = 0) -> void:
	## Phase 7.1 & Phase 19.1：按所选角色动态切换全身外观；铁甲战士自动启用《杀戮尖塔 2》14 关节分层骨骼网格模型！
	if _character_tex != null and not body_tex_path.is_empty() and ResourceLoader.exists(body_tex_path):
		_character_tex.texture = load(body_tex_path)
	_sync_skeletal_rig_mode(body_tex_path)
	if _standee_mat != null:
		_standee_mat.set_shader_parameter("key_mode", chroma_key_mode)
		if body_tex_path.ends_with(".svg") or body_tex_path.ends_with(".png"):
			_standee_mat.set_shader_parameter("key_threshold", 2.0)
		elif chroma_key_mode == 2:
			_standee_mat.set_shader_parameter("key_threshold", 0.08)
			_standee_mat.set_shader_parameter("key_softness", 0.10)
		else:
			_standee_mat.set_shader_parameter("key_threshold", 0.11 if chroma_key_mode == 1 else 0.10)
			_standee_mat.set_shader_parameter("key_softness", 0.12)
		_standee_mat.set_shader_parameter("rim_color", accent_color.lightened(0.55))
		_standee_mat.set_shader_parameter("rim_strength", 0.30 if chroma_key_mode == 2 else 0.28)
		_standee_mat.set_shader_parameter("brightness_boost", 1.10 if chroma_key_mode == 2 else 1.07)
		_standee_mat.set_shader_parameter("saturation_boost", 1.12 if chroma_key_mode == 2 else 1.10)
		_standee_mat.set_shader_parameter("shadow_lift", 0.015 if chroma_key_mode == 2 else 0.025)
	if _hp_bar_frame_style != null:
		_hp_bar_frame_style.border_color = accent_color.lightened(0.15)


func play_melee_heavy_slam(dir_x: float, glow_col: Color = Color(1.0, 0.45, 0.22, 1.0)) -> void:
	## 重装巨锤/重击大牌专属动作：沉蹲蓄力 -> 高高跃起腾空(-56px) -> 凌厉俯冲猛砸震地 -> 沉稳回位
	if _visual_pivot == null or _death_anim_played:
		return
	if has_ironclad_spine_rig():
		_kill_motion_tween()
		_visual_pivot.position = Vector2(6.0, 0.0)
		_visual_pivot.rotation_degrees = 0.0
		_visual_pivot.scale = Vector2.ONE
		_ironclad_rig.play_heavy_slam(dir_x)
		return
	if not is_inside_tree():
		return
	_kill_motion_tween()
	var base_pos := Vector2(6.0, 0.0)
	_visual_pivot.pivot_offset = Vector2(_visual_pivot.size.x * 0.5, _visual_pivot.size.y * 0.90)
	_trigger_flash(glow_col, 0.55, 0.36)
	_motion_tween = create_tween()
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(-18.0 * dir_x, 12.0), 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.12, 0.86), 0.09)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(46.0 * dir_x, -56.0), 0.13).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", -9.0 * dir_x, 0.13)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(0.92, 1.12), 0.13)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(96.0 * dir_x, 8.0), 0.10).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 14.0 * dir_x, 0.10)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.14, 0.88), 0.10)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 0.0, 0.34)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.34)


func play_melee_flash_dash(dir_x: float, glow_col: Color = Color(1.0, 0.28, 0.45, 1.0)) -> void:
	## 浪人瞬影斩/背刺/刺杀/终结技专属动作：压低伏身化影(半透明瞬闪) -> 136px 极速折返穿刺 -> 利落收刀归位
	if _visual_pivot == null or _death_anim_played:
		return
	if has_ironclad_spine_rig():
		_kill_motion_tween()
		_visual_pivot.position = Vector2(6.0, 0.0)
		_visual_pivot.rotation_degrees = 0.0
		_visual_pivot.scale = Vector2.ONE
		_ironclad_rig.play_flash_dash(dir_x)
		return
	if not is_inside_tree():
		return
	_kill_motion_tween()
	var base_pos := Vector2(6.0, 0.0)
	_visual_pivot.pivot_offset = Vector2(_visual_pivot.size.x * 0.5, _visual_pivot.size.y * 0.88)
	_trigger_flash(glow_col, 0.72, 0.30)
	_motion_tween = create_tween()
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(-26.0 * dir_x, 10.0), 0.07).set_trans(Tween.TRANS_QUAD)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 11.0 * dir_x, 0.07)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.14, 0.86), 0.07)
	_motion_tween.parallel().tween_property(_character_tex, "modulate:a", 0.45, 0.07)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(136.0 * dir_x, -16.0), 0.09).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 16.0 * dir_x, 0.09)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.18, 0.90), 0.09)
	_motion_tween.parallel().tween_property(_character_tex, "modulate:a", 1.0, 0.09)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 0.0, 0.28)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.28)


func play_special_card_action(special_kind: String, glow_col: Color = Color(1.0, 0.84, 0.28, 1.0)) -> void:
	## 特殊卡牌专属演出动作：形态/强能力觉醒(form_awaken)、全屏旋风核弹(aoe_whirl)、血祭献祭(blood_ritual)
	if _visual_pivot == null or _death_anim_played:
		return
	if has_ironclad_spine_rig():
		_kill_motion_tween()
		_visual_pivot.position = Vector2(6.0, 0.0)
		_visual_pivot.rotation_degrees = 0.0
		_visual_pivot.scale = Vector2.ONE
		match special_kind:
			"form_awaken":
				_ironclad_rig.play_power_roar()
			"aoe_whirl":
				_ironclad_rig.play_whirlwind_aoe()
			"blood_ritual":
				_ironclad_rig.play_blood_pact()
			_:
				_ironclad_rig.play_cast_skill(true)
		return
	if not is_inside_tree():
		return
	_kill_motion_tween()
	var base_pos := Vector2(6.0, 0.0)
	var fwd_dir: float = 1.0 if is_player_unit else -1.0
	_visual_pivot.pivot_offset = Vector2(_visual_pivot.size.x * 0.5, _visual_pivot.size.y * 0.88)

	match special_kind:
		"form_awaken":
			_trigger_flash(glow_col, 0.95, 0.62)
			_motion_tween = create_tween()
			_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(0.0, -44.0), 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.15, 1.18), 0.22).set_trans(Tween.TRANS_BACK)
			_motion_tween.tween_interval(0.14)
			_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.30)
		"aoe_whirl":
			_trigger_flash(glow_col, 0.82, 0.44)
			_motion_tween = create_tween()
			_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(54.0 * fwd_dir, -40.0), 0.13).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", -18.0 * fwd_dir, 0.13)
			_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.12, 1.06), 0.13)
			_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(92.0 * fwd_dir, -12.0), 0.11)
			_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 18.0 * fwd_dir, 0.11)
			_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 0.0, 0.30)
			_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.30)
		"blood_ritual":
			_trigger_flash(Color(1.0, 0.18, 0.26, 1.0), 0.90, 0.48)
			_motion_tween = create_tween()
			_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(-8.0 * fwd_dir, 10.0), 0.08)
			_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(0.92, 1.08), 0.08)
			_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(8.0 * fwd_dir, -22.0), 0.12).set_trans(Tween.TRANS_EXPO)
			_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.12, 1.12), 0.12)
			_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.26).set_trans(Tween.TRANS_BACK)
			_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.26)
		_:
			play_cast_motion(true)


func _trigger_flash(col: Color, peak: float, duration: float) -> void:
	if _standee_mat == null:
		return
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_standee_mat.set_shader_parameter("flash_color", col)
	_standee_mat.set_shader_parameter("hit_flash", peak)
	_flash_tween = create_tween()
	_flash_tween.tween_method(
		func(v: float) -> void: _standee_mat.set_shader_parameter("hit_flash", v),
		peak,
		0.0,
		duration
	)


func play_ranged_attack(dir_x: float, glow_col: Color = Color(0.55, 0.92, 1.0, 1.0)) -> void:
	## 远程英雄专属动作：立定微后仰蓄力释放 -> 瞬发微前倾 + 武器主题光晕脉冲 -> 后坐力弹性归位（与近战 88px 冲锋鲜明区分！）
	if _visual_pivot == null or _death_anim_played:
		return
	if has_ironclad_spine_rig():
		_ironclad_rig.play_attack_slash(dir_x)
		return
	if not is_inside_tree():
		return
	_kill_motion_tween()
	var base_pos := Vector2(6.0, 0.0)
	_visual_pivot.pivot_offset = Vector2(_visual_pivot.size.x * 0.5, _visual_pivot.size.y * 0.88)
	if _standee_mat != null:
		if _flash_tween != null and _flash_tween.is_valid():
			_flash_tween.kill()
		_standee_mat.set_shader_parameter("flash_color", glow_col)
		_standee_mat.set_shader_parameter("hit_flash", 0.65)
		_flash_tween = create_tween()
		_flash_tween.tween_method(
			func(v: float) -> void: _standee_mat.set_shader_parameter("hit_flash", v),
			0.65,
			0.0,
			0.34
		)
	_motion_tween = create_tween()
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(-16.0 * dir_x, -10.0), 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", -6.0 * dir_x, 0.11)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(0.95, 1.08), 0.11)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(18.0 * dir_x, -6.0), 0.10).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 4.0 * dir_x, 0.10)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.06, 0.96), 0.10)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 0.0, 0.28)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.28)


func play_attack_lunge(dir_x: float) -> void:
	if _visual_pivot == null or _death_anim_played:
		return
	if has_ironclad_spine_rig():
		_kill_motion_tween()
		_visual_pivot.position = Vector2(6.0, 0.0)
		_visual_pivot.rotation_degrees = 0.0
		_visual_pivot.scale = Vector2.ONE
		_ironclad_rig.play_attack_slash(dir_x)
		return
	if not is_inside_tree():
		return
	_kill_motion_tween()
	var base_pos := Vector2(6.0, 0.0)
	_visual_pivot.pivot_offset = Vector2(_visual_pivot.size.x * 0.5, _visual_pivot.size.y * 0.88)
	_motion_tween = create_tween()
	# 动作一【攻击】：蓄力压低后撤 -> 凌厉前扑劈斩 -> 弹性归位
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(-24.0 * dir_x, 4.0), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", -7.0 * dir_x, 0.10)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.06, 0.93), 0.10)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(88.0 * dir_x, -12.0), 0.14).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 10.0 * dir_x, 0.14)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(0.94, 1.07), 0.14)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 0.0, 0.34)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.34)


func play_defend_stance() -> void:
	## 动作二【防御举盾】：沉稳下蹲收拢架势 + 冰蓝护盾轮廓辉光 + 稳重弹起归位
	if _visual_pivot == null or _death_anim_played:
		return
	if has_ironclad_spine_rig():
		_kill_motion_tween()
		_visual_pivot.position = Vector2(6.0, 0.0)
		_visual_pivot.rotation_degrees = 0.0
		_visual_pivot.scale = Vector2.ONE
		_ironclad_rig.play_defend_brace()
		return
	if not is_inside_tree():
		return
	_kill_motion_tween()
	var base_pos := Vector2(6.0, 0.0)
	var back_dir: float = -1.0 if is_player_unit else 1.0
	_visual_pivot.pivot_offset = Vector2(_visual_pivot.size.x * 0.5, _visual_pivot.size.y * 0.92)

	if _standee_mat != null:
		if _flash_tween != null and _flash_tween.is_valid():
			_flash_tween.kill()
		_standee_mat.set_shader_parameter("flash_color", Color(0.38, 0.86, 1.0, 1.0))
		_standee_mat.set_shader_parameter("hit_flash", 0.72)
		_flash_tween = create_tween()
		_flash_tween.tween_method(
			func(v: float) -> void: _standee_mat.set_shader_parameter("hit_flash", v),
			0.72,
			0.0,
			0.38
		)

	_motion_tween = create_tween()
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(10.0 * back_dir, 14.0), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.14, 0.85), 0.12)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", -5.0 * back_dir, 0.12)
	_motion_tween.tween_interval(0.10)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.24)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 0.0, 0.24)


func play_cast_motion(is_power: bool = false) -> void:
	## 动作三【施法/释放技能与能力】：昂首悬浮升腾蓄能 + 璀璨金/紫奥术辉光 + 释放微震落地回位
	if _visual_pivot == null or _death_anim_played:
		return
	if has_ironclad_spine_rig():
		_kill_motion_tween()
		_visual_pivot.position = Vector2(6.0, 0.0)
		_visual_pivot.rotation_degrees = 0.0
		_visual_pivot.scale = Vector2.ONE
		_ironclad_rig.play_cast_skill(is_power)
		return
	if not is_inside_tree():
		return
	_kill_motion_tween()
	var base_pos := Vector2(6.0, 0.0)
	var fwd_dir: float = 1.0 if is_player_unit else -1.0
	var lift_y: float = -30.0 if is_power else -20.0
	_visual_pivot.pivot_offset = Vector2(_visual_pivot.size.x * 0.5, _visual_pivot.size.y * 0.88)

	if _standee_mat != null:
		if _flash_tween != null and _flash_tween.is_valid():
			_flash_tween.kill()
		var glow_col: Color = Color(1.0, 0.86, 0.30, 1.0) if is_power else Color(0.84, 0.52, 1.0, 1.0)
		_standee_mat.set_shader_parameter("flash_color", glow_col)
		_standee_mat.set_shader_parameter("hit_flash", 0.88 if is_power else 0.72)
		_flash_tween = create_tween()
		_flash_tween.tween_method(
			func(v: float) -> void: _standee_mat.set_shader_parameter("hit_flash", v),
			0.88 if is_power else 0.72,
			0.0,
			0.48 if is_power else 0.36
		)

	_motion_tween = create_tween()
	# 1. 昂首浮空挺拔蓄能
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(-8.0 * fwd_dir, lift_y), 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(0.92, 1.13 if is_power else 1.09), 0.16)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", -6.0 * fwd_dir, 0.16)
	# 2. 施法瞬间向前释能脉冲
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(18.0 * fwd_dir, lift_y * 0.45), 0.11).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.08, 0.96), 0.11)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 5.0 * fwd_dir, 0.11)
	# 3. 优雅落地回位
	_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.28)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 0.0, 0.28)


func play_hit_shake(heavy: bool = false, flash_color: Color = Color(1.0, 0.96, 0.92, 1.0), is_blocked: bool = false) -> void:
	## 差异化受击动作：格挡弹开(稳住微缩盾闪) / 轻伤(急促后仰白闪) / 重伤(大幅踉跄倾倒15度+猩红重闪)
	if _visual_pivot == null or _death_anim_played:
		return
	if has_ironclad_spine_rig():
		_kill_motion_tween()
		_visual_pivot.position = Vector2(6.0, 0.0)
		_visual_pivot.rotation_degrees = 0.0
		_visual_pivot.scale = Vector2.ONE
		_ironclad_rig.play_hit_react(heavy, is_blocked)
		return
	if not is_inside_tree():
		return
	_kill_motion_tween()
	var base_pos := Vector2(6.0, 0.0)
	var knock_dir: float = -1.0 if is_player_unit else 1.0
	_visual_pivot.pivot_offset = Vector2(_visual_pivot.size.x * 0.5, _visual_pivot.size.y * 0.88)

	_motion_tween = create_tween()
	if is_blocked:
		# 格挡成功：原地沉身稳稳顶住，绝不被击退摇晃
		_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(6.0 * knock_dir, 6.0), 0.06)
		_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.08, 0.92), 0.06)
		_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.16)
		_trigger_flash(flash_color, 0.65, 0.22)
		return

	var amp: float = 28.0 if heavy else 15.0
	var tilt: float = (15.0 if heavy else 7.5) * knock_dir
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(amp * knock_dir, -8.0 if heavy else -4.0), 0.07)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", tilt, 0.07)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.12 if heavy else 1.06, 0.85 if heavy else 0.93), 0.07)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(-amp * 0.55 * knock_dir, 4.0), 0.09)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", -tilt * 0.35, 0.09)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(0.95, 1.05), 0.09)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(amp * 0.30 * knock_dir, -2.0), 0.08)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", tilt * 0.18, 0.08)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_motion_tween.parallel().tween_property(_visual_pivot, "rotation_degrees", 0.0, 0.16)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2.ONE, 0.16)

	_trigger_flash(flash_color, 0.95 if heavy else 0.78, 0.36 if heavy else 0.24)


func play_death_animation() -> void:
	## 英雄与怪物专属死亡倒地消散演出（约 0.98 秒）：剧烈猩红爆闪震颤 -> 仰倒下沉萎缩 -> 余烬灰化消散
	if _death_anim_played or _visual_pivot == null:
		return
	if has_ironclad_spine_rig():
		_death_anim_played = true
		_kill_motion_tween()
		if _intent_badge != null:
			_intent_badge.visible = false
		_visual_pivot.position = Vector2(6.0, 0.0)
		_visual_pivot.rotation_degrees = 0.0
		_visual_pivot.scale = Vector2.ONE
		_ironclad_rig.play_death_collapse()
		return
	if not is_inside_tree():
		return
	_death_anim_played = true
	_kill_motion_tween()
	if _intent_badge != null:
		_intent_badge.visible = false
	var base_pos := Vector2(6.0, 0.0)
	var fall_dir: float = -1.0 if is_player_unit else 1.0
	_visual_pivot.pivot_offset = Vector2(_visual_pivot.size.x * 0.5, _visual_pivot.size.y * 0.90)

	if _standee_mat != null:
		if _flash_tween != null and _flash_tween.is_valid():
			_flash_tween.kill()
		_standee_mat.set_shader_parameter("flash_color", Color(1.0, 0.28, 0.24, 1.0))
		_standee_mat.set_shader_parameter("hit_flash", 1.0)
		_flash_tween = create_tween()
		_flash_tween.tween_method(
			func(v: float) -> void: _standee_mat.set_shader_parameter("hit_flash", v),
			1.0,
			0.0,
			0.55
		)

	_motion_tween = create_tween()
	# 1. 濒死三连剧烈震颤（0.24s）
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(18.0 * fall_dir, -6.0), 0.06)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(-14.0 * fall_dir, 4.0), 0.06)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos + Vector2(12.0 * fall_dir, -3.0), 0.06)
	_motion_tween.tween_property(_visual_pivot, "position", base_pos, 0.06)
	# 2. 向后仰倒下沉并余烬淡出（0.74s）
	_motion_tween.tween_property(_visual_pivot, "rotation_degrees", 32.0 * fall_dir, 0.74).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_motion_tween.parallel().tween_property(_visual_pivot, "position", base_pos + Vector2(28.0 * fall_dir, 46.0), 0.74).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_motion_tween.parallel().tween_property(_visual_pivot, "scale", Vector2(1.08, 0.45), 0.74).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_motion_tween.parallel().tween_property(_character_tex, "modulate", Color(0.28, 0.14, 0.16, 0.0), 0.74).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func has_standee_shader() -> bool:
	return _standee_mat != null


func _kill_motion_tween() -> void:
	if _motion_tween != null and _motion_tween.is_valid():
		_motion_tween.kill()


func _on_stage_gui_input(event: InputEvent) -> void:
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
	bg.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


class _GroundShadow extends Control:
	var _show_ring: bool = false
	var _locked: bool = false
	var _pulse_t: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_lock_ring(show_ring: bool, locked: bool) -> void:
		_show_ring = show_ring
		_locked = locked
		queue_redraw()

	func _process(delta: float) -> void:
		if _show_ring:
			_pulse_t += delta * 6.0
			queue_redraw()

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.5)
		# 双层柔和椭圆地面阴影，让角色稳稳立足尖塔石板
		_draw_ellipse(c, 92.0, 15.0, Color(0.0, 0.0, 0.0, 0.34))
		_draw_ellipse(c, 68.0, 10.5, Color(0.0, 0.0, 0.0, 0.56))
		if _show_ring:
			var pulse: float = 1.0 + 0.05 * sin(_pulse_t)
			var col: Color = Color(0.96, 0.22, 0.22, 0.90) if _locked else Color(0.96, 0.68, 0.14, 0.72)
			_draw_ellipse_outline(c, 96.0 * pulse, 16.0 * pulse, col, 3.0 if _locked else 2.2)

	func _draw_ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(28):
			var a: float = (TAU / 28.0) * float(i)
			pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pts, col)

	func _draw_ellipse_outline(c: Vector2, rx: float, ry: float, col: Color, width: float) -> void:
		var pts := PackedVector2Array()
		for i in range(29):
			var a: float = (TAU / 28.0) * float(i)
			pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, width, false)


class _TargetBrackets extends Control:
	var _active: bool = false
	var _locked: bool = false
	var _pulse_t: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_state(active: bool, locked: bool) -> void:
		_active = active
		_locked = locked
		queue_redraw()

	func _process(delta: float) -> void:
		if _active:
			_pulse_t += delta * 6.5
			queue_redraw()

	func _draw() -> void:
		if not _active:
			return
		var inset: float = (16.0 + 4.5 * sin(_pulse_t)) if _locked else 10.0
		var col: Color = Color("#ef4444") if _locked else Color(0.98, 0.72, 0.18, 0.85)
		var arm: float = 28.0 if _locked else 22.0
		var w: float = 4.5 if _locked else 3.0
		var x0: float = inset
		var y0: float = inset
		var x1: float = size.x - inset
		var y1: float = size.y - inset - 10.0

		# 四个锐利瞄准角括号
		draw_polyline(PackedVector2Array([Vector2(x0, y0 + arm), Vector2(x0, y0), Vector2(x0 + arm, y0)]), col, w, false)
		draw_polyline(PackedVector2Array([Vector2(x1 - arm, y0), Vector2(x1, y0), Vector2(x1, y0 + arm)]), col, w, false)
		draw_polyline(PackedVector2Array([Vector2(x0, y1 - arm), Vector2(x0, y1), Vector2(x0 + arm, y1)]), col, w, false)
		draw_polyline(PackedVector2Array([Vector2(x1 - arm, y1), Vector2(x1, y1), Vector2(x1, y1 - arm)]), col, w, false)


class _ShieldBlockBadge extends Control:
	var _lbl: Label = null

	func _init() -> void:
		custom_minimum_size = Vector2(22, 24)
		size = Vector2(22, 24)
		pivot_offset = Vector2(11, 12)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

		_lbl = Label.new()
		_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lbl.add_theme_font_size_override("font_size", 11)
		_lbl.add_theme_color_override("font_color", Color("#ffffff"))
		_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
		_lbl.add_theme_constant_override("outline_size", 3)
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)

	func set_block_value(v: int) -> void:
		_lbl.text = str(v)

	func pulse() -> void:
		if not is_inside_tree():
			return
		scale = Vector2(1.42, 1.42)
		var tw: Tween = create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func _draw() -> void:
		var c := Vector2(11, 12)
		var poly := PackedVector2Array([
			c + Vector2(0, -10),
			c + Vector2(9, -6),
			c + Vector2(7, 4),
			c + Vector2(0, 11),
			c + Vector2(-7, 4),
			c + Vector2(-9, -6)
		])
		draw_colored_polygon(poly, Color("#0284c7"))
		var outline := PackedVector2Array(poly)
		outline.append(poly[0])
		draw_polyline(outline, Color("#bae6fd"), 1.8, false)


class _ImpaledArrowOverlay extends Control:
	## 怪物躯干上真实斜插的愚者实体翠金羽箭 + 3 击自动震落刻度星
	var _arrow_count: int = 0
	var _hit_counter: int = 0
	var _time: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func set_impaled_state(arrow_count: int, hit_counter: int) -> void:
		var prev: int = _arrow_count
		_arrow_count = maxi(0, arrow_count)
		_hit_counter = maxi(0, hit_counter)
		visible = (_arrow_count > 0)
		if visible and (_arrow_count != prev or true):
			queue_redraw()

	func _process(delta: float) -> void:
		if not visible or _arrow_count <= 0:
			return
		_time += delta * 3.4
		queue_redraw()

	func _draw() -> void:
		if _arrow_count <= 0:
			return
		var center := Vector2(size.x * 0.44, size.y * 0.50)
		var show_n: int = mini(_arrow_count, 3)
		for i in range(show_n):
			var y_off: float = (float(i) - float(show_n - 1) * 0.5) * 18.0
			var x_off: float = float(i) * -5.0
			var ang: float = -0.42 + float(i) * 0.11 + sin(_time + float(i)) * 0.025
			var wound_pt: Vector2 = center + Vector2(x_off + 12.0, y_off + 4.0)
			var dir := Vector2(cos(ang), sin(ang)) # 从左上斜向右下钉入怪物躯干
			var perp := Vector2(-dir.y, dir.x)
			var tail_pt: Vector2 = wound_pt - dir * 56.0

			# 1. 伤口钉入处微红裂星光点
			draw_circle(wound_pt, 6.5, Color(0.96, 0.24, 0.28, 0.42))
			draw_circle(wound_pt, 3.2, Color("#fef08a"))

			# 2. 金色箭杆 + 深色描边（确保在任何怪物立绘上都清晰醒目）
			draw_line(tail_pt, wound_pt, Color(0.04, 0.05, 0.08, 0.92), 6.0, false)
			draw_line(tail_pt, wound_pt, Color("#fbbf24"), 3.2, false)

			# 3. 半没入躯干的锐利金箭簇倒刺
			var barb_l: Vector2 = wound_pt - dir * 11.0 + perp * 6.5
			var barb_r: Vector2 = wound_pt - dir * 11.0 - perp * 6.5
			draw_colored_polygon(PackedVector2Array([wound_pt + dir * 4.0, barb_l, barb_r]), Color("#fef08a"))

			# 4. 箭尾双侧翠绿尾羽（与愚者箭袋羽箭同款配色）
			var f_front: Vector2 = tail_pt + dir * 15.0
			var f_mid: Vector2 = tail_pt + dir * 3.0
			var fletch_top := PackedVector2Array([f_front, tail_pt + perp * 10.5 - dir * 3.0, f_mid - dir * 4.0])
			var fletch_bot := PackedVector2Array([f_front, tail_pt - perp * 10.5 - dir * 3.0, f_mid - dir * 4.0])
			draw_colored_polygon(fletch_top, Color("#34d399"))
			draw_colored_polygon(fletch_bot, Color("#059669"))
			draw_line(f_front, tail_pt - dir * 3.0, Color("#ecfdf5"), 1.5, false)

		# 5. 箭尾旁悬浮的「3 击震落」进度刻度（打满 3 下自动震落飞回箭袋！）
		var hits_mod: int = _hit_counter % 3
		var badge_origin: Vector2 = center + Vector2(-46.0, -34.0)
		draw_rect(Rect2(badge_origin.x - 4.0, badge_origin.y - 8.0, 42.0, 16.0), Color(0.05, 0.08, 0.14, 0.84), true)
		draw_rect(Rect2(badge_origin.x - 4.0, badge_origin.y - 8.0, 42.0, 16.0), Color("#34d399"), false, 1.2)
		for k in range(3):
			var sc := badge_origin + Vector2(6.5 + float(k) * 12.0, 0.0)
			var lit: bool = (k < hits_mod)
			var d_pts := PackedVector2Array([
				sc + Vector2(0, -4.5), sc + Vector2(4.2, 0),
				sc + Vector2(0, 4.5), sc + Vector2(-4.2, 0)
			])
			draw_colored_polygon(d_pts, Color("#fde047") if lit else Color(0.28, 0.36, 0.48, 0.85))
		var font: Font = ThemeDB.fallback_font
		if _arrow_count > 1 and font != null:
			draw_string(font, badge_origin + Vector2(40.0, 5.0), "×%d" % _arrow_count, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#fef08a"))
