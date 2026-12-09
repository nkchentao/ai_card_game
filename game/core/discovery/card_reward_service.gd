class_name CardRewardService
extends RefCounted

## 战后 5 张奖励卡牌随机生成服务（纯逻辑，确定性种子可复现，零 UI 依赖）：
## - 排除初始基础卡（starter）与不可打出状态牌；
## - Phase 6.3.7 聚类发牌与升级稀缺规范：
##   1) 获胜相关性聚类严格只看纯升级版(+)实战模型，且升级版与未升级版视为同一张牌（统一按基础 ID 去重与降权）；
##   2) 聚类卡牌固定只取【中聚类(20)随机 1 张 + 大聚类(50)随机 1 张】（战后 5 选 1 = 1中+1大+3全局；商店 6 张 = 1中+1大+4全局）；
##   3) 大幅降低商店（4%~6%）与战后奖励（3%~12%）中升级版(+)出现的概率，让营火锻造更具策略价值；
## - 全部槽位结合【稀有度出现频率权重 × 本局已出现卡牌衰减系数】随机抽取并去重，保底至少 1 张蓝/金卡，最终打乱展示顺序。

const DEFAULT_REWARD_COUNT: int = 5


static func calc_upgrade_probability(stage_index: int = 0, difficulty_level: int = 3, is_shop: bool = false, rarity: String = "common", encounter_tier: String = "normal") -> float:
	## 已升级卡牌(+)区分度梯度：
	## - 商店：保持 4%~6% 稀缺度；
	## - 普通战后奖励：克制在 2.0%~7.5%，与精英/泉水/Boss 明显拉开区分度；
	## - 精英战 & 泉水宝箱奖励：大幅提升至 18%~36%（高频出现亮眼蓝+/金+！）；
	## - Boss 战奖励：飙升至 32%~55%，给予击败首领极致的强力回报！
	var base_p: float = 0.03
	var cap_p: float = 0.08
	if is_shop:
		base_p = clampf(0.04 + float(maxi(0, difficulty_level - 3)) * 0.005, 0.03, 0.06)
		cap_p = 0.06
	elif encounter_tier == "boss":
		base_p = clampf(0.32 + float(maxi(0, stage_index)) * 0.06 + float(maxi(0, difficulty_level - 3)) * 0.015, 0.30, 0.55)
		cap_p = 0.55
	elif encounter_tier == "elite" or encounter_tier == "treasure":
		base_p = clampf(0.18 + float(maxi(0, stage_index)) * 0.045 + float(maxi(0, difficulty_level - 3)) * 0.012, 0.16, 0.36)
		cap_p = 0.36
	else:
		base_p = clampf(0.020 + float(maxi(0, stage_index)) * 0.014 + float(maxi(0, difficulty_level - 3)) * 0.004, 0.018, 0.075)
		cap_p = 0.075
	var rar_mult: float = 1.0
	match rarity:
		"uncommon":
			rar_mult = 0.95 if encounter_tier in ["elite", "treasure", "boss"] else 0.80
		"rare", "ancient":
			rar_mult = 0.92 if encounter_tier in ["elite", "treasure", "boss"] else 0.60
	return clampf(base_p * rar_mult, 0.012, cap_p)


static func roll_reward_cards(
		card_db: CardDatabase,
		rng: SeededRNG,
		stage_index: int = 0,
		difficulty_level: int = 3,
		count: int = DEFAULT_REWARD_COUNT,
		deck_ids: Array[String] = [],
		synergy_svc: CardSynergyService = null,
		role_id: String = "",
		record_seen: bool = true,
		is_shop: bool = false,
		allowed_pools: Array[String] = [],
		encounter_tier: String = "normal"
	) -> Array[Dictionary]:
	if synergy_svc != null and synergy_svc.is_loaded() and card_db != null:
		return _roll_tiered_synergy_cards(card_db, rng, stage_index, difficulty_level, count, deck_ids, synergy_svc, role_id, record_seen, is_shop, allowed_pools, encounter_tier)
	return _roll_legacy_global_cards(card_db, rng, stage_index, difficulty_level, count, is_shop, allowed_pools, encounter_tier)


static func _roll_tiered_synergy_cards(
		card_db: CardDatabase,
		rng: SeededRNG,
		stage_index: int,
		difficulty_level: int,
		count: int,
		deck_ids: Array[String],
		synergy_svc: CardSynergyService,
		role_id: String,
		record_seen: bool = true,
		is_shop: bool = false,
		allowed_pools: Array[String] = [],
		encounter_tier: String = "normal"
	) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var clusters: Dictionary = synergy_svc.compute_tiered_clusters(deck_ids, card_db, role_id, allowed_pools, true)
	var votes: Dictionary = clusters.get("votes", {})
	var small_pool: Array[String] = clusters.get("small", [])
	var medium_pool: Array[String] = clusters.get("medium", [])
	var large_pool: Array[String] = clusters.get("large", [])
	var xlarge_pool: Array[String] = clusters.get("xlarge", [])
	var xxlarge_pool: Array[String] = clusters.get("xxlarge", [])
	var global_pool: Array[String] = clusters.get("global", [])
	var ranks_map: Dictionary = clusters.get("ranks", {})
	var seen_multipliers: Dictionary = synergy_svc.get_run_seen_multipliers()

	# 规划聚类推荐槽位（严格兑现每档承诺，绝不因已见卡牌取消聚类槽位！）：
	# - 卡牌奖励页（5 张）：第3档(Top 50)×2 + 第4档(Top 80)×1 + 第5档(Top 120)×1 + 完全随机×1（无第2档）
	# - 商店页面（9 张）：第2档(Top 20)×1 + 第3档(Top 50)×2 + 第4档(Top 80)×2 + 第5档(Top 120)×2 + 完全随机×2
	var slot_plan: Array[String] = []
	var shop_9_plan: Array[String] = ["medium", "large", "large", "xlarge", "xlarge", "xxlarge", "xxlarge", "global", "global"]
	var reward_5_plan: Array[String] = ["large", "large", "xlarge", "xxlarge", "global"]
	var active_plan: Array[String] = shop_9_plan if is_shop else reward_5_plan
	for i in range(count):
		if i < active_plan.size():
			slot_plan.append(active_plan[i])
		else:
			slot_plan.append("global")

	var picked_ids: Dictionary = {}
	var high_rarity_count: int = 0
	var rare_count: int = 0
	var eff_tier: String = "normal" if is_shop else encounter_tier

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
			"xlarge":
				target_pool = xlarge_pool
			"xxlarge":
				target_pool = xxlarge_pool
			_:
				target_pool = global_pool

		var rem_slots: int = slot_plan.size() - i
		# 奖励保底机制（严格拉开三档区分度）：
		# - Boss 战：全部 5 张强制稀缺金卡（全金卡盛宴！若聚类池金卡不足则回退全局金卡）；
		# - 精英战 & 泉水宝箱：至少保底 1 张稀缺金卡 + 至少 3 张蓝/金高稀有度牌；
		# - 普通战：不再强保底蓝金，以自然低权重呈现白卡为主、蓝金稀缺的真实尖塔体验！
		var is_elite_tier: bool = (eff_tier == "elite" or eff_tier == "treasure")
		var force_rare: bool = (eff_tier == "boss") or (is_elite_tier and rare_count == 0 and rem_slots <= 1)
		var force_high: bool = force_rare or (is_elite_tier and high_rarity_count < 3 and rem_slots <= (3 - high_rarity_count))

		var chosen_def: CardDefinition = CardSynergyService.pick_weighted_card_from_pool(
			target_pool,
			votes,
			card_db,
			rng,
			stage_index,
			difficulty_level,
			picked_ids,
			force_high,
			seen_multipliers,
			allowed_pools,
			true,
			eff_tier,
			force_rare
		)

		# 若需要强制金卡但目标分层池无剩余金卡，优先从全局池抽取金卡（确保 Boss 全金 & 精英必出金！）
		if (chosen_def == null or (force_rare and chosen_def.rarity != "rare")) and tier_name != "global":
			var global_rare_try: CardDefinition = CardSynergyService.pick_weighted_card_from_pool(
				global_pool,
				votes,
				card_db,
				rng,
				stage_index,
				difficulty_level,
				picked_ids,
				force_high,
				seen_multipliers,
				allowed_pools,
				true,
				eff_tier,
				force_rare
			)
			if global_rare_try != null:
				tier_name = "global"
				chosen_def = global_rare_try

		if chosen_def == null:
			break

		var base_picked_id: String = CardSynergyService.strip_upgrade_suffix(chosen_def.id)
		picked_ids[base_picked_id] = true
		if chosen_def.rarity in ["uncommon", "rare", "ancient"]:
			high_rarity_count += 1
		if chosen_def.rarity in ["rare", "ancient"]:
			rare_count += 1

		var upg_roll: float = rng.randf() if rng != null else randf()
		var card_upg_prob: float = calc_upgrade_probability(stage_index, difficulty_level, is_shop, chosen_def.rarity, eff_tier)
		var is_upg: bool = (upg_roll < card_upg_prob)
		result.append({
			"def": chosen_def,
			"upgraded": is_upg,
			"entry_id": base_picked_id + ("+" if is_upg else ""),
			"rarity": chosen_def.rarity,
			"source_tier": tier_name,
			"synergy_rank": int(ranks_map.get(base_picked_id, 0))
		})

	# 将本批已出现的全部卡牌计入本局已见频次账本（升级与未升级版统一按基础 ID 合并计数），后续奖励与商店自动降低其出现频率
	if record_seen and synergy_svc != null and not result.is_empty():
		var offered_ids: Array[String] = []
		for r_item in result:
			var r_def: CardDefinition = r_item.get("def", null)
			if r_def != null:
				offered_ids.append(CardSynergyService.strip_upgrade_suffix(r_def.id))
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
		count: int = DEFAULT_REWARD_COUNT,
		is_shop: bool = false,
		allowed_pools: Array[String] = [],
		encounter_tier: String = "normal"
	) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if card_db == null:
		return result

	var commons: Array[CardDefinition] = []
	var uncommons: Array[CardDefinition] = []
	var rares: Array[CardDefinition] = []

	for def in card_db.get_all_cards():
		if not CardSynergyService.is_eligible_offer_card(def, allowed_pools):
			continue
		match def.rarity:
			"common":
				commons.append(def)
			"uncommon":
				uncommons.append(def)
			"rare":
				rares.append(def)
			_:
				commons.append(def)

	var eff_tier_l: String = "normal" if is_shop else encounter_tier
	var is_elite_tier_l: bool = (eff_tier_l == "elite" or eff_tier_l == "treasure")
	var rare_prob: float = 1.0 if eff_tier_l == "boss" else (0.44 if is_elite_tier_l else (0.14 if stage_index >= 1 else 0.08))
	var uncommon_prob: float = 0.0 if eff_tier_l == "boss" else (0.44 if is_elite_tier_l else (0.30 if stage_index >= 1 else 0.24))
	if eff_tier_l != "boss":
		rare_prob = clampf(rare_prob + float(maxi(0, difficulty_level - 3)) * 0.02, 0.06, 0.56)

	var picked_ids: Dictionary = {}
	var has_high_rarity: bool = false

	for i in range(count):
		var chosen_def: CardDefinition = null
		var force_high: bool = (is_elite_tier_l and i == count - 1 and not has_high_rarity)
		var roll: float = rng.randf() if rng != null else randf()

		var bucket_order: Array = []
		if eff_tier_l == "boss":
			bucket_order = [rares, uncommons, commons]
		elif force_high:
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
		var card_upg_prob: float = calc_upgrade_probability(stage_index, difficulty_level, is_shop, chosen_def.rarity, eff_tier_l)
		var is_upg: bool = (upg_roll < card_upg_prob)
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
