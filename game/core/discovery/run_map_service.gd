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

	# 4. 严格按《杀戮尖塔》官方楼层规则分配每个节点的房间类型（无连续同特殊房）
	var start_ids: Array[int] = []
	for nid in range(nodes.size()):
		if nid == boss_id:
			continue
		var nd: Dictionary = nodes[nid]
		var f: int = int(nd["floor"])
		if f == 0:
			start_ids.append(nid)
			var w_enc: Dictionary = _pick_from_pool(weak_pool, weak_cursor, normal_pool)
			weak_cursor += 1
			_fill_combat_node(nd, w_enc, "combat", "normal", enemy_db)
			continue
		if f == 8:
			# 第 9 层全员奇遇宝箱
			nd["kind"] = "treasure"
			nd["tier"] = "treasure"
			nd["title"] = "遗迹宝箱"
			nd["subtitle"] = "开启宝箱获得金币与秘宝"
			continue
		if f == NUM_FLOORS - 1:
			# 第 15 层（Boss 前）全员火堆
			nd["kind"] = "rest"
			nd["tier"] = "rest"
			nd["title"] = "决战前营火"
			nd["subtitle"] = "恢复 30% 最大生命，或锻造升级 1 张卡牌"
			continue

		# 收集父节点已用特殊类型（禁止连续精英/连续火堆/连续商店）与兄弟节点类型（尽量差异化）
		var parent_types: Dictionary = {}
		var sibling_types: Dictionary = {}
		for pid in parents_by_id.get(nid, []):
			var pnd: Dictionary = nodes[int(pid)]
			var ptype: String = str(pnd["kind"]) if str(pnd["kind"]) != "combat" else str(pnd["tier"])
			parent_types[ptype] = true
			for sib in pnd.get("next_ids", []):
				var sid_i: int = int(sib)
				if sid_i < nid:
					var snd: Dictionary = nodes[sid_i]
					var stype: String = str(snd["kind"]) if str(snd["kind"]) != "combat" else str(snd["tier"])
					sibling_types[stype] = true

		# 计算本节点合法可选类型与权重（贴合《杀戮尖塔》精英/火堆/商店/普通怪黄金配比）
		var allow_elite: bool = (f >= 5) and (not parent_types.has("elite"))
		var allow_rest: bool = (f >= 3) and (f != NUM_FLOORS - 2) and (not parent_types.has("rest"))
		var allow_shop: bool = (f >= 1) and (not parent_types.has("shop"))

		var roll_pool: Array[Dictionary] = [{"type": "normal", "w": 52}]
		if allow_elite:
			roll_pool.append({"type": "elite", "w": 14 if sibling_types.has("elite") else 24})
		if allow_rest:
			roll_pool.append({"type": "rest", "w": 10 if sibling_types.has("rest") else 20})
		if allow_shop:
			roll_pool.append({"type": "shop", "w": 8 if sibling_types.has("shop") else 15})

		var total_w: int = 0
		for rp in roll_pool:
			total_w += int(rp["w"])
		var pick_v: int = rng.randi_range(1, maxi(1, total_w))
		var acc_w: int = 0
		var chosen_slot: String = "normal"
		for rp in roll_pool:
			acc_w += int(rp["w"])
			if pick_v <= acc_w:
				chosen_slot = str(rp["type"])
				break

		if chosen_slot == "elite":
			var e_enc: Dictionary = _pick_from_pool(elite_pool, elite_cursor, normal_pool)
			elite_cursor += 1
			_fill_combat_node(nd, e_enc, "combat", "elite", enemy_db)
		elif chosen_slot == "rest":
			nd["kind"] = "rest"
			nd["tier"] = "rest"
			nd["title"] = "营火休息处"
			nd["subtitle"] = "恢复 30% 最大生命，或锻造升级 1 张卡牌"
		elif chosen_slot == "shop":
			nd["kind"] = "shop"
			nd["tier"] = "shop"
			nd["title"] = "地精神秘商店"
			nd["subtitle"] = "购买强力卡牌、移除冗余基础牌或治疗回血"
		else:
			if f <= 2:
				var w_enc2: Dictionary = _pick_from_pool(weak_pool, weak_cursor, normal_pool)
				weak_cursor += 1
				_fill_combat_node(nd, w_enc2, "combat", "normal", enemy_db)
			else:
				var n_enc: Dictionary = _pick_from_pool(normal_pool, normal_cursor, weak_pool)
				normal_cursor += 1
				_fill_combat_node(nd, n_enc, "combat", "normal", enemy_db)

	return {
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
