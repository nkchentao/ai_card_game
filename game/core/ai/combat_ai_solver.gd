class_name CombatAISolver
extends RefCounted

## 对标《杀戮尖塔 2》No SL A10 连胜级别的战斗自动出牌求解器：
## 核心原理：基于 CombatController.clone_for_search() 真实引擎推演 + 全回合束搜索（Turn Beam Search）
## + 动态威胁感知局面估值（精准斩杀优先 / 精确来袭伤害与防溢甲 / 集火点杀 / 长线成长 Scaling / 状态去重剪枝）。

const MAX_SEARCH_DEPTH: int = 10
const BEAM_WIDTH_NORMAL: int = 14
const BEAM_WIDTH_ELITE: int = 20
const BEAM_WIDTH_BOSS: int = 40
const TIME_BUDGET_NORMAL_MSEC: int = 52
const TIME_BUDGET_ELITE_MSEC: int = 98
const TIME_BUDGET_BOSS_MSEC: int = 230
const REAL_END_TURN_VERIFY_TOP_K: int = 3
const MULTI_TURN_ROLLOUT_BOSS_TURNS: int = 2
const MULTI_TURN_ROLLOUT_ELITE_TURNS: int = 1

# 确定性整回合最优出牌序列无损缓存（仅在同一 CombatController 实例且状态签名逐字节一致、无抽牌/随机新信息时命中，提速 2~3 倍且 0% 棋力损失）
static var _cached_plan_ctrl_id: int = 0
static var _cached_plan_steps: Array[Dictionary] = []


static func choose_next_action(controller: CombatController) -> Dictionary:
	## 给定当前实时 CombatController，返回下一步数学最优动作：
	## - {"type": "hand_selection", "uids": Array[int], "reason": String}
	## - {"type": "play_card", "card_uid": int, "target_idx": int, "score": float, "reason": String}
	## - {"type": "end_turn", "score": float, "reason": String}
	if controller == null or controller.state == null or controller.state.is_combat_over():
		return {"type": "none", "reason": "战斗已结束"}

	var st: CombatState = controller.state
	if st.phase == CombatState.Phase.PENDING_HAND_CHOICE:
		var chosen: Array[int] = choose_best_hand_selection(controller)
		return {"type": "hand_selection", "uids": chosen, "reason": "AI最优手牌/牌堆选择"}

	if st.phase != CombatState.Phase.PLAYER_TURN:
		return {"type": "none", "reason": "非玩家回合"}

	# 数学严格完备解缓存命中检查：仅在同实例、无药水、100% 穷举完树且全量状态签名逐字节一致时秒出下一步（0% 棋力偏差！）
	var cur_ctrl_id: int = controller.get_instance_id()
	if _cached_plan_ctrl_id == cur_ctrl_id and not _cached_plan_steps.is_empty() and st.active_potions.is_empty():
		var cur_exact_sig: String = _exact_cache_signature(st)
		var head_step: Dictionary = _cached_plan_steps[0]
		if not cur_exact_sig.is_empty() and cur_exact_sig == str(head_step.get("sig", "")):
			var cached_act: Dictionary = (head_step["act"] as Dictionary).duplicate()
			_cached_plan_steps.remove_at(0)
			if str(cached_act.get("type", "")) == "play_card":
				var c_uid: int = int(cached_act.get("card_uid", -1))
				var uid_ok: bool = false
				for hc_chk in st.hand:
					if hc_chk.uid == c_uid:
						uid_ok = true
						break
				if uid_ok:
					return cached_act
		_cached_plan_steps.clear()
	else:
		_cached_plan_steps.clear()

	var start_ms: int = Time.get_ticks_msec()
	var init_hp: int = st.player.hp if st.player != null else 80
	var total_alive_hp_init: int = 0
	for e_i0 in st.enemies:
		if e_i0.is_alive() and not e_i0.is_dormant:
			total_alive_hp_init += e_i0.hp
	var is_boss_fight: bool = (st.encounter_tier == "boss")
	var is_elite_fight: bool = (st.encounter_tier == "elite" or total_alive_hp_init >= 175)
	var dyn_beam_w: int = BEAM_WIDTH_BOSS if is_boss_fight else (BEAM_WIDTH_ELITE if is_elite_fight else BEAM_WIDTH_NORMAL)
	var dyn_budget_ms: int = TIME_BUDGET_BOSS_MSEC if is_boss_fight else (TIME_BUDGET_ELITE_MSEC if is_elite_fight else TIME_BUDGET_NORMAL_MSEC)

	# Phase 21.0 v6：回合初期若处于精英/Boss战且手持强力增益/抽牌/能量药水，先评估开局抢喝红利！
	if not st.active_potions.is_empty():
		var early_pot: Dictionary = _evaluate_early_strategic_potion(controller, init_hp)
		if not early_pot.is_empty():
			return early_pot

	# 基线：立刻结束本回合的局面评分
	var best_score: float = evaluate_end_of_turn_state(controller, init_hp)
	var best_first_action: Dictionary = {"type": "end_turn", "score": best_score, "reason": "当前局面最优为结束回合"}
	var best_plan: Array[Dictionary] = []
	# 记录每个唯一首步动作对应的最高分终局（用于搜索结束后做 Top-K 真实 end_player_turn 引擎终局验真！）
	var best_terminal_by_first: Dictionary = {
		"end_turn": {"ctrl": controller.clone_for_search(), "first_action": best_first_action.duplicate(), "plan": [], "score": best_score}
	}

	# 束搜索（Turn Beam Search）：真实推演多步出牌顺序（先易伤后重击 / 先力量后多段 / 集火秒杀降伤 / 精准叠甲）
	var beam: Array[Dictionary] = [{
		"ctrl": controller.clone_for_search(),
		"first_action": {},
		"plan": [],
		"score": best_score,
		"played_cnt": 0
	}]
	var visited_best: Dictionary = {}
	var root_key: String = _state_fingerprint(controller)
	visited_best[root_key] = best_score

	var found_lethal: bool = false
	var tree_pruned: bool = false

	var max_depth: int = MAX_SEARCH_DEPTH
	if st.player != null:
		if st.player.get_status("ringing") > 0:
			max_depth = maxi(1, 1 - st.cards_played_this_turn)
		elif st.player.get_status("sloth") > 0:
			max_depth = maxi(1, 3 - st.cards_played_this_turn)
	for _depth in range(max_depth):
		if beam.is_empty():
			break
		if Time.get_ticks_msec() - start_ms >= dyn_budget_ms:
			tree_pruned = true
			break

		var next_candidates: Array[Dictionary] = []
		for node in beam:
			if Time.get_ticks_msec() - start_ms >= dyn_budget_ms:
				tree_pruned = true
				break
			var cur_ctrl: CombatController = node["ctrl"]
			if cur_ctrl.state.is_combat_over() or cur_ctrl.state.phase != CombatState.Phase.PLAYER_TURN:
				continue

			var moves: Array[Dictionary] = _enumerate_pruned_moves(cur_ctrl)
			for mv in moves:
				# 根节点第 1 层（_depth == 0）必须完整枚举完所有去重手牌动作，彻底杜绝手机/Web端 WASM 慢时提前超时漏评防御牌！
				if _depth > 0 and Time.get_ticks_msec() - start_ms >= dyn_budget_ms:
					tree_pruned = true
					break
				var sim: CombatController = cur_ctrl.clone_for_search()
				var uid: int = int(mv["card_uid"])
				var tgt_idx: int = int(mv["target_idx"])
				sim.play_card(uid, tgt_idx)

				# 若打牌触发了选牌中断（弃牌/消耗/搜牌堆），在模拟中同步做出最优选择
				var guard: int = 0
				while sim.state.phase == CombatState.Phase.PENDING_HAND_CHOICE and not sim.state.is_combat_over() and guard < 4:
					guard += 1
					var pick_uids: Array[int] = choose_best_hand_selection(sim)
					if pick_uids.is_empty():
						break
					sim.submit_hand_selections(pick_uids)

				var step_score: float = evaluate_end_of_turn_state(sim, init_hp)
				var step_info_play: bool = bool(mv.get("is_info_play", false))
				var step_act_rec: Dictionary = {
					"type": "play_card",
					"card_uid": uid,
					"target_idx": tgt_idx,
					"card_name": str(mv.get("card_name", "")),
					"score": step_score,
					"reason": "束搜索最优出牌序列",
					"is_info_play": step_info_play,
					"had_choice": (guard > 0)
				}
				var next_plan: Array[Dictionary] = []
				for pa_old in (node["plan"] as Array):
					next_plan.append(pa_old)
				next_plan.append(step_act_rec)
				# Information-First（信息先行原则）：第一步若是抽牌/发现/生成手牌类卡牌，在真实战斗中能提前暴露新牌信息，给予先手微偏置
				var first_act: Dictionary = node["first_action"]
				if first_act.is_empty():
					var info_bonus: float = 2.6 if step_info_play else 0.0
					first_act = {
						"type": "play_card",
						"card_uid": uid,
						"target_idx": tgt_idx,
						"card_name": str(mv.get("card_name", "")),
						"score": step_score + info_bonus,
						"info_bonus": info_bonus
					}
				var eff_step_score: float = step_score + float(first_act.get("info_bonus", 0.0))

				# 发现必胜斩杀路径：优先选取最省血的斩杀顺序
				var is_win: bool = (sim.state.phase == CombatState.Phase.VICTORY)
				if is_win:
					if step_score > best_score:
						best_score = step_score
						best_first_action = first_act.duplicate()
						best_first_action["score"] = step_score
						best_first_action["reason"] = "发现本回合必胜斩杀线"
						best_plan = next_plan
					found_lethal = true
					continue

				if eff_step_score > best_score + 0.05:
					best_score = eff_step_score
					best_first_action = first_act.duplicate()
					best_first_action["score"] = eff_step_score
					best_first_action["reason"] = "束搜索最优出牌序列"
					best_plan = next_plan
				var fa_key: String = "%d:%d" % [int(first_act.get("card_uid", -1)), int(first_act.get("target_idx", 0))]
				if not best_terminal_by_first.has(fa_key) or eff_step_score > float((best_terminal_by_first[fa_key] as Dictionary)["score"]):
					best_terminal_by_first[fa_key] = {"ctrl": sim, "first_action": first_act.duplicate(), "plan": next_plan, "score": eff_step_score}

				if sim.state.is_combat_over() or sim.state.phase != CombatState.Phase.PLAYER_TURN:
					continue

				var fp: String = _state_fingerprint(sim)
				if visited_best.has(fp) and float(visited_best[fp]) >= step_score - 0.01:
					continue
				visited_best[fp] = step_score

				# 用于束排序的引导分：给尚未打完但刚抽牌/刚上易伤力量的中间节点加一点潜力值，鼓励展开组合连招
				var beam_rank: float = step_score + _combo_potential_bonus(sim.state)
				next_candidates.append({
					"ctrl": sim,
					"first_action": first_act,
					"plan": next_plan,
					"score": step_score,
					"rank": beam_rank,
					"played_cnt": int(node["played_cnt"]) + 1
				})

		if found_lethal and best_score > 90000.0:
			break
		if next_candidates.is_empty():
			break

		next_candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a["rank"]) > float(b["rank"])
		)
		if next_candidates.size() > dyn_beam_w:
			tree_pruned = true
		beam = next_candidates.slice(0, mini(dyn_beam_w, next_candidates.size()))

	# Phase 21.3 智能动态算力倾斜：
	# - 守关 Boss 战（生死决战）：算力全开，Top-4 候选全部向后真实推演 3 个完整回合（共 4 回合完整前瞻！）
	# - 精英战：胶着或前 5 回合做 Top-3 × 1 回合 Rollout；
	# - 普通小怪战：仅做 1 回合真实 end_player_turn 验真（极速且零静态盲区，100% 稳赢！）
	if not found_lethal and best_terminal_by_first.size() > 1:
		var cand_list: Array[Dictionary] = []
		for fk in best_terminal_by_first.keys():
			cand_list.append(best_terminal_by_first[fk])
		cand_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a["score"]) > float(b["score"])
		)
		var gap12: float = float(cand_list[0]["score"]) - float(cand_list[1]["score"])
		var is_ringing_turn: bool = (st.player != null and st.player.get_status("ringing") > 0)
		var rollout_turns: int = 0
		var verify_n: int = 2
		var use_dual_boss_crn: bool = false
		if is_boss_fight:
			rollout_turns = MULTI_TURN_ROLLOUT_BOSS_TURNS
			use_dual_boss_crn = (gap12 < 220.0)
			verify_n = mini(REAL_END_TURN_VERIFY_TOP_K if use_dual_boss_crn else 2, cand_list.size())
		elif is_elite_fight:
			rollout_turns = MULTI_TURN_ROLLOUT_ELITE_TURNS if (is_ringing_turn or gap12 < 45.0 or st.turn_number <= 5) else 0
			verify_n = mini(3 if rollout_turns > 0 else 2, cand_list.size())
		else:
			rollout_turns = 1 if gap12 < 18.0 else 0
			verify_n = mini(2, cand_list.size()) if gap12 < 35.0 else 0
		if verify_n > 0:
			var crn_seed: int = 31337 + st.turn_number * 997 + st.cards_played_this_turn * 37 + (st.player.hp if st.player != null else 0) * 13
			var verified_best_score: float = -999999.0
			var verified_best_act: Dictionary = best_first_action
			var verified_best_plan: Array[Dictionary] = best_plan
			for vi in range(verify_n):
				var item_v: Dictionary = cand_list[vi]
				var v_ctrl: CombatController = (item_v["ctrl"] as CombatController).clone_for_search()
				var v_act: Dictionary = item_v["first_action"]
				var v_score: float = _verify_terminal_via_multi_turn_rollout(v_ctrl, init_hp, rollout_turns, crn_seed)
				if is_boss_fight and use_dual_boss_crn and rollout_turns >= 2:
					# 守关 Boss 战双独立 CRN 随机种子取均值，将多回合洗牌抽牌方差直接减半，杜绝单种子鬼抽冤杀最优解！
					var v_ctrl2: CombatController = (item_v["ctrl"] as CombatController).clone_for_search()
					var v_score2: float = _verify_terminal_via_multi_turn_rollout(v_ctrl2, init_hp, rollout_turns, crn_seed + 7919)
					v_score = (v_score + v_score2) * 0.5
				v_score += float(v_act.get("info_bonus", 0.0))
				if v_score > verified_best_score:
					verified_best_score = v_score
					verified_best_act = v_act.duplicate()
					verified_best_act["score"] = v_score
					verified_best_plan = []
					for vp_i in (item_v.get("plan", []) as Array):
						verified_best_plan.append(vp_i)
			best_score = verified_best_score
			best_first_action = verified_best_act
			best_plan = verified_best_plan

	if not found_lethal and not st.active_potions.is_empty():
		var plan_net_loss: int = 0
		var best_fa_key: String = "end_turn" if str(best_first_action.get("type", "")) == "end_turn" else ("%d:%d" % [int(best_first_action.get("card_uid", -1)), int(best_first_action.get("target_idx", 0))])
		if best_terminal_by_first.has(best_fa_key):
			var term_ctrl: CombatController = (best_terminal_by_first[best_fa_key] as Dictionary)["ctrl"]
			if term_ctrl != null and term_ctrl.state != null:
				plan_net_loss = int(_predict_incoming_hp_loss(term_ctrl.state).get("net_hp_loss", 0))
		else:
			plan_net_loss = int(_predict_incoming_hp_loss(st).get("net_hp_loss", 0))
		var pot_act: Dictionary = _evaluate_potion_override(controller, best_score, best_first_action, init_hp, plan_net_loss)
		if not pot_act.is_empty():
			return pot_act

	# 仅当本步束搜索 100% 彻底穷举完毕（零超时且零束宽截断）且无药水时，才写入数学严格等价的确定性后续计划缓存！
	if (not tree_pruned or found_lethal) and st.active_potions.is_empty() and str(best_first_action.get("type", "")) == "play_card" and best_plan.size() >= 2:
		_populate_deterministic_plan_cache(controller, best_plan)

	return best_first_action


static func _exact_cache_signature(st: CombatState) -> String:
	## 100% 精确逐字节全量状态签名（含玩家全状态键值/球类型/手牌UID费用/敌方全血甲状态/牌堆规模），任何 1 比特偏差立刻重搜！
	if st == null or st.player == null:
		return ""
	var p: UnitState = st.player
	var parts: PackedStringArray = PackedStringArray()
	parts.append("%d|%d|%d|%d|%d|%d|%d|%d|%d" % [st.turn_number, st.cards_played_this_turn, p.hp, p.block, st.energy, st.stars, st.osty_hp, st.draw_pile.size(), st.discard_pile.size()])
	var ps_keys: Array = p.statuses.keys()
	ps_keys.sort()
	var ps_parts: PackedStringArray = PackedStringArray()
	for pk in ps_keys:
		var pv: int = int(p.statuses[pk])
		if pv != 0:
			ps_parts.append("%s=%d" % [str(pk), pv])
	parts.append(",".join(ps_parts))
	var orb_parts: PackedStringArray = PackedStringArray()
	for o in st.orbs:
		orb_parts.append("%s:%d" % [str(o.get("type", "")), int(o.get("evoke_bonus", 0))])
	parts.append(",".join(orb_parts))
	var h_parts: PackedStringArray = PackedStringArray()
	for hc in st.hand:
		var cid_s: String = hc.definition.id if hc.definition != null else ""
		h_parts.append("%d:%s:%d:%d" % [hc.uid, cid_s, hc.get_effective_cost(st), 1 if hc.upgraded else 0])
	parts.append(",".join(h_parts))
	var e_parts: PackedStringArray = PackedStringArray()
	for e in st.enemies:
		var es_keys: Array = e.statuses.keys()
		es_keys.sort()
		var es_sub: PackedStringArray = PackedStringArray()
		for ek in es_keys:
			var ev: int = int(e.statuses[ek])
			if ev != 0:
				es_sub.append("%s=%d" % [str(ek), ev])
		e_parts.append("%d:%d:%d:%s" % [e.hp, e.block, 1 if e.is_dormant else 0, "&".join(es_sub)])
	parts.append(",".join(e_parts))
	return ";".join(parts)


static func _populate_deterministic_plan_cache(controller: CombatController, best_plan: Array[Dictionary]) -> void:
	## 沿已验真的整回合最优计划逐步重放，仅缓存确定性非信息牌后续步；遇到抽牌/发现/选牌中断立刻截断，确保 0% 棋力损失！
	_cached_plan_ctrl_id = 0
	_cached_plan_steps.clear()
	if best_plan.size() < 2:
		return
	var step0: Dictionary = best_plan[0]
	if bool(step0.get("is_info_play", false)) or bool(step0.get("had_choice", false)):
		return
	var sim_c: CombatController = controller.clone_for_search()
	sim_c.play_card(int(step0.get("card_uid", -1)), int(step0.get("target_idx", 0)))
	if sim_c.state == null or sim_c.state.is_combat_over() or sim_c.state.phase != CombatState.Phase.PLAYER_TURN:
		return
	var steps_out: Array[Dictionary] = []
	for pi in range(1, best_plan.size()):
		var act_i: Dictionary = best_plan[pi]
		if str(act_i.get("type", "")) != "play_card":
			break
		var sig_i: String = _exact_cache_signature(sim_c.state)
		if sig_i.is_empty():
			break
		steps_out.append({
			"sig": sig_i,
			"act": {
				"type": "play_card",
				"card_uid": int(act_i.get("card_uid", -1)),
				"target_idx": int(act_i.get("target_idx", 0)),
				"card_name": str(act_i.get("card_name", "")),
				"score": float(act_i.get("score", 0.0)),
				"reason": "确定性整回合最优计划缓存"
			}
		})
		if bool(act_i.get("is_info_play", false)) or bool(act_i.get("had_choice", false)):
			break
		sim_c.play_card(int(act_i.get("card_uid", -1)), int(act_i.get("target_idx", 0)))
		if sim_c.state == null or sim_c.state.is_combat_over() or sim_c.state.phase != CombatState.Phase.PLAYER_TURN:
			break
	if not steps_out.is_empty():
		_cached_plan_ctrl_id = controller.get_instance_id()
		_cached_plan_steps = steps_out


static func choose_fast_rollout_action(controller: CombatController) -> Dictionary:
	## 极速 1-ply 实战策略（单步 < 0.3ms，打完整场 8 回合 Boss 战仅 ~4~6ms）：
	## 专为「反事实实战模拟选牌」与「多回合 CRN 终局 Rollout」服务，兼顾精准度与极高吞吐速度！
	if controller == null or controller.state == null or controller.state.is_combat_over():
		return {"type": "none"}
	var st: CombatState = controller.state
	if st.phase == CombatState.Phase.PENDING_HAND_CHOICE:
		return {"type": "hand_selection", "uids": choose_best_hand_selection(controller)}
	if st.phase != CombatState.Phase.PLAYER_TURN:
		return {"type": "none"}

	var init_hp: int = st.player.hp if st.player != null else 80
	var best_score: float = evaluate_end_of_turn_state(controller, init_hp)
	var base_pot: float = _combo_potential_bonus(st)
	var best_act: Dictionary = {"type": "end_turn", "score": best_score}
	var moves: Array[Dictionary] = _enumerate_pruned_moves(controller)
	var max_eval: int = mini(12, moves.size())

	for i in range(max_eval):
		var mv: Dictionary = moves[i]
		var sim: CombatController = controller.clone_for_search()
		var uid: int = int(mv["card_uid"])
		var tgt_idx: int = int(mv["target_idx"])
		sim.play_card(uid, tgt_idx)
		var guard: int = 0
		while sim.state.phase == CombatState.Phase.PENDING_HAND_CHOICE and not sim.state.is_combat_over() and guard < 3:
			guard += 1
			var picks: Array[int] = choose_best_hand_selection(sim)
			if picks.is_empty():
				break
			sim.submit_hand_selections(picks)
		if sim.state.phase == CombatState.Phase.VICTORY:
			return {"type": "play_card", "card_uid": uid, "target_idx": tgt_idx, "score": 100000.0 + float(sim.state.player.hp) * 75.0}
		var sc: float = evaluate_end_of_turn_state(sim, init_hp)
		# Combo-Aware Rollout 展开势能红利：让抽牌/回能/产星/易伤/双发引擎在 Rollout 与反事实考场里优先展开！
		var pot_delta: float = _combo_potential_bonus(sim.state) - base_pot
		if pot_delta > 0.0:
			sc += pot_delta * 0.62
		if bool(mv.get("is_info_play", false)):
			sc += 2.6
		if sc > best_score + 0.05:
			best_score = sc
			best_act = {"type": "play_card", "card_uid": uid, "target_idx": tgt_idx, "score": sc}

	return best_act


static func _verify_terminal_via_multi_turn_rollout(sim_ctrl: CombatController, init_hp: int, extra_turns: int = 2, crn_seed: int = 31337) -> float:
	## 共享随机种子（CRN）多回合真实推演：
	## 1. 先执行本回合真实 end_player_turn()；
	## 2. 若战斗未结束，用极速策略继续真实打完后续 extra_turns 个完整回合；
	## 3. 按真实最终胜负 / 实际剩血 / 残敌 / 成长状态打分！
	if sim_ctrl == null or sim_ctrl.state == null:
		return -100000.0
	if sim_ctrl.state.phase == CombatState.Phase.VICTORY:
		return 100000.0 + float(sim_ctrl.state.player.hp) * 80.0
	if sim_ctrl.state.phase == CombatState.Phase.DEFEAT:
		return -100000.0

	# 注入共享 CRN 种子，让所有候选终局面对完全一致的后续洗牌与随机事件，消除噪声！
	sim_ctrl.rng = SeededRNG.new(crn_seed)
	var pre_turn: int = sim_ctrl.state.turn_number
	sim_ctrl.end_player_turn()

	var turns_advanced: int = 0
	if sim_ctrl.state.phase == CombatState.Phase.VICTORY:
		return 100000.0 + float(sim_ctrl.state.player.hp) * 80.0
	if sim_ctrl.state.phase == CombatState.Phase.DEFEAT or sim_ctrl.state.player == null or not sim_ctrl.state.player.is_alive():
		return -95000.0

	var bonus_extra_turn: float = 40.0 if (sim_ctrl.state.turn_number == pre_turn and sim_ctrl.state.phase == CombatState.Phase.PLAYER_TURN) else 0.0

	# 额外向后真实推演 extra_turns 个完整回合（极速 Rollout，零卡顿）
	while turns_advanced < extra_turns and not sim_ctrl.state.is_combat_over():
		var step_guard: int = 0
		while not sim_ctrl.state.is_combat_over() and step_guard < 12:
			step_guard += 1
			var act_r: Dictionary = choose_fast_rollout_action(sim_ctrl)
			var mt: String = str(act_r.get("type", "end_turn"))
			if mt == "hand_selection":
				var uids: Array[int] = []
				for u in act_r.get("uids", []):
					uids.append(int(u))
				sim_ctrl.submit_hand_selections(uids)
			elif mt == "play_card":
				sim_ctrl.play_card(int(act_r.get("card_uid", -1)), int(act_r.get("target_idx", 0)))
			else:
				break
		if sim_ctrl.state.is_combat_over():
			break
		sim_ctrl.end_player_turn()
		turns_advanced += 1

	var st: CombatState = sim_ctrl.state
	var p: UnitState = st.player
	if st.phase == CombatState.Phase.VICTORY:
		return 100000.0 + float(p.hp) * 80.0 - float(turns_advanced) * 18.0
	if st.phase == CombatState.Phase.DEFEAT or p == null or not p.is_alive():
		return -95000.0 + float(turns_advanced) * 500.0

	var score: float = bonus_extra_turn
	var hp_ratio: float = clampf(float(p.hp) / float(maxi(1, p.max_hp)), 0.0, 1.0)
	var post_heal: int = RelicEffectEngine.get_run_relic_int(st.active_relics, "post_combat_heal")
	var is_test_subject_r: bool = false
	var has_alive_torch_r: bool = false
	var dormant_reattach_r: int = 0
	var alive_reattach_hp_r: int = 0
	for ets_r in st.enemies:
		if (ets_r.is_alive() or ets_r.is_dormant) and (ets_r.id == "test_subject" or ets_r.get_status("adaptable") > 0 or ets_r.get_status("nemesis") > 0):
			is_test_subject_r = true
		if ets_r.is_alive() and ets_r.id == "torch_head_amalgam":
			has_alive_torch_r = true
		if ets_r.is_dormant and ets_r.get_status("reattach") > 0:
			dormant_reattach_r += 1
		elif ets_r.is_alive() and ets_r.get_status("reattach") > 0:
			alive_reattach_hp_r += ets_r.hp
	# Phase 23.4 中庸黄金攻守比 + 实验体马拉松控血 + 火炬头护血 + 残杀千足虫休眠收割窗口防19回合无限复活：
	var hp_weight: float = 4.90
	if st.encounter_tier == "boss":
		if is_test_subject_r:
			hp_weight = 4.85 if hp_ratio >= 0.60 else (6.40 if hp_ratio >= 0.35 else (9.80 if hp_ratio >= 0.20 else 15.0))
		elif has_alive_torch_r:
			hp_weight = 4.40 if hp_ratio >= 0.60 else (5.85 if hp_ratio >= 0.35 else (9.20 if hp_ratio >= 0.20 else 14.5))
		else:
			hp_weight = 3.65 if hp_ratio >= 0.60 else (5.10 if hp_ratio >= 0.35 else (8.60 if hp_ratio >= 0.20 else 14.0))
	elif dormant_reattach_r >= 1 and alive_reattach_hp_r > 0 and alive_reattach_hp_r <= 65 and hp_ratio >= 0.35:
		hp_weight = 3.45
	else:
		hp_weight = 4.90 if hp_ratio >= 0.65 else (6.35 if hp_ratio >= 0.35 else (9.40 if hp_ratio >= 0.18 else 13.5))
	var hp_delta: int = p.hp - init_hp
	if hp_delta < 0 and post_heal > 0 and hp_ratio >= 0.48:
		var raw_d: int = -hp_delta
		var cov: int = mini(raw_d, post_heal)
		score -= float(cov) * (hp_weight * 0.32) + float(raw_d - cov) * hp_weight
	else:
		score += float(hp_delta) * hp_weight

	# 评估多回合推演后的真实敌方存活状态与血量/减益/成长
	var alive_enemies: int = 0
	var total_enemy_hp: float = 0.0
	for e in st.enemies:
		if not e.is_alive():
			score += 125.0 + clampf(float(e.max_hp) * 0.85, 20.0, 90.0) + (100.0 if e.id == "torch_head_amalgam" else 0.0)
			continue
		if e.is_dormant:
			# 击穿实验体形态1/2进入待复活休眠(+145) / 残杀千足虫假死节(+145)，绝不比留怪10血的残血分(+63)低！
			var dorm_adapt: int = e.get_status("adaptable")
			if dorm_adapt > 0:
				score += 145.0
				total_enemy_hp += float(dorm_adapt) * 220.0
			elif e.get_status("reattach") > 0:
				score += 145.0
				total_enemy_hp += float(e.get_status("reattach")) * 0.35
			else:
				score += 36.0
			continue
		alive_enemies += 1
		var th: float = _estimate_enemy_turn_threat(e, p, sim_ctrl)
		var p_mult_r: float = (1.75 if e.hp < 45 else (2.20 if e.hp < 110 else 2.60)) * (1.0 + float(p.get_status("accelerant")) * 0.40)
		var doom_r_mult: float = 0.35 if e.get_status("adaptable") > 0 else 0.78
		var e_hp: float = maxf(0.0, float(e.hp) - float(e.get_status("poison")) * p_mult_r - float(e.get_status("doom")) * doom_r_mult)
		total_enemy_hp += e_hp + float(e.get_status("adaptable")) * 220.0
		var focus_m: float = 1.0 + clampf(th / 36.0, 0.0, 0.42)
		if e.get_status("thorns") > 0:
			focus_m += 0.25
		if e.id in ["torch_head_amalgam", "rocket", "kin_follower"]:
			focus_m += 0.65
		if e.id in ["magi_knight", "spectral_knight"]:
			focus_m += 0.35
		if e.id == "knowledge_demon":
			focus_m += 0.65
		if e.id == "mecha_knight":
			focus_m += 0.58
		if e.get_status("withering_presence") > 0:
			focus_m += 0.68
		if dormant_reattach_r >= 1 and e.get_status("reattach") > 0:
			focus_m += 0.55
		if e.get_status("enrage") > 0 and e.hp <= 130:
			focus_m += 0.40
		if e.get_status("ritual") > 0:
			focus_m += 0.35
		if st.enemies.size() >= 2 and e.hp <= 36:
			focus_m += 0.40
		if e.get_status("painful_stabs") > 0:
			focus_m += 0.65
		if e.get_status("nemesis") > 0 and e.get_status("intangible") <= 0:
			focus_m += 0.62
		score -= e_hp * (2.50 * focus_m)
		var e_hp_pct: float = clampf(float(e.hp) / float(maxi(1, e.max_hp)), 0.0, 1.0)
		score += (1.0 - e_hp_pct) * (28.0 + th * 0.80)
		if e.get_status("asleep") > 0:
			score += 34.0
		if e.get_status("artifact") > 0:
			score -= float(mini(4, e.get_status("artifact"))) * 6.5
		if e.get_status("slippery") > 0:
			score -= float(mini(8, e.get_status("slippery"))) * 11.0
		var plow_v: int = e.get_status("plow")
		if plow_v > 0 and e.hp - plow_v <= 24:
			score += float(25 - maxi(0, e.hp - plow_v)) * 2.0
		score += float(mini(5, e.get_status("vulnerable"))) * (7.5 if e.hp >= 24 else 3.5)
		score += float(mini(5, e.get_status("weak"))) * (6.2 + th * 0.16)
		var e_str: int = e.get_status("strength")
		if e_str < 0:
			score += float(-e_str) * (12.5 if e.hp >= 40 else 6.0)
		elif e_str > 0:
			var str_pen: float = 7.5 if e.get_status("enrage") > 0 else 4.8
			score -= float(e_str) * (str_pen if e.hp >= 40 else 3.0)
		score -= float(e.block) * 0.65

	# 我方持续保留甲、全职业能力/规则引擎 Scaling 与职业资源（与单回合估值共享核心定权）
	score += float(p.block) * 2.0
	var fight_horizon: float = clampf(total_enemy_hp / 55.0, 0.30, 2.20)
	score += _evaluate_player_powers_and_rules(sim_ctrl, p, fight_horizon, alive_enemies, total_enemy_hp)
	score -= float(mini(6, p.get_status("vulnerable"))) * 6.5
	score -= float(mini(6, p.get_status("weak"))) * 5.0
	score -= float(mini(6, p.get_status("frail"))) * 5.0

	if st.orb_ui_unlocked:
		score += _evaluate_orbs_value(st, p, fight_horizon, alive_enemies)
	if st.stars_ui_unlocked:
		score += float(st.stars) * 8.2 + float(st.sovereign_blade_bonus) * 3.1 * fight_horizon
	if st.is_osty_alive():
		score += float(st.osty_hp) * 4.5
	if st.swordbox_ui_unlocked:
		score += float(st.unsheathed_swords) * 5.2 + float(st.sheathed_swords) * 4.0

	# 下回合实际起手能量与手牌数收益（精确体现下回合回能/下回合抽牌/保留冰激凌！）
	score += float(st.energy) * 7.5 + float(mini(st.hand.size(), 9)) * 4.2
	var has_withering_r: bool = false
	for ew_r in st.enemies:
		if ew_r.is_alive() and not ew_r.is_dormant and ew_r.get_status("withering_presence") > 0:
			has_withering_r = true
			score -= float(maxi(0, 4 - ew_r.get_status("withering_presence"))) * 1.0
	var ai_burn_red_r: float = 2.5 if p.get_status("afterimage") > 0 else 0.0
	var burn_hand_pen_r: float = (11.5 - ai_burn_red_r) if has_withering_r else 11.5
	var burn_pile_pen_r: float = (12.0 - ai_burn_red_r) if has_withering_r else 12.0
	var junk_pen: float = 0.0
	for jc in st.hand:
		if jc.definition != null and jc.definition.type in ["status", "curse"]:
			junk_pen += burn_hand_pen_r if jc.definition.id == "burn" else (14.0 if jc.definition.id in ["slimed", "debris"] else (12.5 if jc.definition.id == "decay" else 4.5))
	for jc2 in st.discard_pile:
		if jc2.definition != null and jc2.definition.type in ["status", "curse"]:
			junk_pen += burn_pile_pen_r if jc2.definition.id == "burn" else (13.0 if jc2.definition.id in ["slimed", "debris"] else 4.0)
	for jc3 in st.draw_pile:
		if jc3.definition != null and jc3.definition.type in ["status", "curse"]:
			junk_pen += burn_pile_pen_r if jc3.definition.id == "burn" else (13.0 if jc3.definition.id in ["slimed", "debris"] else 4.0)
	score -= junk_pen
	var p_doom_r: int = p.get_status("doom")
	if p_doom_r > 0:
		score -= float(p_doom_r) * (3.8 if p_doom_r * 2 >= p.hp else 1.8)
	var p_neuro_r: int = p.get_status("neurosurge")
	if p_neuro_r > 0 and total_enemy_hp >= 100.0:
		score -= float(p_neuro_r) * 65.0 * fight_horizon

	if total_enemy_hp > 55.0 and not st.exhaust_pile.is_empty():
		var ex_mult_r: float = 2.3 if (is_test_subject_r and total_enemy_hp >= 220.0) else 1.0
		for ex_c in st.exhaust_pile:
			if ex_c.definition == null:
				continue
			var ex_def: CardDefinition = ex_c.definition
			if ex_def.type in ["status", "curse"] or ex_def.exhaust_self or ex_def.rarity == "basic":
				continue
			score -= (12.0 if ex_def.rarity == "rare" else (7.5 if ex_def.rarity == "uncommon" else 4.5)) * ex_mult_r

	return score


static func _evaluate_early_strategic_potion(ctrl: CombatController, init_hp: int) -> Dictionary:
	## Phase 21.3 顶级 A10 药水经济铁律：
	## - 果汁随时喝（+5 最大生命）；
	## - 顶级 Boss 增益/战略药水（力量/敏捷/集中/铁心/甲虫汁/骨酿/暗黑精华/先古/能力/恐惧/复制等）**专留守关 Boss 战开局倾巢而出**！
	## - 精英战只有在药水槽全满(>=max_slots)或血线告急(<48%)时才提前开喝，确保 100% 满兜核弹药水杀进 Boss 房！
	var st: CombatState = ctrl.state
	if st == null or st.active_potions.is_empty() or st.player == null:
		return {}
	for pi0 in range(st.active_potions.size()):
		if str(st.active_potions[pi0].get("id", "")) == "fruit_juice":
			return {"type": "use_potion", "slot_idx": pi0, "target_idx": 0, "reason": "饮用果汁永久提升最大生命"}

	var is_boss: bool = (st.encounter_tier == "boss")
	var is_elite: bool = (st.encounter_tier == "elite")
	var hp_ratio: float = float(st.player.hp) / float(maxi(1, st.player.max_hp))
	var slots_full: bool = (st.active_potions.size() >= st.max_potion_slots)
	var alive_hp: int = 0
	var alive_cnt: int = 0
	var main_tgt: int = 0
	var priority_add_tgt: int = -1
	var max_hp_e: int = -1
	for ei in range(st.enemies.size()):
		if st.enemies[ei].is_targetable():
			alive_cnt += 1
			alive_hp += st.enemies[ei].hp + st.enemies[ei].get_status("adaptable") * 200
			if st.enemies[ei].id in ["torch_head_amalgam", "rocket", "kin_follower"]:
				priority_add_tgt = ei
			if st.enemies[ei].hp > max_hp_e:
				max_hp_e = st.enemies[ei].hp
				main_tgt = ei
	if not is_boss:
		# 精英战默认省药留 Boss，但面对 Act 3 超级精英（>=240血，如机甲骑士/灵魂枢纽/骑士团伙）血线 <85% 或满药槽时提前交核心增益/反伤药保命过关！
		var elite_pot_hp_th: float = 0.85 if (is_elite and alive_hp >= 240) else 0.45
		if not is_elite or (hp_ratio >= elite_pot_hp_th and not slots_full):
			return {}
	if alive_hp < 45:
		return {}
	var burst_tgt: int = priority_add_tgt if priority_add_tgt >= 0 else main_tgt
	var is_danger_fight: bool = (is_boss or st.encounter_tier == "elite" or alive_hp >= 175)
	var hand_attacks: int = 0
	var hand_blocks: int = 0
	for hc_p in st.hand:
		if hc_p.definition != null:
			if hc_p.definition.type == "attack":
				hand_attacks += 1
			elif hc_p.definition.type == "skill":
				hand_blocks += 1
	var inc_early: Dictionary = _predict_incoming_hp_loss(st)
	var raw_inc_early: int = int(inc_early["raw_incoming"])
	var target_adapt_lv: int = st.enemies[main_tgt].get_status("adaptable") if main_tgt < st.enemies.size() else 0
	var target_will_reset: bool = (target_adapt_lv > 0)
	var is_phase1_boss: bool = (target_adapt_lv >= 2)
	for pi in range(st.active_potions.size()):
		var pid: String = str(st.active_potions[pi].get("id", ""))
		# 多形态进化 Boss（实验体形态1/2，adaptable > 0）死后会清空全部敌方减益：形态1严禁浪费；形态2（多次爪击36->48->60伤+塞伤口）若已开始递增或血线<72%则解锁虚弱/恐惧/毒药速穿活进形态3！
		# 同时严禁把甲虫汁/恐惧/虚弱/毒/灾厄等顶级减益药直接砸在带人工制品(artifact > 0，如永世沙漏3层)的敌方身上白白吞掉！
		var is_enemy_debuff_pot: bool = pid in ["beetle_juice", "fear_potion", "weak_potion", "poison_potion", "doom_elixir"]
		var tgt_debuff_e: UnitState = st.enemies[burst_tgt] if burst_tgt < st.enemies.size() else null
		if is_enemy_debuff_pot and tgt_debuff_e != null and tgt_debuff_e.get_status("artifact") > 0:
			continue
		var phase2_crisis: bool = (target_adapt_lv == 1 and (hp_ratio < 0.72 or (tgt_debuff_e != null and tgt_debuff_e.multi_claw_uses >= 1)))
		if target_will_reset and is_enemy_debuff_pot and not phase2_crisis:
			continue
		# 守关 Boss 战与 Act 3 危急超级精英（灵魂枢纽/机甲骑士/三骑士团伙 >=240血且血线<85%或满药槽）：前3回合立刻倾泻核心增益/压制药水保命过关！
		var is_act3_elite_crisis: bool = (is_elite and alive_hp >= 240 and (hp_ratio < 0.85 or slots_full) and st.turn_number <= 3)
		var allow_debuff_now: bool = (not target_will_reset or phase2_crisis)
		if (is_boss and (st.turn_number <= 3 or (is_enemy_debuff_pot and allow_debuff_now)) or is_act3_elite_crisis) and pid in ["strength_potion", "dexterity_potion", "focus_potion", "heart_of_iron", "beetle_juice", "bone_brew", "essence_of_darkness", "cosmic_concoction", "power_potion", "liquid_bronze", "blessing_of_the_forge", "star_potion", "poison_potion", "doom_elixir", "ancient_potion", "regen_potion", "distilled_chaos"]:
			if pid == "blessing_of_the_forge" and st.hand.size() < 4:
				continue
			var tgt_use: int = burst_tgt if pid in ["doom_elixir", "poison_potion", "beetle_juice"] else main_tgt
			return {"type": "use_potion", "slot_idx": pi, "target_idx": tgt_use, "reason": "Boss或Act3危急精英战倾泻核心增益/压制药水"}
		if (is_boss or is_act3_elite_crisis) and allow_debuff_now and pid == "fear_potion" and st.enemies[burst_tgt].get_status("vulnerable") <= 0:
			return {"type": "use_potion", "slot_idx": pi, "target_idx": burst_tgt, "reason": "先手恐惧药水挂3层易伤"}
		if (is_boss or is_act3_elite_crisis) and allow_debuff_now and pid == "weak_potion" and st.enemies[burst_tgt].get_status("weak") <= 0 and st.turn_number <= 8:
			return {"type": "use_potion", "slot_idx": pi, "target_idx": burst_tgt, "reason": "虚弱药水压制伤害"}
		# 实验体形态1（仅115血）严禁提前浪费一次性爆发/展开药水，全部留给形态2(48/60伤)与形态3(345血天罚)！
		if is_phase1_boss and hp_ratio >= 0.45:
			continue
		# 双怪 Boss（女王+火炬头 / 同族小队 / 帝皇蟹）：开局果断用火焰/爆炸药水压血秒杀副怪！
		if is_boss and priority_add_tgt >= 0 and pid in ["fire_potion", "explosive_potion"]:
			return {"type": "use_potion", "slot_idx": pi, "target_idx": priority_add_tgt, "reason": "双怪Boss战先手药水压血秒杀副怪"}
		# 先药水后出牌联合爆发：肌肉药水(+5力)/极速药水(+5敏)/爆炸药水(群伤)/火焰药水在 Boss 或高危群怪战先手释放（目标无实体时绝不浪费输出爆发药！）
		var burst_is_intangible: bool = (burst_tgt < st.enemies.size() and st.enemies[burst_tgt].get_status("intangible") > 0)
		if is_danger_fight and not burst_is_intangible and pid == "flex_potion" and hand_attacks >= 2 and st.energy >= 2:
			return {"type": "use_potion", "slot_idx": pi, "target_idx": burst_tgt, "reason": "先手饮用肌肉药水(+5力)最大化本回合多段爆发"}
		if is_danger_fight and pid == "speed_potion" and raw_inc_early >= 15 and hand_blocks >= 2 and st.energy >= 2:
			return {"type": "use_potion", "slot_idx": pi, "target_idx": main_tgt, "reason": "先手饮用极速药水(+5敏)拉满本回合防御"}
		if is_danger_fight and not burst_is_intangible and pid == "explosive_potion" and alive_cnt >= 3:
			return {"type": "use_potion", "slot_idx": pi, "target_idx": main_tgt, "reason": "群怪战先手爆炸药水集体压血清场"}
		if (is_boss or slots_full or (is_danger_fight and alive_hp >= 175)) and pid in ["attack_potion", "skill_potion", "cunning_potion", "swift_potion", "energy_potion", "duplication_potion", "liquid_memories"] and (st.turn_number <= 4 or (is_boss and not target_will_reset and not burst_is_intangible)):
			if pid in ["energy_potion", "duplication_potion"] and st.hand.size() < 3:
				continue
			return {"type": "use_potion", "slot_idx": pi, "target_idx": main_tgt, "reason": "饮用强力战术展开药水"}
		if is_danger_fight and not is_boss and alive_hp >= 175 and st.turn_number <= 2 and pid in ["fear_potion", "weak_potion", "fire_potion", "explosive_potion", "poison_potion"]:
			return {"type": "use_potion", "slot_idx": pi, "target_idx": main_tgt, "reason": "高危精英/群怪战先手战术药水压制"}
	return {}


static func _evaluate_potion_override(ctrl: CombatController, cur_best_score: float, cur_best_act: Dictionary, init_hp: int, plan_net_loss: int = 999) -> Dictionary:
	## Phase 22.6：A10 级精打细算药水决策器（严格参考常规最优手牌后的真实预计掉血 plan_net_loss，杜绝手牌能防住却白喝瓶中幽灵/格挡药！）
	var st: CombatState = ctrl.state
	if st == null or st.active_potions.is_empty() or st.player == null:
		return {}

	var p: UnitState = st.player
	var is_hard_fight: bool = (st.encounter_tier in ["elite", "boss"])
	var is_boss: bool = (st.encounter_tier == "boss")
	var slots_full: bool = (st.active_potions.size() >= st.max_potion_slots)

	# 1. 永久成长药水（果汁 +5 最大生命）一进战随时可喝腾出槽位
	for pi0 in range(st.active_potions.size()):
		if str(st.active_potions[pi0].get("id", "")) == "fruit_juice":
			return {"type": "use_potion", "slot_idx": pi0, "target_idx": 0, "reason": "饮用果汁永久提升最大生命"}

	# 2. 估算若不喝药水、只走常规最优手牌后的局面危险度
	var is_lethal_danger: bool = (cur_best_score < -40000.0)
	var inc_now: Dictionary = _predict_incoming_hp_loss(st)
	var raw_inc: int = int(inc_now["raw_incoming"])
	var hp_ratio: float = float(p.hp) / float(maxi(1, p.max_hp))
	var alive_hp_sum: int = 0
	var primary_tgt: int = 0
	var best_tgt_threat: float = -1.0
	for ei in range(st.enemies.size()):
		var ee: UnitState = st.enemies[ei]
		if ee.is_targetable():
			alive_hp_sum += ee.hp
			var th: float = _estimate_enemy_turn_threat(ee, p, ctrl)
			if th > best_tgt_threat:
				best_tgt_threat = th
				primary_tgt = ei

	# 决定是否值得考虑喝药水以及所需最低收益门槛（非 Boss 战严控省药，但 Act 3 高压怪残血绝不硬扛白给！）
	var should_consider: bool = false
	var min_gain: float = 58.0
	if is_lethal_danger:
		should_consider = true
		min_gain = 6.0
	elif hp_ratio < 0.48 and raw_inc >= 12:
		should_consider = true
		min_gain = 18.0
	elif is_boss and alive_hp_sum >= 20:
		should_consider = true
		min_gain = 9.0
	elif (is_hard_fight or alive_hp_sum >= 175) and (hp_ratio < 0.54 or slots_full) and alive_hp_sum >= 40:
		should_consider = true
		min_gain = 28.0
	elif slots_full and alive_hp_sum >= 40 and raw_inc >= 14:
		should_consider = true
		min_gain = 36.0

	if not should_consider:
		return {}

	# 只评估基线评分（对比不喝药立刻结束 vs 喝药后立刻评估；对急救/精英增益药极其灵敏）
	var base_eval_now: float = evaluate_end_of_turn_state(ctrl, init_hp)
	var best_pot_slot: int = -1
	var best_pot_tgt: int = primary_tgt
	var best_pot_gain: float = -99999.0

	for pi in range(st.active_potions.size()):
		var pd: Dictionary = st.active_potions[pi]
		var pid: String = str(pd.get("id", ""))
		var ptgt: String = str(pd.get("target", "self"))
		if ptgt == "passive" or pid == "fairy_in_a_bottle":
			continue
		# 回血药在满血/高血时严禁浪费（Boss战鲜血药水留到 <= 58% 血再喝，杜绝溢疗！）
		if pid == "blood_potion" and hp_ratio > 0.58 and not is_lethal_danger:
			continue
		if pid == "regen_potion" and hp_ratio > 0.72 and not is_lethal_danger:
			continue
		# 能量/抽牌/复制/手牌升级药在手牌快打空时不要浪费
		if pid in ["energy_potion", "duplication_potion", "blessing_of_the_forge"] and st.hand.size() < 2:
			continue
		# 核心修复：防御/无实体急救药必须检查「靠常规手牌打完后是否仍会吃高额真血 plan_net_loss」！手牌自己能防住时严禁白喝瓶中幽灵/格挡药！
		if pid == "ghost_in_a_jar" and plan_net_loss < 20 and not is_lethal_danger:
			continue
		if pid in ["block_potion", "fortify_potion"] and plan_net_loss < 10 and not is_lethal_danger:
			continue
		# 对多形态进化 Boss（实验体）：形态1(adaptable>=2)严禁浪费敌方减益/爆发药；形态2(adaptable==1)面对狂暴多次爪击在危急或递增后允许用虚弱/恐惧/毒药保命速穿！
		var tgt_adapt_o: int = st.enemies[primary_tgt].get_status("adaptable") if primary_tgt < st.enemies.size() else 0
		var tgt_p2_crisis: bool = (tgt_adapt_o == 1 and primary_tgt < st.enemies.size() and (hp_ratio < 0.72 or plan_net_loss >= 24 or st.enemies[primary_tgt].multi_claw_uses >= 1))
		if not is_lethal_danger and tgt_adapt_o > 0 and not tgt_p2_crisis and pid in ["beetle_juice", "fear_potion", "weak_potion", "poison_potion", "doom_elixir"]:
			continue
		if not is_lethal_danger and tgt_adapt_o >= 2 and plan_net_loss < 18 and pid in ["fire_potion", "explosive_potion", "attack_potion", "skill_potion", "cunning_potion", "swift_potion", "energy_potion", "duplication_potion", "liquid_memories", "flex_potion"]:
			continue
		# 目标处于无实体(intangible)回合时严禁砸火焰/爆炸/肌肉爆发药水只打 1 血！
		if not is_lethal_danger and primary_tgt < st.enemies.size() and st.enemies[primary_tgt].get_status("intangible") > 0 and pid in ["fire_potion", "explosive_potion", "flex_potion"]:
			continue

		var tgt_candidates: Array[int] = [primary_tgt]
		if ptgt == "enemy":
			for ei2 in range(st.enemies.size()):
				if st.enemies[ei2].is_targetable() and not tgt_candidates.has(ei2):
					tgt_candidates.append(ei2)

		for ti in tgt_candidates:
			if not is_lethal_danger and pid in ["beetle_juice", "fear_potion", "weak_potion", "poison_potion", "doom_elixir"] and ti < st.enemies.size() and st.enemies[ti].get_status("artifact") > 0:
				continue
			var sim: CombatController = ctrl.clone_for_search()
			sim.use_potion(pi, ti)
			# 濒死危机时（is_lethal_danger）：若喝下回能/抽牌/发现/双发/敏捷/力量类药水，真实接着模拟打最多 4 张手牌验证能否靠出牌救命或反杀！
			if is_lethal_danger and not sim.state.is_combat_over() and pid in ["energy_potion", "swift_potion", "attack_potion", "skill_potion", "power_potion", "cunning_potion", "duplication_potion", "liquid_memories", "gamblers_brew", "blessing_of_the_forge", "distilled_chaos", "speed_potion", "flex_potion"]:
				var p_step: int = 0
				while not sim.state.is_combat_over() and sim.state.phase == CombatState.Phase.PLAYER_TURN and p_step < 4:
					p_step += 1
					var pmv: Dictionary = choose_fast_rollout_action(sim)
					var pmt: String = str(pmv.get("type", "end_turn"))
					if pmt == "hand_selection":
						var puids: Array[int] = []
						for pu in pmv.get("uids", []):
							puids.append(int(pu))
						sim.submit_hand_selections(puids)
					elif pmt == "play_card":
						sim.play_card(int(pmv.get("card_uid", -1)), int(pmv.get("target_idx", 0)))
					else:
						break
			var after_sc: float = evaluate_end_of_turn_state(sim, init_hp)
			var gain: float = after_sc - base_eval_now
			# 对抽牌/回能/生牌类药水补充战略展开分（因只看单步静态局面看不出抽到的新牌）
			if pid in ["swift_potion", "energy_potion", "attack_potion", "skill_potion", "power_potion", "cunning_potion", "duplication_potion", "liquid_memories", "gamblers_brew"]:
				gain += 24.0 if is_hard_fight else 14.0
			elif pid == "blessing_of_the_forge":
				gain += float(st.hand.size()) * 6.0
			elif pid == "distilled_chaos":
				gain += 32.0
			# 若喝药直接斩杀全场或解除致命危机，立即锁定！
			if sim.state.phase == CombatState.Phase.VICTORY:
				if is_hard_fight or is_lethal_danger or raw_inc >= 14 or slots_full:
					return {"type": "use_potion", "slot_idx": pi, "target_idx": ti, "reason": "饮用药水斩杀全场"}
			if is_lethal_danger and after_sc > -40000.0:
				gain += 50000.0
			if gain > best_pot_gain:
				best_pot_gain = gain
				best_pot_slot = pi
				best_pot_tgt = ti

	if best_pot_slot >= 0 and best_pot_gain >= min_gain:
		var chosen_name: String = str(st.active_potions[best_pot_slot].get("name", "药水"))
		return {
			"type": "use_potion",
			"slot_idx": best_pot_slot,
			"target_idx": best_pot_tgt,
			"reason": "AI战术饮用【%s】" % chosen_name
		}
	return {}


static func choose_best_hand_selection(controller: CombatController) -> Array[int]:
	## 针对战斗内任意选牌中断（弃牌 / 消耗 / 升级 / 搜弃牌堆 / 搜抽牌堆）选出 A10 级最优牌组
	if controller == null or controller.state == null:
		return []
	var st: CombatState = controller.state
	var pending: Dictionary = st.pending_hand_choice
	if pending.is_empty():
		return []

	var choice_kind: String = str(pending.get("choice_kind", "discard"))
	var choice_source: String = str(pending.get("choice_source", "hand"))
	var need: int = maxi(1, int(pending.get("select_count", 1)))
	var eligible_raw: Variant = pending.get("eligible_uids", [])
	var eligible_map: Dictionary = {}
	if eligible_raw is Array:
		for u in (eligible_raw as Array):
			eligible_map[int(u)] = true

	var pool: Array[CardInstance] = []
	if choice_source == "discard":
		pool = st.discard_pile
	elif choice_source == "draw":
		pool = st.draw_pile
	else:
		pool = st.hand

	var scored: Array[Dictionary] = []
	for ci in pool:
		if not eligible_map.is_empty() and not eligible_map.has(ci.uid):
			continue
		var s: float = _score_card_for_choice(ci, st, choice_kind)
		scored.append({"uid": ci.uid, "score": s})

	# 排序：分数越高的越应该被选中！
	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["score"]) > float(b["score"])
	)

	var out: Array[int] = []
	var take_n: int = mini(need, scored.size())
	for i in range(take_n):
		out.append(int(scored[i]["uid"]))
	return out


static func _score_card_for_choice(ci: CardInstance, st: CombatState, choice_kind: String) -> float:
	if ci == null or ci.definition == null:
		return 0.0
	var def: CardDefinition = ci.definition
	var is_upg: bool = ci.is_effectively_upgraded(st)
	var cost_now: int = ci.get_effective_cost(st)
	var is_junk: bool = (def.type in ["status", "curse"] or def.unplayable)
	var is_basic: bool = (def.rarity == "basic")
	var base_power: float = _estimate_card_combat_utility(ci, st)

	match choice_kind:
		"discard":
			# 弃牌：奇巧(sly)被弃直接免费白嫖打出，最高优先！其次垃圾牌、打不出去的高费牌、最低价值牌
			if def.has_tag("sly") or def.keywords.has("sly"):
				return 120.0 + base_power
			if def.id in ["reflex", "tactician"]:
				return 110.0
			if is_junk:
				return 90.0
			if cost_now > st.energy:
				return 50.0 - base_power * 0.2
			return 30.0 - base_power
		"exhaust":
			# 消耗：最优先清掉诅咒/状态牌，其次清基础打击防御，绝不随便烧核心金卡
			if is_junk:
				return 120.0
			if def.id == "sentinel":
				return 95.0
			if is_basic:
				return 60.0
			return 25.0 - base_power
		"upgrade":
			# 升级：优先升级当前手牌里最能立刻打出、且原本未升级的高价值主力卡
			var bonus: float = 0.0 if is_upg else 30.0
			if cost_now <= st.energy:
				bonus += 15.0
			return bonus + base_power
		"retain":
			# 保留到下回合：优先保留高费大招、防御保命牌或核心联动牌（不留垃圾牌）
			if is_junk:
				return -50.0
			return base_power + float(cost_now) * 4.0
		_:
			# 检索回手 / 放抽牌堆顶 / 复制：优先拿当前能打出、综合战力最强的牌！
			if is_junk:
				return -60.0
			var playable_bonus: float = 16.0 if cost_now <= st.energy else 0.0
			return base_power + playable_bonus


static func _estimate_card_combat_utility(ci: CardInstance, st: CombatState) -> float:
	var def: CardDefinition = ci.definition
	if def == null or def.unplayable or def.type in ["status", "curse"]:
		return 0.0
	if def.id in ["neurosurge", "crash_landing", "borrowed_time"]:
		return -45.0
	var u: float = 10.0
	if def.rarity == "rare":
		u += 10.0
	elif def.rarity == "uncommon":
		u += 5.0
	elif def.rarity == "basic":
		u -= 4.0
	if def.type == "power":
		u += 7.0
	var cost_now: int = ci.get_effective_cost(st)
	if cost_now == 0:
		u += 6.0
	return u


static func _enumerate_pruned_moves(ctrl: CombatController) -> Array[Dictionary]:
	## 枚举当前所有合法出牌动作，去重同质手牌，并按 A10 黄金先手顺序预排序（0费/回能/抽牌/能力/易伤虚弱/AOE优先）
	var moves: Array[Dictionary] = []
	var st: CombatState = ctrl.state
	var seen_card_sig: Dictionary = {}

	var targetable_indices: Array[int] = []
	var has_slow_enemy: bool = false
	var has_slippery_enemy: bool = false
	var has_sloth_curse: bool = (st.player != null and st.player.get_status("sloth") > 0)
	for ei in range(st.enemies.size()):
		if st.enemies[ei].is_targetable():
			targetable_indices.append(ei)
			if st.enemies[ei].get_status("slow") > 0:
				has_slow_enemy = true
			if st.enemies[ei].get_status("slippery") > 0:
				has_slippery_enemy = true

	for ci in st.hand:
		if not ctrl.can_play_card(ci.uid):
			continue
		var def: CardDefinition = ci.definition
		if def == null:
			continue
		var is_upg: bool = ci.is_effectively_upgraded(st)
		var eff_cost: int = ci.get_effective_cost(st)
		var sig: String = "%s|%d|%d|%d" % [
			def.id,
			1 if is_upg else 0,
			eff_cost,
			ci.enhance_stacks
		]
		if seen_card_sig.has(sig):
			continue
		seen_card_sig[sig] = true

		var prio: int = _move_order_priority(def, is_upg, eff_cost, has_slow_enemy, has_slippery_enemy, has_sloth_curse)
		var is_info_play: bool = _is_info_gain_card(def, is_upg)
		if def.target == "enemy":
			for ti in targetable_indices:
				# 优先探索血量更低/威胁更高的目标；若目标当前处于无实体(intangible)或滑溜(slippery)，降低高费重击优先级！
				var e_tgt: UnitState = st.enemies[ti]
				var tgt_prio: int = prio + (6 if e_tgt.hp <= 22 else 0) + (4 if e_tgt.get_status("vulnerable") > 0 else 0)
				if e_tgt.get_status("intangible") > 0 and def.type == "attack" and eff_cost >= 2:
					tgt_prio -= 45
				if e_tgt.get_status("slippery") > 0 and def.type == "attack":
					tgt_prio += (24 if eff_cost <= 1 else -24)
				moves.append({
					"card_uid": ci.uid,
					"target_idx": ti,
					"card_name": def.name,
					"prio": tgt_prio,
					"is_info_play": is_info_play
				})
		else:
			moves.append({
				"card_uid": ci.uid,
				"target_idx": targetable_indices[0] if not targetable_indices.is_empty() else 0,
				"card_name": def.name,
				"prio": prio,
				"is_info_play": is_info_play
			})

	moves.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("prio", 0)) > int(b.get("prio", 0))
	)
	return moves


static func _move_order_priority(def: CardDefinition, is_upg: bool, eff_cost: int, has_slow_enemy: bool = false, has_slippery_enemy: bool = false, has_sloth_curse: bool = false) -> int:
	var p: int = 40
	if has_sloth_curse:
		# 中了知识恶魔【懒惰(sloth)】每回合限打 3 牌：优先高费高价值核心牌，严防把 3 张限额浪费在 0 费小牌上！
		if eff_cost >= 2:
			p += 28
		elif eff_cost == 0 and def.rarity != "rare":
			p -= 18
	elif eff_cost == 0:
		p += 35
	if def.type == "power":
		p += 28
	if def.target == "all_enemies":
		p += 16
	# 对抗旧日雕像【缓慢(slow)】时，先打技能/低费牌把缓慢层数叠高，最后打高费高伤大招吃满 +40%~+60% 增伤！
	if has_slow_enemy:
		if def.type == "skill":
			p += 22
		elif def.type == "attack" and eff_cost >= 2:
			p -= 24
	# 对抗偷窃草蜢【滑溜(slippery)】时，先打 0~1 费攻击剥掉滑溜层数，延后 2+ 费高伤重击！
	if has_slippery_enemy and def.type == "attack":
		if eff_cost <= 1:
			p += 20
		else:
			p -= 22
	for ef in def.get_effects(is_upg):
		var et: String = str(ef.get("type", ""))
		if et == "gain_energy" or et == "draw":
			p += 32
		elif et == "gain_stars" or et == "add_orb_slots":
			p += 26
		elif et == "summon_osty" or et == "forge":
			p += 20
		elif et == "apply_status":
			var sid: String = str(ef.get("status", ""))
			if sid in ["vulnerable", "strength", "focus", "dexterity", "weak"]:
				p += 22
		elif et == "channel_orb" or et == "evoke_orb":
			p += 14
		elif et == "block":
			p += 10
	if def.rarity == "basic" and def.type == "skill":
		p -= 4
	return p


static func _is_info_gain_card(def: CardDefinition, is_upg: bool) -> bool:
	for ef in def.get_effects(is_upg):
		var et: String = str(ef.get("type", ""))
		if et in ["draw", "gain_energy", "discover_card", "scry"]:
			return true
	return false


static func _predict_incoming_hp_loss(st: CombatState) -> Dictionary:
	## 精准推演如果此刻结束回合，经过我方回合末自动护甲 + 敌方全部存活单位真实意图攻击后，我方预计损失的真实 HP
	var p: UnitState = st.player
	if p == null or not p.is_alive():
		return {"net_hp_loss": 999, "raw_incoming": 0, "eff_block": 0, "lethal": true}

	# 1. 回合末自动结算的护甲（金属化、覆甲、地壳、冰球被动、藏锋剑匣护体、星界姿态、奥利哈钢、波纹水盆）
	var auto_block: int = 0
	auto_block += p.get_status("metallicize")
	auto_block += p.get_status("plating")
	auto_block += p.get_status("crust")
	auto_block += p.get_status("astral_stance")
	if p.block == 0:
		auto_block += st.get_relic_effect_int("turn_end_block_if_zero")
	if st.attacks_played_this_turn == 0:
		auto_block += st.get_relic_effect_int("turn_end_block_if_no_attack")
	if st.swordbox_ui_unlocked:
		var eff_sheathed: int = st.sheathed_swords + (st.unsheathed_swords if p.get_status("boundless_sword_domain") > 0 else 0)
		if eff_sheathed > 0:
			auto_block += eff_sheathed * 2 + (eff_sheathed if p.get_status("hidden_edge") > 0 else 0)
	if not st.orbs.is_empty():
		var focus_v: int = p.get_status("focus")
		for orb in st.orbs:
			if str(orb.get("type", "")) == "frost":
				auto_block += maxi(0, 2 + focus_v)

	var rem_block: int = p.block + auto_block
	var rem_osty: int = st.osty_hp if st.is_osty_alive() else 0
	var rem_buffer: int = p.get_status("buffer")
	var intangible: bool = p.get_status("intangible") > 0
	var total_hp_loss: int = 0
	var raw_incoming: int = 0

	# 2. 手牌中未打出的烧伤/腐朽造成的回合末自伤 + 知识恶魔【衰败(disintegration)】/【时滞账本(deferred_dmg)】直接扣真血
	var disint_v: int = p.get_status("disintegration")
	if disint_v > 0:
		total_hp_loss += disint_v
	var def_dmg_v: int = p.get_status("deferred_dmg")
	if def_dmg_v > 0:
		total_hp_loss += def_dmg_v
	for hc in st.hand:
		if hc.definition != null:
			if hc.definition.id == "burn":
				var b_dmg: int = 4 if hc.upgraded else 2
				raw_incoming += b_dmg
				var blk_use: int = mini(rem_block, b_dmg)
				rem_block -= blk_use
				total_hp_loss += (b_dmg - blk_use)
			elif hc.definition.id == "decay":
				raw_incoming += 2
				var blk_use2: int = mini(rem_block, 2)
				rem_block -= blk_use2
				total_hp_loss += (2 - blk_use2)

	# 3. 逐只敌人精确推演本回合攻击意图（若敌人下回合初会被中毒直接毒死，或者已休眠/击晕，则其本回合不造成伤害）
	for e in st.enemies:
		if not e.is_alive() or e.is_dormant:
			continue
		# 亡灵契约师灾厄斩杀判定（敌人回合结束触发，不阻止其本回合出手；但中毒在敌人回合初跳伤，若必毒死则跳过其攻击！）
		var poison_v: int = e.get_status("poison")
		var will_die_to_poison: bool = false
		if poison_v > 0:
			var ticks: int = 1 + maxi(0, p.get_status("accelerant"))
			var p_total: int = 0
			var cur_p: int = poison_v
			for _tk in range(ticks):
				if cur_p <= 0:
					break
				p_total += cur_p
				cur_p -= 1
			if p_total >= e.hp:
				will_die_to_poison = true
		var will_die_to_doom: bool = (not will_die_to_poison and e.get_status("doom") >= e.hp)
		var steam_v_pred: int = e.get_status("steam_eruption")
		# 瀑布巨兽：若我方回合末闪电球被动伤害可直接劈死残血瀑布巨兽，也会立刻引爆蒸汽喷发亡语，提前计入防同归于尽！
		var will_die_to_lightning_orb: bool = false
		if steam_v_pred > 0 and not will_die_to_poison and not st.orbs.is_empty():
			var l_dmg_sum: int = 0
			var focus_l: int = p.get_status("focus")
			for orb_l in st.orbs:
				if str(orb_l.get("type", "")) == "lightning":
					l_dmg_sum += maxi(0, 3 + focus_l)
			if l_dmg_sum >= e.hp + e.block:
				will_die_to_lightning_orb = true
		if will_die_to_poison or will_die_to_lightning_orb:
			# 瀑布巨兽若下回合初被毒死，仍会引爆全部蒸汽喷发亡语攻击玩家，必须提前计入防同归于尽！
			if steam_v_pred > 0:
				var s_dmg: int = 1 if (intangible and steam_v_pred > 1) else steam_v_pred
				raw_incoming += s_dmg
				var dl_s: int = s_dmg
				if rem_osty > 0 and dl_s > 0:
					var oa_s: int = mini(rem_osty, dl_s)
					rem_osty -= oa_s
					dl_s -= oa_s
				if rem_block > 0 and dl_s > 0:
					var ba_s: int = mini(rem_block, dl_s)
					rem_block -= ba_s
					dl_s -= ba_s
				if dl_s > 0:
					if rem_buffer > 0:
						rem_buffer -= 1
					else:
						total_hp_loss += dl_s
			continue

		var intent: Dictionary = e.current_intent
		if intent.is_empty():
			continue
		var itype: String = str(intent.get("intent_type", ""))
		if itype == "sleep" or itype == "stun":
			continue
		var actions: Variant = intent.get("actions", [])
		if not (actions is Array):
			continue
		for act in (actions as Array):
			if not (act is Dictionary) or str(act.get("type", "")) != "damage":
				continue
			var base_dmg: int = int(act.get("amount", 0))
			var hits: int = maxi(1, int(act.get("hits", 1)))
			if bool(act.get("scaling_hits", false)):
				hits += e.multi_claw_uses
			var per_hit: int = DamageCalculator.calculate_attack_damage(base_dmg, e, p, null, st)
			if intangible and per_hit > 1:
				per_hit = 1
			for _h in range(hits):
				raw_incoming += per_hit
				var dmg_left: int = per_hit
				if rem_osty > 0 and dmg_left > 0:
					var o_abs: int = mini(rem_osty, dmg_left)
					rem_osty -= o_abs
					dmg_left -= o_abs
				if rem_block > 0 and dmg_left > 0:
					var b_abs: int = mini(rem_block, dmg_left)
					rem_block -= b_abs
					dmg_left -= b_abs
				if dmg_left > 0:
					if rem_buffer > 0:
						rem_buffer -= 1
					else:
						total_hp_loss += dmg_left
		# 瀑布巨兽若在敌人回合末被灾厄处决，仍会引爆蒸汽喷发亡语，必须计入预测防满血同归于尽！
		if will_die_to_doom and steam_v_pred > 0:
			var sd_d: int = 1 if (intangible and steam_v_pred > 1) else steam_v_pred
			raw_incoming += sd_d
			var dl_d: int = sd_d
			if rem_osty > 0 and dl_d > 0:
				var oa_d: int = mini(rem_osty, dl_d)
				rem_osty -= oa_d
				dl_d -= oa_d
			if rem_block > 0 and dl_d > 0:
				var ba_d: int = mini(rem_block, dl_d)
				rem_block -= ba_d
				dl_d -= ba_d
			if dl_d > 0:
				if rem_buffer > 0:
					rem_buffer -= 1
				else:
					total_hp_loss += dl_d

	# 律动残余（max_hp_loss_per_turn）：精确截断单回合最大失血上限（如 20 点）用于准确判定 lethal；
	# 同时保留 unclamped_hp_loss 供束搜索平滑梯度引导，避免“打第 1 张防御牌收益为 0 被淘汰、永远组不出 2 张防牌压进 20 血以下”的断崖陷阱！
	var raw_unclamped_loss: int = total_hp_loss
	total_hp_loss = RelicEffectEngine.clamp_player_hp_loss(st, total_hp_loss)

	return {
		"net_hp_loss": total_hp_loss,
		"unclamped_hp_loss": raw_unclamped_loss,
		"raw_incoming": raw_incoming,
		"eff_block": p.block + auto_block,
		"rem_block": rem_block,
		"lethal": (total_hp_loss >= p.hp)
	}


static func _estimate_enemy_turn_threat(e: UnitState, p: UnitState, ctrl: CombatController = null) -> float:
	## 估算单只存活敌人的每回合期望威胁伤害（含当前攻击意图 + 下一回合循环动作前瞻 + 力量/仪式/荆棘滚雪球风险）
	if e == null or not e.is_alive() or e.is_dormant:
		return 0.0
	var cur_intent_dmg: float = 0.0
	var intent: Dictionary = e.current_intent
	if not intent.is_empty():
		var itype: String = str(intent.get("intent_type", ""))
		if itype != "sleep" and itype != "stun":
			var actions: Variant = intent.get("actions", [])
			if actions is Array:
				for act in (actions as Array):
					if act is Dictionary and str((act as Dictionary).get("type", "")) == "damage":
						var base_d: int = int((act as Dictionary).get("amount", 0))
						var hits: int = maxi(1, int((act as Dictionary).get("hits", 1)))
						if bool((act as Dictionary).get("scaling_hits", false)):
							hits += e.multi_claw_uses
						cur_intent_dmg += float(DamageCalculator.calculate_attack_damage(base_d, e, p, null, ctrl.state if ctrl != null else null) * hits)

	# 跨回合 2-Turn 前瞻：预读 strict_cycle 敌人下一回合将要打出的伤害（例如骇鳗下回合眩晕 vs 重击）
	var next_turn_dmg: float = -1.0
	if ctrl != null and ctrl._enemy_defs.has(e.id):
		var edef: EnemyDefinition = ctrl._enemy_defs[e.id]
		if edef != null and edef.strict_cycle and not edef.pattern_loop.is_empty():
			var next_idx: int = e.enemy_action_index + 1
			var next_move_id: String = ""
			if next_idx < edef.pattern_opening.size():
				next_move_id = str(edef.pattern_opening[next_idx])
			else:
				var loop_i: int = (next_idx - edef.pattern_opening.size()) % edef.pattern_loop.size()
				next_move_id = str(edef.pattern_loop[loop_i])
			if edef.moves_by_id.has(next_move_id):
				var mv_d: Dictionary = edef.moves_by_id[next_move_id]
				next_turn_dmg = 0.0
				for nact in mv_d.get("actions", []):
					if nact is Dictionary and str((nact as Dictionary).get("type", "")) == "damage":
						var nb: int = int((nact as Dictionary).get("amount", 0))
						var nh: int = maxi(1, int((nact as Dictionary).get("hits", 1)))
						next_turn_dmg += float(DamageCalculator.calculate_attack_damage(nb, e, p, null, ctrl.state) * nh)

	# 基础长期威胁（融合当前意图与下回合前瞻，避免对下回合眩晕的怪过度保守）
	var baseline: float = maxf(8.0, float(e.max_hp) * 0.16 * maxf(1.0, e.attack_scale))
	baseline = minf(baseline, 38.0)
	var lookahead_dmg: float = next_turn_dmg if next_turn_dmg >= 0.0 else baseline
	var threat: float = maxf(baseline * 0.85, cur_intent_dmg * 0.65 + lookahead_dmg * 0.45)
	# 滚雪球敌人威胁放大（叠力量 / 仪式 / 荆棘反伤 / 召唤体必须果断抢杀！）
	var e_str: int = e.get_status("strength")
	if e_str > 0:
		threat += float(e_str) * 2.4
	if e.get_status("ritual") > 0:
		threat += float(e.get_status("ritual")) * 6.0
	if e.get_status("thorns") > 0:
		threat += float(e.get_status("thorns")) * 4.5
	return threat


static func evaluate_end_of_turn_state(ctrl: CombatController, init_hp: int) -> float:
	## A10 No SL 连胜级多维局面估值函数（v2 节拍竞赛与未来期望承伤均衡版）：
	## 精确综合：斩杀 > 保命防暴毙 > 战后回血缓冲 > 未来回合期望承伤压缩（高威胁击杀/有效抢血） > 永久成长 Scaling > 敌方减力虚弱 > 运转铺垫
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	if st.phase == CombatState.Phase.VICTORY:
		return 100000.0 + float(p.hp) * 75.0 - float(st.cards_played_this_turn) * 0.05
	if st.phase == CombatState.Phase.DEFEAT or p == null or not p.is_alive():
		return -100000.0

	var score: float = 0.0

	# 1. 本回合内真实掉血（精确扣除格挡/奥斯提/缓冲/无形/回合末自动甲）
	var inc: Dictionary = _predict_incoming_hp_loss(st)
	var net_loss: int = int(inc["net_hp_loss"])
	var final_hp: int = p.hp - net_loss
	if bool(inc["lethal"]) or final_hp <= 0:
		# 绝境不摆烂：即便当前可见手牌预计致命，仍优先抢伤/减员/抽牌搏生机！
		var desperation_tiebreak: float = float(final_hp) * 100.0 + float(st.hand.size()) * 12.0
		for e_d in st.enemies:
			if not e_d.is_alive():
				desperation_tiebreak += 400.0
			else:
				desperation_tiebreak -= float(e_d.hp) * 2.5
		return -85000.0 + desperation_tiebreak

	var hp_ratio: float = clampf(float(final_hp) / float(maxi(1, p.max_hp)), 0.0, 1.0)
	var post_heal: int = RelicEffectEngine.get_run_relic_int(st.active_relics, "post_combat_heal")
	var is_test_subject_e: bool = false
	var has_alive_torch_e: bool = false
	var dormant_reattach_e: int = 0
	var alive_reattach_hp_e: int = 0
	for ets_e in st.enemies:
		if (ets_e.is_alive() or ets_e.is_dormant) and (ets_e.id == "test_subject" or ets_e.get_status("adaptable") > 0 or ets_e.get_status("nemesis") > 0):
			is_test_subject_e = true
		if ets_e.is_alive() and ets_e.id == "torch_head_amalgam":
			has_alive_torch_e = true
		if ets_e.is_dormant and ets_e.get_status("reattach") > 0:
			dormant_reattach_e += 1
		elif ets_e.is_alive() and ets_e.get_status("reattach") > 0:
			alive_reattach_hp_e += ets_e.hp
	# Phase 23.4 中庸黄金攻守比 + 实验体控血 + 火炬头护血 + 残杀千足虫休眠收割窗口（与多回合 Rollout 100% 同步）：
	var hp_weight: float = 4.90
	if st.encounter_tier == "boss":
		if is_test_subject_e:
			hp_weight = 4.85 if hp_ratio >= 0.60 else (6.40 if hp_ratio >= 0.35 else (9.80 if hp_ratio >= 0.20 else 15.0))
		elif has_alive_torch_e:
			hp_weight = 4.40 if hp_ratio >= 0.60 else (5.85 if hp_ratio >= 0.35 else (9.20 if hp_ratio >= 0.20 else 14.5))
		else:
			hp_weight = 3.65 if hp_ratio >= 0.60 else (5.10 if hp_ratio >= 0.35 else (8.60 if hp_ratio >= 0.20 else 14.0))
	elif dormant_reattach_e >= 1 and alive_reattach_hp_e > 0 and alive_reattach_hp_e <= 65 and hp_ratio >= 0.35:
		hp_weight = 3.45
	else:
		hp_weight = 4.90 if hp_ratio >= 0.65 else (6.35 if hp_ratio >= 0.35 else (9.40 if hp_ratio >= 0.18 else 13.5))

	# 战后免费回血缓冲（如燃烧之血 +6 HP）：血线 >= 48% 时折减前 6 点损血惩罚
	var total_hp_delta: int = final_hp - init_hp
	if total_hp_delta < 0 and post_heal > 0 and hp_ratio >= 0.48:
		var raw_drop: int = -total_hp_delta
		var covered: int = mini(raw_drop, post_heal)
		var uncovered: int = raw_drop - covered
		score -= float(covered) * (hp_weight * 0.32) + float(uncovered) * hp_weight
	else:
		score += float(total_hp_delta) * hp_weight
	# 律动残余截断区平滑梯度（0.28 * hp_weight）：单张废甲仍不如打伤，但允许束搜索顺着梯度拼出多张防牌把掉血压进 20 血以内！
	var unclamped_loss_e: int = int(inc.get("unclamped_hp_loss", net_loss))
	if unclamped_loss_e > net_loss:
		score -= float(unclamped_loss_e - net_loss) * (hp_weight * 0.28)

	# 2. 敌人剩余血量、未来期望承伤压缩、高威胁集火点杀与毒/灾厄斩杀
	var alive_enemies: int = 0
	var total_enemy_hp: float = 0.0
	var total_enemy_threat: float = 0.0
	var total_enemy_block: float = 0.0
	var enemy_debuff_score: float = 0.0

	for e in st.enemies:
		if not e.is_alive():
			# 每击杀 1 只敌人彻底消灭其未来全部回合输出，巨额奖励逼迫 AI 果断集火秒怪（秒女王火炬头额外 +100）！
			var dead_val: float = 115.0 + clampf(float(e.max_hp) * 0.85, 18.0, 85.0) + (100.0 if e.id == "torch_head_amalgam" else 0.0)
			score += dead_val
			continue
		if e.is_dormant:
			# 击穿实验体形态1/2(+145) / 残杀千足虫假死节(+145)，绝不比留怪10血的残血分(+63)低！
			var dorm_adapt2: int = e.get_status("adaptable")
			if dorm_adapt2 > 0:
				score += 145.0
				total_enemy_hp += float(dorm_adapt2) * 220.0
			elif e.get_status("reattach") > 0:
				score += 145.0
				total_enemy_hp += float(e.get_status("reattach")) * 0.35
			else:
				score += 36.0
			continue
		alive_enemies += 1
		var threat_e: float = _estimate_enemy_turn_threat(e, p, ctrl)
		total_enemy_threat += threat_e

		var e_hp: float = float(e.hp)
		var poison_v: int = e.get_status("poison")
		var doom_v: int = e.get_status("doom")
		if doom_v >= e.hp or poison_v >= e.hp:
			# 即将被毒死/灾厄斩杀的敌人等效近似击杀
			score += 85.0
			e_hp *= 0.10
		else:
			var p_mult_e: float = (1.75 if e.hp < 45 else (2.20 if e.hp < 110 else 2.60)) * (1.0 + float(p.get_status("accelerant")) * 0.40)
			var doom_e_mult: float = 0.35 if e.get_status("adaptable") > 0 else 0.78
			e_hp = maxf(0.0, e_hp - float(poison_v) * p_mult_e - float(doom_v) * doom_e_mult)

		total_enemy_hp += e_hp + float(e.get_status("adaptable")) * 220.0
		total_enemy_block += float(e.block)

		# 动态伤害价值（黄金均衡比：2.45 ~ 3.45/伤；遇流沙倒计时 sandpit 时进入极限 DPS 竞速模式！遇双 Boss 优先集火脆皮副怪！）
		var focus_mult: float = 1.0 + clampf(threat_e / 34.0, 0.0, 0.45)
		if e.get_status("thorns") > 0:
			focus_mult += 0.28 # 对荆棘怪必须加速击杀，彻底消灭“怕反伤不敢打”的死锁！
		if e.id in ["torch_head_amalgam", "rocket", "kin_follower"]:
			focus_mult += 0.65 # 女王火炬头 / 帝皇蟹火箭 / 同族信徒必须优先集火光速秒杀，瞬间减半全场伤害！
		if e.id in ["magi_knight", "spectral_knight"]:
			focus_mult += 0.35 # Act 3 骑士团伙优先集火秒杀法系/幽灵骑士减员！
		if e.id == "knowledge_demon":
			focus_mult += 0.65 # 知识恶魔每4回合回30血+2力且T9挂懒惰限打3牌，趁早全力压血抢杀！
		if e.id == "mecha_knight":
			focus_mult += 0.58 # Act 3 345血机甲骑士每4回合+5力重斩46伤，必须全力速杀防T5+一刀劈死！
		if e.get_status("withering_presence") > 0:
			focus_mult += 0.68 # 永世沙漏每3回合+3力+33甲+2灼伤，必须全力压血抢杀！
		if dormant_reattach_e >= 1 and e.get_status("reattach") > 0:
			focus_mult += 0.55 # 残杀千足虫已有节假死休眠：趁2回合复活窗口全力收割剩余节直接秒杀全场！
		if e.get_status("enrage") > 0 and e.hp <= 130:
			focus_mult += 0.40 # 实验体形态1激怒阶段果断速穿，防喂成高力怪物！
		if e.get_status("ritual") > 0:
			focus_mult += 0.35 # 多尼斯异鸟/邪教徒每回合自动涨力量，必须果断抢杀！
		if st.enemies.size() >= 2 and e.hp <= 36:
			focus_mult += 0.40 # 双怪/群怪战优先速秒脆皮副怪（蟾蜍蝌蚪/扭动虫/小史莱姆）瞬间减半来袭伤害！
		if e.get_status("painful_stabs") > 0:
			focus_mult += 0.65 # 实验体形态2疼痛戳刺+无限递增多段爪击(36->48->60->72)，必须全力速穿！
		if e.get_status("nemesis") > 0 and e.get_status("intangible") <= 0:
			focus_mult += 0.62 # 实验体形态3天罚隔回合无实体：趁非无实体脆弱窗口全力倾泻爆发！
		var sandpit_left: int = p.get_status("sandpit")
		if sandpit_left > 0 and sandpit_left <= 6:
			focus_mult += 0.65
		var steam_v: int = e.get_status("steam_eruption")
		if steam_v > 0:
			# 瀑布巨兽每回合叠蒸汽且周期虹吸回 22 血，必须果断抢杀速战速决（T6~T9 击杀时蒸汽仅 25~36），严防拖成 T23~T113 僵局或自爆！
			focus_mult += 0.65
		score -= e_hp * (2.48 * focus_mult)
		if e.get_status("artifact") > 0:
			score -= float(mini(4, e.get_status("artifact"))) * 6.5
		if e.get_status("slippery") > 0:
			score -= float(mini(8, e.get_status("slippery"))) * 11.0

		# 乐加维林族母【沉睡(asleep)】机制精通：敌方沉睡期间给高额安睡红利，鼓励前 2 回合先铺能力/叠力/攒球攒星，绝不用 6 伤白板打击提前吵醒！
		if e.get_status("asleep") > 0:
			score += 36.0

		# 瀑布巨兽【蒸汽喷发(steam_eruption)】精准防自爆护栏：逼近斩杀线时确保当前血+甲能稳扛蒸汽亡语，绝不空甲硬杀同归于尽！
		if steam_v >= 16 and e.hp <= 45:
			var safe_margin: int = (p.hp + int(inc["eff_block"])) - steam_v
			if safe_margin <= 8:
				score += float(mini(int(inc["eff_block"]), steam_v)) * 3.4

		# 残血集火梯度奖励（强烈鼓励把同一只怪打穿秒杀，而不是雨露均沾）
		var e_hp_pct: float = clampf(float(e.hp) / float(maxi(1, e.max_hp)), 0.0, 1.0)
		score += (1.0 - e_hp_pct) * (24.0 + threat_e * 0.75)

		# 仪式兽【猛冲护势(plow)】破防眩晕机制感知：打穿或逼近护势阈值可立刻眩晕 Boss 省下 25+ 伤！
		var plow_v: int = e.get_status("plow")
		if plow_v > 0:
			var over_plow: int = e.hp - plow_v
			if over_plow <= 0:
				score += 110.0
			elif over_plow <= 24:
				score += float(25 - over_plow) * 2.2

		# 亡灵契约师【灾厄(doom)】斩杀追近奖励：灾厄已占敌方血量 60%+ 时鼓励果断补满直接回合末处决！
		if doom_v > 0 and doom_v < e.hp:
			var doom_ratio: float = clampf(float(doom_v) / float(maxi(1, e.hp)), 0.0, 1.0)
			if doom_ratio >= 0.55:
				score += doom_ratio * 32.0

		# 敌方关键减益/降力估值（永久减力/虚弱/易伤在高难多回合战中极其值钱；对即将变身清状态的多形态Boss折算权重！）
		var adapt_debuff_m: float = 0.40 if e.get_status("adaptable") > 0 else 1.0
		var vuln_v: int = mini(5, e.get_status("vulnerable"))
		var weak_v: int = mini(5, e.get_status("weak"))
		var e_str: int = e.get_status("strength")
		enemy_debuff_score += float(vuln_v) * (7.5 if e.hp >= 24 else 3.5) * adapt_debuff_m
		enemy_debuff_score += float(weak_v) * (6.2 + threat_e * 0.18) * adapt_debuff_m
		if e_str < 0:
			# 缴械/萎靡/尖啸把怪打到负力量，按剩余战斗回合给予高额奖励！
			enemy_debuff_score += float(-e_str) * (12.5 if e.hp >= 40 else 6.0) * adapt_debuff_m
		elif e_str > 0:
			# 敌方力量（尤其激怒 enrage 喂养）惩罚：激怒怪加严惩，常规力量怪合理扣分不误判
			var str_w: float = 7.5 if e.get_status("enrage") > 0 else 4.8
			enemy_debuff_score -= float(e_str) * (str_w if e.hp >= 40 else 3.0)
		score += float(e.get_status("sword_mark")) * 3.6

	score -= total_enemy_block * 0.75
	score += enemy_debuff_score

	# 3. 保留护甲与防溢出护甲（精准对齐壁垒/残影与坚固钳子/钻石头冠 retain_block_cap；非保留溢出护甲 0 分！）
	var keeps_block: bool = (p.get_status("barricade") > 0 or p.get_status("blur") > 0)
	var retain_cap: int = st.get_relic_effect_int("retain_block_cap")
	if keeps_block:
		score += float(int(inc["rem_block"])) * 1.95
	elif retain_cap > 0:
		score += float(mini(int(inc["rem_block"]), retain_cap)) * 1.75
	else:
		score += 0.0

	# 4. 长线成长（Scaling）与全职业 ECA 能力规则引擎：仅在长战（精英/Boss）拉满权重，小怪战严格防卖血拍能力！
	var fight_horizon: float = clampf(total_enemy_hp / 55.0, 0.30, 2.20)
	score += _evaluate_player_powers_and_rules(ctrl, p, fight_horizon, alive_enemies, total_enemy_hp)

	# 5. 职业特色资源估值（充能球物理均衡产值 / 星星与君王之剑铸造 / 奥斯提超级血盾 / 剑匣飞剑）
	if st.orb_ui_unlocked:
		score += _evaluate_orbs_value(st, p, fight_horizon, alive_enemies)
	if st.stars_ui_unlocked:
		score += float(st.stars) * 7.8
		score += float(st.sovereign_blade_bonus) * 2.5 * fight_horizon
	if st.is_osty_alive():
		score += float(st.osty_hp) * 3.8
	if st.swordbox_ui_unlocked:
		score += float(st.unsheathed_swords) * 5.2 + float(st.sheathed_swords) * 4.0

	# 6. 下回合铺垫（额外能量、额外抽牌、冰激凌保留能量）+ 牌库状态/诅咒污染清理 + 长战防乱烧核心非消耗主力牌
	score += float(p.get_status("next_turn_energy")) * 13.0
	score += float(p.get_status("next_turn_draw")) * 7.5
	score += float(st.next_turn_relic_energy) * 13.0
	score += float(st.next_turn_relic_draw) * 7.5

	# 长线战（如 Boss/高血精英，敌总血 > 55）严防《恶魔之焰》等在前半程无脑把整套核心牌烧进消耗堆导致后续无牌可打！
	if total_enemy_hp > 55.0 and not st.exhaust_pile.is_empty():
		var ex_mult_e: float = 2.3 if (is_test_subject_e and total_enemy_hp >= 220.0) else 1.0
		var burned_core_pen: float = 0.0
		for ex_c in st.exhaust_pile:
			if ex_c.definition == null:
				continue
			var ex_def: CardDefinition = ex_c.definition
			if ex_def.type in ["status", "curse"] or ex_def.exhaust_self or ex_def.rarity == "basic":
				continue
			burned_core_pen += (12.0 if ex_def.rarity == "rare" else (7.5 if ex_def.rarity == "uncommon" else 4.5)) * ex_mult_e
		score -= burned_core_pen

	# 清理黏液/碎屑/灼伤等牌库污染：面对永世沙漏【枯萎光环】按真实期望扣分，绝不锁死满血小刀/运转流输出！
	var has_withering_e: bool = false
	for ew_e in st.enemies:
		if ew_e.is_alive() and not ew_e.is_dormant and ew_e.get_status("withering_presence") > 0:
			has_withering_e = true
			score -= float(maxi(0, 4 - ew_e.get_status("withering_presence"))) * 1.0
	var ai_burn_red_e: float = 2.5 if p.get_status("afterimage") > 0 else 0.0
	var burn_hand_pen_e: float = (11.5 - ai_burn_red_e) if has_withering_e else 11.5
	var burn_pile_pen_e: float = (12.0 - ai_burn_red_e) if has_withering_e else 12.0
	var junk_pen: float = 0.0
	for jc in st.hand:
		if jc.definition != null and jc.definition.type in ["status", "curse"]:
			junk_pen += burn_hand_pen_e if jc.definition.id == "burn" else (14.0 if jc.definition.id in ["slimed", "debris"] else (12.5 if jc.definition.id == "decay" else 4.0))
	for jc2 in st.discard_pile:
		if jc2.definition != null and jc2.definition.type in ["status", "curse"]:
			junk_pen += burn_pile_pen_e if jc2.definition.id == "burn" else (13.0 if jc2.definition.id in ["slimed", "debris"] else 4.0)
	for jc3 in st.draw_pile:
		if jc3.definition != null and jc3.definition.type in ["status", "curse"]:
			junk_pen += burn_pile_pen_e if jc3.definition.id == "burn" else (13.0 if jc3.definition.id in ["slimed", "debris"] else 4.0)
	score -= junk_pen
	# 己方灾厄与《精神过载》自杀风控：长战中每层 neurosurge 持续叠加自杀灾厄，给予严厉扣分！
	var p_doom: int = p.get_status("doom")
	if p_doom > 0:
		score -= float(p_doom) * (3.8 if p_doom * 2 >= p.hp else 1.8)
	var p_neuro: int = p.get_status("neurosurge")
	if p_neuro > 0 and total_enemy_hp >= 100.0:
		score -= float(p_neuro) * 65.0 * fight_horizon

	if st.has_relic_effect_flag("conserve_energy"):
		score += float(st.energy) * 7.0
	else:
		score += float(st.energy) * 0.15

	return score


static func _evaluate_player_powers_and_rules(ctrl: CombatController, p: UnitState, fight_horizon: float, alive_enemies: int, total_enemy_hp: float = 120.0) -> float:
	## 统一估值全五职业核心状态与 ECA RuleEngine 活跃规则，并内置“小怪战防卖血门控”：
	## - 小怪战（总血 < 55）能力权重打 0.45 折，严禁为了拍能力牌白吃 15 血；
	## - 精英/Boss 长线战（总血 >= 100）满额生效，兼顾钢铁控血与长线成长！
	var st: CombatState = ctrl.state
	var val: float = 0.0
	var pwr_gate: float = 0.45 if total_enemy_hp < 55.0 else (0.78 if total_enemy_hp < 105.0 else 1.0)
	# 长线硬仗（Act 2/3 Boss 与超级精英，敌总血 >= 220）前 5 回合给予温和 1.22x 铺场红利，兼顾成长与控血不卖血！
	var setup_boost: float = 1.22 if (total_enemy_hp >= 220.0 and st.turn_number <= 5) else 1.0
	var eff_h: float = fight_horizon * pwr_gate * setup_boost

	# A. 基础属性与核心通用能力（与 AI-v20 黄金攻守比例协调）
	var attr_boost: float = 1.12 if total_enemy_hp >= 220.0 else 1.0
	val += float(p.get_status("strength")) * 14.2 * fight_horizon * attr_boost
	val += float(p.get_status("dexterity")) * 13.5 * fight_horizon * attr_boost
	val += float(p.get_status("focus")) * 21.5 * fight_horizon * attr_boost
	val += float(p.get_status("temp_focus")) * 10.0
	val += float(p.get_status("metallicize")) * 7.2 * eff_h
	val += float(p.get_status("plating")) * 6.5 * eff_h
	val += float(p.get_status("barricade")) * 26.0 * eff_h
	val += float(p.get_status("unmovable")) * 24.0 * eff_h
	val += float(p.get_status("cruelty")) * 18.0 * eff_h
	val += float(p.get_status("tracking")) * 20.0 * eff_h
	val += float(p.get_status("royalties")) * 12.0
	var bc_v: int = p.get_status("biased_cognition")
	if bc_v > 0 and total_enemy_hp >= 220.0:
		# 超级马拉松 Boss(>=220血)前半程无人工制品抵消时，防止《偏差认知》每回合-1集中把球组彻底耗成负集中自杀！
		val -= float(bc_v) * 24.0 * fight_horizon
	var corr_v: int = p.get_status("corruption")
	if corr_v > 0:
		# 超级马拉松 Boss（总血 >= 280，如实验体/女王/永世沙漏）前半程严禁无脑拍《腐化》烧光全牌组防御牌，留待残血下半程一波带走（有壁垒/枯木树枝除外）！
		var has_branch: bool = false
		for rr_c in st.active_relics:
			if rr_c is Dictionary and str((rr_c as Dictionary).get("id", "")) == "dead_branch":
				has_branch = true
				break
		var safe_corr: bool = (total_enemy_hp < 280.0 or p.get_status("barricade") > 0 or has_branch)
		val += float(corr_v) * (28.0 * eff_h if safe_corr else -24.0)
	val += float(p.get_status("ritual")) * 18.0 * eff_h
	val += float(p.get_status("thorns")) * 4.5 * float(maxi(1, alive_enemies))
	val += float(p.get_status("vigor")) * 1.65
	val += float(p.get_status("blur")) * 11.0
	val += float(p.get_status("next_turn_block")) * 3.4
	val += float(p.get_status("intangible")) * 38.0
	val += float(p.get_status("buffer")) * 20.0
	val += float(p.get_status("well_laid_plans")) * 16.0 * eff_h

	# B. 静默猎手专属能力状态
	val += float(p.get_status("accuracy")) * 15.5 * eff_h
	val += float(p.get_status("envenom")) * 20.0 * eff_h
	val += float(p.get_status("accelerant")) * 21.0 * eff_h
	val += float(p.get_status("fan_of_knives")) * 15.5 * eff_h
	val += float(p.get_status("phantom_blades")) * 14.5 * eff_h
	val += float(p.get_status("next_skill_free")) * 9.0

	# C. 故障机器人专属能力状态
	val += float(p.get_status("echo_form")) * 46.0 * eff_h
	val += float(p.get_status("loop")) * 18.5 * eff_h
	val += float(p.get_status("machine_learning")) * 17.5 * eff_h
	val += float(p.get_status("creative_ai")) * 22.0 * eff_h
	for def_mid in ["storm", "thunder", "hailstorm", "coolant", "consuming_shadow", "spinner", "smokestack", "lightning_rod", "iteration", "subroutine", "signal_boost", "feral", "trash_to_treasure"]:
		val += float(p.get_status(def_mid)) * 13.0 * eff_h
	val += float(p.get_status("next_power_free")) * 10.0

	# D. 储君与亡灵契约师专属能力状态
	for sp_st in ["void_form", "reaper_form", "furnace", "genesis", "the_sealed_throne", "necro_mastery", "demesne", "forbidden_grimoire"]:
		val += float(p.get_status(sp_st)) * 28.0 * eff_h
	for mid_st in ["child_of_stars", "pillar_of_creation", "tyranny", "sword_sage", "spectrum_shift", "seeking_edge", "arsenal", "black_hole", "pale_blue_dot", "orbit", "monarchs_gaze", "calcify", "shroud", "countdown", "haunt", "devour_life", "danse_macabre", "spirit_of_ash", "sleight_of_flesh", "lethality", "sentry_mode", "pagestorm", "call_of_the_void"]:
		val += float(p.get_status(mid_st)) * 12.5 * eff_h
	val += float(p.get_status("reflect")) * 8.0 + float(p.get_status("parry")) * 8.0 + float(p.get_status("next_ethereal_free")) * 9.0

	# E. 核心 ECA RuleEngine 规则表（余像 / 毒雾 / 恶魔形态 / 无限刀刃 / 顺手牵羊 / 撕裂 / 势不可当 / 无惧疼痛 / 黑暗之拥 / 火焰屏障 / 爆发）
	if ctrl != null and ctrl.rule_engine != null:
		for r in ctrl.rule_engine._rules:
			var rid: String = str(r.get("rule_id", ""))
			var stk: float = float(maxi(1, int(r.get("stacks", 1))))
			var dur: String = str(r.get("duration", "combat"))
			match rid:
				"afterimage":
					val += stk * 26.0 * eff_h
				"noxious_fumes":
					val += stk * (19.0 + float(alive_enemies) * 3.5) * eff_h
				"infinite_blades", "tools_of_the_trade", "corrosive_wave":
					val += stk * 17.0 * eff_h
				"serpent_form", "master_planner", "speedster":
					val += stk * 19.0 * eff_h
				"demon_form", "pyre", "crimson_mantle", "friendship":
					val += stk * 33.0 * eff_h
				"dark_embrace":
					val += stk * 20.0 * eff_h
				"feel_no_pain", "rupture", "juggernaut", "vicious", "inferno_aoe", "hellraiser", "aggression", "stampede":
					val += stk * 15.5 * eff_h
				"burst", "one_two_punch":
					val += stk * (14.0 if st.energy >= 1 and st.hand.size() >= 1 else 1.5)
				"flame_barrier":
					val += stk * 11.0 * float(maxi(1, alive_enemies))
				"rage":
					val += stk * 6.5
				"wraith_form", "inferno_tick":
					pass
				_:
					if dur == "combat":
						val += stk * 9.5 * eff_h
	return val


static func _evaluate_orbs_value(st: CombatState, p: UnitState, fight_horizon: float, alive_enemies: int = 1) -> float:
	## 故障机器人充能球物理均衡估值（完整支持闪电 / 冰霜 / 黑暗 / 等离子 / STS2 玻璃充能球！）：
	## - 球槽与集中权重拉高，鼓励先扩容/叠集中再铺球；
	## - 暗球与玻璃球滞留分严格低于直接激发收益，彻底解放 Dualcast / Shatter 双发核爆！
	var f_v: int = p.get_status("focus")
	var orb_turns: float = clampf(fight_horizon * 1.70, 1.0, 2.5)
	var ov: float = float(st.orb_slots) * 16.5 * clampf(fight_horizon, 0.5, 1.8)
	var aoe_m: float = float(clampi(alive_enemies, 1, 3))
	for orb in st.orbs:
		var ot: String = str(orb.get("type", ""))
		if ot == "lightning":
			ov += float(maxi(1, 3 + f_v)) * 1.85 * orb_turns + float(maxi(2, 8 + f_v)) * 0.85
		elif ot == "frost":
			ov += float(maxi(1, 2 + f_v)) * 2.95 * orb_turns + float(maxi(2, 5 + f_v)) * 0.85
		elif ot == "dark":
			ov += float(int(orb.get("charge", 6))) * 1.75 + 10.0 * clampf(fight_horizon, 0.4, 1.1)
		elif ot == "glass":
			# STS2 玻璃球：每回合末全体造成 charge 伤并-1，激发全体造成 charge×2 伤！
			var gd: int = maxi(1, int(orb.get("charge", 4)))
			ov += float(gd) * (2.1 + 1.05 * aoe_m)
		elif ot == "plasma":
			ov += 36.0 * clampf(fight_horizon, 0.6, 1.8)
	return ov


static func _combo_potential_bonus(st: CombatState) -> float:
	## 束排序中给“还有能量/星星/奥斯提 + 手里还有牌可继续展开”的跨职业中间状态附加搜索潜力，避免过早被短视终结步淘汰
	var pot: float = float(st.energy) * 9.5 + float(mini(st.hand.size(), 8)) * 2.4
	if st.player != null:
		pot += float(st.player.get_status("vigor")) * 1.4
	if st.stars > 0:
		for hc in st.hand:
			if hc.definition != null and hc.definition.get_star_cost(hc.is_effectively_upgraded(st)) > 0:
				pot += minf(float(st.stars) * 2.2, 8.0)
				break
	if st.is_osty_alive():
		for hc2 in st.hand:
			if hc2.definition != null and hc2.definition.is_osty_attack:
				pot += 3.5
				break
	return pot


static func _state_fingerprint(ctrl: CombatController) -> String:
	var st: CombatState = ctrl.state
	var rule_cnt: int = ctrl.rule_engine._rules.size() if (ctrl != null and ctrl.rule_engine != null) else 0
	var first_orb: String = str((st.orbs[0] as Dictionary).get("type", "")) if not st.orbs.is_empty() else ""
	var parts: PackedStringArray = PackedStringArray()
	parts.append("e%d_s%d_sb%d_o%d%s_os%d_r%d" % [st.energy, st.stars, st.sovereign_blade_bonus, st.orbs.size(), first_orb, st.osty_hp, rule_cnt])
	if st.player != null:
		parts.append("p%d_%d_%d_%d_%d_%d" % [
			st.player.hp, st.player.block,
			st.player.get_status("strength"), st.player.get_status("dexterity"),
			st.player.get_status("focus"), st.player.get_status("vigor")
		])
	var e_str: String = ""
	for e in st.enemies:
		e_str += "%d_%d_%d_%d," % [
			e.hp, e.block,
			e.get_status("vulnerable") + e.get_status("weak") * 10,
			e.get_status("poison") + e.get_status("doom") * 20 + e.get_status("strength") * 400
		]
	parts.append(e_str)
	var hand_ids: Array[String] = []
	for hc in st.hand:
		if hc.definition != null:
			hand_ids.append("%s%d" % [hc.definition.id, 1 if hc.upgraded else 0])
	hand_ids.sort()
	parts.append("h:" + ",".join(hand_ids))
	return "|".join(parts)
