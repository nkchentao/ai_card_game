class_name DeckDraftAdvisor
extends RefCounted

## 对标《杀戮尖塔 2》最高难度 90%+ 胜率的 A10 级构筑选牌 AI 引擎（服务于怪物卡牌奖励页与商店页）：
## 核心方法论：
## 1. 精确分数背包（Fractional Knapsack）实时核算当前牌组每回合平均产出 P 与临界费效 η_底；
## 2. 严格执行边际净增益公式 Δ = (V - c * η_底) - ((1 - d) / D) * (P - E * η_底)，自动计算牌库抽牌税；
## 3. 融合 A10 阶段木桶补洞器（Act1 前置抢伤 / Act2 AOE与减伤防御 / Act3 终局成长 Scaling / 能量曲线控制）；
## 4. 融合机制流派协同共振 + 离线真实胜率排名 + 商店金币机会成本校验；
## 5. 严格宁缺毋滥分级：仅在确有显著胜率增益时打「2 = 强力推荐(红标)」或「1 = 一般推荐(橙标)」，全不需要则「0 = 零标识」。

const TIER_NONE: int = 0
const TIER_MEDIUM: int = 1
const TIER_STRONG: int = 2

const REWARD_STRONG_THRESHOLD: float = 12.6
const REWARD_MEDIUM_THRESHOLD: float = 8.4
const SHOP_STRONG_THRESHOLD: float = 16.5
const SHOP_MEDIUM_THRESHOLD: float = 10.5
const SIM_TOP_K: int = 5
const SIM_TIME_BUDGET_MSEC: int = 240

# 商店 AI 必买顶级救命/Boss 药水白名单（UI 与云端压测 100% 共用）
const TOP_SHOP_POTION_IDS: Array[String] = [
	"fairy_in_a_bottle", "ghost_in_a_jar", "beetle_juice", "strength_potion", "dexterity_potion",
	"focus_potion", "fear_potion", "fire_potion", "block_potion", "fortify_potion", "bone_brew",
	"fruit_juice", "blood_potion", "regen_potion", "heart_of_iron", "explosive_potion",
	"ancient_potion", "weak_potion", "duplication_potion", "power_potion", "blessing_of_the_forge",
	"essence_of_darkness", "cosmic_concoction", "cunning_potion", "doom_elixir", "poison_potion",
	"liquid_bronze", "distilled_chaos", "swift_potion", "energy_potion"
]

# 唯一开关/高费不可重复盲抓能力牌（已有 1 张后第 2 张严禁再抓）
const UNIQUE_NO_DUP_POWERS: Array[String] = [
	"barricade", "corruption", "dark_embrace", "well_laid_plans", "demon_form",
	"echo_form", "reaper_form", "forbidden_grimoire", "unmovable", "master_planner",
	"creative_ai", "tools_of_the_trade", "infinite_blades", "void_form", "the_sealed_throne",
	"wraith_form", "hellraiser", "feral", "tracking", "countdown", "noxious_fumes",
	"fan_of_knives", "electrodynamics", "phantom_blades"
]

# A10 终局必胜核心神卡表（五角色全融合核心成长/防线/运转引擎：第 1 张严禁被短视 1-ply 模拟一票否决！）
const ENDGAME_GOD_CARDS: Array[String] = [
	# 铁甲战士
	"demon_form", "corruption", "dark_embrace", "feel_no_pain", "barricade", "impervious",
	"offering", "shrug_it_off", "flame_barrier", "inflame", "limit_break", "battle_trance", "shockwave",
	# 静默猎手
	"wraith_form", "afterimage", "footwork", "well_laid_plans", "malaise", "adrenaline",
	"leg_sweep", "piercing_wail", "noxious_fumes", "catalyst", "envenom", "corpse_explosion", "blur", "backflip", "acrobatics",
	# 故障机器人
	"echo_form", "biased_cognition", "defragment", "glacier", "coolheaded", "capacitor",
	"loop", "buffer", "electrodynamics", "seek", "creative_ai", "charge_battery",
	# 储君
	"void_form", "the_sealed_throne", "convergence", "furnace", "genesis", "neutron_aegis",
	"pillar_of_creation", "cloak_of_stars", "sovereign_aura", "monarchs_gaze",
	# 亡灵契约师
	"reaper_form", "forbidden_grimoire", "necro_mastery", "shroud", "devour_life",
	"debilitate", "putrefy", "protector", "grave_warden", "calcify", "lethality"
]

# A10 顶级核心神卡表（全部 100% 核对 5 职业真实 JSON 卡池 ID，给予额外宏观稳定度加权）
const S_TIER_ANCHOR_IDS: Array[String] = [
	# 铁甲战士
	"offering", "corruption", "dark_embrace", "feel_no_pain", "battle_trance", "impervious", "shrug_it_off",
	"demon_form", "barricade", "fiend_fire", "feed", "pommel_strike", "bloodletting", "burning_pact",
	"uppercut", "flame_barrier", "second_wind", "whirlwind", "bludgeon", "inflame", "hemokinesis",
	"iron_wave", "body_slam", "juggernaut", "limit_break", "true_grit", "anger", "stone_armor", "colossus",
	# 静默猎手
	"adrenaline", "wraith_form", "afterimage", "well_laid_plans", "acrobatics", "backflip", "leg_sweep",
	"malaise", "calculated_gamble", "footwork", "blade_dance", "piercing_wail", "dash", "cloak_and_dagger",
	"dagger_spray", "predator", "noxious_fumes", "bouncing_flask", "deadly_poison", "blur", "deflect",
	"dodge_and_roll", "accuracy", "burst", "bullet_time", "nightmare", "accelerant", "echoing_slash", "venom_nova",
	"envenom", "corpse_explosion", "crippling_cloud", "catalyst",
	# 故障机器人
	"echo_form", "biased_cognition", "defragment", "glacier", "coolheaded", "skim", "capacitor", "hologram",
	"charge_battery", "ball_lightning", "cold_snap", "sweeping_beam", "sunder", "buffer", "creative_ai",
	"turbo", "loop", "chill", "boot_sequence", "leap", "ftl", "compile_driver", "rainbow", "electrodynamics",
	"seek", "darkness", "meteor_strike", "double_energy", "frost_nova", "arc_lightning", "plasma_surge",
	# 储君
	"the_sealed_throne", "convergence", "orbit", "void_form", "furnace", "meteor_shower", "neutron_aegis",
	"starlight_cleave", "cosmic_burst", "sovereign_aura", "seeking_edge", "pillar_of_creation", "genesis",
	"celestial_might", "heavenly_drill", "solar_strike", "manifest_authority", "big_bang", "shining_strike",
	"dying_star", "astral_pulse", "particle_wall", "cloak_of_stars", "bulwark", "black_hole", "gamma_blast",
	# 亡灵契约师
	"reaper_form", "forbidden_grimoire", "debilitate", "dirge", "reap", "scourge", "doom_reap", "bone_crush",
	"soul_vortex", "necro_mastery", "pull_from_below", "shroud", "devour_life", "grave_warden", "protector",
	"the_scythe", "enfeebling_touch", "fear", "eradicate", "deaths_door",
	"reanimate", "bone_shards", "putrefy", "lethality", "blight_strike", "calcify"
]


static func evaluate_offer_cards(
		offers: Array,
		deck_ids: Array[String],
		card_db: CardDatabase,
		synergy_svc: CardSynergyService = null,
		context: Dictionary = {}
	) -> Array[Dictionary]:
	## 评估同一屏内所有候选奖励/商店卡牌，返回等长 Array[Dictionary]：
	## {"tier": 0|1|2, "score": float, "delta_formula": float, "deck_p": float, "reason": String}
	var results: Array[Dictionary] = []
	if offers.is_empty() or card_db == null:
		return results

	var is_shop: bool = bool(context.get("is_shop", false))
	var gold: int = int(context.get("gold", 0))
	var hp: int = int(context.get("hp", 80))
	var max_hp: int = maxi(1, int(context.get("max_hp", 80)))
	var stage_index: int = maxi(0, int(context.get("stage_index", 0)))
	var owned_relics: Array = context.get("owned_relics", []) if (context.get("owned_relics", []) is Array) else []

	var profile: Dictionary = analyze_deck(deck_ids, card_db, owned_relics)
	var base_e: float = float(profile["base_energy"])
	var base_d: float = float(profile["base_draw"])
	var deck_p: float = float(profile["deck_p"])
	var eta_min: float = float(profile["eta_min"])
	var net_size: float = float(profile["net_size"])

	# 预计算离线 160,000 场真战斗实测单卡胜率与 N×N 去 Hub 净协同得分
	var syn_score_map: Dictionary = {}
	if synergy_svc != null and synergy_svc.is_loaded():
		var cand_ids: Array[String] = []
		for off in offers:
			if off is Dictionary and off.get("def", null) is CardDefinition:
				cand_ids.append((off["def"] as CardDefinition).id)
		if not cand_ids.is_empty():
			syn_score_map = _compute_offline_synergy_bonuses(synergy_svc, deck_ids, cand_ids)

	var strong_th: float = SHOP_STRONG_THRESHOLD if is_shop else REWARD_STRONG_THRESHOLD
	var medium_th: float = SHOP_MEDIUM_THRESHOLD if is_shop else REWARD_MEDIUM_THRESHOLD

	for i in range(offers.size()):
		var off: Variant = offers[i]
		if not (off is Dictionary):
			results.append({"tier": TIER_NONE, "score": -99.0, "delta_formula": 0.0, "deck_p": deck_p, "reason": ""})
			continue
		var item: Dictionary = off as Dictionary
		if bool(item.get("sold", false)):
			results.append({"tier": TIER_NONE, "score": -99.0, "delta_formula": 0.0, "deck_p": deck_p, "reason": ""})
			continue
		var def: CardDefinition = item.get("def", null) as CardDefinition
		if def == null or def.unplayable or def.type in ["status", "curse"]:
			results.append({"tier": TIER_NONE, "score": -20.0, "delta_formula": -10.0, "deck_p": deck_p, "reason": "不可打出牌"})
			continue
		var is_upg: bool = bool(item.get("upgraded", false))
		var price: int = int(item.get("price", 0))
		if is_shop and price > gold:
			# 商店中买不起的牌不打误导推荐标
			results.append({"tier": TIER_NONE, "score": -10.0, "delta_formula": 0.0, "deck_p": deck_p, "reason": "金币不足"})
			continue

		var m: Dictionary = estimate_card_metrics(def, is_upg, profile)
		var v_card: float = float(m["v"])
		var c_card: float = float(m["c"])
		var d_card: float = float(m["d"])
		var is_one_shot: bool = (def.exhaust_self or def.type == "power")

		# 1. 核心边际净增益公式 Δ = (V - c * η_底) - ((1 - d) / D) * (P - E * η_底)
		# 对高抽牌牌（如 2 费抽 6/9《预言》）的负抽牌税封顶在 -5.5，杜绝靠负抽牌税刷出 +25 分异常高分！
		var tax_mult: float = 0.50 if is_one_shot else 1.0
		var draw_tax: float = maxf(-5.5, ((1.0 - d_card) / base_d) * maxf(0.0, deck_p - base_e * eta_min) * tax_mult)
		var delta_formula: float = (v_card - c_card * eta_min) - draw_tax

		# 2. A10 阶段木桶补洞与全局需求评分
		var need_info: Dictionary = _evaluate_stage_and_archetype_need(def, is_upg, m, profile, stage_index, hp, max_hp)
		var need_bonus: float = float(need_info["bonus"])
		var reason_txt: String = str(need_info["reason"])

		# 3. 离线 160,000 场真战净协同矩阵 + 实测单卡胜率 + S 级 A10 顶梁柱锚点
		var syn_bonus: float = float(syn_score_map.get(def.id, 0.0))
		var s_rank: int = int(item.get("synergy_rank", 0))
		if s_rank > 0 and syn_bonus <= 0.01:
			if s_rank <= 8:
				syn_bonus += 3.8
			elif s_rank <= 20:
				syn_bonus += 2.2
			elif s_rank <= 40:
				syn_bonus += 0.9
		if S_TIER_ANCHOR_IDS.has(def.id):
			var anchor_blocked: bool = false
			var tc_anc: Dictionary = profile["tag_counts"]
			var idc_anc: Dictionary = profile["id_counts"]
			if def.id in ["catalyst", "accelerant"] and int(tc_anc.get("poison", 0)) < 2:
				anchor_blocked = true
			elif def.id in ["dark_embrace", "feel_no_pain"] and int(tc_anc.get("exhaust", 0)) < 2 and int(idc_anc.get("corruption", 0)) == 0:
				anchor_blocked = true
			elif def.id in ["body_slam", "barricade", "juggernaut"] and int(profile["non_basic_blk_cnt"]) < 3 and int(idc_anc.get("barricade", 0)) == 0:
				anchor_blocked = true
			elif def.id == "limit_break" and int(tc_anc.get("strength", 0)) < 2:
				anchor_blocked = true
			elif def.id == "accuracy" and int(tc_anc.get("shiv", 0)) < 2:
				anchor_blocked = true
			elif def.get_star_cost(is_upg) >= 2 and int(profile.get("star_gen_count", 0)) == 0:
				anchor_blocked = true
			elif def.is_osty_attack and int(profile.get("osty_gen_count", 0)) == 0:
				anchor_blocked = true
			if not anchor_blocked:
				syn_bonus += 3.6
		var pre_copies_g: int = int((profile["id_counts"] as Dictionary).get(def.id, 0))
		if pre_copies_g == 0 and stage_index >= 11 and ENDGAME_GOD_CARDS.has(def.id):
			# Act 2 起（stage >= 11）在五角色 350 卡混池中刷出首张 T0 终局成长/防线神卡给予显著锁定加权，Act 1 仍专注前期抢杀！
			syn_bonus += 4.2 if def.type == "power" else 2.8

		# 4. 铁腕卡组精简控制（对静默 12 张基础牌起手豁免超出 8 张的 4 张基础废牌，避免刚抓 4 张卡就吃厚牌税发育不良！）
		var deck_size_i: int = int(profile["deck_size"])
		var basic_cnt_i: int = int(profile.get("basic_count", 8))
		var adj_deck_sz: int = deck_size_i - maxi(0, basic_cnt_i - 8)
		var neg_pen_m: float = float(m.get("neg_penalty", 0.0))
		# 只有真正无严重副作用的 0 费过牌引擎（且不含纯产费不抽牌卡如超临界态，防止抓 2 张空手剩能量！）才免除厚牌税！
		var is_zero_draw_god: bool = (c_card <= 0.0 and d_card >= 1.0 and neg_pen_m <= 3.5 and pre_copies_g == 0)
		var penalty: float = 0.0
		if adj_deck_sz >= 16 and not is_zero_draw_god:
			penalty += float(adj_deck_sz - 15) * (0.80 if is_one_shot else 1.30)
		if adj_deck_sz >= 20 and not is_zero_draw_god:
			penalty += float(adj_deck_sz - 19) * (1.75 if is_one_shot else 3.05)
		if adj_deck_sz >= 23 and not is_zero_draw_god:
			penalty += float(adj_deck_sz - 22) * 3.60
		# 高费纯过牌（如 3 费上限抓 2 费纯抽 6/9《预言》）：打完只剩 1 费根本打不完手牌，极易空过暴毙！
		if c_card >= 2.0 and base_e <= 3.0 and float(m["dmg"]) < 1.0 and float(m["blk"]) < 1.0 and not bool(m["generates_energy"]) and d_card >= 4.0:
			penalty += 7.5
		# 3 费无攻击无格挡高费技能（如《末日降临》）在 3 费阶段极易卡死整回合挨打，且与《与我一战》同属限 1 张高风险卡！
		if c_card >= 3.0 and base_e <= 3.0 and def.type == "skill" and float(m["blk"]) < 1.0 and not bool(m["generates_energy"]):
			penalty += 6.5
		var copies: int = pre_copies_g
		if copies >= 1 and def.id in ["fight_me", "end_of_days"]:
			penalty += 22.0
		if copies >= 1 and def.id in ["supercritical", "big_bang", "rainbow"]:
			penalty += 18.0
		if copies >= 1 and def.id == "offering":
			penalty += 11.0
		# 防“全过牌产费零输出”空转死卡组：已有 >=3 张产费牌且输出牌不足 5 张时，严控继续抓无伤无甲纯产费/过牌卡！
		if int(profile["energy_gen_count"]) >= 3 and int(profile["non_basic_atk_cnt"]) < 5 and float(m["dmg"]) < 1.0 and float(m["blk"]) < 1.0 and (bool(m["generates_energy"]) or d_card >= 2.0):
			penalty += 5.5
		if def.type == "power":
			if copies >= 1 and UNIQUE_NO_DUP_POWERS.has(def.id):
				penalty += 20.0 # 唯一性关键能力牌绝不重复抓第 2 张！
			elif copies >= 1:
				penalty += float(copies) * 8.0
			# 3 费超高费慢热大能力在 Act 1 只有 3 费时极易卡死暴毙
			if c_card >= 3.0 and base_e <= 3.0 and stage_index < 12:
				penalty += 7.5
		elif copies >= 1 and not is_zero_draw_god:
			# 严防 3~5 张同名牌（如 5张死神使者 / 4张战利品 / 4张后空翻 / 3张编译驱动器）污染卡组！
			penalty += 5.2 if copies == 1 else (30.0 + float(copies - 2) * 12.0)
		elif copies >= 2 and is_zero_draw_god:
			penalty += float(copies - 1) * 10.0
		if c_card >= 2.0 and base_e <= 3.0 and float(profile["high_cost_ratio"]) >= 0.24 and not bool(m["generates_energy"]):
			penalty += 3.8
		# 严禁在能量上限不足且缺产费牌时抓无法打出的超高费废牌（如 3 费故障机器人抓 5 费《陨石打击》！）
		var raw_cost_i: int = def.get_cost(is_upg)
		if not def.is_x_cost and raw_cost_i > int(base_e):
			var has_snecko: bool = false
			for rr_c in owned_relics:
				if rr_c is Dictionary and str((rr_c as Dictionary).get("id", "")) == "snecko_eye":
					has_snecko = true
			if not has_snecko and int(profile["energy_gen_count"]) < 2:
				penalty += float(raw_cost_i - int(base_e)) * 18.0
		# 储君高耗星牌与跨职业无星源门控：无任何产星手段时严禁抓耗星灰卡；缺产星引擎时严防高耗星卡死！
		var sc_need: int = def.get_star_cost(is_upg)
		var star_gen_p: int = int(profile.get("star_gen_count", 0))
		if sc_need >= 1 and star_gen_p == 0:
			penalty += 16.0 + float(sc_need) * 3.0
		elif sc_need >= 5 and star_gen_p < 4:
			penalty += 18.0
		elif sc_need >= 3 and star_gen_p < 2:
			penalty += 9.5
		# 亡灵奥斯提跨职业门控：无任何召唤源/缚魂命匣时严禁抓空城奥斯提攻击牌！
		var osty_gen_p: int = int(profile.get("osty_gen_count", 0))
		if def.is_osty_attack:
			if osty_gen_p == 0:
				penalty += 15.0
			elif osty_gen_p < 2:
				penalty += 4.5
		# 故障机器人充能球跨职业门控：无任何产球源时严禁抓纯依赖球/纯集中/纯扩容空城牌；一旦跨职业拿到任意产球牌立刻解锁协同！
		var orb_gen_p: int = int(profile.get("orb_gen_count", 0))
		if orb_gen_p == 0:
			var needs_existing_orb: bool = false
			var self_channels_orb: bool = false
			for ef_o in def.get_effects(is_upg):
				var et_o: String = str(ef_o.get("type", ""))
				if et_o == "channel_orb":
					self_channels_orb = true
				elif et_o in ["evoke_orb", "evoke_all_orbs", "add_orb_slots", "trigger_orb_passives"]:
					needs_existing_orb = true
				elif et_o == "apply_status" and str(ef_o.get("status", "")) in ["focus", "loop", "consuming_shadow", "coolant", "hailstorm", "storm", "thunder"]:
					needs_existing_orb = true
			if needs_existing_orb and not self_channels_orb:
				penalty += 16.5

		# 空城条件牌严防：没有足够前置配合件时，绝不盲抓依赖型 Payoff 牌！
		var tag_counts_p: Dictionary = profile["tag_counts"]
		var non_basic_blk_p: int = int(profile["non_basic_blk_cnt"])
		var exhaust_cnt_p: int = int(tag_counts_p.get("exhaust", 0))
		var str_cnt_p: int = int(tag_counts_p.get("strength", 0))
		var self_dmg_cnt_p: int = int(tag_counts_p.get("self_damage", 0))
		var poison_cnt_p: int = int(tag_counts_p.get("poison", 0))
		if def.id in ["dark_embrace", "feel_no_pain"] and exhaust_cnt_p < 2 and int((profile["id_counts"] as Dictionary).get("corruption", 0)) == 0:
			penalty += 7.5
		elif def.id == "body_slam" and non_basic_blk_p < 3 and int((profile["id_counts"] as Dictionary).get("barricade", 0)) == 0:
			penalty += 7.5
		elif def.id == "juggernaut" and non_basic_blk_p < 3:
			penalty += 5.5
		elif def.id == "limit_break" and str_cnt_p < 2:
			penalty += 7.0
		elif def.id == "rupture" and self_dmg_cnt_p < 2:
			penalty += 6.5
		elif def.id == "barricade" and non_basic_blk_p < 3:
			penalty += 6.5
		elif def.id in ["catalyst", "accelerant"] and poison_cnt_p < 2:
			penalty += 6.5

		# 5. 商店金币性价比折算（打折特价奖励，高价扣除金币机会成本）
		var shop_adj: float = 0.0
		if is_shop:
			var gold_cost_pen: float = float(price) / 28.0
			shop_adj -= gold_cost_pen
			if bool(item.get("on_sale", false)):
				shop_adj += 2.0
			# 金币吃紧时优先省钱删牌/买遗物，提高买卡门槛
			if gold - price < 50:
				shop_adj -= 1.2

		var total_score: float = delta_formula + need_bonus + syn_bonus - penalty + shop_adj

		results.append({
			"tier": TIER_NONE,
			"score": total_score,
			"delta_formula": delta_formula,
			"sim_delta": 0.0,
			"neg_penalty": neg_pen_m,
			"is_protected_god": (stage_index >= 11 and copies == 0 and neg_pen_m < 10.0 and ENDGAME_GOD_CARDS.has(def.id) and penalty < 8.0),
			"deck_p": deck_p,
			"reason": reason_txt
		})

	# 5.5 Phase 21.1 业内共识升级：反事实实战模拟验真（Counterfactual Combat Rollout Drafting）
	# 对静态预筛 Top-3 候选 vs「跳过(Skip)」，直接在真实 CombatController 上用共享随机种子(CRN)跑 2 场当前幕标杆考官战，
	# 以真实模拟胜率与剩余血量的净增量 ΔSim 校准排名与淘汰拖后腿伪强牌！
	var enemy_db_v: Variant = context.get("enemy_db", null)
	if enemy_db_v is EnemyDatabase and bool(context.get("enable_sim", true)):
		_apply_counterfactual_combat_simulation(
			offers, results, deck_ids, card_db, enemy_db_v as EnemyDatabase, context, medium_th
		)

	# 5.6 同名牌 2 张硬上限护栏：牌组中已有 >=2 张同名牌（除极少数堆叠特例 claw/anger 外）严禁推荐第 3 张，彻底杜绝 4张冰寒/4张编译冲击/5张死神使者！
	var id_counts_cap: Dictionary = profile["id_counts"]
	for idx_cap in range(results.size()):
		var it_cap: Variant = offers[idx_cap]
		if it_cap is Dictionary and (it_cap as Dictionary).get("def", null) is CardDefinition:
			var d_cap: CardDefinition = (it_cap as Dictionary)["def"]
			var cur_c: int = int(id_counts_cap.get(d_cap.id, 0))
			if cur_c >= 2 and not (d_cap.id in ["claw", "anger"]):
				results[idx_cap]["score"] = minf(float(results[idx_cap]["score"]), medium_th - 4.0)

	# 6. 严格“AI 真正会拿才打标，不会拿绝不打标”分级：
	# - 奖励页只能选 1 张：只给 AI 真正会拿的唯一最高分候选打标（达强推线红标，否则达抓取线橙标），其余牌全部零标识！
	# - 商店页：先标注各卡原始推荐档位，再由 compute_shop_ai_plan 按当前金币与消费顺序只保留 AI 真正会买的牌挂标！
	var ranked_indices: Array[int] = []
	for idx in range(results.size()):
		if float(results[idx]["score"]) >= medium_th:
			ranked_indices.append(idx)
	ranked_indices.sort_custom(func(a: int, b: int) -> bool:
		return float(results[a]["score"]) > float(results[b]["score"])
	)

	if not ranked_indices.is_empty():
		if not is_shop:
			var best_r: int = ranked_indices[0]
			var best_sc: float = float(results[best_r]["score"])
			results[best_r]["tier"] = TIER_STRONG if best_sc >= strong_th else TIER_MEDIUM
		else:
			var strong_given: int = 0
			for r_idx in ranked_indices:
				var sc: float = float(results[r_idx]["score"])
				if sc >= strong_th and strong_given < 2:
					results[r_idx]["tier"] = TIER_STRONG
					strong_given += 1
				elif sc >= medium_th:
					results[r_idx]["tier"] = TIER_MEDIUM

	return results


static func _apply_counterfactual_combat_simulation(
		offers: Array,
		results: Array[Dictionary],
		deck_ids: Array[String],
		card_db: CardDatabase,
		enemy_db: EnemyDatabase,
		context: Dictionary,
		medium_th: float
	) -> void:
	## 业内共识反事实实战模拟（Counterfactual Combat Rollout）：
	## 复制当前真实牌组+遗物，将 Top-K 候选分别加入牌组 vs 跳过(Skip)，共享相同战斗随机种子(CRN)真刀真枪对战 2 场标杆考官战！
	var t0: int = Time.get_ticks_msec()
	var req_budget_ms: int = maxi(80, int(context.get("sim_budget_ms", SIM_TIME_BUDGET_MSEC)))
	# UI 实时界面维持 240ms 丝滑零卡顿；云端深度评测（>=350ms）精确锁定 AI-v48 原版 520ms 全员无剪枝 3 场考场！
	var budget_ms: int = maxi(520, req_budget_ms) if req_budget_ms >= 350 else req_budget_ms
	var stage_index: int = maxi(0, int(context.get("stage_index", 0)))
	var diff_lv: int = clampi(int(context.get("difficulty_level", 5)), 1, 5)
	var max_hp: int = maxi(30, int(context.get("max_hp", 80)))
	var owned_relics: Array = context.get("owned_relics", []) if (context.get("owned_relics", []) is Array) else []
	var bonuses_base: Dictionary = {}
	if context.get("run_bonuses", null) is Dictionary:
		bonuses_base = (context["run_bonuses"] as Dictionary).duplicate(true)
	else:
		bonuses_base = {
			"max_energy": 3,
			"start_strength": 0,
			"start_dexterity": 0,
			"bonus_draw": 0,
			"relics": owned_relics.duplicate(true)
		}
		for rr in owned_relics:
			if rr is Dictionary:
				var ef: Variant = (rr as Dictionary).get("effects", {})
				if ef is Dictionary:
					bonuses_base["max_energy"] = int(bonuses_base["max_energy"]) + int((ef as Dictionary).get("pickup_max_energy", 0))
					bonuses_base["bonus_draw"] = int(bonuses_base["bonus_draw"]) + int((ef as Dictionary).get("pickup_bonus_draw", 0))
					bonuses_base["start_strength"] = int(bonuses_base["start_strength"]) + int((ef as Dictionary).get("pickup_start_strength", 0))
					bonuses_base["start_dexterity"] = int(bonuses_base["start_dexterity"]) + int((ef as Dictionary).get("pickup_start_dexterity", 0))
	if not bonuses_base.has("relics"):
		bonuses_base["relics"] = owned_relics.duplicate(true)

	# 1. 挑出预筛排名前 SIM_TOP_K 且具备竞争力、且无重度自杀雷（如精神过载/迫降/预借时间）的合法候选进入实战考场
	var cand_idxs: Array[int] = []
	for i in range(results.size()):
		var sc0: float = float(results[i].get("score", -99.0))
		var np0: float = float(results[i].get("neg_penalty", 0.0))
		if sc0 >= medium_th - 3.2 and np0 < 22.0:
			var item_o: Variant = offers[i]
			if item_o is Dictionary and not bool((item_o as Dictionary).get("sold", false)) and (item_o as Dictionary).get("def", null) is CardDefinition:
				cand_idxs.append(i)
	if cand_idxs.is_empty():
		return
	cand_idxs.sort_custom(func(a: int, b: int) -> bool:
		return float(results[a]["score"]) > float(results[b]["score"])
	)
	if cand_idxs.size() > SIM_TOP_K:
		cand_idxs = cand_idxs.slice(0, SIM_TOP_K)

	# 2. 按本幕地图公开可见的真实守关 Boss + 群怪/精英标杆定制 3 场低方差反事实实战考场（1 精英/群怪 + 2 独立种子守关 Boss，洗牌方差减半！）
	var gauntlet: Array[Array] = []
	var gauntlet_weights: Array[float] = []
	var act_boss_raw: Variant = context.get("act_boss_enemy_ids", [])
	var act_boss_eids: Array = []
	if act_boss_raw is Array and not (act_boss_raw as Array).is_empty():
		act_boss_eids = (act_boss_raw as Array).duplicate()
	var target_boss_eids: Array = act_boss_eids
	if stage_index < 14:
		if target_boss_eids.is_empty():
			target_boss_eids = ["ceremonial_beast"]
		gauntlet.append(["bygone_effigy"])
		gauntlet_weights.append(0.30)
		gauntlet.append(target_boss_eids)
		gauntlet_weights.append(0.35)
		gauntlet.append(target_boss_eids)
		gauntlet_weights.append(0.35)
	elif stage_index < 28:
		if target_boss_eids.is_empty():
			target_boss_eids = ["knowledge_demon"]
		gauntlet.append(["bowlbug_egg", "bowlbug_rock", "bowlbug_silk"])
		gauntlet_weights.append(0.28)
		gauntlet.append(target_boss_eids)
		gauntlet_weights.append(0.36)
		gauntlet.append(target_boss_eids)
		gauntlet_weights.append(0.36)
	else:
		if target_boss_eids.is_empty():
			target_boss_eids = ["aeonglass"]
		gauntlet.append(["crusher", "rocket"])
		gauntlet_weights.append(0.24)
		gauntlet.append(target_boss_eids)
		gauntlet_weights.append(0.38)
		gauntlet.append(target_boss_eids)
		gauntlet_weights.append(0.38)
	# 校验标杆敌人均已加载，防缺图/单测裁剪环境
	var valid_gauntlet: Array[Array] = []
	var valid_weights: Array[float] = []
	for gi_v in range(gauntlet.size()):
		var g_eids: Array = gauntlet[gi_v]
		var all_ok: bool = true
		for eid in g_eids:
			if enemy_db.get_enemy(str(eid)) == null:
				all_ok = false
				break
		if all_ok:
			valid_gauntlet.append(g_eids)
			valid_weights.append(gauntlet_weights[gi_v])
	if valid_gauntlet.is_empty():
		return

	var base_seed: int = 51500 + stage_index * 131 + deck_ids.size() * 19
	var cand_decks: Array = []
	var cand_fit_sums: Array[float] = []
	for idx_c in cand_idxs:
		var item_c: Dictionary = offers[idx_c]
		var def_c: CardDefinition = item_c["def"]
		var is_upg_c: bool = bool(item_c.get("upgraded", false))
		var td_c: Array[String] = deck_ids.duplicate()
		td_c.append(def_c.id + ("+" if is_upg_c else ""))
		cand_decks.append(td_c)
		cand_fit_sums.append(0.0)

	# 3. 场次优先（Stage-First）严格全员原子同步 3 场评测（保留 v31 原版 1 精英 + 2 独立种子 Boss 巅峰权重，杜绝超时假分与未评估反超！）
	var base_fit_sum: float = 0.0
	var committed_weight: float = 0.0
	for gi in range(valid_gauntlet.size()):
		if gi > 0 and Time.get_ticks_msec() - t0 >= budget_ms:
			break
		var g_eids_s: Array[String] = []
		for eid_s in valid_gauntlet[gi]:
			g_eids_s.append(str(eid_s))
		var g_tier: String = "elite" if (gi == 0 and valid_gauntlet.size() >= 2) else "boss"
		var g_w: float = valid_weights[gi]
		var g_seed: int = base_seed + gi * 709

		var b_fit: float = _run_single_gauntlet_combat(deck_ids, g_eids_s, g_tier, card_db, enemy_db, diff_lv, max_hp, bonuses_base, g_seed)
		if b_fit < -9000.0:
			continue

		var round_c_fits: Array[float] = []
		var round_complete: bool = true
		for ci in range(cand_idxs.size()):
			if Time.get_ticks_msec() - t0 >= budget_ms:
				round_complete = false
				break
			var cd_typed: Array[String] = []
			for c_id_s in cand_decks[ci]:
				cd_typed.append(str(c_id_s))
			var cf: float = _run_single_gauntlet_combat(cd_typed, g_eids_s, g_tier, card_db, enemy_db, diff_lv, max_hp, bonuses_base, g_seed)
			if cf < -9000.0:
				round_complete = false
				break
			round_c_fits.append(cf)

		if round_complete and round_c_fits.size() == cand_idxs.size():
			base_fit_sum += b_fit * g_w
			committed_weight += g_w
			for ci2 in range(cand_idxs.size()):
				cand_fit_sums[ci2] = cand_fit_sums[ci2] + round_c_fits[ci2] * g_w
		else:
			break

	if committed_weight <= 0.0:
		return

	# 4. 全部候选在 100% 相同考场与权重上严格公平结算真实 ΔSim！
	var base_avg_fit: float = base_fit_sum / committed_weight
	for ci3 in range(cand_idxs.size()):
		var idx: int = cand_idxs[ci3]
		var sim_delta: float = (cand_fit_sums[ci3] / committed_weight) - base_avg_fit
		results[idx]["sim_delta"] = sim_delta
		if sim_delta >= 0.0:
			var boost: float = clampf(sim_delta * 0.62, 0.0, 17.0)
			results[idx]["score"] = float(results[idx]["score"]) + boost
			if sim_delta >= 4.0:
				var old_r: String = str(results[idx].get("reason", ""))
				results[idx]["reason"] = ("实战打Boss增益 +%.1f；" % sim_delta) + old_r
		else:
			# 反事实实测拖累胜率/掉更多血：
			# - 对 Act 2+ 首张 T0 终局核心神卡（回响/恶魔/余像/灵动步法/偏折认知等）：严禁被 1-ply 贪心一票否决，温和扣分封顶 -6.5；
			# - 对普通过渡牌/杂牌/重复牌：低方差 3 场考场下以 -5.0 稳健否决拖后腿牌！
			if bool(results[idx].get("is_protected_god", false)):
				var gentle_pen: float = clampf(absf(sim_delta) * 0.35, 0.0, 6.5)
				results[idx]["score"] = float(results[idx]["score"]) - gentle_pen
			else:
				var drag_pen: float = clampf(absf(sim_delta) * 0.72, 0.0, 18.0)
				results[idx]["score"] = float(results[idx]["score"]) - drag_pen
				if sim_delta <= -5.0:
					results[idx]["score"] = minf(float(results[idx]["score"]), medium_th - 1.6)


static func choose_best_upgrade_by_sim(
		deck_ids: Array[String],
		card_db: CardDatabase,
		enemy_db: EnemyDatabase,
		context: Dictionary = {}
	) -> int:
	## 营火锻造反事实模拟选优：先用静态收益挑 Top-3 未升级牌，再用本幕真实关底 Boss 实测哪张升级让 Boss 战最强！
	if deck_ids.is_empty() or card_db == null:
		return -1
	var owned_relics: Array = context.get("owned_relics", []) if (context.get("owned_relics", []) is Array) else []
	var prof: Dictionary = analyze_deck(deck_ids, card_db, owned_relics)
	var cands: Array[Dictionary] = []
	var seen_ids: Dictionary = {}
	for i in range(deck_ids.size()):
		if deck_ids[i].ends_with("+"):
			continue
		var def: CardDefinition = card_db.get_card(deck_ids[i])
		if def == null or not def.has_upgrade() or seen_ids.has(def.id):
			continue
		seen_ids[def.id] = true
		var m0: Dictionary = estimate_card_metrics(def, false, prof)
		var m1: Dictionary = estimate_card_metrics(def, true, prof)
		var gain: float = (float(m1["v"]) - float(m0["v"])) + (float(m0["c"]) - float(m1["c"])) * 6.5 + (float(m1["d"]) - float(m0["d"])) * 4.5
		if def.rarity == "rare":
			gain += 2.5
		elif def.rarity == "basic":
			gain -= 5.0
		if ENDGAME_GOD_CARDS.has(def.id):
			gain += 4.0
		cands.append({"idx": i, "gain": gain})
	if cands.is_empty():
		return -1
	cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["gain"]) > float(b["gain"])
	)
	if enemy_db == null or cands.size() == 1:
		return int(cands[0]["idx"])
	var act_boss_raw: Variant = context.get("act_boss_enemy_ids", [])
	var boss_eids: Array = (act_boss_raw as Array).duplicate() if (act_boss_raw is Array and not (act_boss_raw as Array).is_empty()) else ["ceremonial_beast"]
	for eid in boss_eids:
		if enemy_db.get_enemy(str(eid)) == null:
			return int(cands[0]["idx"])
	var diff_lv: int = clampi(int(context.get("difficulty_level", 5)), 1, 5)
	var max_hp: int = maxi(30, int(context.get("max_hp", 80)))
	var bonuses_base: Dictionary = (context["run_bonuses"] as Dictionary).duplicate(true) if (context.get("run_bonuses", null) is Dictionary) else {"max_energy": 3, "start_strength": 0, "start_dexterity": 0, "bonus_draw": 0, "relics": owned_relics.duplicate(true)}
	var t0: int = Time.get_ticks_msec()
	var budget_ms: int = 220
	var seed_u: int = 61900 + deck_ids.size() * 43
	var best_idx: int = int(cands[0]["idx"])
	var best_fit: float = -99999.0
	var boss_eids_s: Array[String] = []
	for be_s in boss_eids:
		boss_eids_s.append(str(be_s))
	# 双独立 CRN 种子评估营火锻造 Top-3，洗牌方差减半，确保每次营火精准升级最能打穿本幕 Boss 的核心王牌！
	var top_n_u: int = mini(3, cands.size())
	var upg_sums: Array[float] = []
	for _ui0 in range(top_n_u):
		upg_sums.append(0.0)
	var upg_rounds: int = 0
	for r_u in range(2):
		if r_u > 0 and Time.get_ticks_msec() - t0 >= budget_ms:
			break
		var r_fits: Array[float] = []
		var r_ok: bool = true
		for ci in range(top_n_u):
			if r_u > 0 and Time.get_ticks_msec() - t0 >= budget_ms:
				r_ok = false
				break
			var d_idx: int = int(cands[ci]["idx"])
			var td: Array[String] = deck_ids.duplicate()
			td[d_idx] = td[d_idx] + "+"
			var fit_u: float = _run_single_gauntlet_combat(td, boss_eids_s, "boss", card_db, enemy_db, diff_lv, max_hp, bonuses_base, seed_u + r_u * 709)
			if fit_u < -9000.0:
				r_ok = false
				break
			r_fits.append(fit_u)
		if r_ok and r_fits.size() == top_n_u:
			upg_rounds += 1
			for ci2 in range(top_n_u):
				upg_sums[ci2] = upg_sums[ci2] + r_fits[ci2]
	if upg_rounds > 0:
		for ci3 in range(top_n_u):
			if upg_sums[ci3] > best_fit:
				best_fit = upg_sums[ci3]
				best_idx = int(cands[ci3]["idx"])
	return best_idx


static func _run_single_gauntlet_combat(
		test_deck: Array[String],
		eids: Array[String],
		encounter_tier: String,
		card_db: CardDatabase,
		enemy_db: EnemyDatabase,
		diff_lv: int,
		max_hp: int,
		bonuses_base: Dictionary,
		combat_seed: int
	) -> float:
	var b_copy: Dictionary = bonuses_base.duplicate(true)
	b_copy["encounter_tier"] = encounter_tier
	b_copy["potions"] = []
	var ctrl := CombatController.new(card_db, enemy_db)
	ctrl.start_combat(test_deck, eids, combat_seed, "模拟评估", diff_lv, max_hp, max_hp, b_copy)
	if ctrl.state == null or ctrl.state.enemies.is_empty():
		return -9999.0
	var init_e_hp: int = 0
	for e0 in ctrl.state.enemies:
		# 多形态进化 Boss（如实验体 115→230→345）必须将后续形态总血量计入基线，严防打穿形态1反而被误判为0%伤害反向淘汰强牌！
		init_e_hp += e0.max_hp + e0.get_status("adaptable") * 280
	var max_g_turns: int = 8 if encounter_tier == "elite" else 10
	var max_g_steps: int = 75 if encounter_tier == "elite" else 90
	var step_guard: int = 0
	while not ctrl.state.is_combat_over() and ctrl.state.turn_number <= max_g_turns and step_guard < max_g_steps:
		step_guard += 1
		var mv: Dictionary = CombatAISolver.choose_fast_rollout_action(ctrl)
		var mt: String = str(mv.get("type", "end_turn"))
		if mt == "hand_selection":
			var uids: Array[int] = []
			for u in mv.get("uids", []):
				uids.append(int(u))
			ctrl.submit_hand_selections(uids)
		elif mt == "play_card":
			ctrl.play_card(int(mv.get("card_uid", -1)), int(mv.get("target_idx", 0)))
		elif mt == "end_turn":
			ctrl.end_player_turn()
		else:
			break
	if ctrl.state.phase == CombatState.Phase.VICTORY:
		var hp_pct: float = float(ctrl.state.player.hp) / float(maxi(1, max_hp))
		return 110.0 + hp_pct * 95.0 - float(ctrl.state.turn_number) * 1.8
	var rem_e_hp: int = 0
	for e1 in ctrl.state.enemies:
		if e1.is_alive():
			var eff_rem: int = maxi(0, e1.hp - e1.get_status("poison") * 2 - e1.get_status("doom"))
			rem_e_hp += eff_rem + e1.get_status("adaptable") * 280
		elif e1.is_dormant and e1.get_status("adaptable") > 0:
			rem_e_hp += e1.get_status("adaptable") * 280
	var dealt_pct: float = clampf(1.0 - float(rem_e_hp) / float(maxi(1, init_e_hp)), 0.0, 1.0)
	var cur_hp_pct: float = float(maxi(0, ctrl.state.player.hp)) / float(maxi(1, max_hp))
	return dealt_pct * 82.0 + cur_hp_pct * 32.0


static func analyze_deck(deck_ids: Array[String], card_db: CardDatabase, owned_relics: Array = []) -> Dictionary:
	## 使用精确分数背包算法（Fractional Knapsack）测算当前牌组的每回合产出 P、临界费效 η_底、净体积 N_e 与各维度缺口
	var base_e: float = 3.0
	var base_d: float = 5.0
	var relic_orb_gen: int = 0
	var relic_star_gen: int = 0
	var relic_osty_gen: int = 0
	for rr in owned_relics:
		if rr is Dictionary:
			var eff: Variant = (rr as Dictionary).get("effects", {})
			if eff is Dictionary:
				var ed: Dictionary = eff as Dictionary
				var eb: int = int(ed.get("turn_start_energy", 0)) + int(ed.get("pickup_max_energy", 0)) + int(ed.get("energy_per_turn", 0))
				var db: int = int(ed.get("pickup_bonus_draw", 0)) + int(ed.get("draw_per_turn", 0)) + int(ed.get("turn_start_draw", 0))
				base_e += float(eb)
				base_d += float(db)
				if ed.get("turn_start_energy_every_n", null) is Dictionary:
					base_e += 0.33
				if not str(ed.get("start_orb", "")).is_empty() or int(ed.get("orb_slots_min", 0)) > 0:
					relic_orb_gen += 1
				if int(ed.get("start_stars", 0)) > 0 or int(ed.get("turn_start_stars", 0)) > 0:
					relic_star_gen += 1
				if int(ed.get("start_summon_osty", 0)) > 0 or int(ed.get("start_turn_summon_osty", 0)) > 0:
					relic_osty_gen += 1
	base_e = clampf(base_e, 3.0, 6.0)
	base_d = clampf(base_d, 5.0, 9.0)

	var tag_counts: Dictionary = {}
	var id_counts: Dictionary = {}
	var card_rows: Array[Dictionary] = []
	var attack_cnt: int = 0
	var non_basic_atk_cnt: int = 0
	var block_cnt: int = 0
	var non_basic_blk_cnt: int = 0
	var aoe_cnt: int = 0
	var scaling_cnt: int = 0
	var draw_cnt: int = 0
	var energy_gen_cnt: int = 0
	var high_cost_cnt: int = 0
	var star_gen_cnt: int = relic_star_gen
	var star_spender_cnt: int = 0
	var osty_gen_cnt: int = relic_osty_gen
	var orb_gen_cnt: int = relic_orb_gen
	var post_heal_val: int = RelicEffectEngine.get_run_relic_int(owned_relics, "post_combat_heal")
	var total_draw_sum: float = 0.0
	var valid_count: int = 0
	var basic_count: int = 0

	# 第一遍统计牌库标签、基础构成、产星/耗星数、奥斯提召唤数与充能球产球数（全五职业跨职业通用经济核算！）
	var defs_cache: Array[Dictionary] = []
	for raw_id in deck_ids:
		var is_upg: bool = raw_id.ends_with("+")
		var cid: String = CardSynergyService.strip_upgrade_suffix(raw_id)
		var def: CardDefinition = card_db.get_card(cid)
		if def == null:
			continue
		valid_count += 1
		if def.rarity == "basic":
			basic_count += 1
		id_counts[cid] = int(id_counts.get(cid, 0)) + 1
		if def.get_star_cost(is_upg) > 0 or def.is_x_star_cost:
			star_spender_cnt += 1
		for ef_pre in def.get_effects(is_upg):
			var et_p: String = str(ef_pre.get("type", ""))
			if et_p in ["gain_stars", "schedule_next_turn_stars"]:
				star_gen_cnt += 1
			elif et_p in ["summon_osty", "schedule_next_turn_summon"]:
				osty_gen_cnt += 1
			elif et_p == "channel_orb":
				orb_gen_cnt += 1
		# 严禁基础打击/防御污染流派标签计数（否则 4 张基础防御会被误判为叠甲防战流！）
		if def.rarity != "basic":
			for tg in def.mechanic_tags:
				tag_counts[tg] = int(tag_counts.get(tg, 0)) + 1
		defs_cache.append({"def": def, "upg": is_upg})

	var preliminary_profile: Dictionary = {
		"base_energy": base_e,
		"base_draw": base_d,
		"tag_counts": tag_counts,
		"id_counts": id_counts,
		"deck_size": maxi(1, valid_count),
		"attack_count": 0,
		"block_count": 0,
		"star_gen_count": star_gen_cnt,
		"star_spender_count": star_spender_cnt,
		"osty_gen_count": osty_gen_cnt,
		"orb_gen_count": orb_gen_cnt,
		"post_combat_heal": post_heal_val
	}

	# 第二遍量化每张牌的 (v, c, d) 并做分数背包计算 P 与 η_底
	for entry in defs_cache:
		var def: CardDefinition = entry["def"]
		var is_upg: bool = bool(entry["upg"])
		var m: Dictionary = estimate_card_metrics(def, is_upg, preliminary_profile)
		var c_val: float = float(m["c"])
		var d_val: float = float(m["d"])
		var v_val: float = float(m["v"])
		total_draw_sum += d_val
		if def.type == "attack":
			attack_cnt += 1
			if def.rarity != "basic":
				non_basic_atk_cnt += 1
		if bool(m["has_block"]):
			block_cnt += 1
			if def.rarity != "basic":
				non_basic_blk_cnt += 1
		if bool(m["is_aoe"]):
			aoe_cnt += 1
		if bool(m["is_scaling"]):
			scaling_cnt += 1
		if d_val >= 1.0:
			draw_cnt += 1
		if bool(m["generates_energy"]):
			energy_gen_cnt += 1
		if c_val >= 2.0:
			high_cost_cnt += 1
		var ratio: float = 999.0 if (c_val <= 0.0 and v_val > 0.0) else (v_val / maxf(0.5, c_val))
		card_rows.append({"v": v_val, "c": c_val, "ratio": ratio})

	var net_size: float = maxf(3.0, float(maxi(1, valid_count)) - total_draw_sum * 0.85)
	var turns_per_cycle: float = net_size / base_d
	var energy_budget: float = base_e * turns_per_cycle

	# 分数背包按单费效率从高到低填满一轮能量预算
	card_rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["ratio"]) > float(b["ratio"])
	)
	var rem_e: float = energy_budget
	var cycle_val: float = 0.0
	var eta_min: float = 0.0
	for row in card_rows:
		var v_i: float = float(row["v"])
		var c_i: float = float(row["c"])
		if v_i <= 0.0:
			continue
		if c_i <= 0.0:
			cycle_val += v_i
			continue
		if rem_e >= c_i:
			cycle_val += v_i
			rem_e -= c_i
			eta_min = float(row["ratio"])
		elif rem_e > 0.001:
			var frac: float = rem_e / c_i
			cycle_val += v_i * frac
			rem_e = 0.0
			eta_min = float(row["ratio"])
			break
		else:
			break
	if rem_e > 0.15:
		eta_min = 0.0

	var deck_p: float = maxf(18.0, cycle_val / maxf(0.5, turns_per_cycle))
	return {
		"base_energy": base_e,
		"base_draw": base_d,
		"deck_p": deck_p,
		"eta_min": clampf(eta_min, 0.0, 14.0),
		"net_size": net_size,
		"deck_size": maxi(1, valid_count),
		"basic_count": basic_count,
		"attack_count": attack_cnt,
		"non_basic_atk_cnt": non_basic_atk_cnt,
		"block_count": block_cnt,
		"non_basic_blk_cnt": non_basic_blk_cnt,
		"aoe_count": aoe_cnt,
		"scaling_count": scaling_cnt,
		"draw_count": draw_cnt,
		"energy_gen_count": energy_gen_cnt,
		"high_cost_ratio": float(high_cost_cnt) / float(maxi(1, valid_count)),
		"star_gen_count": star_gen_cnt,
		"star_spender_count": star_spender_cnt,
		"osty_gen_count": osty_gen_cnt,
		"orb_gen_count": orb_gen_cnt,
		"post_combat_heal": post_heal_val,
		"tag_counts": tag_counts,
		"id_counts": id_counts
	}


static func estimate_card_metrics(def: CardDefinition, is_upg: bool, profile: Dictionary) -> Dictionary:
	## 量化单张卡牌的 (V, c, d) 与功能特征（含多段/AOE/状态/充能球/能力牌/流派协同放大）
	var raw_c: int = def.get_cost(is_upg)
	var c_val: float = 2.0 if def.is_x_cost else float(maxi(0, raw_c))
	var star_c: int = def.get_star_cost(is_upg)
	var tag_counts: Dictionary = profile.get("tag_counts", {})
	var str_density: int = int(tag_counts.get("strength", 0))
	var poison_density: int = int(tag_counts.get("poison", 0))
	var exhaust_density: int = int(tag_counts.get("exhaust", 0))
	var shiv_density: int = int(tag_counts.get("shiv", 0))
	var discard_density: int = int(tag_counts.get("discard", 0))
	var orb_density: int = int(tag_counts.get("orb", 0)) + int(tag_counts.get("focus", 0))
	var block_density: int = int(tag_counts.get("block", 0))
	var star_gen_cnt: int = int(profile.get("star_gen_count", 0))
	var star_spender_cnt: int = int(profile.get("star_spender_count", 0))
	var osty_gen_cnt: int = int(profile.get("osty_gen_count", 0))
	var doom_density: int = int(tag_counts.get("doom", 0))
	var forge_density: int = int(tag_counts.get("forge", 0))
	var post_heal_p: int = int(profile.get("post_combat_heal", 0))
	# 星星是稀缺二元费用（1 星星 ≈ 0.55~0.75 点等效能量成本！严防无视 star_cost 把 7星七星 / 3星星界脉冲当白嫖神卡狂抓卡死！）
	if star_c > 0:
		var star_e_rate: float = 0.45 if star_gen_cnt >= 4 else (0.65 if star_gen_cnt >= 2 else 0.95)
		c_val += float(star_c) * star_e_rate
	elif def.is_x_star_cost:
		c_val += 1.2

	var dmg_total: float = 0.0
	var blk_total: float = 0.0
	var draw_total: float = 0.0
	var energy_gain: float = 0.0
	var utility_val: float = 0.0
	var neg_penalty: float = 0.0
	var is_aoe: bool = (def.target == "all_enemies")
	var is_scaling: bool = (def.type == "power")
	var max_hits: int = 1

	var effs: Array[Dictionary] = def.get_effects(is_upg)
	for ef in effs:
		var et: String = str(ef.get("type", ""))
		var amt: float = _resolve_static_amount(ef.get("amount", 0))
		var hits_val: float = _resolve_static_hits(ef.get("hits", 1))
		if def.is_x_cost and str(ef.get("hits", "")) != "" and ef.get("hits") is Dictionary:
			hits_val = 2.5
		max_hits = maxi(max_hits, int(hits_val))

		match et:
			"damage", "damage_vigor_mult":
				var mult: float = 1.85 if (str(ef.get("target", def.target)) == "all_enemies") else 1.0
				if mult > 1.0:
					is_aoe = true
				var per_hit_bonus: float = float(mini(4, str_density)) * 1.1 if hits_val >= 2.0 else 0.0
				dmg_total += (amt + per_hit_bonus) * hits_val * mult
			"damage_all":
				is_aoe = true
				dmg_total += amt * hits_val * 1.85
			"damage_from_block":
				dmg_total += 3.0 + float(mini(6, block_density)) * 2.6
			"block":
				blk_total += amt
			"draw":
				draw_total += amt
			"gain_energy", "gain_energy_next_turn":
				energy_gain += amt
			"channel_orb":
				var otype_c: String = str(ef.get("orb_type", ""))
				var o_cnt: float = maxf(1.0, _resolve_static_amount(ef.get("count", ef.get("amount", 1))))
				utility_val += (7.8 + float(mini(5, orb_density)) * 1.45) * o_cnt
				if otype_c == "frost":
					blk_total += 6.5 * o_cnt
				elif otype_c == "lightning":
					dmg_total += 5.5 * o_cnt
				elif otype_c == "glass":
					is_aoe = true
					dmg_total += 9.5 * o_cnt
				elif otype_c in ["dark", "plasma"]:
					is_scaling = true
					utility_val += 5.5 * o_cnt
			"evoke_orb":
				utility_val += 8.0 + float(mini(5, orb_density)) * 1.5
			"evoke_all_orbs":
				utility_val += 10.5 + float(mini(5, orb_density)) * 2.2
			"add_orb_slots":
				is_scaling = true
				utility_val += maxf(1.0, amt) * 7.8 + float(mini(4, orb_density)) * 1.5
			"trigger_orb_passives":
				utility_val += 7.5 + float(mini(5, orb_density)) * 1.8
			"trigger_poison":
				is_scaling = true
				dmg_total += 4.0 + float(mini(5, poison_density)) * 3.8
			"forge":
				is_scaling = (forge_density >= 1)
				dmg_total += maxf(3.0, amt) * (1.28 if forge_density >= 1 else 0.85)
			"summon_sovereign_blade":
				dmg_total += 9.5 + float(mini(5, forge_density)) * 2.0
			"gain_stars", "schedule_next_turn_stars":
				# 储君/耗星牌组缺产星时高优先；零耗星牌组跨职业纯产星废牌压低至 0.6（防止铁甲抓 4 张产星卡 0 耗星！）
				var star_w: float = (4.5 if star_gen_cnt < 3 else 3.0) if star_spender_cnt >= 1 else 0.6
				utility_val += maxf(1.0, amt) * star_w
			"retain_hand_turn":
				utility_val += 6.5
				blk_total += 2.5
			"summon_osty", "schedule_next_turn_summon":
				var osty_amt: float = maxf(2.0, amt)
				blk_total += osty_amt * 1.25
				utility_val += osty_amt * 0.65
			"osty_damage":
				dmg_total += (amt + (7.0 if osty_gen_cnt >= 2 else 3.5)) * hits_val
			"trigger_doom_execute":
				if doom_density >= 2:
					is_scaling = true
					dmg_total += 10.0 + float(mini(4, doom_density - 1)) * 2.4
				else:
					dmg_total += 4.5
			"add_copy_to_pile":
				var c_add_id: String = str(ef.get("card_id", ""))
				var c_add_n: float = maxf(1.0, _resolve_static_amount(ef.get("count", ef.get("amount", 1))))
				if c_add_id in ["burn", "void", "wound", "dazed", "slimed", "decay", "debris"]:
					# 严惩往自己牌堆塞灼伤/虚空/伤口/晕眩/黏液/碎屑的负面副作用（独立计入 neg_penalty，防止任何兜底抹除！）
					var clog_pen: float = 13.5 if c_add_id in ["burn", "void", "wound", "slimed", "debris"] else 6.5
					neg_penalty += c_add_n * clog_pen
				elif c_add_id == "soul":
					draw_total += c_add_n * 0.45
					utility_val += c_add_n * 1.8
				elif c_add_id == "shiv":
					dmg_total += c_add_n * (4.5 + float(mini(4, shiv_density)) * 1.0)
				else:
					utility_val += c_add_n * 3.5
			"scrape_draw":
				draw_total += maxf(1.0, amt) * 0.75
			"return_zero_cost_from_discard":
				var z_cnt: int = int(tag_counts.get("zero_cost", 0))
				utility_val += (2.0 if z_cnt < 3 else (9.5 + float(mini(4, z_cnt)) * 2.2))
			"add_card_to_hand", "add_named_card_to_hand", "create_card":
				var cid_add: String = str(ef.get("card_id", ""))
				var cnt_add: float = maxf(1.0, _resolve_static_amount(ef.get("count", ef.get("amount", 1))))
				if cid_add in ["burn", "void", "wound", "dazed", "slimed", "decay", "debris"]:
					# 严禁把《碰撞轨迹》等往手里塞碎屑/废牌的负面副作用当成正面生牌倒加分！
					neg_penalty += cnt_add * (11.5 if cid_add in ["burn", "void", "wound", "debris", "slimed"] else 6.5)
				elif cid_add == "shiv":
					dmg_total += cnt_add * (4.8 + float(mini(4, shiv_density)) * 1.0)
				else:
					utility_val += cnt_add * 4.5
			"fill_hand_with_card":
				var f_cid: String = str(ef.get("card_id", ""))
				if f_cid in ["burn", "void", "wound", "dazed", "slimed", "decay", "debris"]:
					# 《迫降》用碎屑填满整手牌在长战 Boss 中严重堵塞抽牌循环，给予严厉负面代价折算！
					neg_penalty += 30.0
				elif f_cid == "shiv":
					dmg_total += 16.0 + float(mini(4, shiv_density)) * 2.5
				else:
					utility_val += 8.0
			"register_rule":
				var rid_reg: String = str(ef.get("rule_id", ""))
				is_scaling = true
				match rid_reg:
					"afterimage":
						blk_total += 12.0
						utility_val += 9.0
					"noxious_fumes":
						dmg_total += 12.0 + float(mini(4, poison_density)) * 2.0
						utility_val += 7.0
					"infinite_blades":
						dmg_total += 9.5 + float(mini(4, shiv_density)) * 1.8
						utility_val += 4.5
					"tools_of_the_trade":
						draw_total += 1.0
						utility_val += 9.0 + float(mini(4, discard_density)) * 1.8
					"corrosive_wave":
						dmg_total += 11.0 + float(mini(4, poison_density)) * 1.8
					"serpent_form", "master_planner", "speedster":
						utility_val += 15.0
					"demon_form", "pyre", "friendship":
						utility_val += 18.0
					"crimson_mantle":
						# 《绯红披风》每回合开始扣 1 真血：有战后回血时极强，无战后回血脆皮职业每战白掉 6~10 真血！
						utility_val += 14.0
						if post_heal_p < 5:
							neg_penalty += 11.5
					"feel_no_pain", "dark_embrace":
						utility_val += 9.5 + float(mini(4, exhaust_density)) * 2.5
					"rupture", "juggernaut", "vicious":
						utility_val += 12.5
					"inferno_aoe":
						utility_val += 11.5
					"inferno_tick":
						# 《狱火》每回合开始扣 1 真血：无战后回血脆皮职业严防抓入慢性自杀！
						if post_heal_p < 5:
							neg_penalty += 12.0
					"burst", "one_two_punch":
						utility_val += 11.5
					"flame_barrier", "rage":
						utility_val += 6.5
					"wraith_form":
						utility_val -= 4.0 # 负面每回合-1敏捷代价，正面2~3层无实体已由apply_status加分
					_:
						utility_val += 11.0
			"apply_status":
				var sid: String = str(ef.get("status", ""))
				var eff_tgt: String = str(ef.get("target", def.target))
				var is_all_e: bool = (eff_tgt == "all_enemies")
				var is_enemy_tgt: bool = (eff_tgt in ["enemy", "all_enemies", "random_enemy"])
				var t_mult: float = 1.65 if is_all_e else 1.0
				match sid:
					"vulnerable":
						if is_enemy_tgt:
							utility_val += minf(amt, 3.0) * 3.8 * t_mult
						else:
							utility_val -= minf(amt, 3.0) * 4.0
					"weak":
						if is_enemy_tgt:
							utility_val += minf(amt, 3.0) * 3.6 * t_mult
							blk_total += 2.5 * t_mult
						else:
							utility_val -= minf(amt, 3.0) * 3.5
					"strength", "dexterity", "focus":
						if is_enemy_tgt:
							# 给敌人加力量是负面代价，给敌人减力量（amt < 0，如缴械/萎靡）是极强正面减伤！
							if amt < 0.0:
								is_scaling = true
								blk_total += absf(amt) * 4.5 * t_mult
								utility_val += absf(amt) * 3.5 * t_mult
							else:
								neg_penalty += amt * 20.0 * t_mult
						else:
							is_scaling = true
							utility_val += amt * 7.8
					"poison":
						var p_mult: float = 1.0 + float(mini(5, poison_density)) * 0.16
						dmg_total += amt * 2.15 * t_mult * p_mult
						if amt >= 4.0:
							is_scaling = true
					"doom":
						# 灾厄在面对实验体(变身清状态)/永世沙漏(人工制品)前不降血不减员，按牌库灾厄密度理性折算
						var doom_m: float = 0.58 if doom_density == 0 else (0.85 if doom_density == 1 else (1.08 + float(mini(4, doom_density - 2)) * 0.12))
						var doom_aoe_m: float = 1.35 if is_all_e else 1.0
						dmg_total += amt * doom_m * doom_aoe_m
						if amt >= 12.0 and doom_density >= 1:
							is_scaling = true
					"metallicize", "plating", "crust":
						is_scaling = true
						blk_total += amt * 2.6
					"vigor":
						dmg_total += amt * 1.05
					"intangible", "buffer":
						blk_total += amt * 14.0
					"thorns":
						utility_val += amt * 3.5
					"sword_mark":
						dmg_total += amt * 2.6 * t_mult
					"next_turn_draw":
						draw_total += amt * 0.85
					"next_turn_energy":
						energy_gain += amt * 0.85
					"borrowed_time_cost":
						# 《预借时间》让本回合全牌费 +1，极高负面代价，独立计入 neg_penalty 防任何兜底抹除！
						neg_penalty += 26.0
					"neurosurge":
						# 《精神过载》每回合给自己叠 3 层灾厄，打 8~12 回合的 A10 Boss 必把玩家直接处决暴毙！
						neg_penalty += 54.0
					"temp_focus":
						# 临时集中：正面为短期充能球增益，负面（如超能光束降集中）会严重破坏充能球体系！
						if amt < 0.0:
							neg_penalty += absf(amt) * (6.5 if orb_density >= 2 else 3.5)
						else:
							utility_val += amt * (4.2 + float(mini(4, orb_density)) * 0.8)
					"loop", "machine_learning", "storm", "coolant", "hailstorm", "thunder", "consuming_shadow":
						is_scaling = true
						utility_val += 13.5 + float(mini(4, orb_density)) * 1.8
					"envenom", "accelerant", "fan_of_knives", "phantom_blades":
						is_scaling = true
						utility_val += 14.0 + float(mini(4, poison_density + shiv_density)) * 1.6
					"next_turn_block":
						blk_total += amt * 0.92
					_:
						if def.type == "power":
							is_scaling = true
							utility_val += 12.5
			"double_strength", "multiply_poison":
				is_scaling = true
				utility_val += 8.0 + float(mini(5, str_density + poison_density)) * 2.8
			"unsheathe_sword", "sheathe_sword", "forge_sword":
				utility_val += maxf(1.0, amt) * 3.2
			"shatter_sword":
				utility_val += 7.5
			"discard_hand":
				if str(ef.get("mode", "")) == "all" and def.id != "calculated_gamble":
					# 弃掉全部手牌（如《钢铁风暴》）：在无足够小刀/弃牌配合时极易丢光防御卡暴毙！
					if shiv_density < 2 and discard_density < 2:
						neg_penalty += 14.0
					else:
						neg_penalty += 4.0
			"discard_hand_choice", "discard_all":
				if discard_density >= 2:
					utility_val += 3.5
			"exhaust_hand_choice", "exhaust_random":
				if exhaust_density >= 1:
					utility_val += 3.8
			"lose_hp", "self_damage":
				# 区分一次性消耗核弹（如《祭品》整场只扣一次血却抢回巨大节奏）与可重复打出的自残牌：
				# 无战后回血遗物的脆皮职业（静默/故障/储君/亡灵）重复打放血/血墙/御血术极易把血线耗干暴毙！
				var self_hp_rate: float = 0.42 if def.exhaust_self else (0.75 if post_heal_p >= 5 else 2.85)
				neg_penalty += amt * self_hp_rate
				if int(tag_counts.get("self_damage", 0)) >= 2:
					utility_val += 2.2

	# 能力牌 / 特殊机制保底估值（仅对正向产出兜底，绝不可覆盖 neg_penalty 抹除精神过载等负面雷！）
	var p_rules: Array[Dictionary] = def.get_passive_rules(is_upg)
	if def.type == "power":
		if neg_penalty < 10.0:
			is_scaling = true
		else:
			is_scaling = false
		var min_power_v: float = 9.5 + c_val * 2.2
		if not p_rules.is_empty():
			min_power_v += 2.5
		var pos_sum_p: float = dmg_total + blk_total * 1.2 + energy_gain * 6.5 + draw_total * 2.2 + utility_val
		if neg_penalty < 10.0 and pos_sum_p < min_power_v:
			utility_val += (min_power_v - pos_sum_p)
	elif neg_penalty < 5.0 and dmg_total + blk_total + utility_val < 2.0 and draw_total <= 0.0 and energy_gain <= 0.0:
		# 特殊功能技能牌（如检索/复制/降费/姿态切换）按稀有度赋予稳健功能估值
		utility_val += 9.5 if def.rarity == "rare" else (7.0 if def.rarity == "uncommon" else 4.5)

	# 词条加分（保留 / 固有 / 奇巧 / 升级版微增）
	if def.retain:
		utility_val += 1.6
	if def.innate:
		utility_val += 1.2
	if def.sly and discard_density >= 1:
		utility_val += 4.5 + float(mini(4, discard_density)) * 0.8
	if is_upg:
		utility_val += 1.2

	# 净过牌过滤与手牌选择权红利（防止《祭品》《肾上腺素》《战斗专注》《杂技》在低 P 开局被低估）
	if draw_total >= 1.0:
		utility_val += draw_total * 2.2

	# 严防故障机器人充能球牌组错抓《超能光束》自废 3 点集中毁掉整套冰/电球引擎！
	if def.id == "hyperbeam" and orb_density >= 2:
		neg_penalty += 18.0
	if def.id == "neurosurge":
		neg_penalty = maxf(neg_penalty, 54.0)

	# 统一折算为标准价值分 V（A10 生存核心：1 伤 = 1.0，1 甲 = 1.35，1 回费 = 6.5，独立扣除 neg_penalty！）
	var total_v: float = dmg_total + blk_total * 1.35 + energy_gain * 6.5 + utility_val - neg_penalty

	# 严苛高星费门槛折算（彻底杜绝储君在产星不足时盲抓 1~2 张 7 星《七星》卡死手牌！）
	if def.star_cost >= 5 and star_gen_cnt < 5:
		total_v *= 0.25
		total_v -= 18.0
	elif def.star_cost >= 3 and star_gen_cnt < 3:
		total_v *= 0.52
		total_v -= 8.0

	# 严苛打出前提条件折算（彻底修复《华丽收场 grand_finale》0费60AOE 被当成111分无条件核弹狂抓卡死的 Bug！）
	if not def.play_conditions.is_empty():
		var cond_mult: float = 0.65
		for pc in def.play_conditions:
			if pc is Dictionary:
				var ptype: String = str((pc as Dictionary).get("type", ""))
				if ptype == "draw_pile_empty":
					cond_mult = minf(cond_mult, 0.12)
				elif ptype == "hand_only_attacks":
					cond_mult = minf(cond_mult, 0.35)
				elif ptype in ["hand_only_skills", "enemy_intends_attack"]:
					cond_mult = minf(cond_mult, 0.65)
		total_v *= cond_mult
		if cond_mult <= 0.20:
			total_v -= 18.0

	return {
		"v": total_v,
		"c": c_val,
		"d": draw_total,
		"dmg": dmg_total,
		"blk": blk_total,
		"neg_penalty": neg_penalty,
		"has_block": blk_total >= 4.0,
		"is_aoe": is_aoe,
		"is_scaling": is_scaling,
		"generates_energy": energy_gain >= 1.0,
		"max_hits": max_hits
	}


static func _evaluate_stage_and_archetype_need(
		def: CardDefinition,
		is_upg: bool,
		m: Dictionary,
		profile: Dictionary,
		stage_index: int,
		hp: int,
		max_hp: int
	) -> Dictionary:
	var bonus: float = 0.0
	var reasons: Array[String] = []
	var hp_ratio: float = float(hp) / float(maxi(1, max_hp))
	var non_basic_atk: int = int(profile["non_basic_atk_cnt"])
	var non_basic_blk: int = int(profile["non_basic_blk_cnt"])
	var aoe_cnt: int = int(profile["aoe_count"])
	var scaling_cnt: int = int(profile["scaling_count"])
	var draw_cnt: int = int(profile["draw_count"])
	var base_e: float = float(profile["base_energy"])
	var tag_counts: Dictionary = profile["tag_counts"]

	# 1. Act 1 前期（第 0~10 层）：极度渴求高效前置爆发输出（秒杀小怪/异蛙扭动虫/防瀑布巨兽与仪式兽拖死）+ 优质低费防/AOE；拒接纯技能/慢热高费牌
	if stage_index <= 10:
		if non_basic_atk < 4 and float(m["dmg"]) >= 8.0 and float(m["c"]) <= 2.0:
			var eff_dmg: float = float(m["dmg"]) / maxf(0.8, float(m["c"]))
			bonus += 7.2 if non_basic_atk < 2 else (5.4 if eff_dmg >= 9.5 else 3.6)
			reasons.append("补足前期抢杀爆发")
		elif non_basic_atk < 3 and def.type != "attack" and float(m["dmg"]) < 5.0 and not bool(m["has_block"]) and not (float(m["c"]) <= 0.0 and float(m["d"]) >= 2.0 and bool(m["generates_energy"])):
			bonus -= 5.2
		if def.type == "power" and float(m["c"]) >= 2.0 and non_basic_atk < 3 and not (def.id in ["echo_form", "wraith_form", "envenom", "demon_form", "void_form", "reaper_form", "biased_cognition"]):
			bonus -= 3.8

	# 2. Act 1 中段 ~ Act 2 全程（第 3~31 层）：群体清场 AOE（对抗史莱姆/蛞蝓/地精/异螨）与高效防/虚弱极其关键
	if stage_index >= 2 and stage_index <= 31 and aoe_cnt < 2 and bool(m["is_aoe"]):
		bonus += 4.2 if aoe_cnt == 0 else 2.0
		reasons.append("填补群体清场缺口")

	var target_blk_cnt: int = 5 if stage_index < 14 else (7 if stage_index < 26 else 9)
	if (non_basic_blk < target_blk_cnt or hp_ratio < 0.68) and bool(m["has_block"]):
		var blk_need: float = 5.0 if (hp_ratio < 0.58 or (stage_index >= 16 and non_basic_blk < 4)) else 3.4
		bonus += blk_need
		reasons.append("补强A10生存防御")

	# 3. Act 1 末 ~ Act 3（第 10 层起）：急需终局指数成长 Scaling 战胜精英与守关 Boss
	if stage_index >= 10 and scaling_cnt < 4 and bool(m["is_scaling"]):
		bonus += 4.6 if scaling_cnt < 2 else 2.5
		reasons.append("补齐中后期成长核心")

	# 4. 运转过牌需求：能量 >= 4 或卡组已厚但过牌稀缺时，优质抽牌价值暴涨
	if float(m["d"]) >= 1.0 and (draw_cnt < 4 or base_e >= 4.0):
		bonus += 3.0 if base_e >= 4.0 else 2.0
		reasons.append("加速关键牌运转")

	# 5. 流派主轴与全五职业跨职业王牌协同深度共振
	var best_tag_match: int = 0
	for tg in def.mechanic_tags:
		if tg in ["common", "block"]:
			continue
		var cnt: int = int(tag_counts.get(tg, 0))
		if cnt > best_tag_match:
			best_tag_match = cnt
	if best_tag_match >= 2:
		# 五角色 350 卡混池强化主轴乘数收敛：鼓励自然成型 1~2 条能打穿 Act 3 600 血 Boss 的核心协同轴！
		bonus += minf(7.0, float(best_tag_match - 1) * 1.80)
		reasons.append("契合当前核心流派")

	var str_cnt_x: int = int(tag_counts.get("strength", 0))
	var exhaust_cnt_x: int = int(tag_counts.get("exhaust", 0))
	var orb_gen_x: int = int(profile.get("orb_gen_count", 0))
	var id_cnts_x: Dictionary = profile.get("id_counts", {})
	if str_cnt_x >= 2 and (int(m.get("max_hits", 1)) >= 2 or def.has_tag("shiv")):
		bonus += 2.6
		reasons.append("跨职业力量多段爆发")
	if int(id_cnts_x.get("barricade", 0)) >= 1 and float(m.get("blk", 0.0)) >= 10.0:
		bonus += 2.8
		reasons.append("跨职业壁垒厚甲共振")
	if (int(id_cnts_x.get("dark_embrace", 0)) >= 1 or int(id_cnts_x.get("feel_no_pain", 0)) >= 1 or exhaust_cnt_x >= 3) and (def.exhaust_self or def.has_tag("shiv") or def.has_tag("soul")):
		bonus += 2.4
		reasons.append("跨职业消耗引擎联动")
	if orb_gen_x >= 2 and (def.has_tag("focus") or def.has_tag("orb")):
		bonus += 2.2
		reasons.append("跨职业充能球协同")

	if is_upg and def.rarity != "basic":
		bonus += 1.0

	var summary: String = "、".join(reasons) if not reasons.is_empty() else "高效单卡提升"
	return {"bonus": bonus, "reason": summary}


static func score_relic(
		rdict: Dictionary,
		deck_ids: Array[String],
		card_db: CardDatabase,
		context: Dictionary = {}
	) -> float:
	## 精准量化任意宝物/先古遗物对当前卡组的真实 A10 胜率价值（100% 对齐 sts2_relics.json 与 RelicEffectEngine 真实键名！）
	if rdict.is_empty():
		return -99.0
	var act_num: int = int(context.get("act_num", 1))
	var role_id: String = str(context.get("role_id", ""))
	var hp: int = int(context.get("hp", 80))
	var max_hp: int = maxi(1, int(context.get("max_hp", 80)))
	var hp_ratio: float = float(hp) / float(max_hp)
	var rid: String = str(rdict.get("id", ""))
	var eff: Dictionary = rdict.get("effects", {}) if (rdict.get("effects", {}) is Dictionary) else {}
	var sc: float = 16.0

	# 1. 每回合永久额外能量与能量经济（A10 绝对第一梯队压倒性成长！3费->4费每回合行动量暴涨+33%！）
	var e_gain: int = int(eff.get("turn_start_energy", 0)) + int(eff.get("pickup_max_energy", 0))
	if e_gain > 0:
		sc += 38.0 * float(e_gain)
	if eff.get("turn_start_energy_every_n", null) is Dictionary:
		sc += 18.0
	if eff.get("turn_start_energy_on_turn", null) is Dictionary:
		sc += 14.0
	if eff.get("turn_start_energy_from_turn", null) is Dictionary:
		sc += 22.0
	if int(eff.get("turn_end_next_energy_if_unspent", 0)) > 0:
		sc += 16.0
	var e_t1: int = int(eff.get("first_turn_energy", 0))
	if e_t1 > 0:
		sc += 11.5 * float(e_t1)
	if eff.get("on_play_high_cost_energy", null) is Dictionary:
		sc += 24.0 * float(maxi(1, int((eff["on_play_high_cost_energy"] as Dictionary).get("energy", 1))))
	if bool(eff.get("conserve_energy", false)):
		sc += 28.0 # 冰淇淋：跨回合保留全部剩余能量
	if bool(eff.get("on_play_power_random_free", false)):
		sc += 22.0 # 干瘪之手：打能力牌令一张手牌变 0 费
	if eff.get("on_enemy_death_energy_draw", null) is Dictionary:
		sc += 18.0 # 地精之角：击杀敌人回能+抽牌
	if int(eff.get("turn_end_next_energy_if_no_attack", 0)) > 0:
		sc += 14.0 * float(int(eff.get("turn_end_next_energy_if_no_attack", 0)))

	# 2. 过牌、起手牌与免费派生牌（补全 turn_start_draw / first_n_turns_extra_draw / 十字弓等高频真实键！）
	var d_perm: int = int(eff.get("pickup_bonus_draw", 0)) + int(eff.get("turn_start_draw", 0))
	var d_t1: int = int(eff.get("first_turn_extra_draw", 0))
	sc += float(d_perm) * 23.0 + float(d_t1) * 7.5
	if eff.get("first_n_turns_extra_draw", null) is Dictionary:
		var fn_d: Dictionary = eff["first_n_turns_extra_draw"] as Dictionary
		sc += minf(22.0, float(int(fn_d.get("turns", 2)) * int(fn_d.get("draw", 1))) * 6.5)
	if int(eff.get("start_hand_random_free", 0)) > 0:
		sc += 14.0 * float(int(eff.get("start_hand_random_free", 0)))
	if int(eff.get("turn_start_add_free_attack", 0)) > 0:
		sc += 22.0 * float(int(eff.get("turn_start_add_free_attack", 0)))
	var sh_cards: Variant = eff.get("start_hand_cards", null)
	if sh_cards is Array and not (sh_cards as Array).is_empty():
		sc += 10.0 * float((sh_cards as Array).size())
	if int(eff.get("start_draw_zero_cost_cards", 0)) > 0:
		sc += 8.0 * float(int(eff.get("start_draw_zero_cost_cards", 0)))
	if eff.get("turn_end_next_draw_if_cards_lte", null) is Dictionary:
		sc += 18.0 # 怀表
	if int(eff.get("first_hp_loss_draw", 0)) > 0:
		sc += 11.0
	if int(eff.get("empty_hand_draw", 0)) > 0:
		sc += 12.0
	if int(eff.get("turn_end_discount_retained", 0)) > 0:
		sc += 7.5 * float(int(eff.get("turn_end_discount_retained", 0)))

	# 3. 自动全升级 / 赠送高稀有牌 / 删基础牌 / 随机升级 / 额外送宝物 / 选牌扩容
	var auto_upg: String = str(eff.get("auto_upgrade_reward_type", ""))
	if auto_upg == "all":
		sc += 34.0 if act_num <= 2 else 14.0
	elif not auto_upg.is_empty():
		sc += 20.0 if act_num <= 2 else 8.0
	if bool(eff.get("on_play_upgrade_card", false)):
		sc += 26.0 # 剃刀牙：战斗中出牌永久升级
	if bool(eff.get("on_card_added_duplicate", false)):
		sc += 16.0 if act_num <= 2 else 6.0 # 宾邦：拿牌自动双份
	if int(eff.get("start_upgrade_draw_pile", 0)) > 0:
		sc += 2.6 * float(int(eff.get("start_upgrade_draw_pile", 0)))
	if bool(eff.get("start_upgrade_first_hand", false)):
		sc += 10.0
	if int(eff.get("extra_reward_card_choice", 0)) > 0:
		sc += float(int(eff.get("extra_reward_card_choice", 0))) * (10.5 if act_num <= 2 else 3.5)
	if bool(eff.get("no_damage_upgrade_rewards", false)):
		sc += 14.0 if act_num <= 2 else 5.0

	var p_add: Variant = eff.get("pickup_add_random_cards", null)
	if p_add is Dictionary:
		var a_rar: String = str((p_add as Dictionary).get("rarity", "any"))
		var a_cnt: int = int((p_add as Dictionary).get("count", 1))
		var a_upg: bool = bool((p_add as Dictionary).get("upgraded", false))
		var per_c: float = 10.0 if a_rar == "rare" else (7.0 if a_rar == "uncommon" else 3.5)
		if a_upg:
			per_c += 3.5
		sc += float(a_cnt) * per_c

	var p_upg: Variant = eff.get("pickup_upgrade_random", null)
	if p_upg is Dictionary:
		sc += float(int((p_upg as Dictionary).get("count", 1))) * 6.5

	var p_rm: int = int(eff.get("pickup_remove_random_starter", 0))
	if p_rm > 0:
		sc += float(p_rm) * 11.5

	var p_tr: Variant = eff.get("pickup_transform_random", null)
	if p_tr is Dictionary:
		sc += float(int((p_tr as Dictionary).get("count", 1))) * (9.0 if bool((p_tr as Dictionary).get("upgraded", false)) else 5.5)

	var p_brel: int = int(eff.get("pickup_bonus_relics", 0))
	if p_brel > 0:
		sc += float(p_brel) * 16.0

	# 4. 战斗永久属性、开局双方状态、保命防暴毙、续航、格挡与全五职业跨职业动态资源估值
	var d_has_orb: bool = (role_id == "classic_defect")
	var d_has_star: bool = (role_id == "classic_regent")
	var d_has_osty: bool = (role_id == "classic_necrobinder")
	var d_poison_cnt: int = 0
	var d_discard_cnt: int = 0
	var d_high_cost_cnt: int = 0
	if card_db != null:
		for raw_rcid in deck_ids:
			var rdef: CardDefinition = card_db.get_card(CardSynergyService.strip_upgrade_suffix(raw_rcid))
			if rdef == null:
				continue
			if rdef.get_cost(raw_rcid.ends_with("+")) >= 2 and not rdef.is_x_cost:
				d_high_cost_cnt += 1
			if rdef.uses_orbs():
				d_has_orb = true
			if rdef.uses_stars():
				d_has_star = true
			if rdef.is_osty_attack or rdef.has_tag("osty") or rdef.has_tag("summon"):
				d_has_osty = true
			if rdef.has_tag("poison"):
				d_poison_cnt += 1
			if rdef.has_tag("discard"):
				d_discard_cnt += 1

	# 4.1 宇宙级免死减伤与开局玩家状态（start_player_status 覆盖全游 31 件核心遗物！）
	if int(eff.get("max_hp_loss_per_turn", 0)) > 0:
		sc += 46.0 # 律动残余：每回合最多掉 20 血，A10 终局防女王/实验体/沙漏秒杀第一神器！
	var sp_st: Variant = eff.get("start_player_status", null)
	if sp_st is Dictionary:
		for st_k in (sp_st as Dictionary).keys():
			var st_v: float = float(int((sp_st as Dictionary)[st_k]))
			match str(st_k):
				"intangible":
					sc += st_v * 26.0 # 开局无实体：前两回合近乎无敌！
				"metallicize", "plating":
					sc += st_v * 4.8 # 钗(7层金属化)/钨合金棒/护喉：每回合自动叠甲神技！
				"next_card_double":
					sc += st_v * 20.0 # 佩尔的增生组织/飞斧：开局首牌双发！
				"strength", "dexterity":
					sc += st_v * 14.0
				"focus":
					sc += st_v * (15.0 if d_has_orb else 1.5)
				"ritual":
					sc += st_v * 18.0 # 烤面包手套/硫磺：每回合滚雪球加力量！
				"buffer":
					sc += st_v * 14.0 # 蜥蜴尾巴/钨合金棒：抵挡一次全额掉血！
				"thorns":
					sc += st_v * 4.0
				"artifact":
					sc += st_v * 9.0
				"vigor":
					sc += st_v * 2.0
				"confused":
					sc -= st_v * (34.0 if rid == "fake_snecko_eye" else 18.0) # 假异蛇之眼纯坑直接拉黑；真异蛇之眼(+2抽)适度折算混乱成本，与+1能量神器平起平坐！

	# 4.2 开局全体敌人状态（含正面虚弱/易伤/灾厄/毒 与 负面送敌力量！）
	var sae_st: Variant = eff.get("start_all_enemies_status", null)
	if sae_st is Dictionary:
		for es_k in (sae_st as Dictionary).keys():
			var es_v: float = float(int((sae_st as Dictionary)[es_k]))
			match str(es_k):
				"weak":
					sc += es_v * 9.0
				"vulnerable":
					sc += es_v * 9.5
				"doom":
					sc += es_v * 2.2
				"poison":
					sc += es_v * 2.8
				"strength":
					sc -= es_v * 14.0 # 贤者之石/硫磺给敌人开局加力量，必须精确扣减风险成本！

	# 4.3 格挡/保留甲/翻倍甲/续航/进攻触发器
	sc += float(int(eff.get("pickup_start_strength", 0)) + int(eff.get("start_strength", 0))) * 14.0
	sc += float(int(eff.get("pickup_start_dexterity", 0)) + int(eff.get("start_dexterity", 0))) * 14.0
	sc += float(int(eff.get("elite_start_strength", 0))) * 8.5
	sc += float(int(eff.get("start_block", 0))) * 1.4
	sc += float(int(eff.get("retain_block_cap", 0))) * 1.35
	if bool(eff.get("first_block_double", false)):
		sc += 18.0
	if int(eff.get("periodic_block_double_cd", 0)) > 0:
		sc += 20.0
	sc += float(int(eff.get("turn_end_block_if_zero", 0))) * 2.4
	if eff.get("turn_start_block_on_turn", null) is Dictionary:
		sc += float(int((eff["turn_start_block_on_turn"] as Dictionary).get("block", 0))) * 1.15
	sc += float(int(eff.get("on_play_attack_block", 0))) * 12.0
	sc += float(int(eff.get("on_shuffle_block", 0))) * 2.0
	sc += float(int(eff.get("first_power_block", 0))) * 1.6
	sc += float(int(eff.get("turn_end_block_if_no_attack", 0))) * 2.0
	sc += float(int(eff.get("post_combat_heal", 0))) * 4.2
	sc += float(int(eff.get("start_heal", 0))) * 3.8
	sc += float(int(eff.get("boss_start_heal", 0))) * 0.95
	if eff.get("post_combat_low_hp_heal", null) is Dictionary:
		sc += float(int((eff["post_combat_low_hp_heal"] as Dictionary).get("heal", 0))) * 2.1
	sc += float(int(eff.get("rest_extra_heal", 0))) * (0.95 if role_id != "classic_ironclad" else 0.55)
	if bool(eff.get("first_turn_hp_loss_heal", false)):
		sc += 16.0
	sc += float(int(eff.get("shop_enter_heal", 0))) * 1.2
	sc += float(int(eff.get("on_card_added_heal_every_5", 0))) * 0.55
	sc += float(int(eff.get("rest_enter_heal_per_5_cards", 0))) * 3.2
	sc += float(int(eff.get("post_combat_max_hp", 0))) * (12.0 if act_num <= 2 else 5.0)
	sc += float(int(eff.get("on_card_added_max_hp", 0)) + int(eff.get("on_gold_gained_max_hp", 0))) * 9.0
	sc += float(int(eff.get("elite_enemy_hp_reduce_pct", 0))) * 0.9

	var ena_st: Variant = eff.get("every_n_attacks_same_turn", null)
	if ena_st is Dictionary:
		var ena_d: Dictionary = ena_st as Dictionary
		if int(ena_d.get("strength", 0)) > 0 or int(ena_d.get("dexterity", 0)) > 0:
			sc += 22.0 # 手里剑/苦无/螺旋飞镖：A10 顶级攻防成长神器！
		elif int(ena_d.get("block", 0)) > 0:
			sc += 15.0 # 折扇
		else:
			sc += 12.0
	sc += float(eff.get("weak_extra_pct", 0.0)) * 110.0
	sc += float(eff.get("vulnerable_extra_pct", 0.0)) * 85.0
	sc += float(int(eff.get("strike_bonus_damage", 0))) * 2.8
	sc += float(int(eff.get("zero_cost_bonus_damage", 0))) * 3.5
	sc += float(int(eff.get("start_all_enemies_damage", 0))) * 1.6
	sc += float(int(eff.get("turn_start_aoe_damage", 0))) * 4.5
	if int(eff.get("turn_start_aoe_damage_turn_scaled", 0)) > 0:
		sc += 14.0
	if eff.get("turn_end_aoe_damage_on_turn", null) is Dictionary:
		sc += 14.0
	sc += float(int(eff.get("start_forge", 0))) * 1.6
	if bool(eff.get("first_strength_double", false)):
		sc += 14.0
	if bool(eff.get("first_debuff_card_double", false)):
		sc += 15.0
	if eff.get("turn_start_status_on_turn", null) is Dictionary:
		sc += 16.0
	if eff.get("low_hp_strength", null) is Dictionary:
		sc += 14.0
	if eff.get("every_n_skills_same_turn", null) is Dictionary:
		sc += 14.0
	if int(eff.get("every_n_attacks_combat_double", 0)) > 0:
		sc += 15.0
	sc += float(int(eff.get("on_play_power_aoe_damage", 0))) * 1.6
	if eff.get("turn_end_random_dmg_if_block_gte", null) is Dictionary:
		sc += 13.0
	sc += float(int(eff.get("on_exhaust_aoe_damage", 0))) * 3.5
	if int(eff.get("rest_allow_strength", 0)) > 0:
		sc += 12.0 if act_num <= 2 else 5.0
	if int(eff.get("combat_gold_bonus", 0)) > 0:
		sc += float(int(eff.get("combat_gold_bonus", 0))) * (0.45 if act_num <= 2 else 0.10)
	if int(eff.get("combat_gold_pct", 0)) > 0:
		sc += float(int(eff.get("combat_gold_pct", 0))) * (0.35 if act_num <= 2 else 0.08)

	# 4.4 职业生态资源估值（球/星/奥斯提/毒/弃牌）
	sc += float(int(eff.get("orb_slots_bonus", 0))) * (12.0 if d_has_orb else 0.0)
	if not str(eff.get("start_orb", "")).is_empty():
		sc += 14.0 if d_has_orb else 7.0
	if bool(eff.get("turn_start_evoke_if_damaged_last_turn", false)) and d_has_orb:
		sc += 14.0
	if eff.get("every_n_orbs_aoe_damage", null) is Dictionary and d_has_orb:
		sc += 15.0
	sc += float(int(eff.get("start_stars", 0))) * (4.5 if d_has_star else 0.5)
	sc += float(int(eff.get("turn_end_gain_stars", 0))) * (10.0 if d_has_star else 1.0)
	sc += float(int(eff.get("start_summon_osty", 0))) * (3.8 if d_has_osty else 1.5)
	sc += float(int(eff.get("on_osty_attack_block", 0))) * (8.0 if d_has_osty else 0.0)
	if rid in ["data_disk", "gold_plated_cables"] and not d_has_orb:
		sc -= 14.0
	if rid == "snecko_skull" and d_poison_cnt < 2:
		sc -= 12.0
	if rid in ["tough_bandages", "ting_sha", "tingsha"] and d_discard_cnt < 2:
		sc -= 12.0

	# 4.5 金币、血量与负面副作用精确扣分（金币按幕数合理封顶，防止 Act 3 拿 888 金花不完压死 +1 能量神器！）
	var p_gold_v: int = int(eff.get("pickup_gold", 0))
	if p_gold_v > 0:
		var gold_cap: float = 40.0 if act_num <= 2 else 18.0
		var gold_rate: float = 0.075 if act_num <= 2 else 0.04
		sc += minf(gold_cap, float(p_gold_v) * gold_rate)
	elif p_gold_v <= -9000:
		sc -= 5.0
	var p_mhp: int = int(eff.get("pickup_max_hp", 0))
	if p_mhp > 0:
		sc += float(p_mhp) * 1.35
	elif p_mhp < 0:
		sc += float(p_mhp) * 1.8
	var p_heal: int = int(eff.get("pickup_heal", 0))
	if p_heal > 0:
		sc += float(p_heal) * (0.45 if hp_ratio < 0.72 else 0.15)
	elif p_heal < 0:
		sc -= float(absi(p_heal)) * (1.2 if hp_ratio >= 0.72 else 2.6)
	var p_curse: int = int(eff.get("pickup_curse_count", 0))
	if p_curse > 0:
		sc -= float(p_curse) * 11.0
	var p_dazed: int = int(eff.get("start_dazed_in_draw", 0))
	if p_dazed > 0:
		sc -= float(p_dazed) * 3.8
	var p_hploss: int = int(eff.get("start_hp_loss", 0))
	if p_hploss > 0:
		sc -= float(p_hploss) * 4.8
	var p_eth: int = int(eff.get("start_hand_random_ethereal", 0))
	if p_eth > 0:
		sc -= float(p_eth) * 3.5
	if bool(eff.get("flavor_only", false)):
		sc -= 16.0 # 纯装饰/无实效道具（如商人的地毯？？？），绝不浪费先古名额或金币！

	# 5. 特殊硬编码机制神装精准补分与负面陷阱避坑（严格杜绝与上方 effects 重复双计分！）
	match rid:
		"war_hammer":
			sc += 20.0
		"silken_tress":
			# 华美发束本身已有 auto_upgrade(all)+2升级稀有卡(=72分)；静默 Act 1 12基础牌极易被2张3费稀有砖头卡死前4战，直接压至36分彻底避坑；非静默继续猛吃！
			sc += -36.0 if (role_id == "classic_silent" and act_num == 1) else 12.0
		"snecko_eye":
			# 异蛇之眼（基础16 + 2抽46 - 混乱18 = 44分）：全五角色混池高费强卡极多，非静默加分至 58 分与能量装齐平，静默保留 44 分不强抢！
			sc += 0.0 if role_id == "classic_silent" else (16.0 if d_high_cost_cnt >= 3 else 10.0)
		"courier", "bag_of_preparation", "anchor", "horn_cleat", "preserved_insect", "incense_burner", "torii", "fossilized_helix", "lantern", "happy_flower", "white_beast_statue", "sacred_bark", "potion_belt", "snecko_skull", "tough_bandages", "ting_sha", "tingsha", "gambling_chip":
			sc += 16.0
		"sozu":
			# 添水 +1 能量但禁用后续药水掉落：有其他能量神装时优先选别的，无其他能量装时仍远胜普通装
			sc -= 12.0
		"ectoplasm":
			# 本项目灵体外质真实效果为「拾起清零当前金币，每回合+1能量」（不禁后续赚金币！），超值能量神装！
			sc += 6.0
		"velvet_choker":
			# 本项目天鹅绒颈圈真实效果为「永久每回合最大能量+1，开局洗1张晕眩」（无限牌限制！），顶级能量神装！
			sc += 10.0
		"cursed_pearl", "hefty_tablet", "sere_talon", "calling_bell":
			sc -= 6.0

	if bool(eff.get("extra_turn_if_zero_cards_once", false)):
		sc += 16.0
	if int(eff.get("shop_discount_pct", 0)) > 0:
		sc += float(int(eff.get("shop_discount_pct", 0))) * 0.55 if act_num <= 2 else 4.0

	return sc


static func evaluate_ancient_choices(
		options: Array[Dictionary],
		deck_ids: Array[String],
		card_db: CardDatabase,
		context: Dictionary = {}
	) -> Array[Dictionary]:
	## Phase 21.0：先古之民（涅奥 / 欧洛巴斯 / 佩尔 / 泰兹卡塔拉 / 诺努佩佩 / 坦克斯 / 瓦库 / 达尔夫）三选一 AI 推荐评估器
	var out: Array[Dictionary] = []
	if options.is_empty():
		return out
	var scores: Array[float] = []
	for opt in options:
		var rel: Variant = opt.get("relic", {})
		var rdict: Dictionary = rel as Dictionary if (rel is Dictionary) else {}
		scores.append(score_relic(rdict, deck_ids, card_db, context))

	var best_i: int = 0
	for i in range(1, scores.size()):
		if scores[i] > scores[best_i]:
			best_i = i
	# 严格“AI 只会选唯一 1 项才打标”：仅唯一最高分选项挂 ★ AI强推，其余全部零标记！
	for i in range(scores.size()):
		var tier_v: int = TIER_STRONG if i == best_i else TIER_NONE
		out.append({"tier": tier_v, "score": scores[i]})
	return out


static func find_worst_card_to_remove(deck_ids: Array[String]) -> int:
	## 商店/事件统一删牌优先级（UI 与云端压测 100% 共用）：
	## 1. 诅咒牌与永久伤口/状态污染牌；2. 各职业基础打击；3. 各职业基础防御。
	for i0 in range(deck_ids.size()):
		var cid0: String = CardSynergyService.strip_upgrade_suffix(deck_ids[i0])
		if cid0 in ["wound", "burn", "dazed", "void", "slimed", "decay", "curse_injury", "curse_regret", "curse_pain", "curse_doubt", "curse_shame", "curse_clumsy", "curse_writhe", "curse_parasite", "curse_decay", "injury", "regret", "pain", "doubt", "shame", "clumsy", "writhe", "parasite"]:
			return i0
	for i in range(deck_ids.size()):
		var cid: String = CardSynergyService.strip_upgrade_suffix(deck_ids[i])
		if cid.begins_with("strike") or cid == "m2_strike" or cid == "m2_sb_strike":
			return i
	for i2 in range(deck_ids.size()):
		var cid2: String = CardSynergyService.strip_upgrade_suffix(deck_ids[i2])
		if cid2.begins_with("defend") or cid2 == "m2_defend" or cid2 == "m2_sb_defend":
			return i2
	return -1


static func recommend_rest_action(
		hp: int,
		max_hp: int,
		floor_num: int,
		owned_relics: Array,
		can_smith: bool = true
	) -> Dictionary:
	## 营火休息处 AI 唯一推荐行动（UI 与云端压测 100% 同源）：返回 {"action": "rest"|"smith", "reason": String}
	var mhp: int = maxi(1, max_hp)
	var has_post_heal: bool = RelicEffectEngine.get_run_relic_int(owned_relics, "post_combat_heal") >= 5
	var heal_th: float = (0.84 if floor_num >= 12 else 0.68) if has_post_heal else (0.90 if floor_num >= 12 else 0.78)
	var hp_ratio: float = float(hp) / float(mhp)
	if (hp_ratio < heal_th and hp < mhp) or not can_smith:
		return {"action": "rest", "reason": "当前血线偏低，AI 推荐休息回复保障安全进 Boss"}
	return {"action": "smith", "reason": "血线健康，AI 推荐锻造升级核心牌提升战力"}


static func compute_shop_ai_plan(
		gold: int,
		deck_ids: Array[String],
		card_stock: Array,
		card_advice: Array[Dictionary],
		relic_stock: Array,
		potion_stock: Array,
		owned_relics: Array,
		owned_potions_count: int,
		remove_used: bool,
		remove_cost: int,
		card_db: CardDatabase,
		context: Dictionary = {}
	) -> Dictionary:
	## 商店全局 AI 唯一消费计划（100% 复刻压测消费顺序与实时金币预算）：
	## 只给当前状态下 AI 真正会买/会删的项目打标，不会买/买不起的绝不打标！
	var sim_gold: int = maxi(0, gold)
	var sim_pots: int = maxi(0, owned_potions_count)
	var sim_deck_sz: int = deck_ids.size()
	var max_ps: int = PotionDatabase.calc_max_potion_slots(owned_relics)
	var has_sozu: bool = PotionDatabase.has_sozu(owned_relics)

	var buy_potion_indices: Array[int] = []
	var buy_card_tiers: Dictionary = {}
	var buy_relic_indices: Array[int] = []
	var should_remove_card: bool = false
	var remove_deck_idx: int = find_worst_card_to_remove(deck_ids)

	# 1. 优先配齐至少 2 瓶低价高性价比顶级救命/Boss 药水
	if not has_sozu and sim_pots < mini(2, max_ps):
		for pi in range(potion_stock.size()):
			if sim_pots >= mini(2, max_ps):
				break
			var p_item: Dictionary = potion_stock[pi]
			if bool(p_item.get("sold", false)):
				continue
			var p_price: int = int(p_item.get("price", 50))
			var pot: Dictionary = p_item.get("potion", {})
			var pid: String = str(pot.get("id", ""))
			if sim_gold >= p_price and TOP_SHOP_POTION_IDS.has(pid):
				sim_gold -= p_price
				sim_pots += 1
				buy_potion_indices.append(pi)

	# 2. 若可移除垃圾/基础牌且剩余金币足够，优先删牌精简牌组
	if not remove_used and remove_deck_idx >= 0 and deck_ids.size() > 1 and sim_gold >= remove_cost:
		should_remove_card = true
		sim_gold -= remove_cost
		sim_deck_sz -= 1

	# 3. 购买 S 级强推卡（tier == TIER_STRONG，按得分从高到低，最多买 2 张）
	var s_cands: Array[int] = []
	for si in range(mini(card_stock.size(), card_advice.size())):
		if bool((card_stock[si] as Dictionary).get("sold", false)):
			continue
		if int(card_advice[si].get("tier", 0)) >= TIER_STRONG:
			s_cands.append(si)
	s_cands.sort_custom(func(a: int, b: int) -> bool:
		return float(card_advice[a].get("score", 0.0)) > float(card_advice[b].get("score", 0.0))
	)
	var bought_s_cnt: int = 0
	for si_pick in s_cands:
		if bought_s_cnt >= 2:
			break
		var cp: int = int((card_stock[si_pick] as Dictionary).get("price", 999))
		if sim_gold >= cp:
			sim_gold -= cp
			sim_deck_sz += 1
			bought_s_cnt += 1
			buy_card_tiers[si_pick] = TIER_STRONG

	# 4. 余钱补齐第 3 槽顶级药水
	if not has_sozu and sim_pots < max_ps:
		for pi2 in range(potion_stock.size()):
			if sim_pots >= max_ps:
				break
			if buy_potion_indices.has(pi2):
				continue
			var p_item2: Dictionary = potion_stock[pi2]
			if bool(p_item2.get("sold", false)):
				continue
			var p_price2: int = int(p_item2.get("price", 50))
			var pot2: Dictionary = p_item2.get("potion", {})
			var pid2: String = str(pot2.get("id", ""))
			if sim_gold >= p_price2 and TOP_SHOP_POTION_IDS.has(pid2):
				sim_gold -= p_price2
				sim_pots += 1
				buy_potion_indices.append(pi2)

	# 5. 余钱购买最高分且评分 > 30 的顶级遗物（至多 1 件）
	var best_rel_idx: int = -1
	var best_rel_sc: float = 30.0
	var best_rel_price: int = 0
	for ri in range(relic_stock.size()):
		var r_item: Dictionary = relic_stock[ri]
		if bool(r_item.get("sold", false)):
			continue
		var r_price: int = int(r_item.get("price", 180))
		if sim_gold < r_price:
			continue
		var rel_d: Dictionary = r_item.get("relic", {})
		var r_sc: float = score_relic(rel_d, deck_ids, card_db, context)
		if r_sc > best_rel_sc:
			best_rel_sc = r_sc
			best_rel_idx = ri
			best_rel_price = r_price
	if best_rel_idx >= 0:
		sim_gold -= best_rel_price
		buy_relic_indices.append(best_rel_idx)

	# 6. 若牌组仍精简（< 20 张）且有余钱，允许补 1 张最高分一般推荐卡（TIER_MEDIUM）
	if sim_deck_sz < 20 and sim_gold >= 50:
		var best_m_idx: int = -1
		var best_m_sc: float = -999.0
		for mi in range(mini(card_stock.size(), card_advice.size())):
			if bool((card_stock[mi] as Dictionary).get("sold", false)) or buy_card_tiers.has(mi):
				continue
			var m_price: int = int((card_stock[mi] as Dictionary).get("price", 999))
			if int(card_advice[mi].get("tier", 0)) >= TIER_MEDIUM and sim_gold >= m_price and float(card_advice[mi].get("score", 0.0)) > best_m_sc:
				best_m_sc = float(card_advice[mi].get("score", 0.0))
				best_m_idx = mi
		if best_m_idx >= 0:
			buy_card_tiers[best_m_idx] = TIER_MEDIUM

	return {
		"buy_card_tiers": buy_card_tiers,
		"buy_potion_indices": buy_potion_indices,
		"buy_relic_indices": buy_relic_indices,
		"should_remove_card": should_remove_card,
		"remove_deck_idx": remove_deck_idx
	}


static func compute_ai_recommended_map_path(
		graph: Dictionary,
		last_cleared_id: int,
		hp: int,
		max_hp: int,
		gold: int,
		deck_ids: Array[String],
		owned_relics: Array = [],
		_difficulty_level: int = 5
	) -> Array[int]:
	## A10 级爬塔分支地图 DAG 动态规划路线推荐器（< 1ms，100% 确定性全局最优）：
	## 结合当前血线、战后回血遗物、金币、剩余层数，在整张图中动态规划从当前位置直达关底 Boss 的最优路线！
	var raw_nodes: Variant = graph.get("nodes", [])
	if not (raw_nodes is Array) or (raw_nodes as Array).is_empty():
		return []
	var nodes_by_id: Dictionary = {}
	for rn in (raw_nodes as Array):
		if rn is Dictionary:
			nodes_by_id[int((rn as Dictionary).get("id", -1))] = rn
	var avail_starts: Array[int] = RunMapService.get_available_next_node_ids(graph, last_cleared_id)
	if avail_starts.is_empty():
		return []

	var cur_floor: int = -1
	if last_cleared_id >= 0 and nodes_by_id.has(last_cleared_id):
		cur_floor = int((nodes_by_id[last_cleared_id] as Dictionary).get("floor", -1))

	var hp_ratio: float = clampf(float(hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	var has_post_heal: bool = RelicEffectEngine.get_run_relic_int(owned_relics, "post_combat_heal") >= 5
	var deck_sz: int = deck_ids.size()

	# 记忆化状态：(node_id, elites_clamped_3, shops_clamped_2) -> {"score": float, "next_id": int}
	var memo: Dictionary = {}
	var best_start: int = avail_starts[0]
	var best_total: float = -999999.0
	for sid in avail_starts:
		var res_s: Dictionary = _dp_eval_map_node(sid, 0, 0, nodes_by_id, cur_floor, hp_ratio, has_post_heal, gold, deck_sz, memo)
		var sc_s: float = float(res_s.get("score", -999999.0))
		if sc_s > best_total:
			best_total = sc_s
			best_start = sid

	# 回溯还原完整节点序列
	var path: Array[int] = []
	if last_cleared_id >= 0 and nodes_by_id.has(last_cleared_id):
		path.append(last_cleared_id)
	var cur_id: int = best_start
	var e_cnt: int = 0
	var s_cnt: int = 0
	var guard: int = 0
	while cur_id >= 0 and nodes_by_id.has(cur_id) and guard < 32:
		guard += 1
		path.append(cur_id)
		var nd: Dictionary = nodes_by_id[cur_id]
		var key: String = "%d|%d|%d" % [cur_id, e_cnt, s_cnt]
		var entry: Dictionary = memo.get(key, {})
		var nxt_id: int = int(entry.get("next_id", -1))
		if str(nd.get("tier", "")) == "elite":
			e_cnt = mini(3, e_cnt + 1)
		elif str(nd.get("kind", "")) == "shop":
			s_cnt = mini(2, s_cnt + 1)
		cur_id = nxt_id
	return path


static func _dp_eval_map_node(
		nid: int,
		elites_so_far: int,
		shops_so_far: int,
		nodes_by_id: Dictionary,
		cur_floor: int,
		hp_ratio: float,
		has_post_heal: bool,
		gold: int,
		deck_sz: int,
		memo: Dictionary
	) -> Dictionary:
	var key: String = "%d|%d|%d" % [nid, elites_so_far, shops_so_far]
	if memo.has(key):
		return memo[key]
	if not nodes_by_id.has(nid):
		return {"score": -99999.0, "next_id": -1}
	var nd: Dictionary = nodes_by_id[nid]
	var kind: String = str(nd.get("kind", "combat"))
	var tier: String = str(nd.get("tier", "normal"))
	var fl: int = int(nd.get("floor", 0))
	var dist: int = maxi(1, fl - cur_floor)

	var node_val: float = 0.0
	var next_elites: int = elites_so_far
	var next_shops: int = shops_so_far

	if tier == "boss":
		node_val = 0.0
	elif kind == "rest":
		if hp_ratio < 0.52:
			node_val = 36.0 + (12.0 if dist <= 3 else 0.0)
		elif hp_ratio < 0.78:
			node_val = 23.0 + (4.0 if dist <= 3 else 0.0)
		else:
			node_val = 19.5
	elif tier == "elite":
		next_elites = mini(3, elites_so_far + 1)
		if dist <= 3 and hp_ratio < 0.50:
			node_val = -38.0
		elif dist <= 3 and hp_ratio < 0.64 and not has_post_heal:
			node_val = -10.0
		elif elites_so_far == 0:
			node_val = 26.5
		elif elites_so_far == 1:
			node_val = 21.0
		elif elites_so_far == 2:
			node_val = 7.5
		else:
			node_val = -6.0
	elif kind == "shop":
		next_shops = mini(2, shops_so_far + 1)
		if dist <= 3 and gold < 65:
			node_val = 5.0
		elif shops_so_far == 0:
			node_val = 22.0 + (5.0 if (dist <= 4 and gold >= 150) else 0.0)
		elif shops_so_far == 1:
			node_val = 15.0
		else:
			node_val = 5.0
	elif kind == "event":
		node_val = 17.0
	elif kind == "treasure":
		node_val = 18.0
	else:
		# 普通战斗：前期（floor <= 4）拿基础过渡卡收益高，中后期稳健
		node_val = 13.5 if (fl <= 4 or deck_sz <= 14) else 9.5

	var next_ids_raw: Variant = nd.get("next_ids", [])
	var best_child_sc: float = 0.0
	var best_child_id: int = -1
	if next_ids_raw is Array and not (next_ids_raw as Array).is_empty():
		best_child_sc = -999999.0
		for raw_nx in (next_ids_raw as Array):
			var nx_i: int = int(raw_nx)
			if not nodes_by_id.has(nx_i):
				continue
			var ch: Dictionary = _dp_eval_map_node(nx_i, next_elites, next_shops, nodes_by_id, cur_floor, hp_ratio, has_post_heal, gold, deck_sz, memo)
			var c_sc: float = float(ch.get("score", -999999.0))
			if c_sc > best_child_sc:
				best_child_sc = c_sc
				best_child_id = nx_i

	var res: Dictionary = {"score": node_val + best_child_sc, "next_id": best_child_id}
	memo[key] = res
	return res


static func _compute_offline_synergy_bonuses(synergy_svc: CardSynergyService, deck_ids: Array[String], cand_ids: Array[String]) -> Dictionary:
	## 直接利用 160,000 场真战斗建模的 N×N 净协同矩阵 + 实测单卡胜率基准计算每张候选牌的离线协同/胜率加权
	var out: Dictionary = {}
	if synergy_svc == null or not synergy_svc.is_loaded():
		return out
	var core_deck: Array[String] = []
	for raw_id in deck_ids:
		var cid: String = CardSynergyService.strip_upgrade_suffix(raw_id)
		if not CardSynergyService.is_basic_excluded_card(cid):
			core_deck.append(cid)

	for cand in cand_ids:
		var bc: String = CardSynergyService.strip_upgrade_suffix(cand)
		var bonus: float = 0.0
		# 1. 离线实测单卡真实胜率偏置（高于均值 0.45 越多，证明该牌跨局稳定性越强）
		var entry: Dictionary = synergy_svc.get_card_entry(bc)
		if not entry.is_empty():
			var wr: float = float(entry.get("win_rate", 0.45))
			bonus += clampf((wr - 0.45) * 14.0, -2.5, 4.2)
		# 2. 与当前牌组核心非基础牌的去 Hub 净协同均值 + Top-2 强共鸣
		if not core_deck.is_empty() and synergy_svc.has_dense_matrix():
			var pair_vals: Array[float] = []
			var sum_p: float = 0.0
			for d_cid in core_deck:
				var sv: float = synergy_svc.get_pair_synergy(bc, d_cid)
				pair_vals.append(sv)
				sum_p += sv
			pair_vals.sort()
			pair_vals.reverse()
			var avg_p: float = sum_p / float(pair_vals.size())
			var top2_p: float = pair_vals[0] if pair_vals.size() == 1 else (pair_vals[0] + pair_vals[1]) * 0.5
			var net_syn: float = avg_p * 0.55 + top2_p * 0.45
			bonus += clampf(net_syn * 2.4, -1.5, 4.5)
		out[cand] = bonus
	return out


static func _resolve_static_hits(raw: Variant) -> float:
	if raw is int or raw is float:
		return maxf(1.0, float(raw))
	if raw is Dictionary:
		var src: String = str((raw as Dictionary).get("source", ""))
		if src == "last_exhausted_count":
			return 3.2
		return 2.5
	return 1.0


static func _resolve_static_amount(raw: Variant) -> float:
	if raw is int or raw is float:
		return float(raw)
	if raw is Dictionary:
		var d: Dictionary = raw as Dictionary
		var src: String = str(d.get("source", ""))
		if d.has("base"):
			var base_v: float = float(d.get("base", 0.0))
			var mult_v: float = float(d.get("mult", 1.0))
			if src in ["osty_max_hp", "osty_hp"]:
				return base_v + mult_v * 6.0
			return base_v + mult_v * 1.8
		# 绝不可默认 base=6, mult=2 返回 9.0！（彻底修复《冰寒》算成生9冰球、《编译冲击》算成抽9张牌的天文数字 Bug！）
		match src:
			"alive_enemy_count":
				return 1.6
			"unique_orb_types":
				return 1.5
			"x_paid", "x_star_paid":
				return 2.2
			"hand_skills", "hand_attacks", "attacks_played", "skills_played":
				return 2.0
			"cards_exhausted", "cards_discarded", "last_exhausted_count":
				return 2.2
			"player_block":
				return 10.0
			"enemy_doom", "enemy_poison":
				return 6.0
			_:
				return 1.8
	return 0.0
