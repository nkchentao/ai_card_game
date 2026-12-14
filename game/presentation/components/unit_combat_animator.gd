class_name UnitCombatAnimator
extends RefCounted

## 全角色与怪物共用的程序化战斗表现控制器（基于单张高完成度静态立绘）：
## 1. 默认挂载循环 Tween 实现细腻呼吸缩放起伏（0.98 ~ 1.02，轴心锁定脚底，避免立绘飘空）；
## 2. 攻击前冲：攻击者贴图朝目标快速前冲 65px（0.08s）触发命中后再弹性退回（0.15s），删除一切简陋几何线条；
## 3. 受击闪白：命中瞬间驱动挂载的受击闪白着色器 flash_modifier = 1.0 并在 0.08s 内平滑渐隐。

const BREATHE_MIN_SCALE: float = 0.98
const BREATHE_MAX_SCALE: float = 1.02
const BREATHE_HALF_CYCLE_SEC: float = 1.15

const ATTACK_LUNGE_DISTANCE_PX: float = 65.0
const ATTACK_LUNGE_DURATION_SEC: float = 0.08
const ATTACK_RETURN_DURATION_SEC: float = 0.15

const HIT_FLASH_PEAK: float = 1.0
const HIT_FLASH_FADE_SEC: float = 0.08

var _host: Control = null
var _pivot: Control = null
var _sprite_rect: TextureRect = null
var _shader_mat: ShaderMaterial = null
var _base_pos: Vector2 = Vector2(6.0, 4.0)
var _breathe_tween: Tween = null
var _action_tween: Tween = null
var _flash_tween: Tween = null
var _breathing_paused: bool = false


func bind(host: Control, pivot: Control, sprite_rect: TextureRect, shader_mat: ShaderMaterial, base_pos: Vector2 = Vector2(6.0, 4.0)) -> void:
	_host = host
	_pivot = pivot
	_sprite_rect = sprite_rect
	_shader_mat = shader_mat
	_base_pos = base_pos
	_lock_bottom_pivot()
	start_idle_breathing()


func set_shader_material(shader_mat: ShaderMaterial) -> void:
	_shader_mat = shader_mat


func _lock_bottom_pivot() -> void:
	if _pivot != null:
		_pivot.pivot_offset = Vector2(_pivot.size.x * 0.5, _pivot.size.y * 0.94)
	if _sprite_rect != null:
		_sprite_rect.pivot_offset = Vector2(_sprite_rect.size.x * 0.5, _sprite_rect.size.y * 0.94)


func start_idle_breathing() -> void:
	if _host == null or _sprite_rect == null or not _host.is_inside_tree():
		return
	if _breathing_paused:
		return
	stop_idle_breathing()
	_lock_bottom_pivot()
	_sprite_rect.scale = Vector2(1.0, BREATHE_MIN_SCALE)
	_breathe_tween = _host.create_tween()
	_breathe_tween.set_loops()
	_breathe_tween.tween_property(_sprite_rect, "scale", Vector2(1.01, BREATHE_MAX_SCALE), BREATHE_HALF_CYCLE_SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_breathe_tween.tween_property(_sprite_rect, "scale", Vector2(0.995, BREATHE_MIN_SCALE), BREATHE_HALF_CYCLE_SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func stop_idle_breathing() -> void:
	if _breathe_tween != null and _breathe_tween.is_valid():
		_breathe_tween.kill()
	_breathe_tween = null


func set_breathing_paused(paused: bool) -> void:
	_breathing_paused = paused
	if paused:
		stop_idle_breathing()
	else:
		start_idle_breathing()


func is_bound() -> bool:
	return _host != null and _pivot != null and _sprite_rect != null and not _breathing_paused


func is_breathing_active() -> bool:
	return _breathe_tween != null and _breathe_tween.is_valid() and _breathe_tween.is_running()


func play_attack_lunge(dir_x: float, on_impact: Callable = Callable(), extra_px: float = 0.0) -> void:
	## 通用前冲打击动作：朝目标极速前冲 65px（0.08s）触发命中瞬间，随后弹性退回（0.15s）
	if _host == null or _pivot == null:
		return
	_lock_bottom_pivot()
	_kill_action_tween()
	if not _host.is_inside_tree():
		if on_impact.is_valid():
			on_impact.call()
		return
	var dist: float = ATTACK_LUNGE_DISTANCE_PX + extra_px
	_action_tween = _host.create_tween()
	_action_tween.tween_property(_pivot, "position", _base_pos + Vector2(dist * dir_x, -6.0), ATTACK_LUNGE_DURATION_SEC).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_action_tween.parallel().tween_property(_pivot, "rotation_degrees", 7.0 * dir_x, ATTACK_LUNGE_DURATION_SEC)
	_action_tween.parallel().tween_property(_pivot, "scale", Vector2(1.06, 0.96), ATTACK_LUNGE_DURATION_SEC)
	if on_impact.is_valid():
		_action_tween.tween_callback(on_impact)
	_action_tween.tween_property(_pivot, "position", _base_pos, ATTACK_RETURN_DURATION_SEC).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_action_tween.parallel().tween_property(_pivot, "rotation_degrees", 0.0, ATTACK_RETURN_DURATION_SEC)
	_action_tween.parallel().tween_property(_pivot, "scale", Vector2.ONE, ATTACK_RETURN_DURATION_SEC)


func play_hit_flash(flash_col: Color = Color(1.0, 0.99, 0.96, 1.0), peak: float = HIT_FLASH_PEAK, fade_sec: float = HIT_FLASH_FADE_SEC) -> void:
	## 受击瞬间将着色器 flash_modifier 置为 1.0，并在 0.08s 内平滑渐隐回 0.0
	if _shader_mat == null:
		return
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_shader_mat.set_shader_parameter("flash_color", flash_col)
	_shader_mat.set_shader_parameter("flash_modifier", peak)
	_shader_mat.set_shader_parameter("hit_flash", peak)
	if _host == null or not _host.is_inside_tree():
		return
	_flash_tween = _host.create_tween()
	_flash_tween.tween_method(
		func(v: float) -> void:
			if _shader_mat != null:
				_shader_mat.set_shader_parameter("flash_modifier", v)
				_shader_mat.set_shader_parameter("hit_flash", v),
		peak,
		0.0,
		maxf(0.04, fade_sec)
	)


func get_flash_modifier() -> float:
	if _shader_mat == null:
		return 0.0
	return float(_shader_mat.get_shader_parameter("flash_modifier"))


func reset_pose() -> void:
	_kill_action_tween()
	if _pivot != null:
		_pivot.position = _base_pos
		_pivot.rotation_degrees = 0.0
		_pivot.scale = Vector2.ONE
	if _sprite_rect != null:
		_sprite_rect.scale = Vector2.ONE
	if _shader_mat != null:
		_shader_mat.set_shader_parameter("flash_modifier", 0.0)
		_shader_mat.set_shader_parameter("hit_flash", 0.0)


func _kill_action_tween() -> void:
	if _action_tween != null and _action_tween.is_valid():
		_action_tween.kill()
	_action_tween = null
