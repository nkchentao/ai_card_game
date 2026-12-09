#!/usr/bin/env python3
"""
10 维「好玩度数值评估器（Fun-O-Meter）」16 核聚合与诊断报告生成器。
输出：
  1) 完整 10 维数值体检报告（Markdown）：docs/data_tables/fun_eval_<label>.md
  2) 结构化 JSON 档案：docs/data_tables/fun_eval_<label>.json
"""
import argparse
import glob
import json
import math
import os
from collections import Counter, defaultdict

import numpy as np


def load_card_meta(pool_mode: str):
    base = "game/data"
    files = (
        [os.path.join(base, "cards_mode2.json")]
        if pool_mode == "mode2"
        else [
            os.path.join(base, "cards_starter.json"),
            os.path.join(base, "cards_ironclad.json"),
            os.path.join(base, "cards_silent.json"),
            os.path.join(base, "cards_defect.json"),
            os.path.join(base, "cards_regent.json"),
            os.path.join(base, "cards_necrobinder.json"),
        ]
    )
    meta = {}
    for fp in files:
        if not os.path.exists(fp):
            continue
        with open(fp, "r", encoding="utf-8") as f:
            data = json.load(f)
        for c in data.get("cards", []):
            cid = c.get("id", "")
            if not cid or c.get("rarity") in ("starter", "basic", "status", "token"):
                continue
            meta[cid] = {
                "name": c.get("name", cid),
                "rarity": c.get("rarity", "common"),
                "type": c.get("type", "attack"),
                "tags": [t for t in c.get("mechanic_tags", []) if t != "common"],
                "cost": c.get("cost", 1),
            }
    return meta


def kmeans_effective_paths(sigs: np.ndarray, k: int = 10, seed: int = 42):
    """对通关卡组的 8 维物理破局签名做 L2 归一化 K-Means，返回有效路径数 e^H 与各路径分布。"""
    n = sigs.shape[0]
    if n < k * 2:
        return 1.0, []
    # 每列做稳健缩放（按 P90 归一化，避免大数值伤害淹没抽牌/产费维度）
    scales = np.percentile(sigs, 90, axis=0)
    scales = np.where(scales < 1e-6, 1.0, scales)
    X = sigs / scales
    norms = np.linalg.norm(X, axis=1, keepdims=True)
    X = X / np.where(norms < 1e-6, 1.0, norms)

    rng = np.random.default_rng(seed)
    # K-Means++ 初始化
    centers = [X[rng.integers(0, n)]]
    for _ in range(1, k):
        dists = np.min([np.sum((X - c) ** 2, axis=1) for c in centers], axis=0)
        probs = dists / max(1e-9, dists.sum())
        centers.append(X[rng.choice(n, p=probs)])
    C = np.array(centers)

    labels = np.zeros(n, dtype=int)
    for _ in range(25):
        dists = np.linalg.norm(X[:, None, :] - C[None, :, :], axis=2)
        new_labels = np.argmin(dists, axis=1)
        if np.array_equal(new_labels, labels):
            break
        labels = new_labels
        for j in range(k):
            mask = labels == j
            if mask.any():
                C[j] = X[mask].mean(axis=0)

    counts = np.bincount(labels, minlength=k)
    probs = counts / counts.sum()
    nonzero = probs[probs > 0]
    entropy = float(-np.sum(nonzero * np.log(nonzero)))
    n_eff = float(math.exp(entropy))

    dim_names = ["单段重击", "多段连击", "毒/触发伤", "常规格挡", "触发格挡", "虚弱减伤", "超额抽牌", "产费/0费"]
    clusters = []
    for j in range(k):
        if counts[j] == 0:
            continue
        mean_vec = X[labels == j].mean(axis=0)
        top_dims = sorted(range(8), key=lambda d: mean_vec[d], reverse=True)[:2]
        clusters.append({
            "cluster": j,
            "count": int(counts[j]),
            "pct": float(counts[j] * 100.0 / n),
            "signature": " + ".join(dim_names[d] for d in top_dims),
        })
    clusters.sort(key=lambda x: x["count"], reverse=True)
    return n_eff, labels, clusters


def score_bell(val: float, lo: float, hi: float, pad: float) -> float:
    """区间型指标评分（落在 [lo, hi] 得 100，偏离按 pad 线性衰减至 0）。"""
    if lo <= val <= hi:
        return 100.0
    dist = (lo - val) if val < lo else (val - hi)
    return max(0.0, 100.0 * (1.0 - dist / max(1e-6, pad)))


def score_up(val: float, zero_at: float, full_at: float) -> float:
    if val <= zero_at:
        return 0.0
    if val >= full_at:
        return 100.0
    return 100.0 * (val - zero_at) / max(1e-6, full_at - zero_at)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--shards-glob", required=True)
    ap.add_argument("--pool", required=True, choices=["mode1", "mode2"])
    ap.add_argument("--label", required=True)
    ap.add_argument("--out-dir", default="docs/data_tables")
    args = ap.parse_args()

    paths = sorted(glob.glob(args.shards_glob))
    if not paths:
        raise SystemExit(f"未找到分片文件: {args.shards_glob}")

    meta = load_card_meta(args.pool)

    # 聚合全部 16 核数据
    rand_wins = rand_tot = draft_smart_wins = draft_greedy_wins = draft_tot = 0
    burst_ratios = []
    ortho_rows = []
    card_deltas = defaultdict(list)
    winning_decks_cards = []
    winning_sigs = []

    camp_runs = norm_clears = frz_clears = sub_clears = 0
    a1_picks, a2_picks, a3_picks = [], [], []
    clutch_b = total_win_b = 0
    norm_hp_losses, elite_hp_losses, boss_win_hps = [], [], []
    turns_norm, turns_elite, turns_boss = [], [], []
    clunky_turns_tot, total_turns_tot = 0, 0
    self_hp_tot, gross_hp_tot = 0, 0
    a1_peaks, a2_peaks, a3_peaks = [], [], []
    a1_ppeaks, a2_ppeaks, a3_ppeaks = [], [], []
    all_diaries = []

    for p in paths:
        with open(p, "r", encoding="utf-8") as f:
            d = json.load(f)
        ea = d["exp_a"]
        rand_wins += ea["rand_wins"]
        rand_tot += ea["rand_total"]
        draft_smart_wins += ea["draft_smart_wins"]
        draft_greedy_wins += ea["draft_greedy_wins"]
        draft_tot += ea["draft_total"]
        burst_ratios.extend(ea["burst_ratios"])
        ortho_rows.extend(ea["ortho_rows"])

        eb = d["exp_b"]
        for cid, arr in eb["card_deltas"].items():
            card_deltas[cid].extend(arr)
        winning_decks_cards.extend(eb["winning_decks_cards"])

        ec = d["exp_c"]
        winning_sigs.extend(ec["winning_signatures"])

        ed = d["exp_d"]
        camp_runs += ed["campaign_runs"]
        norm_clears += ed["normal_clears"]
        frz_clears += ed["frozen_clears"]
        sub_clears += ed["subopt_clears"]
        a1_picks.extend(ed["act1_pick_rates"])
        a2_picks.extend(ed["act2_pick_rates"])
        a3_picks.extend(ed["act3_pick_rates"])
        clutch_b += ed["clutch_battles"]
        total_win_b += ed["total_win_battles"]
        norm_hp_losses.extend(ed["hp_loss_pct_normal"])
        elite_hp_losses.extend(ed["hp_loss_pct_elite"])
        boss_win_hps.extend(ed["boss_win_hp_pcts"])
        turns_norm.extend(ed.get("turns_normal", []))
        turns_elite.extend(ed.get("turns_elite", []))
        turns_boss.extend(ed.get("turns_boss", []))
        clunky_turns_tot += int(ed.get("clunky_turns", 0))
        total_turns_tot += int(ed.get("total_turns", 0))
        self_hp_tot += int(ed.get("self_hp_loss", 0))
        gross_hp_tot += int(ed.get("gross_hp_loss", 0))
        a1_peaks.extend(ed.get("act1_peaks", []))
        a2_peaks.extend(ed.get("act2_peaks", []))
        a3_peaks.extend(ed.get("act3_peaks", []))
        a1_ppeaks.extend(ed.get("act1_play_peaks", []))
        a2_ppeaks.extend(ed.get("act2_play_peaks", []))
        a3_ppeaks.extend(ed.get("act3_play_peaks", []))
        all_diaries.extend(ed.get("diaries", []))

    # ========== 指标计算 ==========
    # 1. 联动相变跨度 + 爆发成长倍率
    w_rand = rand_wins / max(1, rand_tot)
    w_draft = draft_smart_wins / max(1, draft_tot)
    w_greedy = draft_greedy_wins / max(1, draft_tot)
    phase_gain = w_draft - w_rand
    burst_med = float(np.median(burst_ratios)) if burst_ratios else 1.0

    # 2. 灰姑娘反转率 & 万金油超模卡占比
    cinderella_cards = []
    auto_pick_cards = []
    dead_cards = []
    tested_cards = 0
    for cid, vals in card_deltas.items():
        if len(vals) < 6:
            continue
        tested_cards += 1
        arr = np.array(vals, dtype=float)
        med = float(np.median(arr))
        p90 = float(np.percentile(arr, 90))
        pos_ratio = float(np.mean(arr > 2.5))
        if med <= 1.0 and p90 >= 6.5 and (p90 - med) >= 7.5:
            cinderella_cards.append((cid, med, p90))
        if pos_ratio >= 0.72 and med >= 4.0:
            auto_pick_cards.append((cid, med, pos_ratio))
        if p90 <= 0.5 and med <= -1.5:
            dead_cards.append((cid, med, p90))
    cinderella_rate = len(cinderella_cards) / max(1, tested_cards)
    auto_pick_rate = len(auto_pick_cards) / max(1, tested_cards)

    # 3. 战术操作纵深（Smart AI - Greedy AI）
    agency_gap = w_draft - w_greedy

    # 4. 罗马大道有效路径数
    sig_arr = np.array(winning_sigs, dtype=float) if winning_sigs else np.zeros((0, 8))
    if sig_arr.shape[0] >= 20:
        n_eff_paths, win_labels, path_clusters = kmeans_effective_paths(sig_arr, k=10)
    else:
        n_eff_paths, win_labels, path_clusters = 1.0, np.zeros(sig_arr.shape[0], dtype=int), []

    # 5. 跨轴意外桥接率 & 6. 白卡多栖灵活度 & 卡池生态覆盖率
    pair_cnt = Counter()
    card_win_cnt = Counter()
    card_homes = defaultdict(set)
    for di, deck_cards in enumerate(winning_decks_cards):
        cl = int(win_labels[di]) if di < len(win_labels) else 0
        for c in deck_cards:
            card_win_cnt[c] += 1
            card_homes[c].add(cl)
        for i in range(len(deck_cards)):
            for j in range(i + 1, len(deck_cards)):
                a, b = sorted((deck_cards[i], deck_cards[j]))
                pair_cnt[(a, b)] += 1

    # 用 PMI 找最强的 Top 120 协同牌对，测跨标签/跨类型比例
    n_wd = max(1, len(winning_decks_cards))
    pmi_pairs = []
    for (a, b), cnt in pair_cnt.items():
        if cnt < 4:
            continue
        pa = card_win_cnt[a] / n_wd
        pb = card_win_cnt[b] / n_wd
        pab = cnt / n_wd
        pmi = math.log(max(1e-9, pab / max(1e-9, pa * pb)))
        pmi_pairs.append((pmi, cnt, a, b))
    pmi_pairs.sort(reverse=True)
    top_pairs = pmi_pairs[:120]
    cross_tag_n = 0
    cross_type_n = 0
    for _, _, a, b in top_pairs:
        ta = set(meta.get(a, {}).get("tags", []))
        tb = set(meta.get(b, {}).get("tags", []))
        if len(ta & tb) == 0:
            cross_tag_n += 1
        if meta.get(a, {}).get("type", "") != meta.get(b, {}).get("type", ""):
            cross_type_n += 1
    cross_bridge_rate = cross_tag_n / max(1, len(top_pairs))
    cross_type_rate = cross_type_n / max(1, len(top_pairs))

    common_homes = [len(card_homes[c]) for c, m in meta.items() if m["rarity"] == "common" and c in card_homes]
    multi_home_deg = float(np.mean(common_homes)) if common_homes else 0.0
    viable_coverage = len([c for c in meta if card_win_cnt[c] >= 2]) / max(1, len(meta))

    # 7. 勉强过关心流率
    clutch_rate = clutch_b / max(1, total_win_b)
    avg_norm_loss = float(np.mean(norm_hp_losses)) if norm_hp_losses else 0.0
    avg_elite_loss = float(np.mean(elite_hp_losses)) if elite_hp_losses else 0.0
    avg_boss_hp = float(np.mean(boss_win_hps)) if boss_win_hps else 0.0

    # 8. 反固化指数（冻结 Act1 通关率 + Act2/3 拿牌率）
    norm_clear_rate = norm_clears / max(1, camp_runs)
    frozen_clear_rate = frz_clears / max(1, camp_runs)
    subopt_clear_rate = sub_clears / max(1, camp_runs)
    a1_p = float(np.mean(a1_picks)) if a1_picks else 0.0
    a2_p = float(np.mean(a2_picks)) if a2_picks else 0.0
    a3_p = float(np.mean(a3_picks)) if a3_picks else 0.0

    # 9. 考题切换正交度（4 道考题得分两两相关系数均值）
    ortho_mat = np.array(ortho_rows, dtype=float) if ortho_rows else np.zeros((0, 4))
    if ortho_mat.shape[0] >= 10:
        corr = np.corrcoef(ortho_mat, rowvar=False)
        pairs_rho = [float(corr[i, j]) for i in range(4) for j in range(i + 1, 4) if not math.isnan(corr[i, j])]
        mean_rho = float(np.mean(pairs_rho)) if pairs_rho else 1.0
    else:
        mean_rho = 1.0

    # 10. 次优解相对保留率（subopt_clear / norm_clear）
    subopt_ratio = (subopt_clear_rate / max(0.05, norm_clear_rate)) if norm_clear_rate > 0.05 else 0.0

    # 11. 真人体感 6 大核心体验指标（节奏、卡手、自伤、高光波峰成长曲线）
    avg_t_norm = float(np.mean(turns_norm)) if turns_norm else 0.0
    avg_t_elite = float(np.mean(turns_elite)) if turns_elite else 0.0
    avg_t_boss = float(np.mean(turns_boss)) if turns_boss else 0.0
    clunk_rate = clunky_turns_tot / max(1, total_turns_tot)
    self_hp_ratio = self_hp_tot / max(1, gross_hp_tot)
    p_a1 = float(np.mean(a1_peaks)) if a1_peaks else 0.0
    p_a2 = float(np.mean(a2_peaks)) if a2_peaks else 0.0
    p_a3 = float(np.mean(a3_peaks)) if a3_peaks else 0.0
    pp_a1 = float(np.mean(a1_ppeaks)) if a1_ppeaks else 0.0
    pp_a2 = float(np.mean(a2_ppeaks)) if a2_ppeaks else 0.0
    pp_a3 = float(np.mean(a3_ppeaks)) if a3_ppeaks else 0.0
    # 挑出最具代表性的 5 局试玩日记（优先含通关局与险胜/翻车局）
    win_diaries = [x for x in all_diaries if x.get("cleared")]
    lose_diaries = sorted([x for x in all_diaries if not x.get("cleared")], key=lambda x: x.get("wins", 0), reverse=True)
    sample_diaries = (win_diaries[:3] + lose_diaries[:2])[:5]
    if len(sample_diaries) < 5:
        sample_diaries = (sample_diaries + lose_diaries[2:])[:5]

    # ========== 10 维标准化评分（0~100） ==========
    scores = {
        "M1_相变联动跨度": round(0.65 * score_up(phase_gain, 0.03, 0.30) + 0.35 * score_up(burst_med, 0.9, 2.2), 1),
        "M2_灰姑娘反转惊喜": round(0.70 * score_up(cinderella_rate, 0.05, 0.32) + 0.30 * score_bell(auto_pick_rate, 0.0, 0.06, 0.14), 1),
        "M3_战术操作纵深": round(score_up(agency_gap, 0.04, 0.28), 1),
        "M4_罗马大道路径数": round(score_up(n_eff_paths, 2.5, 8.5), 1),
        "M5_跨轴意外桥接率": round(0.65 * score_up(cross_bridge_rate, 0.12, 0.48) + 0.35 * score_up(cross_type_rate, 0.35, 0.72), 1),
        "M6_白卡多栖与覆盖": round(0.55 * score_up(multi_home_deg, 1.5, 5.5) + 0.45 * score_up(viable_coverage, 0.35, 0.85), 1),
        "M7_勉强过关心流": round(0.50 * score_bell(clutch_rate, 0.30, 0.65, 0.30) + 0.50 * score_bell(norm_clear_rate, 0.25, 0.68, 0.32), 1),
        "M8_反固化持续调牌": round(0.55 * score_bell(frozen_clear_rate, 0.0, 0.08, 0.25) + 0.45 * score_up((a2_p + a3_p) * 0.5, 0.15, 0.55), 1),
        "M9_考题切换正交度": round(score_bell(mean_rho, 0.15, 0.55, 0.40), 1),
        "M10_次优解拼凑韧性": round(score_bell(subopt_ratio, 0.45, 0.82, 0.40), 1),
    }
    total_fun_score = round(float(np.mean(list(scores.values()))), 1)

    os.makedirs(args.out_dir, exist_ok=True)
    summary = {
        "label": args.label,
        "pool": args.pool,
        "pool_size": len(meta),
        "shards": len(paths),
        "total_fun_score": total_fun_score,
        "dimension_scores": scores,
        "raw_metrics": {
            "w_rand": round(w_rand, 4),
            "w_draft_smart": round(w_draft, 4),
            "w_draft_greedy": round(w_greedy, 4),
            "phase_gain": round(phase_gain, 4),
            "burst_median": round(burst_med, 3),
            "agency_gap": round(agency_gap, 4),
            "tested_cards": tested_cards,
            "cinderella_rate": round(cinderella_rate, 4),
            "auto_pick_rate": round(auto_pick_rate, 4),
            "dead_cards_count": len(dead_cards),
            "n_eff_paths": round(n_eff_paths, 2),
            "cross_bridge_rate": round(cross_bridge_rate, 4),
            "cross_type_rate": round(cross_type_rate, 4),
            "multi_home_deg": round(multi_home_deg, 2),
            "viable_coverage": round(viable_coverage, 4),
            "campaign_runs": camp_runs,
            "norm_clear_rate": round(norm_clear_rate, 4),
            "frozen_clear_rate": round(frozen_clear_rate, 4),
            "subopt_clear_rate": round(subopt_clear_rate, 4),
            "subopt_ratio": round(subopt_ratio, 3),
            "act_pick_rates": [round(a1_p, 3), round(a2_p, 3), round(a3_p, 3)],
            "clutch_rate": round(clutch_rate, 4),
            "avg_norm_hp_loss": round(avg_norm_loss, 4),
            "avg_elite_hp_loss": round(avg_elite_loss, 4),
            "avg_boss_win_hp": round(avg_boss_hp, 4),
            "mean_ortho_rho": round(mean_rho, 3),
            "avg_turns_normal": round(avg_t_norm, 2),
            "avg_turns_elite": round(avg_t_elite, 2),
            "avg_turns_boss": round(avg_t_boss, 2),
            "clunk_rate": round(clunk_rate, 4),
            "self_hp_ratio": round(self_hp_ratio, 4),
            "act_peak_outputs": [round(p_a1, 1), round(p_a2, 1), round(p_a3, 1)],
            "act_peak_plays": [round(pp_a1, 2), round(pp_a2, 2), round(pp_a3, 2)],
        },
        "sample_diaries": sample_diaries,
        "path_clusters": path_clusters,
        "top_cinderella": [
            {"id": c, "name": meta.get(c, {}).get("name", c), "med": round(m, 2), "p90": round(p9, 2)}
            for c, m, p9 in sorted(cinderella_cards, key=lambda x: x[2] - x[1], reverse=True)[:15]
        ],
        "top_auto_pick_suspects": [
            {"id": c, "name": meta.get(c, {}).get("name", c), "med": round(m, 2), "pos_ratio": round(pr, 2)}
            for c, m, pr in sorted(auto_pick_cards, key=lambda x: x[1], reverse=True)[:15]
        ],
        "top_dead_suspects": [
            {"id": c, "name": meta.get(c, {}).get("name", c), "med": round(m, 2), "p90": round(p9, 2)}
            for c, m, p9 in sorted(dead_cards, key=lambda x: x[1])[:15]
        ],
    }

    json_path = os.path.join(args.out_dir, f"fun_eval_{args.label}.json")
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=2)

    # 输出可读 Markdown 诊断报告
    md_lines = [
        f"# 10 维科学好玩度模拟评估报告（Fun-O-Meter）— `{args.label}`",
        "",
        f"- **评测卡池**：`{args.pool}`（有效候选卡 `{len(meta)}` 张，16 核汇总 `{len(paths)}` 分片）",
        f"- **综合好玩度总分**：**`{total_fun_score} / 100`**",
        "",
        "## 零、真人体感 6 项核心体检（对标《杀戮尖塔 2》黄金基准）",
        "| 体验维度 | 实测数据 | 体检判读 |",
        "| :--- | :--- | :--- |",
        f"| **战斗节奏（平均回合数）** | 普通 **{avg_t_norm:.1f}** 回合 / 精英 **{avg_t_elite:.1f}** 回合 / Boss **{avg_t_boss:.1f}** 回合 | 目标普通 3.5~5.5 回合，越拖越累 |",
        f"| **卡手受虐率（Clunk）** | 卡手回合占比 **{clunk_rate*100:.1f}%**（剩余能量≥1却打不出牌） | 目标 ≤ STS2，越低越顺手 |",
        f"| **自伤割肉占比** | 自伤占总扣血 **{self_hp_ratio*100:.1f}%** | 过高则打起来像纯受虐 |",
        f"| **爽点波峰成长曲线** | 单回合爆发：Act1 **{p_a1:.1f}** → Act2 **{p_a2:.1f}** → Act3 **{p_a3:.1f}**（连打张数 {pp_a1:.1f}→{pp_a2:.1f}→{pp_a3:.1f}） | 必须有明显成长跃迁高光 |",
        f"| **爬塔健康胜率与险胜感** | 三幕通关 **{norm_clear_rate*100:.1f}%**（普通掉血 {avg_norm_loss*100:.1f}% / 精英 {avg_elite_loss*100:.1f}% / Boss余血 {avg_boss_hp*100:.1f}%） | 不折磨且保持勉强过关紧张感 |",
        f"| **反固化与零废卡** | 冻结 Act1 通关 **{frozen_clear_rate*100:.1f}%**，坏死卡 **{len(dead_cards)}** 张，万金油 **{len(auto_pick_cards)}** 张 | 必须一路持续调牌、无垃圾无超模 |",
        "",
        "## 一、10 维数值雷达成绩单",
        "| 维度 | 得分 (0~100) | 原始模拟实测数值 |",
        "| :--- | :---: | :--- |",
        f"| ① 相变联动跨度 | **{scores['M1_相变联动跨度']}** | 构筑胜率 {w_draft*100:.1f}% vs 随机 {w_rand*100:.1f}%（Δ={phase_gain*100:+.1f}%），中位爆发倍率 {burst_med:.2f}× |",
        f"| ② 灰姑娘反转惊喜 | **{scores['M2_灰姑娘反转惊喜']}** | 反转卡占比 {cinderella_rate*100:.1f}%（{len(cinderella_cards)}/{tested_cards}），万金油超模嫌疑 {auto_pick_rate*100:.1f}%（{len(auto_pick_cards)} 张） |",
        f"| ③ 战术操作纵深 | **{scores['M3_战术操作纵深']}** | 前瞻 AI {w_draft*100:.1f}% vs 贪心 AI {w_greedy*100:.1f}%（Δ={agency_gap*100:+.1f}%） |",
        f"| ④ 罗马大道路径数 | **{scores['M4_罗马大道路径数']}** | 8 维物理破局有效路径数 **N_eff = {n_eff_paths:.2f}**（基于 {len(winning_sigs)} 套通关卡组） |",
        f"| ⑤ 跨轴意外桥接率 | **{scores['M5_跨轴意外桥接率']}** | Top120 强联动零共享标签={cross_bridge_rate*100:.1f}%，跨攻/技/能类型={cross_type_rate*100:.1f}% |",
        f"| ⑥ 白卡多栖与覆盖 | **{scores['M6_白卡多栖与覆盖']}** | 白卡均兼容 {multi_home_deg:.2f} 条罗马大道，全池生态覆盖率 {viable_coverage*100:.1f}% |",
        f"| ⑦ 勉强过关心流 | **{scores['M7_勉强过关心流']}** | 三幕通关率 {norm_clear_rate*100:.1f}%，刀尖险胜战占比 {clutch_rate*100:.1f}%（普通掉血 {avg_norm_loss*100:.1f}% / 精英 {avg_elite_loss*100:.1f}% / Boss胜余血 {avg_boss_hp*100:.1f}%） |",
        f"| ⑧ 反固化持续调牌 | **{scores['M8_反固化持续调牌']}** | 冻结 Act1 通关率 **{frozen_clear_rate*100:.1f}%**；三幕拿牌率 Act1={a1_p*100:.0f}% / Act2={a2_p*100:.0f}% / Act3={a3_p*100:.0f}% |",
        f"| ⑨ 考题切换正交度 | **{scores['M9_考题切换正交度']}** | 4 道异构考题平均胜率相关系数 ρ = {mean_rho:.3f} |",
        f"| ⑩ 次优解拼凑韧性 | **{scores['M10_次优解拼凑韧性']}** | 禁 Top-1 最优解后通关率 {subopt_clear_rate*100:.1f}%（保留率 {subopt_ratio*100:.0f}%） |",
        "",
        "## 二、物理破局「罗马大道」涌现分布",
    ]
    for cl in path_clusters:
        md_lines.append(f"- 路径 #{cl['cluster']}: **{cl['signature']}** — {cl['count']} 套 ({cl['pct']:.1f}%)")

    md_lines.append("\n## 三、Top 10「灰姑娘惊喜反转卡」（平时低抓位，对口卡组起飞）")
    for it in summary["top_cinderella"][:10]:
        md_lines.append(f"- `{it['id']}` **{it['name']}**：中位增益 `{it['med']:+.1f}` → 对口 P90 飙升 **`{it['p90']:+.1f}`**")

    md_lines.append("\n## 四、万金油超模卡嫌疑（需警惕：任意卡组无脑拿都强）")
    if not summary["top_auto_pick_suspects"]:
        md_lines.append("- 无明显无脑万金油超模卡。")
    else:
        for it in summary["top_auto_pick_suspects"][:10]:
            md_lines.append(f"- `{it['id']}` **{it['name']}**：中位增益 `{it['med']:+.1f}`，正增益卡组占比 `{it['pos_ratio']*100:.0f}%`")

    md_lines.append("\n## 五、疑似低效/坏死废卡嫌疑（需增强或补搭档）")
    if not summary["top_dead_suspects"]:
        md_lines.append("- 无明显坏死卡。")
    else:
        for it in summary["top_dead_suspects"][:10]:
            md_lines.append(f"- `{it['id']}` **{it['name']}**：中位增益 `{it['med']:+.1f}`，P90 仅 `{it['p90']:+.1f}`")

    md_lines.append("\n## 六、AI 完整三幕试玩日记抽样（逐局真人感复盘）")
    for idx_d, dr in enumerate(sample_diaries, 1):
        status_txt = "通关" if dr.get("cleared") else f"止步(胜{dr.get('wins',0)}场)"
        md_lines.append(f"### 试玩局 #{idx_d}（{status_txt} · 终局血量 `{dr.get('final_hp','')}` · 种子 `{dr.get('seed',0)}`）")
        md_lines.append(f"- **最高光回合**：{dr.get('highlight', '无')}")
        md_lines.append(f"- **一路拼凑抓牌**：{dr.get('picks', '无')}")
        md_lines.append(f"- **三幕战况脉络**：{dr.get('battles', '无')}")

    md_path = os.path.join(args.out_dir, f"fun_eval_{args.label}.md")
    with open(md_path, "w", encoding="utf-8") as f:
        f.write("\n".join(md_lines) + "\n")
    print(f"[merge_fun_report] 总分={total_fun_score}/100 -> {md_path}")


if __name__ == "__main__":
    main()
