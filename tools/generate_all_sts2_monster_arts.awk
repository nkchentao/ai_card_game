# 为《杀戮尖塔 2》三幕四版地图的全部 89 只新增怪物生成高辨识度轻量 SVG 立绘
# 用法：awk -F'\t' -f tools/generate_all_sts2_monster_arts.awk -v OUT_DIR=game/assets/art/monsters sts2_new_monsters.tsv

function hash_num(s,   i, h) {
    h = 17
    for (i = 1; i <= length(s); i++) {
        h = (h * 31 + index("abcdefghijklmnopqrstuvwxyz0123456789_", substr(s, i, 1))) % 997
    }
    return h
}

function get_archetype(id) {
    if (id ~ /slime|slug|fog|gas|smog/) return "slime"
    if (id ~ /knight|raider|sculptor|cultist|priest|follower|queen|merc|gremlin/) return "humanoid"
    if (id ~ /bot|construct|turret|shield|fabricator|globe|chomper|prism|aeonglass|nexus|rocket/) return "construct"
    if (id ~ /bug|beetle|wurm|wriggler|exoskeleton|hopper|myte|louse|ovicopter|tunneler|entomancer|moth|spider/) return "insect"
    if (id ~ /crab|crusher|clam|spinner|eel|gardener|fysh|toad|phrog|rat|bird|byrd|owl|nibbit|mawler|beast|insatiable|giant|lagavulin|stalker/) return "beast"
    if (id ~ /scroll|eye|flyconid|fogmog|plant|vine|jaxfruit|colony|ship|vantom|obscura|parafright|forgotten|lost|demon|inklet|torch|egg/) return "eldritch"
    return "beast"
}

{
    id = $1; name = $2; tier = $3; act = $4; hp = $5 + 0
    if (id == "") next
    path = OUT_DIR "/" id ".svg"
    h = hash_num(id)

    # 按四版地图设定主色板
    if (act == "overgrowth") {
        c1 = "#163b2a"; c2 = "#2ecc71"; c3 = "#a3e635"; glow = "#4ade80"
    } else if (act == "underdocks") {
        c1 = "#102a43"; c2 = "#22d3ee"; c3 = "#38bdf8"; glow = "#67e8f9"
    } else if (act == "hive") {
        c1 = "#422006"; c2 = "#f59e0b"; c3 = "#fbbf24"; glow = "#fcd34d"
    } else {
        c1 = "#3b0764"; c2 = "#c084fc"; c3 = "#f472b6"; glow = "#e879f9"
    }

    # 精英与 Boss 强化暗金/猩红威压感
    eye = "#fef08a"
    aura = ""
    if (tier == "boss") {
        eye = "#ff3b30"
        aura = "  <circle cx=\"110\" cy=\"112\" r=\"94\" fill=\"none\" stroke=\"" c3 "\" stroke-width=\"3\" stroke-dasharray=\"10 6\" opacity=\"0.78\"/>\n" \
               "  <polygon points=\"110,12 122,34 110,28 98,34\" fill=\"" c3 "\" opacity=\"0.9\"/>\n"
    } else if (tier == "elite") {
        eye = "#fb923c"
        aura = "  <circle cx=\"110\" cy=\"114\" r=\"86\" fill=\"none\" stroke=\"" c2 "\" stroke-width=\"2.2\" stroke-dasharray=\"6 5\" opacity=\"0.65\"/>\n"
    }

    arch = get_archetype(id)
    v = h % 3
    body = ""

    if (arch == "slime") {
        body = \
            "  <path d=\"M38,162 Q34,94 78,66 Q110,46 142,66 Q186,94 182,162 Q146,184 110,180 Q74,184 38,162 Z\" fill=\"url(#g1)\" stroke=\"" c2 "\" stroke-width=\"3\"/>\n" \
            "  <ellipse cx=\"84\" cy=\"94\" rx=\"16\" ry=\"10\" fill=\"" c3 "\" opacity=\"0.35\" transform=\"rotate(-18 84 94)\"/>\n" \
            "  <circle cx=\"86\" cy=\"122\" r=\"10\" fill=\"#0b1116\"/><circle cx=\"88\" cy=\"120\" r=\"4.5\" fill=\"" eye "\"/>\n" \
            "  <circle cx=\"134\" cy=\"122\" r=\"10\" fill=\"#0b1116\"/><circle cx=\"132\" cy=\"120\" r=\"4.5\" fill=\"" eye "\"/>\n" \
            "  <path d=\"M84,148 Q110,162 136,148\" fill=\"none\" stroke=\"#0b1116\" stroke-width=\"4\" stroke-linecap=\"round\"/>\n" \
            "  <circle cx=\"56\" cy=\"150\" r=\"7\" fill=\"" c3 "\" opacity=\"0.55\"/><circle cx=\"162\" cy=\"144\" r=\"5\" fill=\"" c3 "\" opacity=\"0.5\"/>\n"
    } else if (arch == "construct") {
        body = \
            "  <polygon points=\"110,32 168,68 162,158 110,186 58,158 52,68\" fill=\"url(#g1)\" stroke=\"" c3 "\" stroke-width=\"3.2\"/>\n" \
            "  <rect x=\"74\" y=\"76\" width=\"72\" height=\"44\" rx=\"8\" fill=\"#0f172a\" stroke=\"" c2 "\" stroke-width=\"2.5\"/>\n" \
            "  <circle cx=\"110\" cy=\"98\" r=\"15\" fill=\"" eye "\" opacity=\"0.92\"/><circle cx=\"110\" cy=\"98\" r=\"7\" fill=\"#ffffff\" opacity=\"0.85\"/>\n" \
            "  <path d=\"M52,96 L28,118 L44,144 M168,96 L192,118 L176,144\" fill=\"none\" stroke=\"" c2 "\" stroke-width=\"6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
            "  <line x1=\"78\" y1=\"140\" x2=\"142\" y2=\"140\" stroke=\"" c3 "\" stroke-width=\"3.5\" stroke-dasharray=\"8 5\"/>\n"
    } else if (arch == "insect") {
        body = \
            "  <path d=\"M62,102 L26,80 M60,126 L22,126 M64,148 L30,172 M158,102 L194,80 M160,126 L198,126 M156,148 L190,172\" stroke=\"" c2 "\" stroke-width=\"4.5\" stroke-linecap=\"round\"/>\n" \
            "  <ellipse cx=\"110\" cy=\"124\" rx=\"52\" ry=\"56\" fill=\"url(#g1)\" stroke=\"" c3 "\" stroke-width=\"3\"/>\n" \
            "  <path d=\"M62,118 Q110,98 158,118 M64,144 Q110,126 156,144\" fill=\"none\" stroke=\"" c3 "\" stroke-width=\"2.5\" opacity=\"0.75\"/>\n" \
            "  <path d=\"M86,70 Q70,38 52,46 M134,70 Q150,38 168,46\" fill=\"none\" stroke=\"" c3 "\" stroke-width=\"3.5\" stroke-linecap=\"round\"/>\n" \
            "  <circle cx=\"92\" cy=\"96\" r=\"9\" fill=\"" eye "\"/><circle cx=\"128\" cy=\"96\" r=\"9\" fill=\"" eye "\"/>\n" \
            "  <circle cx=\"92\" cy=\"96\" r=\"3.5\" fill=\"#0b1116\"/><circle cx=\"128\" cy=\"96\" r=\"3.5\" fill=\"#0b1116\"/>\n"
    } else if (arch == "humanoid") {
        body = \
            "  <path d=\"M66,184 L74,104 Q110,82 146,104 L154,184 Z\" fill=\"url(#g1)\" stroke=\"" c2 "\" stroke-width=\"3\"/>\n" \
            "  <circle cx=\"110\" cy=\"68\" r=\"30\" fill=\"" c1 "\" stroke=\"" c3 "\" stroke-width=\"3\"/>\n" \
            "  <polygon points=\"80,54 94,28 110,48 126,28 140,54\" fill=\"" c2 "\" opacity=\"0.9\"/>\n" \
            "  <ellipse cx=\"98\" cy=\"68\" rx=\"6\" ry=\"4\" fill=\"" eye "\"/><ellipse cx=\"122\" cy=\"68\" rx=\"6\" ry=\"4\" fill=\"" eye "\"/>\n" \
            "  <path d=\"M58,120 L34,154 L48,162 L72,130 Z\" fill=\"" c3 "\" opacity=\"0.85\"/>\n" \
            "  <line x1=\"154\" y1=\"112\" x2=\"186\" y2=\"58\" stroke=\"" c3 "\" stroke-width=\"5\" stroke-linecap=\"round\"/>\n"
    } else if (arch == "eldritch") {
        body = \
            "  <path d=\"M110,34 C162,40 182,88 168,144 C158,176 136,158 126,186 C116,162 104,162 94,186 C84,158 62,176 52,144 C38,88 58,40 110,34 Z\" fill=\"url(#g1)\" stroke=\"" c3 "\" stroke-width=\"3\"/>\n" \
            "  <ellipse cx=\"110\" cy=\"104\" rx=\"34\" ry=\"22\" fill=\"#090d14\" stroke=\"" c2 "\" stroke-width=\"2.5\"/>\n" \
            "  <circle cx=\"110\" cy=\"104\" r=\"13\" fill=\"" eye "\"/><ellipse cx=\"110\" cy=\"104\" rx=\"4\" ry=\"12\" fill=\"#090d14\"/>\n" \
            "  <circle cx=\"74\" cy=\"72\" r=\"6\" fill=\"" c3 "\" opacity=\"0.75\"/><circle cx=\"146\" cy=\"72\" r=\"6\" fill=\"" c3 "\" opacity=\"0.75\"/>\n"
    } else {
        # beast 默认凶猛异兽剪影
        horn = (v == 0) ? "M72,66 Q50,34 86,52 M148,66 Q170,34 134,52" : (v == 1 ? "M78,62 L54,28 L94,54 M142,62 L166,28 L126,54" : "M84,56 Q110,20 136,56")
        body = \
            "  <path d=\"" horn "\" fill=\"none\" stroke=\"" c3 "\" stroke-width=\"6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n" \
            "  <path d=\"M52,172 Q42,96 76,62 Q110,44 144,62 Q178,96 168,172 Q138,186 110,182 Q82,186 52,172 Z\" fill=\"url(#g1)\" stroke=\"" c2 "\" stroke-width=\"3.2\"/>\n" \
            "  <polygon points=\"82,102 100,110 84,116\" fill=\"" eye "\"/><polygon points=\"138,102 120,110 136,116\" fill=\"" eye "\"/>\n" \
            "  <path d=\"M78,142 L90,154 L102,140 L110,154 L118,140 L130,154 L142,142\" fill=\"none\" stroke=\"#f8fafc\" stroke-width=\"3.5\" stroke-linejoin=\"round\"/>\n"
    }

    svg = \
        "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 220 220\" width=\"220\" height=\"220\">\n" \
        "  <defs>\n" \
        "    <radialGradient id=\"bg\" cx=\"50%\" cy=\"48%\" r=\"50%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"" glow "\" stop-opacity=\"0.28\"/>\n" \
        "      <stop offset=\"100%\" stop-color=\"" c1 "\" stop-opacity=\"0\"/>\n" \
        "    </radialGradient>\n" \
        "    <linearGradient id=\"g1\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">\n" \
        "      <stop offset=\"0%\" stop-color=\"" c2 "\" stop-opacity=\"0.92\"/>\n" \
        "      <stop offset=\"100%\" stop-color=\"" c1 "\" stop-opacity=\"0.98\"/>\n" \
        "    </linearGradient>\n" \
        "  </defs>\n" \
        "  <circle cx=\"110\" cy=\"112\" r=\"98\" fill=\"url(#bg)\"/>\n" \
        "  <ellipse cx=\"110\" cy=\"188\" rx=\"64\" ry=\"12\" fill=\"#05070a\" opacity=\"0.55\"/>\n" \
        aura \
        body \
        "</svg>\n"

    printf "%s", svg > path
    close(path)
    cnt++
}

END {
    print "SUCCESS: Generated " cnt " monster SVG artworks in " OUT_DIR
}
