class_name FullscreenHelper
extends RefCounted

## 跨平台全屏切换工具（Phase 3.0.1 加固版）：
## - Web 端兼容标准 / webkit / moz / ms Fullscreen API 与 Godot DisplayServer，并内置同步手势兜底
##   （若按钮异步回调触发时被移动浏览器判定手势过期，自动在本次抬手 touchend/pointerup/click 同步手势中立即拉起全屏）；
## - 退出全屏同时清理 DisplayServer 与 document.exitFullscreen()，避免状态卡死或反转；
## - 按钮文案应始终以 is_fullscreen() 真实状态为准做实时同步，不依赖同步返回值盲猜。


static func is_fullscreen() -> bool:
	var mode: int = DisplayServer.window_get_mode()
	var ds_fs: bool = (mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	if OS.has_feature("web"):
		var web_fs: Variant = JavaScriptBridge.eval(
			"Boolean(document.fullscreenElement || document.webkitFullscreenElement || document.mozFullScreenElement || document.msFullscreenElement)",
			true
		)
		return bool(web_fs) or ds_fs
	return ds_fs


static func toggle_fullscreen() -> bool:
	var currently_fs: bool = is_fullscreen()
	if OS.has_feature("web"):
		if currently_fs:
			_web_exit_fullscreen()
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			return false
		else:
			_web_enter_fullscreen()
			return true

	if currently_fs:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		return false
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	return true


static func _web_enter_fullscreen() -> void:
	var js := """
	(function() {
		try {
			var doc = document;
			var target = doc.documentElement || doc.getElementById('canvas') || doc.querySelector('canvas');
			if (!target) return;
			if (window.__aiCardFsCleanup) {
				try { window.__aiCardFsCleanup(); } catch (e) {}
				window.__aiCardFsCleanup = null;
			}
			var lockLandscape = function() {
				try {
					if (screen.orientation && screen.orientation.lock) {
						screen.orientation.lock('landscape').catch(function() {});
					}
				} catch (e) {}
			};
			var doEnter = function() {
				var req = target.requestFullscreen || target.webkitRequestFullscreen || target.mozRequestFullScreen || target.msRequestFullscreen;
				if (!req) return null;
				return req.call(target);
			};
			var armSyncGestureFallback = function() {
				if (window.__aiCardFsCleanup) return;
				var triggered = false;
				var cleanup = function() {
					window.removeEventListener('touchend', onGesture, true);
					window.removeEventListener('pointerup', onGesture, true);
					window.removeEventListener('click', onGesture, true);
					window.__aiCardFsCleanup = null;
				};
				var onGesture = function() {
					if (triggered) return;
					triggered = true;
					cleanup();
					if (doc.fullscreenElement || doc.webkitFullscreenElement) return;
					try {
						var p2 = doEnter();
						if (p2 && p2.then) { p2.then(lockLandscape).catch(function() {}); }
					} catch (e) {}
				};
				window.__aiCardFsCleanup = cleanup;
				window.addEventListener('touchend', onGesture, { capture: true, once: true });
				window.addEventListener('pointerup', onGesture, { capture: true, once: true });
				window.addEventListener('click', onGesture, { capture: true, once: true });
				setTimeout(function() { if (!triggered && window.__aiCardFsCleanup) window.__aiCardFsCleanup(); }, 2500);
			};
			var p = doEnter();
			if (p && p.then) {
				p.then(lockLandscape).catch(function() {
					armSyncGestureFallback();
				});
			} else if (!(doc.fullscreenElement || doc.webkitFullscreenElement)) {
				armSyncGestureFallback();
			}
		} catch (e) {}
	})()
	"""
	JavaScriptBridge.eval(js, true)


static func _web_exit_fullscreen() -> void:
	var js := """
	(function() {
		try {
			if (window.__aiCardFsCleanup) {
				try { window.__aiCardFsCleanup(); } catch (e) {}
				window.__aiCardFsCleanup = null;
			}
			var doc = document;
			var unlockOri = function() {
				try {
					if (screen.orientation && screen.orientation.unlock) {
						screen.orientation.unlock();
					}
				} catch (e) {}
			};
			var ex = doc.exitFullscreen || doc.webkitExitFullscreen || doc.mozCancelFullScreen || doc.msExitFullscreen;
			if (ex && (doc.fullscreenElement || doc.webkitFullscreenElement || doc.mozFullScreenElement || doc.msFullscreenElement)) {
				var p = ex.call(doc);
				if (p && p.then) {
					p.then(unlockOri).catch(unlockOri);
				} else {
					unlockOri();
				}
			} else {
				unlockOri();
			}
		} catch (e) {}
	})()
	"""
	JavaScriptBridge.eval(js, true)
