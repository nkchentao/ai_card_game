#!/usr/bin/awk -f
# 为《杀戮尖塔 2》静默猎手全部 86 张单人卡 + 小刀/墨影小刀 生成简洁明快的 256x192 SVG 卡牌插画
# Godot 4.3 原生 ThorVG 100% 兼容
# 用法: awk -f tools/generate_silent_arts.awk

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
  s = s "  <circle cx=\"128\" cy=\"96\" r=\"72\" fill=\"" glow "\" opacity=\"0.24\"/>\n"

  if (motif == "twin_daggers") {
    # 静默猎手双匕首交叉/直刺
    s = s "  <path d=\"M 38 140 Q 126 30 218 54\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"11\" stroke-linecap=\"round\" opacity=\"0.82\"/>\n"
    s = s "  <g transform=\"rotate(" (variant == 2 ? "-38" : "-26") " 128 96)\">\n"
    s = s "    <polygon points=\"128,18 140,54 136,126 120,126 116,54\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n"
    s = s "    <line x1=\"128\" y1=\"28\" x2=\"128\" y2=\"118\" stroke=\"#ecfdf5\" stroke-width=\"3\" opacity=\"0.8\"/>\n"
    s = s "    <rect x=\"106\" y=\"124\" width=\"44\" height=\"11\" rx=\"4\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"4\"/>\n"
    s = s "    <rect x=\"122\" y=\"135\" width=\"12\" height=\"28\" rx=\"4\" fill=\"#2c3e35\" stroke=\"#0d1a14\" stroke-width=\"4\"/>\n"
    s = s "  </g>\n"
    if (variant == 2) {
      s = s "  <g transform=\"rotate(36 128 96)\">\n"
      s = s "    <polygon points=\"128,24 139,58 135,124 121,124 117,58\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n"
      s = s "    <rect x=\"108\" y=\"122\" width=\"40\" height=\"10\" rx=\"4\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"4\"/>\n"
      s = s "    <rect x=\"122\" y=\"132\" width=\"12\" height=\"26\" rx=\"4\" fill=\"#2c3e35\" stroke=\"#0d1a14\" stroke-width=\"4\"/>\n"
      s = s "  </g>\n"
    }
  } else if (motif == "shiv_fan") {
    # 扇形齐发飞刀（小刀/刀刃之舞/刀扇/钢铁风暴）
    s = s "  <path d=\"M 44 136 Q 128 24 212 136\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"8\" stroke-linecap=\"round\" opacity=\"0.55\"/>\n"
    s = s "  <g transform=\"rotate(-38 128 134)\"><polygon points=\"128,26 138,60 134,118 122,118 118,60\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"4\"/><rect x=\"114\" y=\"116\" width=\"28\" height=\"9\" rx=\"3\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"3.5\"/></g>\n"
    s = s "  <g transform=\"rotate(0 128 134)\"><polygon points=\"128,20 139,56 135,118 121,118 117,56\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"4.5\"/><rect x=\"112\" y=\"116\" width=\"32\" height=\"10\" rx=\"3\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"3.5\"/></g>\n"
    s = s "  <g transform=\"rotate(38 128 134)\"><polygon points=\"128,26 138,60 134,118 122,118 118,60\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"4\"/><rect x=\"114\" y=\"116\" width=\"28\" height=\"9\" rx=\"3\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"3.5\"/></g>\n"
    if (variant == 2) {
      s = s "  <circle cx=\"128\" cy=\"126\" r=\"16\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"4.5\"/>\n"
    }
  } else if (motif == "poison_flask") {
    # 剧毒烧瓶与沸腾绿泡
    s = s "  <circle cx=\"92\" cy=\"48\" r=\"11\" fill=\"" acc_c "\" opacity=\"0.8\" stroke=\"#0d1a14\" stroke-width=\"3\"/>\n"
    s = s "  <circle cx=\"162\" cy=\"40\" r=\"8\" fill=\"" acc_c "\" opacity=\"0.85\" stroke=\"#0d1a14\" stroke-width=\"3\"/>\n"
    s = s "  <circle cx=\"138\" cy=\"30\" r=\"6\" fill=\"#ecfccb\"/>\n"
    s = s "  <rect x=\"110\" y=\"36\" width=\"36\" height=\"16\" rx=\"5\" fill=\"#a16207\" stroke=\"#0d1a14\" stroke-width=\"4\"/>\n"
    s = s "  <path d=\"M 114 52 L 142 52 L 146 78 L 182 128 C 188 150 168 168 128 168 C 88 168 68 150 74 128 L 110 78 Z\" fill=\"#1e293b\" stroke=\"#0d1a14\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 84 122 Q 108 112 128 122 T 172 122 C 178 144 162 160 128 160 C 94 160 78 144 84 122 Z\" fill=\"" main_c "\"/>\n"
    s = s "  <circle cx=\"116\" cy=\"138\" r=\"7\" fill=\"" acc_c "\"/>\n"
    s = s "  <circle cx=\"144\" cy=\"146\" r=\"5\" fill=\"#ecfccb\"/>\n"
  } else if (motif == "serpent_fang") {
    # 毒蛇盘绕与毒牙（蛇咬/毒雾/群蛇形态/涂毒）
    s = s "  <path d=\"M 58 148 C 44 102 88 52 128 52 C 168 52 212 92 192 138 C 174 168 112 168 92 140\" fill=\"none\" stroke=\"" main_c "\" stroke-width=\"16\" stroke-linecap=\"round\"/>\n"
    s = s "  <path d=\"M 58 148 C 44 102 88 52 128 52 C 168 52 212 92 192 138 C 174 168 112 168 92 140\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"5\" stroke-linecap=\"round\" stroke-dasharray=\"14 12\"/>\n"
    s = s "  <path d=\"M 98 62 L 128 32 L 158 62 L 148 104 L 128 118 L 108 104 Z\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <polygon points=\"114,76 124,84 110,88\" fill=\"#fef08a\"/>\n"
    s = s "  <polygon points=\"142,76 132,84 146,88\" fill=\"#fef08a\"/>\n"
    s = s "  <polygon points=\"116,110 122,136 126,112\" fill=\"#ecfdf5\" stroke=\"#0d1a14\" stroke-width=\"3\"/>\n"
    s = s "  <polygon points=\"140,110 134,136 130,112\" fill=\"#ecfdf5\" stroke=\"#0d1a14\" stroke-width=\"3\"/>\n"
  } else if (motif == "shadow_cloak") {
    # 静默兜帽斗篷与暗影披风（残影/余像/融入暗影/暗影步）
    s = s "  <ellipse cx=\"128\" cy=\"104\" rx=\"72\" ry=\"64\" fill=\"" glow "\" opacity=\"0.28\"/>\n"
    s = s "  <path d=\"M 128 24 C 166 30 184 74 196 158 L 148 148 L 128 168 L 108 148 L 60 158 C 72 74 90 30 128 24 Z\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 128 42 C 150 48 158 76 152 106 L 128 116 L 104 106 C 98 76 106 48 128 42 Z\" fill=\"#0b1613\" stroke=\"#0d1a14\" stroke-width=\"4\"/>\n"
    s = s "  <polygon points=\"110,78 124,84 114,90\" fill=\"" acc_c "\"/>\n"
    s = s "  <polygon points=\"146,78 132,84 142,90\" fill=\"" acc_c "\"/>\n"
  } else if (motif == "sly_cards") {
    # 奇巧滤牌飞卡（早有准备/杂技/计算下注/战术大师/本能反应）
    s = s "  <g transform=\"rotate(-22 108 104)\"><rect x=\"74\" y=\"48\" width=\"68\" height=\"98\" rx=\"8\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"4.5\"/><polygon points=\"108,74 122,96 108,118 94,96\" fill=\"" acc_c "\"/></g>\n"
    s = s "  <g transform=\"rotate(14 146 96)\"><rect x=\"112\" y=\"42\" width=\"68\" height=\"98\" rx=\"8\" fill=\"#134e4a\" stroke=\"#0d1a14\" stroke-width=\"4.5\"/><polygon points=\"146,68 162,92 146,116 130,92\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"3\"/></g>\n"
    s = s "  <path d=\"M 52 148 Q 128 176 206 130\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"6\" stroke-linecap=\"round\"/>\n"
  } else if (motif == "thorn_shield") {
    # 猎手翠甲/荆棘盾牌（防御/生存者/偏折/磨蚀/触不可及）
    s = s "  <path d=\"M 128 24 L 184 50 L 172 124 C 164 150 146 164 128 172 C 110 164 92 150 84 124 L 72 50 Z\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 128 42 L 166 59 L 158 118 C 152 138 140 149 128 156 C 116 149 104 138 98 118 L 90 59 Z\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"4.5\"/>\n"
    if (variant == 2) {
      s = s "  <polygon points=\"66,64 40,56 62,84\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"3.5\"/>\n"
      s = s "  <polygon points=\"190,64 216,56 194,84\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"3.5\"/>\n"
      s = s "  <polygon points=\"78,128 50,136 82,144\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"3.5\"/>\n"
      s = s "  <polygon points=\"178,128 206,136 174,144\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"3.5\"/>\n"
    }
    s = s "  <polygon points=\"128,66 144,96 128,126 112,96\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"4\"/>\n"
  } else if (motif == "agile_step") {
    # 灵动轻靴疾风（灵动步法/后空翻/扫腿/侧步/闪躲翻滚/预判）
    s = s "  <path d=\"M 40 124 Q 108 106 160 124\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"7\" stroke-linecap=\"round\"/>\n"
    s = s "  <path d=\"M 48 146 Q 124 134 206 148\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"5\" stroke-linecap=\"round\" opacity=\"0.75\"/>\n"
    s = s "  <path d=\"M 98 34 L 140 34 L 144 96 L 190 112 L 186 134 L 84 134 L 96 92 Z\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 142 54 L 194 42 L 154 74 L 188 78 L 144 92\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  } else if (motif == "shadow_slash") {
    # 绝命月弧暗刃斩（背刺/刺杀/华丽收场/回响斩击/终结技/谋杀）
    s = s "  <path d=\"M 46 148 C 60 56 154 22 214 54 C 154 58 104 94 74 156 Z\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <path d=\"M 58 136 C 78 68 148 40 198 58\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"6\" stroke-linecap=\"round\"/>\n"
    s = s "  <polygon points=\"168,94 182,124 212,130 184,142 174,170 160,142 132,134 158,122\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"3.5\"/>\n"
  } else if (motif == "bullseye_dagger") {
    # 精准锁敌靶心（精准/精密瞄准/跟踪/暴露/狩猎）
    s = s "  <circle cx=\"128\" cy=\"96\" r=\"58\" fill=\"none\" stroke=\"" main_c "\" stroke-width=\"9\"/>\n"
    s = s "  <circle cx=\"128\" cy=\"96\" r=\"34\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"7\"/>\n"
    s = s "  <circle cx=\"128\" cy=\"96\" r=\"13\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"4\"/>\n"
    s = s "  <line x1=\"128\" y1=\"24\" x2=\"128\" y2=\"168\" stroke=\"#0d1a14\" stroke-width=\"4\"/>\n"
    s = s "  <line x1=\"56\" y1=\"96\" x2=\"200\" y2=\"96\" stroke=\"#0d1a14\" stroke-width=\"4\"/>\n"
    s = s "  <polygon points=\"188,36 146,78 134,90 144,64\" fill=\"" acc_c "\" stroke=\"#0d1a14\" stroke-width=\"3.5\"/>\n"
  } else if (motif == "wraith_mask") {
    # 幽魂颅面与鬼火（幽魂形态/夜魇/尖啸/萎靡/铭记死亡）
    s = s "  <path d=\"M 82 78 C 84 34 172 34 174 78 L 166 138 L 146 164 L 110 164 L 90 138 Z\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <ellipse cx=\"108\" cy=\"94\" rx=\"13\" ry=\"10\" fill=\"#071412\"/>\n"
    s = s "  <ellipse cx=\"148\" cy=\"94\" rx=\"13\" ry=\"10\" fill=\"#071412\"/>\n"
    s = s "  <circle cx=\"108\" cy=\"94\" r=\"5\" fill=\"" acc_c "\"/>\n"
    s = s "  <circle cx=\"148\" cy=\"94\" r=\"5\" fill=\"" acc_c "\"/>\n"
    s = s "  <path d=\"M 112 134 L 120 144 L 128 134 L 136 144 L 144 134\" fill=\"none\" stroke=\"#071412\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n"
  } else {
    # venom_surge：翠绿闪电/爆发（肾上腺素/爆发/子弹时间/速行者/催化）
    s = s "  <polygon points=\"146,18 82,102 122,102 106,174 178,84 134,84\" fill=\"" main_c "\" stroke=\"#0d1a14\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n"
    s = s "  <polygon points=\"138,38 98,94 124,94 118,144 158,92 132,92\" fill=\"" acc_c "\"/>\n"
    s = s "  <circle cx=\"128\" cy=\"96\" r=\"62\" fill=\"none\" stroke=\"" acc_c "\" stroke-width=\"5\" stroke-dasharray=\"16 14\" opacity=\"0.75\"/>\n"
  }

  s = s "</svg>\n"
  print s > path
  close(path)
}

BEGIN {
  # === 2 张小刀衍生牌 ===
  write_svg("shiv", "#164e3f", "#071f1a", "#34d399", "#a7f3d0", "#10b981", "twin_daggers", 1)
  write_svg("ink_shiv", "#1f2937", "#090d16", "#22c55e", "#4ade80", "#a855f7", "twin_daggers", 2)

  # === 86 张静默猎手单人卡 ===
  write_svg("strike_silent", "#1a4731", "#0b1f15", "#34d399", "#86efac", "#10b981", "twin_daggers", 1)
  write_svg("defend_silent", "#164e4a", "#09211f", "#2dd4bf", "#14b8a6", "#99f6e4", "thorn_shield", 1)
  write_svg("neutralize", "#1e3a3a", "#0b1718", "#34d399", "#6ee7b7", "#fbbf24", "twin_daggers", 2)
  write_svg("survivor", "#14532d", "#071f12", "#4ade80", "#22c55e", "#bef264", "thorn_shield", 1)
  write_svg("skewer", "#134e4a", "#071e1c", "#34d399", "#a7f3d0", "#facc15", "shiv_fan", 1)
  write_svg("afterimage", "#115e59", "#082022", "#5eead4", "#2dd4bf", "#ccfbf1", "shadow_cloak", 1)
  write_svg("sidestep", "#1e4d3b", "#0a2018", "#4ade80", "#34d399", "#fde047", "agile_step", 1)
  write_svg("deflect", "#164e63", "#08202c", "#38bdf8", "#2dd4bf", "#e0f2fe", "thorn_shield", 1)
  write_svg("leading_strike", "#14532d", "#071d10", "#34d399", "#6ee7b7", "#22c55e", "twin_daggers", 2)
  write_svg("dash", "#1e4d3b", "#0a1f16", "#4ade80", "#22c55e", "#fef08a", "agile_step", 1)
  write_svg("blade_dance", "#065f46", "#04231b", "#34d399", "#6ee7b7", "#ecfdf5", "shiv_fan", 1)
  write_svg("knife_trap", "#1f3a2e", "#0a1812", "#f59e0b", "#6ee7b7", "#fbbf24", "shiv_fan", 2)
  write_svg("fan_of_knives", "#047857", "#05241a", "#6ee7b7", "#a7f3d0", "#34d399", "shiv_fan", 2)
  write_svg("slice", "#1a4731", "#0b1f15", "#6ee7b7", "#d1fae5", "#10b981", "shadow_slash", 1)
  write_svg("assassinate", "#1f2937", "#090d12", "#f43f5e", "#34d399", "#fb7185", "shadow_slash", 1)
  write_svg("dagger_spray", "#115e59", "#07201e", "#5eead4", "#99f6e4", "#10b981", "shiv_fan", 1)
  write_svg("grand_finale", "#312e81", "#0f102b", "#facc15", "#34d399", "#fde047", "shadow_slash", 1)
  write_svg("suppress", "#1f2d27", "#091310", "#a855f7", "#34d399", "#c084fc", "shadow_slash", 1)
  write_svg("backflip", "#0f4c5c", "#071d24", "#38bdf8", "#2dd4bf", "#bae6fd", "agile_step", 1)
  write_svg("bubble_bubble", "#14532d", "#05200e", "#84cc16", "#22c55e", "#bef264", "poison_flask", 1)
  write_svg("echoing_slash", "#065f46", "#042118", "#2dd4bf", "#5eead4", "#fef08a", "shadow_slash", 1)
  write_svg("blade_of_ink", "#1e1b4b", "#09081a", "#4ade80", "#22c55e", "#c084fc", "shiv_fan", 2)
  write_svg("nightmare", "#2e1065", "#0d061f", "#a855f7", "#c084fc", "#4ade80", "wraith_mask", 1)
  write_svg("bullet_time", "#064e3b", "#031c15", "#facc15", "#34d399", "#fef08a", "venom_surge", 1)
  write_svg("piercing_wail", "#1e293b", "#090f18", "#94a3b8", "#cbd5e1", "#34d399", "wraith_mask", 1)
  write_svg("poisoned_stab", "#14532d", "#072011", "#4ade80", "#86efac", "#84cc16", "twin_daggers", 1)
  write_svg("phantom_blades", "#134e4a", "#061b1a", "#5eead4", "#99f6e4", "#a78bfa", "shiv_fan", 1)
  write_svg("wraith_form", "#0f2926", "#051010", "#2dd4bf", "#ccfbf1", "#4ade80", "wraith_mask", 1)
  write_svg("bouncing_flask", "#166534", "#062111", "#a3e635", "#22c55e", "#d9f99d", "poison_flask", 1)
  write_svg("tools_of_the_trade", "#1f3a32", "#0b1714", "#fbbf24", "#34d399", "#fde68a", "sly_cards", 1)
  write_svg("tactician", "#065f46", "#031e17", "#facc15", "#10b981", "#fef08a", "sly_cards", 1)
  write_svg("hand_trick", "#115e59", "#072220", "#2dd4bf", "#14b8a6", "#fde047", "sly_cards", 1)
  write_svg("leg_sweep", "#14532d", "#071d12", "#4ade80", "#16a34a", "#bbf7d0", "agile_step", 1)
  write_svg("dagger_throw", "#1a4731", "#0a1c13", "#34d399", "#a7f3d0", "#fbbf24", "twin_daggers", 1)
  write_svg("cloak_and_dagger", "#114338", "#071a16", "#34d399", "#0f766e", "#6ee7b7", "shadow_cloak", 1)
  write_svg("infinite_blades", "#065f46", "#042119", "#6ee7b7", "#34d399", "#fef08a", "shiv_fan", 2)
  write_svg("prepared", "#134e4a", "#071e1c", "#38bdf8", "#2dd4bf", "#bae6fd", "sly_cards", 1)
  write_svg("shadow_step", "#1e1b4b", "#09081a", "#2dd4bf", "#0f766e", "#5eead4", "shadow_cloak", 1)
  write_svg("expose", "#1f2937", "#0a0f14", "#f59e0b", "#ef4444", "#fde047", "bullseye_dagger", 1)
  write_svg("reflex", "#0f4c5c", "#071d24", "#34d399", "#2dd4bf", "#fef08a", "sly_cards", 1)
  write_svg("acrobatics", "#0f4c5c", "#061b22", "#5eead4", "#14b8a6", "#e0f2fe", "sly_cards", 1)
  write_svg("blur", "#115e59", "#072120", "#5eead4", "#0d9488", "#ccfbf1", "shadow_cloak", 1)
  write_svg("outbreak", "#14532d", "#051d0d", "#84cc16", "#4ade80", "#ecfccb", "poison_flask", 1)
  write_svg("noxious_fumes", "#166534", "#072110", "#84cc16", "#22c55e", "#bef264", "serpent_fang", 1)
  write_svg("envenom", "#14532d", "#061c0f", "#4ade80", "#16a34a", "#a3e635", "serpent_fang", 1)
  write_svg("footwork", "#065f46", "#031f17", "#4ade80", "#34d399", "#d9f99d", "agile_step", 1)
  write_svg("burst", "#047857", "#042118", "#facc15", "#34d399", "#fef08a", "venom_surge", 1)
  write_svg("the_hunt", "#1f3a2e", "#0a1712", "#f59e0b", "#22c55e", "#fde047", "bullseye_dagger", 1)
  write_svg("expertise", "#115e59", "#071f1e", "#38bdf8", "#2dd4bf", "#fef08a", "sly_cards", 1)
  write_svg("predator", "#14532d", "#071c10", "#4ade80", "#16a34a", "#fef08a", "serpent_fang", 1)
  write_svg("pounce", "#1a4731", "#0a1c13", "#34d399", "#4ade80", "#fef08a", "shadow_slash", 1)
  write_svg("abrasive", "#164e3f", "#071c16", "#84cc16", "#10b981", "#bef264", "thorn_shield", 2)
  write_svg("sucker_punch", "#1e3a32", "#0a1814", "#4ade80", "#34d399", "#fbbf24", "twin_daggers", 1)
  write_svg("accuracy", "#065f46", "#042018", "#34d399", "#10b981", "#fef08a", "bullseye_dagger", 1)
  write_svg("pinpoint", "#115e59", "#061e1d", "#2dd4bf", "#34d399", "#fde047", "bullseye_dagger", 1)
  write_svg("precise_cut", "#164e3f", "#071e18", "#6ee7b7", "#a7f3d0", "#34d399", "shadow_slash", 1)
  write_svg("strangle", "#1f2937", "#0b1117", "#22c55e", "#16a34a", "#bbf7d0", "serpent_fang", 1)
  write_svg("finisher", "#065f46", "#041f18", "#fbbf24", "#6ee7b7", "#fde047", "shadow_slash", 1)
  write_svg("serpent_form", "#14532d", "#051b0e", "#a3e635", "#22c55e", "#fef08a", "serpent_fang", 1)
  write_svg("flick_flack", "#134e4a", "#071d1b", "#2dd4bf", "#6ee7b7", "#fbbf24", "twin_daggers", 2)
  write_svg("adrenaline", "#166534", "#062111", "#84cc16", "#4ade80", "#fef08a", "venom_surge", 1)
  write_svg("backstab", "#1f2937", "#090f14", "#34d399", "#6ee7b7", "#f43f5e", "twin_daggers", 1)
  write_svg("corrosive_wave", "#14532d", "#061d0e", "#84cc16", "#4ade80", "#d9f99d", "venom_surge", 1)
  write_svg("deadly_poison", "#14532d", "#051a0c", "#4ade80", "#22c55e", "#bef264", "poison_flask", 1)
  write_svg("malaise", "#1e293b", "#090e17", "#a855f7", "#94a3b8", "#4ade80", "wraith_mask", 1)
  write_svg("snakebite", "#166534", "#061e0f", "#84cc16", "#22c55e", "#ecfccb", "serpent_fang", 1)
  write_svg("mirage", "#0f4c5c", "#061c22", "#5eead4", "#2dd4bf", "#bef264", "shadow_cloak", 1)
  write_svg("shadowmeld", "#113a36", "#051413", "#2dd4bf", "#0d9488", "#99f6e4", "shadow_cloak", 1)
  write_svg("up_my_sleeve", "#065f46", "#041f17", "#6ee7b7", "#34d399", "#ecfdf5", "shiv_fan", 1)
  write_svg("untouchable", "#115e59", "#061f1e", "#5eead4", "#14b8a6", "#ccfbf1", "thorn_shield", 1)
  write_svg("accelerant", "#166534", "#062010", "#a3e635", "#4ade80", "#fef08a", "venom_surge", 1)
  write_svg("well_laid_plans", "#134e4a", "#071d1b", "#38bdf8", "#14b8a6", "#fde047", "sly_cards", 1)
  write_svg("calculated_gamble", "#1f3a32", "#091815", "#facc15", "#2dd4bf", "#fef08a", "sly_cards", 1)
  write_svg("master_planner", "#115e59", "#061e1d", "#fbbf24", "#2dd4bf", "#fde047", "sly_cards", 1)
  write_svg("murder", "#1f2937", "#090c12", "#f43f5e", "#4ade80", "#fb7185", "shadow_slash", 1)
  write_svg("tracking", "#14532d", "#071c10", "#4ade80", "#22c55e", "#fde047", "bullseye_dagger", 1)
  write_svg("ricochet", "#0f4c5c", "#061b22", "#34d399", "#6ee7b7", "#fde047", "shiv_fan", 1)
  write_svg("haze", "#166534", "#061f10", "#84cc16", "#22c55e", "#99f6e4", "poison_flask", 1)
  write_svg("escape_plan", "#0f4c5c", "#071d24", "#38bdf8", "#2dd4bf", "#e0f2fe", "agile_step", 1)
  write_svg("speedster", "#065f46", "#042018", "#38bdf8", "#34d399", "#fef08a", "venom_surge", 1)
  write_svg("storm_of_steel", "#134e4a", "#061b1a", "#6ee7b7", "#a7f3d0", "#34d399", "shiv_fan", 2)
  write_svg("memento_mori", "#1f2937", "#0a0f14", "#4ade80", "#cbd5e1", "#22c55e", "wraith_mask", 1)
  write_svg("dodge_and_roll", "#115e59", "#061f1d", "#5eead4", "#14b8a6", "#ccfbf1", "agile_step", 1)
  write_svg("hidden_daggers", "#14532d", "#071d11", "#34d399", "#6ee7b7", "#10b981", "twin_daggers", 2)
  write_svg("anticipate", "#0f4c5c", "#061c22", "#4ade80", "#2dd4bf", "#fef08a", "agile_step", 1)
  write_svg("flechettes", "#065f46", "#041f18", "#6ee7b7", "#a7f3d0", "#fbbf24", "shiv_fan", 1)
}
