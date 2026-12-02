class_name FullscreenHelper
extends RefCounted

## 跨平台全屏切换工具：支持 HTML5 浏览器 Fullscreen API（含横屏辅助）与桌面/原生全屏切换。


static func is_fullscreen() -> bool:
	if OS.has_feature("web"):
		var res: Variant = JavaScriptBridge.eval("Boolean(document.fullscreenElement || document.webkitFullscreenElement)", true)
		return bool(res)
	var mode: int = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


static func toggle_fullscreen() -> bool:
	if OS.has_feature("web"):
		var js := """
		(function() {
			try {
				var doc = document;
				var el = doc.documentElement;
				var isFs = Boolean(doc.fullscreenElement || doc.webkitFullscreenElement);
				if (!isFs) {
					var req = el.requestFullscreen || el.webkitRequestFullscreen || el.mozRequestFullScreen || el.msRequestFullscreen;
					if (req) {
						var p = req.call(el);
						if (p && p.then) {
							p.then(function() {
								try {
									if (screen.orientation && screen.orientation.lock) {
										screen.orientation.lock('landscape').catch(function(){});
									}
								} catch(e) {}
							}).catch(function(){});
						}
						return true;
					}
					return false;
				} else {
					var ex = doc.exitFullscreen || doc.webkitExitFullscreen || doc.mozCancelFullScreen || doc.msExitFullscreen;
					if (ex) { ex.call(doc); }
					return false;
				}
			} catch (e) {
				return false;
			}
		})()
		"""
		var toggled: Variant = JavaScriptBridge.eval(js, true)
		return bool(toggled)

	if is_fullscreen():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		return false
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	return true
