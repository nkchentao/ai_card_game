#!/usr/bin/env python3
"""
Phase 5.1 多核真战斗引擎仿真分片聚合器 & 报告生成器：
- 合并全部 Godot 4.3 无头真战分片 JSON（16 张牌 = 3打击 + 3防御 + 10构筑牌，每回合基础抽 4 张，
  实打第三幕三骑士 + 第三幕永世沙漏 + 第一幕仪式兽三大经典标杆战）；
- 基于真实存活胜率 + 剩余血量占比 + 通关回合数综合实战分，计算每张牌的真实 Top-5 协同聚类；
- 更新 game/data/card_synergy_clusters.json（100% 兼容 CardSynergyService，硬校验 6 角色 2 张初始白卡）；
- 自动生成升级版 MD / CSV / 手机交互网页报告 tools/synergy_report.html（含三场分项胜率、残血、回合数）。
"""
from __future__ import annotations

import csv
import glob
import html
import json
import math
import sys
from pathlib import Path


BENCH_ORDER = ["knights", "aeonglass", "ceremonial_beast"]
BENCH_CN = {
    "knights": "三骑士(群怪)",
    "aeonglass": "永世沙漏(状态)",
    "ceremonial_beast": "仪式兽(速杀)",
}
RAR_CN = {
    "common": "白卡",
    "uncommon": "蓝卡",
    "rare": "金卡",
    "ancient": "远古金",
}
TYPE_CN = {
    "attack": "攻击",
    "skill": "技能",
    "power": "能力",
}


def load_card_meta(repo_root: Path) -> dict[str, dict]:
    meta: dict[str, dict] = {}
    for fname, pool_cn in [("cards_ironclad.json", "铁甲战士"), ("cards_silent.json", "静默猎手")]:
        data = json.loads((repo_root / "game/data" / fname).read_text(encoding="utf-8"))
        for c in data.get("cards", []):
            cid = str(c.get("id", ""))
            if not cid or cid in meta:
                continue
            meta[cid] = {
                "id": cid,
                "name": str(c.get("name", cid)),
                "pool": pool_cn,
                "pool_id": "ironclad" if pool_cn == "铁甲战士" else "silent",
                "type": str(c.get("type", "skill")),
                "type_cn": TYPE_CN.get(str(c.get("type", "")), str(c.get("type", ""))),
                "rarity": str(c.get("rarity", "common")),
                "rarity_cn": RAR_CN.get(str(c.get("rarity", "common")), str(c.get("rarity", ""))),
                "cost": int(c.get("cost", 1)),
                "tags": list(c.get("mechanic_tags", [])),
            }
    return meta


def main() -> int:
    repo_root = Path(__file__).resolve().parent.parent
    card_meta = load_card_meta(repo_root)
    existing_cluster_path = repo_root / "game/data/card_synergy_clusters.json"
    existing_data = json.loads(existing_cluster_path.read_text(encoding="utf-8"))
    roles = existing_data.get("roles", [])
    default_role_id = str(roles[0]["id"]) if roles else "cinder_breaker"
    role_name_by_id = {str(r["id"]): str(r["name"]) for r in roles}

    # 支持 --refresh-reports：直接基于现有 card_synergy_clusters.json 重新生成 MD / CSV / 交互 HTML 总表
    if len(sys.argv) > 1 and sys.argv[1] == "--refresh-reports":
        write_reports(repo_root, existing_data, card_meta, role_name_by_id)
        return 0

    shard_pattern = sys.argv[1] if len(sys.argv) > 1 else "/tmp/sim_shard_*.json"
    shard_paths = sorted(glob.glob(shard_pattern))
    if not shard_paths:
        print(f"[merge] 未找到仿真分片文件: {shard_pattern}", file=sys.stderr)
        return 1

    existing_macro_map = {
        cid: str(v.get("macro_cluster", default_role_id))
        for cid, v in existing_data.get("card_clusters", {}).items()
    }

    # 聚合全部多核分片
    pool_ids: list[str] = []
    total_decks = 0
    total_battles = 0
    total_elapsed_ms = 0
    base_turn_draw = 4
    deck_size = 16

    bench_tot = {b: {"n": 0, "wins": 0, "score": 0.0, "hp_pct": 0.0, "win_turns": 0} for b in BENCH_ORDER}
    card_agg: dict[str, dict] = {}
    pair_agg: dict[tuple[str, str], list[float]] = {}  # (id1, id2) -> [n, wins_sum, score_sum]

    for sp in shard_paths:
        raw = json.loads(Path(sp).read_text(encoding="utf-8"))
        m = raw.get("meta", {})
        total_decks += int(m.get("decks_simulated", 0))
        total_battles += int(m.get("battles_simulated", 0))
        total_elapsed_ms = max(total_elapsed_ms, int(m.get("elapsed_ms", 0)))
        base_turn_draw = int(m.get("base_turn_draw", 4))
        deck_size = int(m.get("deck_size", 16))

        s_pool_ids = [str(x) for x in raw.get("pool_ids", [])]
        if not pool_ids:
            pool_ids = s_pool_ids

        for b in BENCH_ORDER:
            rb = raw.get("benchmarks", {}).get(b, {})
            bench_tot[b]["n"] += int(rb.get("n", 0))
            bench_tot[b]["wins"] += int(rb.get("wins", 0))
            bench_tot[b]["score"] += float(rb.get("score", 0.0))
            bench_tot[b]["hp_pct"] += float(rb.get("hp_pct", 0.0))
            bench_tot[b]["win_turns"] += int(rb.get("win_turns", 0))

        for cs in raw.get("card_stats", []):
            cid = str(cs["id"])
            if cid not in card_agg:
                card_agg[cid] = {
                    "n": 0,
                    "wins": 0,
                    "score": 0.0,
                    "hp_pct": 0.0,
                    "win_turns": 0,
                    "b_wins": {b: 0 for b in BENCH_ORDER},
                    "b_score": {b: 0.0 for b in BENCH_ORDER},
                    "b_hp": {b: 0.0 for b in BENCH_ORDER},
                    "b_turns": {b: 0 for b in BENCH_ORDER},
                }
            dst = card_agg[cid]
            dst["n"] += int(cs.get("n", 0))
            dst["wins"] += int(cs.get("wins", 0))
            dst["score"] += float(cs.get("score", 0.0))
            dst["hp_pct"] += float(cs.get("hp_pct", 0.0))
            dst["win_turns"] += int(cs.get("win_turns", 0))
            for b in BENCH_ORDER:
                dst["b_wins"][b] += int(cs.get("b_wins", {}).get(b, 0))
                dst["b_score"][b] += float(cs.get("b_score", {}).get(b, 0.0))
                dst["b_hp"][b] += float(cs.get("b_hp", {}).get(b, 0.0))
                dst["b_turns"][b] += int(cs.get("b_turns", {}).get(b, 0))

        p_n = raw.get("pair_n", {})
        p_w = raw.get("pair_wins", {})
        p_s = raw.get("pair_score", {})
        for key_str, cnt_val in p_n.items():
            a_i, b_i = (int(x) for x in key_str.split(":"))
            id_a = s_pool_ids[a_i]
            id_b = s_pool_ids[b_i]
            pkey = (id_a, id_b) if id_a < id_b else (id_b, id_a)
            slot = pair_agg.get(pkey)
            if slot is None:
                slot = [0.0, 0.0, 0.0]
                pair_agg[pkey] = slot
            slot[0] += float(cnt_val)
            slot[1] += float(p_w.get(key_str, 0.0))
            slot[2] += float(p_s.get(key_str, 0.0))

    print(
        f"[merge] 已合并 {len(shard_paths)} 个分片: {total_decks} 套 16 张卡组 / {total_battles} 场 Godot 真引擎战斗 "
        f"(每回合抽 {base_turn_draw} 张，最长单核耗时 {total_elapsed_ms/1000:.1f}s)"
    )

    # 输出三大标杆战全局统计
    bench_summary = {}
    for b in BENCH_ORDER:
        bt = bench_tot[b]
        n = max(1, bt["n"])
        w = bt["wins"]
        bench_summary[b] = {
            "name": BENCH_CN[b],
            "battles": bt["n"],
            "win_rate": round(w / n, 4),
            "avg_score": round(bt["score"] / n, 2),
            "avg_hp_pct": round(bt["hp_pct"] / n, 4),
            "avg_win_turns": round(bt["win_turns"] / w, 2) if w > 0 else 0.0,
        }
        print(
            f"  标杆战 {BENCH_CN[b]:12s}: 胜率={w/n*100:5.1f}% | 平均实战分={bt['score']/n:5.1f} | "
            f"平均残血={bt['hp_pct']/n*100:4.1f}% | 胜局均回合={bench_summary[b]['avg_win_turns']:.1f}"
        )

    # 单变体统计均值（兼容 168 基础牌或 336 含升级版 "+" 变体）
    var_avg_wr: dict[str, float] = {}
    var_avg_score: dict[str, float] = {}
    var_avg_hp: dict[str, float] = {}
    var_avg_turns: dict[str, float] = {}
    var_bench_metrics: dict[str, dict] = {}

    base_ids_set: set[str] = set()
    has_upgraded_variants = False
    for vid in pool_ids:
        if vid.endswith("+"):
            has_upgraded_variants = True
            base_ids_set.add(vid[:-1])
        else:
            base_ids_set.add(vid)
        cs = card_agg[vid]
        n = max(1, cs["n"])
        n_fights = n * len(BENCH_ORDER)
        wr = cs["wins"] / n_fights
        sc = cs["score"] / n
        hp = cs["hp_pct"] / n_fights
        turns = (cs["win_turns"] / cs["wins"]) if cs["wins"] > 0 else 0.0
        var_avg_wr[vid] = wr
        var_avg_score[vid] = sc
        var_avg_hp[vid] = hp
        var_avg_turns[vid] = turns
        bm = {}
        for b in BENCH_ORDER:
            bw = cs["b_wins"][b]
            bm[b] = {
                "wr": round(bw / n, 4),
                "score": round(cs["b_score"][b] / n, 2),
                "hp": round(cs["b_hp"][b] / n, 4),
                "turns": round(cs["b_turns"][b] / bw, 2) if bw > 0 else 0.0,
            }
        var_bench_metrics[vid] = bm

    base_ids = sorted(base_ids_set)

    # 经验贝叶斯平滑计算每对变体 (va, vb) 的真战相关性分，
    # 再对任意两张基础牌 (A, B) 严格取 4 组形态组合的最大值：
    #   Synergy(A, B) = max(S(A, B), S(A+, B), S(A, B+), S(A+, B+))
    PRIOR_K = 10.0

    def calc_variant_pair_synergy(va: str, vb: str, base_a: str, base_b: str) -> tuple[float, int, float]:
        pkey = (va, vb) if va < vb else (vb, va)
        slot = pair_agg.get(pkey)
        sc_a = var_avg_score.get(va, 30.0)
        sc_b = var_avg_score.get(vb, 30.0)
        wr_a = var_avg_wr.get(va, 0.3)
        wr_b = var_avg_wr.get(vb, 0.3)
        exp_sc = 0.5 * (sc_a + sc_b)
        exp_wr = 0.5 * (wr_a + wr_b)
        m_a = card_meta.get(base_a, {})
        m_b = card_meta.get(base_b, {})
        shared_tags = len((set(m_a.get("tags", [])) & set(m_b.get("tags", []))) - {"common"})
        if slot is not None and slot[0] > 0:
            pn, pw, ps = slot[0], slot[1], slot[2]
            smooth_sc = (ps + PRIOR_K * exp_sc) / (pn + PRIOR_K)
            smooth_wr = (pw + PRIOR_K * exp_wr) / (pn + PRIOR_K)
            sc_lift = (smooth_sc - exp_sc) / 10.0
            wr_lift = smooth_wr - exp_wr
            syn = sc_lift * 1.30 + wr_lift * 3.20 + min(0.16, shared_tags * 0.08)
            return syn, int(pn), smooth_sc
        return (shared_tags * 0.06 if shared_tags > 0 else -9.0), 0, exp_sc

    card_clusters_out: dict[str, dict] = {}

    for cid in base_ids:
        v_base = cid
        v_upg = cid + "+"
        has_u = v_upg in card_agg

        # 合并基础版与升级版总出场数据作为本卡总体展示，同时保留未升级/升级独立胜率
        cs_b = card_agg.get(v_base)
        cs_u = card_agg.get(v_upg) if has_u else None
        tot_n = (cs_b["n"] if cs_b else 0) + (cs_u["n"] if cs_u else 0)
        tot_wins = (cs_b["wins"] if cs_b else 0) + (cs_u["wins"] if cs_u else 0)
        tot_score = (cs_b["score"] if cs_b else 0.0) + (cs_u["score"] if cs_u else 0.0)
        tot_hp = (cs_b["hp_pct"] if cs_b else 0.0) + (cs_u["hp_pct"] if cs_u else 0.0)
        tot_wturns = (cs_b["win_turns"] if cs_b else 0) + (cs_u["win_turns"] if cs_u else 0)
        n_safe = max(1, tot_n)
        n_fights = n_safe * len(BENCH_ORDER)

        wr_all = tot_wins / n_fights
        sc_all = tot_score / n_safe
        hp_all = tot_hp / n_fights
        turns_all = (tot_wturns / tot_wins) if tot_wins > 0 else 0.0

        bm_all = {}
        for b in BENCH_ORDER:
            bw = (cs_b["b_wins"][b] if cs_b else 0) + (cs_u["b_wins"][b] if cs_u else 0)
            bsc = (cs_b["b_score"][b] if cs_b else 0.0) + (cs_u["b_score"][b] if cs_u else 0.0)
            bhp = (cs_b["b_hp"][b] if cs_b else 0.0) + (cs_u["b_hp"][b] if cs_u else 0.0)
            btu = (cs_b["b_turns"][b] if cs_b else 0) + (cs_u["b_turns"][b] if cs_u else 0)
            bm_all[b] = {
                "wr": round(bw / n_safe, 4),
                "score": round(bsc / n_safe, 2),
                "hp": round(bhp / n_safe, 4),
                "turns": round(btu / bw, 2) if bw > 0 else 0.0,
            }

        cands: list[tuple[float, str, int, float, str]] = []
        a_vars = [v_base, v_upg] if has_u else [v_base]
        for other in base_ids:
            if other == cid:
                continue
            b_vars = [other, other + "+"] if (other + "+") in card_agg else [other]
            best_syn = -999.0
            best_pn = 0
            best_ssc = 0.0
            best_mode = "00"
            for va in a_vars:
                for vb in b_vars:
                    syn, pn, ssc = calc_variant_pair_synergy(va, vb, cid, other)
                    if syn > best_syn or (syn == best_syn and pn > best_pn):
                        best_syn = syn
                        best_pn = pn
                        best_ssc = ssc
                        best_mode = ("+" if va.endswith("+") else "") + "|" + ("+" if vb.endswith("+") else "")
            if best_syn > -8.0:
                cands.append((best_syn, other, best_pn, best_ssc, best_mode))

        cands.sort(key=lambda x: (-x[0], -x[2], x[1]))
        top5 = []
        for syn, oid, pn, _ssc, bmode in cands[:5]:
            top5.append({
                "id": oid,
                "score": round(max(0.01, syn + 0.50), 3),
                "raw_lift": round(syn, 3),
                "co_occur": pn,
                "best_variant_pair": bmode,
            })

        # 依据真实 Top-5 协同伙伴的宏观归属做社区投票细化（保留 6 位角色稳定映射，同时尊重真实实战社区）
        macro_votes: dict[str, float] = {}
        orig_mc = existing_macro_map.get(cid, default_role_id)
        macro_votes[orig_mc] = 1.6
        for item in top5:
            omc = existing_macro_map.get(item["id"], orig_mc)
            macro_votes[omc] = macro_votes.get(omc, 0.0) + max(0.2, float(item["score"]))
        best_mc = max(macro_votes.items(), key=lambda kv: (kv[1], kv[0]))[0]

        card_clusters_out[cid] = {
            "macro_cluster": best_mc,
            "win_rate": round(wr_all, 4),
            "base_win_rate": round(var_avg_wr.get(v_base, wr_all), 4),
            "upgraded_win_rate": round(var_avg_wr.get(v_upg, wr_all), 4) if has_u else round(wr_all, 4),
            "battle_score": round(sc_all, 2),
            "base_battle_score": round(var_avg_score.get(v_base, sc_all), 2),
            "upgraded_battle_score": round(var_avg_score.get(v_upg, sc_all), 2) if has_u else round(sc_all, 2),
            "avg_hp_pct": round(hp_all, 4),
            "avg_win_turns": round(turns_all, 2),
            "appearances": int(tot_n),
            "bench_stats": bm_all,
            "top_synergy": top5,
        }

    # 硬校验 6 位角色专属白卡约束
    for role in roles:
        for sid in role.get("signature_cards", []):
            if card_meta.get(sid, {}).get("rarity") != "common":
                print(f"[FATAL] 角色 {role['id']} 专属卡 {sid} 不是 common 白卡！", file=sys.stderr)
                return 1

    # 写出更新后的 game/data/card_synergy_clusters.json
    final_json = {
        "schema_version": "5.6",
        "simulation_meta": {
            "method": "godot_4_3_real_combat_engine_upgraded_max4_synergy_simulation" if has_upgraded_variants else "godot_4_3_real_combat_engine_benchmark_simulation",
            "includes_upgraded_variants": has_upgraded_variants,
            "pair_aggregation_rule": "max(A_B, A+_B, A_B+, A+_B+)",
            "simulated_decks": total_decks,
            "simulated_matches": total_battles,
            "deck_recipe": "3_strike + 3_defend + 10_constructed(base_or_upgraded) = 16_cards",
            "base_turn_draw": base_turn_draw,
            "indexed_non_basic_cards": len(base_ids),
            "simulated_card_variants": len(pool_ids),
            "small_cluster_min_size": 10,
            "card_top_cluster_limit": 5,
            "benchmarks": bench_summary,
        },
        "roles": roles,
        "card_clusters": card_clusters_out,
    }
    existing_cluster_path.write_text(json.dumps(final_json, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"[merge] 已更新 {existing_cluster_path} ({len(base_ids)} 张基础牌 / {len(pool_ids)} 个模拟变体，4形态取最大值相关性)")

    # 生成升级版 MD / CSV / HTML 手机交互报告（包含三场标杆战真实分项数据！）
    write_reports(repo_root, final_json, card_meta, role_name_by_id)
    return 0


def write_reports(repo_root: Path, data: dict, card_meta: dict[str, dict], role_name_by_id: dict[str, str]) -> None:
    meta = data["simulation_meta"]
    bench = meta["benchmarks"]
    roles = data["roles"]
    clusters = data["card_clusters"]

    mc_counts: dict[str, int] = {}
    for v in clusters.values():
        mc = v["macro_cluster"]
        mc_counts[mc] = mc_counts.get(mc, 0) + 1

    # 按综合实战分降序排列
    rows_sorted = sorted(
        clusters.items(),
        key=lambda kv: (-float(kv[1]["battle_score"]), -float(kv[1]["win_rate"]), kv[0]),
    )

    def fmt_top(top_list: list[dict]) -> str:
        parts = []
        for it in top_list:
            nm = card_meta.get(it["id"], {}).get("name", it["id"])
            bmode = str(it.get("best_variant_pair", ""))
            other_plus = "+" if bmode.endswith("+") else ""
            lift = float(it.get("raw_lift", 0.0))
            sign = "+" if lift >= 0 else ""
            parts.append(f"{nm}{other_plus}({sign}{lift:.2f})")
        return " / ".join(parts)

    # 1. Markdown 报告
    md_lines = [
        "# 尖塔构筑者 · Godot 4.3 真战斗引擎实战胜率相关性与聚类总表（v2 真实实战版）",
        "",
        f"> **真实仿真规格**：驱动游戏本体 **Godot 4.3 `CombatController` + 四层全流派战术 AI**，共实打 **{meta['simulated_decks']} 套 16 张卡组（3 打击 + 3 防御 + 10 构筑牌）× 3 场经典标杆战 = {meta['simulated_matches']} 场真实战斗**（每回合基础仅抽 **{meta['base_turn_draw']} 张**，3 能量，80 血，难度 3 标准）。",
        "",
        "## 一、三大经典标杆实战全局基准表现",
        "",
        "| 标杆遭遇战 | 考核维度 | 实打场次 | 全局胜率 | 平均实战分(0~100) | 平均残血 | 胜局平均回合 |",
        "| :--- | :--- | :---: | :---: | :---: | :---: | :---: |",
        f"| **第三幕 · 三骑士** | 群怪 AOE / 多目标转火 / 抗降级与虚无 | {bench['knights']['battles']} | **{bench['knights']['win_rate']*100:.1f}%** | {bench['knights']['avg_score']:.1f} | {bench['knights']['avg_hp_pct']*100:.1f}% | {bench['knights']['avg_win_turns']:.1f} 回合 |",
        f"| **第三幕 · 永世沙漏** | 持续塞灼伤状态牌 / 消耗与过牌抗污染 | {bench['aeonglass']['battles']} | **{bench['aeonglass']['win_rate']*100:.1f}%** | {bench['aeonglass']['avg_score']:.1f} | {bench['aeonglass']['avg_hp_pct']*100:.1f}% | {bench['aeonglass']['avg_win_turns']:.1f} 回合 |",
        f"| **第一幕 · 仪式兽** | 攻击滚雪球叠力量 / 极限速杀竞速 | {bench['ceremonial_beast']['battles']} | **{bench['ceremonial_beast']['win_rate']*100:.1f}%** | {bench['ceremonial_beast']['avg_score']:.1f} | {bench['ceremonial_beast']['avg_hp_pct']*100:.1f}% | {bench['ceremonial_beast']['avg_win_turns']:.1f} 回合 |",
        "",
        "## 二、6 大宏观聚类角色总表（4打击 + 4防御 + 2张纯白卡）",
        "",
        "| 角色名 | 流派定位 | 宏观聚类牌数 | 初始代表性白卡 |",
        "| :--- | :--- | :---: | :--- |",
    ]
    for r in roles:
        s_names = [card_meta.get(sid, {}).get("name", sid) for sid in r.get("signature_cards", [])]
        md_lines.append(
            f"| **{r['name']}** | {r['playstyle']} | {mc_counts.get(r['id'], 0)} 张 | "
            + " + ".join(f"{n}（白）" for n in s_names)
            + " |"
        )

    md_lines += [
        "",
        "## 三、全 168 张卡牌真实战绩与 Top-5 胜率协同总表（按综合实战分降序）",
        "",
        "| # | 卡牌名称 | Top-5 关联胜率最高卡牌（实战Lift） | 归属角色 | 综合分 | 三战胜率 | 仪式兽 | 三骑士 | 沙漏 | 均残血 | 均回合 |",
        "| :---: | :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |",
    ]

    # 2. CSV 报告
    csv_path = repo_root / "docs/data_tables/card_synergy_report.csv"
    html_records = []

    with csv_path.open("w", encoding="utf-8-sig", newline="") as cf:
        writer = csv.writer(cf)
        writer.writerow([
            "排名", "卡牌ID", "卡牌名称", "职业", "类型", "稀有度", "归属宏观角色",
            "综合实战分", "三战总胜率", "三骑士胜率", "永世沙漏胜率", "仪式兽胜率",
            "平均残血", "胜局平均回合", "采样次数", "Top5真战协同伙伴(实战Lift)"
        ])
        for rank, (cid, cv) in enumerate(rows_sorted, start=1):
            cm = card_meta.get(cid, {})
            nm = cm.get("name", cid)
            pl = cm.get("pool", "-")
            tp = cm.get("type_cn", "-")
            rr = cm.get("rarity", "common")
            rr_cn = cm.get("rarity_cn", rr)
            mc_id = cv["macro_cluster"]
            mc_nm = role_name_by_id.get(mc_id, mc_id)
            bs = cv["bench_stats"]
            top_txt = fmt_top(cv["top_synergy"])
            turns_str = f"{cv['avg_win_turns']:.1f}" if cv["avg_win_turns"] > 0 else "-"

            md_lines.append(
                f"| {rank} | **{nm}** ({rr_cn}) | {top_txt} | {mc_nm} | **{cv['battle_score']:.1f}** | "
                f"{cv['win_rate']*100:.1f}% | {bs['ceremonial_beast']['wr']*100:.1f}% | {bs['knights']['wr']*100:.1f}% | "
                f"{bs['aeonglass']['wr']*100:.1f}% | {cv['avg_hp_pct']*100:.1f}% | {turns_str} |"
            )
            writer.writerow([
                rank, cid, nm, pl, tp, rr_cn, mc_nm,
                f"{cv['battle_score']:.1f}", f"{cv['win_rate']*100:.1f}%",
                f"{bs['knights']['wr']*100:.1f}%", f"{bs['aeonglass']['wr']*100:.1f}%",
                f"{bs['ceremonial_beast']['wr']*100:.1f}%", f"{cv['avg_hp_pct']*100:.1f}%",
                turns_str, cv["appearances"], top_txt
            ])
            html_records.append({
                "idx": rank, "id": cid, "name": nm, "pool": pl, "type": tp,
                "rar": rr, "rar_cn": rr_cn, "mc_id": mc_id, "mc": mc_nm,
                "score": round(cv["battle_score"], 1),
                "wr": round(cv["win_rate"] * 100.0, 1),
                "wr_base": round(cv.get("base_win_rate", cv["win_rate"]) * 100.0, 1),
                "wr_upg": round(cv.get("upgraded_win_rate", cv["win_rate"]) * 100.0, 1),
                "wr_k": round(bs["knights"]["wr"] * 100.0, 1),
                "wr_a": round(bs["aeonglass"]["wr"] * 100.0, 1),
                "wr_c": round(bs["ceremonial_beast"]["wr"] * 100.0, 1),
                "hp": round(cv["avg_hp_pct"] * 100.0, 1),
                "turns": round(cv["avg_win_turns"], 1),
                "n": cv["appearances"],
                "top": top_txt,
            })

    (repo_root / "docs/data_tables/card_synergy_report.md").write_text("\n".join(md_lines) + "\n", encoding="utf-8")

    # 3. 手机交互 HTML 网页报告（支持按综合分/总胜率/三骑士/沙漏/仪式兽/残血/回合排序！）
    role_cards_html = []
    role_opts_html = ['<option value="">全部 6 大角色</option>']
    for r in roles:
        s_names = [card_meta.get(sid, {}).get("name", sid) for sid in r.get("signature_cards", [])]
        sig_str = " + ".join(f"<b>{html.escape(n)}</b>(白)" for n in s_names)
        col = html.escape(str(r.get("theme_color", "#eab308")))
        rid = html.escape(str(r["id"]))
        rnm = html.escape(str(r["name"]))
        rst = html.escape(str(r.get("playstyle", "")))
        role_cards_html.append(
            f'<div class="rcard" style="border-color:{col}" data-mc="{rid}" onclick="filterRole(\'{rid}\', this)">'
            f'<div class="rtitle">{rnm}（{mc_counts.get(r["id"], 0)}张）</div>'
            f'<div class="rsub" style="color:{col}">{rst}</div>'
            f'<div class="rsig">初始牌：4打击 + 4防御 + {sig_str}</div></div>'
        )
        role_opts_html.append(f'<option value="{rid}">{rnm}</option>')

    html_doc = f"""<!DOCTYPE html>
<html lang="zh-CN"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>尖塔构筑者 · 真战斗引擎实战胜率相关性总表</title>
<style>
body{{margin:0;background:#0b1120;color:#e2e8f0;font-family:-apple-system,BlinkMacSystemFont,'PingFang SC','Microsoft YaHei',sans-serif;line-height:1.5;}}
.wrap{{max-width:1380px;margin:0 auto;padding:16px 14px 48px;}}
h1{{color:#fef3c7;margin:6px 0 6px;font-size:23px;}} h2{{color:#fde68a;font-size:17px;margin:20px 0 10px;border-left:4px solid #eab308;padding-left:10px;}}
.note{{background:#111c33;border:1px solid #334155;border-radius:10px;padding:12px 14px;color:#cbd5e1;font-size:13px;margin-bottom:14px;}}
.bgrid{{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:10px;margin-bottom:16px;}}
.bcard{{background:#0f1b30;border:1px solid #475569;border-radius:10px;padding:11px 14px;}}
.btitle{{font-weight:700;color:#fde047;font-size:15px;margin-bottom:4px;}} .bstat{{font-size:13px;color:#cbd5e1;}}
.roles{{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:10px;margin-bottom:16px;}}
.rcard{{background:#111c33;border:2px solid #334155;border-radius:10px;padding:10px 12px;cursor:pointer;transition:.15s;}}
.rcard:hover,.rcard.active{{transform:translateY(-2px);box-shadow:0 4px 16px rgba(0,0,0,.45);}}
.rtitle{{font-weight:700;color:#fef3c7;font-size:14px;}} .rsub{{font-size:12px;margin:2px 0 4px;}} .rsig{{font-size:12px;color:#94a3b8;}}
.bar{{display:flex;flex-wrap:wrap;gap:8px;margin-bottom:12px;align-items:center;}}
input,select,button{{background:#1e293b;color:#f8fafc;border:1px solid #475569;border-radius:8px;padding:8px 10px;font-size:13px;}}
input{{flex:1;min-width:180px;}} button{{cursor:pointer;font-weight:600;}} button.primary{{background:#b91c1c;border-color:#fde047;}}
button.blue{{background:#0369a1;border-color:#38bdf8;}} button:hover{{filter:brightness(1.15);}}
.tbl-wrap{{overflow-x:auto;border:1px solid #334155;border-radius:10px;background:#0f172a;}}
table{{width:100%;border-collapse:collapse;font-size:13px;}}
th,td{{padding:9px 8px;border-bottom:1px solid #1e293b;text-align:left;vertical-align:top;}}
th{{background:#1e293b;color:#fef3c7;position:sticky;top:0;cursor:pointer;user-select:none;white-space:nowrap;}}
tr:hover td{{background:#162238;}}
.cname{{font-weight:700;color:#fffbeb;font-size:14px;white-space:nowrap;}}
.cmeta{{font-size:11px;color:#94a3b8;margin-top:3px;white-space:nowrap;}}
.tag{{display:inline-block;padding:1px 6px;border-radius:999px;font-size:10.5px;font-weight:600;margin-right:4px;}}
.r-common{{background:#334155;color:#f1f5f9;}} .r-uncommon{{background:#1d4ed8;color:#dbeafe;}} .r-rare,.r-ancient{{background:#a16207;color:#fef08a;}}
.syn-wrap{{display:flex;flex-wrap:wrap;gap:5px;min-width:210px;}}
.syn-pill{{display:inline-block;background:#172554;border:1px solid #3b82f6;color:#e0f2fe;padding:2px 7px;border-radius:6px;font-size:12px;white-space:nowrap;}}
.syn-pill b{{color:#fde047;margin-left:3px;font-weight:600;}}
.sc{{font-weight:700;color:#fde047;white-space:nowrap;}} .wr{{font-weight:700;color:#4ade80;white-space:nowrap;}} .subv{{color:#93c5fd;white-space:nowrap;}}
.toast{{position:fixed;bottom:20px;left:50%;transform:translateX(-50%);background:#15803d;color:#fff;padding:10px 18px;border-radius:999px;font-size:13px;display:none;z-index:99;}}
</style></head><body><div class="wrap">
<h1>尖塔构筑者 · Godot 4.3 真战斗引擎实战胜率相关性总表</h1>
<div class="note"><b>真实实战仿真规格（v3 · 含全部升级版卡牌+）：</b>将全牌库 168 张牌的未升级版与升级版（+）共 <b>{meta.get('simulated_card_variants', 336)} 个独立卡牌变体</b>全部投入 Godot 4.3 真战斗引擎（含完整 STS2 精英/Boss 机制：3层人工制品/枯萎光环/仪式兽破防鸣响），实打 <b>{meta['simulated_decks']} 套 16 张卡组（3打击+3防御+10构筑牌，基础抽{meta['base_turn_draw']}张）× 3 场标杆战 = {meta['simulated_matches']} 场真实战斗</b>。任意两张牌的相关性严格取 <code>max(A↔B, A+↔B, A↔B+, A+↔B+)</code> 4 种形态组合中的最高值！</div>
<h2>一、三大经典标杆实战全局基准表现</h2>
<div class="bgrid">
  <div class="bcard"><div class="btitle">第三幕 · 三骑士（群怪 AOE / 转火）</div><div class="bstat">实打 {bench['knights']['battles']} 场 · 胜率 <b>{bench['knights']['win_rate']*100:.1f}%</b> · 均分 <b>{bench['knights']['avg_score']:.1f}</b> · 均残血 {bench['knights']['avg_hp_pct']*100:.1f}% · 胜局 {bench['knights']['avg_win_turns']:.1f} 回合</div></div>
  <div class="bcard"><div class="btitle">第三幕 · 永世沙漏（灼伤状态牌 / 消耗过牌）</div><div class="bstat">实打 {bench['aeonglass']['battles']} 场 · 胜率 <b>{bench['aeonglass']['win_rate']*100:.1f}%</b> · 均分 <b>{bench['aeonglass']['avg_score']:.1f}</b> · 均残血 {bench['aeonglass']['avg_hp_pct']*100:.1f}% · 胜局 {bench['aeonglass']['avg_win_turns']:.1f} 回合</div></div>
  <div class="bcard"><div class="btitle">第一幕 · 仪式兽（成长叠力 / 极限速杀）</div><div class="bstat">实打 {bench['ceremonial_beast']['battles']} 场 · 胜率 <b>{bench['ceremonial_beast']['win_rate']*100:.1f}%</b> · 均分 <b>{bench['ceremonial_beast']['avg_score']:.1f}</b> · 均残血 {bench['ceremonial_beast']['avg_hp_pct']*100:.1f}% · 胜局 {bench['ceremonial_beast']['avg_win_turns']:.1f} 回合</div></div>
</div>
<h2>二、6 大宏观聚类角色（点击可筛选下方卡牌）</h2>
<div class="roles" id="rolesBox">{''.join(role_cards_html)}</div>
<h2>三、全 168 张卡牌真实战绩与 Top-5 真战协同聚类表</h2>
<div class="bar">
  <input id="q" placeholder="搜索卡牌名 / 协同伙伴名..." oninput="render()">
  <select id="fRole" onchange="render()">{''.join(role_opts_html)}</select>
  <select id="fPool" onchange="render()"><option value="">全部职业</option><option value="铁甲战士">铁甲战士</option><option value="静默猎手">静默猎手</option></select>
  <select id="fRar" onchange="render()"><option value="">全部稀有度</option><option value="common">白卡</option><option value="uncommon">蓝卡</option><option value="rare">金卡</option></select>
  <button class="blue" onclick="copyTableForDocs()">一键复制（粘贴进 Google Doc 成表格）</button>
  <button class="primary" onclick="downloadCSV()">下载 CSV（直导 Sheets/Excel）</button>
</div>
<div class="tbl-wrap"><table id="tbl"><thead><tr>
  <th onclick="sortBy('name')">卡牌 ↕</th>
  <th>关联胜率最高的 5 张卡（Top-5 胜率协同聚类）</th>
  <th onclick="sortBy('score')">综合分 ↕</th>
  <th onclick="sortBy('wr')">总胜率 ↕</th>
  <th onclick="sortBy('wr_base')">白板胜率 ↕</th>
  <th onclick="sortBy('wr_upg')">升级+胜率 ↕</th>
  <th onclick="sortBy('wr_c')">仪式兽 ↕</th>
  <th onclick="sortBy('wr_k')">三骑士 ↕</th>
  <th onclick="sortBy('wr_a')">沙漏 ↕</th>
  <th onclick="sortBy('hp')">残血 ↕</th>
  <th onclick="sortBy('turns')">回合 ↕</th>
</tr></thead><tbody id="tbody"></tbody></table></div></div>
<div class="toast" id="toast"></div>
<script>
const DATA = {json.dumps(html_records, ensure_ascii=False)};
let sortKey='score', sortAsc=false;
function toast(m){{const t=document.getElementById('toast');t.textContent=m;t.style.display='block';setTimeout(()=>t.style.display='none',2400);}}
function filterRole(mc){{const sel=document.getElementById('fRole');sel.value=(sel.value===mc?'':mc);document.querySelectorAll('.rcard').forEach(c=>c.classList.toggle('active',c.dataset.mc===sel.value));render();}}
function sortBy(k){{if(sortKey===k)sortAsc=!sortAsc;else{{sortKey=k;sortAsc=(k==='name'||k==='turns');}}render();}}
function getFiltered(){{
  const q=document.getElementById('q').value.trim().toLowerCase(),fr=document.getElementById('fRole').value,fp=document.getElementById('fPool').value,fa=document.getElementById('fRar').value;
  let rows=DATA.filter(r=>(!fr||r.mc_id===fr)&&(!fp||r.pool===fp)&&(!fa||r.rar===fa||(fa==='rare'&&r.rar==='ancient'))&&(!q||r.name.toLowerCase().includes(q)||r.top.toLowerCase().includes(q)||r.mc.toLowerCase().includes(q)));
  rows.sort((a,b)=>{{let va=a[sortKey],vb=b[sortKey];if(typeof va==='number')return sortAsc?va-vb:vb-va;return sortAsc?String(va).localeCompare(String(vb),'zh'):String(vb).localeCompare(String(va),'zh');}});
  return rows;
}}
function fmtPills(topStr){{
  return topStr.split(' / ').map(s=>{{
    const m=s.match(/^(.+?)\(([^)]+)\)$/);
    return m ? `<span class="syn-pill">${{m[1]}}<b>${{m[2]}}</b></span>` : `<span class="syn-pill">${{s}}</span>`;
  }}).join('');
}}
function render(){{
  const rows=getFiltered();
  document.getElementById('tbody').innerHTML=rows.map((r,i)=>`<tr><td><div class="cname">${{i+1}}. ${{r.name}}</div><div class="cmeta"><span class="tag r-${{r.rar}}">${{r.rar_cn}}</span>${{r.mc}}</div></td><td><div class="syn-wrap">${{fmtPills(r.top)}}</div></td><td class='sc'>${{r.score.toFixed(1)}}</td><td class='wr'>${{r.wr.toFixed(1)}}%</td><td>${{r.wr_base.toFixed(1)}}%</td><td class='wr'>${{r.wr_upg.toFixed(1)}}%</td><td class='subv'>${{r.wr_c.toFixed(1)}}%</td><td class='subv'>${{r.wr_k.toFixed(1)}}%</td><td class='subv'>${{r.wr_a.toFixed(1)}}%</td><td>${{r.hp.toFixed(1)}}%</td><td>${{r.turns>0?r.turns.toFixed(1):'-'}}</td></tr>`).join('');
}}
function downloadCSV(){{
  const rows=getFiltered();
  const hdr=['排名','卡牌ID','卡牌名称','职业','类型','稀有度','归属角色','综合实战分','三战胜率','三骑士胜率','沙漏胜率','仪式兽胜率','平均残血','胜局均回合','采样次数','Top5真战协同伙伴'];
  const lines=[hdr.join(',')].concat(rows.map((r,i)=>[i+1,r.id,r.name,r.pool,r.type,r.rar_cn,r.mc,r.score.toFixed(1),r.wr.toFixed(1)+'%',r.wr_k.toFixed(1)+'%',r.wr_a.toFixed(1)+'%',r.wr_c.toFixed(1)+'%',r.hp.toFixed(1)+'%',r.turns>0?r.turns.toFixed(1):'-',r.n,r.top].map(v=>'"'+String(v).replace(/"/g,'""')+'"').join(',')));
  const blob=new Blob(['\\ufeff'+lines.join('\\n')],{{type:'text/csv;charset=utf-8;'}});
  const a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download='real_combat_synergy_report.csv';a.click();toast('已下载真实实战 CSV 表格！');
}}
function copyTableForDocs(){{
  const tbl=document.getElementById('tbl');const range=document.createRange();range.selectNode(tbl);const sel=window.getSelection();sel.removeAllRanges();sel.addRange(range);document.execCommand('copy');sel.removeAllRanges();toast('已复制整张真战表格！直接粘贴到 Google Docs 自动成表');
}}
render();
</script></body></html>
"""
    (repo_root / "tools/synergy_report.html").write_text(html_doc, encoding="utf-8")
    print("[merge] 已重新生成 docs/data_tables/card_synergy_report.md, .csv 与 tools/synergy_report.html")


if __name__ == "__main__":
    raise SystemExit(main())
