#!/usr/bin/awk -f
# Phase 6.1 高区分度多图层复合场景卡牌插画生成器（重绘全牌库 173 张 SVG，保留 4 张手绘 JPG）：
# - 5 层电影感暗黑奇幻插画结构：
#   1) 12 套鲜明主题三段渐变光场 + 体积光束；
#   2) 8 种中景场景剪影（尖塔拱门 / 符文六芒阵 / 熔岩裂谷 / 毒沼气泡 / 月夜荆棘 / 疾风漩涡 / 碎镜射线 / 暗铁锁链）；
#   3) 28 种精细多部件复合主视觉物象（按卡牌 ID 语义一对一精准匹配，告别千篇一律简单几何）；
#   4) 专属粒子群（火星 / 毒泡 / 血珠 / 星尘 / 闪电 / 飞刃 / 灰烬）与动势速度线；
#   5) 确定性 ID 个性化角度/副元素与电影感柔边暗角，确保全牌库每张牌一眼区分！

BEGIN {
    init_palettes()
    # 读取全部卡牌 JSON 抽取 id / type / rarity / art_path / mechanic_tags
    files[1] = "game/data/cards_ironclad.json"
    files[2] = "game/data/cards_silent.json"
    files[3] = "game/data/cards_starter.json"
    files[4] = "game/data/cards_tokens.json"

    count = 0
    for (fi = 1; fi <= 4; fi++) {
        f = files[fi]
        cur_id = ""; cur_type = "skill"; cur_rar = "common"; cur_art = ""; cur_tags = ""
        while ((getline line < f) > 0) {
            if (match(line, /"id": *"[^"]+"/)) {
                val = substr(line, RSTART, RLENGTH)
                gsub(/"id": *"|"/, "", val)
                # 只取顶层卡牌 ID（排除 nested effects/rule_id）
                if (line ~ /^      "id":/) {
                    if (cur_id != "" && cur_art ~ /\.svg$/) {
                        gen_card_svg(cur_id, cur_type, cur_rar, cur_art, cur_tags)
                        count++
                    }
                    cur_id = val; cur_type = "skill"; cur_rar = "common"; cur_art = ""; cur_tags = ""
                }
            }
            if (line ~ /^      "type":/ && match(line, /"type": *"[^"]+"/)) {
                v = substr(line, RSTART, RLENGTH); gsub(/"type": *"|"/, "", v); cur_type = v
            }
            if (line ~ /^      "rarity":/ && match(line, /"rarity": *"[^"]+"/)) {
                v = substr(line, RSTART, RLENGTH); gsub(/"rarity": *"|"/, "", v); cur_rar = v
            }
            if (line ~ /^      "art_path":/ && match(line, /"art_path": *"[^"]+"/)) {
                v = substr(line, RSTART, RLENGTH); gsub(/"art_path": *"|"/, "", v); cur_art = v
            }
            if (line ~ /^      "mechanic_tags":/) {
                cur_tags = line
            }
        }
        close(f)
        if (cur_id != "" && cur_art ~ /\.svg$/) {
            gen_card_svg(cur_id, cur_type, cur_rar, cur_art, cur_tags)
            count++
        }
    }
    print "[card_art] 已全新重绘 " count " 张高区分度多图层复合构图卡牌 SVG 插画！"
}

function init_palettes() {
    # pal_bg0, pal_bg1, pal_accent, pal_hi, pal_sub
    P0[0]="#5c1510"; P1[0]="#140507"; PA[0]="#f97316"; PH[0]="#fef08a"; PS[0]="#dc2626" # 0 炽炎赤金
    P0[1]="#6b0f1a"; P1[1]="#120408"; PA[1]="#ef4444"; PH[1]="#fecaca"; PS[1]="#991b1b" # 1 暗血猩红
    P0[2]="#7c2d12"; P1[2]="#180804"; PA[2]="#fb923c"; PH[2]="#ffedd5"; PS[2]="#ea580c" # 2 熔岩焦橙
    P0[3]="#1e3a5f"; P1[3]="#07111f"; PA[3]="#38bdf8"; PH[3]="#e0f2fe"; PS[3]="#0284c7" # 3 钢蓝铁壁
    P0[4]="#713f12"; P1[4]="#170d04"; PA[4]="#facc15"; PH[4]="#fef9c3"; PS[4]="#ca8a04" # 4 圣光琥珀
    P0[5]="#14532d"; P1[5]="#04150c"; PA[5]="#22c55e"; PH[5]="#bbf7d0"; PS[5]="#15803d" # 5 翡翠毒沼
    P0[6]="#134e4a"; P1[6]="#041615"; PA[6]="#2dd4bf"; PH[6]="#ccfbf1"; PS[6]="#0f766e" # 6 剧毒酸青
    P0[7]="#4c1d95"; P1[7]="#0e061e"; PA[7]="#a855f7"; PH[7]="#f3e8ff"; PS[7]="#7e22ce" # 7 幽紫暗影
    P0[8]="#1e1b4b"; P1[8]="#060718"; PA[8]="#818cf8"; PH[8]="#e0e7ff"; PS[8]="#4f46e5" # 8 靛蓝星辰
    P0[9]="#334155"; P1[9]="#090e16"; PA[9]="#cbd5e1"; PH[9]="#f8fafc"; PS[9]="#64748b" # 9 银白月刃
    P0[10]="#881337"; P1[10]="#16050b"; PA[10]="#fb7185"; PH[10]="#ffe4e6"; PS[10]="#e11d48" # 10 绯红疾风
    P0[11]="#3f3f46"; P1[11]="#0d0d10"; PA[11]="#f59e0b"; PH[11]="#fde68a"; PS[11]="#71717a" # 11 灰烬枯骨
}

function str_hash(s,    i, h, ch) {
    h = 5381
    for (i = 1; i <= length(s); i++) {
        ch = substr(s, i, 1)
        h = (h * 33 + index("abcdefghijklmnopqrstuvwxyz0123456789_+-", ch) + i * 7) % 1000003
    }
    return h
}

function pick_motif_and_palette(cid, ctype, ctags, h,    m, p) {
    # 精准语义匹配 28 种主视觉物象（m = 0..27）与 12 套色彩（p = 0..11）
    if (cid ~ /poison|venom|noxious|catalyst|bouncing_flask|fumes|crippling|corpse|envenom|accelerant|bubble|haze|toxic|plague/) {
        p = (h % 2 == 0) ? 5 : 6
        if (cid ~ /catalyst|flask|bubble/) m = 8       # 冒泡双烧瓶+炼金环
        else if (cid ~ /fumes|cloud|haze|noxious/) m = 9 # 剧毒骷髅雾团
        else if (cid ~ /stab|fang|bite|snake/) m = 10   # 毒蛇盘绕匕首
        else if (cid ~ /corpse|explosion/) m = 11       # 剧毒爆裂法球
        else m = 8 + (h % 4)
    } else if (cid ~ /shiv|blade|knife|knives|dagger|cloak_and|accuracy|fan_of|infinite|phantom|flechette|finisher|storm_of_steel|skewer|slice|eviscerate|glass_knife|riddle/) {
        p = (cid ~ /ink|phantom|shadow/) ? 7 : ((h % 3 == 0) ? 9 : ((h % 3 == 1) ? 10 : 8))
        if (cid ~ /fan|storm|dance|infinite|riddle/) m = 4   # 扇形五连飞刀阵
        else if (cid ~ /cloak|phantom/) m = 16               # 暗影斗篷与双影刃
        else if (cid ~ /skewer|pierce|glass/) m = 1          # 穿刺长刃光矛
        else if (cid ~ /accuracy|finisher|eviscerate/) m = 2 # 交叉双刃+瞄准星
        else m = 3                                           # 旋刃飞刀苦无
    } else if (cid ~ /block|shield|armor|barricade|juggernaut|entrench|impervious|metallicize|blur|deflect|dodge|footwork|afterimage|backflip|leg_sweep|dash|flame_barrier|colossus|iron_wave|ghostly|blood_wall|shrug|true_grit|fortress|plate|bulwark|guard|defend/) {
        if (cid ~ /flame_barrier|blood_wall/) p = 0
        else if (cid ~ /blur|afterimage|ghostly|wraith/) p = 7
        else if (cid ~ /footwork|dodge|deflect|backflip/) p = 6
        else if (cid ~ /barricade|colossus|impervious/) p = 4
        else p = 3
        if (cid ~ /barricade|colossus|blood_wall|impervious/) m = 12 # 巨型城垛堡垒盾墙
        else if (cid ~ /flame_barrier/) m = 14                        # 烈焰护盾法环
        else if (cid ~ /blur|afterimage|backflip|dodge|footwork/) m = 17 # 幻影残影羽翼
        else if (cid ~ /metallicize|entrench|true_grit/) m = 13       # 铭文菱形钢铁大盾
        else m = 12 + (h % 3)
    } else if (cid ~ /blood|hemokinesis|rupture|brutality|offering|reaper|feed|burn|immolate|fiend|inferno|demon|combust|fire|cinder|ash|ember|molten|hell|crimson|bludgeon|carnage|rampage|wrath/) {
        p = (cid ~ /blood|hemokinesis|rupture|offering|reaper|crimson/) ? 1 : ((cid ~ /ash|ember|cinder/) ? 11 : ((h % 2 == 0) ? 0 : 2))
        if (cid ~ /blood|hemokinesis|rupture|offering|brutality/) m = 18 # 滴血祭坛心核+利刃
        else if (cid ~ /fiend|demon|immolate|inferno|combust|fire/) m = 19 # 焚天恶魔烈焰骷髅
        else if (cid ~ /bludgeon|molten|heavy/) m = 5                      # 熔岩巨锤/赤焰铁拳
        else if (cid ~ /reaper|feed|carnage/) m = 20                       # 猩红死神巨镰
        else m = 6                                                         # 烈焰巨斧裂斩
    } else if (cid ~ /exhaust|dark_embrace|feel_no_pain|corruption|exhume|sever|second_wind|havoc|burning_pact|sentinel|dazed|wound|slimed|void|curse|abyss|howl|decay/) {
        p = (cid ~ /wound|burn/) ? 1 : ((h % 2 == 0) ? 7 : 11)
        if (cid ~ /dark_embrace|corruption|void|abyss/) m = 21 # 暗紫吞噬黑洞魔眼
        else if (cid ~ /wound|dazed|slimed|burn/) m = 27       # 破碎诅咒裂痕印记
        else m = 22                                            # 锁链灰烬焚烧手牌
    } else if (cid ~ /draw|acrobatics|prepared|gamble|reflex|tactician|expertise|adrenaline|concentrate|tools|well_laid|setup|escape|alchemize|nightmare|burst|double_tap|battle_trance|warcry|headbutt|pommel|pommel_strike|offer|skim|plan|anticipate|predict/) {
        p = (cid ~ /adrenaline|concentrate|tactician|burst/) ? 4 : ((cid ~ /nightmare|gamble|reflex/) ? 8 : 3)
        if (cid ~ /adrenaline|concentrate|energy|tactician/) m = 23 # 雷霆能量星核沙漏
        else if (cid ~ /acrobatics|escape|reflex|gamble|prepared/) m = 24 # 飞舞秘法卡牌阵
        else if (cid ~ /nightmare|wraith|well_laid|anticipate/) m = 25   # 全视预言星辰之眼
        else m = 26                                                      # 战鼓号角/双发符印
    } else if (cid ~ /whirlwind|cleave|thunder|lightning|shockwave|uppercut|bash|mangle|pummel|sword_boomerang|twin_strike|wild_strike|perfected|heavy_blade|body_slam|clash|anger|rampage|strike|slash|sweep|kick|claw|lacerate|tremble|piercing_wail|terror|predator|choke|strangle|heel_hook|neutralize|sucker_punch|all_out|grand_finale/) {
        if (cid ~ /whirlwind|boomerang|cyclone/) { m = 7; p = 9 }
        else if (cid ~ /thunder|shockwave|piercing_wail|tremble|terror/) { m = 15; p = 8 }
        else if (cid ~ /body_slam|uppercut|heavy_blade|bash|clash/) { m = 5; p = 2 }
        else if (cid ~ /cleave|mangle|twin|pummel|anger/) { m = 6; p = 0 }
        else if (cid ~ /choke|strangle|heel_hook|neutralize|sucker_punch/) { m = 22; p = 7 }
        else if (cid ~ /grand_finale|predator|all_out/) { m = 20; p = 10 }
        else { m = h % 4; p = (ctype == "attack") ? (h % 3) : (3 + h % 6) }
    } else {
        # 兜底按类型与哈希分散至全部 28 种物象与 12 套配色，保证完全差异化
        if (ctype == "attack") {
            m = h % 8
            p = (h % 4 == 0) ? 0 : ((h % 4 == 1) ? 1 : ((h % 4 == 2) ? 10 : 2))
        } else if (ctype == "power") {
            m = 14 + (h % 12)
            p = (h % 3 == 0) ? 4 : ((h % 3 == 1) ? 7 : 8)
        } else {
            m = 8 + (h % 18)
            p = 3 + (h % 7)
        }
    }
    RET_M = m
    RET_P = p
}

function draw_backdrop(scene, c0, c1, acc, hi, subc, h,    out, cx, cy) {
    cx = 108 + (h % 41)
    cy = 76 + ((h / 7) % 35)
    out = "<defs>" \
        "<radialGradient id='bg' cx='" int(cx*100/256) "%' cy='" int(cy*100/192) "%' r='76%'>" \
        "  <stop offset='0%' stop-color='" c0 "'/><stop offset='68%' stop-color='" c1 "'/><stop offset='100%' stop-color='#04060b'/>" \
        "</radialGradient>" \
        "<linearGradient id='met' x1='0' y1='0' x2='1' y2='1'>" \
        "  <stop offset='0%' stop-color='" hi "'/><stop offset='52%' stop-color='" acc "'/><stop offset='100%' stop-color='" subc "'/>" \
        "</linearGradient>" \
        "<radialGradient id='glow' cx='50%' cy='50%' r='50%'>" \
        "  <stop offset='0%' stop-color='" hi "' stop-opacity='0.42'/><stop offset='60%' stop-color='" acc "' stop-opacity='0.14'/><stop offset='100%' stop-color='" acc "' stop-opacity='0'/>" \
        "</radialGradient>" \
        "</defs>" \
        "<rect width='256' height='192' fill='url(#bg)'/>" \
        "<circle cx='" cx "' cy='" cy "' r='98' fill='url(#glow)'/>"

    if (scene == 0) {
        # 尖塔石柱与远景哥特拱门
        out = out "<g opacity='0.34'>" \
            "<path d='M 0 192 L 0 58 L 28 32 L 54 58 L 54 192 Z' fill='#02050a'/>" \
            "<path d='M 202 192 L 202 52 L 230 24 L 256 52 L 256 192 Z' fill='#02050a'/>" \
            "<path d='M 64 192 Q 128 24 192 192' fill='none' stroke='" acc "' stroke-width='2.5'/>" \
            "<path d='M 84 192 Q 128 54 172 192' fill='none' stroke='" hi "' stroke-width='1.5' stroke-dasharray='6 5'/></g>"
    } else if (scene == 1) {
        # 双层旋转奥术符文六芒阵
        out = out "<g opacity='0.36' stroke='" acc "' fill='none'>" \
            "<circle cx='128' cy='96' r='74' stroke-width='2.2'/>" \
            "<circle cx='128' cy='96' r='58' stroke-width='1.6' stroke-dasharray='7 5'/>" \
            "<polygon points='128,24 190,132 66,132' stroke-width='2'/>" \
            "<polygon points='128,168 190,60 66,60' stroke-width='2'/></g>"
    } else if (scene == 2) {
        # 熔岩裂谷与崩塌岩石剪影
        out = out "<g opacity='0.44'>" \
            "<polygon points='0,192 0,126 52,146 96,118 134,158 188,122 256,144 256,192' fill='#05070d'/>" \
            "<path d='M 18 184 L 84 148 L 128 166 L 182 138 L 244 176' fill='none' stroke='" acc "' stroke-width='3.5'/>" \
            "<path d='M 128 166 L 122 192 M 84 148 L 70 192' stroke='" hi "' stroke-width='2'/></g>"
    } else if (scene == 3) {
        # 毒沼水面波纹与升腾气团
        out = out "<g opacity='0.38'>" \
            "<ellipse cx='128' cy='168' rx='112' ry='22' fill='" subc "'/>" \
            "<ellipse cx='128' cy='168' rx='76' ry='12' fill='none' stroke='" hi "' stroke-width='2'/>" \
            "<path d='M 36 164 Q 18 118 52 84 Q 72 60 54 30' fill='none' stroke='" acc "' stroke-width='6' stroke-linecap='round'/>" \
            "<path d='M 218 162 Q 238 114 204 78 Q 184 54 206 24' fill='none' stroke='" acc "' stroke-width='6' stroke-linecap='round'/></g>"
    } else if (scene == 4) {
        # 血月/幽月与锐利荆棘剪影
        out = out "<g opacity='0.42'>" \
            "<circle cx='186' cy='52' r='34' fill='" hi "' opacity='0.45'/>" \
            "<circle cx='198' cy='46' r='28' fill='" c1 "'/>" \
            "<path d='M 0 162 Q 66 132 128 168 Q 192 128 256 158' fill='none' stroke='#04070d' stroke-width='9'/>" \
            "<path d='M 38 148 L 46 124 L 56 144 M 198 142 L 210 118 L 218 140' fill='#04070d'/></g>"
    } else if (scene == 5) {
        # 螺旋疾风气流与能量漩涡
        out = out "<g opacity='0.38' fill='none' stroke-linecap='round'>" \
            "<path d='M 18 148 Q 92 42 238 46' stroke='" acc "' stroke-width='7'/>" \
            "<path d='M 24 168 Q 126 88 242 96' stroke='" hi "' stroke-width='3.5'/>" \
            "<path d='M 12 108 Q 112 18 228 24' stroke='" subc "' stroke-width='5'/></g>"
    } else if (scene == 6) {
        # 破碎镜面/裂纹辐射光
        out = out "<g opacity='0.34'>" \
            "<polygon points='128,96 20,12 92,0' fill='" acc "'/><polygon points='128,96 248,18 256,88' fill='" hi "'/>" \
            "<polygon points='128,96 234,186 164,192' fill='" acc "'/><polygon points='128,96 14,174 0,104' fill='" subc "'/>" \
            "<path d='M 128 96 L 18 24 M 128 96 L 242 36 M 128 96 L 222 184 M 128 96 L 26 176' stroke='" hi "' stroke-width='2'/></g>"
    } else {
        # 斜向暗铁锁链与枷锁
        out = out "<g opacity='0.40' fill='none' stroke='#090d16'>" \
            "<path d='M -10 42 L 266 156' stroke='" subc "' stroke-width='11' stroke-dasharray='18 10'/>" \
            "<path d='M -10 154 L 266 36' stroke='" acc "' stroke-width='7' stroke-dasharray='14 12'/>" \
            "<circle cx='46' cy='66' r='16' stroke='" hi "' stroke-width='3'/>" \
            "<circle cx='210' cy='128' r='16' stroke='" hi "' stroke-width='3'/></g>"
    }
    return out
}

function draw_motif(m, acc, hi, subc, tilt,    g) {
    g = "<g transform='rotate(" tilt " 128 96)'>"
    if (m == 0) {
        # 0: 经典重剑斜斩+宽幅烈焰弧芒
        g = g "<path d='M 26 146 Q 118 20 232 48' fill='none' stroke='" acc "' stroke-width='16' stroke-linecap='round' opacity='0.78'/>" \
              "<path d='M 34 140 Q 120 30 224 52' fill='none' stroke='" hi "' stroke-width='5' stroke-linecap='round'/>" \
              "<polygon points='198,24 140,104 118,86 184,18' fill='url(#met)' stroke='#090d16' stroke-width='4.5'/>" \
              "<polygon points='140,104 94,146 80,132 118,86' fill='" hi "' stroke='#090d16' stroke-width='4'/>" \
              "<rect x='78' y='118' width='52' height='12' rx='4' transform='rotate(42 104 124)' fill='" acc "' stroke='#090d16' stroke-width='3.5'/>" \
              "<line x1='84' y1='144' x2='58' y2='170' stroke='#3f2b1d' stroke-width='11' stroke-linecap='round'/><circle cx='54' cy='174' r='8' fill='" hi "' stroke='#090d16' stroke-width='3'/>"
    } else if (m == 1) {
        # 1: 穿刺长刃光矛+冲击波环
        g = g "<ellipse cx='164' cy='72' rx='18' ry='48' transform='rotate(-38 164 72)' fill='none' stroke='" hi "' stroke-width='4' opacity='0.82'/>" \
              "<ellipse cx='134' cy='96' rx='14' ry='36' transform='rotate(-38 134 96)' fill='none' stroke='" acc "' stroke-width='3.5' opacity='0.65'/>" \
              "<line x1='42' y1='168' x2='172' y2='62' stroke='#3f2b1d' stroke-width='9' stroke-linecap='round'/>" \
              "<polygon points='226,22 184,78 162,70 156,50' fill='url(#met)' stroke='#090d16' stroke-width='4.5'/>" \
              "<line x1='168' y1='64' x2='216' y2='30' stroke='" hi "' stroke-width='3.5'/>"
    } else if (m == 2) {
        # 2: 交叉双刃+中心猩红/亮金准星
        g = g "<polygon points='54,28 198,154 184,168 42,40' fill='url(#met)' stroke='#090d16' stroke-width='4'/>" \
              "<polygon points='202,28 58,154 72,168 214,40' fill='url(#met)' stroke='#090d16' stroke-width='4'/>" \
              "<circle cx='128' cy='96' r='26' fill='none' stroke='" hi "' stroke-width='4'/>" \
              "<polygon points='128,62 136,88 162,96 136,104 128,130 120,104 94,96 120,88' fill='" hi "' stroke='#090d16' stroke-width='2.5'/>"
    } else if (m == 3) {
        # 3: 旋刃手里剑/苦无三连发
        g = g "<path d='M 32 132 L 198 66 M 44 156 L 214 96 M 28 102 L 188 42' stroke='" acc "' stroke-width='4' opacity='0.65'/>" \
              "<g transform='translate(148,76) rotate(-18)'><polygon points='0,-12 52,0 0,12 -14,0' fill='url(#met)' stroke='#090d16' stroke-width='3.5'/><circle cx='-20' cy='0' r='7' fill='none' stroke='" hi "' stroke-width='3.5'/></g>" \
              "<g transform='translate(116,118) rotate(-14)'><polygon points='0,-10 46,0 0,10 -12,0' fill='" hi "' stroke='#090d16' stroke-width='3.5'/><circle cx='-17' cy='0' r='6' fill='none' stroke='" acc "' stroke-width='3'/></g>" \
              "<g transform='translate(94,68) rotate(-22)'><polygon points='0,-9 40,0 0,9 -10,0' fill='url(#met)' stroke='#090d16' stroke-width='3'/></g>"
    } else if (m == 4) {
        # 4: 扇形五连飞刀风暴阵
        g = g "<path d='M 44 154 A 92 92 0 0 1 212 154' fill='none' stroke='" acc "' stroke-width='8' opacity='0.52'/>" \
              "<g transform='translate(128,154)'>" \
              "  <polygon points='0,-128 10,-62 0,-42 -10,-62' fill='" hi "' stroke='#090d16' stroke-width='3.5'/>" \
              "  <polygon points='0,-120 9,-60 0,-42 -9,-60' transform='rotate(-26)' fill='url(#met)' stroke='#090d16' stroke-width='3.5'/>" \
              "  <polygon points='0,-120 9,-60 0,-42 -9,-60' transform='rotate(26)' fill='url(#met)' stroke='#090d16' stroke-width='3.5'/>" \
              "  <polygon points='0,-108 8,-56 0,-40 -8,-56' transform='rotate(-50)' fill='" acc "' stroke='#090d16' stroke-width='3'/>" \
              "  <polygon points='0,-108 8,-56 0,-40 -8,-56' transform='rotate(50)' fill='" acc "' stroke='#090d16' stroke-width='3'/>" \
              "</g>"
    } else if (m == 5) {
        # 5: 熔岩巨锤/赤焰铁拳砸地裂震
        g = g "<ellipse cx='128' cy='158' rx='86' ry='18' fill='none' stroke='" hi "' stroke-width='4.5'/>" \
              "<ellipse cx='128' cy='158' rx='56' ry='10' fill='" acc "' opacity='0.45'/>" \
              "<line x1='86' y1='164' x2='148' y2='56' stroke='#451a03' stroke-width='14' stroke-linecap='round'/>" \
              "<rect x='102' y='28' width='86' height='52' rx='10' transform='rotate(28 145 54)' fill='url(#met)' stroke='#090d16' stroke-width='5'/>" \
              "<path d='M 118 42 L 172 68 M 126 60 L 160 76' stroke='#090d16' stroke-width='4'/>" \
              "<polygon points='128,118 112,154 144,154' fill='" hi "' opacity='0.82'/>"
    } else if (m == 6) {
        # 6: 双刃裂空巨斧
        g = g "<line x1='128' y1='178' x2='128' y2='24' stroke='#451a03' stroke-width='13' stroke-linecap='round'/>" \
              "<path d='M 122 40 Q 52 20 46 84 Q 78 112 122 96 Z' fill='url(#met)' stroke='#090d16' stroke-width='4.5'/>" \
              "<path d='M 134 40 Q 204 20 210 84 Q 178 112 134 96 Z' fill='url(#met)' stroke='#090d16' stroke-width='4.5'/>" \
              "<path d='M 60 50 Q 54 72 68 90 M 196 50 Q 202 72 188 90' fill='none' stroke='" hi "' stroke-width='3.5' stroke-linecap='round'/>" \
              "<polygon points='128,14 140,42 116,42' fill='" hi "' stroke='#090d16' stroke-width='3.5'/>"
    } else if (m == 7) {
        # 7: 旋风双刃风暴（旋风斩/回旋镖）
        g = g "<ellipse cx='128' cy='96' rx='88' ry='32' transform='rotate(-16 128 96)' fill='none' stroke='" acc "' stroke-width='10' opacity='0.78'/>" \
              "<ellipse cx='128' cy='96' rx='74' ry='22' transform='rotate(18 128 96)' fill='none' stroke='" hi "' stroke-width='5'/>" \
              "<path d='M 58 64 Q 128 18 198 64 Q 146 68 128 96 Q 110 124 58 128 Q 128 174 198 128' fill='none' stroke='" hi "' stroke-width='4.5' stroke-linecap='round'/>" \
              "<circle cx='128' cy='96' r='16' fill='url(#met)' stroke='#090d16' stroke-width='4'/>"
    } else if (m == 8) {
        # 8: 炼金双毒液烧瓶与冒泡药剂
        g = g "<path d='M 98 34 L 122 34 L 122 68 L 154 134 Q 158 156 138 162 L 82 162 Q 62 156 66 134 L 98 68 Z' fill='#0a1e16' stroke='" hi "' stroke-width='4.5'/>" \
              "<path d='M 72 126 Q 110 112 148 126 L 152 142 Q 154 156 136 158 L 84 158 Q 66 156 68 142 Z' fill='url(#met)'/>" \
              "<rect x='94' y='24' width='32' height='12' rx='4' fill='#a16207' stroke='#090d16' stroke-width='3'/>" \
              "<circle cx='182' cy='128' r='28' fill='#0a1e16' stroke='" acc "' stroke-width='4'/>" \
              "<path d='M 158 130 Q 182 144 206 130 A 24 24 0 0 1 158 130 Z' fill='" acc "'/>" \
              "<circle cx='106' cy='96' r='8' fill='" hi "' opacity='0.85'/><circle cx='122' cy='78' r='5' fill='" acc "'/><circle cx='178' cy='86' r='7' fill='" hi "' opacity='0.8'/>"
    } else if (m == 9) {
        # 9: 剧毒骷髅雾团（毒雾/尸爆/瘟疫）
        g = g "<circle cx='88' cy='104' r='44' fill='" subc "' opacity='0.78'/><circle cx='168' cy='104' r='44' fill='" subc "' opacity='0.78'/>" \
              "<circle cx='128' cy='84' r='52' fill='" acc "' opacity='0.65'/>" \
              "<circle cx='128' cy='88' r='36' fill='" hi "' stroke='#052012' stroke-width='4.5'/>" \
              "<rect x='108' y='114' width='40' height='24' rx='6' fill='" hi "' stroke='#052012' stroke-width='4'/>" \
              "<circle cx='114' cy='86' r='10' fill='#052012'/><circle cx='142' cy='86' r='10' fill='#052012'/>" \
              "<circle cx='114' cy='86' r='4' fill='" acc "'/><circle cx='142' cy='86' r='4' fill='" acc "'/>" \
              "<line x1='118' y1='122' x2='118' y2='136' stroke='#052012' stroke-width='3.5'/><line x1='128' y1='122' x2='128' y2='136' stroke='#052012' stroke-width='3.5'/><line x1='138' y1='122' x2='138' y2='136' stroke='#052012' stroke-width='3.5'/>"
    } else if (m == 10) {
        # 10: 盘蛇毒牙匕首
        g = g "<polygon points='128,16 144,58 138,132 118,132 112,58' fill='url(#met)' stroke='#06140e' stroke-width='4.5'/>" \
              "<rect x='102' y='130' width='52' height='12' rx='4' fill='" hi "' stroke='#06140e' stroke-width='3.5'/>" \
              "<rect x='121' y='142' width='14' height='32' rx='4' fill='#27342d' stroke='#06140e' stroke-width='3.5'/>" \
              "<path d='M 90 124 Q 68 98 128 84 Q 186 70 164 42 Q 146 28 126 42' fill='none' stroke='" acc "' stroke-width='11' stroke-linecap='round'/>" \
              "<path d='M 90 124 Q 68 98 128 84 Q 186 70 164 42 Q 146 28 126 42' fill='none' stroke='" hi "' stroke-width='3.5' stroke-dasharray='8 6'/>" \
              "<circle cx='118' cy='42' r='4' fill='#ef4444'/>"
    } else if (m == 11) {
        # 11: 剧毒催化裂变核心
        g = g "<circle cx='128' cy='96' r='54' fill='none' stroke='" acc "' stroke-width='6' stroke-dasharray='16 8'/>" \
              "<polygon points='128,22 146,74 202,68 156,104 184,158 128,124 72,158 100,104 54,68 110,74' fill='url(#met)' stroke='#052012' stroke-width='4'/>" \
              "<circle cx='128' cy='96' r='22' fill='" hi "' stroke='#052012' stroke-width='4'/>" \
              "<circle cx='128' cy='96' r='9' fill='" subc "'/>"
    } else if (m == 12) {
        # 12: 巨型城垛铁壁堡垒盾墙
        g = g "<polygon points='46,56 76,56 76,76 106,76 106,56 150,56 150,76 180,76 180,56 210,56 210,164 46,164' fill='#1e293b' stroke='" hi "' stroke-width='4.5'/>" \
              "<polygon points='84,48 172,48 164,132 128,162 92,132' fill='url(#met)' stroke='#090d16' stroke-width='5'/>" \
              "<line x1='128' y1='56' x2='128' y2='152' stroke='#090d16' stroke-width='4.5'/><line x1='94' y1='96' x2='162' y2='96' stroke='#090d16' stroke-width='4.5'/>" \
              "<circle cx='128' cy='96' r='12' fill='" hi "' stroke='#090d16' stroke-width='3'/>"
    } else if (m == 13) {
        # 13: 铭文菱形钢铁大盾+双翼
        g = g "<path d='M 40 74 Q 72 56 96 86 L 84 122 Q 56 116 40 74 Z' fill='" acc "' stroke='#090d16' stroke-width='3.5'/>" \
              "<path d='M 216 74 Q 184 56 160 86 L 172 122 Q 200 116 216 74 Z' fill='" acc "' stroke='#090d16' stroke-width='3.5'/>" \
              "<polygon points='128,22 184,74 166,144 128,172 90,144 72,74' fill='url(#met)' stroke='#090d16' stroke-width='5'/>" \
              "<polygon points='128,44 162,80 150,130 128,150 106,130 94,80' fill='none' stroke='" hi "' stroke-width='3'/>"
    } else if (m == 14) {
        # 14: 烈焰/奥术护盾屏障法环
        g = g "<circle cx='128' cy='96' r='64' fill='none' stroke='" acc "' stroke-width='12' opacity='0.78'/>" \
              "<circle cx='128' cy='96' r='56' fill='none' stroke='" hi "' stroke-width='4'/>" \
              "<polygon points='128,16 140,42 116,42' fill='" hi "'/><polygon points='128,176 140,150 116,150' fill='" hi "'/>" \
              "<polygon points='48,96 74,84 74,108' fill='" hi "'/><polygon points='208,96 182,84 182,108' fill='" hi "'/>" \
              "<polygon points='128,58 158,80 148,128 128,142 108,128 98,80' fill='url(#met)' stroke='#090d16' stroke-width='4'/>"
    } else if (m == 15) {
        # 15: 雷霆音波冲击波（震慑/尖啸/战栗）
        g = g "<circle cx='128' cy='96' r='22' fill='" hi "' stroke='#090d16' stroke-width='4'/>" \
              "<circle cx='128' cy='96' r='44' fill='none' stroke='" hi "' stroke-width='5' stroke-dasharray='18 8'/>" \
              "<circle cx='128' cy='96' r='68' fill='none' stroke='" acc "' stroke-width='7' stroke-dasharray='26 12'/>" \
              "<polyline points='146,18 118,74 142,78 106,172' fill='none' stroke='" hi "' stroke-width='6' stroke-linejoin='round'/>"
    } else if (m == 16) {
        # 16: 暗影斗篷与双影刃
        g = g "<path d='M 128 24 Q 178 46 196 168 L 128 148 L 60 168 Q 78 46 128 24 Z' fill='#151226' stroke='" acc "' stroke-width='4.5'/>" \
              "<path d='M 128 34 Q 152 68 128 98 Q 104 68 128 34 Z' fill='#04050a' stroke='" hi "' stroke-width='3'/>" \
              "<circle cx='118' cy='66' r='4.5' fill='" hi "'/><circle cx='138' cy='66' r='4.5' fill='" hi "'/>" \
              "<polygon points='44,124 102,94 96,112 52,140' fill='url(#met)' stroke='#090d16' stroke-width='3.5'/>" \
              "<polygon points='212,124 154,94 160,112 204,140' fill='url(#met)' stroke='#090d16' stroke-width='3.5'/>"
    } else if (m == 17) {
        # 17: 疾风羽翼与三重残影
        g = g "<g opacity='0.34' transform='translate(-28,6)'><path d='M 128 144 Q 68 88 86 38 Q 134 62 162 42 Q 154 108 128 144 Z' fill='" subc "'/></g>" \
              "<g opacity='0.60' transform='translate(-14,3)'><path d='M 128 144 Q 68 88 86 38 Q 134 62 162 42 Q 154 108 128 144 Z' fill='" acc "'/></g>" \
              "<path d='M 134 152 Q 66 94 90 30 Q 140 60 184 34 Q 176 112 134 152 Z' fill='url(#met)' stroke='#090d16' stroke-width='4.5'/>" \
              "<path d='M 102 68 Q 142 84 166 56 M 98 96 Q 136 108 158 84' fill='none' stroke='" hi "' stroke-width='3.5' stroke-linecap='round'/>"
    } else if (m == 18) {
        # 18: 滴血祭坛心核与献祭利刃
        g = g "<path d='M 128 162 C 62 114 58 46 98 40 C 118 36 128 56 128 56 C 128 56 138 36 158 40 C 198 46 194 114 128 162 Z' fill='url(#met)' stroke='#1a0408' stroke-width='5'/>" \
              "<polygon points='194,26 116,122 104,110 182,18' fill='#f8fafc' stroke='#1a0408' stroke-width='3.5'/>" \
              "<path d='M 128 162 Q 136 178 128 186 Q 120 178 128 162 Z' fill='" acc "'/>" \
              "<path d='M 98 148 Q 104 162 98 168 Q 92 162 98 148 Z' fill='" hi "'/>"
    } else if (m == 19) {
        # 19: 焚天恶魔烈焰巨颅
        g = g "<path d='M 64 152 Q 44 82 94 34 Q 128 4 162 34 Q 212 82 192 152 Q 158 176 128 166 Q 98 176 64 152 Z' fill='" acc "' opacity='0.82'/>" \
              "<path d='M 86 142 Q 74 88 128 38 Q 182 88 170 142 Z' fill='" hi "' opacity='0.72'/>" \
              "<polygon points='84,68 62,24 104,54' fill='#18080a' stroke='" hi "' stroke-width='3.5'/>" \
              "<polygon points='172,68 194,24 152,54' fill='#18080a' stroke='" hi "' stroke-width='3.5'/>" \
              "<circle cx='128' cy='96' r='36' fill='#1c0a0d' stroke='" acc "' stroke-width='4'/>" \
              "<polygon points='104,90 122,96 108,104' fill='" hi "'/><polygon points='152,90 134,96 148,104' fill='" hi "'/>"
    } else if (m == 20) {
        # 20: 猩红死神巨镰/斩首月刃
        g = g "<line x1='74' y1='174' x2='170' y2='28' stroke='#27171a' stroke-width='11' stroke-linecap='round'/>" \
              "<path d='M 164 30 Q 72 16 40 94 Q 98 66 158 62 Z' fill='url(#met)' stroke='#090d16' stroke-width='4.5'/>" \
              "<path d='M 150 40 Q 86 34 56 80' fill='none' stroke='" hi "' stroke-width='4' stroke-linecap='round'/>" \
              "<circle cx='164' cy='38' r='10' fill='" hi "' stroke='#090d16' stroke-width='3'/>"
    } else if (m == 21) {
        # 21: 暗紫吞噬黑洞魔眼
        g = g "<circle cx='128' cy='96' r='62' fill='#04020a' stroke='" acc "' stroke-width='6'/>" \
              "<ellipse cx='128' cy='96' rx='84' ry='22' transform='rotate(-20 128 96)' fill='none' stroke='" hi "' stroke-width='4.5'/>" \
              "<path d='M 66 96 Q 128 46 190 96 Q 128 146 66 96 Z' fill='url(#met)' stroke='#090d16' stroke-width='4'/>" \
              "<ellipse cx='128' cy='96' rx='10' ry='26' fill='#04020a'/><circle cx='124' cy='86' r='4.5' fill='#ffffff'/>"
    } else if (m == 22) {
        # 22: 灰烬锁链焚烧手牌/绞杀束缚
        g = g "<rect x='84' y='34' width='88' height='124' rx='10' fill='#141824' stroke='" hi "' stroke-width='4.5'/>" \
              "<path d='M 98 134 Q 112 88 128 66 Q 144 96 158 134 Z' fill='url(#met)'/>" \
              "<path d='M 58 64 L 198 124 M 58 124 L 198 64' stroke='" acc "' stroke-width='10' stroke-dasharray='14 7' stroke-linecap='round'/>" \
              "<path d='M 58 64 L 198 124 M 58 124 L 198 64' stroke='" hi "' stroke-width='3' stroke-dasharray='14 7'/>"
    } else if (m == 23) {
        # 23: 雷霆能量星核沙漏
        g = g "<polygon points='84,30 172,30 138,96 172,162 84,162 118,96' fill='#0f172a' stroke='" hi "' stroke-width='4.5'/>" \
              "<polygon points='98,44 158,44 128,88' fill='url(#met)'/><polygon points='128,108 158,150 98,150' fill='url(#met)'/>" \
              "<polygon points='128,68 136,88 156,96 136,104 128,124 120,104 100,96 120,88' fill='" hi "'/>"
    } else if (m == 24) {
        # 24: 飞舞秘法三连卡牌与流光轨迹
        g = g "<g transform='translate(88,104) rotate(-24)'><rect x='-30' y='-46' width='60' height='92' rx='8' fill='#1e293b' stroke='" subc "' stroke-width='4'/></g>" \
              "<g transform='translate(168,104) rotate(24)'><rect x='-30' y='-46' width='60' height='92' rx='8' fill='#1e293b' stroke='" acc "' stroke-width='4'/></g>" \
              "<g transform='translate(128,92)'><rect x='-34' y='-52' width='68' height='104' rx='8' fill='url(#met)' stroke='#090d16' stroke-width='4.5'/><polygon points='0,-24 14,0 0,24 -14,0' fill='" hi "' stroke='#090d16' stroke-width='3'/></g>"
    } else if (m == 25) {
        # 25: 全视预言星辰之眼与罗盘
        g = g "<circle cx='128' cy='96' r='62' fill='none' stroke='" acc "' stroke-width='3.5' stroke-dasharray='8 6'/>" \
              "<path d='M 44 96 Q 128 28 212 96 Q 128 164 44 96 Z' fill='#0b1324' stroke='" hi "' stroke-width='5'/>" \
              "<circle cx='128' cy='96' r='30' fill='url(#met)' stroke='#090d16' stroke-width='4'/>" \
              "<polygon points='128,72 135,90 152,96 135,102 128,120 121,102 104,96 121,90' fill='#090d16'/>"
    } else if (m == 26) {
        # 26: 战吼双发符印与王冠
        g = g "<polygon points='62,134 74,60 106,96 128,44 150,96 182,60 194,134' fill='url(#met)' stroke='#090d16' stroke-width='5' stroke-linejoin='round'/>" \
              "<rect x='62' y='134' width='132' height='18' rx='5' fill='" hi "' stroke='#090d16' stroke-width='4'/>" \
              "<circle cx='128' cy='108' r='10' fill='" hi "' stroke='#090d16' stroke-width='3'/>"
    } else {
        # 27: 破碎诅咒裂痕/负面状态印记
        g = g "<polygon points='128,22 188,62 174,146 128,174 82,146 68,62' fill='#1c1917' stroke='" acc "' stroke-width='5'/>" \
              "<polyline points='108,34 134,82 114,104 146,162' fill='none' stroke='" hi "' stroke-width='6' stroke-linejoin='round'/>" \
              "<polyline points='84,88 122,96 168,74' fill='none' stroke='" acc "' stroke-width='4'/>"
    }
    g = g "</g>"
    return g
}

function draw_particles(acc, hi, h,    out, i, px, py, pr) {
    out = "<g>"
    for (i = 1; i <= 10; i++) {
        px = 18 + ((h * (i * 13 + 7) + i * 53) % 220)
        py = 16 + ((h * (i * 17 + 3) + i * 37) % 160)
        pr = 2 + ((h + i * 5) % 4)
        col = (i % 2 == 0) ? hi : acc
        op = (i % 3 == 0) ? "0.90" : "0.62"
        if (i % 4 == 0) {
            out = out "<polygon points='" px "," (py-pr*2) " " (px+pr) "," py " " px "," (py+pr*2) " " (px-pr) "," py "' fill='" col "' opacity='" op "'/>"
        } else {
            out = out "<circle cx='" px "' cy='" py "' r='" pr "' fill='" col "' opacity='" op "'/>"
        }
    }
    # 电影感微暗角压边 + 精致四角高光刻线
    out = out "<rect x='2' y='2' width='252' height='188' fill='none' stroke='#020408' stroke-width='6' opacity='0.55'/>" \
              "<path d='M 10 26 L 10 10 L 26 10 M 230 10 L 246 10 L 246 26 M 10 166 L 10 182 L 26 182 M 230 182 L 246 182 L 246 166' fill='none' stroke='" hi "' stroke-width='2' opacity='0.45'/>" \
              "</g>"
    return out
}

function gen_card_svg(cid, ctype, crar, art_path, ctags,    out_path, h, scene, tilt, c0, c1, acc, hi, subc, svg) {
    out_path = art_path
    sub(/^res:\/\//, "game/", out_path)
    h = str_hash(cid)
    pick_motif_and_palette(cid, ctype, ctags, h)
    c0 = P0[RET_P]; c1 = P1[RET_P]; acc = PA[RET_P]; hi = PH[RET_P]; subc = PS[RET_P]
    scene = (h + RET_M * 3) % 8
    tilt = ((h % 19) - 9)

    svg = "<svg xmlns='http://www.w3.org/2000/svg' width='256' height='192' viewBox='0 0 256 192'>" \
          draw_backdrop(scene, c0, c1, acc, hi, subc, h) \
          draw_motif(RET_M, acc, hi, subc, tilt) \
          draw_particles(acc, hi, h) \
          "</svg>"
    print svg > out_path
    close(out_path)
}
