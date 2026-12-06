# 《杀戮尖塔 2》亡灵契约师（Necrobinder）全部 86 张卡牌 + 2 张衍生卡（共 88 张）专属 SVG 插画生成器
# 运行方式：awk -f tools/gen_card_art_necrobinder.awk
# 输出目录：game/assets/cards/card_<id>.svg
# 兼容 Godot 4.3 ThorVG：仅使用基础矢量图元与 linearGradient/radialGradient，禁用 filter/fe*/text/style/stroke-dasharray

function emit(path, content) {
    print content > path
    close(path)
}

function svg_wrap(defs, body) {
    return "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 240 160\" width=\"240\" height=\"160\">\n" \
        "  <defs>\n" defs "  </defs>\n" \
        body \
        "</svg>"
}

# 1. strike_necrobinder 打击：斜挥冥紫骸骨斩刃与裂空紫弧
function art_strike_necrobinder(    d, b) {
    d = "    <radialGradient id=\"bg_sn\" cx=\"65%\" cy=\"35%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#4c1d95\"/><stop offset=\"55%\" stop-color=\"#1e1033\"/><stop offset=\"100%\" stop-color=\"#090612\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"arc_sn\" x1=\"0%\" y1=\"100%\" x2=\"100%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7e22ce\"/><stop offset=\"60%\" stop-color=\"#c084fc\"/><stop offset=\"100%\" stop-color=\"#f5f3ff\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"bone_sn\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f5f0e1\"/><stop offset=\"60%\" stop-color=\"#cbc0a6\"/><stop offset=\"100%\" stop-color=\"#7a6f5d\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sn)\"/>\n" \
        "  <path d=\"M22,144 C56,82 114,34 218,16 C178,58 134,104 68,148 Z\" fill=\"#581c87\" opacity=\"0.55\"/>\n" \
        "  <path d=\"M16,134 C58,72 126,28 224,18 C172,56 122,98 46,144 Z\" fill=\"url(#arc_sn)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M40,126 C84,78 136,42 208,26 C164,58 118,92 60,132 Z\" fill=\"#faf5ff\" opacity=\"0.85\"/>\n" \
        "  <path d=\"M196,26 C176,48 148,76 112,102 L94,86 C130,62 164,38 196,26 Z\" fill=\"url(#bone_sn)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"86,80 118,108 106,120 74,92\" fill=\"#6b21a8\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M86,102 L48,136 L60,148 L98,114 Z\" fill=\"#3b2a4d\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"48\" cy=\"144\" r=\"10\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"45\" cy=\"142\" r=\"2.2\" fill=\"#0b0714\"/><circle cx=\"52\" cy=\"142\" r=\"2.2\" fill=\"#0b0714\"/>\n" \
        "  <polygon points=\"154,96 176,84 168,108\" fill=\"#e9d5ff\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"182,112 204,104 192,126\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"122\" y1=\"24\" x2=\"156\" y2=\"14\" stroke=\"#d8b4fe\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"174\" y1=\"68\" x2=\"214\" y2=\"54\" stroke=\"#f3e8ff\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"144\" cy=\"122\" r=\"3.5\" fill=\"#5eead4\"/><circle cx=\"212\" cy=\"42\" r=\"4\" fill=\"#e9d5ff\"/>\n"
    emit("game/assets/cards/card_strike_necrobinder.svg", svg_wrap(d, b))
}

# 2. defend_necrobinder 防御：肋骨圆盾与冥紫水晶护环
function art_defend_necrobinder(    d, b) {
    d = "    <radialGradient id=\"bg_dn\" cx=\"50%\" cy=\"50%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b1c6e\"/><stop offset=\"60%\" stop-color=\"#161229\"/><stop offset=\"100%\" stop-color=\"#080710\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"sh_dn\" cx=\"40%\" cy=\"35%\" r=\"65%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#64748b\"/><stop offset=\"60%\" stop-color=\"#2e294e\"/><stop offset=\"100%\" stop-color=\"#151226\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"gem_dn\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ccfbf1\"/><stop offset=\"50%\" stop-color=\"#a855f7\"/><stop offset=\"100%\" stop-color=\"#4c1d95\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dn)\"/>\n" \
        "  <polygon points=\"120,10 190,46 190,114 120,150 50,114 50,46\" fill=\"none\" stroke=\"#7e22ce\" stroke-width=\"2.5\" opacity=\"0.55\"/>\n" \
        "  <polygon points=\"120,22 178,52 178,108 120,138 62,108 62,52\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2\" opacity=\"0.7\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"54\" fill=\"url(#sh_dn)\" stroke=\"#0b0714\" stroke-width=\"4\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"44\" fill=\"none\" stroke=\"#94a3b8\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M80,58 Q100,48 112,62 Q94,68 82,78 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M160,58 Q140,48 128,62 Q146,68 158,78 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M76,84 Q96,76 110,88 Q94,96 84,106 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M164,84 Q144,76 130,88 Q146,96 156,106 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M94,114 Q120,126 146,114 Q134,104 120,108 Q106,104 94,114 Z\" fill=\"#cbc0a6\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"120,52 138,80 120,108 102,80\" fill=\"url(#gem_dn)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"120,58 130,80 120,92 110,80\" fill=\"#f5f3ff\" opacity=\"0.6\"/>\n" \
        "  <circle cx=\"120\" cy=\"32\" r=\"4\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"120\" cy=\"128\" r=\"4\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"72\" cy=\"80\" r=\"4\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"168\" cy=\"80\" r=\"4\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_defend_necrobinder.svg", svg_wrap(d, b))
}

# 3. bodyguard 护卫：奥斯提巨型骸骨张掌护持前方
function art_bodyguard(    d, b) {
    d = "    <radialGradient id=\"bg_bgd\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#5b21b6\"/><stop offset=\"55%\" stop-color=\"#1e1236\"/><stop offset=\"100%\" stop-color=\"#0a0714\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"osty_bgd\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#faf6ec\"/><stop offset=\"55%\" stop-color=\"#d6ccb8\"/><stop offset=\"100%\" stop-color=\"#8c806c\"/>\n" \
        "    </linearGradient>\n" \
        "    <radialGradient id=\"aura_bgd\" cx=\"50%\" cy=\"50%\" r=\"55%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#5eead4\" stop-opacity=\"0.7\"/><stop offset=\"65%\" stop-color=\"#9333ea\" stop-opacity=\"0.35\"/><stop offset=\"100%\" stop-color=\"#9333ea\" stop-opacity=\"0\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_bgd)\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"88\" rx=\"96\" ry=\"64\" fill=\"url(#aura_bgd)\"/>\n" \
        "  <path d=\"M28,154 Q120,96 212,154\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"3\" opacity=\"0.6\"/>\n" \
        "  <path d=\"M94,158 L98,118 L142,118 L146,158 Z\" fill=\"url(#osty_bgd)\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M80,118 C74,94 84,74 120,74 C156,74 166,94 160,118 Z\" fill=\"url(#osty_bgd)\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M78,96 L52,72 L62,62 L86,82 Z\" fill=\"url(#osty_bgd)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M86,78 L72,36 L86,32 L98,74 Z\" fill=\"url(#osty_bgd)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M106,74 L104,22 L120,20 L122,74 Z\" fill=\"url(#osty_bgd)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M128,74 L138,26 L152,30 L142,76 Z\" fill=\"url(#osty_bgd)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M148,84 L172,48 L184,56 L160,94 Z\" fill=\"url(#osty_bgd)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"120\" cy=\"96\" r=\"11\" fill=\"#2e1065\" stroke=\"#5eead4\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"120\" cy=\"96\" r=\"5\" fill=\"#ccfbf1\"/>\n" \
        "  <line x1=\"78\" y1=\"54\" x2=\"92\" y2=\"50\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <line x1=\"105\" y1=\"46\" x2=\"121\" y2=\"46\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <line x1=\"134\" y1=\"50\" x2=\"148\" y2=\"54\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M36,42 Q120,2 204,42\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"2.5\" opacity=\"0.8\"/>\n"
    emit("game/assets/cards/card_bodyguard.svg", svg_wrap(d, b))
}

# 4. unleash 出击：奥斯提骸骨巨拳斜向猛击冲锋
function art_unleash(    d, b) {
    d = "    <linearGradient id=\"bg_unl\" x1=\"0%\" y1=\"100%\" x2=\"100%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a0b2e\"/><stop offset=\"55%\" stop-color=\"#4c1d95\"/><stop offset=\"100%\" stop-color=\"#7e22ce\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"fist_unl\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fffbeb\"/><stop offset=\"55%\" stop-color=\"#d6ccb8\"/><stop offset=\"100%\" stop-color=\"#786c5a\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_unl)\"/>\n" \
        "  <ellipse cx=\"178\" cy=\"50\" rx=\"46\" ry=\"36\" fill=\"#e9d5ff\" opacity=\"0.28\"/>\n" \
        "  <path d=\"M14,148 L96,92 L116,118 L32,160 Z\" fill=\"#a855f7\" opacity=\"0.45\"/>\n" \
        "  <line x1=\"16\" y1=\"114\" x2=\"92\" y2=\"70\" stroke=\"#e9d5ff\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"24\" y1=\"138\" x2=\"102\" y2=\"96\" stroke=\"#c084fc\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"54\" y1=\"152\" x2=\"134\" y2=\"114\" stroke=\"#5eead4\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M52,130 L108,84 L132,110 L76,154 Z\" fill=\"url(#fist_unl)\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"104,76 144,40 184,48 192,84 156,114 118,108\" fill=\"url(#fist_unl)\" stroke=\"#0b0714\" stroke-width=\"3.6\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"134,42 152,32 162,56 144,64\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <polygon points=\"154,36 174,34 178,60 160,64\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <polygon points=\"174,42 194,48 192,72 174,70\" fill=\"#efe7d6\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M120,86 L156,74 L168,94 L134,108 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"196,26 218,12 212,38 234,46 208,58 218,80 194,68 186,44\" fill=\"#f5f3ff\" stroke=\"#0b0714\" stroke-width=\"2.4\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"212\" cy=\"24\" r=\"3.5\" fill=\"#5eead4\"/><circle cx=\"224\" cy=\"68\" r=\"4\" fill=\"#c084fc\"/>\n"
    emit("game/assets/cards/card_unleash.svg", svg_wrap(d, b))
}

# 5. undeath 不死：骸骨手臂破土而出与青绿循环符环
function art_undeath(    d, b) {
    d = "    <radialGradient id=\"bg_und\" cx=\"50%\" cy=\"65%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#14532d\"/><stop offset=\"52%\" stop-color=\"#1a1430\"/><stop offset=\"100%\" stop-color=\"#08070f\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"arm_und\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f5f0e1\"/><stop offset=\"60%\" stop-color=\"#cfc5ae\"/><stop offset=\"100%\" stop-color=\"#756a58\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_und)\"/>\n" \
        "  <circle cx=\"120\" cy=\"74\" r=\"52\" fill=\"none\" stroke=\"#22c55e\" stroke-width=\"3.5\" opacity=\"0.55\"/>\n" \
        "  <path d=\"M74,48 A52,52 0 0,1 166,48\" fill=\"none\" stroke=\"#4ade80\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"168,54 176,38 158,42\" fill=\"#4ade80\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M166,100 A52,52 0 0,1 74,100\" fill=\"none\" stroke=\"#a855f7\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"72,94 64,110 82,106\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M108,136 L114,68 L128,68 L134,136 Z\" fill=\"url(#arm_und)\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M104,70 L94,40 L106,36 L114,66 Z\" fill=\"url(#arm_und)\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M114,66 L116,24 L128,24 L126,66 Z\" fill=\"url(#arm_und)\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M126,66 L138,30 L148,36 L136,70 Z\" fill=\"url(#arm_und)\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M134,76 L154,54 L162,62 L140,86 Z\" fill=\"url(#arm_und)\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M102,118 C118,108 134,102 128,88 C122,78 106,86 112,72\" fill=\"none\" stroke=\"#4ade80\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M24,160 L48,132 L82,138 L104,124 L140,126 L164,138 L196,130 L220,160 Z\" fill=\"#2a2438\" stroke=\"#0b0714\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"60,136 86,120 96,140\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"152,136 174,116 186,138\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_undeath.svg", svg_wrap(d, b))
}

# 6. pagestorm 书页风暴：古书张开卷起螺旋幽光书页龙卷
function art_pagestorm(    d, b) {
    d = "    <radialGradient id=\"bg_ps\" cx=\"50%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#312e81\"/><stop offset=\"55%\" stop-color=\"#15122b\"/><stop offset=\"100%\" stop-color=\"#07060f\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"pg_ps\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f0fdfa\"/><stop offset=\"65%\" stop-color=\"#99f6e4\"/><stop offset=\"100%\" stop-color=\"#6366f1\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_ps)\"/>\n" \
        "  <path d=\"M42,26 C110,10 198,28 192,58 C186,88 54,78 58,104 C62,126 164,122 184,108\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"3\" opacity=\"0.55\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M64,132 L120,144 L176,132 L166,118 L120,128 L74,118 Z\" fill=\"#4c1d95\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M74,118 L120,128 L120,144 L64,132 Z\" fill=\"#e2e8f0\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M166,118 L120,128 L120,144 L176,132 Z\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"32,38 66,24 76,50 42,64\" fill=\"url(#pg_ps)\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"92,16 128,12 132,42 96,46\" fill=\"url(#pg_ps)\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"160,22 198,32 190,62 152,52\" fill=\"url(#pg_ps)\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"58,74 96,62 104,90 66,102\" fill=\"url(#pg_ps)\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"128,60 168,68 160,96 120,88\" fill=\"url(#pg_ps)\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"184,78 214,68 220,96 190,106\" fill=\"#c4b5fd\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"22,88 48,80 54,104 28,112\" fill=\"#a78bfa\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <line x1=\"100\" y1=\"24\" x2=\"122\" y2=\"22\" stroke=\"#312e81\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"101\" y1=\"32\" x2=\"124\" y2=\"30\" stroke=\"#312e81\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"134\" y1=\"72\" x2=\"158\" y2=\"76\" stroke=\"#312e81\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"120\" cy=\"104\" r=\"4\" fill=\"#ccfbf1\"/><circle cx=\"84\" cy=\"46\" r=\"3\" fill=\"#c084fc\"/>\n"
    emit("game/assets/cards/card_pagestorm.svg", svg_wrap(d, b))
}

# 7. necro_mastery 亡灵精通：兜帽契约师背后升起双巨骨臂与紫魂锁阵
function art_necro_mastery(    d, b) {
    d = "    <radialGradient id=\"bg_nm\" cx=\"50%\" cy=\"38%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#6b21a8\"/><stop offset=\"55%\" stop-color=\"#230e3d\"/><stop offset=\"100%\" stop-color=\"#090512\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"robe_nm\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#4c1d95\"/><stop offset=\"100%\" stop-color=\"#160b29\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_nm)\"/>\n" \
        "  <circle cx=\"120\" cy=\"68\" r=\"56\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2.5\" opacity=\"0.55\"/>\n" \
        "  <polygon points=\"120,16 168,94 72,94\" fill=\"none\" stroke=\"#a855f7\" stroke-width=\"2.2\" opacity=\"0.6\"/>\n" \
        "  <path d=\"M30,116 L54,56 L72,64 L54,124 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M34,54 L24,26 L36,24 L46,50 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M48,50 L46,18 L58,18 L60,52 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M62,56 L72,28 L82,34 L72,62 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M210,116 L186,56 L168,64 L186,124 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M206,54 L216,26 L204,24 L194,50 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M192,50 L194,18 L182,18 L180,52 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M178,56 L168,28 L158,34 L168,62 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M76,158 L94,88 L120,42 L146,88 L164,158 Z\" fill=\"url(#robe_nm)\" stroke=\"#0b0714\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M104,76 C104,58 136,58 136,76 C136,92 104,92 104,76 Z\" fill=\"#0b0714\"/>\n" \
        "  <ellipse cx=\"113\" cy=\"74\" rx=\"4.5\" ry=\"2.5\" fill=\"#5eead4\"/><ellipse cx=\"127\" cy=\"74\" rx=\"4.5\" ry=\"2.5\" fill=\"#5eead4\"/>\n" \
        "  <path d=\"M62,84 Q90,104 120,96 Q150,104 178,84\" fill=\"none\" stroke=\"#f0abfc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"120\" cy=\"118\" r=\"10\" fill=\"#a855f7\" stroke=\"#f5f3ff\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_necro_mastery.svg", svg_wrap(d, b))
}

# 8. pull_from_below 亡魂牵引：深渊裂谷伸出五只幽青亡魂鬼手
function art_pull_from_below(    d, b) {
    d = "    <linearGradient id=\"bg_pfb\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0b0818\"/><stop offset=\"55%\" stop-color=\"#1a1438\"/><stop offset=\"100%\" stop-color=\"#0f3d44\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"gh_pfb\" x1=\"0%\" y1=\"100%\" x2=\"0%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e1b4b\"/><stop offset=\"55%\" stop-color=\"#2dd4bf\"/><stop offset=\"100%\" stop-color=\"#e0f2fe\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_pfb)\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"144\" rx=\"108\" ry=\"24\" fill=\"#070510\" stroke=\"#2dd4bf\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M46,144 L40,94 L28,76 L38,72 L48,88 L50,64 L60,66 L58,92 L70,74 L76,82 L60,144 Z\" fill=\"url(#gh_pfb)\" stroke=\"#0b0714\" stroke-width=\"2.6\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M86,146 L84,78 L70,56 L80,50 L92,70 L98,42 L108,46 L102,74 L116,58 L122,66 L100,146 Z\" fill=\"url(#gh_pfb)\" stroke=\"#0b0714\" stroke-width=\"2.6\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M114,148 L116,58 L104,34 L114,28 L124,52 L132,20 L142,24 L136,56 L150,38 L156,48 L134,148 Z\" fill=\"url(#gh_pfb)\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M152,146 L158,80 L148,58 L158,54 L166,74 L176,48 L186,52 L176,80 L190,66 L196,74 L170,146 Z\" fill=\"url(#gh_pfb)\" stroke=\"#0b0714\" stroke-width=\"2.6\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M188,142 L198,98 L192,82 L202,80 L206,96 L216,78 L224,84 L212,106 L204,142 Z\" fill=\"url(#gh_pfb)\" stroke=\"#0b0714\" stroke-width=\"2.4\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M30,136 Q120,120 210,136\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"2.5\" opacity=\"0.75\"/>\n" \
        "  <circle cx=\"74\" cy=\"32\" r=\"3.5\" fill=\"#ccfbf1\"/><circle cx=\"170\" cy=\"28\" r=\"4\" fill=\"#a78bfa\"/><circle cx=\"210\" cy=\"48\" r=\"3\" fill=\"#5eead4\"/>\n"
    emit("game/assets/cards/card_pull_from_below.svg", svg_wrap(d, b))
}

# 9. countdown 倒数计时：骸骨沙漏与灾厄紫沙倾泻
function art_countdown(    d, b) {
    d = "    <radialGradient id=\"bg_cd\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#4c1d95\"/><stop offset=\"55%\" stop-color=\"#1b0d2e\"/><stop offset=\"100%\" stop-color=\"#080510\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sand_cd\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f43f5e\"/><stop offset=\"55%\" stop-color=\"#9333ea\"/><stop offset=\"100%\" stop-color=\"#3b0764\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_cd)\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"62\" fill=\"none\" stroke=\"#6b21a8\" stroke-width=\"2.5\" opacity=\"0.6\"/>\n" \
        "  <line x1=\"120\" y1=\"12\" x2=\"120\" y2=\"24\" stroke=\"#c084fc\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"120\" y1=\"136\" x2=\"120\" y2=\"148\" stroke=\"#c084fc\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"52\" y1=\"80\" x2=\"64\" y2=\"80\" stroke=\"#c084fc\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"176\" y1=\"80\" x2=\"188\" y2=\"80\" stroke=\"#c084fc\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"74\" y=\"18\" width=\"92\" height=\"12\" rx=\"4\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"74\" y=\"130\" width=\"92\" height=\"12\" rx=\"4\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"82\" y=\"30\" width=\"8\" height=\"100\" fill=\"#cfc5ae\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <rect x=\"150\" y=\"30\" width=\"8\" height=\"100\" fill=\"#cfc5ae\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M92,30 L148,30 C148,58 128,72 124,80 C128,88 148,102 148,130 L92,130 C92,102 112,88 116,80 C112,72 92,58 92,30 Z\" fill=\"#1e1b3a\" stroke=\"#cbd5e1\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M100,46 L140,46 C136,62 125,72 120,76 C115,72 104,62 100,46 Z\" fill=\"url(#sand_cd)\"/>\n" \
        "  <line x1=\"120\" y1=\"76\" x2=\"120\" y2=\"116\" stroke=\"#f43f5e\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M98,128 C104,110 114,104 120,100 C126,104 136,110 142,128 Z\" fill=\"url(#sand_cd)\"/>\n" \
        "  <circle cx=\"120\" cy=\"106\" r=\"4\" fill=\"#fda4af\"/>\n" \
        "  <polygon points=\"46,34 62,42 54,54\" fill=\"#9333ea\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"194,126 178,118 186,106\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_countdown.svg", svg_wrap(d, b))
}

# 10. high_five 击掌：双骷髅巨掌对击迸发紫金星芒
function art_high_five(    d, b) {
    d = "    <radialGradient id=\"bg_hf\" cx=\"50%\" cy=\"48%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7c2d12\"/><stop offset=\"45%\" stop-color=\"#3b0764\"/><stop offset=\"100%\" stop-color=\"#0b0714\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"burst_hf\" cx=\"50%\" cy=\"50%\" r=\"55%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fef08a\"/><stop offset=\"55%\" stop-color=\"#f43f5e\"/><stop offset=\"100%\" stop-color=\"#7e22ce\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_hf)\"/>\n" \
        "  <polygon points=\"120,8 134,54 182,28 148,70 202,80 148,96 176,138 132,110 120,154 108,110 64,138 92,96 38,80 92,70 58,28 106,54\" fill=\"url(#burst_hf)\" stroke=\"#0b0714\" stroke-width=\"2.6\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M24,148 L66,102 L86,118 L48,158 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M62,100 L82,76 L112,52 L116,84 L106,112 L78,120 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M82,76 L96,34 L108,38 L98,74 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M98,64 L112,24 L122,30 L110,68 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M216,148 L174,102 L154,118 L192,158 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M178,100 L158,76 L128,52 L124,84 L134,112 L162,120 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M158,76 L144,34 L132,38 L142,74 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M142,64 L128,24 L118,30 L130,68 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <circle cx=\"120\" cy=\"72\" r=\"11\" fill=\"#ffffff\" stroke=\"#f43f5e\" stroke-width=\"3\"/>\n"
    emit("game/assets/cards/card_high_five.svg", svg_wrap(d, b))
}

# 11. severance 切断：弯月魂刃斩断三条灵魂丝线迸出三魂火
function art_severance(    d, b) {
    d = "    <linearGradient id=\"bg_sev\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0f172a\"/><stop offset=\"55%\" stop-color=\"#2e1065\"/><stop offset=\"100%\" stop-color=\"#0c2d36\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"blade_sev\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f8fafc\"/><stop offset=\"55%\" stop-color=\"#c084fc\"/><stop offset=\"100%\" stop-color=\"#581c87\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sev)\"/>\n" \
        "  <path d=\"M46,16 Q60,54 52,82 M56,102 Q48,128 62,150\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M114,12 Q126,46 118,74 M124,96 Q114,126 128,152\" fill=\"none\" stroke=\"#99f6e4\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M180,18 Q192,50 184,78 M190,100 Q180,126 194,148\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M14,108 C64,76 144,64 228,74 C174,92 104,102 22,126 Z\" fill=\"url(#blade_sev)\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M30,108 C86,84 152,74 214,78\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"2.8\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M54,84 C44,72 54,54 54,54 C54,54 66,72 54,84 Z\" fill=\"#ccfbf1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M120,76 C108,60 120,40 120,40 C120,40 132,60 120,76 Z\" fill=\"#ccfbf1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M186,80 C176,66 186,48 186,48 C186,48 198,66 186,80 Z\" fill=\"#ccfbf1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"56\" cy=\"92\" r=\"5\" fill=\"#f0fdfa\"/><circle cx=\"122\" cy=\"84\" r=\"6\" fill=\"#f0fdfa\"/><circle cx=\"188\" cy=\"88\" r=\"5\" fill=\"#f0fdfa\"/>\n"
    emit("game/assets/cards/card_severance.svg", svg_wrap(d, b))
}

# 12. veilpiercer 刺破帷幕：骸骨细枪刺穿垂挂紫幕迸出圣白光束
function art_veilpiercer(    d, b) {
    d = "    <linearGradient id=\"bg_vp\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a0d30\"/><stop offset=\"55%\" stop-color=\"#3b126b\"/><stop offset=\"100%\" stop-color=\"#0a1d2b\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"veil_vp\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7e22ce\"/><stop offset=\"60%\" stop-color=\"#3b0764\"/><stop offset=\"100%\" stop-color=\"#1e1033\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_vp)\"/>\n" \
        "  <path d=\"M104,0 C114,42 126,64 116,102 C110,128 118,144 106,160 L152,160 C162,130 156,98 164,66 C172,34 158,14 166,0 Z\" fill=\"url(#veil_vp)\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M126,0 C134,36 140,68 134,104 C128,132 136,146 130,160\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2.5\" opacity=\"0.65\"/>\n" \
        "  <polygon points=\"144,68 178,42 162,74 198,86 158,92 172,118 142,92\" fill=\"#e0f2fe\" stroke=\"#5eead4\" stroke-width=\"2.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M16,124 L154,68 L160,82 L22,138 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"150,60 226,46 160,92 164,74\" fill=\"#f8fafc\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"158,68 214,52 166,80\" fill=\"#5eead4\"/>\n" \
        "  <path d=\"M108,82 L134,58 L142,76 L116,104 Z\" fill=\"#a855f7\" opacity=\"0.75\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <line x1=\"184\" y1=\"36\" x2=\"224\" y2=\"22\" stroke=\"#ccfbf1\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"188\" y1=\"96\" x2=\"228\" y2=\"104\" stroke=\"#c084fc\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_veilpiercer.svg", svg_wrap(d, b))
}

# 13. reave 剥夺：黑紫利爪从阴影胸膛拽出一团青魂
function art_reave(    d, b) {
    d = "    <radialGradient id=\"bg_rv\" cx=\"60%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b0764\"/><stop offset=\"55%\" stop-color=\"#180c29\"/><stop offset=\"100%\" stop-color=\"#07050d\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"orb_rv\" cx=\"40%\" cy=\"40%\" r=\"60%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"45%\" stop-color=\"#5eead4\"/><stop offset=\"100%\" stop-color=\"#0d9488\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_rv)\"/>\n" \
        "  <path d=\"M12,160 C16,96 36,54 78,46 C96,68 92,122 86,160 Z\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M58,86 C96,74 128,84 160,64 C132,102 100,112 62,104 Z\" fill=\"#2dd4bf\" opacity=\"0.55\"/>\n" \
        "  <circle cx=\"162\" cy=\"68\" r=\"24\" fill=\"url(#orb_rv)\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M228,128 L184,96 L194,78 L236,106 Z\" fill=\"#4c1d95\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M190,82 L152,40 L140,48 L174,88 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M184,90 L136,64 L132,76 L176,102 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M184,102 L144,96 L146,108 L182,114 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M62,92 C98,84 124,78 148,68\" fill=\"none\" stroke=\"#ccfbf1\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"116\" cy=\"72\" r=\"4\" fill=\"#ccfbf1\"/><circle cx=\"98\" cy=\"104\" r=\"3.5\" fill=\"#a855f7\"/>\n"
    emit("game/assets/cards/card_reave.svg", svg_wrap(d, b))
}

# 14. shroud 厄运之衣：无头悬浮紫黑兜帽厄运斗篷与诅咒胸扣
function art_shroud(    d, b) {
    d = "    <radialGradient id=\"bg_shr\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#581c87\"/><stop offset=\"55%\" stop-color=\"#1a0d2e\"/><stop offset=\"100%\" stop-color=\"#080510\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"clk_shr\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#6b21a8\"/><stop offset=\"55%\" stop-color=\"#2e1065\"/><stop offset=\"100%\" stop-color=\"#0f071f\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_shr)\"/>\n" \
        "  <path d=\"M48,150 Q78,118 120,136 Q162,118 192,150 Q156,162 120,152 Q84,162 48,150 Z\" fill=\"#9333ea\" opacity=\"0.45\"/>\n" \
        "  <path d=\"M120,16 C144,18 156,34 152,58 L194,88 L178,144 L152,130 L136,148 L120,132 L104,148 L88,130 L62,144 L46,88 L88,58 C84,34 96,18 120,16 Z\" fill=\"url(#clk_shr)\" stroke=\"#0b0714\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M102,42 C108,26 132,26 138,42 C140,56 128,66 120,68 C112,66 100,56 102,42 Z\" fill=\"#07040d\" stroke=\"#c084fc\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M86,62 Q120,82 154,62\" fill=\"none\" stroke=\"#d8b4fe\" stroke-width=\"3\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"78\" rx=\"14\" ry=\"9\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"78\" rx=\"4\" ry=\"8\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"119\" cy=\"76\" r=\"2\" fill=\"#ffffff\"/>\n" \
        "  <path d=\"M94,88 L84,128 M146,88 L156,128 M120,94 L120,126\" stroke=\"#7e22ce\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"54\" cy=\"54\" r=\"4\" fill=\"#c084fc\"/><circle cx=\"186\" cy=\"54\" r=\"4\" fill=\"#f43f5e\"/>\n"
    emit("game/assets/cards/card_shroud.svg", svg_wrap(d, b))
}

# 15. friendship 友谊：法师小手与巨大骸骨食指温柔相触
function art_friendship(    d, b) {
    d = "    <radialGradient id=\"bg_frd\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#581c87\"/><stop offset=\"55%\" stop-color=\"#1f1238\"/><stop offset=\"100%\" stop-color=\"#0a0714\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"sp_frd\" cx=\"50%\" cy=\"50%\" r=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fef08a\"/><stop offset=\"45%\" stop-color=\"#c084fc\"/><stop offset=\"100%\" stop-color=\"#7e22ce\" stop-opacity=\"0\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_frd)\"/>\n" \
        "  <circle cx=\"118\" cy=\"78\" r=\"42\" fill=\"url(#sp_frd)\"/>\n" \
        "  <path d=\"M0,96 L56,80 L72,68 L110,74 L110,84 L74,88 L64,104 L0,118 Z\" fill=\"#4c1d95\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M64,82 L108,76 L108,84 L68,94 Z\" fill=\"#e2c6b3\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M240,62 L182,56 L168,70 L126,72 L126,86 L168,94 L182,114 L240,108 Z\" fill=\"#efe7d6\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <line x1=\"146\" y1=\"72\" x2=\"146\" y2=\"88\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"168\" y1=\"70\" x2=\"168\" y2=\"94\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M174,98 L146,104 L148,114 L178,112 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"118,56 123,72 138,78 123,84 118,100 113,84 98,78 113,72\" fill=\"#fef08a\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"118\" cy=\"78\" r=\"5\" fill=\"#ffffff\"/>\n" \
        "  <circle cx=\"92\" cy=\"46\" r=\"3.5\" fill=\"#f5d0fe\"/><circle cx=\"144\" cy=\"42\" r=\"3\" fill=\"#fde68a\"/><circle cx=\"118\" cy=\"122\" r=\"3.5\" fill=\"#5eead4\"/>\n"
    emit("game/assets/cards/card_friendship.svg", svg_wrap(d, b))
}

# 16. fetch 取回：奥斯提俯冲骨爪抓取发光符骨返回
function art_fetch(    d, b) {
    d = "    <linearGradient id=\"bg_ftc\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#141e38\"/><stop offset=\"55%\" stop-color=\"#271447\"/><stop offset=\"100%\" stop-color=\"#0a0814\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"trl_ftc\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#5eead4\" stop-opacity=\"0.1\"/><stop offset=\"100%\" stop-color=\"#5eead4\" stop-opacity=\"0.85\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_ftc)\"/>\n" \
        "  <path d=\"M24,26 C88,24 140,42 184,74 C132,64 80,58 18,64 Z\" fill=\"url(#trl_ftc)\"/>\n" \
        "  <path d=\"M164,122 L208,94 L220,112 L176,140 Z\" fill=\"#5eead4\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"192\" cy=\"116\" r=\"7\" fill=\"#ffffff\" stroke=\"#0d9488\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M40,42 L112,54 L106,78 L34,68 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M110,48 L158,52 L172,78 L142,96 L104,80 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M154,54 L198,66 L194,78 L152,68 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M162,72 L200,90 L192,102 L156,84 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M144,88 L176,118 L166,126 L134,96 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <line x1=\"24\" y1=\"92\" x2=\"82\" y2=\"98\" stroke=\"#c084fc\" stroke-width=\"2.8\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"46\" y1=\"114\" x2=\"104\" y2=\"118\" stroke=\"#5eead4\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_fetch.svg", svg_wrap(d, b))
}

# 17. hang 吊杀：枯枝血月下悬垂的紫红灾厄绞索
function art_hang(    d, b) {
    d = "    <radialGradient id=\"bg_hng\" cx=\"50%\" cy=\"42%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7f1d1d\"/><stop offset=\"52%\" stop-color=\"#270d24\"/><stop offset=\"100%\" stop-color=\"#09050e\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"moon_hng\" cx=\"50%\" cy=\"50%\" r=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fca5a5\"/><stop offset=\"70%\" stop-color=\"#dc2626\"/><stop offset=\"100%\" stop-color=\"#7f1d1d\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_hng)\"/>\n" \
        "  <circle cx=\"124\" cy=\"78\" r=\"46\" fill=\"url(#moon_hng)\" opacity=\"0.85\"/>\n" \
        "  <path d=\"M0,34 Q78,24 148,26 Q192,28 240,12 L240,26 Q188,42 134,38 Q68,36 0,52 Z\" fill=\"#1f1629\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M168,28 L202,4 L210,12 L182,32 Z\" fill=\"#1f1629\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"120\" y1=\"34\" x2=\"120\" y2=\"74\" stroke=\"#d6ccb8\" stroke-width=\"6\"/>\n" \
        "  <line x1=\"120\" y1=\"34\" x2=\"120\" y2=\"74\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <rect x=\"112\" y=\"64\" width=\"16\" height=\"22\" rx=\"3\" fill=\"#c2b59b\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <line x1=\"112\" y1=\"70\" x2=\"128\" y2=\"70\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"112\" y1=\"76\" x2=\"128\" y2=\"76\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"112\" y1=\"82\" x2=\"128\" y2=\"82\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"116\" rx=\"26\" ry=\"30\" fill=\"none\" stroke=\"#dfd6c3\" stroke-width=\"7\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"116\" rx=\"26\" ry=\"30\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"116\" rx=\"32\" ry=\"36\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2\" opacity=\"0.7\"/>\n" \
        "  <polygon points=\"38,144 48,136 62,148 30,152\" fill=\"#0b0714\"/>\n"
    emit("game/assets/cards/card_hang.svg", svg_wrap(d, b))
}

# 18. devour_life 吞噬生命：巨口獠牙幽冥颅骨吞吸灵魂流光
function art_devour_life(    d, b) {
    d = "    <radialGradient id=\"bg_dl\" cx=\"38%\" cy=\"50%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#581c87\"/><stop offset=\"55%\" stop-color=\"#1a0b2e\"/><stop offset=\"100%\" stop-color=\"#07050d\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sk_dl\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f5f0e1\"/><stop offset=\"65%\" stop-color=\"#b8ad96\"/><stop offset=\"100%\" stop-color=\"#5e5346\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dl)\"/>\n" \
        "  <path d=\"M234,36 C192,48 158,68 118,86 C162,76 196,66 234,64 Z\" fill=\"#4ade80\" opacity=\"0.75\"/>\n" \
        "  <path d=\"M236,92 C196,94 156,96 116,94 C156,110 194,116 236,120 Z\" fill=\"#5eead4\" opacity=\"0.7\"/>\n" \
        "  <path d=\"M22,74 C22,30 62,14 104,24 C132,32 146,56 144,78 L100,82 L94,110 L138,118 C132,140 104,148 76,144 C42,138 22,110 22,74 Z\" fill=\"url(#sk_dl)\" stroke=\"#0b0714\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M86,78 L142,78 L138,118 L86,112 Z\" fill=\"#12061f\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"100,78 108,94 116,78\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"120,78 128,96 136,78\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"104,114 112,98 120,114\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"122,116 130,100 136,118\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <ellipse cx=\"82\" cy=\"54\" rx=\"13\" ry=\"10\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"85\" cy=\"54\" r=\"5\" fill=\"#4ade80\"/>\n" \
        "  <circle cx=\"196\" cy=\"52\" r=\"6\" fill=\"#ccfbf1\"/><circle cx=\"174\" cy=\"98\" r=\"5\" fill=\"#86efac\"/><circle cx=\"214\" cy=\"104\" r=\"4\" fill=\"#5eead4\"/>\n"
    emit("game/assets/cards/card_devour_life.svg", svg_wrap(d, b))
}

# 19. pull_aggro 吸引仇恨：奥斯提重拳捶地吸引四面红刃汇聚
function art_pull_aggro(    d, b) {
    d = "    <radialGradient id=\"bg_pa\" cx=\"50%\" cy=\"62%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7f1d1d\"/><stop offset=\"52%\" stop-color=\"#261038\"/><stop offset=\"100%\" stop-color=\"#0a0714\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_pa)\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"132\" rx=\"84\" ry=\"18\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"3\" opacity=\"0.8\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"132\" rx=\"56\" ry=\"11\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"18,22 72,62 60,72 10,34\" fill=\"#ef4444\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"76,68 68,50 54,68\" fill=\"#fca5a5\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"222,22 168,62 180,72 230,34\" fill=\"#ef4444\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"164,68 172,50 186,68\" fill=\"#fca5a5\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"112,8 128,8 126,54 114,54\" fill=\"#ef4444\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"120,62 108,46 132,46\" fill=\"#fca5a5\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M86,128 L92,84 L148,84 L154,128 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <rect x=\"94\" y=\"104\" width=\"12\" height=\"22\" rx=\"3\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <rect x=\"108\" y=\"104\" width=\"12\" height=\"24\" rx=\"3\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <rect x=\"122\" y=\"104\" width=\"12\" height=\"24\" rx=\"3\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <rect x=\"136\" y=\"104\" width=\"12\" height=\"22\" rx=\"3\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M68,94 Q120,62 172,94\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_pull_aggro.svg", svg_wrap(d, b))
}

# 20. shared_fate 命运同担：锁链相连的对称裂纹双心天平
function art_shared_fate(    d, b) {
    d = "    <radialGradient id=\"bg_sf\" cx=\"50%\" cy=\"46%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#581c87\"/><stop offset=\"55%\" stop-color=\"#230c29\"/><stop offset=\"100%\" stop-color=\"#08050f\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"hrt_sf\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f43f5e\"/><stop offset=\"100%\" stop-color=\"#7f1d1d\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sf)\"/>\n" \
        "  <rect x=\"115\" y=\"20\" width=\"10\" height=\"124\" rx=\"3\" fill=\"#94a3b8\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <polygon points=\"96,144 144,144 134,132 106,132\" fill=\"#64748b\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <rect x=\"42\" y=\"34\" width=\"156\" height=\"9\" rx=\"4\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <line x1=\"62\" y1=\"43\" x2=\"62\" y2=\"78\" stroke=\"#94a3b8\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"178\" y1=\"43\" x2=\"178\" y2=\"78\" stroke=\"#94a3b8\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M62,118 C40,104 34,88 46,78 C54,72 60,78 62,84 C64,78 70,72 78,78 C90,88 84,104 62,118 Z\" fill=\"url(#hrt_sf)\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M178,118 C156,104 150,88 162,78 C170,72 176,78 178,84 C180,78 186,72 194,78 C206,88 200,104 178,118 Z\" fill=\"url(#hrt_sf)\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <ellipse cx=\"96\" cy=\"96\" rx=\"12\" ry=\"6\" fill=\"none\" stroke=\"#e9d5ff\" stroke-width=\"3.5\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"96\" rx=\"12\" ry=\"6\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"3.5\"/>\n" \
        "  <ellipse cx=\"144\" cy=\"96\" rx=\"12\" ry=\"6\" fill=\"none\" stroke=\"#e9d5ff\" stroke-width=\"3.5\"/>\n" \
        "  <polyline points=\"56,86 64,96 58,106\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polyline points=\"184,86 176,96 182,106\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_shared_fate.svg", svg_wrap(d, b))
}

# 21. snap 响指：奥斯提大拇指中指打响指迸发金紫闪耀脉冲
function art_snap(    d, b) {
    d = "    <radialGradient id=\"bg_snp\" cx=\"55%\" cy=\"35%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#6b21a8\"/><stop offset=\"55%\" stop-color=\"#1e1036\"/><stop offset=\"100%\" stop-color=\"#080510\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_snp)\"/>\n" \
        "  <circle cx=\"138\" cy=\"54\" r=\"36\" fill=\"none\" stroke=\"#fde047\" stroke-width=\"2.5\" opacity=\"0.65\"/>\n" \
        "  <circle cx=\"138\" cy=\"54\" r=\"52\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2\" opacity=\"0.45\"/>\n" \
        "  <polygon points=\"138,16 144,44 174,34 150,54 176,72 146,64 138,90 130,64 102,72 126,54 104,34 132,44\" fill=\"#fef08a\" stroke=\"#0b0714\" stroke-width=\"2.4\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M68,158 L78,108 L128,108 L138,158 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M74,114 C68,94 84,82 114,82 L134,104 L120,126 L82,126 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M78,94 L66,46 L82,42 L94,88 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M104,84 L126,56 L138,66 L116,96 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M122,94 L148,66 L158,76 L132,108 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"138\" cy=\"54\" r=\"7\" fill=\"#ffffff\"/>\n" \
        "  <line x1=\"176\" y1=\"24\" x2=\"198\" y2=\"14\" stroke=\"#fef08a\" stroke-width=\"2.8\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"184\" y1=\"56\" x2=\"212\" y2=\"54\" stroke=\"#e9d5ff\" stroke-width=\"2.8\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_snap.svg", svg_wrap(d, b))
}

# 22. sentry_mode 哨卫模式：悬浮骸骨魔眼哨灯射出双扇形警戒青光
function art_sentry_mode(    d, b) {
    d = "    <radialGradient id=\"bg_sm\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#134e4a\"/><stop offset=\"55%\" stop-color=\"#1a1333\"/><stop offset=\"100%\" stop-color=\"#07060f\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"beam_sm\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#5eead4\" stop-opacity=\"0.85\"/><stop offset=\"100%\" stop-color=\"#2dd4bf\" stop-opacity=\"0.08\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sm)\"/>\n" \
        "  <polygon points=\"120,66 10,126 10,156 90,156\" fill=\"url(#beam_sm)\"/>\n" \
        "  <polygon points=\"120,66 230,126 230,156 150,156\" fill=\"url(#beam_sm)\"/>\n" \
        "  <polygon points=\"120,10 148,38 142,102 120,126 98,102 92,38\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"92,38 66,28 84,58\" fill=\"#cbc0a6\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"148,38 174,28 156,58\" fill=\"#cbc0a6\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"66\" rx=\"22\" ry=\"16\" fill=\"#0f172a\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"66\" rx=\"14\" ry=\"12\" fill=\"#2dd4bf\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"66\" rx=\"4.5\" ry=\"11\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"117\" cy=\"62\" r=\"3\" fill=\"#ffffff\"/>\n" \
        "  <polygon points=\"106,126 120,148 134,126\" fill=\"#9333ea\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"66\" cy=\"28\" r=\"4\" fill=\"#5eead4\"/><circle cx=\"174\" cy=\"28\" r=\"4\" fill=\"#5eead4\"/>\n"
    emit("game/assets/cards/card_sentry_mode.svg", svg_wrap(d, b))
}

# 23. invoke 唤起：双层冥界五芒星法阵升腾紫能与骨指尖
function art_invoke(    d, b) {
    d = "    <radialGradient id=\"bg_inv\" cx=\"50%\" cy=\"68%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7e22ce\"/><stop offset=\"55%\" stop-color=\"#230e3d\"/><stop offset=\"100%\" stop-color=\"#080510\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"col_inv\" x1=\"0%\" y1=\"100%\" x2=\"0%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#a855f7\" stop-opacity=\"0.85\"/><stop offset=\"60%\" stop-color=\"#c084fc\" stop-opacity=\"0.4\"/><stop offset=\"100%\" stop-color=\"#f5f3ff\" stop-opacity=\"0.05\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_inv)\"/>\n" \
        "  <polygon points=\"68,124 88,6 152,6 172,124\" fill=\"url(#col_inv)\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"126\" rx=\"96\" ry=\"24\" fill=\"#2e1065\" stroke=\"#d8b4fe\" stroke-width=\"3\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"126\" rx=\"72\" ry=\"16\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"120,104 164,136 84,116 156,116 76,136\" fill=\"none\" stroke=\"#f0abfc\" stroke-width=\"2.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M94,126 L88,78 L100,74 L106,122 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M114,122 L114,56 L128,56 L128,122 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M136,124 L144,74 L156,78 L148,126 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"120\" cy=\"36\" r=\"10\" fill=\"#f5f3ff\" stroke=\"#a855f7\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"90\" y1=\"48\" x2=\"90\" y2=\"20\" stroke=\"#5eead4\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"150\" y1=\"52\" x2=\"150\" y2=\"24\" stroke=\"#5eead4\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"66\" cy=\"74\" r=\"3.5\" fill=\"#e9d5ff\"/><circle cx=\"176\" cy=\"68\" r=\"4\" fill=\"#ccfbf1\"/>\n"
    emit("game/assets/cards/card_invoke.svg", svg_wrap(d, b))
}

# 24. graveblast 坟冢爆射：十字墓碑炸裂喷涌紫青冲击柱
function art_graveblast(    d, b) {
    d = "    <radialGradient id=\"bg_gb\" cx=\"50%\" cy=\"64%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0f766e\"/><stop offset=\"45%\" stop-color=\"#3b0764\"/><stop offset=\"100%\" stop-color=\"#080610\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"bl_gb\" x1=\"0%\" y1=\"100%\" x2=\"0%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ccfbf1\"/><stop offset=\"50%\" stop-color=\"#2dd4bf\"/><stop offset=\"100%\" stop-color=\"#9333ea\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_gb)\"/>\n" \
        "  <polygon points=\"96,136 58,8 182,8 144,136\" fill=\"url(#bl_gb)\" opacity=\"0.85\"/>\n" \
        "  <polygon points=\"108,136 92,10 148,10 132,136\" fill=\"#f0fdfa\" opacity=\"0.8\"/>\n" \
        "  <path d=\"M16,160 L54,132 L186,132 L224,160 Z\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <polygon points=\"66,136 54,84 86,78 96,136\" fill=\"#64748b\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"174,136 186,84 154,78 144,136\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"28,44 62,32 72,56 44,68\" fill=\"#94a3b8\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"174,34 208,44 196,68 168,54\" fill=\"#94a3b8\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"104,24 128,14 140,38 112,46\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <line x1=\"74\" y1=\"96\" x2=\"36\" y2=\"72\" stroke=\"#5eead4\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"166\" y1=\"96\" x2=\"204\" y2=\"72\" stroke=\"#c084fc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"48\" cy=\"104\" r=\"4\" fill=\"#ccfbf1\"/><circle cx=\"196\" cy=\"104\" r=\"4\" fill=\"#e9d5ff\"/>\n"
    emit("game/assets/cards/card_graveblast.svg", svg_wrap(d, b))
}

# 25. bury 埋葬：沉重巨型石棺盖轰然压下震碎地面
function art_bury(    d, b) {
    d = "    <linearGradient id=\"bg_bry\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e1b2e\"/><stop offset=\"55%\" stop-color=\"#3b1259\"/><stop offset=\"100%\" stop-color=\"#0f0a14\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"slab_bry\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#94a3b8\"/><stop offset=\"55%\" stop-color=\"#475569\"/><stop offset=\"100%\" stop-color=\"#1e293b\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_bry)\"/>\n" \
        "  <line x1=\"56\" y1=\"6\" x2=\"56\" y2=\"44\" stroke=\"#c084fc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"120\" y1=\"2\" x2=\"120\" y2=\"34\" stroke=\"#e9d5ff\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"184\" y1=\"6\" x2=\"184\" y2=\"44\" stroke=\"#c084fc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"32,148 56,118 184,118 208,148\" fill=\"#090612\" stroke=\"#7e22ce\" stroke-width=\"2.8\"/>\n" \
        "  <polygon points=\"54,54 186,54 206,96 176,128 64,128 34,96\" fill=\"url(#slab_bry)\" stroke=\"#0b0714\" stroke-width=\"3.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"70,66 170,66 186,94 164,114 76,114 54,94\" fill=\"#334155\" stroke=\"#94a3b8\" stroke-width=\"2.2\"/>\n" \
        "  <path d=\"M120,74 L120,108 M102,88 L138,88\" stroke=\"#c084fc\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"14,132 42,114 50,138 22,148\" fill=\"#64748b\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"226,132 198,114 190,138 218,148\" fill=\"#64748b\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"20,96 34,88 38,104\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"220,96 206,88 202,104\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_bury.svg", svg_wrap(d, b))
}

# 26. spur 增生：粗骨节段爆出森白新骨刺与翠绿生命脉冲
function art_spur(    d, b) {
    d = "    <radialGradient id=\"bg_spr\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#15803d\"/><stop offset=\"52%\" stop-color=\"#1a1b33\"/><stop offset=\"100%\" stop-color=\"#080710\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_spr)\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"82\" rx=\"72\" ry=\"52\" fill=\"#22c55e\" opacity=\"0.22\"/>\n" \
        "  <path d=\"M28,118 C64,100 108,82 210,50 L218,74 C118,104 72,122 36,140 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"76,94 64,46 92,86\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"112,80 116,22 136,72\" fill=\"#ffffff\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"152,66 174,20 174,60\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"106,104 114,146 130,96\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"150,90 170,136 172,82\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M46,124 C90,104 142,84 198,64\" fill=\"none\" stroke=\"#4ade80\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"120\" cy=\"54\" r=\"5\" fill=\"#bbf7d0\"/><circle cx=\"168\" cy=\"42\" r=\"4\" fill=\"#86efac\"/><circle cx=\"74\" cy=\"68\" r=\"4\" fill=\"#86efac\"/>\n"
    emit("game/assets/cards/card_spur.svg", svg_wrap(d, b))
}

# 27. times_up 大限已至：碎裂哥特午夜钟盘指向十二点爆发赤红雷电
function art_times_up(    d, b) {
    d = "    <radialGradient id=\"bg_tu\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#991b1b\"/><stop offset=\"52%\" stop-color=\"#2e0d2e\"/><stop offset=\"100%\" stop-color=\"#08040c\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"clk_tu\" cx=\"50%\" cy=\"45%\" r=\"58%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f1f5f9\"/><stop offset=\"70%\" stop-color=\"#94a3b8\"/><stop offset=\"100%\" stop-color=\"#334155\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_tu)\"/>\n" \
        "  <circle cx=\"120\" cy=\"82\" r=\"62\" fill=\"url(#clk_tu)\" stroke=\"#0b0714\" stroke-width=\"4\"/>\n" \
        "  <circle cx=\"120\" cy=\"82\" r=\"52\" fill=\"#1e1b2e\" stroke=\"#cbd5e1\" stroke-width=\"2.4\"/>\n" \
        "  <line x1=\"120\" y1=\"34\" x2=\"120\" y2=\"44\" stroke=\"#f43f5e\" stroke-width=\"4\"/>\n" \
        "  <line x1=\"120\" y1=\"120\" x2=\"120\" y2=\"130\" stroke=\"#cbd5e1\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"72\" y1=\"82\" x2=\"82\" y2=\"82\" stroke=\"#cbd5e1\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"158\" y1=\"82\" x2=\"168\" y2=\"82\" stroke=\"#cbd5e1\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"120,38 126,82 120,92 114,82\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <polyline points=\"120,82 146,56 168,52 198,24\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"3.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"120,82 96,104 72,110 42,138\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"3.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"120,82 94,58 76,46 52,22\" fill=\"none\" stroke=\"#fda4af\" stroke-width=\"2.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"120\" cy=\"82\" r=\"7\" fill=\"#f8fafc\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"112,8 120,24 128,8\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_times_up.svg", svg_wrap(d, b))
}

# 28. banshees_cry 女妖之嚎：苍白长发女妖张口尖啸爆发青白音浪
function art_banshees_cry(    d, b) {
    d = "    <radialGradient id=\"bg_bc\" cx=\"34%\" cy=\"50%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0f766e\"/><stop offset=\"50%\" stop-color=\"#2e1065\"/><stop offset=\"100%\" stop-color=\"#080612\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_bc)\"/>\n" \
        "  <path d=\"M114,50 Q148,80 114,110\" fill=\"none\" stroke=\"#ccfbf1\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M134,34 Q180,80 134,126\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M156,18 Q216,80 156,142\" fill=\"none\" stroke=\"#a855f7\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M180,8 Q242,80 180,152\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M12,32 C34,10 80,14 96,42 C104,68 94,102 104,132 C76,148 34,148 10,126 C18,96 22,62 12,32 Z\" fill=\"#312e81\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M42,36 C68,26 94,42 96,74 C98,104 78,128 54,122 C36,118 28,94 34,64 Z\" fill=\"#e2e8f0\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <ellipse cx=\"68\" cy=\"62\" rx=\"9\" ry=\"6\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"70\" cy=\"62\" r=\"3.5\" fill=\"#5eead4\"/>\n" \
        "  <ellipse cx=\"82\" cy=\"92\" rx=\"13\" ry=\"20\" fill=\"#0b0714\" stroke=\"#5eead4\" stroke-width=\"2.5\"/>\n" \
        "  <ellipse cx=\"84\" cy=\"92\" rx=\"6\" ry=\"12\" fill=\"#2dd4bf\"/>\n" \
        "  <path d=\"M16,66 Q38,54 54,48 M12,92 Q34,88 46,96\" fill=\"none\" stroke=\"#818cf8\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_banshees_cry.svg", svg_wrap(d, b))
}

# 29. grave_warden 守墓人：兜帽守墓人提青魂灯持铁锹立于墓碑林
function art_grave_warden(    d, b) {
    d = "    <linearGradient id=\"bg_gw\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e1b4b\"/><stop offset=\"55%\" stop-color=\"#111827\"/><stop offset=\"100%\" stop-color=\"#05070d\"/>\n" \
        "    </linearGradient>\n" \
        "    <radialGradient id=\"lmp_gw\" cx=\"50%\" cy=\"50%\" r=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ccfbf1\"/><stop offset=\"45%\" stop-color=\"#2dd4bf\" stop-opacity=\"0.7\"/><stop offset=\"100%\" stop-color=\"#2dd4bf\" stop-opacity=\"0\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_gw)\"/>\n" \
        "  <circle cx=\"168\" cy=\"74\" r=\"42\" fill=\"url(#lmp_gw)\"/>\n" \
        "  <path d=\"M24,142 L26,96 C26,82 54,82 54,96 L56,142 Z\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M188,144 L194,104 C196,92 220,94 220,106 L222,144 Z\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M64,158 L82,66 L108,30 L134,66 L146,158 Z\" fill=\"#1e1433\" stroke=\"#0b0714\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <ellipse cx=\"108\" cy=\"56\" rx=\"12\" ry=\"10\" fill=\"#07040d\"/>\n" \
        "  <circle cx=\"104\" cy=\"56\" r=\"2.2\" fill=\"#5eead4\"/><circle cx=\"112\" cy=\"56\" r=\"2.2\" fill=\"#5eead4\"/>\n" \
        "  <line x1=\"74\" y1=\"24\" x2=\"64\" y2=\"156\" stroke=\"#94a3b8\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"58,20 90,22 82,48 64,46\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M130,80 L168,54\" stroke=\"#4c1d95\" stroke-width=\"6\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"168\" y1=\"54\" x2=\"168\" y2=\"64\" stroke=\"#cbd5e1\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"158,64 178,64 182,88 154,88\" fill=\"#5eead4\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <circle cx=\"168\" cy=\"76\" r=\"5\" fill=\"#ffffff\"/>\n" \
        "  <rect x=\"0\" y=\"142\" width=\"240\" height=\"18\" fill=\"#0f172a\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_grave_warden.svg", svg_wrap(d, b))
}

# 30. protector 守护者：鎏金古骨奥斯提拱穹巨掌与圣骨符石环
function art_protector(    d, b) {
    d = "    <radialGradient id=\"bg_prt\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7c2d12\"/><stop offset=\"45%\" stop-color=\"#3b0764\"/><stop offset=\"100%\" stop-color=\"#0a0612\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"gld_prt\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fef08a\"/><stop offset=\"50%\" stop-color=\"#f59e0b\"/><stop offset=\"100%\" stop-color=\"#92400e\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_prt)\"/>\n" \
        "  <path d=\"M28,150 A94,94 0 0,1 212,150\" fill=\"none\" stroke=\"url(#gld_prt)\" stroke-width=\"5\"/>\n" \
        "  <path d=\"M46,150 A76,76 0 0,1 194,150\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M86,156 L92,98 L148,98 L154,156 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3.4\"/>\n" \
        "  <path d=\"M74,104 L62,56 L78,52 L90,98 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M94,96 L94,38 L112,38 L112,96 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M120,96 L128,38 L146,42 L138,96 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M146,102 L166,58 L180,66 L160,108 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"84\" y=\"114\" width=\"72\" height=\"14\" rx=\"4\" fill=\"url(#gld_prt)\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <polygon points=\"120,104 132,121 120,138 108,121\" fill=\"#a855f7\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"32,76 42,60 52,76 42,92\" fill=\"url(#gld_prt)\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <polygon points=\"188,76 198,60 208,76 198,92\" fill=\"url(#gld_prt)\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <polygon points=\"112,18 120,4 128,18 120,30\" fill=\"url(#gld_prt)\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n"
    emit("game/assets/cards/card_protector.svg", svg_wrap(d, b))
}

# 31. the_scythe 巨镰：横贯画面的死神巨大弧镰与紫红燃刃
function art_the_scythe(    d, b) {
    d = "    <radialGradient id=\"bg_scy\" cx=\"60%\" cy=\"35%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7f1d1d\"/><stop offset=\"50%\" stop-color=\"#2e0d3d\"/><stop offset=\"100%\" stop-color=\"#07040d\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"bl_scy\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f8fafc\"/><stop offset=\"45%\" stop-color=\"#cbd5e1\"/><stop offset=\"100%\" stop-color=\"#475569\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_scy)\"/>\n" \
        "  <path d=\"M24,62 C78,12 162,8 220,44 C172,34 114,42 64,92 Z\" fill=\"#f43f5e\" opacity=\"0.55\"/>\n" \
        "  <path d=\"M164,158 L194,24 L208,28 L178,158 Z\" fill=\"#451a03\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M198,28 C142,10 72,28 24,84 C70,60 132,50 190,64 Z\" fill=\"url(#bl_scy)\" stroke=\"#0b0714\" stroke-width=\"3.6\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M38,76 C84,48 136,42 186,52\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"196\" cy=\"42\" r=\"14\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"192\" cy=\"40\" r=\"2.8\" fill=\"#0b0714\"/><circle cx=\"201\" cy=\"40\" r=\"2.8\" fill=\"#0b0714\"/>\n" \
        "  <path d=\"M74,78 Q62,104 72,118 Q84,104 78,80\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M114,68 Q104,90 112,104 Q122,90 118,68\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"48\" cy=\"106\" r=\"4\" fill=\"#fda4af\"/><circle cx=\"92\" cy=\"122\" r=\"3.5\" fill=\"#c084fc\"/>\n"
    emit("game/assets/cards/card_the_scythe.svg", svg_wrap(d, b))
}

# 32. eidolon 幻景：镜面裂隙中层层叠出的三重青紫幽灵虚影
function art_eidolon(    d, b) {
    d = "    <radialGradient id=\"bg_eid\" cx=\"50%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#312e81\"/><stop offset=\"55%\" stop-color=\"#1a1033\"/><stop offset=\"100%\" stop-color=\"#07050f\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"gh_eid\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#e0f2fe\"/><stop offset=\"55%\" stop-color=\"#818cf8\"/><stop offset=\"100%\" stop-color=\"#4c1d95\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_eid)\"/>\n" \
        "  <path d=\"M34,154 L52,72 C56,42 84,38 92,72 L106,154 Z\" fill=\"#6366f1\" opacity=\"0.38\" stroke=\"#818cf8\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M134,154 L148,72 C156,38 184,42 188,72 L206,154 Z\" fill=\"#2dd4bf\" opacity=\"0.38\" stroke=\"#5eead4\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M74,156 L92,58 C98,22 142,22 148,58 L166,156 Z\" fill=\"url(#gh_eid)\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"120\" cy=\"54\" r=\"16\" fill=\"#f0fdfa\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <circle cx=\"114\" cy=\"52\" r=\"3\" fill=\"#312e81\"/><circle cx=\"126\" cy=\"52\" r=\"3\" fill=\"#312e81\"/>\n" \
        "  <circle cx=\"72\" cy=\"62\" r=\"10\" fill=\"#a5b4fc\" opacity=\"0.65\"/>\n" \
        "  <circle cx=\"168\" cy=\"62\" r=\"10\" fill=\"#99f6e4\" opacity=\"0.65\"/>\n" \
        "  <path d=\"M104,88 L120,108 L136,88 L120,76 Z\" fill=\"#ccfbf1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"24\" y1=\"30\" x2=\"216\" y2=\"30\" stroke=\"#5eead4\" stroke-width=\"1.8\" opacity=\"0.4\"/>\n" \
        "  <line x1=\"18\" y1=\"124\" x2=\"222\" y2=\"124\" stroke=\"#c084fc\" stroke-width=\"1.8\" opacity=\"0.4\"/>\n"
    emit("game/assets/cards/card_eidolon.svg", svg_wrap(d, b))
}

# 33. enfeebling_touch 弱化之触：滴落幽绿毒雾的苍白鬼指点碎赤红力盾
function art_enfeebling_touch(    d, b) {
    d = "    <radialGradient id=\"bg_et\" cx=\"58%\" cy=\"52%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#14532d\"/><stop offset=\"55%\" stop-color=\"#1e1233\"/><stop offset=\"100%\" stop-color=\"#08060f\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_et)\"/>\n" \
        "  <path d=\"M134,30 L198,42 L192,102 C186,126 168,140 152,148 C134,136 122,118 124,96 Z\" fill=\"#991b1b\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"154,38 144,68 164,84 148,116 158,142\" fill=\"none\" stroke=\"#4ade80\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"188,60 218,50 210,74\" fill=\"#dc2626\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"190,104 222,114 204,126\" fill=\"#7f1d1d\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M0,74 L58,64 L138,76 L138,88 L64,88 L46,104 L0,106 Z\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M58,88 L98,96 L94,106 L54,102 Z\" fill=\"#94a3b8\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <circle cx=\"140\" cy=\"82\" r=\"16\" fill=\"#22c55e\" opacity=\"0.5\"/>\n" \
        "  <circle cx=\"140\" cy=\"82\" r=\"7\" fill=\"#bbf7d0\"/>\n" \
        "  <path d=\"M122,94 Q116,118 122,130 Q128,118 122,94 Z\" fill=\"#4ade80\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M100,106 Q96,124 100,132 Q104,124 100,106 Z\" fill=\"#22c55e\" stroke=\"#0b0714\" stroke-width=\"1.8\"/>\n"
    emit("game/assets/cards/card_enfeebling_touch.svg", svg_wrap(d, b))
}

# 34. right_hand_hand 得力助手：佩戴金袖与宝石戒的优雅骸骨右手
function art_right_hand_hand(    d, b) {
    d = "    <radialGradient id=\"bg_rhh\" cx=\"55%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#581c87\"/><stop offset=\"55%\" stop-color=\"#1e1036\"/><stop offset=\"100%\" stop-color=\"#0a0714\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"cuf_rhh\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fde047\"/><stop offset=\"60%\" stop-color=\"#d97706\"/><stop offset=\"100%\" stop-color=\"#78350f\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_rhh)\"/>\n" \
        "  <path d=\"M0,98 L54,84 L62,126 L0,144 Z\" fill=\"#4c1d95\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <polygon points=\"46,78 72,72 82,124 56,132\" fill=\"url(#cuf_rhh)\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M74,80 L132,68 L142,104 L82,118 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M126,68 L178,42 L184,54 L132,80 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M134,78 L198,64 L200,76 L138,90 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M136,92 L192,90 L190,102 L136,104 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M128,104 L172,116 L168,126 L124,114 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <rect x=\"154\" y=\"88\" width=\"10\" height=\"16\" rx=\"3\" fill=\"url(#cuf_rhh)\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"159\" cy=\"90\" r=\"5\" fill=\"#a855f7\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"208,34 214,48 228,54 214,60 208,74 202,60 188,54 202,48\" fill=\"#f0abfc\" stroke=\"#0b0714\" stroke-width=\"1.8\"/>\n"
    emit("game/assets/cards/card_right_hand_hand.svg", svg_wrap(d, b))
}

# 35. melancholy 忧郁：细雨枯柳垂枝与凋谢暗紫玫瑰涟漪
function art_melancholy(    d, b) {
    d = "    <linearGradient id=\"bg_mel\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e293b\"/><stop offset=\"55%\" stop-color=\"#1e1b4b\"/><stop offset=\"100%\" stop-color=\"#090d1a\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_mel)\"/>\n" \
        "  <line x1=\"34\" y1=\"12\" x2=\"26\" y2=\"44\" stroke=\"#64748b\" stroke-width=\"2\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"72\" y1=\"6\" x2=\"64\" y2=\"38\" stroke=\"#94a3b8\" stroke-width=\"2\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"176\" y1=\"14\" x2=\"168\" y2=\"48\" stroke=\"#64748b\" stroke-width=\"2\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"210\" y1=\"24\" x2=\"202\" y2=\"58\" stroke=\"#94a3b8\" stroke-width=\"2\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"48\" y1=\"64\" x2=\"40\" y2=\"96\" stroke=\"#64748b\" stroke-width=\"2\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"194\" y1=\"72\" x2=\"186\" y2=\"104\" stroke=\"#64748b\" stroke-width=\"2\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M114,136 C112,92 104,54 134,42\" fill=\"none\" stroke=\"#334155\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M112,86 C94,76 82,82 88,92 C98,96 108,92 112,86 Z\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <path d=\"M134,42 C156,42 166,64 152,80 C138,94 114,82 118,62 C122,48 128,42 134,42 Z\" fill=\"#6b21a8\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M126,56 C138,52 150,62 144,72 C136,78 124,70 126,56 Z\" fill=\"#a855f7\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M154,96 Q162,106 150,112 Q144,104 154,96 Z\" fill=\"#9333ea\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"140\" rx=\"86\" ry=\"14\" fill=\"none\" stroke=\"#60a5fa\" stroke-width=\"2.2\" opacity=\"0.65\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"140\" rx=\"52\" ry=\"8\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2\" opacity=\"0.8\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"140\" rx=\"20\" ry=\"4\" fill=\"#93c5fd\" opacity=\"0.6\"/>\n"
    emit("game/assets/cards/card_melancholy.svg", svg_wrap(d, b))
}

# 36. fear 恐惧：漆黑深渊睁开三只血丝惊恐竖瞳与紧逼黑刺
function art_fear(    d, b) {
    d = "    <radialGradient id=\"bg_fr\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b0764\"/><stop offset=\"55%\" stop-color=\"#12061c\"/><stop offset=\"100%\" stop-color=\"#030206\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_fr)\"/>\n" \
        "  <polygon points=\"0,0 44,44 0,34\" fill=\"#05030a\" stroke=\"#7e22ce\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"240,0 196,44 240,34\" fill=\"#05030a\" stroke=\"#7e22ce\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"0,160 48,118 12,160\" fill=\"#05030a\" stroke=\"#7e22ce\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"240,160 192,118 228,160\" fill=\"#05030a\" stroke=\"#7e22ce\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M60,84 Q120,34 180,84 Q120,134 60,84 Z\" fill=\"#fef2f2\" stroke=\"#0b0714\" stroke-width=\"3.6\"/>\n" \
        "  <circle cx=\"120\" cy=\"84\" r=\"24\" fill=\"#dc2626\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"84\" rx=\"6\" ry=\"20\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"116\" cy=\"76\" r=\"4\" fill=\"#ffffff\"/>\n" \
        "  <path d=\"M28,44 Q60,26 92,44 Q60,62 28,44 Z\" fill=\"#e2e8f0\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"60\" cy=\"44\" r=\"9\" fill=\"#9333ea\"/><ellipse cx=\"60\" cy=\"44\" rx=\"3\" ry=\"8\" fill=\"#0b0714\"/>\n" \
        "  <path d=\"M148,124 Q180,106 212,124 Q180,142 148,124 Z\" fill=\"#e2e8f0\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"180\" cy=\"124\" r=\"9\" fill=\"#9333ea\"/><ellipse cx=\"180\" cy=\"124\" rx=\"3\" ry=\"8\" fill=\"#0b0714\"/>\n" \
        "  <line x1=\"74\" y1=\"84\" x2=\"92\" y2=\"80\" stroke=\"#ef4444\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"166\" y1=\"84\" x2=\"148\" y2=\"88\" stroke=\"#ef4444\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_fear.svg", svg_wrap(d, b))
}

# 37. poke 戳击：奥斯提骨手握拳唯独笔直伸出食指猛戳爆点
function art_poke(    d, b) {
    d = "    <linearGradient id=\"bg_pk\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a1033\"/><stop offset=\"65%\" stop-color=\"#3b126b\"/><stop offset=\"100%\" stop-color=\"#164e63\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_pk)\"/>\n" \
        "  <circle cx=\"196\" cy=\"72\" r=\"34\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"3\" opacity=\"0.65\"/>\n" \
        "  <circle cx=\"196\" cy=\"72\" r=\"20\" fill=\"none\" stroke=\"#f5f3ff\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"24\" y1=\"52\" x2=\"104\" y2=\"52\" stroke=\"#c084fc\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"16\" y1=\"104\" x2=\"90\" y2=\"104\" stroke=\"#5eead4\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <rect x=\"14\" y=\"68\" width=\"54\" height=\"32\" rx=\"6\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M62,62 L114,58 L120,104 L62,108 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <rect x=\"112\" y=\"62\" width=\"76\" height=\"18\" rx=\"7\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <line x1=\"140\" y1=\"62\" x2=\"140\" y2=\"80\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"164\" y1=\"62\" x2=\"164\" y2=\"80\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <rect x=\"102\" y=\"82\" width=\"24\" height=\"12\" rx=\"4\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <rect x=\"98\" y=\"94\" width=\"22\" height=\"12\" rx=\"4\" fill=\"#cfc5ae\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"196,42 204,64 226,72 204,80 196,102 188,80 176,72 188,64\" fill=\"#ccfbf1\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n"
    emit("game/assets/cards/card_poke.svg", svg_wrap(d, b))
}

# 38. delay 拖延：冰蓝幽灵锁链死死缠绕停滞的复古怀表
function art_delay(    d, b) {
    d = "    <radialGradient id=\"bg_dly\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e3a8a\"/><stop offset=\"55%\" stop-color=\"#171636\"/><stop offset=\"100%\" stop-color=\"#070812\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dly)\"/>\n" \
        "  <circle cx=\"120\" cy=\"24\" r=\"10\" fill=\"none\" stroke=\"#94a3b8\" stroke-width=\"4\"/>\n" \
        "  <rect x=\"110\" y=\"30\" width=\"20\" height=\"10\" rx=\"3\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"120\" cy=\"88\" r=\"50\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"3.8\"/>\n" \
        "  <circle cx=\"120\" cy=\"88\" r=\"40\" fill=\"#e0f2fe\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <line x1=\"120\" y1=\"88\" x2=\"120\" y2=\"58\" stroke=\"#1e293b\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"120\" y1=\"88\" x2=\"144\" y2=\"96\" stroke=\"#1e293b\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"120\" cy=\"88\" r=\"5\" fill=\"#3b82f6\"/>\n" \
        "  <path d=\"M26,48 Q120,88 214,128\" fill=\"none\" stroke=\"#38bdf8\" stroke-width=\"8\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M26,48 Q120,88 214,128\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M26,128 Q120,88 214,48\" fill=\"none\" stroke=\"#a855f7\" stroke-width=\"8\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M26,128 Q120,88 214,48\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"66\" cy=\"64\" r=\"5\" fill=\"#e0f2fe\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"174\" cy=\"64\" r=\"5\" fill=\"#f5d0fe\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"66\" cy=\"112\" r=\"5\" fill=\"#f5d0fe\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"174\" cy=\"112\" r=\"5\" fill=\"#e0f2fe\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_delay.svg", svg_wrap(d, b))
}

# 39. dirge 挽歌：骸骨长笛吹奏发光冥紫乐谱与骷髅音符
function art_dirge(    d, b) {
    d = "    <linearGradient id=\"bg_drg\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e1038\"/><stop offset=\"55%\" stop-color=\"#31105c\"/><stop offset=\"100%\" stop-color=\"#0a1a29\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_drg)\"/>\n" \
        "  <path d=\"M16,66 Q76,24 136,56 Q188,82 228,36\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2.5\" opacity=\"0.75\"/>\n" \
        "  <path d=\"M16,78 Q76,36 136,68 Q188,94 228,48\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"2.2\" opacity=\"0.75\"/>\n" \
        "  <path d=\"M16,90 Q76,48 136,80 Q188,106 228,60\" fill=\"none\" stroke=\"#a855f7\" stroke-width=\"2\" opacity=\"0.65\"/>\n" \
        "  <circle cx=\"68\" cy=\"42\" r=\"9\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <line x1=\"76\" y1=\"42\" x2=\"76\" y2=\"16\" stroke=\"#f5f0e1\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M76,16 L96,22 L96,30 L76,24 Z\" fill=\"#5eead4\" stroke=\"#0b0714\" stroke-width=\"1.8\"/>\n" \
        "  <circle cx=\"144\" cy=\"62\" r=\"9\" fill=\"#e9d5ff\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <line x1=\"152\" y1=\"62\" x2=\"152\" y2=\"32\" stroke=\"#e9d5ff\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"184\" cy=\"54\" r=\"8\" fill=\"#ccfbf1\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <line x1=\"191\" y1=\"54\" x2=\"191\" y2=\"24\" stroke=\"#ccfbf1\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"152\" y1=\"32\" x2=\"191\" y2=\"24\" stroke=\"#c084fc\" stroke-width=\"4\"/>\n" \
        "  <path d=\"M24,136 L208,92 L214,108 L30,150 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"74\" cy=\"132\" r=\"3.5\" fill=\"#0b0714\"/><circle cx=\"98\" cy=\"126\" r=\"3.5\" fill=\"#0b0714\"/><circle cx=\"122\" cy=\"120\" r=\"3.5\" fill=\"#0b0714\"/><circle cx=\"146\" cy=\"114\" r=\"3.5\" fill=\"#0b0714\"/>\n"
    emit("game/assets/cards/card_dirge.svg", svg_wrap(d, b))
}

# 40. capture_spirit 捕捉灵魂：雕花铁骨提灯张口吸入三团逃窜青魂
function art_capture_spirit(    d, b) {
    d = "    <radialGradient id=\"bg_cs\" cx=\"38%\" cy=\"55%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0f766e\"/><stop offset=\"52%\" stop-color=\"#1a1333\"/><stop offset=\"100%\" stop-color=\"#07050e\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_cs)\"/>\n" \
        "  <path d=\"M114,88 C150,70 184,38 214,28 C196,62 162,84 114,96 Z\" fill=\"#5eead4\" opacity=\"0.55\"/>\n" \
        "  <path d=\"M114,92 C154,90 192,86 226,96 C192,106 156,104 114,100 Z\" fill=\"#2dd4bf\" opacity=\"0.55\"/>\n" \
        "  <path d=\"M114,96 C148,116 184,132 214,142 C178,140 144,126 114,104 Z\" fill=\"#a855f7\" opacity=\"0.55\"/>\n" \
        "  <path d=\"M52,32 C52,16 88,16 88,32\" fill=\"none\" stroke=\"#94a3b8\" stroke-width=\"4\"/>\n" \
        "  <polygon points=\"42,46 98,46 86,32 54,32\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"46,46 94,46 100,126 40,126\" fill=\"#1e293b\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"54,54 86,54 90,118 50,118\" fill=\"#5eead4\" opacity=\"0.85\"/>\n" \
        "  <polygon points=\"36,126 104,126 96,142 44,142\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"94,54 122,42 122,126 98,118\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"196\" cy=\"38\" r=\"10\" fill=\"#ccfbf1\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <circle cx=\"208\" cy=\"96\" r=\"9\" fill=\"#99f6e4\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <circle cx=\"188\" cy=\"132\" r=\"8\" fill=\"#e9d5ff\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <circle cx=\"70\" cy=\"86\" r=\"10\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_capture_spirit.svg", svg_wrap(d, b))
}

# 41. debilitate 摧残：双铁钉毒刺穿透碎裂胸甲渗出紫绿毒液
function art_debilitate(    d, b) {
    d = "    <radialGradient id=\"bg_deb\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#581c87\"/><stop offset=\"55%\" stop-color=\"#1a1426\"/><stop offset=\"100%\" stop-color=\"#07060d\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_deb)\"/>\n" \
        "  <polygon points=\"66,34 174,34 188,78 164,136 120,148 76,136 52,78\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"3.6\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"120,34 112,68 130,90 114,122 124,146\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"4\"/>\n" \
        "  <polyline points=\"64,76 112,72 178,94\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"3.5\"/>\n" \
        "  <polygon points=\"24,22 36,14 148,96 138,106\" fill=\"#e2e8f0\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"216,22 204,14 92,96 102,106\" fill=\"#e2e8f0\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"120\" cy=\"84\" r=\"16\" fill=\"#a855f7\" opacity=\"0.75\"/>\n" \
        "  <path d=\"M114,94 Q108,122 114,138 Q122,122 114,94 Z\" fill=\"#4ade80\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M132,96 Q128,118 134,130 Q140,118 132,96 Z\" fill=\"#22c55e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"44,120 62,114 58,132\" fill=\"#64748b\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"196,120 178,114 182,132\" fill=\"#64748b\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_debilitate.svg", svg_wrap(d, b))
}

# 42. sow 播种：枯手挥洒紫红灾厄火种于焦土萌发骨刺幼芽
function art_sow(    d, b) {
    d = "    <linearGradient id=\"bg_sow\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#2e0d3d\"/><stop offset=\"55%\" stop-color=\"#1a1026\"/><stop offset=\"100%\" stop-color=\"#120c14\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sow)\"/>\n" \
        "  <path d=\"M0,126 Q64,114 120,124 Q176,134 240,120 L240,160 L0,160 Z\" fill=\"#261c2e\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M12,26 L78,34 L106,54 L94,64 L66,52 L44,64 L10,54 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M94,58 C126,64 152,82 178,114\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"2.5\" opacity=\"0.65\"/>\n" \
        "  <path d=\"M86,64 C110,78 124,96 134,122\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2.5\" opacity=\"0.65\"/>\n" \
        "  <ellipse cx=\"116\" cy=\"72\" rx=\"5\" ry=\"7\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <ellipse cx=\"144\" cy=\"84\" rx=\"5\" ry=\"7\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <ellipse cx=\"168\" cy=\"98\" rx=\"5\" ry=\"7\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"68,128 74,98 84,128\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"126,128 134,94 144,128\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"182,126 194,90 202,126\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"134\" cy=\"102\" r=\"4\" fill=\"#f43f5e\"/><circle cx=\"192\" cy=\"98\" r=\"4\" fill=\"#c084fc\"/>\n"
    emit("game/assets/cards/card_sow.svg", svg_wrap(d, b))
}

# 43. reap 收割：三道银紫弯镰弧光横扫枯萎幽魂麦穗
function art_reap(    d, b) {
    d = "    <radialGradient id=\"bg_rp\" cx=\"55%\" cy=\"42%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#581c87\"/><stop offset=\"55%\" stop-color=\"#1a0d2e\"/><stop offset=\"100%\" stop-color=\"#07050d\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sw_rp\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7e22ce\"/><stop offset=\"55%\" stop-color=\"#e9d5ff\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_rp)\"/>\n" \
        "  <path d=\"M64,154 Q70,118 76,92 M104,154 Q112,116 118,88 M148,154 Q156,118 164,90 M184,154 Q192,122 198,96\" fill=\"none\" stroke=\"#a8a29e\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M88,68 L104,34 M134,62 L154,28 M176,66 L198,36\" fill=\"none\" stroke=\"#e7e5e4\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <ellipse cx=\"104\" cy=\"32\" rx=\"6\" ry=\"12\" fill=\"#fde68a\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <ellipse cx=\"154\" cy=\"26\" rx=\"6\" ry=\"12\" fill=\"#fde68a\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <ellipse cx=\"198\" cy=\"34\" rx=\"6\" ry=\"12\" fill=\"#fde68a\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M16,96 C78,66 156,64 226,84 C162,84 88,88 22,112 Z\" fill=\"url(#sw_rp)\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M28,72 C88,46 158,48 218,64 C160,64 94,64 34,84 Z\" fill=\"#c084fc\" opacity=\"0.8\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <path d=\"M36,118 C96,94 162,96 214,108 C160,108 98,108 42,128 Z\" fill=\"#9333ea\" opacity=\"0.75\"/>\n"
    emit("game/assets/cards/card_reap.svg", svg_wrap(d, b))
}

# 44. no_escape 无处可逃：四面合围的铁棘紫黑荆棘牢笼困住微光
function art_no_escape(    d, b) {
    d = "    <radialGradient id=\"bg_ne\" cx=\"50%\" cy=\"50%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7f1d1d\"/><stop offset=\"45%\" stop-color=\"#2e0d3d\"/><stop offset=\"100%\" stop-color=\"#07040c\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_ne)\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"18\" fill=\"#f8fafc\" opacity=\"0.85\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"10\" fill=\"#5eead4\"/>\n" \
        "  <rect x=\"48\" y=\"8\" width=\"10\" height=\"144\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <rect x=\"84\" y=\"8\" width=\"10\" height=\"144\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <rect x=\"146\" y=\"8\" width=\"10\" height=\"144\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <rect x=\"182\" y=\"8\" width=\"10\" height=\"144\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M0,36 Q60,54 120,42 Q180,30 240,48\" fill=\"none\" stroke=\"#9333ea\" stroke-width=\"5.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M0,124 Q60,106 120,118 Q180,130 240,112\" fill=\"none\" stroke=\"#9333ea\" stroke-width=\"5.5\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"68,46 80,62 62,58\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"172,40 160,58 178,54\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"68,114 82,98 62,102\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"172,120 158,102 178,106\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"112,18 120,38 128,18\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <polygon points=\"112,142 120,122 128,142\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n"
    emit("game/assets/cards/card_no_escape.svg", svg_wrap(d, b))
}

# 45. end_of_days 末日降临：血色裂天坠落黑暗灾厄巨碑与龟裂大地
function art_end_of_days(    d, b) {
    d = "    <linearGradient id=\"bg_eod\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#991b1b\"/><stop offset=\"52%\" stop-color=\"#3b0764\"/><stop offset=\"100%\" stop-color=\"#09040d\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"met_eod\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f43f5e\"/><stop offset=\"55%\" stop-color=\"#7e22ce\"/><stop offset=\"100%\" stop-color=\"#1e1b2e\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_eod)\"/>\n" \
        "  <path d=\"M0,26 Q64,10 120,24 Q176,38 240,16 L240,42 Q178,60 120,46 Q62,32 0,48 Z\" fill=\"#f43f5e\" opacity=\"0.45\"/>\n" \
        "  <polygon points=\"104,0 136,0 162,74 120,126 78,74\" fill=\"url(#met_eod)\" stroke=\"#0b0714\" stroke-width=\"3.6\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"120,18 144,72 120,114 96,72\" fill=\"#1e1033\" stroke=\"#f43f5e\" stroke-width=\"2.2\"/>\n" \
        "  <polygon points=\"22,10 56,56 38,62 12,18\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"218,12 184,58 202,64 228,20\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M0,126 L74,122 L120,136 L166,122 L240,126 L240,160 L0,160 Z\" fill=\"#140a1f\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <polyline points=\"74,122 96,144 82,160\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"3.5\"/>\n" \
        "  <polyline points=\"166,122 144,144 158,160\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"3.5\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"128\" rx=\"58\" ry=\"12\" fill=\"#f43f5e\" opacity=\"0.55\"/>\n" \
        "  <circle cx=\"120\" cy=\"72\" r=\"10\" fill=\"#fef08a\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n"
    emit("game/assets/cards/card_end_of_days.svg", svg_wrap(d, b))
}

# 46. afterlife 来生：云雾之上洞开的拱形冥界彼岸光门与骨手
function art_afterlife(    d, b) {
    d = "    <radialGradient id=\"bg_al\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0d9488\"/><stop offset=\"52%\" stop-color=\"#2e1065\"/><stop offset=\"100%\" stop-color=\"#080612\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"lt_al\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"65%\" stop-color=\"#99f6e4\"/><stop offset=\"100%\" stop-color=\"#a855f7\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_al)\"/>\n" \
        "  <path d=\"M68,144 L68,72 A52,52 0 0,1 172,72 L172,144 Z\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"3.6\"/>\n" \
        "  <path d=\"M82,144 L82,74 A38,38 0 0,1 158,74 L158,144 Z\" fill=\"url(#lt_al)\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <polygon points=\"86,144 48,160 192,160 154,144\" fill=\"#5eead4\" opacity=\"0.45\"/>\n" \
        "  <path d=\"M104,136 L112,92 L128,92 L136,136 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M106,94 L94,66 L104,62 L114,90 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M114,90 L114,56 L126,56 L126,90 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M126,90 L138,62 L148,68 L134,94 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <ellipse cx=\"48\" cy=\"144\" rx=\"38\" ry=\"16\" fill=\"#312e81\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <ellipse cx=\"192\" cy=\"144\" rx=\"38\" ry=\"16\" fill=\"#312e81\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"120\" cy=\"12\" r=\"6\" fill=\"#ccfbf1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_afterlife.svg", svg_wrap(d, b))
}

# 47. eradicate 根除：黑树连根被多道紫白激光彻底劈碎拔除
function art_eradicate(    d, b) {
    d = "    <radialGradient id=\"bg_erd\" cx=\"50%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7e22ce\"/><stop offset=\"55%\" stop-color=\"#230c36\"/><stop offset=\"100%\" stop-color=\"#07040c\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_erd)\"/>\n" \
        "  <path d=\"M104,24 L112,92 L72,118 L40,148 L66,136 L98,116 L96,154 L118,124 L138,154 L142,116 L176,138 L200,148 L166,118 L128,92 L136,24 Z\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"32,8 52,4 216,138 196,148\" fill=\"#f0abfc\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"208,8 188,4 24,138 44,148\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"112,0 128,0 124,160 116,160\" fill=\"#ffffff\" stroke=\"#a855f7\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"76,56 96,48 92,72\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <polygon points=\"164,56 144,48 148,72\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <circle cx=\"120\" cy=\"82\" r=\"18\" fill=\"#ffffff\" stroke=\"#f43f5e\" stroke-width=\"3.5\"/>\n" \
        "  <circle cx=\"60\" cy=\"92\" r=\"4\" fill=\"#f5d0fe\"/><circle cx=\"180\" cy=\"92\" r=\"4\" fill=\"#f5d0fe\"/>\n"
    emit("game/assets/cards/card_eradicate.svg", svg_wrap(d, b))
}

# 48. squeeze 榨取：奥斯提五指死死攥碎发光暗红能量核
function art_squeeze(    d, b) {
    d = "    <radialGradient id=\"bg_sqz\" cx=\"50%\" cy=\"46%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#991b1b\"/><stop offset=\"52%\" stop-color=\"#2e0d3d\"/><stop offset=\"100%\" stop-color=\"#08040e\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"orb_sqz\" cx=\"45%\" cy=\"45%\" r=\"55%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fef08a\"/><stop offset=\"50%\" stop-color=\"#ef4444\"/><stop offset=\"100%\" stop-color=\"#7f1d1d\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sqz)\"/>\n" \
        "  <circle cx=\"120\" cy=\"74\" r=\"38\" fill=\"url(#orb_sqz)\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <polyline points=\"104,50 118,70 108,88 126,102\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M94,158 L98,118 L142,118 L146,158 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M76,120 C72,96 86,84 120,84 C154,84 168,96 164,120 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M74,94 C64,66 78,42 104,44 L106,58 C88,58 84,72 90,92 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M166,94 C176,66 162,42 136,44 L134,58 C152,58 156,72 150,92 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M98,94 L96,62 L110,62 L112,94 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M128,94 L130,62 L144,62 L142,94 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M52,32 Q74,48 84,56 M188,32 Q166,48 156,56 M120,12 L120,34\" stroke=\"#fca5a5\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"56\" cy=\"24\" r=\"4.5\" fill=\"#f43f5e\"/><circle cx=\"184\" cy=\"24\" r=\"4.5\" fill=\"#f43f5e\"/><circle cx=\"120\" cy=\"10\" r=\"4\" fill=\"#fef08a\"/>\n"
    emit("game/assets/cards/card_squeeze.svg", svg_wrap(d, b))
}

# 49. danse_macabre 死亡之舞：圆月下双骷髅优雅共舞与紫光舞弧
function art_danse_macabre(    d, b) {
    d = "    <radialGradient id=\"bg_dm\" cx=\"50%\" cy=\"36%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#581c87\"/><stop offset=\"55%\" stop-color=\"#1a1033\"/><stop offset=\"100%\" stop-color=\"#07050f\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dm)\"/>\n" \
        "  <circle cx=\"120\" cy=\"46\" r=\"36\" fill=\"#f3e8ff\" opacity=\"0.85\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"138\" rx=\"86\" ry=\"16\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"3\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"138\" rx=\"56\" ry=\"9\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"84\" cy=\"54\" r=\"11\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M84,66 L80,104 L64,136 M80,104 L94,134 M82,74 L118,80 M82,74 L58,64\" fill=\"none\" stroke=\"#f5f0e1\" stroke-width=\"5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"156\" cy=\"58\" r=\"11\" fill=\"#e9d5ff\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M156,70 L160,106 L144,134 M160,106 L178,136 M158,78 L118,80 M158,78 L184,60\" fill=\"none\" stroke=\"#e9d5ff\" stroke-width=\"5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M70,74 L94,74 L90,94 L74,94 Z\" fill=\"#4c1d95\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <polygon points=\"144,104 176,104 184,126 136,126\" fill=\"#7e22ce\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <rect x=\"74\" y=\"34\" width=\"20\" height=\"12\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"68\" y1=\"46\" x2=\"100\" y2=\"46\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n"
    emit("game/assets/cards/card_danse_macabre.svg", svg_wrap(d, b))
}

# 50. deaths_door 死亡之门：阴森黑铁双开骷髅大门透出刺目紫红缝光
function art_deaths_door(    d, b) {
    d = "    <radialGradient id=\"bg_dd\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#991b1b\"/><stop offset=\"50%\" stop-color=\"#230b2e\"/><stop offset=\"100%\" stop-color=\"#07040c\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"slit_dd\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"50%\" stop-color=\"#f43f5e\"/><stop offset=\"100%\" stop-color=\"#9333ea\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dd)\"/>\n" \
        "  <path d=\"M46,156 L46,56 C46,16 194,16 194,56 L194,156 Z\" fill=\"#1e293b\" stroke=\"#0b0714\" stroke-width=\"4\"/>\n" \
        "  <path d=\"M56,156 L56,58 C56,34 108,28 112,28 L112,156 Z\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M184,156 L184,58 C184,34 132,28 128,28 L128,156 Z\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <polygon points=\"112,28 128,28 134,156 106,156\" fill=\"url(#slit_dd)\"/>\n" \
        "  <polygon points=\"106,156 54,160 186,160 134,156\" fill=\"#f43f5e\" opacity=\"0.65\"/>\n" \
        "  <circle cx=\"92\" cy=\"94\" r=\"10\" fill=\"none\" stroke=\"#cbd5e1\" stroke-width=\"3.5\"/>\n" \
        "  <circle cx=\"148\" cy=\"94\" r=\"10\" fill=\"none\" stroke=\"#cbd5e1\" stroke-width=\"3.5\"/>\n" \
        "  <rect x=\"64\" y=\"58\" width=\"38\" height=\"12\" rx=\"2\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <rect x=\"138\" y=\"58\" width=\"38\" height=\"12\" rx=\"2\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <rect x=\"64\" y=\"122\" width=\"38\" height=\"12\" rx=\"2\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <rect x=\"138\" y=\"122\" width=\"38\" height=\"12\" rx=\"2\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_deaths_door.svg", svg_wrap(d, b))
}

# 51. deathbringer 死亡使者：展翼黑袍死神使者散布暗紫瘟疫黑雾
function art_deathbringer(    d, b) {
    d = "    <radialGradient id=\"bg_dbr\" cx=\"50%\" cy=\"35%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#6b21a8\"/><stop offset=\"55%\" stop-color=\"#1a0a29\"/><stop offset=\"100%\" stop-color=\"#05030a\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dbr)\"/>\n" \
        "  <path d=\"M120,64 C78,18 28,22 8,54 C36,64 56,82 32,108 C64,104 92,94 110,82 Z\" fill=\"#2e1065\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M120,64 C162,18 212,22 232,54 C204,64 184,82 208,108 C176,104 148,94 130,82 Z\" fill=\"#2e1065\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M114,66 C82,34 46,38 26,56 M126,66 C158,34 194,38 214,56\" fill=\"none\" stroke=\"#e8e0cf\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M94,148 L104,58 L120,26 L136,58 L146,148 L128,134 L120,148 L112,134 Z\" fill=\"#180d29\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"54\" rx=\"11\" ry=\"12\" fill=\"#07040d\"/>\n" \
        "  <circle cx=\"115\" cy=\"52\" r=\"3\" fill=\"#f43f5e\"/><circle cx=\"125\" cy=\"52\" r=\"3\" fill=\"#f43f5e\"/>\n" \
        "  <ellipse cx=\"56\" cy=\"138\" rx=\"42\" ry=\"18\" fill=\"#7e22ce\" opacity=\"0.5\"/>\n" \
        "  <ellipse cx=\"184\" cy=\"138\" rx=\"42\" ry=\"18\" fill=\"#7e22ce\" opacity=\"0.5\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"148\" rx=\"58\" ry=\"16\" fill=\"#9333ea\" opacity=\"0.55\"/>\n"
    emit("game/assets/cards/card_deathbringer.svg", svg_wrap(d, b))
}

# 52. death_march 死亡行军：血色残阳下沿山脊列阵行军的骷髅长矛兵
function art_death_march(    d, b) {
    d = "    <linearGradient id=\"bg_dmc\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#991b1b\"/><stop offset=\"55%\" stop-color=\"#4c1d95\"/><stop offset=\"100%\" stop-color=\"#0b0714\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dmc)\"/>\n" \
        "  <circle cx=\"184\" cy=\"52\" r=\"32\" fill=\"#fca5a5\" opacity=\"0.78\"/>\n" \
        "  <path d=\"M0,126 L240,112 L240,160 L0,160 Z\" fill=\"#0f081c\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"46\" y1=\"30\" x2=\"36\" y2=\"128\" stroke=\"#e8e0cf\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"96\" y1=\"24\" x2=\"86\" y2=\"124\" stroke=\"#e8e0cf\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"146\" y1=\"20\" x2=\"136\" y2=\"120\" stroke=\"#e8e0cf\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"196\" y1=\"16\" x2=\"186\" y2=\"116\" stroke=\"#e8e0cf\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M46,30 L74,38 L66,52 L44,48 Z\" fill=\"#7e22ce\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"56\" cy=\"78\" r=\"9\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M46,126 L56,88 L68,126 Z\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"106\" cy=\"74\" r=\"9\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M96,124 L106,84 L118,124 Z\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"156\" cy=\"70\" r=\"9\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M146,120 L156,80 L168,120 Z\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"204\" cy=\"68\" r=\"8.5\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M194,116 L204,78 L216,116 Z\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_death_march.svg", svg_wrap(d, b))
}

# 53. reaper_form 死神形态：骸骨尖角王冠死神正面凝视与镰刃光翼
function art_reaper_form(    d, b) {
    d = "    <radialGradient id=\"bg_rf\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#9333ea\"/><stop offset=\"50%\" stop-color=\"#2e0d3d\"/><stop offset=\"100%\" stop-color=\"#06030b\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_rf)\"/>\n" \
        "  <path d=\"M80,92 C36,68 18,32 14,12 C48,30 74,48 92,74 Z\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M160,92 C204,68 222,32 226,12 C192,30 166,48 148,74 Z\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M62,158 L84,96 L120,82 L156,96 L178,158 Z\" fill=\"#1e1033\" stroke=\"#0b0714\" stroke-width=\"3.6\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M86,62 C86,32 154,32 154,62 C154,84 138,104 120,106 C102,104 86,84 86,62 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.4\"/>\n" \
        "  <polygon points=\"86,44 74,14 102,34 120,8 138,34 166,14 154,44\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"96,62 114,68 102,76\" fill=\"#0b0714\"/>\n" \
        "  <polygon points=\"144,62 126,68 138,76\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"105\" cy=\"68\" r=\"4\" fill=\"#f43f5e\"/><circle cx=\"135\" cy=\"68\" r=\"4\" fill=\"#f43f5e\"/>\n" \
        "  <polygon points=\"120,76 115,86 125,86\" fill=\"#0b0714\"/>\n" \
        "  <line x1=\"108\" y1=\"96\" x2=\"132\" y2=\"96\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"120,112 134,132 120,152 106,132\" fill=\"#a855f7\" stroke=\"#f5f3ff\" stroke-width=\"2.4\"/>\n"
    emit("game/assets/cards/card_reaper_form.svg", svg_wrap(d, b))
}

# 54. reanimate 死者苏生：幽绿紫电劈落祭坛巨骨手电光缠绕苏醒
function art_reanimate(    d, b) {
    d = "    <radialGradient id=\"bg_rea\" cx=\"50%\" cy=\"42%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#15803d\"/><stop offset=\"50%\" stop-color=\"#2e1065\"/><stop offset=\"100%\" stop-color=\"#07050f\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_rea)\"/>\n" \
        "  <polygon points=\"116,0 138,0 120,46 144,48 104,104 118,58 96,56\" fill=\"#bbf7d0\" stroke=\"#22c55e\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"48,14 78,52 64,64 96,94\" fill=\"none\" stroke=\"#4ade80\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <polyline points=\"192,14 162,52 176,64 144,94\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"32,158 58,128 182,128 208,158\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M94,134 L98,94 L142,94 L146,134 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M86,98 L72,62 L84,58 L98,92 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M104,94 L104,48 L118,48 L118,94 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M124,94 L132,52 L146,56 L138,94 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M144,100 L166,70 L176,78 L154,108 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"120\" cy=\"106\" r=\"10\" fill=\"#4ade80\" stroke=\"#ffffff\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_reanimate.svg", svg_wrap(d, b))
}

# 55. cleanse 洁净：圣洁银青光柱垂直冲刷净化黑紫污秽烟尘
function art_cleanse(    d, b) {
    d = "    <linearGradient id=\"bg_cln\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#134e4a\"/><stop offset=\"55%\" stop-color=\"#1e1b4b\"/><stop offset=\"100%\" stop-color=\"#0b0714\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"ray_cln\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"65%\" stop-color=\"#99f6e4\"/><stop offset=\"100%\" stop-color=\"#5eead4\" stop-opacity=\"0.2\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_cln)\"/>\n" \
        "  <polygon points=\"86,0 154,0 174,160 66,160\" fill=\"url(#ray_cln)\" opacity=\"0.85\"/>\n" \
        "  <polygon points=\"104,0 136,0 144,160 96,160\" fill=\"#ffffff\" opacity=\"0.7\"/>\n" \
        "  <circle cx=\"42\" cy=\"126\" r=\"28\" fill=\"#2e1065\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"26\" cy=\"104\" r=\"18\" fill=\"#4c1d95\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"198\" cy=\"126\" r=\"28\" fill=\"#2e1065\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"214\" cy=\"104\" r=\"18\" fill=\"#4c1d95\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"120,42 132,74 164,86 132,98 120,130 108,98 76,86 108,74\" fill=\"#f0fdfa\" stroke=\"#0d9488\" stroke-width=\"2.6\"/>\n" \
        "  <circle cx=\"74\" cy=\"44\" r=\"4\" fill=\"#ccfbf1\"/><circle cx=\"168\" cy=\"48\" r=\"4.5\" fill=\"#ccfbf1\"/><circle cx=\"120\" cy=\"24\" r=\"3.5\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_cleanse.svg", svg_wrap(d, b))
}

# 56. dredge 清淤：骨手从漆黑泥沼捞起三张发光古老卡牌
function art_dredge(    d, b) {
    d = "    <linearGradient id=\"bg_drd\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e1b3a\"/><stop offset=\"55%\" stop-color=\"#162a2c\"/><stop offset=\"100%\" stop-color=\"#070b0d\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_drd)\"/>\n" \
        "  <polygon points=\"54,28 92,22 98,74 60,80\" fill=\"#c4b5fd\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"102,16 140,16 140,70 102,70\" fill=\"#5eead4\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"148,22 186,28 180,80 142,74\" fill=\"#f0abfc\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M104,132 L108,84 L132,84 L136,132 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M96,86 L72,64 L82,56 L108,76 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M114,84 L114,52 L126,52 L126,84 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M134,86 L158,64 L168,72 L144,94 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M0,118 Q56,104 120,118 Q184,132 240,116 L240,160 L0,160 Z\" fill=\"#132a24\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <ellipse cx=\"68\" cy=\"134\" rx=\"16\" ry=\"6\" fill=\"#2dd4bf\" opacity=\"0.4\"/>\n" \
        "  <ellipse cx=\"172\" cy=\"136\" rx=\"18\" ry=\"6\" fill=\"#2dd4bf\" opacity=\"0.4\"/>\n" \
        "  <circle cx=\"120\" cy=\"42\" r=\"6\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_dredge.svg", svg_wrap(d, b))
}

# 57. oblivion 湮灭：中心深邃紫黑奇点漩涡撕裂星辰与骨片
function art_oblivion(    d, b) {
    d = "    <radialGradient id=\"bg_obl\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7e22ce\"/><stop offset=\"45%\" stop-color=\"#1e0a36\"/><stop offset=\"100%\" stop-color=\"#030208\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_obl)\"/>\n" \
        "  <path d=\"M30,36 C82,12 162,16 196,58 C218,86 194,134 146,144 C94,154 44,126 42,84 C40,54 78,34 114,40\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M212,124 C160,148 78,144 44,102 C22,74 46,26 94,16 C146,6 196,34 198,76\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"3\" opacity=\"0.8\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"36\" fill=\"#05020a\" stroke=\"#e9d5ff\" stroke-width=\"3.5\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"26\" fill=\"#000000\" stroke=\"#9333ea\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"32,62 56,56 48,74\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"208,98 184,104 192,86\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"152,22 168,34 148,38\" fill=\"#f5d0fe\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"66\" cy=\"124\" r=\"3.5\" fill=\"#5eead4\"/><circle cx=\"178\" cy=\"38\" r=\"4\" fill=\"#fda4af\"/>\n"
    emit("game/assets/cards/card_oblivion.svg", svg_wrap(d, b))
}

# 58. spirit_of_ash 灰烬之灵：余烬炭堆升起飘散灰白人形灵体与青烟
function art_spirit_of_ash(    d, b) {
    d = "    <radialGradient id=\"bg_soa\" cx=\"50%\" cy=\"68%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7c2d12\"/><stop offset=\"45%\" stop-color=\"#1e1b2e\"/><stop offset=\"100%\" stop-color=\"#08070d\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"ash_soa\" x1=\"0%\" y1=\"100%\" x2=\"0%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#475569\"/><stop offset=\"55%\" stop-color=\"#cbd5e1\"/><stop offset=\"100%\" stop-color=\"#f8fafc\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_soa)\"/>\n" \
        "  <path d=\"M48,154 Q88,120 120,126 Q152,120 192,154 Z\" fill=\"#1e293b\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"140\" rx=\"44\" ry=\"10\" fill=\"#f97316\" opacity=\"0.7\"/>\n" \
        "  <path d=\"M120,136 C96,120 88,94 98,74 C76,66 72,44 90,46 C96,24 144,24 150,46 C168,44 164,66 142,74 C152,94 144,120 120,136 Z\" fill=\"url(#ash_soa)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"111\" cy=\"54\" r=\"4\" fill=\"#f97316\"/><circle cx=\"129\" cy=\"54\" r=\"4\" fill=\"#f97316\"/>\n" \
        "  <circle cx=\"66\" cy=\"78\" r=\"4\" fill=\"#cbd5e1\"/><circle cx=\"174\" cy=\"72\" r=\"4.5\" fill=\"#cbd5e1\"/>\n" \
        "  <circle cx=\"84\" cy=\"24\" r=\"3.5\" fill=\"#fde68a\"/><circle cx=\"158\" cy=\"22\" r=\"3.5\" fill=\"#fb923c\"/>\n" \
        "  <circle cx=\"104\" cy=\"112\" r=\"3.5\" fill=\"#fdba74\"/><circle cx=\"138\" cy=\"108\" r=\"3\" fill=\"#fb923c\"/>\n"
    emit("game/assets/cards/card_spirit_of_ash.svg", svg_wrap(d, b))
}

# 59. soul_storm 灵魂风暴：狂暴青紫龙卷飓风中尖啸旋冲的幽魂群
function art_soul_storm(    d, b) {
    d = "    <radialGradient id=\"bg_ss\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0f766e\"/><stop offset=\"52%\" stop-color=\"#2e1065\"/><stop offset=\"100%\" stop-color=\"#07050f\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_ss)\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"34\" rx=\"86\" ry=\"18\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"4\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"64\" rx=\"66\" ry=\"15\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"4\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"96\" rx=\"46\" ry=\"12\" fill=\"none\" stroke=\"#2dd4bf\" stroke-width=\"4\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"126\" rx=\"28\" ry=\"8\" fill=\"none\" stroke=\"#a855f7\" stroke-width=\"3.5\"/>\n" \
        "  <path d=\"M40,26 C64,74 86,114 114,150 L126,150 C154,114 176,74 200,26 C158,42 82,42 40,26 Z\" fill=\"#2dd4bf\" opacity=\"0.22\"/>\n" \
        "  <circle cx=\"66\" cy=\"36\" r=\"11\" fill=\"#f0fdfa\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"63\" cy=\"35\" r=\"2\" fill=\"#0b0714\"/><circle cx=\"69\" cy=\"35\" r=\"2\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"174\" cy=\"58\" r=\"12\" fill=\"#e9d5ff\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"170\" cy=\"57\" r=\"2.2\" fill=\"#0b0714\"/><circle cx=\"178\" cy=\"57\" r=\"2.2\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"84\" cy=\"92\" r=\"10\" fill=\"#ccfbf1\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"81\" cy=\"91\" r=\"2\" fill=\"#0b0714\"/><circle cx=\"87\" cy=\"91\" r=\"2\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"144\" cy=\"118\" r=\"9\" fill=\"#f5d0fe\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n"
    emit("game/assets/cards/card_soul_storm.svg", svg_wrap(d, b))
}

# 60. sacrifice 牺牲：石坛骨手崩解化作三层坚不可摧的圣紫壁垒护盾
function art_sacrifice(    d, b) {
    d = "    <radialGradient id=\"bg_sac\" cx=\"50%\" cy=\"46%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7e22ce\"/><stop offset=\"52%\" stop-color=\"#230e3d\"/><stop offset=\"100%\" stop-color=\"#080510\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sac)\"/>\n" \
        "  <path d=\"M42,26 L120,10 L198,26 L186,102 C178,130 148,148 120,154 C92,148 62,130 54,102 Z\" fill=\"#6b21a8\" opacity=\"0.42\" stroke=\"#e9d5ff\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M62,38 L120,26 L178,38 L168,98 C162,120 140,134 120,140 C100,134 78,120 72,98 Z\" fill=\"#a855f7\" opacity=\"0.35\" stroke=\"#5eead4\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"92,132 108,88 120,96 106,136\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"148,132 132,88 120,96 134,136\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"104,76 116,42 128,46 118,80\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"78,78 96,58 104,68 88,88\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"162,78 144,58 136,68 152,88\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"120,66 132,84 120,102 108,84\" fill=\"#ffffff\" stroke=\"#5eead4\" stroke-width=\"2.6\"/>\n"
    emit("game/assets/cards/card_sacrifice.svg", svg_wrap(d, b))
}

# 61. rattle 猛晃：剧烈左右震颤的骷髅头与交叉骨发出震动残影
function art_rattle(    d, b) {
    d = "    <radialGradient id=\"bg_rtl\" cx=\"50%\" cy=\"48%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#581c87\"/><stop offset=\"55%\" stop-color=\"#1a102e\"/><stop offset=\"100%\" stop-color=\"#08060f\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_rtl)\"/>\n" \
        "  <circle cx=\"92\" cy=\"72\" r=\"36\" fill=\"#c084fc\" opacity=\"0.28\"/>\n" \
        "  <circle cx=\"148\" cy=\"72\" r=\"36\" fill=\"#5eead4\" opacity=\"0.28\"/>\n" \
        "  <path d=\"M46,138 L194,40\" stroke=\"#dfd6c3\" stroke-width=\"11\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M46,138 L194,40\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M46,40 L194,138\" stroke=\"#dfd6c3\" stroke-width=\"11\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M46,40 L194,138\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M86,68 C86,36 154,36 154,68 C154,88 142,102 138,118 L102,118 C98,102 86,88 86,68 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.6\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"106\" cy=\"72\" r=\"9\" fill=\"#0b0714\"/><circle cx=\"134\" cy=\"72\" r=\"9\" fill=\"#0b0714\"/>\n" \
        "  <polygon points=\"120,82 115,92 125,92\" fill=\"#0b0714\"/>\n" \
        "  <line x1=\"110\" y1=\"104\" x2=\"110\" y2=\"118\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <line x1=\"120\" y1=\"104\" x2=\"120\" y2=\"118\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <line x1=\"130\" y1=\"104\" x2=\"130\" y2=\"118\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M52,52 Q40,72 52,92 M36,44 Q22,72 36,100\" fill=\"none\" stroke=\"#e9d5ff\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M188,52 Q200,72 188,92 M204,44 Q218,72 204,100\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_rattle.svg", svg_wrap(d, b))
}

# 62. defile 玷污：洁白方尖碑被漆黑紫浊淤泥与诅咒藤蔓攀爬侵蚀
function art_defile(    d, b) {
    d = "    <linearGradient id=\"bg_dfl\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b0764\"/><stop offset=\"55%\" stop-color=\"#1a0f26\"/><stop offset=\"100%\" stop-color=\"#07040b\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dfl)\"/>\n" \
        "  <polygon points=\"120,10 148,44 156,154 84,154 92,44\" fill=\"#e2e8f0\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"120,10 148,44 156,154 120,154\" fill=\"#cbd5e1\"/>\n" \
        "  <path d=\"M82,154 C84,114 96,94 114,82 C122,98 134,88 144,72 C152,94 156,120 158,154 Z\" fill=\"#2e1065\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M64,142 C84,116 144,106 164,74 C132,68 100,66 84,52\" fill=\"none\" stroke=\"#9333ea\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M176,142 C152,120 104,112 84,88\" fill=\"none\" stroke=\"#a855f7\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"116\" cy=\"112\" r=\"7\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"138\" cy=\"128\" r=\"5\" fill=\"#4ade80\" stroke=\"#0b0714\" stroke-width=\"1.8\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"152\" rx=\"78\" ry=\"12\" fill=\"#1e0a33\" stroke=\"#7e22ce\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_defile.svg", svg_wrap(d, b))
}

# 63. bone_shards 碎骨：中央骸骨炸裂迸射数十块锋利惨白碎骨片
function art_bone_shards(    d, b) {
    d = "    <radialGradient id=\"bg_bs\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7e22ce\"/><stop offset=\"50%\" stop-color=\"#230e3d\"/><stop offset=\"100%\" stop-color=\"#080510\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_bs)\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"26\" fill=\"#e9d5ff\" opacity=\"0.65\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"13\" fill=\"#ffffff\"/>\n" \
        "  <polygon points=\"120,62 110,12 132,16\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"134,68 188,20 198,42\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"140,82 224,72 218,96\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"132,96 196,138 176,150\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"118,100 108,152 130,148\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"104,94 42,142 32,122\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"98,80 18,74 24,54\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"106,66 50,18 68,12\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"2.8\" stroke-linejoin=\"round\"/>\n" \
        "  <line x1=\"120\" y1=\"80\" x2=\"78\" y2=\"44\" stroke=\"#5eead4\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"120\" y1=\"80\" x2=\"168\" y2=\"116\" stroke=\"#c084fc\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_bone_shards.svg", svg_wrap(d, b))
}

# 64. forbidden_grimoire 禁忌魔典：铁链血印紧锁的古旧紫金骷髅精装魔典
function art_forbidden_grimoire(    d, b) {
    d = "    <radialGradient id=\"bg_fg\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7c2d12\"/><stop offset=\"45%\" stop-color=\"#3b0764\"/><stop offset=\"100%\" stop-color=\"#08040e\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"bk_fg\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#4c1d95\"/><stop offset=\"55%\" stop-color=\"#2e1065\"/><stop offset=\"100%\" stop-color=\"#140726\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_fg)\"/>\n" \
        "  <polygon points=\"68,16 178,24 170,144 60,136\" fill=\"url(#bk_fg)\" stroke=\"#0b0714\" stroke-width=\"3.8\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"60,136 170,144 166,152 56,144\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <rect x=\"66\" y=\"20\" width=\"14\" height=\"120\" fill=\"#f59e0b\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <circle cx=\"124\" cy=\"78\" r=\"24\" fill=\"#1e1033\" stroke=\"#fbbf24\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"124\" cy=\"76\" r=\"13\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"119\" cy=\"74\" r=\"2.8\" fill=\"#dc2626\"/><circle cx=\"129\" cy=\"74\" r=\"2.8\" fill=\"#dc2626\"/>\n" \
        "  <line x1=\"54\" y1=\"42\" x2=\"186\" y2=\"116\" stroke=\"#94a3b8\" stroke-width=\"7\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"54\" y1=\"42\" x2=\"186\" y2=\"116\" stroke=\"#0b0714\" stroke-width=\"2.2\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"54\" y1=\"116\" x2=\"186\" y2=\"42\" stroke=\"#94a3b8\" stroke-width=\"7\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"54\" y1=\"116\" x2=\"186\" y2=\"42\" stroke=\"#0b0714\" stroke-width=\"2.2\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"124\" cy=\"78\" r=\"9\" fill=\"#dc2626\" stroke=\"#fde047\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_forbidden_grimoire.svg", svg_wrap(d, b))
}

# 65. neurosurge 精神过载：透明颅骨爆发紫青神经雷电弧与顶冲高能光柱
function art_neurosurge(    d, b) {
    d = "    <radialGradient id=\"bg_ns\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0284c7\"/><stop offset=\"52%\" stop-color=\"#3b0764\"/><stop offset=\"100%\" stop-color=\"#07050f\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_ns)\"/>\n" \
        "  <polygon points=\"104,0 136,0 132,68 108,68\" fill=\"#38bdf8\" opacity=\"0.6\"/>\n" \
        "  <path d=\"M74,90 C74,40 166,40 166,90 C166,118 148,134 142,150 L98,150 C92,134 74,118 74,90 Z\" fill=\"#1e1b4b\" stroke=\"#93c5fd\" stroke-width=\"3.2\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"82\" rx=\"32\" ry=\"24\" fill=\"#a855f7\" stroke=\"#f0abfc\" stroke-width=\"2.5\"/>\n" \
        "  <polyline points=\"120,82 86,58 50,36 22,22\" fill=\"none\" stroke=\"#38bdf8\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <polyline points=\"120,82 154,58 190,36 218,22\" fill=\"none\" stroke=\"#38bdf8\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <polyline points=\"120,82 72,96 36,116 14,126\" fill=\"none\" stroke=\"#f0abfc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <polyline points=\"120,82 168,96 204,116 226,126\" fill=\"none\" stroke=\"#f0abfc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <polyline points=\"120,82 114,44 128,22 120,2\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"106\" cy=\"118\" r=\"6\" fill=\"#38bdf8\"/><circle cx=\"134\" cy=\"118\" r=\"6\" fill=\"#38bdf8\"/>\n" \
        "  <circle cx=\"120\" cy=\"82\" r=\"9\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_neurosurge.svg", svg_wrap(d, b))
}

# 66. sic_em 紧追不放：骨手前指下令数道阴影骨爪幻影猛扑目标
function art_sic_em(    d, b) {
    d = "    <linearGradient id=\"bg_se\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#2e1065\"/><stop offset=\"55%\" stop-color=\"#4c1d95\"/><stop offset=\"100%\" stop-color=\"#7f1d1d\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_se)\"/>\n" \
        "  <path d=\"M86,28 L168,46 L152,58 L218,64 L144,74 L162,86 L74,78 Z\" fill=\"#c084fc\" opacity=\"0.45\"/>\n" \
        "  <path d=\"M134,54 L196,42 L182,66 L224,78 L178,92 L192,114 L134,102 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"150,70 168,66 164,82\" fill=\"#0b0714\"/>\n" \
        "  <polygon points=\"174,84 196,86 184,96\" fill=\"#dc2626\"/>\n" \
        "  <path d=\"M0,88 L56,80 L108,82 L108,96 L64,102 L48,120 L0,122 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <line x1=\"18\" y1=\"42\" x2=\"108\" y2=\"42\" stroke=\"#f43f5e\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"32\" y1=\"134\" x2=\"136\" y2=\"126\" stroke=\"#e9d5ff\" stroke-width=\"2.8\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"208\" cy=\"42\" r=\"4\" fill=\"#fca5a5\"/><circle cx=\"216\" cy=\"118\" r=\"4\" fill=\"#c084fc\"/>\n"
    emit("game/assets/cards/card_sic_em.svg", svg_wrap(d, b))
}

# 67. haunt 纠缠：半透明幽蓝鬼魂从背后阴影攀附纠缠黑影双肩
function art_haunt(    d, b) {
    d = "    <radialGradient id=\"bg_hnt\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e3a8a\"/><stop offset=\"55%\" stop-color=\"#1a1033\"/><stop offset=\"100%\" stop-color=\"#07050f\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"gh_hnt\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#e0f2fe\"/><stop offset=\"60%\" stop-color=\"#38bdf8\"/><stop offset=\"100%\" stop-color=\"#312e81\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_hnt)\"/>\n" \
        "  <path d=\"M68,158 C70,118 88,104 120,104 C152,104 170,118 172,158 Z\" fill=\"#0f172a\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <circle cx=\"120\" cy=\"84\" r=\"24\" fill=\"#0f172a\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <path d=\"M52,78 C46,32 82,12 120,14 C158,12 194,32 188,78 C184,102 162,118 148,128 C144,108 158,94 156,74 C152,50 88,50 84,74 C82,94 96,108 92,128 C78,118 56,102 52,78 Z\" fill=\"url(#gh_hnt)\" opacity=\"0.86\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <ellipse cx=\"106\" cy=\"36\" rx=\"7\" ry=\"5\" fill=\"#0b0714\"/><ellipse cx=\"134\" cy=\"36\" rx=\"7\" ry=\"5\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"106\" cy=\"36\" r=\"2.5\" fill=\"#5eead4\"/><circle cx=\"134\" cy=\"36\" r=\"2.5\" fill=\"#5eead4\"/>\n" \
        "  <path d=\"M74,104 L96,118 L86,128 L66,114 Z\" fill=\"#bae6fd\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <path d=\"M166,104 L144,118 L154,128 L174,114 Z\" fill=\"#bae6fd\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"112\" cy=\"84\" r=\"3\" fill=\"#f8fafc\"/><circle cx=\"128\" cy=\"84\" r=\"3\" fill=\"#f8fafc\"/>\n"
    emit("game/assets/cards/card_haunt.svg", svg_wrap(d, b))
}

# 68. drain_power 能量汲取：粗壮紫金光束从碎裂魔晶抽向骸骨掌心
function art_drain_power(    d, b) {
    d = "    <linearGradient id=\"bg_dp\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b0764\"/><stop offset=\"55%\" stop-color=\"#1a1033\"/><stop offset=\"100%\" stop-color=\"#451a03\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"bm_dp\" x1=\"100%\" y1=\"50%\" x2=\"0%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fde047\"/><stop offset=\"55%\" stop-color=\"#c084fc\"/><stop offset=\"100%\" stop-color=\"#5eead4\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dp)\"/>\n" \
        "  <polygon points=\"184,26 218,52 210,126 174,136 154,84\" fill=\"#f59e0b\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"184,26 218,52 186,88 154,84\" fill=\"#fef08a\" opacity=\"0.75\"/>\n" \
        "  <polyline points=\"184,40 174,74 196,94 176,126\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M164,66 C126,56 102,94 64,76 L64,96 C104,114 128,74 166,92 Z\" fill=\"url(#bm_dp)\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M164,78 C128,74 102,98 68,86\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M16,126 L36,68 L62,64 L74,94 L50,136 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M52,66 L80,46 L86,58 L60,76 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M64,92 L88,108 L80,118 L56,102 Z\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"66\" cy=\"84\" r=\"12\" fill=\"#5eead4\" stroke=\"#ffffff\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"124\" cy=\"58\" r=\"4\" fill=\"#fde047\"/><circle cx=\"116\" cy=\"108\" r=\"4\" fill=\"#f0abfc\"/>\n"
    emit("game/assets/cards/card_drain_power.svg", svg_wrap(d, b))
}

# 69. putrefy 腐败：冒泡酸绿毒雾的腐化骷髅果与盘旋蝇点
function art_putrefy(    d, b) {
    d = "    <radialGradient id=\"bg_ptr\" cx=\"50%\" cy=\"55%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#15803d\"/><stop offset=\"55%\" stop-color=\"#1c1917\"/><stop offset=\"100%\" stop-color=\"#08070a\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"fr_ptr\" cx=\"40%\" cy=\"38%\" r=\"62%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#a3e635\"/><stop offset=\"55%\" stop-color=\"#22c55e\"/><stop offset=\"100%\" stop-color=\"#14532d\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_ptr)\"/>\n" \
        "  <path d=\"M74,64 C66,34 102,16 120,38 C138,16 174,34 166,64\" fill=\"none\" stroke=\"#84cc16\" stroke-width=\"4\" opacity=\"0.5\"/>\n" \
        "  <path d=\"M116,42 Q122,20 138,16\" fill=\"none\" stroke=\"#78350f\" stroke-width=\"6\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M80,74 C76,46 108,42 120,54 C132,42 164,46 160,74 C166,112 146,144 120,140 C94,144 74,112 80,74 Z\" fill=\"url(#fr_ptr)\" stroke=\"#0b0714\" stroke-width=\"3.6\"/>\n" \
        "  <ellipse cx=\"104\" cy=\"84\" rx=\"9\" ry=\"11\" fill=\"#0b0714\"/><ellipse cx=\"136\" cy=\"84\" rx=\"9\" ry=\"11\" fill=\"#0b0714\"/>\n" \
        "  <polygon points=\"120,96 114,108 126,108\" fill=\"#0b0714\"/>\n" \
        "  <path d=\"M98,118 Q120,130 142,118\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"66\" cy=\"48\" r=\"9\" fill=\"#a3e635\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <circle cx=\"178\" cy=\"42\" r=\"11\" fill=\"#4ade80\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <circle cx=\"188\" cy=\"84\" r=\"6\" fill=\"#a3e635\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"52\" cy=\"88\" r=\"5\" fill=\"#4ade80\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"46\" cy=\"34\" r=\"2.8\" fill=\"#0b0714\"/><circle cx=\"196\" cy=\"24\" r=\"2.8\" fill=\"#0b0714\"/><circle cx=\"162\" cy=\"18\" r=\"2.5\" fill=\"#0b0714\"/>\n"
    emit("game/assets/cards/card_putrefy.svg", svg_wrap(d, b))
}

# 70. lethality 致死性：滴血紫锋刺剑直指红心十字狙击准星
function art_lethality(    d, b) {
    d = "    <radialGradient id=\"bg_lth\" cx=\"55%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7f1d1d\"/><stop offset=\"55%\" stop-color=\"#230c2e\"/><stop offset=\"100%\" stop-color=\"#07040b\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_lth)\"/>\n" \
        "  <circle cx=\"144\" cy=\"80\" r=\"48\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"144\" cy=\"80\" r=\"30\" fill=\"none\" stroke=\"#fca5a5\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"144\" y1=\"18\" x2=\"144\" y2=\"142\" stroke=\"#f43f5e\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"82\" y1=\"80\" x2=\"206\" y2=\"80\" stroke=\"#f43f5e\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M144,108 C122,94 114,76 126,64 C134,58 142,64 144,70 C146,64 154,58 162,64 C174,76 166,94 144,108 Z\" fill=\"#dc2626\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"14,22 146,76 138,86 10,36\" fill=\"#f8fafc\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"18,28 142,80 138,84 14,34\" fill=\"#c084fc\"/>\n" \
        "  <circle cx=\"144\" cy=\"80\" r=\"8\" fill=\"#fef08a\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M104,74 Q100,96 106,106 Q112,96 104,74 Z\" fill=\"#ef4444\" stroke=\"#0b0714\" stroke-width=\"1.8\"/>\n"
    emit("game/assets/cards/card_lethality.svg", svg_wrap(d, b))
}

# 71. misery 苦难：带刺铁枷与泣血撕裂黑面具扩散紫红毒泪
function art_misery(    d, b) {
    d = "    <radialGradient id=\"bg_msr\" cx=\"50%\" cy=\"46%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#581c87\"/><stop offset=\"55%\" stop-color=\"#1e0a26\"/><stop offset=\"100%\" stop-color=\"#07040b\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_msr)\"/>\n" \
        "  <path d=\"M14,136 C56,112 76,94 94,76 M226,136 C184,112 164,94 146,76\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M30,148 C68,124 88,108 102,94 M210,148 C172,124 152,108 138,94\" fill=\"none\" stroke=\"#a855f7\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M76,34 C76,16 164,16 164,34 L156,106 C152,130 136,144 120,146 C104,144 88,130 84,106 Z\" fill=\"#e2e8f0\" stroke=\"#0b0714\" stroke-width=\"3.6\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"120,20 112,56 128,84 114,118 122,146\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"3.5\"/>\n" \
        "  <path d=\"M92,66 Q104,58 112,68 Q102,76 92,66 Z\" fill=\"#0b0714\"/>\n" \
        "  <path d=\"M148,66 Q136,58 128,68 Q138,76 148,66 Z\" fill=\"#0b0714\"/>\n" \
        "  <path d=\"M102,72 Q96,102 100,124\" fill=\"none\" stroke=\"#dc2626\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M138,72 Q144,102 140,124\" fill=\"none\" stroke=\"#9333ea\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M102,118 Q120,104 138,118\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"46\" cy=\"126\" r=\"6\" fill=\"#f43f5e\"/><circle cx=\"194\" cy=\"126\" r=\"6\" fill=\"#c084fc\"/>\n"
    emit("game/assets/cards/card_misery.svg", svg_wrap(d, b))
}

# 72. blight_strike 荒疫打击：缠满枯绿腐疫荆棘的重剑斜斩毒雾弧光
function art_blight_strike(    d, b) {
    d = "    <radialGradient id=\"bg_bls\" cx=\"55%\" cy=\"45%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#15803d\"/><stop offset=\"52%\" stop-color=\"#2e1065\"/><stop offset=\"100%\" stop-color=\"#07050c\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sw_bls\" x1=\"0%\" y1=\"100%\" x2=\"100%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#14532d\"/><stop offset=\"55%\" stop-color=\"#4ade80\"/><stop offset=\"100%\" stop-color=\"#d9f99d\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_bls)\"/>\n" \
        "  <path d=\"M24,146 C64,90 124,42 220,24 C178,72 126,114 48,154 Z\" fill=\"url(#sw_bls)\" opacity=\"0.78\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <polygon points=\"66,118 192,16 208,34 84,136\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M78,120 C102,94 118,98 136,72 C154,48 168,54 190,28\" fill=\"none\" stroke=\"#22c55e\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"50,108 94,144 82,154 38,118\" fill=\"#7e22ce\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M52,134 L28,154 L40,160 L64,144 Z\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"146\" cy=\"82\" r=\"6\" fill=\"#a3e635\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"178\" cy=\"104\" r=\"8\" fill=\"#4ade80\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"116\" cy=\"54\" r=\"5\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"1.8\"/>\n"
    emit("game/assets/cards/card_blight_strike.svg", svg_wrap(d, b))
}

# 73. call_of_the_void 虚空之唤：夜空竖直星云虚空裂隙飘出幽光虚无卡
function art_call_of_the_void(    d, b) {
    d = "    <radialGradient id=\"bg_cov\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b0764\"/><stop offset=\"55%\" stop-color=\"#110c24\"/><stop offset=\"100%\" stop-color=\"#030208\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"rf_cov\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#5eead4\"/><stop offset=\"50%\" stop-color=\"#a855f7\"/><stop offset=\"100%\" stop-color=\"#312e81\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_cov)\"/>\n" \
        "  <path d=\"M120,6 C144,44 148,116 120,154 C92,116 96,44 120,6 Z\" fill=\"url(#rf_cov)\" stroke=\"#e9d5ff\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M120,18 C134,52 136,108 120,142 C104,108 106,52 120,18 Z\" fill=\"#05020d\"/>\n" \
        "  <polygon points=\"42,38 78,28 88,76 52,86\" fill=\"#a78bfa\" opacity=\"0.88\" stroke=\"#f5f3ff\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"162,24 198,36 186,84 150,72\" fill=\"#5eead4\" opacity=\"0.88\" stroke=\"#f0fdfa\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"154,96 194,106 184,148 144,138\" fill=\"#c084fc\" opacity=\"0.88\" stroke=\"#f5f3ff\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"48,104 86,94 94,140 56,150\" fill=\"#818cf8\" opacity=\"0.88\" stroke=\"#e0e7ff\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"120\" cy=\"54\" r=\"3.5\" fill=\"#ffffff\"/><circle cx=\"116\" cy=\"96\" r=\"3\" fill=\"#5eead4\"/><circle cx=\"124\" cy=\"118\" r=\"2.5\" fill=\"#f0abfc\"/>\n"
    emit("game/assets/cards/card_call_of_the_void.svg", svg_wrap(d, b))
}

# 74. sleight_of_flesh 血肉戏法：魔术苍白鬼手以血丝操控飞舞骨针与符卡
function art_sleight_of_flesh(    d, b) {
    d = "    <radialGradient id=\"bg_sof\" cx=\"50%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7f1d1d\"/><stop offset=\"52%\" stop-color=\"#230c2e\"/><stop offset=\"100%\" stop-color=\"#08040d\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sof)\"/>\n" \
        "  <path d=\"M48,54 Q88,92 120,74 Q152,56 192,98\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M48,110 Q96,74 144,108 Q174,124 202,62\" fill=\"none\" stroke=\"#dc2626\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M0,48 L54,40 L76,58 L64,70 L46,60 L28,74 L0,72 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M240,108 L186,116 L164,98 L176,86 L194,96 L212,82 L240,84 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"96,24 134,18 142,68 104,74\" fill=\"#311042\" stroke=\"#f43f5e\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"96,94 134,88 142,138 104,144\" fill=\"#311042\" stroke=\"#c084fc\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"68,128 168,36 174,42 74,134\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"70,38 172,126 166,132 64,44\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"120\" cy=\"82\" r=\"9\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n"
    emit("game/assets/cards/card_sleight_of_flesh.svg", svg_wrap(d, b))
}

# 75. negative_pulse 负能量脉冲：暗紫核心爆发三层锯齿冲击波震碎灰石
function art_negative_pulse(    d, b) {
    d = "    <radialGradient id=\"bg_np\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7e22ce\"/><stop offset=\"52%\" stop-color=\"#1e0a36\"/><stop offset=\"100%\" stop-color=\"#07040d\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_np)\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"68\" fill=\"none\" stroke=\"#9333ea\" stroke-width=\"4\" opacity=\"0.65\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"48\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"4.5\" opacity=\"0.85\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"28\" fill=\"none\" stroke=\"#f5f3ff\" stroke-width=\"3.5\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"16\" fill=\"#0b0414\" stroke=\"#5eead4\" stroke-width=\"3.2\"/>\n" \
        "  <polygon points=\"24,26 48,18 54,42 30,48\" fill=\"#64748b\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"216,26 192,18 186,42 210,48\" fill=\"#64748b\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"24,134 48,142 54,118 30,112\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <polygon points=\"216,134 192,142 186,118 210,112\" fill=\"#475569\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <line x1=\"120\" y1=\"4\" x2=\"120\" y2=\"24\" stroke=\"#e9d5ff\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"120\" y1=\"136\" x2=\"120\" y2=\"156\" stroke=\"#e9d5ff\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_negative_pulse.svg", svg_wrap(d, b))
}

# 76. defy 违逆：苍白骸骨铁拳向上硬顶坠落暗红雷霆巨剑火花四溅
function art_defy(    d, b) {
    d = "    <radialGradient id=\"bg_dfy\" cx=\"50%\" cy=\"46%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#991b1b\"/><stop offset=\"50%\" stop-color=\"#2e1065\"/><stop offset=\"100%\" stop-color=\"#07050f\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dfy)\"/>\n" \
        "  <polygon points=\"96,0 144,0 132,74 120,94 108,74\" fill=\"#ef4444\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"112,0 128,0 124,78 116,78\" fill=\"#fecaca\"/>\n" \
        "  <polygon points=\"120,66 138,88 184,78 144,98 168,118 128,104 120,126 112,104 72,118 96,98 56,78 102,88\" fill=\"#fef08a\" stroke=\"#0b0714\" stroke-width=\"2.2\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M98,158 L104,116 L136,116 L142,158 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <rect x=\"88\" y=\"92\" width=\"64\" height=\"30\" rx=\"8\" fill=\"#faf6ec\" stroke=\"#0b0714\" stroke-width=\"3.4\"/>\n" \
        "  <line x1=\"104\" y1=\"92\" x2=\"104\" y2=\"114\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"120\" y1=\"92\" x2=\"120\" y2=\"114\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"136\" y1=\"92\" x2=\"136\" y2=\"114\" stroke=\"#0b0714\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"34\" y1=\"66\" x2=\"76\" y2=\"86\" stroke=\"#5eead4\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"206\" y1=\"66\" x2=\"164\" y2=\"86\" stroke=\"#5eead4\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_defy.svg", svg_wrap(d, b))
}

# 77. flatten 重压：奥斯提巨掌平拍地面砸出放射蛛网巨坑与气浪环
function art_flatten(    d, b) {
    d = "    <linearGradient id=\"bg_flt\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#2e1065\"/><stop offset=\"55%\" stop-color=\"#1a142e\"/><stop offset=\"100%\" stop-color=\"#0a0812\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_flt)\"/>\n" \
        "  <line x1=\"74\" y1=\"4\" x2=\"74\" y2=\"44\" stroke=\"#c084fc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"120\" y1=\"2\" x2=\"120\" y2=\"38\" stroke=\"#f5f3ff\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"166\" y1=\"4\" x2=\"166\" y2=\"44\" stroke=\"#c084fc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"126\" rx=\"104\" ry=\"24\" fill=\"#334155\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <line x1=\"120\" y1=\"126\" x2=\"26\" y2=\"118\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <line x1=\"120\" y1=\"126\" x2=\"44\" y2=\"148\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <line x1=\"120\" y1=\"126\" x2=\"196\" y2=\"148\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <line x1=\"120\" y1=\"126\" x2=\"214\" y2=\"118\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <path d=\"M48,74 L192,74 L208,112 L32,112 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.6\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M86,44 L154,44 L162,74 L78,74 Z\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <line x1=\"74\" y1=\"74\" x2=\"64\" y2=\"112\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <line x1=\"104\" y1=\"74\" x2=\"100\" y2=\"112\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <line x1=\"136\" y1=\"74\" x2=\"140\" y2=\"112\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <line x1=\"166\" y1=\"74\" x2=\"176\" y2=\"112\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"116\" rx=\"94\" ry=\"10\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"2.8\"/>\n"
    emit("game/assets/cards/card_flatten.svg", svg_wrap(d, b))
}

# 78. transfigure 重构：紫青炼金阵中骸骨晶体分解重组为双生棱镜
function art_transfigure(    d, b) {
    d = "    <radialGradient id=\"bg_trf\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#4c1d95\"/><stop offset=\"55%\" stop-color=\"#132038\"/><stop offset=\"100%\" stop-color=\"#070610\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_trf)\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"62\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"2.4\" opacity=\"0.65\"/>\n" \
        "  <rect x=\"76\" y=\"36\" width=\"88\" height=\"88\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2\" opacity=\"0.65\"/>\n" \
        "  <polygon points=\"74,34 106,80 74,126 42,80\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"74,34 106,80 74,80\" fill=\"#ffffff\" opacity=\"0.65\"/>\n" \
        "  <polygon points=\"166,34 198,80 166,126 134,80\" fill=\"#5eead4\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"166,34 198,80 166,80\" fill=\"#f0fdfa\" opacity=\"0.75\"/>\n" \
        "  <rect x=\"108\" y=\"58\" width=\"10\" height=\"10\" fill=\"#f0abfc\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <rect x=\"122\" y=\"74\" width=\"10\" height=\"10\" fill=\"#ccfbf1\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <rect x=\"110\" y=\"92\" width=\"10\" height=\"10\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"96\" y1=\"80\" x2=\"144\" y2=\"80\" stroke=\"#ffffff\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_transfigure.svg", svg_wrap(d, b))
}

# 79. calcify 钙化：纤细骨节包裹厚重乳白方解石结晶装甲闪冷光
function art_calcify(    d, b) {
    d = "    <radialGradient id=\"bg_cal\" cx=\"50%\" cy=\"48%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#334155\"/><stop offset=\"55%\" stop-color=\"#1a1430\"/><stop offset=\"100%\" stop-color=\"#07070f\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"cr_cal\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"55%\" stop-color=\"#e2e8f0\"/><stop offset=\"100%\" stop-color=\"#94a3b8\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_cal)\"/>\n" \
        "  <rect x=\"22\" y=\"68\" width=\"196\" height=\"24\" rx=\"10\" fill=\"#cbc0a6\" stroke=\"#0b0714\" stroke-width=\"3.2\"/>\n" \
        "  <circle cx=\"26\" cy=\"68\" r=\"12\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"26\" cy=\"92\" r=\"12\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"214\" cy=\"68\" r=\"12\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"214\" cy=\"92\" r=\"12\" fill=\"#dfd6c3\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"72,68 92,24 114,68\" fill=\"url(#cr_cal)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"106,70 130,14 152,70\" fill=\"url(#cr_cal)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"140,72 164,32 178,72\" fill=\"url(#cr_cal)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"84,92 108,144 130,92\" fill=\"url(#cr_cal)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"126,92 152,138 168,92\" fill=\"url(#cr_cal)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"188,26 193,36 203,41 193,46 188,56 183,46 173,41 183,36\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_calcify.svg", svg_wrap(d, b))
}

# 80. seance 降灵：三支青火白烛环绕水晶占卜球浮现幽魂面容
function art_seance(    d, b) {
    d = "    <radialGradient id=\"bg_sea\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b0764\"/><stop offset=\"55%\" stop-color=\"#151029\"/><stop offset=\"100%\" stop-color=\"#06050c\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"cb_sea\" cx=\"40%\" cy=\"35%\" r=\"62%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ccfbf1\"/><stop offset=\"55%\" stop-color=\"#2dd4bf\"/><stop offset=\"100%\" stop-color=\"#1e1b4b\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sea)\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"138\" rx=\"96\" ry=\"18\" fill=\"#2e1065\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"42\" y=\"84\" width=\"18\" height=\"52\" rx=\"3\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M51,82 C43,70 51,54 51,54 C51,54 59,70 51,82 Z\" fill=\"#5eead4\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <rect x=\"180\" y=\"84\" width=\"18\" height=\"52\" rx=\"3\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M189,82 C181,70 189,54 189,54 C189,54 197,70 189,82 Z\" fill=\"#5eead4\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"96,136 144,136 134,116 106,116\" fill=\"#64748b\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"120\" cy=\"82\" r=\"36\" fill=\"url(#cb_sea)\" stroke=\"#0b0714\" stroke-width=\"3.4\"/>\n" \
        "  <path d=\"M104,74 C106,58 134,58 136,74 C136,88 128,96 120,98 C112,96 104,88 104,74 Z\" fill=\"#f0fdfa\" opacity=\"0.65\"/>\n" \
        "  <circle cx=\"113\" cy=\"74\" r=\"3.5\" fill=\"#1e1b4b\"/><circle cx=\"127\" cy=\"74\" r=\"3.5\" fill=\"#1e1b4b\"/>\n" \
        "  <ellipse cx=\"120\" cy=\"88\" rx=\"4\" ry=\"6\" fill=\"#1e1b4b\"/>\n" \
        "  <path d=\"M94,36 Q120,14 146,36\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"2.5\" opacity=\"0.75\"/>\n"
    emit("game/assets/cards/card_seance.svg", svg_wrap(d, b))
}

# 81. sculpting_strike 雕琢打击：附魔凿刀与骨锤斜击雕像崩出虚无青烟
function art_sculpting_strike(    d, b) {
    d = "    <linearGradient id=\"bg_scs\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e1b3a\"/><stop offset=\"55%\" stop-color=\"#3b126b\"/><stop offset=\"100%\" stop-color=\"#0b1d26\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_scs)\"/>\n" \
        "  <polygon points=\"134,36 204,28 214,148 124,148\" fill=\"#94a3b8\" stroke=\"#0b0714\" stroke-width=\"3.6\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"134,36 168,32 162,148 124,148\" fill=\"#cbd5e1\"/>\n" \
        "  <polygon points=\"128,74 152,66 144,96 122,94\" fill=\"#5eead4\" opacity=\"0.85\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"104,48 124,38 130,58 112,66\" fill=\"#cbd5e1\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <polygon points=\"100,108 118,100 122,120 104,124\" fill=\"#a78bfa\" stroke=\"#0b0714\" stroke-width=\"2.2\"/>\n" \
        "  <polygon points=\"24,108 118,74 134,78 122,90 28,122\" fill=\"#f8fafc\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M38,48 L72,22 L88,42 L54,68 Z\" fill=\"#e8e0cf\" stroke=\"#0b0714\" stroke-width=\"3.2\" stroke-linejoin=\"round\"/>\n" \
        "  <line x1=\"62\" y1=\"46\" x2=\"18\" y2=\"86\" stroke=\"#78350f\" stroke-width=\"7\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"134\" cy=\"80\" r=\"10\" fill=\"#ccfbf1\" opacity=\"0.9\"/>\n"
    emit("game/assets/cards/card_sculpting_strike.svg", svg_wrap(d, b))
}

# 82. scourge 鞭打：带骨节倒刺的暗红灾厄烈焰长鞭空中凌厉甩击
function art_scourge(    d, b) {
    d = "    <radialGradient id=\"bg_scg\" cx=\"55%\" cy=\"45%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7f1d1d\"/><stop offset=\"52%\" stop-color=\"#2e0d3d\"/><stop offset=\"100%\" stop-color=\"#07040c\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_scg)\"/>\n" \
        "  <path d=\"M28,144 C48,94 114,126 144,82 C174,38 92,24 148,18 C196,14 218,52 198,86\" fill=\"none\" stroke=\"#f43f5e\" stroke-width=\"11\" stroke-linecap=\"round\" opacity=\"0.55\"/>\n" \
        "  <path d=\"M28,144 C48,94 114,126 144,82 C174,38 92,24 148,18 C196,14 218,52 198,86\" fill=\"none\" stroke=\"#e8e0cf\" stroke-width=\"5.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M28,144 C48,94 114,126 144,82 C174,38 92,24 148,18 C196,14 218,52 198,86\" fill=\"none\" stroke=\"#0b0714\" stroke-width=\"2\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"16,136 38,148 30,158 8,146\" fill=\"#4c1d95\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <polygon points=\"96,104 108,92 110,112\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"144,68 160,64 150,82\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"138,24 152,10 156,28\" fill=\"#f43f5e\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"198,86 220,76 206,96 224,110 196,104 186,120 190,98\" fill=\"#fef08a\" stroke=\"#dc2626\" stroke-width=\"2.2\" stroke-linejoin=\"round\"/>\n"
    emit("game/assets/cards/card_scourge.svg", svg_wrap(d, b))
}

# 83. borrowed_time 预借时间：苍白鬼手逆向硬掰金色巨钟指针迸出光球
function art_borrowed_time(    d, b) {
    d = "    <radialGradient id=\"bg_bt\" cx=\"50%\" cy=\"48%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#78350f\"/><stop offset=\"50%\" stop-color=\"#2e1065\"/><stop offset=\"100%\" stop-color=\"#07050f\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_bt)\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"58\" fill=\"#1e1b2e\" stroke=\"#fbbf24\" stroke-width=\"4.5\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"46\" fill=\"none\" stroke=\"#d97706\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M68,46 A60,60 0 0,0 64,110\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"64,114 54,98 72,100\" fill=\"#5eead4\"/>\n" \
        "  <line x1=\"120\" y1=\"80\" x2=\"120\" y2=\"34\" stroke=\"#fef08a\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"120\" y1=\"80\" x2=\"86\" y2=\"102\" stroke=\"#fbbf24\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M184,32 L134,42 L116,38 L116,54 L138,56 L194,64 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"120\" cy=\"80\" r=\"8\" fill=\"#fbbf24\" stroke=\"#0b0714\" stroke-width=\"2.4\"/>\n" \
        "  <circle cx=\"46\" cy=\"36\" r=\"8\" fill=\"#5eead4\" stroke=\"#ffffff\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"36\" cy=\"82\" r=\"6\" fill=\"#c084fc\" stroke=\"#ffffff\" stroke-width=\"1.8\"/>\n" \
        "  <circle cx=\"196\" cy=\"124\" r=\"7\" fill=\"#fde047\" stroke=\"#ffffff\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_borrowed_time.svg", svg_wrap(d, b))
}

# 84. parse 领会：发光冥界慧眼悬浮星图卷轴上方连结三张虚卡
function art_parse(    d, b) {
    d = "    <radialGradient id=\"bg_prs\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#312e81\"/><stop offset=\"55%\" stop-color=\"#1a1033\"/><stop offset=\"100%\" stop-color=\"#07050f\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_prs)\"/>\n" \
        "  <line x1=\"120\" y1=\"50\" x2=\"54\" y2=\"120\" stroke=\"#5eead4\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"120\" y1=\"50\" x2=\"120\" y2=\"120\" stroke=\"#c084fc\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"120\" y1=\"50\" x2=\"186\" y2=\"120\" stroke=\"#5eead4\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M62,50 Q120,10 178,50 Q120,90 62,50 Z\" fill=\"#e0f2fe\" stroke=\"#0b0714\" stroke-width=\"3.4\"/>\n" \
        "  <circle cx=\"120\" cy=\"50\" r=\"18\" fill=\"#6366f1\" stroke=\"#0b0714\" stroke-width=\"2.6\"/>\n" \
        "  <circle cx=\"120\" cy=\"50\" r=\"8\" fill=\"#0b0714\"/>\n" \
        "  <circle cx=\"116\" cy=\"46\" r=\"3.5\" fill=\"#ffffff\"/>\n" \
        "  <rect x=\"36\" y=\"104\" width=\"34\" height=\"46\" rx=\"4\" fill=\"#a78bfa\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <rect x=\"103\" y=\"100\" width=\"34\" height=\"48\" rx=\"4\" fill=\"#5eead4\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <rect x=\"170\" y=\"104\" width=\"34\" height=\"46\" rx=\"4\" fill=\"#c084fc\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <circle cx=\"53\" cy=\"127\" r=\"5\" fill=\"#f5f3ff\"/><circle cx=\"120\" cy=\"124\" r=\"6\" fill=\"#ffffff\"/><circle cx=\"187\" cy=\"127\" r=\"5\" fill=\"#f5f3ff\"/>\n"
    emit("game/assets/cards/card_parse.svg", svg_wrap(d, b))
}

# 85. demesne 领域：紫雾崖顶哥特暗影尖塔城堡与巨型紫月结界穹顶
function art_demesne(    d, b) {
    d = "    <linearGradient id=\"bg_dms\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b0764\"/><stop offset=\"55%\" stop-color=\"#1e1038\"/><stop offset=\"100%\" stop-color=\"#07050e\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_dms)\"/>\n" \
        "  <circle cx=\"120\" cy=\"58\" r=\"44\" fill=\"#c084fc\" opacity=\"0.55\"/>\n" \
        "  <path d=\"M16,144 A106,106 0 0,1 224,144\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"3\" opacity=\"0.75\"/>\n" \
        "  <polygon points=\"110,126 114,42 120,18 126,42 130,126\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <polygon points=\"74,130 78,66 86,44 94,66 98,130\" fill=\"#27203d\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <polygon points=\"142,130 146,66 154,44 162,66 166,130\" fill=\"#27203d\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <rect x=\"84\" y=\"92\" width=\"72\" height=\"40\" fill=\"#1e1b2e\" stroke=\"#0b0714\" stroke-width=\"2.8\"/>\n" \
        "  <path d=\"M112,132 L112,108 A8,8 0 0,1 128,108 L128,132 Z\" fill=\"#5eead4\"/>\n" \
        "  <rect x=\"83\" y=\"76\" width=\"6\" height=\"10\" fill=\"#f0abfc\"/>\n" \
        "  <rect x=\"151\" y=\"76\" width=\"6\" height=\"10\" fill=\"#f0abfc\"/>\n" \
        "  <path d=\"M0,148 L48,128 L192,128 L240,148 L240,160 L0,160 Z\" fill=\"#0f0a1a\" stroke=\"#0b0714\" stroke-width=\"3\"/>\n"
    emit("game/assets/cards/card_demesne.svg", svg_wrap(d, b))
}

# 86. wisp 鬼火：漆黑沼泽芦苇丛中灵动摇曳的双色青紫鬼火灯焰
function art_wisp(    d, b) {
    d = "    <radialGradient id=\"bg_wsp\" cx=\"50%\" cy=\"46%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0f766e\"/><stop offset=\"52%\" stop-color=\"#1a1433\"/><stop offset=\"100%\" stop-color=\"#06070d\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"fl_wsp\" cx=\"50%\" cy=\"62%\" r=\"55%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"45%\" stop-color=\"#5eead4\"/><stop offset=\"100%\" stop-color=\"#9333ea\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_wsp)\"/>\n" \
        "  <path d=\"M24,160 Q32,112 20,76 M44,160 Q48,120 62,88 M198,160 Q190,118 178,86 M218,160 Q212,110 226,72\" fill=\"none\" stroke=\"#1e293b\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M120,130 C92,124 82,92 104,68 C114,56 122,34 116,14 C138,34 156,64 146,96 C140,118 134,128 120,130 Z\" fill=\"url(#fl_wsp)\" stroke=\"#0b0714\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M120,116 C106,110 104,90 116,74 C122,66 126,56 124,44 C134,58 138,80 132,100 C128,110 126,116 120,116 Z\" fill=\"#ffffff\" opacity=\"0.88\"/>\n" \
        "  <path d=\"M120,130 Q104,148 130,156\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"74\" cy=\"58\" r=\"5\" fill=\"#5eead4\"/><circle cx=\"168\" cy=\"46\" r=\"4.5\" fill=\"#c084fc\"/><circle cx=\"84\" cy=\"106\" r=\"3.5\" fill=\"#ccfbf1\"/>\n"
    emit("game/assets/cards/card_wisp.svg", svg_wrap(d, b))
}

# 87. soul 灵魂（衍生卡）：晶莹纯净青白淡紫泪滴幽魂灵核与上升光粒
function art_soul(    d, b) {
    d = "    <radialGradient id=\"bg_sl\" cx=\"50%\" cy=\"48%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0d9488\"/><stop offset=\"50%\" stop-color=\"#31105c\"/><stop offset=\"100%\" stop-color=\"#080612\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"gl_sl\" cx=\"50%\" cy=\"55%\" r=\"55%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"45%\" stop-color=\"#99f6e4\"/><stop offset=\"80%\" stop-color=\"#c084fc\"/><stop offset=\"100%\" stop-color=\"#7e22ce\" stop-opacity=\"0\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sl)\"/>\n" \
        "  <circle cx=\"120\" cy=\"82\" r=\"60\" fill=\"url(#gl_sl)\" opacity=\"0.65\"/>\n" \
        "  <path d=\"M120,18 C144,54 162,76 162,100 C162,126 144,142 120,142 C96,142 78,126 78,100 C78,76 96,54 120,18 Z\" fill=\"#99f6e4\" stroke=\"#0b0714\" stroke-width=\"3.4\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M120,40 C136,66 146,82 146,100 C146,118 134,128 120,128 C106,128 94,118 94,100 C94,82 104,66 120,40 Z\" fill=\"#ffffff\" opacity=\"0.88\"/>\n" \
        "  <polygon points=\"120,76 132,96 120,116 108,96\" fill=\"#c084fc\" stroke=\"#0d9488\" stroke-width=\"2.2\"/>\n" \
        "  <circle cx=\"60\" cy=\"60\" r=\"4.5\" fill=\"#ccfbf1\"/><circle cx=\"180\" cy=\"54\" r=\"4.5\" fill=\"#e9d5ff\"/>\n" \
        "  <circle cx=\"52\" cy=\"110\" r=\"3.5\" fill=\"#5eead4\"/><circle cx=\"188\" cy=\"106\" r=\"3.5\" fill=\"#f0abfc\"/>\n" \
        "  <circle cx=\"84\" cy=\"32\" r=\"3\" fill=\"#ffffff\"/><circle cx=\"158\" cy=\"30\" r=\"3\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_soul.svg", svg_wrap(d, b))
}

# 88. sweeping_gaze 扫荡凝视（衍生卡）：巨型骸骨眼眶射出横扫全场幽青激光束
function art_sweeping_gaze(    d, b) {
    d = "    <linearGradient id=\"bg_sg\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#2e1065\"/><stop offset=\"55%\" stop-color=\"#134e4a\"/><stop offset=\"100%\" stop-color=\"#081826\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"lz_sg\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"45%\" stop-color=\"#5eead4\"/><stop offset=\"100%\" stop-color=\"#c084fc\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"240\" height=\"160\" fill=\"url(#bg_sg)\"/>\n" \
        "  <polygon points=\"72,72 240,18 240,142 72,88\" fill=\"url(#lz_sg)\" opacity=\"0.72\"/>\n" \
        "  <polygon points=\"74,76 240,46 240,114 74,84\" fill=\"#ffffff\" opacity=\"0.85\"/>\n" \
        "  <path d=\"M12,48 C26,20 76,22 92,52 C104,76 96,112 76,132 C50,144 18,128 12,96 Z\" fill=\"#f5f0e1\" stroke=\"#0b0714\" stroke-width=\"3.6\" stroke-linejoin=\"round\"/>\n" \
        "  <ellipse cx=\"62\" cy=\"80\" rx=\"22\" ry=\"26\" fill=\"#0b0714\" stroke=\"#5eead4\" stroke-width=\"2.6\"/>\n" \
        "  <circle cx=\"66\" cy=\"80\" r=\"13\" fill=\"#2dd4bf\"/>\n" \
        "  <circle cx=\"70\" cy=\"80\" r=\"6\" fill=\"#ffffff\"/>\n" \
        "  <polygon points=\"164,54 188,42 178,68\" fill=\"#f0abfc\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"186,104 214,96 200,122\" fill=\"#5eead4\" stroke=\"#0b0714\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"116\" y1=\"42\" x2=\"224\" y2=\"16\" stroke=\"#ccfbf1\" stroke-width=\"2.8\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"116\" y1=\"118\" x2=\"224\" y2=\"144\" stroke=\"#e9d5ff\" stroke-width=\"2.8\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_sweeping_gaze.svg", svg_wrap(d, b))
}

BEGIN {
    art_strike_necrobinder()
    art_defend_necrobinder()
    art_bodyguard()
    art_unleash()
    art_undeath()
    art_pagestorm()
    art_necro_mastery()
    art_pull_from_below()
    art_countdown()
    art_high_five()
    art_severance()
    art_veilpiercer()
    art_reave()
    art_shroud()
    art_friendship()
    art_fetch()
    art_hang()
    art_devour_life()
    art_pull_aggro()
    art_shared_fate()
    art_snap()
    art_sentry_mode()
    art_invoke()
    art_graveblast()
    art_bury()
    art_spur()
    art_times_up()
    art_banshees_cry()
    art_grave_warden()
    art_protector()
    art_the_scythe()
    art_eidolon()
    art_enfeebling_touch()
    art_right_hand_hand()
    art_melancholy()
    art_fear()
    art_poke()
    art_delay()
    art_dirge()
    art_capture_spirit()
    art_debilitate()
    art_sow()
    art_reap()
    art_no_escape()
    art_end_of_days()
    art_afterlife()
    art_eradicate()
    art_squeeze()
    art_danse_macabre()
    art_deaths_door()
    art_deathbringer()
    art_death_march()
    art_reaper_form()
    art_reanimate()
    art_cleanse()
    art_dredge()
    art_oblivion()
    art_spirit_of_ash()
    art_soul_storm()
    art_sacrifice()
    art_rattle()
    art_defile()
    art_bone_shards()
    art_forbidden_grimoire()
    art_neurosurge()
    art_sic_em()
    art_haunt()
    art_drain_power()
    art_putrefy()
    art_lethality()
    art_misery()
    art_blight_strike()
    art_call_of_the_void()
    art_sleight_of_flesh()
    art_negative_pulse()
    art_defy()
    art_flatten()
    art_transfigure()
    art_calcify()
    art_seance()
    art_sculpting_strike()
    art_scourge()
    art_borrowed_time()
    art_parse()
    art_demesne()
    art_wisp()
    art_soul()
    art_sweeping_gaze()
    print "Generated 88 Necrobinder SVG illustrations."
}
