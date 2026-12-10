class_name DeckDraftService
extends RefCounted

## Phase 1 战前自由选牌草稿服务（为 Phase 2 千卡动态探索引擎预留统一服务接口）。
const MIN_DECK_SIZE: int = 5
const MAX_DECK_SIZE: int = 20

var _card_db: CardDatabase = null
var _deck_ids: Array[String] = []


func _init(card_db: CardDatabase) -> void:
	_card_db = card_db
	apply_recommended_starter_deck()


func get_available_cards() -> Array[CardDefinition]:
	var out: Array[CardDefinition] = []
	for c in _card_db.get_all_cards():
		if not c.multiplayer_only and c.get_card_pool() != "coop" and not CardSynergyService.is_mode2_pool(c.get_card_pool()):
			out.append(c)
	return out


func get_deck_ids() -> Array[String]:
	return _deck_ids.duplicate()


func get_card_count(card_id: String) -> int:
	var count: int = 0
	for cid in _deck_ids:
		if cid == card_id:
			count += 1
	return count


func add_card(card_id: String) -> bool:
	if _deck_ids.size() >= MAX_DECK_SIZE:
		return false
	var clean_id: String = card_id.substr(0, card_id.length() - 1) if card_id.ends_with("+") else card_id
	if _card_db.get_card(clean_id) == null:
		return false
	_deck_ids.append(card_id)
	return true


func remove_card(card_id: String) -> bool:
	var idx: int = _deck_ids.rfind(card_id)
	if idx == -1:
		return false
	_deck_ids.remove_at(idx)
	return true


func toggle_upgrade_card(entry_id: String) -> String:
	## 将已选牌组中最后一张 entry_id 切换为升级版(+)或还原为普通版，返回新 entry_id
	var idx: int = _deck_ids.rfind(entry_id)
	if idx == -1:
		return ""
	var is_upg: bool = entry_id.ends_with("+")
	var base_id: String = entry_id.substr(0, entry_id.length() - 1) if is_upg else entry_id
	var cdef: CardDefinition = _card_db.get_card(base_id)
	if cdef == null:
		return ""
	var target_id: String = base_id if is_upg else (base_id + "+")
	_deck_ids[idx] = target_id
	return target_id


func clear_deck() -> void:
	_deck_ids.clear()


func set_deck_ids(ids: Array[String]) -> void:
	_deck_ids.clear()
	for raw_id in ids:
		if _deck_ids.size() >= MAX_DECK_SIZE:
			break
		var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if raw_id.ends_with("+") else raw_id
		if _card_db != null and _card_db.get_card(clean_id) != null:
			_deck_ids.append(raw_id)


func apply_recommended_starter_deck() -> void:
	## 铁甲战士推荐体验套牌（12 张）：包含自残+力量+消耗+易伤核心联动
	_deck_ids = [
		"strike",
		"strike",
		"defend",
		"defend",
		"defend",
		"bash",
		"bloodletting",
		"bloodletting",
		"rupture",
		"burning_pact",
		"limit_break",
		"pommel_strike"
	]


func apply_recommended_silent_deck() -> void:
	## 静默猎手推荐体验套牌（12 张）：融合剧毒、小刀、敏捷格挡与奇巧弃牌联动
	_deck_ids = [
		"neutralize",
		"survivor",
		"blade_dance",
		"cloak_and_dagger",
		"accuracy",
		"deadly_poison",
		"bouncing_flask",
		"accelerant",
		"acrobatics",
		"tactician",
		"reflex",
		"footwork"
	]


func can_start_battle() -> bool:
	return _deck_ids.size() >= MIN_DECK_SIZE


func analyze_build() -> BuildProfile:
	return BuildProfile.analyze(_deck_ids, _card_db)
