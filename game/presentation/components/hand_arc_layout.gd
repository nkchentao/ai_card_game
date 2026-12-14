class_name HandArcLayout
extends Control

## 底部半弧形扇面手牌与《杀戮尖塔》手机版双模出牌控制器：
## 支持旧牌平滑复用让位、新抽牌从抽牌堆坐标依次错峰划弧飞入、精确屏幕坐标快照移交。
signal card_selected(card_uid: int)
signal selection_cleared()
signal card_play_requested(card_uid: int, target_enemy_index: int)
signal targeting_started(card_uid: int, origin_global: Vector2)
signal targeting_moved(pointer_global: Vector2)
signal targeting_ended()
signal play_zone_highlight_changed(active: bool, card_name: String)
signal card_draw_launched()
signal hand_choice_selection_changed(selected_uids: Array[int])

enum InteractionMode {
	IDLE,
	PRESSING,
	DRAGGING_NON_TARGET,
	DRAGGING_TARGET
}

const CARD_SIZE: Vector2 = CardView.DEFAULT_SIZE
const HOVER_SCALE: float = 1.18
const SELECTED_SCALE: float = 1.32
const DRAG_THRESHOLD: float = 18.0
const PLAY_LINE_RATIO: float = 0.64
const LERP_SPEED: float = 15.0
const DRAW_STAGGER_SEC: float = 0.065

## 由外部（CombatView）注入的敌人命中测试回调：Callable(global_pos: Vector2) -> int
var enemy_hit_test: Callable = Callable()
var interaction_enabled: bool = true

var _entries: Array[Dictionary] = [] # {"uid", "view", "def", "desc", "playable", "target_type", "draw_delay", "draw_launched"}
var _selected_uid: int = -1
var _hovered_uid: int = -1
var _mode: InteractionMode = InteractionMode.IDLE
var _active_uid: int = -1
var _press_start_global: Vector2 = Vector2.ZERO
var _drag_pointer_global: Vector2 = Vector2.ZERO
var _last_play_zone_active: bool = false

# 《杀戮尖塔》原位手牌选择确认模式（弃牌 / 消耗 / 升级 / 夜魇 / 奇巧）
var _selection_mode: bool = false
var _selection_max_count: int = 1
var _selection_action_label: String = "丢弃"
var _selection_eligible_uids: Dictionary = {} # 空字典表示全部手牌可选；非空则仅白名单内可选
var _selection_highlighted_uids: Dictionary = {} # 弃牌选择时的奇巧(Sly)高亮推荐牌 uid 集合
var _choice_selected_uids: Array[int] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false


func reset_hand() -> void:
	_cancel_active_drag(false)
	_selected_uid = -1
	_hovered_uid = -1
	_selection_mode = false
	_choice_selected_uids.clear()
	_selection_eligible_uids.clear()
	_selection_highlighted_uids.clear()
	for entry in _entries:
		var old_v: CardView = entry["view"]
		if is_instance_valid(old_v):
			old_v.queue_free()
	_entries.clear()


func enter_selection_mode(
		max_select: int,
		action_label: String,
		eligible_uids: Dictionary = {},
		highlighted_uids: Dictionary = {}
	) -> void:
	## 开启《杀戮尖塔》原位手牌多选模式：玩家直接点击底部手牌使其飞升至中央待确认区（弃牌时奇巧牌自动金黄高亮！）
	_cancel_active_drag(false)
	_selected_uid = -1
	_selection_mode = true
	_selection_max_count = maxi(1, max_select)
	_selection_action_label = action_label
	_selection_eligible_uids = eligible_uids.duplicate()
	_selection_highlighted_uids = highlighted_uids.duplicate()
	_choice_selected_uids.clear()
	_refresh_card_visual_states()
	hand_choice_selection_changed.emit(_choice_selected_uids.duplicate())


func exit_selection_mode() -> void:
	if not _selection_mode and _choice_selected_uids.is_empty():
		return
	_selection_mode = false
	_choice_selected_uids.clear()
	_selection_eligible_uids.clear()
	_selection_highlighted_uids.clear()
	_refresh_card_visual_states()


func is_in_selection_mode() -> bool:
	return _selection_mode


func get_selected_choice_uids() -> Array[int]:
	return _choice_selected_uids.duplicate()


func toggle_choice_card(uid: int) -> void:
	if not _selection_mode:
		return
	if not _is_uid_choice_eligible(uid):
		return
	if _choice_selected_uids.has(uid):
		_choice_selected_uids.erase(uid)
	else:
		if _choice_selected_uids.size() >= _selection_max_count:
			if _selection_max_count == 1:
				_choice_selected_uids.clear()
			else:
				return
		_choice_selected_uids.append(uid)
	_refresh_card_visual_states()
	hand_choice_selection_changed.emit(_choice_selected_uids.duplicate())


func _is_uid_choice_eligible(uid: int) -> bool:
	if _selection_eligible_uids.is_empty():
		return true
	return _selection_eligible_uids.has(uid)


func clear_non_retained_cards(retained_uids: Dictionary = {}) -> void:
	## 回合结束弃牌时立即将非保留手牌节点从扇面移除，确保洗牌后重抽到相同 uid 的牌也会重新从抽牌堆飞入手牌！
	_cancel_active_drag(false)
	_selected_uid = -1
	var kept: Array[Dictionary] = []
	for entry in _entries:
		var uid: int = int(entry["uid"])
		if retained_uids.has(uid):
			kept.append(entry)
		else:
			var cv: CardView = entry["view"]
			if is_instance_valid(cv):
				cv.queue_free()
	_entries = kept


func set_hand_cards(
		card_payloads: Array[Dictionary],
		card_db: CardDatabase,
		draw_origin_global: Vector2 = Vector2.ZERO,
		extra_draw_delay: float = 0.0
	) -> void:
	## 按 uid 智能复用已有手牌（平滑过渡不闪跳）；新抽到的牌从左下抽牌堆坐标错峰飞入！
	_cancel_active_drag(false)

	var keep_selected: bool = false
	for p in card_payloads:
		if int(p.get("uid", -1)) == _selected_uid:
			keep_selected = true
			break
	if not keep_selected:
		_selected_uid = -1

	var existing_by_uid: Dictionary = {}
	for entry in _entries:
		existing_by_uid[int(entry["uid"])] = entry

	var next_entries: Array[Dictionary] = []
	var kept_uids: Dictionary = {}
	var new_card_index: int = 0
	var use_draw_origin: bool = (draw_origin_global != Vector2.ZERO)

	for p in card_payloads:
		var def: CardDefinition = p["def"]
		var uid: int = int(p["uid"])
		var cost_val: int = int(p["cost"])
		var desc: String = str(p["description"])
		var disp_name: String = str(p.get("display_name", def.name))
		var playable: bool = bool(p["playable"])
		var unplayable_reason: String = str(p.get("unplayable_reason", ""))
		var is_upg: bool = bool(p.get("upgraded", disp_name.ends_with("+")))
		var is_cost_red: bool = bool(p.get("cost_reduced", false))
		var is_bonus: bool = bool(p.get("bonus_highlighted", false))
		var blood_def: int = int(p.get("blood_deficit", 0))
		var charge_cur: int = int(p.get("charge_current", 0))
		var enh_stacks: int = int(p.get("enhance_stacks", 0))

		if existing_by_uid.has(uid):
			var old_entry: Dictionary = existing_by_uid[uid]
			var old_cv: CardView = old_entry["view"]
			var prev_def: CardDefinition = old_entry["def"]
			var prev_upg: bool = bool(old_entry.get("upgraded", false))
			var did_transform: bool = (prev_def != null and (prev_def.id != def.id or prev_upg != is_upg))
			old_cv.setup(def, card_db, desc, uid, cost_val, disp_name, is_upg, is_cost_red)
			old_cv.set_runtime_mechanics_meta(blood_def, charge_cur, enh_stacks)
			old_entry["def"] = def
			old_entry["desc"] = desc
			old_entry["playable"] = playable
			old_entry["unplayable_reason"] = unplayable_reason
			old_entry["upgraded"] = is_upg
			old_entry["bonus_highlighted"] = is_bonus
			old_entry["target_type"] = def.target
			if did_transform:
				old_cv.play_transform_flip()
			next_entries.append(old_entry)
			kept_uids[uid] = true
		else:
			var cv := CardView.new()
			cv.custom_minimum_size = CARD_SIZE
			cv.size = CARD_SIZE
			cv.pivot_offset = CARD_SIZE * 0.5
			cv.setup(def, card_db, desc, uid, cost_val, disp_name, is_upg, is_cost_red)
			cv.set_runtime_mechanics_meta(blood_def, charge_cur, enh_stacks)
			cv.card_press_started.connect(_on_card_press_started)
			cv.card_hover_started.connect(_on_card_hover_started)
			cv.card_hover_ended.connect(_on_card_hover_ended)
			add_child(cv)

			var delay_val: float = 0.0
			var launched: bool = true
			var showcase_delay: float = float(p.get("showcase_delay", 0.0))
			if showcase_delay > 0.001:
				var area_sz_s: Vector2 = size if (size.x > 1.0 and size.y > 1.0) else (get_viewport_rect().size if is_inside_tree() else Vector2(1280.0, 720.0))
				cv.position = Vector2(area_sz_s.x * 0.5 - CARD_SIZE.x * 0.5, area_sz_s.y - CARD_SIZE.y * 0.85)
				cv.scale = Vector2(0.92, 0.92)
				cv.rotation_degrees = 0.0
				delay_val = showcase_delay
				cv.visible = false
				launched = false
			elif use_draw_origin:
				var local_origin: Vector2 = draw_origin_global - global_position
				cv.position = local_origin - CARD_SIZE * 0.5
				cv.scale = Vector2(0.22, 0.22)
				cv.rotation_degrees = -30.0
				delay_val = extra_draw_delay + float(new_card_index) * DRAW_STAGGER_SEC
				if delay_val > 0.001:
					cv.visible = false
					launched = false
				else:
					cv.visible = true
					launched = true
					card_draw_launched.emit()
				new_card_index += 1

			next_entries.append({
				"uid": uid,
				"view": cv,
				"def": def,
				"desc": desc,
				"playable": playable,
				"unplayable_reason": unplayable_reason,
				"upgraded": is_upg,
				"bonus_highlighted": is_bonus,
				"target_type": def.target,
				"draw_delay": delay_val,
				"draw_launched": launched
			})

	# 释放已经离手（打出 / 消耗 / 弃掉）的旧节点
	for old_uid in existing_by_uid.keys():
		if not kept_uids.has(old_uid):
			var dead_cv: CardView = existing_by_uid[old_uid]["view"]
			if is_instance_valid(dead_cv):
				dead_cv.queue_free()

	_entries = next_entries
	if not use_draw_origin:
		_snap_all_cards_to_targets()
	_refresh_card_visual_states()


func snapshot_hand_transforms() -> Dictionary:
	## 抓取当前所有手牌的精确全局中心坐标、倾角与缩放，供 CardFlightLayer 无缝接力起飞
	var result: Dictionary = {}
	for entry in _entries:
		var cv: CardView = entry["view"]
		if not is_instance_valid(cv):
			continue
		var uid: int = int(entry["uid"])
		result[uid] = {
			"uid": uid,
			"def": entry["def"],
			"desc": str(entry.get("desc", "")),
			"center_global": global_position + cv.position + cv.size * 0.5,
			"rotation_deg": cv.rotation_degrees,
			"scale": cv.scale
		}
	return result


func snapshot_all_hand_list() -> Array[Dictionary]:
	var snap_map: Dictionary = snapshot_hand_transforms()
	var list: Array[Dictionary] = []
	for entry in _entries:
		var uid: int = int(entry["uid"])
		if snap_map.has(uid):
			list.append(snap_map[uid])
	return list


func get_pending_draw_flight_count() -> int:
	var cnt: int = 0
	for entry in _entries:
		if not bool(entry.get("draw_launched", true)):
			cnt += 1
	return cnt


func get_hand_drop_center_global() -> Vector2:
	var area_sz: Vector2 = size if (size.x > 1.0 and size.y > 1.0) else (get_viewport_rect().size if is_inside_tree() else Vector2(1280.0, 720.0))
	return global_position + Vector2(area_sz.x * 0.5, area_sz.y - CARD_SIZE.y * 0.42)


func update_card_description(card_uid: int, desc: String) -> void:
	var entry: Dictionary = _find_entry(card_uid)
	if not entry.is_empty():
		entry["desc"] = desc
		(entry["view"] as CardView).update_description(desc)


func update_card_bonus_highlight(card_uid: int, highlighted: bool) -> void:
	var entry: Dictionary = _find_entry(card_uid)
	if not entry.is_empty():
		entry["bonus_highlighted"] = highlighted
		_refresh_card_visual_states()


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


## 纯数学弧形排布计算函数（支持悬停放大 scale=1.18 + 上移 + z_index 置顶与云端 Godot Headless 单元测试直接断言）
static func compute_card_transforms(count: int, area_size: Vector2, selected_idx: int, card_size: Vector2 = CARD_SIZE, hovered_idx: int = -1) -> Array[Dictionary]:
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

	var focus_idx: int = selected_idx if selected_idx != -1 else hovered_idx
	var is_select_focus: bool = (selected_idx != -1)

	for i in range(count):
		var offset_idx: float = float(i) - float(count - 1) * 0.5
		var t: float = 0.0 if count == 1 else (offset_idx / half_span_idx)
		var x_center: float = center_x + offset_idx * step_x
		var arc_drop: float = (t * t) * max_arc_drop
		var y_top: float = area_size.y - card_size.y * 0.78 + arc_drop
		var rot_deg: float = t * max_angle_deg
		var sc: Vector2 = Vector2.ONE
		var z_val: int = 10 + i

		if focus_idx != -1:
			if i == focus_idx:
				var f_sc: float = SELECTED_SCALE if is_select_focus else HOVER_SCALE
				sc = Vector2(f_sc, f_sc)
				rot_deg = 0.0
				y_top = area_size.y - card_size.y * (1.16 if is_select_focus else 1.02)
				z_val = 100 if is_select_focus else 95
			else:
				var dist: int = i - focus_idx
				var dir: float = -1.0 if dist < 0 else 1.0
				var abs_d: int = absi(dist)
				var base_push: float = (54.0 if abs_d == 1 else (28.0 if abs_d == 2 else 12.0))
				var push: float = base_push if is_select_focus else base_push * 0.62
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

	var weight: float = clampf(delta * LERP_SPEED, 0.0, 1.0)

	# 《杀戮尖塔》原位手牌选择模式：未选中的牌保留在底部扇面，已选中的牌丝滑飞升至屏幕正中待确认区！
	if _selection_mode:
		var unselected_indices: Array[int] = []
		for i in range(_entries.size()):
			var uid_i: int = int(_entries[i]["uid"])
			if not _choice_selected_uids.has(uid_i):
				unselected_indices.append(i)
		var base_targets: Array[Dictionary] = compute_card_transforms(unselected_indices.size(), area_sz, -1, CARD_SIZE)
		var unsel_pos_map: Dictionary = {}
		for k in range(unselected_indices.size()):
			unsel_pos_map[unselected_indices[k]] = base_targets[k]

		var vp_sz: Vector2 = get_viewport_rect().size
		var stage_center_y_global: float = vp_sz.y * 0.36
		var stage_y_local: float = stage_center_y_global - global_position.y - CARD_SIZE.y * 0.5
		var sel_total: int = _choice_selected_uids.size()
		var sel_step_x: float = minf(212.0, (area_sz.x - 160.0) / maxf(1.0, float(sel_total)))

		for i in range(_entries.size()):
			var entry: Dictionary = _entries[i]
			var uid: int = int(entry["uid"])
			var cv: CardView = entry["view"]
			if not bool(entry.get("draw_launched", true)):
				entry["draw_launched"] = true
				cv.visible = true

			var target_pos: Vector2
			var target_rot: float = 0.0
			var target_scale: Vector2 = Vector2.ONE
			var target_z: int = 10 + i

			var slot_idx: int = _choice_selected_uids.find(uid)
			if slot_idx >= 0:
				var off_x: float = (float(slot_idx) - float(sel_total - 1) * 0.5) * sel_step_x
				target_pos = Vector2(area_sz.x * 0.5 + off_x - CARD_SIZE.x * 0.5, stage_y_local)
				target_rot = 0.0
				target_scale = Vector2(1.12, 1.12)
				target_z = 120 + slot_idx
			else:
				var tgt_u: Dictionary = unsel_pos_map.get(i, {})
				target_pos = tgt_u.get("position", cv.position)
				target_rot = float(tgt_u.get("rotation_deg", 0.0))
				target_scale = tgt_u.get("scale", Vector2.ONE)
				target_z = int(tgt_u.get("z_index", 10 + i))

			cv.position = cv.position.lerp(target_pos, weight)
			cv.rotation_degrees = lerpf(cv.rotation_degrees, target_rot, weight)
			cv.scale = cv.scale.lerp(target_scale, weight)
			cv.z_index = target_z
		return

	var sel_idx: int = _find_index(_selected_uid)
	var hov_idx: int = _find_index(_hovered_uid) if (_mode == InteractionMode.IDLE and interaction_enabled) else -1
	var targets: Array[Dictionary] = compute_card_transforms(_entries.size(), area_sz, sel_idx, CARD_SIZE, hov_idx)

	for i in range(_entries.size()):
		var entry: Dictionary = _entries[i]
		var uid: int = int(entry["uid"])
		var cv: CardView = entry["view"]

		# 处理新抽牌的错峰延迟起飞（从左下抽牌堆依次飞入）
		if not bool(entry.get("draw_launched", true)):
			var rem: float = float(entry.get("draw_delay", 0.0)) - delta
			entry["draw_delay"] = rem
			if rem > 0.0:
				continue
			entry["draw_launched"] = true
			cv.visible = true
			card_draw_launched.emit()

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


func _on_card_hover_started(card_view: CardView) -> void:
	if _selection_mode or not interaction_enabled:
		return
	_hovered_uid = card_view.card_uid


func _on_card_hover_ended(card_view: CardView) -> void:
	if _hovered_uid == card_view.card_uid:
		_hovered_uid = -1


func _on_card_press_started(card_view: CardView, global_pos: Vector2) -> void:
	if _selection_mode:
		toggle_choice_card(card_view.card_uid)
		return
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
			card_selected.emit(_selected_uid)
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
		if _selected_uid == uid:
			if bool(entry["playable"]) and str(entry["target_type"]) != "enemy":
				_selected_uid = -1
				_refresh_card_visual_states()
				card_play_requested.emit(uid, 0)
			else:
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
	var hov_idx: int = _find_index(_hovered_uid) if (_mode == InteractionMode.IDLE and interaction_enabled) else -1
	var targets: Array[Dictionary] = compute_card_transforms(_entries.size(), area_sz, sel_idx, CARD_SIZE, hov_idx)
	for i in range(_entries.size()):
		var cv: CardView = _entries[i]["view"]
		var tgt: Dictionary = targets[i]
		cv.position = tgt["position"]
		cv.rotation_degrees = float(tgt["rotation_deg"])
		cv.scale = tgt["scale"]
		cv.z_index = int(tgt["z_index"])


func _refresh_card_visual_states() -> void:
	if _selection_mode:
		for entry in _entries:
			var uid: int = int(entry["uid"])
			var cv: CardView = entry["view"]
			var eligible: bool = _is_uid_choice_eligible(uid)
			var picked: bool = _choice_selected_uids.has(uid)
			var is_sly_hl: bool = _selection_highlighted_uids.has(uid)
			var hint_s: String = ""
			if picked:
				hint_s = "★ 弃置触发奇巧" if is_sly_hl else "点击放回手牌"
			elif eligible:
				hint_s = "★ 奇巧：弃置免费打出" if is_sly_hl else "点击选中%s" % _selection_action_label
			else:
				hint_s = "不可选择"
			cv.set_card_state(picked, eligible, hint_s, false, false, picked or (eligible and is_sly_hl))
		return

	var hit_now: bool = (_mode == InteractionMode.DRAGGING_TARGET and _query_enemy_hit(_drag_pointer_global) >= 0)
	for entry in _entries:
		var uid: int = int(entry["uid"])
		var cv: CardView = entry["view"]
		var playable: bool = bool(entry["playable"])
		var is_enemy_target: bool = (str(entry["target_type"]) == "enemy")
		var selected: bool = (uid == _selected_uid)
		var ready: bool = false
		var hint: String = ""

		var dragging: bool = false
		if _mode == InteractionMode.DRAGGING_NON_TARGET and uid == _active_uid:
			dragging = true
			ready = _last_play_zone_active
			hint = "松手立即打出！" if ready else "向上拖入战场打出"
		elif _mode == InteractionMode.DRAGGING_TARGET and uid == _active_uid:
			dragging = true
			ready = hit_now
			hint = "松手攻击目标！" if hit_now else "拖向敌人选择目标"
		elif selected:
			if not playable:
				var reason_txt: String = str(entry.get("unplayable_reason", ""))
				hint = reason_txt if not reason_txt.is_empty() else "无法打出"
			elif is_enemy_target:
				hint = "拖向敌人 / 点击敌人打出"
			else:
				hint = "上拖战场 / 再点打出"

		var bonus_hl: bool = bool(entry.get("bonus_highlighted", false))
		cv.set_card_state(selected, playable, hint, ready, dragging, bonus_hl)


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
