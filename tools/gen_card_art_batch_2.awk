# ==============================================================================
# 《杀戮尖塔 2》风格 2D 卡牌矢量插画生成器 — Batch 2（共 44 张独立具象插画）
# 兼容 Godot 4.3 ThorVG：仅使用 <defs>/<linearGradient>/<radialGradient> 与基础矢量图元
# 严禁使用 <filter>/<text>/<mask>/<clipPath>
# 用法：在项目根目录运行 awk -f tools/gen_card_art_batch_2.awk
# ==============================================================================

function init_vars() {
    SQ = sprintf("%c", 39)
    DQ = sprintf("%c", 34)
    OUT_DIR = "game/assets/cards"
}

function out_path(id) {
    return OUT_DIR "/card_" id ".svg"
}

function emit(f, s) {
    gsub(SQ, DQ, s)
    print s > f
}

function svg_open(f) {
    emit(f, "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 256 192' width='256' height='192'>")
}

function svg_close(f) {
    emit(f, "</svg>")
    close(f)
}

# 1. dagger_throw — 投掷匕首：单手甩出带高速旋风残影的孤刃飞匕
function draw_dagger_throw(    f) {
    f = out_path("dagger_throw")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='dt_bg' cx='62%' cy='38%' r='75%'>")
    emit(f, "    <stop offset='0%' stop-color='#174c4f'/>")
    emit(f, "    <stop offset='55%' stop-color='#0e2733'/>")
    emit(f, "    <stop offset='100%' stop-color='#071019'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='dt_blade' x1='0%' y1='100%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#58b4c4'/>")
    emit(f, "    <stop offset='55%' stop-color='#d6f8ff'/>")
    emit(f, "    <stop offset='100%' stop-color='#ffffff'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='dt_wind' x1='0%' y1='100%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#18a085' stop-opacity='0.1'/>")
    emit(f, "    <stop offset='60%' stop-color='#5ef2d6' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='100%' stop-color='#e6fffb' stop-opacity='0.95'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#dt_bg)'/>")
    # 高速旋风气旋与抛射轨迹
    emit(f, "<path d='M18 164 Q82 146 138 98 Q174 68 214 34' fill='none' stroke='url(#dt_wind)' stroke-width='16' stroke-linecap='round' opacity='0.35'/>")
    emit(f, "<path d='M32 144 C78 134 114 96 154 78 C178 68 198 54 222 36' fill='none' stroke='#6ef7df' stroke-width='4' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<path d='M52 174 C98 158 136 122 178 96 C202 82 222 66 238 48' fill='none' stroke='#35c9b0' stroke-width='3' stroke-linecap='round' opacity='0.65'/>")
    # 螺旋风圈（环绕飞匕轴线）
    emit(f, "<ellipse cx='126' cy='96' rx='22' ry='46' transform='rotate(-40 126 96)' fill='none' stroke='#8fffe8' stroke-width='2.6' opacity='0.7'/>")
    emit(f, "<ellipse cx='162' cy='70' rx='15' ry='32' transform='rotate(-40 162 70)' fill='none' stroke='#d4fff7' stroke-width='2.2' opacity='0.8'/>")
    # 左下角甩出的黑皮手套剪影
    emit(f, "<path d='M-6 176 L34 146 L56 144 L76 132 L80 140 L64 152 L74 154 L56 168 L40 174 L14 196 Z' fill='#1f2c36' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<path d='M24 162 L46 150 L58 152' fill='none' stroke='#4d7c7a' stroke-width='2.5' stroke-linecap='round'/>")
    # 飞匕残影（暗青半透明）
    emit(f, "<polygon points='92,124 146,84 160,72 132,104' fill='#28d4b4' opacity='0.35'/>")
    # 飞匕主体：握柄、护手、流线刃身
    emit(f, "<path d='M104 128 L128 108 L136 116 L112 136 Z' fill='#5c3a21' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<circle cx='106' cy='133' r='6' fill='#d4a64a' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<polygon points='124,100 144,120 137,125 119,107' fill='#e6bd60' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='136,108 228,28 152,116 140,115' fill='url(#dt_blade)' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='136,108 228,28 145,103' fill='#ffffff' opacity='0.75'/>")
    emit(f, "<line x1='144' y1='106' x2='202' y2='54' stroke='#2c6b78' stroke-width='2.2' stroke-linecap='round'/>")
    # 刃尖破空十字星芒与火星
    emit(f, "<polygon points='228,28 232,12 236,28 250,24 236,34 242,48 230,36 216,38' fill='#fff8c4' stroke='#0b0f18' stroke-width='1.5' stroke-linejoin='round'/>")
    emit(f, "<circle cx='192' cy='42' r='3.5' fill='#aaffef'/>")
    emit(f, "<circle cx='116' cy='88' r='3' fill='#5ef2d6'/>")
    emit(f, "<circle cx='178' cy='104' r='2.8' fill='#fff2a6'/>")
    svg_close(f)
}

# 2. dark_embrace — 黑暗之拥：一对幽紫阴影巨翼环抱发光灵魂光点
function draw_dark_embrace(    f) {
    f = out_path("dark_embrace")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='de_bg' cx='50%' cy='52%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4a1c6e'/>")
    emit(f, "    <stop offset='50%' stop-color='#1e0c36'/>")
    emit(f, "    <stop offset='100%' stop-color='#090512'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='de_soul' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='35%' stop-color='#9cf8ff'/>")
    emit(f, "    <stop offset='75%' stop-color='#b45cff' stop-opacity='0.65'/>")
    emit(f, "    <stop offset='100%' stop-color='#5a189a' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='de_wing' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#7b3fe4'/>")
    emit(f, "    <stop offset='55%' stop-color='#321459'/>")
    emit(f, "    <stop offset='100%' stop-color='#120821'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#de_bg)'/>")
    # 灵魂散发的大光环
    emit(f, "<circle cx='128' cy='102' r='64' fill='url(#de_soul)'/>")
    emit(f, "<circle cx='128' cy='102' r='44' fill='none' stroke='#c884ff' stroke-width='2' stroke-dasharray='6 6' opacity='0.7'/>")
    # 左翼（张开并向内环抱）
    emit(f, "<path d='M124 166 C66 168 18 134 12 72 C10 46 28 24 54 18 C46 42 54 62 72 72 C60 54 68 34 88 26 C80 50 86 72 104 86 C82 94 74 114 84 134 C94 148 108 156 124 166 Z' fill='url(#de_wing)' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<path d='M26 74 C38 112 68 138 106 150' fill='none' stroke='#a86bff' stroke-width='2.6' stroke-linecap='round'/>")
    emit(f, "<path d='M48 48 C56 84 74 112 102 128' fill='none' stroke='#9154eb' stroke-width='2.2' stroke-linecap='round'/>")
    # 右翼（镜像环抱，微错位更有生命感）
    emit(f, "<path d='M132 166 C190 168 238 134 244 72 C246 46 228 24 202 18 C210 42 202 62 184 72 C196 54 188 34 168 26 C176 50 170 72 152 86 C174 94 182 114 172 134 C162 148 148 156 132 166 Z' fill='url(#de_wing)' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<path d='M230 74 C218 112 188 138 150 150' fill='none' stroke='#a86bff' stroke-width='2.6' stroke-linecap='round'/>")
    emit(f, "<path d='M208 48 C200 84 182 112 154 128' fill='none' stroke='#9154eb' stroke-width='2.2' stroke-linecap='round'/>")
    # 底部环抱交汇的幽暗触羽
    emit(f, "<path d='M78 162 Q128 188 178 162 Q128 172 78 162 Z' fill='#280e47' stroke='#0b0f18' stroke-width='2.8'/>")
    # 中央灵魂光核与升腾魂火
    emit(f, "<path d='M128 60 C142 82 152 98 148 114 C144 128 136 136 128 136 C120 136 112 128 108 114 C104 98 114 82 128 60 Z' fill='#82f4ff' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<path d='M128 74 C136 90 140 102 137 114 C135 122 132 126 128 126 C124 126 121 122 119 114 C116 102 120 90 128 74 Z' fill='#ffffff'/>")
    # 环绕飘浮的灵魂星点
    emit(f, "<circle cx='128' cy='42' r='5' fill='#d6ffff' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='100' cy='62' r='4' fill='#c084ff' stroke='#0b0f18' stroke-width='1.6'/>")
    emit(f, "<circle cx='156' cy='62' r='4' fill='#c084ff' stroke='#0b0f18' stroke-width='1.6'/>")
    emit(f, "<circle cx='106' cy='128' r='3.5' fill='#96f7ff'/>")
    emit(f, "<circle cx='150' cy='128' r='3.5' fill='#96f7ff'/>")
    emit(f, "<polygon points='128,94 132,102 128,110 124,102' fill='#ffffff'/>")
    svg_close(f)
}

# 3. dash — 冲刺：低伏前倾的敏捷刺客剪影疾驰突进，三层残影与破风线
function draw_dash(    f) {
    f = out_path("dash")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='ds_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0a2126'/>")
    emit(f, "    <stop offset='55%' stop-color='#123d38'/>")
    emit(f, "    <stop offset='100%' stop-color='#081417'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='ds_cloak' x1='0%' y1='50%' x2='100%' y2='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#146e5a'/>")
    emit(f, "    <stop offset='100%' stop-color='#48f5b8'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ds_bg)'/>")
    # 地面斜透视线与高速破风横线
    emit(f, "<polygon points='0,164 256,142 256,192 0,192' fill='#0a171c' stroke='#0b0f18' stroke-width='2.5'/>")
    emit(f, "<line x1='8' y1='42' x2='182' y2='42' stroke='#3ef0b5' stroke-width='3' stroke-linecap='round' opacity='0.5'/>")
    emit(f, "<line x1='24' y1='76' x2='238' y2='76' stroke='#8fffda' stroke-width='4.5' stroke-linecap='round' opacity='0.7'/>")
    emit(f, "<line x1='6' y1='116' x2='196' y2='116' stroke='#3ef0b5' stroke-width='3' stroke-linecap='round' opacity='0.55'/>")
    emit(f, "<line x1='38' y1='146' x2='218' y2='146' stroke='#d4fff0' stroke-width='2.5' stroke-linecap='round' opacity='0.6'/>")
    # 残影 1（最远淡青）
    emit(f, "<path d='M32 108 L68 74 L92 84 L74 114 L94 148 L70 150 L54 126 L26 144 Z' fill='#28c796' opacity='0.24'/>")
    # 残影 2（中段翠青）
    emit(f, "<path d='M78 102 L116 66 L142 78 L122 110 L142 146 L116 148 L100 124 L72 142 Z' fill='#42edb4' opacity='0.45'/>")
    # 疾驰刺客主剪影（低伏冲锋 + 猎猎拉直披风 + 前刺短剑）
    emit(f, "<path d='M26 94 Q92 88 158 62 L170 78 Q106 106 44 114 Z' fill='url(#ds_cloak)' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<circle cx='186' cy='62' r='14' fill='#1c2c33' stroke='#0b0f18' stroke-width='3.2'/>")
    emit(f, "<polygon points='192,58 202,59 194,65' fill='#fff380'/>")
    emit(f, "<path d='M138 92 L176 72 L198 86 L168 112 L194 148 L174 152 L148 122 L116 150 L98 142 L134 108 Z' fill='#1a3638' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    # 前伸疾刺利刃
    emit(f, "<polygon points='182,86 248,74 192,98' fill='#e6ffff' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<line x1='190' y1='89' x2='238' y2='78' stroke='#ffffff' stroke-width='2.2'/>")
    # 脚下蹬地碎石与爆发火花
    emit(f, "<polygon points='108,154 118,144 124,158 112,162' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<polygon points='168,156 184,146 190,158 176,164' fill='#64ffd0' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<path d='M218 52 L248 74 L216 100' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'/>")
    svg_close(f)
}

# 4. deadly_poison — 致命毒药：贴着白骨骷髅徽标的翡翠玻璃毒药烧瓶滴落浓毒
function draw_deadly_poison(    f) {
    f = out_path("deadly_poison")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='dp_bg' cx='48%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#1c5222'/>")
    emit(f, "    <stop offset='55%' stop-color='#0e2915'/>")
    emit(f, "    <stop offset='100%' stop-color='#060f09'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='dp_liquid' cx='40%' cy='40%' r='65%'>")
    emit(f, "    <stop offset='0%' stop-color='#d8ff5e'/>")
    emit(f, "    <stop offset='55%' stop-color='#4ce635'/>")
    emit(f, "    <stop offset='100%' stop-color='#117828'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#dp_bg)'/>")
    # 冒腾毒烟云团
    emit(f, "<path d='M168 48 C184 28 214 30 220 52 C236 56 238 80 218 88 C206 94 190 88 186 76 C172 78 160 62 168 48 Z' fill='#5aff47' opacity='0.3'/>")
    emit(f, "<path d='M34 150 C20 132 34 108 54 114 C62 96 86 98 92 116' fill='none' stroke='#6dff4f' stroke-width='6' stroke-linecap='round' opacity='0.35'/>")
    # 倾斜翡翠烧瓶主体（瓶颈指向右上）
    emit(f, "<g transform='rotate(28 122 104)'>")
    # 玻璃瓶外轮廓
    emit(f, "  <path d='M108 26 L136 26 L134 60 C166 72 178 112 162 142 C146 168 98 168 82 142 C66 112 78 72 110 60 Z' fill='#153b28' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>")
    # 瓶口宽唇
    emit(f, "  <rect x='102' y='18' width='40' height='12' rx='5' fill='#74f09d' stroke='#0b0f18' stroke-width='3.2'/>")
    # 瓶内荧光绿剧毒药液
    emit(f, "  <path d='M84 102 Q122 92 160 102 C166 122 158 144 146 154 C128 164 116 164 98 154 C86 144 78 122 84 102 Z' fill='url(#dp_liquid)' stroke='#0b0f18' stroke-width='2.5'/>")
    # 玻璃反光弧线
    emit(f, "  <path d='M88 94 C90 78 100 68 112 64' fill='none' stroke='#d9ffe6' stroke-width='4' stroke-linecap='round' opacity='0.8'/>")
    # 白色羊皮纸标签与白骨骷髅徽标
    emit(f, "  <rect x='98' y='96' width='48' height='46' rx='6' fill='#f5ebd0' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "  <circle cx='122' cy='113' r='11' fill='#ffffff' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "  <rect x='115' y='121' width='14' height='8' rx='2' fill='#ffffff' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "  <circle cx='118' cy='112' r='2.8' fill='#0b0f18'/>")
    emit(f, "  <circle cx='126' cy='112' r='2.8' fill='#0b0f18'/>")
    emit(f, "  <line x1='106' y1='134' x2='138' y2='126' stroke='#0b0f18' stroke-width='2.6' stroke-linecap='round'/>")
    emit(f, "  <line x1='106' y1='126' x2='138' y2='134' stroke='#0b0f18' stroke-width='2.6' stroke-linecap='round'/>")
    emit(f, "</g>")
    # 瓶口滴落的粘稠荧光毒滴与溅起毒泡
    emit(f, "<path d='M168 38 C178 46 190 64 188 80 C186 92 174 96 168 88 C162 78 168 58 168 38 Z' fill='#b6ff3b' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<path d='M188 106 C196 120 202 132 194 142 C186 150 176 144 176 134 C176 124 182 116 188 106 Z' fill='#a0ff2e' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<ellipse cx='188' cy='168' rx='36' ry='10' fill='#76ff33' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<circle cx='174' cy='164' r='5' fill='#e6ff8a' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='206' cy='162' r='4' fill='#c4ff5e' stroke='#0b0f18' stroke-width='2'/>")
    svg_close(f)
}

# 5. defend_silent — 防御：静默猎手翠绿镶银蛇鳞鸢盾与青光涟漪
function draw_defend_silent(    f) {
    f = out_path("defend_silent")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='df_bg' cx='50%' cy='48%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#194f49'/>")
    emit(f, "    <stop offset='60%' stop-color='#0c2628'/>")
    emit(f, "    <stop offset='100%' stop-color='#061014'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='df_shield' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#3ee6a8'/>")
    emit(f, "    <stop offset='50%' stop-color='#188a68'/>")
    emit(f, "    <stop offset='100%' stop-color='#0d473a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='df_rim' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#f0fbff'/>")
    emit(f, "    <stop offset='50%' stop-color='#9bc4cf'/>")
    emit(f, "    <stop offset='100%' stop-color='#4a6d78'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#df_bg)'/>")
    # 防御青光护盾涟漪环
    emit(f, "<ellipse cx='128' cy='96' rx='98' ry='74' fill='none' stroke='#48f5c7' stroke-width='2.5' opacity='0.35'/>")
    emit(f, "<ellipse cx='128' cy='96' rx='78' ry='58' fill='none' stroke='#85ffe0' stroke-width='3' opacity='0.55'/>")
    # 静默猎手修长镶银鸢盾外框
    emit(f, "<path d='M128 16 L186 38 C184 96 168 144 128 178 C88 144 72 96 70 38 Z' fill='url(#df_rim)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>")
    # 盾芯翠绿面板
    emit(f, "<path d='M128 28 L174 46 C172 96 158 136 128 164 C98 136 84 96 82 46 Z' fill='url(#df_shield)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    # 中轴脊骨与蛇鳞浮雕纹
    emit(f, "<line x1='128' y1='28' x2='128' y2='164' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<path d='M92 64 Q110 78 128 64 Q146 78 164 64' fill='none' stroke='#78ffd4' stroke-width='2.8' stroke-linecap='round'/>")
    emit(f, "<path d='M96 92 Q112 106 128 92 Q144 106 160 92' fill='none' stroke='#78ffd4' stroke-width='2.8' stroke-linecap='round'/>")
    emit(f, "<path d='M104 120 Q116 132 128 120 Q140 132 152 120' fill='none' stroke='#78ffd4' stroke-width='2.6' stroke-linecap='round'/>")
    # 中央菱形翡翠核心
    emit(f, "<polygon points='128,68 144,94 128,120 112,94' fill='#b6ffea' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='128,76 136,94 128,110 120,94' fill='#ffffff'/>")
    # 四颗银铆钉
    emit(f, "<circle cx='80' cy='44' r='4' fill='#e6f7ff' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='176' cy='44' r='4' fill='#e6f7ff' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='128' cy='22' r='4.5' fill='#fff2a8' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='128' cy='168' r='4' fill='#e6f7ff' stroke='#0b0f18' stroke-width='2'/>")
    # 斜向镜面高光带
    emit(f, "<polygon points='92,48 114,40 100,118 86,102' fill='#ffffff' opacity='0.24'/>")
    svg_close(f)
}

# 6. deflect — 偏折：赤红羽箭撞击轻巧银青臂盾呈 V 字锐角弹飞迸火花
function draw_deflect(    f) {
    f = out_path("deflect")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='dl_bg' cx='56%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#274c5e'/>")
    emit(f, "    <stop offset='55%' stop-color='#122430'/>")
    emit(f, "    <stop offset='100%' stop-color='#080f17'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='dl_buckler' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#e6fbff'/>")
    emit(f, "    <stop offset='50%' stop-color='#6bc7db'/>")
    emit(f, "    <stop offset='100%' stop-color='#255c6e'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#dl_bg)'/>")
    # 撞击瞬间青白闪光晕
    emit(f, "<circle cx='144' cy='96' r='54' fill='#ffe270' opacity='0.22'/>")
    # 斜置圆弧银青小臂盾（位于右侧格挡姿态）
    emit(f, "<path d='M162 24 C202 52 206 138 164 170 L142 156 C168 126 168 66 142 38 Z' fill='url(#dl_buckler)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<path d='M156 36 C188 62 190 130 158 158' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<ellipse cx='178' cy='96' rx='10' ry='22' fill='#ffd166' stroke='#0b0f18' stroke-width='2.8'/>")
    # 来袭方向箭矢虚影轨迹（从左上飞向撞击点）
    emit(f, "<line x1='16' y1='42' x2='140' y2='94' stroke='#ff5757' stroke-width='6' stroke-linecap='round' stroke-dasharray='12 8' opacity='0.75'/>")
    emit(f, "<line x1='24' y1='34' x2='130' y2='82' stroke='#ff9e7d' stroke-width='2.2' stroke-linecap='round' opacity='0.65'/>")
    # 偏折弹飞出的实心赤红羽箭（朝左下弹射）
    emit(f, "<line x1='144' y1='96' x2='30' y2='158' stroke='#ffcf87' stroke-width='5' stroke-linecap='round'/>")
    emit(f, "<line x1='144' y1='96' x2='30' y2='158' stroke='#0b0f18' stroke-width='8.5' stroke-linecap='round' opacity='0.35'/>")
    emit(f, "<line x1='144' y1='96' x2='30' y2='158' stroke='#d94e34' stroke-width='4.5' stroke-linecap='round'/>")
    # 箭镞（朝左下尖端）
    emit(f, "<polygon points='20,164 46,138 42,152 54,158' fill='#eef7ff' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    # 箭尾猩红羽翼（靠近撞击反弹点）
    emit(f, "<polygon points='118,110 138,94 128,118' fill='#ff3b4e' stroke='#0b0f18' stroke-width='2.4' stroke-linejoin='round'/>")
    emit(f, "<polygon points='108,116 124,102 124,126' fill='#ff6b6b' stroke='#0b0f18' stroke-width='2.4' stroke-linejoin='round'/>")
    # 撞击爆开的璀璨金白尖刺火花
    emit(f, "<polygon points='148,96 128,74 146,84 156,56 156,84 182,78 160,96 180,118 154,106 148,134 142,106 118,112' fill='#fff275' stroke='#0b0f18' stroke-width='2.4' stroke-linejoin='round'/>")
    emit(f, "<circle cx='149' cy='96' r='8' fill='#ffffff'/>")
    emit(f, "<circle cx='104' cy='62' r='4' fill='#ffdf73'/>")
    emit(f, "<circle cx='106' cy='144' r='4.5' fill='#85f2ff'/>")
    emit(f, "<circle cx='198' cy='52' r='3.5' fill='#fff6a6'/>")
    svg_close(f)
}

# 7. demon_form — 恶魔形态：黑红双角恶魔剪影张开熔岩火翼、胸口燃起炽白魔核
function draw_demon_form(    f) {
    f = out_path("demon_form")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='dm_bg' cx='50%' cy='55%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#7a1118'/>")
    emit(f, "    <stop offset='55%' stop-color='#2e070e'/>")
    emit(f, "    <stop offset='100%' stop-color='#0a0308'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='dm_wing' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffae2b'/>")
    emit(f, "    <stop offset='45%' stop-color='#ff331f'/>")
    emit(f, "    <stop offset='100%' stop-color='#5e0914'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <radialGradient id='dm_core' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='40%' stop-color='#fff176'/>")
    emit(f, "    <stop offset='85%' stop-color='#ff5722'/>")
    emit(f, "    <stop offset='100%' stop-color='#b71c1c' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#dm_bg)'/>")
    # 升腾熔岩火浪背景
    emit(f, "<path d='M0 192 Q64 140 128 158 Q192 140 256 192 Z' fill='#ff4500' opacity='0.3'/>")
    # 左熔岩蝠翼
    emit(f, "<path d='M98 118 L24 38 L10 92 L38 86 L24 134 L62 122 L66 158 L104 140 Z' fill='url(#dm_wing)' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<path d='M96 116 L24 38 M88 126 L38 86 M94 136 L62 122' fill='none' stroke='#0b0f18' stroke-width='3'/>")
    # 右熔岩蝠翼
    emit(f, "<path d='M158 118 L232 38 L246 92 L218 86 L232 134 L194 122 L190 158 L152 140 Z' fill='url(#dm_wing)' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<path d='M160 116 L232 38 M168 126 L218 86 M162 136 L194 122' fill='none' stroke='#0b0f18' stroke-width='3'/>")
    # 恶魔伟岸身躯与肩甲轮廓
    emit(f, "<path d='M84 192 L76 114 L98 92 L158 92 L180 114 L172 192 Z' fill='#1f0c14' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    # 恶魔头部与霸气弯曲双角
    emit(f, "<path d='M104 68 C82 54 74 30 92 14 C88 32 98 44 114 52 Z' fill='#ff5233' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<path d='M152 68 C174 54 182 30 164 14 C168 32 158 44 142 52 Z' fill='#ff5233' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<path d='M104 58 L128 46 L152 58 L146 94 L128 104 L110 94 Z' fill='#2b0d17' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    # 炽黄恶魔双眼
    emit(f, "<polygon points='110,72 123,77 113,82' fill='#fff25c'/>")
    emit(f, "<polygon points='146,72 133,77 143,82' fill='#fff25c'/>")
    # 胸口撕裂熔岩纹与炽白魔核
    emit(f, "<circle cx='128' cy='138' r='34' fill='url(#dm_core)'/>")
    emit(f, "<polygon points='128,112 144,138 128,166 112,138' fill='#ffdf5e' stroke='#0b0f18' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='128,122 136,138 128,154 120,138' fill='#ffffff'/>")
    emit(f, "<path d='M94 120 L114 132 M162 120 L142 132 M98 158 L114 146 M158 158 L142 146' fill='none' stroke='#ff7b29' stroke-width='2.8' stroke-linecap='round'/>")
    # 飘散火星
    emit(f, "<circle cx='58' cy='40' r='3.5' fill='#ffd15c'/>")
    emit(f, "<circle cx='198' cy='40' r='3.5' fill='#ffd15c'/>")
    emit(f, "<circle cx='128' cy='26' r='3' fill='#ff8243'/>")
    svg_close(f)
}

# 8. dismantle — 拆卸：锯齿破甲短刃撬裂重型铁甲、铆钉与钢板炸飞四散
function draw_dismantle(    f) {
    f = out_path("dismantle")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='di_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4a261c'/>")
    emit(f, "    <stop offset='55%' stop-color='#211316'/>")
    emit(f, "    <stop offset='100%' stop-color='#0a080d'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='di_steel' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#d6e2eb'/>")
    emit(f, "    <stop offset='55%' stop-color='#6e8291'/>")
    emit(f, "    <stop offset='100%' stop-color='#2d3942'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#di_bg)'/>")
    # 裂开爆裂光效底纹
    emit(f, "<polygon points='128,44 146,84 188,78 156,108 176,146 134,126 102,158 106,114 68,94 110,86' fill='#ff9a3c' opacity='0.45'/>")
    # 左侧被撬开的厚重铁甲块
    emit(f, "<polygon points='34,54 114,42 104,96 116,148 48,158 26,108' fill='url(#di_steel)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<circle cx='50' cy='72' r='4.5' fill='#b8c9d6' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='58' cy='138' r='4.5' fill='#b8c9d6' stroke='#0b0f18' stroke-width='2'/>")
    # 右侧被崩飞翘起的装甲板
    emit(f, "<polygon points='150,48 220,66 226,126 168,154 144,104' fill='url(#di_steel)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<circle cx='204' cy='82' r='4.5' fill='#b8c9d6' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='202' cy='124' r='4.5' fill='#b8c9d6' stroke='#0b0f18' stroke-width='2'/>")
    # 崩断的钢板碎块与飞散螺栓齿轮
    emit(f, "<polygon points='140,16 166,24 156,42 132,34' fill='#9bb0bf' stroke='#0b0f18' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='108,162 134,154 142,174 114,178' fill='#7b909e' stroke='#0b0f18' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<circle cx='186' cy='34' r='6' fill='#ffd166' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<circle cx='80' cy='168' r='5' fill='#ffd166' stroke='#0b0f18' stroke-width='2.2'/>")
    # 中央强行切入的锯齿破甲短刃（从右上斜插劈开中缝）
    emit(f, "<path d='M196 18 L216 32 L192 60 L174 46 Z' fill='#8a2d2d' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='166,40 198,64 190,72 158,48' fill='#f2b84b' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<path d='M168 58 L184 70 L118 144 L98 150 L108 128 L120 120 L118 108 L132 100 L132 88 L146 80 L148 70 Z' fill='#f2fbff' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    # 金属崩裂炽亮火花线条
    emit(f, "<path d='M124 98 L108 74 M136 106 L166 102 M122 114 L92 118 M132 86 L138 56' fill='none' stroke='#fff275' stroke-width='3.2' stroke-linecap='round'/>")
    emit(f, "<circle cx='130' cy='102' r='7' fill='#ffffff'/>")
    svg_close(f)
}

# 9. dodge_and_roll — 闪躲翻滚：敏捷身影卷身翻滚成螺旋残影圆弧，上方利爪斩空
function draw_dodge_and_roll(    f) {
    f = out_path("dodge_and_roll")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='dr_bg' cx='48%' cy='60%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#194a44'/>")
    emit(f, "    <stop offset='55%' stop-color='#0d232b'/>")
    emit(f, "    <stop offset='100%' stop-color='#060e14'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='dr_claw' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ff4757' stop-opacity='0.2'/>")
    emit(f, "    <stop offset='55%' stop-color='#ff3838'/>")
    emit(f, "    <stop offset='100%' stop-color='#ffd07f'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#dr_bg)'/>")
    # 地面弧线
    emit(f, "<path d='M0 166 Q128 156 256 166 L256 192 L0 192 Z' fill='#0a151c' stroke='#0b0f18' stroke-width='2.5'/>")
    # 上方挥空的凌厉三道赤红巨爪斩痕
    emit(f, "<path d='M22 30 Q126 14 234 52 Q132 34 26 44 Z' fill='url(#dr_claw)' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<path d='M16 56 Q128 38 242 78 Q134 58 22 70 Z' fill='url(#dr_claw)' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<path d='M32 82 Q134 68 228 102 Q136 86 38 94 Z' fill='url(#dr_claw)' opacity='0.8'/>")
    # 地面翻滚的高速螺旋翠青风圈残影
    emit(f, "<path d='M78 156 C52 134 62 94 98 84 C138 74 176 96 174 132 C172 156 146 168 118 162' fill='none' stroke='#3bf0b8' stroke-width='12' stroke-linecap='round' opacity='0.45'/>")
    emit(f, "<path d='M86 148 C68 128 78 98 108 92 C140 86 164 106 160 134' fill='none' stroke='#a8ffe3' stroke-width='4' stroke-linecap='round'/>")
    # 卷身团滚中的刺客剪影
    emit(f, "<path d='M92 138 C86 112 110 92 138 98 C158 102 162 128 144 146 C132 156 108 154 98 142 Z' fill='#183c38' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<path d='M104 128 C108 112 124 106 138 112 C146 116 146 130 136 138' fill='none' stroke='#5ef5c8' stroke-width='3.2' stroke-linecap='round'/>")
    emit(f, "<circle cx='144' cy='116' r='10' fill='#22524c' stroke='#0b0f18' stroke-width='3'/>")
    # 翻滚甩开的翠绿围巾尾带
    emit(f, "<path d='M90 128 Q56 122 32 146 Q62 144 88 142 Z' fill='#32d9a4' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    # 地面滚起的烟尘团与闪烁火花
    emit(f, "<circle cx='66' cy='162' r='11' fill='#669996' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<circle cx='82' cy='166' r='8' fill='#8cbdb9' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<circle cx='184' cy='158' r='9' fill='#669996' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<polygon points='228,60 238,54 234,66 244,72 232,72 226,82 224,70 214,66' fill='#ffe680'/>")
    svg_close(f)
}

# 10. dominate — 主宰：黑金尖刺铁手套凌空压下，垂落猩红支配锁链镇压裂石王冠
function draw_dominate(    f) {
    f = out_path("dominate")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='do_bg' cx='50%' cy='36%' r='75%'>")
    emit(f, "    <stop offset='0%' stop-color='#661224'/>")
    emit(f, "    <stop offset='55%' stop-color='#260814'/>")
    emit(f, "    <stop offset='100%' stop-color='#09030a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='do_gauntlet' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#5b6475'/>")
    emit(f, "    <stop offset='55%' stop-color='#252a36'/>")
    emit(f, "    <stop offset='100%' stop-color='#10121a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#do_bg)'/>")
    # 威压红光放射线
    emit(f, "<polygon points='128,84 24,188 74,188' fill='#ff2a4b' opacity='0.18'/>")
    emit(f, "<polygon points='128,84 182,188 232,188' fill='#ff2a4b' opacity='0.18'/>")
    emit(f, "<circle cx='128' cy='90' r='56' fill='#ff2e4c' opacity='0.2'/>")
    # 底部被重压碎裂的金色王冠
    emit(f, "<polygon points='66,174 56,138 88,154 114,132 126,158 148,136 172,154 200,138 190,174' fill='#d99f2b' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<path d='M124 140 L118 160 L132 174' fill='none' stroke='#0b0f18' stroke-width='3.4' stroke-linecap='round'/>")
    # 四条炽亮猩红支配锁链从铁掌垂下捆锁王冠
    emit(f, "<path d='M86 86 Q66 118 76 150' fill='none' stroke='#ff3859' stroke-width='5' stroke-dasharray='8 4' stroke-linecap='round'/>")
    emit(f, "<path d='M114 96 Q106 126 112 156' fill='none' stroke='#ff6b81' stroke-width='5' stroke-dasharray='8 4' stroke-linecap='round'/>")
    emit(f, "<path d='M142 96 Q150 126 144 156' fill='none' stroke='#ff6b81' stroke-width='5' stroke-dasharray='8 4' stroke-linecap='round'/>")
    emit(f, "<path d='M170 86 Q190 118 180 150' fill='none' stroke='#ff3859' stroke-width='5' stroke-dasharray='8 4' stroke-linecap='round'/>")
    # 上方凌空压下的黑金尖刺铁手套巨掌
    emit(f, "<path d='M92 0 L164 0 L168 38 L194 64 L184 92 L166 78 L162 106 L142 108 L138 82 L128 112 L110 108 L112 80 L94 102 L76 92 L84 62 L62 76 L58 52 L88 34 Z' fill='url(#do_gauntlet)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    # 手背镶金护腕与尖刺
    emit(f, "<rect x='88' y='24' width='80' height='16' rx='4' fill='#f0b943' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<polygon points='102,48 110,36 118,48' fill='#ffd86b' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<polygon points='120,48 128,34 136,48' fill='#ffd86b' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<polygon points='138,48 146,36 154,48' fill='#ffd86b' stroke='#0b0f18' stroke-width='2.4'/>")
    # 掌心支配之眼宝石
    emit(f, "<polygon points='128,56 142,68 128,80 114,68' fill='#ff2a4b' stroke='#0b0f18' stroke-width='2.6'/>")
    emit(f, "<circle cx='128' cy='68' r='4.5' fill='#fff0a6'/>")
    svg_close(f)
}

# 11. drum_of_battle — 战鼓：镶金铜钉战鼓 + 交叉敲击震出音波的双木鼓槌
function draw_drum_of_battle(    f) {
    f = out_path("drum_of_battle")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='db_bg' cx='50%' cy='48%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#732714'/>")
    emit(f, "    <stop offset='55%' stop-color='#33100c'/>")
    emit(f, "    <stop offset='100%' stop-color='#120608'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='db_body' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#7a1219'/>")
    emit(f, "    <stop offset='50%' stop-color='#d92929'/>")
    emit(f, "    <stop offset='100%' stop-color='#5e0c13'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <radialGradient id='db_skin' cx='50%' cy='45%' r='55%'>")
    emit(f, "    <stop offset='0%' stop-color='#fff6d9'/>")
    emit(f, "    <stop offset='75%' stop-color='#e6c387'/>")
    emit(f, "    <stop offset='100%' stop-color='#b88b4a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#db_bg)'/>")
    # 震荡扩散的炽亮金色战意音波环
    emit(f, "<ellipse cx='128' cy='84' rx='112' ry='62' fill='none' stroke='#ff9e2c' stroke-width='3' opacity='0.45'/>")
    emit(f, "<ellipse cx='128' cy='84' rx='90' ry='48' fill='none' stroke='#ffd452' stroke-width='3.5' opacity='0.7'/>")
    emit(f, "<ellipse cx='128' cy='84' rx='68' ry='34' fill='none' stroke='#fff3a8' stroke-width='2.8' opacity='0.85'/>")
    # 战鼓鼓身（带透视的浑厚圆柱红漆大鼓）
    emit(f, "<path d='M52 88 C52 142 84 174 128 174 C172 174 204 142 204 88 L204 116 C204 156 172 182 128 182 C84 182 52 156 52 116 Z' fill='#5c0e14' stroke='#0b0f18' stroke-width='3.6'/>")
    emit(f, "<path d='M52 84 L52 132 C52 162 86 178 128 178 C170 178 204 162 204 132 L204 84 Z' fill='url(#db_body)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    # 鼓身金色交叉绑带纹
    emit(f, "<path d='M62 108 L86 154 L112 116 L128 164 L144 116 L170 154 L194 108' fill='none' stroke='#f2b84b' stroke-width='3.5' stroke-linejoin='round'/>")
    # 鼓面（牛皮色椭圆形 + 金边铆钉）
    emit(f, "<ellipse cx='128' cy='84' rx='76' ry='36' fill='#f0b643' stroke='#0b0f18' stroke-width='3.6'/>")
    emit(f, "<ellipse cx='128' cy='84' rx='66' ry='29' fill='url(#db_skin)' stroke='#0b0f18' stroke-width='2.8'/>")
    # 鼓面铜钉排布
    emit(f, "<circle cx='66' cy='84' r='3.5' fill='#fff2a8' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='88' cy='62' r='3.5' fill='#fff2a8' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='128' cy='54' r='3.5' fill='#fff2a8' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='168' cy='62' r='3.5' fill='#fff2a8' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='190' cy='84' r='3.5' fill='#fff2a8' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='88' cy='106' r='3.5' fill='#fff2a8' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='128' cy='114' r='3.5' fill='#fff2a8' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='168' cy='106' r='3.5' fill='#fff2a8' stroke='#0b0f18' stroke-width='1.8'/>")
    # 双木鼓槌交叉重击鼓心
    emit(f, "<line x1='40' y1='18' x2='122' y2='82' stroke='#0b0f18' stroke-width='11' stroke-linecap='round'/>")
    emit(f, "<line x1='40' y1='18' x2='122' y2='82' stroke='#c98a4b' stroke-width='6' stroke-linecap='round'/>")
    emit(f, "<circle cx='120' cy='82' r='9' fill='#ffdf6b' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<line x1='216' y1='18' x2='134' y2='82' stroke='#0b0f18' stroke-width='11' stroke-linecap='round'/>")
    emit(f, "<line x1='216' y1='18' x2='134' y2='82' stroke='#c98a4b' stroke-width='6' stroke-linecap='round'/>")
    emit(f, "<circle cx='136' cy='82' r='9' fill='#ffdf6b' stroke='#0b0f18' stroke-width='2.8'/>")
    # 鼓心撞击星爆冲击
    emit(f, "<polygon points='128,62 134,76 148,74 136,84 144,96 128,88 112,96 120,84 108,74 122,76' fill='#ffffff' stroke='#ff7b00' stroke-width='2'/>")
    svg_close(f)
}

# 12. echoing_slash — 回响斩击：凌厉青银弯月刀光叠加三层渐变青紫回响重影斩痕
function draw_echoing_slash(    f) {
    f = out_path("echoing_slash")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='es_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e3d59'/>")
    emit(f, "    <stop offset='55%' stop-color='#101c33'/>")
    emit(f, "    <stop offset='100%' stop-color='#070a17'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='es_main' x1='0%' y1='100%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#30e8ff'/>")
    emit(f, "    <stop offset='50%' stop-color='#d6ffff'/>")
    emit(f, "    <stop offset='100%' stop-color='#ffffff'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#es_bg)'/>")
    # 第三层远距回响重影（幽紫半透明）
    emit(f, "<path d='M16 146 C62 72 128 24 214 14 C150 56 96 106 54 166 Z' fill='#8c52ff' opacity='0.35' stroke='#0b0f18' stroke-width='2'/>")
    # 第二层中距回响重影（亮青蓝）
    emit(f, "<path d='M36 164 C84 92 146 46 232 34 C168 76 116 124 74 180 Z' fill='#38b6ff' opacity='0.6' stroke='#0b0f18' stroke-width='2.6'/>")
    # 第一层核心实斩（炽亮青白弯月大弧光）
    emit(f, "<path d='M60 182 C108 112 168 68 246 56 C188 102 140 144 98 188 Z' fill='url(#es_main)' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    # 回响声波涟漪同心弧
    emit(f, "<path d='M18 96 Q74 44 156 18' fill='none' stroke='#a87bff' stroke-width='2.5' stroke-dasharray='8 6' opacity='0.75'/>")
    emit(f, "<path d='M118 180 Q180 148 242 98' fill='none' stroke='#6bf2ff' stroke-width='3' stroke-dasharray='10 6' opacity='0.8'/>")
    # 斩击路径上裂开的空间碎光片
    emit(f, "<polygon points='118,98 134,88 128,108' fill='#ffffff' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<polygon points='166,70 186,62 174,82' fill='#b0f7ff' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<polygon points='84,132 100,124 94,142' fill='#c6a3ff' stroke='#0b0f18' stroke-width='2'/>")
    # 斩击源头挥刀的短剑剑柄与弧刃尖端
    emit(f, "<path d='M18 176 L50 156 L58 166 L26 186 Z' fill='#3b4f66' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='46,148 68,172 60,178 40,154' fill='#ffd166' stroke='#0b0f18' stroke-width='2.8'/>")
    # 主斩尖端锋芒四射星光
    emit(f, "<polygon points='236,58 242,40 246,56 254,54 246,64 250,78 240,66 226,70' fill='#ffffff' stroke='#0b0f18' stroke-width='1.5'/>")
    emit(f, "<circle cx='144' cy='52' r='4' fill='#d6b8ff'/>")
    emit(f, "<circle cx='196' cy='112' r='4.5' fill='#8cf7ff'/>")
    emit(f, "<circle cx='72' cy='96' r='3.5' fill='#ffffff'/>")
    svg_close(f)
}

# 13. envenom — 涂毒：细长毒液滴管沿寒光弯刀刃面滴涂，蔓延锯齿荧光毒膜
function draw_envenom(    f) {
    f = out_path("envenom")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ev_bg' cx='52%' cy='55%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#234f21'/>")
    emit(f, "    <stop offset='55%' stop-color='#112618'/>")
    emit(f, "    <stop offset='100%' stop-color='#060d0b'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='ev_blade' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#8aa3b0'/>")
    emit(f, "    <stop offset='60%' stop-color='#e6f5fa'/>")
    emit(f, "    <stop offset='100%' stop-color='#b5ccd6'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='ev_ooze' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ddff47'/>")
    emit(f, "    <stop offset='60%' stop-color='#47e639'/>")
    emit(f, "    <stop offset='100%' stop-color='#0e8528'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ev_bg)'/>")
    # 挥发毒雾背光晕
    emit(f, "<ellipse cx='146' cy='118' rx='92' ry='44' fill='#5eff3b' opacity='0.18'/>")
    # 横置弯刃长剑（从左下向右上方微扬）
    emit(f, "<path d='M16 146 L52 138 L58 152 L22 160 Z' fill='#4a2f21' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='46,126 64,162 54,166 38,130' fill='#e6b84c' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<path d='M56 134 C118 124 182 106 242 82 C216 122 152 146 62 152 Z' fill='url(#ev_blade)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<path d='M68 140 C124 132 178 116 226 94' fill='none' stroke='#ffffff' stroke-width='2.4' opacity='0.8'/>")
    # 沿刀锋缠绕蔓延的发光酸绿毒液涂层与挂滴
    emit(f, "<path d='M92 128 C126 124 156 112 192 100 C206 96 220 90 236 84 C216 108 192 124 176 128 C174 146 164 148 162 132 C146 138 134 140 128 158 C120 158 118 142 108 142 C96 142 86 134 92 128 Z' fill='url(#ev_ooze)' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    # 上方倾斜的毒牙玻璃管（正往刀刃上倾倒毒液）
    emit(f, "<g transform='rotate(-38 126 44)'>")
    emit(f, "  <rect x='110' y='12' width='26' height='58' rx='10' fill='#1a4733' stroke='#0b0f18' stroke-width='3.4'/>")
    emit(f, "  <path d='M114 38 L132 38 L132 62 C132 66 114 66 114 62 Z' fill='#9eff3b'/>")
    emit(f, "  <rect x='106' y='6' width='34' height='10' rx='4' fill='#9e6b43' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "  <line x1='116' y1='22' x2='116' y2='54' stroke='#d9ffe6' stroke-width='3' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "</g>")
    # 下坠的连串毒液滴流
    emit(f, "<path d='M140 70 C148 82 152 94 144 102 C136 108 128 100 132 88 C134 80 138 74 140 70 Z' fill='#c8ff47' stroke='#0b0f18' stroke-width='2.6'/>")
    emit(f, "<path d='M168 154 C174 164 176 172 168 176 C160 178 158 170 162 162 Z' fill='#8cff3b' stroke='#0b0f18' stroke-width='2.4'/>")
    # 毒气气泡点缀
    emit(f, "<circle cx='188' cy='76' r='5' fill='#d6ff66' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='210' cy='62' r='3.5' fill='#8cff4d'/>")
    emit(f, "<circle cx='96' cy='102' r='4' fill='#b4ff59'/>")
    svg_close(f)
}

# 14. escape_plan — 逃脱计划：铁钩抓索抛向高墙月影 + 炸开的白色烟雾弹
function draw_escape_plan(    f) {
    f = out_path("escape_plan")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='ep_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0e213d'/>")
    emit(f, "    <stop offset='65%' stop-color='#19354f'/>")
    emit(f, "    <stop offset='100%' stop-color='#0a1421'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <radialGradient id='ep_smoke' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='65%' stop-color='#d2e3eb'/>")
    emit(f, "    <stop offset='100%' stop-color='#7b97a8'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ep_bg)'/>")
    # 夜空金色弯月与繁星
    emit(f, "<path d='M52 24 C36 30 30 50 40 66 C50 82 72 84 86 72 C68 74 54 62 52 46 C50 36 52 28 52 24 Z' fill='#ffe985' stroke='#0b0f18' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<circle cx='106' cy='26' r='2.5' fill='#fff6bf'/>")
    emit(f, "<circle cx='144' cy='20' r='2' fill='#c4e9ff'/>")
    # 右侧高耸城墙垛口剪影
    emit(f, "<path d='M168 192 L168 48 L188 48 L188 64 L208 64 L208 48 L228 48 L228 64 L244 64 L244 48 L256 48 L256 192 Z' fill='#1a2636' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<line x1='174' y1='90' x2='250' y2='90' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<line x1='174' y1='124' x2='250' y2='124' stroke='#0b0f18' stroke-width='2.2'/>")
    # 抛出的坚韧抓索长绳（从左下烟雾中弧线甩至城墙垛口）
    emit(f, "<path d='M78 142 Q122 88 184 56' fill='none' stroke='#0b0f18' stroke-width='7' stroke-linecap='round'/>")
    emit(f, "<path d='M78 142 Q122 88 184 56' fill='none' stroke='#e6b86a' stroke-width='3.4' stroke-linecap='round' stroke-dasharray='6 3'/>")
    # 咬住城墙垛口的三爪铁飞虎抓钩
    emit(f, "<path d='M182 56 L196 36 C206 34 214 42 208 54 L196 48' fill='none' stroke='#d9f0ff' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/>")
    emit(f, "<path d='M182 56 L204 54 C216 58 216 70 202 74 L194 64' fill='none' stroke='#9cc0d6' stroke-width='4.5' stroke-linecap='round' stroke-linejoin='round'/>")
    emit(f, "<circle cx='182' cy='56' r='6' fill='#ffd166' stroke='#0b0f18' stroke-width='2.6'/>")
    # 撞击城墙迸出的清脆火星
    emit(f, "<polygon points='198,28 202,20 206,28 214,26 208,34 214,42 204,36 196,42' fill='#fff275'/>")
    # 左下角猛烈炸开的浓白烟雾弹云团
    emit(f, "<circle cx='46' cy='158' r='28' fill='url(#ep_smoke)' stroke='#0b0f18' stroke-width='3.2'/>")
    emit(f, "<circle cx='88' cy='162' r='34' fill='url(#ep_smoke)' stroke='#0b0f18' stroke-width='3.2'/>")
    emit(f, "<circle cx='126' cy='168' r='24' fill='url(#ep_smoke)' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<circle cx='70' cy='132' r='24' fill='url(#ep_smoke)' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<circle cx='106' cy='140' r='18' fill='#ffffff' stroke='#0b0f18' stroke-width='2.6'/>")
    # 烟雾弹金属球壳与炸开闪光
    emit(f, "<circle cx='86' cy='156' r='10' fill='#384d5e' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<path d='M52 122 L34 106 M96 112 L100 94 M124 128 L142 118' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round'/>")
    svg_close(f)
}

# 15. evil_eye — 邪眼：暗红血丝裂空睁开的竖瞳诅咒魔眼
function draw_evil_eye(    f) {
    f = out_path("evil_eye")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ee_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#541046'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e0726'/>")
    emit(f, "    <stop offset='100%' stop-color='#08030d'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='ee_iris' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#fff570'/>")
    emit(f, "    <stop offset='55%' stop-color='#ff3b1f'/>")
    emit(f, "    <stop offset='100%' stop-color='#7a0818'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ee_bg)'/>")
    # 虚空裂纹与诅咒符文射线
    emit(f, "<polygon points='128,96 0,24 22,0' fill='#b829ff' opacity='0.2'/>")
    emit(f, "<polygon points='128,96 256,24 234,0' fill='#b829ff' opacity='0.2'/>")
    emit(f, "<polygon points='128,96 0,168 22,192' fill='#ff2957' opacity='0.2'/>")
    emit(f, "<polygon points='128,96 256,168 234,192' fill='#ff2957' opacity='0.2'/>")
    emit(f, "<path d='M12 96 L40 84 M244 96 L216 108 M128 12 L128 32 M128 180 L128 160' fill='none' stroke='#d946ef' stroke-width='3' stroke-linecap='round'/>")
    # 漆黑紫红裂空眼眶外缘
    emit(f, "<path d='M18 96 Q128 18 238 96 Q128 174 18 96 Z' fill='#380b29' stroke='#0b0f18' stroke-width='4.5' stroke-linejoin='round'/>")
    # 苍白发黄布满血丝的眼白
    emit(f, "<path d='M34 96 Q128 32 222 96 Q128 160 34 96 Z' fill='#fcebc5' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    # 暗红诡异血丝
    emit(f, "<path d='M44 96 L68 88 L80 94 M56 106 L78 104 L90 112 M212 96 L186 90 L174 96 M198 84 L178 80 M196 110 L174 106' fill='none' stroke='#d91e36' stroke-width='2.4' stroke-linecap='round'/>")
    # 炽红金边虹膜
    emit(f, "<circle cx='128' cy='96' r='38' fill='url(#ee_iris)' stroke='#0b0f18' stroke-width='3.4'/>")
    emit(f, "<circle cx='128' cy='96' r='28' fill='none' stroke='#ffdd59' stroke-width='2.2' stroke-dasharray='5 4'/>")
    # 漆黑锋利恶魔竖瞳
    emit(f, "<path d='M128 60 C138 78 138 114 128 132 C118 114 118 78 128 60 Z' fill='#09050f' stroke='#ffe666' stroke-width='2'/>")
    # 魔眼双高光反光点
    emit(f, "<circle cx='114' cy='82' r='6.5' fill='#ffffff'/>")
    emit(f, "<circle cx='140' cy='108' r='3.5' fill='#fff2a8'/>")
    # 上下眼睑邪异尖刺睫毛/咒纹
    emit(f, "<path d='M70 50 L60 30 M100 38 L96 18 M156 38 L160 18 M186 50 L196 30' fill='none' stroke='#ff3864' stroke-width='3.2' stroke-linecap='round'/>")
    emit(f, "<path d='M70 142 L60 162 M100 154 L96 174 M156 154 L160 174 M186 142 L196 162' fill='none' stroke='#c044ff' stroke-width='3.2' stroke-linecap='round'/>")
    svg_close(f)
}

# 16. expect_a_fight — 跃跃欲试：绷带铁指虎双拳猛烈对碰，爆开炽橙火花与战意冲击环
function draw_expect_a_fight(    f) {
    f = out_path("expect_a_fight")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ef_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#732e10'/>")
    emit(f, "    <stop offset='55%' stop-color='#30120c'/>")
    emit(f, "    <stop offset='100%' stop-color='#120609'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='ef_arm' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#f0be92'/>")
    emit(f, "    <stop offset='100%' stop-color='#b56c43'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ef_bg)'/>")
    # 战意辐射冲击波环与闪耀光芒
    emit(f, "<circle cx='128' cy='96' r='74' fill='none' stroke='#ff8c24' stroke-width='3.5' stroke-dasharray='14 8' opacity='0.55'/>")
    emit(f, "<circle cx='128' cy='96' r='50' fill='#ffae33' opacity='0.28'/>")
    # 左侧重拳（手臂 + 染血缠布 + 铁指虎）
    emit(f, "<path d='M0 86 L62 72 L70 124 L0 136 Z' fill='url(#ef_arm)' stroke='#0b0f18' stroke-width='3.4'/>")
    emit(f, "<path d='M20 82 L32 130 M40 78 L52 126' fill='none' stroke='#f2e5d0' stroke-width='8'/>")
    emit(f, "<path d='M20 82 L32 130 M40 78 L52 126' fill='none' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<rect x='60' y='64' width='58' height='64' rx='14' fill='#e8b387' stroke='#0b0f18' stroke-width='3.6'/>")
    emit(f, "<rect x='104' y='68' width='18' height='56' rx='6' fill='#94a8b8' stroke='#0b0f18' stroke-width='3.2'/>")
    emit(f, "<line x1='84' y1='80' x2='118' y2='80' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<line x1='84' y1='96' x2='118' y2='96' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<line x1='84' y1='112' x2='118' y2='112' stroke='#0b0f18' stroke-width='2.8'/>")
    # 右侧重拳（对称对撞）
    emit(f, "<path d='M256 86 L194 72 L186 124 L256 136 Z' fill='url(#ef_arm)' stroke='#0b0f18' stroke-width='3.4'/>")
    emit(f, "<path d='M236 82 L224 130 M216 78 L204 126' fill='none' stroke='#f2e5d0' stroke-width='8'/>")
    emit(f, "<path d='M236 82 L224 130 M216 78 L204 126' fill='none' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<rect x='138' y='64' width='58' height='64' rx='14' fill='#e8b387' stroke='#0b0f18' stroke-width='3.6'/>")
    emit(f, "<rect x='134' y='68' width='18' height='56' rx='6' fill='#94a8b8' stroke='#0b0f18' stroke-width='3.2'/>")
    emit(f, "<line x1='138' y1='80' x2='172' y2='80' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<line x1='138' y1='96' x2='172' y2='96' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<line x1='138' y1='112' x2='172' y2='112' stroke='#0b0f18' stroke-width='2.8'/>")
    # 中央对撞爆裂的炽金雷火冲击星爆
    emit(f, "<polygon points='128,22 138,68 164,46 144,86 170,96 144,106 164,146 138,124 128,170 118,124 92,146 112,106 86,96 112,86 92,46 118,68' fill='#ffe047' stroke='#0b0f18' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='128,46 134,82 152,96 134,110 128,146 122,110 104,96 122,82' fill='#ffffff'/>")
    # 飞溅战意电火花
    emit(f, "<circle cx='88' cy='36' r='4.5' fill='#ff9e2c'/>")
    emit(f, "<circle cx='168' cy='36' r='4.5' fill='#ff9e2c'/>")
    emit(f, "<circle cx='96' cy='162' r='4' fill='#fff275'/>")
    emit(f, "<circle cx='160' cy='162' r='4' fill='#fff275'/>")
    svg_close(f)
}

# 17. expertise — 独门技术：工匠图纸卷轴上的精密金齿轮、微雕刀与发光星象刻度
function draw_expertise(    f) {
    f = out_path("expertise")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ex_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#194a59'/>")
    emit(f, "    <stop offset='55%' stop-color='#0e2633'/>")
    emit(f, "    <stop offset='100%' stop-color='#071019'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='ex_scroll' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#275969'/>")
    emit(f, "    <stop offset='100%' stop-color='#13303d'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ex_bg)'/>")
    # 摊开的蓝图工匠卷轴
    emit(f, "<rect x='30' y='24' width='196' height='144' rx='10' fill='url(#ex_scroll)' stroke='#0b0f18' stroke-width='3.6'/>")
    emit(f, "<rect x='22' y='20' width='14' height='152' rx='6' fill='#c48a47' stroke='#0b0f18' stroke-width='3.2'/>")
    emit(f, "<rect x='220' y='20' width='14' height='152' rx='6' fill='#c48a47' stroke='#0b0f18' stroke-width='3.2'/>")
    # 蓝图发光青白几何刻度与网格
    emit(f, "<circle cx='106' cy='96' r='44' fill='none' stroke='#5ce6ff' stroke-width='2' stroke-dasharray='6 5' opacity='0.75'/>")
    emit(f, "<line x1='46' y1='96' x2='210' y2='96' stroke='#5ce6ff' stroke-width='1.6' opacity='0.45'/>")
    emit(f, "<line x1='106' y1='34' x2='106' y2='158' stroke='#5ce6ff' stroke-width='1.6' opacity='0.45'/>")
    emit(f, "<polygon points='106,52 144,118 68,118' fill='none' stroke='#8cf4ff' stroke-width='2' opacity='0.7'/>")
    # 左侧咬合的精密金黄大齿轮
    emit(f, "<path d='M98 58 L114 58 L118 68 L128 72 L138 66 L146 74 L140 84 L144 94 L154 98 L154 114 L144 118 L140 128 L146 138 L138 146 L128 140 L118 144 L114 154 L98 154 L94 144 L84 140 L74 146 L66 138 L72 128 L68 118 L58 114 L58 98 L68 94 L72 84 L66 74 L74 66 L84 72 L94 68 Z' fill='#f5bf42' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<circle cx='106' cy='106' r='22' fill='#194a59' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<circle cx='106' cy='106' r='8' fill='#fff2a8' stroke='#0b0f18' stroke-width='2.4'/>")
    # 右上角精密翡翠小齿轮
    emit(f, "<circle cx='170' cy='68' r='20' fill='#45e6b0' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<circle cx='170' cy='68' r='8' fill='#0e2633' stroke='#0b0f18' stroke-width='2.4'/>")
    # 斜置在蓝图上的大师级黄铜圆规与微雕精刃
    emit(f, "<line x1='154' y1='156' x2='202' y2='44' stroke='#0b0f18' stroke-width='10' stroke-linecap='round'/>")
    emit(f, "<line x1='154' y1='156' x2='202' y2='44' stroke='#e6f7ff' stroke-width='5' stroke-linecap='round'/>")
    emit(f, "<polygon points='146,168 158,144 166,152' fill='#ffffff' stroke='#0b0f18' stroke-width='2.4'/>")
    # 闪烁灵感星光
    emit(f, "<polygon points='62,48 66,38 70,48 80,52 70,56 66,66 62,56 52,52' fill='#fff59d' stroke='#0b0f18' stroke-width='1.4'/>")
    emit(f, "<circle cx='192' cy='136' r='5' fill='#70f5ff' stroke='#0b0f18' stroke-width='1.8'/>")
    svg_close(f)
}

# 18. expose — 暴露：炽亮聚光破晓光束撕开暗雾帷幕，精准标红裂开的弱点十字准星
function draw_expose(    f) {
    f = out_path("expose")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='eo_bg' cx='50%' cy='55%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4f1b45'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e0b26'/>")
    emit(f, "    <stop offset='100%' stop-color='#09040f'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='eo_beam' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff' stop-opacity='0.95'/>")
    emit(f, "    <stop offset='50%' stop-color='#ffe66d' stop-opacity='0.65'/>")
    emit(f, "    <stop offset='100%' stop-color='#ff7b00' stop-opacity='0.15'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#eo_bg)'/>")
    # 从左上射下的强力金色聚光破幕光锥
    emit(f, "<polygon points='12,0 84,0 236,192 78,192' fill='url(#eo_beam)'/>")
    # 被强光强行撕向两侧的暗紫迷雾帷幕
    emit(f, "<path d='M0 0 L38 0 C54 64 40 128 74 192 L0 192 Z' fill='#1c0929' stroke='#0b0f18' stroke-width='3.2'/>")
    emit(f, "<path d='M256 0 L196 0 C178 58 202 126 230 192 L256 192 Z' fill='#1c0929' stroke='#0b0f18' stroke-width='3.2'/>")
    # 光束照亮下彻底无所遁形的裂甲靶心护盾剪影
    emit(f, "<path d='M138 48 L184 68 L176 132 L138 158 L100 132 L92 68 Z' fill='#382c42' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    # 盾面被暴露撕开的炽红发光弱点裂口
    emit(f, "<path d='M138 56 L128 84 L148 98 L124 128 L142 150' fill='none' stroke='#ff2e4c' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/>")
    emit(f, "<path d='M138 56 L128 84 L148 98 L124 128 L142 150' fill='none' stroke='#fff2a8' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'/>")
    # 精准套在弱点中央的鲜红锁定十字瞄准星
    emit(f, "<circle cx='138' cy='102' r='36' fill='none' stroke='#ff2e4c' stroke-width='4.2'/>")
    emit(f, "<circle cx='138' cy='102' r='22' fill='none' stroke='#ffe066' stroke-width='2.6' stroke-dasharray='7 5'/>")
    emit(f, "<line x1='84' y1='102' x2='116' y2='102' stroke='#ff2e4c' stroke-width='4.2' stroke-linecap='round'/>")
    emit(f, "<line x1='160' y1='102' x2='192' y2='102' stroke='#ff2e4c' stroke-width='4.2' stroke-linecap='round'/>")
    emit(f, "<line x1='138' y1='48' x2='138' y2='80' stroke='#ff2e4c' stroke-width='4.2' stroke-linecap='round'/>")
    emit(f, "<line x1='138' y1='124' x2='138' y2='156' stroke='#ff2e4c' stroke-width='4.2' stroke-linecap='round'/>")
    # 瞄准正心爆亮光点与光尘
    emit(f, "<circle cx='138' cy='102' r='7' fill='#ffffff' stroke='#ff2e4c' stroke-width='2.6'/>")
    emit(f, "<circle cx='78' cy='46' r='4' fill='#fff6b3'/>")
    emit(f, "<circle cx='106' cy='62' r='3' fill='#ffffff'/>")
    emit(f, "<circle cx='178' cy='144' r='3.5' fill='#ffe066'/>")
    svg_close(f)
}

# 19. fan_of_knives — 刀扇：展开如折扇般的七柄银红利刃扇面
function draw_fan_of_knives(    f) {
    f = out_path("fan_of_knives")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='fk_bg' cx='50%' cy='75%' r='75%'>")
    emit(f, "    <stop offset='0%' stop-color='#5e1a2a'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1124'/>")
    emit(f, "    <stop offset='100%' stop-color='#09060f'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='fk_steel' x1='0%' y1='100%' x2='0%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#829ab0'/>")
    emit(f, "    <stop offset='55%' stop-color='#eef8ff'/>")
    emit(f, "    <stop offset='100%' stop-color='#ffffff'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#fk_bg)'/>")
    # 扇面背后猩红寒光弧带
    emit(f, "<path d='M20 124 A114 114 0 0 1 236 124' fill='none' stroke='#ff3b5c' stroke-width='12' stroke-linecap='round' opacity='0.35'/>")
    emit(f, "<path d='M30 116 A104 104 0 0 1 226 116' fill='none' stroke='#ffd4e0' stroke-width='2.6' stroke-linecap='round' opacity='0.75'/>")
    # 折扇状对称展开的七柄银红利刃（围绕枢纽 (128,158) 分别旋转 -69,-46,-23,0,23,46,69 度）
    emit(f, "<g transform='rotate(-69 128 158)'><polygon points='122,154 118,52 128,22 138,52 134,154' fill='url(#fk_steel)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/><line x1='128' y1='42' x2='128' y2='138' stroke='#ff2e4c' stroke-width='3'/></g>")
    emit(f, "<g transform='rotate(-46 128 158)'><polygon points='122,154 118,50 128,20 138,50 134,154' fill='url(#fk_steel)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/><line x1='128' y1='40' x2='128' y2='138' stroke='#ff2e4c' stroke-width='3'/></g>")
    emit(f, "<g transform='rotate(-23 128 158)'><polygon points='122,154 118,48 128,18 138,48 134,154' fill='url(#fk_steel)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/><line x1='128' y1='38' x2='128' y2='138' stroke='#ff2e4c' stroke-width='3'/></g>")
    emit(f, "<g transform='rotate(69 128 158)'><polygon points='122,154 118,52 128,22 138,52 134,154' fill='url(#fk_steel)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/><line x1='128' y1='42' x2='128' y2='138' stroke='#ff2e4c' stroke-width='3'/></g>")
    emit(f, "<g transform='rotate(46 128 158)'><polygon points='122,154 118,50 128,20 138,50 134,154' fill='url(#fk_steel)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/><line x1='128' y1='40' x2='128' y2='138' stroke='#ff2e4c' stroke-width='3'/></g>")
    emit(f, "<g transform='rotate(23 128 158)'><polygon points='122,154 118,48 128,18 138,48 134,154' fill='url(#fk_steel)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/><line x1='128' y1='38' x2='128' y2='138' stroke='#ff2e4c' stroke-width='3'/></g>")
    emit(f, "<g><polygon points='121,154 116,46 128,14 140,46 135,154' fill='url(#fk_steel)' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/><line x1='128' y1='34' x2='128' y2='138' stroke='#ff2e4c' stroke-width='3.4'/></g>")
    # 华丽金红扇骨底座与红宝石扇钉枢纽
    emit(f, "<path d='M96 154 C106 134 150 134 160 154 L148 178 L108 178 Z' fill='#b81d38' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<circle cx='128' cy='158' r='13' fill='#ffd15c' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<circle cx='128' cy='158' r='5.5' fill='#ff2e4c' stroke='#0b0f18' stroke-width='2'/>")
    # 刃尖星芒高光
    emit(f, "<polygon points='128,14 131,4 134,14 144,17 134,20 131,30 128,20 118,17' fill='#ffffff'/>")
    emit(f, "<circle cx='54' cy='58' r='3.5' fill='#ffe680'/>")
    emit(f, "<circle cx='202' cy='58' r='3.5' fill='#ffe680'/>")
    svg_close(f)
}

# 20. feed — 狂宴：猩红饕餮巨口尖牙咬碎铠甲骨片
function draw_feed(    f) {
    f = out_path("feed")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='fd_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#7a0e1d'/>")
    emit(f, "    <stop offset='55%' stop-color='#2e050d'/>")
    emit(f, "    <stop offset='100%' stop-color='#0d0205'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='fd_gum' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ff384f'/>")
    emit(f, "    <stop offset='100%' stop-color='#8c0b20'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#fd_bg)'/>")
    # 血红深渊喉腔底色
    emit(f, "<ellipse cx='128' cy='96' rx='106' ry='68' fill='#260309' stroke='#0b0f18' stroke-width='3'/>")
    # 正在嘴中被嘎嘣咬碎的银钢铠甲护肩与白骨碎片
    emit(f, "<polygon points='78,86 122,74 118,108 82,114' fill='#9bb2c2' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='136,78 182,88 172,116 132,108' fill='#b8cedb' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='118,92 138,88 134,114 114,110' fill='#f5ebd6' stroke='#0b0f18' stroke-width='2.6'/>")
    # 上排猩红饕餮血肉牙龈与森白锋利獠牙
    emit(f, "<path d='M16 58 Q128 8 240 58 L224 72 Q128 36 32 72 Z' fill='url(#fd_gum)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='38,62 56,98 74,56' fill='#fff9eb' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='74,54 96,108 114,48' fill='#fff9eb' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='114,48 128,94 142,48' fill='#fff9eb' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='142,48 160,108 182,54' fill='#fff9eb' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='182,56 200,98 218,62' fill='#fff9eb' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    # 下排饕餮牙龈与上咬尖牙
    emit(f, "<path d='M16 134 Q128 184 240 134 L224 120 Q128 156 32 120 Z' fill='url(#fd_gum)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='42,130 62,96 80,136' fill='#fff9eb' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='82,138 104,92 122,142' fill='#fff9eb' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='134,142 152,92 174,138' fill='#fff9eb' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='176,136 194,96 214,130' fill='#fff9eb' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    # 咬碎崩飞的火花与血珠碎渣
    emit(f, "<polygon points='128,82 134,94 146,96 134,102 128,116 122,102 110,96 122,94' fill='#ffe066' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='24' cy='96' r='5' fill='#ff384f' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='232' cy='96' r='5' fill='#ff384f' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<polygon points='124,18 134,12 136,24' fill='#d6e6f2' stroke='#0b0f18' stroke-width='2'/>")
    svg_close(f)
}

# 21. feel_no_pain — 无惧疼痛：暗金钢铁胸甲身中数箭毫发无损，箭创燃起冰蓝护盾辉光
function draw_feel_no_pain(    f) {
    f = out_path("feel_no_pain")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='fnp_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#214a6e'/>")
    emit(f, "    <stop offset='55%' stop-color='#112238'/>")
    emit(f, "    <stop offset='100%' stop-color='#070c17'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='fnp_armor' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#8c9eb0'/>")
    emit(f, "    <stop offset='50%' stop-color='#475769'/>")
    emit(f, "    <stop offset='100%' stop-color='#1e2733'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#fnp_bg)'/>")
    # 坚毅冰蓝能量护盾光环
    emit(f, "<circle cx='128' cy='98' r='74' fill='#45d9ff' opacity='0.18'/>")
    emit(f, "<circle cx='128' cy='98' r='64' fill='none' stroke='#70e6ff' stroke-width='3' stroke-dasharray='12 6' opacity='0.7'/>")
    # 厚重钢铁战士胸甲主体（肩甲 + 胸板 + 金边领口）
    emit(f, "<path d='M62 46 L96 32 L128 48 L160 32 L194 46 L210 84 L182 96 L172 164 L128 178 L84 164 L74 96 L46 84 Z' fill='url(#fnp_armor)' stroke='#0b0f18' stroke-width='3.8' stroke-linejoin='round'/>")
    emit(f, "<path d='M94 38 Q128 60 162 38' fill='none' stroke='#f0b943' stroke-width='5' stroke-linecap='round'/>")
    emit(f, "<line x1='128' y1='52' x2='128' y2='172' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<path d='M84 118 L128 134 L172 118' fill='none' stroke='#f0b943' stroke-width='3.4'/>")
    # 扎在胸甲上却被直接崩弯折断的三支箭矢
    emit(f, "<line x1='22' y1='34' x2='96' y2='82' stroke='#0b0f18' stroke-width='8' stroke-linecap='round'/>")
    emit(f, "<line x1='22' y1='34' x2='96' y2='82' stroke='#d98c4a' stroke-width='4' stroke-linecap='round'/>")
    emit(f, "<polygon points='18,32 34,26 32,42' fill='#ff4757' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<line x1='234' y1='42' x2='156' y2='96' stroke='#0b0f18' stroke-width='8' stroke-linecap='round'/>")
    emit(f, "<line x1='234' y1='42' x2='156' y2='96' stroke='#d98c4a' stroke-width='4' stroke-linecap='round'/>")
    emit(f, "<polygon points='238,40 222,34 224,50' fill='#ff4757' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<line x1='30' y1='148' x2='106' y2='126' stroke='#0b0f18' stroke-width='8' stroke-linecap='round'/>")
    emit(f, "<line x1='30' y1='148' x2='106' y2='126' stroke='#d98c4a' stroke-width='4' stroke-linecap='round'/>")
    # 撞击点化痛为盾迸发的炽亮冰蓝六角盾光星芒
    emit(f, "<polygon points='98,82 104,70 110,82 122,86 110,92 104,104 98,92 86,86' fill='#8cf5ff' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<polygon points='154,96 160,84 166,96 178,100 166,106 160,118 154,106 142,100' fill='#8cf5ff' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='106' cy='126' r='8' fill='#ffffff' stroke='#38d6ff' stroke-width='3'/>")
    emit(f, "<circle cx='128' cy='96' r='11' fill='#b8f9ff' stroke='#0b0f18' stroke-width='2.6'/>")
    svg_close(f)
}

# 22. fiend_fire — 恶魔之焰：黑红恶魔巨爪托举五张燃烧焦黑卡牌化作冲天烈焰
function draw_fiend_fire(    f) {
    f = out_path("fiend_fire")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ff_bg' cx='50%' cy='55%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#8a1622'/>")
    emit(f, "    <stop offset='55%' stop-color='#300816'/>")
    emit(f, "    <stop offset='100%' stop-color='#0a030a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='ff_flame' x1='0%' y1='100%' x2='0%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#ff2244'/>")
    emit(f, "    <stop offset='50%' stop-color='#ff8811'/>")
    emit(f, "    <stop offset='100%' stop-color='#fff685'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ff_bg)'/>")
    # 冲天紫红与金橙狂暴魔焰火柱
    emit(f, "<path d='M54 150 C34 102 58 58 84 26 C88 52 102 42 128 8 C154 42 168 52 172 26 C198 58 222 102 202 150 Z' fill='#b81845' opacity='0.65' stroke='#0b0f18' stroke-width='2.6'/>")
    emit(f, "<path d='M72 146 C60 104 82 68 104 42 C110 64 122 52 128 24 C138 56 150 64 156 44 C178 72 196 108 184 146 Z' fill='url(#ff_flame)' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    # 正在烈焰中燃烧卷曲的五张扇形焦黑卡牌
    emit(f, "<rect x='64' y='74' width='26' height='38' rx='3' transform='rotate(-32 77 93)' fill='#29161c' stroke='#ffaa2b' stroke-width='2.8'/>")
    emit(f, "<rect x='88' y='60' width='26' height='38' rx='3' transform='rotate(-16 101 79)' fill='#33181f' stroke='#ffcf40' stroke-width='2.8'/>")
    emit(f, "<rect x='115' y='54' width='26' height='38' rx='3' fill='#3b1a20' stroke='#fff275' stroke-width='3'/>")
    emit(f, "<rect x='142' y='60' width='26' height='38' rx='3' transform='rotate(16 155 79)' fill='#33181f' stroke='#ffcf40' stroke-width='2.8'/>")
    emit(f, "<rect x='166' y='74' width='26' height='38' rx='3' transform='rotate(32 179 93)' fill='#29161c' stroke='#ffaa2b' stroke-width='2.8'/>")
    # 卡牌上腾起的炽白火舌
    emit(f, "<path d='M104 86 C112 66 122 56 128 38 C136 58 146 66 152 86 C140 98 116 98 104 86 Z' fill='#fff8a6' opacity='0.85'/>")
    # 从底部探出向上托举的漆黑赤纹巨大恶魔利爪
    emit(f, "<path d='M92 192 L84 156 L50 124 L62 104 L88 128 L86 96 L104 92 L110 124 L128 96 L146 124 L152 92 L170 96 L168 128 L194 104 L206 124 L172 156 L164 192 Z' fill='#260e16' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    # 恶魔爪尖锋利骨甲与掌心熔岩裂纹
    emit(f, "<polygon points='50,124 44,104 62,104' fill='#ff4d4d' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<polygon points='86,96 92,78 104,92' fill='#ff4d4d' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<polygon points='152,92 164,78 170,96' fill='#ff4d4d' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<polygon points='194,104 212,104 206,124' fill='#ff4d4d' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<path d='M104 166 L128 148 L152 166' fill='none' stroke='#ff6b2b' stroke-width='3' stroke-linecap='round'/>")
    # 漫天飞溅焦炭余烬
    emit(f, "<circle cx='48' cy='58' r='4' fill='#ffae33'/>")
    emit(f, "<circle cx='208' cy='56' r='4' fill='#ffae33'/>")
    emit(f, "<circle cx='128' cy='16' r='4.5' fill='#ffffff'/>")
    svg_close(f)
}

# 23. fight_me — 与我一战！：插地重剑系飘扬猩红战旗，铁手套剪影勾指挑衅
function draw_fight_me(    f) {
    f = out_path("fight_me")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='fm_bg' cx='50%' cy='55%' r='72%'>")
    emit(f, "    <stop offset='0%' stop-color='#822414'/>")
    emit(f, "    <stop offset='55%' stop-color='#360d0e'/>")
    emit(f, "    <stop offset='100%' stop-color='#120508'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='fm_flag' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#ff293b'/>")
    emit(f, "    <stop offset='65%' stop-color='#c91224'/>")
    emit(f, "    <stop offset='100%' stop-color='#ff6b35'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#fm_bg)'/>")
    # 背后炽金战意斗气冲天斜芒
    emit(f, "<polygon points='84,192 22,20 76,16 124,192' fill='#ffae33' opacity='0.18'/>")
    emit(f, "<polygon points='172,192 234,20 180,16 132,192' fill='#ffae33' opacity='0.18'/>")
    # 裂石焦土坡地
    emit(f, "<polygon points='0,164 78,150 164,158 256,148 256,192 0,192' fill='#261519' stroke='#0b0f18' stroke-width='3.2'/>")
    # 左侧悍然插地的宽刃重剑与猎猎迎风猩红战旗
    emit(f, "<path d='M78 62 Q132 42 184 58 Q154 74 176 92 Q128 84 78 96 Z' fill='url(#fm_flag)' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<path d='M92 72 Q128 64 156 72' fill='none' stroke='#ffd466' stroke-width='2.6' stroke-linecap='round'/>")
    emit(f, "<polygon points='66,64 86,64 82,162 70,162' fill='#dce8f2' stroke='#0b0f18' stroke-width='3.2'/>")
    emit(f, "<line x1='76' y1='70' x2='76' y2='154' stroke='#60778a' stroke-width='2.6'/>")
    emit(f, "<rect x='50' y='52' width='52' height='13' rx='4' fill='#f0b943' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<rect x='70' y='24' width='12' height='28' rx='3' fill='#5c241e' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<circle cx='76' cy='20' r='8' fill='#ffd15c' stroke='#0b0f18' stroke-width='2.8'/>")
    # 右侧特写挑衅勾指的钢铁护手（向观众勾手“放马过来！”）
    emit(f, "<path d='M168 192 L162 134 L142 110 L156 96 L176 116 L176 80 C176 68 196 68 196 84 L196 108 L210 92 C222 86 232 98 224 114 L212 136 L220 192 Z' fill='#5c6c7d' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<rect x='160' y='152' width='60' height='16' rx='4' fill='#f0b943' stroke='#0b0f18' stroke-width='3'/>")
    # 勾指动势弧线与挑衅感叹火花
    emit(f, "<path d='M162 60 Q186 42 212 58' fill='none' stroke='#fff275' stroke-width='4' stroke-linecap='round'/>")
    emit(f, "<path d='M172 46 Q190 34 206 44' fill='none' stroke='#ff8c24' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<polygon points='226,34 236,16 244,34 238,54 230,54' fill='#ffe047' stroke='#0b0f18' stroke-width='2.4' stroke-linejoin='round'/>")
    emit(f, "<circle cx='234' cy='66' r='5.5' fill='#ffe047' stroke='#0b0f18' stroke-width='2.4'/>")
    svg_close(f)
}

# 24. finisher — 终结技：贯穿全屏的炽白金色十字极光必杀斩与星爆气浪
function draw_finisher(    f) {
    f = out_path("finisher")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='fn_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#265e54'/>")
    emit(f, "    <stop offset='50%' stop-color='#0f242c'/>")
    emit(f, "    <stop offset='100%' stop-color='#060b12'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='fn_burst' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='38%' stop-color='#fff380'/>")
    emit(f, "    <stop offset='75%' stop-color='#30f2c4' stop-opacity='0.65'/>")
    emit(f, "    <stop offset='100%' stop-color='#148070' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#fn_bg)'/>")
    # 中心终结爆发辉光球与高速环状震荡波
    emit(f, "<circle cx='128' cy='96' r='82' fill='url(#fn_burst)'/>")
    emit(f, "<ellipse cx='128' cy='96' rx='88' ry='36' transform='rotate(-20 128 96)' fill='none' stroke='#6ef7d8' stroke-width='3.5' opacity='0.7'/>")
    emit(f, "<ellipse cx='128' cy='96' rx='62' ry='24' transform='rotate(24 128 96)' fill='none' stroke='#ffe670' stroke-width='3' opacity='0.75'/>")
    # 第一道主必杀斜斩（左上直劈右下，极速拉尖）
    emit(f, "<polygon points='10,10 144,82 246,182 112,110' fill='#3cf2c4' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='26,22 136,88 232,172 120,104' fill='#ffffff'/>")
    # 第二道交叉绝杀横劈（右上斜劈左下）
    emit(f, "<polygon points='242,16 144,108 14,178 112,84' fill='#ffcf40' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='228,26 136,104 28,168 120,88' fill='#fffce0'/>")
    # 垂直贯穿的绝命星芒光枪
    emit(f, "<polygon points='128,4 140,84 128,188 116,84' fill='#ffffff' stroke='#0b0f18' stroke-width='2.6' stroke-linejoin='round'/>")
    # 正中心菱形核爆闪星
    emit(f, "<polygon points='128,60 144,84 172,96 144,108 128,132 112,108 84,96 112,84' fill='#ffffff' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<circle cx='128' cy='96' r='11' fill='#fff066'/>")
    # 被斩碎的四散暗黑装甲/空间残片
    emit(f, "<polygon points='62,48 82,42 74,62' fill='#1e2e3b' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<polygon points='186,44 204,54 184,64' fill='#1e2e3b' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<polygon points='58,138 78,128 74,148' fill='#1e2e3b' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<polygon points='184,132 204,138 190,152' fill='#1e2e3b' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<circle cx='52' cy='96' r='4.5' fill='#85ffdf'/>")
    emit(f, "<circle cx='204' cy='96' r='4.5' fill='#ffe66d'/>")
    svg_close(f)
}

# 25. flame_barrier — 火焰屏障：环形烈焰法阵包裹中央稳立的铁盾与喷射火舌
function draw_flame_barrier(    f) {
    f = out_path("flame_barrier")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='fb_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#7a2410'/>")
    emit(f, "    <stop offset='55%' stop-color='#2e0c0d'/>")
    emit(f, "    <stop offset='100%' stop-color='#0e0408'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='fb_ring' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='55%' stop-color='#ff4d1a' stop-opacity='0'/>")
    emit(f, "    <stop offset='78%' stop-color='#ff7b00' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='92%' stop-color='#ffe64d' stop-opacity='0.95'/>")
    emit(f, "    <stop offset='100%' stop-color='#ff2200' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='fb_shield' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#697b8c'/>")
    emit(f, "    <stop offset='50%' stop-color='#36414f'/>")
    emit(f, "    <stop offset='100%' stop-color='#191f29'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#fb_bg)'/>")
    # 环形烈焰法阵光晕
    emit(f, "<circle cx='128' cy='96' r='88' fill='url(#fb_ring)'/>")
    # 向八方喷射的尖刺烈焰火舌皇冠环
    emit(f, "<path d='M128 8 L142 36 L176 18 L166 48 L208 46 L184 74 L228 96 L184 118 L208 146 L166 144 L176 174 L142 156 L128 184 L114 156 L80 174 L90 144 L48 146 L72 118 L28 96 L72 74 L48 46 L90 48 L80 18 L114 36 Z' fill='#ff5514' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<path d='M128 24 L138 46 L166 36 L158 60 L192 64 L174 84 L208 96 L174 108 L192 128 L158 132 L166 156 L138 146 L128 168 L118 146 L90 156 L98 132 L64 128 L82 108 L48 96 L82 84 L64 64 L98 60 L90 36 L118 46 Z' fill='#ffcf33' stroke='#0b0f18' stroke-width='2.2' stroke-linejoin='round'/>")
    # 内环炽亮魔法火焰圈
    emit(f, "<circle cx='128' cy='96' r='62' fill='#260a0d' stroke='#fff280' stroke-width='4'/>")
    emit(f, "<circle cx='128' cy='96' r='54' fill='none' stroke='#ff7b00' stroke-width='2.4' stroke-dasharray='8 5'/>")
    # 中央稳立的厚重黑铁菱形重盾
    emit(f, "<polygon points='128,44 170,74 156,134 128,150 100,134 86,74' fill='url(#fb_shield)' stroke='#0b0f18' stroke-width='3.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='128,54 158,76 148,126 128,138 108,126 98,76' fill='none' stroke='#ff9e2c' stroke-width='2.8'/>")
    # 盾心燃烧的赤金火纹浮雕
    emit(f, "<path d='M128 68 C138 82 146 92 142 106 C138 118 132 122 128 122 C124 122 118 118 114 106 C110 92 118 82 128 68 Z' fill='#ff6a1a' stroke='#0b0f18' stroke-width='2.6'/>")
    emit(f, "<path d='M128 82 C134 92 136 102 133 110 C131 114 125 114 123 110 C120 102 122 92 128 82 Z' fill='#fff599'/>")
    # 环周飘散火星
    emit(f, "<circle cx='34' cy='52' r='4' fill='#ffdf5e'/>")
    emit(f, "<circle cx='222' cy='52' r='4' fill='#ffdf5e'/>")
    emit(f, "<circle cx='38' cy='148' r='3.5' fill='#ff8c24'/>")
    emit(f, "<circle cx='218' cy='148' r='3.5' fill='#ff8c24'/>")
    svg_close(f)
}

# 26. flechettes — 飞镖：五枚带尾翼流线金属箭镖呈纵深阵列从右下向左上高速齐射
function draw_flechettes(    f) {
    f = out_path("flechettes")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='fl_bg' x1='100%' y1='100%' x2='0%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#0a1e24'/>")
    emit(f, "    <stop offset='55%' stop-color='#15403d'/>")
    emit(f, "    <stop offset='100%' stop-color='#08131a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='fl_dart' x1='100%' y1='100%' x2='0%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#487885'/>")
    emit(f, "    <stop offset='65%' stop-color='#d8f9ff'/>")
    emit(f, "    <stop offset='100%' stop-color='#ffffff'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#fl_bg)'/>")
    # 五条高速气动破风尾流白青线（从右下向左上齐射）
    emit(f, "<line x1='248' y1='174' x2='54' y2='36' stroke='#48f5c7' stroke-width='5' stroke-linecap='round' opacity='0.45'/>")
    emit(f, "<line x1='230' y1='190' x2='24' y2='74' stroke='#78ffe0' stroke-width='3.5' stroke-linecap='round' opacity='0.5'/>")
    emit(f, "<line x1='254' y1='132' x2='96' y2='18' stroke='#78ffe0' stroke-width='3.5' stroke-linecap='round' opacity='0.5'/>")
    emit(f, "<line x1='204' y1='188' x2='52' y2='122' stroke='#35c9a8' stroke-width='2.6' stroke-linecap='round' opacity='0.45'/>")
    emit(f, "<line x1='252' y1='96' x2='144' y2='24' stroke='#35c9a8' stroke-width='2.6' stroke-linecap='round' opacity='0.45'/>")
    # 飞镖 1（远景上排小镖）
    emit(f, "<g transform='translate(148,28) rotate(-145)'><polygon points='-24,0 12,-6 22,0 12,6' fill='url(#fl_dart)' stroke='#0b0f18' stroke-width='2.4'/><polygon points='10,-5 24,-14 18,0 24,14 10,5' fill='#3bf0b8' stroke='#0b0f18' stroke-width='2'/></g>")
    # 飞镖 2（中景左上领飞镖）
    emit(f, "<g transform='translate(72,46) rotate(-145)'><polygon points='-34,0 14,-7 26,0 14,7' fill='url(#fl_dart)' stroke='#0b0f18' stroke-width='2.8'/><polygon points='12,-6 30,-17 22,0 30,17 12,6' fill='#ffd166' stroke='#0b0f18' stroke-width='2.4'/></g>")
    # 飞镖 3（前景中轴核心大飞镖）
    emit(f, "<g transform='translate(132,96) rotate(-145)'><polygon points='-44,0 18,-9 32,0 18,9' fill='url(#fl_dart)' stroke='#0b0f18' stroke-width='3.2'/><line x1='-30' y1='0' x2='16' y2='0' stroke='#2c7a7b' stroke-width='2.4'/><polygon points='14,-7 38,-22 26,0 38,22 14,7' fill='#48f5b8' stroke='#0b0f18' stroke-width='2.8'/><circle cx='12' cy='0' r='4' fill='#ffd166' stroke='#0b0f18' stroke-width='1.8'/></g>")
    # 飞镖 4（中景左下侧翼镖）
    emit(f, "<g transform='translate(78,128) rotate(-145)'><polygon points='-30,0 12,-6 22,0 12,6' fill='url(#fl_dart)' stroke='#0b0f18' stroke-width='2.6'/><polygon points='10,-5 26,-15 18,0 26,15 10,5' fill='#3bf0b8' stroke='#0b0f18' stroke-width='2.2'/></g>")
    # 飞镖 5（近景右下追击大镖）
    emit(f, "<g transform='translate(198,144) rotate(-145)'><polygon points='-36,0 16,-8 28,0 16,8' fill='url(#fl_dart)' stroke='#0b0f18' stroke-width='3'/><polygon points='12,-6 32,-18 22,0 32,18 12,6' fill='#ffd166' stroke='#0b0f18' stroke-width='2.6'/></g>")
    # 领飞镖尖端突破音障光圈
    emit(f, "<ellipse cx='52' cy='32' rx='8' ry='18' transform='rotate(-55 52 32)' fill='none' stroke='#ffffff' stroke-width='2.5' opacity='0.85'/>")
    emit(f, "<ellipse cx='106' cy='78' rx='10' ry='22' transform='rotate(-55 106 78)' fill='none' stroke='#a8ffe8' stroke-width='2.8' opacity='0.85'/>")
    emit(f, "<circle cx='44' cy='26' r='4' fill='#ffffff'/>")
    svg_close(f)
}

# 27. flick_flack — 翻越撑击：灵巧身影单手撑地凌空倒立后空翻踢击，双腿扫出青金弧光鞭影
function draw_flick_flack(    f) {
    f = out_path("flick_flack")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ffk_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#274d54'/>")
    emit(f, "    <stop offset='55%' stop-color='#12242e'/>")
    emit(f, "    <stop offset='100%' stop-color='#070e14'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='ffk_arc' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#3bf0b8' stop-opacity='0.2'/>")
    emit(f, "    <stop offset='55%' stop-color='#6effdb'/>")
    emit(f, "    <stop offset='100%' stop-color='#fff275'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ffk_bg)'/>")
    # 地面线条
    emit(f, "<rect x='0' y='162' width='256' height='30' fill='#0c1721' stroke='#0b0f18' stroke-width='2.8'/>")
    # 巨大华丽的上半圆空翻飞踢弧光鞭影
    emit(f, "<path d='M26 112 C34 26 118 8 184 22 C214 28 232 46 238 72 C214 48 176 34 128 38 C80 42 52 72 44 114 Z' fill='url(#ffk_arc)' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<path d='M48 92 C66 42 126 24 196 38' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round' opacity='0.85'/>")
    # 单手撑地反弓倒立飞踢的刺客剪影（手撑在 (116,160)，身体弓起向右上飞踢）
    emit(f, "<path d='M108 162 L116 116 L96 102 L112 88 L138 98 L168 62 L212 52 L222 64 L176 80 L150 112 L176 98 L206 108 L198 120 L146 122 L126 132 L122 162 Z' fill='#1c3b40' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    # 头部与飞扬绿色发带
    emit(f, "<circle cx='96' cy='122' r='12' fill='#1c3b40' stroke='#0b0f18' stroke-width='3.2'/>")
    emit(f, "<path d='M86 126 Q56 132 34 152 Q62 146 88 138 Z' fill='#42f0be' stroke='#0b0f18' stroke-width='2.4'/>")
    # 踢击靴尖的高亮金属护头
    emit(f, "<polygon points='208,52 232,48 226,64 212,62' fill='#ffd166' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    # 撑手地面震波与尘烟
    emit(f, "<ellipse cx='116' cy='164' rx='30' ry='7' fill='none' stroke='#64ffd4' stroke-width='3'/>")
    emit(f, "<circle cx='88' cy='162' r='7' fill='#70a8a4' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='144' cy='162' r='6' fill='#70a8a4' stroke='#0b0f18' stroke-width='2'/>")
    # 踢击前端爆裂金星
    emit(f, "<polygon points='236,52 242,36 246,52 254,54 244,62 248,74 236,64 224,68' fill='#fff275' stroke='#0b0f18' stroke-width='1.6'/>")
    svg_close(f)
}

# 28. footwork — 灵动步法：生出翠青羽翼的轻盈战靴踏出残影风纹
function draw_footwork(    f) {
    f = out_path("footwork")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='fw_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#195448'/>")
    emit(f, "    <stop offset='55%' stop-color='#0e292b'/>")
    emit(f, "    <stop offset='100%' stop-color='#061014'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='fw_boot' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#3ce6a8'/>")
    emit(f, "    <stop offset='55%' stop-color='#198766'/>")
    emit(f, "    <stop offset='100%' stop-color='#0c4738'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='fw_wing' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='55%' stop-color='#9cfce8'/>")
    emit(f, "    <stop offset='100%' stop-color='#35d9b0'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#fw_bg)'/>")
    # 靴底踏出的双层灵动青光旋风气旋环
    emit(f, "<ellipse cx='132' cy='156' rx='84' ry='22' fill='none' stroke='#48f5c7' stroke-width='4' opacity='0.6'/>")
    emit(f, "<ellipse cx='132' cy='156' rx='54' ry='13' fill='none' stroke='#c4fff0' stroke-width='3' opacity='0.85'/>")
    emit(f, "<path d='M26 142 Q64 118 96 134' fill='none' stroke='#70ffdc' stroke-width='3.5' stroke-linecap='round' opacity='0.7'/>")
    emit(f, "<path d='M188 128 Q218 110 240 124' fill='none' stroke='#70ffdc' stroke-width='3' stroke-linecap='round' opacity='0.65'/>")
    # 战靴后方优雅残影轮廓
    emit(f, "<path d='M78 48 L114 48 L112 104 L146 116 L142 132 L72 132 Z' fill='#38e8b8' opacity='0.24'/>")
    # 轻盈战靴主体（翠绿镶金靴筒 + 上翘靴尖）
    emit(f, "<path d='M104 38 L150 38 L146 102 L198 118 C212 122 212 140 194 142 L98 142 L94 114 Z' fill='url(#fw_boot)' stroke='#0b0f18' stroke-width='3.8' stroke-linejoin='round'/>")
    # 翻折金色靴口与鞋带扣饰
    emit(f, "<polygon points='98,34 156,34 152,52 102,52' fill='#f2c14e' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<path d='M98 134 L204 134 L198 144 L98 144 Z' fill='#1c2c33' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<line x1='146' y1='78' x2='162' y2='84' stroke='#ffe680' stroke-width='3.2' stroke-linecap='round'/>")
    emit(f, "<line x1='144' y1='94' x2='164' y2='100' stroke='#ffe680' stroke-width='3.2' stroke-linecap='round'/>")
    # 靴踝生出的舒展发光青白羽翼（多层灵动羽片）
    emit(f, "<path d='M104 94 C64 88 30 62 20 26 C48 34 70 46 88 64 C66 56 48 56 32 62 C56 72 74 80 96 86 C68 88 52 94 38 104 C66 106 88 104 108 104 Z' fill='url(#fw_wing)' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<path d='M42 44 C64 56 82 70 100 90' fill='none' stroke='#2bb896' stroke-width='2.4' stroke-linecap='round'/>")
    emit(f, "<circle cx='106' cy='96' r='7' fill='#ffe066' stroke='#0b0f18' stroke-width='2.6'/>")
    # 灵动星光粒子
    emit(f, "<polygon points='210,82 214,72 218,82 228,86 218,90 214,100 210,90 200,86' fill='#fff6a6'/>")
    emit(f, "<circle cx='66' cy='124' r='4' fill='#9cfce8'/>")
    emit(f, "<circle cx='182' cy='62' r='3.5' fill='#ffffff'/>")
    svg_close(f)
}

# 29. forgotten_ritual — 被遗忘的仪式：古老青苔裂纹石祭坛 + 悬浮幽蓝骨符环与三支青火残烛
function draw_forgotten_ritual(    f) {
    f = out_path("forgotten_ritual")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='fr_bg' cx='50%' cy='42%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#273d5e'/>")
    emit(f, "    <stop offset='55%' stop-color='#11192e'/>")
    emit(f, "    <stop offset='100%' stop-color='#060812'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='fr_orb' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='40%' stop-color='#78f0ff'/>")
    emit(f, "    <stop offset='80%' stop-color='#4a6bff' stop-opacity='0.5'/>")
    emit(f, "    <stop offset='100%' stop-color='#261e6e' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#fr_bg)'/>")
    # 上方悬浮幽蓝远古仪式光球与符文双环
    emit(f, "<circle cx='128' cy='68' r='54' fill='url(#fr_orb)'/>")
    emit(f, "<circle cx='128' cy='68' r='40' fill='none' stroke='#85f2ff' stroke-width='3' stroke-dasharray='10 6'/>")
    emit(f, "<polygon points='128,32 158,86 98,86' fill='none' stroke='#d4fbff' stroke-width='2.6' stroke-linejoin='round'/>")
    emit(f, "<polygon points='128,104 158,50 98,50' fill='none' stroke='#82b8ff' stroke-width='2.4' stroke-linejoin='round'/>")
    emit(f, "<circle cx='128' cy='68' r='11' fill='#ffffff' stroke='#0b0f18' stroke-width='2.4'/>")
    # 古老沧桑的石祭坛（台面 + 底座 + 青苔裂缝）
    emit(f, "<polygon points='40,126 216,126 204,144 52,144' fill='#5c6e78' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<polygon points='62,144 194,144 208,186 48,186' fill='#3e4d57' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    # 祭坛裂纹与渗出的发光符文
    emit(f, "<path d='M128 144 L120 162 L134 176 M84 144 L92 166 M172 144 L164 170' fill='none' stroke='#78f0ff' stroke-width='2.6' stroke-linecap='round'/>")
    emit(f, "<path d='M48 126 Q64 138 78 126 Q92 134 102 126' fill='#3b8a58' stroke='#0b0f18' stroke-width='2'/>")
    # 祭坛上三支燃烧诡异青火的残烛（左、中低、右）
    emit(f, "<rect x='66' y='92' width='14' height='34' rx='3' fill='#e6dcc5' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<path d='M73 66 C80 76 80 86 73 90 C66 86 66 76 73 66 Z' fill='#5ef7ff' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<rect x='176' y='92' width='14' height='34' rx='3' fill='#e6dcc5' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<path d='M183 66 C190 76 190 86 183 90 C176 86 176 76 183 66 Z' fill='#5ef7ff' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<rect x='121' y='102' width='14' height='24' rx='3' fill='#e6dcc5' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<path d='M128 80 C134 88 134 96 128 100 C122 96 122 88 128 80 Z' fill='#b8ffff' stroke='#0b0f18' stroke-width='2'/>")
    # 向上飘散的幽蓝仪式星尘
    emit(f, "<circle cx='46' cy='58' r='3.5' fill='#85f2ff'/>")
    emit(f, "<circle cx='210' cy='58' r='3.5' fill='#85f2ff'/>")
    emit(f, "<circle cx='128' cy='18' r='4' fill='#ffffff'/>")
    svg_close(f)
}

# 30. giant_rock — 巨石：划破夜空熊熊燃烧下坠的巨型裂纹陨石块
function draw_giant_rock(    f) {
    f = out_path("giant_rock")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='gr_bg' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#191130'/>")
    emit(f, "    <stop offset='55%' stop-color='#3b1622'/>")
    emit(f, "    <stop offset='100%' stop-color='#12060d'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='gr_tail' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#ff2e1f' stop-opacity='0.15'/>")
    emit(f, "    <stop offset='55%' stop-color='#ff7b00' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='100%' stop-color='#fff275'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <radialGradient id='gr_rock' cx='42%' cy='38%' r='65%'>")
    emit(f, "    <stop offset='0%' stop-color='#7d6f75'/>")
    emit(f, "    <stop offset='60%' stop-color='#453b42'/>")
    emit(f, "    <stop offset='100%' stop-color='#211a21'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#gr_bg)'/>")
    # 夜空群星
    emit(f, "<circle cx='34' cy='142' r='2.5' fill='#fff6bf'/>")
    emit(f, "<circle cx='216' cy='42' r='2.5' fill='#c4e9ff'/>")
    emit(f, "<circle cx='188' cy='22' r='2' fill='#ffffff'/>")
    # 熊熊燃烧的宽阔陨石火焰尾流（从左上高速冲向右下）
    emit(f, "<path d='M0 16 L84 0 L204 94 L148 164 L0 64 Z' fill='url(#gr_tail)'/>")
    emit(f, "<path d='M16 4 L182 110 M6 36 L146 138 M52 0 L196 86' fill='none' stroke='#ffe670' stroke-width='4' stroke-linecap='round' opacity='0.8'/>")
    # 撞击前端炽白空气激波压缩弧
    emit(f, "<path d='M214 82 C232 116 218 162 178 176 C158 184 136 182 118 174' fill='none' stroke='#fff8b3' stroke-width='7' stroke-linecap='round'/>")
    emit(f, "<path d='M220 92 C234 122 222 162 184 176' fill='none' stroke='#ff5514' stroke-width='4' stroke-linecap='round'/>")
    # 巨型多面体陨石岩块主体（棱角分明、充满体量感）
    emit(f, "<polygon points='118,52 174,56 212,96 204,148 158,170 106,154 88,108' fill='url(#gr_rock)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>")
    # 岩块明暗切面
    emit(f, "<polygon points='118,52 174,56 154,104 106,96' fill='#8c7e85' opacity='0.55'/>")
    emit(f, "<polygon points='154,104 212,96 204,148 158,170' fill='#261d24' opacity='0.6'/>")
    # 岩石表面炽热发光的熔岩大裂缝
    emit(f, "<path d='M124 68 L148 98 L188 94 M148 98 L138 134 L164 158 M104 122 L138 134' fill='none' stroke='#ff4500' stroke-width='6' stroke-linecap='round' stroke-linejoin='round'/>")
    emit(f, "<path d='M124 68 L148 98 L188 94 M148 98 L138 134 L164 158' fill='none' stroke='#fff275' stroke-width='2.6' stroke-linecap='round' stroke-linejoin='round'/>")
    # 伴随陨落的炽热碎石块与火星
    emit(f, "<polygon points='54,88 74,84 78,100 58,106' fill='#594c54' stroke='#0b0f18' stroke-width='2.6'/>")
    emit(f, "<polygon points='92,32 108,28 112,42 96,44' fill='#594c54' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<circle cx='78' cy='132' r='4.5' fill='#ffae33'/>")
    emit(f, "<circle cx='226' cy='158' r='4' fill='#fff275'/>")
    svg_close(f)
}

# 31. grand_finale — 华丽收场：红绒帷幕聚光灯下璀璨绽放的王冠烟火与绝杀剑芒
function draw_grand_finale(    f) {
    f = out_path("grand_finale")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='gf_bg' cx='50%' cy='46%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#4a1c5e'/>")
    emit(f, "    <stop offset='55%' stop-color='#1c0b2e'/>")
    emit(f, "    <stop offset='100%' stop-color='#080412'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='gf_spot' x1='50%' y1='0%' x2='50%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fff8b3' stop-opacity='0.85'/>")
    emit(f, "    <stop offset='65%' stop-color='#ffd15c' stop-opacity='0.3'/>")
    emit(f, "    <stop offset='100%' stop-color='#ffd15c' stop-opacity='0.05'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='gf_curtain' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#7a0b1d'/>")
    emit(f, "    <stop offset='50%' stop-color='#d91e36'/>")
    emit(f, "    <stop offset='100%' stop-color='#6e091a'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#gf_bg)'/>")
    # 舞台中央金色聚光灯柱与舞台地板
    emit(f, "<polygon points='96,0 160,0 218,192 38,192' fill='url(#gf_spot)'/>")
    emit(f, "<ellipse cx='128' cy='174' rx='98' ry='18' fill='#381a4a' stroke='#f2c14e' stroke-width='2.8'/>")
    # 空中璀璨绽放的烟花星芒
    emit(f, "<path d='M128 84 L82 40 M128 84 L174 40 M128 84 L64 84 M128 84 L192 84 M128 84 L92 124 M128 84 L164 124' fill='none' stroke='#ffe066' stroke-width='3' stroke-dasharray='8 6' stroke-linecap='round'/>")
    emit(f, "<circle cx='82' cy='40' r='4.5' fill='#ff6bb5'/>")
    emit(f, "<circle cx='174' cy='40' r='4.5' fill='#5ef2ff'/>")
    emit(f, "<circle cx='66' cy='84' r='4' fill='#fff275'/>")
    emit(f, "<circle cx='190' cy='84' r='4' fill='#fff275'/>")
    # 舞台中心璀璨王冠徽记与横扫全场的银白绝杀剑芒
    emit(f, "<polygon points='88,118 80,68 108,92 128,54 148,92 176,68 168,118' fill='#ffd152' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<circle cx='80' cy='64' r='5' fill='#fff599' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='128' cy='50' r='6' fill='#ffffff' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='176' cy='64' r='5' fill='#fff599' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<path d='M36 144 Q128 110 220 56 Q142 126 52 156 Z' fill='#ffffff' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    # 左右两侧奢华猩红天鹅绒剧场大帷幕与金流苏绑带
    emit(f, "<path d='M0 0 L68 0 C58 58 46 112 24 192 L0 192 Z' fill='url(#gf_curtain)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<path d='M256 0 L188 0 C198 58 210 112 232 192 L256 192 Z' fill='url(#gf_curtain)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<path d='M0 98 Q28 110 52 94' fill='none' stroke='#ffd15c' stroke-width='5' stroke-linecap='round'/>")
    emit(f, "<path d='M256 98 Q228 110 204 94' fill='none' stroke='#ffd15c' stroke-width='5' stroke-linecap='round'/>")
    # 顶部红绒幕帘波浪边
    emit(f, "<path d='M0 0 L256 0 L256 20 Q224 38 192 20 Q160 38 128 20 Q96 38 64 20 Q32 38 0 20 Z' fill='#b8142c' stroke='#0b0f18' stroke-width='3.2'/>")
    emit(f, "<polygon points='128,130 133,142 146,144 134,150 128,162 122,150 110,144 123,142' fill='#ffffff'/>")
    svg_close(f)
}

# 32. hand_trick — 手上技法：漆黑露指皮手套灵巧翻飞三张翡翠暗牌与旋转银币轨迹
function draw_hand_trick(    f) {
    f = out_path("hand_trick")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ht_bg' cx='50%' cy='48%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#194a47'/>")
    emit(f, "    <stop offset='55%' stop-color='#0e232b'/>")
    emit(f, "    <stop offset='100%' stop-color='#060e14'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='ht_card' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#75ffd8'/>")
    emit(f, "    <stop offset='100%' stop-color='#179e7c'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ht_bg)'/>")
    # 灵巧指间戏法高速旋转金色轨线弧
    emit(f, "<path d='M36 96 C46 28 142 14 204 54 C228 70 230 104 206 122' fill='none' stroke='#ffe066' stroke-width='3.5' stroke-dasharray='10 6' stroke-linecap='round'/>")
    emit(f, "<path d='M48 112 C64 46 150 32 198 68' fill='none' stroke='#5ef5cc' stroke-width='2.6' opacity='0.75'/>")
    # 指缝间高速翻飞的三张发光翡翠暗牌（左、中、右扇形错落）
    emit(f, "<g transform='rotate(-26 76 66)'><rect x='54' y='34' width='44' height='64' rx='5' fill='url(#ht_card)' stroke='#0b0f18' stroke-width='3.2'/><polygon points='76,52 86,66 76,80 66,66' fill='#ffffff' stroke='#0b0f18' stroke-width='2'/></g>")
    emit(f, "<g transform='rotate(4 130 56)'><rect x='108' y='24' width='44' height='64' rx='5' fill='#f5faff' stroke='#0b0f18' stroke-width='3.2'/><polygon points='130,42 140,56 130,70 120,56' fill='#28d49c' stroke='#0b0f18' stroke-width='2'/></g>")
    emit(f, "<g transform='rotate(30 184 74)'><rect x='162' y='42' width='44' height='64' rx='5' fill='url(#ht_card)' stroke='#0b0f18' stroke-width='3.2'/><polygon points='184,60 194,74 184,88 174,74' fill='#ffe066' stroke='#0b0f18' stroke-width='2'/></g>")
    # 底部向上托举翻牌的漆黑露指皮手套魔术师之手
    emit(f, "<path d='M84 192 L82 148 L56 112 L72 104 L94 126 L94 88 L112 88 L114 122 L128 84 L146 86 L142 122 L162 96 L176 106 L154 148 L158 192 Z' fill='#222d38' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    # 露指手套肉色指尖段与金属手背扣
    emit(f, "<rect x='94' y='88' width='18' height='16' rx='6' fill='#e8bc96' stroke='#0b0f18' stroke-width='2.6'/>")
    emit(f, "<rect x='128' y='84' width='18' height='16' rx='6' fill='#e8bc96' stroke='#0b0f18' stroke-width='2.6'/>")
    emit(f, "<circle cx='120' cy='152' r='10' fill='#45e6b0' stroke='#0b0f18' stroke-width='2.6'/>")
    # 在指尖上方凌空翻转的金色硬币与闪烁星点
    emit(f, "<ellipse cx='206' cy='46' rx='12' ry='6' transform='rotate(-25 206 46)' fill='#ffd15c' stroke='#0b0f18' stroke-width='2.6'/>")
    emit(f, "<polygon points='46,56 50,46 54,56 64,60 54,64 50,74 46,64 36,60' fill='#ffffff'/>")
    emit(f, "<circle cx='216' cy='106' r='4' fill='#78ffe0'/>")
    svg_close(f)
}

# 33. havoc — 破灭：暗红雷火陨爆撕开蛛网猩红裂隙，碎瓦断链燃烧纸页四散炸飞
function draw_havoc(    f) {
    f = out_path("havoc")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='hv_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#8a1428'/>")
    emit(f, "    <stop offset='55%' stop-color='#2e0714'/>")
    emit(f, "    <stop offset='100%' stop-color='#0a0308'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='hv_core' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='35%' stop-color='#ffe055'/>")
    emit(f, "    <stop offset='72%' stop-color='#ff2a4b'/>")
    emit(f, "    <stop offset='100%' stop-color='#70081e' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#hv_bg)'/>")
    # 爆炸核心强光球与蛛网状猩红虚空裂纹
    emit(f, "<circle cx='128' cy='96' r='74' fill='url(#hv_core)'/>")
    emit(f, "<path d='M128 96 L18 22 M128 96 L238 26 M128 96 L24 170 M128 96 L232 168 M128 96 L128 8 M128 96 L128 184 M128 96 L12 96 M128 96 L244 96' fill='none' stroke='#ff6b35' stroke-width='3.5' stroke-linecap='round'/>")
    # 中央狂暴尖刺陨爆火球
    emit(f, "<polygon points='128,28 144,68 188,46 160,84 206,96 160,108 188,146 144,124 128,164 112,124 68,146 96,108 50,96 96,84 68,46 112,68' fill='#ff3847' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<polygon points='128,50 140,80 170,96 140,112 128,142 116,112 86,96 116,80' fill='#fff066' stroke='#0b0f18' stroke-width='2.4' stroke-linejoin='round'/>")
    emit(f, "<circle cx='128' cy='96' r='14' fill='#ffffff'/>")
    # 向四周炸飞的碎石瓦砾、断裂锁链与燃烧残牌
    emit(f, "<polygon points='28,44 58,34 62,56 36,64' fill='#382c3b' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='198,38 226,50 212,68 190,56' fill='#382c3b' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='34,132 60,126 54,154 26,148' fill='#4a3b4f' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<rect x='186' y='124' width='28' height='36' rx='3' transform='rotate(28 200 142)' fill='#2e161d' stroke='#ffae33' stroke-width='2.8'/>")
    # 崩断甩飞的铁链环
    emit(f, "<ellipse cx='74' cy='26' rx='10' ry='6' transform='rotate(-30 74 26)' fill='none' stroke='#b0c4d4' stroke-width='4'/>")
    emit(f, "<ellipse cx='186' cy='168' rx='10' ry='6' transform='rotate(25 186 168)' fill='none' stroke='#b0c4d4' stroke-width='4'/>")
    emit(f, "<circle cx='78' cy='164' r='4.5' fill='#ffe066'/>")
    emit(f, "<circle cx='182' cy='28' r='4.5' fill='#ffe066'/>")
    svg_close(f)
}

# 34. haze — 迷雾：重重叠叠诡谲青灰与荧光毒绿层云浓雾，深处隐现两双幽冷微光眼眸
function draw_haze(    f) {
    f = out_path("haze")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='hz_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#0e2429'/>")
    emit(f, "    <stop offset='55%' stop-color='#184038'/>")
    emit(f, "    <stop offset='100%' stop-color='#091716'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='hz_cloud1' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#276e57'/>")
    emit(f, "    <stop offset='50%' stop-color='#68e882'/>")
    emit(f, "    <stop offset='100%' stop-color='#1c5448'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='hz_cloud2' x1='0%' y1='0%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#3d6b75'/>")
    emit(f, "    <stop offset='50%' stop-color='#9ee8c4'/>")
    emit(f, "    <stop offset='100%' stop-color='#2a525c'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#hz_bg)'/>")
    # 远景第一层翻滚高空迷雾云带
    emit(f, "<path d='M-10 66 C26 32 74 36 104 56 C134 26 196 30 222 58 C240 48 258 54 266 68 L266 112 L-10 112 Z' fill='#1c4f44' stroke='#0b0f18' stroke-width='2.6' opacity='0.85'/>")
    # 迷雾深处幽冷窥视的两双发亮邪眸（一高一低，若隐若现）
    emit(f, "<polygon points='72,72 90,78 74,82' fill='#e8ff59' stroke='#0b0f18' stroke-width='1.5'/>")
    emit(f, "<polygon points='116,72 98,78 114,82' fill='#e8ff59' stroke='#0b0f18' stroke-width='1.5'/>")
    emit(f, "<polygon points='156,94 170,98 158,102' fill='#9eff6b' stroke='#0b0f18' stroke-width='1.4'/>")
    emit(f, "<polygon points='192,94 178,98 190,102' fill='#9eff6b' stroke='#0b0f18' stroke-width='1.4'/>")
    # 中景浓绿翻卷毒瘴云团
    emit(f, "<path d='M-14 128 C14 86 68 88 94 114 C122 80 184 82 212 114 C236 96 258 106 268 128 L268 164 L-14 164 Z' fill='url(#hz_cloud1)' stroke='#0b0f18' stroke-width='3.2' opacity='0.9'/>")
    # 螺旋翻涌雾气流带
    emit(f, "<path d='M20 96 C58 76 92 108 134 94 C172 82 204 102 238 86' fill='none' stroke='#b6ffd6' stroke-width='4' stroke-linecap='round' opacity='0.7'/>")
    emit(f, "<path d='M12 138 C64 118 112 152 164 132 C202 118 228 138 248 128' fill='none' stroke='#d9ff85' stroke-width='4.5' stroke-linecap='round' opacity='0.8'/>")
    # 前景厚重翻滚的灰绿迷雾波浪
    emit(f, "<path d='M-12 174 C18 136 68 142 96 164 C132 132 188 138 216 166 C238 150 258 158 268 176 L268 198 L-12 198 Z' fill='url(#hz_cloud2)' stroke='#0b0f18' stroke-width='3.4'/>")
    # 雾气中漂浮的荧光绿毒孢子微粒
    emit(f, "<circle cx='44' cy='54' r='4.5' fill='#b6ff5e' stroke='#0b0f18' stroke-width='1.6'/>")
    emit(f, "<circle cx='144' cy='46' r='5' fill='#d6ff75' stroke='#0b0f18' stroke-width='1.6'/>")
    emit(f, "<circle cx='216' cy='62' r='4' fill='#8cff66' stroke='#0b0f18' stroke-width='1.6'/>")
    emit(f, "<circle cx='126' cy='124' r='5.5' fill='#e6ff85' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='58' cy='154' r='4' fill='#ffffff'/>")
    emit(f, "<circle cx='204' cy='148' r='4' fill='#ffffff'/>")
    svg_close(f)
}

# 35. headbutt — 头槌：尖角铁盔猛烈前撞迸发金星冲击波
function draw_headbutt(    f) {
    f = out_path("headbutt")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='hb_bg' cx='66%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#7a2e14'/>")
    emit(f, "    <stop offset='55%' stop-color='#33120e'/>")
    emit(f, "    <stop offset='100%' stop-color='#12060a'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='hb_helm' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#c4d4e0'/>")
    emit(f, "    <stop offset='50%' stop-color='#667a8a'/>")
    emit(f, "    <stop offset='100%' stop-color='#27323d'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#hb_bg)'/>")
    # 左侧狂冲速度线
    emit(f, "<line x1='4' y1='58' x2='86' y2='58' stroke='#ff9e3d' stroke-width='4.5' stroke-linecap='round' opacity='0.7'/>")
    emit(f, "<line x1='12' y1='96' x2='72' y2='96' stroke='#ffe066' stroke-width='5.5' stroke-linecap='round' opacity='0.8'/>")
    emit(f, "<line x1='6' y1='136' x2='84' y2='136' stroke='#ff9e3d' stroke-width='4.5' stroke-linecap='round' opacity='0.7'/>")
    # 右侧猛烈撞击产生的三层弧形冲击波
    emit(f, "<path d='M188 18 C222 52 222 140 188 174' fill='none' stroke='#ff6b2b' stroke-width='5' stroke-linecap='round'/>")
    emit(f, "<path d='M206 32 C234 62 234 130 206 160' fill='none' stroke='#ffe055' stroke-width='4.5' stroke-linecap='round'/>")
    emit(f, "<path d='M222 52 C244 76 244 116 222 140' fill='none' stroke='#ffffff' stroke-width='3.5' stroke-linecap='round'/>")
    # 前冲低头猛撞的牛角重铁盔（侧面朝右狠撞姿态）
    # 后侧尖角
    emit(f, "<path d='M104 62 C92 32 108 16 140 18 C124 32 122 46 126 62 Z' fill='#ede0c8' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    # 铁盔主体与面甲
    emit(f, "<path d='M58 106 C58 62 96 42 146 54 C174 62 186 86 184 114 L172 148 L128 158 L76 144 Z' fill='url(#hb_helm)' stroke='#0b0f18' stroke-width='3.8' stroke-linejoin='round'/>")
    # 铁盔额心加固金铁鼻梁脊与目缝
    emit(f, "<path d='M124 52 C156 58 178 78 182 110 L166 112 C164 86 146 70 116 64 Z' fill='#f0b943' stroke='#0b0f18' stroke-width='3' stroke-linejoin='round'/>")
    emit(f, "<polygon points='136,96 174,104 166,118 134,110' fill='#141821' stroke='#0b0f18' stroke-width='2.6'/>")
    emit(f, "<polygon points='146,101 164,106 156,112' fill='#ff4747'/>")
    # 前侧粗壮弯曲尖角
    emit(f, "<path d='M96 86 C72 64 78 30 120 26 C104 44 106 62 118 82 Z' fill='#fff6e0' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<circle cx='106' cy='86' r='11' fill='#f0b943' stroke='#0b0f18' stroke-width='3'/>")
    # 额头撞击瞬间迸发的璀璨金星爆裂
    emit(f, "<polygon points='190,82 204,50 206,76 238,66 212,88 242,102 210,104 228,132 198,112 190,142 186,108 164,110 184,92 168,72' fill='#ffe64d' stroke='#0b0f18' stroke-width='2.4' stroke-linejoin='round'/>")
    emit(f, "<circle cx='194' cy='92' r='10' fill='#ffffff'/>")
    emit(f, "<polygon points='156,30 162,18 168,30 180,34 168,40 162,52 156,40 144,34' fill='#fff699' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<polygon points='164,158 169,148 174,158 184,162 174,166 169,176 164,166 154,162' fill='#fff699' stroke='#0b0f18' stroke-width='1.8'/>")
    svg_close(f)
}

# 36. hellraiser — 地狱狂徒：缠绕炙热铁链的带刺烈焰狼牙棒 + 背后烈火骷髅战旗剪影
function draw_hellraiser(    f) {
    f = out_path("hellraiser")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='hr_bg' cx='50%' cy='48%' r='72%'>")
    emit(f, "    <stop offset='0%' stop-color='#8c1a14'/>")
    emit(f, "    <stop offset='55%' stop-color='#36080d'/>")
    emit(f, "    <stop offset='100%' stop-color='#100307'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='hr_fire' x1='0%' y1='100%' x2='0%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#ff2214'/>")
    emit(f, "    <stop offset='55%' stop-color='#ff8811'/>")
    emit(f, "    <stop offset='100%' stop-color='#fff575'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#hr_bg)'/>")
    # 背后熊熊燃烧的狰狞烈火恶鬼/骷髅气焰剪影
    emit(f, "<path d='M56 176 C40 120 62 56 128 18 C194 56 216 120 200 176 Z' fill='url(#hr_fire)' opacity='0.35'/>")
    emit(f, "<circle cx='128' cy='76' r='36' fill='#ff5514' opacity='0.35'/>")
    emit(f, "<polygon points='108,68 122,76 108,82' fill='#fff575'/>")
    emit(f, "<polygon points='148,68 134,76 148,82' fill='#fff575'/>")
    # 狂暴斜擎的重型带刺烈焰狼牙重棒（左下至右上）
    emit(f, "<line x1='38' y1='174' x2='156' y2='76' stroke='#0b0f18' stroke-width='18' stroke-linecap='round'/>")
    emit(f, "<line x1='38' y1='174' x2='156' y2='76' stroke='#693622' stroke-width='10' stroke-linecap='round'/>")
    # 棒头漆黑铁球与四面狰狞长铁刺
    emit(f, "<polygon points='166,68 156,16 182,52' fill='#ffd875' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='176,60 226,28 194,76' fill='#ffd875' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='184,78 238,88 184,98' fill='#ffd875' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='166,88 202,132 152,96' fill='#ffd875' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<polygon points='146,64 114,32 158,48' fill='#ffd875' stroke='#0b0f18' stroke-width='2.8' stroke-linejoin='round'/>")
    emit(f, "<circle cx='164' cy='72' r='30' fill='#2b2730' stroke='#0b0f18' stroke-width='4'/>")
    # 狼牙棒头燃烧的赤红熔岩核心与外溢火舌
    emit(f, "<circle cx='164' cy='72' r='16' fill='url(#hr_fire)' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<path d='M138 56 C144 34 166 20 184 36 C198 48 202 74 188 94' fill='none' stroke='#ffae2b' stroke-width='4.5' stroke-linecap='round'/>")
    # 缠绕在棒身并向外甩动的炙热发光铁链
    emit(f, "<path d='M52 142 Q96 148 118 110 Q144 136 196 154' fill='none' stroke='#0b0f18' stroke-width='10' stroke-dasharray='12 6' stroke-linecap='round'/>")
    emit(f, "<path d='M52 142 Q96 148 118 110 Q144 136 196 154' fill='none' stroke='#ff7b29' stroke-width='5' stroke-dasharray='12 6' stroke-linecap='round'/>")
    emit(f, "<circle cx='48' cy='72' r='4.5' fill='#ffdf5e'/>")
    emit(f, "<circle cx='220' cy='132' r='4.5' fill='#ff7b29'/>")
    emit(f, "<circle cx='96' cy='46' r='3.5' fill='#ffffff'/>")
    svg_close(f)
}

# 37. hemokinesis — 御血术：苍白纤手向上虚握，凝练三条螺旋腾跃的锋利亮猩红血矛
function draw_hemokinesis(    f) {
    f = out_path("hemokinesis")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='hk_bg' cx='50%' cy='48%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#6e0d24'/>")
    emit(f, "    <stop offset='55%' stop-color='#260511'/>")
    emit(f, "    <stop offset='100%' stop-color='#0a0207'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='hk_blood' x1='0%' y1='100%' x2='0%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#8c071b'/>")
    emit(f, "    <stop offset='55%' stop-color='#ff1e3c'/>")
    emit(f, "    <stop offset='100%' stop-color='#ff94a8'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#hk_bg)'/>")
    # 涌动猩红血能法阵光环
    emit(f, "<ellipse cx='128' cy='112' rx='84' ry='30' fill='none' stroke='#ff2e4c' stroke-width='3' stroke-dasharray='10 6' opacity='0.7'/>")
    emit(f, "<circle cx='128' cy='86' r='54' fill='#ff1e3c' opacity='0.2'/>")
    # 左翼腾跃的弯曲血矛
    emit(f, "<path d='M92 132 C56 116 42 78 52 28 C68 58 76 86 100 112 Z' fill='url(#hk_blood)' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<path d='M58 46 Q68 80 90 112' fill='none' stroke='#ffd4dc' stroke-width='2.4' stroke-linecap='round'/>")
    # 右翼腾跃的弯曲血矛
    emit(f, "<path d='M164 132 C200 116 214 78 204 28 C188 58 180 86 156 112 Z' fill='url(#hk_blood)' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<path d='M198 46 Q188 80 166 112' fill='none' stroke='#ffd4dc' stroke-width='2.4' stroke-linecap='round'/>")
    # 中央笔直冲天的巨型螺旋血枪
    emit(f, "<path d='M116 124 L112 64 L128 12 L144 64 L140 124 Z' fill='url(#hk_blood)' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<path d='M128 24 L128 110' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round' opacity='0.85'/>")
    # 环绕血枪螺旋升腾的液态血缎
    emit(f, "<path d='M86 120 C102 96 156 100 166 78 C174 62 146 56 118 64' fill='none' stroke='#ff4764' stroke-width='5' stroke-linecap='round'/>")
    # 底部苍白纤手向上虚握操控血液
    emit(f, "<path d='M98 192 L94 156 L78 134 L90 126 L106 144 L106 116 L118 116 L120 142 L130 114 L142 116 L140 144 L156 128 L168 138 L152 160 L154 192 Z' fill='#e8dce3' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    # 飘浮在半空的晶莹亮红血珠
    emit(f, "<path d='M36 96 C42 106 44 114 36 118 C28 114 30 106 36 96 Z' fill='#ff3352' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<path d='M220 96 C226 106 228 114 220 118 C212 114 214 106 220 96 Z' fill='#ff3352' stroke='#0b0f18' stroke-width='2.2'/>")
    emit(f, "<circle cx='88' cy='42' r='4.5' fill='#ff6b85' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='168' cy='42' r='4.5' fill='#ff6b85' stroke='#0b0f18' stroke-width='1.8'/>")
    svg_close(f)
}

# 38. hidden_daggers — 隐秘匕首：暗绿风衣宽袖微扬，阴影下悄然滑出两柄冷冽双锋暗匕
function draw_hidden_daggers(    f) {
    f = out_path("hidden_daggers")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='hd_bg' cx='56%' cy='52%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#19423c'/>")
    emit(f, "    <stop offset='55%' stop-color='#0c1f24'/>")
    emit(f, "    <stop offset='100%' stop-color='#050a10'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='hd_cloak' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#276959'/>")
    emit(f, "    <stop offset='55%' stop-color='#143d36'/>")
    emit(f, "    <stop offset='100%' stop-color='#0a1f1e'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='hd_steel' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#82a8b5'/>")
    emit(f, "    <stop offset='60%' stop-color='#e6fbff'/>")
    emit(f, "    <stop offset='100%' stop-color='#ffffff'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#hd_bg)'/>")
    # 阴影幽光暗纹
    emit(f, "<circle cx='178' cy='104' r='62' fill='#3cf2c4' opacity='0.14'/>")
    # 暗绿镶金风衣宽袖（从左上斜披向下，袖口幽深）
    emit(f, "<path d='M0 16 L128 0 L158 58 L138 148 L0 128 Z' fill='url(#hd_cloak)' stroke='#0b0f18' stroke-width='3.8' stroke-linejoin='round'/>")
    # 袖口金绿刺绣饰边与袖内幽暗深影
    emit(f, "<path d='M120 8 L154 58 L132 146' fill='none' stroke='#f0c14b' stroke-width='4.5' stroke-linecap='round' stroke-linejoin='round'/>")
    emit(f, "<ellipse cx='138' cy='96' rx='18' ry='48' transform='rotate(12 138 96)' fill='#070c12' stroke='#0b0f18' stroke-width='3'/>")
    # 披风布料褶皱线
    emit(f, "<path d='M18 48 Q72 44 120 62 M10 88 Q68 84 114 104' fill='none' stroke='#359e84' stroke-width='2.8' stroke-linecap='round'/>")
    # 从袖口阴影中悄然滑出的第一柄细窄暗匕（朝右上寒光闪动）
    emit(f, "<polygon points='124,78 238,44 144,96 128,90' fill='url(#hd_steel)' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<line x1='138' y1='84' x2='218' y2='54' stroke='#2c6e7a' stroke-width='2.2'/>")
    # 从袖口下缘悄然滑出的第二柄冷冽暗匕（朝右下交叉潜出）
    emit(f, "<polygon points='122,110 234,154 136,128 122,122' fill='url(#hd_steel)' stroke='#0b0f18' stroke-width='3.2' stroke-linejoin='round'/>")
    emit(f, "<line x1='136' y1='118' x2='214' y2='146' stroke='#2c6e7a' stroke-width='2.2'/>")
    # 两柄暗匕滑出时的静谧青白轨迹线
    emit(f, "<line x1='154' y1='64' x2='218' y2='44' stroke='#78ffe0' stroke-width='2.2' stroke-dasharray='6 5'/>")
    emit(f, "<line x1='154' y1='134' x2='216' y2='156' stroke='#78ffe0' stroke-width='2.2' stroke-dasharray='6 5'/>")
    # 匕首锋尖冷冽十字星芒（高对比聚焦点）
    emit(f, "<polygon points='234,44 238,26 242,44 254,44 242,48 238,62 234,48 220,44' fill='#ffffff' stroke='#0b0f18' stroke-width='1.5'/>")
    emit(f, "<polygon points='230,152 234,138 238,152 250,154 238,158 234,170 230,158 218,154' fill='#a6ffeb' stroke='#0b0f18' stroke-width='1.5'/>")
    emit(f, "<circle cx='186' cy='96' r='3.5' fill='#fff280'/>")
    svg_close(f)
}

# 39. howl_from_beyond — 彼岸咆哮：半透明幽蓝冥界巨狼首级仰天怒嚎，爆发锯齿灵魂声波
function draw_howl_from_beyond(    f) {
    f = out_path("howl_from_beyond")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='hfb_bg' cx='46%' cy='48%' r='72%'>")
    emit(f, "    <stop offset='0%' stop-color='#1e4c66'/>")
    emit(f, "    <stop offset='55%' stop-color='#121c3b'/>")
    emit(f, "    <stop offset='100%' stop-color='#060712'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='hfb_wolf' x1='0%' y1='100%' x2='100%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#2b5cff'/>")
    emit(f, "    <stop offset='55%' stop-color='#6bf2ff'/>")
    emit(f, "    <stop offset='100%' stop-color='#e6ffff'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#hfb_bg)'/>")
    # 冥界圆月背景
    emit(f, "<circle cx='194' cy='46' r='34' fill='#8cf5ff' opacity='0.22'/>")
    # 从巨狼张开的怒嚎大口向右上辐射的层层锯齿冥界灵魂声波
    emit(f, "<path d='M138 56 L154 38 L162 56 L180 44 L178 66 L198 62 L188 82 L208 86 L190 100' fill='none' stroke='#a6ffff' stroke-width='3.6' stroke-linejoin='round' stroke-linecap='round'/>")
    emit(f, "<path d='M152 24 C194 26 226 62 224 108' fill='none' stroke='#5ce6ff' stroke-width='4.5' stroke-dasharray='12 7' stroke-linecap='round' opacity='0.85'/>")
    emit(f, "<path d='M172 10 C222 18 248 64 244 124' fill='none' stroke='#9b6bff' stroke-width='4' stroke-dasharray='10 8' stroke-linecap='round' opacity='0.75'/>")
    # 幽蓝冥界巨狼仰头咆哮剪影（左侧斜仰向右上长啸）
    emit(f, "<path d='M12 192 L28 118 L48 92 L46 42 L74 66 L98 54 L148 34 L156 50 L118 76 L158 84 L150 102 L110 102 L124 138 L94 148 L106 192 Z' fill='url(#hfb_wolf)' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    # 冥狼尖锐幽魂鬃毛线条与阴森空洞发亮狼眼
    emit(f, "<path d='M36 138 L68 122 L54 156 L84 142' fill='none' stroke='#0b0f18' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'/>")
    emit(f, "<polygon points='84,68 102,60 94,74' fill='#ffffff' stroke='#0b0f18' stroke-width='2'/>")
    # 张开的怒嚎巨口内发光獠牙
    emit(f, "<polygon points='128,46 136,60 142,42' fill='#ffffff' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<polygon points='132,96 140,80 146,98' fill='#ffffff' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='126' cy='76' r='12' fill='#ffffff' opacity='0.85'/>")
    # 声波中飘散的苍白幽魂星点
    emit(f, "<path d='M196 124 C204 134 206 144 198 150 C190 146 190 134 196 124 Z' fill='#b8f9ff' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='226' cy='38' r='4.5' fill='#ffffff'/>")
    emit(f, "<circle cx='236' cy='84' r='4' fill='#a87bff'/>")
    emit(f, "<circle cx='178' cy='148' r='3.5' fill='#70f5ff'/>")
    svg_close(f)
}

# 40. impervious — 岿然不动：巍峨厚重的黑曜石金铁要塞巨盾门楼屹立不倒，箭雨火球尽数弹碎
function draw_impervious(    f) {
    f = out_path("impervious")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='im_bg' cx='50%' cy='55%' r='72%'>")
    emit(f, "    <stop offset='0%' stop-color='#4a3a22'/>")
    emit(f, "    <stop offset='55%' stop-color='#1e1c26'/>")
    emit(f, "    <stop offset='100%' stop-color='#090a12'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='im_fort' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#7c8fa3'/>")
    emit(f, "    <stop offset='50%' stop-color='#3d4959'/>")
    emit(f, "    <stop offset='100%' stop-color='#1d232e'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='im_gold' x1='0%' y1='0%' x2='100%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#fff2a8'/>")
    emit(f, "    <stop offset='50%' stop-color='#f0b943'/>")
    emit(f, "    <stop offset='100%' stop-color='#9c6817'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#im_bg)'/>")
    # 坚不可摧的金光穹顶绝对防御壁垒弧
    emit(f, "<path d='M16 178 C24 44 82 14 128 14 C174 14 232 44 240 178' fill='none' stroke='#ffd452' stroke-width='6' opacity='0.65'/>")
    emit(f, "<path d='M30 178 C38 60 88 30 128 30 C168 30 218 60 226 178' fill='#ffcf40' opacity='0.14'/>")
    # 如山岳般稳立的要塞堡垒垛口巨盾主体
    emit(f, "<path d='M56 184 L56 44 L80 44 L80 62 L104 62 L104 38 L152 38 L152 62 L176 62 L176 44 L200 44 L200 184 Z' fill='url(#im_fort)' stroke='#0b0f18' stroke-width='4' stroke-linejoin='round'/>")
    # 堡垒厚重镶金十字加强钢梁与铆钉门扉
    emit(f, "<rect x='64' y='74' width='128' height='16' fill='url(#im_gold)' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<rect x='118' y='44' width='20' height='136' fill='url(#im_gold)' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<path d='M92 184 L92 126 C92 104 164 104 164 126 L164 184 Z' fill='#262e3d' stroke='#0b0f18' stroke-width='3.4'/>")
    emit(f, "<circle cx='128' cy='82' r='12' fill='#fff2a8' stroke='#0b0f18' stroke-width='2.8'/>")
    emit(f, "<circle cx='78' cy='114' r='4.5' fill='#ffd15c' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<circle cx='178' cy='114' r='4.5' fill='#ffd15c' stroke='#0b0f18' stroke-width='2'/>")
    # 外侧被金色护盾弹碎折断的飞箭与炸散火星
    emit(f, "<line x1='8' y1='56' x2='44' y2='76' stroke='#ff5757' stroke-width='4.5' stroke-linecap='round'/>")
    emit(f, "<polygon points='46,76 34,62 48,68 58,58 54,74 64,84 48,82 40,92' fill='#fff275' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<line x1='248' y1='64' x2='210' y2='82' stroke='#ff5757' stroke-width='4.5' stroke-linecap='round'/>")
    emit(f, "<polygon points='208,82 198,68 212,74 222,64 218,80 228,90 212,88 202,98' fill='#fff275' stroke='#0b0f18' stroke-width='1.8'/>")
    # 坚石地基
    emit(f, "<rect x='0' y='178' width='256' height='14' fill='#141821' stroke='#0b0f18' stroke-width='2.8'/>")
    svg_close(f)
}

# 41. infernal_blade — 地狱之刃：黑曜石锯齿熔岩巨剑从炙热地裂法阵中破土升起
function draw_infernal_blade(    f) {
    f = out_path("infernal_blade")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ib_bg' cx='50%' cy='60%' r='72%'>")
    emit(f, "    <stop offset='0%' stop-color='#821c10'/>")
    emit(f, "    <stop offset='55%' stop-color='#30090d'/>")
    emit(f, "    <stop offset='100%' stop-color='#0d0308'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='ib_lava' x1='0%' y1='100%' x2='0%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#ff2200'/>")
    emit(f, "    <stop offset='50%' stop-color='#ff8800'/>")
    emit(f, "    <stop offset='100%' stop-color='#fff685'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ib_bg)'/>")
    # 底部炙热地裂召唤法阵与向上喷涌的炽光柱
    emit(f, "<ellipse cx='128' cy='166' rx='98' ry='22' fill='#ff4500' opacity='0.45' stroke='#ffd452' stroke-width='3'/>")
    emit(f, "<ellipse cx='128' cy='166' rx='62' ry='12' fill='#ffe047' opacity='0.7'/>")
    # 缠绕剑身螺旋升腾的狂暴火舌
    emit(f, "<path d='M76 164 C66 116 96 92 128 74 C162 56 172 34 154 14 C188 42 184 82 152 106 C178 124 186 146 176 166 Z' fill='url(#ib_lava)' opacity='0.7' stroke='#0b0f18' stroke-width='2.4'/>")
    # 竖立冲天的黑曜石锯齿地狱巨剑（剑身 + 熔岩血槽 + 恶魔双角护手）
    emit(f, "<path d='M128 8 L152 44 L142 58 L156 76 L144 92 L156 110 L144 126 L112 126 L100 110 L112 92 L100 76 L114 58 L104 44 Z' fill='#261b24' stroke='#0b0f18' stroke-width='3.8' stroke-linejoin='round'/>")
    # 剑脊流淌的炽黄发光熔岩符文脉络
    emit(f, "<polygon points='128,22 136,52 132,120 124,120 120,52' fill='url(#ib_lava)' stroke='#0b0f18' stroke-width='2'/>")
    emit(f, "<line x1='128' y1='32' x2='128' y2='114' stroke='#ffffff' stroke-width='2.6' stroke-linecap='round'/>")
    # 狰狞恶魔翼状黑金护手与剑柄
    emit(f, "<path d='M78 118 L110 126 L146 126 L178 118 L164 140 L128 136 L92 140 Z' fill='#d94e26' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<circle cx='128' cy='131' r='9' fill='#fff275' stroke='#0b0f18' stroke-width='2.6'/>")
    emit(f, "<rect x='120' y='138' width='16' height='30' rx='3' fill='#3b161b' stroke='#0b0f18' stroke-width='3'/>")
    emit(f, "<polygon points='128,178 140,166 116,166' fill='#ffd15c' stroke='#0b0f18' stroke-width='2.8'/>")
    # 剑尖升腾星火与裂地飞岩
    emit(f, "<polygon points='46,144 64,136 62,154' fill='#3d2429' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<polygon points='210,144 192,136 196,154' fill='#3d2429' stroke='#0b0f18' stroke-width='2.4'/>")
    emit(f, "<circle cx='78' cy='46' r='4.5' fill='#ffdf5e'/>")
    emit(f, "<circle cx='182' cy='42' r='4' fill='#ff7b29'/>")
    emit(f, "<circle cx='128' cy='8' r='4' fill='#ffffff'/>")
    svg_close(f)
}

# 42. inferno — 狱火：地狱裂谷深渊喷涌旋转的赤红岩浆火柱
function draw_inferno(    f) {
    f = out_path("inferno")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <linearGradient id='in_bg' x1='0%' y1='0%' x2='0%' y2='100%'>")
    emit(f, "    <stop offset='0%' stop-color='#26050b'/>")
    emit(f, "    <stop offset='55%' stop-color='#691014'/>")
    emit(f, "    <stop offset='100%' stop-color='#ff4500'/>")
    emit(f, "  </linearGradient>")
    emit(f, "  <linearGradient id='in_pillar' x1='0%' y1='100%' x2='0%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='30%' stop-color='#fff059'/>")
    emit(f, "    <stop offset='70%' stop-color='#ff5e14'/>")
    emit(f, "    <stop offset='100%' stop-color='#b80c1f'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#in_bg)'/>")
    # 冲天旋转的赤红金黄狱火龙卷巨柱
    emit(f, "<path d='M78 192 C66 138 56 82 32 0 L224 0 C200 82 190 138 178 192 Z' fill='#ff3b14' opacity='0.55'/>")
    emit(f, "<path d='M94 192 C86 136 74 74 64 0 L192 0 C182 74 170 136 162 192 Z' fill='url(#in_pillar)' stroke='#0b0f18' stroke-width='3.2'/>")
    # 火柱内部高速螺旋上升的炽白火焰漩涡环带
    emit(f, "<path d='M78 156 Q128 174 178 148' fill='none' stroke='#fff8b3' stroke-width='6' stroke-linecap='round'/>")
    emit(f, "<path d='M72 114 Q128 134 184 106' fill='none' stroke='#ffe047' stroke-width='6.5' stroke-linecap='round'/>")
    emit(f, "<path d='M62 70 Q128 92 194 62' fill='none' stroke='#ff9e2c' stroke-width='6' stroke-linecap='round'/>")
    emit(f, "<path d='M52 28 Q128 50 204 20' fill='none' stroke='#ff5514' stroke-width='5.5' stroke-linecap='round'/>")
    # 中轴炽白核心火芯
    emit(f, "<path d='M114 192 L106 82 L128 18 L150 82 L142 192 Z' fill='#ffffff' opacity='0.78'/>")
    # 左右两侧漆黑锯齿状地狱裂谷绝壁剪影（被火光照出赤红边缘）
    emit(f, "<path d='M0 78 L34 94 L56 128 L86 154 L94 192 L0 192 Z' fill='#1c090e' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<path d='M256 78 L222 94 L200 128 L170 154 L162 192 L256 192 Z' fill='#1c090e' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<path d='M34 94 L56 128 L86 154' fill='none' stroke='#ff7b29' stroke-width='3' stroke-linecap='round'/>")
    emit(f, "<path d='M222 94 L200 128 L170 154' fill='none' stroke='#ff7b29' stroke-width='3' stroke-linecap='round'/>")
    # 漫天升腾的火山灰与炽亮岩浆火星
    emit(f, "<circle cx='34' cy='46' r='5' fill='#ffdf5e' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='222' cy='42' r='5' fill='#ffdf5e' stroke='#0b0f18' stroke-width='1.8'/>")
    emit(f, "<circle cx='54' cy='76' r='4' fill='#ff6b2b'/>")
    emit(f, "<circle cx='204' cy='74' r='4' fill='#ff6b2b'/>")
    emit(f, "<circle cx='128' cy='102' r='6' fill='#ffffff'/>")
    svg_close(f)
}

# 43. infinite_blades — 无尽刀刃：中央旋转翡翠时空法阵洞开，无数飞刃如潮向四方辐射飞出
function draw_infinite_blades(    f) {
    f = out_path("infinite_blades")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='ibd_bg' cx='50%' cy='50%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#195c4e'/>")
    emit(f, "    <stop offset='55%' stop-color='#0d292d'/>")
    emit(f, "    <stop offset='100%' stop-color='#060e14'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <radialGradient id='ibd_portal' cx='50%' cy='50%' r='50%'>")
    emit(f, "    <stop offset='0%' stop-color='#ffffff'/>")
    emit(f, "    <stop offset='40%' stop-color='#75ffdb'/>")
    emit(f, "    <stop offset='80%' stop-color='#18a882'/>")
    emit(f, "    <stop offset='100%' stop-color='#0c3d38' stop-opacity='0'/>")
    emit(f, "  </radialGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#ibd_bg)'/>")
    # 中央洞开的旋转翡翠时空武器库传送门与双层符文圆环
    emit(f, "<circle cx='128' cy='96' r='58' fill='url(#ibd_portal)'/>")
    emit(f, "<circle cx='128' cy='96' r='46' fill='none' stroke='#a8ffe8' stroke-width='3.5' stroke-dasharray='10 6'/>")
    emit(f, "<circle cx='128' cy='96' r='30' fill='#0e3b38' stroke='#64ffd4' stroke-width='3'/>")
    emit(f, "<polygon points='128,74 148,96 128,118 108,96' fill='#ffffff' opacity='0.85'/>")
    # 八方辐射疾射而出的无尽银青飞刃阵列（360 度源源不断涌出）
    emit(f, "<g transform='rotate(0 128 96)'><polygon points='128,8 136,42 128,54 120,42' fill='#eefcff' stroke='#0b0f18' stroke-width='2.6'/></g>")
    emit(f, "<g transform='rotate(45 128 96)'><polygon points='128,4 136,40 128,52 120,40' fill='#c4fbff' stroke='#0b0f18' stroke-width='2.6'/></g>")
    emit(f, "<g transform='rotate(90 128 96)'><polygon points='128,-8 136,34 128,48 120,34' fill='#eefcff' stroke='#0b0f18' stroke-width='2.6'/></g>")
    emit(f, "<g transform='rotate(135 128 96)'><polygon points='128,4 136,40 128,52 120,40' fill='#c4fbff' stroke='#0b0f18' stroke-width='2.6'/></g>")
    emit(f, "<g transform='rotate(180 128 96)'><polygon points='128,8 136,42 128,54 120,42' fill='#eefcff' stroke='#0b0f18' stroke-width='2.6'/></g>")
    emit(f, "<g transform='rotate(225 128 96)'><polygon points='128,4 136,40 128,52 120,40' fill='#c4fbff' stroke='#0b0f18' stroke-width='2.6'/></g>")
    emit(f, "<g transform='rotate(270 128 96)'><polygon points='128,-8 136,34 128,48 120,34' fill='#eefcff' stroke='#0b0f18' stroke-width='2.6'/></g>")
    emit(f, "<g transform='rotate(315 128 96)'><polygon points='128,4 136,40 128,52 120,40' fill='#c4fbff' stroke='#0b0f18' stroke-width='2.6'/></g>")
    # 交错二层小飞匕（增强“无尽密集”纵深感）
    emit(f, "<g transform='rotate(22 128 96)'><polygon points='128,24 133,48 128,56 123,48' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/></g>")
    emit(f, "<g transform='rotate(112 128 96)'><polygon points='128,16 133,44 128,52 123,44' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/></g>")
    emit(f, "<g transform='rotate(202 128 96)'><polygon points='128,24 133,48 128,56 123,48' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/></g>")
    emit(f, "<g transform='rotate(292 128 96)'><polygon points='128,16 133,44 128,52 123,44' fill='#ffd166' stroke='#0b0f18' stroke-width='2'/></g>")
    # 中心无限符号 ∞ 发光核心
    emit(f, "<path d='M110 96 C110 86 122 86 128 96 C134 106 146 106 146 96 C146 86 134 86 128 96 C122 106 110 106 110 96 Z' fill='none' stroke='#ffffff' stroke-width='4.5' stroke-linecap='round'/>")
    svg_close(f)
}

# 44. inflame — 燃烧：战士胸膛心脏燃起炽烈金红圣火，狂暴斗气化作火焰双翼喷薄而出
function draw_inflame(    f) {
    f = out_path("inflame")
    svg_open(f)
    emit(f, "<defs>")
    emit(f, "  <radialGradient id='if_bg' cx='50%' cy='55%' r='70%'>")
    emit(f, "    <stop offset='0%' stop-color='#8c2210'/>")
    emit(f, "    <stop offset='55%' stop-color='#360a0e'/>")
    emit(f, "    <stop offset='100%' stop-color='#100408'/>")
    emit(f, "  </radialGradient>")
    emit(f, "  <linearGradient id='if_aura' x1='0%' y1='100%' x2='0%' y2='0%'>")
    emit(f, "    <stop offset='0%' stop-color='#ff2214'/>")
    emit(f, "    <stop offset='55%' stop-color='#ff8c1a'/>")
    emit(f, "    <stop offset='100%' stop-color='#fff680'/>")
    emit(f, "  </linearGradient>")
    emit(f, "</defs>")
    emit(f, "<rect width='256' height='192' fill='url(#if_bg)'/>")
    # 冲天喷薄的巨型金红火焰斗气双翼轮廓
    emit(f, "<path d='M128 168 C68 164 26 122 18 54 C42 74 56 68 62 32 C84 62 104 66 128 14 C152 66 172 62 194 32 C200 68 214 74 238 54 C230 122 188 164 128 168 Z' fill='url(#if_aura)' stroke='#0b0f18' stroke-width='3.4' stroke-linejoin='round'/>")
    emit(f, "<path d='M128 158 C84 152 54 118 48 72 C68 88 86 78 96 52 C110 74 118 74 128 38 C138 74 146 74 160 52 C170 78 188 88 208 72 C202 118 172 152 128 158 Z' fill='#ffe047' opacity='0.85'/>")
    # 中央昂首握拳的战士漆黑金边剪影（从体内爆发无限力量）
    emit(f, "<path d='M86 192 L92 132 L68 106 L82 92 L106 112 L106 96 C106 80 150 80 150 96 L150 112 L174 92 L188 106 L164 132 L170 192 Z' fill='#24121a' stroke='#0b0f18' stroke-width='3.6' stroke-linejoin='round'/>")
    emit(f, "<circle cx='128' cy='70' r='16' fill='#24121a' stroke='#0b0f18' stroke-width='3.4'/>")
    # 战士双目燃起战意金焰
    emit(f, "<polygon points='118,68 125,72 118,74' fill='#fff685'/>")
    emit(f, "<polygon points='138,68 131,72 138,74' fill='#fff685'/>")
    # 胸口熊熊燃烧的炽白金红斗气心核与向外迸射的热浪纹
    emit(f, "<path d='M128 102 C142 116 148 130 142 146 C138 156 132 162 128 162 C124 162 118 156 114 146 C108 130 114 116 128 102 Z' fill='#ff5514' stroke='#ffe047' stroke-width='3'/>")
    emit(f, "<path d='M128 116 C136 126 138 138 134 148 C132 152 124 152 122 148 C118 138 120 126 128 116 Z' fill='#ffffff'/>")
    # 四周飘升的炽热战意火点
    emit(f, "<circle cx='44' cy='28' r='4.5' fill='#fff275'/>")
    emit(f, "<circle cx='212' cy='28' r='4.5' fill='#fff275'/>")
    emit(f, "<circle cx='128' cy='10' r='4' fill='#ffffff'/>")
    emit(f, "<circle cx='34' cy='132' r='4' fill='#ff8c24'/>")
    emit(f, "<circle cx='222' cy='132' r='4' fill='#ff8c24'/>")
    svg_close(f)
}

BEGIN {
    init_vars()
    draw_dagger_throw()
    draw_dark_embrace()
    draw_dash()
    draw_deadly_poison()
    draw_defend_silent()
    draw_deflect()
    draw_demon_form()
    draw_dismantle()
    draw_dodge_and_roll()
    draw_dominate()
    draw_drum_of_battle()
    draw_echoing_slash()
    draw_envenom()
    draw_escape_plan()
    draw_evil_eye()
    draw_expect_a_fight()
    draw_expertise()
    draw_expose()
    draw_fan_of_knives()
    draw_feed()
    draw_feel_no_pain()
    draw_fiend_fire()
    draw_fight_me()
    draw_finisher()
    draw_flame_barrier()
    draw_flechettes()
    draw_flick_flack()
    draw_footwork()
    draw_forgotten_ritual()
    draw_giant_rock()
    draw_grand_finale()
    draw_hand_trick()
    draw_havoc()
    draw_haze()
    draw_headbutt()
    draw_hellraiser()
    draw_hemokinesis()
    draw_hidden_daggers()
    draw_howl_from_beyond()
    draw_impervious()
    draw_infernal_blade()
    draw_inferno()
    draw_infinite_blades()
    draw_inflame()
    print "已成功生成 Batch 2 全部 44 张独立卡牌矢量插画！"
}
