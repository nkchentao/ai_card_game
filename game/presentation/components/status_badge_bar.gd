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
	add_theme_constant_override("v_separation", 5)
	custom_minimum_size = Vector2(216, 34)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func update_statuses(statuses: Dictionary, status_meta: Dictionary = {}) -> void:
	for child in get_children():
		child.queue_free()

	var order: Array[String] = [
		"strength", "dexterity", "focus", "poison", "doom", "vulnerable", "weak", "frail", "debilitate", "thorns", "blur", "plating", "barricade", "corruption", "buffer", "vigor", "reflect",
		"accuracy", "fan_of_knives", "phantom_blades", "accelerant", "envenom", "well_laid_plans", "retain_hand_turn", "tracking", "strangle",
		"afterimage", "noxious_fumes", "infinite_blades", "tools_of_the_trade", "serpent_form", "speedster",
		"corrosive_wave", "burst", "master_planner", "wraith_form",
		"next_turn_block", "next_turn_draw", "draw_card_next_turn", "next_turn_energy", "next_turn_stars", "next_turn_double_damage", "double_damage", "double_block_turn", "next_skill_free", "next_attack_free", "next_power_free", "next_ethereal_free", "next_card_double", "debt",
		"vicious", "rupture", "demon_form", "juggernaut", "feel_no_pain", "dark_embrace",
		"inferno", "crimson_mantle", "pyre", "flame_barrier", "rage", "one_two_punch",
		"cruelty", "unmovable", "colossus", "hellraiser", "aggression", "stampede", "juggling",
		"biased_cognition", "loop", "hailstorm", "creative_ai", "echo_form", "machine_learning", "storm", "thunder", "coolant", "consuming_shadow", "feral", "iteration", "lightning_rod", "signal_boost", "spinner", "subroutine", "trash_to_treasure", "smokestack",
		"arsenal", "black_hole", "child_of_stars", "conqueror_double", "furnace", "genesis", "monarchs_gaze", "monologue", "orbit", "pale_blue_dot", "parry", "pillar_of_creation", "royalties", "seeking_edge", "spectrum_shift", "sword_sage", "the_sealed_throne", "tyranny", "void_form",
		"calcify", "borrowed_time_cost", "call_of_the_void", "countdown", "danse_macabre", "demesne", "devour_life", "forbidden_grimoire", "haunt", "lethality", "necro_mastery", "neurosurge", "oblivion", "pagestorm", "reaper_form", "sentry_mode", "shroud", "sic_em", "sleight_of_flesh", "spirit_of_ash",
		"coop_tank", "coop_hibernate", "coop_soulbound", "coop_sneaky", "coop_concoct",
		"slow", "reattach", "adaptable", "enrage", "painful_stabs", "nemesis", "intangible", "dampen", "hex",
		"ritual", "metallicize", "artifact", "confused", "temp_strength_down",
		"delayed_count", "stagger_shield", "deferred_dmg", "stasis", "resonance", "magnetized", "trick_bomb", "burn_mark", "frost_mark",
		"time_compound", "delayed_echo", "time_buffer", "time_loop", "aftershock", "resonance_amp", "kinetic_recycle", "trick_amp", "meltdown_amp",
		"aim", "quiver_max", "arrows_available", "impaled_arrows", "melody_wah", "melody_cho", "melody_ki", "mythic_form", "joyful_echo",
		"sacrifice_rite", "blood_altar", "feather_storm", "dark_chant",
		"oil", "assembly_line", "overcharge_core", "auto_turret_mod",
		"elem_ignis", "elem_terra", "elem_aqua", "potency", "active_runes", "master_anvil", "elemental_furnace",
		"combat_gold", "active_contracts", "house_edge", "loaded_dice",
		"know_fate", "prophecy", "astral_stance", "divine_scale",
		"crust", "tremor", "tectonic_plate", "seismic_core",
		"sword_mark", "sword_qi_surge", "hidden_edge", "swordbox_resonance", "sword_seeker", "half_vigor_retain",
		"sword_chase_bonus", "shatter_storm", "deep_scar", "furnace_sword_heart", "boundless_sword_domain", "immortal_sword_intent", "scar_resonance",
		"plow", "ringing", "slippery", "asleep", "steam_eruption", "withering_presence", "sandpit", "sloth", "mind_rot", "disintegration"
	]
	for sid in statuses.keys():
		if is_hidden_status(str(sid)):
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
	return sid in [
		"temp_strength", "temp_dexterity", "temp_focus",
		"temp_strength_loss", "temp_dexterity_loss",
		"enemy_temp_strength_down", "dampen_aura", "hex_aura"
	]


static func is_debuff_status(sid: String, val: int) -> bool:
	if (sid == "strength" or sid == "dexterity" or sid == "focus") and val < 0:
		return true
	return sid in [
		"vulnerable", "weak", "frail", "poison", "doom", "debilitate", "strangle", "no_draw", "slow", "dampen", "hex", "wraith_form",
		"ringing", "sloth", "mind_rot", "disintegration", "sandpit", "biased_cognition",
		"borrowed_time_cost", "neurosurge", "oblivion", "temp_strength_down", "debt", "confused",
		"deferred_dmg", "stasis", "resonance", "magnetized", "trick_bomb", "burn_mark", "frost_mark",
		"impaled_arrows", "oil", "tremor", "sword_mark"
	]


static func has_dedicated_glyph(status_id: String) -> bool:
	## 校验该状态是否拥有专属矢量图标（绝不回退默认通用四角星）
	return _TransparentGlyph.has_explicit_glyph(status_id)


static func has_registered_meta(status_id: String) -> bool:
	## 校验该状态是否同时拥有显式中文名称、清晰动态描述与专属矢量图标
	var tmp := _StatusIconItem.new(status_id, 2, {})
	var cname: String = tmp._cn_name()
	var cdesc: String = tmp._desc()
	tmp.free()
	if cname.is_empty() or cname == status_id:
		return false
	if cdesc.is_empty() or cdesc.begins_with("持续生效的战斗能力"):
		return false
	return has_dedicated_glyph(status_id)


static func collect_unit_status_entries(statuses: Dictionary, status_meta: Dictionary = {}) -> Dictionary:
	## 同源收集单位全部正面状态（buffs）与负面状态（debuffs），供点击英雄/怪物弹出的《杀戮尖塔》详情卡直接渲染
	var buffs: Array[Dictionary] = []
	var debuffs: Array[Dictionary] = []
	var order: Array[String] = [
		"strength", "dexterity", "focus", "poison", "doom", "vulnerable", "weak", "frail", "debilitate", "thorns", "blur", "plating", "metallicize",
		"ritual", "artifact", "confused", "barricade", "corruption", "buffer", "vigor", "reflect",
		"delayed_count", "stagger_shield", "deferred_dmg", "stasis", "resonance", "magnetized", "trick_bomb", "burn_mark", "frost_mark",
		"time_compound", "delayed_echo", "time_buffer", "time_loop", "aftershock", "resonance_amp", "kinetic_recycle", "trick_amp", "meltdown_amp",
		"aim", "quiver_max", "arrows_available", "impaled_arrows", "melody_wah", "melody_cho", "melody_ki", "mythic_form", "joyful_echo",
		"sacrifice_rite", "blood_altar", "feather_storm", "dark_chant",
		"oil", "assembly_line", "overcharge_core", "auto_turret_mod",
		"elem_ignis", "elem_terra", "elem_aqua", "potency", "active_runes", "master_anvil", "elemental_furnace",
		"combat_gold", "active_contracts", "house_edge", "loaded_dice",
		"know_fate", "prophecy", "astral_stance", "divine_scale",
		"crust", "tremor", "tectonic_plate", "seismic_core",
		"sword_mark", "sword_qi_surge", "hidden_edge", "swordbox_resonance", "sword_seeker", "half_vigor_retain",
		"sword_chase_bonus", "shatter_storm", "deep_scar", "furnace_sword_heart", "boundless_sword_domain", "immortal_sword_intent", "scar_resonance",
		"accuracy", "fan_of_knives", "phantom_blades", "accelerant", "envenom", "well_laid_plans", "retain_hand_turn", "tracking", "strangle",
		"afterimage", "noxious_fumes", "infinite_blades", "tools_of_the_trade", "serpent_form", "speedster",
		"corrosive_wave", "burst", "master_planner", "wraith_form",
		"next_turn_block", "next_turn_draw", "draw_card_next_turn", "next_turn_energy", "next_turn_stars", "next_turn_double_damage", "double_damage", "double_block_turn", "next_skill_free", "next_attack_free", "next_power_free", "next_ethereal_free", "next_card_double", "debt",
		"vicious", "rupture", "demon_form", "juggernaut", "feel_no_pain", "dark_embrace",
		"inferno", "crimson_mantle", "pyre", "flame_barrier", "rage", "one_two_punch",
		"cruelty", "unmovable", "colossus", "hellraiser", "aggression", "stampede", "juggling",
		"biased_cognition", "loop", "hailstorm", "creative_ai", "echo_form", "machine_learning", "storm", "thunder", "coolant", "consuming_shadow", "feral", "iteration", "lightning_rod", "signal_boost", "spinner", "subroutine", "trash_to_treasure", "smokestack",
		"arsenal", "black_hole", "child_of_stars", "conqueror_double", "furnace", "genesis", "monarchs_gaze", "monologue", "orbit", "pale_blue_dot", "parry", "pillar_of_creation", "royalties", "seeking_edge", "spectrum_shift", "sword_sage", "the_sealed_throne", "tyranny", "void_form",
		"calcify", "borrowed_time_cost", "call_of_the_void", "countdown", "danse_macabre", "demesne", "devour_life", "forbidden_grimoire", "haunt", "lethality", "necro_mastery", "neurosurge", "oblivion", "pagestorm", "reaper_form", "sentry_mode", "shroud", "sic_em", "sleight_of_flesh", "spirit_of_ash",
		"coop_tank", "coop_hibernate", "coop_soulbound", "coop_sneaky", "coop_concoct",
		"slow", "reattach", "adaptable", "enrage", "painful_stabs", "nemesis", "intangible", "dampen", "hex", "temp_strength_down",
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
			"id": str(meta.get("icon_template", sid)),
			"name": tmp._cn_name(),
			"value": tmp._display_value(),
			"show_number": tmp._should_show_number(),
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

		# 左侧：100% 透明无黑框矢量图标（标准模式二 m2_rule: 命名空间自动映射至专属模板图标）
		var glyph_id: String = str(meta.get("icon_template", status_id))
		var glyph := _TransparentGlyph.new(glyph_id, value)
		add_child(glyph)

		# 右侧：超大清晰核心叠加数值 + 厚重纯黑描边（绝不融入背景，手机横屏一眼看清！）
		if _should_show_number():
			var num := Label.new()
			num.text = str(disp_val)
			num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			num.add_theme_font_size_override("font_size", 20)
			var is_deb: bool = StatusBadgeBar.is_debuff_status(status_id, value)
			var val_col: Color = Color("#ff7b89") if disp_val < 0 else (Color("#fde047") if is_deb else Color("#ffffff"))
			num.add_theme_color_override("font_color", val_col)
			num.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
			num.add_theme_constant_override("outline_size", 5)
			num.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
			num.add_theme_constant_override("shadow_offset_x", 1)
			num.add_theme_constant_override("shadow_offset_y", 2)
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
			"unmovable", "hellraiser", "fan_of_knives", "well_laid_plans", "retain_hand_turn", "tracking",
			"master_planner", "double_damage", "next_turn_double_damage", "double_block_turn",
			"reflect", "conqueror_double", "seeking_edge", "forbidden_grimoire", "reaper_form",
			"necro_mastery", "coop_hibernate", "coop_soulbound", "coop_tank", "confused", "delayed_echo", "time_loop",
			"half_vigor_retain", "boundless_sword_domain"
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
		if status_id.begins_with("m2_rule:"):
			return str(meta.get("name", status_id))
		match status_id:
			"vulnerable":
				return "易伤"
			"debt":
				return "透支债务"
			"next_card_double":
				return "双发回响"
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
			"retain_hand_turn":
				return "保留手牌"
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
			# --- 故障机器人（Defect）全部能力与机制状态 ---
			"focus":
				return "集中"
			"biased_cognition":
				return "偏差认知"
			"loop":
				return "循环"
			"hailstorm":
				return "冰雹风暴"
			"buffer":
				return "缓冲"
			"creative_ai":
				return "创造性AI"
			"echo_form":
				return "回响形态"
			"machine_learning":
				return "机器学习"
			"storm":
				return "雷暴"
			"thunder":
				return "雷霆"
			"coolant":
				return "冷却剂"
			"consuming_shadow":
				return "吞噬暗影"
			"feral":
				return "野性"
			"iteration":
				return "迭代"
			"lightning_rod":
				return "引雷针"
			"signal_boost":
				return "信号增强"
			"spinner":
				return "旋转工艺"
			"subroutine":
				return "子程序"
			"trash_to_treasure":
				return "化废为宝"
			"smokestack":
				return "烟囱"
			"next_power_free":
				return "人工合成"
			"vigor":
				return "活力"
			"reflect":
				return "倒映"
			# --- 储君（Regent）全部能力与机制状态 ---
			"arsenal":
				return "武器库"
			"black_hole":
				return "黑洞"
			"child_of_stars":
				return "群星之子"
			"conqueror_double":
				return "征服者"
			"furnace":
				return "熔炉"
			"genesis":
				return "创世纪"
			"monarchs_gaze":
				return "王之凝视"
			"monologue":
				return "独白"
			"orbit":
				return "环绕轨道"
			"pale_blue_dot":
				return "暗淡蓝点"
			"parry":
				return "招架"
			"pillar_of_creation":
				return "创世之柱"
			"royalties":
				return "王国资产"
			"seeking_edge":
				return "追踪之刃"
			"spectrum_shift":
				return "光谱偏移"
			"sword_sage":
				return "剑圣"
			"the_sealed_throne":
				return "封印王座"
			"tyranny":
				return "暴政"
			"void_form":
				return "虚空形态"
			"next_turn_stars":
				return "下回合星星"
			# --- 亡灵契约师（Necrobinder）全部能力与机制状态 ---
			"doom":
				return "灾厄"
			"calcify":
				return "钙化"
			"borrowed_time_cost":
				return "预借时间"
			"call_of_the_void":
				return "虚空之唤"
			"countdown":
				return "倒数计时"
			"danse_macabre":
				return "死亡之舞"
			"debilitate":
				return "摧残"
			"demesne":
				return "领域"
			"devour_life":
				return "吞噬生命"
			"forbidden_grimoire":
				return "禁忌魔典"
			"haunt":
				return "纠缠"
			"lethality":
				return "致死性"
			"necro_mastery":
				return "亡灵精通"
			"neurosurge":
				return "精神过载"
			"next_ethereal_free":
				return "刺破帷幕"
			"oblivion":
				return "湮灭"
			"pagestorm":
				return "书页风暴"
			"reaper_form":
				return "死神形态"
			"sentry_mode":
				return "哨卫模式"
			"shroud":
				return "厄运之衣"
			"sic_em":
				return "紧追不放"
			"sleight_of_flesh":
				return "血肉戏法"
			"spirit_of_ash":
				return "灰烬之灵"
			# --- 联机合作专属能力与通用临时状态 ---
			"coop_concoct":
				return "涂毒调配"
			"coop_hibernate":
				return "冬眠"
			"coop_sneaky":
				return "暗影掩护"
			"coop_soulbound":
				return "灵魂绑定"
			"coop_tank":
				return "坦克"
			"draw_card_next_turn":
				return "谋划"
			"temp_strength_down":
				return "临时降力"
			"confused":
				return "混乱"
			"delayed_count":
				return "延时法阵"
			"stagger_shield":
				return "缓释"
			"deferred_dmg":
				return "时滞"
			"stasis":
				return "凝滞"
			"resonance":
				return "共振"
			"magnetized":
				return "磁化"
			"trick_bomb":
				return "诡牌"
			"burn_mark":
				return "火印"
			"frost_mark":
				return "霜印"
			"time_compound":
				return "时间复利"
			"delayed_echo":
				return "余波回响"
			"time_buffer":
				return "时空缓冲"
			"time_loop":
				return "时间闭环"
			"aftershock":
				return "余震"
			"resonance_amp":
				return "音爆增幅"
			"kinetic_recycle":
				return "动能回收"
			"trick_amp":
				return "诡诈增幅"
			"meltdown_amp":
				return "融毁催化"
			# --- Phase 18.0 《愚者》与六大经典角色 Mod 状态中文名 ---
			"aim":
				return "瞄准"
			"quiver_max":
				return "箭袋扩容"
			"arrows_available":
				return "可用箭矢"
			"impaled_arrows":
				return "穿刺箭矢"
			"melody_wah":
				return "旋律·哇"
			"melody_cho":
				return "旋律·啾"
			"melody_ki":
				return "旋律·叽"
			"mythic_form":
				return "神话形态"
			"joyful_echo":
				return "欢愉回响"
			"sacrifice_rite":
				return "祭祀"
			"blood_altar":
				return "鲜血祭坛"
			"feather_storm":
				return "羽翼风暴"
			"dark_chant":
				return "暗黑咏唱"
			"oil":
				return "石油"
			"assembly_line":
				return "流水线"
			"overcharge_core":
				return "超载核心"
			"auto_turret_mod":
				return "火力校准"
			"elem_ignis":
				return "火元素"
			"elem_terra":
				return "地元素"
			"elem_aqua":
				return "水元素"
			"potency":
				return "潜能"
			"active_runes":
				return "在场符文"
			"master_anvil":
				return "大师铁砧"
			"elemental_furnace":
				return "元素熔炉"
			"combat_gold":
				return "赌金筹码"
			"active_contracts":
				return "生效契约"
			"house_edge":
				return "庄家优势"
			"loaded_dice":
				return "灌铅骰子"
			"know_fate":
				return "知命"
			"prophecy":
				return "预言"
			"astral_stance":
				return "星界姿态"
			"divine_scale":
				return "神之天平"
			"crust":
				return "地壳"
			"tremor":
				return "震荡"
			"tectonic_plate":
				return "板块构造"
			"seismic_core":
				return "震源核心"
			"sword_mark":
				return "剑痕"
			"sword_qi_surge":
				return "剑气纵横"
			"hidden_edge":
				return "藏锋于拙"
			"swordbox_resonance":
				return "剑匣共鸣"
			"sword_seeker":
				return "寻隙飞剑"
			"half_vigor_retain":
				return "人剑合一"
			"sword_chase_bonus":
				return "剑阵锋芒"
			"shatter_storm":
				return "残剑悲鸣"
			"deep_scar":
				return "裂痕深镌"
			"furnace_sword_heart":
				return "名剑炉心"
			"boundless_sword_domain":
				return "无形剑域"
			"immortal_sword_intent":
				return "不灭剑心"
			"scar_resonance":
				return "破绽回响"
			_:
				var dyn_name: String = str(meta.get("name", ""))
				return dyn_name if not dyn_name.is_empty() else status_id

	func _desc() -> String:
		if status_id.begins_with("m2_rule:"):
			return "「%s」持续生效中（当前强度 %d）。" % [_cn_name(), value]
		match status_id:
			"vulnerable":
				return "受到的攻击伤害提高 50%（×1.5），每回合结束减少 1 层。"
			"debt":
				return "下回合开始时少获得 %d 点能量（偿还后清零）。" % value
			"next_card_double":
				return "你接下来打出的 %d 张牌会额外执行一次！" % value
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
			"retain_hand_turn":
				return "本回合结束时，保留你的所有手牌。"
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
			# --- 故障机器人（Defect）全部能力与机制描述 ---
			"focus":
				return "充能球的被动与激发效果提高 %+d 点。" % value
			"biased_cognition":
				return "在你的回合开始时，失去 %d 点集中。" % value
			"loop":
				return "在你的回合开始时，额外触发你最右侧充能球的被动能力 %d 次。" % value
			"hailstorm":
				return "在你的回合结束时，如果你有冰霜充能球，对所有敌人造成 %d 点伤害。" % value
			"buffer":
				return "抵挡下 %d 次你受到的生命值伤害。" % value
			"creative_ai":
				return "在你的回合开始时，将 %d 张随机能力牌加入你的手牌。" % value
			"echo_form":
				return "你每回合打出的前 %d 张牌会被额外打出一次。" % value
			"machine_learning":
				return "在你的回合开始时，额外抽 %d 张牌。" % value
			"storm":
				return "每当你打出一张能力牌时，生成 %d 个闪电充能球。" % value
			"thunder":
				return "每当你激发闪电充能球时，对被命中的敌人额外造成 %d 点伤害。" % value
			"coolant":
				return "在你的回合开始时，你每有一种不同的充能球，获得 %d 点格挡。" % value
			"consuming_shadow":
				return "在你的回合结束时，激发你最左侧的充能球 %d 次。" % value
			"feral":
				return "你每回合打出的前 %d 张 0 费攻击牌会放回你的手牌。" % value
			"iteration":
				return "每回合你第一次抽到状态牌时，额外抽 %d 张牌。" % value
			"lightning_rod":
				return "在下 %d 个回合开始时，生成 1 个闪电充能球。" % value
			"signal_boost":
				return "你的下 %d 张能力牌会被额外打出一次。" % value
			"spinner":
				return "在你的回合开始时，生成 %d 个玻璃充能球。" % value
			"subroutine":
				return "每当你打出一张能力牌时，获得 %d 点能量。" % value
			"trash_to_treasure":
				return "每当你生成状态牌时，随机生成 %d 个充能球。" % value
			"smokestack":
				return "每当你生成 1 张状态牌时，对所有敌人造成 %d 点伤害。" % value
			"next_power_free":
				return "你打出的下 %d 张能力牌耗能变为 0。" % value
			"vigor":
				return "你的下一次攻击额外造成 %d 点伤害。" % value
			"reflect":
				return "本回合将你格挡掉的攻击伤害反弹给攻击者。"
			# --- 储君（Regent）全部能力与机制描述 ---
			"arsenal":
				return "每当你生成一张牌时，获得 %d 点力量。" % value
			"black_hole":
				return "每当你获得或花费 1 颗星星时，对所有敌人造成 %d 点伤害。" % value
			"child_of_stars":
				return "每当你花费 1 颗星星时，获得 %d 点格挡。" % value
			"conqueror_double":
				return "本回合君王之剑对敌人造成双倍伤害。"
			"furnace":
				return "在你的回合开始时，铸造 %d（强化君王之剑）。" % value
			"genesis":
				return "在你的回合开始时，获得 %d 颗星星。" % value
			"monarchs_gaze":
				return "每当你攻击敌人时，该敌人在本回合失去 %d 点力量。" % value
			"monologue":
				return "本回合每打出一张牌，在本回合获得 %d 点临时力量。" % value
			"orbit":
				return "你每花费 4 点能量，就获得 %d 点能量。" % value
			"pale_blue_dot":
				return "若你在单回合内打出至少 5 张牌，下回合开始额外抽 %d 张牌。" % value
			"parry":
				return "打出君王之剑时，同时获得 %d 点格挡。" % value
			"pillar_of_creation":
				return "每当你生成一张牌时，获得 %d 点格挡。" % value
			"royalties":
				return "战斗结束时，额外获得 %d 金币。" % value
			"seeking_edge":
				return "君王之剑改为对所有敌人造成伤害。"
			"spectrum_shift":
				return "在你的回合开始时，将 %d 张随机无色牌加入你的手牌。" % value
			"sword_sage":
				return "君王之剑获得重放 %d（额外重复打出 %d 次）。" % [value, value]
			"the_sealed_throne":
				return "你每打出一张牌，获得 %d 颗星星。" % value
			"tyranny":
				return "在你的回合开始时，抽 %d 张牌并从手牌中消耗 %d 张牌。" % [value, value]
			"void_form":
				return "每回合打出的前 %d 张牌耗能变为 0（免费打出）。" % value
			"next_turn_stars":
				return "下回合开始时，额外获得 %d 颗星星。" % value
			# --- 亡灵契约师（Necrobinder）全部能力与机制描述 ---
			"doom":
				return "回合结束时，若生命值 ≤ %d（灾厄层数），立即死亡！" % value
			"calcify":
				return "奥斯提的攻击额外造成 %d 点伤害。" % value
			"borrowed_time_cost":
				return "本回合你所有手牌的耗能增加 %d 点能量。" % value
			"call_of_the_void":
				return "在你的回合开始时，将 %d 张附带虚无的随机牌加入手牌。" % value
			"countdown":
				return "在你的回合开始时，给予随机敌人 %d 层灾厄。" % value
			"danse_macabre":
				return "每当你打出耗能 ≥ 2 的牌时，获得 %d 点格挡。" % value
			"debilitate":
				return "接下来 %d 回合内，该敌人身上的易伤与虚弱效果翻倍。" % value
			"demesne":
				return "在你的回合开始时，获得 %d 点能量并额外抽 %d 张牌。" % [value, value]
			"devour_life":
				return "每当你打出一张「灵魂」时，召唤 %d 点奥斯提。" % value
			"forbidden_grimoire":
				return "战斗结束时，你可以从牌组中选择 1 张牌永久移除。"
			"haunt":
				return "每当你打出一张「灵魂」时，随机一名敌人失去 %d 点生命。" % value
			"lethality":
				return "每回合打出的第一张攻击牌额外造成 %d%% 伤害。" % value
			"necro_mastery":
				return "每当奥斯提失去生命值时，所有敌人失去等量生命值。"
			"neurosurge":
				return "在你的回合开始时，给予自身 %d 层灾厄。" % value
			"next_ethereal_free":
				return "你打出的下 %d 张虚无牌耗能变为 0。" % value
			"oblivion":
				return "本回合你每打出一张牌，给予该敌人 %d 层灾厄。" % value
			"pagestorm":
				return "每当你抽到一张虚无牌时，额外抽 %d 张牌。" % value
			"reaper_form":
				return "每当你的攻击造成伤害时，同时给予等量的灾厄。"
			"sentry_mode":
				return "在你的回合开始时，将 %d 张「扫荡凝视」加入手牌。" % value
			"shroud":
				return "每当你给予敌人灾厄时，获得 %d 点格挡。" % value
			"sic_em":
				return "本回合内，每当奥斯提攻击这名敌人时，召唤 %d 点奥斯提。" % value
			"sleight_of_flesh":
				return "每当你给予敌人负面状态时，对其造成 %d 点伤害。" % value
			"spirit_of_ash":
				return "每当你打出一张虚无牌时，获得 %d 点格挡。" % value
			# --- 联机合作专属能力与通用临时状态描述 ---
			"coop_concoct":
				return "本回合你的每次攻击额外给予目标 %d 层中毒。" % value
			"coop_hibernate":
				return "你的冰霜充能球触发被动与激发时，同时为全体队友提供格挡。"
			"coop_sneaky":
				return "每当其他队友打出一张攻击牌时，你获得 %d 点格挡。" % value
			"coop_soulbound":
				return "与队友灵魂绑定：你生成灵魂或抽满牌时，也向队友抽牌堆加入灵魂。"
			"coop_tank":
				return "你受到的敌人伤害提高 50%，但全体队友受到的敌人伤害降低 50%。"
			"draw_card_next_turn":
				return "下回合开始时，额外抽 %d 张牌。" % value
			"temp_strength_down":
				return "本回合临时降低 %d 点力量，回合结束后自动恢复。" % value
			"confused":
				return "每当你抽到一张可打出的非 X 费卡牌时，其耗能随机变为 0~3 点。"
			"delayed_count":
				return "已埋下 %d 个延时法阵，将在未来回合初或【快进】时自动引爆。" % value
			"stagger_shield":
				return "本轮最多将 %d 点未格挡伤害推迟转入【时滞】账本，当回合不扣血。" % value
			"deferred_dmg":
				return "待结算的缓释伤害（%d 点）：若在你的下个回合结束前未消除或转移，才会扣除等量生命。" % value
			"stasis":
				return "时间凝滞：攻击造成的每次伤害降低 %d 点，每回合结束减少 1 层。" % (value * 3)
			"resonance":
				return "当前 %d / 10 层共振：叠满 10 层时当场震碎全部护甲并炸出 20 点音爆伤害！" % value
			"magnetized":
				return "磁极力场：被攻击时为攻击者吸取 2 点护甲，并使其余磁化敌人承受 50%% 溅射伤害。"
			"trick_bomb":
				return "口袋里被塞入 %d 层炸弹诡牌：下次行动时引爆，每层对自身造成 5 点反噬伤害！" % value
			"burn_mark":
				return "炼金火印（%d 层）：回合末灼烧等量生命；若与【霜印】相遇立即 1:1 发生【融毁爆炸】（每层 5 穿甲伤+2甲）！" % value
			"frost_mark":
				return "炼金霜印（%d 层）：攻击伤害降低 %d 点；若与【火印】相遇立即 1:1 发生【融毁爆炸】（每层 5 穿甲伤+2甲）！" % [value, int(ceil(float(value) * 0.5))]
			"time_compound":
				return "你的每个【延时法阵】每跳动 1 次倒计时，其伤害或格挡永久 +%d。" % value
			"delayed_echo":
				return "每当一个【延时法阵】触发后，自动重新埋下 1 个数值减半、1 回合后触发的余波法阵。"
			"time_buffer":
				return "你的每个回合开始时，自动获得 %d 点【缓释】。" % value
			"time_loop":
				return "每回合你打出的第 1 张非消耗非能力牌结算后自动倒带回抽牌堆顶，且本场耗能 -1。"
			"aftershock":
				return "敌人的【共振】满 10 层引爆清零后，自动返还保留 %d 层共振。" % value
			"resonance_amp":
				return "【共振】满 10 层引爆时额外造成 +%d 点音爆伤害。" % value
			"kinetic_recycle":
				return "回合开始剩余格挡清零时，每有 3 点未破损格挡，对所有敌人施加 %d 层【共振】。" % value
			"trick_amp":
				return "敌人身上的每层【诡牌】爆炸时额外造成 +%d 点伤害。" % value
			"meltdown_amp":
				return "每 1 层【冰火融毁】碰撞爆炸额外造成 +%d 点穿甲伤害。" % value
			# --- Phase 18.0 《愚者》与六大经典角色 Mod 状态详细说明 ---
			"aim":
				return "你的所有射箭攻击基础伤害提高 +%d 点。" % value
			"quiver_max":
				return "本场战斗你的箭矢持有上限额外提高了 +%d 支。" % value
			"arrows_available":
				return "当前箭袋中共有 %d 支可用箭矢，射出后钉在敌人身上，可通过连击3次、击杀或拔箭牌回收。" % value
			"impaled_arrows":
				return "身上插着 %d 支愚者箭矢：被累计攻击命中满 3 次自动震落归还 1 支，阵亡或被拔箭牌命中时全部拔出！" % value
			"melody_wah":
				return "已奏响【哇！】音符（强度 %d）：与啾、叽凑齐多重旋律可成倍提升旋律技连击段数。" % value
			"melody_cho":
				return "已奏响【啾！】音符（强度 %d）：与哇、叽凑齐多重旋律可成倍提升旋律技连击段数。" % value
			"melody_ki":
				return "已奏响【叽！】音符（强度 %d）：与哇、啾凑齐多重旋律可成倍提升旋律技连击段数。" % value
			"mythic_form":
				return "在你的回合开始时，随机将 %d 张保留0费【神话塔罗牌】加入你的手牌。" % value
			"joyful_echo":
				return "每当你拔回 1 支箭矢或将 1 张悲伤转化为喜悦时，自动获得 %d 点格挡。" % value
			"sacrifice_rite":
				return "已献上 %d 层祭祀：强化所有邪教仪式器具卡牌，并可被大祭司终技消耗爆发。" % value
			"blood_altar":
				return "每当你触发【血染】支付最大生命或执行【献仪】时，对所有敌人造成 %d 点伤害并抽 1 张牌。" % value
			"feather_storm":
				return "在你的回合开始时，随机将 %d 张零费消耗的三色羽毛加入你的手牌。" % value
			"dark_chant":
				return "在你的回合开始时，获得 %d 层【仪式】。" % value
			"oil":
				return "浑身浸透 %d 层高粘石油：被引爆时每层受到高额爆燃伤害！" % value
			"assembly_line":
				return "在你的回合开始时，自动向手牌生产 %d 张【材料】。" % value
			"overcharge_core":
				return "每当你消耗 1 张【材料】时，获得 %d 点格挡并对随机敌人造成 %d 点伤害。" % [value, value]
			"auto_turret_mod":
				return "你的所有【炮塔】与【地雷】充能球触发伤害与护甲额外提高 +%d 点。" % value
			"elem_ignis":
				return "持有 %d 点【火元素（Ignis）】，可用于锻造火石、棘刺等符文。" % value
			"elem_terra":
				return "持有 %d 点【地元素（Terra）】，可用于锻造护佑、棘刺、勤勉等符文。" % value
			"elem_aqua":
				return "持有 %d 点【水元素（Aqua）】，可用于锻造疗愈、护佑、勤勉等符文。" % value
			"potency":
				return "铁匠潜能：你铸造的所有新符文初始威能永久提高 +%d 点。" % value
			"active_runes":
				return "当前铁砧上共悬浮 %d / 7 枚激活符文，用重锤【敲碎】可立即触发双倍符文神威！" % value
			"master_anvil":
				return "每当你铸造或敲碎 1 枚符文时，获得 %d 点格挡并随机【强化】1 张手牌。" % value
			"elemental_furnace":
				return "在你的回合开始时，各获得 %d 点火、地、水元素。" % value
			"combat_gold":
				return "当前持有 %d 枚战中赌金筹码：可用于挥霍触发赌徒强力卡牌，战斗胜利后折算为额外金币。" % value
			"active_contracts":
				return "当前共有 %d 份待兑现的赌徒契约，达成条件瞬间立即结算高倍红利！" % value
			"house_edge":
				return "每当你花费赌金或达成 1 份契约时，对所有敌人造成 %d 点伤害。" % value
			"loaded_dice":
				return "在你的回合开始时，获得 %d 枚赌金筹码并额外抽 1 张牌。" % value
			"know_fate":
				return "知命觉醒：每当你执行【预见】时，自动获得 %d 点格挡并对随机敌人造成 %d 点伤害。" % [value, value]
			"prophecy":
				return "已凝聚 %d 层预言：蓄满 10 层或打出【终命】牌时消耗全部预言降下神罚清场！" % value
			"astral_stance":
				return "星界姿态：所有【预见】额外多看 1 张牌，回合结束保留手牌并获得 %d 点格挡。" % value
			"divine_scale":
				return "神之天平：每回合前 %d 次通过【预见】弃置卡牌时，获得 1 点能量并抽 1 张牌。" % value
			"crust":
				return "披覆 %d 层厚重地壳：受敌攻击减伤 %d 点（最多减半）、回合结束凝结 %d 点格挡，受重击剥落反震 4 伤。" % [value, value, value]
			"tremor":
				return "地质震荡（%d 层）：攻击伤害降低 %d 点，被【板块震裂】命中时额外承受 %d 点崩塌伤，回合末 -1。" % [value, value * 2, value * 4]
			"tectonic_plate":
				return "在你的回合开始时，自动获得 %d 层【地壳】。" % value
			"seismic_core":
				return "每当你消耗或剥落 1 层【地壳】时，对所有敌人造成 %d 点地震伤害。" % value
			"sword_mark":
				return "剑痕破绽（当前 %d/5 层）：每叠满 5 层立即崩裂清空 5 层，造成 12 点无视格挡直伤并为剑尊恢复 1 点能量！" % value
			"sword_qi_surge":
				return "每当你出鞘 1 把飞剑，自动对所有敌人给予 %d 层【剑痕】。" % value
			"hidden_edge":
				return "回合结束时，青铜剑匣中每有 1 把飞剑，额外获得 %d 点活力与 1 点格挡。" % value
			"swordbox_resonance":
				return "每当你归鞘飞剑时，每收回 1 把获得 %d 点活力，并抽 1 张牌（每回合最多 2 次）。" % value
			"sword_seeker":
				return "你的出鞘飞剑每次追击时，额外给予目标 %d 层【剑痕】。" % value
			"half_vigor_retain":
				return "本回合你的攻击牌消耗活力时，保留一半（向下取整）的活力不消散！"
			"sword_chase_bonus":
				return "你的出鞘飞剑每次追击造成的穿刺伤害提高 +%d 点。" % value
			"shatter_storm":
				return "每当你震碎 1 把飞剑时，对所有敌人造成 %d 点残剑穿刺伤害并给予 2 层【剑痕】。" % value
			"deep_scar":
				return "敌人的【剑痕】满 5 层崩裂时，造成的无视格挡直伤额外提高 +%d 点。" % value
			"furnace_sword_heart":
				return "回合结束时，若本回合曾碎剑，名剑炉心自动为你重铸 %d 把飞剑归入青铜剑匣。" % value
			"boundless_sword_domain":
				return "无形剑域：回合结束时，你的出鞘悬浮飞剑同样视作留在匣中（提供护体剑罡格挡与藏锋养剑加成）。"
			"immortal_sword_intent":
				return "每个回合开始时，自动获得 %d 点活力并出鞘 1 把飞剑。" % value
			"scar_resonance":
				return "每当任意敌人的【剑痕】满 5 层崩裂时，抽 1 张牌并获得 %d 点格挡。" % value
			_:
				return "「%s」持续生效中（当前强度 %d）。" % [_cn_name(), value]


class _TransparentGlyph extends Control:
	## 100% 透明背景、无黑框、无黑底板的纯净矢量能力/状态图标
	const EXPLICIT_GLYPH_IDS: Array[String] = [
		"vulnerable", "strength", "weak", "vicious", "rupture", "demon_form", "juggernaut", "feel_no_pain",
		"dark_embrace", "flame_barrier", "rage", "inferno", "crimson_mantle", "pyre", "one_two_punch",
		"hellraiser", "aggression", "stampede", "juggling", "plating", "barricade", "corruption", "cruelty",
		"unmovable", "colossus", "slow", "reattach", "adaptable", "enrage", "painful_stabs", "nemesis",
		"intangible", "dampen", "hex", "next_attack_free", "no_draw", "poison", "noxious_fumes", "envenom",
		"accelerant", "corrosive_wave", "dexterity", "thorns", "accuracy", "fan_of_knives", "phantom_blades",
		"infinite_blades", "blur", "afterimage", "double_block_turn", "next_turn_block", "serpent_form",
		"strangle", "burst", "next_skill_free", "next_turn_energy", "double_damage", "next_turn_double_damage",
		"well_laid_plans", "retain_hand_turn", "tools_of_the_trade", "master_planner", "next_turn_draw", "speedster", "tracking",
		"bonus_card_reward", "wraith_form", "frail", "ringing", "plow", "artifact", "ritual", "metallicize",
		"sloth", "mind_rot", "disintegration", "sandpit", "slippery", "asleep", "steam_eruption", "withering_presence",
		"focus", "biased_cognition", "loop", "hailstorm", "buffer", "creative_ai", "echo_form", "machine_learning",
		"storm", "thunder", "coolant", "consuming_shadow", "feral", "iteration", "lightning_rod", "signal_boost",
		"spinner", "subroutine", "trash_to_treasure", "smokestack", "next_power_free", "vigor", "reflect",
		"arsenal", "black_hole", "child_of_stars", "conqueror_double", "furnace", "genesis", "monarchs_gaze",
		"monologue", "orbit", "pale_blue_dot", "parry", "pillar_of_creation", "royalties", "seeking_edge",
		"spectrum_shift", "sword_sage", "the_sealed_throne", "tyranny", "void_form", "next_turn_stars",
		"doom", "calcify", "borrowed_time_cost", "call_of_the_void", "countdown", "danse_macabre", "debilitate",
		"demesne", "devour_life", "forbidden_grimoire", "haunt", "lethality", "necro_mastery", "neurosurge",
		"next_ethereal_free", "oblivion", "pagestorm", "reaper_form", "sentry_mode", "shroud", "sic_em",
		"sleight_of_flesh", "spirit_of_ash",
		"coop_concoct", "coop_hibernate", "coop_sneaky", "coop_soulbound", "coop_tank", "draw_card_next_turn",
		"temp_strength_down", "debt", "next_card_double", "confused",
		"delayed_count", "stagger_shield", "deferred_dmg", "stasis", "resonance", "magnetized", "trick_bomb", "burn_mark", "frost_mark",
		"time_compound", "delayed_echo", "time_buffer", "time_loop", "aftershock", "resonance_amp", "kinetic_recycle", "trick_amp", "meltdown_amp",
		"aim", "quiver_max", "arrows_available", "impaled_arrows", "melody_wah", "melody_cho", "melody_ki", "mythic_form", "joyful_echo",
		"sacrifice_rite", "blood_altar", "feather_storm", "dark_chant",
		"oil", "assembly_line", "overcharge_core", "auto_turret_mod",
		"elem_ignis", "elem_terra", "elem_aqua", "potency", "active_runes", "master_anvil", "elemental_furnace",
		"combat_gold", "active_contracts", "house_edge", "loaded_dice",
		"know_fate", "prophecy", "astral_stance", "divine_scale",
		"crust", "tremor", "tectonic_plate", "seismic_core",
		"sword_mark", "sword_qi_surge", "hidden_edge", "swordbox_resonance", "sword_seeker", "half_vigor_retain",
		"sword_chase_bonus", "shatter_storm", "deep_scar", "furnace_sword_heart", "boundless_sword_domain", "immortal_sword_intent", "scar_resonance"
	]

	var status_id: String = ""
	var value: int = 0

	static func has_explicit_glyph(sid: String) -> bool:
		return sid in EXPLICIT_GLYPH_IDS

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
			"well_laid_plans", "retain_hand_turn", "tools_of_the_trade", "master_planner", "next_turn_draw", "speedster":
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
			# === 故障机器人（Defect）专属透明矢量图标 ===
			"focus":
				# 集中：青蓝光学聚焦双环+核心光点（负集中转赤红）
				var fcol: Color = Color("#f87171") if value < 0 else Color("#38bdf8")
				draw_arc(c, 8.5, 0.0, TAU, 20, fcol, 2.4, true)
				draw_arc(c, 4.4, 0.0, TAU, 16, Color("#e0f2fe"), 1.8, true)
				draw_circle(c, 2.0, Color("#fde047") if value >= 0 else Color("#fca5a5"))
			"biased_cognition":
				# 偏差认知：紫红裂纹电子芯
				draw_rect(Rect2(c + Vector2(-7, -7), Vector2(14, 14)), Color("#be123c"), true)
				draw_polyline(PackedVector2Array([
					c + Vector2(-6, -6), c + Vector2(-1, -1), c + Vector2(2, -4), c + Vector2(6, 5)
				]), Color("#f0abfc"), 2.2, true)
				draw_circle(c + Vector2(-3, 3), 2.0, Color("#38bdf8"))
			"loop":
				# 循环：青蓝双弧循环箭头
				draw_arc(c, 7.6, 0.35, PI - 0.35, 16, Color("#38bdf8"), 2.8, true)
				draw_arc(c, 7.6, PI + 0.35, TAU - 0.35, 16, Color("#22d3ee"), 2.8, true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(8.5, -1), c + Vector2(5, -5), c + Vector2(10, -5)]), Color("#e0f2fe"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-8.5, 1), c + Vector2(-5, 5), c + Vector2(-10, 5)]), Color("#e0f2fe"))
			"hailstorm":
				# 冰雹风暴：冰晶六芒菱霜风暴
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(5, -2), c + Vector2(0, 6), c + Vector2(-5, -2)]), Color("#7dd3fc"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-6, 1), c + Vector2(-2, 5), c + Vector2(-6, 10), c + Vector2(-10, 5)]), Color("#38bdf8"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(6, 1), c + Vector2(10, 5), c + Vector2(6, 10), c + Vector2(2, 5)]), Color("#bae6fd"))
			"buffer":
				# 缓冲：双层高亮脉冲防罩
				draw_arc(c, 9.0, 0.0, TAU, 22, Color("#60a5fa"), 2.8, true)
				draw_arc(c, 5.5, 0.0, TAU, 18, Color("#bae6fd"), 2.0, true)
				draw_circle(c, 2.2, Color("#ffffff"))
			"creative_ai":
				# 创造性AI：电蓝神经芯片节点
				draw_rect(Rect2(c + Vector2(-6, -6), Vector2(12, 12)), Color("#0284c7"), true)
				draw_line(c + Vector2(-10, -3), c + Vector2(10, -3), Color("#7dd3fc"), 1.6, true)
				draw_line(c + Vector2(-10, 3), c + Vector2(10, 3), Color("#7dd3fc"), 1.6, true)
				draw_circle(c, 3.2, Color("#fde047"))
			"echo_form":
				# 回响形态：天蓝三重叠影波纹
				draw_circle(c + Vector2(-3.5, 2), 5.2, Color("#0284c7"))
				draw_circle(c + Vector2(0, 0), 5.6, Color("#38bdf8"))
				draw_circle(c + Vector2(3.5, -2), 5.2, Color("#bae6fd"))
			"machine_learning":
				# 机器学习：青绿数据芯片+上行抽牌尖
				draw_rect(Rect2(c + Vector2(-6, -2), Vector2(12, 10)), Color("#0d9488"), true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(7, -2), c + Vector2(-7, -2)]), Color("#5eead4"))
				draw_circle(c + Vector2(0, 3), 2.2, Color("#fef08a"))
			"storm":
				# 雷暴：电蓝积雨云+金雷
				draw_circle(c + Vector2(-4, -3), 4.8, Color("#38bdf8"))
				draw_circle(c + Vector2(3, -3), 5.2, Color("#0284c7"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(1, -2), c + Vector2(-4, 4), c + Vector2(0, 4), c + Vector2(-2, 10), c + Vector2(5, 2), c + Vector2(1, 2)]), Color("#fde047"))
			"thunder":
				# 雷霆：明黄粗壮落雷叉
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(3, -10), c + Vector2(-7, 1), c + Vector2(-1, 1),
					c + Vector2(-4, 10), c + Vector2(7, -2), c + Vector2(1, -2)
				]), Color("#facc15"))
				draw_arc(c, 9.0, -0.7, 0.7, 8, Color("#38bdf8"), 1.8, true)
			"coolant":
				# 冷却剂：冰青液滴护瓶
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(7, 2), c + Vector2(5, 8), c + Vector2(-5, 8), c + Vector2(-7, 2)]), Color("#06b6d4"))
				draw_circle(c + Vector2(-1.5, 3), 2.5, Color("#cffafe"))
			"consuming_shadow":
				# 吞噬暗影：深紫黑涡吞噬环
				draw_circle(c, 8.6, Color("#581c87"))
				draw_arc(c, 7.6, 0.0, PI * 1.4, 14, Color("#c084fc"), 2.4, true)
				draw_circle(c, 3.6, Color("#0f172a"))
			"feral":
				# 野性：炽橙三道机甲利爪回收弧
				draw_line(c + Vector2(-8, -6), c + Vector2(-2, 7), Color("#fb923c"), 2.6, true)
				draw_line(c + Vector2(-1, -8), c + Vector2(4, 7), Color("#facc15"), 2.6, true)
				draw_line(c + Vector2(5, -6), c + Vector2(9, 5), Color("#f97316"), 2.4, true)
			"iteration":
				# 迭代：双环递推节点
				draw_arc(c + Vector2(-3.5, 0), 5.2, 0.0, TAU, 16, Color("#38bdf8"), 2.2, true)
				draw_arc(c + Vector2(3.5, 0), 5.2, 0.0, TAU, 16, Color("#2dd4bf"), 2.2, true)
			"lightning_rod":
				# 引雷针：银蓝避雷尖塔+顶金火花
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(4, 9), c + Vector2(-4, 9)]), Color("#94a3b8"))
				draw_circle(c + Vector2(0, -7), 3.0, Color("#fde047"))
				draw_line(c + Vector2(-7, -3), c + Vector2(7, -3), Color("#38bdf8"), 2.0, true)
			"signal_boost":
				# 信号增强：发射塔+三道波弧
				draw_line(c + Vector2(0, -2), c + Vector2(0, 9), Color("#38bdf8"), 2.8, true)
				draw_circle(c + Vector2(0, -3), 2.6, Color("#fde047"))
				draw_arc(c + Vector2(0, -3), 5.8, -PI * 0.8, -PI * 0.2, 10, Color("#7dd3fc"), 2.0, true)
				draw_arc(c + Vector2(0, -3), 9.0, -PI * 0.85, -PI * 0.15, 12, Color("#bae6fd"), 2.0, true)
			"spinner":
				# 旋转工艺：晶蓝玻璃三叶涡轮
				for si in range(3):
					var ang: float = float(si) * TAU / 3.0 - PI * 0.5
					var tip: Vector2 = c + Vector2(cos(ang), sin(ang)) * 9.0
					var side: Vector2 = c + Vector2(cos(ang + 0.55), sin(ang + 0.55)) * 5.0
					draw_colored_polygon(PackedVector2Array([c, tip, side]), Color("#67e8f9"))
				draw_circle(c, 2.8, Color("#ecfeff"))
			"subroutine":
				# 子程序：青色代码括号+金能芯
				draw_polyline(PackedVector2Array([c + Vector2(-4, -8), c + Vector2(-9, 0), c + Vector2(-4, 8)]), Color("#22d3ee"), 2.4, true)
				draw_polyline(PackedVector2Array([c + Vector2(4, -8), c + Vector2(9, 0), c + Vector2(4, 8)]), Color("#22d3ee"), 2.4, true)
				draw_circle(c, 3.4, Color("#fde047"))
			"trash_to_treasure":
				# 化废为宝：翠金回收三角
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -9), c + Vector2(9, 7), c + Vector2(-9, 7)]), Color("#10b981"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -4), c + Vector2(4.5, 4), c + Vector2(-4.5, 4)]), Color("#fde047"))
			"smokestack":
				# 烟囱：铁灰双烟管+赤橙火花
				draw_rect(Rect2(c + Vector2(-7, -2), Vector2(5, 11)), Color("#64748b"), true)
				draw_rect(Rect2(c + Vector2(2, 0), Vector2(5, 9)), Color("#94a3b8"), true)
				draw_circle(c + Vector2(-4, -6), 3.2, Color("#fb923c"))
				draw_circle(c + Vector2(3, -5), 2.8, Color("#fde047"))
			"next_power_free":
				# 人工合成：亮蓝菱核+电金十字
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(8, 0), c + Vector2(0, 10), c + Vector2(-8, 0)]), Color("#38bdf8"))
				draw_line(c + Vector2(-4, 0), c + Vector2(4, 0), Color("#fef08a"), 2.2, true)
				draw_line(c + Vector2(0, -4), c + Vector2(0, 4), Color("#fef08a"), 2.2, true)
			"vigor":
				# 活力：炽橙金焰拳芒
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(5, -3), c + Vector2(10, -2), c + Vector2(5, 3),
					c + Vector2(7, 10), c + Vector2(0, 6), c + Vector2(-7, 10), c + Vector2(-5, 3),
					c + Vector2(-10, -2), c + Vector2(-5, -3)
				]), Color("#f97316"))
				draw_circle(c, 3.6, Color("#fef08a"))
			"reflect":
				# 倒映：银青菱形镜盾+反光斜线
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(8, 0), c + Vector2(0, 10), c + Vector2(-8, 0)]), Color("#94a3b8"))
				draw_line(c + Vector2(-4, 2), c + Vector2(3, -5), Color("#ecfeff"), 2.4, true)
				draw_line(c + Vector2(-1, 5), c + Vector2(5, -1), Color("#38bdf8"), 2.0, true)
			# === 储君（Regent）专属透明矢量图标 ===
			"arsenal":
				# 武器库：鎏金双刃交叉剑徽
				draw_line(c + Vector2(-8, -8), c + Vector2(8, 8), Color("#fbbf24"), 3.0, true)
				draw_line(c + Vector2(8, -8), c + Vector2(-8, 8), Color("#f59e0b"), 3.0, true)
				draw_circle(c, 3.0, Color("#fef9c3"))
			"black_hole":
				# 黑洞：深紫暗核+金橙吸积环
				draw_arc(c, 8.6, 0.0, TAU, 22, Color("#a855f7"), 2.6, true)
				draw_arc(c, 6.0, -0.4, PI + 0.4, 16, Color("#fb923c"), 2.2, true)
				draw_circle(c, 4.4, Color("#0f172a"))
			"child_of_stars":
				# 群星之子：星蓝护盾内嵌亮金星
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(8, -5), c + Vector2(6, 5), c + Vector2(0, 10), c + Vector2(-6, 5), c + Vector2(-8, -5)
				]), Color("#6366f1"))
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -5), c + Vector2(2, -1), c + Vector2(5, 0), c + Vector2(2, 1),
					c + Vector2(0, 5), c + Vector2(-2, 1), c + Vector2(-5, 0), c + Vector2(-2, -1)
				]), Color("#fde047"))
			"conqueror_double":
				# 征服者：炽金王冠双剑芒
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-9, 6), c + Vector2(-8, -5), c + Vector2(-3, 0), c + Vector2(0, -8),
					c + Vector2(3, 0), c + Vector2(8, -5), c + Vector2(9, 6)
				]), Color("#f59e0b"))
				draw_line(c + Vector2(-7, 8), c + Vector2(7, 8), Color("#fef08a"), 2.2, true)
			"furnace":
				# 熔炉：铁砧+炽红锻火
				draw_colored_polygon(PackedVector2Array([c + Vector2(-9, 1), c + Vector2(9, 1), c + Vector2(6, 9), c + Vector2(-6, 9)]), Color("#64748b"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(6, 0), c + Vector2(-6, 0)]), Color("#f97316"))
				draw_circle(c + Vector2(0, -3), 2.4, Color("#fde047"))
			"genesis", "next_turn_stars":
				# 创世纪/下回合星星：耀金太阳星环+射线
				draw_circle(c, 5.4, Color("#facc15"))
				for gi in range(6):
					var ga: float = float(gi) * TAU / 6.0
					draw_line(c + Vector2(cos(ga), sin(ga)) * 6.5, c + Vector2(cos(ga), sin(ga)) * 9.8, Color("#fef08a"), 2.0, true)
			"monarchs_gaze":
				# 王之凝视：皇金威严之眼
				draw_colored_polygon(PackedVector2Array([c + Vector2(-10, 0), c + Vector2(0, -6.5), c + Vector2(10, 0), c + Vector2(0, 6.5)]), Color("#fbbf24"))
				draw_circle(c, 3.6, Color("#7c2d12"))
				draw_circle(c, 1.5, Color("#fef9c3"))
			"monologue":
				# 独白：金白声波面具
				draw_circle(c, 7.6, Color("#eab308"))
				draw_circle(c + Vector2(-2.6, -1.5), 1.6, Color("#1e293b"))
				draw_circle(c + Vector2(2.6, -1.5), 1.6, Color("#1e293b"))
				draw_arc(c + Vector2(0, 2.5), 3.0, 0.2, PI - 0.2, 10, Color("#fef9c3"), 1.8, true)
			"orbit":
				# 环绕轨道：行星+倾斜椭圆卫星轨
				draw_arc(c, 8.5, 0.0, TAU, 20, Color("#38bdf8"), 2.0, true)
				draw_circle(c, 4.0, Color("#f59e0b"))
				draw_circle(c + Vector2(7.0, -4.5), 2.4, Color("#fef08a"))
			"pale_blue_dot":
				# 暗淡蓝点：浩瀚深蓝圈+微小湛蓝地球点
				draw_arc(c, 8.6, 0.0, TAU, 20, Color("#1d4ed8"), 2.0, true)
				draw_circle(c, 4.2, Color("#38bdf8"))
				draw_circle(c + Vector2(-1.2, -1.2), 1.4, Color("#ecfeff"))
			"parry":
				# 招架：金刃斜劈银蓝盾
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -9), c + Vector2(7, -4), c + Vector2(5, 6), c + Vector2(0, 10), c + Vector2(-5, 6), c + Vector2(-7, -4)
				]), Color("#38bdf8"))
				draw_line(c + Vector2(-8, 7), c + Vector2(8, -7), Color("#fde047"), 2.8, true)
			"pillar_of_creation":
				# 创世之柱：星云双光柱
				draw_rect(Rect2(c + Vector2(-7, -8), Vector2(5, 17)), Color("#818cf8"), true)
				draw_rect(Rect2(c + Vector2(2, -10), Vector2(5, 19)), Color("#c084fc"), true)
				draw_circle(c + Vector2(4.5, -6), 2.2, Color("#fef08a"))
			"royalties":
				# 王国资产：三枚叠放闪耀金币
				draw_circle(c + Vector2(-3, 3), 5.2, Color("#d97706"))
				draw_circle(c + Vector2(2, -1), 5.4, Color("#facc15"))
				draw_circle(c + Vector2(2, -1), 2.4, Color("#fef9c3"))
			"seeking_edge":
				# 追踪之刃：三道扇形鎏金剑气
				draw_line(c + Vector2(-8, 6), c + Vector2(-2, -8), Color("#fbbf24"), 2.4, true)
				draw_line(c + Vector2(0, 8), c + Vector2(0, -10), Color("#fef08a"), 2.6, true)
				draw_line(c + Vector2(8, 6), c + Vector2(2, -8), Color("#f59e0b"), 2.4, true)
			"spectrum_shift":
				# 光谱偏移：三棱镜折射红金青三束彩虹光
				draw_colored_polygon(PackedVector2Array([c + Vector2(-2, -8), c + Vector2(5, 7), c + Vector2(-9, 7)]), Color("#e2e8f0"))
				draw_line(c + Vector2(2, -2), c + Vector2(10, -7), Color("#f43f5e"), 2.0, true)
				draw_line(c + Vector2(3, 1), c + Vector2(10, 0), Color("#facc15"), 2.0, true)
				draw_line(c + Vector2(4, 4), c + Vector2(10, 7), Color("#38bdf8"), 2.0, true)
			"sword_sage":
				# 剑圣：圣金长剑+光轮
				draw_arc(c, 8.2, 0.0, TAU, 20, Color("#f59e0b"), 2.0, true)
				draw_line(c + Vector2(0, -10), c + Vector2(0, 9), Color("#fef08a"), 3.0, true)
				draw_line(c + Vector2(-5, 3), c + Vector2(5, 3), Color("#fbbf24"), 2.4, true)
			"the_sealed_throne":
				# 封印王座：皇紫高背王座+金星顶
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-7, -8), c + Vector2(7, -8), c + Vector2(6, 9), c + Vector2(-6, 9)
				]), Color("#7e22ce"))
				draw_rect(Rect2(c + Vector2(-9, 2), Vector2(18, 4)), Color("#f59e0b"), true)
				draw_circle(c + Vector2(0, -4), 2.8, Color("#fde047"))
			"tyranny":
				# 暴政：猩红尖刺铁冠
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-9, 7), c + Vector2(-8, -6), c + Vector2(-3, 0), c + Vector2(0, -9),
					c + Vector2(3, 0), c + Vector2(8, -6), c + Vector2(9, 7)
				]), Color("#dc2626"))
				draw_circle(c + Vector2(0, 3), 2.2, Color("#fde047"))
			"void_form":
				# 虚空形态：深邃紫黑星环+苍白内核
				draw_circle(c, 9.0, Color("#3b0764"))
				draw_arc(c, 7.6, 0.0, TAU, 20, Color("#c084fc"), 2.4, true)
				draw_circle(c, 3.2, Color("#e9d5ff"))
			# === 亡灵契约师（Necrobinder）专属透明矢量图标 ===
			"doom":
				# 灾厄：幽紫骷髅沙漏判死印
				draw_circle(c + Vector2(0, -2), 6.8, Color("#9333ea"))
				draw_rect(Rect2(c + Vector2(-4, 3), Vector2(8, 5)), Color("#7e22ce"), true)
				draw_circle(c + Vector2(-2.5, -2.5), 1.8, Color("#fef08a"))
				draw_circle(c + Vector2(2.5, -2.5), 1.8, Color("#fef08a"))
			"calcify":
				# 钙化：骨白尖锐骨爪强化纹
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, 8), c + Vector2(-5, -8), c + Vector2(-1, 6)]), Color("#f1f5f9"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-2, 8), c + Vector2(0, -10), c + Vector2(3, 6)]), Color("#ffffff"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(3, 8), c + Vector2(6, -7), c + Vector2(8, 7)]), Color("#cbd5e1"))
			"borrowed_time_cost":
				# 预借时间：紫红裂痕倒转钟面
				draw_arc(c, 8.4, 0.0, TAU, 20, Color("#f43f5e"), 2.4, true)
				draw_line(c, c + Vector2(0, -5), Color("#fecdd3"), 2.0, true)
				draw_line(c, c + Vector2(-4, 3), Color("#c084fc"), 2.0, true)
			"call_of_the_void":
				# 虚空之唤：紫青召唤拱门+灵火
				draw_arc(c + Vector2(0, 2), 7.5, PI, TAU, 16, Color("#a855f7"), 3.0, true)
				draw_line(c + Vector2(-7.5, 2), c + Vector2(-7.5, 9), Color("#a855f7"), 2.8, true)
				draw_line(c + Vector2(7.5, 2), c + Vector2(7.5, 9), Color("#a855f7"), 2.8, true)
				draw_circle(c + Vector2(0, 3), 3.0, Color("#2dd4bf"))
			"countdown":
				# 倒数计时：幽绿紫倒数钟盘
				draw_circle(c, 8.2, Color("#4c1d95"))
				draw_arc(c, 8.2, -PI * 0.5, PI * 0.7, 16, Color("#34d399"), 2.6, true)
				draw_line(c, c + Vector2(4, -3), Color("#fde047"), 2.0, true)
			"danse_macabre":
				# 死亡之舞：苍骨紫绸护盾
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(8, -4), c + Vector2(6, 6), c + Vector2(0, 10), c + Vector2(-6, 6), c + Vector2(-8, -4)
				]), Color("#7e22ce"))
				draw_circle(c, 3.6, Color("#f1f5f9"))
			"debilitate":
				# 摧残：猩紫双碎裂重压印
				draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -8), c + Vector2(9, -8), c + Vector2(0, 1)]), Color("#e11d48"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-9, 1), c + Vector2(9, 1), c + Vector2(0, 10)]), Color("#a855f7"))
			"demesne":
				# 领域：幽碧六角冥界法阵
				draw_arc(c, 8.6, 0.0, TAU, 6, Color("#10b981"), 2.4, true)
				draw_circle(c, 3.4, Color("#a7f3d0"))
			"devour_life":
				# 吞噬生命：翠紫骨手托灵魂
				draw_circle(c + Vector2(0, -3), 4.6, Color("#34d399"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, 2), c + Vector2(-3, 9), c + Vector2(3, 9), c + Vector2(7, 2), c + Vector2(0, 5)]), Color("#e2e8f0"))
			"forbidden_grimoire":
				# 禁忌魔典：深紫金扣古魔书
				draw_rect(Rect2(c + Vector2(-7, -8), Vector2(14, 17)), Color("#6b21a8"), true)
				draw_line(c + Vector2(-4, -8), c + Vector2(-4, 9), Color("#fde047"), 2.0, true)
				draw_circle(c + Vector2(2, 0), 2.5, Color("#34d399"))
			"haunt":
				# 纠缠：双团幽青鬼火环绕
				draw_circle(c + Vector2(-4, -2), 4.2, Color("#2dd4bf"))
				draw_circle(c + Vector2(4, 3), 4.2, Color("#a855f7"))
				draw_circle(c + Vector2(-4, -2), 1.6, Color("#ecfeff"))
			"lethality":
				# 致死性：血紫十字斩刃准星
				draw_arc(c, 7.6, 0.0, TAU, 18, Color("#e11d48"), 2.2, true)
				draw_line(c + Vector2(-9, 0), c + Vector2(9, 0), Color("#fda4af"), 2.0, true)
				draw_line(c + Vector2(0, -9), c + Vector2(0, 9), Color("#fda4af"), 2.0, true)
			"necro_mastery":
				# 亡灵精通：碧绿骷髅王冠
				draw_circle(c + Vector2(0, 1), 6.5, Color("#10b981"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -4), c + Vector2(-3, -9), c + Vector2(0, -5), c + Vector2(3, -9), c + Vector2(6, -4)]), Color("#fde047"))
				draw_circle(c + Vector2(-2.2, 1), 1.5, Color("#0f172a"))
				draw_circle(c + Vector2(2.2, 1), 1.5, Color("#0f172a"))
			"neurosurge":
				# 精神过载：电紫脑波激电
				draw_circle(c, 7.8, Color("#7c3aed"))
				draw_polyline(PackedVector2Array([c + Vector2(-6, 1), c + Vector2(-2, -4), c + Vector2(2, 4), c + Vector2(6, -2)]), Color("#fef08a"), 2.2, true)
			"next_ethereal_free":
				# 刺破帷幕：青白撕裂灵纱利刃
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -8), c + Vector2(7, -8), c + Vector2(5, 8), c + Vector2(-5, 8)]), Color("#6366f1"))
				draw_line(c + Vector2(-8, 8), c + Vector2(8, -8), Color("#67e8f9"), 3.0, true)
			"oblivion":
				# 湮灭：深黑紫坍缩六芒星
				draw_circle(c, 8.2, Color("#1e1b4b"))
				draw_arc(c, 8.2, 0.0, TAU, 18, Color("#c026d3"), 2.4, true)
				draw_line(c + Vector2(-6, -6), c + Vector2(6, 6), Color("#e879f9"), 2.0, true)
				draw_line(c + Vector2(6, -6), c + Vector2(-6, 6), Color("#e879f9"), 2.0, true)
			"pagestorm":
				# 书页风暴：青紫飞舞灵页
				draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -5), c + Vector2(0, -9), c + Vector2(3, 1), c + Vector2(-5, 5)]), Color("#a78bfa"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-2, -1), c + Vector2(7, -4), c + Vector2(9, 6), c + Vector2(0, 9)]), Color("#5eead4"))
			"reaper_form":
				# 死神形态：死神寒光弯月镰刀
				draw_line(c + Vector2(-6, 9), c + Vector2(5, -7), Color("#94a3b8"), 2.6, true)
				draw_arc(c + Vector2(0, -2), 7.8, -PI * 0.85, -PI * 0.05, 14, Color("#c084fc"), 3.2, true)
			"sentry_mode":
				# 哨卫模式：幽绿全视侦测之眼
				draw_colored_polygon(PackedVector2Array([c + Vector2(-10, 0), c + Vector2(0, -7), c + Vector2(10, 0), c + Vector2(0, 7)]), Color("#10b981"))
				draw_circle(c, 3.4, Color("#0f172a"))
				draw_circle(c, 1.5, Color("#a7f3d0"))
			"shroud":
				# 厄运之衣：暗青紫护体斗篷
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(8, 8), c + Vector2(0, 5), c + Vector2(-8, 8)]), Color("#6d28d9"))
				draw_circle(c + Vector2(0, -4), 2.5, Color("#5eead4"))
			"sic_em":
				# 紧追不放：骨白上下交错獠牙
				draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -7), c + Vector2(-4, 0), c + Vector2(0, -7), c + Vector2(4, 0), c + Vector2(8, -7)]), Color("#f8fafc"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-8, 7), c + Vector2(-4, 0), c + Vector2(0, 7), c + Vector2(4, 0), c + Vector2(8, 7)]), Color("#cbd5e1"))
			"sleight_of_flesh":
				# 血肉戏法：猩紫爆裂符印
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(8, -2), c + Vector2(5, 9), c + Vector2(-5, 9), c + Vector2(-8, -2)]), Color("#be123c"))
				draw_circle(c, 3.2, Color("#f0abfc"))
			"spirit_of_ash":
				# 灰烬之灵：银青灵灰护罩
				draw_circle(c, 7.6, Color("#94a3b8"))
				draw_arc(c, 8.6, 0.0, TAU, 18, Color("#5eead4"), 2.0, true)
				draw_circle(c + Vector2(0, -1), 2.6, Color("#f8fafc"))
			# === 联机合作专属与临时降力矢量图标 ===
			"coop_concoct":
				# 涂毒调配：翠紫炼金毒瓶
				draw_circle(c + Vector2(0, 2), 6.8, Color("#22c55e"))
				draw_rect(Rect2(c + Vector2(-3, -9), Vector2(6, 5)), Color("#c084fc"), true)
				draw_circle(c + Vector2(-2, 2), 2.0, Color("#ecfccb"))
			"coop_hibernate":
				# 冬眠：冰蓝双层群体雪花盾
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(8, -4), c + Vector2(6, 6), c + Vector2(0, 10), c + Vector2(-6, 6), c + Vector2(-8, -4)]), Color("#0284c7"))
				draw_line(c + Vector2(-5, 0), c + Vector2(5, 0), Color("#e0f2fe"), 2.0, true)
				draw_line(c + Vector2(0, -5), c + Vector2(0, 5), Color("#e0f2fe"), 2.0, true)
			"coop_sneaky":
				# 暗影掩护：暗青协防影盾
				draw_colored_polygon(PackedVector2Array([c + Vector2(-2, -9), c + Vector2(7, -3), c + Vector2(5, 7), c + Vector2(-2, 10), c + Vector2(-8, 4), c + Vector2(-8, -5)]), Color("#0f766e"))
				draw_circle(c, 3.0, Color("#5eead4"))
			"coop_soulbound":
				# 灵魂绑定：幽青双环相连锁链
				draw_arc(c + Vector2(-3.5, 0), 4.8, 0.0, TAU, 16, Color("#2dd4bf"), 2.4, true)
				draw_arc(c + Vector2(3.5, 0), 4.8, 0.0, TAU, 16, Color("#a855f7"), 2.4, true)
			"coop_tank":
				# 坦克：鎏金重型嘲讽塔盾
				draw_rect(Rect2(c + Vector2(-7, -9), Vector2(14, 15)), Color("#f59e0b"), true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, 6), c + Vector2(7, 6), c + Vector2(0, 11)]), Color("#d97706"))
				draw_line(c + Vector2(0, -6), c + Vector2(0, 6), Color("#fef9c3"), 2.4, true)
			"draw_card_next_turn":
				# 谋划：青蓝双牌卷轴
				draw_rect(Rect2(c + Vector2(-7, -6), Vector2(9, 13)), Color("#0284c7"), true)
				draw_rect(Rect2(c + Vector2(-2, -8), Vector2(9, 13)), Color("#38bdf8"), true)
			"temp_strength_down":
				# 临时降力：猩红向下断力箭头
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, 10), c + Vector2(8, 0), c + Vector2(3.5, 0),
					c + Vector2(3.5, -9), c + Vector2(-3.5, -9), c + Vector2(-3.5, 0), c + Vector2(-8, 0)
				]), Color("#f87171"))
				draw_line(c + Vector2(-6, -4), c + Vector2(6, 4), Color("#fecaca"), 1.8, false)
			"debt":
				# 透支债务：暗红金锁链负能印记
				draw_circle(c, 8.2, Color("#991b1b"))
				draw_arc(c + Vector2(-3.5, 0), 4.2, 0.0, TAU, 14, Color("#fca5a5"), 2.2, false)
				draw_arc(c + Vector2(3.5, 0), 4.2, 0.0, TAU, 14, Color("#fbbf24"), 2.2, false)
				draw_line(c + Vector2(-5, 5), c + Vector2(5, -5), Color("#fef08a"), 2.0, false)
			"next_card_double":
				# 双发回响：青金双菱重叠星芒
				draw_colored_polygon(PackedVector2Array([c + Vector2(-3, -9), c + Vector2(4, -2), c + Vector2(-3, 5), c + Vector2(-10, -2)]), Color("#38bdf8"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(3, -5), c + Vector2(10, 2), c + Vector2(3, 9), c + Vector2(-4, 2)]), Color("#fde047"))
			"confused":
				# 混乱（异蛇之眼）：紫绿异蛇竖瞳旋涡
				draw_colored_polygon(PackedVector2Array([c + Vector2(-10, 0), c + Vector2(0, -7.5), c + Vector2(10, 0), c + Vector2(0, 7.5)]), Color("#a855f7"))
				draw_circle(c, 4.8, Color("#fde047"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -4.6), c + Vector2(1.8, 0), c + Vector2(0, 4.6), c + Vector2(-1.8, 0)]), Color("#0f172a"))
				draw_arc(c, 9.2, 0.2, PI * 0.85, 10, Color("#4ade80"), 1.8, false)
				draw_arc(c, 9.2, PI + 0.2, PI * 1.85, 10, Color("#4ade80"), 1.8, false)
			"delayed_count", "time_compound", "delayed_echo", "time_loop":
				# 时砂沙漏与金色时针
				var hg_col: Color = Color("#38bdf8") if status_id == "delayed_count" else Color("#fde047")
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -9), c + Vector2(7, -9), c + Vector2(0, 0)]), hg_col)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, 0), c + Vector2(7, 9), c + Vector2(-7, 9)]), Color("#0284c7") if status_id == "delayed_count" else Color("#f59e0b"))
				draw_line(c + Vector2(-8, -9), c + Vector2(8, -9), Color("#fef9c3"), 2.0, false)
				draw_line(c + Vector2(-8, 9), c + Vector2(8, 9), Color("#fef9c3"), 2.0, false)
			"stagger_shield", "time_buffer":
				# 缓释流光缓冲盾
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(8, -5), c + Vector2(6, 5), c + Vector2(0, 10), c + Vector2(-6, 5), c + Vector2(-8, -5)]), Color("#0ea5e9"))
				draw_arc(c, 5.2, 0.0, PI * 1.5, 12, Color("#fef08a"), 2.2, false)
			"deferred_dmg":
				# 时滞血债沙漏裂痕
				draw_circle(c, 8.2, Color("#881337"))
				draw_arc(c, 8.2, 0.0, TAU, 14, Color("#fb7185"), 2.0, false)
				draw_line(c + Vector2(0, -5), c + Vector2(0, 1), Color("#fef08a"), 2.2, false)
				draw_line(c + Vector2(0, 1), c + Vector2(4, 4), Color("#fef08a"), 2.2, false)
			"stasis":
				# 凝滞冰蓝停摆钟盘
				draw_circle(c, 8.2, Color("#1e3a8a"))
				draw_arc(c, 8.2, 0.0, TAU, 14, Color("#7dd3fc"), 2.2, false)
				draw_rect(Rect2(c + Vector2(-3.5, -4), Vector2(2.4, 8)), Color("#e0f2fe"), true)
				draw_rect(Rect2(c + Vector2(1.1, -4), Vector2(2.4, 8)), Color("#e0f2fe"), true)
			"resonance", "aftershock", "resonance_amp", "kinetic_recycle":
				# 共振琥珀声波震环
				var r_col: Color = Color("#fb923c") if status_id == "resonance" else Color("#facc15")
				draw_circle(c, 3.6, r_col)
				draw_arc(c, 6.6, -PI * 0.4, PI * 0.4, 10, r_col, 2.0, false)
				draw_arc(c, 6.6, PI * 0.6, PI * 1.4, 10, r_col, 2.0, false)
				draw_arc(c, 9.5, -PI * 0.35, PI * 0.35, 10, Color("#fed7aa"), 1.8, false)
				draw_arc(c, 9.5, PI * 0.65, PI * 1.35, 10, Color("#fed7aa"), 1.8, false)
			"magnetized":
				# 磁极红蓝 U 型磁铁
				draw_arc(c + Vector2(0, 1), 6.5, 0.0, PI, 12, Color("#cbd5e1"), 3.2, false)
				draw_rect(Rect2(c + Vector2(-8.1, -7), Vector2(3.4, 8)), Color("#ef4444"), true)
				draw_rect(Rect2(c + Vector2(4.7, -7), Vector2(3.4, 8)), Color("#3b82f6"), true)
			"trick_bomb", "trick_amp":
				# 诡牌紫金魔术扑克炸弹
				draw_rect(Rect2(c + Vector2(-6.5, -9), Vector2(13, 18)), Color("#a855f7"), true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(4.5, 0), c + Vector2(0, 5), c + Vector2(-4.5, 0)]), Color("#fde047"))
			"burn_mark", "meltdown_amp":
				# 炼金赤焰火印
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(7, 0), c + Vector2(5, 8), c + Vector2(0, 10), c + Vector2(-5, 8), c + Vector2(-7, 0)]), Color("#f97316"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -4), c + Vector2(3.5, 2), c + Vector2(0, 7), c + Vector2(-3.5, 2)]), Color("#fef08a"))
			"frost_mark":
				# 炼金冰晶霜印
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(7, -3), c + Vector2(7, 3), c + Vector2(0, 10), c + Vector2(-7, 3), c + Vector2(-7, -3)]), Color("#38bdf8"))
				draw_line(c + Vector2(-5, 0), c + Vector2(5, 0), Color("#ffffff"), 2.0, false)
				draw_line(c + Vector2(0, -5), c + Vector2(0, 5), Color("#ffffff"), 2.0, false)
			"aim":
				# 瞄准橙金十字靶心
				draw_arc(c, 8.2, 0.0, TAU, 16, Color("#f97316"), 2.2, false)
				draw_circle(c, 2.8, Color("#fde047"))
				draw_line(c + Vector2(-10, 0), c + Vector2(-5, 0), Color("#fef08a"), 2.0, false)
				draw_line(c + Vector2(5, 0), c + Vector2(10, 0), Color("#fef08a"), 2.0, false)
				draw_line(c + Vector2(0, -10), c + Vector2(0, -5), Color("#fef08a"), 2.0, false)
				draw_line(c + Vector2(0, 5), c + Vector2(0, 10), Color("#fef08a"), 2.0, false)
			"arrows_available", "quiver_max", "impaled_arrows":
				# 箭矢与穿刺羽箭矢量徽标
				var arr_c: Color = Color("#fb7185") if status_id == "impaled_arrows" else (Color("#fbbf24") if status_id == "quiver_max" else Color("#38bdf8"))
				draw_line(c + Vector2(-7, 7), c + Vector2(7, -7), arr_c, 2.8, false)
				draw_colored_polygon(PackedVector2Array([c + Vector2(9, -9), c + Vector2(2, -7), c + Vector2(7, -2)]), Color("#fef08a"))
				draw_line(c + Vector2(-9, 5), c + Vector2(-5, 9), Color("#e2e8f0"), 2.2, false)
			"melody_wah", "melody_cho", "melody_ki", "joyful_echo":
				# 三色音符与欢愉回响
				var m_col: Color = Color("#f43f5e") if status_id == "melody_wah" else (Color("#38bdf8") if status_id == "melody_cho" else (Color("#facc15") if status_id == "melody_ki" else Color("#ec4899")))
				draw_circle(c + Vector2(-3, 5), 4.2, m_col)
				draw_line(c + Vector2(1, 5), c + Vector2(1, -8), m_col, 2.6, false)
				draw_colored_polygon(PackedVector2Array([c + Vector2(1, -8), c + Vector2(8, -5), c + Vector2(8, -1), c + Vector2(1, -4)]), Color("#fef08a"))
			"mythic_form":
				# 神话塔罗黄金星牌
				draw_rect(Rect2(c + Vector2(-6.5, -9), Vector2(13, 18)), Color("#eab308"), true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(4, 0), c + Vector2(0, 5), c + Vector2(-4, 0)]), Color("#7c2d12"))
			"sacrifice_rite", "blood_altar", "dark_chant":
				# 邪教猩红祭杯与血坛
				var cult_c: Color = Color("#dc2626") if status_id != "dark_chant" else Color("#9333ea")
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -7), c + Vector2(7, -7), c + Vector2(3, 1), c + Vector2(-3, 1)]), cult_c)
				draw_rect(Rect2(c + Vector2(-1.8, 1), Vector2(3.6, 6)), Color("#fca5a5"), true)
				draw_line(c + Vector2(-6, 8), c + Vector2(6, 8), Color("#fde047"), 2.4, false)
				draw_circle(c + Vector2(0, -9), 2.4, Color("#fde047"))
			"feather_storm":
				# 三色灵羽
				draw_colored_polygon(PackedVector2Array([c + Vector2(-7, 8), c + Vector2(-1, -8), c + Vector2(6, -9), c + Vector2(2, 6)]), Color("#8b5cf6"))
				draw_line(c + Vector2(-7, 8), c + Vector2(5, -7), Color("#fde047"), 2.0, false)
			"oil":
				# 黑金高粘石油滴
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(7, 1), c + Vector2(5, 8), c + Vector2(0, 10), c + Vector2(-5, 8), c + Vector2(-7, 1)]), Color("#854d0e"))
				draw_circle(c + Vector2(-2, 3), 2.6, Color("#facc15"))
			"assembly_line", "overcharge_core", "auto_turret_mod":
				# 工程师机械金蓝齿轮核芯
				var eng_c: Color = Color("#d97706") if status_id == "assembly_line" else (Color("#0284c7") if status_id == "overcharge_core" else Color("#ef4444"))
				draw_arc(c, 7.8, 0.0, TAU, 8, eng_c, 3.2, false)
				draw_circle(c, 3.4, Color("#fef08a"))
			"elem_ignis", "elem_terra", "elem_aqua", "elemental_furnace":
				# 符文铁匠火/地/水三元素晶石
				var el_c: Color = Color("#ef4444") if status_id == "elem_ignis" else (Color("#84cc16") if status_id == "elem_terra" else (Color("#06b6d4") if status_id == "elem_aqua" else Color("#f59e0b")))
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(8, 0), c + Vector2(0, 10), c + Vector2(-8, 0)]), el_c)
				draw_circle(c, 3.0, Color("#ffffff"))
			"potency", "active_runes", "master_anvil":
				# 铁匠锻锤与发光符文石碑
				var rs_c: Color = Color("#f59e0b") if status_id != "active_runes" else Color("#38bdf8")
				draw_rect(Rect2(c + Vector2(-7, -7), Vector2(14, 7)), rs_c, true)
				draw_rect(Rect2(c + Vector2(-2, 0), Vector2(4, 9)), Color("#cbd5e1"), true)
				draw_line(c + Vector2(-4, -3.5), c + Vector2(4, -3.5), Color("#fef9c3"), 2.0, false)
			"combat_gold", "house_edge", "loaded_dice", "active_contracts":
				# 赌徒金筹码与紫金契约卷轴
				if status_id == "active_contracts":
					draw_rect(Rect2(c + Vector2(-6.5, -8.5), Vector2(13, 17)), Color("#a855f7"), true)
					draw_line(c + Vector2(-4, -3), c + Vector2(4, -3), Color("#fef08a"), 2.0, false)
					draw_line(c + Vector2(-4, 2), c + Vector2(4, 2), Color("#fef08a"), 2.0, false)
				else:
					draw_circle(c, 8.4, Color("#eab308"))
					draw_arc(c, 6.2, 0.0, TAU, 12, Color("#7c2d12"), 1.8, false)
					draw_circle(c, 2.6, Color("#fef9c3"))
			"know_fate", "prophecy", "astral_stance", "divine_scale":
				# 先知全视星眸与神之天平
				var pr_col: Color = Color("#818cf8") if status_id != "divine_scale" else Color("#facc15")
				draw_colored_polygon(PackedVector2Array([c + Vector2(-10, 0), c + Vector2(0, -7), c + Vector2(10, 0), c + Vector2(0, 7)]), pr_col)
				draw_circle(c, 3.2, Color("#1e1b4b"))
				draw_circle(c, 1.4, Color("#fef08a"))
			"crust", "tectonic_plate", "tremor", "seismic_core":
				# 地壳岩层与地震裂波
				var geo_c: Color = Color("#ea580c") if status_id in ["tremor", "seismic_core"] else Color("#a8a29e")
				draw_colored_polygon(PackedVector2Array([c + Vector2(-9, 7), c + Vector2(-5, -6), c + Vector2(0, -9), c + Vector2(6, -5), c + Vector2(9, 7)]), geo_c)
				draw_polyline(PackedVector2Array([c + Vector2(-2, -7), c + Vector2(2, 0), c + Vector2(-1, 6)]), Color("#fde047"), 2.0, false)
			"sword_mark", "deep_scar", "scar_resonance":
				# 寒青十字破绽剑痕与裂隙星芒
				var sm_c: Color = Color("#22d3ee") if status_id == "sword_mark" else (Color("#f43f5e") if status_id == "deep_scar" else Color("#5eead4"))
				draw_line(c + Vector2(-8, -8), c + Vector2(8, 8), sm_c, 3.0, false)
				draw_line(c + Vector2(8, -8), c + Vector2(-8, 8), sm_c, 2.6, false)
				draw_line(c + Vector2(-5, -5), c + Vector2(5, 5), Color("#ffffff"), 1.4, false)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -4), c + Vector2(4, 0), c + Vector2(0, 4), c + Vector2(-4, 0)]), Color("#fef08a"))
			"sword_qi_surge", "sword_seeker", "sword_chase_bonus":
				# 青金破空双飞剑徽记
				var sq_c: Color = Color("#2dd4bf") if status_id != "sword_chase_bonus" else Color("#fbbf24")
				draw_colored_polygon(PackedVector2Array([c + Vector2(-8, 5), c + Vector2(3, -8), c + Vector2(8, -9), c + Vector2(5, -4), c + Vector2(-5, 8)]), sq_c)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-2, 9), c + Vector2(7, -1), c + Vector2(10, -2), c + Vector2(8, 2), c + Vector2(0, 10)]), Color("#99f6e4"))
				draw_line(c + Vector2(-9, 3), c + Vector2(-3, 9), Color("#eab308"), 2.2, false)
			"hidden_edge", "swordbox_resonance", "boundless_sword_domain", "unbroken_sheath":
				# 青铜剑匣与护体剑罡法环
				draw_rect(Rect2(c + Vector2(-5.5, -8.5), Vector2(11, 17)), Color("#134e4a"), true)
				draw_rect(Rect2(c + Vector2(-5.5, -8.5), Vector2(11, 17)), Color("#d97706"), false, 1.8)
				draw_line(c + Vector2(0, -10.5), c + Vector2(0, -6.5), Color("#fde047"), 2.6, false)
				draw_arc(c, 9.6, -PI * 0.75, PI * 0.75, 14, Color("#2dd4bf"), 1.8, false)
			"half_vigor_retain", "immortal_sword_intent":
				# 琥珀居合剑心金辉
				draw_arc(c, 8.6, 0.0, TAU, 16, Color("#f59e0b"), 2.0, false)
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(3.5, 2), c + Vector2(0, 9), c + Vector2(-3.5, 2)]), Color("#fef08a"))
				draw_line(c + Vector2(-5, 3), c + Vector2(5, 3), Color("#d97706"), 2.2, false)
			"shatter_storm", "furnace_sword_heart":
				# 赤金碎剑残片与名剑铸炉
				var sh_c: Color = Color("#fb923c") if status_id == "shatter_storm" else Color("#f59e0b")
				draw_colored_polygon(PackedVector2Array([c + Vector2(-8, 6), c + Vector2(-2, -3), c + Vector2(2, 1), c + Vector2(-4, 9)]), sh_c)
				draw_colored_polygon(PackedVector2Array([c + Vector2(1, -4), c + Vector2(8, -9), c + Vector2(6, -1)]), Color("#fef08a"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(3, 2), c + Vector2(9, 0), c + Vector2(7, 7)]), Color("#f43f5e"))
			_:
				# 未来 AI 生成新能力牌默认透明金星徽记
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0, -10), c + Vector2(3, -3), c + Vector2(10, 0), c + Vector2(3, 3),
					c + Vector2(0, 10), c + Vector2(-3, 3), c + Vector2(-10, 0), c + Vector2(-3, -3)
				]), Color("#fbbf24"))
				draw_circle(c, 3.0, Color("#fef9c3"))
