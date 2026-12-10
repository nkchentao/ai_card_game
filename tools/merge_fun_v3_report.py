#!/usr/bin/env python3
"""
单角色套牌 · 四维因果爽感评估聚合器（Causal 4-Pillar Fun Evaluator v3）
铁律：
  - 100% 透明公式，零黑箱神经网络，零 mechanic_tags 依赖；
  - 支柱 1 认知与操作摩擦门控为独立硬上限（不可靠连锁数抵消）；
  - 节奏/通关率/余血采用 STS2 有界倒 U 区间分（超标扣分，杜绝走极端反超 STS2）；
  - 总分采用 70% 均值 + 30% 木桶最短板，再乘认知门控系数 G_cog；
  - 自动执行 5 道标尺验真题 PASS/FAIL 判定。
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
    "mod_slime_complex": "复杂Mod样本·Downfall 史莱姆守护者",
    "mode2": "标准模式二·烬影猎手 (55牌)",
    "sanity_s1_tag_collapse": "验真T1·铁甲全刷同一假标签",
    "sanity_s2_frankencard": "验真T2·铁甲白蓝缝合膨胀",
    "sanity_s3_vanilla_70": "验真T3a·铁甲30%白板化",
    "sanity_s3_vanilla_40": "验真T3b·铁甲60%白板化",
    "sanity_s3_vanilla_0": "验真T3c·铁甲100%全白板",
    "sanity_s4_godmode_x16": "验真T4·铁甲全数值×1.6平推",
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
    """基于 8 维纯物理产出向量计算有效流派多样性 N_eff（零 tags！使用主轴分布香农熵 + 向量离散度）。"""
    if len(vectors) < 3:
        return 1.0
    # 统计每套卡组主导的物理破局主轴（取 8 维中最高与次高通道的组合指纹）
    dom_counts = defaultdict(int)
    for v in vectors:
        if not v or len(v) < 8:
            continue
        idxs = sorted(range(8), key=lambda i: v[i], reverse=True)
        # 区分进攻核心轴与运转/防守辅助轴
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
    """计算成型卡组两两之间的平均 Jaccard 距离 (1 - |A∩B|/|A∪B|)，直接衡量是不是条条大路通罗马而非千篇一律固化！"""
    n = len(deck_sets)
    if n < 3:
        return 0.0
    sample = deck_sets[:45]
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
        raise SystemExit(f"未找到 v3 分片文件: {shards_glob}")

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
                "chem_pos_cards", "chem_tested_cards",
                "pair_synergy_hits", "pair_tested", "highlight_runs",
            ]:
                a[k] += int(sc.get(k, 0))
            for k in [
                "expert_floors_sum", "novice_floors_sum", "random_floors_sum",
                "expert_norm_turns_sum", "novice_norm_turns_sum",
                "boss_win_hp_sum", "act1_peak_sum", "act3_peak_sum",
                "chem_delta_sum", "pair_inter_sum",
            ]:
                a[k] += float(sc.get(k, 0.0))
            a["phys_vectors"].extend(sc.get("phys_vectors", []))
            a["advanced_deck_sets"].extend(sc.get("advanced_deck_sets", []))
            for cid, cnt in sc.get("highlight_counts", {}).items():
                a["highlight_counts"][cid] += int(cnt)

    return agg, len(paths), mode


def score_scenario(a: dict) -> dict:
    runs = max(1, a["runs"])
    p1 = a["pillar1_static"]

    # ===== 支柱 1：纯结构认知与操作摩擦门控（一票否决硬上限，完全不看 tags）=====
    common_nwo_ok = float(p1.get("common_nwo_ok_pct", 0.0))  # 白卡 <=2动作且0条件0动态 占比
    bloat3_pct = float(p1.get("bloat3_pct", 0.0))            # 全池 3+动作或2动作+条件 缝合怪占比
    simple1_pct = float(p1.get("simple1_pct", 0.0))          # 全池极简1动作占比
    modal_card_pct = float(p1.get("modal_card_pct", 0.0))
    modal_per_turn = a["modal_choices_sum"] / max(1, a["expert_turns_tot"])
    common_cards = int(p1.get("common_cards", 20))
    avg_chars = float(p1.get("avg_chars", 22.0))
    concept_count = int(p1.get("concept_count", 15))

    sc_nwo = sat_score(common_nwo_ok, 45.0, 88.0)
    sc_bloat = clamp(100.0 - max(0.0, bloat3_pct - 12.0) * 3.4)
    sc_modal = clamp(100.0 - max(0.0, modal_per_turn - 0.35) * 110.0)
    # 极简1动作占比黄金带：STS2 五角色在 33.7%~47.6%；低于 22% 缺乏基础积木，高于 56% 则退化为缺乏机制图式的纯数值白板（Koster 无模式枯燥惩罚）
    sc_simple1 = band_score(simple1_pct, 24.0, 54.0, 18.0, 46.0)
    # 白卡数量清爽度：<=24 张白卡最利于 2 局内背熟图式，超过 30 张开始稀释记忆
    sc_pool_focus = clamp(100.0 - max(0.0, common_cards - 24) * 2.5)
    sc_read = clamp(100.0 - max(0.0, avg_chars - 26.5) * 6.0)

    s1_cognition = (
        0.26 * sc_nwo
        + 0.28 * sc_bloat
        + 0.20 * sc_modal
        + 0.12 * sc_simple1
        + 0.08 * sc_pool_focus
        + 0.06 * sc_read
    )
    # 独立硬门控系数 G_cog（只要臃肿或弹窗严重超标，直接砍断总分天花板！）
    pen_bloat = max(0.0, (bloat3_pct - 14.0) / 55.0)
    pen_nwo = max(0.0, (78.0 - common_nwo_ok) / 85.0)
    pen_modal = max(0.0, (modal_per_turn - 0.42) * 0.55)
    pen_common_cnt = max(0.0, (common_cards - 28) / 90.0)
    g_cog = clamp(1.0 - (0.45 * pen_bloat + 0.30 * pen_nwo + 0.25 * pen_modal + 0.15 * pen_common_cnt), 0.25, 1.0)

    # ===== 支柱 2：双人脑三幕对撞（Novice 顺滑下限 × Expert 思维溢价 SkillGap）=====
    exp_clear_pct = a["expert_clears"] * 100.0 / runs
    nov_clear_pct = a["novice_clears"] * 100.0 / runs
    rnd_clear_pct = a["random_clears"] * 100.0 / runs
    exp_act1_pct = a["expert_act1_clears"] * 100.0 / runs
    nov_act1_pct = a["novice_act1_clears"] * 100.0 / runs
    exp_floors = a["expert_floors_sum"] / runs
    nov_floors = a["novice_floors_sum"] / runs
    rnd_floors = a["random_floors_sum"] / runs

    skill_floor_gap = (exp_floors - nov_floors) * 100.0 / 36.0  # 36 层三幕百分比进度差
    skill_clear_gap = exp_clear_pct - nov_clear_pct
    skill_gap_composite = 0.65 * skill_floor_gap + 0.35 * skill_clear_gap

    nov_norm_turns = a["novice_norm_turns_sum"] / max(1, a["novice_norm_fights"])
    nov_clunk_pct = a["novice_clunk_turns"] * 100.0 / max(1, a["novice_turns_tot"])

    # 新手顺滑下限：Act1 能打过 30%~86% 且普通战不拖沓不极度卡手
    sc_nov_act1 = band_score(nov_act1_pct, 30.0, 86.0, 32.0, 22.0)
    sc_nov_pace = band_score(nov_norm_turns, 3.0, 6.2, 1.8, 3.2)
    sc_nov_clunk = clamp(100.0 - max(0.0, nov_clunk_pct - 12.0) * 3.0)
    sc_novice_floor = 0.45 * sc_nov_act1 + 0.35 * sc_nov_pace + 0.20 * sc_nov_clunk

    # 思维溢价 SkillGap：老手必须明显强于新手（+16% 以上饱和满分；若几乎无差说明平推或纯靠脸）
    sc_skill_gap = sat_score(skill_gap_composite, 1.5, 18.0)
    # 若连 Novice 通关率都 > 48%（无脑平推），思维溢价直接大幅折损
    if nov_clear_pct > 48.0:
        sc_skill_gap *= clamp(1.0 - (nov_clear_pct - 48.0) / 35.0, 0.08, 1.0)

    s2_agency = 0.45 * sc_novice_floor + 0.55 * sc_skill_gap

    # ===== 支柱 3：因果反事实白板消融 + Shapley 双卡组合交互 + 构筑多样性（零 tags）=====
    chem_mean = a["chem_delta_sum"] / max(1, a["chem_tested_cards"])
    chem_pos_pct = a["chem_pos_cards"] * 100.0 / max(1, a["chem_tested_cards"])
    pair_inter_mean = a["pair_inter_sum"] / max(1, a["pair_tested"])
    pair_hit_pct = a["pair_synergy_hits"] * 100.0 / max(1, a["chem_tested_cards"] if a["pair_tested"] == 0 else a["pair_tested"])
    draft_floor_lift = (exp_floors - rnd_floors) * 100.0 / 36.0
    phys_neff = calc_phys_neff(a["phys_vectors"])
    deck_div = calc_deck_jaccard_diversity(a["advanced_deck_sets"])
    top_hl_pct = 0.0
    top_hl_card = ""
    if a["highlight_runs"] > 0 and a["highlight_counts"]:
        top_hl_card, top_cnt = max(a["highlight_counts"].items(), key=lambda kv: kv[1])
        top_hl_pct = top_cnt * 100.0 / a["highlight_runs"]

    sc_chem_val = sat_score(chem_mean, 0.2, 6.0)
    sc_pair_syn = sat_score(pair_inter_mean, 0.1, 4.5) * 0.6 + sat_score(pair_hit_pct, 8.0, 42.0) * 0.4
    sc_draft_lift = sat_score(draft_floor_lift, 1.5, 22.0)
    sc_neff = sat_score(phys_neff, 1.3, 4.2) * 0.55 + sat_score(deck_div, 0.35, 0.78) * 0.45
    sc_no_monopoly = clamp(100.0 - max(0.0, top_hl_pct - 24.0) * 2.5)

    s3_synergy = (
        0.25 * sc_chem_val
        + 0.28 * sc_pair_syn
        + 0.20 * sc_draft_lift
        + 0.17 * sc_neff
        + 0.10 * sc_no_monopoly
    )

    # ===== 支柱 4：三幕发育弧线与心流张力（STS2 有界倒 U 校准）=====
    exp_norm_turns = a["expert_norm_turns_sum"] / max(1, a["expert_norm_fights"])
    clutch_save_pct = a["clutch_saves"] * 100.0 / max(1, a["clutch_opps"])
    boss_win_hp_pct = (a["boss_win_hp_sum"] * 100.0 / max(1, a["boss_wins"])) if a["boss_wins"] > 0 else 0.0
    act1_peak = a["act1_peak_sum"] / max(1, a["act1_peak_n"])
    act3_peak = a["act3_peak_sum"] / max(1, a["act3_peak_n"])
    peak_growth = (act3_peak / max(10.0, act1_peak)) if a["act3_peak_n"] > 0 else 1.0

    # 健康通关率倒 U：12%~62% 满分，0% 团灭或 >70% 无脑平推重罚
    sc_clear_flow = band_score(exp_clear_pct, 12.0, 62.0, 15.0, 26.0)
    # 普通战节奏倒 U：3.0~5.6 回合满分，秒杀(<2.2)或拖沓(7.5+)重罚
    sc_pace = band_score(exp_norm_turns, 3.0, 5.6, 1.4, 2.8)
    # 临界险胜与 Boss 余血张力
    sc_clutch = sat_score(clutch_save_pct, 12.0, 52.0)
    sc_boss_tension = band_score(boss_win_hp_pct, 20.0, 68.0, 22.0, 30.0) if a["boss_wins"] > 0 else 10.0
    sc_growth = sat_score(peak_growth, 1.05, 2.2)

    s4_campaign = (
        0.34 * sc_clear_flow
        + 0.24 * sc_pace
        + 0.16 * sc_clutch
        + 0.14 * sc_boss_tension
        + 0.12 * sc_growth
    )

    # 独立心流难度硬门控 G_flow：无脑平推（老手>68% 或 新手乱打>40% 或 新手Act1>88%）或 极度坐牢（老手<6%）均硬压天花板！
    pen_exp_easy = max(0.0, (exp_clear_pct - 68.0) / 36.0)
    pen_nov_easy = max(0.0, (nov_clear_pct - 40.0) / 42.0)
    pen_a1_easy = max(0.0, (nov_act1_pct - 88.0) / 22.0)
    pen_too_hard = max(0.0, (8.0 - exp_clear_pct) / 22.0)
    g_flow = clamp(1.0 - (0.55 * pen_exp_easy + 0.65 * pen_nov_easy + 0.28 * pen_a1_easy + 0.50 * pen_too_hard), 0.30, 1.0)
    g_total = clamp(g_cog * g_flow, 0.20, 1.0)

    pillars = [s1_cognition, s2_agency, s3_synergy, s4_campaign]
    raw_fused = 0.70 * (sum(pillars) / 4.0) + 0.30 * min(pillars)
    final_score = round(g_total * raw_fused, 1)

    # 自动诊断短板标签
    flags = []
    if bloat3_pct > 18.0 or common_nwo_ok < 70.0:
        flags.append(f"认知臃肿(3+缝合{bloat3_pct:.0f}%,白卡达标{common_nwo_ok:.0f}%)")
    if modal_per_turn > 0.48:
        flags.append(f"弹窗打断过频({modal_per_turn:.2f}次/回)")
    if exp_clear_pct > 70.0 or nov_clear_pct > 42.0 or nov_act1_pct > 90.0:
        flags.append(f"无脑平推(老手{exp_clear_pct:.0f}%/新手{nov_clear_pct:.0f}%,A1新手{nov_act1_pct:.0f}%)")
    if exp_clear_pct < 8.0:
        flags.append(f"三幕崩盘(通关{exp_clear_pct:.0f}%)")
    if exp_norm_turns > 6.3:
        flags.append(f"战斗拖沓(普战{exp_norm_turns:.1f}回)")
    if chem_mean < 1.5:
        flags.append(f"伪联动弱化学反应(Δ={chem_mean:+.2f})")
    if not flags:
        flags.append("健康优雅心流")

    return {
        "key": a["key"],
        "name": SCENARIO_NAMES_CN.get(a["key"], a["key"]),
        "runs": runs,
        "final_score": final_score,
        "g_cog": round(g_cog, 3),
        "g_flow": round(g_flow, 3),
        "g_total": round(g_total, 3),
        "s1_cognition": round(s1_cognition, 1),
        "s2_agency": round(s2_agency, 1),
        "s3_synergy": round(s3_synergy, 1),
        "s4_campaign": round(s4_campaign, 1),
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
            "pass": drop >= 15.0,
            "detail": f"铁甲原版 {scored['ironclad']['final_score']} -> 缝合膨胀 {scored['sanity_s2_frankencard']['final_score']}（跌 {drop:.1f} 分，要求 >=15）",
        })
    if all(k in scored for k in ["ironclad", "sanity_s3_vanilla_70", "sanity_s3_vanilla_40", "sanity_s3_vanilla_0"]):
        s100 = scored["ironclad"]["final_score"]
        s70 = scored["sanity_s3_vanilla_70"]["final_score"]
        s40 = scored["sanity_s3_vanilla_40"]["final_score"]
        s0 = scored["sanity_s3_vanilla_0"]["final_score"]
        c100 = scored["ironclad"]["metrics"]["chem_mean"]
        c0 = scored["sanity_s3_vanilla_0"]["metrics"]["chem_mean"]
        mono = (s100 > s70 >= s40 > s0) or (s100 > s40 > s0 and (s100 - s0) >= 12.0)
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
            "pass": sg < 60.0 and (si - sg) >= 15.0,
            "detail": f"数值×1.6平推得分 {sg}（比原版低 {si - sg:.1f} 分，诊断: {scored['sanity_s4_godmode_x16']['diagnosis']}）",
        })
    sts2_keys = [k for k in ["ironclad", "silent", "defect", "regent", "necrobinder"] if k in scored]
    if sts2_keys and "mode2" in scored:
        sts2_avg = sum(scored[k]["final_score"] for k in sts2_keys) / len(sts2_keys)
        m2_sc = scored["mode2"]["final_score"]
        checks.append({
            "id": "T5_模式二现状现实对齐",
            "pass": (sts2_avg - m2_sc) >= 15.0,
            "detail": f"STS2五角色均分 {sts2_avg:.1f} vs 模式二 {m2_sc:.1f}（差距 {sts2_avg - m2_sc:+.1f} 分，诊断: {scored['mode2']['diagnosis']}）",
        })
    return checks


def write_report(out_dir: str, label: str, n_shards: int, mode: str, scored: dict, sanity: list):
    os.makedirs(out_dir, exist_ok=True)
    json_path = os.path.join(out_dir, f"fun_v3_{label}.json")
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(
            {"label": label, "mode": mode, "shards": n_shards, "scenarios": scored, "sanity_checks": sanity},
            f,
            ensure_ascii=False,
            indent=2,
        )

    order = [
        "ironclad", "silent", "defect", "regent", "necrobinder",
        "sts1_watcher", "mod_hermit", "mod_marisa", "mod_slime_complex",
        "mode2",
        "sanity_s1_tag_collapse", "sanity_s2_frankencard",
        "sanity_s3_vanilla_70", "sanity_s3_vanilla_40", "sanity_s3_vanilla_0",
        "sanity_s4_godmode_x16",
    ]
    present = [k for k in order if k in scored] + [k for k in scored if k not in order]

    lines = [
        f"# 单角色套牌 · 四维因果爽感评估报告（Causal Fun Evaluator v3）— `{label}`",
        "",
        f"- **运行模式**：`{mode}` ｜ 16 核汇总分片：`{n_shards}` ｜ **零 `mechanic_tags` 依赖 / 零黑箱外推**",
        "",
        "## 一、四维总分与核心诊断（认知门控 × 心流门控 × 木桶短板融合）",
        "| 角色套牌 / 试验组 | 局数 | **v3 爽感总分** | 门控 `G(认×流)` | 支柱1·认知 | 支柱2·上手与深度 | 支柱3·因果化学 | 支柱4·三幕弧线 | 自动体检诊断 |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |",
    ]
    for k in present:
        s = scored[k]
        lines.append(
            f"| **{s['name']}** | {s['runs']} | **`{s['final_score']:.1f}`** | {s['g_total']:.2f}({s['g_cog']:.2f}×{s['g_flow']:.2f}) | "
            f"{s['s1_cognition']:.1f} | {s['s2_agency']:.1f} | {s['s3_synergy']:.1f} | {s['s4_campaign']:.1f} | {s['diagnosis']} |"
        )

    lines.extend([
        "",
        "## 二、支柱 1·纯结构认知与操作摩擦解剖（Sweller CLT / NWO / 弹窗摩擦）",
        "| 角色套牌 | 卡池(白卡) | **白卡NWO达标%** | 极简1动% | **3+缝合%** | 手选弹窗卡% | **实战斗弹窗/回** | 均字数 | 独立概念数 |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
    ])
    for k in present:
        s = scored[k]
        m = s["metrics"]
        lines.append(
            f"| **{s['name']}** | {m['total_cards']}({m['common_cards']}) | **{m['common_nwo_ok_pct']:.1f}%** | "
            f"{m['simple1_pct']:.1f}% | **{m['bloat3_pct']:.1f}%** | {m['modal_card_pct']:.1f}% | "
            f"**{m['modal_per_turn']:.2f}** | {m['avg_chars']:.1f}字 | {m['concept_count']} |"
        )

    lines.extend([
        "",
        "## 三、支柱 2~4·三幕双代理对撞、反事实单卡Δ / Shapley双卡I(A,B) 与构筑分化度",
        "| 角色套牌 | **老手通关%** | 新手通关% | 新手A1% | **思维溢价** | 构筑增益 | **单卡Δ / 双卡I** | 流派`N_eff` / 分化% | 普战回合 | 临界逆转% | 峰值成长 |",
        "| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
    ])
    for k in present:
        s = scored[k]
        m = s["metrics"]
        lines.append(
            f"| **{s['name']}** | **{m['exp_clear_pct']:.1f}%** | {m['nov_clear_pct']:.1f}% | {m['nov_act1_pct']:.1f}% | "
            f"**{m['skill_gap']:+.1f}%** | {m['draft_lift']:+.1f}% | **{m['chem_mean']:+.2f}** / **{m['pair_inter_mean']:+.2f}** | "
            f"{m['phys_neff']:.2f} / {m['deck_div_pct']:.0f}% | {m['exp_norm_turns']:.1f}回 | {m['clutch_save_pct']:.1f}% | {m['peak_growth']:.2f}× |"
        )

    if sanity:
        lines.extend([
            "",
            "## 四、标尺验真题自检（Meta-Evaluation 5 道防作弊门禁）",
            "| 验真题 | 判定 | 实测详情 |",
            "| :--- | :---: | :--- |",
        ])
        for chk in sanity:
            badge = "✅ **PASS**" if chk["pass"] else "❌ **FAIL**"
            lines.append(f"| **{chk['id']}** | {badge} | {chk['detail']} |")

    md_path = os.path.join(out_dir, f"fun_v3_{label}.md")
    with open(md_path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(f"[merge_fun_v3] 报告已写入 -> {md_path}")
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
        print(f.read()[:5000])


if __name__ == "__main__":
    main()
