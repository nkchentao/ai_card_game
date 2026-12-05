class_name CardRewardService
extends RefCounted

## 战后 5 张奖励卡牌随机生成服务（纯逻辑，确定性种子可复现，零 UI 依赖）：
## - 排除初始基础卡（starter）与不可打出状态牌；
## - Phase 6.3.2 聚类发牌与已见衰减：当传入 CardSynergyService 时，排除基础打击防御后计算中(20)/大(50)聚类，
##   5 张战后奖励固定由【中聚类随机 1 张 + 大聚类随机 2 张 + 全局随机 2 张】构成（商店 6 张则 1 中 + 2 大 + 3 全局）；
## - 全部槽位结合【稀有度出现频率权重 × 本局已出现卡牌衰减系数】随机抽取并去重，保底至少 1 张蓝/金卡，最终打乱展示顺序。

const DEFAULT_REWARD_COUNT: int = 5


static func roll_reward_cards(
		card_db: CardDatabase,
		rng: SeededRNG,
		stage_index: int = 0,
		difficulty_level: int = 3,
		count: int = DEFAULT_REWARD_COUNT,
		deck_ids: Array[String] = [],
		synergy_svc: CardSynergyService = null,
		role_id: String = "",
		record_seen: bool = true
	) -> Array[Dictionary]:
	if synergy_svc != null and synergy_svc.is_loaded() and card_db != null:
		return _roll_tiered_synergy_cards(card_db, rng, stage_index, difficulty_level, count, deck_ids, synergy_svc, role_id, record_seen)
	return _roll_legacy_global_cards(card_db, rng, stage_index, difficulty_level, count)


static func _roll_tiered_synergy_cards(
		card_db: CardDatabase,
		rng: SeededRNG,
		stage_index: int,
		difficulty_level: int,
		count: int,
		deck_ids: Array[String],
		synergy_svc: CardSynergyService,
		role_id: String,
		record_seen: bool = true
	) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var clusters: Dictionary = synergy_svc.compute_tiered_clusters(deck_ids, card_db, role_id)
	var votes: Dictionary = clusters.get("votes", {})
	var small_pool: Array[String] = clusters.get("small", [])
	var medium_pool: Array[String] = clusters.get("medium", [])
	var large_pool: Array[String] = clusters.get("large", [])
	var global_pool: Array[String] = clusters.get("global", [])
	var seen_counts: Dictionary = synergy_svc.get_run_seen_counts()

	# 规划槽位：前 3 席固定由【中聚类随机 1 张 + 大聚类随机 2 张】构成，剩余全部为全局随机
	# 战后 5 选 1 = 1 medium + 2 large + 2 global
	# 商店 6 卡 = 1 medium + 2 large + 3 global（正好一半来自相关性聚类！）
	var slot_plan: Array[String] = []
	var cluster_tiers: Array[String] = ["medium", "large", "large"]
	for i in range(count):
		if i < cluster_tiers.size():
			slot_plan.append(cluster_tiers[i])
		else:
			slot_plan.append("global")

	var upgrade_prob: float = clampf(0.25 + float(stage_index) * 0.10 + float(maxi(0, difficulty_level - 3)) * 0.04, 0.20, 0.72)
	var picked_ids: Dictionary = {}
	var has_high_rarity: bool = false

	for i in range(slot_plan.size()):
		var tier_name: String = slot_plan[i]
		var target_pool: Array[String] = global_pool
		match tier_name:
			"small":
				target_pool = small_pool
			"medium":
				target_pool = medium_pool
			"large":
				target_pool = large_pool
			_:
				target_pool = global_pool

		var force_high: bool = (i == slot_plan.size() - 1 and not has_high_rarity)
		var chosen_def: CardDefinition = CardSynergyService.pick_weighted_card_from_pool(
			target_pool,
			votes,
			card_db,
			rng,
			stage_index,
			difficulty_level,
			picked_ids,
			force_high,
			seen_counts
		)
		# 若该分层池意外耗尽，安全回退到全局池
		if chosen_def == null and tier_name != "global":
			chosen_def = CardSynergyService.pick_weighted_card_from_pool(
				global_pool,
				votes,
				card_db,
				rng,
				stage_index,
				difficulty_level,
				picked_ids,
				force_high,
				seen_counts
			)
		if chosen_def == null:
			break

		picked_ids[chosen_def.id] = true
		if chosen_def.rarity in ["uncommon", "rare", "ancient"]:
			has_high_rarity = true

		var upg_roll: float = rng.randf() if rng != null else randf()
		var is_upg: bool = (upg_roll < upgrade_prob)
		result.append({
			"def": chosen_def,
			"upgraded": is_upg,
			"entry_id": chosen_def.id + ("+" if is_upg else ""),
			"rarity": chosen_def.rarity,
			"source_tier": tier_name
		})

	# 将本批已出现的全部卡牌计入本局已见频次账本，后续奖励与商店自动降低其出现频率
	if record_seen and synergy_svc != null and not result.is_empty():
		var offered_ids: Array[String] = []
		for r_item in result:
			var r_def: CardDefinition = r_item.get("def", null)
			if r_def != null:
				offered_ids.append(r_def.id)
		synergy_svc.record_cards_seen(offered_ids)

	# 打乱展示槽位顺序，让发牌体验自然
	if rng != null and result.size() > 1:
		rng.shuffle_array(result)
	return result


static func _roll_legacy_global_cards(
		card_db: CardDatabase,
		rng: SeededRNG,
		stage_index: int = 0,
		difficulty_level: int = 3,
		count: int = DEFAULT_REWARD_COUNT
	) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if card_db == null:
		return result

	var commons: Array[CardDefinition] = []
	var uncommons: Array[CardDefinition] = []
	var rares: Array[CardDefinition] = []

	for def in card_db.get_all_cards():
		if def.unplayable:
			continue
		if def.rarity in ["starter", "basic", "status", "token"]:
			continue
		match def.rarity:
			"common":
				commons.append(def)
			"uncommon":
				uncommons.append(def)
			"rare", "ancient":
				rares.append(def)
			_:
				commons.append(def)

	var is_elite_or_higher: bool = (stage_index >= 1)
	var rare_prob: float = 0.35 if is_elite_or_higher else 0.23
	var uncommon_prob: float = 0.43 if is_elite_or_higher else 0.42
	rare_prob = clampf(rare_prob + float(maxi(0, difficulty_level - 3)) * 0.03, 0.20, 0.45)

	var upgrade_prob: float = clampf(0.25 + float(stage_index) * 0.10 + float(maxi(0, difficulty_level - 3)) * 0.04, 0.20, 0.72)

	var picked_ids: Dictionary = {}
	var has_high_rarity: bool = false

	for i in range(count):
		var chosen_def: CardDefinition = null
		var force_high: bool = (i == count - 1 and not has_high_rarity)
		var roll: float = rng.randf() if rng != null else randf()

		var bucket_order: Array = []
		if force_high:
			if roll < 0.45:
				bucket_order = [rares, uncommons, commons]
			else:
				bucket_order = [uncommons, rares, commons]
		elif roll < rare_prob:
			bucket_order = [rares, uncommons, commons]
		elif roll < rare_prob + uncommon_prob:
			bucket_order = [uncommons, rares, commons]
		else:
			bucket_order = [commons, uncommons, rares]

		for bucket in bucket_order:
			chosen_def = _pick_unique_from_bucket(bucket, picked_ids, rng)
			if chosen_def != null:
				break

		if chosen_def == null:
			break

		picked_ids[chosen_def.id] = true
		if chosen_def.rarity in ["uncommon", "rare", "ancient"]:
			has_high_rarity = true

		var upg_roll: float = rng.randf() if rng != null else randf()
		var is_upg: bool = (upg_roll < upgrade_prob)
		result.append({
			"def": chosen_def,
			"upgraded": is_upg,
			"entry_id": chosen_def.id + ("+" if is_upg else ""),
			"rarity": chosen_def.rarity,
			"source_tier": "global"
		})

	return result


static func _pick_unique_from_bucket(bucket: Array[CardDefinition], picked_ids: Dictionary, rng: SeededRNG) -> CardDefinition:
	var candidates: Array[CardDefinition] = []
	for d in bucket:
		if not picked_ids.has(d.id):
			candidates.append(d)
	if candidates.is_empty():
		return null
	var idx: int = rng.randi_range(0, candidates.size() - 1) if rng != null else randi_range(0, candidates.size() - 1)
	return candidates[idx]
