extends Control

## Phase 5.0 双模式总路由器：
## 首页（HomeView）→【标准模式】6 大胜率聚类角色选择（CharacterSelectView）或【套牌模式】自由选牌（DeckDraftView，含角色初始套牌下拉框）
## → 三幕四版分支爬塔地图（RunMapView）→ 战斗（三层聚类 5 选 1 奖励）/ 商店（三层聚类 3+3 上架）/ 营火休息处 → 通关！
var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _synergy_svc: CardSynergyService = null

var _home_view: HomeView = null
var _char_select_view: CharacterSelectView = null
var _draft_view: DeckDraftView = null
var _map_view: RunMapView = null
var _combat_view: CombatView = null
var _rest_view: RestSiteView = null
var _shop_view: ShopView = null

var _launch_mode: String = "standard" # standard | deck
var _active_role_id: String = ""

var _current_act_id: String = "overgrowth"
var _act_graph: Dictionary = {}
var _visited_node_ids: Array[int] = []
var _last_cleared_node_id: int = -1
var _active_node_id: int = -1
var _is_run_victory: bool = false

var _last_deck_ids: Array[String] = []
var _last_hero_title: String = "无名旅者"
var _difficulty_level: int = 3
var _run_hp: int = 80
var _run_max_hp: int = 80
var _run_gold: int = RunMapService.STARTING_GOLD
var _card_remove_cost: int = RunMapService.BASE_CARD_REMOVE_COST
var _run_bonuses: Dictionary = {}
var _stage_start_hp: int = 80
var _stage_start_max_hp: int = 80
var _battle_seed_counter: int = 20261203


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_apply_global_chinese_theme()

	_card_db = CardDatabase.new()
	_card_db.load_default_data()

	_enemy_db = EnemyDatabase.new()
	_enemy_db.load_default_data()

	_synergy_svc = CardSynergyService.new()
	_synergy_svc.load_from_file()

	_home_view = HomeView.new()
	_home_view.setup(_synergy_svc)
	_home_view.standard_mode_requested.connect(_on_open_standard_mode)
	_home_view.deck_mode_requested.connect(_on_open_deck_mode)
	_home_view.visible = true
	add_child(_home_view)

	_char_select_view = CharacterSelectView.new()
	_char_select_view.setup(_card_db, _synergy_svc)
	_char_select_view.back_to_home_requested.connect(_on_return_to_home_requested)
	_char_select_view.character_confirmed.connect(_on_character_confirmed)
	_char_select_view.visible = false
	add_child(_char_select_view)

	_draft_view = DeckDraftView.new()
	_draft_view.setup(_card_db, _enemy_db, _synergy_svc)
	_draft_view.start_battle_requested.connect(_on_start_battle_requested)
	_draft_view.back_to_home_requested.connect(_on_return_to_home_requested)
	_draft_view.visible = false
	_draft_view.release_pool_cards()
	add_child(_draft_view)

	_combat_view = CombatView.new()
	_combat_view.setup(_card_db, _enemy_db, null, _synergy_svc)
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
	_shop_view.setup(_card_db, _synergy_svc)
	_shop_view.shop_closed.connect(_on_shop_closed)
	_shop_view.visible = false
	add_child(_shop_view)

	_map_view = RunMapView.new()
	_map_view.setup(_card_db, _enemy_db, _synergy_svc)
	_map_view.enter_graph_node_requested.connect(_on_enter_graph_node)
	_map_view.switch_act1_variant_requested.connect(_on_switch_act1_variant)
	_map_view.growth_option_chosen.connect(_on_growth_option_chosen)
	_map_view.treasure_resolved.connect(_on_treasure_resolved)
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
			if font_res is FontFile:
				var ff: FontFile = font_res as FontFile
				ff.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
				ff.hinting = TextServer.HINTING_NORMAL
				ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
				ff.oversampling = 2.5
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
	if _home_view != null:
		_home_view.visible = false
	if _char_select_view != null:
		_char_select_view.visible = false
	_draft_view.visible = false
	_combat_view.visible = false
	_rest_view.visible = false
	_shop_view.visible = false
	_map_view.visible = false


func _on_open_standard_mode() -> void:
	_launch_mode = "standard"
	_hide_all_views()
	_draft_view.release_pool_cards()
	_char_select_view.visible = true


func _on_open_deck_mode() -> void:
	_launch_mode = "deck"
	_active_role_id = ""
	_hide_all_views()
	_draft_view.visible = true
	_draft_view.ensure_pool_built()


func _on_return_to_home_requested() -> void:
	_hide_all_views()
	_draft_view.release_pool_cards()
	_home_view.visible = true


func _on_character_confirmed(role_id: String, deck_ids: Array, hero_title: String, difficulty_level: int) -> void:
	_launch_mode = "standard"
	_active_role_id = role_id
	_begin_new_run(deck_ids, hero_title, difficulty_level)


func _on_start_battle_requested(deck_ids: Array, hero_title: String, _start_stage_idx: int = 0, difficulty_level: int = 3) -> void:
	_launch_mode = "deck"
	_active_role_id = ""
	_begin_new_run(deck_ids, hero_title, difficulty_level)


func _begin_new_run(deck_ids: Array, hero_title: String, difficulty_level: int = 3) -> void:
	_last_deck_ids.clear()
	for cid in deck_ids:
		_last_deck_ids.append(str(cid))
	_last_hero_title = hero_title
	_difficulty_level = clampi(difficulty_level, 1, 5)
	_run_hp = 80
	_run_max_hp = 80
	_run_gold = RunMapService.STARTING_GOLD
	_card_remove_cost = RunMapService.BASE_CARD_REMOVE_COST
	_run_bonuses = {
		"max_energy": 3,
		"start_strength": 0,
		"start_dexterity": 0,
		"bonus_draw": 0
	}
	_stage_start_hp = 80
	_stage_start_max_hp = 80
	_is_run_victory = false
	_current_act_id = "overgrowth"
	if _synergy_svc != null:
		_synergy_svc.reset_run_seen_cards()
	_draft_view.release_pool_cards()
	_init_act_graph(_current_act_id)
	_show_run_map(false)


func _init_act_graph(act_id: String) -> void:
	_current_act_id = act_id
	_battle_seed_counter += 137
	_act_graph = RunMapService.generate_act_graph(act_id, _enemy_db, _battle_seed_counter)
	_visited_node_ids.clear()
	_last_cleared_node_id = -1
	_active_node_id = -1


func _on_switch_act1_variant(target_act_id: String) -> void:
	if not _visited_node_ids.is_empty():
		return
	if target_act_id != "overgrowth" and target_act_id != "underdocks":
		return
	_init_act_graph(target_act_id)
	_show_run_map(false)


func _show_run_map(peek_mode: bool) -> void:
	if not peek_mode:
		_hide_all_views()
	_map_view.visible = true
	var hp_show: int = _combat_view.get_player_hp() if peek_mode else _run_hp
	var mhp_show: int = _combat_view.get_player_max_hp() if peek_mode else _run_max_hp
	_map_view.show_branch_map(
		_act_graph,
		_visited_node_ids,
		_last_cleared_node_id,
		_last_deck_ids,
		_last_hero_title,
		_difficulty_level,
		hp_show,
		mhp_show,
		_run_gold,
		_run_bonuses,
		peek_mode,
		_is_run_victory
	)


func _get_graph_node(node_id: int) -> Dictionary:
	var nodes: Array = _act_graph.get("nodes", [])
	if node_id >= 0 and node_id < nodes.size():
		return nodes[node_id]
	return {}


func _on_enter_graph_node(node_id: int) -> void:
	var node: Dictionary = _get_graph_node(node_id)
	if node.is_empty():
		_on_return_to_draft_requested()
		return
	_active_node_id = node_id
	var kind: String = str(node.get("kind", "combat"))

	if kind == "treasure":
		_battle_seed_counter += 19
		_map_view.open_treasure_overlay(55, _battle_seed_counter * 31 + node_id * 17)
		return

	_hide_all_views()
	if kind == "rest":
		_rest_view.visible = true
		_rest_view.open_rest_site(str(node.get("title", "营火休息处")), _last_deck_ids, _run_hp, _run_max_hp, _run_gold)
	elif kind == "shop":
		_battle_seed_counter += 1
		_shop_view.visible = true
		_shop_view.open_shop(_last_deck_ids, _run_gold, _run_hp, _run_max_hp, _card_remove_cost, _battle_seed_counter * 17 + node_id * 53, _difficulty_level, _active_role_id)
	else:
		_stage_start_hp = _run_hp
		_stage_start_max_hp = _run_max_hp
		_combat_view.visible = true
		_launch_combat_for_node(node)


func _on_rest_completed(new_hp: int, new_deck_ids: Array[String]) -> void:
	_run_hp = clampi(new_hp, 1, _run_max_hp)
	_last_deck_ids = new_deck_ids.duplicate()
	_refresh_hero_title()
	_mark_active_node_cleared()
	_show_run_map(false)


func _on_shop_closed(new_gold: int, new_hp: int, new_deck_ids: Array[String], remove_used: bool) -> void:
	_run_gold = maxi(0, new_gold)
	_run_hp = clampi(new_hp, 1, _run_max_hp)
	_last_deck_ids = new_deck_ids.duplicate()
	if remove_used:
		_card_remove_cost += RunMapService.CARD_REMOVE_STEP_COST
	_refresh_hero_title()
	_mark_active_node_cleared()
	_show_run_map(false)


func _on_treasure_resolved(gold_gain: int, heal_amount: int, max_hp_bonus: int, picked_card_id: String) -> void:
	_run_gold += maxi(0, gold_gain)
	if max_hp_bonus > 0:
		_run_max_hp += max_hp_bonus
	if heal_amount > 0:
		_run_hp = mini(_run_max_hp, _run_hp + heal_amount)
	if not picked_card_id.is_empty():
		_last_deck_ids.append(picked_card_id)
		_refresh_hero_title()
	_mark_active_node_cleared()
	_show_run_map(false)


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
	var node: Dictionary = _get_graph_node(_active_node_id)
	if not node.is_empty():
		_launch_combat_for_node(node)


func _on_gold_reward_claimed(amount: int) -> void:
	_run_gold += maxi(0, amount)


func _on_reward_card_chosen(entry_id: String) -> void:
	if not entry_id.is_empty():
		_last_deck_ids.append(entry_id)
		_refresh_hero_title()


func _on_proceed_to_map_requested() -> void:
	# 继承战后剩余血量（普通关不回满！）
	_run_max_hp = maxi(1, _combat_view.get_player_max_hp())
	_run_hp = clampi(_combat_view.get_player_hp(), 1, _run_max_hp)
	var cleared_node: Dictionary = _get_graph_node(_active_node_id)
	var tier: String = str(cleared_node.get("tier", "normal"))
	_mark_active_node_cleared()

	if tier == "boss":
		var next_act: String = RunMapService.get_next_act_id(_current_act_id)
		if next_act.is_empty():
			# 第 3 幕终极 Boss 通关！
			_is_run_victory = true
			_show_run_map(false)
			return
		# 第 1 / 2 幕过幕：自动恢复 75% 已损生命 + 弹出 Boss 成长祝福三选一！
		var heal_amt: int = RunMapService.calc_act_transition_heal(_run_hp, _run_max_hp)
		_run_hp = mini(_run_max_hp, _run_hp + heal_amt)
		_show_run_map(false)
		var next_info: Dictionary = _enemy_db.get_act_info(next_act)
		var sub: String = "幕间休整已恢复 +%d 生命（当前 %d/%d）！挑选 1 项永久核心成长，踏入【%s】：" % [
			heal_amt, _run_hp, _run_max_hp, str(next_info.get("name", next_act))
		]
		_map_view.open_growth_choice_overlay("【守关 BOSS 凯旋 · 跨幕成长祝福】", sub, RunMapService.get_boss_blessings(), true)
	else:
		# 与《杀戮尖塔》一致：打败普通怪或精英怪直接返回地图选下一关（不弹额外精英成长弹窗）
		_show_run_map(false)


func _on_growth_option_chosen(option: Dictionary, is_boss_transition: bool) -> void:
	var delta: Variant = option.get("delta", {})
	if delta is Dictionary:
		var d: Dictionary = delta
		_run_bonuses["max_energy"] = int(_run_bonuses.get("max_energy", 3)) + int(d.get("max_energy", 0))
		_run_bonuses["start_strength"] = int(_run_bonuses.get("start_strength", 0)) + int(d.get("start_strength", 0))
		_run_bonuses["start_dexterity"] = int(_run_bonuses.get("start_dexterity", 0)) + int(d.get("start_dexterity", 0))
		_run_bonuses["bonus_draw"] = int(_run_bonuses.get("bonus_draw", 0)) + int(d.get("bonus_draw", 0))
		var mhp_inc: int = int(d.get("max_hp", 0))
		if mhp_inc > 0:
			_run_max_hp += mhp_inc
		var heal_inc: int = int(d.get("heal", 0))
		if heal_inc > 0:
			_run_hp = mini(_run_max_hp, _run_hp + heal_inc)

	if is_boss_transition:
		var next_act: String = RunMapService.get_next_act_id(_current_act_id)
		if not next_act.is_empty():
			_init_act_graph(next_act)
	_show_run_map(false)


func _mark_active_node_cleared() -> void:
	if _active_node_id >= 0:
		if not _visited_node_ids.has(_active_node_id):
			_visited_node_ids.append(_active_node_id)
		_last_cleared_node_id = _active_node_id


func _on_return_to_draft_requested() -> void:
	_hide_all_views()
	if _launch_mode == "standard":
		_draft_view.release_pool_cards()
		_char_select_view.visible = true
	else:
		_draft_view.visible = true
		_draft_view.ensure_pool_built()


func _refresh_hero_title() -> void:
	if _launch_mode == "standard" and not _active_role_id.is_empty() and _synergy_svc != null:
		var role: Dictionary = _synergy_svc.get_role(_active_role_id)
		var rname: String = str(role.get("name", ""))
		if not rname.is_empty():
			_last_hero_title = rname
			return
	var profile: BuildProfile = BuildProfile.analyze(_last_deck_ids, _card_db)
	_last_hero_title = profile.identity_title


func _launch_combat_for_node(node: Dictionary) -> void:
	_battle_seed_counter += 1
	var enemy_ids: Array[String] = []
	var raw_eids: Variant = node.get("enemy_ids", [])
	if raw_eids is Array:
		for eid in raw_eids:
			enemy_ids.append(str(eid))
	if enemy_ids.is_empty():
		enemy_ids.append("seapunk")

	var act_info: Dictionary = _act_graph.get("act_info", {})
	var act_num: int = int(act_info.get("act_num", 1))
	var col: int = int(node.get("col", 0))
	var tier: String = str(node.get("tier", "normal"))
	var stage_title: String = "第%d幕·L%d %s" % [act_num, col + 1, str(node.get("title", "遭遇战"))]
	var is_final_boss: bool = (tier == "boss" and RunMapService.get_next_act_id(_current_act_id).is_empty())
	var has_next: bool = not is_final_boss
	# 奖励稀有度阶梯随幕数与精英/Boss 自动成长（Act1→0~1, Act2→2~3, Act3→3~4）
	var reward_stage_rank: int = (act_num - 1) * 2 + (1 if (tier == "elite" or tier == "boss") else 0)
	_combat_view.start_encounter(
		_last_deck_ids,
		enemy_ids,
		_battle_seed_counter,
		_last_hero_title,
		stage_title,
		has_next,
		"进入下一节点" if has_next else "",
		_difficulty_level,
		reward_stage_rank,
		_run_hp,
		_run_max_hp,
		_run_bonuses,
		tier,
		_active_role_id
	)
