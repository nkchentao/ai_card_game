class_name HandArcLayout
extends Control

## 底部半弧形扇面手牌与《杀戮尖塔》手机版双模出牌控制器（纯表现交互，零核心规则计算）。
signal card_selected(card_uid: int)
signal selection_cleared()
signal card_play_requested(card_uid: int, target_enemy_index: int)
signal targeting_started(card_uid: int, origin_global: Vector2)
signal targeting_moved(pointer_global: Vector2)
signal targeting_ended()
signal play_zone_highlight_changed(active: bool, card_name: String)

enum InteractionMode {
	IDLE,
	PRESSING,
	DRAGGING_NON_TARGET,
	DRAGGING_TARGET
}

const CARD_SIZE: Vector2 = Vector2(158.0, 224.0)
const SELECTED_SCALE: float = 1.32
const DRAG_THRESHOLD: float = 18.0
const PLAY_LINE_RATIO: float = 0.64
const LERP_SPEED: float = 16.0

## 由外部（CombatView）注入的敌人命中测试回调：Callable(global_pos: Vector2) -> int（返回敌人索引或 -1）
var enemy_hit_test: Callable = Callable()
## 由外部注入的交互开关（例如挂起选牌或结算弹窗打开时禁止手牌交互）
var interaction_enabled: bool = true

var _entries: Array[Dictionary] = [] # {"uid", "view", "def", "playable", "target_type"}
var _selected_uid: int = -1
var _mode: InteractionMode = InteractionMode.IDLE
var _active_uid: int = -1
var _press_start_global: Vector2 = Vector2.ZERO
var _drag_pointer_global: Vector2 = Vector2.ZERO
var _last_play_zone_active: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false


func set_hand_cards(card_payloads: Array[Dictionary], card_db: CardDatabase) -> void:
	## card_payloads 每项包含：{"uid": int, "def": CardDefinition, "cost": int, "description": String, "playable": bool}
	_cancel_active_drag(false)

	var keep_selected: bool = false
	for p in card_payloads:
		if int(p.get("uid", -1)) == _selected_uid:
			keep_selected = true
			break
	if not keep_selected:
		_selected_uid = -1

	for entry in _entries:
		var old_v: CardView = entry["view"]
		if is_instance_valid(old_v):
			old_v.queue_free()
	_entries.clear()

	for p in card_payloads:
		var def: CardDefinition = p["def"]
		var uid: int = int(p["uid"])
		var cost_val: int = int(p["cost"])
		var desc: String = str(p["description"])
		var playable: bool = bool(p["playable"])

		var cv := CardView.new()
		cv.custom_minimum_size = CARD_SIZE
		cv.size = CARD_SIZE
		cv.pivot_offset = CARD_SIZE * 0.5
		cv.setup(def, card_db, desc, uid, cost_val)
		cv.card_press_started.connect(_on_card_press_started)
		add_child(cv)

		_entries.append({
			"uid": uid,
			"view": cv,
			"def": def,
			"playable": playable,
			"target_type": def.target
		})

	# 首次放入立即按弧形就位，避免从 (0,0) 飞入
	_snap_all_cards_to_targets()
	_refresh_card_visual_states()


func update_card_description(card_uid: int, desc: String) -> void:
	var entry: Dictionary = _find_entry(card_uid)
	if not entry.is_empty():
		(entry["view"] as CardView).update_description(desc)


func get_selected_card_uid() -> int:
	return _selected_uid


func get_selected_entry() -> Dictionary:
	return _find_entry(_selected_uid)


func clear_selection() -> void:
	if _selected_uid == -1 and _mode == InteractionMode.IDLE:
		return
	_cancel_active_drag(false)
	_selected_uid = -1
	_refresh_card_visual_states()
	selection_cleared.emit()


func try_play_selected_on_enemy(enemy_index: int) -> bool:
	## 供单手点选模式使用：已选中单体攻击牌时点击目标敌人直接打出
	if not interaction_enabled or _selected_uid == -1:
		return false
	var entry: Dictionary = _find_entry(_selected_uid)
	if entry.is_empty():
		return false
	if not bool(entry["playable"]):
		return false
	if str(entry["target_type"]) != "enemy":
		return false
	var uid: int = _selected_uid
	_selected_uid = -1
	_mode = InteractionMode.IDLE
	_active_uid = -1
	card_play_requested.emit(uid, enemy_index)
	return true


func try_play_selected_non_target() -> bool:
	## 供单手点选模式使用：已选中技能/能力牌时点击战场释放区直接打出
	if not interaction_enabled or _selected_uid == -1:
		return false
	var entry: Dictionary = _find_entry(_selected_uid)
	if entry.is_empty():
		return false
	if not bool(entry["playable"]):
		return false
	if str(entry["target_type"]) == "enemy":
		return false
	var uid: int = _selected_uid
	_selected_uid = -1
	_mode = InteractionMode.IDLE
	_active_uid = -1
	card_play_requested.emit(uid, 0)
	return true


## 纯数学弧形排布计算函数（支持云端 Godot Headless 单元测试直接断言）
static func compute_card_transforms(count: int, area_size: Vector2, selected_idx: int, card_size: Vector2 = CARD_SIZE) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if count <= 0:
		return result

	var center_x: float = area_size.x * 0.5
	var max_span: float = clampf(area_size.x - 300.0, 320.0, 820.0)
	var step_x: float = 132.0
	if count > 1 and float(count - 1) * step_x > max_span:
		step_x = max_span / float(count - 1)

	var max_angle_deg: float = minf(15.0, 3.2 * float(maxi(0, count - 1)))
	var max_arc_drop: float = minf(56.0, 10.5 * float(maxi(0, count - 1)))
	var half_span_idx: float = maxf(1.0, float(count - 1) * 0.5)

	for i in range(count):
		var offset_idx: float = float(i) - float(count - 1) * 0.5
		var t: float = 0.0 if count == 1 else (offset_idx / half_span_idx)
		var x_center: float = center_x + offset_idx * step_x
		var arc_drop: float = (t * t) * max_arc_drop
		var y_top: float = area_size.y - card_size.y * 0.72 + arc_drop
		var rot_deg: float = t * max_angle_deg
		var sc: Vector2 = Vector2.ONE
		var z_val: int = 10 + i

		if selected_idx != -1:
			if i == selected_idx:
				sc = Vector2(SELECTED_SCALE, SELECTED_SCALE)
				rot_deg = 0.0
				# 放大后向上抬起，保证完整卡片与底部描述文字清晰无遮挡
				y_top = area_size.y - card_size.y * 1.18
				z_val = 100
			else:
				var dist: int = i - selected_idx
				var dir: float = -1.0 if dist < 0 else 1.0
				var abs_d: int = absi(dist)
				var push: float = 54.0 if abs_d == 1 else (28.0 if abs_d == 2 else 12.0)
				x_center += dir * push

		result.append({
			"position": Vector2(x_center - card_size.x * 0.5, y_top),
			"rotation_deg": rot_deg,
			"scale": sc,
			"z_index": z_val
		})
	return result


func _process(delta: float) -> void:
	if _entries.is_empty():
		return
	var area_sz: Vector2 = size
	if area_sz.x <= 1.0 or area_sz.y <= 1.0:
		area_sz = get_viewport_rect().size

	var sel_idx: int = _find_index(_selected_uid)
	var targets: Array[Dictionary] = compute_card_transforms(_entries.size(), area_sz, sel_idx, CARD_SIZE)
	var weight: float = clampf(delta * LERP_SPEED, 0.0, 1.0)

	for i in range(_entries.size()):
		var entry: Dictionary = _entries[i]
		var uid: int = int(entry["uid"])
		var cv: CardView = entry["view"]
		var tgt: Dictionary = targets[i]
		var target_pos: Vector2 = tgt["position"]
		var target_rot: float = float(tgt["rotation_deg"])
		var target_scale: Vector2 = tgt["scale"]
		var target_z: int = int(tgt["z_index"])

		if _mode == InteractionMode.DRAGGING_NON_TARGET and uid == _active_uid:
			var local_ptr: Vector2 = _drag_pointer_global - global_position
			target_pos = local_ptr - CARD_SIZE * 0.5 - Vector2(0.0, 42.0)
			target_rot = 0.0
			target_scale = Vector2(1.16, 1.16)
			target_z = 120
		elif _mode == InteractionMode.DRAGGING_TARGET and uid == _active_uid:
			# 指向牌拖拽时，卡牌优雅悬停在底部正中上方，绝不被手指遮挡
			target_pos = Vector2(area_sz.x * 0.5 - CARD_SIZE.x * 0.5, area_sz.y - CARD_SIZE.y * 1.16)
			target_rot = 0.0
			target_scale = Vector2(1.18, 1.18)
			target_z = 120

		cv.position = cv.position.lerp(target_pos, weight)
		cv.rotation_degrees = lerpf(cv.rotation_degrees, target_rot, weight)
		cv.scale = cv.scale.lerp(target_scale, weight)
		cv.z_index = target_z


func _input(event: InputEvent) -> void:
	if not interaction_enabled or _mode == InteractionMode.IDLE:
		return

	if event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		_drag_pointer_global = mm.global_position
		_handle_pointer_move(mm.global_position)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			_handle_pointer_release(mb.global_position)


func _on_card_press_started(card_view: CardView, global_pos: Vector2) -> void:
	if not interaction_enabled:
		return
	var entry: Dictionary = _find_entry(card_view.card_uid)
	if entry.is_empty():
		return

	_mode = InteractionMode.PRESSING
	_active_uid = card_view.card_uid
	_press_start_global = global_pos
	_drag_pointer_global = global_pos


func _handle_pointer_move(global_pos: Vector2) -> void:
	var entry: Dictionary = _find_entry(_active_uid)
	if entry.is_empty():
		_cancel_active_drag(true)
		return

	if _mode == InteractionMode.PRESSING:
		if global_pos.distance_to(_press_start_global) < DRAG_THRESHOLD:
			return
		# 超过拖动阈值：仅可打出的牌进入拖拽出牌/瞄准；费用不足的牌仅选中放大查看
		if not bool(entry["playable"]):
			_selected_uid = _active_uid
			_mode = InteractionMode.IDLE
			_active_uid = -1
			_refresh_card_visual_states()
			card_selected.emit(_selected_uid)
			return

		_selected_uid = _active_uid
		if str(entry["target_type"]) == "enemy":
			_mode = InteractionMode.DRAGGING_TARGET
			var origin: Vector2 = _get_target_origin_global()
			targeting_started.emit(_active_uid, origin)
			targeting_moved.emit(global_pos)
		else:
			_mode = InteractionMode.DRAGGING_NON_TARGET
			_update_non_target_play_zone(global_pos, entry)
		_refresh_card_visual_states()
		return

	if _mode == InteractionMode.DRAGGING_NON_TARGET:
		_update_non_target_play_zone(global_pos, entry)
	elif _mode == InteractionMode.DRAGGING_TARGET:
		targeting_moved.emit(global_pos)
		_refresh_card_visual_states()


func _handle_pointer_release(global_pos: Vector2) -> void:
	var entry: Dictionary = _find_entry(_active_uid)
	var uid: int = _active_uid

	if _mode == InteractionMode.PRESSING:
		_mode = InteractionMode.IDLE
		_active_uid = -1
		if entry.is_empty():
			return
		# 轻点判定：
		if _selected_uid == uid:
			# 再次轻点已放大选中的非指向牌 -> 直接确认打出！
			if bool(entry["playable"]) and str(entry["target_type"]) != "enemy":
				_selected_uid = -1
				_refresh_card_visual_states()
				card_play_requested.emit(uid, 0)
			else:
				# 指向牌或不可打牌再次轻点 -> 保持放大或取消
				_refresh_card_visual_states()
		else:
			_selected_uid = uid
			_refresh_card_visual_states()
			card_selected.emit(_selected_uid)
		return

	if _mode == InteractionMode.DRAGGING_NON_TARGET:
		var in_play_zone: bool = _is_in_play_zone(global_pos)
		_cancel_active_drag(false)
		if in_play_zone and not entry.is_empty() and bool(entry["playable"]):
			_selected_uid = -1
			_refresh_card_visual_states()
			card_play_requested.emit(uid, 0)
		else:
			_selected_uid = -1
			_refresh_card_visual_states()
			selection_cleared.emit()
		return

	if _mode == InteractionMode.DRAGGING_TARGET:
		var hit_enemy_idx: int = _query_enemy_hit(global_pos)
		_cancel_active_drag(false)
		if hit_enemy_idx >= 0 and not entry.is_empty() and bool(entry["playable"]):
			_selected_uid = -1
			_refresh_card_visual_states()
			card_play_requested.emit(uid, hit_enemy_idx)
		else:
			_selected_uid = -1
			_refresh_card_visual_states()
			selection_cleared.emit()


func _update_non_target_play_zone(global_pos: Vector2, entry: Dictionary) -> void:
	var active: bool = _is_in_play_zone(global_pos)
	if active != _last_play_zone_active:
		_last_play_zone_active = active
		var def: CardDefinition = entry["def"]
		play_zone_highlight_changed.emit(active, def.name)
	_refresh_card_visual_states()


func _is_in_play_zone(global_pos: Vector2) -> bool:
	var vp_h: float = get_viewport_rect().size.y
	return global_pos.y < vp_h * PLAY_LINE_RATIO


func _query_enemy_hit(global_pos: Vector2) -> int:
	if enemy_hit_test.is_valid():
		return int(enemy_hit_test.call(global_pos))
	return -1


func _get_target_origin_global() -> Vector2:
	var area_sz: Vector2 = size if size.x > 1.0 else get_viewport_rect().size
	return global_position + Vector2(area_sz.x * 0.5, area_sz.y - CARD_SIZE.y * 1.18)


func _cancel_active_drag(emit_clear: bool) -> void:
	if _mode == InteractionMode.DRAGGING_TARGET:
		targeting_ended.emit()
	if _last_play_zone_active:
		_last_play_zone_active = false
		play_zone_highlight_changed.emit(false, "")
	_mode = InteractionMode.IDLE
	_active_uid = -1
	if emit_clear:
		selection_cleared.emit()


func _snap_all_cards_to_targets() -> void:
	if _entries.is_empty():
		return
	var area_sz: Vector2 = size if size.x > 1.0 else get_viewport_rect().size
	var sel_idx: int = _find_index(_selected_uid)
	var targets: Array[Dictionary] = compute_card_transforms(_entries.size(), area_sz, sel_idx, CARD_SIZE)
	for i in range(_entries.size()):
		var cv: CardView = _entries[i]["view"]
		var tgt: Dictionary = targets[i]
		cv.position = tgt["position"]
		cv.rotation_degrees = float(tgt["rotation_deg"])
		cv.scale = tgt["scale"]
		cv.z_index = int(tgt["z_index"])


func _refresh_card_visual_states() -> void:
	var hit_now: bool = (_mode == InteractionMode.DRAGGING_TARGET and _query_enemy_hit(_drag_pointer_global) >= 0)
	for entry in _entries:
		var uid: int = int(entry["uid"])
		var cv: CardView = entry["view"]
		var playable: bool = bool(entry["playable"])
		var is_enemy_target: bool = (str(entry["target_type"]) == "enemy")
		var selected: bool = (uid == _selected_uid)
		var ready: bool = false
		var hint: String = ""

		if _mode == InteractionMode.DRAGGING_NON_TARGET and uid == _active_uid:
			ready = _last_play_zone_active
			hint = "松手立即打出！" if ready else "向上拖入战场打出"
		elif _mode == InteractionMode.DRAGGING_TARGET and uid == _active_uid:
			ready = hit_now
			hint = "松手攻击目标！" if hit_now else "拖向敌人选择目标"
		elif selected:
			if not playable:
				hint = "能量不足"
			elif is_enemy_target:
				hint = "拖向敌人 / 点击敌人打出"
			else:
				hint = "上拖战场 / 再点打出"

		cv.set_card_state(selected, playable, hint, ready)


func _find_index(uid: int) -> int:
	for i in range(_entries.size()):
		if int(_entries[i]["uid"]) == uid:
			return i
	return -1


func _find_entry(uid: int) -> Dictionary:
	var idx: int = _find_index(uid)
	if idx == -1:
		return {}
	return _entries[idx]
