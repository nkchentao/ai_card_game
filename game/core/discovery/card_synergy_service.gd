class_name CardSynergyService
extends RefCounted

## Phase 6.3.7 纯净去伪协同整体卡组聚类引擎（纯逻辑，零 UI 依赖，确定性可复现，100% 跨职业开放）：
## 1. 加载离线真战斗引擎生成的 card_synergy_clusters.json（严格只基于纯升级版(+) 160,000 场真战建模）：
##    - 完整 N×N 双向去 Hub 纯净净协同矩阵（Log-Odds 超加性 + Wald 显著性门控 + Mutual-Z 去强牌枢纽偏置）；
##    - 每张牌的 12 维【纯净高胜率构筑潜空间向量】embeddings；
##    - 单卡真实实战综合分与胜率基准（仅空卡组兜底用，日常推荐零单卡强度霸榜偏置）；
## 2. 将玩家当前整套卡组（排除最基础 4 张打击/防御）作为一个整体评估：
##    - 升级版(+)与未升级版 100% 视为同一张牌，统一归并为基础 ID 并映射至纯升级版获胜相关性聚类模型检索；
##    - 保留核心能力/金卡的更高构筑意图权重，抑制同名牌多拷贝垄断；
##    - 实时计算全牌库每张候选牌 c 对「当前整套卡组 D 获胜」的纯净机制协同相关性：
##      DeckWinSynergy(c | D) = 0.45 * 去Hub全卡组稠密净协同均值
##                            + 0.30 * 核心引擎 Top-2 强共鸣
##                            + 0.25 * 整体卡组纯净套路潜空间余弦相似度
##                            - 过量重复冗余衰减
## 3. 按整套卡组胜率相关性降序，采用【逐层嵌套包含】划分为三层：
##    - small（小聚类）：排名前 10 张（硬保底 >= 10 张）
##    - medium（中聚类）：排名前 20 张（包含小聚类，发牌阶段自动去重）
##    - large（大聚类）：排名前 50 张（包含小/中聚类，发牌阶段自动去重）
##    - global（全局候选池）：全牌库全部有效非基础牌

const DEFAULT_CLUSTER_PATH: String = "res://data/card_synergy_clusters.json"
const MODE2_CLUSTER_PATH: String = "res://data/card_synergy_clusters_mode2.json"
const CLASSIC_ROLES_PATH: String = "res://data/classic_roles.json"
const BASIC_EXCLUDED_IDS: Array[String] = [
	"strike", "defend",
	"strike_silent", "defend_silent",
	"strike_defect", "defend_defect",
	"strike_regent", "defend_regent",
	"strike_necrobinder", "defend_necrobinder",
	"strike_fool", "defend_fool",
	"strike_cultist", "defend_cultist",
	"strike_engineer", "defend_engineer",
	"strike_runesmith", "defend_runesmith",
	"strike_gambler", "defend_gambler",
	"strike_prophet", "defend_prophet",
	"strike_geowalker", "defend_geowalker",
	"m2_sb_strike", "m2_sb_defend"
]
const ALL_PLAYABLE_POOLS: Array[String] = [
	"ironclad", "silent", "defect", "regent", "necrobinder",
	"fool", "cultist", "engineer", "runesmith", "gambler", "prophet", "geowalker"
]
# 《杀戮尖塔 2》五大核心初始角色全融合卡池（铁甲战士 / 静默猎手 / 故障机器人 / 储君 / 亡灵契约师）
const STS2_FIVE_POOLS: Array[String] = [
	"ironclad", "silent", "defect", "regent", "necrobinder"
]
# 全 12 职业合集常量（供套牌模式自由构筑与全库协同分析使用）
const STANDARD_ALLOWED_POOLS: Array[String] = [
	"ironclad", "silent", "defect", "regent", "necrobinder",
	"fool", "cultist", "engineer", "runesmith", "gambler", "prophet", "geowalker"
]
# Phase 19.0：标准模式二（全新单精品原创角色【剑匣剑尊 · 藏锋】62 张四机制混搭套牌，与标准模式一及套牌模式 100% 物理隔离！）
const MODE2_ALLOWED_POOLS: Array[String] = ["mode2_swordbox"]
const MODE2_ROLE_POOL_MAP: Dictionary = {
	"m2_role_swordbox": ["mode2_swordbox"]
}
const CLASSIC_ROLE_POOL_MAP: Dictionary = {
	"classic_ironclad": ["ironclad"],
	"classic_silent": ["silent"],
	"classic_defect": ["defect"],
	"classic_regent": ["regent"],
	"classic_necrobinder": ["necrobinder"],
	"classic_fool": ["fool"],
	"classic_cultist": ["cultist"],
	"classic_engineer": ["engineer"],
	"classic_runesmith": ["runesmith"],
	"classic_gambler": ["gambler"],
	"classic_prophet": ["prophet"],
	"classic_geowalker": ["geowalker"]
}


static func is_mode2_pool(pool_name: String) -> bool:
	return pool_name.begins_with("mode2")


static func get_allowed_pools_for_mode2_role(role_id: String) -> Array[String]:
	if MODE2_ROLE_POOL_MAP.has(role_id):
		var out_p: Array[String] = []
		for p_it in MODE2_ROLE_POOL_MAP[role_id]:
			out_p.append(str(p_it))
		return out_p
	return MODE2_ALLOWED_POOLS.duplicate()


static func get_allowed_pools_for_classic_role(role_id: String) -> Array[String]:
	if CLASSIC_ROLE_POOL_MAP.has(role_id):
		var out_c: Array[String] = []
		for p_c in CLASSIC_ROLE_POOL_MAP[role_id]:
			out_c.append(str(p_c))
		return out_c
	var clean_pool: String = role_id.trim_prefix("classic_")
	if ALL_PLAYABLE_POOLS.has(clean_pool):
		return [clean_pool]
	return STS2_FIVE_POOLS.duplicate()


static func get_standard_mode1_pools(role_id: String = "") -> Array[String]:
	## 标准模式一（含「原有角色」与「聚类角色」）统一全英雄融合发牌池：
	## - 核心开放《杀戮尖塔 2》全部 5 大初始角色（铁甲战士 / 静默猎手 / 故障机器人 / 储君 / 亡灵契约师）跨职业协同发牌；
	## - 若玩家额外选用第 6~12 位扩展 Mod 角色开局，则在 5 大核心池基础上并入其自身原职业池，确保机制完整且可跨职业融合！
	var pools: Array[String] = STS2_FIVE_POOLS.duplicate()
	if not role_id.is_empty():
		var own_pools: Array[String] = []
		if CLASSIC_ROLE_POOL_MAP.has(role_id):
			for p0 in CLASSIC_ROLE_POOL_MAP[role_id]:
				own_pools.append(str(p0))
		else:
			var clean_p: String = role_id.trim_prefix("classic_")
			if ALL_PLAYABLE_POOLS.has(clean_p):
				own_pools.append(clean_p)
		for op in own_pools:
			if not pools.has(op):
				pools.append(op)
	return pools
# 当前策略：先将全部 20 张多人联机专属协作卡牌从所有奖励、商店与自动生牌范畴中彻底剔除（仅保留资产以便后续按需启用）
const COOP_ALLOWED_POOLS: Array[String] = [
	"ironclad", "silent", "defect", "regent", "necrobinder",
	"fool", "cultist", "engineer", "runesmith", "gambler", "prophet", "geowalker"
]

const MIN_SMALL_CLUSTER_SIZE: int = 10
const SMALL_CLUSTER_SIZE: int = 10    # 第 1 档：Top 10
const MEDIUM_CLUSTER_SIZE: int = 20   # 第 2 档：Top 20（含第 1 档）
const LARGE_CLUSTER_SIZE: int = 50    # 第 3 档：Top 50（含前 2 档）
const XLARGE_CLUSTER_SIZE: int = 80   # 第 4 档：Top 80（含前 3 档）
const XXLARGE_CLUSTER_SIZE: int = 120 # 第 5 档：Top 120（含前 4 档）

# 唯一二元开关能力牌（引擎内以 get_status(...) > 0 布尔判定，第 2 张 100% 无叠加收益、纯占费用与抽牌位）
const UNIQUE_NON_STACK_POWERS: Array[String] = [
	"barricade", "corruption", "well_laid_plans", "unmovable",
	"reaper_form", "feral", "tracking", "hellraiser",
	"master_planner", "forbidden_grimoire"
]

const RECENT_OFFER_WINDOW: int = 5    # 滑动统计最近 5 次选牌（含商店与战后奖励），按近期出现频次指数级降权
const SEEN_COOLDOWN_ROUNDS: int = RECENT_OFFER_WINDOW # 兼容旧常量引用

var _loaded: bool = false
var _simulation_meta: Dictionary = {}
var _roles: Array[Dictionary] = []
var _roles_by_id: Dictionary = {}
var _card_clusters: Dictionary = {}
var _run_seen_card_counts: Dictionary = {} # 本局已出现卡牌累计频次统计：base_card_id -> count
var _run_offer_step: int = 0 # 本局已结算的奖励/商店选牌轮次时钟（每次 record_cards_seen +1）
var _run_card_last_seen_step: Dictionary = {} # 本局每张牌最近一次出现时的选牌轮次：base_card_id -> step
var _run_recent_offer_history: Array[Array] = [] # 最近 5 次选牌（含商店+奖励）每轮出现的去重基础卡 ID 列表
var _macro_members: Dictionary = {} # 保留兼容角色展示，不再用于硬投票

# Phase 6.0 全量稠密净协同矩阵与 12 维高胜率构筑潜空间向量
var _matrix_ids: Array[String] = []
var _matrix_id_to_idx: Dictionary = {}
var _synergy_matrix: Array = [] # Array[PackedFloat32Array]
var _embeddings: Dictionary = {} # card_id -> PackedFloat32Array
var _embed_dim: int = 0
var _global_mean_wr: float = 0.45
var _global_mean_score: float = 45.0
var _mechanic_role_cache: Dictionary = {} # card_id -> {"provides": Dictionary, "requires_only": Dictionary}


func load_from_file(path: String = DEFAULT_CLUSTER_PATH) -> bool:
	_loaded = false
	_simulation_meta.clear()
	_roles.clear()
	_roles_by_id.clear()
	_card_clusters.clear()
	_macro_members.clear()
	_matrix_ids.clear()
	_matrix_id_to_idx.clear()
	_synergy_matrix.clear()
	_embeddings.clear()
	_embed_dim = 0
	_global_mean_wr = 0.45
	_global_mean_score = 45.0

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
		var gbase: Variant = _simulation_meta.get("global_baseline", {})
		if gbase is Dictionary:
			_global_mean_wr = float((gbase as Dictionary).get("mean_win_rate", 0.45))
			_global_mean_score = float((gbase as Dictionary).get("mean_battle_score", 45.0))

	var raw_roles: Variant = root.get("roles", [])
	if raw_roles is Array:
		for r_item in raw_roles:
			if r_item is Dictionary:
				var rd: Dictionary = (r_item as Dictionary).duplicate(true)
				var rid: String = str(rd.get("id", ""))
				if not rid.is_empty():
					if str(rd.get("portrait_path", "")).is_empty() and rid.begins_with("m2_role_"):
						var suf: String = rid.replace("m2_role_", "")
						rd["portrait_path"] = "res://assets/art/heroes_mode2/hero_m2_%s.svg" % suf
					_roles.append(rd)
					_roles_by_id[rid] = rd

	var raw_cards: Variant = root.get("card_clusters", {})
	var score_sum: float = 0.0
	var wr_sum: float = 0.0
	var card_cnt: int = 0
	if raw_cards is Dictionary:
		for cid_key in (raw_cards as Dictionary).keys():
			var cid: String = str(cid_key)
			var entry: Variant = raw_cards[cid_key]
			if entry is Dictionary:
				var ed: Dictionary = (entry as Dictionary).duplicate(true)
				_card_clusters[cid] = ed
				score_sum += float(ed.get("battle_score", 45.0))
				wr_sum += float(ed.get("win_rate", 0.45))
				card_cnt += 1
				var mc: String = str(ed.get("macro_cluster", ""))
				if not mc.is_empty():
					if not _macro_members.has(mc):
						_macro_members[mc] = []
					(_macro_members[mc] as Array).append(cid)
	if card_cnt > 0 and not _simulation_meta.has("global_baseline"):
		_global_mean_score = score_sum / float(card_cnt)
		_global_mean_wr = wr_sum / float(card_cnt)

	# 加载 Phase 6.0 完整稠密净协同矩阵（×1000 量化还原，兼容 matrix_card_ids / synergy_matrix_x1000）
	var raw_mids: Variant = root.get("matrix_ids", root.get("matrix_card_ids", []))
	var raw_mat: Variant = root.get("synergy_matrix", root.get("synergy_matrix_x1000", []))
	if raw_mids is Array and raw_mat is Array and (raw_mids as Array).size() > 0 and (raw_mat as Array).size() == (raw_mids as Array).size():
		var n: int = (raw_mids as Array).size()
		for i in range(n):
			var mid: String = str((raw_mids as Array)[i])
			_matrix_ids.append(mid)
			_matrix_id_to_idx[mid] = i
		for i in range(n):
			var row_raw: Variant = (raw_mat as Array)[i]
			var row_vec := PackedFloat32Array()
			row_vec.resize(n)
			if row_raw is Array:
				var r_arr: Array = row_raw
				var lim: int = mini(n, r_arr.size())
				for j in range(lim):
					row_vec[j] = float(r_arr[j]) * 0.001
			_synergy_matrix.append(row_vec)
	else:
		# 优雅降级：若加载旧版 Schema v5.6，仅从 top_synergy 构造稀疏对称矩阵兜底
		_build_fallback_matrix_from_top_synergy()

	# 加载 12 维高胜率构筑潜空间向量（兼容 card_embeddings）
	var raw_emb: Variant = root.get("embeddings", root.get("card_embeddings", {}))
	if raw_emb is Dictionary:
		for k in (raw_emb as Dictionary).keys():
			var ev: Variant = raw_emb[k]
			if ev is Array and not (ev as Array).is_empty():
				var arr: Array = ev
				var pvec := PackedFloat32Array()
				pvec.resize(arr.size())
				for d in range(arr.size()):
					pvec[d] = float(arr[d])
				_embeddings[str(k)] = pvec
				if _embed_dim == 0:
					_embed_dim = arr.size()

	_loaded = not _card_clusters.is_empty() and not _roles.is_empty()
	return _loaded


func load_classic_roles_override(path: String = CLASSIC_ROLES_PATH) -> bool:
	## 复用已加载的 12 职业 796×796 协同矩阵，仅将角色表切换为 12 位原版/Mod 复刻原有角色（供「标准模式一 · 原有角色」使用）
	if not FileAccess.file_exists(path):
		push_error("[CardSynergyService] 原有角色配置文件不存在: %s" % path)
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var raw_txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw_txt)
	if not (parsed is Dictionary):
		return false
	var raw_roles: Variant = (parsed as Dictionary).get("roles", [])
	if not (raw_roles is Array) or (raw_roles as Array).is_empty():
		return false
	_roles.clear()
	_roles_by_id.clear()
	for r_item in (raw_roles as Array):
		if r_item is Dictionary:
			var rd: Dictionary = (r_item as Dictionary).duplicate(true)
			var rid: String = str(rd.get("id", ""))
			if not rid.is_empty():
				_roles.append(rd)
				_roles_by_id[rid] = rd
	_loaded = not _card_clusters.is_empty() and not _roles.is_empty()
	return not _roles.is_empty()


func _build_fallback_matrix_from_top_synergy() -> void:
	var keys: Array = _card_clusters.keys()
	keys.sort()
	var n: int = keys.size()
	for i in range(n):
		var cid: String = str(keys[i])
		_matrix_ids.append(cid)
		_matrix_id_to_idx[cid] = i
		var row_vec := PackedFloat32Array()
		row_vec.resize(n)
		_synergy_matrix.append(row_vec)
	for i in range(n):
		var cid: String = _matrix_ids[i]
		var top_list: Variant = (_card_clusters[cid] as Dictionary).get("top_synergy", [])
		if top_list is Array:
			for it in (top_list as Array):
				if it is Dictionary:
					var pid: String = str((it as Dictionary).get("id", ""))
					if _matrix_id_to_idx.has(pid):
						var j: int = int(_matrix_id_to_idx[pid])
						var val: float = float((it as Dictionary).get("raw_lift", 0.3))
						(_synergy_matrix[i] as PackedFloat32Array)[j] = maxf((_synergy_matrix[i] as PackedFloat32Array)[j], val)
						(_synergy_matrix[j] as PackedFloat32Array)[i] = maxf((_synergy_matrix[j] as PackedFloat32Array)[i], val)


func is_loaded() -> bool:
	return _loaded


func has_dense_matrix() -> bool:
	return not _synergy_matrix.is_empty() and _matrix_ids.size() == _synergy_matrix.size()


func get_simulation_meta() -> Dictionary:
	return _simulation_meta.duplicate(true)


func is_upgraded_only_model() -> bool:
	## 校验获胜相关性聚类是否严格只基于纯升级版(+)真战仿真数据建模
	return bool(_simulation_meta.get("upgraded_only_simulation", false))


func get_indexed_card_count() -> int:
	return _card_clusters.size()


func reset_run_seen_cards() -> void:
	## 开启新局时清零本局奖励与商店已出现卡牌账本与最近 5 次选牌滑动窗口
	_run_seen_card_counts.clear()
	_run_card_last_seen_step.clear()
	_run_recent_offer_history.clear()
	_run_offer_step = 0


func record_cards_seen(card_ids: Array) -> void:
	## 记录一次选牌（战后奖励或商店货架）中展示过的卡牌：推进选牌轮次 +1，并维护最近 5 次选牌滑动窗口（单轮同卡按基础 ID 去重）
	_run_offer_step += 1
	var unique_batch: Array[String] = []
	var seen_in_batch: Dictionary = {}
	for raw_id in card_ids:
		var base_id: String = strip_upgrade_suffix(str(raw_id))
		if base_id.is_empty():
			continue
		_run_seen_card_counts[base_id] = int(_run_seen_card_counts.get(base_id, 0)) + 1
		_run_card_last_seen_step[base_id] = _run_offer_step
		if not seen_in_batch.has(base_id):
			seen_in_batch[base_id] = true
			unique_batch.append(base_id)
	_run_recent_offer_history.append(unique_batch)
	while _run_recent_offer_history.size() > RECENT_OFFER_WINDOW:
		_run_recent_offer_history.pop_front()


func get_seen_card_count(card_id: String) -> int:
	var base_id: String = strip_upgrade_suffix(card_id)
	return int(_run_seen_card_counts.get(base_id, 0))


func get_recent_seen_count(card_id: String) -> int:
	## 返回该卡牌在最近 5 次选牌（含商店与卡牌奖励）中出现的次数（0 ~ 5）
	var base_id: String = strip_upgrade_suffix(card_id)
	if base_id.is_empty():
		return 0
	var cnt: int = 0
	for batch in _run_recent_offer_history:
		if (batch as Array).has(base_id):
			cnt += 1
	return cnt


func get_run_offer_step() -> int:
	return _run_offer_step


func get_card_rounds_since_seen(card_id: String) -> int:
	## 返回即将到来的下一轮选牌距离该卡牌上次出现的间隔轮次（0 表示从未见过；1 表示刚在上 1 次选牌出现过）
	var base_id: String = strip_upgrade_suffix(card_id)
	if not _run_card_last_seen_step.has(base_id):
		return 0
	var last_step: int = int(_run_card_last_seen_step[base_id])
	return maxi(1, (_run_offer_step + 1) - last_step)


func get_run_seen_counts() -> Dictionary:
	return _run_seen_card_counts.duplicate()


func get_run_recent_seen_counts() -> Dictionary:
	## 汇总最近 5 次选牌（含商店+奖励）中每张卡牌的出现频次：base_card_id -> count (1..5)
	var out: Dictionary = {}
	for batch in _run_recent_offer_history:
		for raw_id in (batch as Array):
			var base_id: String = str(raw_id)
			if not base_id.is_empty():
				out[base_id] = int(out.get(base_id, 0)) + 1
	return out


func get_run_seen_multipliers() -> Dictionary:
	## 按最近 5 次选牌（含商店与卡牌奖励）中的出现频次计算展现降权乘数：
	## - 未在最近 5 次出现（0 次）：不在表内（默认 1.00 原频率）
	## - 出现次数越多降权越狠（1次=0.35 / 2次=0.12 / 3次=0.04 / 4次=0.015 / 5次=0.005），仍保持非零随机出现概率！
	var recent_counts: Dictionary = get_run_recent_seen_counts()
	var out: Dictionary = {}
	for k in recent_counts.keys():
		var base_id: String = str(k)
		var rcnt: int = int(recent_counts[k])
		var mult: float = calc_recent_seen_frequency_multiplier(rcnt)
		if mult < 0.999:
			out[base_id] = mult
	return out


func get_run_seen_snapshot() -> Dictionary:
	var hist_copy: Array = []
	for batch in _run_recent_offer_history:
		hist_copy.append((batch as Array).duplicate())
	return {
		"offer_step": _run_offer_step,
		"last_seen": _run_card_last_seen_step.duplicate(),
		"counts": _run_seen_card_counts.duplicate(),
		"recent_history": hist_copy
	}


func restore_run_seen_counts(snapshot: Dictionary) -> void:
	## 房间重玩/回滚时精确还原进房前的已见卡牌账本与最近 5 次选牌滑动窗口（兼容旧版快照格式）
	_run_seen_card_counts.clear()
	_run_card_last_seen_step.clear()
	_run_recent_offer_history.clear()
	_run_offer_step = 0
	if snapshot.has("offer_step") and snapshot.has("last_seen"):
		_run_offer_step = maxi(0, int(snapshot.get("offer_step", 0)))
		var ls_raw: Variant = snapshot.get("last_seen", {})
		if ls_raw is Dictionary:
			for k in (ls_raw as Dictionary).keys():
				var base_id: String = strip_upgrade_suffix(str(k))
				var st_v: int = int((ls_raw as Dictionary)[k])
				if not base_id.is_empty() and st_v > 0:
					_run_card_last_seen_step[base_id] = st_v
		var cnt_raw: Variant = snapshot.get("counts", {})
		if cnt_raw is Dictionary:
			for k in (cnt_raw as Dictionary).keys():
				var base_id: String = strip_upgrade_suffix(str(k))
				var v: int = int((cnt_raw as Dictionary)[k])
				if not base_id.is_empty() and v > 0:
					_run_seen_card_counts[base_id] = v
		var hist_raw: Variant = snapshot.get("recent_history", [])
		if hist_raw is Array:
			for b_raw in (hist_raw as Array):
				if b_raw is Array:
					var b_clean: Array[String] = []
					for bid in (b_raw as Array):
						var s: String = strip_upgrade_suffix(str(bid))
						if not s.is_empty() and not b_clean.has(s):
							b_clean.append(s)
					_run_recent_offer_history.append(b_clean)
			while _run_recent_offer_history.size() > RECENT_OFFER_WINDOW:
				_run_recent_offer_history.pop_front()
		return
	var legacy_batch: Array[String] = []
	for k in snapshot.keys():
		var base_id: String = strip_upgrade_suffix(str(k))
		var v: int = int(snapshot[k])
		if not base_id.is_empty() and v > 0:
			_run_seen_card_counts[base_id] = v
			_run_card_last_seen_step[base_id] = 1
			if not legacy_batch.has(base_id):
				legacy_batch.append(base_id)
	if not legacy_batch.is_empty():
		_run_offer_step = 1
		_run_recent_offer_history.append(legacy_batch)


static func calc_recent_seen_frequency_multiplier(recent_count: int) -> float:
	## 最近 5 次选牌（含商店+奖励）已出现频次降权曲线：
	## - 仍保留随机出现频率，不硬性封禁；
	## - 近期出现次数越多，降权越狠、再现概率越低；滑出最近 5 次窗口后自动恢复 1.00 原频率！
	##   0 次 -> 1.000
	##   1 次 -> 0.350
	##   2 次 -> 0.120
	##   3 次 -> 0.040
	##   4 次 -> 0.015
	##   5+次 -> 0.005
	if recent_count <= 0:
		return 1.0
	match recent_count:
		1:
			return 0.35
		2:
			return 0.12
		3:
			return 0.04
		4:
			return 0.015
		_:
			return 0.005


static func calc_seen_cooldown_multiplier(recent_count: int) -> float:
	## 兼容别名：统一委托给最近 5 次选牌频次降权曲线 calc_recent_seen_frequency_multiplier()
	return calc_recent_seen_frequency_multiplier(recent_count)


static func calc_seen_frequency_multiplier(recent_count: int) -> float:
	## 兼容别名：统一委托给最近 5 次选牌频次降权曲线 calc_recent_seen_frequency_multiplier()
	return calc_recent_seen_frequency_multiplier(recent_count)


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


func get_card_xlarge_cluster(card_id: String, limit: int = XLARGE_CLUSTER_SIZE) -> Array[Dictionary]:
	## 返回单张牌基于 411×411 稠密胜率净协同矩阵计算出的相关性最强 Top-80【第 4 档 / 超大聚类】列表：[{id, score}]
	var base_id: String = strip_upgrade_suffix(card_id)
	var out: Array[Dictionary] = []
	if base_id.is_empty() or not _matrix_id_to_idx.has(base_id):
		return out
	var row_idx: int = int(_matrix_id_to_idx[base_id])
	if row_idx < 0 or row_idx >= _synergy_matrix.size():
		return out
	var row_vec: PackedFloat32Array = _synergy_matrix[row_idx]
	var pairs: Array[Dictionary] = []
	var n: int = mini(_matrix_ids.size(), row_vec.size())
	for j in range(n):
		var other_id: String = _matrix_ids[j]
		if other_id == base_id:
			continue
		pairs.append({"id": other_id, "score": float(row_vec[j])})
	pairs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa: float = float(a["score"])
		var sb: float = float(b["score"])
		if not is_equal_approx(sa, sb):
			return sa > sb
		return str(a["id"]) < str(b["id"])
	)
	var take_n: int = mini(maxi(0, limit), pairs.size())
	for i in range(take_n):
		out.append(pairs[i])
	return out


func get_card_xxlarge_cluster(card_id: String, limit: int = XXLARGE_CLUSTER_SIZE) -> Array[Dictionary]:
	## 返回单张牌基于 411×411 稠密胜率净协同矩阵计算出的相关性最强 Top-120【超超大聚类】列表：[{id, score}]
	return get_card_xlarge_cluster(card_id, limit)


func get_pair_synergy(card_a: String, card_b: String) -> float:
	## 返回两张牌（含同卡自身 card_a == card_b 的对角线自协同）在 N×N 真战净协同矩阵中的协同值
	var ba: String = strip_upgrade_suffix(card_a)
	var bb: String = strip_upgrade_suffix(card_b)
	if _matrix_id_to_idx.has(ba) and _matrix_id_to_idx.has(bb):
		var ia: int = int(_matrix_id_to_idx[ba])
		var ib: int = int(_matrix_id_to_idx[bb])
		return float((_synergy_matrix[ia] as PackedFloat32Array)[ib])
	return 0.0


static func strip_upgrade_suffix(card_id: String) -> String:
	var s: String = card_id.strip_edges()
	if s.ends_with("+"):
		return s.substr(0, s.length() - 1)
	return s


static func is_basic_excluded_card(card_id: String) -> bool:
	return strip_upgrade_suffix(card_id) in BASIC_EXCLUDED_IDS


static func is_eligible_synergy_card(def: CardDefinition, allowed_pools: Array[String] = []) -> bool:
	## 胜率相关性计算资格：默认仅限标准模式一 5 职业单人池（严格物理隔离 mode2 与 coop）；传入 allowed_pools 时按指定池过滤
	if def == null or def.unplayable:
		return false
	var pool: String = def.get_card_pool()
	if def.multiplayer_only or pool == "coop":
		return false
	if allowed_pools.is_empty():
		if is_mode2_pool(pool):
			return false
	else:
		if not (pool in allowed_pools):
			return false
	if def.rarity in ["starter", "basic", "status", "token"]:
		return false
	if is_basic_excluded_card(def.id):
		return false
	return true


static func is_eligible_offer_card(def: CardDefinition, allowed_pools: Array[String] = []) -> bool:
	## 卡牌奖励、宝箱与商店发牌总闸门：
	## 1) 严禁给出先古之民(ancient)卡牌（先古牌可参与相关性计算，但绝不在奖励与商店出现）；
	## 2) 全部多人联机专属卡牌（multiplayer_only / pool=="coop"）当前从所有奖励、商店、宝箱与自动生牌范畴中无条件剔除；
	## 3) 标准模式一（默认 5 职业）与标准模式二（mode2）100% 物理隔离绝不串池。
	if def == null or def.unplayable:
		return false
	if def.rarity in ["starter", "basic", "status", "token", "ancient"]:
		return false
	if is_basic_excluded_card(def.id):
		return false
	var pool: String = def.get_card_pool()
	if def.multiplayer_only or pool == "coop":
		return false
	var eff_pools: Array[String] = allowed_pools if not allowed_pools.is_empty() else STANDARD_ALLOWED_POOLS
	if not (pool in eff_pools):
		return false
	return true


static func is_eligible_pool_card(def: CardDefinition, allowed_pools: Array[String] = []) -> bool:
	return is_eligible_synergy_card(def, allowed_pools)


func compute_tiered_clusters(
		deck_ids: Array[String],
		card_db: CardDatabase,
		fallback_role_id: String = "",
		allowed_pools: Array[String] = [],
		exclude_ancient: bool = true
	) -> Dictionary:
	## Phase 6.0 + 7.0 整体卡组胜率相关性聚类（完全跨职业开放 + 逐层嵌套包含）：
	## - 排除基础打击与防御，将玩家当前整套卡组（包含可能持有的先古之民卡牌！）作为整体评估每张候选牌的增量胜率相关性；
	## - 默认发牌场景（exclude_ancient=true）候选池自动排除「先古之民(ancient)」卡牌，并按 allowed_pools 过滤模式可用职业；
	## - small（小聚类）= 前 10 张（>=10 张）；
	## - medium（中聚类）= 前 20 张（包含小聚类）；
	## - large（大聚类）= 前 50 张（包含小聚类与中聚类）；
	## - global（全局池）= 当前模式下全部有效可发放非基础牌。
	var all_candidates: Array[String] = []
	var candidate_set: Dictionary = {}
	if card_db != null:
		for def in card_db.get_all_cards():
			var ok: bool = is_eligible_offer_card(def, allowed_pools) if exclude_ancient else (
				is_eligible_synergy_card(def, allowed_pools)
			)
			if ok:
				all_candidates.append(def.id)
				candidate_set[def.id] = true

	var votes: Dictionary = {}
	for cid in all_candidates:
		votes[cid] = 0.0

	# 1. 解析玩家当前整套卡组中的非基础构筑牌（升级与未升级版 100% 视为同一张牌，统一映射至纯升级版获胜相关性聚类模型）
	var deck_items: Array[Dictionary] = [] # [{id, weight, mat_idx}]
	var deck_counts: Dictionary = {}
	var non_basic_count: int = 0
	for raw_id in deck_ids:
		var base_id: String = strip_upgrade_suffix(raw_id)
		if base_id.is_empty() or is_basic_excluded_card(base_id):
			continue
		if not (_card_clusters.has(base_id) or candidate_set.has(base_id)):
			continue
		non_basic_count += 1
		var seen_cnt: int = int(deck_counts.get(base_id, 0)) + 1
		deck_counts[base_id] = seen_cnt

		# 单卡在卡组中的方向权重（绝对公平原则：彻底取消金卡/能力牌人为偏置！）：
		# 每张玩家主动选入的非基础牌（无论白/蓝/金）100% 平等发声，仅对同名多拷贝做边际递减防止垄断
		var w: float = 1.0
		if seen_cnt == 2:
			w *= 0.72
		elif seen_cnt >= 3:
			w *= 0.45

		deck_items.append({
			"id": base_id,
			"weight": w,
			"mat_idx": int(_matrix_id_to_idx.get(base_id, -1))
		})

	# 极端兜底：若卡组里完全没有任何非基础牌，则以所选角色 2 张招牌卡作为虚拟种子整体评估
	if deck_items.is_empty() and not fallback_role_id.is_empty():
		var role: Dictionary = get_role(fallback_role_id)
		var sigs: Variant = role.get("signature_cards", [])
		if sigs is Array:
			for sid_raw in (sigs as Array):
				var sid: String = strip_upgrade_suffix(str(sid_raw))
				if _card_clusters.has(sid) or candidate_set.has(sid):
					deck_items.append({
						"id": sid,
						"weight": 1.0,
						"mat_idx": int(_matrix_id_to_idx.get(sid, -1))
					})

	# 2. 聚合整套卡组的高胜率构筑潜空间原型向量（支持单核质心 & 双核子原型，避免双核混搭被单质心糊成空白！）
	var deck_prototypes: Array[PackedFloat32Array] = _extract_deck_prototypes(deck_items)

	# 2.5 纯数据扫描整套卡组已具备的前置机制产出能力（供“零前置机制废牌”因果门控使用）
	var deck_provides: Dictionary = {}
	if card_db != null:
		for item in deck_items:
			var ddef: CardDefinition = card_db.get_card(str(item["id"]))
			if ddef != null:
				var m_info: Dictionary = _extract_card_mechanic_roles(ddef)
				var prov: Dictionary = m_info.get("provides", {})
				for pk in prov.keys():
					deck_provides[str(pk)] = true

	# 3. 把当前卡组作为一个整体，实时为全牌库每张候选牌打分（100% 跨职业开放、零强牌裸胜率偏置！）
	for cid in all_candidates:
		var c_mat_idx: int = int(_matrix_id_to_idx.get(cid, -1))
		var c_entry: Dictionary = _card_clusters.get(cid, {})
		var c_score: float = float(c_entry.get("battle_score", _global_mean_score))
		var wr_delta: float = clampf((c_score - _global_mean_score) / 25.0, -0.8, 0.8)

		if deck_items.is_empty():
			votes[cid] = wr_delta
			continue

		# (A) 全卡组稠密净协同均值 + (B) 局部核心 Top-3 强共鸣（把“自身这张牌”也纳入相关性计算：
		#     若卡组中已持有同名牌 cid，不再跳过，而是直接读取对角线自协同 syn_matrix[cid][cid] 参与加权与共鸣！）
		var pair_weighted_sum: float = 0.0
		var pair_weight_tot: float = 0.0
		var top1_syn: float = -9.0
		var top2_syn: float = -9.0
		var top3_syn: float = -9.0
		var compared_cnt: int = 0
		var pos_support_cnt: int = 0
		var non_top1_sum: float = 0.0
		var self_syn_val: float = 0.0

		if c_mat_idx >= 0 and c_mat_idx < _synergy_matrix.size():
			var row_vec: PackedFloat32Array = _synergy_matrix[c_mat_idx]
			self_syn_val = float(row_vec[c_mat_idx])
			for item in deck_items:
				var d_idx: int = int(item["mat_idx"])
				if d_idx < 0 or d_idx >= row_vec.size():
					continue
				var w: float = float(item["weight"])
				var s_val: float = float(row_vec[d_idx])
				compared_cnt += 1
				if s_val > 0.05:
					pos_support_cnt += 1
				pair_weighted_sum += s_val * w
				pair_weight_tot += w
				if s_val > top1_syn:
					if top1_syn > -8.0:
						non_top1_sum += top1_syn
					top3_syn = top2_syn
					top2_syn = top1_syn
					top1_syn = s_val
				else:
					non_top1_sum += s_val
					if s_val > top2_syn:
						top3_syn = top2_syn
						top2_syn = s_val
					elif s_val > top3_syn:
						top3_syn = s_val

		var mean_pair_syn: float = (pair_weighted_sum / pair_weight_tot) if pair_weight_tot > 1e-6 else 0.0
		var core_pair_syn: float = 0.0
		if top1_syn > -8.0 and top2_syn > -8.0 and top3_syn > -8.0:
			core_pair_syn = top1_syn * 0.50 + top2_syn * 0.30 + top3_syn * 0.20
		elif top1_syn > -8.0 and top2_syn > -8.0:
			core_pair_syn = top1_syn * 0.60 + top2_syn * 0.40
		elif top1_syn > -8.0:
			core_pair_syn = top1_syn

		# 单点抽样毛刺防尖刺抑制：当卡组 >= 3 张构筑牌，但候选牌仅靠 1 张牌冒出孤立高正分、
		# 其余所有牌对它均值 <= 0 时（典型统计假阳性尖刺），对其局部共鸣施加 0.30 阻尼
		if compared_cnt >= 3 and pos_support_cnt == 1 and (non_top1_sum / float(compared_cnt - 1)) <= 0.02:
			core_pair_syn *= 0.30

		# (C) 潜空间原型余弦匹配（单核取单质心余弦；双核取 0.80*max + 0.20*min，精准回馈双核组件与跨界桥梁牌）
		var emb_cos: float = 0.0
		if not deck_prototypes.is_empty() and _embeddings.has(cid):
			var cev: PackedFloat32Array = _embeddings[cid]
			if deck_prototypes.size() == 1:
				emb_cos = _vec_dot(cev, deck_prototypes[0])
			else:
				var c1: float = _vec_dot(cev, deck_prototypes[0])
				var c2: float = _vec_dot(cev, deck_prototypes[1])
				emb_cos = maxf(c1, c2) * 0.80 + minf(c1, c2) * 0.20

		# 纯净公平协同综合评分（彻底零单卡裸强度偏置，玩家选什么就得到什么因果！）：
		var total_rel: float = mean_pair_syn * 0.40 + core_pair_syn * 0.35 + emb_cos * 0.25

		# (C.5) 前置机制因果门控：若候选牌是离开某前置机制即 0 收益的纯消费/纯放大端（如无球时的循环/弹幕齐射/同步/冰雹风暴、
		# 无奥斯提时的钙化/碎骨/出击、无星时的黑洞/星尘、无毒时的触媒/蜃景、无铸剑时的招架、无虚无时的亡魂牵引/女妖之嚎、无灵魂时的纠缠等），
		# 而当前卡组（以及候选牌自身）均无该机制产出源，则移出高协同推荐档！
		# 注：所有“机制产出开启牌”以及“自给自足牌”（如刀扇/亡灵精通/追踪之刃）均不受限，玩家随时可自由开启新流派或双核混搭。
		var cdef_gate: CardDefinition = card_db.get_card(cid) if card_db != null else null
		if cdef_gate != null:
			var c_roles: Dictionary = _extract_card_mechanic_roles(cdef_gate)
			var reqs: Dictionary = c_roles.get("requires_only", {})
			var missing_prereq: bool = false
			for rk in reqs.keys():
				if not deck_provides.has(str(rk)):
					missing_prereq = true
					break
			if missing_prereq:
				total_rel -= 3.5

		# (D) 同名重复与唯一开关能力门控：
		# - 唯一不可叠加二元开关能力牌（壁垒/腐化/计划妥当/坚定不移/死神形态等）：已有 >= 1 张时第 2 张 100% 零叠加收益，直接隔离出高协同档；
		# - 可叠加能力牌：第 2 张由真实对角线自协同 syn_matrix[cid][cid] 说话，已有 >= 2 张（第 3 张起）温和衰减；
		# - 攻击/技能牌：第 2~3 张由真实自协同说话；若已有 >= 3 张且非强自成长型（self_syn < 0.35），才温和衰减避免刷屏。
		var owned_cnt: int = int(deck_counts.get(cid, 0))
		if owned_cnt > 0 and cdef_gate != null:
			if cid in UNIQUE_NON_STACK_POWERS:
				total_rel -= 2.5
			elif cdef_gate.type == "power":
				if owned_cnt >= 2:
					total_rel -= 0.22 * float(owned_cnt - 1)
			else:
				if owned_cnt >= 3 and self_syn_val < 0.35:
					total_rel -= 0.18 * float(owned_cnt - 2)

		votes[cid] = total_rel

	# 4. 按卡组整体胜率相关性降序确定性排序
	var ranked: Array[String] = all_candidates.duplicate()
	ranked.sort_custom(func(a: String, b: String) -> bool:
		var va: float = float(votes.get(a, 0.0))
		var vb: float = float(votes.get(b, 0.0))
		if not is_equal_approx(va, vb):
			return va > vb
		return a < b
	)

	# 5. 严格执行【逐层嵌套包含】五档划分（基于整套牌组实时推荐最值得拿的卡牌）：
	#    第1档(Top 10) ⊂ 第2档(Top 20) ⊂ 第3档(Top 50) ⊂ 第4档(Top 80) ⊂ 第5档(Top 120) ⊂ 全局(401)
	var total: int = ranked.size()
	var small_n: int = mini(total, maxi(MIN_SMALL_CLUSTER_SIZE, SMALL_CLUSTER_SIZE))
	var medium_n: int = mini(total, maxi(small_n, MEDIUM_CLUSTER_SIZE))
	var large_n: int = mini(total, maxi(medium_n, LARGE_CLUSTER_SIZE))
	var xlarge_n: int = mini(total, maxi(large_n, XLARGE_CLUSTER_SIZE))
	var xxlarge_n: int = mini(total, maxi(xlarge_n, XXLARGE_CLUSTER_SIZE))

	var small_pool: Array[String] = []
	var medium_pool: Array[String] = []
	var large_pool: Array[String] = []
	var xlarge_pool: Array[String] = []
	var xxlarge_pool: Array[String] = []

	var ranks: Dictionary = {} # card_id -> 1-based 实际推荐排名（1 表示对当前卡组协同度第 1 名）
	for i in range(total):
		var cid: String = ranked[i]
		ranks[cid] = i + 1
		if i < small_n:
			small_pool.append(cid)
		if i < medium_n:
			medium_pool.append(cid)
		if i < large_n:
			large_pool.append(cid)
		if i < xlarge_n:
			xlarge_pool.append(cid)
		if i < xxlarge_n:
			xxlarge_pool.append(cid)

	if medium_pool.is_empty():
		medium_pool = ranked.duplicate()
	if large_pool.is_empty():
		large_pool = ranked.duplicate()
	if xlarge_pool.is_empty():
		xlarge_pool = ranked.duplicate()
	if xxlarge_pool.is_empty():
		xxlarge_pool = ranked.duplicate()

	return {
		"small": small_pool,
		"medium": medium_pool,
		"large": large_pool,
		"xlarge": xlarge_pool,
		"xxlarge": xxlarge_pool,
		"global": ranked,
		"ranks": ranks,
		"votes": votes,
		"non_basic_count": non_basic_count
	}


func _vec_dot(a: PackedFloat32Array, b: PackedFloat32Array) -> float:
	var lim: int = mini(a.size(), b.size())
	var s: float = 0.0
	for d in range(lim):
		s += a[d] * b[d]
	return s


func _normalize_vec(v: PackedFloat32Array) -> PackedFloat32Array:
	var n2: float = 0.0
	for x in v:
		n2 += x * x
	if n2 <= 1e-8:
		return PackedFloat32Array()
	var inv_n: float = 1.0 / sqrt(n2)
	var out := PackedFloat32Array()
	out.resize(v.size())
	for i in range(v.size()):
		out[i] = v[i] * inv_n
	return out


func _extract_deck_prototypes(deck_items: Array[Dictionary]) -> Array[PackedFloat32Array]:
	## 从玩家当前整套卡组的 12 维潜空间向量中提取 1 个单核质心或 2 个清晰分化的双核子原型（确定性球面 2-Means）：
	## - 只有当卡组 >= 4 张带向量牌、两簇各 >= 2 张且两簇质心余弦 < 0.55 时才启用双核；
	## - 防止单核流派被误拆，也防止认真搭的双核构筑被平均质心糊成空白！
	var out: Array[PackedFloat32Array] = []
	if _embed_dim <= 0 or deck_items.is_empty():
		return out

	var valid_vecs: Array[PackedFloat32Array] = []
	var valid_ws: Array[float] = []
	var sum_all := PackedFloat32Array()
	sum_all.resize(_embed_dim)
	for d in range(_embed_dim):
		sum_all[d] = 0.0

	for item in deck_items:
		var did: String = str(item["id"])
		if _embeddings.has(did):
			var ev: PackedFloat32Array = _embeddings[did]
			var w: float = float(item["weight"])
			valid_vecs.append(ev)
			valid_ws.append(w)
			for d in range(mini(_embed_dim, ev.size())):
				sum_all[d] += ev[d] * w

	var single_c: PackedFloat32Array = _normalize_vec(sum_all)
	if single_c.is_empty():
		return out

	var m: int = valid_vecs.size()
	if m < 4:
		out.append(single_c)
		return out

	# 寻找相距最远的一对牌作为确定性双核分裂种子
	var seed_a: int = 0
	var seed_b: int = 1
	var min_sim: float = 2.0
	for i in range(m):
		for j in range(i + 1, m):
			var sim: float = _vec_dot(valid_vecs[i], valid_vecs[j])
			if sim < min_sim:
				min_sim = sim
				seed_a = i
				seed_b = j

	if min_sim >= 0.45:
		out.append(single_c)
		return out

	var c0: PackedFloat32Array = valid_vecs[seed_a]
	var c1: PackedFloat32Array = valid_vecs[seed_b]
	var cnt0: int = 0
	var cnt1: int = 0
	for _iter in range(6):
		var s0 := PackedFloat32Array()
		var s1 := PackedFloat32Array()
		s0.resize(_embed_dim)
		s1.resize(_embed_dim)
		for d in range(_embed_dim):
			s0[d] = 0.0
			s1[d] = 0.0
		cnt0 = 0
		cnt1 = 0
		for i in range(m):
			var ev: PackedFloat32Array = valid_vecs[i]
			var w: float = valid_ws[i]
			if _vec_dot(ev, c0) >= _vec_dot(ev, c1):
				cnt0 += 1
				for d in range(_embed_dim):
					s0[d] += ev[d] * w
			else:
				cnt1 += 1
				for d in range(_embed_dim):
					s1[d] += ev[d] * w
		var nc0: PackedFloat32Array = _normalize_vec(s0)
		var nc1: PackedFloat32Array = _normalize_vec(s1)
		if nc0.is_empty() or nc1.is_empty():
			out.append(single_c)
			return out
		c0 = nc0
		c1 = nc1

	if cnt0 >= 2 and cnt1 >= 2 and _vec_dot(c0, c1) < 0.55:
		out.append(c0)
		out.append(c1)
	else:
		out.append(single_c)
	return out


static func calc_rarity_card_weight(rarity: String, stage_index: int = 0, difficulty_level: int = 3, encounter_tier: String = "normal") -> float:
	## 五档抽卡稀缺性权重（显著拉开 普通战 / 精英与泉水 / Boss 战三档区分度）：
	## - 普通战（normal）：以白卡为主，压低蓝/金卡权重，让精英与泉水更具诱惑力；
	## - 精英战（elite）与泉水宝箱（treasure）：大幅抬升蓝/金权重（蓝+金占比跃升至 ~82%+，金卡概率较普通战提升 ~6 倍！）；
	## - Boss 战（boss）：全 5 张强制稀缺金卡盛宴。
	var is_high_stage: bool = (stage_index >= 1)
	var diff_boost: float = float(maxi(0, difficulty_level - 3)) * 0.03
	if encounter_tier == "boss":
		match rarity:
			"rare", "ancient":
				return 3.60 + diff_boost
			"uncommon":
				return 0.55
			_:
				return 0.05
	if encounter_tier == "elite" or encounter_tier == "treasure":
		match rarity:
			"common":
				return 0.36 if is_high_stage else 0.42
			"uncommon":
				return (1.55 if is_high_stage else 1.42) + diff_boost * 0.8
			"rare", "ancient":
				return (1.20 if is_high_stage else 1.02) + diff_boost * 1.6
			_:
				return 0.40
	match rarity:
		"common":
			return 1.38 if is_high_stage else 1.55
		"uncommon":
			return (0.46 if is_high_stage else 0.36) + diff_boost * 0.5
		"rare", "ancient":
			return (0.14 if is_high_stage else 0.08) + diff_boost * 0.6
		_:
			return 0.75


static func pick_weighted_card_from_pool(
		pool_ids: Array[String],
		votes: Dictionary,
		card_db: CardDatabase,
		rng: SeededRNG,
		stage_index: int = 0,
		difficulty_level: int = 3,
		picked_ids: Dictionary = {},
		force_high_rarity: bool = false,
		seen_counts: Dictionary = {},
		allowed_pools: Array[String] = [],
		exclude_ancient: bool = true,
		encounter_tier: String = "normal",
		force_rare_only: bool = false
	) -> CardDefinition:
	## 在指定聚类池内结合【稀有度频率权重 × 本局已出现卡牌衰减系数】随机抽取 1 张不重复卡牌：
	## - 池内不再过度偏斜向第 1 名，保证各聚类档位内真正的随机探索感；
	## - 支持精英战（elite）高蓝金权重、精英金卡保底与 Boss 战全金卡（force_rare_only）豪华奖励；
	## - 默认双重门控排除先古之民(ancient)牌并遵循当前模式允许职业池。
	if card_db == null or pool_ids.is_empty():
		return null

	var candidates: Array[CardDefinition] = []
	var seen_base_in_pool: Dictionary = {}
	for cid in pool_ids:
		var base_cid: String = strip_upgrade_suffix(cid)
		if base_cid.is_empty() or picked_ids.has(base_cid) or picked_ids.has(base_cid + "+") or seen_base_in_pool.has(base_cid):
			continue
		var def: CardDefinition = card_db.get_card(base_cid)
		var ok: bool = is_eligible_offer_card(def, allowed_pools) if exclude_ancient else (
			is_eligible_synergy_card(def) and (allowed_pools.is_empty() or def.get_card_pool() in allowed_pools)
		)
		if not ok:
			continue
		if force_rare_only and def.rarity != "rare":
			continue
		if force_high_rarity and not (def.rarity in ["uncommon", "rare"]):
			continue
		seen_base_in_pool[base_cid] = true
		candidates.append(def)

	if candidates.is_empty() and force_rare_only:
		return pick_weighted_card_from_pool(pool_ids, votes, card_db, rng, stage_index, difficulty_level, picked_ids, true, seen_counts, allowed_pools, exclude_ancient, encounter_tier, false)

	if candidates.is_empty() and force_high_rarity:
		return pick_weighted_card_from_pool(pool_ids, votes, card_db, rng, stage_index, difficulty_level, picked_ids, false, seen_counts, allowed_pools, exclude_ancient, encounter_tier, false)

	if candidates.is_empty():
		return null

	var weights: Array[float] = []
	var total_weight: float = 0.0
	for i in range(candidates.size()):
		var cdef: CardDefinition = candidates[i]
		var rar_w: float = calc_rarity_card_weight(cdef.rarity, stage_index, difficulty_level, encounter_tier)
		var base_id: String = strip_upgrade_suffix(cdef.id)
		var seen_mult: float = 1.0
		if seen_counts.has(base_id) or seen_counts.has(base_id + "+"):
			var raw_sv: Variant = seen_counts.get(base_id, seen_counts.get(base_id + "+", 1.0))
			if raw_sv is float:
				# 精确频次降权乘数表（由 get_run_seen_multipliers() 提供，范围 0.005 ~ 1.00）
				seen_mult = clampf(float(raw_sv), 0.004, 1.0)
			else:
				# 兼容调用传入最近 5 次选牌出现次数整数（0->1.0, 1->0.35, 2->0.12, ...）
				seen_mult = calc_recent_seen_frequency_multiplier(int(raw_sv))
		var w: float = maxf(0.0005, rar_w * seen_mult)
		weights.append(w)
		total_weight += w

	var roll: float = (rng.randf() if rng != null else randf()) * total_weight
	var acc: float = 0.0
	for i in range(candidates.size()):
		acc += weights[i]
		if roll <= acc:
			return candidates[i]
	return candidates[candidates.size() - 1]


func _extract_card_mechanic_roles(def: CardDefinition) -> Dictionary:
	## 纯数据静态分析单张牌的【前置机制产出(provides)】与【零前置即废牌的纯消费/纯放大依赖(requires_only)】
	## 严格不看职业，只看卡牌真实效果结构，确保公平构筑、零强牌偏置、零废牌混入高协同推荐档。
	if def == null:
		return {"provides": {}, "requires_only": {}}
	var cid: String = strip_upgrade_suffix(def.id)
	if _mechanic_role_cache.has(cid):
		return _mechanic_role_cache[cid]

	var provides: Dictionary = {}
	var requires: Dictionary = {}

	# 展平全部嵌套 effects（包含 register_rule.actions / conditional.then_actions / else_actions / then_effects / else_effects）
	var flat: Array[Dictionary] = []
	var queue: Array = def.effects.duplicate()
	while not queue.is_empty():
		var cur: Variant = queue.pop_front()
		if not (cur is Dictionary):
			continue
		var d: Dictionary = cur
		flat.append(d)
		for sub_k in ["actions", "then_actions", "else_actions", "then_effects", "else_effects", "on_kill_actions"]:
			var sub_v: Variant = d.get(sub_k, null)
			if sub_v is Array:
				for ch in sub_v:
					queue.append(ch)

	var has_unconditional_base_output: bool = false
	for top_eff in def.effects:
		if not (top_eff is Dictionary):
			continue
		var td: Dictionary = top_eff
		var t_conds: Variant = td.get("conditions", null)
		if t_conds is Array and not (t_conds as Array).is_empty():
			continue
		var tet: String = str(td.get("type", ""))
		if tet in ["deal_damage", "gain_block", "draw_cards", "gain_energy", "melody_strike"]:
			var tamt: Variant = td.get("amount", 1)
			if tamt is int or tamt is float:
				if float(tamt) > 0.0:
					has_unconditional_base_output = true
			elif tamt is Dictionary:
				if int((tamt as Dictionary).get("base", 0)) > 0:
					has_unconditional_base_output = true

	# 1. 卡牌顶层静态属性（含虚无、奥斯提、星星、消耗、奇巧不可打出、射箭硬门禁、高费虚无减费依赖）
	if def.is_osty_attack:
		requires["osty"] = true
	if def.requires_arrow:
		requires["arrow"] = true
	if def.star_cost > 0 or def.is_x_star_cost or cid == "radiate":
		requires["stars"] = true
	if def.exhaust_self or def.ethereal:
		provides["exhaust"] = true
	if def.ethereal:
		provides["ethereal"] = true
	if def.unplayable and def.sly:
		requires["discard"] = true
	for cm in def.cost_modifiers:
		if cm is Dictionary:
			var cm_src: String = str((cm as Dictionary).get("source", ""))
			if cm_src == "ethereal_played_combat" and def.cost >= 5:
				requires["ethereal"] = true

	# 2. 扫描全部原子效果、状态、动态数值源与条件依赖
	for eff in flat:
		var et: String = str(eff.get("type", ""))
		var st_id: String = str(eff.get("status", ""))
		var trig: String = str(eff.get("trigger", ""))
		var raw_amt: Variant = eff.get("amount", 1)
		var raw_cnt: Variant = eff.get("count", 1)
		var raw_hits: Variant = eff.get("hits", 1)
		var amt_is_neg: bool = (raw_amt is int or raw_amt is float) and float(raw_amt) < 0.0

		# --- 充能球产出 / 纯消费 ---
		if et == "channel_orb":
			var cnt_src: String = str((raw_cnt as Dictionary).get("source", "")) if raw_cnt is Dictionary else ""
			if cnt_src == "lightning_channeled_combat":
				# 电流相生(voltaic)：0 闪电球时生成 0 球，属于纯依闪电球放大端，不能白手起家产球
				requires["lightning_orb"] = true
			else:
				provides["orb"] = true
				var ot: String = str(eff.get("orb_type", ""))
				if ot == "frost":
					provides["frost_orb"] = true
				elif ot == "lightning":
					provides["lightning_orb"] = true
		elif et in ["evoke_orb", "trigger_orb_passives", "evoke_all_orbs"]:
			requires["orb"] = true
		elif et == "add_orb_slots":
			# 严防误杀 bulk_up（增肌，amount == -1 扣球槽换力量敏捷，在无球卡组完全可用！）
			if not amt_is_neg:
				requires["orb"] = true
		elif et == "apply_status" and not amt_is_neg:
			if st_id in ["storm", "lightning_rod"]:
				provides["orb"] = true
				provides["lightning_orb"] = true
			elif st_id in ["spinner", "trash_to_treasure", "consuming_shadow"]:
				provides["orb"] = true
			elif st_id in ["loop", "focus", "biased_cognition", "coolant", "thunder"]:
				requires["orb"] = true
			elif st_id == "hailstorm":
				requires["frost_orb"] = true

		# --- 奥斯提召唤产出 / 纯消费 ---
		if et in ["summon_osty", "schedule_next_turn_summon"]:
			provides["osty"] = true
		elif et in ["osty_damage", "heal_osty", "kill_osty"]:
			requires["osty"] = true
		elif et == "apply_status" and not amt_is_neg:
			if st_id in ["devour_life", "sic_em"]:
				provides["osty"] = true
			elif st_id in ["calcify", "necro_mastery"]:
				requires["osty"] = true

		# --- 星星产出 / 纯消费 ---
		if et in ["gain_stars", "schedule_next_turn_stars"]:
			provides["stars"] = true
		elif et == "apply_status" and not amt_is_neg:
			if st_id in ["genesis", "the_sealed_throne", "next_turn_stars"]:
				provides["stars"] = true
			elif st_id in ["black_hole", "child_of_stars"]:
				requires["stars"] = true

		# --- 铸剑产出 / 纯依君王之剑放大 ---
		if et == "forge":
			provides["forge"] = true
		elif et == "apply_status" and not amt_is_neg:
			if st_id == "furnace":
				provides["forge"] = true
			elif st_id in ["parry", "sword_sage", "conqueror_double", "seeking_edge"]:
				requires["forge"] = true

		# --- 中毒产出 / 纯放大 ---
		if et == "apply_status" and not amt_is_neg:
			if st_id in ["poison", "noxious_fumes", "envenom", "corrosive_wave"]:
				provides["poison"] = true
			elif st_id == "accelerant":
				requires["poison"] = true
		elif et in ["trigger_poison", "double_poison"]:
			requires["poison"] = true
		elif et == "multiply_status" and st_id == "poison":
			requires["poison"] = true

		# --- 小刀 / 灵魂产出 / 纯放大 ---
		if et in ["add_named_card_to_hand", "fill_hand_with_card", "add_card_to_hand", "add_card_to_discard", "add_card_to_draw", "create_card"]:
			var gen_cid: String = str(eff.get("card_id", ""))
			if gen_cid in ["shiv", "ink_shiv"]:
				provides["shiv"] = true
			elif gen_cid == "soul":
				provides["soul"] = true
		elif et == "apply_status" and not amt_is_neg:
			if st_id == "infinite_blades":
				provides["shiv"] = true
			elif st_id in ["accuracy", "phantom_blades", "fan_of_knives"]:
				requires["shiv"] = true
			elif st_id in ["haunt", "devour_life"]:
				requires["soul"] = true

		# --- 虚无产出 / 纯依虚无消费 ---
		if et == "grant_hand_ethereal":
			provides["ethereal"] = true
		elif et == "apply_status" and not amt_is_neg:
			if st_id in ["spirit_of_ash", "pagestorm"]:
				requires["ethereal"] = true
		elif cid == "call_of_the_void":
			provides["ethereal"] = true

		# --- 自伤产出 / 纯依自伤 ---
		if et == "lose_hp":
			provides["self_hp_loss"] = true
		elif et == "apply_status" and not amt_is_neg:
			if st_id in ["inferno", "crimson_mantle"]:
				provides["self_hp_loss"] = true
			elif st_id == "rupture":
				requires["self_hp_loss"] = true
		elif et == "register_rule" and trig == "on_hp_lost":
			requires["self_hp_loss"] = true

		# --- 消耗产出 / 纯依消耗 ---
		if et in ["exhaust_hand", "exhaust_hand_and_draw", "exhaust_random", "exhaust_random_hand", "exhaust_all", "exhaust_non_attack", "exhaust_all_non_attacks", "exhaust_random_draw", "exhaust_all_status_and_damage"]:
			provides["exhaust"] = true
		elif et == "apply_status" and not amt_is_neg:
			if st_id in ["corruption", "tyranny"]:
				provides["exhaust"] = true
			elif st_id in ["feel_no_pain", "dark_embrace"]:
				requires["exhaust"] = true
		elif et == "register_rule" and trig == "on_card_exhausted":
			requires["exhaust"] = true

		# --- 灾厄产出 / 纯依灾厄 ---
		if et == "apply_status" and not amt_is_neg:
			if st_id in ["doom", "countdown", "oblivion", "reaper_form"]:
				provides["doom"] = true
			elif st_id == "shroud":
				requires["doom"] = true
		elif et == "trigger_doom_execute":
			requires["doom"] = true

		# --- 弃牌产出 ---
		if et in ["discard_hand", "discard_random", "discard_all_hand"]:
			provides["discard"] = true
		elif et == "apply_status" and st_id == "tools_of_the_trade":
			provides["discard"] = true

		# --- Phase 18.0：7 大复刻职业核心机制产出与纯消费依赖 ---
		# 1) 愚者：箭矢 & 悲喜
		if et in ["gain_arrows", "gain_quiver"] or (et == "apply_status" and not amt_is_neg and st_id in ["quiver_mastery", "arrow_forge"]):
			provides["arrow"] = true
		elif et in ["pull_arrows", "dislodge_arrows"] and not has_unconditional_base_output:
			requires["arrow"] = true
		elif et == "apply_status" and not amt_is_neg and st_id == "aim":
			requires["arrow"] = true
		if et in ["add_named_card_to_hand", "add_card_to_hand", "add_card_to_discard", "add_card_to_draw", "create_card", "add_card_to_pile"]:
			var g_cid: String = str(eff.get("card_id", ""))
			if g_cid == "fool_sadness":
				provides["sadness"] = true
			elif g_cid == "eng_material":
				provides["material"] = true
		if et == "convert_sadness_to_joy" and not has_unconditional_base_output:
			requires["sadness"] = true

		# 2) 邪教徒：祭祀
		if et == "apply_status" and not amt_is_neg and st_id in ["ritual", "dark_evangel"]:
			provides["ritual"] = true
		elif et == "consume_ritual" and not has_unconditional_base_output:
			requires["ritual"] = true

		# 3) 工程师：材料 / 充能 / 石油
		if et in ["gain_material_stock", "produce_material"]:
			provides["material"] = true
		elif et == "channel_orb" and str(eff.get("orb_type", "")) == "miner_orb":
			provides["material"] = true
		elif et == "channel_orb" and str(eff.get("orb_type", "")) == "land_mine":
			provides["oil"] = true
		elif et == "apply_status" and not amt_is_neg and st_id in ["material_factory", "auto_loader", "assembly_line"]:
			provides["material"] = true
		elif et == "apply_status" and not amt_is_neg and st_id == "oil":
			provides["oil"] = true
		elif et in ["consume_material", "consume_card_charge"] and not has_unconditional_base_output:
			var else_a: Variant = eff.get("else_actions", null)
			if not (else_a is Array) or (else_a as Array).is_empty():
				requires["material"] = true
		elif et == "detonate_oil" and not has_unconditional_base_output:
			requires["oil"] = true

		# 4) 符文铁匠：符文锻造 / 敲碎
		if et in ["craft_rune", "gain_elements"] or (et == "apply_status" and not amt_is_neg and st_id in ["earth_element", "fire_element", "ice_element", "rune_mastery"]):
			provides["rune"] = true
		elif et in ["smash_runes", "break_rune"] and not has_unconditional_base_output:
			requires["rune"] = true

		# 5) 先知：预见 / 观星弃置触发
		if et in ["foresight", "foresight_scry"] or (et == "apply_status" and not amt_is_neg and st_id in ["foresight_aura", "astral_form"]):
			provides["foresight"] = true
		elif def.unplayable and et == "register_rule" and trig == "on_foresight_discarded":
			requires["foresight"] = true

		# 6) 地壳行者：地壳 / 震裂
		if et == "apply_status" and not amt_is_neg and st_id in ["crust", "tectonic_plate", "mantle_core", "seismic_core"]:
			provides["crust"] = true
		elif et in ["shatter_crust", "quake_shatter"] and not has_unconditional_base_output:
			requires["crust"] = true

		# 7) 标准模式二【剑匣剑尊·藏锋】：出鞘/归鞘、碎剑/铸剑、剑痕/深镌
		if et == "unsheathe_sword":
			provides["unsheathed_sword"] = true
		elif et == "sheathe_sword" and not has_unconditional_base_output:
			requires["unsheathed_sword"] = true
		if et == "shatter_sword":
			provides["shattered_sword"] = true
		elif et == "apply_status" and not amt_is_neg and st_id in ["shatter_storm", "furnace_sword_heart"]:
			requires["shattered_sword"] = true
		if et == "apply_status" and not amt_is_neg:
			if st_id in ["sword_mark", "sword_qi_surge", "sword_seeker"]:
				provides["sword_mark"] = true
			elif st_id in ["deep_scar", "scar_resonance"]:
				requires["sword_mark"] = true
		elif et == "register_rule" and trig == "on_sword_mark_burst":
			requires["sword_mark"] = true

		# --- 动态数值源纯 0 收益前置依赖（严守零误杀：仅拦截无前置时完全 0 伤害/0 格挡/0 效果的牌） ---
		for val_spec in [raw_amt, raw_hits]:
			if not (val_spec is Dictionary):
				continue
			var vd: Dictionary = val_spec
			var vsrc: String = str(vd.get("source", ""))
			var vbase: int = int(vd.get("base", 0))
			if vsrc == "orb_count" and vbase <= 0:
				requires["orb"] = true
			elif vsrc == "unique_orb_types" and et == "apply_status" and st_id == "temp_focus":
				requires["orb"] = true
			elif vsrc == "all_enemies_poison_sum" and vbase <= 0:
				requires["poison"] = true
			elif vsrc in ["osty_hp", "osty_max_hp", "osty_attacks_this_turn", "osty_attack_cards_in_deck", "osty_attacked_this_turn"] and vbase <= 0:
				requires["osty"] = true
			elif vsrc == "ethereal_played_combat" and vbase <= 0:
				requires["ethereal"] = true
			elif vsrc == "stars_gained_this_turn" and vbase <= 0:
				requires["stars"] = true
			elif vsrc in ["target_status", "target_status_div"] and str(vd.get("status", "")) == "doom" and vbase <= 0:
				requires["doom"] = true

		# 条件依赖检查（如 osty_alive / doom_applied_this_turn / exhaust_pile_gte / target_has_status:poison）
		var conds: Variant = eff.get("conditions", null)
		if conds is Array:
			for c in conds:
				if not (c is Dictionary):
					continue
				var cd: Dictionary = c
				var ctype: String = str(cd.get("type", ""))
				if ctype == "osty_alive":
					requires["osty"] = true
				elif ctype == "doom_applied_this_turn":
					requires["doom"] = true
				elif ctype == "exhaust_pile_gte":
					requires["exhaust"] = true
				elif ctype == "target_has_status" and str(cd.get("status", "")) == "poison":
					requires["poison"] = true

	# 仅保留“自身不提供该机制产出”的纯消费/纯放大依赖（若某牌自身就能产球/召奥斯提/产星，则它就是机制开启牌，绝不拦截！）
	var requires_only: Dictionary = {}
	for rk in requires.keys():
		if not provides.has(rk):
			requires_only[rk] = true

	var res: Dictionary = {"provides": provides, "requires_only": requires_only}
	_mechanic_role_cache[cid] = res
	return res
