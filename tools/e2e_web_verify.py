#!/usr/bin/env python3
"""
HTML5 真实浏览器（Chromium + WebGL2）端到端点击交互与截图验收脚本：
在每次发布到 GitHub Pages 前，真实打开导出的 build/web/index.html，模拟玩家多步点击：
  1) 选牌页渲染 & 切换角色池；
  2) 点击【开始游戏】-> 必须丝滑进入分支爬塔地图（严禁黑屏 / WebGL context lost）；
  3) 在地图页点击切换 Act 1 地图，点击【迎战】进入战斗；
  4) 在战斗页等待抽牌、点击手牌、点击【结束回合】进入下一回合；
全程监听 dialog / pageerror / console.error 与画面像素非黑屏校验，并输出 4 张实机截图供肉眼核验。
"""
import http.server
import socketserver
import sys
import threading
import time
from pathlib import Path
from PIL import Image
from playwright.sync_api import sync_playwright


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, format, *args):
        pass


def start_static_server(web_dir: Path):
    handler = lambda *args, **kwargs: QuietHandler(*args, directory=str(web_dir), **kwargs)
    httpd = socketserver.TCPServer(("127.0.0.1", 0), handler)
    port = httpd.server_address[1]
    thread = threading.Thread(target=httpd.serve_forever, daemon=True)
    thread.start()
    return httpd, port


def analyze_image(path: Path) -> tuple[float, float]:
    """返回 (平均亮度 0~255, 非暗像素占比 0~1)，用于检测黑屏/渲染失效。"""
    img = Image.open(path).convert("RGB")
    pixels = list(img.getdata())
    total = len(pixels)
    bright_sum = 0.0
    non_black = 0
    for r, g, b in pixels[::4]:
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        bright_sum += lum
        if lum > 22.0:
            non_black += 1
    sampled = max(1, len(pixels[::4]))
    return bright_sum / sampled, non_black / sampled


def image_diff_ratio(path_a: Path, path_b: Path) -> float:
    """计算两张截图的像素差异比例，验证点击后页面确实发生了状态切换。"""
    a = list(Image.open(path_a).convert("RGB").resize((160, 90)).getdata())
    b = list(Image.open(path_b).convert("RGB").resize((160, 90)).getdata())
    diff = 0
    for pa, pb in zip(a, b):
        if abs(pa[0] - pb[0]) + abs(pa[1] - pb[1]) + abs(pa[2] - pb[2]) > 30:
            diff += 1
    return diff / max(1, len(a))


def main() -> int:
    web_dir = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path("build/web").resolve()
    out_dir = Path(sys.argv[2]).resolve() if len(sys.argv) > 2 else Path("build/e2e_screenshots").resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    httpd, port = start_static_server(web_dir)
    url = f"http://127.0.0.1:{port}/index.html"
    print(f"[e2e] 本地静态服务启动: {url}")

    fatal_errors: list[str] = []
    console_logs: list[str] = []

    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(
                headless=True,
                args=[
                    "--use-gl=angle",
                    "--use-angle=swiftshader",
                    "--enable-webgl",
                    "--ignore-gpu-blocklist",
                    "--no-sandbox",
                ],
            )
            # 使用 device_scale_factor=2 模拟高分屏手机浏览器，验证 2x 视网膜高清渲染与 WebGL2 稳定性
            context = browser.new_context(viewport={"width": 1280, "height": 720}, device_scale_factor=2)
            page = context.new_page()

            def on_dialog(dialog):
                msg = f"DIALOG({dialog.type}): {dialog.message}"
                print(f"[e2e][FATAL] 捕获浏览器弹窗: {msg}")
                fatal_errors.append(msg)
                dialog.dismiss()

            def on_pageerror(err):
                msg = f"PAGEERROR: {err}"
                print(f"[e2e][FATAL] 捕获页面未处理异常: {msg}")
                fatal_errors.append(msg)

            def on_console(msg):
                txt = msg.text
                console_logs.append(f"[{msg.type}] {txt}")
                low = txt.lower()
                if "webgl context lost" in low or "script error" in low or "invalid call" in low:
                    print(f"[e2e][FATAL] 控制台致命错误: {txt}")
                    fatal_errors.append(f"CONSOLE({msg.type}): {txt}")

            page.on("dialog", on_dialog)
            page.on("pageerror", on_pageerror)
            page.on("console", on_console)

            page.goto(url, wait_until="domcontentloaded", timeout=30000)
            page.wait_for_selector("#canvas", timeout=20000)

            # 等待 Godot WebAssembly 启动并渲染出非黑屏首页（最长 25 秒）
            shot_home = out_dir / "e2e_01_home.png"
            ready = False
            for sec in range(25):
                time.sleep(1.0)
                page.screenshot(path=str(shot_home))
                avg_lum, non_black = analyze_image(shot_home)
                if non_black > 0.35 and avg_lum > 25.0:
                    print(f"[e2e] 第 {sec+1}s 首页渲染就绪 (avg_lum={avg_lum:.1f}, non_black={non_black:.2%})")
                    ready = True
                    break
            if not ready:
                fatal_errors.append("等待 25 秒后首页仍为黑屏或未加载完成")

            # 0) 从首页点击右侧【联机对战】验证局域网联机大厅渲染，再返回首页
            if not fatal_errors:
                print("[e2e] 从首页点击【联机对战】验证局域网联机大厅...")
                page.mouse.click(1072, 508)
                time.sleep(1.5)
                shot_coop = out_dir / "e2e_01b_coop_lobby.png"
                page.screenshot(path=str(shot_coop))
                lum_cp, nb_cp = analyze_image(shot_coop)
                diff_hcp = image_diff_ratio(shot_home, shot_coop)
                print(f"[e2e] 联机大厅状态: avg_lum={lum_cp:.1f}, non_black={nb_cp:.2%}, diff_vs_home={diff_hcp:.2%}")
                if nb_cp < 0.20 or diff_hcp < 0.10:
                    fatal_errors.append(f"点击【联机对战】后未进入联机大厅 (lum={lum_cp:.1f}, diff={diff_hcp:.2%})")
                # 点击左上角【← 返回首页】回到首页
                page.mouse.click(70, 30)
                time.sleep(1.0)

            # 1) 从首页点击【套牌模式 · 自由构筑】验证套牌模式与角色初始套牌下拉框
            if not fatal_errors:
                print("[e2e] 从首页点击【套牌模式】验证自由构筑页与角色初始套牌下拉框...")
                page.mouse.click(826, 508)
                time.sleep(2.2)
                shot_draft = out_dir / "e2e_02_deck_mode.png"
                page.screenshot(path=str(shot_draft))
                lum_d, nb_d = analyze_image(shot_draft)
                diff_hd = image_diff_ratio(shot_home, shot_draft)
                print(f"[e2e] 套牌模式状态: avg_lum={lum_d:.1f}, non_black={nb_d:.2%}, diff_vs_home={diff_hd:.2%}")
                if nb_d < 0.20 or diff_hd < 0.12:
                    fatal_errors.append(f"点击【套牌模式】后未正常切换 (lum={lum_d:.1f}, diff={diff_hd:.2%})")

                # 点击下拉框展开查看各角色初始卡牌
                page.mouse.click(1055, 72)
                time.sleep(0.8)
                page.screenshot(path=str(out_dir / "e2e_02b_deck_dropdown.png"))
                # 点击关闭下拉并返回首页（先 ESC 再点顶栏【← 首页】）
                page.keyboard.press("Escape")
                time.sleep(0.4)
                page.mouse.click(972, 34)
                time.sleep(1.0)

            # 2) 从首页点击左侧【标准模式一 · 原有角色】验证 2×6 12 原版职业全屏选角界面（默认第 1 位即为 STS2 重制版【铁甲战士】）
            if not fatal_errors:
                print("[e2e] 点击【标准模式一 · 原有角色】进入全屏 12 职业无文字选角界面...")
                page.mouse.click(352, 508)
                time.sleep(1.4)
                shot_char = out_dir / "e2e_03_char_select.png"
                page.screenshot(path=str(shot_char))
                lum_ch, nb_ch = analyze_image(shot_char)
                diff_hc = image_diff_ratio(shot_home, shot_char)
                print(f"[e2e] 标准选角页状态: avg_lum={lum_ch:.1f}, non_black={nb_ch:.2%}, diff_vs_home={diff_hc:.2%}")
                if nb_ch < 0.20 or diff_hc < 0.10:
                    fatal_errors.append(f"点击【标准模式】后未进入选角界面 (lum={lum_ch:.1f}, diff={diff_hc:.2%})")

                # 点击第 2 张全屏英雄立绘验证选角切换高亮，随后切回第 1 位【铁甲战士】实机验证 STS2 Spine 多骨骼蒙皮战斗渲染
                page.mouse.click(320, 180)
                time.sleep(0.6)
                page.screenshot(path=str(out_dir / "e2e_03b_char_select_morpheus.png"))
                page.mouse.click(106, 180)
                time.sleep(0.6)

                # 点击右下角悬浮【战斗 →】按钮进入 Act 1 先古之民（涅奥）赐福三选一弹窗
                print("[e2e] 确认角色点击右下角悬浮【战斗 →】触发 Act 1 先古之民（涅奥）赐福...")
                page.mouse.click(1201, 682)
                time.sleep(1.8)
                shot_neow = out_dir / "e2e_04a_ancient_neow.png"
                page.screenshot(path=str(shot_neow))
                # 选中中央第 2 张涅奥赐福卡，并点击右下角【确认】；若抽中立即升级/变化/加牌先古宝物会弹出【先古赐福生效】结果对照屏，顺手点右下角【继续 →】关闭再进入地图
                page.mouse.click(640, 410)
                time.sleep(0.5)
                page.mouse.click(1162, 668)
                time.sleep(1.2)
                page.mouse.click(1160, 668)
                time.sleep(1.0)

                shot_map = out_dir / "e2e_04_map.png"
                page.screenshot(path=str(shot_map))
                lum_m, nb_m = analyze_image(shot_map)
                diff_cm = image_diff_ratio(shot_char, shot_map)
                print(f"[e2e] 地图页状态: avg_lum={lum_m:.1f}, non_black={nb_m:.2%}, diff_vs_char={diff_cm:.2%}")
                if nb_m < 0.20 or lum_m < 18.0:
                    fatal_errors.append(f"选角出发后出现黑屏 (lum={lum_m:.1f}, non_black={nb_m:.2%})")
                if diff_cm < 0.12:
                    fatal_errors.append(f"点击【战斗 →】后画面几乎无变化 (diff={diff_cm:.2%})，疑似未跳转至地图")

            # 3) 纵向爬塔地图页切换暗港再切回密林，然后单击底部第 1 层高亮纯图标起点进入战斗
            if not fatal_errors:
                print("[e2e] 纵向爬塔地图切换暗港再切回密林，单击底部第 1 层起点进入战斗...")
                page.mouse.click(142, 24)
                time.sleep(1.0)
                shot_map2 = out_dir / "e2e_04b_map_underdocks.png"
                page.screenshot(path=str(shot_map2))
                page.mouse.click(142, 24)
                time.sleep(1.2)
                # 纵向 15 层 × 7 轨爬塔图自动滚动到最底部，第 1 层起点在屏幕 y≈624，横向 7 轨居中排布
                tmp_probe = out_dir / "_probe_map_click.png"
                for node_x in (177, 329, 480, 632, 784, 935, 1087):
                    page.mouse.click(node_x, 624)
                    time.sleep(1.0)
                    page.screenshot(path=str(tmp_probe))
                    if image_diff_ratio(shot_map2, tmp_probe) > 0.14:
                        break
                if tmp_probe.exists():
                    tmp_probe.unlink()
                time.sleep(1.5)

                shot_combat = out_dir / "e2e_05_combat.png"
                page.screenshot(path=str(shot_combat))
                lum_c, nb_c = analyze_image(shot_combat)
                diff_mc = image_diff_ratio(shot_map2, shot_combat)
                print(f"[e2e] 战斗页状态: avg_lum={lum_c:.1f}, non_black={nb_c:.2%}, diff_vs_map={diff_mc:.2%}")
                if nb_c < 0.20 or lum_c < 18.0:
                    fatal_errors.append(f"进入战斗页后出现黑屏 (lum={lum_c:.1f})")
                if diff_mc < 0.12:
                    fatal_errors.append(f"点击【迎战】后画面无变化 (diff={diff_mc:.2%})，疑似未进入战斗")

                # 实机点击怪物与英雄校验《杀戮尖塔》风格详情浮卡
                print("[e2e] 点击怪物与英雄验证《杀戮尖塔》详情浮卡...")
                page.mouse.click(960, 290)
                time.sleep(0.6)
                page.screenshot(path=str(out_dir / "e2e_05b_inspect_enemy.png"))
                page.mouse.click(210, 280)
                time.sleep(0.6)
                page.screenshot(path=str(out_dir / "e2e_05c_inspect_hero.png"))
                page.mouse.click(640, 140)
                time.sleep(0.3)

            # 4) 战斗内拖拽打牌（拖向右侧怪物确保单体攻击牌与技能牌均可触发动作）+ 抓拍铁甲战士挥剑动作帧 + 推进回合
            if not fatal_errors:
                print("[e2e] 战斗内拖拽出牌并抓拍铁甲战士骨骼蒙皮动作帧...")
                for idx_c, card_x in enumerate((640, 520, 760)):
                    page.mouse.move(card_x, 620)
                    page.mouse.down()
                    page.mouse.move(920, 290, steps=8)
                    page.mouse.up()
                    if idx_c == 0:
                        time.sleep(0.18)
                        page.screenshot(path=str(out_dir / "e2e_05e_ironclad_action_midframe.png"))
                        time.sleep(0.55)
                    else:
                        time.sleep(0.7)
                page.mouse.click(1176, 580)
                time.sleep(2.4)
                shot_turn2 = out_dir / "e2e_06_combat_turn2.png"
                page.screenshot(path=str(shot_turn2))
                lum_t2, nb_t2 = analyze_image(shot_turn2)
                print(f"[e2e] 回合推进后战斗页状态: avg_lum={lum_t2:.1f}, non_black={nb_t2:.2%}")
                if nb_t2 < 0.20:
                    fatal_errors.append("战斗推进回合后出现黑屏")

            # 先关闭首个 WebGL2 上下文释放软渲染资源，再开启安卓 3x 全面屏横屏验证防超时！
            context.close()

            if not fatal_errors:
                print("[e2e] 模拟安卓高分屏手机全屏横屏 (915x412 @ DPR=3.0) 验证防裁切与字体锐度...")
                m_ctx = browser.new_context(viewport={"width": 915, "height": 412}, device_scale_factor=3)
                m_page = m_ctx.new_page()
                m_page.on("dialog", on_dialog)
                m_page.on("pageerror", on_pageerror)
                m_page.on("console", on_console)
                m_page.goto(url, wait_until="domcontentloaded", timeout=45000)
                m_page.wait_for_selector("#canvas", timeout=45000)
                # 轮询等待 Godot WASM 在 3x 高分屏视口下完成 Canvas 物理缓冲区初始化（最长 24s，兼容 SW 首次激活刷新，彻底消除 CI 偶发超时）
                rect_info = None
                for _wait_i in range(48):
                    try:
                        rect_info = m_page.evaluate("""() => {
                            const c = document.getElementById('canvas');
                            const r = c ? c.getBoundingClientRect() : null;
                            return {
                                innerW: window.innerWidth,
                                innerH: window.innerHeight,
                                dpr: window.devicePixelRatio,
                                cssW: r ? Math.round(r.width) : 0,
                                cssH: r ? Math.round(r.height) : 0,
                                bufW: c ? c.width : 0,
                                bufH: c ? c.height : 0
                            };
                        }""")
                    except Exception:
                        time.sleep(0.5)
                        continue
                    if rect_info and rect_info["bufW"] >= rect_info["innerW"] * 2:
                        break
                    time.sleep(0.5)
                if rect_info is None:
                    rect_info = {"innerW": 915, "innerH": 412, "dpr": 3, "cssW": 0, "cssH": 0, "bufW": 0, "bufH": 0}
                time.sleep(1.0)
                print(f"[e2e] 手机 3x 横屏 Canvas 几何校验: {rect_info}")
                if abs(rect_info["cssW"] - rect_info["innerW"]) > 4 or abs(rect_info["cssH"] - rect_info["innerH"]) > 4:
                    fatal_errors.append(f"手机横屏 Canvas CSS 尺寸与视口失配（疑似裁切）: {rect_info}")
                if rect_info["bufW"] < rect_info["innerW"] * 2:
                    fatal_errors.append(f"手机 3x 屏 Canvas 物理像素过低（会导致字糊）: {rect_info}")
                shot_mobile = out_dir / "e2e_06_mobile_3x_landscape.png"
                m_page.screenshot(path=str(shot_mobile))
                m_ctx.close()

            browser.close()
    finally:
        httpd.shutdown()

    # 写出控制台日志便于排障
    (out_dir / "console.log").write_text("\n".join(console_logs), encoding="utf-8")

    if fatal_errors:
        print("\n=== E2E 真实浏览器验收失败 ===")
        for e in fatal_errors:
            print("  FAIL:", e)
        return 1

    print("\n=== E2E 真实浏览器多步点击 + WebGL2 + 非黑屏验收全部通过！ ===")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
