#!/usr/bin/env python3
"""
单角色套牌 · 五维真人体感可玩性评估聚合器（Human-Feel Playability Evaluator v4.0）

六大同行评审顶刊与游戏设计权威文献支撑：
  1. [维度1·透镜认知优雅度 S1 & G_cog]
     John Sweller (1988, Cognitive Science) Cognitive Load Theory
     + Mark Rosewater (2014) New World Order & Lenticular Design（双凸透镜比 = 涌现思考深度 / 表面字数动作复杂度）
  2. [维度2·悬念、惊喜与RPE多巴胺 S2]
     Jeffrey Ely, Alexander Frankel & Emir Kamenica (2015, Journal of Political Economy) "Suspense and Surprise"
     + Wolfram Schultz, Peter Dayan & P. Read Montague (1997, Science) "A Neural Substrate of Prediction and Reward" (RPE)
  3. [维度3·临场战术思考熵与反自动驾驶 S3]
     Cameron Browne et al. (2010, IEEE TCIAIG, LUDI)
     + Tobias Mahlmann, Julian Togelius & Georgios N. Yannakakis (2012, IEEE CEC)（束搜索反直觉顿悟率、牌序敏感价差、跨战MVP变招率）
  4. [维度4·超预期化学反应与缺核拼凑弹性 S4]
     Lloyd Shapley (1953) 超加性组合交互值 I(A,B) + 同费白板反事实消融 Δ_chem
     + Core-Deprivation Improvisation（禁掉 Top-3 核心牌后用次好/第三好组件拼凑过关的推进层数保留率）
  5. [维度5·持续演进反固化与勉强过关心流张力 S5 & 严苛 G_flow]
     Pierre-Yves Oudeyer, Frdric Kaplan & Verena Hafner (2007, IEEE TEVC) Intrinsic Motivation & Learning Progress（Act1->终局跨幕演进防过早固化）
     + Jesper Juul (2013, MIT Press) The Art of Failure & Nicole Lazzaro (2004) Fiero（严苛对齐 STS2 10%~32% 老手通关带、新手乱打 <=4% 红线、精英/Boss 残血勉强过关率）

铁律：
  - 100% 透明闭合数学公式，零黑箱神经网络外推，零 mechanic_tags 依赖；
  - 总分采用 72% 五维均值 + 28% 木桶最短板，再乘独立双门控 G_cog × G_flow；
  - 自动执行 7 道标尺防作弊证伪验真题（T1~T7）PASS/FAIL 门禁。
"""
import argparse
import glob
import json
import math
import os
from collections import defaultdict

SCENARIO_NAMES_CN = {
    "ironclad": "STS2·铁甲战士 (81牌)",
    "silent": "STS2·静默猎手 (80牌)",
    "defect": "STS2·故障机器人 (80牌)",
    "regent": "STS2·储君 (80牌)",
    "necrobinder": "STS2·亡灵契约师 (80牌)",
    "sts1_watcher": "STS1·观者 Watcher (经典套牌)",
    "mod_hermit": "知名Mod·Downfall 隐士 Hermit",
    "mod_marisa": "知名Mod·东方 雾雨魔理沙 Marisa",
    "mod_slime_complex": "复杂臃肿Mod样本·史莱姆守护者",
    "mode2": "标准模式二·首角色子池 (50牌)",
    "mode2_chrono": "模式二·时隙学徒·溯光 (50牌)",
    "mode2_resonance": "模式二·狂音织者·裂音 (50牌)",
    "mode2_trickster": "模式二·诡影魔术师·幻戏 (50牌)",
    "mode2_alchemy": "模式二·墨械炼金师·墨枢 (50牌)",
    "m2_role_01": "模式二·时隙学徒·溯光 (50牌)",
    "m2_role_02": "模式二·狂音织者·裂音 (50牌)",
    "m2_role_03": "模式二·诡影魔术师·幻戏 (50牌)",
    "m2_role_04": "模式二·墨械炼金师·墨枢 (50牌)",
    "sanity_s1_tag_collapse": "验真T1·铁甲全刷同一假标签",
    "sanity_s2_frankencard": "验真T2·铁甲白蓝缝合膨胀",
    "sanity_s3_vanilla_70": "验真T3a·铁甲30%白板化",
    "sanity_s3_vanilla_40": "验真T3b·铁甲60%白板化",
    "sanity_s3_vanilla_0": "验真T3c·铁甲100%全白板",
    "sanity_s4_godmode_x16": "验真T4·铁甲全数值×1.6平推",
    "sanity_s6_autopilot": "验真T6·死公式交换律自动驾驶",
    "sanity_s7_parasitic": "验真T7·单核寄生锁死套牌",
}


def clamp(v: float, lo: float = 0.0, hi: float = 100.0) -> float:
    return max(lo, min(hi, v))


def band_score(val: float, lo: float, hi: float, falloff_lo: float, falloff_hi: float) -> float:
    """有界倒 U 型黄金区间分：落在 [lo, hi] 得 100，低于 lo 或高于 hi 均平滑扣分，绝不因超标加分。"""
    if lo <= val <= hi:
        return 100.0
    if val < lo:
        return clamp(100.0 * (1.0 - (lo - val) / max(1e-6, falloff_lo)))
    return clamp(100.0 * (1.0 - (val - hi) / max(1e-6, falloff_hi)))


def sat_score(val: float, zero_pt: float, sat_pt: float) -> float:
    """平滑饱和正向分：<= zero_pt 得 0，>= sat_pt 饱和得 100。"""
    if val <= zero_pt:
        return 0.0
    if val >= sat_pt:
        return 100.0
    x = (val - zero_pt) / max(1e-6, sat_pt - zero_pt)
    return clamp(100.0 * math.sqrt(x))


def calc_phys_neff(vectors: list) -> float:
    """基于 8 维纯物理产出向量计算有效流派多样性 N_eff（零 tags！使用主轴分布香农熵）。"""
    if len(vectors) < 3:
        return 1.0
    dom_counts = defaultdict(int)
    for v in vectors:
        if not v or len(v) < 8:
            continue
        idxs = sorted(range(8), key=lambda i: v[i], reverse=True)
        sig = f"{idxs[0]}_{idxs[1]}"
        dom_counts[sig] += 1
    tot = sum(dom_counts.values())
    if tot <= 0:
        return 1.0
    ent = 0.0
    for c in dom_counts.values():
        p = c / tot
        if p > 0:
            ent -= p * math.log(p)
    return math.exp(ent)


def calc_deck_jaccard_diversity(deck_sets: list) -> float:
    """计算成型卡组两两之间的平均 Jaccard 距离 (1 - |A∩B|/|A∪B|)，衡量条条大路通罗马的构筑分化度。"""
    n = len(deck_sets)
    if n < 3:
        return 0.0
    sample = deck_sets[:48]
    m = len(sample)
    tot_d = 0.0
    pairs = 0
    for i in range(m):
        sa = set(sample[i])
        if not sa:
            continue
        for j in range(i + 1, m):
            sb = set(sample[j])
            u = len(sa | sb)
            if u > 0:
                tot_d += 1.0 - (len(sa & sb) / u)
                pairs += 1
    return (tot_d / pairs) if pairs > 0 else 0.0


def merge_shards(shards_glob: str):
    paths = sorted(glob.glob(shards_glob))
    if not paths:
        raise SystemExit(f"未找到评估分片文件: {shards_glob}")

    agg = {}
    mode = "benchmark"
    for p in paths:
        with open(p, "r", encoding="utf-8") as f:
            data = json.load(f)
        mode = data.get("mode", mode)
        for skey, sc in data.get("scenarios", {}).items():
            if skey not in agg:
                agg[skey] = {
                    "key": skey,
                    "base_pool": sc.get("base_pool", skey),
                    "mutation": sc.get("mutation", "none"),
                    "runs": 0,
                    "pillar1_static": sc.get("pillar1_static", {}),
                    "modal_choices_sum": 0,
                    "expert_turns_tot": 0,
                    "expert_clears": 0,
                    "novice_clears": 0,
                    "random_clears": 0,
                    "expert_act1_clears": 0,
                    "novice_act1_clears": 0,
                    "expert_floors_sum": 0.0,
                    "novice_floors_sum": 0.0,
                    "random_floors_sum": 0.0,
                    "expert_norm_turns_sum": 0.0,
                    "expert_norm_fights": 0,
                    "novice_norm_turns_sum": 0.0,
                    "novice_norm_fights": 0,
                    "novice_clunk_turns": 0,
                    "novice_turns_tot": 0,
                    "clutch_opps": 0,
                    "clutch_saves": 0,
                    "boss_win_hp_sum": 0.0,
                    "boss_wins": 0,
                    "act1_peak_sum": 0.0,
                    "act1_peak_n": 0,
                    "act3_peak_sum": 0.0,
                    "act3_peak_n": 0,
                    # v4.0 新增真人体感统计项
                    "suspense_sum": 0.0,
                    "comeback_sum": 0.0,
                    "danger_turns": 0,
                    "rpe_burst_turns": 0,
                    "expert_fights_tot": 0,
                    "decision_turns": 0,
                    "nontrivial_turns": 0,
                    "order_spread_sum": 0.0,
                    "mvp_div_sum": 0.0,
                    "mvp_div_runs": 0,
                    "act_deck_evol_sum": 0.0,
                    "act_phys_evol_sum": 0.0,
                    "act_evol_runs": 0,
                    "barely_survived_fights": 0,
                    "key_fights_won": 0,
                    "deprived_floors_sum": 0.0,
                    "paired_full_floors_sum": 0.0,
                    "banned_top3_votes": defaultdict(int),
                    # 因果反事实消融与物理流派
                    "chem_delta_sum": 0.0,
                    "chem_pos_cards": 0,
                    "chem_tested_cards": 0,
                    "pair_inter_sum": 0.0,
                    "pair_synergy_hits": 0,
                    "pair_tested": 0,
                    "phys_vectors": [],
                    "advanced_deck_sets": [],
                    "highlight_counts": defaultdict(int),
                    "highlight_runs": 0,
                }
            a = agg[skey]
            a["runs"] += int(sc.get("runs", 0))
            for k in [
                "modal_choices_sum", "expert_turns_tot",
                "expert_clears", "novice_clears", "random_clears",
                "expert_act1_clears", "novice_act1_clears",
                "expert_norm_fights", "novice_norm_fights",
                "novice_clunk_turns", "novice_turns_tot",
                "clutch_opps", "clutch_saves", "boss_wins",
                "act1_peak_n", "act3_peak_n",
                "danger_turns", "rpe_burst_turns", "expert_fights_tot",
                "decision_turns", "nontrivial_turns", "mvp_div_runs",
                "act_evol_runs", "barely_survived_fights", "key_fights_won",
                "chem_pos_cards", "chem_tested_cards",
                "pair_synergy_hits", "pair_tested", "highlight_runs",
            ]:
                a[k] += int(sc.get(k, 0))
            for k in [
                "expert_floors_sum", "novice_floors_sum", "random_floors_sum",
                "expert_norm_turns_sum", "novice_norm_turns_sum",
                "boss_win_hp_sum", "act1_peak_sum", "act3_peak_sum",
                "suspense_sum", "comeback_sum", "order_spread_sum",
                "mvp_div_sum", "act_deck_evol_sum", "act_phys_evol_sum",
                "deprived_floors_sum", "paired_full_floors_sum",
                "chem_delta_sum", "pair_inter_sum",
            ]:
                a[k] += float(sc.get(k, 0.0))
            a["phys_vectors"].extend(sc.get("phys_vectors", []))
            a["advanced_deck_sets"].extend(sc.get("advanced_deck_sets", []))
            for cid, cnt in sc.get("highlight_counts", {}).items():
                a["highlight_counts"][cid] += int(cnt)
            for b_cid in sc.get("banned_top3", []):
                a["banned_top3_votes"][str(b_cid)] += 1

    return agg, len(paths), mode


def score_scenario(a: dict) -> dict:
    runs = max(1, a["runs"])
    p1 = a["pillar1_static"]

    # 基础通关与进度率
    exp_clear_pct = a["expert_clears"] * 100.0 / runs
    nov_clear_pct = a["novice_clears"] * 100.0 / runs
    rnd_clear_pct = a["random_clears"] * 100.0 / runs
    exp_act1_pct = a["expert_act1_clears"] * 100.0 / runs
    nov_act1_pct = a["novice_act1_clears"] * 100.0 / runs
    exp_floors = a["expert_floors_sum"] / runs
    nov_floors = a["novice_floors_sum"] / runs
    rnd_floors = a["random_floors_sum"] / runs

    skill_floor_gap = (exp_floors - nov_floors) * 100.0 / 36.0
    skill_clear_gap = exp_clear_pct - nov_clear_pct
    skill_gap_composite = 0.60 * skill_floor_gap + 0.40 * skill_clear_gap

    nontrivial_pct = a["nontrivial_turns"] * 100.0 / max(1, a["decision_turns"])
    order_spread_mean = a["order_spread_sum"] / max(1, a["decision_turns"])
    mvp_div_pct = (a["mvp_div_sum"] * 100.0 / max(1, a["mvp_div_runs"])) if a["mvp_div_runs"] > 0 else 0.0

    # ===== 维度 1：透镜认知优雅度（Sweller 1988 CLT + Rosewater 2014 NWO & Lenticular Design）=====
    common_nwo_ok = float(p1.get("common_nwo_ok_pct", 0.0))
    bloat3_pct = float(p1.get("bloat3_pct", 0.0))
    simple1_pct = float(p1.get("simple1_pct", 0.0))
    modal_card_pct = float(p1.get("modal_card_pct", 0.0))
    modal_per_turn = a["modal_choices_sum"] / max(1, a["expert_turns_tot"])
    common_cards = int(p1.get("common_cards", 20))
    avg_actions = float(p1.get("avg_actions", 1.6))
    avg_chars = float(p1.get("avg_chars", 22.0))
    concept_count = int(p1.get("concept_count", 15))

    sc_nwo = sat_score(common_nwo_ok, 45.0, 88.0)
    sc_bloat = clamp(100.0 - max(0.0, bloat3_pct - 12.0) * 3.5)
    sc_modal = clamp(100.0 - max(0.0, modal_per_turn - 0.35) * 115.0)
    sc_simple1 = band_score(simple1_pct, 24.0, 56.0, 18.0, 42.0)
    sc_vocab = band_score(float(concept_count), 10.0, 44.0, 9.0, 28.0)
    sc_read = clamp(100.0 - max(0.0, avg_chars - 26.0) * 6.0)
    # Rosewater 双凸透镜优雅比：涌现思考深度 / 表面卡面复杂度（惩罚字多无深度的缝合怪，也惩罚字少无脑的纯白板）
    surface_load = max(0.85, avg_actions * (avg_chars / 18.0))
    lenticular_ratio = (0.55 * nontrivial_pct + 0.45 * max(0.0, skill_gap_composite)) / surface_load
    sc_lenticular = sat_score(lenticular_ratio, 1.8, 12.0)

    s1_lenticular = (
        0.22 * sc_nwo
        + 0.23 * sc_bloat
        + 0.16 * sc_modal
        + 0.12 * sc_simple1
        + 0.09 * sc_vocab
        + 0.06 * sc_read
        + 0.12 * sc_lenticular
    )
    pen_bloat = max(0.0, (bloat3_pct - 14.0) / 52.0)
    pen_nwo = max(0.0, (78.0 - common_nwo_ok) / 85.0)
    pen_modal = max(0.0, (modal_per_turn - 0.40) * 0.58)
    pen_vocab = max(0.0, (concept_count - 48) / 45.0)
    g_cog = clamp(1.0 - (0.45 * pen_bloat + 0.30 * pen_nwo + 0.25 * pen_modal + 0.20 * pen_vocab), 0.25, 1.0)

    # ===== 维度 2：悬念、惊喜与 RPE 多巴胺神经反馈（Ely 2015 JPE + Schultz 1997 Science）=====
    suspense_per_turn = a["suspense_sum"] / max(1, a["expert_turns_tot"])
    comeback_per_fight = a["comeback_sum"] / max(1, a["expert_fights_tot"])
    danger_turn_pct = a["danger_turns"] * 100.0 / max(1, a["expert_turns_tot"])
    rpe_burst_pct = a["rpe_burst_turns"] * 100.0 / max(1, a["expert_turns_tot"])
    clutch_save_pct = a["clutch_saves"] * 100.0 / max(1, a["clutch_opps"])

    sc_suspense = band_score(suspense_per_turn, 0.018, 0.115, 0.018, 0.085)
    sc_comeback = sat_score(comeback_per_fight, 0.015, 0.165)
    sc_danger = band_score(danger_turn_pct, 10.0, 48.0, 10.0, 30.0)
    sc_rpe = band_score(rpe_burst_pct, 4.5, 36.0, 4.5, 32.0)

    s2_neuro = (
        0.24 * sc_suspense
        + 0.28 * sc_comeback
        + 0.22 * sc_danger
        + 0.26 * sc_rpe
    )

    # ===== 维度 3：临场战术思考熵与反自动驾驶（Browne 2010 LUDI + Togelius 2012 CEC）=====
    nov_clunk_pct = a["novice_clunk_turns"] * 100.0 / max(1, a["novice_turns_tot"])
    sc_nontrivial = sat_score(nontrivial_pct, 3.0, 28.0)
    sc_order_spread = sat_score(order_spread_mean, 1.8, 16.0)
    sc_skill_gap = sat_score(skill_gap_composite, 2.0, 22.0)
    # 若新手乱出牌都能通关（>2.5%，STS2 五角色最高仅 1.0%），说明策略是伪抉择，思维溢价强制折损
    if nov_clear_pct > 2.5:
        sc_skill_gap *= clamp(1.0 - (nov_clear_pct - 2.5) / 14.0, 0.08, 1.0)
    sc_mvp_div = sat_score(mvp_div_pct, 24.0, 66.0)
    sc_nov_smooth = clamp(100.0 - max(0.0, nov_clunk_pct - 13.0) * 2.8)

    s3_tactical = (
        0.30 * sc_nontrivial
        + 0.22 * sc_order_spread
        + 0.28 * sc_skill_gap
        + 0.12 * sc_mvp_div
        + 0.08 * sc_nov_smooth
    )

    # ===== 维度 4：超预期化学反应与“缺核次优拼凑”弹性（Shapley + Core-Deprivation Improvisation）=====
    chem_mean = a["chem_delta_sum"] / max(1, a["chem_tested_cards"])
    chem_pos_pct = a["chem_pos_cards"] * 100.0 / max(1, a["chem_tested_cards"])
    pair_inter_mean = a["pair_inter_sum"] / max(1, a["pair_tested"])
    pair_hit_pct = a["pair_synergy_hits"] * 100.0 / max(1, a["chem_tested_cards"] if a["pair_tested"] == 0 else a["pair_tested"])
    draft_floor_lift = (exp_floors - rnd_floors) * 100.0 / 36.0
    phys_neff = calc_phys_neff(a["phys_vectors"])
    deck_div = calc_deck_jaccard_diversity(a["advanced_deck_sets"])
    deprived_retention_pct = (
        a["deprived_floors_sum"] * 100.0 / max(1.0, a["paired_full_floors_sum"])
        if a["paired_full_floors_sum"] > 0.0
        else 0.0
    )
    top_hl_pct = 0.0
    top_hl_card = ""
    if a["highlight_runs"] > 0 and a["highlight_counts"]:
        top_hl_card, top_cnt = max(a["highlight_counts"].items(), key=lambda kv: kv[1])
        top_hl_pct = top_cnt * 100.0 / a["highlight_runs"]

    sc_chem_val = sat_score(chem_mean, 0.3, 6.0)
    sc_pair_syn = 0.60 * sat_score(pair_inter_mean, 0.1, 4.4) + 0.40 * sat_score(pair_hit_pct, 8.0, 42.0)
    # 缺核次优拼凑分：单核寄生锁死（保留率<55%）暴跌；同时乘机制存在因子防止100%全白板靠“大家都废所以禁谁都一样”白嫖
    mech_presence = clamp(chem_mean / 1.8, 0.12, 1.0)
    sc_deprived = band_score(deprived_retention_pct, 66.0, 96.0, 38.0, 26.0) * mech_presence
    sc_neff = 0.50 * sat_score(phys_neff, 1.35, 4.1) + 0.50 * sat_score(deck_div, 0.36, 0.76)

    s4_chemistry = (
        0.26 * sc_chem_val
        + 0.26 * sc_pair_syn
        + 0.26 * sc_deprived
        + 0.22 * sc_neff
    )

    # ===== 维度 5：持续演进反固化与“勉强过关”心流张力（Oudeyer 2007 + Juul 2013）=====
    exp_norm_turns = a["expert_norm_turns_sum"] / max(1, a["expert_norm_fights"])
    nov_norm_turns = a["novice_norm_turns_sum"] / max(1, a["novice_norm_fights"])
    boss_win_hp_pct = (a["boss_win_hp_sum"] * 100.0 / max(1, a["boss_wins"])) if a["boss_wins"] > 0 else 0.0
    act1_peak = a["act1_peak_sum"] / max(1, a["act1_peak_n"])
    act3_peak = a["act3_peak_sum"] / max(1, a["act3_peak_n"])
    peak_growth = (act3_peak / max(10.0, act1_peak)) if a["act3_peak_n"] > 0 else 1.0
    act_deck_evol_pct = (a["act_deck_evol_sum"] * 100.0 / max(1, a["act_evol_runs"])) if a["act_evol_runs"] > 0 else 0.0
    act_phys_evol = (a["act_phys_evol_sum"] / max(1, a["act_evol_runs"])) if a["act_evol_runs"] > 0 else 0.0
    barely_survived_pct = (
        a["barely_survived_fights"] * 100.0 / max(1, a["key_fights_won"])
        if a["key_fights_won"] > 0
        else 0.0
    )

    # 4 步 Beam Search 下对齐 STS2 五大官方角色真实三幕通关带 [10.0%, 46.0%]（储君11.5%~铁甲44.8%），同时对新手乱打设 <=2.5% 硬红线（STS2 新手全部 0.0%~1.0%）
    sc_clear_flow = band_score(exp_clear_pct, 10.0, 46.0, 9.5, 28.0)
    sc_barely = band_score(barely_survived_pct, 20.0, 75.0, 20.0, 30.0) if a["key_fights_won"] > 0 else 15.0
    sc_evol = 0.65 * band_score(act_deck_evol_pct, 32.0, 78.0, 28.0, 25.0) + 0.35 * sat_score(act_phys_evol, 0.04, 0.24)
    if a["act_evol_runs"] == 0:
        sc_evol = 15.0
    sc_pace = band_score(exp_norm_turns, 3.0, 5.6, 1.4, 2.6)
    sc_growth = sat_score(peak_growth, 1.08, 2.25)

    s5_evolution = (
        0.30 * sc_clear_flow
        + 0.22 * sc_barely
        + 0.22 * sc_evol
        + 0.14 * sc_pace
        + 0.12 * sc_growth
    )

    # 严苛独立心流难度硬门控 G_flow（封杀老手 >48% 平推、新手乱打 >2.5% 通关、以及 <6.0% 极度坐牢）
    pen_exp_easy = max(0.0, (exp_clear_pct - 48.0) / 30.0)
    pen_nov_easy = max(0.0, (nov_clear_pct - 2.5) / 10.0)
    pen_a1_easy = max(0.0, (nov_act1_pct - 58.0) / 30.0)
    pen_too_hard = max(0.0, (6.0 - exp_clear_pct) / 14.0)
    g_flow = clamp(1.0 - (0.65 * pen_exp_easy + 0.85 * pen_nov_easy + 0.32 * pen_a1_easy + 0.55 * pen_too_hard), 0.24, 1.0)
    g_total = clamp(g_cog * g_flow, 0.18, 1.0)

    dims = [s1_lenticular, s2_neuro, s3_tactical, s4_chemistry, s5_evolution]
    raw_fused = 0.72 * (sum(dims) / 5.0) + 0.28 * min(dims)
    final_score = round(g_total * raw_fused, 1)

    top_banned = [k for k, _ in sorted(a["banned_top3_votes"].items(), key=lambda kv: kv[1], reverse=True)[:3]]

    # 自动诊断体检标签
    flags = []
    if bloat3_pct > 18.0 or common_nwo_ok < 70.0 or concept_count > 50:
        flags.append(f"认知过载(缝合{bloat3_pct:.0f}%,白NWO{common_nwo_ok:.0f}%,概念{concept_count})")
    if modal_per_turn > 0.45:
        flags.append(f"弹窗摩擦过频({modal_per_turn:.2f}/回)")
    if exp_clear_pct > 48.0 or nov_clear_pct > 2.5:
        flags.append(f"难度偏低平推(老手{exp_clear_pct:.1f}%/新手{nov_clear_pct:.1f}%)")
    if exp_clear_pct < 6.0:
        flags.append(f"数值偏弱坐牢(老手通关{exp_clear_pct:.1f}%)")
    if nontrivial_pct < 6.0 or order_spread_mean < 2.5:
        flags.append(f"牌序自动驾驶(反贪心{nontrivial_pct:.1f}%,价差{order_spread_mean:.1f})")
    if chem_mean < 1.5:
        flags.append(f"弱化学反应(Δ={chem_mean:+.2f})")
    elif deprived_retention_pct < 62.0:
        flags.append(f"单核寄生依赖(禁Top3保留{deprived_retention_pct:.0f}%)")
    if danger_turn_pct < 8.0:
        flags.append(f"缺乏危机悬念(高危回{danger_turn_pct:.1f}%)")
    if not flags:
        flags.append("真人体感黄金心流")

    return {
        "key": a["key"],
        "name": SCENARIO_NAMES_CN.get(a["key"], a["key"]),
        "runs": runs,
        "final_score": final_score,
        "g_cog": round(g_cog, 3),
        "g_flow": round(g_flow, 3),
        "g_total": round(g_total, 3),
        "s1_lenticular": round(s1_lenticular, 1),
        "s2_neuro": round(s2_neuro, 1),
        "s3_tactical": round(s3_tactical, 1),
        "s4_chemistry": round(s4_chemistry, 1),
        "s5_evolution": round(s5_evolution, 1),
        # 兼容旧键名读取
        "s1_cognition": round(s1_lenticular, 1),
        "s2_agency": round(s3_tactical, 1),
        "s3_synergy": round(s4_chemistry, 1),
        "s4_campaign": round(s5_evolution, 1),
        "metrics": {
            "total_cards": int(p1.get("total_cards", 0)),
            "common_cards": common_cards,
            "common_nwo_ok_pct": round(common_nwo_ok, 1),
            "simple1_pct": round(simple1_pct, 1),
            "bloat3_pct": round(bloat3_pct, 1),
            "modal_card_pct": round(modal_card_pct, 1),
            "modal_per_turn": round(modal_per_turn, 2),
            "avg_chars": round(avg_chars, 1),
            "concept_count": concept_count,
            "lenticular_ratio": round(lenticular_ratio, 2),
            "exp_clear_pct": round(exp_clear_pct, 1),
            "nov_clear_pct": round(nov_clear_pct, 1),
            "rnd_clear_pct": round(rnd_clear_pct, 1),
            "exp_act1_pct": round(exp_act1_pct, 1),
            "nov_act1_pct": round(nov_act1_pct, 1),
            "exp_floors": round(exp_floors, 1),
            "nov_floors": round(nov_floors, 1),
            "rnd_floors": round(rnd_floors, 1),
            "skill_gap": round(skill_gap_composite, 1),
            "draft_lift": round(draft_floor_lift, 1),
            "suspense_per_turn": round(suspense_per_turn, 4),
            "comeback_per_fight": round(comeback_per_fight, 3),
            "danger_turn_pct": round(danger_turn_pct, 1),
            "rpe_burst_pct": round(rpe_burst_pct, 1),
            "nontrivial_pct": round(nontrivial_pct, 1),
            "order_spread_mean": round(order_spread_mean, 1),
            "mvp_div_pct": round(mvp_div_pct, 1),
            "deprived_retention_pct": round(deprived_retention_pct, 1),
            "top_banned": top_banned,
            "act_deck_evol_pct": round(act_deck_evol_pct, 1),
            "act_phys_evol": round(act_phys_evol, 3),
            "barely_survived_pct": round(barely_survived_pct, 1),
            "exp_norm_turns": round(exp_norm_turns, 1),
            "nov_norm_turns": round(nov_norm_turns, 1),
            "nov_clunk_pct": round(nov_clunk_pct, 1),
            "clutch_save_pct": round(clutch_save_pct, 1),
            "boss_win_hp_pct": round(boss_win_hp_pct, 1),
            "peak_growth": round(peak_growth, 2),
            "chem_mean": round(chem_mean, 2),
            "chem_pos_pct": round(chem_pos_pct, 1),
            "pair_inter_mean": round(pair_inter_mean, 2),
            "pair_hit_pct": round(pair_hit_pct, 1),
            "phys_neff": round(phys_neff, 2),
            "deck_div_pct": round(deck_div * 100.0, 1),
            "top_hl_card": top_hl_card,
            "top_hl_pct": round(top_hl_pct, 1),
        },
        "diagnosis": " / ".join(flags),
    }


def run_sanity_checks(scored: dict) -> list:
    checks = []
    sts2_keys = [k for k in ["ironclad", "silent", "defect", "regent", "necrobinder"] if k in scored]
    sts2_avg = (sum(scored[k]["final_score"] for k in sts2_keys) / len(sts2_keys)) if sts2_keys else 85.0

    if "ironclad" in scored and "sanity_s1_tag_collapse" in scored:
        diff = abs(scored["ironclad"]["final_score"] - scored["sanity_s1_tag_collapse"]["final_score"])
        checks.append({
            "id": "T1_刷标签不变性",
            "pass": diff < 1.5,
            "detail": f"铁甲原版 {scored['ironclad']['final_score']} vs 假标签 {scored['sanity_s1_tag_collapse']['final_score']}（Δ={diff:.2f}，要求 <1.5）",
        })
    if "ironclad" in scored and "sanity_s2_frankencard" in scored:
        drop = scored["ironclad"]["final_score"] - scored["sanity_s2_frankencard"]["final_score"]
        checks.append({
            "id": "T2_缝合膨胀必暴跌",
            "pass": drop >= 18.0,
            "detail": f"铁甲原版 {scored['ironclad']['final_score']} -> 缝合膨胀 {scored['sanity_s2_frankencard']['final_score']}（跌 {drop:.1f} 分，要求 >=18）",
        })
    if all(k in scored for k in ["ironclad", "sanity_s3_vanilla_70", "sanity_s3_vanilla_40", "sanity_s3_vanilla_0"]):
        s100 = scored["ironclad"]["final_score"]
        s70 = scored["sanity_s3_vanilla_70"]["final_score"]
        s40 = scored["sanity_s3_vanilla_40"]["final_score"]
        s0 = scored["sanity_s3_vanilla_0"]["final_score"]
        c100 = scored["ironclad"]["metrics"]["chem_mean"]
        c0 = scored["sanity_s3_vanilla_0"]["metrics"]["chem_mean"]
        mono = (s100 > s70 >= s40 > s0) or (s100 > s40 > s0 and (s100 - s0) >= 18.0)
        checks.append({
            "id": "T3_白板退化单调递减",
            "pass": mono and (c100 > c0 + 1.0),
            "detail": f"总分 {s100} -> {s70} -> {s40} -> {s0} | 反事实Δ_chem {c100:+.2f} -> {c0:+.2f}",
        })
    if "ironclad" in scored and "sanity_s4_godmode_x16" in scored:
        sg = scored["sanity_s4_godmode_x16"]["final_score"]
        si = scored["ironclad"]["final_score"]
        checks.append({
            "id": "T4_超模平推抓现行",
            "pass": sg < 45.0 and (si - sg) >= 30.0,
            "detail": f"数值×1.6平推得分 {sg}（比原版低 {si - sg:.1f} 分，要求 <45 且跌 >=30；诊断: {scored['sanity_s4_godmode_x16']['diagnosis']}）",
        })
    if sts2_keys and "mod_slime_complex" in scored:
        slime_sc = scored["mod_slime_complex"]["final_score"]
        checks.append({
            "id": "T5_复杂臃肿Mod现实对齐",
            "pass": (sts2_avg - slime_sc) >= 15.0,
            "detail": f"STS2五角色均分 {sts2_avg:.1f} vs 复杂臃肿样本 {slime_sc:.1f}（低 {sts2_avg - slime_sc:+.1f} 分，要求 >=15；诊断: {scored['mod_slime_complex']['diagnosis']}）",
        })
    if "ironclad" in scored and "sanity_s6_autopilot" in scored:
        sa = scored["sanity_s6_autopilot"]["final_score"]
        si = scored["ironclad"]["final_score"]
        nt_a = scored["sanity_s6_autopilot"]["metrics"]["nontrivial_pct"]
        nt_i = scored["ironclad"]["metrics"]["nontrivial_pct"]
        checks.append({
            "id": "T6_死公式自动驾驶必低分",
            "pass": (si - sa) >= 15.0 and nt_i > nt_a + 5.0,
            "detail": f"铁甲原版 {si} (反贪心{nt_i:.1f}%) -> 交换律死公式 {sa} (反贪心{nt_a:.1f}%)，跌 {si - sa:.1f} 分（要求 >=15）",
        })
    if "ironclad" in scored and "sanity_s7_parasitic" in scored:
        sp = scored["sanity_s7_parasitic"]["final_score"]
        si = scored["ironclad"]["final_score"]
        dr_p = scored["sanity_s7_parasitic"]["metrics"]["deprived_retention_pct"]
        dr_i = scored["ironclad"]["metrics"]["deprived_retention_pct"]
        checks.append({
            "id": "T7_单核寄生锁死必低分",
            "pass": (si - sp) >= 12.0 and dr_i > dr_p + 10.0,
            "detail": f"铁甲原版 {si} (禁核保留{dr_i:.0f}%) -> 单核寄生 {sp} (禁核保留{dr_p:.0f}%)，跌 {si - sp:.1f} 分（要求 >=12）",
        })
    return checks


def write_report(out_dir: str, label: str, n_shards: int, mode: str, scored: dict, sanity: list):
    os.makedirs(out_dir, exist_ok=True)
    json_path = os.path.join(out_dir, f"fun_v3_{label}.json")
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(
            {
                "version": "fun_v4.0_human_feel",
                "label": label,
                "mode": mode,
                "shards": n_shards,
                "scenarios": scored,
                "sanity_checks": sanity,
            },
            f,
            ensure_ascii=False,
            indent=2,
        )

    order = [
        "ironclad", "silent", "defect", "regent", "necrobinder",
        "sts1_watcher", "mod_hermit", "mod_marisa", "mod_slime_complex",
        "mode2_chrono", "mode2_resonance", "mode2_trickster", "mode2_alchemy",
        "m2_role_01", "m2_role_02", "m2_role_03", "m2_role_04", "mode2",
        "sanity_s1_tag_collapse", "sanity_s2_frankencard",
        "sanity_s3_vanilla_70", "sanity_s3_vanilla_40", "sanity_s3_vanilla_0",
        "sanity_s4_godmode_x16", "sanity_s6_autopilot", "sanity_s7_parasitic",
    ]
    present = [k for k in order if k in scored] + [k for k in scored if k not in order]

    sts2_keys = [k for k in ["ironclad", "silent", "defect", "regent", "necrobinder"] if k in scored]
    m2_keys = [k for k in ["mode2_chrono", "mode2_resonance", "mode2_trickster", "mode2_alchemy"] if k in scored]
    summary_banner = ""
    if sts2_keys:
        sts2_avg = sum(scored[k]["final_score"] for k in sts2_keys) / len(sts2_keys)
        summary_banner = f"- **《杀戮尖塔 2》官方五角色 v4.0 均分基准**：**`{sts2_avg:.1f}`**"
        if m2_keys:
            m2_avg = sum(scored[k]["final_score"] for k in m2_keys) / len(m2_keys)
            summary_banner += f" ｜ **标准模式二 4 原创角色 v4.0 均分**：**`{m2_avg:.1f}`**（差值 `{m2_avg - sts2_avg:+.1f}`）"

    lines = [
        f"# 五维真人体感可玩性评估报告（Human-Feel Playability Evaluator v4.0）— `{label}`",
        "",
        f"- **运行模式**：`{mode}` ｜ 16 核汇总分片：`{n_shards}` ｜ **零 `mechanic_tags` 依赖 / 零黑箱外推 / 6 大顶刊论文支撑**",
    ]
    if summary_banner:
        lines.append(summary_banner)

    lines.extend([
        "",
        "## 一、v4.0 五维真人体感总分与临床体检诊断（72%均值 + 28%木桶短板 × 双硬门控 `G_cog × G_flow`）",
        "| 角色套牌 / 试验组 | 局数 | **v4.0 总分** | 门控 `G(认×流)` | S1·透镜优雅 | S2·悬念与RPE | S3·战术思考熵 | S4·化学与缺核 | S5·演进与心流 | 自动体检诊断 |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |",
    ])
    for k in present:
        s = scored[k]
        lines.append(
            f"| **{s['name']}** | {s['runs']} | **`{s['final_score']:.1f}`** | {s['g_total']:.2f}({s['g_cog']:.2f}×{s['g_flow']:.2f}) | "
            f"{s['s1_lenticular']:.1f} | {s['s2_neuro']:.1f} | {s['s3_tactical']:.1f} | {s['s4_chemistry']:.1f} | {s['s5_evolution']:.1f} | {s['diagnosis']} |"
        )

    lines.extend([
        "",
        "## 二、神经与战术体感核心解剖（Ely 悬念惊喜 / Schultz RPE / Browne 反贪心 / 缺核次优拼凑 / Oudeyer 跨幕演进）",
        "| 角色套牌 | **老手/新手通关%** | **勉强过关%** | 高危回% | **危机逆转** | **RPE爆发%** | **反贪心顿悟%** | 牌序价差 | **禁Top3保留%** | **跨幕演进%** |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
    ])
    for k in present:
        s = scored[k]
        m = s["metrics"]
        lines.append(
            f"| **{s['name']}** | **{m['exp_clear_pct']:.1f}%** / {m['nov_clear_pct']:.1f}% | **{m['barely_survived_pct']:.1f}%** | "
            f"{m['danger_turn_pct']:.1f}% | **{m['comeback_per_fight']:.3f}** | **{m['rpe_burst_pct']:.1f}%** | "
            f"**{m['nontrivial_pct']:.1f}%** | {m['order_spread_mean']:.1f} | **{m['deprived_retention_pct']:.1f}%** | **{m['act_deck_evol_pct']:.1f}%** |"
        )

    lines.extend([
        "",
        "## 三、透镜认知负载与因果协同明细（Sweller CLT / Rosewater 双凸透镜比 / Shapley 超加性）",
        "| 角色套牌 | 卡池(白) | 白卡NWO% | 3+缝合% | 弹窗/回 | 均字数(概念) | **双凸透镜比** | **思维溢价** | **单卡Δ / 双卡I** | 流派`N_eff`/分化% |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
    ])
    for k in present:
        s = scored[k]
        m = s["metrics"]
        lines.append(
            f"| **{s['name']}** | {m['total_cards']}({m['common_cards']}) | {m['common_nwo_ok_pct']:.1f}% | "
            f"{m['bloat3_pct']:.1f}% | {m['modal_per_turn']:.2f} | {m['avg_chars']:.1f}({m['concept_count']}) | "
            f"**{m['lenticular_ratio']:.2f}** | **{m['skill_gap']:+.1f}%** | **{m['chem_mean']:+.2f}** / **{m['pair_inter_mean']:+.2f}** | "
            f"{m['phys_neff']:.2f} / {m['deck_div_pct']:.0f}% |"
        )

    if sanity:
        passed_n = sum(1 for c in sanity if c["pass"])
        lines.extend([
            "",
            f"## 四、标尺证伪验真自检（Meta-Evaluation 7 道防作弊门禁：`{passed_n}/{len(sanity)}` PASS）",
            "| 验真题 | 判定 | 实测详情 |",
            "| :--- | :---: | :--- |",
        ])
        for chk in sanity:
            badge = "✅ **PASS**" if chk["pass"] else "❌ **FAIL**"
            lines.append(f"| **{chk['id']}** | {badge} | {chk['detail']} |")

    md_path = os.path.join(out_dir, f"fun_v3_{label}.md")
    with open(md_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(f"[merge_fun_v4] 报告已写入 -> {md_path}")
    return md_path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--shards-glob", required=True)
    ap.add_argument("--label", required=True)
    ap.add_argument("--out-dir", default="docs/data_tables")
    args = ap.parse_args()

    agg, n_shards, mode = merge_shards(args.shards_glob)
    scored = {k: score_scenario(v) for k, v in agg.items()}
    sanity = run_sanity_checks(scored) if mode == "sanity" else []
    md_path = write_report(args.out_dir, args.label, n_shards, mode, scored, sanity)
    with open(md_path, "r", encoding="utf-8") as f:
        print(f.read()[:6500])


if __name__ == "__main__":
    main()
