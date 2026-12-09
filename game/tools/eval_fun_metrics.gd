extends SceneTree

## 10 维「好玩度数值评估器（Fun-O-Meter）」Godot 4.3 无头真战评测引擎（支持 16 核并发分片）：
## 严格以科学对照实验度量：
##   实验 A（构筑相变 & 战术纵深 & 考题正交）：随机卡组 vs 协同构筑卡组，贪心 AI vs 前瞻战术 AI，实打 4 道正交高压考题；
##   实验 B（灰姑娘反转 & 万金油 & 跨轴桥接）：探针卡组插入单卡边际增益方差 + 通关卡组跨标签强联动；
##   实验 C（罗马大道有效路径数）：从通关卡组真实战斗日志提取 8 维物理破局签名向量（直伤/多段/毒触发/常甲/被动甲/虚弱/抽牌/产费）；
##   实验 D（全三幕动态心流压测）：Act1->Act2->Act3 完整爬塔（正常线 vs 冻结 Act1 线 vs Ban Top-15% 次优解线），测勉强过关心流率、反固化曲线与次优解拼凑韧性！
##
## 运行方式：
##   godot --headless --path game -s res://tools/eval_fun_metrics.gd -- --pool=mode1 --runs=80 --seed=202601 --out=/tmp/fun_shard_0.json

const MAX_TURNS: int = 24
const MAX_PLAYS_PER_TURN: int = 35
const PLAYER_START_HP: int = 80

const ORTHO_BENCHMARKS: Array[Dictionary] = [
	{"id": "q1_swarm", "name": "Act1群怪·劫掠者三人组", "enemies": ["assassin_ruby_raider", "axe_ruby_raider", "crossbow_ruby_raider"]},
	{"id": "q2_boss1", "name": "Act1首领·仪式兽", "enemies": ["ceremonial_beast"]},
	{"id": "q3_elite2", "name": "Act2精英·残杀千足虫", "enemies": ["decimillipede_front", "decimillipede_middle", "decimillipede_back"]},
	{"id": "q4_boss3", "name": "Act3终极首领·永世沙漏", "enemies": ["aeonglass"]}
]

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _relic_db: RelicDatabase = null
var _synergy_svc: CardSynergyService = null

var _pool_mode: String = "mode1" # "mode1" (STS2五职业) | "mode2" (模式二原创牌)
var _allowed_pools: Array[String] = []
var _pool_defs: Array[CardDefinition] = []
var _pool_ids: Array[String] = []
var _tag_to_cards: Dictionary = {} # tag -> Array[String]


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var num_runs: int = 60
	var seed_base: int = 20261209
	var out_path: String = "/tmp/fun_shard_0.json"

	for a in args:
		if a.begins_with("--pool="):
			_pool_mode = a.substr(7).strip_edges().to_lower()
		elif a.begins_with("--runs="):
			num_runs = maxi(10, int(a.substr(7)))
		elif a.begins_with("--seed="):
			seed_base = int(a.substr(7))
		elif a.begins_with("--out="):
			out_path = a.substr(6)

	var t0: int = Time.get_ticks_msec()
	_card_db = CardDatabase.new()
	if not _card_db.load_default_data():
		printerr("[fun_eval] CardDatabase 加载失败")
		quit(1)
		return
	_enemy_db = EnemyDatabase.new()
	if not _enemy_db.load_default_data():
		printerr("[fun_eval] EnemyDatabase 加载失败")
		quit(1)
		return
	_relic_db = RelicDatabase.new()
	_relic_db.load_default_data()

	_synergy_svc = CardSynergyService.new()
	if _pool_mode == "mode2":
		_allowed_pools = CardSynergyService.MODE2_ALLOWED_POOLS.duplicate()
		_synergy_svc.load_from_file(CardSynergyService.MODE2_CLUSTER_PATH)
	else:
		_allowed_pools = CardSynergyService.STANDARD_ALLOWED_POOLS.duplicate()
		_synergy_svc.load_from_file()

	_init_pool()
	# 若协同矩阵未覆盖当前最新卡池（如全新 500 卡首轮 R1 体检尚未生成矩阵），自动置空走纯启发式构筑，避免旧矩阵干扰！
	if _synergy_svc != null and _synergy_svc.is_loaded() and not _pool_ids.is_empty():
		var covered: int = 0
		for pid in _pool_ids:
			if not _synergy_svc.get_card_entry(pid).is_empty():
				covered += 1
		if covered < int(float(_pool_ids.size()) * 0.8):
			_synergy_svc = null
	var report: Dictionary = _run_all_experiments(num_runs, seed_base)
	report["elapsed_ms"] = Time.get_ticks_msec() - t0
	report["pool_mode"] = _pool_mode
	report["pool_size"] = _pool_ids.size()

	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f == null:
		printerr("[fun_eval] 无法写入输出文件: %s" % out_path)
		quit(1)
		return
	f.store_string(JSON.stringify(report))
	f.close()
	print("[fun_eval] 完成 pool=%s runs=%d 耗时=%dms -> %s" % [_pool_mode, num_runs, int(report["elapsed_ms"]), out_path])
	quit(0)


func _init_pool() -> void:
	for def in _card_db.get_all_cards():
		if not CardSynergyService.is_eligible_offer_card(def, _allowed_pools):
			continue
		_pool_defs.append(def)
		_pool_ids.append(def.id)
		for tg in def.mechanic_tags:
			if tg == "common":
				continue
			if not _tag_to_cards.has(tg):
				_tag_to_cards[tg] = []
			(_tag_to_cards[tg] as Array).append(def.id)


## ==================== 四大科学实验主控 ====================

func _run_all_experiments(num_runs: int, seed_base: int) -> Dictionary:
	var rng := SeededRNG.new(seed_base)
	var ctrl := CombatController.new(_card_db, _enemy_db)

	# --- 实验 A & C 累加器 ---
	var rand_wins: int = 0
	var rand_total: int = 0
	var draft_smart_wins: int = 0
	var draft_greedy_wins: int = 0
	var draft_rand_order_wins: int = 0
	var draft_smart_score_sum: float = 0.0
	var draft_rand_order_score_sum: float = 0.0
	var draft_total: int = 0
	var burst_ratios: Array[float] = []
	var ortho_rows: Array[Array] = []       # 每套构筑卡组在 4 道正交考题上的得分 [s1, s2, s3, s4]
	var winning_signatures: Array[Array] = [] # 通关卡组 8 维物理破局签名
	var winning_decks_cards: Array[Array] = [] # 通关卡组去重基础 ID 列表（用于跨轴桥接、覆盖率、白卡多栖度）

	# --- 实验 A：随机抓 vs 协同构筑抓 × (贪心AI vs 前瞻AI) ---
	var exp_a_decks: int = num_runs
	var probe_decks: Array[Array] = []
	for di in range(exp_a_decks):
		var rand_deck: Array[String] = _build_random_deck(rng, 10)
		var draft_deck: Array[String] = _build_drafted_deck(rng, 12, false)
		if probe_decks.size() < 24:
			probe_decks.append(draft_deck.duplicate())

		var q_scores: Array[float] = []
		var deck_wins_smart: int = 0
		var agg_sig: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

		for bi in range(ORTHO_BENCHMARKS.size()):
			var b: Dictionary = ORTHO_BENCHMARKS[bi]
			var eids: Array[String] = []
			for e in b["enemies"]:
				eids.append(str(e))
			var bseed: int = seed_base + di * 997 + bi * 131 + 17

			# 1) 随机卡组 + 聪明 AI
			var r_res: Dictionary = _fight_battle(ctrl, rand_deck, eids, bseed, "smart", PLAYER_START_HP, PLAYER_START_HP, [], "elite")
			rand_total += 1
			if bool(r_res["won"]):
				rand_wins += 1

			# 2) 构筑卡组 + 聪明 AI
			var ds_res: Dictionary = _fight_battle(ctrl, draft_deck, eids, bseed, "smart", PLAYER_START_HP, PLAYER_START_HP, [], "elite")
			draft_total += 1
			draft_smart_score_sum += float(ds_res["score"])
			if bool(ds_res["won"]):
				draft_smart_wins += 1
				deck_wins_smart += 1
			q_scores.append(float(ds_res["score"]))
			var b_ratio: float = float(ds_res["burst_ratio"])
			if b_ratio > 0.01:
				burst_ratios.append(b_ratio)
			var sig: Array = ds_res["sig"]
			for si in range(8):
				agg_sig[si] += float(sig[si])

			# 3) 构筑卡组 + 贪心 AI（同一批种子对比操作纵深！）
			var dg_res: Dictionary = _fight_battle(ctrl, draft_deck, eids, bseed, "greedy", PLAYER_START_HP, PLAYER_START_HP, [], "elite")
			if bool(dg_res["won"]):
				draft_greedy_wins += 1

			# 4) 构筑卡组 + 随机乱序出牌（同一批种子测纯「出牌顺序敏感度」！）
			var dro_res: Dictionary = _fight_battle(ctrl, draft_deck, eids, bseed, "rand_order", PLAYER_START_HP, PLAYER_START_HP, [], "elite")
			draft_rand_order_score_sum += float(dro_res["score"])
			if bool(dro_res["won"]):
				draft_rand_order_wins += 1

		ortho_rows.append(q_scores)
		if deck_wins_smart >= 3:
			winning_signatures.append(agg_sig)
			winning_decks_cards.append(_extract_non_basic_unique(draft_deck))

	# --- 实验 B：灰姑娘反转 & 万金油单卡边际增益探针 ---
	# 对卡池每张牌，在若干差异化探针卡组中测“插入该卡后打仪式兽+千足虫的边际分差”
	var card_deltas: Dictionary = {} # card_id -> Array[float]
	var probe_base_scores: Array[float] = []
	var probe_eids_1: Array[String] = ["ceremonial_beast"]
	var probe_eids_2: Array[String] = ["decimillipede_front", "decimillipede_middle", "decimillipede_back"]
	var active_probes: int = mini(14, probe_decks.size())
	for pi in range(active_probes):
		var pd: Array[String] = probe_decks[pi]
		var ps1: float = float(_fight_battle(ctrl, pd, probe_eids_1, seed_base + 50000 + pi * 37, "smart", PLAYER_START_HP, PLAYER_START_HP, [], "boss")["score"])
		var ps2: float = float(_fight_battle(ctrl, pd, probe_eids_2, seed_base + 60000 + pi * 37, "smart", PLAYER_START_HP, PLAYER_START_HP, [], "elite")["score"])
		probe_base_scores.append((ps1 + ps2) * 0.5)

	# 每个 worker 负责全卡池的一个均匀切片或随机抽样（16 核合并后每张卡都有几十个跨卡组边际样本！）
	var sample_cards_per_worker: int = mini(_pool_ids.size(), maxi(40, int(_pool_ids.size() / 4) + 12))
	var shuffled_cids: Array[String] = _pool_ids.duplicate()
	rng.shuffle_array(shuffled_cids)
	var sampled_ids: Array[String] = []
	for ci in range(sample_cards_per_worker):
		var cid: String = shuffled_cids[ci]
		sampled_ids.append(cid)
		var deltas: Array[float] = []
		for pi in range(active_probes):
			var test_d: Array[String] = probe_decks[pi].duplicate()
			test_d.append(cid + "+")
			var ts1: float = float(_fight_battle(ctrl, test_d, probe_eids_1, seed_base + 50000 + pi * 37, "smart", PLAYER_START_HP, PLAYER_START_HP, [], "boss")["score"])
			var ts2: float = float(_fight_battle(ctrl, test_d, probe_eids_2, seed_base + 60000 + pi * 37, "smart", PLAYER_START_HP, PLAYER_START_HP, [], "elite")["score"])
			deltas.append(((ts1 + ts2) * 0.5) - probe_base_scores[pi])
		card_deltas[cid] = deltas

	# --- 实验 B2：成对「1+1 > 3」超线性化学反应探针（测规则碰撞而非单卡数值叠加！） ---
	var pair_probes: Array[Dictionary] = []
	var pair_probe_n: int = mini(6, active_probes)
	var candidate_pairs: Array[Array] = []
	# 优先挑选跨类型（能力+技/攻、技+攻）且至少 1 张含标签或规则引擎的牌对，兼顾同标签与跨标签碰撞
	var sc_len: int = sampled_ids.size()
	var tries: int = 0
	var seen_p: Dictionary = {}
	while candidate_pairs.size() < 40 and tries < 600 and sc_len >= 2:
		tries += 1
		var ia: int = rng.randi_range(0, sc_len - 1)
		var ib: int = rng.randi_range(0, sc_len - 1)
		if ia == ib:
			continue
		var ca: String = sampled_ids[ia]
		var cb: String = sampled_ids[ib]
		var pk: String = (ca + "|" + cb) if ca < cb else (cb + "|" + ca)
		if seen_p.has(pk):
			continue
		var da_def: CardDefinition = _card_db.get_card(ca)
		var db_def: CardDefinition = _card_db.get_card(cb)
		if da_def == null or db_def == null:
			continue
		# 70% 挑有至少 1 个共享机制标签的潜在组合，30% 挑完全跨标签意外碰撞
		var share_tag: bool = false
		for tg in da_def.mechanic_tags:
			if tg != "common" and db_def.mechanic_tags.has(tg):
				share_tag = true
				break
		if candidate_pairs.size() < 28 and not share_tag:
			continue
		if candidate_pairs.size() >= 28 and share_tag:
			continue
		seen_p[pk] = true
		candidate_pairs.append([ca, cb])
	for pr in candidate_pairs:
		var ca: String = str(pr[0])
		var cb: String = str(pr[1])
		var arr_a: Array = card_deltas.get(ca, [])
		var arr_b: Array = card_deltas.get(cb, [])
		if arr_a.size() < pair_probe_n or arr_b.size() < pair_probe_n:
			continue
		var sum_da: float = 0.0
		var sum_db: float = 0.0
		var sum_dab: float = 0.0
		var max_super: float = -999.0
		for pi in range(pair_probe_n):
			var test_ab: Array[String] = probe_decks[pi].duplicate()
			test_ab.append(ca + "+")
			test_ab.append(cb + "+")
			var ts1: float = float(_fight_battle(ctrl, test_ab, probe_eids_1, seed_base + 50000 + pi * 37, "smart", PLAYER_START_HP, PLAYER_START_HP, [], "boss")["score"])
			var ts2: float = float(_fight_battle(ctrl, test_ab, probe_eids_2, seed_base + 60000 + pi * 37, "smart", PLAYER_START_HP, PLAYER_START_HP, [], "elite")["score"])
			var dab: float = ((ts1 + ts2) * 0.5) - probe_base_scores[pi]
			var da_v: float = float(arr_a[pi])
			var db_v: float = float(arr_b[pi])
			sum_da += da_v
			sum_db += db_v
			sum_dab += dab
			var sup: float = dab - (da_v + db_v)
			if sup > max_super:
				max_super = sup
		var inv_n: float = 1.0 / float(maxi(1, pair_probe_n))
		var avg_da: float = sum_da * inv_n
		var avg_db: float = sum_db * inv_n
		var avg_dab: float = sum_dab * inv_n
		pair_probes.append({
			"a": ca,
			"b": cb,
			"da": snappedf(avg_da, 0.01),
			"db": snappedf(avg_db, 0.01),
			"dab": snappedf(avg_dab, 0.01),
			"super_add": snappedf(avg_dab - (avg_da + avg_db), 0.01),
			"max_super": snappedf(max_super, 0.01)
		})

	# --- 实验 D：全三幕动态爬塔心流压测（主时间线 vs 冻结 Act1 vs 禁 Top-15% 次优解） ---
	var campaign_runs: int = maxi(12, int(num_runs / 2))
	var normal_clears: int = 0
	var frozen_clears: int = 0
	var subopt_clears: int = 0
	var act1_pick_rates: Array[float] = []
	var act2_pick_rates: Array[float] = []
	var act3_pick_rates: Array[float] = []
	var clutch_battles: int = 0
	var total_win_battles: int = 0
	var hp_loss_pct_normal: Array[float] = []
	var hp_loss_pct_elite: Array[float] = []
	var boss_win_hp_pcts: Array[float] = []
	var turns_normal: Array[int] = []
	var turns_elite: Array[int] = []
	var turns_boss: Array[int] = []
	var clunky_turns_total: int = 0
	var turns_total: int = 0
	var self_hp_loss_total: int = 0
	var gross_hp_loss_total: int = 0
	var act1_peaks: Array[float] = []
	var act2_peaks: Array[float] = []
	var act3_peaks: Array[float] = []
	var act1_play_peaks: Array[int] = []
	var act2_play_peaks: Array[int] = []
	var act3_play_peaks: Array[int] = []
	var highlight_cards_list: Array[Array] = []
	var lethal_turns_total: int = 0
	var lethal_survived_total: int = 0
	var lethal_kill_total: int = 0
	var pivot_counts: Array[int] = []
	var deck_shifts: Array[float] = []
	var diaries: Array[Dictionary] = []

	for ri in range(campaign_runs):
		var rseed: int = seed_base + 200000 + ri * 4099
		var record_diary: bool = (ri < 2)
		var norm_r: Dictionary = _simulate_three_act_run(ctrl, rseed, false, false, record_diary)
		if bool(norm_r["cleared"]):
			normal_clears += 1
		act1_pick_rates.append(float(norm_r["act1_pick_rate"]))
		act2_pick_rates.append(float(norm_r["act2_pick_rate"]))
		act3_pick_rates.append(float(norm_r["act3_pick_rate"]))
		clutch_battles += int(norm_r["clutch_battles"])
		total_win_battles += int(norm_r["win_battles"])
		for v in norm_r["normal_hp_losses"]:
			hp_loss_pct_normal.append(float(v))
		for v in norm_r["elite_hp_losses"]:
			hp_loss_pct_elite.append(float(v))
		for v in norm_r["boss_win_hp_pcts"]:
			boss_win_hp_pcts.append(float(v))
		for v in norm_r["turns_normal"]:
			turns_normal.append(int(v))
		for v in norm_r["turns_elite"]:
			turns_elite.append(int(v))
		for v in norm_r["turns_boss"]:
			turns_boss.append(int(v))
		clunky_turns_total += int(norm_r["clunky_turns"])
		turns_total += int(norm_r["total_turns"])
		self_hp_loss_total += int(norm_r["self_hp_loss"])
		gross_hp_loss_total += int(norm_r["gross_hp_loss"])
		var p_arr: Array = norm_r.get("act_peaks", [0.0, 0.0, 0.0])
		if float(p_arr[0]) > 0.0:
			act1_peaks.append(float(p_arr[0]))
		if float(p_arr[1]) > 0.0:
			act2_peaks.append(float(p_arr[1]))
		if float(p_arr[2]) > 0.0:
			act3_peaks.append(float(p_arr[2]))
		var pp_arr: Array = norm_r.get("act_play_peaks", [0, 0, 0])
		if int(pp_arr[0]) > 0:
			act1_play_peaks.append(int(pp_arr[0]))
		if int(pp_arr[1]) > 0:
			act2_play_peaks.append(int(pp_arr[1]))
		if int(pp_arr[2]) > 0:
			act3_play_peaks.append(int(pp_arr[2]))
		var hl_ids: Array = norm_r.get("peak_card_ids", [])
		if not hl_ids.is_empty():
			highlight_cards_list.append(hl_ids)
		lethal_turns_total += int(norm_r.get("lethal_turns", 0))
		lethal_survived_total += int(norm_r.get("lethal_survived", 0))
		lethal_kill_total += int(norm_r.get("lethal_kills", 0))
		pivot_counts.append(int(norm_r.get("pivot_count", 0)))
		var dshift: float = float(norm_r.get("deck_shift", -1.0))
		if dshift >= 0.0:
			deck_shifts.append(dshift)
		if record_diary and norm_r.has("diary"):
			diaries.append(norm_r["diary"])

		var frz_r: Dictionary = _simulate_three_act_run(ctrl, rseed, true, false, false)
		if bool(frz_r["cleared"]):
			frozen_clears += 1

		var sub_r: Dictionary = _simulate_three_act_run(ctrl, rseed, false, true, false)
		if bool(sub_r["cleared"]):
			subopt_clears += 1

	return {
		"exp_a": {
			"rand_wins": rand_wins,
			"rand_total": rand_total,
			"draft_smart_wins": draft_smart_wins,
			"draft_greedy_wins": draft_greedy_wins,
			"draft_rand_order_wins": draft_rand_order_wins,
			"draft_smart_score_sum": snappedf(draft_smart_score_sum, 0.01),
			"draft_rand_order_score_sum": snappedf(draft_rand_order_score_sum, 0.01),
			"draft_total": draft_total,
			"burst_ratios": burst_ratios,
			"ortho_rows": ortho_rows
		},
		"exp_b": {
			"card_deltas": card_deltas,
			"pair_probes": pair_probes,
			"winning_decks_cards": winning_decks_cards
		},
		"exp_c": {
			"winning_signatures": winning_signatures
		},
		"exp_d": {
			"campaign_runs": campaign_runs,
			"normal_clears": normal_clears,
			"frozen_clears": frozen_clears,
			"subopt_clears": subopt_clears,
			"act1_pick_rates": act1_pick_rates,
			"act2_pick_rates": act2_pick_rates,
			"act3_pick_rates": act3_pick_rates,
			"clutch_battles": clutch_battles,
			"total_win_battles": total_win_battles,
			"hp_loss_pct_normal": hp_loss_pct_normal,
			"hp_loss_pct_elite": hp_loss_pct_elite,
			"boss_win_hp_pcts": boss_win_hp_pcts,
			"turns_normal": turns_normal,
			"turns_elite": turns_elite,
			"turns_boss": turns_boss,
			"clunky_turns": clunky_turns_total,
			"total_turns": turns_total,
			"self_hp_loss": self_hp_loss_total,
			"gross_hp_loss": gross_hp_loss_total,
			"act1_peaks": act1_peaks,
			"act2_peaks": act2_peaks,
			"act3_peaks": act3_peaks,
			"act1_play_peaks": act1_play_peaks,
			"act2_play_peaks": act2_play_peaks,
			"act3_play_peaks": act3_play_peaks,
			"highlight_cards_list": highlight_cards_list,
			"lethal_turns": lethal_turns_total,
			"lethal_survived": lethal_survived_total,
			"lethal_kills": lethal_kill_total,
			"pivot_counts": pivot_counts,
			"deck_shifts": deck_shifts,
			"diaries": diaries
		}
	}


## ==================== 卡组生成与模拟构筑 ====================

func _build_random_deck(rng: SeededRNG, extra_count: int) -> Array[String]:
	var deck: Array[String] = ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend"]
	for _i in range(extra_count):
		if _pool_ids.is_empty():
			break
		var cid: String = _pool_ids[rng.randi_range(0, _pool_ids.size() - 1)]
		deck.append(cid)
	return deck


func _build_drafted_deck(rng: SeededRNG, picks: int, ban_top: bool) -> Array[String]:
	## 模拟真实爬塔：12 次 5 选 1 构筑（带方向倾向 + 攻防运转平衡，支持禁掉最优答案测试次优解）
	var deck: Array[String] = ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend"]
	var focus_tags: Array[String] = _pick_focus_tags(rng)
	for step in range(picks):
		var tier: String = "boss" if (step == 5 or step == 11) else ("elite" if (step == 3 or step == 8) else "normal")
		var use_syn: CardSynergyService = _synergy_svc if (_synergy_svc != null and _synergy_svc.is_loaded()) else null
		var offered: Array[Dictionary] = CardRewardService.roll_reward_cards(
			_card_db, rng, int(step / 4), 3, 5, deck, use_syn, "", false, false, _allowed_pools, tier
		)
		var picked: String = _choose_best_draft_card(offered, deck, focus_tags, step, ban_top)
		if not picked.is_empty():
			deck.append(picked)
	return deck


func _pick_focus_tags(rng: SeededRNG) -> Array[String]:
	var keys: Array[String] = []
	for k in _tag_to_cards.keys():
		if (_tag_to_cards[k] as Array).size() >= 6:
			keys.append(str(k))
	if keys.is_empty():
		return []
	rng.shuffle_array(keys)
	var out: Array[String] = []
	for i in range(mini(2, keys.size())):
		out.append(keys[i])
	return out


func _score_draft_candidate(cdef: CardDefinition, is_upg: bool, deck: Array[String], focus_tags: Array[String], step: int) -> float:
	if cdef == null:
		return -999.0
	var sc: float = 10.0
	# 1. 稀有度与升级加成
	if cdef.rarity == "rare":
		sc += 8.0
	elif cdef.rarity == "uncommon":
		sc += 4.5
	if is_upg:
		sc += 5.0
	# 2. 主题标签协同（但优先跨轴能力/转换器，防单一孤岛）
	var tag_match: int = 0
	for tg in cdef.mechanic_tags:
		if focus_tags.has(tg):
			tag_match += 1
	sc += float(tag_match) * 11.0
	# 3. 牌组中已有相同标签的密度加分
	var deck_tag_overlap: int = 0
	var atk_cnt: int = 0
	var blk_cnt: int = 0
	var pwr_cnt: int = 0
	var dup_cnt: int = 0
	for raw in deck:
		var clean: String = raw.trim_suffix("+")
		if clean == cdef.id:
			dup_cnt += 1
		var d0: CardDefinition = _card_db.get_card(clean)
		if d0 == null:
			continue
		if d0.type == "attack":
			atk_cnt += 1
		elif d0.type == "skill":
			blk_cnt += 1
		elif d0.type == "power":
			pwr_cnt += 1
		for t0 in d0.mechanic_tags:
			if cdef.mechanic_tags.has(t0) and t0 != "common":
				deck_tag_overlap += 1
	sc += minf(16.0, float(deck_tag_overlap) * 1.4)
	# 4. 攻防与长线成长结构平衡（前期补伤害，中后期补防/能力/过牌）
	if step < 4 and cdef.type == "attack" and atk_cnt < 8:
		sc += 6.0
	if step >= 3 and cdef.type == "power" and pwr_cnt < 4:
		sc += 9.5
	if step >= 4 and cdef.type == "skill" and blk_cnt < 8:
		sc += 5.5
	if cdef.cost == 0 and not cdef.is_x_cost:
		sc += 3.5
	# 5. 同卡重复过多递减，避免死堆 5 张一样
	if dup_cnt >= 2:
		sc -= float(dup_cnt) * 6.0
	if deck.size() >= 22:
		sc -= float(deck.size() - 21) * 2.2
	return sc


func _choose_best_draft_card(offered: Array[Dictionary], deck: Array[String], focus_tags: Array[String], step: int, ban_top: bool) -> String:
	var scored: Array[Dictionary] = []
	for item in offered:
		var cdef: CardDefinition = item.get("def", null)
		var is_upg: bool = bool(item.get("upgraded", false))
		var entry_id: String = str(item.get("entry_id", ""))
		if cdef == null or entry_id.is_empty():
			continue
		scored.append({
			"entry_id": entry_id,
			"score": _score_draft_candidate(cdef, is_upg, deck, focus_tags, step)
		})
	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) > float(b["score"]))
	if scored.is_empty():
		return ""
	# 次优解测试模式：强制跳过排第 1 的“完美标准答案”，只能选第 2 或第 3 名！
	var pick_idx: int = 1 if (ban_top and scored.size() >= 2) else 0
	var chosen: Dictionary = scored[pick_idx]
	# 后期卡组较厚且候选分低时允许跳过（测反固化持续调牌率！）
	var skip_thresh: float = 16.5 if deck.size() < 15 else (21.0 if deck.size() < 20 else 25.5)
	if float(chosen["score"]) < skip_thresh:
		return ""
	return str(chosen["entry_id"])


func _extract_non_basic_unique(deck: Array[String]) -> Array[String]:
	var seen: Dictionary = {}
	var out: Array[String] = []
	for raw in deck:
		var clean: String = raw.trim_suffix("+")
		if clean in ["strike", "defend"] or seen.has(clean):
			continue
		seen[clean] = true
		out.append(clean)
	return out


## ==================== 全三幕爬塔模拟（实验 D） ====================

func _simulate_three_act_run(ctrl: CombatController, run_seed: int, freeze_after_act1: bool, ban_top_picks: bool, record_diary: bool = false) -> Dictionary:
	var rng := SeededRNG.new(run_seed)
	var deck: Array[String] = ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend"]
	var hp: int = PLAYER_START_HP
	var max_hp: int = PLAYER_START_HP
	var run_bonuses: Dictionary = {"max_energy": 3, "bonus_draw": 0, "start_strength": 0, "start_dexterity": 0, "relics": []}
	var relics: Array[Dictionary] = []
	var owned_rids: Array[String] = []
	var focus_tags: Array[String] = _pick_focus_tags(rng)
	# 模拟真实爬塔：开局携带 1 件常规初始宝物（燃烧之血回6血），并按 Act 1 -> Act 2 -> Act 3 推进
	if _relic_db != null:
		var init_rel: Dictionary = _relic_db.get_relic("burning_blood")
		if not init_rel.is_empty():
			relics.append(init_rel)
			owned_rids.append("burning_blood")
			run_bonuses["relics"] = relics.duplicate(true)

	var acts: Array[String] = ["overgrowth", "hive", "glory"]
	var act_pick_taken: Array[int] = [0, 0, 0]
	var act_pick_offers: Array[int] = [0, 0, 0]
	var clutch_cnt: int = 0
	var win_cnt: int = 0
	var normal_losses: Array[float] = []
	var elite_losses: Array[float] = []
	var boss_win_hps: Array[float] = []
	var turns_normal: Array[int] = []
	var turns_elite: Array[int] = []
	var turns_boss: Array[int] = []
	var clunky_turns: int = 0
	var total_turns: int = 0
	var self_hp_loss: int = 0
	var gross_hp_loss: int = 0
	var act_peaks: Array[float] = [0.0, 0.0, 0.0]
	var act_play_peaks: Array[int] = [0, 0, 0]
	var diary_picks: Array[String] = []
	var diary_battles: Array[String] = []
	var best_highlight: String = ""
	var best_highlight_val: float = 0.0
	var best_highlight_card_ids: Array[String] = []
	var lethal_turns: int = 0
	var lethal_survived: int = 0
	var lethal_kills: int = 0
	var pivot_count: int = 0
	var act1_end_tags: Dictionary = {}

	var global_step: int = 0
	var cleared: bool = true

	for act_idx in range(acts.size()):
		var act_id: String = acts[act_idx]
		var schedule: Array[String] = ["normal", "normal", "rest", "elite", "normal", "spring", "rest", "boss"]
		for node_kind in schedule:
			if node_kind == "spring":
				# 模拟玩家路过泉水/商店补给：最大生命 +6 并回复 20，同时获得 1 次同精英档 5 选 1 选牌！
				max_hp += 6
				hp = mini(max_hp, hp + 20)
				if not (freeze_after_act1 and act_idx >= 1):
					act_pick_offers[act_idx] += 1
					var use_syn_sp: CardSynergyService = _synergy_svc if (_synergy_svc != null and _synergy_svc.is_loaded()) else null
					var offered_sp: Array[Dictionary] = CardRewardService.roll_reward_cards(
						_card_db, rng, act_idx * 2 + 1, 2, 5, deck, use_syn_sp, "", false, false, _allowed_pools, "treasure"
					)
					var chosen_sp: String = _choose_best_draft_card(offered_sp, deck, focus_tags, global_step, ban_top_picks)
					if not chosen_sp.is_empty():
						deck.append(chosen_sp)
						act_pick_taken[act_idx] += 1
						if _maybe_pivot_focus(chosen_sp, focus_tags, act_idx):
							pivot_count += 1
						if record_diary:
							var cdef_sp: CardDefinition = _card_db.get_card(chosen_sp.trim_suffix("+"))
							diary_picks.append("A%d:%s" % [act_idx + 1, (cdef_sp.name if cdef_sp != null else chosen_sp)])
				continue
			if node_kind == "rest":
				# 血量 < 75% 则休息，否则随机升级 1 张非基础牌
				if float(hp) < float(max_hp) * 0.75:
					hp = mini(max_hp, hp + RunMapService.calc_rest_heal_amount(max_hp))
				else:
					for di in range(deck.size()):
						if not deck[di].ends_with("+") and not (deck[di] in ["strike", "defend"]):
							var udef: CardDefinition = _card_db.get_card(deck[di])
							if udef != null and udef.has_upgrade():
								deck[di] = deck[di] + "+"
								break
				continue

			var eids: Array[String] = _pick_act_encounter_enemies(act_id, node_kind, rng)
			var hp_before: int = hp
			run_bonuses["relics"] = relics.duplicate(true)
			var bres: Dictionary = _fight_battle(ctrl, deck, eids, run_seed + global_step * 313 + 7, "smart", hp, max_hp, relics, node_kind, run_bonuses, 2)
			global_step += 1
			var b_turns: int = int(bres.get("turns", 1))
			var b_clunk: int = int(bres.get("clunky_turns", 0))
			var b_self_hp: int = int(bres.get("self_hp_loss", 0))
			var b_peak: float = float(bres.get("peak_turn_out", 0.0))
			var b_play_peak: int = int(bres.get("peak_turn_plays", 0))
			clunky_turns += b_clunk
			total_turns += b_turns
			self_hp_loss += b_self_hp
			gross_hp_loss += maxi(0, hp_before - int(bres.get("end_hp", 0))) + b_self_hp
			lethal_turns += int(bres.get("lethal_turns", 0))
			lethal_survived += int(bres.get("lethal_survived", 0))
			lethal_kills += int(bres.get("lethal_kills", 0))
			if b_peak > act_peaks[act_idx]:
				act_peaks[act_idx] = b_peak
			if b_play_peak > act_play_peaks[act_idx]:
				act_play_peaks[act_idx] = b_play_peak
			if b_peak > best_highlight_val:
				best_highlight_val = b_peak
				best_highlight_card_ids.clear()
				for hcid in bres.get("peak_turn_card_ids", []):
					best_highlight_card_ids.append(str(hcid))
				if record_diary:
					best_highlight = "Act%d(%s) 单回合爆发 %.0f（连打%d张: %s）" % [act_idx + 1, node_kind, b_peak, b_play_peak, str(bres.get("peak_turn_cards", ""))]
			if not bool(bres["won"]):
				if record_diary:
					diary_battles.append("A%d-%s 阵亡(第%d回合,卡手%d)" % [act_idx + 1, node_kind, b_turns, b_clunk])
				cleared = false
				break
			win_cnt += 1
			hp = clampi(int(bres["end_hp"]), 1, max_hp)
			var loss_pct: float = float(maxi(0, hp_before - hp)) / float(maxi(1, max_hp))
			if node_kind == "normal":
				normal_losses.append(loss_pct)
				turns_normal.append(b_turns)
			elif node_kind == "elite":
				elite_losses.append(loss_pct)
				turns_elite.append(b_turns)
			elif node_kind == "boss":
				boss_win_hps.append(float(hp) / float(maxi(1, max_hp)))
				turns_boss.append(b_turns)
			if record_diary:
				diary_battles.append("A%d-%s 胜(%d回合,血%d/%d,峰%.0f)" % [act_idx + 1, node_kind, b_turns, hp, max_hp, b_peak])
			if loss_pct >= 0.15 or float(hp) / float(maxi(1, max_hp)) <= 0.48:
				clutch_cnt += 1

			# 精英/Boss 掉落宝物（标准模式一/二均有宝物体验）
			if (node_kind == "elite" or node_kind == "boss") and _relic_db != null and _relic_db.get_sts2_relic_count() > 0:
				var rel: Dictionary = _relic_db.roll_boss_combat_relic(rng, owned_rids, deck, _card_db) if node_kind == "boss" else _relic_db.roll_elite_relic(rng, owned_rids, deck, _card_db)
				if not rel.is_empty():
					var rid: String = str(rel.get("id", ""))
					owned_rids.append(rid)
					relics.append(rel)
					var rstate: Dictionary = {"hp": hp, "max_hp": max_hp, "gold": 100, "deck_ids": deck.duplicate(), "bonuses": run_bonuses.duplicate(true)}
					RelicEffectEngine.apply_pickup_effects(rel, rstate, _card_db, _relic_db, rng, _allowed_pools)
					hp = int(rstate["hp"])
					max_hp = int(rstate["max_hp"])
					run_bonuses = (rstate["bonuses"] as Dictionary).duplicate(true)

			# 卡牌奖励（若启用冻结 Act1，则 Act 2/3 全部强制跳过选牌！）
			if not (freeze_after_act1 and act_idx >= 1):
				act_pick_offers[act_idx] += 1
				var use_syn_c: CardSynergyService = _synergy_svc if (_synergy_svc != null and _synergy_svc.is_loaded()) else null
				var offered: Array[Dictionary] = CardRewardService.roll_reward_cards(
					_card_db, rng, act_idx * 2 + (1 if node_kind != "normal" else 0), 3, 5, deck, use_syn_c, "", false, false, _allowed_pools, node_kind
				)
				var chosen: String = _choose_best_draft_card(offered, deck, focus_tags, global_step, ban_top_picks)
				if not chosen.is_empty():
					deck.append(chosen)
					act_pick_taken[act_idx] += 1
					if _maybe_pivot_focus(chosen, focus_tags, act_idx):
						pivot_count += 1
					if record_diary:
						var cdef_p: CardDefinition = _card_db.get_card(chosen.trim_suffix("+"))
						diary_picks.append("A%d:%s" % [act_idx + 1, (cdef_p.name if cdef_p != null else chosen)])

		if act_idx == 0:
			act1_end_tags = _extract_deck_tag_vec(deck)
		if not cleared:
			break
		# 过幕休整回血 75% 已损生命 + 首领宝箱宝物三选一（取第 1 件先古/稀有宝物！）
		if act_idx < 2:
			hp = mini(max_hp, hp + RunMapService.calc_act_transition_heal(hp, max_hp))
			if _relic_db != null and _relic_db.get_sts2_relic_count() > 0:
				var boss3: Array[Dictionary] = _relic_db.roll_boss_relic_choices(rng, owned_rids, 3, deck, _card_db)
				if not boss3.is_empty():
					var brel: Dictionary = boss3[0]
					owned_rids.append(str(brel.get("id", "")))
					relics.append(brel)
					var rstate_b: Dictionary = {"hp": hp, "max_hp": max_hp, "gold": 100, "deck_ids": deck.duplicate(), "bonuses": run_bonuses.duplicate(true)}
					RelicEffectEngine.apply_pickup_effects(brel, rstate_b, _card_db, _relic_db, rng, _allowed_pools)
					hp = int(rstate_b["hp"])
					max_hp = int(rstate_b["max_hp"])
					run_bonuses = (rstate_b["bonuses"] as Dictionary).duplicate(true)

	var res_out: Dictionary = {
		"cleared": cleared,
		"act1_pick_rate": float(act_pick_taken[0]) / float(maxi(1, act_pick_offers[0])),
		"act2_pick_rate": float(act_pick_taken[1]) / float(maxi(1, act_pick_offers[1])),
		"act3_pick_rate": float(act_pick_taken[2]) / float(maxi(1, act_pick_offers[2])),
		"clutch_battles": clutch_cnt,
		"win_battles": win_cnt,
		"normal_hp_losses": normal_losses,
		"elite_hp_losses": elite_losses,
		"boss_win_hp_pcts": boss_win_hps,
		"turns_normal": turns_normal,
		"turns_elite": turns_elite,
		"turns_boss": turns_boss,
		"clunky_turns": clunky_turns,
		"total_turns": total_turns,
		"self_hp_loss": self_hp_loss,
		"gross_hp_loss": gross_hp_loss,
		"act_peaks": act_peaks,
		"act_play_peaks": act_play_peaks,
		"peak_card_ids": best_highlight_card_ids,
		"lethal_turns": lethal_turns,
		"lethal_survived": lethal_survived,
		"lethal_kills": lethal_kills,
		"pivot_count": pivot_count,
		"deck_shift": _calc_tag_shift(act1_end_tags, _extract_deck_tag_vec(deck)) if not act1_end_tags.is_empty() else -1.0
	}
	if record_diary:
		res_out["diary"] = {
			"seed": run_seed,
			"cleared": cleared,
			"wins": win_cnt,
			"final_hp": "%d/%d" % [hp, max_hp],
			"picks": ", ".join(diary_picks),
			"battles": " -> ".join(diary_battles),
			"highlight": best_highlight
		}
	return res_out


func _maybe_pivot_focus(chosen_entry: String, focus_tags: Array[String], act_idx: int) -> bool:
	## 模拟真人“拿到关键规则引擎蓝/金卡后大呼一声改打这个套路”的构筑拐点
	if act_idx > 1:
		return false
	var cdef: CardDefinition = _card_db.get_card(chosen_entry.trim_suffix("+"))
	if cdef == null:
		return false
	var is_pivot_anchor: bool = (cdef.rarity == "rare") or (cdef.rarity == "uncommon" and cdef.type == "power")
	if not is_pivot_anchor:
		return false
	var new_tags: Array[String] = []
	for tg in cdef.mechanic_tags:
		if tg != "common" and not focus_tags.has(tg):
			new_tags.append(tg)
	if new_tags.is_empty():
		return false
	# 发生真实构筑转向：将主轴切向新拿到的核心引擎！
	if focus_tags.size() >= 2:
		focus_tags[1] = focus_tags[0]
		focus_tags[0] = new_tags[0]
	else:
		focus_tags.insert(0, new_tags[0])
	return true


func _extract_deck_tag_vec(deck: Array[String]) -> Dictionary:
	var vec: Dictionary = {}
	for raw in deck:
		var clean: String = raw.trim_suffix("+")
		if clean in ["strike", "defend"]:
			continue
		var cdef: CardDefinition = _card_db.get_card(clean)
		if cdef == null:
			continue
		for tg in cdef.mechanic_tags:
			if tg != "common":
				vec[tg] = float(vec.get(tg, 0.0)) + 1.0
	return vec


func _calc_tag_shift(v1: Dictionary, v2: Dictionary) -> float:
	if v1.is_empty() or v2.is_empty():
		return 0.0
	var dot: float = 0.0
	var n1: float = 0.0
	var n2: float = 0.0
	for k in v1.keys():
		var a: float = float(v1[k])
		n1 += a * a
		if v2.has(k):
			dot += a * float(v2[k])
	for k in v2.keys():
		var b: float = float(v2[k])
		n2 += b * b
	if n1 <= 0.0001 or n2 <= 0.0001:
		return 0.0
	return clampf(1.0 - dot / (sqrt(n1) * sqrt(n2)), 0.0, 1.0)


func _pick_act_encounter_enemies(act_id: String, tier: String, rng: SeededRNG) -> Array[String]:
	var pool: Array[Dictionary] = _enemy_db.get_act_encounters(act_id, tier)
	if pool.is_empty():
		return ["ceremonial_beast"] if tier == "boss" else ["phrog_parasite"]
	var chosen: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
	var out: Array[String] = []
	for eid in chosen.get("enemy_ids", []):
		out.append(str(eid))
	return out if not out.is_empty() else ["phrog_parasite"]


## ==================== 真实单场战斗 + 双智商 AI + 8 维物理破局日志采集 ====================

func _fight_battle(
		ctrl: CombatController,
		deck: Array[String],
		enemy_ids: Array[String],
		seed_val: int,
		ai_mode: String,
		init_hp: int,
		max_hp: int,
		relics: Array[Dictionary],
		enc_tier: String,
		extra_bonuses: Dictionary = {},
		diff_level: int = 3
	) -> Dictionary:
	var bonuses: Dictionary = extra_bonuses.duplicate(true)
	bonuses["allowed_card_pools"] = _allowed_pools.duplicate()
	bonuses["encounter_tier"] = enc_tier
	bonuses["relics"] = relics.duplicate(true)
	ctrl.start_combat(deck, enemy_ids, seed_val, "评测者", diff_level, init_hp, max_hp, bonuses)
	var st: CombatState = ctrl.state
	var init_enemy_hp: int = 0
	for e in st.enemies:
		init_enemy_hp += e.max_hp

	# 8 维物理破局签名累加器
	var sig_single_hit: float = 0.0
	var sig_multi_hit: float = 0.0
	var sig_dot_trig: float = 0.0
	var sig_card_blk: float = 0.0
	var sig_trig_blk: float = 0.0
	var sig_debuff_mit: float = 0.0
	var sig_extra_draw: float = 0.0
	var sig_extra_eng: float = 0.0
	var t1_output: float = 0.0
	var late_output: float = 0.0
	var late_turns: int = 0
	var clunky_turns: int = 0
	var self_hp_loss: int = 0
	var peak_turn_out: float = 0.0
	var peak_turn_plays: int = 0
	var peak_turn_cards: String = ""
	var peak_turn_card_ids: Array[String] = []
	var lethal_turns: int = 0
	var lethal_survived: int = 0
	var lethal_kills: int = 0

	var turn_guard: int = 0
	while not st.is_combat_over() and turn_guard < MAX_TURNS:
		turn_guard += 1
		var cur_turn: int = st.turn_number
		var turn_enemy_hp_before: int = 0
		var turn_incoming_start: int = 0
		for e in st.enemies:
			turn_enemy_hp_before += e.hp
			if e.is_targetable():
				turn_incoming_start += _enemy_incoming(e, st)
		var is_lethal_threat: bool = (turn_incoming_start >= maxi(18, int(float(st.player.hp) * 0.42)))
		if is_lethal_threat:
			lethal_turns += 1
		var turn_blk_before: int = st.player.block
		var turn_player_hp_before: int = st.player.hp
		var turn_played_names: Array[String] = []
		var turn_played_ids: Array[String] = []

		var plays: int = 0
		while st.phase == CombatState.Phase.PLAYER_TURN and not st.is_combat_over() and plays < MAX_PLAYS_PER_TURN:
			var move: Dictionary = _choose_ai_move(ctrl, ai_mode)
			if move.is_empty():
				break
			var cid_uid: int = int(move["uid"])
			var tgt_idx: int = int(move["target"])
			var played_card: CardInstance = null
			for hc in st.hand:
				if hc.uid == cid_uid:
					played_card = hc
					break
			if played_card != null:
				turn_played_names.append(played_card.get_display_name())
				var base_pid: String = played_card.definition.id.trim_suffix("+")
				if not (base_pid in ["strike", "defend", "strike_ironclad", "defend_ironclad", "strike_silent", "defend_silent", "strike_defect", "defend_defect", "strike_regent", "defend_regent", "strike_necrobinder", "defend_necrobinder"]):
					turn_played_ids.append(base_pid)
			var evs: Array[Dictionary] = ctrl.play_card(cid_uid, tgt_idx)
			# 自动处理手牌选择交互（smart AI 懂得优先弃奇巧牌白嫖、优先把高费牌赋奇巧/复制！）
			var hguard: int = 0
			while st.phase == CombatState.Phase.PENDING_HAND_CHOICE and not st.is_combat_over() and hguard < 6:
				hguard += 1
				var csrc: String = str(st.pending_hand_choice.get("choice_source", "hand"))
				var ckind: String = str(st.pending_hand_choice.get("kind", ""))
				var cpile: Array[CardInstance] = st.hand
				if csrc == "discard":
					cpile = st.discard_pile
				elif csrc == "draw":
					cpile = st.draw_pile
				if cpile.is_empty():
					break
				var pick_uid: int = cpile[0].uid
				if ai_mode == "smart":
					pick_uid = _choose_smart_hand_selection(cpile, ckind, st)
				evs.append_array(ctrl.submit_hand_selection(pick_uid))

			# 解析本张牌的物理破局特征
			var hit_cnt: int = 0
			var hit_dmg: int = 0
			for ev in evs:
				var et: String = str(ev.get("type", ""))
				if et == "damage_dealt" and str(ev.get("target_id", "")) != "player":
					var d_amt: int = int(ev.get("raw_amount", 0))
					var src: String = str(ev.get("source_id", ""))
					if src in ["poison", "thorns", "strangle", "relic"]:
						sig_dot_trig += float(d_amt)
					else:
						hit_cnt += 1
						hit_dmg += d_amt
				elif et == "block_gained" and str(ev.get("unit_id", "")) == "player":
					var b_amt: int = int(ev.get("amount", 0))
					if played_card != null and played_card.definition.type == "skill":
						sig_card_blk += float(b_amt)
					else:
						sig_trig_blk += float(b_amt)
				elif et == "status_changed" and str(ev.get("target_id", ev.get("unit_id", ""))) != "player":
					var sid: String = str(ev.get("status", ""))
					if sid in ["weak", "poison", "doom"]:
						sig_debuff_mit += float(absi(int(ev.get("delta", 0)))) * 4.0
				elif et == "card_drawn":
					sig_extra_draw += 1.0
				elif et == "energy_changed" and int(ev.get("delta", 0)) > 0:
					sig_extra_eng += float(int(ev.get("delta", 0)))
			if hit_cnt >= 2:
				sig_multi_hit += float(hit_dmg)
			elif hit_cnt == 1:
				sig_single_hit += float(hit_dmg)
			if played_card != null and played_card.get_effective_cost(st) == 0 and not played_card.definition.is_x_cost:
				sig_extra_eng += 0.6
			plays += 1

		var turn_enemy_hp_after: int = 0
		for e in st.enemies:
			turn_enemy_hp_after += e.hp
		var turn_out: float = float(maxi(0, turn_enemy_hp_before - turn_enemy_hp_after)) + float(maxi(0, st.player.block - turn_blk_before)) * 0.7
		# 统计本回合玩家自伤扣血、卡手状态（剩能>=1且只打<=1张，或整回合0出牌）与单回合最高爆发波峰
		if st.player.hp < turn_player_hp_before:
			self_hp_loss += (turn_player_hp_before - st.player.hp)
		if not st.is_combat_over() and (plays == 0 or (st.energy >= 1 and plays <= 1 and st.hand.size() >= 2)):
			clunky_turns += 1
		if turn_out > peak_turn_out:
			peak_turn_out = turn_out
			peak_turn_plays = plays
			peak_turn_cards = "+".join(turn_played_names)
			peak_turn_card_ids = turn_played_ids.duplicate()
		if cur_turn == 1:
			t1_output = maxf(6.0, turn_out)
		elif cur_turn >= 4 and cur_turn <= 7:
			late_output += turn_out
			late_turns += 1

		if not st.is_combat_over() and st.phase == CombatState.Phase.PLAYER_TURN:
			var end_evs: Array[Dictionary] = ctrl.end_player_turn()
			for ev in end_evs:
				if str(ev.get("type", "")) == "damage_dealt" and str(ev.get("target_id", "")) != "player":
					sig_dot_trig += float(int(ev.get("raw_amount", 0)))
		if is_lethal_threat:
			if st.phase == CombatState.Phase.VICTORY:
				lethal_survived += 1
				lethal_kills += 1
			elif st.player.hp > 0:
				var actual_loss: int = maxi(0, turn_player_hp_before - st.player.hp)
				if actual_loss <= int(float(turn_incoming_start) * 0.35):
					lethal_survived += 1

	var won: bool = (st.phase == CombatState.Phase.VICTORY)
	var hp_pct: float = float(st.player.hp) / float(maxi(1, st.player.max_hp))
	var rem_enemy_hp: int = 0
	for e in st.enemies:
		rem_enemy_hp += maxi(0, e.hp)
	var dmg_progress: float = 1.0 - float(rem_enemy_hp) / float(maxi(1, init_enemy_hp))
	var score: float = (62.0 + hp_pct * 38.0 - float(mini(16, st.turn_number)) * 0.6) if won else (dmg_progress * 44.0)
	var burst_ratio: float = ((late_output / float(late_turns)) / t1_output) if (late_turns > 0 and t1_output > 0.0) else 0.0

	return {
		"won": won,
		"score": clampf(score, 0.0, 100.0),
		"end_hp": st.player.hp,
		"turns": st.turn_number,
		"burst_ratio": burst_ratio,
		"clunky_turns": clunky_turns,
		"self_hp_loss": self_hp_loss,
		"peak_turn_out": peak_turn_out,
		"peak_turn_plays": peak_turn_plays,
		"peak_turn_cards": peak_turn_cards,
		"peak_turn_card_ids": peak_turn_card_ids,
		"lethal_turns": lethal_turns,
		"lethal_survived": lethal_survived,
		"lethal_kills": lethal_kills,
		"sig": [sig_single_hit, sig_multi_hit, sig_dot_trig, sig_card_blk, sig_trig_blk, sig_debuff_mit, sig_extra_draw, sig_extra_eng]
	}


func _choose_ai_move(ctrl: CombatController, ai_mode: String) -> Dictionary:
	var st: CombatState = ctrl.state
	var alive_idxs: Array[int] = []
	for i in range(st.enemies.size()):
		if st.enemies[i].is_targetable():
			alive_idxs.append(i)
	if alive_idxs.is_empty():
		return {}

	var incoming: int = 0
	for idx in alive_idxs:
		incoming += _enemy_incoming(st.enemies[idx], st)
	var needed_blk: int = maxi(0, incoming - st.player.block)

	if ai_mode == "rand_order":
		# 纯乱序对照组：从全部可打出的手牌里按确定性伪随机挑一张打出，精准量化「出牌顺序与思考决策」的真实含金量
		var playable: Array[CardInstance] = []
		for hc in st.hand:
			if ctrl.can_play_card(hc.uid):
				playable.append(hc)
		if playable.is_empty():
			return {}
		var hval: int = absi((st.turn_number * 7919 + st.hand.size() * 104729 + st.energy * 313 + playable[0].uid * 17) % playable.size())
		return {"uid": playable[hval].uid, "target": alive_idxs[0]}

	var best_score: float = -9999.0
	var best_move: Dictionary = {}
	# 预扫描手牌上下文：识别是否握有盾击/终结技/增幅卡，让聪明 AI 真正懂得“先叠甲再盾击、先易伤/翻倍再重击、先挂毒再催化”的顺序博弈！
	var hand_has_block_finisher: bool = false
	var hand_has_heavy_attack: bool = false
	var hand_has_poison_amp: bool = false
	for hc0 in st.hand:
		if not ctrl.can_play_card(hc0.uid):
			continue
		var d0: CardDefinition = hc0.definition
		var e0s: Array = d0.get_effects(hc0.is_effectively_upgraded(st))
		for ef0 in e0s:
			if not (ef0 is Dictionary):
				continue
			var et0: String = str((ef0 as Dictionary).get("type", ""))
			if et0 == "detonate_block":
				hand_has_block_finisher = true
			elif et0 == "damage":
				var amt0: Variant = (ef0 as Dictionary).get("amount", 0)
				var hits0: Variant = (ef0 as Dictionary).get("hits", 1)
				if amt0 is Dictionary and str((amt0 as Dictionary).get("source", "")) == "self_block":
					hand_has_block_finisher = true
				elif not (amt0 is Dictionary) and not (hits0 is Dictionary) and int(amt0) * maxi(1, int(hits0)) >= 12:
					hand_has_heavy_attack = true
			elif et0 in ["multiply_status", "trigger_poison_now"]:
				hand_has_poison_amp = true
	for i in range(st.hand.size()):
		var c: CardInstance = st.hand[i]
		if not ctrl.can_play_card(c.uid):
			continue
		var tgt: int = alive_idxs[0]
		var sc: float = 0.0
		if ai_mode == "greedy":
			# 贪心直觉 AI：不懂易伤前置、不懂能力优先、不懂过牌/边位/连段顺序，只看单卡面板分
			sc = _score_card_greedy(c, st, alive_idxs)
		else:
			var res: Dictionary = _score_card_smart(c, i, st, alive_idxs, incoming, needed_blk, hand_has_block_finisher, hand_has_heavy_attack, hand_has_poison_amp)
			sc = float(res["score"])
			tgt = int(res["target"])
		if sc > best_score:
			best_score = sc
			best_move = {"uid": c.uid, "target": tgt}
	if best_score < -15.0:
		return {}
	return best_move


func _score_card_greedy(c: CardInstance, st: CombatState, alive_idxs: Array[int]) -> float:
	var def: CardDefinition = c.definition
	var effs: Array = def.get_effects(c.is_effectively_upgraded(st))
	var sc: float = 2.0
	for eff in effs:
		if not (eff is Dictionary):
			continue
		var et: String = str((eff as Dictionary).get("type", ""))
		if et == "damage":
			sc += float(int((eff as Dictionary).get("amount", 6))) * float(maxi(1, int((eff as Dictionary).get("hits", 1))))
		elif et == "block":
			sc += float(int((eff as Dictionary).get("amount", 5))) * 0.45
		elif et == "draw":
			sc += float(int((eff as Dictionary).get("amount", 1))) * 1.5
		elif et == "apply_status":
			sc += 4.0
		elif et == "register_rule":
			sc += 6.0
	if def.type == "attack":
		sc += 2.0
	return sc + float(alive_idxs.size() % 2) * 0.01


func _score_card_smart(c: CardInstance, hand_idx: int, st: CombatState, alive_idxs: Array[int], incoming: int, needed_blk: int, hand_has_block_finisher: bool = false, hand_has_heavy_attack: bool = false, hand_has_poison_amp: bool = false) -> Dictionary:
	var def: CardDefinition = c.definition
	var is_upg: bool = c.is_effectively_upgraded(st)
	var effs: Array = def.get_effects(is_upg)
	var cost: int = c.get_effective_cost(st)
	var best_tgt: int = alive_idxs[0]
	var min_hp: int = 99999
	for idx in alive_idxs:
		if st.enemies[idx].hp < min_hp:
			min_hp = st.enemies[idx].hp
			best_tgt = idx

	var sc: float = 0.0
	# 1. 能力牌与长线引擎极高优先级（尽早拍下滚雪球！）
	if def.type == "power":
		sc += 48.0 if st.turn_number <= 3 else 26.0
	# 2. 0 费牌与过牌/回能/借能前置
	if cost == 0 and not def.is_x_cost:
		sc += 16.0
	# 3. 边位手牌顺手提权
	var is_edge: bool = (hand_idx == 0 or hand_idx == st.hand.size() - 1)
	if is_edge and def.mechanic_tags.has("edge"):
		sc += 22.0
	# 4. 交替连段顺手提权
	if not st.last_played_type.is_empty() and def.type != st.last_played_type and def.mechanic_tags.has("tempo"):
		sc += 18.0

	for eff in effs:
		if not (eff is Dictionary):
			continue
		var ed: Dictionary = eff
		var et: String = str(ed.get("type", ""))
		match et:
			"damage":
				var raw_amt: Variant = ed.get("amount", 6)
				var raw_hits: Variant = ed.get("hits", 1)
				var is_self_blk_dmg: bool = (raw_amt is Dictionary and str((raw_amt as Dictionary).get("source", "")) == "self_block")
				var amt: int = st.player.block if is_self_blk_dmg else (int(raw_amt) if not (raw_amt is Dictionary) else 10)
				var hits: int = maxi(1, int(raw_hits)) if not (raw_hits is Dictionary) else 2
				var tgt_s: String = str(ed.get("target", "enemy"))
				var est: int = DamageCalculator.calculate_attack_damage(amt, st.player, st.enemies[best_tgt], c, st) * hits
				if tgt_s == "all_enemies":
					est *= alive_idxs.size()
				if is_self_blk_dmg and st.player.block <= 0:
					sc -= 40.0
				elif is_self_blk_dmg and st.energy >= cost + 1 and st.player.block < 12:
					# 手里还有能量可以继续叠甲时，把盾击往后排！
					sc += float(est) * 0.45
				elif est >= st.enemies[best_tgt].hp:
					sc += 95.0 + float(est)
				else:
					sc += float(est) * (1.55 if needed_blk <= 0 else 1.15)
			"block":
				var bamt: int = int(ed.get("amount", 5)) if not (ed.get("amount", 5) is Dictionary) else 8
				var est_b: int = DamageCalculator.calculate_block_gain(bamt, st.player)
				var useful_b: int = mini(est_b, needed_blk)
				var blk_bonus: float = float(est_b) * 2.2 if hand_has_block_finisher else 0.0
				sc += float(useful_b) * 3.2 + float(maxi(0, est_b - useful_b)) * 0.35 + blk_bonus
			"apply_status":
				var sid: String = str(ed.get("status", ""))
				var sv: int = int(ed.get("amount", 1)) if not (ed.get("amount", 1) is Dictionary) else 2
				if sid == "vulnerable":
					var v_boost: float = 24.0 if hand_has_heavy_attack else 0.0
					sc += (38.0 + v_boost) if st.enemies[best_tgt].get_status("vulnerable") == 0 else 8.0
				elif sid == "weak":
					sc += 28.0 if incoming >= 10 else 6.0
				elif sid in ["strength", "dexterity", "focus"]:
					sc += float(sv) * (28.0 if hand_has_heavy_attack else 22.0)
				elif sid == "vigor":
					sc += float(sv) * (4.5 if hand_has_heavy_attack else 2.2)
				elif sid in ["poison", "doom"]:
					sc += float(sv) * (8.5 if hand_has_poison_amp else 5.2)
				elif sid in ["next_card_double", "double_damage"]:
					sc += 48.0 if hand_has_heavy_attack else 24.0
				else:
					sc += float(sv) * 6.0
			"multiply_status", "trigger_poison_now":
				var cur_p: int = st.enemies[best_tgt].get_status("poison")
				sc += float(cur_p) * 5.0 if cur_p >= 4 else -25.0
			"draw":
				sc += float(int(ed.get("amount", 1))) * 15.0
			"gain_energy", "borrow_energy":
				sc += float(int(ed.get("amount", 1))) * 26.0
			"clear_debt":
				sc += float(st.player.get_status("debt")) * 30.0 if st.player.get_status("debt") > 0 else -10.0
			"detonate_block":
				if st.player.block <= 0:
					sc -= 60.0
				else:
					var dd: float = float(st.player.block) * float(ed.get("mult", 1.5)) * float(alive_idxs.size())
					if dd >= float(st.enemies[best_tgt].hp):
						sc += 110.0 + dd
					elif incoming > 8 and st.player.block >= incoming:
						sc -= 20.0
					else:
						sc += dd * 1.3
			"play_leftmost_hand", "play_rightmost_hand", "copy_edge_hand":
				sc += 28.0 if st.hand.size() > 1 else 2.0
			"force_shuffle":
				sc += 24.0 if not st.discard_pile.is_empty() else -12.0
			"mill_draw_pile":
				sc += 16.0
			"steal_enemy_intent_block":
				sc += float(incoming) * 2.2 if incoming > 0 else -10.0
			"steal_enemy_strength":
				sc += 30.0
			"both_apply_status":
				sc += 20.0
			"channel_orb", "evoke_orb":
				sc += 18.0
			"gain_stars", "forge":
				sc += 16.0
			"summon_osty":
				sc += 16.0
			"lose_hp":
				var lhp: int = int(ed.get("amount", 2))
				if st.player.hp - lhp <= maxi(3, needed_blk):
					sc -= 85.0
				else:
					sc -= float(lhp) * 1.5
			"register_rule":
				sc += 24.0

	if cost > 0 and not def.is_x_cost:
		sc = sc / pow(float(cost), 0.30)
	if sc == 0.0:
		sc = 3.0
	return {"score": sc, "target": best_tgt}


func _choose_smart_hand_selection(cpile: Array[CardInstance], ckind: String, st: CombatState) -> int:
	var best_uid: int = cpile[0].uid
	var best_sc: float = -9999.0
	for ci in cpile:
		var sc: float = 0.0
		var ccost: int = ci.get_effective_cost(st)
		var is_sly: bool = ci.is_sly(st)
		var is_basic: bool = (ci.definition.id in ["strike", "defend"])
		if ckind == "discard":
			if is_sly:
				sc += 120.0 + float(ccost) * 20.0
			elif ci.definition.type == "status":
				sc += 40.0
			elif is_basic:
				sc += 25.0
			else:
				sc += 5.0 - float(ccost) * 2.0
		elif ckind in ["grant_sly", "copy_to_hand", "nightmare", "upgrade", "play_skill_times"]:
			sc += float(ccost) * 25.0 + (0.0 if is_basic else 30.0)
		elif ckind == "exhaust":
			if ci.definition.type == "status" or ci.definition.id == "m2_tok_slag":
				sc += 80.0
			elif is_basic:
				sc += 40.0
			else:
				sc += 10.0 - float(ccost) * 5.0
		else:
			sc += float(ccost) * 10.0 + (0.0 if is_basic else 20.0)
		if sc > best_sc:
			best_sc = sc
			best_uid = ci.uid
	return best_uid


func _enemy_incoming(enemy: UnitState, st: CombatState) -> int:
	var sum: int = 0
	var actions: Variant = enemy.current_intent.get("actions", [])
	if actions is Array:
		for act in (actions as Array):
			if act is Dictionary and str((act as Dictionary).get("type", "")) in ["damage", "attack"]:
				var dmg: int = int((act as Dictionary).get("amount", 0))
				var hits: int = maxi(1, int((act as Dictionary).get("hits", 1)))
				sum += DamageCalculator.calculate_attack_damage(dmg, enemy, st.player, null, st) * hits
	return sum
