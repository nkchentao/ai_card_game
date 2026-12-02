class_name IntentBadge
extends PanelContainer

## 怪物头顶高辨识度明牌意图徽章（矢量剑/盾/强化/易伤图标 + 超大实时计算伤害数字）。
var _items_box: HBoxContainer = null
var _move_name_label: Label = null
var _float_time: float = 0.0
var _base_y: float = 0.0
var _has_base_y: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.08, 0.12, 0.86)
	style.border_color = Color("#f87171")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vbox)

	_items_box = HBoxContainer.new()
	_items_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_items_box.add_theme_constant_override("separation", 12)
	_items_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_items_box)

	_move_name_label = Label.new()
	_move_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_move_name_label.add_theme_font_size_override("font_size", 12)
	_move_name_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	_move_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_move_name_label)


func _process(delta: float) -> void:
	if not visible:
		return
	_float_time += delta * 2.6
	# 轻微悬浮呼吸律动（仅调内部子节点偏移，不破坏容器布局）
	_items_box.position.y = sin(_float_time) * 2.0


func update_intent(enemy: UnitState, player: UnitState) -> void:
	for child in _items_box.get_children():
		child.queue_free()

	if enemy == null or enemy.current_intent.is_empty():
		_move_name_label.text = "准备中"
		return

	var intent: Dictionary = enemy.current_intent
	_move_name_label.text = str(intent.get("name", "行动"))
	var actions: Variant = intent.get("actions", [])
	if actions is Array:
		for act in actions:
			if not (act is Dictionary):
				continue
			var atype: String = str(act.get("type", ""))
			match atype:
				"damage":
					var base_dmg: int = int(act.get("amount", 0))
					var final_dmg: int = DamageCalculator.calculate_attack_damage(base_dmg, enemy, player)
					var col: Color = Color("#fb923c") if final_dmg > base_dmg else Color("#ffffff")
					_items_box.add_child(_IntentGlyph.new("attack", str(final_dmg), col))
				"block":
					_items_box.add_child(_IntentGlyph.new("block", "+%d" % int(act.get("amount", 0)), Color("#7dd3fc")))
				"apply_status":
					var sid: String = str(act.get("status", ""))
					var amt: int = int(act.get("amount", 0))
					if str(act.get("target", "self")) == "self":
						_items_box.add_child(_IntentGlyph.new("buff", "+%d" % amt, Color("#fde047")))
					else:
						_items_box.add_child(_IntentGlyph.new("debuff", "%d" % amt, Color("#e879f9")))


class _IntentGlyph extends HBoxContainer:
	func _init(kind: String, text_val: String, text_color: Color) -> void:
		alignment = BoxContainer.ALIGNMENT_CENTER
		add_theme_constant_override("separation", 4)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

		var icon := _VectorIcon.new(kind)
		add_child(icon)

		var lbl := Label.new()
		lbl.text = text_val
		lbl.add_theme_font_size_override("font_size", 22 if kind == "attack" else 18)
		lbl.add_theme_color_override("font_color", text_color)
		lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
		lbl.add_theme_constant_override("outline_size", 5)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lbl)


class _VectorIcon extends Control:
	var kind: String = "attack"

	func _init(p_kind: String) -> void:
		kind = p_kind
		custom_minimum_size = Vector2(28, 28)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(14, 14)
		match kind:
			"attack":
				# 锋利红金长剑矢量图标
				var blade := PackedVector2Array([
					c + Vector2(10, -10),
					c + Vector2(11, -4),
					c + Vector2(-3, 9),
					c + Vector2(-8, 4),
					c + Vector2(5, -11)
				])
				draw_colored_polygon(blade, Color("#ef4444"))
				draw_line(c + Vector2(8, -8), c + Vector2(-4, 4), Color("#fee2e2"), 2.0, true)
				draw_line(c + Vector2(-9, 1), c + Vector2(-1, 9), Color("#fbbf24"), 3.2, true)
				draw_line(c + Vector2(-6, 6), c + Vector2(-11, 11), Color("#d97706"), 3.2, true)
			"block":
				# 立体冰蓝护盾图标
				var shield := PackedVector2Array([
					c + Vector2(0, -11),
					c + Vector2(10, -7),
					c + Vector2(8, 5),
					c + Vector2(0, 12),
					c + Vector2(-8, 5),
					c + Vector2(-10, -7)
				])
				draw_colored_polygon(shield, Color("#0284c7"))
				var closed := PackedVector2Array(shield)
				closed.append(shield[0])
				draw_polyline(closed, Color("#bae6fd"), 2.0, true)
			"buff":
				# 炽金向上强化双箭
				draw_polyline(PackedVector2Array([
					c + Vector2(-8, 2), c + Vector2(0, -8), c + Vector2(8, 2)
				]), Color("#facc15"), 3.2, true)
				draw_polyline(PackedVector2Array([
					c + Vector2(-6, 9), c + Vector2(0, 1), c + Vector2(6, 9)
				]), Color("#fde047"), 2.6, true)
			"debuff":
				# 紫红碎盾易伤图标
				draw_circle(c, 10.0, Color("#a21caf"))
				draw_polyline(PackedVector2Array([
					c + Vector2(0, -9), c + Vector2(-3, -1), c + Vector2(3, 2), c + Vector2(0, 9)
				]), Color("#fae8ff"), 2.4, true)
