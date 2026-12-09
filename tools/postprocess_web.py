#!/usr/bin/env python3
"""
HTML5（Web）构建后处理瘦身与省流量缓存脚本：
1. 若环境存在 wasm-opt（binaryen），对 index.wasm 执行 -Oz 极限体积压缩并同步修正 index.html 中的 fileSizes；
2. 基于 index.wasm 与 index.pck 的真实内容 SHA-256 指纹生成双桶智能 Service Worker（sw.js）：
   - 引擎桶（index.wasm / index.js / audio.worklet.js）：长期 Cache-First，后续更新卡牌与 UI 时 0 流量复用引擎；
   - 数据桶（index.pck）：同版本内 Cache-First（二次打开近 0 流量秒进），发新版时指纹变化自动仅拉取新版 index.pck；
3. 在 index.html 注入轻量 Service Worker 注册脚本（带 updateViaCache: 'none' 确保及时感知新版本）。
"""
import hashlib
import re
import shutil
import subprocess
import sys
from pathlib import Path


def sha256_short(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()[:10]


def optimize_wasm(wasm_path: Path) -> None:
    wasm_opt = shutil.which("wasm-opt")
    if not wasm_opt:
        print("[postprocess_web] 未检测到 wasm-opt，跳过 wasm 二次压缩")
        return

    before = wasm_path.stat().st_size
    tmp_out = wasm_path.with_suffix(".wasm.opt")
    cmd = [
        wasm_opt,
        "-Oz",
        "--strip-debug",
        "--strip-producers",
        "--enable-bulk-memory",
        "--enable-sign-ext",
        "--enable-mutable-globals",
        "--enable-nontrapping-float-to-int",
        "--enable-simd",
        "--enable-reference-types",
        "--enable-exception-handling",
        "--enable-multivalue",
        str(wasm_path),
        "-o",
        str(tmp_out),
    ]
    print(f"[postprocess_web] 正在执行 wasm-opt -Oz 优化 {wasm_path.name} ...")
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0 or not tmp_out.exists():
        print(f"[postprocess_web] wasm-opt 跳过（返回码 {res.returncode}）: {res.stderr.strip()[:300]}")
        if tmp_out.exists():
            tmp_out.unlink()
        return

    after = tmp_out.stat().st_size
    if after < before:
        tmp_out.replace(wasm_path)
        saved_pct = (1.0 - after / before) * 100.0
        print(
            f"[postprocess_web] index.wasm 压缩完成: "
            f"{before/1048576:.2f} MB -> {after/1048576:.2f} MB (节省 {saved_pct:.1f}%)"
        )
    else:
        tmp_out.unlink()
        print("[postprocess_web] wasm-opt 未进一步缩小，保留原始 wasm")


def patch_index_html(web_dir: Path, wasm_size: int, pck_size: int, pck_hash: str) -> None:
    html_path = web_dir / "index.html"
    if not html_path.exists():
        return
    html = html_path.read_text(encoding="utf-8")

    # 1. 精准更新 Godot 进度条依赖的 fileSizes（防止 wasm-opt 缩容后进度条停在 85%）
    html = re.sub(
        r'("index\.wasm"\s*:\s*)\d+',
        rf"\g<1>{wasm_size}",
        html,
    )
    html = re.sub(
        r'("index\.pck"\s*:\s*)\d+',
        rf"\g<1>{pck_size}",
        html,
    )

    # 2. 注入移动端 WebGL2 稳定性保护（绝不篡改 devicePixelRatio 以防全屏裁切与字糊；仅关闭多余 MSAA 保稳定）+ Service Worker 注册
    if "sw.js" not in html:
        if "<head>" in html:
            gl_guard = """<script>
(function () {
  var origGetContext = HTMLCanvasElement.prototype.getContext;
  if (origGetContext) {
    HTMLCanvasElement.prototype.getContext = function (type, attrs) {
      if (type === 'webgl2' || type === 'webgl') {
        var opt = Object.assign({}, attrs || {}, {
          antialias: false,
          powerPreference: 'default',
          preserveDrawingBuffer: false
        });
        return origGetContext.call(this, type, opt);
      }
      return origGetContext.call(this, type, attrs);
    };
  }
  // Web AudioContext 全局保底解锁器（根治 iOS Safari / Android Chrome / 微信内置浏览器挂起静音）
  var trackedAudioCtxs = [];
  function wrapAudioCtx(OrigCtor) {
    if (!OrigCtor || OrigCtor.__aiCardWrapped) return OrigCtor;
    var Wrapped = function () {
      var ctx = arguments.length ? new OrigCtor(arguments[0]) : new OrigCtor();
      trackedAudioCtxs.push(ctx);
      return ctx;
    };
    Wrapped.prototype = OrigCtor.prototype;
    Wrapped.__aiCardWrapped = true;
    return Wrapped;
  }
  if (window.AudioContext) window.AudioContext = wrapAudioCtx(window.AudioContext);
  if (window.webkitAudioContext) window.webkitAudioContext = wrapAudioCtx(window.webkitAudioContext);
  window.__aiCardResumeAudio = function () {
    for (var i = 0; i < trackedAudioCtxs.length; i++) {
      var c = trackedAudioCtxs[i];
      if (c && c.state !== 'running' && typeof c.resume === 'function') {
        try { c.resume().catch(function () {}); } catch (e) {}
      }
    }
  };
  ['pointerdown', 'pointerup', 'touchstart', 'touchend', 'click', 'keydown'].forEach(function (evt) {
    window.addEventListener(evt, window.__aiCardResumeAudio, { passive: true, capture: true });
  });
})();
</script>"""
            html = html.replace("<head>", "<head>\n" + gl_guard, 1)
        sw_only = f"""<script>
(function () {{
  var PCK_VER = '{pck_hash}';
  if ('serviceWorker' in navigator) {{
    var reloaded = false;
    navigator.serviceWorker.addEventListener('controllerchange', function () {{
      if (reloaded) return;
      if (sessionStorage.getItem('ai_card_sw_reloaded') === PCK_VER) return;
      reloaded = true;
      sessionStorage.setItem('ai_card_sw_reloaded', PCK_VER);
      window.location.reload();
    }});
    window.addEventListener('load', function () {{
      navigator.serviceWorker.register('./sw.js', {{ updateViaCache: 'none' }}).then(function (reg) {{
        if (reg && reg.update) reg.update().catch(function () {{}});
      }}).catch(function () {{}});
    }});
  }}
  if ('caches' in window) {{
    caches.keys().then(function (keys) {{
      var stale = keys.filter(function (k) {{ return k.indexOf('ai-card-pck-') === 0 && k !== 'ai-card-pck-' + PCK_VER; }});
      if (stale.length > 0) {{
        Promise.all(stale.map(function (k) {{ return caches.delete(k); }})).catch(function () {{}});
      }}
    }}).catch(function () {{}});
  }}
}})();
</script>"""
        if "</body>" in html:
            html = html.replace("</body>", sw_only + "\n</body>", 1)
        else:
            html += "\n" + sw_only

    html_path.write_text(html, encoding="utf-8")
    print(f"[postprocess_web] 已更新 index.html（fileSizes: wasm={wasm_size}, pck={pck_size}）并注入 SW 注册")


def write_service_worker(web_dir: Path, wasm_hash: str, pck_hash: str) -> None:
    sw_content = f"""// 自动生成：双桶内容指纹省流量 Service Worker
// 引擎桶长期复用（0 流量重复加载 index.wasm），游戏包桶按版本指纹精准增量更新
const ENGINE_CACHE = 'ai-card-engine-{wasm_hash}';
const DATA_CACHE = 'ai-card-pck-{pck_hash}';
const ENGINE_FILES = ['index.wasm', 'index.js', 'index.audio.worklet.js'];
const DATA_FILES = ['index.pck'];

self.addEventListener('install', (event) => {{
  self.skipWaiting();
}});

self.addEventListener('activate', (event) => {{
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(
        keys
          .filter((k) => k.startsWith('ai-card-') && k !== ENGINE_CACHE && k !== DATA_CACHE)
          .map((k) => caches.delete(k))
      )
    ).then(() => self.clients.claim())
  );
}});

self.addEventListener('fetch', (event) => {{
  if (event.request.method !== 'GET') return;
  const url = new URL(event.request.url);
  if (url.origin !== self.location.origin) return;

  const fname = url.pathname.split('/').pop() || 'index.html';

  // 1. 引擎本体：按引擎指纹永久 Cache-First（后续更新卡牌与 UI 零流量复用！）
  if (ENGINE_FILES.includes(fname)) {{
    event.respondWith(
      caches.open(ENGINE_CACHE).then((cache) =>
        cache.match(event.request).then((hit) => {{
          if (hit) return hit;
          return fetch(event.request).then((resp) => {{
            if (resp && resp.ok) cache.put(event.request, resp.clone());
            return resp;
          }});
        }})
      )
    );
    return;
  }}

  // 2. 游戏数据包：当前版本内 Cache-First（二次打开 0 流量秒开）；发新版时指纹变化自动淘汰旧包拉新版
  if (DATA_FILES.includes(fname)) {{
    event.respondWith(
      caches.open(DATA_CACHE).then((cache) =>
        cache.match(event.request).then((hit) => {{
          if (hit) return hit;
          return fetch(event.request).then((resp) => {{
            if (resp && resp.ok) cache.put(event.request, resp.clone());
            return resp;
          }});
        }})
      )
    );
    return;
  }}

  // 3. 入口 HTML：Network-First（仅 2KB），确保第一时间感知新版本 sw.js
  if (fname === '' || fname === 'index.html') {{
    event.respondWith(
      fetch(event.request)
        .then((resp) => {{
          if (resp && resp.ok) {{
            const copy = resp.clone();
            caches.open(DATA_CACHE).then((c) => c.put(event.request, copy));
          }}
          return resp;
        }})
        .catch(() => caches.match(event.request))
    );
  }}
}});
"""
    (web_dir / "sw.js").write_text(sw_content, encoding="utf-8")
    print(f"[postprocess_web] 已生成 sw.js（ENGINE_CACHE=ai-card-engine-{wasm_hash}, DATA_CACHE=ai-card-pck-{pck_hash}）")


def main() -> int:
    web_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("build/web")
    wasm_path = web_dir / "index.wasm"
    pck_path = web_dir / "index.pck"
    if not wasm_path.exists() or not pck_path.exists():
        print(f"[postprocess_web] 缺少核心 Web 产物: {web_dir}")
        return 1

    optimize_wasm(wasm_path)

    wasm_size = wasm_path.stat().st_size
    pck_size = pck_path.stat().st_size
    wasm_hash = sha256_short(wasm_path)
    pck_hash = sha256_short(pck_path)

    patch_index_html(web_dir, wasm_size, pck_size, pck_hash)
    write_service_worker(web_dir, wasm_hash, pck_hash)

    # 输出预估 gzip 传输体积日志，便于在 CI 直接对比瘦身成效
    import gzip
    for name in ["index.wasm", "index.pck", "index.js", "index.html", "sw.js"]:
        fp = web_dir / name
        if fp.exists():
            raw = fp.read_bytes()
            gz = gzip.compress(raw, compresslevel=6)
            print(
                f"[size-report] {name:24s} raw={len(raw)/1024:8.1f} KB | "
                f"gzip(实测流量)={len(gz)/1024:8.1f} KB"
            )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
