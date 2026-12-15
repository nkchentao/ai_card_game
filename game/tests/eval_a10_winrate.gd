extends SceneTree

## Phase 20.2：最高难度（Lv.5 噩梦：敌血 155% · 敌攻 140%）三幕完整爬塔胜率真实压测器
## 特点：
## 1. 严格不依赖挑路线：基于真实 RunMapService.generate_act_graph(act_id) 生成三幕 15 层 + Boss 真实地图，
##    走平均自然路线（每幕按正常玩家平均预期遇到 ~6 普通怪、~2 精英、~2 商店、~3 休息处、~1 宝箱 + 1 守关 Boss）；
## 2. 每场战斗 100% 由 CombatAISolver 自动打牌，每次奖励选牌与商店买牌 100% 由 DeckDraftAdvisor 决定；
## 3. 输出完整胜率、各幕通关率、死因统计、平均耗时与调优诊断。

const DIFFICULTY_LEVEL: int = 5 # 当前游戏最高难度：Lv.5 噩梦（敌血 155% · 敌攻 140%）
const RUNS_PER_ROLE: int = 4    # 5 位原版主职业 × 4 局 = 20 局完整三幕（总计 ~550 场真实高难战斗）
const TEST_ROLES: Array[String] = [
	"classic_ironclad",
	"classic_silent",
	"classic_defect",
	"classic_regent",
	"classic_necrobinder"
]


func _init() -> void:
	var t0: int = Time.get_ticks_msec()
	print("=================================================================")
	print("  开始最高难度 Lv.%d（噩梦：敌血155%%·敌攻140%%）三幕全流程胜率压测" % DIFFICULTY_LEVEL)
	print("  路线策略：不挑神图，每幕走平均自然路线（小怪+精英+商店+火堆+宝箱+Boss）")
	print("=================================================================")

	var card_db := CardDatabase.new()
	card_db.load_default_data()
	var enemy_db := EnemyDatabase.new()
	enemy_db.load_from_json("res://data/enemies_sts2_full.json")
	var relic_db := RelicDatabase.new()
	relic_db.load_from_json("res://data/classic_roles.json")
	relic_db.load_sts2_pool()
	var syn_svc := CardSynergyService.new()
	syn_svc.load_from_file("res://data/card_synergy_clusters.json")

	var classic_roles_map: Dictionary = _load_classic_roles()
	var total_runs: int = 0
	var total_wins: int = 0
	var act1_clears: int = 0
	var act2_clears: int = 0
	var total_battles: int = 0
	var total_elites: int = 0
	var total_bosses: int = 0
	var death_reasons: Dictionary = {}

	for r_idx in range(TEST_ROLES.size()):
		var role_id: String = TEST_ROLES[r_idx]
		var role_cfg: Dictionary = classic_roles_map.get(role_id, {})
		var role_name: String = str(role_cfg.get("name", role_id))
		var role_pool: String = str(role_cfg.get("card_pool", "ironclad"))
		var starter_deck: Array[String] = []
		for cid in role_cfg.get("starter_deck", []):
			starter_deck.append(str(cid))
		var starter_relic: Dictionary = relic_db.get_relic_for_role(role_id)

		var role_wins: int = 0
		for run_i in range(RUNS_PER_ROLE):
			total_runs += 1
			var seed_val: int = 50000 + r_idx * 1000 + run_i * 73
			var res: Dictionary = _simulate_full_3_act_run(
				card_db, enemy_db, relic_db, syn_svc,
				role_id, role_name, role_pool, starter_deck, starter_relic,
				seed_val
			)
			var bf: int = int(res.get("battles_fought", 0))
			var ef: int = int(res.get("elites_fought", 0))
			var bsf: int = int(res.get("bosses_fought", 0))
			total_battles += bf
			total_elites += ef
			total_bosses += bsf
			if bool(res["victory"]) and (bf < 15 or bsf < 3):
				printerr("FATAL: 检测到无效假通关（战斗=%d, Boss=%d），中止压测！" % [bf, bsf])
				quit(2)
				return
			if bool(res["act1_clear"]):
				act1_clears += 1
			if bool(res["act2_clear"]):
				act2_clears += 1
			if bool(res["victory"]):
				total_wins += 1
				role_wins += 1
			else:
				var dr: String = str(res["death_stage"])
				death_reasons[dr] = int(death_reasons.get(dr, 0)) + 1
			print("  [%s #%d] %s | 抵达=%s | 战斗=%d(精英%d/Boss%d) | 终局HP=%d/%d | 牌数=%d | 遗物=%d" % [
				role_name, run_i + 1,
				"WIN " if bool(res["victory"]) else "LOSS",
				str(res["death_stage"]),
				bf, ef, bsf,
				int(res["hp"]), int(res["max_hp"]),
				int(res["deck_size"]), int(res["relic_count"])
			])
		print("  >>> 角色汇总 [%s]：%d / %d 胜 (%.1f%%)" % [role_name, role_wins, RUNS_PER_ROLE, 100.0 * float(role_wins) / float(RUNS_PER_ROLE)])

	var elapsed_s: float = float(Time.get_ticks_msec() - t0) / 1000.0
	var win_rate: float = 100.0 * float(total_wins) / float(maxi(1, total_runs))
	print("=================================================================")
	print("  总战绩（Lv.%d 最高难度）：%d / %d 胜  |  三幕通关胜率 = %.1f%%" % [DIFFICULTY_LEVEL, total_wins, total_runs, win_rate])
	print("  第1幕通关率 = %.1f%%  |  第2幕通关率 = %.1f%%  |  耗时 = %.1fs" % [
		100.0 * float(act1_clears) / float(maxi(1, total_runs)),
		100.0 * float(act2_clears) / float(maxi(1, total_runs)),
		elapsed_s
	])
	print("  真实战斗总量 = %d 场（平均每局 %.1f 战 / %.1f 精英 / %.1f Boss）" % [
		total_battles,
		float(total_battles) / float(maxi(1, total_runs)),
		float(total_elites) / float(maxi(1, total_runs)),
		float(total_bosses) / float(maxi(1, total_runs))
	])
	if not death_reasons.is_empty():
		print("  阵亡节点分布：%s" % JSON.stringify(death_reasons))
	print("=================================================================")
	quit(0)


func _simulate_full_3_act_run(
		card_db: CardDatabase,
		enemy_db: EnemyDatabase,
		relic_db: RelicDatabase,
		syn_svc: CardSynergyService,
		role_id: String,
		role_name: String,
		role_pool: String,
		starter_deck: Array[String],
		starter_relic: Dictionary,
		seed_val: int
	) -> Dictionary:
	var rng := SeededRNG.new(seed_val)
	var deck: Array[String] = starter_deck.duplicate()
	var allowed_pools: Array[String] = [role_pool]
	var max_hp: int = 80 if role_pool == "ironclad" else (70 if role_pool == "silent" else 75)
	var hp: int = max_hp
	var gold: int = 99
	var remove_cost: int = RunMapService.BASE_CARD_REMOVE_COST
	var owned_relics: Array = []
	if not starter_relic.is_empty():
		owned_relics.append(starter_relic.duplicate(true))

	var act1_id: String = "overgrowth" if (seed_val % 2 == 0) else "underdocks"
	var acts: Array[String] = [act1_id, "hive", "glory"]
	var act1_clear: bool = false
	var act2_clear: bool = false
	var global_stage: int = 0
	var battles_fought: int = 0
	var elites_fought: int = 0
	var bosses_fought: int = 0

	for act_idx in range(acts.size()):
		var act_id: String = acts[act_idx]
		var graph: Dictionary = RunMapService.generate_act_graph(act_id, enemy_db, seed_val + act_idx * 997)
		var path_nodes: Array[Dictionary] = _pick_average_natural_path(graph, rng)

		for node in path_nodes:
			var nkind: String = str(node.get("kind", "combat"))
			var ntier: String = str(node.get("tier", "normal"))
			var title: String = str(node.get("title", ntier))
			if nkind == "combat":
				var enemy_ids: Array[String] = []
				for eid in node.get("enemy_ids", []):
					enemy_ids.append(str(eid))
				if enemy_ids.is_empty():
					continue
				var tier: String = "boss" if ntier == "boss" else ("elite" if ntier == "elite" else "normal")
				battles_fought += 1
				if tier == "elite":
					elites_fought += 1
				elif tier == "boss":
					bosses_fought += 1
				var bonuses: Dictionary = {
					"relics": owned_relics.duplicate(true),
					"encounter_tier": tier,
					"allowed_card_pools": allowed_pools.duplicate()
				}
				var ctrl := CombatController.new(card_db, enemy_db)
				ctrl.start_combat(deck, enemy_ids, seed_val + global_stage * 37, role_name, DIFFICULTY_LEVEL, hp, max_hp, bonuses)
				var turn_guard: int = 0
				while not ctrl.state.is_combat_over() and turn_guard < 320:
					turn_guard += 1
					var act_mv: Dictionary = CombatAISolver.choose_next_action(ctrl)
					var mt: String = str(act_mv.get("type", "end_turn"))
					if mt == "hand_selection":
						var uids: Array[int] = []
						for u in act_mv.get("uids", []):
							uids.append(int(u))
						ctrl.submit_hand_selections(uids)
					elif mt == "play_card":
						ctrl.play_card(int(act_mv.get("card_uid", -1)), int(act_mv.get("target_idx", 0)))
					elif mt == "end_turn":
						ctrl.end_player_turn()
					else:
						break

				if ctrl.state.phase != CombatState.Phase.VICTORY:
					return {
						"victory": false,
						"act1_clear": act1_clear,
						"act2_clear": act2_clear,
						"death_stage": "Act%d_%s_%s" % [act_idx + 1, tier, title],
						"hp": 0,
						"max_hp": max_hp,
						"deck_size": deck.size(),
						"relic_count": owned_relics.size(),
						"battles_fought": battles_fought,
						"elites_fought": elites_fought,
						"bosses_fought": bosses_fought
					}

				# 战后结算（与游戏真实逻辑 1:1 对齐：含燃烧之血等战后回血宝物、金币、精英/Boss 宝物、AI 选牌）
				hp = clampi(ctrl.state.player.hp, 1, max_hp)
				var post_heal: int = RelicEffectEngine.get_run_relic_int(owned_relics, "post_combat_heal")
				if post_heal > 0:
					hp = mini(max_hp, hp + post_heal)
				gold += RunMapService.roll_combat_gold_reward(tier, DIFFICULTY_LEVEL, rng)

				if tier == "elite":
					var rel_e: Dictionary = relic_db.roll_elite_relic(rng, _extract_relic_ids(owned_relics), deck, card_db)
					if not rel_e.is_empty():
						owned_relics.append(rel_e)
				elif tier == "boss":
					var rel_b: Dictionary = relic_db.roll_boss_combat_relic(rng, _extract_relic_ids(owned_relics), deck, card_db)
					if not rel_b.is_empty():
						owned_relics.append(rel_b)
					var boss_choices: Array[Dictionary] = relic_db.roll_boss_relic_choices(rng, _extract_relic_ids(owned_relics), 3, deck, card_db)
					if not boss_choices.is_empty():
						# 优先拿加每回合能量的 Boss 遗物
						var pick_br: Dictionary = boss_choices[0]
						for br in boss_choices:
							var beff: Variant = br.get("effects", {})
							if beff is Dictionary and int((beff as Dictionary).get("energy_per_turn", 0)) > 0:
								pick_br = br
								break
						owned_relics.append(pick_br)

				# 怪物卡牌奖励（完全使用 DeckDraftAdvisor 双档推荐决策：红标必拿 > 橙标择优 > 全零标果断跳过！）
				var rew_cards: Array[Dictionary] = CardRewardService.roll_reward_cards(
					card_db, rng, global_stage, DIFFICULTY_LEVEL,
					CardRewardService.DEFAULT_REWARD_COUNT, deck, syn_svc, role_id,
					false, false, allowed_pools, tier
				)
				var advs: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(
					rew_cards, deck, card_db, syn_svc,
					{"is_shop": false, "hp": hp, "max_hp": max_hp, "stage_index": global_stage, "difficulty_level": DIFFICULTY_LEVEL, "owned_relics": owned_relics, "role_id": role_id}
				)
				var best_idx: int = -1
				var best_sc: float = -999.0
				for ai in range(advs.size()):
					var t_lvl: int = int(advs[ai]["tier"])
					var sc_v: float = float(advs[ai]["score"])
					if t_lvl > 0 and sc_v > best_sc:
						best_sc = sc_v
						best_idx = ai
				if best_idx >= 0:
					var picked: Dictionary = rew_cards[best_idx]
					var pdef: CardDefinition = picked["def"]
					var pupg: bool = bool(picked.get("upgraded", false))
					deck.append(pdef.id + ("+" if pupg else ""))

				global_stage += 1
			elif nkind == "shop":
				# 商店 AI（1:1 对齐真实商店：删牌 + 货架遗物 + DeckDraftAdvisor 推荐卡牌）
				if gold >= remove_cost:
					var rm_idx: int = _find_worst_basic_index(deck)
					if rm_idx >= 0:
						deck.remove_at(rm_idx)
						gold -= remove_cost
						remove_cost += 25
				var shop_stock: Array[Dictionary] = RunMapService.roll_shop_cards(
					card_db, rng, DIFFICULTY_LEVEL, RunMapService.DEFAULT_SHOP_CARD_COUNT,
					deck, syn_svc, role_id, allowed_pools
				)
				for _buy_round in range(2):
					var s_advs: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(
						shop_stock, deck, card_db, syn_svc,
						{"is_shop": true, "gold": gold, "hp": hp, "max_hp": max_hp, "stage_index": global_stage, "owned_relics": owned_relics, "role_id": role_id}
					)
					var b_idx: int = -1
					var b_sc: float = -999.0
					for si in range(s_advs.size()):
						if bool(shop_stock[si].get("sold", false)):
							continue
						var t_s: int = int(s_advs[si]["tier"])
						var sc_s: float = float(s_advs[si]["score"])
						if t_s > 0 and sc_s > b_sc and gold >= int(shop_stock[si].get("price", 999)):
							b_sc = sc_s
							b_idx = si
					if b_idx < 0:
						break
					var chosen_it: Dictionary = shop_stock[b_idx]
					gold -= int(chosen_it.get("price", 50))
					chosen_it["sold"] = true
					shop_stock[b_idx] = chosen_it
					var sdef: CardDefinition = chosen_it["def"]
					deck.append(sdef.id + ("+" if bool(chosen_it.get("upgraded", false)) else ""))
				# 余额充裕时选购高性价比商店遗物（与 shop_view.gd 一致）
				if gold >= 150:
					var rolled_rel: Array[Dictionary] = relic_db.roll_shop_relics(rng, _extract_relic_ids(owned_relics), 3, deck, card_db)
					for rel in rolled_rel:
						var mp: int = int(rel.get("merchant_price", rel.get("price", 0)))
						if mp <= 0:
							var rr: String = str(rel.get("rarity", "common"))
							mp = 300 if rr == "rare" else (225 if rr == "uncommon" else (175 if rr == "shop" else 150))
						if gold >= mp:
							gold -= mp
							owned_relics.append(rel)
							break
				global_stage += 1
			elif nkind == "rest":
				# 营火 AI：低血回血（< 62% 或 Boss 前一层 < 78%），否则升级牌组里价值提升最大的核心牌
				var floor_num: int = int(node.get("floor", 0))
				var heal_th: float = 0.78 if floor_num >= 13 else 0.62
				if float(hp) / float(max_hp) < heal_th:
					hp = mini(max_hp, hp + RunMapService.calc_rest_heal_amount(max_hp))
				else:
					_upgrade_best_deck_card(deck, card_db)
				global_stage += 1
			elif nkind == "treasure":
				var rel_t: Dictionary = relic_db.roll_treasure_relic(rng, _extract_relic_ids(owned_relics), deck, card_db)
				if not rel_t.is_empty():
					owned_relics.append(rel_t)
				gold += 35
				global_stage += 1

		# 幕间通关：按游戏真实跨幕恢复与奖励推进
		if act_idx == 0:
			act1_clear = true
		elif act_idx == 1:
			act2_clear = true
		if act_idx < 2:
			hp = mini(max_hp, hp + RunMapService.calc_act_transition_heal(hp, max_hp))

	return {
		"victory": true,
		"act1_clear": true,
		"act2_clear": true,
		"death_stage": "ALL_3_ACTS_CLEAR",
		"hp": hp,
		"max_hp": max_hp,
		"deck_size": deck.size(),
		"relic_count": owned_relics.size(),
		"battles_fought": battles_fought,
		"elites_fought": elites_fought,
		"bosses_fought": bosses_fought
	}


func _pick_average_natural_path(graph: Dictionary, rng: SeededRNG) -> Array[Dictionary]:
	## 从真实生成的 15 层 DAG 地图中，不挑神图、按平均自然分布选择一条从 Floor 0 到 Boss 的常规路线（每幕约 2 精英）
	var nodes_raw: Variant = graph.get("nodes", [])
	if not (nodes_raw is Array) or (nodes_raw as Array).is_empty():
		return []
	var nodes_arr: Array = nodes_raw as Array
	var floor0: Array[int] = []
	for ni in range(nodes_arr.size()):
		if nodes_arr[ni] is Dictionary and int((nodes_arr[ni] as Dictionary).get("floor", -1)) == 0:
			floor0.append(ni)
	if floor0.is_empty():
		return []

	var cur_idx: int = floor0[rng.randi_range(0, floor0.size() - 1)]
	var path: Array[Dictionary] = [nodes_arr[cur_idx]]
	var elites_taken: int = 0
	var guard: int = 0
	while guard < 24:
		guard += 1
		var cur: Dictionary = nodes_arr[cur_idx]
		var next_ids: Variant = cur.get("next_ids", [])
		if not (next_ids is Array) or (next_ids as Array).is_empty():
			break
		var cand_idxs: Array[int] = []
		for nid in (next_ids as Array):
			var idx_i: int = int(nid)
			if idx_i >= 0 and idx_i < nodes_arr.size():
				cand_idxs.append(idx_i)
		if cand_idxs.is_empty():
			break
		var picked_idx: int = cand_idxs[rng.randi_range(0, cand_idxs.size() - 1)]
		if elites_taken >= 2:
			var non_elites: Array[int] = []
			for ci in cand_idxs:
				if str((nodes_arr[ci] as Dictionary).get("tier", "")) != "elite":
					non_elites.append(ci)
			if not non_elites.is_empty():
				picked_idx = non_elites[rng.randi_range(0, non_elites.size() - 1)]
		elif elites_taken < 2 and int(cur.get("floor", 0)) >= 5:
			for ci in cand_idxs:
				if str((nodes_arr[ci] as Dictionary).get("tier", "")) == "elite":
					picked_idx = ci
					break
		var picked_nd: Dictionary = nodes_arr[picked_idx]
		if str(picked_nd.get("tier", "")) == "elite":
			elites_taken += 1
		path.append(picked_nd)
		cur_idx = picked_idx
	return path


func _find_worst_basic_index(deck: Array[String]) -> int:
	for i in range(deck.size()):
		var cid: String = CardSynergyService.strip_upgrade_suffix(deck[i])
		if cid in ["strike", "strike_silent", "strike_defect", "strike_regent", "strike_necrobinder"]:
			return i
	for i in range(deck.size()):
		var cid2: String = CardSynergyService.strip_upgrade_suffix(deck[i])
		if cid2 in ["defend", "defend_silent", "defend_defect", "defend_regent", "defend_necrobinder"]:
			return i
	return -1


func _upgrade_best_deck_card(deck: Array[String], card_db: CardDatabase) -> void:
	var best_i: int = -1
	var best_gain: float = -1.0
	var prof: Dictionary = DeckDraftAdvisor.analyze_deck(deck, card_db, [])
	for i in range(deck.size()):
		if deck[i].ends_with("+"):
			continue
		var def: CardDefinition = card_db.get_card(deck[i])
		if def == null or not def.has_upgrade():
			continue
		var m0: Dictionary = DeckDraftAdvisor.estimate_card_metrics(def, false, prof)
		var m1: Dictionary = DeckDraftAdvisor.estimate_card_metrics(def, true, prof)
		var gain: float = (float(m1["v"]) - float(m0["v"])) + (float(m0["c"]) - float(m1["c"])) * 6.0 + (float(m1["d"]) - float(m0["d"])) * 4.5
		if def.rarity == "rare":
			gain += 2.0
		elif def.rarity == "basic":
			gain -= 3.0
		if gain > best_gain:
			best_gain = gain
			best_i = i
	if best_i >= 0:
		deck[best_i] = deck[best_i] + "+"


func _extract_relic_ids(relics: Array) -> Array[String]:
	var out: Array[String] = []
	for rr in relics:
		if rr is Dictionary:
			out.append(str((rr as Dictionary).get("id", "")))
	return out


func _load_classic_roles() -> Dictionary:
	var out: Dictionary = {}
	var f: FileAccess = FileAccess.open("res://data/classic_roles.json", FileAccess.READ)
	if f == null:
		return out
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		for r in (parsed as Dictionary).get("roles", []):
			if r is Dictionary:
				out[str((r as Dictionary).get("id", ""))] = r
	return out
