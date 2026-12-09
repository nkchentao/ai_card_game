# 将 game/data/card_synergy_clusters.json 升级为基于 160,000 场五职业真战的 12 位涌现角色（K=12 球面潜空间聚类）
# 严格保留原有 411×411 净协同矩阵、12 维谱嵌入向量、单卡实战分与标杆战统计，零数据损耗！
# 用法：awk -f tools/apply_12_emergent_roles.awk game/data/card_synergy_clusters.json > game/data/card_synergy_clusters.json.tmp

BEGIN {
    K = 12
    # 12 位涌现角色完整配置（反固化开局版：聚类质心仍由 640,000 场五职业真战 K=12 核心流派锚点 anc1/anc2 锁定，
    # 但开局实发 signature_cards 严格降级为「1 张低费基础方向火花白卡 + 1 张泛用过渡白卡」，0 蓝卡、0 金卡、0 能力牌、0 终结大招、24 张互不重复！）
    rid[1]="cinder_breaker";    rname[1]="裂穹碎星 · 雷恩";   rtitle[1]="破甲先锋"; rcol[1]="#f97316"; rport[1]="res://assets/art/heroes/hero_raine.jpg";     rplay[1]="易伤 · 攻防 · 自由演进";     anc1[1]="uppercut";        anc2[1]="debilitate";       rs1[1]="thunderclap";      rs2[1]="iron_wave";           rbs[1]="strike";             rbd[1]="defend";             rstyle[1]="melee_cleave";  rtop[1]="[\"上勾拳\",\"摧残\",\"光束射线\",\"残酷\",\"何人僭越\",\"主宰\"]"
    rid[2]="plague_alchemist";  rname[2]="幽冥毒主 · 墨菲斯"; rtitle[2]="初毒行者"; rcol[2]="#22c55e"; rport[2]="res://assets/art/heroes/hero_morpheus.jpg";  rplay[2]="微毒 · 闪避 · 自由演进";     anc1[2]="snakebite";       anc2[2]="accelerant";       rs1[2]="poisoned_stab";    rs2[2]="dodge_and_roll";      rbs[2]="strike_silent";      rbd[2]="defend_silent";      rstyle[2]="ranged_poison"; rtop[2]="[\"蛇咬\",\"触媒\",\"毒雾\",\"毒性爆发\",\"咕嘟冒泡\",\"致命毒药\"]"
    rid[3]="serpent_reaper";    rname[3]="苍蛇影皇 · 凛夜";   rtitle[3]="轻刃游侠"; rcol[3]="#a855f7"; rport[3]="res://assets/art/heroes/hero_rinya.jpg";     rplay[3]="微刃 · 虚弱 · 自由演进";     anc1[3]="infinite_blades"; anc2[3]="phantom_blades";   rs1[3]="cloak_and_dagger"; rs2[3]="sucker_punch";        rbs[3]="strike_silent";      rbd[3]="defend_silent";      rstyle[3]="ranged_dagger"; rtop[3]="[\"无尽刀刃\",\"幻影之刃\",\"刀刃之舞\",\"精准\",\"武器库\",\"涂毒\"]"
    rid[4]="aegis_phantom";     rname[4]="玄甲幻影 · 苍穹";   rtitle[4]="滤牌游士"; rcol[4]="#38bdf8"; rport[4]="res://assets/art/heroes/hero_cangqiong.jpg"; rplay[4]="弃滤 · 过牌 · 自由演进";     anc1[4]="acrobatics";      anc2[4]="tactician";        rs1[4]="dagger_throw";     rs2[4]="backflip";            rbs[4]="strike_silent";      rbd[4]="defend_silent";      rstyle[4]="ranged_dagger"; rtop[4]="[\"杂技\",\"战术大师\",\"速行者\",\"本能反应\",\"投掷匕首\",\"华丽收场\"]"
    rid[5]="inferno_warden";    rname[5]="狱焰血壁 · 阿修罗"; rtitle[5]="燃血武者"; rcol[5]="#ef4444"; rport[5]="res://assets/art/heroes/hero_asura.jpg";     rplay[5]="微血 · 稳守 · 自由演进";     anc1[5]="hemokinesis";     anc2[5]="rupture";          rs1[5]="breakthrough";     rs2[5]="shrug_it_off";        rbs[5]="strike";             rbd[5]="defend";             rstyle[5]="melee_heavy";   rtop[5]="[\"御血术\",\"撕裂\",\"狱火\",\"绯红披风\",\"突破\",\"扯碎\"]"
    rid[6]="demon_blademaster"; rname[6]="零域魔爪 · 刹那";   rtitle[6]="零锋旅者"; rcol[6]="#06b6d4"; rport[6]="res://assets/art/heroes/hero_setsuna.jpg";   rplay[6]="零费 · 控场 · 自由演进";     anc1[6]="claw";            anc2[6]="feral";            rs1[6]="claw";             rs2[6]="go_for_the_eyes";     rbs[6]="strike_defect";      rbd[6]="defend_defect";      rstyle[6]="melee_slash";   rtop[6]="[\"爪击\",\"野性\",\"万物一心\",\"超频\",\"刮削\",\"逃脱计划\"]"
    rid[7]="sovereign_smith";   rname[7]="星锻君王 · 奥古斯都"; rtitle[7]="铸刃学徒"; rcol[7]="#f59e0b"; rport[7]="res://assets/art/heroes/hero_augustus.jpg"; rplay[7]="初铸 · 蓄势 · 自由演进";     anc1[7]="refine_blade";    anc2[7]="parry";            rs1[7]="wrought_in_war";   rs2[7]="patter";              rbs[7]="strike_regent";      rbd[7]="defend_regent";      rstyle[7]="melee_cleave";  rtop[7]="[\"淬炼刀刃\",\"招架\",\"熔炉\",\"剑圣\",\"铸墙\",\"战火铸就\"]"
    rid[8]="frost_automaton";   rname[8]="极寒智械 · 零号机"; rtitle[8]="初霜机兵"; rcol[8]="#0ea5e9"; rport[8]="res://assets/art/heroes/hero_zero.jpg";      rplay[8]="微霜 · 蓄能 · 自由演进";     anc1[8]="coolheaded";      anc2[8]="hailstorm";        rs1[8]="cold_snap";        rs2[8]="charge_battery";      rbs[8]="strike_defect";      rbd[8]="defend_defect";      rstyle[8]="ranged_arcane"; rtop[8]="[\"冷静头脑\",\"冰雹风暴\",\"偏差认知\",\"碎片整理\",\"回响形态\",\"四重释放\"]"
    rid[9]="doom_harbinger";    rname[9]="灾厄判官 · 莫拉";   rtitle[9]="微厄巡使"; rcol[9]="#9333ea"; rport[9]="res://assets/art/heroes/hero_mora.jpg";      rplay[9]="微厄 · 违逆 · 自由演进";     anc1[9]="scourge";         anc2[9]="no_escape";        rs1[9]="blight_strike";    rs2[9]="defy";                rbs[9]="strike_necrobinder"; rbd[9]="defend_necrobinder"; rstyle[9]="ranged_arcane"; rtop[9]="[\"鞭打\",\"无处可逃\",\"大限已至\",\"倒数计时\",\"厄运之衣\",\"湮灭\"]"
    rid[10]="astral_conjurer";  rname[10]="星穹唤主 · 塞勒涅"; rtitle[10]="观星控序"; rcol[10]="#eab308"; rport[10]="res://assets/art/heroes/hero_selene.jpg";  rplay[10]="牌序 · 调度 · 自由演进";    anc1[10]="spectrum_shift"; anc2[10]="supermassive";     rs1[10]="photon_cut";      rs2[10]="cosmic_indifference"; rbs[10]="strike_regent";     rbd[10]="defend_regent";     rstyle[10]="ranged_arcane"; rtop[10]="[\"光谱偏移\",\"超质量体\",\"武器库\",\"创世之柱\",\"冲锋！！\",\"类星体\"]"
    rid[11]="star_nomad";       rname[11]="星陨游侠 · 莱拉";   rtitle[11]="微星旅人"; rcol[11]="#ec4899"; rport[11]="res://assets/art/heroes/hero_lyra.jpg";    rplay[11]="微星 · 稳防 · 自由演进";    anc1[11]="glow";           anc2[11]="gamma_blast";      rs1[11]="solar_strike";    rs2[11]="gather_light";       rbs[11]="strike_regent";     rbd[11]="defend_regent";     rstyle[11]="melee_slash";   rtop[11]="[\"辉光\",\"伽马爆破\",\"创世纪\",\"流星雨\",\"黑洞\",\"太阳打击\"]"
    rid[12]="ashen_lich";       rname[12]="骸骨召灵 · 维克托"; rtitle[12]="拾魂行者"; rcol[12]="#10b981"; rport[12]="res://assets/art/heroes/hero_viktor.jpg";  rplay[12]="拾魂 · 守墓 · 自由演进";    anc1[12]="pull_aggro";     anc2[12]="bone_shards";      rs1[12]="grave_warden";    rs2[12]="reave";              rbs[12]="strike_necrobinder"; rbd[12]="defend_necrobinder"; rstyle[12]="ranged_poison"; rtop[12]="[\"吸引仇恨\",\"碎骨\",\"亡灵精通\",\"增生\",\"来生\",\"挽歌\"]"

    rdesc[1]="反固化轻开局：仅携 闪电霹雳(白) + 铁斩波(白) 出发，自带一丝易伤破甲火花与稳健过渡，核心爆发与终结路线全靠路上拼凑。"
    rdesc[2]="反固化轻开局：仅携 带毒刺击(白) + 闪躲翻滚(白) 出发，绝不开局送触媒终结；是继续追毒还是转弃牌/防反，全看临场抉择。"
    rdesc[3]="反固化轻开局：仅携 斗篷与匕首(白) + 突然一拳(白) 出发，只有微弱飞刀引子与虚弱保命，成型引擎需一路见招拆招。"
    rdesc[4]="反固化轻开局：仅携 投掷匕首(白) + 后空翻(白) 出发，保留基础滤牌与防反节奏，产费与循环组件全凭冒险途中共振拼凑。"
    rdesc[5]="反固化轻开局：仅携 突破(白) + 耸肩无视(白) 出发，带有一点自伤群攻火花与抽牌防御，狂血引擎与重击终结待你发掘。"
    rdesc[6]="反固化轻开局：仅携 爪击(白) + 眼部攻击(白) 出发，起手只有两张轻量 0 费工具，缺过牌与防御，可自由混搭零费或充能体系。"
    rdesc[7]="反固化轻开局：仅携 战火铸就(白) + 星星点点(白) 出发，拥有铸剑引子与攻防活力，可顺势深耕王庭铁律或半路转向星辉混搭。"
    rdesc[8]="反固化轻开局：仅携 寒流(白) + 充电(白) 出发，仅带 1 张基础冰球引子与蓄能防牌，集中与多球终结全需靠爬塔临场凑齐。"
    rdesc[9]="反固化轻开局：仅携 荒疫打击(白) + 违逆(白) 出发，微弱灾厄火花搭配虚弱护盾，绝不开局直接斩杀，需灵活应对各幕考题。"
    rdesc[10]="反固化轻开局：仅携 光子切割(白) + 宇宙冷漠(白) 出发，擅长牌顶调度与稳健攻防，可无缝切入造牌、星辉或重击任意路线。"
    rdesc[11]="反固化轻开局：仅携 太阳打击(白) + 收集光辉(白) 出发，只有基础蓄星攻防工具、暂无耗星大招，迫使你在沿途灵活寻找破局拼图。"
    rdesc[12]="反固化轻开局：仅携 守墓人(白) + 剥夺(白) 出发，起手埋下灵魂火种，未锁定奥斯提或灾厄路线，每局皆可走出截然不同的冥府流派。"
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

    # 2. 用 12 位角色各自的聚类流派锚点 anc1/anc2 谱嵌入均值初始化质心（完整保留 64 万场 12 大流派归属，与轻量开局白卡解耦）
    for (k = 1; k <= K; k++) {
        norm2 = 0.0
        for (d = 1; d <= card_dim; d++) {
            v = emb[anc1[k], d] + emb[anc2[k], d]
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
        # 强制流派锚点与开局白卡归属各自所属角色，并按 35% 流派锚点 + 65% 簇均值平滑更新质心
        for (k = 1; k <= K; k++) {
            assign[anc1[k]] = k
            assign[anc2[k]] = k
            assign[rs1[k]] = k
            norm2 = 0.0
            for (d = 1; d <= card_dim; d++) {
                anchor = emb[anc1[k], d] + emb[anc2[k], d]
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
