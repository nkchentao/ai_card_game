# 从当前 game/data/card_synergy_clusters.json + 铁甲/静默卡牌中文数据
# 一次性生成 3 份立即可阅的数据报告：
#   1) docs/data_tables/card_synergy_report.md   (GitHub 网页直阅长表)
#   2) docs/data_tables/card_synergy_report.csv  (Excel / Google Sheets 直接导入)
#   3) tools/synergy_report.html                 (GitHub Pages 手机交互搜索/筛选/排序/一键复制网页)

function jesc(s) {
    gsub(/\\/, "\\\\", s)
    gsub(/"/, "\\\"", s)
    gsub(/\n/, "\\n", s)
    return s
}

function hesc(s) {
    gsub(/&/, "\\&amp;", s)
    gsub(/</, "\\&lt;", s)
    gsub(/>/, "\\&gt;", s)
    return s
}

function cesc(s) {
    gsub(/"/, "\"\"", s)
    return "\"" s "\""
}

function load_card_names(path, pool_cn,   line, id, nm, rar, tp, cost, s) {
    id = ""; nm = ""; rar = ""; tp = ""; cost = ""
    while ((getline line < path) > 0) {
        if (line ~ /^      "id"[ \t]*:/) {
            if (id != "" && nm != "" && !(id in cname)) {
                cname[id] = nm; crar[id] = rar; cpool[id] = pool_cn; ctype[id] = tp; ccost[id] = cost
            }
            match(line, /"id"[ \t]*:[ \t]*"[^"]+"/)
            s = substr(line, RSTART, RLENGTH); sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            id = s; nm = ""; rar = ""; tp = ""; cost = ""
        } else if (id != "" && nm == "" && line ~ /^      "name"[ \t]*:/) {
            match(line, /"name"[ \t]*:[ \t]*"[^"]+"/)
            s = substr(line, RSTART, RLENGTH); sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            nm = s
        } else if (id != "" && rar == "" && line ~ /^      "rarity"[ \t]*:/) {
            match(line, /"rarity"[ \t]*:[ \t]*"[^"]+"/)
            s = substr(line, RSTART, RLENGTH); sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            rar = s
        } else if (id != "" && tp == "" && line ~ /^      "type"[ \t]*:/) {
            match(line, /"type"[ \t]*:[ \t]*"[^"]+"/)
            s = substr(line, RSTART, RLENGTH); sub(/^[^:]*:[ \t]*"/, "", s); sub(/"$/, "", s)
            tp = s
        } else if (id != "" && cost == "" && line ~ /^      "cost"[ \t]*:/) {
            match(line, /"cost"[ \t]*:[ \t]*-?[0-9]+/)
            s = substr(line, RSTART, RLENGTH); sub(/^[^:]*:[ \t]*/, "", s)
            cost = s
        }
    }
    if (id != "" && nm != "" && !(id in cname)) {
        cname[id] = nm; crar[id] = rar; cpool[id] = pool_cn; ctype[id] = tp; ccost[id] = cost
    }
    close(path)
}

function rar_cn(r) {
    if (r == "common") return "白卡"
    if (r == "uncommon") return "蓝卡"
    if (r == "rare") return "金卡"
    if (r == "ancient") return "远古金"
    return r
}

function type_cn(t) {
    if (t == "attack") return "攻击"
    if (t == "skill") return "技能"
    if (t == "power") return "能力"
    return t
}

BEGIN {
    MD_OUT = "docs/data_tables/card_synergy_report.md"
    CSV_OUT = "docs/data_tables/card_synergy_report.csv"
    HTML_OUT = "tools/synergy_report.html"

    load_card_names("game/data/cards_ironclad.json", "铁甲战士")
    load_card_names("game/data/cards_silent.json", "静默猎手")

    mc_cn["kane_blood"] = "绯红血怒 · 凯恩"
    mc_cn["vera_exhaust"] = "烬火祭司 · 维拉"
    mc_cn["bastion_block"] = "铁壁堡垒 · 巴斯顿"
    mc_cn["sera_poison"] = "蚀骨毒师 · 塞拉"
    mc_cn["zero_shiv"] = "千刃幽影 · 零"
    mc_cn["locke_discard"] = "诡牌赌徒 · 洛克"

    in_roles = 0; in_cards = 0; rn = 0; cn = 0
    while ((getline line < "game/data/card_synergy_clusters.json") > 0) {
        if (line ~ /"roles": \[/) { in_roles = 1; continue }
        if (in_roles && line ~ /^  \],/) { in_roles = 0; continue }
        if (line ~ /"card_clusters": \{/) { in_cards = 1; continue }
        if (in_cards && line ~ /^  \}/) { in_cards = 0; continue }

        if (in_roles) {
            if (match(line, /"id": "[^"]+"/)) {
                rn++
                s = substr(line, RSTART, RLENGTH); sub(/^"id": "/, "", s); sub(/"$/, "", s)
                rid[rn] = s
            } else if (match(line, /"name": "[^"]+"/)) {
                s = substr(line, RSTART, RLENGTH); sub(/^"name": "/, "", s); sub(/"$/, "", s)
                rname[rn] = s
            } else if (match(line, /"playstyle": "[^"]+"/)) {
                s = substr(line, RSTART, RLENGTH); sub(/^"playstyle": "/, "", s); sub(/"$/, "", s)
                rstyle[rn] = s
            } else if (match(line, /"theme_color": "[^"]+"/)) {
                s = substr(line, RSTART, RLENGTH); sub(/^"theme_color": "/, "", s); sub(/"$/, "", s)
                rcol[rn] = s
            } else if (match(line, /"signature_cards": \["[^"]+", "[^"]+"\]/)) {
                s = substr(line, RSTART, RLENGTH)
                sub(/^"signature_cards": \["/, "", s); sub(/"\]$/, "", s)
                split(s, sp, "\", \"")
                rsig1[rn] = sp[1]; rsig2[rn] = sp[2]
            }
        }

        if (in_cards && match(line, /^    "[^"]+": \{/)) {
            cn++
            s = substr(line, RSTART, RLENGTH)
            sub(/^    "/, "", s); sub(/": \{$/, "", s)
            cid[cn] = s

            match(line, /"macro_cluster": "[^"]+"/)
            m = substr(line, RSTART, RLENGTH); sub(/^"macro_cluster": "/, "", m); sub(/"$/, "", m)
            cmc[cn] = m; mc_cnt[m]++

            match(line, /"win_rate": [0-9.]+/)
            w = substr(line, RSTART, RLENGTH); sub(/^"win_rate": /, "", w)
            cwr[cn] = w + 0

            pos = index(line, "\"top_synergy\": [")
            ts = substr(line, pos + 16)
            sub(/\].*$/, "", ts)
            top_txt = ""
            n_tok = split(ts, arr, /\}, \{/)
            for (k = 1; k <= n_tok; k++) {
                seg = arr[k]
                if (match(seg, /"id": "[^"]+"/)) {
                    pid = substr(seg, RSTART, RLENGTH); sub(/^"id": "/, "", pid); sub(/"$/, "", pid)
                    match(seg, /"score": -?[0-9.]+/)
                    psc = substr(seg, RSTART, RLENGTH); sub(/^"score": /, "", psc)
                    pnm = (pid in cname) ? cname[pid] : pid
                    entry = sprintf("%s(%.2f)", pnm, psc + 0)
                    top_txt = (top_txt == "") ? entry : (top_txt " / " entry)
                }
            }
            ctop[cn] = top_txt
        }
    }
    close("game/data/card_synergy_clusters.json")

    for (i = 1; i <= cn; i++) ord[i] = i
    for (i = 1; i <= cn; i++) {
        for (j = i + 1; j <= cn; j++) {
            a = ord[i]; b = ord[j]
            if (cmc[a] > cmc[b] || (cmc[a] == cmc[b] && cwr[a] < cwr[b])) {
                ord[i] = b; ord[j] = a
            }
        }
    }

    # === 1. 生成 Markdown 完整长表（GitHub 网页直阅）===
    print "# 尖塔构筑者 · 全牌池胜率相关性与双层聚类总表（当前线上 v1 代理蒙特卡洛版）\n" > MD_OUT
    print "> **数据说明**：覆盖铁甲战士 86 张 + 静默猎手 86 张，剔除 4 张基础打击/防御后共 **168 张非基础牌**。当前线上版由 25,000 局离线代理蒙特卡洛仿真计算每张牌的 Top-5 胜率协同聚类与 6 大宏观角色聚类。\n" >> MD_OUT
    print "## 一、6 大宏观胜率聚类角色总表\n" >> MD_OUT
    print "| 角色名 | 流派定位 | 宏观聚类牌数 | 初始代表性白卡（4打击+4防御+2白卡） |" >> MD_OUT
    print "| :--- | :--- | :---: | :--- |" >> MD_OUT
    for (r = 1; r <= rn; r++) {
        s1 = (rsig1[r] in cname) ? cname[rsig1[r]] : rsig1[r]
        s2 = (rsig2[r] in cname) ? cname[rsig2[r]] : rsig2[r]
        printf "| **%s** | %s | %d 张 | %s（白） + %s（白） |\n", rname[r], rstyle[r], mc_cnt[rid[r]], s1, s2 >> MD_OUT
    }
    print "\n## 二、全部 168 张非基础卡牌胜率与 Top-5 协同聚类明细\n" >> MD_OUT
    print "| # | 卡牌名称 | 职业 | 类型 | 稀有度 | 归属宏观角色 | 模拟胜率 | Top-5 最高胜率协同聚类（综合协同分） |" >> MD_OUT
    print "| :---: | :--- | :---: | :---: | :---: | :--- | :---: | :--- |" >> MD_OUT

    # === 2. 生成 CSV（带 UTF-8 BOM 方便手机 Excel / Google Sheets 直接打开不乱码）===
    printf "\xef\xbb\xbf序号,卡牌ID,卡牌名称,职业,类型,稀有度,归属宏观角色,模拟胜率,Top5最高胜率协同聚类\n" > CSV_OUT

    # === 3. 生成手机交互网页 tools/synergy_report.html ===
    print "<!DOCTYPE html>" > HTML_OUT
    print "<html lang=\"zh-CN\"><head><meta charset=\"UTF-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">" >> HTML_OUT
    print "<title>尖塔构筑者 · 卡牌胜率相关性与聚类总表</title>" >> HTML_OUT
    print "<style>" >> HTML_OUT
    print "body{margin:0;background:#0b1120;color:#e2e8f0;font-family:-apple-system,BlinkMacSystemFont,'PingFang SC','Microsoft YaHei',sans-serif;line-height:1.5;}" >> HTML_OUT
    print ".wrap{max-width:1280px;margin:0 auto;padding:16px 14px 48px;}" >> HTML_OUT
    print "h1{color:#fef3c7;margin:6px 0 6px;font-size:24px;} h2{color:#fde68a;font-size:18px;margin:22px 0 10px;border-left:4px solid #eab308;padding-left:10px;}" >> HTML_OUT
    print ".note{background:#111c33;border:1px solid #334155;border-radius:10px;padding:12px 14px;color:#cbd5e1;font-size:13px;margin-bottom:16px;}" >> HTML_OUT
    print ".roles{display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:10px;margin-bottom:18px;}" >> HTML_OUT
    print ".rcard{background:#111c33;border:2px solid #334155;border-radius:10px;padding:10px 12px;cursor:pointer;transition:.15s;}" >> HTML_OUT
    print ".rcard:hover,.rcard.active{transform:translateY(-2px);box-shadow:0 4px 16px rgba(0,0,0,.45);}" >> HTML_OUT
    print ".rtitle{font-weight:700;color:#fef3c7;font-size:15px;} .rsub{font-size:12px;margin:2px 0 4px;} .rsig{font-size:12px;color:#94a3b8;}" >> HTML_OUT
    print ".bar{display:flex;flex-wrap:wrap;gap:8px;margin-bottom:12px;align-items:center;}" >> HTML_OUT
    print "input,select,button{background:#1e293b;color:#f8fafc;border:1px solid #475569;border-radius:8px;padding:8px 11px;font-size:13px;}" >> HTML_OUT
    print "input{flex:1;min-width:180px;} button{cursor:pointer;font-weight:600;} button.primary{background:#b91c1c;border-color:#fde047;}" >> HTML_OUT
    print "button.blue{background:#0369a1;border-color:#38bdf8;} button:hover{filter:brightness(1.15);}" >> HTML_OUT
    print ".tbl-wrap{overflow-x:auto;border:1px solid #334155;border-radius:10px;background:#0f172a;}" >> HTML_OUT
    print "table{width:100%;border-collapse:collapse;font-size:13px;min-width:780px;}" >> HTML_OUT
    print "th,td{padding:9px 10px;border-bottom:1px solid #1e293b;text-align:left;vertical-align:middle;}" >> HTML_OUT
    print "th{background:#1e293b;color:#fef3c7;position:sticky;top:0;cursor:pointer;user-select:none;white-space:nowrap;}" >> HTML_OUT
    print "tr:hover td{background:#162238;}" >> HTML_OUT
    print ".tag{display:inline-block;padding:2px 7px;border-radius:999px;font-size:11px;font-weight:600;}" >> HTML_OUT
    print ".r-common{background:#334155;color:#f1f5f9;} .r-uncommon{background:#1d4ed8;color:#dbeafe;} .r-rare,.r-ancient{background:#a16207;color:#fef08a;}" >> HTML_OUT
    print ".wr{font-weight:700;color:#4ade80;white-space:nowrap;} .syn{color:#cbd5e1;font-size:12.5px;}" >> HTML_OUT
    print ".toast{position:fixed;bottom:20px;left:50%;transform:translateX(-50%);background:#15803d;color:#fff;padding:10px 18px;border-radius:999px;font-size:13px;display:none;z-index:99;}" >> HTML_OUT
    print "</style></head><body><div class=\"wrap\">" >> HTML_OUT
    print "<h1>尖塔构筑者 · 全牌池胜率相关性与双层聚类总表</h1>" >> HTML_OUT
    print "<div class=\"note\"><b>当前线上版本（v1 代理蒙特卡洛 25,000 局）：</b>覆盖铁甲战士 86 张 + 静默猎手 86 张，排除 4 张基础打击/防御后共 <b>168 张</b>非基础卡牌。点击上方任意角色卡可一键筛选该宏观流派；支持实时搜索、按胜率排序、一键下载 CSV（可直导 Google Sheets / Excel）或一键复制整张表格（直接粘贴进 Google Docs 自动生成原生表格）。</div>" >> HTML_OUT

    print "<h2>一、6 大宏观胜率聚类角色（点击可筛选下方卡牌）</h2><div class=\"roles\" id=\"rolesBox\">" >> HTML_OUT
    for (r = 1; r <= rn; r++) {
        s1 = (rsig1[r] in cname) ? cname[rsig1[r]] : rsig1[r]
        s2 = (rsig2[r] in cname) ? cname[rsig2[r]] : rsig2[r]
        printf "<div class=\"rcard\" style=\"border-color:%s\" data-mc=\"%s\" onclick=\"filterRole('%s', this)\"><div class=\"rtitle\">%s（%d张）</div><div class=\"rsub\" style=\"color:%s\">%s</div><div class=\"rsig\">初始牌：4打击 + 4防御 + <b>%s</b>(白) + <b>%s</b>(白)</div></div>\n", \
            rcol[r], rid[r], rid[r], hesc(rname[r]), mc_cnt[rid[r]], rcol[r], hesc(rstyle[r]), hesc(s1), hesc(s2) >> HTML_OUT
    }
    print "</div>" >> HTML_OUT

    print "<h2>二、全 168 张卡牌胜率与 Top-5 核心协同聚类表</h2>" >> HTML_OUT
    print "<div class=\"bar\">" >> HTML_OUT
    print "<input id=\"q\" placeholder=\"搜索卡牌名 / 协同伙伴名（如：撕裂、剧毒、小刀、消耗）...\" oninput=\"render()\">" >> HTML_OUT
    print "<select id=\"fRole\" onchange=\"render()\"><option value=\"\">全部 6 大角色</option>" >> HTML_OUT
    for (r = 1; r <= rn; r++) {
        printf "<option value=\"%s\">%s</option>\n", rid[r], hesc(rname[r]) >> HTML_OUT
    }
    print "</select>" >> HTML_OUT
    print "<select id=\"fPool\" onchange=\"render()\"><option value=\"\">全部职业</option><option value=\"铁甲战士\">铁甲战士</option><option value=\"静默猎手\">静默猎手</option></select>" >> HTML_OUT
    print "<select id=\"fRar\" onchange=\"render()\"><option value=\"\">全部稀有度</option><option value=\"common\">白卡</option><option value=\"uncommon\">蓝卡</option><option value=\"rare\">金卡</option></select>" >> HTML_OUT
    print "<button class=\"blue\" onclick=\"copyTableForDocs()\">一键复制（粘贴到 Google Doc 成表格）</button>" >> HTML_OUT
    print "<button class=\"primary\" onclick=\"downloadCSV()\">下载 CSV（直导 Sheets/Excel）</button>" >> HTML_OUT
    print "</div>" >> HTML_OUT

    print "<div class=\"tbl-wrap\"><table id=\"tbl\"><thead><tr>" >> HTML_OUT
    print "<th onclick=\"sortBy('idx')\">#</th><th onclick=\"sortBy('name')\">卡牌名称 ↕</th><th onclick=\"sortBy('pool')\">职业 ↕</th><th>类型</th><th onclick=\"sortBy('rar')\">稀有度 ↕</th><th onclick=\"sortBy('mc')\">归属宏观角色 ↕</th><th onclick=\"sortBy('wr')\">模拟胜率 ↕</th><th>Top-5 最高胜率协同聚类（综合协同分）</th>" >> HTML_OUT
    print "</tr></thead><tbody id=\"tbody\"></tbody></table></div></div><div class=\"toast\" id=\"toast\"></div>" >> HTML_OUT
    print "<script>const DATA = [" >> HTML_OUT

    for (k = 1; k <= cn; k++) {
        idx = ord[k]
        id = cid[idx]
        nm = (id in cname) ? cname[id] : id
        pl = (id in cpool) ? cpool[id] : "-"
        tp = (id in ctype) ? type_cn(ctype[id]) : "-"
        rr_raw = (id in crar) ? crar[id] : "common"
        rr = rar_cn(rr_raw)
        mn = (cmc[idx] in mc_cn) ? mc_cn[cmc[idx]] : cmc[idx]
        wr_str = sprintf("%.1f%%", cwr[idx] * 100.0)

        # Markdown 行
        printf "| %d | **%s** | %s | %s | %s | %s | %s | %s |\n", k, nm, pl, tp, rr, mn, wr_str, ctop[idx] >> MD_OUT
        # CSV 行
        printf "%d,%s,%s,%s,%s,%s,%s,%s,%s\n", k, cesc(id), cesc(nm), cesc(pl), cesc(tp), cesc(rr), cesc(mn), cesc(wr_str), cesc(ctop[idx]) >> CSV_OUT
        # HTML JSON 数据行
        comma = (k < cn) ? "," : ""
        printf "{idx:%d,id:\"%s\",name:\"%s\",pool:\"%s\",type:\"%s\",rar:\"%s\",rar_cn:\"%s\",mc_id:\"%s\",mc:\"%s\",wr:%.1f,top:\"%s\"}%s\n", \
            k, jesc(id), jesc(nm), jesc(pl), jesc(tp), jesc(rr_raw), jesc(rr), jesc(cmc[idx]), jesc(mn), cwr[idx]*100.0, jesc(ctop[idx]), comma >> HTML_OUT
    }

    print "];" >> HTML_OUT
    print "let sortKey='wr', sortAsc=false;" >> HTML_OUT
    print "function toast(m){const t=document.getElementById('toast');t.textContent=m;t.style.display='block';setTimeout(()=>t.style.display='none',2400);}" >> HTML_OUT
    print "function filterRole(mc,el){const sel=document.getElementById('fRole');sel.value=(sel.value===mc?'':mc);document.querySelectorAll('.rcard').forEach(c=>c.classList.toggle('active',c.dataset.mc===sel.value));render();}" >> HTML_OUT
    print "function sortBy(k){if(sortKey===k)sortAsc=!sortAsc;else{sortKey=k;sortAsc=(k!=='wr');}render();}" >> HTML_OUT
    print "function getFiltered(){const q=document.getElementById('q').value.trim().toLowerCase(),fr=document.getElementById('fRole').value,fp=document.getElementById('fPool').value,fa=document.getElementById('fRar').value;" >> HTML_OUT
    print "let rows=DATA.filter(r=>(!fr||r.mc_id===fr)&&(!fp||r.pool===fp)&&(!fa||r.rar===fa||(fa==='rare'&&r.rar==='ancient'))&&(!q||r.name.toLowerCase().includes(q)||r.top.toLowerCase().includes(q)||r.mc.toLowerCase().includes(q)));" >> HTML_OUT
    print "rows.sort((a,b)=>{let va=a[sortKey],vb=b[sortKey];if(typeof va==='number')return sortAsc?va-vb:vb-va;return sortAsc?String(va).localeCompare(String(vb),'zh'):String(vb).localeCompare(String(va),'zh');});return rows;}" >> HTML_OUT
    print "function render(){const rows=getFiltered();const tb=document.getElementById('tbody');tb.innerHTML=rows.map((r,i)=>`<tr><td>${i+1}</td><td><b>${r.name}</b></td><td>${r.pool}</td><td>${r.type}</td><td><span class='tag r-${r.rar}'>${r.rar_cn}</span></td><td>${r.mc}</td><td class='wr'>${r.wr.toFixed(1)}%</td><td class='syn'>${r.top}</td></tr>`).join('');}" >> HTML_OUT
    print "function downloadCSV(){const rows=getFiltered();const hdr=['序号','卡牌ID','卡牌名称','职业','类型','稀有度','归属宏观角色','模拟胜率','Top5最高胜率协同聚类'];const lines=[hdr.join(',')].concat(rows.map((r,i)=>[i+1,r.id,r.name,r.pool,r.type,r.rar_cn,r.mc,r.wr.toFixed(1)+'%',r.top].map(v=>'\"'+String(v).replace(/\"/g,'\"\"')+'\"').join(',')));const blob=new Blob(['\\ufeff'+lines.join('\\n')],{type:'text/csv;charset=utf-8;'});const a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download='card_synergy_report.csv';a.click();toast('已下载 CSV，可直接导入 Excel / Google Sheets');}" >> HTML_OUT
    print "function copyTableForDocs(){const tbl=document.getElementById('tbl');const range=document.createRange();range.selectNode(tbl);const sel=window.getSelection();sel.removeAllRanges();sel.addRange(range);document.execCommand('copy');sel.removeAllRanges();toast('已复制整张表格！直接去 Google Docs 粘贴即可自动成表');}" >> HTML_OUT
    print "render();</script></body></html>" >> HTML_OUT

    close(MD_OUT); close(CSV_OUT); close(HTML_OUT)
    print "GENERATED_REPORTS_OK: " cn " cards -> " MD_OUT ", " CSV_OUT ", " HTML_OUT
}
