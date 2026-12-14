class_name CardDefinition
extends RefCounted

## 卡牌只读静态配置（纯数据独立插件单元：零代码逻辑绑定、卡牌之间 100% 独立，支持云端/AI 动态热加载）。
var id: String = ""
var pack_id: String = ""
var card_pool: String = "" # ironclad | silent | defect | regent | necrobinder | neutral | token
var schema_version: String = "3.0"
var author: String = "core"
var name: String = ""
var type: String = "attack" # attack | skill | power | status
var rarity: String = "common" # starter | basic | common | uncommon | rare | ancient | token | status
var cost: int = 1
var is_x_cost: bool = false
var star_cost: int = 0
var is_x_star_cost: bool = false
var is_osty_attack: bool = false
var blood_stained: bool = false
var requires_arrow: bool = false
var charge_max: int = 0
var suit: String = "" # "" | "spade" | "heart" | "club" | "diamond"（蛇教赌徒扑克四花色）
var target: String = "enemy" # enemy | all_enemies | random_enemy | self
var exhaust_self: bool = false
var ethereal: bool = false
var innate: bool = false
var retain: bool = false
var sly: bool = false
var unplayable: bool = false
var end_turn_damage: int = 0
var multiplayer_only: bool = false
var art_path: String = ""
var art_svg_inline: String = "" # 预留：支持云端 / AI 随单卡 JSON 直接下发内联矢量插画
var vfx_preset: String = ""
var mechanic_tags: Array[String] = []
var keywords: Array[String] = []
var description_template: String = ""
var cost_modifiers: Array[Dictionary] = []
var play_conditions: Array[Dictionary] = []
var effects: Array[Dictionary] = []
var passive_rules: Array[Dictionary] = []
var upgrade: Dictionary = {}


static func from_dict(raw: Dictionary) -> CardDefinition:
	var def := CardDefinition.new()
	def.id = str(raw.get("id", ""))
	def.pack_id = str(raw.get("pack_id", ""))
	def.card_pool = str(raw.get("card_pool", ""))
	def.schema_version = str(raw.get("schema_version", "3.0"))
	def.author = str(raw.get("author", "core"))
	def.name = str(raw.get("name", ""))
	def.type = str(raw.get("type", "attack"))
	def.rarity = str(raw.get("rarity", "common"))
	def.cost = int(raw.get("cost", 1))
	def.is_x_cost = bool(raw.get("is_x_cost", false))
	def.star_cost = int(raw.get("star_cost", 0))
	def.is_x_star_cost = bool(raw.get("is_x_star_cost", false))
	def.is_osty_attack = bool(raw.get("is_osty_attack", false))
	def.blood_stained = bool(raw.get("blood_stained", false))
	def.requires_arrow = bool(raw.get("requires_arrow", false))
	def.charge_max = maxi(0, int(raw.get("charge_max", 0)))
	def.suit = str(raw.get("suit", ""))
	def.target = str(raw.get("target", "enemy"))
	def.exhaust_self = bool(raw.get("exhaust_self", false))
	def.ethereal = bool(raw.get("ethereal", false))
	def.innate = bool(raw.get("innate", false))
	def.retain = bool(raw.get("retain", false))
	def.sly = bool(raw.get("sly", false))
	def.unplayable = bool(raw.get("unplayable", false))
	def.end_turn_damage = int(raw.get("end_turn_damage", 0))
	def.multiplayer_only = bool(raw.get("multiplayer_only", false))
	def.art_path = str(raw.get("art_path", ""))
	def.art_svg_inline = str(raw.get("art_svg_inline", ""))
	def.vfx_preset = str(raw.get("vfx_preset", ""))
	def.description_template = str(raw.get("description_template", ""))

	_append_strings(raw.get("mechanic_tags", []), def.mechanic_tags)
	_append_strings(raw.get("keywords", []), def.keywords)
	_append_dicts(raw.get("cost_modifiers", []), def.cost_modifiers)
	_append_dicts(raw.get("play_conditions", []), def.play_conditions)
	_append_dicts(raw.get("effects", []), def.effects)
	_append_dicts(raw.get("passive_rules", []), def.passive_rules)
	var raw_upg: Variant = raw.get("upgrade", null)
	if raw_upg is Dictionary:
		def.upgrade = (raw_upg as Dictionary).duplicate(true)
	return def


static func _append_strings(src: Variant, dst: Array[String]) -> void:
	if src is Array:
		for item in src:
			dst.append(str(item))


static func _append_dicts(src: Variant, dst: Array[Dictionary]) -> void:
	if src is Array:
		for item in src:
			if item is Dictionary:
				dst.append(item.duplicate(true))


func has_upgrade() -> bool:
	return not upgrade.is_empty()


func get_cost(upgraded: bool = false) -> int:
	if upgraded and upgrade.has("cost"):
		return int(upgrade["cost"])
	return cost


func get_star_cost(upgraded: bool = false) -> int:
	if upgraded and upgrade.has("star_cost"):
		return int(upgrade["star_cost"])
	return star_cost


func is_exhaust_self(upgraded: bool = false) -> bool:
	if upgraded and upgrade.has("exhaust_self"):
		return bool(upgrade["exhaust_self"])
	return exhaust_self


func is_innate(upgraded: bool = false) -> bool:
	if upgraded and upgrade.has("innate"):
		return bool(upgrade["innate"])
	return innate


func is_ethereal(upgraded: bool = false) -> bool:
	if upgraded and upgrade.has("ethereal"):
		return bool(upgrade["ethereal"])
	return ethereal


func is_retain(upgraded: bool = false) -> bool:
	if upgraded and upgrade.has("retain"):
		return bool(upgrade["retain"])
	return retain


func is_sly(upgraded: bool = false) -> bool:
	if upgraded and upgrade.has("sly"):
		return bool(upgrade["sly"])
	return sly


func is_blood_stained(upgraded: bool = false) -> bool:
	if upgraded and upgrade.has("blood_stained"):
		return bool(upgrade["blood_stained"])
	return blood_stained


func requires_arrow_to_play(upgraded: bool = false) -> bool:
	if upgraded and upgrade.has("requires_arrow"):
		return bool(upgrade["requires_arrow"])
	return requires_arrow


func get_charge_max(upgraded: bool = false) -> int:
	if upgraded and upgrade.has("charge_max"):
		return maxi(0, int(upgrade["charge_max"]))
	return charge_max


func get_suit(upgraded: bool = false) -> String:
	if upgraded and upgrade.has("suit"):
		return str(upgrade["suit"])
	return suit


func is_arrow_shot_card(upgraded: bool = false) -> bool:
	if requires_arrow_to_play(upgraded):
		return true
	for eff in get_effects(upgraded):
		if str(eff.get("type", "")) == "shoot_arrow":
			return true
	return false


func uses_melody() -> bool:
	if has_tag("melody"):
		return true
	for eff in effects:
		var et: String = str(eff.get("type", ""))
		if et == "melody_strike":
			return true
		if et == "apply_status" and str(eff.get("status", "")) in ["melody_wah", "melody_cho", "melody_ki"]:
			return true
	return false


func uses_runes() -> bool:
	if has_tag("rune") or has_tag("element"):
		return true
	for eff in effects:
		if str(eff.get("type", "")) in ["craft_rune", "break_rune", "gain_elements"]:
			return true
	return false


func uses_swordbox() -> bool:
	if card_pool == "mode2_swordbox" or has_tag("swordbox") or has_tag("shatter"):
		return true
	for eff in effects:
		if str(eff.get("type", "")) in ["unsheathe_sword", "sheathe_sword", "shatter_sword", "forge_sword"]:
			return true
	return false


func uses_stars() -> bool:
	if star_cost > 0 or is_x_star_cost or has_tag("stars"):
		return true
	for eff in effects:
		var et: String = str(eff.get("type", ""))
		if et == "gain_stars":
			return true
		if et == "apply_status" and str(eff.get("status", "")) in ["next_turn_stars", "genesis", "the_sealed_throne", "black_hole", "child_of_stars"]:
			return true
		if et == "register_rule":
			var acts: Variant = eff.get("actions", [])
			if acts is Array:
				for sa in acts:
					if sa is Dictionary and str((sa as Dictionary).get("type", "")) == "gain_stars":
						return true
	return false


func uses_orbs() -> bool:
	if has_tag("orb") or has_tag("focus") or has_tag("turret"):
		return true
	for eff in effects:
		var et: String = str(eff.get("type", ""))
		if et in ["channel_orb", "evoke_orb", "evoke_all_orbs", "add_orb_slots", "trigger_orb_passives"]:
			return true
	return false


func uses_summon() -> bool:
	if is_osty_attack or has_tag("summon"):
		return true
	for eff in effects:
		var et: String = str(eff.get("type", ""))
		if et in ["summon_osty", "osty_damage", "heal_osty", "kill_osty"]:
			return true
	return false


func get_card_pool() -> String:
	if not card_pool.is_empty():
		return card_pool
	if pack_id.contains("coop") or multiplayer_only:
		return "coop"
	if pack_id.contains("silent"):
		return "silent"
	if pack_id.contains("defect"):
		return "defect"
	if pack_id.contains("regent"):
		return "regent"
	if pack_id.contains("necrobinder"):
		return "necrobinder"
	for extra_p in ["fool", "cultist", "engineer", "runesmith", "gambler", "prophet", "geowalker"]:
		if pack_id.contains(extra_p):
			return extra_p
	if pack_id.contains("ironclad"):
		return "ironclad"
	if rarity == "token" or rarity == "status":
		return "token"
	return "ironclad"


func is_ally_targeted() -> bool:
	return target == "ally"


func get_description_template(upgraded: bool = false) -> String:
	if upgraded and upgrade.has("description_template"):
		return str(upgrade["description_template"])
	return description_template


func get_effects(upgraded: bool = false) -> Array[Dictionary]:
	if upgraded and upgrade.has("effects") and upgrade["effects"] is Array:
		var out: Array[Dictionary] = []
		_append_dicts(upgrade["effects"], out)
		return out
	return effects


func get_passive_rules(upgraded: bool = false) -> Array[Dictionary]:
	if upgraded and upgrade.has("passive_rules") and upgrade["passive_rules"] is Array:
		var out: Array[Dictionary] = []
		_append_dicts(upgrade["passive_rules"], out)
		return out
	return passive_rules


func get_first_damage_spec(upgraded: bool = false) -> Variant:
	for eff in get_effects(upgraded):
		var et: String = str(eff.get("type", ""))
		if et in ["damage", "osty_damage", "shoot_arrow", "melody_strike", "damage_vigor_mult"]:
			return eff.get("amount", 0)
		if et in ["conditional", "consume_card_charge", "consume_material", "spend_combat_gold", "shatter_sword"]:
			for sub in eff.get("then_actions", []):
				if sub is Dictionary and str(sub.get("type", "")) in ["damage", "osty_damage", "shoot_arrow", "melody_strike", "damage_vigor_mult"]:
					return sub.get("amount", 0)
	return 0


func get_vigor_multiplier(upgraded: bool = false) -> int:
	for eff in get_effects(upgraded):
		if str(eff.get("type", "")) == "damage_vigor_mult":
			return maxi(1, int(eff.get("vigor_mult", 2)))
	return 1


func get_base_damage(upgraded: bool = false) -> int:
	var spec: Variant = get_first_damage_spec(upgraded)
	if spec is Dictionary:
		return int(spec.get("base", spec.get("value", 0)))
	return int(spec)


func get_first_block_spec(upgraded: bool = false) -> Variant:
	for eff in get_effects(upgraded):
		if str(eff.get("type", "")) == "block":
			return eff.get("amount", 0)
	return 0


func get_base_block(upgraded: bool = false) -> int:
	var spec: Variant = get_first_block_spec(upgraded)
	if spec is Dictionary:
		return int(spec.get("base", spec.get("value", 0)))
	return int(spec)


func has_tag(tag_id: String) -> bool:
	return mechanic_tags.has(tag_id)


func needs_enemy_target() -> bool:
	return target == "enemy"
