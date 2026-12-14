class_name IroncladSpineRig
extends Control

## 《杀戮尖塔 2》（Slay the Spire 2）Spine 2D 级分层骨骼网格与全动作打击特效模型 —— 【铁甲战士（The Ironclad）】
## 核心建模与动画技术：
## 1) 12 独立高精度厚涂手绘部件 + 14 关节解剖骨骼树 + 双腿两连杆解析 IK（双靴稳钉地面，深蹲蓄力真实屈膝不滑步）；
## 2) 6 段脊骨物理惯性蒙皮的残破焦边猩红披风柔性变形网格（随峡谷风波、深呼吸与冲锋加速度实时流体摆动）；
## 3) 全套 8 大战斗动作状态机：沉重错位呼吸待机、踏步拧腰斜劈、深蹲腾空双手过顶千钧重砸、360° 旋风横扫、
##    双臂横剑铁壁招架、恶魔觉醒咆哮、血契撕裂献祭、关节后折受击硬直（含横剑弹反）与插剑单膝跪地战死；
## 4) 剑刃真实空间轨迹采样双层新月刀光带 + 45ms/65ms 命中顿帧（Hitstop）+ 重力抛物线锻铁火星 + 恶魔形态常驻魔焰余烬。
## 全程严禁 antialiased=true，100% 兼容 Godot 4.3 GL Compatibility（移动端 WebGL2 / Android APK）。

enum AnimState {
	IDLE,
	ATTACK_SLASH,
	ATTACK_HEAVY_SLAM,
	ATTACK_FLASH_DASH,
	ATTACK_WHIRLWIND,
	DEFEND_BRACE,
	CAST_SKILL,
	POWER_ROAR,
	BLOOD_PACT,
	HIT_BLOCKED,
	HIT_LIGHT,
	HIT_HEAVY,
	DEATH
}

const RIG_ASSET_DIR: String = "res://assets/art/ironclad_rig/"
const THIGH_LEN: float = 88.0
const SHIN_LEN: float = 122.0

var _state: AnimState = AnimState.IDLE
var _state_time: float = 0.0
var _state_dur: float = 0.0
var _idle_time: float = 0.0
var _hitstop_left: float = 0.0
var _dir_x: float = 1.0

# 恶魔契约觉醒强度（0.0 = 常态，1.0 = 力量>=3 / 恶魔形态 / 燃烧 / 腐化开启常驻魔焰）
var _demon_intensity: float = 0.0
var _target_demon_intensity: float = 0.0
var _has_active_block: bool = false

# 打击闪光与剑身熔岩附魔热度
var _flash_alpha: float = 0.0
var _flash_color: Color = Color.WHITE
var _blade_heat: float = 0.0
var _shield_phantom_alpha: float = 0.0
var _ground_crack_alpha: float = 0.0

# 物理次级随动状态（披风风速惯性、重肩甲滞后角、水平速度估计）
var _prev_pelvis_x: float = 0.0
var _pelvis_vel_x: float = 0.0
var _cape_wind_surge: float = 0.0
var _pauldron_lag_deg: float = 0.0
var _prev_shoulder_deg: float = 0.0
var _impact_fired_in_state: bool = false

# 骨骼节点树
var _scale_root: Node2D = null
var _back_fx_layer: _BackRigCanvas = null
var _front_fx_layer: _FrontRigCanvas = null

var _pelvis_bone: Node2D = null
var _back_hip: Node2D = null
var _back_knee: Node2D = null
var _front_hip: Node2D = null
var _front_knee: Node2D = null

var _torso_bone: Node2D = null
var _back_shoulder: Node2D = null
var _back_elbow: Node2D = null
var _head_bone: Node2D = null
var _front_shoulder: Node2D = null
var _front_pauldron: Node2D = null
var _front_elbow: Node2D = null
var _weapon_bone: Node2D = null

var _blade_base_marker: Marker2D = null
var _blade_tip_marker: Marker2D = null
var _eye_left_marker: Marker2D = null
var _eye_right_marker: Marker2D = null
var _cape_anchor_left: Marker2D = null
var _cape_anchor_right: Marker2D = null

var _part_sprites: Array[Sprite2D] = []
var _slash_samples: Array[Dictionary] = [] # {base: Vector2, tip: Vector2, age: float, max_age: float, heavy: bool}
var _sparks: Array[Dictionary] = []        # {pos: Vector2, vel: Vector2, age: float, life: float, size: float, col: Color, gravity: float}
var _embers: Array[Dictionary] = []        # 常驻恶魔余烬粒子
var _ember_spawn_accum: float = 0.0
var _cape_nodes: Array[Vector2] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false
	_build_skeleton()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_sync_viewport_transform()


func get_current_anim_state() -> int:
	return int(_state)


func get_part_count() -> int:
	return _part_sprites.size()


func is_demon_aura_active() -> bool:
	return _target_demon_intensity >= 0.45


func sync_combat_statuses(statuses: Dictionary, current_block: int = 0) -> void:
	## 根据铁甲战士当前战斗增益（恶魔形态 / 力量 / 撕裂 / 腐化 / 地狱火）自动激活《杀戮尖塔 2》契约魔焰常驻质感
	_has_active_block = (current_block > 0)
	var str_v: int = int(statuses.get("strength", 0))
	var has_demon: bool = (
		int(statuses.get("demon_form", 0)) > 0
		or int(statuses.get("corruption", 0)) > 0
		or int(statuses.get("inferno", 0)) > 0
		or int(statuses.get("juggernaut", 0)) > 0
	)
	if has_demon:
		_target_demon_intensity = 1.0
	elif str_v >= 4:
		_target_demon_intensity = clampf(0.55 + float(str_v - 4) * 0.08, 0.55, 1.0)
	elif str_v >= 2 or int(statuses.get("rupture", 0)) > 0 or int(statuses.get("rage", 0)) > 0:
		_target_demon_intensity = 0.38
	else:
		_target_demon_intensity = 0.0


## === 对齐 UnitStageCard 的全套战斗动作触发接口 ===

func play_attack_slash(dir_x: float = 1.0) -> void:
	_dir_x = 1.0 if dir_x >= 0.0 else -1.0
	_enter_state(AnimState.ATTACK_SLASH, 0.52)
	_blade_heat = maxf(_blade_heat, 0.45)


func play_heavy_slam(dir_x: float = 1.0) -> void:
	_dir_x = 1.0 if dir_x >= 0.0 else -1.0
	_enter_state(AnimState.ATTACK_HEAVY_SLAM, 0.68)
	_blade_heat = 1.0
	_trigger_rig_flash(Color(1.0, 0.48, 0.18, 1.0), 0.42)


func play_flash_dash(dir_x: float = 1.0) -> void:
	_dir_x = 1.0 if dir_x >= 0.0 else -1.0
	_enter_state(AnimState.ATTACK_FLASH_DASH, 0.44)
	_blade_heat = maxf(_blade_heat, 0.62)


func play_whirlwind_aoe() -> void:
	_enter_state(AnimState.ATTACK_WHIRLWIND, 0.58)
	_blade_heat = 0.95
	_trigger_rig_flash(Color(1.0, 0.55, 0.16, 1.0), 0.48)


func play_defend_brace() -> void:
	_enter_state(AnimState.DEFEND_BRACE, 0.50)
	_shield_phantom_alpha = 1.0
	_trigger_rig_flash(Color(0.45, 0.85, 1.0, 1.0), 0.35)
	_spawn_sparks(Vector2(66.0, -196.0), 8, Color("#7dd3fc"), 140.0, 260.0)


func play_cast_skill(is_power: bool = false) -> void:
	if is_power:
		play_power_roar()
	else:
		_enter_state(AnimState.CAST_SKILL, 0.46)
		_trigger_rig_flash(Color(1.0, 0.72, 0.28, 1.0), 0.38)
		_spawn_sparks(Vector2(12.0, -210.0), 10, Color("#fde047"), 110.0, 180.0)


func play_power_roar() -> void:
	_enter_state(AnimState.POWER_ROAR, 0.64)
	_blade_heat = 1.0
	_trigger_rig_flash(Color(1.0, 0.36, 0.16, 1.0), 0.65)
	_spawn_sparks(Vector2(0.0, -190.0), 18, Color("#fb923c"), 190.0, 240.0)


func play_blood_pact() -> void:
	_enter_state(AnimState.BLOOD_PACT, 0.54)
	_blade_heat = maxf(_blade_heat, 0.75)
	_trigger_rig_flash(Color(1.0, 0.16, 0.24, 1.0), 0.68)
	_spawn_sparks(Vector2(18.0, -220.0), 16, Color("#f43f5e"), 175.0, 290.0)


func play_hit_react(heavy: bool = false, is_blocked: bool = false) -> void:
	if _state == AnimState.DEATH:
		return
	if is_blocked:
		_enter_state(AnimState.HIT_BLOCKED, 0.30)
		_shield_phantom_alpha = 0.92
		_hitstop_left = 0.032
		_trigger_rig_flash(Color(0.72, 0.94, 1.0, 1.0), 0.50)
		_spawn_sparks(Vector2(72.0, -198.0), 12, Color("#fef08a"), 220.0, 420.0)
	elif heavy:
		_enter_state(AnimState.HIT_HEAVY, 0.46)
		_hitstop_left = 0.045
		_trigger_rig_flash(Color(1.0, 0.26, 0.24, 1.0), 0.88)
		_spawn_sparks(Vector2(-12.0, -200.0), 14, Color("#fb7185"), 210.0, 380.0)
		_spawn_foot_dust(Vector2(-28.0, -4.0), 6)
	else:
		_enter_state(AnimState.HIT_LIGHT, 0.32)
		_hitstop_left = 0.025
		_trigger_rig_flash(Color(1.0, 0.96, 0.90, 1.0), 0.72)
		_spawn_foot_dust(Vector2(-18.0, -4.0), 4)


func play_death_collapse() -> void:
	_enter_state(AnimState.DEATH, 0.98)
	_hitstop_left = 0.055
	_trigger_rig_flash(Color(1.0, 0.22, 0.18, 1.0), 0.95)
	_spawn_sparks(Vector2(0.0, -180.0), 18, Color("#ef4444"), 180.0, 340.0)


func reset_to_idle() -> void:
	_state = AnimState.IDLE
	_state_time = 0.0
	_hitstop_left = 0.0
	modulate = Color.WHITE
	_apply_pose(0.0)


## === 14 关节分层骨骼树搭建 ===

func _build_skeleton() -> void:
	_scale_root = Node2D.new()
	add_child(_scale_root)

	_back_fx_layer = _BackRigCanvas.new(self)
	_back_fx_layer.z_index = -10
	_scale_root.add_child(_back_fx_layer)

	# 1. 腰胯根关节 (Pelvis Root)
	_pelvis_bone = Node2D.new()
	_pelvis_bone.position = Vector2(0.0, -214.0)
	_scale_root.add_child(_pelvis_bone)

	# 2. 远侧左腿（Hip -> Knee -> Boot）
	_back_hip = Node2D.new()
	_back_hip.position = Vector2(-22.0, 12.0)
	_back_hip.z_index = -4
	_pelvis_bone.add_child(_back_hip)
	_add_part_sprite(_back_hip, "back_thigh.svg", Vector2(-48.0, -22.0), Color(0.84, 0.82, 0.88, 1.0))

	_back_knee = Node2D.new()
	_back_knee.position = Vector2(4.0, THIGH_LEN)
	_back_hip.add_child(_back_knee)
	_add_part_sprite(_back_knee, "back_shin_boot.svg", Vector2(-46.0, -22.0), Color(0.84, 0.82, 0.88, 1.0))

	# 3. 近侧右腿（Hip -> Knee -> Boot）
	_front_hip = Node2D.new()
	_front_hip.position = Vector2(20.0, 10.0)
	_front_hip.z_index = -1
	_pelvis_bone.add_child(_front_hip)
	_add_part_sprite(_front_hip, "front_thigh.svg", Vector2(-48.0, -24.0))

	_front_knee = Node2D.new()
	_front_knee.position = Vector2(4.0, THIGH_LEN)
	_front_hip.add_child(_front_knee)
	_add_part_sprite(_front_knee, "front_shin_boot.svg", Vector2(-46.0, -22.0))

	# 腰带与草摺护胯贴图覆盖在双腿髋球之上
	_add_part_sprite(_pelvis_bone, "pelvis_belt.svg", Vector2(-80.0, -48.0))

	# 4. 胸椎躯干 (Torso Cuirass)
	_torso_bone = Node2D.new()
	_torso_bone.position = Vector2(0.0, -14.0)
	_torso_bone.z_index = 1
	_pelvis_bone.add_child(_torso_bone)
	_add_part_sprite(_torso_bone, "torso_cuirass.svg", Vector2(-90.0, -158.0))

	_cape_anchor_left = Marker2D.new()
	_cape_anchor_left.position = Vector2(-44.0, -118.0)
	_torso_bone.add_child(_cape_anchor_left)
	_cape_anchor_right = Marker2D.new()
	_cape_anchor_right.position = Vector2(36.0, -114.0)
	_torso_bone.add_child(_cape_anchor_right)

	# 5. 远侧左臂（Back Shoulder -> Back Elbow）
	_back_shoulder = Node2D.new()
	_back_shoulder.position = Vector2(42.0, -106.0)
	_back_shoulder.z_index = -3
	_torso_bone.add_child(_back_shoulder)
	_add_part_sprite(_back_shoulder, "back_upper_arm.svg", Vector2(-46.0, -28.0), Color(0.86, 0.86, 0.90, 1.0))

	_back_elbow = Node2D.new()
	_back_elbow.position = Vector2(8.0, 74.0)
	_back_shoulder.add_child(_back_elbow)
	_add_part_sprite(_back_elbow, "back_forearm_hand.svg", Vector2(-28.0, -28.0), Color(0.88, 0.88, 0.92, 1.0))

	# 6. 颈椎头盔面具与乱发 (Head / Visor Mask / Hair)
	_head_bone = Node2D.new()
	_head_bone.position = Vector2(4.0, -122.0)
	_head_bone.z_index = 2
	_torso_bone.add_child(_head_bone)
	_add_part_sprite(_head_bone, "head_helmet_hair.svg", Vector2(-82.0, -138.0))

	_eye_left_marker = Marker2D.new()
	_eye_left_marker.position = Vector2(10.0, -57.0)
	_head_bone.add_child(_eye_left_marker)
	_eye_right_marker = Marker2D.new()
	_eye_right_marker.position = Vector2(41.0, -57.0)
	_head_bone.add_child(_eye_right_marker)

	# 7. 近侧右臂、独立弹性三层重肩甲与斩首巨剑（Front Shoulder -> Pauldron / Elbow -> Greatsword）
	_front_shoulder = Node2D.new()
	_front_shoulder.position = Vector2(-38.0, -104.0)
	_front_shoulder.z_index = 4
	_torso_bone.add_child(_front_shoulder)
	_add_part_sprite(_front_shoulder, "front_upper_arm.svg", Vector2(-52.0, -28.0))

	_front_elbow = Node2D.new()
	_front_elbow.position = Vector2(2.0, 78.0)
	_front_shoulder.add_child(_front_elbow)

	# 巨剑挂于小臂下层（z_index = -1），让包铁护手战拳自然握在剑柄之上！
	_weapon_bone = Node2D.new()
	_weapon_bone.position = Vector2(68.0, 48.0)
	_weapon_bone.z_index = -1
	_front_elbow.add_child(_weapon_bone)
	_add_part_sprite(_weapon_bone, "greatsword.svg", Vector2(-80.0, -276.0))

	_blade_base_marker = Marker2D.new()
	_blade_base_marker.position = Vector2(4.0, -42.0)
	_weapon_bone.add_child(_blade_base_marker)
	_blade_tip_marker = Marker2D.new()
	_blade_tip_marker.position = Vector2(18.0, -264.0)
	_weapon_bone.add_child(_blade_tip_marker)

	_add_part_sprite(_front_elbow, "front_forearm_gauntlet.svg", Vector2(-28.0, -30.0))

	# 三层战损重肩甲置于右大臂之上，拥有独立滞后缓冲旋转
	_front_pauldron = Node2D.new()
	_front_pauldron.position = Vector2(-2.0, -4.0)
	_front_pauldron.z_index = 2
	_front_shoulder.add_child(_front_pauldron)
	_add_part_sprite(_front_pauldron, "front_pauldron.svg", Vector2(-68.0, -34.0))

	_front_fx_layer = _FrontRigCanvas.new(self)
	_front_fx_layer.z_index = 14
	_scale_root.add_child(_front_fx_layer)

	# 初始化 6 节柔性猩红披风网格节点
	_cape_nodes.clear()
	for i in range(6):
		_cape_nodes.append(Vector2(-48.0 - float(i) * 18.0, -310.0 + float(i) * 44.0))

	_sync_viewport_transform()
	_apply_pose(0.0)


func _add_part_sprite(parent_bone: Node2D, file_name: String, offset_pos: Vector2, base_tint: Color = Color.WHITE) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.centered = false
	sp.offset = offset_pos
	sp.modulate = base_tint
	sp.set_meta("base_tint", base_tint)
	var full_path: String = RIG_ASSET_DIR + file_name
	if ResourceLoader.exists(full_path):
		sp.texture = load(full_path)
	parent_bone.add_child(sp)
	_part_sprites.append(sp)
	return sp


func _sync_viewport_transform() -> void:
	if _scale_root == null:
		return
	var w: float = size.x if size.x > 16.0 else 252.0
	var h: float = size.y if size.y > 16.0 else 240.0
	var s: float = minf(w / 468.0, h / 468.0) * 1.03
	_scale_root.scale = Vector2(s, s)
	_scale_root.position = Vector2(w * 0.45, h - 12.0)


func _enter_state(new_state: AnimState, duration: float) -> void:
	_state = new_state
	_state_time = 0.0
	_state_dur = maxf(0.05, duration)
	_impact_fired_in_state = false
	if new_state in [AnimState.ATTACK_SLASH, AnimState.ATTACK_HEAVY_SLAM, AnimState.ATTACK_FLASH_DASH, AnimState.ATTACK_WHIRLWIND]:
		_slash_samples.clear()


func _trigger_rig_flash(col: Color, peak_alpha: float) -> void:
	_flash_color = col
	_flash_alpha = clampf(peak_alpha, 0.0, 1.0)


func _process(delta: float) -> void:
	if not visible:
		return
	var safe_dt: float = minf(delta, 0.05)

	# 1. 闪光、剑刃余热、格挡幻影与地裂渐隐（不受顿帧冻结，保持视觉反馈鲜活）
	_flash_alpha = maxf(0.0, _flash_alpha - safe_dt * 3.2)
	_blade_heat = maxf(_demon_intensity * 0.65, _blade_heat - safe_dt * 1.35)
	_shield_phantom_alpha = maxf(0.0, _shield_phantom_alpha - safe_dt * 2.4)
	_ground_crack_alpha = maxf(0.0, _ground_crack_alpha - safe_dt * 1.65)
	_demon_intensity = move_toward(_demon_intensity, _target_demon_intensity, safe_dt * 2.2)

	_update_particles(safe_dt)
	_apply_sprite_flash_and_heat()

	# 2. 《杀戮尖塔 2》核心打击顿帧（Hitstop）：刀刃砍中瞬间冻结骨骼 35~65ms 并伴随高频微震！
	if _hitstop_left > 0.0:
		_hitstop_left = maxf(0.0, _hitstop_left - safe_dt)
		var jitter_x: float = sin(_hitstop_left * 340.0) * 3.2
		_pelvis_bone.position.x += jitter_x
		_back_fx_layer.queue_redraw()
		_front_fx_layer.queue_redraw()
		return

	# 3. 推进骨骼动画状态机
	_idle_time += safe_dt
	if _state != AnimState.IDLE:
		_state_time += safe_dt
		if _state != AnimState.DEATH and _state_time >= _state_dur:
			_state = AnimState.IDLE
			_state_time = 0.0

	_apply_pose(safe_dt)
	_update_cape_Simulation(safe_dt)
	_back_fx_layer.queue_redraw()
	_front_fx_layer.queue_redraw()


func _apply_sprite_flash_and_heat() -> void:
	for i in range(_part_sprites.size()):
		var sp: Sprite2D = _part_sprites[i]
		var base_c: Color = sp.get_meta("base_tint", Color.WHITE)
		var c: Color = base_c
		if _demon_intensity > 0.05:
			c = c.lerp(Color(1.08, 0.88, 0.84, 1.0), _demon_intensity * 0.22)
		if _flash_alpha > 0.01:
			c = c.lerp(_flash_color, _flash_alpha * 0.78)
		sp.modulate = c
	# 巨剑熔岩热光增强
	if _weapon_bone != null and _weapon_bone.get_child_count() > 0:
		var sword_sp := _weapon_bone.get_child(0) as Sprite2D
		if sword_sp != null and _blade_heat > 0.05:
			sword_sp.modulate = sword_sp.modulate.lerp(Color(1.25, 0.76, 0.48, 1.0), _blade_heat * 0.45)


## === 核心骨骼姿态求解器（含双足接地 2-Bone IK 与多轨道关键帧插值） ===

func _apply_pose(dt: float) -> void:
	# 基础站姿参数（角度制，便于直观校准人体解剖关节）
	var pelvis_x: float = 0.0
	var crouch_y: float = 0.0     # 正值 = 屈膝下蹲，负值 = 腾空跃起
	var air_lift_y: float = 0.0   # 整人离地腾空高度（负值向上）
	var pelvis_deg: float = 0.0
	var torso_deg: float = 3.0
	var torso_breath_y: float = 0.0
	var head_deg: float = -2.0
	var f_sh_deg: float = -22.0
	var f_el_deg: float = -28.0
	var sword_deg: float = 76.0
	var b_sh_deg: float = 16.0
	var b_el_deg: float = -34.0
	var back_foot_x: float = -42.0
	var front_foot_x: float = 44.0
	var record_slash: bool = false
	var slash_heavy: bool = false

	# 常态沉重呼吸波（非线性吸气舒张、呼气沉降 + 关节相位滞后 Overlapping Action）
	var br_main: float = sin(_idle_time * 2.45)
	var br_lag1: float = sin(_idle_time * 2.45 - 0.42)
	var br_lag2: float = sin(_idle_time * 2.45 - 0.85)

	match _state:
		AnimState.IDLE:
			crouch_y = 4.0 + br_main * 3.5
			pelvis_x = sin(_idle_time * 1.225) * 3.0
			torso_deg = 3.5 - br_main * 2.2
			torso_breath_y = -br_lag1 * 3.2
			head_deg = -2.5 + br_lag2 * 2.6
			f_sh_deg = -20.0 - br_lag1 * 3.8
			f_el_deg = -26.0 + br_lag2 * 2.5
			sword_deg = 78.0 + br_lag2 * 2.4
			b_sh_deg = 18.0 + br_lag1 * 3.0
			b_el_deg = -36.0 - br_lag2 * 2.2
			if _has_active_block:
				# 持有格挡护甲时保持略微警觉沉稳的半招架重心
				crouch_y += 4.0
				b_sh_deg = -12.0
				b_el_deg = -58.0

		AnimState.ATTACK_SLASH:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			if t < 0.24:
				# 1. 拧腰屈膝后撤高举巨剑蓄力 (Anticipation)
				var u: float = _ease_out_quad(t / 0.24)
				pelvis_x = lerpf(0.0, -34.0 * _dir_x, u)
				crouch_y = lerpf(4.0, 24.0, u)
				front_foot_x = lerpf(44.0, 24.0, u)
				torso_deg = lerpf(3.5, -18.0, u)
				head_deg = lerpf(-2.5, 10.0, u)
				f_sh_deg = lerpf(-20.0, -124.0, u)
				f_el_deg = lerpf(-26.0, -48.0, u)
				sword_deg = lerpf(78.0, -28.0, u)
				b_sh_deg = lerpf(18.0, -54.0, u)
				b_el_deg = lerpf(-36.0, -64.0, u)
			elif t < 0.44:
				# 2. 踏步前冲 155° 极速爆发挥砍 (Expo Slash)
				var u: float = _ease_in_expo((t - 0.24) / 0.20)
				pelvis_x = lerpf(-34.0 * _dir_x, 118.0 * _dir_x, u)
				crouch_y = lerpf(24.0, 30.0, u)
				front_foot_x = lerpf(24.0, 152.0, u)
				back_foot_x = lerpf(-42.0, -8.0, u)
				torso_deg = lerpf(-18.0, 24.0, u)
				head_deg = lerpf(10.0, -12.0, u)
				f_sh_deg = lerpf(-124.0, 34.0, u)
				f_el_deg = lerpf(-48.0, 12.0, u)
				sword_deg = lerpf(-28.0, 118.0, u)
				b_sh_deg = lerpf(-54.0, 46.0, u)
				b_el_deg = lerpf(-64.0, -18.0, u)
				record_slash = true
				if u >= 0.88 and not _impact_fired_in_state:
					_impact_fired_in_state = true
					_hitstop_left = 0.042
					_cape_wind_surge = 22.0
					_spawn_sparks(Vector2(210.0, -135.0), 12, Color("#fde047"), 230.0, 440.0)
					_spawn_foot_dust(Vector2(146.0, -4.0), 5)
			else:
				# 3. 劈落惯性缓冲与提剑回撤 (Follow-through & Recovery)
				var u: float = _ease_out_back((t - 0.44) / 0.56)
				pelvis_x = lerpf(118.0 * _dir_x, 0.0, u)
				crouch_y = lerpf(30.0, 4.0, clampf(u, 0.0, 1.0))
				front_foot_x = lerpf(152.0, 44.0, u)
				back_foot_x = lerpf(-8.0, -42.0, u)
				torso_deg = lerpf(24.0, 3.5, u)
				head_deg = lerpf(-12.0, -2.5, u)
				f_sh_deg = lerpf(34.0, -20.0, u)
				f_el_deg = lerpf(12.0, -26.0, u)
				sword_deg = lerpf(118.0, 78.0, u)
				b_sh_deg = lerpf(46.0, 18.0, u)
				b_el_deg = lerpf(-18.0, -36.0, u)

		AnimState.ATTACK_HEAVY_SLAM:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			slash_heavy = true
			if t < 0.16:
				# 1. 深蹲蓄力压紧弹簧
				var u: float = _ease_out_quad(t / 0.16)
				pelvis_x = lerpf(0.0, -26.0 * _dir_x, u)
				crouch_y = lerpf(4.0, 42.0, u)
				torso_deg = lerpf(3.5, 18.0, u)
				f_sh_deg = lerpf(-20.0, 24.0, u)
				f_el_deg = lerpf(-26.0, -68.0, u)
				sword_deg = lerpf(78.0, -45.0, u)
				b_sh_deg = lerpf(18.0, -30.0, u)
			elif t < 0.34:
				# 2. 蹬地高高腾空跃起，双手过顶高举烈焰巨剑 (-146°)
				var u: float = _ease_out_cubic((t - 0.16) / 0.18)
				pelvis_x = lerpf(-26.0 * _dir_x, 68.0 * _dir_x, u)
				crouch_y = lerpf(42.0, 8.0, u)
				air_lift_y = lerpf(0.0, -96.0, sin(u * PI * 0.65))
				torso_deg = lerpf(18.0, -22.0, u)
				head_deg = lerpf(-2.0, -14.0, u)
				f_sh_deg = lerpf(24.0, -146.0, u)
				f_el_deg = lerpf(-68.0, -24.0, u)
				sword_deg = lerpf(-45.0, -36.0, u)
				b_sh_deg = lerpf(-30.0, -132.0, u)
				b_el_deg = lerpf(-36.0, -28.0, u)
				record_slash = (u > 0.55)
			elif t < 0.47:
				# 3. 千钧坠地双手猛砸裂地（t≈0.445 -> 0.30s 与 CombatView 扣血震屏帧毫秒对齐！）
				var u: float = _ease_in_expo((t - 0.34) / 0.13)
				pelvis_x = lerpf(68.0 * _dir_x, 142.0 * _dir_x, u)
				air_lift_y = lerpf(-82.0, 0.0, u)
				crouch_y = lerpf(8.0, 38.0, u)
				front_foot_x = lerpf(44.0, 174.0, u)
				back_foot_x = lerpf(-42.0, 16.0, u)
				torso_deg = lerpf(-22.0, 32.0, u)
				head_deg = lerpf(-14.0, 14.0, u)
				f_sh_deg = lerpf(-146.0, 42.0, u)
				f_el_deg = lerpf(-24.0, 18.0, u)
				sword_deg = lerpf(-36.0, 108.0, u)
				b_sh_deg = lerpf(-132.0, 28.0, u)
				b_el_deg = lerpf(-28.0, 14.0, u)
				record_slash = true
				if u >= 0.84 and not _impact_fired_in_state:
					_impact_fired_in_state = true
					_hitstop_left = 0.065
					_ground_crack_alpha = 1.0
					_cape_wind_surge = 32.0
					_spawn_sparks(Vector2(258.0, -24.0), 20, Color("#fb923c"), 290.0, 560.0)
					_spawn_foot_dust(Vector2(180.0, -4.0), 10)
			else:
				# 4. 发力从地面震拔巨剑沉稳跳回
				var u: float = _ease_out_back((t - 0.47) / 0.53)
				pelvis_x = lerpf(142.0 * _dir_x, 0.0, u)
				crouch_y = lerpf(38.0, 4.0, clampf(u, 0.0, 1.0))
				front_foot_x = lerpf(174.0, 44.0, u)
				back_foot_x = lerpf(16.0, -42.0, u)
				torso_deg = lerpf(32.0, 3.5, u)
				head_deg = lerpf(14.0, -2.5, u)
				f_sh_deg = lerpf(42.0, -20.0, u)
				f_el_deg = lerpf(18.0, -26.0, u)
				sword_deg = lerpf(108.0, 78.0, u)
				b_sh_deg = lerpf(28.0, 18.0, u)
				b_el_deg = lerpf(14.0, -36.0, u)

		AnimState.ATTACK_FLASH_DASH:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			if t < 0.18:
				var u: float = _ease_out_quad(t / 0.18)
				pelvis_x = lerpf(0.0, -30.0 * _dir_x, u)
				crouch_y = lerpf(4.0, 32.0, u)
				torso_deg = lerpf(3.5, 22.0, u)
				f_sh_deg = lerpf(-20.0, 48.0, u)
				f_el_deg = lerpf(-26.0, -72.0, u)
				sword_deg = lerpf(78.0, 96.0, u)
			elif t < 0.40:
				var u: float = _ease_out_cubic((t - 0.18) / 0.22)
				pelvis_x = lerpf(-30.0 * _dir_x, 164.0 * _dir_x, u)
				crouch_y = lerpf(32.0, 22.0, u)
				front_foot_x = lerpf(44.0, 198.0, u)
				back_foot_x = lerpf(-42.0, 28.0, u)
				torso_deg = lerpf(22.0, 26.0, u)
				f_sh_deg = lerpf(48.0, -68.0, u)
				f_el_deg = lerpf(-72.0, 6.0, u)
				sword_deg = lerpf(96.0, 86.0, u)
				record_slash = true
				if u >= 0.82 and not _impact_fired_in_state:
					_impact_fired_in_state = true
					_hitstop_left = 0.038
					_spawn_sparks(Vector2(268.0, -172.0), 12, Color("#fef08a"), 260.0, 480.0)
			else:
				var u: float = _ease_out_back((t - 0.40) / 0.60)
				pelvis_x = lerpf(164.0 * _dir_x, 0.0, u)
				crouch_y = lerpf(22.0, 4.0, clampf(u, 0.0, 1.0))
				front_foot_x = lerpf(198.0, 44.0, u)
				back_foot_x = lerpf(28.0, -42.0, u)
				torso_deg = lerpf(26.0, 3.5, u)
				f_sh_deg = lerpf(-68.0, -20.0, u)
				f_el_deg = lerpf(6.0, -26.0, u)
				sword_deg = lerpf(86.0, 78.0, u)

		AnimState.ATTACK_WHIRLWIND:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			slash_heavy = true
			if t < 0.22:
				var u: float = _ease_out_quad(t / 0.22)
				pelvis_x = lerpf(0.0, -22.0, u)
				crouch_y = lerpf(4.0, 26.0, u)
				torso_deg = lerpf(3.5, -20.0, u)
				f_sh_deg = lerpf(-20.0, -155.0, u)
				sword_deg = lerpf(78.0, -55.0, u)
			elif t < 0.64:
				var u: float = (t - 0.22) / 0.42
				pelvis_x = lerpf(-22.0, 108.0, sin(u * PI * 0.85))
				crouch_y = 24.0
				front_foot_x = lerpf(44.0, 138.0, sin(u * PI * 0.85))
				torso_deg = lerpf(-20.0, 26.0, u)
				f_sh_deg = lerpf(-155.0, 165.0, u)
				f_el_deg = -10.0
				sword_deg = lerpf(-55.0, 125.0, u)
				b_sh_deg = lerpf(-45.0, 72.0, u)
				record_slash = true
				if u >= 0.50 and not _impact_fired_in_state:
					_impact_fired_in_state = true
					_hitstop_left = 0.045
					_cape_wind_surge = 30.0
					_spawn_sparks(Vector2(210.0, -165.0), 16, Color("#fb923c"), 260.0, 460.0)
			else:
				var u: float = _ease_out_back((t - 0.64) / 0.36)
				pelvis_x = lerpf(76.0, 0.0, u)
				crouch_y = lerpf(24.0, 4.0, clampf(u, 0.0, 1.0))
				front_foot_x = lerpf(118.0, 44.0, u)
				torso_deg = lerpf(26.0, 3.5, u)
				f_sh_deg = lerpf(95.0, -20.0, u)
				f_el_deg = lerpf(-10.0, -26.0, u)
				sword_deg = lerpf(125.0, 78.0, u)

		AnimState.DEFEND_BRACE:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var w: float = sin(clampf(t / 0.26, 0.0, 1.0) * PI * 0.5) if t < 0.62 else (1.0 - _ease_out_quad((t - 0.62) / 0.38))
			pelvis_x = lerpf(0.0, -16.0, w)
			crouch_y = lerpf(4.0, 22.0, w)
			back_foot_x = lerpf(-42.0, -64.0, w)
			torso_deg = lerpf(3.5, 10.0, w)
			head_deg = lerpf(-2.5, 6.0, w)
			# 双臂横架宽厚巨剑于胸前与面具前方，铸成铁壁招架！
			f_sh_deg = lerpf(-20.0, -56.0, w)
			f_el_deg = lerpf(-26.0, -78.0, w)
			sword_deg = lerpf(78.0, 18.0, w)
			b_sh_deg = lerpf(18.0, -48.0, w)
			b_el_deg = lerpf(-36.0, -64.0, w)

		AnimState.HIT_BLOCKED:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var w: float = 1.0 - _ease_out_quad(t)
			pelvis_x = -14.0 * w
			crouch_y = 4.0 + 18.0 * w
			back_foot_x = -42.0 - 18.0 * w
			torso_deg = 3.5 + 7.0 * w
			f_sh_deg = lerpf(-20.0, -58.0, w)
			f_el_deg = lerpf(-26.0, -80.0, w)
			sword_deg = lerpf(78.0, 16.0, w)
			b_sh_deg = lerpf(18.0, -52.0, w)
			b_el_deg = lerpf(-36.0, -66.0, w)

		AnimState.CAST_SKILL:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var w: float = sin(t * PI)
			crouch_y = 4.0 - 6.0 * w
			torso_deg = 3.5 - 10.0 * w
			head_deg = -2.5 - 10.0 * w
			f_sh_deg = lerpf(-20.0, -62.0, w)
			f_el_deg = lerpf(-26.0, -42.0, w)
			sword_deg = lerpf(78.0, 22.0, w)
			b_sh_deg = lerpf(18.0, -76.0, w)
			b_el_deg = lerpf(-36.0, -24.0, w)

		AnimState.POWER_ROAR:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var w: float = sin(clampf(t / 0.30, 0.0, 1.0) * PI * 0.5) if t < 0.68 else (1.0 - _ease_out_quad((t - 0.68) / 0.32))
			crouch_y = lerpf(4.0, 18.0, w)
			torso_deg = lerpf(3.5, -18.0, w)
			torso_breath_y = -10.0 * w
			head_deg = lerpf(-2.5, -24.0, w) # 仰天咆哮
			f_sh_deg = lerpf(-20.0, 38.0, w)  # 双臂向两侧怒张震剑
			f_el_deg = lerpf(-26.0, 12.0, w)
			sword_deg = lerpf(78.0, 124.0, w)
			b_sh_deg = lerpf(18.0, -82.0, w)
			b_el_deg = lerpf(-36.0, -18.0, w)
			_cape_wind_surge = maxf(_cape_wind_surge, 24.0 * w)

		AnimState.BLOOD_PACT:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			if t < 0.38:
				var u: float = _ease_out_quad(t / 0.38)
				crouch_y = lerpf(4.0, 20.0, u)
				torso_deg = lerpf(3.5, 14.0, u)
				head_deg = lerpf(-2.5, 14.0, u)
				b_sh_deg = lerpf(18.0, -34.0, u)
				b_el_deg = lerpf(-36.0, -96.0, u) # 左手扣住胸前血契
			else:
				var u: float = (t - 0.38) / 0.62
				var w: float = sin(u * PI)
				crouch_y = lerpf(20.0, 4.0, u)
				torso_deg = lerpf(14.0, 3.5, u) - 16.0 * w
				head_deg = lerpf(14.0, -2.5, u) - 18.0 * w
				f_sh_deg = -20.0 - 46.0 * w
				b_sh_deg = lerpf(-34.0, 18.0, u) - 58.0 * w
				b_el_deg = lerpf(-96.0, -36.0, u)

		AnimState.HIT_LIGHT, AnimState.HIT_HEAVY:
			var heavy_h: bool = (_state == AnimState.HIT_HEAVY)
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var recoil: float = sin(clampf(t / 0.22, 0.0, 1.0) * PI * 0.5) if t < 0.22 else (1.0 - _ease_out_back((t - 0.22) / 0.78))
			var amp: float = 48.0 if heavy_h else 24.0
			pelvis_x = -amp * recoil
			crouch_y = 4.0 + (18.0 if heavy_h else 10.0) * recoil
			front_foot_x = 44.0 - amp * 0.65 * recoil
			back_foot_x = -42.0 - amp * 0.85 * recoil
			torso_deg = 3.5 - (24.0 if heavy_h else 14.0) * recoil
			head_deg = -2.5 - (22.0 if heavy_h else 12.0) * recoil
			f_sh_deg = -20.0 - 28.0 * recoil
			f_el_deg = -26.0 - 38.0 * recoil
			b_sh_deg = 18.0 - 44.0 * recoil
			b_el_deg = -36.0 - 32.0 * recoil

		AnimState.DEATH:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var u: float = _ease_out_cubic(clampf(t / 0.72, 0.0, 1.0))
			pelvis_x = lerpf(0.0, -26.0, u)
			crouch_y = lerpf(4.0, 74.0, u) # 单膝重重跪倒在地
			front_foot_x = lerpf(44.0, 62.0, u)
			back_foot_x = lerpf(-42.0, -76.0, u)
			torso_deg = lerpf(3.5, 34.0, u) # 垂首前倾以巨剑拄地
			head_deg = lerpf(-2.5, 28.0, u)
			f_sh_deg = lerpf(-20.0, -34.0, u)
			f_el_deg = lerpf(-26.0, -8.0, u)
			sword_deg = lerpf(78.0, 154.0, u) # 巨剑剑尖向下深深刺入地面支撑身躯
			b_sh_deg = lerpf(18.0, 42.0, u)
			b_el_deg = lerpf(-36.0, 8.0, u)
			if t > 0.55:
				var fade_u: float = (t - 0.55) / 0.45
				modulate = Color(1.0 - fade_u * 0.55, 1.0 - fade_u * 0.75, 1.0 - fade_u * 0.75, 1.0 - fade_u * 0.72)

	# 写入躯干与上肢关节变换
	var target_pelvis_y: float = -214.0 + crouch_y + air_lift_y
	if dt > 0.0001:
		_pelvis_vel_x = (pelvis_x - _prev_pelvis_x) / dt
	_prev_pelvis_x = pelvis_x

	_pelvis_bone.position = Vector2(pelvis_x, target_pelvis_y)
	_pelvis_bone.rotation_degrees = pelvis_deg

	_torso_bone.position = Vector2(0.0, -14.0 + torso_breath_y)
	_torso_bone.rotation_degrees = torso_deg
	_head_bone.rotation_degrees = head_deg

	_front_shoulder.rotation_degrees = f_sh_deg
	_front_elbow.rotation_degrees = f_el_deg
	_weapon_bone.rotation_degrees = sword_deg

	# 三层重肩甲次级弹性滞后旋转（防抬臂穿模 + 表现金属甲片重量感）
	var sh_delta: float = f_sh_deg - _prev_shoulder_deg
	_prev_shoulder_deg = f_sh_deg
	_pauldron_lag_deg = clampf(_pauldron_lag_deg - sh_delta * 0.45, -24.0, 24.0)
	_pauldron_lag_deg = move_toward(_pauldron_lag_deg, 0.0, dt * 85.0)
	_front_pauldron.rotation_degrees = -f_sh_deg * 0.36 + _pauldron_lag_deg

	_back_shoulder.rotation_degrees = b_sh_deg
	_back_elbow.rotation_degrees = b_el_deg

	# 双腿两连杆解析 IK（Two-Bone Analytic IK）：无论深蹲还是前冲，战靴脚底精准踏稳地面 y=0（腾空跃起时自然收腿）！
	var ground_y_in_root: float = -123.0 if air_lift_y >= -2.0 else (-123.0 + air_lift_y * 0.35)
	_solve_leg_ik(_back_hip, _back_knee, Vector2(pelvis_x + back_foot_x, ground_y_in_root))
	_solve_leg_ik(_front_hip, _front_knee, Vector2(pelvis_x + front_foot_x, ground_y_in_root))

	# 采样剑尖与剑根空间轨迹用于实时绘制新月剑轨刀光带
	if record_slash and _blade_tip_marker != null and _blade_base_marker != null:
		var tip_local: Vector2 = _scale_root.to_local(_blade_tip_marker.global_position)
		var base_local: Vector2 = _scale_root.to_local(_blade_base_marker.global_position)
		_slash_samples.append({
			"base": base_local,
			"tip": tip_local,
			"age": 0.0,
			"max_age": 0.22 if slash_heavy else 0.16,
			"heavy": slash_heavy
		})
		if _slash_samples.size() > 14:
			_slash_samples.pop_front()


func _solve_leg_ik(hip_node: Node2D, knee_node: Node2D, ankle_target_root: Vector2) -> void:
	## 标准人体膝盖朝右前（+X）弯曲的两连杆余弦定理解析 IK
	var hip_root: Vector2 = _pelvis_bone.position + hip_node.position.rotated(_pelvis_bone.rotation)
	var diff: Vector2 = ankle_target_root - hip_root
	var dist: float = clampf(diff.length(), 28.0, THIGH_LEN + SHIN_LEN - 2.0)
	var base_ang: float = atan2(diff.y, diff.x) # 竖直向下时约为 PI/2
	var cos_hip: float = clampf((THIGH_LEN * THIGH_LEN + dist * dist - SHIN_LEN * SHIN_LEN) / (2.0 * THIGH_LEN * dist), -1.0, 1.0)
	var cos_knee: float = clampf((THIGH_LEN * THIGH_LEN + SHIN_LEN * SHIN_LEN - dist * dist) / (2.0 * THIGH_LEN * SHIN_LEN), -1.0, 1.0)
	# 膝盖朝前（+X 方向，角度小于 base_ang）弯曲
	var thigh_world_ang: float = base_ang - acos(cos_hip)
	var knee_bend_ang: float = PI - acos(cos_knee)
	# 贴图默认沿 +Y 竖直向下（对应世界角 PI/2）
	hip_node.rotation = thigh_world_ang - PI * 0.5 - _pelvis_bone.rotation
	knee_node.rotation = knee_bend_ang


## === 6 段柔性骨骼蒙皮披风物理模拟与粒子更新 ===

func _update_cape_Simulation(dt: float) -> void:
	if _cape_anchor_left == null or _cape_nodes.size() < 6:
		return
	_cape_wind_surge = maxf(0.0, _cape_wind_surge - dt * 42.0)
	var anchor_p: Vector2 = _scale_root.to_local(_cape_anchor_left.global_position)
	_cape_nodes[0] = anchor_p
	var seg_len: float = 42.0
	var wind_force: float = 16.0 + _cape_wind_surge + _demon_intensity * 14.0 + clampf(_pelvis_vel_x * 0.08, -26.0, 48.0)
	for i in range(1, _cape_nodes.size()):
		var wave: float = sin(_idle_time * 3.4 - float(i) * 0.72) * (5.0 + float(i) * 3.2)
		var target_offset := Vector2(-(wind_force * 0.42 + float(i) * 3.5), seg_len + wave * 0.22)
		target_offset.x += wave
		var desired: Vector2 = _cape_nodes[i - 1] + target_offset.normalized() * seg_len
		_cape_nodes[i] = _cape_nodes[i].lerp(desired, clampf(dt * (18.0 - float(i) * 1.6), 0.15, 0.92))


func _update_particles(dt: float) -> void:
	var i: int = _slash_samples.size() - 1
	while i >= 0:
		var s: Dictionary = _slash_samples[i]
		s["age"] = float(s["age"]) + dt
		if float(s["age"]) >= float(s["max_age"]):
			_slash_samples.remove_at(i)
		i -= 1

	var j: int = _sparks.size() - 1
	while j >= 0:
		var sp: Dictionary = _sparks[j]
		sp["age"] = float(sp["age"]) + dt
		if float(sp["age"]) >= float(sp["life"]):
			_sparks.remove_at(j)
		else:
			var v: Vector2 = sp["vel"]
			v.y += float(sp["gravity"]) * dt
			sp["vel"] = v
			sp["pos"] = (sp["pos"] as Vector2) + v * dt
		j -= 1

	# 常驻恶魔形态/高力量火星余烬生成
	if _demon_intensity > 0.08:
		_ember_spawn_accum += dt * (8.0 + _demon_intensity * 18.0)
		while _ember_spawn_accum >= 1.0:
			_ember_spawn_accum -= 1.0
			_embers.append({
				"pos": _pelvis_bone.position + Vector2(randf_range(-58.0, 58.0), randf_range(-130.0, 40.0)),
				"vel": Vector2(randf_range(-24.0, 18.0), -randf_range(65.0, 145.0)),
				"age": 0.0,
				"life": randf_range(0.55, 1.05),
				"r": randf_range(2.5, 5.8)
			})
	var k: int = _embers.size() - 1
	while k >= 0:
		var em: Dictionary = _embers[k]
		em["age"] = float(em["age"]) + dt
		if float(em["age"]) >= float(em["life"]):
			_embers.remove_at(k)
		else:
			var ep: Vector2 = em["pos"]
			var ev: Vector2 = em["vel"]
			ep += ev * dt
			ep.x += sin(_idle_time * 6.0 + float(k)) * 18.0 * dt
			em["pos"] = ep
		k -= 1


func _spawn_sparks(origin: Vector2, count: int, col: Color, min_spd: float, max_spd: float) -> void:
	for i in range(count):
		var ang: float = randf_range(-PI * 0.88, -PI * 0.12)
		var spd: float = randf_range(min_spd, max_spd)
		_sparks.append({
			"pos": origin + Vector2(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"age": 0.0,
			"life": randf_range(0.22, 0.44),
			"size": randf_range(3.0, 6.4),
			"col": col,
			"gravity": 780.0
		})


func _spawn_foot_dust(origin: Vector2, count: int) -> void:
	for i in range(count):
		_sparks.append({
			"pos": origin + Vector2(randf_range(-14.0, 14.0), 0.0),
			"vel": Vector2(randf_range(-85.0, 55.0), -randf_range(25.0, 75.0)),
			"age": 0.0,
			"life": randf_range(0.24, 0.42),
			"size": randf_range(5.0, 9.5),
			"col": Color(0.68, 0.62, 0.56, 0.55),
			"gravity": 120.0
		})


static func _ease_out_quad(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	return 1.0 - (1.0 - c) * (1.0 - c)


static func _ease_out_cubic(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	return 1.0 - pow(1.0 - c, 3.0)


static func _ease_in_expo(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	return 0.0 if c <= 0.001 else pow(2.0, 10.0 * (c - 1.0))


static func _ease_out_back(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	var c1: float = 1.70158
	var c3: float = c1 + 1.0
	return 1.0 + c3 * pow(c - 1.0, 3.0) + c1 * pow(c - 1.0, 2.0)


## === 远景图层：6 段柔性骨骼蒙皮破损猩红披风 + 恶魔契约背光气焰 ===

class _BackRigCanvas extends Node2D:
	var _rig: IroncladSpineRig = null

	func _init(rig: IroncladSpineRig) -> void:
		_rig = rig

	func _draw() -> void:
		if _rig == null:
			return
		# 1. 恶魔契约觉醒暗红光晕与魔角虚影（高力量 / 恶魔形态时浮现）
		if _rig._demon_intensity > 0.05:
			var a: float = _rig._demon_intensity * (0.26 + 0.08 * sin(_rig._idle_time * 4.5))
			var center: Vector2 = _rig._pelvis_bone.position + Vector2(0.0, -90.0)
			draw_circle(center, 118.0, Color(0.88, 0.14, 0.14, a * 0.45))
			draw_arc(center + Vector2(0.0, 178.0), 96.0, 0.0, TAU, 24, Color(0.98, 0.36, 0.12, a * 0.85), 3.2, false)

		# 2. 6 段柔性骨骼蒙皮残破猩红披风网格
		if _rig._cape_nodes.size() >= 6 and _rig._cape_anchor_right != null:
			var right_top: Vector2 = _rig._scale_root.to_local(_rig._cape_anchor_right.global_position)
			var left_pts := PackedVector2Array()
			var right_pts := PackedVector2Array()
			var mid_pts := PackedVector2Array()
			for i in range(6):
				var t: float = float(i) / 5.0
				var spine_p: Vector2 = _rig._cape_nodes[i]
				var half_w: float = lerpf(38.0, 84.0, t)
				var dir_perp := Vector2(0.86, 0.42)
				left_pts.append(spine_p - dir_perp * (half_w * 0.55))
				var rp: Vector2 = right_top.lerp(spine_p + dir_perp * (half_w * 0.85), pow(t, 0.72))
				right_pts.append(rp)
				mid_pts.append(spine_p.lerp(rp, 0.42))

			# 拼接披风主体多边形（底部带 4 齿战损焦黑撕裂缺口）
			var cape_poly := PackedVector2Array()
			for lp in left_pts:
				cape_poly.append(lp)
			var b_l: Vector2 = left_pts[5]
			var b_r: Vector2 = right_pts[5]
			cape_poly.append(b_l.lerp(b_r, 0.22) + Vector2(8.0, -24.0))
			cape_poly.append(b_l.lerp(b_r, 0.44) + Vector2(-4.0, 12.0))
			cape_poly.append(b_l.lerp(b_r, 0.68) + Vector2(6.0, -20.0))
			for idx in range(5, -1, -1):
				cape_poly.append(right_pts[idx])

			draw_colored_polygon(cape_poly, Color("#7f1d1d"))
			# 披风深色背光折皱带
			var shadow_fold := PackedVector2Array([
				left_pts[1], mid_pts[2], mid_pts[4], b_l.lerp(b_r, 0.35), left_pts[5], left_pts[3]
			])
			draw_colored_polygon(shadow_fold, Color(0.22, 0.03, 0.05, 0.62))
			# 披风亮红受光高光脊
			draw_polyline(mid_pts, Color(0.92, 0.24, 0.24, 0.46), 5.0, false)
			# 硬朗暗黑漫画粗墨线外轮廓
			var outline := PackedVector2Array(cape_poly)
			outline.append(cape_poly[0])
			draw_polyline(outline, Color("#08060a"), 5.0, false)


## === 前景图层：实时新月剑轨刀光带 + 魔瞳流光 + 六角铁壁盾影 + 重劈地裂与锻铁火星 ===

class _FrontRigCanvas extends Node2D:
	var _rig: IroncladSpineRig = null

	func _init(rig: IroncladSpineRig) -> void:
		_rig = rig

	func _draw() -> void:
		if _rig == null:
			return

		# 1. 重劈猛砸落地时的熔岩地面裂纹冲击环
		if _rig._ground_crack_alpha > 0.02:
			var ga: float = _rig._ground_crack_alpha
			var impact_p := Vector2(236.0, -6.0)
			draw_arc(impact_p, lerpf(28.0, 126.0, 1.0 - ga), 0.0, TAU, 22, Color(1.0, 0.48, 0.14, ga * 0.85), 4.5, false)
			draw_line(impact_p + Vector2(-78.0, 4.0), impact_p + Vector2(84.0, -4.0), Color(1.0, 0.86, 0.32, ga), 4.0, false)
			draw_line(impact_p + Vector2(-36.0, -10.0), impact_p + Vector2(52.0, 12.0), Color(0.96, 0.26, 0.12, ga * 0.9), 3.0, false)

		# 2. 面具眼缝恶魔契约炽绿魔瞳呼吸光点与高力量光尾
		if _rig._eye_left_marker != null and _rig._eye_right_marker != null and _rig._state != IroncladSpineRig.AnimState.DEATH:
			var el: Vector2 = _rig._scale_root.to_local(_rig._eye_left_marker.global_position)
			var er: Vector2 = _rig._scale_root.to_local(_rig._eye_right_marker.global_position)
			var pulse: float = 0.62 + 0.38 * sin(_rig._idle_time * 4.8) + _rig._demon_intensity * 0.35
			draw_circle(el, 6.5, Color(0.64, 0.90, 0.21, 0.32 * pulse))
			draw_circle(er, 5.5, Color(0.64, 0.90, 0.21, 0.28 * pulse))
			if _rig._demon_intensity > 0.15 or _rig._state in [IroncladSpineRig.AnimState.POWER_ROAR, IroncladSpineRig.AnimState.ATTACK_HEAVY_SLAM]:
				var trail_len: float = 26.0 + _rig._demon_intensity * 28.0
				draw_line(el, el + Vector2(-trail_len, -10.0 - sin(_rig._idle_time * 7.0) * 5.0), Color(0.64, 0.90, 0.21, 0.65), 3.2, false)
				draw_line(el, el + Vector2(-trail_len * 0.55, -5.0), Color(0.99, 0.95, 0.55, 0.85), 1.8, false)

		# 3. 剑刃真实空间坐标采样双层炽红-亮金新月剑轨刀光带（Weapon Slash Ribbon）
		var n_s: int = _rig._slash_samples.size()
		if n_s >= 2:
			for i in range(n_s - 1):
				var s0: Dictionary = _rig._slash_samples[i]
				var s1: Dictionary = _rig._slash_samples[i + 1]
				var life_ratio: float = 1.0 - clampf(float(s1["age"]) / maxf(0.01, float(s1["max_age"])), 0.0, 1.0)
				var is_h: bool = bool(s1["heavy"])
				var b0: Vector2 = s0["base"]
				var t0: Vector2 = s0["tip"]
				var b1: Vector2 = s1["base"]
				var t1: Vector2 = s1["tip"]
				var mid0: Vector2 = b0.lerp(t0, 0.32)
				var mid1: Vector2 = b1.lerp(t1, 0.32)
				# 外宽幅炽红烈焰剑痕带
				var quad_outer := PackedVector2Array([mid0, t0, t1, mid1])
				var outer_col: Color = Color(0.96, 0.26, 0.12, life_ratio * (0.76 if is_h else 0.58))
				draw_colored_polygon(quad_outer, outer_col)
				# 刀尖极锐亮金白热锋芒带
				var edge0: Vector2 = b0.lerp(t0, 0.78)
				var edge1: Vector2 = b1.lerp(t1, 0.78)
				var quad_edge := PackedVector2Array([edge0, t0, t1, edge1])
				draw_colored_polygon(quad_edge, Color(1.0, 0.95, 0.68, life_ratio * 0.92))
				draw_line(t0, t1, Color(1.0, 1.0, 0.94, life_ratio), 4.2 if is_h else 3.0, false)

		# 4. 横剑招架时的赤钢铆钉六角重装护盾幻影
		if _rig._shield_phantom_alpha > 0.02:
			var sa: float = _rig._shield_phantom_alpha
			var sc: Vector2 = _rig._pelvis_bone.position + Vector2(82.0, -36.0)
			var sh_pts := PackedVector2Array([
				sc + Vector2(0.0, -96.0),
				sc + Vector2(54.0, -64.0),
				sc + Vector2(46.0, 44.0),
				sc + Vector2(0.0, 96.0),
				sc + Vector2(-46.0, 44.0),
				sc + Vector2(-54.0, -64.0)
			])
			draw_colored_polygon(sh_pts, Color(0.22, 0.72, 0.96, sa * 0.26))
			var sh_closed := PackedVector2Array(sh_pts)
			sh_closed.append(sh_pts[0])
			draw_polyline(sh_closed, Color(0.68, 0.93, 1.0, sa * 0.92), 4.2, false)
			draw_line(sc + Vector2(0.0, -84.0), sc + Vector2(0.0, 84.0), Color(0.94, 0.99, 1.0, sa * 0.75), 2.5, false)

		# 5. 常驻恶魔余烬粒子与重力抛物线锻铁撞击火花
		for em in _rig._embers:
			var eratio: float = 1.0 - clampf(float(em["age"]) / float(em["life"]), 0.0, 1.0)
			var ep: Vector2 = em["pos"]
			draw_circle(ep, float(em["r"]) * eratio, Color(1.0, 0.46 + eratio * 0.42, 0.12, eratio * 0.88))

		for sp in _rig._sparks:
			var sratio: float = 1.0 - clampf(float(sp["age"]) / float(sp["life"]), 0.0, 1.0)
			var spos: Vector2 = sp["pos"]
			var svel: Vector2 = sp["vel"]
			var scol: Color = sp["col"]
			scol.a *= sratio
			if float(sp["gravity"]) > 300.0:
				# 金属拉丝火星条
				var tail: Vector2 = spos - svel.normalized() * (14.0 * sratio + 4.0)
				draw_line(tail, spos, scol, float(sp["size"]) * 0.72, false)
				draw_circle(spos, float(sp["size"]) * 0.45 * sratio, Color(1.0, 0.98, 0.86, sratio))
			else:
				# 脚底尘烟团
				draw_circle(spos, float(sp["size"]) * (1.3 - sratio * 0.4), scol)
