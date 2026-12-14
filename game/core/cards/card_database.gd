class_name CardDatabase
extends RefCounted

## Phase 3.0 插件式卡牌包注册中心与机制标签仓库：
## - 卡牌之间 100% 独立，支持按卡牌包（CardPack）或单张卡牌字典动态热插拔（mount_pack / unload_pack / register_card_plugin）；
## - 面向云端下发与 AI 自动生成：内置严格单卡与整包沙盒校验（validate_card_definition），非法配置安全拦截不污染主卡池；
## - 完全兼容原有 load_default_data() / get_card() / get_all_cards() / validate_all() 接口。
signal packs_changed()

const VALID_CARD_TYPES: Array[String] = ["attack", "skill", "power", "status"]
const VALID_TARGETS: Array[String] = ["enemy", "all_enemies", "random_enemy", "self", "ally", "all_allies"]
const VALID_EFFECT_TYPES: Array[String] = [
	"damage",
	"block",
	"apply_status",
	"multiply_status",
	"lose_hp",
	"heal_hp",
	"gain_max_hp",
	"gain_energy",
	"draw",
	"draw_until_non_attack",
	"exhaust_hand",
	"exhaust_hand_and_draw",
	"play_top_draw",
	"add_copy_to_pile",
	"generate_random_card",
	"transform_hand_cards",
	"move_discard_to_top_draw",
	"move_discard_random_to_hand",
	"upgrade_hand",
	"modify_self_bonus_damage",
	"register_rule",
	"conditional",
	"play_random_hand_attack",
	"play_self_from_exhaust",
	"play_triggered_card",
	"repeat_triggered_card",
	"discard_hand",
	"add_named_card_to_hand",
	"trigger_poison",
	"strip_block",
	"make_hand_free_turn",
	"play_exhausted_by_name",
	"draw_and_retain",
	"draw_and_if_type",
	"modify_self_cost",
	"grant_hand_sly",
	"grant_triggered_card_sly",
	"schedule_copy_next_turn",
	"echo_on_kill",
	# Phase 7.0 故障机器人 / 储君 / 亡灵契约师通用 ECA 原子动作
	"channel_orb",
	"evoke_orb",
	"evoke_all_orbs",
	"add_orb_slots",
	"trigger_orb_passives",
	"double_energy",
	"reboot_deck",
	"return_zero_cost_from_discard",
	"scrape_draw",
	"play_random_draw_attack",
	"exhaust_all_status_and_damage",
	"transform_status_in_hand",
	"add_self_zero_copy_discard",
	"modify_self_bonus_block",
	"add_claw_bonus",
	"gain_stars",
	"forge",
	"summon_sovereign_blade",
	"return_self_to_hand",
	"put_hand_to_top_draw",
	"put_self_to_top_draw",
	"copy_hand_card",
	"play_hand_skill_times",
	"transform_draw_cards",
	"fill_hand_with_card",
	"retain_hand_turn",
	"end_turn_now",
	"schedule_next_turn_stars",
	"schedule_next_turn_summon",
	"schedule_next_turn_choose_draw",
	"summon_osty",
	"heal_osty",
	"kill_osty",
	"osty_damage",
	"trigger_doom_execute",
	"enemy_lose_hp",
	"spread_debuffs",
	"double_hang_on_target",
	"grant_hand_retain",
	"grant_hand_ethereal",
	"grant_hand_replay",
	"upgrade_random_discard",
	"exhaust_random_draw",
	"move_discard_cards_to_hand",
	"play_exhausted_ethereal",
	"transform_hand_one",
	"transform_hand_any_all",
	# Phase 8.0 《杀戮尖塔 2》局域网联机合作专属 ECA 原子动作
	"coop_apply_status_ally",
	"coop_block_ally",
	"coop_energy_ally",
	"coop_draw_ally",
	"coop_add_card_allies",
	# Phase 9.1 标准模式二 v2 专属 8 大规则玩具高维 ECA 原语
	"borrow_energy",
	"clear_debt",
	"play_leftmost_hand",
	"play_rightmost_hand",
	"exhaust_leftmost_hand",
	"exhaust_rightmost_hand",
	"copy_edge_hand",
	"discount_adjacent_hand",
	"mill_draw_pile",
	"force_shuffle",
	"both_apply_status",
	"steal_enemy_intent_block",
	"steal_enemy_strength",
	"detonate_block",
	"randomize_hand_costs",
	"discount_highest_cost_in_hand",
	"discard_highest_and_damage",
	"exhaust_and_gain_cost_energy",
	"add_card_to_pile",
	"coop_summon_allies",
	"coop_channel_orb_ally",
	"coop_heal_ally",
	# Phase 16.0 标准模式二 4 大原创角色 16 套机制原子动作
	"queue_delayed",
	"advance_delayed",
	"clear_deferred_dmg",
	"rewind_last_played",
	"buff_adjacent_hand",
	"play_both_edges",
	"convert_block_to_resonance",
	"adjust_hand_cost",
	"detonate_trick_bomb",
	"swap_junk_to_trick",
	"purge_self_debuffs",
	"plunder_enemy_strength",
	"spend_block",
	"coat_hand_oil",
	# Phase 18.0 《愚者》与六大经典角色 Mod 忠实复刻原子动作
	"shoot_arrow",
	"dislodge_arrows",
	"gain_quiver",
	"convert_sadness_to_joy",
	"melody_strike",
	"generate_tarot_card",
	"consume_ritual",
	"perform_sacrifice",
	"add_feathers",
	"produce_material",
	"consume_material",
	"consume_card_charge",
	"detonate_oil",
	"gain_elements",
	"craft_rune",
	"break_rune",
	"enhance_hand",
	"downgrade_hand",
	"gain_combat_gold",
	"spend_combat_gold",
	"sign_contract",
	"animate_tools",
	"foresight_scry",
	"trigger_prophecy",
	"quake_shatter",
	# Phase 19.0 标准模式二全新单角色【剑匣剑尊 · 藏锋】剑匣四轴原子动作
	"unsheathe_sword",
	"sheathe_sword",
	"shatter_sword",
	"forge_sword",
	"damage_vigor_mult"
]

var _packs_by_id: Dictionary = {}        # pack_id -> CardPack
var _pack_order: Array[String] = []      # 按挂载顺序排列，支持热卸载与重算索引
var _cards_by_id: Dictionary = {}        # card_id -> CardDefinition（仅含已启用卡包中的活跃卡牌）
var _card_order: Array[String] = []
var _base_tags_by_id: Dictionary = {}    # 基础标签表（mechanic_tags.json）
var _base_compatibility: Dictionary = {}
var _tags_by_id: Dictionary = {}         # 基础标签 + 已启用插件包自带标签
var _compatibility: Dictionary = {}


func load_default_data(vfx_db: VfxDatabase = null) -> bool:
	var tags_ok: bool = load_tags_from_json("res://data/mechanic_tags.json")
	_packs_by_id.clear()
	_pack_order.clear()

	var loaded_packs: Array[CardPack] = CardPackLoader.load_registered_packs()
	if not loaded_packs.is_empty():
		for pk in loaded_packs:
			mount_pack(pk, vfx_db, false)
	else:
		# 兜底兼容：若清单缺失则直接按默认文件包装为内置卡包挂载
		if FileAccess.file_exists("res://data/cards_ironclad.json"):
			load_cards_from_json("res://data/cards_ironclad.json", "core_ironclad")
		elif FileAccess.file_exists("res://data/cards_starter.json"):
			load_cards_from_json("res://data/cards_starter.json", "core_starter")
		if FileAccess.file_exists("res://data/cards_tokens.json"):
			load_cards_from_json("res://data/cards_tokens.json", "core_tokens")

	_rebuild_active_index()
	packs_changed.emit()
	return tags_ok and not _cards_by_id.is_empty()


func load_tags_from_json(path: String) -> bool:
	var parsed: Variant = _read_json_file(path)
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed
	_base_tags_by_id.clear()
	_base_compatibility.clear()

	var raw_tags: Variant = data.get("tags", [])
	if raw_tags is Array:
		for item in raw_tags:
			if item is Dictionary:
				var tid: String = str(item.get("id", ""))
				if not tid.is_empty():
					_base_tags_by_id[tid] = item.duplicate(true)

	var raw_compat: Variant = data.get("compatibility", {})
	if raw_compat is Dictionary:
		_base_compatibility = raw_compat.duplicate(true)
	_rebuild_active_index()
	return not _base_tags_by_id.is_empty()


func load_cards_from_json(path: String, pack_id_override: String = "") -> bool:
	var pack: CardPack = CardPack.from_json_file(path, pack_id_override, "local_file")
	if pack == null:
		return false
	var res: Dictionary = mount_pack(pack, null, false)
	return bool(res.get("ok", false))


# === 插件式卡包与单卡热插拔接口（面向云端下发与 AI 自动生成） ===

func mount_pack(pack: CardPack, vfx_db: VfxDatabase = null, strict_sandbox: bool = true) -> Dictionary:
	## 挂载一个独立卡牌包插件；开启 strict_sandbox 时先做沙盒全检，任何错误都会拦截不污染主卡池
	if pack == null or pack.pack_id.is_empty():
		return {"ok": false, "errors": ["卡包为空或缺少 pack_id"], "pack_id": "", "loaded_count": 0}

	var errors: Array[String] = []
	var temp_tags: Dictionary = _tags_by_id.duplicate(true)
	for t in pack.tags:
		var tid: String = str(t.get("id", ""))
		if not tid.is_empty():
			temp_tags[tid] = t

	if strict_sandbox:
		if pack.cards.is_empty():
			errors.append("卡包 %s 不包含任何有效卡牌" % pack.pack_id)
		for def in pack.cards:
			_validate_single_card(def, temp_tags, vfx_db, pack.vfx_presets, errors)
		if not errors.is_empty():
			return {"ok": false, "errors": errors, "pack_id": pack.pack_id, "loaded_count": 0}

	# 若卡包附带自定义 VFX 预设，同步热注册到 VfxDatabase
	if vfx_db != null and not pack.vfx_presets.is_empty():
		for pid in pack.vfx_presets.keys():
			if pack.vfx_presets[pid] is Dictionary:
				vfx_db.register_preset(str(pid), pack.vfx_presets[pid] as Dictionary)

	if not _packs_by_id.has(pack.pack_id):
		_pack_order.append(pack.pack_id)
	_packs_by_id[pack.pack_id] = pack
	_rebuild_active_index()
	packs_changed.emit()
	return {"ok": true, "errors": [], "pack_id": pack.pack_id, "loaded_count": pack.cards.size()}


func mount_pack_from_json_string(json_text: String, source_tag: String = "cloud_json", vfx_db: VfxDatabase = null) -> Dictionary:
	## 直接从云端 API 或 AI 生成的 JSON 字符串热加载一整个卡牌包插件
	var pack: CardPack = CardPack.from_json_string(json_text, "cloud_pack_%d" % (_pack_order.size() + 1), source_tag)
	if pack == null:
		return {"ok": false, "errors": ["JSON 解析失败或根节点非字典"], "pack_id": "", "loaded_count": 0}
	return mount_pack(pack, vfx_db, true)


func register_card_plugin(card_dict: Dictionary, pack_id: String = "runtime_plugins", vfx_db: VfxDatabase = null) -> Dictionary:
	## 热插拔单张完全独立的卡牌（AI 单卡生成后一行即刻注入游戏，先校验后生效）
	var def: CardDefinition = CardDefinition.from_dict(card_dict)
	if def.id.is_empty():
		return {"ok": false, "errors": ["单卡插件缺少 id"], "card_id": ""}
	def.pack_id = pack_id
	var errs: Array[String] = validate_card_definition(def, vfx_db)
	if not errs.is_empty():
		return {"ok": false, "errors": errs, "card_id": def.id}

	var pack: CardPack = _packs_by_id.get(pack_id, null)
	if pack == null:
		pack = CardPack.new()
		pack.pack_id = pack_id
		pack.name = "运行时插件卡包"
		pack.source = "runtime_plugin"
		pack.author = def.author
		_packs_by_id[pack_id] = pack
		_pack_order.append(pack_id)

	var replaced: bool = false
	for i in range(pack.cards.size()):
		if pack.cards[i].id == def.id:
			pack.cards[i] = def
			replaced = true
			break
	if not replaced:
		pack.cards.append(def)

	_rebuild_active_index()
	packs_changed.emit()
	return {"ok": true, "errors": [], "card_id": def.id, "pack_id": pack_id}


func unload_pack(pack_id: String, vfx_db: VfxDatabase = null) -> bool:
	## 热卸载整个卡牌包（原子移除该包全部卡牌、自带标签与自带 VFX 预设，不影响其他任何卡牌）
	if not _packs_by_id.has(pack_id):
		return false
	var pk: CardPack = _packs_by_id[pack_id]
	if vfx_db != null and not pk.vfx_presets.is_empty():
		for pid in pk.vfx_presets.keys():
			vfx_db.unregister_preset(str(pid))
	_packs_by_id.erase(pack_id)
	_pack_order.erase(pack_id)
	_rebuild_active_index()
	packs_changed.emit()
	return true


func set_pack_enabled(pack_id: String, enabled: bool) -> bool:
	if not _packs_by_id.has(pack_id):
		return false
	var pk: CardPack = _packs_by_id[pack_id]
	pk.enabled = enabled
	_rebuild_active_index()
	packs_changed.emit()
	return true


func get_loaded_packs() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for pid in _pack_order:
		var pk: CardPack = _packs_by_id[pid]
		out.append(pk.to_summary_dict())
	return out


func sync_pack_vfx_to(vfx_db: VfxDatabase) -> void:
	## 将所有已启用插件卡包自带的 VFX 预设同步注册到 VfxDatabase
	if vfx_db == null:
		return
	for pid in _pack_order:
		var pk: CardPack = _packs_by_id[pid]
		if not pk.enabled or pk.vfx_presets.is_empty():
			continue
		for vid in pk.vfx_presets.keys():
			if pk.vfx_presets[vid] is Dictionary:
				vfx_db.register_preset(str(vid), pk.vfx_presets[vid] as Dictionary)


func get_cards_by_pack(pack_id: String, include_tokens: bool = true) -> Array[CardDefinition]:
	var result: Array[CardDefinition] = []
	for cid in _card_order:
		var def: CardDefinition = _cards_by_id[cid]
		if def.pack_id != pack_id:
			continue
		if not include_tokens and def.rarity == "token":
			continue
		result.append(def)
	return result


func _rebuild_active_index() -> void:
	_cards_by_id.clear()
	_card_order.clear()
	_tags_by_id = _base_tags_by_id.duplicate(true)
	_compatibility = _base_compatibility.duplicate(true)

	for pid in _pack_order:
		var pk: CardPack = _packs_by_id[pid]
		if not pk.enabled:
			continue
		for t in pk.tags:
			var tid: String = str(t.get("id", ""))
			if not tid.is_empty():
				_tags_by_id[tid] = t.duplicate(true)
		for ck in pk.tag_compatibility.keys():
			_compatibility[ck] = pk.tag_compatibility[ck]
		for def in pk.cards:
			if def.id.is_empty():
				continue
			if not _cards_by_id.has(def.id):
				_card_order.append(def.id)
			_cards_by_id[def.id] = def


# === 标准只读查询接口 ===

func get_card(card_id: String) -> CardDefinition:
	if _cards_by_id.has(card_id):
		return _cards_by_id[card_id]
	return null


func get_all_cards(include_tokens: bool = false) -> Array[CardDefinition]:
	var result: Array[CardDefinition] = []
	for cid in _card_order:
		var def: CardDefinition = _cards_by_id[cid]
		if not include_tokens and def.rarity == "token":
			continue
		result.append(def)
	return result


func get_cards_by_type(card_type: String, include_tokens: bool = false) -> Array[CardDefinition]:
	var result: Array[CardDefinition] = []
	for def in get_all_cards(include_tokens):
		if def.type == card_type:
			result.append(def)
	return result


func get_all_tag_ids() -> Array[String]:
	var out: Array[String] = []
	for k in _tags_by_id.keys():
		out.append(str(k))
	return out


func get_tag_info(tag_id: String) -> Dictionary:
	if _tags_by_id.has(tag_id):
		return _tags_by_id[tag_id]
	return {"id": tag_id, "name": tag_id, "color": "#9aa4b2", "description": ""}


func get_tag_name(tag_id: String) -> String:
	return str(get_tag_info(tag_id).get("name", tag_id))


func get_compatible_tags(tag_id: String) -> Array[String]:
	var result: Array[String] = []
	if _compatibility.has(tag_id) and _compatibility[tag_id] is Array:
		for t in _compatibility[tag_id]:
			result.append(str(t))
	return result


# === 单卡与全量沙盒校验器（供 CI 与 AI 生成管线共用） ===

func validate_card_dict(raw: Dictionary, vfx_db: VfxDatabase = null) -> Array[String]:
	var def: CardDefinition = CardDefinition.from_dict(raw)
	return validate_card_definition(def, vfx_db)


func validate_card_definition(def: CardDefinition, vfx_db: VfxDatabase = null) -> Array[String]:
	var errors: Array[String] = []
	_validate_single_card(def, _tags_by_id, vfx_db, {}, errors)
	return errors


func validate_all(vfx_db: VfxDatabase = null) -> Array[String]:
	var errors: Array[String] = []
	if _tags_by_id.is_empty():
		errors.append("机制标签注册表为空")
	if _cards_by_id.is_empty():
		errors.append("卡牌仓库为空")

	for cid in _card_order:
		var def: CardDefinition = _cards_by_id[cid]
		_validate_single_card(def, _tags_by_id, vfx_db, {}, errors)
	return errors


func _validate_single_card(
		def: CardDefinition,
		known_tags: Dictionary,
		vfx_db: VfxDatabase,
		pack_vfx_presets: Dictionary,
		errors: Array[String]
	) -> void:
	var cid: String = def.id
	if cid.is_empty():
		errors.append("存在缺少 id 的卡牌插件")
		return
	if def.name.is_empty():
		errors.append("卡牌 %s 缺少名称" % cid)
	if not VALID_CARD_TYPES.has(def.type):
		errors.append("卡牌 %s 存在非法类型: %s" % [cid, def.type])
	if not VALID_TARGETS.has(def.target):
		errors.append("卡牌 %s 存在非法目标: %s" % [cid, def.target])
	if not def.is_x_cost and def.cost < 0:
		errors.append("卡牌 %s 非 X 费牌费用不能为负" % cid)
	if vfx_db != null and not def.vfx_preset.is_empty():
		if not vfx_db.has_preset(def.vfx_preset) and not pack_vfx_presets.has(def.vfx_preset):
			errors.append("卡牌 %s 引用了未注册特效预设: %s" % [cid, def.vfx_preset])
	if def.mechanic_tags.is_empty():
		errors.append("卡牌 %s 未配置任何机制标签" % cid)
	for tag_id in def.mechanic_tags:
		if not known_tags.has(tag_id):
			errors.append("卡牌 %s 引用了未注册机制标签: %s" % [cid, tag_id])
	if not def.unplayable and def.type != "status" and def.effects.is_empty() and def.passive_rules.is_empty():
		errors.append("卡牌 %s 没有任何原子效果或被动规则" % cid)
	_validate_action_list(cid, def.effects, errors)
	for pr in def.passive_rules:
		_validate_action_list(cid, pr.get("actions", []), errors)
	if def.has_upgrade():
		if def.upgrade.has("effects"):
			_validate_action_list(cid + "+", def.upgrade["effects"], errors)
		if def.upgrade.has("passive_rules") and def.upgrade["passive_rules"] is Array:
			for upr in def.upgrade["passive_rules"]:
				if upr is Dictionary:
					_validate_action_list(cid + "+", (upr as Dictionary).get("actions", []), errors)


func _validate_action_list(cid: String, actions: Variant, errors: Array[String]) -> void:
	if not (actions is Array):
		return
	for eff in actions:
		if not (eff is Dictionary):
			errors.append("卡牌 %s 存在非字典效果项" % cid)
			continue
		var etype: String = str(eff.get("type", ""))
		if not VALID_EFFECT_TYPES.has(etype):
			errors.append("卡牌 %s 包含不支持的原子动作: %s" % [cid, etype])
		if etype == "register_rule":
			_validate_action_list(cid, eff.get("actions", []), errors)
		elif etype in ["conditional", "consume_material", "consume_card_charge", "spend_combat_gold", "shatter_sword"]:
			_validate_action_list(cid, eff.get("then_actions", []), errors)
			_validate_action_list(cid, eff.get("else_actions", []), errors)
		elif etype in ["damage", "shoot_arrow", "melody_strike", "damage_vigor_mult"]:
			_validate_action_list(cid, eff.get("on_kill_actions", []), errors)


func _read_json_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var text: String = file.get_as_text()
	file.close()
	var json := JSON.new()
	var err: int = json.parse(text)
	if err != OK:
		return null
	return json.data
