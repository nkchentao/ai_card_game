#!/usr/bin/awk -f
# 生成简洁明快、参考《杀戮尖塔》构图的 256x192 SVG 卡牌插画（Godot 4.3 原生 ThorVG 100% 兼容）
# 用法: awk -f tools/generate_card_arts.awk

function write_svg(id, bg1, bg2, glow, main_c, acc_c, motif, variant,    path, s) {
  path = "game/assets/cards/card_" id ".svg"
  s = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"192\" viewBox=\"0 0 256 192\">\n"
  s = s "  <defs>\n"
  s = s "    <radialGradient id=\"bg\" cx=\"50%\" cy=\"46%\" r=\"68%\">\n"
  s = s "      <stop offset=\"0%\" stop-color=\"" bg1 "\"/>\n"
  s = s "      <stop offset=\"100%\" stop-color=\"" bg2 "\"/>\n"
  s = s "    </radialGradient>\n"
  s = s "  </defs>\n"
  s = s "  <rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "  <circle cx=\"128\" cy=\"96\" r=\"70\" fill=\"" glow "\" opacity=\"0.22\"/>\n"

  if (motif == "sword_slash") {
    # 简洁斜斩长剑 + 单道剑弧
    s = s "  <path d=\"M 42 142 Q 118 32 214 58\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"14\" stroke-linecap=\"round\" opacity=\"0.85\"/>\n"
    s = s "  <path d=\"M 52 138 Q 122 44 208 62\" fill=\"none\" stroke=\"#fffbeb\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n"
    if (variant == 2) {
      s = s "  <path d=\"M 46 60 Q 128 152 212 130\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"10\" stroke-linecap=\"round\" opacity=\"0.78\"/>\n"
    }
    s = s "  <g transform=\"rotate(" (variant == 3 ? "-20" : "-36") " 128 96)\">\n"
    s = s "    <polygon points=\"128,20 142,46 138,128 118,128 114,46\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n"
    s = s "    <line x1=\"128\" y1=\"28\" x2=\"128\" y2=\"120\" stroke=\"#ffffff\" stroke-width=\"3\" opacity=\"0.7\"/>\n"
    s = s "    <rect x=\"100\" y=\"124\" width=\"56\" height=\"12\" rx=\"5\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "    <rect x=\"121\" y=\"136\" width=\"14\" height=\"28\" rx=\"4\" fill=\"#6b3c2c\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "    <circle cx=\"128\" cy=\"168\" r=\"9\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  </g>\n"
  } else if (motif == "heavy_hammer") {
    # 厚重战锤砸落
    s = s "  <path d=\"M 56 156 L 128 134 L 200 156\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"6\" stroke-linecap=\"round\" opacity=\"0.85\"/>\n"
    s = s "  <g transform=\"rotate(" (variant == 2 ? "24" : "-24") " 128 96)\">\n"
    s = s "    <rect x=\"119\" y=\"70\" width=\"18\" height=\"94\" rx=\"6\" fill=\"#78442a\" stroke=\"#1c1311\" stroke-width=\"4.5\"/>\n"
    s = s "    <rect x=\"70\" y=\"32\" width=\"116\" height=\"52\" rx=\"10\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\"/>\n"
    s = s "    <rect x=\"78\" y=\"40\" width=\"100\" height=\"12\" rx=\"4\" fill=\"#ffffff\" opacity=\"0.35\"/>\n"
    s = s "    <rect x=\"114\" y=\"28\" width=\"28\" height=\"60\" rx=\"4\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  </g>\n"
  } else if (motif == "boot_stomp") {
    # 战靴重踏龟裂冲击
    s = s "  <ellipse cx=\"128\" cy=\"150\" rx=\"86\" ry=\"22\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"6\"/>\n"
    s = s "  <polyline points=\"44,152 84,142 128,156 172,140 212,152\" fill=\"none\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n"
    s = s "  <path d=\"M 98 30 L 146 30 L 150 96 L 188 112 L 188 136 L 88 136 L 98 96 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <rect x=\"94\" y=\"124\" width=\"96\" height=\"12\" rx=\"4\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  <line x1=\"104\" y1=\"58\" x2=\"144\" y2=\"58\" stroke=\"" acc_c "\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n"
  } else if (motif == "whirlwind_axe") {
    # 旋转疾风战刃环
    s = s "  <ellipse cx=\"128\" cy=\"96\" rx=\"84\" ry=\"42\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"11\" opacity=\"0.85\"/>\n"
    s = s "  <ellipse cx=\"128\" cy=\"96\" rx=\"62\" ry=\"28\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"4\" opacity=\"0.8\"/>\n"
    s = s "  <path d=\"M 128 24 C 174 36 184 78 148 96 C 184 114 174 156 128 168 C 144 128 144 64 128 24 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 128 24 C 82 36 72 78 108 96 C 72 114 82 156 128 168 C 112 128 112 64 128 24 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <circle cx=\"128\" cy=\"96\" r=\"16\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4.5\"/>\n"
  } else if (motif == "hell_flame") {
    # 简洁大气烈焰/火柱
    s = s "  <path d=\"M 128 20 C 166 56 186 92 176 134 C 168 162 150 172 128 172 C 106 172 88 162 80 134 C 70 92 90 56 128 20 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 128 56 C 150 82 158 108 152 138 C 148 154 139 162 128 162 C 117 162 108 154 104 138 C 98 108 106 82 128 56 Z\" fill=\"" acc_c "\"/>\n"
    s = s "  <path d=\"M 128 92 C 140 108 142 126 138 144 C 135 152 121 152 118 144 C 114 126 116 108 128 92 Z\" fill=\"#fffbeb\"/>\n"
    if (variant == 2) {
      s = s "  <circle cx=\"128\" cy=\"104\" r=\"68\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"6\" stroke-dasharray=\"18 12\"/>\n"
    }
  } else if (motif == "demon_horns") {
    # 简洁恶魔双角剪影 + 炽瞳
    s = s "  <path d=\"M 62 32 C 52 74 74 104 104 104 L 114 78 C 92 74 80 54 78 28 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 194 32 C 204 74 182 104 152 104 L 142 78 C 164 74 176 54 178 28 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 86 84 L 128 68 L 170 84 L 158 148 L 128 168 L 98 148 Z\" fill=\"#2a1118\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <polygon points=\"98,108 120,114 106,124\" fill=\"" acc_c "\"/>\n"
    s = s "  <polygon points=\"158,108 136,114 150,124\" fill=\"" acc_c "\"/>\n"
    s = s "  <path d=\"M 110 144 Q 128 134 146 144\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  } else if (motif == "blood_dagger") {
    # 滴血红晶/短刃
    s = s "  <path d=\"M 128 24 C 156 70 174 102 174 126 C 174 154 154 172 128 172 C 102 172 82 154 82 126 C 82 102 100 70 128 24 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 114 96 C 104 114 104 134 116 146\" fill=\"none\" stroke=\"#ffe4e6\" stroke-width=\"6\" stroke-linecap=\"round\" opacity=\"0.78\"/>\n"
    if (variant == 2) {
      s = s "  <polygon points=\"168,42 184,72 168,102 152,72\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
      s = s "  <polygon points=\"88,52 102,78 88,104 74,78\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    }
  } else if (motif == "iron_shield") {
    # 简洁厚重圆/塔盾
    s = s "  <path d=\"M 128 24 L 186 48 L 176 122 C 168 150 148 164 128 172 C 108 164 88 150 80 122 L 70 48 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 128 40 L 170 57 L 163 116 C 157 137 142 149 128 156 C 114 149 99 137 93 116 L 86 57 Z\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"4.5\"/>\n"
    s = s "  <line x1=\"128\" y1=\"42\" x2=\"128\" y2=\"154\" stroke=\"" acc_c "\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n"
    s = s "  <circle cx=\"128\" cy=\"92\" r=\"15\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
  } else if (motif == "stone_wall") {
    # 城墙堡垒/石砖甲
    s = s "  <path d=\"M 52 156 L 52 62 L 80 62 L 80 82 L 106 82 L 106 62 L 150 62 L 150 82 L 176 82 L 176 62 L 204 62 L 204 156 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <line x1=\"54\" y1=\"106\" x2=\"202\" y2=\"106\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  <line x1=\"54\" y1=\"132\" x2=\"202\" y2=\"132\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  <line x1=\"104\" y1=\"106\" x2=\"104\" y2=\"132\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  <line x1=\"154\" y1=\"106\" x2=\"154\" y2=\"132\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  <path d=\"M 128 32 L 154 44 L 150 74 L 128 88 L 106 74 L 102 44 Z\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  } else if (motif == "burn_scroll") {
    # 燃烧契约卷轴
    s = s "  <rect x=\"84\" y=\"42\" width=\"88\" height=\"108\" rx=\"8\" fill=\"#fef3c7\" stroke=\"#1c1311\" stroke-width=\"5\"/>\n"
    s = s "  <rect x=\"74\" y=\"34\" width=\"108\" height=\"18\" rx=\"8\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4.5\"/>\n"
    s = s "  <rect x=\"74\" y=\"140\" width=\"108\" height=\"18\" rx=\"8\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4.5\"/>\n"
    s = s "  <line x1=\"102\" y1=\"72\" x2=\"154\" y2=\"72\" stroke=\"#78350f\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n"
    s = s "  <line x1=\"102\" y1=\"92\" x2=\"144\" y2=\"92\" stroke=\"#78350f\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n"
    s = s "  <path d=\"M 148 82 C 174 102 184 128 172 154 C 156 168 134 166 124 150 C 122 128 132 104 148 82 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"4.5\"/>\n"
  } else if (motif == "purple_mask") {
    # 幽紫腐化/暗影法印
    s = s "  <circle cx=\"128\" cy=\"96\" r=\"62\" fill=\"none\" stroke=\"" main_c "\" stroke-width=\"7\"/>\n"
    s = s "  <path d=\"M 86 72 C 92 40 164 40 170 72 L 162 142 L 128 164 L 94 142 Z\" fill=\"#2e1065\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <ellipse cx=\"110\" cy=\"98\" rx=\"11\" ry=\"7\" fill=\"" acc_c "\"/>\n"
    s = s "  <ellipse cx=\"146\" cy=\"98\" rx=\"11\" ry=\"7\" fill=\"" acc_c "\"/>\n"
    s = s "  <polyline points=\"128,48 122,74 134,92 124,122\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  } else if (motif == "thunder_bolt") {
    # 劈空明黄闪电
    s = s "  <polygon points=\"146,18 82,102 122,102 106,174 176,84 134,84\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <polygon points=\"138,38 98,94 124,94 118,144 158,92 132,92\" fill=\"" acc_c "\"/>\n"
  } else if (motif == "giant_rock") {
    # 厚重飞岩巨石
    s = s "  <polygon points=\"78,56 138,34 188,66 196,128 148,162 82,150 60,104\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5.5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <polygon points=\"78,56 138,34 148,88 86,98\" fill=\"" acc_c "\" opacity=\"0.55\"/>\n"
    s = s "  <polyline points=\"148,88 188,66\" fill=\"none\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  <polyline points=\"148,88 148,162\" fill=\"none\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  <polyline points=\"86,98 148,88\" fill=\"none\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
  } else if (motif == "broken_chain") {
    # 崩裂铁链 + 金色冲击爆发
    s = s "  <polygon points=\"128,22 140,74 188,60 150,96 188,132 140,118 128,170 116,118 68,132 106,96 68,60 116,74\" fill=\"" acc_c "\" opacity=\"0.88\"/>\n"
    s = s "  <rect x=\"42\" y=\"78\" width=\"54\" height=\"32\" rx=\"16\" fill=\"none\" stroke=\"" main_c "\" stroke-width=\"11\" transform=\"rotate(-22 69 94)\"/>\n"
    s = s "  <rect x=\"160\" y=\"82\" width=\"54\" height=\"32\" rx=\"16\" fill=\"none\" stroke=\"" main_c "\" stroke-width=\"11\" transform=\"rotate(22 187 98)\"/>\n"
    s = s "  <circle cx=\"128\" cy=\"96\" r=\"16\" fill=\"#fffbeb\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
  } else if (motif == "iron_jaw") {
    # 狂宴铁颚/生命之心
    s = s "  <path d=\"M 128 158 C 72 122 56 80 80 54 C 98 36 120 46 128 64 C 136 46 158 36 176 54 C 200 80 184 122 128 158 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 86 80 L 104 98 L 122 80 L 138 98 L 156 80 L 170 94\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"7\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n"
  } else if (motif == "crimson_cape") {
    # 飘扬猩红披风
    s = s "  <path d=\"M 92 38 L 164 38 L 200 154 C 164 168 136 152 128 164 C 120 152 92 168 56 154 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 128 42 L 138 154\" fill=\"none\" stroke=\"#1c1311\" stroke-width=\"4\" opacity=\"0.45\"/>\n"
    s = s "  <circle cx=\"102\" cy=\"42\" r=\"10\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  <circle cx=\"154\" cy=\"42\" r=\"10\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
  } else if (motif == "war_drum") {
    # 战鼓与声浪
    s = s "  <circle cx=\"128\" cy=\"96\" r=\"72\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"5\" stroke-dasharray=\"14 10\"/>\n"
    s = s "  <ellipse cx=\"128\" cy=\"98\" rx=\"52\" ry=\"48\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\"/>\n"
    s = s "  <ellipse cx=\"128\" cy=\"98\" rx=\"36\" ry=\"32\" fill=\"#fef3c7\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
    s = s "  <line x1=\"74\" y1=\"42\" x2=\"120\" y2=\"92\" stroke=\"#78350f\" stroke-width=\"7\" stroke-linecap=\"round\"/>\n"
    s = s "  <line x1=\"182\" y1=\"42\" x2=\"136\" y2=\"92\" stroke=\"#78350f\" stroke-width=\"7\" stroke-linecap=\"round\"/>\n"
    s = s "  <circle cx=\"120\" cy=\"92\" r=\"9\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"3.5\"/>\n"
    s = s "  <circle cx=\"136\" cy=\"92\" r=\"9\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"3.5\"/>\n"
  } else if (motif == "gauntlet_fist") {
    # 重甲铁拳/重击拳套
    s = s "  <path d=\"M 76 112 L 76 62 Q 76 46 92 46 L 164 46 Q 180 46 180 62 L 180 112 L 162 156 L 94 156 Z\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <line x1=\"102\" y1=\"48\" x2=\"102\" y2=\"96\" stroke=\"#1c1311\" stroke-width=\"4.5\"/>\n"
    s = s "  <line x1=\"128\" y1=\"48\" x2=\"128\" y2=\"96\" stroke=\"#1c1311\" stroke-width=\"4.5\"/>\n"
    s = s "  <line x1=\"154\" y1=\"48\" x2=\"154\" y2=\"96\" stroke=\"#1c1311\" stroke-width=\"4.5\"/>\n"
    s = s "  <rect x=\"84\" y=\"100\" width=\"88\" height=\"18\" rx=\"6\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
  } else if (motif == "wind_cards") {
    # 疾风飞牌/战术抽牌
    s = s "  <g transform=\"rotate(-18 102 104)\"><rect x=\"74\" y=\"52\" width=\"58\" height=\"86\" rx=\"8\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"4.5\"/></g>\n"
    s = s "  <g transform=\"rotate(16 154 104)\"><rect x=\"124\" y=\"52\" width=\"58\" height=\"86\" rx=\"8\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"4.5\"/></g>\n"
    s = s "  <rect x=\"98\" y=\"38\" width=\"60\" height=\"90\" rx=\"8\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"5\"/>\n"
    s = s "  <polygon points=\"128,58 144,84 128,110 112,84\" fill=\"#ffffff\" stroke=\"#1c1311\" stroke-width=\"3.5\"/>\n"
  } else if (motif == "anvil_armor") {
    # 锻造铁砧/武装升级
    s = s "  <polygon points=\"56,82 200,82 180,112 154,112 166,154 90,154 102,112 76,112\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <polygon points=\"128,22 138,50 166,54 142,70 150,96 128,80 106,96 114,70 90,54 118,50\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"3.5\"/>\n"
  } else {
    # ember_sword: 燃焰战刃/爆发符文
    s = s "  <path d=\"M 128 24 C 164 64 176 106 158 156 L 98 156 C 80 106 92 64 128 24 Z\" fill=\"" acc_c "\" opacity=\"0.82\"/>\n"
    s = s "  <polygon points=\"128,26 144,62 138,146 118,146 112,62\" fill=\"" main_c "\" stroke=\"#1c1311\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <rect x=\"98\" y=\"138\" width=\"60\" height=\"14\" rx=\"6\" fill=\"" acc_c "\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n"
  }

  s = s "</svg>\n"
  printf "%s", s > path
  close(path)
}

BEGIN {
  # 83 张简洁清晰的《杀戮尖塔》风独立卡面（其余 4 张保留已有手绘 jpg）
  write_svg("bloodletting",     "#4c1026", "#1a0812", "#f43f5e", "#e11d48", "#fde047", "blood_dagger", 2)
  write_svg("burning_pact",     "#4c193a", "#1b0a1a", "#ec4899", "#f97316", "#f59e0b", "burn_scroll", 1)
  write_svg("pommel_strike",    "#542718", "#21100c", "#fb923c", "#cbd5e1", "#f59e0b", "sword_slash", 1)
  write_svg("limit_break",      "#592c0c", "#1f0e06", "#facc15", "#94a3b8", "#fbbf24", "broken_chain", 1)
  write_svg("uppercut",         "#5a2018", "#230c0b", "#fb7185", "#e2e8f0", "#f97316", "gauntlet_fist", 1)
  write_svg("fight_me",         "#5b2116", "#210c0a", "#f97316", "#ef4444", "#fde047", "war_drum", 1)
  write_svg("dominate",         "#44174c", "#190922", "#d946ef", "#94a3b8", "#f43f5e", "broken_chain", 1)
  write_svg("cinder",           "#4e1e18", "#1e0b0a", "#f97316", "#cbd5e1", "#fb923c", "ember_sword", 1)
  write_svg("cascade",          "#183a54", "#0c1828", "#38bdf8", "#38bdf8", "#fde047", "wind_cards", 1)
  write_svg("body_slam",        "#1d4262", "#0d1b2c", "#38bdf8", "#93c5fd", "#fde047", "boot_stomp", 1)
  write_svg("mangle",           "#541624", "#1f090f", "#f43f5e", "#fca5a5", "#f59e0b", "gauntlet_fist", 1)
  write_svg("vicious",          "#451548", "#1a081e", "#e879f9", "#f43f5e", "#fde047", "ember_sword", 1)
  write_svg("pillage",          "#1e3d52", "#0d1b26", "#38bdf8", "#f59e0b", "#bae6fd", "wind_cards", 1)
  write_svg("juggernaut",       "#24425c", "#0f1c29", "#38bdf8", "#94a3b8", "#f97316", "stone_wall", 1)
  write_svg("primal_force",     "#4f321c", "#1e120a", "#fb923c", "#a8a29e", "#fde047", "giant_rock", 1)
  write_svg("twin_strike",      "#5a2416", "#230d09", "#fb923c", "#e2e8f0", "#f97316", "sword_slash", 2)
  write_svg("infernal_blade",   "#5a1718", "#20080a", "#f97316", "#f43f5e", "#fde047", "ember_sword", 1)
  write_svg("hellraiser",       "#58141a", "#1e070b", "#ef4444", "#dc2626", "#fde047", "demon_horns", 1)
  write_svg("unmovable",        "#1b4260", "#0b1a29", "#38bdf8", "#cbd5e1", "#38bdf8", "stone_wall", 1)
  write_svg("true_grit",        "#243d57", "#0f1a28", "#60a5fa", "#94a3b8", "#fb923c", "iron_shield", 1)
  write_svg("barricade",        "#1e3c5a", "#0d1928", "#fbbf24", "#94a3b8", "#facc15", "stone_wall", 1)
  write_svg("headbutt",         "#4d281b", "#1e100c", "#fb923c", "#cbd5e1", "#ef4444", "gauntlet_fist", 1)
  write_svg("pacts_end",        "#481432", "#1a0715", "#f43f5e", "#e11d48", "#fbbf24", "burn_scroll", 1)
  write_svg("aggression",       "#5c2614", "#220d08", "#f97316", "#fbbf24", "#ef4444", "broken_chain", 1)
  write_svg("perfected_strike", "#5e2514", "#240d08", "#facc15", "#f8fafc", "#facc15", "sword_slash", 3)
  write_svg("stone_armor",      "#334155", "#141b26", "#94a3b8", "#94a3b8", "#38bdf8", "stone_wall", 1)
  write_svg("impervious",       "#184266", "#0a1b2e", "#7dd3fc", "#38bdf8", "#fde047", "iron_shield", 1)
  write_svg("colossus",         "#2b3b52", "#111824", "#f59e0b", "#cbd5e1", "#fb923c", "stone_wall", 1)
  write_svg("howl_from_beyond", "#38154e", "#140821", "#c084fc", "#a855f7", "#f43f5e", "purple_mask", 1)
  write_svg("hemokinesis",      "#540f22", "#1c060d", "#f43f5e", "#dc2626", "#fb7185", "blood_dagger", 1)
  write_svg("spite",            "#501222", "#1c070e", "#fb7185", "#e11d48", "#fde047", "blood_dagger", 2)
  write_svg("fiend_fire",       "#5c1222", "#1e060d", "#f97316", "#dc2626", "#fde047", "hell_flame", 2)
  write_svg("demon_form",       "#5c0e18", "#1c0509", "#ef4444", "#ef4444", "#fde047", "demon_horns", 1)
  write_svg("stampede",         "#572c14", "#211008", "#fb923c", "#d97706", "#fde047", "boot_stomp", 1)
  write_svg("anger",            "#5e1b14", "#240a08", "#ef4444", "#f97316", "#fde047", "ember_sword", 1)
  write_svg("battle_trance",    "#183c54", "#0a1926", "#38bdf8", "#0ea5e9", "#fde047", "wind_cards", 1)
  write_svg("tremble",          "#46194f", "#1a0922", "#d946ef", "#a855f7", "#fde047", "purple_mask", 1)
  write_svg("drum_of_battle",   "#542b14", "#201008", "#facc15", "#b45309", "#fde047", "war_drum", 1)
  write_svg("tear_asunder",     "#591322", "#20070d", "#f43f5e", "#f8fafc", "#e11d48", "sword_slash", 2)
  write_svg("dismantle",        "#4f2338", "#1d0c16", "#e879f9", "#e2e8f0", "#d946ef", "sword_slash", 3)
  write_svg("taunt",            "#283a5c", "#101728", "#c084fc", "#60a5fa", "#e879f9", "iron_shield", 1)
  write_svg("whirlwind",        "#1b445c", "#0b1c28", "#38bdf8", "#e2e8f0", "#38bdf8", "whirlwind_axe", 1)
  write_svg("unrelenting",      "#5c2214", "#230c08", "#f97316", "#f8fafc", "#fb923c", "sword_slash", 1)
  write_svg("feel_no_pain",     "#3b2247", "#160d1e", "#c084fc", "#7c3aed", "#38bdf8", "crimson_cape", 1)
  write_svg("not_yet",          "#1b4538", "#0b1c17", "#4ade80", "#22c55e", "#fde047", "iron_jaw", 1)
  write_svg("rampage",          "#5c1d14", "#230a08", "#f97316", "#e11d48", "#fbbf24", "broken_chain", 1)
  write_svg("juggling",         "#243f57", "#0f1b26", "#fbbf24", "#f97316", "#38bdf8", "wind_cards", 1)
  write_svg("bully",            "#501f36", "#1d0b16", "#e879f9", "#cbd5e1", "#d946ef", "gauntlet_fist", 1)
  write_svg("armaments",        "#3b3626", "#17150f", "#facc15", "#94a3b8", "#fbbf24", "anvil_armor", 1)
  write_svg("cruelty",          "#4b1440", "#1b0718", "#e879f9", "#e11d48", "#f0abfc", "ember_sword", 1)
  write_svg("stoke",            "#521d2c", "#1e0a12", "#f472b6", "#f97316", "#fde047", "burn_scroll", 1)
  write_svg("flame_barrier",    "#5c2410", "#240d06", "#fb923c", "#f97316", "#fde047", "hell_flame", 2)
  write_svg("ashen_strike",     "#402236", "#180d16", "#f472b6", "#cbd5e1", "#ec4899", "ember_sword", 1)
  write_svg("brand",            "#571624", "#20070e", "#f43f5e", "#f97316", "#fde047", "burn_scroll", 1)
  write_svg("conflagration",    "#631b0e", "#260905", "#fb923c", "#ea580c", "#fef08a", "hell_flame", 1)
  write_svg("molten_fist",      "#5e2010", "#240c06", "#f97316", "#ea580c", "#fde047", "gauntlet_fist", 1)
  write_svg("inflame",          "#5e2412", "#240d07", "#f59e0b", "#f97316", "#fef08a", "hell_flame", 1)
  write_svg("feed",             "#591020", "#1f050b", "#f43f5e", "#e11d48", "#fef08a", "iron_jaw", 1)
  write_svg("rage",             "#542416", "#200d09", "#f97316", "#38bdf8", "#f97316", "broken_chain", 1)
  write_svg("inferno",          "#5c1014", "#1f0507", "#ef4444", "#dc2626", "#fb923c", "hell_flame", 2)
  write_svg("thrash",           "#591f1a", "#210b0a", "#f43f5e", "#cbd5e1", "#f43f5e", "heavy_hammer", 2)
  write_svg("break",            "#4e1b44", "#1d091c", "#d946ef", "#e2e8f0", "#e879f9", "heavy_hammer", 1)
  write_svg("havoc",            "#421c38", "#180a16", "#ec4899", "#f43f5e", "#fde047", "wind_cards", 1)
  write_svg("offering",         "#570e20", "#1e050c", "#fb7185", "#dc2626", "#fde047", "blood_dagger", 2)
  write_svg("breakthrough",     "#591b18", "#220a09", "#f97316", "#f43f5e", "#fde047", "sword_slash", 2)
  write_svg("crimson_mantle",   "#541222", "#1d060d", "#f43f5e", "#dc2626", "#fde047", "crimson_cape", 1)
  write_svg("shrug_it_off",     "#1e3e59", "#0c1927", "#38bdf8", "#60a5fa", "#e0f2fe", "iron_shield", 1)
  write_svg("corruption",       "#361252", "#140721", "#a855f7", "#9333ea", "#f0abfc", "purple_mask", 1)
  write_svg("pyre",             "#5e280e", "#240e05", "#facc15", "#f59e0b", "#fef9c3", "hell_flame", 1)
  write_svg("blood_wall",       "#521426", "#1d070f", "#f43f5e", "#be123c", "#38bdf8", "stone_wall", 1)
  write_svg("forgotten_ritual", "#3e2252", "#180d22", "#facc15", "#a855f7", "#fde047", "burn_scroll", 1)
  write_svg("expect_a_fight",   "#263c56", "#101926", "#facc15", "#38bdf8", "#fbbf24", "iron_shield", 1)
  write_svg("stomp",            "#572812", "#210e06", "#fb923c", "#cbd5e1", "#f97316", "boot_stomp", 1)
  write_svg("one_two_punch",    "#592414", "#220d08", "#fbbf24", "#e2e8f0", "#fbbf24", "gauntlet_fist", 1)
  write_svg("evil_eye",         "#34164c", "#13081f", "#c084fc", "#7e22ce", "#fde047", "purple_mask", 1)
  write_svg("second_wind",      "#1c3d54", "#0b1925", "#38bdf8", "#38bdf8", "#f472b6", "wind_cards", 1)
  write_svg("bludgeon",         "#592014", "#220b07", "#f97316", "#94a3b8", "#f97316", "heavy_hammer", 1)
  write_svg("iron_wave",        "#243d58", "#0e1926", "#38bdf8", "#cbd5e1", "#38bdf8", "iron_shield", 1)
  write_svg("thunderclap",      "#1c365c", "#0b1629", "#38bdf8", "#facc15", "#fef9c3", "thunder_bolt", 1)
  write_svg("setup_strike",     "#572916", "#210f08", "#fbbf24", "#e2e8f0", "#facc15", "sword_slash", 3)
  write_svg("sword_boomerang",  "#2a3a52", "#111824", "#fb923c", "#e2e8f0", "#fb923c", "whirlwind_axe", 1)
  write_svg("dark_embrace",     "#34134a", "#12071e", "#c084fc", "#7e22ce", "#e879f9", "purple_mask", 1)
  write_svg("giant_rock",       "#453629", "#1c1510", "#d6d3d1", "#78716c", "#e7e5e4", "giant_rock", 1)
  print "Generated 83 clean STS-style SVG card illustrations."
}
