extends SceneTree

## Phase 6.1 Godot 4.3 纯升级版(+)真战斗引擎离线实战仿真器（支持多核分片并发）：
## - 直接驱动游戏真实 CombatController + 四层全流派战术出牌 AI；
## - 所有构筑候选牌统一采用【已升级版本 id+】投入真战模拟（165 张完全体牌，牌对采样密度提升 4 倍！实际发牌仍按常规概率给未升级版）；
## - 恢复游戏真实抽牌规则：每套 16 张卡组 = 3 打击 + 3 防御 + 10 张已升级跨职业构筑牌，每回合标准抽 5 张；
## - 每套卡组实打 4 场黄金梯度标杆战（异蛙寄生虫 / 红宝石劫掠者三人组 / 旧日雕像 / 仪式兽）；
## - 同步完整记录高胜率获胜卡组（Winning Decks）清单，供聚合器以【卡组为单位】聚类重划 6 大角色并挑选 2 张蓝/白代表牌（严禁金卡）。
##
## 运行方式：
##   godot --headless --path game -s res://tools/sim_real_combat_synergy.gd -- --decks=5000 --seed=202601 --out=/tmp/shard_0.json

const BASIC_IDS: Array[String] = [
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
	"strike_geowalker", "defend_geowalker"
]
const UNIQUE_NON_STACK_POWERS: Array[String] = [
	"barricade", "corruption", "well_laid_plans", "unmovable",
	"reaper_form", "feral", "tracking", "hellraiser",
	"master_planner", "forbidden_grimoire"
]
const MAX_TURNS: int = 24
const MAX_PLAYS_PER_TURN: int = 35
const PLAYER_START_HP: int = 80
const DECK_CONSTRUCTED_COUNT: int = 10
const BASE_TURN_DRAW: int = 5

const BENCHMARKS: Array[Dictionary] = [
	{"id": "phrog_parasite", "name": "第一幕·异蛙寄生虫", "enemies": ["phrog_parasite", "wriggler"]},
	{"id": "ruby_raiders", "name": "第一幕·红宝石劫掠者", "enemies": ["assassin_ruby_raider", "axe_ruby_raider", "crossbow_ruby_raider"]},
	{"id": "bygone_effigy", "name": "第一幕·旧日雕像", "enemies": ["bygone_effigy"]},
	{"id": "ceremonial_beast", "name": "第一幕·仪式兽", "enemies": ["ceremonial_beast"]}
]

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _sim_pool_mode: String = "standard" # "standard"（标准模式一 5 职业）或 "mode2"（标准模式二 500 张原创牌）
var _pool_defs: Array[CardDefinition] = []
var _pool_ids: Array[String] = []
var _pool_base_idxs: Array[int] = []
var _base_ids: Array[String] = []
var _base_id_to_idx: Dictionary = {}
var _id_to_idx: Dictionary = {}
var _tag_buckets: Dictionary = {} # tag -> Array[int]（跨职业完全开放）

# 单卡、牌对与「高胜率获胜卡组」完整样本累加器
var _card_stats: Array[Dictionary] = []
var _pair_n: Dictionary = {}
var _pair_wins: Dictionary = {}
var _pair_score: Dictionary = {}
var _win_deck_count: float = 0.0
var _win_base_n: Dictionary = {}
var _win_base_pair: Dictionary = {}
var _winning_decks: Array[Dictionary] = []
var _bench_totals: Dictionary = {}


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var num_decks: int = 200
	var seed_base: int = 20261203
	var out_path: String = "/tmp/real_sim_shard.json"

	for a in args:
		if a.begins_with("--decks="):
			num_decks = maxi(10, int(a.substr(8)))
		elif a.begins_with("--seed="):
			seed_base = int(a.substr(7))
		elif a.begins_with("--out="):
			out_path = a.substr(6)
		elif a.begins_with("--pool="):
			_sim_pool_mode = a.substr(7).strip_edges().to_lower()

	var t0: int = Time.get_ticks_msec()
	_card_db = CardDatabase.new()
	if not _card_db.load_default_data():
		printerr("[sim] 加载 CardDatabase 失败")
		quit(1)
		return
	_enemy_db = EnemyDatabase.new()
	if not _enemy_db.load_default_data():
		printerr("[sim] 加载 EnemyDatabase 失败")
		quit(1)
		return

	_init_pool()
	_run_simulation(num_decks, seed_base)
	_write_output(out_path, num_decks, seed_base, Time.get_ticks_msec() - t0)
	quit(0)


func _init_pool() -> void:
	## Phase 6.1：全部 165 张非基础牌统一以【已升级版本 id+】投入真战仿真（采样密度 ×4，消除小样本噪声！）
	var empty_bench_int := {}
	var empty_bench_flt := {}
	for b in BENCHMARKS:
		var bid: String = str(b["id"])
		empty_bench_int[bid] = 0
		empty_bench_flt[bid] = 0.0

	for def in _card_db.get_all_cards():
		if def.unplayable:
			continue
		if def.multiplayer_only or def.get_card_pool() == "coop":
			continue
		if _sim_pool_mode == "mode2":
			if not CardSynergyService.is_mode2_pool(def.get_card_pool()):
				continue
		else:
			if CardSynergyService.is_mode2_pool(def.get_card_pool()):
				continue
		if def.rarity in ["starter", "basic", "status", "token"]:
			continue
		if def.id in BASIC_IDS:
			continue
		var b_idx: int = _base_ids.size()
		_base_ids.append(def.id)
		_base_id_to_idx[def.id] = b_idx
		var vid: String = def.id + "+"
		var idx: int = _pool_defs.size()
		_pool_defs.append(def)
		_pool_ids.append(vid)
		_pool_base_idxs.append(b_idx)
		_id_to_idx[vid] = idx
		for tg in def.mechanic_tags:
			if tg == "common":
				continue
			if not _tag_buckets.has(tg):
				_tag_buckets[tg] = []
			(_tag_buckets[tg] as Array).append(idx)
		_card_stats.append({
			"id": vid,
			"base_id": def.id,
			"upgraded": true,
			"n": 0,
			"wins": 0,
			"score": 0.0,
			"single_n": 0,
			"single_wins": 0.0,
			"single_score": 0.0,
			"hp_pct": 0.0,
			"win_turns": 0,
			"b_wins": empty_bench_int.duplicate(),
			"b_score": empty_bench_flt.duplicate(),
			"b_hp": empty_bench_flt.duplicate(),
			"b_turns": empty_bench_int.duplicate()
		})

	for b in BENCHMARKS:
		var bid: String = str(b["id"])
		_bench_totals[bid] = {"n": 0, "wins": 0, "score": 0.0, "hp_pct": 0.0, "win_turns": 0}


func _run_simulation(num_decks: int, seed_base: int) -> void:
	var rng := SeededRNG.new(seed_base)
	var ctrl := CombatController.new(_card_db, _enemy_db)
	var total_cards: int = _pool_defs.size()

	for d_i in range(num_decks):
		# 采样 10 张不重复非基础构筑牌：
		# 45% 全局自由均匀混搭（零偏见发现跨职业奇效）+ 55% 种子流派偏置（确保深流派高阶牌对有充足同场采样数）
		var picked_idxs: Array[int] = _sample_10_cards(rng, total_cards)
		var deck_ids: Array[String] = _build_16_card_deck(picked_idxs)

		var deck_score_sum: float = 0.0
		var deck_wins_sum: int = 0
		var per_bench: Dictionary = {}

		for b_idx in range(BENCHMARKS.size()):
			var b: Dictionary = BENCHMARKS[b_idx]
			var bid: String = str(b["id"])
			var e_ids: Array[String] = []
			for eid in b["enemies"]:
				e_ids.append(str(eid))
			var fight_seed: int = seed_base * 31 + d_i * 97 + b_idx * 13 + 7
			var res: Dictionary = _simulate_single_battle(ctrl, deck_ids, e_ids, fight_seed)
			per_bench[bid] = res
			var w: int = 1 if bool(res["win"]) else 0
			var sc: float = float(res["score"])
			deck_wins_sum += w
			deck_score_sum += sc

			var bt: Dictionary = _bench_totals[bid]
			bt["n"] = int(bt["n"]) + 1
			bt["wins"] = int(bt["wins"]) + w
			bt["score"] = float(bt["score"]) + sc
			bt["hp_pct"] = float(bt["hp_pct"]) + float(res["hp_pct"])
			if w == 1:
				bt["win_turns"] = int(bt["win_turns"]) + int(res["turns"])

		var avg_score: float = deck_score_sum / float(BENCHMARKS.size())
		var avg_win: float = float(deck_wins_sum) / float(BENCHMARKS.size())

		# 统计本套卡组内各构筑牌拷贝数（严格区分 1-copy 单卡无偏基线 vs 2-copy 同名自协同！）
		var unique_idxs: Array[int] = []
		var idx_counts: Dictionary = {}
		for u in picked_idxs:
			var prev_c: int = int(idx_counts.get(u, 0))
			if prev_c == 0:
				unique_idxs.append(u)
			idx_counts[u] = prev_c + 1

		# 记录单卡四战明细与综合战绩（按套去重，同时分离 1-copy 无偏基线）
		for u in unique_idxs:
			var cs: Dictionary = _card_stats[u]
			cs["n"] = int(cs["n"]) + 1
			cs["wins"] = int(cs["wins"]) + deck_wins_sum
			cs["score"] = float(cs["score"]) + avg_score
			if int(idx_counts[u]) == 1:
				cs["single_n"] = int(cs["single_n"]) + 1
				cs["single_wins"] = float(cs["single_wins"]) + avg_win
				cs["single_score"] = float(cs["single_score"]) + avg_score
			for b in BENCHMARKS:
				var bid: String = str(b["id"])
				var r: Dictionary = per_bench[bid]
				var rw: int = 1 if bool(r["win"]) else 0
				(cs["b_wins"] as Dictionary)[bid] = int((cs["b_wins"] as Dictionary)[bid]) + rw
				(cs["b_score"] as Dictionary)[bid] = float((cs["b_score"] as Dictionary)[bid]) + float(r["score"])
				(cs["b_hp"] as Dictionary)[bid] = float((cs["b_hp"] as Dictionary)[bid]) + float(r["hp_pct"])
				if rw == 1:
					(cs["b_turns"] as Dictionary)[bid] = int((cs["b_turns"] as Dictionary)[bid]) + int(r["turns"])
					cs["win_turns"] = int(cs["win_turns"]) + int(r["turns"])
				cs["hp_pct"] = float(cs["hp_pct"]) + float(r["hp_pct"])

		# 记录异卡对 (u, v) 与同卡对 (u, u) 的同场真实战绩（对角线自协同首次全量实测！）
		var m_uniq: int = unique_idxs.size()
		for a in range(m_uniq):
			var u: int = unique_idxs[a]
			if int(idx_counts[u]) >= 2:
				var skey: String = "%d:%d" % [u, u]
				_pair_n[skey] = int(_pair_n.get(skey, 0)) + 1
				_pair_wins[skey] = float(_pair_wins.get(skey, 0.0)) + avg_win
				_pair_score[skey] = float(_pair_score.get(skey, 0.0)) + avg_score
			for b_i in range(a + 1, m_uniq):
				var v: int = unique_idxs[b_i]
				var key: String = "%d:%d" % [mini(u, v), maxi(u, v)]
				_pair_n[key] = int(_pair_n.get(key, 0)) + 1
				_pair_wins[key] = float(_pair_wins.get(key, 0.0)) + avg_win
				_pair_score[key] = float(_pair_score.get(key, 0.0)) + avg_score

		# 记录「高胜率胜利卡组」整体共现结构与完整卡组样本（含同名双卡自共现！）
		if deck_wins_sum >= 3 or avg_score >= 62.0:
			var win_w: float = 1.0 + maxf(0.0, (avg_score - 55.0) / 30.0) + (0.5 if deck_wins_sum == BENCHMARKS.size() else 0.0)
			_win_deck_count += win_w
			var base_in_deck: Array[int] = []
			var base_counts: Dictionary = {}
			for u in picked_idxs:
				var bi: int = _pool_base_idxs[u]
				var bc: int = int(base_counts.get(bi, 0))
				if bc == 0:
					base_in_deck.append(bi)
					_win_base_n[str(bi)] = float(_win_base_n.get(str(bi), 0.0)) + win_w
				base_counts[bi] = bc + 1
			var bm_len: int = base_in_deck.size()
			for a in range(bm_len):
				var ba: int = base_in_deck[a]
				if int(base_counts[ba]) >= 2:
					var sbkey: String = "%d:%d" % [ba, ba]
					_win_base_pair[sbkey] = float(_win_base_pair.get(sbkey, 0.0)) + win_w
				for b_i in range(a + 1, bm_len):
					var bb: int = base_in_deck[b_i]
					var bkey: String = "%d:%d" % [mini(ba, bb), maxi(ba, bb)]
					_win_base_pair[bkey] = float(_win_base_pair.get(bkey, 0.0)) + win_w
			# 保存顶尖获胜卡组样本（每分片保留最多 1200 套高分胜率卡组）
			if deck_wins_sum == BENCHMARKS.size() or (deck_wins_sum >= 3 and avg_score >= 66.0):
				if _winning_decks.size() < 1200:
					_winning_decks.append({
						"cards": base_in_deck,
						"wins": deck_wins_sum,
						"score": snappedf(avg_score, 0.1)
					})

		if (d_i + 1) % 250 == 0 or d_i == num_decks - 1:
			print("[sim] seed=%d 进度 %d/%d 套牌（已实打 %d 场真战）" % [seed_base, d_i + 1, num_decks, (d_i + 1) * BENCHMARKS.size()])


func _sample_10_cards(rng: SeededRNG, total_cards: int) -> Array[int]:
	## 100% 跨职业开放抽样（含同名双卡自协同实测！）：
	## - 60% 的卡组强制包含 1 组随机同名 2 拷贝（确保全库 411 卡每张约 234 套双拷贝 = 936 场真战，精确测量自协同对角线）；
	## - 40% 的卡组保持 10 张全不重复构筑牌，维持高密度异卡对覆盖；
	## - 两种模式内部均保留 40% 机制标签局部聚焦 + 60% 全局均匀随机混搭，兼顾深流派样本与跨职业奇效。
	var picked: Array[int] = []
	var used_base: Dictionary = {}
	var focus_tag: String = ""
	var include_dup_pair: bool = (rng.randf() < 0.60)
	var use_focus: bool = (rng.randf() < 0.40)
	var role_pool_indices: Array[int] = []
	if _sim_pool_mode == "mode2" and rng.randf() < 0.80 and total_cards > 0:
		var anchor_p: String = _pool_defs[rng.randi_range(0, total_cards - 1)].get_card_pool()
		for pi_r in range(total_cards):
			if _pool_defs[pi_r].get_card_pool() == anchor_p:
				role_pool_indices.append(pi_r)

	if include_dup_pair:
		var dup_idx: int = role_pool_indices[rng.randi_range(0, role_pool_indices.size() - 1)] if not role_pool_indices.is_empty() else rng.randi_range(0, total_cards - 1)
		picked.append(dup_idx)
		picked.append(dup_idx)
		used_base[_pool_base_idxs[dup_idx]] = true
		if use_focus:
			var ddef: CardDefinition = _pool_defs[dup_idx]
			var d_tags: Array[String] = []
			for tg in ddef.mechanic_tags:
				if tg != "common" and _tag_buckets.has(tg):
					d_tags.append(tg)
			if not d_tags.is_empty():
				focus_tag = d_tags[rng.randi_range(0, d_tags.size() - 1)]
	elif use_focus:
		var seed_idx: int = role_pool_indices[rng.randi_range(0, role_pool_indices.size() - 1)] if not role_pool_indices.is_empty() else rng.randi_range(0, total_cards - 1)
		picked.append(seed_idx)
		used_base[_pool_base_idxs[seed_idx]] = true
		var sdef: CardDefinition = _pool_defs[seed_idx]
		var non_common_tags: Array[String] = []
		for tg in sdef.mechanic_tags:
			if tg != "common" and _tag_buckets.has(tg):
				non_common_tags.append(tg)
		if not non_common_tags.is_empty():
			focus_tag = non_common_tags[rng.randi_range(0, non_common_tags.size() - 1)]

	var focus_limit: int = 5 if include_dup_pair else 4
	var guard: int = 0
	while picked.size() < DECK_CONSTRUCTED_COUNT and guard < 240:
		guard += 1
		var cand: int = -1
		if not focus_tag.is_empty() and picked.size() < focus_limit and rng.randf() < 0.55 and role_pool_indices.is_empty():
			var tb: Array = _tag_buckets[focus_tag]
			cand = int(tb[rng.randi_range(0, tb.size() - 1)])
		elif not role_pool_indices.is_empty():
			cand = role_pool_indices[rng.randi_range(0, role_pool_indices.size() - 1)]
		else:
			cand = rng.randi_range(0, total_cards - 1)
		if cand >= 0:
			var b_idx: int = _pool_base_idxs[cand]
			if not used_base.has(b_idx):
				used_base[b_idx] = true
				picked.append(cand)

	return picked


func _build_16_card_deck(picked_idxs: Array[int]) -> Array[String]:
	## 固定 3 张打击 + 3 张防御 + 10 张构筑牌 = 16 张真实实战牌组
	var silent_cnt: int = 0
	for idx in picked_idxs:
		if _pool_defs[idx].get_card_pool() == "silent":
			silent_cnt += 1
	var s_id: String = "strike_silent" if silent_cnt > 5 else "strike"
	var d_id: String = "defend_silent" if silent_cnt > 5 else "defend"
	var deck: Array[String] = [s_id, s_id, s_id, d_id, d_id, d_id]
	for idx in picked_idxs:
		deck.append(_pool_ids[idx])
	return deck


# ============================================================================
# 四层懂全流派实战战术 AI（严格调用真实 CombatController & DamageCalculator）
# ============================================================================

func _simulate_single_battle(ctrl: CombatController, deck_ids: Array[String], enemy_ids: Array[String], fight_seed: int) -> Dictionary:
	var bonuses: Dictionary = {
		"max_energy": 3,
		"base_turn_draw_override": BASE_TURN_DRAW
	}
	if _sim_pool_mode == "mode2":
		bonuses["allowed_card_pools"] = CardSynergyService.MODE2_ALLOWED_POOLS.duplicate()
	ctrl.start_combat(deck_ids, enemy_ids, fight_seed, "仿真测试员", 4, PLAYER_START_HP, PLAYER_START_HP, bonuses)

	var total_enemy_max_hp: int = 0
	for e in ctrl.state.enemies:
		total_enemy_max_hp += maxi(1, e.max_hp)

	var turn_guard: int = 0
	while not ctrl.state.is_combat_over() and ctrl.state.turn_number <= MAX_TURNS and turn_guard < MAX_TURNS + 2:
		turn_guard += 1
		_play_player_turn_ai(ctrl)
		if ctrl.state.is_combat_over():
			break
		var prev_turn: int = ctrl.state.turn_number
		ctrl.end_player_turn()
		if ctrl.state.turn_number == prev_turn and not ctrl.state.is_combat_over():
			break

	var is_win: bool = (ctrl.state.phase == CombatState.Phase.VICTORY)
	var turns: int = clampi(ctrl.state.turn_number, 1, MAX_TURNS)
	var hp_pct: float = clampf(float(maxi(0, ctrl.state.player.hp)) / float(maxi(1, ctrl.state.player.max_hp)), 0.0, 1.0)

	var score: float = 0.0
	if is_win:
		# 赢了：60 基础胜分 + 剩余血量占比 × 25 + 速杀回合加分 × 15（回合越少分越高）
		var speed_ratio: float = clampf(1.0 - float(maxi(0, turns - 3)) / float(MAX_TURNS - 3), 0.0, 1.0)
		score = 60.0 + hp_pct * 25.0 + speed_ratio * 15.0
	else:
		# 输了：按打掉敌人的总血量占比 × 40 给连续梯度分
		var enemy_rem_hp: int = 0
		for e in ctrl.state.enemies:
			enemy_rem_hp += maxi(0, e.hp)
		var dmg_ratio: float = clampf(1.0 - float(enemy_rem_hp) / float(maxi(1, total_enemy_max_hp)), 0.0, 1.0)
		score = dmg_ratio * 40.0

	return {
		"win": is_win,
		"turns": turns,
		"hp_pct": hp_pct,
		"score": score
	}


func _play_player_turn_ai(ctrl: CombatController) -> void:
	var plays: int = 0
	while not ctrl.state.is_combat_over() and plays < MAX_PLAYS_PER_TURN:
		# 先处理任何待决的手牌选择（消耗选谁 / 弃牌选谁 / 锻造或复制选谁）
		if ctrl.state.phase == CombatState.Phase.PENDING_HAND_CHOICE:
			plays += 1
			_resolve_hand_choice_ai(ctrl)
			if ctrl.state.phase == CombatState.Phase.PENDING_HAND_CHOICE:
				break
			continue

		if ctrl.state.phase != CombatState.Phase.PLAYER_TURN:
			break

		var incoming: int = _calc_incoming_damage(ctrl.state)
		var needed_block: int = maxi(0, incoming - ctrl.state.player.block)
		var alive_indices: Array[int] = _get_alive_enemy_indices(ctrl.state)
		if alive_indices.is_empty():
			break

		var ctx_info: Dictionary = _scan_hand_context(ctrl)
		var best_card: CardInstance = null
		var best_target: int = alive_indices[0]
		var best_score: float = -1.0

		for card in ctrl.state.hand:
			if not ctrl.can_play_card(card.uid):
				continue
			var eval_res: Dictionary = _evaluate_card_play(ctrl, card, incoming, needed_block, alive_indices, ctx_info)
			var sc: float = float(eval_res["score"])
			if sc > best_score:
				best_score = sc
				best_card = card
				best_target = int(eval_res["target"])

		if best_card == null or best_score <= 0.5:
			break

		ctrl.play_card(best_card.uid, best_target)
		plays += 1

		# 打完立刻解析可能触发的手牌选择
		var choice_guard: int = 0
		while ctrl.state.phase == CombatState.Phase.PENDING_HAND_CHOICE and choice_guard < 8:
			_resolve_hand_choice_ai(ctrl)
			choice_guard += 1


func _calc_incoming_damage(st: CombatState) -> int:
	var total: int = 0
	for e in st.enemies:
		if not e.is_alive():
			continue
		var intent: Dictionary = e.current_intent
		var actions: Variant = intent.get("actions", [])
		if not (actions is Array):
			continue
		for act in actions:
			if act is Dictionary and str((act as Dictionary).get("type", "")) == "damage":
				var amt: int = int((act as Dictionary).get("amount", 0))
				var hits: int = maxi(1, int((act as Dictionary).get("hits", 1)))
				var one: int = DamageCalculator.calculate_attack_damage(amt, e, st.player, null, st)
				total += one * hits
	return total


func _get_alive_enemy_indices(st: CombatState) -> Array[int]:
	var out: Array[int] = []
	for i in range(st.enemies.size()):
		if st.enemies[i].is_alive() and st.enemies[i].is_targetable():
			out.append(i)
	return out


func _scan_hand_context(ctrl: CombatController) -> Dictionary:
	var playable_attacks: int = 0
	var playable_skills: int = 0
	var has_body_slam: bool = false
	var has_multi_hit: bool = false
	var has_block_card: bool = false
	var junk_in_hand: int = 0
	var discard_payoffs: int = 0

	for c in ctrl.state.hand:
		var cid: String = c.definition.id
		if c.definition.unplayable or cid in ["burn", "wound", "slimed", "dazed"]:
			junk_in_hand += 1
		elif cid in BASIC_IDS:
			junk_in_hand += 1
		if cid in ["reflex", "tactician"] or c.definition.keywords.has("sly"):
			discard_payoffs += 1
		if not ctrl.can_play_card(c.uid):
			continue
		if c.definition.type == "attack":
			playable_attacks += 1
		elif c.definition.type == "skill":
			playable_skills += 1
		if cid == "body_slam":
			has_body_slam = true
		if c.definition.has_tag("block"):
			has_block_card = true
		for eff in c.definition.get_effects(c.is_effectively_upgraded(ctrl.state)):
			if eff is Dictionary:
				var raw_hits: Variant = (eff as Dictionary).get("hits", 1)
				if raw_hits is Dictionary or int(raw_hits) >= 2:
					has_multi_hit = true

	var p: UnitState = ctrl.state.player
	var block_synergy: bool = has_body_slam or p.get_status("barricade") > 0 or p.get_status("blur") > 0 or p.get_status("juggernaut") > 0
	return {
		"playable_attacks": playable_attacks,
		"playable_skills": playable_skills,
		"has_body_slam": has_body_slam,
		"has_multi_hit": has_multi_hit,
		"has_block_card": has_block_card,
		"junk_in_hand": junk_in_hand,
		"discard_payoffs": discard_payoffs,
		"block_synergy": block_synergy
	}


func _evaluate_card_play(
		ctrl: CombatController,
		card: CardInstance,
		incoming: int,
		needed_block: int,
		alive_indices: Array[int],
		ctx_info: Dictionary
	) -> Dictionary:
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	var def: CardDefinition = card.definition
	var is_upg: bool = card.is_effectively_upgraded(st)
	var cost: int = card.get_effective_cost(st)
	var eff_cost: float = float(st.energy if def.is_x_cost else cost)
	var cid: String = def.id
	var effects: Array = def.get_effects(is_upg)

	# 1. 选择最佳目标敌人（优先秒杀，其次高威胁/血薄）
	var best_target: int = alive_indices[0]
	var best_target_dmg: int = 0
	var kills_target: bool = false
	var kills_all: bool = false

	var est_single_dmg: int = 0
	var est_aoe_dmg: int = 0
	var est_block: int = 0
	var est_draw: int = 0
	var est_energy: int = 0
	var est_poison: int = 0
	var est_vuln: int = 0
	var est_weak: int = 0
	var est_str: int = 0
	var est_dex: int = 0
	var est_shivs: int = 0
	var est_self_hp_loss: int = 0
	var est_orbs: int = 0
	var est_evoke: int = 0
	var est_focus: int = 0
	var est_stars: int = 0
	var est_forge: int = 0
	var est_summon: int = 0
	var est_doom: int = 0
	var est_souls: int = 0
	var est_gen_cards: int = 0
	var est_orb_slots: int = 0
	var est_claw_scale: int = 0
	var est_utility_bonus: float = 0.0
	var does_kill_osty: bool = false
	var does_exhaust_hand: bool = false
	var does_discard_hand: bool = false
	var multiplies_poison: bool = false
	var triggers_poison: bool = false

	# 唯一不可叠加二元开关能力牌：若身上已激活，则第 2 张完全无额外收益，拒绝白花费用打出（真实体现冗余卡手！）
	if cid in UNIQUE_NON_STACK_POWERS and p.get_status(cid) > 0:
		return {"score": -10.0, "target": best_target}

	if def.is_blood_stained(is_upg) and st.energy < cost and not def.is_x_cost:
		var deficit_e: int = cost - st.energy
		est_self_hp_loss += deficit_e * 2

	# 预扫动作效果估算数值（先按实时条件展平 conditional.then_actions / else_actions，并全量走 ValueResolver 杜绝 int(dict) 异常！）
	var x_mult: int = maxi(1, st.energy) if def.is_x_cost else 1
	var est_other_hand: int = maxi(0, st.hand.size() - 1)
	var hand_pos_idx: int = st.hand.find(card)
	var is_edge_now: bool = (hand_pos_idx == 0 or hand_pos_idx == st.hand.size() - 1)
	var is_pair_now: bool = (not st.recent_played_costs.is_empty() and st.recent_played_costs[st.recent_played_costs.size() - 1] == cost)
	var is_straight_now: bool = false
	if st.recent_played_costs.size() >= 2:
		var rc_a: int = st.recent_played_costs[st.recent_played_costs.size() - 2]
		var rc_b: int = st.recent_played_costs[st.recent_played_costs.size() - 1]
		is_straight_now = ((rc_b - rc_a == 1 and cost - rc_b == 1) or (rc_a - rc_b == 1 and rc_b - cost == 1))
	var eval_ctx: Dictionary = {
		"card": card,
		"target_enemy": st.enemies[alive_indices[0]],
		"x_paid": st.energy,
		"x_star_paid": st.stars,
		"last_exhausted_count": est_other_hand,
		"last_discarded_count": est_other_hand,
		"played_hand_idx": hand_pos_idx,
		"played_was_edge": is_edge_now,
		"played_is_pair": is_pair_now,
		"played_is_straight": is_straight_now
	}
	var est_enemy_str_down: int = 0
	var flat_effects: Array[Dictionary] = []
	var eff_q: Array = effects.duplicate()
	while not eff_q.is_empty():
		var item_e: Variant = eff_q.pop_front()
		if not (item_e is Dictionary):
			continue
		var d_e: Dictionary = item_e
		var de_t: String = str(d_e.get("type", ""))
		if de_t == "conditional":
			var conds_v: Variant = d_e.get("conditions", [])
			var cond_ok: bool = ConditionEvaluator.evaluate_all(conds_v if conds_v is Array else [], st, eval_ctx)
			var branch: Variant = d_e.get("then_actions", d_e.get("then_effects", [])) if cond_ok else d_e.get("else_actions", d_e.get("else_effects", []))
			if branch is Array:
				for sub_a in (branch as Array):
					eff_q.append(sub_a)
		elif de_t == "consume_material":
			var need_m: int = maxi(1, int(ValueResolver.resolve_int(d_e.get("amount", 1), st, eval_ctx)))
			var mat_ok: bool = st.count_materials(true) >= need_m
			if mat_ok:
				est_utility_bonus += 6.0 * float(need_m)
			var branch_m: Variant = d_e.get("then_actions", []) if mat_ok else d_e.get("else_actions", [])
			if branch_m is Array:
				for sub_m in (branch_m as Array):
					eff_q.append(sub_m)
		elif de_t == "consume_card_charge":
			var req_c: int = int(d_e.get("amount", def.get_charge_max(is_upg)))
			if req_c <= 0:
				req_c = maxi(1, def.get_charge_max(is_upg))
			var chg_ok: bool = card.charge_current >= req_c
			var branch_c: Variant = d_e.get("then_actions", []) if chg_ok else d_e.get("else_actions", [])
			if not chg_ok and (not (branch_c is Array) or (branch_c as Array).is_empty()):
				est_utility_bonus -= 22.0
			if branch_c is Array:
				for sub_c in (branch_c as Array):
					eff_q.append(sub_c)
		elif de_t == "spend_combat_gold":
			var need_g: int = maxi(1, int(ValueResolver.resolve_int(d_e.get("amount", 2), st, eval_ctx)))
			var gold_ok: bool = p.get_status("combat_gold") >= need_g
			var branch_g: Variant = d_e.get("then_actions", []) if gold_ok else d_e.get("else_actions", [])
			if not gold_ok and (not (branch_g is Array) or (branch_g as Array).is_empty()):
				est_utility_bonus -= 18.0
			if branch_g is Array:
				for sub_g in (branch_g as Array):
					eff_q.append(sub_g)
		else:
			flat_effects.append(d_e)

	for act in flat_effects:
		var atype: String = str(act.get("type", ""))
		match atype:
			"damage", "deal_damage", "damage_all", "damage_random", "osty_damage":
				if atype == "osty_damage" and not st.is_osty_alive():
					continue
				var base_a: int = int(ValueResolver.resolve_int(act.get("amount", 0), st, eval_ctx))
				if not (act.get("amount", 0) is Dictionary and str((act.get("amount", 0) as Dictionary).get("source", "")) == "card_bonus_damage"):
					base_a += card.bonus_damage
				var hits: int = maxi(0, int(ValueResolver.resolve_int(act.get("hits", 1), st, eval_ctx)))
				if atype == "damage_all" or str(act.get("target", def.target)) == "all_enemies":
					est_aoe_dmg += maxi(0, base_a) * hits
				else:
					est_single_dmg += maxi(0, base_a) * hits
			"block", "gain_block":
				var b_amt: int = int(ValueResolver.resolve_int(act.get("amount", 0), st, eval_ctx)) + card.bonus_block
				if card.enhance_stacks > 0:
					b_amt = int(round(float(b_amt) * (1.0 + 0.5 * float(card.enhance_stacks))))
				est_block += DamageCalculator.calculate_block_gain(b_amt, p) * (x_mult if def.is_x_cost else 1)
			"draw", "draw_cards", "draw_and_retain", "draw_until_non_attack", "draw_and_if_type", "scrape_draw":
				est_draw += maxi(1, int(ValueResolver.resolve_int(act.get("amount", act.get("count", 2)), st, eval_ctx)))
			"gain_energy":
				est_energy += maxi(1, int(ValueResolver.resolve_int(act.get("amount", 1), st, eval_ctx)))
			"double_energy":
				est_energy += maxi(1, st.energy - cost)
			"channel_orb":
				est_orbs += maxi(1, int(ValueResolver.resolve_int(act.get("count", 1), st, eval_ctx)))
			"evoke_orb", "evoke_all_orbs", "trigger_orb_passives":
				est_evoke += maxi(1, int(ValueResolver.resolve_int(act.get("times", 1), st, eval_ctx)))
			"add_orb_slots":
				est_orb_slots += int(ValueResolver.resolve_int(act.get("amount", 1), st, eval_ctx))
			"gain_stars", "schedule_next_turn_stars":
				est_stars += maxi(1, int(ValueResolver.resolve_int(act.get("amount", 1), st, eval_ctx)))
			"forge":
				est_forge += maxi(1, int(ValueResolver.resolve_int(act.get("amount", 5), st, eval_ctx)))
			"summon_sovereign_blade":
				est_forge += 6
			"summon_osty", "schedule_next_turn_summon":
				est_summon += maxi(1, int(ValueResolver.resolve_int(act.get("amount", 4), st, eval_ctx))) * maxi(1, int(ValueResolver.resolve_int(act.get("times", 1), st, eval_ctx)))
			"kill_osty":
				does_kill_osty = true
			"add_claw_bonus":
				est_claw_scale += maxi(1, int(ValueResolver.resolve_int(act.get("amount", 2), st, eval_ctx)))
			"apply_status":
				var st_id: String = str(act.get("status", ""))
				var st_amt: int = int(ValueResolver.resolve_int(act.get("amount", 1), st, eval_ctx))
				if st_id == "poison":
					est_poison += maxi(0, st_amt) * (alive_indices.size() if str(act.get("target", "")) == "all_enemies" else 1)
				elif st_id == "doom":
					est_doom += maxi(0, st_amt) * (alive_indices.size() if str(act.get("target", "")) == "all_enemies" else 1)
				elif st_id in ["focus", "temp_focus"]:
					est_focus += st_amt
				elif st_id == "vulnerable":
					est_vuln += maxi(0, st_amt)
				elif st_id == "weak":
					est_weak += maxi(0, st_amt)
				elif st_id == "strength":
					if str(act.get("target", "self")) == "self":
						est_str += st_amt
					elif st_amt < 0:
						est_enemy_str_down += -st_amt
				elif st_id == "dexterity":
					est_dex += st_amt
				elif st_id == "stagger_shield":
					est_block += maxi(0, st_amt)
				elif st_id == "stasis":
					est_enemy_str_down += maxi(0, st_amt) * 3
				elif st_id == "resonance":
					var cur_res: int = st.enemies[alive_indices[0]].get_status("resonance")
					var mult_t: int = alive_indices.size() if str(act.get("target", "")) == "all_enemies" else 1
					est_utility_bonus += float(st_amt * mult_t) * 2.4 + (24.0 if cur_res + st_amt >= 10 else 0.0)
				elif st_id == "magnetized":
					est_utility_bonus += 16.0 if st.enemies[alive_indices[0]].get_status("magnetized") <= 0 else 4.0
				elif st_id == "trick_bomb":
					var tb_t: int = alive_indices.size() if str(act.get("target", "")) == "all_enemies" else 1
					est_utility_bonus += float(st_amt * tb_t) * 5.2
				elif st_id == "burn_mark":
					var has_fr: int = st.enemies[alive_indices[0]].get_status("frost_mark")
					var react_b: int = mini(st_amt, has_fr)
					est_utility_bonus += float(st_amt) * 2.6 + float(react_b) * 6.5
				elif st_id == "frost_mark":
					var has_bm: int = st.enemies[alive_indices[0]].get_status("burn_mark")
					var react_f: int = mini(st_amt, has_bm)
					est_utility_bonus += float(st_amt) * 2.4 + float(react_f) * 6.5
				elif st_id in ["time_compound", "delayed_echo", "time_buffer", "time_loop", "aftershock", "resonance_amp", "kinetic_recycle", "trick_amp", "meltdown_amp"]:
					est_utility_bonus += 24.0
				elif st_id == "crust":
					est_block += maxi(0, st_amt)
					est_utility_bonus += float(maxi(0, st_amt)) * 1.4
				elif st_id == "tremor":
					var tr_mult: int = alive_indices.size() if str(act.get("target", "")) == "all_enemies" else 1
					est_enemy_str_down += maxi(0, st_amt) * 2 * tr_mult
				elif st_id == "oil":
					var oil_mult: int = alive_indices.size() if str(act.get("target", "")) == "all_enemies" else 1
					est_utility_bonus += float(maxi(0, st_amt) * oil_mult) * 4.5
				elif st_id == "prophecy":
					var cur_pr: int = p.get_status("prophecy")
					est_utility_bonus += float(maxi(0, st_amt)) * 4.2 + (28.0 if cur_pr + st_amt >= 10 else 0.0)
				elif st_id == "ritual":
					est_utility_bonus += float(maxi(0, st_amt)) * 14.0
				elif st_id == "aim":
					est_utility_bonus += float(maxi(0, st_amt)) * 8.0
				elif st_id in ["earth_element", "fire_element", "ice_element"]:
					est_utility_bonus += float(maxi(0, st_amt)) * 7.5
				elif st_id in ["combat_gold"]:
					est_utility_bonus += float(maxi(0, st_amt)) * 4.5
				elif st_id in ["quiver_mastery", "melody_harmony", "emotion_surge", "dark_evangel", "blood_altar", "material_factory", "auto_loader", "rune_mastery", "gambler_luck", "foresight_aura", "astral_form", "tectonic_plate", "mantle_core", "seismic_echo"]:
					est_utility_bonus += 26.0
			"multiply_status":
				if str(act.get("status", "")) == "poison":
					multiplies_poison = true
			"trigger_poison":
				triggers_poison = true
			"trigger_doom_execute":
				est_utility_bonus += 22.0
			"lose_hp":
				est_self_hp_loss += maxi(0, int(ValueResolver.resolve_int(act.get("amount", 0), st, eval_ctx)))
			"add_named_card_to_hand", "fill_hand_with_card", "create_card":
				var c_cid: String = str(act.get("card_id", ""))
				var raw_cnt: Variant = act.get("count", act.get("amount", 1))
				var c_cnt: int = 1
				if raw_cnt is Dictionary and str((raw_cnt as Dictionary).get("source", "")) == "last_discarded_count":
					c_cnt = maxi(1, st.hand.size() - 1)
				elif atype == "fill_hand_with_card":
					c_cnt = maxi(1, 10 - st.hand.size())
				else:
					c_cnt = maxi(1, int(ValueResolver.resolve_int(raw_cnt, st, eval_ctx)))
				if c_cid == "shiv" or c_cid == "ink_shiv":
					est_shivs += c_cnt
				elif c_cid == "soul":
					est_souls += c_cnt
				elif c_cid not in ["burn", "wound", "slimed", "dazed", "void", "debris"]:
					est_gen_cards += c_cnt
			"generate_random_card", "add_copy_to_pile", "copy_hand_card", "transform_hand_one", "transform_hand_cards", "transform_hand_any_all", "transform_draw_cards":
				est_gen_cards += maxi(1, int(ValueResolver.resolve_int(act.get("count", act.get("amount", 1)), st, eval_ctx)))
			"move_discard_cards_to_hand", "move_discard_random_to_hand", "return_zero_cost_from_discard":
				est_utility_bonus += 18.0 if not st.discard_pile.is_empty() else 2.0
			"play_hand_skill_times", "play_top_draw", "play_random_draw_attack", "play_random_hand_attack":
				est_utility_bonus += 22.0
			"exhaust_hand", "exhaust_random", "exhaust_all", "exhaust_non_attack", "exhaust_random_draw", "exhaust_all_status_and_damage":
				does_exhaust_hand = true
			"discard_hand", "discard_random":
				does_discard_hand = true
			"queue_delayed":
				var qd_amt: int = int(ValueResolver.resolve_int(act.get("amount", 14), st, eval_ctx))
				var qd_t: int = maxi(1, int(act.get("turns", 2)))
				est_utility_bonus += float(qd_amt) * (1.15 if qd_t == 1 else 0.92) + float(p.get_status("time_compound")) * 3.0
			"advance_delayed":
				if st.delayed_effects.is_empty():
					est_utility_bonus -= 25.0
				else:
					var adv_n: int = int(act.get("turns", 1))
					est_utility_bonus += float(st.delayed_effects.size()) * (22.0 if adv_n >= 10 else 13.0)
			"clear_deferred_dmg":
				var cur_dd: int = p.get_status("deferred_dmg")
				if cur_dd <= 0:
					est_utility_bonus -= 8.0
				else:
					var clr_d: int = mini(cur_dd, int(ValueResolver.resolve_int(act.get("amount", 999), st, eval_ctx)))
					var d_m: float = float(act.get("to_damage_mult", 0.0))
					est_single_dmg += int(round(float(clr_d) * d_m))
					est_utility_bonus += float(clr_d) * 2.4
			"rewind_last_played":
				est_utility_bonus += 16.0 if not st.last_non_power_played_id.is_empty() else -8.0
			"buff_adjacent_hand", "discount_adjacent_hand":
				est_utility_bonus += 15.0 if st.hand.size() >= 3 else 4.0
			"play_both_edges", "play_leftmost_hand", "play_rightmost_hand":
				est_utility_bonus += 26.0 if st.hand.size() >= 2 else -8.0
			"convert_block_to_resonance", "detonate_block":
				if p.block <= 3:
					est_utility_bonus -= 20.0
				else:
					est_utility_bonus += float(p.block) * 1.65
			"borrow_energy":
				est_energy += maxi(1, int(ValueResolver.resolve_int(act.get("amount", 2), st, eval_ctx)))
				est_utility_bonus -= float(int(act.get("debt", 1))) * 5.0
			"clear_debt":
				est_utility_bonus += float(p.get_status("debt")) * 14.0
			"steal_enemy_intent_block":
				est_block += int(act.get("base", 0)) + int(round(float(incoming) * float(act.get("mult", 0.6))))
			"steal_enemy_strength", "plunder_enemy_strength":
				est_str += 2
				est_enemy_str_down += 2
			"both_apply_status":
				var bs_id: String = str(act.get("status", "strength"))
				var bs_v: int = int(ValueResolver.resolve_int(act.get("amount", 2), st, eval_ctx))
				if bs_id == "strength":
					est_str += bs_v
					est_utility_bonus -= float(bs_v) * (1.5 if incoming > 0 else -1.5)
				elif bs_id == "vulnerable":
					est_vuln += bs_v
			"purge_self_debuffs":
				var db_n: int = int(ValueResolver.resolve_int({"source": "self_debuff_count"}, st, eval_ctx))
				est_utility_bonus += float(db_n) * (20.0 if bool(act.get("transfer_to_enemy", false)) else 13.0) - (8.0 if db_n == 0 else 0.0)
			"adjust_hand_cost":
				est_utility_bonus += 13.0 if st.hand.size() >= 2 else 2.0
			"detonate_trick_bomb":
				var tb_c: int = st.enemies[alive_indices[0]].get_status("trick_bomb")
				est_utility_bonus += (float(tb_c) * 9.0 * float(maxi(1, int(act.get("mult", 1))))) if tb_c > 0 else -18.0
			"swap_junk_to_trick":
				est_utility_bonus += 18.0 if int(ctx_info["junk_in_hand"]) > 0 else 8.0
			"spend_block":
				var req_sb: int = p.block if bool(act.get("all", false)) else int(ValueResolver.resolve_int(act.get("amount", 6), st, eval_ctx))
				if p.block < (req_sb if bool(act.get("require_full", false)) else 2):
					est_utility_bonus -= 22.0
				else:
					est_energy += int(act.get("gain_energy", 0))
					est_draw += int(act.get("draw", 0))
					est_utility_bonus += 12.0
			"coat_hand_oil":
				est_utility_bonus += 16.0 if st.hand.size() >= 2 else 4.0
			"shoot_arrow":
				var arr_base: int = int(ValueResolver.resolve_int(act.get("amount", 6), st, eval_ctx)) + p.get_status("aim")
				var arr_hits: int = maxi(1, int(ValueResolver.resolve_int(act.get("hits", 1), st, eval_ctx)))
				if str(act.get("target", def.target)) == "all_enemies":
					est_aoe_dmg += maxi(0, arr_base) * arr_hits
				else:
					est_single_dmg += maxi(0, arr_base) * arr_hits
				est_utility_bonus += 6.0 * float(arr_hits)
			"gain_arrows", "gain_quiver":
				est_utility_bonus += 11.0 * float(maxi(1, int(ValueResolver.resolve_int(act.get("amount", 1), st, eval_ctx))))
			"pull_arrows", "dislodge_arrows":
				var tot_imp: int = 0
				for ei_p in alive_indices:
					tot_imp += st.enemies[ei_p].get_status("impaled_arrows")
				if tot_imp <= 0:
					est_utility_bonus -= 18.0
				else:
					var per_arr_d: int = int(ValueResolver.resolve_int(act.get("damage_per_arrow", act.get("amount", 5)), st, eval_ctx))
					est_single_dmg += tot_imp * per_arr_d
					est_utility_bonus += float(tot_imp) * 9.0
			"convert_sadness_to_joy":
				var sad_cnt: int = 0
				for hc_sad in st.hand:
					if hc_sad.definition.id == "fool_sadness":
						sad_cnt += 1
				est_utility_bonus += float(sad_cnt) * 18.0 if sad_cnt > 0 else -10.0
			"melody_strike":
				var mel_d: int = int(ValueResolver.resolve_int(act.get("amount", 6), st, eval_ctx))
				var mel_h: int = maxi(1, int(ValueResolver.resolve_int(act.get("hits", 1), st, eval_ctx)))
				if str(act.get("target", def.target)) == "all_enemies":
					est_aoe_dmg += maxi(0, mel_d) * mel_h
				else:
					est_single_dmg += maxi(0, mel_d) * mel_h
				est_utility_bonus += 14.0
			"draw_tarot", "generate_tarot_card", "add_feathers":
				est_gen_cards += maxi(1, int(ValueResolver.resolve_int(act.get("amount", act.get("count", 1)), st, eval_ctx)))
				est_utility_bonus += 12.0
			"sacrifice_hand_or_minion", "perform_sacrifice":
				if st.is_osty_alive() or int(ctx_info["junk_in_hand"]) > 0 or st.hand.size() >= 3:
					est_utility_bonus += 18.0
				else:
					est_utility_bonus -= 10.0
			"consume_ritual":
				var cur_rit: int = p.get_status("ritual")
				if cur_rit <= 0:
					est_utility_bonus -= 18.0
				else:
					var use_rit: int = cur_rit if bool(act.get("all", false)) else mini(cur_rit, maxi(1, int(ValueResolver.resolve_int(act.get("amount", 1), st, eval_ctx))))
					est_utility_bonus += float(use_rit) * 18.0
			"gain_material_stock", "produce_material":
				est_utility_bonus += 12.0 * float(maxi(1, int(ValueResolver.resolve_int(act.get("amount", 1), st, eval_ctx))))
			"charge_all_cards":
				est_utility_bonus += 16.0 * float(maxi(1, int(ValueResolver.resolve_int(act.get("amount", 1), st, eval_ctx))))
			"detonate_oil":
				var max_oil: int = 0
				for ei_o in alive_indices:
					max_oil = maxi(max_oil, st.enemies[ei_o].get_status("oil"))
				if max_oil <= 0:
					est_utility_bonus -= 18.0
				else:
					var oil_m: int = maxi(1, int(ValueResolver.resolve_int(act.get("mult", act.get("damage_per_oil", 3)), st, eval_ctx)))
					est_single_dmg += max_oil * oil_m
					est_utility_bonus += 10.0
			"gain_elements":
				est_utility_bonus += 16.0
			"craft_rune":
				if st.runes.size() < CombatState.MAX_RUNE_SLOTS:
					est_utility_bonus += 22.0 + float(p.get_status("enhance_next_rune")) * 8.0
				else:
					est_utility_bonus += 4.0
			"smash_runes", "break_rune":
				if st.runes.is_empty():
					est_utility_bonus -= 20.0
				else:
					var sm_cnt: int = st.runes.size() if bool(act.get("all", false)) else mini(st.runes.size(), maxi(1, int(ValueResolver.resolve_int(act.get("count", act.get("amount", 1)), st, eval_ctx))))
					est_utility_bonus += float(sm_cnt) * 24.0
			"enhance_hand":
				est_utility_bonus += 15.0 if st.hand.size() >= 2 else 3.0
			"downgrade_hand":
				est_utility_bonus -= 4.0
			"gain_combat_gold":
				est_utility_bonus += 4.5 * float(maxi(1, int(ValueResolver.resolve_int(act.get("amount", 2), st, eval_ctx))))
			"register_contract", "sign_contract":
				est_utility_bonus += 22.0
			"activate_tools", "animate_tools":
				est_utility_bonus += 18.0
			"foresight", "foresight_scry":
				var fs_n: int = maxi(1, int(ValueResolver.resolve_int(act.get("amount", 2), st, eval_ctx)))
				est_utility_bonus += float(fs_n) * 7.5
				if bool(act.get("know_fate", false)):
					est_draw += 1
					est_utility_bonus += 12.0
			"know_fate", "trigger_prophecy":
				est_draw += 1
				est_utility_bonus += 16.0
			"shatter_crust", "quake_shatter":
				var cur_cr: int = p.get_status("crust")
				if cur_cr <= 0:
					est_utility_bonus -= 18.0
				else:
					var sh_n: int = cur_cr if bool(act.get("all", false)) else mini(cur_cr, maxi(1, int(ValueResolver.resolve_int(act.get("amount", 2), st, eval_ctx))))
					var sh_dmg_per: int = int(ValueResolver.resolve_int(act.get("damage_per_stack", 5), st, eval_ctx))
					est_aoe_dmg += sh_n * sh_dmg_per
					est_utility_bonus += 8.0
			"tremor_burst":
				var tot_tr: int = 0
				for ei_tr in alive_indices:
					tot_tr += st.enemies[ei_tr].get_status("tremor")
				if tot_tr <= 0:
					est_utility_bonus -= 16.0
				else:
					var tr_d: int = int(ValueResolver.resolve_int(act.get("damage_per_stack", act.get("amount", 5)), st, eval_ctx))
					est_aoe_dmg += tot_tr * tr_d

	# 若是单体攻击/单体技能，挑出真实最优目标
	if def.needs_enemy_target():
		var best_t_val: float = -9999.0
		for ei in alive_indices:
			var enemy: UnitState = st.enemies[ei]
			var real_d: int = 0
			if est_single_dmg > 0:
				real_d = DamageCalculator.calculate_attack_damage(est_single_dmg, p, enemy, card, st)
			var eff_hp: int = enemy.hp + enemy.block
			var can_kill: bool = (real_d >= eff_hp and real_d > 0)
			var t_val: float = float(real_d)
			if can_kill:
				t_val += 140.0
			# 优先集火意图伤害高或魔法/幽灵骑士
			var e_atk: int = _enemy_single_incoming(enemy, st)
			t_val += float(e_atk) * 0.9
			if enemy.id.begins_with("magi_knight") or enemy.id.begins_with("spectral_knight"):
				t_val += 12.0
			if multiplies_poison:
				t_val += float(enemy.get_status("poison")) * 18.0
			if est_poison > 0 and enemy.get_status("artifact") <= 0:
				t_val += 8.0
			if t_val > best_t_val:
				best_t_val = t_val
				best_target = ei
				best_target_dmg = real_d
				kills_target = can_kill

	# 计算 AOE 真实总伤害与清场判断
	var total_real_dmg: int = best_target_dmg
	if est_aoe_dmg > 0:
		var aoe_sum: int = 0
		var killed_cnt: int = 0
		for ei in alive_indices:
			var enemy: UnitState = st.enemies[ei]
			var rd: int = DamageCalculator.calculate_attack_damage(est_aoe_dmg, p, enemy, card, st)
			aoe_sum += rd
			if rd >= enemy.hp + enemy.block:
				killed_cnt += 1
		total_real_dmg += aoe_sum
		if killed_cnt >= alive_indices.size():
			kills_all = true
		elif killed_cnt > 0:
			kills_target = true
	elif kills_target and alive_indices.size() == 1:
		kills_all = true

	# === 综合战术估值分 ===
	var score: float = 0.0

	# A. 斩杀优先（直接赢下战斗或让敌人减员）
	if kills_all:
		return {"score": 500.0 + float(total_real_dmg), "target": best_target}
	if kills_target:
		score += 125.0

	# B. 特殊组合憋招与牌序控制（严禁傻瓜乱放）
	if cid == "body_slam" and p.block <= 3:
		return {"score": -10.0, "target": best_target}
	if cid == "body_slam" and bool(ctx_info["has_block_card"]) and st.energy > cost:
		score -= 22.0 # 先叠甲再撞击！
	if cid == "double_tap" and int(ctx_info["playable_attacks"]) <= 0:
		return {"score": -10.0, "target": best_target}
	if cid == "burst" and int(ctx_info["playable_skills"]) <= 1:
		return {"score": -10.0, "target": best_target}
	if cid == "limit_break" and p.get_status("strength") <= 0:
		return {"score": -10.0, "target": best_target}
	if multiplies_poison or triggers_poison:
		var cur_p: int = st.enemies[best_target].get_status("poison")
		if cur_p <= 1:
			return {"score": -10.0, "target": best_target}
		score += float(cur_p) * (14.0 if multiplies_poison else 6.0)
	if def.is_x_cost and st.energy <= 0:
		return {"score": -10.0, "target": best_target}
	if def.is_x_star_cost and st.stars <= 0:
		return {"score": -10.0, "target": best_target}
	if est_evoke > 0 and st.orbs.is_empty() and est_orbs == 0:
		return {"score": -10.0, "target": best_target}
	if does_kill_osty and not st.is_osty_alive():
		return {"score": -10.0, "target": best_target}
	if def.is_x_cost:
		# X 费大招若手上还有 0 费/产费/加力/挂易伤牌，延后到它们之后再爆发
		for hc in st.hand:
			if hc == card or not ctrl.can_play_card(hc.uid):
				continue
			if hc.get_effective_cost(st) == 0 and not hc.definition.is_x_cost:
				score -= 22.0
				break
			if hc.definition.id in ["bloodletting", "offering", "adrenaline", "seeing_red", "dominate", "expose", "tremble", "inflame"]:
				score -= 18.0
				break

	# C. 产费与免费过牌（强前置打开本回合选择面）
	if est_energy > 0:
		var net_e: int = est_energy - cost
		score += float(net_e) * 28.0 + 16.0
		if cid == "bloodletting" and p.get_status("rupture") > 0:
			score += 36.0 # 撕裂+放血黄金联动！
	if est_draw > 0:
		var draw_mult: float = 16.0 if st.hand.size() <= 5 else 8.0
		score += float(est_draw) * draw_mult

	# D. 能力牌（Power）尽早展开（在非致命危急时刻极高收益）
	if def.type == "power":
		var rem_turns_est: float = clampf(10.0 - float(st.turn_number) * 0.65, 2.0, 9.0)
		score += 32.0 + rem_turns_est * 5.0
		if needed_block >= p.hp:
			score -= 60.0 # 本回合不叠甲要暴毙时，先保命！

	# E. 精准按需格挡（挡致命/高伤高分，无铁壁联动时溢出格挡衰减）
	if est_block > 0:
		var useful_blk: int = mini(est_block, needed_block)
		var overflow_blk: int = maxi(0, est_block - useful_blk)
		var urgency: float = 3.2 if needed_block >= p.hp else (2.15 if needed_block > 0 else 0.35)
		score += float(useful_blk) * urgency
		if bool(ctx_info["block_synergy"]):
			score += float(overflow_blk) * 1.45
		else:
			score += float(overflow_blk) * 0.12

	# F. 伤害与持续输出（力量/小刀/剧毒/易伤/虚弱）
	score += float(total_real_dmg) * 1.65
	if est_poison > 0:
		score += float(est_poison) * 5.2 # 剧毒每回合持续跳伤极强
	if est_shivs > 0:
		var shiv_unit: float = 4.0 + float(p.get_status("strength") + p.get_status("accuracy"))
		score += float(est_shivs) * (shiv_unit * 1.7 + 3.0)
	if est_souls > 0:
		score += float(est_souls) * (14.0 + float(p.get_status("haunt") + p.get_status("devour_life")) * 6.0)
	if est_gen_cards > 0:
		var gen_bonus: float = 10.0 + float(p.get_status("arsenal") * 12 + p.get_status("pillar_of_creation") * 4)
		score += float(est_gen_cards) * gen_bonus
	if est_claw_scale > 0:
		score += float(est_claw_scale) * 4.5
	if est_orb_slots > 0:
		score += float(est_orb_slots) * (14.0 if not st.orbs.is_empty() else 6.0)
	score += est_utility_bonus
	if est_str > 0:
		score += float(est_str) * (16.0 if bool(ctx_info["has_multi_hit"]) else 11.5)
	if est_dex > 0:
		score += float(est_dex) * 11.0
	if est_vuln > 0:
		var v_bonus: float = 20.0 if int(ctx_info["playable_attacks"]) >= 1 else 9.0
		score += v_bonus
	if est_weak > 0:
		score += 18.0 if incoming >= 12 else 7.0
	if est_enemy_str_down > 0:
		score += float(est_enemy_str_down) * (9.0 if incoming >= 10 else 5.5)

	# F2. 三大新职业专属战术估值（充能球/集中、星星/铸造、奥斯提召唤/灾厄）
	if est_orbs > 0:
		score += float(est_orbs) * (15.0 + float(maxi(0, p.get_status("focus"))) * 4.0)
	if est_evoke > 0 and not st.orbs.is_empty():
		score += float(est_evoke) * (14.0 + float(maxi(0, p.get_status("focus"))) * 3.5)
	if est_focus > 0:
		score += float(est_focus) * (22.0 if not st.orbs.is_empty() else 12.0)
	if est_stars > 0:
		score += float(est_stars) * 16.0
	if est_forge > 0:
		score += float(est_forge) * 3.2
	if est_summon > 0:
		var osty_need: float = 4.6 if (not st.is_osty_alive() or incoming > p.block) else 3.0
		score += float(est_summon) * osty_need
	if est_doom > 0:
		var tgt_e_d: UnitState = st.enemies[best_target]
		var doom_mult: float = 4.2 if (tgt_e_d.get_status("doom") + est_doom >= tgt_e_d.hp) else 2.2
		score += float(est_doom) * doom_mult

	# F3. 标准模式二 v2 8大新规则玩具战术估值（让仿真AI真正玩懂透支/炸甲/边位/洗牌/炼金/赌约！）
	for eff_m2 in effects:
		if not (eff_m2 is Dictionary):
			continue
		var et_m2: String = str((eff_m2 as Dictionary).get("type", ""))
		match et_m2:
			"detonate_block":
				if p.block <= 0:
					score -= 80.0
				else:
					var det_dmg: float = float(p.block) * float((eff_m2 as Dictionary).get("mult", 1.5)) * float(alive_indices.size())
					if det_dmg >= float(st.enemies[best_target].hp):
						score += 120.0 + det_dmg * 2.0
					elif incoming > 8 and p.block >= incoming:
						score -= 25.0 # 若留着护甲能保命且炸不死敌人，不要盲目炸甲自杀
					else:
						score += det_dmg * 1.4
			"borrow_energy":
				score += float(int((eff_m2 as Dictionary).get("amount", 2))) * 22.0 - float(int((eff_m2 as Dictionary).get("debt", 1))) * 7.0
			"clear_debt":
				var cur_d: int = p.get_status("debt")
				score += float(cur_d) * 32.0 if cur_d > 0 else -18.0
			"play_leftmost_hand":
				if st.hand.size() > 1:
					var lc: CardInstance = st.hand[0] if st.hand[0] != card else st.hand[1]
					score += 24.0 + float(lc.get_effective_cost(st)) * 18.0
			"play_rightmost_hand":
				if st.hand.size() > 1:
					var rc: CardInstance = st.hand[st.hand.size() - 1] if st.hand[st.hand.size() - 1] != card else st.hand[st.hand.size() - 2]
					score += 24.0 + float(rc.get_effective_cost(st)) * 18.0
			"copy_edge_hand":
				if st.hand.size() > 1:
					score += 26.0
			"discount_adjacent_hand":
				if st.hand.size() > 1:
					score += 20.0
			"mill_draw_pile":
				score += 14.0 + (18.0 if st.draw_pile.size() <= 4 else 0.0)
			"force_shuffle":
				score += 22.0 if not st.discard_pile.is_empty() else -15.0
			"steal_enemy_intent_block":
				var inc_e: int = _enemy_single_incoming(st.enemies[best_target], st)
				score += float(inc_e) * 2.4 if inc_e > 0 else -12.0
			"steal_enemy_strength":
				score += 28.0
			"both_apply_status":
				score += 20.0
			"randomize_hand_costs", "discount_highest_cost_in_hand":
				score += 24.0 if st.hand.size() >= 3 else 4.0
			"discard_highest_and_damage":
				if st.hand.size() > 1:
					var max_c_h: int = 0
					for hc_s in st.hand:
						if hc_s != card:
							max_c_h = maxi(max_c_h, hc_s.get_effective_cost(st))
					score += float(max_c_h * int((eff_m2 as Dictionary).get("mult", 8))) * 1.9
			"exhaust_and_gain_cost_energy":
				if st.hand.size() > 1:
					score += 22.0

	# G. 消耗滤牌 & 弃牌联动估值（在 16 张含 6 废牌 + 抽 4 张下价值立显）
	if does_exhaust_hand:
		var exh_payoff: float = float(p.get_status("dark_embrace") * 12 + p.get_status("feel_no_pain") * 10)
		if int(ctx_info["junk_in_hand"]) > 0:
			score += 18.0 + exh_payoff
		elif cid in ["fiend_fire", "sever_soul"]:
			# 大烧手牌大招留到回合后半段，避免提前把好牌全烧光
			score -= 10.0 if st.hand.size() >= 4 and st.energy > cost else 0.0
	if does_discard_hand:
		score += float(int(ctx_info["discard_payoffs"])) * 24.0 + (8.0 if int(ctx_info["junk_in_hand"]) > 0 else 0.0)

	# H. 自伤防自杀保护（有撕裂时自伤反赚力量，但绝不自杀）
	if est_self_hp_loss > 0:
		if p.hp - est_self_hp_loss <= maxi(2, needed_block):
			score -= 90.0
		else:
			score -= float(est_self_hp_loss) * 1.8
			if p.get_status("rupture") > 0:
				score += 24.0

	# I. 0 费牌免费白嫖提权 & 费用效率归一化（保证 0 费前置、高费高质牌不吃亏）
	if cost == 0 and not def.is_x_cost:
		score += 14.0
	elif eff_cost > 0.0:
		score = score / pow(eff_cost, 0.35)

	# 兜底：若牌本身合法且无负面效果，给基础正分防止空过能量
	if score == 0.0 and est_self_hp_loss == 0:
		score = 4.0

	return {"score": score, "target": best_target}


func _enemy_single_incoming(enemy: UnitState, st: CombatState) -> int:
	var sum: int = 0
	var actions: Variant = enemy.current_intent.get("actions", [])
	if actions is Array:
		for act in actions:
			if act is Dictionary and str((act as Dictionary).get("type", "")) == "damage":
				var amt: int = int((act as Dictionary).get("amount", 0))
				var hits: int = maxi(1, int((act as Dictionary).get("hits", 1)))
				sum += DamageCalculator.calculate_attack_damage(amt, enemy, st.player, null, st) * hits
	return sum


func _resolve_hand_choice_ai(ctrl: CombatController) -> void:
	var pending: Dictionary = ctrl.state.pending_hand_choice
	var source: String = str(pending.get("choice_source", "hand"))
	var kind: String = str(pending.get("choice_kind", pending.get("kind", "discard")))
	var need: int = maxi(1, int(pending.get("select_count", 1)))
	var pool: Array[CardInstance] = ctrl.state.discard_pile if source == "discard" else (ctrl.state.draw_pile if source == "draw" else ctrl.state.hand)
	if pool.is_empty():
		ctrl.submit_hand_selections([])
		return

	var filter_type: String = str(pending.get("filter_type", ""))
	var filter_upg: bool = bool(pending.get("filter_upgradable", false))
	var filter_colorless: bool = bool(pending.get("filter_colorless", false))
	var scored: Array[Dictionary] = []
	for c in pool:
		if not filter_type.is_empty() and filter_type != "any" and c.definition.type != filter_type:
			continue
		if filter_upg and c.upgraded:
			continue
		if filter_colorless and not (c.definition.card_pool in ["neutral", "token"] or c.definition.id == "sovereign_blade"):
			continue
		var cid: String = c.definition.id
		var prio: float = 0.0
		if kind in ["exhaust", "exhaust_draw", "transform", "transform_draw"]:
			# 消耗或变形：最优先烧/变状态牌(灼伤/伤口) -> 哨卫或任意 on_self_exhausted 被动牌 -> 打击/防御 -> 低价值普通牌
			var has_self_exhaust_trig: bool = false
			for tr in c.definition.passive_rules:
				if str(tr.get("trigger", "")) == "on_self_exhausted":
					has_self_exhaust_trig = true
					break
			if c.definition.unplayable or cid in ["burn", "wound", "slimed", "dazed"]:
				prio = 150.0
			elif (cid == "sentinel" or has_self_exhaust_trig) and kind == "exhaust":
				prio = 135.0
			elif cid in BASIC_IDS:
				prio = 65.0
			elif c.definition.type == "power":
				prio = -40.0
			else:
				prio = 10.0 - float(c.definition.cost) * 2.0
		elif kind == "discard":
			# 弃牌：最优先弃反射/战术大师/任意 on_self_discarded 被动牌/奇巧牌触发神级收益 -> 状态牌 -> 打击/防御
			var has_self_discard_trig: bool = false
			for tr in c.definition.passive_rules:
				if str(tr.get("trigger", "")) == "on_self_discarded":
					has_self_discard_trig = true
					break
			if cid == "reflex" or cid == "tactician" or has_self_discard_trig:
				prio = 165.0
			elif c.definition.sly or c.definition.keywords.has("sly"):
				prio = 145.0
			elif c.definition.unplayable or cid in ["burn", "wound", "slimed", "dazed"]:
				prio = 95.0
			elif cid in BASIC_IDS:
				prio = 48.0
			else:
				prio = 8.0
		else:
			# 升级 / 复制 / 取回手牌 / 放回牌顶 / 技能连打：反向优先挑最贵最核心的非基础牌！
			if cid in BASIC_IDS or c.definition.unplayable:
				prio = -50.0
			else:
				prio = 30.0 + float(c.definition.cost) * 12.0 + (20.0 if c.definition.rarity in ["rare", "ancient"] else (10.0 if c.definition.rarity == "uncommon" else 0.0))
		scored.append({"uid": c.uid, "prio": prio})

	if scored.is_empty():
		for c in pool:
			scored.append({"uid": c.uid, "prio": 0.0})

	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["prio"]) > float(b["prio"])
	)
	var chosen: Array[int] = []
	for i in range(mini(need, scored.size())):
		chosen.append(int(scored[i]["uid"]))
	ctrl.submit_hand_selections(chosen)


func _write_output(out_path: String, num_decks: int, seed_base: int, elapsed_ms: int) -> void:
	var payload: Dictionary = {
		"meta": {
			"decks_simulated": num_decks,
			"battles_simulated": num_decks * BENCHMARKS.size(),
			"deck_size": 6 + DECK_CONSTRUCTED_COUNT,
			"constructed_cards_per_deck": DECK_CONSTRUCTED_COUNT,
			"base_turn_draw": BASE_TURN_DRAW,
			"seed_base": seed_base,
			"elapsed_ms": elapsed_ms
		},
		"benchmarks": _bench_totals,
		"pool_ids": _pool_ids,
		"base_ids": _base_ids,
		"card_stats": _card_stats,
		"pair_n": _pair_n,
		"pair_wins": _pair_wins,
		"pair_score": _pair_score,
		"win_deck_count": _win_deck_count,
		"win_base_n": _win_base_n,
		"win_base_pair": _win_base_pair,
		"winning_decks": _winning_decks
	}
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f == null:
		printerr("[sim] 无法写出分片结果: %s" % out_path)
		return
	f.store_string(JSON.stringify(payload))
	f.close()
	print("[sim] 写出完成 -> %s (耗时 %.1fs, %d 套牌 / %d 场真战)" % [out_path, float(elapsed_ms) / 1000.0, num_decks, num_decks * BENCHMARKS.size()])
