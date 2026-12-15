extends SceneTree

## Phase 20.2：最高难度（Lv.5 噩梦：敌血 155% · 敌攻 140%）三幕完整爬塔胜率真实压测器
## 特点：
## 1. 严格不依赖挑路线：基于真实 RunMapService.generate_act_graph(act_id) 生成三幕 15 层 + Boss 真实地图，
##    走平均自然路线（每幕按正常玩家平均预期遇到 ~6 普通怪、~2 精英、~2 商店、~3 休息处、~1 宝箱 + 1 守关 Boss）；
## 2. 每场战斗 100% 由 CombatAISolver 自动打牌，每次奖励选牌与商店买牌 100% 由 DeckDraftAdvisor 决定；
## 3. 输出完整胜率、各幕通关率、死因统计、平均耗时与调优诊断。

const DIFFICULTY_LEVELS_TO_TEST: Array[int] = [1, 2, 3, 4, 5] # 全 5 级难度对照摸底（Lv.1~Lv.5）+ Lv.3 选牌/出牌显微诊断
const RUNS_PER_ROLE: int = 2    # 每难度 5 职业 × 2 局 = 10 局完整三幕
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
	print("  开始多难度（Lv.3标准 / Lv.4精英 / Lv.5噩梦）三幕全流程胜率诊断压测")
	print("  路线策略：不挑神图，每幕走平均自然路线（小怪+精英+商店+火堆+宝箱+Boss）")
	print("=================================================================")

	var card_db := CardDatabase.new()
	card_db.load_default_data()
	var enemy_db := EnemyDatabase.new()
	enemy_db.load_default_data()
	if enemy_db.get_acts().size() < 4 or enemy_db.get_act_encounters("overgrowth", "boss", -1).is_empty():
		printerr("FATAL: EnemyDatabase 未正确加载三幕官方遭遇池！")
		quit(2)
		return
	var relic_db := RelicDatabase.new()
	relic_db.load_from_json("res://data/classic_roles.json")
	var syn_svc := CardSynergyService.new()
	syn_svc.load_from_file("res://data/card_synergy_clusters.json")

	var classic_roles_map: Dictionary = _load_classic_roles()
	for diff_lv in DIFFICULTY_LEVELS_TO_TEST:
		print("=================================================================")
		print("  >>> 开始 Lv.%d 三幕全流程胜率实测（平均自然路线） <<<" % diff_lv)
		print("=================================================================")
		var total_runs: int = 0
		var total_wins: int = 0
		var act1_clears: int = 0
		var act2_clears: int = 0
		var total_battles: int = 0
		var total_elites: int = 0
		var total_bosses: int = 0
		var total_turns_all: int = 0
		var total_cards_all: int = 0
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
			if diff_lv == DIFFICULTY_LEVELS_TO_TEST[0]:
				print("  [角色初始宝物核验] %s -> %s (%s)" % [role_name, str(starter_relic.get("name", "NONE")), str(starter_relic.get("id", ""))])

			var role_wins: int = 0
			for run_i in range(RUNS_PER_ROLE):
				total_runs += 1
				var seed_val: int = 50000 + r_idx * 1000 + run_i * 73
				var trace_first: bool = (diff_lv == 3 and run_i == 0 and role_id == "classic_ironclad")
				var res: Dictionary = _simulate_full_3_act_run(
					card_db, enemy_db, relic_db, syn_svc,
					role_id, role_name, role_pool, starter_deck, starter_relic,
					seed_val, diff_lv, trace_first
				)
				var bf: int = int(res.get("battles_fought", 0))
				var ef: int = int(res.get("elites_fought", 0))
				var bsf: int = int(res.get("bosses_fought", 0))
				var turns_r: int = int(res.get("turns_played", 0))
				var cards_r: int = int(res.get("cards_played", 0))
				total_battles += bf
				total_elites += ef
				total_bosses += bsf
				total_turns_all += turns_r
				total_cards_all += cards_r
				if bool(res["victory"]) and (bf < 15 or bsf < 3 or turns_r < 35 or cards_r < 80):
					printerr("FATAL: 检测到无效假通关（战斗=%d, Boss=%d, 回合=%d, 出牌=%d），中止压测！" % [bf, bsf, turns_r, cards_r])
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
				print("  [Lv.%d %s #%d] %s | 抵达=%s | 战=%d(精%d/B%d) | 回合=%d 出牌=%d | HP=%d/%d(最低%d) | 牌=%d 宝=%d" % [
					diff_lv, role_name, run_i + 1,
					"WIN " if bool(res["victory"]) else "LOSS",
					str(res["death_stage"]),
					bf, ef, bsf, turns_r, cards_r,
					int(res["hp"]), int(res["max_hp"]), int(res.get("min_hp", 0)),
					int(res["deck_size"]), int(res["relic_count"])
				])
			print("  >>> Lv.%d 角色汇总 [%s]：%d / %d 胜 (%.1f%%)" % [diff_lv, role_name, role_wins, RUNS_PER_ROLE, 100.0 * float(role_wins) / float(RUNS_PER_ROLE)])

		var win_rate: float = 100.0 * float(total_wins) / float(maxi(1, total_runs))
		print("-----------------------------------------------------------------")
		print("  总战绩（Lv.%d）：%d / %d 胜  |  三幕通关胜率 = %.1f%%" % [diff_lv, total_wins, total_runs, win_rate])
		print("  第1幕通关率 = %.1f%%  |  第2幕通关率 = %.1f%%" % [
			100.0 * float(act1_clears) / float(maxi(1, total_runs)),
			100.0 * float(act2_clears) / float(maxi(1, total_runs))
		])
		print("  真实战斗总量 = %d 场（平均每局 %.1f 战 / %.1f 精英 / %.1f Boss / %.1f 回合 / %.1f 张出牌）" % [
			total_battles,
			float(total_battles) / float(maxi(1, total_runs)),
			float(total_elites) / float(maxi(1, total_runs)),
			float(total_bosses) / float(maxi(1, total_runs)),
			float(total_turns_all) / float(maxi(1, total_runs)),
			float(total_cards_all) / float(maxi(1, total_runs))
		])
		if not death_reasons.is_empty():
			print("  Lv.%d 阵亡节点分布：%s" % [diff_lv, JSON.stringify(death_reasons)])
	var elapsed_s: float = float(Time.get_ticks_msec() - t0) / 1000.0
	print("=================================================================")
	print("  全部对照压测完成，总耗时 = %.1fs" % elapsed_s)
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
		seed_val: int,
		diff_lv: int = 5,
		trace_first: bool = false
	) -> Dictionary:
	var rng := SeededRNG.new(seed_val)
	var deck: Array[String] = starter_deck.duplicate()
	var allowed_pools: Array[String] = [role_pool]
	var max_hp: int = 80 if role_pool == "ironclad" else (70 if role_pool == "silent" else 75)
	var hp: int = max_hp
	var gold: int = 99
	var remove_cost: int = RunMapService.BASE_CARD_REMOVE_COST
	var owned_relics: Array = []
	var run_bonuses: Dictionary = {
		"max_energy": 3,
		"start_strength": 0,
		"start_dexterity": 0,
		"bonus_draw": 0,
		"relics": []
	}
	var run_state: Dictionary = {
		"hp": hp,
		"max_hp": max_hp,
		"gold": gold,
		"deck_ids": deck,
		"bonuses": run_bonuses
	}
	if not starter_relic.is_empty():
		_grant_relic_in_sim(starter_relic, run_state, card_db, relic_db, rng, allowed_pools)
		hp = int(run_state["hp"])
		max_hp = int(run_state["max_hp"])
		gold = int(run_state["gold"])
		owned_relics = run_state["bonuses"]["relics"]

	var act1_id: String = "overgrowth" if (seed_val % 2 == 0) else "underdocks"
	var acts: Array[String] = [act1_id, "hive", "glory"]
	var act1_clear: bool = false
	var act2_clear: bool = false
	var global_stage: int = 0
	var battles_fought: int = 0
	var elites_fought: int = 0
	var bosses_fought: int = 0
	var turns_played: int = 0
	var cards_played: int = 0
	var min_hp: int = max_hp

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
				var bonuses: Dictionary = (run_state["bonuses"] as Dictionary).duplicate(true)
				bonuses["encounter_tier"] = tier
				bonuses["allowed_card_pools"] = allowed_pools.duplicate()
				var ctrl := CombatController.new(card_db, enemy_db)
				ctrl.start_combat(deck, enemy_ids, seed_val + global_stage * 37, role_name, diff_lv, hp, max_hp, bonuses)
				if ctrl.state.enemies.is_empty():
					printerr("FATAL: 战斗 %s 未加载任何敌人（enemy_ids=%s）！" % [title, str(enemy_ids)])
					quit(2)
					return {}
				var do_trace: bool = trace_first and battles_fought == 1
				if do_trace:
					var e_info: Array[String] = []
					for ee in ctrl.state.enemies:
						e_info.append("%s(%dHP)" % [ee.name, ee.hp])
					print("    [TRACE %s 首战 %s] 敌人=%s" % [role_name, title, ", ".join(e_info)])
				var turn_guard: int = 0
				while not ctrl.state.is_combat_over() and turn_guard < 320:
					turn_guard += 1
					var act_mv: Dictionary = CombatAISolver.choose_next_action(ctrl)
					var mt: String = str(act_mv.get("type", "end_turn"))
					if do_trace and turn_guard <= 36:
						var h_names: Array[String] = []
						for hc in ctrl.state.hand:
							h_names.append("%s(%d)" % [hc.definition.name, hc.get_effective_cost(ctrl.state)])
						print("      T%d E=%d HP=%d BLK=%d 手牌=[%s] -> %s %s" % [
							ctrl.state.turn_number, ctrl.state.energy, ctrl.state.player.hp, ctrl.state.player.block,
							",".join(h_names), mt, str(act_mv.get("card_name", ""))
						])
					if mt == "hand_selection":
						var uids: Array[int] = []
						for u in act_mv.get("uids", []):
							uids.append(int(u))
						ctrl.submit_hand_selections(uids)
					elif mt == "play_card":
						cards_played += 1
						ctrl.play_card(int(act_mv.get("card_uid", -1)), int(act_mv.get("target_idx", 0)))
					elif mt == "end_turn":
						turns_played += 1
						ctrl.end_player_turn()
					else:
						break
				if ctrl.state.turn_number > 0:
					turns_played += 1 # 计入斩杀回合

				if ctrl.state.phase != CombatState.Phase.VICTORY:
					return {
						"victory": false,
						"act1_clear": act1_clear,
						"act2_clear": act2_clear,
						"death_stage": "Act%d_%s_%s" % [act_idx + 1, tier, title],
						"hp": 0,
						"max_hp": max_hp,
						"min_hp": 0,
						"deck_size": deck.size(),
						"relic_count": owned_relics.size(),
						"battles_fought": battles_fought,
						"elites_fought": elites_fought,
						"bosses_fought": bosses_fought,
						"turns_played": turns_played,
						"cards_played": cards_played
					}

				# 战后结算（与游戏真实逻辑 1:1 对齐：含燃烧之血等战后回血宝物、金币、精英/Boss 宝物、AI 选牌）
				hp = clampi(ctrl.state.player.hp, 1, max_hp)
				min_hp = mini(min_hp, hp)
				var post_heal: int = RelicEffectEngine.get_run_relic_int(owned_relics, "post_combat_heal")
				if post_heal > 0:
					hp = mini(max_hp, hp + post_heal)
				gold += RunMapService.roll_combat_gold_reward(tier, diff_lv, rng)
				run_state["hp"] = hp
				run_state["max_hp"] = max_hp
				run_state["gold"] = gold
				run_state["deck_ids"] = deck

				if tier == "elite":
					var rel_e: Dictionary = relic_db.roll_elite_relic(rng, _extract_relic_ids(owned_relics), deck, card_db)
					if not rel_e.is_empty():
						_grant_relic_in_sim(rel_e, run_state, card_db, relic_db, rng, allowed_pools)
				elif tier == "boss":
					var rel_b: Dictionary = relic_db.roll_boss_combat_relic(rng, _extract_relic_ids(owned_relics), deck, card_db)
					if not rel_b.is_empty():
						_grant_relic_in_sim(rel_b, run_state, card_db, relic_db, rng, allowed_pools)
					var boss_choices: Array[Dictionary] = relic_db.roll_boss_relic_choices(rng, _extract_relic_ids(owned_relics), 3, deck, card_db)
					if not boss_choices.is_empty():
						# 优先拿加每回合能量的 Boss 遗物
						var pick_br: Dictionary = boss_choices[0]
						for br in boss_choices:
							var beff: Variant = br.get("effects", {})
							if beff is Dictionary and int((beff as Dictionary).get("energy_per_turn", 0)) > 0:
								pick_br = br
								break
						_grant_relic_in_sim(pick_br, run_state, card_db, relic_db, rng, allowed_pools)
				hp = int(run_state["hp"])
				max_hp = int(run_state["max_hp"])
				gold = int(run_state["gold"])
				deck = _sync_deck_from_run_state(run_state)
				owned_relics = run_state["bonuses"]["relics"]

				# 怪物卡牌奖励（完全使用 DeckDraftAdvisor 双档推荐决策：红标必拿 > 橙标择优 > 全零标果断跳过！）
				var rew_cards: Array[Dictionary] = CardRewardService.roll_reward_cards(
					card_db, rng, global_stage, diff_lv,
					CardRewardService.DEFAULT_REWARD_COUNT, deck, syn_svc, role_id,
					false, false, allowed_pools, tier
				)
				var advs: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(
					rew_cards, deck, card_db, syn_svc,
					{"is_shop": false, "hp": hp, "max_hp": max_hp, "stage_index": global_stage, "difficulty_level": diff_lv, "owned_relics": owned_relics, "role_id": role_id}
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
				if trace_first:
					var offer_txts: Array[String] = []
					for oi in range(rew_cards.size()):
						var odef: CardDefinition = rew_cards[oi]["def"]
						offer_txts.append("%s(T%d/%.1f)" % [odef.name, int(advs[oi]["tier"]), float(advs[oi]["score"])])
					var pick_nm: String = (rew_cards[best_idx]["def"] as CardDefinition).name if best_idx >= 0 else "跳过"
					print("    [DRAFT 战#%d] 候选=[%s] -> 选:%s | HP=%d/%d | 牌数=%d" % [battles_fought, ", ".join(offer_txts), pick_nm, hp, max_hp, deck.size()])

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
					card_db, rng, diff_lv, RunMapService.DEFAULT_SHOP_CARD_COUNT,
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
							run_state["hp"] = hp
							run_state["max_hp"] = max_hp
							run_state["gold"] = gold
							run_state["deck_ids"] = deck
							_grant_relic_in_sim(rel, run_state, card_db, relic_db, rng, allowed_pools)
							hp = int(run_state["hp"])
							max_hp = int(run_state["max_hp"])
							gold = int(run_state["gold"])
							deck = _sync_deck_from_run_state(run_state)
							owned_relics = run_state["bonuses"]["relics"]
							break
				global_stage += 1
			elif nkind == "rest":
				# 营火 AI：Lv.5 高难下低血优先回血（< 70% 或 Boss 前一层 < 85%），否则升级牌组里价值提升最大的核心牌
				var floor_num: int = int(node.get("floor", 0))
				var heal_th: float = 0.85 if floor_num >= 13 else 0.70
				if float(hp) / float(max_hp) < heal_th:
					hp = mini(max_hp, hp + RunMapService.calc_rest_heal_amount(max_hp))
				else:
					_upgrade_best_deck_card(deck, card_db)
				global_stage += 1
			elif nkind == "treasure":
				var rel_t: Dictionary = relic_db.roll_treasure_relic(rng, _extract_relic_ids(owned_relics), deck, card_db)
				gold += 35
				run_state["hp"] = hp
				run_state["max_hp"] = max_hp
				run_state["gold"] = gold
				run_state["deck_ids"] = deck
				if not rel_t.is_empty():
					_grant_relic_in_sim(rel_t, run_state, card_db, relic_db, rng, allowed_pools)
					hp = int(run_state["hp"])
					max_hp = int(run_state["max_hp"])
					gold = int(run_state["gold"])
					deck = _sync_deck_from_run_state(run_state)
					owned_relics = run_state["bonuses"]["relics"]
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
		"min_hp": min_hp,
		"deck_size": deck.size(),
		"relic_count": owned_relics.size(),
		"battles_fought": battles_fought,
		"elites_fought": elites_fought,
		"bosses_fought": bosses_fought,
		"turns_played": turns_played,
		"cards_played": cards_played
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


func _grant_relic_in_sim(
		relic_data: Dictionary,
		run_state: Dictionary,
		card_db: CardDatabase,
		relic_db: RelicDatabase,
		rng: SeededRNG,
		allowed_pools: Array[String]
	) -> void:
	if relic_data.is_empty():
		return
	var bonuses: Dictionary = run_state["bonuses"]
	var relics_arr: Array = bonuses.get("relics", [])
	var new_id: String = str(relic_data.get("id", ""))
	if new_id != "circlet":
		for r in relics_arr:
			if r is Dictionary and str((r as Dictionary).get("id", "")) == new_id:
				return
	relics_arr.append(relic_data.duplicate(true))
	bonuses["relics"] = relics_arr
	run_state["bonuses"] = bonuses
	RelicEffectEngine.apply_pickup_effects(relic_data, run_state, card_db, relic_db, rng, allowed_pools)


func _sync_deck_from_run_state(run_state: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for cid in run_state.get("deck_ids", []):
		out.append(str(cid))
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
