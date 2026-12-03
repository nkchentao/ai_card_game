class_name FullscreenHelper
extends RefCounted

## 跨平台全屏切换工具（Phase 3.1.2 原生 DOM 同步手势热区架构）：
## - 彻底根治 Godot 4.3 HTML5 在 requestAnimationFrame 中异步触发导致移动浏览器判定“手势过期”拒绝全屏的问题；
## - Web 端在 Godot 全屏按钮正上方精准覆盖一层 100% 透明的原生 DOM <button>（按 Canvas 归一化比例像素级贴合），
##   手指/鼠标直接命中原生 DOM 的同步 click 事件（event.isTrusted === true），第一时间同步调用 requestFullscreen/exitFullscreen，
##   且阻止事件穿透到底下 Canvas，杜绝“点一次触发两次/秒退/状态反转”；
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
	## 非 Web 原生端直接切换；Web 端主要由原生 DOM 同步热区触发，此方法作为键盘/兜底入口
	if OS.has_feature("web"):
		_ensure_web_bridge()
		JavaScriptBridge.eval("window.__aiCardToggleFullscreen && window.__aiCardToggleFullscreen()", true)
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
	_active_hotspot_owner = owner_id

	var moved: bool = (
		not _last_hotspot_visible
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

		window.__aiCardToggleFullscreen = function() {
			try {
				var doc = document;
				if (isFs()) {
					var ex = doc.exitFullscreen || doc.webkitExitFullscreen || doc.mozCancelFullScreen || doc.msExitFullscreen;
					if (ex) {
						var pEx = ex.call(doc);
						if (pEx && pEx.then) pEx.then(unlockOrientation).catch(unlockOrientation);
						else unlockOrientation();
					}
					return;
				}
				var target = doc.documentElement || doc.body || doc.getElementById('canvas') || doc.querySelector('canvas');
				if (!target) return;
				var req = target.requestFullscreen || target.webkitRequestFullscreen || target.mozRequestFullScreen || target.msRequestFullscreen;
				if (req) {
					var pIn = null;
					try {
						pIn = req.call(target, { navigationUI: 'hide' });
					} catch (e1) {
						pIn = req.call(target);
					}
					if (pIn && pIn.then) pIn.then(lockLandscape).catch(function() {});
					else lockLandscape();
				}
			} catch (e) {}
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
			btn.style.display = 'none';
			document.body.appendChild(btn);

			// 阻断底层 Canvas 收到同一点击，彻底消除双触发/反转
			var stopPass = function(ev) {
				ev.stopPropagation();
			};
			btn.addEventListener('pointerdown', stopPass, false);
			btn.addEventListener('touchstart', stopPass, { passive: true });
			btn.addEventListener('mousedown', stopPass, false);
			btn.addEventListener('click', function(ev) {
				ev.preventDefault();
				ev.stopPropagation();
				window.__aiCardToggleFullscreen();
				setTimeout(layoutHotspot, 120);
			}, false);
		}

		var layoutHotspot = function() {
			if (!state.visible) {
				btn.style.display = 'none';
				return;
			}
			var canvas = document.getElementById('canvas') || document.querySelector('canvas');
			if (!canvas) {
				btn.style.display = 'none';
				return;
			}
			var cr = canvas.getBoundingClientRect();
			if (cr.width <= 1 || cr.height <= 1) {
				btn.style.display = 'none';
				return;
			}
			btn.style.left = (cr.left + state.nx * cr.width) + 'px';
			btn.style.top = (cr.top + state.ny * cr.height) + 'px';
			btn.style.width = Math.max(36, state.nw * cr.width) + 'px';
			btn.style.height = Math.max(28, state.nh * cr.height) + 'px';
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
		window.addEventListener('orientationchange', scheduleResizeSync);
		document.addEventListener('fullscreenchange', scheduleResizeSync);
		document.addEventListener('webkitfullscreenchange', scheduleResizeSync);
		document.addEventListener('webkitfullscreenchange', function() { setTimeout(layoutHotspot, 80); });
	})()
	"""
	JavaScriptBridge.eval(js, true)
