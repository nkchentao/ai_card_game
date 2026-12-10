extends SceneTree

## 逐回合战斗轨迹采集器（为 PyTorch 神经爽感评估模型 Neural Fun Critic 提供高质量时序过程+结果训练与盲测样本）
## 支持情景（Cohort）：
##   正样本（高关联高爽感 STS2 单职业）：pos_ironclad / pos_silent / pos_defect / pos_regent / pos_necrobinder
##   负样本（4类退化无聊模式）：
##     neg_diluted     - 跨5职业无协同乱混大杂烩（模拟“牌和牌之间关联不大”）
##     neg_vanilla     - 剥离规则联动/能力引擎的纯数值白板（模拟“没有化学反应”）
##     neg_overpowered - 玩家开局+4力+4敏+1能无脑平推（模拟“毫无悬念收菜”）
##     neg_slog        - 敌血×1.75拖沓刮痧（模拟“打得很累无爆发”）
##   盲测待评估池：
##     eval_mode2      - 标准模式二原创卡池
##     eval_mode1_open - 标准模式一跨职业开放构筑
##
## 运行方式：
##   godot --headless --path game -s res://tools/collect_combat_trajectories.gd -- --mode=train_and_eval --battles=120 --seed=202601 --out=/tmp/traj_0.jsonl

const MAX_TURNS: int = 20
const MAX_PLAYS_PER_TURN: int = 35
const PLAYER_START_HP: int = 80

const BENCH_ENCOUNTERS: Array[Dictionary] = [
	{"id": "e1_parasite", "tier": "normal", "enemies": ["phrog_parasite"]},
	{"id": "e2_raiders", "tier": "normal", "enemies": ["assassin_ruby_raider", "axe_ruby_raider", "crossbow_ruby_raider"]},
	{"id": "e3_effigy", "tier": "elite", "enemies": ["bygone_effigy"]},
	{"id": "e4_beast", "tier": "boss", "enemies": ["ceremonial_beast"]},
	{"id": "e5_milli", "tier": "elite", "enemies": ["decimillipede_front", "decimillipede_middle", "decimillipede_back"]},
	{"id": "e6_aeon", "tier": "boss", "enemies": ["aeonglass"]}
]

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _pools_by_key: Dictionary = {} # key -> Array[CardDefinition]
var _vanilla_pool: Array[CardDefinition] = []
var _complex_sts2_pool: Array[CardDefinition] = [] # STS2 自身最高认知复杂度 Top-25% 牌池（构造 neg_bloated_complex）
var _all_sts2_pool: Array[CardDefinition] = []
var _mode2_pool: Array[CardDefinition] = []
var _synergy_mode1: CardSynergyService = null
var _synergy_mode2: CardSynergyService = null
var _cog_cache: Dictionary = {} # card_id -> Dictionary(chunks, atom_actions, cond_dyn, chars, simple1, bloat3, kw_cnt)


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var run_mode: String = "train_and_eval" # train_and_eval | eval_mode2
	var battles_per_cohort: int = 80
	var seed_base: int = 20261210
	var out_path: String = "/tmp/traj_0.jsonl"

	for a in args:
		if a.begins_with("--mode="):
			run_mode = a.substr(7).strip_edges().to_lower()
		elif a.begins_with("--battles="):
			battles_per_cohort = maxi(8, int(a.substr(10)))
		elif a.begins_with("--seed="):
			seed_base = int(a.substr(7))
		elif a.begins_with("--out="):
			out_path = a.substr(6)

	var t0: int = Time.get_ticks_msec()
	_card_db = CardDatabase.new()
	if not _card_db.load_default_data():
		printerr("[traj] CardDatabase 加载失败")
		quit(1)
		return
	_enemy_db = EnemyDatabase.new()
	if not _enemy_db.load_default_data():
		printerr("[traj] EnemyDatabase 加载失败")
		quit(1)
		return

	_synergy_mode1 = CardSynergyService.new()
	_synergy_mode1.load_from_file()
	_synergy_mode2 = CardSynergyService.new()
	_synergy_mode2.load_from_file(CardSynergyService.MODE2_CLUSTER_PATH)
	_prepare_pools()

	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f == null:
		printerr("[traj] 无法打开输出文件: %s" % out_path)
		quit(1)
		return

	var rng := SeededRNG.new(seed_base)
	var ctrl := CombatController.new(_card_db, _enemy_db)
	var written: int = 0

	var plan: Array[Dictionary] = []
	if run_mode == "eval_mode2":
		plan = [
			{"cohort": "eval_mode2", "count": battles_per_cohort * 2}
		]
	else:
		# 训练 + 全盲测：正样本 5 职业均衡 + 5 类退化负样本均衡（含第 5 类：复杂劝退 neg_bloated_complex） + 模式一/二待测
		var pos_each: int = maxi(12, int(float(battles_per_cohort) * 0.72))
		var neg_each: int = maxi(14, int(float(battles_per_cohort) * 0.72))
		plan = [
			{"cohort": "pos_ironclad", "count": pos_each},
			{"cohort": "pos_silent", "count": pos_each},
			{"cohort": "pos_defect", "count": pos_each},
			{"cohort": "pos_regent", "count": pos_each},
			{"cohort": "pos_necrobinder", "count": pos_each},
			{"cohort": "neg_diluted", "count": neg_each},
			{"cohort": "neg_vanilla", "count": neg_each},
			{"cohort": "neg_overpowered", "count": neg_each},
			{"cohort": "neg_slog", "count": neg_each},
			{"cohort": "neg_bloated_complex", "count": neg_each},
			{"cohort": "eval_mode1_open", "count": battles_per_cohort},
			{"cohort": "eval_mode2", "count": battles_per_cohort * 2}
		]

	for item in plan:
		var cohort: String = str(item["cohort"])
		var cnt: int = int(item["count"])
		for bi in range(cnt):
			var traj: Dictionary = _sample_one_trajectory(ctrl, rng, cohort, seed_base + written * 97 + bi * 13 + 7)
			if not traj.is_empty():
				f.store_line(JSON.stringify(traj))
				written += 1

	f.close()
	print("[traj] 采集完成 mode=%s 条数=%d 耗时=%dms -> %s" % [run_mode, written, Time.get_ticks_msec() - t0, out_path])
	quit(0)


func _prepare_pools() -> void:
	for k in ["ironclad", "silent", "defect", "regent", "necrobinder"]:
		_pools_by_key[k] = []
	for def in _card_db.get_all_cards():
		if def.rarity in ["starter", "basic", "status", "token"]:
			continue
		var p: String = def.get_card_pool()
		if p == "mode2":
			_mode2_pool.append(def)
			continue
		if p in ["ironclad", "silent", "defect", "regent", "necrobinder"]:
			(_pools_by_key[p] as Array).append(def)
			_all_sts2_pool.append(def)
			if _is_vanilla_linear_card(def):
				_vanilla_pool.append(def)
			var prof: Dictionary = _get_card_cog_profile(def)
			if float(prof["chunks"]) >= 3.85 or (bool(prof["bloat3"]) and float(prof["chunks"]) >= 3.5):
				_complex_sts2_pool.append(def)


func _is_vanilla_linear_card(def: CardDefinition) -> bool:
	if def.type == "power" or def.sly:
		return false
	for eff in def.effects:
		if not (eff is Dictionary):
			continue
		var et: String = str((eff as Dictionary).get("type", ""))
		if et in ["register_rule", "conditional", "channel_orb", "evoke_orb", "forge", "summon_osty", "borrow_energy", "detonate_block", "multiply_status", "trigger_poison", "spread_debuffs"]:
			return false
		if (eff as Dictionary).get("amount", 0) is Dictionary:
			return false
	return def.type in ["attack", "skill"]


func _sample_one_trajectory(ctrl: CombatController, rng: SeededRNG, cohort: String, bseed: int) -> Dictionary:
	var deck: Array[String] = []
	var allowed_pools: Array[String] = CardSynergyService.STANDARD_ALLOWED_POOLS.duplicate()
	var bonuses: Dictionary = {"max_energy": 3, "start_strength": 0, "start_dexterity": 0, "bonus_draw": 0}
	var enemy_hp_mult: float = 1.0

	if cohort.begins_with("pos_"):
		var cls_key: String = cohort.substr(4)
		allowed_pools = [cls_key]
		deck = _draft_cohesive_deck(rng, _pools_by_key.get(cls_key, []), 12, true)
	elif cohort == "neg_diluted":
		# 关联割裂负样本：无协同纯随机从全 5 职业大杂烩池抓牌
		deck = _build_random_diluted_deck(rng, _all_sts2_pool, 12)
	elif cohort == "neg_vanilla":
		# 无聊线性白板负样本：仅用无规则引擎、无条件连锁的纯数值直伤直盾牌
		deck = _build_random_diluted_deck(rng, _vanilla_pool, 10)
	elif cohort == "neg_overpowered":
		# 无脑超模平推负样本：单职业卡组 + 玩家自带 +4 力 +4 敏 +1 能量
		var cls_list: Array[String] = ["ironclad", "silent", "defect", "regent", "necrobinder"]
		var pick_c: String = cls_list[rng.randi_range(0, cls_list.size() - 1)]
		allowed_pools = [pick_c]
		deck = _draft_cohesive_deck(rng, _pools_by_key.get(pick_c, []), 12, true)
		bonuses["start_strength"] = 4
		bonuses["start_dexterity"] = 4
		bonuses["max_energy"] = 4
	elif cohort == "neg_slog":
		# 刮痧折磨负样本：低攻击成长白板 + 敌人血量 ×1.75
		deck = _build_random_diluted_deck(rng, _vanilla_pool, 10)
		enemy_hp_mult = 1.75
	elif cohort == "neg_bloated_complex":
		# 过度复杂劝退负样本（纯取自 STS2 自身最复杂 Top-25% 高门槛牌，依然有协同与正常胜率，但每张牌机制臃肿/认知负荷爆表！）
		deck = _draft_cohesive_deck(rng, _complex_sts2_pool, 12, true, false)
	elif cohort == "eval_mode1_open":
		deck = _draft_via_reward_service(rng, CardSynergyService.STANDARD_ALLOWED_POOLS, _synergy_mode1, 12)
	elif cohort == "eval_mode2":
		allowed_pools = CardSynergyService.MODE2_ALLOWED_POOLS.duplicate()
		deck = _draft_via_reward_service(rng, CardSynergyService.MODE2_ALLOWED_POOLS, _synergy_mode2, 12)
	else:
		return {}

	if deck.is_empty():
		return {}

	var enc: Dictionary = BENCH_ENCOUNTERS[rng.randi_range(0, BENCH_ENCOUNTERS.size() - 1)]
	var eids: Array[String] = []
	for e in enc["enemies"]:
		eids.append(str(e))

	bonuses["allowed_card_pools"] = allowed_pools
	bonuses["encounter_tier"] = str(enc["tier"])
	var deck_bus_conc: float = _calc_deck_bus_concentration(deck)
	var deck_cog: Dictionary = _calc_deck_cognitive_summary(deck)

	ctrl.start_combat(deck, eids, bseed, "评测者", 3, PLAYER_START_HP, PLAYER_START_HP, bonuses)
	var st: CombatState = ctrl.state
	if enemy_hp_mult > 1.01:
		for e in st.enemies:
			e.max_hp = int(round(float(e.max_hp) * enemy_hp_mult))
			e.hp = e.max_hp

	var init_enemy_hp: int = 0
	for e in st.enemies:
		init_enemy_hp += e.max_hp

	var turns_seq: Array[Array] = []
	var turn_summaries: Array[String] = []
	var total_chain_events: int = 0
	var peak_turn_out: float = 0.0
	var peak_chain_depth: int = 0
	var sum_hand_assoc: float = 0.0
	var sum_turn_elegance: float = 0.0
	var clutch_turns: int = 0
	var clunky_turns: int = 0
	var early_out_sum: float = 0.0
	var early_turns: int = 0
	var late_out_sum: float = 0.0
	var late_turns: int = 0

	var turn_guard: int = 0
	while not st.is_combat_over() and turn_guard < MAX_TURNS:
		turn_guard += 1
		var cur_turn: int = st.turn_number
		var enemy_hp_before: int = 0
		var incoming_start: int = 0
		for e in st.enemies:
			enemy_hp_before += maxi(0, e.hp)
			if e.is_targetable():
				incoming_start += _enemy_incoming(e, st)

		var player_hp_before: int = st.player.hp
		var blk_before: int = st.player.block
		var hand_sz_start: int = st.hand.size()

		# 1. 手牌关联激活图密度 + 人类工作记忆认知负荷（Sweller CLT / Cowan 4±1 / Rosewater NWO）
		var assoc_info: Dictionary = _calc_hand_associative_density(st.hand)
		var hand_assoc_density: float = float(assoc_info["density"])
		var hand_assoc_pairs: float = float(assoc_info["pairs"])
		sum_hand_assoc += hand_assoc_density
		var hand_cog: Dictionary = _calc_hand_cognitive_load(st.hand, cur_turn)

		var plays: int = 0
		var chain_events_turn: int = 0
		var max_card_chain: int = 0
		var extra_draw_turn: int = 0
		var extra_eng_turn: int = 0
		var status_inter_turn: int = 0
		var linear_exp_turn: float = 0.0
		var order_bonus_hits: int = 0
		var played_chunks_sum: float = 0.0
		var played_names: Array[String] = []

		while st.phase == CombatState.Phase.PLAYER_TURN and not st.is_combat_over() and plays < MAX_PLAYS_PER_TURN:
			var move: Dictionary = _choose_smart_move(ctrl)
			if move.is_empty():
				break
			var cid_uid: int = int(move["uid"])
			var tgt_idx: int = int(move["target"])
			var pcard: CardInstance = null
			var hand_idx: int = -1
			for hi in range(st.hand.size()):
				if st.hand[hi].uid == cid_uid:
					pcard = st.hand[hi]
					hand_idx = hi
					break
			if pcard != null:
				played_names.append(pcard.get_display_name())
				linear_exp_turn += _estimate_linear_card_value(pcard, st)
				played_chunks_sum += float(_get_card_cog_profile(pcard.definition)["chunks"])
				if _is_order_sensitive_play(pcard, hand_idx, st, tgt_idx):
					order_bonus_hits += 1
				if pcard.get_effective_cost(st) == 0 and not pcard.definition.is_x_cost:
					extra_eng_turn += 1

			var evs: Array[Dictionary] = ctrl.play_card(cid_uid, tgt_idx)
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
				evs.append_array(ctrl.submit_hand_selection(_pick_smart_hand_choice(cpile, ckind, st)))

			# 解析本张牌引发的真实因果连锁事件数（A -> 触发 B -> 触发 C）
			var card_chains: int = 0
			for ev in evs:
				var et: String = str(ev.get("type", ""))
				if et in ["rule_triggered", "relic_triggered", "orb_evoked", "orb_channeled", "blade_forged", "osty_summoned", "card_generated", "card_exhausted", "card_discarded", "sly_triggered"]:
					card_chains += 1
				elif et == "damage_dealt" and str(ev.get("source_id", "")) in ["poison", "thorns", "strangle", "sleight_of_flesh", "orb", "relic"]:
					card_chains += 1
				elif et == "card_drawn":
					extra_draw_turn += 1
				elif et == "energy_changed" and int(ev.get("delta", 0)) > 0:
					extra_eng_turn += int(ev.get("delta", 0))
				elif et == "status_changed":
					status_inter_turn += 1
			chain_events_turn += card_chains
			if card_chains > max_card_chain:
				max_card_chain = card_chains
			plays += 1

		var enemy_hp_after_player: int = 0
		for e in st.enemies:
			enemy_hp_after_player += maxi(0, e.hp)
		var dmg_player_phase: int = maxi(0, enemy_hp_before - enemy_hp_after_player)
		var blk_gained_turn: int = maxi(0, st.player.block - blk_before)

		var dot_dmg_end: int = 0
		if not st.is_combat_over() and st.phase == CombatState.Phase.PLAYER_TURN:
			var end_evs: Array[Dictionary] = ctrl.end_player_turn()
			for ev in end_evs:
				var et2: String = str(ev.get("type", ""))
				if et2 == "damage_dealt" and str(ev.get("target_id", "")) != "player":
					dot_dmg_end += int(ev.get("raw_amount", 0))
					chain_events_turn += 1
				elif et2 in ["rule_triggered", "orb_evoked"]:
					chain_events_turn += 1

		var enemy_hp_end: int = 0
		for e in st.enemies:
			enemy_hp_end += maxi(0, e.hp)

		var actual_out: float = float(dmg_player_phase + dot_dmg_end) + float(blk_gained_turn) * 0.7
		var syn_amp: float = (actual_out / maxf(8.0, linear_exp_turn)) - 1.0 if plays > 0 else 0.0
		var threat_ratio: float = float(incoming_start) / float(maxi(1, player_hp_before))
		var hp_lost_turn: int = maxi(0, player_hp_before - st.player.hp)
		var dmg_mit_ratio: float = clampf(1.0 - float(hp_lost_turn) / float(maxi(1, incoming_start)), 0.0, 1.0) if incoming_start > 0 else 0.0
		var is_clutch: float = 0.0
		if incoming_start >= maxi(14, int(float(player_hp_before) * 0.35)):
			if st.phase == CombatState.Phase.VICTORY or (st.player.hp > 0 and dmg_mit_ratio >= 0.65):
				is_clutch = 1.0
				clutch_turns += 1
		var is_clunk: float = 1.0 if (not st.is_combat_over() and (plays == 0 or (st.energy >= 1 and plays <= 1 and st.hand.size() >= 2))) else 0.0
		if is_clunk > 0.5:
			clunky_turns += 1

		total_chain_events += chain_events_turn
		if actual_out > peak_turn_out:
			peak_turn_out = actual_out
		if max_card_chain > peak_chain_depth:
			peak_chain_depth = max_card_chain
		if cur_turn <= 2:
			early_out_sum += actual_out
			early_turns += 1
		elif cur_turn >= 4:
			late_out_sum += actual_out
			late_turns += 1

		# Browne/Burgun 优雅度效率比 = 涌现深度 / 所打卡牌平均复杂度
		var played_avg_chunks: float = played_chunks_sum / float(maxi(1, plays)) if plays > 0 else float(hand_cog["avg_chunks"])
		var turn_depth: float = float(chain_events_turn) * 0.40 + maxf(0.0, syn_amp) * 1.40 + float(order_bonus_hits) * 0.35
		var turn_elegance: float = clampf(turn_depth / maxf(1.5, played_avg_chunks), 0.0, 3.0)
		sum_turn_elegance += turn_elegance

		# 30 维逐回合神经特征向量（前 22 维为激励与战斗过程，后 8 维为人类认知负荷/优雅度/NWO/上手阻力）
		var feat: Array[float] = [
			snappedf(float(cur_turn) / 12.0, 0.001),
			snappedf(float(hand_sz_start) / 10.0, 0.001),
			snappedf(hand_assoc_density, 0.001),
			snappedf(minf(2.0, hand_assoc_pairs / 6.0), 0.001),
			snappedf(deck_bus_conc, 0.001),
			snappedf(minf(3.0, float(chain_events_turn) / 8.0), 0.001),
			snappedf(minf(3.0, float(chain_events_turn) / float(maxi(1, plays))), 0.001),
			snappedf(minf(3.0, float(max_card_chain) / 6.0), 0.001),
			snappedf(minf(2.5, float(plays) / 8.0), 0.001),
			snappedf(minf(2.5, float(extra_draw_turn) / 6.0), 0.001),
			snappedf(minf(2.5, float(extra_eng_turn) / 6.0), 0.001),
			snappedf(minf(3.0, float(status_inter_turn) / 10.0), 0.001),
			snappedf(minf(3.0, linear_exp_turn / 60.0), 0.001),
			snappedf(minf(4.0, actual_out / 60.0), 0.001),
			snappedf(clampf(syn_amp, -1.0, 4.0), 0.001),
			snappedf(minf(2.5, threat_ratio), 0.001),
			snappedf(dmg_mit_ratio, 0.001),
			is_clutch,
			snappedf(float(maxi(0, st.player.hp)) / float(maxi(1, st.player.max_hp)), 0.001),
			snappedf(float(enemy_hp_end) / float(maxi(1, init_enemy_hp)), 0.001),
			is_clunk,
			snappedf(minf(1.0, float(order_bonus_hits) / float(maxi(1, plays))), 0.001),
			# --- v2 新增 8 维人类认知负荷与优雅度通道 (22..29) ---
			snappedf(minf(2.0, float(hand_cog["avg_chunks"]) / 5.0), 0.001),
			snappedf(minf(2.5, float(hand_cog["total_load"]) / 20.0), 0.001),
			snappedf(float(hand_cog["overload"]), 0.001),
			snappedf(float(hand_cog["bloat3_ratio"]), 0.001),
			snappedf(float(hand_cog["simple1_ratio"]), 0.001),
			snappedf(minf(2.0, float(hand_cog["avg_chars"]) / 30.0), 0.001),
			snappedf(turn_elegance, 0.001),
			snappedf(float(hand_cog["onboarding_friction"]), 0.001)
		]
		turns_seq.append(feat)
		if turn_summaries.size() < 8:
			turn_summaries.append("T%d(关联%.2f,负荷%.1f,优雅%.2f,连锁%d,产出%.0f):%s" % [cur_turn, hand_assoc_density, float(hand_cog["avg_chunks"]), turn_elegance, chain_events_turn, actual_out, "+".join(played_names.slice(0, 6))])

	var n_turns: int = maxi(1, turns_seq.size())
	var won_f: float = 1.0 if st.phase == CombatState.Phase.VICTORY else 0.0
	var end_hp_pct: float = float(maxi(0, st.player.hp)) / float(maxi(1, st.player.max_hp))
	var early_avg: float = early_out_sum / float(maxi(1, early_turns))
	var late_avg: float = late_out_sum / float(maxi(1, late_turns)) if late_turns > 0 else early_avg
	var growth_ratio: float = clampf(late_avg / maxf(10.0, early_avg), 0.2, 4.0)

	var outcome_vec: Array[float] = [
		won_f,
		snappedf(end_hp_pct, 0.001),
		snappedf(float(n_turns) / 14.0, 0.001),
		snappedf(minf(4.0, peak_turn_out / 80.0), 0.001),
		snappedf(minf(3.0, float(peak_chain_depth) / 6.0), 0.001),
		snappedf(minf(3.0, float(total_chain_events) / float(n_turns) / 5.0), 0.001),
		snappedf(sum_hand_assoc / float(n_turns), 0.001),
		snappedf(growth_ratio / 2.0, 0.001),
		snappedf(minf(2.0, float(clutch_turns) / 3.0), 0.001),
		snappedf(float(clunky_turns) / float(n_turns), 0.001),
		# --- v2 新增 6 维整套卡组认知负荷、NWO 阶梯与优雅度摘要 (10..15) ---
		snappedf(minf(2.0, float(deck_cog["avg_chunks"]) / 5.0), 0.001),
		snappedf(minf(2.0, float(deck_cog["common_nwo_bloat"])), 0.001),
		snappedf(float(deck_cog["simple1_ratio"]), 0.001),
		snappedf(float(deck_cog["bloat3_ratio"]), 0.001),
		snappedf(minf(2.0, float(deck_cog["avg_chars"]) / 30.0), 0.001),
		snappedf(sum_turn_elegance / float(n_turns), 0.001)
	]

	return {
		"cohort": cohort,
		"enc": str(enc["id"]),
		"turns": turns_seq,
		"outcome": outcome_vec,
		"sample_log": " | ".join(turn_summaries)
	}


## ==================== 关联密度 & 总线集中度 & 线性基线计算 ====================

func _calc_hand_associative_density(hand: Array[CardInstance]) -> Dictionary:
	## 衡量起手手牌中非基础牌两两之间的“肉眼可见关联密度”（共享机制标签或明确燃料-扳机咬合）
	var non_basic: Array[CardDefinition] = []
	for ci in hand:
		var id0: String = ci.definition.id.trim_suffix("+")
		if id0 in ["strike", "defend", "strike_ironclad", "defend_ironclad", "strike_silent", "defend_silent", "strike_defect", "defend_defect", "strike_regent", "defend_regent", "strike_necrobinder", "defend_necrobinder"]:
			continue
		non_basic.append(ci.definition)
	var m: int = non_basic.size()
	if m < 2:
		return {"density": 0.0, "pairs": 0.0}
	var linked: int = 0
	var total_pairs: int = 0
	for i in range(m):
		for j in range(i + 1, m):
			total_pairs += 1
			if _are_cards_visibly_linked(non_basic[i], non_basic[j]):
				linked += 1
	return {
		"density": float(linked) / float(maxi(1, total_pairs)),
		"pairs": float(linked)
	}


func _are_cards_visibly_linked(a: CardDefinition, b: CardDefinition) -> bool:
	# 1. 共享非泛用机制标签（如同属 exhaust / discard / sly / poison / block / self_damage / vulnerable / orb / shiv / starlight / osty / debt / edge / tempo）
	for tg in a.mechanic_tags:
		if tg != "common" and b.mechanic_tags.has(tg):
			return true
	# 2. 明确衍生牌咬合（火种/灰烬/小刀/灵魂）或奇巧与弃牌咬合
	if (a.sly and b.mechanic_tags.has("discard")) or (b.sly and a.mechanic_tags.has("discard")):
		return true
	if (a.exhaust_self and b.mechanic_tags.has("exhaust")) or (b.exhaust_self and a.mechanic_tags.has("exhaust")):
		return true
	if (a.cost == 0 and b.mechanic_tags.has("zero_cost")) or (b.cost == 0 and a.mechanic_tags.has("zero_cost")):
		return true
	return false


func _calc_deck_bus_concentration(deck: Array[String]) -> float:
	## Herfindahl 集中度指数：测量非基础牌的机制标签有多集中在少数共享总线上（越集中说明卡组越成体系、关联感越强！）
	var cnt: Dictionary = {}
	var tot: int = 0
	for raw in deck:
		var cid: String = raw.trim_suffix("+")
		if cid in ["strike", "defend"]:
			continue
		var d: CardDefinition = _card_db.get_card(cid)
		if d == null:
			continue
		for tg in d.mechanic_tags:
			if tg == "common":
				continue
			cnt[tg] = int(cnt.get(tg, 0)) + 1
			tot += 1
	if tot <= 0:
		return 0.0
	var hhi: float = 0.0
	for k in cnt.keys():
		var p: float = float(cnt[k]) / float(tot)
		hhi += p * p
	return clampf(hhi * 2.2, 0.0, 1.0)


func _estimate_linear_card_value(c: CardInstance, st: CombatState) -> float:
	## 估算单卡“不靠联动、纯线性朴素面板”的期望输出+防御（用于计算神经 RPE 惊喜增益）
	var effs: Array = c.definition.get_effects(c.is_effectively_upgraded(st))
	var val: float = 0.0
	for eff in effs:
		if not (eff is Dictionary):
			continue
		var ed: Dictionary = eff
		var et: String = str(ed.get("type", ""))
		if et == "damage":
			var raw_a: Variant = ed.get("amount", 6)
			var raw_h: Variant = ed.get("hits", 1)
			var a_i: int = int(raw_a) if not (raw_a is Dictionary) else 6
			var h_i: int = maxi(1, int(raw_h)) if not (raw_h is Dictionary) else 1
			val += float(a_i * h_i)
		elif et == "block":
			var raw_b: Variant = ed.get("amount", 5)
			var b_i: int = int(raw_b) if not (raw_b is Dictionary) else 5
			val += float(b_i) * 0.7
	return maxf(4.0, val)


func _is_order_sensitive_play(c: CardInstance, hand_idx: int, st: CombatState, tgt_idx: int) -> bool:
	var def: CardDefinition = c.definition
	if def.type == "power":
		return true
	if (hand_idx == 0 or hand_idx == st.hand.size() - 1) and def.mechanic_tags.has("edge"):
		return true
	if not st.last_played_type.is_empty() and def.type != st.last_played_type and def.mechanic_tags.has("tempo"):
		return true
	if tgt_idx >= 0 and tgt_idx < st.enemies.size():
		var e: UnitState = st.enemies[tgt_idx]
		if def.type == "attack" and (e.get_status("vulnerable") > 0 or st.player.get_status("vigor") > 0 or st.player.get_status("next_card_double") > 0):
			return true
	if st.player.block >= 10 and def.mechanic_tags.has("block") and def.type == "attack":
		return true
	return false


## ==================== 人类认知负荷 / NWO 复杂度阶梯 / 优雅度计算（Sweller CLT + Cowan 4±1 + Rosewater NWO） ====================

func _get_card_cog_profile(def: CardDefinition) -> Dictionary:
	if def == null:
		return {"chunks": 1.0, "atom_actions": 1, "cond_dyn": 0, "chars": 6, "simple1": true, "bloat3": false, "kw_cnt": 0}
	if _cog_cache.has(def.id):
		return _cog_cache[def.id]
	var atom_actions: int = 0
	var cond_dyn: int = 0
	for eff in def.effects:
		if not (eff is Dictionary):
			continue
		var ed: Dictionary = eff
		var et: String = str(ed.get("type", ""))
		if et == "conditional":
			cond_dyn += 1
			var subs: Variant = ed.get("then_actions", [])
			if subs is Array:
				atom_actions += maxi(1, (subs as Array).size())
			else:
				atom_actions += 1
		elif et == "register_rule":
			atom_actions += 1
			var rconds: Variant = ed.get("conditions", [])
			if rconds is Array and not (rconds as Array).is_empty():
				cond_dyn += 1
			var racts: Variant = ed.get("actions", [])
			if racts is Array and (racts as Array).size() > 1:
				atom_actions += (racts as Array).size() - 1
		else:
			atom_actions += 1
			if (ed.get("amount", 0) is Dictionary) or (ed.get("hits", 1) is Dictionary) or (ed.get("count", 1) is Dictionary):
				cond_dyn += 1
	if not def.cost_modifiers.is_empty():
		cond_dyn += def.cost_modifiers.size()
	if not def.play_conditions.is_empty():
		cond_dyn += def.play_conditions.size()
	if not def.passive_rules.is_empty():
		atom_actions += def.passive_rules.size()
	var kw_cnt: int = def.keywords.size() + (1 if def.sly else 0) + (1 if def.exhaust_self else 0)
	var clean_desc: String = def.description_template.replace("{damage}", "10").replace("{block}", "10").replace(" ", "")
	var chars: int = clean_desc.length()
	var chunks: float = float(atom_actions) + float(cond_dyn) * 1.45 + float(kw_cnt) * 0.32 + float(chars) / 22.0
	var simple1: bool = (atom_actions <= 1 and cond_dyn == 0)
	var bloat3: bool = (atom_actions >= 3 or (atom_actions >= 2 and cond_dyn >= 1))
	var prof: Dictionary = {
		"chunks": chunks,
		"atom_actions": atom_actions,
		"cond_dyn": cond_dyn,
		"chars": chars,
		"simple1": simple1,
		"bloat3": bloat3,
		"kw_cnt": kw_cnt
	}
	_cog_cache[def.id] = prof
	return prof


func _calc_hand_cognitive_load(hand: Array[CardInstance], cur_turn: int) -> Dictionary:
	var n_non_basic: int = 0
	var sum_chunks: float = 0.0
	var sum_chars: float = 0.0
	var n_bloat3: int = 0
	var n_simple1: int = 0
	var unique_concepts: Dictionary = {}
	for ci in hand:
		var id0: String = ci.definition.id.trim_suffix("+")
		if id0 in ["strike", "defend", "strike_ironclad", "defend_ironclad", "strike_silent", "defend_silent", "strike_defect", "defend_defect", "strike_regent", "defend_regent", "strike_necrobinder", "defend_necrobinder"]:
			continue
		var p: Dictionary = _get_card_cog_profile(ci.definition)
		n_non_basic += 1
		sum_chunks += float(p["chunks"])
		sum_chars += float(p["chars"])
		if bool(p["bloat3"]):
			n_bloat3 += 1
		if bool(p["simple1"]):
			n_simple1 += 1
		for kw in ci.definition.keywords:
			unique_concepts["kw:" + str(kw)] = true
		if ci.definition.sly:
			unique_concepts["kw:sly"] = true
		if int(p["cond_dyn"]) > 0:
			unique_concepts["cond:" + ci.definition.id] = true
		if ci.definition.type == "power":
			unique_concepts["pwr:" + ci.definition.id] = true
	if n_non_basic <= 0:
		return {"avg_chunks": 1.6, "total_load": 4.0, "overload": 0.0, "bloat3_ratio": 0.0, "simple1_ratio": 1.0, "avg_chars": 10.0, "onboarding_friction": 0.0}
	var avg_chunks: float = sum_chunks / float(n_non_basic)
	# Cowan 4±1 工作记忆容量阈值：当手牌非基础牌平均认知组块 > 3.35 时开始产生认知过载疲劳
	var overload: float = clampf((avg_chunks - 3.35) / 1.45, 0.0, 2.0)
	var onboarding: float = clampf(float(unique_concepts.size()) / 6.0, 0.0, 2.0) if cur_turn <= 2 else 0.0
	return {
		"avg_chunks": avg_chunks,
		"total_load": sum_chunks,
		"overload": overload,
		"bloat3_ratio": float(n_bloat3) / float(n_non_basic),
		"simple1_ratio": float(n_simple1) / float(n_non_basic),
		"avg_chars": sum_chars / float(n_non_basic),
		"onboarding_friction": onboarding
	}


func _calc_deck_cognitive_summary(deck: Array[String]) -> Dictionary:
	var n_non_basic: int = 0
	var sum_chunks: float = 0.0
	var sum_chars: float = 0.0
	var n_simple1: int = 0
	var n_bloat3: int = 0
	var c_cnt: int = 0
	var c_actions_sum: float = 0.0
	var c_cond_cnt: int = 0
	var c_bloat_cnt: int = 0
	for raw in deck:
		var cid: String = raw.trim_suffix("+")
		if cid in ["strike", "defend", "strike_ironclad", "defend_ironclad", "strike_silent", "defend_silent", "strike_defect", "defend_defect", "strike_regent", "defend_regent", "strike_necrobinder", "defend_necrobinder"]:
			continue
		var d: CardDefinition = _card_db.get_card(cid)
		if d == null:
			continue
		var p: Dictionary = _get_card_cog_profile(d)
		n_non_basic += 1
		sum_chunks += float(p["chunks"])
		sum_chars += float(p["chars"])
		if bool(p["simple1"]):
			n_simple1 += 1
		if bool(p["bloat3"]):
			n_bloat3 += 1
		if d.rarity == "common":
			c_cnt += 1
			c_actions_sum += float(p["atom_actions"])
			if int(p["cond_dyn"]) > 0:
				c_cond_cnt += 1
			if bool(p["bloat3"]):
				c_bloat_cnt += 1
	if n_non_basic <= 0:
		return {"avg_chunks": 1.6, "common_nwo_bloat": 0.0, "simple1_ratio": 1.0, "bloat3_ratio": 0.0, "avg_chars": 10.0}
	var c_nwo: float = 0.0
	if c_cnt > 0:
		# Mark Rosewater NWO 白卡低复杂度红线：STS2 白卡平均 1.56 动作、5% 条件、4% 3+动作
		c_nwo = maxf(0.0, (c_actions_sum / float(c_cnt)) - 1.65) * 0.7 + (float(c_cond_cnt) / float(c_cnt)) * 1.0 + (float(c_bloat_cnt) / float(c_cnt)) * 1.1
	return {
		"avg_chunks": sum_chunks / float(n_non_basic),
		"common_nwo_bloat": c_nwo,
		"simple1_ratio": float(n_simple1) / float(n_non_basic),
		"bloat3_ratio": float(n_bloat3) / float(n_non_basic),
		"avg_chars": sum_chars / float(n_non_basic)
	}


## ==================== 各情景构筑模拟器 ====================

func _draft_cohesive_deck(rng: SeededRNG, pool: Array, picks: int, upgrade_some: bool, use_rarity_curve: bool = true) -> Array[String]:
	var deck: Array[String] = ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend"]
	if pool.is_empty():
		return deck
	var by_rar: Dictionary = {"common": [], "uncommon": [], "rare": []}
	var tag_counts: Dictionary = {}
	for raw in pool:
		var d: CardDefinition = raw
		if by_rar.has(d.rarity):
			(by_rar[d.rarity] as Array).append(d)
		for tg in d.mechanic_tags:
			if tg != "common":
				tag_counts[tg] = int(tag_counts.get(tg, 0)) + 1
	var good_tags: Array[String] = []
	for k in tag_counts.keys():
		if int(tag_counts[k]) >= 4:
			good_tags.append(str(k))
	var focus: Array[String] = []
	if not good_tags.is_empty():
		rng.shuffle_array(good_tags)
		focus.append(good_tags[0])
		if good_tags.size() >= 2:
			focus.append(good_tags[1])

	for step in range(picks):
		var best_def: CardDefinition = null
		var best_sc: float = -999.0
		for _opt in range(4):
			var sub_pool: Array = pool
			if use_rarity_curve:
				var rv: float = rng.randf()
				var target_r: String = "common" if rv < 0.58 else ("uncommon" if rv < 0.88 else "rare")
				if not (by_rar[target_r] as Array).is_empty():
					sub_pool = by_rar[target_r]
			var cand: CardDefinition = sub_pool[rng.randi_range(0, sub_pool.size() - 1)]
			var sc: float = 10.0
			if cand.rarity == "rare":
				sc += 6.0
			elif cand.rarity == "uncommon":
				sc += 3.5
			for tg in cand.mechanic_tags:
				if focus.has(tg):
					sc += 12.0
			if step >= 3 and cand.type == "power":
				sc += 8.0
			if sc > best_sc:
				best_sc = sc
				best_def = cand
		if best_def != null:
			var upg: bool = upgrade_some and rng.randf() < 0.25 and best_def.has_upgrade()
			deck.append(best_def.id + ("+" if upg else ""))
	return deck


func _build_random_diluted_deck(rng: SeededRNG, pool: Array, extra_count: int) -> Array[String]:
	var deck: Array[String] = ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend"]
	if pool.is_empty():
		return deck
	for _i in range(extra_count):
		var cand: CardDefinition = pool[rng.randi_range(0, pool.size() - 1)]
		var upg: bool = rng.randf() < 0.18 and cand.has_upgrade()
		deck.append(cand.id + ("+" if upg else ""))
	return deck


func _draft_via_reward_service(rng: SeededRNG, allowed_pools: Array[String], syn_svc: CardSynergyService, picks: int) -> Array[String]:
	## 100% 复刻真实玩家在游戏内通过 5 选 1 协同发牌构筑的完整流程！
	var deck: Array[String] = ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend"]
	var use_syn: CardSynergyService = syn_svc if (syn_svc != null and syn_svc.is_loaded()) else null
	var role_id: String = ""
	if use_syn != null and not use_syn.get_roles().is_empty():
		var roles: Array = use_syn.get_roles()
		var rdict: Dictionary = roles[rng.randi_range(0, roles.size() - 1)]
		role_id = str(rdict.get("id", ""))
		deck = use_syn.get_role_starter_deck(role_id)

	var focus_tags: Array[String] = []
	for raw in deck:
		var d0: CardDefinition = _card_db.get_card(raw.trim_suffix("+"))
		if d0 != null:
			for tg in d0.mechanic_tags:
				if tg != "common" and not focus_tags.has(tg):
					focus_tags.append(tg)

	for step in range(picks):
		var tier: String = "boss" if (step == 5 or step == 11) else ("elite" if (step == 3 or step == 8) else "normal")
		var offered: Array[Dictionary] = CardRewardService.roll_reward_cards(
			_card_db, rng, int(step / 4), 3, 5, deck, use_syn, role_id, false, false, allowed_pools, tier
		)
		var best_entry: String = ""
		var best_sc: float = -999.0
		for item in offered:
			var cdef: CardDefinition = item.get("def", null)
			var eid: String = str(item.get("entry_id", ""))
			if cdef == null or eid.is_empty():
				continue
			var sc: float = 10.0
			if cdef.rarity == "rare":
				sc += 7.0
			elif cdef.rarity == "uncommon":
				sc += 4.0
			if bool(item.get("upgraded", false)):
				sc += 4.5
			for tg in cdef.mechanic_tags:
				if focus_tags.has(tg):
					sc += 11.0
			if step >= 3 and cdef.type == "power":
				sc += 8.0
			if sc > best_sc:
				best_sc = sc
				best_entry = eid
		if not best_entry.is_empty():
			deck.append(best_entry)
			var pd: CardDefinition = _card_db.get_card(best_entry.trim_suffix("+"))
			if pd != null and (pd.rarity == "rare" or pd.type == "power"):
				for tg in pd.mechanic_tags:
					if tg != "common" and not focus_tags.has(tg) and focus_tags.size() < 3:
						focus_tags.append(tg)
	return deck


## ==================== 智能战斗 AI（懂顺序、懂意图、懂奇巧弃牌） ====================

func _choose_smart_move(ctrl: CombatController) -> Dictionary:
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

	var best_tgt: int = alive_idxs[0]
	var min_hp: int = 99999
	for idx in alive_idxs:
		if st.enemies[idx].hp < min_hp:
			min_hp = st.enemies[idx].hp
			best_tgt = idx

	var hand_has_sly: bool = false
	var hand_has_heavy: bool = false
	for hc0 in st.hand:
		if hc0.is_sly(st):
			hand_has_sly = true
		if hc0.definition.type == "attack" and hc0.get_effective_cost(st) >= 1:
			hand_has_heavy = true

	var best_sc: float = -9999.0
	var best_move: Dictionary = {}
	for i in range(st.hand.size()):
		var c: CardInstance = st.hand[i]
		if not ctrl.can_play_card(c.uid):
			continue
		var def: CardDefinition = c.definition
		var cost: int = c.get_effective_cost(st)
		var sc: float = 0.0
		if def.type == "power":
			sc += 50.0 if st.turn_number <= 3 else 24.0
		if cost == 0 and not def.is_x_cost:
			sc += 18.0
		if (i == 0 or i == st.hand.size() - 1) and def.mechanic_tags.has("edge"):
			sc += 22.0
		if not st.last_played_type.is_empty() and def.type != st.last_played_type and def.mechanic_tags.has("tempo"):
			sc += 18.0
		# 如果手里握有奇巧牌，优先打出弃牌牌白嫖奇巧！
		if hand_has_sly and def.mechanic_tags.has("discard") and not c.is_sly(st):
			sc += 34.0
		# 若自己是高费奇巧牌且手牌还有弃牌手段，尽量留着被弃而非硬花 3~4 费打
		if c.is_sly(st) and cost >= 2:
			sc -= 12.0

		for eff in def.get_effects(c.is_effectively_upgraded(st)):
			if not (eff is Dictionary):
				continue
			var ed: Dictionary = eff
			var et: String = str(ed.get("type", ""))
			match et:
				"damage":
					var raw_a: Variant = ed.get("amount", 6)
					var raw_h: Variant = ed.get("hits", 1)
					var is_blk_d: bool = (raw_a is Dictionary and str((raw_a as Dictionary).get("source", "")) == "self_block")
					var a_i: int = st.player.block if is_blk_d else (int(raw_a) if not (raw_a is Dictionary) else 10)
					var h_i: int = maxi(1, int(raw_h)) if not (raw_h is Dictionary) else 2
					var est: int = DamageCalculator.calculate_attack_damage(a_i, st.player, st.enemies[best_tgt], c, st) * h_i
					if str(ed.get("target", "enemy")) == "all_enemies":
						est *= alive_idxs.size()
					if est >= st.enemies[best_tgt].hp:
						sc += 95.0 + float(est)
					else:
						sc += float(est) * (1.5 if needed_blk <= 0 else 1.15)
				"block":
					var raw_b: Variant = ed.get("amount", 5)
					var b_i: int = int(raw_b) if not (raw_b is Dictionary) else 8
					var est_b: int = DamageCalculator.calculate_block_gain(b_i, st.player)
					var useful: int = mini(est_b, needed_blk)
					sc += float(useful) * 3.3 + float(maxi(0, est_b - useful)) * 0.4
				"apply_status":
					var sid: String = str(ed.get("status", ""))
					var raw_sv: Variant = ed.get("amount", 1)
					var sv: int = int(raw_sv) if not (raw_sv is Dictionary) else 2
					if sid == "vulnerable":
						sc += (44.0 if hand_has_heavy else 26.0) if st.enemies[best_tgt].get_status("vulnerable") == 0 else 8.0
					elif sid == "weak":
						sc += 30.0 if incoming >= 10 else 6.0
					elif sid in ["strength", "dexterity", "focus"]:
						sc += float(sv) * 24.0
					elif sid in ["poison", "doom"]:
						sc += float(sv) * 5.4
					elif sid in ["next_card_double", "double_damage"]:
						sc += 42.0 if hand_has_heavy else 20.0
					else:
						sc += float(sv) * 6.0
				"draw":
					sc += float(int(ed.get("amount", 1))) * 16.0
				"gain_energy", "borrow_energy":
					sc += float(int(ed.get("amount", 1))) * 26.0
				"register_rule":
					sc += 24.0
				"channel_orb", "evoke_orb", "forge", "summon_osty", "gain_stars":
					sc += 18.0
				"spread_debuffs":
					sc += 36.0 if alive_idxs.size() >= 2 else 6.0
				"discard_highest_and_damage", "exhaust_and_gain_cost_energy":
					sc += 26.0 if st.hand.size() >= 2 else -10.0
				"play_leftmost_hand", "play_rightmost_hand", "copy_edge_hand":
					sc += 30.0 if st.hand.size() >= 2 else 2.0
				"detonate_block":
					sc += float(st.player.block) * 1.5 if st.player.block >= 10 else -40.0
				"lose_hp":
					var lhp: int = int(ed.get("amount", 2))
					sc -= 85.0 if st.player.hp - lhp <= maxi(3, needed_blk) else float(lhp) * 1.5
		if cost > 0 and not def.is_x_cost:
			sc = sc / pow(float(cost), 0.28)
		if sc == 0.0:
			sc = 3.0
		if sc > best_sc:
			best_sc = sc
			best_move = {"uid": c.uid, "target": best_tgt}
	if best_sc < -15.0:
		return {}
	return best_move


func _pick_smart_hand_choice(cpile: Array[CardInstance], ckind: String, st: CombatState) -> int:
	var best_uid: int = cpile[0].uid
	var best_sc: float = -9999.0
	for ci in cpile:
		var sc: float = 0.0
		var ccost: int = ci.get_effective_cost(st)
		var is_sly_c: bool = ci.is_sly(st)
		var is_basic: bool = (ci.definition.id in ["strike", "defend"])
		if ckind == "discard":
			if is_sly_c:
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
