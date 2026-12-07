class_name IntentBadge
extends VBoxContainer

## 无笨重黑框的《杀戮尖塔 2》风格怪物头顶悬浮意图徽章（鲜艳矢量图标 + 粗黑描边大字）。
var _items_box: HBoxContainer = null
var _move_name_label: Label = null
var _float_time: float = 0.0


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 1)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_items_box = HBoxContainer.new()
	_items_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_items_box.add_theme_constant_override("separation", 10)
	_items_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_items_box)

	_move_name_label = Label.new()
	_move_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_move_name_label.add_theme_font_size_override("font_size", 12)
	_move_name_label.add_theme_color_override("font_color", Color("#f1f5f9"))
	_move_name_label.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.08, 0.95))
	_move_name_label.add_theme_constant_override("outline_size", 4)
	_move_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_move_name_label)


func _process(delta: float) -> void:
	if not visible:
		return
	_float_time += delta * 2.5
	_items_box.position.y = sin(_float_time) * 2.5


func update_intent(enemy: UnitState, player: UnitState) -> void:
	for child in _items_box.get_children():
		child.queue_free()

	if enemy == null or enemy.current_intent.is_empty():
		_move_name_label.text = ""
		return

	var intent: Dictionary = enemy.current_intent
	_move_name_label.text = str(intent.get("name", ""))
	var itype: String = str(intent.get("intent_type", ""))
	if itype == "sleep":
		_items_box.add_child(_IntentGlyph.new("buff", "Zzz", Color("#93c5fd")))
		return
	if itype == "stun":
		_items_box.add_child(_IntentGlyph.new("stun", "眩晕", Color("#fde047")))
		return
	var actions: Variant = intent.get("actions", [])
	if actions is Array:
		for act in actions:
			if not (act is Dictionary):
				continue
			var atype: String = str(act.get("type", ""))
			match atype:
				"damage":
					var base_dmg: int = int(act.get("amount", 0))
					var hits: int = maxi(1, int(act.get("hits", 1)))
					if bool(act.get("scaling_hits", false)):
						hits += enemy.multi_claw_uses
					var final_dmg: int = DamageCalculator.calculate_attack_damage(base_dmg, enemy, player)
					var col: Color = Color("#fde047") if final_dmg > base_dmg else Color("#ffffff")
					var txt: String = "%d×%d" % [final_dmg, hits] if hits > 1 else str(final_dmg)
					_items_box.add_child(_IntentGlyph.new("attack", txt, col))
				"block":
					var blk_val: int = DamageCalculator.calculate_block_gain(int(act.get("amount", 0)), enemy)
					_items_box.add_child(_IntentGlyph.new("block", "+%d" % blk_val, Color("#7dd3fc")))
				"heal_self":
					_items_box.add_child(_IntentGlyph.new("heal", "+%d" % int(act.get("amount", 0)), Color("#4ade80")))
				"apply_status":
					var sid: String = str(act.get("status", ""))
					if sid.ends_with("_aura"):
						continue
					var amt: int = int(act.get("amount", 0))
					var st_tgt: String = str(act.get("target", "self"))
					if st_tgt == "self" or st_tgt == "all_enemies":
						_items_box.add_child(_IntentGlyph.new("buff", "+%d" % amt if amt >= 0 else str(amt), Color("#fde047")))
					else:
						_items_box.add_child(_IntentGlyph.new("debuff", "%d" % absi(amt), Color("#f0abfc")))
				"add_status_card":
					var card_cnt: int = maxi(1, int(act.get("count", act.get("amount", 1))))
					_items_box.add_child(_IntentGlyph.new("debuff", "+%d" % card_cnt, Color("#fb923c")))
				"boss_respawn":
					_items_box.add_child(_IntentGlyph.new("buff", "进化!", Color("#4ade80")))
				"reattach_revive":
					_items_box.add_child(_IntentGlyph.new("buff", "复活%d" % int(act.get("amount", 25)), Color("#4ade80")))
				"dormant_wait":
					_items_box.add_child(_IntentGlyph.new("buff", "休眠", Color("#c084fc")))


class _IntentGlyph extends HBoxContainer:
	func _init(kind: String, text_val: String, text_color: Color) -> void:
		alignment = BoxContainer.ALIGNMENT_CENTER
		add_theme_constant_override("separation", 3)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

		var icon := _VectorIcon.new(kind)
		add_child(icon)

		var lbl := Label.new()
		lbl.text = text_val
		lbl.add_theme_font_size_override("font_size", 24 if kind == "attack" else 19)
		lbl.add_theme_color_override("font_color", text_color)
		lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.06, 1.0))
		lbl.add_theme_constant_override("outline_size", 6)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lbl)


class _VectorIcon extends Control:
	var kind: String = "attack"

	func _init(p_kind: String) -> void:
		kind = p_kind
		custom_minimum_size = Vector2(30, 30)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(15, 15)
		match kind:
			"attack":
				# 鲜艳弯刀/利剑矢量图标（外带黑描边阴影，悬浮在亮背景上极清透）
				var blade := PackedVector2Array([
					c + Vector2(11, -11),
					c + Vector2(12, -4),
					c + Vector2(-3, 10),
					c + Vector2(-9, 4),
					c + Vector2(5, -12)
				])
				draw_colored_polygon(blade, Color("#ef4444"))
				var outline := PackedVector2Array(blade)
				outline.append(blade[0])
				draw_polyline(outline, Color(0.05, 0.03, 0.05, 0.95), 2.0, false)
				draw_line(c + Vector2(8, -8), c + Vector2(-4, 4), Color("#fff1f2"), 2.2, false)
				draw_line(c + Vector2(-10, 1), c + Vector2(-1, 10), Color("#facc15"), 3.4, false)
				draw_line(c + Vector2(-6, 6), c + Vector2(-11, 11), Color("#d97706"), 3.4, false)
			"block":
				var shield := PackedVector2Array([
					c + Vector2(0, -12),
					c + Vector2(11, -8),
					c + Vector2(9, 5),
					c + Vector2(0, 13),
					c + Vector2(-9, 5),
					c + Vector2(-11, -8)
				])
				draw_colored_polygon(shield, Color("#0ea5e9"))
				var closed := PackedVector2Array(shield)
				closed.append(shield[0])
				draw_polyline(closed, Color("#e0f2fe"), 2.2, false)
			"heal":
				draw_circle(c, 11.5, Color("#15803d"))
				draw_arc(c, 11.5, 0.0, TAU, 20, Color("#bbf7d0"), 2.0, false)
				draw_rect(Rect2(c + Vector2(-2.5, -7.5), Vector2(5.0, 15.0)), Color("#ecfdf5"), true)
				draw_rect(Rect2(c + Vector2(-7.5, -2.5), Vector2(15.0, 5.0)), Color("#ecfdf5"), true)
			"stun":
				draw_arc(c, 10.0, 0.2, TAU - 0.5, 18, Color("#facc15"), 2.8, false)
				draw_circle(c + Vector2(-5, -6), 3.0, Color("#fef08a"))
				draw_circle(c + Vector2(6, 5), 2.6, Color("#fde047"))
			"buff":
				draw_polyline(PackedVector2Array([
					c + Vector2(-9, 2), c + Vector2(0, -9), c + Vector2(9, 2)
				]), Color("#facc15"), 3.8, false)
				draw_polyline(PackedVector2Array([
					c + Vector2(-7, 10), c + Vector2(0, 1), c + Vector2(7, 10)
				]), Color("#fef08a"), 3.0, false)
			"debuff":
				draw_circle(c, 11.0, Color("#c026d3"))
				draw_arc(c, 11.0, 0.0, TAU, 20, Color("#fae8ff"), 2.0, false)
				draw_polyline(PackedVector2Array([
					c + Vector2(0, -9), c + Vector2(-3, -1), c + Vector2(3, 2), c + Vector2(0, 9)
				]), Color("#ffffff"), 2.6, false)
