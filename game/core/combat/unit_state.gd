class_name UnitState
extends RefCounted

## 战斗单位权威状态（玩家与敌人复用同一通用状态容器，支持多形态 Boss、千足虫接续休眠与 STS2 敌人与五职业全部特性）。
var id: String = ""
var name: String = ""
var is_player: bool = false
var max_hp: int = 80
var hp: int = 80
var block: int = 0
var statuses: Dictionary = {}
var status_meta: Dictionary = {}     # 动态能力元信息：status_id -> {"name": String, "desc": String}
var current_intent: Dictionary = {}
var enemy_action_index: int = 0
var portrait_path: String = ""

## 《杀戮尖塔 2》高阶怪物运行字段（零卡牌/怪物 ID 硬编码）
var is_dormant: bool = false         # 假死/等待接续复活 或 Boss 等待重生进化
var dormant_turns_left: int = 0      # 千足虫接续复活倒计时（2→1→复活）
var respawn_count: int = 0           # 多形态 Boss 已完成重生次数（0=形态1, 1=形态2, 2=形态3）
var slow_plays_this_turn: int = 0    # 缓慢(Slow)：本回合玩家已打出牌数（每张 +10% 受伤）
var multi_claw_uses: int = 0         # 递增连击次数（多次爪击：3, 4, 5...）
var nemesis_turn_count: int = 0      # 天罚(Nemesis) 回合奇偶计数
var hp_scale: float = 1.0            # 难度血量倍率（同步作用于重生/复活血量）
var attack_scale: float = 1.0        # 难度攻击倍率（与 DamageCalculator/意图预览 100% 同源）


func is_alive() -> bool:
	return hp > 0 and not is_dormant


func is_targetable() -> bool:
	return hp > 0 and not is_dormant


func is_still_in_fight() -> bool:
	## 仍在战斗中（包括存活或待复活的 Boss；千足虫单节假死若无其他存活节则在控制器里统一判胜）
	return hp > 0 or is_dormant


func get_status(status_id: String) -> int:
	return int(statuses.get(status_id, 0))


func add_status(status_id: String, delta: int) -> int:
	var new_val: int = get_status(status_id) + delta
	if status_id in [
		"vulnerable", "weak", "frail", "artifact", "metallicize", "ritual", "confused",
		"ringing", "sloth", "mind_rot", "disintegration", "sandpit",
		"plow", "slippery", "asleep", "steam_eruption", "withering_presence",
		"plating", "barricade", "corruption", "unmovable",
		"colossus", "no_draw", "next_attack_free", "next_skill_free", "next_power_free", "next_ethereal_free",
		"cruelty", "tank_vuln", "rupture",
		"slow", "reattach", "adaptable", "enrage", "painful_stabs", "nemesis",
		"intangible", "dampen", "dampen_aura", "hex", "hex_aura",
		"poison", "thorns", "blur", "next_turn_block", "next_turn_draw", "next_turn_energy",
		"next_turn_double_damage", "double_damage", "double_block_turn", "accuracy",
		"fan_of_knives", "phantom_blades", "accelerant", "well_laid_plans", "retain_hand_turn", "tracking", "strangle", "envenom",
		"bonus_card_reward",
		# Defect / Regent / Necrobinder 非负状态
		"buffer", "vigor", "reflect", "doom", "calcify", "debilitate", "lethality",
		"seeking_edge", "sword_sage", "parry", "conqueror_double", "borrowed_time_cost",
		"signal_boost", "echo_form", "void_form", "reaper_form", "necro_mastery",
		"lightning_rod", "feral", "orbit", "black_hole", "child_of_stars", "pillar_of_creation",
		"arsenal", "shroud", "sleight_of_flesh", "spirit_of_ash", "danse_macabre", "devour_life",
		"haunt", "pagestorm", "iteration", "smokestack", "trash_to_treasure", "storm", "thunder",
		"subroutine", "hailstorm", "coolant", "consuming_shadow", "loop", "spinner", "biased_cognition",
		"creative_ai", "machine_learning", "genesis", "furnace", "monarchs_gaze", "pale_blue_dot",
		"royalties", "spectrum_shift", "tyranny", "the_sealed_throne", "countdown", "demesne",
		"call_of_the_void", "neurosurge", "sentry_mode", "oblivion", "sic_em", "monologue",
		"forbidden_grimoire",
		"delayed_count", "stagger_shield", "deferred_dmg", "stasis", "resonance", "magnetized",
		"trick_bomb", "burn_mark", "frost_mark",
		"time_compound", "delayed_echo", "time_buffer", "time_loop",
		"aftershock", "resonance_amp", "kinetic_recycle", "trick_amp", "meltdown_amp",
		# Phase 18.0 愚者 + 六大经典角色 Mod 非负状态
		"aim", "quiver_max", "arrows_available", "impaled_arrows",
		"melody_wah", "melody_cho", "melody_ki", "mythic_form", "joyful_echo",
		"sacrifice_rite", "blood_altar", "feather_storm", "dark_chant",
		"oil", "assembly_line", "overcharge_core", "auto_turret_mod",
		"elem_ignis", "elem_terra", "elem_aqua", "potency", "active_runes", "master_anvil", "elemental_furnace",
		"combat_gold", "active_contracts", "house_edge", "loaded_dice",
		"know_fate", "prophecy", "astral_stance", "divine_scale",
		"crust", "tremor", "tectonic_plate", "seismic_core"
	]:
		new_val = maxi(0, new_val)
	if new_val == 0:
		statuses.erase(status_id)
	else:
		statuses[status_id] = new_val
	return new_val


func set_status(status_id: String, value: int) -> int:
	if value == 0:
		statuses.erase(status_id)
		return 0
	statuses[status_id] = value
	return value


func decrement_end_of_turn_statuses() -> Dictionary:
	var changed: Dictionary = {}

	# 易伤 / 虚弱 / 脆弱 / 无实体 / 鸣响 / 摧残 / 凝滞 / 震荡 每回合 -1
	for sid in ["vulnerable", "weak", "frail", "intangible", "ringing", "debilitate", "stasis", "tremor"]:
		if get_status(sid) > 0:
			changed[sid] = add_status(sid, -1)

	# 临时力量（如预备打击 / 独白）回合结束扣除
	var tmp_str: int = get_status("temp_strength")
	if tmp_str != 0:
		set_status("temp_strength", 0)
		changed["strength"] = add_status("strength", -tmp_str)

	# 临时敏捷（如预判）回合结束扣除
	var tmp_dex: int = get_status("temp_dexterity")
	if tmp_dex != 0:
		set_status("temp_dexterity", 0)
		changed["dexterity"] = add_status("dexterity", -tmp_dex)

	# 临时集中（如热修复 / 同步 / 超能光束）回合结束还原
	var tmp_foc: int = get_status("temp_focus")
	if tmp_foc != 0:
		set_status("temp_focus", 0)
		changed["focus"] = add_status("focus", -tmp_foc)

	# 敌人本回合失去力量（如凌虐 / 尖啸 / 下砸 / 星灭 / 弱化之触）在敌人回合结束恢复
	var tmp_down: int = get_status("enemy_temp_strength_down")
	if tmp_down != 0:
		set_status("enemy_temp_strength_down", 0)
		changed["strength"] = add_status("strength", tmp_down)

	# 玩家行动阶段结束即清空的单回合状态
	for one_turn in [
		"no_draw", "next_attack_free", "next_skill_free", "double_damage",
		"double_block_turn", "strangle", "conqueror_double", "borrowed_time_cost",
		"oblivion", "sic_em", "monologue", "retain_hand_turn", "half_vigor_retain"
	]:
		if get_status(one_turn) > 0:
			set_status(one_turn, 0)
			changed[one_turn] = 0

	return changed


func clone() -> UnitState:
	var c := UnitState.new()
	c.id = id
	c.name = name
	c.is_player = is_player
	c.max_hp = max_hp
	c.hp = hp
	c.block = block
	c.statuses = statuses.duplicate(true)
	c.status_meta = status_meta.duplicate(true)
	c.current_intent = current_intent.duplicate(true)
	c.enemy_action_index = enemy_action_index
	c.portrait_path = portrait_path
	c.is_dormant = is_dormant
	c.dormant_turns_left = dormant_turns_left
	c.respawn_count = respawn_count
	c.slow_plays_this_turn = slow_plays_this_turn
	c.multi_claw_uses = multi_claw_uses
	c.nemesis_turn_count = nemesis_turn_count
	c.hp_scale = hp_scale
	c.attack_scale = attack_scale
	return c
