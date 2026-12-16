extends SceneTree

## Phase 21.0：最高难度 Lv.5（进阶10 · A10：敌血 115% · 敌攻 115%）完整 STS2 规则三幕爬塔真实胜率压测器
## 1:1 复刻真实玩家完整流程（零挑图、零作弊、四重防假跑硬断言）：
## 1. Act 1 开局必遇【先古之民 · 涅奥】三选一赐福；Act 2 / Act 3 跨幕邂逅专属先古之民（恢复 80% 已损生命 + 3 选 1 先古宝物）；
## 2. 完整 STS2 药水动态保底掉落（40% ±10%、精英 +15%、白兽/添水联动）+ 商店 3 药水货架 + 战斗内 AI 药水决策 + 战外血瓶/果汁饮用；
## 3. 严格走平均自然路线（每幕 ~6 小怪、~2 精英、~2 商店、~3 营火、~1 宝箱 + 1 守关 Boss）；
## 4. 每场战斗 100% 由 CombatAISolver 自动决策，每次选牌/商店/先古 100% 由 DeckDraftAdvisor 决定。

const DIFFICULTY_LEVEL: int = 5 # 当前游戏最高难度：Lv.5 进阶10（A10：敌血 115% · 敌攻 115%）
const RUNS_PER_ROLE: int = 6    # 5 位原版主职业 × 6 局 = 30 局完整三幕（总计 ~850 场真实高难战斗）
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
	print("  开始最高难度 Lv.%d（进阶10·A10：敌血115%%·敌攻115%%）三幕真实胜率压测" % DIFFICULTY_LEVEL)
	print("  完整接入：STS2 药水系统 + 全三幕先古之民（涅奥/Act2/Act3）+ 平均自然路线")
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
	relic_db.load_from_json(RelicDatabase.CLASSIC_PATH)
	var potion_db := PotionDatabase.new()
	if not potion_db.load_default_data():
		printerr("FATAL: PotionDatabase 未正确加载药水库！")
		quit(2)
		return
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
	var total_turns_all: int = 0
	var total_cards_all: int = 0
	var total_potions_used: int = 0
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
			var seed_val: int = 70000 + r_idx * 1000 + run_i * 89
			var res: Dictionary = _simulate_full_3_act_run(
				card_db, enemy_db, relic_db, potion_db, syn_svc,
				role_id, role_name, role_pool, starter_deck, starter_relic,
				seed_val
			)
			var bf: int = int(res.get("battles_fought", 0))
			var ef: int = int(res.get("elites_fought", 0))
			var bsf: int = int(res.get("bosses_fought", 0))
			var turns_r: int = int(res.get("turns_played", 0))
			var cards_r: int = int(res.get("cards_played", 0))
			var pots_u: int = int(res.get("potions_used", 0))
			total_battles += bf
			total_elites += ef
			total_bosses += bsf
			total_turns_all += turns_r
			total_cards_all += cards_r
			total_potions_used += pots_u
			if bool(res["victory"]) and (bf < 12 or bsf < 3 or turns_r < 30 or cards_r < 70):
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
			print("  [%s #%d] %s | 抵达=%s | 战=%d(精%d/B%d) | 药水用=%d | HP=%d/%d(最低%d) | 牌=%d 宝=%d" % [
				role_name, run_i + 1,
				"WIN " if bool(res["victory"]) else "LOSS",
				str(res["death_stage"]),
				bf, ef, bsf, pots_u,
				int(res["hp"]), int(res["max_hp"]), int(res.get("min_hp", 0)),
				int(res["deck_size"]), int(res["relic_count"])
			])
			if not bool(res["victory"]) and not str(res.get("forensic", "")).is_empty():
				print("      [法医尸检] %s" % str(res["forensic"]))
		print("  >>> 角色汇总 [%s]：%d / %d 胜 (%.1f%%)" % [role_name, role_wins, RUNS_PER_ROLE, 100.0 * float(role_wins) / float(RUNS_PER_ROLE)])

	var elapsed_s: float = float(Time.get_ticks_msec() - t0) / 1000.0
	var win_rate: float = 100.0 * float(total_wins) / float(maxi(1, total_runs))
	print("=================================================================")
	print("  总战绩（Lv.%d 进阶10·A10）：%d / %d 胜  |  三幕通关胜率 = %.1f%%" % [DIFFICULTY_LEVEL, total_wins, total_runs, win_rate])
	print("  第1幕通关率 = %.1f%%  |  第2幕通关率 = %.1f%%  |  耗时 = %.1fs" % [
		100.0 * float(act1_clears) / float(maxi(1, total_runs)),
		100.0 * float(act2_clears) / float(maxi(1, total_runs)),
		elapsed_s
	])
	print("  真实战斗总量 = %d 场（平均每局 %.1f 战 / %.1f 精英 / %.1f Boss / 饮药 %.1f 瓶）" % [
		total_battles,
		float(total_battles) / float(maxi(1, total_runs)),
		float(total_elites) / float(maxi(1, total_runs)),
		float(total_bosses) / float(maxi(1, total_runs)),
		float(total_potions_used) / float(maxi(1, total_runs))
	])
	if not death_reasons.is_empty():
		print("  阵亡节点分布：%s" % JSON.stringify(death_reasons))
	print("=================================================================")
	quit(0)


func _simulate_full_3_act_run(
		card_db: CardDatabase,
		enemy_db: EnemyDatabase,
		relic_db: RelicDatabase,
		potion_db: PotionDatabase,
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
	# 与模式一实机体验 100% 对齐：全 5 大初始角色（铁甲/静默/故障/储君/亡灵）全融合发牌与跨职业 AI 选牌/战斗！
	var allowed_pools: Array[String] = CardSynergyService.STS2_FIVE_POOLS.duplicate()
	var max_hp: int = 80 if role_pool == "ironclad" else (70 if role_pool == "silent" else 75)
	var hp: int = max_hp
	var gold: int = 99
	var remove_cost: int = RunMapService.BASE_CARD_REMOVE_COST
	var potions: Array[Dictionary] = []
	var potion_drop_chance: int = PotionDatabase.BASE_DROP_CHANCE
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
		"bonuses": run_bonuses,
		"potions": potions
	}
	if not starter_relic.is_empty():
		_grant_relic_in_sim(starter_relic, run_state, card_db, relic_db, potion_db, rng, allowed_pools)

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
	var potions_used: int = 0
	var min_hp: int = max_hp

	for act_idx in range(acts.size()):
		var act_num: int = act_idx + 1
		var act_id: String = acts[act_idx]
		potion_drop_chance = PotionDatabase.BASE_DROP_CHANCE

		# Phase 21.0：每幕开局必遇先古之民（Act 1 = 涅奥；Act 2/3 = 专属先古之民）三选一赐福！
		_apply_ancient_choice_in_sim(act_num, role_id, run_state, card_db, relic_db, potion_db, rng, allowed_pools)
		hp = int(run_state["hp"])
		max_hp = int(run_state["max_hp"])
		gold = int(run_state["gold"])
		deck = _sync_deck_from_run_state(run_state)
		potions = _sync_potions_from_run_state(run_state)

		var graph: Dictionary = RunMapService.generate_act_graph(act_id, enemy_db, seed_val + act_idx * 997)
		var act_boss_eids: Array[String] = []
		var boss_nid: int = int(graph.get("boss_node_id", -1))
		var g_nodes: Array = graph.get("nodes", [])
		if boss_nid >= 0 and boss_nid < g_nodes.size() and g_nodes[boss_nid] is Dictionary:
			for beid in (g_nodes[boss_nid] as Dictionary).get("enemy_ids", []):
				act_boss_eids.append(str(beid))
		var floor0_idxs: Array[int] = []
		for ni0 in range(g_nodes.size()):
			if g_nodes[ni0] is Dictionary and int((g_nodes[ni0] as Dictionary).get("floor", -1)) == 0:
				floor0_idxs.append(ni0)
		var cur_nid: int = floor0_idxs[rng.randi_range(0, floor0_idxs.size() - 1)] if not floor0_idxs.is_empty() else -1
		var act_elites_taken: int = 0
		var step_loop_guard: int = 0

		while cur_nid >= 0 and cur_nid < g_nodes.size() and step_loop_guard < 24:
			step_loop_guard += 1
			var node: Dictionary = g_nodes[cur_nid] as Dictionary
			var nkind: String = str(node.get("kind", "combat"))
			var ntier: String = str(node.get("tier", "normal"))
			if ntier == "elite":
				act_elites_taken += 1
			var title: String = str(node.get("title", ntier))
			var owned_relics: Array = run_state["bonuses"]["relics"]

			# 战外随时检查并饮用果汁(+5最大生命)或低血时饮用鲜血药水(+20%HP)
			var used_ooc: int = _drink_out_of_combat_potions(run_state, potion_db, rng, allowed_pools)
			if used_ooc > 0:
				potions_used += used_ooc
				hp = int(run_state["hp"])
				max_hp = int(run_state["max_hp"])
				potions = _sync_potions_from_run_state(run_state)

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
				bonuses["potions"] = potions.duplicate(true)
				var pots_before: int = potions.size()

				var ctrl := CombatController.new(card_db, enemy_db)
				ctrl.start_combat(deck, enemy_ids, seed_val + global_stage * 37, role_name, DIFFICULTY_LEVEL, hp, max_hp, bonuses)
				if ctrl.state.enemies.is_empty():
					printerr("FATAL: 战斗 %s 未加载任何敌人！" % title)
					quit(2)
					return {}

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
					elif mt == "use_potion":
						ctrl.use_potion(int(act_mv.get("slot_idx", -1)), int(act_mv.get("target_idx", 0)), potion_db)
					elif mt == "play_card":
						cards_played += 1
						ctrl.play_card(int(act_mv.get("card_uid", -1)), int(act_mv.get("target_idx", 0)))
					elif mt == "end_turn":
						turns_played += 1
						ctrl.end_player_turn()
					else:
						break
				if ctrl.state.turn_number > 0:
					turns_played += 1

				if ctrl.state.phase != CombatState.Phase.VICTORY:
					var rem_e_strs: Array[String] = []
					for re_u in ctrl.state.enemies:
						if re_u.is_alive():
							rem_e_strs.append("%s(%d/%d)" % [re_u.name, re_u.hp, re_u.max_hp])
					var rel_names: Array[String] = []
					for rr_f in owned_relics:
						if rr_f is Dictionary:
							rel_names.append(str((rr_f as Dictionary).get("name", (rr_f as Dictionary).get("id", ""))))
					var pot_names: Array[String] = []
					for pp_f in ctrl.state.active_potions:
						pot_names.append(str(pp_f.get("name", "")))
					var forensic_str: String = "进战HP=%d/%d, 撑到T%d, 残敌=[%s], 剩药=[%s], 牌组=[%s], 宝物=[%s]" % [
						hp, max_hp, ctrl.state.turn_number,
						",".join(rem_e_strs), ",".join(pot_names), ",".join(deck), ",".join(rel_names)
					]
					return {
						"victory": false,
						"act1_clear": act1_clear,
						"act2_clear": act2_clear,
						"death_stage": "Act%d_%s_%s" % [act_num, tier, title],
						"forensic": forensic_str,
						"hp": 0,
						"max_hp": max_hp,
						"min_hp": 0,
						"deck_size": deck.size(),
						"relic_count": owned_relics.size(),
						"battles_fought": battles_fought,
						"elites_fought": elites_fought,
						"bosses_fought": bosses_fought,
						"turns_played": turns_played,
						"cards_played": cards_played,
						"potions_used": potions_used
					}

				# 战后同步血量、药水消耗、金币、遗物、药水掉落与 AI 选牌
				max_hp = maxi(1, ctrl.state.player.max_hp)
				hp = clampi(ctrl.state.player.hp, 1, max_hp)
				min_hp = mini(min_hp, hp)
				var rem_pots: Array[Dictionary] = []
				for rp in ctrl.state.active_potions:
					rem_pots.append(rp.duplicate(true))
				potions_used += maxi(0, pots_before - rem_pots.size())
				potions = rem_pots

				var post_heal: int = RelicEffectEngine.get_run_relic_int(owned_relics, "post_combat_heal")
				if post_heal > 0:
					hp = mini(max_hp, hp + post_heal)
				gold += RunMapService.roll_combat_gold_reward(tier, DIFFICULTY_LEVEL, rng)
				run_state["hp"] = hp
				run_state["max_hp"] = max_hp
				run_state["gold"] = gold
				run_state["deck_ids"] = deck
				run_state["potions"] = potions

				# STS2 药水动态保底掉落
				var p_drop: Dictionary = potion_db.roll_combat_potion_drop(rng, potion_drop_chance, tier, owned_relics, allowed_pools)
				potion_drop_chance = int(p_drop.get("next_chance", potion_drop_chance))
				if bool(p_drop.get("dropped", false)):
					var dropped_p: Dictionary = p_drop.get("potion", {})
					var max_ps: int = PotionDatabase.calc_max_potion_slots(owned_relics)
					if potions.size() < max_ps and not dropped_p.is_empty():
						potions.append(dropped_p.duplicate(true))
						run_state["potions"] = potions

				if tier == "elite":
					var rel_e: Dictionary = relic_db.roll_elite_relic(rng, _extract_relic_ids(owned_relics), deck, card_db)
					if not rel_e.is_empty():
						_grant_relic_in_sim(rel_e, run_state, card_db, relic_db, potion_db, rng, allowed_pools)
				elif tier == "boss":
					var rel_b: Dictionary = relic_db.roll_boss_combat_relic(rng, _extract_relic_ids(owned_relics), deck, card_db)
					if not rel_b.is_empty():
						_grant_relic_in_sim(rel_b, run_state, card_db, relic_db, potion_db, rng, allowed_pools)

				hp = int(run_state["hp"])
				max_hp = int(run_state["max_hp"])
				gold = int(run_state["gold"])
				deck = _sync_deck_from_run_state(run_state)
				potions = _sync_potions_from_run_state(run_state)
				owned_relics = run_state["bonuses"]["relics"]

				var rew_cards: Array[Dictionary] = CardRewardService.roll_reward_cards(
					card_db, rng, global_stage, DIFFICULTY_LEVEL,
					CardRewardService.DEFAULT_REWARD_COUNT, deck, syn_svc, role_id,
					false, false, allowed_pools, tier
				)
				var advs: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(
					rew_cards, deck, card_db, syn_svc,
					{"is_shop": false, "hp": hp, "max_hp": max_hp, "stage_index": global_stage, "difficulty_level": DIFFICULTY_LEVEL, "owned_relics": owned_relics, "run_bonuses": run_state["bonuses"], "enemy_db": enemy_db, "act_boss_enemy_ids": act_boss_eids, "sim_budget_ms": 420, "role_id": role_id}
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
					run_state["deck_ids"] = deck

				global_stage += 1
			elif nkind == "shop":
				# 商店 AI（A10 大师级黄金消费顺序：1.先配齐至少 2 瓶Boss救命顶药(50~75金极高性价比) → 2.删基础打击 → 3.买 S 级强推卡 → 4.买顶级遗物 → 5.余钱补药/买一般推荐卡）
				var max_ps_s: int = PotionDatabase.calc_max_potion_slots(owned_relics)
				var shop_pots: Array[Dictionary] = []
				if potions.size() < max_ps_s and gold >= 50 and not PotionDatabase.has_sozu(owned_relics):
					shop_pots = potion_db.roll_shop_potions(rng, 3, allowed_pools)
					for sp_i in range(shop_pots.size()):
						if potions.size() >= mini(2, max_ps_s):
							break
						var sp: Dictionary = shop_pots[sp_i]
						var sp_price: int = int(sp.get("price", 50))
						var sp_pot: Dictionary = sp.get("potion", {})
						var sp_id: String = str(sp_pot.get("id", ""))
						if gold >= sp_price and sp_id in ["fairy_in_a_bottle", "ghost_in_a_jar", "beetle_juice", "strength_potion", "dexterity_potion", "focus_potion", "fear_potion", "fire_potion", "block_potion", "fortify_potion", "bone_brew", "fruit_juice", "blood_potion", "regen_potion", "heart_of_iron", "explosive_potion", "ancient_potion", "weak_potion", "duplication_potion", "power_potion", "blessing_of_the_forge", "essence_of_darkness", "cosmic_concoction", "cunning_potion", "doom_elixir", "poison_potion", "liquid_bronze", "distilled_chaos", "swift_potion", "energy_potion"]:
							gold -= sp_price
							potions.append(sp_pot.duplicate(true))
							sp["bought"] = true
							shop_pots[sp_i] = sp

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
				# 第 1 轮只买真正 S 级强推卡（tier == 2）
				for _buy_s in range(2):
					var s_advs: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(
						shop_stock, deck, card_db, syn_svc,
						{"is_shop": true, "gold": gold, "hp": hp, "max_hp": max_hp, "stage_index": global_stage, "difficulty_level": DIFFICULTY_LEVEL, "owned_relics": owned_relics, "run_bonuses": run_state["bonuses"], "enemy_db": enemy_db, "act_boss_enemy_ids": act_boss_eids, "sim_budget_ms": 420, "role_id": role_id}
					)
					var b_idx: int = -1
					var b_sc: float = -999.0
					for si in range(s_advs.size()):
						if bool(shop_stock[si].get("sold", false)):
							continue
						if int(s_advs[si]["tier"]) >= 2 and float(s_advs[si]["score"]) > b_sc and gold >= int(shop_stock[si].get("price", 999)):
							b_sc = float(s_advs[si]["score"])
							b_idx = si
					if b_idx < 0:
						break
					var chosen_it: Dictionary = shop_stock[b_idx]
					gold -= int(chosen_it.get("price", 50))
					chosen_it["sold"] = true
					shop_stock[b_idx] = chosen_it
					var sdef: CardDefinition = chosen_it["def"]
					deck.append(sdef.id + ("+" if bool(chosen_it.get("upgraded", false)) else ""))

				# 余钱补满第 3 槽顶级药水
				if potions.size() < max_ps_s and gold >= 50 and not shop_pots.is_empty():
					for sp2 in shop_pots:
						if potions.size() >= max_ps_s:
							break
						if bool(sp2.get("bought", false)):
							continue
						var sp_price2: int = int(sp2.get("price", 50))
						var sp_pot2: Dictionary = sp2.get("potion", {})
						var sp_id2: String = str(sp_pot2.get("id", ""))
						if gold >= sp_price2 and sp_id2 in ["fairy_in_a_bottle", "ghost_in_a_jar", "beetle_juice", "strength_potion", "dexterity_potion", "focus_potion", "fear_potion", "fire_potion", "block_potion", "fortify_potion", "bone_brew", "fruit_juice", "blood_potion", "regen_potion", "heart_of_iron", "explosive_potion", "ancient_potion", "weak_potion", "duplication_potion", "power_potion", "blessing_of_the_forge", "essence_of_darkness", "cosmic_concoction", "cunning_potion", "doom_elixir", "poison_potion", "liquid_bronze", "distilled_chaos", "swift_potion", "energy_potion"]:
							gold -= sp_price2
							potions.append(sp_pot2.duplicate(true))

				if gold >= 150:
					var rolled_rel: Array[Dictionary] = relic_db.roll_shop_relics(rng, _extract_relic_ids(owned_relics), 3, deck, card_db)
					var best_rel: Dictionary = {}
					var best_rel_mp: int = 0
					var best_rel_val: float = 30.0
					for rel in rolled_rel:
						var mp: int = int(rel.get("merchant_price", rel.get("price", 0)))
						if mp <= 0:
							var rr: String = str(rel.get("rarity", "common"))
							mp = 300 if rr == "rare" else (225 if rr == "uncommon" else (175 if rr == "shop" else 150))
						if gold < mp:
							continue
						var r_sc: float = DeckDraftAdvisor.score_relic(rel, deck, card_db, {"act_num": act_num, "role_id": role_id, "hp": hp, "max_hp": max_hp})
						if r_sc > best_rel_val:
							best_rel_val = r_sc
							best_rel = rel
							best_rel_mp = mp
					if not best_rel.is_empty():
						gold -= best_rel_mp
						run_state["hp"] = hp
						run_state["max_hp"] = max_hp
						run_state["gold"] = gold
						run_state["deck_ids"] = deck
						run_state["potions"] = potions
						_grant_relic_in_sim(best_rel, run_state, card_db, relic_db, potion_db, rng, allowed_pools)
						hp = int(run_state["hp"])
						max_hp = int(run_state["max_hp"])
						gold = int(run_state["gold"])
						deck = _sync_deck_from_run_state(run_state)
						potions = _sync_potions_from_run_state(run_state)

				# 若牌组还很精简(< 20 张)且有余钱，允许补 1 张一般推荐卡
				if deck.size() < 20 and gold >= 75:
					var s_advs2: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(
						shop_stock, deck, card_db, syn_svc,
						{"is_shop": true, "gold": gold, "hp": hp, "max_hp": max_hp, "stage_index": global_stage, "difficulty_level": DIFFICULTY_LEVEL, "owned_relics": owned_relics, "run_bonuses": run_state["bonuses"], "enemy_db": enemy_db, "act_boss_enemy_ids": act_boss_eids, "sim_budget_ms": 360, "role_id": role_id}
					)
					var b2_idx: int = -1
					var b2_sc: float = -999.0
					for si2 in range(s_advs2.size()):
						if bool(shop_stock[si2].get("sold", false)):
							continue
						if int(s_advs2[si2]["tier"]) >= 1 and float(s_advs2[si2]["score"]) > b2_sc and gold >= int(shop_stock[si2].get("price", 999)):
							b2_sc = float(s_advs2[si2]["score"])
							b2_idx = si2
					if b2_idx >= 0:
						var chosen_it2: Dictionary = shop_stock[b2_idx]
						gold -= int(chosen_it2.get("price", 50))
						var sdef2: CardDefinition = chosen_it2["def"]
						deck.append(sdef2.id + ("+" if bool(chosen_it2.get("upgraded", false)) else ""))

				run_state["gold"] = gold
				run_state["deck_ids"] = deck
				run_state["potions"] = potions
				global_stage += 1
			elif nkind == "rest":
				var floor_num: int = int(node.get("floor", 0))
				var has_post_heal: bool = RelicEffectEngine.get_run_relic_int(owned_relics, "post_combat_heal") >= 5
				var heal_th: float = (0.84 if floor_num >= 12 else 0.68) if has_post_heal else (0.90 if floor_num >= 12 else 0.78)
				if float(hp) / float(max_hp) < heal_th:
					hp = mini(max_hp, hp + RunMapService.calc_rest_heal_amount(max_hp))
				else:
					var upg_i: int = DeckDraftAdvisor.choose_best_upgrade_by_sim(
						deck, card_db, enemy_db,
						{"difficulty_level": DIFFICULTY_LEVEL, "max_hp": max_hp, "owned_relics": owned_relics, "run_bonuses": run_state["bonuses"], "act_boss_enemy_ids": act_boss_eids}
					)
					if upg_i >= 0 and upg_i < deck.size() and not deck[upg_i].ends_with("+"):
						deck[upg_i] = deck[upg_i] + "+"
					else:
						_upgrade_best_deck_card(deck, card_db)
				run_state["hp"] = hp
				run_state["deck_ids"] = deck
				global_stage += 1
			elif nkind == "event":
				run_state["hp"] = hp
				run_state["max_hp"] = max_hp
				run_state["gold"] = gold
				run_state["deck_ids"] = deck
				run_state["potions"] = potions
				var ev_data: Dictionary = MysteryEventService.roll_event(act_num, rng, hp, max_hp, gold, deck)
				var ev_opts: Array = ev_data.get("options", [])
				if not ev_opts.is_empty():
					var ev_advs: Array[Dictionary] = MysteryEventService.evaluate_event_options(ev_data, run_state, card_db)
					var best_ev_i: int = 0
					var best_ev_sc: float = -999.0
					for ei in range(ev_advs.size()):
						if float(ev_advs[ei].get("score", 0.0)) > best_ev_sc:
							best_ev_sc = float(ev_advs[ei]["score"])
							best_ev_i = ei
					MysteryEventService.apply_event_option(ev_opts[best_ev_i] as Dictionary, run_state, card_db, relic_db, potion_db, rng, allowed_pools)
					hp = int(run_state["hp"])
					max_hp = int(run_state["max_hp"])
					gold = int(run_state["gold"])
					deck = _sync_deck_from_run_state(run_state)
					potions = _sync_potions_from_run_state(run_state)
				global_stage += 1
			elif nkind == "treasure":
				var rel_t: Dictionary = relic_db.roll_treasure_relic(rng, _extract_relic_ids(owned_relics), deck, card_db)
				gold += 35
				run_state["hp"] = hp
				run_state["max_hp"] = max_hp
				run_state["gold"] = gold
				run_state["deck_ids"] = deck
				run_state["potions"] = potions
				if not rel_t.is_empty():
					_grant_relic_in_sim(rel_t, run_state, card_db, relic_db, potion_db, rng, allowed_pools)
					hp = int(run_state["hp"])
					max_hp = int(run_state["max_hp"])
					gold = int(run_state["gold"])
					deck = _sync_deck_from_run_state(run_state)
					potions = _sync_potions_from_run_state(run_state)
				global_stage += 1

			# 平均自然路线推进（每幕默认约 1.5~2 精英、不挑神图；仅在残血 < 48% 时避免明知必死还主动撞精英）
			var next_raw: Variant = node.get("next_ids", [])
			if not (next_raw is Array) or (next_raw as Array).is_empty():
				cur_nid = -1
			else:
				var cands_n: Array[int] = []
				for nx in (next_raw as Array):
					var nxi: int = int(nx)
					if nxi >= 0 and nxi < g_nodes.size():
						cands_n.append(nxi)
				if cands_n.is_empty():
					cur_nid = -1
				else:
					var low_hp_now: bool = (float(hp) / float(maxi(1, max_hp)) < 0.48)
					var filtered_n: Array[int] = []
					if low_hp_now:
						for ci_r in cands_n:
							if str((g_nodes[ci_r] as Dictionary).get("kind", "")) == "rest":
								filtered_n.append(ci_r)
					if filtered_n.is_empty() and (low_hp_now or act_elites_taken >= 2):
						for ci_ne in cands_n:
							if str((g_nodes[ci_ne] as Dictionary).get("tier", "")) != "elite":
								filtered_n.append(ci_ne)
					var pool_n: Array[int] = filtered_n if not filtered_n.is_empty() else cands_n
					cur_nid = pool_n[rng.randi_range(0, pool_n.size() - 1)]

		if act_idx == 0:
			act1_clear = true
		elif act_idx == 1:
			act2_clear = true
		if act_idx < 2:
			# 跨幕进入下一幕先古之民治愈（A10 恢复 80% 已损生命）
			hp = mini(max_hp, hp + AncientService.calc_ancient_heal(hp, max_hp, DIFFICULTY_LEVEL))
			run_state["hp"] = hp

	return {
		"victory": true,
		"act1_clear": true,
		"act2_clear": true,
		"death_stage": "ALL_3_ACTS_CLEAR",
		"hp": hp,
		"max_hp": max_hp,
		"min_hp": min_hp,
		"deck_size": deck.size(),
		"relic_count": (run_state["bonuses"]["relics"] as Array).size(),
		"battles_fought": battles_fought,
		"elites_fought": elites_fought,
		"bosses_fought": bosses_fought,
		"turns_played": turns_played,
		"cards_played": cards_played,
		"potions_used": potions_used
	}


func _apply_ancient_choice_in_sim(
		act_num: int,
		role_id: String,
		run_state: Dictionary,
		card_db: CardDatabase,
		relic_db: RelicDatabase,
		potion_db: PotionDatabase,
		rng: SeededRNG,
		allowed_pools: Array[String]
	) -> void:
	var owned_relics: Array = run_state["bonuses"]["relics"]
	var deck_cur: Array[String] = _sync_deck_from_run_state(run_state)
	var enc: Dictionary = AncientService.roll_ancient_encounter(act_num, relic_db, rng, _extract_relic_ids(owned_relics), deck_cur, card_db)
	var opts: Array[Dictionary] = enc.get("options", [])
	if opts.is_empty():
		return
	var advs: Array[Dictionary] = DeckDraftAdvisor.evaluate_ancient_choices(
		opts, deck_cur, card_db,
		{"act_num": act_num, "role_id": role_id, "hp": int(run_state["hp"]), "max_hp": int(run_state["max_hp"])}
	)
	var best_i: int = 0
	var best_s: float = -999.0
	for i in range(advs.size()):
		if float(advs[i].get("score", 0.0)) > best_s:
			best_s = float(advs[i]["score"])
			best_i = i
	var chosen_rel: Variant = opts[best_i].get("relic", {})
	if chosen_rel is Dictionary and not (chosen_rel as Dictionary).is_empty():
		_grant_relic_in_sim(chosen_rel as Dictionary, run_state, card_db, relic_db, potion_db, rng, allowed_pools)


func _drink_out_of_combat_potions(run_state: Dictionary, potion_db: PotionDatabase, rng: SeededRNG, allowed_pools: Array[String]) -> int:
	var used: int = 0
	var pots: Array = run_state.get("potions", [])
	var i: int = pots.size() - 1
	while i >= 0:
		var pd: Dictionary = pots[i]
		var pid: String = str(pd.get("id", ""))
		var hp: int = int(run_state["hp"])
		var mhp: int = maxi(1, int(run_state["max_hp"]))
		var want_drink: bool = (pid == "fruit_juice") or (pid == "entropic_brew" and pots.size() <= 1) or (pid == "blood_potion" and float(hp) / float(mhp) < 0.72)
		if want_drink:
			pots.remove_at(i)
			run_state["potions"] = pots
			PotionDatabase.use_potion_out_of_combat(pd, run_state, potion_db, rng, allowed_pools)
			pots = run_state.get("potions", [])
			used += 1
		i -= 1
	return used


func _pick_average_natural_path(graph: Dictionary, rng: SeededRNG) -> Array[Dictionary]:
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
		var picked_nd: Dictionary = nodes_arr[picked_idx]
		if str(picked_nd.get("tier", "")) == "elite":
			elites_taken += 1
		path.append(picked_nd)
		cur_idx = picked_idx
	return path


func _find_worst_basic_index(deck: Array[String]) -> int:
	# 第一最高优先级：立刻清理诅咒牌与永久伤口/状态污染牌（如涅奥的牺牲/诅咒珍珠带来的伤口/诅咒）！
	for i0 in range(deck.size()):
		var cid0: String = CardSynergyService.strip_upgrade_suffix(deck[i0])
		if cid0 in ["wound", "burn", "dazed", "void", "slimed", "decay", "curse_injury", "curse_regret", "curse_pain", "curse_doubt", "curse_shame", "curse_clumsy", "curse_writhe", "curse_parasite", "curse_decay", "injury", "regret", "pain", "doubt", "shame", "clumsy", "writhe", "parasite"]:
			return i0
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
		potion_db: PotionDatabase,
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
	if potion_db != null and not PotionDatabase.has_sozu(relics_arr):
		var pots: Array = run_state.get("potions", [])
		var max_ps: int = PotionDatabase.calc_max_potion_slots(relics_arr)
		if new_id == "lost_coffer" and pots.size() < max_ps:
			pots.append(potion_db.roll_random_potion(rng, allowed_pools))
		elif new_id in ["alchemical_coffer", "phial_holster"]:
			while pots.size() < max_ps:
				var np: Dictionary = potion_db.roll_random_potion(rng, allowed_pools)
				if np.is_empty():
					break
				pots.append(np)
		run_state["potions"] = pots


func _sync_deck_from_run_state(run_state: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for cid in run_state.get("deck_ids", []):
		out.append(str(cid))
	return out


func _sync_potions_from_run_state(run_state: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p in run_state.get("potions", []):
		if p is Dictionary:
			out.append((p as Dictionary).duplicate(true))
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
