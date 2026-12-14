class_name VFXPlayer
extends Node2D

## 通用 2D 序列帧特效播放器（基于 AnimatedSprite2D + 高质感发光渐变 GPUParticles2D 占位）：
## 1. 按技能配置的 vfx_name 动态加载 res://assets/vfx/<vfx_name>/ 下的序列帧动画并播完自动销毁；
## 2. 暂缺序列帧贴图时自动平滑回退为发光渐变 GPUParticles2D 爆发粒子并在播完后自动销毁，控制台零报错。

signal playback_finished(vfx_name: String)

const VFX_SCENE_PATH: String = "res://presentation/components/vfx_player.tscn"

var _anim_sprite: AnimatedSprite2D = null
var _fallback_particles: GPUParticles2D = null
var _vfx_name: String = ""
var _using_sprite_frames: bool = false
var _auto_free: bool = true
var _finished: bool = false

static var _glow_tex_cache: GradientTexture2D = null


func _ready() -> void:
	_ensure_nodes()


func _ensure_nodes() -> void:
	if _anim_sprite == null:
		_anim_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if _anim_sprite == null:
			_anim_sprite = AnimatedSprite2D.new()
			_anim_sprite.name = "AnimatedSprite2D"
			add_child(_anim_sprite)
	if _fallback_particles == null:
		_fallback_particles = get_node_or_null("FallbackParticles") as GPUParticles2D
		if _fallback_particles == null:
			_fallback_particles = GPUParticles2D.new()
			_fallback_particles.name = "FallbackParticles"
			add_child(_fallback_particles)


func is_using_sprite_frames() -> bool:
	return _using_sprite_frames


func get_vfx_name() -> String:
	return _vfx_name


static func spawn_at(
		parent: Node,
		world_or_local_pos: Vector2,
		vfx_name: String,
		tint: Color = Color.WHITE,
		scale_factor: float = 1.0,
		flip_h: bool = false,
		fps: float = 18.0
	) -> VFXPlayer:
	var player: VFXPlayer = null
	if ResourceLoader.exists(VFX_SCENE_PATH):
		var packed: PackedScene = load(VFX_SCENE_PATH) as PackedScene
		if packed != null:
			player = packed.instantiate() as VFXPlayer
	if player == null:
		player = VFXPlayer.new()
	player.position = world_or_local_pos
	player.z_index = 260
	if parent != null:
		parent.add_child(player)
	player.play_vfx(vfx_name, tint, scale_factor, flip_h, fps, true)
	return player


func play_vfx(
		vfx_name: String,
		tint: Color = Color.WHITE,
		scale_factor: float = 1.0,
		flip_h: bool = false,
		fps: float = 18.0,
		auto_free: bool = true
	) -> void:
	_ensure_nodes()
	_vfx_name = vfx_name
	_auto_free = auto_free
	_finished = false

	var frames: SpriteFrames = AssetRegistry.resolve_vfx_frames(vfx_name, fps)
	if frames != null and frames.has_animation("play") and frames.get_frame_count("play") > 0:
		_using_sprite_frames = true
		_anim_sprite.visible = true
		_anim_sprite.sprite_frames = frames
		_anim_sprite.flip_h = flip_h
		_anim_sprite.modulate = tint
		var base_sz: Vector2 = frames.get_frame_texture("play", 0).get_size()
		var norm_scale: float = (260.0 / maxf(64.0, maxf(base_sz.x, base_sz.y))) * scale_factor
		_anim_sprite.scale = Vector2(norm_scale, norm_scale)
		var add_mat := CanvasItemMaterial.new()
		add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_anim_sprite.material = add_mat
		if not _anim_sprite.animation_finished.is_connected(_on_anim_finished):
			_anim_sprite.animation_finished.connect(_on_anim_finished, CONNECT_ONE_SHOT)
		_anim_sprite.play("play")

		# 同步叠加一簇轻量高亮火花粒子，让序列帧与目标打击点自然融为一体
		_configure_glow_particles(vfx_name, tint, scale_factor * 0.72, 10, 0.30)
		if is_inside_tree():
			_fallback_particles.emitting = true
		# 兜底安全定时（防止无头或动画异常挂起不释放）
		if is_inside_tree():
			var approx_dur: float = float(frames.get_frame_count("play")) / maxf(6.0, fps) + 0.14
			get_tree().create_timer(approx_dur, true, false, true).timeout.connect(_finish_and_cleanup, CONNECT_ONE_SHOT)
	else:
		_using_sprite_frames = false
		_anim_sprite.visible = false
		var burst_cnt: int = 24 if vfx_name in ["heavy_cleave", "power_aura", "shield_burst"] else 18
		var life_sec: float = 0.44 if vfx_name in ["power_aura", "shield_burst"] else 0.34
		_configure_glow_particles(vfx_name, tint, scale_factor, burst_cnt, life_sec)
		if is_inside_tree():
			_fallback_particles.restart()
			_fallback_particles.emitting = true
			get_tree().create_timer(life_sec + 0.12, true, false, true).timeout.connect(_finish_and_cleanup, CONNECT_ONE_SHOT)


func _configure_glow_particles(vfx_name: String, tint: Color, scale_factor: float, amount_val: int, lifetime_val: float) -> void:
	var preset_col: Color = _preset_color_for(vfx_name, tint)
	_fallback_particles.visible = true
	_fallback_particles.one_shot = true
	_fallback_particles.explosiveness = 0.88 if vfx_name != "power_aura" else 0.55
	_fallback_particles.amount = maxi(6, amount_val)
	_fallback_particles.lifetime = maxf(0.18, lifetime_val)
	_fallback_particles.texture = _get_glow_particle_texture()

	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_fallback_particles.material = add_mat

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 18.0 * scale_factor
	if vfx_name == "power_aura":
		pm.direction = Vector3(0.0, -1.0, 0.0)
		pm.spread = 48.0
		pm.initial_velocity_min = 90.0 * scale_factor
		pm.initial_velocity_max = 195.0 * scale_factor
		pm.gravity = Vector3(0.0, -60.0, 0.0)
	elif vfx_name == "shield_burst":
		pm.direction = Vector3(0.0, 0.0, 0.0)
		pm.spread = 180.0
		pm.initial_velocity_min = 120.0 * scale_factor
		pm.initial_velocity_max = 220.0 * scale_factor
		pm.gravity = Vector3(0.0, 20.0, 0.0)
	else:
		pm.direction = Vector3(1.0, -0.25, 0.0)
		pm.spread = 165.0
		pm.initial_velocity_min = 135.0 * scale_factor
		pm.initial_velocity_max = 290.0 * scale_factor
		pm.gravity = Vector3(0.0, 140.0, 0.0)
	pm.damping_min = 160.0
	pm.damping_max = 260.0
	pm.scale_min = 0.28 * scale_factor
	pm.scale_max = 0.72 * scale_factor

	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(1.0, 0.99, 0.94, 1.0),
		preset_col,
		Color(preset_col.r, preset_col.g, preset_col.b, 0.0)
	])
	grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	var grad_tex := GradientTexture1D.new()
	grad_tex.gradient = grad
	pm.color_ramp = grad_tex
	_fallback_particles.process_material = pm


static func _preset_color_for(vfx_name: String, tint: Color) -> Color:
	if tint != Color.WHITE:
		return tint
	match vfx_name:
		"slash_arc":
			return Color("#fb923c")
		"heavy_cleave":
			return Color("#f97316")
		"shield_burst":
			return Color("#38bdf8")
		"power_aura":
			return Color("#facc15")
		"poison_burst":
			return Color("#4ade80")
		"hit_spark":
			return Color("#fde047")
		_:
			return Color("#fbbf24")


static func _get_glow_particle_texture() -> GradientTexture2D:
	if _glow_tex_cache != null:
		return _glow_tex_cache
	var tex := GradientTexture2D.new()
	tex.width = 64
	tex.height = 64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	var g := Gradient.new()
	g.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 0.96, 0.85, 0.78),
		Color(1.0, 0.84, 0.55, 0.22),
		Color(1.0, 0.84, 0.55, 0.0)
	])
	g.offsets = PackedFloat32Array([0.0, 0.28, 0.65, 1.0])
	tex.gradient = g
	_glow_tex_cache = tex
	return _glow_tex_cache


func _on_anim_finished() -> void:
	_finish_and_cleanup()


func _finish_and_cleanup() -> void:
	if _finished:
		return
	_finished = true
	playback_finished.emit(_vfx_name)
	if _auto_free and is_inside_tree():
		queue_free()
