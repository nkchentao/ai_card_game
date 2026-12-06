class_name FullscreenHelper
extends RefCounted

## 跨平台全屏切换工具（Phase 3.1.2 + Phase 6.4.4 原生 DOM 同步手势热区架构）：
## - 彻底根治 Godot 4.3 HTML5 在 requestAnimationFrame 中异步触发导致移动浏览器判定“手势过期”拒绝全屏的问题；
## - Web 端在 Godot 全屏按钮正上方精准覆盖一层 100% 透明的原生 DOM <button>（以按钮中心点对称外扩触控缓冲并 clamp 在视口内），
##   同时绑定原生 touchend（宽容 28px 手指微滑容差）与 click 双通道同步手势 + 380ms 防抖锁，
##   解决安卓 Chrome 单手点击右上角轻滑吞 click、竖屏小按钮右溢偏移及重复触发反转问题；
## - 全屏请求具备多级 Promise 拒绝回退链（documentElement 带参 -> 无参 -> webkit -> canvas -> body），
##   并监听 window.visualViewport resize/scroll 与定时轻量重排，彻底消除地址栏伸缩导致的热区漂移；
## - Web 端以 document.fullscreenElement 为唯一权威状态源，不再受 DisplayServer 状态滞后干扰；
## - 桌面/移动端原生 App（非 Web）继续走 Godot DisplayServer.window_set_mode()。

static var _web_initialized: bool = false
static var _active_hotspot_owner: String = ""
static var _last_hotspot_rect: Rect2 = Rect2(-1, -1, -1, -1)
static var _last_hotspot_visible: bool = false


static func is_fullscreen() -> bool:
	if OS.has_feature("web"):
		var web_fs: Variant = JavaScriptBridge.eval(
			"Boolean(document.fullscreenElement || document.webkitFullscreenElement || document.mozFullScreenElement || document.msFullscreenElement)",
			true
		)
		return bool(web_fs)
	var mode: int = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


static func get_button_text() -> String:
	return "退出全屏" if is_fullscreen() else "全屏"


static func toggle_fullscreen() -> bool:
	## 非 Web 原生端直接切换；Web 端作为键盘/兜底入口，走同一套带 380ms 防抖锁的 JS 切换函数，绝不双触发反转
	if OS.has_feature("web"):
		_ensure_web_bridge()
		JavaScriptBridge.eval("window.__aiCardToggleFullscreen && window.__aiCardToggleFullscreen('godot')", true)
		return is_fullscreen()

	if is_fullscreen():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		return false
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	return true


static func sync_web_button_hotspot(owner_id: String, btn: Control, active: bool) -> void:
	## 将当前可见页面中的 Godot 全屏按钮位置实时同步给原生 DOM 透明热区，实现 100% 必成同步手势全屏
	if not OS.has_feature("web"):
		return
	_ensure_web_bridge()

	if not active or btn == null or not is_instance_valid(btn) or not btn.is_visible_in_tree():
		if _active_hotspot_owner == owner_id and _last_hotspot_visible:
			_last_hotspot_visible = false
			_active_hotspot_owner = ""
			JavaScriptBridge.eval("window.__aiCardSetFsHotspot && window.__aiCardSetFsHotspot(false, 0, 0, 0, 0)", true)
		return

	var vp_size: Vector2 = btn.get_viewport_rect().size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		return
	var r: Rect2 = btn.get_global_rect()
	if r.size.x <= 1.0 or r.size.y <= 1.0:
		return

	var norm := Rect2(
		r.position.x / vp_size.x,
		r.position.y / vp_size.y,
		r.size.x / vp_size.x,
		r.size.y / vp_size.y
	)
	var owner_changed: bool = (_active_hotspot_owner != owner_id)
	_active_hotspot_owner = owner_id

	var moved: bool = (
		owner_changed
		or not _last_hotspot_visible
		or absf(norm.position.x - _last_hotspot_rect.position.x) > 0.002
		or absf(norm.position.y - _last_hotspot_rect.position.y) > 0.002
		or absf(norm.size.x - _last_hotspot_rect.size.x) > 0.002
		or absf(norm.size.y - _last_hotspot_rect.size.y) > 0.002
	)
	if not moved:
		return

	_last_hotspot_visible = true
	_last_hotspot_rect = norm
	JavaScriptBridge.eval(
		"window.__aiCardSetFsHotspot && window.__aiCardSetFsHotspot(true, %.5f, %.5f, %.5f, %.5f)" % [
			norm.position.x, norm.position.y, norm.size.x, norm.size.y
		],
		true
	)


static func _ensure_web_bridge() -> void:
	if _web_initialized or not OS.has_feature("web"):
		return
	_web_initialized = true
	var js := """
	(function() {
		if (window.__aiCardFsBridgeReady) return;
		window.__aiCardFsBridgeReady = true;

		var state = { visible: false, nx: 0, ny: 0, nw: 0, nh: 0 };
		var lastToggleTs = 0;
		var TOGGLE_DEBOUNCE_MS = 380;
		var lastStyleSig = '';

		var isFs = function() {
			return Boolean(
				document.fullscreenElement ||
				document.webkitFullscreenElement ||
				document.mozFullScreenElement ||
				document.msFullscreenElement
			);
		};

		var lockLandscape = function() {
			try {
				if (screen.orientation && screen.orientation.lock) {
					screen.orientation.lock('landscape').catch(function() {});
				}
			} catch (e) {}
		};

		var unlockOrientation = function() {
			try {
				if (screen.orientation && screen.orientation.unlock) {
					screen.orientation.unlock();
				}
			} catch (e) {}
		};

		var runFsAttempts = function(attempts, idx, onAllFailed) {
			if (idx >= attempts.length) {
				if (onAllFailed) onAllFailed();
				return;
			}
			var fn = attempts[idx];
			try {
				var res = fn();
				if (res && typeof res.then === 'function') {
					res.then(function() {
						lockLandscape();
						setTimeout(layoutHotspot, 100);
					}).catch(function() {
						runFsAttempts(attempts, idx + 1, onAllFailed);
					});
				} else {
					lockLandscape();
					setTimeout(layoutHotspot, 100);
				}
			} catch (err) {
				runFsAttempts(attempts, idx + 1, onAllFailed);
			}
		};

		window.__aiCardToggleFullscreen = function(source) {
			var now = Date.now();
			if (now - lastToggleTs < TOGGLE_DEBOUNCE_MS) {
				return;
			}
			lastToggleTs = now;
			try {
				var doc = document;
				if (isFs()) {
					var ex = doc.exitFullscreen || doc.webkitExitFullscreen || doc.mozCancelFullScreen || doc.msExitFullscreen;
					if (ex) {
						var pEx = ex.call(doc);
						if (pEx && typeof pEx.then === 'function') {
							pEx.then(unlockOrientation).catch(function() {
								lastToggleTs = 0;
								unlockOrientation();
							});
						} else {
							unlockOrientation();
						}
					} else {
						lastToggleTs = 0;
					}
					return;
				}
				var root = doc.documentElement;
				var canvas = doc.getElementById('canvas') || doc.querySelector('canvas');
				var body = doc.body;
				var attempts = [];
				if (root && root.requestFullscreen) {
					attempts.push(function() { return root.requestFullscreen({ navigationUI: 'hide' }); });
					attempts.push(function() { return root.requestFullscreen(); });
				}
				if (root && root.webkitRequestFullscreen) {
					attempts.push(function() { return root.webkitRequestFullscreen(); });
				}
				if (root && root.mozRequestFullScreen) {
					attempts.push(function() { return root.mozRequestFullScreen(); });
				}
				if (root && root.msRequestFullscreen) {
					attempts.push(function() { return root.msRequestFullscreen(); });
				}
				if (canvas && canvas.requestFullscreen) {
					attempts.push(function() { return canvas.requestFullscreen(); });
				}
				if (canvas && canvas.webkitRequestFullscreen) {
					attempts.push(function() { return canvas.webkitRequestFullscreen(); });
				}
				if (body && body.requestFullscreen) {
					attempts.push(function() { return body.requestFullscreen(); });
				}
				if (attempts.length === 0) {
					lastToggleTs = 0;
					return;
				}
				runFsAttempts(attempts, 0, function() {
					// 若当前通道（如部分老 WebView 的 touchend）被拒，立刻释放锁以便紧随其后的 click 无缝补救
					lastToggleTs = 0;
				});
			} catch (e) {
				lastToggleTs = 0;
			}
		};

		var btn = document.getElementById('ai-card-fs-hotspot');
		if (!btn) {
			btn = document.createElement('button');
			btn.id = 'ai-card-fs-hotspot';
			btn.type = 'button';
			btn.setAttribute('aria-label', '切换全屏');
			btn.style.position = 'fixed';
			btn.style.zIndex = '2147483647';
			btn.style.opacity = '0';
			btn.style.background = 'transparent';
			btn.style.border = 'none';
			btn.style.padding = '0';
			btn.style.margin = '0';
			btn.style.cursor = 'pointer';
			btn.style.outline = 'none';
			btn.style.webkitTapHighlightColor = 'transparent';
			btn.style.touchAction = 'manipulation';
			btn.style.userSelect = 'none';
			btn.style.webkitUserSelect = 'none';
			btn.style.display = 'none';
			document.body.appendChild(btn);

			// 阻断底层 Canvas 收到同一按下事件，消除与 Godot 按钮冲突
			var stopPass = function(ev) {
				ev.stopPropagation();
			};
			btn.addEventListener('pointerdown', stopPass, false);
			btn.addEventListener('touchstart', stopPass, { passive: true });
			btn.addEventListener('mousedown', stopPass, false);

			// 移动端主通道：原生 touchend（允许 28px 手指微滑容差，彻底解决单手戳右上角微滑被安卓 Chrome 吞掉 click 的痛点）
			btn.addEventListener('touchend', function(ev) {
				ev.stopPropagation();
				if (!ev.changedTouches || ev.changedTouches.length === 0) return;
				var t = ev.changedTouches[0];
				var r = btn.getBoundingClientRect();
				var slop = 28;
				if (
					t.clientX >= r.left - slop &&
					t.clientX <= r.right + slop &&
					t.clientY >= r.top - slop &&
					t.clientY <= r.bottom + slop
				) {
					if (ev.cancelable) ev.preventDefault();
					window.__aiCardToggleFullscreen('touchend');
					setTimeout(layoutHotspot, 120);
				}
			}, { passive: false });

			// 桌面鼠标 + 移动端兜底通道：原生同步 click（与 touchend 共享 380ms 防抖锁，绝不双触发反转）
			btn.addEventListener('click', function(ev) {
				ev.preventDefault();
				ev.stopPropagation();
				window.__aiCardToggleFullscreen('click');
				setTimeout(layoutHotspot, 120);
			}, false);
		}

		var layoutHotspot = function() {
			if (!state.visible) {
				if (lastStyleSig !== 'hidden') {
					lastStyleSig = 'hidden';
					btn.style.display = 'none';
				}
				return;
			}
			var canvas = document.getElementById('canvas') || document.querySelector('canvas');
			if (!canvas) {
				if (lastStyleSig !== 'hidden') {
					lastStyleSig = 'hidden';
					btn.style.display = 'none';
				}
				return;
			}
			var cr = canvas.getBoundingClientRect();
			if (cr.width <= 1 || cr.height <= 1) {
				if (lastStyleSig !== 'hidden') {
					lastStyleSig = 'hidden';
					btn.style.display = 'none';
				}
				return;
			}
			var bx = cr.left + state.nx * cr.width;
			var by = cr.top + state.ny * cr.height;
			var bw = state.nw * cr.width;
			var bh = state.nh * cr.height;
			var cx = bx + bw * 0.5;
			var cy = by + bh * 0.5;
			// 以按钮中心点对称外扩触控缓冲并 clamp 在 Canvas 内，竖屏小按钮绝不向右溢出屏幕，且不误盖隔壁按钮
			var w = Math.min(cr.width, Math.max(44, bw + 12));
			var h = Math.min(cr.height, Math.max(38, bh + 12));
			var left = Math.min(cr.right - w, Math.max(cr.left, cx - w * 0.5));
			var top = Math.min(cr.bottom - h, Math.max(cr.top, cy - h * 0.5));
			var sig = left.toFixed(1) + ',' + top.toFixed(1) + ',' + w.toFixed(1) + ',' + h.toFixed(1);
			if (sig === lastStyleSig) return;
			lastStyleSig = sig;
			btn.style.left = left + 'px';
			btn.style.top = top + 'px';
			btn.style.width = w + 'px';
			btn.style.height = h + 'px';
			btn.style.display = 'block';
		};

		window.__aiCardSetFsHotspot = function(vis, nx, ny, nw, nh) {
			state.visible = Boolean(vis);
			state.nx = nx;
			state.ny = ny;
			state.nw = nw;
			state.nh = nh;
			layoutHotspot();
		};

		var forceResizeSync = function() {
			try {
				var canvas = document.getElementById('canvas') || document.querySelector('canvas');
				if (canvas) {
					canvas.style.width = '100%';
					canvas.style.height = '100%';
				}
				window.dispatchEvent(new Event('resize'));
			} catch (e) {}
			layoutHotspot();
		};

		var scheduleResizeSync = function() {
			setTimeout(forceResizeSync, 60);
			setTimeout(forceResizeSync, 220);
			setTimeout(forceResizeSync, 520);
		};

		window.addEventListener('resize', layoutHotspot);
		window.addEventListener('scroll', layoutHotspot, { passive: true });
		if (window.visualViewport) {
			window.visualViewport.addEventListener('resize', layoutHotspot);
			window.visualViewport.addEventListener('scroll', layoutHotspot);
		}
		window.addEventListener('orientationchange', scheduleResizeSync);
		document.addEventListener('fullscreenchange', scheduleResizeSync);
		document.addEventListener('webkitfullscreenchange', scheduleResizeSync);
		document.addEventListener('visibilitychange', scheduleResizeSync);
		setInterval(function() {
			if (state.visible) layoutHotspot();
		}, 400);
	})()
	"""
	JavaScriptBridge.eval(js, true)
