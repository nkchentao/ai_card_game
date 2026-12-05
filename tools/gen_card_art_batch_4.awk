# Batch 4 专属 2D 卡牌矢量插画生成脚本（共 42 张，100% 独立具象构图，Godot 4.3 ThorVG 兼容）
# 运行方式: awk -f tools/gen_card_art_batch_4.awk

function emit_file(id, body,    path) {
  path = "game/assets/cards/card_" id ".svg"
  printf "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 256 192\" width=\"256\" height=\"192\">\n%s</svg>\n", body > path
  close(path)
  generated_count++
}

# 1. shadow_step 暗影步：地面漆黑长影 + 踏影暗紫双足瞬移残影 + 星尘与时空涟漪
function draw_shadow_step(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0.2\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#100a24\"/><stop offset=\"55%\" stop-color=\"#1e1140\"/><stop offset=\"100%\" stop-color=\"#0a0714\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"glow\" cx=\"66%\" cy=\"62%\" r=\"50%\"><stop offset=\"0%\" stop-color=\"#c084fc\" stop-opacity=\"0.55\"/><stop offset=\"60%\" stop-color=\"#6b21a8\" stop-opacity=\"0.2\"/><stop offset=\"100%\" stop-color=\"#0a0714\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"boot\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#d8b4fe\"/><stop offset=\"45%\" stop-color=\"#9333ea\"/><stop offset=\"100%\" stop-color=\"#3b0764\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"trail\" x1=\"0\" y1=\"0.5\" x2=\"1\" y2=\"0.5\"><stop offset=\"0%\" stop-color=\"#581c87\" stop-opacity=\"0.1\"/><stop offset=\"100%\" stop-color=\"#a855f7\" stop-opacity=\"0.85\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#glow)\"/>\n"
  # 透视石板地平线与地面裂缝
  s = s "<polygon points=\"0,126 256,118 256,192 0,192\" fill=\"#150e28\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<line x1=\"0\" y1=\"156\" x2=\"256\" y2=\"148\" stroke=\"#2e1b52\" stroke-width=\"2\"/>\n"
  s = s "<line x1=\"54\" y1=\"124\" x2=\"12\" y2=\"192\" stroke=\"#2e1b52\" stroke-width=\"2\"/>\n"
  s = s "<line x1=\"188\" y1=\"120\" x2=\"238\" y2=\"192\" stroke=\"#2e1b52\" stroke-width=\"2\"/>\n"
  # 地面黑色狭长人影
  s = s "<path d=\"M 18 176 Q 76 146 138 148 Q 198 150 232 162 Q 190 174 126 176 Q 62 178 18 176 Z\" fill=\"#05040a\" stroke=\"#4c1d95\" stroke-width=\"2\"/>\n"
  # 时空落点紫光涟漪
  s = s "<ellipse cx=\"178\" cy=\"152\" rx=\"46\" ry=\"13\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"3\"/>\n"
  s = s "<ellipse cx=\"178\" cy=\"152\" rx=\"26\" ry=\"7\" fill=\"#7e22ce\" fill-opacity=\"0.45\" stroke=\"#f3e8ff\" stroke-width=\"2\"/>\n"
  # 左侧瞬移残影（双层渐隐）
  s = s "<path d=\"M 44 58 L 62 54 L 78 106 L 96 122 L 70 128 L 54 102 Z\" fill=\"url(#trail)\" stroke=\"#7e22ce\" stroke-width=\"2\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 86 46 L 108 42 L 122 98 L 146 116 L 116 126 L 96 96 Z\" fill=\"url(#trail)\" stroke=\"#a855f7\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n"
  # 主体前踏双靴（后腿蹬起 + 前腿踩影）
  s = s "<path d=\"M 118 28 L 144 34 L 132 96 L 106 116 L 86 112 L 104 88 Z\" fill=\"#4c1d95\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 142 32 L 172 26 L 174 96 L 210 132 L 204 148 L 154 146 L 146 106 Z\" fill=\"url(#boot)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 靴筒绑带与锐利高光
  s = s "<path d=\"M 148 76 L 173 72 M 149 94 L 174 90\" stroke=\"#f5d0fe\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 164 42 L 166 94 L 198 134\" fill=\"none\" stroke=\"#faf5ff\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  # 漂浮星尘与紫电速度线
  s = s "<path d=\"M 28 84 Q 72 72 114 78\" fill=\"none\" stroke=\"#d8b4fe\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 36 108 Q 84 98 128 106\" fill=\"none\" stroke=\"#a855f7\" stroke-width=\"2\" stroke-linecap=\"round\"/>\n"
  s = s "<polygon points=\"66,40 70,48 78,52 70,56 66,64 62,56 54,52 62,48\" fill=\"#f5d0fe\"/>\n"
  s = s "<circle cx=\"198\" cy=\"72\" r=\"4\" fill=\"#e9d5ff\"/>\n"
  s = s "<circle cx=\"216\" cy=\"104\" r=\"3\" fill=\"#c084fc\"/>\n"
  s = s "<circle cx=\"42\" cy=\"132\" r=\"3.5\" fill=\"#d8b4fe\"/>\n"
  s = s "<circle cx=\"124\" cy=\"138\" r=\"2.8\" fill=\"#f3e8ff\"/>\n"
  emit_file("shadow_step", s)
}

# 2. shadowmeld 融入暗影：兜帽刺客半身实体化为缕缕紫黑烟雾消融于阴影中
function draw_shadowmeld(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0.4\"><stop offset=\"0%\" stop-color=\"#1a1033\"/><stop offset=\"55%\" stop-color=\"#0f0a1d\"/><stop offset=\"100%\" stop-color=\"#05030a\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"mist\" cx=\"45%\" cy=\"48%\" r=\"55%\"><stop offset=\"0%\" stop-color=\"#7c3aed\" stop-opacity=\"0.5\"/><stop offset=\"65%\" stop-color=\"#3b0764\" stop-opacity=\"0.2\"/><stop offset=\"100%\" stop-color=\"#05030a\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"cloak\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#6d28d9\"/><stop offset=\"55%\" stop-color=\"#3b1866\"/><stop offset=\"100%\" stop-color=\"#120922\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"wisp\" x1=\"0\" y1=\"0.5\" x2=\"1\" y2=\"0.5\"><stop offset=\"0%\" stop-color=\"#a855f7\"/><stop offset=\"60%\" stop-color=\"#4c1d95\"/><stop offset=\"100%\" stop-color=\"#090514\" stop-opacity=\"0.2\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#mist)\"/>\n"
  # 右侧漆黑幕布阴影背景波
  s = s "<path d=\"M 150 0 C 174 44 138 92 168 140 C 186 168 170 192 170 192 L 256 192 L 256 0 Z\" fill=\"#07040e\"/>\n"
  # 多缕飘散的紫黑暗影烟雾带（从身体向右消融）
  s = s "<path d=\"M 118 46 C 154 28 186 38 228 24 C 200 50 166 48 134 62 Z\" fill=\"url(#wisp)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<path d=\"M 122 76 C 166 64 198 76 244 64 C 210 92 170 86 130 96 Z\" fill=\"url(#wisp)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<path d=\"M 116 108 C 160 100 196 118 238 106 C 204 134 166 124 126 132 Z\" fill=\"url(#wisp)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<path d=\"M 104 142 C 152 136 184 156 226 148 C 194 174 156 164 114 168 Z\" fill=\"url(#wisp)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 左侧实体兜帽刺客半身（左清晰右碎裂）
  s = s "<path d=\"M 44 192 L 54 110 C 56 82 68 58 84 36 C 98 18 120 18 134 32 C 120 44 122 58 136 66 L 122 86 L 138 102 L 118 124 L 134 144 L 106 168 L 118 192 Z\" fill=\"url(#cloak)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 兜帽内部深邃黑暗脸部空腔
  s = s "<path d=\"M 86 44 C 102 36 118 44 120 66 C 114 82 96 86 84 78 C 76 68 78 52 86 44 Z\" fill=\"#07040d\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 兜帽翻折边缘高光
  s = s "<path d=\"M 72 96 C 66 64 78 36 102 26 C 114 22 124 24 130 30\" fill=\"none\" stroke=\"#c4b5fd\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 刺客围巾与肩甲褶皱
  s = s "<path d=\"M 62 114 Q 94 102 126 112 Q 94 130 58 134 Z\" fill=\"#2e1065\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 一双锐利发光翡翠刺客眼眸
  s = s "<polygon points=\"90,62 100,59 98,66\" fill=\"#34d399\"/>\n"
  s = s "<polygon points=\"106,61 116,58 113,65\" fill=\"#6ee7b7\"/>\n"
  # 消融飘散的暗影碎片与幽亮粒子
  s = s "<polygon points=\"146,52 158,46 154,58\" fill=\"#a855f7\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"168,94 182,88 176,102\" fill=\"#c084fc\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"156,138 168,132 164,146\" fill=\"#7e22ce\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"196\" cy=\"46\" r=\"3.5\" fill=\"#e9d5ff\"/>\n"
  s = s "<circle cx=\"218\" cy=\"88\" r=\"3\" fill=\"#34d399\"/>\n"
  s = s "<circle cx=\"184\" cy=\"158\" r=\"2.8\" fill=\"#c084fc\"/>\n"
  s = s "<circle cx=\"40\" cy=\"72\" r=\"2.5\" fill=\"#a855f7\"/>\n"
  emit_file("shadowmeld", s)
}

# 3. shiv 小刀：45度斜置特写寒光短匕首 + 刃尖亮白星芒 + 疾风青寒线
function draw_shiv(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#071718\"/><stop offset=\"55%\" stop-color=\"#0d2e2b\"/><stop offset=\"100%\" stop-color=\"#134e4a\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"gleam\" cx=\"74%\" cy=\"26%\" r=\"42%\"><stop offset=\"0%\" stop-color=\"#ccfbf1\" stop-opacity=\"0.8\"/><stop offset=\"45%\" stop-color=\"#2dd4bf\" stop-opacity=\"0.3\"/><stop offset=\"100%\" stop-color=\"#071718\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"blade_top\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#94a3b8\"/><stop offset=\"50%\" stop-color=\"#f1f5f9\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"blade_bot\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#334155\"/><stop offset=\"60%\" stop-color=\"#64748b\"/><stop offset=\"100%\" stop-color=\"#cbd5e1\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"guard\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fde047\"/><stop offset=\"100%\" stop-color=\"#b45309\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#gleam)\"/>\n"
  # 疾风斜向速度线
  s = s "<line x1=\"18\" y1=\"140\" x2=\"134\" y2=\"44\" stroke=\"#2dd4bf\" stroke-width=\"2.5\" stroke-opacity=\"0.55\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"84\" y1=\"178\" x2=\"234\" y2=\"58\" stroke=\"#5eead4\" stroke-width=\"3\" stroke-opacity=\"0.45\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"148\" y1=\"174\" x2=\"244\" y2=\"96\" stroke=\"#99f6e4\" stroke-width=\"2\" stroke-opacity=\"0.4\" stroke-linecap=\"round\"/>\n"
  # 匕首锋刃上半面（亮钢）
  s = s "<polygon points=\"92,116 196,28 214,24 114,132\" fill=\"url(#blade_top)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 匕首锋刃下半面（暗钢反光）
  s = s "<polygon points=\"114,132 214,24 198,60 124,140\" fill=\"url(#blade_bot)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 刀脊中线与血槽
  s = s "<line x1=\"114\" y1=\"124\" x2=\"206\" y2=\"30\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<line x1=\"118\" y1=\"114\" x2=\"174\" y2=\"64\" stroke=\"#14b8a6\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 黄铜斜十字护手
  s = s "<polygon points=\"74,104 92,102 136,144 126,158 110,146 72,116\" fill=\"url(#guard)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 缠皮短刀柄与配重尾锤
  s = s "<polygon points=\"46,158 84,122 104,142 66,178\" fill=\"#3f2e21\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<line x1=\"56\" y1=\"148\" x2=\"76\" y2=\"168\" stroke=\"#a16207\" stroke-width=\"3\"/>\n"
  s = s "<line x1=\"68\" y1=\"136\" x2=\"88\" y2=\"156\" stroke=\"#a16207\" stroke-width=\"3\"/>\n"
  s = s "<circle cx=\"52\" cy=\"170\" r=\"10\" fill=\"url(#guard)\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 刃尖爆开的耀眼四角亮白星芒
  s = s "<polygon points=\"212,6 218,22 238,26 218,32 212,50 206,32 186,26 206,22\" fill=\"#ffffff\" stroke=\"#5eead4\" stroke-width=\"1.5\"/>\n"
  s = s "<polygon points=\"152,58 155,66 163,69 155,72 152,80 149,72 141,69 149,66\" fill=\"#f0fdfa\"/>\n"
  s = s "<circle cx=\"178\" cy=\"96\" r=\"3.5\" fill=\"#99f6e4\"/>\n"
  s = s "<circle cx=\"136\" cy=\"42\" r=\"3\" fill=\"#ccfbf1\"/>\n"
  emit_file("shiv", s)
}

# 4. shrug_it_off 耸肩无视：稳如泰山的厚重钢铁肩甲 + 两支折断弹飞箭矢与火花
function draw_shrug_it_off(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0.8\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#1a1412\"/><stop offset=\"55%\" stop-color=\"#2e1f1c\"/><stop offset=\"100%\" stop-color=\"#110c0c\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"steel\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#e2e8f0\"/><stop offset=\"45%\" stop-color=\"#64748b\"/><stop offset=\"100%\" stop-color=\"#1e293b\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"steel2\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#94a3b8\"/><stop offset=\"100%\" stop-color=\"#334155\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"gold\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fef08a\"/><stop offset=\"100%\" stop-color=\"#ca8a04\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 背后的暖红战士披风褶皱
  s = s "<path d=\"M 12 192 L 32 94 L 166 112 L 222 192 Z\" fill=\"#7f1d1d\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 下层肩甲铁叶
  s = s "<path d=\"M 36 146 C 72 118 148 118 192 152 L 182 192 L 42 192 Z\" fill=\"url(#steel2)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 主体厚重圆弧钢铁肩甲
  s = s "<path d=\"M 28 134 C 38 72 104 50 166 74 C 194 86 208 112 204 142 C 154 114 78 114 28 134 Z\" fill=\"url(#steel)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 肩甲金色浮雕边饰与中脊
  s = s "<path d=\"M 36 128 C 82 106 154 108 198 134\" fill=\"none\" stroke=\"url(#gold)\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 106 62 L 116 114\" stroke=\"#f8fafc\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  # 铆钉排布
  s = s "<circle cx=\"66\" cy=\"112\" r=\"4.5\" fill=\"url(#gold)\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"116\" cy=\"104\" r=\"4.5\" fill=\"url(#gold)\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"164\" cy=\"112\" r=\"4.5\" fill=\"url(#gold)\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 第一支撞断成 V 字弹飞的羽箭（左侧）
  s = s "<line x1=\"74\" y1=\"76\" x2=\"30\" y2=\"38\" stroke=\"#d97706\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"74\" y1=\"76\" x2=\"102\" y2=\"22\" stroke=\"#b45309\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n"
  s = s "<polygon points=\"22,30 38,34 28,46\" fill=\"#e2e8f0\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"96,16 110,16 106,30 94,28\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 第二支倾斜弹飞的完整长箭（右侧）
  s = s "<line x1=\"154\" y1=\"70\" x2=\"226\" y2=\"24\" stroke=\"#d97706\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n"
  s = s "<polygon points=\"146,74 162,64 158,78\" fill=\"#e2e8f0\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"216,22 232,14 234,26 220,32\" fill=\"#f87171\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 两处金属撞击迸发的明黄橙色火花星芒
  s = s "<polygon points=\"76,58 81,70 94,72 82,78 86,90 74,82 62,88 68,76 58,68 71,69\" fill=\"#fef08a\" stroke=\"#ea580c\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"152,56 156,66 168,68 158,74 160,84 150,76 140,82 146,72 138,65 148,66\" fill=\"#fde047\" stroke=\"#f97316\" stroke-width=\"2\"/>\n"
  s = s "<path d=\"M 178 60 Q 198 44 214 50\" fill=\"none\" stroke=\"#fed7aa\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  emit_file("shrug_it_off", s)
}

# 5. sidestep 侧步：冰蓝疾风残影轻巧侧身，擦身闪开猩红巨刀弯弧斩击
function draw_sidestep(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#081c2e\"/><stop offset=\"55%\" stop-color=\"#102a43\"/><stop offset=\"100%\" stop-color=\"#230c18\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"redslash\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fecaca\"/><stop offset=\"35%\" stop-color=\"#ef4444\"/><stop offset=\"100%\" stop-color=\"#7f1d1d\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"bluefig\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#e0f2fe\"/><stop offset=\"50%\" stop-color=\"#38bdf8\"/><stop offset=\"100%\" stop-color=\"#0284c7\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 左侧两层半透明侧步虚影
  s = s "<path d=\"M 134 52 C 142 52 148 58 148 68 C 148 76 142 82 134 82 C 126 82 120 76 120 68 C 120 58 126 52 134 52 Z M 114 90 L 146 86 L 154 148 L 136 168 L 122 130 L 106 166 L 94 144 Z\" fill=\"#38bdf8\" fill-opacity=\"0.2\" stroke=\"#7dd3fc\" stroke-width=\"1.8\"/>\n"
  s = s "<path d=\"M 98 48 C 106 48 112 54 112 64 C 112 72 106 78 98 78 C 90 78 84 72 84 64 C 84 54 90 48 98 48 Z M 74 86 L 108 82 L 118 144 L 100 168 L 86 128 L 70 164 L 58 142 Z\" fill=\"#0ea5e9\" fill-opacity=\"0.42\" stroke=\"#bae6fd\" stroke-width=\"2.2\"/>\n"
  # 主体轻巧向左闪避的蓝色刺客身形
  s = s "<circle cx=\"62\" cy=\"54\" r=\"15\" fill=\"url(#bluefig)\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<path d=\"M 44 74 L 82 72 L 96 108 L 76 122 L 88 168 L 66 172 L 54 132 L 38 170 L 20 160 L 38 112 Z\" fill=\"url(#bluefig)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 飘飞的围巾与脚下蓝色疾风弧
  s = s "<path d=\"M 76 74 C 102 64 126 70 144 62 C 126 84 96 86 78 88 Z\" fill=\"#7dd3fc\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<path d=\"M 22 174 Q 76 184 134 166\" fill=\"none\" stroke=\"#38bdf8\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 86 100 Q 124 96 154 88\" fill=\"none\" stroke=\"#bae6fd\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  # 右侧擦身劈落的猩红巨型重斩刀光
  s = s "<path d=\"M 192 10 C 154 58 142 118 168 182 C 194 148 214 96 244 26 C 224 44 206 32 192 10 Z\" fill=\"url(#redslash)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 200 22 C 170 68 160 116 174 166\" fill=\"none\" stroke=\"#fef2f2\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  # 刀风擦过处的红蓝交锋火星
  s = s "<polygon points=\"144,80 156,74 150,86 162,92 148,94 146,106 140,94 128,96 138,88 134,76\" fill=\"#fde047\" stroke=\"#ef4444\" stroke-width=\"1.5\"/>\n"
  s = s "<circle cx=\"158\" cy=\"134\" r=\"4\" fill=\"#fca5a5\"/>\n"
  s = s "<circle cx=\"136\" cy=\"50\" r=\"3.5\" fill=\"#e0f2fe\"/>\n"
  emit_file("sidestep", s)
}

# 6. skewer 串刺：耀眼金白长矛高速贯通三层靶环的笔直穿刺光柱
function draw_skewer(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#091c1a\"/><stop offset=\"50%\" stop-color=\"#133a33\"/><stop offset=\"100%\" stop-color=\"#271d0e\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"beam\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#2dd4bf\" stop-opacity=\"0.2\"/><stop offset=\"50%\" stop-color=\"#fde047\" stop-opacity=\"0.9\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"ring1\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#f59e0b\"/><stop offset=\"100%\" stop-color=\"#78350f\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"spear\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#94a3b8\"/><stop offset=\"50%\" stop-color=\"#fef9c3\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 贯穿全图的金色穿刺光柱外晕
  s = s "<polygon points=\"8,162 216,24 236,48 28,186\" fill=\"url(#beam)\" fill-opacity=\"0.38\"/>\n"
  # 第一层靶环（左下后半椭圆）
  s = s "<ellipse cx=\"72\" cy=\"138\" rx=\"16\" ry=\"42\" transform=\"rotate(-22 72 138)\" fill=\"#7c2d12\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<ellipse cx=\"72\" cy=\"138\" rx=\"10\" ry=\"27\" transform=\"rotate(-22 72 138)\" fill=\"url(#ring1)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 第二层靶环（正中）
  s = s "<ellipse cx=\"128\" cy=\"100\" rx=\"16\" ry=\"42\" transform=\"rotate(-22 128 100)\" fill=\"#991b1b\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<ellipse cx=\"128\" cy=\"100\" rx=\"10\" ry=\"27\" transform=\"rotate(-22 128 100)\" fill=\"#facc15\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 第三层靶环（右上）
  s = s "<ellipse cx=\"184\" cy=\"62\" rx=\"16\" ry=\"42\" transform=\"rotate(-22 184 62)\" fill=\"#1e3a8a\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<ellipse cx=\"184\" cy=\"62\" rx=\"10\" ry=\"27\" transform=\"rotate(-22 184 62)\" fill=\"#38bdf8\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 笔直贯穿三靶的炽亮长矛主杆与锋锐枪头
  s = s "<polygon points=\"16,166 198,42 206,54 24,178\" fill=\"url(#spear)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"188,36 244,18 214,68 202,48\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<line x1=\"24\" y1=\"168\" x2=\"230\" y2=\"28\" stroke=\"#fef08a\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 靶面穿孔碎裂星芒与崩飞木铁碎片
  s = s "<polygon points=\"80,126 94,116 88,132 100,136 86,142 82,154 76,138\" fill=\"#fef08a\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"136,88 150,78 144,94 156,98 142,104 138,116 132,100\" fill=\"#fde047\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"194,48 206,38 202,54 214,60 198,64 194,76 188,60\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"116,54 128,48 126,60\" fill=\"#f59e0b\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"164,118 178,112 172,126\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"218,74 232,72 224,84\" fill=\"#38bdf8\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  emit_file("skewer", s)
}

# 7. slice 切割：极锐青白高速刀芒将一块厚铁圆盾斜切为错位滑开的两半
function draw_slice(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#0a1d17\"/><stop offset=\"55%\" stop-color=\"#133128\"/><stop offset=\"100%\" stop-color=\"#091314\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"iron\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#cbd5e1\"/><stop offset=\"50%\" stop-color=\"#64748b\"/><stop offset=\"100%\" stop-color=\"#1e293b\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"cutbeam\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#10b981\"/><stop offset=\"50%\" stop-color=\"#ecfdf5\"/><stop offset=\"100%\" stop-color=\"#34d399\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 背景径向速度光束
  s = s "<polygon points=\"0,164 256,16 256,42 0,188\" fill=\"#10b981\" fill-opacity=\"0.22\"/>\n"
  # 圆盾上半截（向左上错位滑开）
  s = s "<path d=\"M 54 114 A 62 62 0 0 1 164 52 Z\" fill=\"url(#iron)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 68 106 A 46 46 0 0 1 150 60\" fill=\"none\" stroke=\"#94a3b8\" stroke-width=\"4\"/>\n"
  s = s "<circle cx=\"86\" cy=\"68\" r=\"4.5\" fill=\"#e2e8f0\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"124\" cy=\"54\" r=\"4.5\" fill=\"#e2e8f0\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 切口发光熔边（上半）
  s = s "<line x1=\"56\" y1=\"113\" x2=\"162\" y2=\"53\" stroke=\"#6ee7b7\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  # 圆盾下半截（向右下错位滑落）
  s = s "<path d=\"M 92 140 L 202 78 A 62 62 0 0 1 92 140 Z\" fill=\"url(#iron)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 106 132 A 46 46 0 0 0 188 86\" fill=\"none\" stroke=\"#475569\" stroke-width=\"4\"/>\n"
  s = s "<circle cx=\"136\" cy=\"140\" r=\"4.5\" fill=\"#cbd5e1\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"174\" cy=\"122\" r=\"4.5\" fill=\"#cbd5e1\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 切口发光熔边（下半）
  s = s "<line x1=\"94\" y1=\"139\" x2=\"200\" y2=\"79\" stroke=\"#34d399\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  # 贯穿全画面极锐刀芒光带
  s = s "<polygon points=\"8,158 248,18 254,28 14,168\" fill=\"url(#cutbeam)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<line x1=\"10\" y1=\"163\" x2=\"252\" y2=\"23\" stroke=\"#ffffff\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  # 切缝迸发火花与星闪
  s = s "<polygon points=\"128,78 134,90 148,94 134,98 128,112 122,98 108,94 122,90\" fill=\"#ffffff\"/>\n"
  s = s "<circle cx=\"184\" cy=\"54\" r=\"4\" fill=\"#a7f3d0\"/>\n"
  s = s "<circle cx=\"74\" cy=\"132\" r=\"3.5\" fill=\"#6ee7b7\"/>\n"
  s = s "<line x1=\"154\" y1=\"76\" x2=\"172\" y2=\"44\" stroke=\"#fef08a\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"104\" y1=\"112\" x2=\"86\" y2=\"144\" stroke=\"#fef08a\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  emit_file("slice", s)
}

# 8. snakebite 蛇咬：张开血口露出双毒牙扑咬的翡翠眼镜蛇头 + 溅血双牙孔
function draw_snakebite(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#071f13\"/><stop offset=\"55%\" stop-color=\"#133a22\"/><stop offset=\"100%\" stop-color=\"#1f0a0e\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"cobra\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#4ade80\"/><stop offset=\"50%\" stop-color=\"#16a34a\"/><stop offset=\"100%\" stop-color=\"#14532d\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"mouth\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#f43f5e\"/><stop offset=\"100%\" stop-color=\"#881337\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 眼镜蛇展开的颈部宽兜帽
  s = s "<path d=\"M 12 184 C 12 104 38 40 94 26 C 148 16 176 58 144 102 C 118 136 86 154 78 192 Z\" fill=\"#15803d\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 36 168 C 38 112 62 66 96 52 C 118 46 128 68 110 96 C 90 124 70 144 64 176 Z\" fill=\"#bef264\" fill-opacity=\"0.35\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 大张的腥红口腔内部
  s = s "<path d=\"M 96 68 L 196 56 L 176 112 L 136 138 L 88 106 Z\" fill=\"url(#mouth)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 上颚蛇头与锐利眉脊
  s = s "<path d=\"M 58 64 C 76 30 124 22 174 36 C 194 42 212 52 206 64 C 186 72 146 66 112 76 Z\" fill=\"url(#cobra)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 下颚（向下大张）
  s = s "<path d=\"M 86 106 C 114 114 146 124 176 118 C 166 144 128 156 96 142 C 78 134 74 118 86 106 Z\" fill=\"url(#cobra)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 凶厉金眼与黑色竖瞳
  s = s "<ellipse cx=\"134\" cy=\"46\" rx=\"13\" ry=\"8\" transform=\"rotate(-12 134 46)\" fill=\"#facc15\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<ellipse cx=\"135\" cy=\"46\" rx=\"3\" ry=\"7\" transform=\"rotate(-12 135 46)\" fill=\"#0b0f18\"/>\n"
  # 两根修长弯锐的雪白毒牙
  s = s "<path d=\"M 176 62 L 188 104 L 166 72 Z\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 152 66 L 164 106 L 142 74 Z\" fill=\"#f1f5f9\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  # 毒牙尖端滴落的荧光绿毒液
  s = s "<path d=\"M 188 106 C 194 116 192 124 186 124 C 180 124 180 116 188 106 Z\" fill=\"#a3e635\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<path d=\"M 164 108 C 169 116 168 123 163 123 C 158 123 158 116 164 108 Z\" fill=\"#84cc16\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 右下角猩红溅血双牙孔（咬痕特写）
  s = s "<circle cx=\"200\" cy=\"156\" r=\"10\" fill=\"#dc2626\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<circle cx=\"200\" cy=\"156\" r=\"4.5\" fill=\"#450a0a\"/>\n"
  s = s "<circle cx=\"230\" cy=\"144\" r=\"10\" fill=\"#dc2626\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<circle cx=\"230\" cy=\"144\" r=\"4.5\" fill=\"#450a0a\"/>\n"
  s = s "<path d=\"M 200 166 L 198 184 M 230 154 L 228 176\" stroke=\"#ef4444\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  s = s "<circle cx=\"216\" cy=\"172\" r=\"3.5\" fill=\"#f87171\"/>\n"
  emit_file("snakebite", s)
}

# 9. speedster 速行者：展翅发光青金飞翼战靴凌空冲刺 + 五道平行音爆流线
function draw_speedster(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0.5\"><stop offset=\"0%\" stop-color=\"#071e26\"/><stop offset=\"55%\" stop-color=\"#0f3847\"/><stop offset=\"100%\" stop-color=\"#1e1b4b\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"wing\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"45%\" stop-color=\"#fef08a\"/><stop offset=\"100%\" stop-color=\"#f59e0b\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"shoe\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#2dd4bf\"/><stop offset=\"55%\" stop-color=\"#0d9488\"/><stop offset=\"100%\" stop-color=\"#115e59\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 音爆加速光环
  s = s "<ellipse cx=\"156\" cy=\"106\" rx=\"26\" ry=\"64\" transform=\"rotate(14 156 106)\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"3\" stroke-opacity=\"0.65\"/>\n"
  # 五条并行疾速音爆流线
  s = s "<line x1=\"10\" y1=\"46\" x2=\"106\" y2=\"46\" stroke=\"#fde047\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"24\" y1=\"76\" x2=\"114\" y2=\"76\" stroke=\"#5eead4\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"6\" y1=\"110\" x2=\"98\" y2=\"110\" stroke=\"#facc15\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"18\" y1=\"140\" x2=\"126\" y2=\"140\" stroke=\"#2dd4bf\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"36\" y1=\"166\" x2=\"164\" y2=\"166\" stroke=\"#fef08a\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 战靴后方大翼（羽翼层叠）
  s = s "<path d=\"M 118 82 C 88 46 58 26 24 22 C 42 46 66 64 96 86 Z\" fill=\"url(#wing)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 114 96 C 82 70 50 56 18 58 C 44 78 72 92 104 104 Z\" fill=\"url(#wing)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 112 110 C 84 96 58 90 34 94 C 58 108 82 116 108 118 Z\" fill=\"#fcd34d\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  # 凌空冲刺的青金疾风战靴主体
  s = s "<path d=\"M 122 44 L 166 36 L 162 102 L 228 118 C 238 122 238 138 224 144 L 116 146 L 112 114 Z\" fill=\"url(#shoe)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 战靴护踝金边与靴底
  s = s "<path d=\"M 118 134 L 228 132 L 224 146 L 116 148 Z\" fill=\"#facc15\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<path d=\"M 124 62 L 164 56 M 122 82 L 162 76\" stroke=\"#fef08a\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  # 飞翼铆扣与前置小翼
  s = s "<circle cx=\"124\" cy=\"98\" r=\"9\" fill=\"#fef08a\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<path d=\"M 162 94 C 186 78 214 70 236 68 C 218 86 196 98 168 104 Z\" fill=\"url(#wing)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 地面疾风烟弧与星点
  s = s "<path d=\"M 80 176 Q 154 166 238 176\" fill=\"none\" stroke=\"#99f6e4\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<polygon points=\"220,38 224,46 232,50 224,54 220,62 216,54 208,50 216,46\" fill=\"#ffffff\"/>\n"
  emit_file("speedster", s)
}

# 10. spite 怨恨：布满裂纹与猩红荆棘缠绕的愤怒邪眼裂面 + 锯齿怒电
function draw_spite(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#1a050a\"/><stop offset=\"50%\" stop-color=\"#3b0a14\"/><stop offset=\"100%\" stop-color=\"#12040a\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"rage\" cx=\"50%\" cy=\"48%\" r=\"52%\"><stop offset=\"0%\" stop-color=\"#ef4444\" stop-opacity=\"0.65\"/><stop offset=\"65%\" stop-color=\"#991b1b\" stop-opacity=\"0.2\"/><stop offset=\"100%\" stop-color=\"#12040a\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"mask\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#7f1d1d\"/><stop offset=\"50%\" stop-color=\"#450a0a\"/><stop offset=\"100%\" stop-color=\"#1f050a\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#rage)\"/>\n"
  # 四射锯齿状猩红怨恨闪电
  s = s "<polyline points=\"20,30 52,54 44,68 78,82\" fill=\"none\" stroke=\"#f87171\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polyline points=\"236,28 202,52 212,68 178,80\" fill=\"none\" stroke=\"#f87171\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polyline points=\"26,162 62,144 56,130 88,124\" fill=\"none\" stroke=\"#ef4444\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polyline points=\"230,164 194,144 202,130 168,124\" fill=\"none\" stroke=\"#ef4444\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  # 狰狞裂纹愤怒面具/怨灵面孔主体
  s = s "<path d=\"M 128 22 C 166 22 188 52 184 96 C 180 136 156 168 128 174 C 100 168 76 136 72 96 C 68 52 90 22 128 22 Z\" fill=\"url(#mask)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 贯穿眉心与脸颊的炽热红裂痕
  s = s "<polyline points=\"128,24 122,52 134,74 126,96\" fill=\"none\" stroke=\"#fca5a5\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<polyline points=\"84,108 102,114 96,128\" fill=\"none\" stroke=\"#ef4444\" stroke-width=\"2.5\"/>\n"
  s = s "<polyline points=\"172,108 154,114 160,128\" fill=\"none\" stroke=\"#ef4444\" stroke-width=\"2.5\"/>\n"
  # 燃烧白热红焰的邪恶斜吊怒眼
  s = s "<polygon points=\"86,70 118,84 96,94\" fill=\"#fef08a\" stroke=\"#dc2626\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"170,70 138,84 160,94\" fill=\"#fef08a\" stroke=\"#dc2626\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<circle cx=\"102\" cy=\"82\" r=\"3.5\" fill=\"#dc2626\"/>\n"
  s = s "<circle cx=\"154\" cy=\"82\" r=\"3.5\" fill=\"#dc2626\"/>\n"
  # 咬牙切齿的狰狞裂口
  s = s "<path d=\"M 94 128 Q 128 114 162 128 Q 128 156 94 128 Z\" fill=\"#0b0f18\" stroke=\"#ef4444\" stroke-width=\"3\"/>\n"
  s = s "<polygon points=\"104,126 112,138 118,124 128,140 138,124 144,138 152,126\" fill=\"#fee2e2\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 缠绕面具的带刺猩红荆棘藤
  s = s "<path d=\"M 56 64 Q 128 14 200 64\" fill=\"none\" stroke=\"#dc2626\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 62 142 Q 128 182 194 142\" fill=\"none\" stroke=\"#b91c1c\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  s = s "<polygon points=\"88,36 96,24 102,38\" fill=\"#f87171\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"168,36 160,24 154,38\" fill=\"#f87171\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  emit_file("spite", s)
}

# 11. stampede 惊逃：三头叠层暴走野牛低头角撞冲锋 + 翻涌沙尘碎石浪
function draw_stampede(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#2e130c\"/><stop offset=\"55%\" stop-color=\"#5c2212\"/><stop offset=\"100%\" stop-color=\"#1f0e08\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"bull1\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#7c2d12\"/><stop offset=\"100%\" stop-color=\"#270f08\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"bull2\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#b45309\"/><stop offset=\"100%\" stop-color=\"#451a03\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"dust\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#fbbf24\" stop-opacity=\"0.85\"/><stop offset=\"100%\" stop-color=\"#d97706\" stop-opacity=\"0.3\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 远景暴走野牛剪影（左后）
  s = s "<path d=\"M 12 96 C 28 66 64 62 96 76 L 114 98 L 98 124 L 22 128 Z\" fill=\"#3b160c\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<path d=\"M 92 78 C 106 66 116 56 124 44 C 122 64 114 78 102 88 Z\" fill=\"#fef3c7\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 中景冲锋野牛（右后）
  s = s "<path d=\"M 76 68 C 106 38 156 38 188 64 L 210 92 L 182 126 L 86 124 Z\" fill=\"url(#bull2)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 184 62 C 204 46 218 34 228 20 C 228 46 214 68 194 82 Z\" fill=\"#fef3c7\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<circle cx=\"178\" cy=\"74\" r=\"4.5\" fill=\"#ef4444\"/>\n"
  # 前景领头巨牛（低头猛冲 + 锋利弯角 + 踏蹄）
  s = s "<path d=\"M 34 114 C 66 78 126 74 176 96 L 204 128 L 178 158 L 146 150 L 128 176 L 106 172 L 112 146 L 74 148 L 54 174 L 34 166 L 46 138 Z\" fill=\"url(#bull1)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 前景巨牛双弯角
  s = s "<path d=\"M 176 104 C 202 88 222 72 238 56 C 234 86 218 112 192 124 Z\" fill=\"#fffbeb\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 164 120 C 188 118 214 114 236 102 C 220 124 202 134 178 136 Z\" fill=\"#fde68a\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 发光红眼与鼻息白气
  s = s "<polygon points=\"160,112 174,110 168,120\" fill=\"#facc15\" stroke=\"#dc2626\" stroke-width=\"2\"/>\n"
  s = s "<path d=\"M 196 146 Q 218 140 236 148 Q 218 158 196 154 Z\" fill=\"#fef3c7\" fill-opacity=\"0.8\"/>\n"
  # 底部滚滚翻涌沙尘浪与崩飞碎石
  s = s "<path d=\"M 0 164 Q 34 146 66 164 Q 98 148 134 166 Q 170 152 212 168 Q 236 160 256 172 L 256 192 L 0 192 Z\" fill=\"url(#dust)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<polygon points=\"24,148 34,142 36,154\" fill=\"#a8a29e\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"92,158 104,152 102,164\" fill=\"#78716c\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<line x1=\"14\" y1=\"42\" x2=\"76\" y2=\"42\" stroke=\"#fbbf24\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"28\" y1=\"56\" x2=\"94\" y2=\"56\" stroke=\"#f97316\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  emit_file("stampede", s)
}

# 12. stoke 添柴：铁钳夹起灼热劈柴添入炽烈篝火，火焰骤然腾空 + 密集火星
function draw_stoke(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"1\" x2=\"0\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#2c0b05\"/><stop offset=\"55%\" stop-color=\"#1a0a0d\"/><stop offset=\"100%\" stop-color=\"#0a0812\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"fireglow\" cx=\"50%\" cy=\"68%\" r=\"58%\"><stop offset=\"0%\" stop-color=\"#fde047\" stop-opacity=\"0.7\"/><stop offset=\"55%\" stop-color=\"#ea580c\" stop-opacity=\"0.3\"/><stop offset=\"100%\" stop-color=\"#0a0812\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"flame1\" x1=\"0\" y1=\"1\" x2=\"0\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#dc2626\"/><stop offset=\"55%\" stop-color=\"#f97316\"/><stop offset=\"100%\" stop-color=\"#fde047\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"flame2\" x1=\"0\" y1=\"1\" x2=\"0\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#f59e0b\"/><stop offset=\"65%\" stop-color=\"#fef08a\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#fireglow)\"/>\n"
  # 底部篝火石圈与炭火床
  s = s "<ellipse cx=\"128\" cy=\"168\" rx=\"86\" ry=\"18\" fill=\"#451a03\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 交叉堆叠的粗壮原木柴薪
  s = s "<polygon points=\"46,158 176,136 182,154 52,174\" fill=\"#78350f\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"82,134 210,158 204,174 76,152\" fill=\"#92400e\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 腾空而起的多层巨型外焰与内焰
  s = s "<path d=\"M 62 148 C 52 104 82 76 92 46 C 102 68 114 70 126 22 C 146 58 158 72 172 44 C 194 78 206 114 190 148 C 166 164 88 164 62 148 Z\" fill=\"url(#flame1)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 86 146 C 80 112 104 94 126 56 C 146 92 172 110 166 146 C 148 158 104 158 86 146 Z\" fill=\"url(#flame2)\" stroke=\"#ea580c\" stroke-width=\"2.5\"/>\n"
  # 右上角伸入火中的黑铁火钳与新添灼热劈柴
  s = s "<polygon points=\"154,96 244,44 252,58 162,110\" fill=\"#64748b\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<polygon points=\"148,112 248,68 254,80 154,124\" fill=\"#475569\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<polygon points=\"116,96 170,118 162,136 108,114\" fill=\"#b45309\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<line x1=\"116\" y1=\"104\" x2=\"156\" y2=\"120\" stroke=\"#fef08a\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 密集上升的金红火星余烬
  s = s "<circle cx=\"74\" cy=\"42\" r=\"4.5\" fill=\"#fef08a\"/>\n"
  s = s "<circle cx=\"106\" cy=\"24\" r=\"3.5\" fill=\"#ffffff\"/>\n"
  s = s "<circle cx=\"156\" cy=\"30\" r=\"4\" fill=\"#fdba74\"/>\n"
  s = s "<circle cx=\"196\" cy=\"58\" r=\"3.5\" fill=\"#fde047\"/>\n"
  s = s "<circle cx=\"52\" cy=\"82\" r=\"3\" fill=\"#f97316\"/>\n"
  s = s "<polygon points=\"128,12 132,20 128,28 124,20\" fill=\"#ffffff\"/>\n"
  emit_file("stoke", s)
}

# 13. stomp 踩踏：巨型铆钉铁靴狠狠踏碎石板地面 + 熔岩裂纹与崩飞碎石
function draw_stomp(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#17111a\"/><stop offset=\"60%\" stop-color=\"#2e1612\"/><stop offset=\"100%\" stop-color=\"#1a0906\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"ironboot\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#cbd5e1\"/><stop offset=\"45%\" stop-color=\"#64748b\"/><stop offset=\"100%\" stop-color=\"#1e293b\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"lava\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#ef4444\"/><stop offset=\"50%\" stop-color=\"#fef08a\"/><stop offset=\"100%\" stop-color=\"#f97316\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 向下猛踏的高速重压垂直冲击线
  s = s "<line x1=\"74\" y1=\"8\" x2=\"74\" y2=\"58\" stroke=\"#fdba74\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"182\" y1=\"12\" x2=\"182\" y2=\"64\" stroke=\"#fdba74\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 底部被踏碎的青灰石板地面
  s = s "<polygon points=\"0,136 256,136 256,192 0,192\" fill=\"#334155\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 放射状熔岩裂纹（从靴底炸裂）
  s = s "<polygon points=\"128,144 26,184 54,186 128,154 204,186 234,180 144,144\" fill=\"url(#lava)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<polyline points=\"128,148 110,174 126,190\" fill=\"none\" stroke=\"#fef08a\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  s = s "<polyline points=\"86,144 42,158 18,152\" fill=\"none\" stroke=\"#f97316\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  s = s "<polyline points=\"172,144 218,160 242,150\" fill=\"none\" stroke=\"#f97316\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  # 巨型铆钉铁靴本体（垂直猛踏地面）
  s = s "<path d=\"M 88 10 L 154 10 L 160 88 L 194 114 C 202 122 200 138 186 142 L 74 142 C 68 136 70 116 78 104 L 84 82 Z\" fill=\"url(#ironboot)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 护膝铁片、脚背装甲棱线与厚重齿状铁底
  s = s "<path d=\"M 86 52 Q 122 64 156 52\" fill=\"none\" stroke=\"#f8fafc\" stroke-width=\"3.5\"/>\n"
  s = s "<path d=\"M 84 86 L 160 86 L 178 118 L 80 118 Z\" fill=\"#475569\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<rect x=\"72\" y=\"130\" width=\"120\" height=\"14\" rx=\"3\" fill=\"#1e293b\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<circle cx=\"98\" cy=\"102\" r=\"4\" fill=\"#fde047\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"146\" cy=\"102\" r=\"4\" fill=\"#fde047\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 向四周崩飞的棱角碎石块与火星
  s = s "<polygon points=\"24,110 46,98 56,118 32,126\" fill=\"#64748b\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"204,104 226,92 238,112 214,122\" fill=\"#64748b\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"44,74 58,66 64,80 48,84\" fill=\"#94a3b8\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<polygon points=\"196,68 214,62 216,78 200,82\" fill=\"#94a3b8\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"56\" cy=\"132\" r=\"4\" fill=\"#fef08a\"/>\n"
  s = s "<circle cx=\"206\" cy=\"134\" r=\"4\" fill=\"#fef08a\"/>\n"
  emit_file("stomp", s)
}

# 14. stone_armor 岩石铠甲：层层厚重青灰花岗岩板块拼接包裹的岩石胸甲 + 符文绿缝
function draw_stone_armor(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#111820\"/><stop offset=\"55%\" stop-color=\"#1e293b\"/><stop offset=\"100%\" stop-color=\"#0c1218\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"aura\" cx=\"50%\" cy=\"50%\" r=\"52%\"><stop offset=\"0%\" stop-color=\"#34d399\" stop-opacity=\"0.42\"/><stop offset=\"70%\" stop-color=\"#0f766e\" stop-opacity=\"0.12\"/><stop offset=\"100%\" stop-color=\"#0c1218\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"rock1\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#cbd5e1\"/><stop offset=\"50%\" stop-color=\"#64748b\"/><stop offset=\"100%\" stop-color=\"#334155\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"rock2\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#94a3b8\"/><stop offset=\"100%\" stop-color=\"#1e293b\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#aura)\"/>\n"
  # 内层发光翡翠符文核心底衬（透过岩石缝隙发光）
  s = s "<polygon points=\"66,44 190,44 202,108 172,174 84,174 54,108\" fill=\"#34d399\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 左尖岩肩甲块
  s = s "<polygon points=\"24,62 66,30 88,52 74,98 34,92\" fill=\"url(#rock1)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 右尖岩肩甲块
  s = s "<polygon points=\"232,62 190,30 168,52 182,98 222,92\" fill=\"url(#rock1)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 左胸花岗岩大板块
  s = s "<polygon points=\"72,48 122,58 122,114 66,106\" fill=\"url(#rock1)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 右胸花岗岩大板块
  s = s "<polygon points=\"184,48 134,58 134,114 190,106\" fill=\"url(#rock1)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 中央锁骨岩领块
  s = s "<polygon points=\"96,24 160,24 148,50 108,50\" fill=\"url(#rock2)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 腹部下层拼接三块岩石护板
  s = s "<polygon points=\"72,116 122,124 116,172 82,164\" fill=\"url(#rock2)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"184,116 134,124 140,172 174,164\" fill=\"url(#rock2)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"116,120 140,120 136,178 120,178\" fill=\"url(#rock1)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 岩块切面亮边与石纹凿痕
  s = s "<polyline points=\"76,56 116,64 116,86\" fill=\"none\" stroke=\"#e2e8f0\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  s = s "<polyline points=\"180,56 140,64 140,86\" fill=\"none\" stroke=\"#e2e8f0\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  s = s "<polyline points=\"34,62 64,38 78,52\" fill=\"none\" stroke=\"#f1f5f9\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  s = s "<polyline points=\"222,62 192,38 178,52\" fill=\"none\" stroke=\"#f1f5f9\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  # 中央镶嵌翡翠矿晶
  s = s "<polygon points=\"128,74 138,94 128,112 118,94\" fill=\"#6ee7b7\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<circle cx=\"46\" cy=\"144\" r=\"3.5\" fill=\"#6ee7b7\"/>\n"
  s = s "<circle cx=\"212\" cy=\"142\" r=\"3.5\" fill=\"#6ee7b7\"/>\n"
  emit_file("stone_armor", s)
}

# 15. storm_of_steel 钢铁风暴：螺旋狂暴旋转的银青钢铁飞刃龙卷风暴
function draw_storm_of_steel(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#0b1622\"/><stop offset=\"55%\" stop-color=\"#162a3d\"/><stop offset=\"100%\" stop-color=\"#0a111a\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"vortex\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#38bdf8\" stop-opacity=\"0.25\"/><stop offset=\"50%\" stop-color=\"#e2e8f0\" stop-opacity=\"0.85\"/><stop offset=\"100%\" stop-color=\"#0284c7\" stop-opacity=\"0.25\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"steelb\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"55%\" stop-color=\"#94a3b8\"/><stop offset=\"100%\" stop-color=\"#334155\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 倒锥形螺旋钢铁龙卷风主体轮廓
  s = s "<path d=\"M 42 22 C 92 4 164 4 214 22 C 194 74 166 122 146 178 C 134 184 122 184 110 178 C 90 122 62 74 42 22 Z\" fill=\"url(#vortex)\" fill-opacity=\"0.42\" stroke=\"#7dd3fc\" stroke-width=\"2.5\"/>\n"
  # 五层狂暴高速旋转气流光环
  s = s "<ellipse cx=\"128\" cy=\"32\" rx=\"92\" ry=\"18\" fill=\"none\" stroke=\"#e0f2fe\" stroke-width=\"4\"/>\n"
  s = s "<ellipse cx=\"128\" cy=\"64\" rx=\"74\" ry=\"16\" fill=\"none\" stroke=\"#7dd3fc\" stroke-width=\"3.5\"/>\n"
  s = s "<ellipse cx=\"128\" cy=\"98\" rx=\"58\" ry=\"14\" fill=\"none\" stroke=\"#f8fafc\" stroke-width=\"3.5\"/>\n"
  s = s "<ellipse cx=\"128\" cy=\"132\" rx=\"42\" ry=\"11\" fill=\"none\" stroke=\"#38bdf8\" stroke-width=\"3\"/>\n"
  s = s "<ellipse cx=\"128\" cy=\"162\" rx=\"24\" ry=\"7\" fill=\"none\" stroke=\"#bae6fd\" stroke-width=\"2.5\"/>\n"
  # 环绕风暴高速飞舞的 7 把不同姿态寒光钢刃
  s = s "<polygon points=\"24,42 74,26 66,44 36,48\" fill=\"url(#steelb)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"182,18 236,34 218,48 186,34\" fill=\"url(#steelb)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"78,66 134,56 124,74 88,76\" fill=\"url(#steelb)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"146,84 206,72 194,92 152,96\" fill=\"url(#steelb)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"46,98 100,112 86,124 52,110\" fill=\"url(#steelb)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"110,126 168,116 158,136 118,136\" fill=\"url(#steelb)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"86,154 134,162 122,172 90,164\" fill=\"url(#steelb)\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n"
  # 金属刮擦星闪与飞扬电光碎屑
  s = s "<polygon points=\"212,60 216,68 224,72 216,76 212,84 208,76 200,72 208,68\" fill=\"#ffffff\"/>\n"
  s = s "<polygon points=\"42,134 45,140 52,143 45,146 42,152 39,146 32,143 39,140\" fill=\"#e0f2fe\"/>\n"
  s = s "<circle cx=\"178\" cy=\"144\" r=\"3.5\" fill=\"#7dd3fc\"/>\n"
  s = s "<circle cx=\"74\" cy=\"16\" r=\"3\" fill=\"#ffffff\"/>\n"
  emit_file("storm_of_steel", s)
}

# 16. strangle 紧勒：带刺暗紫锁链死死缠绕勒紧中央红紫核心/喉结的窒息压迫画面
function draw_strangle(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#14071d\"/><stop offset=\"55%\" stop-color=\"#270c33\"/><stop offset=\"100%\" stop-color=\"#0c0412\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"choke\" cx=\"50%\" cy=\"50%\" r=\"46%\"><stop offset=\"0%\" stop-color=\"#f43f5e\" stop-opacity=\"0.85\"/><stop offset=\"55%\" stop-color=\"#9f1239\" stop-opacity=\"0.3\"/><stop offset=\"100%\" stop-color=\"#0c0412\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"core\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fda4af\"/><stop offset=\"50%\" stop-color=\"#e11d48\"/><stop offset=\"100%\" stop-color=\"#4c0519\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"chain\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#d8b4fe\"/><stop offset=\"50%\" stop-color=\"#7e22ce\"/><stop offset=\"100%\" stop-color=\"#2e1065\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#choke)\"/>\n"
  # 中央被挤压变形、青筋/裂光外溢的喉核心柱
  s = s "<path d=\"M 98 18 C 116 14 140 14 158 18 L 146 84 L 158 174 C 140 178 116 178 98 174 L 110 84 Z\" fill=\"url(#core)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 核心挤压裂光纹
  s = s "<polyline points=\"128,28 122,52 132,68\" fill=\"none\" stroke=\"#ffe4e6\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<polyline points=\"128,124 136,144 124,166\" fill=\"none\" stroke=\"#fda4af\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 向左右强力拉扯绷直的暗紫重链主线
  s = s "<path d=\"M 4 74 C 54 78 90 88 128 86 C 166 84 204 72 252 68\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"16\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 4 74 C 54 78 90 88 128 86 C 166 84 204 72 252 68\" fill=\"none\" stroke=\"url(#chain)\" stroke-width=\"10\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 4 120 C 56 116 92 104 128 106 C 164 108 202 122 252 126\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"16\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 4 120 C 56 116 92 104 128 106 C 164 108 202 122 252 126\" fill=\"none\" stroke=\"url(#chain)\" stroke-width=\"10\" stroke-linecap=\"round\"/>\n"
  # 死死绞紧中央的交叉锁链环与铁扣
  s = s "<ellipse cx=\"104\" cy=\"96\" rx=\"18\" ry=\"12\" transform=\"rotate(-22 104 96)\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"9\"/>\n"
  s = s "<ellipse cx=\"104\" cy=\"96\" rx=\"18\" ry=\"12\" transform=\"rotate(-22 104 96)\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"4.5\"/>\n"
  s = s "<ellipse cx=\"152\" cy=\"96\" rx=\"18\" ry=\"12\" transform=\"rotate(22 152 96)\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"9\"/>\n"
  s = s "<ellipse cx=\"152\" cy=\"96\" rx=\"18\" ry=\"12\" transform=\"rotate(22 152 96)\" fill=\"none\" stroke=\"#c084fc\" stroke-width=\"4.5\"/>\n"
  s = s "<rect x=\"114\" y=\"82\" width=\"28\" height=\"28\" rx=\"8\" fill=\"url(#chain)\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 锁链倒刺荆棘
  s = s "<polygon points=\"46,66 56,50 64,68\" fill=\"#e9d5ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<polygon points=\"194,62 204,46 212,64\" fill=\"#e9d5ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<polygon points=\"54,124 62,142 72,122\" fill=\"#e9d5ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<polygon points=\"186,126 196,144 204,126\" fill=\"#e9d5ff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 窒息绷紧的红色压力弧与崩裂火星
  s = s "<path d=\"M 12 48 L 36 58 M 244 46 L 220 56\" stroke=\"#fb7185\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<circle cx=\"128\" cy=\"96\" r=\"4.5\" fill=\"#ffe4e6\"/>\n"
  emit_file("strangle", s)
}

# 17. strike_silent 打击（静默猎手）：双翠绿淬毒弯刃交叉迅捷劈斩的弯弧绿影光轨
function draw_strike_silent(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#071b14\"/><stop offset=\"55%\" stop-color=\"#0f2f23\"/><stop offset=\"100%\" stop-color=\"#071210\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"arc1\" x1=\"1\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ecfdf5\"/><stop offset=\"45%\" stop-color=\"#34d399\"/><stop offset=\"100%\" stop-color=\"#059669\" stop-opacity=\"0.15\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"kukri\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#f8fafc\"/><stop offset=\"50%\" stop-color=\"#94a3b8\"/><stop offset=\"100%\" stop-color=\"#1e293b\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 自右上向左下疾挥的宽大翡翠弯弧斩光轨迹
  s = s "<path d=\"M 218 22 C 138 22 66 64 24 146 C 54 114 118 82 198 70 C 216 54 224 38 218 22 Z\" fill=\"url(#arc1)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 206 34 C 142 36 82 70 42 126\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  # 第二道低位反手翠绿切斩细弧
  s = s "<path d=\"M 232 94 C 174 118 112 146 64 176 C 118 164 176 144 232 114 Z\" fill=\"#10b981\" fill-opacity=\"0.72\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 静默猎手标志性反曲弯匕首（握柄在左下、弯刃斜斩向右中）
  s = s "<path d=\"M 82 144 C 112 108 156 80 218 68 C 194 98 154 128 100 156 Z\" fill=\"url(#kukri)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 淬毒翡翠刃口亮边
  s = s "<path d=\"M 98 152 C 148 128 186 100 212 72\" fill=\"none\" stroke=\"#6ee7b7\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  # 弯刃护手与缠布握柄
  s = s "<polygon points=\"68,136 86,134 106,160 92,170\" fill=\"#065f46\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"32,172 72,146 88,166 48,186\" fill=\"#3f2e21\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<circle cx=\"38\" cy=\"178\" r=\"8\" fill=\"#34d399\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 斩击命中点绿白星芒与飞溅毒雾珠
  s = s "<polygon points=\"216,52 222,64 236,68 222,72 216,84 210,72 196,68 210,64\" fill=\"#ffffff\" stroke=\"#10b981\" stroke-width=\"1.5\"/>\n"
  s = s "<circle cx=\"146\" cy=\"42\" r=\"4\" fill=\"#6ee7b7\"/>\n"
  s = s "<circle cx=\"84\" cy=\"78\" r=\"3.5\" fill=\"#a7f3d0\"/>\n"
  s = s "<circle cx=\"178\" cy=\"144\" r=\"4\" fill=\"#34d399\"/>\n"
  emit_file("strike_silent", s)
}

# 18. sucker_punch 突然一拳：从暗角斜向突袭轰出的缠绷带重拳 + 歪斜明黄星爆冲击
function draw_sucker_punch(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#0b141a\"/><stop offset=\"55%\" stop-color=\"#1a2b25\"/><stop offset=\"100%\" stop-color=\"#38210c\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"fist\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#94a3b8\"/><stop offset=\"55%\" stop-color=\"#e2e8f0\"/><stop offset=\"100%\" stop-color=\"#fef3c7\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"pow\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"50%\" stop-color=\"#fde047\"/><stop offset=\"100%\" stop-color=\"#ea580c\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 突袭命中瞬间炸开的歪斜漫画冲击星爆
  s = s "<polygon points=\"184,12 196,46 236,28 214,66 248,86 210,100 232,138 190,118 176,154 162,116 124,132 146,94 114,68 156,64\" fill=\"url(#pow)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 冲击波同心震动半环
  s = s "<path d=\"M 176 28 A 56 56 0 0 1 228 118\" fill=\"none\" stroke=\"#fef08a\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  # 从左下暗影疾速伸出的前臂与缠绷带格斗拳
  s = s "<polygon points=\"0,162 96,102 122,140 24,192 0,192\" fill=\"#1e3a34\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 紧握重拳主体（四指关节 + 拇指扣紧）
  s = s "<path d=\"M 86 98 L 138 64 C 152 56 172 64 176 80 L 182 104 C 184 118 172 132 156 136 L 114 146 L 86 98 Z\" fill=\"url(#fist)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 缠绕拳背与手腕的交叉绷带条纹
  s = s "<line x1=\"96\" y1=\"104\" x2=\"126\" y2=\"142\" stroke=\"#64748b\" stroke-width=\"4\"/>\n"
  s = s "<line x1=\"114\" y1=\"90\" x2=\"144\" y2=\"134\" stroke=\"#64748b\" stroke-width=\"4\"/>\n"
  s = s "<line x1=\"134\" y1=\"76\" x2=\"164\" y2=\"120\" stroke=\"#475569\" stroke-width=\"3.5\"/>\n"
  # 突出的指节与扣压大拇指
  s = s "<path d=\"M 118 114 C 134 106 156 108 164 122 C 154 134 132 136 118 128 Z\" fill=\"#cbd5e1\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<circle cx=\"154\" cy=\"74\" r=\"7\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"168\" cy=\"88\" r=\"7\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 拳风高速突进斜线与被震飞的晕眩白星
  s = s "<line x1=\"16\" y1=\"130\" x2=\"74\" y2=\"94\" stroke=\"#5eead4\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"46\" y1=\"178\" x2=\"104\" y2=\"144\" stroke=\"#fde047\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<polygon points=\"226,154 230,162 238,164 231,169 233,178 226,173 218,178 220,169 214,164 222,162\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"144\" cy=\"32\" r=\"4.5\" fill=\"#fef08a\"/>\n"
  s = s "<circle cx=\"238\" cy=\"54\" r=\"4\" fill=\"#ffffff\"/>\n"
  emit_file("sucker_punch", s)
}

# 19. suppress 压制：泰山压顶垂直砸落的沉重赤铁战锤 + 向下压力波按死暗影触须
function draw_suppress(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#23090c\"/><stop offset=\"55%\" stop-color=\"#3b1218\"/><stop offset=\"100%\" stop-color=\"#120810\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"hammer\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#f87171\"/><stop offset=\"45%\" stop-color=\"#991b1b\"/><stop offset=\"100%\" stop-color=\"#3b0712\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"pwave\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fde047\"/><stop offset=\"100%\" stop-color=\"#ef4444\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 两侧向下强压的粗壮金色压力箭头
  s = s "<polygon points=\"24,26 42,26 42,88 54,88 33,120 12,88 24,88\" fill=\"url(#pwave)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"214,26 232,26 232,88 244,88 223,120 202,88 214,88\" fill=\"url(#pwave)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  # 底部被死死按在地面挣扎的暗紫阴影触须
  s = s "<path d=\"M 18 176 C 46 146 84 152 128 164 C 172 152 210 146 238 176 C 194 186 62 186 18 176 Z\" fill=\"#3b0764\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<path d=\"M 36 164 C 24 148 32 132 50 140 M 220 164 C 232 148 224 132 206 140\" fill=\"none\" stroke=\"#7e22ce\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n"
  # 压制冲击扁平光环（地表扩散）
  s = s "<ellipse cx=\"128\" cy=\"154\" rx=\"96\" ry=\"16\" fill=\"none\" stroke=\"#fde047\" stroke-width=\"4\"/>\n"
  s = s "<ellipse cx=\"128\" cy=\"154\" rx=\"64\" ry=\"10\" fill=\"#ef4444\" fill-opacity=\"0.45\" stroke=\"#fef08a\" stroke-width=\"2.5\"/>\n"
  # 垂直砸落的硕大铁棘重锤柄与锤头
  s = s "<rect x=\"116\" y=\"4\" width=\"24\" height=\"66\" fill=\"#78350f\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<polygon points=\"64,58 192,58 184,142 72,142\" fill=\"url(#hammer)\" stroke=\"#0b0f18\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n"
  # 锤头钢铁包边、棱脊与铆钉
  s = s "<rect x=\"64\" y=\"58\" width=\"128\" height=\"18\" fill=\"#94a3b8\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<rect x=\"70\" y=\"124\" width=\"116\" height=\"18\" fill=\"#cbd5e1\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<polygon points=\"128,82 146,100 128,118 110,100\" fill=\"#fef08a\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<circle cx=\"86\" cy=\"100\" r=\"5\" fill=\"#e2e8f0\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"170\" cy=\"100\" r=\"5\" fill=\"#e2e8f0\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 锤底压碎出的炽亮火星
  s = s "<circle cx=\"74\" cy=\"156\" r=\"4\" fill=\"#fef08a\"/>\n"
  s = s "<circle cx=\"182\" cy=\"156\" r=\"4\" fill=\"#fef08a\"/>\n"
  emit_file("suppress", s)
}

# 20. survivor 生存者：风雪暗林下披着翠绿破斗篷蹲守坚实刻痕圆盾与温暖篝火的旅人
function draw_survivor(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#071822\"/><stop offset=\"55%\" stop-color=\"#102e35\"/><stop offset=\"100%\" stop-color=\"#1a140d\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"camp\" cx=\"78%\" cy=\"72%\" r=\"48%\"><stop offset=\"0%\" stop-color=\"#fbbf24\" stop-opacity=\"0.7\"/><stop offset=\"55%\" stop-color=\"#d97706\" stop-opacity=\"0.22\"/><stop offset=\"100%\" stop-color=\"#071822\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"wood\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#b45309\"/><stop offset=\"55%\" stop-color=\"#78350f\"/><stop offset=\"100%\" stop-color=\"#451a03\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"hood\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#34d399\"/><stop offset=\"55%\" stop-color=\"#047857\"/><stop offset=\"100%\" stop-color=\"#064e3b\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#camp)\"/>\n"
  # 远景暗林雪松剪影
  s = s "<polygon points=\"18,162 42,58 66,162\" fill=\"#0b2229\"/>\n"
  s = s "<polygon points=\"188,162 214,48 242,162\" fill=\"#0b2229\"/>\n"
  # 地面积雪与泥土线
  s = s "<path d=\"M 0 156 Q 92 146 256 160 L 256 192 L 0 192 Z\" fill=\"#1e293b\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 右侧角落微弱却温暖的小篝火
  s = s "<path d=\"M 196 164 C 192 142 206 130 212 112 C 220 130 234 142 228 164 Z\" fill=\"#f97316\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<path d=\"M 204 162 C 202 148 210 140 212 128 C 218 140 222 148 220 162 Z\" fill=\"#fef08a\"/>\n"
  # 蹲守盾后的翠绿斗篷旅人上半身剪影
  s = s "<path d=\"M 36 168 L 48 92 C 54 62 76 42 102 44 C 122 46 134 64 136 86 L 146 168 Z\" fill=\"url(#hood)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<ellipse cx=\"104\" cy=\"72\" rx=\"16\" ry=\"14\" fill=\"#061412\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"110\" cy=\"70\" r=\"3.5\" fill=\"#fef08a\"/>\n"
  # 挡在身前划痕累累却坚不可摧的铁箍木盾
  s = s "<path d=\"M 92 84 C 124 72 158 76 176 92 C 180 132 166 164 132 178 C 100 164 88 132 92 84 Z\" fill=\"url(#wood)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 铁箍盾边与中心铁脐
  s = s "<path d=\"M 98 90 C 126 80 154 84 170 96 C 172 130 160 156 132 170 C 106 156 94 130 98 90 Z\" fill=\"none\" stroke=\"#94a3b8\" stroke-width=\"4\"/>\n"
  s = s "<circle cx=\"134\" cy=\"126\" r=\"15\" fill=\"#cbd5e1\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 盾面斜向刀剑旧刻痕
  s = s "<line x1=\"108\" y1=\"104\" x2=\"126\" y2=\"116\" stroke=\"#fef3c7\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"144\" y1=\"142\" x2=\"162\" y2=\"128\" stroke=\"#fef3c7\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  # 斜飞的白色风雪点与寒风线
  s = s "<line x1=\"14\" y1=\"34\" x2=\"68\" y2=\"24\" stroke=\"#bae6fd\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-opacity=\"0.65\"/>\n"
  s = s "<line x1=\"144\" y1=\"32\" x2=\"216\" y2=\"18\" stroke=\"#bae6fd\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-opacity=\"0.65\"/>\n"
  s = s "<circle cx=\"34\" cy=\"68\" r=\"3\" fill=\"#e0f2fe\"/>\n"
  s = s "<circle cx=\"156\" cy=\"48\" r=\"3\" fill=\"#e0f2fe\"/>\n"
  s = s "<circle cx=\"232\" cy=\"84\" r=\"2.8\" fill=\"#fde047\"/>\n"
  emit_file("survivor", s)
}

# 21. sword_boomerang 飞剑回旋镖：沿巨大发光8字(∞)轨迹飞舞的金色曲刃回旋剑
function draw_sword_boomerang(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#1d0d0a\"/><stop offset=\"55%\" stop-color=\"#331512\"/><stop offset=\"100%\" stop-color=\"#140b18\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"orbit\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#f97316\"/><stop offset=\"50%\" stop-color=\"#fef08a\"/><stop offset=\"100%\" stop-color=\"#ef4444\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"gsword\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"45%\" stop-color=\"#fde047\"/><stop offset=\"100%\" stop-color=\"#d97706\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 巨大的发光 8 字形 (∞) 双环回旋轨迹（底辉 + 锐利主轨）
  s = s "<path d=\"M 128 96 C 96 42 28 38 26 96 C 24 154 96 150 128 96 C 160 42 232 38 230 96 C 228 154 160 150 128 96 Z\" fill=\"none\" stroke=\"#ea580c\" stroke-width=\"14\" stroke-opacity=\"0.38\"/>\n"
  s = s "<path d=\"M 128 96 C 96 42 28 38 26 96 C 24 154 96 150 128 96 C 160 42 232 38 230 96 C 228 154 160 150 128 96 Z\" fill=\"none\" stroke=\"url(#orbit)\" stroke-width=\"6\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 128 96 C 96 42 28 38 26 96 C 24 154 96 150 128 96 C 160 42 232 38 230 96 C 228 154 160 150 128 96 Z\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"2\" stroke-dasharray=\"18 14\"/>\n"
  # 左半环半透明回旋飞剑残影
  s = s "<path d=\"M 44 128 C 34 94 50 62 84 48 C 68 78 62 104 68 134 Z\" fill=\"#fb923c\" fill-opacity=\"0.42\" stroke=\"#fed7aa\" stroke-width=\"2\"/>\n"
  # 右上方高速回旋的金色双头曲刃回旋剑主体
  s = s "<path d=\"M 118 46 C 156 20 202 22 234 52 C 204 48 174 52 150 76 L 136 62 Z\" fill=\"url(#gsword)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 150 76 C 176 102 184 134 168 168 C 154 140 144 114 124 94 L 136 62 Z\" fill=\"url(#gsword)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 中央镶红宝石剑柄核心
  s = s "<circle cx=\"142\" cy=\"74\" r=\"13\" fill=\"#b45309\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<polygon points=\"142,64 150,74 142,84 134,74\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 剑刃亮白反光线
  s = s "<path d=\"M 148 44 C 176 34 202 36 222 48\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 154 88 C 166 112 168 136 164 154\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  # 轨上飞舞的炽金光星
  s = s "<polygon points=\"64,40 68,48 76,52 68,56 64,64 60,56 52,52 60,48\" fill=\"#fef08a\"/>\n"
  s = s "<polygon points=\"212,126 215,134 223,137 215,140 212,148 209,140 201,137 209,134\" fill=\"#ffffff\"/>\n"
  s = s "<circle cx=\"26\" cy=\"96\" r=\"5\" fill=\"#fde047\"/>\n"
  s = s "<circle cx=\"230\" cy=\"96\" r=\"5\" fill=\"#fde047\"/>\n"
  emit_file("sword_boomerang", s)
}

# 22. tactician 战术大师：透视羊皮战棋棋盘 + 白银骑士棋子 + 发光天蓝指挥箭弧
function draw_tactician(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#0c1a24\"/><stop offset=\"55%\" stop-color=\"#172d3a\"/><stop offset=\"100%\" stop-color=\"#0b131a\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"board\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fef3c7\"/><stop offset=\"100%\" stop-color=\"#d97706\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"knight\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"50%\" stop-color=\"#cbd5e1\"/><stop offset=\"100%\" stop-color=\"#475569\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 斜透视羊皮战棋棋盘底板
  s = s "<polygon points=\"42,96 214,96 246,178 10,178\" fill=\"url(#board)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 棋盘交错深色方格（透视网格）
  s = s "<polygon points=\"42,96 85,96 72,122 31,122\" fill=\"#78350f\" fill-opacity=\"0.55\"/>\n"
  s = s "<polygon points=\"128,96 171,96 184,122 128,122\" fill=\"#78350f\" fill-opacity=\"0.55\"/>\n"
  s = s "<polygon points=\"72,122 128,122 128,150 62,150\" fill=\"#78350f\" fill-opacity=\"0.55\"/>\n"
  s = s "<polygon points=\"184,122 225,122 236,150 194,150\" fill=\"#78350f\" fill-opacity=\"0.55\"/>\n"
  s = s "<polygon points=\"20,150 62,150 52,178 10,178\" fill=\"#78350f\" fill-opacity=\"0.55\"/>\n"
  s = s "<polygon points=\"128,150 194,150 202,178 128,178\" fill=\"#78350f\" fill-opacity=\"0.55\"/>\n"
  s = s "<line x1=\"31\" y1=\"122\" x2=\"225\" y2=\"122\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<line x1=\"20\" y1=\"150\" x2=\"236\" y2=\"150\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<line x1=\"128\" y1=\"96\" x2=\"128\" y2=\"178\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 发光天蓝战略规划指挥箭线（抛物虚线 + 大箭头 + 红色 X 目标点）
  s = s "<path d=\"M 98 118 Q 146 28 200 132\" fill=\"none\" stroke=\"#38bdf8\" stroke-width=\"4.5\" stroke-dasharray=\"10 6\" stroke-linecap=\"round\"/>\n"
  s = s "<polygon points=\"188,124 206,144 210,118\" fill=\"#7dd3fc\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 196 154 L 218 168 M 218 154 L 196 168\" stroke=\"#ef4444\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n"
  # 中央偏左的白银骑士战棋棋子（马头雕像）
  s = s "<ellipse cx=\"88\" cy=\"144\" rx=\"28\" ry=\"10\" fill=\"#64748b\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<path d=\"M 68 140 L 76 100 C 66 86 66 56 80 34 L 94 18 L 100 32 C 118 36 128 52 132 70 L 116 80 L 106 72 C 102 86 106 104 114 140 Z\" fill=\"url(#knight)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 80 42 C 74 62 76 82 86 98\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<circle cx=\"106\" cy=\"48\" r=\"3.5\" fill=\"#0ea5e9\"/>\n"
  # 右上角敌方黑色小兵剪影棋子
  s = s "<circle cx=\"206\" cy=\"68\" r=\"10\" fill=\"#1e293b\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<path d=\"M 194 106 L 200 78 L 212 78 L 218 106 Z\" fill=\"#1e293b\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  emit_file("tactician", s)
}

# 23. taunt 挑衅：嚣张勾手指的铁甲护手 + 猩红波浪嘲讽声波与感叹怒火
function draw_taunt(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#26090c\"/><stop offset=\"55%\" stop-color=\"#451015\"/><stop offset=\"100%\" stop-color=\"#1a080d\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"gauntlet\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#f1f5f9\"/><stop offset=\"50%\" stop-color=\"#94a3b8\"/><stop offset=\"100%\" stop-color=\"#334155\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"goldc\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fde047\"/><stop offset=\"100%\" stop-color=\"#b45309\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 三层向外扩散的嚣张猩红嘲讽声波弧
  s = s "<path d=\"M 148 30 C 174 44 176 76 154 96\" fill=\"none\" stroke=\"#f87171\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 168 18 C 204 38 206 86 176 112\" fill=\"none\" stroke=\"#ef4444\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 188 12 C 232 38 234 96 196 128\" fill=\"none\" stroke=\"#fde047\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  # 铁甲护腕与掌部
  s = s "<polygon points=\"32,192 52,134 118,144 102,192\" fill=\"url(#goldc)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 52 138 L 62 94 C 66 80 86 76 108 82 L 136 96 C 146 104 146 126 132 140 L 116 148 Z\" fill=\"url(#gauntlet)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 嚣张勾起做“放马过来”手势的铁甲食指
  s = s "<path d=\"M 74 86 C 72 52 84 26 110 26 C 128 26 138 38 134 52 C 122 50 116 42 108 44 C 98 46 96 62 98 84 Z\" fill=\"url(#gauntlet)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 勾指动态摆动虚弧线
  s = s "<path d=\"M 116 16 C 134 12 146 22 144 36\" fill=\"none\" stroke=\"#fef08a\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 收拢蜷曲的三根手指与扣住的大拇指
  s = s "<rect x=\"98\" y=\"76\" width=\"24\" height=\"18\" rx=\"6\" fill=\"#cbd5e1\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<rect x=\"112\" y=\"92\" width=\"24\" height=\"18\" rx=\"6\" fill=\"#94a3b8\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<rect x=\"116\" y=\"110\" width=\"22\" height=\"16\" rx=\"6\" fill=\"#64748b\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<path d=\"M 62 114 C 76 100 98 102 106 116 C 98 128 76 132 62 124 Z\" fill=\"#e2e8f0\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 右上角爆炸感怒气十字/感叹号符号（纯几何图元）
  s = s "<polygon points=\"214,132 228,132 224,160 218,160\" fill=\"#fde047\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"221\" cy=\"172\" r=\"6\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<path d=\"M 34 44 L 46 56 M 46 44 L 34 56\" stroke=\"#f87171\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  emit_file("taunt", s)
}

# 24. tear_asunder 扯碎：左右两只钢爪铁手猛力将暗蓝铁甲从正中撕裂为两半 + 炽红裂光
function draw_tear_asunder(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#1b080d\"/><stop offset=\"50%\" stop-color=\"#360d14\"/><stop offset=\"100%\" stop-color=\"#100712\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"rift\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"50%\" stop-color=\"#fde047\"/><stop offset=\"100%\" stop-color=\"#ef4444\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"plate\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#60a5fa\"/><stop offset=\"55%\" stop-color=\"#1e3a8a\"/><stop offset=\"100%\" stop-color=\"#0f172a\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"claw\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#f87171\"/><stop offset=\"50%\" stop-color=\"#b91c1c\"/><stop offset=\"100%\" stop-color=\"#450a0a\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 正中迸射而出的炽烈锯齿撕裂光柱
  s = s "<polygon points=\"122,4 134,4 152,188 104,188\" fill=\"url(#rift)\" fill-opacity=\"0.85\"/>\n"
  # 被扯碎成左右两半的暗蓝钢甲（锯齿状撕裂豁口）
  s = s "<polygon points=\"32,36 116,32 104,64 118,86 98,118 112,144 96,168 38,162\" fill=\"url(#plate)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"224,36 140,32 152,64 138,86 158,118 144,144 160,168 218,162\" fill=\"url(#plate)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 豁口边缘灼红撕裂光边
  s = s "<polyline points=\"116,32 104,64 118,86 98,118 112,144 96,168\" fill=\"none\" stroke=\"#fef08a\" stroke-width=\"3.5\"/>\n"
  s = s "<polyline points=\"140,32 152,64 138,86 158,118 144,144 160,168\" fill=\"none\" stroke=\"#fef08a\" stroke-width=\"3.5\"/>\n"
  # 左侧狠抓并向左拉扯的赤红钢爪手
  s = s "<path d=\"M 4 86 L 56 76 L 90 66 L 78 88 L 96 98 L 76 110 L 92 126 L 56 124 L 4 128 Z\" fill=\"url(#claw)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 右侧狠抓并向右拉扯的赤红钢爪手
  s = s "<path d=\"M 252 86 L 200 76 L 166 66 L 178 88 L 160 98 L 180 110 L 164 126 L 200 124 L 252 128 Z\" fill=\"url(#claw)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 四散崩飞的蓝色碎甲片与白色火花
  s = s "<polygon points=\"122,42 134,36 132,52\" fill=\"#60a5fa\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"120,104 136,96 130,114\" fill=\"#93c5fd\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"124,154 138,148 134,164\" fill=\"#3b82f6\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<line x1=\"10\" y1=\"56\" x2=\"44\" y2=\"56\" stroke=\"#fde047\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"212\" y1=\"56\" x2=\"246\" y2=\"56\" stroke=\"#fde047\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  emit_file("tear_asunder", s)
}

# 25. the_hunt 狩猎：血月深林夜色 + 拉满弦搭毒箭猎弓 + 瞄准发光红眼猎物准星
function draw_the_hunt(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#1a0910\"/><stop offset=\"55%\" stop-color=\"#0c2219\"/><stop offset=\"100%\" stop-color=\"#05110d\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"moon\" cx=\"74%\" cy=\"28%\" r=\"26%\"><stop offset=\"0%\" stop-color=\"#fecaca\"/><stop offset=\"60%\" stop-color=\"#dc2626\"/><stop offset=\"100%\" stop-color=\"#991b1b\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"bow\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#d97706\"/><stop offset=\"100%\" stop-color=\"#451a03\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 血月高悬
  s = s "<circle cx=\"188\" cy=\"52\" r=\"46\" fill=\"url(#moon)\"/>\n"
  s = s "<circle cx=\"188\" cy=\"52\" r=\"26\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 深暗森林灌木与树干剪影
  s = s "<rect x=\"148\" y=\"10\" width=\"14\" height=\"182\" fill=\"#06140e\"/>\n"
  s = s "<rect x=\"226\" y=\"16\" width=\"18\" height=\"176\" fill=\"#06140e\"/>\n"
  s = s "<path d=\"M 0 164 Q 68 142 138 164 Q 196 144 256 164 L 256 192 L 0 192 Z\" fill=\"#05120c\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 右侧草丛中惊慌暴露发光双眼的猎物剪影 + 绿色猎人锁定准星
  s = s "<path d=\"M 176 154 C 176 124 192 108 206 108 C 220 108 232 124 232 154 Z\" fill=\"#0b0f18\" stroke=\"#14532d\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"188,128 198,126 196,133\" fill=\"#fde047\"/>\n"
  s = s "<polygon points=\"208,126 218,128 210,133\" fill=\"#fde047\"/>\n"
  s = s "<circle cx=\"202\" cy=\"128\" r=\"24\" fill=\"none\" stroke=\"#4ade80\" stroke-width=\"3\"/>\n"
  s = s "<line x1=\"202\" y1=\"96\" x2=\"202\" y2=\"160\" stroke=\"#4ade80\" stroke-width=\"2\"/>\n"
  s = s "<line x1=\"170\" y1=\"128\" x2=\"234\" y2=\"128\" stroke=\"#4ade80\" stroke-width=\"2\"/>\n"
  # 左侧拉满弦的猎人长弓
  s = s "<path d=\"M 52 24 C 106 46 112 138 56 172\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"13\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 52 24 C 106 46 112 138 56 172\" fill=\"none\" stroke=\"url(#bow)\" stroke-width=\"7\" stroke-linecap=\"round\"/>\n"
  # 紧绷拉成 V 字的发光弓弦
  s = s "<polyline points=\"52,24 24,104 56,172\" fill=\"none\" stroke=\"#e2e8f0\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n"
  # 搭在弦上的荧光翠绿毒箭（直指右侧猎物）
  s = s "<line x1=\"24\" y1=\"104\" x2=\"152\" y2=\"122\" stroke=\"#a3e635\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n"
  s = s "<polygon points=\"144,112 170,125 142,131 148,122\" fill=\"#4ade80\" stroke=\"#0b0f18\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"22,96 40,98 34,105 18,104\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"18,104 34,105 38,114 20,112\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 瞄准激光虚线
  s = s "<line x1=\"170\" y1=\"125\" x2=\"198\" y2=\"128\" stroke=\"#bbf7d0\" stroke-width=\"2\" stroke-dasharray=\"5 4\"/>\n"
  emit_file("the_hunt", s)
}

# 26. thrash 痛殴：缠绕铁箍的粗暴狼牙重棒呈 X 字连续疯狂挥砸 + 橙红冲击星芒
function draw_thrash(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#240c08\"/><stop offset=\"55%\" stop-color=\"#40150d\"/><stop offset=\"100%\" stop-color=\"#1a090a\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"club\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#b45309\"/><stop offset=\"55%\" stop-color=\"#78350f\"/><stop offset=\"100%\" stop-color=\"#451a03\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"swing\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fde047\"/><stop offset=\"55%\" stop-color=\"#f97316\"/><stop offset=\"100%\" stop-color=\"#dc2626\" stop-opacity=\"0.2\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # X 字形狂暴双轨挥砸橙红拖尾弧
  s = s "<path d=\"M 22 36 C 84 48 152 88 228 158 C 166 138 102 106 32 76 Z\" fill=\"url(#swing)\" fill-opacity=\"0.65\"/>\n"
  s = s "<path d=\"M 234 36 C 172 48 104 88 28 158 C 90 138 154 106 224 76 Z\" fill=\"url(#swing)\" fill-opacity=\"0.65\"/>\n"
  # 中央爆裂的尖锐白黄重击星芒
  s = s "<polygon points=\"128,46 142,82 182,66 154,98 188,124 146,118 144,158 122,124 84,146 102,108 66,94 108,86\" fill=\"#fef08a\" stroke=\"#ea580c\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  # 第一挥残影狼牙棒（左上到右下）
  s = s "<polygon points=\"42,26 78,42 194,148 178,164 60,64\" fill=\"#78350f\" fill-opacity=\"0.55\" stroke=\"#f97316\" stroke-width=\"2.5\"/>\n"
  # 主体高光实绘狼牙重棒（右上重砸向左下）
  s = s "<polygon points=\"196,24 226,52 96,158 76,138\" fill=\"url(#club)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 狼牙棒尾柄与绑带
  s = s "<polygon points=\"42,164 80,136 96,156 56,180\" fill=\"#451a03\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 铁箍与锐利钢钉刺
  s = s "<polygon points=\"152,60 176,84 166,94 142,70\" fill=\"#94a3b8\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<polygon points=\"182,34 210,60 200,70 172,44\" fill=\"#cbd5e1\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<polygon points=\"172,38 164,18 184,28\" fill=\"#f8fafc\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<polygon points=\"212,56 234,54 220,72\" fill=\"#f8fafc\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<polygon points=\"146,66 136,48 156,56\" fill=\"#f8fafc\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<polygon points=\"174,88 196,88 182,104\" fill=\"#f8fafc\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 飞溅的断牙/碎木屑与火星
  s = s "<polygon points=\"38,108 50,100 54,116\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"216,120 230,114 226,130\" fill=\"#fef08a\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"128\" cy=\"102\" r=\"9\" fill=\"#ffffff\"/>\n"
  emit_file("thrash", s)
}

# 27. thunderclap 闪电霹雳：撕裂墨蓝雷云直劈而下的粗壮蓝白分叉巨雷 + 高压电弧环
function draw_thunderclap(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#070d1f\"/><stop offset=\"55%\" stop-color=\"#102145\"/><stop offset=\"100%\" stop-color=\"#0a1020\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"flash\" cx=\"50%\" cy=\"55%\" r=\"55%\"><stop offset=\"0%\" stop-color=\"#bae6fd\" stop-opacity=\"0.75\"/><stop offset=\"50%\" stop-color=\"#38bdf8\" stop-opacity=\"0.3\"/><stop offset=\"100%\" stop-color=\"#070d1f\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"bolt\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"55%\" stop-color=\"#7dd3fc\"/><stop offset=\"100%\" stop-color=\"#fef08a\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#flash)\"/>\n"
  # 顶部翻滚厚重的雷暴乌云
  s = s "<path d=\"M -8 46 C 8 24 38 18 62 30 C 84 8 134 6 164 26 C 194 12 238 18 264 42 L 264 0 L -8 0 Z\" fill=\"#1e293b\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<path d=\"M 12 48 C 46 38 78 52 114 42 C 150 52 194 40 246 48\" fill=\"none\" stroke=\"#38bdf8\" stroke-width=\"3\" stroke-opacity=\"0.7\"/>\n"
  # 底部焦黑岩地与高压落雷电弧环
  s = s "<polygon points=\"0,162 256,162 256,192 0,192\" fill=\"#1e293b\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<ellipse cx=\"124\" cy=\"168\" rx=\"74\" ry=\"16\" fill=\"none\" stroke=\"#38bdf8\" stroke-width=\"4\"/>\n"
  s = s "<ellipse cx=\"124\" cy=\"168\" rx=\"42\" ry=\"9\" fill=\"#bae6fd\" fill-opacity=\"0.75\" stroke=\"#ffffff\" stroke-width=\"2.5\"/>\n"
  # 粗壮主雷电（从乌云裂口直劈地面）
  s = s "<polygon points=\"116,18 156,18 128,74 166,74 114,170 124,104 86,104\" fill=\"url(#bolt)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 主雷内部亮白电核
  s = s "<polyline points=\"134,24 114,84 146,84 118,162\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"4\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n"
  # 左右分叉高压次级电弧
  s = s "<polyline points=\"104,88 64,98 72,116 32,136\" fill=\"none\" stroke=\"#7dd3fc\" stroke-width=\"4\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n"
  s = s "<polyline points=\"150,82 192,94 184,114 226,132\" fill=\"none\" stroke=\"#7dd3fc\" stroke-width=\"4\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n"
  s = s "<polyline points=\"130,136 168,144 190,158\" fill=\"none\" stroke=\"#fef08a\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<polyline points=\"118,136 78,146 58,160\" fill=\"none\" stroke=\"#fef08a\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 落雷点炸开的电火花星点
  s = s "<circle cx=\"74\" cy=\"68\" r=\"3.5\" fill=\"#e0f2fe\"/>\n"
  s = s "<circle cx=\"184\" cy=\"62\" r=\"4\" fill=\"#fef08a\"/>\n"
  s = s "<circle cx=\"46\" cy=\"150\" r=\"3.5\" fill=\"#7dd3fc\"/>\n"
  s = s "<circle cx=\"208\" cy=\"150\" r=\"3.5\" fill=\"#ffffff\"/>\n"
  emit_file("thunderclap", s)
}

# 28. tools_of_the_trade 必备工具：摊开的暖褐皮质工匠卷囊，小刀、钩锁、毒药瓶、扳手一应俱全
function draw_tools_of_the_trade(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#14191f\"/><stop offset=\"55%\" stop-color=\"#1f2833\"/><stop offset=\"100%\" stop-color=\"#0f1318\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"leather\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#b45309\"/><stop offset=\"55%\" stop-color=\"#78350f\"/><stop offset=\"100%\" stop-color=\"#451a03\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"pocket\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#92400e\"/><stop offset=\"100%\" stop-color=\"#451a03\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"metal\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#f8fafc\"/><stop offset=\"100%\" stop-color=\"#64748b\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 横向摊开的皮革工具卷囊主垫 + 左侧卷起边筒
  s = s "<rect x=\"22\" y=\"52\" width=\"214\" height=\"118\" rx=\"10\" fill=\"url(#leather)\" stroke=\"#0b0f18\" stroke-width=\"4\"/>\n"
  s = s "<rect x=\"10\" y=\"48\" width=\"22\" height=\"126\" rx=\"10\" fill=\"#92400e\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 缝线装饰
  s = s "<line x1=\"36\" y1=\"60\" x2=\"226\" y2=\"60\" stroke=\"#fde68a\" stroke-width=\"2\" stroke-dasharray=\"6 5\"/>\n"
  # 工具 1（最左）：短匕首
  s = s "<polygon points=\"58,18 68,48 64,96 52,96 48,48\" fill=\"url(#metal)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<rect x=\"44\" y=\"92\" width=\"28\" height=\"8\" rx=\"2\" fill=\"#facc15\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 工具 2（中左）：三爪铁钩锁
  s = s "<line x1=\"104\" y1=\"34\" x2=\"104\" y2=\"106\" stroke=\"#cbd5e1\" stroke-width=\"6\" stroke-linecap=\"round\"/>\n"
  s = s "<path d=\"M 86 48 C 84 26 104 20 104 38 C 104 20 124 26 122 48\" fill=\"none\" stroke=\"#e2e8f0\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n"
  s = s "<polygon points=\"104,16 112,34 96,34\" fill=\"#f8fafc\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 工具 3（中右）：发光翡翠药水瓶
  s = s "<rect x=\"144\" y=\"42\" width=\"16\" height=\"14\" rx=\"3\" fill=\"#d97706\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"152\" cy=\"80\" r=\"20\" fill=\"#10b981\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<path d=\"M 140 76 A 12 12 0 0 1 154 66\" fill=\"none\" stroke=\"#d1fae5\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n"
  # 工具 4（最右）：机械开口铁扳手
  s = s "<path d=\"M 196 104 L 196 48 C 184 44 182 26 194 20 L 198 34 L 208 34 L 212 20 C 224 26 222 44 210 48 L 210 104 Z\" fill=\"url(#metal)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  # 前层横向皮革插袋（覆盖工具下半截 + 分格缝线）
  s = s "<rect x=\"30\" y=\"98\" width=\"206\" height=\"72\" rx=\"6\" fill=\"url(#pocket)\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<line x1=\"80\" y1=\"98\" x2=\"80\" y2=\"170\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<line x1=\"128\" y1=\"98\" x2=\"128\" y2=\"170\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<line x1=\"176\" y1=\"98\" x2=\"176\" y2=\"170\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 皮带横束与亮金铜扣
  s = s "<rect x=\"28\" y=\"126\" width=\"210\" height=\"16\" fill=\"#451a03\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<rect x=\"114\" y=\"122\" width=\"28\" height=\"24\" rx=\"4\" fill=\"#facc15\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<rect x=\"122\" y=\"128\" width=\"12\" height=\"12\" rx=\"2\" fill=\"#451a03\"/>\n"
  emit_file("tools_of_the_trade", s)
}

# 29. tracking 跟踪：黄铜放大镜红光聚焦地面三枚发光兽爪脚印轨迹
function draw_tracking(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#0b1a14\"/><stop offset=\"55%\" stop-color=\"#1a2b1c\"/><stop offset=\"100%\" stop-color=\"#12100d\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"lens\" cx=\"45%\" cy=\"45%\" r=\"55%\"><stop offset=\"0%\" stop-color=\"#fecaca\" stop-opacity=\"0.85\"/><stop offset=\"55%\" stop-color=\"#ef4444\" stop-opacity=\"0.42\"/><stop offset=\"100%\" stop-color=\"#7f1d1d\" stop-opacity=\"0.7\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"brass\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fef08a\"/><stop offset=\"50%\" stop-color=\"#d97706\"/><stop offset=\"100%\" stop-color=\"#78350f\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 泥土小径与追踪连接虚线
  s = s "<path d=\"M 22 178 Q 112 114 236 30\" fill=\"none\" stroke=\"#f87171\" stroke-width=\"3\" stroke-dasharray=\"8 8\" stroke-linecap=\"round\"/>\n"
  # 左下第一枚发光兽爪脚印（小）
  s = s "<ellipse cx=\"48\" cy=\"156\" rx=\"13\" ry=\"10\" transform=\"rotate(-28 48 156)\" fill=\"#f59e0b\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"36\" cy=\"138\" r=\"4.5\" fill=\"#fbbf24\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"48\" cy=\"132\" r=\"4.5\" fill=\"#fbbf24\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"60\" cy=\"136\" r=\"4.5\" fill=\"#fbbf24\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 右上第三枚远方发光兽爪脚印
  s = s "<ellipse cx=\"210\" cy=\"46\" rx=\"11\" ry=\"8\" transform=\"rotate(-28 210 46)\" fill=\"#f59e0b\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"200\" cy=\"30\" r=\"3.8\" fill=\"#fbbf24\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"211\" cy=\"26\" r=\"3.8\" fill=\"#fbbf24\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"222\" cy=\"30\" r=\"3.8\" fill=\"#fbbf24\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 放大镜红光镜片底面（居中偏左上聚焦中间大兽爪印）
  s = s "<circle cx=\"124\" cy=\"92\" r=\"56\" fill=\"url(#lens)\" stroke=\"#0b0f18\" stroke-width=\"4\"/>\n"
  # 镜片内放大高亮的猩红发光大兽爪印
  s = s "<path d=\"M 106 106 C 106 90 138 84 142 100 C 146 116 112 122 106 106 Z\" fill=\"#fef08a\" stroke=\"#dc2626\" stroke-width=\"3\"/>\n"
  s = s "<ellipse cx=\"96\" cy=\"82\" rx=\"7\" ry=\"10\" transform=\"rotate(-24 96 82)\" fill=\"#fde047\" stroke=\"#dc2626\" stroke-width=\"2.5\"/>\n"
  s = s "<ellipse cx=\"116\" cy=\"70\" rx=\"7\" ry=\"11\" transform=\"rotate(-10 116 70)\" fill=\"#fde047\" stroke=\"#dc2626\" stroke-width=\"2.5\"/>\n"
  s = s "<ellipse cx=\"138\" cy=\"74\" rx=\"7\" ry=\"10\" transform=\"rotate(12 138 74)\" fill=\"#fde047\" stroke=\"#dc2626\" stroke-width=\"2.5\"/>\n"
  s = s "<ellipse cx=\"152\" cy=\"90\" rx=\"6\" ry=\"9\" transform=\"rotate(28 152 90)\" fill=\"#fde047\" stroke=\"#dc2626\" stroke-width=\"2.5\"/>\n"
  # 镜内瞄准红十字准星与玻璃弧光
  s = s "<line x1=\"74\" y1=\"92\" x2=\"174\" y2=\"92\" stroke=\"#ffffff\" stroke-width=\"1.8\" stroke-opacity=\"0.7\"/>\n"
  s = s "<line x1=\"124\" y1=\"42\" x2=\"124\" y2=\"142\" stroke=\"#ffffff\" stroke-width=\"1.8\" stroke-opacity=\"0.7\"/>\n"
  s = s "<path d=\"M 86 64 A 46 46 0 0 1 132 46\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"4\" stroke-linecap=\"round\" stroke-opacity=\"0.8\"/>\n"
  # 放大镜厚重黄铜外框与斜向右下的木柄
  s = s "<circle cx=\"124\" cy=\"92\" r=\"56\" fill=\"none\" stroke=\"url(#brass)\" stroke-width=\"9\"/>\n"
  s = s "<circle cx=\"124\" cy=\"92\" r=\"60\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<polygon points=\"164,132 178,122 232,172 216,186\" fill=\"#78350f\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"160,130 176,118 188,130 172,142\" fill=\"url(#brass)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  emit_file("tracking", s)
}

# 30. tremble 战栗：惊恐剧烈左右抖动的灰白骷髅头颅 + 双侧震颤虚影与波纹线 + 寒雾
function draw_tremble(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#0b1120\"/><stop offset=\"55%\" stop-color=\"#172038\"/><stop offset=\"100%\" stop-color=\"#080d1a\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"chill\" cx=\"50%\" cy=\"54%\" r=\"52%\"><stop offset=\"0%\" stop-color=\"#60a5fa\" stop-opacity=\"0.42\"/><stop offset=\"100%\" stop-color=\"#080d1a\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"skull\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#f1f5f9\"/><stop offset=\"55%\" stop-color=\"#94a3b8\"/><stop offset=\"100%\" stop-color=\"#475569\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#chill)\"/>\n"
  # 左偏移剧烈抖动残影
  s = s "<path d=\"M 62 76 C 62 40 88 26 112 26 C 136 26 160 40 160 76 C 160 100 148 112 142 124 L 142 152 L 82 152 L 82 124 C 76 112 62 100 62 76 Z\" fill=\"#60a5fa\" fill-opacity=\"0.22\" stroke=\"#93c5fd\" stroke-width=\"2\"/>\n"
  # 右偏移剧烈抖动残影
  s = s "<path d=\"M 96 76 C 96 40 120 26 144 26 C 168 26 194 40 194 76 C 194 100 180 112 174 124 L 174 152 L 114 152 L 114 124 C 108 112 96 100 96 76 Z\" fill=\"#60a5fa\" fill-opacity=\"0.22\" stroke=\"#93c5fd\" stroke-width=\"2\"/>\n"
  # 两侧锯齿战栗抖动波纹线（共 6 道）
  s = s "<polyline points=\"24,42 36,54 22,68 36,82 24,96\" fill=\"none\" stroke=\"#7dd3fc\" stroke-width=\"3.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n"
  s = s "<polyline points=\"44,48 54,60 42,74 54,88\" fill=\"none\" stroke=\"#bae6fd\" stroke-width=\"3\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n"
  s = s "<polyline points=\"232,42 220,54 234,68 220,82 232,96\" fill=\"none\" stroke=\"#7dd3fc\" stroke-width=\"3.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n"
  s = s "<polyline points=\"212,48 202,60 214,74 202,88\" fill=\"none\" stroke=\"#bae6fd\" stroke-width=\"3\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n"
  # 中央惊恐哆嗦的骷髅头主体
  s = s "<path d=\"M 78 78 C 78 40 102 24 128 24 C 154 24 178 40 178 78 C 178 102 164 114 158 124 L 154 142 L 102 142 L 98 124 C 92 114 78 102 78 78 Z\" fill=\"url(#skull)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 吓得收缩瞪大的惊恐眼眶与微小抖动瞳点
  s = s "<circle cx=\"106\" cy=\"82\" r=\"16\" fill=\"#0b0f18\" stroke=\"#38bdf8\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"150\" cy=\"82\" r=\"16\" fill=\"#0b0f18\" stroke=\"#38bdf8\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"106\" cy=\"82\" r=\"4\" fill=\"#e0f2fe\"/>\n"
  s = s "<circle cx=\"150\" cy=\"82\" r=\"4\" fill=\"#e0f2fe\"/>\n"
  # 倒三角鼻腔
  s = s "<polygon points=\"128,96 121,112 135,112\" fill=\"#0b0f18\"/>\n"
  # 咔哒打颤错开的下颌骨与牙齿
  s = s "<path d=\"M 98 152 L 158 152 L 152 174 L 104 174 Z\" fill=\"#cbd5e1\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<line x1=\"112\" y1=\"132\" x2=\"112\" y2=\"164\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<line x1=\"128\" y1=\"132\" x2=\"128\" y2=\"164\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<line x1=\"144\" y1=\"132\" x2=\"144\" y2=\"164\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 额头冷汗水滴与底部上升寒雾
  s = s "<path d=\"M 154 38 C 160 48 160 56 154 56 C 148 56 148 48 154 38 Z\" fill=\"#38bdf8\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<path d=\"M 14 186 Q 74 166 128 182 Q 186 164 242 186\" fill=\"none\" stroke=\"#60a5fa\" stroke-width=\"3\" stroke-opacity=\"0.65\"/>\n"
  emit_file("tremble", s)
}

# 31. true_grit 坚毅：烈火炙烤中屹立不倒的红铜铁砧与重型鸢盾 + 背后金白信念光柱
function draw_true_grit(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"1\" x2=\"0\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#3b0d08\"/><stop offset=\"55%\" stop-color=\"#1f0c12\"/><stop offset=\"100%\" stop-color=\"#0f1221\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"pillar\" x1=\"0\" y1=\"1\" x2=\"0\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#fde047\" stop-opacity=\"0.85\"/><stop offset=\"65%\" stop-color=\"#fef9c3\" stop-opacity=\"0.4\"/><stop offset=\"100%\" stop-color=\"#ffffff\" stop-opacity=\"0.1\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"bronze\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fed7aa\"/><stop offset=\"45%\" stop-color=\"#d97706\"/><stop offset=\"100%\" stop-color=\"#7c2d12\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 背后冲天而起的金白坚定信念圣光柱
  s = s "<polygon points=\"86,192 104,0 152,0 170,192\" fill=\"url(#pillar)\"/>\n"
  # 两侧熊熊舔舐却无法融化的烈火火舌
  s = s "<path d=\"M 8 192 C 4 134 32 104 42 74 C 52 104 72 118 76 192 Z\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<path d=\"M 22 192 C 20 152 38 134 44 110 C 52 136 62 152 60 192 Z\" fill=\"#fbbf24\"/>\n"
  s = s "<path d=\"M 248 192 C 252 134 224 104 214 74 C 204 104 184 118 180 192 Z\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<path d=\"M 234 192 C 236 152 218 134 212 110 C 204 136 194 152 196 192 Z\" fill=\"#fbbf24\"/>\n"
  # 中央巍然屹立的重型红铜铁鸢盾（历经烈焰锤炼）
  s = s "<path d=\"M 72 34 L 184 34 L 178 112 C 174 146 152 168 128 180 C 104 168 82 146 78 112 Z\" fill=\"url(#bronze)\" stroke=\"#0b0f18\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n"
  # 盾面内框与坚定十字铁脊
  s = s "<path d=\"M 86 48 L 170 48 L 166 108 C 162 134 146 154 128 164 C 110 154 94 134 90 108 Z\" fill=\"#9a3412\" stroke=\"#fef08a\" stroke-width=\"3\"/>\n"
  s = s "<rect x=\"121\" y=\"48\" width=\"14\" height=\"114\" fill=\"#e2e8f0\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<rect x=\"90\" y=\"84\" width=\"76\" height=\"14\" fill=\"#e2e8f0\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 盾面一道炽红灼烧战痕（象征承受痛苦依然屹立）
  s = s "<polyline points=\"94,64 126,102 162,130\" fill=\"none\" stroke=\"#fef08a\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n"
  s = s "<polyline points=\"94,64 126,102 162,130\" fill=\"none\" stroke=\"#dc2626\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  # 盾顶闪烁的金星与漫天飞舞余烬
  s = s "<polygon points=\"128,12 133,24 146,28 133,32 128,44 123,32 110,28 123,24\" fill=\"#ffffff\"/>\n"
  s = s "<circle cx=\"56\" cy=\"54\" r=\"4\" fill=\"#fde047\"/>\n"
  s = s "<circle cx=\"200\" cy=\"48\" r=\"4\" fill=\"#fde047\"/>\n"
  s = s "<circle cx=\"66\" cy=\"144\" r=\"3.5\" fill=\"#fed7aa\"/>\n"
  s = s "<circle cx=\"192\" cy=\"148\" r=\"3.5\" fill=\"#fed7aa\"/>\n"
  emit_file("true_grit", s)
}

# 32. twin_strike 双重打击：一左一右并行斜劈的两道红金双刃平行斩光 + 交错火花
function draw_twin_strike(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#1f060a\"/><stop offset=\"55%\" stop-color=\"#3b0d12\"/><stop offset=\"100%\" stop-color=\"#12060b\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"slashA\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#dc2626\"/><stop offset=\"50%\" stop-color=\"#fbbf24\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"slashB\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#b91c1c\"/><stop offset=\"50%\" stop-color=\"#f97316\"/><stop offset=\"100%\" stop-color=\"#fef08a\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 背景暗红动态斜纹速度底光
  s = s "<polygon points=\"0,136 168,0 202,0 0,164\" fill=\"#ef4444\" fill-opacity=\"0.2\"/>\n"
  s = s "<polygon points=\"54,192 256,28 256,62 94,192\" fill=\"#f97316\" fill-opacity=\"0.2\"/>\n"
  # 第一道左上并行红金大弯弧重斩光
  s = s "<path d=\"M 16 144 C 52 84 106 42 184 14 C 138 58 92 98 52 158 C 36 154 24 150 16 144 Z\" fill=\"url(#slashA)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 28 140 C 66 86 112 50 172 22\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  # 第二道右下并行红金大弯弧重斩光（双刃同向并行劈斩）
  s = s "<path d=\"M 72 178 C 108 118 162 76 240 48 C 194 92 148 132 108 190 C 92 186 80 184 72 178 Z\" fill=\"url(#slashB)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 84 174 C 122 120 168 84 228 56\" fill=\"none\" stroke=\"#fef9c3\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  # 两道剑气前端拖出的双红刃锋尖
  s = s "<polygon points=\"168,14 202,6 178,34\" fill=\"#ffffff\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<polygon points=\"224,48 252,40 232,68\" fill=\"#fef08a\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 双斩之间剧烈迸发的金白冲击星芒与火星
  s = s "<polygon points=\"116,74 122,88 138,92 122,96 116,110 110,96 94,92 110,88\" fill=\"#ffffff\" stroke=\"#f97316\" stroke-width=\"1.5\"/>\n"
  s = s "<polygon points=\"152,116 156,126 168,129 156,132 152,142 148,132 136,129 148,126\" fill=\"#fef08a\"/>\n"
  s = s "<circle cx=\"66\" cy=\"58\" r=\"4.5\" fill=\"#fde047\"/>\n"
  s = s "<circle cx=\"196\" cy=\"124\" r=\"4\" fill=\"#fb923c\"/>\n"
  s = s "<circle cx=\"40\" cy=\"174\" r=\"3.5\" fill=\"#f87171\"/>\n"
  s = s "<circle cx=\"216\" cy=\"26\" r=\"3.5\" fill=\"#ffffff\"/>\n"
  emit_file("twin_strike", s)
}

# 33. unmovable 坚定不移：双铁锚深深楔入岩床的城塞巨盾，劈开左右汹涌冲击狂浪
function draw_unmovable(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#0b1624\"/><stop offset=\"55%\" stop-color=\"#172a3a\"/><stop offset=\"100%\" stop-color=\"#0d141c\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"fort\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#e2e8f0\"/><stop offset=\"50%\" stop-color=\"#64748b\"/><stop offset=\"100%\" stop-color=\"#1e293b\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"wave\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#38bdf8\"/><stop offset=\"100%\" stop-color=\"#e0f2fe\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 底部稳固基岩层
  s = s "<polygon points=\"0,156 256,156 256,192 0,192\" fill=\"#334155\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 左右汹涌撞击并向两侧劈开弹散的蓝白狂浪
  s = s "<path d=\"M 0 114 C 24 94 54 96 74 114 C 58 76 34 52 10 46 C 48 40 76 64 88 104 L 84 156 L 0 156 Z\" fill=\"url(#wave)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 256 114 C 232 94 202 96 182 114 C 198 76 222 52 246 46 C 208 40 180 64 168 104 L 172 156 L 256 156 Z\" fill=\"url(#wave)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 深深楔入岩床的左右斜向巨铁锚桩
  s = s "<polygon points=\"66,134 94,134 78,184 52,180\" fill=\"#f59e0b\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"190,134 162,134 178,184 204,180\" fill=\"#f59e0b\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 宛如巨山城塞般的重型梯形城墙巨盾主体
  s = s "<polygon points=\"92,26 164,26 182,158 74,158\" fill=\"url(#fort)\" stroke=\"#0b0f18\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n"
  # 城垛顶部与居中厚重垂直钢铁中脊
  s = s "<polygon points=\"92,26 110,26 110,16 122,16 122,26 134,26 134,16 146,16 146,26 164,26 164,42 92,42\" fill=\"#cbd5e1\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"128,44 146,154 110,154\" fill=\"#475569\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<rect x=\"122\" y=\"44\" width=\"12\" height=\"110\" fill=\"#fef08a\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 巨盾横向强化铁梁与大铆钉
  s = s "<rect x=\"84\" y=\"90\" width=\"88\" height=\"16\" fill=\"#94a3b8\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<circle cx=\"98\" cy=\"98\" r=\"4\" fill=\"#fef08a\"/>\n"
  s = s "<circle cx=\"158\" cy=\"98\" r=\"4\" fill=\"#fef08a\"/>\n"
  # 弹飞的白色浪花飞沫
  s = s "<circle cx=\"42\" cy=\"30\" r=\"5\" fill=\"#e0f2fe\"/>\n"
  s = s "<circle cx=\"214\" cy=\"30\" r=\"5\" fill=\"#e0f2fe\"/>\n"
  s = s "<circle cx=\"24\" cy=\"72\" r=\"3.5\" fill=\"#bae6fd\"/>\n"
  s = s "<circle cx=\"232\" cy=\"72\" r=\"3.5\" fill=\"#bae6fd\"/>\n"
  emit_file("unmovable", s)
}

# 34. unrelenting 无情猛攻：五道阶梯纵深连环突进的炽红巨刃锋芒连击
function draw_unrelenting(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0.5\" x2=\"1\" y2=\"0.5\"><stop offset=\"0%\" stop-color=\"#1a0508\"/><stop offset=\"55%\" stop-color=\"#3b0c10\"/><stop offset=\"100%\" stop-color=\"#451207\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"thrust1\" x1=\"0\" y1=\"0.5\" x2=\"1\" y2=\"0.5\"><stop offset=\"0%\" stop-color=\"#991b1b\" stop-opacity=\"0.2\"/><stop offset=\"100%\" stop-color=\"#f97316\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"thrustMain\" x1=\"0\" y1=\"0.5\" x2=\"1\" y2=\"0.5\"><stop offset=\"0%\" stop-color=\"#dc2626\"/><stop offset=\"55%\" stop-color=\"#fde047\"/><stop offset=\"100%\" stop-color=\"#ffffff\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 极速推进的水平冲击风线
  s = s "<line x1=\"6\" y1=\"28\" x2=\"126\" y2=\"28\" stroke=\"#f87171\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  s = s "<line x1=\"12\" y1=\"166\" x2=\"144\" y2=\"166\" stroke=\"#fb923c\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 阶梯连环 1（上后方红刃）
  s = s "<polygon points=\"18,34 116,24 148,42 116,58 18,52\" fill=\"url(#thrust1)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  # 阶梯连环 2（下后方红刃）
  s = s "<polygon points=\"14,136 124,126 158,144 124,162 14,154\" fill=\"url(#thrust1)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  # 阶梯连环 3（中上方橙金刃）
  s = s "<polygon points=\"48,54 166,42 204,64 166,84 48,76\" fill=\"#f97316\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 阶梯连环 4（中下方橙金刃）
  s = s "<polygon points=\"44,114 168,104 206,126 168,146 44,136\" fill=\"#f97316\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 阶梯连环 5（最前方主攻炽白金红巨剑锋）
  s = s "<polygon points=\"32,76 184,68 246,96 184,124 32,116 56,96\" fill=\"url(#thrustMain)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 主攻巨剑锋中脊亮白电光与穿刺音爆锥环
  s = s "<line x1=\"56\" y1=\"96\" x2=\"236\" y2=\"96\" stroke=\"#ffffff\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n"
  s = s "<ellipse cx=\"174\" cy=\"96\" rx=\"16\" ry=\"52\" fill=\"none\" stroke=\"#fef08a\" stroke-width=\"3.5\"/>\n"
  s = s "<ellipse cx=\"130\" cy=\"96\" rx=\"14\" ry=\"64\" fill=\"none\" stroke=\"#fb923c\" stroke-width=\"2.5\"/>\n"
  # 前方爆裂火花星芒
  s = s "<polygon points=\"242,78 246,90 256,96 246,102 242,114 236,102 226,96 236,90\" fill=\"#ffffff\"/>\n"
  s = s "<circle cx=\"212\" cy=\"42\" r=\"4\" fill=\"#fef08a\"/>\n"
  s = s "<circle cx=\"216\" cy=\"150\" r=\"4\" fill=\"#fef08a\"/>\n"
  emit_file("unrelenting", s)
}

# 35. untouchable 触不可及：悬浮晶莹白羽被三道旋转金环与青白以太光罩守护，三支黑刺触罩偏折滑开
function draw_untouchable(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#071828\"/><stop offset=\"55%\" stop-color=\"#102e46\"/><stop offset=\"100%\" stop-color=\"#181232\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"bubble\" cx=\"50%\" cy=\"50%\" r=\"50%\"><stop offset=\"0%\" stop-color=\"#ffffff\" stop-opacity=\"0.25\"/><stop offset=\"70%\" stop-color=\"#38bdf8\" stop-opacity=\"0.3\"/><stop offset=\"100%\" stop-color=\"#bae6fd\" stop-opacity=\"0.85\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"feather\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"65%\" stop-color=\"#bae6fd\"/><stop offset=\"100%\" stop-color=\"#38bdf8\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 三道倾斜旋转的金色守护以太光环
  s = s "<ellipse cx=\"128\" cy=\"96\" rx=\"72\" ry=\"24\" transform=\"rotate(-28 128 96)\" fill=\"none\" stroke=\"#fde047\" stroke-width=\"3\" stroke-opacity=\"0.85\"/>\n"
  s = s "<ellipse cx=\"128\" cy=\"96\" rx=\"72\" ry=\"24\" transform=\"rotate(28 128 96)\" fill=\"none\" stroke=\"#5eead4\" stroke-width=\"3\" stroke-opacity=\"0.85\"/>\n"
  # 中央半透明青白以太球形光罩
  s = s "<circle cx=\"128\" cy=\"96\" r=\"56\" fill=\"url(#bubble)\" stroke=\"#e0f2fe\" stroke-width=\"3.5\"/>\n"
  s = s "<path d=\"M 90 66 A 46 46 0 0 1 144 50\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  # 光罩内安然悬浮的晶莹纯白轻羽（象征轻灵不可触碰）
  s = s "<path d=\"M 110 132 C 102 98 118 64 148 54 C 150 86 138 118 114 134 Z\" fill=\"url(#feather)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 106 142 C 118 114 130 88 144 60\" fill=\"none\" stroke=\"#0284c7\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  # 外部三支袭来却在光罩边缘瞬间偏折滑开的暗红尖刺
  # 左侧尖刺撞罩向上偏折
  s = s "<polygon points=\"14,88 72,72 64,86 22,100\" fill=\"#450a0a\" stroke=\"#f43f5e\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 70 72 Q 82 40 106 20\" fill=\"none\" stroke=\"#7dd3fc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 右上尖刺撞罩向右下方弹飞
  s = s "<polygon points=\"242,46 184,74 192,88 244,62\" fill=\"#450a0a\" stroke=\"#f43f5e\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 186 78 Q 214 102 224 132\" fill=\"none\" stroke=\"#7dd3fc\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 下方尖刺撞罩向左下偏折
  s = s "<polygon points=\"146,184 134,154 150,152 164,182\" fill=\"#450a0a\" stroke=\"#f43f5e\" stroke-width=\"2.5\" stroke-linejoin=\"round\"/>\n"
  # 三个接触点爆开的清脆青白偏折星闪
  s = s "<polygon points=\"74,64 78,72 86,75 78,78 74,86 70,78 62,75 70,72\" fill=\"#ffffff\"/>\n"
  s = s "<polygon points=\"182,66 186,74 194,77 186,80 182,88 178,80 170,77 178,74\" fill=\"#ffffff\"/>\n"
  s = s "<polygon points=\"138,142 141,150 149,153 141,156 138,164 135,156 127,153 135,150\" fill=\"#fef08a\"/>\n"
  emit_file("untouchable", s)
}

# 36. up_my_sleeve 袖里乾坤：宽大暗紫镶金长袖口骤然滑出三柄扇形雪亮暗刃
function draw_up_my_sleeve(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#140b24\"/><stop offset=\"55%\" stop-color=\"#23123b\"/><stop offset=\"100%\" stop-color=\"#0b1420\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"sleeve\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#6d28d9\"/><stop offset=\"55%\" stop-color=\"#4c1d95\"/><stop offset=\"100%\" stop-color=\"#1e1b4b\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"dagger\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#94a3b8\"/><stop offset=\"50%\" stop-color=\"#f8fafc\"/><stop offset=\"100%\" stop-color=\"#38bdf8\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 左侧伸出的宽大暗紫镶金长袖主布料
  s = s "<path d=\"M -6 38 L 98 44 L 122 144 L -6 176 Z\" fill=\"url(#sleeve)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  # 长袖口深暗立体内腔椭圆 + 金色华丽袖口滚边
  s = s "<ellipse cx=\"106\" cy=\"94\" rx=\"26\" ry=\"52\" transform=\"rotate(-12 106 94)\" fill=\"#07040e\" stroke=\"#facc15\" stroke-width=\"6\"/>\n"
  s = s "<ellipse cx=\"106\" cy=\"94\" rx=\"30\" ry=\"56\" transform=\"rotate(-12 106 94)\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 长袖布料褶皱高光
  s = s "<path d=\"M 8 74 Q 48 68 82 72 M 6 128 Q 48 118 86 120\" fill=\"none\" stroke=\"#a855f7\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 冰蓝疾速滑出轨迹线（三道扇形）
  s = s "<line x1=\"96\" y1=\"76\" x2=\"226\" y2=\"34\" stroke=\"#38bdf8\" stroke-width=\"3\" stroke-linecap=\"round\" stroke-opacity=\"0.75\"/>\n"
  s = s "<line x1=\"104\" y1=\"96\" x2=\"244\" y2=\"96\" stroke=\"#7dd3fc\" stroke-width=\"3.5\" stroke-linecap=\"round\" stroke-opacity=\"0.8\"/>\n"
  s = s "<line x1=\"98\" y1=\"116\" x2=\"228\" y2=\"156\" stroke=\"#38bdf8\" stroke-width=\"3\" stroke-linecap=\"round\" stroke-opacity=\"0.75\"/>\n"
  # 隐秘飞刃 1（上斜滑出）
  s = s "<polygon points=\"106,72 222,34 196,62 114,88\" fill=\"url(#dagger)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<rect x=\"94\" y=\"72\" width=\"18\" height=\"14\" transform=\"rotate(-18 103 79)\" fill=\"#facc15\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 隐秘飞刃 2（正中水平滑出）
  s = s "<polygon points=\"116,86 244,96 196,112 116,106\" fill=\"url(#dagger)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<rect x=\"100\" y=\"88\" width=\"18\" height=\"16\" fill=\"#facc15\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 隐秘飞刃 3（下斜滑出）
  s = s "<polygon points=\"112,106 226,154 188,154 106,122\" fill=\"url(#dagger)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<rect x=\"94\" y=\"106\" width=\"18\" height=\"14\" transform=\"rotate(20 103 113)\" fill=\"#facc15\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 三柄刃尖亮白闪星
  s = s "<polygon points=\"224,22 228,30 236,34 228,38 224,46 220,38 212,34 220,30\" fill=\"#ffffff\"/>\n"
  s = s "<polygon points=\"242,84 246,92 254,96 246,100 242,108 238,100 230,96 238,92\" fill=\"#ffffff\"/>\n"
  s = s "<polygon points=\"226,142 230,150 238,154 230,158 226,166 222,158 214,154 222,150\" fill=\"#e0f2fe\"/>\n"
  emit_file("up_my_sleeve", s)
}

# 37. uppercut 上勾拳：自下而上轰然挥出的炽烈火焰铁拳套 + C形爆发炎弧
function draw_uppercut(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"1\" x2=\"0.5\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#2e0a06\"/><stop offset=\"55%\" stop-color=\"#45120a\"/><stop offset=\"100%\" stop-color=\"#14070e\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"firearc\" x1=\"0\" y1=\"1\" x2=\"0.5\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#dc2626\" stop-opacity=\"0.3\"/><stop offset=\"50%\" stop-color=\"#f97316\"/><stop offset=\"100%\" stop-color=\"#fef08a\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"ironglove\" x1=\"0\" y1=\"1\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#991b1b\"/><stop offset=\"50%\" stop-color=\"#f97316\"/><stop offset=\"100%\" stop-color=\"#fef08a\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 自左下向右上轰然挥出的巨大 C 形炽焰上勾拳风弧
  s = s "<path d=\"M 34 186 C 14 114 48 48 134 18 C 110 54 96 106 116 168 C 84 176 54 182 34 186 Z\" fill=\"url(#firearc)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 56 176 C 42 114 66 64 128 32\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n"
  # 上冲爆发冲击波半圆环
  s = s "<ellipse cx=\"156\" cy=\"58\" rx=\"58\" ry=\"16\" transform=\"rotate(-14 156 58)\" fill=\"none\" stroke=\"#fde047\" stroke-width=\"3.5\"/>\n"
  # 炽焰环绕的重型铁拳套前臂（垂直上轰）
  s = s "<polygon points=\"128,192 126,112 184,104 198,192\" fill=\"#7f1d1d\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<rect x=\"122\" y=\"118\" width=\"68\" height=\"18\" transform=\"rotate(-6 156 127)\" fill=\"#facc15\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 朝天挥出的紧握火焰铁拳主体
  s = s "<path d=\"M 118 112 L 112 62 C 112 42 130 30 156 32 C 180 34 196 46 196 68 L 188 110 Z\" fill=\"url(#ironglove)\" stroke=\"#0b0f18\" stroke-width=\"4.5\" stroke-linejoin=\"round\"/>\n"
  # 四指护甲指节棱块（朝上冲天）
  s = s "<rect x=\"116\" y=\"38\" width=\"18\" height=\"28\" rx=\"6\" fill=\"#fef08a\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<rect x=\"134\" y=\"32\" width=\"18\" height=\"32\" rx=\"6\" fill=\"#fde047\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<rect x=\"152\" y=\"34\" width=\"18\" height=\"32\" rx=\"6\" fill=\"#fb923c\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<rect x=\"170\" y=\"42\" width=\"18\" height=\"28\" rx=\"6\" fill=\"#f97316\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 紧扣在掌心一侧的铁甲大拇指
  s = s "<path d=\"M 122 72 L 166 72 C 176 72 178 92 162 94 L 122 92 Z\" fill=\"#fca5a5\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 拳峰燃起冲天烈焰舌与飞扬火星
  s = s "<path d=\"M 122 32 C 128 8 148 6 158 24 C 170 6 188 16 184 38 C 166 24 140 24 122 32 Z\" fill=\"#fef08a\" stroke=\"#ea580c\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"216\" cy=\"42\" r=\"4.5\" fill=\"#fef08a\"/>\n"
  s = s "<circle cx=\"92\" cy=\"48\" r=\"4\" fill=\"#fdba74\"/>\n"
  s = s "<circle cx=\"224\" cy=\"94\" r=\"3.5\" fill=\"#f97316\"/>\n"
  emit_file("uppercut", s)
}

# 38. vicious 凶恶：极度凶残的恶魔狼巨口上下咬合特写 + 锯齿獠牙拉丝与嗜血凶眼
function draw_vicious(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#1a0408\"/><stop offset=\"50%\" stop-color=\"#3b0710\"/><stop offset=\"100%\" stop-color=\"#140409\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"maw\" cx=\"50%\" cy=\"62%\" r=\"48%\"><stop offset=\"0%\" stop-color=\"#dc2626\" stop-opacity=\"0.8\"/><stop offset=\"65%\" stop-color=\"#7f1d1d\" stop-opacity=\"0.4\"/><stop offset=\"100%\" stop-color=\"#0a0408\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"fang\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"70%\" stop-color=\"#f1f5f9\"/><stop offset=\"100%\" stop-color=\"#fca5a5\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#maw)\"/>\n"
  # 上方一对极度狭长嗜血的恶魔凶眼
  s = s "<polygon points=\"32,26 108,46 82,62 42,46\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"224,26 148,46 174,62 214,46\" fill=\"#ef4444\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"70,40 94,48 78,54\" fill=\"#fef08a\"/>\n"
  s = s "<polygon points=\"186,40 162,48 178,54\" fill=\"#fef08a\"/>\n"
  # 深邃漆黑猩红的血盆大口内腔
  s = s "<path d=\"M 22 102 C 74 68 182 68 234 102 C 218 158 174 184 128 184 C 82 184 38 158 22 102 Z\" fill=\"#1f0409\" stroke=\"#dc2626\" stroke-width=\"4\"/>\n"
  # 腥红舌头与口腔黏液拉丝
  s = s "<path d=\"M 68 154 Q 128 122 188 154 Q 128 182 68 154 Z\" fill=\"#be123c\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<line x1=\"84\" y1=\"102\" x2=\"80\" y2=\"148\" stroke=\"#fda4af\" stroke-width=\"2.5\" stroke-opacity=\"0.8\"/>\n"
  s = s "<line x1=\"174\" y1=\"104\" x2=\"178\" y2=\"148\" stroke=\"#fda4af\" stroke-width=\"2.5\" stroke-opacity=\"0.8\"/>\n"
  # 上排凶残尖锐锯齿獠牙（两颗超大犬齿 + 中排尖牙）
  s = s "<polygon points=\"42,88 66,144 82,82\" fill=\"url(#fang)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"82,80 96,118 110,78\" fill=\"url(#fang)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"110,78 128,114 146,78\" fill=\"url(#fang)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"146,78 160,118 174,80\" fill=\"url(#fang)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"174,82 190,144 214,88\" fill=\"url(#fang)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 下排向上咬合的尖锐下獠牙
  s = s "<polygon points=\"56,162 76,120 92,172\" fill=\"url(#fang)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"96,174 112,140 128,178\" fill=\"url(#fang)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"128,178 144,140 160,174\" fill=\"url(#fang)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"164,172 180,120 200,162\" fill=\"url(#fang)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 血滴飞溅
  s = s "<circle cx=\"66\" cy=\"152\" r=\"4\" fill=\"#ef4444\"/>\n"
  s = s "<circle cx=\"190\" cy=\"152\" r=\"4\" fill=\"#ef4444\"/>\n"
  emit_file("vicious", s)
}

# 39. well_laid_plans 计划妥当：横向舒展的复古星象卷轴 + 蓝金星图 + 黄铜圆规与羽毛笔
function draw_well_laid_plans(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#0b1622\"/><stop offset=\"55%\" stop-color=\"#142a2e\"/><stop offset=\"100%\" stop-color=\"#0a111a\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"scroll\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fef3c7\"/><stop offset=\"55%\" stop-color=\"#fde68a\"/><stop offset=\"100%\" stop-color=\"#d97706\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"roller\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#92400e\"/><stop offset=\"50%\" stop-color=\"#f59e0b\"/><stop offset=\"100%\" stop-color=\"#451a03\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 展开的泛黄星象羊皮纸卷轴主体 + 左右卷轴木棒
  s = s "<rect x=\"24\" y=\"34\" width=\"208\" height=\"124\" rx=\"4\" fill=\"url(#scroll)\" stroke=\"#0b0f18\" stroke-width=\"4\"/>\n"
  s = s "<rect x=\"12\" y=\"24\" width=\"18\" height=\"144\" rx=\"7\" fill=\"url(#roller)\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<rect x=\"226\" y=\"24\" width=\"18\" height=\"144\" rx=\"7\" fill=\"url(#roller)\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  # 卷轴内精细绘制的蓝金星象轨道与星座节点
  s = s "<circle cx=\"104\" cy=\"96\" r=\"46\" fill=\"none\" stroke=\"#0284c7\" stroke-width=\"2.5\" stroke-dasharray=\"6 4\"/>\n"
  s = s "<circle cx=\"104\" cy=\"96\" r=\"26\" fill=\"none\" stroke=\"#0f766e\" stroke-width=\"2\"/>\n"
  s = s "<polyline points=\"56,122 86,74 128,68 148,108 104,132 56,122\" fill=\"none\" stroke=\"#0369a1\" stroke-width=\"2.5\"/>\n"
  s = s "<circle cx=\"86\" cy=\"74\" r=\"5\" fill=\"#0ea5e9\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"128\" cy=\"68\" r=\"6\" fill=\"#10b981\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"148\" cy=\"108\" r=\"5\" fill=\"#0ea5e9\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"104\" cy=\"132\" r=\"4.5\" fill=\"#f59e0b\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"56\" cy=\"122\" r=\"4.5\" fill=\"#0ea5e9\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  # 右侧精准测量星图的黄铜圆规
  s = s "<circle cx=\"168\" cy=\"54\" r=\"9\" fill=\"#facc15\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<polygon points=\"162,62 170,62 148,136 140,136\" fill=\"#fbbf24\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<polygon points=\"168,62 176,62 196,136 188,136\" fill=\"#d97706\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 150 104 Q 168 114 186 104\" fill=\"none\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 斜靠在右下角的翠绿羽毛笔（沾墨正点在星图节点上）
  s = s "<path d=\"M 164 134 C 186 102 214 64 246 38 C 234 76 210 112 176 140 Z\" fill=\"#34d399\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<line x1=\"154\" y1=\"146\" x2=\"238\" y2=\"46\" stroke=\"#ffffff\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  s = s "<polygon points=\"152,148 164,136 170,142\" fill=\"#0f172a\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  emit_file("well_laid_plans", s)
}

# 40. whirlwind 旋风斩：环绕中心的双层 360° 赤金巨大横扫旋风剑气光轮
function draw_whirlwind(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#1f0708\"/><stop offset=\"55%\" stop-color=\"#3b0e0c\"/><stop offset=\"100%\" stop-color=\"#17060d\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"coreglow\" cx=\"50%\" cy=\"50%\" r=\"52%\"><stop offset=\"0%\" stop-color=\"#fef08a\" stop-opacity=\"0.8\"/><stop offset=\"55%\" stop-color=\"#ef4444\" stop-opacity=\"0.3\"/><stop offset=\"100%\" stop-color=\"#17060d\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"ringR\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#fef08a\"/><stop offset=\"50%\" stop-color=\"#ef4444\"/><stop offset=\"100%\" stop-color=\"#991b1b\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"ringG\" x1=\"1\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ffffff\"/><stop offset=\"55%\" stop-color=\"#facc15\"/><stop offset=\"100%\" stop-color=\"#f97316\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#coreglow)\"/>\n"
  # 外层巨大赤红 360° 横扫双半弧剑气光轮（上弧 + 下弧呈风车旋动）
  s = s "<path d=\"M 22 98 C 22 34 106 10 198 32 C 138 30 74 52 54 98 Z\" fill=\"url(#ringR)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 234 94 C 234 158 150 182 58 160 C 118 162 182 140 202 94 Z\" fill=\"url(#ringR)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 立体透视倾角高速横扫大光环
  s = s "<ellipse cx=\"128\" cy=\"96\" rx=\"108\" ry=\"42\" transform=\"rotate(-12 128 96)\" fill=\"none\" stroke=\"#fde047\" stroke-width=\"5\"/>\n"
  s = s "<ellipse cx=\"128\" cy=\"96\" rx=\"86\" ry=\"32\" transform=\"rotate(-12 128 96)\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"3\" stroke-dasharray=\"46 20\"/>\n"
  # 内层亮金疾风回旋剑涡（左旋刃 + 右旋刃）
  s = s "<path d=\"M 58 96 C 68 58 118 46 168 62 C 128 62 96 74 86 96 Z\" fill=\"url(#ringG)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 198 96 C 188 134 138 146 88 130 C 128 130 160 118 170 96 Z\" fill=\"url(#ringG)\" stroke=\"#0b0f18\" stroke-width=\"3\" stroke-linejoin=\"round\"/>\n"
  # 中心高速自旋的战士双刃轴心剪影
  s = s "<polygon points=\"128,44 144,96 128,148 112,96\" fill=\"#e2e8f0\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  s = s "<circle cx=\"128\" cy=\"96\" r=\"16\" fill=\"#fef08a\" stroke=\"#0b0f18\" stroke-width=\"3.5\"/>\n"
  s = s "<circle cx=\"128\" cy=\"96\" r=\"7\" fill=\"#ffffff\"/>\n"
  # 边缘高速甩出的旋转火星与剑气尾刺
  s = s "<polygon points=\"212,40 236,34 222,56\" fill=\"#fef08a\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<polygon points=\"44,152 20,158 34,136\" fill=\"#fef08a\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"46\" cy=\"44\" r=\"4\" fill=\"#fb923c\"/>\n"
  s = s "<circle cx=\"210\" cy=\"148\" r=\"4\" fill=\"#fb923c\"/>\n"
  s = s "<circle cx=\"176\" cy=\"26\" r=\"3.5\" fill=\"#ffffff\"/>\n"
  s = s "<circle cx=\"80\" cy=\"166\" r=\"3.5\" fill=\"#ffffff\"/>\n"
  emit_file("whirlwind", s)
}

# 41. wound 伤口：撕裂皮甲皮肉的猩红交叉爪伤豁口 + 外翻焦边 + 三颗滴落殷红血珠
function draw_wound(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#271714\"/><stop offset=\"55%\" stop-color=\"#3d201c\"/><stop offset=\"100%\" stop-color=\"#1a0c0c\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"flesh\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#ef4444\"/><stop offset=\"55%\" stop-color=\"#991b1b\"/><stop offset=\"100%\" stop-color=\"#450a0a\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"blood\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#f87171\"/><stop offset=\"55%\" stop-color=\"#dc2626\"/><stop offset=\"100%\" stop-color=\"#7f1d1d\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  # 受损的深褐皮革护甲纹理与缝合线
  s = s "<path d=\"M 16 14 L 240 14 L 246 178 L 10 178 Z\" fill=\"#4a2518\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<line x1=\"28\" y1=\"28\" x2=\"228\" y2=\"28\" stroke=\"#78350f\" stroke-width=\"3\" stroke-dasharray=\"10 8\"/>\n"
  s = s "<line x1=\"24\" y1=\"164\" x2=\"232\" y2=\"164\" stroke=\"#78350f\" stroke-width=\"3\" stroke-dasharray=\"10 8\"/>\n"
  # 伤口周围暗红淤血晕染斑
  s = s "<ellipse cx=\"128\" cy=\"94\" rx=\"86\" ry=\"58\" fill=\"#7f1d1d\" fill-opacity=\"0.42\"/>\n"
  # 第一道主撕裂深邃大血口（左上至右下）
  s = s "<path d=\"M 44 36 C 98 62 148 92 212 142 C 166 132 108 104 44 36 Z\" fill=\"url(#flesh)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 68 56 C 110 78 148 102 186 126\" fill=\"none\" stroke=\"#fecaca\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 第二道平行撕裂中血口（略偏右上）
  s = s "<path d=\"M 92 26 C 138 46 178 72 224 108 C 186 96 140 68 92 26 Z\" fill=\"url(#flesh)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 第三道交叉撕裂血口（右上至左下，形成触目惊心的撕裂交叉伤）
  s = s "<path d=\"M 192 38 C 148 76 102 108 42 144 C 82 102 128 66 192 38 Z\" fill=\"url(#flesh)\" stroke=\"#0b0f18\" stroke-width=\"4\" stroke-linejoin=\"round\"/>\n"
  s = s "<path d=\"M 174 52 C 138 82 104 106 64 130\" fill=\"none\" stroke=\"#fca5a5\" stroke-width=\"2.5\" stroke-linecap=\"round\"/>\n"
  # 豁口边缘翻卷的破皮革碎瓣
  s = s "<polygon points=\"106,86 122,70 128,88\" fill=\"#78350f\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<polygon points=\"144,102 162,118 140,122\" fill=\"#78350f\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  # 三颗自伤痕下缘渗出滴落的晶莹殷红血珠
  s = s "<path d=\"M 80 128 C 88 144 88 158 80 158 C 72 158 72 144 80 128 Z\" fill=\"url(#blood)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<path d=\"M 134 126 C 144 146 144 166 134 166 C 124 166 124 146 134 126 Z\" fill=\"url(#blood)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<path d=\"M 196 142 C 204 156 204 172 196 172 C 188 172 188 156 196 142 Z\" fill=\"url(#blood)\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  # 血珠亮白湿润高光
  s = s "<circle cx=\"131\" cy=\"152\" r=\"2.8\" fill=\"#ffffff\"/>\n"
  s = s "<circle cx=\"78\" cy=\"148\" r=\"2.2\" fill=\"#ffffff\"/>\n"
  s = s "<circle cx=\"194\" cy=\"160\" r=\"2.2\" fill=\"#ffffff\"/>\n"
  emit_file("wound", s)
}

# 42. wraith_form 幽魂形态：半透明青白兜帽幽灵漂浮于幽绿魂火之中 + 鬼火双瞳与魂球
function draw_wraith_form(    s) {
  s = ""
  s = s "<defs>\n"
  s = s "  <linearGradient id=\"bg\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#051618\"/><stop offset=\"55%\" stop-color=\"#0a2a29\"/><stop offset=\"100%\" stop-color=\"#040e12\"/></linearGradient>\n"
  s = s "  <radialGradient id=\"ectoplasm\" cx=\"50%\" cy=\"46%\" r=\"54%\"><stop offset=\"0%\" stop-color=\"#5eead4\" stop-opacity=\"0.6\"/><stop offset=\"60%\" stop-color=\"#10b981\" stop-opacity=\"0.22\"/><stop offset=\"100%\" stop-color=\"#040e12\" stop-opacity=\"0\"/></radialGradient>\n"
  s = s "  <linearGradient id=\"ghost\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#f0fdfa\"/><stop offset=\"55%\" stop-color=\"#5eead4\" stop-opacity=\"0.85\"/><stop offset=\"100%\" stop-color=\"#0d9488\" stop-opacity=\"0.25\"/></linearGradient>\n"
  s = s "  <linearGradient id=\"sfire\" x1=\"0\" y1=\"1\" x2=\"0\" y2=\"0\"><stop offset=\"0%\" stop-color=\"#059669\"/><stop offset=\"60%\" stop-color=\"#34d399\"/><stop offset=\"100%\" stop-color=\"#ecfdf5\"/></linearGradient>\n"
  s = s "</defs>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#bg)\"/>\n"
  s = s "<rect width=\"256\" height=\"192\" fill=\"url(#ectoplasm)\"/>\n"
  # 周围升腾的五缕扭曲碧绿幽魂鬼火
  s = s "<path d=\"M 26 176 C 14 142 36 116 32 82 C 48 106 60 132 48 176 Z\" fill=\"url(#sfire)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<path d=\"M 230 176 C 242 142 220 116 224 82 C 208 106 196 132 208 176 Z\" fill=\"url(#sfire)\" stroke=\"#0b0f18\" stroke-width=\"2.5\"/>\n"
  s = s "<path d=\"M 62 184 C 54 156 72 138 74 114 C 84 136 90 158 82 184 Z\" fill=\"#10b981\" fill-opacity=\"0.7\"/>\n"
  s = s "<path d=\"M 194 184 C 202 156 184 138 182 114 C 172 136 166 158 174 184 Z\" fill=\"#10b981\" fill-opacity=\"0.7\"/>\n"
  # 半透明漂浮青白兜帽幽灵主体（宽袖漂浮 + 撕裂虚幻尾摆）
  s = s "<path d=\"M 128 18 C 156 18 172 44 174 74 C 194 82 212 98 206 122 C 190 114 178 110 168 114 L 178 168 L 154 152 L 140 182 L 128 158 L 116 182 L 102 152 L 78 168 L 88 114 C 78 110 66 114 50 122 C 44 98 62 82 82 74 C 84 44 100 18 128 18 Z\" fill=\"url(#ghost)\" stroke=\"#0b0f18\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
  # 幽灵兜帽深邃黑暗空洞与飘逸内衬褶皱
  s = s "<path d=\"M 102 52 C 110 34 146 34 154 52 C 156 76 144 92 128 94 C 112 92 100 76 102 52 Z\" fill=\"#041012\" stroke=\"#0b0f18\" stroke-width=\"3\"/>\n"
  s = s "<path d=\"M 98 56 C 108 26 148 26 158 56\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"3\" stroke-linecap=\"round\"/>\n"
  # 幽灵双瞳（两点幽绿鬼火眼芒 + 眼尾飘焰）
  s = s "<path d=\"M 108 66 Q 116 60 122 68 Q 115 72 108 66 Z\" fill=\"#6ee7b7\"/>\n"
  s = s "<path d=\"M 148 66 Q 140 60 134 68 Q 141 72 148 66 Z\" fill=\"#6ee7b7\"/>\n"
  s = s "<circle cx=\"116\" cy=\"66\" r=\"2.8\" fill=\"#ffffff\"/>\n"
  s = s "<circle cx=\"140\" cy=\"66\" r=\"2.8\" fill=\"#ffffff\"/>\n"
  # 漂浮灵体胸口虚幻肋骨/灵纹与四周幽绿魂球
  s = s "<path d=\"M 110 112 Q 128 120 146 112 M 114 128 Q 128 134 142 128\" fill=\"none\" stroke=\"#ffffff\" stroke-width=\"2.5\" stroke-linecap=\"round\" stroke-opacity=\"0.8\"/>\n"
  s = s "<circle cx=\"56\" cy=\"54\" r=\"7\" fill=\"#6ee7b7\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"200\" cy=\"50\" r=\"7\" fill=\"#6ee7b7\" stroke=\"#0b0f18\" stroke-width=\"2\"/>\n"
  s = s "<circle cx=\"56\" cy=\"54\" r=\"3\" fill=\"#ffffff\"/>\n"
  s = s "<circle cx=\"200\" cy=\"50\" r=\"3\" fill=\"#ffffff\"/>\n"
  emit_file("wraith_form", s)
}

BEGIN {
  generated_count = 0
  draw_shadow_step()
  draw_shadowmeld()
  draw_shiv()
  draw_shrug_it_off()
  draw_sidestep()
  draw_skewer()
  draw_slice()
  draw_snakebite()
  draw_speedster()
  draw_spite()
  draw_stampede()
  draw_stoke()
  draw_stomp()
  draw_stone_armor()
  draw_storm_of_steel()
  draw_strangle()
  draw_strike_silent()
  draw_sucker_punch()
  draw_suppress()
  draw_survivor()
  draw_sword_boomerang()
  draw_tactician()
  draw_taunt()
  draw_tear_asunder()
  draw_the_hunt()
  draw_thrash()
  draw_thunderclap()
  draw_tools_of_the_trade()
  draw_tracking()
  draw_tremble()
  draw_true_grit()
  draw_twin_strike()
  draw_unmovable()
  draw_unrelenting()
  draw_untouchable()
  draw_up_my_sleeve()
  draw_uppercut()
  draw_vicious()
  draw_well_laid_plans()
  draw_whirlwind()
  draw_wound()
  draw_wraith_form()
  printf "Generated %d unique card SVGs for batch_4.\n", generated_count
}
