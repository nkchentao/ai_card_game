class_name TouchScrollContainer
extends ScrollContainer

## 移动端 HTML5 / 触屏与鼠标拖拽丝滑滚动容器：
## 彻底解决 Godot 4 Web 端 ScrollContainer 在手机浏览器上手指按住子控件无法拖拽滚动的问题，
## 支持纵向/横向顺滑拖拽、松手惯性滑行，并在拖拽期间自动屏蔽子节点误触。
const DRAG_START_PX: float = 8.0
const INERTIA_DECAY: float = 9.0

var enable_vertical_drag: bool = true
var enable_horizontal_drag: bool = false
var drag_enabled: bool = true:
	set(v):
		drag_enabled = v
		if not drag_enabled:
			_pressing = false
			_dragging = false
			_active_touch_idx = -1
			_velocity = Vector2.ZERO

var _pressing: bool = false
var _dragging: bool = false
var _last_pos: Vector2 = Vector2.ZERO
var _press_origin: Vector2 = Vector2.ZERO
var _velocity: Vector2 = Vector2.ZERO
var _active_touch_idx: int = -1
var _last_drag_end_msec: int = -10000


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	follow_focus = false


func is_currently_dragging() -> bool:
	return _dragging


func was_recently_dragged(window_ms: int = 160) -> bool:
	if _dragging:
		return true
	return (Time.get_ticks_msec() - _last_drag_end_msec) <= window_ms


func scroll_by_delta(delta: Vector2) -> void:
	## 供外部（如画笔模式双指滚动）平滑驱动滚动位移
	if enable_vertical_drag and absf(delta.y) > 0.01:
		scroll_vertical = maxi(0, scroll_vertical - int(round(delta.y)))
	if enable_horizontal_drag and absf(delta.x) > 0.01:
		scroll_horizontal = maxi(0, scroll_horizontal - int(round(delta.x)))


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not drag_enabled:
		return

	var rect: Rect2 = get_global_rect()

	# 1. 原生触屏事件（手机浏览器优先路径）
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			if rect.has_point(st.position) and _active_touch_idx == -1:
				_active_touch_idx = st.index
				_begin_press(st.position)
		elif st.index == _active_touch_idx:
			var was_drag: bool = _dragging
			_active_touch_idx = -1
			_end_press()
			if was_drag:
				get_viewport().set_input_as_handled()
		return

	if event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event
		if sd.index == _active_touch_idx and _pressing:
			_handle_drag(sd.position, sd.relative)
			if _dragging:
				get_viewport().set_input_as_handled()
		return

	# 2. 鼠标 / emulate_mouse_from_touch 兜底路径（兼容所有浏览器与桌面鼠标拖拽）
	if _active_touch_idx != -1:
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if rect.has_point(mb.global_position):
					_begin_press(mb.global_position)
			elif _pressing:
				var was_drag_m: bool = _dragging
				_end_press()
				if was_drag_m:
					get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _pressing:
		var mm: InputEventMouseMotion = event
		_handle_drag(mm.global_position, mm.relative)
		if _dragging:
			get_viewport().set_input_as_handled()


func _begin_press(pos: Vector2) -> void:
	_pressing = true
	_dragging = false
	_press_origin = pos
	_last_pos = pos
	_velocity = Vector2.ZERO


func _handle_drag(pos: Vector2, _rel: Vector2) -> void:
	var delta: Vector2 = pos - _last_pos
	_last_pos = pos

	if not _dragging:
		var total: Vector2 = pos - _press_origin
		var moved_v: float = absf(total.y) if enable_vertical_drag else 0.0
		var moved_h: float = absf(total.x) if enable_horizontal_drag else 0.0
		if maxf(moved_v, moved_h) >= DRAG_START_PX:
			_dragging = true

	if _dragging:
		if enable_vertical_drag:
			scroll_vertical = maxi(0, scroll_vertical - int(round(delta.y)))
			_velocity.y = -delta.y * 28.0
		if enable_horizontal_drag:
			scroll_horizontal = maxi(0, scroll_horizontal - int(round(delta.x)))
			_velocity.x = -delta.x * 28.0


func _end_press() -> void:
	if _dragging:
		_last_drag_end_msec = Time.get_ticks_msec()
	_pressing = false
	_dragging = false


func _process(delta: float) -> void:
	if _pressing or _velocity.length_squared() < 4.0:
		if not _pressing:
			_velocity = Vector2.ZERO
		return
	if enable_vertical_drag and absf(_velocity.y) > 2.0:
		scroll_vertical = maxi(0, scroll_vertical + int(round(_velocity.y * delta)))
	if enable_horizontal_drag and absf(_velocity.x) > 2.0:
		scroll_horizontal = maxi(0, scroll_horizontal + int(round(_velocity.x * delta)))
	_velocity = _velocity.lerp(Vector2.ZERO, clampf(delta * INERTIA_DECAY, 0.0, 1.0))
