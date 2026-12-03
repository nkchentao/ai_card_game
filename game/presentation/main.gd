extends Control

## Phase 3.2 顶层三阶段流程路由器：
## 自由选牌（DeckDraftView）→ 单线尖塔地图（RunMapView）→ 战斗与《杀戮尖塔》两段式战利品/选牌（CombatView）→ 回到地图推进下一关！
var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null

var _draft_view: DeckDraftView = null
var _map_view: RunMapView = null
var _combat_view: CombatView = null

var _last_deck_ids: Array[String] = []
var _last_hero_title: String = "无名旅者"
var _current_stage_index: int = 0
var _cleared_stage_count: int = 0
var _difficulty_level: int = 3
var _run_hp: int = 80
var _run_max_hp: int = 80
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
	_combat_view.open_map_requested.connect(_on_open_combat_peek_map)
	_combat_view.visible = false
	add_child(_combat_view)

	_map_view = RunMapView.new()
	_map_view.setup(_card_db, _enemy_db)
	_map_view.enter_stage_requested.connect(_on_enter_stage_from_map)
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


func _on_start_battle_requested(deck_ids: Array, hero_title: String, start_stage_idx: int = 0, difficulty_level: int = 3) -> void:
	_last_deck_ids.clear()
	for cid in deck_ids:
		_last_deck_ids.append(str(cid))
	_last_hero_title = hero_title
	var total: int = _enemy_db.get_encounters().size()
	_current_stage_index = clampi(start_stage_idx, 0, maxi(0, total - 1))
	_cleared_stage_count = _current_stage_index
	_difficulty_level = clampi(difficulty_level, 1, 5)
	_run_hp = 80
	_run_max_hp = 80
	_stage_start_hp = 80
	_stage_start_max_hp = 80

	# 与《杀戮尖塔》一致：选完卡组先呈现单线爬塔地图，点击第 1 关高亮节点进入首场战斗
	_draft_view.visible = false
	_combat_view.visible = false
	_map_view.visible = true
	_map_view.show_map(_last_deck_ids, _last_hero_title, _difficulty_level, _current_stage_index, _cleared_stage_count, false, _run_hp, _run_max_hp)


func _on_enter_stage_from_map(stage_idx: int) -> void:
	var total: int = _enemy_db.get_encounters().size()
	if stage_idx < 0 or stage_idx >= total:
		_on_return_to_draft_requested()
		return
	_current_stage_index = stage_idx
	_stage_start_hp = _run_hp
	_stage_start_max_hp = _run_max_hp
	_map_view.visible = false
	_draft_view.visible = false
	_combat_view.visible = true
	_launch_current_stage()


func _on_open_combat_peek_map() -> void:
	_combat_view.set_map_peek_open(true)
	_map_view.visible = true
	_map_view.show_map(_last_deck_ids, _last_hero_title, _difficulty_level, _current_stage_index, _cleared_stage_count, true, _combat_view.get_player_hp(), _combat_view.get_player_max_hp())


func _on_close_combat_peek_map() -> void:
	_map_view.visible = false
	_combat_view.set_map_peek_open(false)


func _on_retry_battle_requested() -> void:
	# 重打本关恢复进入本关时的血量（不作弊回满血，也不 0 血开局）
	_run_hp = _stage_start_hp
	_run_max_hp = _stage_start_max_hp
	_map_view.visible = false
	_combat_view.visible = true
	_launch_current_stage()


func _on_reward_card_chosen(entry_id: String) -> void:
	## 领取奖励卡牌仅将新牌收入持久化卡组并更新英雄称号，留在战利品界面由玩家决定何时点【前进】进入地图
	if not entry_id.is_empty():
		_last_deck_ids.append(entry_id)
		var profile: BuildProfile = BuildProfile.analyze(_last_deck_ids, _card_db)
		_last_hero_title = profile.identity_title


func _on_proceed_to_map_requested() -> void:
	## 玩家在战利品页面点击【前进（进入地图）→】后，继承战后剩余血量（每关不回满！）并推进地图
	_run_max_hp = maxi(1, _combat_view.get_player_max_hp())
	_run_hp = clampi(_combat_view.get_player_hp(), 1, _run_max_hp)
	var total: int = _enemy_db.get_encounters().size()
	_cleared_stage_count = maxi(_cleared_stage_count, mini(total, _current_stage_index + 1))
	_current_stage_index = mini(total, _current_stage_index + 1)
	_combat_view.visible = false
	_draft_view.visible = false
	_map_view.visible = true
	_map_view.show_map(_last_deck_ids, _last_hero_title, _difficulty_level, _current_stage_index, _cleared_stage_count, false, _run_hp, _run_max_hp)


func _on_return_to_draft_requested() -> void:
	_combat_view.visible = false
	_map_view.visible = false
	_draft_view.visible = true


func _launch_current_stage() -> void:
	_battle_seed_counter += 1
	var encs: Array[Dictionary] = _enemy_db.get_encounters()
	if encs.is_empty():
		_combat_view.start_encounter(_last_deck_ids, ["seapunk"], _battle_seed_counter, _last_hero_title, "第 1 关 · 海洋混混", false, "", _difficulty_level, 0, _run_hp, _run_max_hp)
		return
	var enc: Dictionary = encs[_current_stage_index]
	var enemy_ids: Array[String] = _enemy_db.get_encounter_enemy_ids(_current_stage_index)
	var stage_title: String = str(enc.get("title", "第 %d 关" % (_current_stage_index + 1)))
	var has_next: bool = (_current_stage_index + 1 < encs.size())
	var next_title: String = str(encs[_current_stage_index + 1].get("title", "")) if has_next else ""
	_combat_view.start_encounter(_last_deck_ids, enemy_ids, _battle_seed_counter, _last_hero_title, stage_title, has_next, next_title, _difficulty_level, _current_stage_index, _run_hp, _run_max_hp)
