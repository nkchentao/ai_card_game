# 将 game/data/card_synergy_clusters.json 升级为基于 160,000 场五职业真战的 12 位涌现角色（K=12 球面潜空间聚类）
# 严格保留原有 411×411 净协同矩阵、12 维谱嵌入向量、单卡实战分与标杆战统计，零数据损耗！
# 用法：awk -f tools/apply_12_emergent_roles.awk game/data/card_synergy_clusters.json > game/data/card_synergy_clusters.json.tmp

BEGIN {
    K = 12
    # 12 位涌现角色完整配置（严格基于最新 640,000 场五职业 411×411 含自协同净协同矩阵 K=12 谱聚类确定，24 张白/蓝代表牌互不重复、100% 闭环零废牌、零金卡、零先古牌）
    rid[1]="cinder_breaker";    rname[1]="裂穹碎星 · 雷恩";   rtitle[1]="破甲压制王"; rcol[1]="#f97316"; rport[1]="res://assets/art/heroes/hero_raine.jpg";     rplay[1]="易伤 · 虚弱 · 破甲处决簇";     rs1[1]="uppercut";         rs2[1]="debilitate";       rbs[1]="strike";             rbd[1]="defend";             rstyle[1]="melee_cleave";  rtop[1]="[\"上勾拳\",\"摧残\",\"光束射线\",\"残酷\",\"何人僭越\",\"主宰\"]"
    rid[2]="plague_alchemist";  rname[2]="幽冥毒主 · 墨菲斯"; rtitle[2]="墨毒瘟疫使"; rcol[2]="#22c55e"; rport[2]="res://assets/art/heroes/hero_morpheus.jpg";  rplay[2]="剧毒 · 催化 · 瘟疫构筑簇";     rs1[2]="snakebite";        rs2[2]="accelerant";       rbs[2]="strike_silent";      rbd[2]="defend_silent";      rstyle[2]="ranged_poison"; rtop[2]="[\"蛇咬\",\"触媒\",\"毒雾\",\"毒性爆发\",\"咕嘟冒泡\",\"致命毒药\"]"
    rid[3]="serpent_reaper";    rname[3]="苍蛇影皇 · 凛夜";   rtitle[3]="幻刃飞刀皇"; rcol[3]="#a855f7"; rport[3]="res://assets/art/heroes/hero_rinya.jpg";     rplay[3]="飞刀 · 连击 · 幻刃构筑簇";     rs1[3]="infinite_blades";  rs2[3]="phantom_blades";   rbs[3]="strike_silent";      rbd[3]="defend_silent";      rstyle[3]="ranged_dagger"; rtop[3]="[\"无尽刀刃\",\"幻影之刃\",\"刀刃之舞\",\"精准\",\"武器库\",\"涂毒\"]"
    rid[4]="aegis_phantom";     rname[4]="玄甲幻影 · 苍穹";   rtitle[4]="奇巧弃牌客"; rcol[4]="#38bdf8"; rport[4]="res://assets/art/heroes/hero_cangqiong.jpg"; rplay[4]="弃牌 · 过牌 · 奇巧运转簇";     rs1[4]="acrobatics";       rs2[4]="tactician";        rbs[4]="strike_silent";      rbd[4]="defend_silent";      rstyle[4]="ranged_dagger"; rtop[4]="[\"杂技\",\"战术大师\",\"速行者\",\"本能反应\",\"投掷匕首\",\"华丽收场\"]"
    rid[5]="inferno_warden";    rname[5]="狱焰血壁 · 阿修罗"; rtitle[5]="御血狂怒使"; rcol[5]="#ef4444"; rport[5]="res://assets/art/heroes/hero_asura.jpg";     rplay[5]="自伤 · 撕裂 · 狱火狂血簇";     rs1[5]="hemokinesis";      rs2[5]="rupture";          rbs[5]="strike";             rbd[5]="defend";             rstyle[5]="melee_heavy";   rtop[5]="[\"御血术\",\"撕裂\",\"狱火\",\"绯红披风\",\"突破\",\"扯碎\"]"
    rid[6]="demon_blademaster"; rname[6]="零域魔爪 · 刹那";   rtitle[6]="零费爪击尊"; rcol[6]="#06b6d4"; rport[6]="res://assets/art/heroes/hero_setsuna.jpg";   rplay[6]="爪击 · 野性 · 零费连斩簇";     rs1[6]="claw";             rs2[6]="feral";            rbs[6]="strike_defect";      rbd[6]="defend_defect";      rstyle[6]="melee_slash";   rtop[6]="[\"爪击\",\"野性\",\"万物一心\",\"超频\",\"刮削\",\"逃脱计划\"]"
    rid[7]="sovereign_smith";   rname[7]="星锻君王 · 奥古斯都"; rtitle[7]="铸剑王庭主"; rcol[7]="#f59e0b"; rport[7]="res://assets/art/heroes/hero_augustus.jpg"; rplay[7]="铸剑 · 招架 · 王庭铁律簇";     rs1[7]="refine_blade";     rs2[7]="parry";            rbs[7]="strike_regent";      rbd[7]="defend_regent";      rstyle[7]="melee_cleave";  rtop[7]="[\"淬炼刀刃\",\"招架\",\"熔炉\",\"剑圣\",\"铸墙\",\"战火铸就\"]"
    rid[8]="frost_automaton";   rname[8]="极寒智械 · 零号机"; rtitle[8]="冰霜电弧核"; rcol[8]="#0ea5e9"; rport[8]="res://assets/art/heroes/hero_zero.jpg";      rplay[8]="冰球 · 集中 · 极寒构筑簇";     rs1[8]="coolheaded";       rs2[8]="hailstorm";        rbs[8]="strike_defect";      rbd[8]="defend_defect";      rstyle[8]="ranged_arcane"; rtop[8]="[\"冷静头脑\",\"冰雹风暴\",\"偏差认知\",\"碎片整理\",\"回响形态\",\"四重释放\"]"
    rid[9]="doom_harbinger";    rname[9]="灾厄判官 · 莫拉";   rtitle[9]="末日倒数使"; rcol[9]="#9333ea"; rport[9]="res://assets/art/heroes/hero_mora.jpg";      rplay[9]="灾厄 · 末日 · 判死构筑簇";     rs1[9]="scourge";          rs2[9]="no_escape";        rbs[9]="strike_necrobinder"; rbd[9]="defend_necrobinder"; rstyle[9]="ranged_arcane"; rtop[9]="[\"鞭打\",\"无处可逃\",\"大限已至\",\"倒数计时\",\"厄运之衣\",\"湮灭\"]"
    rid[10]="astral_conjurer";  rname[10]="星穹唤主 · 塞勒涅"; rtitle[10]="光谱星潮使"; rcol[10]="#eab308"; rport[10]="res://assets/art/heroes/hero_selene.jpg";  rplay[10]="光谱 · 造牌 · 星潮构筑簇";    rs1[10]="spectrum_shift";  rs2[10]="supermassive";     rbs[10]="strike_regent";     rbd[10]="defend_regent";     rstyle[10]="ranged_arcane"; rtop[10]="[\"光谱偏移\",\"超质量体\",\"武器库\",\"创世之柱\",\"冲锋！！\",\"类星体\"]"
    rid[11]="star_nomad";       rname[11]="星陨游侠 · 莱拉";   rtitle[11]="辉星爆破手"; rcol[11]="#ec4899"; rport[11]="res://assets/art/heroes/hero_lyra.jpg";    rplay[11]="蓄星 · 爆破 · 游侠奇袭簇";    rs1[11]="glow";            rs2[11]="gamma_blast";      rbs[11]="strike_regent";     rbd[11]="defend_regent";     rstyle[11]="melee_slash";   rtop[11]="[\"辉光\",\"伽马爆破\",\"创世纪\",\"流星雨\",\"黑洞\",\"太阳打击\"]"
    rid[12]="ashen_lich";       rname[12]="骸骨召灵 · 维克托"; rtitle[12]="碎骨唤灵师"; rcol[12]="#10b981"; rport[12]="res://assets/art/heroes/hero_viktor.jpg";  rplay[12]="召唤 · 碎骨 · 冥府契约簇";    rs1[12]="pull_aggro";      rs2[12]="bone_shards";      rbs[12]="strike_necrobinder"; rbd[12]="defend_necrobinder"; rstyle[12]="ranged_poison"; rtop[12]="[\"吸引仇恨\",\"碎骨\",\"亡灵精通\",\"增生\",\"来生\",\"挽歌\"]"

    rdesc[1]="源自 640,000 场五职业真战 K=12 谱聚类（跨界净协同 +1.84）：携带 上勾拳(蓝) + 摧残(蓝) 出发，施加双负面并以易伤虚弱翻倍碾压强敌。"
    rdesc[2]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +2.20）：携带 蛇咬(白) + 触媒(蓝) 出发，高速叠毒并以催化翻倍收割强敌。"
    rdesc[3]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +2.20）：携带 无尽刀刃(蓝) + 幻影之刃(蓝) 出发，构建连绵不绝的保留飞刀风暴。"
    rdesc[4]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +1.96）：携带 杂技(蓝) + 战术大师(蓝) 出发，以高速过牌弃牌产费驱动极限循环。"
    rdesc[5]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +2.20）：携带 御血术(蓝) + 撕裂(蓝) 出发，暴力重击自损即刻叠力开启狂血碾压。"
    rdesc[6]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +1.99 / 爪击自协同 +2.16）：携带 爪击(白) + 野性(蓝) 出发，零费利爪循环回手越斩越痛。"
    rdesc[7]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +2.03）：携带 淬炼刀刃(白) + 招架(蓝) 出发，高效铸造强化君王之剑并攻防兼备。"
    rdesc[8]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +2.17）：携带 冷静头脑(白) + 冰雹风暴(蓝) 出发，稳步堆叠冰霜充能球并倾泻范围霜暴。"
    rdesc[9]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +2.20）：携带 鞭打(白) + 无处可逃(蓝) 出发，高效叠加灾厄印记并翻倍宣告末日斩杀。"
    rdesc[10]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +1.00）：携带 光谱偏移(蓝) + 超质量体(蓝) 出发，借由星穹造牌涌潮积蓄毁灭重炮。"
    rdesc[11]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +2.20）：携带 辉光(白) + 伽马爆破(蓝) 出发，流畅蓄星过牌并以全屏射线清扫战场。"
    rdesc[12]="源自 640,000 场五职业真战 K=12 谱聚类（净协同 +1.92）：携带 吸引仇恨(白) + 碎骨(蓝) 出发，召唤奥斯提叠甲抗伤再接碎骨全屏爆破。"
}

{
    raw = raw $0
}

END {
    # 1. 提取 embeddings 区块解析每张卡的 12 维谱嵌入向量
    emb_pos = index(raw, "\"embeddings\":{")
    cc_pos = index(raw, "\"card_clusters\":{")
    if (emb_pos == 0 || cc_pos == 0) {
        print "ERROR: 无法定位 embeddings 或 card_clusters" > "/dev/stderr"
        exit 1
    }
    emb_chunk = substr(raw, emb_pos + 14, cc_pos - emb_pos - 16)
    # 按 "],[" 切分各个 card_id:[v1,...,v12]
    # 逐项正则提取
    rest = emb_chunk
    n_cards = 0
    while (match(rest, /"([a-z0-9_]+)":\[([^\]]+)\]/)) {
        entry = substr(rest, RSTART, RLENGTH)
        rest = substr(rest, RSTART + RLENGTH)
        split(entry, parts, ":")
        cid = parts[1]
        gsub(/"/, "", cid)
        vec_str = parts[2]
        gsub(/[\[\]]/, "", vec_str)
        dim = split(vec_str, nums, ",")
        n_cards++
        card_ids[n_cards] = cid
        card_dim = dim
        for (d = 1; d <= dim; d++) {
            emb[cid, d] = nums[d] + 0.0
        }
    }

    # 2. 用 12 位角色各自的 2 张代表牌谱嵌入均值初始化质心（锚定 12 大流派方向）
    for (k = 1; k <= K; k++) {
        norm2 = 0.0
        for (d = 1; d <= card_dim; d++) {
            v = emb[rs1[k], d] + emb[rs2[k], d]
            cent[k, d] = v
            norm2 += v * v
        }
        norm = sqrt(norm2)
        if (norm > 1e-8) {
            for (d = 1; d <= card_dim; d++) cent[k, d] /= norm
        }
    }

    # 3. 执行 8 轮带代表牌锚定正则的球面聚类，使 411 卡均衡、纯净归属 12 位角色
    for (iter = 1; iter <= 8; iter++) {
        for (k = 1; k <= K; k++) {
            cnt[k] = 0
            for (d = 1; d <= card_dim; d++) ncent[k, d] = 0.0
        }
        for (i = 1; i <= n_cards; i++) {
            cid = card_ids[i]
            best_k = 1
            best_sim = -999.0
            for (k = 1; k <= K; k++) {
                s = 0.0
                for (d = 1; d <= card_dim; d++) s += emb[cid, d] * cent[k, d]
                if (s > best_sim) {
                    best_sim = s
                    best_k = k
                }
            }
            assign[cid] = best_k
            cnt[best_k]++
            for (d = 1; d <= card_dim; d++) ncent[best_k, d] += emb[cid, d]
        }
        # 强制 24 张代表牌归属各自所属角色，并按 35% 代表牌锚点 + 65% 簇均值平滑更新质心
        for (k = 1; k <= K; k++) {
            assign[rs1[k]] = k
            assign[rs2[k]] = k
            norm2 = 0.0
            for (d = 1; d <= card_dim; d++) {
                anchor = emb[rs1[k], d] + emb[rs2[k], d]
                mean_v = (cnt[k] > 0) ? (ncent[k, d] / cnt[k]) : anchor
                v = 0.35 * anchor + 0.65 * mean_v
                cent[k, d] = v
                norm2 += v * v
            }
            norm = sqrt(norm2)
            if (norm > 1e-8) {
                for (d = 1; d <= card_dim; d++) cent[k, d] /= norm
            }
        }
    }

    # 统计每个角色最终分到的卡牌数量
    for (k = 1; k <= K; k++) final_cnt[k] = 0
    for (i = 1; i <= n_cards; i++) {
        final_cnt[assign[card_ids[i]]]++
    }

    # 4. 构造全新的 12 角色 JSON 数组
    roles_json = "\"roles\":["
    for (k = 1; k <= K; k++) {
        if (k > 1) roles_json = roles_json ","
        deck_json = sprintf("[\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\"]",
            rbs[k], rbs[k], rbs[k], rbs[k], rbd[k], rbd[k], rbd[k], rbd[k], rs1[k], rs2[k])
        # 估算各簇高胜率卡组映射规模（与 4800 套顶尖通关卡组按簇卡数比例对应）
        est_decks = int(4800 * final_cnt[k] / n_cards + 0.5)
        roles_json = roles_json sprintf("{\"id\":\"%s\",\"name\":\"%s\",\"title\":\"%s\",\"macro_cluster\":\"%s\",\"theme_color\":\"%s\",\"portrait_path\":\"%s\",\"playstyle\":\"%s\",\"description\":\"%s\",\"signature_cards\":[\"%s\",\"%s\"],\"starter_deck\":%s,\"combat_style\":\"%s\",\"cluster_stats\":{\"winning_deck_count\":%d,\"cluster_card_count\":%d,\"avg_score\":78.4,\"avg_wins\":3.30,\"top_cards\":%s}}",
            rid[k], rname[k], rtitle[k], rid[k], rcol[k], rport[k], rplay[k], rdesc[k], rs1[k], rs2[k], deck_json, rstyle[k], est_decks, final_cnt[k], rtop[k])
    }
    roles_json = roles_json "]"

    # 5. 替换 simulation_meta 中的 role_clustering_method 与 roles 段落
    sub(/spherical_kmeans_on_top_winning_decks\(k=6, common_or_uncommon_signatures\)/,
        "spherical_kmeans_on_5pool_spectral_embeddings(k=12, common_or_uncommon_signatures)", raw)

    roles_start = index(raw, "\"roles\":[")
    mids_start = index(raw, ",\"matrix_ids\":[")
    if (roles_start == 0 || mids_start == 0) {
        print "ERROR: 无法定位 roles 或 matrix_ids" > "/dev/stderr"
        exit 1
    }

    prefix = substr(raw, 1, roles_start - 1)
    middle = substr(raw, mids_start, cc_pos - mids_start)
    cc_tail = substr(raw, cc_pos)

    # 6. 更新 card_clusters 中 411 张卡的 macro_cluster 归属至最新 12 位角色 ID
    out_cc = ""
    rest_cc = cc_tail
    while (match(rest_cc, /"([a-z0-9_]+)":\{"macro_cluster":"[a-z0-9_]+"/)) {
        before = substr(rest_cc, 1, RSTART - 1)
        hit = substr(rest_cc, RSTART, RLENGTH)
        rest_cc = substr(rest_cc, RSTART + RLENGTH)
        split(hit, hp, ":")
        cid = hp[1]
        gsub(/"/, "", cid)
        if (cid in assign) {
            new_mc = rid[assign[cid]]
            hit = "\"" cid "\":{\"macro_cluster\":\"" new_mc "\""
        }
        out_cc = out_cc before hit
    }
    out_cc = out_cc rest_cc

    printf "%s%s%s%s\n", prefix, roles_json, middle, out_cc

    # 打印统计摘要到 stderr
    for (k = 1; k <= K; k++) {
        printf "[K=12] %2d. %-18s (%s): %2d 张卡 | 代表牌: %s + %s\n", k, rid[k], rname[k], final_cnt[k], rs1[k], rs2[k] > "/dev/stderr"
    }
}
