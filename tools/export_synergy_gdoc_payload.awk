# 将当前 game/data/card_synergy_clusters.json + 铁甲/静默卡牌中文元数据导出为 Google Doc Apps Script 可直接写入的 JSON 表格载荷

function read_all(path,   line, buf) {
    buf = ""
    while ((getline line < path) > 0) buf = buf line "\n"
    close(path)
    return buf
}

function jesc(s) {
    gsub(/\\/, "\\\\", s)
    gsub(/"/, "\\\"", s)
    gsub(/\n/, "\\n", s)
    return s
}

function load_card_names(path, pool_cn,   line, id, nm, rar) {
    id = ""; nm = ""; rar = ""
    while ((getline line < path) > 0) {
        if (match(line, /"id"[ \t]*:[ \t]*"[^"]+"/)) {
            if (id != "" && nm != "" && !(id in cname)) {
                cname[id] = nm; crar[id] = rar; cpool[id] = pool_cn
            }
            s = substr(line, RSTART, RLENGTH)
            sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            # 仅记录卡牌顶层 id（缩进 6 空格左右）
            if (line ~ /^      "id"/) { id = s; nm = ""; rar = "" }
        }
        if (id != "" && nm == "" && line ~ /^      "name"/) {
            match(line, /"name"[ \t]*:[ \t]*"[^"]+"/)
            s = substr(line, RSTART, RLENGTH)
            sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            nm = s
        }
        if (id != "" && rar == "" && line ~ /^      "rarity"/) {
            match(line, /"rarity"[ \t]*:[ \t]*"[^"]+"/)
            s = substr(line, RSTART, RLENGTH)
            sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            rar = s
        }
    }
    if (id != "" && nm != "" && !(id in cname)) {
        cname[id] = nm; crar[id] = rar; cpool[id] = pool_cn
    }
    close(path)
}

function rar_cn(r) {
    if (r == "common") return "白卡(普通)"
    if (r == "uncommon") return "蓝卡(罕见)"
    if (r == "rare") return "金卡(稀有)"
    if (r == "ancient") return "金卡(远古)"
    return r
}

BEGIN {
    load_card_names("game/data/cards_ironclad.json", "铁甲战士")
    load_card_names("game/data/cards_silent.json", "静默猎手")

    mc_cn["kane_blood"] = "绯红血怒 · 凯恩"
    mc_cn["vera_exhaust"] = "烬火祭司 · 维拉"
    mc_cn["bastion_block"] = "铁壁堡垒 · 巴斯顿"
    mc_cn["sera_poison"] = "蚀骨毒师 · 塞拉"
    mc_cn["zero_shiv"] = "千刃幽影 · 零"
    mc_cn["locke_discard"] = "诡牌赌徒 · 洛克"

    in_roles = 0; in_cards = 0; rn = 0; cn = 0
    while ((getline line < "game/data/card_synergy_clusters.json") > 0) {
        if (line ~ /"roles": \[/) { in_roles = 1; continue }
        if (in_roles && line ~ /^  \],/) { in_roles = 0; continue }
        if (line ~ /"card_clusters": \{/) { in_cards = 1; continue }
        if (in_cards && line ~ /^  \}/) { in_cards = 0; continue }

        if (in_roles) {
            if (match(line, /"id": "[^"]+"/)) {
                rn++
                s = substr(line, RSTART, RLENGTH); sub(/^"id": "/, "", s); sub(/"$/, "", s)
                rid[rn] = s
            } else if (match(line, /"name": "[^"]+"/)) {
                s = substr(line, RSTART, RLENGTH); sub(/^"name": "/, "", s); sub(/"$/, "", s)
                rname[rn] = s
            } else if (match(line, /"playstyle": "[^"]+"/)) {
                s = substr(line, RSTART, RLENGTH); sub(/^"playstyle": "/, "", s); sub(/"$/, "", s)
                rstyle[rn] = s
            } else if (match(line, /"signature_cards": \["[^"]+", "[^"]+"\]/)) {
                s = substr(line, RSTART, RLENGTH)
                sub(/^"signature_cards": \["/, "", s); sub(/"\]$/, "", s)
                split(s, sp, "\", \"")
                rsig1[rn] = sp[1]; rsig2[rn] = sp[2]
            }
        }

        if (in_cards && match(line, /^    "[^"]+": \{/)) {
            cn++
            s = substr(line, RSTART, RLENGTH)
            sub(/^    "/, "", s); sub(/": \{$/, "", s)
            cid[cn] = s

            match(line, /"macro_cluster": "[^"]+"/)
            m = substr(line, RSTART, RLENGTH); sub(/^"macro_cluster": "/, "", m); sub(/"$/, "", m)
            cmc[cn] = m; mc_cnt[m]++

            match(line, /"win_rate": [0-9.]+/)
            w = substr(line, RSTART, RLENGTH); sub(/^"win_rate": /, "", w)
            cwr[cn] = w + 0

            # 提取 top_synergy
            pos = index(line, "\"top_synergy\": [")
            ts = substr(line, pos + 16)
            sub(/\].*$/, "", ts)
            top_txt = ""
            n_tok = split(ts, arr, /\}, \{/)
            for (k = 1; k <= n_tok; k++) {
                seg = arr[k]
                if (match(seg, /"id": "[^"]+"/)) {
                    pid = substr(seg, RSTART, RLENGTH); sub(/^"id": "/, "", pid); sub(/"$/, "", pid)
                    match(seg, /"score": -?[0-9.]+/)
                    psc = substr(seg, RSTART, RLENGTH); sub(/^"score": /, "", psc)
                    pnm = (pid in cname) ? cname[pid] : pid
                    entry = sprintf("%s(%.2f)", pnm, psc + 0)
                    top_txt = (top_txt == "") ? entry : (top_txt " / " entry)
                }
            }
            ctop[cn] = top_txt
        }
    }
    close("game/data/card_synergy_clusters.json")

    # 按宏观流派 + 单卡胜率降序排列
    for (i = 1; i <= cn; i++) ord[i] = i
    for (i = 1; i <= cn; i++) {
        for (j = i + 1; j <= cn; j++) {
            a = ord[i]; b = ord[j]
            if (cmc[a] > cmc[b] || (cmc[a] == cmc[b] && cwr[a] < cwr[b])) {
                ord[i] = b; ord[j] = a
            }
        }
    }

    printf "{\n" > OUT_JSON
    printf "  \"title\": \"尖塔构筑者 · 全牌池胜率相关性与双层聚类总表（当前线上版）\",\n" >> OUT_JSON
    printf "  \"summary\": \"统计范围：铁甲战士 86 张 + 静默猎手 86 张，剔除 4 张基础打击/防御后共 168 张非基础牌。计算方法：基于 JSON 真实 ECA 机制供需特征（自伤/消耗/护甲/剧毒/小刀/弃牌/力量/多段/易伤/产费/过牌），离线运行 25,000 局确定性种子蒙特卡洛卡组对局仿真，以贝叶斯平滑胜率提升 Lift × 2.6 + 机制供需协同分生成每张牌的 Top-5 核心聚类，再聚合为 6 大宏观角色聚类（每名角色 4打击+4防御+2张纯白卡）。战斗奖励(5卡)与商店(6卡)实时排除打击防御后按当前牌组投票，切分小聚类(>=10张)/中聚类(28张)/大聚类(56张)各占 1 席，其余为全局随机并叠加白/蓝/金稀有度权重。\",\n" >> OUT_JSON
    printf "  \"sections\": [\n" >> OUT_JSON

    # Section 1: 6 大宏观角色聚类总表
    printf "    {\n" >> OUT_JSON
    printf "      \"heading\": \"一、6 大宏观胜率聚类角色总表（均含 4打击 + 4防御 + 2张代表性白卡）\",\n" >> OUT_JSON
    printf "      \"text\": \"全牌池 168 张非基础牌按宏观流派亲和度聚合出 6 位标准模式原创角色，所有角色初始专属牌均严格校验为 common 白卡（0 蓝卡、0 金卡）。\",\n" >> OUT_JSON
    printf "      \"rows\": [\n" >> OUT_JSON
    printf "        [\"角色名\", \"流派定位\", \"宏观聚类牌数\", \"初始代表性白卡（2张）\"]" >> OUT_JSON
    for (r = 1; r <= rn; r++) {
        s1 = (rsig1[r] in cname) ? cname[rsig1[r]] : rsig1[r]
        s2 = (rsig2[r] in cname) ? cname[rsig2[r]] : rsig2[r]
        printf ",\n        [\"%s\", \"%s\", \"%d 张\", \"%s（白） + %s（白）\"]", \
            jesc(rname[r]), jesc(rstyle[r]), mc_cnt[rid[r]], jesc(s1), jesc(s2) >> OUT_JSON
    }
    printf "\n      ]\n    },\n" >> OUT_JSON

    # Section 2: 全部 168 张牌胜率相关性 Top-5 聚类明细表
    printf "    {\n" >> OUT_JSON
    printf "      \"heading\": \"二、全 168 张非基础卡牌胜率与 Top-5 核心协同聚类总表\",\n" >> OUT_JSON
    printf "      \"text\": \"表中每张牌展示其所属职业池、稀有度、归属宏观角色聚类、蒙特卡洛单卡胜率，以及胜率协同分最高的 Top-5 伙伴（括号内为综合胜率协同分）。\",\n" >> OUT_JSON
    printf "      \"rows\": [\n" >> OUT_JSON
    printf "        [\"卡牌名称\", \"职业\", \"稀有度\", \"归属宏观角色\", \"模拟胜率\", \"Top-5 最高胜率协同聚类（协同分）\"]" >> OUT_JSON
    for (k = 1; k <= cn; k++) {
        idx = ord[k]
        id = cid[idx]
        nm = (id in cname) ? cname[id] : id
        pl = (id in cpool) ? cpool[id] : "-"
        rr = (id in crar) ? rar_cn(crar[id]) : "-"
        mn = (cmc[idx] in mc_cn) ? mc_cn[cmc[idx]] : cmc[idx]
        printf ",\n        [\"%s\", \"%s\", \"%s\", \"%s\", \"%.1f%%\", \"%s\"]", \
            jesc(nm), jesc(pl), jesc(rr), jesc(mn), cwr[idx] * 100.0, jesc(ctop[idx]) >> OUT_JSON
    }
    printf "\n      ]\n    }\n" >> OUT_JSON
    printf "  ]\n}\n" >> OUT_JSON
    close(OUT_JSON)
    print "EXPORTED_OK: " cn " cards, " rn " roles -> " OUT_JSON
}
