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
		count: int = 6,
		deck_ids: Array[String] = [],
		synergy_svc: CardSynergyService = null,
		role_id: String = ""
	) -> Array[Dictionary]:
	## 生成商店 6 张在售卡牌：3 张来自当前牌组三层胜率聚类（小/中/大各 1 张）+ 3 张全局随机，均按稀有度概率加权与定价
	var rolled: Array[Dictionary] = CardRewardService.roll_reward_cards(
		card_db, rng, 2, difficulty_level, count, deck_ids, synergy_svc, role_id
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


static func get_elite_growth_options() -> Array[Dictionary]:
	return [
		{
			"id": "elite_str",
			"title": "锐锋历练",
			"badge": "开局力量 +1",
			"desc": "每场战斗开局永久获得 +1 力量。",
			"color": "#f87171",
			"delta": {"start_strength": 1}
		},
		{
			"id": "elite_dex",
			"title": "灵巧历练",
			"badge": "开局敏捷 +1",
			"desc": "每场战斗开局永久获得 +1 敏捷。",
			"color": "#34d399",
			"delta": {"start_dexterity": 1}
		},
		{
			"id": "elite_hp",
			"title": "体魄历练",
			"badge": "最大生命 +8",
			"desc": "永久提升最大生命 +8 并立即恢复 8 点生命。",
			"color": "#fbbf24",
			"delta": {"max_hp": 8, "heal": 8}
		}
	]


static func generate_act_graph(act_id: String, enemy_db: EnemyDatabase, seed_value: int = 12345) -> Dictionary:
	## 生成单幕 8 列 × 多轨横屏分支爬塔图（DAG），严格遵循前弱后强、补给交替、Boss前必经营火的成长节奏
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

	var weak_cursor: int = 0
	var normal_cursor: int = 0
	var elite_cursor: int = 0

	# 8 列分支槽位蓝图（仅保留《杀戮尖塔》经典战斗 / 精英 / 商店 / 休息处 / 守关 BOSS，不含问号事件与宝箱）
	var col_specs: Array = [
		["weak", "weak", "weak"],               # Col 0: 起步发育弱怪
		["normal", "weak", "shop"],             # Col 1: 早期战斗或早逛商店
		["rest", "elite", "normal"],            # Col 2: 首次营火 / 精英 / 普通强怪
		["normal", "rest", "elite"],            # Col 3: 普通强怪 / 营火 / 精英
		["shop", "rest", "normal"],             # Col 4: 中盘商店删牌 / 营火锻造 / 强怪
		["elite", "normal", "normal"],          # Col 5: 终盘精英 / 强怪试炼
		["rest", "rest"],                       # Col 6: Boss 前必经营火休整
		["boss"]                                # Col 7: 守关大 Boss
	]

	var nodes: Array[Dictionary] = []
	var cols_ids: Array = []
	var next_node_id: int = 0

	for col_idx in range(col_specs.size()):
		var spec_row: Array = (col_specs[col_idx] as Array).duplicate()
		if col_idx >= 1 and col_idx <= 5:
			rng.shuffle_array(spec_row)
		var this_col_ids: Array[int] = []
		var rcount: int = spec_row.size()
		for row_idx in range(rcount):
			var slot: String = str(spec_row[row_idx])
			var node: Dictionary = {
				"id": next_node_id,
				"col": col_idx,
				"row": row_idx,
				"row_count": rcount,
				"act_id": act_id,
				"act_num": int(act_info.get("act_num", 1)),
				"kind": "combat",
				"tier": "normal",
				"title": "",
				"subtitle": "",
				"enemy_ids": [],
				"portrait_path": "",
				"next_ids": []
			}
			if slot == "weak":
				var enc: Dictionary = _pick_from_pool(weak_pool, weak_cursor, normal_pool)
				weak_cursor += 1
				_fill_combat_node(node, enc, "combat", "normal", enemy_db)
			elif slot == "normal":
				var enc: Dictionary = _pick_from_pool(normal_pool, normal_cursor, weak_pool)
				normal_cursor += 1
				_fill_combat_node(node, enc, "combat", "normal", enemy_db)
			elif slot == "elite":
				var enc: Dictionary = _pick_from_pool(elite_pool, elite_cursor, normal_pool)
				elite_cursor += 1
				_fill_combat_node(node, enc, "combat", "elite", enemy_db)
			elif slot == "boss":
				var enc: Dictionary = _pick_from_pool(boss_pool, 0, elite_pool)
				_fill_combat_node(node, enc, "combat", "boss", enemy_db)
			elif slot == "rest":
				node["kind"] = "rest"
				node["tier"] = "rest"
				node["title"] = "决战前营火" if col_idx == 6 else "营火休息处"
				node["subtitle"] = "恢复 30% 最大生命，或锻造升级 1 张卡牌"
			elif slot == "shop":
				node["kind"] = "shop"
				node["tier"] = "shop"
				node["title"] = "地精神秘商店"
				node["subtitle"] = "购买强力卡牌、移除冗余基础牌或治疗回血"
			elif slot == "treasure":
				node["kind"] = "treasure"
				node["tier"] = "treasure"
				node["title"] = "奇遇宝箱"
				node["subtitle"] = "开启遗迹秘宝：+55 金币并自选补给或免费蓝金卡"
			nodes.append(node)
			this_col_ids.append(next_node_id)
			next_node_id += 1
		cols_ids.append(this_col_ids)

	# 构建有向边：保证无交叉冗余且每个节点必有入边与出边
	for col_idx in range(cols_ids.size() - 1):
		var cur_col: Array = cols_ids[col_idx]
		var nxt_col: Array = cols_ids[col_idx + 1]
		var cn: int = cur_col.size()
		var nn: int = nxt_col.size()
		for r in range(cn):
			var nid: int = int(cur_col[r])
			var outs: Array[int] = []
			if nn == 1:
				outs.append(int(nxt_col[0]))
			elif cn == nn:
				# 同轨必连 + 按奇偶与种子连接 1 条相邻斜轨，形成丰富的网状选择
				outs.append(int(nxt_col[r]))
				if r == 0:
					if rng.randf() < 0.72:
						outs.append(int(nxt_col[1]))
				elif r == cn - 1:
					if rng.randf() < 0.72:
						outs.append(int(nxt_col[cn - 2]))
				else:
					if rng.randf() < 0.55:
						outs.append(int(nxt_col[r - 1]))
					if rng.randf() < 0.55:
						outs.append(int(nxt_col[r + 1]))
					if outs.size() == 1:
						outs.append(int(nxt_col[r - 1 if rng.randf() < 0.5 else r + 1]))
			elif cn == 3 and nn == 2:
				if r == 0:
					outs.append(int(nxt_col[0]))
				elif r == 1:
					outs.append(int(nxt_col[0]))
					outs.append(int(nxt_col[1]))
				else:
					outs.append(int(nxt_col[1]))
			else:
				for nr in range(nn):
					outs.append(int(nxt_col[nr]))
			outs.sort()
			nodes[nid]["next_ids"] = outs

		# 兜底确保下一列所有节点至少拥有 1 条入边
		for nr in range(nn):
			var target_id: int = int(nxt_col[nr])
			var has_in: bool = false
			for r in range(cn):
				var src_outs: Array = nodes[int(cur_col[r])]["next_ids"]
				if src_outs.has(target_id):
					has_in = true
					break
			if not has_in:
				var fallback_src: int = int(cur_col[mini(nr, cn - 1)])
				(nodes[fallback_src]["next_ids"] as Array).append(target_id)

	var start_ids: Array[int] = []
	for sid in cols_ids[0]:
		start_ids.append(int(sid))
	var boss_id: int = int((cols_ids[cols_ids.size() - 1] as Array)[0])

	return {
		"act_id": act_id,
		"act_num": int(act_info.get("act_num", 1)),
		"act_info": act_info,
		"cols": col_specs.size(),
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
	var prefix: String = "弱怪发育 · " if bool(enc.get("is_weak", false)) else ("精英历练 · " if tier == "elite" else ("守关 BOSS · " if tier == "boss" else "普通战斗 · "))
	node["subtitle"] = prefix + " / ".join(names)
