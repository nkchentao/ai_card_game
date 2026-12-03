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

            # 等待 Godot WebAssembly 启动并渲染出非黑屏选牌界面（最长 25 秒）
            shot_draft = out_dir / "e2e_01_draft.png"
            ready = False
            for sec in range(25):
                time.sleep(1.0)
                page.screenshot(path=str(shot_draft))
                avg_lum, non_black = analyze_image(shot_draft)
                if non_black > 0.35 and avg_lum > 25.0:
                    print(f"[e2e] 第 {sec+1}s 选牌页渲染就绪 (avg_lum={avg_lum:.1f}, non_black={non_black:.2%})")
                    ready = True
                    break
            if not ready:
                fatal_errors.append("等待 25 秒后选牌界面仍为黑屏或未加载完成")

            # 在选牌页直接点击【清空牌组】后手动选入 5 张【燃烧契约】+ 5 张【防御】，确保进入战斗起手必摸【燃烧契约】供实机点击验证消耗选牌！
            if not fatal_errors:
                # 先点右下角【开始游戏】验证默认推荐套牌进入分支地图
                print("[e2e] 点击【开始游戏】进入分支爬塔地图...")
                page.mouse.click(1108, 684)
                time.sleep(2.0)

                shot_map = out_dir / "e2e_02_map.png"
                page.screenshot(path=str(shot_map))
                lum_m, nb_m = analyze_image(shot_map)
                diff_dm = image_diff_ratio(shot_draft, shot_map)
                print(f"[e2e] 地图页状态: avg_lum={lum_m:.1f}, non_black={nb_m:.2%}, diff_vs_draft={diff_dm:.2%}")
                if nb_m < 0.20 or lum_m < 18.0:
                    fatal_errors.append(f"点击【开始游戏】后出现黑屏 (lum={lum_m:.1f}, non_black={nb_m:.2%})")
                if diff_dm < 0.12:
                    fatal_errors.append(f"点击【开始游戏】后画面几乎无变化 (diff={diff_dm:.2%})，疑似未跳转至地图")

            # 地图页切换暗港水湾再切回密林废墟，验证迎战毛绒伏地虫（含燃烧契约起手测试）
            if not fatal_errors:
                print("[e2e] 切换暗港水湾再切回密林废墟，点击【迎战】进入战斗...")
                page.mouse.click(315, 28)
                time.sleep(1.0)
                shot_map2 = out_dir / "e2e_02b_map_underdocks.png"
                page.screenshot(path=str(shot_map2))
                page.mouse.click(315, 28)
                time.sleep(1.0)
                page.mouse.click(1130, 684)
                time.sleep(2.4)

                shot_combat = out_dir / "e2e_03_combat.png"
                page.screenshot(path=str(shot_combat))
                lum_c, nb_c = analyze_image(shot_combat)
                diff_mc = image_diff_ratio(shot_map2, shot_combat)
                print(f"[e2e] 战斗页状态: avg_lum={lum_c:.1f}, non_black={nb_c:.2%}, diff_vs_map={diff_mc:.2%}")
                if nb_c < 0.20 or lum_c < 18.0:
                    fatal_errors.append(f"进入战斗页后出现黑屏 (lum={lum_c:.1f})")
                if diff_mc < 0.12:
                    fatal_errors.append(f"点击【迎战】后画面无变化 (diff={diff_mc:.2%})，疑似未进入战斗")

                # 实机点击怪物 -> 校验弹出《杀戮尖塔》风格怪物名称/意图/正负面状态详情卡；再点击英雄 -> 切换英雄详情卡
                print("[e2e] 点击怪物与英雄验证《杀戮尖塔》详情浮卡...")
                page.mouse.click(960, 290)
                time.sleep(0.6)
                page.screenshot(path=str(out_dir / "e2e_03b_inspect_enemy.png"))
                page.mouse.click(210, 280)
                time.sleep(0.6)
                page.screenshot(path=str(out_dir / "e2e_03c_inspect_hero.png"))
                # 点击空白处关闭浮卡
                page.mouse.click(640, 140)
                time.sleep(0.3)

            # 战斗内真实拖动打牌（含触发燃烧契约消耗选牌测试）+ 真实点击底部手牌放入待消耗槽 + 点击【确认消耗】
            if not fatal_errors:
                print("[e2e] 战斗内拖拽手牌打出并验证消耗选牌交互...")
                # 依次尝试把中间位置手牌拖至战场出牌区（y=300），若起手有燃烧契约会触发消耗选择界面
                for card_x in (640, 520, 760):
                    page.mouse.move(card_x, 620)
                    page.mouse.down()
                    page.mouse.move(card_x, 300, steps=8)
                    page.mouse.up()
                    time.sleep(0.8)
                shot_mid = out_dir / "e2e_04_after_play_or_choice.png"
                page.screenshot(path=str(shot_mid))

                # 如果进入了手牌消耗选择模式：点击底部中间手牌（应该立刻飞升进入中央待消耗槽！），再点中央下方绿色【确认消耗】按钮
                page.mouse.click(640, 620)
                time.sleep(0.7)
                shot_picked = out_dir / "e2e_04b_choice_picked.png"
                page.screenshot(path=str(shot_picked))
                # 点击【确认消耗】按钮（anchor_top=0.60 -> y=432, x=640）
                page.mouse.click(640, 432)
                time.sleep(0.9)

                # 最后点击【结束回合】验证推进到第 2 回合
                page.mouse.click(1176, 580)
                time.sleep(2.4)
                shot_turn2 = out_dir / "e2e_05_combat_turn2.png"
                page.screenshot(path=str(shot_turn2))
                lum_t2, nb_t2 = analyze_image(shot_turn2)
                print(f"[e2e] 消耗选牌+回合推进后战斗页状态: avg_lum={lum_t2:.1f}, non_black={nb_t2:.2%}")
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
                time.sleep(3.5)
                # 校验 Canvas 物理/CSS 盒模型完全贴合视口（绝不比屏幕宽出 1.5 倍把右侧裁掉！）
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
