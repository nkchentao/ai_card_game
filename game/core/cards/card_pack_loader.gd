class_name CardPackLoader
extends RefCounted

## 声明式卡牌包加载器：
## - 读取 packs_registry.json 挂载所有内置/扩展卡牌包（支持单文件卡包与逐卡独立 JSON 目录）；
## - 提供云端 / AI 实时 JSON 字符串解析入口，屏蔽底层文件与网络来源差异。
const DEFAULT_REGISTRY_PATH: String = "res://data/packs/packs_registry.json"


static func load_registered_packs(registry_path: String = DEFAULT_REGISTRY_PATH) -> Array[CardPack]:
	var packs: Array[CardPack] = []
	if not FileAccess.file_exists(registry_path):
		return packs
	var file: FileAccess = FileAccess.open(registry_path, FileAccess.READ)
	if file == null:
		return packs
	var text: String = file.get_as_text()
	file.close()

	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return packs
	var data: Dictionary = json.data
	var raw_packs: Variant = data.get("packs", [])
	if not (raw_packs is Array):
		return packs

	for entry in raw_packs:
		if not (entry is Dictionary):
			continue
		var d: Dictionary = entry
		if not bool(d.get("enabled", true)):
			continue
		var pack_id: String = str(d.get("pack_id", ""))
		var p_source: String = str(d.get("source", "builtin"))
		var pack: CardPack = null

		var cards_file: String = str(d.get("cards_file", ""))
		if not cards_file.is_empty():
			pack = CardPack.from_json_file(cards_file, pack_id, p_source)
		else:
			var cards_dir: String = str(d.get("cards_dir", ""))
			if not cards_dir.is_empty():
				pack = load_pack_from_card_directory(cards_dir, d)

		if pack != null:
			if not pack_id.is_empty():
				pack.pack_id = pack_id
			if d.has("name"):
				pack.name = str(d["name"])
			if d.has("version"):
				pack.version = str(d["version"])
			if d.has("author"):
				pack.author = str(d["author"])
			if d.has("description"):
				pack.description = str(d["description"])
			for cdef in pack.cards:
				cdef.pack_id = pack.pack_id
			packs.append(pack)
	return packs


static func load_pack_from_card_directory(dir_path: String, meta: Dictionary = {}) -> CardPack:
	## 支持「一卡一独立 JSON 文件」插件目录（每张卡完全独立、互不干扰、可直接增删文件热插拔）
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return null
	var pack := CardPack.new()
	pack.pack_id = str(meta.get("pack_id", dir_path.get_file()))
	pack.name = str(meta.get("name", pack.pack_id))
	pack.version = str(meta.get("version", "1.0.0"))
	pack.author = str(meta.get("author", "plugin"))
	pack.source = str(meta.get("source", "local_dir"))
	pack.enabled = bool(meta.get("enabled", true))

	var file_names: Array[String] = []
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while not fname.is_empty():
		if not dir.current_is_dir() and fname.ends_with(".json") and fname != "manifest.json":
			file_names.append(fname)
		fname = dir.get_next()
	dir.list_dir_end()
	file_names.sort()

	for f in file_names:
		var full_path: String = dir_path.path_join(f)
		var file: FileAccess = FileAccess.open(full_path, FileAccess.READ)
		if file == null:
			continue
		var txt: String = file.get_as_text()
		file.close()
		var j := JSON.new()
		if j.parse(txt) == OK and j.data is Dictionary:
			var def: CardDefinition = CardDefinition.from_dict(j.data as Dictionary)
			if not def.id.is_empty():
				def.pack_id = pack.pack_id
				pack.cards.append(def)
	return pack
