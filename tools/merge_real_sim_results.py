#!/usr/bin/env python3
"""
Phase 6.0 多核真战斗引擎仿真分片聚合器 & 整体卡组胜率相关性矩阵生成器：
- 合并全部 Godot 4.3 无头真战分片 JSON（16 张牌 = 3打击 + 3防御 + 10构筑牌，每回合标准抽 5 张，
  实打 4 场黄金梯度标杆战：异蛙寄生虫 / 红宝石劫掠者三人组 / 旧日雕像 / 仪式兽）；
- 彻底剔除单卡主效应偏误，采用【超加性经验贝叶斯净协同（Additive EB Net-Lift）】+
  【高胜率胜利卡组正点互信息（Winning-Deck PPMI）】融合构建完整 N×N 稠密真战协同矩阵；
- 通过纯 Python 对称归一化谱分解提取每张牌的 12 维【高胜率构筑潜空间向量】，
  支持运行时把玩家当前整套卡组作为一个整体向量，实时计算全牌库卡组胜率相关性与逐层嵌套小(10)/中(20)/大(50)聚类；
- 自动生成升级版 MD / CSV / 手机交互网页报告 tools/synergy_report.html。
"""
from __future__ import annotations

import csv
import glob
import html
import json
import math
import sys
from pathlib import Path


BENCH_ORDER = ["phrog_parasite", "ruby_raiders", "bygone_effigy", "ceremonial_beast"]
BENCH_CN = {
    "phrog_parasite": "异蛙寄生虫(状态)",
    "ruby_raiders": "劫掠者三人(群怪)",
    "bygone_effigy": "旧日雕像(爆发)",
    "ceremonial_beast": "仪式兽(Boss)",
    # 兼容旧报告键名
    "knights": "三骑士(群怪)",
    "aeonglass": "永世沙漏(状态)",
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


ALL_12_POOLS = (
    "ironclad", "silent", "defect", "regent", "necrobinder",
    "fool", "cultist", "engineer", "runesmith", "gambler", "prophet", "geowalker",
)


def _flatten_card_effects(c_raw: dict) -> list[dict]:
    out: list[dict] = []
    queue = list(c_raw.get("effects", []))
    while queue:
        item = queue.pop(0)
        if not isinstance(item, dict):
            continue
        out.append(item)
        for sub_k in ("actions", "then_actions", "else_actions", "then_effects", "else_effects", "on_kill_actions"):
            sub_v = item.get(sub_k)
            if isinstance(sub_v, list):
                queue.extend(sub_v)
    return out


def _is_self_sufficient_starter_common(c_raw: dict) -> bool:
    """
    严格遵守标准模式一 12 角色反固化轻开局与闭环自洽铁律（与 run_tests.gd 100% 对齐）：
    1) rarity == 'common'，type in ('attack', 'skill')，0 <= cost <= 1；
    2) 不得为 unplayable / sly / is_osty_attack / requires_arrow / star_cost > 0 / is_x_cost / is_x_star_cost；
    3) 不得扣减充能球槽位（add_orb_slots < 0），避免与充能球牌搭档冲突；
    4) 不得为纯 0 前置废牌（如纯拔箭/纯悲转喜/纯烧仪式/纯爆石油/纯敲碎符文/纯震裂地壳/纯依奥斯提存活/纯依灾厄/纯依自伤/纯依消耗等）。
    """
    if str(c_raw.get("rarity", "")) != "common":
        return False
    if str(c_raw.get("type", "")) not in ("attack", "skill"):
        return False
    cost = int(c_raw.get("cost", 1))
    if cost < 0 or cost > 1:
        return False
    if any(bool(c_raw.get(k, False)) for k in ("unplayable", "sly", "is_osty_attack", "requires_arrow", "is_x_cost", "is_x_star_cost")):
        return False
    if int(c_raw.get("star_cost", 0)) > 0:
        return False
    if str(c_raw.get("id", "")) == "radiate":
        return False

    flat = _flatten_card_effects(c_raw)
    has_base_out = False
    for top_e in c_raw.get("effects", []):
        if not isinstance(top_e, dict) or top_e.get("conditions"):
            continue
        et = str(top_e.get("type", ""))
        if et in ("damage", "deal_damage", "damage_all", "damage_random", "block", "gain_block", "draw", "draw_cards", "gain_energy", "melody_strike", "craft_rune", "gain_elements", "foresight", "foresight_scry", "know_fate", "gain_arrows", "gain_quiver", "gain_material_stock", "produce_material", "gain_combat_gold"):
            amt = top_e.get("amount", 1)
            if isinstance(amt, (int, float)) and amt > 0:
                has_base_out = True
            elif isinstance(amt, dict) and int(amt.get("base", 0)) > 0:
                has_base_out = True

    forbidden_statuses = {
        "calcify", "rupture", "feel_no_pain", "dark_embrace",
        "loop", "hailstorm", "parry", "phantom_blades", "accuracy", "accelerant",
    }
    pure_consumer_effects = {
        "pull_arrows", "dislodge_arrows", "convert_sadness_to_joy", "consume_ritual",
        "detonate_oil", "smash_runes", "break_rune", "shatter_crust", "quake_shatter", "tremor_burst",
        "osty_damage", "kill_osty", "heal_osty", "evoke_orb", "evoke_all_orbs",
        "trigger_poison", "double_poison", "trigger_doom_execute",
    }
    for d in flat:
        et = str(d.get("type", ""))
        if et == "add_orb_slots":
            amt = d.get("amount", 0)
            if isinstance(amt, (int, float)) and amt < 0:
                return False
        if et == "register_rule" and str(d.get("trigger", "")) in ("on_hp_lost", "on_card_exhausted", "on_foresight_discarded"):
            return False
        if et == "apply_status" and str(d.get("status", "")) in forbidden_statuses:
            return False
        if et in ("consume_material", "consume_card_charge", "spend_combat_gold") and not has_base_out:
            if not d.get("else_actions"):
                return False
        if et in pure_consumer_effects and not has_base_out:
            return False
        conds = d.get("conditions")
        if isinstance(conds, list):
            for c in conds:
                if isinstance(c, dict) and str(c.get("type", "")) in ("osty_alive", "doom_applied_this_turn"):
                    return False
    return True


def load_card_meta(repo_root: Path) -> dict[str, dict]:
    meta: dict[str, dict] = {}
    pack_specs = [
        ("cards_ironclad.json", "铁甲战士", "ironclad"),
        ("cards_silent.json", "静默猎手", "silent"),
        ("cards_defect.json", "故障机器人", "defect"),
        ("cards_regent.json", "储君", "regent"),
        ("cards_necrobinder.json", "亡灵契约师", "necrobinder"),
        ("cards_fool.json", "愚者", "fool"),
        ("cards_cultist.json", "邪教徒", "cultist"),
        ("cards_engineer.json", "工程师", "engineer"),
        ("cards_runesmith.json", "符文铁匠", "runesmith"),
        ("cards_gambler.json", "蛇教赌徒", "gambler"),
        ("cards_prophet.json", "先知", "prophet"),
        ("cards_geowalker.json", "地壳行者", "geowalker"),
    ]
    for fname, pool_cn, pool_id in pack_specs:
        fpath = repo_root / "game/data" / fname
        if not fpath.exists():
            continue
        data = json.loads(fpath.read_text(encoding="utf-8"))
        for c in data.get("cards", []):
            cid = str(c.get("id", ""))
            if not cid or cid in meta:
                continue
            meta[cid] = {
                "id": cid,
                "name": str(c.get("name", cid)),
                "pool": pool_cn,
                "pool_id": pool_id,
                "type": str(c.get("type", "skill")),
                "type_cn": TYPE_CN.get(str(c.get("type", "")), str(c.get("type", ""))),
                "rarity": str(c.get("rarity", "common")),
                "rarity_cn": RAR_CN.get(str(c.get("rarity", "common")), str(c.get("rarity", ""))),
                "cost": int(c.get("cost", 1)),
                "tags": list(c.get("mechanic_tags", [])),
                "starter_ok": _is_self_sufficient_starter_common(c),
            }
    return meta


def compute_spectral_embeddings(matrix: list[list[float]], dim: int = 12) -> list[list[float]]:
    """
    纯 Python（零外部依赖）对称归一化亲和矩阵谱嵌入：
    1) 取非负协同图 W_ij = max(0, matrix[i][j])，对称化并加微量自环保持数值稳定；
    2) 计算对称归一化矩阵 A = D^{-1/2} W D^{-1/2}；
    3) 使用带正交化退化的幂迭代提取前 (dim + 1) 个特征向量，跳过平凡主分量，取后续 dim 维作为构筑流派潜空间坐标；
    4) 按特征值平方根加权并 L2 单位化，使余弦相似度直接反映高胜率构筑整体亲和度。
    """
    n = len(matrix)
    if n == 0:
        return []
    dim = min(dim, max(1, n - 1))

    # 1. 构建非负对称亲和矩阵 W
    w = [[0.0] * n for _ in range(n)]
    deg = [0.0] * n
    for i in range(n):
        row_sum = 0.0
        for j in range(n):
            val = max(0.0, matrix[i][j]) if i != j else 0.05
            w[i][j] = val
            row_sum += val
        deg[i] = max(row_sum, 1e-6)

    inv_sqrt_d = [1.0 / math.sqrt(d) for d in deg]
    a_mat = [[0.0] * n for _ in range(n)]
    for i in range(n):
        di = inv_sqrt_d[i]
        wi = w[i]
        ai = a_mat[i]
        for j in range(n):
            ai[j] = wi[j] * di * inv_sqrt_d[j]

    # 2. 幂迭代 + Gram-Schmidt 正交化提取前 (dim + 1) 个主特征对
    want_k = min(n, dim + 1)
    eig_vecs: list[list[float]] = []
    eig_vals: list[float] = []

    for k in range(want_k):
        # 确定性伪随机初始向量
        v = [math.sin((i + 1) * (k + 1) * 1.6180339887 + k * 0.73) for i in range(n)]
        for prev in eig_vecs:
            dot = sum(v[i] * prev[i] for i in range(n))
            for i in range(n):
                v[i] -= dot * prev[i]
        norm = math.sqrt(sum(x * x for x in v)) or 1.0
        v = [x / norm for x in v]

        lam = 0.0
        for _ in range(42):
            nv = [0.0] * n
            for i in range(n):
                ai = a_mat[i]
                s = 0.0
                for j in range(n):
                    s += ai[j] * v[j]
                nv[i] = s
            for prev in eig_vecs:
                dot = sum(nv[i] * prev[i] for i in range(n))
                for i in range(n):
                    nv[i] -= dot * prev[i]
            norm = math.sqrt(sum(x * x for x in nv))
            if norm < 1e-9:
                break
            v = [x / norm for x in nv]
            lam = norm

        eig_vecs.append(v)
        eig_vals.append(max(0.0, lam))

    # 跳过第 0 个平凡全同向主特征向量（若共有足够分量）
    start_k = 1 if len(eig_vecs) > dim else 0
    selected_vecs = eig_vecs[start_k : start_k + dim]
    selected_vals = eig_vals[start_k : start_k + dim]

    embeddings: list[list[float]] = []
    for i in range(n):
        vec = [selected_vecs[c][i] * math.sqrt(max(0.05, selected_vals[c])) for c in range(len(selected_vecs))]
        norm = math.sqrt(sum(x * x for x in vec))
        if norm > 1e-9:
            vec = [round(x / norm, 4) for x in vec]
        else:
            vec = [0.0] * len(selected_vecs)
        embeddings.append(vec)
    return embeddings


def rebuild_roles_from_winning_decks(
    existing_roles: list[dict],
    winning_decks: list[dict],
    embeddings: dict[str, list[float]],
    card_clusters: dict[str, dict],
    card_meta: dict[str, dict],
    syn_matrix: list[list[float]] | None = None,
    id_to_pos: dict[str, int] | None = None,
) -> list[dict]:
    """
    Phase 6.1：以【高胜率获胜卡组】为单位执行球面 K-Means（k=6）聚类，重新划分 6 位角色：
    - 每套顶尖获胜卡组映射为其 10 张非基础卡的 12 维胜利潜空间质心向量；
    - 聚出 6 个真实高胜率套路流派簇；
    - 从每个簇中按 TF-IDF 辨识度 × 胜率挑选 2 张互不重复的代表性初始牌（允许 common 白卡或 uncommon 蓝卡，严禁金卡！）；
    - 为 6 位英雄固定 3 近战 + 3 远程的差异化战斗风格 combat_style，供战斗界面呈现截然不同的造型与攻防特效。
    """
    k = len(existing_roles) if existing_roles else 12
    if len(winning_decks) < k * 3 or not embeddings:
        print(f"[roles] 获胜卡组数量不足 ({len(winning_decks)})，保留现有角色配置")
        return existing_roles

    # 按实战分与胜场降序，取顶尖 6400 套全 12 职业高胜率获胜卡组
    top_decks = sorted(winning_decks, key=lambda d: (-int(d["wins"]), -float(d["score"])))[:6400]
    dim = len(next(iter(embeddings.values())))

    deck_vecs: list[list[float]] = []
    valid_decks: list[dict] = []
    for wd in top_decks:
        vec = [0.0] * dim
        cnt = 0
        for cid in wd["cards"]:
            ev = embeddings.get(cid)
            if ev and len(ev) == dim:
                for d in range(dim):
                    vec[d] += ev[d]
                cnt += 1
        norm = math.sqrt(sum(x * x for x in vec))
        if cnt > 0 and norm > 1e-8:
            deck_vecs.append([x / norm for x in vec])
            valid_decks.append(wd)

    if len(valid_decks) < k * 3:
        return existing_roles

    n_d = len(valid_decks)

    # 确定性 K-Means++ 初始化（最远余弦距离挑 6 个高胜率套路种子卡组）
    centroids: list[list[float]] = [deck_vecs[0][:]]
    for _ in range(1, k):
        best_i = 0
        best_dist = -1.0
        for i in range(n_d):
            v = deck_vecs[i]
            max_sim = max(sum(v[d] * c[d] for d in range(dim)) for c in centroids)
            dist = 1.0 - max_sim
            if dist > best_dist:
                best_dist = dist
                best_i = i
        centroids.append(deck_vecs[best_i][:])

    # 球面 K-Means 迭代 35 轮
    assign = [0] * n_d
    for _ in range(35):
        changed = False
        for i in range(n_d):
            v = deck_vecs[i]
            best_c = 0
            best_s = -999.0
            for ci in range(k):
                c = centroids[ci]
                s = sum(v[d] * c[d] for d in range(dim))
                if s > best_s:
                    best_s = s
                    best_c = ci
            if assign[i] != best_c:
                assign[i] = best_c
                changed = True
        new_c = [[0.0] * dim for _ in range(k)]
        counts = [0] * k
        for i in range(n_d):
            ci = assign[i]
            w = 1.0 + max(0.0, (float(valid_decks[i]["score"]) - 60.0) / 30.0)
            counts[ci] += 1
            for d in range(dim):
                new_c[ci][d] += deck_vecs[i][d] * w
        for ci in range(k):
            norm = math.sqrt(sum(x * x for x in new_c[ci]))
            if norm > 1e-8:
                centroids[ci] = [x / norm for x in new_c[ci]]
        if not changed:
            break

    # 统计全局与各簇的卡牌出现频率（只基于获胜卡组！）
    global_freq: dict[str, int] = {}
    cluster_decks: list[list[dict]] = [[] for _ in range(k)]
    cluster_freq: list[dict[str, int]] = [{} for _ in range(k)]
    for i, wd in enumerate(valid_decks):
        ci = assign[i]
        cluster_decks[ci].append(wd)
        for cid in wd["cards"]:
            global_freq[cid] = global_freq.get(cid, 0) + 1
            cluster_freq[ci][cid] = cluster_freq[ci].get(cid, 0) + 1

    # 12 位全职业融合涌现英雄视觉模板（6 老 + 6 新，均衡近战与远程战斗风格）
    combat_styles = {
        "cinder_breaker": "melee_cleave",
        "plague_alchemist": "ranged_poison",
        "serpent_reaper": "ranged_dagger",
        "aegis_phantom": "ranged_dagger",
        "inferno_warden": "melee_heavy",
        "demon_blademaster": "melee_slash",
        "sovereign_smith": "melee_cleave",
        "frost_automaton": "ranged_arcane",
        "doom_harbinger": "ranged_arcane",
        "astral_conjurer": "ranged_arcane",
        "star_nomad": "melee_slash",
        "ashen_lich": "ranged_poison",
        "shadow_blade": "melee_slash",
    }
    tag_affinity_by_role = {
        "cinder_breaker": {"vulnerable", "strength", "crust", "quake"},
        "plague_alchemist": {"poison", "oil", "material"},
        "serpent_reaper": {"shiv", "arrow", "melody"},
        "aegis_phantom": {"discard", "sly", "foresight", "know_fate"},
        "inferno_warden": {"self_damage", "blood_stained", "sacrifice", "exhaust"},
        "demon_blademaster": {"zero_cost", "gold_bet", "contract", "tool"},
        "sovereign_smith": {"forge", "rune", "element", "enhance"},
        "frost_automaton": {"orb", "focus", "turret", "material"},
        "doom_harbinger": {"doom", "prophecy", "debuff"},
        "astral_conjurer": {"foresight", "tarot", "know_fate", "create"},
        "star_nomad": {"stars", "star", "emotion", "arrow"},
        "ashen_lich": {"summon", "soul", "ritual", "feather"},
    }

    # 计算每个簇的高频套路画像与与各英雄立绘的契合度，做最优 1:1 匹配
    cluster_infos = []
    for ci in range(k):
        c_n = max(1, len(cluster_decks[ci]))
        avg_sc = sum(float(d["score"]) for d in cluster_decks[ci]) / c_n
        avg_w = sum(int(d["wins"]) for d in cluster_decks[ci]) / c_n
        # 计算每张牌的 TF-IDF 簇辨识度得分
        scored_cards = []
        for cid, cnt in cluster_freq[ci].items():
            tf = cnt / c_n
            gf = global_freq.get(cid, 1) / float(n_d)
            lift_ratio = math.log((tf + 0.015) / (gf + 0.015))
            wr = float(card_clusters.get(cid, {}).get("win_rate", 0.5))
            rep = tf * max(0.05, lift_ratio + 0.35) * (0.65 + 0.35 * wr)
            scored_cards.append((rep, tf, cid))
        scored_cards.sort(key=lambda x: (-x[0], -x[1], x[2]))
        top_tags: dict[str, float] = {}
        for rep, _tf, cid in scored_cards[:12]:
            for tg in card_meta.get(cid, {}).get("tags", []):
                if tg != "common":
                    top_tags[tg] = top_tags.get(tg, 0.0) + max(0.01, rep)
        cluster_infos.append({
            "ci": ci,
            "deck_count": len(cluster_decks[ci]),
            "avg_score": round(avg_sc, 1),
            "avg_wins": round(avg_w, 2),
            "centroid": centroids[ci],
            "scored_cards": scored_cards,
            "top_tags": top_tags,
        })

    # 贪心 1:1 匹配 6 个获胜卡组簇到 6 位英雄模板
    used_clusters: set[int] = set()
    used_sigs: set[str] = set()
    used_sig_pools: dict[str, int] = {}
    updated_roles: list[dict] = []

    tag_cn_map = {
        "poison": "剧毒", "shiv": "小刀", "discard": "弃牌", "block": "厚甲",
        "exhaust": "消耗", "strength": "力量", "vulnerable": "易伤", "weak": "虚弱",
        "self_damage": "自伤", "draw": "过牌", "energy": "产费", "sly": "奇巧", "retain": "保留",
        "orb": "充能球", "focus": "集中", "stars": "星辉", "star": "星辉", "forge": "铸剑",
        "summon": "召唤", "soul": "灵魂", "doom": "灾厄", "zero_cost": "零费", "create": "造牌",
        "arrow": "射箭", "melody": "旋律", "emotion": "悲喜", "tarot": "塔罗",
        "ritual": "祭祀", "sacrifice": "献仪", "blood_stained": "血染", "feather": "神羽",
        "material": "材料", "turret": "炮台", "oil": "石油",
        "element": "元素", "rune": "符文", "enhance": "强化",
        "gold_bet": "赌金", "contract": "契约", "tool": "诡器",
        "foresight": "预见", "know_fate": "知命", "prophecy": "预言",
        "crust": "地壳", "quake": "震裂",
    }

    for role_orig in existing_roles:
        role = dict(role_orig)
        rid = str(role["id"])
        want_tags = tag_affinity_by_role.get(rid, set())
        best_info = None
        best_match = -999.0
        for info in cluster_infos:
            if info["ci"] in used_clusters:
                continue
            score = sum(info["top_tags"].get(tg, 0.0) for tg in want_tags)
            if score > best_match:
                best_match = score
                best_info = info
        if best_info is None:
            best_info = next(inf for inf in cluster_infos if inf["ci"] not in used_clusters)
        used_clusters.add(best_info["ci"])

        # Phase 18.0：标准模式全面融合 12 大职业，初始双卡严格遵守反固化轻开局铁律（0~1 费、common 白卡、非能力、100% 独立闭环自洽）
        cand_list: list[tuple[float, str]] = []
        for rep, _tf, cid in best_info["scored_cards"]:
            cm_i = card_meta.get(cid, {})
            pid_i = cm_i.get("pool_id", "")
            if pid_i in ALL_12_POOLS and cm_i.get("starter_ok", False) and cid not in used_sigs:
                cand_list.append((rep, cid))
                if len(cand_list) >= 22:
                    break
        if len(cand_list) < 6:
            # 补充与该簇质心余弦相似度最高的合法 0~1 费白卡
            cent_v = best_info["centroid"]
            extra_cands = []
            for cid_e, cm_e in card_meta.items():
                if cid_e in used_sigs or any(cid_e == x[1] for x in cand_list):
                    continue
                if cm_e.get("pool_id") in ALL_12_POOLS and cm_e.get("starter_ok", False):
                    ev_e = embeddings.get(cid_e, [])
                    sim_e = sum(ev_e[d] * cent_v[d] for d in range(min(len(ev_e), len(cent_v)))) if ev_e else 0.0
                    extra_cands.append((max(0.01, sim_e * 0.25), cid_e))
            extra_cands.sort(key=lambda x: (-x[0], x[1]))
            cand_list.extend(extra_cands[: max(0, 12 - len(cand_list))])

        picked_sigs: list[str] = []
        if len(cand_list) >= 2:
            c_decks = cluster_decks[best_info["ci"]]
            c_tot = max(1, len(c_decks))
            best_pair_score = -9999.0
            best_pair = (cand_list[0][1], cand_list[1][1])
            for a_i in range(len(cand_list)):
                rep_a, cid_a = cand_list[a_i]
                cm_a = card_meta.get(cid_a, {})
                pool_a = str(cm_a.get("pool_id", ""))
                for b_i in range(a_i + 1, len(cand_list)):
                    rep_b, cid_b = cand_list[b_i]
                    cm_b = card_meta.get(cid_b, {})
                    pool_b = str(cm_b.get("pool_id", ""))
                    co_cnt = sum(1 for d in c_decks if (cid_a in d["cards"] and cid_b in d["cards"]))
                    co_rate = co_cnt / float(c_tot)
                    syn_ab = 0.0
                    if syn_matrix is not None and id_to_pos is not None and cid_a in id_to_pos and cid_b in id_to_pos:
                        syn_ab = syn_matrix[id_to_pos[cid_a]][id_to_pos[cid_b]]
                    # 鼓励 1 攻 + 1 技攻防兼备，且鼓励覆盖尚未亮相的新老职业与跨职业混合火花
                    atk_skl_bonus = 0.28 if cm_a.get("type") != cm_b.get("type") else 0.0
                    div_a = 0.30 if used_sig_pools.get(pool_a, 0) == 0 else (0.10 if used_sig_pools.get(pool_a, 0) == 1 else -0.15)
                    div_b = 0.30 if used_sig_pools.get(pool_b, 0) == 0 else (0.10 if used_sig_pools.get(pool_b, 0) == 1 else -0.15)
                    cross_pool_bonus = 0.18 if pool_a != pool_b else 0.0
                    p_sc = (rep_a + rep_b) * 1.35 + co_rate * 2.0 + syn_ab * 0.95 + atk_skl_bonus + div_a + div_b + cross_pool_bonus
                    if p_sc > best_pair_score:
                        best_pair_score = p_sc
                        best_pair = (cid_a, cid_b)
            picked_sigs = [best_pair[0], best_pair[1]]
            for ps in picked_sigs:
                used_sigs.add(ps)
                p_id = str(card_meta.get(ps, {}).get("pool_id", ""))
                used_sig_pools[p_id] = used_sig_pools.get(p_id, 0) + 1
        else:
            for _rep, cid in cand_list:
                picked_sigs.append(cid)
                used_sigs.add(cid)
                p_id = str(card_meta.get(cid, {}).get("pool_id", ""))
                used_sig_pools[p_id] = used_sig_pools.get(p_id, 0) + 1
        # 兜底：若极端情况不足 2 张则从全 12 职业合法 0~1 费白卡补足
        if len(picked_sigs) < 2:
            for cid, cm in sorted(card_meta.items()):
                if cm.get("pool_id") in ALL_12_POOLS and cm.get("starter_ok", False) and cid not in used_sigs:
                    picked_sigs.append(cid)
                    used_sigs.add(cid)
                    if len(picked_sigs) >= 2:
                        break

        # 依据两张代表卡池属性决定基础打击/防御贴合度（全面支持 12 职业基础牌）
        pool_votes: dict[str, int] = {}
        for s in picked_sigs:
            pid_s = str(card_meta.get(s, {}).get("pool_id", "ironclad"))
            pool_votes[pid_s] = pool_votes.get(pid_s, 0) + 1
        dom_pool = sorted(pool_votes.items(), key=lambda kv: (-kv[1], kv[0]))[0][0] if pool_votes else "ironclad"
        base_pair_map = {
            "ironclad": ("strike", "defend"),
            "silent": ("strike_silent", "defend_silent"),
            "defect": ("strike_defect", "defend_defect"),
            "regent": ("strike_regent", "defend_regent"),
            "necrobinder": ("strike_necrobinder", "defend_necrobinder"),
            "fool": ("strike_fool", "defend_fool"),
            "cultist": ("strike_cultist", "defend_cultist"),
            "engineer": ("strike_engineer", "defend_engineer"),
            "runesmith": ("strike_runesmith", "defend_runesmith"),
            "gambler": ("strike_gambler", "defend_gambler"),
            "prophet": ("strike_prophet", "defend_prophet"),
            "geowalker": ("strike_geowalker", "defend_geowalker"),
        }
        base_s, base_d = base_pair_map.get(dom_pool, ("strike", "defend"))

        top_tag_keys = [
            (k_tg, v_tg)
            for k_tg, v_tg in sorted(best_info["top_tags"].items(), key=lambda kv: -kv[1])
            if k_tg not in ("attack", "skill", "power")
        ][:2]
        tag_desc = " · ".join(tag_cn_map.get(k, k) for k, _v in top_tag_keys) if top_tag_keys else "跨界混搭"
        sig_names = [
            f"{card_meta.get(s, {}).get('name', s)}[{card_meta.get(s, {}).get('pool', '')}·白]"
            for s in picked_sigs
        ]
        top6_names = [card_meta.get(cid, {}).get("name", cid) for _r, _t, cid in best_info["scored_cards"][:6]]

        role["combat_style"] = combat_styles.get(rid, "melee_slash")
        role["signature_cards"] = picked_sigs
        role["starter_deck"] = [base_s, base_s, base_s, base_s, base_d, base_d, base_d, base_d, picked_sigs[0], picked_sigs[1]]
        role["playstyle"] = f"{tag_desc} · 自由演进"
        role["description"] = (
            f"全 12 职业真战聚类流派（{best_info['deck_count']} 套获胜卡组，均分 {best_info['avg_score']}）："
            f"反固化轻开局携 {' + '.join(sig_names)} 出发，核心跨界联动涵盖 {' / '.join(top6_names[:4])}。"
        )
        role["cluster_stats"] = {
            "winning_deck_count": best_info["deck_count"],
            "avg_score": best_info["avg_score"],
            "avg_wins": best_info["avg_wins"],
            "top_cards": top6_names,
        }
        role["_centroid"] = best_info["centroid"]
        updated_roles.append(role)
        print(
            f"  [角色聚类] {role['name']} ({role['combat_style']}): {best_info['deck_count']} 套获胜卡组 (均分 {best_info['avg_score']}) "
            f"-> 初始代表牌: {' + '.join(sig_names)} | 簇高频牌: {' / '.join(top6_names)}"
        )

    return updated_roles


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
    shard_base_ids: list[str] = []
    total_decks = 0
    total_battles = 0
    total_elapsed_ms = 0
    base_turn_draw = 5
    deck_size = 16

    bench_tot = {b: {"n": 0, "wins": 0, "score": 0.0, "hp_pct": 0.0, "win_turns": 0} for b in BENCH_ORDER}
    card_agg: dict[str, dict] = {}
    pair_agg: dict[tuple[str, str], list[float]] = {}  # (va, vb) -> [n, wins_sum, score_sum]

    win_deck_total = 0.0
    win_base_agg: dict[str, float] = {}
    win_pair_agg: dict[tuple[str, str], float] = {}
    all_winning_decks: list[dict] = []

    for sp in shard_paths:
        raw = json.loads(Path(sp).read_text(encoding="utf-8"))
        m = raw.get("meta", {})
        total_decks += int(m.get("decks_simulated", 0))
        total_battles += int(m.get("battles_simulated", 0))
        total_elapsed_ms = max(total_elapsed_ms, int(m.get("elapsed_ms", 0)))
        base_turn_draw = int(m.get("base_turn_draw", 5))
        deck_size = int(m.get("deck_size", 16))

        s_pool_ids = [str(x) for x in raw.get("pool_ids", [])]
        s_base_ids = [str(x) for x in raw.get("base_ids", [])]
        if not pool_ids:
            pool_ids = s_pool_ids
        if not shard_base_ids and s_base_ids:
            shard_base_ids = s_base_ids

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
                    "single_n": 0,
                    "single_wins": 0.0,
                    "single_score": 0.0,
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
            dst["single_n"] += int(cs.get("single_n", 0))
            dst["single_wins"] += float(cs.get("single_wins", 0.0))
            dst["single_score"] += float(cs.get("single_score", 0.0))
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

        # 汇总高胜率胜利卡组共现结构与完整卡组样本
        win_deck_total += float(raw.get("win_deck_count", 0.0))
        if s_base_ids:
            for k_str, w_val in raw.get("win_base_n", {}).items():
                bid = s_base_ids[int(k_str)]
                win_base_agg[bid] = win_base_agg.get(bid, 0.0) + float(w_val)
            for k_str, w_val in raw.get("win_base_pair", {}).items():
                a_i, b_i = (int(x) for x in k_str.split(":"))
                ba = s_base_ids[a_i]
                bb = s_base_ids[b_i]
                bkey = (ba, bb) if ba < bb else (bb, ba)
                win_pair_agg[bkey] = win_pair_agg.get(bkey, 0.0) + float(w_val)
            for wd in raw.get("winning_decks", []):
                c_ids = [s_base_ids[int(ci)] for ci in wd.get("cards", []) if 0 <= int(ci) < len(s_base_ids)]
                if len(c_ids) >= 6:
                    all_winning_decks.append({
                        "cards": c_ids,
                        "wins": int(wd.get("wins", 3)),
                        "score": float(wd.get("score", 65.0)),
                    })

    print(
        f"[merge] 已合并 {len(shard_paths)} 个分片: {total_decks} 套 {deck_size} 张卡组 / {total_battles} 场 Godot 真引擎战斗 "
        f"(每回合抽 {base_turn_draw} 张，高胜率胜利卡组加权总数={win_deck_total:.1f}，最长单核耗时 {total_elapsed_ms/1000:.1f}s)"
    )

    # 输出 4 大黄金标杆战全局统计
    bench_summary = {}
    global_wr_sum = 0.0
    global_sc_sum = 0.0
    for b in BENCH_ORDER:
        bt = bench_tot[b]
        n = max(1, bt["n"])
        w = bt["wins"]
        wr_b = w / n
        sc_b = bt["score"] / n
        global_wr_sum += wr_b
        global_sc_sum += sc_b
        bench_summary[b] = {
            "name": BENCH_CN[b],
            "battles": bt["n"],
            "win_rate": round(wr_b, 4),
            "avg_score": round(sc_b, 2),
            "avg_hp_pct": round(bt["hp_pct"] / n, 4),
            "avg_win_turns": round(bt["win_turns"] / w, 2) if w > 0 else 0.0,
        }
        print(
            f"  标杆战 {BENCH_CN[b]:16s}: 胜率={wr_b*100:5.1f}% | 平均实战分={sc_b:5.1f} | "
            f"平均残血={bt['hp_pct']/n*100:4.1f}% | 胜局均回合={bench_summary[b]['avg_win_turns']:.1f}"
        )

    global_mean_wr = global_wr_sum / float(len(BENCH_ORDER))
    global_mean_sc = global_sc_sum / float(len(BENCH_ORDER))
    print(f"  全局平均基准: 平均胜率={global_mean_wr*100:.2f}% | 平均实战分={global_mean_sc:.2f}")

    # 单变体统计均值（同时提取严格 1-copy 无偏单卡基线供 2-copy 自协同对角线建模）
    var_avg_wr: dict[str, float] = {}
    var_avg_score: dict[str, float] = {}
    var_single_wr: dict[str, float] = {}
    var_single_score: dict[str, float] = {}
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
        var_avg_wr[vid] = cs["wins"] / n_fights
        var_avg_score[vid] = cs["score"] / n
        if cs["single_n"] > 0:
            var_single_wr[vid] = cs["single_wins"] / cs["single_n"]
            var_single_score[vid] = cs["single_score"] / cs["single_n"]
        else:
            var_single_wr[vid] = var_avg_wr[vid]
            var_single_score[vid] = var_avg_score[vid]

    base_ids = sorted(base_ids_set)
    n_base = len(base_ids)
    id_to_pos = {cid: idx for idx, cid in enumerate(base_ids)}

    # =========================================================================
    # Phase 6.3 核心净化数学模型（彻底过滤伪协同 + 根除万金油强牌霸榜！）：
    # 1) Log-Odds（对数几率）超加性交互项替代线性差：
    #    logit(p_AB) - (logit(p_A) + logit(p_B) - logit(mu))
    #    彻底消除“低基数烂牌被强牌救活”与“高基数强牌撞天花板”的线性失真！
    # 2) 严格贝叶斯收缩（K=45）+ Wald Z-stat 统计显著性门控（软阈值 z0=1.5）：
    #    将小样本碰巧连赢的随机噪声强力压扁归零。
    # 3) 双向去 Hub 化（Doubly-Centered / Mutual Z-Score Normalization）：
    #    每张牌减掉自身的“全库平均协同均值”并除以自身标准差，
    #    使“跟谁都强的万金油强牌”不再霸占所有流派的小/中聚类推荐位，
    #    只有真正擦出远超常态 1+1>2 专属化学反应的机制组合才能脱颖而出！
    #    （同时严守符号一致性：原始交互 <= 0 时绝不通过去中心化抬成正协同！）
    # =========================================================================
    # 411 卡(84,255 异卡对 + 411 同卡自协同对)大样本高维去噪：提高贝叶斯收缩(K=65)与 Wald 显著性门控(z0=1.85)
    PRIOR_K = 65.0
    Z_GATE = 1.85
    SELF_PRIOR_K = 45.0
    SELF_Z_GATE = 1.65
    # 引擎内严格布尔判定(get_status > 0)的唯一开关能力牌：第 2 张无叠加效果，严防低单卡胜率饱和伪正自协同
    UNIQUE_NON_STACK_POWERS = {
        "barricade", "corruption", "well_laid_plans", "unmovable",
        "reaper_form", "feral", "tracking", "hellraiser",
        "master_planner", "forbidden_grimoire",
    }

    def safe_logit(p: float) -> float:
        pc = min(0.975, max(0.025, p))
        return math.log(pc / (1.0 - pc))

    g_logit_wr = safe_logit(global_mean_wr)
    g_logit_sc = safe_logit(global_mean_sc / 100.0)

    def calc_variant_denoised_logit_lift(va: str, vb: str) -> tuple[float, int]:
        is_self = (va == vb)
        pkey = (va, vb) if va <= vb else (vb, va)
        slot = pair_agg.get(pkey)
        if slot is None or slot[0] <= 0:
            return 0.0, 0
        pn, pw, ps = slot[0], slot[1], slot[2]
        if is_self:
            sc_a = var_single_score.get(va, global_mean_sc) / 100.0
            sc_b = sc_a
            wr_a = var_single_wr.get(va, global_mean_wr)
            wr_b = wr_a
        else:
            sc_a = var_avg_score.get(va, global_mean_sc) / 100.0
            sc_b = var_avg_score.get(vb, global_mean_sc) / 100.0
            wr_a = var_avg_wr.get(va, global_mean_wr)
            wr_b = var_avg_wr.get(vb, global_mean_wr)

        obs_sc = (ps / pn) / 100.0
        obs_wr = pw / pn

        # Log-Odds 超加性期望基准：
        # - 异卡对：logit(A) + logit(B) - logit(mu)；
        # - 同卡 2-copy 自协同：取 max(logit(A1), 2*logit(A1) - logit(mu))！
        #   彻底根除低单卡胜率牌的 Floor Saturation 伪正自协同（拿第 2 张牌连 1 张时都打不过绝不能算正自协同！）
        if is_self:
            l_sc_a = safe_logit(sc_a)
            l_wr_a = safe_logit(wr_a)
            exp_logit_sc = max(l_sc_a, 2.0 * l_sc_a - g_logit_sc)
            exp_logit_wr = max(l_wr_a, 2.0 * l_wr_a - g_logit_wr)
        else:
            exp_logit_sc = safe_logit(sc_a) + safe_logit(sc_b) - g_logit_sc
            exp_logit_wr = safe_logit(wr_a) + safe_logit(wr_b) - g_logit_wr
        delta_logit_sc = safe_logit(obs_sc) - exp_logit_sc
        delta_logit_wr = safe_logit(obs_wr) - exp_logit_wr
        raw_logit_lift = delta_logit_sc * 0.55 + delta_logit_wr * 0.45

        # 经验贝叶斯大样本收缩 + Wald 统计显著性门控（过滤随机噪声配对）
        prior_k = SELF_PRIOR_K if is_self else PRIOR_K
        z_gate = SELF_Z_GATE if is_self else Z_GATE
        shrink = pn / (pn + prior_k)
        p_hat = min(0.95, max(0.05, (obs_wr + wr_a + wr_b) / 3.0))
        eff_trials = max(4.0, pn * float(len(BENCH_ORDER)))
        se_logit = math.sqrt(1.0 / (eff_trials * p_hat * (1.0 - p_hat)))
        z_stat = abs(raw_logit_lift) / max(0.08, se_logit)
        sig_gate = (z_stat * z_stat) / (z_stat * z_stat + z_gate * z_gate)

        clean_lift = raw_logit_lift * shrink * sig_gate
        return clean_lift, int(pn)

    def calc_win_deck_ppmi(base_a: str, base_b: str) -> float:
        if win_deck_total < 20.0:
            return 0.0
        bkey = (base_a, base_b) if base_a <= base_b else (base_b, base_a)
        n_ab = win_pair_agg.get(bkey, 0.0)
        if n_ab <= 0.0:
            return 0.0
        n_a = win_base_agg.get(base_a, 0.0)
        n_b = win_base_agg.get(base_b, 0.0)
        denom = max(1.0, win_deck_total)
        p_ab = (n_ab + 0.5) / (denom + 1.0)
        p_a = (n_a + 0.5) / (denom + 1.0)
        p_b = (n_b + 0.5) / (denom + 1.0)
        ratio = p_ab / max(1e-9, p_a * p_b)
        if ratio <= 1.0:
            return 0.0
        conf = n_ab / (n_ab + 36.0)
        return math.log2(ratio) * conf

    # 第 1 步：计算原始去噪 Log-Odds + PPMI 矩阵（含对角线 i==j 同卡自协同！）
    raw_syn_matrix: list[list[float]] = [[0.0] * n_base for _ in range(n_base)]
    pair_meta: dict[tuple[int, int], tuple[int, str, float, float]] = {}

    for i in range(n_base):
        cid = base_ids[i]
        a_vars = [v for v in [cid + "+", cid] if v in card_agg]
        # 1a. 对角线同卡自协同 (i, i)
        best_self_lift = -999.0
        best_self_pn = 0
        for va in a_vars:
            nl_s, pn_s = calc_variant_denoised_logit_lift(va, va)
            if nl_s > best_self_lift or (nl_s == best_self_lift and pn_s > best_self_pn):
                best_self_lift = nl_s
                best_self_pn = pn_s
        if best_self_lift < -900.0:
            best_self_lift = 0.0
        ppmi_self = calc_win_deck_ppmi(cid, cid)
        combined_self = (best_self_lift * 1.45 + ppmi_self * 0.25) if best_self_lift > 0.0 else (best_self_lift * 1.45)
        raw_syn_matrix[i][i] = combined_self
        pair_meta[(i, i)] = (best_self_pn, "+|+", best_self_lift, ppmi_self)

        # 1b. 异卡对协同 (i, j)
        for j in range(i + 1, n_base):
            other = base_ids[j]
            b_vars = [v for v in [other + "+", other] if v in card_agg]

            best_lift = -999.0
            best_pn = 0
            best_mode = "+|+"
            for va in a_vars:
                for vb in b_vars:
                    nl, pn = calc_variant_denoised_logit_lift(va, vb)
                    if nl > best_lift or (nl == best_lift and pn > best_pn):
                        best_lift = nl
                        best_pn = pn
                        best_mode = ("+" if va.endswith("+") else "") + "|" + ("+" if vb.endswith("+") else "")
            if best_lift < -900.0:
                best_lift = 0.0

            ppmi = calc_win_deck_ppmi(cid, other)
            # 只有原始对数几率交互 > 0 时才叠加胜利卡组共现拉升（防止负协同牌对靠共现洗白）
            combined_raw = (best_lift * 1.45 + ppmi * 0.25) if best_lift > 0.0 else (best_lift * 1.45)
            raw_syn_matrix[i][j] = combined_raw
            raw_syn_matrix[j][i] = combined_raw
            pair_meta[(i, j)] = (best_pn, best_mode, best_lift, ppmi)

    # 第 2 步：双向去 Hub 化（Mutual Z-Score Doubly-Centering），彻底剥离“万金油强牌对谁都高”的枢纽偏置！
    row_mean = [0.0] * n_base
    row_std = [0.1] * n_base
    for i in range(n_base):
        vals = [raw_syn_matrix[i][j] for j in range(n_base) if j != i]
        m_i = sum(vals) / max(1, len(vals))
        var_i = sum((x - m_i) ** 2 for x in vals) / max(1, len(vals))
        row_mean[i] = m_i
        row_std[i] = max(0.06, math.sqrt(var_i))

    syn_matrix: list[list[float]] = [[0.0] * n_base for _ in range(n_base)]
    for i in range(n_base):
        # 2a. 对角线自协同映射至与异卡协同完全一致的无偏量纲 [-1.2, +2.2]
        cid_i = base_ids[i]
        r_self = raw_syn_matrix[i][i]
        z_ii = (r_self - row_mean[i]) / row_std[i]
        if r_self <= 0.0:
            # 负自协同（如重复拿唯一开关牌/卡手牌）保留真实负信号
            clean_self = min(0.0, max(-1.2, min(z_ii * 0.28, r_self * 1.25)))
        else:
            if z_ii <= 0.25:
                clean_self = max(0.0, z_ii * 0.12)
            else:
                clean_self = (z_ii - 0.15) * 0.34
        if cid_i in UNIQUE_NON_STACK_POWERS:
            clean_self = min(0.0, clean_self)
        syn_matrix[i][i] = max(-1.2, min(2.2, clean_self))

        # 2b. 异卡对双向去 Hub 净协同
        for j in range(i + 1, n_base):
            r_val = raw_syn_matrix[i][j]
            z_ij = (r_val - row_mean[i]) / row_std[i]
            z_ji = (r_val - row_mean[j]) / row_std[j]
            mutual_z = 0.5 * (z_ij + z_ji)
            # 缩放至直观净协同尺度，并严守单调门控：r_val <= 0 绝不抬为正协同；轻微噪声 (< 0.35σ) 软压向 0
            if r_val <= 0.0:
                clean_v = min(0.0, mutual_z * 0.28)
            else:
                # 若 mutual_z 显著为正，保留高纯度机制协同；否则说明只是强牌常态（非专属协同），强力压低！
                if mutual_z <= 0.25:
                    clean_v = max(0.0, mutual_z * 0.12)
                else:
                    clean_v = (mutual_z - 0.15) * 0.34
            clean_v = max(-1.2, min(2.2, clean_v))
            syn_matrix[i][j] = clean_v
            syn_matrix[j][i] = clean_v

    # 控制台打印 Top 20 纯净去伪协同组合、自协同 Top/Bottom 与修复验收！
    top_pairs_check = []
    for i in range(n_base):
        for j in range(i + 1, n_base):
            pn_c = pair_meta[(i, j)][0]
            top_pairs_check.append((syn_matrix[i][j], pn_c, base_ids[i], base_ids[j], raw_syn_matrix[i][j]))
    top_pairs_check.sort(key=lambda x: (-x[0], -x[1]))
    print("\n[Phase 6.4 纯净去伪协同 Top-20 组合核验]")
    for rank_i, (cv, pnc, ca, cb, rv) in enumerate(top_pairs_check[:20], 1):
        na = card_meta.get(ca, {}).get("name", ca)
        nb = card_meta.get(cb, {}).get("name", cb)
        print(f"  #{rank_i:2d} {na}({ca}) + {nb}({cb}) | 纯净协同={cv:+.3f} (raw={rv:+.3f}, 共现={pnc})")

    self_check = []
    for i in range(n_base):
        pn_s = pair_meta[(i, i)][0]
        self_check.append((syn_matrix[i][i], pn_s, base_ids[i], raw_syn_matrix[i][i]))
    self_check.sort(key=lambda x: (-x[0], -x[1]))
    print("\n[Phase 6.4 同卡自协同 Top-15（拿第 2 张最赚）]")
    for rank_i, (cv, pns, ca, rv) in enumerate(self_check[:15], 1):
        na = card_meta.get(ca, {}).get("name", ca)
        print(f"  #{rank_i:2d} {na}({ca}) ×2 | 自协同={cv:+.3f} (raw={rv:+.3f}, 双拷贝样本={pns})")
    print("\n[Phase 6.4 同卡自协同 Bottom-15（拿第 2 张最亏/冗余）]")
    for rank_i, (cv, pns, ca, rv) in enumerate(reversed(self_check[-15:]), 1):
        na = card_meta.get(ca, {}).get("name", ca)
        print(f"  #{rank_i:2d} {na}({ca}) ×2 | 自协同={cv:+.3f} (raw={rv:+.3f}, 双拷贝样本={pns})")

    print("\n[Phase 6.4 原缺陷牌修复验收]")
    for probe_id in ["eradicate", "fiend_fire", "whirlwind", "blade_dance", "bone_shards", "well_laid_plans", "claw", "barricade", "forbidden_grimoire"]:
        if probe_id in id_to_pos:
            pi = id_to_pos[probe_id]
            v_u = probe_id + "+"
            wr_p = var_avg_wr.get(v_u, 0.0) * 100.0
            sc_p = var_avg_score.get(v_u, 0.0)
            s1_sc = var_single_score.get(v_u, sc_p)
            slot2 = pair_agg.get((v_u, v_u))
            s2_sc = (slot2[2] / slot2[0]) if (slot2 and slot2[0] > 0) else sc_p
            p_top = sorted([(syn_matrix[pi][j], base_ids[j]) for j in range(n_base) if j != pi], key=lambda x: -x[0])[:5]
            p_str = ", ".join(f"{card_meta.get(oid, {}).get('name', oid)}({v:+.2f})" for v, oid in p_top)
            print(f"  {card_meta.get(probe_id, {}).get('name', probe_id)}({probe_id}): 胜率={wr_p:5.1f}% 分={sc_p:5.1f} (1张={s1_sc:5.1f}->2张={s2_sc:5.1f}) 自协同={syn_matrix[pi][pi]:+.3f} | Top5: {p_str}")

    # 计算 12 维高胜率构筑潜空间向量
    emb_list = compute_spectral_embeddings(syn_matrix, dim=12)
    embeddings_out = {base_ids[i]: emb_list[i] for i in range(n_base)}

    # 生成每张卡的详细统计与 Top-5 真实净协同伙伴
    card_clusters_out: dict[str, dict] = {}
    for i, cid in enumerate(base_ids):
        v_base = cid
        v_upg = cid + "+"
        has_u = v_upg in card_agg
        has_b = v_base in card_agg

        cs_b = card_agg.get(v_base) if has_b else None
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

        cands: list[tuple[float, str, int, str]] = []
        for j in range(n_base):
            if i == j:
                continue
            val = syn_matrix[i][j]
            key_ij = (i, j) if i < j else (j, i)
            pn, bmode, _nl, _pm = pair_meta[key_ij]
            if i > j and "|" in bmode:
                parts = bmode.split("|")
                bmode = parts[1] + "|" + parts[0]
            cands.append((val, base_ids[j], pn, bmode))
        cands.sort(key=lambda x: (-x[0], -x[2], x[1]))

        top5 = []
        for syn_v, oid, pn, bmode in cands[:5]:
            top5.append({
                "id": oid,
                "score": round(max(0.01, syn_v + 0.50), 3),
                "raw_lift": round(syn_v, 3),
                "co_occur": pn,
                "best_variant_pair": bmode,
            })

        card_clusters_out[cid] = {
            "macro_cluster": existing_macro_map.get(cid, default_role_id),
            "win_rate": round(wr_all, 4),
            "base_win_rate": round(var_avg_wr.get(v_base, wr_all), 4),
            "upgraded_win_rate": round(var_avg_wr.get(v_upg, wr_all), 4) if has_u else round(wr_all, 4),
            "battle_score": round(sc_all, 2),
            "base_battle_score": round(var_avg_score.get(v_base, sc_all), 2),
            "upgraded_battle_score": round(var_avg_score.get(v_upg, sc_all), 2) if has_u else round(sc_all, 2),
            "avg_hp_pct": round(hp_all, 4),
            "avg_win_turns": round(turns_all, 2),
            "appearances": int(tot_n),
            "self_synergy": round(syn_matrix[i][i], 3),
            "bench_stats": bm_all,
            "top_synergy": top5,
        }

    # =========================================================================
    # Phase 6.1 核心升级：以「高胜率获胜卡组」为单位做 6 簇球面聚类，重新划分 6 位角色，
    # 并从每个获胜卡组簇中挑选 2 张最具代表性的白/蓝卡（允许 common/uncommon，严禁金卡）！
    # =========================================================================
    roles = rebuild_roles_from_winning_decks(
        roles, all_winning_decks, embeddings_out, card_clusters_out, card_meta, syn_matrix, id_to_pos
    )
    role_name_by_id = {str(r["id"]): str(r["name"]) for r in roles}

    # 根据新 6 角色获胜簇质心，顺带更新每张牌的展示归属角色
    for cid in base_ids:
        best_rid = default_role_id
        best_sim = -999.0
        cv_vec = embeddings_out.get(cid, [])
        for r in roles:
            r_cent = r.get("_centroid", [])
            if cv_vec and r_cent:
                sim = sum(cv_vec[d] * r_cent[d] for d in range(min(len(cv_vec), len(r_cent))))
                if sim > best_sim:
                    best_sim = sim
                    best_rid = str(r["id"])
        card_clusters_out[cid]["macro_cluster"] = best_rid
    for r in roles:
        r.pop("_centroid", None)

    # 硬校验 12 位角色初始代表牌：必须严格为 0~1 费 common 白卡（非能力）、24 张互不重复且闭环自洽！
    seen_sigs: set[str] = set()
    for role in roles:
        sigs = role.get("signature_cards", [])
        if len(sigs) != 2:
            print(f"[FATAL] 角色 {role['id']} 代表牌数量不是 2 张: {sigs}", file=sys.stderr)
            return 1
        for sid in sigs:
            cm_s = card_meta.get(sid, {})
            rar = cm_s.get("rarity", "")
            tp_s = cm_s.get("type", "")
            cst_s = int(cm_s.get("cost", 99))
            if rar != "common" or tp_s not in ("attack", "skill") or cst_s > 1 or sid in seen_sigs:
                print(
                    f"[FATAL] 角色 {role['id']} 代表牌 {sid} 不符合反固化 0~1费唯一白卡约束: rar={rar}, type={tp_s}, cost={cst_s}, dup={sid in seen_sigs}",
                    file=sys.stderr,
                )
                return 1
            seen_sigs.add(sid)

    # 6 位角色【小】聚类 Top-10 多样性与去 Hub 霸榜自动体检
    small_freq_across_roles: dict[str, int] = {}
    print("\n[Phase 6.3 6 角色开局【小】聚类 Top-10 去强牌霸榜体检]")
    for role in roles:
        sigs = [str(x) for x in role.get("signature_cards", []) if str(x) in id_to_pos]
        if not sigs:
            continue
        scored_r = []
        r_cent_v = [0.0] * 12
        for s in sigs:
            ev = embeddings_out.get(s, [])
            for d in range(min(12, len(ev))):
                r_cent_v[d] += ev[d]
        rn = math.sqrt(sum(x * x for x in r_cent_v))
        if rn > 1e-8:
            r_cent_v = [x / rn for x in r_cent_v]
        for ci, cid in enumerate(base_ids):
            vals = [syn_matrix[ci][id_to_pos[s]] for s in sigs]
            mean_s = sum(vals) / max(1, len(vals)) if vals else 0.0
            top_s = max(vals) if vals else 0.0
            ev = embeddings_out.get(cid, [])
            cos_s = sum(ev[d] * r_cent_v[d] for d in range(min(12, len(ev)))) if ev else 0.0
            tot = mean_s * 0.45 + top_s * 0.30 + cos_s * 0.25
            scored_r.append((tot, cid))
        scored_r.sort(key=lambda x: (-x[0], x[1]))
        top10_ids = [cid for _, cid in scored_r[:10]]
        for cid in top10_ids:
            small_freq_across_roles[cid] = small_freq_across_roles.get(cid, 0) + 1
        top10_names = [card_meta.get(cid, {}).get("name", cid) for cid in top10_ids]
        print(f"  {role['name']} ({'+'.join(card_meta.get(s, {}).get('name', s) for s in sigs)}): {', '.join(top10_names)}")
    hub_sorted = sorted(small_freq_across_roles.items(), key=lambda x: (-x[1], x[0]))
    unique_total = len(small_freq_across_roles)
    max_repeat_card = f"{card_meta.get(hub_sorted[0][0], {}).get('name', hub_sorted[0][0])}({hub_sorted[0][1]}/6)" if hub_sorted else "无"
    print(f"  -> 6 角色共 60 个小聚类席位覆盖 {unique_total} 张不同卡牌（越高越无霸榜），最高跨角色出现频次: {max_repeat_card}")

    # 量化完整 N×N 稠密净协同矩阵（×1000 取整，兼顾 0.001 精度与极致文件体积）
    quant_matrix = [[int(round(syn_matrix[i][j] * 1000.0)) for j in range(n_base)] for i in range(n_base)]

    final_json = {
        "schema_version": "6.3",
        "simulation_meta": {
            "method": "godot_4_3_denoised_logit_mutual_z_pure_synergy_and_winning_deck_role_clustering",
            "upgraded_only_simulation": True,
            "includes_upgraded_variants": True,
            "includes_self_synergy": True,
            "pair_aggregation_rule": "mutual_z_doubly_centered(wald_gated_eb_logit_lift(K=65,self_K=45) + winning_deck_ppmi) [zero_hub_bias + diagonal_self_synergy]",
            "legacy_baseline_archive": "docs/data_tables/archive/card_synergy_clusters_v6.1_raw_linear.json",
            "role_clustering_method": "spherical_kmeans_on_top_winning_decks(k=6, common_or_uncommon_signatures)",
            "simulated_decks": total_decks,
            "simulated_matches": total_battles,
            "winning_decks_collected": len(all_winning_decks),
            "winning_decks_weighted": round(win_deck_total, 1),
            "deck_recipe": "3_strike + 3_defend + 10_upgraded_constructed(+) = 16_cards",
            "base_turn_draw": base_turn_draw,
            "indexed_non_basic_cards": n_base,
            "simulated_card_variants": len(pool_ids),
            "cluster_mode": "nested_whole_deck_ranking",
            "small_cluster_size": 10,
            "medium_cluster_size": 20,
            "large_cluster_size": 50,
            "small_cluster_min_size": 10,
            "card_top_cluster_limit": 5,
            "global_baseline": {
                "mean_win_rate": round(global_mean_wr, 4),
                "mean_battle_score": round(global_mean_sc, 2),
            },
            "benchmarks": bench_summary,
        },
        "roles": roles,
        "matrix_ids": base_ids,
        "synergy_matrix": quant_matrix,
        "embeddings": embeddings_out,
        "card_clusters": card_clusters_out,
    }
    # 紧凑写出矩阵行避免 165×165 展开成 3 万行
    existing_cluster_path.write_text(json.dumps(final_json, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    size_kb = existing_cluster_path.stat().st_size / 1024.0
    print(f"[merge] 已更新 {existing_cluster_path} ({n_base}×{n_base} 全量稠密矩阵 + 12维胜利向量，体积仅 {size_kb:.1f} KB)")

    write_reports(repo_root, final_json, card_meta, role_name_by_id)
    return 0


def write_reports(repo_root: Path, data: dict, card_meta: dict[str, dict], role_name_by_id: dict[str, str]) -> None:
    meta = data["simulation_meta"]
    bench = meta.get("benchmarks", {})
    active_benches = [b for b in BENCH_ORDER if b in bench]
    if not active_benches:
        active_benches = list(bench.keys())
    roles = data.get("roles", [])
    clusters = data.get("card_clusters", {})

    mc_counts: dict[str, int] = {}
    for v in clusters.values():
        mc = v["macro_cluster"]
        mc_counts[mc] = mc_counts.get(mc, 0) + 1

    rows_sorted = sorted(
        clusters.items(),
        key=lambda kv: (-float(kv[1]["battle_score"]), -float(kv[1]["win_rate"]), kv[0]),
    )

    def fmt_top(top_list: list[dict]) -> str:
        parts = []
        for it in top_list[:5]:
            nm = card_meta.get(it["id"], {}).get("name", it["id"])
            bmode = str(it.get("best_variant_pair", ""))
            other_plus = "+" if bmode.endswith("+") else ""
            lift = float(it.get("raw_lift", 0.0))
            sign = "+" if lift >= 0 else ""
            parts.append(f"{nm}{other_plus}({sign}{lift:.2f})")
        return " / ".join(parts)

    md_lines = [
        "# 尖塔构筑者 · Phase 6.0 整体卡组真战净协同与胜率总表",
        "",
        f"> **真实仿真规格**：驱动游戏本体 **Godot 4.3 `CombatController` + 四层全流派战术 AI**，共实打 **{meta['simulated_decks']} 套 16 张卡组（3 打击 + 3 防御 + 10 跨职业构筑牌，含原版与升级版+）× {len(active_benches)} 场黄金梯度标杆战 = {meta['simulated_matches']} 场真实战斗**（标准每回合抽 **{meta['base_turn_draw']} 张**，3 能量，80 血，完全跨职业无偏开放）。采用 **扣除单卡主效应的超加性净协同（Additive EB Net-Lift）+ 高胜率胜利卡组 PPMI + 12 维谱嵌入** 构建完整稠密矩阵，运行时对玩家当前整套卡组实时生成逐层嵌套的 **小(10) / 中(20) / 大(50)** 聚类！",
        "",
        "## 一、黄金梯度标杆战全局基准表现",
        "",
        "| 标杆遭遇战 | 实打场次 | 全局胜率 | 平均实战分(0~100) | 平均残血 | 胜局平均回合 |",
        "| :--- | :---: | :---: | :---: | :---: | :---: |",
    ]
    for b in active_benches:
        bi = bench[b]
        md_lines.append(
            f"| **{BENCH_CN.get(b, bi.get('name', b))}** | {bi['battles']} | **{bi['win_rate']*100:.1f}%** | "
            f"{bi['avg_score']:.1f} | {bi['avg_hp_pct']*100:.1f}% | {bi['avg_win_turns']:.1f} 回合 |"
        )

    md_lines += [
        "",
        "## 二、全牌库真实战绩与 Top-5 净协同伙伴（扣除单卡主效应，按实战分降序）",
        "",
        "| # | 卡牌名称 | Top-5 真战净协同伙伴（NetLift+PPMI） | 综合分 | 总胜率 | 白板 | 升级+ | 均残血 | 均回合 |",
        "| :---: | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |",
    ]

    csv_path = repo_root / "docs/data_tables/card_synergy_report.csv"
    html_records = []

    with csv_path.open("w", encoding="utf-8-sig", newline="") as cf:
        writer = csv.writer(cf)
        hdr = ["排名", "卡牌ID", "卡牌名称", "职业", "类型", "稀有度", "综合实战分", "总胜率", "白板胜率", "升级+胜率"]
        for b in active_benches:
            hdr.append(BENCH_CN.get(b, b) + "胜率")
        hdr += ["平均残血", "胜局平均回合", "采样次数", "Top5真战净协同伙伴"]
        writer.writerow(hdr)

        for rank, (cid, cv) in enumerate(rows_sorted, start=1):
            cm = card_meta.get(cid, {})
            nm = cm.get("name", cid)
            pl = cm.get("pool", "-")
            tp = cm.get("type_cn", "-")
            rr = cm.get("rarity", "common")
            rr_cn = cm.get("rarity_cn", rr)
            mc_id = cv["macro_cluster"]
            mc_nm = role_name_by_id.get(mc_id, mc_id)
            bs = cv.get("bench_stats", {})
            top_txt = fmt_top(cv.get("top_synergy", []))
            turns_str = f"{cv['avg_win_turns']:.1f}" if cv["avg_win_turns"] > 0 else "-"
            wr_base = cv.get("base_win_rate", cv["win_rate"])
            wr_upg = cv.get("upgraded_win_rate", cv["win_rate"])

            md_lines.append(
                f"| {rank} | **{nm}** ({rr_cn}) | {top_txt} | **{cv['battle_score']:.1f}** | "
                f"{cv['win_rate']*100:.1f}% | {wr_base*100:.1f}% | {wr_upg*100:.1f}% | {cv['avg_hp_pct']*100:.1f}% | {turns_str} |"
            )
            row_csv = [
                rank, cid, nm, pl, tp, rr_cn,
                f"{cv['battle_score']:.1f}", f"{cv['win_rate']*100:.1f}%",
                f"{wr_base*100:.1f}%", f"{wr_upg*100:.1f}%",
            ]
            bench_wrs = {}
            for b in active_benches:
                bwr = float(bs.get(b, {}).get("wr", 0.0))
                row_csv.append(f"{bwr*100:.1f}%")
                bench_wrs[b] = round(bwr * 100.0, 1)
            row_csv += [f"{cv['avg_hp_pct']*100:.1f}%", turns_str, cv["appearances"], top_txt]
            writer.writerow(row_csv)

            html_records.append({
                "idx": rank, "id": cid, "name": nm, "pool": pl, "type": tp,
                "rar": rr, "rar_cn": rr_cn, "mc_id": mc_id, "mc": mc_nm,
                "score": round(cv["battle_score"], 1),
                "wr": round(cv["win_rate"] * 100.0, 1),
                "wr_base": round(wr_base * 100.0, 1),
                "wr_upg": round(wr_upg * 100.0, 1),
                "b_wrs": bench_wrs,
                "hp": round(cv["avg_hp_pct"] * 100.0, 1),
                "turns": round(cv["avg_win_turns"], 1),
                "n": cv["appearances"],
                "top": top_txt,
            })

    (repo_root / "docs/data_tables/card_synergy_report.md").write_text("\n".join(md_lines) + "\n", encoding="utf-8")

    bcards_html = []
    for b in active_benches:
        bi = bench[b]
        bcards_html.append(
            f'<div class="bcard"><div class="btitle">{html.escape(BENCH_CN.get(b, bi.get("name", b)))}</div>'
            f'<div class="bstat">实打 {bi["battles"]} 场 · 胜率 <b>{bi["win_rate"]*100:.1f}%</b> · '
            f'均分 <b>{bi["avg_score"]:.1f}</b> · 均残血 {bi["avg_hp_pct"]*100:.1f}% · 胜局 {bi["avg_win_turns"]:.1f} 回合</div></div>'
        )

    role_cards_html = []
    for r in roles:
        s_parts = []
        for sid in r.get("signature_cards", []):
            cm = card_meta.get(sid, {})
            nm = cm.get("name", sid)
            rr = "蓝" if cm.get("rarity") == "uncommon" else "白"
            s_parts.append(f"<b>{html.escape(nm)}</b>({rr})")
        cstats = r.get("cluster_stats", {})
        top_cs = " / ".join(html.escape(str(x)) for x in cstats.get("top_cards", [])[:5])
        col = html.escape(str(r.get("theme_color", "#eab308")))
        style_cn = "远程" if str(r.get("combat_style", "")).startswith("ranged") else "近战"
        role_cards_html.append(
            f'<div class="bcard" style="border-color:{col}">'
            f'<div class="btitle" style="color:{col}">{html.escape(str(r["name"]))} · [{style_cn}]</div>'
            f'<div class="bstat">初始代表牌：{" + ".join(s_parts)}</div>'
            f'<div class="bstat">获胜卡组簇：{cstats.get("winning_deck_count", 0)} 套（均分 {cstats.get("avg_score", 0)}）</div>'
            f'<div class="bstat" style="color:#94a3b8;font-size:12px">高频套路：{top_cs}</div></div>'
        )

    bench_ths = "".join(f'<th>{html.escape(BENCH_CN.get(b, b))}</th>' for b in active_benches)
    bench_keys_js = json.dumps(active_benches, ensure_ascii=False)

    html_doc = f"""<!DOCTYPE html>
<html lang="zh-CN"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>尖塔构筑者 · Phase 6.0 整体卡组真战净协同总表</title>
<style>
body{{margin:0;background:#0b1120;color:#e2e8f0;font-family:-apple-system,BlinkMacSystemFont,'PingFang SC','Microsoft YaHei',sans-serif;line-height:1.5;}}
.wrap{{max-width:1420px;margin:0 auto;padding:16px 14px 48px;}}
h1{{color:#fef3c7;margin:6px 0 6px;font-size:23px;}} h2{{color:#fde68a;font-size:17px;margin:20px 0 10px;border-left:4px solid #eab308;padding-left:10px;}}
.note{{background:#111c33;border:1px solid #334155;border-radius:10px;padding:12px 14px;color:#cbd5e1;font-size:13px;margin-bottom:14px;}}
.bgrid{{display:grid;grid-template-columns:repeat(auto-fit,minmax(250px,1fr));gap:10px;margin-bottom:16px;}}
.bcard{{background:#0f1b30;border:1px solid #475569;border-radius:10px;padding:11px 14px;}}
.btitle{{font-weight:700;color:#fde047;font-size:15px;margin-bottom:4px;}} .bstat{{font-size:13px;color:#cbd5e1;}}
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
.syn-wrap{{display:flex;flex-wrap:wrap;gap:5px;min-width:220px;}}
.syn-pill{{display:inline-block;background:#172554;border:1px solid #3b82f6;color:#e0f2fe;padding:2px 7px;border-radius:6px;font-size:12px;white-space:nowrap;}}
.syn-pill b{{color:#fde047;margin-left:3px;font-weight:600;}}
.sc{{font-weight:700;color:#fde047;white-space:nowrap;}} .wr{{font-weight:700;color:#4ade80;white-space:nowrap;}} .subv{{color:#93c5fd;white-space:nowrap;}}
.toast{{position:fixed;bottom:20px;left:50%;transform:translateX(-50%);background:#15803d;color:#fff;padding:10px 18px;border-radius:999px;font-size:13px;display:none;z-index:99;}}
</style></head><body><div class="wrap">
<h1>尖塔构筑者 · Phase 6.0 整体卡组真战净协同总表</h1>
<div class="note"><b>Phase 6.0 整体卡组相关性算法：</b>共实打 <b>{meta['simulated_decks']} 套 16 张跨职业卡组（含全部升级版+，标准每回合抽 {meta['base_turn_draw']} 张）× {len(active_benches)} 场黄金梯度标杆战 = {meta['simulated_matches']} 场真战</b>。采用<b>超加性经验贝叶斯净交互提升（剥离单卡主效应 + 置信收缩消除胜者诅咒）</b>融合<b>高胜率胜利卡组 PPMI + 12 维谱嵌入</b>，运行时将玩家当前整套卡组作为整体动态排序，逐层嵌套划分 <b>小聚类(前10) / 中聚类(前20) / 大聚类(前50)</b>，100% 跨职业开放！</div>
<h2>一、黄金梯度标杆战全局基准表现</h2>
<div class="bgrid">{''.join(bcards_html)}</div>
<h2>二、以「全 12 职业高胜率获胜卡组」为单位聚类的 12 大涌现角色（反固化 0~1 费双白卡）</h2>
<div class="bgrid">{''.join(role_cards_html)}</div>
<h2>三、全 12 职业纯升级版(+)真战净协同总表</h2>
<div class="bar">
  <input id="q" placeholder="搜索卡牌名 / 协同伙伴名..." oninput="render()">
  <select id="fPool" onchange="render()"><option value="">全部 12 职业</option><option value="铁甲战士">铁甲战士</option><option value="静默猎手">静默猎手</option><option value="故障机器人">故障机器人</option><option value="储君">储君</option><option value="亡灵契约师">亡灵契约师</option><option value="愚者">愚者</option><option value="邪教徒">邪教徒</option><option value="工程师">工程师</option><option value="符文铁匠">符文铁匠</option><option value="蛇教赌徒">蛇教赌徒</option><option value="先知">先知</option><option value="地壳行者">地壳行者</option></select>
  <select id="fRar" onchange="render()"><option value="">全部稀有度</option><option value="common">白卡</option><option value="uncommon">蓝卡</option><option value="rare">金卡</option></select>
  <button class="blue" onclick="copyTableForDocs()">一键复制（粘贴进 Google Doc）</button>
  <button class="primary" onclick="downloadCSV()">下载 CSV</button>
</div>
<div class="tbl-wrap"><table id="tbl"><thead><tr>
  <th onclick="sortBy('name')">卡牌 ↕</th>
  <th>净协同最高的 5 张伙伴（扣除单卡主效应）</th>
  <th onclick="sortBy('score')">综合分 ↕</th>
  <th onclick="sortBy('wr')">总胜率 ↕</th>
  <th onclick="sortBy('wr_base')">白板胜率 ↕</th>
  <th onclick="sortBy('wr_upg')">升级+胜率 ↕</th>
  {bench_ths}
  <th onclick="sortBy('hp')">残血 ↕</th>
  <th onclick="sortBy('turns')">回合 ↕</th>
</tr></thead><tbody id="tbody"></tbody></table></div></div>
<div class="toast" id="toast"></div>
<script>
const DATA = {json.dumps(html_records, ensure_ascii=False)};
const BENCH_KEYS = {bench_keys_js};
let sortKey='score', sortAsc=false;
function toast(m){{const t=document.getElementById('toast');t.textContent=m;t.style.display='block';setTimeout(()=>t.style.display='none',2400);}}
function sortBy(k){{if(sortKey===k)sortAsc=!sortAsc;else{{sortKey=k;sortAsc=(k==='name'||k==='turns');}}render();}}
function getFiltered(){{
  const q=document.getElementById('q').value.trim().toLowerCase(),fp=document.getElementById('fPool').value,fa=document.getElementById('fRar').value;
  let rows=DATA.filter(r=>(!fp||r.pool===fp)&&(!fa||r.rar===fa||(fa==='rare'&&r.rar==='ancient'))&&(!q||r.name.toLowerCase().includes(q)||r.top.toLowerCase().includes(q)));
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
  document.getElementById('tbody').innerHTML=rows.map((r,i)=>{{
    const btds=BENCH_KEYS.map(k=>`<td class='subv'>${{(r.b_wrs[k]||0).toFixed(1)}}%</td>`).join('');
    return `<tr><td><div class="cname">${{i+1}}. ${{r.name}}</div><div class="cmeta"><span class="tag r-${{r.rar}}">${{r.rar_cn}}</span>${{r.pool}}</div></td><td><div class="syn-wrap">${{fmtPills(r.top)}}</div></td><td class='sc'>${{r.score.toFixed(1)}}</td><td class='wr'>${{r.wr.toFixed(1)}}%</td><td>${{r.wr_base.toFixed(1)}}%</td><td class='wr'>${{r.wr_upg.toFixed(1)}}%</td>${{btds}}<td>${{r.hp.toFixed(1)}}%</td><td>${{r.turns>0?r.turns.toFixed(1):'-'}}</td></tr>`;
  }}).join('');
}}
function downloadCSV(){{
  const rows=getFiltered();
  const hdr=['排名','卡牌ID','卡牌名称','职业','类型','稀有度','综合实战分','总胜率','白板胜率','升级+胜率'].concat(BENCH_KEYS).concat(['平均残血','胜局均回合','采样次数','Top5真战净协同伙伴']);
  const lines=[hdr.join(',')].concat(rows.map((r,i)=>[i+1,r.id,r.name,r.pool,r.type,r.rar_cn,r.score.toFixed(1),r.wr.toFixed(1)+'%',r.wr_base.toFixed(1)+'%',r.wr_upg.toFixed(1)+'%'].concat(BENCH_KEYS.map(k=>(r.b_wrs[k]||0).toFixed(1)+'%')).concat([r.hp.toFixed(1)+'%',r.turns>0?r.turns.toFixed(1):'-',r.n,r.top]).map(v=>'"'+String(v).replace(/"/g,'""')+'"').join(',')));
  const blob=new Blob(['\\ufeff'+lines.join('\\n')],{{type:'text/csv;charset=utf-8;'}});
  const a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download='phase6_whole_deck_synergy_report.csv';a.click();toast('已下载最新真战净协同 CSV 表格！');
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
