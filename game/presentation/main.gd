extends Control

## Phase 7.1 双模式总路由器：
## 首页（HomeView）→【标准模式】12 大胜率聚类涌现角色选择（CharacterSelectView）或【套牌模式】全 5 职业自由选牌（DeckDraftView，含 12 角色初始套牌下拉框）
## → 三幕四版分支爬塔地图（RunMapView）→ 战斗（三层聚类 5 选 1 奖励）/ 商店（三层聚类 3+3 上架）/ 营火休息处 → 通关！
var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _synergy_svc: CardSynergyService = null
var _synergy_svc_classic: CardSynergyService = null
var _synergy_svc_mode2: CardSynergyService = null
var _relic_db: RelicDatabase = null
var _relic_db_classic: RelicDatabase = null
var _relic_db_mode2: RelicDatabase = null
var _potion_db: PotionDatabase = null
var _lan_net: LanNetworkService = null
var _sound_mgr: SoundManager = null
var _audio_dock: PanelContainer = null
var _music_toggle_btn: Button = null
var _sfx_toggle_btn: Button = null

var _home_view: HomeView = null
var _char_select_view: CharacterSelectView = null
var _char_select_view_classic: CharacterSelectView = null
var _char_select_view_mode2: CharacterSelectView = null
var _draft_view: DeckDraftView = null
var _coop_lobby_view: CoopLobbyView = null
var _coop_combat_view: CoopCombatView = null
var _map_view: RunMapView = null
var _combat_view: CombatView = null
var _rest_view: RestSiteView = null
var _shop_view: ShopView = null

var _launch_mode: String = "standard" # standard | standard_classic | standard_mode2 | deck | coop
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
var _run_start_deck_ids: Array[String] = []
var _run_start_hero_title: String = "无名旅者"
var _run_start_difficulty: int = 3
var _abandon_confirm_overlay: ColorRect = null
var _abandon_confirm_desc: Label = null
var _effect_result_overlay: EffectResultOverlay = null
var _last_relic_pickup_detail: Dictionary = {}
var _run_hp: int = 80
var _run_max_hp: int = 80
var _run_gold: int = RunMapService.STARTING_GOLD
var _card_remove_cost: int = RunMapService.BASE_CARD_REMOVE_COST
var _run_bonuses: Dictionary = {}
var _run_potions: Array[Dictionary] = []
var _potion_drop_chance: int = PotionDatabase.BASE_DROP_CHANCE
var _stage_start_hp: int = 80
var _stage_start_max_hp: int = 80
var _battle_seed_counter: int = 20261203
var _room_entry_snapshot: Dictionary = {} # 进入当前房间前的完整状态快照（支持全房间重玩与无漏洞回滚）
var _reenterable_node_id: int = -1        # 刚离开但尚未选下一关、仍可从地图返回的商店/休息处/宝箱节点 ID
var _reenterable_kind: String = ""        # "shop" | "rest" | "treasure"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_apply_global_chinese_theme()

	# 初始化全局音频引擎（支持暗黑史诗管弦 BGM 与 25 种战斗 SFX，Web 端自动监听首次交互解锁）
	_sound_mgr = SoundManager.new()
	_sound_mgr.name = "SoundManager"
	add_child(_sound_mgr)

	# 每次启动游戏使用系统时间戳与微秒熵初始化主种子，彻底告别硬编码 20261203 固定剧本
	randomize()
	var unix_ms: int = int(Time.get_unix_time_from_system() * 1000.0)
	var ticks_us: int = Time.get_ticks_usec()
	_battle_seed_counter = absi(hash([unix_ms, ticks_us, randi()])) % 2147483647
	if _battle_seed_counter < 1000:
		_battle_seed_counter += 20261207

	_card_db = CardDatabase.new()
	_card_db.load_default_data()

	_enemy_db = EnemyDatabase.new()
	_enemy_db.load_default_data()

	_synergy_svc = CardSynergyService.new()
	_synergy_svc.load_from_file()

	_synergy_svc_classic = CardSynergyService.new()
	_synergy_svc_classic.load_from_file()
	_synergy_svc_classic.load_classic_roles_override()

	_synergy_svc_mode2 = CardSynergyService.new()
	_synergy_svc_mode2.load_from_file(CardSynergyService.MODE2_CLUSTER_PATH)

	_relic_db = RelicDatabase.new()
	_relic_db.load_default_data()

	_relic_db_classic = RelicDatabase.new()
	_relic_db_classic.load_from_json(RelicDatabase.CLASSIC_PATH)

	_relic_db_mode2 = RelicDatabase.new()
	_relic_db_mode2.load_from_json(RelicDatabase.MODE2_PATH)

	_potion_db = PotionDatabase.new()
	_potion_db.load_default_data()

	_lan_net = LanNetworkService.new()

	_home_view = HomeView.new()
	_home_view.setup(_synergy_svc, _synergy_svc_mode2)
	_home_view.standard_mode_requested.connect(_on_open_standard_mode)
	_home_view.standard_classic_mode_requested.connect(_on_open_standard_classic_mode)
	_home_view.standard_mode2_requested.connect(_on_open_standard_mode2)
	_home_view.deck_mode_requested.connect(_on_open_deck_mode)
	_home_view.coop_mode_requested.connect(_on_open_coop_mode)
	_home_view.visible = true
	add_child(_home_view)

	_coop_lobby_view = CoopLobbyView.new()
	_coop_lobby_view.setup(_card_db, _synergy_svc, _lan_net)
	_coop_lobby_view.back_to_home_requested.connect(_on_return_to_home_requested)
	_coop_lobby_view.coop_run_started.connect(_on_coop_run_started)
	_coop_lobby_view.visible = false
	add_child(_coop_lobby_view)

	_coop_combat_view = CoopCombatView.new()
	_coop_combat_view.setup(_card_db, _enemy_db, _synergy_svc, _lan_net)
	_coop_combat_view.exit_coop_requested.connect(_on_return_to_home_requested)
	_coop_combat_view.visible = false
	add_child(_coop_combat_view)

	_char_select_view = CharacterSelectView.new()
	_char_select_view.mode_badge_text = "标准模式一 · 聚类角色（12职业融合卡池）"
	_char_select_view.setup(_card_db, _synergy_svc, _relic_db)
	_char_select_view.back_to_home_requested.connect(_on_return_to_home_requested)
	_char_select_view.character_confirmed.connect(_on_character_confirmed)
	_char_select_view.visible = false
	add_child(_char_select_view)

	_char_select_view_classic = CharacterSelectView.new()
	_char_select_view_classic.hotspot_key = "char_select_classic"
	_char_select_view_classic.mode_badge_text = "标准模式一 · 原有角色（原版专属职业卡组）"
	_char_select_view_classic.setup(_card_db, _synergy_svc_classic, _relic_db_classic)
	_char_select_view_classic.back_to_home_requested.connect(_on_return_to_home_requested)
	_char_select_view_classic.character_confirmed.connect(_on_character_classic_confirmed)
	_char_select_view_classic.visible = false
	add_child(_char_select_view_classic)

	_char_select_view_mode2 = CharacterSelectView.new()
	_char_select_view_mode2.hotspot_key = "char_select_mode2"
	_char_select_view_mode2.mode_badge_text = "标准模式二 · 原创角色【剑匣剑尊 · 藏锋】（62专属卡 · 四轴联动）"
	_char_select_view_mode2.setup(_card_db, _synergy_svc_mode2, _relic_db_mode2)
	_char_select_view_mode2.back_to_home_requested.connect(_on_return_to_home_requested)
	_char_select_view_mode2.character_confirmed.connect(_on_character_mode2_confirmed)
	_char_select_view_mode2.visible = false
	add_child(_char_select_view_mode2)

	_draft_view = DeckDraftView.new()
	_draft_view.setup(_card_db, _enemy_db, _synergy_svc)
	_draft_view.start_battle_requested.connect(_on_start_battle_requested)
	_draft_view.back_to_home_requested.connect(_on_return_to_home_requested)
	_draft_view.visible = false
	_draft_view.release_pool_cards()
	add_child(_draft_view)

	_combat_view = CombatView.new()
	_combat_view.setup(_card_db, _enemy_db, null, _synergy_svc)
	_combat_view.set_relic_database(_relic_db)
	_combat_view.set_potion_database(_potion_db)
	_combat_view.return_to_draft_requested.connect(_on_return_to_draft_requested)
	_combat_view.retry_battle_requested.connect(_on_retry_battle_requested)
	_combat_view.next_stage_requested.connect(_on_proceed_to_map_requested)
	_combat_view.proceed_to_map_requested.connect(_on_proceed_to_map_requested)
	_combat_view.reward_card_chosen.connect(_on_reward_card_chosen)
	_combat_view.gold_reward_claimed.connect(_on_gold_reward_claimed)
	_combat_view.relic_reward_claimed.connect(_on_relic_reward_claimed)
	_combat_view.potion_reward_claimed.connect(_on_potion_reward_claimed)
	_combat_view.open_map_requested.connect(_on_open_combat_peek_map)
	_combat_view.visible = false
	add_child(_combat_view)

	_rest_view = RestSiteView.new()
	_rest_view.setup(_card_db, _enemy_db)
	_rest_view.rest_completed.connect(_on_rest_completed)
	_rest_view.retry_rest_requested.connect(_on_retry_rest_requested)
	_rest_view.visible = false
	add_child(_rest_view)

	_shop_view = ShopView.new()
	_shop_view.setup(_card_db, _synergy_svc, _enemy_db)
	_shop_view.set_relic_database(_relic_db)
	_shop_view.set_potion_database(_potion_db)
	_shop_view.shop_closed.connect(_on_shop_closed)
	_shop_view.relic_purchased.connect(_on_shop_relic_purchased)
	_shop_view.potion_purchased.connect(_on_shop_potion_purchased)
	_shop_view.card_purchased.connect(_on_shop_card_purchased)
	_shop_view.retry_shop_requested.connect(_on_retry_shop_requested)
	_shop_view.visible = false
	add_child(_shop_view)

	_map_view = RunMapView.new()
	_map_view.setup(_card_db, _enemy_db, _synergy_svc)
	_map_view.set_relic_database(_relic_db)
	_map_view.enter_graph_node_requested.connect(_on_enter_graph_node)
	_map_view.switch_act1_variant_requested.connect(_on_switch_act1_variant)
	_map_view.growth_option_chosen.connect(_on_growth_option_chosen)
	_map_view.treasure_resolved.connect(_on_treasure_resolved)
	_map_view.treasure_relic_chosen.connect(_on_treasure_relic_chosen)
	_map_view.reenter_last_room_requested.connect(_on_reenter_last_room_requested)
	_map_view.return_to_draft_requested.connect(_on_return_to_draft_requested)
	_map_view.close_peek_requested.connect(_on_close_combat_peek_map)
	_map_view.visible = false
	_map_view.z_index = 270
	add_child(_map_view)

	# 全局精巧悬浮音频开关（置于所有页面顶栏下方右缘，不遮挡任何现有按钮）
	_build_audio_control_dock()
	# 全站统一「放弃本局冒险」二次确认弹窗（防误点退出整局）
	_build_abandon_confirm_overlay()
	# 全场景通用「宝物 / 先古赐福」实体卡牌变动与战利品结果展示屏（凌驾于战斗/商店/地图之上）
	_effect_result_overlay = EffectResultOverlay.new()
	_effect_result_overlay.setup(_card_db)
	_effect_result_overlay.z_index = 320
	add_child(_effect_result_overlay)
	SoundManager.bgm("spire_ambient", 0.9)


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
				ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
				ff.oversampling = 3.0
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
	app_theme.default_font_size = 16
	theme = app_theme


func _process(_delta: float) -> void:
	if _lan_net != null:
		_lan_net.poll()


func _hide_all_views() -> void:
	if _home_view != null:
		_home_view.visible = false
	if _char_select_view != null:
		_char_select_view.visible = false
	if _char_select_view_classic != null:
		_char_select_view_classic.visible = false
	if _char_select_view_mode2 != null:
		_char_select_view_mode2.visible = false
	if _coop_lobby_view != null:
		_coop_lobby_view.visible = false
	if _coop_combat_view != null:
		_coop_combat_view.visible = false
	_draft_view.visible = false
	_combat_view.visible = false
	_rest_view.visible = false
	_shop_view.visible = false
	_map_view.visible = false
	if _effect_result_overlay != null:
		_effect_result_overlay.visible = false


func _on_open_coop_mode() -> void:
	SoundManager.sfx("ui_click")
	_launch_mode = "coop"
	_hide_all_views()
	_draft_view.release_pool_cards()
	_coop_lobby_view.visible = true
	SoundManager.bgm("spire_ambient", 0.75)


func _on_coop_run_started(roster: Array[Dictionary], difficulty_level: int, run_seed: int) -> void:
	_launch_mode = "coop"
	_hide_all_views()
	_coop_combat_view.visible = true
	SoundManager.bgm("combat_normal", 0.75)
	_coop_combat_view.start_coop_run(roster, difficulty_level, run_seed)


func _on_open_standard_mode() -> void:
	SoundManager.sfx("ui_click")
	_launch_mode = "standard"
	_hide_all_views()
	_draft_view.release_pool_cards()
	_char_select_view.visible = true
	SoundManager.bgm("spire_ambient", 0.75)


func _on_open_standard_classic_mode() -> void:
	SoundManager.sfx("ui_click")
	_launch_mode = "standard_classic"
	_hide_all_views()
	_draft_view.release_pool_cards()
	_char_select_view_classic.visible = true
	SoundManager.bgm("spire_ambient", 0.75)


func _on_open_standard_mode2() -> void:
	SoundManager.sfx("ui_click")
	_launch_mode = "standard_mode2"
	_hide_all_views()
	_draft_view.release_pool_cards()
	_char_select_view_mode2.visible = true
	SoundManager.bgm("spire_ambient", 0.75)


func _on_open_deck_mode() -> void:
	SoundManager.sfx("ui_click")
	_launch_mode = "deck"
	_active_role_id = ""
	_hide_all_views()
	_draft_view.visible = true
	_draft_view.ensure_pool_built()
	SoundManager.bgm("spire_ambient", 0.75)


func _on_return_to_home_requested() -> void:
	SoundManager.sfx("ui_click")
	_hide_all_views()
	_draft_view.release_pool_cards()
	_home_view.visible = true
	SoundManager.bgm("spire_ambient", 0.75)


func _on_character_confirmed(role_id: String, deck_ids: Array, hero_title: String, difficulty_level: int) -> void:
	_launch_mode = "standard"
	_active_role_id = role_id
	_begin_new_run(deck_ids, hero_title, difficulty_level)


func _on_character_classic_confirmed(role_id: String, deck_ids: Array, hero_title: String, difficulty_level: int) -> void:
	_launch_mode = "standard_classic"
	_active_role_id = role_id
	_begin_new_run(deck_ids, hero_title, difficulty_level)


func _on_character_mode2_confirmed(role_id: String, deck_ids: Array, hero_title: String, difficulty_level: int) -> void:
	_launch_mode = "standard_mode2"
	_active_role_id = role_id
	_begin_new_run(deck_ids, hero_title, difficulty_level)


func _on_start_battle_requested(deck_ids: Array, hero_title: String, _start_stage_idx: int = 0, difficulty_level: int = 3) -> void:
	_launch_mode = "deck"
	_active_role_id = ""
	_begin_new_run(deck_ids, hero_title, difficulty_level)


func _get_active_synergy_svc() -> CardSynergyService:
	if _launch_mode == "standard_classic" and _synergy_svc_classic != null:
		return _synergy_svc_classic
	if _launch_mode == "standard_mode2" and _synergy_svc_mode2 != null:
		return _synergy_svc_mode2
	return _synergy_svc


func _get_active_relic_db() -> RelicDatabase:
	if _launch_mode == "standard_classic" and _relic_db_classic != null:
		return _relic_db_classic
	if _launch_mode == "standard_mode2" and _relic_db_mode2 != null:
		return _relic_db_mode2
	return _relic_db


func _get_active_allowed_pools() -> Array[String]:
	## 模式牌池规则：
	## - 标准模式一（无论「原有角色」还是「聚类角色」）：统一开放《杀戮尖塔 2》五大角色（铁甲/静默/故障/储君/亡灵）全融合卡池，
	##   卡牌奖励、商店、神秘事件变化、宝物赠卡与药水掉落均基于全五角色协同推荐！
	## - 套牌模式（deck）：开放全 12 角色自由构筑；
	## - 标准模式二（standard_mode2）：物理隔离锁定其专属原创套牌池。
	if _launch_mode in ["standard", "standard_classic"]:
		return CardSynergyService.get_standard_mode1_pools(_active_role_id)
	if _launch_mode == "standard_mode2":
		return CardSynergyService.get_allowed_pools_for_mode2_role(_active_role_id)
	if _launch_mode == "deck":
		return CardSynergyService.ALL_PLAYABLE_POOLS.duplicate()
	return CardSynergyService.STS2_FIVE_POOLS.duplicate()


func _begin_new_run(deck_ids: Array, hero_title: String, difficulty_level: int = 3) -> void:
	var active_pools: Array[String] = _get_active_allowed_pools()
	var active_syn: CardSynergyService = _get_active_synergy_svc()
	var active_rdb: RelicDatabase = _get_active_relic_db()
	_combat_view.set_synergy_service(active_syn)
	_shop_view.set_synergy_service(active_syn)
	_map_view.set_synergy_service(active_syn)
	if active_rdb != null:
		_combat_view.set_relic_database(active_rdb)
		_shop_view.set_relic_database(active_rdb)
		_map_view.set_relic_database(active_rdb)
	_combat_view.set_allowed_card_pools(active_pools)
	_shop_view.set_allowed_card_pools(active_pools)
	_map_view.set_allowed_card_pools(active_pools)
	_last_deck_ids.clear()
	for cid in deck_ids:
		_last_deck_ids.append(str(cid))
	_last_hero_title = hero_title
	_difficulty_level = clampi(difficulty_level, 1, 5)
	_run_start_deck_ids = _last_deck_ids.duplicate()
	_run_start_hero_title = _last_hero_title
	_run_start_difficulty = _difficulty_level
	_run_hp = 80
	_run_max_hp = 80
	_run_gold = RunMapService.STARTING_GOLD
	_card_remove_cost = RunMapService.BASE_CARD_REMOVE_COST
	var starter_relics: Array[Dictionary] = []
	if (_launch_mode in ["standard", "standard_classic", "standard_mode2"]) and active_rdb != null and not _active_role_id.is_empty():
		var starter_relic: Dictionary = active_rdb.get_relic_for_role(_active_role_id)
		if not starter_relic.is_empty():
			starter_relics.append(starter_relic)
	_run_potions.clear()
	_potion_drop_chance = PotionDatabase.BASE_DROP_CHANCE
	_run_bonuses = {
		"max_energy": 3,
		"start_strength": 0,
		"start_dexterity": 0,
		"start_ritual": 0,
		"bonus_draw": 0,
		"relics": starter_relics,
		"potions": []
	}
	_stage_start_hp = 80
	_stage_start_max_hp = 80
	_is_run_victory = false
	_current_act_id = "overgrowth"
	if active_syn != null:
		active_syn.reset_run_seen_cards()
	_draft_view.release_pool_cards()
	_init_act_graph(_current_act_id)
	_show_run_map(false)
	# Phase 21.0：完全对齐《杀戮尖塔 2》开局流程——进入第一幕前必遇先古之民【涅奥（复活之母）】三选一赐福！
	_open_ancient_encounter_for_act(1, false, 0)


func _init_act_graph(act_id: String, preserve_last_room_snapshot: bool = false) -> void:
	_current_act_id = act_id
	_battle_seed_counter += 104729
	_act_graph = RunMapService.generate_act_graph(act_id, _enemy_db, _battle_seed_counter)
	var boss_eids: Array[String] = []
	var bn_id: int = int(_act_graph.get("boss_node_id", -1))
	var gn_arr: Array = _act_graph.get("nodes", [])
	if bn_id >= 0 and bn_id < gn_arr.size() and gn_arr[bn_id] is Dictionary:
		for be in (gn_arr[bn_id] as Dictionary).get("enemy_ids", []):
			boss_eids.append(str(be))
	if _combat_view != null:
		_combat_view.set_act_boss_enemy_ids(boss_eids)
	if _shop_view != null:
		_shop_view.set_act_boss_enemy_ids(boss_eids)
	if _rest_view != null:
		_rest_view.set_act_boss_enemy_ids(boss_eids)
	_visited_node_ids.clear()
	_last_cleared_node_id = -1
	_active_node_id = -1
	if not preserve_last_room_snapshot:
		_room_entry_snapshot.clear()
		_reenterable_node_id = -1
		_reenterable_kind = ""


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
		SoundManager.bgm("spire_ambient", 0.85)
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
		_is_run_victory,
		_reenterable_node_id,
		_reenterable_kind
	)


func _get_graph_node(node_id: int) -> Dictionary:
	var nodes: Array = _act_graph.get("nodes", [])
	if node_id >= 0 and node_id < nodes.size():
		return nodes[node_id]
	return {}


func _capture_room_entry_snapshot(node_id: int, kind: String, room_seed: int, title: String = "") -> void:
	_room_entry_snapshot = {
		"node_id": node_id,
		"kind": kind,
		"title": title,
		"deck_ids": _last_deck_ids.duplicate(),
		"hp": _run_hp,
		"max_hp": _run_max_hp,
		"gold": _run_gold,
		"remove_cost": _card_remove_cost,
		"bonuses": _run_bonuses.duplicate(true),
		"potions": _run_potions.duplicate(true),
		"potion_drop_chance": _potion_drop_chance,
		"seen_counts": _get_active_synergy_svc().get_run_seen_snapshot() if _get_active_synergy_svc() != null else {},
		"room_seed": room_seed,
		"act_id": _current_act_id,
		"act_graph": _act_graph.duplicate(true),
		"visited_node_ids": _visited_node_ids.duplicate(),
		"last_cleared_node_id": _last_cleared_node_id,
		"is_run_victory": _is_run_victory
	}


func _restore_room_entry_snapshot() -> void:
	if _room_entry_snapshot.is_empty():
		return
	_last_deck_ids.clear()
	for cid in _room_entry_snapshot.get("deck_ids", []):
		_last_deck_ids.append(str(cid))
	_run_hp = int(_room_entry_snapshot.get("hp", _run_hp))
	_run_max_hp = int(_room_entry_snapshot.get("max_hp", _run_max_hp))
	_run_gold = int(_room_entry_snapshot.get("gold", _run_gold))
	_card_remove_cost = int(_room_entry_snapshot.get("remove_cost", _card_remove_cost))
	var b_snap: Variant = _room_entry_snapshot.get("bonuses", {})
	if b_snap is Dictionary:
		_run_bonuses = (b_snap as Dictionary).duplicate(true)
	_run_potions.clear()
	var p_snap: Variant = _room_entry_snapshot.get("potions", [])
	if p_snap is Array:
		for ps_it in (p_snap as Array):
			if ps_it is Dictionary:
				_run_potions.append((ps_it as Dictionary).duplicate(true))
	_potion_drop_chance = int(_room_entry_snapshot.get("potion_drop_chance", PotionDatabase.BASE_DROP_CHANCE))
	var active_syn_r: CardSynergyService = _get_active_synergy_svc()
	if active_syn_r != null:
		var s_snap: Variant = _room_entry_snapshot.get("seen_counts", {})
		if s_snap is Dictionary:
			active_syn_r.restore_run_seen_counts(s_snap as Dictionary)
	var snap_act: String = str(_room_entry_snapshot.get("act_id", ""))
	if not snap_act.is_empty():
		_current_act_id = snap_act
	var snap_graph: Variant = _room_entry_snapshot.get("act_graph", {})
	if snap_graph is Dictionary and not (snap_graph as Dictionary).is_empty():
		_act_graph = (snap_graph as Dictionary).duplicate(true)
	var snap_vis: Variant = _room_entry_snapshot.get("visited_node_ids", null)
	if snap_vis is Array:
		_visited_node_ids.clear()
		for vid in (snap_vis as Array):
			_visited_node_ids.append(int(vid))
	_last_cleared_node_id = int(_room_entry_snapshot.get("last_cleared_node_id", _last_cleared_node_id))
	_active_node_id = int(_room_entry_snapshot.get("node_id", _active_node_id))
	_is_run_victory = bool(_room_entry_snapshot.get("is_run_victory", false))
	_refresh_hero_title()


func _on_enter_graph_node(node_id: int) -> void:
	var node: Dictionary = _get_graph_node(node_id)
	if node.is_empty():
		_on_return_to_draft_requested()
		return
	# 一旦选择进入下一个新节点，之前房间的返回入口自动关闭
	_reenterable_node_id = -1
	_reenterable_kind = ""
	_active_node_id = node_id
	var kind: String = str(node.get("kind", "combat"))
	var title: String = str(node.get("title", ""))

	if kind == "treasure":
		_battle_seed_counter += 19
		var t_seed: int = _battle_seed_counter * 31 + node_id * 17
		_capture_room_entry_snapshot(node_id, "treasure", t_seed, title)
		_map_view.open_treasure_overlay(55, t_seed)
		return
	if kind == "event":
		_battle_seed_counter += 23
		var e_seed: int = _battle_seed_counter * 37 + node_id * 29
		_capture_room_entry_snapshot(node_id, "event", e_seed, title)
		_open_mystery_event_overlay(e_seed)
		return

	_hide_all_views()
	if kind == "rest":
		_capture_room_entry_snapshot(node_id, "rest", _battle_seed_counter, title)
		# 永恒羽毛：进入休息处每 5 张牌回血 + 壶铃：休息处额外力量
		var owned_rel_r: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
		var feather_per5: int = RelicEffectEngine.get_run_relic_int(owned_rel_r, "rest_enter_heal_per_5_cards")
		if feather_per5 > 0:
			var f_heal: int = int(_last_deck_ids.size() / 5) * feather_per5
			if f_heal > 0:
				_run_hp = mini(_run_max_hp, _run_hp + f_heal)
		var extra_rest_h: int = RelicEffectEngine.get_run_relic_int(owned_rel_r, "rest_extra_heal")
		_rest_view.visible = true
		_rest_view.set_ai_context(int(node.get("floor", 6)), _difficulty_level)
		_rest_view.open_rest_site(title if not title.is_empty() else "营火休息处", _last_deck_ids, _run_hp, _run_max_hp, _run_gold, extra_rest_h, _run_bonuses)
	elif kind == "shop":
		_battle_seed_counter += 3571
		var s_seed: int = _battle_seed_counter * 17 + node_id * 53
		_capture_room_entry_snapshot(node_id, "shop", s_seed, title)
		# 餐券：进入商店回复生命
		var owned_rel_s: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
		var meal_heal: int = RelicEffectEngine.get_run_relic_int(owned_rel_s, "shop_enter_heal")
		if meal_heal > 0:
			_run_hp = mini(_run_max_hp, _run_hp + meal_heal)
		_shop_view.set_owned_potions_count(_run_potions.size())
		_shop_view.visible = true
		_shop_view.open_shop(_last_deck_ids, _run_gold, _run_hp, _run_max_hp, _card_remove_cost, s_seed, _difficulty_level, _active_role_id, owned_rel_s)
	else:
		_battle_seed_counter += 7919
		_stage_start_hp = _run_hp
		_stage_start_max_hp = _run_max_hp
		_capture_room_entry_snapshot(node_id, "combat", _battle_seed_counter, title)
		_combat_view.visible = true
		_launch_combat_for_node(node, _battle_seed_counter)


func _on_rest_completed(new_hp: int, new_deck_ids: Array[String]) -> void:
	SoundManager.sfx("buff_gain")
	# 营火【献祭】最大生命代价与永久开局仪式 +1、【举重】（壶铃最多 3 次）与【微型帐篷】多重收益永久力量结算
	if _rest_view != null:
		var max_hp_delta: int = _rest_view.get_pending_max_hp_delta()
		if max_hp_delta != 0:
			_run_max_hp = maxi(RestSiteView.SACRIFICE_MIN_MAX_HP, _run_max_hp + max_hp_delta)
		var rit_gain: int = _rest_view.get_pending_ritual_gain()
		if rit_gain > 0:
			_run_bonuses["start_ritual"] = int(_run_bonuses.get("start_ritual", 0)) + rit_gain
		var lift_delta: int = _rest_view.get_pending_girya_lift_delta()
		var str_gain: int = _rest_view.get_pending_strength_gain()
		if lift_delta > 0:
			_run_bonuses["_girya_lifts"] = mini(RestSiteView.GIRYA_MAX_LIFTS, int(_run_bonuses.get("_girya_lifts", 0)) + lift_delta)
		if str_gain > 0:
			_run_bonuses["start_strength"] = int(_run_bonuses.get("start_strength", 0)) + str_gain
	_run_hp = clampi(new_hp, 1, _run_max_hp)
	_last_deck_ids = new_deck_ids.duplicate()
	_refresh_hero_title()
	_mark_active_node_cleared()
	_reenterable_node_id = _active_node_id
	_reenterable_kind = "rest"
	_show_run_map(false)


func _on_retry_rest_requested() -> void:
	## 休息处重玩：回滚到进休息处前的血量、卡组与举重进度，让玩家重新选择「休息」、「锻造」或「举重」！
	_restore_room_entry_snapshot()
	_hide_all_views()
	_rest_view.visible = true
	var title: String = str(_room_entry_snapshot.get("title", "营火休息处"))
	var owned_rel_r: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
	var extra_rest_h: int = RelicEffectEngine.get_run_relic_int(owned_rel_r, "rest_extra_heal")
	var retry_nd: Dictionary = _get_graph_node(_active_node_id)
	_rest_view.set_ai_context(int(retry_nd.get("floor", 6)), _difficulty_level)
	_rest_view.open_rest_site(title if not title.is_empty() else "营火休息处", _last_deck_ids, _run_hp, _run_max_hp, _run_gold, extra_rest_h, _run_bonuses)


func _on_shop_closed(new_gold: int, new_hp: int, new_deck_ids: Array[String], remove_used: bool) -> void:
	_run_gold = maxi(0, new_gold)
	_run_hp = clampi(new_hp, 1, _run_max_hp)
	_last_deck_ids = new_deck_ids.duplicate()
	var base_rm_cost: int = int(_room_entry_snapshot.get("remove_cost", _card_remove_cost))
	_card_remove_cost = base_rm_cost + (RunMapService.CARD_REMOVE_STEP_COST if remove_used else 0)
	_refresh_hero_title()
	_mark_active_node_cleared()
	_reenterable_node_id = _active_node_id
	_reenterable_kind = "shop"
	_show_run_map(false)


func _on_retry_shop_requested() -> void:
	## 商店重玩：回滚到进店前的金币、卡组、删牌费与已见账本，并用同一固定种子重开本商店货架重新自由选购！
	_restore_room_entry_snapshot()
	_hide_all_views()
	_shop_view.visible = true
	var s_seed: int = int(_room_entry_snapshot.get("room_seed", _battle_seed_counter * 17))
	var owned_rel_s: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
	_shop_view.set_owned_potions_count(_run_potions.size())
	_shop_view.open_shop(_last_deck_ids, _run_gold, _run_hp, _run_max_hp, _card_remove_cost, s_seed, _difficulty_level, _active_role_id, owned_rel_s)


func _on_shop_potion_purchased(potion_data: Dictionary, cost: int) -> void:
	SoundManager.sfx("relic_trigger")
	_run_gold = maxi(0, _run_gold - cost)
	var owned_rels: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
	var max_slots: int = PotionDatabase.calc_max_potion_slots(owned_rels)
	if _run_potions.size() < max_slots and not potion_data.is_empty():
		_run_potions.append(potion_data.duplicate(true))
	_run_bonuses["potions"] = _run_potions.duplicate(true)


func _on_shop_relic_purchased(relic_data: Dictionary, cost: int) -> void:
	SoundManager.sfx("coin")
	SoundManager.sfx("relic_trigger", 1.0, -1.5)
	_run_gold = maxi(0, _run_gold - cost)
	_grant_relic_to_run(relic_data)
	var owned_rel_s: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
	_shop_view.sync_after_relic_purchase(_run_gold, _run_hp, _run_max_hp, _last_deck_ids, owned_rel_s)
	_show_relic_pickup_result_if_needed(relic_data, _last_relic_pickup_detail, "宝物生效")


func _on_shop_card_purchased(entry_id: String, cost: int) -> void:
	SoundManager.sfx("coin")
	SoundManager.sfx("card_draw")
	_run_gold = maxi(0, _run_gold - cost)
	_apply_card_added_to_run_deck(entry_id)
	var owned_rel_s: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
	_shop_view.sync_after_relic_purchase(_run_gold, _run_hp, _run_max_hp, _last_deck_ids, owned_rel_s)


func _on_treasure_relic_chosen(gold_gain: int, picked_relic: Dictionary) -> void:
	SoundManager.sfx("relic_trigger")
	_restore_room_entry_snapshot()
	_on_gold_reward_claimed(gold_gain)
	_grant_relic_to_run(picked_relic)
	var pickup_det: Dictionary = _last_relic_pickup_detail.duplicate(true)
	_mark_active_node_cleared()
	_reenterable_node_id = _active_node_id
	_reenterable_kind = "treasure"
	_show_run_map(false)
	_show_relic_pickup_result_if_needed(picked_relic, pickup_det, "宝箱秘宝生效")


func _on_treasure_resolved(gold_gain: int, heal_amount: int, max_hp_bonus: int, picked_card_id: String) -> void:
	_restore_room_entry_snapshot()
	_on_gold_reward_claimed(gold_gain)
	if max_hp_bonus > 0:
		_run_max_hp += max_hp_bonus
	if heal_amount > 0:
		_run_hp = mini(_run_max_hp, _run_hp + heal_amount)
	if not picked_card_id.is_empty():
		_on_reward_card_chosen(picked_card_id)
	_mark_active_node_cleared()
	_reenterable_node_id = _active_node_id
	_reenterable_kind = "treasure"
	_show_run_map(false)


func _on_reenter_last_room_requested() -> void:
	## 地图/宝箱/Boss 过幕界面统一【重开】入口：
	## 1) 若当前是在战斗中偷看地图，关闭偷看并直接重开当前战斗；
	## 2) 若存在进入地图前的前一个房间快照（战斗/精英/Boss/商店/休息处/宝箱），无损回滚至进该房前并重新进入该房；
	## 3) 若处于第 1 幕起跑点（尚未进入过任何房间），以当前英雄与配置重开全新第 1 幕地图！
	SoundManager.sfx("ui_click")
	if _combat_view.visible and _map_view.visible:
		_map_view.visible = false
		_combat_view.set_map_peek_open(false)
		_on_retry_battle_requested()
		return
	if not _room_entry_snapshot.is_empty():
		var snap_kind: String = str(_room_entry_snapshot.get("kind", ""))
		if snap_kind == "combat":
			_reenterable_node_id = -1
			_reenterable_kind = ""
			_on_retry_battle_requested()
			return
		elif snap_kind == "shop":
			_reenterable_node_id = -1
			_reenterable_kind = ""
			_on_retry_shop_requested()
			return
		elif snap_kind == "rest":
			_reenterable_node_id = -1
			_reenterable_kind = ""
			_on_retry_rest_requested()
			return
		elif snap_kind == "treasure":
			_reenterable_node_id = -1
			_reenterable_kind = ""
			_restore_room_entry_snapshot()
			var t_seed: int = int(_room_entry_snapshot.get("room_seed", _battle_seed_counter * 31))
			_show_run_map(false)
			_map_view.open_treasure_overlay(55, t_seed)
			return
		elif snap_kind == "event":
			_reenterable_node_id = -1
			_reenterable_kind = ""
			_restore_room_entry_snapshot()
			var e_seed: int = int(_room_entry_snapshot.get("room_seed", _battle_seed_counter * 37))
			_show_run_map(false)
			_open_mystery_event_overlay(e_seed)
			return
	if not _run_start_deck_ids.is_empty():
		_begin_new_run(_run_start_deck_ids, _run_start_hero_title, _run_start_difficulty)


func _on_open_combat_peek_map() -> void:
	_combat_view.set_map_peek_open(true)
	_show_run_map(true)


func _on_close_combat_peek_map() -> void:
	_map_view.visible = false
	_combat_view.set_map_peek_open(false)


func _on_retry_battle_requested() -> void:
	if not _room_entry_snapshot.is_empty() and str(_room_entry_snapshot.get("kind", "")) == "combat":
		_restore_room_entry_snapshot()
	else:
		_run_hp = _stage_start_hp
		_run_max_hp = _stage_start_max_hp
	_hide_all_views()
	_combat_view.visible = true
	var node: Dictionary = _get_graph_node(_active_node_id)
	if not node.is_empty():
		var fixed_seed: int = int(_room_entry_snapshot.get("room_seed", _battle_seed_counter))
		_launch_combat_for_node(node, fixed_seed)


func _grant_relic_to_run(relic_data: Dictionary) -> Array[String]:
	_last_relic_pickup_detail = {}
	if relic_data.is_empty():
		return []
	var relics_arr: Array = []
	if _run_bonuses.get("relics", []) is Array:
		relics_arr = (_run_bonuses.get("relics", []) as Array).duplicate(true)
	var new_id: String = str(relic_data.get("id", ""))
	if new_id != "circlet":
		for r in relics_arr:
			if r is Dictionary and str((r as Dictionary).get("id", "")) == new_id:
				return []
	relics_arr.append(relic_data.duplicate(true))
	_run_bonuses["relics"] = relics_arr

	_battle_seed_counter += 17
	var run_state: Dictionary = {
		"hp": _run_hp,
		"max_hp": _run_max_hp,
		"gold": _run_gold,
		"deck_ids": _last_deck_ids.duplicate(),
		"bonuses": _run_bonuses.duplicate(true)
	}
	var allowed_p: Array[String] = _get_active_allowed_pools()
	var active_rdb: RelicDatabase = _get_active_relic_db()
	if active_rdb == null:
		active_rdb = _relic_db
	var notes: Array[String] = RelicEffectEngine.apply_pickup_effects(
		relic_data,
		run_state,
		_card_db,
		active_rdb,
		SeededRNG.new(_battle_seed_counter),
		allowed_p
	)
	_run_hp = int(run_state.get("hp", _run_hp))
	_run_max_hp = int(run_state.get("max_hp", _run_max_hp))
	_run_gold = int(run_state.get("gold", _run_gold))
	_last_deck_ids.clear()
	for cid in run_state.get("deck_ids", []):
		_last_deck_ids.append(str(cid))
	_run_bonuses = (run_state.get("bonuses", _run_bonuses) as Dictionary).duplicate(true)
	var gained_pots: Array = []
	# Phase 21.0：先古与药水联动宝物拾起自动赠送药水（失物盒 / 炼金箱 / 药瓶皮套）
	if _potion_db != null and not PotionDatabase.has_sozu(_run_bonuses.get("relics", [])):
		var max_p_s: int = PotionDatabase.calc_max_potion_slots(_run_bonuses.get("relics", []))
		if new_id == "lost_coffer" and _run_potions.size() < max_p_s:
			var np0: Dictionary = _potion_db.roll_random_potion(SeededRNG.new(_battle_seed_counter + 7), allowed_p)
			if not np0.is_empty():
				_run_potions.append(np0)
				gained_pots.append(np0.duplicate(true))
				notes.append("获得药水【%s】" % str(np0.get("name", "药水")))
		elif new_id in ["alchemical_coffer", "phial_holster"]:
			var fill_rng := SeededRNG.new(_battle_seed_counter + 13)
			while _run_potions.size() < max_p_s:
				var np: Dictionary = _potion_db.roll_random_potion(fill_rng, allowed_p)
				if np.is_empty():
					break
				_run_potions.append(np)
				gained_pots.append(np.duplicate(true))
			if not gained_pots.is_empty():
				notes.append("自动装满 %d 瓶药水" % gained_pots.size())
	_run_bonuses["potions"] = _run_potions.duplicate(true)

	var pdet_raw: Variant = run_state.get("pickup_detail", {})
	var pdet: Dictionary = (pdet_raw as Dictionary).duplicate(true) if pdet_raw is Dictionary else {}
	if not gained_pots.is_empty():
		var exist_p: Array = pdet.get("gained_potions", [])
		for gp in gained_pots:
			exist_p.append(gp)
		pdet["gained_potions"] = exist_p
	pdet["summary"] = " · ".join(notes) if not notes.is_empty() else str(relic_data.get("description", ""))
	pdet["relic_name"] = str(relic_data.get("name", "宝物"))
	_last_relic_pickup_detail = pdet

	_refresh_hero_title()
	return notes


func _has_visible_pickup_detail(detail: Dictionary) -> bool:
	if detail.is_empty():
		return false
	if not (detail.get("card_changes", []) as Array).is_empty():
		return true
	if not (detail.get("gained_relics", []) as Array).is_empty():
		return true
	if not (detail.get("gained_potions", []) as Array).is_empty():
		return true
	return false


func _show_relic_pickup_result_if_needed(relic_data: Dictionary, detail: Dictionary, title_prefix: String = "宝物生效") -> void:
	if _effect_result_overlay == null or not _has_visible_pickup_detail(detail):
		return
	var rname: String = str(relic_data.get("name", detail.get("relic_name", "宝物")))
	var title_txt: String = "【%s · %s】" % [rname, title_prefix]
	_effect_result_overlay.open_result(title_txt, detail)


func _on_potion_reward_claimed(potion_data: Dictionary) -> void:
	SoundManager.sfx("relic_trigger")
	var owned_rels: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
	var max_slots: int = PotionDatabase.calc_max_potion_slots(owned_rels)
	if _run_potions.size() < max_slots and not potion_data.is_empty():
		_run_potions.append(potion_data.duplicate(true))
	_run_bonuses["potions"] = _run_potions.duplicate(true)


func _on_relic_reward_claimed(relic_data: Dictionary) -> void:
	SoundManager.sfx("relic_trigger")
	# 先同步战后血量，再应用宝物拾起效果（如草莓 +7 最大生命 / 李家华夫饼回满 / 磨刀石随机升 2 攻），并即时刷新顶栏宝物栏
	_run_max_hp = maxi(1, _combat_view.get_player_max_hp())
	_run_hp = clampi(_combat_view.get_player_hp(), 1, _run_max_hp)
	_grant_relic_to_run(relic_data)
	_combat_view.sync_relics_bar(_run_bonuses, _run_hp, _run_max_hp)
	_show_relic_pickup_result_if_needed(relic_data, _last_relic_pickup_detail, "战利品宝物生效")


func _on_gold_reward_claimed(amount: int) -> void:
	var gain: int = maxi(0, amount)
	_run_gold += gain
	if gain > 0:
		SoundManager.sfx("coin")
		var owned_r: Array = _run_bonuses.get("relics", []) if (_run_bonuses.get("relics", []) is Array) else []
		var g_mhp: int = RelicEffectEngine.get_run_relic_int(owned_r, "on_gold_gained_max_hp")
		if g_mhp > 0:
			_run_max_hp += g_mhp
			_run_hp = mini(_run_max_hp, _run_hp + g_mhp)


func _apply_card_added_to_run_deck(entry_id: String) -> void:
	if entry_id.is_empty():
		return
	_last_deck_ids.append(entry_id)
	var run_state: Dictionary = {
		"hp": _run_hp,
		"max_hp": _run_max_hp,
		"gold": _run_gold,
		"deck_ids": _last_deck_ids.duplicate(),
		"bonuses": _run_bonuses.duplicate(true)
	}
	RelicEffectEngine.apply_card_added_relics(entry_id, run_state, true)
	_run_hp = int(run_state.get("hp", _run_hp))
	_run_max_hp = int(run_state.get("max_hp", _run_max_hp))
	_run_gold = int(run_state.get("gold", _run_gold))
	_last_deck_ids.clear()
	for cid in run_state.get("deck_ids", []):
		_last_deck_ids.append(str(cid))
	_run_bonuses = (run_state.get("bonuses", _run_bonuses) as Dictionary).duplicate(true)
	_refresh_hero_title()


func _on_reward_card_chosen(entry_id: String) -> void:
	if not entry_id.is_empty():
		SoundManager.sfx("card_draw")
		if _combat_view != null and _combat_view.visible:
			_run_max_hp = maxi(1, _combat_view.get_player_max_hp())
			_run_hp = clampi(_combat_view.get_player_hp(), 1, _run_max_hp)
		_apply_card_added_to_run_deck(entry_id)
		if _combat_view != null and _combat_view.visible:
			_combat_view.sync_relics_bar(_run_bonuses, _run_hp, _run_max_hp)


func _on_proceed_to_map_requested() -> void:
	# 继承战后剩余血量（普通关不回满！）与药水状态及动态保底掉落率
	_run_max_hp = maxi(1, _combat_view.get_player_max_hp())
	_run_hp = clampi(_combat_view.get_player_hp(), 1, _run_max_hp)
	_run_potions = _combat_view.get_remaining_potions()
	_potion_drop_chance = _combat_view.get_next_potion_drop_chance()
	_run_bonuses["potions"] = _run_potions.duplicate(true)
	var cleared_node: Dictionary = _get_graph_node(_active_node_id)
	var tier: String = str(cleared_node.get("tier", "normal"))
	_mark_active_node_cleared()
	_reenterable_node_id = _active_node_id
	_reenterable_kind = "combat"

	if tier == "boss":
		var next_act: String = RunMapService.get_next_act_id(_current_act_id)
		if next_act.is_empty():
			# 第 3 幕终极 Boss 通关！
			_is_run_victory = true
			_show_run_map(false)
			return
		# Phase 21.0：完全对齐《杀戮尖塔 2》跨幕先古之民降临（Lv.1~2 回满，Lv.3~5 恢复 80% 已损 + 重置药水掉率 40%）
		var heal_amt: int = AncientService.calc_ancient_heal(_run_hp, _run_max_hp, _difficulty_level)
		_run_hp = mini(_run_max_hp, _run_hp + heal_amt)
		_potion_drop_chance = PotionDatabase.BASE_DROP_CHANCE
		var next_act_num: int = 2 if next_act == "hive" else 3
		_show_run_map(false)
		_open_ancient_encounter_for_act(next_act_num, true, heal_amt)
	else:
		# 与《杀戮尖塔》一致：打败普通怪或精英怪直接返回地图选下一关（不弹额外精英成长弹窗）
		_show_run_map(false)


func _open_ancient_encounter_for_act(act_num: int, is_boss_transition: bool, healed_amt: int = 0) -> void:
	var active_rdb: RelicDatabase = _get_active_relic_db()
	if active_rdb == null:
		active_rdb = _relic_db
	var owned_ids: Array[String] = []
	var raw_r: Variant = _run_bonuses.get("relics", [])
	if raw_r is Array:
		for rr in (raw_r as Array):
			if rr is Dictionary:
				owned_ids.append(str((rr as Dictionary).get("id", "")))
	_battle_seed_counter += 41
	var enc: Dictionary = AncientService.roll_ancient_encounter(
		act_num, active_rdb, SeededRNG.new(_battle_seed_counter),
		owned_ids, _last_deck_ids, _card_db
	)
	var anc: Dictionary = enc.get("ancient", {})
	var options: Array[Dictionary] = enc.get("options", [])
	if options.is_empty():
		options = RunMapService.get_boss_blessings()
	# 实时附带先古之民 AI 推荐标识（★ AI强推 / ◆ AI推荐）
	var anc_advs: Array[Dictionary] = DeckDraftAdvisor.evaluate_ancient_choices(
		options, _last_deck_ids, _card_db,
		{"act_num": act_num, "role_id": _active_role_id, "hp": _run_hp, "max_hp": _run_max_hp}
	)
	for ai_i in range(mini(options.size(), anc_advs.size())):
		var t_a: int = int(anc_advs[ai_i].get("tier", 0))
		if t_a == DeckDraftAdvisor.TIER_STRONG:
			options[ai_i]["ai_badge"] = "★ AI强推"
		elif t_a == DeckDraftAdvisor.TIER_MEDIUM:
			options[ai_i]["ai_badge"] = "◆ AI推荐"
	var anc_name: String = str(anc.get("name", "先古之民"))
	var anc_title: String = str(anc.get("title", "远古存在"))
	var greeting: String = str(anc.get("greeting", "挑选一份先古赐福："))
	var header: String = "【第 %d 幕 · 先古之民 · %s（%s）】" % [act_num, anc_name, anc_title]
	var heal_txt: String = ("先古治愈已恢复 +%d 生命（当前 %d/%d）。\n" % [healed_amt, _run_hp, _run_max_hp]) if healed_amt > 0 else ""
	var sub: String = "%s%s\n请从以下 3 项先古赐福中择一启程：" % [heal_txt, greeting]
	_map_view.open_growth_choice_overlay(header, sub, options, is_boss_transition)


func _open_mystery_event_overlay(seed_val: int) -> void:
	var act_num: int = 1 if (_current_act_id == "overgrowth" or _current_act_id == "underdocks") else (2 if _current_act_id == "hive" else 3)
	var ev_rng := SeededRNG.new(seed_val)
	var ev_data: Dictionary = MysteryEventService.roll_event(act_num, ev_rng, _run_hp, _run_max_hp, _run_gold, _last_deck_ids)
	var rs_eval: Dictionary = {
		"hp": _run_hp, "max_hp": _run_max_hp, "gold": _run_gold,
		"deck_ids": _last_deck_ids.duplicate(), "bonuses": _run_bonuses.duplicate(true), "potions": _run_potions.duplicate(true)
	}
	var ev_advs: Array[Dictionary] = MysteryEventService.evaluate_event_options(ev_data, rs_eval, _card_db)
	var opts: Array[Dictionary] = []
	var raw_opts: Array = ev_data.get("options", [])
	for i in range(raw_opts.size()):
		var o: Dictionary = (raw_opts[i] as Dictionary).duplicate(true)
		o["mystery_event"] = true
		o["event_seed"] = seed_val
		o["event_title"] = str(ev_data.get("title", "未知奇遇"))
		if i < ev_advs.size():
			var t_lvl: int = int(ev_advs[i].get("tier", 0))
			if t_lvl == DeckDraftAdvisor.TIER_STRONG:
				o["ai_badge"] = "★ AI强推"
			elif t_lvl == DeckDraftAdvisor.TIER_MEDIUM:
				o["ai_badge"] = "◆ AI推荐"
		opts.append(o)
	var header: String = "【？ 神秘事件 · %s】" % str(ev_data.get("title", "未知奇遇"))
	var sub: String = "%s\n请选择一项行动：" % str(ev_data.get("subtitle", ""))
	_map_view.open_growth_choice_overlay(header, sub, opts, false)


func _on_growth_option_chosen(option: Dictionary, is_boss_transition: bool) -> void:
	SoundManager.sfx("relic_trigger")
	if bool(option.get("mystery_event", false)):
		var e_seed: int = int(option.get("event_seed", _battle_seed_counter * 37))
		var pick_spec: Dictionary = MysteryEventService.get_option_card_pick_spec(option, _last_deck_ids, _card_db)
		if bool(pick_spec.get("needs_pick", false)):
			var elig_arr: Array[int] = []
			for ei in pick_spec.get("eligible_indices", []):
				elig_arr.append(int(ei))
			var ai_pick_i: int = int(pick_spec.get("ai_pick_idx", -1))
			var cap_opt: Dictionary = option.duplicate(true)
			_map_view.open_event_card_picker(
				str(pick_spec.get("title", "选择一张牌")),
				str(pick_spec.get("subtitle", "")),
				_last_deck_ids,
				elig_arr,
				ai_pick_i,
				func(chosen_idx: int) -> void: _finalize_mystery_event_option(cap_opt, e_seed, chosen_idx),
				func() -> void: _open_mystery_event_overlay(e_seed)
			)
			return
		_finalize_mystery_event_option(option, e_seed, -1)
		return
	var relic_opt: Variant = option.get("relic", null)
	var picked_anc_relic: Dictionary = {}
	var anc_pickup_det: Dictionary = {}
	if relic_opt is Dictionary and not (relic_opt as Dictionary).is_empty():
		picked_anc_relic = (relic_opt as Dictionary).duplicate(true)
		_grant_relic_to_run(picked_anc_relic)
		anc_pickup_det = _last_relic_pickup_detail.duplicate(true)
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
			# 保留刚刚打完的上一幕 Boss 房快照，进入新幕地图后在选第一个节点前点【重开】仍可退回上一幕 Boss 战重打！
			_init_act_graph(next_act, true)
	_show_run_map(false)
	if not picked_anc_relic.is_empty():
		_show_relic_pickup_result_if_needed(picked_anc_relic, anc_pickup_det, "先古赐福生效")


func _mark_active_node_cleared() -> void:
	if _active_node_id >= 0:
		if not _visited_node_ids.has(_active_node_id):
			_visited_node_ids.append(_active_node_id)
		_last_cleared_node_id = _active_node_id


func _finalize_mystery_event_option(option: Dictionary, e_seed: int, chosen_deck_idx: int) -> void:
	var rs: Dictionary = {
		"hp": _run_hp, "max_hp": _run_max_hp, "gold": _run_gold,
		"deck_ids": _last_deck_ids.duplicate(), "bonuses": _run_bonuses.duplicate(true), "potions": _run_potions.duplicate(true)
	}
	var active_rdb: RelicDatabase = _get_active_relic_db()
	if active_rdb == null:
		active_rdb = _relic_db
	var detail: Dictionary = MysteryEventService.apply_event_option_detailed(
		option, rs, _card_db, active_rdb, _potion_db,
		SeededRNG.new(e_seed + 13), _get_active_allowed_pools(), chosen_deck_idx
	)
	_run_hp = int(rs["hp"])
	_run_max_hp = int(rs["max_hp"])
	_run_gold = int(rs["gold"])
	_last_deck_ids.clear()
	for cid in rs.get("deck_ids", []):
		_last_deck_ids.append(str(cid))
	_run_bonuses = (rs["bonuses"] as Dictionary).duplicate(true)
	_run_potions.clear()
	for pp in rs.get("potions", []):
		if pp is Dictionary:
			_run_potions.append((pp as Dictionary).duplicate(true))
	_run_bonuses["potions"] = _run_potions.duplicate(true)
	_refresh_hero_title()
	_mark_active_node_cleared()
	_reenterable_node_id = _active_node_id
	_reenterable_kind = "event"
	_show_run_map(false)
	var ev_title: String = str(option.get("event_title", "神秘事件"))
	_map_view.open_event_result_overlay(ev_title, detail)


func _on_return_to_draft_requested() -> void:
	## 任何进行中的整局冒险（战斗/地图/商店/休息处，未三幕通关）点击退出/放弃必须弹出二次确认，彻底杜绝误点丢进度！
	SoundManager.sfx("ui_click")
	var in_active_run: bool = (_combat_view.visible or _map_view.visible or _shop_view.visible or _rest_view.visible)
	if in_active_run and not _is_run_victory and _abandon_confirm_overlay != null:
		_open_abandon_confirm_overlay()
		return
	_execute_abandon_to_draft()


func _execute_abandon_to_draft() -> void:
	if _abandon_confirm_overlay != null:
		_abandon_confirm_overlay.visible = false
	_hide_all_views()
	if _launch_mode == "standard":
		_draft_view.release_pool_cards()
		_char_select_view.visible = true
	elif _launch_mode == "standard_classic":
		_draft_view.release_pool_cards()
		_char_select_view_classic.visible = true
	elif _launch_mode == "standard_mode2":
		_draft_view.release_pool_cards()
		_char_select_view_mode2.visible = true
	else:
		_draft_view.visible = true
		_draft_view.ensure_pool_built()
	SoundManager.bgm("spire_ambient", 0.75)


func _build_abandon_confirm_overlay() -> void:
	_abandon_confirm_overlay = ColorRect.new()
	_abandon_confirm_overlay.name = "AbandonConfirmOverlay"
	_abandon_confirm_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_abandon_confirm_overlay.color = Color(0.02, 0.03, 0.06, 0.84)
	_abandon_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_abandon_confirm_overlay.visible = false
	_abandon_confirm_overlay.z_index = 460
	add_child(_abandon_confirm_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_abandon_confirm_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(460, 236)
	var c_st := StyleBoxFlat.new()
	c_st.bg_color = Color(0.09, 0.11, 0.16, 0.98)
	c_st.border_color = Color("#f59e0b")
	c_st.set_border_width_all(2)
	c_st.set_corner_radius_all(14)
	c_st.content_margin_left = 28
	c_st.content_margin_right = 28
	c_st.content_margin_top = 24
	c_st.content_margin_bottom = 24
	c_st.shadow_color = Color(0, 0, 0, 0.65)
	c_st.shadow_size = 16
	card.add_theme_stylebox_override("panel", c_st)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	card.add_child(vb)

	var title := Label.new()
	title.text = "确认放弃本局冒险？"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#fde047"))
	vb.add_child(title)

	_abandon_confirm_desc = Label.new()
	_abandon_confirm_desc.text = "退出后将放弃当前整局进度与已构筑卡组，返回角色选择界面。\n若只想重新挑战当前或上一房间，可取消后点击【重开】。"
	_abandon_confirm_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_abandon_confirm_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_abandon_confirm_desc.add_theme_font_size_override("font_size", 15)
	_abandon_confirm_desc.add_theme_color_override("font_color", Color("#e2e8f0"))
	vb.add_child(_abandon_confirm_desc)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 28)
	vb.add_child(btn_row)

	# 遵循全站规范：左取消（继续冒险），右确认（放弃本局）
	var cancel_btn := Button.new()
	cancel_btn.text = "取消"
	cancel_btn.custom_minimum_size = Vector2(152, 46)
	cancel_btn.add_theme_font_size_override("font_size", 17)
	cancel_btn.add_theme_color_override("font_color", Color("#fef9c3"))
	var ca_st := StyleBoxFlat.new()
	ca_st.bg_color = Color("#166534")
	ca_st.border_color = Color("#86efac")
	ca_st.set_border_width_all(2)
	ca_st.set_corner_radius_all(10)
	var ca_h := ca_st.duplicate() as StyleBoxFlat
	ca_h.bg_color = Color("#15803d")
	cancel_btn.add_theme_stylebox_override("normal", ca_st)
	cancel_btn.add_theme_stylebox_override("hover", ca_h)
	cancel_btn.add_theme_stylebox_override("pressed", ca_h)
	cancel_btn.pressed.connect(cancel_abandon_run)
	btn_row.add_child(cancel_btn)

	var confirm_btn := Button.new()
	confirm_btn.text = "确认放弃"
	confirm_btn.custom_minimum_size = Vector2(152, 46)
	confirm_btn.add_theme_font_size_override("font_size", 17)
	confirm_btn.add_theme_color_override("font_color", Color("#ffffff"))
	var cf_st := StyleBoxFlat.new()
	cf_st.bg_color = Color("#991b1b")
	cf_st.border_color = Color("#fca5a5")
	cf_st.set_border_width_all(2)
	cf_st.set_corner_radius_all(10)
	var cf_h := cf_st.duplicate() as StyleBoxFlat
	cf_h.bg_color = Color("#b91c1c")
	confirm_btn.add_theme_stylebox_override("normal", cf_st)
	confirm_btn.add_theme_stylebox_override("hover", cf_h)
	confirm_btn.add_theme_stylebox_override("pressed", cf_h)
	confirm_btn.pressed.connect(confirm_abandon_run)
	btn_row.add_child(confirm_btn)


func _open_abandon_confirm_overlay() -> void:
	if _abandon_confirm_overlay == null:
		_execute_abandon_to_draft()
		return
	move_child(_abandon_confirm_overlay, get_child_count() - 1)
	_abandon_confirm_overlay.visible = true


func is_abandon_confirm_visible() -> bool:
	return _abandon_confirm_overlay != null and _abandon_confirm_overlay.visible


func cancel_abandon_run() -> void:
	SoundManager.sfx("ui_click")
	if _abandon_confirm_overlay != null:
		_abandon_confirm_overlay.visible = false


func confirm_abandon_run() -> void:
	SoundManager.sfx("ui_click")
	_execute_abandon_to_draft()


func _refresh_hero_title() -> void:
	var active_syn_t: CardSynergyService = _get_active_synergy_svc()
	if (_launch_mode in ["standard", "standard_classic", "standard_mode2"]) and not _active_role_id.is_empty() and active_syn_t != null:
		var role: Dictionary = active_syn_t.get_role(_active_role_id)
		var rname: String = str(role.get("name", ""))
		if not rname.is_empty():
			_last_hero_title = rname
			return
	var profile: BuildProfile = BuildProfile.analyze(_last_deck_ids, _card_db)
	_last_hero_title = profile.identity_title


func _launch_combat_for_node(node: Dictionary, override_seed: int = -1) -> void:
	var use_seed: int = override_seed
	if use_seed < 0:
		_battle_seed_counter += 1
		use_seed = _battle_seed_counter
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
	SoundManager.bgm("combat_boss" if (tier == "elite" or tier == "boss") else "combat_normal", 0.75)
	_run_bonuses["potions"] = _run_potions.duplicate(true)
	_combat_view.set_potion_drop_chance(_potion_drop_chance)
	_combat_view.start_encounter(
		_last_deck_ids,
		enemy_ids,
		use_seed,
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


func _build_audio_control_dock() -> void:
	_audio_dock = PanelContainer.new()
	_audio_dock.name = "AudioControlDock"
	_audio_dock.anchor_left = 1.0
	_audio_dock.anchor_right = 1.0
	_audio_dock.anchor_top = 0.0
	_audio_dock.anchor_bottom = 0.0
	_audio_dock.offset_left = -168.0
	_audio_dock.offset_right = -12.0
	_audio_dock.offset_top = 56.0
	_audio_dock.offset_bottom = 86.0
	_audio_dock.z_index = 400
	var dock_st := StyleBoxFlat.new()
	dock_st.bg_color = Color(0.06, 0.09, 0.14, 0.84)
	dock_st.border_color = Color(0.71, 0.54, 0.22, 0.82)
	dock_st.set_border_width_all(1)
	dock_st.set_corner_radius_all(14)
	dock_st.content_margin_left = 6
	dock_st.content_margin_right = 6
	dock_st.content_margin_top = 2
	dock_st.content_margin_bottom = 2
	_audio_dock.add_theme_stylebox_override("panel", dock_st)
	add_child(_audio_dock)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	_audio_dock.add_child(row)

	_music_toggle_btn = _make_audio_pill_btn("● 音乐")
	_music_toggle_btn.pressed.connect(_on_toggle_music_pressed)
	row.add_child(_music_toggle_btn)

	_sfx_toggle_btn = _make_audio_pill_btn("● 音效")
	_sfx_toggle_btn.pressed.connect(_on_toggle_sfx_pressed)
	row.add_child(_sfx_toggle_btn)

	_refresh_audio_dock_visuals()


func _make_audio_pill_btn(label_text: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(66, 24)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 12)
	return btn


func _on_toggle_music_pressed() -> void:
	var next_state: bool = not SoundManager.is_music_enabled()
	SoundManager.set_music_enabled(next_state)
	SoundManager.sfx("ui_click")
	_refresh_audio_dock_visuals()


func _on_toggle_sfx_pressed() -> void:
	var next_state: bool = not SoundManager.is_sfx_enabled()
	SoundManager.set_sfx_enabled(next_state)
	if next_state:
		SoundManager.sfx("ui_click")
	_refresh_audio_dock_visuals()


func _refresh_audio_dock_visuals() -> void:
	var m_on: bool = SoundManager.is_music_enabled()
	var s_on: bool = SoundManager.is_sfx_enabled()
	if _music_toggle_btn != null:
		_music_toggle_btn.text = "● 音乐" if m_on else "○ 音乐"
		_style_audio_pill_btn(_music_toggle_btn, m_on)
	if _sfx_toggle_btn != null:
		_sfx_toggle_btn.text = "● 音效" if s_on else "○ 音效"
		_style_audio_pill_btn(_sfx_toggle_btn, s_on)


func _style_audio_pill_btn(btn: Button, active: bool) -> void:
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.16, 0.22, 0.30, 0.92) if active else Color(0.10, 0.12, 0.16, 0.72)
	st.border_color = Color("#eab308") if active else Color(0.42, 0.46, 0.54, 0.55)
	st.set_border_width_all(1)
	st.set_corner_radius_all(10)
	st.content_margin_left = 6
	st.content_margin_right = 6
	st.content_margin_top = 1
	st.content_margin_bottom = 1
	btn.add_theme_stylebox_override("normal", st)
	var st_h := st.duplicate() as StyleBoxFlat
	st_h.bg_color = st.bg_color.lightened(0.14)
	btn.add_theme_stylebox_override("hover", st_h)
	btn.add_theme_stylebox_override("pressed", st_h)
	btn.add_theme_color_override("font_color", Color("#fef08a") if active else Color("#94a3b8"))
