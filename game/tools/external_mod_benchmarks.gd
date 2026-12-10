class_name ExternalModBenchmarks
extends RefCounted

## 《杀戮尖塔 1》与社区最知名殿堂级 Mod 角色套牌基准样本库（仅供 eval_fun_v3 跨作品横评校准使用，100% 隔离于正式游戏卡池）：
## 1. sts1_watcher      : 《杀戮尖塔 1》第 4 官方角色「观者 The Watcher」（姿态高倍爆发 / 保留 / 回能无限流，检验高强度与固化倾向）
## 2. mod_hermit        : 《Downfall 崩坠》准官方封神 Mod「隐士 The Hermit」（Dead-On 手牌位置瞄准 / 淤伤破绽 / 弹壳废牌代谢）
## 3. mod_marisa        : 《东方 ThMod》高爽感爆款 Mod「雾雨魔理沙 Marisa」（Charge-up 蓄力火花 / 0费星弹倾泻 / 极限魔炮过载）
## 4. mod_slime_complex : 《Downfall 崩坠》高复杂度 Boss Mod 代表「史莱姆/守护者复合流」（多状态涂抹+镶嵌弹窗+3~4动作长文本，检验机制臃肿惩罚）


static func get_external_role_setup(pool_key: String) -> Dictionary:
	match pool_key:
		"sts1_watcher":
			return {
				"name": "STS1·观者",
				"starter_deck": [
					"strike", "strike", "strike", "strike",
					"defend", "defend", "defend", "defend",
					"bm_w_eruption", "bm_w_vigilance"
				],
				"starter_relic": {"id": "v3_pure_water", "name": "圣水", "effects": {"first_turn_energy": 1}},
				"max_hp": 72
			}
		"mod_hermit":
			return {
				"name": "Mod·崩坠隐士",
				"starter_deck": [
					"strike", "strike", "strike", "strike",
					"defend", "defend", "defend", "defend",
					"bm_h_covet", "bm_h_snapshot"
				],
				"starter_relic": {"id": "v3_old_locket", "name": "破旧怀表", "effects": {"first_turn_extra_draw": 1, "start_block": 3}},
				"max_hp": 75
			}
		"mod_marisa":
			return {
				"name": "Mod·魔理沙",
				"starter_deck": [
					"strike", "strike", "strike", "strike",
					"defend", "defend", "defend", "defend",
					"bm_m_up_sweep", "bm_m_master_spark"
				],
				"starter_relic": {"id": "v3_mini_hakkero", "name": "迷你八卦炉", "effects": {"start_player_status": {"vigor": 4}}},
				"max_hp": 72
			}
		"mod_slime_complex":
			return {
				"name": "Mod·史莱姆守护者(复杂Mod样本)",
				"starter_deck": [
					"strike", "strike", "strike", "strike",
					"defend", "defend", "defend", "defend",
					"bm_s_split_ooze", "bm_s_gem_guard"
				],
				"starter_relic": {"id": "v3_heart_of_goo", "name": "黏液核心", "effects": {"post_combat_heal": 4, "start_block": 3}},
				"max_hp": 78
			}
	return {}


static func register_all(cdb: CardDatabase) -> void:
	var all_specs: Array[Dictionary] = []
	all_specs.append_array(_build_watcher_cards())
	all_specs.append_array(_build_hermit_cards())
	all_specs.append_array(_build_marisa_cards())
	all_specs.append_array(_build_slime_complex_cards())
	for raw in all_specs:
		var cdef: CardDefinition = CardDefinition.from_dict(raw)
		cdb._cards_by_id[cdef.id] = cdef
		if not cdb._card_order.has(cdef.id):
			cdb._card_order.append(cdef.id)


static func _c(
		id: String, name_cn: String, pool: String, rar: String, ctype: String,
		cost: int, tgt: String, desc: String, effs: Array,
		upg: Dictionary = {}, ex: bool = false, ret: bool = false, sly_v: bool = false
	) -> Dictionary:
	return {
		"id": id,
		"name": name_cn,
		"card_pool": pool,
		"rarity": rar,
		"type": ctype,
		"cost": cost,
		"target": tgt,
		"exhaust_self": ex,
		"retain": ret,
		"sly": sly_v,
		"description_template": desc,
		"effects": effs,
		"upgrade": upg if not upg.is_empty() else {"description_template": desc, "effects": effs}
	}


## ==================== 1. 《杀戮尖塔 1》观者 The Watcher (38 张) ====================
static func _build_watcher_cards() -> Array[Dictionary]:
	var P: String = "sts1_watcher"
	return [
		# 初始专属
		_c("bm_w_eruption", "发泄", P, "starter", "attack", 2, "enemy", "造成 {damage} 点伤害，进入盛怒（获得 8 点活力）。",
			[{"type": "damage", "target": "enemy", "amount": 9}, {"type": "apply_status", "target": "self", "status": "vigor", "amount": 8}],
			{"cost": 1, "description_template": "造成 {damage} 点伤害，进入盛怒（获得 8 点活力）。"}),
		_c("bm_w_vigilance", "警惕", P, "starter", "skill", 2, "self", "获得 {block} 点格挡，获得 1 点能量。",
			[{"type": "block", "amount": 8}, {"type": "gain_energy", "amount": 1}],
			{"description_template": "获得 {block} 点格挡，获得 1 点能量。", "effects": [{"type": "block", "amount": 12}, {"type": "gain_energy", "amount": 1}]}),
		_c("bm_w_smite", "惩击", P, "token", "attack", 1, "enemy", "保留。造成 {damage} 点伤害。消耗。",
			[{"type": "damage", "target": "enemy", "amount": 12}],
			{"description_template": "保留。造成 {damage} 点伤害。消耗。", "effects": [{"type": "damage", "target": "enemy", "amount": 16}]}, true, true),
		# 14 白卡
		_c("bm_w_c01", "疾风掌", P, "common", "attack", 0, "enemy", "造成 {damage} 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 5}],
			{"description_template": "造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 8}]}),
		_c("bm_w_c02", "化空拳", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 10}],
			{"description_template": "造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 14}]}),
		_c("bm_w_c03", "化空体", P, "common", "skill", 1, "self", "获得 {block} 点格挡。",
			[{"type": "block", "amount": 9}],
			{"description_template": "获得 {block} 点格挡。", "effects": [{"type": "block", "amount": 12}]}),
		_c("bm_w_c04", "飞袖连击", P, "common", "attack", 1, "enemy", "保留。造成 {damage} 点伤害 2 次。",
			[{"type": "damage", "target": "enemy", "amount": 4, "hits": 2}],
			{"description_template": "保留。造成 {damage} 点伤害 2 次。", "effects": [{"type": "damage", "target": "enemy", "amount": 6, "hits": 2}]}, false, true),
		_c("bm_w_c05", "护身真言", P, "common", "skill", 2, "self", "保留。获得 {block} 点格挡。",
			[{"type": "block", "amount": 12}],
			{"description_template": "保留。获得 {block} 点格挡。", "effects": [{"type": "block", "amount": 16}]}, false, true),
		_c("bm_w_c06", "切入命运", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害，抽 1 张牌。",
			[{"type": "damage", "target": "enemy", "amount": 7}, {"type": "draw", "amount": 1}],
			{"description_template": "造成 {damage} 点伤害，抽 2 张牌。", "effects": [{"type": "damage", "target": "enemy", "amount": 9}, {"type": "draw", "amount": 2}]}),
		_c("bm_w_c07", "碎骨击", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害，施加 1 层易伤。",
			[{"type": "damage", "target": "enemy", "amount": 8}, {"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 1}],
			{"description_template": "造成 {damage} 点伤害，施加 2 层易伤。", "effects": [{"type": "damage", "target": "enemy", "amount": 10}, {"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 2}]}),
		_c("bm_w_c08", "束带鞭", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害，施加 1 层虚弱。",
			[{"type": "damage", "target": "enemy", "amount": 8}, {"type": "apply_status", "target": "enemy", "status": "weak", "amount": 1}],
			{"description_template": "造成 {damage} 点伤害，施加 2 层虚弱。", "effects": [{"type": "damage", "target": "enemy", "amount": 10}, {"type": "apply_status", "target": "enemy", "status": "weak", "amount": 2}]}),
		_c("bm_w_c09", "急停敛气", P, "common", "skill", 0, "self", "获得 {block} 点格挡。",
			[{"type": "block", "amount": 5}],
			{"description_template": "获得 {block} 点格挡。", "effects": [{"type": "block", "amount": 8}]}),
		_c("bm_w_c10", "追风掌", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害，获得 1 点能量。",
			[{"type": "damage", "target": "enemy", "amount": 7}, {"type": "gain_energy", "amount": 1}],
			{"description_template": "造成 {damage} 点伤害，获得 1 点能量。", "effects": [{"type": "damage", "target": "enemy", "amount": 11}, {"type": "gain_energy", "amount": 1}]}),
		_c("bm_w_c11", "俯伏礼拜", P, "common", "skill", 0, "self", "获得 {block} 点格挡与 3 点活力。",
			[{"type": "block", "amount": 4}, {"type": "apply_status", "target": "self", "status": "vigor", "amount": 3}],
			{"description_template": "获得 {block} 点格挡与 5 点活力。", "effects": [{"type": "block", "amount": 6}, {"type": "apply_status", "target": "self", "status": "vigor", "amount": 5}]}),
		_c("bm_w_c12", "定心审视", P, "common", "skill", 1, "self", "获得 {block} 点格挡，生成 1 张【惩击】。",
			[{"type": "block", "amount": 6}, {"type": "add_card_to_pile", "card_id": "bm_w_smite", "pile": "hand", "count": 1}],
			{"description_template": "获得 {block} 点格挡，生成 1 张【惩击】。", "effects": [{"type": "block", "amount": 10}, {"type": "add_card_to_pile", "card_id": "bm_w_smite", "pile": "hand", "count": 1}]}),
		_c("bm_w_c13", "神圣洗礼", P, "common", "attack", 1, "all_enemies", "对所有敌人造成 {damage} 点伤害。",
			[{"type": "damage", "target": "all_enemies", "amount": 8}],
			{"description_template": "对所有敌人造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "all_enemies", "amount": 11}]}),
		_c("bm_w_c14", "圣洁步", P, "common", "skill", 1, "self", "获得 {block} 点格挡，抽 2 张牌。",
			[{"type": "block", "amount": 6}, {"type": "draw", "amount": 2}],
			{"description_template": "获得 {block} 点格挡，抽 2 张牌。", "effects": [{"type": "block", "amount": 9}, {"type": "draw", "amount": 2}]}),
		# 14 蓝卡（含著名的超模核心 Tantrum / Rushdown / Mental Fortress / Talk to the Hand）
		_c("bm_w_u01", "发脾气", P, "uncommon", "attack", 1, "enemy", "造成 {damage} 点伤害 3 次，获得 6 点活力。",
			[{"type": "damage", "target": "enemy", "amount": 3, "hits": 3}, {"type": "apply_status", "target": "self", "status": "vigor", "amount": 6}],
			{"description_template": "造成 {damage} 点伤害 4 次，获得 8 点活力。", "effects": [{"type": "damage", "target": "enemy", "amount": 3, "hits": 4}, {"type": "apply_status", "target": "self", "status": "vigor", "amount": 8}]}),
		_c("bm_w_u02", "无惧邪恶", P, "uncommon", "attack", 1, "enemy", "造成 {damage} 点伤害，获得 1 点能量。",
			[{"type": "damage", "target": "enemy", "amount": 9}, {"type": "gain_energy", "amount": 1}],
			{"description_template": "造成 {damage} 点伤害，获得 1 点能量。", "effects": [{"type": "damage", "target": "enemy", "amount": 12}, {"type": "gain_energy", "amount": 1}]}),
		_c("bm_w_u03", "内心宁静", P, "uncommon", "skill", 1, "self", "抽 3 张牌。",
			[{"type": "draw", "amount": 3}],
			{"description_template": "抽 4 张牌。", "effects": [{"type": "draw", "amount": 4}]}),
		_c("bm_w_u04", "心灵堡垒", P, "uncommon", "power", 1, "self", "每当你打出攻击牌时，获得 3 点格挡。",
			[{"type": "register_rule", "rule_id": "bm_w_fort", "display_name": "心灵堡垒", "trigger": "on_card_played", "duration": "combat", "status_value": 3, "conditions": [{"type": "event_equals", "key": "card_type", "value": "attack"}], "actions": [{"type": "block", "amount": 3}]}],
			{"description_template": "每当你打出攻击牌时，获得 4 点格挡。", "effects": [{"type": "register_rule", "rule_id": "bm_w_fort", "display_name": "心灵堡垒+", "trigger": "on_card_played", "duration": "combat", "status_value": 4, "conditions": [{"type": "event_equals", "key": "card_type", "value": "attack"}], "actions": [{"type": "block", "amount": 4}]}]}),
		_c("bm_w_u05", "猛虎下山", P, "uncommon", "power", 1, "self", "回合开始时，额外抽 2 张牌。",
			[{"type": "register_rule", "rule_id": "bm_w_rush", "display_name": "猛虎下山", "trigger": "on_turn_start", "duration": "combat", "status_value": 2, "conditions": [], "actions": [{"type": "draw", "amount": 2}]}],
			{"cost": 0, "description_template": "回合开始时，额外抽 2 张牌。"}),
		_c("bm_w_u06", "以手拒之", P, "uncommon", "attack", 1, "enemy", "造成 {damage} 点伤害，获得 6 点格挡。消耗。",
			[{"type": "damage", "target": "enemy", "amount": 6}, {"type": "block", "amount": 6}],
			{"description_template": "造成 {damage} 点伤害，获得 9 点格挡。消耗。", "effects": [{"type": "damage", "target": "enemy", "amount": 8}, {"type": "block", "amount": 9}]}, true),
		_c("bm_w_u07", "火焰花环", P, "uncommon", "skill", 1, "self", "获得 6 点活力。",
			[{"type": "apply_status", "target": "self", "status": "vigor", "amount": 6}],
			{"description_template": "获得 9 点活力。", "effects": [{"type": "apply_status", "target": "self", "status": "vigor", "amount": 9}]}),
		_c("bm_w_u08", "重锤护身", P, "uncommon", "attack", 2, "enemy", "造成 {damage} 点伤害，获得 {block} 点格挡。",
			[{"type": "damage", "target": "enemy", "amount": 11}, {"type": "block", "amount": 11}],
			{"description_template": "造成 {damage} 点伤害，获得 {block} 点格挡。", "effects": [{"type": "damage", "target": "enemy", "amount": 14}, {"type": "block", "amount": 14}]}),
		_c("bm_w_u09", "回旋踢", P, "uncommon", "attack", 2, "enemy", "造成 {damage} 点伤害，抽 2 张牌。",
			[{"type": "damage", "target": "enemy", "amount": 15}, {"type": "draw", "amount": 2}],
			{"description_template": "造成 {damage} 点伤害，抽 2 张牌。", "effects": [{"type": "damage", "target": "enemy", "amount": 20}, {"type": "draw", "amount": 2}]}),
		_c("bm_w_u10", "终结横扫", P, "uncommon", "attack", 1, "all_enemies", "对所有敌人造成 {damage} 点伤害。",
			[{"type": "damage", "target": "all_enemies", "amount": 12}],
			{"description_template": "对所有敌人造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "all_enemies", "amount": 16}]}),
		_c("bm_w_u11", "空心冥想", P, "uncommon", "skill", 1, "self", "抽 2 张牌，获得 1 点能量。",
			[{"type": "draw", "amount": 2}, {"type": "gain_energy", "amount": 1}],
			{"description_template": "抽 3 张牌，获得 1 点能量。", "effects": [{"type": "draw", "amount": 3}, {"type": "gain_energy", "amount": 1}]}),
		_c("bm_w_u12", "欺瞒幻象", P, "uncommon", "skill", 1, "self", "获得 {block} 点格挡，生成 1 张【惩击】。",
			[{"type": "block", "amount": 8}, {"type": "add_card_to_pile", "card_id": "bm_w_smite", "pile": "hand", "count": 1}],
			{"description_template": "获得 {block} 点格挡，生成 1 张【惩击】。", "effects": [{"type": "block", "amount": 11}, {"type": "add_card_to_pile", "card_id": "bm_w_smite", "pile": "hand", "count": 1}]}),
		_c("bm_w_u13", "禁食苦修", P, "uncommon", "power", 2, "self", "获得 3 点力量与 3 点敏捷。",
			[{"type": "apply_status", "target": "self", "status": "strength", "amount": 3}, {"type": "apply_status", "target": "self", "status": "dexterity", "amount": 3}],
			{"description_template": "获得 4 点力量与 4 点敏捷。", "effects": [{"type": "apply_status", "target": "self", "status": "strength", "amount": 4}, {"type": "apply_status", "target": "self", "status": "dexterity", "amount": 4}]}),
		_c("bm_w_u14", "流沙碎击", P, "uncommon", "attack", 2, "enemy", "保留。造成 {damage} 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 18}],
			{"description_template": "保留。造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 24}]}, false, true),
		# 8 金卡
		_c("bm_w_r01", "潦草急就", P, "rare", "skill", 1, "self", "抽 5 张牌。消耗。",
			[{"type": "draw", "amount": 5}],
			{"cost": 0, "description_template": "抽 5 张牌。消耗。"}, true),
		_c("bm_w_r02", "腾跃时空", P, "rare", "skill", 2, "self", "获得 3 点能量，抽 4 张牌。消耗。",
			[{"type": "gain_energy", "amount": 3}, {"type": "draw", "amount": 4}],
			{"cost": 1, "description_template": "获得 3 点能量，抽 4 张牌。消耗。"}, true),
		_c("bm_w_r03", "诸神黄昏", P, "rare", "attack", 3, "random_enemy", "对随机敌人造成 {damage} 点伤害 5 次。",
			[{"type": "damage", "target": "random_enemy", "amount": 5, "hits": 5}],
			{"description_template": "对随机敌人造成 {damage} 点伤害 6 次。", "effects": [{"type": "damage", "target": "random_enemy", "amount": 6, "hits": 6}]}),
		_c("bm_w_r04", "神格降临", P, "rare", "skill", 1, "self", "获得 14 点活力与 2 点能量。消耗。",
			[{"type": "apply_status", "target": "self", "status": "vigor", "amount": 14}, {"type": "gain_energy", "amount": 2}],
			{"description_template": "获得 18 点活力与 3 点能量。消耗。", "effects": [{"type": "apply_status", "target": "self", "status": "vigor", "amount": 18}, {"type": "gain_energy", "amount": 3}]}, true),
		_c("bm_w_r05", "天罚形态", P, "rare", "power", 3, "self", "回合开始时，获得 2 点能量。",
			[{"type": "register_rule", "rule_id": "bm_w_deva", "display_name": "天罚形态", "trigger": "on_turn_start", "duration": "combat", "status_value": 2, "conditions": [], "actions": [{"type": "gain_energy", "amount": 2}]}],
			{"cost": 2, "description_template": "回合开始时，获得 2 点能量。"}),
		_c("bm_w_r06", "虔诚许愿", P, "rare", "skill", 3, "self", "获得 3 点力量与 {block} 点格挡。消耗。",
			[{"type": "apply_status", "target": "self", "status": "strength", "amount": 3}, {"type": "block", "amount": 12}],
			{"description_template": "获得 4 点力量与 {block} 点格挡。消耗。", "effects": [{"type": "apply_status", "target": "self", "status": "strength", "amount": 4}, {"type": "block", "amount": 16}]}, true),
		_c("bm_w_r07", "辉煌审判", P, "rare", "attack", 1, "enemy", "造成 {damage} 点伤害，生成 1 张【惩击】。",
			[{"type": "damage", "target": "enemy", "amount": 14}, {"type": "add_card_to_pile", "card_id": "bm_w_smite", "pile": "hand", "count": 1}],
			{"description_template": "造成 {damage} 点伤害，生成 2 张【惩击】。", "effects": [{"type": "damage", "target": "enemy", "amount": 18}, {"type": "add_card_to_pile", "card_id": "bm_w_smite", "pile": "hand", "count": 2}]}),
		_c("bm_w_r08", "万物归一", P, "rare", "skill", 2, "self", "使所有手牌本回合变为 0 费。消耗。",
			[{"type": "make_hand_free_turn"}],
			{"cost": 1, "description_template": "使所有手牌本回合变为 0 费。消耗。"}, true)
	]


## ==================== 2. 《Downfall 崩坠》隐士 The Hermit (38 张) ====================
static func _build_hermit_cards() -> Array[Dictionary]:
	var P: String = "mod_hermit"
	return [
		_c("bm_h_shell", "废弹壳", P, "token", "skill", 0, "self", "奇巧。获得 {block} 点格挡。消耗。",
			[{"type": "block", "amount": 3}],
			{"description_template": "奇巧。获得 {block} 点格挡。消耗。", "effects": [{"type": "block", "amount": 5}]}, true, false, true),
		_c("bm_h_covet", "觊觎", P, "starter", "skill", 0, "self", "抽 1 张牌，随机丢弃 1 张手牌。",
			[{"type": "draw", "amount": 1}, {"type": "discard_hand", "mode": "random", "count": 1}],
			{"description_template": "抽 2 张牌，随机丢弃 1 张手牌。", "effects": [{"type": "draw", "amount": 2}, {"type": "discard_hand", "mode": "random", "count": 1}]}),
		_c("bm_h_snapshot", "快拔点射", P, "starter", "attack", 1, "enemy", "造成 {damage} 点伤害；瞄准边位时额外造成 4 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 6}, {"type": "conditional", "conditions": [{"type": "played_was_edge"}], "then_actions": [{"type": "damage", "target": "enemy", "amount": 4}]}],
			{"description_template": "造成 {damage} 点伤害；瞄准边位时额外造成 6 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 8}, {"type": "conditional", "conditions": [{"type": "played_was_edge"}], "then_actions": [{"type": "damage", "target": "enemy", "amount": 6}]}]}),
		# 14 白卡
		_c("bm_h_c01", "精准点射", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害；瞄准边位时获得 1 点能量。",
			[{"type": "damage", "target": "enemy", "amount": 7}, {"type": "conditional", "conditions": [{"type": "played_was_edge"}], "then_actions": [{"type": "gain_energy", "amount": 1}]}],
			{"description_template": "造成 {damage} 点伤害；瞄准边位时获得 1 点能量。", "effects": [{"type": "damage", "target": "enemy", "amount": 10}, {"type": "conditional", "conditions": [{"type": "played_was_edge"}], "then_actions": [{"type": "gain_energy", "amount": 1}]}]}),
		_c("bm_h_c02", "大口径左轮", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害，生成 1 张【废弹壳】。",
			[{"type": "damage", "target": "enemy", "amount": 9}, {"type": "add_card_to_pile", "card_id": "bm_h_shell", "pile": "hand", "count": 1}],
			{"description_template": "造成 {damage} 点伤害，生成 1 张【废弹壳】。", "effects": [{"type": "damage", "target": "enemy", "amount": 12}, {"type": "add_card_to_pile", "card_id": "bm_h_shell", "pile": "hand", "count": 1}]}),
		_c("bm_h_c03", "防弹背心", P, "common", "skill", 1, "self", "获得 {block} 点格挡，生成 1 张【废弹壳】。",
			[{"type": "block", "amount": 7}, {"type": "add_card_to_pile", "card_id": "bm_h_shell", "pile": "hand", "count": 1}],
			{"description_template": "获得 {block} 点格挡，生成 1 张【废弹壳】。", "effects": [{"type": "block", "amount": 10}, {"type": "add_card_to_pile", "card_id": "bm_h_shell", "pile": "hand", "count": 1}]}),
		_c("bm_h_c04", "枪托猛击", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害，施加 1 层易伤。",
			[{"type": "damage", "target": "enemy", "amount": 7}, {"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 1}],
			{"description_template": "造成 {damage} 点伤害，施加 2 层易伤。", "effects": [{"type": "damage", "target": "enemy", "amount": 9}, {"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 2}]}),
		_c("bm_h_c05", "冷血射击", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 9}],
			{"description_template": "造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 12}]}),
		_c("bm_h_c06", "拔枪快射", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害，抽 1 张牌。",
			[{"type": "damage", "target": "enemy", "amount": 6}, {"type": "draw", "amount": 1}],
			{"description_template": "造成 {damage} 点伤害，抽 2 张牌。", "effects": [{"type": "damage", "target": "enemy", "amount": 8}, {"type": "draw", "amount": 2}]}),
		_c("bm_h_c07", "翻滚掩护", P, "common", "skill", 1, "self", "获得 {block} 点格挡。",
			[{"type": "block", "amount": 8}],
			{"description_template": "获得 {block} 点格挡。", "effects": [{"type": "block", "amount": 11}]}),
		_c("bm_h_c08", "连发点射", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害 2 次。",
			[{"type": "damage", "target": "enemy", "amount": 4, "hits": 2}],
			{"description_template": "造成 {damage} 点伤害 2 次。", "effects": [{"type": "damage", "target": "enemy", "amount": 6, "hits": 2}]}),
		_c("bm_h_c09", "虚张声势", P, "common", "skill", 1, "enemy", "获得 {block} 点格挡，施加 1 层虚弱。",
			[{"type": "block", "amount": 5}, {"type": "apply_status", "target": "enemy", "status": "weak", "amount": 1}],
			{"description_template": "获得 {block} 点格挡，施加 2 层虚弱。", "effects": [{"type": "block", "amount": 7}, {"type": "apply_status", "target": "enemy", "status": "weak", "amount": 2}]}),
		_c("bm_h_c10", "擦枪保养", P, "common", "skill", 1, "self", "获得 {block} 点格挡与 1 点敏捷。",
			[{"type": "block", "amount": 4}, {"type": "apply_status", "target": "self", "status": "dexterity", "amount": 1}],
			{"description_template": "获得 {block} 点格挡与 2 点敏捷。", "effects": [{"type": "block", "amount": 6}, {"type": "apply_status", "target": "self", "status": "dexterity", "amount": 2}]}),
		_c("bm_h_c11", "跳弹横扫", P, "common", "attack", 1, "all_enemies", "对所有敌人造成 {damage} 点伤害。",
			[{"type": "damage", "target": "all_enemies", "amount": 7}],
			{"description_template": "对所有敌人造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "all_enemies", "amount": 10}]}),
		_c("bm_h_c12", "冷峻凝视", P, "common", "skill", 0, "enemy", "施加 1 层易伤与 1 层虚弱。消耗。",
			[{"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 1}, {"type": "apply_status", "target": "enemy", "status": "weak", "amount": 1}],
			{"description_template": "施加 2 层易伤与 2 层虚弱。消耗。", "effects": [{"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 2}, {"type": "apply_status", "target": "enemy", "status": "weak", "amount": 2}]}, true),
		_c("bm_h_c13", "幽影斗篷", P, "common", "skill", 1, "self", "奇巧。获得 {block} 点格挡。",
			[{"type": "block", "amount": 7}],
			{"description_template": "奇巧。获得 {block} 点格挡。", "effects": [{"type": "block", "amount": 10}]}, false, false, true),
		_c("bm_h_c14", "亡命重击", P, "common", "attack", 2, "enemy", "造成 {damage} 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 15}],
			{"description_template": "造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 20}]}),
		# 14 蓝卡（含一定孤立子轴：边位轴 vs 消耗弹壳轴 vs 自损赌徒轴）
		_c("bm_h_u01", "正午决斗", P, "uncommon", "power", 1, "self", "每当你打出 0 费牌时，抽 1 张牌。",
			[{"type": "register_rule", "rule_id": "bm_h_noon", "display_name": "正午决斗", "trigger": "on_card_played", "duration": "combat", "status_value": 1, "conditions": [{"type": "event_cost_eq", "value": 0}], "actions": [{"type": "draw", "amount": 1}]}],
			{"innate": true, "description_template": "固有。每当你打出 0 费牌时，抽 1 张牌。"}),
		_c("bm_h_u02", "酒馆乱斗", P, "uncommon", "power", 1, "self", "回合开始时，对所有敌人施加 1 层易伤。",
			[{"type": "register_rule", "rule_id": "bm_h_brawl", "display_name": "酒馆乱斗", "trigger": "on_turn_start", "duration": "combat", "status_value": 1, "conditions": [], "actions": [{"type": "apply_status", "target": "all_enemies", "status": "vulnerable", "amount": 1}]}],
			{"description_template": "回合开始时，对所有敌人施加 2 层易伤。", "effects": [{"type": "register_rule", "rule_id": "bm_h_brawl", "display_name": "酒馆乱斗+", "trigger": "on_turn_start", "duration": "combat", "status_value": 2, "conditions": [], "actions": [{"type": "apply_status", "target": "all_enemies", "status": "vulnerable", "amount": 2}]}]}),
		_c("bm_h_u03", "无所不用", P, "uncommon", "attack", 2, "all_enemies", "对所有敌人造成 {damage} 点伤害，透支 1 点。",
			[{"type": "damage", "target": "all_enemies", "amount": 16}, {"type": "borrow_energy", "amount": 0, "debt": 1}],
			{"description_template": "对所有敌人造成 {damage} 点伤害，透支 1 点。", "effects": [{"type": "damage", "target": "all_enemies", "amount": 21}, {"type": "borrow_energy", "amount": 0, "debt": 1}]}),
		_c("bm_h_u04", "弹壳熔炼", P, "uncommon", "skill", 1, "self", "选择消耗 1 张手牌，抽 2 张牌。",
			[{"type": "exhaust_hand", "mode": "choose", "count": 1}, {"type": "draw", "amount": 2}],
			{"description_template": "选择消耗 1 张手牌，抽 3 张牌。", "effects": [{"type": "exhaust_hand", "mode": "choose", "count": 1}, {"type": "draw", "amount": 3}]}),
		_c("bm_h_u05", "凝神屏息", P, "uncommon", "skill", 1, "self", "获得 6 点活力，抽 1 张牌。",
			[{"type": "apply_status", "target": "self", "status": "vigor", "amount": 6}, {"type": "draw", "amount": 1}],
			{"description_template": "获得 9 点活力，抽 1 张牌。", "effects": [{"type": "apply_status", "target": "self", "status": "vigor", "amount": 9}, {"type": "draw", "amount": 1}]}),
		_c("bm_h_u06", "猎魔银弹", P, "uncommon", "attack", 1, "enemy", "造成 {damage} 点伤害；瞄准边位时额外造成 7 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 8}, {"type": "conditional", "conditions": [{"type": "played_was_edge"}], "then_actions": [{"type": "damage", "target": "enemy", "amount": 7}]}],
			{"description_template": "造成 {damage} 点伤害；瞄准边位时额外造成 10 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 10}, {"type": "conditional", "conditions": [{"type": "played_was_edge"}], "then_actions": [{"type": "damage", "target": "enemy", "amount": 10}]}]}),
		_c("bm_h_u07", "墓碑掩体", P, "uncommon", "skill", 2, "self", "获得 {block} 点格挡；瞄准边位时再获得 6 点格挡。",
			[{"type": "block", "amount": 12}, {"type": "conditional", "conditions": [{"type": "played_was_edge"}], "then_actions": [{"type": "block", "amount": 6}]}],
			{"description_template": "获得 {block} 点格挡；瞄准边位时再获得 8 点格挡。", "effects": [{"type": "block", "amount": 15}, {"type": "conditional", "conditions": [{"type": "played_was_edge"}], "then_actions": [{"type": "block", "amount": 8}]}]}),
		_c("bm_h_u08", "左轮速装", P, "uncommon", "skill", 1, "self", "抽 3 张牌，随机丢弃 1 张手牌。",
			[{"type": "draw", "amount": 3}, {"type": "discard_hand", "mode": "random", "count": 1}],
			{"description_template": "抽 4 张牌，随机丢弃 1 张手牌。", "effects": [{"type": "draw", "amount": 4}, {"type": "discard_hand", "mode": "random", "count": 1}]}),
		_c("bm_h_u09", "黑火药桶", P, "uncommon", "power", 1, "self", "每当卡牌被消耗时，对所有敌人造成 4 点伤害。",
			[{"type": "register_rule", "rule_id": "bm_h_powder", "display_name": "黑火药桶", "trigger": "on_card_exhausted", "duration": "combat", "status_value": 4, "conditions": [], "actions": [{"type": "damage", "target": "all_enemies", "amount": 4}]}],
			{"description_template": "每当卡牌被消耗时，对所有敌人造成 6 点伤害。", "effects": [{"type": "register_rule", "rule_id": "bm_h_powder", "display_name": "黑火药桶+", "trigger": "on_card_exhausted", "duration": "combat", "status_value": 6, "conditions": [], "actions": [{"type": "damage", "target": "all_enemies", "amount": 6}]}]}),
		_c("bm_h_u10", "荒野追踪", P, "uncommon", "skill", 1, "self", "获得 {block} 点格挡，抽 2 张牌。",
			[{"type": "block", "amount": 6}, {"type": "draw", "amount": 2}],
			{"description_template": "获得 {block} 点格挡，抽 2 张牌。", "effects": [{"type": "block", "amount": 9}, {"type": "draw", "amount": 2}]}),
		_c("bm_h_u11", "厄运吞噬", P, "uncommon", "power", 1, "self", "每当卡牌被消耗时，获得 4 点格挡。",
			[{"type": "register_rule", "rule_id": "bm_h_eater", "display_name": "厄运吞噬", "trigger": "on_card_exhausted", "duration": "combat", "status_value": 4, "conditions": [], "actions": [{"type": "block", "amount": 4}]}],
			{"description_template": "每当卡牌被消耗时，获得 6 点格挡。", "effects": [{"type": "register_rule", "rule_id": "bm_h_eater", "display_name": "厄运吞噬+", "trigger": "on_card_exhausted", "duration": "combat", "status_value": 6, "conditions": [], "actions": [{"type": "block", "amount": 6}]}]}),
		_c("bm_h_u12", "双枪齐射", P, "uncommon", "attack", 1, "enemy", "造成 {damage} 点伤害 3 次。",
			[{"type": "damage", "target": "enemy", "amount": 3, "hits": 3}],
			{"description_template": "造成 {damage} 点伤害 3 次。", "effects": [{"type": "damage", "target": "enemy", "amount": 4, "hits": 3}]}),
		_c("bm_h_u13", "震慑恐吓", P, "uncommon", "skill", 1, "all_enemies", "对所有敌人施加 2 层易伤与 1 层虚弱。消耗。",
			[{"type": "apply_status", "target": "all_enemies", "status": "vulnerable", "amount": 2}, {"type": "apply_status", "target": "all_enemies", "status": "weak", "amount": 1}],
			{"description_template": "对所有敌人施加 3 层易伤与 2 层虚弱。消耗。", "effects": [{"type": "apply_status", "target": "all_enemies", "status": "vulnerable", "amount": 3}, {"type": "apply_status", "target": "all_enemies", "status": "weak", "amount": 2}]}, true),
		_c("bm_h_u14", "孤狼决心", P, "uncommon", "power", 1, "self", "获得 2 点力量。",
			[{"type": "apply_status", "target": "self", "status": "strength", "amount": 2}],
			{"description_template": "获得 3 点力量。", "effects": [{"type": "apply_status", "target": "self", "status": "strength", "amount": 3}]}),
		# 8 金卡
		_c("bm_h_r01", "不朽枪神", P, "rare", "power", 2, "self", "回合开始时，抽 1 张牌并获得 1 点能量。",
			[{"type": "register_rule", "rule_id": "bm_h_eternal", "display_name": "不朽枪神", "trigger": "on_turn_start", "duration": "combat", "status_value": 1, "conditions": [], "actions": [{"type": "draw", "amount": 1}, {"type": "gain_energy", "amount": 1}]}],
			{"cost": 1, "description_template": "回合开始时，抽 1 张牌并获得 1 点能量。"}),
		_c("bm_h_r02", "压倒火力", P, "rare", "skill", 0, "self", "借取 2 点能量并透支 1 点，抽 2 张牌。消耗。",
			[{"type": "borrow_energy", "amount": 2, "debt": 1}, {"type": "draw", "amount": 2}],
			{"description_template": "借取 2 点能量并透支 1 点，抽 3 张牌。消耗。", "effects": [{"type": "borrow_energy", "amount": 2, "debt": 1}, {"type": "draw", "amount": 3}]}, true),
		_c("bm_h_r03", "亡者手牌", P, "rare", "skill", 0, "self", "丢弃所有手牌，抽 4 张牌。消耗。",
			[{"type": "discard_hand", "mode": "all"}, {"type": "draw", "amount": 4}],
			{"description_template": "丢弃所有手牌，抽 5 张牌。消耗。", "effects": [{"type": "discard_hand", "mode": "all"}, {"type": "draw", "amount": 5}]}, true),
		_c("bm_h_r04", "炼狱左轮", P, "rare", "attack", 2, "enemy", "造成 {damage} 点伤害 4 次。",
			[{"type": "damage", "target": "enemy", "amount": 5, "hits": 4}],
			{"description_template": "造成 {damage} 点伤害 4 次。", "effects": [{"type": "damage", "target": "enemy", "amount": 7, "hits": 4}]}),
		_c("bm_h_r05", "荒漠死神", P, "rare", "attack", 2, "all_enemies", "对所有敌人造成 {damage} 点伤害，施加 2 层易伤。",
			[{"type": "damage", "target": "all_enemies", "amount": 15}, {"type": "apply_status", "target": "all_enemies", "status": "vulnerable", "amount": 2}],
			{"description_template": "对所有敌人造成 {damage} 点伤害，施加 3 层易伤。", "effects": [{"type": "damage", "target": "all_enemies", "amount": 20}, {"type": "apply_status", "target": "all_enemies", "status": "vulnerable", "amount": 3}]}),
		_c("bm_h_r06", "最后通牒", P, "rare", "attack", 1, "enemy", "消耗所有【废弹壳】手牌，造成 {damage} 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 18}],
			{"description_template": "消耗所有【废弹壳】手牌，造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 24}]}),
		_c("bm_h_r07", "命运筹码", P, "rare", "skill", 1, "self", "生成 3 张【废弹壳】，获得 {block} 点格挡。",
			[{"type": "add_card_to_pile", "card_id": "bm_h_shell", "pile": "hand", "count": 3}, {"type": "block", "amount": 8}],
			{"description_template": "生成 3 张【废弹壳】，获得 {block} 点格挡。", "effects": [{"type": "add_card_to_pile", "card_id": "bm_h_shell", "pile": "hand", "count": 3}, {"type": "block", "amount": 12}]}),
		_c("bm_h_r08", "绝命枪斗", P, "rare", "power", 1, "self", "获得 2 点敏捷与 2 点力量。",
			[{"type": "apply_status", "target": "self", "status": "dexterity", "amount": 2}, {"type": "apply_status", "target": "self", "status": "strength", "amount": 2}],
			{"description_template": "获得 3 点敏捷与 3 点力量。", "effects": [{"type": "apply_status", "target": "self", "status": "dexterity", "amount": 3}, {"type": "apply_status", "target": "self", "status": "strength", "amount": 3}]})
	]


## ==================== 3. 《东方 ThMod》雾雨魔理沙 Marisa (38 张) ====================
static func _build_marisa_cards() -> Array[Dictionary]:
	var P: String = "mod_marisa"
	return [
		_c("bm_m_spark_tok", "星尘火花", P, "token", "attack", 0, "enemy", "造成 {damage} 点伤害。消耗。",
			[{"type": "damage", "target": "enemy", "amount": 4}],
			{"description_template": "造成 {damage} 点伤害。消耗。", "effects": [{"type": "damage", "target": "enemy", "amount": 7}]}, true),
		_c("bm_m_up_sweep", "扫帚疾冲", P, "starter", "skill", 1, "self", "获得 {block} 点格挡与 3 点蓄力（活力）。",
			[{"type": "block", "amount": 6}, {"type": "apply_status", "target": "self", "status": "vigor", "amount": 3}],
			{"description_template": "获得 {block} 点格挡与 5 点蓄力（活力）。", "effects": [{"type": "block", "amount": 8}, {"type": "apply_status", "target": "self", "status": "vigor", "amount": 5}]}),
		_c("bm_m_master_spark", "极限火花", P, "starter", "attack", 1, "enemy", "造成 {damage} 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 9}],
			{"description_template": "造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 13}]}),
		# 14 白卡
		_c("bm_m_c01", "魔力蓄积", P, "common", "skill", 1, "self", "获得 6 点蓄力（活力），抽 1 张牌。",
			[{"type": "apply_status", "target": "self", "status": "vigor", "amount": 6}, {"type": "draw", "amount": 1}],
			{"description_template": "获得 9 点蓄力（活力），抽 1 张牌。", "effects": [{"type": "apply_status", "target": "self", "status": "vigor", "amount": 9}, {"type": "draw", "amount": 1}]}),
		_c("bm_m_c02", "星弹射击", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害，生成 1 张【星尘火花】。",
			[{"type": "damage", "target": "enemy", "amount": 6}, {"type": "add_card_to_pile", "card_id": "bm_m_spark_tok", "pile": "hand", "count": 1}],
			{"description_template": "造成 {damage} 点伤害，生成 2 张【星尘火花】。", "effects": [{"type": "damage", "target": "enemy", "amount": 8}, {"type": "add_card_to_pile", "card_id": "bm_m_spark_tok", "pile": "hand", "count": 2}]}),
		_c("bm_m_c03", "星光护盾", P, "common", "skill", 1, "self", "获得 {block} 点格挡。",
			[{"type": "block", "amount": 8}],
			{"description_template": "获得 {block} 点格挡。", "effects": [{"type": "block", "amount": 11}]}),
		_c("bm_m_c04", "彗星冲撞", P, "common", "attack", 2, "enemy", "造成 {damage} 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 16}],
			{"description_template": "造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 22}]}),
		_c("bm_m_c05", "魔女疾行", P, "common", "skill", 1, "self", "获得 {block} 点格挡，抽 1 张牌。",
			[{"type": "block", "amount": 6}, {"type": "draw", "amount": 1}],
			{"description_template": "获得 {block} 点格挡，抽 2 张牌。", "effects": [{"type": "block", "amount": 8}, {"type": "draw", "amount": 2}]}),
		_c("bm_m_c06", "散射星弹", P, "common", "attack", 1, "all_enemies", "对所有敌人造成 {damage} 点伤害。",
			[{"type": "damage", "target": "all_enemies", "amount": 7}],
			{"description_template": "对所有敌人造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "all_enemies", "amount": 10}]}),
		_c("bm_m_c07", "发光蘑菇", P, "common", "skill", 0, "self", "获得 1 点能量并透支 1 点。消耗。",
			[{"type": "borrow_energy", "amount": 1, "debt": 1}],
			{"description_template": "获得 2 点能量并透支 1 点。消耗。", "effects": [{"type": "borrow_energy", "amount": 2, "debt": 1}]}, true),
		_c("bm_m_c08", "微光折射", P, "common", "skill", 1, "enemy", "施加 2 层虚弱。",
			[{"type": "apply_status", "target": "enemy", "status": "weak", "amount": 2}],
			{"description_template": "施加 3 层虚弱。", "effects": [{"type": "apply_status", "target": "enemy", "status": "weak", "amount": 3}]}),
		_c("bm_m_c09", "星屑收集", P, "common", "skill", 1, "self", "生成 2 张【星尘火花】。",
			[{"type": "add_card_to_pile", "card_id": "bm_m_spark_tok", "pile": "hand", "count": 2}],
			{"description_template": "生成 3 张【星尘火花】。", "effects": [{"type": "add_card_to_pile", "card_id": "bm_m_spark_tok", "pile": "hand", "count": 3}]}),
		_c("bm_m_c10", "小行星连弹", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害 2 次。",
			[{"type": "damage", "target": "enemy", "amount": 4, "hits": 2}],
			{"description_template": "造成 {damage} 点伤害 2 次。", "effects": [{"type": "damage", "target": "enemy", "amount": 6, "hits": 2}]}),
		_c("bm_m_c11", "闪耀射线", P, "common", "attack", 1, "enemy", "造成 {damage} 点伤害，施加 1 层易伤。",
			[{"type": "damage", "target": "enemy", "amount": 6}, {"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 1}],
			{"description_template": "造成 {damage} 点伤害，施加 2 层易伤。", "effects": [{"type": "damage", "target": "enemy", "amount": 8}, {"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 2}]}),
		_c("bm_m_c12", "急升回避", P, "common", "skill", 0, "self", "获得 {block} 点格挡。",
			[{"type": "block", "amount": 4}],
			{"description_template": "获得 {block} 点格挡。", "effects": [{"type": "block", "amount": 7}]}),
		_c("bm_m_c13", "魔力火花", P, "common", "attack", 0, "enemy", "造成 {damage} 点伤害。",
			[{"type": "damage", "target": "enemy", "amount": 5}],
			{"description_template": "造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "enemy", "amount": 8}]}),
		_c("bm_m_c14", "炉心预热", P, "common", "skill", 1, "self", "获得 {block} 点格挡与 4 点蓄力（活力）。",
			[{"type": "block", "amount": 5}, {"type": "apply_status", "target": "self", "status": "vigor", "amount": 4}],
			{"description_template": "获得 {block} 点格挡与 6 点蓄力（活力）。", "effects": [{"type": "block", "amount": 7}, {"type": "apply_status", "target": "self", "status": "vigor", "amount": 6}]}),
		# 14 蓝卡
		_c("bm_m_u01", "二重火花", P, "uncommon", "attack", 2, "enemy", "造成 {damage} 点伤害 2 次。",
			[{"type": "damage", "target": "enemy", "amount": 8, "hits": 2}],
			{"description_template": "造成 {damage} 点伤害 2 次。", "effects": [{"type": "damage", "target": "enemy", "amount": 11, "hits": 2}]}),
		_c("bm_m_u02", "八卦炉增幅", P, "uncommon", "power", 1, "self", "每当你打出技能牌时，获得 3 点蓄力（活力）。",
			[{"type": "register_rule", "rule_id": "bm_m_amp", "display_name": "八卦炉增幅", "trigger": "on_card_played", "duration": "combat", "status_value": 3, "conditions": [{"type": "event_equals", "key": "card_type", "value": "skill"}], "actions": [{"type": "apply_status", "target": "self", "status": "vigor", "amount": 3}]}],
			{"description_template": "每当你打出技能牌时，获得 5 点蓄力（活力）。", "effects": [{"type": "register_rule", "rule_id": "bm_m_amp", "display_name": "八卦炉增幅+", "trigger": "on_card_played", "duration": "combat", "status_value": 5, "conditions": [{"type": "event_equals", "key": "card_type", "value": "skill"}], "actions": [{"type": "apply_status", "target": "self", "status": "vigor", "amount": 5}]}]}),
		_c("bm_m_u03", "星光反应炉", P, "uncommon", "power", 1, "self", "每当你打出 0 费牌时，获得 3 点格挡。",
			[{"type": "register_rule", "rule_id": "bm_m_react", "display_name": "星光反应炉", "trigger": "on_card_played", "duration": "combat", "status_value": 3, "conditions": [{"type": "event_cost_eq", "value": 0}], "actions": [{"type": "block", "amount": 3}]}],
			{"description_template": "每当你打出 0 费牌时，获得 4 点格挡。", "effects": [{"type": "register_rule", "rule_id": "bm_m_react", "display_name": "星光反应炉+", "trigger": "on_card_played", "duration": "combat", "status_value": 4, "conditions": [{"type": "event_cost_eq", "value": 0}], "actions": [{"type": "block", "amount": 4}]}]}),
		_c("bm_m_u04", "银河轨道", P, "uncommon", "skill", 1, "self", "获得 {block} 点格挡，抽 2 张牌。",
			[{"type": "block", "amount": 6}, {"type": "draw", "amount": 2}],
			{"description_template": "获得 {block} 点格挡，抽 2 张牌。", "effects": [{"type": "block", "amount": 9}, {"type": "draw", "amount": 2}]}),
		_c("bm_m_u05", "黑暗火花", P, "uncommon", "attack", 1, "enemy", "选择消耗 1 张手牌，造成 {damage} 点伤害。",
			[{"type": "exhaust_hand", "mode": "choose", "count": 1}, {"type": "damage", "target": "enemy", "amount": 14}],
			{"description_template": "选择消耗 1 张手牌，造成 {damage} 点伤害。", "effects": [{"type": "exhaust_hand", "mode": "choose", "count": 1}, {"type": "damage", "target": "enemy", "amount": 19}]}),
		_c("bm_m_u06", "无向激光", P, "uncommon", "attack", 2, "all_enemies", "对所有敌人造成 {damage} 点伤害。",
			[{"type": "damage", "target": "all_enemies", "amount": 15}],
			{"description_template": "对所有敌人造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "all_enemies", "amount": 20}]}),
		_c("bm_m_u07", "扫帚特技", P, "uncommon", "skill", 1, "self", "抽 3 张牌。",
			[{"type": "draw", "amount": 3}],
			{"description_template": "抽 4 张牌。", "effects": [{"type": "draw", "amount": 4}]}),
		_c("bm_m_u08", "魔力回收", P, "uncommon", "skill", 0, "self", "获得 1 点能量，抽 1 张牌。消耗。",
			[{"type": "gain_energy", "amount": 1}, {"type": "draw", "amount": 1}],
			{"description_template": "获得 2 点能量，抽 1 张牌。消耗。", "effects": [{"type": "gain_energy", "amount": 2}, {"type": "draw", "amount": 1}]}, true),
		_c("bm_m_u09", "太阳仪", P, "uncommon", "power", 1, "self", "每当卡牌被消耗时，抽 1 张牌。",
			[{"type": "register_rule", "rule_id": "bm_m_orrery", "display_name": "太阳仪", "trigger": "on_card_exhausted", "duration": "combat", "status_value": 1, "conditions": [], "actions": [{"type": "draw", "amount": 1}]}],
			{"innate": true, "description_template": "固有。每当卡牌被消耗时，抽 1 张牌。"}),
		_c("bm_m_u10", "引力弹弓", P, "uncommon", "skill", 1, "self", "获得 10 点蓄力（活力）。消耗。",
			[{"type": "apply_status", "target": "self", "status": "vigor", "amount": 10}],
			{"description_template": "获得 14 点蓄力（活力）。消耗。", "effects": [{"type": "apply_status", "target": "self", "status": "vigor", "amount": 14}]}, true),
		_c("bm_m_u11", "极光帷幕", P, "uncommon", "skill", 2, "self", "获得 {block} 点格挡，对所有敌人施加 1 层虚弱。",
			[{"type": "block", "amount": 12}, {"type": "apply_status", "target": "all_enemies", "status": "weak", "amount": 1}],
			{"description_template": "获得 {block} 点格挡，对所有敌人施加 2 层虚弱。", "effects": [{"type": "block", "amount": 15}, {"type": "apply_status", "target": "all_enemies", "status": "weak", "amount": 2}]}),
		_c("bm_m_u12", "高速咏唱", P, "uncommon", "power", 1, "self", "获得 2 点敏捷。",
			[{"type": "apply_status", "target": "self", "status": "dexterity", "amount": 2}],
			{"description_template": "获得 3 点敏捷。", "effects": [{"type": "apply_status", "target": "self", "status": "dexterity", "amount": 3}]}),
		_c("bm_m_u13", "火力全开", P, "uncommon", "power", 1, "self", "获得 2 点力量。",
			[{"type": "apply_status", "target": "self", "status": "strength", "amount": 2}],
			{"description_template": "获得 3 点力量。", "effects": [{"type": "apply_status", "target": "self", "status": "strength", "amount": 3}]}),
		_c("bm_m_u14", "彗星余波", P, "uncommon", "attack", 1, "enemy", "造成 {damage} 点伤害，将弃牌堆所有 0 费牌取回手牌。",
			[{"type": "damage", "target": "enemy", "amount": 8}, {"type": "return_zero_cost_from_discard"}],
			{"description_template": "造成 {damage} 点伤害，将弃牌堆所有 0 费牌取回手牌。", "effects": [{"type": "damage", "target": "enemy", "amount": 11}, {"type": "return_zero_cost_from_discard"}]}),
		# 8 金卡
		_c("bm_m_r01", "终极魔炮", P, "rare", "attack", 3, "all_enemies", "对所有敌人造成 {damage} 点伤害。",
			[{"type": "damage", "target": "all_enemies", "amount": 28}],
			{"description_template": "对所有敌人造成 {damage} 点伤害。", "effects": [{"type": "damage", "target": "all_enemies", "amount": 36}]}),
		_c("bm_m_r02", "八卦炉暴走", P, "rare", "power", 1, "self", "回合开始时，获得 6 点蓄力（活力）与 1 张【星尘火花】。",
			[{"type": "register_rule", "rule_id": "bm_m_over", "display_name": "八卦炉暴走", "trigger": "on_turn_start", "duration": "combat", "status_value": 6, "conditions": [], "actions": [{"type": "apply_status", "target": "self", "status": "vigor", "amount": 6}, {"type": "add_card_to_pile", "card_id": "bm_m_spark_tok", "pile": "hand", "count": 1}]}],
			{"innate": true, "description_template": "固有。回合开始时，获得 6 点蓄力与 1 张【星尘火花】。"}),
		_c("bm_m_r03", "逃逸速度", P, "rare", "skill", 1, "self", "抽 3 张牌，获得 2 点能量。消耗。",
			[{"type": "draw", "amount": 3}, {"type": "gain_energy", "amount": 2}],
			{"description_template": "抽 4 张牌，获得 2 点能量。消耗。", "effects": [{"type": "draw", "amount": 4}, {"type": "gain_energy", "amount": 2}]}, true),
		_c("bm_m_r04", "宇宙大爆炸", P, "rare", "attack", 2, "enemy", "造成 {damage} 点伤害，将所有已消耗的【星尘火花】再次打出。消耗。",
			[{"type": "damage", "target": "enemy", "amount": 12}, {"type": "play_exhausted_by_name", "keyword": "星尘火花"}],
			{"description_template": "造成 {damage} 点伤害，将所有已消耗的【星尘火花】再次打出。消耗。", "effects": [{"type": "damage", "target": "enemy", "amount": 16}, {"type": "play_exhausted_by_name", "keyword": "星尘火花"}]}, true),
		_c("bm_m_r05", "星天仪幻想", P, "rare", "skill", 1, "self", "丢弃所有手牌，每弃 1 张便生成 1 张【星尘火花】。",
			[{"type": "discard_hand", "mode": "all"}, {"type": "add_named_card_to_hand", "card_id": "bm_m_spark_tok", "count": {"source": "last_discarded_count"}, "upgraded": false}],
			{"description_template": "丢弃所有手牌，每弃 1 张便生成 1 张【星尘火花+】。", "effects": [{"type": "discard_hand", "mode": "all"}, {"type": "add_named_card_to_hand", "card_id": "bm_m_spark_tok", "count": {"source": "last_discarded_count"}, "upgraded": true}]}),
		_c("bm_m_r06", "魔力无限", P, "rare", "skill", 2, "self", "抽 2 张牌，使所有手牌本回合变为 0 费。消耗。",
			[{"type": "draw", "amount": 2}, {"type": "make_hand_free_turn"}],
			{"cost": 1, "description_template": "抽 2 张牌，使所有手牌本回合变为 0 费。消耗。"}, true),
		_c("bm_m_r07", "超新星坍缩", P, "rare", "power", 1, "self", "每当卡牌被消耗时，获得 1 点力量。",
			[{"type": "register_rule", "rule_id": "bm_m_nova", "display_name": "超新星坍缩", "trigger": "on_card_exhausted", "duration": "combat", "status_value": 1, "conditions": [], "actions": [{"type": "apply_status", "target": "self", "status": "strength", "amount": 1}]}],
			{"innate": true, "description_template": "固有。每当卡牌被消耗时，获得 1 点力量。"}),
		_c("bm_m_r08", "偷天魔星", P, "rare", "skill", 0, "self", "获得 12 点蓄力（活力），借取 1 点能量并透支 1 点。消耗。",
			[{"type": "apply_status", "target": "self", "status": "vigor", "amount": 12}, {"type": "borrow_energy", "amount": 1, "debt": 1}],
			{"description_template": "获得 16 点蓄力（活力），借取 1 点能量并透支 1 点。消耗。", "effects": [{"type": "apply_status", "target": "self", "status": "vigor", "amount": 16}, {"type": "borrow_energy", "amount": 1, "debt": 1}]}, true)
	]


## ==================== 4. 《Downfall》高复杂度 Boss Mod 对照「史莱姆/守护者复合流」(38 张) ====================
static func _build_slime_complex_cards() -> Array[Dictionary]:
	var P: String = "mod_slime_complex"
	var list: Array[Dictionary] = [
		_c("bm_s_goo_tok", "小黏液团", P, "token", "attack", 0, "enemy", "造成 {damage} 点伤害，施加 2 层中毒并获得 2 点格挡。消耗。",
			[{"type": "damage", "target": "enemy", "amount": 3}, {"type": "apply_status", "target": "enemy", "status": "poison", "amount": 2}, {"type": "block", "amount": 2}], {}, true),
		_c("bm_s_split_ooze", "分裂涂抹", P, "starter", "attack", 1, "enemy", "造成 {damage} 点伤害，施加 2 层中毒，生成 1 张【小黏液团】并选择丢弃 1 张手牌。",
			[{"type": "damage", "target": "enemy", "amount": 5}, {"type": "apply_status", "target": "enemy", "status": "poison", "amount": 2}, {"type": "add_card_to_pile", "card_id": "bm_s_goo_tok", "pile": "hand", "count": 1}, {"type": "discard_hand", "mode": "choose", "count": 1}]),
		_c("bm_s_gem_guard", "镶嵌护甲", P, "starter", "skill", 1, "self", "获得 {block} 点格挡与 1 点荆棘；若已有格挡则抽 1 张牌并选择丢弃 1 张手牌。",
			[{"type": "block", "amount": 6}, {"type": "apply_status", "target": "self", "status": "thorns", "amount": 1}, {"type": "draw", "amount": 1}, {"type": "discard_hand", "mode": "choose", "count": 1}])
	]
	# 14 张典型高复杂度白卡（3~4 动作 + 条件 + 频繁镶嵌/手选，模拟社区重度复杂 Mod 的常见通病）
	for i in range(14):
		var cid: String = "bm_s_c%02d" % (i + 1)
		if i % 2 == 0:
			list.append(_c(cid, "黏液嵌击%d" % (i + 1), P, "common", "attack", 1, "enemy",
				"造成 {damage} 点伤害，施加 2 层中毒，抽 1 张牌并选择丢弃 1 张手牌；若目标有中毒再得 3 点格挡。",
				[
					{"type": "damage", "target": "enemy", "amount": 6 + (i % 3)},
					{"type": "apply_status", "target": "enemy", "status": "poison", "amount": 2},
					{"type": "draw", "amount": 1},
					{"type": "discard_hand", "mode": "choose", "count": 1},
					{"type": "conditional", "conditions": [{"type": "target_has_status", "status": "poison", "min": 1}], "then_actions": [{"type": "block", "amount": 3}]}
				]))
		else:
			list.append(_c(cid, "晶体蜷缩%d" % (i + 1), P, "common", "skill", 1, "self",
				"获得 {block} 点格挡，生成 1 张【小黏液团】，获得 1 点活力；若弃牌堆至少 2 张牌再抽 1 张牌。",
				[
					{"type": "block", "amount": 6 + (i % 3)},
					{"type": "add_card_to_pile", "card_id": "bm_s_goo_tok", "pile": "hand", "count": 1},
					{"type": "apply_status", "target": "self", "status": "vigor", "amount": 2},
					{"type": "conditional", "conditions": [{"type": "discard_pile_gte", "min": 2}], "then_actions": [{"type": "draw", "amount": 1}]}
				]))
	# 14 张蓝卡
	for j in range(14):
		var uid: String = "bm_s_u%02d" % (j + 1)
		if j < 5:
			list.append(_c(uid, "宝石核心%d" % (j + 1), P, "uncommon", "power", 1, "self",
				"每当卡牌被消耗或丢弃时，获得 3 点格挡并对随机敌人施加 1 层中毒。",
				[{"type": "register_rule", "rule_id": uid, "display_name": "宝石核心", "trigger": "on_card_exhausted", "duration": "combat", "status_value": 3, "conditions": [], "actions": [{"type": "block", "amount": 3}, {"type": "apply_status", "target": "random_enemy", "status": "poison", "amount": 1}]}]))
		else:
			list.append(_c(uid, "吞噬重压%d" % (j + 1), P, "uncommon", "attack", 1, "enemy",
				"选择消耗 1 张手牌，造成 {damage} 点伤害，施加 1 层易伤与 2 层中毒并抽 1 张牌。",
				[
					{"type": "exhaust_hand", "mode": "choose", "count": 1},
					{"type": "damage", "target": "enemy", "amount": 9 + (j % 4)},
					{"type": "apply_status", "target": "enemy", "status": "vulnerable", "amount": 1},
					{"type": "apply_status", "target": "enemy", "status": "poison", "amount": 2},
					{"type": "draw", "amount": 1}
				]))
	# 8 张金卡
	for k in range(8):
		var rid: String = "bm_s_r%02d" % (k + 1)
		list.append(_c(rid, "史莱姆王形态%d" % (k + 1), P, "rare", "skill", 2, "all_enemies",
			"生成 2 张【小黏液团】，对所有敌人施加 5 层中毒与 2 层虚弱，获得 {block} 点格挡。消耗。",
			[
				{"type": "add_card_to_pile", "card_id": "bm_s_goo_tok", "pile": "hand", "count": 2},
				{"type": "apply_status", "target": "all_enemies", "status": "poison", "amount": 5},
				{"type": "apply_status", "target": "all_enemies", "status": "weak", "amount": 2},
				{"type": "block", "amount": 10}
			], {}, true))
	return list
