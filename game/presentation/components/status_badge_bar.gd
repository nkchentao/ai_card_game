class_name StatusBadgeBar
extends HBoxContainer

## 单位血条下方的无框高清矢量状态/能力图标栏（参考《杀戮尖塔 2》无方框悬浮样式）：
## - 彻底去除矩形底框与外边框，直接绘制带深暗轮廓投影的纯矢量图标；
## - 右下角层数数字采用大号纯白粗黑描边，紧贴图标右下方外缘，彻底杜绝数字与框线重叠模糊。
signal status_tapped(title: String, detail: String)

var _prev_values: Dictionary = {}


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 8)
	custom_minimum_size = Vector2(0, 36)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func update_statuses(statuses: Dictionary) -> void:
	for child in get_children():
		child.queue_free()

	var order: Array[String] = [
		"strength", "vulnerable", "weak", "plating", "barricade", "corruption",
		"rupture", "cruelty", "unmovable", "colossus", "slow", "reattach",
		"adaptable", "enrage", "painful_stabs", "nemesis", "intangible", "dampen", "hex"
	]
	for sid in statuses.keys():
		if str(sid) in ["temp_strength", "enemy_temp_strength_down", "dampen_aura", "hex_aura"]:
			continue
		if not order.has(str(sid)):
			order.append(str(sid))

	for sid in order:
		if not statuses.has(sid):
			continue
		var val: int = int(statuses[sid])
		if val == 0:
			continue
		var badge := _StatusIconItem.new(sid, val)
		badge.tapped.connect(func(t: String, d: String) -> void: status_tapped.emit(t, d))
		add_child(badge)

		# 若层数新增或上涨，播放弹性脉冲动效
		if val > int(_prev_values.get(sid, 0)) and is_inside_tree():
			badge.scale = Vector2(1.42, 1.42)
			var tw: Tween = badge.create_tween()
			tw.tween_property(badge, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_prev_values = statuses.duplicate(true)


class _StatusIconItem extends Control:
	signal tapped(title: String, detail: String)

	var status_id: String = ""
	var value: int = 0

	func _init(p_status_id: String, p_value: int) -> void:
		status_id = p_status_id
		value = p_value
		custom_minimum_size = Vector2(36, 34)
		size = Vector2(36, 34)
		pivot_offset = Vector2(18, 17)
		mouse_filter = Control.MOUSE_FILTER_STOP

		var disp_val: int = _display_value()
		tooltip_text = "%s（%d 层）：%s" % [_cn_name(), disp_val, _desc()]

		# 无框清晰大号右下角层数数字（纯白/红字 + 厚实纯黑描边与微投影）
		if _should_show_number():
			var num := Label.new()
			num.text = str(disp_val)
			num.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
			num.offset_left = -28
			num.offset_top = -21
			num.offset_right = 2
			num.offset_bottom = 3
			num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			num.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			num.add_theme_font_size_override("font_size", 16)
			num.add_theme_color_override("font_color", Color("#fca5a5") if disp_val < 0 else Color("#ffffff"))
			num.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
			num.add_theme_constant_override("outline_size", 6)
			num.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.90))
			num.add_theme_constant_override("shadow_offset_x", 1)
			num.add_theme_constant_override("shadow_offset_y", 2)
			num.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(num)

	func _display_value() -> int:
		if status_id == "slow":
			return maxi(0, value - 1)
		return value

	func _should_show_number() -> bool:
		# 纯开关型能力且层数为 1 时无需冗余数字，其余一律清晰显示层数
		if value == 1 and status_id in ["barricade", "corruption", "painful_stabs", "dampen", "hex", "no_draw", "colossus", "unmovable"]:
			return false
		return true

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				var dv: int = _display_value()
				var head: String = "%s（%d 层）" % [_cn_name(), dv] if _should_show_number() else _cn_name()
				tapped.emit(head, _desc())
				accept_event()

	func _draw_poly_with_outline(pts: PackedVector2Array, fill_col: Color, outline_col: Color = Color(0.03, 0.04, 0.07, 0.96), width: float = 2.6) -> void:
		if pts.size() < 3:
			return
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		draw_colored_polygon(pts, fill_col)
		draw_polyline(closed, outline_col, width, true)

	func _draw_circle_with_outline(center: Vector2, radius: float, fill_col: Color, outline_col: Color = Color(0.03, 0.04, 0.07, 0.96), width: float = 2.6) -> void:
		draw_circle(center, radius + width * 0.55, outline_col)
		draw_circle(center, radius, fill_col)

	func _draw() -> void:
		# 图标主体稍偏左上，为右下角清晰数字留出完全干净的视觉空间（无任何方框或底板）
		var c := Vector2(15, 14)
		# 极柔和的图标轮廓投影（非方框），确保在任何战场石板背景下都醒目立体
		draw_circle(c + Vector2(0, 1.5), 11.5, Color(0.0, 0.0, 0.0, 0.28))

		match status_id:
			"vulnerable":
				# 经典洋红碎裂盾心 + 白色闪电裂纹
				var left_half := PackedVector2Array([
					c + Vector2(-10, -9),
					c + Vector2(-1, -9),
					c + Vector2(-3, -1),
					c + Vector2(-1, 3),
					c + Vector2(-2, 10),
					c + Vector2(-9, 4)
				])
				var right_half := PackedVector2Array([
					c + Vector2(2, -9),
					c + Vector2(10, -9),
					c + Vector2(9, 4),
					c + Vector2(2, 10),
					c + Vector2(3, 2),
					c + Vector2(1, -2)
				])
				_draw_poly_with_outline(left_half, Color("#f0abfc"))
				_draw_poly_with_outline(right_half, Color("#c026d3"))
				draw_polyline(PackedVector2Array([
					c + Vector2(0, -10),
					c + Vector2(-2, -2),
					c + Vector2(2, 2),
					c + Vector2(0, 10)
				]), Color("#ffffff"), 2.2, true)
			"strength":
				# 炽金上指力量战矢（负力量为暗红下指）
				var neg: bool = value < 0
				var sign_y: float = -1.0 if neg else 1.0
				var arrow := PackedVector2Array([
					c + Vector2(0, -11 * sign_y),
					c + Vector2(9, 0),
					c + Vector2(4, 0),
					c + Vector2(4, 10 * sign_y),
					c + Vector2(-4, 10 * sign_y),
					c + Vector2(-4, 0),
					c + Vector2(-9, 0)
				])
				_draw_poly_with_outline(arrow, Color("#f87171") if neg else Color("#fbbf24"))
				draw_polyline(PackedVector2Array([
					c + Vector2(-6, -2 * sign_y),
					c + Vector2(0, -9 * sign_y),
					c + Vector2(6, -2 * sign_y)
				]), Color("#fecaca") if neg else Color("#fef9c3"), 1.8, true)
			"weak":
				# 翠绿折断之剑（虚弱）
				var seg1 := PackedVector2Array([c + Vector2(-9, -9), c + Vector2(-4, -9), c + Vector2(2, -1), c + Vector2(-3, 2)])
				var seg2 := PackedVector2Array([c + Vector2(1, 2), c + Vector2(6, 0), c + Vector2(10, 9), c + Vector2(5, 10)])
				_draw_poly_with_outline(seg1, Color("#34d399"))
				_draw_poly_with_outline(seg2, Color("#10b981"))
				draw_line(c + Vector2(6, -7), c + Vector2(-6, 7), Color("#d1fae5"), 2.2, true)
			"rupture":
				# 绯红滴血裂心
				_draw_circle_with_outline(c, 9.5, Color("#e11d48"))
				draw_polyline(PackedVector2Array([
					c + Vector2(-7, -5), c + Vector2(-1, -1), c + Vector2(3, -4), c + Vector2(7, 6)
				]), Color("#ffe4e6"), 2.4, true)
			"plating":
				# 青蓝叠层石盾
				var sh := PackedVector2Array([
					c + Vector2(0, -11), c + Vector2(10, -6), c + Vector2(8, 6),
					c + Vector2(0, 11), c + Vector2(-8, 6), c + Vector2(-10, -6)
				])
				_draw_poly_with_outline(sh, Color("#38bdf8"))
				draw_line(c + Vector2(-6, -2), c + Vector2(6, -2), Color("#e0f2fe"), 2.2, true)
				draw_line(c + Vector2(-5, 3), c + Vector2(5, 3), Color("#bae6fd"), 2.0, true)
			"barricade":
				# 金蓝堡垒城垛
				var wall := PackedVector2Array([
					c + Vector2(-10, -10), c + Vector2(-4, -10), c + Vector2(-4, -5),
					c + Vector2(-2, -5), c + Vector2(-2, -10), c + Vector2(2, -10),
					c + Vector2(2, -5), c + Vector2(4, -5), c + Vector2(4, -10),
					c + Vector2(10, -10), c + Vector2(10, 9), c + Vector2(-10, 9)
				])
				_draw_poly_with_outline(wall, Color("#60a5fa"))
				draw_line(c + Vector2(-7, 2), c + Vector2(7, 2), Color("#fde047"), 2.0, true)
			"corruption":
				# 暗紫邪焰宝珠
				_draw_circle_with_outline(c, 9.8, Color("#7e22ce"))
				draw_circle(c + Vector2(0, -2), 4.6, Color("#f0abfc"))
				draw_circle(c + Vector2(0, -2), 2.0, Color("#ffffff"))
			"cruelty":
				# 猩红锯齿利刃
				var fang := PackedVector2Array([
					c + Vector2(-9, -8), c + Vector2(0, -10), c + Vector2(9, -8),
					c + Vector2(6, 9), c + Vector2(2, 1), c + Vector2(0, 10),
					c + Vector2(-2, 1), c + Vector2(-6, 9)
				])
				_draw_poly_with_outline(fang, Color("#ef4444"))
			"unmovable", "colossus":
				# 钢蓝重盾徽记
				var heavy := PackedVector2Array([
					c + Vector2(-9, -10), c + Vector2(9, -10), c + Vector2(9, 2),
					c + Vector2(0, 11), c + Vector2(-9, 2)
				])
				_draw_poly_with_outline(heavy, Color("#0284c7"))
				draw_line(c + Vector2(0, -7), c + Vector2(0, 7), Color("#e0f2fe"), 2.4, true)
				draw_line(c + Vector2(-6, -2), c + Vector2(6, -2), Color("#e0f2fe"), 2.4, true)
			"slow":
				# 古铜沙漏（缓慢）
				var top_g := PackedVector2Array([c + Vector2(-8, -10), c + Vector2(8, -10), c + Vector2(0, 0)])
				var bot_g := PackedVector2Array([c + Vector2(0, 0), c + Vector2(8, 10), c + Vector2(-8, 10)])
				_draw_poly_with_outline(top_g, Color("#f59e0b"))
				_draw_poly_with_outline(bot_g, Color("#d97706"))
				draw_line(c + Vector2(-9, -10), c + Vector2(9, -10), Color("#fef3c7"), 2.2, true)
				draw_line(c + Vector2(-9, 10), c + Vector2(9, 10), Color("#fef3c7"), 2.2, true)
			"reattach":
				# 翠绿双弧再生环（接续）
				draw_arc(c, 9.5, 0.2, PI - 0.2, 16, Color(0.03, 0.04, 0.07, 0.95), 5.6, true)
				draw_arc(c, 9.5, PI + 0.2, TAU - 0.2, 16, Color(0.03, 0.04, 0.07, 0.95), 5.6, true)
				draw_arc(c, 9.5, 0.25, PI - 0.25, 16, Color("#4ade80"), 3.2, true)
				draw_arc(c, 9.5, PI + 0.25, TAU - 0.25, 16, Color("#22c55e"), 3.2, true)
				draw_circle(c, 3.2, Color("#bbf7d0"))
			"adaptable":
				# 绿金进化菱星（适者生存）
				var evo := PackedVector2Array([
					c + Vector2(0, -11), c + Vector2(4, -4), c + Vector2(11, 0), c + Vector2(4, 4),
					c + Vector2(0, 11), c + Vector2(-4, 4), c + Vector2(-11, 0), c + Vector2(-4, -4)
				])
				_draw_poly_with_outline(evo, Color("#4ade80"))
				draw_circle(c, 3.4, Color("#fef08a"))
			"enrage":
				# 炽红燃烧怒焰（激怒）
				var flame := PackedVector2Array([
					c + Vector2(0, -11), c + Vector2(7, -3), c + Vector2(9, 5),
					c + Vector2(3, 10), c + Vector2(-3, 10), c + Vector2(-9, 5), c + Vector2(-7, -3)
				])
				_draw_poly_with_outline(flame, Color("#ef4444"))
				draw_circle(c + Vector2(0, 3), 4.2, Color("#fde047"))
			"painful_stabs":
				# 鲜红三叉毒刺（疼痛戳刺）
				var spk := PackedVector2Array([
					c + Vector2(-8, -9), c + Vector2(-3, 1), c + Vector2(0, -11),
					c + Vector2(3, 1), c + Vector2(8, -9), c + Vector2(6, 9), c + Vector2(-6, 9)
				])
				_draw_poly_with_outline(spk, Color("#fb7185"))
			"nemesis", "intangible":
				# 苍白幽灵斗篷（天罚 / 无实体）
				var ghost := PackedVector2Array([
					c + Vector2(0, -11), c + Vector2(8, -5), c + Vector2(9, 8),
					c + Vector2(4, 5), c + Vector2(0, 10), c + Vector2(-4, 5),
					c + Vector2(-9, 8), c + Vector2(-8, -5)
				])
				_draw_poly_with_outline(ghost, Color("#e2e8f0") if status_id == "intangible" else Color("#c4b5fd"))
				draw_circle(c + Vector2(-3, -2), 1.8, Color("#0f172a"))
				draw_circle(c + Vector2(3, -2), 1.8, Color("#0f172a"))
			"dampen":
				# 青紫下压魔印（抑制）
				var down := PackedVector2Array([
					c + Vector2(-9, -6), c + Vector2(9, -6), c + Vector2(0, 10)
				])
				_draw_poly_with_outline(down, Color("#818cf8"))
				draw_line(c + Vector2(-8, -10), c + Vector2(8, -10), Color("#c7d2fe"), 2.4, true)
			"hex":
				# 幽紫鬼火（恶咒）
				var hx := PackedVector2Array([
					c + Vector2(0, -11), c + Vector2(9, 0), c + Vector2(0, 11), c + Vector2(-9, 0)
				])
				_draw_poly_with_outline(hx, Color("#a855f7"))
				draw_circle(c, 3.6, Color("#fae8ff"))
			"next_attack_free":
				var bolt := PackedVector2Array([
					c + Vector2(2, -11), c + Vector2(-7, 1), c + Vector2(-1, 1),
					c + Vector2(-3, 11), c + Vector2(7, -1), c + Vector2(1, -1)
				])
				_draw_poly_with_outline(bolt, Color("#fde047"))
			"no_draw":
				_draw_circle_with_outline(c, 9.0, Color("#7f1d1d"))
				draw_line(c + Vector2(-5, -5), c + Vector2(5, 5), Color("#fecaca"), 2.6, true)
				draw_line(c + Vector2(5, -5), c + Vector2(-5, 5), Color("#fecaca"), 2.6, true)
			_:
				_draw_circle_with_outline(c, 8.5, Color("#94a3b8"))

	func _cn_name() -> String:
		match status_id:
			"vulnerable":
				return "易伤"
			"weak":
				return "虚弱"
			"strength":
				return "力量"
			"plating":
				return "覆甲"
			"barricade":
				return "壁垒"
			"corruption":
				return "腐化"
			"cruelty":
				return "残酷"
			"unmovable":
				return "坚定不移"
			"colossus":
				return "巨像"
			"next_attack_free":
				return "下次攻击0费"
			"no_draw":
				return "禁抽"
			"rupture":
				return "撕裂"
			"slow":
				return "缓慢"
			"reattach":
				return "接续"
			"adaptable":
				return "适者生存"
			"enrage":
				return "激怒"
			"painful_stabs":
				return "疼痛戳刺"
			"nemesis":
				return "天罚"
			"intangible":
				return "无实体"
			"dampen":
				return "抑制"
			"hex":
				return "恶咒"
			_:
				return status_id

	func _desc() -> String:
		match status_id:
			"vulnerable":
				return "受到的攻击伤害提高 50%（×1.5），每回合结束减少 1 层。"
			"weak":
				return "造成的攻击伤害降低 25%（×0.75），每回合结束减少 1 层。"
			"strength":
				return "每次攻击造成的伤害提高 %d 点。" % value
			"plating":
				return "回合结束时获得 %d 点格挡；回合开始时减少 1 层。" % value
			"barricade":
				return "回合开始时格挡不再消失。"
			"corruption":
				return "所有技能牌耗能变为 0，打出后会被消耗。"
			"cruelty":
				return "易伤敌人额外受到 %d%% 伤害。" % (value * 25)
			"unmovable":
				return "每回合第一次从卡牌获得的格挡翻倍。"
			"colossus":
				return "本回合易伤敌人对你造成的伤害降低 50%。"
			"next_attack_free":
				return "本回合下 %d 张攻击牌耗能变为 0。" % value
			"no_draw":
				return "本回合内不能再抽任何牌。"
			"rupture":
				return "每当你在你的回合失去生命时，获得 %d 点力量。" % value
			"slow":
				return "本回合你每打过 1 张牌，该敌人本回合受到攻击伤害 +10%%（当前 +%d%%）。" % (maxi(0, value - 1) * 10)
			"reattach":
				return "若有其他身体节段存活，倒地 2 回合后以 %d 点生命复活。" % value
			"adaptable":
				return "被击败时会满血重生并进化出更强的新形态（剩余 %d 次）。" % value
			"enrage":
				return "每当你打出 1 张技能牌，该敌人获得 %d 点力量。" % value
			"painful_stabs":
				return "每次你受到该敌人未被格挡的伤害，向弃牌堆洗入 1 张「伤口」。"
			"nemesis":
				return "每 2 个回合结束时获得 1 层「无实体」。"
			"intangible":
				return "本回合所有受到的大于 1 的伤害强制降为 1 点！"
			"dampen":
				return "魔法骑士存活期间，你所有手牌被临时降级。"
			"hex":
				return "幽灵骑士存活期间，你所有手牌附带虚无（回合末未使用则消耗）。"
			_:
				return "战斗状态效果。"
