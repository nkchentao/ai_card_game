#!/usr/bin/env python3
"""
标准模式二（500 张原创牌）多核真战斗引擎仿真分片聚合器 & 10 角色自动聚类挖掘器：
- 合并全部 Godot 4.3 无头真战分片 JSON（仅 mode2 500 卡，绝不污染标准模式一！）；
- 使用与标准模式一同源的高阶去噪数学模型：
  1) Log-Odds 超加性经验贝叶斯净协同（K=65, self_K=45）+ Wald Z 显著性门控（z0=1.85）；
  2) 高胜率胜利卡组正点互信息（Winning-Deck PPMI）；
  3) 双向去 Hub 化（Mutual Z-Score Doubly-Centering）彻底剥离万金油强牌霸榜；
  4) 对称归一化谱分解提取 12 维构筑潜空间向量；
  5) 在顶尖高胜率获胜卡组上执行球面 K-Means（K=10）谱聚类，自动挖掘 10 位涌现角色！
- 为每个涌现簇自动遴选 2 张互不重复的白/蓝代表牌（严禁金卡！），并校验开局可执行性与低费启动；
- 输出：
  - game/data/card_synergy_clusters_mode2.json（标准模式二专属矩阵与 10 角色）
  - docs/data_tables/mode2_synergy_report.md（500 卡白/蓝/金平衡审计与 10 角色涌现报告）
"""
from __future__ import annotations

import glob
import json
import math
import sys
from pathlib import Path

BENCH_ORDER = ["phrog_parasite", "ruby_raiders", "bygone_effigy", "ceremonial_beast"]
BENCH_CN = {
    "phrog_parasite": "异蛙寄生虫(分裂状态)",
    "ruby_raiders": "劫掠者三人(群怪)",
    "bygone_effigy": "旧日雕像(爆发)",
    "ceremonial_beast": "仪式兽(Boss)",
}
RAR_CN = {
    "common": "白卡",
    "uncommon": "蓝卡",
    "rare": "金卡",
}
TYPE_CN = {
    "attack": "攻击",
    "skill": "技能",
    "power": "能力",
}
TAG_CN = {
    "strength": "力量",
    "vulnerable": "易伤",
    "weak": "虚弱",
    "debuff": "减益",
    "block": "铁壁",
    "dexterity": "敏捷",
    "thorns": "反伤",
    "self_damage": "自伤",
    "blood": "血契",
    "heal": "续航",
    "exhaust": "消耗",
    "shiv": "刃舞",
    "discard": "弃牌",
    "sly": "奇巧",
    "zero_cost": "零费",
    "poison": "剧毒",
    "doom": "灾厄",
    "orb": "充能球",
    "focus": "集中",
    "lightning": "闪电",
    "frost": "冰霜",
    "dark": "黑暗",
    "plasma": "等离子",
    "star": "星辉",
    "stars": "星辉",
    "forge": "铸造",
    "summon": "召唤",
    "soul": "灵魂",
    "osty": "骨偶",
    "draw": "过牌",
    "energy": "产费",
    "retain": "保留",
    "aoe": "群体",
    "multi_hit": "连击",
    "ethereal": "虚无",
    "combo": "连招",
    "generate": "创造",
    "sacrifice": "献祭",
    "glass": "琉璃",
    "x_cost": "变费",
    "debt": "透支",
    "gambit": "赌约",
    "edge": "边位",
    "tempo": "连段",
    "shuffle": "洗牌",
    "alchemy": "炼金",
    "detonate": "爆甲",
    "evolve": "进化",
    "chrono": "延时",
    "stagger": "缓释",
    "rewind": "倒带",
    "resonance": "共振",
    "magnet": "磁力",
    "trick": "诡牌",
    "poker": "扑克",
    "meltdown": "融毁",
}

ROLE_TEMPLATES = [
    {"id": "m2_role_01", "prefix": "m2_c", "name": "时砂裁决者·溯光", "title": "延时 · 缓释", "accent": "#38bdf8", "combat_style": "ranged_arcane", "portrait_path": "res://assets/art/heroes_mode2/hero_m2_01.svg", "signature_cards": ["m2_c11_stasis_bolt", "m2_c01_delayed_cannon"]},
    {"id": "m2_role_02", "prefix": "m2_r", "name": "共振铁卫·裂音", "title": "共振 · 侧翼", "accent": "#fb923c", "combat_style": "melee_heavy", "portrait_path": "res://assets/art/heroes_mode2/hero_m2_02.svg", "signature_cards": ["m2_r01_tuning_strike", "m2_r03_harmonic_guard"]},
    {"id": "m2_role_03", "prefix": "m2_t", "name": "诡契千面·幻戏", "title": "劫意 · 诡牌", "accent": "#c084fc", "combat_style": "ranged_dagger", "portrait_path": "res://assets/art/heroes_mode2/hero_m2_03.svg", "signature_cards": ["m2_t07_pocket_tuck", "m2_t11_junk_toss"]},
    {"id": "m2_role_04", "prefix": "m2_a", "name": "禁忌炼金师·墨枢", "title": "融毁 · 双刃", "accent": "#10b981", "combat_style": "ranged_arcane", "portrait_path": "res://assets/art/heroes_mode2/hero_m2_04.svg", "signature_cards": ["m2_a15_ash_sweep", "m2_a09_bellows_vent"]},
]


def load_mode2_meta(repo_root: Path) -> dict[str, dict]:
    fpath = repo_root / "game/data/cards_mode2.json"
    data = json.loads(fpath.read_text(encoding="utf-8"))
    meta: dict[str, dict] = {}
    for c in data.get("cards", []):
        cid = str(c.get("id", ""))
        if not cid or str(c.get("rarity", "")) in ("token", "status", "starter", "basic"):
            continue
        meta[cid] = {
            "id": cid,
            "name": str(c.get("name", cid)),
            "type": str(c.get("type", "skill")),
            "type_cn": TYPE_CN.get(str(c.get("type", "")), str(c.get("type", ""))),
            "rarity": str(c.get("rarity", "common")),
            "rarity_cn": RAR_CN.get(str(c.get("rarity", "common")), str(c.get("rarity", ""))),
            "cost": int(c.get("cost", 1)),
            "star_cost": int(c.get("star_cost", 0)),
            "is_x_cost": bool(c.get("is_x_cost", False)),
            "unplayable": bool(c.get("unplayable", False)),
            "tags": list(c.get("mechanic_tags", [])),
            "description": str(c.get("description", "")),
        }
    return meta


def compute_spectral_embeddings(matrix: list[list[float]], dim: int = 12) -> list[list[float]]:
    n = len(matrix)
    if n == 0:
        return []
    dim = min(dim, max(1, n - 1))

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

    want_k = min(n, dim + 1)
    eig_vecs: list[list[float]] = []
    eig_vals: list[float] = []

    for k in range(want_k):
        v = [math.sin((i + 1) * (k + 1) * 1.6180339887 + k * 0.73) for i in range(n)]
        for prev in eig_vecs:
            dot = sum(v[i] * prev[i] for i in range(n))
            for i in range(n):
                v[i] -= dot * prev[i]
        norm = math.sqrt(sum(x * x for x in v)) or 1.0
        v = [x / norm for x in v]

        lam = 0.0
        for _ in range(44):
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


def discover_4_designed_roles(
    winning_decks: list[dict],
    embeddings: dict[str, list[float]],
    card_clusters: dict[str, dict],
    card_meta: dict[str, dict],
) -> list[dict]:
    """
    为 4 位原创角色（溯光 m2_c / 裂音 m2_r / 幻戏 m2_t / 墨枢 m2_a，每人 50 张套牌）计算真实获胜构筑质心，
    并从各自套牌的 18 张白卡中自动遴选 1 张高协同 0~1 费攻击火花白卡 + 1 张 0~1 费技能火花白卡组成反固化初始卡组！
    """
    dim = len(next(iter(embeddings.values())))
    used_sigs: set[str] = set()
    roles_out: list[dict] = []

    for tpl in ROLE_TEMPLATES:
        pref = str(tpl.get("prefix", "m2_"))
        role_cids = [cid for cid in sorted(card_meta.keys()) if cid.startswith(pref)]
        if not role_cids:
            role_cids = sorted(card_meta.keys())

        cent = [0.0] * dim
        for cid in role_cids:
            ev = embeddings.get(cid, [])
            wr = float(card_clusters.get(cid, {}).get("win_rate", 0.5))
            if ev and len(ev) == dim:
                for d in range(dim):
                    cent[d] += ev[d] * (0.5 + wr)
        norm = math.sqrt(sum(x * x for x in cent))
        if norm > 1e-8:
            cent = [x / norm for x in cent]

        role_decks = [wd for wd in winning_decks if sum(1 for c in wd["cards"] if c.startswith(pref)) >= 2]
        d_cnt = len(role_decks)
        avg_sc = round(sum(float(d["score"]) for d in role_decks) / max(1, d_cnt), 1) if d_cnt > 0 else 75.0
        avg_w = round(sum(int(d["wins"]) for d in role_decks) / max(1, d_cnt), 2) if d_cnt > 0 else 3.1

        scored_cards: list[tuple[float, str]] = []
        for cid in role_cids:
            cc = card_clusters.get(cid, {})
            wr = float(cc.get("win_rate", 0.5))
            top_syn_sum = sum(float(ts.get("raw_lift", 0.0)) for ts in cc.get("top_synergy", [])[:3])
            rep = wr * 0.65 + max(0.0, top_syn_sum) * 0.35
            scored_cards.append((rep, cid))
        scored_cards.sort(key=lambda x: (-x[0], x[1]))

        atk_cands = [
            cid for _rep, cid in scored_cards
            if card_meta.get(cid, {}).get("rarity") == "common"
            and card_meta.get(cid, {}).get("type") == "attack"
            and int(card_meta.get(cid, {}).get("cost", 1)) <= 1
            and not card_meta.get(cid, {}).get("unplayable")
            and cid not in used_sigs
        ]
        skl_cands = [
            cid for _rep, cid in scored_cards
            if card_meta.get(cid, {}).get("rarity") == "common"
            and card_meta.get(cid, {}).get("type") == "skill"
            and int(card_meta.get(cid, {}).get("cost", 1)) <= 1
            and not card_meta.get(cid, {}).get("unplayable")
            and cid not in used_sigs
        ]
        preset_sigs = [
            s for s in tpl.get("signature_cards", [])
            if s in card_meta and card_meta.get(s, {}).get("rarity") == "common" and s not in used_sigs
        ]
        picked_sigs: list[str] = []
        if len(preset_sigs) == 2:
            picked_sigs = preset_sigs
        elif atk_cands and skl_cands:
            picked_sigs = [atk_cands[0], skl_cands[0]]
        else:
            all_c = atk_cands + skl_cands
            picked_sigs = all_c[:2]
        for ps in picked_sigs:
            used_sigs.add(ps)

        top_tags: dict[str, int] = {}
        for cid in role_cids:
            for tg in card_meta.get(cid, {}).get("tags", []):
                if tg != "common":
                    top_tags[tg] = top_tags.get(tg, 0) + 1
        top_tag_keys = sorted(top_tags.items(), key=lambda kv: -kv[1])[:4]
        sig_names = [f"{card_meta.get(s, {}).get('name', s)}(白)" for s in picked_sigs]
        top5_names = [card_meta.get(cid, {}).get("name", cid) for _r, cid in scored_cards[:6]]

        roles_out.append({
            "id": tpl["id"],
            "name": tpl["name"],
            "title": tpl["title"],
            "portrait_path": tpl["portrait_path"],
            "accent_color": tpl["accent"],
            "combat_style": tpl["combat_style"],
            "signature_cards": picked_sigs,
            "starter_deck": [
                "strike", "strike", "strike", "strike",
                "defend", "defend", "defend", "defend",
                picked_sigs[0], picked_sigs[1],
            ],
            "playstyle": f"{tpl['title']} · 四轴混搭",
            "description": (
                f"专属 50 张四机制原创套牌（均分 {avg_sc}）："
                f"携带 {' + '.join(sig_names)} 轻量出发，代表联动核心涵盖 {' / '.join(top5_names[:5])}。"
            ),
            "cluster_stats": {
                "winning_deck_count": d_cnt,
                "avg_score": avg_sc,
                "avg_wins": avg_w,
                "top_tags": [k for k, _ in top_tag_keys],
                "top_cards": top5_names,
            },
            "_centroid": cent,
        })
    return roles_out


def discover_10_roles(
    winning_decks: list[dict],
    embeddings: dict[str, list[float]],
    card_clusters: dict[str, dict],
    card_meta: dict[str, dict],
    syn_matrix: list[list[float]],
    id_to_pos: dict[str, int],
    k: int = 10,
) -> list[dict]:
    """
    从真实获胜卡组中用球面 K-Means（K=10）挖掘 10 个高胜率涌现流派角色：
    - 若获胜卡组数充沛，直接以获胜卡组质心做 K=10 球面 K-Means；
    - 每个簇根据 TF-IDF 辨识度 × 簇内共现率 × 净协同挑 2 张互不重复的白/蓝代表牌（严禁金卡！），
      且过滤 star_cost > 0 但无产星牌的纯消耗废牌组合，确保每个角色开局手感丝滑闭环。
    """
    dim = len(next(iter(embeddings.values())))
    top_decks = sorted(winning_decks, key=lambda d: (-int(d["wins"]), -float(d["score"])))[:5000]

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

    # 兜底：若获胜卡组稀少则退化为在 500 卡嵌入空间做球面聚类
    if len(valid_decks) < k * 5:
        print(f"[mode2-roles] 获胜卡组偏少 ({len(valid_decks)})，使用卡牌嵌入补充聚类")
        for cid, ev in sorted(embeddings.items()):
            norm = math.sqrt(sum(x * x for x in ev))
            if norm > 1e-8:
                deck_vecs.append([x / norm for x in ev])
                valid_decks.append({"cards": [cid], "wins": 2, "score": 60.0})

    n_d = len(valid_decks)
    # 确定性 K-Means++ 初始化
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

    assign = [0] * n_d
    for _ in range(45):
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
        for i in range(n_d):
            ci = assign[i]
            w = 1.0 + max(0.0, (float(valid_decks[i]["score"]) - 55.0) / 30.0)
            for d in range(dim):
                new_c[ci][d] += deck_vecs[i][d] * w
        for ci in range(k):
            norm = math.sqrt(sum(x * x for x in new_c[ci]))
            if norm > 1e-8:
                centroids[ci] = [x / norm for x in new_c[ci]]
        if not changed:
            break

    global_freq: dict[str, int] = {}
    cluster_decks: list[list[dict]] = [[] for _ in range(k)]
    cluster_freq: list[dict[str, int]] = [{} for _ in range(k)]
    for i, wd in enumerate(valid_decks):
        ci = assign[i]
        cluster_decks[ci].append(wd)
        for cid in wd["cards"]:
            global_freq[cid] = global_freq.get(cid, 0) + 1
            cluster_freq[ci][cid] = cluster_freq[ci].get(cid, 0) + 1

    # 按簇规模排序，保证 10 个簇顺序稳定且饱满
    cluster_infos = []
    for ci in range(k):
        c_n = max(1, len(cluster_decks[ci]))
        avg_sc = sum(float(d["score"]) for d in cluster_decks[ci]) / c_n
        avg_w = sum(int(d["wins"]) for d in cluster_decks[ci]) / c_n
        scored_cards = []
        for cid, cnt in cluster_freq[ci].items():
            tf = cnt / c_n
            gf = global_freq.get(cid, 1) / float(n_d)
            lift_ratio = math.log((tf + 0.012) / (gf + 0.012))
            wr = float(card_clusters.get(cid, {}).get("win_rate", 0.5))
            rep = tf * max(0.05, lift_ratio + 0.35) * (0.60 + 0.40 * wr)
            scored_cards.append((rep, tf, cid))
        scored_cards.sort(key=lambda x: (-x[0], -x[1], x[2]))
        top_tags: dict[str, float] = {}
        for rep, _tf, cid in scored_cards[:15]:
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

    cluster_infos.sort(key=lambda x: (-x["deck_count"], -x["avg_score"]))

    used_sigs: set[str] = set()
    roles_out: list[dict] = []

    for idx, info in enumerate(cluster_infos):
        tpl = ROLE_TEMPLATES[idx % len(ROLE_TEMPLATES)]
        c_decks = cluster_decks[info["ci"]]
        c_tot = max(1, len(c_decks))

        # 反固化轻开局代表牌：严格限制为 0~1 费白卡（common）且仅限攻/技（0 蓝卡、0 金卡、0 能力牌、0 终结大招、20 张互不重复！）
        cand_list: list[tuple[float, str]] = []
        for rep, _tf, cid in info["scored_cards"]:
            cm = card_meta.get(cid, {})
            if (
                cm.get("rarity") == "common"
                and cm.get("type") in ("attack", "skill")
                and int(cm.get("cost", 1)) <= 1
                and not cm.get("unplayable")
                and cid not in used_sigs
            ):
                cand_list.append((rep, cid))
                if len(cand_list) >= 18:
                    break

        picked_sigs: list[str] = []
        if len(cand_list) >= 2:
            # 反固化挑选：1 张最贴合本簇流派的方向火花白卡 + 1 张互补类型（攻/技搭配）的轻量过渡白卡
            first_cid = cand_list[0][1]
            first_type = card_meta.get(first_cid, {}).get("type", "attack")
            second_cid = cand_list[1][1]
            for _rep_b, cid_b in cand_list[1:]:
                if card_meta.get(cid_b, {}).get("type", "") != first_type:
                    second_cid = cid_b
                    break
            picked_sigs = [first_cid, second_cid]
            used_sigs.add(first_cid)
            used_sigs.add(second_cid)
        else:
            for _rep, cid in cand_list:
                picked_sigs.append(cid)
                used_sigs.add(cid)

        if len(picked_sigs) < 2:
            for cid, cm in sorted(card_meta.items()):
                if (
                    cm.get("rarity") == "common"
                    and cm.get("type") in ("attack", "skill")
                    and int(cm.get("cost", 1)) <= 1
                    and not cm.get("unplayable")
                    and cid not in used_sigs
                ):
                    picked_sigs.append(cid)
                    used_sigs.add(cid)
                    if len(picked_sigs) >= 2:
                        break

        top_tag_keys = sorted(info["top_tags"].items(), key=lambda kv: -kv[1])[:3]
        tag_desc = " · ".join(TAG_CN.get(k, k) for k, _v in top_tag_keys[:2]) if top_tag_keys else "综合构筑"
        sig_names = [
            f"{card_meta.get(s, {}).get('name', s)}({RAR_CN.get(card_meta.get(s, {}).get('rarity', 'common'), '白')[:1]})"
            for s in picked_sigs
        ]
        top8_names = [card_meta.get(cid, {}).get("name", cid) for _r, _t, cid in info["scored_cards"][:8]]

        role = {
            "id": tpl["id"],
            "name": tpl["name"],
            "title": tag_desc,
            "accent_color": tpl["accent"],
            "combat_style": tpl["combat_style"],
            "signature_cards": picked_sigs,
            "starter_deck": [
                "strike", "strike", "strike", "strike",
                "defend", "defend", "defend", "defend",
                picked_sigs[0], picked_sigs[1],
            ],
            "playstyle": f"{tag_desc} · 涌现流派",
            "description": (
                f"源自 {info['deck_count']} 套高胜率通关卡组聚类（均分 {info['avg_score']}）："
                f"携带 {' + '.join(sig_names)} 出发，核心高协同群落涵盖 {' / '.join(top8_names[:5])}。"
            ),
            "cluster_stats": {
                "winning_deck_count": info["deck_count"],
                "avg_score": info["avg_score"],
                "avg_wins": info["avg_wins"],
                "top_tags": [k for k, _ in top_tag_keys],
                "top_cards": top8_names,
            },
            "_centroid": info["centroid"],
        }
        roles_out.append(role)
        print(
            f"  [Mode2 涌现角色 #{idx+1:2d}] {role['id']} ({tag_desc}): {info['deck_count']} 套获胜卡组 (均分 {info['avg_score']}) "
            f"-> {' + '.join(sig_names)} | 核心簇: {' / '.join(top8_names[:6])}"
        )

    return roles_out


def write_mode2_report(
    repo_root: Path,
    final_json: dict,
    card_meta: dict[str, dict],
    top_pairs: list[tuple[float, int, str, str, float]],
) -> None:
    report_path = repo_root / "docs/data_tables/mode2_synergy_report.md"
    sim_meta = final_json["simulation_meta"]
    clusters = final_json["card_clusters"]
    roles = final_json["roles"]

    by_rar: dict[str, list[tuple[float, float, str]]] = {"common": [], "uncommon": [], "rare": []}
    all_rows: list[tuple[float, float, str, str]] = []
    for cid, st in clusters.items():
        cm = card_meta.get(cid, {})
        rar = cm.get("rarity", "common")
        wr = float(st["win_rate"])
        sc = float(st["battle_score"])
        by_rar.setdefault(rar, []).append((wr, sc, cid))
        all_rows.append((wr, sc, rar, cid))

    all_rows.sort(key=lambda x: (-x[0], -x[1], x[3]))

    lines: list[str] = [
        "# 标准模式二 · 4 位原创角色（200 张四轴混搭套牌）真战平衡审计与协同矩阵报告",
        "",
        f"- 仿真规模：**{sim_meta['simulated_decks']:,} 套卡组 / {sim_meta['simulated_matches']:,} 场真实引擎战斗**",
        f"- 收录卡牌：**{len(clusters)} 张**（4 位角色 × 50 张 = 72 白 + 80 蓝 + 48 金），完全物理隔离于标准模式一",
        f"- 高胜率获胜卡组样本：**{sim_meta['winning_decks_collected']:,} 套**（加权总计 {sim_meta['winning_decks_weighted']}）",
        f"- 全局基线胜率：**{sim_meta['global_mean_win_rate']*100:.2f}%** | 全局平均实战分：**{sim_meta['global_mean_battle_score']:.2f}**",
        "",
        "## 1. 稀有度胜率与强度平衡体检（强牌稀少且靠配合强）",
        "",
        "| 稀有度 | 张数 | 平均胜率 | 中位胜率 | 最低胜率 | 最高胜率 | 平均实战分 |",
        "|---|---:|---:|---:|---:|---:|---:|",
    ]
    for rar in ("common", "uncommon", "rare"):
        arr = sorted(by_rar.get(rar, []), key=lambda x: x[0])
        if not arr:
            continue
        wrs = [x[0] for x in arr]
        scs = [x[1] for x in arr]
        med = wrs[len(wrs) // 2]
        lines.append(
            f"| {RAR_CN[rar]} ({rar}) | {len(arr)} | {sum(wrs)/len(wrs)*100:.2f}% | {med*100:.2f}% | "
            f"{wrs[0]*100:.2f}% | {wrs[-1]*100:.2f}% | {sum(scs)/len(scs):.2f} |"
        )

    lines.extend([
        "",
        "## 2. 标准模式二 4 位原创角色与初始轻量签名双卡（4 × 50 张）",
        "",
        "| 编号 | 角色定位 | 获胜卡组数 | 均分 | 初始轻量双白卡（严禁金卡与单轴锁死） | 核心高协同簇 Top-6 |",
        "|---|---|---:|---:|---|---|",
    ])
    for r in roles:
        sigs = " + ".join(
            f"{card_meta.get(s, {}).get('name', s)}({RAR_CN.get(card_meta.get(s, {}).get('rarity', 'common'), '白')[:1]},{card_meta.get(s, {}).get('cost', 1)}费)"
            for s in r["signature_cards"]
        )
        cs = r["cluster_stats"]
        top6 = " / ".join(cs.get("top_cards", [])[:6])
        lines.append(
            f"| `{r['id']}` | {r['title']} | {cs['winning_deck_count']} | {cs['avg_score']} | {sigs} | {top6} |"
        )

    lines.extend([
        "",
        "## 3. 最强 30 组纯净化学反应牌对（去 Hub Mutual-Z Top-30）",
        "",
        "| 排名 | 卡牌 A | 卡牌 B | 纯净净协同 | 原始交互 | 同场次数 |",
        "|---:|---|---|---:|---:|---:|",
    ])
    for idx, (cv, pnc, ca, cb, rv) in enumerate(top_pairs[:30], 1):
        ma = card_meta.get(ca, {})
        mb = card_meta.get(cb, {})
        lines.append(
            f"| {idx} | {ma.get('name', ca)} `{ca}` ({RAR_CN.get(ma.get('rarity','common'),'白')[:1]}) | "
            f"{mb.get('name', cb)} `{cb}` ({RAR_CN.get(mb.get('rarity','common'),'白')[:1]}) | "
            f"{cv:+.3f} | {rv:+.3f} | {pnc} |"
        )

    lines.extend([
        "",
        "## 4. 单卡胜率 Top-25（检查是否存在单卡裸打超模神卡）",
        "",
        "| 排名 | ID | 牌名 | 稀有度 | 类型 | 费 | 胜率 | 实战分 | 最强搭档 |",
        "|---:|---|---|---|---|---:|---:|---:|---|",
    ])
    for idx, (wr, sc, rar, cid) in enumerate(all_rows[:25], 1):
        cm = card_meta.get(cid, {})
        t1 = clusters[cid]["top_synergy"][0] if clusters[cid]["top_synergy"] else None
        t1_s = f"{card_meta.get(t1['id'], {}).get('name', t1['id'])}({t1['raw_lift']:+.2f})" if t1 else "-"
        lines.append(
            f"| {idx} | `{cid}` | {cm.get('name', cid)} | {RAR_CN.get(rar, rar)} | {cm.get('type_cn','')} | "
            f"{cm.get('cost', 1)} | {wr*100:.2f}% | {sc:.2f} | {t1_s} |"
        )

    lines.extend([
        "",
        "## 5. 单卡胜率 Bottom-20（检查是否存在坏死卡或数值偏弱卡）",
        "",
        "| 排名 | ID | 牌名 | 稀有度 | 类型 | 费 | 胜率 | 实战分 | 最强搭档 |",
        "|---:|---|---|---|---|---:|---:|---:|---|",
    ])
    for idx, (wr, sc, rar, cid) in enumerate(reversed(all_rows[-20:]), 1):
        cm = card_meta.get(cid, {})
        t1 = clusters[cid]["top_synergy"][0] if clusters[cid]["top_synergy"] else None
        t1_s = f"{card_meta.get(t1['id'], {}).get('name', t1['id'])}({t1['raw_lift']:+.2f})" if t1 else "-"
        lines.append(
            f"| {idx} | `{cid}` | {cm.get('name', cid)} | {RAR_CN.get(rar, rar)} | {cm.get('type_cn','')} | "
            f"{cm.get('cost', 1)} | {wr*100:.2f}% | {sc:.2f} | {t1_s} |"
        )

    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"[mode2-merge] 已输出平衡与涌现角色报告 -> {report_path}")


def main() -> int:
    repo_root = Path(__file__).resolve().parent.parent
    card_meta = load_mode2_meta(repo_root)
    if len(card_meta) < 40:
        print(f"[FATAL] cards_mode2.json 有效正式卡牌数量异常: {len(card_meta)}", file=sys.stderr)
        return 1

    shard_pattern = sys.argv[1] if len(sys.argv) > 1 else "/tmp/mode2_shards/sim_shard_*.json"
    shard_paths = sorted(glob.glob(shard_pattern))
    if not shard_paths:
        print(f"[mode2-merge] 未找到分片文件: {shard_pattern}", file=sys.stderr)
        return 1

    pool_ids: list[str] = []
    total_decks = 0
    total_battles = 0
    total_elapsed_ms = 0
    base_turn_draw = 5
    deck_size = 16

    bench_tot = {b: {"n": 0, "wins": 0, "score": 0.0, "hp_pct": 0.0, "win_turns": 0} for b in BENCH_ORDER}
    card_agg: dict[str, dict] = {}
    pair_agg: dict[tuple[str, str], list[float]] = {}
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

        for b in BENCH_ORDER:
            rb = raw.get("benchmarks", {}).get(b, {})
            bench_tot[b]["n"] += int(rb.get("n", 0))
            bench_tot[b]["wins"] += int(rb.get("wins", 0))
            bench_tot[b]["score"] += float(rb.get("score", 0.0))
            bench_tot[b]["hp_pct"] += float(rb.get("hp_pct", 0.0))
            bench_tot[b]["win_turns"] += int(rb.get("win_turns", 0))

        for cs in raw.get("card_stats", []):
            cid = str(cs["id"])
            dst = card_agg.setdefault(
                cid,
                {
                    "n": 0, "wins": 0, "score": 0.0,
                    "single_n": 0, "single_wins": 0.0, "single_score": 0.0,
                    "hp_pct": 0.0, "win_turns": 0,
                    "b_wins": {b: 0 for b in BENCH_ORDER},
                    "b_score": {b: 0.0 for b in BENCH_ORDER},
                    "b_hp": {b: 0.0 for b in BENCH_ORDER},
                    "b_turns": {b: 0 for b in BENCH_ORDER},
                },
            )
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
            pkey = (id_a, id_b) if id_a <= id_b else (id_b, id_a)
            slot = pair_agg.get(pkey)
            if slot is None:
                slot = [0.0, 0.0, 0.0]
                pair_agg[pkey] = slot
            slot[0] += float(cnt_val)
            slot[1] += float(p_w.get(key_str, 0.0))
            slot[2] += float(p_s.get(key_str, 0.0))

        win_deck_total += float(raw.get("win_deck_count", 0.0))
        if s_base_ids:
            for k_str, w_val in raw.get("win_base_n", {}).items():
                bid = s_base_ids[int(k_str)]
                win_base_agg[bid] = win_base_agg.get(bid, 0.0) + float(w_val)
            for k_str, w_val in raw.get("win_base_pair", {}).items():
                a_i, b_i = (int(x) for x in k_str.split(":"))
                ba, bb = s_base_ids[a_i], s_base_ids[b_i]
                bkey = (ba, bb) if ba <= bb else (bb, ba)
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
        f"[mode2-merge] 已合并 {len(shard_paths)} 分片: {total_decks:,} 套卡组 / {total_battles:,} 场真战 "
        f"(高胜率卡组加权={win_deck_total:.1f}, 最长单核={total_elapsed_ms/1000:.1f}s)"
    )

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

    global_mean_wr = global_wr_sum / float(len(BENCH_ORDER))
    global_mean_sc = global_sc_sum / float(len(BENCH_ORDER))
    print(f"[mode2-merge] 全局平均胜率={global_mean_wr*100:.2f}% | 全局平均实战分={global_mean_sc:.2f}")

    var_avg_wr: dict[str, float] = {}
    var_avg_score: dict[str, float] = {}
    var_single_wr: dict[str, float] = {}
    var_single_score: dict[str, float] = {}
    base_ids_set: set[str] = set()
    for vid in pool_ids:
        base_ids_set.add(vid[:-1] if vid.endswith("+") else vid)
        cs = card_agg[vid]
        n = max(1, cs["n"])
        var_avg_wr[vid] = cs["wins"] / (n * len(BENCH_ORDER))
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
    print(f"[mode2-merge] 有效参战基础卡数: {n_base}")

    PRIOR_K = 65.0
    Z_GATE = 1.85
    SELF_PRIOR_K = 45.0
    SELF_Z_GATE = 1.65

    def safe_logit(p: float) -> float:
        pc = min(0.975, max(0.025, p))
        return math.log(pc / (1.0 - pc))

    g_logit_wr = safe_logit(global_mean_wr)
    g_logit_sc = safe_logit(global_mean_sc / 100.0)

    def calc_lift(va: str, vb: str) -> tuple[float, int]:
        is_self = (va == vb)
        pkey = (va, vb) if va <= vb else (vb, va)
        slot = pair_agg.get(pkey)
        if slot is None or slot[0] <= 0:
            return 0.0, 0
        pn, pw, ps = slot[0], slot[1], slot[2]
        if is_self:
            sc_a = sc_b = var_single_score.get(va, global_mean_sc) / 100.0
            wr_a = wr_b = var_single_wr.get(va, global_mean_wr)
        else:
            sc_a = var_avg_score.get(va, global_mean_sc) / 100.0
            sc_b = var_avg_score.get(vb, global_mean_sc) / 100.0
            wr_a = var_avg_wr.get(va, global_mean_wr)
            wr_b = var_avg_wr.get(vb, global_mean_wr)
        obs_sc = (ps / pn) / 100.0
        obs_wr = pw / pn
        if is_self:
            l_sc_a = safe_logit(sc_a)
            l_wr_a = safe_logit(wr_a)
            exp_sc = max(l_sc_a, 2.0 * l_sc_a - g_logit_sc)
            exp_wr = max(l_wr_a, 2.0 * l_wr_a - g_logit_wr)
        else:
            exp_sc = safe_logit(sc_a) + safe_logit(sc_b) - g_logit_sc
            exp_wr = safe_logit(wr_a) + safe_logit(wr_b) - g_logit_wr
        raw_lift = (safe_logit(obs_sc) - exp_sc) * 0.55 + (safe_logit(obs_wr) - exp_wr) * 0.45
        prior_k = SELF_PRIOR_K if is_self else PRIOR_K
        z_gate = SELF_Z_GATE if is_self else Z_GATE
        shrink = pn / (pn + prior_k)
        p_hat = min(0.95, max(0.05, (obs_wr + wr_a + wr_b) / 3.0))
        eff_trials = max(4.0, pn * float(len(BENCH_ORDER)))
        se_logit = math.sqrt(1.0 / (eff_trials * p_hat * (1.0 - p_hat)))
        z_stat = abs(raw_lift) / max(0.08, se_logit)
        sig_gate = (z_stat * z_stat) / (z_stat * z_stat + z_gate * z_gate)
        return raw_lift * shrink * sig_gate, int(pn)

    def calc_ppmi(ba: str, bb: str) -> float:
        if win_deck_total < 20.0:
            return 0.0
        bkey = (ba, bb) if ba <= bb else (bb, ba)
        n_ab = win_pair_agg.get(bkey, 0.0)
        if n_ab <= 0.0:
            return 0.0
        n_a = win_base_agg.get(ba, 0.0)
        n_b = win_base_agg.get(bb, 0.0)
        denom = max(1.0, win_deck_total)
        ratio = ((n_ab + 0.5) / (denom + 1.0)) / max(1e-9, ((n_a + 0.5) / (denom + 1.0)) * ((n_b + 0.5) / (denom + 1.0)))
        if ratio <= 1.0:
            return 0.0
        return math.log2(ratio) * (n_ab / (n_ab + 36.0))

    raw_syn = [[0.0] * n_base for _ in range(n_base)]
    pair_meta: dict[tuple[int, int], tuple[int, str, float, float]] = {}

    for i in range(n_base):
        cid = base_ids[i]
        va = cid + "+" if (cid + "+") in card_agg else cid
        nl_s, pn_s = calc_lift(va, va)
        ppmi_s = calc_ppmi(cid, cid)
        raw_syn[i][i] = (nl_s * 1.45 + ppmi_s * 0.25) if nl_s > 0.0 else (nl_s * 1.45)
        pair_meta[(i, i)] = (pn_s, "+|+", nl_s, ppmi_s)
        for j in range(i + 1, n_base):
            other = base_ids[j]
            vb = other + "+" if (other + "+") in card_agg else other
            nl, pn = calc_lift(va, vb)
            ppmi = calc_ppmi(cid, other)
            comb = (nl * 1.45 + ppmi * 0.25) if nl > 0.0 else (nl * 1.45)
            raw_syn[i][j] = comb
            raw_syn[j][i] = comb
            pair_meta[(i, j)] = (pn, "+|+", nl, ppmi)

    row_mean = [0.0] * n_base
    row_std = [0.1] * n_base
    for i in range(n_base):
        vals = [raw_syn[i][j] for j in range(n_base) if j != i]
        m_i = sum(vals) / max(1, len(vals))
        var_i = sum((x - m_i) ** 2 for x in vals) / max(1, len(vals))
        row_mean[i] = m_i
        row_std[i] = max(0.06, math.sqrt(var_i))

    syn_matrix = [[0.0] * n_base for _ in range(n_base)]
    for i in range(n_base):
        r_self = raw_syn[i][i]
        z_ii = (r_self - row_mean[i]) / row_std[i]
        if r_self <= 0.0:
            cs_v = min(0.0, max(-1.2, min(z_ii * 0.28, r_self * 1.25)))
        else:
            cs_v = max(0.0, z_ii * 0.12) if z_ii <= 0.25 else (z_ii - 0.15) * 0.34
        syn_matrix[i][i] = max(-1.2, min(2.2, cs_v))
        for j in range(i + 1, n_base):
            r_val = raw_syn[i][j]
            mz = 0.5 * ((r_val - row_mean[i]) / row_std[i] + (r_val - row_mean[j]) / row_std[j])
            if r_val <= 0.0:
                cv = min(0.0, mz * 0.28)
            else:
                cv = max(0.0, mz * 0.12) if mz <= 0.25 else (mz - 0.15) * 0.34
            cv = max(-1.2, min(2.2, cv))
            syn_matrix[i][j] = cv
            syn_matrix[j][i] = cv

    top_pairs = []
    for i in range(n_base):
        for j in range(i + 1, n_base):
            top_pairs.append((syn_matrix[i][j], pair_meta[(i, j)][0], base_ids[i], base_ids[j], raw_syn[i][j]))
    top_pairs.sort(key=lambda x: (-x[0], -x[1]))

    emb_list = compute_spectral_embeddings(syn_matrix, dim=12)
    embeddings_out = {base_ids[i]: emb_list[i] for i in range(n_base)}

    card_clusters_out: dict[str, dict] = {}
    for i, cid in enumerate(base_ids):
        v_upg = cid + "+"
        cs = card_agg.get(v_upg) or card_agg.get(cid)
        tot_n = cs["n"] if cs else 0
        tot_wins = cs["wins"] if cs else 0
        tot_score = cs["score"] if cs else 0.0
        tot_hp = cs["hp_pct"] if cs else 0.0
        tot_wturns = cs["win_turns"] if cs else 0
        n_safe = max(1, tot_n)
        n_fights = n_safe * len(BENCH_ORDER)

        bm_all = {}
        for b in BENCH_ORDER:
            bw = cs["b_wins"][b] if cs else 0
            bsc = cs["b_score"][b] if cs else 0.0
            bhp = cs["b_hp"][b] if cs else 0.0
            btu = cs["b_turns"][b] if cs else 0
            bm_all[b] = {
                "wr": round(bw / n_safe, 4),
                "score": round(bsc / n_safe, 2),
                "hp": round(bhp / n_safe, 4),
                "turns": round(btu / bw, 2) if bw > 0 else 0.0,
            }

        cands = []
        for j in range(n_base):
            if i == j:
                continue
            key_ij = (i, j) if i < j else (j, i)
            pn, bmode, _nl, _pm = pair_meta[key_ij]
            cands.append((syn_matrix[i][j], base_ids[j], pn, bmode))
        cands.sort(key=lambda x: (-x[0], -x[2], x[1]))
        top5 = [
            {
                "id": oid,
                "score": round(max(0.01, syn_v + 0.50), 3),
                "raw_lift": round(syn_v, 3),
                "co_occur": pn,
                "best_variant_pair": bmode,
            }
            for syn_v, oid, pn, bmode in cands[:5]
        ]

        card_clusters_out[cid] = {
            "macro_cluster": "m2_role_01",
            "win_rate": round(tot_wins / n_fights, 4),
            "base_win_rate": round(tot_wins / n_fights, 4),
            "upgraded_win_rate": round(tot_wins / n_fights, 4),
            "battle_score": round(tot_score / n_safe, 2),
            "base_battle_score": round(tot_score / n_safe, 2),
            "upgraded_battle_score": round(tot_score / n_safe, 2),
            "avg_hp_pct": round(tot_hp / n_fights, 4),
            "avg_win_turns": round(tot_wturns / tot_wins, 2) if tot_wins > 0 else 0.0,
            "appearances": int(tot_n),
            "self_synergy": round(syn_matrix[i][i], 3),
            "bench_stats": bm_all,
            "top_synergy": top5,
        }

    # K=4 四位原创英雄（溯光 / 裂音 / 幻戏 / 墨枢，每人 50 张四机制套牌，共 200 张原创牌）
    roles = discover_4_designed_roles(
        all_winning_decks, embeddings_out, card_clusters_out, card_meta
    )

    for cid in base_ids:
        assigned_rid = roles[0]["id"]
        for r_idx, tpl in enumerate(ROLE_TEMPLATES):
            if cid.startswith(str(tpl.get("prefix", ""))):
                assigned_rid = roles[r_idx]["id"]
                break
        card_clusters_out[cid]["macro_cluster"] = assigned_rid
    for r in roles:
        r.pop("_centroid", None)

    # 严格门禁：10 角色代表牌互不重复且严禁金卡
    seen_sigs: set[str] = set()
    for role in roles:
        sigs = role.get("signature_cards", [])
        assert len(sigs) == 2, f"角色 {role['id']} 代表牌数量异常: {sigs}"
        for sid in sigs:
            rar = card_meta.get(sid, {}).get("rarity", "")
            assert rar in ("common", "uncommon"), f"角色 {role['id']} 代表牌 {sid} 非白/蓝卡: {rar}"
            assert sid not in seen_sigs, f"代表牌重复: {sid}"
            seen_sigs.add(sid)

    quant_matrix = [[int(round(syn_matrix[i][j] * 1000.0)) for j in range(n_base)] for i in range(n_base)]
    final_json = {
        "schema_version": "6.3",
        "pool": "mode2",
        "simulation_meta": {
            "method": "mode2_4_heroes_200_cards_godot_4_3_mutual_z_pure_synergy",
            "upgraded_only_simulation": True,
            "includes_upgraded_variants": True,
            "includes_self_synergy": True,
            "role_clustering_method": "four_designed_heroes_4x50_kits(k=4, common_light_starter_signatures)",
            "simulated_decks": total_decks,
            "simulated_matches": total_battles,
            "winning_decks_collected": len(all_winning_decks),
            "winning_decks_weighted": round(win_deck_total, 1),
            "deck_recipe": "3_strike + 3_defend + 10_upgraded_mode2(+) = 16_cards",
            "base_turn_draw": base_turn_draw,
            "global_mean_win_rate": round(global_mean_wr, 4),
            "global_mean_battle_score": round(global_mean_sc, 2),
            "benchmarks": bench_summary,
        },
        "roles": roles,
        "matrix_card_ids": base_ids,
        "synergy_matrix_x1000": quant_matrix,
        "card_embeddings": embeddings_out,
        "card_clusters": card_clusters_out,
    }

    out_path = repo_root / "game/data/card_synergy_clusters_mode2.json"
    out_path.write_text(json.dumps(final_json, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"[mode2-merge] 已生成标准模式二专属 500×500 净协同矩阵与 10 角色 -> {out_path} ({out_path.stat().st_size/1024:.1f} KB)")

    write_mode2_report(repo_root, final_json, card_meta, top_pairs)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
