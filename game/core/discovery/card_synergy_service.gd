class_name CardSynergyService
extends RefCounted

## Phase 5.0 牌对胜率协同聚类 & 三层投票推荐服务（纯逻辑，零 UI 依赖，确定性可复现）：
## 1. 加载离线蒙特卡洛胜率仿真生成的 card_synergy_clusters.json（168 张非基础牌 Top-5 核心胜率聚类 + 6 大涌现角色）；
## 2. 排除最基础的打击与防御（strike / defend / strike_silent / defend_silent），
##    根据玩家当前牌组中所有非基础卡牌的 Top-5 胜率聚类进行投票，动态计算与当前牌组最相关的三层聚类：
##    - small（小聚类：最核心强相关组，硬性保证数量 >= 10 张，默认 12 张）
##    - medium（中聚类：中层流派相关扩展组，默认 28 张）
##    - large（大聚类：广义相关与跨流派强配合组，默认 56 张）
##    - global（全局候选池）
## 3. 在各聚类内结合稀有度（白 / 蓝 / 金不同出现频率权重）与投票相关分抽取不重复卡牌。

const DEFAULT_CLUSTER_PATH: String = "res://data/card_synergy_clusters.json"
const BASIC_EXCLUDED_IDS: Array[String] = ["strike", "defend", "strike_silent", "defend_silent"]

const MIN_SMALL_CLUSTER_SIZE: int = 10
const SMALL_CLUSTER_SIZE: int = 12
const MEDIUM_CLUSTER_SIZE: int = 28
const LARGE_CLUSTER_SIZE: int = 56

var _loaded: bool = false
var _simulation_meta: Dictionary = {}
var _roles: Array[Dictionary] = []
var _roles_by_id: Dictionary = {}
var _card_clusters: Dictionary = {}
var _macro_members: Dictionary = {} # macro_cluster_id -> Array[String]


func load_from_file(path: String = DEFAULT_CLUSTER_PATH) -> bool:
	_loaded = false
	_simulation_meta.clear()
	_roles.clear()
	_roles_by_id.clear()
	_card_clusters.clear()
	_macro_members.clear()

	if not FileAccess.file_exists(path):
		push_error("[CardSynergyService] 聚类数据文件不存在: %s" % path)
		return false

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("[CardSynergyService] 无法打开聚类数据文件: %s" % path)
		return false

	var raw_text: String = file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(raw_text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("[CardSynergyService] JSON 格式非法: %s" % path)
		return false

	var root: Dictionary = parsed
	if root.has("simulation_meta") and root["simulation_meta"] is Dictionary:
		_simulation_meta = (root["simulation_meta"] as Dictionary).duplicate(true)

	var raw_roles: Variant = root.get("roles", [])
	if raw_roles is Array:
		for r_item in raw_roles:
			if r_item is Dictionary:
				var rd: Dictionary = (r_item as Dictionary).duplicate(true)
				var rid: String = str(rd.get("id", ""))
				if not rid.is_empty():
					_roles.append(rd)
					_roles_by_id[rid] = rd

	var raw_cards: Variant = root.get("card_clusters", {})
	if raw_cards is Dictionary:
		for cid_key in (raw_cards as Dictionary).keys():
			var cid: String = str(cid_key)
			var entry: Variant = raw_cards[cid_key]
			if entry is Dictionary:
				var ed: Dictionary = (entry as Dictionary).duplicate(true)
				_card_clusters[cid] = ed
				var mc: String = str(ed.get("macro_cluster", ""))
				if not mc.is_empty():
					if not _macro_members.has(mc):
						_macro_members[mc] = []
					(_macro_members[mc] as Array).append(cid)

	_loaded = not _card_clusters.is_empty() and not _roles.is_empty()
	return _loaded


func is_loaded() -> bool:
	return _loaded


func get_simulation_meta() -> Dictionary:
	return _simulation_meta.duplicate(true)


func get_indexed_card_count() -> int:
	return _card_clusters.size()


func get_roles() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in _roles:
		out.append(r.duplicate(true))
	return out


func get_role(role_id: String) -> Dictionary:
	if _roles_by_id.has(role_id):
		return (_roles_by_id[role_id] as Dictionary).duplicate(true)
	if not _roles.is_empty():
		return _roles[0].duplicate(true)
	return {}


func get_role_starter_deck(role_id: String) -> Array[String]:
	var role: Dictionary = get_role(role_id)
	var out: Array[String] = []
	var raw: Variant = role.get("starter_deck", [])
	if raw is Array:
		for item in raw:
			out.append(str(item))
	return out


func get_card_entry(card_id: String) -> Dictionary:
	var base_id: String = strip_upgrade_suffix(card_id)
	if _card_clusters.has(base_id):
		return (_card_clusters[base_id] as Dictionary).duplicate(true)
	return {}


func get_card_top_cluster(card_id: String) -> Array[Dictionary]:
	var entry: Dictionary = get_card_entry(card_id)
	var out: Array[Dictionary] = []
	var raw: Variant = entry.get("top_synergy", [])
	if raw is Array:
		for item in raw:
			if item is Dictionary:
				out.append((item as Dictionary).duplicate(true))
	return out


static func strip_upgrade_suffix(card_id: String) -> String:
	var s: String = card_id.strip_edges()
	if s.ends_with("+"):
		return s.substr(0, s.length() - 1)
	return s


static func is_basic_excluded_card(card_id: String) -> bool:
	return strip_upgrade_suffix(card_id) in BASIC_EXCLUDED_IDS


static func is_eligible_pool_card(def: CardDefinition) -> bool:
	if def == null or def.unplayable:
		return false
	if def.rarity in ["starter", "basic", "status", "token"]:
		return false
	if is_basic_excluded_card(def.id):
		return false
	return true


func compute_tiered_clusters(
		deck_ids: Array[String],
		card_db: CardDatabase,
		fallback_role_id: String = ""
	) -> Dictionary:
	## 排除基础打击与防御，基于当前牌组所有非基础牌的 Top-5 胜率聚类投票，
	## 生成 small（>=10张）/ medium / large / global 四个层次的相关性候选池。
	var all_candidates: Array[String] = []
	var candidate_set: Dictionary = {}
	if card_db != null:
		for def in card_db.get_all_cards():
			if is_eligible_pool_card(def):
				all_candidates.append(def.id)
				candidate_set[def.id] = true

	var votes: Dictionary = {}
	for cid in all_candidates:
		votes[cid] = 0.0

	# 1. 过滤剔除最基础的打击与防御，收集当前牌组内所有有效非基础卡牌
	var active_deck_cards: Array[String] = []
	var deck_counts: Dictionary = {}
	for raw_id in deck_ids:
		var base_id: String = strip_upgrade_suffix(raw_id)
		if base_id.is_empty() or is_basic_excluded_card(base_id):
			continue
		if _card_clusters.has(base_id) or candidate_set.has(base_id):
			active_deck_cards.append(base_id)
			deck_counts[base_id] = int(deck_counts.get(base_id, 0)) + 1

	# 2. 对每张非基础牌执行聚类投票（1-hop Top-5 核心高权投票 + 2-hop 延展投票 + 同宏观流派共鸣 + 机制标签亲和）
	if not active_deck_cards.is_empty():
		var deck_tag_counts: Dictionary = {}
		for src_id in active_deck_cards:
			var entry: Dictionary = _card_clusters.get(src_id, {})
			var src_macro: String = str(entry.get("macro_cluster", ""))
			var top_list: Array = entry.get("top_synergy", [])
			for rank_idx in range(top_list.size()):
				var partner_item: Variant = top_list[rank_idx]
				if not (partner_item is Dictionary):
					continue
				var pid: String = str((partner_item as Dictionary).get("id", ""))
				var pscore: float = float((partner_item as Dictionary).get("score", 0.5))
				if candidate_set.has(pid):
					# 越靠前的胜率协同伙伴获得越高投票权重
					var rank_mult: float = 1.30 - float(rank_idx) * 0.08
					votes[pid] = float(votes.get(pid, 0.0)) + pscore * 4.2 * rank_mult

				# 2-hop 胜率聚类网络扩散，让小/中聚类结构平滑丰满
				var p_entry: Dictionary = _card_clusters.get(pid, {})
				var p_top: Array = p_entry.get("top_synergy", [])
				for sub_item in p_top:
					if not (sub_item is Dictionary):
						continue
					var sid: String = str((sub_item as Dictionary).get("id", ""))
					var sscore: float = float((sub_item as Dictionary).get("score", 0.4))
					if candidate_set.has(sid) and sid != src_id:
						votes[sid] = float(votes.get(sid, 0.0)) + sscore * 0.52

			# 同宏观流派共鸣投票（支撑中/大聚类流派连贯性）
			if not src_macro.is_empty() and _macro_members.has(src_macro):
				for mid in _macro_members[src_macro]:
					var m_str: String = str(mid)
					if candidate_set.has(m_str):
						votes[m_str] = float(votes.get(m_str, 0.0)) + 1.05

			# 统计机制标签共鸣
			if card_db != null:
				var src_def: CardDefinition = card_db.get_card(src_id)
				if src_def != null:
					for tg in src_def.mechanic_tags:
						deck_tag_counts[tg] = int(deck_tag_counts.get(tg, 0)) + 1

		# 牌组已有高价值组件自身保留适度补齐分，但避免 3 张以上无脑刷屏
		for src_id in deck_counts.keys():
			if candidate_set.has(src_id):
				var cnt: int = int(deck_counts[src_id])
				if cnt == 1:
					votes[src_id] = float(votes.get(src_id, 0.0)) + 1.4
				elif cnt >= 3:
					votes[src_id] = float(votes.get(src_id, 0.0)) * 0.55

		# 机制标签微调加分，精细化区分中/大聚类边界
		if card_db != null and not deck_tag_counts.is_empty():
			for cid in all_candidates:
				var cdef: CardDefinition = card_db.get_card(cid)
				if cdef == null:
					continue
				var tag_bonus: float = 0.0
				for tg in cdef.mechanic_tags:
					if deck_tag_counts.has(tg):
						tag_bonus += minf(0.35 * float(deck_tag_counts[tg]), 1.1)
				if tag_bonus > 0.0:
					votes[cid] = float(votes.get(cid, 0.0)) + tag_bonus
	elif not fallback_role_id.is_empty():
		# 极端情况：牌组只有打击与防御，按所选角色的宏观流派投基准种子票
		var role: Dictionary = get_role(fallback_role_id)
		var r_macro: String = str(role.get("macro_cluster", ""))
		if not r_macro.is_empty() and _macro_members.has(r_macro):
			for mid in _macro_members[r_macro]:
				var m_str: String = str(mid)
				if candidate_set.has(m_str):
					var wr: float = float((_card_clusters.get(m_str, {}) as Dictionary).get("win_rate", 0.5))
					votes[m_str] = 2.5 + wr

	# 叠加微量离线单卡胜率作为平滑排序打破平局依据
	for cid in all_candidates:
		var wr_base: float = float((_card_clusters.get(cid, {}) as Dictionary).get("win_rate", 0.5))
		votes[cid] = float(votes.get(cid, 0.0)) + wr_base * 0.12

	# 按投票总分降序确定性排序
	var ranked: Array[String] = all_candidates.duplicate()
	ranked.sort_custom(func(a: String, b: String) -> bool:
		var va: float = float(votes.get(a, 0.0))
		var vb: float = float(votes.get(b, 0.0))
		if not is_equal_approx(va, vb):
			return va > vb
		return a < b
	)

	var total: int = ranked.size()
	var small_n: int = mini(total, maxi(MIN_SMALL_CLUSTER_SIZE, SMALL_CLUSTER_SIZE))
	var med_end: int = mini(total, small_n + MEDIUM_CLUSTER_SIZE)
	var large_end: int = mini(total, med_end + LARGE_CLUSTER_SIZE)

	var small_pool: Array[String] = []
	var medium_pool: Array[String] = []
	var large_pool: Array[String] = []

	for i in range(total):
		if i < small_n:
			small_pool.append(ranked[i])
		elif i < med_end:
			medium_pool.append(ranked[i])
		elif i < large_end:
			large_pool.append(ranked[i])

	# 安全兜底：若牌库极小导致中/大聚类为空，回退到全部已排序候选池
	if medium_pool.is_empty():
		medium_pool = ranked.duplicate()
	if large_pool.is_empty():
		large_pool = ranked.duplicate()

	return {
		"small": small_pool,
		"medium": medium_pool,
		"large": large_pool,
		"global": ranked,
		"votes": votes,
		"non_basic_count": active_deck_cards.size()
	}


static func calc_rarity_card_weight(rarity: String, stage_index: int = 0, difficulty_level: int = 3) -> float:
	## 单卡稀有度出现频率权重：普通/早期白卡出现频率高、蓝卡适中、金卡稀缺；
	## 随关卡推进（精英/Boss/高难度）蓝卡与金卡相对权重自然上升。
	var is_high_stage: bool = (stage_index >= 1)
	var diff_boost: float = float(maxi(0, difficulty_level - 3)) * 0.08
	match rarity:
		"common":
			return 0.78 if is_high_stage else 1.12
		"uncommon":
			return (0.86 if is_high_stage else 0.72) + diff_boost * 0.4
		"rare", "ancient":
			return (0.58 if is_high_stage else 0.30) + diff_boost
		_:
			return 0.85


static func pick_weighted_card_from_pool(
		pool_ids: Array[String],
		votes: Dictionary,
		card_db: CardDatabase,
		rng: SeededRNG,
		stage_index: int = 0,
		difficulty_level: int = 3,
		picked_ids: Dictionary = {},
		force_high_rarity: bool = false
	) -> CardDefinition:
	## 在指定聚类池内结合【稀有度频率权重 × 相关性票分】抽取 1 张不重复卡牌。
	if card_db == null or pool_ids.is_empty():
		return null

	var candidates: Array[CardDefinition] = []
	var weights: Array[float] = []
	var total_weight: float = 0.0

	for cid in pool_ids:
		if picked_ids.has(cid):
			continue
		var def: CardDefinition = card_db.get_card(cid)
		if not is_eligible_pool_card(def):
			continue
		if force_high_rarity and not (def.rarity in ["uncommon", "rare", "ancient"]):
			continue
		var rar_w: float = calc_rarity_card_weight(def.rarity, stage_index, difficulty_level)
		var v_score: float = clampf(float(votes.get(cid, 0.0)), 0.0, 12.0)
		var rel_mult: float = 1.0 + v_score * 0.10
		var w: float = maxf(0.05, rar_w * rel_mult)
		candidates.append(def)
		weights.append(w)
		total_weight += w

	# 若强制保底高稀有度在当前小池中无匹配，则放宽限制重扫当前池
	if candidates.is_empty() and force_high_rarity:
		return pick_weighted_card_from_pool(pool_ids, votes, card_db, rng, stage_index, difficulty_level, picked_ids, false)

	if candidates.is_empty():
		return null

	var roll: float = (rng.randf() if rng != null else randf()) * total_weight
	var acc: float = 0.0
	for i in range(candidates.size()):
		acc += weights[i]
		if roll <= acc:
			return candidates[i]
	return candidates[candidates.size() - 1]
