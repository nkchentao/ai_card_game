# ==============================================================================
# 《杀戮尖塔 2》储君（Regent）专属 2D 卡牌矢量插画生成器（共 91 张）
# 包含 86 张储君主卡 + 5 张衍生卡（sovereign_blade, luminesce, minion_strike,
# minion_dive_bomb, minion_sacrifice）
# viewBox: 0 0 240 160 | 星穹皇家视觉体系
# 兼容 Godot 4.3 ThorVG：仅使用基础矢量图元与线性/径向渐变
# 严禁使用 <filter>/<fe...>/<text>/<style>/<mask>/<clipPath>/stroke-dasharray
# 用法：在项目根目录运行 awk -f tools/gen_card_art_regent.awk
# ==============================================================================

function init_vars() {
    SQ = sprintf("%c", 39)
    DQ = sprintf("%c", 34)
    OUT_DIR = "game/assets/cards"
    COUNT = 0
}

function out_path(id) {
    return OUT_DIR "/card_" id ".svg"
}

function emit(f, s) {
    gsub(SQ, DQ, s)
    print s > f
}

function svg_open(f) {
    emit(f, "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 240 160' width='240' height='160'>")
}

function svg_close(f) {
    emit(f, "</svg>")
    close(f)
    COUNT++
}

# 1. seven_stars — 七星：北斗七星连珠黄金八芒星，七道星辉剑气贯空齐射
function draw_seven_stars(    f) {
    f = out_path("seven_stars")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ss_bg' cx='52%' cy='36%' r='72%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#040712'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='ss_beam' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a' stop-opacity='0.95'/>")
    emit(f, "    <stop offset='60%' stop-color='#f59e0b' stop-opacity='0.55'/>")
    emit(f, "    <stop offset='100%' stop-color='#f59e0b' stop-opacity='0'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ss_bg)'/>")
    emit(f, "<ellipse cx='120' cy='58' rx='106' ry='42' fill='#312e81' opacity='0.32'/>")
    # 七道星辉下坠光柱
    emit(f, "<polygon points='28,46 36,46 42,158 22,158' fill='url(#ss_beam)' opacity='0.45'/>")
    emit(f, "<polygon points='58,34 66,34 72,158 52,158' fill='url(#ss_beam)' opacity='0.5'/>")
    emit(f, "<polygon points='90,48 98,48 104,158 84,158' fill='url(#ss_beam)' opacity='0.55'/>")
    emit(f, "<polygon points='124,62 132,62 138,158 118,158' fill='url(#ss_beam)' opacity='0.65'/>")
    emit(f, "<polygon points='156,88 164,88 170,158 150,158' fill='url(#ss_beam)' opacity='0.55'/>")
    emit(f, "<polygon points='194,78 202,78 208,158 188,158' fill='url(#ss_beam)' opacity='0.6'/>")
    emit(f, "<polygon points='202,36 210,36 216,158 196,158' fill='url(#ss_beam)' opacity='0.7'/>")
    # 北斗星轨连线
    emit(f, "<polyline points='32,46 62,34 94,48 128,62 160,88 198,78 206,36 128,62' fill='none' stroke='#fde047' stroke-width='2.2' stroke-linejoin='round' opacity='0.85'/>")
    # 七颗璀璨星芒
    emit(f, "<polygon points='32,33 35,43 45,46 35,49 32,59 29,49 19,46 29,43' fill='#fef08a' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='62,20 65,31 76,34 65,37 62,48 59,37 48,34 59,31' fill='#fde047' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='94,35 97,45 107,48 97,51 94,61 91,51 81,48 91,45' fill='#facc15' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='128,46 132,58 144,62 132,66 128,78 124,66 112,62 124,58' fill='#ffffff' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='160,75 163,85 173,88 163,91 160,101 157,91 147,88 157,85' fill='#fde047' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='198,64 201,75 212,78 201,81 198,92 195,81 184,78 195,75' fill='#facc15' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='206,20 210,32 222,36 210,40 206,52 202,40 190,36 202,32' fill='#fef9c3' stroke='#090d1a' stroke-width='2'/>")
    # 星核亮点
    emit(f, "<circle cx='32' cy='46' r='3' fill='#ffffff'/>")
    emit(f, "<circle cx='62' cy='34' r='3.5' fill='#ffffff'/>")
    emit(f, "<circle cx='94' cy='48' r='3' fill='#ffffff'/>")
    emit(f, "<circle cx='128' cy='62' r='4.5' fill='#fef08a'/>")
    emit(f, "<circle cx='160' cy='88' r='3' fill='#ffffff'/>")
    emit(f, "<circle cx='198' cy='78' r='3.5' fill='#ffffff'/>")
    emit(f, "<circle cx='206' cy='36' r='4' fill='#ffffff'/>")
    svg_close(f)
}

# 2. begone — 下去！：皇家金甲之手威严一挥，紫金冲击波斥退仆从剪影
function draw_begone(    f) {
    f = out_path("begone")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='bg_sky' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#2e1065'/>")
    emit(f, "    <stop offset='55%' stop-color='#171036'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='bg_gold' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='55%' stop-color='#eab308'/>")
    emit(f, "    <stop offset='100%' stop-color='#92400e'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#bg_sky)'/>")
    # 皇家阶梯背景
    emit(f, "<polygon points='110,160 110,136 146,136 146,112 184,112 184,88 240,88 240,160' fill='#1e1b4b' stroke='#090d1a' stroke-width='2.5'/>")
    # 斥退紫金弧形气浪
    emit(f, "<path d='M104 28 Q144 68 122 124' fill='none' stroke='#c084fc' stroke-width='8' stroke-linecap='round' opacity='0.5'/>")
    emit(f, "<path d='M124 22 Q168 68 142 132' fill='none' stroke='#facc15' stroke-width='5' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<path d='M144 34 Q176 74 158 126' fill='none' stroke='#e9d5ff' stroke-width='3' stroke-linecap='round' opacity='0.7'/>")
    # 左上霸气挥出的王者袖袍与手套
    emit(f, "<path d='M-6 26 L52 40 L64 78 L-6 96 Z' fill='#3b0764' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<polygon points='46,38 62,42 70,76 54,82' fill='url(#bg_gold)' stroke='#090d1a' stroke-width='2.5'/>")
    emit(f, "<path d='M62 46 L108 42 L114 49 L92 56 L116 58 L114 66 L88 66 L104 74 L98 81 L66 74 Z' fill='#f8fafc' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<circle cx='80' cy='58' r='4.5' fill='#facc15' stroke='#090d1a' stroke-width='1.8'/>")
    # 右下被斥退惊退的星光仆从剪影
    emit(f, "<path d='M178 146 L192 94 L212 88 L224 128 L206 146 Z' fill='#4c1d95' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<circle cx='196' cy='80' r='12' fill='#1e1b4b' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<polygon points='184,72 198,54 210,74' fill='#a855f7' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='191' cy='80' r='2.5' fill='#fde047'/>")
    emit(f, "<circle cx='199' cy='81' r='2.5' fill='#fde047'/>")
    emit(f, "<line x1='164' y1='64' x2='176' y2='70' stroke='#fef08a' stroke-width='2.5' stroke-linecap='round'/>")
    emit(f, "<line x1='168' y1='84' x2='180' y2='86' stroke='#c084fc' stroke-width='2.5' stroke-linecap='round'/>")
    svg_close(f)
}

# 3. crush_under — 下砸：天降星铁巨锤/巨踵重压大地，裂谷震波四散
function draw_crush_under(    f) {
    f = out_path("crush_under")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='cu_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#172554'/>")
    emit(f, "    <stop offset='65%' stop-color='#311b0f'/>")
    emit(f, "    <stop offset='100%' stop-color='#0f0906'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='cu_mass' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fbbf24'/>")
    emit(f, "    <stop offset='50%' stop-color='#9a3412'/>")
    emit(f, "    <stop offset='100%' stop-color='#1c1917'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#cu_bg)'/>")
    # 下坠速度线
    emit(f, "<line x1='54' y1='4' x2='54' y2='86' stroke='#f59e0b' stroke-width='3' opacity='0.5'/>")
    emit(f, "<line x1='74' y1='0' x2='74' y2='70' stroke='#fef08a' stroke-width='2.2' opacity='0.65'/>")
    emit(f, "<line x1='166' y1='0' x2='166' y2='72' stroke='#fef08a' stroke-width='2.2' opacity='0.65'/>")
    emit(f, "<line x1='186' y1='6' x2='186' y2='88' stroke='#f59e0b' stroke-width='3' opacity='0.5'/>")
    # 龟裂大地
    emit(f, "<polygon points='0,118 240,118 240,160 0,160' fill='#1c1917' stroke='#090d1a' stroke-width='2.5'/>")
    emit(f, "<path d='M120 122 L84 134 L52 156 M120 122 L158 136 L194 156 M120 122 L114 158' fill='none' stroke='#f97316' stroke-width='3' stroke-linecap='round'/>")
    # 冲击波椭圆
    emit(f, "<ellipse cx='120' cy='120' rx='98' ry='18' fill='none' stroke='#fbbf24' stroke-width='3.5' opacity='0.85'/>")
    emit(f, "<ellipse cx='120' cy='120' rx='66' ry='12' fill='#f97316' opacity='0.45'/>")
    # 天降重锤陨铁块主体
    emit(f, "<path d='M86 0 L154 0 L166 86 L150 112 L90 112 L74 86 Z' fill='url(#cu_mass)' stroke='#090d1a' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='94,16 146,16 154,84 86,84' fill='#292524' stroke='#f59e0b' stroke-width='2'/>")
    emit(f, "<polygon points='120,30 136,54 120,78 104,54' fill='#facc15' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<rect x='84' y='92' width='72' height='16' rx='3' fill='#eab308' stroke='#090d1a' stroke-width='2.5'/>")
    # 飞溅碎岩块
    emit(f, "<polygon points='34,108 50,96 58,110 42,118' fill='#44403c' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<polygon points='186,104 204,92 212,108 194,116' fill='#44403c' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<polygon points='64,96 72,86 78,98' fill='#fde047'/>")
    emit(f, "<polygon points='164,96 172,84 178,98' fill='#fde047'/>")
    svg_close(f)
}

# 4. neutron_aegis — 中子护盾：高密银蓝中子星核与六边形晶格装甲环
function draw_neutron_aegis(    f) {
    f = out_path("neutron_aegis")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='na_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#0c4a6e'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#020617'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='na_core' cx='44%' cy='42%' r='54%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='45%' stop-color='#38bdf8'/>")
    emit(f, "    <stop offset='100%' stop-color='#1d4ed8'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#na_bg)'/>")
    # 三层倾角电磁轨道环
    emit(f, "<ellipse cx='120' cy='80' rx='92' ry='30' transform='rotate(-26 120 80)' fill='none' stroke='#38bdf8' stroke-width='2.6' opacity='0.75'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='92' ry='30' transform='rotate(26 120 80)' fill='none' stroke='#7dd3fc' stroke-width='2.6' opacity='0.75'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='36' ry='68' fill='none' stroke='#facc15' stroke-width='2.2' opacity='0.65'/>")
    # 外层六边形能量护盾甲板
    emit(f, "<polygon points='120,18 174,49 174,111 120,142 66,111 66,49' fill='#0284c7' fill-opacity='0.22' stroke='#bae6fd' stroke-width='3.5' stroke-linejoin='round'/>")
    emit(f, "<polygon points='120,30 164,55 164,105 120,130 76,105 76,55' fill='none' stroke='#38bdf8' stroke-width='2.2'/>")
    # 装甲分块加强筋
    emit(f, "<line x1='120' y1='18' x2='120' y2='48' stroke='#e0f2fe' stroke-width='2.5'/>")
    emit(f, "<line x1='120' y1='112' x2='120' y2='142' stroke='#e0f2fe' stroke-width='2.5'/>")
    emit(f, "<line x1='66' y1='49' x2='92' y2='64' stroke='#e0f2fe' stroke-width='2.5'/>")
    emit(f, "<line x1='174' y1='111' x2='148' y2='96' stroke='#e0f2fe' stroke-width='2.5'/>")
    emit(f, "<line x1='174' y1='49' x2='148' y2='64' stroke='#e0f2fe' stroke-width='2.5'/>")
    emit(f, "<line x1='66' y1='111' x2='92' y2='96' stroke='#e0f2fe' stroke-width='2.5'/>")
    # 致密中子星核
    emit(f, "<circle cx='120' cy='80' r='26' fill='url(#na_core)' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<circle cx='112' cy='72' r='7' fill='#ffffff' opacity='0.8'/>")
    # 轨道中子粒子
    emit(f, "<circle cx='44' cy='116' r='5' fill='#facc15' stroke='#090d1a' stroke-width='1.6'/>")
    emit(f, "<circle cx='196' cy='44' r='5' fill='#facc15' stroke='#090d1a' stroke-width='1.6'/>")
    emit(f, "<circle cx='196' cy='116' r='4.5' fill='#bae6fd' stroke='#090d1a' stroke-width='1.5'/>")
    svg_close(f)
}

# 5. heirloom_hammer — 传承之锤：雕琢皇室星冠的黄金巨锤与双影回响
function draw_heirloom_hammer(    f) {
    f = out_path("heirloom_hammer")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='hh_bg' cx='56%' cy='42%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#451a03'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090a14'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='hh_gold' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef9c3'/>")
    emit(f, "    <stop offset='45%' stop-color='#f59e0b'/>")
    emit(f, "    <stop offset='100%' stop-color='#92400e'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#hh_bg)'/>")
    # 传承镜像残影（半透明右偏移重锤）
    emit(f, "<g opacity='0.34'>")
    emit(f, "  <polygon points='118,22 192,50 174,98 100,70' fill='#a855f7' stroke='#e9d5ff' stroke-width='2'/>")
    emit(f, "  <polygon points='136,82 148,86 116,154 104,150' fill='#a855f7'/>")
    emit(f, "</g>")
    # 锤柄
    emit(f, "<polygon points='108,74 122,80 78,154 64,148' fill='#78350f' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<line x1='84' y1='118' x2='96' y2='124' stroke='#facc15' stroke-width='3'/>")
    emit(f, "<line x1='74' y1='134' x2='86' y2='140' stroke='#facc15' stroke-width='3'/>")
    emit(f, "<circle cx='68' cy='150' r='8' fill='url(#hh_gold)' stroke='#090d1a' stroke-width='2.6'/>")
    # 巨型锤头
    emit(f, "<polygon points='84,24 166,54 146,106 64,76' fill='url(#hh_gold)' stroke='#090d1a' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='80,22 96,28 76,80 60,74' fill='#fde047' stroke='#090d1a' stroke-width='2.5'/>")
    emit(f, "<polygon points='154,50 170,56 150,108 134,102' fill='#b45309' stroke='#090d1a' stroke-width='2.5'/>")
    # 锤面浮雕小王冠
    emit(f, "<polygon points='96,68 104,50 112,62 124,48 126,64 138,56 132,76' fill='#1e3a8a' stroke='#fef08a' stroke-width='1.8' stroke-linejoin='round'/>")
    # 顶部矛尖与星辉
    emit(f, "<polygon points='134,42 152,18 148,48' fill='#fef08a' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='188,28 192,38 202,42 192,46 188,56 184,46 174,42 184,38' fill='#fef08a'/>")
    emit(f, "<circle cx='46' cy='48' r='3.5' fill='#c084fc'/>")
    svg_close(f)
}

# 6. gamma_blast — 伽马爆破：坍缩天体两极狂涌高能青绿伽马极光射流
function draw_gamma_blast(    f) {
    f = out_path("gamma_blast")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='gb_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#064e3b'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#020617'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='gb_jet' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ecfdf5'/>")
    emit(f, "    <stop offset='40%' stop-color='#34d399'/>")
    emit(f, "    <stop offset='100%' stop-color='#059669' stop-opacity='0.2'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#gb_bg)'/>")
    # 两极贯穿斜向伽马射线外晕
    emit(f, "<polygon points='14,0 78,0 138,70 102,90' fill='url(#gb_jet)' opacity='0.65'/>")
    emit(f, "<polygon points='102,90 138,70 226,160 162,160' fill='url(#gb_jet)' opacity='0.65'/>")
    # 炽白核心极光射线
    emit(f, "<polygon points='34,0 56,0 128,76 112,84' fill='#d1fae5' opacity='0.9'/>")
    emit(f, "<polygon points='112,84 128,76 206,160 184,160' fill='#d1fae5' opacity='0.9'/>")
    emit(f, "<line x1='45' y1='0' x2='195' y2='160' stroke='#ffffff' stroke-width='4.5'/>")
    # 赤道高能吸积环
    emit(f, "<ellipse cx='120' cy='80' rx='62' ry='18' transform='rotate(-40 120 80)' fill='none' stroke='#a7f3d0' stroke-width='4'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='44' ry='12' transform='rotate(-40 120 80)' fill='none' stroke='#facc15' stroke-width='2.5'/>")
    # 中心爆炸星核
    emit(f, "<circle cx='120' cy='80' r='20' fill='#10b981' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<circle cx='120' cy='80' r='11' fill='#ffffff'/>")
    # 放射冲击锯齿
    emit(f, "<path d='M80 46 L68 32 M160 114 L172 128 M152 48 L174 34 M88 112 L66 126' stroke='#6ee7b7' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<circle cx='186' cy='40' r='4' fill='#a7f3d0'/>")
    emit(f, "<circle cx='52' cy='124' r='4' fill='#a7f3d0'/>")
    svg_close(f)
}

# 7. know_thy_place — 何人僭越：高悬威严金冠降下光柱压服伸出的僭越黑爪
function draw_know_thy_place(    f) {
    f = out_path("know_thy_place")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='ktp_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#3b0764'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='ktp_cone' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a' stop-opacity='0.8'/>")
    emit(f, "    <stop offset='100%' stop-color='#f59e0b' stop-opacity='0.05'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ktp_bg)'/>")
    # 威压金光锥
    emit(f, "<polygon points='92,52 148,52 214,160 26,160' fill='url(#ktp_cone)'/>")
    # 悬浮黄金皇冠
    emit(f, "<polygon points='78,56 84,22 104,40 120,16 136,40 156,22 162,56' fill='#facc15' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<rect x='76' y='52' width='88' height='12' rx='3' fill='#d97706' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<circle cx='120' cy='58' r='4' fill='#ef4444'/>")
    emit(f, "<circle cx='96' cy='58' r='3' fill='#38bdf8'/>")
    emit(f, "<circle cx='144' cy='58' r='3' fill='#38bdf8'/>")
    # 向下镇压的十字光锁链
    emit(f, "<path d='M52 114 Q120 96 188 114' fill='none' stroke='#fde047' stroke-width='4' stroke-linecap='round'/>")
    emit(f, "<path d='M68 128 Q120 112 172 128' fill='none' stroke='#f59e0b' stroke-width='3' stroke-linecap='round'/>")
    # 下方被压制的暗影僭越利爪
    emit(f, "<path d='M86 160 L96 122 L80 96 L94 94 L106 114 L118 88 L128 92 L124 114 L144 92 L154 98 L138 122 L156 110 L162 120 L144 138 L152 160 Z' fill='#1e1b4b' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    # 压迫裂纹与向下箭头光效
    emit(f, "<polygon points='120,94 110,80 130,80' fill='#fef08a'/>")
    emit(f, "<line x1='120' y1='68' x2='120' y2='82' stroke='#fef08a' stroke-width='3'/>")
    svg_close(f)
}

# 8. reflect — 倒映：菱形星银镜面折射反弹赤红敌击为炽金光束
function draw_reflect(    f) {
    f = out_path("reflect")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='rf_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#082f49'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090d1a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='rf_glass' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#e0f2fe'/>")
    emit(f, "    <stop offset='50%' stop-color='#38bdf8'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e3a8a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#rf_bg)'/>")
    # 悬浮竖直菱形星镜
    emit(f, "<polygon points='122,12 160,80 122,148 84,80' fill='url(#rf_glass)' stroke='#facc15' stroke-width='4' stroke-linejoin='round'/>")
    emit(f, "<polygon points='122,26 148,80 122,134 96,80' fill='#bae6fd' opacity='0.35'/>")
    emit(f, "<line x1='102' y1='56' x2='132' y2='36' stroke='#ffffff' stroke-width='3' opacity='0.8'/>")
    emit(f, "<line x1='108' y1='116' x2='142' y2='90' stroke='#ffffff' stroke-width='2.2' opacity='0.6'/>")
    # 左侧射入的赤红攻击光束
    emit(f, "<polygon points='0,26 0,44 106,82 106,74' fill='#ef4444' opacity='0.85'/>")
    emit(f, "<line x1='0' y1='35' x2='106' y2='78' stroke='#fecaca' stroke-width='3.5'/>")
    # 镜面反弹射出的炽金加倍反击光束
    emit(f, "<polygon points='106,74 106,84 0,148 0,118' fill='#facc15' opacity='0.88'/>")
    emit(f, "<line x1='106' y1='79' x2='0' y2='133' stroke='#ffffff' stroke-width='4.5'/>")
    # 撞击镜面闪光星芒
    emit(f, "<polygon points='106,56 112,72 128,78 112,84 106,100 100,84 84,78 100,72' fill='#ffffff' stroke='#090d1a' stroke-width='1.8'/>")
    # 右侧镜像倒影波纹
    emit(f, "<path d='M174 52 Q196 80 174 108' fill='none' stroke='#7dd3fc' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<path d='M192 40 Q218 80 192 120' fill='none' stroke='#38bdf8' stroke-width='2.2' stroke-linecap='round' opacity='0.7'/>")
    svg_close(f)
}

# 9. photon_cut — 光子切割：锐利青白光子刀束斜劈开暗色晶柱
function draw_photon_cut(    f) {
    f = out_path("photon_cut")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='pc_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#042f2e'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#020617'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='pc_block' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#475569'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e293b'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#pc_bg)'/>")
    # 被切开的左上半部暗晶块（微微错位滑开）
    emit(f, "<polygon points='66,24 148,14 156,64 62,102' fill='url(#pc_block)' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='66,24 102,34 94,88 62,102' fill='#64748b' opacity='0.5'/>")
    # 被切开的右下半部暗晶块（向右下错位）
    emit(f, "<polygon points='82,112 178,72 184,132 100,148' fill='url(#pc_block)' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='82,112 178,72 162,92 98,120' fill='#22d3ee' opacity='0.7'/>")
    # 极致锐利的青白光子切割光刃
    emit(f, "<polygon points='8,142 232,26 236,36 14,152' fill='#06b6d4' opacity='0.45'/>")
    emit(f, "<line x1='6' y1='146' x2='234' y2='30' stroke='#67e8f9' stroke-width='6' stroke-linecap='round'/>")
    emit(f, "<line x1='6' y1='146' x2='234' y2='30' stroke='#ffffff' stroke-width='2.6' stroke-linecap='round'/>")
    # 切割爆发闪点与飞散光子
    emit(f, "<polygon points='124,68 128,84 144,88 128,92 124,108 120,92 104,88 120,84' fill='#ffffff'/>")
    emit(f, "<circle cx='164' cy='50' r='3.5' fill='#a5f3fc'/>")
    emit(f, "<circle cx='86' cy='106' r='3.5' fill='#facc15'/>")
    emit(f, "<circle cx='198' cy='76' r='2.8' fill='#67e8f9'/>")
    svg_close(f)
}

# 10. spectrum_shift — 光谱偏移：水晶三棱镜将白星光折射出七彩光谱扇面
function draw_spectrum_shift(    f) {
    f = out_path("spectrum_shift")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='sp_bg' cx='46%' cy='50%' r='75%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#05060f'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='sp_prism' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#f8fafc' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='50%' stop-color='#93c5fd' stop-opacity='0.45'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e3a8a' stop-opacity='0.8'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#sp_bg)'/>")
    # 左侧入射纯白星光束
    emit(f, "<polygon points='0,96 92,72 95,80 0,108' fill='#ffffff' opacity='0.85'/>")
    # 右侧折射展开的六道彩虹光谱带
    emit(f, "<polygon points='136,68 240,20 240,36 138,72' fill='#ef4444' opacity='0.85'/>")
    emit(f, "<polygon points='138,72 240,36 240,54 140,76' fill='#f97316' opacity='0.85'/>")
    emit(f, "<polygon points='140,76 240,54 240,74 142,80' fill='#facc15' opacity='0.85'/>")
    emit(f, "<polygon points='142,80 240,74 240,94 144,84' fill='#22c55e' opacity='0.85'/>")
    emit(f, "<polygon points='144,84 240,94 240,116 146,88' fill='#38bdf8' opacity='0.85'/>")
    emit(f, "<polygon points='146,88 240,116 240,138 148,92' fill='#a855f7' opacity='0.85'/>")
    # 中央水晶三棱镜
    emit(f, "<polygon points='116,22 164,126 68,126' fill='url(#sp_prism)' stroke='#e2e8f0' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='116,22 128,126 68,126' fill='#ffffff' opacity='0.2'/>")
    # 棱镜内部折射光带
    emit(f, "<polygon points='93,76 138,70 146,90 95,80' fill='#ffffff' opacity='0.55'/>")
    # 底座光环与星点
    emit(f, "<ellipse cx='116' cy='132' rx='56' ry='8' fill='none' stroke='#facc15' stroke-width='2' opacity='0.7'/>")
    emit(f, "<circle cx='34' cy='40' r='3' fill='#fef08a'/>")
    emit(f, "<circle cx='206' cy='144' r='3' fill='#c084fc'/>")
    svg_close(f)
}

# 11. resonance — 共鸣：双叉黄金星纹音叉居中震荡，金紫双向声波荡开
function draw_resonance(    f) {
    f = out_path("resonance")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='rs_bg' cx='50%' cy='46%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4c1d95'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='rs_fork' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='55%' stop-color='#eab308'/>")
    emit(f, "    <stop offset='100%' stop-color='#a16207'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#rs_bg)'/>")
    # 两侧对称共鸣声波弧
    emit(f, "<path d='M84 26 Q56 64 84 102' fill='none' stroke='#facc15' stroke-width='4' stroke-linecap='round'/>")
    emit(f, "<path d='M62 18 Q26 64 62 110' fill='none' stroke='#c084fc' stroke-width='3.5' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<path d='M40 28 Q12 64 40 100' fill='none' stroke='#7c3aed' stroke-width='2.5' stroke-linecap='round' opacity='0.6'/>")
    emit(f, "<path d='M156 26 Q184 64 156 102' fill='none' stroke='#facc15' stroke-width='4' stroke-linecap='round'/>")
    emit(f, "<path d='M178 18 Q214 64 178 110' fill='none' stroke='#c084fc' stroke-width='3.5' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<path d='M200 28 Q228 64 200 100' fill='none' stroke='#7c3aed' stroke-width='2.5' stroke-linecap='round' opacity='0.6'/>")
    # 中央黄金音叉主体
    emit(f, "<path d='M98 18 L108 18 L108 74 C108 86 132 86 132 74 L132 18 L142 18 L142 74 C142 94 126 98 126 104 L126 142 L114 142 L114 104 C114 98 98 94 98 74 Z' fill='url(#rs_fork)' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    # 叉间能量星核
    emit(f, "<circle cx='120' cy='50' r='10' fill='#e9d5ff' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<circle cx='120' cy='50' r='5' fill='#ffffff'/>")
    emit(f, "<circle cx='120' cy='144' r='7' fill='#facc15' stroke='#090d1a' stroke-width='2.4'/>")
    svg_close(f)
}

# 12. charge — 冲锋！！：星光号角与皇室战旗引领三名俯冲仆从猛冲
function draw_charge(    f) {
    f = out_path("charge")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='ch_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#450a0a'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090d1a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='ch_flag' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#dc2626'/>")
    emit(f, "    <stop offset='100%' stop-color='#f59e0b'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ch_bg)'/>")
    # 高速冲锋斜向气流线
    emit(f, "<line x1='8' y1='42' x2='176' y2='42' stroke='#facc15' stroke-width='2.5' opacity='0.5'/>")
    emit(f, "<line x1='24' y1='96' x2='228' y2='96' stroke='#c084fc' stroke-width='3' opacity='0.5'/>")
    emit(f, "<line x1='0' y1='134' x2='190' y2='134' stroke='#f97316' stroke-width='2.5' opacity='0.55'/>")
    # 猎猎作响的皇室战旗
    emit(f, "<line x1='38' y1='18' x2='68' y2='148' stroke='#eab308' stroke-width='4.5' stroke-linecap='round'/>")
    emit(f, "<path d='M40 22 Q92 14 146 30 L126 48 L152 64 Q98 54 48 64 Z' fill='url(#ch_flag)' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='84,32 88,40 96,42 88,44 84,52 80,44 72,42 80,40' fill='#fef08a'/>")
    # 三名化作流光利箭冲锋的星光仆从
    emit(f, "<path d='M92 94 L156 76 L136 104 L112 106 Z' fill='#7c3aed' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='146' cy='84' r='9' fill='#1e1b4b' stroke='#fde047' stroke-width='2.2'/>")
    emit(f, "<polygon points='154,84 176,78 158,92' fill='#facc15'/>")
    emit(f, "<path d='M126 126 L202 104 L182 136 L146 138 Z' fill='#9333ea' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<circle cx='192' cy='112' r='11' fill='#1e1b4b' stroke='#fef08a' stroke-width='2.5'/>")
    emit(f, "<polygon points='202,112 230,104 206,122' fill='#fde047'/>")
    emit(f, "<circle cx='195' cy='111' r='2.5' fill='#fef08a'/>")
    emit(f, "<path d='M148 56 L210 42 L194 64 L168 66 Z' fill='#6d28d9' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<circle cx='202' cy='50' r='8' fill='#1e1b4b' stroke='#fde047' stroke-width='2'/>")
    svg_close(f)
}

# 13. knockout_blow — 决胜一击：星焰金拳重击击碎敌盔，爆溅五颗金星
function draw_knockout_blow(    f) {
    f = out_path("knockout_blow")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='kb_bg' cx='62%' cy='50%' r='68%'>")
    emit(f, "    <stop offset='0%' stop-color='#9a3412'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='kb_fist' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='55%' stop-color='#f59e0b'/>")
    emit(f, "    <stop offset='100%' stop-color='#b45309'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#kb_bg)'/>")
    # 撞击核心爆炸辐射光芒
    emit(f, "<polygon points='146,80 162,28 170,66 218,46 180,80 222,114 172,94 166,136 148,92 122,118' fill='#fde047' opacity='0.85'/>")
    emit(f, "<circle cx='152' cy='80' r='22' fill='#ffffff'/>")
    # 左侧轰出的皇家金甲巨拳
    emit(f, "<path d='M-4 66 L74 56 L78 106 L-4 114 Z' fill='#312e81' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<path d='M70 50 L134 46 L146 60 L146 100 L132 114 L72 110 Z' fill='url(#kb_fist)' stroke='#090d1a' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<line x1='116' y1='50' x2='116' y2='110' stroke='#92400e' stroke-width='3'/>")
    emit(f, "<line x1='116' y1='68' x2='144' y2='68' stroke='#92400e' stroke-width='2.6'/>")
    emit(f, "<line x1='116' y1='88' x2='144' y2='88' stroke='#92400e' stroke-width='2.6'/>")
    # 右侧碎裂的暗铁面具碎片
    emit(f, "<polygon points='168,36 204,26 212,62 184,72' fill='#334155' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<polygon points='184,96 220,92 214,130 176,122' fill='#1e293b' stroke='#090d1a' stroke-width='2.6'/>")
    # 击杀飞溅的 5 颗金星
    emit(f, "<polygon points='176,16 179,23 186,25 179,27 176,34 173,27 166,25 173,23' fill='#fef08a' stroke='#090d1a' stroke-width='1.4'/>")
    emit(f, "<polygon points='222,30 225,36 232,38 225,40 222,46 219,40 212,38 219,36' fill='#facc15' stroke='#090d1a' stroke-width='1.4'/>")
    emit(f, "<polygon points='224,76 227,82 234,84 227,86 224,92 221,86 214,84 221,82' fill='#fef9c3' stroke='#090d1a' stroke-width='1.4'/>")
    emit(f, "<polygon points='216,132 219,138 226,140 219,142 216,148 213,142 206,140 213,138' fill='#facc15' stroke='#090d1a' stroke-width='1.4'/>")
    emit(f, "<polygon points='156,134 159,140 166,142 159,144 156,150 153,144 146,142 153,140' fill='#fef08a' stroke='#090d1a' stroke-width='1.4'/>")
    svg_close(f)
}

# 14. pillar_of_creation — 创世之柱：宏伟星云三巨柱矗立，柱顶诞生炽亮新星
function draw_pillar_of_creation(    f) {
    f = out_path("pillar_of_creation")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='poc_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0c4a6e'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='poc_col' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#f59e0b'/>")
    emit(f, "    <stop offset='40%' stop-color='#7c3aed'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e1b4b'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#poc_bg)'/>")
    # 远景星云光穹
    emit(f, "<path d='M16 140 Q120 -6 224 140' fill='none' stroke='#38bdf8' stroke-width='3' opacity='0.5'/>")
    # 三座雄伟创世星云巨柱
    emit(f, "<path d='M36 160 L44 68 C46 52 62 46 72 56 C82 44 96 52 94 74 L104 160 Z' fill='url(#poc_col)' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<path d='M88 160 L102 36 C106 18 128 16 136 30 C146 22 156 34 152 54 L164 160 Z' fill='url(#poc_col)' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<path d='M154 160 L166 76 C170 60 192 58 198 74 L212 160 Z' fill='url(#poc_col)' stroke='#090d1a' stroke-width='2.8'/>")
    # 柱缘金色光照高光边
    emit(f, "<path d='M104 42 C110 24 128 22 136 34' fill='none' stroke='#fef08a' stroke-width='3.5' stroke-linecap='round'/>")
    emit(f, "<path d='M48 64 C52 52 66 50 74 58' fill='none' stroke='#fde047' stroke-width='2.8' stroke-linecap='round'/>")
    emit(f, "<path d='M170 72 C176 62 190 62 196 74' fill='none' stroke='#fde047' stroke-width='2.8' stroke-linecap='round'/>")
    # 柱顶诞生的新星与飞升星辉
    emit(f, "<polygon points='122,10 125,22 137,25 125,28 122,40 119,28 107,25 119,22' fill='#ffffff'/>")
    emit(f, "<circle cx='66' cy='46' r='5' fill='#fef08a'/>")
    emit(f, "<circle cx='184' cy='58' r='4.5' fill='#bae6fd'/>")
    emit(f, "<circle cx='24' cy='32' r='2.5' fill='#ffffff'/>")
    emit(f, "<circle cx='212' cy='28' r='2.5' fill='#fde047'/>")
    svg_close(f)
}

# 15. genesis — 创世纪：悬浮翻开的黄金星典圣书，书页涌出螺旋星云与双星
function draw_genesis(    f) {
    f = out_path("genesis")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='gn_bg' cx='50%' cy='42%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4338ca'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#060714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='gn_glow' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='40%' stop-color='#fde047' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='100%' stop-color='#f59e0b' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#gn_bg)'/>")
    # 从书心升腾的创世螺旋星云
    emit(f, "<circle cx='120' cy='62' r='54' fill='url(#gn_glow)'/>")
    emit(f, "<path d='M120 88 C74 78 66 36 108 22 C148 10 184 36 164 66 C148 88 106 82 102 58 C100 42 124 34 134 46' fill='none' stroke='#fef08a' stroke-width='3.2' stroke-linecap='round'/>")
    emit(f, "<path d='M120 86 C164 78 176 38 134 22' fill='none' stroke='#38bdf8' stroke-width='2.4' stroke-linecap='round' opacity='0.8'/>")
    # 翻开的圣典书封与书页
    emit(f, "<polygon points='30,118 120,136 210,118 194,104 120,116 46,104' fill='#92400e' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<path d='M42 108 Q82 94 120 118 Q158 94 198 108 L192 122 Q156 108 120 132 Q84 108 48 122 Z' fill='#fef9c3' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<line x1='120' y1='116' x2='120' y2='134' stroke='#b45309' stroke-width='2.5'/>")
    # 创世诞生的两颗硕大恒星
    emit(f, "<polygon points='84,26 88,36 98,40 88,44 84,54 80,44 70,40 80,36' fill='#ffffff' stroke='#090d1a' stroke-width='1.5'/>")
    emit(f, "<polygon points='158,28 162,38 172,42 162,46 158,56 154,46 144,42 154,38' fill='#fef08a' stroke='#090d1a' stroke-width='1.5'/>")
    emit(f, "<circle cx='120' cy='58' r='9' fill='#ffffff'/>")
    svg_close(f)
}

# 16. sword_sage — 剑圣：白金斗篷剑圣矗立，背后扇形悬浮五柄星光王剑
function draw_sword_sage(    f) {
    f = out_path("sword_sage")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='sw_bg' cx='50%' cy='48%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#1d4ed8'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#030712'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='sw_blade' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='55%' stop-color='#fde047'/>")
    emit(f, "    <stop offset='100%' stop-color='#d97706'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#sw_bg)'/>")
    # 背后光轮
    emit(f, "<circle cx='120' cy='86' r='56' fill='none' stroke='#facc15' stroke-width='2.4' opacity='0.65'/>")
    # 扇形悬浮的 5 把虚影君王之剑
    emit(f, "<g stroke='#090d1a' stroke-width='2' stroke-linejoin='round'>")
    emit(f, "  <polygon points='120,8 126,56 120,66 114,56' fill='url(#sw_blade)'/>")
    emit(f, "  <polygon points='66,22 92,64 88,74 78,68' fill='url(#sw_blade)'/>")
    emit(f, "  <polygon points='174,22 162,68 152,74 148,64' fill='url(#sw_blade)'/>")
    emit(f, "  <polygon points='28,58 76,84 74,94 62,92' fill='url(#sw_blade)'/>")
    emit(f, "  <polygon points='212,58 178,92 166,94 164,84' fill='url(#sw_blade)'/>")
    emit(f, "</g>")
    # 剑圣高挑披风剪影（立于居中）
    emit(f, "<path d='M92 160 L102 92 L120 82 L138 92 L148 160 Z' fill='#1e293b' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<path d='M104 94 L120 112 L136 94 L142 158 L98 158 Z' fill='#e2e8f0' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<line x1='120' y1='96' x2='120' y2='156' stroke='#f59e0b' stroke-width='3'/>")
    # 头部与星冕
    emit(f, "<circle cx='120' cy='72' r='11' fill='#0f172a' stroke='#facc15' stroke-width='2.2'/>")
    emit(f, "<polygon points='108,65 112,54 120,61 128,54 132,65' fill='#facc15' stroke='#090d1a' stroke-width='1.8'/>")
    svg_close(f)
}

# 17. manifest_authority — 君权自授：双手于星穹中托举皇冠自冕，光盾环护
function draw_manifest_authority(    f) {
    f = out_path("manifest_authority")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ma_bg' cx='50%' cy='44%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#713f12'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='ma_crown' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef9c3'/>")
    emit(f, "    <stop offset='60%' stop-color='#facc15'/>")
    emit(f, "    <stop offset='100%' stop-color='#b45309'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ma_bg)'/>")
    # 圣光盾环
    emit(f, "<circle cx='120' cy='80' r='64' fill='none' stroke='#facc15' stroke-width='3' opacity='0.5'/>")
    emit(f, "<circle cx='120' cy='80' r='50' fill='#fde047' opacity='0.14'/>")
    # 左侧与右侧高举托冠的皇家之手
    emit(f, "<path d='M14 148 L56 102 L72 72 L84 74 L74 96 L88 92 L90 102 L68 118 L46 158 Z' fill='#e2e8f0' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<path d='M226 148 L184 102 L168 72 L156 74 L166 96 L152 92 L150 102 L172 118 L194 158 Z' fill='#e2e8f0' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    # 正中下落的威严星冠
    emit(f, "<polygon points='76,82 82,36 102,58 120,26 138,58 158,36 164,82' fill='url(#ma_crown)' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<rect x='74' y='78' width='92' height='14' rx='4' fill='#d97706' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<polygon points='120,42 126,56 120,66 114,56' fill='#38bdf8' stroke='#090d1a' stroke-width='1.8'/>")
    # 下方王者额首轮廓
    emit(f, "<path d='M92 160 C92 126 104 112 120 112 C136 112 148 126 148 160 Z' fill='#1e293b' stroke='#facc15' stroke-width='2.6'/>")
    # 放射星光
    emit(f, "<line x1='120' y1='6' x2='120' y2='20' stroke='#fef08a' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<line x1='80' y1='14' x2='90' y2='26' stroke='#fef08a' stroke-width='2.5' stroke-linecap='round'/>")
    emit(f, "<line x1='160' y1='14' x2='150' y2='26' stroke='#fef08a' stroke-width='2.5' stroke-linecap='round'/>")
    svg_close(f)
}

# 18. terraforming — 地形改造：行星弧面在金色星力下隆起山峦与炽热光脉
function draw_terraforming(    f) {
    f = out_path("terraforming")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='tf_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='60%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#312e81'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='tf_land' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#f97316'/>")
    emit(f, "    <stop offset='50%' stop-color='#7c2d12'/>")
    emit(f, "    <stop offset='100%' stop-color='#1c1917'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#tf_bg)'/>")
    # 大气能量弧
    emit(f, "<path d='M-10 116 Q120 44 250 116' fill='none' stroke='#38bdf8' stroke-width='6' opacity='0.45'/>")
    # 星球弧形地壳
    emit(f, "<path d='M-10 128 Q120 74 250 128 L250 164 L-10 164 Z' fill='url(#tf_land)' stroke='#090d1a' stroke-width='3'/>")
    # 正在被星能拔地抬升的新生晶山板块
    emit(f, "<polygon points='76,104 118,34 156,96 138,112 94,114' fill='#d97706' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='118,34 134,88 94,114' fill='#facc15' opacity='0.65'/>")
    emit(f, "<polygon points='34,118 60,72 86,112' fill='#9a3412' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='154,110 184,66 212,118' fill='#b45309' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    # 炽热生命能量脉络与升腾光带
    emit(f, "<path d='M24 148 Q84 120 118 134 T214 144' fill='none' stroke='#fef08a' stroke-width='3.5' stroke-linecap='round'/>")
    emit(f, "<line x1='118' y1='6' x2='118' y2='28' stroke='#fde047' stroke-width='3.5' stroke-linecap='round'/>")
    emit(f, "<line x1='84' y1='22' x2='96' y2='42' stroke='#38bdf8' stroke-width='2.5' stroke-linecap='round'/>")
    emit(f, "<line x1='152' y1='22' x2='140' y2='42' stroke='#38bdf8' stroke-width='2.5' stroke-linecap='round'/>")
    emit(f, "<circle cx='46' cy='38' r='3' fill='#fef08a'/>")
    emit(f, "<circle cx='196' cy='34' r='3.5' fill='#bae6fd'/>")
    svg_close(f)
}

# 19. big_bang — 大爆炸：宇宙初生奇点剧烈放射爆裂，星环与万物齐涌
function draw_big_bang(    f) {
    f = out_path("big_bang")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='bb_bg' cx='50%' cy='50%' r='72%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='20%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='46%' stop-color='#f97316'/>")
    emit(f, "    <stop offset='74%' stop-color='#581c87'/>")
    emit(f, "    <stop offset='100%' stop-color='#05040d'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#bb_bg)'/>")
    # 放射状暴胀光束（全向 12 方向）
    emit(f, "<polygon points='120,80 106,0 134,0' fill='#fef9c3' opacity='0.7'/>")
    emit(f, "<polygon points='120,80 240,6 240,34' fill='#fde047' opacity='0.6'/>")
    emit(f, "<polygon points='120,80 240,68 240,94' fill='#fb923c' opacity='0.65'/>")
    emit(f, "<polygon points='120,80 240,128 240,154' fill='#c084fc' opacity='0.6'/>")
    emit(f, "<polygon points='120,80 106,160 134,160' fill='#fef9c3' opacity='0.7'/>")
    emit(f, "<polygon points='120,80 0,128 0,154' fill='#38bdf8' opacity='0.6'/>")
    emit(f, "<polygon points='120,80 0,66 0,94' fill='#fb923c' opacity='0.65'/>")
    emit(f, "<polygon points='120,80 0,8 0,34' fill='#fde047' opacity='0.6'/>")
    # 膨胀宇宙冲击波双环
    emit(f, "<ellipse cx='120' cy='80' rx='88' ry='48' transform='rotate(-14 120 80)' fill='none' stroke='#fef08a' stroke-width='3' opacity='0.8'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='54' ry='54' fill='none' stroke='#ffffff' stroke-width='2.5' opacity='0.85'/>")
    # 初生核心奇点
    emit(f, "<circle cx='120' cy='80' r='22' fill='#ffffff'/>")
    # 抛射出的新生天体与火花
    emit(f, "<circle cx='52' cy='40' r='6' fill='#38bdf8' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<circle cx='190' cy='46' r='5.5' fill='#facc15' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<circle cx='184' cy='124' r='6.5' fill='#e879f9' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<circle cx='58' cy='122' r='5' fill='#fb923c' stroke='#090d1a' stroke-width='1.8'/>")
    svg_close(f)
}

# 20. celestial_might — 天穹之力：三道宏伟星雷天柱从云穹笔直劈落裂谷
function draw_celestial_might(    f) {
    f = out_path("celestial_might")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='cm_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#090d1a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='cm_pillar' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='55%' stop-color='#fde047'/>")
    emit(f, "    <stop offset='100%' stop-color='#f59e0b'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#cm_bg)'/>")
    # 顶部厚重星穹雷云
    emit(f, "<path d='M0 0 L240 0 L240 34 Q206 48 176 34 Q146 50 120 34 Q90 50 60 34 Q28 48 0 34 Z' fill='#1e1b4b' stroke='#090d1a' stroke-width='2.5'/>")
    # 三道天穹光柱（对应 3 次连击）
    emit(f, "<polygon points='46,24 66,24 72,138 40,138' fill='url(#cm_pillar)' opacity='0.88'/>")
    emit(f, "<polygon points='108,18 132,18 140,144 100,144' fill='url(#cm_pillar)'/>")
    emit(f, "<polygon points='174,24 194,24 200,138 168,138' fill='url(#cm_pillar)' opacity='0.88'/>")
    # 光柱内部白炽芯线
    emit(f, "<line x1='56' y1='26' x2='56' y2='136' stroke='#ffffff' stroke-width='5'/>")
    emit(f, "<line x1='120' y1='20' x2='120' y2='142' stroke='#ffffff' stroke-width='7'/>")
    emit(f, "<line x1='184' y1='26' x2='184' y2='136' stroke='#ffffff' stroke-width='5'/>")
    # 地面三处爆裂光圈与飞溅雷弧
    emit(f, "<ellipse cx='56' cy='138' rx='26' ry='8' fill='#fef08a' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<ellipse cx='120' cy='144' rx='34' ry='10' fill='#ffffff' stroke='#f59e0b' stroke-width='2.5'/>")
    emit(f, "<ellipse cx='184' cy='138' rx='26' ry='8' fill='#fef08a' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polyline points='38,94 46,78 40,62' fill='none' stroke='#38bdf8' stroke-width='2.5'/>")
    emit(f, "<polyline points='202,94 194,76 200,60' fill='none' stroke='#38bdf8' stroke-width='2.5'/>")
    svg_close(f)
}

# 21. heavenly_drill — 天际钻头：螺旋镀金星钢巨钻旋转刺破云霄与星环
function draw_heavenly_drill(    f) {
    f = out_path("heavenly_drill")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='hd_bg' x1='0%' y1='100%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#0284c7'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='hd_metal' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef9c3'/>")
    emit(f, "    <stop offset='50%' stop-color='#f59e0b'/>")
    emit(f, "    <stop offset='100%' stop-color='#78350f'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#hd_bg)'/>")
    # 旋转气流螺旋环
    emit(f, "<ellipse cx='146' cy='62' rx='54' ry='18' transform='rotate(-38 146 62)' fill='none' stroke='#7dd3fc' stroke-width='3' opacity='0.7'/>")
    emit(f, "<ellipse cx='106' cy='96' rx='70' ry='22' transform='rotate(-38 106 96)' fill='none' stroke='#facc15' stroke-width='3.5' opacity='0.65'/>")
    # 尾部喷射烈焰
    emit(f, "<polygon points='10,156 54,104 82,134 26,160' fill='#f97316' opacity='0.85'/>")
    emit(f, "<polygon points='26,154 60,114 74,128 38,156' fill='#fef08a'/>")
    # 巨型锥形钻头主体（斜向右上方刺破苍穹）
    emit(f, "<polygon points='214,16 116,136 52,82' fill='url(#hd_metal)' stroke='#090d1a' stroke-width='3.2' stroke-linejoin='round'/>")
    # 螺旋切削刃槽线
    emit(f, "<path d='M70 68 Q106 86 130 118' fill='none' stroke='#090d1a' stroke-width='4.2' stroke-linecap='round'/>")
    emit(f, "<path d='M98 52 Q128 70 150 96' fill='none' stroke='#090d1a' stroke-width='3.8' stroke-linecap='round'/>")
    emit(f, "<path d='M128 38 Q152 52 170 72' fill='none' stroke='#090d1a' stroke-width='3.4' stroke-linecap='round'/>")
    emit(f, "<path d='M160 28 Q176 38 188 50' fill='none' stroke='#090d1a' stroke-width='3' stroke-linecap='round'/>")
    # 螺旋高光刃脊
    emit(f, "<path d='M78 64 Q112 80 134 110' fill='none' stroke='#fef9c3' stroke-width='2.4' stroke-linecap='round'/>")
    emit(f, "<path d='M106 48 Q134 64 154 88' fill='none' stroke='#fef9c3' stroke-width='2.2' stroke-linecap='round'/>")
    # 钻尖破空星芒
    emit(f, "<polygon points='214,6 217,14 226,16 217,19 214,28 211,19 202,16 211,14' fill='#ffffff'/>")
    svg_close(f)
}

# 22. solar_strike — 太阳打击：炽烈太阳本体化作斜斩剑弧，拖曳日珥火舌
function draw_solar_strike(    f) {
    f = out_path("solar_strike")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='sol_bg' cx='72%' cy='28%' r='75%'>")
    emit(f, "    <stop offset='0%' stop-color='#b45309'/>")
    emit(f, "    <stop offset='50%' stop-color='#2e1065'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='sol_orb' cx='45%' cy='45%' r='55%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='40%' stop-color='#fde047'/>")
    emit(f, "    <stop offset='100%' stop-color='#ea580c'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#sol_bg)'/>")
    # 右上燃烧烈日
    emit(f, "<circle cx='182' cy='40' r='34' fill='#f97316' opacity='0.35'/>")
    emit(f, "<circle cx='182' cy='40' r='22' fill='url(#sol_orb)' stroke='#090d1a' stroke-width='2.4'/>")
    # 太阳日珥光刺
    emit(f, "<polygon points='182,4 186,16 178,16' fill='#fde047'/>")
    emit(f, "<polygon points='218,40 206,44 206,36' fill='#fde047'/>")
    emit(f, "<polygon points='208,16 200,26 196,20' fill='#fb923c'/>")
    # 从烈日横扫而下的炽金大弧斩击
    emit(f, "<path d='M168 38 C118 28 54 68 18 140 C68 118 124 94 176 58 Z' fill='#ea580c' opacity='0.78'/>")
    emit(f, "<path d='M172 40 C124 38 66 78 24 138 C76 112 128 86 174 52 Z' fill='#facc15' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<path d='M166 44 C122 50 74 86 38 130' fill='none' stroke='#ffffff' stroke-width='4.5' stroke-linecap='round'/>")
    # 飞溅的太阳星火与十字耀斑
    emit(f, "<polygon points='58,108 62,118 72,122 62,126 58,136 54,126 44,122 54,118' fill='#fef08a'/>")
    emit(f, "<circle cx='120' cy='102' r='4' fill='#fde047'/>")
    emit(f, "<circle cx='88' cy='54' r='3.5' fill='#fb923c'/>")
    svg_close(f)
}

# 23. make_it_so — 如此甚好：王者修长指尖优雅响指，迸发星爆与三枚环绕符牌
function draw_make_it_so(    f) {
    f = out_path("make_it_so")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='mis_bg' cx='54%' cy='46%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#3730a3'/>")
    emit(f, "    <stop offset='60%' stop-color='#111827'/>")
    emit(f, "    <stop offset='100%' stop-color='#030712'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#mis_bg)'/>")
    # 响指迸发的双层涟漪光圈
    emit(f, "<circle cx='128' cy='52' r='44' fill='none' stroke='#fde047' stroke-width='2.5' opacity='0.65'/>")
    emit(f, "<circle cx='128' cy='52' r='28' fill='#fef08a' opacity='0.22'/>")
    # 周围悬浮的三枚星光技能卡剪影
    emit(f, "<rect x='26' y='28' width='28' height='40' rx='3' transform='rotate(-16 40 48)' fill='#1e3a8a' stroke='#facc15' stroke-width='2.2'/>")
    emit(f, "<rect x='184' y='26' width='28' height='40' rx='3' transform='rotate(18 198 46)' fill='#312e81' stroke='#38bdf8' stroke-width='2.2'/>")
    emit(f, "<rect x='176' y='96' width='26' height='36' rx='3' transform='rotate(-10 189 114)' fill='#4c1d95' stroke='#c084fc' stroke-width='2.2'/>")
    # 优雅打响指的皇室白金手套手部特写
    emit(f, "<path d='M62 160 L82 114 L92 86 L108 82 L120 64 L132 70 L122 92 L144 82 L150 92 L130 106 L142 108 L138 118 L116 124 L104 160 Z' fill='#f8fafc' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<path d='M104 82 L122 52 L134 56 L124 84 Z' fill='#e2e8f0' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='66,136 112,136 106,160 60,160' fill='#eab308' stroke='#090d1a' stroke-width='2.6'/>")
    # 指尖响指星芒爆发
    emit(f, "<polygon points='128,24 133,44 154,50 133,56 128,76 123,56 102,50 123,44' fill='#ffffff' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<circle cx='128' cy='50' r='5' fill='#facc15'/>")
    svg_close(f)
}

# 24. cosmic_indifference — 宇宙冷漠：冰冷银蓝星雕巨面俯瞰尘埃，静谧护环环绕
function draw_cosmic_indifference(    f) {
    f = out_path("cosmic_indifference")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='ci_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#020617'/>")
    emit(f, "    <stop offset='60%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e293b'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='ci_face' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#cbd5e1'/>")
    emit(f, "    <stop offset='55%' stop-color='#64748b'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e293b'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ci_bg)'/>")
    # 冰冷星盘同心护环
    emit(f, "<circle cx='120' cy='76' r='64' fill='none' stroke='#475569' stroke-width='2.4'/>")
    emit(f, "<circle cx='120' cy='76' r='52' fill='none' stroke='#38bdf8' stroke-width='1.8' opacity='0.6'/>")
    # 肃穆无表情的星辰石雕面具巨脸
    emit(f, "<path d='M84 26 L156 26 L162 84 C162 118 140 138 120 144 C100 138 78 118 78 84 Z' fill='url(#ci_face)' stroke='#090d1a' stroke-width='3.2' stroke-linejoin='round'/>")
    # 额间冷月印记与中轴鼻梁
    emit(f, "<polygon points='120,34 126,46 120,58 114,46' fill='#38bdf8' stroke='#090d1a' stroke-width='1.6'/>")
    emit(f, "<path d='M120 62 L114 98 L126 98 Z' fill='#334155' stroke='#090d1a' stroke-width='2'/>")
    # 淡漠半阖双眼（散发冰蓝寒光）
    emit(f, "<polygon points='88,70 110,74 106,82 92,80' fill='#0f172a' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='152,70 130,74 134,82 148,80' fill='#0f172a' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<ellipse cx='99' cy='76' rx='5' ry='2.4' fill='#7dd3fc'/>")
    emit(f, "<ellipse cx='141' cy='76' rx='5' ry='2.4' fill='#7dd3fc'/>")
    # 平直冷漠双唇
    emit(f, "<line x1='106' y1='116' x2='134' y2='116' stroke='#090d1a' stroke-width='3' stroke-linecap='round'/>")
    # 两侧细小星辰尘埃
    emit(f, "<circle cx='34' cy='44' r='2.5' fill='#94a3b8'/>")
    emit(f, "<circle cx='204' cy='52' r='3' fill='#7dd3fc'/>")
    emit(f, "<circle cx='42' cy='122' r='2.5' fill='#e2e8f0'/>")
    emit(f, "<circle cx='198' cy='116' r='2.5' fill='#94a3b8'/>")
    svg_close(f)
}

# 25. the_sealed_throne — 封印王座：高背黑曜石金饰王座被交叉金链封印于星坛
function draw_the_sealed_throne(    f) {
    f = out_path("the_sealed_throne")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='st_bg' cx='50%' cy='42%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4c1d95'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#06040f'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='st_stone' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#475569'/>")
    emit(f, "    <stop offset='100%' stop-color='#0f172a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#st_bg)'/>")
    # 王座背后巨大星盘光环
    emit(f, "<circle cx='120' cy='62' r='54' fill='none' stroke='#eab308' stroke-width='2.6' opacity='0.55'/>")
    # 高台基座
    emit(f, "<polygon points='46,160 66,132 174,132 194,160' fill='#1e293b' stroke='#090d1a' stroke-width='2.8'/>")
    # 宏伟高背黑曜石王座
    emit(f, "<polygon points='84,132 90,26 120,12 150,26 156,132' fill='url(#st_stone)' stroke='#facc15' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<rect x='74' y='90' width='16' height='42' rx='2' fill='#334155' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<rect x='150' y='90' width='16' height='42' rx='2' fill='#334155' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<rect x='84' y='108' width='72' height='16' fill='#7c3aed' stroke='#090d1a' stroke-width='2.4'/>")
    # 王座浮雕星辉
    emit(f, "<polygon points='120,34 126,50 142,56 126,62 120,78 114,62 98,56 114,50' fill='#fde047'/>")
    # 交叉封印金色锁链
    emit(f, "<line x1='30' y1='42' x2='210' y2='130' stroke='#facc15' stroke-width='5' stroke-linecap='round'/>")
    emit(f, "<line x1='210' y1='42' x2='30' y2='130' stroke='#facc15' stroke-width='5' stroke-linecap='round'/>")
    emit(f, "<line x1='30' y1='42' x2='210' y2='130' stroke='#92400e' stroke-width='2'/>")
    emit(f, "<line x1='210' y1='42' x2='30' y2='130' stroke='#92400e' stroke-width='2'/>")
    # 中央封印星锁徽章
    emit(f, "<circle cx='120' cy='86' r='16' fill='#b45309' stroke='#fef08a' stroke-width='3'/>")
    emit(f, "<polygon points='120,76 124,84 132,86 124,88 120,96 116,88 108,86 116,84' fill='#ffffff'/>")
    svg_close(f)
}

# 26. venerate — 崇拜：星界信徒剪影仰首跪拜，高举双手朝向天顶双子金星
function draw_venerate(    f) {
    f = out_path("venerate")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='vn_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='55%' stop-color='#312e81'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <radialGradient id='vn_halo' cx='50%' cy='28%' r='52%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a' stop-opacity='0.65'/>")
    emit(f, "    <stop offset='100%' stop-color='#f59e0b' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#vn_bg)'/>")
    emit(f, "<circle cx='120' cy='46' r='68' fill='url(#vn_halo)'/>")
    # 天顶两颗硕大双子星（呼应获得 2 颗星星）
    emit(f, "<polygon points='92,16 97,32 113,37 97,42 92,58 87,42 71,37 87,32' fill='#fef08a' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='148,16 153,32 169,37 153,42 148,58 143,42 127,37 143,32' fill='#facc15' stroke='#090d1a' stroke-width='1.8'/>")
    # 圣殿高台与三名仰首崇拜的披袍信徒
    emit(f, "<rect x='0' y='136' width='240' height='24' fill='#0f172a' stroke='#090d1a' stroke-width='2'/>")
    # 中央高举双手祈祷的主信徒
    emit(f, "<path d='M94 148 L104 102 L86 78 L96 74 L112 96 L128 96 L144 74 L154 78 L136 102 L146 148 Z' fill='#1e1b4b' stroke='#facc15' stroke-width='2.2' stroke-linejoin='round'/>")
    emit(f, "<circle cx='120' cy='86' r='9' fill='#0f172a' stroke='#facc15' stroke-width='2'/>")
    # 左侧跪拜信徒
    emit(f, "<path d='M28 148 L38 112 L62 96 L68 104 L54 118 L66 148 Z' fill='#1e1b4b' stroke='#94a3b8' stroke-width='2' stroke-linejoin='round'/>")
    emit(f, "<circle cx='50' cy='102' r='7.5' fill='#0f172a' stroke='#94a3b8' stroke-width='1.8'/>")
    # 右侧跪拜信徒
    emit(f, "<path d='M212 148 L202 112 L178 96 L172 104 L186 118 L174 148 Z' fill='#1e1b4b' stroke='#94a3b8' stroke-width='2' stroke-linejoin='round'/>")
    emit(f, "<circle cx='190' cy='102' r='7.5' fill='#0f172a' stroke='#94a3b8' stroke-width='1.8'/>")
    # 上升的金色虔诚光点
    emit(f, "<circle cx='120' cy='66' r='3.5' fill='#fef9c3'/>")
    emit(f, "<circle cx='78' cy='76' r='2.8' fill='#fde047'/>")
    emit(f, "<circle cx='162' cy='76' r='2.8' fill='#fde047'/>")
    svg_close(f)
}

# 27. guiding_star — 引导之星：极亮北极星高悬投下星轨航标，引导星舟航行
function draw_guiding_star(    f) {
    f = out_path("guiding_star")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='gs_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#020617'/>")
    emit(f, "    <stop offset='50%' stop-color='#0c4a6e'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e3a8a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#gs_bg)'/>")
    # 星海波浪与导航罗盘弧线
    emit(f, "<path d='M0 132 Q60 116 120 132 T240 128 L240 160 L0 160 Z' fill='#0f172a' stroke='#38bdf8' stroke-width='2'/>")
    emit(f, "<path d='M36 122 Q112 96 184 36' fill='none' stroke='#fef08a' stroke-width='3' stroke-linecap='round' opacity='0.85'/>")
    emit(f, "<path d='M52 134 Q124 106 184 36' fill='none' stroke='#7dd3fc' stroke-width='2' stroke-linecap='round' opacity='0.6'/>")
    # 右上角巨大北极星罗盘星芒
    emit(f, "<circle cx='184' cy='36' r='28' fill='#fde047' opacity='0.22'/>")
    emit(f, "<polygon points='184,4 190,28 216,36 190,44 184,68 178,44 152,36 178,28' fill='#fef08a' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='166,18 184,32 202,18 188,36 202,54 184,40 166,54 180,36' fill='#ffffff'/>")
    # 左下航行向北极星的优雅星舟剪影
    emit(f, "<path d='M26 116 L84 116 L72 132 L36 132 Z' fill='#eab308' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='54,114 54,74 82,108' fill='#e0f2fe' stroke='#090d1a' stroke-width='2.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='50,114 50,84 30,110' fill='#7dd3fc' stroke='#090d1a' stroke-width='2.2' stroke-linejoin='round'/>")
    # 沿途星标点
    emit(f, "<circle cx='116' cy='86' r='3.5' fill='#fef08a'/>")
    emit(f, "<circle cx='146' cy='64' r='4' fill='#ffffff'/>")
    svg_close(f)
}

# 28. comet — 彗星：冰蓝炽白巨彗从右上呼啸俯冲，双层离子尾与尘埃尾划破深空
function draw_comet(    f) {
    f = out_path("comet")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='cm2_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#020617'/>")
    emit(f, "    <stop offset='60%' stop-color='#172554'/>")
    emit(f, "    <stop offset='100%' stop-color='#0c4a6e'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='cm2_tail1' x1='0%' y1='100%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#e0f2fe'/>")
    emit(f, "    <stop offset='45%' stop-color='#38bdf8' stop-opacity='0.8'/>")
    emit(f, "    <stop offset='100%' stop-color='#1d4ed8' stop-opacity='0'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='cm2_tail2' x1='0%' y1='100%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='50%' stop-color='#f59e0b' stop-opacity='0.65'/>")
    emit(f, "    <stop offset='100%' stop-color='#f59e0b' stop-opacity='0'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#cm2_bg)'/>")
    # 笔直冰蓝离子尾
    emit(f, "<polygon points='54,104 222,0 240,24 72,126' fill='url(#cm2_tail1)'/>")
    # 微弯金橙尘埃尾
    emit(f, "<path d='M58 112 Q142 74 236 52 L240 76 Q146 98 68 128 Z' fill='url(#cm2_tail2)'/>")
    # 彗发外层光晕与冲击弓波
    emit(f, "<path d='M36 92 C24 114 42 142 72 134' fill='none' stroke='#bae6fd' stroke-width='4' stroke-linecap='round'/>")
    emit(f, "<circle cx='60' cy='114' r='26' fill='#38bdf8' opacity='0.35'/>")
    # 冰岩彗核主体
    emit(f, "<polygon points='46,102 64,94 78,108 74,126 54,132 42,118' fill='#e0f2fe' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='52,106 64,100 72,112 62,124 50,118' fill='#ffffff'/>")
    # 沿尾脱落的冰晶碎块
    emit(f, "<polygon points='118,74 128,70 124,80' fill='#bae6fd'/>")
    emit(f, "<polygon points='156,56 168,52 162,62' fill='#fde047'/>")
    emit(f, "<circle cx='30' cy='38' r='2.5' fill='#ffffff'/>")
    emit(f, "<circle cx='186' cy='128' r='2.5' fill='#7dd3fc'/>")
    svg_close(f)
}

# 29. summon_forth — 征召上前：华丽金色星穹传送门洞开，君王之剑破空飞出
function draw_summon_forth(    f) {
    f = out_path("summon_forth")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='sf_bg' cx='38%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4c1d95'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#060714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='sf_portal' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='40%' stop-color='#fde047'/>")
    emit(f, "    <stop offset='80%' stop-color='#a855f7'/>")
    emit(f, "    <stop offset='100%' stop-color='#3b0764'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#sf_bg)'/>")
    # 左侧竖椭圆金色星际传送门
    emit(f, "<ellipse cx='74' cy='80' rx='46' ry='64' fill='none' stroke='#facc15' stroke-width='4'/>")
    emit(f, "<ellipse cx='74' cy='80' rx='36' ry='54' fill='url(#sf_portal)' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<ellipse cx='74' cy='80' rx='22' ry='36' fill='none' stroke='#ffffff' stroke-width='2.2' opacity='0.8'/>")
    # 传送门喷涌的空间波纹
    emit(f, "<path d='M104 42 Q128 80 104 118' fill='none' stroke='#fde047' stroke-width='3' stroke-linecap='round'/>")
    # 破门而出的巨型君王之剑（向右疾飞）
    emit(f, "<polygon points='72,72 94,72 94,88 72,88' fill='#78350f' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='92,54 106,66 106,94 92,106 86,80' fill='#eab308' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='104,68 224,80 104,92' fill='#fef08a' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='104,68 224,80 104,80' fill='#ffffff'/>")
    emit(f, "<line x1='112' y1='80' x2='196' y2='80' stroke='#d97706' stroke-width='2.4'/>")
    # 剑锋拖曳空间星火
    emit(f, "<line x1='132' y1='52' x2='208' y2='52' stroke='#c084fc' stroke-width='2.5' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<line x1='144' y1='108' x2='214' y2='108' stroke='#fde047' stroke-width='2.5' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<circle cx='226' cy='80' r='5' fill='#ffffff'/>")
    svg_close(f)
}

# 30. conqueror — 征服者：赤红披风君王单脚踏破敌盾，高举烈焰双倍重剑
function draw_conqueror(    f) {
    f = out_path("conqueror")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='cq_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#7f1d1d'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='cq_cape' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#dc2626'/>")
    emit(f, "    <stop offset='100%' stop-color='#7f1d1d'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#cq_bg)'/>")
    # 背后熊熊双倍烈焰光翼
    emit(f, "<path d='M120 120 C76 92 60 44 106 16 C98 46 112 64 120 76 C128 64 142 46 134 16 C180 44 164 92 120 120 Z' fill='#f97316' opacity='0.55'/>")
    # 猎猎飘扬的赤红披风
    emit(f, "<path d='M98 70 L28 96 L42 146 L108 128 Z' fill='url(#cq_cape)' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    # 脚下破碎的敌军圆盾与荒土
    emit(f, "<path d='M52 148 Q120 126 188 148 L194 160 L46 160 Z' fill='#334155' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<polyline points='116,136 124,148 118,160' fill='none' stroke='#090d1a' stroke-width='3'/>")
    # 征服者威武剪影（单膝抬起踩盾）
    emit(f, "<polygon points='96,68 134,68 128,112 102,112' fill='#1e293b' stroke='#facc15' stroke-width='2.4'/>")
    emit(f, "<polygon points='102,112 114,112 104,154 90,154' fill='#0f172a' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='118,112 132,112 146,134 134,142 120,126' fill='#0f172a' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='115' cy='54' r='10' fill='#0f172a' stroke='#facc15' stroke-width='2.2'/>")
    emit(f, "<polygon points='104,48 108,36 115,43 122,36 126,48' fill='#facc15' stroke='#090d1a' stroke-width='1.8'/>")
    # 右手高举燃烧炽金巨剑
    emit(f, "<polygon points='136,76 154,58 162,64 144,84' fill='#eab308' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<polygon points='154,56 208,10 170,66' fill='#fef08a' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<path d='M166 46 Q188 18 214 8 Q196 36 174 58 Z' fill='#f97316' opacity='0.7'/>")
    svg_close(f)
}

# 31. glimmer — 微光：深邃幽蓝夜雾中莹润星珠柔亮浮起，微照三张星牌
function draw_glimmer(    f) {
    f = out_path("glimmer")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='gl_bg' cx='50%' cy='50%' r='65%'>")
    emit(f, "    <stop offset='0%' stop-color='#155e75'/>")
    emit(f, "    <stop offset='52%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#020617'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='gl_orb' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='38%' stop-color='#a5f3fc'/>")
    emit(f, "    <stop offset='75%' stop-color='#38bdf8' stop-opacity='0.45'/>")
    emit(f, "    <stop offset='100%' stop-color='#0284c7' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#gl_bg)'/>")
    # 幽微雾带
    emit(f, "<path d='M0 112 Q60 94 120 114 T240 108 L240 160 L0 160 Z' fill='#0f172a' opacity='0.65'/>")
    # 三张被微光照亮的半透明星牌剪影
    emit(f, "<rect x='38' y='44' width='36' height='54' rx='4' transform='rotate(-14 56 71)' fill='#1e3a8a' fill-opacity='0.55' stroke='#7dd3fc' stroke-width='2'/>")
    emit(f, "<rect x='166' y='44' width='36' height='54' rx='4' transform='rotate(14 184 71)' fill='#1e3a8a' fill-opacity='0.55' stroke='#7dd3fc' stroke-width='2'/>")
    emit(f, "<rect x='102' y='88' width='36' height='54' rx='4' fill='#1e293b' fill-opacity='0.65' stroke='#fef08a' stroke-width='2'/>")
    # 柔和萤蓝光晕与莹润星珠
    emit(f, "<circle cx='120' cy='62' r='44' fill='url(#gl_orb)'/>")
    emit(f, "<polygon points='120,38 124,58 144,62 124,66 120,86 116,66 96,62 116,58' fill='#ffffff'/>")
    emit(f, "<circle cx='120' cy='62' r='8' fill='#e0f2fe'/>")
    # 飘舞的细微萤光点
    emit(f, "<circle cx='88' cy='40' r='2.5' fill='#a5f3fc'/>")
    emit(f, "<circle cx='152' cy='42' r='2.5' fill='#fef08a'/>")
    emit(f, "<circle cx='144' cy='96' r='2.2' fill='#bae6fd'/>")
    emit(f, "<circle cx='96' cy='94' r='2.2' fill='#bae6fd'/>")
    svg_close(f)
}

# 32. spoils_of_battle — 战利品：打开的镶金皇家宝箱溢满炽热剑胚与宝石星徽
function draw_spoils_of_battle(    f) {
    f = out_path("spoils_of_battle")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='sb_bg' cx='50%' cy='46%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#78350f'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='sb_chest' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#b45309'/>")
    emit(f, "    <stop offset='100%' stop-color='#451a03'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#sb_bg)'/>")
    # 宝箱溢出的金色光芒
    emit(f, "<polygon points='66,86 38,14 202,14 174,86' fill='#fde047' opacity='0.28'/>")
    # 掀开的弧形箱盖
    emit(f, "<path d='M56 76 C56 42 184 42 184 76 Z' fill='#78350f' stroke='#facc15' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<line x1='94' y1='48' x2='94' y2='76' stroke='#eab308' stroke-width='4'/>")
    emit(f, "<line x1='146' y1='48' x2='146' y2='76' stroke='#eab308' stroke-width='4'/>")
    # 满溢的战利品（金锭、红蓝宝石、发光剑胚）
    emit(f, "<polygon points='74,84 94,64 114,84' fill='#facc15' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='118,84 140,60 162,84' fill='#38bdf8' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='100,84 120,48 136,84' fill='#ef4444' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='144,78 188,28 194,36 154,84' fill='#fef08a' stroke='#090d1a' stroke-width='2.4'/>")
    # 宝箱底座主体
    emit(f, "<rect x='54' y='82' width='132' height='60' rx='5' fill='url(#sb_chest)' stroke='#090d1a' stroke-width='3.2'/>")
    emit(f, "<rect x='54' y='82' width='132' height='14' fill='#eab308' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<rect x='110' y='90' width='20' height='22' rx='3' fill='#fef08a' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='120' cy='101' r='3.5' fill='#090d1a'/>")
    # 飘浮星芒
    emit(f, "<polygon points='72,34 75,42 83,45 75,48 72,56 69,48 61,45 69,42' fill='#fef08a'/>")
    emit(f, "<circle cx='168' cy='28' r='4' fill='#ffffff'/>")
    svg_close(f)
}

# 33. wrought_in_war — 战火铸就：战火浓烟中红热剑刃横压铁砧，火星四溅
function draw_wrought_in_war(    f) {
    f = out_path("wrought_in_war")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='ww_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#450a0a'/>")
    emit(f, "    <stop offset='55%' stop-color='#9a3412'/>")
    emit(f, "    <stop offset='100%' stop-color='#1c1917'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='ww_hot' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#dc2626'/>")
    emit(f, "    <stop offset='50%' stop-color='#f97316'/>")
    emit(f, "    <stop offset='100%' stop-color='#fef08a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ww_bg)'/>")
    # 战火背景火舌
    emit(f, "<path d='M0 120 Q28 62 56 96 Q84 36 124 88 Q162 42 194 94 Q218 66 240 112 L240 160 L0 160 Z' fill='#ea580c' opacity='0.45'/>")
    # 远景倒插战场的残矛轮廓
    emit(f, "<line x1='30' y1='14' x2='52' y2='108' stroke='#1c1917' stroke-width='4'/>")
    emit(f, "<line x1='208' y1='18' x2='186' y2='108' stroke='#1c1917' stroke-width='4'/>")
    # 沉重星铁砧
    emit(f, "<path d='M48 96 L192 96 L176 116 L154 118 L164 146 L76 146 L86 118 L64 116 Z' fill='#334155' stroke='#090d1a' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='30,96 54,96 54,112' fill='#475569' stroke='#090d1a' stroke-width='2.6'/>")
    # 横压铁砧上烧得白炽通红的战刃胚
    emit(f, "<polygon points='46,84 182,78 206,86 182,94 46,94' fill='url(#ww_hot)' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<line x1='66' y1='86' x2='186' y2='86' stroke='#ffffff' stroke-width='2.5'/>")
    # 飞溅的密集锻打火花与火焰碎片
    emit(f, "<path d='M120 82 L94 40 M120 82 L148 34 M120 82 L122 24 M120 82 L76 58 M120 82 L166 56' stroke='#fef08a' stroke-width='2.8' stroke-linecap='round'/>")
    emit(f, "<circle cx='94' cy='38' r='4' fill='#ffffff'/>")
    emit(f, "<circle cx='148' cy='32' r='4' fill='#fde047'/>")
    emit(f, "<circle cx='122' cy='20' r='4.5' fill='#ffffff'/>")
    emit(f, "<circle cx='74' cy='56' r='3' fill='#fb923c'/>")
    emit(f, "<circle cx='168' cy='54' r='3' fill='#fb923c'/>")
    svg_close(f)
}

# 34. i_am_invincible — 所向无敌：金光穹顶护佑骑士矗立，漫天暗箭撞盾弹飞
function draw_i_am_invincible(    f) {
    f = out_path("i_am_invincible")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='iai_bg' cx='50%' cy='64%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#854d0e'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#060714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='iai_dome' cx='50%' cy='50%' r='55%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a' stop-opacity='0.15'/>")
    emit(f, "    <stop offset='75%' stop-color='#facc15' stop-opacity='0.42'/>")
    emit(f, "    <stop offset='100%' stop-color='#ffffff' stop-opacity='0.85'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#iai_bg)'/>")
    # 坚不可摧的金光半圆穹顶
    emit(f, "<path d='M42 152 A78 78 0 0 1 198 152 Z' fill='url(#iai_dome)' stroke='#fef08a' stroke-width='4'/>")
    # 穹顶中岿然不动的王者骑士剪影
    emit(f, "<polygon points='102,152 108,98 120,90 132,98 138,152' fill='#1e293b' stroke='#facc15' stroke-width='2.4'/>")
    emit(f, "<circle cx='120' cy='80' r='10' fill='#0f172a' stroke='#fef08a' stroke-width='2.2'/>")
    emit(f, "<path d='M92 108 L106 102 L134 102 L148 108' fill='none' stroke='#facc15' stroke-width='3.5' stroke-linecap='round'/>")
    # 从左上与右上射来并撞上穹顶弹飞折断的暗箭
    emit(f, "<line x1='10' y1='26' x2='66' y2='84' stroke='#94a3b8' stroke-width='3'/>")
    emit(f, "<polygon points='68,86 58,82 64,76' fill='#ef4444'/>")
    emit(f, "<line x1='38' y1='8' x2='86' y2='66' stroke='#cbd5e1' stroke-width='2.8'/>")
    emit(f, "<line x1='228' y1='24' x2='174' y2='82' stroke='#94a3b8' stroke-width='3'/>")
    emit(f, "<polygon points='172,84 182,80 176,74' fill='#ef4444'/>")
    emit(f, "<line x1='198' y1='10' x2='154' y2='66' stroke='#cbd5e1' stroke-width='2.8'/>")
    # 弹飞撞击火花星芒
    emit(f, "<polygon points='68,86 60,72 74,78 82,66 78,82 88,90 74,88 64,98' fill='#ffffff'/>")
    emit(f, "<polygon points='172,84 180,70 166,76 158,64 162,80 152,88 166,86 176,96' fill='#ffffff'/>")
    emit(f, "<circle cx='86' cy='66' r='4.5' fill='#fef08a'/>")
    emit(f, "<circle cx='154' cy='66' r='4.5' fill='#fef08a'/>")
    svg_close(f)
}

# 35. strike_regent — 打击（储君）：皇家星金礼剑干脆斜劈，留下一道璀璨星痕
function draw_strike_regent(    f) {
    f = out_path("strike_regent")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='sr_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='sr_arc' x1='0%' y1='100%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#f59e0b' stop-opacity='0.15'/>")
    emit(f, "    <stop offset='55%' stop-color='#facc15'/>")
    emit(f, "    <stop offset='100%' stop-color='#ffffff'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#sr_bg)'/>")
    # 凌厉斜向金弧剑气
    emit(f, "<path d='M22 138 Q112 106 218 22 Q132 118 46 146 Z' fill='url(#sr_arc)'/>")
    emit(f, "<path d='M36 132 Q120 98 214 24' fill='none' stroke='#ffffff' stroke-width='3.5' stroke-linecap='round'/>")
    # 皇家直刃长剑斜握斩过
    emit(f, "<polygon points='46,116 62,130 56,136 40,122' fill='#78350f' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='54,104 78,128 72,134 48,110' fill='#eab308' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<polygon points='68,112 198,22 76,122' fill='#e2e8f0' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<line x1='74' y1='114' x2='176' y2='40' stroke='#facc15' stroke-width='2.2'/>")
    # 剑锋四芒星点
    emit(f, "<polygon points='202,12 205,21 214,24 205,27 202,36 199,27 190,24 199,21' fill='#fef08a'/>")
    emit(f, "<circle cx='126' cy='96' r='3.5' fill='#fde047'/>")
    emit(f, "<circle cx='158' cy='72' r='2.8' fill='#ffffff'/>")
    svg_close(f)
}

# 36. decisions_decisions — 抉择，抉择：星辰命运天平与三条发光岔路悬浮三符卡
function draw_decisions_decisions(    f) {
    f = out_path("decisions_decisions")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='dd_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#2e1065'/>")
    emit(f, "    <stop offset='60%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#dd_bg)'/>")
    # 三条命运分岔光路
    emit(f, "<path d='M120 156 L120 96 L44 36' fill='none' stroke='#38bdf8' stroke-width='4' stroke-linecap='round' opacity='0.75'/>")
    emit(f, "<path d='M120 156 L120 26' fill='none' stroke='#facc15' stroke-width='4.5' stroke-linecap='round' opacity='0.85'/>")
    emit(f, "<path d='M120 156 L120 96 L196 36' fill='none' stroke='#c084fc' stroke-width='4' stroke-linecap='round' opacity='0.75'/>")
    # 居中星辰天平立柱与横梁
    emit(f, "<line x1='120' y1='76' x2='120' y2='142' stroke='#eab308' stroke-width='4.5'/>")
    emit(f, "<polygon points='96,148 144,148 134,138 106,138' fill='#eab308' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<line x1='62' y1='84' x2='178' y2='84' stroke='#fde047' stroke-width='3.5' stroke-linecap='round'/>")
    emit(f, "<circle cx='120' cy='84' r='6' fill='#ffffff' stroke='#090d1a' stroke-width='2'/>")
    # 三张悬浮发光抉择卡
    emit(f, "<rect x='26' y='24' width='34' height='46' rx='4' fill='#0c4a6e' stroke='#7dd3fc' stroke-width='2.6'/>")
    emit(f, "<polygon points='43,36 51,47 43,58 35,47' fill='#bae6fd'/>")
    emit(f, "<rect x='103' y='12' width='34' height='46' rx='4' fill='#713f12' stroke='#fef08a' stroke-width='2.8'/>")
    emit(f, "<polygon points='120,24 128,35 120,46 112,35' fill='#fef08a'/>")
    emit(f, "<rect x='180' y='24' width='34' height='46' rx='4' fill='#4c1d95' stroke='#e9d5ff' stroke-width='2.6'/>")
    emit(f, "<polygon points='197,36 205,47 197,58 189,47' fill='#e9d5ff'/>")
    svg_close(f)
}

# 37. guards — 护驾！！！：三名手持塔盾长戟的皇家星光近卫筑起防线护卫王冠
function draw_guards(    f) {
    f = out_path("guards")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='gd_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='60%' stop-color='#172554'/>")
    emit(f, "    <stop offset='100%' stop-color='#090d1a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='gd_shield' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='50%' stop-color='#eab308'/>")
    emit(f, "    <stop offset='100%' stop-color='#92400e'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#gd_bg)'/>")
    # 后方高悬守护的王冠徽记光环
    emit(f, "<circle cx='120' cy='34' r='26' fill='#facc15' opacity='0.2'/>")
    emit(f, "<polygon points='100,42 104,22 113,34 120,18 127,34 136,22 140,42' fill='#facc15' stroke='#090d1a' stroke-width='2.2'/>")
    # 三杆交叉挺立的长戟矛尖
    emit(f, "<line x1='52' y1='144' x2='36' y2='24' stroke='#cbd5e1' stroke-width='3.5'/>")
    emit(f, "<polygon points='36,14 44,32 28,32' fill='#e2e8f0' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<line x1='188' y1='144' x2='204' y2='24' stroke='#cbd5e1' stroke-width='3.5'/>")
    emit(f, "<polygon points='204,14 212,32 196,32' fill='#e2e8f0' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<line x1='120' y1='146' x2='120' y2='50' stroke='#fde047' stroke-width='3.5'/>")
    # 三名并排的星光近卫头盔
    emit(f, "<circle cx='66' cy='70' r='11' fill='#312e81' stroke='#facc15' stroke-width='2.2'/>")
    emit(f, "<circle cx='174' cy='70' r='11' fill='#312e81' stroke='#facc15' stroke-width='2.2'/>")
    emit(f, "<circle cx='120' cy='62' r='12' fill='#4c1d95' stroke='#fef08a' stroke-width='2.4'/>")
    # 三面紧密相连的皇家塔盾盾墙
    emit(f, "<path d='M38 82 L90 82 L88 134 L64 150 L40 134 Z' fill='url(#gd_shield)' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<path d='M150 82 L202 82 L200 134 L176 150 L152 134 Z' fill='url(#gd_shield)' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<path d='M92 74 L148 74 L146 138 L120 156 L94 138 Z' fill='#fde047' stroke='#090d1a' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='120,90 128,112 120,134 112,112' fill='#1e3a8a' stroke='#090d1a' stroke-width='2'/>")
    svg_close(f)
}

# 38. parry — 招架：君王之剑横架精准弹开赤红重刃，迸发十字火星与蓝盾弧
function draw_parry(    f) {
    f = out_path("parry")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='pr_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#040712'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#pr_bg)'/>")
    # 招架产生的蓝色能量防御护弧
    emit(f, "<path d='M42 138 A84 84 0 0 1 198 138' fill='none' stroke='#38bdf8' stroke-width='5' stroke-linecap='round' opacity='0.75'/>")
    emit(f, "<path d='M60 138 A66 66 0 0 1 180 138' fill='none' stroke='#bae6fd' stroke-width='2.5' stroke-linecap='round' opacity='0.7'/>")
    # 敌方从左上猛劈而下的赤红锯齿重刃
    emit(f, "<polygon points='28,6 56,6 130,84 110,92' fill='#991b1b' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='46,6 56,6 130,84 122,86' fill='#f87171'/>")
    # 储君精准横架格挡的君王之剑
    emit(f, "<polygon points='32,126 52,112 58,120 38,134' fill='#78350f' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='46,100 66,128 58,132 38,104' fill='#eab308' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<polygon points='56,110 214,34 222,42 64,122' fill='#fef08a' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<line x1='64' y1='114' x2='204' y2='44' stroke='#ffffff' stroke-width='2.6'/>")
    # 剑刃交锋处爆发的璀璨十字火星
    emit(f, "<polygon points='118,52 124,74 148,80 124,86 118,108 112,86 88,80 112,74' fill='#ffffff' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<line x1='96' y1='58' x2='142' y2='102' stroke='#fde047' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<line x1='142' y1='58' x2='96' y2='102' stroke='#fde047' stroke-width='3' stroke-linecap='round'/>")
    svg_close(f)
}

# 39. gather_light — 收集光辉：摊开的皇家双手捧于中央，漫天星辉如流汇入掌心
function draw_gather_light(    f) {
    f = out_path("gather_light")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='glt_bg' cx='50%' cy='48%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#1d4ed8'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#030712'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='glt_orb' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='45%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='100%' stop-color='#f59e0b' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#glt_bg)'/>")
    # 四面八方旋卷汇入掌心的星光流带
    emit(f, "<path d='M12 20 Q58 34 114 70' fill='none' stroke='#fde047' stroke-width='3' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<path d='M228 20 Q182 34 126 70' fill='none' stroke='#fde047' stroke-width='3' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<path d='M6 86 Q56 88 108 76' fill='none' stroke='#7dd3fc' stroke-width='2.6' stroke-linecap='round' opacity='0.75'/>")
    emit(f, "<path d='M234 86 Q184 88 132 76' fill='none' stroke='#7dd3fc' stroke-width='2.6' stroke-linecap='round' opacity='0.75'/>")
    emit(f, "<path d='M120 4 L120 52' fill='none' stroke='#ffffff' stroke-width='3.2' stroke-linecap='round' opacity='0.85'/>")
    # 掌心凝聚的炽亮光辉星球
    emit(f, "<circle cx='120' cy='72' r='36' fill='url(#glt_orb)'/>")
    emit(f, "<circle cx='120' cy='72' r='16' fill='#fef9c3' stroke='#f59e0b' stroke-width='2'/>")
    emit(f, "<polygon points='120,56 123,69 136,72 123,75 120,88 117,75 104,72 117,69' fill='#ffffff'/>")
    # 下方捧起光球的优雅双手
    emit(f, "<path d='M48 158 L72 116 L98 104 L118 112 L116 124 L94 126 L80 158 Z' fill='#e2e8f0' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<path d='M192 158 L168 116 L142 104 L122 112 L124 124 L146 126 L160 158 Z' fill='#e2e8f0' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    # 飘落汇聚的小星点
    emit(f, "<circle cx='46' cy='46' r='3.5' fill='#fef08a'/>")
    emit(f, "<circle cx='194' cy='46' r='3.5' fill='#fef08a'/>")
    emit(f, "<circle cx='78' cy='24' r='2.8' fill='#bae6fd'/>")
    emit(f, "<circle cx='162' cy='24' r='2.8' fill='#bae6fd'/>")
    svg_close(f)
}

# 40. crescent_spear — 新月长矛：斜指苍穹的银金长矛，矛首镶嵌弯月巨刃环抱金星
function draw_crescent_spear(    f) {
    f = out_path("crescent_spear")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='cs_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#020617'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#312e81'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='cs_moon' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='55%' stop-color='#bae6fd'/>")
    emit(f, "    <stop offset='100%' stop-color='#38bdf8'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#cs_bg)'/>")
    # 月华光圈
    emit(f, "<circle cx='164' cy='50' r='44' fill='#38bdf8' opacity='0.18'/>")
    # 斜贯画面的镀金长矛杆
    emit(f, "<polygon points='18,154 148,58 154,66 24,162' fill='#d97706' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<line x1='30' y1='148' x2='142' y2='66' stroke='#fef08a' stroke-width='2'/>")
    # 矛颈星环装饰与飘带
    emit(f, "<path d='M124 80 Q96 92 78 122 Q106 106 132 88 Z' fill='#7c3aed' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<circle cx='144' cy='66' r='8' fill='#facc15' stroke='#090d1a' stroke-width='2.4'/>")
    # 硕大锋利的新月矛首刃
    emit(f, "<path d='M138 30 C166 10 206 24 210 56 C214 82 192 104 164 102 C186 90 194 68 184 50 C174 34 156 28 138 30 Z' fill='url(#cs_moon)' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    # 中央直刺尖刃
    emit(f, "<polygon points='148,60 198,24 156,68' fill='#ffffff' stroke='#090d1a' stroke-width='2.4'/>")
    # 新月怀抱的璀璨金星
    emit(f, "<polygon points='166,46 170,56 180,60 170,64 166,74 162,64 152,60 162,56' fill='#fef08a' stroke='#090d1a' stroke-width='1.5'/>")
    emit(f, "<circle cx='48' cy='40' r='3' fill='#e0f2fe'/>")
    emit(f, "<circle cx='208' cy='124' r='3' fill='#fde047'/>")
    svg_close(f)
}

# 41. bundle_of_joy — 新生之喜：星缎襁褓礼盒绽放，跃出三颗欢悦新生星灵
function draw_bundle_of_joy(    f) {
    f = out_path("bundle_of_joy")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='boj_bg' cx='50%' cy='48%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#581c87'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='boj_silk' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#f472b6'/>")
    emit(f, "    <stop offset='55%' stop-color='#a855f7'/>")
    emit(f, "    <stop offset='100%' stop-color='#4c1d95'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#boj_bg)'/>")
    # 礼盒/襁褓绽放的柔暖星云光晕
    emit(f, "<ellipse cx='120' cy='92' rx='76' ry='52' fill='#facc15' opacity='0.18'/>")
    # 丝绸星纹包裹的圆润襁褓包袱
    emit(f, "<path d='M52 104 C56 144 92 152 120 152 C148 152 184 144 188 104 C166 86 146 92 120 100 C94 92 74 86 52 104 Z' fill='url(#boj_silk)' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    # 丝带蝴蝶结
    emit(f, "<path d='M82 118 Q120 132 158 118' fill='none' stroke='#facc15' stroke-width='4.5' stroke-linecap='round'/>")
    emit(f, "<polygon points='120,124 98,112 102,134' fill='#fde047' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='120,124 142,112 138,134' fill='#fde047' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<circle cx='120' cy='124' r='6' fill='#fef9c3' stroke='#090d1a' stroke-width='2'/>")
    # 跃出襁褓的三颗可爱发光新生星灵（呼应 3 张无色牌）
    emit(f, "<circle cx='78' cy='58' r='16' fill='#38bdf8' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='74' cy='56' r='2.4' fill='#090d1a'/>")
    emit(f, "<circle cx='83' cy='56' r='2.4' fill='#090d1a'/>")
    emit(f, "<circle cx='120' cy='38' r='19' fill='#fef08a' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<circle cx='115' cy='36' r='2.6' fill='#090d1a'/>")
    emit(f, "<circle cx='125' cy='36' r='2.6' fill='#090d1a'/>")
    emit(f, "<circle cx='162' cy='58' r='16' fill='#e879f9' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='157' cy='56' r='2.4' fill='#090d1a'/>")
    emit(f, "<circle cx='166' cy='56' r='2.4' fill='#090d1a'/>")
    # 丝带彩屑星点
    emit(f, "<path d='M42 64 Q56 44 62 34' fill='none' stroke='#fde047' stroke-width='2.5' stroke-linecap='round'/>")
    emit(f, "<path d='M198 64 Q184 44 178 34' fill='none' stroke='#7dd3fc' stroke-width='2.5' stroke-linecap='round'/>")
    svg_close(f)
}

# 42. foregone_conclusion — 既定事项：精密黄铜浑天仪与命运沙漏锁死双宿命节点
function draw_foregone_conclusion(    f) {
    f = out_path("foregone_conclusion")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='fc_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#020617'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#fc_bg)'/>")
    # 浑天仪外环与倾斜赤道环
    emit(f, "<circle cx='120' cy='80' r='66' fill='none' stroke='#eab308' stroke-width='4'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='66' ry='24' transform='rotate(-22 120 80)' fill='none' stroke='#facc15' stroke-width='2.8'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='66' ry='24' transform='rotate(22 120 80)' fill='none' stroke='#38bdf8' stroke-width='2.5'/>")
    # 居中星辰命运沙漏
    emit(f, "<rect x='94' y='24' width='52' height='8' rx='2' fill='#d97706' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<rect x='94' y='128' width='52' height='8' rx='2' fill='#d97706' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<path d='M100 32 L140 32 C140 58 124 72 120 80 C116 72 100 58 100 32 Z' fill='#38bdf8' fill-opacity='0.35' stroke='#e2e8f0' stroke-width='2.4'/>")
    emit(f, "<path d='M100 128 L140 128 C140 102 124 88 120 80 C116 88 100 102 100 128 Z' fill='#38bdf8' fill-opacity='0.35' stroke='#e2e8f0' stroke-width='2.4'/>")
    # 落定堆积的璀璨金沙
    emit(f, "<polygon points='108,50 132,50 120,76' fill='#fde047'/>")
    emit(f, "<polygon points='104,126 136,126 120,98' fill='#f59e0b'/>")
    emit(f, "<line x1='120' y1='76' x2='120' y2='104' stroke='#ffffff' stroke-width='2'/>")
    # 两枚被金线精准锁定的宿命星卡节点
    emit(f, "<line x1='40' y1='42' x2='120' y2='80' stroke='#fef08a' stroke-width='2.2'/>")
    emit(f, "<line x1='200' y1='118' x2='120' y2='80' stroke='#fef08a' stroke-width='2.2'/>")
    emit(f, "<circle cx='40' cy='42' r='8' fill='#facc15' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<circle cx='200' cy='118' r='8' fill='#facc15' stroke='#090d1a' stroke-width='2'/>")
    svg_close(f)
}

# 43. shining_strike — 明耀打击：灯塔般耀眼的白金十字光剑交叉突刺四射强光
function draw_shining_strike(    f) {
    f = out_path("shining_strike")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='shs_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='35%' stop-color='#d97706'/>")
    emit(f, "    <stop offset='75%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#060714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#shs_bg)'/>")
    # 强烈十字灯塔耀斑光柱
    emit(f, "<polygon points='108,0 132,0 126,160 114,160' fill='#ffffff' opacity='0.65'/>")
    emit(f, "<polygon points='0,68 240,68 240,92 0,92' fill='#fef9c3' opacity='0.6'/>")
    # 交叉猛刺的两道耀眼金刃
    emit(f, "<polygon points='24,20 132,74 220,140 110,88' fill='#ffffff' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='216,20 130,88 20,140 108,74' fill='#fef08a' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    # 中心超级星爆核与双星环
    emit(f, "<circle cx='120' cy='80' r='34' fill='none' stroke='#ffffff' stroke-width='3' opacity='0.85'/>")
    emit(f, "<polygon points='120,38 128,70 162,80 128,90 120,122 112,90 78,80 112,70' fill='#ffffff' stroke='#b45309' stroke-width='2'/>")
    emit(f, "<circle cx='120' cy='80' r='10' fill='#fde047'/>")
    svg_close(f)
}

# 44. alignment — 星位序列：五颗行星沿精准斜轴连成一线，金色能量轴贯穿
function draw_alignment(    f) {
    f = out_path("alignment")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='al_bg' x1='0%' y1='100%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#060714'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#0c4a6e'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#al_bg)'/>")
    # 贯穿五颗行星的炽金精准能量序列轴
    emit(f, "<line x1='8' y1='144' x2='232' y2='16' stroke='#f59e0b' stroke-width='10' opacity='0.35'/>")
    emit(f, "<line x1='8' y1='144' x2='232' y2='16' stroke='#fef08a' stroke-width='3.5'/>")
    # 行星微弱椭圆轨线
    emit(f, "<circle cx='120' cy='80' r='44' fill='none' stroke='#38bdf8' stroke-width='1.5' opacity='0.4'/>")
    emit(f, "<circle cx='120' cy='80' r='76' fill='none' stroke='#a855f7' stroke-width='1.5' opacity='0.35'/>")
    # 沿轴排列的五颗风格迥异的行星（左下到右上）
    emit(f, "<circle cx='34' cy='129' r='10' fill='#60a5fa' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='72' cy='107' r='15' fill='#c084fc' stroke='#090d1a' stroke-width='2.6'/>")
    # 中央最大土星状行星（带星环）
    emit(f, "<ellipse cx='120' cy='80' rx='38' ry='11' transform='rotate(-26 120 80)' fill='none' stroke='#fde047' stroke-width='4.5'/>")
    emit(f, "<circle cx='120' cy='80' r='22' fill='#f59e0b' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<path d='M100 74 Q120 82 140 74' fill='none' stroke='#fef08a' stroke-width='2.8'/>")
    emit(f, "<circle cx='168' cy='53' r='14' fill='#38bdf8' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<circle cx='206' cy='31' r='9' fill='#fef08a' stroke='#090d1a' stroke-width='2.2'/>")
    # 轴线两端的能量辉光点
    emit(f, "<polygon points='222,12 225,20 233,22 225,25 222,33 219,25 211,22 219,20' fill='#ffffff'/>")
    emit(f, "<circle cx='48' cy='38' r='2.5' fill='#ffffff'/>")
    emit(f, "<circle cx='192' cy='126' r='2.5' fill='#fde047'/>")
    svg_close(f)
}

# 45. stardust — 星尘：璀璨彩金银河涡流卷动无数锐利星屑菱片席卷画面
function draw_stardust(    f) {
    f = out_path("stardust")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='sd_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#090714'/>")
    emit(f, "    <stop offset='50%' stop-color='#3b0764'/>")
    emit(f, "    <stop offset='100%' stop-color='#0c4a6e'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='sd_river' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#f472b6' stop-opacity='0.75'/>")
    emit(f, "    <stop offset='50%' stop-color='#fde047' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='100%' stop-color='#38bdf8' stop-opacity='0.75'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#sd_bg)'/>")
    # 螺旋倾泻的星尘银河大飘带
    emit(f, "<path d='M-10 30 C64 14 78 106 138 92 C188 80 184 22 250 38' fill='none' stroke='url(#sd_river)' stroke-width='26' stroke-linecap='round' opacity='0.45'/>")
    emit(f, "<path d='M-10 128 C58 142 98 44 156 58 C206 70 198 130 250 118' fill='none' stroke='#c084fc' stroke-width='16' stroke-linecap='round' opacity='0.45'/>")
    emit(f, "<path d='M8 44 C64 34 90 102 146 88 C186 78 196 40 236 46' fill='none' stroke='#fef08a' stroke-width='3' stroke-linecap='round'/>")
    # 漫天飞散的锐利星屑菱片与大星芒
    emit(f, "<polygon points='46,34 52,44 46,54 40,44' fill='#fef08a' stroke='#090d1a' stroke-width='1.5'/>")
    emit(f, "<polygon points='94,70 104,78 94,86 84,78' fill='#38bdf8' stroke='#090d1a' stroke-width='1.6'/>")
    emit(f, "<polygon points='146,52 154,66 146,80 138,66' fill='#f472b6' stroke='#090d1a' stroke-width='1.6'/>")
    emit(f, "<polygon points='194,82 204,92 194,102 184,92' fill='#fde047' stroke='#090d1a' stroke-width='1.6'/>")
    emit(f, "<polygon points='68,118 76,128 68,138 60,128' fill='#a855f7' stroke='#090d1a' stroke-width='1.5'/>")
    emit(f, "<polygon points='124,114 128,124 138,128 128,132 124,142 120,132 110,128 120,124' fill='#ffffff'/>")
    emit(f, "<polygon points='184,26 187,34 195,37 187,40 184,48 181,40 173,37 181,34' fill='#fef08a'/>")
    # 密集星尘微粒
    emit(f, "<circle cx='28' cy='76' r='3' fill='#fde047'/>")
    emit(f, "<circle cx='78' cy='46' r='2.5' fill='#ffffff'/>")
    emit(f, "<circle cx='120' cy='40' r='3.2' fill='#7dd3fc'/>")
    emit(f, "<circle cx='164' cy='112' r='3' fill='#f472b6'/>")
    emit(f, "<circle cx='216' cy='60' r='3' fill='#ffffff'/>")
    emit(f, "<circle cx='40' cy='102' r='2.4' fill='#bae6fd'/>")
    svg_close(f)
}

# 46. patter — 星星点点：细密轻盈星雨滴滴答答洒落弧形光伞溅起金色涟漪
function draw_patter(    f) {
    f = out_path("patter")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='pt_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='65%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e1b4b'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#pt_bg)'/>")
    # 斜落而下的点点金色星雨滴
    emit(f, "<line x1='38' y1='10' x2='28' y2='36' stroke='#fde047' stroke-width='2.6' stroke-linecap='round'/>")
    emit(f, "<line x1='74' y1='6' x2='62' y2='42' stroke='#fef08a' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<line x1='116' y1='8' x2='106' y2='44' stroke='#7dd3fc' stroke-width='2.6' stroke-linecap='round'/>")
    emit(f, "<line x1='154' y1='12' x2='144' y2='48' stroke='#fde047' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<line x1='196' y1='6' x2='184' y2='42' stroke='#fef9c3' stroke-width='2.6' stroke-linecap='round'/>")
    emit(f, "<line x1='222' y1='26' x2='210' y2='60' stroke='#f59e0b' stroke-width='2.4' stroke-linecap='round'/>")
    # 优雅半透明星光防御伞面
    emit(f, "<path d='M36 108 C54 64 186 64 204 108 Q162 96 120 108 Q78 96 36 108 Z' fill='#38bdf8' fill-opacity='0.36' stroke='#bae6fd' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<line x1='120' y1='74' x2='120' y2='148' stroke='#eab308' stroke-width='3.5' stroke-linecap='round'/>")
    emit(f, "<path d='M120 148 C120 156 132 156 132 148' fill='none' stroke='#eab308' stroke-width='3.5' stroke-linecap='round'/>")
    # 星雨敲击伞面溅起的朵朵金色涟漪火花
    emit(f, "<ellipse cx='76' cy='82' rx='12' ry='4' fill='none' stroke='#fef08a' stroke-width='2.2'/>")
    emit(f, "<ellipse cx='144' cy='76' rx='14' ry='4.5' fill='none' stroke='#facc15' stroke-width='2.4'/>")
    emit(f, "<ellipse cx='178' cy='90' rx='10' ry='3.5' fill='none' stroke='#fef08a' stroke-width='2'/>")
    emit(f, "<circle cx='76' cy='74' r='3' fill='#ffffff'/>")
    emit(f, "<circle cx='144' cy='66' r='3.5' fill='#fef08a'/>")
    emit(f, "<circle cx='106' cy='68' r='2.8' fill='#fb923c'/>")
    svg_close(f)
}

# 47. dying_star — 星灭：暮年赤红超巨星外壳崩裂剥落，苍白衰亡震波弥散
function draw_dying_star(    f) {
    f = out_path("dying_star")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ds2_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#7f1d1d'/>")
    emit(f, "    <stop offset='55%' stop-color='#270b18'/>")
    emit(f, "    <stop offset='100%' stop-color='#060308'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='ds2_star' cx='46%' cy='46%' r='54%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='35%' stop-color='#fb923c'/>")
    emit(f, "    <stop offset='75%' stop-color='#b91c1c'/>")
    emit(f, "    <stop offset='100%' stop-color='#450a0a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ds2_bg)'/>")
    # 衰亡扩张星云波纹
    emit(f, "<circle cx='120' cy='80' r='68' fill='none' stroke='#f87171' stroke-width='2.5' opacity='0.55'/>")
    emit(f, "<circle cx='120' cy='80' r='54' fill='none' stroke='#fca5a5' stroke-width='2' opacity='0.7'/>")
    # 正在崩解的巨大红巨星球体
    emit(f, "<circle cx='120' cy='80' r='38' fill='url(#ds2_star)' stroke='#090d1a' stroke-width='3'/>")
    # 贯穿星体的漆黑崩裂纹与炽白内核裂缝
    emit(f, "<polyline points='92,58 112,72 104,92 126,84 146,102' fill='none' stroke='#090d1a' stroke-width='4' stroke-linejoin='round'/>")
    emit(f, "<polyline points='136,46 122,68 152,76' fill='none' stroke='#090d1a' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polyline points='96,60 114,72 108,89 126,82 142,98' fill='none' stroke='#fef08a' stroke-width='1.8'/>")
    # 向四周剥落飘散的灼热星壳碎块
    emit(f, "<polygon points='60,44 76,38 72,56' fill='#dc2626' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='172,38 190,48 176,60' fill='#ef4444' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='168,110 186,118 174,132' fill='#991b1b' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='54,108 72,114 62,128' fill='#b91c1c' stroke='#090d1a' stroke-width='2'/>")
    svg_close(f)
}

# 48. astral_pulse — 星界脉冲：紫金双层星界脉动震荡波纹连续席卷深空
function draw_astral_pulse(    f) {
    f = out_path("astral_pulse")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ap_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4c1d95'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#040612'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ap_bg)'/>")
    # 两重强烈同心脉冲波峰（对应造成伤害两次）
    emit(f, "<circle cx='120' cy='80' r='70' fill='none' stroke='#a855f7' stroke-width='6' opacity='0.55'/>")
    emit(f, "<circle cx='120' cy='80' r='64' fill='none' stroke='#e9d5ff' stroke-width='2.4' opacity='0.85'/>")
    emit(f, "<circle cx='120' cy='80' r='44' fill='none' stroke='#f59e0b' stroke-width='7' opacity='0.7'/>")
    emit(f, "<circle cx='120' cy='80' r='40' fill='none' stroke='#fef08a' stroke-width='2.6'/>")
    # 横穿脉冲的锯齿心跳能量波纹
    emit(f, "<polyline points='6,80 54,80 68,54 84,106 102,40 120,120 138,40 156,106 172,54 186,80 234,80' fill='none' stroke='#38bdf8' stroke-width='3' stroke-linejoin='round'/>")
    # 中心脉冲星体核心
    emit(f, "<circle cx='120' cy='80' r='16' fill='#ffffff' stroke='#7c3aed' stroke-width='3'/>")
    emit(f, "<polygon points='120,66 124,76 134,80 124,84 120,94 116,84 106,80 116,76' fill='#facc15'/>")
    svg_close(f)
}

# 49. pale_blue_dot — 暗淡蓝点：无垠深黑宇宙与斜穿光带中悬着一颗静谧淡蓝星球
function draw_pale_blue_dot(    f) {
    f = out_path("pale_blue_dot")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='pbd_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#02040a'/>")
    emit(f, "    <stop offset='50%' stop-color='#090d1a'/>")
    emit(f, "    <stop offset='100%' stop-color='#02040a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='pbd_ray' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fde047' stop-opacity='0.06'/>")
    emit(f, "    <stop offset='50%' stop-color='#fef08a' stop-opacity='0.38'/>")
    emit(f, "    <stop offset='100%' stop-color='#f97316' stop-opacity='0.06'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <radialGradient id='pbd_earth' cx='38%' cy='36%' r='60%'>")
    emit(f, "    <stop offset='0%' stop-color='#e0f2fe'/>")
    emit(f, "    <stop offset='45%' stop-color='#38bdf8'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e3a8a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#pbd_bg)'/>")
    # 致敬旅行者号：斜贯漆黑宇宙的柔和恒星散射光带
    emit(f, "<polygon points='62,0 132,0 184,160 112,160' fill='url(#pbd_ray)'/>")
    emit(f, "<polygon points='146,0 170,0 226,160 202,160' fill='#38bdf8' opacity='0.1'/>")
    # 漆黑星幕中极微小的远处群星
    emit(f, "<circle cx='28' cy='32' r='1.6' fill='#cbd5e1'/>")
    emit(f, "<circle cx='54' cy='118' r='1.8' fill='#94a3b8'/>")
    emit(f, "<circle cx='212' cy='40' r='1.8' fill='#e2e8f0'/>")
    emit(f, "<circle cx='196' cy='132' r='1.6' fill='#94a3b8'/>")
    emit(f, "<circle cx='34' cy='82' r='1.4' fill='#fde047'/>")
    # 光带正中令人屏息的淡蓝色星球（外带极微弱大气辉圈）
    emit(f, "<circle cx='128' cy='82' r='28' fill='#38bdf8' opacity='0.14'/>")
    emit(f, "<circle cx='128' cy='82' r='17' fill='none' stroke='#7dd3fc' stroke-width='1.5' opacity='0.55'/>")
    emit(f, "<circle cx='128' cy='82' r='10' fill='url(#pbd_earth)' stroke='#090d1a' stroke-width='1.5'/>")
    emit(f, "<path d='M123 79 Q128 82 133 78' fill='none' stroke='#ffffff' stroke-width='1.6' opacity='0.8'/>")
    svg_close(f)
}

# 50. tyranny — 暴政：铁金尖刺王冠暗影巨手攥紧火权杖，下方燃灰焚卡
function draw_tyranny(    f) {
    f = out_path("tyranny")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='ty_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#450a0a'/>")
    emit(f, "    <stop offset='55%' stop-color='#1f0b1f'/>")
    emit(f, "    <stop offset='100%' stop-color='#09050a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ty_bg)'/>")
    # 尖刺暴君铁冠悬浮背景
    emit(f, "<polygon points='48,54 58,12 86,36 120,6 154,36 182,12 192,54' fill='#7f1d1d' stroke='#f59e0b' stroke-width='2.6' stroke-linejoin='round'/>")
    # 紧攥炽热权杖的暗影铁拳
    emit(f, "<line x1='164' y1='14' x2='132' y2='152' stroke='#d97706' stroke-width='7' stroke-linecap='round'/>")
    emit(f, "<polygon points='164,8 176,22 164,36 152,22' fill='#ef4444' stroke='#fef08a' stroke-width='2'/>")
    emit(f, "<path d='M118 68 L174 66 L180 96 L166 112 L124 110 L114 92 Z' fill='#1e293b' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<line x1='132' y1='70' x2='132' y2='108' stroke='#64748b' stroke-width='2.4'/>")
    emit(f, "<line x1='148' y1='70' x2='148' y2='108' stroke='#64748b' stroke-width='2.4'/>")
    emit(f, "<line x1='164' y1='70' x2='164' y2='108' stroke='#64748b' stroke-width='2.4'/>")
    # 左侧正在被猩红烈焰吞噬消耗的卡牌剪影
    emit(f, "<rect x='40' y='74' width='48' height='68' rx='4' transform='rotate(-12 64 108)' fill='#334155' stroke='#ef4444' stroke-width='2.6'/>")
    emit(f, "<path d='M32 146 Q46 98 66 114 Q80 86 98 118 Q106 106 108 148 Z' fill='#f97316' opacity='0.85'/>")
    emit(f, "<path d='M44 146 Q60 112 74 126 Q86 108 96 146 Z' fill='#fef08a' opacity='0.85'/>")
    svg_close(f)
}

# 51. lunar_blast — 月面射击：硕大银白满月裂开炮口，向斜下方倾泻多道月光激光
function draw_lunar_blast(    f) {
    f = out_path("lunar_blast")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='lb_bg' cx='72%' cy='28%' r='75%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#020617'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='lb_moon' cx='40%' cy='40%' r='60%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='65%' stop-color='#cbd5e1'/>")
    emit(f, "    <stop offset='100%' stop-color='#64748b'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#lb_bg)'/>")
    # 右上巨大银白满月
    emit(f, "<circle cx='182' cy='46' r='44' fill='url(#lb_moon)' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<circle cx='198' cy='32' r='8' fill='#94a3b8' opacity='0.6'/>")
    emit(f, "<circle cx='188' cy='68' r='10' fill='#94a3b8' opacity='0.5'/>")
    # 满月表面炽亮月光炮口环形山
    emit(f, "<circle cx='158' cy='52' r='12' fill='#38bdf8' stroke='#ffffff' stroke-width='2.6'/>")
    emit(f, "<circle cx='158' cy='52' r='6' fill='#ffffff'/>")
    # 从月面炮口向下倾泻的多道月光高能光束
    emit(f, "<polygon points='154,48 162,58 18,158 0,132' fill='#38bdf8' opacity='0.55'/>")
    emit(f, "<line x1='158' y1='52' x2='12' y2='144' stroke='#e0f2fe' stroke-width='6.5' stroke-linecap='round'/>")
    emit(f, "<line x1='158' y1='52' x2='12' y2='144' stroke='#ffffff' stroke-width='2.8' stroke-linecap='round'/>")
    emit(f, "<line x1='164' y1='34' x2='24' y2='96' stroke='#7dd3fc' stroke-width='3.5' stroke-linecap='round' opacity='0.85'/>")
    emit(f, "<line x1='172' y1='74' x2='76' y2='156' stroke='#7dd3fc' stroke-width='3.5' stroke-linecap='round' opacity='0.85'/>")
    # 炮口冲击光环
    emit(f, "<ellipse cx='126' cy='74' rx='12' ry='26' transform='rotate(-32 126 74)' fill='none' stroke='#bae6fd' stroke-width='2.6'/>")
    emit(f, "<ellipse cx='92' cy='96' rx='14' ry='32' transform='rotate(-32 92 96)' fill='none' stroke='#38bdf8' stroke-width='2.2' opacity='0.8'/>")
    svg_close(f)
}

# 52. arsenal — 武器库：拱门内皇家星辰兵器架陈列战斧、长枪、阔剑与圆盾
function draw_arsenal(    f) {
    f = out_path("arsenal")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='ar_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#451a03'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ar_bg)'/>")
    # 皇家石拱门框架
    emit(f, "<path d='M22 156 L22 66 C22 16 218 16 218 66 L218 156' fill='#0f172a' stroke='#eab308' stroke-width='4'/>")
    # 兵器架横梁
    emit(f, "<rect x='34' y='118' width='172' height='10' rx='2' fill='#78350f' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<rect x='34' y='66' width='172' height='8' rx='2' fill='#78350f' stroke='#090d1a' stroke-width='2.2'/>")
    # 武器 1：双刃星金战斧
    emit(f, "<line x1='58' y1='38' x2='58' y2='144' stroke='#d97706' stroke-width='4'/>")
    emit(f, "<path d='M42 46 Q58 58 74 46 L74 74 Q58 62 42 74 Z' fill='#facc15' stroke='#090d1a' stroke-width='2.2'/>")
    # 武器 2：星光长枪
    emit(f, "<line x1='92' y1='26' x2='92' y2='146' stroke='#cbd5e1' stroke-width='3.5'/>")
    emit(f, "<polygon points='92,16 100,44 92,52 84,44' fill='#38bdf8' stroke='#090d1a' stroke-width='2'/>")
    # 武器 3：皇家阔剑（居中）
    emit(f, "<polygon points='120,24 128,44 126,112 114,112 112,44' fill='#fef08a' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<rect x='104' y='110' width='32' height='7' rx='2' fill='#eab308' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<rect x='117' y='117' width='6' height='22' fill='#92400e' stroke='#090d1a' stroke-width='2'/>")
    # 武器 4：重星锤
    emit(f, "<line x1='154' y1='38' x2='154' y2='144' stroke='#b45309' stroke-width='4'/>")
    emit(f, "<rect x='140' y='40' width='28' height='20' rx='3' fill='#fb923c' stroke='#090d1a' stroke-width='2.4'/>")
    # 武器 5：星纹圆盾
    emit(f, "<circle cx='186' cy='92' r='20' fill='#1e3a8a' stroke='#facc15' stroke-width='3.2'/>")
    emit(f, "<polygon points='186,80 189,89 198,92 189,95 186,104 183,95 174,92 183,89' fill='#fef08a'/>")
    svg_close(f)
}

# 53. convergence — 汇流：左炽金星流与右冰蓝能量流在画心螺旋交汇成双核宝珠
function draw_convergence(    f) {
    f = out_path("convergence")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='cv_bg' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#451a03'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#082f49'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#cv_bg)'/>")
    # 左侧奔涌而入的炽金星河双流
    emit(f, "<path d='M-8 24 C46 28 74 68 120 80' fill='none' stroke='#facc15' stroke-width='10' stroke-linecap='round' opacity='0.75'/>")
    emit(f, "<path d='M-8 136 C46 132 74 92 120 80' fill='none' stroke='#f97316' stroke-width='8' stroke-linecap='round' opacity='0.7'/>")
    # 右侧奔涌而入的冰蓝能量双流
    emit(f, "<path d='M248 24 C194 28 166 68 120 80' fill='none' stroke='#38bdf8' stroke-width='10' stroke-linecap='round' opacity='0.75'/>")
    emit(f, "<path d='M248 136 C194 132 166 92 120 80' fill='none' stroke='#a855f7' stroke-width='8' stroke-linecap='round' opacity='0.7'/>")
    # 画心交汇旋转太极双弧
    emit(f, "<path d='M120 42 A38 38 0 0 1 158 80' fill='none' stroke='#fef08a' stroke-width='4.5' stroke-linecap='round'/>")
    emit(f, "<path d='M120 118 A38 38 0 0 1 82 80' fill='none' stroke='#7dd3fc' stroke-width='4.5' stroke-linecap='round'/>")
    # 融汇而成的核心宝珠
    emit(f, "<circle cx='120' cy='80' r='24' fill='#ffffff' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<path d='M120 58 A22 22 0 0 0 120 102 Z' fill='#facc15'/>")
    emit(f, "<path d='M120 58 A22 22 0 0 1 120 102 Z' fill='#38bdf8'/>")
    emit(f, "<circle cx='120' cy='80' r='9' fill='#ffffff'/>")
    svg_close(f)
}

# 54. glitterstream — 流光溢彩：绚丽S形七彩星金丝带光河环绕双层流体护盾
function draw_glitterstream(    f) {
    f = out_path("glitterstream")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='gls_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='50%' stop-color='#312e81'/>")
    emit(f, "    <stop offset='100%' stop-color='#082f49'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='gls_rib1' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='50%' stop-color='#38bdf8'/>")
    emit(f, "    <stop offset='100%' stop-color='#e879f9'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#gls_bg)'/>")
    # S形宽幅流光丝带（本回合与下回合双层交织）
    emit(f, "<path d='M-10 132 C42 146 66 28 122 44 C178 60 166 142 250 108' fill='none' stroke='url(#gls_rib1)' stroke-width='20' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<path d='M-10 48 C56 16 86 132 144 114 C194 98 186 22 250 38' fill='none' stroke='#facc15' stroke-width='10' stroke-linecap='round' opacity='0.75'/>")
    emit(f, "<path d='M-10 132 C42 146 66 28 122 44 C178 60 166 142 250 108' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round'/>")
    # 沿丝带跳跃的菱形流光珠与小星芒
    emit(f, "<polygon points='46,84 50,94 60,98 50,102 46,112 42,102 32,98 42,94' fill='#ffffff'/>")
    emit(f, "<polygon points='124,32 128,42 138,46 128,50 124,60 120,50 110,46 120,42' fill='#fef08a'/>")
    emit(f, "<polygon points='188,100 192,110 202,114 192,118 188,128 184,118 174,114 184,110' fill='#e0f2fe'/>")
    emit(f, "<circle cx='90' cy='96' r='4.5' fill='#f472b6'/>")
    emit(f, "<circle cx='162' cy='72' r='4.5' fill='#fde047'/>")
    emit(f, "<circle cx='216' cy='46' r='3.5' fill='#7dd3fc'/>")
    svg_close(f)
}

# 55. meteor_shower — 流星雨：密集炽橙金红流星群斜划深紫夜空轰坠大地
function draw_meteor_shower(    f) {
    f = out_path("meteor_shower")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='ms_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='65%' stop-color='#450a0a'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='ms_trail' x1='0%' y1='100%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='45%' stop-color='#f97316'/>")
    emit(f, "    <stop offset='100%' stop-color='#dc2626' stop-opacity='0'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ms_bg)'/>")
    # 远景焦土山峦剪影
    emit(f, "<polygon points='0,160 0,136 52,126 112,142 174,124 240,140 240,160' fill='#090714'/>")
    # 六颗大小错落的烈焰流星斜坠
    emit(f, "<polygon points='40,94 124,0 138,10 50,104' fill='url(#ms_trail)'/>")
    emit(f, "<circle cx='44' cy='98' r='9' fill='#fef08a' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<polygon points='108,118 206,6 226,22 122,130' fill='url(#ms_trail)'/>")
    emit(f, "<circle cx='114' cy='124' r='13' fill='#ffffff' stroke='#ea580c' stroke-width='3'/>")
    emit(f, "<polygon points='172,102 240,26 240,46 184,112' fill='url(#ms_trail)'/>")
    emit(f, "<circle cx='178' cy='106' r='10' fill='#fde047' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<line x1='84' y1='6' x2='24' y2='68' stroke='#fb923c' stroke-width='4' stroke-linecap='round'/>")
    emit(f, "<circle cx='24' cy='68' r='5' fill='#fef08a'/>")
    emit(f, "<line x1='176' y1='6' x2='116' y2='72' stroke='#fde047' stroke-width='4' stroke-linecap='round'/>")
    emit(f, "<circle cx='116' cy='72' r='5.5' fill='#ffffff'/>")
    emit(f, "<line x1='236' y1='80' x2='196' y2='128' stroke='#f97316' stroke-width='3.5' stroke-linecap='round'/>")
    emit(f, "<circle cx='196' cy='128' r='5' fill='#fef08a'/>")
    svg_close(f)
}

# 56. refine_blade — 淬炼刀刃：炽红剑胚垂直浸入星泉淬火槽，腾起青白星雾金芒
function draw_refine_blade(    f) {
    f = out_path("refine_blade")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='rb_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#082f49'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='rb_sword' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#f97316'/>")
    emit(f, "    <stop offset='55%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='100%' stop-color='#38bdf8'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#rb_bg)'/>")
    # 升腾翻涌的青白淬火星雾云团
    emit(f, "<circle cx='88' cy='86' r='26' fill='#bae6fd' opacity='0.28'/>")
    emit(f, "<circle cx='152' cy='84' r='28' fill='#bae6fd' opacity='0.28'/>")
    emit(f, "<circle cx='120' cy='62' r='32' fill='#e0f2fe' opacity='0.22'/>")
    # 下方星泉石槽与发光蓝液水面
    emit(f, "<polygon points='28,110 212,110 198,154 42,154' fill='#334155' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<ellipse cx='120' cy='112' rx='82' ry='12' fill='#0284c7' stroke='#7dd3fc' stroke-width='2.6'/>")
    # 垂直浸入星泉中的炽亮重剑刃
    emit(f, "<rect x='115' y='6' width='10' height='22' fill='#78350f' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<polygon points='94,26 146,26 138,36 102,36' fill='#eab308' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='108,36 132,36 128,116 112,116' fill='url(#rb_sword)' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<line x1='120' y1='40' x2='120' y2='112' stroke='#ffffff' stroke-width='2.8'/>")
    # 水面沸腾涟漪与升腾能量星粒
    emit(f, "<ellipse cx='120' cy='112' rx='36' ry='6' fill='none' stroke='#ffffff' stroke-width='2.4'/>")
    emit(f, "<path d='M86 96 Q76 68 92 44 M154 96 Q164 68 148 44' fill='none' stroke='#a5f3fc' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<circle cx='96' cy='54' r='3.5' fill='#fef08a'/>")
    emit(f, "<circle cx='144' cy='58' r='3.5' fill='#fef08a'/>")
    svg_close(f)
}

# 57. furnace — 熔炉：威严拱顶星铁锻炉喷吐白炽烈焰，炉身铭刻金符
function draw_furnace(    f) {
    f = out_path("furnace")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='fn_bg' cx='50%' cy='64%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#ea580c'/>")
    emit(f, "    <stop offset='55%' stop-color='#431407'/>")
    emit(f, "    <stop offset='100%' stop-color='#09070a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='fn_fire' cx='50%' cy='70%' r='58%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='40%' stop-color='#fde047'/>")
    emit(f, "    <stop offset='80%' stop-color='#f97316'/>")
    emit(f, "    <stop offset='100%' stop-color='#991b1b'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#fn_bg)'/>")
    # 烟囱与升腾火星
    emit(f, "<rect x='98' y='4' width='44' height='36' fill='#334155' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<rect x='90' y='8' width='60' height='10' fill='#475569' stroke='#090d1a' stroke-width='2.4'/>")
    # 雄伟拱顶熔炉铁壳
    emit(f, "<path d='M48 152 L56 64 C60 28 180 28 184 64 L192 152 Z' fill='#1e293b' stroke='#090d1a' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<path d='M62 66 L178 66' stroke='#eab308' stroke-width='4'/>")
    # 炉身两侧皇室金色铆钉与星纹
    emit(f, "<circle cx='72' cy='86' r='3.5' fill='#facc15'/>")
    emit(f, "<circle cx='168' cy='86' r='3.5' fill='#facc15'/>")
    emit(f, "<polygon points='120,38 124,48 134,52 124,56 120,66 116,56 106,52 116,48' fill='#facc15'/>")
    # 巨大拱形炉膛与熊熊白炽星焰
    emit(f, "<path d='M80 152 L80 104 C80 76 160 76 160 104 L160 152 Z' fill='url(#fn_fire)' stroke='#f59e0b' stroke-width='3.5'/>")
    # 炉膛铁栅栏与烈焰舌
    emit(f, "<path d='M94 150 Q104 106 120 124 Q134 94 146 150 Z' fill='#ffffff' opacity='0.85'/>")
    emit(f, "<line x1='104' y1='86' x2='104' y2='150' stroke='#090d1a' stroke-width='3.5'/>")
    emit(f, "<line x1='136' y1='86' x2='136' y2='150' stroke='#090d1a' stroke-width='3.5'/>")
    # 飞舞余烬
    emit(f, "<circle cx='42' cy='46' r='3.5' fill='#fde047'/>")
    emit(f, "<circle cx='198' cy='52' r='4' fill='#fb923c'/>")
    emit(f, "<circle cx='28' cy='96' r='3' fill='#f97316'/>")
    svg_close(f)
}

# 58. monologue — 独白：华丽聚光灯打下，高领披风储君于舞台中央张臂慷慨演说
function draw_monologue(    f) {
    f = out_path("monologue")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='ml_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#090714'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e1b4b'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='ml_spot' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef9c3' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='100%' stop-color='#facc15' stop-opacity='0.16'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ml_bg)'/>")
    # 两侧深红丝绒戏剧帷幕
    emit(f, "<path d='M0 0 L52 0 Q34 74 22 160 L0 160 Z' fill='#7f1d1d' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<path d='M240 0 L188 0 Q206 74 218 160 L240 160 Z' fill='#7f1d1d' stroke='#090d1a' stroke-width='2.6'/>")
    # 从穹顶倾泻而下的戏剧聚光灯光柱
    emit(f, "<polygon points='96,0 144,0 194,148 46,148' fill='url(#ml_spot)'/>")
    # 舞台地板椭圆光斑
    emit(f, "<ellipse cx='120' cy='144' rx='74' ry='14' fill='#fde047' opacity='0.45'/>")
    # 张开双臂沉醉演说的储君剪影
    emit(f, "<path d='M92 142 L106 86 L64 62 L70 54 L110 74 L130 74 L170 54 L176 62 L134 86 L148 142 Z' fill='#1e293b' stroke='#facc15' stroke-width='2.4' stroke-linejoin='round'/>")
    emit(f, "<polygon points='102,74 92,58 112,68' fill='#eab308'/>")
    emit(f, "<polygon points='138,74 148,58 128,68' fill='#eab308'/>")
    emit(f, "<circle cx='120' cy='58' r='10' fill='#0f172a' stroke='#fef08a' stroke-width='2.2'/>")
    emit(f, "<polygon points='110,51 114,40 120,47 126,40 130,51' fill='#facc15'/>")
    # 演说激荡出的金色气势声浪弧
    emit(f, "<path d='M86 38 Q74 48 86 58 M154 38 Q166 48 154 58' fill='none' stroke='#fef08a' stroke-width='2.4' stroke-linecap='round'/>")
    svg_close(f)
}

# 59. monarchs_gaze — 王之凝视：巨大冷峻的黄金竖瞳王者之眼占满画心震慑众敌
function draw_monarchs_gaze(    f) {
    f = out_path("monarchs_gaze")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='mg_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#581c87'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#06040d'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='mg_iris' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='60%' stop-color='#f59e0b'/>")
    emit(f, "    <stop offset='100%' stop-color='#9a3412'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#mg_bg)'/>")
    # 上方眉骨皇室星冠纹饰
    emit(f, "<polygon points='82,36 96,16 120,28 144,16 158,36 120,24' fill='#facc15' stroke='#090d1a' stroke-width='2'/>")
    # 巨大冷峻眼眶轮廓
    emit(f, "<path d='M18 80 Q120 14 222 80 Q120 146 18 80 Z' fill='#f8fafc' stroke='#facc15' stroke-width='4.5' stroke-linejoin='round'/>")
    emit(f, "<path d='M18 80 Q120 20 222 80' fill='none' stroke='#090d1a' stroke-width='3'/>")
    # 璀璨黄金虹膜
    emit(f, "<circle cx='120' cy='80' r='36' fill='url(#mg_iris)' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<circle cx='120' cy='80' r='26' fill='none' stroke='#fef08a' stroke-width='2' opacity='0.8'/>")
    # 锐利竖菱形王者瞳孔与星芒反光
    emit(f, "<polygon points='120,50 130,80 120,110 110,80' fill='#090714'/>")
    emit(f, "<circle cx='108' cy='68' r='6' fill='#ffffff'/>")
    emit(f, "<circle cx='132' cy='90' r='3' fill='#fef08a'/>")
    # 眼角向两侧荡开的威压紫金波纹
    emit(f, "<path d='M14 58 Q4 80 14 102 M226 58 Q236 80 226 102' fill='none' stroke='#c084fc' stroke-width='3' stroke-linecap='round'/>")
    svg_close(f)
}

# 60. royalties — 王国资产：堆积如山的星徽金币、宝石权杖与皇家羊皮契约
function draw_royalties(    f) {
    f = out_path("royalties")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ry_bg' cx='50%' cy='48%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#854d0e'/>")
    emit(f, "    <stop offset='55%' stop-color='#2e1065'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ry_bg)'/>")
    # 背后皇家羊皮税务卷轴
    emit(f, "<rect x='136' y='24' width='68' height='92' rx='4' fill='#fef3c7' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<rect x='130' y='18' width='80' height='12' rx='4' fill='#d97706' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<line x1='148' y1='46' x2='192' y2='46' stroke='#78350f' stroke-width='2.4'/>")
    emit(f, "<line x1='148' y1='60' x2='188' y2='60' stroke='#78350f' stroke-width='2.4'/>")
    emit(f, "<line x1='148' y1='74' x2='180' y2='74' stroke='#78350f' stroke-width='2.4'/>")
    emit(f, "<circle cx='182' cy='96' r='10' fill='#dc2626' stroke='#facc15' stroke-width='2.2'/>")
    # 斜倚的红宝石金权杖
    emit(f, "<line x1='38' y1='142' x2='106' y2='32' stroke='#eab308' stroke-width='6.5' stroke-linecap='round'/>")
    emit(f, "<circle cx='108' cy='28' r='13' fill='#facc15' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<polygon points='108,20 115,28 108,36 101,28' fill='#ef4444'/>")
    # 堆成金山的皇家金币堆
    emit(f, "<path d='M16 156 Q80 96 154 128 Q194 116 226 156 Z' fill='#ca8a04' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<ellipse cx='64' cy='132' rx='18' ry='7' fill='#facc15' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<ellipse cx='64' cy='124' rx='18' ry='7' fill='#fde047' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<ellipse cx='106' cy='138' rx='20' ry='8' fill='#facc15' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<ellipse cx='106' cy='129' rx='20' ry='8' fill='#fef08a' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<ellipse cx='150' cy='140' rx='18' ry='7' fill='#fde047' stroke='#090d1a' stroke-width='2'/>")
    # 闪耀金光星芒
    emit(f, "<polygon points='48,54 51,62 59,65 51,68 48,76 45,68 37,65 45,62' fill='#ffffff'/>")
    emit(f, "<polygon points='118,86 121,94 129,97 121,100 118,108 115,100 107,97 115,94' fill='#fef08a'/>")
    svg_close(f)
}

# 61. kingly_punch — 王者之拳：镶嵌红宝皇冠重甲铁拳正面重击，层叠递增金色拳影
function draw_kingly_punch(    f) {
    f = out_path("kingly_punch")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='kp_bg' cx='60%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#9a3412'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='kp_gold' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fef9c3'/>")
    emit(f, "    <stop offset='50%' stop-color='#facc15'/>")
    emit(f, "    <stop offset='100%' stop-color='#b45309'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#kp_bg)'/>")
    # 层层递增的金色拳影冲击波（呼应每次抽到伤害+4）
    emit(f, "<path d='M166 24 C204 42 204 118 166 136' fill='none' stroke='#f97316' stroke-width='6' stroke-linecap='round' opacity='0.6'/>")
    emit(f, "<path d='M190 14 C232 38 232 122 190 146' fill='none' stroke='#fde047' stroke-width='4.5' stroke-linecap='round' opacity='0.75'/>")
    # 后方蓄力残影拳（半透明）
    emit(f, "<rect x='30' y='52' width='56' height='56' rx='10' fill='#eab308' opacity='0.28'/>")
    emit(f, "<rect x='58' y='46' width='64' height='68' rx='12' fill='#facc15' opacity='0.42'/>")
    # 巨大的镶宝皇家铁拳特写（透视放大冲向右侧）
    emit(f, "<path d='M80 42 L152 34 L170 50 L170 110 L150 126 L80 118 Z' fill='url(#kp_gold)' stroke='#090d1a' stroke-width='3.4' stroke-linejoin='round'/>")
    # 四指金属指节护甲
    emit(f, "<rect x='132' y='38' width='34' height='19' rx='5' fill='#fde047' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<rect x='134' y='59' width='36' height='20' rx='5' fill='#facc15' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<rect x='134' y='81' width='36' height='20' rx='5' fill='#eab308' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<rect x='130' y='103' width='34' height='18' rx='5' fill='#ca8a04' stroke='#090d1a' stroke-width='2.4'/>")
    # 拳背王冠浮雕与红宝石
    emit(f, "<polygon points='92,94 96,64 106,78 114,62 122,78 126,94' fill='#1e3a8a' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<circle cx='110' cy='82' r='5' fill='#ef4444' stroke='#fef08a' stroke-width='1.5'/>")
    svg_close(f)
}

# 62. kingly_kick — 王者之踢：星金重甲战靴凌空凌厉扫踢，划出巨大炽金新月气刃
function draw_kingly_kick(    f) {
    f = out_path("kingly_kick")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='kk_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='55%' stop-color='#312e81'/>")
    emit(f, "    <stop offset='100%' stop-color='#451a03'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='kk_wave' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='45%' stop-color='#fde047'/>")
    emit(f, "    <stop offset='100%' stop-color='#f97316'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#kk_bg)'/>")
    # 巨大弧形金色扫踢气刃
    emit(f, "<path d='M138 14 C216 32 232 104 166 150 C200 106 192 52 138 14 Z' fill='url(#kk_wave)' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<path d='M116 26 C182 46 192 104 140 140' fill='none' stroke='#38bdf8' stroke-width='3.5' stroke-linecap='round' opacity='0.75'/>")
    # 凌空飞踢的皇家蓝紫腿铠与炽金星翼战靴
    emit(f, "<polygon points='8,128 96,74 114,104 28,158' fill='#1e3a8a' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<path d='M90 70 L146 36 L176 74 L152 96 L112 106 Z' fill='#facc15' stroke='#090d1a' stroke-width='3.2' stroke-linejoin='round'/>")
    # 战靴跟部银翼饰件与底纹
    emit(f, "<polygon points='82,78 52,58 76,62 60,44 96,68' fill='#e0f2fe' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<line x1='146' y1='38' x2='174' y2='72' stroke='#92400e' stroke-width='4'/>")
    # 破风速度线与火花
    emit(f, "<line x1='18' y1='42' x2='74' y2='42' stroke='#fde047' stroke-width='2.5' opacity='0.6'/>")
    emit(f, "<line x1='12' y1='72' x2='58' y2='72' stroke='#7dd3fc' stroke-width='2.5' opacity='0.6'/>")
    emit(f, "<polygon points='196,68 200,78 210,82 200,86 196,96 192,86 182,82 192,78' fill='#ffffff'/>")
    svg_close(f)
}

# 63. orbit — 环绕轨道：黄金恒星居中，四枚能量卫星沿四条交叉发光轨道循环运转
function draw_orbit(    f) {
    f = out_path("orbit")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ob_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#020617'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='ob_sun' cx='42%' cy='42%' r='56%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='45%' stop-color='#fde047'/>")
    emit(f, "    <stop offset='100%' stop-color='#d97706'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#ob_bg)'/>")
    # 四条精巧倾角交叉能量轨道
    emit(f, "<ellipse cx='120' cy='80' rx='96' ry='32' transform='rotate(-16 120 80)' fill='none' stroke='#38bdf8' stroke-width='2.5' opacity='0.8'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='96' ry='32' transform='rotate(16 120 80)' fill='none' stroke='#c084fc' stroke-width='2.5' opacity='0.8'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='66' ry='58' fill='none' stroke='#facc15' stroke-width='2.2' opacity='0.65'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='40' ry='68' fill='none' stroke='#7dd3fc' stroke-width='2' opacity='0.55'/>")
    # 中央黄金恒星
    emit(f, "<circle cx='120' cy='80' r='22' fill='url(#ob_sun)' stroke='#090d1a' stroke-width='2.8'/>")
    # 四枚沿轨飞驰的发光能量卫星（呼应每花4能量得1能量）
    emit(f, "<circle cx='34' cy='58' r='8' fill='#38bdf8' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<circle cx='206' cy='102' r='8' fill='#38bdf8' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<circle cx='178' cy='38' r='7.5' fill='#facc15' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<circle cx='62' cy='122' r='7.5' fill='#e879f9' stroke='#090d1a' stroke-width='2'/>")
    # 轨道流动方向小箭头
    emit(f, "<polygon points='120,16 130,22 120,28' fill='#fef08a'/>")
    emit(f, "<polygon points='120,144 110,138 120,132' fill='#fef08a'/>")
    svg_close(f)
}

# 64. collision_course — 碰撞轨迹：蓝焰与橙焰双陨石沿交叉轨线迎头对撞碎屑飞溅
function draw_collision_course(    f) {
    f = out_path("collision_course")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='cc_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#7c2d12'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#040612'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#cc_bg)'/>")
    # 两条迎头相撞的炽烈尾迹轨线
    emit(f, "<polygon points='0,16 26,0 118,74 102,90' fill='#38bdf8' opacity='0.55'/>")
    emit(f, "<polygon points='240,144 214,160 122,86 138,70' fill='#f97316' opacity='0.55'/>")
    # 中心猛烈撞击爆发火花
    emit(f, "<polygon points='120,30 130,66 168,54 138,80 164,116 126,94 114,134 108,94 74,104 102,78 78,44 112,68' fill='#fef08a'/>")
    emit(f, "<circle cx='120' cy='80' r='16' fill='#ffffff'/>")
    # 左上俯冲而来的冰蓝星陨
    emit(f, "<polygon points='54,48 84,38 106,62 96,86 64,84 48,66' fill='#475569' stroke='#7dd3fc' stroke-width='2.8' stroke-linejoin='round'/>")
    # 右下逆冲而来的炽橙熔岩星陨
    emit(f, "<polygon points='136,76 172,72 192,98 178,124 146,122 132,98' fill='#7c2d12' stroke='#fb923c' stroke-width='2.8' stroke-linejoin='round'/>")
    # 撞击四散的陨石碎屑块（呼应添加碎屑）
    emit(f, "<polygon points='146,24 162,20 156,36' fill='#94a3b8' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='184,40 198,34 196,48' fill='#64748b' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='46,112 64,106 58,124' fill='#94a3b8' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='82,130 98,128 90,142' fill='#64748b' stroke='#090d1a' stroke-width='1.8'/>")
    svg_close(f)
}

# 65. quasar — 类星体：耀眼白金吸积盘横卧中央，上下喷射巨型蓝紫相对论喷流
function draw_quasar(    f) {
    f = out_path("quasar")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='qs_bg' cx='50%' cy='50%' r='72%'>")
    emit(f, "    <stop offset='0%' stop-color='#312e81'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#02040a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='qs_jet' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#a855f7' stop-opacity='0.2'/>")
    emit(f, "    <stop offset='50%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='100%' stop-color='#38bdf8' stop-opacity='0.2'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#qs_bg)'/>")
    # 贯穿天地的垂直巨型相对论双喷流
    emit(f, "<polygon points='96,0 144,0 128,80 144,160 96,160 112,80' fill='url(#qs_jet)' opacity='0.85'/>")
    emit(f, "<line x1='120' y1='0' x2='120' y2='160' stroke='#ffffff' stroke-width='6'/>")
    # 横卧中央的炽亮多环吸积盘
    emit(f, "<ellipse cx='120' cy='80' rx='106' ry='24' fill='#7c3aed' opacity='0.4'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='88' ry='18' fill='none' stroke='#38bdf8' stroke-width='4.5'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='66' ry='13' fill='none' stroke='#facc15' stroke-width='4'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='42' ry='8' fill='#fef08a'/>")
    # 中心极亮类星体核心与三道星晕
    emit(f, "<circle cx='120' cy='80' r='18' fill='#ffffff'/>")
    emit(f, "<circle cx='46' cy='38' r='3' fill='#e9d5ff'/>")
    emit(f, "<circle cx='194' cy='36' r='3' fill='#7dd3fc'/>")
    emit(f, "<circle cx='198' cy='124' r='3' fill='#fef08a'/>")
    svg_close(f)
}

# 66. particle_wall — 粒子墙：悬浮发光六边形能量粒子严密拼接的蓝金光子城墙
function draw_particle_wall(    f) {
    f = out_path("particle_wall")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='pw_bg' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#020617'/>")
    emit(f, "    <stop offset='50%' stop-color='#0c4a6e'/>")
    emit(f, "    <stop offset='100%' stop-color='#0f172a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#pw_bg)'/>")
    # 垂直光幕底光
    emit(f, "<rect x='66' y='8' width='108' height='144' fill='#0284c7' opacity='0.22'/>")
    # 严密拼接的六边形能量粒子矩阵（3 列错落排布）
    emit(f, "<g stroke-width='2.6' stroke-linejoin='round'>")
    emit(f, "  <polygon points='84,18 102,28 102,48 84,58 66,48 66,28' fill='#0369a1' stroke='#7dd3fc'/>")
    emit(f, "  <polygon points='84,62 102,72 102,92 84,102 66,92 66,72' fill='#0284c7' stroke='#bae6fd'/>")
    emit(f, "  <polygon points='84,106 102,116 102,136 84,146 66,136 66,116' fill='#0369a1' stroke='#7dd3fc'/>")
    emit(f, "  <polygon points='120,38 138,48 138,68 120,78 102,68 102,48' fill='#0ea5e9' stroke='#fef08a'/>")
    emit(f, "  <polygon points='120,82 138,92 138,112 120,122 102,112 102,92' fill='#38bdf8' stroke='#ffffff'/>")
    emit(f, "  <polygon points='156,18 174,28 174,48 156,58 138,48 138,28' fill='#0369a1' stroke='#7dd3fc'/>")
    emit(f, "  <polygon points='156,62 174,72 174,92 156,102 138,92 138,72' fill='#0284c7' stroke='#bae6fd'/>")
    emit(f, "  <polygon points='156,106 174,116 174,136 156,146 138,136 138,116' fill='#0369a1' stroke='#7dd3fc'/>")
    emit(f, "</g>")
    # 飞向墙体补齐的游离发光粒子
    emit(f, "<polygon points='34,68 46,74 46,88 34,94 22,88 22,74' fill='#facc15' stroke='#ffffff' stroke-width='2'/>")
    emit(f, "<line x1='48' y1='81' x2='62' y2='81' stroke='#fef08a' stroke-width='2.5'/>")
    emit(f, "<polygon points='206,68 218,74 218,88 206,94 194,88 194,74' fill='#38bdf8' stroke='#ffffff' stroke-width='2'/>")
    emit(f, "<line x1='178' y1='81' x2='192' y2='81' stroke='#bae6fd' stroke-width='2.5'/>")
    svg_close(f)
}

# 67. child_of_the_stars — 群星之子：星袍少年安坐弯月之上，旋转群星织成护环
function draw_child_of_the_stars(    f) {
    f = out_path("child_of_the_stars")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='cos_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#312e81'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#060714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#cos_bg)'/>")
    # 环绕庇护的柔和金色星光防护圈
    emit(f, "<circle cx='120' cy='80' r='64' fill='none' stroke='#fde047' stroke-width='2.4' opacity='0.65'/>")
    emit(f, "<circle cx='120' cy='80' r='52' fill='#facc15' opacity='0.12'/>")
    # 巨大金银弯月摇篮
    emit(f, "<path d='M78 44 C56 74 68 124 114 134 C146 142 178 122 184 92 C164 112 130 116 106 100 C86 86 80 64 78 44 Z' fill='#fde047' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    # 安坐于弯月怀抱中的星袍少年剪影
    emit(f, "<path d='M104 106 C106 84 114 74 124 74 C134 74 142 84 142 106 L128 112 L104 106 Z' fill='#1e3a8a' stroke='#bae6fd' stroke-width='2.2'/>")
    emit(f, "<circle cx='124' cy='62' r='11' fill='#0f172a' stroke='#fef08a' stroke-width='2.2'/>")
    emit(f, "<circle cx='124' cy='90' r='5' fill='#ffffff'/>")
    # 围绕在防护圈上的五颗守护星芒
    emit(f, "<polygon points='120,10 123,18 131,20 123,22 120,30 117,22 109,20 117,18' fill='#ffffff'/>")
    emit(f, "<polygon points='184,48 187,54 193,56 187,58 184,64 181,58 175,56 181,54' fill='#fef08a'/>")
    emit(f, "<polygon points='56,64 59,70 65,72 59,74 56,80 53,74 47,72 53,70' fill='#7dd3fc'/>")
    emit(f, "<circle cx='66' cy='124' r='4' fill='#fde047'/>")
    emit(f, "<circle cx='178' cy='122' r='4' fill='#bae6fd'/>")
    svg_close(f)
}

# 68. cloak_of_stars — 群星斗篷：迎风舒展的深蓝丝绒星穹长披风，金边星扣缀满星座
function draw_cloak_of_stars(    f) {
    f = out_path("cloak_of_stars")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='cls_bg' cx='50%' cy='46%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='60%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#030712'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='cls_velvet' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#312e81'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090d1a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#cls_bg)'/>")
    # 迎风舒展如羽翼般的华丽皇家披风
    emit(f, "<path d='M92 26 Q120 38 148 26 L212 96 Q172 146 120 144 Q68 146 28 96 Z' fill='url(#cls_velvet)' stroke='#facc15' stroke-width='3.6' stroke-linejoin='round'/>")
    # 披风内衬璀璨星空星座连线
    emit(f, "<polyline points='66,94 94,76 120,98 148,72 176,96' fill='none' stroke='#7dd3fc' stroke-width='1.8' opacity='0.8'/>")
    emit(f, "<polyline points='94,76 120,58 148,72' fill='none' stroke='#fde047' stroke-width='1.6' opacity='0.75'/>")
    # 披风内闪烁群星
    emit(f, "<circle cx='66' cy='94' r='3.2' fill='#fef08a'/>")
    emit(f, "<circle cx='94' cy='76' r='3.8' fill='#ffffff'/>")
    emit(f, "<circle cx='120' cy='98' r='4.2' fill='#fde047'/>")
    emit(f, "<circle cx='148' cy='72' r='3.8' fill='#ffffff'/>")
    emit(f, "<circle cx='176' cy='96' r='3.2' fill='#7dd3fc'/>")
    emit(f, "<circle cx='120' cy='58' r='3.5' fill='#facc15'/>")
    emit(f, "<circle cx='88' cy='120' r='2.5' fill='#bae6fd'/>")
    emit(f, "<circle cx='152' cy='120' r='2.5' fill='#fef08a'/>")
    # 华丽高领与黄金星芒斗篷搭扣
    emit(f, "<path d='M82 28 L96 14 L120 26 L144 14 L158 28 L142 40 L98 40 Z' fill='#1e3a8a' stroke='#facc15' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<circle cx='120' cy='34' r='9' fill='#eab308' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<polygon points='120,27 122,32 127,34 122,36 120,41 118,36 113,34 118,32' fill='#ffffff'/>")
    svg_close(f)
}

# 69. royal_gamble — 胜券在王：三枚皇家金骰与星王牌腾空掷出，爆出九星辉芒
function draw_royal_gamble(    f) {
    f = out_path("royal_gamble")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='rg_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#581c87'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090512'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#rg_bg)'/>")
    # 背后腾空展开的皇家星王牌
    emit(f, "<rect x='92' y='16' width='56' height='80' rx='6' transform='rotate(-8 120 56)' fill='#fef9c3' stroke='#eab308' stroke-width='3'/>")
    emit(f, "<polygon points='120,34 125,48 139,53 125,58 120,72 115,58 101,53 115,48' fill='#b45309'/>")
    # 三枚透视立体黄金皇家骰子滚落
    # 左骰
    emit(f, "<polygon points='46,84 74,72 96,86 68,98' fill='#fef08a' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='46,84 68,98 68,128 46,114' fill='#eab308' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='68,98 96,86 96,116 68,128' fill='#b45309' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='71' cy='85' r='3' fill='#090d1a'/>")
    emit(f, "<circle cx='57' cy='106' r='2.8' fill='#090d1a'/>")
    emit(f, "<circle cx='82' cy='107' r='2.8' fill='#fef08a'/>")
    # 右骰
    emit(f, "<polygon points='144,82 174,70 196,86 166,98' fill='#fef08a' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='144,82 166,98 166,128 144,112' fill='#eab308' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='166,98 196,86 196,116 166,128' fill='#b45309' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='162' cy='84' r='2.6' fill='#090d1a'/>")
    emit(f, "<circle cx='178' cy='84' r='2.6' fill='#090d1a'/>")
    emit(f, "<circle cx='155' cy='105' r='2.8' fill='#dc2626'/>")
    # 居中前景金骰
    emit(f, "<rect x='102' y='102' width='36' height='36' rx='6' fill='#fde047' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<circle cx='112' cy='112' r='3' fill='#dc2626'/>")
    emit(f, "<circle cx='128' cy='112' r='3' fill='#dc2626'/>")
    emit(f, "<circle cx='120' cy='120' r='3.2' fill='#dc2626'/>")
    emit(f, "<circle cx='112' cy='128' r='3' fill='#dc2626'/>")
    emit(f, "<circle cx='128' cy='128' r='3' fill='#dc2626'/>")
    # 迸射而出的璀璨星芒
    emit(f, "<circle cx='46' cy='38' r='4' fill='#fef08a'/>")
    emit(f, "<circle cx='194' cy='36' r='4.5' fill='#facc15'/>")
    emit(f, "<circle cx='212' cy='66' r='3.5' fill='#ffffff'/>")
    emit(f, "<circle cx='28' cy='68' r='3.5' fill='#c084fc'/>")
    svg_close(f)
}

# 70. devastate — 葬送：毁天灭地的猩红紫黑陨星光柱垂直劈碎荒原张开深渊
function draw_devastate(    f) {
    f = out_path("devastate")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='dv_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#2e1065'/>")
    emit(f, "    <stop offset='55%' stop-color='#450a0a'/>")
    emit(f, "    <stop offset='100%' stop-color='#09040a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='dv_beam' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#991b1b'/>")
    emit(f, "    <stop offset='50%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='100%' stop-color='#991b1b'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#dv_bg)'/>")
    # 毁灭性垂直天降巨光柱
    emit(f, "<polygon points='84,0 156,0 168,128 72,128' fill='#dc2626' opacity='0.55'/>")
    emit(f, "<polygon points='100,0 140,0 146,128 94,128' fill='url(#dv_beam)'/>")
    emit(f, "<rect x='115' y='0' width='10' height='130' fill='#ffffff'/>")
    # 被彻底轰塌劈裂的荒原两侧悬崖与吞噬深渊
    emit(f, "<polygon points='0,104 66,112 96,160 0,160' fill='#1c1917' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<polygon points='240,104 174,112 144,160 240,160' fill='#1c1917' stroke='#090d1a' stroke-width='3'/>")
    # 爆炸蘑菇震波环与飞起巨石
    emit(f, "<ellipse cx='120' cy='124' rx='92' ry='18' fill='none' stroke='#f97316' stroke-width='4.5'/>")
    emit(f, "<ellipse cx='120' cy='124' rx='54' ry='10' fill='#fef08a' opacity='0.85'/>")
    emit(f, "<polygon points='40,76 58,64 62,84 44,90' fill='#292524' stroke='#ef4444' stroke-width='2'/>")
    emit(f, "<polygon points='184,70 202,62 206,82 186,86' fill='#292524' stroke='#ef4444' stroke-width='2'/>")
    emit(f, "<polyline points='66,24 84,54 74,78' fill='none' stroke='#f472b6' stroke-width='3'/>")
    emit(f, "<polyline points='174,24 156,54 166,78' fill='none' stroke='#f472b6' stroke-width='3'/>")
    svg_close(f)
}

# 71. void_form — 虚空形态：储君化身深邃星渊剪影，体内显现宇宙银河头顶裂空星冕
function draw_void_form(    f) {
    f = out_path("void_form")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='vf_bg' cx='50%' cy='46%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4c1d95'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#030208'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='vf_body' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#090414'/>")
    emit(f, "    <stop offset='55%' stop-color='#2e1065'/>")
    emit(f, "    <stop offset='100%' stop-color='#020617'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#vf_bg)'/>")
    # 虚空裂隙旋转光轮
    emit(f, "<ellipse cx='120' cy='80' rx='84' ry='64' fill='none' stroke='#a855f7' stroke-width='3' opacity='0.6'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='66' ry='48' fill='none' stroke='#e879f9' stroke-width='2' opacity='0.7'/>")
    # 漂浮升空的虚空化身躯体轮廓
    emit(f, "<path d='M78 160 L88 86 L62 66 L72 56 L100 72 L140 72 L168 56 L178 66 L152 86 L162 160 Z' fill='url(#vf_body)' stroke='#c084fc' stroke-width='2.8' stroke-linejoin='round'/>")
    # 躯体内部宇宙银河与星点
    emit(f, "<path d='M96 146 Q120 108 144 88' fill='none' stroke='#38bdf8' stroke-width='6' stroke-linecap='round' opacity='0.5'/>")
    emit(f, "<circle cx='110' cy='102' r='2.5' fill='#ffffff'/>")
    emit(f, "<circle cx='132' cy='116' r='3' fill='#fef08a'/>")
    emit(f, "<circle cx='116' cy='132' r='2.2' fill='#7dd3fc'/>")
    emit(f, "<circle cx='128' cy='92' r='2.4' fill='#e879f9'/>")
    # 虚空头颅与炽亮双眸
    emit(f, "<circle cx='120' cy='54' r='16' fill='#05020d' stroke='#e879f9' stroke-width='2.6'/>")
    emit(f, "<polygon points='110,54 117,51 116,57' fill='#ffffff'/>")
    emit(f, "<polygon points='130,54 123,51 124,57' fill='#ffffff'/>")
    # 头顶断裂悬浮的紫金裂空星冕
    emit(f, "<polygon points='94,30 102,10 112,26' fill='#facc15' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='114,24 120,4 126,24' fill='#fef08a' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<polygon points='128,26 138,10 146,30' fill='#facc15' stroke='#090d1a' stroke-width='1.8'/>")
    svg_close(f)
}

# 72. supermassive — 超质量体：体积极度庞大暗紫炽金巨星天体压迫画幅吸附群星
function draw_supermassive(    f) {
    f = out_path("supermassive")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='sm_bg' cx='50%' cy='55%' r='75%'>")
    emit(f, "    <stop offset='0%' stop-color='#7c2d12'/>")
    emit(f, "    <stop offset='60%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#03020a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='sm_orb' cx='42%' cy='36%' r='62%'>")
    emit(f, "    <stop offset='0%' stop-color='#f59e0b'/>")
    emit(f, "    <stop offset='50%' stop-color='#7c3aed'/>")
    emit(f, "    <stop offset='100%' stop-color='#0f0720'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#sm_bg)'/>")
    # 被引力强烈拉扯扭曲的重力场弧线
    emit(f, "<path d='M0 32 Q120 76 240 32' fill='none' stroke='#a855f7' stroke-width='2.5' opacity='0.65'/>")
    emit(f, "<path d='M0 14 Q120 62 240 14' fill='none' stroke='#facc15' stroke-width='2' opacity='0.55'/>")
    # 占据画面大半的压迫感巨型超质量天体
    emit(f, "<circle cx='120' cy='112' r='74' fill='url(#sm_orb)' stroke='#fef08a' stroke-width='3.5'/>")
    emit(f, "<path d='M58 96 Q120 128 182 96' fill='none' stroke='#fde047' stroke-width='3' opacity='0.65'/>")
    emit(f, "<path d='M74 134 Q120 154 166 134' fill='none' stroke='#e879f9' stroke-width='2.6' opacity='0.6'/>")
    # 环绕吸附而被撕碎坠落的众多小天体与星屑流
    emit(f, "<path d='M22 66 Q62 56 88 70' fill='none' stroke='#38bdf8' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<circle cx='26' cy='64' r='6' fill='#7dd3fc' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<path d='M218 58 Q178 52 152 68' fill='none' stroke='#fb923c' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<circle cx='214' cy='58' r='7' fill='#f97316' stroke='#090d1a' stroke-width='1.8'/>")
    emit(f, "<circle cx='120' cy='24' r='5' fill='#fef08a'/>")
    emit(f, "<line x1='120' y1='29' x2='120' y2='44' stroke='#fef08a' stroke-width='2.4'/>")
    svg_close(f)
}

# 73. bombardment — 轰击：高空轨道星环炮阵齐射，白炽光弹倾泻炸裂地面
function draw_bombardment(    f) {
    f = out_path("bombardment")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='bm_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#020617'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e293b'/>")
    emit(f, "    <stop offset='100%' stop-color='#7c2d12'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#bm_bg)'/>")
    # 高空轨道星金战舰阵列剪影
    emit(f, "<polygon points='28,18 76,12 88,24 38,28' fill='#eab308' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<polygon points='94,14 148,10 156,22 100,26' fill='#facc15' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<polygon points='162,18 212,14 204,28 158,26' fill='#eab308' stroke='#090d1a' stroke-width='2.2'/>")
    # 垂直倾泻的多道轨道轰击光弹束
    emit(f, "<polygon points='54,26 62,26 70,132 46,132' fill='#f97316' opacity='0.8'/>")
    emit(f, "<line x1='58' y1='26' x2='58' y2='132' stroke='#fef08a' stroke-width='4'/>")
    emit(f, "<polygon points='116,24 128,24 138,142 106,142' fill='#f59e0b' opacity='0.88'/>")
    emit(f, "<line x1='122' y1='24' x2='122' y2='142' stroke='#ffffff' stroke-width='5.5'/>")
    emit(f, "<polygon points='180,26 188,26 196,130 172,130' fill='#f97316' opacity='0.8'/>")
    emit(f, "<line x1='184' y1='26' x2='184' y2='130' stroke='#fef08a' stroke-width='4'/>")
    # 地面连环爆破火球
    emit(f, "<circle cx='58' cy='136' r='22' fill='#ea580c' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<circle cx='58' cy='136' r='11' fill='#fef08a'/>")
    emit(f, "<circle cx='122' cy='144' r='28' fill='#f97316' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='122' cy='144' r='15' fill='#ffffff'/>")
    emit(f, "<circle cx='184' cy='136' r='22' fill='#ea580c' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<circle cx='184' cy='136' r='11' fill='#fef08a'/>")
    svg_close(f)
}

# 74. glow — 辉光：悬空的古典金丝星晶提灯散发温暖金黄光晕与星尘蝶点
function draw_glow(    f) {
    f = out_path("glow")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='gw_bg' cx='50%' cy='52%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#a16207'/>")
    emit(f, "    <stop offset='48%' stop-color='#1e293b'/>")
    emit(f, "    <stop offset='100%' stop-color='#060714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='gw_light' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='45%' stop-color='#fef08a' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='100%' stop-color='#f59e0b' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#gw_bg)'/>")
    # 温暖扩散的大光晕
    emit(f, "<circle cx='120' cy='84' r='66' fill='url(#gw_light)'/>")
    # 悬吊灯链与拱顶提环
    emit(f, "<line x1='120' y1='0' x2='120' y2='24' stroke='#eab308' stroke-width='3.5'/>")
    emit(f, "<circle cx='120' cy='28' r='6' fill='none' stroke='#facc15' stroke-width='3'/>")
    # 古典六角金丝星晶提灯框架
    emit(f, "<polygon points='92,46 120,32 148,46' fill='#b45309' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='96,46 144,46 138,118 102,118' fill='#fef9c3' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='96,118 144,118 128,136 112,136' fill='#b45309' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<line x1='110' y1='46' x2='112' y2='118' stroke='#92400e' stroke-width='2.6'/>")
    emit(f, "<line x1='130' y1='46' x2='128' y2='118' stroke='#92400e' stroke-width='2.6'/>")
    # 灯芯悬浮璀璨小星体
    emit(f, "<polygon points='120,66 124,78 136,82 124,86 120,98 116,86 104,82 116,78' fill='#ffffff' stroke='#f59e0b' stroke-width='1.5'/>")
    # 提灯周围环绕起舞的光点与光蝶
    emit(f, "<path d='M60 66 Q70 54 74 66 Q70 76 60 66 Z' fill='#fef08a'/>")
    emit(f, "<path d='M180 68 Q170 56 166 68 Q170 78 180 68 Z' fill='#fef08a'/>")
    emit(f, "<circle cx='66' cy='112' r='3.5' fill='#fde047'/>")
    emit(f, "<circle cx='176' cy='106' r='3.5' fill='#fde047'/>")
    svg_close(f)
}

# 75. radiate — 辐射：太阳核心球体向 360 度均匀爆发十二道锯齿炽金辐射光刺
function draw_radiate(    f) {
    f = out_path("radiate")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='rd_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#ea580c'/>")
    emit(f, "    <stop offset='55%' stop-color='#451a03'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#rd_bg)'/>")
    # 十二道环绕全向的锐利炽金辐射锯齿光刺
    emit(f, "<polygon points='120,6 128,46 164,16 144,54 198,38 156,68 224,80 156,92 198,122 144,106 164,144 128,114 120,154 112,114 76,144 96,106 42,122 84,92 16,80 84,68 42,38 96,54 76,16 112,46' fill='#facc15' stroke='#090d1a' stroke-width='2.2' stroke-linejoin='round'/>")
    # 热浪同心圆环
    emit(f, "<circle cx='120' cy='80' r='58' fill='none' stroke='#fef08a' stroke-width='2.4' opacity='0.7'/>")
    emit(f, "<circle cx='120' cy='80' r='40' fill='none' stroke='#f97316' stroke-width='3' opacity='0.85'/>")
    # 中心剧烈聚变核球
    emit(f, "<circle cx='120' cy='80' r='26' fill='#fb923c' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<circle cx='120' cy='80' r='16' fill='#fef9c3'/>")
    emit(f, "<circle cx='120' cy='80' r='8' fill='#ffffff'/>")
    svg_close(f)
}

# 76. crash_landing — 迫降：燃火冒烟的皇家星舟斜坠犁地，机翼折断碎屑满天
function draw_crash_landing(    f) {
    f = out_path("crash_landing")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='cl_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='55%' stop-color='#7c2d12'/>")
    emit(f, "    <stop offset='100%' stop-color='#1c1917'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#cl_bg)'/>")
    # 右上拖曳的滚滚黑烟与烈焰尾迹
    emit(f, "<path d='M132 70 Q176 46 236 10 L240 40 Q182 68 144 88 Z' fill='#f97316' opacity='0.75'/>")
    emit(f, "<circle cx='194' cy='26' r='18' fill='#334155' opacity='0.7'/>")
    emit(f, "<circle cx='168' cy='46' r='14' fill='#475569' opacity='0.65'/>")
    # 被犁开的龟裂焦土沟壑
    emit(f, "<polygon points='0,114 240,126 240,160 0,160' fill='#292524' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<polygon points='20,122 108,118 92,148 6,144' fill='#090d1a'/>")
    # 斜插地面的皇家星金星舟机身
    emit(f, "<polygon points='46,126 146,52 170,74 74,136' fill='#eab308' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='84,96 122,70 132,80 96,106' fill='#38bdf8' stroke='#090d1a' stroke-width='2.2'/>")
    # 折断飞起的一侧星舟机翼
    emit(f, "<polygon points='114,42 152,22 156,42 122,54' fill='#cbd5e1' stroke='#090d1a' stroke-width='2.4'/>")
    # 撞地激起的漫天岩石与金属碎屑（呼应用碎屑填满手牌）
    emit(f, "<polygon points='18,98 34,88 40,104' fill='#78716c' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='48,74 64,66 66,82' fill='#a8a29e' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='164,104 182,94 186,112' fill='#78716c' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='198,92 214,84 216,100' fill='#94a3b8' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<circle cx='54' cy='124' r='16' fill='#fef08a' opacity='0.85'/>")
    svg_close(f)
}

# 77. seeking_edge — 追踪之刃：带光翼的君王之剑划出灵动S轨，连续锁定多个十字准星
function draw_seeking_edge(    f) {
    f = out_path("seeking_edge")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='se_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#090d1a'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#312e81'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#se_bg)'/>")
    # 三个红色星辰锁定准星（呼应对所有敌人造成伤害）
    emit(f, "<g stroke='#f87171' stroke-width='2.2' fill='none'>")
    emit(f, "  <circle cx='52' cy='112' r='15'/>")
    emit(f, "  <line x1='52' y1='92' x2='52' y2='132'/>")
    emit(f, "  <line x1='32' y1='112' x2='72' y2='112'/>")
    emit(f, "  <circle cx='120' cy='46' r='15'/>")
    emit(f, "  <line x1='120' y1='26' x2='120' y2='66'/>")
    emit(f, "  <line x1='100' y1='46' x2='140' y2='46'/>")
    emit(f, "  <circle cx='192' cy='106' r='15'/>")
    emit(f, "  <line x1='192' y1='86' x2='192' y2='126'/>")
    emit(f, "  <line x1='172' y1='106' x2='212' y2='106'/>")
    emit(f, "</g>")
    # 灵动高速穿梭三靶的金色剑气 S 形追踪轨迹
    emit(f, "<path d='M10 132 C46 138 42 84 68 74 C98 62 96 34 126 46 C154 58 148 118 192 106' fill='none' stroke='#facc15' stroke-width='6.5' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<path d='M10 132 C46 138 42 84 68 74 C98 62 96 34 126 46 C154 58 148 118 192 106' fill='none' stroke='#ffffff' stroke-width='2.2' stroke-linecap='round'/>")
    # 飞行中带翼的君王之剑主体（正精准刺向右侧目标）
    emit(f, "<polygon points='154,94 172,72 178,94' fill='#fde047' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='154,114 172,136 178,114' fill='#fde047' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<polygon points='168,96 226,104 168,112 160,104' fill='#ffffff' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    svg_close(f)
}

# 78. the_smith — 铸剑者：魁梧星界大铁匠高举燃烧巨锤，在巨砧上锻造万丈光剑
function draw_the_smith(    f) {
    f = out_path("the_smith")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='tsm_bg' cx='50%' cy='55%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#ea580c'/>")
    emit(f, "    <stop offset='55%' stop-color='#3b0764'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#tsm_bg)'/>")
    # 传奇巨剑升腾的耀眼金光背景放射
    emit(f, "<polygon points='120,118 32,20 74,10 120,96 166,10 208,20' fill='#fef08a' opacity='0.28'/>")
    # 魁梧星界大铁匠高大剪影（左后方高举重锤）
    emit(f, "<path d='M32 158 L40 82 L76 68 L104 82 L108 158 Z' fill='#1e293b' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<circle cx='72' cy='54' r='13' fill='#0f172a' stroke='#f59e0b' stroke-width='2.4'/>")
    # 铁匠高举的燃烧锻造巨锤
    emit(f, "<line x1='88' y1='78' x2='128' y2='24' stroke='#78350f' stroke-width='6' stroke-linecap='round'/>")
    emit(f, "<polygon points='108,16 146,12 152,38 114,42' fill='#facc15' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    # 右前方巨型星砧与光芒万丈的铸造神剑（呼应铸造 30）
    emit(f, "<polygon points='100,126 218,126 202,156 114,156' fill='#334155' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<polygon points='92,112 206,104 226,114 206,124 92,124' fill='#ffffff' stroke='#f59e0b' stroke-width='3' stroke-linejoin='round'/>")
    # 四散迸发的灿烂铸剑星火
    emit(f, "<polygon points='156,74 160,88 174,92 160,96 156,110 152,96 138,92 152,88' fill='#ffffff'/>")
    emit(f, "<circle cx='186' cy='62' r='4.5' fill='#fde047'/>")
    emit(f, "<circle cx='206' cy='78' r='3.5' fill='#fb923c'/>")
    emit(f, "<circle cx='126' cy='66' r='3.5' fill='#fef08a'/>")
    svg_close(f)
}

# 79. bulwark — 铸墙：宽厚雄伟的星铁城墙重盾矗立前方，城垛喷吐铸炉金焰
function draw_bulwark(    f) {
    f = out_path("bulwark")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='bw_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#431407'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e293b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090d1a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='bw_wall' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#64748b'/>")
    emit(f, "    <stop offset='55%' stop-color='#334155'/>")
    emit(f, "    <stop offset='100%' stop-color='#0f172a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#bw_bg)'/>")
    # 城墙后方喷涌而起的熔炉炽焰
    emit(f, "<path d='M42 62 Q68 10 96 46 Q120 4 146 46 Q172 10 198 62 Z' fill='#f97316' opacity='0.75'/>")
    emit(f, "<path d='M70 62 Q100 20 120 44 Q142 16 170 62 Z' fill='#fef08a' opacity='0.8'/>")
    # 带锯齿城垛的巨型星铁堡垒盾墙主体
    emit(f, "<path d='M36 44 L66 44 L66 60 L92 60 L92 44 L148 44 L148 60 L174 60 L174 44 L204 44 L198 134 L120 154 L42 134 Z' fill='url(#bw_wall)' stroke='#eab308' stroke-width='3.6' stroke-linejoin='round'/>")
    # 厚重钢梁加强框与金铆钉
    emit(f, "<line x1='46' y1='86' x2='194' y2='86' stroke='#facc15' stroke-width='3.5'/>")
    emit(f, "<line x1='120' y1='46' x2='120' y2='150' stroke='#facc15' stroke-width='3.5'/>")
    emit(f, "<circle cx='58' cy='74' r='3.5' fill='#fef08a'/>")
    emit(f, "<circle cx='182' cy='74' r='3.5' fill='#fef08a'/>")
    emit(f, "<circle cx='64' cy='116' r='3.5' fill='#fef08a'/>")
    emit(f, "<circle cx='176' cy='116' r='3.5' fill='#fef08a'/>")
    # 盾心燃烧锻炉星徽
    emit(f, "<polygon points='120,66 138,88 120,112 102,88' fill='#ea580c' stroke='#fef08a' stroke-width='2.6'/>")
    emit(f, "<circle cx='120' cy='89' r='7' fill='#ffffff'/>")
    svg_close(f)
}

# 80. beat_into_shape — 锻打成型：重铁锤三连残影猛砸滚烫弯曲金属条塑形成锋利剑胚
function draw_beat_into_shape(    f) {
    f = out_path("beat_into_shape")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='bis_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#450a0a'/>")
    emit(f, "    <stop offset='60%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#bis_bg)'/>")
    # 锤击轨迹弧线与两层连续连击锤影（呼应连击越多次额外铸造越多）
    emit(f, "<path d='M36 32 Q108 16 144 82' fill='none' stroke='#f97316' stroke-width='5' stroke-linecap='round' opacity='0.5'/>")
    emit(f, "<g opacity='0.32'>")
    emit(f, "  <rect x='34' y='20' width='42' height='24' rx='3' transform='rotate(-26 55 32)' fill='#fde047'/>")
    emit(f, "</g>")
    emit(f, "<g opacity='0.55'>")
    emit(f, "  <rect x='78' y='28' width='44' height='25' rx='3' transform='rotate(-6 100 40)' fill='#facc15'/>")
    emit(f, "</g>")
    # 狠狠砸下的实体锻造重锤
    emit(f, "<line x1='156' y1='64' x2='226' y2='24' stroke='#78350f' stroke-width='7' stroke-linecap='round'/>")
    emit(f, "<polygon points='124,48 172,56 164,90 116,82' fill='#cbd5e1' stroke='#090d1a' stroke-width='3.2' stroke-linejoin='round'/>")
    # 下方铁台与左侧歪曲金属渐变为右侧笔直锋利金剑胚
    emit(f, "<rect x='16' y='118' width='208' height='36' rx='3' fill='#334155' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<path d='M24 108 Q54 90 86 110 Q106 118 134 104 L218 100 L228 110 L218 116 L132 116 Q102 124 80 116 Q54 106 24 118 Z' fill='#fb923c' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='136,104 218,100 228,110 218,116 136,114' fill='#fef08a'/>")
    # 锤击砸点爆裂白光火星
    emit(f, "<polygon points='140,84 146,98 162,102 146,106 140,120 134,106 118,102 134,98' fill='#ffffff'/>")
    emit(f, "<circle cx='96' cy='82' r='3.5' fill='#fde047'/>")
    emit(f, "<circle cx='182' cy='80' r='3.5' fill='#facc15'/>")
    svg_close(f)
}

# 81. defend_regent — 防御（储君）：优雅皇家风筝形蓝晶金边盾牌，盾心八角星徽
function draw_defend_regent(    f) {
    f = out_path("defend_regent")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='dr_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#030712'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='dr_shield' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#38bdf8'/>")
    emit(f, "    <stop offset='55%' stop-color='#1d4ed8'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e1b4b'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#dr_bg)'/>")
    # 柔和护盾星圈
    emit(f, "<circle cx='120' cy='80' r='64' fill='none' stroke='#38bdf8' stroke-width='2.6' opacity='0.55'/>")
    emit(f, "<circle cx='120' cy='80' r='54' fill='#0284c7' opacity='0.14'/>")
    # 皇家风筝形金框蓝盾
    emit(f, "<path d='M120 14 L174 34 L164 102 L120 146 L76 102 L66 34 Z' fill='url(#dr_shield)' stroke='#facc15' stroke-width='4.5' stroke-linejoin='round'/>")
    emit(f, "<path d='M120 24 L162 40 L154 96 L120 134 L86 96 L78 40 Z' fill='none' stroke='#bae6fd' stroke-width='1.8' opacity='0.75'/>")
    # 盾面黄金十字饰条与中央八角星徽
    emit(f, "<line x1='120' y1='20' x2='120' y2='140' stroke='#fde047' stroke-width='2.4' opacity='0.65'/>")
    emit(f, "<line x1='74' y1='64' x2='166' y2='64' stroke='#fde047' stroke-width='2.4' opacity='0.65'/>")
    emit(f, "<polygon points='120,42 126,58 142,64 126,70 120,86 114,70 98,64 114,58' fill='#fef08a' stroke='#090d1a' stroke-width='2'/>")
    emit(f, "<circle cx='120' cy='64' r='5' fill='#ffffff'/>")
    # 盾角星光点缀
    emit(f, "<circle cx='44' cy='50' r='3' fill='#7dd3fc'/>")
    emit(f, "<circle cx='196' cy='50' r='3' fill='#7dd3fc'/>")
    svg_close(f)
}

# 82. falling_star — 陨星：拖着璀璨金弧尾迹的单颗坠落陨星划破暮蓝云霄直坠
function draw_falling_star(    f) {
    f = out_path("falling_star")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='fs_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#020617'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#312e81'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='fs_arc' x1='100%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#f59e0b' stop-opacity='0.08'/>")
    emit(f, "    <stop offset='55%' stop-color='#fde047' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='100%' stop-color='#ffffff'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#fs_bg)'/>")
    # 低垂的夜幕云层剪影
    emit(f, "<path d='M0 124 Q42 106 86 122 Q132 108 182 126 Q216 112 240 124 L240 160 L0 160 Z' fill='#0f172a' opacity='0.85'/>")
    # 优美而凌厉的弧形坠星金尾迹
    emit(f, "<path d='M226 10 Q146 28 74 114' fill='none' stroke='url(#fs_arc)' stroke-width='20' stroke-linecap='round' opacity='0.5'/>")
    emit(f, "<path d='M222 14 Q146 34 74 114' fill='none' stroke='#fef08a' stroke-width='7' stroke-linecap='round'/>")
    emit(f, "<path d='M218 18 Q148 38 74 114' fill='none' stroke='#ffffff' stroke-width='2.6' stroke-linecap='round'/>")
    # 左下方闪耀坠落的五角金星主体
    emit(f, "<circle cx='72' cy='116' r='26' fill='#fde047' opacity='0.28'/>")
    emit(f, "<polygon points='72,88 80,108 102,110 84,122 90,144 72,130 54,144 60,122 42,110 64,108' fill='#facc15' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<circle cx='72' cy='116' r='8' fill='#ffffff'/>")
    # 沿尾脱落的细火星尘
    emit(f, "<circle cx='146' cy='46' r='3.5' fill='#fef08a'/>")
    emit(f, "<circle cx='182' cy='28' r='2.8' fill='#ffffff'/>")
    emit(f, "<circle cx='116' cy='82' r='3.5' fill='#fb923c'/>")
    svg_close(f)
}

# 83. hidden_cache — 隐秘藏品：掀开的星纹暗帷后暗藏石壁秘匣与璀璨星晶簇
function draw_hidden_cache(    f) {
    f = out_path("hidden_cache")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='hc_bg' cx='52%' cy='54%' r='65%'>")
    emit(f, "    <stop offset='0%' stop-color='#713f12'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#060714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#hc_bg)'/>")
    # 石壁暗格凹室
    emit(f, "<rect x='46' y='24' width='148' height='118' rx='8' fill='#0f172a' stroke='#475569' stroke-width='4'/>")
    # 秘匣中四颗隐藏的璀璨星晶（呼应1星+下回合3星）
    emit(f, "<polygon points='84,102 96,52 110,102' fill='#38bdf8' stroke='#090d1a' stroke-width='2.4' stroke-linejoin='round'/>")
    emit(f, "<polygon points='108,104 126,38 144,104' fill='#fef08a' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='136,104 152,58 166,104' fill='#facc15' stroke='#090d1a' stroke-width='2.4' stroke-linejoin='round'/>")
    emit(f, "<polygon points='68,106 78,72 90,106' fill='#c084fc' stroke='#090d1a' stroke-width='2.2' stroke-linejoin='round'/>")
    # 暗格金属秘匣底盒
    emit(f, "<polygon points='62,100 178,100 170,134 70,134' fill='#92400e' stroke='#facc15' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<rect x='110' y='106' width='20' height='14' rx='2' fill='#fde047' stroke='#090d1a' stroke-width='2'/>")
    # 左上被神秘掀开一角的深紫丝绒星辰帷幕
    emit(f, "<path d='M0 0 L108 0 Q64 56 38 160 L0 160 Z' fill='#3b0764' stroke='#eab308' stroke-width='3'/>")
    emit(f, "<path d='M240 0 L190 0 Q206 78 214 160 L240 160 Z' fill='#2e1065' stroke='#eab308' stroke-width='2.6'/>")
    # 藏品透出的微光星点
    emit(f, "<polygon points='126,22 129,30 137,33 129,36 126,44 123,36 115,33 123,30' fill='#ffffff'/>")
    svg_close(f)
}

# 84. hegemony — 霸权：巨大镶金皇室铁靴稳踏微缩星球，背后屹立星金霸权旗杖
function draw_hegemony(    f) {
    f = out_path("hegemony")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='hg_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#450a0a'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#020617'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <radialGradient id='hg_planet' cx='45%' cy='35%' r='65%'>")
    emit(f, "    <stop offset='0%' stop-color='#38bdf8'/>")
    emit(f, "    <stop offset='60%' stop-color='#1d4ed8'/>")
    emit(f, "    <stop offset='100%' stop-color='#0f172a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#hg_bg)'/>")
    # 背后屹立宣示主权的星金皇室大旗杖
    emit(f, "<line x1='164' y1='14' x2='156' y2='116' stroke='#facc15' stroke-width='5' stroke-linecap='round'/>")
    emit(f, "<path d='M164 18 L226 30 L210 50 L226 68 L160 60 Z' fill='#dc2626' stroke='#facc15' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='188,32 192,40 200,42 192,44 188,52 184,44 176,42 184,40' fill='#fef08a'/>")
    # 下方被踩在脚下的微缩蓝星（带星环）
    emit(f, "<ellipse cx='120' cy='132' rx='98' ry='22' fill='none' stroke='#fde047' stroke-width='2.8' opacity='0.7'/>")
    emit(f, "<circle cx='120' cy='142' r='54' fill='url(#hg_planet)' stroke='#090d1a' stroke-width='3'/>")
    emit(f, "<path d='M84 128 Q112 118 142 132' fill='none' stroke='#bae6fd' stroke-width='3' opacity='0.55'/>")
    # 威压踩踏在星球顶端的巨大镶金皇室重甲战靴
    emit(f, "<path d='M58 14 L106 14 L112 72 L152 84 L156 102 L62 102 L58 76 Z' fill='#eab308' stroke='#090d1a' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<polygon points='62,48 108,48 110,66 60,66' fill='#1e3a8a' stroke='#090d1a' stroke-width='2.2'/>")
    emit(f, "<rect x='60' y='94' width='96' height='10' rx='2' fill='#78350f' stroke='#090d1a' stroke-width='2.4'/>")
    # 踩踏激起的金色支配震波
    emit(f, "<ellipse cx='108' cy='104' rx='56' ry='9' fill='none' stroke='#fef08a' stroke-width='2.8'/>")
    svg_close(f)
}

# 85. prophesize — 预言：星纹基座托起水晶占卜球，球内浮现星图与六张发光预言卡
function draw_prophesize(    f) {
    f = out_path("prophesize")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='pz_bg' cx='50%' cy='46%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4c1d95'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#06040f'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='pz_ball' cx='38%' cy='36%' r='62%'>")
    emit(f, "    <stop offset='0%' stop-color='#e0f2fe'/>")
    emit(f, "    <stop offset='40%' stop-color='#a855f7'/>")
    emit(f, "    <stop offset='85%' stop-color='#312e81'/>")
    emit(f, "    <stop offset='100%' stop-color='#0f172a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#pz_bg)'/>")
    # 环绕水晶球扇形浮现的 6 张半透明发光预言牌（呼应抽 6 张牌）
    emit(f, "<g stroke='#fef08a' stroke-width='1.8' fill='#312e81' fill-opacity='0.8'>")
    emit(f, "  <rect x='22' y='74' width='22' height='32' rx='3' transform='rotate(-38 33 90)'/>")
    emit(f, "  <rect x='38' y='34' width='22' height='32' rx='3' transform='rotate(-22 49 50)'/>")
    emit(f, "  <rect x='74' y='10' width='22' height='32' rx='3' transform='rotate(-8 85 26)'/>")
    emit(f, "  <rect x='144' y='10' width='22' height='32' rx='3' transform='rotate(8 155 26)'/>")
    emit(f, "  <rect x='180' y='34' width='22' height='32' rx='3' transform='rotate(22 191 50)'/>")
    emit(f, "  <rect x='196' y='74' width='22' height='32' rx='3' transform='rotate(38 207 90)'/>")
    emit(f, "</g>")
    # 黄金星纹占卜球底座
    emit(f, "<polygon points='84,152 96,124 144,124 156,152' fill='#eab308' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<rect x='78' y='146' width='84' height='10' rx='3' fill='#b45309' stroke='#090d1a' stroke-width='2.4'/>")
    # 居中硕大水晶占卜球
    emit(f, "<circle cx='120' cy='84' r='44' fill='url(#pz_ball)' stroke='#e9d5ff' stroke-width='3'/>")
    # 球内浮现的金色预言之眼与星图线
    emit(f, "<path d='M92 84 Q120 62 148 84 Q120 106 92 84 Z' fill='none' stroke='#fef08a' stroke-width='2.4'/>")
    emit(f, "<circle cx='120' cy='84' r='9' fill='#38bdf8' stroke='#ffffff' stroke-width='2'/>")
    emit(f, "<circle cx='102' cy='62' r='6' fill='#ffffff' opacity='0.65'/>")
    svg_close(f)
}

# 86. black_hole — 黑洞：纯黑漆暗事件视界圆核，外环炽烈扭曲橙金吸积盘与引力透镜
function draw_black_hole(    f) {
    f = out_path("black_hole")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='bh_bg' cx='50%' cy='50%' r='72%'>")
    emit(f, "    <stop offset='0%' stop-color='#431407'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#020206'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='bh_disk' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#ea580c'/>")
    emit(f, "    <stop offset='30%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='50%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='70%' stop-color='#facc15'/>")
    emit(f, "    <stop offset='100%' stop-color='#dc2626'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#bh_bg)'/>")
    # 引力透镜弯曲形成的上下光子拱环（卡冈图雅经典剪影）
    emit(f, "<circle cx='120' cy='80' r='44' fill='none' stroke='#f97316' stroke-width='7' opacity='0.75'/>")
    emit(f, "<circle cx='120' cy='80' r='39' fill='none' stroke='#fef08a' stroke-width='3'/>")
    # 后半圈水平扭曲吸积盘
    emit(f, "<ellipse cx='120' cy='80' rx='108' ry='22' transform='rotate(-12 120 80)' fill='none' stroke='url(#bh_disk)' stroke-width='12' opacity='0.88'/>")
    emit(f, "<ellipse cx='120' cy='80' rx='86' ry='15' transform='rotate(-12 120 80)' fill='none' stroke='#ffffff' stroke-width='3'/>")
    # 纯黑绝对虚无的事件视界球核
    emit(f, "<circle cx='120' cy='80' r='34' fill='#000000' stroke='#facc15' stroke-width='2.4'/>")
    # 前景横穿黑洞前方的炽白吸积流带
    emit(f, "<path d='M18 102 Q120 86 222 58' fill='none' stroke='#fef9c3' stroke-width='6' stroke-linecap='round'/>")
    emit(f, "<path d='M36 99 Q120 86 204 62' fill='none' stroke='#ffffff' stroke-width='2.6' stroke-linecap='round'/>")
    # 被吸入扭曲拉长的星光粒子
    emit(f, "<circle cx='34' cy='38' r='2.5' fill='#fde047'/>")
    emit(f, "<circle cx='206' cy='124' r='3' fill='#fb923c'/>")
    emit(f, "<circle cx='44' cy='132' r='2.2' fill='#c084fc'/>")
    svg_close(f)
}

# 87. sovereign_blade — 君王之剑（衍生）：竖直居中的星金圣剑，皇冠护手与光翼齐张
function draw_sovereign_blade(    f) {
    f = out_path("sovereign_blade")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='svb_bg' cx='50%' cy='48%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#713f12'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#040712'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='svb_steel' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#f59e0b'/>")
    emit(f, "    <stop offset='48%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='52%' stop-color='#fef08a'/>")
    emit(f, "    <stop offset='100%' stop-color='#d97706'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#svb_bg)'/>")
    # 圣剑背后张开的炽金双光翼与星盘光环
    emit(f, "<circle cx='120' cy='76' r='58' fill='none' stroke='#fde047' stroke-width='2.4' opacity='0.6'/>")
    emit(f, "<path d='M104 96 C62 84 36 52 24 22 C54 34 78 52 104 72 Z' fill='#facc15' opacity='0.45' stroke='#fef08a' stroke-width='1.8'/>")
    emit(f, "<path d='M136 96 C178 84 204 52 216 22 C186 34 162 52 136 72 Z' fill='#facc15' opacity='0.45' stroke='#fef08a' stroke-width='1.8'/>")
    # 宽阔修长的君王之剑剑身
    emit(f, "<polygon points='120,6 136,30 132,108 108,108 104,30' fill='url(#svb_steel)' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<line x1='120' y1='14' x2='120' y2='106' stroke='#b45309' stroke-width='2.4'/>")
    # 剑脊镶嵌星辰蓝钻
    emit(f, "<polygon points='120,40 127,54 120,68 113,54' fill='#38bdf8' stroke='#090d1a' stroke-width='1.8'/>")
    # 华丽皇冠形展翼护手
    emit(f, "<path d='M74 102 L96 106 L120 96 L144 106 L166 102 L152 118 L120 116 L88 118 Z' fill='#eab308' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<circle cx='120' cy='108' r='6' fill='#ef4444' stroke='#fef08a' stroke-width='1.8'/>")
    # 剑柄与星芒配重剑首
    emit(f, "<rect x='114' y='116' width='12' height='26' fill='#4c1d95' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<polygon points='120,136 130,146 120,156 110,146' fill='#facc15' stroke='#090d1a' stroke-width='2.4'/>")
    # 剑尖星芒
    emit(f, "<polygon points='120,0 123,8 131,10 123,12 120,20 117,12 109,10 117,8' fill='#ffffff'/>")
    svg_close(f)
}

# 88. luminesce — 冷光（衍生）：暗夜中绽放的冰蓝星晶莲花，升起两道清冷纯净能量光柱
function draw_luminesce(    f) {
    f = out_path("luminesce")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='lm_bg' cx='50%' cy='58%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#0e7490'/>")
    emit(f, "    <stop offset='55%' stop-color='#0f172a'/>")
    emit(f, "    <stop offset='100%' stop-color='#020617'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='lm_petal' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ecfeff'/>")
    emit(f, "    <stop offset='55%' stop-color='#22d3ee'/>")
    emit(f, "    <stop offset='100%' stop-color='#0369a1'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#lm_bg)'/>")
    # 升腾而起的两道纯净冷青能量光柱（呼应获得 2 点能量）
    emit(f, "<polygon points='92,0 114,0 110,104 96,104' fill='#67e8f9' opacity='0.4'/>")
    emit(f, "<polygon points='126,0 148,0 144,104 130,104' fill='#67e8f9' opacity='0.4'/>")
    emit(f, "<line x1='103' y1='4' x2='103' y2='96' stroke='#ecfeff' stroke-width='3'/>")
    emit(f, "<line x1='137' y1='4' x2='137' y2='96' stroke='#ecfeff' stroke-width='3'/>")
    # 绽放的清冷冰晶莲花花瓣
    emit(f, "<path d='M120 132 C72 132 42 106 38 78 C66 84 94 100 120 132 Z' fill='#0284c7' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<path d='M120 132 C168 132 198 106 202 78 C174 84 146 100 120 132 Z' fill='#0284c7' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<path d='M120 132 C84 114 66 78 74 48 C96 66 112 96 120 132 Z' fill='url(#lm_petal)' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<path d='M120 132 C156 114 174 78 166 48 C144 66 128 96 120 132 Z' fill='url(#lm_petal)' stroke='#090d1a' stroke-width='2.6'/>")
    emit(f, "<path d='M120 134 C100 100 102 60 120 34 C138 60 140 100 120 134 Z' fill='#ecfeff' stroke='#090d1a' stroke-width='2.8'/>")
    # 莲心冷光星珠与萤火
    emit(f, "<circle cx='120' cy='86' r='11' fill='#ffffff'/>")
    emit(f, "<circle cx='64' cy='38' r='3.5' fill='#a5f3fc'/>")
    emit(f, "<circle cx='178' cy='40' r='3.5' fill='#a5f3fc'/>")
    emit(f, "<ellipse cx='120' cy='140' rx='66' ry='10' fill='none' stroke='#67e8f9' stroke-width='2.2' opacity='0.65'/>")
    svg_close(f)
}

# 89. minion_strike — 仆从打击（衍生）：头戴星帽的小巧星光仆从跃起奋力挥剑劈砍
function draw_minion_strike(    f) {
    f = out_path("minion_strike")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='mst_bg' cx='55%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4c1d95'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#090714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#mst_bg)'/>")
    # 奋力挥剑砍出的弧形金紫斩击光弧
    emit(f, "<path d='M138 22 C196 34 216 94 166 138 C190 96 180 54 138 22 Z' fill='#facc15' opacity='0.88'/>")
    emit(f, "<path d='M148 34 C188 48 196 92 164 126' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round'/>")
    # 腾空跃起的忠心星光小仆从（紫金斗篷+尖星帽）
    emit(f, "<path d='M52 118 L76 74 L118 82 L106 128 L66 134 Z' fill='#7c3aed' stroke='#090d1a' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<path d='M68 86 L40 108 L58 118 Z' fill='#4c1d95' stroke='#090d1a' stroke-width='2.4'/>")
    emit(f, "<circle cx='96' cy='62' r='16' fill='#0f172a' stroke='#facc15' stroke-width='2.6'/>")
    # 标志性歪斜尖星帽
    emit(f, "<polygon points='78,52 94,20 116,52' fill='#a855f7' stroke='#090d1a' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<circle cx='94' cy='20' r='4.5' fill='#fef08a'/>")
    # 发光的坚毅小眼神
    emit(f, "<circle cx='99' cy='61' r='3' fill='#fef08a'/>")
    emit(f, "<circle cx='107' cy='61' r='3' fill='#fef08a'/>")
    # 双手握持向前挥砍的短星剑
    emit(f, "<polygon points='116,80 184,42 192,48 122,90' fill='#e2e8f0' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='108,72 128,94 122,98 102,76' fill='#eab308' stroke='#090d1a' stroke-width='2.2'/>")
    svg_close(f)
}

# 90. minion_dive_bomb — 仆从俯冲（衍生）：无畏星光小仆从化身炮弹携烈焰尾迹高速俯冲
function draw_minion_dive_bomb(    f) {
    f = out_path("minion_dive_bomb")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='mdb_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='60%' stop-color='#581c87'/>")
    emit(f, "    <stop offset='100%' stop-color='#7c2d12'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='mdb_flame' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#a855f7' stop-opacity='0.1'/>")
    emit(f, "    <stop offset='55%' stop-color='#f97316' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='100%' stop-color='#fef08a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#mdb_bg)'/>")
    # 左上到右下俯冲的锥形炽烈大气摩擦火罩
    emit(f, "<polygon points='12,0 64,0 188,118 144,146' fill='url(#mdb_flame)'/>")
    emit(f, "<path d='M126 140 C168 152 204 126 196 84' fill='none' stroke='#fef08a' stroke-width='5' stroke-linecap='round'/>")
    emit(f, "<path d='M114 148 C170 162 216 130 206 76' fill='none' stroke='#f97316' stroke-width='3.5' stroke-linecap='round' opacity='0.8'/>")
    # 抱紧身躯头朝下极速俯冲的星光小仆从剪影
    emit(f, "<polygon points='72,42 138,84 120,108 62,62' fill='#6d28d9' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<circle cx='144' cy='102' r='16' fill='#0f172a' stroke='#fde047' stroke-width='2.6'/>")
    # 向前冲刺尖帽化作破空弹头
    emit(f, "<polygon points='154,88 186,124 138,118' fill='#facc15' stroke='#090d1a' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<circle cx='148' cy='104' r='3' fill='#ffffff'/>")
    # 俯冲速度线
    emit(f, "<line x1='24' y1='58' x2='84' y2='100' stroke='#c084fc' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<line x1='106' y1='14' x2='166' y2='58' stroke='#fde047' stroke-width='3' stroke-linecap='round'/>")
    svg_close(f)
}

# 91. minion_sacrifice — 仆从捐躯（衍生）：星光小仆从张臂挡下敌刃，化作金光守护盾消散
function draw_minion_sacrifice(    f) {
    f = out_path("minion_sacrifice")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='msc_bg' cx='50%' cy='52%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3a8a'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1b4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#060714'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='msc_aura' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='50%' stop-color='#fef08a' stop-opacity='0.65'/>")
    emit(f, "    <stop offset='100%' stop-color='#38bdf8' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='240' height='160' fill='url(#msc_bg)'/>")
    # 仆从身躯化作的璀璨圆形守护光盾
    emit(f, "<circle cx='118' cy='86' r='56' fill='url(#msc_aura)'/>")
    emit(f, "<circle cx='118' cy='86' r='50' fill='none' stroke='#fef08a' stroke-width='4'/>")
    emit(f, "<circle cx='118' cy='86' r='42' fill='none' stroke='#7dd3fc' stroke-width='2.2'/>")
    # 右侧凶猛劈来却被光盾挡住弹碎的暗红敌刃
    emit(f, "<polygon points='236,30 168,78 176,88 240,52' fill='#991b1b' stroke='#090d1a' stroke-width='2.8'/>")
    emit(f, "<polygon points='166,64 170,78 184,82 170,86 166,100 162,86 148,82 162,78' fill='#ffffff'/>")
    # 中央勇敢张开双臂挺身护主、边缘化作星光消散的小仆从
    emit(f, "<path d='M92 132 L102 88 L72 78 L76 68 L108 76 L128 76 L160 68 L164 78 L134 88 L144 132 Z' fill='#7c3aed' fill-opacity='0.82' stroke='#fef08a' stroke-width='2.4' stroke-linejoin='round'/>")
    emit(f, "<circle cx='118' cy='60' r='13' fill='#1e1b4b' stroke='#fef08a' stroke-width='2.4'/>")
    emit(f, "<polygon points='104,52 118,30 132,52' fill='#a855f7' stroke='#fef08a' stroke-width='2'/>")
    # 向上飘散化作永恒星辉的光粒（象征捐躯消耗）
    emit(f, "<circle cx='88' cy='46' r='3.5' fill='#fef08a'/>")
    emit(f, "<circle cx='148' cy='44' r='3.5' fill='#bae6fd'/>")
    emit(f, "<circle cx='106' cy='24' r='3' fill='#ffffff'/>")
    emit(f, "<circle cx='134' cy='28' r='2.8' fill='#fde047'/>")
    emit(f, "<circle cx='72' cy='106' r='3' fill='#7dd3fc'/>")
    svg_close(f)
}

BEGIN {
    init_vars()
    # 1-20
    draw_seven_stars()
    draw_begone()
    draw_crush_under()
    draw_neutron_aegis()
    draw_heirloom_hammer()
    draw_gamma_blast()
    draw_know_thy_place()
    draw_reflect()
    draw_photon_cut()
    draw_spectrum_shift()
    draw_resonance()
    draw_charge()
    draw_knockout_blow()
    draw_pillar_of_creation()
    draw_genesis()
    draw_sword_sage()
    draw_manifest_authority()
    draw_terraforming()
    draw_big_bang()
    draw_celestial_might()
    # 21-40
    draw_heavenly_drill()
    draw_solar_strike()
    draw_make_it_so()
    draw_cosmic_indifference()
    draw_the_sealed_throne()
    draw_venerate()
    draw_guiding_star()
    draw_comet()
    draw_summon_forth()
    draw_conqueror()
    draw_glimmer()
    draw_spoils_of_battle()
    draw_wrought_in_war()
    draw_i_am_invincible()
    draw_strike_regent()
    draw_decisions_decisions()
    draw_guards()
    draw_parry()
    draw_gather_light()
    draw_crescent_spear()
    # 41-60
    draw_bundle_of_joy()
    draw_foregone_conclusion()
    draw_shining_strike()
    draw_alignment()
    draw_stardust()
    draw_patter()
    draw_dying_star()
    draw_astral_pulse()
    draw_pale_blue_dot()
    draw_tyranny()
    draw_lunar_blast()
    draw_arsenal()
    draw_convergence()
    draw_glitterstream()
    draw_meteor_shower()
    draw_refine_blade()
    draw_furnace()
    draw_monologue()
    draw_monarchs_gaze()
    draw_royalties()
    # 61-80
    draw_kingly_punch()
    draw_kingly_kick()
    draw_orbit()
    draw_collision_course()
    draw_quasar()
    draw_particle_wall()
    draw_child_of_the_stars()
    draw_cloak_of_stars()
    draw_royal_gamble()
    draw_devastate()
    draw_void_form()
    draw_supermassive()
    draw_bombardment()
    draw_glow()
    draw_radiate()
    draw_crash_landing()
    draw_seeking_edge()
    draw_the_smith()
    draw_bulwark()
    draw_beat_into_shape()
    # 81-91 (含 5 张衍生卡)
    draw_defend_regent()
    draw_falling_star()
    draw_hidden_cache()
    draw_hegemony()
    draw_prophesize()
    draw_black_hole()
    draw_sovereign_blade()
    draw_luminesce()
    draw_minion_strike()
    draw_minion_dive_bomb()
    draw_minion_sacrifice()

    printf "Regent SVG 卡牌插画生成完成：共 %d 张。\n", COUNT
}
