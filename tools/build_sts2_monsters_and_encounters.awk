# 根据 Spire Codex 一手官方中文数据构建《杀戮尖塔 2》三幕四版地图全量遭遇战与怪物定义
# 用法：awk -f tools/build_sts2_monsters_and_encounters.awk \
#       -v ENC_FILE=... -v MON_FILE=... -v OUT_JSON=game/data/enemies_sts2_full.json \
#       -v OUT_TSV=...

function read_all(path,   line, buf) {
    buf = ""
    while ((getline line < path) > 0) {
        buf = buf line "\n"
    }
    close(path)
    return buf
}

# 将顶层 JSON 数组切分为独立对象数组 out[1..n]
function split_json_array(raw, out,   len, i, c, depth, in_str, esc, start, cnt) {
    delete out
    len = length(raw)
    depth = 0; in_str = 0; esc = 0; start = 0; cnt = 0
    for (i = 1; i <= len; i++) {
        c = substr(raw, i, 1)
        if (in_str) {
            if (esc) { esc = 0 }
            else if (c == "\\") { esc = 1 }
            else if (c == "\"") { in_str = 0 }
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

# 在指定字段之后提取 JSON 块（数组 [...] 或对象 {...}）
function extract_block(obj, key, open_ch, close_ch,   pat, pos, len, i, c, depth, in_str, esc, start) {
    pat = "\"" key "\":" open_ch
    pos = index(obj, pat)
    if (pos == 0) return ""
    start = pos + length(pat) - 1
    len = length(obj)
    depth = 0; in_str = 0; esc = 0
    for (i = start; i <= len; i++) {
        c = substr(obj, i, 1)
        if (in_str) {
            if (esc) { esc = 0 }
            else if (c == "\\") { esc = 1 }
            else if (c == "\"") { in_str = 0 }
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

function get_str(obj, key,   pat, pos, rest, i, c, esc, out) {
    pat = "\"" key "\":\""
    pos = index(obj, pat)
    if (pos == 0) return ""
    rest = substr(obj, pos + length(pat))
    out = ""; esc = 0
    for (i = 1; i <= length(rest); i++) {
        c = substr(rest, i, 1)
        if (esc) { out = out "\\" c; esc = 0; continue }
        if (c == "\\") { esc = 1; continue }
        if (c == "\"") break
        out = out c
    }
    return out
}

function get_num(obj, key, def_val,   pat, pos, rest) {
    pat = "\"" key "\":"
    pos = index(obj, pat)
    if (pos == 0) return def_val
    rest = substr(obj, pos + length(pat))
    if (match(rest, /^-?[0-9]+/)) {
        return substr(rest, RSTART, RLENGTH) + 0
    }
    return def_val
}

function jesc(s) {
    gsub(/\\/, "\\\\", s)
    gsub(/"/, "\\\"", s)
    gsub(/\r/, "", s)
    gsub(/\n/, " ", s)
    return s
}

function to_act_id(act_name) {
    if (act_name == "Act 1 - Overgrowth") return "overgrowth"
    if (act_name == "Act 1 - Underdocks") return "underdocks"
    if (act_name == "Act 2 - Hive") return "hive"
    if (act_name == "Act 3 - Glory") return "glory"
    return ""
}

function to_act_num(act_id) {
    if (act_id == "overgrowth" || act_id == "underdocks") return 1
    if (act_id == "hive") return 2
    if (act_id == "glory") return 3
    return 1
}

function to_tier(rt) {
    if (rt == "Boss") return "boss"
    if (rt == "Elite") return "elite"
    return "normal"
}

function map_monster_id(raw_id,   low) {
    if (raw_id == "DECIMILLIPEDE_SEGMENT_FRONT") return "decimillipede_front"
    if (raw_id == "DECIMILLIPEDE_SEGMENT_MIDDLE") return "decimillipede_middle"
    if (raw_id == "DECIMILLIPEDE_SEGMENT_BACK") return "decimillipede_back"
    low = tolower(raw_id)
    return low
}

function map_intent_type(raw_intent, has_dmg, has_blk, has_heal, has_debuff, has_buff) {
    if (raw_intent == "Sleep") return "sleep"
    if (raw_intent == "Stun") return "stun"
    if (has_dmg && has_blk) return "attack_defend"
    if (has_dmg && has_debuff) return "attack_debuff"
    if (has_dmg && has_buff) return "attack_buff"
    if (has_dmg) return "attack"
    if (has_blk && has_buff) return "defend_buff"
    if (has_blk) return "defend"
    if (has_debuff) return "debuff"
    if (has_buff || has_heal) return "buff"
    return "buff"
}

# 将 STS2 官方 power_id 映射为本引擎状态键（target 返回 "self" 或 "player"）
function map_power(pid,   p) {
    p = toupper(pid)
    if (p == "STRENGTH") return "self:strength"
    if (p == "DEXTERITY") return "self:dexterity"
    if (p == "PLATING" || p == "METALLICIZE" || p == "CURL_UP" || p == "HARDENED_SHELL" || p == "RAMPART") return "self:metallicize"
    if (p == "THORNS" || p == "SHARP_HIDE") return "self:thorns"
    if (p == "ARTIFACT") return "self:artifact"
    if (p == "RITUAL" || p == "POSSESS_STRENGTH" || p == "TERRITORIAL") return "self:ritual"
    if (p == "ENRAGE" || p == "CRAB_RAGE") return "self:enrage"
    if (p == "INTANGIBLE" || p == "SLIPPERY" || p == "FLUTTER") return "self:intangible"
    if (p == "PAINFUL_STABS" || p == "PAPER_CUTS") return "self:painful_stabs"
    if (p == "SLOW") return "self:slow"
    if (p == "VIGOR") return "self:strength"
    if (p == "WEAK" || p == "SHRIEK") return "player:weak"
    if (p == "VULNERABLE" || p == "TENDER") return "player:vulnerable"
    if (p == "FRAIL" || p == "TANGLED") return "player:frail"
    if (p == "POISON" || p == "SMOGGY") return "player:poison"
    if (p == "HEX" || p == "CONSTRICT" || p == "CHAINS_OF_BINDING") return "player:weak"
    return ""
}

BEGIN {
    # 已经在 enemies_starter.json 中手工精调过的 9 只怪物，避免覆盖
    starter_skip["seapunk"] = 1
    starter_skip["bygone_effigy"] = 1
    starter_skip["decimillipede_front"] = 1
    starter_skip["decimillipede_middle"] = 1
    starter_skip["decimillipede_back"] = 1
    starter_skip["flail_knight"] = 1
    starter_skip["magi_knight"] = 1
    starter_skip["spectral_knight"] = 1
    starter_skip["test_subject"] = 1

    # 遭遇战同屏数量精选覆写（确保同屏 1~3 只，贴合原版体感且覆盖全部 98 种怪物）
    enc_override["NIBBITS_NORMAL"] = "nibbit,nibbit"
    enc_override["INKLETS_NORMAL"] = "inklet,inklet"
    enc_override["TWO_TAILED_RATS_NORMAL"] = "two_tailed_rat,two_tailed_rat"
    enc_override["CORPSE_SLUGS_WEAK"] = "corpse_slug,corpse_slug"
    enc_override["CORPSE_SLUGS_NORMAL"] = "corpse_slug,corpse_slug,corpse_slug"
    enc_override["CHOMPERS_NORMAL"] = "chomper,chomper"
    enc_override["EXOSKELETONS_WEAK"] = "exoskeleton,exoskeleton"
    enc_override["EXOSKELETONS_NORMAL"] = "exoskeleton,exoskeleton,exoskeleton"
    enc_override["MYTES_NORMAL"] = "myte,myte,myte"
    enc_override["SCROLLS_OF_BITING_WEAK"] = "scroll_of_biting,scroll_of_biting"
    enc_override["SCROLLS_OF_BITING_NORMAL"] = "scroll_of_biting,scroll_of_biting,scroll_of_biting"
    enc_override["PHANTASMAL_GARDENERS_ELITE"] = "phantasmal_gardener,phantasmal_gardener,phantasmal_gardener"
    enc_override["AXEBOTS_NORMAL"] = "axebot,axebot"
    enc_override["THE_KIN_BOSS"] = "kin_follower,kin_follower,kin_priest"
    enc_override["SLIMES_WEAK"] = "leaf_slime_m,twig_slime_s"
    enc_override["SLIMES_NORMAL"] = "leaf_slime_m,twig_slime_m,leaf_slime_s"
    enc_override["SLITHERING_STRANGLER_NORMAL"] = "slithering_strangler,snapping_jaxfruit,twig_slime_s"
    enc_override["RUBY_RAIDERS_NORMAL"] = "assassin_ruby_raider,axe_ruby_raider,crossbow_ruby_raider"
    enc_override["BOWLBUGS_WEAK"] = "bowlbug_egg,bowlbug_nectar"
    enc_override["BOWLBUGS_NORMAL"] = "bowlbug_egg,bowlbug_rock,bowlbug_silk"
    enc_override["FLYCONID_NORMAL"] = "flyconid,leaf_slime_m"
    enc_override["GREMLIN_MERC_NORMAL"] = "gremlin_merc,fat_gremlin,sneaky_gremlin"
    enc_override["DECIMILLIPEDE_ELITE"] = "decimillipede_front,decimillipede_middle,decimillipede_back"
    enc_override["KNIGHTS_ELITE"] = "flail_knight,magi_knight,spectral_knight"
    enc_override["BYGONE_EFFIGY_ELITE"] = "bygone_effigy"
    enc_override["SEAPUNK_WEAK"] = "seapunk"
    enc_override["TEST_SUBJECT_BOSS"] = "test_subject"

    enc_raw = read_all(ENC_FILE)
    mon_raw = read_all(MON_FILE)

    enc_cnt = split_json_array(enc_raw, enc_objs)
    mon_cnt = split_json_array(mon_raw, mon_objs)

    # 第一步：提取四大地图的 80 场正式遭遇 + 1 场补充劫掠者重装组，确保全部 98 种怪都可遭遇
    out_enc_cnt = 0
    for (i = 1; i <= enc_cnt; i++) {
        o = enc_objs[i]
        act_name = get_str(o, "act")
        act_id = to_act_id(act_name)
        if (act_id == "") continue

        raw_eid = get_str(o, "id")
        ename = get_str(o, "name")
        rt = get_str(o, "room_type")
        tier = to_tier(rt)
        is_weak = (index(o, "\"is_weak\":true") > 0) ? 1 : 0

        if (raw_eid in enc_override) {
            elist = enc_override[raw_eid]
        } else {
            mblk = extract_block(o, "monsters", "[", "]")
            mc = split_json_array(mblk, mobjs)
            elist = ""
            for (j = 1; j <= mc && j <= 3; j++) {
                mid = map_monster_id(get_str(mobjs[j], "id"))
                if (mid != "") {
                    elist = (elist == "" ? mid : elist "," mid)
                }
            }
        }
        if (elist == "") continue

        out_enc_cnt++
        e_id[out_enc_cnt] = tolower(raw_eid)
        e_act[out_enc_cnt] = act_id
        e_act_num[out_enc_cnt] = to_act_num(act_id)
        e_tier[out_enc_cnt] = tier
        e_weak[out_enc_cnt] = is_weak
        e_title[out_enc_cnt] = ename
        e_list[out_enc_cnt] = elist

        # 记录每个怪的归属地图（供 SVG 美术配色参考）与必选集合
        n_m = split(elist, tmp_m, ",")
        for (j = 1; j <= n_m; j++) {
            needed_mon[tmp_m[j]] = 1
            if (!(tmp_m[j] in mon_act)) mon_act[tmp_m[j]] = act_id
        }
    }

    # 补充 1 场密林强怪：红宝石劫掠者重装队（让 brute_ruby_raider 与 tracker_ruby_raider 也能正常登场！）
    out_enc_cnt++
    e_id[out_enc_cnt] = "ruby_raiders_heavy_normal"
    e_act[out_enc_cnt] = "overgrowth"
    e_act_num[out_enc_cnt] = 1
    e_tier[out_enc_cnt] = "normal"
    e_weak[out_enc_cnt] = 0
    e_title[out_enc_cnt] = "红宝石劫掠者（重装队）"
    e_list[out_enc_cnt] = "brute_ruby_raider,tracker_ruby_raider"
    needed_mon["brute_ruby_raider"] = 1; mon_act["brute_ruby_raider"] = "overgrowth"
    needed_mon["tracker_ruby_raider"] = 1; mon_act["tracker_ruby_raider"] = "overgrowth"

    # 第二步：解析全部怪物（仅保留四大地图遭遇引用的正式战斗怪，排除 starter 已手工精调的 9 只）
    out_mon_cnt = 0
    for (i = 1; i <= mon_cnt; i++) {
        o = mon_objs[i]
        raw_mid = get_str(o, "id")
        mid = map_monster_id(raw_mid)
        if (!(mid in needed_mon)) continue
        if (mid in starter_skip) continue

        # 截出头部用于提取顶层字段，避免误抓 moves 内层同名字段
        mpos = index(o, "\"moves\":")
        head = (mpos > 0) ? substr(o, 1, mpos - 1) : o
        mname = get_str(head, "name")
        mtype = get_str(head, "type")
        tier = to_tier(mtype)
        min_hp = get_num(head, "min_hp", 40)
        max_hp = get_num(head, "max_hp", min_hp)
        if (max_hp < min_hp) max_hp = min_hp
        hp = int((min_hp + max_hp) / 2 + 0.5)
        if (hp < 8) hp = 20

        act_id = (mid in mon_act) ? mon_act[mid] : "overgrowth"
        act_num = to_act_num(act_id)

        # 固有状态 innate_powers
        iblk = extract_block(o, "innate_powers", "[", "]")
        innate_json = "{"
        if (iblk != "") {
            ic = split_json_array(iblk, iobjs)
            delete innate_map
            for (j = 1; j <= ic; j++) {
                pid = get_str(iobjs[j], "power_id")
                amt = get_num(iobjs[j], "amount", 1)
                if (amt <= 0) amt = 1
                mapped = map_power(pid)
                if (index(mapped, "self:") == 1) {
                    sk = substr(mapped, 6)
                    if (sk == "intangible" && amt > 2) amt = 2
                    if (sk == "metallicize" && amt > 18) amt = 18
                    if (sk == "ritual" && amt > 4) amt = 4
                    innate_map[sk] += amt
                }
            }
            first_in = 1
            for (sk in innate_map) {
                innate_json = innate_json (first_in ? "" : ", ") "\"" sk "\": " innate_map[sk]
                first_in = 0
            }
        }
        innate_json = innate_json "}"

        # 解析招式数组 moves
        mv_blk = extract_block(o, "moves", "[", "]")
        mv_c = split_json_array(mv_blk, mv_objs)
        moves_json = ""
        delete mv_ids
        mv_out_n = 0

        for (j = 1; j <= mv_c; j++) {
            mo = mv_objs[j]
            raw_mvid = get_str(mo, "id")
            mvid = tolower(raw_mvid)
            mvname = get_str(mo, "name")
            if (mvname == "") mvname = mvid
            raw_intent = get_str(mo, "intent")

            dmg_blk = extract_block(mo, "damage", "{", "}")
            dmg_val = (dmg_blk != "") ? get_num(dmg_blk, "normal", 0) : 0
            hits = (dmg_blk != "") ? get_num(dmg_blk, "hit_count", 1) : 1
            if (hits < 1) hits = 1
            blk_val = get_num(mo, "block", 0)
            heal_val = get_num(mo, "heal", 0)

            # 按意图兜底确保不会出现空攻击/空防御/空治疗
            if (index(raw_intent, "Attack") > 0 && dmg_val <= 0) {
                dmg_val = 5 + act_num * 3 + (tier == "boss" ? 5 : (tier == "elite" ? 3 : 0))
            }
            if (index(raw_intent, "Defend") > 0 && blk_val <= 0) {
                blk_val = 6 + act_num * 3 + (tier == "boss" ? 6 : 0)
            }
            if (index(raw_intent, "Heal") > 0 && heal_val <= 0) {
                heal_val = int(hp * 0.12)
                if (heal_val < 6) heal_val = 6
                if (heal_val > 35) heal_val = 35
            }

            # 组装 actions
            act_arr = ""
            act_n = 0
            has_dmg = 0; has_blk = 0; has_heal = 0; has_debuff = 0; has_buff = 0

            if (dmg_val > 0) {
                act_arr = act_arr (act_n > 0 ? ", " : "") "{\"type\": \"damage\", \"amount\": " dmg_val ", \"hits\": " hits "}"
                act_n++; has_dmg = 1
            }
            if (blk_val > 0) {
                act_arr = act_arr (act_n > 0 ? ", " : "") "{\"type\": \"block\", \"amount\": " blk_val "}"
                act_n++; has_blk = 1
            }
            if (heal_val > 0) {
                act_arr = act_arr (act_n > 0 ? ", " : "") "{\"type\": \"heal_self\", \"amount\": " heal_val "}"
                act_n++; has_heal = 1
            }

            # 招式附带 powers
            pblk = extract_block(mo, "powers", "[", "]")
            if (pblk != "") {
                pc = split_json_array(pblk, pobjs)
                for (p = 1; p <= pc; p++) {
                    pid = get_str(pobjs[p], "power_id")
                    amt = get_num(pobjs[p], "amount", 1)
                    if (amt <= 0) amt = 1
                    mapped = map_power(pid)
                    if (mapped != "") {
                        split(mapped, mp, ":")
                        tgt = mp[1]; sk = mp[2]
                        if (sk == "strength" && amt > 6) amt = 6
                        if (sk == "weak" && amt > 3) amt = 3
                        if (sk == "vulnerable" && amt > 3) amt = 3
                        if (sk == "frail" && amt > 3) amt = 3
                        act_arr = act_arr (act_n > 0 ? ", " : "") "{\"type\": \"apply_status\", \"target\": \"" tgt "\", \"status\": \"" sk "\", \"amount\": " amt "}"
                        act_n++
                        if (tgt == "player") has_debuff = 1
                        else has_buff = 1
                    }
                }
            }

            # 若官方招式标了 Status / Debuff / Buff / Summon 但 powers 字段为 null，智能补全贴切机制
            if (index(raw_intent, "Status") > 0) {
                stat_card = (act_num >= 2) ? "burn" : "wound"
                stat_cnt = (tier == "boss") ? 2 : 1
                act_arr = act_arr (act_n > 0 ? ", " : "") "{\"type\": \"add_status_card\", \"card_id\": \"" stat_card "\", \"pile\": \"discard\", \"amount\": " stat_cnt "}"
                act_n++; has_debuff = 1
            }
            if (index(raw_intent, "Debuff") > 0 && !has_debuff) {
                d_st = (j % 2 == 0) ? "vulnerable" : "weak"
                d_amt = (tier == "boss" || act_num >= 3) ? 2 : 1
                act_arr = act_arr (act_n > 0 ? ", " : "") "{\"type\": \"apply_status\", \"target\": \"player\", \"status\": \"" d_st "\", \"amount\": " d_amt "}"
                act_n++; has_debuff = 1
            }
            if ((index(raw_intent, "Buff") > 0 || index(raw_intent, "Summon") > 0) && !has_buff) {
                b_amt = (tier == "boss") ? 3 : (act_num >= 2 ? 2 : 1)
                act_arr = act_arr (act_n > 0 ? ", " : "") "{\"type\": \"apply_status\", \"target\": \"self\", \"status\": \"strength\", \"amount\": " b_amt "}"
                act_n++; has_buff = 1
            }
            if (act_n == 0 && raw_intent != "Sleep" && raw_intent != "Stun") {
                # 特殊/未知招式：给轻量格挡+力量，避免发呆无交互
                fb_blk = 4 + act_num * 2
                act_arr = "{\"type\": \"block\", \"amount\": " fb_blk "}, {\"type\": \"apply_status\", \"target\": \"self\", \"status\": \"strength\", \"amount\": 1}"
                has_blk = 1; has_buff = 1
            }

            itype = map_intent_type(raw_intent, has_dmg, has_blk, has_heal, has_debuff, has_buff)
            mv_out_n++
            mv_ids[mv_out_n] = mvid
            mv_entry = "        {\"id\": \"" jesc(mvid) "\", \"name\": \"" jesc(mvname) "\", \"intent_type\": \"" itype "\", \"actions\": [" act_arr "]}"
            moves_json = (moves_json == "" ? mv_entry : moves_json ",\n" mv_entry)
        }

        if (mv_out_n == 0) continue

        # 构造 pattern_opening 与 pattern_loop
        pat_blk = extract_block(o, "attack_pattern", "{", "}")
        init_mv = tolower(get_str(pat_blk, "initial_move"))
        pat_desc = get_str(pat_blk, "description")
        if (pat_desc == "") pat_desc = "原版行动循环"

        # 将 initial_move 放到循环首位，其余招式顺次排开，保证全部招式均有机会展示
        loop_json = ""
        delete used_mv
        first_l = 1
        if (init_mv != "") {
            for (j = 1; j <= mv_out_n; j++) {
                if (mv_ids[j] == init_mv) {
                    loop_json = "\"" jesc(init_mv) "\""
                    used_mv[init_mv] = 1
                    first_l = 0
                    break
                }
            }
        }
        for (j = 1; j <= mv_out_n; j++) {
            if (!(mv_ids[j] in used_mv)) {
                loop_json = loop_json (first_l ? "" : ", ") "\"" jesc(mv_ids[j]) "\""
                used_mv[mv_ids[j]] = 1
                first_l = 0
            }
        }

        out_mon_cnt++
        m_json[out_mon_cnt] = \
            "    {\n" \
            "      \"id\": \"" jesc(mid) "\",\n" \
            "      \"name\": \"" jesc(mname) "\",\n" \
            "      \"tier\": \"" tier "\",\n" \
            "      \"act\": \"" act_id "\",\n" \
            "      \"max_hp\": " hp ",\n" \
            "      \"strict_cycle\": true,\n" \
            "      \"portrait_path\": \"res://assets/art/monsters/" jesc(mid) ".svg\",\n" \
            "      \"description\": \"" jesc("《杀戮尖塔 2》" mname "（" pat_desc "）") "\",\n" \
            "      \"innate_statuses\": " innate_json ",\n" \
            "      \"moves\": [\n" moves_json "\n      ],\n" \
            "      \"pattern_opening\": [],\n" \
            "      \"pattern_loop\": [" loop_json "]\n" \
            "    }"

        tsv_lines[out_mon_cnt] = mid "\t" mname "\t" tier "\t" act_id "\t" hp
    }

    # 写出完整 JSON
    print "{" > OUT_JSON
    print "  \"schema_version\": \"3.0\"," >> OUT_JSON
    print "  \"acts\": [" >> OUT_JSON
    print "    {\"id\": \"overgrowth\", \"act_num\": 1, \"name\": \"第 1 幕 · 密林废墟\", \"en_name\": \"Act 1 - Overgrowth\", \"theme_color\": \"#2ecc71\", \"desc\": \"蔓生藤蔓与寄生真菌笼罩的古老林冠（23 场原版遭遇 · 3 大守关 Boss）\"}," >> OUT_JSON
    print "    {\"id\": \"underdocks\", \"act_num\": 1, \"name\": \"第 1 幕 · 暗港水湾\", \"en_name\": \"Act 1 - Underdocks\", \"theme_color\": \"#38bdf8\", \"desc\": \"幽潮雾气与沉船水怪蛰伏的深水旧港（20 场原版遭遇 · 3 大守关 Boss）\"}," >> OUT_JSON
    print "    {\"id\": \"hive\", \"act_num\": 2, \"name\": \"第 2 幕 · 虫巢蜂窝\", \"en_name\": \"Act 2 - Hive\", \"theme_color\": \"#f59e0b\", \"desc\": \"甲壳嗡鸣与酸液巢穴交织的巨型母巢（20 场原版遭遇 · 3 大守关 Boss）\"}," >> OUT_JSON
    print "    {\"id\": \"glory\", \"act_num\": 3, \"name\": \"第 3 幕 · 荣耀之殿\", \"en_name\": \"Act 3 - Glory\", \"theme_color\": \"#e879f9\", \"desc\": \"圣殿骑士、发条构装体与实验终焉之塔（18 场原版遭遇 · 3 大终极 Boss）\"}" >> OUT_JSON
    print "  ]," >> OUT_JSON
    print "  \"act_encounters\": [" >> OUT_JSON
    for (i = 1; i <= out_enc_cnt; i++) {
        n_m = split(e_list[i], em, ",")
        marr = ""
        for (j = 1; j <= n_m; j++) {
            marr = (j == 1 ? "\"" em[j] "\"" : marr ", \"" em[j] "\"")
        }
        comma = (i < out_enc_cnt) ? "," : ""
        wk_str = (e_weak[i] == 1) ? "true" : "false"
        printf "    {\"id\": \"%s\", \"act\": \"%s\", \"act_num\": %d, \"tier\": \"%s\", \"is_weak\": %s, \"title\": \"%s\", \"enemy_ids\": [%s]}%s\n", \
            jesc(e_id[i]), e_act[i], e_act_num[i], e_tier[i], wk_str, jesc(e_title[i]), marr, comma >> OUT_JSON
    }
    print "  ]," >> OUT_JSON
    print "  \"enemies\": [" >> OUT_JSON
    for (i = 1; i <= out_mon_cnt; i++) {
        comma = (i < out_mon_cnt) ? "," : ""
        print m_json[i] comma >> OUT_JSON
    }
    print "  ]" >> OUT_JSON
    print "}" >> OUT_JSON
    close(OUT_JSON)

    # 写出 TSV 清单供 SVG 生成器使用
    printf "" > OUT_TSV
    for (i = 1; i <= out_mon_cnt; i++) {
        print tsv_lines[i] >> OUT_TSV
    }
    close(OUT_TSV)

    printf "SUCCESS: Generated %d act encounters and %d new STS2 monsters -> %s\n", out_enc_cnt, out_mon_cnt, OUT_JSON
}
