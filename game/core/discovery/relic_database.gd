class_name RelicDatabase
extends RefCounted

## 统一宝物（遗物）权威仓库：
## - 兼容加载 12 位经典涌现英雄初始宝物（starter_relics.json）与 10 位标准模式二英雄初始宝物（starter_relics_mode2.json）；
## - 同时完整加载《杀戮尖塔 2》全部 298 件官方宝物池（sts2_relics.json），提供精英掉落、首领三选一宝箱、地图宝箱与商店货架抽取接口。

const DEFAULT_PATH: String = "res://data/starter_relics.json"
const MODE2_PATH: String = "res://data/starter_relics_mode2.json"
const CLASSIC_PATH: String = "res://data/classic_roles.json"
const STS2_RELICS_PATH: String = "res://data/sts2_relics.json"

var _relics_by_id: Dictionary = {}       # 初始宝物 relic_id -> Dictionary
var _relics_by_role_id: Dictionary = {}  # role_id -> Dictionary
var _ordered_relics: Array[Dictionary] = []

var _sts2_by_id: Dictionary = {}         # 全量 298 件 STS2 宝物 id -> Dictionary
var _sts2_ordered: Array[Dictionary] = []
var _sts2_by_rarity: Dictionary = {}     # rarity -> Array[Dictionary]


func load_default_data() -> bool:
	return load_from_json(DEFAULT_PATH)


func load_from_json(path: String) -> bool:
	_relics_by_id.clear()
	_relics_by_role_id.clear()
	_ordered_relics.clear()
	if not FileAccess.file_exists(path):
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var raw_txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw_txt)
	if not (parsed is Dictionary):
		return false
	var list: Variant = (parsed as Dictionary).get("relics", [])
	if not (list is Array):
		return false
	for item in list:
		if not (item is Dictionary):
			continue
		var d: Dictionary = (item as Dictionary).duplicate(true)
		var rid: String = str(d.get("id", ""))
		var role_id: String = str(d.get("role_id", ""))
		if rid.is_empty():
			continue
		if not d.has("rarity"):
			d["rarity"] = "starter"
		_relics_by_id[rid] = d
		if not role_id.is_empty():
			_relics_by_role_id[role_id] = d
		_ordered_relics.append(d)
	# 顺带加载全量《杀戮尖塔 2》宝物库（若存在）
	load_sts2_pool(STS2_RELICS_PATH)
	return not _ordered_relics.is_empty()


func load_sts2_pool(path: String = STS2_RELICS_PATH) -> bool:
	_sts2_by_id.clear()
	_sts2_ordered.clear()
	_sts2_by_rarity.clear()
	if not FileAccess.file_exists(path):
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var raw_txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw_txt)
	if not (parsed is Dictionary):
		return false
	var list: Variant = (parsed as Dictionary).get("relics", [])
	if not (list is Array):
		return false
	for item in list:
		if not (item is Dictionary):
			continue
		var d: Dictionary = (item as Dictionary).duplicate(true)
		var rid: String = str(d.get("id", ""))
		if rid.is_empty():
			continue
		var rar: String = str(d.get("rarity", "common")).to_lower()
		d["rarity"] = rar
		_sts2_by_id[rid] = d
		_sts2_ordered.append(d)
		if not _sts2_by_rarity.has(rar):
			_sts2_by_rarity[rar] = []
		(_sts2_by_rarity[rar] as Array).append(d)
	return not _sts2_ordered.is_empty()


func get_relic(relic_id: String) -> Dictionary:
	if _relics_by_id.has(relic_id):
		return (_relics_by_id[relic_id] as Dictionary).duplicate(true)
	if _sts2_by_id.has(relic_id):
		return (_sts2_by_id[relic_id] as Dictionary).duplicate(true)
	return {}


func get_sts2_relic(relic_id: String) -> Dictionary:
	if _sts2_by_id.has(relic_id):
		return (_sts2_by_id[relic_id] as Dictionary).duplicate(true)
	return {}


func get_relic_for_role(role_id: String) -> Dictionary:
	if _relics_by_role_id.has(role_id):
		return (_relics_by_role_id[role_id] as Dictionary).duplicate(true)
	return {}


func get_all_relics() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in _ordered_relics:
		out.append(r.duplicate(true))
	return out


func get_all_sts2_relics() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in _sts2_ordered:
		out.append(r.duplicate(true))
	return out


func get_sts2_relic_count() -> int:
	return _sts2_ordered.size()


func get_sts2_rarity_counts() -> Dictionary:
	var out: Dictionary = {}
	for k in _sts2_by_rarity.keys():
		out[str(k)] = (_sts2_by_rarity[k] as Array).size()
	return out


static func get_rarity_label(rarity: String) -> String:
	match rarity.to_lower():
		"starter":
			return "初始宝物"
		"common":
			return "普通宝物"
		"uncommon":
			return "罕见宝物"
		"rare":
			return "稀有宝物"
		"shop":
			return "商店宝物"
		"ancient":
			return "先古首领宝物"
		"event":
			return "奇遇宝物"
		_:
			return "特殊宝物"


static func get_rarity_color(rarity: String) -> Color:
	match rarity.to_lower():
		"starter":
			return Color("#f59e0b")
		"common":
			return Color("#cbd5e1")
		"uncommon":
			return Color("#38bdf8")
		"rare":
			return Color("#facc15")
		"shop":
			return Color("#2dd4bf")
		"ancient":
			return Color("#e879f9")
		"event":
			return Color("#fb7185")
		_:
			return Color("#94a3b8")


func _infer_deck_affinities(deck_ids: Array[String], card_db: CardDatabase) -> Dictionary:
	## 识别当前卡组是否使用充能球/星星/奥斯提/中毒，避免强塞毫无配合的专属职业遗物
	var aff: Dictionary = {"defect": false, "regent": false, "necrobinder": false, "silent": false, "ironclad": true}
	if card_db == null or deck_ids.is_empty():
		aff["defect"] = true
		aff["regent"] = true
		aff["necrobinder"] = true
		aff["silent"] = true
		return aff
	for raw in deck_ids:
		var cid: String = raw.trim_suffix("+")
		var cdef: CardDefinition = card_db.get_card(cid)
		if cdef == null:
			continue
		var pool_s: String = cdef.get_card_pool()
		if pool_s == "defect" or cdef.mechanic_tags.has("orb") or cdef.mechanic_tags.has("focus"):
			aff["defect"] = true
		if pool_s == "regent" or cdef.mechanic_tags.has("star") or cdef.mechanic_tags.has("forge"):
			aff["regent"] = true
		if pool_s == "necrobinder" or cdef.mechanic_tags.has("summon") or cdef.mechanic_tags.has("doom"):
			aff["necrobinder"] = true
		if pool_s == "silent" or cdef.mechanic_tags.has("poison") or cdef.mechanic_tags.has("shiv") or cdef.mechanic_tags.has("discard"):
			aff["silent"] = true
	return aff


func _filter_candidates(rarities: Array[String], owned_ids: Array[String], deck_ids: Array[String], card_db: CardDatabase) -> Array[Dictionary]:
	var owned_map: Dictionary = {}
	for oid in owned_ids:
		owned_map[oid] = true
	var aff: Dictionary = _infer_deck_affinities(deck_ids, card_db)
	var out: Array[Dictionary] = []
	for rar in rarities:
		var arr: Variant = _sts2_by_rarity.get(rar, [])
		if not (arr is Array):
			continue
		for item in (arr as Array):
			if not (item is Dictionary):
				continue
			var d: Dictionary = item
			var rid: String = str(d.get("id", ""))
			if rid.is_empty() or owned_map.has(rid):
				continue
			var effs: Dictionary = d.get("effects", {})
			if bool(effs.get("flavor_only", false)):
				continue
			var pool_s: String = str(d.get("pool", "shared")).to_lower()
			if pool_s != "shared" and not bool(aff.get(pool_s, false)):
				continue
			out.append(d)
	return out


func _pick_from_rarity_weights(rng: SeededRNG, weights: Array[Dictionary], owned_ids: Array[String], deck_ids: Array[String], card_db: CardDatabase) -> Dictionary:
	## weights: [{"rarity": "common", "w": 50}, ...]
	if _sts2_ordered.is_empty():
		return {}
	var valid_buckets: Array[Dictionary] = []
	var total_w: int = 0
	for item in weights:
		var rar: String = str(item.get("rarity", "common"))
		var w: int = int(item.get("w", 10))
		var cands: Array[Dictionary] = _filter_candidates([rar], owned_ids, deck_ids, card_db)
		if not cands.is_empty() and w > 0:
			valid_buckets.append({"cands": cands, "w": w})
			total_w += w
	if valid_buckets.is_empty():
		# 回退全池非初始/非彩蛋未拥有宝物
		var fb: Array[Dictionary] = _filter_candidates(["common", "uncommon", "rare", "shop", "ancient", "event"], owned_ids, [], null)
		if not fb.is_empty():
			var idx_f: int = rng.randi_range(0, fb.size() - 1) if rng != null else 0
			return fb[idx_f].duplicate(true)
		# 全拥有兜底返回头环（Circlet）
		var circ: Dictionary = get_sts2_relic("circlet")
		if not circ.is_empty():
			return circ
		return {}
	var roll: int = rng.randi_range(1, total_w) if rng != null else 1
	var acc: int = 0
	for b in valid_buckets:
		acc += int(b["w"])
		if roll <= acc:
			var arr: Array[Dictionary] = b["cands"]
			var pi: int = rng.randi_range(0, arr.size() - 1) if rng != null else 0
			return arr[pi].duplicate(true)
	var last_arr: Array[Dictionary] = valid_buckets[valid_buckets.size() - 1]["cands"]
	return last_arr[0].duplicate(true)


func roll_elite_relic(rng: SeededRNG, owned_ids: Array[String], deck_ids: Array[String] = [], card_db: CardDatabase = null) -> Dictionary:
	## 精英战掉落 1 件 STS2 宝物（复刻 STS2 经典分布：50% 普通 / 33% 罕见 / 17% 稀有）
	return _pick_from_rarity_weights(rng, [
		{"rarity": "common", "w": 50},
		{"rarity": "uncommon", "w": 33},
		{"rarity": "rare", "w": 17}
	], owned_ids, deck_ids, card_db)


func roll_boss_combat_relic(rng: SeededRNG, owned_ids: Array[String], deck_ids: Array[String] = [], card_db: CardDatabase = null) -> Dictionary:
	## Boss 战利品额外掉落 1 件高稀有度 STS2 宝物（70% 稀有 / 30% 罕见）
	return _pick_from_rarity_weights(rng, [
		{"rarity": "rare", "w": 70},
		{"rarity": "uncommon", "w": 30}
	], owned_ids, deck_ids, card_db)


func roll_boss_relic_choices(rng: SeededRNG, owned_ids: Array[String], count: int = 3, deck_ids: Array[String] = [], card_db: CardDatabase = null) -> Array[Dictionary]:
	## Boss 战后过幕【首领宝箱 3 选 1】：以 STS2 先古宝物（Ancient）为核心，混搭顶级稀有（Rare）宝物！
	var out: Array[Dictionary] = []
	var temp_owned: Array[String] = owned_ids.duplicate()
	for i in range(maxi(1, count)):
		var weights: Array[Dictionary] = []
		if i < 2:
			weights = [
				{"rarity": "ancient", "w": 75},
				{"rarity": "rare", "w": 25}
			]
		else:
			weights = [
				{"rarity": "ancient", "w": 55},
				{"rarity": "rare", "w": 35},
				{"rarity": "event", "w": 10}
			]
		var picked: Dictionary = _pick_from_rarity_weights(rng, weights, temp_owned, deck_ids, card_db)
		if picked.is_empty():
			break
		temp_owned.append(str(picked.get("id", "")))
		out.append(picked)
	return out


func roll_treasure_relic(rng: SeededRNG, owned_ids: Array[String], deck_ids: Array[String] = [], card_db: CardDatabase = null) -> Dictionary:
	## 地图宝箱房间掉落 1 件 STS2 宝物（50% 普通 / 35% 罕见 / 15% 稀有）
	return _pick_from_rarity_weights(rng, [
		{"rarity": "common", "w": 50},
		{"rarity": "uncommon", "w": 35},
		{"rarity": "rare", "w": 15}
	], owned_ids, deck_ids, card_db)


func roll_shop_relics(rng: SeededRNG, owned_ids: Array[String], count: int = 3, deck_ids: Array[String] = [], card_db: CardDatabase = null) -> Array[Dictionary]:
	## 商店 3 件在售 STS2 宝物（2 件通用普通/罕见/稀有 + 1 件商店专属 Shop 宝物）
	var out: Array[Dictionary] = []
	var temp_owned: Array[String] = owned_ids.duplicate()
	for i in range(maxi(1, count)):
		var weights: Array[Dictionary] = []
		if i == count - 1:
			weights = [{"rarity": "shop", "w": 100}]
		else:
			weights = [
				{"rarity": "common", "w": 45},
				{"rarity": "uncommon", "w": 35},
				{"rarity": "rare", "w": 20}
			]
		var picked: Dictionary = _pick_from_rarity_weights(rng, weights, temp_owned, deck_ids, card_db)
		if picked.is_empty():
			break
		temp_owned.append(str(picked.get("id", "")))
		var base_price: int = int(picked.get("merchant_price", 0))
		if base_price <= 0:
			var rar: String = str(picked.get("rarity", "common"))
			base_price = 150 if rar == "common" else (225 if rar == "uncommon" else (300 if rar == "rare" else 180))
		picked["price"] = base_price
		out.append(picked)
	return out


func validate_all(expected_role_ids: Array[String] = []) -> Array[String]:
	var errs: Array[String] = []
	if _ordered_relics.is_empty():
		errs.append("starter_relics.json 未加载到任何初始宝物")
		return errs
	for r in _ordered_relics:
		var rid: String = str(r.get("id", ""))
		if str(r.get("name", "")).is_empty():
			errs.append("宝物 %s 缺少 name" % rid)
		if str(r.get("description", "")).is_empty():
			errs.append("宝物 %s 缺少 description" % rid)
		var effs: Variant = r.get("effects", {})
		if not (effs is Dictionary) or (effs as Dictionary).is_empty():
			errs.append("宝物 %s 缺少 effects 声明" % rid)
	for role_id in expected_role_ids:
		if not _relics_by_role_id.has(role_id):
			errs.append("英雄角色 %s 缺少对应的初始宝物配置" % role_id)
	return errs


func validate_sts2_pool() -> Array[String]:
	var errs: Array[String] = []
	if _sts2_ordered.size() != 298:
		errs.append("sts2_relics.json 宝物总数必须精确为 298 件（实际=%d）" % _sts2_ordered.size())
	var seen: Dictionary = {}
	for r in _sts2_ordered:
		var rid: String = str(r.get("id", ""))
		if rid.is_empty():
			errs.append("存在空 id 的 STS2 宝物")
			continue
		if seen.has(rid):
			errs.append("存在重复 STS2 宝物 id: %s" % rid)
		seen[rid] = true
		var rname: String = str(r.get("name", ""))
		var rdesc: String = str(r.get("description", ""))
		if rname.is_empty() or rdesc.is_empty():
			errs.append("STS2 宝物 %s 缺少名称或描述" % rid)
		if rdesc.contains("[blue]") or rdesc.contains("[gold]") or rdesc.contains("[energy:") or rdesc.contains("[star:"):
			errs.append("STS2 宝物 %s 描述残留未清洗标记: %s" % [rid, rdesc])
		var effs: Variant = r.get("effects", {})
		if not (effs is Dictionary) or (effs as Dictionary).is_empty():
			errs.append("STS2 宝物 %s 缺少 effects 声明" % rid)
	return errs
