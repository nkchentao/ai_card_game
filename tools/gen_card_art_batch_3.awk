# 批次 3：43 张卡牌 100% 独立具象《杀戮尖塔 2》风格矢量插画生成器
# 运行方式：awk -f tools/gen_card_art_batch_3.awk
# 兼容 Godot 4.3 ThorVG：仅使用 <defs>/<linearGradient>/<radialGradient>/<path>/<polygon>/<circle>/<ellipse>/<rect>/<line>/<polyline>/<g>

function emit(path, content) {
    print content > path
    close(path)
}

function svg_wrap(defs, body) {
    return "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 256 192\" width=\"256\" height=\"192\">\n" \
        "  <defs>\n" defs "  </defs>\n" \
        body \
        "</svg>"
}

# 1. ink_shiv 墨影小刀
function art_ink_shiv(    d, b) {
    d = "    <radialGradient id=\"bg_ink\" cx=\"55%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b2a66\"/><stop offset=\"55%\" stop-color=\"#1a1430\"/><stop offset=\"100%\" stop-color=\"#0a0914\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"blade_ink\" x1=\"0%\" y1=\"100%\" x2=\"100%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e1b2e\"/><stop offset=\"55%\" stop-color=\"#7c5cff\"/><stop offset=\"100%\" stop-color=\"#d6f8ff\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"splat_ink\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#181226\"/><stop offset=\"100%\" stop-color=\"#4c2a85\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_ink)\"/>\n" \
        "  <path d=\"M18,156 Q68,128 110,96 Q152,62 214,34 Q188,78 134,116 Q80,152 24,174 Z\" fill=\"#2a1852\" opacity=\"0.7\"/>\n" \
        "  <path d=\"M26,132 C48,90 92,72 132,66 C168,60 202,44 226,24 C216,66 196,104 156,126 C118,146 72,158 34,154 C20,152 18,142 26,132 Z\" fill=\"url(#splat_ink)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M62,158 C88,162 110,174 128,168 C142,163 144,148 164,140 C178,134 196,144 206,134\" fill=\"none\" stroke=\"#6c42d9\" stroke-width=\"4\" stroke-linecap=\"round\" opacity=\"0.8\"/>\n" \
        "  <circle cx=\"56\" cy=\"82\" r=\"9\" fill=\"#120e1f\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"42\" cy=\"104\" r=\"5\" fill=\"#2c1b4d\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"196\" cy=\"112\" r=\"8\" fill=\"#120e1f\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"216\" cy=\"92\" r=\"4.5\" fill=\"#8b6cff\"/>\n" \
        "  <path d=\"M198,38 C166,52 132,74 102,102 L86,118 L108,124 C146,104 180,76 208,42 Z\" fill=\"url(#blade_ink)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M104,106 L196,42 L114,116 Z\" fill=\"#e8ffff\" opacity=\"0.85\"/>\n" \
        "  <polygon points=\"78,112 96,104 114,122 104,136\" fill=\"#4b3b75\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M82,120 L54,146 L64,158 L96,130 Z\" fill=\"#2a223d\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"46\" cy=\"158\" r=\"11\" fill=\"none\" stroke=\"#9f8cff\" stroke-width=\"4.5\"/>\n" \
        "  <circle cx=\"46\" cy=\"158\" r=\"11\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M206,36 L236,16 M184,32 L218,14 M156,128 L188,154\" stroke=\"#aef4ff\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"156\" cy=\"42\" r=\"3.5\" fill=\"#d6f8ff\"/><circle cx=\"136\" cy=\"138\" r=\"4\" fill=\"#9f8cff\"/>\n"
    emit("game/assets/cards/card_ink_shiv.svg", svg_wrap(d, b))
}

# 2. iron_wave 铁斩波
function art_iron_wave(    d, b) {
    d = "    <linearGradient id=\"bg_iw\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#10233d\"/><stop offset=\"50%\" stop-color=\"#1a1a2e\"/><stop offset=\"100%\" stop-color=\"#3b1218\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"sh_iw\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#9fd8ff\"/><stop offset=\"45%\" stop-color=\"#3f73a8\"/><stop offset=\"100%\" stop-color=\"#1c3452\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"wv_iw\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff3b30\"/><stop offset=\"65%\" stop-color=\"#ff884d\"/><stop offset=\"100%\" stop-color=\"#fff4d6\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_iw)\"/>\n" \
        "  <ellipse cx=\"74\" cy=\"96\" rx=\"62\" ry=\"74\" fill=\"#2a6fb3\" opacity=\"0.28\"/>\n" \
        "  <path d=\"M124,20 C190,26 238,56 244,96 C238,136 190,166 124,172 C164,144 184,122 184,96 C184,70 164,48 124,20 Z\" fill=\"url(#wv_iw)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M144,36 C192,46 226,68 232,96 C226,124 192,146 144,156 C176,134 194,116 194,96 C194,76 176,58 144,36 Z\" fill=\"#fff5db\" opacity=\"0.85\"/>\n" \
        "  <path d=\"M104,48 C144,60 162,76 164,96 C162,116 144,132 104,144 C128,124 138,110 138,96 C138,82 128,68 104,48 Z\" fill=\"#ff5e3a\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M30,44 L80,30 L122,46 L114,114 C110,140 90,158 72,168 C52,158 34,138 30,112 Z\" fill=\"url(#sh_iw)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M42,54 L80,42 L110,55 L104,110 C100,130 86,144 72,152 C58,144 44,128 42,108 Z\" fill=\"#2a5078\" stroke=\"#8fd3ff\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M79,43 L73,152\" stroke=\"#d2f0ff\" stroke-width=\"3.5\"/>\n" \
        "  <path d=\"M42,88 L108,88\" stroke=\"#9fd8ff\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"52\" cy=\"62\" r=\"3.5\" fill=\"#d9f3ff\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <circle cx=\"100\" cy=\"64\" r=\"3.5\" fill=\"#d9f3ff\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <circle cx=\"54\" cy=\"116\" r=\"3.5\" fill=\"#d9f3ff\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <circle cx=\"96\" cy=\"116\" r=\"3.5\" fill=\"#d9f3ff\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <polygon points=\"120,84 140,74 132,94 148,108 124,104 114,118 118,96\" fill=\"#ffe066\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"188\" y1=\"34\" x2=\"236\" y2=\"24\" stroke=\"#ffd180\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"188\" y1=\"158\" x2=\"238\" y2=\"168\" stroke=\"#ffd180\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_iron_wave.svg", svg_wrap(d, b))
}

# 3. juggernaut 势不可当
function art_juggernaut(    d, b) {
    d = "    <radialGradient id=\"bg_jug\" cx=\"50%\" cy=\"42%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#5c2010\"/><stop offset=\"55%\" stop-color=\"#261314\"/><stop offset=\"100%\" stop-color=\"#0d0a0f\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"arm_jug\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#b8c7d9\"/><stop offset=\"50%\" stop-color=\"#5b697a\"/><stop offset=\"100%\" stop-color=\"#232933\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"fire_jug\" x1=\"0%\" y1=\"100%\" x2=\"0%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff3b1f\"/><stop offset=\"55%\" stop-color=\"#ff9421\"/><stop offset=\"100%\" stop-color=\"#fff08a\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_jug)\"/>\n" \
        "  <path d=\"M16,138 Q48,68 96,42 L110,92 L58,154 Z\" fill=\"url(#fire_jug)\" opacity=\"0.9\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M240,138 Q208,68 160,42 L146,92 L198,154 Z\" fill=\"url(#fire_jug)\" opacity=\"0.9\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"60,64 128,34 196,64 214,126 184,150 72,150 42,126\" fill=\"url(#arm_jug)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"94,48 128,20 162,48 152,82 104,82\" fill=\"#77889c\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"70,74 40,46 56,94\" fill=\"#e2ecf5\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"186,74 216,46 200,94\" fill=\"#e2ecf5\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"114,82 128,156 142,82\" fill=\"#d9e6f2\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"76,94 98,148 112,96\" fill=\"#99adc2\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"180,94 158,148 144,96\" fill=\"#99adc2\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"106,60 122,66 108,70\" fill=\"#ffef66\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <polygon points=\"150,60 134,66 148,70\" fill=\"#ffef66\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <polygon points=\"18,162 48,144 66,170 30,182\" fill=\"#5c4a42\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"238,164 206,144 190,170 226,182\" fill=\"#5c4a42\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"92,166 128,152 164,166 146,184 110,184\" fill=\"#786157\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"74\" cy=\"126\" r=\"4\" fill=\"#fff08a\"/><circle cx=\"182\" cy=\"126\" r=\"4\" fill=\"#fff08a\"/>\n" \
        "  <line x1=\"28\" y1=\"28\" x2=\"64\" y2=\"44\" stroke=\"#ff9e44\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"228\" y1=\"28\" x2=\"192\" y2=\"44\" stroke=\"#ff9e44\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_juggernaut.svg", svg_wrap(d, b))
}

# 4. juggling 杂耍
function art_juggling(    d, b) {
    d = "    <radialGradient id=\"bg_jugl\" cx=\"50%\" cy=\"42%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#243d4d\"/><stop offset=\"60%\" stop-color=\"#111e2b\"/><stop offset=\"100%\" stop-color=\"#080d14\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"orb_g\" cx=\"35%\" cy=\"35%\" r=\"65%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#d6ff99\"/><stop offset=\"60%\" stop-color=\"#2be06e\"/><stop offset=\"100%\" stop-color=\"#0d5c2c\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"orb_m\" cx=\"35%\" cy=\"35%\" r=\"65%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffd1f7\"/><stop offset=\"60%\" stop-color=\"#e838b5\"/><stop offset=\"100%\" stop-color=\"#63104c\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_jugl)\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"84\" rx=\"82\" ry=\"56\" fill=\"none\" stroke=\"#5be8ff\" stroke-width=\"3\" stroke-dasharray=\"10 8\" opacity=\"0.7\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"88\" rx=\"66\" ry=\"42\" fill=\"none\" stroke=\"#ffd166\" stroke-width=\"2\" stroke-dasharray=\"6 9\" opacity=\"0.55\"/>\n" \
        "  <g transform=\"translate(128,28) rotate(-25)\">\n" \
        "    <polygon points=\"0,-16 8,6 -8,6\" fill=\"#fff07c\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n" \
        "    <rect x=\"-3.5\" y=\"6\" width=\"7\" height=\"12\" rx=\"2\" fill=\"#c4531b\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  </g>\n" \
        "  <g transform=\"translate(56,64) rotate(-65)\">\n" \
        "    <polygon points=\"0,-18 8,6 -8,6\" fill=\"#5ce1ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n" \
        "    <rect x=\"-3.5\" y=\"6\" width=\"7\" height=\"12\" rx=\"2\" fill=\"#234c80\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  </g>\n" \
        "  <g transform=\"translate(200,64) rotate(55)\">\n" \
        "    <polygon points=\"0,-18 8,6 -8,6\" fill=\"#b882ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n" \
        "    <rect x=\"-3.5\" y=\"6\" width=\"7\" height=\"12\" rx=\"2\" fill=\"#4a237a\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  </g>\n" \
        "  <circle cx=\"84\" cy=\"38\" r=\"13\" fill=\"url(#orb_g)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"80\" cy=\"33\" r=\"3.5\" fill=\"#ffffff\"/>\n" \
        "  <circle cx=\"172\" cy=\"38\" r=\"13\" fill=\"url(#orb_m)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"168\" cy=\"33\" r=\"3.5\" fill=\"#ffffff\"/>\n" \
        "  <path d=\"M28,176 L54,142 C60,134 72,130 82,138 L94,148 C98,154 90,162 82,158 L72,152 L66,162 L92,164 C96,170 86,178 72,176 L46,184 Z\" fill=\"#3f8c6e\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M228,176 L202,142 C196,134 184,130 174,138 L162,148 C158,154 166,162 174,158 L184,152 L190,162 L164,164 C160,170 170,178 184,176 L210,184 Z\" fill=\"#3f8c6e\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"128\" cy=\"96\" r=\"4\" fill=\"#ffe066\"/><circle cx=\"46\" cy=\"110\" r=\"3\" fill=\"#5ce1ff\"/><circle cx=\"210\" cy=\"110\" r=\"3\" fill=\"#ff85dc\"/>\n"
    emit("game/assets/cards/card_juggling.svg", svg_wrap(d, b))
}

# 5. knife_trap 刀刃陷阱
function art_knife_trap(    d, b) {
    d = "    <radialGradient id=\"bg_kt\" cx=\"50%\" cy=\"55%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#2e353d\"/><stop offset=\"55%\" stop-color=\"#181c21\"/><stop offset=\"100%\" stop-color=\"#0b0d12\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"steel_kt\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ebf5ff\"/><stop offset=\"55%\" stop-color=\"#8394a6\"/><stop offset=\"100%\" stop-color=\"#39434f\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_kt)\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"132\" rx=\"96\" ry=\"42\" fill=\"#0c1014\" opacity=\"0.85\"/>\n" \
        "  <path d=\"M16,126 L34,114 L44,134 L58,114 L68,128\" fill=\"none\" stroke=\"#94a3b8\" stroke-width=\"5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M240,126 L222,114 L212,134 L198,114 L188,128\" fill=\"none\" stroke=\"#94a3b8\" stroke-width=\"5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M48,124 C56,64 96,42 128,42 C160,42 200,64 208,124 L190,124 C182,80 152,64 128,64 C104,64 74,80 66,124 Z\" fill=\"url(#steel_kt)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"70,74 86,88 76,62\" fill=\"#f0f9ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"96,58 106,78 112,54\" fill=\"#f0f9ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"128,52 122,74 134,74\" fill=\"#f0f9ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"160,58 144,54 150,78\" fill=\"#f0f9ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"186,74 180,62 170,88\" fill=\"#f0f9ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"122\" rx=\"40\" ry=\"18\" fill=\"#596675\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"122\" rx=\"24\" ry=\"10\" fill=\"#ff3b3b\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"120\" rx=\"12\" ry=\"4.5\" fill=\"#ff9e9e\"/>\n" \
        "  <path d=\"M48,124 C60,162 96,174 128,174 C160,174 196,162 208,124 L190,124 C180,148 152,156 128,156 C104,156 76,148 66,124 Z\" fill=\"url(#steel_kt)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"78,154 90,136 96,158\" fill=\"#f0f9ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"112,162 120,140 128,162\" fill=\"#f0f9ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"144,162 136,140 128,162\" fill=\"#f0f9ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"178,154 166,136 160,158\" fill=\"#f0f9ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"54\" cy=\"124\" r=\"9\" fill=\"#475463\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"202\" cy=\"124\" r=\"9\" fill=\"#475463\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
    emit("game/assets/cards/card_knife_trap.svg", svg_wrap(d, b))
}

# 6. leading_strike 先制打击
function art_leading_strike(    d, b) {
    d = "    <linearGradient id=\"bg_ls\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#120e24\"/><stop offset=\"55%\" stop-color=\"#3b1a14\"/><stop offset=\"100%\" stop-color=\"#6e2c14\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"cone_ls\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff3b1f\" stop-opacity=\"0.2\"/><stop offset=\"65%\" stop-color=\"#ff9f1c\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_ls)\"/>\n" \
        "  <line x1=\"10\" y1=\"42\" x2=\"156\" y2=\"42\" stroke=\"#ff8a3d\" stroke-width=\"3\" stroke-linecap=\"round\" opacity=\"0.6\"/>\n" \
        "  <line x1=\"24\" y1=\"152\" x2=\"174\" y2=\"152\" stroke=\"#ff8a3d\" stroke-width=\"3\" stroke-linecap=\"round\" opacity=\"0.6\"/>\n" \
        "  <polygon points=\"32,64 88,96 32,128 52,96\" fill=\"#ff5722\" opacity=\"0.45\"/>\n" \
        "  <polygon points=\"72,56 138,96 72,136 96,96\" fill=\"#ff8c1a\" opacity=\"0.65\"/>\n" \
        "  <ellipse cx=\"156\" cy=\"96\" rx=\"18\" ry=\"56\" fill=\"none\" stroke=\"#ffe484\" stroke-width=\"4\" opacity=\"0.85\"/>\n" \
        "  <path d=\"M68,96 L236,96 L154,50 L176,96 L154,142 Z\" fill=\"url(#cone_ls)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"46,84 188,80 242,96 188,112 46,108\" fill=\"#dceeff\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"54,96 236,96 186,86\" fill=\"#ffffff\"/>\n" \
        "  <rect x=\"36\" y=\"68\" width=\"14\" height=\"56\" rx=\"4\" fill=\"#f5a623\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"12\" y=\"88\" width=\"24\" height=\"16\" rx=\"3\" fill=\"#8c2318\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polyline points=\"138,44 166,58 152,66 190,78\" fill=\"none\" stroke=\"#fff4a3\" stroke-width=\"3.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"144,148 172,134 158,124 196,114\" fill=\"none\" stroke=\"#fff4a3\" stroke-width=\"3.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"240\" cy=\"96\" r=\"8\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_leading_strike.svg", svg_wrap(d, b))
}

# 7. leg_sweep 扫腿
function art_leg_sweep(    d, b) {
    d = "    <radialGradient id=\"bg_leg\" cx=\"55%\" cy=\"62%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a4d3e\"/><stop offset=\"60%\" stop-color=\"#0f2424\"/><stop offset=\"100%\" stop-color=\"#080e14\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sw_leg\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1cd98d\" stop-opacity=\"0.2\"/><stop offset=\"60%\" stop-color=\"#5effb5\"/><stop offset=\"100%\" stop-color=\"#e8fff5\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_leg)\"/>\n" \
        "  <rect x=\"0\" y=\"150\" width=\"256\" height=\"42\" fill=\"#121c1e\"/>\n" \
        "  <line x1=\"0\" y1=\"150\" x2=\"256\" y2=\"150\" stroke=\"#2e594d\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M24,136 C82,164 166,166 238,128 C212,158 148,176 74,162 C44,156 26,146 24,136 Z\" fill=\"url(#sw_leg)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M52,126 C110,148 176,144 226,112 C202,138 142,152 84,140 Z\" fill=\"#c2ffe2\" opacity=\"0.85\"/>\n" \
        "  <path d=\"M46,60 C56,42 78,44 82,62 L76,94 L42,92 Z\" fill=\"#21333d\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"66\" cy=\"42\" r=\"15\" fill=\"#1a262e\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <path d=\"M48,40 L20,32 L32,46 L14,54 L46,48 Z\" fill=\"#45e69d\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M50,92 L38,144 L58,150 L68,108 Z\" fill=\"#2a404c\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M68,94 L172,118 L188,104 L196,120 L174,136 L64,114 Z\" fill=\"#365766\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <line x1=\"118\" y1=\"104\" x2=\"112\" y2=\"124\" stroke=\"#d2f7e6\" stroke-width=\"4\"/>\n" \
        "  <line x1=\"136\" y1=\"108\" x2=\"130\" y2=\"128\" stroke=\"#d2f7e6\" stroke-width=\"4\"/>\n" \
        "  <line x1=\"154\" y1=\"112\" x2=\"148\" y2=\"132\" stroke=\"#d2f7e6\" stroke-width=\"4\"/>\n" \
        "  <polygon points=\"204,100 222,90 230,106 212,114\" fill=\"#7a8a8e\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"218,128 238,120 244,138 224,144\" fill=\"#617075\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"188,76 204,68 208,84 192,88\" fill=\"#8ea1a6\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"198\" cy=\"144\" r=\"5\" fill=\"#82ffc7\"/>\n"
    emit("game/assets/cards/card_leg_sweep.svg", svg_wrap(d, b))
}

# 8. limit_break 突破极限
function art_limit_break(    d, b) {
    d = "    <radialGradient id=\"bg_lb\" cx=\"50%\" cy=\"50%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fff8cc\"/><stop offset=\"30%\" stop-color=\"#ff7b1c\"/><stop offset=\"68%\" stop-color=\"#5e1218\"/><stop offset=\"100%\" stop-color=\"#12080d\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"ch_lb\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#8894a3\"/><stop offset=\"50%\" stop-color=\"#3b424d\"/><stop offset=\"100%\" stop-color=\"#171a21\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_lb)\"/>\n" \
        "  <polygon points=\"128,8 144,68 216,32 162,86 244,96 162,106 216,160 144,124 128,184 112,124 40,160 94,106 12,96 94,86 40,32 112,68\" fill=\"#ffe066\" opacity=\"0.85\"/>\n" \
        "  <polygon points=\"128,28 139,76 192,52 152,90 218,96 152,102 192,140 139,116 128,164 117,116 64,140 104,102 38,96 104,90 64,52 117,76\" fill=\"#ffffff\"/>\n" \
        "  <g stroke=\"#0b0f18\" stroke-width=\"3.5\" fill=\"url(#ch_lb)\">\n" \
        "    <rect x=\"10\" y=\"16\" width=\"42\" height=\"22\" rx=\"11\" transform=\"rotate(35 31 27)\"/>\n" \
        "    <rect x=\"42\" y=\"40\" width=\"42\" height=\"22\" rx=\"11\" transform=\"rotate(35 63 51)\"/>\n" \
        "    <rect x=\"172\" y=\"130\" width=\"42\" height=\"22\" rx=\"11\" transform=\"rotate(35 193 141)\"/>\n" \
        "    <rect x=\"204\" y=\"154\" width=\"42\" height=\"22\" rx=\"11\" transform=\"rotate(35 225 165)\"/>\n" \
        "    <rect x=\"10\" y=\"154\" width=\"42\" height=\"22\" rx=\"11\" transform=\"rotate(-35 31 165)\"/>\n" \
        "    <rect x=\"42\" y=\"130\" width=\"42\" height=\"22\" rx=\"11\" transform=\"rotate(-35 63 141)\"/>\n" \
        "    <rect x=\"172\" y=\"40\" width=\"42\" height=\"22\" rx=\"11\" transform=\"rotate(-35 193 51)\"/>\n" \
        "    <rect x=\"204\" y=\"16\" width=\"42\" height=\"22\" rx=\"11\" transform=\"rotate(-35 225 27)\"/>\n" \
        "  </g>\n" \
        "  <path d=\"M86,66 L108,58 L104,76 L88,82 Z\" fill=\"#667282\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M170,126 L148,134 L152,116 L168,110 Z\" fill=\"#667282\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M94,132 L110,144 L98,154 L84,142 Z\" fill=\"#667282\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M164,58 L148,46 L160,36 L174,48 Z\" fill=\"#667282\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"128\" cy=\"96\" r=\"20\" fill=\"#ffffff\" stroke=\"#ff6a00\" stroke-width=\"4\"/>\n" \
        "  <circle cx=\"74\" cy=\"96\" r=\"4\" fill=\"#fff3a1\"/><circle cx=\"182\" cy=\"96\" r=\"4\" fill=\"#fff3a1\"/>\n"
    emit("game/assets/cards/card_limit_break.svg", svg_wrap(d, b))
}

# 9. malaise 萎靡
function art_malaise(    d, b) {
    d = "    <radialGradient id=\"bg_mal\" cx=\"50%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#234029\"/><stop offset=\"55%\" stop-color=\"#111f16\"/><stop offset=\"100%\" stop-color=\"#080d0b\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sl_mal\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#6ee655\"/><stop offset=\"55%\" stop-color=\"#2a6e34\"/><stop offset=\"100%\" stop-color=\"#12331a\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_mal)\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"170\" rx=\"104\" ry=\"18\" fill=\"#1b4d24\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"168\" rx=\"66\" ry=\"9\" fill=\"#4cb848\" opacity=\"0.6\"/>\n" \
        "  <g transform=\"translate(128,96) rotate(14)\">\n" \
        "    <rect x=\"-38\" y=\"-58\" width=\"76\" height=\"10\" rx=\"3\" fill=\"#574238\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "    <rect x=\"-38\" y=\"48\" width=\"76\" height=\"10\" rx=\"3\" fill=\"#574238\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "    <path d=\"M-30,-48 C-30,-16 -10,-6 -6,0 C-10,6 -30,16 -30,48 L30,48 C30,16 10,6 6,0 C10,-6 30,-16 30,-48 Z\" fill=\"#a9e6d0\" fill-opacity=\"0.35\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "    <path d=\"M-22,-20 C-14,-10 -6,-4 0,0 C6,-4 14,-10 22,-20 Z\" fill=\"#78f05b\"/>\n" \
        "    <path d=\"M-24,46 C-16,28 -6,22 0,20 C6,22 16,28 24,46 Z\" fill=\"#5ad448\"/>\n" \
        "    <polyline points=\"-18,-36 -6,-26 -14,-16 -2,-6\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "    <polyline points=\"18,12 8,24 16,34\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  </g>\n" \
        "  <path d=\"M72,22 C86,46 88,74 102,88 C86,100 68,128 70,166 L84,166 C86,136 100,112 114,96 L112,76 C96,60 94,38 86,18 Z\" fill=\"url(#sl_mal)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M184,18 C172,44 166,70 152,86 C168,104 182,130 176,166 L160,166 C162,134 152,110 138,94 L144,74 C158,56 164,34 170,14 Z\" fill=\"url(#sl_mal)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"48\" y=\"114\" width=\"24\" height=\"12\" rx=\"6\" fill=\"#455248\" stroke=\"#0b0f18\" stroke-width=\"2.5\" transform=\"rotate(55 60 120)\"/>\n" \
        "  <rect x=\"184\" y=\"114\" width=\"24\" height=\"12\" rx=\"6\" fill=\"#455248\" stroke=\"#0b0f18\" stroke-width=\"2.5\" transform=\"rotate(-55 196 120)\"/>\n" \
        "  <circle cx=\"116\" cy=\"158\" r=\"6\" fill=\"#8eff6e\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"148\" cy=\"162\" r=\"4.5\" fill=\"#8eff6e\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M124,132 L120,164\" stroke=\"#8eff6e\" stroke-width=\"3\" stroke-dasharray=\"5 4\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_malaise.svg", svg_wrap(d, b))
}

# 10. mangle 凌虐
function art_mangle(    d, b) {
    d = "    <radialGradient id=\"bg_mng\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#591118\"/><stop offset=\"55%\" stop-color=\"#240b10\"/><stop offset=\"100%\" stop-color=\"#0c0609\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"cl_mng\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff5757\"/><stop offset=\"65%\" stop-color=\"#cc1020\"/><stop offset=\"100%\" stop-color=\"#59040b\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_mng)\"/>\n" \
        "  <polygon points=\"38,44 102,30 116,90 50,104\" fill=\"#5d6d7e\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"144,96 206,82 218,152 152,164\" fill=\"#4b5866\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"46,124 92,138 76,174 34,158\" fill=\"#778899\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M206,18 C154,48 92,88 30,136 C82,112 146,72 218,32 Z\" fill=\"url(#cl_mng)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M230,44 C174,78 112,118 46,166 C100,140 166,98 238,58 Z\" fill=\"url(#cl_mng)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M236,80 C186,112 132,148 76,184 C126,162 182,126 242,92 Z\" fill=\"url(#cl_mng)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M208,24 L62,118\" stroke=\"#ffd4d4\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M230,52 L82,148\" stroke=\"#ffd4d4\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M164,18 L208,14 L224,48 L194,74 L172,54 Z\" fill=\"#323945\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"172,34 128,54 166,48\" fill=\"#dce6f2\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"184,54 138,80 178,68\" fill=\"#dce6f2\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"198,70 156,104 192,84\" fill=\"#dce6f2\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"116\" cy=\"106\" r=\"4.5\" fill=\"#ffdd55\"/><circle cx=\"146\" cy=\"134\" r=\"4\" fill=\"#ffdd55\"/>\n" \
        "  <polygon points=\"120,66 132,58 128,74\" fill=\"#b8c7d9\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_mangle.svg", svg_wrap(d, b))
}

# 11. master_planner 谋划专家
function art_master_planner(    d, b) {
    d = "    <linearGradient id=\"bg_mp\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0f2d30\"/><stop offset=\"60%\" stop-color=\"#13222b\"/><stop offset=\"100%\" stop-color=\"#091017\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"gd_mp\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fff3a3\"/><stop offset=\"55%\" stop-color=\"#e6a82e\"/><stop offset=\"100%\" stop-color=\"#7d4e0d\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_mp)\"/>\n" \
        "  <polygon points=\"22,126 128,68 234,126 128,182\" fill=\"#1d423e\" stroke=\"#d9a648\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"75,97 128,68 181,97 128,126\" fill=\"#2c5e58\" opacity=\"0.8\"/>\n" \
        "  <polygon points=\"75,154 128,126 181,154 128,182\" fill=\"#2c5e58\" opacity=\"0.8\"/>\n" \
        "  <line x1=\"49\" y1=\"111\" x2=\"155\" y2=\"168\" stroke=\"#4eb8a6\" stroke-width=\"1.5\" opacity=\"0.6\"/>\n" \
        "  <line x1=\"101\" y1=\"83\" x2=\"207\" y2=\"140\" stroke=\"#4eb8a6\" stroke-width=\"1.5\" opacity=\"0.6\"/>\n" \
        "  <line x1=\"207\" y1=\"111\" x2=\"101\" y2=\"168\" stroke=\"#4eb8a6\" stroke-width=\"1.5\" opacity=\"0.6\"/>\n" \
        "  <line x1=\"155\" y1=\"83\" x2=\"49\" y2=\"140\" stroke=\"#4eb8a6\" stroke-width=\"1.5\" opacity=\"0.6\"/>\n" \
        "  <path d=\"M86,128 Q128,154 166,118\" fill=\"none\" stroke=\"#5ef2ff\" stroke-width=\"3.5\" stroke-dasharray=\"7 5\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"174,110 156,114 168,128\" fill=\"#5ef2ff\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"176\" cy=\"112\" r=\"10\" fill=\"none\" stroke=\"#ff4d4d\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"176\" cy=\"112\" r=\"4\" fill=\"#ff4d4d\"/>\n" \
        "  <path d=\"M68,132 L104,132 L98,118 L92,84 L100,74 L72,74 L80,84 L74,118 Z\" fill=\"url(#gd_mp)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"70,74 74,56 82,66 86,52 90,66 98,56 102,74\" fill=\"#ffe875\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M164,16 L180,34 L144,98 L138,94 Z\" fill=\"#f0c451\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M180,34 L218,86 L210,92 L174,40 Z\" fill=\"#d49b2a\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"172\" cy=\"26\" r=\"9\" fill=\"#fff099\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
    emit("game/assets/cards/card_master_planner.svg", svg_wrap(d, b))
}

# 12. memento_mori 铭记死亡
function art_memento_mori(    d, b) {
    d = "    <radialGradient id=\"bg_mm\" cx=\"50%\" cy=\"45%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#38223d\"/><stop offset=\"55%\" stop-color=\"#1a1221\"/><stop offset=\"100%\" stop-color=\"#0a080f\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sk_mm\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f5f7ff\"/><stop offset=\"65%\" stop-color=\"#b8c2d9\"/><stop offset=\"100%\" stop-color=\"#6c758c\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_mm)\"/>\n" \
        "  <polygon points=\"42,162 178,36 192,48 56,174\" fill=\"#8c9bb0\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <polygon points=\"178,36 194,20 202,38 192,48\" fill=\"#dce6f5\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"26\" y=\"148\" width=\"42\" height=\"10\" rx=\"3\" fill=\"#c99634\" stroke=\"#0b0f18\" stroke-width=\"3\" transform=\"rotate(43 47 153)\"/>\n" \
        "  <path d=\"M80,96 C80,62 100,46 128,46 C156,46 176,62 176,96 C176,114 166,124 158,132 L154,154 L102,154 L98,132 C90,124 80,114 80,96 Z\" fill=\"url(#sk_mm)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <ellipse cx=\"108\" cy=\"98\" rx=\"13\" ry=\"15\" fill=\"#121324\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <ellipse cx=\"148\" cy=\"98\" rx=\"13\" ry=\"15\" fill=\"#121324\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"108\" cy=\"98\" r=\"5\" fill=\"#5ceeff\"/><circle cx=\"148\" cy=\"98\" r=\"5\" fill=\"#5ceeff\"/>\n" \
        "  <polygon points=\"128,108 121,124 135,124\" fill=\"#121324\"/>\n" \
        "  <line x1=\"114\" y1=\"138\" x2=\"114\" y2=\"154\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"128\" y1=\"138\" x2=\"128\" y2=\"154\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"142\" y1=\"138\" x2=\"142\" y2=\"154\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"92,54 96,24 114,42 128,18 142,42 160,24 164,54\" fill=\"#ffcf4d\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M64,132 C84,122 104,134 128,128 C154,122 178,136 196,118\" fill=\"none\" stroke=\"#2f6b3d\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"168\" cy=\"128\" r=\"15\" fill=\"#b81d38\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M160,124 C164,116 176,118 176,128 C176,136 164,138 160,130 C164,126 170,126 170,130\" fill=\"none\" stroke=\"#ff758f\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"86\" cy=\"130\" r=\"10\" fill=\"#9e1932\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_memento_mori.svg", svg_wrap(d, b))
}

# 13. mirage 蜃景
function art_mirage(    d, b) {
    d = "    <linearGradient id=\"bg_mir\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a0d36\"/><stop offset=\"55%\" stop-color=\"#4b1d6b\"/><stop offset=\"100%\" stop-color=\"#8c3d68\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"mk_mir\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f5e6ff\"/><stop offset=\"55%\" stop-color=\"#b87dff\"/><stop offset=\"100%\" stop-color=\"#593099\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_mir)\"/>\n" \
        "  <path d=\"M0,148 Q64,126 128,144 Q192,162 256,138 L256,192 L0,192 Z\" fill=\"#3d184d\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M0,166 Q72,152 146,166 Q204,176 256,158 L256,192 L0,192 Z\" fill=\"#240d33\"/>\n" \
        "  <path d=\"M36,142 Q128,132 220,142\" fill=\"none\" stroke=\"#c79eff\" stroke-width=\"2.5\" opacity=\"0.55\"/>\n" \
        "  <path d=\"M56,154 Q128,146 200,154\" fill=\"none\" stroke=\"#80f0ff\" stroke-width=\"2\" opacity=\"0.5\"/>\n" \
        "  <g opacity=\"0.42\" transform=\"translate(-44,4)\">\n" \
        "    <path d=\"M96,42 C110,30 146,30 160,42 L154,104 C146,120 136,128 128,130 C120,128 110,120 102,104 Z\" fill=\"#70e8ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "    <polygon points=\"108,74 122,78 112,84\" fill=\"#120a24\"/><polygon points=\"148,74 134,78 144,84\" fill=\"#120a24\"/>\n" \
        "  </g>\n" \
        "  <g opacity=\"0.42\" transform=\"translate(44,4)\">\n" \
        "    <path d=\"M96,42 C110,30 146,30 160,42 L154,104 C146,120 136,128 128,130 C120,128 110,120 102,104 Z\" fill=\"#ff8ae2\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "    <polygon points=\"108,74 122,78 112,84\" fill=\"#120a24\"/><polygon points=\"148,74 134,78 144,84\" fill=\"#120a24\"/>\n" \
        "  </g>\n" \
        "  <path d=\"M94,38 C110,24 146,24 162,38 L156,104 C148,122 136,130 128,134 C120,130 108,122 100,104 Z\" fill=\"url(#mk_mir)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"106,72 122,78 110,85\" fill=\"#160b2e\" stroke=\"#73f2ff\" stroke-width=\"1.5\"/>\n" \
        "  <polygon points=\"150,72 134,78 146,85\" fill=\"#160b2e\" stroke=\"#73f2ff\" stroke-width=\"1.5\"/>\n" \
        "  <path d=\"M128,36 L122,58 L128,66 L134,58 Z\" fill=\"#66f0ff\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M114,106 Q128,114 142,106\" fill=\"none\" stroke=\"#241042\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"50\" cy=\"32\" r=\"3\" fill=\"#ffe8a3\"/><circle cx=\"210\" cy=\"36\" r=\"3.5\" fill=\"#80f0ff\"/>\n"
    emit("game/assets/cards/card_mirage.svg", svg_wrap(d, b))
}

# 14. molten_fist 熔融之拳
function art_molten_fist(    d, b) {
    d = "    <radialGradient id=\"bg_mf\" cx=\"50%\" cy=\"46%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff881a\"/><stop offset=\"45%\" stop-color=\"#7d1c0c\"/><stop offset=\"100%\" stop-color=\"#170707\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"lv_mf\" cx=\"45%\" cy=\"40%\" r=\"65%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fff8b8\"/><stop offset=\"45%\" stop-color=\"#ff9e1b\"/><stop offset=\"100%\" stop-color=\"#d9260b\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_mf)\"/>\n" \
        "  <polygon points=\"128,12 146,54 198,28 176,72 238,88 184,114 220,162 156,138 128,184 100,138 36,162 72,114 18,88 80,72 58,28 110,54\" fill=\"#ff5514\" opacity=\"0.75\"/>\n" \
        "  <path d=\"M62,74 C62,48 84,38 104,44 C114,34 138,34 148,44 C168,38 192,48 194,74 L196,118 C194,140 174,152 148,152 L106,152 C78,152 60,138 60,114 Z\" fill=\"#36282b\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <rect x=\"68\" y=\"52\" width=\"28\" height=\"42\" rx=\"10\" fill=\"#4a373b\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <rect x=\"98\" y=\"44\" width=\"30\" height=\"48\" rx=\"10\" fill=\"#4a373b\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <rect x=\"130\" y=\"46\" width=\"30\" height=\"46\" rx=\"10\" fill=\"#4a373b\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <rect x=\"162\" y=\"54\" width=\"26\" height=\"40\" rx=\"10\" fill=\"#4a373b\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <path d=\"M74,102 L152,96 C168,96 172,118 156,124 L82,126 C66,126 64,104 74,102 Z\" fill=\"#574044\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <path d=\"M96,48 L98,94 M128,46 L128,96 M160,52 L158,94 M78,96 L176,94\" stroke=\"url(#lv_mf)\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M90,148 C88,166 96,180 100,180 C104,180 112,166 108,148 Z\" fill=\"url(#lv_mf)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M142,148 C138,168 148,186 154,186 C160,186 168,168 162,148 Z\" fill=\"url(#lv_mf)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"124\" cy=\"170\" r=\"7\" fill=\"#fff078\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"52\" cy=\"50\" r=\"5\" fill=\"#ffe066\"/><circle cx=\"208\" cy=\"54\" r=\"6\" fill=\"#ffae33\"/><circle cx=\"216\" cy=\"132\" r=\"4.5\" fill=\"#fff078\"/>\n"
    emit("game/assets/cards/card_molten_fist.svg", svg_wrap(d, b))
}

# 15. murder 谋杀
function art_murder(    d, b) {
    d = "    <radialGradient id=\"bg_mur\" cx=\"50%\" cy=\"42%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#4d0c19\"/><stop offset=\"60%\" stop-color=\"#1a0812\"/><stop offset=\"100%\" stop-color=\"#08040a\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"bl_mur\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#e6f0ff\"/><stop offset=\"65%\" stop-color=\"#8b9bb4\"/><stop offset=\"100%\" stop-color=\"#ff1f3d\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_mur)\"/>\n" \
        "  <circle cx=\"128\" cy=\"84\" r=\"62\" fill=\"#a3122a\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"116\" cy=\"72\" r=\"46\" fill=\"#d9213c\" opacity=\"0.45\"/>\n" \
        "  <path d=\"M122,42 L134,42 L136,68 C144,82 120,98 134,118 C140,130 132,146 128,162 C122,146 112,130 122,114 C132,98 110,82 122,68 Z\" fill=\"url(#bl_mur)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M98,40 L158,40 L148,50 L108,50 Z\" fill=\"#3b3042\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"121\" y=\"14\" width=\"14\" height=\"26\" rx=\"3\" fill=\"#211926\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"128\" cy=\"12\" r=\"7\" fill=\"#d92638\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M128,164 C122,174 122,184 128,184 C134,184 134,174 128,164 Z\" fill=\"#ff1f3d\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M36,64 C52,52 72,58 84,78 C66,76 50,82 36,64 Z\" fill=\"#12101a\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M220,92 C202,80 182,86 170,106 C188,104 204,110 220,92 Z\" fill=\"#12101a\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M52,134 C68,124 84,132 92,148 C76,144 62,148 52,134 Z\" fill=\"#1a1524\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"96\" y1=\"80\" x2=\"76\" y2=\"118\" stroke=\"#ff4d6a\" stroke-width=\"2.5\" stroke-linecap=\"round\" opacity=\"0.8\"/>\n" \
        "  <line x1=\"160\" y1=\"80\" x2=\"180\" y2=\"118\" stroke=\"#ff4d6a\" stroke-width=\"2.5\" stroke-linecap=\"round\" opacity=\"0.8\"/>\n"
    emit("game/assets/cards/card_murder.svg", svg_wrap(d, b))
}

# 16. neutralize 中和
function art_neutralize(    d, b) {
    d = "    <linearGradient id=\"bg_neu\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b121a\"/><stop offset=\"50%\" stop-color=\"#132126\"/><stop offset=\"100%\" stop-color=\"#0d3328\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"bm_neu\" x1=\"0%\" y1=\"50%\" x2=\"100%\" y2=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff2e4c\"/><stop offset=\"100%\" stop-color=\"#ff8f5c\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_neu)\"/>\n" \
        "  <polygon points=\"0,66 132,84 120,108 0,126\" fill=\"url(#bm_neu)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"0,84 124,92 124,100 0,108\" fill=\"#ffd6cc\" opacity=\"0.85\"/>\n" \
        "  <circle cx=\"138\" cy=\"96\" r=\"46\" fill=\"none\" stroke=\"#4affb8\" stroke-width=\"4\" opacity=\"0.85\"/>\n" \
        "  <circle cx=\"138\" cy=\"96\" r=\"30\" fill=\"#21c48b\" opacity=\"0.35\"/>\n" \
        "  <path d=\"M126,42 Q154,96 126,150\" fill=\"none\" stroke=\"#c4ffea\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <g transform=\"translate(168,96) rotate(18)\">\n" \
        "    <polygon points=\"0,-44 12,-12 44,0 12,12 0,44 -12,12 -44,0 -12,-12\" fill=\"#3bf09f\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "    <polygon points=\"0,-32 6,-6 32,0 6,6 0,32 -6,6 -32,0 -6,-6\" fill=\"#d9fff0\"/>\n" \
        "    <circle cx=\"0\" cy=\"0\" r=\"8\" fill=\"#112420\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  </g>\n" \
        "  <path d=\"M126,76 L92,40 M122,116 L90,154\" stroke=\"#ff8866\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"104\" cy=\"46\" r=\"6\" fill=\"#66ffd1\" opacity=\"0.85\"/>\n" \
        "  <circle cx=\"116\" cy=\"156\" r=\"5\" fill=\"#66ffd1\" opacity=\"0.85\"/>\n" \
        "  <circle cx=\"156\" cy=\"40\" r=\"4\" fill=\"#b8ffe8\"/>\n" \
        "  <path d=\"M198,66 L244,50 M204,126 L246,142\" stroke=\"#4affb8\" stroke-width=\"3\" stroke-linecap=\"round\" opacity=\"0.8\"/>\n"
    emit("game/assets/cards/card_neutralize.svg", svg_wrap(d, b))
}

# 17. nightmare 夜魇
function art_nightmare(    d, b) {
    d = "    <radialGradient id=\"bg_nm\" cx=\"50%\" cy=\"35%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b1259\"/><stop offset=\"55%\" stop-color=\"#1a092b\"/><stop offset=\"100%\" stop-color=\"#080412\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"cl_nm\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#e49eff\"/><stop offset=\"40%\" stop-color=\"#5c1f8a\"/><stop offset=\"100%\" stop-color=\"#160726\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_nm)\"/>\n" \
        "  <path d=\"M164,22 A42,42 0 1,0 164,86 A32,32 0 1,1 164,22 Z\" fill=\"#ff294d\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M0,140 C40,114 82,138 128,122 C174,106 218,136 256,118 L256,192 L0,192 Z\" fill=\"#2a0e45\" opacity=\"0.9\"/>\n" \
        "  <path d=\"M0,164 C52,142 104,166 156,148 C202,134 234,158 256,148 L256,192 L0,192 Z\" fill=\"#150624\"/>\n" \
        "  <path d=\"M46,184 L52,136 L34,88 L46,84 L60,118 L58,68 L70,68 L74,118 L86,80 L96,86 L78,138 L78,184 Z\" fill=\"url(#cl_nm)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M112,186 L114,124 L96,68 L110,64 L124,108 L128,44 L142,46 L138,108 L156,64 L168,70 L146,126 L146,186 Z\" fill=\"url(#cl_nm)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M180,184 L182,136 L168,90 L180,86 L194,120 L204,72 L216,74 L208,122 L226,90 L234,98 L210,142 L208,184 Z\" fill=\"url(#cl_nm)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <ellipse cx=\"104\" cy=\"156\" rx=\"12\" ry=\"6\" fill=\"#ff4284\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <ellipse cx=\"104\" cy=\"156\" rx=\"3\" ry=\"5\" fill=\"#12041a\"/>\n" \
        "  <ellipse cx=\"156\" cy=\"156\" rx=\"12\" ry=\"6\" fill=\"#ff4284\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <ellipse cx=\"156\" cy=\"156\" rx=\"3\" ry=\"5\" fill=\"#12041a\"/>\n" \
        "  <circle cx=\"46\" cy=\"42\" r=\"3\" fill=\"#ff7aa2\"/><circle cx=\"216\" cy=\"46\" r=\"3.5\" fill=\"#c882ff\"/>\n"
    emit("game/assets/cards/card_nightmare.svg", svg_wrap(d, b))
}

# 18. not_yet 时候未到
function art_not_yet(    d, b) {
    d = "    <radialGradient id=\"bg_ny\" cx=\"50%\" cy=\"48%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#4d381e\"/><stop offset=\"55%\" stop-color=\"#211b19\"/><stop offset=\"100%\" stop-color=\"#0c0b10\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"ga_ny\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#d6e2f0\"/><stop offset=\"50%\" stop-color=\"#758496\"/><stop offset=\"100%\" stop-color=\"#313945\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_ny)\"/>\n" \
        "  <circle cx=\"128\" cy=\"88\" r=\"66\" fill=\"none\" stroke=\"#f0b849\" stroke-width=\"4\" opacity=\"0.65\"/>\n" \
        "  <circle cx=\"128\" cy=\"88\" r=\"56\" fill=\"none\" stroke=\"#ffe08a\" stroke-width=\"2\" stroke-dasharray=\"4 10\" opacity=\"0.75\"/>\n" \
        "  <line x1=\"128\" y1=\"88\" x2=\"128\" y2=\"40\" stroke=\"#ffd166\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"128\" y1=\"88\" x2=\"162\" y2=\"70\" stroke=\"#ff8c42\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <g transform=\"rotate(-22 128 128)\">\n" \
        "    <rect x=\"16\" y=\"118\" width=\"136\" height=\"24\" rx=\"4\" fill=\"#702121\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "    <rect x=\"148\" y=\"122\" width=\"24\" height=\"16\" fill=\"#fff099\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "    <rect x=\"170\" y=\"100\" width=\"14\" height=\"60\" rx=\"4\" fill=\"#e8b443\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "    <rect x=\"184\" y=\"120\" width=\"46\" height=\"20\" rx=\"4\" fill=\"#3b241d\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "    <circle cx=\"234\" cy=\"130\" r=\"10\" fill=\"#e8b443\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  </g>\n" \
        "  <path d=\"M96,174 L104,126 L88,82 C86,74 98,70 102,78 L112,102 L114,56 C114,48 128,48 128,56 L130,98 L138,58 C140,50 152,54 150,62 L144,104 L158,74 C162,68 172,74 168,82 L152,130 L148,174 Z\" fill=\"url(#ga_ny)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M102,130 L150,130\" stroke=\"#f0b849\" stroke-width=\"4\"/>\n" \
        "  <circle cx=\"160\" cy=\"112\" r=\"6\" fill=\"#fff7bd\"/>\n"
    emit("game/assets/cards/card_not_yet.svg", svg_wrap(d, b))
}

# 19. noxious_fumes 毒雾
function art_noxious_fumes(    d, b) {
    d = "    <radialGradient id=\"bg_nf\" cx=\"50%\" cy=\"55%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#235920\"/><stop offset=\"55%\" stop-color=\"#102b14\"/><stop offset=\"100%\" stop-color=\"#071209\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"cl_nf\" cx=\"50%\" cy=\"40%\" r=\"65%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#c4ff57\"/><stop offset=\"55%\" stop-color=\"#45d94c\"/><stop offset=\"100%\" stop-color=\"#156623\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_nf)\"/>\n" \
        "  <circle cx=\"54\" cy=\"146\" r=\"46\" fill=\"#1e6e29\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"202\" cy=\"144\" r=\"48\" fill=\"#1e6e29\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"128\" cy=\"150\" r=\"58\" fill=\"#2a8f34\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"84\" cy=\"110\" r=\"40\" fill=\"url(#cl_nf)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"172\" cy=\"110\" r=\"40\" fill=\"url(#cl_nf)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"128\" cy=\"88\" r=\"48\" fill=\"url(#cl_nf)\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <path d=\"M98,124 L98,144 L158,144 L158,124\" fill=\"#79f257\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M96,86 C100,74 114,76 118,88 C114,98 100,98 96,86 Z\" fill=\"#0c1f10\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M160,86 C156,74 142,76 138,88 C142,98 156,98 160,86 Z\" fill=\"#0c1f10\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"107\" cy=\"87\" r=\"3.5\" fill=\"#e8ff6e\"/><circle cx=\"149\" cy=\"87\" r=\"3.5\" fill=\"#e8ff6e\"/>\n" \
        "  <polygon points=\"128,94 121,110 135,110\" fill=\"#0c1f10\"/>\n" \
        "  <line x1=\"112\" y1=\"122\" x2=\"112\" y2=\"142\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <line x1=\"128\" y1=\"122\" x2=\"128\" y2=\"142\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <line x1=\"144\" y1=\"122\" x2=\"144\" y2=\"142\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <circle cx=\"56\" cy=\"54\" r=\"10\" fill=\"#a8ff4a\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"198\" cy=\"48\" r=\"12\" fill=\"#a8ff4a\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"178\" cy=\"24\" r=\"6\" fill=\"#d9ff80\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"76\" cy=\"28\" r=\"5\" fill=\"#d9ff80\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_noxious_fumes.svg", svg_wrap(d, b))
}

# 20. offering 祭品
function art_offering(    d, b) {
    d = "    <radialGradient id=\"bg_off\" cx=\"50%\" cy=\"35%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#6e2314\"/><stop offset=\"55%\" stop-color=\"#290d14\"/><stop offset=\"100%\" stop-color=\"#0c050a\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"ch_off\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffe380\"/><stop offset=\"50%\" stop-color=\"#c98324\"/><stop offset=\"100%\" stop-color=\"#59310b\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"fl_off\" x1=\"0%\" y1=\"100%\" x2=\"0%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff6600\"/><stop offset=\"55%\" stop-color=\"#ffd53d\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_off)\"/>\n" \
        "  <polygon points=\"32,162 224,162 240,192 16,192\" fill=\"#3f3b47\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <rect x=\"54\" y=\"148\" width=\"148\" height=\"16\" rx=\"2\" fill=\"#575263\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M128,12 C152,38 164,58 154,84 C146,100 110,100 102,84 C92,58 104,38 128,12 Z\" fill=\"url(#fl_off)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M128,32 C142,50 146,66 138,82 C132,90 124,90 118,82 C110,66 114,50 128,32 Z\" fill=\"#fffbe0\"/>\n" \
        "  <path d=\"M86,84 L170,84 L160,118 C154,132 102,132 96,118 Z\" fill=\"url(#ch_off)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <rect x=\"120\" y=\"126\" width=\"16\" height=\"18\" fill=\"url(#ch_off)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"100,148 156,148 144,138 112,138\" fill=\"url(#ch_off)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"84\" rx=\"42\" ry=\"9\" fill=\"#e0142c\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M98,86 C98,104 104,116 108,116 C112,116 112,102 114,90 Z\" fill=\"#ff1f3d\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M144,88 C144,108 150,122 154,122 C158,122 158,106 158,88 Z\" fill=\"#ff1f3d\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"80\" cy=\"54\" r=\"4.5\" fill=\"#ffe066\"/><circle cx=\"178\" cy=\"48\" r=\"5\" fill=\"#ffe066\"/><circle cx=\"166\" cy=\"24\" r=\"3.5\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_offering.svg", svg_wrap(d, b))
}

# 21. one_two_punch 连环拳
function art_one_two_punch(    d, b) {
    d = "    <radialGradient id=\"bg_otp\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#5c1d18\"/><stop offset=\"55%\" stop-color=\"#240e17\"/><stop offset=\"100%\" stop-color=\"#0b0710\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"fs_otp\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff884d\"/><stop offset=\"55%\" stop-color=\"#d92626\"/><stop offset=\"100%\" stop-color=\"#6e0f14\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_otp)\"/>\n" \
        "  <path d=\"M22,144 C74,110 132,74 206,52\" fill=\"none\" stroke=\"#ffcf4d\" stroke-width=\"6\" stroke-linecap=\"round\" opacity=\"0.8\"/>\n" \
        "  <ellipse cx=\"184\" cy=\"62\" rx=\"32\" ry=\"14\" fill=\"none\" stroke=\"#fff3b0\" stroke-width=\"3.5\" transform=\"rotate(-25 184 62)\"/>\n" \
        "  <g transform=\"translate(182,60) rotate(-18)\">\n" \
        "    <rect x=\"-26\" y=\"-22\" width=\"52\" height=\"44\" rx=\"12\" fill=\"#e85a2a\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "    <line x1=\"-10\" y1=\"-22\" x2=\"-10\" y2=\"4\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "    <line x1=\"8\" y1=\"-22\" x2=\"8\" y2=\"4\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "    <rect x=\"-24\" y=\"4\" width=\"38\" height=\"14\" rx=\"6\" fill=\"#ff9e5e\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  </g>\n" \
        "  <ellipse cx=\"96\" cy=\"118\" rx=\"58\" ry=\"24\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"4\" transform=\"rotate(-12 96 118)\" opacity=\"0.9\"/>\n" \
        "  <ellipse cx=\"92\" cy=\"124\" rx=\"42\" ry=\"16\" fill=\"none\" stroke=\"#ffae33\" stroke-width=\"3.5\" transform=\"rotate(-12 92 124)\"/>\n" \
        "  <g transform=\"translate(88,118) rotate(-10)\">\n" \
        "    <rect x=\"-44\" y=\"-32\" width=\"78\" height=\"60\" rx=\"16\" fill=\"url(#fs_otp)\" stroke=\"#0b0f18\" stroke-width=\"4\"/>\n" \
        "    <rect x=\"-38\" y=\"-30\" width=\"18\" height=\"30\" rx=\"6\" fill=\"#ff7b47\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "    <rect x=\"-18\" y=\"-32\" width=\"18\" height=\"32\" rx=\"6\" fill=\"#ff7b47\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "    <rect x=\"2\" y=\"-30\" width=\"18\" height=\"30\" rx=\"6\" fill=\"#ff7b47\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "    <rect x=\"-32\" y=\"2\" width=\"52\" height=\"20\" rx=\"8\" fill=\"#ffad66\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "    <rect x=\"-48\" y=\"24\" width=\"62\" height=\"16\" rx=\"4\" fill=\"#f5c542\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  </g>\n" \
        "  <polygon points=\"148,110 172,98 164,122 184,132 154,132\" fill=\"#fff066\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_one_two_punch.svg", svg_wrap(d, b))
}

# 22. outbreak 毒性爆发
function art_outbreak(    d, b) {
    d = "    <radialGradient id=\"bg_ob\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#88ff2e\"/><stop offset=\"35%\" stop-color=\"#1e6920\"/><stop offset=\"100%\" stop-color=\"#071409\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"co_ob\" cx=\"45%\" cy=\"45%\" r=\"60%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f5ffad\"/><stop offset=\"55%\" stop-color=\"#79ff2b\"/><stop offset=\"100%\" stop-color=\"#1c8f29\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_ob)\"/>\n" \
        "  <polygon points=\"128,6 140,66 196,18 158,76 248,68 168,96 244,136 160,118 190,180 136,128 118,186 112,126 50,174 94,114 14,132 88,94 18,52 98,74 70,14 118,64\" fill=\"#66f233\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M128,62 C152,62 164,78 164,96 C164,116 148,132 128,132 C106,132 92,116 92,96 C92,76 106,62 128,62 Z\" fill=\"url(#co_ob)\" stroke=\"#0b0f18\" stroke-width=\"4\"/>\n" \
        "  <polyline points=\"108,80 124,96 112,116\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <polyline points=\"146,78 132,96 148,112\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"128\" cy=\"96\" r=\"11\" fill=\"#ffffff\"/>\n" \
        "  <circle cx=\"38\" cy=\"32\" r=\"9\" fill=\"#b8ff4d\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"222\" cy=\"34\" r=\"8\" fill=\"#b8ff4d\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"30\" cy=\"160\" r=\"10\" fill=\"#8cff33\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"228\" cy=\"162\" r=\"9\" fill=\"#8cff33\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"128\" cy=\"24\" r=\"6\" fill=\"#e8ff99\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"216\" cy=\"98\" r=\"6.5\" fill=\"#e8ff99\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_outbreak.svg", svg_wrap(d, b))
}

# 23. pacts_end 契约终结
function art_pacts_end(    d, b) {
    d = "    <radialGradient id=\"bg_pe\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#5c1630\"/><stop offset=\"55%\" stop-color=\"#210c1c\"/><stop offset=\"100%\" stop-color=\"#0a050c\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"pa_pe\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#f5e1b8\"/><stop offset=\"100%\" stop-color=\"#b88c56\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pe)\"/>\n" \
        "  <path d=\"M40,42 L152,24 L118,98 L44,126 Z\" fill=\"url(#pa_pe)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M150,82 L212,62 L216,154 L106,168 Z\" fill=\"url(#pa_pe)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <line x1=\"60\" y1=\"56\" x2=\"126\" y2=\"44\" stroke=\"#8c1c3b\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"62\" y1=\"76\" x2=\"116\" y2=\"66\" stroke=\"#8c1c3b\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"62\" y1=\"96\" x2=\"100\" y2=\"88\" stroke=\"#8c1c3b\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"146\" y1=\"104\" x2=\"196\" y2=\"92\" stroke=\"#8c1c3b\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"134\" y1=\"126\" x2=\"198\" y2=\"114\" stroke=\"#8c1c3b\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"122\" y1=\"146\" x2=\"188\" y2=\"136\" stroke=\"#8c1c3b\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"16,166 232,18 242,32 28,178\" fill=\"#ff2b4a\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"22,168 234,24 238,28 26,174\" fill=\"#fff7db\"/>\n" \
        "  <polygon points=\"146,120 164,114 168,132 152,138\" fill=\"#d91c2b\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"116,134 132,126 138,144 122,150\" fill=\"#d91c2b\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"178\" cy=\"42\" r=\"5\" fill=\"#ffd166\"/><circle cx=\"84\" cy=\"150\" r=\"5\" fill=\"#ff5e78\"/>\n"
    emit("game/assets/cards/card_pacts_end.svg", svg_wrap(d, b))
}

# 24. perfected_strike 完美打击
function art_perfected_strike(    d, b) {
    d = "    <radialGradient id=\"bg_ps\" cx=\"50%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#754a14\"/><stop offset=\"55%\" stop-color=\"#291614\"/><stop offset=\"100%\" stop-color=\"#0d080c\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sw_ps\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fff8c4\"/><stop offset=\"50%\" stop-color=\"#ffffff\"/><stop offset=\"100%\" stop-color=\"#ffbe3b\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_ps)\"/>\n" \
        "  <polygon points=\"128,8 148,184 108,184\" fill=\"#ffe066\" opacity=\"0.28\"/>\n" \
        "  <g fill=\"#8fa6bd\" stroke=\"#0b0f18\" stroke-width=\"2.5\" opacity=\"0.8\">\n" \
        "    <polygon points=\"32,52 40,52 38,136 36,148 34,136\"/><rect x=\"24\" y=\"48\" width=\"24\" height=\"6\" rx=\"2\"/>\n" \
        "    <polygon points=\"62,36 72,36 70,144 67,158 64,144\"/><rect x=\"54\" y=\"32\" width=\"26\" height=\"6\" rx=\"2\"/>\n" \
        "    <polygon points=\"184,36 194,36 192,144 189,158 186,144\"/><rect x=\"176\" y=\"32\" width=\"26\" height=\"6\" rx=\"2\"/>\n" \
        "    <polygon points=\"216,52 224,52 222,136 220,148 218,136\"/><rect x=\"208\" y=\"48\" width=\"24\" height=\"6\" rx=\"2\"/>\n" \
        "  </g>\n" \
        "  <polygon points=\"114,50 142,50 138,148 128,178 118,148\" fill=\"url(#sw_ps)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <line x1=\"128\" y1=\"54\" x2=\"128\" y2=\"168\" stroke=\"#e69500\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"84,48 172,48 160,62 96,62\" fill=\"#ffcf40\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <rect x=\"120\" y=\"18\" width=\"16\" height=\"30\" rx=\"3\" fill=\"#b82525\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"128\" cy=\"14\" r=\"9\" fill=\"#ffcf40\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"128,116 138,144 172,150 138,156 128,184 118,156 84,150 118,144\" fill=\"#ffffff\" stroke=\"#ffae19\" stroke-width=\"2\"/>\n"
    emit("game/assets/cards/card_perfected_strike.svg", svg_wrap(d, b))
}

# 25. phantom_blades 幻影之刃
function art_phantom_blades(    d, b) {
    d = "    <radialGradient id=\"bg_pb\" cx=\"50%\" cy=\"60%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#104d5c\"/><stop offset=\"55%\" stop-color=\"#0b2233\"/><stop offset=\"100%\" stop-color=\"#060d17\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"ph_pb\" x1=\"0%\" y1=\"100%\" x2=\"0%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#24b5d6\" stop-opacity=\"0.4\"/><stop offset=\"55%\" stop-color=\"#63f5ff\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pb)\"/>\n" \
        "  <path d=\"M24,156 Q128,108 232,156\" fill=\"none\" stroke=\"#38d9f0\" stroke-width=\"4\" opacity=\"0.5\"/>\n" \
        "  <g transform=\"translate(46,126) rotate(-42)\">\n" \
        "    <polygon points=\"0,-56 10,8 0,24 -10,8\" fill=\"url(#ph_pb)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "    <line x1=\"0\" y1=\"-44\" x2=\"0\" y2=\"16\" stroke=\"#ffffff\" stroke-width=\"2\"/>\n" \
        "  </g>\n" \
        "  <g transform=\"translate(84,106) rotate(-20)\">\n" \
        "    <polygon points=\"0,-66 11,10 0,28 -11,10\" fill=\"url(#ph_pb)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "    <line x1=\"0\" y1=\"-54\" x2=\"0\" y2=\"20\" stroke=\"#ffffff\" stroke-width=\"2\"/>\n" \
        "  </g>\n" \
        "  <g transform=\"translate(128,96)\">\n" \
        "    <polygon points=\"0,-78 14,14 0,34 -14,14\" fill=\"url(#ph_pb)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "    <line x1=\"0\" y1=\"-66\" x2=\"0\" y2=\"24\" stroke=\"#ffffff\" stroke-width=\"2.5\"/>\n" \
        "  </g>\n" \
        "  <g transform=\"translate(172,106) rotate(20)\">\n" \
        "    <polygon points=\"0,-66 11,10 0,28 -11,10\" fill=\"url(#ph_pb)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "    <line x1=\"0\" y1=\"-54\" x2=\"0\" y2=\"20\" stroke=\"#ffffff\" stroke-width=\"2\"/>\n" \
        "  </g>\n" \
        "  <g transform=\"translate(210,126) rotate(42)\">\n" \
        "    <polygon points=\"0,-56 10,8 0,24 -10,8\" fill=\"url(#ph_pb)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "    <line x1=\"0\" y1=\"-44\" x2=\"0\" y2=\"16\" stroke=\"#ffffff\" stroke-width=\"2\"/>\n" \
        "  </g>\n" \
        "  <path d=\"M68,166 C94,142 162,142 188,166 C158,176 98,176 68,166 Z\" fill=\"#45e8ff\" opacity=\"0.45\"/>\n" \
        "  <circle cx=\"66\" cy=\"42\" r=\"4\" fill=\"#b8fbff\"/><circle cx=\"190\" cy=\"42\" r=\"4\" fill=\"#b8fbff\"/><circle cx=\"128\" cy=\"158\" r=\"5\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_phantom_blades.svg", svg_wrap(d, b))
}

# 26. piercing_wail 尖啸
function art_piercing_wail(    d, b) {
    d = "    <radialGradient id=\"bg_pw\" cx=\"34%\" cy=\"50%\" r=\"75%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a4d6e\"/><stop offset=\"55%\" stop-color=\"#0f2036\"/><stop offset=\"100%\" stop-color=\"#070b17\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"mk_pw\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#e3f8ff\"/><stop offset=\"60%\" stop-color=\"#7bc8e8\"/><stop offset=\"100%\" stop-color=\"#2e668c\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pw)\"/>\n" \
        "  <polyline points=\"134,54 152,42 146,74 166,68 156,102 170,118 148,128 156,154 132,144\" fill=\"none\" stroke=\"#e6fcff\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"160,34 186,20 176,60 202,52 186,98 206,120 178,136 188,172 156,158\" fill=\"none\" stroke=\"#69e6ff\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"188,18 222,12 208,54 242,48 218,96 244,126 208,144 224,182 186,170\" fill=\"none\" stroke=\"#33b8ff\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M30,44 C56,22 106,24 122,52 C130,78 134,116 120,148 C100,174 54,174 34,146 C20,116 20,68 30,44 Z\" fill=\"url(#mk_pw)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"46,72 72,62 68,84\" fill=\"#0b1526\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"108,72 82,62 86,84\" fill=\"#0b1526\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"62\" cy=\"73\" r=\"4\" fill=\"#ffffff\"/><circle cx=\"92\" cy=\"73\" r=\"4\" fill=\"#ffffff\"/>\n" \
        "  <ellipse cx=\"82\" cy=\"124\" rx=\"26\" ry=\"32\" fill=\"#09101f\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <ellipse cx=\"84\" cy=\"124\" rx=\"14\" ry=\"20\" fill=\"#45d9ff\" opacity=\"0.65\"/>\n" \
        "  <line x1=\"114\" y1=\"104\" x2=\"240\" y2=\"84\" stroke=\"#ffffff\" stroke-width=\"2.5\" opacity=\"0.8\"/>\n" \
        "  <line x1=\"114\" y1=\"134\" x2=\"238\" y2=\"156\" stroke=\"#ffffff\" stroke-width=\"2.5\" opacity=\"0.8\"/>\n"
    emit("game/assets/cards/card_piercing_wail.svg", svg_wrap(d, b))
}

# 27. pillage 劫掠
function art_pillage(    d, b) {
    d = "    <radialGradient id=\"bg_pil\" cx=\"50%\" cy=\"55%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#593616\"/><stop offset=\"55%\" stop-color=\"#241610\"/><stop offset=\"100%\" stop-color=\"#0d0808\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"ax_pil\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#eef5fc\"/><stop offset=\"60%\" stop-color=\"#7c8c9e\"/><stop offset=\"100%\" stop-color=\"#38414d\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pil)\"/>\n" \
        "  <polygon points=\"32,126 116,112 126,174 42,184\" fill=\"#7d4621\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"138,118 220,130 212,184 128,176\" fill=\"#663718\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <line x1=\"38\" y1=\"150\" x2=\"120\" y2=\"138\" stroke=\"#c99738\" stroke-width=\"6\"/>\n" \
        "  <line x1=\"134\" y1=\"144\" x2=\"216\" y2=\"156\" stroke=\"#c99738\" stroke-width=\"6\"/>\n" \
        "  <path d=\"M114,130 L188,24 L202,34 L128,140 Z\" fill=\"#8c4a27\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <path d=\"M104,70 C138,76 164,98 166,136 C134,142 104,132 82,112 C96,102 102,88 104,70 Z\" fill=\"url(#ax_pil)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M86,110 C106,126 132,134 158,132\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"74\" cy=\"72\" r=\"11\" fill=\"#ffd43b\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"48\" cy=\"92\" r=\"9\" fill=\"#ffbf00\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"98\" cy=\"44\" r=\"8\" fill=\"#ffe066\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"144\" cy=\"54\" r=\"9\" fill=\"#ffd43b\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"64,34 78,46 64,60 50,46\" fill=\"#ff2e4c\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"28,58 40,68 28,80 16,68\" fill=\"#38d9ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <rect x=\"184\" y=\"72\" width=\"38\" height=\"14\" rx=\"5\" fill=\"#f5e1b8\" stroke=\"#0b0f18\" stroke-width=\"2.5\" transform=\"rotate(24 203 79)\"/>\n"
    emit("game/assets/cards/card_pillage.svg", svg_wrap(d, b))
}

# 28. pinpoint 精密瞄准
function art_pinpoint(    d, b) {
    d = "    <radialGradient id=\"bg_pin\" cx=\"50%\" cy=\"50%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#3b121a\"/><stop offset=\"55%\" stop-color=\"#141824\"/><stop offset=\"100%\" stop-color=\"#07090f\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"ln_pin\" cx=\"40%\" cy=\"35%\" r=\"65%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#40687d\" stop-opacity=\"0.45\"/><stop offset=\"100%\" stop-color=\"#101824\" stop-opacity=\"0.85\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pin)\"/>\n" \
        "  <circle cx=\"128\" cy=\"96\" r=\"76\" fill=\"#2a3442\" stroke=\"#0b0f18\" stroke-width=\"4\"/>\n" \
        "  <circle cx=\"128\" cy=\"96\" r=\"64\" fill=\"url(#ln_pin)\" stroke=\"#7c8fa6\" stroke-width=\"3\"/>\n" \
        "  <circle cx=\"128\" cy=\"96\" r=\"42\" fill=\"none\" stroke=\"#ff384c\" stroke-width=\"2.5\" stroke-dasharray=\"12 8\"/>\n" \
        "  <circle cx=\"128\" cy=\"96\" r=\"20\" fill=\"none\" stroke=\"#ff384c\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"24\" y1=\"96\" x2=\"108\" y2=\"96\" stroke=\"#ff2e44\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"148\" y1=\"96\" x2=\"232\" y2=\"96\" stroke=\"#ff2e44\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"128\" y1=\"10\" x2=\"128\" y2=\"76\" stroke=\"#ff2e44\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"128\" y1=\"116\" x2=\"128\" y2=\"182\" stroke=\"#ff2e44\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"96\" y1=\"90\" x2=\"96\" y2=\"102\" stroke=\"#ff7a88\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"160\" y1=\"90\" x2=\"160\" y2=\"102\" stroke=\"#ff7a88\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"122\" y1=\"64\" x2=\"134\" y2=\"64\" stroke=\"#ff7a88\" stroke-width=\"2\"/>\n" \
        "  <line x1=\"122\" y1=\"128\" x2=\"134\" y2=\"128\" stroke=\"#ff7a88\" stroke-width=\"2\"/>\n" \
        "  <polyline points=\"44,44 44,24 64,24\" fill=\"none\" stroke=\"#63f5ff\" stroke-width=\"3.5\"/>\n" \
        "  <polyline points=\"212,44 212,24 192,24\" fill=\"none\" stroke=\"#63f5ff\" stroke-width=\"3.5\"/>\n" \
        "  <polyline points=\"44,148 44,168 64,168\" fill=\"none\" stroke=\"#63f5ff\" stroke-width=\"3.5\"/>\n" \
        "  <polyline points=\"212,148 212,168 192,168\" fill=\"none\" stroke=\"#63f5ff\" stroke-width=\"3.5\"/>\n" \
        "  <circle cx=\"128\" cy=\"96\" r=\"9\" fill=\"#ff1f3d\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"128\" cy=\"96\" r=\"3.5\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_pinpoint.svg", svg_wrap(d, b))
}

# 29. poisoned_stab 带毒刺击
function art_poisoned_stab(    d, b) {
    d = "    <radialGradient id=\"bg_pst\" cx=\"65%\" cy=\"35%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1e5c2c\"/><stop offset=\"55%\" stop-color=\"#0f291c\"/><stop offset=\"100%\" stop-color=\"#060f0d\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"bl_pst\" x1=\"0%\" y1=\"100%\" x2=\"100%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#6a7b8c\"/><stop offset=\"50%\" stop-color=\"#3be057\"/><stop offset=\"100%\" stop-color=\"#e2ff70\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pst)\"/>\n" \
        "  <ellipse cx=\"184\" cy=\"58\" rx=\"42\" ry=\"52\" fill=\"none\" stroke=\"#5ce8ff\" stroke-width=\"3.5\" opacity=\"0.4\" transform=\"rotate(-25 184 58)\"/>\n" \
        "  <polygon points=\"184,38 202,22 198,48 228,46 204,64 222,86 192,74 180,98 176,72 152,70 174,56\" fill=\"#99ff33\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"56,144 218,34 74,158\" fill=\"url(#bl_pst)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <line x1=\"66\" y1=\"150\" x2=\"210\" y2=\"40\" stroke=\"#f2ffb8\" stroke-width=\"2.5\"/>\n" \
        "  <rect x=\"42\" y=\"132\" width=\"12\" height=\"44\" rx=\"4\" fill=\"#b88b32\" stroke=\"#0b0f18\" stroke-width=\"3\" transform=\"rotate(-38 48 154)\"/>\n" \
        "  <path d=\"M24,174 L52,150 L62,162 L34,186 Z\" fill=\"#362821\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M124,114 C120,130 120,142 126,142 C132,142 132,130 128,114 Z\" fill=\"#8cff2e\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M160,90 C156,104 156,114 162,114 C168,114 168,104 164,90 Z\" fill=\"#8cff2e\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"126\" cy=\"158\" r=\"6\" fill=\"#c4ff57\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"162\" cy=\"130\" r=\"5\" fill=\"#c4ff57\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"226\" cy=\"26\" r=\"5\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_poisoned_stab.svg", svg_wrap(d, b))
}

# 30. pommel_strike 剑柄打击
function art_pommel_strike(    d, b) {
    d = "    <radialGradient id=\"bg_pom\" cx=\"65%\" cy=\"62%\" r=\"70%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#6e3418\"/><stop offset=\"55%\" stop-color=\"#291618\"/><stop offset=\"100%\" stop-color=\"#0d090f\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"pm_gd\" cx=\"40%\" cy=\"35%\" r=\"65%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fff5b8\"/><stop offset=\"50%\" stop-color=\"#f0a829\"/><stop offset=\"100%\" stop-color=\"#75420a\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pom)\"/>\n" \
        "  <polygon points=\"182,136 200,98 206,124 242,112 214,140 244,162 204,156 196,184 180,156 144,168 172,142\" fill=\"#ffe066\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"14,22 38,10 112,68 92,88\" fill=\"#78899c\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <rect x=\"64\" y=\"64\" width=\"78\" height=\"16\" rx=\"5\" fill=\"#d9952b\" stroke=\"#0b0f18\" stroke-width=\"3.5\" transform=\"rotate(-45 103 72)\"/>\n" \
        "  <path d=\"M104,76 L158,118 L142,138 L88,96 Z\" fill=\"#6b1d23\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <line x1=\"104\" y1=\"106\" x2=\"120\" y2=\"86\" stroke=\"#f5c542\" stroke-width=\"3.5\"/>\n" \
        "  <line x1=\"122\" y1=\"120\" x2=\"138\" y2=\"100\" stroke=\"#f5c542\" stroke-width=\"3.5\"/>\n" \
        "  <circle cx=\"168\" cy=\"138\" r=\"26\" fill=\"url(#pm_gd)\" stroke=\"#0b0f18\" stroke-width=\"4\"/>\n" \
        "  <polygon points=\"186,152 210,168 192,138\" fill=\"#fff099\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"164\" cy=\"134\" r=\"10\" fill=\"#ff3b3b\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <ellipse cx=\"206\" cy=\"72\" rx=\"26\" ry=\"10\" fill=\"none\" stroke=\"#fff3a1\" stroke-width=\"3\" transform=\"rotate(18 206 72)\"/>\n" \
        "  <polygon points=\"224,42 228,52 238,54 228,58 224,68 220,58 210,54 220,52\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_pommel_strike.svg", svg_wrap(d, b))
}

# 31. pounce 猛扑
function art_pounce(    d, b) {
    d = "    <linearGradient id=\"bg_pnc\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#0b1f29\"/><stop offset=\"55%\" stop-color=\"#10382e\"/><stop offset=\"100%\" stop-color=\"#071412\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"bd_pnc\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#2e4756\"/><stop offset=\"60%\" stop-color=\"#15202b\"/><stop offset=\"100%\" stop-color=\"#090d14\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pnc)\"/>\n" \
        "  <path d=\"M12,26 Q86,44 148,88\" fill=\"none\" stroke=\"#45ff9e\" stroke-width=\"5\" stroke-linecap=\"round\" opacity=\"0.7\"/>\n" \
        "  <path d=\"M8,54 Q76,72 132,114\" fill=\"none\" stroke=\"#8cffc7\" stroke-width=\"3.5\" stroke-linecap=\"round\" opacity=\"0.6\"/>\n" \
        "  <path d=\"M40,18 Q114,34 176,74\" fill=\"none\" stroke=\"#45ff9e\" stroke-width=\"3\" stroke-linecap=\"round\" opacity=\"0.5\"/>\n" \
        "  <path d=\"M28,74 C52,58 76,66 106,56 C136,46 168,54 190,74 L212,86 C214,98 200,110 184,108 L166,100 L186,136 L166,144 L142,114 C118,116 96,112 76,120 L52,148 L36,138 L60,104 C44,98 30,90 28,74 Z\" fill=\"url(#bd_pnc)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"168,62 178,44 186,62\" fill=\"#213340\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"184,66 196,52 200,72\" fill=\"#213340\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"182,80 198,84 184,90\" fill=\"#ffcf33\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <path d=\"M28,74 C12,56 16,32 34,26\" fill=\"none\" stroke=\"#1a2a36\" stroke-width=\"7\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M28,74 C12,56 16,32 34,26\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"188,136 218,154 184,148\" fill=\"#e8fff5\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"174,142 202,166 168,152\" fill=\"#e8fff5\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"204,104 236,124 198,116\" fill=\"#e8fff5\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M196,126 L242,164 M176,154 L218,184\" stroke=\"#5effb5\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_pounce.svg", svg_wrap(d, b))
}

# 32. precise_cut 精确切击
function art_precise_cut(    d, b) {
    d = "    <radialGradient id=\"bg_pc\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a384d\"/><stop offset=\"55%\" stop-color=\"#0f1b2b\"/><stop offset=\"100%\" stop-color=\"#070a12\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sh_pc\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#9fb3c8\"/><stop offset=\"60%\" stop-color=\"#4e6073\"/><stop offset=\"100%\" stop-color=\"#232c36\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pc)\"/>\n" \
        "  <g transform=\"translate(-8,-7)\">\n" \
        "    <path d=\"M62,102 A66,66 0 0,1 186,70 L62,102 Z\" fill=\"url(#sh_pc)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "    <path d=\"M80,97 A48,48 0 0,1 168,75\" fill=\"none\" stroke=\"#d4e4f5\" stroke-width=\"3\"/>\n" \
        "    <line x1=\"64\" y1=\"101\" x2=\"184\" y2=\"71\" stroke=\"#73f2ff\" stroke-width=\"3.5\"/>\n" \
        "  </g>\n" \
        "  <g transform=\"translate(8,7)\">\n" \
        "    <path d=\"M186,74 A66,66 0 0,1 62,106 L186,74 Z\" fill=\"url(#sh_pc)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "    <path d=\"M168,79 A48,48 0 0,1 80,101\" fill=\"none\" stroke=\"#8da1b5\" stroke-width=\"3\"/>\n" \
        "    <line x1=\"64\" y1=\"105\" x2=\"184\" y2=\"75\" stroke=\"#73f2ff\" stroke-width=\"3.5\"/>\n" \
        "  </g>\n" \
        "  <polygon points=\"6,120 250,58 250,65 6,127\" fill=\"#66f0ff\" opacity=\"0.85\"/>\n" \
        "  <line x1=\"4\" y1=\"124\" x2=\"252\" y2=\"61\" stroke=\"#ffffff\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"186,52 248,18 242,46 196,62\" fill=\"#e8f6ff\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"128,68 134,88 154,92 134,96 128,116 122,96 102,92 122,88\" fill=\"#ffffff\"/>\n" \
        "  <circle cx=\"54\" cy=\"112\" r=\"4\" fill=\"#aef6ff\"/><circle cx=\"206\" cy=\"72\" r=\"4\" fill=\"#aef6ff\"/>\n"
    emit("game/assets/cards/card_precise_cut.svg", svg_wrap(d, b))
}

# 33. predator 猎杀者
function art_predator(    d, b) {
    d = "    <radialGradient id=\"bg_prd\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a422b\"/><stop offset=\"55%\" stop-color=\"#0d1f1c\"/><stop offset=\"100%\" stop-color=\"#060a0d\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"hd_prd\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#dfe8d8\"/><stop offset=\"60%\" stop-color=\"#8c9c8c\"/><stop offset=\"100%\" stop-color=\"#3e4a44\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_prd)\"/>\n" \
        "  <polygon points=\"0,192 26,96 52,192\" fill=\"#0a1a14\"/>\n" \
        "  <polygon points=\"204,192 230,92 256,192\" fill=\"#0a1a14\"/>\n" \
        "  <path d=\"M62,188 L76,94 C86,60 104,44 128,44 C152,44 170,60 180,94 L194,188 Z\" fill=\"#1d2e28\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M80,78 L90,26 L112,50 L128,38 L144,50 L166,26 L176,78 C164,66 146,60 128,60 C110,60 92,66 80,78 Z\" fill=\"url(#hd_prd)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M88,80 C100,66 156,66 168,80 L162,126 C148,136 108,136 94,126 Z\" fill=\"#0a0f12\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"100,96 122,102 104,108\" fill=\"#99ff33\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <polygon points=\"156,96 134,102 152,108\" fill=\"#99ff33\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <path d=\"M46,120 L196,174 L184,184 L38,132 Z\" fill=\"#c8d9e6\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M210,120 L60,174 L72,184 L218,132 Z\" fill=\"#dceaf5\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"56,124 30,116 44,136\" fill=\"#613a24\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"200,124 226,116 212,136\" fill=\"#613a24\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"128\" cy=\"150\" r=\"7\" fill=\"#ff334b\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
    emit("game/assets/cards/card_predator.svg", svg_wrap(d, b))
}

# 34. prepared 早有准备
function art_prepared(    d, b) {
    d = "    <linearGradient id=\"bg_pre\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#5c3a24\"/><stop offset=\"55%\" stop-color=\"#3d2417\"/><stop offset=\"100%\" stop-color=\"#1f120c\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"mp_pre\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fff0c9\"/><stop offset=\"100%\" stop-color=\"#cfa36b\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pre)\"/>\n" \
        "  <line x1=\"0\" y1=\"48\" x2=\"256\" y2=\"48\" stroke=\"#29170f\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"0\" y1=\"98\" x2=\"256\" y2=\"98\" stroke=\"#29170f\" stroke-width=\"2.5\"/>\n" \
        "  <line x1=\"0\" y1=\"148\" x2=\"256\" y2=\"148\" stroke=\"#29170f\" stroke-width=\"2.5\"/>\n" \
        "  <rect x=\"20\" y=\"34\" width=\"110\" height=\"124\" rx=\"4\" fill=\"url(#mp_pre)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" transform=\"rotate(-6 75 96)\"/>\n" \
        "  <rect x=\"14\" y=\"26\" width=\"116\" height=\"14\" rx=\"6\" fill=\"#b88248\" stroke=\"#0b0f18\" stroke-width=\"3\" transform=\"rotate(-6 72 33)\"/>\n" \
        "  <rect x=\"22\" y=\"150\" width=\"116\" height=\"14\" rx=\"6\" fill=\"#b88248\" stroke=\"#0b0f18\" stroke-width=\"3\" transform=\"rotate(-6 80 157)\"/>\n" \
        "  <path d=\"M42,126 Q62,88 82,98 T106,64\" fill=\"none\" stroke=\"#8c3b2b\" stroke-width=\"3\" stroke-dasharray=\"5 4\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M98,56 L114,72 M114,56 L98,72\" stroke=\"#d91e2a\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
        "  <g transform=\"translate(182,46) rotate(12)\">\n" \
        "    <polygon points=\"-44,0 24,-8 44,0 24,8\" fill=\"#e3f2ff\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "    <rect x=\"-58\" y=\"-5\" width=\"20\" height=\"10\" rx=\"2\" fill=\"#754224\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  </g>\n" \
        "  <g transform=\"translate(186,82) rotate(12)\">\n" \
        "    <polygon points=\"-44,0 24,-8 44,0 24,8\" fill=\"#d0e6f5\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "    <rect x=\"-58\" y=\"-5\" width=\"20\" height=\"10\" rx=\"2\" fill=\"#754224\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  </g>\n" \
        "  <path d=\"M154,122 C142,134 142,166 168,172 C194,176 210,162 204,136 L192,118 L166,118 Z\" fill=\"#2a7852\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"164,104 194,104 188,120 170,120\" fill=\"#38996a\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"162\" y1=\"120\" x2=\"196\" y2=\"120\" stroke=\"#ffd166\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"224\" cy=\"146\" r=\"16\" fill=\"#3bd6ff\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"218\" y=\"120\" width=\"12\" height=\"12\" rx=\"2\" fill=\"#d9a66c\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"219\" cy=\"141\" r=\"4\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_prepared.svg", svg_wrap(d, b))
}

# 35. primal_force 原始力量（重点：裂地而起的巨型熔岩岩石拳头 + 金色远古巨兽图腾光影与裂纹！）
function art_primal_force(    d, b) {
    d = "    <radialGradient id=\"bg_pf\" cx=\"50%\" cy=\"42%\" r=\"74%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#8c4a12\"/><stop offset=\"50%\" stop-color=\"#38160d\"/><stop offset=\"100%\" stop-color=\"#10070a\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"tt_pf\" x1=\"0%\" y1=\"100%\" x2=\"0%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff8800\" stop-opacity=\"0.3\"/><stop offset=\"55%\" stop-color=\"#ffd54f\" stop-opacity=\"0.85\"/><stop offset=\"100%\" stop-color=\"#fff9c4\"/>\n" \
        "    </linearGradient>\n" \
        "    <linearGradient id=\"rk_pf\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#6e4742\"/><stop offset=\"55%\" stop-color=\"#3d2424\"/><stop offset=\"100%\" stop-color=\"#1c1114\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pf)\"/>\n" \
        "  <path d=\"M38,144 L54,76 L26,40 L72,54 L94,20 L114,44 L128,12 L142,44 L162,20 L184,54 L230,40 L202,76 L218,144 Z\" fill=\"url(#tt_pf)\" opacity=\"0.42\"/>\n" \
        "  <path d=\"M52,130 L68,78 L46,52 L84,64 L106,36 L128,54 L150,36 L172,64 L210,52 L188,78 L204,130\" fill=\"none\" stroke=\"#ffe066\" stroke-width=\"3.5\" stroke-linejoin=\"round\" opacity=\"0.85\"/>\n" \
        "  <polygon points=\"92,58 112,68 96,74\" fill=\"#fff7ad\"/>\n" \
        "  <polygon points=\"164,58 144,68 160,74\" fill=\"#fff7ad\"/>\n" \
        "  <polygon points=\"0,154 78,144 128,162 178,144 256,154 256,192 0,192\" fill=\"#261818\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <polyline points=\"20,174 68,158 104,178 146,160 202,180 238,164\" fill=\"none\" stroke=\"#ff8c1a\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"18,158 58,126 78,162 42,174\" fill=\"#4a322e\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"238,158 198,126 178,162 214,174\" fill=\"#4a322e\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"94,178 102,126 154,126 164,178\" fill=\"url(#rk_pf)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"84,128 76,82 96,54 128,46 162,56 178,84 168,128\" fill=\"url(#rk_pf)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"84,86 98,58 114,60 112,92\" fill=\"#573836\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"114,56 136,52 138,92 114,92\" fill=\"#573836\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"138,56 162,62 162,94 138,92\" fill=\"#573836\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <polygon points=\"92,98 156,92 162,118 96,120\" fill=\"#69433f\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"112,60 114,94 128,118 118,164\" fill=\"none\" stroke=\"#ffae19\" stroke-width=\"4.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"140,58 136,92 152,128 144,168\" fill=\"none\" stroke=\"#fff078\" stroke-width=\"3.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"66\" cy=\"106\" r=\"5\" fill=\"#ffd54f\"/><circle cx=\"190\" cy=\"104\" r=\"5\" fill=\"#ffd54f\"/>\n"
    emit("game/assets/cards/card_primal_force.svg", svg_wrap(d, b))
}

# 36. pyre 薪火之源
function art_pyre(    d, b) {
    d = "    <radialGradient id=\"bg_pyr\" cx=\"50%\" cy=\"42%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#752b10\"/><stop offset=\"55%\" stop-color=\"#291112\"/><stop offset=\"100%\" stop-color=\"#0d070a\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"fl_pyr\" x1=\"0%\" y1=\"100%\" x2=\"0%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff2e14\"/><stop offset=\"55%\" stop-color=\"#ff9914\"/><stop offset=\"100%\" stop-color=\"#fff58a\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_pyr)\"/>\n" \
        "  <polygon points=\"36,162 220,162 234,192 22,192\" fill=\"#4b4e5c\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <rect x=\"48\" y=\"146\" width=\"160\" height=\"18\" rx=\"3\" fill=\"#63687a\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <rect x=\"64\" y=\"128\" width=\"124\" height=\"18\" rx=\"6\" fill=\"#3b2218\" stroke=\"#0b0f18\" stroke-width=\"3\" transform=\"rotate(-12 126 137)\"/>\n" \
        "  <rect x=\"68\" y=\"128\" width=\"124\" height=\"18\" rx=\"6\" fill=\"#4f2d1f\" stroke=\"#0b0f18\" stroke-width=\"3\" transform=\"rotate(12 130 137)\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"138\" rx=\"54\" ry=\"12\" fill=\"#ff4d1a\" opacity=\"0.85\"/>\n" \
        "  <path d=\"M68,132 C56,88 86,58 96,36 C102,58 112,62 128,12 C148,54 160,54 166,34 C180,62 198,94 186,132 C164,146 92,146 68,132 Z\" fill=\"url(#fl_pyr)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M90,130 C84,96 108,74 128,42 C148,74 170,96 164,130 C148,140 106,140 90,130 Z\" fill=\"#ffd84d\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M108,130 C106,108 118,92 128,74 C138,92 150,108 148,130 Z\" fill=\"#ffffff\"/>\n" \
        "  <circle cx=\"60\" cy=\"58\" r=\"5\" fill=\"#ffcf4d\"/><circle cx=\"196\" cy=\"52\" r=\"5.5\" fill=\"#ffcf4d\"/>\n" \
        "  <circle cx=\"86\" cy=\"24\" r=\"4\" fill=\"#fff7ad\"/><circle cx=\"178\" cy=\"22\" r=\"4\" fill=\"#fff7ad\"/>\n"
    emit("game/assets/cards/card_pyre.svg", svg_wrap(d, b))
}

# 37. rage 狂怒
function art_rage(    d, b) {
    d = "    <radialGradient id=\"bg_rg\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#a8131d\"/><stop offset=\"55%\" stop-color=\"#3b0a12\"/><stop offset=\"100%\" stop-color=\"#100508\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"fl_rg\" x1=\"0%\" y1=\"100%\" x2=\"0%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ff1f2d\"/><stop offset=\"55%\" stop-color=\"#ff7b1c\"/><stop offset=\"100%\" stop-color=\"#fff066\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_rg)\"/>\n" \
        "  <path d=\"M36,154 L20,88 L56,104 L42,42 L84,72 L96,14 L128,58 L160,14 L172,72 L214,42 L200,104 L236,88 L220,154 Z\" fill=\"url(#fl_rg)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M74,78 C74,56 96,46 128,46 C160,46 182,56 182,78 L174,148 C162,166 146,174 128,174 C110,174 94,166 82,148 Z\" fill=\"#8f1822\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M74,76 C50,58 46,34 62,20 C62,38 72,50 92,56 Z\" fill=\"#e8edf2\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M182,76 C206,58 210,34 194,20 C194,38 184,50 164,56 Z\" fill=\"#e8edf2\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"86,86 122,98 94,106\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"170,86 134,98 162,106\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polyline points=\"84,76 122,92\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <polyline points=\"172,76 134,92\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M94,130 C110,120 146,120 162,130 L156,158 C140,164 116,164 100,158 Z\" fill=\"#1a050a\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <polygon points=\"102,130 112,142 120,130 128,142 136,130 144,142 154,130\" fill=\"#ffffff\"/>\n" \
        "  <polygon points=\"104,158 114,146 124,158 134,146 144,158 152,148\" fill=\"#ffffff\"/>\n" \
        "  <polyline points=\"128,58 122,70 134,74 126,84\" fill=\"none\" stroke=\"#ffe066\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
    emit("game/assets/cards/card_rage.svg", svg_wrap(d, b))
}

# 38. rampage 暴走
function art_rampage(    d, b) {
    d = "    <radialGradient id=\"bg_rmp\" cx=\"55%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7d1e14\"/><stop offset=\"55%\" stop-color=\"#2b0d12\"/><stop offset=\"100%\" stop-color=\"#0d0508\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"ax_rmp\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#fff08a\"/><stop offset=\"35%\" stop-color=\"#ff5722\"/><stop offset=\"100%\" stop-color=\"#3b282b\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_rmp)\"/>\n" \
        "  <path d=\"M20,148 C34,54 118,12 228,36 C158,36 88,78 62,158 Z\" fill=\"#ff3d1f\" opacity=\"0.8\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M46,154 C62,76 130,36 220,50 C156,56 102,94 82,162 Z\" fill=\"#ffbe2e\" opacity=\"0.85\"/>\n" \
        "  <path d=\"M38,166 L186,28 L198,42 L50,180 Z\" fill=\"#593424\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <path d=\"M102,38 C144,24 182,42 198,86 C168,88 142,80 124,62 Z\" fill=\"url(#ax_rmp)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M198,136 C164,158 124,148 102,108 C132,102 158,108 178,122 Z\" fill=\"url(#ax_rmp)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M114,42 L134,34 L144,44 L164,40 L170,54 L188,60 L194,82\" fill=\"none\" stroke=\"#fff8cc\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"144\" cy=\"88\" r=\"15\" fill=\"#4a5566\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <circle cx=\"144\" cy=\"88\" r=\"6\" fill=\"#ffae19\"/>\n" \
        "  <polygon points=\"204,104 234,94 222,120\" fill=\"#ffe066\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"182,164 214,156 202,180\" fill=\"#ff7b1c\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <circle cx=\"228\" cy=\"72\" r=\"5\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_rampage.svg", svg_wrap(d, b))
}

# 39. reflex 本能反应
function art_reflex(    d, b) {
    d = "    <radialGradient id=\"bg_rfx\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#144a3a\"/><stop offset=\"55%\" stop-color=\"#0b2126\"/><stop offset=\"100%\" stop-color=\"#060d14\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"hd_rfx\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#7affc7\"/><stop offset=\"65%\" stop-color=\"#1eb87a\"/><stop offset=\"100%\" stop-color=\"#0c4f3d\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_rfx)\"/>\n" \
        "  <g opacity=\"0.3\" transform=\"translate(-34,0)\">\n" \
        "    <circle cx=\"118\" cy=\"68\" r=\"20\" fill=\"#45ffaa\"/><path d=\"M96,174 L108,92 L134,94 L124,174 Z\" fill=\"#45ffaa\"/>\n" \
        "  </g>\n" \
        "  <g opacity=\"0.55\" transform=\"translate(-16,4)\">\n" \
        "    <circle cx=\"136\" cy=\"74\" r=\"20\" fill=\"#5effb5\"/><path d=\"M110,174 L126,96 L152,100 L138,174 Z\" fill=\"#5effb5\"/>\n" \
        "  </g>\n" \
        "  <circle cx=\"166\" cy=\"86\" r=\"20\" fill=\"url(#hd_rfx)\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <path d=\"M124,180 L148,108 L178,116 L154,182 Z\" fill=\"url(#hd_rfx)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M144,82 L106,66 L122,90 L144,94 Z\" fill=\"#21c48b\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"14\" y1=\"60\" x2=\"234\" y2=\"60\" stroke=\"#ff4757\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
        "  <line x1=\"14\" y1=\"60\" x2=\"234\" y2=\"60\" stroke=\"#ffd6db\" stroke-width=\"2\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"246,60 220,48 226,60 220,72\" fill=\"#e8f3ff\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"18,60 40,46 50,60 40,74\" fill=\"#ff2e4c\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <polygon points=\"188,24 172,50 186,52 178,74 206,44 190,42\" fill=\"#ffe84d\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"174\" cy=\"84\" r=\"3.5\" fill=\"#ffffff\"/>\n"
    emit("game/assets/cards/card_reflex.svg", svg_wrap(d, b))
}

# 40. ricochet 连续反弹
function art_ricochet(    d, b) {
    d = "    <radialGradient id=\"bg_ric\" cx=\"50%\" cy=\"50%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a3352\"/><stop offset=\"55%\" stop-color=\"#10192b\"/><stop offset=\"100%\" stop-color=\"#070a14\"/>\n" \
        "    </radialGradient>\n" \
        "    <radialGradient id=\"ch_ric\" cx=\"40%\" cy=\"40%\" r=\"65%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"50%\" stop-color=\"#63e6ff\"/><stop offset=\"100%\" stop-color=\"#2978b5\"/>\n" \
        "    </radialGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_ric)\"/>\n" \
        "  <polygon points=\"0,0 58,0 24,192 0,192\" fill=\"#364457\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <polygon points=\"256,0 198,0 232,192 256,192\" fill=\"#364457\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <polyline points=\"46,32 214,72 38,136 186,162\" fill=\"none\" stroke=\"#38d9ff\" stroke-width=\"9\" stroke-linecap=\"round\" stroke-linejoin=\"round\" opacity=\"0.45\"/>\n" \
        "  <polyline points=\"46,32 214,72 38,136 186,162\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"3.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"214,72 194,54 202,72 192,90 214,78 228,88 220,72 230,56\" fill=\"#ffe066\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"38,136 58,118 50,136 60,154 38,142 24,152 32,136 22,120\" fill=\"#ffe066\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"46,32 62,20 56,34 64,46 46,38 34,44 40,32 34,18\" fill=\"#80f4ff\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <g transform=\"translate(186,158)\">\n" \
        "    <polygon points=\"0,-28 8,-10 28,0 10,8 0,28 -8,10 -28,0 -10,-8\" fill=\"#a8f4ff\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "    <circle cx=\"0\" cy=\"0\" r=\"16\" fill=\"url(#ch_ric)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "    <circle cx=\"0\" cy=\"0\" r=\"6\" fill=\"#0f243d\"/>\n" \
        "  </g>\n" \
        "  <circle cx=\"124\" cy=\"104\" r=\"7\" fill=\"#63e6ff\" opacity=\"0.55\"/>\n" \
        "  <circle cx=\"92\" cy=\"116\" r=\"5\" fill=\"#63e6ff\" opacity=\"0.4\"/>\n"
    emit("game/assets/cards/card_ricochet.svg", svg_wrap(d, b))
}

# 41. second_wind 重振精神
function art_second_wind(    d, b) {
    d = "    <radialGradient id=\"bg_sw\" cx=\"50%\" cy=\"42%\" r=\"74%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#594a24\"/><stop offset=\"50%\" stop-color=\"#1a333d\"/><stop offset=\"100%\" stop-color=\"#0a121c\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"wd_sw\" x1=\"0%\" y1=\"100%\" x2=\"100%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#38d9ff\"/><stop offset=\"60%\" stop-color=\"#85ffce\"/><stop offset=\"100%\" stop-color=\"#fff4ad\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_sw)\"/>\n" \
        "  <path d=\"M64,86 C76,58 100,48 128,48 C156,48 180,58 192,86 L180,152 C164,168 144,174 128,174 C112,174 92,168 76,152 Z\" fill=\"#4b5c70\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <polyline points=\"128,54 118,86 138,108 124,142 132,168\" fill=\"none\" stroke=\"#ffe875\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M126,122 C86,118 42,100 22,56 C56,74 90,74 114,96\" fill=\"url(#wd_sw)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M130,122 C170,118 214,100 234,56 C200,74 166,74 142,96\" fill=\"url(#wd_sw)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M24,144 C78,128 112,144 128,104 C144,64 182,42 232,26\" fill=\"none\" stroke=\"#b8ffea\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n" \
        "  <path d=\"M232,144 C178,128 144,144 128,104 C112,64 74,42 24,26\" fill=\"none\" stroke=\"#ffe875\" stroke-width=\"4\" stroke-linecap=\"round\" opacity=\"0.85\"/>\n" \
        "  <circle cx=\"128\" cy=\"104\" r=\"16\" fill=\"#ffffff\" stroke=\"#38d9ff\" stroke-width=\"3.5\"/>\n" \
        "  <circle cx=\"86\" cy=\"72\" r=\"4\" fill=\"#9fb3c8\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"170\" cy=\"72\" r=\"4\" fill=\"#9fb3c8\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"92\" cy=\"144\" r=\"4\" fill=\"#9fb3c8\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"164\" cy=\"144\" r=\"4\" fill=\"#9fb3c8\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <path d=\"M46,166 Q128,154 210,166\" fill=\"none\" stroke=\"#63f5ff\" stroke-width=\"3\" stroke-linecap=\"round\" opacity=\"0.7\"/>\n" \
        "  <polygon points=\"66,34 80,26 76,42\" fill=\"#fff08a\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"192,34 178,26 182,42\" fill=\"#fff08a\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <circle cx=\"128\" cy=\"24\" r=\"5\" fill=\"#fff7bd\"/>\n"
    emit("game/assets/cards/card_second_wind.svg", svg_wrap(d, b))
}

# 42. serpent_form 群蛇形态
function art_serpent_form(    d, b) {
    d = "    <radialGradient id=\"bg_sf\" cx=\"50%\" cy=\"45%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a5c36\"/><stop offset=\"55%\" stop-color=\"#0c261c\"/><stop offset=\"100%\" stop-color=\"#050f0d\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sn_sf\" x1=\"0%\" y1=\"0%\" x2=\"0%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#9eff57\"/><stop offset=\"55%\" stop-color=\"#24b855\"/><stop offset=\"100%\" stop-color=\"#0e4d28\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_sf)\"/>\n" \
        "  <circle cx=\"128\" cy=\"96\" r=\"70\" fill=\"none\" stroke=\"#5eff7a\" stroke-width=\"2.5\" stroke-dasharray=\"8 8\" opacity=\"0.5\"/>\n" \
        "  <path d=\"M36,184 C20,148 56,126 42,90 C32,68 48,50 66,58 C78,64 76,82 64,90 C78,118 54,148 70,184 Z\" fill=\"#21a64d\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M220,184 C236,148 200,126 214,90 C224,68 208,50 190,58 C178,64 180,82 192,90 C178,118 202,148 186,184 Z\" fill=\"#21a64d\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M94,186 C86,146 80,104 74,78 C78,42 102,22 128,22 C154,22 178,42 182,78 C176,104 170,146 162,186 Z\" fill=\"url(#sn_sf)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n" \
        "  <path d=\"M106,184 L112,86 L144,86 L150,184 Z\" fill=\"#d9ff70\" opacity=\"0.75\"/>\n" \
        "  <line x1=\"110\" y1=\"112\" x2=\"146\" y2=\"112\" stroke=\"#1b6e34\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"108\" y1=\"136\" x2=\"148\" y2=\"136\" stroke=\"#1b6e34\" stroke-width=\"3\"/>\n" \
        "  <line x1=\"106\" y1=\"160\" x2=\"150\" y2=\"160\" stroke=\"#1b6e34\" stroke-width=\"3\"/>\n" \
        "  <path d=\"M100,48 C108,30 148,30 156,48 L148,80 L128,90 L108,80 Z\" fill=\"#45e066\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"108,52 124,60 112,64\" fill=\"#ffcf33\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <polygon points=\"148,52 132,60 144,64\" fill=\"#ffcf33\" stroke=\"#0b0f18\" stroke-width=\"1.5\"/>\n" \
        "  <polygon points=\"116,80 120,98 124,82\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <polygon points=\"140,80 136,98 132,82\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n" \
        "  <polyline points=\"128,90 128,112 120,122 M128,112 136,122\" fill=\"none\" stroke=\"#ff2e4c\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n" \
        "  <circle cx=\"56\" cy=\"68\" r=\"3.5\" fill=\"#ffcf33\"/><circle cx=\"200\" cy=\"68\" r=\"3.5\" fill=\"#ffcf33\"/>\n"
    emit("game/assets/cards/card_serpent_form.svg", svg_wrap(d, b))
}

# 43. setup_strike 预备打击
function art_setup_strike(    d, b) {
    d = "    <radialGradient id=\"bg_ss\" cx=\"50%\" cy=\"62%\" r=\"72%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#1a3852\"/><stop offset=\"55%\" stop-color=\"#101b2e\"/><stop offset=\"100%\" stop-color=\"#070b14\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"sw_ss\" x1=\"0%\" y1=\"100%\" x2=\"100%\" y2=\"0%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"#5ce8ff\"/><stop offset=\"55%\" stop-color=\"#ffd166\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/>\n" \
        "    </linearGradient>\n"
    b = "  <rect width=\"256\" height=\"192\" fill=\"url(#bg_ss)\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"156\" rx=\"94\" ry=\"24\" fill=\"#123b54\" fill-opacity=\"0.6\" stroke=\"#45e8ff\" stroke-width=\"3\"/>\n" \
        "  <ellipse cx=\"128\" cy=\"156\" rx=\"62\" ry=\"14\" fill=\"none\" stroke=\"#ffd166\" stroke-width=\"2.5\" stroke-dasharray=\"8 6\"/>\n" \
        "  <line x1=\"46\" y1=\"156\" x2=\"210\" y2=\"156\" stroke=\"#45e8ff\" stroke-width=\"2\" opacity=\"0.65\"/>\n" \
        "  <line x1=\"128\" y1=\"134\" x2=\"128\" y2=\"178\" stroke=\"#45e8ff\" stroke-width=\"2\" opacity=\"0.65\"/>\n" \
        "  <path d=\"M114,48 C158,34 202,52 224,96\" fill=\"none\" stroke=\"#ffe066\" stroke-width=\"4\" stroke-dasharray=\"9 6\" stroke-linecap=\"round\"/>\n" \
        "  <polygon points=\"232,108 210,96 228,86\" fill=\"#ffe066\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n" \
        "  <path d=\"M64,154 L80,104 L116,102 L128,154 L106,154 L98,126 L86,154 Z\" fill=\"#233347\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <circle cx=\"104\" cy=\"78\" r=\"16\" fill=\"#2c4159\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n" \
        "  <polygon points=\"108,74 120,76 112,82\" fill=\"#63f5ff\"/>\n" \
        "  <polygon points=\"30,42 154,78 148,96 24,58\" fill=\"url(#sw_ss)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n" \
        "  <polygon points=\"14,44 36,36 30,62\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n" \
        "  <rect x=\"148\" y=\"68\" width=\"12\" height=\"42\" rx=\"3\" fill=\"#f5b83d\" stroke=\"#0b0f18\" stroke-width=\"3\" transform=\"rotate(16 154 89)\"/>\n" \
        "  <rect x=\"156\" y=\"88\" width=\"30\" height=\"12\" rx=\"3\" fill=\"#6b2824\" stroke=\"#0b0f18\" stroke-width=\"3\" transform=\"rotate(16 171 94)\"/>\n" \
        "  <circle cx=\"60\" cy=\"54\" r=\"5\" fill=\"#ffffff\"/><circle cx=\"98\" cy=\"66\" r=\"4\" fill=\"#ffe066\"/>\n"
    emit("game/assets/cards/card_setup_strike.svg", svg_wrap(d, b))
}

BEGIN {
    art_ink_shiv()
    art_iron_wave()
    art_juggernaut()
    art_juggling()
    art_knife_trap()
    art_leading_strike()
    art_leg_sweep()
    art_limit_break()
    art_malaise()
    art_mangle()
    art_master_planner()
    art_memento_mori()
    art_mirage()
    art_molten_fist()
    art_murder()
    art_neutralize()
    art_nightmare()
    art_not_yet()
    art_noxious_fumes()
    art_offering()
    art_one_two_punch()
    art_outbreak()
    art_pacts_end()
    art_perfected_strike()
    art_phantom_blades()
    art_piercing_wail()
    art_pillage()
    art_pinpoint()
    art_poisoned_stab()
    art_pommel_strike()
    art_pounce()
    art_precise_cut()
    art_predator()
    art_prepared()
    art_primal_force()
    art_pyre()
    art_rage()
    art_rampage()
    art_reflex()
    art_ricochet()
    art_second_wind()
    art_serpent_form()
    art_setup_strike()
    print "已成功生成批次 3 全部 43 张专属矢量卡牌插画！"
}
