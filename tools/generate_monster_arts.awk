#!/usr/bin/awk -f
# 生成 5 关《杀戮尖塔 2》官方怪物的简洁高辨识度 2D 手绘风格 SVG 立绘 + 伤口/灼伤状态卡插画
function save(path, body) {
  printf "%s", body > path
  close(path)
}
BEGIN {
  # 1. 海洋混混（Seapunk）：青蓝珊瑚冠海星拳手
  save("game/assets/art/monsters/seapunk.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"240\" height=\"300\" viewBox=\"0 0 240 300\">\n" \
"  <path d=\"M 86 78 L 72 40 L 106 62 L 122 26 L 138 62 L 172 44 L 154 80 Z\" fill=\"#f43f5e\" stroke=\"#1a1215\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <ellipse cx=\"120\" cy=\"112\" rx=\"44\" ry=\"40\" fill=\"#0ea5e9\" stroke=\"#1a1215\" stroke-width=\"5\"/>\n" \
"  <polygon points=\"96,104 114,110 100,118\" fill=\"#fef08a\"/><polygon points=\"144,104 126,110 140,118\" fill=\"#fef08a\"/>\n" \
"  <path d=\"M 102 132 Q 120 124 138 134\" fill=\"none\" stroke=\"#1a1215\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n" \
"  <path d=\"M 74 148 L 166 148 L 156 232 L 84 232 Z\" fill=\"#0284c7\" stroke=\"#1a1215\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <rect x=\"84\" y=\"168\" width=\"72\" height=\"16\" fill=\"#f8fafc\"/><rect x=\"86\" y=\"196\" width=\"68\" height=\"14\" fill=\"#f8fafc\"/>\n" \
"  <circle cx=\"56\" cy=\"178\" r=\"24\" fill=\"#38bdf8\" stroke=\"#1a1215\" stroke-width=\"5\"/>\n" \
"  <circle cx=\"184\" cy=\"166\" r=\"26\" fill=\"#38bdf8\" stroke=\"#1a1215\" stroke-width=\"5\"/>\n" \
"  <rect x=\"86\" y=\"230\" width=\"24\" height=\"46\" rx=\"8\" fill=\"#0369a1\" stroke=\"#1a1215\" stroke-width=\"5\"/>\n" \
"  <rect x=\"130\" y=\"230\" width=\"24\" height=\"46\" rx=\"8\" fill=\"#0369a1\" stroke=\"#1a1215\" stroke-width=\"5\"/>\n" \
"</svg>\n")

  # 2. 旧日雕像（Bygone Effigy）：苍古石雕剑士巨像
  save("game/assets/art/monsters/bygone_effigy.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"260\" height=\"320\" viewBox=\"0 0 260 320\">\n" \
"  <rect x=\"62\" y=\"266\" width=\"136\" height=\"34\" rx=\"6\" fill=\"#475569\" stroke=\"#161922\" stroke-width=\"5\"/>\n" \
"  <path d=\"M 74 266 L 86 126 L 174 126 L 186 266 Z\" fill=\"#64748b\" stroke=\"#161922\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <path d=\"M 96 126 L 96 64 Q 130 34 164 64 L 164 126 Z\" fill=\"#94a3b8\" stroke=\"#161922\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <ellipse cx=\"114\" cy=\"86\" rx=\"9\" ry=\"5\" fill=\"#38bdf8\"/><ellipse cx=\"146\" cy=\"86\" rx=\"9\" ry=\"5\" fill=\"#38bdf8\"/>\n" \
"  <polyline points=\"130,48 124,80 136,104 128,126\" fill=\"none\" stroke=\"#38bdf8\" stroke-width=\"3.5\"/>\n" \
"  <polygon points=\"196,42 214,68 206,238 186,238 178,68\" fill=\"#cbd5e1\" stroke=\"#161922\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <rect x=\"168\" y=\"214\" width=\"56\" height=\"14\" rx=\"4\" fill=\"#d97706\" stroke=\"#161922\" stroke-width=\"4\"/>\n" \
"  <path d=\"M 64 140 L 106 130 L 100 202 L 62 192 Z\" fill=\"#94a3b8\" stroke=\"#161922\" stroke-width=\"5\"/>\n" \
"</svg>\n")

  # 3. 残杀千足虫（前/中/后三节）
  save("game/assets/art/monsters/decimillipede_front.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"220\" height=\"260\" viewBox=\"0 0 220 260\">\n" \
"  <path d=\"M 46 210 L 30 246 M 86 218 L 76 250 M 136 218 L 146 250 M 174 210 L 190 246\" stroke=\"#1c1311\" stroke-width=\"8\" stroke-linecap=\"round\"/>\n" \
"  <ellipse cx=\"110\" cy=\"156\" rx=\"72\" ry=\"62\" fill=\"#7c2d12\" stroke=\"#1c1311\" stroke-width=\"5\"/>\n" \
"  <ellipse cx=\"110\" cy=\"144\" rx=\"58\" ry=\"42\" fill=\"#b45309\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n" \
"  <path d=\"M 58 112 L 22 86 L 56 138 Z\" fill=\"#facc15\" stroke=\"#1c1311\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n" \
"  <path d=\"M 162 112 L 198 86 L 164 138 Z\" fill=\"#facc15\" stroke=\"#1c1311\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n" \
"  <circle cx=\"84\" cy=\"138\" r=\"11\" fill=\"#ef4444\" stroke=\"#1c1311\" stroke-width=\"3.5\"/>\n" \
"  <circle cx=\"136\" cy=\"138\" r=\"11\" fill=\"#ef4444\" stroke=\"#1c1311\" stroke-width=\"3.5\"/>\n" \
"  <circle cx=\"84\" cy=\"138\" r=\"4\" fill=\"#fef08a\"/><circle cx=\"136\" cy=\"138\" r=\"4\" fill=\"#fef08a\"/>\n" \
"</svg>\n")

  save("game/assets/art/monsters/decimillipede_middle.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"220\" height=\"260\" viewBox=\"0 0 220 260\">\n" \
"  <path d=\"M 44 210 L 28 246 M 88 218 L 80 250 M 132 218 L 140 250 M 176 210 L 192 246\" stroke=\"#1c1311\" stroke-width=\"8\" stroke-linecap=\"round\"/>\n" \
"  <ellipse cx=\"110\" cy=\"156\" rx=\"74\" ry=\"64\" fill=\"#6b2116\" stroke=\"#1c1311\" stroke-width=\"5\"/>\n" \
"  <ellipse cx=\"110\" cy=\"144\" rx=\"58\" ry=\"42\" fill=\"#c2410c\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n" \
"  <polygon points=\"110,74 126,112 94,112\" fill=\"#fde047\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n" \
"  <polygon points=\"70,92 88,124 62,126\" fill=\"#fb923c\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n" \
"  <polygon points=\"150,92 158,126 132,124\" fill=\"#fb923c\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n" \
"</svg>\n")

  save("game/assets/art/monsters/decimillipede_back.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"220\" height=\"260\" viewBox=\"0 0 220 260\">\n" \
"  <path d=\"M 48 210 L 34 246 M 92 218 L 86 250 M 136 218 L 146 250\" stroke=\"#1c1311\" stroke-width=\"8\" stroke-linecap=\"round\"/>\n" \
"  <ellipse cx=\"108\" cy=\"160\" rx=\"70\" ry=\"58\" fill=\"#5b1a14\" stroke=\"#1c1311\" stroke-width=\"5\"/>\n" \
"  <ellipse cx=\"106\" cy=\"148\" rx=\"54\" ry=\"38\" fill=\"#9a3412\" stroke=\"#1c1311\" stroke-width=\"4\"/>\n" \
"  <path d=\"M 156 122 C 194 98 206 142 178 168\" fill=\"none\" stroke=\"#facc15\" stroke-width=\"11\" stroke-linecap=\"round\"/>\n" \
"  <path d=\"M 156 122 C 194 98 206 142 178 168\" fill=\"none\" stroke=\"#1c1311\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
"</svg>\n")

  # 4. 三骑士：连枷骑士（金红重甲）、魔法骑士（蓝金法盾）、幽灵骑士（紫青幽魂）
  save("game/assets/art/monsters/flail_knight.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"220\" height=\"280\" viewBox=\"0 0 220 280\">\n" \
"  <path d=\"M 64 118 L 156 118 L 166 236 L 54 236 Z\" fill=\"#7f1d1d\" stroke=\"#1a1214\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <path d=\"M 76 122 L 144 122 L 138 228 L 82 228 Z\" fill=\"#64748b\" stroke=\"#1a1214\" stroke-width=\"4\"/>\n" \
"  <path d=\"M 82 118 L 82 66 Q 110 42 138 66 L 138 118 Z\" fill=\"#94a3b8\" stroke=\"#1a1214\" stroke-width=\"5\"/>\n" \
"  <rect x=\"92\" y=\"84\" width=\"36\" height=\"10\" rx=\"4\" fill=\"#111827\"/><circle cx=\"102\" cy=\"89\" r=\"3.5\" fill=\"#facc15\"/><circle cx=\"118\" cy=\"89\" r=\"3.5\" fill=\"#facc15\"/>\n" \
"  <path d=\"M 110 20 L 122 50 L 98 50 Z\" fill=\"#dc2626\" stroke=\"#1a1214\" stroke-width=\"4\"/>\n" \
"  <line x1=\"46\" y1=\"162\" x2=\"26\" y2=\"96\" stroke=\"#d97706\" stroke-width=\"6\" stroke-linecap=\"round\"/>\n" \
"  <circle cx=\"26\" cy=\"84\" r=\"20\" fill=\"#475569\" stroke=\"#1a1214\" stroke-width=\"4.5\"/>\n" \
"  <circle cx=\"26\" cy=\"84\" r=\"7\" fill=\"#f97316\"/>\n" \
"  <rect x=\"76\" y=\"236\" width=\"24\" height=\"32\" rx=\"5\" fill=\"#475569\" stroke=\"#1a1214\" stroke-width=\"4.5\"/>\n" \
"  <rect x=\"120\" y=\"236\" width=\"24\" height=\"32\" rx=\"5\" fill=\"#475569\" stroke=\"#1a1214\" stroke-width=\"4.5\"/>\n" \
"</svg>\n")

  save("game/assets/art/monsters/magi_knight.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"220\" height=\"280\" viewBox=\"0 0 220 280\">\n" \
"  <path d=\"M 68 116 L 152 116 L 166 244 L 54 244 Z\" fill=\"#1e3a8a\" stroke=\"#121521\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <polygon points=\"110,24 146,84 74,84\" fill=\"#2563eb\" stroke=\"#121521\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <rect x=\"84\" y=\"84\" width=\"52\" height=\"36\" rx=\"8\" fill=\"#94a3b8\" stroke=\"#121521\" stroke-width=\"4.5\"/>\n" \
"  <circle cx=\"100\" cy=\"100\" r=\"5\" fill=\"#38bdf8\"/><circle cx=\"120\" cy=\"100\" r=\"5\" fill=\"#38bdf8\"/>\n" \
"  <circle cx=\"46\" cy=\"138\" r=\"24\" fill=\"#38bdf8\" opacity=\"0.35\"/><circle cx=\"46\" cy=\"138\" r=\"15\" fill=\"#bae6fd\" stroke=\"#121521\" stroke-width=\"4\"/>\n" \
"  <path d=\"M 176 126 L 200 140 L 194 196 L 176 212 L 158 196 L 152 140 Z\" fill=\"#0ea5e9\" stroke=\"#fde047\" stroke-width=\"4\"/>\n" \
"</svg>\n")

  save("game/assets/art/monsters/spectral_knight.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"220\" height=\"280\" viewBox=\"0 0 220 280\">\n" \
"  <path d=\"M 62 124 L 158 124 L 174 252 L 144 234 L 122 258 L 98 234 L 74 256 L 48 236 Z\" fill=\"#4c1d95\" stroke=\"#140c24\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <path d=\"M 80 120 L 80 66 Q 110 38 140 66 L 140 120 Z\" fill=\"#6d28d9\" stroke=\"#140c24\" stroke-width=\"5\"/>\n" \
"  <polygon points=\"92,88 106,94 94,102\" fill=\"#5eead4\"/><polygon points=\"128,88 114,94 126,102\" fill=\"#5eead4\"/>\n" \
"  <path d=\"M 34 62 L 50 72 L 42 204 L 26 204 Z\" fill=\"#5eead4\" stroke=\"#140c24\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n" \
"  <circle cx=\"174\" cy=\"112\" r=\"16\" fill=\"#c084fc\" stroke=\"#140c24\" stroke-width=\"4\"/>\n" \
"</svg>\n")

  # 5. Boss 实验体 #C14（三头进化蜥蜴）
  save("game/assets/art/monsters/test_subject.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"300\" height=\"320\" viewBox=\"0 0 300 320\">\n" \
"  <path d=\"M 72 150 L 228 150 L 244 274 L 56 274 Z\" fill=\"#14532d\" stroke=\"#0f1c14\" stroke-width=\"5.5\" stroke-linejoin=\"round\"/>\n" \
"  <path d=\"M 102 158 L 198 158 L 208 266 L 92 266 Z\" fill=\"#22c55e\" opacity=\"0.35\"/>\n" \
"  <!-- 左头 -->\n" \
"  <path d=\"M 76 154 L 46 86 L 92 66 L 116 116 Z\" fill=\"#166534\" stroke=\"#0f1c14\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <circle cx=\"74\" cy=\"94\" r=\"7\" fill=\"#fde047\"/>\n" \
"  <!-- 中主头 -->\n" \
"  <path d=\"M 118 148 L 112 52 L 150 26 L 188 52 L 182 148 Z\" fill=\"#15803d\" stroke=\"#0f1c14\" stroke-width=\"5.5\" stroke-linejoin=\"round\"/>\n" \
"  <polygon points=\"128,74 146,84 132,92\" fill=\"#ef4444\"/><polygon points=\"172,74 154,84 168,92\" fill=\"#ef4444\"/>\n" \
"  <polyline points=\"126,112 138,124 150,112 162,124 174,112\" fill=\"none\" stroke=\"#fef9c3\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n" \
"  <!-- 右头 -->\n" \
"  <path d=\"M 224 154 L 254 86 L 208 66 L 184 116 Z\" fill=\"#166534\" stroke=\"#0f1c14\" stroke-width=\"5\" stroke-linejoin=\"round\"/>\n" \
"  <circle cx=\"226\" cy=\"94\" r=\"7\" fill=\"#fde047\"/>\n" \
"  <!-- 熔岩实验室裂缝核心与巨爪 -->\n" \
"  <circle cx=\"150\" cy=\"204\" r=\"22\" fill=\"#f97316\" stroke=\"#0f1c14\" stroke-width=\"4.5\"/>\n" \
"  <circle cx=\"150\" cy=\"204\" r=\"10\" fill=\"#fef08a\"/>\n" \
"  <path d=\"M 56 268 L 40 296 M 78 272 L 70 298 M 222 272 L 230 298 M 244 268 L 260 296\" stroke=\"#fef08a\" stroke-width=\"7\" stroke-linecap=\"round\"/>\n" \
"</svg>\n")

  # 状态牌插画：伤口（wound）与灼伤（burn）
  save("game/assets/cards/card_wound.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"192\" viewBox=\"0 0 256 192\">\n" \
"  <rect width=\"256\" height=\"192\" fill=\"#261016\"/>\n" \
"  <line x1=\"62\" y1=\"34\" x2=\"194\" y2=\"158\" stroke=\"#dc2626\" stroke-width=\"16\" stroke-linecap=\"round\"/>\n" \
"  <line x1=\"74\" y1=\"148\" x2=\"184\" y2=\"44\" stroke=\"#991b1b\" stroke-width=\"12\" stroke-linecap=\"round\"/>\n" \
"  <line x1=\"68\" y1=\"40\" x2=\"188\" y2=\"152\" stroke=\"#fda4af\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
"</svg>\n")

  save("game/assets/cards/card_burn.svg",
"<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"256\" height=\"192\" viewBox=\"0 0 256 192\">\n" \
"  <rect width=\"256\" height=\"192\" fill=\"#2a120a\"/>\n" \
"  <path d=\"M 128 24 C 166 64 176 106 164 148 C 154 170 102 170 92 148 C 80 106 90 64 128 24 Z\" fill=\"#ea580c\" stroke=\"#1c1311\" stroke-width=\"5\"/>\n" \
"  <path d=\"M 128 70 C 148 96 150 124 142 148 C 136 160 120 160 114 148 C 106 124 108 96 128 70 Z\" fill=\"#fde047\"/>\n" \
"</svg>\n")

  print "Generated 7 monster SVGs + 2 status card SVGs."
}
