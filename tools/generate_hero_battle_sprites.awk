#!/usr/bin/awk -f
# Phase 6.1：生成 6 位英雄专属透明底全身战斗角色立绘 SVG（3 近战 + 3 远程，武器与轮廓一眼区分！）
BEGIN {
    dir = "game/assets/art/heroes"
    system("mkdir -p " dir)

    # 1. 裂穹碎星 · 雷恩（近战重斩：炽炎巨斧 + 烈焰披风 + 破甲重铠）
    write_svg(dir "/battle_raine.svg",
        "<defs>" \
        "  <linearGradient id='cloak' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#dc2626'/><stop offset='100%' stop-color='#7f1d1d'/></linearGradient>" \
        "  <linearGradient id='armor' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#64748b'/><stop offset='100%' stop-color='#1e293b'/></linearGradient>" \
        "  <linearGradient id='axe' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#fef08a'/><stop offset='50%' stop-color='#f97316'/><stop offset='100%' stop-color='#b91c1c'/></linearGradient>" \
        "  <radialGradient id='aura' cx='50%' cy='55%' r='48%'><stop offset='0%' stop-color='#f97316' stop-opacity='0.34'/><stop offset='100%' stop-color='#f97316' stop-opacity='0'/></radialGradient>" \
        "</defs>" \
        "<ellipse cx='145' cy='190' rx='105' ry='115' fill='url(#aura)'/>" \
        "<!-- 烈焰披风 -->" \
        "<path d='M 98 108 Q 52 162 42 256 L 122 246 Q 118 170 132 114 Z' fill='url(#cloak)' stroke='#1c0a0a' stroke-width='4'/>" \
        "<!-- 战靴与双腿 -->" \
        "<path d='M 108 214 L 94 282 L 116 286 L 128 224 Z' fill='#1e293b' stroke='#0f172a' stroke-width='4'/>" \
        "<path d='M 142 214 L 160 282 L 184 284 L 164 218 Z' fill='#334155' stroke='#0f172a' stroke-width='4'/>" \
        "<rect x='88' y='276' width='34' height='16' rx='5' fill='#b45309' stroke='#0f172a' stroke-width='3.5'/>" \
        "<rect x='154' y='276' width='36' height='16' rx='5' fill='#b45309' stroke='#0f172a' stroke-width='3.5'/>" \
        "<!-- 破甲重铠躯干与肩甲 -->" \
        "<polygon points='102,110 166,110 158,218 110,218' fill='url(#armor)' stroke='#0f172a' stroke-width='4.5'/>" \
        "<path d='M 110 138 L 158 138 M 114 166 L 154 166' stroke='#f59e0b' stroke-width='3.5'/>" \
        "<polygon points='80,104 118,96 116,136 84,132' fill='#475569' stroke='#f59e0b' stroke-width='3.5'/>" \
        "<polygon points='150,96 188,104 184,132 152,136' fill='#475569' stroke='#f59e0b' stroke-width='3.5'/>" \
        "<!-- 战盔与炽热双眸 -->" \
        "<path d='M 108 72 Q 134 42 160 72 L 158 106 L 110 106 Z' fill='#334155' stroke='#0f172a' stroke-width='4'/>" \
        "<polygon points='134,30 144,64 124,64' fill='#ef4444' stroke='#7f1d1d' stroke-width='3'/>" \
        "<rect x='116' y='80' width='36' height='10' rx='3' fill='#090d16'/>" \
        "<circle cx='126' cy='85' r='3.5' fill='#fde047'/><circle cx='144' cy='85' r='3.5' fill='#fde047'/>" \
        "<!-- 炽炎裂穹巨斧 -->" \
        "<line x1='128' y1='212' x2='228' y2='62' stroke='#78350f' stroke-width='11' stroke-linecap='round'/>" \
        "<line x1='128' y1='212' x2='228' y2='62' stroke='#d97706' stroke-width='5' stroke-linecap='round'/>" \
        "<path d='M 206 72 Q 258 46 266 106 Q 238 118 202 108 Z' fill='url(#axe)' stroke='#451a03' stroke-width='4'/>" \
        "<path d='M 222 80 Q 252 68 256 100' fill='none' stroke='#fef9c3' stroke-width='3.5' stroke-linecap='round'/>" \
        "<circle cx='248' cy='60' r='5' fill='#fef08a'/><circle cx='262' cy='82' r='3.5' fill='#fb923c'/>")

    # 2. 幽冥毒主 · 墨菲斯（远程毒弹：鸟嘴炼金面具 + 翠绿毒液法杖 + 冒泡毒瓶）
    write_svg(dir "/battle_morpheus.svg",
        "<defs>" \
        "  <linearGradient id='robe' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#14532d'/><stop offset='100%' stop-color='#052e16'/></linearGradient>" \
        "  <radialGradient id='paura' cx='52%' cy='52%' r='48%'><stop offset='0%' stop-color='#22c55e' stop-opacity='0.34'/><stop offset='100%' stop-color='#22c55e' stop-opacity='0'/></radialGradient>" \
        "</defs>" \
        "<ellipse cx='148' cy='186' rx='106' ry='114' fill='url(#paura)'/>" \
        "<!-- 炼金毒雾飘带 -->" \
        "<path d='M 56 260 Q 40 198 76 164 Q 108 134 80 96' fill='none' stroke='#4ade80' stroke-width='8' stroke-linecap='round' opacity='0.35'/>" \
        "<!-- 墨绿炼金长袍 -->" \
        "<path d='M 96 106 L 166 106 L 194 282 L 70 282 Z' fill='url(#robe)' stroke='#021a0d' stroke-width='4.5'/>" \
        "<path d='M 132 114 L 132 280' stroke='#22c55e' stroke-width='4' opacity='0.75'/>" \
        "<path d='M 84 112 Q 132 146 180 112 L 170 150 Q 132 168 94 150 Z' fill='#064e3b' stroke='#4ade80' stroke-width='3'/>" \
        "<!-- 兜帽与鸟嘴炼金面具 -->" \
        "<path d='M 98 104 Q 132 34 166 104 Z' fill='#052e16' stroke='#16a34a' stroke-width='3.5'/>" \
        "<path d='M 118 76 L 172 90 L 134 102 Z' fill='#e2e8f0' stroke='#0f172a' stroke-width='3.5'/>" \
        "<circle cx='132' cy='80' r='5' fill='#4ade80'/>" \
        "<!-- 左手高举冒泡翠绿毒药瓶 -->" \
        "<circle cx='192' cy='158' r='22' fill='#16a34a' stroke='#052e16' stroke-width='4'/>" \
        "<path d='M 176 162 Q 192 178 208 162 Q 204 176 192 178 Q 180 176 176 162 Z' fill='#86efac'/>" \
        "<rect x='185' y='128' width='14' height='12' rx='3' fill='#a16207' stroke='#052e16' stroke-width='3'/>" \
        "<circle cx='186' cy='112' r='6' fill='#86efac' opacity='0.85'/><circle cx='202' cy='100' r='4.5' fill='#4ade80' opacity='0.85'/>" \
        "<!-- 右手蛇首炼金法杖 -->" \
        "<line x1='224' y1='282' x2='236' y2='62' stroke='#3f2b1d' stroke-width='9' stroke-linecap='round'/>" \
        "<path d='M 218 68 Q 236 32 258 58 Q 248 82 228 74' fill='none' stroke='#86efac' stroke-width='6' stroke-linecap='round'/>" \
        "<circle cx='238' cy='58' r='11' fill='#22c55e' stroke='#ecfdf5' stroke-width='3'/>")

    # 3. 苍蛇影皇 · 凛夜（远程飞刀：暗紫刺客劲装 + 飞扬围巾 + 环绕悬浮三苦无）
    write_svg(dir "/battle_rinya.svg",
        "<defs>" \
        "  <linearGradient id='scarf' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#9333ea'/><stop offset='100%' stop-color='#4c1d95'/></linearGradient>" \
        "  <radialGradient id='saura' cx='50%' cy='50%' r='48%'><stop offset='0%' stop-color='#a855f7' stop-opacity='0.34'/><stop offset='100%' stop-color='#a855f7' stop-opacity='0'/></radialGradient>" \
        "</defs>" \
        "<ellipse cx='146' cy='180' rx='106' ry='112' fill='url(#saura)'/>" \
        "<!-- 猎猎飞扬幽紫围巾 -->" \
        "<path d='M 118 102 Q 66 86 28 118 Q 56 126 36 150 Q 82 132 126 118 Z' fill='url(#scarf)' stroke='#1e1b4b' stroke-width='3.5'/>" \
        "<!-- 轻捷刺客双腿与身姿 -->" \
        "<path d='M 118 202 L 90 282 L 112 284 L 136 216 Z' fill='#1e1b4b' stroke='#090d16' stroke-width='4'/>" \
        "<path d='M 142 202 L 172 282 L 194 280 L 160 206 Z' fill='#312e81' stroke='#090d16' stroke-width='4'/>" \
        "<polygon points='110,112 162,112 156,208 114,208' fill='#1e1b4b' stroke='#a855f7' stroke-width='3.5'/>" \
        "<line x1='114' y1='132' x2='158' y2='184' stroke='#c084fc' stroke-width='4'/>" \
        "<!-- 蒙面刺客头罩与亮紫锐眼 -->" \
        "<circle cx='138' cy='82' r='26' fill='#1e1b4b' stroke='#090d16' stroke-width='4'/>" \
        "<path d='M 114 82 L 164 82 L 160 106 L 118 106 Z' fill='#581c87'/>" \
        "<polygon points='128,76 142,80 128,82' fill='#e879f9'/><polygon points='156,76 144,80 156,82' fill='#e879f9'/>" \
        "<!-- 环绕悬浮三枚紫银飞刀/苦无 -->" \
        "<g transform='translate(212,92) rotate(18)'><polygon points='0,-10 42,0 0,10 -12,0' fill='#e2e8f0' stroke='#581c87' stroke-width='3'/><circle cx='-16' cy='0' r='5' fill='none' stroke='#c084fc' stroke-width='3'/></g>" \
        "<g transform='translate(226,148) rotate(8)'><polygon points='0,-11 46,0 0,11 -12,0' fill='#f8fafc' stroke='#7e22ce' stroke-width='3'/><circle cx='-16' cy='0' r='5' fill='none' stroke='#e879f9' stroke-width='3'/></g>" \
        "<g transform='translate(204,202) rotate(-10)'><polygon points='0,-10 42,0 0,10 -12,0' fill='#e2e8f0' stroke='#581c87' stroke-width='3'/><circle cx='-16' cy='0' r='5' fill='none' stroke='#c084fc' stroke-width='3'/></g>")

    # 4. 玄甲幻影 · 苍穹（远程奥术：星辰魔导袍 + 悬浮冰蓝符文盾 + 星环奥术光球）
    write_svg(dir "/battle_cangqiong.svg",
        "<defs>" \
        "  <linearGradient id='arobe' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0369a1'/><stop offset='100%' stop-color='#0f172a'/></linearGradient>" \
        "  <radialGradient id='aaura' cx='50%' cy='50%' r='48%'><stop offset='0%' stop-color='#38bdf8' stop-opacity='0.36'/><stop offset='100%' stop-color='#38bdf8' stop-opacity='0'/></radialGradient>" \
        "</defs>" \
        "<ellipse cx='146' cy='178' rx='108' ry='112' fill='url(#aaura)'/>" \
        "<!-- 背后悬浮星辰光环 -->" \
        "<circle cx='138' cy='112' r='64' fill='none' stroke='#38bdf8' stroke-width='3.5' stroke-dasharray='10 7' opacity='0.78'/>" \
        "<circle cx='138' cy='112' r='50' fill='none' stroke='#bae6fd' stroke-width='2' opacity='0.55'/>" \
        "<!-- 玄蓝长袍与银白肩铠 -->" \
        "<path d='M 98 110 L 174 110 L 190 280 L 82 280 Z' fill='url(#arobe)' stroke='#082f49' stroke-width='4.5'/>" \
        "<polygon points='136,120 156,174 136,246 116,174' fill='#0ea5e9' opacity='0.45'/>" \
        "<polygon points='84,104 118,100 116,132 88,128' fill='#e0f2fe' stroke='#0284c7' stroke-width='3.5'/>" \
        "<polygon points='154,100 188,104 184,128 156,132' fill='#e0f2fe' stroke='#0284c7' stroke-width='3.5'/>" \
        "<!-- 银冠头饰与星辉双眸 -->" \
        "<path d='M 110 76 Q 136 42 162 76 L 158 108 L 114 108 Z' fill='#1e293b' stroke='#38bdf8' stroke-width='3.5'/>" \
        "<polygon points='136,36 144,64 128,64' fill='#7dd3fc'/>" \
        "<circle cx='126' cy='86' r='4' fill='#7dd3fc'/><circle cx='146' cy='86' r='4' fill='#7dd3fc'/>" \
        "<!-- 右侧悬浮璀璨奥术星球与符文盾 -->" \
        "<circle cx='226' cy='142' r='26' fill='#0284c7' opacity='0.45' stroke='#7dd3fc' stroke-width='3.5'/>" \
        "<polygon points='226,112 234,134 256,142 234,150 226,172 218,150 196,142 218,134' fill='#e0f2fe'/>" \
        "<polygon points='216,192 254,202 248,248 216,262 184,248 178,202' fill='#0c4a6e' fill-opacity='0.72' stroke='#38bdf8' stroke-width='4'/>")

    # 5. 狱焰血壁 · 阿修罗（近战重锤：巨型熔岩重铠 + 炽焰重盾 + 熔岩战锤）
    write_svg(dir "/battle_asura.svg",
        "<defs>" \
        "  <linearGradient id='jarmor' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#7f1d1d'/><stop offset='100%' stop-color='#1f1215'/></linearGradient>" \
        "  <radialGradient id='jaura' cx='50%' cy='54%' r='50%'><stop offset='0%' stop-color='#ef4444' stop-opacity='0.36'/><stop offset='100%' stop-color='#ef4444' stop-opacity='0'/></radialGradient>" \
        "</defs>" \
        "<ellipse cx='144' cy='186' rx='112' ry='114' fill='url(#jaura)'/>" \
        "<!-- 宽大重铠躯体与双腿 -->" \
        "<rect x='94' y='214' width='36' height='70' rx='8' fill='#271519' stroke='#090d16' stroke-width='4'/>" \
        "<rect x='146' y='214' width='36' height='70' rx='8' fill='#271519' stroke='#090d16' stroke-width='4'/>" \
        "<polygon points='84,102 192,102 182,224 94,224' fill='url(#jarmor)' stroke='#090d16' stroke-width='5'/>" \
        "<polygon points='62,92 108,88 104,142 66,136' fill='#991b1b' stroke='#fb923c' stroke-width='4'/>" \
        "<polygon points='168,88 214,92 210,136 172,142' fill='#991b1b' stroke='#fb923c' stroke-width='4'/>" \
        "<!-- 恶鬼重盔 -->" \
        "<polygon points='108,60 168,60 164,106 112,106' fill='#450a0a' stroke='#fb923c' stroke-width='3.5'/>" \
        "<polygon points='108,68 86,38 118,58' fill='#f59e0b'/><polygon points='168,68 190,38 158,58' fill='#f59e0b'/>" \
        "<rect x='118' y='78' width='40' height='10' rx='3' fill='#090d16'/>" \
        "<circle cx='128' cy='83' r='4' fill='#ef4444'/><circle cx='148' cy='83' r='4' fill='#ef4444'/>" \
        "<!-- 前方熔岩巨盾与右手重锤 -->" \
        "<polygon points='166,132 230,144 224,234 192,260 160,234' fill='#450a0a' stroke='#f97316' stroke-width='5'/>" \
        "<path d='M 194 152 L 194 242 M 172 192 L 218 192' stroke='#fde047' stroke-width='4'/>" \
        "<line x1='92' y1='178' x2='50' y2='64' stroke='#78350f' stroke-width='11' stroke-linecap='round'/>" \
        "<rect x='22' y='44' width='56' height='34' rx='6' transform='rotate(-22 50 61)' fill='#b91c1c' stroke='#fde047' stroke-width='4'/>")

    # 6. 魔影剑尊 · 刹那（近战瞬斩：斗笠绯红浪人 + 修长绯红电光太刀）
    write_svg(dir "/battle_setsuna.svg",
        "<defs>" \
        "  <linearGradient id='kcloak' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#be123c'/><stop offset='100%' stop-color='#1e1b4b'/></linearGradient>" \
        "  <radialGradient id='kaura' cx='50%' cy='52%' r='48%'><stop offset='0%' stop-color='#f43f5e' stop-opacity='0.34'/><stop offset='100%' stop-color='#f43f5e' stop-opacity='0'/></radialGradient>" \
        "</defs>" \
        "<ellipse cx='148' cy='180' rx='108' ry='112' fill='url(#kaura)'/>" \
        "<!-- 剑气弧光背景 -->" \
        "<path d='M 44 234 Q 148 166 254 88' fill='none' stroke='#fb7185' stroke-width='6' stroke-linecap='round' opacity='0.55'/>" \
        "<!-- 浪人剑袍与轻快步法 -->" \
        "<path d='M 102 204 L 78 282 L 106 284 L 128 214 Z' fill='#0f172a' stroke='#020617' stroke-width='4'/>" \
        "<path d='M 140 204 L 172 282 L 198 280 L 160 206 Z' fill='#1e293b' stroke='#020617' stroke-width='4'/>" \
        "<path d='M 98 110 L 162 110 L 176 218 L 88 218 Z' fill='url(#kcloak)' stroke='#090d16' stroke-width='4'/>" \
        "<line x1='102' y1='124' x2='160' y2='200' stroke='#fda4af' stroke-width='4'/>" \
        "<!-- 经典尖顶浪人斗笠 -->" \
        "<polygon points='132,42 198,84 66,84' fill='#27272a' stroke='#f43f5e' stroke-width='4'/>" \
        "<path d='M 110 84 L 154 84 L 148 108 L 116 108 Z' fill='#0f172a'/>" \
        "<circle cx='142' cy='94' r='3.5' fill='#fda4af'/>" \
        "<!-- 修长绯红电光太刀（斜指敌阵！） -->" \
        "<path d='M 134 176 Q 204 128 266 56 L 258 76 Q 200 142 140 184 Z' fill='#fff1f2' stroke='#e11d48' stroke-width='3.5'/>" \
        "<line x1='112' y1='194' x2='138' y2='174' stroke='#18181b' stroke-width='9' stroke-linecap='round'/>" \
        "<circle cx='138' cy='176' r='8' fill='#fbbf24' stroke='#090d16' stroke-width='2.5'/>")

    print "[hero_sprites] 已生成 6 位英雄专属透明底全身战斗立绘 SVG -> " dir
}

function write_svg(path, body) {
    print "<svg xmlns='http://www.w3.org/2000/svg' width='280' height='310' viewBox='0 0 280 310'>" body "</svg>" > path
    close(path)
}
