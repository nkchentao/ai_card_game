class_name IroncladSpineRig
extends Control

## 《杀戮尖塔 2》（Slay the Spire 2）Steam 商业级原画图集 + Spine 2D 同源连续网格多骨骼权重蒙皮（2D LBS）与 FFD 自由形变模型 —— 【铁甲战士（The Ironclad）】
## 核心技术架构：
## 1) 100% 原版美术造型分层厚涂图集（无红披风、古铜锻铁棱角重战盔面具+灰白刺发、深棕高领无袖战衣+斜跨黄铜扣皮武装带、
##    裸露异变暗青绿疤痕肌肉双臂+皮革铁护腕、猩红宽腿补丁灯笼战裤+铁护膝重战靴、缺口宽刃战损斩首重剑），经纯蓝幕零损消溢色生成 RGBA8 真透明纹理；
## 2) 3 层高密度自适应裁剪 `Polygon2D` 连续蒙皮网格（剔除空白背景单元，躯干双腿一体无切缝网格 + 近侧右肩臂巨剑三关节鞭打网格 + 远侧左臂两关节网格）：
##    基于解剖骨骼线段高斯距离场自动绑定 Top-4 骨骼权重，每帧执行 2D 线性混合蒙皮（Linear Blend Skinning）+ 双足铆定地面两连杆解析 IK；
## 3) Spine FFD 自由顶点形变：吸气胸廓真实横向/纵向微张、脑后灰白发梢微风起伏、红灯笼裤褶皱弹性形变、挥剑爆发帧刀刃切向速度拉伸（Smear FFD）、受击瞬间胸腹向内凹陷压缩；
## 4) 打击顿帧（42~68ms Hitstop）+ 剑刃空间轨迹实时采样三层油画熔岩刀光带 + 横剑招架金属弹反火花 + 全战斗状态（高力量/恶魔魔焰、壁垒钢蓝护罡、虚弱负伤沉腰、易伤裂痕、中毒瘴泡、灾厄紫雾、腐化黑炎）实时视觉质感反馈。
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

const RIG_ASSET_DIR: String = "res://assets/art/ironclad_sts2/"
const SKIN_SHADER_PATH: String = "res://presentation/vfx/ironclad_skinned_mesh.gdshader"

const BODY_TEX_PATH: String = RIG_ASSET_DIR + "body_torso_legs.jpg"
const FRONT_ARM_TEX_PATH: String = RIG_ASSET_DIR + "front_arm_sword.jpg"
const BACK_ARM_TEX_PATH: String = RIG_ASSET_DIR + "back_arm_fist.jpg"
const PORTRAIT_TEX_PATH: String = RIG_ASSET_DIR + "hero_ironclad_sts2.jpg"

# 全局静态 RGBA8 真透明抠图纹理缓存（全进程仅解码消溢色一次，后续零开销毫秒复用）
static var _alpha_tex_cache: Dictionary = {}

# 模型空间比例与原画精确解剖地标（基于 1024×1024 原画实测校准）
const BODY_K: float = 471.04       # 1024 * 0.46
const FRONT_ARM_K: float = 292.04  # 1024 * 0.46 * 0.62
const BACK_ARM_K: float = 176.64   # 1024 * 0.46 * 0.375
const BODY_ORIGIN_UV := Vector2(0.490, 0.942)
const FRONT_ARM_PIVOT_UV := Vector2(0.185, 0.615)
const BACK_ARM_PIVOT_UV := Vector2(0.265, 0.345)

# 躯干双腿网格 7 根核心骨骼在 Bind Pose 下的精确端点
const BIND_PELVIS := Vector2(0.0, -182.3)
const BIND_WAIST := Vector2(0.9, -207.3)
const BIND_CHEST := Vector2(2.4, -264.7)
const BIND_NECK := Vector2(11.8, -317.5)
const BIND_HEAD_TOP := Vector2(16.5, -387.2)
const BIND_FRONT_SHOULDER_SOCKET := Vector2(-40.5, -286.4)
const BIND_BACK_SHOULDER_SOCKET := Vector2(45.2, -290.2)
const BIND_EYE_L := Vector2(22.6, -346.2)
const BIND_EYE_R := Vector2(46.6, -345.3)

const BIND_HIP_L := Vector2(-32.0, -177.6)
const BIND_KNEE_L := Vector2(-58.9, -106.9)
const BIND_ANKLE_L := Vector2(-94.2, -12.7)

const BIND_HIP_R := Vector2(30.6, -177.6)
const BIND_KNEE_R := Vector2(81.0, -113.0)
const BIND_ANKLE_R := Vector2(87.1, -19.8)

# 前挥剑右臂局部绑定骨骼端点（相对于右肩窝 (0,0)）
const BIND_FA_SHOULDER := Vector2.ZERO
const BIND_FA_ELBOW := Vector2(35.0, 58.4)
const BIND_FA_WRIST := Vector2(108.1, 38.0)
const BIND_FA_BLADE_BASE := Vector2(124.1, 4.4)
const BIND_FA_BLADE_TIP := Vector2(217.6, -141.6)

# 远侧左臂局部绑定骨骼端点（相对于左肩窝 (0,0)）
const BIND_BA_SHOULDER := Vector2.ZERO
const BIND_BA_ELBOW := Vector2(17.7, 60.1)
const BIND_BA_FIST := Vector2(87.4, 41.5)

var _state: AnimState = AnimState.IDLE
var _state_time: float = 0.0
var _state_dur: float = 0.0
var _idle_time: float = 0.0
var _hitstop_left: float = 0.0
var _dir_x: float = 1.0
var _impact_fired_in_state: bool = false

# 战斗全状态质感变量
var _demon_intensity: float = 0.0
var _target_demon_intensity: float = 0.0
var _armor_aura_intensity: float = 0.0
var _weak_slouch: float = 0.0
var _vulnerable_pulse: float = 0.0
var _poison_intensity: float = 0.0
var _doom_intensity: float = 0.0
var _corruption_intensity: float = 0.0
var _has_active_block: bool = false

# 瞬态打击视觉参数
var _flash_alpha: float = 0.0
var _flash_color: Color = Color.WHITE
var _blade_heat: float = 0.0
var _shield_phantom_alpha: float = 0.0
var _ground_crack_alpha: float = 0.0
var _hit_ffd_dent: float = 0.0     # 受击瞬间胸腹向内凹陷 FFD 强度
var _sword_smear_ffd: float = 0.0  # 挥刀瞬间剑身弧形拉伸 FFD 强度
var _breath_expand: float = 0.0    # 呼吸胸廓扩张 FFD 量

# 实时追踪空间锚点（供刀光、魔瞳流光、火花使用）
var _cur_eye_l: Vector2 = BIND_EYE_L
var _cur_eye_r: Vector2 = BIND_EYE_R
var _cur_blade_base: Vector2 = Vector2.ZERO
var _cur_blade_tip: Vector2 = Vector2.ZERO
var _cur_pelvis_pos: Vector2 = BIND_PELVIS

# 渲染节点层级
var _scale_root: Node2D = null
var _back_fx_layer: _BackAuraCanvas = null
var _back_arm_mesh: _SkinnedMesh2D = null
var _body_mesh: _SkinnedMesh2D = null
var _front_arm_mesh: _SkinnedMesh2D = null
var _front_fx_layer: _FrontVfxCanvas = null

var _body_mat: ShaderMaterial = null
var _front_arm_mat: ShaderMaterial = null
var _back_arm_mat: ShaderMaterial = null

var _slash_samples: Array[Dictionary] = []
var _sparks: Array[Dictionary] = []
var _embers: Array[Dictionary] = []
var _status_motes: Array[Dictionary] = []
var _ember_accum: float = 0.0
var _mote_accum: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false
	_build_skinned_rig()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_sync_viewport_transform()


func get_current_anim_state() -> int:
	return int(_state)


func get_part_count() -> int:
	var c: int = 0
	for m in [_back_arm_mesh, _body_mesh, _front_arm_mesh]:
		if m != null and m.texture != null and m.get_active_vertex_count() > 0:
			c += 1
	return c


func get_total_skinned_vertex_count() -> int:
	var total: int = 0
	for m in [_back_arm_mesh, _body_mesh, _front_arm_mesh]:
		if m != null:
			total += m.get_active_vertex_count()
	return total


func is_demon_aura_active() -> bool:
	return _target_demon_intensity >= 0.35


func sync_combat_statuses(statuses: Dictionary, current_block: int = 0) -> void:
	## 全量同步铁甲战士身上的正面/负面战斗状态，转化为角色姿态、呼吸节奏、轮廓光与粒子质感
	_has_active_block = (current_block > 0)
	var str_v: int = int(statuses.get("strength", 0))
	var has_demon: bool = (
		int(statuses.get("demon_form", 0)) > 0
		or int(statuses.get("inferno", 0)) > 0
		or int(statuses.get("juggernaut", 0)) > 0
	)
	if has_demon:
		_target_demon_intensity = 1.0
	elif str_v >= 4:
		_target_demon_intensity = clampf(0.55 + float(str_v - 4) * 0.08, 0.55, 1.0)
	elif str_v >= 2 or int(statuses.get("rupture", 0)) > 0 or int(statuses.get("rage", 0)) > 0:
		_target_demon_intensity = 0.40
	else:
		_target_demon_intensity = 0.0

	_corruption_intensity = 1.0 if (int(statuses.get("corruption", 0)) > 0 or int(statuses.get("dark_embrace", 0)) > 0) else 0.0
	_armor_aura_intensity = 1.0 if (int(statuses.get("barricade", 0)) > 0 or int(statuses.get("metallicize", 0)) > 0 or int(statuses.get("plating", 0)) > 0 or current_block >= 15) else (0.45 if current_block > 0 else 0.0)
	_weak_slouch = 1.0 if (int(statuses.get("weak", 0)) > 0 or int(statuses.get("frail", 0)) > 0 or str_v < 0) else 0.0
	_vulnerable_pulse = 1.0 if int(statuses.get("vulnerable", 0)) > 0 else 0.0
	_poison_intensity = clampf(float(int(statuses.get("poison", 0))) / 8.0, 0.0, 1.0)
	_doom_intensity = clampf(float(int(statuses.get("doom", 0))) / 12.0, 0.0, 1.0)


## === 战斗动作触发接口（与 UnitStageCard & CombatView 命中帧毫秒级对齐） ===

func play_attack_slash(dir_x: float = 1.0) -> void:
	_dir_x = 1.0 if dir_x >= 0.0 else -1.0
	_enter_state(AnimState.ATTACK_SLASH, 0.52)
	_blade_heat = maxf(_blade_heat, 0.45)


func play_heavy_slam(dir_x: float = 1.0) -> void:
	_dir_x = 1.0 if dir_x >= 0.0 else -1.0
	_enter_state(AnimState.ATTACK_HEAVY_SLAM, 0.68)
	_blade_heat = 1.0
	_trigger_rig_flash(Color(1.0, 0.48, 0.18, 1.0), 0.38)


func play_flash_dash(dir_x: float = 1.0) -> void:
	_dir_x = 1.0 if dir_x >= 0.0 else -1.0
	_enter_state(AnimState.ATTACK_FLASH_DASH, 0.44)
	_blade_heat = maxf(_blade_heat, 0.62)


func play_whirlwind_aoe() -> void:
	_enter_state(AnimState.ATTACK_WHIRLWIND, 0.58)
	_blade_heat = 0.95
	_trigger_rig_flash(Color(1.0, 0.55, 0.16, 1.0), 0.45)


func play_defend_brace() -> void:
	_enter_state(AnimState.DEFEND_BRACE, 0.50)
	_shield_phantom_alpha = 1.0
	_trigger_rig_flash(Color(0.50, 0.88, 1.0, 1.0), 0.34)
	_spawn_sparks(Vector2(64.0, -210.0), 9, Color("#7dd3fc"), 140.0, 260.0)


func play_cast_skill(is_power: bool = false) -> void:
	if is_power:
		play_power_roar()
	else:
		_enter_state(AnimState.CAST_SKILL, 0.46)
		_trigger_rig_flash(Color(1.0, 0.76, 0.32, 1.0), 0.36)
		_spawn_sparks(Vector2(10.0, -230.0), 10, Color("#fde047"), 115.0, 195.0)


func play_power_roar() -> void:
	_enter_state(AnimState.POWER_ROAR, 0.64)
	_blade_heat = 1.0
	_trigger_rig_flash(Color(1.0, 0.36, 0.14, 1.0), 0.62)
	_spawn_sparks(Vector2(0.0, -215.0), 18, Color("#fb923c"), 180.0, 280.0)


func play_blood_pact() -> void:
	_enter_state(AnimState.BLOOD_PACT, 0.54)
	_blade_heat = maxf(_blade_heat, 0.78)
	_trigger_rig_flash(Color(1.0, 0.14, 0.22, 1.0), 0.66)
	_spawn_sparks(Vector2(14.0, -245.0), 16, Color("#f43f5e"), 170.0, 300.0)


func play_hit_react(heavy: bool = false, is_blocked: bool = false) -> void:
	if _state == AnimState.DEATH:
		return
	if is_blocked:
		_enter_state(AnimState.HIT_BLOCKED, 0.32)
		_shield_phantom_alpha = 0.95
		_hitstop_left = 0.034
		_trigger_rig_flash(Color(0.75, 0.95, 1.0, 1.0), 0.52)
		_spawn_sparks(Vector2(68.0, -222.0), 14, Color("#fef08a"), 230.0, 440.0)
	elif heavy:
		_enter_state(AnimState.HIT_HEAVY, 0.46)
		_hit_ffd_dent = 1.0
		_hitstop_left = 0.048
		_trigger_rig_flash(Color(1.0, 0.24, 0.22, 1.0), 0.88)
		_spawn_sparks(Vector2(-8.0, -235.0), 14, Color("#fb7185"), 210.0, 380.0)
		_spawn_foot_dust(Vector2(-52.0, -6.0), 7)
		_spawn_foot_dust(Vector2(48.0, -6.0), 5)
	else:
		_enter_state(AnimState.HIT_LIGHT, 0.32)
		_hit_ffd_dent = 0.62
		_hitstop_left = 0.028
		_trigger_rig_flash(Color(1.0, 0.96, 0.90, 1.0), 0.74)
		_spawn_foot_dust(Vector2(-38.0, -6.0), 4)


func play_death_collapse() -> void:
	_enter_state(AnimState.DEATH, 0.98)
	_hit_ffd_dent = 1.0
	_hitstop_left = 0.055
	_trigger_rig_flash(Color(1.0, 0.20, 0.16, 1.0), 0.95)
	_spawn_sparks(Vector2(0.0, -210.0), 20, Color("#ef4444"), 180.0, 350.0)


func reset_to_idle() -> void:
	_state = AnimState.IDLE
	_state_time = 0.0
	_hitstop_left = 0.0
	_hit_ffd_dent = 0.0
	_sword_smear_ffd = 0.0
	modulate = Color.WHITE
	_solve_and_deform_meshes(0.0)


## === 纯蓝幕零损消溢色 RGBA8 真透明纹理提取器 ===

static func get_clean_alpha_texture(res_path: String, target_dim: int = 512) -> Texture2D:
	var cache_key: String = "%s@%d" % [res_path, target_dim]
	if _alpha_tex_cache.has(cache_key):
		return _alpha_tex_cache[cache_key]
	if not ResourceLoader.exists(res_path):
		return null
	var raw_tex: Texture2D = load(res_path) as Texture2D
	if raw_tex == null:
		return null
	var img: Image = raw_tex.get_image()
	if img == null or img.is_empty():
		return raw_tex
	if img.is_compressed():
		img.decompress()
	if img.get_width() > target_dim or img.get_height() > target_dim:
		img.resize(target_dim, target_dim, Image.INTERPOLATE_BILINEAR)
	img.convert(Image.FORMAT_RGBA8)

	var w: int = img.get_width()
	var h: int = img.get_height()
	var bytes: PackedByteArray = img.get_data()
	var total_px: int = w * h
	for idx in range(total_px):
		var off: int = idx * 4
		var r: int = bytes[off]
		var g: int = bytes[off + 1]
		var b: int = bytes[off + 2]
		var max_rg: int = r if r > g else g
		var excess: int = b - max_rg
		if excess >= 82:
			bytes[off + 3] = 0
		elif excess > 32:
			# 亚像素羽化边缘 + 彻底消除蓝幕溢色（保留纯黑手绘墨线轮廓）
			var alpha_f: float = 1.0 - float(excess - 32) / 50.0
			bytes[off + 3] = clampi(int(alpha_f * 255.0), 0, 255)
			var cap_b: int = mini(255, max_rg + 6)
			if b > cap_b:
				bytes[off + 2] = cap_b
		else:
			bytes[off + 3] = 255

	var out_img: Image = Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, bytes)
	var out_tex: ImageTexture = ImageTexture.create_from_image(out_img)
	_alpha_tex_cache[cache_key] = out_tex
	return out_tex


## === 构建 3 层高密度连续蒙皮 Polygon2D 网格与解剖骨骼权重场 ===

func _build_skinned_rig() -> void:
	_scale_root = Node2D.new()
	add_child(_scale_root)

	_back_fx_layer = _BackAuraCanvas.new(self)
	_back_fx_layer.z_index = -6
	_scale_root.add_child(_back_fx_layer)

	var sh: Shader = load(SKIN_SHADER_PATH) as Shader
	if sh != null:
		_back_arm_mat = ShaderMaterial.new()
		_back_arm_mat.shader = sh
		_body_mat = ShaderMaterial.new()
		_body_mat.shader = sh
		_front_arm_mat = ShaderMaterial.new()
		_front_arm_mat.shader = sh
		_front_arm_mat.set_shader_parameter("is_weapon_layer", 1.0)

	# 1. 远侧左臂连续蒙皮网格（2 根骨骼：左上臂 + 左前臂铁拳）
	var back_tex: Texture2D = get_clean_alpha_texture(BACK_ARM_TEX_PATH, 384)
	_back_arm_mesh = _SkinnedMesh2D.new()
	_back_arm_mesh.z_index = -2
	if _back_arm_mat != null:
		_back_arm_mesh.material = _back_arm_mat
		_back_arm_mesh.self_modulate = Color(0.86, 0.86, 0.90, 1.0)
	_back_arm_mesh.build_from_texture(
		back_tex, 12, 12, BACK_ARM_PIVOT_UV, BACK_ARM_K,
		[
			{"a": BIND_BA_SHOULDER, "b": BIND_BA_ELBOW, "radius": 34.0},
			{"a": BIND_BA_ELBOW, "b": BIND_BA_FIST, "radius": 38.0}
		]
	)
	_scale_root.add_child(_back_arm_mesh)

	# 2. 核心无切口躯干+头盔+红灯笼战裤+战靴连续蒙皮大网格（7 根骨骼：骨盆 / 胸椎 / 头颈 / 左大腿 / 左小腿 / 右大腿 / 右小腿）
	var body_tex: Texture2D = get_clean_alpha_texture(BODY_TEX_PATH, 512)
	_body_mesh = _SkinnedMesh2D.new()
	_body_mesh.z_index = 0
	if _body_mat != null:
		_body_mesh.material = _body_mat
	_body_mesh.build_from_texture(
		body_tex, 18, 24, BODY_ORIGIN_UV, BODY_K,
		[
			{"a": BIND_PELVIS, "b": BIND_WAIST, "radius": 44.0},
			{"a": BIND_WAIST, "b": BIND_NECK, "radius": 58.0},
			{"a": BIND_NECK, "b": BIND_HEAD_TOP, "radius": 52.0},
			{"a": BIND_HIP_L, "b": BIND_KNEE_L, "radius": 42.0},
			{"a": BIND_KNEE_L, "b": BIND_ANKLE_L, "radius": 40.0},
			{"a": BIND_HIP_R, "b": BIND_KNEE_R, "radius": 42.0},
			{"a": BIND_KNEE_R, "b": BIND_ANKLE_R, "radius": 40.0}
		]
	)
	_scale_root.add_child(_body_mesh)

	# 3. 近侧右肩甲+暗绿肌肉右臂+战损宽刃斩首重剑连续蒙皮网格（3 根骨骼：右肩大臂 / 右小臂护腕 / 宽刃巨剑）
	var front_tex: Texture2D = get_clean_alpha_texture(FRONT_ARM_TEX_PATH, 448)
	_front_arm_mesh = _SkinnedMesh2D.new()
	_front_arm_mesh.z_index = 3
	if _front_arm_mat != null:
		_front_arm_mesh.material = _front_arm_mat
	_front_arm_mesh.build_from_texture(
		front_tex, 16, 18, FRONT_ARM_PIVOT_UV, FRONT_ARM_K,
		[
			{"a": BIND_FA_SHOULDER, "b": BIND_FA_ELBOW, "radius": 42.0},
			{"a": BIND_FA_ELBOW, "b": BIND_FA_WRIST, "radius": 36.0},
			{"a": BIND_FA_WRIST, "b": BIND_FA_BLADE_TIP, "radius": 64.0}
		]
	)
	_scale_root.add_child(_front_arm_mesh)

	_front_fx_layer = _FrontVfxCanvas.new(self)
	_front_fx_layer.z_index = 10
	_scale_root.add_child(_front_fx_layer)

	_sync_viewport_transform()
	_solve_and_deform_meshes(0.0)


func _sync_viewport_transform() -> void:
	if _scale_root == null:
		return
	var w: float = size.x if size.x > 16.0 else 252.0
	var h: float = size.y if size.y > 16.0 else 240.0
	var s: float = minf(w / 430.0, h / 436.0) * 1.04
	_scale_root.scale = Vector2(s, s)
	_scale_root.position = Vector2(w * 0.46, h - 10.0)


func _enter_state(new_state: AnimState, duration: float) -> void:
	_state = new_state
	_state_time = 0.0
	_state_dur = maxf(0.05, duration)
	_hitstop_left = 0.0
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

	_flash_alpha = maxf(0.0, _flash_alpha - safe_dt * 3.4)
	_blade_heat = maxf(_demon_intensity * 0.72, _blade_heat - safe_dt * 1.4)
	_shield_phantom_alpha = maxf(0.0, _shield_phantom_alpha - safe_dt * 2.4)
	_ground_crack_alpha = maxf(0.0, _ground_crack_alpha - safe_dt * 1.7)
	_hit_ffd_dent = maxf(0.0, _hit_ffd_dent - safe_dt * 4.5)
	_sword_smear_ffd = maxf(0.0, _sword_smear_ffd - safe_dt * 6.0)
	_demon_intensity = move_toward(_demon_intensity, _target_demon_intensity, safe_dt * 2.4)

	_update_particles(safe_dt)
	_sync_shader_uniforms()

	# 《杀戮尖塔 2》核心打击肉感：命中顿帧（Hitstop）冻结骨骼网格并施加高频冲击颤动
	if _hitstop_left > 0.0:
		_hitstop_left = maxf(0.0, _hitstop_left - safe_dt)
		var jx: float = sin(_hitstop_left * 380.0) * 3.0
		_body_mesh.position.x = jx
		_front_arm_mesh.position.x += jx * 0.5
		_back_fx_layer.queue_redraw()
		_front_fx_layer.queue_redraw()
		return
	_body_mesh.position = Vector2.ZERO

	# 虚弱状态呼吸沉缓，高力量/恶魔态呼吸粗重激昂
	var breath_rate: float = 1.75 if _weak_slouch > 0.5 else (2.95 if _demon_intensity > 0.4 else 2.35)
	_idle_time += safe_dt * breath_rate

	if _state != AnimState.IDLE:
		_state_time += safe_dt
		if _state != AnimState.DEATH and _state_time >= _state_dur:
			_state = AnimState.IDLE
			_state_time = 0.0

	_solve_and_deform_meshes(safe_dt)
	_back_fx_layer.queue_redraw()
	_front_fx_layer.queue_redraw()


func _sync_shader_uniforms() -> void:
	# 根据当前状态合成边缘轮廓光与色调（恶魔赤焰 / 腐化暗紫 / 壁垒钢蓝 / 剧毒幽绿 / 易伤裂红 / 默认火把暖金）
	var rim_col := Color(1.0, 0.78, 0.45, 1.0)
	var rim_str: float = 0.25
	var st_tint := Color.WHITE

	if _corruption_intensity > 0.5:
		rim_col = Color(0.76, 0.32, 1.0, 1.0)
		rim_str = 0.52
		st_tint = Color(0.98, 0.92, 1.04, 1.0)
	elif _demon_intensity > 0.15:
		rim_col = Color(1.0, 0.32, 0.10, 1.0)
		rim_str = 0.28 + _demon_intensity * 0.36
		st_tint = Color.WHITE.lerp(Color(1.08, 0.93, 0.88, 1.0), _demon_intensity * 0.6)
	elif _armor_aura_intensity > 0.3:
		rim_col = Color(0.38, 0.84, 1.0, 1.0)
		rim_str = 0.24 + _armor_aura_intensity * 0.26

	if _poison_intensity > 0.05:
		st_tint = st_tint.lerp(Color(0.84, 1.05, 0.82, 1.0), _poison_intensity * 0.55)
	if _weak_slouch > 0.5:
		st_tint = st_tint.lerp(Color(0.86, 0.86, 0.90, 1.0), 0.45)
	if _vulnerable_pulse > 0.5:
		var vp: float = 0.5 + 0.5 * sin(_idle_time * 5.0)
		rim_col = rim_col.lerp(Color(1.0, 0.18, 0.24, 1.0), vp * 0.55)

	for mat in [_body_mat, _front_arm_mat, _back_arm_mat]:
		if mat != null:
			mat.set_shader_parameter("hit_flash", _flash_alpha)
			mat.set_shader_parameter("flash_color", _flash_color)
			mat.set_shader_parameter("rim_color", rim_col)
			mat.set_shader_parameter("rim_strength", rim_str)
			mat.set_shader_parameter("status_tint", st_tint)
	if _front_arm_mat != null:
		_front_arm_mat.set_shader_parameter("blade_heat", _blade_heat)


## === Spine 级 12 骨骼增量矩阵求解 + 双腿接地 2-Bone IK + 连续网格 LBS 蒙皮与 FFD 变形 ===

func _solve_and_deform_meshes(_dt: float) -> void:
	var pelvis_dx: float = 0.0
	var crouch_dy: float = 0.0
	var air_lift_y: float = 0.0
	var pelvis_deg: float = 0.0
	var spine_deg: float = 0.0     # 相对 Bind Pose 的腰胸弯曲增量角
	var head_deg: float = 0.0      # 相对 Bind Pose 的头颈俯仰增量角

	# 右挥剑臂 3 节骨骼相对 Bind Pose 的增量旋转角（肩 / 肘 / 腕剑）
	var fa_sh_deg: float = 8.0     # 待机微沉剑姿态
	var fa_el_deg: float = 6.0
	var fa_wr_deg: float = 12.0

	# 远侧左臂 2 节骨骼相对 Bind Pose 的增量旋转角（肩 / 肘）
	var ba_sh_deg: float = 12.0
	var ba_el_deg: float = 8.0

	var foot_l_dx: float = 0.0
	var foot_r_dx: float = 0.0
	var record_slash: bool = false
	var slash_heavy: bool = false

	# 非对称有机呼吸波（吸气饱满隆起、呼气深沉放松 + 关节次级相位滞后 Overlapping Action）
	var raw_sin: float = sin(_idle_time)
	var breath_wave: float = raw_sin + 0.22 * sin(_idle_time * 2.0) # 吸快呼沉
	var lag_sh: float = sin(_idle_time - 0.45)
	var lag_hd: float = sin(_idle_time - 0.85)
	_breath_expand = breath_wave

	var slouch_deg: float = 7.5 * _weak_slouch

	match _state:
		AnimState.IDLE:
			crouch_dy = 3.5 - breath_wave * 3.2 + _weak_slouch * 5.0
			pelvis_dx = sin(_idle_time * 0.5) * 2.8
			spine_deg = slouch_deg - breath_wave * 2.4
			head_deg = slouch_deg * 0.8 + lag_hd * 2.8
			fa_sh_deg = 8.0 + slouch_deg - lag_sh * 3.6
			fa_el_deg = 6.0 + lag_hd * 2.8
			fa_wr_deg = 12.0 + lag_hd * 2.5
			ba_sh_deg = 14.0 - lag_sh * 3.0
			ba_el_deg = 8.0 - lag_hd * 2.4
			if _has_active_block:
				# 持有格挡时重心更稳，双臂微抬保持戒备
				crouch_dy += 4.5
				fa_sh_deg = -14.0
				fa_el_deg = -16.0
				fa_wr_deg = -10.0
				ba_sh_deg = -24.0
				ba_el_deg = -22.0

		AnimState.ATTACK_SLASH:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			if t < 0.24:
				# 1. 拧腰屈膝后撤拉弓蓄力
				var u: float = _ease_out_quad(t / 0.24)
				pelvis_dx = lerpf(0.0, -32.0 * _dir_x, u)
				crouch_dy = lerpf(3.5, 22.0, u)
				foot_r_dx = lerpf(0.0, -18.0, u)
				spine_deg = lerpf(0.0, -18.0, u)
				head_deg = lerpf(0.0, 10.0, u)
				fa_sh_deg = lerpf(8.0, -108.0, u)
				fa_el_deg = lerpf(6.0, -32.0, u)
				fa_wr_deg = lerpf(12.0, -36.0, u)
				ba_sh_deg = lerpf(14.0, -38.0, u)
				ba_el_deg = lerpf(8.0, -24.0, u)
			elif t < 0.44:
				# 2. 踏步拧腰 155° 鞭打爆发劈落 + 刀面速度拉伸 Smear FFD！
				var lin_s: float = (t - 0.24) / 0.20
				var u: float = _ease_in_expo(lin_s)
				pelvis_dx = lerpf(-32.0 * _dir_x, 112.0 * _dir_x, u)
				crouch_dy = lerpf(22.0, 28.0, u)
				foot_r_dx = lerpf(-18.0, 88.0, u)
				foot_l_dx = lerpf(0.0, 34.0, u)
				spine_deg = lerpf(-18.0, 22.0, u)
				head_deg = lerpf(10.0, -8.0, u)
				fa_sh_deg = lerpf(-108.0, 44.0, u)
				fa_el_deg = lerpf(-32.0, 22.0, u)
				fa_wr_deg = lerpf(-36.0, 56.0, u)
				ba_sh_deg = lerpf(-38.0, 48.0, u)
				ba_el_deg = lerpf(-24.0, 16.0, u)
				_sword_smear_ffd = sin(lin_s * PI) * 1.0
				record_slash = true
				if lin_s >= 0.78 and not _impact_fired_in_state:
					_impact_fired_in_state = true
					_hitstop_left = 0.046
					_spawn_sparks(_cur_blade_tip, 14, Color("#fde047"), 230.0, 450.0)
					_spawn_foot_dust(BIND_ANKLE_R + Vector2(foot_r_dx, 8.0), 6)
			else:
				if not _impact_fired_in_state:
					_impact_fired_in_state = true
					_hitstop_left = 0.046
					_spawn_sparks(_cur_blade_tip, 14, Color("#fde047"), 230.0, 450.0)
				# 3. 沉重惯性下压（Overshoot）与提剑归位
				var u: float = _ease_out_back((t - 0.44) / 0.56)
				pelvis_dx = lerpf(112.0 * _dir_x, 0.0, u)
				crouch_dy = lerpf(28.0, 3.5, clampf(u, 0.0, 1.0))
				foot_r_dx = lerpf(88.0, 0.0, u)
				foot_l_dx = lerpf(34.0, 0.0, u)
				spine_deg = lerpf(22.0, 0.0, u)
				head_deg = lerpf(-8.0, 0.0, u)
				fa_sh_deg = lerpf(44.0, 8.0, u)
				fa_el_deg = lerpf(22.0, 6.0, u)
				fa_wr_deg = lerpf(56.0, 12.0, u)
				ba_sh_deg = lerpf(48.0, 14.0, u)
				ba_el_deg = lerpf(16.0, 8.0, u)

		AnimState.ATTACK_HEAVY_SLAM:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			slash_heavy = true
			if t < 0.16:
				# 1. 深蹲蓄力压紧全身肌肉
				var u: float = _ease_out_quad(t / 0.16)
				pelvis_dx = lerpf(0.0, -24.0 * _dir_x, u)
				crouch_dy = lerpf(3.5, 38.0, u)
				spine_deg = lerpf(0.0, 16.0, u)
				fa_sh_deg = lerpf(8.0, 32.0, u)
				fa_el_deg = lerpf(6.0, -38.0, u)
				fa_wr_deg = lerpf(12.0, -44.0, u)
				ba_sh_deg = lerpf(14.0, -18.0, u)
			elif t < 0.34:
				# 2. 蹬地腾空跃起，双手过顶高举熔岩巨剑
				var u: float = _ease_out_cubic((t - 0.16) / 0.18)
				pelvis_dx = lerpf(-24.0 * _dir_x, 66.0 * _dir_x, u)
				crouch_dy = lerpf(38.0, 6.0, u)
				air_lift_y = lerpf(0.0, -90.0, sin(u * PI * 0.65))
				spine_deg = lerpf(16.0, -20.0, u)
				head_deg = lerpf(0.0, -12.0, u)
				fa_sh_deg = lerpf(32.0, -128.0, u)
				fa_el_deg = lerpf(-38.0, -18.0, u)
				fa_wr_deg = lerpf(-44.0, -32.0, u)
				ba_sh_deg = lerpf(-18.0, -112.0, u)
				ba_el_deg = lerpf(8.0, -26.0, u)
				record_slash = (u > 0.50)
			elif t < 0.47:
				# 3. 千钧坠地猛砸裂地（0.30s 与 CombatView 扣血屏震帧毫秒重合！）
				var lin_h: float = (t - 0.34) / 0.13
				var u: float = _ease_in_expo(lin_h)
				pelvis_dx = lerpf(66.0 * _dir_x, 138.0 * _dir_x, u)
				air_lift_y = lerpf(-78.0, 0.0, u)
				crouch_dy = lerpf(6.0, 36.0, u)
				foot_r_dx = lerpf(0.0, 108.0, u)
				foot_l_dx = lerpf(0.0, 56.0, u)
				spine_deg = lerpf(-20.0, 28.0, u)
				head_deg = lerpf(-12.0, 12.0, u)
				fa_sh_deg = lerpf(-128.0, 48.0, u)
				fa_el_deg = lerpf(-18.0, 24.0, u)
				fa_wr_deg = lerpf(-32.0, 62.0, u)
				ba_sh_deg = lerpf(-112.0, 24.0, u)
				ba_el_deg = lerpf(-26.0, 18.0, u)
				_sword_smear_ffd = sin(lin_h * PI) * 1.35
				record_slash = true
				if lin_h >= 0.76 and not _impact_fired_in_state:
					_impact_fired_in_state = true
					_hitstop_left = 0.068
					_ground_crack_alpha = 1.0
					_spawn_sparks(Vector2(246.0, -18.0), 22, Color("#fb923c"), 280.0, 560.0)
					_spawn_foot_dust(Vector2(182.0, -6.0), 10)
			else:
				if not _impact_fired_in_state:
					_impact_fired_in_state = true
					_hitstop_left = 0.068
					_ground_crack_alpha = 1.0
					_spawn_sparks(Vector2(246.0, -18.0), 22, Color("#fb923c"), 280.0, 560.0)
					_spawn_foot_dust(Vector2(182.0, -6.0), 10)
				# 4. 发力从裂地拔起巨剑沉稳跳回
				var u: float = _ease_out_back((t - 0.47) / 0.53)
				pelvis_dx = lerpf(138.0 * _dir_x, 0.0, u)
				crouch_dy = lerpf(36.0, 3.5, clampf(u, 0.0, 1.0))
				foot_r_dx = lerpf(108.0, 0.0, u)
				foot_l_dx = lerpf(56.0, 0.0, u)
				spine_deg = lerpf(28.0, 0.0, u)
				head_deg = lerpf(12.0, 0.0, u)
				fa_sh_deg = lerpf(48.0, 8.0, u)
				fa_el_deg = lerpf(24.0, 6.0, u)
				fa_wr_deg = lerpf(62.0, 12.0, u)
				ba_sh_deg = lerpf(24.0, 14.0, u)
				ba_el_deg = lerpf(18.0, 8.0, u)

		AnimState.ATTACK_FLASH_DASH:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			if t < 0.18:
				var u: float = _ease_out_quad(t / 0.18)
				pelvis_dx = lerpf(0.0, -28.0 * _dir_x, u)
				crouch_dy = lerpf(3.5, 28.0, u)
				spine_deg = lerpf(0.0, 18.0, u)
				fa_sh_deg = lerpf(8.0, 42.0, u)
				fa_el_deg = lerpf(6.0, -42.0, u)
				fa_wr_deg = lerpf(12.0, 34.0, u)
			elif t < 0.40:
				var u: float = _ease_out_cubic((t - 0.18) / 0.22)
				pelvis_dx = lerpf(-28.0 * _dir_x, 152.0 * _dir_x, u)
				crouch_dy = lerpf(28.0, 20.0, u)
				foot_r_dx = lerpf(0.0, 126.0, u)
				foot_l_dx = lerpf(0.0, 68.0, u)
				spine_deg = lerpf(18.0, 24.0, u)
				fa_sh_deg = lerpf(42.0, -48.0, u)
				fa_el_deg = lerpf(-42.0, 18.0, u)
				fa_wr_deg = lerpf(34.0, 38.0, u)
				_sword_smear_ffd = 0.85
				record_slash = true
				if u >= 0.82 and not _impact_fired_in_state:
					_impact_fired_in_state = true
					_hitstop_left = 0.040
					_spawn_sparks(_cur_blade_tip, 12, Color("#fef08a"), 250.0, 460.0)
			else:
				var u: float = _ease_out_back((t - 0.40) / 0.60)
				pelvis_dx = lerpf(152.0 * _dir_x, 0.0, u)
				crouch_dy = lerpf(20.0, 3.5, clampf(u, 0.0, 1.0))
				foot_r_dx = lerpf(126.0, 0.0, u)
				foot_l_dx = lerpf(68.0, 0.0, u)
				spine_deg = lerpf(24.0, 0.0, u)
				fa_sh_deg = lerpf(-48.0, 8.0, u)
				fa_el_deg = lerpf(18.0, 6.0, u)
				fa_wr_deg = lerpf(38.0, 12.0, u)

		AnimState.ATTACK_WHIRLWIND:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			slash_heavy = true
			if t < 0.22:
				var u: float = _ease_out_quad(t / 0.22)
				pelvis_dx = lerpf(0.0, -24.0, u)
				crouch_dy = lerpf(3.5, 24.0, u)
				spine_deg = lerpf(0.0, -22.0, u)
				fa_sh_deg = lerpf(8.0, -132.0, u)
				fa_wr_deg = lerpf(12.0, -42.0, u)
			elif t < 0.64:
				var u: float = (t - 0.22) / 0.42
				pelvis_dx = lerpf(-24.0, 96.0, sin(u * PI * 0.85))
				crouch_dy = 24.0
				foot_r_dx = lerpf(0.0, 74.0, sin(u * PI * 0.85))
				spine_deg = lerpf(-22.0, 26.0, u)
				fa_sh_deg = lerpf(-132.0, 74.0, u)
				fa_el_deg = 16.0
				fa_wr_deg = lerpf(-42.0, 68.0, u)
				ba_sh_deg = lerpf(-32.0, 64.0, u)
				_sword_smear_ffd = 1.2
				record_slash = true
				if u >= 0.50 and not _impact_fired_in_state:
					_impact_fired_in_state = true
					_hitstop_left = 0.046
					_spawn_sparks(_cur_blade_tip, 18, Color("#fb923c"), 260.0, 480.0)
			else:
				var u: float = _ease_out_back((t - 0.64) / 0.36)
				pelvis_dx = lerpf(64.0, 0.0, u)
				crouch_dy = lerpf(24.0, 3.5, clampf(u, 0.0, 1.0))
				foot_r_dx = lerpf(54.0, 0.0, u)
				spine_deg = lerpf(26.0, 0.0, u)
				fa_sh_deg = lerpf(74.0, 8.0, u)
				fa_el_deg = lerpf(16.0, 6.0, u)
				fa_wr_deg = lerpf(68.0, 12.0, u)

		AnimState.DEFEND_BRACE:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var w: float = sin(clampf(t / 0.26, 0.0, 1.0) * PI * 0.5) if t < 0.62 else (1.0 - _ease_out_quad((t - 0.62) / 0.38))
			pelvis_dx = lerpf(0.0, -16.0, w)
			crouch_dy = lerpf(3.5, 22.0, w)
			foot_l_dx = lerpf(0.0, -20.0, w)
			spine_deg = lerpf(0.0, 8.0, w)
			head_deg = lerpf(0.0, 6.0, w)
			# 右臂提剑斜横在面甲胸前，左臂铁护腕顶住剑身背面，铸成《杀戮尖塔 2》重剑招架铁壁！
			fa_sh_deg = lerpf(8.0, -34.0, w)
			fa_el_deg = lerpf(6.0, -42.0, w)
			fa_wr_deg = lerpf(12.0, -26.0, w)
			ba_sh_deg = lerpf(14.0, -46.0, w)
			ba_el_deg = lerpf(8.0, -38.0, w)

		AnimState.HIT_BLOCKED:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var w: float = 1.0 - _ease_out_quad(t)
			pelvis_dx = -14.0 * w
			crouch_dy = 3.5 + 18.0 * w
			foot_l_dx = -16.0 * w
			spine_deg = 6.0 * w
			fa_sh_deg = lerpf(8.0, -36.0, w)
			fa_el_deg = lerpf(6.0, -44.0, w)
			fa_wr_deg = lerpf(12.0, -28.0, w)
			ba_sh_deg = lerpf(14.0, -48.0, w)
			ba_el_deg = lerpf(8.0, -40.0, w)

		AnimState.CAST_SKILL:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var w: float = sin(t * PI)
			crouch_dy = 3.5 - 6.0 * w
			spine_deg = -10.0 * w
			head_deg = -10.0 * w
			fa_sh_deg = lerpf(8.0, -36.0, w)
			fa_el_deg = lerpf(6.0, -22.0, w)
			fa_wr_deg = lerpf(12.0, -18.0, w)
			ba_sh_deg = lerpf(14.0, -56.0, w)
			ba_el_deg = lerpf(8.0, -24.0, w)

		AnimState.POWER_ROAR:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var w: float = sin(clampf(t / 0.30, 0.0, 1.0) * PI * 0.5) if t < 0.68 else (1.0 - _ease_out_quad((t - 0.68) / 0.32))
			crouch_dy = lerpf(3.5, 18.0, w)
			spine_deg = lerpf(0.0, -18.0, w)
			head_deg = lerpf(0.0, -22.0, w)
			_breath_expand = 1.6 * w # 咆哮时胸膛剧烈鼓胀
			fa_sh_deg = lerpf(8.0, 44.0, w)
			fa_el_deg = lerpf(6.0, 22.0, w)
			fa_wr_deg = lerpf(12.0, 48.0, w)
			ba_sh_deg = lerpf(14.0, -68.0, w)
			ba_el_deg = lerpf(8.0, -18.0, w)

		AnimState.BLOOD_PACT:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			if t < 0.38:
				var u: float = _ease_out_quad(t / 0.38)
				crouch_dy = lerpf(3.5, 20.0, u)
				spine_deg = lerpf(0.0, 14.0, u)
				head_deg = lerpf(0.0, 14.0, u)
				ba_sh_deg = lerpf(14.0, -28.0, u)
				ba_el_deg = lerpf(8.0, -68.0, u)
			else:
				var u: float = (t - 0.38) / 0.62
				var w: float = sin(u * PI)
				crouch_dy = lerpf(20.0, 3.5, u)
				spine_deg = lerpf(14.0, 0.0, u) - 18.0 * w
				head_deg = lerpf(14.0, 0.0, u) - 18.0 * w
				fa_sh_deg = 8.0 - 38.0 * w
				ba_sh_deg = lerpf(-28.0, 14.0, u) - 52.0 * w
				ba_el_deg = lerpf(-68.0, 8.0, u)

		AnimState.HIT_LIGHT, AnimState.HIT_HEAVY:
			var heavy_h: bool = (_state == AnimState.HIT_HEAVY)
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var recoil: float = sin(clampf(t / 0.22, 0.0, 1.0) * PI * 0.5) if t < 0.22 else (1.0 - _ease_out_back((t - 0.22) / 0.78))
			var amp: float = 46.0 if heavy_h else 22.0
			pelvis_dx = -amp * recoil
			crouch_dy = 3.5 + (18.0 if heavy_h else 10.0) * recoil
			foot_l_dx = -amp * 0.82 * recoil
			foot_r_dx = -amp * 0.60 * recoil
			spine_deg = -(24.0 if heavy_h else 13.0) * recoil
			head_deg = -(20.0 if heavy_h else 11.0) * recoil
			fa_sh_deg = 8.0 - 26.0 * recoil
			fa_el_deg = 6.0 - 34.0 * recoil
			ba_sh_deg = 14.0 - 38.0 * recoil
			ba_el_deg = 8.0 - 28.0 * recoil

		AnimState.DEATH:
			var t: float = clampf(_state_time / _state_dur, 0.0, 1.0)
			var u: float = _ease_out_cubic(clampf(t / 0.72, 0.0, 1.0))
			pelvis_dx = lerpf(0.0, -24.0, u)
			crouch_dy = lerpf(3.5, 68.0, u)
			foot_l_dx = lerpf(0.0, -34.0, u)
			foot_r_dx = lerpf(0.0, 18.0, u)
			spine_deg = lerpf(0.0, 32.0, u)
			head_deg = lerpf(0.0, 26.0, u)
			fa_sh_deg = lerpf(8.0, 22.0, u)
			fa_el_deg = lerpf(6.0, 18.0, u)
			fa_wr_deg = lerpf(12.0, 72.0, u)
			ba_sh_deg = lerpf(14.0, 38.0, u)
			if t > 0.56:
				var fade_u: float = (t - 0.56) / 0.44
				modulate = Color(1.0 - fade_u * 0.50, 1.0 - fade_u * 0.72, 1.0 - fade_u * 0.72, 1.0 - fade_u * 0.75)

	# --- 1. 计算躯干双腿连续大网格的 7 根骨骼增量矩阵 (Delta Transform2D) ---
	var pelvis_shift := Vector2(pelvis_dx, crouch_dy + air_lift_y)
	var t_pelvis: Transform2D = _make_pivot_delta(BIND_PELVIS, pelvis_shift, deg_to_rad(pelvis_deg))
	_cur_pelvis_pos = t_pelvis * BIND_PELVIS

	var cur_waist: Vector2 = t_pelvis * BIND_WAIST
	var spine_rad: float = deg_to_rad(pelvis_deg + spine_deg)
	var t_spine: Transform2D = _make_pivot_delta(BIND_WAIST, cur_waist - BIND_WAIST, spine_rad)

	var cur_neck: Vector2 = t_spine * BIND_NECK
	var head_rad: float = spine_rad + deg_to_rad(head_deg)
	var t_head: Transform2D = _make_pivot_delta(BIND_NECK, cur_neck - BIND_NECK, head_rad)

	_cur_eye_l = t_head * BIND_EYE_L
	_cur_eye_r = t_head * BIND_EYE_R
	var cur_front_socket: Vector2 = t_spine * BIND_FRONT_SHOULDER_SOCKET
	var cur_back_socket: Vector2 = t_spine * BIND_BACK_SHOULDER_SOCKET

	# 双腿两连杆接地解析 IK（保持左后靴与右前靴在原画地面高度上屈膝支撑）
	var lift_foot_y: float = 0.0 if air_lift_y >= -2.0 else (air_lift_y * 0.55)
	var cur_hip_l: Vector2 = t_pelvis * BIND_HIP_L
	var target_ankle_l: Vector2 = BIND_ANKLE_L + Vector2(foot_l_dx, lift_foot_y)
	var ik_l: Array[Transform2D] = _solve_two_bone_limb_deltas(BIND_HIP_L, BIND_KNEE_L, BIND_ANKLE_L, cur_hip_l, target_ankle_l, true)

	var cur_hip_r: Vector2 = t_pelvis * BIND_HIP_R
	var target_ankle_r: Vector2 = BIND_ANKLE_R + Vector2(foot_r_dx, lift_foot_y)
	var ik_r: Array[Transform2D] = _solve_two_bone_limb_deltas(BIND_HIP_R, BIND_KNEE_R, BIND_ANKLE_R, cur_hip_r, target_ankle_r, false)

	if _body_mesh != null:
		_body_mesh.apply_skinning_and_ffd(
			[t_pelvis, t_spine, t_head, ik_l[0], ik_l[1], ik_r[0], ik_r[1]],
			_idle_time,
			_breath_expand,
			_hit_ffd_dent,
			0.0,
			true
		)

	# --- 2. 计算远侧左臂连续网格的 2 根骨骼增量矩阵 ---
	if _back_arm_mesh != null:
		_back_arm_mesh.position = cur_back_socket
		var ba_r0: float = spine_rad + deg_to_rad(ba_sh_deg)
		var t_ba0: Transform2D = _make_pivot_delta(BIND_BA_SHOULDER, Vector2.ZERO, ba_r0)
		var cur_ba_elbow: Vector2 = t_ba0 * BIND_BA_ELBOW
		var t_ba1: Transform2D = _make_pivot_delta(BIND_BA_ELBOW, cur_ba_elbow - BIND_BA_ELBOW, ba_r0 + deg_to_rad(ba_el_deg))
		_back_arm_mesh.apply_skinning_and_ffd([t_ba0, t_ba1], _idle_time, 0.0, 0.0, 0.0, false)

	# --- 3. 计算前景挥剑右臂+巨剑连续网格的 3 根骨骼增量矩阵 + 刀刃切向速度拉伸 FFD ---
	if _front_arm_mesh != null:
		_front_arm_mesh.position = cur_front_socket
		var fa_r0: float = spine_rad + deg_to_rad(fa_sh_deg)
		var t_fa0: Transform2D = _make_pivot_delta(BIND_FA_SHOULDER, Vector2.ZERO, fa_r0)
		var cur_fa_elbow: Vector2 = t_fa0 * BIND_FA_ELBOW
		var fa_r1: float = fa_r0 + deg_to_rad(fa_el_deg)
		var t_fa1: Transform2D = _make_pivot_delta(BIND_FA_ELBOW, cur_fa_elbow - BIND_FA_ELBOW, fa_r1)
		var cur_fa_wrist: Vector2 = t_fa1 * BIND_FA_WRIST
		var fa_r2: float = fa_r1 + deg_to_rad(fa_wr_deg)
		var t_fa2: Transform2D = _make_pivot_delta(BIND_FA_WRIST, cur_fa_wrist - BIND_FA_WRIST, fa_r2)
		_front_arm_mesh.apply_skinning_and_ffd([t_fa0, t_fa1, t_fa2], _idle_time, 0.0, 0.0, _sword_smear_ffd, false)

		_cur_blade_base = cur_front_socket + (t_fa2 * BIND_FA_BLADE_BASE)
		_cur_blade_tip = cur_front_socket + (t_fa2 * BIND_FA_BLADE_TIP)

	if record_slash:
		_slash_samples.append({
			"base": _cur_blade_base,
			"tip": _cur_blade_tip,
			"age": 0.0,
			"max_age": 0.22 if slash_heavy else 0.16,
			"heavy": slash_heavy
		})
		if _slash_samples.size() > 14:
			_slash_samples.pop_front()


static func _make_pivot_delta(bind_pivot: Vector2, pivot_translation: Vector2, delta_angle: float) -> Transform2D:
	## 构造将 bind_pivot 旋转 delta_angle 并平移至 (bind_pivot + pivot_translation) 的骨骼增量矩阵
	var rot := Transform2D(delta_angle, Vector2.ZERO)
	var new_origin: Vector2 = bind_pivot + pivot_translation - (rot * bind_pivot)
	return Transform2D(rot.x, rot.y, new_origin)


static func _solve_two_bone_limb_deltas(
		bind_hip: Vector2,
		bind_knee: Vector2,
		bind_ankle: Vector2,
		cur_hip: Vector2,
		target_ankle: Vector2,
		bend_left: bool
	) -> Array[Transform2D]:
	var l1: float = bind_hip.distance_to(bind_knee)
	var l2: float = bind_knee.distance_to(bind_ankle)
	var bind_a1: float = (bind_knee - bind_hip).angle()
	var bind_a2: float = (bind_ankle - bind_knee).angle()

	var diff: Vector2 = target_ankle - cur_hip
	var dist: float = clampf(diff.length(), absf(l1 - l2) + 4.0, l1 + l2 - 1.5)
	var base_ang: float = diff.angle()
	var cos1: float = clampf((l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist), -1.0, 1.0)
	var side_sign: float = 1.0 if bend_left else -1.0
	var cur_a1: float = base_ang + side_sign * acos(cos1)
	var cur_knee: Vector2 = cur_hip + Vector2(cos(cur_a1), sin(cur_a1)) * l1
	var cur_a2: float = (target_ankle - cur_knee).angle()

	var t_thigh: Transform2D = _make_pivot_delta(bind_hip, cur_hip - bind_hip, cur_a1 - bind_a1)
	var t_shin: Transform2D = _make_pivot_delta(bind_knee, cur_knee - bind_knee, cur_a2 - bind_a2)
	return [t_thigh, t_shin]


## === 状态粒子与金属撞击火星模拟 ===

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

	# 恶魔形态 / 高力量 / 腐化常驻燃焰余烬
	var fire_rate: float = _demon_intensity * 22.0 + _corruption_intensity * 16.0
	if fire_rate > 1.0:
		_ember_accum += dt * fire_rate
		while _ember_accum >= 1.0:
			_ember_accum -= 1.0
			var from_sword: bool = (randf() < 0.42)
			var spawn_p: Vector2 = _cur_blade_base.lerp(_cur_blade_tip, randf()) if from_sword else (_cur_pelvis_pos + Vector2(randf_range(-64.0, 64.0), randf_range(-140.0, 40.0)))
			_embers.append({
				"pos": spawn_p,
				"vel": Vector2(randf_range(-26.0, 22.0), -randf_range(70.0, 155.0)),
				"age": 0.0,
				"life": randf_range(0.50, 0.98),
				"r": randf_range(2.4, 5.6),
				"corrupt": (_corruption_intensity > 0.5)
			})
	var k: int = _embers.size() - 1
	while k >= 0:
		var em: Dictionary = _embers[k]
		em["age"] = float(em["age"]) + dt
		if float(em["age"]) >= float(em["life"]):
			_embers.remove_at(k)
		else:
			var ep: Vector2 = em["pos"] + (em["vel"] as Vector2) * dt
			ep.x += sin(_idle_time * 3.0 + float(k)) * 18.0 * dt
			em["pos"] = ep
		k -= 1

	# 中毒绿瘴气泡 / 灾厄紫雾粒子
	var mote_rate: float = _poison_intensity * 10.0 + _doom_intensity * 10.0
	if mote_rate > 0.5:
		_mote_accum += dt * mote_rate
		while _mote_accum >= 1.0:
			_mote_accum -= 1.0
			var is_p: bool = (_poison_intensity >= _doom_intensity)
			_status_motes.append({
				"pos": _cur_pelvis_pos + Vector2(randf_range(-56.0, 56.0), randf_range(-90.0, 120.0)),
				"vel": Vector2(randf_range(-15.0, 15.0), -randf_range(35.0, 75.0)),
				"age": 0.0,
				"life": randf_range(0.65, 1.15),
				"r": randf_range(3.2, 6.8),
				"col": Color("#4ade80") if is_p else Color("#c084fc")
			})
	var m: int = _status_motes.size() - 1
	while m >= 0:
		var mt: Dictionary = _status_motes[m]
		mt["age"] = float(mt["age"]) + dt
		if float(mt["age"]) >= float(mt["life"]):
			_status_motes.remove_at(m)
		else:
			mt["pos"] = (mt["pos"] as Vector2) + (mt["vel"] as Vector2) * dt
		m -= 1


func _spawn_sparks(origin: Vector2, count: int, col: Color, min_spd: float, max_spd: float) -> void:
	for i in range(count):
		var ang: float = randf_range(-PI * 0.88, -PI * 0.12)
		var spd: float = randf_range(min_spd, max_spd)
		_sparks.append({
			"pos": origin + Vector2(randf_range(-8.0, 8.0), randf_range(-8.0, 8.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"age": 0.0,
			"life": randf_range(0.22, 0.44),
			"size": randf_range(3.0, 6.2),
			"col": col,
			"gravity": 820.0
		})


func _spawn_foot_dust(origin: Vector2, count: int) -> void:
	for i in range(count):
		_sparks.append({
			"pos": origin + Vector2(randf_range(-14.0, 14.0), 0.0),
			"vel": Vector2(randf_range(-90.0, 55.0), -randf_range(24.0, 72.0)),
			"age": 0.0,
			"life": randf_range(0.24, 0.42),
			"size": randf_range(5.2, 9.8),
			"col": Color(0.68, 0.62, 0.56, 0.52),
			"gravity": 130.0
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


## === Spine 同源高密度 Polygon2D 多骨骼线性混合蒙皮（2D LBS）+ FFD 自由形变网格类 ===

class _SkinnedMesh2D extends Polygon2D:
	var _bind_verts: PackedVector2Array = PackedVector2Array()
	var _norm_uvs: PackedVector2Array = PackedVector2Array()
	var _deformed_verts: PackedVector2Array = PackedVector2Array()
	var _bone_indices: PackedInt32Array = PackedInt32Array()   # 每顶点 4 个主导骨骼索引
	var _bone_weights: PackedFloat32Array = PackedFloat32Array() # 每顶点 4 个归一化骨骼权重

	func get_active_vertex_count() -> int:
		return _bind_verts.size()

	func build_from_texture(
			tex: Texture2D,
			cols: int,
			rows: int,
			origin_uv: Vector2,
			scale_k: float,
			bones: Array
		) -> void:
		if tex == null:
			return
		texture = tex
		var tw: float = float(tex.get_width())
		var th: float = float(tex.get_height())
		var img: Image = tex.get_image()

		# 1. 扫描哪些网格单元包含非透明像素（外扩 1 格安全边界防裁边），剔除纯空白背景三角形提升性能
		var cell_active: Array[bool] = []
		cell_active.resize(cols * rows)
		cell_active.fill(false)
		if img != null and not img.is_empty():
			var iw: int = img.get_width()
			var ih: int = img.get_height()
			var raw: PackedByteArray = img.get_data()
			for r in range(rows):
				var y0: int = maxi(0, int(floor(float(r) / float(rows) * float(ih))) - 2)
				var y1: int = mini(ih - 1, int(ceil(float(r + 1) / float(rows) * float(ih))) + 2)
				for c in range(cols):
					var x0: int = maxi(0, int(floor(float(c) / float(cols) * float(iw))) - 2)
					var x1: int = mini(iw - 1, int(ceil(float(c + 1) / float(cols) * float(iw))) + 2)
					var hit: bool = false
					var sy: int = y0
					while sy <= y1 and not hit:
						var sx: int = x0
						while sx <= x1:
							if raw[(sy * iw + sx) * 4 + 3] > 8:
								hit = true
								break
							sx += 3
						sy += 3
					cell_active[r * cols + c] = hit
		else:
			cell_active.fill(true)

		# 2. 收集活跃顶点与三角形拓扑（交替对角线切分消除网格不对称拉伸伪影）
		var grid_v_map: PackedInt32Array = PackedInt32Array()
		grid_v_map.resize((cols + 1) * (rows + 1))
		grid_v_map.fill(-1)

		var uvs_px := PackedVector2Array()
		var polys: Array = []

		for r in range(rows):
			for c in range(cols):
				if not cell_active[r * cols + c]:
					continue
				var g00: int = r * (cols + 1) + c
				var g10: int = g00 + 1
				var g01: int = (r + 1) * (cols + 1) + c
				var g11: int = g01 + 1
				for gk in [g00, g10, g01, g11]:
					if grid_v_map[gk] == -1:
						var gc: int = gk % (cols + 1)
						var gr: int = int(gk / (cols + 1))
						var nu: float = float(gc) / float(cols)
						var nv: float = float(gr) / float(rows)
						var idx_new: int = _bind_verts.size()
						grid_v_map[gk] = idx_new
						_norm_uvs.append(Vector2(nu, nv))
						uvs_px.append(Vector2(nu * tw, nv * th))
						_bind_verts.append(Vector2((nu - origin_uv.x) * scale_k, (nv - origin_uv.y) * scale_k))

				var i00: int = grid_v_map[g00]
				var i10: int = grid_v_map[g10]
				var i01: int = grid_v_map[g01]
				var i11: int = grid_v_map[g11]
				if ((r + c) % 2) == 0:
					polys.append(PackedInt32Array([i00, i10, i11]))
					polys.append(PackedInt32Array([i00, i11, i01]))
				else:
					polys.append(PackedInt32Array([i00, i10, i01]))
					polys.append(PackedInt32Array([i10, i11, i01]))

		_deformed_verts = _bind_verts.duplicate()
		uv = uvs_px
		polygon = _deformed_verts
		polygons = polys

		# 3. 基于骨骼线段高斯距离核预计算每顶点 Top-4 线性混合蒙皮权重
		var v_cnt: int = _bind_verts.size()
		var b_cnt: int = bones.size()
		_bone_indices.resize(v_cnt * 4)
		_bone_weights.resize(v_cnt * 4)

		for vi in range(v_cnt):
			var vp: Vector2 = _bind_verts[vi]
			var best_b: Array[int] = [0, 0, 0, 0]
			var best_w: Array[float] = [0.0, 0.0, 0.0, 0.0]
			for bi in range(b_cnt):
				var bd: Dictionary = bones[bi]
				var d: float = _point_to_segment_dist(vp, bd["a"], bd["b"])
				var rad: float = maxf(8.0, float(bd.get("radius", 40.0)))
				var ratio: float = d / rad
				var w: float = exp(-ratio * ratio * 2.15) + 0.0001 / (1.0 + ratio * ratio)
				for slot in range(4):
					if w > best_w[slot]:
						for sh_i in range(3, slot, -1):
							best_w[sh_i] = best_w[sh_i - 1]
							best_b[sh_i] = best_b[sh_i - 1]
						best_w[slot] = w
						best_b[slot] = bi
						break
			var w_sum: float = best_w[0] + best_w[1] + best_w[2] + best_w[3]
			if w_sum <= 0.00001:
				best_w[0] = 1.0
				w_sum = 1.0
			var base4: int = vi * 4
			for slot in range(4):
				_bone_indices[base4 + slot] = best_b[slot]
				_bone_weights[base4 + slot] = best_w[slot] / w_sum

	func apply_skinning_and_ffd(
			bone_deltas: Array,
			time_phase: float,
			breath_amt: float,
			hit_dent: float,
			sword_smear: float,
			is_body_mesh: bool
		) -> void:
		var v_cnt: int = _bind_verts.size()
		var b_cnt: int = bone_deltas.size()
		if v_cnt == 0 or b_cnt == 0:
			return
		for vi in range(v_cnt):
			var bp: Vector2 = _bind_verts[vi]
			var base4: int = vi * 4
			var out_p := Vector2.ZERO
			for slot in range(4):
				var w: float = _bone_weights[base4 + slot]
				if w <= 0.0005:
					continue
				var bi: int = _bone_indices[base4 + slot]
				if bi < b_cnt:
					var xf: Transform2D = bone_deltas[bi]
					out_p += (xf * bp) * w
				else:
					out_p += bp * w

			# Spine FFD 自由网格顶点形变层（无接缝有机细节）
			var nuv: Vector2 = _norm_uvs[vi]
			if is_body_mesh:
				# A) 胸廓吸气真实肌肉膨胀 FFD（作用于胸背区域 v ∈ [0.28, 0.48]）
				if nuv.y > 0.27 and nuv.y < 0.49:
					var chest_env: float = sin((nuv.y - 0.27) / 0.22 * PI)
					out_p.x += (nuv.x - 0.47) * 18.0 * breath_amt * chest_env
					out_p.y -= 3.2 * breath_amt * chest_env
				# B) 头盔后缘蓬松灰白刺发微风飘动 FFD（u < 0.52, v < 0.27）
				if nuv.y < 0.27 and nuv.x < 0.51:
					var hair_mask: float = clampf((0.51 - nuv.x) * 6.5, 0.0, 1.0)
					out_p.x -= sin(time_phase * 1.9 + nuv.y * 18.0) * 3.4 * hair_mask
					out_p.y += cos(time_phase * 1.6 + nuv.x * 14.0) * 1.8 * hair_mask
				# C) 宽松猩红灯笼战裤布料呼吸与步伐微浪 FFD（v ∈ [0.56, 0.76]）
				if nuv.y > 0.56 and nuv.y < 0.76:
					var cloth_env: float = sin((nuv.y - 0.56) / 0.20 * PI)
					out_p.x += sin(time_phase * 2.2 + nuv.y * 24.0) * 1.8 * cloth_env
				# D) 受击瞬间胸腹向内冲击凹陷压缩 FFD
				if hit_dent > 0.01 and nuv.y > 0.30 and nuv.y < 0.58:
					var dent_env: float = sin((nuv.y - 0.30) / 0.28 * PI)
					out_p.x -= 16.0 * hit_dent * dent_env
			elif sword_smear > 0.01:
				# 挥砍爆发瞬间宽刃大剑切向弧形速度残影拓宽 FFD（Spine Motion-Smear Mesh Deform）
				if nuv.x > 0.52 and nuv.y < 0.68:
					var tip_factor: float = clampf((nuv.x - 0.52) * 2.1, 0.0, 1.0)
					var tangent := Vector2(-out_p.y, out_p.x).normalized()
					out_p -= tangent * (18.0 * sword_smear * tip_factor)

			_deformed_verts[vi] = out_p
		polygon = _deformed_verts

	static func _point_to_segment_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
		var ab: Vector2 = b - a
		var len_sq: float = ab.length_squared()
		if len_sq < 0.0001:
			return p.distance_to(a)
		var t: float = clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
		return p.distance_to(a + ab * t)


## === 底层氛围光环画布（恶魔形态赤焰法阵 / 壁垒钢蓝护环 / 灾厄暗影） ===

class _BackAuraCanvas extends Node2D:
	var _rig: IroncladSpineRig = null

	func _init(rig: IroncladSpineRig) -> void:
		_rig = rig

	func _draw() -> void:
		if _rig == null:
			return
		if _rig._demon_intensity > 0.08 or _rig._corruption_intensity > 0.5:
			var is_cor: bool = (_rig._corruption_intensity > 0.5)
			var inten: float = maxf(_rig._demon_intensity, _rig._corruption_intensity * 0.85)
			var pulse: float = 0.72 + 0.28 * sin(_rig._idle_time * 2.2)
			var c_core: Color = Color(0.58, 0.16, 0.88, inten * 0.22 * pulse) if is_cor else Color(0.92, 0.18, 0.08, inten * 0.22 * pulse)
			var c_ring: Color = Color(0.78, 0.36, 1.0, inten * 0.65) if is_cor else Color(1.0, 0.42, 0.12, inten * 0.68)
			draw_circle(_rig._cur_pelvis_pos + Vector2(0.0, -56.0), 124.0, c_core)
			draw_arc(Vector2(_rig._cur_pelvis_pos.x, -8.0), 96.0, 0.0, TAU, 24, c_ring, 3.0, false)
		elif _rig._armor_aura_intensity > 0.4:
			draw_arc(Vector2(_rig._cur_pelvis_pos.x, -8.0), 88.0, 0.0, TAU, 22, Color(0.38, 0.82, 1.0, 0.38), 2.5, false)


## === 前景特效画布（三层油画质感熔岩刀光带 + 面具魔瞳流光 + 横剑护盾幻影 + 地裂与锻铁火星） ===

class _FrontVfxCanvas extends Node2D:
	var _rig: IroncladSpineRig = null

	func _init(rig: IroncladSpineRig) -> void:
		_rig = rig

	func _draw() -> void:
		if _rig == null:
			return

		# 1. 双手跳劈猛砸落地时的熔岩震裂冲击纹
		if _rig._ground_crack_alpha > 0.02:
			var ga: float = _rig._ground_crack_alpha
			var ip := Vector2(236.0, -6.0)
			draw_arc(ip, lerpf(28.0, 132.0, 1.0 - ga), 0.0, TAU, 24, Color(1.0, 0.46, 0.12, ga * 0.86), 4.5, false)
			draw_line(ip + Vector2(-82.0, 4.0), ip + Vector2(88.0, -4.0), Color(1.0, 0.88, 0.34, ga), 4.2, false)
			draw_line(ip + Vector2(-38.0, -10.0), ip + Vector2(54.0, 12.0), Color(0.96, 0.24, 0.10, ga * 0.9), 3.0, false)

		# 2. 古铜面具眼槽内的琥珀炽绿魔瞳呼吸幽光与觉醒灵火光尾
		if _rig._state != IroncladSpineRig.AnimState.DEATH:
			var pulse: float = 0.65 + 0.35 * sin(_rig._idle_time * 2.4) + _rig._demon_intensity * 0.4
			var eye_col: Color = Color(0.84, 0.38, 1.0, 0.36 * pulse) if _rig._corruption_intensity > 0.5 else Color(0.98, 0.78, 0.18, 0.34 * pulse)
			draw_circle(_rig._cur_eye_l, 6.2, eye_col)
			draw_circle(_rig._cur_eye_r, 5.0, eye_col)
			if _rig._demon_intensity > 0.15 or _rig._state in [IroncladSpineRig.AnimState.POWER_ROAR, IroncladSpineRig.AnimState.ATTACK_HEAVY_SLAM]:
				var tlen: float = 24.0 + _rig._demon_intensity * 30.0
				var t_end: Vector2 = _rig._cur_eye_l + Vector2(-tlen, -9.0 - sin(_rig._idle_time * 3.8) * 4.5)
				draw_line(_rig._cur_eye_l, t_end, Color(0.98, 0.56, 0.12, 0.68), 3.2, false)
				draw_line(_rig._cur_eye_l, _rig._cur_eye_l.lerp(t_end, 0.55), Color(1.0, 0.96, 0.58, 0.90), 1.8, false)

		# 3. 剑刃真实空间轨迹采样三层油画熔岩新月刀光带（血焰底带 -> 炽橙中锋 -> 耀白刃口）
		var n_s: int = _rig._slash_samples.size()
		if n_s >= 2:
			for i in range(n_s - 1):
				var s0: Dictionary = _rig._slash_samples[i]
				var s1: Dictionary = _rig._slash_samples[i + 1]
				var life: float = 1.0 - clampf(float(s1["age"]) / maxf(0.01, float(s1["max_age"])), 0.0, 1.0)
				var is_h: bool = bool(s1["heavy"])
				var b0: Vector2 = s0["base"]
				var t0: Vector2 = s0["tip"]
				var b1: Vector2 = s1["base"]
				var t1: Vector2 = s1["tip"]
				draw_colored_polygon(
					PackedVector2Array([b0.lerp(t0, 0.24), t0, t1, b1.lerp(t1, 0.24)]),
					Color(0.78, 0.12, 0.08, life * (0.62 if is_h else 0.45))
				)
				draw_colored_polygon(
					PackedVector2Array([b0.lerp(t0, 0.52), t0, t1, b1.lerp(t1, 0.52)]),
					Color(0.98, 0.48, 0.12, life * (0.82 if is_h else 0.68))
				)
				draw_colored_polygon(
					PackedVector2Array([b0.lerp(t0, 0.80), t0, t1, b1.lerp(t1, 0.80)]),
					Color(1.0, 0.96, 0.72, life * 0.94)
				)
				draw_line(t0, t1, Color(1.0, 1.0, 0.95, life), 4.4 if is_h else 3.2, false)

		# 4. 横剑铁壁招架时的重装锻钢金边护盾光影
		if _rig._shield_phantom_alpha > 0.02:
			var sa: float = _rig._shield_phantom_alpha
			var sc: Vector2 = _rig._cur_pelvis_pos + Vector2(76.0, -52.0)
			var sh_pts := PackedVector2Array([
				sc + Vector2(0.0, -92.0),
				sc + Vector2(52.0, -60.0),
				sc + Vector2(44.0, 42.0),
				sc + Vector2(0.0, 92.0),
				sc + Vector2(-44.0, 42.0),
				sc + Vector2(-52.0, -60.0)
			])
			draw_colored_polygon(sh_pts, Color(0.24, 0.74, 0.98, sa * 0.25))
			var sh_closed := PackedVector2Array(sh_pts)
			sh_closed.append(sh_pts[0])
			draw_polyline(sh_closed, Color(0.72, 0.94, 1.0, sa * 0.92), 4.0, false)
			draw_line(sc + Vector2(0.0, -80.0), sc + Vector2(0.0, 80.0), Color(1.0, 0.92, 0.58, sa * 0.78), 2.4, false)

		# 5. 状态粒子（燃焰余烬 / 剧毒绿泡 / 灾厄紫雾）与重力抛物线锻铁拉丝火花
		for em in _rig._embers:
			var er: float = 1.0 - clampf(float(em["age"]) / float(em["life"]), 0.0, 1.0)
			var ec: Color = Color(0.76, 0.28, 1.0, er * 0.86) if bool(em["corrupt"]) else Color(1.0, 0.44 + er * 0.44, 0.12, er * 0.88)
			draw_circle(em["pos"], float(em["r"]) * er, ec)

		for mt in _rig._status_motes:
			var mr: float = 1.0 - clampf(float(mt["age"]) / float(mt["life"]), 0.0, 1.0)
			var mc: Color = mt["col"]
			mc.a = sin(mr * PI) * 0.65
			draw_circle(mt["pos"], float(mt["r"]) * (0.7 + 0.3 * mr), mc)

		for sp in _rig._sparks:
			var sr: float = 1.0 - clampf(float(sp["age"]) / float(sp["life"]), 0.0, 1.0)
			var spos: Vector2 = sp["pos"]
			var svel: Vector2 = sp["vel"]
			var scol: Color = sp["col"]
			scol.a *= sr
			if float(sp["gravity"]) > 300.0:
				var tail: Vector2 = spos - svel.normalized() * (15.0 * sr + 4.0)
				draw_line(tail, spos, scol, float(sp["size"]) * 0.74, false)
				draw_circle(spos, float(sp["size"]) * 0.45 * sr, Color(1.0, 0.98, 0.86, sr))
			else:
				draw_circle(spos, float(sp["size"]) * (1.3 - sr * 0.4), scol)
