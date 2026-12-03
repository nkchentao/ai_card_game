class_name CardRewardService
extends RefCounted

## 战后 5 张奖励卡牌随机生成服务（纯逻辑，确定性种子可复现，零 UI 依赖）：
## - 排除初始基础卡（starter）与不可打出状态牌；
## - 蓝卡（uncommon）与金卡（rare/ancient）拥有较高爽感出现概率，且随精英关/后续关卡进一步提升；
## - 每张奖励卡按关卡与难度动态概率随机生成升级版（+），且保底至少出现 1 张蓝/金卡。

const DEFAULT_REWARD_COUNT: int = 5


static func roll_reward_cards(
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

	# 稀有度权重（提高蓝卡与金卡出率，让好牌高频可见）：
	# 第 1 关（普通怪）：白 35% / 蓝 42% / 金 23%
	# 第 2~4 关（精英怪）：白 22% / 蓝 43% / 金 35%
	var is_elite_or_higher: bool = (stage_index >= 1)
	var rare_prob: float = 0.35 if is_elite_or_higher else 0.23
	var uncommon_prob: float = 0.43 if is_elite_or_higher else 0.42
	# 较高难度额外小幅提升金卡惊喜率
	rare_prob = clampf(rare_prob + float(maxi(0, difficulty_level - 3)) * 0.03, 0.20, 0.45)

	# 随机升级概率（随关卡推进提升，兼顾普通版与升级版混合惊喜感）
	var upgrade_prob: float = clampf(0.25 + float(stage_index) * 0.10 + float(maxi(0, difficulty_level - 3)) * 0.04, 0.20, 0.72)

	var picked_ids: Dictionary = {}
	var has_high_rarity: bool = false

	for i in range(count):
		var chosen_def: CardDefinition = null
		# 若最后一张仍全白，强制保底抽取蓝/金卡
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
			"rarity": chosen_def.rarity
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
