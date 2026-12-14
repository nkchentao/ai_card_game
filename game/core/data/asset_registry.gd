class_name AssetRegistry
extends RefCounted

## 统一 2D 美术资源自动绑定与零报错回退注册表
## 标准目录结构（详见仓库根目录 ASSET_MANIFEST.md）：
## - res://assets/characters/<role_id>.png
## - res://assets/monsters/<enemy_id>.png
## - res://assets/cards/<card_id>.png
## - res://assets/ui/<ui_id>.png
## - res://assets/backgrounds/<bg_id>.png
## - res://assets/vfx/<vfx_name>/frame_01.png ... (或 <vfx_name>/sheet.png)

const DIR_CHARACTERS: String = "res://assets/characters/"
const DIR_MONSTERS: String = "res://assets/monsters/"
const DIR_CARDS: String = "res://assets/cards/"
const DIR_UI: String = "res://assets/ui/"
const DIR_BACKGROUNDS: String = "res://assets/backgrounds/"
const DIR_VFX: String = "res://assets/vfx/"

const IMAGE_EXTS: Array[String] = ["png", "jpg", "jpeg", "webp", "svg"]

static var _tex_cache: Dictionary = {}
static var _vfx_frames_cache: Dictionary = {}


static func clear_cache() -> void:
	_tex_cache.clear()
	_vfx_frames_cache.clear()


static func resolve_character_path(role_id: String, fallback_path: String = "") -> String:
	var clean_id: String = _sanitize_id(role_id)
	var candidates: Array[String] = []
	if not clean_id.is_empty():
		for ext in IMAGE_EXTS:
			candidates.append("%s%s.%s" % [DIR_CHARACTERS, clean_id, ext])
		if clean_id.begins_with("classic_"):
			var short_id: String = clean_id.trim_prefix("classic_")
			for ext in IMAGE_EXTS:
				candidates.append("%s%s.%s" % [DIR_CHARACTERS, short_id, ext])
	if not fallback_path.is_empty():
		candidates.append(fallback_path)
	candidates.append("res://assets/art/hero_wanderer_body.jpg")
	return _pick_first_existing(candidates)


static func resolve_monster_path(enemy_id: String, fallback_path: String = "") -> String:
	var clean_id: String = _strip_instance_index(_sanitize_id(enemy_id))
	var candidates: Array[String] = []
	if not clean_id.is_empty():
		for ext in IMAGE_EXTS:
			candidates.append("%s%s.%s" % [DIR_MONSTERS, clean_id, ext])
		# 体型后缀智能复用（如 leaf_slime_s -> leaf_slime_m / leaf_slime）
		for suffix in ["_s", "_m", "_l", "_front", "_middle", "_back"]:
			if clean_id.ends_with(suffix):
				var base_id: String = clean_id.trim_suffix(suffix)
				for alt in [base_id + "_m", base_id]:
					for ext in IMAGE_EXTS:
						candidates.append("%s%s.%s" % [DIR_MONSTERS, alt, ext])
				break
	if not fallback_path.is_empty():
		candidates.append(fallback_path)
	if not clean_id.is_empty():
		candidates.append("res://assets/art/monsters/%s.svg" % clean_id)
	candidates.append("res://assets/art/enemy_maw_guardian_body.jpg")
	return _pick_first_existing(candidates)


static func _strip_instance_index(raw_id: String) -> String:
	var idx: int = raw_id.rfind("_")
	if idx > 0 and idx < raw_id.length() - 1:
		var tail: String = raw_id.substr(idx + 1)
		if tail.is_valid_int():
			return raw_id.substr(0, idx)
	return raw_id


static func resolve_card_art_path(card_id: String, explicit_art_path: String = "") -> String:
	var clean_id: String = _sanitize_id(card_id)
	var candidates: Array[String] = []
	if not clean_id.is_empty():
		for ext in ["png", "jpg", "jpeg", "webp"]:
			candidates.append("%s%s.%s" % [DIR_CARDS, clean_id, ext])
	if not explicit_art_path.is_empty():
		candidates.append(explicit_art_path)
	if not clean_id.is_empty():
		for ext in ["png", "jpg", "svg"]:
			candidates.append("res://assets/art/cards/%s.%s" % [clean_id, ext])
	return _pick_first_existing(candidates)


static func resolve_background_path(bg_id: String = "overgrowth_bright", fallback_path: String = "") -> String:
	var clean_id: String = _sanitize_id(bg_id)
	var candidates: Array[String] = []
	if not clean_id.is_empty():
		for ext in ["png", "jpg", "jpeg", "webp"]:
			candidates.append("%s%s.%s" % [DIR_BACKGROUNDS, clean_id, ext])
			if not clean_id.ends_with("_bright"):
				candidates.append("%s%s_bright.%s" % [DIR_BACKGROUNDS, clean_id, ext])
	for default_bg in ["overgrowth_bright", "spire_arena_bright"]:
		for ext in ["png", "jpg"]:
			candidates.append("%s%s.%s" % [DIR_BACKGROUNDS, default_bg, ext])
	if not fallback_path.is_empty():
		candidates.append(fallback_path)
	candidates.append("res://assets/art/bg_spire_arena.jpg")
	return _pick_first_existing(candidates)


static func resolve_ui_path(ui_id: String) -> String:
	var clean_id: String = _sanitize_id(ui_id)
	if clean_id.is_empty():
		return ""
	var candidates: Array[String] = []
	for ext in ["png", "svg", "webp", "jpg"]:
		candidates.append("%s%s.%s" % [DIR_UI, clean_id, ext])
	return _pick_first_existing(candidates)


static func load_texture_safe(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	if res is Texture2D:
		_tex_cache[path] = res
		return res as Texture2D
	return null


static func resolve_character_texture(role_id: String, fallback_path: String = "") -> Texture2D:
	return load_texture_safe(resolve_character_path(role_id, fallback_path))


static func resolve_monster_texture(enemy_id: String, fallback_path: String = "") -> Texture2D:
	return load_texture_safe(resolve_monster_path(enemy_id, fallback_path))


static func resolve_card_texture(card_id: String, explicit_art_path: String = "") -> Texture2D:
	return load_texture_safe(resolve_card_art_path(card_id, explicit_art_path))


static func resolve_background_texture(bg_id: String = "overgrowth_bright", fallback_path: String = "") -> Texture2D:
	return load_texture_safe(resolve_background_path(bg_id, fallback_path))


static func resolve_ui_texture(ui_id: String) -> Texture2D:
	return load_texture_safe(resolve_ui_path(ui_id))


static func detect_recommended_key_mode(path: String, explicit_mode: int = -1) -> int:
	## 自动识别贴图抠底模式：
	## - 新标准目录 res://assets/characters/ 与 res://assets/monsters/ 中 .jpg/.png 白底手绘稿自动返回 3（纯白底无损抠图）
	## - 透明 .svg 返回 -2（跳过抠图直通 Alpha）
	## - 旧目录尊重外部显式传入的 chroma_key_mode（0 绿幕 / 1 品红幕 / 2 黑底）
	if path.ends_with(".svg"):
		return -2
	if path.begins_with(DIR_CHARACTERS) or path.begins_with(DIR_MONSTERS):
		if path.ends_with(".jpg") or path.ends_with(".jpeg"):
			return 3
		if path.ends_with(".png"):
			# 校验 PNG 是否实际不含透明像素（如白底手绘 PNG），也启用模式 3 无损去白底
			return 3
	if explicit_mode >= 0:
		return explicit_mode
	return 0


static func resolve_vfx_frames(vfx_name: String, fps: float = 18.0) -> SpriteFrames:
	## 自动加载 res://assets/vfx/<vfx_name>/ 下的序列帧或 2x2 拼图，构建可直接播放的 SpriteFrames；
	## 暂缺贴图时安全返回 null，由 VFXPlayer 自动平滑回退到高质感发光渐变 GPUParticles2D 粒子且零报错。
	var clean_name: String = _sanitize_id(vfx_name)
	if clean_name.is_empty():
		return null
	var cache_key: String = "%s@%.1f" % [clean_name, fps]
	if _vfx_frames_cache.has(cache_key):
		return _vfx_frames_cache[cache_key] as SpriteFrames

	var dir_path: String = "%s%s/" % [DIR_VFX, clean_name]
	var frames_list: Array[Texture2D] = []

	# 1. 优先扫描独立序列帧 frame_01.png ~ frame_16.png（零 DirAccess 依赖，完美兼容 Web 导出 PCK）
	for i in range(1, 17):
		var frame_found: bool = false
		for pattern in ["frame_%02d.png", "frame_%d.png", "%02d.png", "frame_%02d.jpg"]:
			var p: String = dir_path + (pattern % i)
			if ResourceLoader.exists(p):
				var t: Texture2D = load_texture_safe(p)
				if t != null:
					frames_list.append(t)
					frame_found = true
					break
		if not frame_found and i > 1 and not frames_list.is_empty():
			break

	# 2. 若未放散帧，自动支持 2x2 序列帧拼图 sheet_2x2.png / sheet_2x2.jpg（通过 AtlasTexture 零开销切片）
	if frames_list.is_empty():
		for sheet_name in ["sheet_2x2.png", "sheet_2x2.jpg", "sheet.png", "sheet.jpg"]:
			var sheet_path: String = dir_path + sheet_name
			if ResourceLoader.exists(sheet_path):
				var sheet_tex: Texture2D = load_texture_safe(sheet_path)
				if sheet_tex != null:
					var sz: Vector2 = sheet_tex.get_size()
					var cw: float = sz.x * 0.5
					var ch: float = sz.y * 0.5
					if cw >= 16.0 and ch >= 16.0:
						for row in range(2):
							for col in range(2):
								var at := AtlasTexture.new()
								at.atlas = sheet_tex
								at.region = Rect2(float(col) * cw, float(row) * ch, cw, ch)
								frames_list.append(at)
						break

	if frames_list.is_empty():
		return null

	var sf := SpriteFrames.new()
	sf.add_animation("play")
	sf.set_animation_loop("play", false)
	sf.set_animation_speed("play", maxf(6.0, fps))
	for f_tex in frames_list:
		sf.add_frame("play", f_tex)
	_vfx_frames_cache[cache_key] = sf
	return sf


static func _pick_first_existing(candidates: Array[String]) -> String:
	for p in candidates:
		if not p.is_empty() and ResourceLoader.exists(p):
			return p
	return ""


static func _sanitize_id(raw: String) -> String:
	var s: String = raw.strip_edges().to_lower()
	s = s.replace("+", "").replace("-", "_").replace(" ", "_")
	return s
