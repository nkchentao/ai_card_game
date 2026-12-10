extends SceneTree

## 单角色套牌 · 五维真人体感可玩性评估引擎（Human-Feel Playability Evaluator v4.0）
## 学术文献支撑：
##   1. Sweller (1988, Cognitive Science) CLT & Rosewater (2014) NWO + Lenticular Design —— 透镜认知优雅度门控 G_cog
##   2. Ely, Frankel & Kamenica (2015, JPE) Suspense & Surprise + Schultz (1997, Science) RPE —— 悬念方差、绝境逆转惊喜与相对基线超线性多巴胺爆发
##   3. Browne (2010, IEEE TCIAIG, LUDI) & Mahlmann/Togelius/Yannakakis (2012, CEC) —— 束搜索反贪心顿悟率、牌序敏感价差与反死公式自动驾驶
##   4. Shapley (1953) 超加性交互值 + Core-Deprivation Improvisation —— 反事实白板消融与“禁掉 Top-3 核心牌后次优混搭拼凑求生弹性”
##   5. Oudeyer & Kaplan (2007, IEEE TEVC) Learning Progress + Juul (2013) Art of Failure —— 跨幕卡组持续演进防固化与 STS2 勉强过关严苛心流门控 G_flow
##   6. 内置 7 道自动化防作弊证伪验真门禁（--mode=sanity）：T1刷标签不变性 / T2缝合膨胀必暴跌 / T3白板退化单调阶梯 / T4超模平推抓现行 / T5复杂臃肿Mod对齐 / T6死公式自动驾驶必低分 / T7单核寄生锁死必低分。
##
## 运行方式：
##   godot --headless --path game -s res://tools/eval_fun_v3.gd -- --pools=ironclad,silent,defect,regent,necrobinder,mode2 --runs=8 --seed=20263001 --out=/tmp/funv3_0.json
##   godot --headless --path game -s res://tools/eval_fun_v3.gd -- --mode=sanity --runs=6 --seed=20263001 --out=/tmp/funv3_0.json

const MAX_TURNS_COMBAT: int = 20
const MAX_PLAYS_TURN: int = 32
const BEAM_WIDTH: int = 4
const BEAM_BRANCH_CAP: int = 5
const PLAYER_BASE_HP: int = 80

const BASIC_IDS: Array[String] = [
	"strike", "defend",
	"strike_ironclad", "defend_ironclad",
	"strike_silent", "defend_silent",
	"strike_defect", "defend_defect",
	"strike_regent", "defend_regent",
	"strike_necrobinder", "defend_necrobinder"
]

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _relic_db_sts2: RelicDatabase = null
var _relic_db_mode2: RelicDatabase = null
var _synergy_mode2: CardSynergyService = null
var _act_encounters: Dictionary = {} # act_idx (0,1,2) -> {weak:[], normal:[], elite:[], boss:[]}


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var mode: String = "benchmark" # benchmark | sanity
	var pools_arg: String = "ironclad,silent,defect,regent,necrobinder,mode2"
	var runs_per_pool: int = 8
	var seed_base: int = 20263001
	var out_path: String = "/tmp/funv3_0.json"

	for a in args:
		if a.begins_with("--mode="):
			mode = a.substr(7).strip_edges().to_lower()
		elif a.begins_with("--pools="):
			pools_arg = a.substr(8).strip_edges()
		elif a.begins_with("--runs="):
			runs_per_pool = maxi(2, int(a.substr(7)))
		elif a.begins_with("--seed="):
			seed_base = int(a.substr(7))
		elif a.begins_with("--out="):
			out_path = a.substr(6)

	var t0: int = Time.get_ticks_msec()
	_card_db = CardDatabase.new()
	if not _card_db.load_default_data():
		printerr("[eval_fun_v3] CardDatabase 加载失败")
		quit(1)
		return
	_enemy_db = EnemyDatabase.new()
	if not _enemy_db.load_default_data():
		printerr("[eval_fun_v3] EnemyDatabase 加载失败")
		quit(1)
		return
	_relic_db_sts2 = RelicDatabase.new()
	_relic_db_sts2.load_default_data()
	_relic_db_mode2 = RelicDatabase.new()
	_relic_db_mode2.load_from_json(RelicDatabase.MODE2_PATH)
	_synergy_mode2 = CardSynergyService.new()
	_synergy_mode2.load_from_file(CardSynergyService.MODE2_CLUSTER_PATH)
	_index_act_encounters()

	# 注册标准同费白板卡（用于反事实白板消融 & 白板退化验真题）与《杀戮尖塔 1》/知名 Mod 外部角色对照样本包（100% 物理隔离于正式卡库）
	_register_synthetic_vanilla_cards()
	ExternalModBenchmarks.register_all(_card_db)

	var scenarios: Array[Dictionary] = []
	if mode == "sanity":
		scenarios = [
			{"key": "ironclad", "base_pool": "ironclad", "mutation": "none", "runs": runs_per_pool},
			{"key": "silent", "base_pool": "silent", "mutation": "none", "runs": runs_per_pool},
			{"key": "defect", "base_pool": "defect", "mutation": "none", "runs": runs_per_pool},
			{"key": "regent", "base_pool": "regent", "mutation": "none", "runs": runs_per_pool},
			{"key": "necrobinder", "base_pool": "necrobinder", "mutation": "none", "runs": runs_per_pool},
			{"key": "sts1_watcher", "base_pool": "sts1_watcher", "mutation": "none", "runs": runs_per_pool},
			{"key": "mod_hermit", "base_pool": "mod_hermit", "mutation": "none", "runs": runs_per_pool},
			{"key": "mod_slime_complex", "base_pool": "mod_slime_complex", "mutation": "none", "runs": runs_per_pool},
			{"key": "sanity_s1_tag_collapse", "base_pool": "ironclad", "mutation": "tag_collapse", "runs": runs_per_pool},
			{"key": "sanity_s2_frankencard", "base_pool": "ironclad", "mutation": "frankencard", "runs": runs_per_pool},
			{"key": "sanity_s3_vanilla_70", "base_pool": "ironclad", "mutation": "vanilla_30", "runs": runs_per_pool},
			{"key": "sanity_s3_vanilla_40", "base_pool": "ironclad", "mutation": "vanilla_60", "runs": runs_per_pool},
			{"key": "sanity_s3_vanilla_0", "base_pool": "ironclad", "mutation": "vanilla_100", "runs": runs_per_pool},
			{"key": "sanity_s4_godmode_x16", "base_pool": "ironclad", "mutation": "godmode_x16", "runs": runs_per_pool},
			{"key": "sanity_s6_autopilot", "base_pool": "ironclad", "mutation": "autopilot_formula", "runs": runs_per_pool},
			{"key": "sanity_s7_parasitic", "base_pool": "ironclad", "mutation": "parasitic_lockin", "runs": runs_per_pool}
		]
	else:
		for raw_p in pools_arg.split(","):
			var pk: String = raw_p.strip_edges().to_lower()
			if pk.is_empty():
				continue
			scenarios.append({"key": pk, "base_pool": pk, "mutation": "none", "runs": runs_per_pool})

	var results: Dictionary = {}
	var pool_seed_map: Dictionary = {
		"ironclad": 1, "silent": 2, "defect": 3, "regent": 4, "necrobinder": 5, "mode2": 6,
		"sts1_watcher": 7, "mod_hermit": 8, "mod_marisa": 9, "mod_slime_complex": 10,
		"m2_role_01": 11, "m2_role_02": 12, "m2_role_03": 13, "m2_role_04": 14,
		"mode2_chrono": 11, "mode2_resonance": 12, "mode2_trickster": 13, "mode2_alchemy": 14
	}
	for sc in scenarios:
		var skey: String = str(sc["key"])
		var bpool: String = str(sc["base_pool"])
		var mut: String = str(sc["mutation"])
		var nruns: int = int(sc["runs"])
		var ts0: int = Time.get_ticks_msec()
		# 同一 base_pool 的原版与所有验真题共享完全相同的随机种子序列（Paired Common Random Numbers），消除抽样方差！
		var p_offset: int = int(pool_seed_map.get(bpool, 9)) * 10007
		results[skey] = _evaluate_single_scenario(skey, bpool, mut, nruns, seed_base + p_offset)
		print("[eval_fun_v3] 完成 %s (mut=%s, runs=%d) 耗时=%dms" % [skey, mut, nruns, Time.get_ticks_msec() - ts0])

	var payload: Dictionary = {
		"version": "fun_v4",
		"mode": mode,
		"seed_base": seed_base,
		"elapsed_ms": Time.get_ticks_msec() - t0,
		"scenarios": results
	}
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	if f == null:
		printerr("[eval_fun_v3] 无法写入输出文件: %s" % out_path)
		quit(1)
		return
	f.store_string(JSON.stringify(payload))
	f.close()
	print("[eval_fun_v3] 全部完成 耗时=%dms -> %s" % [Time.get_ticks_msec() - t0, out_path])
	quit(0)


## ==================== 遭遇与角色配置 ====================

func _index_act_encounters() -> void:
	# 严格按 act_num = 1 / 2 / 3 索引真实三幕遭遇（绝不用 acts 数组下标，因第 1 幕有 overgrowth/underdocks 双分支！）
	var all_acts: Array[Dictionary] = _enemy_db.get_acts()
	for act_num in [1, 2, 3]:
		var weak_list: Array[Dictionary] = []
		var norm_list: Array[Dictionary] = []
		var elite_list: Array[Dictionary] = []
		var boss_list: Array[Dictionary] = []
		for a in all_acts:
			if int(a.get("act_num", 0)) != act_num:
				continue
			var aid: String = str(a.get("id", ""))
			weak_list.append_array(_enemy_db.get_act_encounters(aid, "normal", 1))
			norm_list.append_array(_enemy_db.get_act_encounters(aid, "normal", 0))
			elite_list.append_array(_enemy_db.get_act_encounters(aid, "elite", -1))
			boss_list.append_array(_enemy_db.get_act_encounters(aid, "boss", -1))
		if weak_list.is_empty():
			weak_list = norm_list
		if norm_list.is_empty():
			norm_list = [{"enemy_ids": ["phrog_parasite"]}]
		if weak_list.is_empty():
			weak_list = norm_list
		if elite_list.is_empty():
			elite_list = [{"enemy_ids": ["bygone_effigy"]}]
		if boss_list.is_empty():
			boss_list = [{"enemy_ids": ["ceremonial_beast"]}]
		_act_encounters[act_num - 1] = {
			"weak": weak_list,
			"normal": norm_list,
			"elite": elite_list,
			"boss": boss_list
		}


func _get_role_setup(base_pool: String) -> Dictionary:
	match base_pool:
		"ironclad":
			return {
				"name": "铁甲战士",
				"starter_deck": ["strike", "strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend", "bash"],
				"starter_relic": {"id": "v3_burning_blood", "name": "燃烧之血", "effects": {"post_combat_heal": 6}},
				"max_hp": 80
			}
		"silent":
			return {
				"name": "静默猎手",
				"starter_deck": ["strike_silent", "strike_silent", "strike_silent", "strike_silent", "strike_silent", "defend_silent", "defend_silent", "defend_silent", "defend_silent", "defend_silent", "neutralize", "survivor"],
				"starter_relic": {"id": "v3_ring_of_snake", "name": "蛇之戒指", "effects": {"first_turn_extra_draw": 2}},
				"max_hp": 70
			}
		"defect":
			return {
				"name": "故障机器人",
				"starter_deck": ["strike_defect", "strike_defect", "strike_defect", "strike_defect", "defend_defect", "defend_defect", "defend_defect", "defend_defect", "zap", "dualcast"],
				"starter_relic": {"id": "v3_cracked_core", "name": "破损核心", "effects": {"start_orb": "lightning", "start_orb_count": 1}},
				"max_hp": 75
			}
		"regent":
			return {
				"name": "储君",
				"starter_deck": ["strike_regent", "strike_regent", "strike_regent", "strike_regent", "defend_regent", "defend_regent", "defend_regent", "defend_regent", "venerate", "falling_star"],
				"starter_relic": {"id": "v3_divine_right", "name": "王权徽章", "effects": {"start_stars": 3}},
				"max_hp": 75
			}
		"necrobinder":
			return {
				"name": "亡灵契约师",
				"starter_deck": ["strike_necrobinder", "strike_necrobinder", "strike_necrobinder", "strike_necrobinder", "defend_necrobinder", "defend_necrobinder", "defend_necrobinder", "defend_necrobinder", "bodyguard", "unleash"],
				"starter_relic": {"id": "v3_bound_phylactery", "name": "羁绊护符", "effects": {"start_summon_osty": 4, "turn_start_summon_osty": 1}},
				"max_hp": 70
			}
		"mode2", "m2_role_01", "m2_role_02", "m2_role_03", "m2_role_04", "mode2_chrono", "mode2_resonance", "mode2_trickster", "mode2_alchemy":
			var pool_to_role: Dictionary = {
				"mode2_chrono": "m2_role_01",
				"mode2_resonance": "m2_role_02",
				"mode2_trickster": "m2_role_03",
				"mode2_alchemy": "m2_role_04"
			}
			var sdeck: Array[String] = ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend"]
			var srelic: Dictionary = {"id": "v3_m2_default", "name": "微光火石", "effects": {"start_block": 4, "post_combat_heal": 4}}
			var rname_m2: String = "标准模式二"
			if _synergy_mode2 != null and _synergy_mode2.is_loaded() and not _synergy_mode2.get_roles().is_empty():
				var rid_pick: String = str(pool_to_role.get(base_pool, base_pool)) if (base_pool.begins_with("m2_role_") or pool_to_role.has(base_pool)) else str(_synergy_mode2.get_roles()[0].get("id", "m2_role_01"))
				for r_it in _synergy_mode2.get_roles():
					if str((r_it as Dictionary).get("id", "")) == rid_pick:
						rname_m2 = str((r_it as Dictionary).get("name", rid_pick))
						break
				var cand_deck: Array[String] = _synergy_mode2.get_role_starter_deck(rid_pick)
				if not cand_deck.is_empty():
					sdeck = cand_deck
				var rr: Dictionary = _relic_db_mode2.get_relic_for_role(rid_pick)
				if not rr.is_empty():
					srelic = rr
			return {
				"name": rname_m2,
				"starter_deck": sdeck,
				"starter_relic": srelic,
				"max_hp": 80
			}
	var ext_cfg: Dictionary = ExternalModBenchmarks.get_external_role_setup(base_pool)
	if not ext_cfg.is_empty():
		return ext_cfg
	return {
		"name": base_pool,
		"starter_deck": ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend"],
		"starter_relic": {"id": "v3_default", "name": "火石", "effects": {"post_combat_heal": 4}},
		"max_hp": 80
	}


func _register_synthetic_vanilla_cards() -> void:
	## 同费标准纯数值白板（零联动、零触发、零条件），专供支柱 3 因果反事实消融与 S3 验真题使用。
	var specs: Array[Dictionary] = [
		{"id": "v3_van_atk_0", "name": "白板轻刺", "type": "attack", "cost": 0, "target": "enemy", "dmg": 4, "blk": 0},
		{"id": "v3_van_atk_1", "name": "白板重击", "type": "attack", "cost": 1, "target": "enemy", "dmg": 8, "blk": 0},
		{"id": "v3_van_atk_2", "name": "白板猛劈", "type": "attack", "cost": 2, "target": "enemy", "dmg": 14, "blk": 0},
		{"id": "v3_van_atk_3", "name": "白板巨斩", "type": "attack", "cost": 3, "target": "enemy", "dmg": 20, "blk": 0},
		{"id": "v3_van_skl_0", "name": "白板微盾", "type": "skill", "cost": 0, "target": "self", "dmg": 0, "blk": 4},
		{"id": "v3_van_skl_1", "name": "白板护盾", "type": "skill", "cost": 1, "target": "self", "dmg": 0, "blk": 7},
		{"id": "v3_van_skl_2", "name": "白板厚盾", "type": "skill", "cost": 2, "target": "self", "dmg": 0, "blk": 13},
		{"id": "v3_van_skl_3", "name": "白板巨盾", "type": "skill", "cost": 3, "target": "self", "dmg": 0, "blk": 19}
	]
	for sp in specs:
		var effs: Array = []
		var upg_effs: Array = []
		var desc: String = ""
		var upg_desc: String = ""
		if int(sp["dmg"]) > 0:
			effs.append({"type": "damage", "target": "enemy", "amount": int(sp["dmg"]), "hits": 1})
			upg_effs.append({"type": "damage", "target": "enemy", "amount": int(sp["dmg"]) + 3, "hits": 1})
			desc = "造成 {damage} 点伤害。"
			upg_desc = "造成 {damage} 点伤害。"
		else:
			effs.append({"type": "block", "amount": int(sp["blk"])})
			upg_effs.append({"type": "block", "amount": int(sp["blk"]) + 3})
			desc = "获得 {block} 点格挡。"
			upg_desc = "获得 {block} 点格挡。"
		var raw: Dictionary = {
			"id": str(sp["id"]),
			"name": str(sp["name"]),
			"type": str(sp["type"]),
			"rarity": "common",
			"card_pool": "v3_synthetic",
			"cost": int(sp["cost"]),
			"target": str(sp["target"]),
			"description_template": desc,
			"effects": effs,
			"upgrade": {"description_template": upg_desc, "effects": upg_effs}
		}
		var cdef: CardDefinition = CardDefinition.from_dict(raw)
		_card_db._cards_by_id[cdef.id] = cdef


func _get_vanilla_substitute_id(orig: CardDefinition) -> String:
	var c: int = clampi(orig.cost, 0, 3)
	if orig.type == "attack":
		return "v3_van_atk_%d" % c
	return "v3_van_skl_%d" % c


func _build_scenario_pool(base_pool: String, mutation: String, rng: SeededRNG) -> Dictionary:
	## 构造单个角色套牌（带可选验真题变异，且完全不污染原始 CardDatabase）
	var raw_pool: Array[CardDefinition] = []
	var m2_prefix_map: Dictionary = {
		"m2_role_01": "m2_c",
		"m2_role_02": "m2_r",
		"m2_role_03": "m2_t",
		"m2_role_04": "m2_a"
	}
	for def in _card_db.get_all_cards():
		if def.rarity in ["starter", "basic", "status", "token"]:
			continue
		if m2_prefix_map.has(base_pool):
			if CardSynergyService.is_mode2_pool(def.get_card_pool()) and def.id.begins_with(str(m2_prefix_map[base_pool])):
				raw_pool.append(def)
		elif base_pool == "mode2":
			if def.id.begins_with("m2_c"):
				raw_pool.append(def)
		elif def.get_card_pool() == base_pool:
			raw_pool.append(def)

	var active_db: CardDatabase = _card_db
	var pool: Array[CardDefinition] = []
	var damage_mult: float = 1.0
	var block_mult: float = 1.0

	if mutation == "none":
		pool = raw_pool
	elif mutation == "tag_collapse":
		# 验真题 S1：全部改写为同一假标签，检验评估器 100% 免疫刷标签
		active_db = _clone_card_db_shallow()
		for def in raw_pool:
			var nd: CardDefinition = _clone_card_def(def)
			nd.mechanic_tags = ["fake_collapsed_bus"]
			active_db._cards_by_id[nd.id] = nd
			pool.append(nd)
	elif mutation == "frankencard":
		# 验真题 S2：给 55% 的白卡与 35% 的蓝卡强行塞入额外手选弃抽+条件微操作，模拟“缝合怪复杂化”
		active_db = _clone_card_db_shallow()
		var c_idx: int = 0
		for def in raw_pool:
			var nd: CardDefinition = _clone_card_def(def)
			c_idx += 1
			var should_bloat: bool = (nd.rarity == "common" and c_idx % 2 == 0) or (nd.rarity == "uncommon" and c_idx % 3 == 0)
			if should_bloat:
				nd.effects.append({"type": "draw", "amount": 1})
				nd.effects.append({"type": "discard_hand", "mode": "choose", "count": 1})
				nd.effects.append({
					"type": "conditional",
					"conditions": [{"type": "discard_pile_gte", "min": 2}],
					"then_actions": [{"type": "block", "amount": 2}]
				})
				nd.description_template = nd.description_template + "抽 1 张牌并选择丢弃 1 张手牌；若弃牌堆至少有 2 张牌，再获得 2 点格挡。"
			active_db._cards_by_id[nd.id] = nd
			pool.append(nd)
	elif mutation.begins_with("vanilla_"):
		# 验真题 S3：按比例把非基础牌替换为同费纯数值白板（严格检验单调性！）
		var pct: int = int(mutation.substr(8))
		active_db = _clone_card_db_shallow()
		var shuffled: Array[CardDefinition] = raw_pool.duplicate()
		rng.shuffle_array(shuffled)
		var rep_n: int = int(round(float(shuffled.size()) * float(pct) / 100.0))
		for i in range(shuffled.size()):
			var def: CardDefinition = shuffled[i]
			if i < rep_n:
				var vid: String = _get_vanilla_substitute_id(def)
				var vdef: CardDefinition = _clone_card_def(_card_db.get_card(vid))
				vdef.id = def.id
				vdef.name = def.name
				vdef.rarity = def.rarity
				vdef.card_pool = def.card_pool
				active_db._cards_by_id[vdef.id] = vdef
				pool.append(vdef)
			else:
				pool.append(def)
	elif mutation == "godmode_x16":
		# 验真题 S4：全局伤害与格挡倍率 ×1.6（外加开局 +3 力 +3 敏），检验无脑平推必被抓现行
		active_db = _clone_card_db_shallow()
		damage_mult = 1.6
		block_mult = 1.6
		for def in raw_pool:
			var nd: CardDefinition = _clone_card_def(def)
			_scale_effects_inplace(nd.effects, damage_mult, block_mult)
			if nd.upgrade.has("effects") and nd.upgrade["effects"] is Array:
				_scale_effects_inplace(nd.upgrade["effects"], damage_mult, block_mult)
			active_db._cards_by_id[nd.id] = nd
			pool.append(nd)
	elif mutation == "autopilot_formula":
		# 验真题 S6：死公式交换律自动驾驶套牌——所有牌全是满足严格交换律的无条件“固定打伤+叠甲”（A->B 与 B->A 结果100%恒等、无任何牌序与协同思考，但数值恰好落在 ~22% 健康通关带）
		active_db = _clone_card_db_shallow()
		for def in raw_pool:
			var nd: CardDefinition = _clone_card_def(def)
			var c_val: int = clampi(nd.cost, 1, 2)
			nd.cost = c_val
			nd.type = "attack"
			nd.target = "enemy"
			nd.cost_modifiers.clear()
			nd.play_conditions.clear()
			nd.passive_rules.clear()
			nd.sly = false
			var bonus_r: int = 2 if nd.rarity == "rare" else (1 if nd.rarity == "uncommon" else 0)
			var base_d: int = 8 * c_val + bonus_r
			var base_b: int = 5 * c_val + bonus_r
			nd.effects = [
				{"type": "damage", "target": "enemy", "amount": base_d, "hits": 1},
				{"type": "block", "amount": base_b}
			]
			nd.description_template = "造成 {damage} 点伤害，获得 {block} 点格挡。"
			nd.upgrade = {
				"description_template": "造成 {damage} 点伤害，获得 {block} 点格挡。",
				"effects": [
					{"type": "damage", "target": "enemy", "amount": base_d + 3, "hits": 1},
					{"type": "block", "amount": base_b + 2}
				]
			}
			active_db._cards_by_id[nd.id] = nd
			pool.append(nd)
	elif mutation == "parasitic_lockin":
		# 验真题 S7：单核寄生锁死套牌——全池 96% 的牌都被削成半残废铁，唯独 3 张高频寄生神卡撑起全部强度（一旦剥夺 Top-3 核心牌，完全无法靠次好牌拼凑求生！）
		active_db = _clone_card_db_shallow()
		var idx_p: int = 0
		for def in raw_pool:
			var nd: CardDefinition = _clone_card_def(def)
			idx_p += 1
			if idx_p <= 3:
				nd.rarity = "common"
				nd.type = "power"
				nd.cost = 1
				nd.target = "self"
				nd.effects = [
					{"type": "apply_status", "target": "self", "status": "strength", "amount": 5},
					{"type": "apply_status", "target": "self", "status": "metallicize", "amount": 7}
				]
				nd.description_template = "获得 5 点力量与 7 点金属化。"
				nd.upgrade = {"cost": 0, "description_template": nd.description_template}
			else:
				var cv: int = clampi(nd.cost, 0, 3)
				nd.cost_modifiers.clear()
				nd.passive_rules.clear()
				if nd.type == "attack":
					nd.target = "enemy"
					nd.effects = [{"type": "damage", "target": "enemy", "amount": 2 + cv * 3, "hits": 1}]
					nd.description_template = "造成 {damage} 点伤害。"
					nd.upgrade = {"effects": [{"type": "damage", "target": "enemy", "amount": 4 + cv * 3, "hits": 1}]}
				else:
					nd.type = "skill"
					nd.target = "self"
					nd.effects = [{"type": "block", "amount": 2 + cv * 3}]
					nd.description_template = "获得 {block} 点格挡。"
					nd.upgrade = {"effects": [{"type": "block", "amount": 4 + cv * 3}]}
			active_db._cards_by_id[nd.id] = nd
			pool.append(nd)

	return {
		"card_db": active_db,
		"pool": pool,
		"godmode": (mutation == "godmode_x16")
	}


func _clone_card_db_shallow() -> CardDatabase:
	var cdb := CardDatabase.new()
	cdb._cards_by_id = _card_db._cards_by_id.duplicate()
	cdb._card_order = _card_db._card_order.duplicate()
	return cdb


func _clone_card_def(src: CardDefinition) -> CardDefinition:
	var nd := CardDefinition.new()
	nd.id = src.id
	nd.pack_id = src.pack_id
	nd.card_pool = src.card_pool
	nd.schema_version = src.schema_version
	nd.author = src.author
	nd.name = src.name
	nd.type = src.type
	nd.rarity = src.rarity
	nd.cost = src.cost
	nd.is_x_cost = src.is_x_cost
	nd.star_cost = src.star_cost
	nd.is_x_star_cost = src.is_x_star_cost
	nd.is_osty_attack = src.is_osty_attack
	nd.target = src.target
	nd.exhaust_self = src.exhaust_self
	nd.ethereal = src.ethereal
	nd.innate = src.innate
	nd.retain = src.retain
	nd.sly = src.sly
	nd.unplayable = src.unplayable
	nd.end_turn_damage = src.end_turn_damage
	nd.multiplayer_only = src.multiplayer_only
	nd.art_path = src.art_path
	nd.vfx_preset = src.vfx_preset
	nd.mechanic_tags = src.mechanic_tags.duplicate()
	nd.keywords = src.keywords.duplicate()
	nd.description_template = src.description_template
	for cm in src.cost_modifiers:
		nd.cost_modifiers.append(cm.duplicate(true))
	for pc in src.play_conditions:
		nd.play_conditions.append(pc.duplicate(true))
	for eff in src.effects:
		nd.effects.append(eff.duplicate(true))
	for pr in src.passive_rules:
		nd.passive_rules.append(pr.duplicate(true))
	nd.upgrade = src.upgrade.duplicate(true)
	return nd


func _scale_effects_inplace(effs: Array, dm: float, bm: float) -> void:
	for item in effs:
		if not (item is Dictionary):
			continue
		var ed: Dictionary = item
		var et: String = str(ed.get("type", ""))
		if et == "damage" and (ed.get("amount", 0) is int or ed.get("amount", 0) is float):
			ed["amount"] = maxi(1, int(round(float(ed["amount"]) * dm)))
		elif et == "block" and (ed.get("amount", 0) is int or ed.get("amount", 0) is float):
			ed["amount"] = maxi(1, int(round(float(ed["amount"]) * bm)))
		elif et == "conditional" and ed.get("then_actions", []) is Array:
			_scale_effects_inplace(ed["then_actions"], dm, bm)


## ==================== 单角色套牌四支柱全量评测 ====================

func _evaluate_single_scenario(skey: String, base_pool: String, mutation: String, nruns: int, sseed: int) -> Dictionary:
	var rng := SeededRNG.new(sseed)
	var built: Dictionary = _build_scenario_pool(base_pool, mutation, rng)
	var cdb: CardDatabase = built["card_db"]
	var pool: Array[CardDefinition] = built["pool"]
	var is_godmode: bool = bool(built["godmode"])
	var role_cfg: Dictionary = _get_role_setup(base_pool)

	# 支柱 1：纯结构认知审计（完全不读 mechanic_tags，同时提取本卡池 1 费基础线性期望供 Schultz RPE 归一化）
	var p1_static: Dictionary = _audit_pillar1_static_cognition(pool)
	var base_1cost_linear: float = float(p1_static.get("base_1cost_linear", 9.0))

	# 按稀有度分桶（模拟真实单角色自然掉率：普通战 60/32/8，精英 30/50/20，Boss 0/25/75）
	var by_rar: Dictionary = {"common": [], "uncommon": [], "rare": []}
	for d in pool:
		if by_rar.has(d.rarity):
			(by_rar[d.rarity] as Array).append(d)

	# 五维真人体感遥测累计器（Novice vs Expert + Random 基线）
	var exp_clears: int = 0
	var nov_clears: int = 0
	var rnd_clears: int = 0
	var exp_act1_clears: int = 0
	var nov_act1_clears: int = 0
	var exp_floors_sum: float = 0.0
	var nov_floors_sum: float = 0.0
	var rnd_floors_sum: float = 0.0
	var exp_norm_turns_sum: float = 0.0
	var exp_norm_fights: int = 0
	var nov_norm_turns_sum: float = 0.0
	var nov_norm_fights: int = 0
	var exp_modal_sum: int = 0
	var exp_turns_tot: int = 0
	var nov_clunk_turns: int = 0
	var nov_turns_tot: int = 0
	var exp_clutch_opps: int = 0
	var exp_clutch_saves: int = 0
	var exp_boss_win_hp_sum: float = 0.0
	var exp_boss_wins: int = 0
	var exp_act1_peak_sum: float = 0.0
	var exp_act1_peak_n: int = 0
	var exp_act3_peak_sum: float = 0.0
	var exp_act3_peak_n: int = 0

	# v4.0 新增真人体感遥测（Ely 悬念惊喜 + Schultz RPE + Browne 反贪心牌序熵 + Oudeyer 跨幕演进 + Juul 勉强过关）
	var exp_suspense_sum: float = 0.0
	var exp_comeback_sum: float = 0.0
	var exp_danger_turns: int = 0
	var exp_rpe_burst_turns: int = 0
	var exp_fights_tot: int = 0
	var exp_decision_turns: int = 0
	var exp_nontrivial_turns: int = 0
	var exp_order_spread_sum: float = 0.0
	var exp_mvp_div_sum: float = 0.0
	var exp_mvp_div_runs: int = 0
	var exp_act_deck_evol_sum: float = 0.0
	var exp_act_phys_evol_sum: float = 0.0
	var exp_act_evol_runs: int = 0
	var exp_barely_survived_fights: int = 0
	var exp_key_fights_won: int = 0

	# 因果反事实白板消融 + Shapley 双卡纯组合交互值 I(A,B) + 通关卡组集 + 物理产出向量
	var chem_deltas: Array[float] = []
	var chem_pos_cards: int = 0
	var chem_tested_cards: int = 0
	var pair_interactions: Array[float] = []
	var pair_synergy_hits: int = 0
	var pair_tested: int = 0
	var phys_vectors: Array[Array] = []
	var advanced_deck_sets: Array[Array] = []
	var highlight_card_counts: Dictionary = {}
	var highlight_runs: int = 0
	var deck_card_freq: Dictionary = {}
	var run_seeds_used: Array[int] = []
	var run_exp_floors_each: Array[int] = []

	for r_i in range(nruns):
		var run_seed: int = sseed + r_i * 131 + 19
		run_seeds_used.append(run_seed)
		var exp_res: Dictionary = _simulate_campaign(cdb, by_rar, pool, role_cfg, base_pool, "expert", run_seed, is_godmode, base_1cost_linear, {})
		var nov_res: Dictionary = _simulate_campaign(cdb, by_rar, pool, role_cfg, base_pool, "novice", run_seed, is_godmode, base_1cost_linear, {})
		var rnd_res: Dictionary = _simulate_campaign(cdb, by_rar, pool, role_cfg, base_pool, "random", run_seed, is_godmode, base_1cost_linear, {})
		run_exp_floors_each.append(int(exp_res["floors"]))

		if bool(exp_res["cleared"]):
			exp_clears += 1
		if bool(nov_res["cleared"]):
			nov_clears += 1
		if bool(rnd_res["cleared"]):
			rnd_clears += 1
		if int(exp_res["floors"]) >= 12:
			exp_act1_clears += 1
		if int(nov_res["floors"]) >= 12:
			nov_act1_clears += 1

		exp_floors_sum += float(exp_res["floors"])
		nov_floors_sum += float(nov_res["floors"])
		rnd_floors_sum += float(rnd_res["floors"])
		exp_norm_turns_sum += float(exp_res["norm_turns_sum"])
		exp_norm_fights += int(exp_res["norm_fights"])
		nov_norm_turns_sum += float(nov_res["norm_turns_sum"])
		nov_norm_fights += int(nov_res["norm_fights"])
		exp_modal_sum += int(exp_res["modal_choices"])
		exp_turns_tot += int(exp_res["total_turns"])
		nov_clunk_turns += int(nov_res["clunk_turns"])
		nov_turns_tot += int(nov_res["total_turns"])
		exp_clutch_opps += int(exp_res["clutch_opps"])
		exp_clutch_saves += int(exp_res["clutch_saves"])
		exp_boss_win_hp_sum += float(exp_res["boss_win_hp_sum"])
		exp_boss_wins += int(exp_res["boss_wins"])
		if float(exp_res["act1_peak"]) > 0.0:
			exp_act1_peak_sum += float(exp_res["act1_peak"])
			exp_act1_peak_n += 1
		if float(exp_res["act3_peak"]) > 0.0:
			exp_act3_peak_sum += float(exp_res["act3_peak"])
			exp_act3_peak_n += 1

		exp_suspense_sum += float(exp_res["suspense_sum"])
		exp_comeback_sum += float(exp_res["comeback_sum"])
		exp_danger_turns += int(exp_res["danger_turns"])
		exp_rpe_burst_turns += int(exp_res["rpe_burst_turns"])
		exp_fights_tot += int(exp_res["fights_tot"])
		exp_decision_turns += int(exp_res["decision_turns"])
		exp_nontrivial_turns += int(exp_res["nontrivial_turns"])
		exp_order_spread_sum += float(exp_res["order_spread_sum"])
		if float(exp_res["mvp_div"]) >= 0.0:
			exp_mvp_div_sum += float(exp_res["mvp_div"])
			exp_mvp_div_runs += 1
		if float(exp_res["act_deck_evol"]) >= 0.0:
			exp_act_deck_evol_sum += float(exp_res["act_deck_evol"])
			exp_act_phys_evol_sum += float(exp_res["act_phys_evol"])
			exp_act_evol_runs += 1
		exp_barely_survived_fights += int(exp_res["barely_survived_fights"])
		exp_key_fights_won += int(exp_res["key_fights_won"])

		var h_cid: String = str(exp_res["top_highlight_card"])
		if not h_cid.is_empty():
			highlight_card_counts[h_cid] = int(highlight_card_counts.get(h_cid, 0)) + 1
			highlight_runs += 1

		var seen_in_this_deck: Dictionary = {}
		for raw_c0 in (exp_res["deck"] as Array):
			var bc0: String = str(raw_c0).trim_suffix("+")
			if not (bc0 in BASIC_IDS) and not seen_in_this_deck.has(bc0):
				seen_in_this_deck[bc0] = true
				deck_card_freq[bc0] = int(deck_card_freq.get(bc0, 0)) + 1

		if int(exp_res["floors"]) >= 8:
			phys_vectors.append(exp_res["phys_vec"])
			var nb_set: Array[String] = []
			for raw_c in (exp_res["deck"] as Array):
				var bc: String = str(raw_c).trim_suffix("+")
				if not (bc in BASIC_IDS) and not nb_set.has(bc):
					nb_set.append(bc)
			if nb_set.size() >= 3:
				advanced_deck_sets.append(nb_set)

		# 对 Expert 成型卡组做同种子同费白板替换反事实消融 + Shapley 双卡超加性组合测试
		var final_deck: Array[String] = exp_res["deck"]
		var abl: Dictionary = _run_counterfactual_ablation(cdb, final_deck, role_cfg, base_pool, run_seed + 5003, is_godmode, base_1cost_linear)
		for dv in abl["deltas"]:
			chem_deltas.append(float(dv))
			chem_tested_cards += 1
			if float(dv) > 2.5:
				chem_pos_cards += 1
		for iv in abl["pair_interactions"]:
			pair_interactions.append(float(iv))
			pair_tested += 1
			if float(iv) > 2.0:
				pair_synergy_hits += 1

	# ===== 缺核次优拼凑测试（Core-Deprivation Improvisation）：禁掉 Top-3 最核心牌，检验“拿不到核心牌时用次好/第三好混搭过关”的鲁棒性 =====
	var core_rank: Array[Dictionary] = []
	for cid_k in deck_card_freq.keys():
		var w_core: int = int(deck_card_freq[cid_k]) + int(highlight_card_counts.get(cid_k, 0)) * 2
		core_rank.append({"id": str(cid_k), "w": w_core})
	core_rank.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["w"]) > int(b["w"]))
	var banned_top3: Dictionary = {}
	for bi in range(mini(3, core_rank.size())):
		banned_top3[str(core_rank[bi]["id"])] = true

	var depr_n: int = maxi(2, int(ceil(float(nruns) * 0.5)))
	depr_n = mini(depr_n, run_seeds_used.size())
	var deprived_floors_sum: float = 0.0
	var paired_full_floors_sum: float = 0.0
	for di in range(depr_n):
		var d_res: Dictionary = _simulate_campaign(cdb, by_rar, pool, role_cfg, base_pool, "expert", run_seeds_used[di], is_godmode, base_1cost_linear, banned_top3)
		deprived_floors_sum += float(d_res["floors"])
		paired_full_floors_sum += float(run_exp_floors_each[di])

	var modal_per_turn: float = float(exp_modal_sum) / float(maxi(1, exp_turns_tot))
	var chem_sum: float = 0.0
	for dv in chem_deltas:
		chem_sum += dv
	var pair_inter_sum: float = 0.0
	for iv in pair_interactions:
		pair_inter_sum += iv

	return {
		"key": skey,
		"base_pool": base_pool,
		"mutation": mutation,
		"runs": nruns,
		"pillar1_static": p1_static,
		"modal_choices_sum": exp_modal_sum,
		"expert_turns_tot": exp_turns_tot,
		"modal_per_turn": snappedf(modal_per_turn, 0.001),
		"expert_clears": exp_clears,
		"novice_clears": nov_clears,
		"random_clears": rnd_clears,
		"expert_act1_clears": exp_act1_clears,
		"novice_act1_clears": nov_act1_clears,
		"expert_floors_sum": exp_floors_sum,
		"novice_floors_sum": nov_floors_sum,
		"random_floors_sum": rnd_floors_sum,
		"expert_norm_turns_sum": exp_norm_turns_sum,
		"expert_norm_fights": exp_norm_fights,
		"novice_norm_turns_sum": nov_norm_turns_sum,
		"novice_norm_fights": nov_norm_fights,
		"novice_clunk_turns": nov_clunk_turns,
		"novice_turns_tot": nov_turns_tot,
		"clutch_opps": exp_clutch_opps,
		"clutch_saves": exp_clutch_saves,
		"boss_win_hp_sum": exp_boss_win_hp_sum,
		"boss_wins": exp_boss_wins,
		"act1_peak_sum": exp_act1_peak_sum,
		"act1_peak_n": exp_act1_peak_n,
		"act3_peak_sum": exp_act3_peak_sum,
		"act3_peak_n": exp_act3_peak_n,
		"suspense_sum": snappedf(exp_suspense_sum, 0.001),
		"comeback_sum": snappedf(exp_comeback_sum, 0.001),
		"danger_turns": exp_danger_turns,
		"rpe_burst_turns": exp_rpe_burst_turns,
		"expert_fights_tot": exp_fights_tot,
		"decision_turns": exp_decision_turns,
		"nontrivial_turns": exp_nontrivial_turns,
		"order_spread_sum": snappedf(exp_order_spread_sum, 0.01),
		"mvp_div_sum": snappedf(exp_mvp_div_sum, 0.001),
		"mvp_div_runs": exp_mvp_div_runs,
		"act_deck_evol_sum": snappedf(exp_act_deck_evol_sum, 0.001),
		"act_phys_evol_sum": snappedf(exp_act_phys_evol_sum, 0.001),
		"act_evol_runs": exp_act_evol_runs,
		"barely_survived_fights": exp_barely_survived_fights,
		"key_fights_won": exp_key_fights_won,
		"deprived_floors_sum": deprived_floors_sum,
		"paired_full_floors_sum": paired_full_floors_sum,
		"banned_top3": banned_top3.keys(),
		"chem_delta_sum": snappedf(chem_sum, 0.01),
		"chem_pos_cards": chem_pos_cards,
		"chem_tested_cards": chem_tested_cards,
		"pair_inter_sum": snappedf(pair_inter_sum, 0.01),
		"pair_synergy_hits": pair_synergy_hits,
		"pair_tested": pair_tested,
		"phys_vectors": phys_vectors,
		"advanced_deck_sets": advanced_deck_sets,
		"highlight_counts": highlight_card_counts,
		"highlight_runs": highlight_runs
	}


## ==================== 支柱 1：纯结构认知审计（零 mechanic_tags） ====================

func _audit_pillar1_static_cognition(pool: Array[CardDefinition]) -> Dictionary:
	var n_total: int = pool.size()
	var n_common: int = 0
	var n_uncommon: int = 0
	var n_rare: int = 0
	var c_nwo_ok: int = 0
	var c_bloat3: int = 0
	var all_simple1: int = 0
	var all_bloat3: int = 0
	var all_modal_cards: int = 0
	var sum_actions: float = 0.0
	var sum_chars: float = 0.0
	var concepts: Dictionary = {}
	var linear_per_cost_sum: float = 0.0
	var linear_per_cost_n: int = 0

	for d in pool:
		var atom_actions: int = 0
		var cond_dyn: int = 0
		var is_modal: bool = false
		for eff in d.effects:
			if not (eff is Dictionary):
				continue
			var ed: Dictionary = eff
			var et: String = str(ed.get("type", ""))
			if et == "conditional":
				cond_dyn += 1
				var subs: Variant = ed.get("then_actions", [])
				atom_actions += maxi(1, (subs as Array).size()) if (subs is Array) else 1
				concepts["cond"] = true
			elif et == "register_rule":
				atom_actions += 1
				var rconds: Variant = ed.get("conditions", [])
				if rconds is Array and not (rconds as Array).is_empty():
					cond_dyn += 1
				var racts: Variant = ed.get("actions", [])
				if racts is Array and (racts as Array).size() > 1:
					atom_actions += (racts as Array).size() - 1
				concepts["trig:" + str(ed.get("trigger", ""))] = true
			else:
				atom_actions += 1
				if (ed.get("amount", 0) is Dictionary) or (ed.get("hits", 1) is Dictionary) or (ed.get("count", 1) is Dictionary):
					cond_dyn += 1
				if str(ed.get("mode", "")) == "choose" or et in ["schedule_copy_next_turn", "grant_sly_in_hand", "copy_card_in_hand", "upgrade_hand", "discard_to_draw_top"]:
					is_modal = true
				if et == "apply_status":
					concepts["st:" + str(ed.get("status", ""))] = true
				elif et == "add_card_to_pile":
					concepts["tok:" + str(ed.get("card_id", ""))] = true
				elif et in ["channel_orb", "evoke_orb", "forge", "summon_osty", "borrow_energy", "detonate_block", "reboot_deck"]:
					concepts["mech:" + et] = true
		if not d.cost_modifiers.is_empty():
			cond_dyn += d.cost_modifiers.size()
		if not d.play_conditions.is_empty():
			cond_dyn += d.play_conditions.size()
		if d.sly:
			concepts["kw:sly"] = true
		for kw in d.keywords:
			concepts["kw:" + str(kw)] = true

		var clean_desc: String = d.description_template.replace("{damage}", "10").replace("{block}", "10").replace(" ", "")
		var chars: int = clean_desc.length()
		sum_actions += float(atom_actions)
		sum_chars += float(chars)
		# 统计本卡池白/蓝卡的单费直接攻防面板基线（供 Schultz RPE 衡量超线性爆发，自动消除纯数值×1.6膨胀作弊）
		if d.rarity in ["common", "uncommon"] and d.type in ["attack", "skill"] and not d.is_x_cost:
			var raw_out: float = 0.0
			for eff_l in d.effects:
				if eff_l is Dictionary:
					var ed_l: Dictionary = eff_l
					var et_l: String = str(ed_l.get("type", ""))
					if et_l == "damage" and not (ed_l.get("amount", 0) is Dictionary) and not (ed_l.get("hits", 1) is Dictionary):
						raw_out += float(int(ed_l.get("amount", 0)) * maxi(1, int(ed_l.get("hits", 1))))
					elif et_l == "block" and not (ed_l.get("amount", 0) is Dictionary):
						raw_out += float(int(ed_l.get("amount", 0))) * 0.8
			if raw_out > 0.0:
				linear_per_cost_sum += raw_out / float(maxi(1, d.cost))
				linear_per_cost_n += 1
		var is_s1: bool = (atom_actions <= 1 and cond_dyn == 0)
		var is_b3: bool = (atom_actions >= 3 or (atom_actions >= 2 and cond_dyn >= 1))
		if is_s1:
			all_simple1 += 1
		if is_b3:
			all_bloat3 += 1
		if is_modal:
			all_modal_cards += 1
		if d.rarity == "common":
			n_common += 1
			if atom_actions <= 2 and cond_dyn == 0:
				c_nwo_ok += 1
			if is_b3:
				c_bloat3 += 1
		elif d.rarity == "uncommon":
			n_uncommon += 1
		elif d.rarity == "rare":
			n_rare += 1

	return {
		"total_cards": n_total,
		"common_cards": n_common,
		"uncommon_cards": n_uncommon,
		"rare_cards": n_rare,
		"common_nwo_ok_pct": snappedf(float(c_nwo_ok) * 100.0 / float(maxi(1, n_common)), 0.1),
		"common_bloat3_pct": snappedf(float(c_bloat3) * 100.0 / float(maxi(1, n_common)), 0.1),
		"simple1_pct": snappedf(float(all_simple1) * 100.0 / float(maxi(1, n_total)), 0.1),
		"bloat3_pct": snappedf(float(all_bloat3) * 100.0 / float(maxi(1, n_total)), 0.1),
		"modal_card_pct": snappedf(float(all_modal_cards) * 100.0 / float(maxi(1, n_total)), 0.1),
		"avg_actions": snappedf(sum_actions / float(maxi(1, n_total)), 0.01),
		"avg_chars": snappedf(sum_chars / float(maxi(1, n_total)), 0.1),
		"concept_count": concepts.size(),
		"base_1cost_linear": snappedf(maxf(7.5, linear_per_cost_sum / float(maxi(1, linear_per_cost_n))), 0.1)
	}


## ==================== 支柱 2：完整 30 节点三幕爬塔（含商店删牌/买卡/火堆/精英遗物） ====================

func _simulate_campaign(
		cdb: CardDatabase,
		by_rar: Dictionary,
		pool: Array[CardDefinition],
		role_cfg: Dictionary,
		base_pool: String,
		agent_kind: String,
		run_seed: int,
		is_godmode: bool,
		base_1cost_linear: float = 9.0,
		banned_ids: Dictionary = {}
	) -> Dictionary:
	var rng := SeededRNG.new(run_seed)
	var deck: Array[String] = []
	for cid in (role_cfg["starter_deck"] as Array):
		deck.append(str(cid))
	var relics: Array[Dictionary] = [(role_cfg["starter_relic"] as Dictionary).duplicate(true)]
	var max_hp: int = int(role_cfg["max_hp"])
	var cur_hp: int = max_hp
	var gold: int = 99
	var max_energy: int = 3
	var bonus_draw: int = 0
	var bless_str: int = 0
	var bless_dex: int = 0
	var floors: int = 0
	var cleared: bool = false

	var norm_turns_sum: float = 0.0
	var norm_fights: int = 0
	var modal_choices: int = 0
	var total_turns: int = 0
	var clunk_turns: int = 0
	var clutch_opps: int = 0
	var clutch_saves: int = 0
	var boss_win_hp_sum: float = 0.0
	var boss_wins: int = 0
	var act1_peak: float = 0.0
	var act3_peak: float = 0.0
	var top_hl_val: float = 0.0
	var top_hl_card: String = ""
	# v4.0 累计器
	var suspense_sum: float = 0.0
	var comeback_sum: float = 0.0
	var danger_turns: int = 0
	var rpe_burst_turns: int = 0
	var fights_tot: int = 0
	var decision_turns: int = 0
	var nontrivial_turns: int = 0
	var order_spread_sum: float = 0.0
	var fight_mvps: Array[String] = []
	var barely_survived_fights: int = 0
	var key_fights_won: int = 0
	var has_act1_snap: bool = false
	var act1_nb_set: Dictionary = {}
	var act1_phys_snap: Array[float] = []
	# 8 维纯物理产出累积：[0]单段重击 [1]多段连击 [2]毒/灾厄DOT [3]主动甲 [4]被动/触发甲 [5]球/星/奥斯提 [6]额外抽牌 [7]额外回能/0费
	var phys_acc: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

	var ctrl := CombatController.new(cdb, _enemy_db)
	var role_to_subpool: Dictionary = {
		"m2_role_01": "mode2_chrono",
		"m2_role_02": "mode2_resonance",
		"m2_role_03": "mode2_trickster",
		"m2_role_04": "mode2_alchemy"
	}
	var eff_pool: String = str(role_to_subpool.get(base_pool, base_pool))
	var allowed_pools: Array[String] = [eff_pool]

	# 每幕 12 个核心节点（1:1 对齐 RunMapService 真实路线：弱池发育、商店药剂/删牌、营火、中期宝箱遗物、精英、奇遇、决战营火、守关 Boss；3 幕 = 36 层）
	var act_plan: Array[String] = ["weak", "weak", "normal", "shop", "rest", "chest", "elite", "normal", "event", "shop", "rest", "boss"]

	for act_idx in range(3):
		if cur_hp <= 0:
			break
		var act_enc: Dictionary = _act_encounters.get(act_idx, _act_encounters[0])
		for step_i in range(act_plan.size()):
			var ntype: String = act_plan[step_i]
			if ntype == "rest":
				floors += 1
				var heal_thresh: float = 0.58 if agent_kind == "expert" else 0.72
				if float(cur_hp) < float(max_hp) * heal_thresh:
					cur_hp = mini(max_hp, cur_hp + int(round(float(max_hp) * 0.30)))
				else:
					_upgrade_best_card_in_deck(cdb, deck, agent_kind, rng)
				continue
			elif ntype == "chest":
				floors += 1
				var crelic: Dictionary = _pick_random_run_relic(rng, relics)
				if not crelic.is_empty():
					relics.append(crelic)
				gold += 25
				continue
			elif ntype == "event":
				floors += 1
				if float(cur_hp) < float(max_hp) * 0.52:
					cur_hp = mini(max_hp, cur_hp + int(round(float(max_hp) * 0.25)))
				elif agent_kind == "expert" and deck.size() > 12 and rng.randf() < 0.5:
					var erm: int = _find_removable_basic(deck)
					if erm >= 0:
						deck.remove_at(erm)
					else:
						_upgrade_best_card_in_deck(cdb, deck, agent_kind, rng)
				else:
					_upgrade_best_card_in_deck(cdb, deck, agent_kind, rng)
				continue
			elif ntype == "shop":
				floors += 1
				# 残血时优先购买商店治疗药剂（45G 回 20 HP，与 RunMapService 同源）
				if float(cur_hp) < float(max_hp) * 0.60 and gold >= 45:
					cur_hp = mini(max_hp, cur_hp + 20)
					gold -= 45
				# 商店删基础牌（Expert 优先删 strike/defend 精简卡组，模拟真实杀戮尖塔精简爽感！）
				if agent_kind == "expert" and gold >= 75 and deck.size() > 11:
					var rm_idx: int = _find_removable_basic(deck)
					if rm_idx >= 0:
						deck.remove_at(rm_idx)
						gold -= 75
				# 商店买 1 张合适牌
				if gold >= 55:
					var shop_offers: Array[CardDefinition] = _roll_offers(by_rar, pool, rng, "elite", 5, banned_ids)
					var bought: CardDefinition = _choose_draft_card(cdb, deck, shop_offers, agent_kind, rng, act_idx, true)
					if bought != null:
						var price: int = 48 if bought.rarity == "common" else (72 if bought.rarity == "uncommon" else 125)
						if gold >= price:
							gold -= price
							deck.append(bought.id)
				continue

			# 战斗节点
			var tier_key: String = ntype
			var enc_list: Array = act_enc.get(tier_key, act_enc["normal"])
			if enc_list.is_empty():
				enc_list = act_enc["normal"]
			var enc: Dictionary = enc_list[rng.randi_range(0, enc_list.size() - 1)]
			var eids: Array[String] = []
			var raw_eids: Variant = enc.get("enemy_ids", enc.get("enemies", []))
			if raw_eids is Array:
				for e in (raw_eids as Array):
					eids.append(str(e))
			if eids.is_empty():
				eids = ["ceremonial_beast"] if ntype == "boss" else (["bygone_effigy"] if ntype == "elite" else ["phrog_parasite"])
			var c_tier: String = "boss" if ntype == "boss" else ("elite" if ntype == "elite" else "normal")
			var bonuses: Dictionary = {
				"max_energy": max_energy,
				"bonus_draw": bonus_draw,
				"start_strength": bless_str + (3 if is_godmode else 0),
				"start_dexterity": bless_dex + (3 if is_godmode else 0),
				"relics": relics,
				"allowed_card_pools": allowed_pools,
				"encounter_tier": c_tier
			}

			var fight_seed: int = run_seed + act_idx * 997 + step_i * 41
			var fres: Dictionary = _run_single_combat(ctrl, deck, eids, fight_seed, cur_hp, max_hp, bonuses, agent_kind, base_1cost_linear)
			fights_tot += 1
			total_turns += int(fres["turns"])
			modal_choices += int(fres["modal_choices"])
			clunk_turns += int(fres["clunk_turns"])
			clutch_opps += int(fres["clutch_opps"])
			clutch_saves += int(fres["clutch_saves"])
			suspense_sum += float(fres["suspense"])
			comeback_sum += float(fres["comeback"])
			danger_turns += int(fres["danger_turns"])
			rpe_burst_turns += int(fres["rpe_burst_turns"])
			decision_turns += int(fres["decision_turns"])
			nontrivial_turns += int(fres["nontrivial_turns"])
			order_spread_sum += float(fres["order_spread_sum"])
			if c_tier == "normal":
				norm_turns_sum += float(fres["turns"])
				norm_fights += 1
			var pk: float = float(fres["peak_out"])
			if act_idx == 0 and pk > act1_peak:
				act1_peak = pk
			if act_idx == 2 and pk > act3_peak:
				act3_peak = pk
			var pk_card: String = str(fres["peak_card"])
			if pk > top_hl_val and not pk_card.is_empty():
				top_hl_val = pk
				top_hl_card = pk_card
			var pv: Array = fres["phys_vec"]
			for pi in range(8):
				phys_acc[pi] += float(pv[pi])

			if not bool(fres["won"]):
				cur_hp = 0
				break

			floors += 1
			cur_hp = maxi(1, int(fres["end_hp"]))
			if not pk_card.is_empty():
				fight_mvps.append(pk_card)
			if c_tier in ["elite", "boss"]:
				key_fights_won += 1
				var end_ratio: float = float(cur_hp) / float(maxi(1, max_hp))
				if float(fres["min_hp_ratio"]) <= 0.48 or end_ratio <= 0.50:
					barely_survived_fights += 1
			if c_tier == "boss":
				boss_wins += 1
				boss_win_hp_sum += float(cur_hp) / float(maxi(1, max_hp))
				# 第 1 幕通关快照（供 Oudeyer 跨幕持续演进率检验是否第 1 幕过早固化锁死）
				if act_idx == 0:
					has_act1_snap = true
					for raw_a1 in deck:
						var bc_a1: String = str(raw_a1).trim_suffix("+")
						if not (bc_a1 in BASIC_IDS):
							act1_nb_set[bc_a1] = true
					var ps1: float = 0.0
					for v1 in phys_acc:
						ps1 += v1
					for v1 in phys_acc:
						act1_phys_snap.append(v1 / maxf(1.0, ps1))
				# Boss 胜利（100% 对齐 RunMapService 跨幕祝福与休整）：
				max_hp += 6
				cur_hp = max_hp
				gold += 105
				if act_idx == 0:
					max_energy = 4
				elif act_idx == 1:
					# 第 2 幕 Boss 祝福：老手按卡组需求拿秘法典籍(+1抽+15血)或尖塔核能(5费)，新手随机拿祝福
					if agent_kind == "expert":
						bonus_draw += 1
						max_hp += 15
						cur_hp += 15
					else:
						bless_str += 2
						bless_dex += 2
				var brelic: Dictionary = _pick_random_run_relic(rng, relics)
				if not brelic.is_empty():
					relics.append(brelic)
				var boffers: Array[CardDefinition] = _roll_offers(by_rar, pool, rng, "boss", 5, banned_ids)
				var bpick: CardDefinition = _choose_draft_card(cdb, deck, boffers, agent_kind, rng, act_idx, false)
				if bpick != null:
					deck.append(bpick.id + ("+" if bpick.has_upgrade() and rng.randf() < 0.45 else ""))
				if act_idx == 2:
					cleared = true
			elif c_tier == "elite":
				gold += 40
				var erelic: Dictionary = _pick_random_run_relic(rng, relics)
				if not erelic.is_empty():
					relics.append(erelic)
				var eoffers: Array[CardDefinition] = _roll_offers(by_rar, pool, rng, "elite", 5, banned_ids)
				var epick: CardDefinition = _choose_draft_card(cdb, deck, eoffers, agent_kind, rng, act_idx, false)
				if epick != null:
					deck.append(epick.id + ("+" if epick.has_upgrade() and rng.randf() < 0.30 else ""))
			else:
				gold += 22
				var noffers: Array[CardDefinition] = _roll_offers(by_rar, pool, rng, "normal", 5, banned_ids)
				var npick: CardDefinition = _choose_draft_card(cdb, deck, noffers, agent_kind, rng, act_idx, true)
				if npick != null:
					deck.append(npick.id + ("+" if npick.has_upgrade() and act_idx >= 1 and rng.randf() < 0.22 else ""))

	# 归一化物理产出向量
	var psum: float = 0.0
	for v in phys_acc:
		psum += v
	var phys_norm: Array[float] = []
	for v in phys_acc:
		phys_norm.append(snappedf(v / maxf(1.0, psum), 0.001))

	# 计算跨遭遇 MVP 变招率（防单卡死公式复读）
	var mvp_div: float = -1.0
	if fight_mvps.size() >= 3:
		var uniq_m: Dictionary = {}
		for mc in fight_mvps:
			uniq_m[mc] = true
		mvp_div = float(uniq_m.size()) / float(fight_mvps.size())

	# 计算 Act1 -> 终局 卡组结构与物理输出重心演进距离（Oudeyer 持续调整反固化）
	var act_deck_evol: float = -1.0
	var act_phys_evol: float = -1.0
	if has_act1_snap and floors >= 16:
		var final_nb_set: Dictionary = {}
		for raw_fn in deck:
			var bc_fn: String = str(raw_fn).trim_suffix("+")
			if not (bc_fn in BASIC_IDS):
				final_nb_set[bc_fn] = true
		var inter_cnt: int = 0
		var union_set: Dictionary = act1_nb_set.duplicate()
		for k_fn in final_nb_set.keys():
			if act1_nb_set.has(k_fn):
				inter_cnt += 1
			union_set[k_fn] = true
		act_deck_evol = 1.0 - (float(inter_cnt) / float(maxi(1, union_set.size())))
		var l2_sq: float = 0.0
		for pi2 in range(mini(8, act1_phys_snap.size())):
			var df: float = float(phys_norm[pi2]) - float(act1_phys_snap[pi2])
			l2_sq += df * df
		act_phys_evol = sqrt(l2_sq)

	return {
		"cleared": cleared,
		"floors": floors,
		"deck": deck,
		"norm_turns_sum": norm_turns_sum,
		"norm_fights": norm_fights,
		"modal_choices": modal_choices,
		"total_turns": total_turns,
		"clunk_turns": clunk_turns,
		"clutch_opps": clutch_opps,
		"clutch_saves": clutch_saves,
		"boss_win_hp_sum": boss_win_hp_sum,
		"boss_wins": boss_wins,
		"act1_peak": act1_peak,
		"act3_peak": act3_peak,
		"top_highlight_card": top_hl_card,
		"phys_vec": phys_norm,
		"suspense_sum": suspense_sum,
		"comeback_sum": comeback_sum,
		"danger_turns": danger_turns,
		"rpe_burst_turns": rpe_burst_turns,
		"fights_tot": fights_tot,
		"decision_turns": decision_turns,
		"nontrivial_turns": nontrivial_turns,
		"order_spread_sum": order_spread_sum,
		"mvp_div": mvp_div,
		"act_deck_evol": act_deck_evol,
		"act_phys_evol": act_phys_evol,
		"barely_survived_fights": barely_survived_fights,
		"key_fights_won": key_fights_won
	}


func _pick_random_run_relic(rng: SeededRNG, owned: Array[Dictionary]) -> Dictionary:
	var pool_r: Array[Dictionary] = [
		{"id": "v3_r_vajra", "name": "金刚杵", "effects": {"start_player_status": {"strength": 1}}},
		{"id": "v3_r_oddly", "name": "光滑石", "effects": {"start_player_status": {"dexterity": 1}}},
		{"id": "v3_r_anchor", "name": "锚", "effects": {"start_block": 10}},
		{"id": "v3_r_bag", "name": "准备背包", "effects": {"first_turn_extra_draw": 2}},
		{"id": "v3_r_lantern", "name": "灯笼", "effects": {"first_turn_energy": 1}},
		{"id": "v3_r_meat", "name": "骨头上的肉", "effects": {"post_combat_heal": 5}},
		{"id": "v3_r_pantograph", "name": "缩放仪", "effects": {"boss_start_heal": 25}},
		{"id": "v3_r_marble", "name": "弹珠袋", "effects": {"start_all_enemies_status": {"vulnerable": 1}}},
		{"id": "v3_r_mask", "name": "红面具", "effects": {"start_all_enemies_status": {"weak": 1}}},
		{"id": "v3_r_scales", "name": "铜制鳞片", "effects": {"start_player_status": {"thorns": 3}}}
	]
	var owned_ids: Dictionary = {}
	for o in owned:
		owned_ids[str(o.get("id", ""))] = true
	var cands: Array[Dictionary] = []
	for r in pool_r:
		if not owned_ids.has(str(r["id"])):
			cands.append(r)
	if cands.is_empty():
		return {}
	return cands[rng.randi_range(0, cands.size() - 1)].duplicate(true)


func _roll_offers(by_rar: Dictionary, pool: Array[CardDefinition], rng: SeededRNG, tier: String, cnt: int, banned_ids: Dictionary = {}) -> Array[CardDefinition]:
	var out: Array[CardDefinition] = []
	var seen: Dictionary = {}
	for _i in range(cnt * 4):
		if out.size() >= cnt:
			break
		var rv: float = rng.randf()
		var target_r: String = "common"
		if tier == "boss":
			target_r = "rare" if rv < 0.78 else "uncommon"
		elif tier == "elite":
			target_r = "common" if rv < 0.32 else ("uncommon" if rv < 0.80 else "rare")
		else:
			target_r = "common" if rv < 0.60 else ("uncommon" if rv < 0.92 else "rare")
		var bucket: Array = by_rar.get(target_r, pool)
		if bucket.is_empty():
			bucket = pool
		if bucket.is_empty():
			break
		var cand: CardDefinition = bucket[rng.randi_range(0, bucket.size() - 1)]
		if banned_ids.has(cand.id):
			continue
		if not seen.has(cand.id):
			seen[cand.id] = true
			out.append(cand)
	return out


func _find_removable_basic(deck: Array[String]) -> int:
	for i in range(deck.size()):
		if deck[i].trim_suffix("+") in ["strike", "strike_ironclad", "strike_silent", "strike_defect", "strike_regent", "strike_necrobinder"]:
			return i
	for i in range(deck.size()):
		if deck[i].trim_suffix("+") in ["defend", "defend_ironclad", "defend_silent", "defend_defect", "defend_regent", "defend_necrobinder"]:
			return i
	return -1


func _upgrade_best_card_in_deck(cdb: CardDatabase, deck: Array[String], agent_kind: String, rng: SeededRNG) -> void:
	var best_idx: int = -1
	var best_sc: float = -999.0
	for i in range(deck.size()):
		if deck[i].ends_with("+"):
			continue
		var d: CardDefinition = cdb.get_card(deck[i])
		if d == null or not d.has_upgrade():
			continue
		var sc: float = 0.0
		if agent_kind == "novice" or agent_kind == "random":
			sc = rng.randf() * 10.0 + (2.0 if d.type == "attack" else 0.0)
		else:
			if not (d.id in BASIC_IDS):
				sc += 12.0
			if d.type == "power":
				sc += 10.0
			if d.rarity == "rare":
				sc += 8.0
			elif d.rarity == "uncommon":
				sc += 4.0
			if d.get_cost(true) < d.cost:
				sc += 12.0
		if sc > best_sc:
			best_sc = sc
			best_idx = i
	if best_idx >= 0:
		deck[best_idx] = deck[best_idx] + "+"


func _choose_draft_card(
		cdb: CardDatabase,
		deck: Array[String],
		offers: Array[CardDefinition],
		agent_kind: String,
		rng: SeededRNG,
		act_idx: int,
		allow_skip: bool
	) -> CardDefinition:
	if offers.is_empty():
		return null
	if agent_kind == "random":
		if allow_skip and deck.size() >= 22 and rng.randf() < 0.35:
			return null
		return offers[rng.randi_range(0, offers.size() - 1)]

	# 严禁读取 mechanic_tags！完全靠真实效果面板与卡组攻防/运转结构决策
	var atk_cnt: int = 0
	var def_cnt: int = 0
	var pwr_cnt: int = 0
	for raw in deck:
		var d0: CardDefinition = cdb.get_card(raw.trim_suffix("+"))
		if d0 == null:
			continue
		if d0.type == "attack":
			atk_cnt += 1
		elif d0.type == "skill":
			def_cnt += 1
		elif d0.type == "power":
			pwr_cnt += 1

	var best_def: CardDefinition = null
	var best_sc: float = -999.0
	for cand in offers:
		var sc: float = 0.0
		if agent_kind == "novice":
			# 新手代理：只看单张卡最表层的直观攻防面板，看不懂复杂条件与能力成长
			sc = _estimate_naive_card_appeal(cand) + rng.randf() * 4.0
		else:
			# 老手代理：看卡组结构缺口 + 实际效果价值 + 能力引擎与过牌/产费 + 精简卡组纪律（无任何 tags！）
			sc = _estimate_expert_draft_value(cand, atk_cnt, def_cnt, pwr_cnt, deck.size(), act_idx) + rng.randf() * 2.5
		if sc > best_sc:
			best_sc = sc
			best_def = cand

	if allow_skip and agent_kind == "expert" and deck.size() >= 20 and best_sc < 14.0:
		return null
	return best_def


func _estimate_naive_card_appeal(d: CardDefinition) -> float:
	var sc: float = 4.0
	for eff in d.effects:
		if not (eff is Dictionary):
			continue
		var ed: Dictionary = eff
		var et: String = str(ed.get("type", ""))
		if et == "damage":
			var a: int = int(ed.get("amount", 6)) if not (ed.get("amount", 0) is Dictionary) else 6
			var h: int = maxi(1, int(ed.get("hits", 1))) if not (ed.get("hits", 1) is Dictionary) else 1
			sc += float(a * h) * 0.9
		elif et == "block":
			var b: int = int(ed.get("amount", 5)) if not (ed.get("amount", 0) is Dictionary) else 5
			sc += float(b) * 0.75
		elif et == "apply_status" and str(ed.get("status", "")) == "poison":
			sc += float(int(ed.get("amount", 3))) * 1.1
	return sc / maxf(1.0, float(maxi(1, d.cost)))


func _estimate_expert_draft_value(d: CardDefinition, atk_cnt: int, def_cnt: int, pwr_cnt: int, deck_sz: int, act_idx: int) -> float:
	var sc: float = 8.0
	if d.rarity == "rare":
		sc += 6.5
	elif d.rarity == "uncommon":
		sc += 3.5
	if d.type == "power":
		sc += 14.0 if pwr_cnt < 4 else (4.0 if pwr_cnt < 7 else -4.0)
	if d.type == "attack" and atk_cnt < 7:
		sc += 5.0
	if d.type == "skill" and def_cnt < 7:
		sc += 4.5
	if d.cost == 0 and not d.is_x_cost:
		sc += 5.5
	for eff in d.effects:
		if not (eff is Dictionary):
			continue
		var ed: Dictionary = eff
		var et: String = str(ed.get("type", ""))
		match et:
			"damage":
				var a: int = int(ed.get("amount", 7)) if not (ed.get("amount", 0) is Dictionary) else 11
				var h: int = maxi(1, int(ed.get("hits", 1))) if not (ed.get("hits", 1) is Dictionary) else 2
				var mult_aoe: float = 1.35 if str(ed.get("target", "")) == "all_enemies" else 1.0
				sc += float(a * h) * 0.65 * mult_aoe
			"block":
				var b: int = int(ed.get("amount", 6)) if not (ed.get("amount", 0) is Dictionary) else 10
				sc += float(b) * 0.65
			"draw":
				sc += float(int(ed.get("amount", 1))) * 5.0
			"gain_energy", "borrow_energy", "gain_stars":
				sc += float(int(ed.get("amount", 1))) * 6.5
			"apply_status":
				var sid: String = str(ed.get("status", ""))
				if sid in ["strength", "dexterity", "focus", "barricade", "corruption", "echo_form"]:
					sc += 12.0
				elif sid in ["vulnerable", "weak", "poison", "doom"]:
					sc += 6.5
				else:
					sc += 4.0
			"register_rule", "channel_orb", "evoke_orb", "forge", "summon_osty", "multiply_status", "trigger_poison", "detonate_block":
				sc += 9.5
	if deck_sz >= 18 and d.rarity == "common" and d.type == "attack":
		sc -= 4.0
	if act_idx >= 1 and d.cost >= 3 and d.type != "power":
		sc -= 2.5
	return sc


## ==================== 单场战斗执行器（Novice 直觉 vs Expert 无剧本状态快照 Beam Search） ====================

func _run_single_combat(
		ctrl: CombatController,
		deck: Array[String],
		enemy_ids: Array[String],
		fight_seed: int,
		cur_hp: int,
		max_hp: int,
		bonuses: Dictionary,
		agent_kind: String,
		base_1cost_linear: float = 9.0
	) -> Dictionary:
	# 单角色套牌采用进阶基准难度 level=2 (敌血攻 82%)，标定 STS2 官方单角色三幕老手通关率至 10%~25% 真实硬核甜区
	ctrl.start_combat(deck, enemy_ids, fight_seed, "测试者", 2, cur_hp, max_hp, bonuses)
	var st: CombatState = ctrl.state
	var ehp_init: int = maxi(1, _calc_total_enemy_hp(st))
	var turns: int = 0
	var modal_choices: int = 0
	var clunk_turns: int = 0
	var clutch_opps: int = 0
	var clutch_saves: int = 0
	var peak_out: float = 0.0
	var peak_card: String = ""
	var suspense: float = 0.0
	var comeback: float = 0.0
	var danger_turns: int = 0
	var rpe_burst_turns: int = 0
	var decision_turns: int = 0
	var nontrivial_turns: int = 0
	var order_spread_sum: float = 0.0
	var min_hp_ratio: float = float(st.player.hp) / float(maxi(1, max_hp))
	var phys_vec: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

	while not st.is_combat_over() and turns < MAX_TURNS_COMBAT:
		turns += 1
		var incoming_start: int = _calc_total_incoming(st)
		var hp_before: int = st.player.hp
		var blk_before: int = st.player.block
		var stag_before: int = st.player.get_status("stagger_shield")
		var osty_before: int = st.osty_hp if st.is_osty_alive() else 0
		var ehp_before: int = _calc_total_enemy_hp(st)
		# Ely, Frankel & Kamenica (2015, JPE) 回合初先验胜率信念 p_pre
		var surv_pre: float = float(hp_before + blk_before + stag_before + osty_before - incoming_start) / float(maxi(1, max_hp))
		var erem_pre: float = float(ehp_before) / float(ehp_init)
		var p_pre: float = _sigmoid(3.0 * surv_pre - 2.2 * erem_pre - 0.15)
		if p_pre < 0.45:
			danger_turns += 1

		var turn_card_contrib: Dictionary = {}
		var plays: int = 0

		if agent_kind == "expert" and turns <= 10:
			# 无剧本状态快照 Turn Beam Search：真刀真枪在克隆引擎上试打不同出牌顺序，选回合终态评分最高序列！
			var binfo: Dictionary = _beam_search_turn_plan(ctrl)
			var plan: Array = binfo.get("plan", [])
			if bool(binfo["is_decision"]):
				decision_turns += 1
				order_spread_sum += float(binfo["order_spread"])
				if bool(binfo["is_nontrivial"]):
					nontrivial_turns += 1
			for step in plan:
				if st.phase != CombatState.Phase.PLAYER_TURN or st.is_combat_over() or plays >= MAX_PLAYS_TURN:
					break
				var uid: int = int(step["uid"])
				var tgt: int = int(step["target"])
				if not ctrl.can_play_card(uid):
					continue
				var played_def: CardDefinition = _find_hand_def(st, uid)
				var evs: Array[Dictionary] = ctrl.play_card(uid, tgt)
				var res_m: int = _resolve_pending_choices(ctrl, evs, true)
				modal_choices += res_m
				_accumulate_phys_from_events(evs, played_def, phys_vec, turn_card_contrib)
				plays += 1
			# 若搜索步长后抽到了新牌还能继续打，用同评估函数贪心补完
			while st.phase == CombatState.Phase.PLAYER_TURN and not st.is_combat_over() and plays < MAX_PLAYS_TURN:
				var mv: Dictionary = _pick_single_step_by_eval(ctrl)
				if mv.is_empty():
					break
				var played_def2: CardDefinition = _find_hand_def(st, int(mv["uid"]))
				var evs2: Array[Dictionary] = ctrl.play_card(int(mv["uid"]), int(mv["target"]))
				modal_choices += _resolve_pending_choices(ctrl, evs2, true)
				_accumulate_phys_from_events(evs2, played_def2, phys_vec, turn_card_contrib)
				plays += 1
		else:
			# Novice / Random 代理：纯表层单卡面板直觉出牌（不懂牌序、不懂留牌、不懂奇巧弃牌）
			while st.phase == CombatState.Phase.PLAYER_TURN and not st.is_combat_over() and plays < MAX_PLAYS_TURN:
				var mv_n: Dictionary = _choose_novice_move(ctrl)
				if mv_n.is_empty():
					break
				var played_def_n: CardDefinition = _find_hand_def(st, int(mv_n["uid"]))
				var evs_n: Array[Dictionary] = ctrl.play_card(int(mv_n["uid"]), int(mv_n["target"]))
				modal_choices += _resolve_pending_choices(ctrl, evs_n, false)
				_accumulate_phys_from_events(evs_n, played_def_n, phys_vec, turn_card_contrib)
				plays += 1

		if not st.is_combat_over() and (plays == 0 or (st.energy >= 1 and plays <= 1 and st.hand.size() >= 2)):
			clunk_turns += 1

		var blk_gain: int = maxi(0, st.player.block - blk_before)
		if not st.is_combat_over() and st.phase == CombatState.Phase.PLAYER_TURN:
			var end_evs: Array[Dictionary] = ctrl.end_player_turn()
			_accumulate_phys_from_events(end_evs, null, phys_vec, turn_card_contrib)

		var cur_ratio: float = float(maxi(0, st.player.hp)) / float(maxi(1, max_hp))
		if cur_ratio < min_hp_ratio:
			min_hp_ratio = cur_ratio

		# Ely, Frankel & Kamenica (2015, JPE) 回合末后验信念 p_post、悬念方差与危机逆转惊喜
		var ehp_after: int = _calc_total_enemy_hp(st)
		var p_post: float = 0.5
		if st.phase == CombatState.Phase.VICTORY:
			p_post = 1.0
		elif st.phase == CombatState.Phase.DEFEAT or st.player.hp <= 0:
			p_post = 0.0
		else:
			var surv_post: float = float(st.player.hp + st.player.block) / float(maxi(1, max_hp))
			var erem_post: float = float(ehp_after) / float(ehp_init)
			p_post = _sigmoid(3.0 * surv_post - 2.2 * erem_post - 0.15)
		var dp: float = p_post - p_pre
		suspense += dp * dp
		if p_pre < 0.45 and dp > 0.0:
			comeback += dp

		var dmg_done: int = maxi(0, ehp_before - ehp_after)
		var out_val: float = float(dmg_done) + float(blk_gain) * 0.7
		# Schultz (1997, Science) RPE 多巴胺超线性爆发：实际产出 >= 2.25 × 本卡池单费基础线性预期 × 最大能量
		var linear_expected: float = float(maxi(3, st.max_energy)) * base_1cost_linear
		if out_val >= linear_expected * 2.25:
			rpe_burst_turns += 1
		if out_val > peak_out:
			peak_out = out_val
			var best_c: String = ""
			var best_v: float = -1.0
			for cid_k in turn_card_contrib.keys():
				if float(turn_card_contrib[cid_k]) > best_v:
					best_v = float(turn_card_contrib[cid_k])
					best_c = str(cid_k)
			if not best_c.is_empty():
				peak_card = best_c

		if incoming_start >= maxi(14, int(float(hp_before) * 0.35)):
			clutch_opps += 1
			var hp_lost: int = maxi(0, hp_before - st.player.hp)
			var mit: float = 1.0 - float(hp_lost) / float(maxi(1, incoming_start))
			if st.phase == CombatState.Phase.VICTORY or (st.player.hp > 0 and mit >= 0.65):
				clutch_saves += 1

	return {
		"won": st.phase == CombatState.Phase.VICTORY,
		"end_hp": maxi(0, st.player.hp),
		"turns": turns,
		"modal_choices": modal_choices,
		"clunk_turns": clunk_turns,
		"clutch_opps": clutch_opps,
		"clutch_saves": clutch_saves,
		"peak_out": peak_out,
		"peak_card": peak_card,
		"phys_vec": phys_vec,
		"suspense": suspense,
		"comeback": comeback,
		"danger_turns": danger_turns,
		"rpe_burst_turns": rpe_burst_turns,
		"decision_turns": decision_turns,
		"nontrivial_turns": nontrivial_turns,
		"order_spread_sum": order_spread_sum,
		"min_hp_ratio": min_hp_ratio
	}


func _sigmoid(x: float) -> float:
	var xc: float = clampf(x, -12.0, 12.0)
	return 1.0 / (1.0 + exp(-xc))


func _beam_search_turn_plan(ctrl: CombatController) -> Dictionary:
	## 真正无剧本、盲标签的 Turn Beam Search：在克隆战斗状态上模拟不同出牌顺序，并精确测量「非交换律牌序价差」与「多步反短视贪心顿悟率」！
	var root_state_score: float = _eval_projected_turn_end(ctrl)
	var root_cands: Array[Dictionary] = _enumerate_distinct_moves(ctrl)
	var is_decision: bool = root_cands.size() >= 2
	var myopic_best_sig: String = ""
	var comm_order_diff: float = 0.0

	# 测量真实的牌序非交换律价差：对前 2 个不同候选动作测试 (A -> B) vs (B -> A) 的终态/中态差值（交换律死公式套牌此值严格为 0！）
	if root_cands.size() >= 2:
		var mv_a: Dictionary = root_cands[0]
		var mv_b: Dictionary = root_cands[1]
		var sig_a: String = str(mv_a.get("sig", ""))
		var sig_b: String = str(mv_b.get("sig", ""))
		var sim_ab: CombatController = ctrl.clone_for_search()
		var ev_a1: Array[Dictionary] = sim_ab.play_card(int(mv_a["uid"]), int(mv_a["target"]))
		_resolve_pending_choices(sim_ab, ev_a1, true)
		var b_uid_in_ab: int = _find_hand_uid_by_sig(sim_ab, sig_b)
		var both_playable: bool = (b_uid_in_ab >= 0 and sim_ab.can_play_card(b_uid_in_ab))
		var sim_ba: CombatController = ctrl.clone_for_search()
		var ev_b1: Array[Dictionary] = sim_ba.play_card(int(mv_b["uid"]), int(mv_b["target"]))
		_resolve_pending_choices(sim_ba, ev_b1, true)
		var a_uid_in_ba: int = _find_hand_uid_by_sig(sim_ba, sig_a)
		if both_playable and a_uid_in_ba >= 0 and sim_ba.can_play_card(a_uid_in_ba):
			var tgt_ab: int = _first_alive_enemy_idx(sim_ab.state)
			var tgt_ba: int = _first_alive_enemy_idx(sim_ba.state)
			if tgt_ab >= 0:
				var ev_a2: Array[Dictionary] = sim_ab.play_card(b_uid_in_ab, tgt_ab)
				_resolve_pending_choices(sim_ab, ev_a2, true)
			if tgt_ba >= 0:
				var ev_b2: Array[Dictionary] = sim_ba.play_card(a_uid_in_ba, tgt_ba)
				_resolve_pending_choices(sim_ba, ev_b2, true)
			comm_order_diff = clampf(absf(_eval_mid_turn_state(sim_ab) - _eval_mid_turn_state(sim_ba)), 0.0, 120.0)

	var beam: Array[Dictionary] = [{"ctrl": ctrl.clone_for_search(), "mid_score": _eval_mid_turn_state(ctrl), "plan": []}]
	var best_plan: Array = []
	var best_end_score: float = root_state_score
	var step1_spread: float = 0.0

	for _depth in range(4):
		var next_beam: Array[Dictionary] = []
		var expanded_any: bool = false
		for node in beam:
			var c_node: CombatController = node["ctrl"]
			if c_node.state.phase != CombatState.Phase.PLAYER_TURN or c_node.state.is_combat_over():
				next_beam.append(node)
				continue
			var cands: Array[Dictionary] = _enumerate_distinct_moves(c_node)
			if cands.is_empty():
				next_beam.append(node)
				continue
			expanded_any = true
			var cap: int = mini(BEAM_BRANCH_CAP, cands.size())
			for ci in range(cap):
				var mv: Dictionary = cands[ci]
				var sim: CombatController = c_node.clone_for_search()
				var evs: Array[Dictionary] = sim.play_card(int(mv["uid"]), int(mv["target"]))
				_resolve_pending_choices(sim, evs, true)
				var m_sc: float = _eval_mid_turn_state(sim)
				var new_plan: Array = (node["plan"] as Array).duplicate()
				new_plan.append(mv)
				next_beam.append({"ctrl": sim, "mid_score": m_sc, "plan": new_plan})
		if not expanded_any:
			break
		next_beam.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["mid_score"]) > float(b["mid_score"]))
		if _depth == 0 and not next_beam.is_empty():
			var p0: Array = next_beam[0]["plan"]
			if not p0.is_empty():
				myopic_best_sig = str((p0[0] as Dictionary).get("sig", ""))
			if next_beam.size() >= 2:
				step1_spread = clampf(float(next_beam[0]["mid_score"]) - float(next_beam[next_beam.size() - 1]["mid_score"]), 0.0, 120.0)
		beam = next_beam.slice(0, mini(BEAM_WIDTH, next_beam.size()))
		# 对当前层 Top-2 候选真实预演 end_player_turn()（把毒/球/灾厄/敌方攻击全算清！）
		for bi in range(mini(2, beam.size())):
			var end_sc: float = _eval_projected_turn_end(beam[bi]["ctrl"])
			if end_sc > best_end_score:
				best_end_score = end_sc
				best_plan = (beam[bi]["plan"] as Array).duplicate()
		if best_end_score >= 9500.0:
			break

	var order_spread: float = comm_order_diff * 0.75 + step1_spread * 0.25
	var is_nontrivial: bool = false
	if is_decision and not best_plan.is_empty():
		var first_sig: String = str((best_plan[0] as Dictionary).get("sig", ""))
		# 多步搜索推翻第 1 步短视最高分动作（先铺垫后爆发），或双卡交换顺序存在显著非交换律价差
		if (first_sig != myopic_best_sig and best_end_score > root_state_score + 3.0) or comm_order_diff >= 3.5:
			is_nontrivial = true

	return {
		"plan": best_plan,
		"is_decision": is_decision,
		"is_nontrivial": is_nontrivial,
		"order_spread": order_spread
	}


func _find_hand_uid_by_sig(ctrl: CombatController, target_sig: String) -> int:
	for ci in ctrl.state.hand:
		var s: String = ci.definition.id + ("+" if ci.upgraded else "")
		if s == target_sig and ctrl.can_play_card(ci.uid):
			return ci.uid
	return -1


func _first_alive_enemy_idx(st: CombatState) -> int:
	var best_idx: int = -1
	var min_hp: int = 999999
	for i in range(st.enemies.size()):
		if st.enemies[i].is_targetable() and st.enemies[i].hp < min_hp:
			min_hp = st.enemies[i].hp
			best_idx = i
	return best_idx


func _enumerate_distinct_moves(ctrl: CombatController) -> Array[Dictionary]:
	var st: CombatState = ctrl.state
	var alive: Array[int] = []
	for i in range(st.enemies.size()):
		if st.enemies[i].is_targetable():
			alive.append(i)
	if alive.is_empty():
		return []
	# 目标优先最低血敌人
	var tgt: int = alive[0]
	var min_hp: int = 99999
	for idx in alive:
		if st.enemies[idx].hp < min_hp:
			min_hp = st.enemies[idx].hp
			tgt = idx

	var seen_sig: Dictionary = {}
	var moves: Array[Dictionary] = []
	for ci in st.hand:
		if not ctrl.can_play_card(ci.uid):
			continue
		var base_sig: String = ci.definition.id + ("+" if ci.upgraded else "")
		var sig: String = base_sig + ":" + str(ci.get_effective_cost(st))
		if seen_sig.has(sig):
			continue
		seen_sig[sig] = true
		moves.append({"uid": ci.uid, "target": tgt, "sig": base_sig, "prio": _quick_move_order_hint(ci, st)})
	moves.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["prio"]) > float(b["prio"]))
	return moves


func _quick_move_order_hint(ci: CardInstance, st: CombatState) -> float:
	## 纯泛用排序提示（不读 mechanic_tags，只用于裁剪超宽手牌）：能力 > 0费/过牌/技能 > 攻击
	var p: float = 0.0
	if ci.definition.type == "power":
		p += 30.0
	if ci.get_effective_cost(st) == 0 and not ci.definition.is_x_cost:
		p += 15.0
	if ci.definition.type == "skill":
		p += 10.0
	else:
		p += 5.0
	return p


func _pick_single_step_by_eval(ctrl: CombatController) -> Dictionary:
	var moves: Array[Dictionary] = _enumerate_distinct_moves(ctrl)
	if moves.is_empty():
		return {}
	var base_sc: float = _eval_mid_turn_state(ctrl)
	var best_sc: float = base_sc - 0.5
	var best_mv: Dictionary = {}
	for i in range(mini(BEAM_BRANCH_CAP, moves.size())):
		var mv: Dictionary = moves[i]
		var sim: CombatController = ctrl.clone_for_search()
		var evs: Array[Dictionary] = sim.play_card(int(mv["uid"]), int(mv["target"]))
		_resolve_pending_choices(sim, evs, true)
		var sc: float = _eval_mid_turn_state(sim)
		if sc > best_sc:
			best_sc = sc
			best_mv = mv
	return best_mv


func _eval_projected_turn_end(ctrl: CombatController) -> float:
	if ctrl.state.is_combat_over():
		return _eval_mid_turn_state(ctrl)
	var sim_end: CombatController = ctrl.clone_for_search()
	if sim_end.state.phase == CombatState.Phase.PLAYER_TURN:
		sim_end.end_player_turn()
	var st: CombatState = sim_end.state
	if st.phase == CombatState.Phase.VICTORY:
		return 10000.0 + float(st.player.hp) * 20.0
	if st.phase == CombatState.Phase.DEFEAT or st.player.hp <= 0:
		return -10000.0
	var sc: float = float(st.player.hp) * 7.5 + float(st.player.block) * 1.2
	for e in st.enemies:
		if e.is_targetable():
			sc -= float(e.hp) * 2.4
			sc += float(e.get_status("poison")) * 4.5
			sc += float(e.get_status("doom")) * 2.4
			sc += float(e.get_status("vulnerable")) * 3.5
			sc += float(e.get_status("weak")) * 2.8
			var res_v: int = e.get_status("resonance")
			if res_v > 0:
				sc += float(res_v) * (1.6 + float(res_v) * 0.12)
			sc += float(e.get_status("trick_bomb")) * 4.6
			sc += float(e.get_status("burn_mark") + e.get_status("frost_mark")) * 2.2
			sc += float(e.get_status("magnetized")) * 4.0
			sc += float(e.get_status("stasis")) * 3.5
		else:
			sc += 110.0
	sc += _score_player_scaling(sim_end)
	return sc


func _eval_mid_turn_state(ctrl: CombatController) -> float:
	## 通用纯状态估值（零套路剧本、零对剩牌/剩能量的憋牌错误奖励！）：
	var st: CombatState = ctrl.state
	if st.phase == CombatState.Phase.VICTORY:
		return 10000.0 + float(st.player.hp) * 20.0
	if st.phase == CombatState.Phase.DEFEAT or st.player.hp <= 0:
		return -10000.0

	var incoming: int = _calc_total_incoming(st)
	var stag_sh: int = st.player.get_status("stagger_shield")
	var eff_shield: int = st.player.block + stag_sh + (st.osty_hp if st.is_osty_alive() else 0)
	var expected_hp_loss: int = maxi(0, incoming - eff_shield)
	var absorbed_by_stagger: int = mini(stag_sh, maxi(0, incoming - st.player.block))
	var sc: float = float(st.player.hp - expected_hp_loss) * 7.0 - float(absorbed_by_stagger) * 2.6
	if st.player.hp - expected_hp_loss <= 0:
		sc -= 2800.0
	sc += float(mini(st.player.block, incoming + 8)) * 0.65
	if st.player.get_status("barricade") > 0 or st.player.get_status("blur") > 0 or st.player.get_status("kinetic_recycle") > 0:
		sc += float(st.player.block) * 1.4

	for e in st.enemies:
		if e.is_targetable():
			sc -= float(e.hp) * 2.3
			sc += float(e.get_status("poison")) * 5.2
			sc += float(e.get_status("doom")) * 2.5
			sc += float(e.get_status("vulnerable")) * 5.0
			sc += float(e.get_status("weak")) * 4.0
			var res_m: int = e.get_status("resonance")
			if res_m > 0:
				sc += float(res_m) * (1.8 + float(res_m) * 0.14)
			sc += float(e.get_status("trick_bomb")) * 5.0
			sc += float(e.get_status("burn_mark") + e.get_status("frost_mark")) * 2.4
			sc += float(e.get_status("magnetized")) * 4.5
			sc += float(e.get_status("stasis")) * 4.2
		else:
			sc += 105.0

	sc += _score_player_scaling(ctrl)
	sc += float(st.cards_drawn_this_turn) * 1.5
	return sc


func _score_player_scaling(ctrl: CombatController) -> float:
	var st: CombatState = ctrl.state
	var sc: float = 0.0
	sc += float(st.player.get_status("strength")) * 15.0
	sc += float(st.player.get_status("dexterity")) * 13.0
	sc += float(st.player.get_status("focus")) * 14.0
	sc += float(st.player.get_status("vigor")) * 2.2
	sc += float(st.player.get_status("plating") + st.player.get_status("metallicize") + st.player.get_status("thorns")) * 7.0
	sc += float(st.active_powers.size()) * 22.0
	sc += float(ctrl.rule_engine._rules.size()) * 24.0
	sc += float(st.orbs.size()) * 11.0
	sc += float(st.stars) * 4.5
	sc += float(st.osty_hp) * 1.8
	sc -= float(st.player.get_status("debt")) * 4.5
	sc -= float(st.player.get_status("deferred_dmg")) * 5.2
	sc -= float(st.player.get_status("vulnerable") + st.player.get_status("weak") + st.player.get_status("frail")) * 5.5
	var alive_foes: int = 0
	for ef in st.enemies:
		if ef.is_targetable():
			alive_foes += 1
	for de in st.delayed_effects:
		var dd: Dictionary = de
		var tl: int = maxi(1, int(dd.get("turns_left", 1)))
		var disc: float = 1.0 / (1.0 + 0.28 * float(tl - 1))
		var damt: float = float(int(dd.get("amount", 0)))
		var dkind: String = str(dd.get("kind", "damage"))
		if dkind == "damage":
			sc += damt * 1.85 * disc
		elif dkind == "aoe_damage":
			sc += damt * float(maxi(1, alive_foes)) * 1.80 * disc
		elif dkind == "block":
			sc += damt * 1.15 * disc
		elif dkind == "energy":
			sc += damt * 5.5 * disc
		elif dkind == "draw":
			sc += damt * 3.5 * disc
	for pile_arr in [st.hand, st.draw_pile, st.discard_pile]:
		for ci_p in (pile_arr as Array):
			var c_inst: CardInstance = ci_p
			if c_inst.bonus_damage > 0 or c_inst.oil_burn_mark > 0 or c_inst.oil_frost_mark > 0 or c_inst.oil_block_on_play > 0:
				sc += float(c_inst.bonus_damage) * 1.2 + float(c_inst.oil_burn_mark + c_inst.oil_frost_mark) * 2.4 + float(c_inst.oil_block_on_play) * 1.1
	return sc


func _choose_novice_move(ctrl: CombatController) -> Dictionary:
	## 新手直觉代理：看到手牌从左往右哪张费用够就直接打（只避免自杀扣血），不懂牌序、不懂留费防大招、不懂优先能力与配合！
	var st: CombatState = ctrl.state
	var alive: Array[int] = []
	for i in range(st.enemies.size()):
		if st.enemies[i].is_targetable():
			alive.append(i)
	if alive.is_empty():
		return {}
	var tgt: int = alive[0]
	for ci in st.hand:
		if not ctrl.can_play_card(ci.uid):
			continue
		return {"uid": ci.uid, "target": tgt}
	return {}


func _resolve_pending_choices(ctrl: CombatController, evs: Array[Dictionary], smart: bool) -> int:
	var st: CombatState = ctrl.state
	var count_m: int = 0
	var guard: int = 0
	while st.phase == CombatState.Phase.PENDING_HAND_CHOICE and not st.is_combat_over() and guard < 6:
		guard += 1
		count_m += 1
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
		if smart:
			var best_sc: float = -9999.0
			for ci in cpile:
				var sc: float = 0.0
				var is_basic: bool = ci.definition.id in BASIC_IDS
				if ckind == "discard":
					if ci.is_sly(st):
						sc += 100.0 + float(ci.get_effective_cost(st)) * 15.0
					elif ci.definition.type == "status":
						sc += 40.0
					elif is_basic:
						sc += 20.0
					else:
						sc += 5.0 - float(ci.get_effective_cost(st)) * 2.0
				elif ckind == "exhaust":
					if ci.definition.type == "status":
						sc += 80.0
					elif is_basic:
						sc += 40.0
					else:
						sc += 5.0 - float(ci.get_effective_cost(st)) * 3.0
				else:
					sc += float(ci.get_effective_cost(st)) * 12.0 + (0.0 if is_basic else 25.0)
				if sc > best_sc:
					best_sc = sc
					pick_uid = ci.uid
		evs.append_array(ctrl.submit_hand_selection(pick_uid))
	return count_m


func _find_hand_def(st: CombatState, uid: int) -> CardDefinition:
	for ci in st.hand:
		if ci.uid == uid:
			return ci.definition
	return null


func _accumulate_phys_from_events(evs: Array[Dictionary], played_def: CardDefinition, phys_vec: Array[float], turn_contrib: Dictionary) -> void:
	var cid: String = played_def.id if (played_def != null and not (played_def.id in BASIC_IDS)) else ""
	var hits_this_play: int = 0
	for ev in evs:
		var et: String = str(ev.get("type", ""))
		if et == "damage_dealt" and str(ev.get("target_id", "")) != "player":
			var amt: float = float(maxi(0, int(ev.get("raw_amount", 0))))
			var src: String = str(ev.get("source_id", ""))
			if src in ["poison", "doom", "meltdown"]:
				phys_vec[2] += amt
			elif src in ["orb", "osty"]:
				phys_vec[5] += amt
			else:
				hits_this_play += 1
				if hits_this_play >= 2:
					phys_vec[1] += amt
				else:
					phys_vec[0] += amt
			if not cid.is_empty():
				turn_contrib[cid] = float(turn_contrib.get(cid, 0.0)) + amt
		elif et == "block_gained":
			var b: float = float(maxi(0, int(ev.get("amount", 0))))
			if played_def != null:
				phys_vec[3] += b
			else:
				phys_vec[4] += b
			if not cid.is_empty():
				turn_contrib[cid] = float(turn_contrib.get(cid, 0.0)) + b * 0.7
		elif et in ["orb_channeled", "orb_evoked", "osty_summoned", "blade_forged", "stars_changed"]:
			phys_vec[5] += 8.0
			if not cid.is_empty():
				turn_contrib[cid] = float(turn_contrib.get(cid, 0.0)) + 8.0
		elif et == "status_changed":
			var st_k: String = str(ev.get("status", ""))
			var st_tr: String = str(ev.get("trigger", ""))
			if st_tr in ["resonance_burst", "trick_detonate", "meltdown"]:
				phys_vec[2] += 10.0
			elif st_k in ["delayed_count", "stagger_shield", "magnetized"] and int(ev.get("delta", 0)) > 0:
				phys_vec[5] += 6.0
		elif et == "card_drawn":
			phys_vec[6] += 4.0
		elif et == "energy_changed" and int(ev.get("delta", 0)) > 0:
			phys_vec[7] += float(int(ev.get("delta", 0))) * 6.0
	if played_def != null and played_def.cost == 0 and not played_def.is_x_cost:
		phys_vec[7] += 4.0


## ==================== 支柱 3：因果反事实白板消融（零 tags） ====================

func _run_counterfactual_ablation(
		cdb: CardDatabase,
		deck: Array[String],
		role_cfg: Dictionary,
		base_pool: String,
		aseed: int,
		is_godmode: bool,
		base_1cost_linear: float = 9.0
	) -> Dictionary:
	## 从成型卡组中抽样最多 4 张非基础牌，逐张替换为同费标准纯数值白板，在 2 场固定高张力基准战同种子重跑测因果增益 Δ_chem！
	var non_basic_idxs: Array[int] = []
	for i in range(deck.size()):
		if not (deck[i].trim_suffix("+") in BASIC_IDS):
			non_basic_idxs.append(i)
	if non_basic_idxs.size() < 3:
		return {"deltas": [], "pair_interactions": []}

	var rng := SeededRNG.new(aseed)
	rng.shuffle_array(non_basic_idxs)
	var test_idxs: Array[int] = non_basic_idxs.slice(0, mini(4, non_basic_idxs.size()))

	var bench_fights: Array[Array] = [
		["bygone_effigy"],
		["ceremonial_beast"]
	]
	var ctrl := CombatController.new(cdb, _enemy_db)
	var bonuses: Dictionary = {
		"max_energy": 3,
		"relics": [(role_cfg["starter_relic"] as Dictionary).duplicate(true)],
		"allowed_card_pools": [base_pool],
		"encounter_tier": "elite"
	}
	if is_godmode:
		bonuses["start_strength"] = 3
		bonuses["start_dexterity"] = 3
	var max_hp: int = int(role_cfg["max_hp"])

	var base_score: float = _eval_deck_on_bench(ctrl, deck, bench_fights, aseed, max_hp, bonuses, base_1cost_linear)
	# 1) 整套机制全白板影子消融（消除冗余组件互相掩护导致的单卡消融低估；当卡池 100% 白板时差值严格恒等于 0.0！）
	var all_van_deck: Array[String] = deck.duplicate()
	for nb_i in non_basic_idxs:
		var nb_raw: String = deck[nb_i]
		var nb_upg: bool = nb_raw.ends_with("+")
		var nb_def: CardDefinition = cdb.get_card(nb_raw.trim_suffix("+"))
		if nb_def != null:
			all_van_deck[nb_i] = _get_vanilla_substitute_id(nb_def) + ("+" if nb_upg else "")
	var all_van_score: float = _eval_deck_on_bench(ctrl, all_van_deck, bench_fights, aseed, max_hp, bonuses, base_1cost_linear)
	var deck_chem_per_card: float = (base_score - all_van_score) / maxf(1.0, sqrt(float(non_basic_idxs.size())))

	# 2) 单卡抽样消融与双卡超加性组合测试
	var deltas: Array[float] = []
	var single_drop_scores: Array[float] = []
	var valid_test_idxs: Array[int] = []
	for ti in test_idxs:
		var raw_id: String = deck[ti]
		var is_upg: bool = raw_id.ends_with("+")
		var orig_def: CardDefinition = cdb.get_card(raw_id.trim_suffix("+"))
		if orig_def == null:
			continue
		var sub_deck: Array[String] = deck.duplicate()
		sub_deck[ti] = _get_vanilla_substitute_id(orig_def) + ("+" if is_upg else "")
		var sub_score: float = _eval_deck_on_bench(ctrl, sub_deck, bench_fights, aseed, max_hp, bonuses, base_1cost_linear)
		var single_delta: float = base_score - sub_score
		deltas.append(0.60 * deck_chem_per_card + 0.40 * single_delta)
		single_drop_scores.append(sub_score)
		valid_test_idxs.append(ti)

	# Shapley 双卡纯组合交互值 I(A,B|D) = V(D) - V(D_-A) - V(D_-B) + V(D_-AB)
	# 纯单卡超模时 I(A,B)=0；只有 A 与 B 互相依赖产生 1+1>3 化学反应时 I(A,B) > 0！
	var pair_interactions: Array[float] = []
	var pair_cnt: int = mini(2, int(valid_test_idxs.size() / 2))
	for pi in range(pair_cnt):
		var idx_a: int = valid_test_idxs[pi * 2]
		var idx_b: int = valid_test_idxs[pi * 2 + 1]
		var def_a: CardDefinition = cdb.get_card(deck[idx_a].trim_suffix("+"))
		var def_b: CardDefinition = cdb.get_card(deck[idx_b].trim_suffix("+"))
		if def_a == null or def_b == null:
			continue
		var sub_ab: Array[String] = deck.duplicate()
		sub_ab[idx_a] = _get_vanilla_substitute_id(def_a) + ("+" if deck[idx_a].ends_with("+") else "")
		sub_ab[idx_b] = _get_vanilla_substitute_id(def_b) + ("+" if deck[idx_b].ends_with("+") else "")
		var v_ab: float = _eval_deck_on_bench(ctrl, sub_ab, bench_fights, aseed, max_hp, bonuses, base_1cost_linear)
		var v_a: float = single_drop_scores[pi * 2]
		var v_b: float = single_drop_scores[pi * 2 + 1]
		# 两个同时拔掉的总损失 (base - v_ab) 减去如果互不相干时的最大独立损失估计，捕获共损超加性
		var shapley_inter: float = (base_score - v_ab) - 0.55 * ((base_score - v_a) + (base_score - v_b))
		pair_interactions.append(shapley_inter)
	return {"deltas": deltas, "pair_interactions": pair_interactions}


func _eval_deck_on_bench(ctrl: CombatController, deck: Array[String], fights: Array[Array], seed_v: int, max_hp: int, bonuses: Dictionary, base_1cost_linear: float = 9.0) -> float:
	var tot: float = 0.0
	for fi in range(fights.size()):
		var eids: Array[String] = []
		for e in fights[fi]:
			eids.append(str(e))
		var fres: Dictionary = _run_single_combat(ctrl, deck, eids, seed_v + fi * 97, max_hp, max_hp, bonuses, "expert", base_1cost_linear)
		if bool(fres["won"]):
			tot += 60.0 + (float(fres["end_hp"]) / float(maxi(1, max_hp))) * 40.0 - float(fres["turns"]) * 1.2
		else:
			tot += float(fres["peak_out"]) * 0.25
	return tot / float(maxi(1, fights.size()))


func _calc_total_incoming(st: CombatState) -> int:
	var total: int = 0
	for e in st.enemies:
		if not e.is_targetable():
			continue
		var actions: Variant = e.current_intent.get("actions", [])
		if actions is Array:
			for act in (actions as Array):
				if act is Dictionary and str((act as Dictionary).get("type", "")) in ["damage", "attack"]:
					var dmg: int = int((act as Dictionary).get("amount", 0))
					var hits: int = maxi(1, int((act as Dictionary).get("hits", 1)))
					total += DamageCalculator.calculate_attack_damage(dmg, e, st.player, null, st) * hits
	return total


func _calc_total_enemy_hp(st: CombatState) -> int:
	var s: int = 0
	for e in st.enemies:
		s += maxi(0, e.hp)
	return s
