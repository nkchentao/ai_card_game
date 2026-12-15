class_name PotionDatabase
extends RefCounted

## Phase 21.0：《杀戮尖塔 2》完整药水库、动态保底掉落与战斗内外统一执行引擎
## 严格对标 STS2 规则：
## 1. 默认 3 药水槽位（受药水带/炼金箱等遗物最多扩至 5 槽）；
## 2. 动态保底掉落：每幕初始 40% 掉落率，掉了 -10%，没掉 +10%，精英战 +15%；受白兽雕像(100%)与添水(0%)联动；
## 3. 商店 3 瓶独立药水货架（普通 50 金 / 罕见 75 金 / 稀有 100 金）；
## 4. 支持【瓶装精灵】被动免死与【神圣树皮】药水数值翻倍。

const DEFAULT_PATH: String = "res://data/potions_sts2.json"
const DEFAULT_POTION_SLOTS: int = 3
const MAX_POTION_SLOTS: int = 5
const BASE_DROP_CHANCE: int = 40
const ELITE_DROP_BONUS: int = 15

var _potions_by_id: Dictionary = {}
var _ordered_potions: Array[Dictionary] = []
var _by_rarity: Dictionary = {"common": [], "uncommon": [], "rare": []}


func load_default_data() -> bool:
	return load_from_json(DEFAULT_PATH)


func load_from_json(path: String) -> bool:
	_potions_by_id.clear()
	_ordered_potions.clear()
	_by_rarity = {"common": [], "uncommon": [], "rare": []}
	if not FileAccess.file_exists(path):
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var text: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return false
	var arr: Variant = (parsed as Dictionary).get("potions", [])
	if not (arr is Array):
		return false
	for item in arr:
		if not (item is Dictionary):
			continue
		var d: Dictionary = (item as Dictionary).duplicate(true)
		var pid: String = str(d.get("id", ""))
		if pid.is_empty():
			continue
		var rar: String = str(d.get("rarity", "common")).to_lower()
		d["rarity"] = rar
		_potions_by_id[pid] = d
		_ordered_potions.append(d)
		if not _by_rarity.has(rar):
			_by_rarity[rar] = []
		(_by_rarity[rar] as Array).append(d)
	return not _ordered_potions.is_empty()


func get_potion(potion_id: String) -> Dictionary:
	if _potions_by_id.has(potion_id):
		return (_potions_by_id[potion_id] as Dictionary).duplicate(true)
	return {}


func get_all_potions() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p in _ordered_potions:
		out.append(p.duplicate(true))
	return out


func get_potion_count() -> int:
	return _ordered_potions.size()


static func get_rarity_label(rarity: String) -> String:
	match rarity.to_lower():
		"rare":
			return "稀有药水"
		"uncommon":
			return "罕见药水"
		_:
			return "普通药水"


static func calc_max_potion_slots(owned_relics: Array) -> int:
	var slots: int = DEFAULT_POTION_SLOTS
	for rr in owned_relics:
		if not (rr is Dictionary):
			continue
		var rid: String = str((rr as Dictionary).get("id", ""))
		if rid == "potion_belt":
			slots += 2
		elif rid in ["alchemical_coffer", "phial_holster"]:
			slots += 1
		var eff: Variant = (rr as Dictionary).get("effects", {})
		if eff is Dictionary:
			slots += int((eff as Dictionary).get("extra_potion_slots", 0))
	return clampi(slots, DEFAULT_POTION_SLOTS, MAX_POTION_SLOTS)


static func has_sozu(owned_relics: Array) -> bool:
	for rr in owned_relics:
		if rr is Dictionary and str((rr as Dictionary).get("id", "")) == "sozu":
			return true
	return false


static func has_white_beast_statue(owned_relics: Array) -> bool:
	for rr in owned_relics:
		if rr is Dictionary and str((rr as Dictionary).get("id", "")) == "white_beast_statue":
			return true
	return false


static func get_potion_potency_mult(owned_relics: Array) -> int:
	for rr in owned_relics:
		if rr is Dictionary and str((rr as Dictionary).get("id", "")) == "sacred_bark":
			return 2
	return 1


func roll_random_potion(rng: SeededRNG, allowed_pools: Array[String] = [], forced_rarity: String = "") -> Dictionary:
	if _ordered_potions.is_empty():
		return {}
	var rarity: String = forced_rarity
	if rarity.is_empty():
		var roll_v: int = rng.randi_range(1, 100)
		if roll_v <= 65:
			rarity = "common"
		elif roll_v <= 90:
			rarity = "uncommon"
		else:
			rarity = "rare"

	var cands: Array[Dictionary] = []
	var src: Array = _by_rarity.get(rarity, _ordered_potions)
	for p in src:
		if not (p is Dictionary):
			continue
		var pool_s: String = str((p as Dictionary).get("pool", "shared"))
		if pool_s == "shared" or allowed_pools.is_empty() or allowed_pools.has(pool_s):
			cands.append(p as Dictionary)
	if cands.is_empty():
		for p2 in _ordered_potions:
			var pool_s2: String = str(p2.get("pool", "shared"))
			if pool_s2 == "shared" or allowed_pools.is_empty() or allowed_pools.has(pool_s2):
				cands.append(p2)
	if cands.is_empty():
		return _ordered_potions[rng.randi_range(0, _ordered_potions.size() - 1)].duplicate(true)
	return cands[rng.randi_range(0, cands.size() - 1)].duplicate(true)


func roll_combat_potion_drop(
		rng: SeededRNG,
		current_chance: int,
		encounter_tier: String,
		owned_relics: Array,
		allowed_pools: Array[String] = []
	) -> Dictionary:
	## 1:1 复刻 STS2 药水动态保底掉落：
	## 返回 {"dropped": bool, "potion": Dictionary, "next_chance": int}
	if has_sozu(owned_relics):
		return {"dropped": false, "potion": {}, "next_chance": current_chance}
	var eff_chance: int = 100 if has_white_beast_statue(owned_relics) else (current_chance + (ELITE_DROP_BONUS if encounter_tier == "elite" else (20 if encounter_tier == "boss" else 0)))
	eff_chance = clampi(eff_chance, 0, 100)
	var roll_v: int = rng.randi_range(1, 100)
	if roll_v <= eff_chance:
		var pot: Dictionary = roll_random_potion(rng, allowed_pools)
		return {
			"dropped": true,
			"potion": pot,
			"next_chance": maxi(0, current_chance - 10)
		}
	return {
		"dropped": false,
		"potion": {},
		"next_chance": mini(100, current_chance + 10)
	}


func roll_shop_potions(rng: SeededRNG, count: int = 3, allowed_pools: Array[String] = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var used_ids: Dictionary = {}
	var guard: int = 0
	while out.size() < count and guard < 40:
		guard += 1
		var p: Dictionary = roll_random_potion(rng, allowed_pools)
		if p.is_empty():
			break
		var pid: String = str(p.get("id", ""))
		if used_ids.has(pid) and _ordered_potions.size() > count:
			continue
		used_ids[pid] = true
		var base_price: int = int(p.get("price", 50))
		out.append({
			"potion": p,
			"base_price": base_price,
			"price": base_price,
			"sold": false
		})
	return out


static func use_potion_out_of_combat(potion: Dictionary, run_state: Dictionary, potion_db: PotionDatabase = null, rng: SeededRNG = null, allowed_pools: Array[String] = []) -> Dictionary:
	## 战外可用药水（鲜血药水 / 果汁 / 混沌特酿），直接结算到 run_state 并返回结果描述
	if potion.is_empty() or not bool(potion.get("usable_out_of_combat", false)):
		return {"ok": false, "msg": "该药水仅限战斗中使用"}
	var relics: Array = run_state.get("bonuses", {}).get("relics", []) if run_state.get("bonuses", {}) is Dictionary else []
	var mult: int = get_potion_potency_mult(relics)
	var hp: int = int(run_state.get("hp", 80))
	var max_hp: int = maxi(1, int(run_state.get("max_hp", 80)))
	var msgs: Array[String] = []
	for ef in potion.get("effects", []):
		if not (ef is Dictionary):
			continue
		var et: String = str((ef as Dictionary).get("type", ""))
		var amt: int = int((ef as Dictionary).get("amount", 0)) * mult
		match et:
			"heal_pct":
				var h_amt: int = maxi(1, int(round(float(max_hp) * float(amt) / 100.0)))
				hp = mini(max_hp, hp + h_amt)
				msgs.append("回复 +%d 生命" % h_amt)
			"gain_max_hp":
				max_hp += amt
				hp = mini(max_hp, hp + amt)
				msgs.append("最大生命 +%d" % amt)
			"fill_empty_potions":
				if potion_db != null and rng != null:
					var pots: Array = run_state.get("potions", [])
					var max_slots: int = calc_max_potion_slots(relics)
					var added: int = 0
					while pots.size() < max_slots:
						var np: Dictionary = potion_db.roll_random_potion(rng, allowed_pools)
						if np.is_empty():
							break
						pots.append(np)
						added += 1
					run_state["potions"] = pots
					msgs.append("装填 %d 瓶随机药水" % added)
	run_state["hp"] = hp
	run_state["max_hp"] = max_hp
	return {"ok": true, "msg": "饮用【%s】：%s" % [str(potion.get("name", "药水")), "，".join(msgs)]}
