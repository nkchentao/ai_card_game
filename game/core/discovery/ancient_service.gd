class_name AncientService
extends RefCounted

## Phase 21.0：《杀戮尖塔 2》完整先古之民（The Ancients）系统
## 1:1 复刻 STS2 每幕开局先古降临赐福机制：
## - Act 1 开局：必遇【涅奥（Neow · 复活之母）】，提供 2 个免费正向赐福 + 1 个高回报/微代价赐福（带互斥防重叠）；
## - Act 2 开局（击败 Act 1 Boss 后）：随机邂逅【欧洛巴斯 / 佩尔 / 泰兹卡塔拉 / 达尔夫】，治愈生命并三选一先古宝物；
## - Act 3 开局（击败 Act 2 Boss 后）：随机邂逅【诺努佩佩 / 坦克斯 / 瓦库 / 达尔夫】，治愈生命并三选一先古宝物；
## - 所有先古宝物 100% 映射 game/data/sts2_relics.json 中收录的官方 "ancient" 宝物库，零空壳占位。

const NEOW_CONFLICT_PAIRS: Array = [
	["golden_pearl", "cursed_pearl"],
	["precise_scissors", "precarious_shears"],
	["new_leaf", "leafy_poultice"],
	["small_capsule", "large_capsule"],
	["arcane_scroll", "hefty_tablet"]
]

const ANCIENTS_DATA: Dictionary = {
	"neow": {
		"id": "neow",
		"name": "涅奥",
		"title": "复活之母",
		"act_num": 1,
		"color": "#38bdf8",
		"greeting": "「醒来吧，攀塔者……在踏入高塔之前，收下我的复苏赐福。」",
		"positive_pool": [
			"golden_pearl", "lost_coffer", "arcane_scroll", "booming_conch",
			"neows_talisman", "pomander", "precise_scissors", "new_leaf",
			"nutritious_oyster", "phial_holster", "small_capsule", "lava_rock",
			"silken_tress", "radiant_pearl"
		],
		"taxed_pool": [
			"cursed_pearl", "large_capsule", "precarious_shears", "leafy_poultice",
			"hefty_tablet", "neows_sacrifice", "neows_torment", "neows_bones"
		]
	},
	"orobas": {
		"id": "orobas",
		"name": "欧洛巴斯",
		"title": "蜕变古蛇",
		"act_num": 2,
		"color": "#2dd4bf",
		"greeting": "「旧壳已褪，新的力量正在苏醒……挑选一件蜕变遗珍吧。」",
		"pool": [
			"touch_of_orobas", "archaic_tooth", "alchemical_coffer", "driftwood",
			"glass_eye", "sea_glass", "silver_crucible", "sand_castle",
			"electric_shrymp", "prismatic_gem", "fishing_rod", "preserved_fog"
		]
	},
	"pael": {
		"id": "pael",
		"name": "佩尔",
		"title": "血肉吞噬者",
		"act_num": 2,
		"color": "#ef4444",
		"greeting": "「献上你的执念，换取我躯体的一角……弱者才畏惧代价。」",
		"pool": [
			"paels_wing", "paels_claw", "paels_flesh", "paels_tears",
			"paels_horn", "paels_eye", "paels_tooth", "paels_blood",
			"paels_growth", "paels_legion"
		]
	},
	"tezcatara": {
		"id": "tezcatara",
		"name": "泰兹卡塔拉",
		"title": "暖焰编织者",
		"act_num": 2,
		"color": "#f97316",
		"greeting": "「炉火正旺，旅途还长……先喝口热饮，带走这份温暖的庇佑。」",
		"pool": [
			"very_hot_cocoa", "yummy_cookie", "nutritious_soup", "storybook",
			"toasty_mittens", "golden_compass", "pumpkin_candle", "biiig_hug",
			"stone_humidifier", "toy_box", "fiddle"
		]
	},
	"nonupeipe": {
		"id": "nonupeipe",
		"name": "诺努佩佩",
		"title": "织锦夫人",
		"act_num": 3,
		"color": "#ec4899",
		"greeting": "「如此优雅的构筑，理应配得上尖塔最华贵的织锦秘宝。」",
		"pool": [
			"brilliant_scarf", "jewelry_box", "delicate_frond", "fur_coat",
			"looming_fruit", "signet_ring", "beautiful_bracelet", "distinguished_cape",
			"diamond_diadem", "jeweled_mask", "glitter", "kaleidoscope"
		]
	},
	"tanx": {
		"id": "tanx",
		"name": "坦克斯",
		"title": "战刃匠神",
		"act_num": 3,
		"color": "#f59e0b",
		"greeting": "「荣耀大厅的强敌不容姑息！挑一件趁手的神兵，碾碎他们！」",
		"pool": [
			"war_hammer", "meat_cleaver", "spiked_gauntlets", "tri_boomerang",
			"sai", "throwing_axe", "tanxs_whistle", "crossbow",
			"claws", "iron_club", "lead_paperweight"
		]
	},
	"vakuu": {
		"id": "vakuu",
		"name": "瓦库",
		"title": "禁忌收藏家",
		"act_num": 3,
		"color": "#a855f7",
		"greeting": "「这些被封存的禁忌秘典……只有抵达第三幕的强者有资格启封。」",
		"pool": [
			"sere_talon", "music_box", "scroll_boxes", "dusty_tome",
			"massive_scroll", "whispering_earring", "blood_soaked_rose", "blessed_antler",
			"choices_paradox", "seal_of_gold", "lords_parasol", "dowsing_rod"
		]
	},
	"darv": {
		"id": "darv",
		"name": "达尔夫",
		"title": "虚空行商",
		"act_num": 0, # 跨 Act 2 & Act 3 共享先古之民
		"color": "#6366f1",
		"greeting": "「规则就是用来打破的……用一点小小的束缚，换取改写战局的力量吧。」",
		"pool": [
			"runic_pyramid", "snecko_eye", "black_star", "pandoras_box",
			"astrolabe", "empty_cage", "calling_bell", "philosophers_stone",
			"velvet_choker", "ectoplasm", "sozu", "winged_boots"
		]
	}
}


static func calc_ancient_heal(hp: int, max_hp: int, difficulty_level: int = 3) -> int:
	## 对齐 STS2：低难度（Lv.1~2）先古之民回满生命，进阶高难（Lv.3~5）恢复 80% 已损生命
	var missing: int = maxi(0, max_hp - hp)
	if missing <= 0:
		return 0
	if difficulty_level <= 2:
		return missing
	return maxi(1, int(ceil(float(missing) * 0.80)))


static func pick_ancient_for_act(act_num: int, rng: SeededRNG) -> Dictionary:
	if act_num <= 1:
		return (ANCIENTS_DATA["neow"] as Dictionary).duplicate(true)
	var pool_ids: Array[String] = []
	if act_num == 2:
		pool_ids = ["orobas", "pael", "tezcatara", "darv"]
	else:
		pool_ids = ["nonupeipe", "tanx", "vakuu", "darv"]
	var chosen_id: String = pool_ids[rng.randi_range(0, pool_ids.size() - 1)]
	return (ANCIENTS_DATA[chosen_id] as Dictionary).duplicate(true)


static func roll_ancient_encounter(
		act_num: int,
		relic_db: RelicDatabase,
		rng: SeededRNG,
		owned_relic_ids: Array[String],
		deck_ids: Array[String] = [],
		card_db: CardDatabase = null
	) -> Dictionary:
	## 生成完整的单幕先古之民邂逅数据包：
	## {"ancient": Dictionary, "options": Array[Dictionary]}
	var anc: Dictionary = pick_ancient_for_act(act_num, rng)
	var anc_id: String = str(anc.get("id", "neow"))
	var owned_set: Dictionary = {}
	for oid in owned_relic_ids:
		owned_set[oid] = true

	var picked_relics: Array[Dictionary] = []
	var picked_ids: Dictionary = {}

	if anc_id == "neow":
		# 严格对齐 STS2 涅奥发牌：先抽 1 个带代价/高回报选项（第 3 槽），再抽 2 个与之不冲突的正向免费选项！
		var taxed_cands: Array[Dictionary] = _collect_relics_by_ids(anc.get("taxed_pool", []), relic_db, owned_set, picked_ids)
		var taxed_rel: Dictionary = {}
		if not taxed_cands.is_empty():
			taxed_rel = taxed_cands[rng.randi_range(0, taxed_cands.size() - 1)]

		var forbidden: Dictionary = {}
		if not taxed_rel.is_empty():
			var tid: String = str(taxed_rel.get("id", ""))
			forbidden[tid] = true
			for pair in NEOW_CONFLICT_PAIRS:
				if pair is Array and (pair as Array).has(tid):
					for p_id in (pair as Array):
						forbidden[str(p_id)] = true

		var pos_cands: Array[Dictionary] = _collect_relics_by_ids(anc.get("positive_pool", []), relic_db, owned_set, forbidden)
		rng.shuffle_array(pos_cands)
		for i in range(mini(2, pos_cands.size())):
			picked_relics.append(pos_cands[i])
			picked_ids[str(pos_cands[i].get("id", ""))] = true
		if not taxed_rel.is_empty():
			picked_relics.append(taxed_rel)
			picked_ids[str(taxed_rel.get("id", ""))] = true
	else:
		# 对齐《杀戮尖塔 2》跨幕先古之民成长保障：Act 2 / Act 3 至少保底 1 槽能量/核心引擎先古宝物（避免全程 3 费硬打终局 Boss）
		var cands: Array[Dictionary] = _collect_relics_by_ids(anc.get("pool", []), relic_db, owned_set, picked_ids)
		var engine_cands: Array[Dictionary] = []
		var normal_cands: Array[Dictionary] = []
		for cr in cands:
			if _is_ancient_engine_relic(cr):
				engine_cands.append(cr)
			else:
				normal_cands.append(cr)
		if not engine_cands.is_empty():
			rng.shuffle_array(engine_cands)
			picked_relics.append(engine_cands[0])
			picked_ids[str(engine_cands[0].get("id", ""))] = true
			for ei_rem in range(1, engine_cands.size()):
				normal_cands.append(engine_cands[ei_rem])
		rng.shuffle_array(normal_cands)
		for nr in normal_cands:
			if picked_relics.size() >= 3:
				break
			picked_relics.append(nr)
			picked_ids[str(nr.get("id", ""))] = true

	# 若不足 3 件则从全量先古宝物池补齐（绝不空槽！）
	if picked_relics.size() < 3 and relic_db != null:
		var excl: Array[String] = owned_relic_ids.duplicate()
		for k in picked_ids.keys():
			excl.append(str(k))
		var extras: Array[Dictionary] = relic_db.roll_boss_relic_choices(rng, excl, 3 - picked_relics.size(), deck_ids, card_db)
		for ex in extras:
			picked_relics.append(ex)

	var options: Array[Dictionary] = []
	for rel in picked_relics:
		var rar_s: String = str(rel.get("rarity", "ancient"))
		options.append({
			"id": str(rel.get("id", "")),
			"title": str(rel.get("name", "先古宝物")),
			"desc": "[%s · %s]\n%s" % [str(anc.get("name", "先古之民")), RelicDatabase.get_rarity_label(rar_s), str(rel.get("description", ""))],
			"color": str(rel.get("color", anc.get("color", "#e879f9"))),
			"relic": rel
		})

	return {
		"ancient": anc,
		"options": options
	}


static func _is_ancient_engine_relic(rel: Dictionary) -> bool:
	var rid: String = str(rel.get("id", ""))
	if rid in ["runic_pyramid", "snecko_eye", "brilliant_scarf", "prismatic_gem", "pumpkin_candle", "paels_flesh", "spiked_gauntlets", "velvet_choker", "sozu", "ectoplasm", "philosophers_stone", "whispering_earring", "blood_soaked_rose", "blessed_antler", "seal_of_gold"]:
		return true
	var eff: Variant = rel.get("effects", {})
	if eff is Dictionary:
		var ed: Dictionary = eff as Dictionary
		if int(ed.get("turn_start_energy", 0)) > 0 or int(ed.get("pickup_max_energy", 0)) > 0:
			return true
		if ed.get("turn_start_energy_every_n", null) is Dictionary or ed.get("turn_start_energy_from_turn", null) is Dictionary:
			return true
	return false


static func _collect_relics_by_ids(raw_ids: Variant, relic_db: RelicDatabase, owned_set: Dictionary, exclude_set: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if relic_db == null or not (raw_ids is Array):
		return out
	for rid_v in (raw_ids as Array):
		var rid: String = str(rid_v)
		if owned_set.has(rid) or exclude_set.has(rid):
			continue
		var r: Dictionary = relic_db.get_relic(rid)
		if not r.is_empty():
			out.append(r)
	return out
