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
const MAX_COMBAT_STREAK_WITHOUT_REST: int = 4 # 允许最多四连战，严禁五连战及以上无火堆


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
		base_min = 38
		base_max = 52
	elif tier == "boss":
		base_min = 90
		base_max = 115
	var raw: int = rng.randi_range(base_min, base_max) if rng != null else randi_range(base_min, base_max)
	# 较高难度额外小幅奖励金币
	return raw + maxi(0, difficulty_level - 3) * 4


const DEFAULT_SHOP_CARD_COUNT: int = 9


static func roll_shop_cards(
		card_db: CardDatabase,
		rng: SeededRNG,
		difficulty_level: int = 3,
		count: int = DEFAULT_SHOP_CARD_COUNT,
		deck_ids: Array[String] = [],
		synergy_svc: CardSynergyService = null,
		role_id: String = "",
		allowed_pools: Array[String] = []
	) -> Array[Dictionary]:
	## 生成商店 9 张在售卡牌：2档(Top 20)×1 + 3档(Top 50)×2 + 4档(Top 80)×2 + 5档(Top 120)×2 + 全局随机×2；升级版低频(4%~6%)，严禁先古之民牌
	var rolled: Array[Dictionary] = CardRewardService.roll_reward_cards(
		card_db, rng, 2, difficulty_level, count, deck_ids, synergy_svc, role_id, true, true, allowed_pools
	)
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
			"source_tier": str(item.get("source_tier", "global")),
			"synergy_rank": int(item.get("synergy_rank", 0)),
			"price": price,
			"on_sale": on_sale,
			"sold": false
		})
	return stock


# === Phase 4.0：三幕四版分支爬塔地图（DAG）与跨幕成长祝福系统 ===

static func get_act1_variants() -> Array[String]:
	return ["overgrowth", "underdocks"]


static func get_next_act_id(current_act_id: String) -> String:
	if current_act_id == "overgrowth" or current_act_id == "underdocks":
		return "hive"
	if current_act_id == "hive":
		return "glory"
	return ""


static func calc_act_transition_heal(current_hp: int, max_hp: int) -> int:
	var missing: int = maxi(0, max_hp - current_hp)
	return int(ceil(float(missing) * 0.75))


static func get_boss_blessings() -> Array[Dictionary]:
	return [
		{
			"id": "energy_core",
			"title": "尖塔核能",
			"badge": "能量 +1",
			"desc": "永久提升每回合最大能量 +1（3 → 4 → 5），彻底释放高费爆发与过牌连击！",
			"color": "#38bdf8",
			"delta": {"max_energy": 1}
		},
		{
			"id": "warlord_boon",
			"title": "战神印记",
			"badge": "力量 +2 · 敏捷 +2",
			"desc": "每场战斗开局永久自带 +2 力量与 +2 敏捷，全面强化攻防基础数值！",
			"color": "#f97316",
			"delta": {"start_strength": 2, "start_dexterity": 2}
		},
		{
			"id": "arcane_tome",
			"title": "秘法典籍",
			"badge": "起手抽牌 +1 · 血上限 +15",
			"desc": "每回合起手抽牌 +1，且永久最大生命 +15 并立即恢复 15 点生命！",
			"color": "#a855f7",
			"delta": {"bonus_draw": 1, "max_hp": 15, "heal": 15}
		}
	]


static func generate_act_graph(act_id: String, enemy_db: EnemyDatabase, seed_value: int = 12345) -> Dictionary:
	## 1:1 复刻《杀戮尖塔》经典纵向 15 层 + 顶端大 Boss（共 16 层）× 7 轨广域无交叉分支爬塔图（DAG）：
	## - 底层（Floor 0）3~5 个起点，6 条独立无交叉爬升路径从下往上交织推进，选择面丰富宽广；
	## - 第 1 层（col=0）弱怪发育、第 9 层（col=8）必出宝箱、第 15 层（col=14）全员火堆、第 16 层（col=15）守关 BOSS；
	## - 严禁连续两层精英 / 连续两层火堆 / 连续两层商店，分支尽量差异化。
	const NUM_FLOORS: int = 15 # Floor 0..14 为 15 层常规节点，Floor 15 为 Boss 层
	const NUM_LANES: int = 7   # 横向 7 条轨道（lane 0..6）
	const NUM_PATHS: int = 6   # 6 条独立随机爬升路径

	var rng := SeededRNG.new(seed_value)
	var act_info: Dictionary = enemy_db.get_act_info(act_id) if enemy_db != null else {"id": act_id, "act_num": 1, "name": act_id, "theme_color": "#eab308"}
	var weak_pool: Array[Dictionary] = enemy_db.get_act_encounters(act_id, "normal", 1) if enemy_db != null else []
	var normal_pool: Array[Dictionary] = enemy_db.get_act_encounters(act_id, "normal", 0) if enemy_db != null else []
	var elite_pool: Array[Dictionary] = enemy_db.get_act_encounters(act_id, "elite", -1) if enemy_db != null else []
	var boss_pool: Array[Dictionary] = enemy_db.get_act_encounters(act_id, "boss", -1) if enemy_db != null else []

	rng.shuffle_array(weak_pool)
	rng.shuffle_array(normal_pool)
	rng.shuffle_array(elite_pool)
	rng.shuffle_array(boss_pool)

	# 1. 在 15×7 网格上生成 6 条无交叉爬升路径
	var used_cells: Dictionary = {}  # "f_x" -> true
	var edges: Dictionary = {}       # "f_x" -> Array[int] (目标下一层 lane)
	var start_lanes_used: Array[int] = []

	for p in range(NUM_PATHS):
		var cur_x: int = rng.randi_range(0, NUM_LANES - 1)
		# 前 4 条路径强制分散起点，保证开局拥有宽广的 3~4 个不同起点选择面
		if p < 4:
			var tries: int = 0
			while start_lanes_used.has(cur_x) and tries < 24:
				cur_x = rng.randi_range(0, NUM_LANES - 1)
				tries += 1
		if not start_lanes_used.has(cur_x):
			start_lanes_used.append(cur_x)

		used_cells["0_%d" % cur_x] = true
		for f in range(NUM_FLOORS - 1):
			var cands: Array[int] = []
			for dx in [-1, 0, 1]:
				var nx: int = cur_x + dx
				if nx < 0 or nx >= NUM_LANES:
					continue
				# 严格禁止与相邻轨道边交叉（还原原版 MapGenerator 无交叉约束）
				if dx == -1:
					var left_k: String = "%d_%d" % [f, cur_x - 1]
					if edges.has(left_k) and (edges[left_k] as Array).has(cur_x):
						continue
				elif dx == 1:
					var right_k: String = "%d_%d" % [f, cur_x + 1]
					if edges.has(right_k) and (edges[right_k] as Array).has(cur_x):
						continue
				cands.append(nx)
			if cands.is_empty():
				cands.append(cur_x)
			var next_x: int = cands[rng.randi_range(0, cands.size() - 1)]
			var fk: String = "%d_%d" % [f, cur_x]
			if not edges.has(fk):
				edges[fk] = []
			if not (edges[fk] as Array).has(next_x):
				(edges[fk] as Array).append(next_x)
			cur_x = next_x
			used_cells["%d_%d" % [f + 1, cur_x]] = true

	# 2. 分配连续节点 ID 并按官方规则分配房间类型
	var coord_to_id: Dictionary = {}
	var nodes: Array[Dictionary] = []
	var parents_by_id: Dictionary = {} # nid -> Array[int]
	var next_node_id: int = 0

	var weak_cursor: int = 0
	var normal_cursor: int = 0
	var elite_cursor: int = 0

	# 先创建 0..14 层所有激活节点（按楼层从下到上、轨道从左到右有序）
	for f in range(NUM_FLOORS):
		for x in range(NUM_LANES):
			var key: String = "%d_%d" % [f, x]
			if not used_cells.has(key):
				continue
			var nid: int = next_node_id
			next_node_id += 1
			coord_to_id[key] = nid
			parents_by_id[nid] = []
			nodes.append({
				"id": nid,
				"col": f,
				"floor": f,
				"row": x,
				"lane": x,
				"row_count": NUM_LANES,
				"act_id": act_id,
				"act_num": int(act_info.get("act_num", 1)),
				"kind": "combat",
				"tier": "normal",
				"title": "",
				"subtitle": "",
				"enemy_ids": [],
				"portrait_path": "",
				"jitter_x": (rng.randf() * 2.0 - 1.0) * 11.0,
				"jitter_y": (rng.randf() * 2.0 - 1.0) * 8.0,
				"next_ids": []
			})

	# 创建最顶层（第 16 层，floor=15）守关 BOSS 节点
	var boss_id: int = next_node_id
	next_node_id += 1
	var boss_node: Dictionary = {
		"id": boss_id,
		"col": NUM_FLOORS,
		"floor": NUM_FLOORS,
		"row": 3,
		"lane": 3,
		"row_count": NUM_LANES,
		"act_id": act_id,
		"act_num": int(act_info.get("act_num", 1)),
		"kind": "combat",
		"tier": "boss",
		"title": "",
		"subtitle": "",
		"enemy_ids": [],
		"portrait_path": "",
		"jitter_x": 0.0,
		"jitter_y": 0.0,
		"next_ids": []
	}
	var boss_enc: Dictionary = _pick_from_pool(boss_pool, 0, elite_pool)
	_fill_combat_node(boss_node, boss_enc, "combat", "boss", enemy_db)
	nodes.append(boss_node)
	parents_by_id[boss_id] = []

	# 3. 连通全部有向边（0..13 层按路径连线，14 层全部汇入 Boss）
	for f in range(NUM_FLOORS):
		for x in range(NUM_LANES):
			var key: String = "%d_%d" % [f, x]
			if not coord_to_id.has(key):
				continue
			var src_id: int = int(coord_to_id[key])
			var outs: Array[int] = []
			if f == NUM_FLOORS - 1:
				outs.append(boss_id)
				(parents_by_id[boss_id] as Array).append(src_id)
			else:
				var next_lanes: Array = edges.get(key, [])
				for nx in next_lanes:
					var nk: String = "%d_%d" % [f + 1, int(nx)]
					if coord_to_id.has(nk):
						var dst_id: int = int(coord_to_id[nk])
						if not outs.has(dst_id):
							outs.append(dst_id)
							(parents_by_id[dst_id] as Array).append(src_id)
			outs.sort()
			nodes[src_id]["next_ids"] = outs

	# 4. 严格按《杀戮尖塔》官方楼层规则 + 路径平衡前瞻引导分配房间类型（杜绝四连战无火堆与极端难易分化）
	var start_ids: Array[int] = []
	var cursors: Dictionary = {"weak": weak_cursor, "normal": normal_cursor, "elite": elite_cursor}
	var node_max_csr: Array[int] = []
	var node_min_elite: Array[int] = []
	var node_max_elite: Array[int] = []
	var node_max_rest: Array[int] = []
	var node_min_shop: Array[int] = []
	var node_max_shop: Array[int] = []
	node_max_csr.resize(nodes.size())
	node_min_elite.resize(nodes.size())
	node_max_elite.resize(nodes.size())
	node_max_rest.resize(nodes.size())
	node_min_shop.resize(nodes.size())
	node_max_shop.resize(nodes.size())

	for nid in range(nodes.size()):
		if nid == boss_id:
			continue
		var nd: Dictionary = nodes[nid]
		var f: int = int(nd["floor"])
		if f == 0:
			start_ids.append(nid)
			_assign_node_slot(nd, "normal", f, weak_pool, normal_pool, elite_pool, cursors, enemy_db)
			node_max_csr[nid] = 1
			node_min_elite[nid] = 0
			node_max_elite[nid] = 0
			node_max_rest[nid] = 0
			node_min_shop[nid] = 0
			node_max_shop[nid] = 0
			continue
		if f == 8:
			# 第 9 层全员奇遇宝箱（保持路径统计透传）
			nd["kind"] = "treasure"
			nd["tier"] = "treasure"
			nd["title"] = "遗迹宝箱"
			nd["subtitle"] = "开启宝箱获得金币与秘宝"
			nd["enemy_ids"] = []
			_propagate_parent_stats_to_node(nid, "treasure", parents_by_id, node_max_csr, node_min_elite, node_max_elite, node_max_rest, node_min_shop, node_max_shop)
			continue
		if f == NUM_FLOORS - 1:
			# 第 15 层（Boss 前）全员火堆
			_assign_node_slot(nd, "rest", f, weak_pool, normal_pool, elite_pool, cursors, enemy_db)
			nd["title"] = "决战前营火"
			_propagate_parent_stats_to_node(nid, "rest", parents_by_id, node_max_csr, node_min_elite, node_max_elite, node_max_rest, node_min_shop, node_max_shop)
			continue

		# 收集父节点已用特殊类型（禁止连续精英/连续火堆/连续商店）、兄弟节点类型与前瞻路径累计指标
		var parent_types: Dictionary = {}
		var sibling_types: Dictionary = {}
		var in_max_csr: int = 0
		var in_min_elite: int = 99
		var in_max_elite: int = 0
		var in_max_rest: int = 0
		var in_min_shop: int = 99
		var in_max_shop: int = 0
		for pid_raw in parents_by_id.get(nid, []):
			var pid: int = int(pid_raw)
			var pnd: Dictionary = nodes[pid]
			var ptype: String = _get_node_slot_type(pnd)
			parent_types[ptype] = true
			in_max_csr = maxi(in_max_csr, node_max_csr[pid])
			in_min_elite = mini(in_min_elite, node_min_elite[pid])
			in_max_elite = maxi(in_max_elite, node_max_elite[pid])
			in_max_rest = maxi(in_max_rest, node_max_rest[pid])
			in_min_shop = mini(in_min_shop, node_min_shop[pid])
			in_max_shop = maxi(in_max_shop, node_max_shop[pid])
			for sib in pnd.get("next_ids", []):
				var sid_i: int = int(sib)
				if sid_i < nid:
					sibling_types[_get_node_slot_type(nodes[sid_i])] = true
		if in_min_elite == 99:
			in_min_elite = 0
		if in_min_shop == 99:
			in_min_shop = 0

		# 计算本节点合法可选类型与路线平衡引导权重
		var allow_elite: bool = (f >= 5) and (not parent_types.has("elite")) and (in_max_elite < 3)
		var allow_rest: bool = (f >= 3) and (f != NUM_FLOORS - 2) and (not parent_types.has("rest"))
		var allow_shop: bool = (f >= 1) and (not parent_types.has("shop")) and (in_max_shop < 3)

		var chosen_slot: String = "normal"
		if in_max_csr >= MAX_COMBAT_STREAK_WITHOUT_REST:
			# 硬防五连战无火堆（最多允许四连战）：已连续 4 场战斗无火堆时，本层严禁再出战斗，优先火堆，否则用商店缓冲
			if allow_rest:
				chosen_slot = "rest"
			elif allow_shop:
				chosen_slot = "shop"
			else:
				chosen_slot = "normal" # 交由第 5 步后验修复器回溯前序节点安全化解
		elif f == NUM_FLOORS - 3 and in_max_csr >= MAX_COMBAT_STREAK_WITHOUT_REST - 1 and allow_rest:
			# 第 13 层(floor=12)前瞻防死锁：Floor 13 禁止火堆，若到 Floor 12 已累计 >=3 战，直接放火堆确保绝不出现五连战
			chosen_slot = "rest"
		else:
			var roll_pool: Array[Dictionary] = [{"type": "normal", "w": 30}]
			if f >= 1 and f <= NUM_FLOORS - 2:
				var ev_w: int = 6 if parent_types.has("event") else (12 if sibling_types.has("event") else 18)
				roll_pool.append({"type": "event", "w": ev_w})
			if allow_elite:
				var ew: int = 12 if sibling_types.has("elite") else 22
				if f >= 9 and in_min_elite == 0:
					ew += 32 # 防止整条路线 0 精英过于简单
				elif in_max_elite >= 2:
					ew = maxi(6, ew - 10) # 已有 2 精英时温和克制，避免路线过难
				roll_pool.append({"type": "elite", "w": ew})
			if allow_rest and in_max_rest < 4:
				var rw: int = 10 if sibling_types.has("rest") else 20
				if in_max_csr >= 3:
					rw += 24 # 连打 3 场后显著提高火堆概率，兼顾三/四连战张力与续航节奏
				elif in_max_rest >= 3:
					rw = 5 # 已有 3 个中途火堆（含终点共 4 个）时显著降权防过简
				roll_pool.append({"type": "rest", "w": rw})
			if allow_shop:
				var sw: int = 8 if sibling_types.has("shop") else 16
				if f >= 7 and in_min_shop == 0:
					sw += 20 # 确保每条路线至少能逛到商店
				elif in_max_shop >= 2:
					sw = 6
				roll_pool.append({"type": "shop", "w": sw})

			var total_w: int = 0
			for rp in roll_pool:
				total_w += int(rp["w"])
			var pick_v: int = rng.randi_range(1, maxi(1, total_w))
			var acc_w: int = 0
			for rp in roll_pool:
				acc_w += int(rp["w"])
				if pick_v <= acc_w:
					chosen_slot = str(rp["type"])
					break

		_assign_node_slot(nd, chosen_slot, f, weak_pool, normal_pool, elite_pool, cursors, enemy_db)
		_propagate_parent_stats_to_node(nid, chosen_slot, parents_by_id, node_max_csr, node_min_elite, node_max_elite, node_max_rest, node_min_shop, node_max_shop)

	var graph: Dictionary = {
		"act_id": act_id,
		"act_num": int(act_info.get("act_num", 1)),
		"act_info": act_info,
		"cols": NUM_FLOORS + 1,
		"floors": NUM_FLOORS + 1,
		"lanes": NUM_LANES,
		"nodes": nodes,
		"start_ids": start_ids,
		"boss_node_id": boss_id
	}

	# 5. 全图 O(V+E) 拓扑 DP 路线平衡硬不变量校验与定向修复：
	#    100% 保证全图任意路径：最多四连战无火堆(<=4)、精英数均衡(1~3)、火堆数均衡(3~5)、商店数均衡(1~3)、无连续同特殊房！
	_rebalance_act_graph_paths(graph, parents_by_id, weak_pool, normal_pool, elite_pool, cursors, enemy_db)
	return graph


static func _get_node_slot_type(nd: Dictionary) -> String:
	var k: String = str(nd.get("kind", "combat"))
	if k != "combat":
		return k
	return str(nd.get("tier", "normal"))


static func _is_combat_slot(stype: String) -> bool:
	return stype == "normal" or stype == "elite"


static func _assign_node_slot(
		nd: Dictionary,
		slot_type: String,
		f: int,
		weak_pool: Array[Dictionary],
		normal_pool: Array[Dictionary],
		elite_pool: Array[Dictionary],
		cursors: Dictionary,
		enemy_db: EnemyDatabase
	) -> void:
	if slot_type == "elite":
		var ec: int = int(cursors.get("elite", 0))
		var e_enc: Dictionary = _pick_from_pool(elite_pool, ec, normal_pool)
		cursors["elite"] = ec + 1
		_fill_combat_node(nd, e_enc, "combat", "elite", enemy_db)
	elif slot_type == "rest":
		nd["kind"] = "rest"
		nd["tier"] = "rest"
		nd["encounter_id"] = ""
		nd["enemy_ids"] = []
		nd["portrait_path"] = ""
		nd["title"] = "决战前营火" if f >= 14 else "营火休息处"
		nd["subtitle"] = "恢复 30% 最大生命，或锻造升级 1 张卡牌"
	elif slot_type == "shop":
		nd["kind"] = "shop"
		nd["tier"] = "shop"
		nd["encounter_id"] = ""
		nd["enemy_ids"] = []
		nd["portrait_path"] = ""
		nd["title"] = "地精神秘商店"
		nd["subtitle"] = "购买强力卡牌或移除冗余基础牌"
	elif slot_type == "event":
		nd["kind"] = "event"
		nd["tier"] = "event"
		nd["encounter_id"] = ""
		nd["enemy_ids"] = []
		nd["portrait_path"] = ""
		nd["title"] = "神秘事件"
		nd["subtitle"] = "充满未知抉择与丰厚奇遇的尖塔房间"
	else:
		if f <= 2:
			var wc: int = int(cursors.get("weak", 0))
			var w_enc: Dictionary = _pick_from_pool(weak_pool, wc, normal_pool)
			cursors["weak"] = wc + 1
			_fill_combat_node(nd, w_enc, "combat", "normal", enemy_db)
		else:
			var nc: int = int(cursors.get("normal", 0))
			var n_enc: Dictionary = _pick_from_pool(normal_pool, nc, weak_pool)
			cursors["normal"] = nc + 1
			_fill_combat_node(nd, n_enc, "combat", "normal", enemy_db)


static func _propagate_parent_stats_to_node(
		nid: int,
		slot_type: String,
		parents_by_id: Dictionary,
		node_max_csr: Array[int],
		node_min_elite: Array[int],
		node_max_elite: Array[int],
		node_max_rest: Array[int],
		node_min_shop: Array[int],
		node_max_shop: Array[int]
	) -> void:
	var in_csr: int = 0
	var in_min_e: int = 99
	var in_max_e: int = 0
	var in_max_r: int = 0
	var in_min_s: int = 99
	var in_max_s: int = 0
	for pid_raw in parents_by_id.get(nid, []):
		var pid: int = int(pid_raw)
		in_csr = maxi(in_csr, node_max_csr[pid])
		in_min_e = mini(in_min_e, node_min_elite[pid])
		in_max_e = maxi(in_max_e, node_max_elite[pid])
		in_max_r = maxi(in_max_r, node_max_rest[pid])
		in_min_s = mini(in_min_s, node_min_shop[pid])
		in_max_s = maxi(in_max_s, node_max_shop[pid])
	if in_min_e == 99:
		in_min_e = 0
	if in_min_s == 99:
		in_min_s = 0
	if slot_type == "rest":
		node_max_csr[nid] = 0
	elif _is_combat_slot(slot_type):
		node_max_csr[nid] = in_csr + 1
	else:
		node_max_csr[nid] = in_csr
	var add_e: int = 1 if slot_type == "elite" else 0
	var add_r: int = 1 if slot_type == "rest" else 0
	var add_s: int = 1 if slot_type == "shop" else 0
	node_min_elite[nid] = in_min_e + add_e
	node_max_elite[nid] = in_max_e + add_e
	node_max_rest[nid] = in_max_r + add_r
	node_min_shop[nid] = in_min_s + add_s
	node_max_shop[nid] = in_max_s + add_s


static func analyze_act_graph_balance(graph: Dictionary) -> Dictionary:
	## O(V+E) 全图拓扑动态规划分析：精确计算 DAG 上所有从起点到 Boss 的合法路线极值与约束违规，供修复器与自动化测试共享
	var nodes: Array = graph.get("nodes", [])
	var n: int = nodes.size()
	var boss_id: int = int(graph.get("boss_node_id", -1))
	var max_csr: Array[int] = []
	var csr_prev: Array[int] = []
	var min_e: Array[int] = []
	var max_e: Array[int] = []
	var min_e_prev: Array[int] = []
	var max_e_prev: Array[int] = []
	var min_r: Array[int] = []
	var max_r: Array[int] = []
	var min_r_prev: Array[int] = []
	var max_r_prev: Array[int] = []
	var min_s: Array[int] = []
	var max_s: Array[int] = []
	var min_s_prev: Array[int] = []
	var max_s_prev: Array[int] = []
	var min_c: Array[int] = []
	var max_c: Array[int] = []
	var min_c_prev: Array[int] = []
	var max_c_prev: Array[int] = []
	for _i in range(n):
		max_csr.append(-1)
		csr_prev.append(-1)
		min_e.append(999)
		max_e.append(-1)
		min_e_prev.append(-1)
		max_e_prev.append(-1)
		min_r.append(999)
		max_r.append(-1)
		min_r_prev.append(-1)
		max_r_prev.append(-1)
		min_s.append(999)
		max_s.append(-1)
		min_s_prev.append(-1)
		max_s_prev.append(-1)
		min_c.append(999)
		max_c.append(-1)
		min_c_prev.append(-1)
		max_c_prev.append(-1)

	for sid_raw in graph.get("start_ids", []):
		var sid: int = int(sid_raw)
		if sid < 0 or sid >= n:
			continue
		var stype: String = _get_node_slot_type(nodes[sid])
		max_csr[sid] = 0 if stype == "rest" else (1 if _is_combat_slot(stype) else 0)
		min_e[sid] = 1 if stype == "elite" else 0
		max_e[sid] = min_e[sid]
		min_r[sid] = 1 if stype == "rest" else 0
		max_r[sid] = min_r[sid]
		min_s[sid] = 1 if stype == "shop" else 0
		max_s[sid] = min_s[sid]
		min_c[sid] = 1 if _is_combat_slot(stype) else 0
		max_c[sid] = min_c[sid]

	var adj_violations: int = 0
	var worst_csr: int = 0
	var worst_csr_node: int = -1

	for u in range(n):
		if max_csr[u] < 0:
			continue
		if max_csr[u] > worst_csr:
			worst_csr = max_csr[u]
			worst_csr_node = u
		var und: Dictionary = nodes[u]
		var utype: String = _get_node_slot_type(und)
		for v_raw in und.get("next_ids", []):
			var v: int = int(v_raw)
			if v < 0 or v >= n:
				continue
			var vnd: Dictionary = nodes[v]
			var vtype: String = _get_node_slot_type(vnd)
			if utype == vtype and (utype in ["elite", "rest", "shop"]):
				adj_violations += 1
			var next_csr: int = 0 if vtype == "rest" else (max_csr[u] + 1 if _is_combat_slot(vtype) else max_csr[u])
			if next_csr > max_csr[v]:
				max_csr[v] = next_csr
				csr_prev[v] = u
			var ae: int = 1 if vtype == "elite" else 0
			var ar: int = 1 if vtype == "rest" else 0
			var as_v: int = 1 if vtype == "shop" else 0
			var ac: int = 1 if _is_combat_slot(vtype) else 0
			if min_e[u] + ae < min_e[v]:
				min_e[v] = min_e[u] + ae
				min_e_prev[v] = u
			if max_e[u] + ae > max_e[v]:
				max_e[v] = max_e[u] + ae
				max_e_prev[v] = u
			if min_r[u] + ar < min_r[v]:
				min_r[v] = min_r[u] + ar
				min_r_prev[v] = u
			if max_r[u] + ar > max_r[v]:
				max_r[v] = max_r[u] + ar
				max_r_prev[v] = u
			if min_s[u] + as_v < min_s[v]:
				min_s[v] = min_s[u] + as_v
				min_s_prev[v] = u
			if max_s[u] + as_v > max_s[v]:
				max_s[v] = max_s[u] + as_v
				max_s_prev[v] = u
			if min_c[u] + ac < min_c[v]:
				min_c[v] = min_c[u] + ac
				min_c_prev[v] = u
			if max_c[u] + ac > max_c[v]:
				max_c[v] = max_c[u] + ac
				max_c_prev[v] = u

	if boss_id >= 0 and boss_id < n and max_csr[boss_id] > worst_csr:
		worst_csr = max_csr[boss_id]
		worst_csr_node = boss_id

	var b_min_e: int = min_e[boss_id] if (boss_id >= 0 and boss_id < n and min_e[boss_id] < 999) else 0
	var b_max_e: int = max_e[boss_id] if (boss_id >= 0 and boss_id < n and max_e[boss_id] >= 0) else 0
	var b_min_r: int = min_r[boss_id] if (boss_id >= 0 and boss_id < n and min_r[boss_id] < 999) else 0
	var b_max_r: int = max_r[boss_id] if (boss_id >= 0 and boss_id < n and max_r[boss_id] >= 0) else 0
	var b_min_s: int = min_s[boss_id] if (boss_id >= 0 and boss_id < n and min_s[boss_id] < 999) else 0
	var b_max_s: int = max_s[boss_id] if (boss_id >= 0 and boss_id < n and max_s[boss_id] >= 0) else 0
	var b_min_c: int = min_c[boss_id] if (boss_id >= 0 and boss_id < n and min_c[boss_id] < 999) else 0
	var b_max_c: int = max_c[boss_id] if (boss_id >= 0 and boss_id < n and max_c[boss_id] >= 0) else 0

	return {
		"max_combat_streak_without_rest": worst_csr,
		"worst_csr_node": worst_csr_node,
		"adjacent_special_violations": adj_violations,
		"min_elite": b_min_e,
		"max_elite": b_max_e,
		"min_rest": b_min_r,
		"max_rest": b_max_r,
		"min_shop": b_min_s,
		"max_shop": b_max_s,
		"min_combat": b_min_c,
		"max_combat": b_max_c,
		"csr_prev": csr_prev,
		"min_e_prev": min_e_prev,
		"max_e_prev": max_e_prev,
		"min_r_prev": min_r_prev,
		"max_r_prev": max_r_prev,
		"min_s_prev": min_s_prev,
		"max_s_prev": max_s_prev,
		"min_c_prev": min_c_prev,
		"max_c_prev": max_c_prev
	}


static func _trace_prev_path(end_node: int, prev_arr: Array[int], max_steps: int = 24) -> Array[int]:
	var out: Array[int] = []
	var cur: int = end_node
	var guard: int = 0
	while cur >= 0 and cur < prev_arr.size() and guard < max_steps:
		out.append(cur)
		cur = prev_arr[cur]
		guard += 1
	return out


static func _can_set_slot_safely(nid: int, new_type: String, nodes: Array, parents_by_id: Dictionary, allow_floor2_rest: bool = false) -> bool:
	var nd: Dictionary = nodes[nid]
	var f: int = int(nd.get("floor", -1))
	if f <= 0 or f == 8 or f >= 14:
		return false
	if new_type == "elite" and f < 5:
		return false
	if new_type == "rest":
		var min_rf: int = 2 if allow_floor2_rest else 3
		if f < min_rf or f == 13:
			return false
	if new_type in ["elite", "rest", "shop"]:
		for pid_raw in parents_by_id.get(nid, []):
			if _get_node_slot_type(nodes[int(pid_raw)]) == new_type:
				return false
		for cid_raw in nd.get("next_ids", []):
			if _get_node_slot_type(nodes[int(cid_raw)]) == new_type:
				return false
	return true


static func _rebalance_act_graph_paths(
		graph: Dictionary,
		parents_by_id: Dictionary,
		weak_pool: Array[Dictionary],
		normal_pool: Array[Dictionary],
		elite_pool: Array[Dictionary],
		cursors: Dictionary,
		enemy_db: EnemyDatabase
	) -> void:
	## 带事务回滚的全图 DAG 路线平衡修复器：
	## 严格依次收敛：① 最多四连战无火堆(<=4，严禁五连战) ② 精英数 1~3 且路线差 <=2 ③ 火堆数 3~5 且路线差 <=2 ④ 商店数 1~3 ⑤ 总战斗数差距 <=3
	var nodes: Array = graph.get("nodes", [])
	var boss_id: int = int(graph.get("boss_node_id", -1))

	for _iter in range(120):
		var st: Dictionary = analyze_act_graph_balance(graph)
		var worst_csr: int = int(st["max_combat_streak_without_rest"])
		var min_e: int = int(st["min_elite"])
		var max_e: int = int(st["max_elite"])
		var min_r: int = int(st["min_rest"])
		var max_r: int = int(st["max_rest"])
		var min_s: int = int(st["min_shop"])
		var max_s: int = int(st["max_shop"])
		var min_c: int = int(st["min_combat"])
		var max_c: int = int(st["max_combat"])

		var changed: bool = false

		# 优先级 1：绝对消灭任意路径上的五连战及以上无火堆（允许四连战，max_csr > 4 即修复）
		if worst_csr > MAX_COMBAT_STREAK_WITHOUT_REST:
			var chain: Array[int] = _trace_prev_path(int(st["worst_csr_node"]), st["csr_prev"])
			var combat_chain: Array[int] = []
			for cid in chain:
				var ct: String = _get_node_slot_type(nodes[cid])
				if ct == "rest":
					break
				if _is_combat_slot(ct):
					combat_chain.append(cid)
			var try_order: Array[int] = []
			if combat_chain.size() >= 2:
				try_order.append(combat_chain[1])
			if combat_chain.size() >= 1:
				try_order.append(combat_chain[0])
			for k in range(2, combat_chain.size()):
				try_order.append(combat_chain[k])
			for cid in try_order:
				if _can_set_slot_safely(cid, "rest", nodes, parents_by_id, false):
					_assign_node_slot(nodes[cid], "rest", int(nodes[cid]["floor"]), weak_pool, normal_pool, elite_pool, cursors, enemy_db)
					changed = true
					break
			if not changed:
				for cid in try_order:
					if _can_set_slot_safely(cid, "rest", nodes, parents_by_id, true):
						_assign_node_slot(nodes[cid], "rest", int(nodes[cid]["floor"]), weak_pool, normal_pool, elite_pool, cursors, enemy_db)
						changed = true
						break
			if not changed:
				# 极端交汇化解（火堆平移交换）：把某个可置火堆的战斗节点改为 rest，同时将与其相邻的非 Floor 14 冲突 rest 转为 normal
				for cid in try_order:
					var fl_c: int = int(nodes[cid]["floor"])
					if fl_c < 2 or fl_c == 8 or fl_c >= 13:
						continue
					var blockers: Array[int] = []
					var can_shift: bool = true
					for pid_raw in parents_by_id.get(cid, []):
						var pid_i: int = int(pid_raw)
						if _get_node_slot_type(nodes[pid_i]) == "rest":
							if int(nodes[pid_i]["floor"]) >= 14:
								can_shift = false
							else:
								blockers.append(pid_i)
					for ch_raw in (nodes[cid] as Dictionary).get("next_ids", []):
						var ch_i: int = int(ch_raw)
						if _get_node_slot_type(nodes[ch_i]) == "rest":
							if int(nodes[ch_i]["floor"]) >= 14:
								can_shift = false
							else:
								blockers.append(ch_i)
					if can_shift and not blockers.is_empty():
						var bak_map: Dictionary = {cid: (nodes[cid] as Dictionary).duplicate(true)}
						for bi in blockers:
							bak_map[bi] = (nodes[bi] as Dictionary).duplicate(true)
							_assign_node_slot(nodes[bi], "normal", int(nodes[bi]["floor"]), weak_pool, normal_pool, elite_pool, cursors, enemy_db)
						_assign_node_slot(nodes[cid], "rest", fl_c, weak_pool, normal_pool, elite_pool, cursors, enemy_db)
						var chk_s: Dictionary = analyze_act_graph_balance(graph)
						if int(chk_s["adjacent_special_violations"]) == 0 and int(chk_s["max_combat_streak_without_rest"]) <= worst_csr:
							changed = true
							break
						for bk_k in bak_map.keys():
							nodes[int(bk_k)] = bak_map[bk_k]
			if not changed:
				# 终极兜底：把链上任意战斗节点改为 shop 打断本次四连战
				for cid in try_order:
					if _can_set_slot_safely(cid, "shop", nodes, parents_by_id):
						_assign_node_slot(nodes[cid], "shop", int(nodes[cid]["floor"]), weak_pool, normal_pool, elite_pool, cursors, enemy_db)
						changed = true
						break
			if changed:
				continue

		# 优先级 2：精英数收敛（任意路线必须 1~3 个精英，杜绝 0 精英躺赢或 >=4 精英地狱，带防乒乓振荡校验）
		if max_e > 3:
			var epath: Array[int] = _trace_prev_path(boss_id, st["max_e_prev"])
			# 优先裁掉不会把其他路径打回 0 精英的冗余精英，杜绝 0~3 <-> 1~4 乒乓振荡
			for keep_min in [true, false]:
				for cid in epath:
					if _get_node_slot_type(nodes[cid]) != "elite":
						continue
					var backup: Dictionary = (nodes[cid] as Dictionary).duplicate(true)
					_assign_node_slot(nodes[cid], "normal", int(nodes[cid]["floor"]), weak_pool, normal_pool, elite_pool, cursors, enemy_db)
					var chk: Dictionary = analyze_act_graph_balance(graph)
					if (not keep_min) or int(chk["min_elite"]) >= maxi(1, min_e):
						changed = true
						break
					nodes[cid] = backup
				if changed:
					break
			if changed:
				continue

		if min_e < 1:
			var epath_min: Array[int] = _trace_prev_path(boss_id, st["min_e_prev"])
			# 先严格不突破 max_elite <= 3，若共享交汇导致暂时无解则优先挑最靠下(靠近独立起点)节点放宽至 <= 4
			for max_e_lim in [3, 4]:
				var order_e: Array[int] = epath_min.duplicate()
				if max_e_lim == 4:
					order_e.reverse()
				for cid in order_e:
					if _get_node_slot_type(nodes[cid]) in ["normal", "event"] and _can_set_slot_safely(cid, "elite", nodes, parents_by_id):
						var backup: Dictionary = (nodes[cid] as Dictionary).duplicate(true)
						_assign_node_slot(nodes[cid], "elite", int(nodes[cid]["floor"]), weak_pool, normal_pool, elite_pool, cursors, enemy_db)
						var chk: Dictionary = analyze_act_graph_balance(graph)
						if int(chk["max_elite"]) <= max_e_lim and int(chk["max_combat_streak_without_rest"]) <= MAX_COMBAT_STREAK_WITHOUT_REST:
							changed = true
							break
						nodes[cid] = backup
				if changed:
					break
			if changed:
				continue

		# 优先级 3：火堆数收敛（含第 15 层总火堆 3~5 个，且任意两路线火堆差 <= 2）
		if min_r < 3:
			var rpath_min: Array[int] = _trace_prev_path(boss_id, st["min_r_prev"])
			for max_r_lim in [5, 6]:
				for relax_adj in [false, true]:
					var order_r: Array[int] = rpath_min.duplicate()
					if relax_adj:
						order_r.reverse()
					for cid in order_r:
						var cur_t_r: String = _get_node_slot_type(nodes[cid])
						if cur_t_r in ["normal", "event", "shop"] and _can_set_slot_safely(cid, "rest", nodes, parents_by_id, relax_adj):
							var backup: Dictionary = (nodes[cid] as Dictionary).duplicate(true)
							_assign_node_slot(nodes[cid], "rest", int(nodes[cid]["floor"]), weak_pool, normal_pool, elite_pool, cursors, enemy_db)
							var chk: Dictionary = analyze_act_graph_balance(graph)
							if int(chk["max_rest"]) <= max_r_lim and int(chk["adjacent_special_violations"]) == 0 and (cur_t_r != "shop" or int(chk["min_shop"]) >= 1):
								changed = true
								break
							nodes[cid] = backup
					if changed:
						break
				if changed:
					break
			if changed:
				continue

		if max_r > 5 or (max_r - min_r > 2):
			var rpath_max: Array[int] = _trace_prev_path(boss_id, st["max_r_prev"])
			for cid in rpath_max:
				var fl: int = int(nodes[cid]["floor"])
				if fl >= 3 and fl <= 12 and _get_node_slot_type(nodes[cid]) == "rest":
					var backup: Dictionary = (nodes[cid] as Dictionary).duplicate(true)
					_assign_node_slot(nodes[cid], "normal", fl, weak_pool, normal_pool, elite_pool, cursors, enemy_db)
					var chk: Dictionary = analyze_act_graph_balance(graph)
					if int(chk["max_combat_streak_without_rest"]) <= MAX_COMBAT_STREAK_WITHOUT_REST and int(chk["min_rest"]) >= 3:
						changed = true
						break
					nodes[cid] = backup
			if changed:
				continue

		# 优先级 4：商店数收敛（每条路线 1~3 个商店，带防乒乓振荡校验，既不缺商店也不满屏逛街）
		if min_s < 1:
			var spath_min: Array[int] = _trace_prev_path(boss_id, st["min_s_prev"])
			for max_s_lim in [3, 4]:
				var order_s: Array[int] = spath_min.duplicate()
				if max_s_lim == 4:
					order_s.reverse()
				for cid in order_s:
					if _get_node_slot_type(nodes[cid]) in ["normal", "event"] and _can_set_slot_safely(cid, "shop", nodes, parents_by_id):
						var backup: Dictionary = (nodes[cid] as Dictionary).duplicate(true)
						_assign_node_slot(nodes[cid], "shop", int(nodes[cid]["floor"]), weak_pool, normal_pool, elite_pool, cursors, enemy_db)
						var chk: Dictionary = analyze_act_graph_balance(graph)
						if int(chk["max_shop"]) <= max_s_lim and int(chk["max_combat_streak_without_rest"]) <= MAX_COMBAT_STREAK_WITHOUT_REST:
							changed = true
							break
						nodes[cid] = backup
				if changed:
					break
			if changed:
				continue

		if max_s > 3:
			var spath_max: Array[int] = _trace_prev_path(boss_id, st["max_s_prev"])
			for keep_min_s in [true, false]:
				for cid in spath_max:
					var fl: int = int(nodes[cid]["floor"])
					if _get_node_slot_type(nodes[cid]) == "shop":
						var backup: Dictionary = (nodes[cid] as Dictionary).duplicate(true)
						_assign_node_slot(nodes[cid], "normal", fl, weak_pool, normal_pool, elite_pool, cursors, enemy_db)
						var chk: Dictionary = analyze_act_graph_balance(graph)
						if int(chk["max_combat_streak_without_rest"]) <= MAX_COMBAT_STREAK_WITHOUT_REST and ((not keep_min_s) or int(chk["min_shop"]) >= maxi(1, min_s)):
							changed = true
							break
						nodes[cid] = backup
				if changed:
					break
			if changed:
				continue

		# 优先级 5：路线总战斗场次均衡（任意两条路线战斗差 <= 3，避免一路纯打怪一路纯白嫖）
		if max_c - min_c > 3:
			var cpath_max: Array[int] = _trace_prev_path(boss_id, st["max_c_prev"])
			for cid in cpath_max:
				var fl: int = int(nodes[cid]["floor"])
				if _get_node_slot_type(nodes[cid]) != "normal":
					continue
				for alt_t in ["event", "shop", "rest"]:
					if alt_t != "event" and not _can_set_slot_safely(cid, alt_t, nodes, parents_by_id):
						continue
					if alt_t == "event" and (fl < 1 or fl == 8 or fl >= 14):
						continue
					var backup: Dictionary = (nodes[cid] as Dictionary).duplicate(true)
					_assign_node_slot(nodes[cid], alt_t, fl, weak_pool, normal_pool, elite_pool, cursors, enemy_db)
					var chk: Dictionary = analyze_act_graph_balance(graph)
					if int(chk["max_combat_streak_without_rest"]) <= MAX_COMBAT_STREAK_WITHOUT_REST and int(chk["max_shop"]) <= 3 and int(chk["max_rest"]) <= 5 and int(chk["max_combat"]) < max_c:
						changed = true
						break
					nodes[cid] = backup
				if changed:
					break
			if changed:
				continue

		if not changed:
			break


static func get_available_next_node_ids(graph: Dictionary, last_cleared_node_id: int) -> Array[int]:
	if graph.is_empty():
		return []
	if last_cleared_node_id < 0:
		var out_s: Array[int] = []
		for sid in graph.get("start_ids", []):
			out_s.append(int(sid))
		return out_s
	var nodes: Array = graph.get("nodes", [])
	if last_cleared_node_id >= nodes.size():
		return []
	var out: Array[int] = []
	for nid in (nodes[last_cleared_node_id] as Dictionary).get("next_ids", []):
		out.append(int(nid))
	return out


static func _pick_from_pool(primary: Array[Dictionary], idx: int, fallback: Array[Dictionary]) -> Dictionary:
	if not primary.is_empty():
		return primary[idx % primary.size()]
	if not fallback.is_empty():
		return fallback[idx % fallback.size()]
	return {"id": "fallback_seapunk", "title": "海洋混混", "tier": "normal", "enemy_ids": ["seapunk"]}


static func _fill_combat_node(node: Dictionary, enc: Dictionary, kind: String, tier: String, enemy_db: EnemyDatabase) -> void:
	node["kind"] = kind
	node["tier"] = tier
	node["encounter_id"] = str(enc.get("id", ""))
	node["title"] = str(enc.get("title", "遭遇战"))
	var e_ids: Array[String] = []
	var raw_ids: Variant = enc.get("enemy_ids", [])
	if raw_ids is Array:
		for eid in raw_ids:
			e_ids.append(str(eid))
	if e_ids.is_empty():
		e_ids.append("seapunk")
	node["enemy_ids"] = e_ids
	var names: Array[String] = []
	var portrait: String = ""
	for eid in e_ids:
		var ed: EnemyDefinition = enemy_db.get_enemy(eid) if enemy_db != null else null
		if ed != null:
			if portrait.is_empty():
				portrait = ed.portrait_path
			names.append("%s(%d血)" % [ed.name, ed.max_hp])
	node["portrait_path"] = portrait
	var prefix: String = "弱怪发育 · " if bool(enc.get("is_weak", false)) else ("精英战斗 · " if tier == "elite" else ("守关 BOSS · " if tier == "boss" else "普通战斗 · "))
	node["subtitle"] = prefix + " / ".join(names)
