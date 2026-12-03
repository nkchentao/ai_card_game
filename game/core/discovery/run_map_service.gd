class_name RunMapService
extends RefCounted

## Phase 3.3 征程单线地图与经济服务（纯逻辑，零 UI 依赖，确定性种子可复现）：
## - 基于 EnemyDatabase.get_encounters() 自动编排 8 个经典《杀戮尖塔》节奏节点：
##   1普通战 → 2精英战 → 3休息处 → 4精英战 → 5神秘商店 → 6精英战 → 7决战休息处 → 8终极BOSS；
## - 统一管理开局金币（99G）、战后金币掉落、休息处回血（30% MaxHP）与商店 6 卡货架生成。

const STARTING_GOLD: int = 99
const BASE_CARD_REMOVE_COST: int = 75
const CARD_REMOVE_STEP_COST: int = 25
const SHOP_HEAL_COST: int = 45
const SHOP_HEAL_AMOUNT: int = 20
const REST_HEAL_RATIO: float = 0.30


static func build_linear_nodes(enemy_db: EnemyDatabase) -> Array[Dictionary]:
	## 构建单线 8 节点完整尖塔路线（战斗节点全部数据驱动自 EnemyDatabase，零硬编码怪物属性）
	var encs: Array[Dictionary] = enemy_db.get_encounters() if enemy_db != null else []
	var nodes: Array[Dictionary] = []

	# 规划：前 2 关战斗 → 休息处 → 第 3 关 → 商店 → 第 4 关 → Boss 前休息处 → 第 5 关 Boss
	var schedule: Array[Dictionary] = [
		{"kind": "combat", "encounter_index": 0},
		{"kind": "combat", "encounter_index": 1},
		{"kind": "rest", "title": "营火休息处", "subtitle": "点燃温暖营火：恢复 30% 最大生命，或锻造升级 1 张卡牌"},
		{"kind": "combat", "encounter_index": 2},
		{"kind": "shop", "title": "地精神秘商店", "subtitle": "消费金币购买强力卡牌、移除冗余基础牌或购入治疗药剂"},
		{"kind": "combat", "encounter_index": 3},
		{"kind": "rest", "title": "决战前休息处", "subtitle": "终极 Boss 战前最后整备：回复生命或锻造升级核心王牌"},
		{"kind": "combat", "encounter_index": 4}
	]

	var node_idx: int = 0
	for item in schedule:
		var kind: String = str(item.get("kind", "combat"))
		if kind == "combat":
			var enc_i: int = int(item.get("encounter_index", 0))
			if enc_i >= encs.size():
				continue
			var enc: Dictionary = encs[enc_i]
			var tier: String = str(enc.get("tier", "normal"))
			var e_ids: Array[String] = enemy_db.get_encounter_enemy_ids(enc_i)
			var portrait: String = ""
			if not e_ids.is_empty():
				var ed: EnemyDefinition = enemy_db.get_enemy(e_ids[0])
				if ed != null:
					portrait = ed.portrait_path
			nodes.append({
				"node_index": node_idx,
				"kind": "combat",
				"tier": tier,
				"encounter_index": enc_i,
				"title": str(enc.get("title", "第 %d 战" % (enc_i + 1))),
				"subtitle": str(enc.get("subtitle", "")),
				"portrait_path": portrait
			})
		elif kind == "rest":
			nodes.append({
				"node_index": node_idx,
				"kind": "rest",
				"tier": "rest",
				"encounter_index": -1,
				"title": str(item.get("title", "营火休息处")),
				"subtitle": str(item.get("subtitle", "")),
				"portrait_path": ""
			})
		elif kind == "shop":
			nodes.append({
				"node_index": node_idx,
				"kind": "shop",
				"tier": "shop",
				"encounter_index": -1,
				"title": str(item.get("title", "神秘商店")),
				"subtitle": str(item.get("subtitle", "")),
				"portrait_path": ""
			})
		node_idx += 1

	return nodes


static func calc_rest_heal_amount(max_hp: int) -> int:
	return maxi(1, int(floor(float(maxi(1, max_hp)) * REST_HEAL_RATIO)))


static func roll_combat_gold_reward(tier: String, difficulty_level: int, rng: SeededRNG) -> int:
	var base_min: int = 18
	var base_max: int = 25
	if tier == "elite":
		base_min = 32
		base_max = 44
	elif tier == "boss":
		base_min = 75
		base_max = 95
	var raw: int = rng.randi_range(base_min, base_max) if rng != null else randi_range(base_min, base_max)
	# 较高难度额外小幅奖励金币
	return raw + maxi(0, difficulty_level - 3) * 4


static func roll_shop_cards(
		card_db: CardDatabase,
		rng: SeededRNG,
		difficulty_level: int = 3,
		count: int = 6
	) -> Array[Dictionary]:
	## 生成商店 6 张在售卡牌（覆盖白/蓝/金，含概率特价或随机升级+，按稀有度合理定价）
	var rolled: Array[Dictionary] = CardRewardService.roll_reward_cards(card_db, rng, 2, difficulty_level, count)
	var stock: Array[Dictionary] = []
	for i in range(rolled.size()):
		var item: Dictionary = rolled[i]
		var rarity: String = str(item.get("rarity", "common"))
		var is_upg: bool = bool(item.get("upgraded", false))
		var price: int = 50
		match rarity:
			"uncommon":
				price = 75
			"rare", "ancient":
				price = 135
			_:
				price = 48
		if is_upg:
			price += 20
		var variance: int = rng.randi_range(-6, 8) if rng != null else 0
		price = maxi(35, price + variance)
		# 第 1 张设「今日特惠 7 折」增加逛店惊喜感
		var on_sale: bool = (i == 0)
		if on_sale:
			price = maxi(28, int(round(float(price) * 0.70)))
		stock.append({
			"def": item["def"],
			"upgraded": is_upg,
			"entry_id": str(item["entry_id"]),
			"rarity": rarity,
			"price": price,
			"on_sale": on_sale,
			"sold": false
		})
	return stock
