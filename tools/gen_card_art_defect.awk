# 批量生成《杀戮尖塔 2》故障机器人（Defect）全部 86 张卡牌 + 5 张衍生/状态卡（共 91 张）1 对 1 专属 SVG 插画
# 画布: viewBox="0 0 240 160"
# Godot 4.3 ThorVG 兼容铁律: 仅使用 svg/defs/linearGradient/radialGradient/stop/rect/circle/ellipse/polygon/polyline/path/line/g
# 严禁 filter/fe*/text/style/stroke-dasharray/mask/clipPath

function emit_svg(id, defs, body,    path, svg) {
    path = "game/assets/cards/card_" id ".svg"
    svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 240 160' width='240' height='160'>\n"
    svg = svg "  <defs>\n" defs "\n  </defs>\n"
    svg = svg body "\n"
    svg = svg "</svg>\n"
    gsub(/\x27/, "\"", svg)
    printf "%s", svg > path
    close(path)
}

# 1. all_for_one (万物一心): 中央发光故障核心吸聚四面八方飞旋汇聚的 0 费卡片碎片与磁力光束
function art_all_for_one(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0a1228'/><stop offset='55%' stop-color='#12244a'/><stop offset='100%' stop-color='#080e1f'/></linearGradient>\n" \
        "    <radialGradient id='core' cx='50%' cy='50%' r='42%'><stop offset='0%' stop-color='#e0f7ff'/><stop offset='40%' stop-color='#38bdf8' stop-opacity='0.85'/><stop offset='100%' stop-color='#0284c7' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='cardc' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#fef08a'/><stop offset='100%' stop-color='#38bdf8'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#core)'/>\n" \
        "  <g stroke='#38bdf8' stroke-width='2.2' fill='none' opacity='0.75'>\n" \
        "    <path d='M18 22 Q72 44 114 76'/><path d='M222 24 Q168 48 126 76'/>\n" \
        "    <path d='M16 138 Q72 116 114 84'/><path d='M224 138 Q166 112 126 84'/>\n" \
        "    <path d='M120 10 Q114 44 120 68'/><path d='M120 150 Q126 116 120 92'/>\n" \
        "  </g>\n" \
        "  <polygon points='18,16 44,12 49,38 23,42' fill='url(#cardc)' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='196,14 222,22 214,48 188,40' fill='url(#cardc)' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='22,118 48,112 54,138 28,144' fill='#60a5fa' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='190,114 216,120 208,146 182,140' fill='#60a5fa' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='108,8 132,8 130,30 110,30' fill='#bae6fd' stroke='#090d16' stroke-width='2.2'/>\n" \
        "  <polygon points='120,42 152,80 120,118 88,80' fill='#1e3a8a' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='80' r='22' fill='#38bdf8' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='80' r='11' fill='#fef9c3' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='120' cy='80' r='35' fill='none' stroke='#fde047' stroke-width='2'/>"
    emit_svg("all_for_one", d, b)
}

# 2. synthesis (人工合成): 双机械臂在发光熔炉台上方焊接拼合齿轮与蓝光能量核
function art_synthesis(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0c1424'/><stop offset='60%' stop-color='#192a46'/><stop offset='100%' stop-color='#0b101d'/></linearGradient>\n" \
        "    <radialGradient id='spark' cx='50%' cy='52%' r='40%'><stop offset='0%' stop-color='#7dd3fc' stop-opacity='0.8'/><stop offset='65%' stop-color='#f59e0b' stop-opacity='0.25'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='arm' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#94a3b8'/><stop offset='100%' stop-color='#334155'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#spark)'/>\n" \
        "  <polygon points='38,136 202,136 218,156 22,156' fill='#1e293b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='68' y='124' width='104' height='14' rx='3' fill='#334155' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M0 28 L48 48 L88 76 L76 86 L38 62 L0 48 Z' fill='url(#arm)' stroke='#090d16' stroke-width='3'/>\n" \
        "  <path d='M240 28 L192 48 L152 76 L164 86 L202 62 L240 48 Z' fill='url(#arm)' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='44' cy='54' r='9' fill='#fbbf24' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='196' cy='54' r='9' fill='#fbbf24' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='108,58 120,52 132,58 136,72 132,88 120,94 108,88 104,72' fill='#0ea5e9' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='73' r='11' fill='#e0f2fe' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='84,78 102,70 102,86' fill='#cbd5e1' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='156,78 138,70 138,86' fill='#cbd5e1' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <g stroke='#fef08a' stroke-width='2.5' stroke-linecap='round'>\n" \
        "    <line x1='102' y1='64' x2='90' y2='44'/><line x1='138' y1='64' x2='150' y2='44'/>\n" \
        "    <line x1='100' y1='90' x2='86' y2='108'/><line x1='140' y1='90' x2='154' y2='108'/>\n" \
        "  </g>"
    emit_svg("synthesis", d, b)
}

# 3. signal_boost (信号增强): 高耸抛物面天线塔向右上发射逐层放大的同心脉冲波纹
function art_signal_boost(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#081121'/><stop offset='55%' stop-color='#112948'/><stop offset='100%' stop-color='#0a1e38'/></linearGradient>\n" \
        "    <radialGradient id='sig' cx='62%' cy='36%' r='52%'><stop offset='0%' stop-color='#22d3ee' stop-opacity='0.6'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#sig)'/>\n" \
        "  <polygon points='46,158 64,88 80,88 98,158' fill='#334155' stroke='#090d16' stroke-width='3'/>\n" \
        "  <line x1='54' y1='132' x2='90' y2='132' stroke='#64748b' stroke-width='3'/>\n" \
        "  <line x1='60' y1='110' x2='84' y2='110' stroke='#64748b' stroke-width='3'/>\n" \
        "  <path d='M52 54 Q66 102 114 96 L88 68 Z' fill='#94a3b8' stroke='#090d16' stroke-width='3'/>\n" \
        "  <line x1='82' y1='78' x2='112' y2='54' stroke='#e2e8f0' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <circle cx='114' cy='52' r='8' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <g fill='none' stroke-linecap='round'>\n" \
        "    <path d='M128 36 Q142 52 128 68' stroke='#e0f2fe' stroke-width='4'/>\n" \
        "    <path d='M144 24 Q166 52 144 82' stroke='#38bdf8' stroke-width='4.5'/>\n" \
        "    <path d='M162 12 Q194 52 162 96' stroke='#22d3ee' stroke-width='5'/>\n" \
        "    <path d='M182 4 Q224 52 182 112' stroke='#fde047' stroke-width='3.5'/>\n" \
        "  </g>\n" \
        "  <circle cx='206' cy='40' r='5' fill='#fef08a' stroke='#090d16' stroke-width='1.5'/>\n" \
        "  <circle cx='216' cy='72' r='4' fill='#67e8f9' stroke='#090d16' stroke-width='1.5'/>"
    emit_svg("signal_boost", d, b)
}

# 4. biased_cognition (偏差认知): 机器人头颅侧剖，晶核超频发光柱同时右侧裂解出崩塌像素块
function art_biased_cognition(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#0a1e3c'/><stop offset='50%' stop-color='#1e1b4b'/><stop offset='100%' stop-color='#1a0b1e'/></linearGradient>\n" \
        "    <radialGradient id='mind' cx='44%' cy='46%' r='42%'><stop offset='0%' stop-color='#fef08a' stop-opacity='0.85'/><stop offset='50%' stop-color='#38bdf8' stop-opacity='0.4'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#mind)'/>\n" \
        "  <path d='M52 146 L52 94 C52 46 82 26 118 28 C144 30 156 50 154 78 L142 92 L144 114 L124 126 L124 146 Z' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <circle cx='86' cy='78' r='12' fill='#fbbf24' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='86' cy='78' r='5' fill='#ffffff'/>\n" \
        "  <polygon points='98,42 122,42 134,64 118,86 96,74' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='108,28 116,4 128,4 122,28' fill='#fef08a' opacity='0.85'/>\n" \
        "  <line x1='86' y1='78' x2='18' y2='54' stroke='#fef08a' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <line x1='86' y1='78' x2='16' y2='86' stroke='#38bdf8' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <g stroke='#090d16' stroke-width='2'>\n" \
        "    <rect x='158' y='34' width='16' height='16' fill='#64748b'/><rect x='182' y='24' width='12' height='12' fill='#475569'/>\n" \
        "    <rect x='168' y='62' width='18' height='18' fill='#7e22ce'/><rect x='198' y='52' width='14' height='14' fill='#581c87'/>\n" \
        "    <rect x='156' y='92' width='15' height='15' fill='#3b0764'/><rect x='186' y='88' width='20' height='14' fill='#334155'/>\n" \
        "    <rect x='212' y='74' width='10' height='10' fill='#ef4444'/><rect x='174' y='118' width='14' height='14' fill='#1e1b4b'/>\n" \
        "  </g>"
    emit_svg("biased_cognition", d, b)
}

# 5. charge_battery (充电): 倾斜工业级蓄电池组，分段霓虹青电量条，顶极闪电充电
function art_charge_battery(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#091722'/><stop offset='60%' stop-color='#0f2c3f'/><stop offset='100%' stop-color='#071018'/></linearGradient>\n" \
        "    <linearGradient id='cell' x1='0' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#06b6d4'/><stop offset='100%' stop-color='#bef264'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <ellipse cx='120' cy='86' rx='76' ry='56' fill='#0891b2' opacity='0.2'/>\n" \
        "  <rect x='76' y='32' width='88' height='108' rx='10' fill='#1e293b' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='100' y='18' width='40' height='16' rx='4' fill='#94a3b8' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='88' y='112' width='64' height='18' rx='3' fill='url(#cell)' stroke='#090d16' stroke-width='2'/>\n" \
        "  <rect x='88' y='88' width='64' height='18' rx='3' fill='url(#cell)' stroke='#090d16' stroke-width='2'/>\n" \
        "  <rect x='88' y='64' width='64' height='18' rx='3' fill='url(#cell)' stroke='#090d16' stroke-width='2'/>\n" \
        "  <rect x='88' y='40' width='64' height='18' rx='3' fill='#38bdf8' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polyline points='26,56 54,40 48,58 76,46' fill='none' stroke='#fde047' stroke-width='4' stroke-linejoin='round' stroke-linecap='round'/>\n" \
        "  <polyline points='214,104 186,88 192,106 164,94' fill='none' stroke='#fde047' stroke-width='4' stroke-linejoin='round' stroke-linecap='round'/>\n" \
        "  <polygon points='122,48 106,82 119,82 112,114 136,76 122,76' fill='#fef08a' stroke='#090d16' stroke-width='2.5' stroke-linejoin='round'/>"
    emit_svg("charge_battery", d, b)
}

# 6. beam_cell (光束射线): 左侧菱形晶格发射器向右射出刺破靶盾的高能红青聚焦细射线
function art_beam_cell(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#0a1324'/><stop offset='55%' stop-color='#172442'/><stop offset='100%' stop-color='#261124'/></linearGradient>\n" \
        "    <linearGradient id='beam' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#38bdf8'/><stop offset='50%' stop-color='#ffffff'/><stop offset='100%' stop-color='#f43f5e'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='18,52 54,32 76,80 54,128 18,108 32,80' fill='#334155' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='46,56 76,80 46,104 34,80' fill='#0ea5e9' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <rect x='70' y='70' width='156' height='20' fill='#38bdf8' opacity='0.35'/>\n" \
        "  <rect x='70' y='75' width='158' height='10' fill='url(#beam)'/>\n" \
        "  <line x1='70' y1='80' x2='230' y2='80' stroke='#ffffff' stroke-width='3'/>\n" \
        "  <path d='M188 30 C216 54 216 106 188 130 L176 120 C198 100 198 60 176 40 Z' fill='#fb7185' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='194,80 218,56 206,76 232,80 206,84 218,104' fill='#fef08a' stroke='#e11d48' stroke-width='2'/>\n" \
        "  <circle cx='120' cy='80' r='16' fill='none' stroke='#7dd3fc' stroke-width='2'/>\n" \
        "  <circle cx='156' cy='80' r='12' fill='none' stroke='#fda4af' stroke-width='2'/>"
    emit_svg("beam_cell", d, b)
}

# 7. hologram (全息影像): 底部圆盘投影仪向上投射半透明青蓝扫描线立体机甲虚影与护盾
function art_hologram(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#06121e'/><stop offset='60%' stop-color='#0d2b45'/><stop offset='100%' stop-color='#071626'/></linearGradient>\n" \
        "    <linearGradient id='cone' x1='0' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#22d3ee' stop-opacity='0.65'/><stop offset='100%' stop-color='#38bdf8' stop-opacity='0.06'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='84,132 156,132 204,16 36,16' fill='url(#cone)'/>\n" \
        "  <ellipse cx='120' cy='136' rx='54' ry='14' fill='#1e293b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <ellipse cx='120' cy='132' rx='36' ry='8' fill='#22d3ee' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='120,26 156,42 150,94 120,114 90,94 84,42' fill='#38bdf8' opacity='0.35' stroke='#67e8f9' stroke-width='2.5'/>\n" \
        "  <circle cx='120' cy='58' r='16' fill='#a5f3fc' opacity='0.5' stroke='#e0f2fe' stroke-width='2'/>\n" \
        "  <polygon points='102,78 138,78 144,104 96,104' fill='#67e8f9' opacity='0.45' stroke='#cffafe' stroke-width='2'/>\n" \
        "  <g stroke='#a5f3fc' stroke-width='1.5' opacity='0.75'>\n" \
        "    <line x1='74' y1='38' x2='166' y2='38'/><line x1='66' y1='54' x2='174' y2='54'/>\n" \
        "    <line x1='70' y1='70' x2='170' y2='70'/><line x1='76' y1='86' x2='164' y2='86'/>\n" \
        "    <line x1='84' y1='102' x2='156' y2='102'/>\n" \
        "  </g>"
    emit_svg("hologram", d, b)
}

# 8. scavenge (内存清理): 机械回收爪将破损芯片碎片投入发光漏斗，底部导出两颗金蓝能量珠
function art_scavenge(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#121826'/><stop offset='60%' stop-color='#1f2c3f'/><stop offset='100%' stop-color='#0c111b'/></linearGradient>\n" \
        "    <linearGradient id='fun' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#64748b'/><stop offset='100%' stop-color='#1e293b'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='54,66 186,66 142,116 98,116' fill='url(#fun)' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='102' y='114' width='36' height='16' fill='#334155' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <rect x='84' y='20' width='26' height='26' rx='3' fill='#475569' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='124,18 152,26 144,48 118,40' fill='#ef4444' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='102,44 128,48 122,64 96,60' fill='#94a3b8' stroke='#090d16' stroke-width='2'/>\n" \
        "  <path d='M52 14 L82 32 M188 14 L158 32' stroke='#cbd5e1' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <polygon points='66,70 174,70 138,110 102,110' fill='#0284c7' opacity='0.45'/>\n" \
        "  <circle cx='104' cy='142' r='13' fill='#fbbf24' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='138' cy='142' r='13' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='101' cy='139' r='4' fill='#fef9c3'/><circle cx='135' cy='139' r='4' fill='#e0f2fe'/>"
    emit_svg("scavenge", d, b)
}

# 9. turbo (内核加速): 涡轮增压喷射引擎横截面，喷出炽热青白火焰，尾端逸出紫色虚空裂隙
function art_turbo(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#1e0b2e'/><stop offset='50%' stop-color='#112240'/><stop offset='100%' stop-color='#082f49'/></linearGradient>\n" \
        "    <linearGradient id='jet' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#ffffff'/><stop offset='45%' stop-color='#38bdf8'/><stop offset='100%' stop-color='#0284c7' stop-opacity='0.1'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M12 46 Q46 80 12 114 L52 102 Q66 80 52 58 Z' fill='#7e22ce' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='136,52 236,36 220,80 236,124 136,108' fill='url(#jet)'/>\n" \
        "  <polygon points='140,66 216,60 202,80 216,100 140,94' fill='#fef08a' opacity='0.85'/>\n" \
        "  <path d='M52 44 L132 34 L148 56 L148 104 L132 126 L52 116 Z' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <circle cx='96' cy='80' r='30' fill='#0f172a' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='96,52 104,74 124,80 104,86 96,108 88,86 68,80 88,74' fill='#38bdf8' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='96' cy='80' r='8' fill='#fef08a' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='28' cy='80' r='10' fill='#1e052b' stroke='#c084fc' stroke-width='2.5'/>"
    emit_svg("turbo", d, b)
}

# 10. ice_lance (冰之长枪): 对角斜刺的巨大多面晶冰长矛，周围悬浮三颗冰霜充能球
function art_ice_lance(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#081828'/><stop offset='55%' stop-color='#0f3454'/><stop offset='100%' stop-color='#154d71'/></linearGradient>\n" \
        "    <linearGradient id='lance' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#0284c7'/><stop offset='55%' stop-color='#67e8f9'/><stop offset='100%' stop-color='#ffffff'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <line x1='16' y1='144' x2='224' y2='18' stroke='#bae6fd' stroke-width='12' opacity='0.22' stroke-linecap='round'/>\n" \
        "  <polygon points='26,138 156,50 226,18 174,78 44,148' fill='url(#lance)' stroke='#090d16' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <line x1='42' y1='138' x2='212' y2='26' stroke='#ffffff' stroke-width='2.5' stroke-linecap='round'/>\n" \
        "  <polygon points='76,94 98,108 82,126 64,110' fill='#e0f2fe' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='56' cy='46' r='16' fill='#67e8f9' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='56,34 64,46 56,58 48,46' fill='#ffffff'/>\n" \
        "  <circle cx='182' cy='116' r='16' fill='#67e8f9' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='182,104 190,116 182,128 174,116' fill='#ffffff'/>\n" \
        "  <circle cx='122' cy='128' r='13' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='122,119 128,128 122,137 116,128' fill='#ffffff'/>"
    emit_svg("ice_lance", d, b)
}

# 11. chill (冰寒): 极寒霜雾中由下而上绽放的巨大六角对称雪花冰晶阵与冰锥
function art_chill(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0a1e33'/><stop offset='55%' stop-color='#124163'/><stop offset='100%' stop-color='#082338'/></linearGradient>\n" \
        "    <radialGradient id='frost' cx='50%' cy='50%' r='48%'><stop offset='0%' stop-color='#e0f2fe' stop-opacity='0.65'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#frost)'/>\n" \
        "  <polygon points='14,160 32,96 52,160' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='188,160 208,92 228,160' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <g stroke='#e0f2fe' stroke-width='5' stroke-linecap='round'>\n" \
        "    <line x1='120' y1='18' x2='120' y2='142'/><line x1='66' y1='49' x2='174' y2='111'/><line x1='174' y1='49' x2='66' y2='111'/>\n" \
        "  </g>\n" \
        "  <g stroke='#67e8f9' stroke-width='3' stroke-linecap='round'>\n" \
        "    <polyline points='108,32 120,42 132,32' fill='none'/><polyline points='108,128 120,118 132,128' fill='none'/>\n" \
        "    <polyline points='76,68 90,64 84,48' fill='none'/><polyline points='164,92 150,96 156,112' fill='none'/>\n" \
        "    <polyline points='164,68 150,64 156,48' fill='none'/><polyline points='76,92 90,96 84,112' fill='none'/>\n" \
        "  </g>\n" \
        "  <polygon points='120,56 140,68 140,92 120,104 100,92 100,68' fill='#38bdf8' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='120,66 132,73 132,87 120,94 108,87 108,73' fill='#ffffff'/>"
    emit_svg("chill", d, b)
}

# 12. glacier (冰川): 深渊之上拔地而起的多层蓝白冰川山壁与巨型冰盾，两侧悬浮双冰球
function art_glacier(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#09192b'/><stop offset='60%' stop-color='#163d60'/><stop offset='100%' stop-color='#061321'/></linearGradient>\n" \
        "    <linearGradient id='ice1' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#f0f9ff'/><stop offset='50%' stop-color='#7dd3fc'/><stop offset='100%' stop-color='#0369a1'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='10,140 52,58 92,140' fill='#0284c7' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='148,140 192,50 232,140' fill='#0284c7' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='46,146 94,32 124,20 156,42 194,146' fill='url(#ice1)' stroke='#090d16' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='124,20 142,146 194,146 156,42' fill='#38bdf8' opacity='0.55'/>\n" \
        "  <line x1='124' y1='22' x2='114' y2='144' stroke='#ffffff' stroke-width='3'/>\n" \
        "  <rect x='0' y='138' width='240' height='22' fill='#0c2d48' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='44' cy='40' r='16' fill='#a5f3fc' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='196' cy='40' r='16' fill='#a5f3fc' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='40' cy='36' r='5' fill='#ffffff'/><circle cx='192' cy='36' r='5' fill='#ffffff'/>"
    emit_svg("glacier", d, b)
}

# 13. hailstorm (冰雹风暴): 乌云旋涡下倾斜倾泻的密集尖锐冰雹锥雨，击碎下方护盾
function art_hailstorm(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0b132b'/><stop offset='55%' stop-color='#1c3459'/><stop offset='100%' stop-color='#0b1a2e'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M-10 38 Q30 6 72 28 Q118 2 162 24 Q206 6 250 36 L250 0 L-10 0 Z' fill='#1e293b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <g stroke='#090d16' stroke-width='2.2'>\n" \
        "    <polygon points='38,54 58,40 48,74' fill='#e0f2fe'/>\n" \
        "    <polygon points='84,48 106,30 96,72' fill='#7dd3fc'/>\n" \
        "    <polygon points='132,58 158,36 146,84' fill='#e0f2fe'/>\n" \
        "    <polygon points='184,48 212,26 198,74' fill='#67e8f9'/>\n" \
        "    <polygon points='52,102 74,84 64,122' fill='#bae6fd'/>\n" \
        "    <polygon points='108,96 134,74 122,120' fill='#e0f2fe'/>\n" \
        "    <polygon points='166,102 192,80 180,124' fill='#7dd3fc'/>\n" \
        "  </g>\n" \
        "  <g stroke='#bae6fd' stroke-width='2' stroke-linecap='round' opacity='0.7'>\n" \
        "    <line x1='64' y1='34' x2='44' y2='62'/><line x1='116' y1='26' x2='92' y2='62'/>\n" \
        "    <line x1='168' y1='30' x2='142' y2='72'/><line x1='218' y1='24' x2='192' y2='64'/>\n" \
        "  </g>\n" \
        "  <path d='M24 148 Q120 128 216 148' fill='none' stroke='#38bdf8' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <polygon points='118,136 128,124 134,138 144,128 136,144 114,144' fill='#ffffff'/>"
    emit_svg("hailstorm", d, b)
}

# 14. coolant (冷却剂): 蜿蜒盘绕的透明液冷散热管道与高压储液罐，内部流动冰蓝冷却剂
function art_coolant(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#081822'/><stop offset='60%' stop-color='#0f2f40'/><stop offset='100%' stop-color='#07131a'/></linearGradient>\n" \
        "    <linearGradient id='tank' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#0284c7'/><stop offset='50%' stop-color='#67e8f9'/><stop offset='100%' stop-color='#0369a1'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M22 44 L88 44 Q108 44 108 64 L108 96 Q108 116 88 116 L22 116' fill='none' stroke='#090d16' stroke-width='16' stroke-linecap='round'/>\n" \
        "  <path d='M22 44 L88 44 Q108 44 108 64 L108 96 Q108 116 88 116 L22 116' fill='none' stroke='#38bdf8' stroke-width='10' stroke-linecap='round'/>\n" \
        "  <path d='M22 44 L88 44 Q108 44 108 64 L108 96 Q108 116 88 116 L22 116' fill='none' stroke='#e0f2fe' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <rect x='132' y='24' width='68' height='112' rx='18' fill='#1e293b' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='142' y='48' width='48' height='78' rx='10' fill='url(#tank)' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <rect x='150' y='12' width='32' height='14' rx='4' fill='#94a3b8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <line x1='108' y1='80' x2='132' y2='80' stroke='#64748b' stroke-width='10'/>\n" \
        "  <circle cx='158' cy='94' r='6' fill='#e0f2fe'/><circle cx='174' cy='76' r='5' fill='#e0f2fe'/><circle cx='164' cy='62' r='4' fill='#ffffff'/>\n" \
        "  <circle cx='48' cy='80' r='16' fill='#0e7490' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <line x1='48' y1='80' x2='58' y2='72' stroke='#fef08a' stroke-width='3' stroke-linecap='round'/>"
    emit_svg("coolant", d, b)
}

# 15. coolheaded (冷静头脑): 沉思的机器人银蓝头颅特写，额头镶嵌冰霜充能球，散出宁静雪晶
function art_coolheaded(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0b1b30'/><stop offset='55%' stop-color='#153959'/><stop offset='100%' stop-color='#0a1424'/></linearGradient>\n" \
        "    <radialGradient id='aura' cx='50%' cy='42%' r='45%'><stop offset='0%' stop-color='#a5f3fc' stop-opacity='0.65'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#aura)'/>\n" \
        "  <path d='M76 146 L76 92 C76 46 94 26 120 26 C146 26 164 46 164 92 L164 146 Z' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='86' y='80' width='68' height='26' rx='10' fill='#0f172a' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <line x1='98' y1='93' x2='114' y2='93' stroke='#67e8f9' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <line x1='126' y1='93' x2='142' y2='93' stroke='#67e8f9' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <circle cx='120' cy='54' r='16' fill='#67e8f9' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='120,42 128,54 120,66 112,54' fill='#ffffff'/>\n" \
        "  <polygon points='34,42 46,36 52,58 40,64' fill='#bae6fd' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='194,36 206,42 200,64 188,58' fill='#bae6fd' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='44' cy='96' r='5' fill='#e0f2fe'/><circle cx='196' cy='96' r='5' fill='#e0f2fe'/>\n" \
        "  <circle cx='58' cy='24' r='4' fill='#7dd3fc'/><circle cx='182' cy='24' r='4' fill='#7dd3fc'/>"
    emit_svg("coolheaded", d, b)
}

# 16. sunder (分离): 巨型发光等离子斧刃自上而下劈开黑曜石巨岩，裂缝喷涌金蓝能量流
function art_sunder(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#121024'/><stop offset='60%' stop-color='#1e2749'/><stop offset='100%' stop-color='#0d101c'/></linearGradient>\n" \
        "    <linearGradient id='axe' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#ffffff'/><stop offset='50%' stop-color='#38bdf8'/><stop offset='100%' stop-color='#1d4ed8'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='102,158 118,52 124,52 140,158' fill='#fef08a' opacity='0.9'/>\n" \
        "  <polygon points='108,158 118,62 122,62 132,158' fill='#38bdf8'/>\n" \
        "  <polygon points='22,154 36,92 84,78 106,104 94,154' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polygon points='218,154 204,92 156,78 134,104 146,154' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='114' y='4' width='12' height='104' fill='#64748b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <path d='M120 20 C84 26 70 62 84 96 L120 112 L156 96 C170 62 156 26 120 20 Z' fill='url(#axe)' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <line x1='120' y1='22' x2='120' y2='110' stroke='#ffffff' stroke-width='3'/>\n" \
        "  <polygon points='120,114 96,128 114,132 106,152 120,136 134,152 126,132 144,128' fill='#fde047' stroke='#090d16' stroke-width='2'/>"
    emit_svg("sunder", d, b)
}

# 17. creative_ai (创造性AI): 悬浮多面体神经核心连接如花绽放的电路树枝，末梢结出齿轮与光球
function art_creative_ai(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#0e1029'/><stop offset='55%' stop-color='#1c2552'/><stop offset='100%' stop-color='#102a45'/></linearGradient>\n" \
        "    <radialGradient id='idea' cx='50%' cy='55%' r='48%'><stop offset='0%' stop-color='#fde047' stop-opacity='0.55'/><stop offset='55%' stop-color='#38bdf8' stop-opacity='0.25'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#idea)'/>\n" \
        "  <g stroke='#38bdf8' stroke-width='3' fill='none' stroke-linecap='round'>\n" \
        "    <path d='M120 96 L120 34'/><path d='M120 96 L64 46'/><path d='M120 96 L176 46'/>\n" \
        "    <path d='M120 96 L42 94'/><path d='M120 96 L198 94'/>\n" \
        "    <path d='M120 118 L120 154'/>\n" \
        "  </g>\n" \
        "  <polygon points='120,66 146,82 146,110 120,126 94,110 94,82' fill='#2563eb' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='96' r='12' fill='#fef08a' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='120' cy='28' r='14' fill='#fde047' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='54,36 74,36 78,56 50,56' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='166,36 186,36 190,56 162,56' fill='#c084fc' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='38' cy='94' r='11' fill='#34d399' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='202' cy='94' r='11' fill='#fb7185' stroke='#090d16' stroke-width='2.5'/>"
    emit_svg("creative_ai", d, b)
}

# 18. scrape (刮削): 三道锯齿金属刨爪倾斜刮过金属装甲表面，卷起炽热刨花与飞散卡片剪影
function art_scrape(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#111622'/><stop offset='60%' stop-color='#1f2c40'/><stop offset='100%' stop-color='#0e131e'/></linearGradient>\n" \
        "    <linearGradient id='clawm' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#f1f5f9'/><stop offset='100%' stop-color='#475569'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='0,126 240,86 240,160 0,160' fill='#1e293b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <path d='M24 30 L76 116 L94 112 L48 22 Z' fill='url(#clawm)' stroke='#090d16' stroke-width='3'/>\n" \
        "  <path d='M72 22 L124 108 L142 104 L96 14 Z' fill='url(#clawm)' stroke='#090d16' stroke-width='3'/>\n" \
        "  <path d='M120 14 L172 100 L190 96 L144 6 Z' fill='url(#clawm)' stroke='#090d16' stroke-width='3'/>\n" \
        "  <path d='M84 116 Q104 128 118 110' fill='none' stroke='#fbbf24' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <path d='M134 108 Q154 120 168 102' fill='none' stroke='#38bdf8' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <path d='M182 100 Q204 112 216 94' fill='none' stroke='#fbbf24' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <polygon points='194,30 218,22 226,48 202,56' fill='#38bdf8' stroke='#090d16' stroke-width='2.2'/>\n" \
        "  <polygon points='198,64 222,60 226,82 202,86' fill='#94a3b8' stroke='#090d16' stroke-width='2.2'/>"
    emit_svg("scrape", d, b)
}

# 19. trash_to_treasure (化废为宝): 生锈废铁堆上，点石成金的电磁光柱将中央废料蜕变为璀璨宝球
function art_trash_to_treasure(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#1c1412'/><stop offset='55%' stop-color='#272638'/><stop offset='100%' stop-color='#0f2238'/></linearGradient>\n" \
        "    <linearGradient id='ray' x1='0' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#fbbf24' stop-opacity='0.7'/><stop offset='100%' stop-color='#38bdf8' stop-opacity='0.05'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='74,126 166,126 196,8 44,8' fill='url(#ray)'/>\n" \
        "  <polygon points='16,156 54,114 96,128 134,110 184,122 224,156' fill='#44403c' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='46' y='124' width='32' height='14' fill='#78350f' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='168' cy='136' r='14' fill='#57534e' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='120' cy='68' r='28' fill='#fbbf24' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <circle cx='120' cy='68' r='18' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='120,52 126,64 138,68 126,72 120,84 114,72 102,68 114,64' fill='#ffffff'/>\n" \
        "  <polygon points='76,42 80,50 88,52 80,54 76,62 72,54 64,52 72,50' fill='#fef08a'/>\n" \
        "  <polygon points='166,34 170,42 178,44 170,46 166,54 162,46 154,44 162,42' fill='#fef08a'/>"
    emit_svg("trash_to_treasure", d, b)
}

# 20. compact (压缩): 上下对合重型液压冲压机巨锤，将杂乱废块压制成发光橙金立方燃料砖
function art_compact(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#151b26'/><stop offset='55%' stop-color='#252f42'/><stop offset='100%' stop-color='#10151f'/></linearGradient>\n" \
        "    <linearGradient id='press' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#475569'/><stop offset='50%' stop-color='#94a3b8'/><stop offset='100%' stop-color='#334155'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect x='98' y='0' width='44' height='36' fill='#64748b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='46' y='34' width='148' height='24' rx='4' fill='url(#press)' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='46' y='104' width='148' height='24' rx='4' fill='url(#press)' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='98' y='128' width='44' height='32' fill='#475569' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='84' y='62' width='72' height='38' rx='5' fill='#f97316' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='94' y='70' width='52' height='22' rx='3' fill='#fef08a' stroke='#ea580c' stroke-width='2'/>\n" \
        "  <g stroke='#38bdf8' stroke-width='3' stroke-linecap='round'>\n" \
        "    <line x1='30' y1='26' x2='30' y2='54'/><polyline points='22,46 30,54 38,46' fill='none'/>\n" \
        "    <line x1='210' y1='134' x2='210' y2='106'/><polyline points='202,114 210,106 218,114' fill='none'/>\n" \
        "  </g>"
    emit_svg("compact", d, b)
}

# 21. double_energy (双倍能量): 中央能量核在双镜面共振腔中裂变增殖成两颗双子闪电太阳
function art_double_energy(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#0a1b36'/><stop offset='50%' stop-color='#173866'/><stop offset='100%' stop-color='#0a1b36'/></linearGradient>\n" \
        "    <radialGradient id='sun' cx='50%' cy='50%' r='50%'><stop offset='0%' stop-color='#ffffff'/><stop offset='45%' stop-color='#fde047'/><stop offset='100%' stop-color='#0284c7'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M26 24 Q10 80 26 136' fill='none' stroke='#67e8f9' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <path d='M214 24 Q230 80 214 136' fill='none' stroke='#67e8f9' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <line x1='74' y1='80' x2='166' y2='80' stroke='#fef08a' stroke-width='10'/>\n" \
        "  <line x1='74' y1='80' x2='166' y2='80' stroke='#ffffff' stroke-width='4'/>\n" \
        "  <circle cx='74' cy='80' r='34' fill='url(#sun)' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <circle cx='166' cy='80' r='34' fill='url(#sun)' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polygon points='74,56 80,74 98,80 80,86 74,104 68,86 50,80 68,74' fill='#ffffff'/>\n" \
        "  <polygon points='166,56 172,74 190,80 172,86 166,104 160,86 142,80 160,74' fill='#ffffff'/>"
    emit_svg("double_energy", d, b)
}

# 22. dualcast (双重释放): 机械掌心上方充能球向双轨同时爆发两道对称炽烈能量光束
function art_dualcast(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#081021'/><stop offset='60%' stop-color='#122a4e'/><stop offset='100%' stop-color='#0a1e3c'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='120,86 24,14 58,10 120,70' fill='#38bdf8' opacity='0.8'/>\n" \
        "  <polygon points='120,86 216,14 182,10 120,70' fill='#38bdf8' opacity='0.8'/>\n" \
        "  <line x1='120' y1='80' x2='38' y2='14' stroke='#fef08a' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <line x1='120' y1='80' x2='202' y2='14' stroke='#fef08a' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <circle cx='120' cy='80' r='24' fill='#0ea5e9' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <circle cx='120' cy='80' r='13' fill='#e0f2fe'/>\n" \
        "  <path d='M74 152 L84 114 L98 118 L96 134 L144 134 L142 118 L156 114 L166 152 Z' fill='#475569' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='66' cy='40' r='11' fill='#fde047' stroke='#090d16' stroke-width='2.2'/>\n" \
        "  <circle cx='174' cy='40' r='11' fill='#fde047' stroke='#090d16' stroke-width='2.2'/>"
    emit_svg("dualcast", d, b)
}

# 23. synchronize (同步): 雷/冰/暗/等离子四球排成菱形阵，由精准金青激光连线共鸣至中心指针
function art_synchronize(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0b1326'/><stop offset='55%' stop-color='#152445'/><stop offset='100%' stop-color='#0c1428'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='120,24 190,80 120,136 50,80' fill='none' stroke='#38bdf8' stroke-width='3'/>\n" \
        "  <line x1='120' y1='24' x2='120' y2='136' stroke='#fef08a' stroke-width='2.5'/>\n" \
        "  <line x1='50' y1='80' x2='190' y2='80' stroke='#fef08a' stroke-width='2.5'/>\n" \
        "  <circle cx='120' cy='80' r='16' fill='#1e293b' stroke='#fef08a' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='80' r='6' fill='#ffffff'/>\n" \
        "  <circle cx='120' cy='24' r='15' fill='#facc15' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='190' cy='80' r='15' fill='#67e8f9' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='120' cy='136' r='15' fill='#7c3aed' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='50' cy='80' r='15' fill='#fb923c' stroke='#090d16' stroke-width='2.5'/>"
    emit_svg("synchronize", d, b)
}

# 24. consuming_shadow (吞噬暗影): 深紫暗影黑洞漩涡浮现两颗猩红瞳纹黑暗球，漆黑触须蔓延
function art_consuming_shadow(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0f061c'/><stop offset='55%' stop-color='#261042'/><stop offset='100%' stop-color='#080311'/></linearGradient>\n" \
        "    <radialGradient id='vort' cx='50%' cy='50%' r='48%'><stop offset='0%' stop-color='#9333ea' stop-opacity='0.65'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#vort)'/>\n" \
        "  <path d='M16 146 Q64 114 96 86 Q132 52 224 20' fill='none' stroke='#581c87' stroke-width='10' stroke-linecap='round'/>\n" \
        "  <path d='M22 26 Q80 56 124 88 Q166 118 222 142' fill='none' stroke='#3b0764' stroke-width='10' stroke-linecap='round'/>\n" \
        "  <circle cx='82' cy='76' r='28' fill='#1e0b36' stroke='#c084fc' stroke-width='3'/>\n" \
        "  <ellipse cx='82' cy='76' rx='14' ry='7' fill='#f43f5e' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='82' cy='76' r='4' fill='#090d16'/>\n" \
        "  <circle cx='160' cy='86' r='26' fill='#1e0b36' stroke='#c084fc' stroke-width='3'/>\n" \
        "  <ellipse cx='160' cy='86' rx='13' ry='6' fill='#f43f5e' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='160' cy='86' r='3.5' fill='#090d16'/>"
    emit_svg("consuming_shadow", d, b)
}

# 25. boot_sequence (启动流程): 展开的蓝光全息六边形机甲装甲面板，顶部进度条满格点亮
function art_boot_sequence(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#081326'/><stop offset='55%' stop-color='#112b4f'/><stop offset='100%' stop-color='#081120'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect x='34' y='16' width='172' height='18' rx='4' fill='#0f172a' stroke='#38bdf8' stroke-width='2.5'/>\n" \
        "  <rect x='40' y='21' width='36' height='8' fill='#22d3ee'/>\n" \
        "  <rect x='82' y='21' width='36' height='8' fill='#38bdf8'/>\n" \
        "  <rect x='124' y='21' width='36' height='8' fill='#60a5fa'/>\n" \
        "  <rect x='166' y='21' width='34' height='8' fill='#fde047'/>\n" \
        "  <polygon points='120,44 166,64 166,112 120,136 74,112 74,64' fill='#1e3a8a' stroke='#38bdf8' stroke-width='3.5'/>\n" \
        "  <polygon points='120,58 152,72 152,106 120,122 88,106 88,72' fill='#0ea5e9' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polyline points='104,90 116,102 138,76' fill='none' stroke='#fef08a' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/>\n" \
        "  <line x1='24' y1='88' x2='74' y2='88' stroke='#38bdf8' stroke-width='3'/>\n" \
        "  <line x1='166' y1='88' x2='216' y2='88' stroke='#38bdf8' stroke-width='3'/>\n" \
        "  <circle cx='24' cy='88' r='5' fill='#fde047'/><circle cx='216' cy='88' r='5' fill='#fde047'/>"
    emit_svg("boot_sequence", d, b)
}

# 26. quadcast (四重释放): 中央菱形增幅棱镜将充能球能量分光为四道强力光柱射向四角
function art_quadcast(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0c1129'/><stop offset='50%' stop-color='#192d5c'/><stop offset='100%' stop-color='#0c1129'/></linearGradient>\n" \
        "    <radialGradient id='qb' cx='50%' cy='50%' r='45%'><stop offset='0%' stop-color='#fef08a' stop-opacity='0.85'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#qb)'/>\n" \
        "  <polygon points='120,80 0,8 30,0 120,66' fill='#38bdf8' opacity='0.85'/>\n" \
        "  <polygon points='120,80 240,8 210,0 120,66' fill='#38bdf8' opacity='0.85'/>\n" \
        "  <polygon points='120,80 0,152 30,160 120,94' fill='#22d3ee' opacity='0.85'/>\n" \
        "  <polygon points='120,80 240,152 210,160 120,94' fill='#22d3ee' opacity='0.85'/>\n" \
        "  <line x1='12' y1='10' x2='228' y2='150' stroke='#ffffff' stroke-width='3'/>\n" \
        "  <line x1='228' y1='10' x2='12' y2='150' stroke='#ffffff' stroke-width='3'/>\n" \
        "  <polygon points='120,38 158,80 120,122 82,80' fill='#1d4ed8' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <circle cx='120' cy='80' r='16' fill='#fde047' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='44' cy='30' r='10' fill='#fef08a' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='196' cy='30' r='10' fill='#fef08a' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='44' cy='130' r='10' fill='#67e8f9' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='196' cy='130' r='10' fill='#67e8f9' stroke='#090d16' stroke-width='2'/>"
    emit_svg("quadcast", d, b)
}

# 27. echo_form (回响形态): 故障机器人上半身与左右错位重叠的半透明青紫残影，背后展开声波光环
function art_echo_form(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0f102b'/><stop offset='55%' stop-color='#211f57'/><stop offset='100%' stop-color='#0b1630'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <circle cx='120' cy='78' r='64' fill='none' stroke='#a855f7' stroke-width='3' opacity='0.5'/>\n" \
        "  <circle cx='120' cy='78' r='48' fill='none' stroke='#38bdf8' stroke-width='2.5' opacity='0.65'/>\n" \
        "  <g opacity='0.45'>\n" \
        "    <circle cx='78' cy='58' r='18' fill='#a855f7' stroke='#e9d5ff' stroke-width='2'/>\n" \
        "    <polygon points='54,84 102,84 110,148 46,148' fill='#7e22ce' stroke='#e9d5ff' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g opacity='0.45'>\n" \
        "    <circle cx='162' cy='58' r='18' fill='#22d3ee' stroke='#cffafe' stroke-width='2'/>\n" \
        "    <polygon points='138,84 186,84 194,148 130,148' fill='#0284c7' stroke='#cffafe' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <circle cx='120' cy='54' r='22' fill='#334155' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='54' r='9' fill='#fde047' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='92,82 148,82 158,152 82,152' fill='#1e3a8a' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polygon points='120,94 134,114 120,134 106,114' fill='#38bdf8' stroke='#090d16' stroke-width='2'/>"
    emit_svg("echo_form", d, b)
}

# 28. multi_cast (多重释放): 连发轨道炮式环形加速导轨，多颗充能球沿螺旋轨迹连续发射冲击环
function art_multi_cast(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#091124'/><stop offset='60%' stop-color='#152b52'/><stop offset='100%' stop-color='#0d2240'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M18 132 Q88 94 220 26' fill='none' stroke='#38bdf8' stroke-width='10' opacity='0.35' stroke-linecap='round'/>\n" \
        "  <ellipse cx='66' cy='108' rx='14' ry='32' fill='none' stroke='#67e8f9' stroke-width='3.5'/>\n" \
        "  <ellipse cx='116' cy='82' rx='18' ry='40' fill='none' stroke='#38bdf8' stroke-width='4'/>\n" \
        "  <ellipse cx='168' cy='54' rx='22' ry='46' fill='none' stroke='#fde047' stroke-width='4'/>\n" \
        "  <circle cx='44' cy='118' r='13' fill='#60a5fa' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='92' cy='94' r='15' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='142' cy='68' r='17' fill='#22d3ee' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='196' cy='40' r='20' fill='#fef08a' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='196' cy='40' r='9' fill='#ffffff'/>"
    emit_svg("multi_cast", d, b)
}

# 29. subroutine (子程序): 阶梯式悬浮代码节点流程图，主芯片通过跳线驱动下方子模块迸发金火花
function art_subroutine(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0a1426'/><stop offset='60%' stop-color='#142744'/><stop offset='100%' stop-color='#08101e'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polyline points='66,44 120,44 120,82 174,82 174,118' fill='none' stroke='#38bdf8' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <polyline points='120,82 66,82 66,118' fill='none' stroke='#22d3ee' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <rect x='26' y='24' width='64' height='36' rx='6' fill='#1e3a8a' stroke='#38bdf8' stroke-width='3'/>\n" \
        "  <line x1='38' y1='38' x2='78' y2='38' stroke='#e0f2fe' stroke-width='3'/>\n" \
        "  <line x1='38' y1='48' x2='66' y2='48' stroke='#7dd3fc' stroke-width='3'/>\n" \
        "  <rect x='34' y='108' width='64' height='34' rx='6' fill='#0f766e' stroke='#5eead4' stroke-width='2.5'/>\n" \
        "  <rect x='142' y='108' width='64' height='34' rx='6' fill='#b45309' stroke='#fde047' stroke-width='2.5'/>\n" \
        "  <polygon points='174,114 166,126 175,126 171,138 184,123 175,123' fill='#fef08a'/>\n" \
        "  <circle cx='120' cy='82' r='10' fill='#fde047' stroke='#090d16' stroke-width='2.5'/>"
    emit_svg("subroutine", d, b)
}

# 30. cold_snap (寒流): 锋利锯齿状冰晶斩击弧线横切画面，冻结空气凝出冰凌与一颗冰霜球
function art_cold_snap(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#09192e'/><stop offset='55%' stop-color='#123d63'/><stop offset='100%' stop-color='#081829'/></linearGradient>\n" \
        "    <linearGradient id='slash' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#0284c7'/><stop offset='60%' stop-color='#a5f3fc'/><stop offset='100%' stop-color='#ffffff'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M16 134 Q102 104 220 20 Q138 122 36 148 Z' fill='url(#slash)' stroke='#090d16' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='76,94 94,64 100,90' fill='#e0f2fe' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='124,74 150,42 146,72' fill='#bae6fd' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='136,92 162,114 134,112' fill='#7dd3fc' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='66' cy='46' r='22' fill='#67e8f9' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='66,30 76,46 66,62 56,46' fill='#ffffff'/>\n" \
        "  <circle cx='186' cy='114' r='6' fill='#e0f2fe'/><circle cx='198' cy='96' r='4' fill='#bae6fd'/>"
    emit_svg("cold_snap", d, b)
}

# 31. lightning_rod (引雷针): 高耸避雷针尖塔直插乌云，引下金白霹雳导入下方金属盾形蓄电底座
function art_lightning_rod(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0c1328'/><stop offset='55%' stop-color='#1d2e52'/><stop offset='100%' stop-color='#0c1424'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M0 30 Q40 8 88 26 Q130 4 176 26 Q216 10 240 28 L240 0 L0 0 Z' fill='#1e293b' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polyline points='58,12 96,36 82,42 120,66' fill='none' stroke='#fde047' stroke-width='6' stroke-linejoin='round'/>\n" \
        "  <polyline points='184,12 144,36 158,42 120,66' fill='none' stroke='#38bdf8' stroke-width='5' stroke-linejoin='round'/>\n" \
        "  <polygon points='114,56 126,56 132,120 108,120' fill='#94a3b8' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='52' r='10' fill='#fef08a' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M64 114 L176 114 L162 152 L120 158 L78 152 Z' fill='#1e3a8a' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <circle cx='96' cy='134' r='8' fill='#fde047' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='144' cy='134' r='8' fill='#fde047' stroke='#090d16' stroke-width='2'/>"
    emit_svg("lightning_rod", d, b)
}

# 32. barrage (弹幕齐射): 左侧多颗不同轨道充能球排成扇形火控阵列，齐射密集平行光弹幕
function art_barrage(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#0a1730'/><stop offset='60%' stop-color='#142e57'/><stop offset='100%' stop-color='#1e1b4b'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <g stroke-linecap='round'>\n" \
        "    <line x1='54' y1='26' x2='228' y2='26' stroke='#fde047' stroke-width='8'/>\n" \
        "    <line x1='66' y1='58' x2='232' y2='58' stroke='#67e8f9' stroke-width='8'/>\n" \
        "    <line x1='74' y1='90' x2='234' y2='90' stroke='#38bdf8' stroke-width='8'/>\n" \
        "    <line x1='62' y1='122' x2='224' y2='122' stroke='#c084fc' stroke-width='8'/>\n" \
        "    <line x1='54' y1='26' x2='224' y2='26' stroke='#ffffff' stroke-width='3'/>\n" \
        "    <line x1='66' y1='58' x2='228' y2='58' stroke='#ffffff' stroke-width='3'/>\n" \
        "    <line x1='74' y1='90' x2='230' y2='90' stroke='#ffffff' stroke-width='3'/>\n" \
        "    <line x1='62' y1='122' x2='220' y2='122' stroke='#ffffff' stroke-width='3'/>\n" \
        "  </g>\n" \
        "  <circle cx='38' cy='26' r='14' fill='#facc15' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='50' cy='58' r='14' fill='#67e8f9' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='58' cy='90' r='14' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='46' cy='122' r='14' fill='#a855f7' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='228,16 238,26 228,36' fill='#fef08a'/>\n" \
        "  <polygon points='230,80 240,90 230,100' fill='#e0f2fe'/>"
    emit_svg("barrage", d, b)
}

# 33. fight_through (强撑): 布满红色伤痕裂纹的重装机械臂，仍死死撑起蓝光能量盾抵挡重击
function art_fight_through(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#240d16'/><stop offset='55%' stop-color='#1d253d'/><stop offset='100%' stop-color='#0a172e'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M16 144 L68 98 L122 106 L122 136 L68 136 L34 156 Z' fill='#475569' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polyline points='54,116 68,122 76,112 90,124' fill='none' stroke='#ef4444' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <polyline points='78,104 86,114 98,108' fill='none' stroke='#f87171' stroke-width='2.5'/>\n" \
        "  <path d='M126 18 C176 34 190 76 168 144 L136 144 C156 86 144 50 112 36 Z' fill='#0ea5e9' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <path d='M132 30 C166 44 176 80 158 134' fill='none' stroke='#e0f2fe' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <polygon points='172,72 224,42 204,74 234,82 202,94 220,120 172,88' fill='#fb7185' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='176' cy='80' r='9' fill='#fef08a'/>"
    emit_svg("fight_through", d, b)
}

# 34. rainbow (彩虹): 跨越画面的多色弧形光桥，下方悬浮雷/冰/暗三色充能球
function art_rainbow(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0e142e'/><stop offset='60%' stop-color='#1b2754'/><stop offset='100%' stop-color='#0b1024'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M16 138 A104 104 0 0 1 224 138' fill='none' stroke='#facc15' stroke-width='11'/>\n" \
        "  <path d='M28 138 A92 92 0 0 1 212 138' fill='none' stroke='#38bdf8' stroke-width='11'/>\n" \
        "  <path d='M40 138 A80 80 0 0 1 200 138' fill='none' stroke='#a855f7' stroke-width='11'/>\n" \
        "  <circle cx='64' cy='118' r='20' fill='#fde047' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polyline points='66,106 58,118 66,118 62,130' fill='none' stroke='#090d16' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <circle cx='120' cy='96' r='22' fill='#67e8f9' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='120,82 128,96 120,110 112,96' fill='#ffffff'/>\n" \
        "  <circle cx='176' cy='118' r='20' fill='#7c3aed' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='176' cy='118' r='9' fill='#1e0536' stroke='#e9d5ff' stroke-width='2'/>"
    emit_svg("rainbow", d, b)
}

# 35. loop (循环): 金属与蓝光交织的无限符号闭合磁轨，高亮充能球沿轨道拖出循环尾焰
function art_loop(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#091326'/><stop offset='55%' stop-color='#11294f'/><stop offset='100%' stop-color='#081020'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M68 44 C34 44 26 116 68 116 C106 116 134 44 172 44 C214 44 206 116 172 116 C134 116 106 44 68 44 Z' fill='none' stroke='#090d16' stroke-width='20'/>\n" \
        "  <path d='M68 44 C34 44 26 116 68 116 C106 116 134 44 172 44 C214 44 206 116 172 116 C134 116 106 44 68 44 Z' fill='none' stroke='#0284c7' stroke-width='12'/>\n" \
        "  <path d='M68 44 C34 44 26 116 68 116 C106 116 134 44 172 44 C214 44 206 116 172 116 C134 116 106 44 68 44 Z' fill='none' stroke='#7dd3fc' stroke-width='4'/>\n" \
        "  <polygon points='124,62 140,56 134,74' fill='#fef08a' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='116,98 100,104 106,86' fill='#fef08a' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='186' cy='62' r='16' fill='#fde047' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='186' cy='62' r='7' fill='#ffffff'/>"
    emit_svg("loop", d, b)
}

# 36. skim (快速检索): 数据档案架前，一道青色激光扫描束快速掠过倾斜展开的发光数据卡片
function art_skim(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#081526'/><stop offset='60%' stop-color='#102b47'/><stop offset='100%' stop-color='#07101f'/></linearGradient>\n" \
        "    <linearGradient id='scan' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#22d3ee' stop-opacity='0.75'/><stop offset='100%' stop-color='#38bdf8' stop-opacity='0.05'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='120,16 20,136 220,136' fill='url(#scan)'/>\n" \
        "  <polygon points='30,68 82,56 96,128 44,140' fill='#1e3a8a' stroke='#38bdf8' stroke-width='2.5'/>\n" \
        "  <polygon points='92,52 148,52 148,132 92,132' fill='#0284c7' stroke='#bae6fd' stroke-width='3'/>\n" \
        "  <polygon points='158,56 210,68 196,140 144,128' fill='#1e3a8a' stroke='#38bdf8' stroke-width='2.5'/>\n" \
        "  <line x1='22' y1='86' x2='218' y2='86' stroke='#fef08a' stroke-width='4'/>\n" \
        "  <line x1='22' y1='86' x2='218' y2='86' stroke='#ffffff' stroke-width='1.5'/>\n" \
        "  <circle cx='120' cy='16' r='8' fill='#22d3ee' stroke='#090d16' stroke-width='2.5'/>"
    emit_svg("skim", d, b)
}

# 37. strike_defect (打击): 机械爪臂自左下向右上挥出利落冷蓝电弧斩击，刃尖绽放火花
function art_strike_defect(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#0a1222'/><stop offset='55%' stop-color='#162845'/><stop offset='100%' stop-color='#0c1a30'/></linearGradient>\n" \
        "    <linearGradient id='arc' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#1d4ed8'/><stop offset='60%' stop-color='#38bdf8'/><stop offset='100%' stop-color='#ffffff'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M22 144 C78 134 154 88 214 18 C178 96 106 142 36 152 Z' fill='url(#arc)' stroke='#090d16' stroke-width='3'/>\n" \
        "  <path d='M16 110 L68 78 L92 104 L46 136 Z' fill='#475569' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='72,82 118,54 96,98' fill='#cbd5e1' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='208,24 218,38 232,36 218,48 222,62 208,52 194,58 202,44' fill='#fde047' stroke='#090d16' stroke-width='2'/>"
    emit_svg("strike_defect", d, b)
}

# 38. shatter (打碎): 中心晶莹充能球剧烈炸裂，无数锐利光棱碎片呈放射状全屏飞溅爆散
function art_shatter(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0d162c'/><stop offset='50%' stop-color='#1c3563'/><stop offset='100%' stop-color='#0a1224'/></linearGradient>\n" \
        "    <radialGradient id='boom' cx='50%' cy='50%' r='42%'><stop offset='0%' stop-color='#ffffff'/><stop offset='50%' stop-color='#38bdf8' stop-opacity='0.6'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#boom)'/>\n" \
        "  <g stroke='#090d16' stroke-width='2.5' stroke-linejoin='round'>\n" \
        "    <polygon points='116,66 96,24 128,36' fill='#e0f2fe'/>\n" \
        "    <polygon points='132,68 176,22 162,56' fill='#7dd3fc'/>\n" \
        "    <polygon points='136,84 214,68 184,96' fill='#bae6fd'/>\n" \
        "    <polygon points='130,96 184,142 146,130' fill='#38bdf8'/>\n" \
        "    <polygon points='112,96 76,144 96,110' fill='#67e8f9'/>\n" \
        "    <polygon points='102,84 26,96 58,68' fill='#e0f2fe'/>\n" \
        "    <polygon points='104,70 46,28 84,48' fill='#7dd3fc'/>\n" \
        "  </g>\n" \
        "  <polygon points='120,58 128,74 146,80 128,86 120,102 112,86 94,80 112,74' fill='#fef08a' stroke='#090d16' stroke-width='2'/>"
    emit_svg("shatter", d, b)
}

# 39. capacitor (扩容): 环形机械卡槽支架向外扩张，两侧新展开金属爪环亮起两个空球槽
function art_capacitor(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0a1526'/><stop offset='55%' stop-color='#152b4a'/><stop offset='100%' stop-color='#091220'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M28 118 Q120 44 212 118' fill='none' stroke='#475569' stroke-width='12' stroke-linecap='round'/>\n" \
        "  <path d='M28 118 Q120 44 212 118' fill='none' stroke='#38bdf8' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <circle cx='120' cy='58' r='20' fill='#0f172a' stroke='#94a3b8' stroke-width='4'/>\n" \
        "  <circle cx='54' cy='96' r='22' fill='#0c2a4a' stroke='#38bdf8' stroke-width='4'/>\n" \
        "  <circle cx='186' cy='96' r='22' fill='#0c2a4a' stroke='#38bdf8' stroke-width='4'/>\n" \
        "  <line x1='46' y1='96' x2='62' y2='96' stroke='#fef08a' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <line x1='54' y1='88' x2='54' y2='104' stroke='#fef08a' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <line x1='178' y1='96' x2='194' y2='96' stroke='#fef08a' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <line x1='186' y1='88' x2='186' y2='104' stroke='#fef08a' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <polyline points='26,64 14,76 26,88' fill='none' stroke='#67e8f9' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <polyline points='214,64 226,76 214,88' fill='none' stroke='#67e8f9' stroke-width='3.5' stroke-linecap='round'/>"
    emit_svg("capacitor", d, b)
}

# 40. sweeping_beam (扫荡射线): 高处机甲眼部发射宽扇面横向横扫炽热蓝白光幕，地面留下灼烧弧痕
function art_sweeping_beam(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#091326'/><stop offset='60%' stop-color='#142a4f'/><stop offset='100%' stop-color='#0b101d'/></linearGradient>\n" \
        "    <linearGradient id='fan' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#ffffff'/><stop offset='45%' stop-color='#38bdf8' stop-opacity='0.8'/><stop offset='100%' stop-color='#0284c7' stop-opacity='0.2'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='120,24 14,132 226,132' fill='url(#fan)'/>\n" \
        "  <line x1='120' y1='24' x2='18' y2='130' stroke='#e0f2fe' stroke-width='4'/>\n" \
        "  <line x1='120' y1='24' x2='222' y2='130' stroke='#e0f2fe' stroke-width='4'/>\n" \
        "  <rect x='92' y='8' width='56' height='26' rx='8' fill='#334155' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='21' r='9' fill='#fef08a' stroke='#090d16' stroke-width='2'/>\n" \
        "  <path d='M12 134 Q120 150 228 134' fill='none' stroke='#fde047' stroke-width='7' stroke-linecap='round'/>\n" \
        "  <path d='M24 134 Q120 146 216 134' fill='none' stroke='#ffffff' stroke-width='2.5' stroke-linecap='round'/>"
    emit_svg("sweeping_beam", d, b)
}

# 41. refract (折射): 巨大透明三角光学棱镜置于中央，入射光束折射分裂双股光束与双玻璃球
function art_refract(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0c1426'/><stop offset='55%' stop-color='#192844'/><stop offset='100%' stop-color='#0b1322'/></linearGradient>\n" \
        "    <linearGradient id='prism' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#ffffff' stop-opacity='0.85'/><stop offset='50%' stop-color='#bae6fd' stop-opacity='0.45'/><stop offset='100%' stop-color='#38bdf8' stop-opacity='0.7'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <line x1='4' y1='90' x2='96' y2='76' stroke='#ffffff' stroke-width='7'/>\n" \
        "  <line x1='138' y1='68' x2='232' y2='36' stroke='#67e8f9' stroke-width='7'/>\n" \
        "  <line x1='144' y1='86' x2='232' y2='122' stroke='#f472b6' stroke-width='7'/>\n" \
        "  <polygon points='120,22 168,128 72,128' fill='url(#prism)' stroke='#e0f2fe' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <line x1='120' y1='24' x2='110' y2='126' stroke='#ffffff' stroke-width='2' opacity='0.7'/>\n" \
        "  <circle cx='204' cy='46' r='16' fill='#e2e8f0' opacity='0.85' stroke='#ffffff' stroke-width='2.5'/>\n" \
        "  <circle cx='204' cy='112' r='16' fill='#cbd5e1' opacity='0.85' stroke='#ffffff' stroke-width='2.5'/>\n" \
        "  <polygon points='204,36 212,46 204,56 196,46' fill='#ffffff'/>\n" \
        "  <polygon points='204,102 212,112 204,122 196,112' fill='#ffffff'/>"
    emit_svg("refract", d, b)
}

# 42. flak_cannon (散射炮): 喇叭口重型高射炮筒轰鸣喷射炽热金属破片、螺栓与火球霰弹
function art_flak_cannon(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#19131c'/><stop offset='55%' stop-color='#2b2130'/><stop offset='100%' stop-color='#141826'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='8,124 88,68 112,108 32,158' fill='#475569' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polygon points='82,58 106,44 134,94 106,116' fill='#64748b' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polygon points='116,74 176,18 156,66 226,44 166,86 218,124 148,96' fill='#f97316' opacity='0.75'/>\n" \
        "  <g fill='#cbd5e1' stroke='#090d16' stroke-width='2'>\n" \
        "    <polygon points='150,40 166,34 162,50'/><rect x='184' y='24' width='14' height='10'/>\n" \
        "    <polygon points='196,62 216,56 210,74'/><polygon points='172,94 190,90 184,108'/>\n" \
        "    <rect x='204' y='100' width='14' height='10'/><circle cx='144' cy='72' r='6' fill='#fef08a'/>\n" \
        "  </g>"
    emit_svg("flak_cannon", d, b)
}

# 43. spinner (旋转工艺): 高速旋转精密玻璃车床转盘，环绕旋转臂塑形多面玻璃充能球
function art_spinner(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0e1726'/><stop offset='55%' stop-color='#1c2f47'/><stop offset='100%' stop-color='#0c1421'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <ellipse cx='120' cy='124' rx='78' ry='20' fill='#334155' stroke='#090d16' stroke-width='3'/>\n" \
        "  <ellipse cx='120' cy='118' rx='56' ry='12' fill='#64748b' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M52 80 A68 30 0 0 1 188 80' fill='none' stroke='#a5f3fc' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <path d='M188 80 A68 30 0 0 1 52 80' fill='none' stroke='#38bdf8' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <circle cx='120' cy='74' r='34' fill='#cbd5e1' opacity='0.8' stroke='#ffffff' stroke-width='3'/>\n" \
        "  <polygon points='120,44 146,74 120,104 94,74' fill='#e0f2fe' opacity='0.7' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='184,74 198,80 184,88' fill='#fef08a'/>\n" \
        "  <polygon points='56,74 42,80 56,88' fill='#fef08a'/>"
    emit_svg("spinner", d, b)
}

# 44. shadow_shield (暗影之盾): 幽紫黑曜石哥特弧形大盾，盾心嵌入旋转黑暗球，边缘缭绕暗影焰
function art_shadow_shield(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#120724'/><stop offset='60%' stop-color='#261147'/><stop offset='100%' stop-color='#0a0414'/></linearGradient>\n" \
        "    <linearGradient id='shd' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#4c1d95'/><stop offset='100%' stop-color='#1e1b4b'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M58 28 Q120 12 182 28 L174 96 Q156 134 120 148 Q84 134 66 96 Z' fill='url(#shd)' stroke='#c084fc' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M72 38 Q120 26 168 38 L162 92 Q148 122 120 134 Q92 122 78 92 Z' fill='#1e0b36' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='120' cy='80' r='26' fill='#090412' stroke='#a855f7' stroke-width='3.5'/>\n" \
        "  <circle cx='120' cy='80' r='12' fill='#7e22ce'/>\n" \
        "  <path d='M42 52 Q54 34 62 60' fill='none' stroke='#a855f7' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <path d='M198 52 Q186 34 178 60' fill='none' stroke='#a855f7' stroke-width='4' stroke-linecap='round'/>"
    emit_svg("shadow_shield", d, b)
}

# 45. bulk_up (暴涨): 重型机械躯干装甲外扩膨胀，红橙液压活塞鼓胀喷汽，背后一颗球槽碎裂
function art_bulk_up(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#1f0f14'/><stop offset='55%' stop-color='#331b24'/><stop offset='100%' stop-color='#121626'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <circle cx='120' cy='34' r='18' fill='none' stroke='#64748b' stroke-width='3'/>\n" \
        "  <polyline points='108,22 122,34 114,44 132,48' fill='none' stroke='#ef4444' stroke-width='3'/>\n" \
        "  <polygon points='54,56 186,56 208,104 178,148 62,148 32,104' fill='#475569' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polygon points='76,72 164,72 174,104 156,136 84,136 66,104' fill='#ef4444' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='24' y='88' width='34' height='18' rx='4' fill='#f97316' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <rect x='182' y='88' width='34' height='18' rx='4' fill='#f97316' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polyline points='100,114 120,86 140,114' fill='none' stroke='#fef08a' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/>"
    emit_svg("bulk_up", d, b)
}

# 46. tempest (暴风雨): 翻涌深蓝雷暴积雨云压境，数道分支闪电劈下，云中翻滚多颗雷电球
function art_tempest(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#090f24'/><stop offset='55%' stop-color='#172c54'/><stop offset='100%' stop-color='#0b162e'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M-8 56 Q24 22 68 38 Q112 8 158 34 Q202 18 248 52 L248 0 L-8 0 Z' fill='#1e293b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polyline points='56,48 42,84 62,84 44,142' fill='none' stroke='#fde047' stroke-width='5' stroke-linejoin='round'/>\n" \
        "  <polyline points='122,42 106,86 128,86 108,150' fill='none' stroke='#fef08a' stroke-width='7' stroke-linejoin='round'/>\n" \
        "  <polyline points='184,48 168,84 188,84 170,142' fill='none' stroke='#38bdf8' stroke-width='5' stroke-linejoin='round'/>\n" \
        "  <circle cx='66' cy='50' r='14' fill='#facc15' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='124' cy='46' r='16' fill='#fde047' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='182' cy='50' r='14' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>"
    emit_svg("tempest", d, b)
}

# 47. machine_learning (机器学习): 神经网络三层发光节点拓扑图，金青突触脉冲向右流动
function art_machine_learning(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#081326'/><stop offset='60%' stop-color='#112547'/><stop offset='100%' stop-color='#091326'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <g stroke='#38bdf8' stroke-width='2.2' opacity='0.75'>\n" \
        "    <line x1='42' y1='38' x2='116' y2='28'/><line x1='42' y1='38' x2='116' y2='80'/><line x1='42' y1='38' x2='116' y2='132'/>\n" \
        "    <line x1='42' y1='80' x2='116' y2='28'/><line x1='42' y1='80' x2='116' y2='80'/><line x1='42' y1='80' x2='116' y2='132'/>\n" \
        "    <line x1='42' y1='122' x2='116' y2='80'/><line x1='42' y1='122' x2='116' y2='132'/>\n" \
        "    <line x1='116' y1='28' x2='194' y2='56'/><line x1='116' y1='80' x2='194' y2='56'/>\n" \
        "    <line x1='116' y1='80' x2='194' y2='106'/><line x1='116' y1='132' x2='194' y2='106'/>\n" \
        "  </g>\n" \
        "  <g stroke='#090d16' stroke-width='2.5'>\n" \
        "    <circle cx='42' cy='38' r='11' fill='#60a5fa'/><circle cx='42' cy='80' r='11' fill='#60a5fa'/><circle cx='42' cy='122' r='11' fill='#60a5fa'/>\n" \
        "    <circle cx='116' cy='28' r='12' fill='#22d3ee'/><circle cx='116' cy='80' r='14' fill='#fde047'/><circle cx='116' cy='132' r='12' fill='#22d3ee'/>\n" \
        "    <circle cx='194' cy='56' r='15' fill='#38bdf8'/><circle cx='194' cy='106' r='15' fill='#34d399'/>\n" \
        "  </g>"
    emit_svg("machine_learning", d, b)
}

# 48. modded (模组改造): 敞开机器人胸腔舱门内，扳手加装闪烁青光模块化插件板与额外球槽
function art_modded(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#101726'/><stop offset='55%' stop-color='#1e2e47'/><stop offset='100%' stop-color='#0c121e'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect x='54' y='24' width='132' height='114' rx='10' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='70' y='38' width='100' height='86' rx='6' fill='#0f172a' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='54,28 24,42 24,124 54,134' fill='#475569' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='186,28 216,42 216,124 186,134' fill='#475569' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='82' y='52' width='38' height='58' rx='4' fill='#0284c7' stroke='#7dd3fc' stroke-width='2.5'/>\n" \
        "  <circle cx='144' cy='80' r='18' fill='#1e3a8a' stroke='#fde047' stroke-width='3'/>\n" \
        "  <path d='M144 46 L184 18 L194 30 L154 58 Z' fill='#cbd5e1' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='144' cy='80' r='7' fill='#38bdf8'/>"
    emit_svg("modded", d, b)
}

# 49. gunk_up (污秽攻击): 高压喷管甩出三道粘稠荧光毒绿淤泥弹与溅射液滴
function art_gunk_up(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0e1a12'/><stop offset='55%' stop-color='#19331e'/><stop offset='100%' stop-color='#0a120d'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect x='8' y='64' width='48' height='32' rx='6' fill='#475569' stroke='#090d16' stroke-width='3'/>\n" \
        "  <path d='M56 76 C92 48 134 30 198 34 C214 36 218 56 196 60 C142 64 102 74 56 80 Z' fill='#84cc16' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M56 80 C106 80 156 74 214 82 C228 84 226 102 208 104 C156 104 106 90 56 84 Z' fill='#65a30d' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M56 84 C96 106 142 126 192 132 C210 134 212 116 192 112 C146 106 104 94 56 84 Z' fill='#a3e635' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='182' cy='46' r='6' fill='#ecfccb'/><circle cx='196' cy='92' r='7' fill='#ecfccb'/>\n" \
        "  <circle cx='164' cy='124' r='5' fill='#ecfccb'/><circle cx='134' cy='26' r='7' fill='#84cc16' stroke='#090d16' stroke-width='2'/>"
    emit_svg("gunk_up", d, b)
}

# 50. chaos (混沌): 扭曲万花筒式多色漩涡裂隙，雷/冰/暗/等离子四色弧流无序交缠
function art_chaos(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#190a2b'/><stop offset='50%' stop-color='#122447'/><stop offset='100%' stop-color='#241219'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M120 80 C120 26 200 22 198 80 C196 128 134 146 92 126' fill='none' stroke='#facc15' stroke-width='8' stroke-linecap='round'/>\n" \
        "  <path d='M120 80 C120 134 40 138 42 80 C44 32 106 14 148 34' fill='none' stroke='#38bdf8' stroke-width='8' stroke-linecap='round'/>\n" \
        "  <path d='M120 80 C66 80 58 26 120 24 C172 22 184 84 156 124' fill='none' stroke='#a855f7' stroke-width='7' stroke-linecap='round'/>\n" \
        "  <path d='M120 80 C174 80 182 134 120 136 C68 138 56 76 84 36' fill='none' stroke='#fb923c' stroke-width='7' stroke-linecap='round'/>\n" \
        "  <circle cx='120' cy='80' r='18' fill='#ffffff' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='80' r='8' fill='#090d16'/>"
    emit_svg("chaos", d, b)
}

# 51. darkness (漆黑): 吞噬光线的深渊黑球高悬，周围坍缩暗紫引力环向中心收束
function art_darkness(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#07030f'/><stop offset='55%' stop-color='#1d0b38'/><stop offset='100%' stop-color='#06020d'/></linearGradient>\n" \
        "    <radialGradient id='dk' cx='50%' cy='50%' r='45%'><stop offset='0%' stop-color='#000000'/><stop offset='65%' stop-color='#7c3aed' stop-opacity='0.8'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#dk)'/>\n" \
        "  <ellipse cx='120' cy='80' rx='88' ry='30' fill='none' stroke='#a855f7' stroke-width='4'/>\n" \
        "  <ellipse cx='120' cy='80' rx='66' ry='56' fill='none' stroke='#6d28d9' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='80' r='34' fill='#05020a' stroke='#c084fc' stroke-width='4'/>\n" \
        "  <polygon points='120,56 130,80 120,104 110,80' fill='#9333ea'/>\n" \
        "  <circle cx='54' cy='50' r='5' fill='#e9d5ff'/><circle cx='188' cy='112' r='5' fill='#e9d5ff'/>\n" \
        "  <circle cx='184' cy='46' r='4' fill='#c084fc'/><circle cx='56' cy='112' r='4' fill='#c084fc'/>"
    emit_svg("darkness", d, b)
}

# 52. rocket_punch (火箭飞拳): 脱离臂肘的巨型机械铁拳拖着炽烈红橙尾焰破空斜冲右上
function art_rocket_punch(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#1e0f12'/><stop offset='55%' stop-color='#1b243d'/><stop offset='100%' stop-color='#0c1a33'/></linearGradient>\n" \
        "    <linearGradient id='flm' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#ef4444'/><stop offset='60%' stop-color='#f97316'/><stop offset='100%' stop-color='#fef08a'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='12,148 84,80 112,112 24,158' fill='url(#flm)'/>\n" \
        "  <polygon points='38,136 90,90 104,106' fill='#ffffff'/>\n" \
        "  <path d='M84 74 L142 36 L196 36 L210 62 L182 94 L126 112 Z' fill='#38bdf8' stroke='#090d16' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <rect x='146' y='40' width='14' height='36' rx='4' fill='#94a3b8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <rect x='164' y='40' width='14' height='38' rx='4' fill='#94a3b8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <rect x='182' y='44' width='14' height='34' rx='4' fill='#94a3b8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M166 18 Q218 40 202 106' fill='none' stroke='#e0f2fe' stroke-width='3.5' stroke-linecap='round'/>"
    emit_svg("rocket_punch", d, b)
}

# 53. smokestack (烟囱): 高耸工业铸铁烟囱林立，顶部喷涌滚滚炽红火星与厚重灰黑浓烟云
function art_smokestack(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#1c1215'/><stop offset='55%' stop-color='#2b2029'/><stop offset='100%' stop-color='#121622'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M48 68 Q34 36 68 24 Q96 6 134 20 Q168 4 196 28 Q224 38 206 66 Z' fill='#475569' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='62,158 72,68 104,68 114,158' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polygon points='136,158 144,82 174,82 182,158' fill='#475569' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='66' y='64' width='44' height='10' fill='#94a3b8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <rect x='138' y='78' width='42' height='10' fill='#94a3b8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <g fill='#f97316' stroke='#090d16' stroke-width='1.5'>\n" \
        "    <circle cx='88' cy='46' r='7'/><circle cx='116' cy='34' r='6'/><circle cx='158' cy='58' r='7'/>\n" \
        "    <circle cx='182' cy='40' r='5'/><circle cx='72' cy='30' r='5' fill='#fef08a'/>\n" \
        "  </g>"
    emit_svg("smokestack", d, b)
}

# 54. hotfix (热修复): 发光电路板缺口处，炽热电烙铁正焊上发光金线跳线，迸出亮青十字星芒
function art_hotfix(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0a1a22'/><stop offset='60%' stop-color='#13303d'/><stop offset='100%' stop-color='#09131a'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect x='18' y='34' width='204' height='106' rx='8' fill='#0f3d3e' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polyline points='34,104 82,104 98,86' fill='none' stroke='#38bdf8' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <polyline points='142,86 158,104 206,104' fill='none' stroke='#38bdf8' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <path d='M98 86 Q120 62 142 86' fill='none' stroke='#fde047' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <polygon points='124,78 192,14 208,28 138,88' fill='#94a3b8' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='124,78 138,88 118,92' fill='#f97316' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='118,62 123,78 138,84 123,90 118,106 113,90 98,84 113,78' fill='#ffffff' stroke='#38bdf8' stroke-width='2'/>"
    emit_svg("hotfix", d, b)
}

# 55. claw (爪击): 漆黑夜色中四道并行炽青电弧利爪抓痕斜劈而下，锐利金属爪尖清晰
function art_claw(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#060d1c'/><stop offset='55%' stop-color='#0e2140'/><stop offset='100%' stop-color='#060a14'/></linearGradient>\n" \
        "    <linearGradient id='clw' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#ffffff'/><stop offset='50%' stop-color='#22d3ee'/><stop offset='100%' stop-color='#1d4ed8'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M26 24 Q86 64 148 144 Q102 88 46 14 Z' fill='url(#clw)' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M62 18 Q122 58 184 138 Q138 82 82 8 Z' fill='url(#clw)' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M98 18 Q158 58 214 132 Q172 78 118 8 Z' fill='url(#clw)' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M138 22 Q188 54 228 112 Q194 68 156 12 Z' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='148' cy='140' r='5' fill='#fef08a'/><circle cx='184' cy='134' r='5' fill='#fef08a'/>"
    emit_svg("claw", d, b)
}

# 56. tesla_coil (特斯拉线圈): 铜环缠绕的高塔特斯拉线圈顶端银球向四周跳跃狂野蓝白高压电弧
function art_tesla_coil(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0a1228'/><stop offset='60%' stop-color='#172c54'/><stop offset='100%' stop-color='#0a0f1f'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='84,154 96,130 144,130 156,154' fill='#334155' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='106' y='58' width='28' height='74' fill='#64748b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='96' y='70' width='48' height='10' rx='4' fill='#d97706' stroke='#090d16' stroke-width='2'/>\n" \
        "  <rect x='94' y='88' width='52' height='10' rx='4' fill='#d97706' stroke='#090d16' stroke-width='2'/>\n" \
        "  <rect x='92' y='106' width='56' height='10' rx='4' fill='#d97706' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='120' cy='42' r='20' fill='#cbd5e1' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <circle cx='114' cy='36' r='6' fill='#ffffff'/>\n" \
        "  <g fill='none' stroke='#67e8f9' stroke-width='4' stroke-linejoin='round' stroke-linecap='round'>\n" \
        "    <polyline points='100,42 74,26 64,46 28,32'/>\n" \
        "    <polyline points='140,42 166,24 176,44 212,30'/>\n" \
        "    <polyline points='102,52 70,74 52,64 20,90'/>\n" \
        "    <polyline points='138,52 170,74 188,64 220,90'/>\n" \
        "  </g>"
    emit_svg("tesla_coil", d, b)
}

# 57. glasswork (玻璃工艺): 工匠钳夹持高透光棱面玻璃盾与精致玻璃充能球，折出银白高光
function art_glasswork(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0e1929'/><stop offset='55%' stop-color='#1e344d'/><stop offset='100%' stop-color='#0d1624'/></linearGradient>\n" \
        "    <linearGradient id='gl' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#ffffff' stop-opacity='0.9'/><stop offset='50%' stop-color='#bae6fd' stop-opacity='0.5'/><stop offset='100%' stop-color='#94a3b8' stop-opacity='0.7'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='38,32 120,18 140,104 82,142 32,102' fill='url(#gl)' stroke='#ffffff' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <line x1='38' y1='32' x2='82' y2='142' stroke='#e0f2fe' stroke-width='2'/>\n" \
        "  <line x1='120' y1='18' x2='82' y2='142' stroke='#e0f2fe' stroke-width='2'/>\n" \
        "  <circle cx='176' cy='76' r='34' fill='url(#gl)' stroke='#ffffff' stroke-width='3'/>\n" \
        "  <polygon points='176,48 198,76 176,104 154,76' fill='#ffffff' opacity='0.55'/>\n" \
        "  <path d='M160 148 L174 112 M194 148 L180 112' stroke='#64748b' stroke-width='6' stroke-linecap='round'/>"
    emit_svg("glasswork", d, b)
}

# 58. ball_lightning (球状闪电): 拖曳闪电尾迹高速飞行的耀眼金蓝雷球轰击地面碎石
function art_ball_lightning(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0b132b'/><stop offset='55%' stop-color='#192e5c'/><stop offset='100%' stop-color='#0c1426'/></linearGradient>\n" \
        "    <radialGradient id='orb' cx='42%' cy='38%' r='55%'><stop offset='0%' stop-color='#ffffff'/><stop offset='45%' stop-color='#fde047'/><stop offset='100%' stop-color='#0284c7'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polyline points='10,34 52,48 42,64 98,74' fill='none' stroke='#38bdf8' stroke-width='6' stroke-linejoin='round'/>\n" \
        "  <polyline points='16,66 64,66 56,84 112,86' fill='none' stroke='#fde047' stroke-width='5' stroke-linejoin='round'/>\n" \
        "  <circle cx='146' cy='82' r='38' fill='url(#orb)' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polyline points='118,64 138,76 130,90 154,84 166,102' fill='none' stroke='#ffffff' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='178,130 198,118 214,134 190,144' fill='#475569' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polygon points='202,94 222,82 228,104' fill='#64748b' stroke='#090d16' stroke-width='2'/>"
    emit_svg("ball_lightning", d, b)
}

# 59. zap (电击): 两根倾斜电极钳尖端之间击穿空气，迸发剧烈Z字形金白电弧
function art_zap(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#0c1529'/><stop offset='50%' stop-color='#18315e'/><stop offset='100%' stop-color='#0c1529'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='0,118 52,78 64,92 14,136' fill='#64748b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='240,42 188,82 176,68 226,24' fill='#64748b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='58' cy='84' r='10' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='182' cy='76' r='10' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polyline points='64,84 96,52 114,98 144,58 176,76' fill='none' stroke='#facc15' stroke-width='10' stroke-linejoin='round' stroke-linecap='round'/>\n" \
        "  <polyline points='64,84 96,52 114,98 144,58 176,76' fill='none' stroke='#ffffff' stroke-width='4' stroke-linejoin='round' stroke-linecap='round'/>\n" \
        "  <circle cx='120' cy='78' r='18' fill='#fef08a' opacity='0.5'/>"
    emit_svg("zap", d, b)
}

# 60. voltaic (电流相生): 串联成链的五颗闪电充能球彼此通过高压电弧连结成电网矩阵
function art_voltaic(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#091328'/><stop offset='55%' stop-color='#16325e'/><stop offset='100%' stop-color='#0a162e'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <g fill='none' stroke='#fde047' stroke-width='4.5' stroke-linejoin='round'>\n" \
        "    <polyline points='42,46 82,36 120,80'/><polyline points='120,80 158,36 198,46'/>\n" \
        "    <polyline points='42,114 82,124 120,80'/><polyline points='120,80 158,124 198,114'/>\n" \
        "    <polyline points='42,46 32,80 42,114'/><polyline points='198,46 208,80 198,114'/>\n" \
        "  </g>\n" \
        "  <g stroke='#090d16' stroke-width='2.5'>\n" \
        "    <circle cx='42' cy='46' r='16' fill='#facc15'/><circle cx='198' cy='46' r='16' fill='#facc15'/>\n" \
        "    <circle cx='42' cy='114' r='16' fill='#38bdf8'/><circle cx='198' cy='114' r='16' fill='#38bdf8'/>\n" \
        "    <circle cx='120' cy='80' r='22' fill='#fef08a'/>\n" \
        "  </g>\n" \
        "  <circle cx='120' cy='80' r='10' fill='#ffffff'/>"
    emit_svg("voltaic", d, b)
}

# 61. white_noise (白噪声): 机械示波器屏上错位青白噪点条纹与锯齿雪花波形
function art_white_noise(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#111827'/><stop offset='100%' stop-color='#090d16'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect x='22' y='18' width='196' height='124' rx='10' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='34' y='30' width='172' height='100' rx='5' fill='#0f172a' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <g fill='#e2e8f0' opacity='0.65'>\n" \
        "    <rect x='42' y='38' width='38' height='6'/><rect x='110' y='44' width='64' height='5'/>\n" \
        "    <rect x='54' y='58' width='86' height='5'/><rect x='158' y='64' width='40' height='6'/>\n" \
        "    <rect x='40' y='108' width='58' height='5'/><rect x='124' y='114' width='70' height='6'/>\n" \
        "  </g>\n" \
        "  <polyline points='38,84 54,62 66,104 82,54 96,110 112,48 128,112 142,58 158,102 174,66 188,96 202,80' fill='none' stroke='#22d3ee' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polyline points='44,82 62,72 80,92 104,64 126,96 150,70 176,90 198,78' fill='none' stroke='#ffffff' stroke-width='2'/>"
    emit_svg("white_noise", d, b)
}

# 62. go_for_the_eyes (眼部攻击): 机械刺针直戳惊恐睁大的巨大怪物赤红独眼，迸出眩晕金星
function art_go_for_the_eyes(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#210c14'/><stop offset='60%' stop-color='#331420'/><stop offset='100%' stop-color='#120b18'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M52 80 Q138 14 224 80 Q138 146 52 80 Z' fill='#f8fafc' stroke='#090d16' stroke-width='4'/>\n" \
        "  <circle cx='144' cy='80' r='34' fill='#dc2626' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='144' cy='80' r='14' fill='#090d16'/>\n" \
        "  <polygon points='8,92 126,76 134,84 18,112' fill='#38bdf8' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='132,64 140,76 154,80 140,84 132,96 124,84 110,80 124,76' fill='#fef08a' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='168' cy='58' r='5' fill='#ffffff'/>"
    emit_svg("go_for_the_eyes", d, b)
}

# 63. defragment (碎片整理): 左侧散乱歪斜数据方块，经中央蓝光梳理后在右侧整齐排成青金矩阵
function art_defragment(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#1e1121'/><stop offset='50%' stop-color='#112642'/><stop offset='100%' stop-color='#0a2638'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <g stroke='#090d16' stroke-width='2'>\n" \
        "    <polygon points='18,30 38,24 44,44 24,50' fill='#ef4444'/>\n" \
        "    <polygon points='46,56 68,48 74,70 52,78' fill='#f97316'/>\n" \
        "    <polygon points='16,86 36,92 30,114 10,108' fill='#64748b'/>\n" \
        "    <polygon points='50,110 74,104 78,128 54,134' fill='#94a3b8'/>\n" \
        "  </g>\n" \
        "  <rect x='106' y='12' width='16' height='136' fill='#38bdf8' opacity='0.5'/>\n" \
        "  <line x1='114' y1='10' x2='114' y2='150' stroke='#e0f2fe' stroke-width='4'/>\n" \
        "  <g stroke='#090d16' stroke-width='2'>\n" \
        "    <rect x='140' y='32' width='22' height='22' rx='3' fill='#38bdf8'/>\n" \
        "    <rect x='168' y='32' width='22' height='22' rx='3' fill='#22d3ee'/>\n" \
        "    <rect x='196' y='32' width='22' height='22' rx='3' fill='#fde047'/>\n" \
        "    <rect x='140' y='62' width='22' height='22' rx='3' fill='#22d3ee'/>\n" \
        "    <rect x='168' y='62' width='22' height='22' rx='3' fill='#fde047'/>\n" \
        "    <rect x='196' y='62' width='22' height='22' rx='3' fill='#38bdf8'/>\n" \
        "    <rect x='140' y='92' width='22' height='22' rx='3' fill='#fde047'/>\n" \
        "    <rect x='168' y='92' width='22' height='22' rx='3' fill='#38bdf8'/>\n" \
        "    <rect x='196' y='92' width='22' height='22' rx='3' fill='#22d3ee'/>\n" \
        "  </g>"
    emit_svg("defragment", d, b)
}

# 64. null (空值): 醒目斜杠空集符号悬浮于深紫黑洞数据格网中，吞噬光线形成暗影球
function art_null(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0e071a'/><stop offset='55%' stop-color='#21103b'/><stop offset='100%' stop-color='#090412'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <g stroke='#4c1d95' stroke-width='1.5' opacity='0.5'>\n" \
        "    <line x1='0' y1='40' x2='240' y2='40'/><line x1='0' y1='80' x2='240' y2='80'/><line x1='0' y1='120' x2='240' y2='120'/>\n" \
        "    <line x1='60' y1='0' x2='60' y2='160'/><line x1='120' y1='0' x2='120' y2='160'/><line x1='180' y1='0' x2='180' y2='160'/>\n" \
        "  </g>\n" \
        "  <circle cx='120' cy='80' r='44' fill='#090414' stroke='#c084fc' stroke-width='8'/>\n" \
        "  <line x1='74' y1='126' x2='166' y2='34' stroke='#f43f5e' stroke-width='10' stroke-linecap='round'/>\n" \
        "  <line x1='74' y1='126' x2='166' y2='34' stroke='#fecdd3' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <circle cx='120' cy='80' r='14' fill='#7e22ce'/>"
    emit_svg("null", d, b)
}

# 65. buffer (缓冲): 双层蜂巢六边形半透明力场护罩完美弹开右侧袭来的尖锐红光箭矢
function art_buffer(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#09192e'/><stop offset='60%' stop-color='#122b4a'/><stop offset='100%' stop-color='#261124'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M92 14 C146 30 146 130 92 146' fill='none' stroke='#38bdf8' stroke-width='10' stroke-linecap='round'/>\n" \
        "  <path d='M72 24 C118 38 118 122 72 136' fill='none' stroke='#67e8f9' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <polygon points='92,50 112,62 112,86 92,98 72,86 72,62' fill='#0ea5e9' opacity='0.55' stroke='#e0f2fe' stroke-width='2.5'/>\n" \
        "  <polygon points='136,80 176,66 168,76 226,76 226,84 168,84 176,94' fill='#f43f5e' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M132 54 Q152 68 158 34' fill='none' stroke='#fef08a' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <path d='M132 106 Q152 92 158 126' fill='none' stroke='#fef08a' stroke-width='4' stroke-linecap='round'/>"
    emit_svg("buffer", d, b)
}

# 66. compile_driver (编译冲击): 三色数据轨道汇聚入锥形发光编译钻头高速向前冲刺
function art_compile_driver(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#0a1326'/><stop offset='60%' stop-color='#152b4f'/><stop offset='100%' stop-color='#0b1a36'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M10 34 Q68 38 110 72' fill='none' stroke='#facc15' stroke-width='7' stroke-linecap='round'/>\n" \
        "  <path d='M10 80 L110 80' fill='none' stroke='#67e8f9' stroke-width='7' stroke-linecap='round'/>\n" \
        "  <path d='M10 126 Q68 122 110 88' fill='none' stroke='#a855f7' stroke-width='7' stroke-linecap='round'/>\n" \
        "  <polygon points='102,42 224,80 102,118 118,80' fill='#38bdf8' stroke='#090d16' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='124,62 204,80 124,98' fill='#e0f2fe'/>\n" \
        "  <circle cx='34' cy='34' r='9' fill='#facc15' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='34' cy='80' r='9' fill='#67e8f9' stroke='#090d16' stroke-width='2'/>\n" \
        "  <circle cx='34' cy='126' r='9' fill='#a855f7' stroke='#090d16' stroke-width='2'/>"
    emit_svg("compile_driver", d, b)
}

# 67. fusion (聚变): 托卡马克磁约束环中央，白热炽烈青橙核聚变等离子太阳爆发耀眼光晕
function art_fusion(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0a1529'/><stop offset='50%' stop-color='#192a4d'/><stop offset='100%' stop-color='#1f1426'/></linearGradient>\n" \
        "    <radialGradient id='pls' cx='50%' cy='50%' r='45%'><stop offset='0%' stop-color='#ffffff'/><stop offset='40%' stop-color='#22d3ee'/><stop offset='75%' stop-color='#f97316' stop-opacity='0.6'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#pls)'/>\n" \
        "  <ellipse cx='120' cy='80' rx='86' ry='32' fill='none' stroke='#38bdf8' stroke-width='5'/>\n" \
        "  <ellipse cx='120' cy='80' rx='36' ry='64' fill='none' stroke='#fb923c' stroke-width='5'/>\n" \
        "  <circle cx='120' cy='80' r='28' fill='#fef08a' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='80' r='16' fill='#ffffff'/>\n" \
        "  <circle cx='46' cy='80' r='7' fill='#38bdf8'/><circle cx='194' cy='80' r='7' fill='#38bdf8'/>"
    emit_svg("fusion", d, b)
}

# 68. helix_drill (螺旋钻击): 巨大双螺旋纹钢钻头高速旋转斜刺右下，卷起青白气旋与火花
function art_helix_drill(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0e1526'/><stop offset='55%' stop-color='#1c2d4a'/><stop offset='100%' stop-color='#0c111f'/></linearGradient>\n" \
        "    <linearGradient id='drl' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#cbd5e1'/><stop offset='55%' stop-color='#38bdf8'/><stop offset='100%' stop-color='#1e3a8a'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='28,16 102,42 212,138 74,98 16,58' fill='url(#drl)' stroke='#090d16' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M48 74 L94 42 M82 94 L128 66 M118 112 L160 92 M156 124 L188 114' stroke='#090d16' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <path d='M52 72 L96 44 M86 92 L130 68 M122 110 L162 94' stroke='#e0f2fe' stroke-width='2' stroke-linecap='round'/>\n" \
        "  <ellipse cx='126' cy='84' rx='18' ry='48' fill='none' stroke='#67e8f9' stroke-width='3' opacity='0.75'/>\n" \
        "  <polygon points='210,136 224,122 222,138 236,144 218,148 214,158 206,144' fill='#fde047'/>"
    emit_svg("helix_drill", d, b)
}

# 69. momentum_strike (趁势打击): 流线型机甲肩盾借高速冲刺残影向前猛撞，拖出层层速度线
function art_momentum_strike(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#0a1226'/><stop offset='60%' stop-color='#172f5c'/><stop offset='100%' stop-color='#0d2240'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <g stroke='#38bdf8' stroke-width='3.5' stroke-linecap='round'>\n" \
        "    <line x1='12' y1='42' x2='118' y2='42'/><line x1='4' y1='80' x2='132' y2='80'/><line x1='16' y1='118' x2='116' y2='118'/>\n" \
        "  </g>\n" \
        "  <polygon points='72,38 128,80 72,122 92,80' fill='#1d4ed8' opacity='0.45'/>\n" \
        "  <polygon points='108,32 168,80 108,128 130,80' fill='#0284c7' opacity='0.7'/>\n" \
        "  <polygon points='144,24 222,80 144,136 168,80' fill='#38bdf8' stroke='#090d16' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='172,56 208,80 172,104' fill='#fef08a'/>"
    emit_svg("momentum_strike", d, b)
}

# 70. supercritical (超临界态): 高压反应堆核心指针爆表，玻璃容器内沸腾炽白超临界流体，四阀泄压
function art_supercritical(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#190e26'/><stop offset='55%' stop-color='#142e4d'/><stop offset='100%' stop-color='#0b1322'/></linearGradient>\n" \
        "    <radialGradient id='sc' cx='50%' cy='52%' r='44%'><stop offset='0%' stop-color='#ffffff'/><stop offset='50%' stop-color='#22d3ee' stop-opacity='0.8'/><stop offset='100%' stop-color='#f97316' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#sc)'/>\n" \
        "  <rect x='76' y='28' width='88' height='104' rx='18' fill='#0f172a' stroke='#94a3b8' stroke-width='4'/>\n" \
        "  <rect x='88' y='40' width='64' height='80' rx='12' fill='#22d3ee' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='120' cy='80' r='22' fill='#ffffff'/>\n" \
        "  <g stroke='#fef08a' stroke-width='6' stroke-linecap='round'>\n" \
        "    <line x1='74' y1='52' x2='24' y2='32'/><line x1='166' y1='52' x2='216' y2='32'/>\n" \
        "    <line x1='74' y1='108' x2='24' y2='128'/><line x1='166' y1='108' x2='216' y2='128'/>\n" \
        "  </g>\n" \
        "  <circle cx='120' cy='24' r='14' fill='#ef4444' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <line x1='120' y1='24' x2='130' y2='16' stroke='#fef08a' stroke-width='3'/>"
    emit_svg("supercritical", d, b)
}

# 71. hyperbeam (超能光束): 占据大半画幅的毁灭性超粗炽白青色主炮激光束横贯屏幕
function art_hyperbeam(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#090d1c'/><stop offset='50%' stop-color='#0c2b4a'/><stop offset='100%' stop-color='#090d1c'/></linearGradient>\n" \
        "    <linearGradient id='hb' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0284c7'/><stop offset='25%' stop-color='#67e8f9'/><stop offset='50%' stop-color='#ffffff'/><stop offset='75%' stop-color='#67e8f9'/><stop offset='100%' stop-color='#0284c7'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect x='34' y='34' width='206' height='92' fill='url(#hb)'/>\n" \
        "  <rect x='34' y='62' width='206' height='36' fill='#ffffff'/>\n" \
        "  <ellipse cx='42' cy='80' rx='22' ry='54' fill='#e0f2fe' stroke='#38bdf8' stroke-width='4'/>\n" \
        "  <polygon points='0,24 44,44 44,116 0,136' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <g stroke='#fef08a' stroke-width='3' stroke-linecap='round'>\n" \
        "    <line x1='74' y1='24' x2='156' y2='24'/><line x1='116' y1='136' x2='218' y2='136'/>\n" \
        "    <line x1='52' y1='144' x2='96' y2='144'/><line x1='174' y1='18' x2='230' y2='18'/>\n" \
        "  </g>"
    emit_svg("hyperbeam", d, b)
}

# 72. ftl (超越光速): 深空星海拉长成漫天放射状跃迁星线，流线型蓝银机甲核心突破光障
function art_ftl(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#050816'/><stop offset='50%' stop-color='#0d1f42'/><stop offset='100%' stop-color='#050816'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <g stroke='#7dd3fc' stroke-width='2.5' stroke-linecap='round'>\n" \
        "    <line x1='120' y1='80' x2='8' y2='12'/><line x1='120' y1='80' x2='232' y2='12'/>\n" \
        "    <line x1='120' y1='80' x2='8' y2='148'/><line x1='120' y1='80' x2='232' y2='148'/>\n" \
        "    <line x1='120' y1='80' x2='4' y2='80'/><line x1='120' y1='80' x2='236' y2='80'/>\n" \
        "    <line x1='120' y1='80' x2='120' y2='6'/><line x1='120' y1='80' x2='120' y2='154'/>\n" \
        "    <line x1='120' y1='80' x2='52' y2='8'/><line x1='120' y1='80' x2='188' y2='152'/>\n" \
        "  </g>\n" \
        "  <ellipse cx='120' cy='80' rx='54' ry='22' fill='none' stroke='#fef08a' stroke-width='3'/>\n" \
        "  <polygon points='92,80 128,58 156,80 128,102' fill='#38bdf8' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='126' cy='80' r='9' fill='#ffffff'/>"
    emit_svg("ftl", d, b)
}

# 73. overclock (超频): 烫红发热芯片处理器冒出橙红热浪与火花，上方高速超限指针爆表
function art_overclock(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#2a0a0a'/><stop offset='55%' stop-color='#3d1a14'/><stop offset='100%' stop-color='#121626'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <g stroke='#fb923c' stroke-width='4' stroke-linecap='round'>\n" \
        "    <line x1='66' y1='80' x2='44' y2='80'/><line x1='66' y1='100' x2='44' y2='100'/><line x1='66' y1='120' x2='44' y2='120'/>\n" \
        "    <line x1='174' y1='80' x2='196' y2='80'/><line x1='174' y1='100' x2='196' y2='100'/><line x1='174' y1='120' x2='196' y2='120'/>\n" \
        "  </g>\n" \
        "  <rect x='66' y='64' width='108' height='74' rx='8' fill='#dc2626' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='84' y='78' width='72' height='46' rx='5' fill='#f97316' stroke='#fef08a' stroke-width='2.5'/>\n" \
        "  <path d='M86 50 A34 34 0 0 1 154 50' fill='none' stroke='#ef4444' stroke-width='7' stroke-linecap='round'/>\n" \
        "  <line x1='120' y1='52' x2='148' y2='30' stroke='#fef08a' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <circle cx='120' cy='52' r='6' fill='#ffffff'/>\n" \
        "  <path d='M96 98 Q106 84 116 98 Q126 112 136 98' fill='none' stroke='#fef08a' stroke-width='3.5'/>"
    emit_svg("overclock", d, b)
}

# 74. iteration (迭代): 三层逐级放大嵌套的发光循环螺旋齿轮与回旋箭头，迸出双卡片轮廓
function art_iteration(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0a1426'/><stop offset='60%' stop-color='#142c4f'/><stop offset='100%' stop-color='#08111f'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <circle cx='120' cy='80' r='58' fill='none' stroke='#1d4ed8' stroke-width='6'/>\n" \
        "  <circle cx='120' cy='80' r='40' fill='none' stroke='#38bdf8' stroke-width='6'/>\n" \
        "  <circle cx='120' cy='80' r='22' fill='none' stroke='#fde047' stroke-width='5'/>\n" \
        "  <polygon points='172,56 186,78 164,74' fill='#38bdf8'/>\n" \
        "  <polygon points='68,104 54,82 76,86' fill='#38bdf8'/>\n" \
        "  <rect x='22' y='26' width='26' height='36' rx='3' fill='#60a5fa' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <rect x='192' y='98' width='26' height='36' rx='3' fill='#fde047' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='120' cy='80' r='9' fill='#ffffff'/>"
    emit_svg("iteration", d, b)
}

# 75. adaptive_strike (适应打击): 机械刀刃一劈而下，刀影在半空自动复制出第二把半透明青光镜像刃
function art_adaptive_strike(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0c1428'/><stop offset='55%' stop-color='#182c52'/><stop offset='100%' stop-color='#0a1222'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='38,140 164,18 188,28 74,148' fill='#cbd5e1' stroke='#090d16' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <line x1='52' y1='138' x2='172' y2='24' stroke='#ffffff' stroke-width='3'/>\n" \
        "  <polygon points='88,144 202,32 222,42 120,150' fill='#38bdf8' opacity='0.6' stroke='#67e8f9' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <path d='M104 66 Q128 54 146 68' fill='none' stroke='#fde047' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <polygon points='144,60 156,70 140,74' fill='#fde047'/>"
    emit_svg("adaptive_strike", d, b)
}

# 76. genetic_algorithm (遗传算法): 斜贯画面的发光蓝绿双螺旋 DNA 链，碱基对由六边形护盾片组成
function art_genetic_algorithm(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#071b1f'/><stop offset='55%' stop-color='#0e3440'/><stop offset='100%' stop-color='#081624'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M20 34 Q70 10 120 80 Q170 150 220 126' fill='none' stroke='#38bdf8' stroke-width='7' stroke-linecap='round'/>\n" \
        "  <path d='M20 126 Q70 150 120 80 Q170 10 220 34' fill='none' stroke='#34d399' stroke-width='7' stroke-linecap='round'/>\n" \
        "  <g stroke='#e0f2fe' stroke-width='4' stroke-linecap='round'>\n" \
        "    <line x1='46' y1='32' x2='46' y2='128'/><line x1='74' y1='42' x2='74' y2='118'/>\n" \
        "    <line x1='166' y1='42' x2='166' y2='118'/><line x1='194' y1='32' x2='194' y2='128'/>\n" \
        "  </g>\n" \
        "  <polygon points='120,56 142,68 142,92 120,104 98,92 98,68' fill='#22d3ee' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='120' cy='80' r='8' fill='#fef08a'/>"
    emit_svg("genetic_algorithm", d, b)
}

# 77. reboot (重启): 发光圆形电源重启符号与环绕旋转刷新双箭头，背景网格重新点亮
function art_reboot(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#081626'/><stop offset='55%' stop-color='#102e4a'/><stop offset='100%' stop-color='#071220'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M86 38 A52 52 0 1 0 154 38' fill='none' stroke='#22d3ee' stroke-width='12' stroke-linecap='round'/>\n" \
        "  <line x1='120' y1='18' x2='120' y2='72' stroke='#fef08a' stroke-width='12' stroke-linecap='round'/>\n" \
        "  <path d='M54 66 A68 68 0 0 1 114 14' fill='none' stroke='#38bdf8' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <polygon points='110,6 126,14 110,22' fill='#38bdf8'/>\n" \
        "  <path d='M186 94 A68 68 0 0 1 126 146' fill='none' stroke='#38bdf8' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <polygon points='130,138 114,146 130,154' fill='#38bdf8'/>"
    emit_svg("reboot", d, b)
}

# 78. feral (野性): 故障机器人眼部迸发猩红狂光，双臂伸出狂乱锋利锯齿兽爪扑击
function art_feral(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#210a12'/><stop offset='55%' stop-color='#331220'/><stop offset='100%' stop-color='#140a18'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M84 30 L156 30 L168 74 L120 96 L72 74 Z' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polygon points='88,52 114,60 92,66' fill='#ef4444'/>\n" \
        "  <polygon points='152,52 126,60 148,66' fill='#ef4444'/>\n" \
        "  <path d='M22 146 L42 84 L62 116 L76 80 L88 128 L52 152 Z' fill='#cbd5e1' stroke='#090d16' stroke-width='3'/>\n" \
        "  <path d='M218 146 L198 84 L178 116 L164 80 L152 128 L188 152 Z' fill='#cbd5e1' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polyline points='102,118 112,106 120,118 128,106 138,118' fill='none' stroke='#f97316' stroke-width='4' stroke-linejoin='round'/>"
    emit_svg("feral", d, b)
}

# 79. defend_defect (防御): 规整坚实蓝银六边形机甲臂盾正面立起，盾面镶嵌发光菱芯
function art_defend_defect(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0a1628'/><stop offset='60%' stop-color='#152f52'/><stop offset='100%' stop-color='#08111f'/></linearGradient>\n" \
        "    <linearGradient id='armr' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#94a3b8'/><stop offset='50%' stop-color='#38bdf8'/><stop offset='100%' stop-color='#1e3a8a'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='120,16 184,42 178,108 120,146 62,108 56,42' fill='url(#armr)' stroke='#090d16' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <polygon points='120,32 168,52 164,102 120,130 76,102 72,52' fill='#0f294a' stroke='#7dd3fc' stroke-width='2.5'/>\n" \
        "  <polygon points='120,52 142,80 120,108 98,80' fill='#38bdf8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='120' cy='80' r='9' fill='#e0f2fe'/>"
    emit_svg("defend_defect", d, b)
}

# 80. meteor_strike (陨石打击): 拖着炽烈蓝橙大气燃烧尾焰的巨型陨石斜砸地面，伴飞三颗等离子星火球
function art_meteor_strike(    d, b) {
    d = "    <linearGradient id='bg' x1='1' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0b1026'/><stop offset='55%' stop-color='#2b172c'/><stop offset='100%' stop-color='#3d1514'/></linearGradient>\n" \
        "    <linearGradient id='tail' x1='1' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#22d3ee' stop-opacity='0.2'/><stop offset='60%' stop-color='#f97316'/><stop offset='100%' stop-color='#fef08a'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='226,4 166,4 66,86 116,130 236,36' fill='url(#tail)'/>\n" \
        "  <polygon points='72,82 114,76 132,106 110,136 74,132 58,104' fill='#44403c' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polygon points='76,94 102,90 112,110 88,120' fill='#f97316'/>\n" \
        "  <circle cx='46' cy='46' r='14' fill='#22d3ee' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='188' cy='102' r='14' fill='#22d3ee' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='162' cy='132' r='12' fill='#fb923c' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M16 146 Q92 134 156 154' fill='none' stroke='#fef08a' stroke-width='4'/>"
    emit_svg("meteor_strike", d, b)
}

# 81. focused_strike (集中打击): 精密瞄准光圈层层锁定中心红点，凝练蓝金重击穿刺光枪精准命中
function art_focused_strike(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#0a1426'/><stop offset='55%' stop-color='#152c52'/><stop offset='100%' stop-color='#0b1324'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <circle cx='146' cy='80' r='54' fill='none' stroke='#38bdf8' stroke-width='3'/>\n" \
        "  <circle cx='146' cy='80' r='34' fill='none' stroke='#67e8f9' stroke-width='3'/>\n" \
        "  <circle cx='146' cy='80' r='14' fill='#ef4444' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <line x1='146' y1='14' x2='146' y2='44' stroke='#fef08a' stroke-width='3'/>\n" \
        "  <line x1='146' y1='116' x2='146' y2='146' stroke='#fef08a' stroke-width='3'/>\n" \
        "  <line x1='212' y1='80' x2='182' y2='80' stroke='#fef08a' stroke-width='3'/>\n" \
        "  <polygon points='8,66 138,76 146,80 138,84 8,94' fill='#fde047' stroke='#090d16' stroke-width='3'/>\n" \
        "  <line x1='16' y1='80' x2='140' y2='80' stroke='#ffffff' stroke-width='3'/>"
    emit_svg("focused_strike", d, b)
}

# 82. storm (雷暴): 低垂黑蓝风暴旋云笼罩尖塔，云层间交织网状紫蓝雷电，中央凝聚巨型雷电核
function art_storm(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0b0f26'/><stop offset='55%' stop-color='#1e2959'/><stop offset='100%' stop-color='#0b1024'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <ellipse cx='120' cy='58' rx='98' ry='36' fill='#1e293b' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <ellipse cx='120' cy='58' rx='66' ry='22' fill='#334155' stroke='#60a5fa' stroke-width='2.5'/>\n" \
        "  <circle cx='120' cy='58' r='16' fill='#fde047' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <polyline points='108,72 86,104 102,108 76,148' fill='none' stroke='#38bdf8' stroke-width='5' stroke-linejoin='round'/>\n" \
        "  <polyline points='132,72 154,104 138,108 164,148' fill='none' stroke='#a855f7' stroke-width='5' stroke-linejoin='round'/>\n" \
        "  <polyline points='120,74 114,112 128,116 120,152' fill='none' stroke='#fef08a' stroke-width='6' stroke-linejoin='round'/>"
    emit_svg("storm", d, b)
}

# 83. thunder (雷霆): 从天顶垂直贯通地面的极粗金白霹雳天雷，炸开环形冲击波与四散电蛇
function art_thunder(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0a1226'/><stop offset='60%' stop-color='#1a305e'/><stop offset='100%' stop-color='#0c1424'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <ellipse cx='120' cy='136' rx='88' ry='18' fill='none' stroke='#38bdf8' stroke-width='4'/>\n" \
        "  <ellipse cx='120' cy='136' rx='54' ry='11' fill='#fde047' opacity='0.5'/>\n" \
        "  <polygon points='108,0 144,0 124,62 156,62 104,140 122,82 90,82' fill='#facc15' stroke='#090d16' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='116,8 134,8 118,68 142,68 110,126 120,78 102,78' fill='#ffffff'/>\n" \
        "  <polyline points='88,128 56,112 36,124' fill='none' stroke='#67e8f9' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polyline points='152,128 184,112 204,124' fill='none' stroke='#67e8f9' stroke-width='3.5' stroke-linejoin='round'/>"
    emit_svg("thunder", d, b)
}

# 84. leap (飞跃): 故障机器人轻盈腾空跃起跨过红激光障碍，足底喷射双股青蓝推进气流
function art_leap(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='1' y2='0'><stop offset='0%' stop-color='#0a1326'/><stop offset='60%' stop-color='#17335c'/><stop offset='100%' stop-color='#0b1e3b'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M16 138 Q106 24 216 42' fill='none' stroke='#38bdf8' stroke-width='6' opacity='0.45' stroke-linecap='round'/>\n" \
        "  <line x1='0' y1='124' x2='240' y2='124' stroke='#ef4444' stroke-width='5'/>\n" \
        "  <line x1='0' y1='124' x2='240' y2='124' stroke='#fecaca' stroke-width='2'/>\n" \
        "  <circle cx='146' cy='46' r='16' fill='#38bdf8' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='124,62 162,62 152,96 116,90' fill='#1e3a8a' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='118,90 90,116 114,98' fill='#22d3ee'/>\n" \
        "  <polygon points='146,94 122,120 140,100' fill='#fef08a'/>"
    emit_svg("leap", d, b)
}

# 85. uproar (骚动): 扩张喇叭状高能扩音器震荡出狂乱红橙声波纹，将四周零件与牌影震飞
function art_uproar(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#1f0d1c'/><stop offset='55%' stop-color='#36192e'/><stop offset='100%' stop-color='#121629'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='18,64 68,54 106,24 106,136 68,106 18,96' fill='#475569' stroke='#090d16' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <ellipse cx='106' cy='80' rx='14' ry='56' fill='#f97316' stroke='#090d16' stroke-width='3'/>\n" \
        "  <path d='M128 42 Q156 80 128 118' fill='none' stroke='#fde047' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <path d='M154 24 Q194 80 154 136' fill='none' stroke='#fb7185' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <path d='M182 12 Q232 80 182 148' fill='none' stroke='#38bdf8' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <polygon points='198,28 222,22 226,46 202,52' fill='#cbd5e1' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='202,114 226,120 220,142 196,136' fill='#38bdf8' stroke='#090d16' stroke-width='2'/>"
    emit_svg("uproar", d, b)
}

# 86. boost_away (高速脱离): 双背翼喷气背包全功率向后喷出蓝焰急速左上弹射，原地留下眩晕烟雾
function art_boost_away(    d, b) {
    d = "    <linearGradient id='bg' x1='1' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#1a1426'/><stop offset='55%' stop-color='#172b4d'/><stop offset='100%' stop-color='#091f3d'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <circle cx='188' cy='124' r='26' fill='#64748b' opacity='0.55' stroke='#94a3b8' stroke-width='2.5'/>\n" \
        "  <circle cx='158' cy='134' r='18' fill='#475569' opacity='0.55'/>\n" \
        "  <polygon points='96,68 184,116 146,132 82,84' fill='#38bdf8' opacity='0.8'/>\n" \
        "  <polygon points='100,72 158,110 138,118 88,82' fill='#fef08a'/>\n" \
        "  <polygon points='38,24 106,48 92,86 24,62' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <polygon points='54,36 96,52 88,74 46,58' fill='#0ea5e9' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <circle cx='192' cy='102' r='5' fill='#fde047'/><circle cx='212' cy='118' r='4' fill='#fde047'/>"
    emit_svg("boost_away", d, b)
}

# 87. fuel (燃料 - 衍生卡): 工业级透明防爆燃料罐，内盛发光琥珀橙高能液体，顶配压力阀
function art_fuel(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#241109'/><stop offset='55%' stop-color='#381e10'/><stop offset='100%' stop-color='#171012'/></linearGradient>\n" \
        "    <linearGradient id='oil' x1='0' y1='1' x2='0' y2='0'><stop offset='0%' stop-color='#ea580c'/><stop offset='55%' stop-color='#f59e0b'/><stop offset='100%' stop-color='#fef08a'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect x='74' y='30' width='92' height='114' rx='14' fill='#334155' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <rect x='98' y='14' width='44' height='18' rx='4' fill='#94a3b8' stroke='#090d16' stroke-width='3'/>\n" \
        "  <rect x='86' y='52' width='68' height='80' rx='8' fill='url(#oil)' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M120 68 C134 86 138 104 120 116 C102 104 106 86 120 68 Z' fill='#ffffff' opacity='0.85'/>\n" \
        "  <path d='M120 82 C128 94 128 104 120 110 C112 104 112 94 120 82 Z' fill='#ef4444'/>\n" \
        "  <line x1='86' y1='76' x2='154' y2='76' stroke='#090d16' stroke-width='2' opacity='0.4'/>"
    emit_svg("fuel", d, b)
}

# 88. void (虚空 - 状态卡): 吞噬一切的纯黑吸积黑洞与扭曲暗紫星环，边缘破碎虚空棱片被吸入
function art_void(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#05020a'/><stop offset='50%' stop-color='#17082e'/><stop offset='100%' stop-color='#040108'/></linearGradient>\n" \
        "    <radialGradient id='bh' cx='50%' cy='50%' r='46%'><stop offset='0%' stop-color='#000000'/><stop offset='58%' stop-color='#6b21a8'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <rect width='240' height='160' fill='url(#bh)'/>\n" \
        "  <ellipse cx='120' cy='80' rx='96' ry='24' fill='none' stroke='#a855f7' stroke-width='5'/>\n" \
        "  <circle cx='120' cy='80' r='38' fill='#000000' stroke='#d8b4fe' stroke-width='3'/>\n" \
        "  <polygon points='30,30 56,42 44,58' fill='#7e22ce' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='210,130 184,118 196,102' fill='#7e22ce' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='196,26 178,46 206,48' fill='#c084fc' stroke='#090d16' stroke-width='2'/>"
    emit_svg("void", d, b)
}

# 89. slimed (黏液 - 状态卡): 鼓泡蠕动的半透明荧光毒绿黏液巨块，向下拉出数条粘稠滴落液丝
function art_slimed(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0b1a10'/><stop offset='60%' stop-color='#14301b'/><stop offset='100%' stop-color='#08120c'/></linearGradient>\n" \
        "    <linearGradient id='slm' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#bef264'/><stop offset='55%' stop-color='#65a30d'/><stop offset='100%' stop-color='#365314'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M42 74 C40 34 86 20 120 26 C158 20 198 38 196 78 C196 104 176 112 172 138 C170 148 156 148 156 134 C156 114 142 108 134 114 C126 120 128 148 114 148 C100 148 104 118 92 112 C80 106 72 136 60 132 C48 128 56 104 42 74 Z' fill='url(#slm)' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <circle cx='88' cy='62' r='12' fill='#ecfccb' opacity='0.7' stroke='#3f6212' stroke-width='2'/>\n" \
        "  <circle cx='144' cy='58' r='16' fill='#ecfccb' opacity='0.65' stroke='#3f6212' stroke-width='2'/>\n" \
        "  <circle cx='118' cy='86' r='9' fill='#d9f99d' opacity='0.75'/>"
    emit_svg("slimed", d, b)
}

# 90. dazed (晕眩 - 状态卡): 灰蓝迷雾中倾斜环绕飞旋的发光金白四角星与螺旋晕圈
function art_dazed(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#141826'/><stop offset='55%' stop-color='#262e47'/><stop offset='100%' stop-color='#111421'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <path d='M120 80 C120 62 146 62 146 80 C146 106 94 106 94 80 C94 44 168 44 168 80 C168 124 72 124 72 80' fill='none' stroke='#94a3b8' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <ellipse cx='120' cy='76' rx='84' ry='34' fill='none' stroke='#cbd5e1' stroke-width='3' opacity='0.7'/>\n" \
        "  <polygon points='52,48 58,62 72,66 58,70 52,84 46,70 32,66 46,62' fill='#fef08a' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='188,36 193,48 206,52 193,56 188,68 183,56 170,52 183,48' fill='#fde047' stroke='#090d16' stroke-width='2'/>\n" \
        "  <polygon points='172,102 177,114 190,118 177,122 172,134 167,122 154,118 167,114' fill='#ffffff' stroke='#090d16' stroke-width='2'/>"
    emit_svg("dazed", d, b)
}

# 91. debris (碎屑 - 状态卡): 散落堆叠的断裂金属板、弯曲生锈齿轮、折断螺栓与冒烟残损电线
function art_debris(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#18161a'/><stop offset='55%' stop-color='#29262e'/><stop offset='100%' stop-color='#121114'/></linearGradient>"
    b = "  <rect width='240' height='160' fill='url(#bg)'/>\n" \
        "  <polygon points='26,138 78,84 148,108 118,148' fill='#475569' stroke='#090d16' stroke-width='3'/>\n" \
        "  <polygon points='116,136 168,78 218,124 184,148' fill='#64748b' stroke='#090d16' stroke-width='3'/>\n" \
        "  <circle cx='98' cy='84' r='26' fill='#78716c' stroke='#090d16' stroke-width='3.5'/>\n" \
        "  <circle cx='98' cy='84' r='10' fill='#1c1917' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <rect x='132' y='44' width='48' height='16' rx='3' fill='#94a3b8' stroke='#090d16' stroke-width='2.5'/>\n" \
        "  <path d='M64 114 Q42 86 58 58 Q70 38 48 26' fill='none' stroke='#ea580c' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <path d='M162 96 Q194 74 182 44' fill='none' stroke='#38bdf8' stroke-width='3.5' stroke-linecap='round'/>"
    emit_svg("debris", d, b)
}

BEGIN {
    art_all_for_one()
    art_synthesis()
    art_signal_boost()
    art_biased_cognition()
    art_charge_battery()
    art_beam_cell()
    art_hologram()
    art_scavenge()
    art_turbo()
    art_ice_lance()
    art_chill()
    art_glacier()
    art_hailstorm()
    art_coolant()
    art_coolheaded()
    art_sunder()
    art_creative_ai()
    art_scrape()
    art_trash_to_treasure()
    art_compact()
    art_double_energy()
    art_dualcast()
    art_synchronize()
    art_consuming_shadow()
    art_boot_sequence()

    art_quadcast()
    art_echo_form()
    art_multi_cast()
    art_subroutine()
    art_cold_snap()
    art_lightning_rod()
    art_barrage()
    art_fight_through()
    art_rainbow()
    art_loop()
    art_skim()
    art_strike_defect()
    art_shatter()
    art_capacitor()
    art_sweeping_beam()
    art_refract()
    art_flak_cannon()
    art_spinner()
    art_shadow_shield()
    art_bulk_up()
    art_tempest()
    art_machine_learning()
    art_modded()
    art_gunk_up()
    art_chaos()

    art_darkness()
    art_rocket_punch()
    art_smokestack()
    art_hotfix()
    art_claw()
    art_tesla_coil()
    art_glasswork()
    art_ball_lightning()
    art_zap()
    art_voltaic()
    art_white_noise()
    art_go_for_the_eyes()
    art_defragment()
    art_null()
    art_buffer()
    art_compile_driver()
    art_fusion()
    art_helix_drill()
    art_momentum_strike()
    art_supercritical()
    art_hyperbeam()
    art_ftl()
    art_overclock()
    art_iteration()
    art_adaptive_strike()

    art_genetic_algorithm()
    art_reboot()
    art_feral()
    art_defend_defect()
    art_meteor_strike()
    art_focused_strike()
    art_storm()
    art_thunder()
    art_leap()
    art_uproar()
    art_boost_away()

    art_fuel()
    art_void()
    art_slimed()
    art_dazed()
    art_debris()

    print "Generated 91 Defect & status/derived card SVGs successfully."
}
