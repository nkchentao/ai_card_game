extends Control

## Phase 3.3 顶层全节点流程路由器：
## 自由选牌（DeckDraftView）→ 单线 8 节点地图（RunMapView：战斗 / 营火休息处 / 神秘商店 / BOSS）→ 各节点视图 → 返回地图选择下一节点！
var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null

var _draft_view: DeckDraftView = null
var _map_view: RunMapView = null
var _combat_view: CombatView = null
var _rest_view: RestSiteView = null
var _shop_view: ShopView = null

var _run_nodes: Array[Dictionary] = []
var _last_deck_ids: Array[String] = []
var _last_hero_title: String = "无名旅者"
var _current_node_index: int = 0
var _cleared_node_count: int = 0
var _difficulty_level: int = 3
var _run_hp: int = 80
var _run_max_hp: int = 80
var _run_gold: int = RunMapService.STARTING_GOLD
var _card_remove_cost: int = RunMapService.BASE_CARD_REMOVE_COST
var _stage_start_hp: int = 80
var _stage_start_max_hp: int = 80
var _battle_seed_counter: int = 20261202


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_apply_global_chinese_theme()

	_card_db = CardDatabase.new()
	_card_db.load_default_data()

	_enemy_db = EnemyDatabase.new()
	_enemy_db.load_default_data()

	_draft_view = DeckDraftView.new()
	_draft_view.setup(_card_db, _enemy_db)
	_draft_view.start_battle_requested.connect(_on_start_battle_requested)
	add_child(_draft_view)

	_combat_view = CombatView.new()
	_combat_view.setup(_card_db, _enemy_db)
	_combat_view.return_to_draft_requested.connect(_on_return_to_draft_requested)
	_combat_view.retry_battle_requested.connect(_on_retry_battle_requested)
	_combat_view.next_stage_requested.connect(_on_proceed_to_map_requested)
	_combat_view.proceed_to_map_requested.connect(_on_proceed_to_map_requested)
	_combat_view.reward_card_chosen.connect(_on_reward_card_chosen)
	_combat_view.gold_reward_claimed.connect(_on_gold_reward_claimed)
	_combat_view.open_map_requested.connect(_on_open_combat_peek_map)
	_combat_view.visible = false
	add_child(_combat_view)

	_rest_view = RestSiteView.new()
	_rest_view.setup(_card_db)
	_rest_view.rest_completed.connect(_on_rest_completed)
	_rest_view.visible = false
	add_child(_rest_view)

	_shop_view = ShopView.new()
	_shop_view.setup(_card_db)
	_shop_view.shop_closed.connect(_on_shop_closed)
	_shop_view.visible = false
	add_child(_shop_view)

	_map_view = RunMapView.new()
	_map_view.setup(_card_db, _enemy_db)
	_map_view.enter_stage_requested.connect(_on_enter_node_from_map)
	_map_view.return_to_draft_requested.connect(_on_return_to_draft_requested)
	_map_view.close_peek_requested.connect(_on_close_combat_peek_map)
	_map_view.visible = false
	_map_view.z_index = 270
	add_child(_map_view)


func _apply_global_chinese_theme() -> void:
	var app_theme := Theme.new()
	var font_path: String = "res://assets/fonts/default_zh.ttf"
	if ResourceLoader.exists(font_path):
		var font_res: Font = load(font_path)
		if font_res != null:
			app_theme.default_font = font_res
	else:
		var sys_font := SystemFont.new()
		sys_font.font_names = PackedStringArray([
			"Noto Sans CJK SC",
			"Noto Sans SC",
			"PingFang SC",
			"Microsoft YaHei",
			"Droid Sans Fallback",
			"sans-serif"
		])
		app_theme.default_font = sys_font
	app_theme.default_font_size = 15
	theme = app_theme


func _hide_all_views() -> void:
	_draft_view.visible = false
	_combat_view.visible = false
	_rest_view.visible = false
	_shop_view.visible = false
	_map_view.visible = false


func _on_start_battle_requested(deck_ids: Array, hero_title: String, start_stage_idx: int = 0, difficulty_level: int = 3) -> void:
	_last_deck_ids.clear()
	for cid in deck_ids:
		_last_deck_ids.append(str(cid))
	_last_hero_title = hero_title
	_run_nodes = RunMapService.build_linear_nodes(_enemy_db)
	_current_node_index = clampi(start_stage_idx, 0, maxi(0, _run_nodes.size() - 1))
	_cleared_node_count = _current_node_index
	_difficulty_level = clampi(difficulty_level, 1, 5)
	_run_hp = 80
	_run_max_hp = 80
	_run_gold = RunMapService.STARTING_GOLD
	_card_remove_cost = RunMapService.BASE_CARD_REMOVE_COST
	_stage_start_hp = 80
	_stage_start_max_hp = 80

	# 开局先进入横屏单线地图选择界面（点击高亮节点开打）
	_show_run_map(false)


func _show_run_map(peek_mode: bool) -> void:
	if not peek_mode:
		_hide_all_views()
	_map_view.visible = true
	var hp_show: int = _combat_view.get_player_hp() if peek_mode else _run_hp
	var mhp_show: int = _combat_view.get_player_max_hp() if peek_mode else _run_max_hp
	_map_view.show_map(
		_last_deck_ids,
		_last_hero_title,
		_difficulty_level,
		_current_node_index,
		_cleared_node_count,
		peek_mode,
		hp_show,
		mhp_show,
		_run_gold,
		_run_nodes
	)


func _on_enter_node_from_map(node_idx: int) -> void:
	if node_idx < 0 or node_idx >= _run_nodes.size():
		_on_return_to_draft_requested()
		return
	_current_node_index = node_idx
	var node: Dictionary = _run_nodes[node_idx]
	var kind: String = str(node.get("kind", "combat"))

	_hide_all_views()
	if kind == "rest":
		_rest_view.visible = true
		_rest_view.open_rest_site(str(node.get("title", "营火休息处")), _last_deck_ids, _run_hp, _run_max_hp, _run_gold)
	elif kind == "shop":
		_battle_seed_counter += 1
		_shop_view.visible = true
		_shop_view.open_shop(_last_deck_ids, _run_gold, _run_hp, _run_max_hp, _card_remove_cost, _battle_seed_counter * 17 + node_idx * 53, _difficulty_level)
	else:
		_stage_start_hp = _run_hp
		_stage_start_max_hp = _run_max_hp
		_combat_view.visible = true
		_launch_combat_for_node(node)


func _on_rest_completed(new_hp: int, new_deck_ids: Array[String]) -> void:
	_run_hp = clampi(new_hp, 1, _run_max_hp)
	_last_deck_ids = new_deck_ids.duplicate()
	_refresh_hero_title()
	_advance_node_and_open_map()


func _on_shop_closed(new_gold: int, new_hp: int, new_deck_ids: Array[String], remove_used: bool) -> void:
	_run_gold = maxi(0, new_gold)
	_run_hp = clampi(new_hp, 1, _run_max_hp)
	_last_deck_ids = new_deck_ids.duplicate()
	if remove_used:
		_card_remove_cost += RunMapService.CARD_REMOVE_STEP_COST
	_refresh_hero_title()
	_advance_node_and_open_map()


func _on_open_combat_peek_map() -> void:
	_combat_view.set_map_peek_open(true)
	_show_run_map(true)


func _on_close_combat_peek_map() -> void:
	_map_view.visible = false
	_combat_view.set_map_peek_open(false)


func _on_retry_battle_requested() -> void:
	_run_hp = _stage_start_hp
	_run_max_hp = _stage_start_max_hp
	_hide_all_views()
	_combat_view.visible = true
	if _current_node_index >= 0 and _current_node_index < _run_nodes.size():
		_launch_combat_for_node(_run_nodes[_current_node_index])


func _on_gold_reward_claimed(amount: int) -> void:
	_run_gold += maxi(0, amount)


func _on_reward_card_chosen(entry_id: String) -> void:
	if not entry_id.is_empty():
		_last_deck_ids.append(entry_id)
		_refresh_hero_title()


func _on_proceed_to_map_requested() -> void:
	# 继承战后剩余血量（每关不回满！）并回到地图选择下一节点
	_run_max_hp = maxi(1, _combat_view.get_player_max_hp())
	_run_hp = clampi(_combat_view.get_player_hp(), 1, _run_max_hp)
	_advance_node_and_open_map()


func _advance_node_and_open_map() -> void:
	var total: int = _run_nodes.size()
	_cleared_node_count = maxi(_cleared_node_count, mini(total, _current_node_index + 1))
	_current_node_index = mini(total, _current_node_index + 1)
	_show_run_map(false)


func _on_return_to_draft_requested() -> void:
	_hide_all_views()
	_draft_view.visible = true


func _refresh_hero_title() -> void:
	var profile: BuildProfile = BuildProfile.analyze(_last_deck_ids, _card_db)
	_last_hero_title = profile.identity_title


func _launch_combat_for_node(node: Dictionary) -> void:
	_battle_seed_counter += 1
	var enc_idx: int = int(node.get("encounter_index", 0))
	var encs: Array[Dictionary] = _enemy_db.get_encounters()
	if encs.is_empty() or enc_idx < 0 or enc_idx >= encs.size():
		_combat_view.start_encounter(_last_deck_ids, ["seapunk"], _battle_seed_counter, _last_hero_title, "第 1 关 · 海洋混混", false, "", _difficulty_level, 0, _run_hp, _run_max_hp)
		return
	var enc: Dictionary = encs[enc_idx]
	var enemy_ids: Array[String] = _enemy_db.get_encounter_enemy_ids(enc_idx)
	var stage_title: String = str(enc.get("title", "第 %d 关" % (enc_idx + 1)))
	var has_next: bool = (_current_node_index + 1 < _run_nodes.size())
	var next_title: String = str(_run_nodes[_current_node_index + 1].get("title", "")) if has_next else ""
	_combat_view.start_encounter(_last_deck_ids, enemy_ids, _battle_seed_counter, _last_hero_title, stage_title, has_next, next_title, _difficulty_level, enc_idx, _run_hp, _run_max_hp)
