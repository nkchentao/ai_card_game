class_name StatusBadgeBar
extends HFlowContainer

## Phase 3.0.2 单位血条下方状态与能力图标栏：
## - 100% 透明背景，彻底去除任何黑框、底板与黑阴影圈；
## - 层数/核心叠加数值统一显示在图标【右侧】（如 [凶恶图标] 2 -> 叠加变 4），绝不遮挡图标；
## - 全自动支持所有能力牌（含未来 AI 插件动态注册的能力规则），支持多行自动排布与点击说明。
signal status_tapped(title: String, detail: String)

var _prev_values: Dictionary = {}


func _init() -> void:
	alignment = FlowContainer.ALIGNMENT_CENTER
	add_theme_constant_override("h_separation", 10)
	add_theme_constant_override("v_separation", 4)
	custom_minimum_size = Vector2(208, 30)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func update_statuses(statuses: Dictionary, status_meta: Dictionary = {}) -> void:
	for child in get_children():
		child.queue_free()

	var order: Array[String] = [
		"strength", "dexterity", "poison", "vulnerable", "weak", "thorns", "blur", "plating", "barricade", "corruption",
		"accuracy", "fan_of_knives", "phantom_blades", "accelerant", "envenom", "well_laid_plans", "tracking", "strangle",
		"afterimage", "noxious_fumes", "infinite_blades", "tools_of_the_trade", "serpent_form", "speedster",
		"corrosive_wave", "burst", "master_planner", "wraith_form",
		"next_turn_block", "next_turn_draw", "next_turn_energy", "next_turn_double_damage", "double_damage", "double_block_turn", "next_skill_free",
		"vicious", "rupture", "demon_form", "juggernaut", "feel_no_pain", "dark_embrace",
		"inferno", "crimson_mantle", "pyre", "flame_barrier", "rage", "one_two_punch",
		"cruelty", "unmovable", "colossus", "hellraiser", "aggression", "stampede", "juggling",
		"slow", "reattach", "adaptable", "enrage", "painful_stabs", "nemesis", "intangible", "dampen", "hex",
		"ritual", "metallicize", "artifact", "frail",
		"plow", "ringing", "slippery", "asleep", "steam_eruption", "withering_presence", "sandpit", "sloth", "mind_rot", "disintegration"
	]
	for sid in statuses.keys():
		if str(sid) in ["temp_strength", "temp_dexterity", "temp_focus", "enemy_temp_strength_down", "dampen_aura", "hex_aura"]:
			continue
		if not order.has(str(sid)):
			order.append(str(sid))

	for sid in order:
		if not statuses.has(sid):
			continue
		var val: int = int(statuses[sid])
		if val == 0:
			continue
		var meta: Dictionary = status_meta.get(sid, {}) if status_meta.has(sid) else {}
		var badge := _StatusIconItem.new(sid, val, meta)
		badge.tapped.connect(func(t: String, d: String) -> void: status_tapped.emit(t, d))
		add_child(badge)

		if val > int(_prev_values.get(sid, 0)) and is_inside_tree():
			badge.scale = Vector2(1.36, 1.36)
			var tw: Tween = badge.create_tween()
			tw.tween_property(badge, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_prev_values = statuses.duplicate(true)


static func create_status_glyph(status_id: String, value: int = 1) -> Control:
	## 供单位详情浮卡复用的同源透明矢量状态图标构造器，确保血条下图标与点击详情内图标 100% 一致
	return _TransparentGlyph.new(status_id, value)


static func is_hidden_status(sid: String) -> bool:
	return sid in ["temp_strength", "temp_dexterity", "temp_focus", "enemy_temp_strength_down", "dampen_aura", "hex_aura"]


static func is_debuff_status(sid: String, val: int) -> bool:
	if (sid == "strength" or sid == "dexterity" or sid == "focus") and val < 0:
		return true
	return sid in [
		"vulnerable", "weak", "frail", "poison", "doom", "debilitate", "strangle", "no_draw", "slow", "dampen", "hex", "wraith_form",
		"ringing", "sloth", "mind_rot", "disintegration", "sandpit", "biased_cognition"
	]


static func collect_unit_status_entries(statuses: Dictionary, status_meta: Dictionary = {}) -> Dictionary:
	## 同源收集单位全部正面状态（buffs）与负面状态（debuffs），供点击英雄/怪物弹出的《杀戮尖塔》详情卡直接渲染
	var buffs: Array[Dictionary] = []
	var debuffs: Array[Dictionary] = []
	var order: Array[String] = [
		"strength", "dexterity", "poison", "vulnerable", "weak", "frail", "thorns", "blur", "plating", "metallicize",
		"ritual", "artifact", "barricade", "corruption",
		"accuracy", "fan_of_knives", "phantom_blades", "accelerant", "envenom", "well_laid_plans", "tracking", "strangle",
		"afterimage", "noxious_fumes", "infinite_blades", "tools_of_the_trade", "serpent_form", "speedster",
		"corrosive_wave", "burst", "master_planner", "wraith_form",
		"next_turn_block", "next_turn_draw", "next_turn_energy", "next_turn_double_damage", "double_damage", "double_block_turn", "next_skill_free",
		"vicious", "rupture", "demon_form", "juggernaut", "feel_no_pain", "dark_embrace",
		"inferno", "crimson_mantle", "pyre", "flame_barrier", "rage", "one_two_punch",
		"cruelty", "unmovable", "colossus", "hellraiser", "aggression", "stampede", "juggling",
		"slow", "reattach", "adaptable", "enrage", "painful_stabs", "nemesis", "intangible", "dampen", "hex",
		"plow", "ringing", "slippery", "asleep", "steam_eruption", "withering_presence", "sandpit", "sloth", "mind_rot", "disintegration"
	]
	for raw_k in statuses.keys():
		var sk: String = str(raw_k)
		if is_hidden_status(sk):
			continue
		if not order.has(sk):
			order.append(sk)
	for sid in order:
		if not statuses.has(sid):
			continue
		var val: int = int(statuses[sid])
		if val == 0:
			continue
		var meta: Dictionary = status_meta.get(sid, {}) if status_meta.has(sid) else {}
		var tmp := _StatusIconItem.new(sid, val, meta)
		var entry: Dictionary = {
			"id": sid,
			"name": tmp._cn_name(),
			"value": tmp._display_value(),
			"desc": tmp._desc(),
			"is_debuff": is_debuff_status(sid, val)
		}
		tmp.free()
		if bool(entry["is_debuff"]):
			debuffs.append(entry)
		else:
			buffs.append(entry)
	return {"buffs": buffs, "debuffs": debuffs}


class _StatusIconItem extends HBoxContainer:
	signal tapped(title: String, detail: String)

	var status_id: String = ""
	var value: int = 0
	var meta: Dictionary = {}

	func _init(p_status_id: String, p_value: int, p_meta: Dictionary = {}) -> void:
		status_id = p_status_id
		value = p_value
		meta = p_meta
		alignment = BoxContainer.ALIGNMENT_CENTER
		add_theme_constant_override("separation", 3)
		mouse_filter = Control.MOUSE_FILTER_STOP

		var disp_val: int = _display_value()
		tooltip_text = "%s（%d）：%s" % [_cn_name(), disp_val, _desc()]

		# 左侧：100% 透明无黑框矢量图标
		var glyph := _TransparentGlyph.new(status_id, value)
		add_child(glyph)

		# 右侧：清晰大号核心叠加数值（显示在图标正右侧，绝不重叠遮挡）
		if _should_show_number():
			var num := Label.new()
			num.text = str(disp_val)
			num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			num.add_theme_font_size_override("font_size", 16)
			num.add_theme_color_override("font_color", Color("#fca5a5") if disp_val < 0 else Color("#ffffff"))
			num.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.72))
			num.add_theme_constant_override("shadow_offset_x", 1)
			num.add_theme_constant_override("shadow_offset_y", 1)
			num.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(num)

		call_deferred("_sync_pivot")

	func _sync_pivot() -> void:
		pivot_offset = size * 0.5

	func _display_value() -> int:
		if status_id == "slow":
			return maxi(0, value - 1)
		return value

	func _should_show_number() -> bool:
		# 纯开关型且层数为 1 时可不标冗余的 1；其余全部在右侧展示清晰叠加数字
		if value == 1 and status_id in [
			"barricade", "corruption", "painful_stabs", "dampen", "hex", "no_draw", "colossus",
			"unmovable", "hellraiser", "fan_of_knives", "well_laid_plans", "tracking",
			"master_planner", "double_damage", "next_turn_double_damage", "double_block_turn"
		]:
			return false
		return true

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				var dv: int = _display_value()
				var head: String = "%s（%d）" % [_cn_name(), dv] if _should_show_number() else _cn_name()
				tapped.emit(head, _desc())
				accept_event()

	func _cn_name() -> String:
		match status_id:
			"vulnerable":
				return "易伤"
			"weak":
				return "虚弱"
			"strength":
				return "力量"
			"dexterity":
				return "敏捷"
			"poison":
				return "中毒"
			"thorns":
				return "荆棘"
			"blur":
				return "残影"
			"accuracy":
				return "精准"
			"fan_of_knives":
				return "刀扇"
			"phantom_blades":
				return "幻影之刃"
			"accelerant":
				return "触媒"
			"envenom":
				return "涂毒"
			"well_laid_plans":
				return "计划妥当"
			"tracking":
				return "跟踪"
			"strangle":
				return "紧勒"
			"afterimage":
				return "余像"
			"noxious_fumes":
				return "毒雾"
			"infinite_blades":
				return "无尽刀刃"
			"tools_of_the_trade":
				return "必备工具"
			"serpent_form":
				return "群蛇形态"
			"speedster":
				return "速行者"
			"corrosive_wave":
				return "腐蚀波"
			"burst":
				return "爆发"
			"master_planner":
				return "谋划专家"
			"wraith_form":
				return "幽魂形态"
			"next_turn_block":
				return "下回合护甲"
			"next_turn_draw":
				return "下回合抽牌"
			"next_turn_energy":
				return "下回合能量"
			"next_turn_double_damage":
				return "暗影蓄势"
			"double_damage":
				return "暗影翻倍"
			"double_block_turn":
				return "格挡翻倍"
			"next_skill_free":
				return "下张技能0费"
			"bonus_card_reward":
				return "狩猎战利品"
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
			"vicious":
				return "凶恶"
			"juggernaut":
				return "势不可当"
			"demon_form":
				return "恶魔形态"
			"feel_no_pain":
				return "无惧疼痛"
			"dark_embrace":
				return "黑暗之拥"
			"flame_barrier":
				return "火焰屏障"
			"rage":
				return "狂怒"
			"inferno":
				return "狱火"
			"crimson_mantle":
				return "绯红披风"
			"pyre":
				return "薪火之源"
			"one_two_punch":
				return "连环拳"
			"hellraiser":
				return "地狱狂徒"
			"aggression":
				return "好勇斗狠"
			"stampede":
				return "惊逃"
			"juggling":
				return "杂耍"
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
			"ritual":
				return "仪式"
			"metallicize":
				return "金属化"
			"artifact":
				return "人工制品"
			"frail":
				return "脆弱"
			"plow":
				return "猛冲护势"
			"ringing":
				return "鸣响"
			"slippery":
				return "滑溜"
			"asleep":
				return "沉睡"
			"steam_eruption":
				return "蒸汽喷发"
			"withering_presence":
				return "枯萎光环"
			"sandpit":
				return "流沙倒计时"
			"sloth":
				return "懒惰诅咒"
			"mind_rot":
				return "思维腐化"
			"disintegration":
				return "衰败"
			_:
				var dyn_name: String = str(meta.get("name", ""))
				return dyn_name if not dyn_name.is_empty() else status_id

	func _desc() -> String:
		match status_id:
			"vulnerable":
				return "受到的攻击伤害提高 50%（×1.5），每回合结束减少 1 层。"
			"weak":
				return "造成的攻击伤害降低 25%（×0.75），每回合结束减少 1 层。"
			"frail":
				return "从卡牌获得的格挡降低 25%（×0.75），每回合结束减少 1 层。"
			"ritual":
				return "每回合结束时，获得 %d 点力量。" % value
			"metallicize":
				return "每回合结束时，获得 %d 点格挡。" % value
			"artifact":
				return "抵挡下 %d 次负面状态施加。" % value
			"plow":
				return "仪式兽破防阈值：生命值降至 %d 或以下时立刻被打断眩晕，清除临时降力并转入第二阶段！" % value
			"ringing":
				return "鸣响压制：你每回合最多只能打出 1 张牌！（剩余 %d 回合）" % value
			"slippery":
				return "墨影滑溜：接下来 %d 次受到大于 1 点的攻击伤害时，将本次伤害强制降低为 1 点。" % value
			"asleep":
				return "沉睡状态：跳过攻击并靠覆甲防御；受到生命伤害或 %d 回合后立刻惊醒！" % value
			"steam_eruption":
				return "蒸汽积蓄：阵亡时引爆全部蒸汽，对玩家造成 %d 点伤害（可被格挡）。" % value
			"withering_presence":
				return "枯萎光环：再打出 %d 张非状态牌后，强行向手牌塞入 1 张灼伤。" % value
			"sandpit":
				return "流沙吞噬：每回合结束倒计时减 1（剩余 %d 回合），归零时立即被沙虫吞噬致死！" % value
			"sloth":
				return "知识诅咒·懒惰：你每回合最多只能打出 3 张牌。"
			"mind_rot":
				return "知识诅咒·思维腐化：每回合开始抽牌数量减少 %d 张。" % value
			"disintegration":
				return "知识诅咒·衰败：每回合结束时失去 %d 点生命。" % value
			"strength":
				return "每次攻击造成的伤害提高 %d 点。" % value
			"dexterity":
				return "从卡牌获得的格挡值调整 %+d 点。" % value
			"poison":
				return "回合开始时无视格挡失去 %d 点生命，随后层数减 1。" % value
			"thorns":
				return "每受到 1 次攻击，对攻击者反击造成 %d 点伤害。" % value
			"blur":
				return "下 %d 个回合开始时，你的格挡不会消失。" % value
			"accuracy":
				return "所有小刀额外造成 %d 点伤害。" % value
			"fan_of_knives":
				return "所有小刀改为攻击全体敌人。"
			"phantom_blades":
				return "所有小刀获得保留；每回合首张小刀额外造成 %d 点伤害。" % value
			"accelerant":
				return "敌方中毒每回合额外触发 %d 次。" % value
			"envenom":
				return "每次攻击造成未被格挡的伤害时，给予 %d 层中毒。" % value
			"well_laid_plans":
				return "回合结束时，不再自动丢弃手牌。"
			"tracking":
				return "处于虚弱状态的敌人受到的攻击伤害提高 50%。"
			"strangle":
				return "本回合你每打出 1 张牌，该敌人失去 %d 点生命。" % value
			"afterimage":
				return "你每打出 1 张牌，获得 %d 点格挡。" % value
			"noxious_fumes":
				return "回合开始时，给予所有敌人 %d 层中毒。" % value
			"infinite_blades":
				return "回合开始时，将 %d 张小刀加入手牌。" % value
			"tools_of_the_trade":
				return "回合开始时，抽 %d 张牌并丢弃 %d 张牌。" % [value, value]
			"serpent_form":
				return "你每打出 1 张牌，对随机敌人造成 %d 点伤害。" % value
			"speedster":
				return "回合进行中每抽到 1 张牌，对所有敌人造成 %d 点伤害。" % value
			"corrosive_wave":
				return "本回合每抽到 1 张牌，给予所有敌人 %d 层中毒。" % value
			"burst":
				return "本回合你打出的下 %d 张技能牌会被额外打出一次。" % value
			"master_planner":
				return "你打出的技能牌在本场战斗获得奇巧。"
			"wraith_form":
				return "每回合开始时，失去 %d 点敏捷。" % value
			"next_turn_block":
				return "下回合开始时获得 %d 点格挡。" % value
			"next_turn_draw":
				return "下回合开始时额外抽 %d 张牌。" % value
			"next_turn_energy":
				return "下回合开始时额外获得 %d 点能量。" % value
			"next_turn_double_damage":
				return "下回合你造成的所有攻击伤害翻倍。"
			"double_damage":
				return "本回合你造成的所有攻击伤害翻倍。"
			"double_block_turn":
				return "本回合你从卡牌获得的格挡值翻倍。"
			"next_skill_free":
				return "本回合下 %d 张技能牌耗能变为 0。" % value
			"bonus_card_reward":
				return "狩猎斩杀生效：战后额外增加 %d 张奖励备选卡。" % value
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
			"vicious":
				return "每当你给予敌人易伤时，抽 %d 张牌。" % value
			"juggernaut":
				return "每当你获得格挡时，对随机敌人造成 %d 点伤害。" % value
			"demon_form":
				return "在你的回合开始时，获得 %d 点力量。" % value
			"feel_no_pain":
				return "每当有 1 张牌被消耗时，获得 %d 点格挡。" % value
			"dark_embrace":
				return "每当有 1 张牌被消耗时，抽 %d 张牌。" % value
			"flame_barrier":
				return "本回合每受到 1 次攻击，对攻击者反伤 %d 点。" % value
			"rage":
				return "本回合每打出 1 张攻击牌，获得 %d 点格挡。" % value
			"inferno":
				return "回合开始失 1 血；回合内每次失血对所有敌人造成 %d 点伤害。" % value
			"crimson_mantle":
				return "在你的回合开始时，失去生命并获得 %d 点格挡。" % value
			"pyre":
				return "在你的回合开始时，获得 %d 点能量。" % value
			"one_two_punch":
				return "本回合你打出的下 %d 张攻击牌会被额外打出一次。" % value
			"hellraiser":
				return "每当你抽到名字含「打击」的牌时，自动免费打出。"
			"aggression":
				return "回合开始时，从弃牌堆取 %d 张随机攻击牌入手并升级。" % value
			"stampede":
				return "回合结束时，随机打出你手牌中的 %d 张攻击牌。" % value
			"juggling":
				return "每回合打出的第 3 张攻击牌会复制 %d 张加入手牌。" % value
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
				return "持续生效的战斗能力（当前数值：%d）。" % value


class _TransparentGlyph extends Control:
	## 100% 透明背景、无黑框、无黑底板的纯净矢量能力/状态图标
	var status_id: String = ""
	var value: int = 0

	func _init(p_status_id: String, p_value: int) -> void:
		status_id = p_status_id
		value = p_value
		custom_minimum_size = Vector2(24, 24)
		size = Vector2(24, 24)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(12, 12)
		match status_id:
			"vulnerable":
				# 洋红碎心裂盾 + 亮白裂纹
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-9, -8), c + Vector2(-1, -8), c + Vector2(-3, -1),
					c + Vector2(-1, 3), c + Vector2(-2, 9), c + Vector2(-8, 4)
				]), Color("#f0abfc"))
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(2, -8), c + Vector2(9, -8), c + Vector2(8, 4),
					c + Vector2(2, 9), c + Vector2(3, 2), c + Vector2(1, -2)
				]), Color("#c026d3"))
				draw_polyline(PackedVector2Array([
					c + Vector2(0, -9), c + Vector2(-2, -2), c + Vector2(2, 2), c + Vector2(0, 9)
				]), Color("#ffffff"), 2.0, true)
			"strength":
				var neg: bool = value < 0
				var sy: float = -1.0 if neg else 1.0
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10 * sy), c + Vector2(8, 0), c + Vector2(3.5, 0),
					c + Vector2(3.5, 9 * sy), c + Vector2(-3.5, 9 * sy), c + Vector2(-3.5, 0), c + Vector2(-8, 0)
				]), Color("#f87171") if neg else Color("#fbbf24"))
				draw_polyline(PackedVector2Array([
					c + Vector2(-5.5, -2 * sy), c + Vector2(0, -8.5 * sy), c + Vector2(5.5, -2 * sy)
				]), Color("#fecaca") if neg else Color("#fef9c3"), 1.8, true)
			"weak":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -8), c + Vector2(-3, -8), c + Vector2(2, -1), c + Vector2(-3, 2)]), Color("#34d399"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(1, 2), c + Vector2(6, 0), c + Vector2(9, 8), c + Vector2(4, 9)]), Color("#10b981"))
				draw_line(c + Vector2(5, -6), c + Vector2(-5, 6), Color("#d1fae5"), 2.0, true)
			"vicious":
				# 凶恶：赤紫三道撕裂尖爪（对应易伤抽牌）
				draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -9), c + Vector2(-4, -9), c + Vector2(-1, 9), c + Vector2(-5, 5)]), Color("#f43f5e"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-2, -10), c + Vector2(2, -10), c + Vector2(5, 10), c + Vector2(1, 6)]), Color("#fb7185"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(4, -8), c + Vector2(8, -8), c + Vector2(10, 7), c + Vector2(6, 4)]), Color("#e879f9"))
			"rupture":
				draw_circle(c, 8.5, Color("#e11d48"))
				draw_polyline(PackedVector2Array([
					c + Vector2(-6, -4), c + Vector2(-1, -1), c + Vector2(3, -3), c + Vector2(6, 5)
				]), Color("#ffe4e6"), 2.2, true)
			"demon_form":
				# 恶魔形态：赤红恶魔双角与金眼
				draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -10), c + Vector2(-3, -3), c + Vector2(-7, 2)]), Color("#ef4444"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(9, -10), c + Vector2(3, -3), c + Vector2(7, 2)]), Color("#ef4444"))
				draw_circle(c + Vector2(0, 2), 7.0, Color("#dc2626"))
				draw_circle(c + Vector2(-2.6, 1), 1.6, Color("#fde047"))
				draw_circle(c + Vector2(2.6, 1), 1.6, Color("#fde047"))
			"juggernaut":
				# 势不可当：天蓝重盾叠加金色战锤星芒
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(9, -5), c + Vector2(7, 5),
					c + Vector2(0, 10), c + Vector2(-7, 5), c + Vector2(-9, -5)
				]), Color("#38bdf8"))
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-4, -5), c + Vector2(4, -5), c + Vector2(4, 0),
					c + Vector2(1.5, 0), c + Vector2(1.5, 7), c + Vector2(-1.5, 7),
					c + Vector2(-1.5, 0), c + Vector2(-4, 0)
				]), Color("#fde047"))
			"feel_no_pain":
				# 无惧疼痛：亮银蓝心盾
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(9, -5), c + Vector2(7, 5),
					c + Vector2(0, 10), c + Vector2(-7, 5), c + Vector2(-9, -5)
				]), Color("#60a5fa"))
				draw_circle(c, 4.0, Color("#e0f2fe"))
			"dark_embrace":
				# 黑暗之拥：亮紫暗影羽翼
				draw_colored_polygon(PackedVector2Array([c + Vector2(-10, -5), c + Vector2(-2, -1), c + Vector2(-5, 8), c + Vector2(-9, 3)]), Color("#a855f7"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(10, -5), c + Vector2(2, -1), c + Vector2(5, 8), c + Vector2(9, 3)]), Color("#c084fc"))
				draw_circle(c, 3.6, Color("#fae8ff"))
			"flame_barrier":
				# 火焰屏障：炽橙烈焰双环
				draw_arc(c, 8.5, 0.0, TAU, 20, Color("#fb923c"), 3.2, true)
				draw_circle(c, 4.0, Color("#fde047"))
			"rage":
				# 狂怒：猩红金刃战斧
				draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -7), c + Vector2(0, -4), c + Vector2(8, -7), c + Vector2(6, 4), c + Vector2(0, 1), c + Vector2(-6, 4)]), Color("#f97316"))
				draw_line(c + Vector2(0, -8), c + Vector2(0, 10), Color("#fde68a"), 2.4, true)
			"inferno":
				# 狱火：炽红金芯双焰
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(7, -2), c + Vector2(8, 6), c + Vector2(0, 10), c + Vector2(-8, 6), c + Vector2(-7, -2)]), Color("#ef4444"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -4), c + Vector2(4, 2), c + Vector2(0, 7), c + Vector2(-4, 2)]), Color("#fde047"))
			"crimson_mantle":
				# 绯红披风
				draw_colored_polygon(PackedVector2Array([c + Vector2(-4, -9), c + Vector2(4, -9), c + Vector2(9, 9), c + Vector2(0, 6), c + Vector2(-9, 9)]), Color("#e11d48"))
				draw_line(c + Vector2(-4, -8), c + Vector2(4, -8), Color("#fde047"), 2.2, true)
			"pyre":
				# 薪火之源：金橙能量火苗
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(7, 1), c + Vector2(4, 9), c + Vector2(-4, 9), c + Vector2(-7, 1)]), Color("#f59e0b"))
				draw_circle(c + Vector2(0, 2), 3.6, Color("#fef9c3"))
			"one_two_punch":
				# 连环拳：金色冲击双星
				draw_circle(c + Vector2(-4, 2), 5.0, Color("#facc15"))
				draw_circle(c + Vector2(4, -2), 5.0, Color("#fb923c"))
			"hellraiser", "aggression", "stampede":
				# 剑刃爆发类能力：亮橙金交锋双剑
				draw_line(c + Vector2(-8, 8), c + Vector2(8, -8), Color("#fb923c"), 3.0, true)
				draw_line(c + Vector2(-8, -8), c + Vector2(8, 8), Color("#fde047"), 3.0, true)
			"juggling":
				# 杂耍：三色飞环
				draw_circle(c + Vector2(0, -5), 4.0, Color("#38bdf8"))
				draw_circle(c + Vector2(-5, 4), 4.0, Color("#fbbf24"))
				draw_circle(c + Vector2(5, 4), 4.0, Color("#f472b6"))
			"plating":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(9, -5), c + Vector2(7, 5),
					c + Vector2(0, 10), c + Vector2(-7, 5), c + Vector2(-9, -5)
				]), Color("#38bdf8"))
				draw_line(c + Vector2(-5, -2), c + Vector2(5, -2), Color("#e0f2fe"), 2.0, true)
				draw_line(c + Vector2(-4, 3), c + Vector2(4, 3), Color("#bae6fd"), 1.8, true)
			"barricade":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-9, -9), c + Vector2(-4, -9), c + Vector2(-4, -4),
					c + Vector2(-2, -4), c + Vector2(-2, -9), c + Vector2(2, -9),
					c + Vector2(2, -4), c + Vector2(4, -4), c + Vector2(4, -9),
					c + Vector2(9, -9), c + Vector2(9, 8), c + Vector2(-9, 8)
				]), Color("#60a5fa"))
				draw_line(c + Vector2(-6, 2), c + Vector2(6, 2), Color("#fde047"), 2.0, true)
			"corruption":
				draw_circle(c, 8.8, Color("#9333ea"))
				draw_circle(c + Vector2(0, -2), 4.2, Color("#f0abfc"))
			"cruelty":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-8, -7), c + Vector2(0, -9), c + Vector2(8, -7),
					c + Vector2(5, 8), c + Vector2(2, 1), c + Vector2(0, 9),
					c + Vector2(-2, 1), c + Vector2(-5, 8)
				]), Color("#ef4444"))
			"unmovable", "colossus":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-8, -9), c + Vector2(8, -9), c + Vector2(8, 2),
					c + Vector2(0, 10), c + Vector2(-8, 2)
				]), Color("#0ea5e9"))
				draw_line(c + Vector2(0, -6), c + Vector2(0, 6), Color("#e0f2fe"), 2.2, true)
				draw_line(c + Vector2(-5, -1), c + Vector2(5, -1), Color("#e0f2fe"), 2.2, true)
			"slow":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -9), c + Vector2(7, -9), c + Vector2(0, 0)]), Color("#f59e0b"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, 0), c + Vector2(7, 9), c + Vector2(-7, 9)]), Color("#d97706"))
				draw_line(c + Vector2(-8, -9), c + Vector2(8, -9), Color("#fef3c7"), 2.0, true)
				draw_line(c + Vector2(-8, 9), c + Vector2(8, 9), Color("#fef3c7"), 2.0, true)
			"reattach":
				draw_arc(c, 8.5, 0.25, PI - 0.25, 16, Color("#4ade80"), 3.0, true)
				draw_arc(c, 8.5, PI + 0.25, TAU - 0.25, 16, Color("#22c55e"), 3.0, true)
				draw_circle(c, 3.0, Color("#bbf7d0"))
			"adaptable":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(3.5, -3.5), c + Vector2(10, 0), c + Vector2(3.5, 3.5),
					c + Vector2(0, 10), c + Vector2(-3.5, 3.5), c + Vector2(-10, 0), c + Vector2(-3.5, -3.5)
				]), Color("#4ade80"))
				draw_circle(c, 3.2, Color("#fef08a"))
			"enrage":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(6, -3), c + Vector2(8, 5),
					c + Vector2(3, 9), c + Vector2(-3, 9), c + Vector2(-8, 5), c + Vector2(-6, -3)
				]), Color("#ef4444"))
				draw_circle(c + Vector2(0, 3), 3.8, Color("#fde047"))
			"painful_stabs":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-7, -8), c + Vector2(-2.5, 1), c + Vector2(0, -10),
					c + Vector2(2.5, 1), c + Vector2(7, -8), c + Vector2(5, 8), c + Vector2(-5, 8)
				]), Color("#fb7185"))
			"nemesis", "intangible":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(7, -4), c + Vector2(8, 7),
					c + Vector2(3.5, 4.5), c + Vector2(0, 9), c + Vector2(-3.5, 4.5),
					c + Vector2(-8, 7), c + Vector2(-7, -4)
				]), Color("#e2e8f0") if status_id == "intangible" else Color("#c4b5fd"))
				draw_circle(c + Vector2(-2.5, -2), 1.6, Color("#334155"))
				draw_circle(c + Vector2(2.5, -2), 1.6, Color("#334155"))
			"dampen":
				draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -5), c + Vector2(8, -5), c + Vector2(0, 9)]), Color("#818cf8"))
				draw_line(c + Vector2(-7, -9), c + Vector2(7, -9), Color("#c7d2fe"), 2.2, true)
			"hex":
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(8, 0), c + Vector2(0, 10), c + Vector2(-8, 0)]), Color("#a855f7"))
				draw_circle(c, 3.4, Color("#fae8ff"))
			"next_attack_free":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(2, -10), c + Vector2(-6, 1), c + Vector2(-1, 1),
					c + Vector2(-3, 10), c + Vector2(6, -1), c + Vector2(1, -1)
				]), Color("#fde047"))
			"no_draw":
				draw_circle(c, 8.2, Color("#dc2626"))
				draw_line(c + Vector2(-4.5, -4.5), c + Vector2(4.5, 4.5), Color("#ffffff"), 2.4, true)
				draw_line(c + Vector2(4.5, -4.5), c + Vector2(-4.5, 4.5), Color("#ffffff"), 2.4, true)
			"poison", "noxious_fumes", "envenom", "accelerant", "corrosive_wave":
				# 翠绿剧毒水滴/毒雾徽记
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(7, 1), c + Vector2(6, 7),
					c + Vector2(0, 10), c + Vector2(-6, 7), c + Vector2(-7, 1)
				]), Color("#22c55e"))
				draw_circle(c + Vector2(-2, 2), 2.5, Color("#bef264"))
				draw_circle(c + Vector2(3, 5), 1.6, Color("#ecfccb"))
			"dexterity":
				# 敏捷：青翠疾风上升/下降翼箭
				var dneg: bool = value < 0
				var dsy: float = -1.0 if dneg else 1.0
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10 * dsy), c + Vector2(9, 1), c + Vector2(3, 0),
					c + Vector2(3, 9 * dsy), c + Vector2(-3, 9 * dsy), c + Vector2(-3, 0), c + Vector2(-9, 1)
				]), Color("#f87171") if dneg else Color("#2dd4bf"))
				draw_circle(c, 2.2, Color("#ecfdf5"))
			"thorns":
				# 荆棘：亮翠金尖刺星环
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(3, -3), c + Vector2(10, -4), c + Vector2(4, 2),
					c + Vector2(7, 9), c + Vector2(0, 5), c + Vector2(-7, 9), c + Vector2(-4, 2),
					c + Vector2(-10, -4), c + Vector2(-3, -3)
				]), Color("#84cc16"))
				draw_circle(c, 3.0, Color("#ecfccb"))
			"accuracy", "fan_of_knives", "phantom_blades", "infinite_blades":
				# 小刀强化系能力：亮翠交错飞刀
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(3.5, -2), c + Vector2(2, 9), c + Vector2(-2, 9), c + Vector2(-3.5, -2)
				]), Color("#6ee7b7"))
				draw_line(c + Vector2(-7, 4), c + Vector2(7, -6), Color("#10b981"), 2.4, true)
				draw_line(c + Vector2(-5, 3), c + Vector2(5, 3), Color("#fef08a"), 2.2, true)
			"blur", "afterimage", "double_block_turn", "next_turn_block":
				# 残影/余像/暗影护盾：青蓝半透双盾
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(8, -5), c + Vector2(6, 5),
					c + Vector2(0, 10), c + Vector2(-6, 5), c + Vector2(-8, -5)
				]), Color("#14b8a6"))
				draw_arc(c, 5.0, 0.0, TAU, 16, Color("#ccfbf1"), 2.0, true)
			"serpent_form", "strangle":
				# 群蛇形态/紧勒：翡翠毒蛇 S 纹
				draw_arc(c + Vector2(0, -4), 5.0, PI, TAU, 12, Color("#4ade80"), 3.2, true)
				draw_arc(c + Vector2(0, 4), 5.0, 0.0, PI, 12, Color("#22c55e"), 3.2, true)
				draw_circle(c + Vector2(4, -5), 2.2, Color("#fef08a"))
			"burst", "next_skill_free", "next_turn_energy", "double_damage", "next_turn_double_damage":
				# 爆发/能量/伤害翻倍：亮青金闪电
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(2, -10), c + Vector2(-7, 1), c + Vector2(-1, 1),
					c + Vector2(-3, 10), c + Vector2(7, -1), c + Vector2(1, -1)
				]), Color("#34d399"))
				draw_circle(c, 2.5, Color("#fef08a"))
			"well_laid_plans", "tools_of_the_trade", "master_planner", "next_turn_draw", "speedster":
				# 保留/滤牌/过牌能力：青色双叠卡牌
				draw_rect(Rect2(c + Vector2(-7, -7), Vector2(10, 13)), Color("#0d9488"), true)
				draw_rect(Rect2(c + Vector2(-3, -5), Vector2(10, 13)), Color("#5eead4"), true)
			"tracking", "bonus_card_reward":
				# 跟踪/狩猎：翠金锁敌准星
				draw_arc(c, 7.5, 0.0, TAU, 18, Color("#4ade80"), 2.4, true)
				draw_circle(c, 2.6, Color("#fde047"))
			"wraith_form":
				# 幽魂形态降敏标记：苍青幽灵颅
				draw_circle(c, 7.5, Color("#99f6e4"))
				draw_circle(c + Vector2(-2.6, -1), 1.8, Color("#0f172a"))
				draw_circle(c + Vector2(2.6, -1), 1.8, Color("#0f172a"))
			"frail":
				# 脆弱（格挡-25%）：裂成两半的冰蓝破碎盾牌 + 亮白锯齿裂痕
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-9, -7), c + Vector2(-1, -9), c + Vector2(-2, 0),
					c + Vector2(-1, 9), c + Vector2(-7, 5)
				]), Color("#38bdf8"))
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(2, -9), c + Vector2(9, -7), c + Vector2(7, 5),
					c + Vector2(2, 9), c + Vector2(1, 0)
				]), Color("#0284c7"))
				draw_polyline(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(-2, -3), c + Vector2(2, 2), c + Vector2(0, 10)
				]), Color("#fef08a"), 2.0, true)
			"ringing":
				# 鸣响（仪式兽施加：本回合限打1牌）：亮金紫震荡大钟 + 左右回响音波弧
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -9), c + Vector2(5, -4), c + Vector2(7, 5),
					c + Vector2(-7, 5), c + Vector2(-5, -4)
				]), Color("#c084fc"))
				draw_circle(c + Vector2(0, 7.5), 2.5, Color("#fde047"))
				draw_arc(c, 9.8, -0.55, 0.55, 8, Color("#fde047"), 2.0, true)
				draw_arc(c, 9.8, PI - 0.55, PI + 0.55, 8, Color("#fde047"), 2.0, true)
			"plow":
				# 猛冲护势（仪式兽破防眩晕阈值）：炽橙双角冲锋盾 + 顶部金色眩晕星环
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-9, -8), c + Vector2(-4, -3), c + Vector2(-6, 1)
				]), Color("#fde047"))
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(9, -8), c + Vector2(4, -3), c + Vector2(6, 1)
				]), Color("#fde047"))
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-7, -3), c + Vector2(7, -3), c + Vector2(6, 5),
					c + Vector2(0, 10), c + Vector2(-6, 5)
				]), Color("#f97316"))
				draw_arc(c + Vector2(0, -6), 6.2, PI * 1.1, PI * 1.9, 10, Color("#fef9c3"), 1.8, true)
				draw_circle(c + Vector2(0, 2), 2.6, Color("#fff7ed"))
			"artifact":
				# 人工制品（抵消负面状态）：璀璨鎏金八角护符 + 中心星芒
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-4, -9), c + Vector2(4, -9), c + Vector2(9, -4), c + Vector2(9, 4),
					c + Vector2(4, 9), c + Vector2(-4, 9), c + Vector2(-9, 4), c + Vector2(-9, -4)
				]), Color("#eab308"))
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -5), c + Vector2(5, 0), c + Vector2(0, 5), c + Vector2(-5, 0)
				]), Color("#fef9c3"))
			"ritual":
				# 仪式（回合末加力量）：深红紫仪式焰冠 + 金瞳
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(8, 2), c + Vector2(5, 9),
					c + Vector2(-5, 9), c + Vector2(-8, 2)
				]), Color("#9333ea"))
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -6), c + Vector2(4, 3), c + Vector2(-4, 3)
				]), Color("#fbbf24"))
			"metallicize":
				# 金属化（回合末加格挡）：精钢六角装甲盾 + 四角铆钉
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(8, -5), c + Vector2(8, 5),
					c + Vector2(0, 10), c + Vector2(-8, 5), c + Vector2(-8, -5)
				]), Color("#94a3b8"))
				draw_circle(c, 3.6, Color("#e2e8f0"))
				draw_circle(c + Vector2(-4.5, -3), 1.2, Color("#334155"))
				draw_circle(c + Vector2(4.5, -3), 1.2, Color("#334155"))
			"sloth":
				# 懒惰诅咒（限打3牌）：深紫锁链螺旋蜗牛壳
				draw_circle(c + Vector2(1, 1), 8.0, Color("#7c3aed"))
				draw_arc(c + Vector2(1, 1), 5.2, 0.0, PI * 1.65, 14, Color("#ddd6fe"), 2.2, true)
				draw_circle(c + Vector2(1, 1), 2.0, Color("#f5d0fe"))
			"mind_rot":
				# 思维腐化（减抽牌）：毒紫裂纹大脑双叶
				draw_circle(c + Vector2(-3.5, 0), 5.5, Color("#a21caf"))
				draw_circle(c + Vector2(3.5, 0), 5.5, Color("#86198f"))
				draw_polyline(PackedVector2Array([
					c + Vector2(-6, -2), c + Vector2(-2, 1), c + Vector2(2, -2), c + Vector2(6, 2)
				]), Color("#a3e635"), 2.0, true)
			"disintegration":
				# 衰败（回合末失血）：猩红崩解碎块
				draw_rect(Rect2(c + Vector2(-7, -7), Vector2(6, 6)), Color("#ef4444"), true)
				draw_rect(Rect2(c + Vector2(1, -5), Vector2(6, 6)), Color("#f87171"), true)
				draw_rect(Rect2(c + Vector2(-5, 1), Vector2(5, 5)), Color("#b91c1c"), true)
				draw_rect(Rect2(c + Vector2(3, 3), Vector2(4, 4)), Color("#fca5a5"), true)
			"sandpit":
				# 流沙倒计时：琥珀金漩涡沙坑
				draw_arc(c, 8.8, 0.0, TAU, 18, Color("#d97706"), 2.6, true)
				draw_arc(c, 5.2, 0.6, TAU - 0.4, 14, Color("#fbbf24"), 2.2, true)
				draw_circle(c, 2.4, Color("#451a03"))
			"slippery":
				# 滑溜（受伤降为1）：青蓝水滴滑影弧
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(7, 2), c + Vector2(4, 9),
					c + Vector2(-4, 9), c + Vector2(-7, 2)
				]), Color("#06b6d4"))
				draw_arc(c + Vector2(-1, 1), 4.0, PI * 0.8, PI * 1.7, 8, Color("#ecfeff"), 2.0, true)
			"asleep":
				# 沉睡：靛蓝新月 + 金色 Z 睡眠符
				draw_circle(c + Vector2(-2, 0), 7.5, Color("#818cf8"))
				draw_circle(c + Vector2(2.2, -2.0), 6.2, Color("#0f172a"))
				draw_polyline(PackedVector2Array([
					c + Vector2(2, -7), c + Vector2(8, -7), c + Vector2(2, -1), c + Vector2(8, -1)
				]), Color("#fde047"), 2.0, true)
			"steam_eruption":
				# 蒸汽喷发（亡语自爆）：炽橙高热蒸汽云球
				draw_circle(c + Vector2(-3.5, 2), 5.0, Color("#e2e8f0"))
				draw_circle(c + Vector2(3.5, 2), 5.0, Color("#cbd5e1"))
				draw_circle(c + Vector2(0, -2.5), 5.6, Color("#fb923c"))
				draw_circle(c + Vector2(0, -2.5), 2.5, Color("#fef08a"))
			"withering_presence":
				# 枯萎光环（每4牌塞灼伤）：暗红灼热灰烬环
				draw_arc(c, 8.2, 0.0, TAU, 18, Color("#f43f5e"), 2.4, true)
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -6), c + Vector2(4, 2), c + Vector2(0, 6), c + Vector2(-4, 2)
				]), Color("#fb923c"))
			_:
				# 未来 AI 生成新能力牌默认透明金星徽记
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(3, -3), c + Vector2(10, 0), c + Vector2(3, 3),
					c + Vector2(0, 10), c + Vector2(-3, 3), c + Vector2(-10, 0), c + Vector2(-3, -3)
				]), Color("#fbbf24"))
				draw_circle(c, 3.0, Color("#fef9c3"))
