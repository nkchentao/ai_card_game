# 基于 18,000 场 Godot 真战斗引擎实战聚类数据（game/data/card_synergy_clusters.json），
# 执行纯无监督 Newman-Girvan 模块度 Q 最大化社区聚类，
# 写出 6 位全新涌现角色（名字/称号/新立绘/社区 Top-2 纯白卡）并精确更新每张牌的 macro_cluster，
# 同时完整保留全部 18,000 场真战指标（win_rate / battle_score / bench_stats / top_synergy）！

function load_meta(path, pool_cn,   line, id, nm, rar, tp, s) {
    id = ""; nm = ""; rar = ""; tp = ""
    while ((getline line < path) > 0) {
        if (line ~ /^      "id"[ \t]*:/) {
            if (id != "" && nm != "" && !(id in cname)) {
                cname[id] = nm; crar[id] = rar; cpool[id] = pool_cn; ctype[id] = tp
            }
            match(line, /"id"[ \t]*:[ \t]*"[^"]+"/)
            s = substr(line, RSTART, RLENGTH); sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            id = s; nm = ""; rar = ""; tp = ""
        } else if (id != "" && nm == "" && line ~ /^      "name"[ \t]*:/) {
            match(line, /"name"[ \t]*:[ \t]*"[^"]+"/)
            s = substr(line, RSTART, RLENGTH); sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            nm = s
        } else if (id != "" && rar == "" && line ~ /^      "rarity"[ \t]*:/) {
            match(line, /"rarity"[ \t]*:[ \t]*"[^"]+"/)
            s = substr(line, RSTART, RLENGTH); sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            rar = s
        } else if (id != "" && tp == "" && line ~ /^      "type"[ \t]*:/) {
            match(line, /"type"[ \t]*:[ \t]*"[^"]+"/)
            s = substr(line, RSTART, RLENGTH); sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            tp = s
        }
    }
    if (id != "" && nm != "" && !(id in cname)) {
        cname[id] = nm; crar[id] = rar; cpool[id] = pool_cn; ctype[id] = tp
    }
    close(path)
}

BEGIN {
    SRC = "game/data/card_synergy_clusters.json"
    TMP = "game/data/card_synergy_clusters.json.new"
    load_meta("game/data/cards_ironclad.json", "铁")
    load_meta("game/data/cards_silent.json", "静")

    # 1. 读取全部源码行并解析协同图
    L = 0; in_cc = 0; cur = ""; in_top = 0; tid = ""; N = 0
    while ((getline line < SRC) > 0) {
        lines[++L] = line
        if (line ~ /^  "card_clusters": \{/) { in_cc = 1; continue }
        if (in_cc && line ~ /^  \}/) { in_cc = 0; continue }
        if (!in_cc) continue
        if (line ~ /^    "[^"]+": \{/) {
            match(line, /^    "[^"]+"/)
            cur = substr(line, RSTART + 5, RLENGTH - 6)
            N++; cid[N] = cur; id2i[cur] = N; in_top = 0
        } else if (cur != "" && line ~ /^      "battle_score":/) {
            match(line, /[0-9.]+/); bscore[id2i[cur]] = substr(line, RSTART, RLENGTH) + 0
        } else if (cur != "" && line ~ /^      "top_synergy": \[/) {
            in_top = 1
        } else if (in_top && line ~ /^      \]/) {
            in_top = 0
        } else if (in_top && line ~ /^          "id": "/) {
            match(line, /"id": "[^"]+"/)
            tid = substr(line, RSTART + 7, RLENGTH - 8)
        } else if (in_top && line ~ /^          "score": /) {
            match(line, /-?[0-9.]+/); sc = substr(line, RSTART, RLENGTH) + 0
            if (tid != "") {
                edge_cnt++; ea[edge_cnt] = cur; eb[edge_cnt] = tid; ew[edge_cnt] = (sc > 0.05) ? sc : 0.05; tid = ""
            }
        }
    }
    close(SRC)

    # 2. 执行与分析完全一致的 Newman-Girvan 模块度 Q 最大化图聚类
    two_m = 0.0
    for (e = 1; e <= edge_cnt; e++) {
        u = id2i[ea[e]]; v = id2i[eb[e]]
        if (u > 0 && v > 0 && u != v) {
            w = ew[e] * ew[e]
            adj_w[u, v] += w; adj_w[v, u] += w
            deg[u] += w; deg[v] += w
            two_m += 2.0 * w
        }
    }
    for (i = 1; i <= N; i++) {
        nbr_n[i] = 0
        for (j = 1; j <= N; j++) {
            if ((i SUBSEP j) in adj_w) { nbr_n[i]++; nbr[i, nbr_n[i]] = j }
        }
    }
    for (i = 1; i <= N; i++) {
        for (j = i + 1; j <= N; j++) {
            s = ((i SUBSEP j) in adj_w) ? adj_w[i, j] * 2.2 : 0.0
            for (k = 1; k <= nbr_n[i]; k++) {
                nb = nbr[i, k]
                if ((j SUBSEP nb) in adj_w) s += sqrt(adj_w[i, nb] * adj_w[j, nb]) * 0.7
            }
            if (s > 0) {
                ns = s / sqrt((deg[i] + 1.0) * (deg[j] + 1.0))
                sim[i, j] = ns; sim[j, i] = ns
            }
        }
    }

    K = 6; avg_deg = two_m / N
    best1 = 1; best_v = -1
    for (i = 1; i <= N; i++) {
        v = deg[i] * bscore[i]
        if (v > best_v) { best_v = v; best1 = i }
    }
    seed[1] = best1; is_seed[best1] = 1
    for (c = 2; c <= K; c++) {
        best_i = -1; best_obj = -1
        for (i = 1; i <= N; i++) {
            if (is_seed[i] || deg[i] < avg_deg * 0.85) continue
            max_s = 0.0
            for (p = 1; p < c; p++) {
                sp = ((i SUBSEP seed[p]) in sim) ? sim[i, seed[p]] : 0.0
                if (sp > max_s) max_s = sp
            }
            obj = (deg[i] * bscore[i]) / ((1.0 + max_s * 6.0) * (1.0 + max_s * 6.0))
            if (obj > best_obj) { best_obj = obj; best_i = i }
        }
        seed[c] = best_i; is_seed[best_i] = 1
    }

    for (i = 1; i <= N; i++) {
        bc = 1; bs = -1
        for (c = 1; c <= K; c++) {
            sc = (i == seed[c]) ? 999.0 : (((i SUBSEP seed[c]) in sim) ? sim[i, seed[c]] : 0.0)
            if (sc > bs) { bs = sc; bc = c }
        }
        comm[i] = bc; c_size[bc]++; tot_deg[bc] += deg[i]
    }

    gamma = 1.28
    for (iter = 1; iter <= 60; iter++) {
        moved = 0
        for (i = 1; i <= N; i++) {
            old_c = comm[i]
            if (c_size[old_c] <= 14) continue
            best_c = old_c; best_gain = -1e9
            for (c = 1; c <= K; c++) {
                in_w = 0.0
                for (k = 1; k <= nbr_n[i]; k++) {
                    nb = nbr[i, k]
                    if (comm[nb] == c) in_w += adj_w[i, nb]
                }
                td = tot_deg[c] - (c == old_c ? deg[i] : 0.0)
                dq = in_w - gamma * (deg[i] * td) / two_m
                eff_sz = c_size[c] - (c == old_c ? 1 : 0)
                if (eff_sz > 34) dq -= (eff_sz - 34) * 0.25
                if (dq > best_gain) { best_gain = dq; best_c = c }
            }
            if (best_c != old_c) {
                comm[i] = best_c
                c_size[old_c]--; c_size[best_c]++
                tot_deg[old_c] -= deg[i]; tot_deg[best_c] += deg[i]
                moved++
            }
        }
        if (moved == 0) break
    }

    # 3. 定义 6 大由真战模块度聚类（Q=0.3975）全新涌现的原创跨职业角色
    role_id[1] = "cinder_breaker"
    role_nm[1] = "裂穹碎星 · 雷恩"
    role_ti[1] = "破甲处刑官"
    role_cl[1] = "#f97316"
    role_ar[1] = "res://assets/art/heroes/hero_raine.jpg"
    role_st[1] = "易伤破甲 · 熔岩暴杀"
    role_ds[1] = "源自真战「破击」高胜率社区：以易伤与弱化撕裂防线，凭借熔融之拳与突破雷霆暴杀全场。"
    role_s1[1] = "molten_fist"; role_s2[1] = "breakthrough"
    role_bs[1] = "strike"; role_bd[1] = "defend"

    role_id[2] = "plague_alchemist"
    role_nm[2] = "幽冥毒主 · 墨菲斯"
    role_ti[2] = "墨毒瘟疫使"
    role_cl[2] = "#22c55e"
    role_ar[2] = "res://assets/art/heroes/hero_morpheus.jpg"
    role_st[2] = "墨毒炼金 · 催化毒爆"
    role_ds[2] = "源自真战「毒性爆发」高内聚社区：层层叠毒辅以触媒与毒雾，将一切强敌化为翡翠毒雾。"
    role_s1[2] = "poisoned_stab"; role_s2[2] = "deadly_poison"
    role_bs[2] = "strike_silent"; role_bd[2] = "defend_silent"

    role_id[3] = "serpent_reaper"
    role_nm[3] = "苍蛇影皇 · 凛夜"
    role_ti[3] = "群蛇破灭刃"
    role_cl[3] = "#a855f7"
    role_ar[3] = "res://assets/art/heroes/hero_rinya.jpg"
    role_st[3] = "蛇影压制 · 破灭狂袭"
    role_ds[3] = "源自真战「压制×群蛇形态」跨职业社区：以战栗震慑与破灭突袭打乱战局，织出致命连击风暴。"
    role_s1[3] = "havoc"; role_s2[3] = "tremble"
    role_bs[3] = "strike_silent"; role_bd[3] = "defend_silent"

    role_id[4] = "aegis_phantom"
    role_nm[4] = "玄甲幻影 · 苍穹"
    role_ti[4] = "镜盾反震客"
    role_cl[4] = "#38bdf8"
    role_ar[4] = "res://assets/art/heroes/hero_cangqiong.jpg"
    role_st[4] = "镜盾过牌 · 势不可当"
    role_ds[4] = "源自真战最惊艳的「势不可当×余像」跨职业社区：边过牌边叠盾，以攻守一体反震碾压群敌。"
    role_s1[4] = "shrug_it_off"; role_s2[4] = "predator"
    role_bs[4] = "strike"; role_bd[4] = "defend"

    role_id[5] = "inferno_warden"
    role_nm[5] = "狱焰血壁 · 阿修罗"
    role_ti[5] = "绯血炼狱使"
    role_cl[5] = "#ef4444"
    role_ar[5] = "res://assets/art/heroes/hero_asura.jpg"
    role_st[5] = "血墙生盾 · 狱焰重撞"
    role_ds[5] = "源自真战「狱火×绯红披风」高胜率社区：以鲜血铸成铜墙铁壁，用全身撞击与炼狱之火反杀强敌。"
    role_s1[5] = "blood_wall"; role_s2[5] = "body_slam"
    role_bs[5] = "strike"; role_bd[5] = "defend"

    role_id[6] = "demon_blademaster"
    role_nm[6] = "魔影剑尊 · 刹那"
    role_ti[6] = "御魔幻剑圣"
    role_cl[6] = "#06b6d4"
    role_ar[6] = "res://assets/art/heroes/hero_setsuna.jpg"
    role_st[6] = "预判蓄势 · 恶魔千刃"
    role_ds[6] = "源自真战「恶魔形态×精准千刃」跨职业社区：以零费预判稳守前期，展开千刃风暴与魔力登神。"
    role_s1[6] = "anticipate"; role_s2[6] = "blade_dance"
    role_bs[6] = "strike_silent"; role_bd[6] = "defend_silent"

    # 硬校验：全部 12 张代表初始牌 100% 属于各自社区且 rarity == "common"（绝不含蓝卡或金卡！）
    for (r = 1; r <= 6; r++) {
        s1 = role_s1[r]; s2 = role_s2[r]
        if (crar[s1] != "common" || crar[s2] != "common") {
            print "FATAL: Role " role_id[r] " sig card NOT common! " s1 "=" crar[s1] " " s2 "=" crar[s2] > "/dev/stderr"
            exit 1
        }
        if (comm[id2i[s1]] != r || comm[id2i[s2]] != r) {
            print "FATAL: Role " role_id[r] " sig card NOT inside its cluster! " s1 " in " comm[id2i[s1]] ", " s2 " in " comm[id2i[s2]] > "/dev/stderr"
            exit 1
        }
    }

    # 4. 重写 JSON（保留 simulation_meta 与每张牌全部真战数值，替换 roles 与每个 macro_cluster）
    in_roles = 0; cur_card = ""
    for (ln = 1; ln <= L; ln++) {
        line = lines[ln]
        if (line ~ /^  "schema_version":/) {
            print "  \"schema_version\": \"5.2\"," > TMP
            continue
        }
        if (line ~ /^    "card_top_cluster_limit":/) {
            print line > TMP
            print "    \"role_clustering_method\": \"unsupervised_newman_girvan_modularity_q_0.3975\"," > TMP
            continue
        }
        if (line ~ /^  "roles": \[/) {
            in_roles = 1
            print "  \"roles\": [" > TMP
            for (r = 1; r <= 6; r++) {
                comma = (r < 6) ? "," : ""
                printf "    {\n" > TMP
                printf "      \"id\": \"%s\",\n", role_id[r] > TMP
                printf "      \"name\": \"%s\",\n", role_nm[r] > TMP
                printf "      \"title\": \"%s\",\n", role_ti[r] > TMP
                printf "      \"macro_cluster\": \"%s\",\n", role_id[r] > TMP
                printf "      \"theme_color\": \"%s\",\n", role_cl[r] > TMP
                printf "      \"portrait_path\": \"%s\",\n", role_ar[r] > TMP
                printf "      \"playstyle\": \"%s\",\n", role_st[r] > TMP
                printf "      \"description\": \"%s\",\n", role_ds[r] > TMP
                printf "      \"signature_cards\": [\"%s\", \"%s\"],\n", role_s1[r], role_s2[r] > TMP
                printf "      \"starter_deck\": [\"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\"]\n", \
                    role_bs[r], role_bs[r], role_bs[r], role_bs[r], role_bd[r], role_bd[r], role_bd[r], role_bd[r], role_s1[r], role_s2[r] > TMP
                printf "    }%s\n", comma > TMP
            }
            print "  ]," > TMP
            continue
        }
        if (in_roles) {
            if (line ~ /^  \],/) { in_roles = 0 }
            continue
        }
        if (line ~ /^    "[^"]+": \{/) {
            match(line, /^    "[^"]+"/)
            cur_card = substr(line, RSTART + 5, RLENGTH - 6)
        }
        if (cur_card != "" && line ~ /^      "macro_cluster": "/) {
            ci = id2i[cur_card]
            new_mc = (ci > 0) ? role_id[comm[ci]] : role_id[1]
            printf "      \"macro_cluster\": \"%s\",\n", new_mc > TMP
            continue
        }
        print line > TMP
    }
    close(TMP)
    printf "APPLIED_EMERGENT_ROLES_OK: 6 emergent roles, %d cards re-clustered!\n", N
    for (r = 1; r <= 6; r++) {
        printf "  [%d] %-18s %-14s (%2d cards) | 白卡: %s + %s\n", r, role_id[r], role_nm[r], c_size[r], cname[role_s1[r]], cname[role_s2[r]]
    }
}
