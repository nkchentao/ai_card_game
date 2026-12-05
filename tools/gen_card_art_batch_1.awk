# 批量生成第 1 批（44 张）《杀戮尖塔 2》风格 1 对 1 专属具象卡牌矢量插画
# 兼容 Godot 4.3 ThorVG（严禁 filter/text/mask/clipPath）

function emit_svg(id, defs, body,    path, svg) {
    path = "game/assets/cards/card_" id ".svg"
    svg = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 256 192' width='256' height='192'>\n"
    svg = svg "  <defs>\n" defs "\n  </defs>\n"
    svg = svg body "\n"
    svg = svg "</svg>\n"
    gsub(/\x27/, "\"", svg)
    printf "%s", svg > path
    close(path)
}

# 1. abrasive (磨蚀 - power): 旋转火石磨刀轮高速打磨锋利刃口，火星四溅
function art_abrasive(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#19131d'/><stop offset='55%' stop-color='#2c1a24'/><stop offset='100%' stop-color='#110d15'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='56%' cy='50%' r='45%'>" \
        "<stop offset='0%' stop-color='#ff9f1c' stop-opacity='0.65'/><stop offset='60%' stop-color='#e74c3c' stop-opacity='0.2'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <radialGradient id='wheel' cx='42%' cy='38%' r='60%'>" \
        "<stop offset='0%' stop-color='#b5a898'/><stop offset='55%' stop-color='#6e655f'/><stop offset='100%' stop-color='#393335'/></radialGradient>\n" \
        "    <linearGradient id='blade' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#f4fbff'/><stop offset='55%' stop-color='#9cb8cc'/><stop offset='100%' stop-color='#485e70'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <path d='M0 154 L256 140 L256 192 L0 192 Z' fill='#141019' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M48 168 L74 118 L114 118 L138 168 Z' fill='#453c48' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <circle cx='94' cy='96' r='58' fill='url(#wheel)' stroke='#0b0f18' stroke-width='4'/>\n" \
        "  <circle cx='94' cy='96' r='44' fill='none' stroke='#4b4342' stroke-width='3' stroke-dasharray='14 8'/>\n" \
        "  <circle cx='94' cy='96' r='30' fill='none' stroke='#998c80' stroke-width='2.5' stroke-dasharray='9 7'/>\n" \
        "  <path d='M60 66 Q94 46 126 68' fill='none' stroke='#e6d9c8' stroke-width='3' stroke-linecap='round' opacity='0.65'/>\n" \
        "  <circle cx='94' cy='96' r='14' fill='#28232d' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <circle cx='94' cy='96' r='6' fill='#d6a85a' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <path d='M138 78 L236 28 L244 46 L154 96 L134 94 Z' fill='url(#blade)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M148 84 L232 39' fill='none' stroke='#ffffff' stroke-width='2.5' stroke-linecap='round'/>\n" \
        "  <path d='M218 54 L238 44 L244 56 L224 66 Z' fill='#6c4230' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='148,88 162,74 156,92 174,88 158,100 172,114 152,106 144,122 142,102 128,96' fill='#fff6b0' stroke='#ff7b00' stroke-width='2' stroke-linejoin='round'/>\n" \
        "  <g stroke='#ffb703' stroke-width='3' stroke-linecap='round'>\n" \
        "    <line x1='156' y1='96' x2='208' y2='122'/>\n" \
        "    <line x1='154' y1='102' x2='196' y2='144'/>\n" \
        "    <line x1='164' y1='90' x2='228' y2='98'/>\n" \
        "    <line x1='150' y1='108' x2='176' y2='158'/>\n" \
        "    <line x1='162' y1='84' x2='214' y2='74'/>\n" \
        "  </g>\n" \
        "  <g fill='#fff3b0' stroke='#0b0f18' stroke-width='1.5'>\n" \
        "    <circle cx='218' cy='128' r='4'/><circle cx='204' cy='152' r='3.5'/><circle cx='236' cy='102' r='3.5'/>\n" \
        "    <circle cx='182' cy='166' r='3'/><circle cx='226' cy='72' r='3'/><circle cx='192' cy='112' r='2.5'/>\n" \
        "  </g>"
    emit_svg("abrasive", d, b)
}

# 2. accelerant (触媒 - power): 炼金曲颈甑滴下亮绿催化剂入烧杯，激起螺旋连锁闪电反应
function art_accelerant(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#0a1b24'/><stop offset='60%' stop-color='#102a2e'/><stop offset='100%' stop-color='#091318'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='62%' cy='64%' r='48%'>" \
        "<stop offset='0%' stop-color='#52ff9a' stop-opacity='0.6'/><stop offset='55%' stop-color='#00c896' stop-opacity='0.22'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='liq' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#b8ff6b'/><stop offset='55%' stop-color='#26e07f'/><stop offset='100%' stop-color='#0b7a53'/></linearGradient>\n" \
        "    <linearGradient id='cat' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#ffe66d'/><stop offset='100%' stop-color='#ff7b00'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <line x1='34' y1='20' x2='34' y2='176' stroke='#3d5361' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <line x1='34' y1='20' x2='34' y2='176' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <rect x='18' y='168' width='220' height='14' rx='4' fill='#24333d' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <line x1='34' y1='64' x2='78' y2='64' stroke='#607a8a' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <path d='M48 64 C48 34 94 26 112 46 L160 66 L154 78 L108 66 C94 94 48 92 48 64 Z' fill='#1c3c47' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M55 66 C60 82 90 84 102 68 L62 56 Z' fill='url(#cat)' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <path d='M62 44 Q78 36 94 44' fill='none' stroke='#d9f7ff' stroke-width='2.5' stroke-linecap='round'/>\n" \
        "  <path d='M160 76 C166 86 168 95 160 98 C152 95 154 86 160 76 Z' fill='#ffbe0b' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M124 98 L196 98 L208 168 L112 168 Z' fill='#163842' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M120 128 Q140 120 160 128 Q180 136 200 126 L205 165 L115 165 Z' fill='url(#liq)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <line x1='128' y1='106' x2='122' y2='158' stroke='#c8f7ff' stroke-width='3' stroke-linecap='round' opacity='0.65'/>\n" \
        "  <polyline points='160,126 146,108 166,94 148,74 172,56 156,34 182,18' fill='none' stroke='#d4ff6b' stroke-width='5' stroke-linejoin='round' stroke-linecap='round'/>\n" \
        "  <polyline points='160,126 146,108 166,94 148,74 172,56 156,34 182,18' fill='none' stroke='#ffffff' stroke-width='2' stroke-linejoin='round' stroke-linecap='round'/>\n" \
        "  <path d='M132 118 Q186 106 184 82 Q180 62 134 56 Q198 44 214 26' fill='none' stroke='#52ff9a' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <g fill='#d4ff6b' stroke='#0b0f18' stroke-width='2'>\n" \
        "    <circle cx='144' cy='148' r='6'/><circle cx='174' cy='142' r='5'/><circle cx='160' cy='154' r='4'/>\n" \
        "    <circle cx='206' cy='70' r='5'/><circle cx='192' cy='46' r='4'/><circle cx='126' cy='76' r='4'/>\n" \
        "  </g>"
    emit_svg("accelerant", d, b)
}

# 3. accuracy (精准 - power): 透视红白箭靶被碧玉飞刀正中靶心，刀柄震颤并带光学准星
function art_accuracy(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#0d1f1c'/><stop offset='55%' stop-color='#15332d'/><stop offset='100%' stop-color='#0a1314'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='44%' cy='52%' r='46%'>" \
        "<stop offset='0%' stop-color='#4fffb0' stop-opacity='0.5'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='shiv' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#eafff8'/><stop offset='50%' stop-color='#48f5a8'/><stop offset='100%' stop-color='#0f7a5a'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <ellipse cx='106' cy='102' rx='62' ry='76' fill='#3e2d24' stroke='#0b0f18' stroke-width='4'/>\n" \
        "  <ellipse cx='114' cy='102' rx='56' ry='70' fill='#f1ece1' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "  <ellipse cx='114' cy='102' rx='42' ry='54' fill='#d63447' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <ellipse cx='114' cy='102' rx='28' ry='36' fill='#f1ece1' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <ellipse cx='114' cy='102' rx='14' ry='18' fill='#ffbe0b' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <g stroke='#72ffb9' stroke-width='2' opacity='0.8'>\n" \
        "    <circle cx='114' cy='102' r='44' fill='none' stroke-dasharray='10 8'/>\n" \
        "    <line x1='114' y1='26' x2='114' y2='66'/><line x1='114' y1='138' x2='114' y2='178'/>\n" \
        "    <line x1='38' y1='102' x2='78' y2='102'/><line x1='150' y1='102' x2='190' y2='102'/>\n" \
        "  </g>\n" \
        "  <path d='M114 102 L248 42' fill='none' stroke='#a8ffd4' stroke-width='4' opacity='0.35'/>\n" \
        "  <polygon points='114,102 184,62 192,76' fill='url(#shiv)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M180 56 L198 82 L190 87 L172 61 Z' fill='#ffd166' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M190 66 L224 47 L232 61 L198 80 Z' fill='#263842' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <circle cx='228' cy='54' r='6' fill='#ffd166' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M218 34 Q238 40 242 58' fill='none' stroke='#9cffd0' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <path d='M214 82 Q236 80 244 64' fill='none' stroke='#9cffd0' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <polygon points='114,88 119,98 130,102 119,106 114,116 109,106 98,102 109,98' fill='#ffffff' stroke='#0b0f18' stroke-width='2'/>"
    emit_svg("accuracy", d, b)
}

# 4. acrobatics (杂技 - skill): 高空悬绳上单手倒立的灵巧盗贼抛接三枚旋转发光飞刃与彩绸
function art_acrobatics(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#12162b'/><stop offset='55%' stop-color='#1e2947'/><stop offset='100%' stop-color='#0d101c'/></linearGradient>\n" \
        "    <radialGradient id='moon' cx='26%' cy='24%' r='35%'>" \
        "<stop offset='0%' stop-color='#b8f3ff' stop-opacity='0.5'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='silk' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#3cf2b8'/><stop offset='100%' stop-color='#0ea5e9'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#moon)'/>\n" \
        "  <circle cx='60' cy='46' r='28' fill='#d6f7ff' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <circle cx='68' cy='40' r='22' fill='#172038'/>\n" \
        "  <line x1='0' y1='154' x2='256' y2='138' stroke='#ffd166' stroke-width='4'/>\n" \
        "  <line x1='0' y1='154' x2='256' y2='138' stroke='#0b0f18' stroke-width='1.5'/>\n" \
        "  <path d='M52 106 Q128 8 208 98' fill='none' stroke='#6ef7d2' stroke-width='3' stroke-dasharray='8 6' stroke-linecap='round'/>\n" \
        "  <path d='M122 102 C82 96 58 124 22 114 C48 134 84 122 122 114 Z' fill='url(#silk)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <path d='M132 102 C168 88 204 114 240 94 C216 122 174 108 134 116 Z' fill='url(#silk)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <path d='M128 145 L126 112 L106 82 L118 76 L132 96 L152 68 L164 76 L142 108 L138 144 Z' fill='#1f2d3d' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M106 82 L88 52 L102 48 L118 76 Z' fill='#2f4b5e' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M152 68 L178 44 L186 56 L162 78 Z' fill='#2f4b5e' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <circle cx='116' cy='116' r='11' fill='#3cf2b8' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='62,84 82,70 74,90 54,100' fill='#e6fff7' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <polygon points='124,20 140,38 126,44 114,28' fill='#fff3b0' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <polygon points='194,74 218,86 206,96 186,84' fill='#e6fff7' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <g fill='#ffffff'>\n" \
        "    <circle cx='128' cy='145' r='4'/><circle cx='90' cy='38' r='2.5'/><circle cx='178' cy='28' r='2.5'/><circle cx='216' cy='52' r='2'/>\n" \
        "  </g>"
    emit_svg("acrobatics", d, b)
}

# 5. adrenaline (肾上腺素 - skill): 斜插荧光翠绿金属玻璃注射针管 + 激增心电峰值折线脉冲 + 绿色电弧
function art_adrenaline(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#071b16'/><stop offset='50%' stop-color='#0e3226'/><stop offset='100%' stop-color='#05100e'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='50%' cy='50%' r='52%'>" \
        "<stop offset='0%' stop-color='#47ff9c' stop-opacity='0.65'/><stop offset='55%' stop-color='#00d97e' stop-opacity='0.22'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='fluid' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#d9ff66'/><stop offset='50%' stop-color='#2eff8b'/><stop offset='100%' stop-color='#00a86b'/></linearGradient>\n" \
        "    <linearGradient id='metal' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#e6f2f5'/><stop offset='50%' stop-color='#89a3b2'/><stop offset='100%' stop-color='#3d4f5e'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <polyline points='0,118 42,118 54,96 66,136 80,50 96,154 112,86 124,118 162,118 176,66 190,144 204,98 216,118 256,118' fill='none' stroke='#26ff93' stroke-width='6' stroke-linejoin='round' opacity='0.45'/>\n" \
        "  <polyline points='0,118 42,118 54,96 66,136 80,50 96,154 112,86 124,118 162,118 176,66 190,144 204,98 216,118 256,118' fill='none' stroke='#d9ff80' stroke-width='2.5' stroke-linejoin='round'/>\n" \
        "  <g transform='rotate(-38 128 96)'>\n" \
        "    <polygon points='28,96 76,91 76,101' fill='url(#metal)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "    <rect x='74' y='84' width='14' height='24' rx='3' fill='url(#metal)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <rect x='88' y='74' width='98' height='44' rx='6' fill='#153932' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "    <rect x='91' y='77' width='66' height='38' rx='3' fill='url(#fluid)' stroke='#0b0f18' stroke-width='2'/>\n" \
        "    <rect x='154' y='77' width='10' height='38' fill='#283742' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='186' y='66' width='10' height='60' rx='3' fill='url(#metal)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <rect x='164' y='90' width='50' height='12' fill='url(#metal)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <rect x='214' y='76' width='12' height='40' rx='4' fill='#d9ff66' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <line x1='96' y1='82' x2='178' y2='82' stroke='#ffffff' stroke-width='3' stroke-linecap='round' opacity='0.75'/>\n" \
        "    <g stroke='#0b0f18' stroke-width='2.5' stroke-linecap='round'>\n" \
        "      <line x1='106' y1='76' x2='106' y2='88'/><line x1='122' y1='76' x2='122' y2='92'/>\n" \
        "      <line x1='138' y1='76' x2='138' y2='88'/><line x1='154' y1='76' x2='154' y2='92'/>\n" \
        "    </g>\n" \
        "  </g>\n" \
        "  <path d='M52 146 C44 158 46 168 54 170 C62 168 62 158 52 146 Z' fill='#b8ff4d' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <polyline points='58,44 82,56 72,72 104,78' fill='none' stroke='#b8ff6b' stroke-width='3' stroke-linejoin='round' stroke-linecap='round'/>\n" \
        "  <polyline points='146,142 174,132 168,116 198,108' fill='none' stroke='#b8ff6b' stroke-width='3' stroke-linejoin='round' stroke-linecap='round'/>\n" \
        "  <circle cx='66' cy='140' r='4' fill='#ffffff'/><circle cx='188' cy='42' r='4' fill='#d9ff66' stroke='#0b0f18' stroke-width='1.5'/>"
    emit_svg("adrenaline", d, b)
}

# 6. afterimage (余像 - power): 三道错位冲刺的虚化刺客残影剪影 + 疾风速度线与护盾灵光
function art_afterimage(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#0a1324'/><stop offset='60%' stop-color='#102a38'/><stop offset='100%' stop-color='#0a1e24'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='72%' cy='50%' r='48%'>" \
        "<stop offset='0%' stop-color='#48f5c4' stop-opacity='0.5'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='front' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#7dffcf'/><stop offset='60%' stop-color='#1ec997'/><stop offset='100%' stop-color='#0d5952'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <g stroke='#38bdf8' stroke-width='2.5' stroke-linecap='round' opacity='0.45'>\n" \
        "    <line x1='8' y1='42' x2='92' y2='42'/><line x1='16' y1='84' x2='110' y2='84'/>\n" \
        "    <line x1='4' y1='132' x2='86' y2='132'/><line x1='28' y1='164' x2='132' y2='164'/>\n" \
        "  </g>\n" \
        "  <path d='M58 50 C70 36 90 42 86 60 L102 82 L88 118 L100 162 L66 156 L54 126 L26 112 L52 90 Z' fill='#38bdf8' fill-opacity='0.28' stroke='#38bdf8' stroke-width='2.5' stroke-linejoin='round'/>\n" \
        "  <path d='M104 44 C118 30 140 36 136 56 L154 80 L138 120 L152 166 L116 158 L102 126 L72 110 L100 86 Z' fill='#2dd4bf' fill-opacity='0.52' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <path d='M154 38 C170 22 194 30 190 52 L212 78 L192 124 L208 172 L168 162 L152 126 L120 108 L150 82 Z' fill='url(#front)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M174 48 L190 44 L184 54 Z' fill='#fff8b0' stroke='#0b0f18' stroke-width='1.5'/>\n" \
        "  <path d='M156 80 L198 76 L232 94 L188 104 Z' fill='#d4fff0' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <path d='M214 34 Q244 96 214 162' fill='none' stroke='#a8ffe4' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <path d='M226 52 Q248 96 226 144' fill='none' stroke='#38bdf8' stroke-width='2.5' stroke-linecap='round' opacity='0.8'/>"
    emit_svg("afterimage", d, b)
}

# 7. aggression (好勇斗狠 - power): 狰狞赤红狂怒魔狼兽首面具向前咆哮撕咬，双角燃火，锯齿音波
function art_aggression(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#24090c'/><stop offset='55%' stop-color='#421116'/><stop offset='100%' stop-color='#140609'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='50%' cy='52%' r='48%'>" \
        "<stop offset='0%' stop-color='#ff4d29' stop-opacity='0.65'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='mask' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#ff5938'/><stop offset='55%' stop-color='#c71c2b'/><stop offset='100%' stop-color='#5e0b16'/></linearGradient>\n" \
        "    <linearGradient id='horn' x1='0' y1='1' x2='0' y2='0'>" \
        "<stop offset='0%' stop-color='#ff7b00'/><stop offset='60%' stop-color='#ffd166'/><stop offset='100%' stop-color='#ffffff'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <polygon points='128,12 146,54 198,28 176,74 238,80 186,108 228,154 166,142 152,184 128,148 104,184 90,142 28,154 70,108 18,80 80,74 58,28 110,54' fill='#ff6a00' fill-opacity='0.24'/>\n" \
        "  <path d='M78 58 C54 44 46 22 64 10 C68 28 82 38 98 46 Z' fill='url(#horn)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M178 58 C202 44 210 22 192 10 C188 28 174 38 158 46 Z' fill='url(#horn)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M62 66 L94 42 L128 52 L162 42 L194 66 L186 118 L162 156 L128 168 L94 156 L70 118 Z' fill='url(#mask)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <polygon points='80,82 114,94 106,104 82,96' fill='#fff6b0' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <polygon points='176,82 142,94 150,104 174,96' fill='#fff6b0' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M86 122 L128 112 L170 122 L156 154 L128 162 L100 154 Z' fill='#1c070b' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='94,122 104,142 112,120' fill='#ffffff' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <polygon points='162,122 152,142 144,120' fill='#ffffff' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <polygon points='116,120 122,134 128,118 134,134 140,120' fill='#ffe8d6' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <polygon points='108,154 116,138 124,156 132,138 140,156 148,154' fill='#ffffff' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <path d='M128 52 L128 96' fill='none' stroke='#3d0910' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <polyline points='26,96 42,88 36,104 54,96' fill='none' stroke='#ffd166' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'/>\n" \
        "  <polyline points='230,96 214,88 220,104 202,96' fill='none' stroke='#ffd166' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'/>"
    emit_svg("aggression", d, b)
}

# 8. anger (愤怒 - attack): 青筋暴起、燃着赤橙烈焰的铁甲重拳迎面轰碎前方石板，怒火裂纹四射
function art_anger(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#260a09'/><stop offset='55%' stop-color='#4a1410'/><stop offset='100%' stop-color='#170709'/></linearGradient>\n" \
        "    <radialGradient id='boom' cx='54%' cy='54%' r='52%'>" \
        "<stop offset='0%' stop-color='#fff1a8' stop-opacity='0.8'/><stop offset='40%' stop-color='#ff5a1f' stop-opacity='0.5'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='fist' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#ff8a3d'/><stop offset='45%' stop-color='#d62828'/><stop offset='100%' stop-color='#661015'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#boom)'/>\n" \
        "  <g stroke='#ff9e00' stroke-width='3.5' stroke-linecap='round'>\n" \
        "    <line x1='132' y1='100' x2='18' y2='24'/><line x1='132' y1='100' x2='10' y2='106'/>\n" \
        "    <line x1='132' y1='100' x2='38' y2='176'/><line x1='132' y1='100' x2='242' y2='30'/>\n" \
        "    <line x1='132' y1='100' x2='246' y2='116'/><line x1='132' y1='100' x2='218' y2='178'/>\n" \
        "  </g>\n" \
        "  <path d='M62 114 C46 76 74 36 112 22 C108 46 130 34 148 16 C154 44 186 38 196 64 C216 74 218 110 198 130 Z' fill='#ff6d00' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M78 106 C74 72 96 48 124 38 C126 58 148 48 162 40 C166 64 188 68 186 108 Z' fill='#ffd166' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M48 176 L72 132 L116 142 L94 184 Z' fill='#3e4857' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M86 84 L112 66 L142 64 L168 74 L182 96 L172 134 L132 148 L90 136 L78 108 Z' fill='url(#fist)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <rect x='94' y='74' width='20' height='30' rx='5' fill='#ff9f43' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <rect x='116' y='70' width='22' height='32' rx='5' fill='#ff9f43' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <rect x='140' y='74' width='20' height='30' rx='5' fill='#ff9f43' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M90 112 L154 106 L158 126 L102 132 Z' fill='#e63946' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='34,58 58,48 52,70' fill='#6b5d66' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='208,144 234,132 224,162' fill='#6b5d66' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='194,38 214,24 218,48' fill='#6b5d66' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='132,96 140,108 154,112 140,116 132,128 124,116 110,112 124,108' fill='#ffffff' stroke='#ff5a1f' stroke-width='2'/>"
    emit_svg("anger", d, b)
}

# 9. anticipate (预判 - skill): 锐利琥珀金瞳孔特写，倒映逼近利刃幻影，环绕几何虚线预演弧与星光
function art_anticipate(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#0c1426'/><stop offset='55%' stop-color='#162642'/><stop offset='100%' stop-color='#090f1a'/></linearGradient>\n" \
        "    <radialGradient id='iris' cx='50%' cy='50%' r='50%'>" \
        "<stop offset='0%' stop-color='#fff6b0'/><stop offset='45%' stop-color='#ffb703'/><stop offset='85%' stop-color='#c95f00'/><stop offset='100%' stop-color='#4a1c00'/></radialGradient>\n" \
        "    <radialGradient id='glow' cx='50%' cy='50%' r='52%'>" \
        "<stop offset='0%' stop-color='#4cc9f0' stop-opacity='0.35'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <circle cx='128' cy='96' r='78' fill='none' stroke='#4cc9f0' stroke-width='2' stroke-dasharray='10 8' opacity='0.65'/>\n" \
        "  <circle cx='128' cy='96' r='62' fill='none' stroke='#ffd166' stroke-width='1.5' stroke-dasharray='5 7' opacity='0.6'/>\n" \
        "  <path d='M22 146 Q128 18 234 56' fill='none' stroke='#72efdd' stroke-width='3' stroke-dasharray='9 6' stroke-linecap='round'/>\n" \
        "  <path d='M24 96 Q128 24 232 96 Q128 168 24 96 Z' fill='#edf6ff' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <circle cx='128' cy='96' r='40' fill='url(#iris)' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "  <ellipse cx='128' cy='96' rx='10' ry='28' fill='#0b0f18'/>\n" \
        "  <polygon points='110,114 146,72 152,78 118,120' fill='#72efdd' stroke='#0b0f18' stroke-width='2' opacity='0.9'/>\n" \
        "  <circle cx='112' cy='80' r='7' fill='#ffffff'/>\n" \
        "  <circle cx='144' cy='112' r='3.5' fill='#fff3b0'/>\n" \
        "  <path d='M18 92 Q128 12 238 92' fill='none' stroke='#3a506b' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <polygon points='226,40 230,50 240,54 230,58 226,68 222,58 212,54 222,50' fill='#72efdd' stroke='#0b0f18' stroke-width='1.5'/>\n" \
        "  <polygon points='38,34 41,42 49,45 41,48 38,56 35,48 27,45 35,42' fill='#ffd166' stroke='#0b0f18' stroke-width='1.5'/>"
    emit_svg("anticipate", d, b)
}

# 10. armaments (武装 - skill): 厚重铁砧 + 赤热发光锻造长剑 + 挥落重铁锤与漫天金色火花
function art_armaments(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#1e1116'/><stop offset='55%' stop-color='#381a18'/><stop offset='100%' stop-color='#120b0e'/></linearGradient>\n" \
        "    <radialGradient id='forge' cx='50%' cy='58%' r='52%'>" \
        "<stop offset='0%' stop-color='#ffae00' stop-opacity='0.7'/><stop offset='55%' stop-color='#e63946' stop-opacity='0.25'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='anvil' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#697787'/><stop offset='45%' stop-color='#3c4654'/><stop offset='100%' stop-color='#202630'/></linearGradient>\n" \
        "    <linearGradient id='hot' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#ffffff'/><stop offset='40%' stop-color='#ffd166'/><stop offset='80%' stop-color='#ff5a1f'/><stop offset='100%' stop-color='#9e1b1b'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#forge)'/>\n" \
        "  <path d='M36 122 L214 122 L202 142 L176 144 L188 176 L68 176 L80 144 L56 140 Z' fill='url(#anvil)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M52 128 L200 128' fill='none' stroke='#99aab8' stroke-width='3' stroke-linecap='round' opacity='0.65'/>\n" \
        "  <path d='M26 112 L182 108 L194 116 L182 124 L26 120 Z' fill='url(#hot)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <rect x='190' y='98' width='12' height='36' rx='3' fill='#d69e2e' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <rect x='202' y='110' width='34' height='12' rx='3' fill='#5c3a28' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <g transform='rotate(-28 144 66)'>\n" \
        "    <rect x='134' y='12' width='16' height='68' rx='4' fill='#7c4a2d' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <rect x='104' y='66' width='76' height='34' rx='5' fill='#566475' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "    <line x1='110' y1='74' x2='174' y2='74' stroke='#b6c6d6' stroke-width='3' stroke-linecap='round'/>\n" \
        "  </g>\n" \
        "  <polygon points='118,108 134,88 130,106 154,96 138,112 162,118 134,120 124,136 118,118 96,112' fill='#fff8b0' stroke='#ff6a00' stroke-width='2' stroke-linejoin='round'/>\n" \
        "  <g stroke='#ffd166' stroke-width='3' stroke-linecap='round'>\n" \
        "    <line x1='102' y1='96' x2='54' y2='60'/><line x1='116' y1='86' x2='90' y2='34'/>\n" \
        "    <line x1='144' y1='96' x2='196' y2='58'/><line x1='84' y1='104' x2='38' y2='86'/>\n" \
        "  </g>\n" \
        "  <g fill='#fff3b0' stroke='#0b0f18' stroke-width='1.5'>\n" \
        "    <circle cx='46' cy='52' r='4'/><circle cx='84' cy='26' r='3.5'/><circle cx='206' cy='50' r='4'/>\n" \
        "    <circle cx='30' cy='82' r='3'/><circle cx='66' cy='38' r='3'/><circle cx='226' cy='76' r='3.5'/>\n" \
        "  </g>"
    emit_svg("armaments", d, b)
}

# 11. ashen_strike (灰烬打击 - attack): 横斜劈开的巨大炭黑灼红剑气斩痕，漫天翻卷纸灰与焦烬
function art_ashen_strike(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#1a171c'/><stop offset='50%' stop-color='#2b2025'/><stop offset='100%' stop-color='#120e12'/></linearGradient>\n" \
        "    <linearGradient id='slash' x1='0' y1='1' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#ff4d1a'/><stop offset='45%' stop-color='#ffb703'/><stop offset='75%' stop-color='#fff6d6'/><stop offset='100%' stop-color='#ff4d1a'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='50%' cy='50%' r='52%'>" \
        "<stop offset='0%' stop-color='#ff5a1f' stop-opacity='0.45'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <path d='M16 172 C74 114 146 58 242 18 C178 78 112 134 36 184 Z' fill='#3b353d' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M26 168 C82 114 152 62 234 26 C172 78 106 130 42 174 Z' fill='url(#slash)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <path d='M52 152 C100 108 156 68 214 38' fill='none' stroke='#ffffff' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <g fill='#d6d0cc' stroke='#0b0f18' stroke-width='2.5' stroke-linejoin='round'>\n" \
        "    <polygon points='40,42 66,34 58,58 34,54'/>\n" \
        "    <polygon points='84,74 104,64 100,82 80,86'/>\n" \
        "    <polygon points='176,118 206,108 198,134 170,130'/>\n" \
        "    <polygon points='124,142 146,136 142,156 118,154'/>\n" \
        "    <polygon points='202,68 224,62 218,82 198,78'/>\n" \
        "  </g>\n" \
        "  <g fill='#4e4852' stroke='#0b0f18' stroke-width='2'>\n" \
        "    <polygon points='58,104 72,96 70,112'/><polygon points='150,42 168,36 162,54'/>\n" \
        "    <polygon points='154,158 172,152 166,170'/><polygon points='24,126 40,120 36,136'/>\n" \
        "  </g>\n" \
        "  <g fill='#ff8c24' stroke='#0b0f18' stroke-width='1.5'>\n" \
        "    <circle cx='66' cy='68' r='4'/><circle cx='120' cy='50' r='3.5'/><circle cx='178' cy='96' r='4.5'/>\n" \
        "    <circle cx='110' cy='130' r='3.5'/><circle cx='216' cy='102' r='3'/><circle cx='88' cy='158' r='3.5'/>\n" \
        "  </g>"
    emit_svg("ashen_strike", d, b)
}

# 12. assassinate (刺杀 - attack): 血红满月与狙杀十字准星下的弯月暗杀长刃与滴血寒芒
function art_assassinate(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#15070e'/><stop offset='55%' stop-color='#2b0b18'/><stop offset='100%' stop-color='#0b060d'/></linearGradient>\n" \
        "    <radialGradient id='bmoon' cx='46%' cy='44%' r='52%'>" \
        "<stop offset='0%' stop-color='#ff4d6d'/><stop offset='65%' stop-color='#b51737'/><stop offset='100%' stop-color='#590d22'/></radialGradient>\n" \
        "    <linearGradient id='steel' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#ffffff'/><stop offset='50%' stop-color='#b8d0e0'/><stop offset='100%' stop-color='#3d5266'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <circle cx='128' cy='96' r='66' fill='url(#bmoon)' stroke='#0b0f18' stroke-width='4'/>\n" \
        "  <circle cx='128' cy='96' r='54' fill='none' stroke='#ff8fa3' stroke-width='2' stroke-dasharray='12 8' opacity='0.8'/>\n" \
        "  <circle cx='128' cy='96' r='26' fill='none' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <g stroke='#0b0f18' stroke-width='3' stroke-linecap='round'>\n" \
        "    <line x1='128' y1='14' x2='128' y2='62'/><line x1='128' y1='130' x2='128' y2='178'/>\n" \
        "    <line x1='46' y1='96' x2='94' y2='96'/><line x1='162' y1='96' x2='210' y2='96'/>\n" \
        "  </g>\n" \
        "  <g stroke='#ffd6e0' stroke-width='1.5'>\n" \
        "    <line x1='128' y1='18' x2='128' y2='58'/><line x1='128' y1='134' x2='128' y2='174'/>\n" \
        "    <line x1='50' y1='96' x2='90' y2='96'/><line x1='166' y1='96' x2='206' y2='96'/>\n" \
        "  </g>\n" \
        "  <path d='M30 158 C78 134 152 88 214 26 C188 94 126 150 56 172 Z' fill='url(#steel)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M52 156 C104 126 164 82 204 38' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <path d='M24 148 L64 176 L54 184 L18 158 Z' fill='#1e2430' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <circle cx='30' cy='168' r='8' fill='#ff4d6d' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M214 26 C222 40 222 52 214 54 C206 52 206 40 214 26 Z' fill='#ff1e42' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <polygon points='128,84 132,93 142,96 132,99 128,108 124,99 114,96 124,93' fill='#ffffff' stroke='#0b0f18' stroke-width='2'/>"
    emit_svg("assassinate", d, b)
}

# 13. backflip (后空翻 - skill): 月色下凌空360度翻腾的灵动弧形披风剪影轨迹
function art_backflip(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#0b1326'/><stop offset='55%' stop-color='#152b44'/><stop offset='100%' stop-color='#0a121f'/></linearGradient>\n" \
        "    <linearGradient id='arc' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#72ffcf'/><stop offset='55%' stop-color='#22d3ee'/><stop offset='100%' stop-color='#0b4f6c'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='52%' cy='46%' r='48%'>" \
        "<stop offset='0%' stop-color='#38f9d7' stop-opacity='0.38'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <circle cx='206' cy='42' r='26' fill='#e0fbfc' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M168 176 L192 146 L216 176 M10 176 L34 150 L54 176 M68 176 L88 156 L108 176' fill='#182232' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <path d='M52 144 C26 92 62 28 128 24 C194 20 226 84 188 136 C164 166 110 166 86 138 C118 150 156 144 170 116 C188 80 162 46 126 48 C82 50 60 94 74 134 Z' fill='url(#arc)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M56 112 C56 54 112 24 166 44' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round' opacity='0.8'/>\n" \
        "  <path d='M94 58 C108 42 134 40 150 54 L164 80 L144 92 L126 74 L102 90 L86 78 Z' fill='#142430' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <circle cx='152' cy='96' r='11' fill='#284452' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M102 68 L84 36 L98 30 L114 58 Z' fill='#1f3b4a' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M144 62 L176 48 L182 60 L152 76 Z' fill='#1f3b4a' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M162 110 L182 126 L168 134 L152 116 Z' fill='#72ffcf' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <g fill='#a8ffe8'>\n" \
        "    <circle cx='46' cy='62' r='3.5'/><circle cx='78' cy='158' r='3'/><circle cx='216' cy='102' r='3.5'/><circle cx='126' cy='16' r='3'/>\n" \
        "  </g>"
    emit_svg("backflip", d, b)
}

# 14. backstab (背刺 - attack): 从暗影背后突袭直刺心脏的寒光淬毒匕首
function art_backstab(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#120b1f'/><stop offset='55%' stop-color='#1e1433'/><stop offset='100%' stop-color='#090710'/></linearGradient>\n" \
        "    <radialGradient id='hit' cx='44%' cy='52%' r='40%'>" \
        "<stop offset='0%' stop-color='#ff2a55' stop-opacity='0.75'/><stop offset='55%' stop-color='#47ff9c' stop-opacity='0.28'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='venom' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#d8ff70'/><stop offset='45%' stop-color='#2ef593'/><stop offset='100%' stop-color='#1a6b5c'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#hit)'/>\n" \
        "  <path d='M26 192 L34 114 C38 78 62 66 86 68 C110 70 124 88 128 124 L132 192 Z' fill='#28213d' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <circle cx='80' cy='40' r='22' fill='#28213d' stroke='#0b0f18' stroke-width='4'/>\n" \
        "  <path d='M104 94 C118 96 124 112 126 138' fill='none' stroke='#4a3e6b' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <polygon points='108,104 128,84 124,102 146,102 126,114 134,132 114,118 96,130 104,110 86,102' fill='#ff335c' stroke='#0b0f18' stroke-width='2.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='108,106 184,70 190,88 112,112' fill='url(#venom)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <line x1='116' y1='106' x2='180' y2='77' stroke='#ffffff' stroke-width='2.5' stroke-linecap='round'/>\n" \
        "  <polygon points='178,60 196,98 186,102 168,64' fill='#ffd166' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M188 72 L248 44 L254 64 L196 90 Z' fill='#141824' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M196 64 C208 54 226 56 234 74 C224 88 206 90 196 78 Z' fill='#232a3d' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M140 120 C146 132 146 142 140 144 C134 142 134 132 140 120 Z' fill='#52ff9a' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <path d='M84 122 C74 136 74 148 84 150 C94 148 94 136 84 122 Z' fill='#ff335c' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <polygon points='108,98 112,106 122,108 112,110 108,118 104,110 94,108 104,106' fill='#ffffff'/>"
    emit_svg("backstab", d, b)
}

# 15. barricade (壁垒 - power): 厚重铁铆石砌尖塔城垛要塞墙 + 蓝白符文防线
function art_barricade(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#0e1a2e'/><stop offset='55%' stop-color='#19324f'/><stop offset='100%' stop-color='#0b1220'/></linearGradient>\n" \
        "    <linearGradient id='stone' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#8c9eb0'/><stop offset='55%' stop-color='#546578'/><stop offset='100%' stop-color='#2c3745'/></linearGradient>\n" \
        "    <linearGradient id='iron' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#465362'/><stop offset='50%' stop-color='#7a8fa3'/><stop offset='100%' stop-color='#303a47'/></linearGradient>\n" \
        "    <radialGradient id='aura' cx='50%' cy='28%' r='58%'>" \
        "<stop offset='0%' stop-color='#4cc9f0' stop-opacity='0.5'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#aura)'/>\n" \
        "  <path d='M16 44 Q128 6 240 44' fill='none' stroke='#6ee7ff' stroke-width='4' stroke-linecap='round' opacity='0.85'/>\n" \
        "  <path d='M28 54 Q128 22 228 54' fill='none' stroke='#38bdf8' stroke-width='2' stroke-dasharray='8 6' opacity='0.75'/>\n" \
        "  <path d='M20 56 L56 56 L56 76 L84 76 L84 56 L120 56 L120 76 L136 76 L136 56 L172 56 L172 76 L200 76 L200 56 L236 56 L236 184 L20 184 Z' fill='url(#stone)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <g stroke='#0b0f18' stroke-width='2.5'>\n" \
        "    <line x1='20' y1='106' x2='236' y2='106'/><line x1='20' y1='138' x2='236' y2='138'/><line x1='20' y1='168' x2='236' y2='168'/>\n" \
        "    <line x1='74' y1='76' x2='74' y2='106'/><line x1='128' y1='76' x2='128' y2='106'/><line x1='182' y1='76' x2='182' y2='106'/>\n" \
        "    <line x1='52' y1='106' x2='52' y2='138'/><line x1='104' y1='106' x2='104' y2='138'/><line x1='156' y1='106' x2='156' y2='138'/><line x1='204' y1='106' x2='204' y2='138'/>\n" \
        "    <line x1='80' y1='138' x2='80' y2='168'/><line x1='176' y1='138' x2='176' y2='168'/>\n" \
        "  </g>\n" \
        "  <rect x='14' y='92' width='228' height='18' rx='3' fill='url(#iron)' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "  <rect x='14' y='148' width='228' height='18' rx='3' fill='url(#iron)' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "  <g fill='#d6e8f8' stroke='#0b0f18' stroke-width='2'>\n" \
        "    <circle cx='34' cy='101' r='4'/><circle cx='78' cy='101' r='4'/><circle cx='128' cy='101' r='4'/><circle cx='178' cy='101' r='4'/><circle cx='222' cy='101' r='4'/>\n" \
        "    <circle cx='34' cy='157' r='4'/><circle cx='78' cy='157' r='4'/><circle cx='128' cy='157' r='4'/><circle cx='178' cy='157' r='4'/><circle cx='222' cy='157' r='4'/>\n" \
        "  </g>\n" \
        "  <path d='M104 114 L128 106 L152 114 L148 144 L128 156 L108 144 Z' fill='#38bdf8' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='128,116 136,130 128,144 120,130' fill='#e0faff' stroke='#0b0f18' stroke-width='2'/>"
    emit_svg("barricade", d, b)
}

# 16. battle_trance (战斗专注 - skill): 盘膝闭目凝神战士轮廓，眉心绽放金青光轮，环绕漂浮三张发光卡牌
function art_battle_trance(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#191124'/><stop offset='55%' stop-color='#2a1d3d'/><stop offset='100%' stop-color='#0f0a17'/></linearGradient>\n" \
        "    <radialGradient id='halo' cx='50%' cy='46%' r='48%'>" \
        "<stop offset='0%' stop-color='#ffd166' stop-opacity='0.7'/><stop offset='50%' stop-color='#ff6b35' stop-opacity='0.28'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='card' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#fff6cc'/><stop offset='100%' stop-color='#ffb703'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#halo)'/>\n" \
        "  <circle cx='128' cy='86' r='64' fill='none' stroke='#ffd166' stroke-width='2.5' stroke-dasharray='12 7' opacity='0.75'/>\n" \
        "  <circle cx='128' cy='86' r='44' fill='none' stroke='#ff9f1c' stroke-width='2' opacity='0.75'/>\n" \
        "  <path d='M58 178 C64 146 90 132 128 132 C166 132 192 146 198 178 Z' fill='#322547' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M92 144 C94 114 108 104 128 104 C148 104 162 114 164 144 Z' fill='#463461' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "  <circle cx='128' cy='82' r='26' fill='#533e70' stroke='#0b0f18' stroke-width='4'/>\n" \
        "  <path d='M110 86 Q118 91 124 86' fill='none' stroke='#0b0f18' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <path d='M132 86 Q138 91 146 86' fill='none' stroke='#0b0f18' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <polygon points='128,60 133,71 144,74 133,77 128,88 123,77 112,74 123,71' fill='#fff8c4' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <g transform='rotate(-22 46 84)'>\n" \
        "    <rect x='30' y='62' width='32' height='44' rx='5' fill='url(#card)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <polygon points='46,74 54,84 46,94 38,84' fill='#e63946' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g transform='rotate(22 210 84)'>\n" \
        "    <rect x='194' y='62' width='32' height='44' rx='5' fill='url(#card)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <polygon points='210,74 218,84 210,94 202,84' fill='#e63946' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <rect x='112' y='12' width='32' height='40' rx='5' fill='url(#card)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='128,22 135,32 128,42 121,32' fill='#e63946' stroke='#0b0f18' stroke-width='2'/>"
    emit_svg("battle_trance", d, b)
}

# 17. blade_dance (刀刃之舞 - skill): 五柄银白翠刃小刀首尾相连形成高速旋转圆形刀阵漩涡
function art_blade_dance(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#091c1e'/><stop offset='55%' stop-color='#103336'/><stop offset='100%' stop-color='#071214'/></linearGradient>\n" \
        "    <radialGradient id='vort' cx='50%' cy='50%' r='50%'>" \
        "<stop offset='0%' stop-color='#5effc2' stop-opacity='0.52'/><stop offset='65%' stop-color='#0ea5e9' stop-opacity='0.18'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='knf' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#ffffff'/><stop offset='55%' stop-color='#72ffcf'/><stop offset='100%' stop-color='#12826c'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#vort)'/>\n" \
        "  <circle cx='128' cy='96' r='64' fill='none' stroke='#5effc2' stroke-width='4' stroke-dasharray='42 20' stroke-linecap='round'/>\n" \
        "  <circle cx='128' cy='96' r='44' fill='none' stroke='#a8ffe8' stroke-width='2.5' stroke-dasharray='26 16' stroke-linecap='round'/>\n" \
        "  <circle cx='128' cy='96' r='18' fill='#15484a' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <circle cx='128' cy='96' r='7' fill='#ffffff'/>\n" \
        "  <g transform='rotate(0 128 96)'>\n" \
        "    <polygon points='128,16 140,42 128,50 116,42' fill='url(#knf)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "    <rect x='124' y='48' width='8' height='14' rx='2' fill='#ffd166' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  </g>\n" \
        "  <g transform='rotate(72 128 96)'>\n" \
        "    <polygon points='128,16 140,42 128,50 116,42' fill='url(#knf)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "    <rect x='124' y='48' width='8' height='14' rx='2' fill='#ffd166' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  </g>\n" \
        "  <g transform='rotate(144 128 96)'>\n" \
        "    <polygon points='128,16 140,42 128,50 116,42' fill='url(#knf)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "    <rect x='124' y='48' width='8' height='14' rx='2' fill='#ffd166' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  </g>\n" \
        "  <g transform='rotate(216 128 96)'>\n" \
        "    <polygon points='128,16 140,42 128,50 116,42' fill='url(#knf)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "    <rect x='124' y='48' width='8' height='14' rx='2' fill='#ffd166' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  </g>\n" \
        "  <g transform='rotate(288 128 96)'>\n" \
        "    <polygon points='128,16 140,42 128,50 116,42' fill='url(#knf)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "    <rect x='124' y='48' width='8' height='14' rx='2' fill='#ffd166' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  </g>\n" \
        "  <path d='M52 54 Q34 96 54 142' fill='none' stroke='#a8ffe8' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <path d='M204 54 Q222 96 202 142' fill='none' stroke='#a8ffe8' stroke-width='3.5' stroke-linecap='round'/>"
    emit_svg("blade_dance", d, b)
}

# 18. blade_of_ink (墨之刃 - skill): 狼毫大笔挥过宣纸夜空，浓黑墨浪化作水墨太刀与飞白墨点
function art_blade_of_ink(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#d8e2dc'/><stop offset='55%' stop-color='#9cb0b8'/><stop offset='100%' stop-color='#4d606e'/></linearGradient>\n" \
        "    <linearGradient id='ink' x1='0' y1='1' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#0b0f18'/><stop offset='65%' stop-color='#1c2838'/><stop offset='100%' stop-color='#38bdf8'/></linearGradient>\n" \
        "    <linearGradient id='bamboo' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#e6c28b'/><stop offset='100%' stop-color='#8c6239'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <circle cx='186' cy='58' r='36' fill='#edf4f7' opacity='0.75'/>\n" \
        "  <path d='M16 150 C62 114 148 56 238 22 C196 76 134 128 60 164 C38 174 22 166 16 150 Z' fill='url(#ink)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M50 144 C104 106 168 64 222 34' fill='none' stroke='#e0faff' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <path d='M78 140 C124 110 166 80 202 52' fill='none' stroke='#ffffff' stroke-width='2' stroke-dasharray='18 10' stroke-linecap='round'/>\n" \
        "  <g transform='rotate(-40 62 146)'>\n" \
        "    <rect x='4' y='138' width='58' height='14' rx='4' fill='url(#bamboo)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <line x1='24' y1='138' x2='24' y2='152' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <line x1='44' y1='138' x2='44' y2='152' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='60' y='136' width='14' height='18' rx='2' fill='#283645' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <path d='M74 136 C92 134 104 142 112 145 C104 148 92 156 74 154 Z' fill='#0b0f18'/>\n" \
        "  </g>\n" \
        "  <g fill='#0b0f18'>\n" \
        "    <circle cx='88' cy='62' r='8'/><circle cx='72' cy='44' r='4'/><circle cx='124' cy='46' r='5'/>\n" \
        "    <circle cx='168' cy='128' r='9'/><circle cx='192' cy='144' r='5'/><circle cx='216' cy='106' r='6'/>\n" \
        "    <path d='M168 128 C176 144 176 156 168 158 C160 156 160 144 168 128 Z'/>\n" \
        "  </g>\n" \
        "  <rect x='204' y='142' width='22' height='22' rx='3' fill='#d62828' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M210 148 L220 148 L215 158 L220 158' fill='none' stroke='#fff6e0' stroke-width='2'/>"
    emit_svg("blade_of_ink", d, b)
}

# 19. blood_wall (血墙 - skill): 拔地而起翻涌尖刺的凝血猩红巨浪高墙
function art_blood_wall(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#1a070d'/><stop offset='55%' stop-color='#300b16'/><stop offset='100%' stop-color='#0f0407'/></linearGradient>\n" \
        "    <linearGradient id='bwall' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#ff4769'/><stop offset='40%' stop-color='#c91834'/><stop offset='100%' stop-color='#540816'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='50%' cy='42%' r='52%'>" \
        "<stop offset='0%' stop-color='#ff2a55' stop-opacity='0.55'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <path d='M12 192 L16 86 L36 44 L54 80 L78 24 L104 72 L128 16 L154 70 L180 28 L202 78 L226 42 L244 88 L244 192 Z' fill='url(#bwall)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M36 192 L48 110 L76 82 L94 124 L128 66 L160 122 L184 86 L208 114 L220 192 Z' fill='#8a0f25' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <path d='M128 28 L120 74 L128 112' fill='none' stroke='#ff99ad' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <path d='M78 36 L74 78' fill='none' stroke='#ff99ad' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <path d='M180 40 L184 82' fill='none' stroke='#ff99ad' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <path d='M10 174 Q64 154 128 172 Q192 188 246 168 L246 192 L10 192 Z' fill='#420611' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <g fill='#ff5c7c' stroke='#0b0f18' stroke-width='2.5'>\n" \
        "    <path d='M52 24 C58 36 58 44 52 46 C46 44 46 36 52 24 Z'/>\n" \
        "    <path d='M154 14 C160 26 160 34 154 36 C148 34 148 26 154 14 Z'/>\n" \
        "    <path d='M208 18 C214 30 214 38 208 40 C202 38 202 30 208 18 Z'/>\n" \
        "    <circle cx='66' cy='150' r='7'/><circle cx='128' cy='144' r='9'/><circle cx='192' cy='154' r='6'/>\n" \
        "  </g>"
    emit_svg("blood_wall", d, b)
}

# 20. bloodletting (放血 - skill): 缠绷带手臂滴血入雕花黄金祭杯，杯口升腾亮金色能量火
function art_bloodletting(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#1c0910'/><stop offset='55%' stop-color='#2e111b'/><stop offset='100%' stop-color='#11060a'/></linearGradient>\n" \
        "    <radialGradient id='aura' cx='50%' cy='66%' r='48%'>" \
        "<stop offset='0%' stop-color='#ffbe0b' stop-opacity='0.65'/><stop offset='55%' stop-color='#ff2a55' stop-opacity='0.25'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='gold' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#fff3b0'/><stop offset='50%' stop-color='#f4a261'/><stop offset='100%' stop-color='#9c5a14'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#aura)'/>\n" \
        "  <path d='M0 32 L116 38 C134 40 144 48 144 58 C144 68 130 74 110 72 L0 68 Z' fill='#e6d5c8' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <g stroke='#a38f82' stroke-width='3'>\n" \
        "    <line x1='24' y1='34' x2='18' y2='68'/><line x1='46' y1='35' x2='40' y2='69'/><line x1='68' y1='36' x2='62' y2='70'/>\n" \
        "  </g>\n" \
        "  <polygon points='118,52 178,16 186,28 124,60' fill='#e0f2fe' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <rect x='176' y='12' width='26' height='14' rx='3' transform='rotate(-30 186 20)' fill='#5e2a2a' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M122 68 C130 82 130 94 122 96 C114 94 114 82 122 68 Z' fill='#ff1e42' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M126 100 C132 110 132 118 126 120 C120 118 120 110 126 100 Z' fill='#ff1e42' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M92 122 C92 92 114 88 128 72 C136 90 158 90 162 122 Z' fill='#ffbe0b' fill-opacity='0.78' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M104 122 C108 102 122 96 128 88 C134 98 148 102 150 122 Z' fill='#fff8cc'/>\n" \
        "  <path d='M84 118 L172 118 C168 148 148 158 136 160 L136 172 L162 178 L162 186 L94 186 L94 178 L120 172 L120 160 C108 158 88 148 84 118 Z' fill='url(#gold)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <ellipse cx='128' cy='118' rx='44' ry='8' fill='#b51737' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <circle cx='128' cy='140' r='8' fill='#ff2a55' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <g fill='#fff3b0'>\n" \
        "    <circle cx='90' cy='96' r='3.5'/><circle cx='168' cy='92' r='4'/><circle cx='152' cy='72' r='3'/>\n" \
        "  </g>"
    emit_svg("bloodletting", d, b)
}

# 21. bludgeon (重锤 - attack): 裹挟赤红岩浆裂纹从天砸落的巨型战锤与碎裂地面
function art_bludgeon(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#210b0c'/><stop offset='55%' stop-color='#3d1412'/><stop offset='100%' stop-color='#140809'/></linearGradient>\n" \
        "    <radialGradient id='impact' cx='44%' cy='78%' r='54%'>" \
        "<stop offset='0%' stop-color='#ffe066' stop-opacity='0.85'/><stop offset='45%' stop-color='#ff4d1a' stop-opacity='0.45'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='ham' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#6c7585'/><stop offset='55%' stop-color='#393f4c'/><stop offset='100%' stop-color='#1c2029'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#impact)'/>\n" \
        "  <path d='M0 152 L256 152 L256 192 L0 192 Z' fill='#281d22' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polyline points='22,152 68,166 112,158 158,176 218,154' fill='none' stroke='#ff6b00' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <polyline points='112,158 92,188' fill='none' stroke='#ffbe0b' stroke-width='3'/>\n" \
        "  <polyline points='112,158 146,188' fill='none' stroke='#ffbe0b' stroke-width='3'/>\n" \
        "  <path d='M138 78 L224 12 L240 28 L154 94 Z' fill='#7c4a2d' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <g transform='rotate(-32 106 104)'>\n" \
        "    <path d='M44 64 L168 64 L178 82 L178 128 L168 146 L44 146 L34 128 L34 82 Z' fill='url(#ham)' stroke='#0b0f18' stroke-width='4.5' stroke-linejoin='round'/>\n" \
        "    <polyline points='58,76 86,98 76,118 106,136' fill='none' stroke='#ff5400' stroke-width='4.5' stroke-linejoin='round'/>\n" \
        "    <polyline points='58,76 86,98 76,118 106,136' fill='none' stroke='#fff3b0' stroke-width='2' stroke-linejoin='round'/>\n" \
        "    <polyline points='146,74 124,104 152,126' fill='none' stroke='#ff5400' stroke-width='4' stroke-linejoin='round'/>\n" \
        "    <polyline points='146,74 124,104 152,126' fill='none' stroke='#ffd166' stroke-width='1.8' stroke-linejoin='round'/>\n" \
        "    <line x1='52' y1='72' x2='158' y2='72' stroke='#99a6b8' stroke-width='3' stroke-linecap='round' opacity='0.6'/>\n" \
        "  </g>\n" \
        "  <polygon points='110,146 134,126 128,148 164,142 134,158 154,174 114,162 82,174 96,154 64,142' fill='#fff3b0' stroke='#ff5400' stroke-width='2.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='28,128 46,116 48,136' fill='#524854' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <polygon points='188,124 214,114 206,138' fill='#524854' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <polygon points='202,90 220,82 216,102' fill='#6d5f6e' stroke='#0b0f18' stroke-width='2.5'/>"
    emit_svg("bludgeon", d, b)
}

# 22. blur (残影 - skill): 迷蒙蓝紫烟雾帷幕中被横向高速拉伸扭曲的多层平行条带虚影身形
function art_blur(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#0f1329'/><stop offset='50%' stop-color='#1e2447'/><stop offset='100%' stop-color='#0b1526'/></linearGradient>\n" \
        "    <linearGradient id='stripe' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#38bdf8' stop-opacity='0.1'/><stop offset='50%' stop-color='#72efdd' stop-opacity='0.9'/><stop offset='100%' stop-color='#a78bfa' stop-opacity='0.1'/></linearGradient>\n" \
        "    <radialGradient id='mist' cx='50%' cy='50%' r='52%'>" \
        "<stop offset='0%' stop-color='#64dfdf' stop-opacity='0.35'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#mist)'/>\n" \
        "  <g fill='url(#stripe)'>\n" \
        "    <rect x='36' y='28' width='184' height='12' rx='6'/>\n" \
        "    <rect x='18' y='50' width='220' height='14' rx='7'/>\n" \
        "    <rect x='46' y='74' width='174' height='16' rx='8'/>\n" \
        "    <rect x='12' y='100' width='232' height='16' rx='8'/>\n" \
        "    <rect x='34' y='126' width='188' height='14' rx='7'/>\n" \
        "    <rect x='54' y='150' width='148' height='12' rx='6'/>\n" \
        "  </g>\n" \
        "  <path d='M104 42 C116 26 140 26 152 42 L166 76 L154 118 L168 168 L138 168 L128 134 L118 168 L88 168 L102 118 L90 76 Z' fill='#15243b' fill-opacity='0.82' stroke='#72efdd' stroke-width='3' stroke-dasharray='14 6' stroke-linejoin='round'/>\n" \
        "  <path d='M80 48 C92 32 114 32 126 48 L138 80 L126 122 L138 164' fill='none' stroke='#a78bfa' stroke-width='3' opacity='0.6' stroke-linecap='round'/>\n" \
        "  <path d='M132 48 C144 32 166 32 178 48 L190 80 L178 122 L190 164' fill='none' stroke='#38bdf8' stroke-width='3' opacity='0.6' stroke-linecap='round'/>\n" \
        "  <ellipse cx='120' cy='56' rx='8' ry='3' fill='#ffffff'/>\n" \
        "  <ellipse cx='138' cy='56' rx='8' ry='3' fill='#ffffff'/>\n" \
        "  <path d='M16 86 Q68 74 128 86 Q188 98 240 86' fill='none' stroke='#e0faff' stroke-width='2.5' stroke-linecap='round' opacity='0.75'/>\n" \
        "  <path d='M22 138 Q84 126 132 138 Q186 150 236 136' fill='none' stroke='#e0faff' stroke-width='2.5' stroke-linecap='round' opacity='0.75'/>"
    emit_svg("blur", d, b)
}

# 23. body_slam (全身撞击 - attack): 全副重甲战士肩膀前冲撞碎空气音爆环的剪影
function art_body_slam(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#17101f'/><stop offset='55%' stop-color='#2e1824'/><stop offset='100%' stop-color='#190e14'/></linearGradient>\n" \
        "    <radialGradient id='boom' cx='66%' cy='52%' r='48%'>" \
        "<stop offset='0%' stop-color='#fff1a8' stop-opacity='0.78'/><stop offset='50%' stop-color='#ff6a00' stop-opacity='0.35'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='armor' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#b5c6d6'/><stop offset='50%' stop-color='#5d7085'/><stop offset='100%' stop-color='#232b38'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#boom)'/>\n" \
        "  <g stroke='#ffb703' stroke-width='3' stroke-linecap='round' opacity='0.7'>\n" \
        "    <line x1='8' y1='38' x2='84' y2='38'/><line x1='16' y1='76' x2='68' y2='76'/>\n" \
        "    <line x1='6' y1='128' x2='76' y2='128'/><line x1='24' y1='164' x2='96' y2='164'/>\n" \
        "  </g>\n" \
        "  <ellipse cx='178' cy='96' rx='26' ry='74' fill='none' stroke='#ff7b00' stroke-width='6' opacity='0.8'/>\n" \
        "  <ellipse cx='178' cy='96' rx='26' ry='74' fill='none' stroke='#fff8cc' stroke-width='2.5'/>\n" \
        "  <ellipse cx='208' cy='96' rx='20' ry='56' fill='none' stroke='#ffbe0b' stroke-width='4' stroke-dasharray='18 10'/>\n" \
        "  <path d='M36 172 L78 122 L106 132 L78 178 Z' fill='#323d4d' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M104 132 L134 176 L160 168 L130 120 Z' fill='#283240' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M62 72 L132 54 L168 84 L148 134 L82 126 Z' fill='url(#armor)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M118 42 L152 34 L162 60 L128 66 Z' fill='#465669' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M138 48 L156 46 L154 54 L138 54 Z' fill='#ff4d29' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <path d='M124 62 C158 54 186 78 184 114 L152 126 C132 114 118 92 124 62 Z' fill='#d62828' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <polygon points='176,72 198,64 184,86' fill='#edf2f4' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='184,96 210,96 184,110' fill='#edf2f4' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M138 74 C156 76 168 92 168 110' fill='none' stroke='#ffb703' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <polygon points='198,96 214,84 210,96 232,96 210,104 216,118 198,106' fill='#ffffff' stroke='#ff6a00' stroke-width='2'/>"
    emit_svg("body_slam", d, b)
}

# 24. bouncing_flask (弹跳药瓶 - skill): 带三段抛物虚线轨迹与溅射毒液的弹跳绿玻璃瓶
function art_bouncing_flask(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#0b1a16'/><stop offset='55%' stop-color='#122e24'/><stop offset='100%' stop-color='#08120e'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='68%' cy='36%' r='45%'>" \
        "<stop offset='0%' stop-color='#72ff6b' stop-opacity='0.58'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <radialGradient id='flask' cx='40%' cy='35%' r='62%'>" \
        "<stop offset='0%' stop-color='#d8ff70'/><stop offset='50%' stop-color='#2de36f'/><stop offset='100%' stop-color='#0a6b3d'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <path d='M0 162 L256 162 L256 192 L0 192 Z' fill='#14241e' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M12 104 Q28 74 48 158 Q88 38 134 158 Q164 68 186 78' fill='none' stroke='#a8ff78' stroke-width='3.5' stroke-dasharray='8 6' stroke-linecap='round'/>\n" \
        "  <path d='M26 162 Q48 138 70 162 Z' fill='#38ef7d' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <circle cx='34' cy='140' r='5' fill='#b8ff6b' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <circle cx='58' cy='136' r='4' fill='#b8ff6b' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <path d='M104 162 Q134 126 164 162 Z' fill='#38ef7d' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M124 140 L114 118 M136 138 L142 114 M146 144 L162 128' fill='none' stroke='#b8ff6b' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <circle cx='112' cy='112' r='5' fill='#d8ff70' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <circle cx='144' cy='108' r='6' fill='#d8ff70' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <g transform='rotate(28 190 76)'>\n" \
        "    <rect x='176' y='16' width='24' height='14' rx='3' fill='#a47148' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <rect x='172' y='28' width='32' height='18' rx='4' fill='#28594b' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <circle cx='188' cy='80' r='36' fill='#1c4d3c' stroke='#0b0f18' stroke-width='4'/>\n" \
        "    <path d='M156 76 Q172 68 188 76 Q204 84 220 74 A32 32 0 1 1 156 76 Z' fill='url(#flask)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <path d='M168 58 Q174 48 184 48' fill='none' stroke='#ffffff' stroke-width='4' stroke-linecap='round' opacity='0.85'/>\n" \
        "    <circle cx='180' cy='90' r='5' fill='#eaffb0' stroke='#0b0f18' stroke-width='1.5'/>\n" \
        "    <circle cx='198' cy='84' r='4' fill='#eaffb0' stroke='#0b0f18' stroke-width='1.5'/>\n" \
        "  </g>\n" \
        "  <path d='M224 114 C230 124 230 132 224 134 C218 132 218 124 224 114 Z' fill='#72ff6b' stroke='#0b0f18' stroke-width='2'/>"
    emit_svg("bouncing_flask", d, b)
}

# 25. brand (烙印 - skill): 烧红铁烙铁杆按压出炽烈燃烧的尖塔恶魔徽记烙印图腾与焦烟
function art_brand(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#210c0a'/><stop offset='55%' stop-color='#3b1610'/><stop offset='100%' stop-color='#140808'/></linearGradient>\n" \
        "    <radialGradient id='sear' cx='42%' cy='58%' r='48%'>" \
        "<stop offset='0%' stop-color='#fff6a8' stop-opacity='0.82'/><stop offset='48%' stop-color='#ff5400' stop-opacity='0.42'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='hotiron' x1='0' y1='1' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#fff3b0'/><stop offset='35%' stop-color='#ff6d00'/><stop offset='75%' stop-color='#4a3c42'/><stop offset='100%' stop-color='#221e24'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#sear)'/>\n" \
        "  <path d='M36 112 C28 84 44 62 34 38 C52 54 62 70 52 96 Z' fill='#66565e' fill-opacity='0.55'/>\n" \
        "  <path d='M86 92 C80 60 100 40 94 18 C114 38 118 62 104 88 Z' fill='#66565e' fill-opacity='0.55'/>\n" \
        "  <ellipse cx='106' cy='128' rx='66' ry='40' fill='#2a1110' stroke='#ff6d00' stroke-width='4'/>\n" \
        "  <ellipse cx='106' cy='128' rx='54' ry='31' fill='none' stroke='#fff3b0' stroke-width='3'/>\n" \
        "  <polygon points='106,96 122,126 154,128 126,140 134,158 106,144 78,158 86,140 58,128 90,126' fill='#ffbe0b' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='106,110 116,128 106,146 96,128' fill='#ffffff' stroke='#ff4d00' stroke-width='2'/>\n" \
        "  <path d='M110 116 L228 24 L240 38 L122 130 Z' fill='url(#hotiron)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M100 104 L132 136 L116 144 L88 114 Z' fill='#ff7b00' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M210 38 L234 18 L248 34 L224 54 Z' fill='#6c422c' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "  <g fill='#fff3b0' stroke='#ff5400' stroke-width='1.5'>\n" \
        "    <circle cx='54' cy='96' r='4'/><circle cx='164' cy='112' r='4.5'/><circle cx='146' cy='158' r='3.5'/><circle cx='72' cy='166' r='3.5'/>\n" \
        "  </g>"
    emit_svg("brand", d, b)
}

# 26. break (破击 - attack): 厚重暗金棱形护盾在中央被重矛贯穿击碎四分五裂
function art_break(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#1d1018'/><stop offset='55%' stop-color='#331722'/><stop offset='100%' stop-color='#120a10'/></linearGradient>\n" \
        "    <radialGradient id='flash' cx='50%' cy='50%' r='45%'>" \
        "<stop offset='0%' stop-color='#fff6b0' stop-opacity='0.85'/><stop offset='45%' stop-color='#ff4d29' stop-opacity='0.45'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='shd' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#ffd166'/><stop offset='50%' stop-color='#c97e24'/><stop offset='100%' stop-color='#5e3610'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#flash)'/>\n" \
        "  <polygon points='128,22 114,84 56,88 64,44' fill='url(#shd)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <polygon points='140,24 198,46 202,92 146,84' fill='url(#shd)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <polygon points='54,104 114,102 122,172 68,144' fill='url(#shd)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <polygon points='144,104 202,108 188,148 136,174' fill='url(#shd)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <polygon points='128,54 140,86 174,96 140,106 128,138 116,106 82,96 116,86' fill='#fff8cc' stroke='#ff4d1a' stroke-width='2.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='28,144 134,88 142,102 36,158' fill='#7a4b2a' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='128,84 226,42 148,110' fill='#f0f7ff' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <line x1='138' y1='94' x2='214' y2='52' stroke='#ffffff' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <g fill='#ffd166' stroke='#0b0f18' stroke-width='2.5'>\n" \
        "    <polygon points='38,52 54,46 50,64'/><polygon points='216,124 234,116 226,138'/>\n" \
        "    <polygon points='84,166 98,158 96,178'/><polygon points='176,22 192,16 188,34'/>\n" \
        "  </g>"
    emit_svg("break", d, b)
}

# 27. breakthrough (突破 - attack): 燃烧赤橙火焰的流星长枪洞穿前方三层石墙，碎石向两侧飞迸
function art_breakthrough(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#1a0a10'/><stop offset='55%' stop-color='#361214'/><stop offset='100%' stop-color='#120b14'/></linearGradient>\n" \
        "    <linearGradient id='beam' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#ff4d1a'/><stop offset='55%' stop-color='#ffbe0b'/><stop offset='100%' stop-color='#ffffff'/></linearGradient>\n" \
        "    <linearGradient id='wall' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#7b8a9c'/><stop offset='100%' stop-color='#333d4a'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <path d='M86 16 L108 16 L108 72 L86 80 Z M86 112 L108 120 L108 176 L86 176 Z' fill='url(#wall)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M138 14 L162 14 L162 68 L138 78 Z M138 114 L162 124 L162 178 L138 178 Z' fill='url(#wall)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M190 18 L214 18 L214 66 L190 76 Z M190 116 L214 126 L214 174 L190 174 Z' fill='url(#wall)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M10 86 L198 76 L246 96 L198 116 L10 106 Z' fill='#ff4d1a' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M16 90 L196 84 L238 96 L196 108 L16 102 Z' fill='url(#beam)'/>\n" \
        "  <line x1='24' y1='96' x2='226' y2='96' stroke='#ffffff' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <path d='M210 66 Q234 96 210 126' fill='none' stroke='#fff3b0' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <g fill='#6d7b8c' stroke='#0b0f18' stroke-width='2.5' stroke-linejoin='round'>\n" \
        "    <polygon points='112,56 130,44 126,64'/><polygon points='114,132 132,126 128,148'/>\n" \
        "    <polygon points='166,46 184,36 180,58'/><polygon points='166,142 184,134 182,158'/>\n" \
        "    <polygon points='218,48 238,38 234,62'/><polygon points='218,144 240,136 232,160'/>\n" \
        "  </g>\n" \
        "  <g fill='#ffd166'>\n" \
        "    <circle cx='60' cy='70' r='4'/><circle cx='72' cy='124' r='3.5'/><circle cx='126' cy='72' r='4'/><circle cx='182' cy='126' r='4'/>\n" \
        "  </g>"
    emit_svg("breakthrough", d, b)
}

# 28. bubble_bubble (咕嘟冒泡 - skill): 冒泡沸腾的黑铁炼金坩埚 + 升腾翠绿大毒泡
function art_bubble_bubble(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#0a1b14'/><stop offset='55%' stop-color='#123324'/><stop offset='100%' stop-color='#09120e'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='50%' cy='48%' r='52%'>" \
        "<stop offset='0%' stop-color='#6bff4f' stop-opacity='0.6'/><stop offset='60%' stop-color='#16a34a' stop-opacity='0.2'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='pot' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#546270'/><stop offset='50%' stop-color='#2a323d'/><stop offset='100%' stop-color='#141820'/></linearGradient>\n" \
        "    <radialGradient id='bub' cx='35%' cy='30%' r='65%'>" \
        "<stop offset='0%' stop-color='#f0ff99'/><stop offset='45%' stop-color='#48f57b'/><stop offset='100%' stop-color='#0c7a43'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <path d='M86 182 C92 162 110 166 128 154 C146 166 164 162 170 182 Z' fill='#ff6d00' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M104 182 C110 168 122 170 128 162 C134 170 146 168 152 182 Z' fill='#ffd166'/>\n" \
        "  <path d='M78 160 L66 184 L82 184 L92 166 Z' fill='#1f2630' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M178 160 L190 184 L174 184 L164 166 Z' fill='#1f2630' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M58 104 C54 152 84 174 128 174 C172 174 202 152 198 104 Z' fill='url(#pot)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <ellipse cx='128' cy='104' rx='74' ry='16' fill='#28303b' stroke='#0b0f18' stroke-width='4'/>\n" \
        "  <ellipse cx='128' cy='104' rx='62' ry='11' fill='#48f57b' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M76 122 Q86 146 106 156' fill='none' stroke='#8094a8' stroke-width='3.5' stroke-linecap='round' opacity='0.6'/>\n" \
        "  <circle cx='96' cy='94' r='16' fill='url(#bub)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M86 88 Q90 82 98 84' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <circle cx='144' cy='90' r='20' fill='url(#bub)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M132 82 Q138 74 148 76' fill='none' stroke='#ffffff' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <circle cx='122' cy='54' r='24' fill='url(#bub)' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "  <path d='M108 44 Q116 34 128 38' fill='none' stroke='#ffffff' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <circle cx='172' cy='52' r='13' fill='url(#bub)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M165 46 Q169 42 175 44' fill='none' stroke='#ffffff' stroke-width='2.5' stroke-linecap='round'/>\n" \
        "  <circle cx='80' cy='56' r='10' fill='url(#bub)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <g stroke='#d8ff70' stroke-width='3' stroke-linecap='round'>\n" \
        "    <line x1='144' y1='18' x2='152' y2='10'/><line x1='156' y1='26' x2='166' y2='22'/>\n" \
        "    <line x1='134' y1='20' x2='128' y2='10'/><line x1='152' y1='34' x2='162' y2='38'/>\n" \
        "  </g>"
    emit_svg("bubble_bubble", d, b)
}

# 29. bullet_time (子弹时间 - skill): 裂纹停摆的黄金怀表 + 悬停在空中的 5 颗飞梭弹头与时间涟漪
function art_bullet_time(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#0a1526'/><stop offset='55%' stop-color='#122a45'/><stop offset='100%' stop-color='#08101c'/></linearGradient>\n" \
        "    <radialGradient id='time' cx='50%' cy='50%' r='52%'>" \
        "<stop offset='0%' stop-color='#64dfdf' stop-opacity='0.5'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='watch' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#fff3b0'/><stop offset='50%' stop-color='#f4a261'/><stop offset='100%' stop-color='#9c5a14'/></linearGradient>\n" \
        "    <linearGradient id='bul' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#b5651d'/><stop offset='55%' stop-color='#ffd166'/><stop offset='100%' stop-color='#ffffff'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#time)'/>\n" \
        "  <circle cx='128' cy='102' r='82' fill='none' stroke='#48bfe3' stroke-width='2' stroke-dasharray='12 8' opacity='0.65'/>\n" \
        "  <circle cx='128' cy='102' r='64' fill='none' stroke='#80ffdb' stroke-width='2.5' opacity='0.75'/>\n" \
        "  <circle cx='128' cy='34' r='12' fill='none' stroke='#ffd166' stroke-width='4'/>\n" \
        "  <rect x='120' y='40' width='16' height='12' rx='3' fill='url(#watch)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <circle cx='128' cy='102' r='50' fill='url(#watch)' stroke='#0b0f18' stroke-width='4'/>\n" \
        "  <circle cx='128' cy='102' r='40' fill='#edf6f9' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <g stroke='#0b0f18' stroke-width='2.5' stroke-linecap='round'>\n" \
        "    <line x1='128' y1='68' x2='128' y2='74'/><line x1='128' y1='130' x2='128' y2='136'/>\n" \
        "    <line x1='94' y1='102' x2='100' y2='102'/><line x1='156' y1='102' x2='162' y2='102'/>\n" \
        "    <line x1='128' y1='102' x2='128' y2='76' stroke-width='4'/><line x1='128' y1='102' x2='148' y2='110' stroke-width='3.5'/>\n" \
        "  </g>\n" \
        "  <polyline points='102,76 122,94 114,112 140,136' fill='none' stroke='#0b0f18' stroke-width='2.5' stroke-linejoin='round'/>\n" \
        "  <polyline points='122,94 148,82' fill='none' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <g stroke='#80ffdb' stroke-width='2' stroke-linecap='round' opacity='0.8'>\n" \
        "    <line x1='10' y1='42' x2='44' y2='42'/><line x1='8' y1='104' x2='36' y2='104'/><line x1='14' y1='154' x2='48' y2='154'/>\n" \
        "    <line x1='182' y1='52' x2='208' y2='52'/><line x1='186' y1='148' x2='212' y2='148'/>\n" \
        "  </g>\n" \
        "  <path d='M36 36 L60 36 Q74 42 60 48 L36 48 Z' fill='url(#bul)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M28 98 L54 98 Q68 104 54 110 L28 110 Z' fill='url(#bul)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M42 148 L66 148 Q80 154 66 160 L42 160 Z' fill='url(#bul)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M202 46 L226 46 Q240 52 226 58 L202 58 Z' fill='url(#bul)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M204 142 L228 142 Q242 148 228 154 L204 154 Z' fill='url(#bul)' stroke='#0b0f18' stroke-width='3'/>"
    emit_svg("bullet_time", d, b)
}

# 30. bully (欺凌 - attack): 戴尖刺铁指虎的巨大阴影魔掌居高临下狠狠压迫碎裂的小盾牌
function art_bully(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#260a14'/><stop offset='55%' stop-color='#1b1024'/><stop offset='100%' stop-color='#0e0914'/></linearGradient>\n" \
        "    <radialGradient id='oppress' cx='50%' cy='24%' r='62%'>" \
        "<stop offset='0%' stop-color='#ff2a55' stop-opacity='0.58'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='hand' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#544a63'/><stop offset='100%' stop-color='#1e1929'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#oppress)'/>\n" \
        "  <polygon points='38,0 218,0 166,184 90,184' fill='#ff2a55' fill-opacity='0.16'/>\n" \
        "  <path d='M84 128 L128 114 L172 128 L164 166 L128 184 L92 166 Z' fill='#5c7a99' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polyline points='128,114 118,144 138,154 124,182' fill='none' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polyline points='102,138 118,144' fill='none' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M62 8 L194 8 L206 72 L182 116 L154 126 L128 120 L102 126 L74 116 L50 72 Z' fill='url(#hand)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M52 74 L74 116 L98 114 L92 66 Z M100 66 L104 124 L128 122 L126 66 Z M132 66 L130 122 L154 124 L158 66 Z M164 66 L160 114 L184 116 L204 74 Z' fill='#383145' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <rect x='50' y='80' width='156' height='22' rx='8' fill='#a6b4c4' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "  <polygon points='68,102 78,128 88,102' fill='#ffd166' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='104,102 114,132 124,102' fill='#ffd166' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='136,102 146,132 156,102' fill='#ffd166' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='170,102 180,128 190,102' fill='#ffd166' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <g stroke='#ff4d6d' stroke-width='3' stroke-linecap='round'>\n" \
        "    <line x1='52' y1='138' x2='74' y2='148'/><line x1='204' y1='138' x2='182' y2='148'/>\n" \
        "  </g>"
    emit_svg("bully", d, b)
}

# 31. burn (灼伤 - status): 扭曲攀升的炽热橙红毒火球包裹一只焦黑龟裂的痛苦掌印
function art_burn(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#240b09'/><stop offset='55%' stop-color='#3d130e'/><stop offset='100%' stop-color='#140706'/></linearGradient>\n" \
        "    <radialGradient id='heat' cx='50%' cy='58%' r='54%'>" \
        "<stop offset='0%' stop-color='#fff3a1' stop-opacity='0.8'/><stop offset='50%' stop-color='#ff5400' stop-opacity='0.48'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='flm' x1='0' y1='1' x2='0' y2='0'>" \
        "<stop offset='0%' stop-color='#d62828'/><stop offset='55%' stop-color='#ff7b00'/><stop offset='100%' stop-color='#fff3b0'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#heat)'/>\n" \
        "  <path d='M54 148 C34 114 54 66 86 48 C78 72 96 68 106 36 C116 14 136 8 144 26 C140 48 164 40 176 58 C206 76 218 118 196 154 C174 182 80 184 54 148 Z' fill='url(#flm)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M76 148 C66 118 82 86 106 70 C106 88 122 76 132 52 C146 76 168 78 176 112 C186 144 166 168 128 168 C94 168 82 162 76 148 Z' fill='#ffd166' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M104 164 L104 128 L86 98 L96 92 L110 112 L106 76 L118 74 L122 108 L126 68 L138 68 L138 108 L148 78 L160 82 L150 116 L166 104 L174 114 L152 142 L148 164 Z' fill='#1c1518' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polyline points='116,122 128,136 142,126' fill='none' stroke='#ff5400' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'/>\n" \
        "  <line x1='128' y1='136' x2='126' y2='156' stroke='#ffbe0b' stroke-width='2.5' stroke-linecap='round'/>\n" \
        "  <g fill='#291d22' opacity='0.7'>\n" \
        "    <circle cx='50' cy='40' r='12'/><circle cx='206' cy='46' r='14'/><circle cx='186' cy='24' r='9'/>\n" \
        "  </g>\n" \
        "  <g fill='#fff3b0'>\n" \
        "    <circle cx='46' cy='84' r='3.5'/><circle cx='212' cy='96' r='4'/><circle cx='164' cy='24' r='3'/>\n" \
        "  </g>"
    emit_svg("burn", d, b)
}

# 32. burning_pact (燃烧契约 - skill): 展开的古老羊皮契约卷轴底部被赤金火焰吞噬，火焰中浮现两张新光卡
function art_burning_pact(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#1b0f18'/><stop offset='55%' stop-color='#331718'/><stop offset='100%' stop-color='#12080a'/></linearGradient>\n" \
        "    <linearGradient id='parch' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#f5e6c4'/><stop offset='70%' stop-color='#d6b47e'/><stop offset='100%' stop-color='#7a3d20'/></linearGradient>\n" \
        "    <radialGradient id='fire' cx='50%' cy='82%' r='52%'>" \
        "<stop offset='0%' stop-color='#fff1a8' stop-opacity='0.8'/><stop offset='55%' stop-color='#ff4d1a' stop-opacity='0.45'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#fire)'/>\n" \
        "  <rect x='54' y='20' width='148' height='16' rx='7' fill='#9c6b3b' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "  <path d='M68 34 L188 34 L188 130 L170 116 L154 134 L136 118 L120 138 L100 120 L84 134 L68 124 Z' fill='url(#parch)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <g stroke='#5c3a21' stroke-width='3' stroke-linecap='round'>\n" \
        "    <line x1='84' y1='52' x2='172' y2='52'/><line x1='84' y1='68' x2='160' y2='68'/><line x1='84' y1='84' x2='142' y2='84'/>\n" \
        "  </g>\n" \
        "  <circle cx='158' cy='96' r='13' fill='#d62828' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='158,88 161,95 168,96 161,98 158,105 155,98 148,96 155,95' fill='#ffd166'/>\n" \
        "  <path d='M48 182 C52 140 76 130 88 112 C94 130 114 118 128 98 C142 120 162 118 172 108 C184 134 204 142 208 182 Z' fill='#ff5400' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M72 182 C78 150 96 144 108 130 C118 146 136 138 148 126 C160 146 178 150 184 182 Z' fill='#ffd166' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <g transform='rotate(-22 44 96)'>\n" \
        "    <rect x='26' y='72' width='34' height='48' rx='5' fill='#fff6cc' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <polygon points='43,84 52,96 43,108 34,96' fill='#ff5400' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g transform='rotate(20 212 92)'>\n" \
        "    <rect x='194' y='68' width='34' height='48' rx='5' fill='#fff6cc' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <polygon points='211,80 220,92 211,104 202,92' fill='#ff5400' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>"
    emit_svg("burning_pact", d, b)
}

# 33. burst (爆发 - skill): 中心爆裂的三棱晶能量核折射出三道翠青分身虚影与耀眼射线
function art_burst(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#071b1c'/><stop offset='55%' stop-color='#0e3336'/><stop offset='100%' stop-color='#061214'/></linearGradient>\n" \
        "    <radialGradient id='core' cx='50%' cy='52%' r='50%'>" \
        "<stop offset='0%' stop-color='#ffffff' stop-opacity='0.85'/><stop offset='38%' stop-color='#3cf2b8' stop-opacity='0.52'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='prism' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#e8fff8'/><stop offset='50%' stop-color='#38f9d7'/><stop offset='100%' stop-color='#0a8a78'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#core)'/>\n" \
        "  <g stroke='#5effc2' stroke-width='3' stroke-linecap='round' opacity='0.75'>\n" \
        "    <line x1='128' y1='102' x2='24' y2='24'/><line x1='128' y1='102' x2='232' y2='24'/>\n" \
        "    <line x1='128' y1='102' x2='18' y2='156'/><line x1='128' y1='102' x2='238' y2='156'/>\n" \
        "    <line x1='128' y1='102' x2='128' y2='10'/>\n" \
        "  </g>\n" \
        "  <polygon points='54,154 22,126 60,78 88,118' fill='#2dd4bf' fill-opacity='0.42' stroke='#72ffcf' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='202,154 234,126 196,78 168,118' fill='#2dd4bf' fill-opacity='0.42' stroke='#72ffcf' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='128,12 162,56 128,74 94,56' fill='#38bdf8' fill-opacity='0.45' stroke='#a8ffe8' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='128,46 174,132 82,132' fill='url(#prism)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <polygon points='128,46 128,132 174,132' fill='#109c8a' fill-opacity='0.55' stroke='#0b0f18' stroke-width='2.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='128,64 156,120 100,120' fill='#d8fff5' stroke='#0b0f18' stroke-width='2.5' stroke-linejoin='round'/>\n" \
        "  <polyline points='114,82 128,100 144,94' fill='none' stroke='#0b0f18' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'/>\n" \
        "  <line x1='128' y1='100' x2='124' y2='128' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='128,84 135,98 150,104 135,110 128,124 121,110 106,104 121,98' fill='#ffffff' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <g fill='#d8ff70' stroke='#0b0f18' stroke-width='2'>\n" \
        "    <polygon points='56,48 68,54 60,64'/><polygon points='200,48 188,54 196,64'/>\n" \
        "    <polygon points='128,150 136,166 120,166'/>\n" \
        "  </g>"
    emit_svg("burst", d, b)
}

# 34. calculated_gamble (计算下注 - skill): 空中翻转的象牙红点骰子 + 金色筹码与扇形赌牌
function art_calculated_gamble(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#0e211b'/><stop offset='55%' stop-color='#15362c'/><stop offset='100%' stop-color='#091412'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='50%' cy='48%' r='52%'>" \
        "<stop offset='0%' stop-color='#ffd166' stop-opacity='0.45'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='ivory' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#ffffff'/><stop offset='65%' stop-color='#f4ebd0'/><stop offset='100%' stop-color='#c9ba93'/></linearGradient>\n" \
        "    <linearGradient id='chip' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#b5651d'/><stop offset='50%' stop-color='#ffd166'/><stop offset='100%' stop-color='#9c5a14'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <g stroke='#38bdf8' stroke-width='1.5' opacity='0.28'>\n" \
        "    <line x1='0' y1='48' x2='256' y2='48'/><line x1='0' y1='96' x2='256' y2='96'/><line x1='0' y1='144' x2='256' y2='144'/>\n" \
        "    <line x1='64' y1='0' x2='64' y2='192'/><line x1='128' y1='0' x2='128' y2='192'/><line x1='192' y1='0' x2='192' y2='192'/>\n" \
        "  </g>\n" \
        "  <g transform='rotate(-26 168 134)'>\n" \
        "    <rect x='146' y='92' width='44' height='64' rx='6' fill='#f8f9fa' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <polygon points='168,108 176,120 168,132 160,120' fill='#e63946'/>\n" \
        "  </g>\n" \
        "  <g transform='rotate(-6 184 134)'>\n" \
        "    <rect x='162' y='92' width='44' height='64' rx='6' fill='#fff8e8' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <circle cx='184' cy='120' r='8' fill='#0b0f18'/>\n" \
        "  </g>\n" \
        "  <g transform='rotate(16 202 138)'>\n" \
        "    <rect x='180' y='96' width='44' height='64' rx='6' fill='#f8f9fa' stroke='#0b0f18' stroke-width='3'/>\n" \
        "    <polygon points='202,112 210,124 202,136 194,124' fill='#2a9d8f'/>\n" \
        "  </g>\n" \
        "  <ellipse cx='58' cy='166' rx='30' ry='11' fill='url(#chip)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <ellipse cx='58' cy='156' rx='30' ry='11' fill='url(#chip)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <ellipse cx='58' cy='146' rx='30' ry='11' fill='#ffe066' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <ellipse cx='58' cy='146' rx='18' ry='6' fill='#d62828' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <ellipse cx='104' cy='172' rx='26' ry='9' fill='url(#chip)' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <ellipse cx='104' cy='162' rx='26' ry='9' fill='#ffe066' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='92,34 134,20 156,50 114,66' fill='#ffffff' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='92,34 114,66 106,112 80,78' fill='url(#ivory)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='114,66 156,50 148,96 106,112' fill='#dfd2ae' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <circle cx='124' cy='43' r='6.5' fill='#e63946' stroke='#0b0f18' stroke-width='1.8'/>\n" \
        "  <circle cx='122' cy='76' r='4.5' fill='#0b0f18'/><circle cx='142' cy='66' r='4.5' fill='#0b0f18'/>\n" \
        "  <circle cx='131' cy='82' r='4.5' fill='#0b0f18'/><circle cx='118' cy='98' r='4.5' fill='#0b0f18'/><circle cx='140' cy='88' r='4.5' fill='#0b0f18'/>\n" \
        "  <circle cx='96' cy='60' r='4' fill='#0b0f18'/><circle cx='94' cy='84' r='4' fill='#0b0f18'/>\n" \
        "  <path d='M42 96 Q58 30 92 28' fill='none' stroke='#ffd166' stroke-width='3' stroke-dasharray='7 6' stroke-linecap='round'/>"
    emit_svg("calculated_gamble", d, b)
}

# 35. cascade (倾泻 - skill): 悬崖飞瀑般倾泻奔涌的发光能量卡牌长河
function art_cascade(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#0a1326'/><stop offset='55%' stop-color='#102a47'/><stop offset='100%' stop-color='#081629'/></linearGradient>\n" \
        "    <linearGradient id='fall' x1='0' y1='0' x2='0.6' y2='1'>" \
        "<stop offset='0%' stop-color='#b8ffff'/><stop offset='45%' stop-color='#38bdf8'/><stop offset='100%' stop-color='#0369a1'/></linearGradient>\n" \
        "    <linearGradient id='cardg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#ffffff'/><stop offset='60%' stop-color='#80ffdb'/><stop offset='100%' stop-color='#0ea5e9'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <path d='M0 24 L112 30 L96 74 L70 112 L52 192 L0 192 Z' fill='#1c283d' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M256 68 L208 86 L220 144 L256 192 Z' fill='#1c283d' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M78 24 C132 28 164 62 184 114 L214 192 L114 192 C110 132 106 86 64 44 Z' fill='url(#fall)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M92 34 C134 42 156 82 174 166' fill='none' stroke='#e0ffff' stroke-width='4' stroke-linecap='round' opacity='0.8'/>\n" \
        "  <path d='M110 46 C142 64 162 108 186 172' fill='none' stroke='#ffffff' stroke-width='2.5' stroke-dasharray='14 10' stroke-linecap='round'/>\n" \
        "  <g transform='rotate(-14 96 32)'><rect x='84' y='16' width='24' height='32' rx='4' fill='url(#cardg)' stroke='#0b0f18' stroke-width='2.5'/></g>\n" \
        "  <g transform='rotate(18 134 52)'><rect x='120' y='34' width='26' height='36' rx='4' fill='url(#cardg)' stroke='#0b0f18' stroke-width='2.5'/></g>\n" \
        "  <g transform='rotate(-26 116 84)'><rect x='102' y='66' width='26' height='36' rx='4' fill='url(#cardg)' stroke='#0b0f18' stroke-width='2.5'/></g>\n" \
        "  <g transform='rotate(32 162 94)'><rect x='148' y='74' width='28' height='38' rx='4' fill='url(#cardg)' stroke='#0b0f18' stroke-width='3'/></g>\n" \
        "  <g transform='rotate(-12 138 130)'><rect x='122' y='110' width='30' height='40' rx='5' fill='url(#cardg)' stroke='#0b0f18' stroke-width='3'/></g>\n" \
        "  <g transform='rotate(24 182 138)'><rect x='166' y='118' width='28' height='38' rx='4' fill='url(#cardg)' stroke='#0b0f18' stroke-width='3'/></g>\n" \
        "  <path d='M86 192 Q106 164 134 176 Q162 156 188 176 Q216 164 236 192 Z' fill='#e0ffff' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <g fill='#ffffff' stroke='#0b0f18' stroke-width='1.5'>\n" \
        "    <circle cx='106' cy='158' r='5'/><circle cx='212' cy='154' r='5'/><circle cx='196' cy='62' r='4'/><circle cx='158' cy='28' r='3.5'/>\n" \
        "  </g>"
    emit_svg("cascade", d, b)
}

# 36. cinder (余烬 - attack): 暗黑龟裂的炽热炭块陨石半空裂开，涌出金橙熔岩内核与火星烟尾
function art_cinder(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#190c12'/><stop offset='55%' stop-color='#2e1416'/><stop offset='100%' stop-color='#12080a'/></linearGradient>\n" \
        "    <radialGradient id='lava' cx='56%' cy='58%' r='48%'>" \
        "<stop offset='0%' stop-color='#fff6a8' stop-opacity='0.82'/><stop offset='48%' stop-color='#ff5400' stop-opacity='0.45'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='tail' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#ff4d1a' stop-opacity='0.15'/><stop offset='60%' stop-color='#ff7b00' stop-opacity='0.8'/><stop offset='100%' stop-color='#fff3b0'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#lava)'/>\n" \
        "  <path d='M12 10 L166 76 L112 138 L6 46 Z' fill='url(#tail)'/>\n" \
        "  <path d='M28 18 L126 78 M14 48 L108 112 M62 12 L154 66' fill='none' stroke='#ffd166' stroke-width='3' stroke-linecap='round' opacity='0.75'/>\n" \
        "  <polygon points='136,52 192,66 218,112 190,158 134,164 96,128 104,76' fill='#282026' stroke='#0b0f18' stroke-width='4.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='138,70 176,84 188,120 156,144 120,126 122,90' fill='#ff5400' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='146,88 168,96 172,118 152,130 134,116' fill='#fff6b0'/>\n" \
        "  <polyline points='136,52 146,88 104,76' fill='none' stroke='#ffd166' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polyline points='192,66 168,96 218,112' fill='none' stroke='#ffd166' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polyline points='152,130 190,158' fill='none' stroke='#ff7b00' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polyline points='134,116 96,128' fill='none' stroke='#ff7b00' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <g fill='#3b3038' stroke='#0b0f18' stroke-width='2.5'>\n" \
        "    <polygon points='62,92 84,86 78,108'/><polygon points='194,32 214,26 212,48'/><polygon points='76,154 96,148 90,170'/>\n" \
        "  </g>\n" \
        "  <g fill='#fff3b0'>\n" \
        "    <circle cx='54' cy='58' r='4'/><circle cx='90' cy='40' r='3.5'/><circle cx='226' cy='78' r='4'/><circle cx='220' cy='154' r='3.5'/>\n" \
        "  </g>"
    emit_svg("cinder", d, b)
}

# 37. cloak_and_dagger (斗篷与匕首 - skill): 左侧宽大兜帽暗绿披风翻卷藏锐眼，右侧骤然探出寒光银匕首
function art_cloak_and_dagger(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#091916'/><stop offset='55%' stop-color='#122e28'/><stop offset='100%' stop-color='#071012'/></linearGradient>\n" \
        "    <linearGradient id='cloak' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#2a7a5c'/><stop offset='55%' stop-color='#164a3a'/><stop offset='100%' stop-color='#0a221c'/></linearGradient>\n" \
        "    <linearGradient id='dag' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#9cb8cc'/><stop offset='55%' stop-color='#ffffff'/><stop offset='100%' stop-color='#72ffcf'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <path d='M18 184 C16 112 34 46 88 22 C126 14 152 38 148 74 C162 110 156 154 134 184 Z' fill='url(#cloak)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M52 54 C68 30 112 30 124 58 C126 84 106 102 82 100 C56 98 44 76 52 54 Z' fill='#091214' stroke='#0b0f18' stroke-width='3.5'/>\n" \
        "  <polygon points='66,68 82,66 76,74' fill='#a8ff78'/>\n" \
        "  <polygon points='108,68 92,66 98,74' fill='#a8ff78'/>\n" \
        "  <path d='M36 178 C54 140 76 116 116 106' fill='none' stroke='#3cf2b8' stroke-width='3' stroke-linecap='round' opacity='0.65'/>\n" \
        "  <path d='M124 102 L156 96 L152 134 L120 130 Z' fill='#1f4a3f' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <rect x='146' y='88' width='12' height='54' rx='4' transform='rotate(12 152 115)' fill='#ffd166' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <polygon points='156,104 242,84 226,112 154,124' fill='url(#dag)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <line x1='164' y1='112' x2='230' y2='92' stroke='#ffffff' stroke-width='2.5' stroke-linecap='round'/>\n" \
        "  <polygon points='236,74 240,84 250,86 240,88 236,98 232,88 222,86 232,84' fill='#ffffff' stroke='#0b0f18' stroke-width='1.5'/>\n" \
        "  <path d='M168 62 Q204 54 234 68' fill='none' stroke='#72ffcf' stroke-width='2.5' stroke-linecap='round' opacity='0.7'/>"
    emit_svg("cloak_and_dagger", d, b)
}

# 38. colossus (巨像 - skill): 巍峨远古青铜石雕巨人半身像昂然矗立，双肩如崖，胸嵌发光符文石核，脚下浮云
function art_colossus(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#121d2e'/><stop offset='55%' stop-color='#22374f'/><stop offset='100%' stop-color='#101824'/></linearGradient>\n" \
        "    <linearGradient id='bronze' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#b5a489'/><stop offset='50%' stop-color='#706556'/><stop offset='100%' stop-color='#36322e'/></linearGradient>\n" \
        "    <radialGradient id='sun' cx='50%' cy='24%' r='52%'>" \
        "<stop offset='0%' stop-color='#ffe066' stop-opacity='0.5'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#sun)'/>\n" \
        "  <path d='M10 192 L24 100 L64 62 L100 54 L156 54 L192 62 L232 100 L246 192 Z' fill='url(#bronze)' stroke='#0b0f18' stroke-width='4.5' stroke-linejoin='round'/>\n" \
        "  <path d='M94 56 L102 18 L154 18 L162 56 Z' fill='#877966' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <rect x='108' y='32' width='14' height='6' rx='2' fill='#64dfdf' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <rect x='134' y='32' width='14' height='6' rx='2' fill='#64dfdf' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <path d='M52 72 L96 86 L96 156 L46 164 Z' fill='#5c5347' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <path d='M204 72 L160 86 L160 156 L210 164 Z' fill='#5c5347' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>\n" \
        "  <polygon points='128,82 152,112 128,144 104,112' fill='#38bdf8' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='128,94 140,112 128,130 116,112' fill='#e0ffff'/>\n" \
        "  <polyline points='58,92 78,108 72,126' fill='none' stroke='#24201d' stroke-width='2.5'/>\n" \
        "  <polyline points='196,98 178,116 186,136' fill='none' stroke='#24201d' stroke-width='2.5'/>\n" \
        "  <path d='M0 170 Q36 146 74 166 Q104 150 138 172 Q176 150 212 168 Q236 154 256 170 L256 192 L0 192 Z' fill='#dceef5' fill-opacity='0.88' stroke='#0b0f18' stroke-width='3'/>"
    emit_svg("colossus", d, b)
}

# 39. conflagration (焚烧 - attack): 席卷战场的滔天螺旋火柱龙卷风，内白中金外猩红
function art_conflagration(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#26090b'/><stop offset='55%' stop-color='#4d1410'/><stop offset='100%' stop-color='#1a0708'/></linearGradient>\n" \
        "    <radialGradient id='blaze' cx='50%' cy='50%' r='56%'>" \
        "<stop offset='0%' stop-color='#fff6b0' stop-opacity='0.8'/><stop offset='55%' stop-color='#ff4d00' stop-opacity='0.45'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='vort' x1='0' y1='1' x2='0' y2='0'>" \
        "<stop offset='0%' stop-color='#c9182b'/><stop offset='50%' stop-color='#ff6d00'/><stop offset='100%' stop-color='#ffd166'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#blaze)'/>\n" \
        "  <path d='M0 164 L256 164 L256 192 L0 192 Z' fill='#1c0c0e' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M96 174 C76 132 58 106 42 54 C30 22 46 8 76 14 L180 14 C210 8 226 22 214 54 C198 106 180 132 160 174 Z' fill='url(#vort)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M110 174 C98 134 86 96 74 26 L182 26 C170 96 158 134 146 174 Z' fill='#ffbe0b' stroke='#0b0f18' stroke-width='3'/>\n" \
        "  <path d='M122 174 C118 128 112 88 106 34 L150 34 C144 88 138 128 134 174 Z' fill='#fff8cc'/>\n" \
        "  <path d='M48 44 Q128 68 208 44' fill='none' stroke='#d62828' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <path d='M62 84 Q128 108 194 84' fill='none' stroke='#d62828' stroke-width='5' stroke-linecap='round'/>\n" \
        "  <path d='M78 124 Q128 144 178 124' fill='none' stroke='#d62828' stroke-width='4.5' stroke-linecap='round'/>\n" \
        "  <path d='M18 164 L28 118 L44 134 L36 164 Z' fill='#1a1114' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M238 164 L224 114 L210 132 L222 164 Z' fill='#1a1114' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <g fill='#fff3b0' stroke='#ff4d00' stroke-width='1.5'>\n" \
        "    <circle cx='34' cy='76' r='4.5'/><circle cx='226' cy='72' r='4.5'/><circle cx='50' cy='112' r='3.5'/><circle cx='206' cy='108' r='4'/>\n" \
        "  </g>"
    emit_svg("conflagration", d, b)
}

# 40. corrosive_wave (腐蚀波 - skill): 从左向右横扫推进的汹涌酸绿腐蚀巨浪，滴落强酸并溶蚀石地
function art_corrosive_wave(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#0b1c12'/><stop offset='55%' stop-color='#14331d'/><stop offset='100%' stop-color='#09120d'/></linearGradient>\n" \
        "    <linearGradient id='acid' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#d8ff52'/><stop offset='50%' stop-color='#3cf278'/><stop offset='100%' stop-color='#0b6e3c'/></linearGradient>\n" \
        "    <radialGradient id='glow' cx='56%' cy='54%' r='52%'>" \
        "<stop offset='0%' stop-color='#9eff4f' stop-opacity='0.52'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#glow)'/>\n" \
        "  <path d='M0 156 L156 156 L176 172 L202 156 L226 170 L256 156 L256 192 L0 192 Z' fill='#26302d' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M0 64 C52 24 128 18 186 42 C216 54 226 84 192 94 C166 102 152 80 166 64 C132 56 106 86 124 116 C144 146 184 150 228 156 L0 166 Z' fill='url(#acid)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M12 88 C62 46 120 40 168 54' fill='none' stroke='#f0ff99' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <path d='M14 126 C54 102 88 106 118 134' fill='none' stroke='#0b4d2b' stroke-width='3.5' stroke-linecap='round'/>\n" \
        "  <g fill='#d8ff52' stroke='#0b0f18' stroke-width='2.5'>\n" \
        "    <path d='M196 102 C202 114 202 124 196 126 C190 124 190 114 196 102 Z'/>\n" \
        "    <path d='M222 72 C228 84 228 94 222 96 C216 94 216 84 222 72 Z'/>\n" \
        "    <circle cx='58' cy='112' r='8'/><circle cx='90' cy='136' r='6'/><circle cx='146' cy='138' r='5'/>\n" \
        "  </g>\n" \
        "  <g stroke='#a8ff78' stroke-width='3' stroke-linecap='round' opacity='0.8'>\n" \
        "    <path d='M174 152 Q170 138 178 128'/><path d='M210 152 Q216 136 208 124'/><path d='M238 148 Q244 134 236 122'/>\n" \
        "  </g>"
    emit_svg("corrosive_wave", d, b)
}

# 41. corruption (腐化 - power): 诡异暗紫黑魔心被紫黑荆棘藤蔓与紫电锁链缠绕腐蚀，滴落荧光紫黑魔液
function art_corruption(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#150821'/><stop offset='55%' stop-color='#2b0e3d'/><stop offset='100%' stop-color='#0c0514'/></linearGradient>\n" \
        "    <radialGradient id='aura' cx='50%' cy='48%' r='52%'>" \
        "<stop offset='0%' stop-color='#d946ef' stop-opacity='0.65'/><stop offset='55%' stop-color='#7e22ce' stop-opacity='0.28'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <radialGradient id='heart' cx='40%' cy='36%' r='62%'>" \
        "<stop offset='0%' stop-color='#f0abfc'/><stop offset='40%' stop-color='#9333ea'/><stop offset='100%' stop-color='#240736'/></radialGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#aura)'/>\n" \
        "  <path d='M128 158 C88 134 58 102 64 66 C70 36 106 30 128 56 C150 30 186 36 192 66 C198 102 168 134 128 158 Z' fill='url(#heart)' stroke='#0b0f18' stroke-width='4.5' stroke-linejoin='round'/>\n" \
        "  <path d='M92 60 Q100 48 112 56' fill='none' stroke='#ffffff' stroke-width='3.5' stroke-linecap='round' opacity='0.75'/>\n" \
        "  <path d='M18 128 C64 98 104 114 148 76 C182 48 214 54 242 36' fill='none' stroke='#1c0926' stroke-width='8' stroke-linecap='round'/>\n" \
        "  <path d='M18 128 C64 98 104 114 148 76 C182 48 214 54 242 36' fill='none' stroke='#e879f9' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <path d='M26 52 C74 74 118 68 156 112 C186 144 218 138 244 156' fill='none' stroke='#1c0926' stroke-width='8' stroke-linecap='round'/>\n" \
        "  <path d='M26 52 C74 74 118 68 156 112 C186 144 218 138 244 156' fill='none' stroke='#c084fc' stroke-width='3' stroke-linecap='round'/>\n" \
        "  <g fill='#f5d0fe' stroke='#0b0f18' stroke-width='2'>\n" \
        "    <polygon points='78,72 68,54 88,64'/><polygon points='172,56 184,38 184,60'/>\n" \
        "    <polygon points='108,112 96,128 118,120'/><polygon points='166,118 184,116 172,134'/>\n" \
        "  </g>\n" \
        "  <path d='M128 156 C136 170 136 182 128 184 C120 182 120 170 128 156 Z' fill='#e879f9' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <path d='M92 142 C98 154 98 164 92 166 C86 164 86 154 92 142 Z' fill='#c084fc' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  <polyline points='54,32 70,42 62,56 80,62' fill='none' stroke='#f0abfc' stroke-width='2.5' stroke-linejoin='round'/>\n" \
        "  <polyline points='202,94 186,104 196,118 178,126' fill='none' stroke='#f0abfc' stroke-width='2.5' stroke-linejoin='round'/>"
    emit_svg("corruption", d, b)
}

# 42. crimson_mantle (绯红披风 - power): 华丽飞扬的猩红王权高领披风，领口别燃烧金红宝石的黄金爪形胸针
function art_crimson_mantle(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='0' y2='1'>" \
        "<stop offset='0%' stop-color='#1a0710'/><stop offset='55%' stop-color='#330c1a'/><stop offset='100%' stop-color='#0f0509'/></linearGradient>\n" \
        "    <linearGradient id='cape' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#ff3b5c'/><stop offset='55%' stop-color='#b51737'/><stop offset='100%' stop-color='#590d22'/></linearGradient>\n" \
        "    <linearGradient id='trim' x1='0' y1='0' x2='1' y2='0'>" \
        "<stop offset='0%' stop-color='#fff3b0'/><stop offset='50%' stop-color='#ffd166'/><stop offset='100%' stop-color='#c97e24'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <path d='M86 38 L108 16 L128 42 L148 16 L170 38 L158 64 L98 64 Z' fill='#8a0f25' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <path d='M92 52 C44 68 20 110 14 166 C56 154 78 166 106 182 L128 168 L150 182 C178 166 200 154 242 166 C236 110 212 68 164 52 Z' fill='url(#cape)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>\n" \
        "  <path d='M96 66 L76 164 M160 66 L180 164 M128 74 L128 166' fill='none' stroke='#590d22' stroke-width='4' stroke-linecap='round'/>\n" \
        "  <path d='M24 156 C60 146 84 156 108 172 M232 156 C196 146 172 156 148 172' fill='none' stroke='url(#trim)' stroke-width='4.5' stroke-linecap='round'/>\n" \
        "  <path d='M82 54 Q128 72 174 54' fill='none' stroke='url(#trim)' stroke-width='6' stroke-linecap='round'/>\n" \
        "  <polygon points='128,42 146,62 128,84 110,62' fill='url(#trim)' stroke='#0b0f18' stroke-width='3.5' stroke-linejoin='round'/>\n" \
        "  <polygon points='128,50 138,62 128,74 118,62' fill='#ff1e42' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <circle cx='124' cy='58' r='3' fill='#ffffff'/>\n" \
        "  <g fill='#ffd166'>\n" \
        "    <circle cx='44' cy='46' r='3.5'/><circle cx='212' cy='46' r='3.5'/><circle cx='30' cy='86' r='3'/><circle cx='226' cy='86' r='3'/>\n" \
        "  </g>"
    emit_svg("crimson_mantle", d, b)
}

# 43. cruelty (残酷 - power): 倒钩锯齿铁血长鞭缠绕滴血的带刺铁荆棘冠冕
function art_cruelty(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#1c090e'/><stop offset='55%' stop-color='#2e111a'/><stop offset='100%' stop-color='#10070a'/></linearGradient>\n" \
        "    <radialGradient id='redg' cx='50%' cy='50%' r='48%'>" \
        "<stop offset='0%' stop-color='#ff2a55' stop-opacity='0.52'/><stop offset='100%' stop-color='#000000' stop-opacity='0'/></radialGradient>\n" \
        "    <linearGradient id='iron' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#dbe6f0'/><stop offset='50%' stop-color='#7a8b9c'/><stop offset='100%' stop-color='#2c3540'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <rect width='256' height='192' fill='url(#redg)'/>\n" \
        "  <ellipse cx='128' cy='98' rx='72' ry='48' fill='none' stroke='#0b0f18' stroke-width='15'/>\n" \
        "  <ellipse cx='128' cy='98' rx='72' ry='48' fill='none' stroke='url(#iron)' stroke-width='9'/>\n" \
        "  <ellipse cx='128' cy='98' rx='66' ry='42' fill='none' stroke='#0b0f18' stroke-width='3' stroke-dasharray='14 10'/>\n" \
        "  <g fill='url(#iron)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'>\n" \
        "    <polygon points='128,16 138,50 118,50'/>\n" \
        "    <polygon points='72,30 92,58 72,66'/>\n" \
        "    <polygon points='184,30 164,58 184,66'/>\n" \
        "    <polygon points='34,88 60,82 58,104'/>\n" \
        "    <polygon points='222,88 196,82 198,104'/>\n" \
        "    <polygon points='76,162 94,138 74,132'/>\n" \
        "    <polygon points='180,162 162,138 182,132'/>\n" \
        "    <polygon points='128,178 138,144 118,144'/>\n" \
        "  </g>\n" \
        "  <path d='M26 164 C66 136 96 76 140 84 C174 90 198 52 228 24' fill='none' stroke='#0b0f18' stroke-width='9' stroke-linecap='round'/>\n" \
        "  <path d='M26 164 C66 136 96 76 140 84 C174 90 198 52 228 24' fill='none' stroke='#e63946' stroke-width='4.5' stroke-linecap='round'/>\n" \
        "  <polygon points='228,24 242,16 234,36 220,30' fill='#edf2f4' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "  <g fill='#ff1e42' stroke='#0b0f18' stroke-width='2'>\n" \
        "    <path d='M128 54 C133 66 133 74 128 76 C123 74 123 66 128 54 Z'/>\n" \
        "    <path d='M184 118 C190 130 190 138 184 140 C178 138 178 130 184 118 Z'/>\n" \
        "    <path d='M72 114 C78 126 78 134 72 136 C66 134 66 126 72 114 Z'/>\n" \
        "  </g>"
    emit_svg("cruelty", d, b)
}

# 44. dagger_spray (匕首雨 - attack): 九柄大小错落的银青投掷匕首如暴雨斜向齐射，笔直寒光速度线
function art_dagger_spray(    d, b) {
    d = "    <linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#0a1622'/><stop offset='55%' stop-color='#122b3d'/><stop offset='100%' stop-color='#08111a'/></linearGradient>\n" \
        "    <linearGradient id='dg' x1='0' y1='0' x2='1' y2='1'>" \
        "<stop offset='0%' stop-color='#ffffff'/><stop offset='55%' stop-color='#72efdd'/><stop offset='100%' stop-color='#0ea5e9'/></linearGradient>"
    b = "  <rect width='256' height='192' fill='url(#bg)'/>\n" \
        "  <g stroke='#72efdd' stroke-width='2.5' stroke-linecap='round' opacity='0.55'>\n" \
        "    <line x1='8' y1='10' x2='130' y2='132'/><line x1='46' y1='4' x2='186' y2='144'/>\n" \
        "    <line x1='104' y1='8' x2='244' y2='148'/><line x1='2' y1='58' x2='122' y2='178'/>\n" \
        "    <line x1='154' y1='6' x2='252' y2='104'/><line x1='66' y1='78' x2='174' y2='186'/>\n" \
        "  </g>\n" \
        "  <g transform='translate(54,40) rotate(135)'>\n" \
        "    <polygon points='0,-24 8,6 0,12 -8,6' fill='url(#dg)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='-3' y='10' width='6' height='12' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g transform='translate(122,34) rotate(135) scale(0.85)'>\n" \
        "    <polygon points='0,-24 8,6 0,12 -8,6' fill='url(#dg)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='-3' y='10' width='6' height='12' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g transform='translate(194,42) rotate(135) scale(0.9)'>\n" \
        "    <polygon points='0,-24 8,6 0,12 -8,6' fill='url(#dg)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='-3' y='10' width='6' height='12' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g transform='translate(38,104) rotate(135) scale(0.8)'>\n" \
        "    <polygon points='0,-24 8,6 0,12 -8,6' fill='url(#dg)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='-3' y='10' width='6' height='12' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g transform='translate(128,96) rotate(135) scale(1.35)'>\n" \
        "    <polygon points='0,-26 10,8 0,14 -10,8' fill='url(#dg)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='-9' y='10' width='18' height='5' rx='2' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/>\n" \
        "    <rect x='-3.5' y='14' width='7' height='13' fill='#283645' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g transform='translate(206,102) rotate(135) scale(1.05)'>\n" \
        "    <polygon points='0,-24 8,6 0,12 -8,6' fill='url(#dg)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='-3' y='10' width='6' height='12' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g transform='translate(86,154) rotate(135) scale(0.95)'>\n" \
        "    <polygon points='0,-24 8,6 0,12 -8,6' fill='url(#dg)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='-3' y='10' width='6' height='12' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g transform='translate(166,152) rotate(135) scale(1.1)'>\n" \
        "    <polygon points='0,-24 8,6 0,12 -8,6' fill='url(#dg)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='-3' y='10' width='6' height='12' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>\n" \
        "  <g transform='translate(226,158) rotate(135) scale(0.85)'>\n" \
        "    <polygon points='0,-24 8,6 0,12 -8,6' fill='url(#dg)' stroke='#0b0f18' stroke-width='2.5'/>\n" \
        "    <rect x='-3' y='10' width='6' height='12' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/>\n" \
        "  </g>"
    emit_svg("dagger_spray", d, b)
}

BEGIN {
    art_abrasive()
    art_accelerant()
    art_accuracy()
    art_acrobatics()
    art_adrenaline()
    art_afterimage()
    art_aggression()
    art_anger()
    art_anticipate()
    art_armaments()
    art_ashen_strike()
    art_assassinate()
    art_backflip()
    art_backstab()
    art_barricade()
    art_battle_trance()
    art_blade_dance()
    art_blade_of_ink()
    art_blood_wall()
    art_bloodletting()
    art_bludgeon()
    art_blur()
    art_body_slam()
    art_bouncing_flask()
    art_brand()
    art_break()
    art_breakthrough()
    art_bubble_bubble()
    art_bullet_time()
    art_bully()
    art_burn()
    art_burning_pact()
    art_burst()
    art_calculated_gamble()
    art_cascade()
    art_cinder()
    art_cloak_and_dagger()
    art_colossus()
    art_conflagration()
    art_corrosive_wave()
    art_corruption()
    art_crimson_mantle()
    art_cruelty()
    art_dagger_spray()
    print "Generated 44 unique batch_1 SVG card artworks."
}
