class_name StatusBadgeBar
extends HBoxContainer

## 单位血条下方的高清矢量状态小图标栏（易伤 / 力量 / 撕裂），带层数数字与弹跳反馈。
signal status_tapped(title: String, detail: String)

var _prev_values: Dictionary = {}


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 6)
	custom_minimum_size = Vector2(0, 34)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func update_statuses(statuses: Dictionary) -> void:
	for child in get_children():
		child.queue_free()

	var order: Array[String] = ["strength", "vulnerable", "weak", "plating", "barricade", "corruption", "rupture", "cruelty", "unmovable", "colossus"]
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
			badge.scale = Vector2(1.45, 1.45)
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
		custom_minimum_size = Vector2(32, 32)
		size = Vector2(32, 32)
		pivot_offset = Vector2(16, 16)
		mouse_filter = Control.MOUSE_FILTER_STOP
		tooltip_text = "%s（%d 层）：%s" % [_cn_name(), value, _desc()]

		# 右下角高对比粗描边层数数字
		var num := Label.new()
		num.text = str(value)
		num.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		num.offset_left = -22
		num.offset_top = -18
		num.offset_right = 2
		num.offset_bottom = 3
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		num.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		num.add_theme_font_size_override("font_size", 14)
		num.add_theme_color_override("font_color", Color("#ffffff"))
		num.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
		num.add_theme_constant_override("outline_size", 4)
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(num)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				tapped.emit("%s（%d 层）" % [_cn_name(), value], _desc())
				accept_event()

	func _draw() -> void:
		var rect := Rect2(1, 1, 30, 30)
		var bg_col: Color = _bg_color()
		var border_col: Color = _border_color()
		draw_rect(rect, bg_col, true)
		draw_rect(rect, border_col, false, 2.0)

		var c := Vector2(16, 15)
		match status_id:
			"vulnerable":
				var left_half := PackedVector2Array([
					c + Vector2(-9, -8),
					c + Vector2(-1, -8),
					c + Vector2(-3, -1),
					c + Vector2(-1, 3),
					c + Vector2(-2, 9),
					c + Vector2(-8, 4)
				])
				var right_half := PackedVector2Array([
					c + Vector2(2, -8),
					c + Vector2(9, -8),
					c + Vector2(8, 4),
					c + Vector2(2, 9),
					c + Vector2(3, 2),
					c + Vector2(1, -2)
				])
				draw_colored_polygon(left_half, Color("#f0abfc"))
				draw_colored_polygon(right_half, Color("#c026d3"))
				draw_polyline(PackedVector2Array([
					c + Vector2(0, -9),
					c + Vector2(-2, -2),
					c + Vector2(2, 2),
					c + Vector2(0, 9)
				]), Color("#ffffff"), 2.0, true)
			"strength":
				var blade := PackedVector2Array([
					c + Vector2(0, -10),
					c + Vector2(7, 1),
					c + Vector2(3, 1),
					c + Vector2(3, 8),
					c + Vector2(-3, 8),
					c + Vector2(-3, 1),
					c + Vector2(-7, 1)
				])
				draw_colored_polygon(blade, Color("#fbbf24"))
				draw_polyline(PackedVector2Array([
					c + Vector2(-8, -2),
					c + Vector2(0, -10),
					c + Vector2(8, -2)
				]), Color("#fef08a"), 2.0, true)
			"rupture":
				draw_circle(c, 8.5, Color("#be123c"))
				draw_polyline(PackedVector2Array([
					c + Vector2(-8, -6),
					c + Vector2(-1, -1),
					c + Vector2(3, -4),
					c + Vector2(8, 6)
				]), Color("#fda4af"), 2.5, true)
			"weak":
				# 翠绿折断之剑图标（虚弱）
				draw_polyline(PackedVector2Array([c + Vector2(-8, -8), c + Vector2(0, 0), c + Vector2(-2, 4), c + Vector2(8, 8)]), Color("#34d399"), 3.0, true)
				draw_line(c + Vector2(5, -7), c + Vector2(-5, 7), Color("#a7f3d0"), 2.0, true)
			"plating":
				# 覆甲叠层石盾
				var sh := PackedVector2Array([c + Vector2(0, -10), c + Vector2(9, -5), c + Vector2(7, 5), c + Vector2(0, 10), c + Vector2(-7, 5), c + Vector2(-9, -5)])
				draw_colored_polygon(sh, Color("#38bdf8"))
				draw_line(c + Vector2(-6, -2), c + Vector2(6, -2), Color("#e0f2fe"), 2.0, true)
			"barricade":
				# 壁垒金蓝城墙
				draw_rect(Rect2(c.x - 9, c.y - 4, 18, 12), Color("#60a5fa"))
				draw_rect(Rect2(c.x - 9, c.y - 9, 5, 5), Color("#93c5fd"))
				draw_rect(Rect2(c.x - 2, c.y - 9, 4, 5), Color("#93c5fd"))
				draw_rect(Rect2(c.x + 4, c.y - 9, 5, 5), Color("#93c5fd"))
			"corruption":
				draw_circle(c, 9.0, Color("#7e22ce"))
				draw_circle(c + Vector2(0, -2), 4.5, Color("#e879f9"))
			_:
				draw_circle(c, 7.5, Color("#94a3b8"))

	func _bg_color() -> Color:
		match status_id:
			"vulnerable":
				return Color(0.24, 0.08, 0.28, 0.94)
			"weak":
				return Color(0.06, 0.24, 0.18, 0.94)
			"strength":
				return Color(0.28, 0.14, 0.06, 0.94)
			"plating", "barricade", "unmovable", "colossus":
				return Color(0.08, 0.18, 0.30, 0.94)
			"rupture", "corruption":
				return Color(0.30, 0.06, 0.18, 0.94)
			_:
				return Color(0.14, 0.18, 0.24, 0.92)

	func _border_color() -> Color:
		match status_id:
			"vulnerable":
				return Color("#d946ef")
			"weak":
				return Color("#10b981")
			"strength":
				return Color("#f59e0b")
			"plating", "barricade", "unmovable", "colossus":
				return Color("#38bdf8")
			"rupture", "corruption":
				return Color("#f43f5e")
			_:
				return Color("#64748b")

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
				return "本回合你每打过 1 张牌，该敌人本回合受到攻击伤害 +10%%（当前 +%d%%）。" % ((value - 1) * 10)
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
