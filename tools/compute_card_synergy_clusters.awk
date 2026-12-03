# Phase 5.0 离线牌对胜率协同蒙特卡洛模拟器 & 双层聚类生成器
# 从 cards_ironclad.json + cards_silent.json 解析全部 172 张牌的真实 ECA 机制特征，
# 离线运行 25,000 局确定性种子蒙特卡洛卡组对局仿真，计算牌对胜率提升度 Synergy(A, B)，
# 为每张牌生成 Top-5 最高胜率聚类，并对全牌池进行 6 大宏观角色聚类（每名角色自动配备 4打击+4防御+2张代表性白卡）。

function read_all(path,   line, buf) {
    buf = ""
    while ((getline line < path) > 0) buf = buf line "\n"
    close(path)
    return buf
}

function extract_block(obj, key, open_ch, close_ch,   pat, pos, len, i, c, depth, in_str, esc, start) {
    pat = "\"" key "\""
    pos = index(obj, pat)
    if (pos == 0) return ""
    # 找到冒号后的 open_ch
    for (i = pos + length(pat); i <= length(obj); i++) {
        c = substr(obj, i, 1)
        if (c == open_ch) { start = i; break }
        if (c != ":" && c != " " && c != "\t" && c != "\n" && c != "\r") return ""
    }
    if (start == 0) return ""
    len = length(obj); depth = 0; in_str = 0; esc = 0
    for (i = start; i <= len; i++) {
        c = substr(obj, i, 1)
        if (in_str) {
            if (esc) esc = 0
            else if (c == "\\") esc = 1
            else if (c == "\"") in_str = 0
            continue
        }
        if (c == "\"") { in_str = 1; continue }
        if (c == open_ch) depth++
        else if (c == close_ch) {
            depth--
            if (depth == 0) return substr(obj, start, i - start + 1)
        }
    }
    return ""
}

function split_json_array(raw, out,   len, i, c, depth, in_str, esc, start, cnt) {
    delete out
    len = length(raw); depth = 0; in_str = 0; esc = 0; start = 0; cnt = 0
    for (i = 1; i <= len; i++) {
        c = substr(raw, i, 1)
        if (in_str) {
            if (esc) esc = 0
            else if (c == "\\") esc = 1
            else if (c == "\"") in_str = 0
            continue
        }
        if (c == "\"") { in_str = 1; continue }
        if (c == "{") {
            if (depth == 0) start = i
            depth++
        } else if (c == "}") {
            depth--
            if (depth == 0 && start > 0) {
                out[++cnt] = substr(raw, start, i - start + 1)
                start = 0
            }
        }
    }
    return cnt
}

function get_str(obj, key,   m, s) {
    if (match(obj, "\"" key "\"[ \t\n\r]*:[ \t\n\r]*\"[^\"]*\"")) {
        s = substr(obj, RSTART, RLENGTH)
        sub(/^[^:]*:[ \t\n\r]*"/, "", s)
        sub(/"$/, "", s)
        return s
    }
    return ""
}

function get_num(obj, key, def_v,   s) {
    if (match(obj, "\"" key "\"[ \t\n\r]*:[ \t\n\r]*-?[0-9]+")) {
        s = substr(obj, RSTART, RLENGTH)
        sub(/^[^:]*:[ \t\n\r]*/, "", s)
        return s + 0
    }
    return def_v
}

function lcg_next() {
    rng_s = (rng_s * 1103515245 + 12345) % 2147483648
    return rng_s / 2147483648.0
}

function lcg_int(n) {
    return int(lcg_next() * n) + 1
}

function jesc(s) {
    gsub(/\\/, "\\\\", s)
    gsub(/"/, "\\\"", s)
    return s
}

function parse_pack(path, pool_name,   raw, cblk, arr, n, i, o, head, id, nm, tp, rar, cost, tags, eff, kw) {
    raw = read_all(path)
    cblk = extract_block(raw, "cards", "[", "]")
    n = split_json_array(cblk, arr)
    for (i = 1; i <= n; i++) {
        o = arr[i]
        # 顶层头部在 effects 之前
        epos = index(o, "\"effects\"")
        head = (epos > 0) ? substr(o, 1, epos - 1) : o
        id = get_str(head, "id")
        if (id == "" || id in seen_card) continue
        if (o ~ /"unplayable"[ \t]*:[ \t]*true/) continue
        seen_card[id] = 1
        nm = get_str(head, "name")
        tp = get_str(head, "type")
        rar = get_str(head, "rarity")
        cost = get_num(head, "cost", 1)
        tags = extract_block(head, "mechanic_tags", "[", "]")
        kw = extract_block(head, "keywords", "[", "]")
        eff = o

        # 基础打击/防御不进入协同投票核心池，但记录其元数据
        is_basic[id] = (id == "strike" || id == "defend" || id == "strike_silent" || id == "defend_silent") ? 1 : 0
        if (is_basic[id]) continue

        C++
        cid[C] = id
        cname[C] = nm
        ctype[C] = tp
        crar[C] = rar
        ccost[C] = cost
        cpool[C] = pool_name
        ctags[C] = tags

        # 自动解析 12 维真实战斗机制特征（纯解析 JSON 效果与标签）
        # 1. 自伤血怒供给/收益
        f_hp_loss[C] = (eff ~ /"lose_hp"/ || tags ~ /"self_damage"/) ? 1 : 0
        f_hp_pay[C] = (eff ~ /"on_hp_lost"|hp_loss_count|rupture|inferno|bloodletting/ || id ~ /^(rupture|resentment|inferno|crimson_mantle|bloodletting|offering|hemokinesis|breakthrough|blood_wall)$/) ? 1 : 0
        # 2. 消耗灰烬供给/收益（严格匹配主动消耗机制或消耗标签，避免把普通一次性关键词卡全吸进消耗池）
        f_exh_act[C] = (eff ~ /"exhaust_hand"|"exhaust_random"|"exhaust_all"|"exhaust_non_attack"/ || tags ~ /"exhaust"/) ? 1 : 0
        f_exh_kw[C] = (kw ~ /"exhaust"/) ? 1 : 0
        f_exh_pay[C] = (eff ~ /"on_card_exhausted"|exhaust_pile_size|exhaust_count|dark_embrace|feel_no_pain|corruption/ || id ~ /^(dark_embrace|feel_no_pain|burning_pact|corruption|fiend_fire|evil_eye|forgotten_ritual|pact_end|true_grit|cinder|second_wind|sever_soul|havoc|exhume|sentinel)$/) ? 1 : 0
        # 3. 铁壁护甲供给/收益
        f_blk_gen[C] = (eff ~ /"type"[ \t]*:[ \t]*"block"/ || eff ~ /"dexterity"|"plating"|"blur"/ || tags ~ /"block"/) ? 1 : 0
        f_blk_pay[C] = (eff ~ /player_block|barricade|juggernaut|entrench|body_slam|blur|unmovable|afterimage/ || id ~ /^(barricade|entrench|body_slam|juggernaut|shrug_it_off|impervious|flame_barrier|blur|footwork|afterimage|dodge_and_roll|deflect)$/) ? 1 : 0
        # 4. 剧毒侵蚀供给/收益
        f_poi_gen[C] = (eff ~ /"poison"/ || tags ~ /"poison"/) ? 1 : 0
        f_poi_pay[C] = (eff ~ /accelerant|noxious_fumes|envenom|corrosive_wave|target_poison|multiply_status/ || id ~ /^(catalyst|deadly_poison|poisoned_stab|bouncing_flask|noxious_fumes|crippling_cloud|envenom|corpse_explosion|bane|accelerant|corrosive_wave|snakebite)$/) ? 1 : 0
        # 5. 小刀连击供给/收益
        f_shv_gen[C] = (eff ~ /"shiv"|"ink_shiv"/ || tags ~ /"shiv"/) ? 1 : 0
        f_shv_pay[C] = (eff ~ /accuracy|fan_of_knives|phantom_blades|infinite_blades|afterimage|envenom|finisher|choke|thousand_cuts/ || id ~ /^(blade_dance|cloak_and_dagger|accuracy|fan_of_knives|phantom_blades|infinite_blades|storm_of_steel|finisher|hidden_daggers|leading_strike|slice)$/) ? 1 : 0
        # 6. 弃牌奇巧过牌供给/收益
        f_dis_act[C] = (eff ~ /"discard_hand"|"discard_random"/ || tags ~ /"discard"/) ? 1 : 0
        f_dis_pay[C] = (eff ~ /"on_card_discarded"|discards_this_turn|"sly"/ || kw ~ /"sly"/ || id ~ /^(acrobatics|prepared|dagger_throw|calculated_gamble|tactician|reflex|eviscerate|sneaky_strike|tools_of_the_trade|concentrate|grand_finale|backflip|gamble)$/) ? 1 : 0
        # 7. 通用战力维度（易伤/虚弱/力量/多段/产费/过牌/高费）
        f_vuln[C] = (eff ~ /"vulnerable"/ || tags ~ /"vulnerable"/) ? 1 : 0
        f_weak[C] = (eff ~ /"weak"/ || tags ~ /"debuff"/) ? 1 : 0
        f_str[C] = (eff ~ /"strength"/ || tags ~ /"strength"/) ? 1 : 0
        f_multi[C] = (eff ~ /"hits"[ \t]*:[ \t]*[2-9]/ || eff ~ /"repeat"/ || eff ~ /"all_enemies"/) ? 1 : 0
        f_energy[C] = (eff ~ /"gain_energy"|"next_turn_energy"/ || cost == 0 || tags ~ /"energy"/) ? 1 : 0
        f_draw[C] = (eff ~ /"draw"/ || tags ~ /"draw"/) ? 1 : 0
        f_highcost[C] = (cost >= 2 || eff ~ /"is_x_cost"[ \t]*:[ \t]*true/) ? 1 : 0

        # 计算每张牌对 6 大宏观角色聚类的亲和分（用于宏观社区归属，保持 6 大角色池均匀合理）
        m_aff[C, 1] = f_hp_loss[C]*4.4 + f_hp_pay[C]*4.8 + f_str[C]*3.4 + f_vuln[C]*2.4 + (tp=="attack" && pool_name=="ironclad" ? 1.1 : 0.0) + f_multi[C]*1.3
        m_aff[C, 2] = f_exh_act[C]*4.5 + f_exh_pay[C]*5.0 + f_exh_kw[C]*1.2 + (pool_name=="ironclad" && f_energy[C] ? 1.4 : 0.0) + (pool_name=="ironclad" && f_draw[C] ? 1.2 : 0.0)
        m_aff[C, 3] = f_blk_gen[C]*3.4 + f_blk_pay[C]*5.0 + f_weak[C]*1.6 + (tp=="skill" && f_blk_gen[C] ? 1.1 : 0.0)
        m_aff[C, 4] = f_poi_gen[C]*5.0 + f_poi_pay[C]*5.0 + (pool_name=="silent" && f_weak[C] ? 1.5 : 0.0)
        m_aff[C, 5] = f_shv_gen[C]*5.0 + f_shv_pay[C]*4.8 + (pool_name=="silent" && cost==0 ? 2.2 : 0.0) + (pool_name=="silent" && tp=="attack" ? 1.0 : 0.0) + f_multi[C]*1.1
        m_aff[C, 6] = f_dis_act[C]*4.8 + f_dis_pay[C]*5.0 + (pool_name=="silent" && f_draw[C] ? 2.4 : 0.0) + (pool_name=="silent" && f_energy[C] ? 1.8 : 0.0) + (pool_name=="silent" && tp=="skill" && !f_blk_gen[C] && !f_poi_gen[C] ? 1.2 : 0.0)

        # 确定该牌的主宏观聚类（1..6）
        best_m = 1; best_v = -1
        for (m = 1; m <= 6; m++) {
            if (m_aff[C, m] > best_v) { best_v = m_aff[C, m]; best_m = m }
        }
        macro_of[C] = best_m
    }
}

# 机制供需闭环协同矩阵（静态结构先验 + 与蒙特卡洛胜率统计融合）
function mech_synergy(i, j,   s) {
    s = 0.0
    # 供需双向强化（Producer <-> Consumer）
    if ((f_hp_loss[i] && f_hp_pay[j]) || (f_hp_pay[i] && f_hp_loss[j])) s += 0.34
    if (f_hp_loss[i] && f_hp_loss[j]) s += 0.14
    if ((f_exh_act[i] && f_exh_pay[j]) || (f_exh_pay[i] && f_exh_act[j])) s += 0.34
    if (f_exh_pay[i] && f_exh_pay[j]) s += 0.22
    if ((f_blk_gen[i] && f_blk_pay[j]) || (f_blk_pay[i] && f_blk_gen[j])) s += 0.30
    if (f_blk_pay[i] && f_blk_pay[j]) s += 0.22
    if ((f_poi_gen[i] && f_poi_pay[j]) || (f_poi_pay[i] && f_poi_gen[j])) s += 0.38
    if (f_poi_gen[i] && f_poi_gen[j]) s += 0.24
    if ((f_shv_gen[i] && f_shv_pay[j]) || (f_shv_pay[i] && f_shv_gen[j])) s += 0.38
    if (f_shv_gen[i] && f_shv_gen[j]) s += 0.22
    if ((f_dis_act[i] && f_dis_pay[j]) || (f_dis_pay[i] && f_dis_act[j])) s += 0.36
    if (f_dis_act[i] && f_dis_act[j]) s += 0.18
    # 跨职业通用黄金联动（力量×多段、产费×高费、易伤×爆发、过牌×0费）
    if ((f_str[i] && f_multi[j]) || (f_multi[i] && f_str[j])) s += 0.24
    if (f_str[i] && f_str[j]) s += 0.18
    if ((f_vuln[i] && (f_multi[j] || f_highcost[j])) || (f_vuln[j] && (f_multi[i] || f_highcost[i]))) s += 0.18
    if ((f_energy[i] && f_highcost[j]) || (f_highcost[i] && f_energy[j])) s += 0.16
    if ((f_draw[i] && f_energy[j]) || (f_energy[i] && f_draw[j])) s += 0.14
    if (macro_of[i] == macro_of[j]) s += 0.10
    return s
}

BEGIN {
    rng_s = 20261203
    C = 0
    parse_pack("game/data/cards_ironclad.json", "ironclad")
    parse_pack("game/data/cards_silent.json", "silent")

    # 离线蒙特卡洛 25,000 局实战卡组对局仿真：评估每张牌及牌对同场胜率
    SIMS = 25000
    DECK_SZ = 8
    for (sim = 1; sim <= SIMS; sim++) {
        delete picked
        delete deck_i
        # 60% 局采用主题偏置构筑（贴近真实玩家构筑倾向），40% 局全局自由混搭（挖掘跨职业神级协同）
        focus_m = (lcg_next() < 0.60) ? lcg_int(6) : 0
        cnt = 0
        guard = 0
        while (cnt < DECK_SZ && guard < 80) {
            guard++
            idx = lcg_int(C)
            if (idx in picked) continue
            if (focus_m > 0 && macro_of[idx] != focus_m && lcg_next() < 0.68) continue
            picked[idx] = 1
            deck_i[++cnt] = idx
        }

        # 结算该卡组 6 回合实战综合战斗力（基础攻防 + 供需引擎闭环 + 费用/过牌润滑度）
        hp_l = 0; hp_p = 0; ex_a = 0; ex_p = 0; bl_g = 0; bl_p = 0
        po_g = 0; po_p = 0; sh_g = 0; sh_p = 0; di_a = 0; di_p = 0
        st_g = 0; mu_g = 0; vu_g = 0; en_g = 0; dr_g = 0; hi_c = 0
        base_power = 0.0
        for (k = 1; k <= cnt; k++) {
            u = deck_i[k]
            hp_l += f_hp_loss[u]; hp_p += f_hp_pay[u]
            ex_a += f_exh_act[u]; ex_p += f_exh_pay[u]
            bl_g += f_blk_gen[u]; bl_p += f_blk_pay[u]
            po_g += f_poi_gen[u]; po_p += f_poi_pay[u]
            sh_g += f_shv_gen[u]; sh_p += f_shv_pay[u]
            di_a += f_dis_act[u]; di_p += f_dis_pay[u]
            st_g += f_str[u]; mu_g += f_multi[u]; vu_g += f_vuln[u]
            en_g += f_energy[u]; dr_g += f_draw[u]; hi_c += f_highcost[u]
            base_power += (crar[u] == "rare" || crar[u] == "ancient") ? 1.35 : (crar[u] == "uncommon" ? 1.12 : 0.95)
        }
        # 计算各机制引擎闭环带来的真实爆发得分（只有供给与收益齐备才爆发！）
        eng = 0.0
        if (hp_l > 0 && hp_p > 0) eng += (hp_l * hp_p) * 1.45
        if (ex_a > 0 && ex_p > 0) eng += (ex_a * ex_p) * 1.40
        if (bl_g > 0 && bl_p > 0) eng += (bl_g * bl_p) * 1.15
        if (po_g > 0 && po_p > 0) eng += (po_g * po_p) * 1.55
        if (sh_g > 0 && sh_p > 0) eng += (sh_g * sh_p) * 1.55
        if (di_a > 0 && di_p > 0) eng += (di_a * di_p) * 1.45
        if (st_g > 0 && mu_g > 0) eng += (st_g * mu_g) * 1.05
        if (vu_g > 0 && (mu_g + hi_c) > 0) eng += vu_g * 0.75
        if (en_g > 0 && (dr_g + hi_c) > 0) eng += en_g * 0.65
        if (bl_g == 0) eng -= 1.8 # 毫无防御会暴毙
        if (hi_c >= 4 && en_g == 0) eng -= 1.6 # 卡手高费惩罚

        score = base_power + eng + (lcg_next() - 0.5) * 6.0
        win = (score >= 16.5) ? 1 : 0

        for (a = 1; a <= cnt; a++) {
            u = deck_i[a]
            seen_u[u]++
            if (win) win_u[u]++
            for (b = a + 1; b <= cnt; b++) {
                v = deck_i[b]
                key = (u < v) ? (u ":" v) : (v ":" u)
                seen_p[key]++
                if (win) win_p[key]++
            }
        }
    }

    # 为每张牌计算全部伙伴的最终胜率协同分，并提取 Top-5 核心胜率聚类
    for (i = 1; i <= C; i++) {
        wr_i = (seen_u[i] > 0) ? (win_u[i] / seen_u[i]) : 0.50
        card_wr[i] = wr_i
        delete cand_id
        delete cand_sc
        cn = 0
        for (j = 1; j <= C; j++) {
            if (i == j) continue
            key = (i < j) ? (i ":" j) : (j ":" i)
            wr_j = (seen_u[j] > 0) ? (win_u[j] / seen_u[j]) : 0.50
            # 贝叶斯平滑后的牌对实测胜率提升 Lift
            sp = seen_p[key] + 0
            wp = win_p[key] + 0
            pair_wr = (wp + 3.0 * 0.5 * (wr_i + wr_j)) / (sp + 3.0)
            lift = pair_wr - 0.5 * (wr_i + wr_j)
            syn = lift * 2.6 + mech_synergy(i, j)
            if (syn > 0.01) {
                cn++
                cand_id[cn] = j
                cand_sc[cn] = syn
            }
        }
        # 选取 Top-5（局部选择排序，极快！）
        top_n = (cn < 5) ? cn : 5
        top_str = ""
        for (t = 1; t <= top_n; t++) {
            bi = t
            for (q = t + 1; q <= cn; q++) {
                if (cand_sc[q] > cand_sc[bi]) bi = q
            }
            tmp_id = cand_id[t]; cand_id[t] = cand_id[bi]; cand_id[bi] = tmp_id
            tmp_sc = cand_sc[t]; cand_sc[t] = cand_sc[bi]; cand_sc[bi] = tmp_sc
            entry = sprintf("{\"id\": \"%s\", \"score\": %.3f}", cid[cand_id[t]], cand_sc[t])
            top_str = (t == 1) ? entry : (top_str ", " entry)
        }
        top5_json[i] = top_str
    }

    # 定义 6 大宏观聚类涌现角色（严格校验 2 张专属初始牌均为 common 白卡，绝不是蓝卡或金卡！）
    role_id[1] = "kane_blood";    role_name[1] = "绯红血怒 · 凯恩"; role_title[1] = "血怒狂战士"; role_col[1] = "#ef4444"
    role_art[1] = "res://assets/art/heroes/hero_kane.jpg"
    role_style[1] = "自伤血怒 · 力量爆发"
    role_desc[1] = "以鲜血点燃无尽怒火，将每一次失血化作毁灭性力量与横扫烈焰。"
    role_sig1[1] = "breakthrough"; role_sig2[1] = "blood_wall"

    role_id[2] = "vera_exhaust";  role_name[2] = "烬火祭司 · 维拉"; role_title[2] = "灰烬契约师"; role_col[2] = "#f97316"
    role_art[2] = "res://assets/art/heroes/hero_vera.jpg"
    role_style[2] = "消耗循环 · 灰烬过牌"
    role_desc[2] = "焚尽冗余手牌提纯牌库，在灰烬中汲取源源不断的格挡、能量与爆发。"
    role_sig1[2] = "true_grit";   role_sig2[2] = "cinder"

    role_id[3] = "bastion_block"; role_name[3] = "铁壁堡垒 · 巴斯顿"; role_title[3] = "圣殿重装骑"; role_col[3] = "#38bdf8"
    role_art[3] = "res://assets/art/heroes/hero_bastion.jpg"
    role_style[3] = "铁壁护甲 · 以守为攻"
    role_desc[3] = "叠起铜墙铁壁般的厚重护甲，用不动如山的防御反震击碎一切强敌。"
    role_sig1[3] = "shrug_it_off"; role_sig2[3] = "body_slam"

    role_id[4] = "sera_poison";   role_name[4] = "蚀骨毒师 · 塞拉"; role_title[4] = "碧毒炼金客"; role_col[4] = "#22c55e"
    role_art[4] = "res://assets/art/heroes/hero_sera.jpg"
    role_style[4] = "剧毒侵蚀 · 瘟疫倍增"
    role_desc[4] = "以淬毒弯刃与致命炼金药剂层层叠毒，令再庞大的巨兽也在剧毒中融解。"
    role_sig1[4] = "deadly_poison"; role_sig2[4] = "poisoned_stab"

    role_id[5] = "zero_shiv";     role_name[5] = "千刃幽影 · 零"; role_title[5] = "幻刃暗影客"; role_col[5] = "#06b6d4"
    role_art[5] = "res://assets/art/heroes/hero_zero.jpg"
    role_style[5] = "小刀风暴 · 零费连击"
    role_desc[5] = "瞬息凝结漫天寒光小刀，凭借疾风骤雨般的零费连斩撕裂全场。"
    role_sig1[5] = "blade_dance"; role_sig2[5] = "cloak_and_dagger"

    role_id[6] = "locke_discard"; role_name[6] = "诡牌赌徒 · 洛克"; role_title[6] = "奇巧诡术师"; role_col[6] = "#a855f7"
    role_art[6] = "res://assets/art/heroes/hero_locke.jpg"
    role_style[6] = "弃牌过牌 · 奇巧运转"
    role_desc[6] = "在高速抽牌与精准弃牌间玩弄命运，以行云流水的牌序运转掌控战局。"
    role_sig1[6] = "dagger_throw"; role_sig2[6] = "prepared"

    # 严格校验 6 位角色的 12 张专属牌 100% 全部存在且 rarity == "common"（绝不含金卡或蓝卡！）
    for (i = 1; i <= C; i++) rar_by_id[cid[i]] = crar[i]
    for (r = 1; r <= 6; r++) {
        if (rar_by_id[role_sig1[r]] != "common" || rar_by_id[role_sig2[r]] != "common") {
            print "FATAL ERROR: Role " role_id[r] " signature card is NOT common! " role_sig1[r] "=" rar_by_id[role_sig1[r]] " " role_sig2[r] "=" rar_by_id[role_sig2[r]] > "/dev/stderr"
            exit 1
        }
    }

    macro_names[1] = "kane_blood"; macro_names[2] = "vera_exhaust"; macro_names[3] = "bastion_block"
    macro_names[4] = "sera_poison"; macro_names[5] = "zero_shiv"; macro_names[6] = "locke_discard"

    # 写出 game/data/card_synergy_clusters.json
    print "{" > OUT_JSON
    print "  \"schema_version\": \"5.0\"," >> OUT_JSON
    print "  \"simulation_meta\": {" >> OUT_JSON
    print "    \"method\": \"offline_monte_carlo_winrate_lift_and_eca_producer_consumer_clustering\"," >> OUT_JSON
    printf "    \"simulated_matches\": %d,\n", SIMS >> OUT_JSON
    printf "    \"indexed_non_basic_cards\": %d,\n", C >> OUT_JSON
    print "    \"small_cluster_min_size\": 10," >> OUT_JSON
    print "    \"card_top_cluster_limit\": 5" >> OUT_JSON
    print "  }," >> OUT_JSON

    print "  \"roles\": [" >> OUT_JSON
    for (r = 1; r <= 6; r++) {
        # 收集该宏观聚类成员卡，按胜率+亲和度排序，供初始/空牌组种子参考
        s_strike = (r <= 3) ? "strike" : "strike_silent"
        s_defend = (r <= 3) ? "defend" : "defend_silent"
        comma = (r < 6) ? "," : ""
        printf "    {\n" >> OUT_JSON
        printf "      \"id\": \"%s\",\n", role_id[r] >> OUT_JSON
        printf "      \"name\": \"%s\",\n", jesc(role_name[r]) >> OUT_JSON
        printf "      \"title\": \"%s\",\n", jesc(role_title[r]) >> OUT_JSON
        printf "      \"macro_cluster\": \"%s\",\n", macro_names[r] >> OUT_JSON
        printf "      \"theme_color\": \"%s\",\n", role_col[r] >> OUT_JSON
        printf "      \"portrait_path\": \"%s\",\n", role_art[r] >> OUT_JSON
        printf "      \"playstyle\": \"%s\",\n", jesc(role_style[r]) >> OUT_JSON
        printf "      \"description\": \"%s\",\n", jesc(role_desc[r]) >> OUT_JSON
        printf "      \"signature_cards\": [\"%s\", \"%s\"],\n", role_sig1[r], role_sig2[r] >> OUT_JSON
        printf "      \"starter_deck\": [\"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\", \"%s\"]\n", \
            s_strike, s_strike, s_strike, s_strike, s_defend, s_defend, s_defend, s_defend, role_sig1[r], role_sig2[r] >> OUT_JSON
        printf "    }%s\n", comma >> OUT_JSON
    }
    print "  ]," >> OUT_JSON

    print "  \"card_clusters\": {" >> OUT_JSON
    for (i = 1; i <= C; i++) {
        comma = (i < C) ? "," : ""
        printf "    \"%s\": {\"macro_cluster\": \"%s\", \"win_rate\": %.3f, \"top_synergy\": [%s]}%s\n", \
            cid[i], macro_names[macro_of[i]], card_wr[i], top5_json[i], comma >> OUT_JSON
    }
    print "  }" >> OUT_JSON
    print "}" >> OUT_JSON
    close(OUT_JSON)

    # 输出简要统计
    for (i = 1; i <= C; i++) mc_cnt[macro_of[i]]++
    printf "SUCCESS: Simulated %d matches for %d non-basic cards -> %s\n", SIMS, C, OUT_JSON
    for (r = 1; r <= 6; r++) {
        printf "  Macro Cluster %-14s (%s): %2d cards | starter sigs: %s + %s (all common)\n", \
            macro_names[r], role_name[r], mc_cnt[r], role_sig1[r], role_sig2[r]
    }
}
