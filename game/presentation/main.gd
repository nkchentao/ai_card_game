extends Control

## Phase 1 顶层流程路由器：初始化数据仓库与中文字体，协调选牌与单关战斗两阶段切换。
var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null

var _draft_view: DeckDraftView = null
var _combat_view: CombatView = null

var _last_deck_ids: Array[String] = []
var _last_hero_title: String = "无名旅者"
var _battle_seed_counter: int = 20261202


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_apply_global_chinese_theme()

	_card_db = CardDatabase.new()
	_card_db.load_default_data()

	_enemy_db = EnemyDatabase.new()
	_enemy_db.load_default_data()

	_draft_view = DeckDraftView.new()
	_draft_view.setup(_card_db)
	_draft_view.start_battle_requested.connect(_on_start_battle_requested)
	add_child(_draft_view)

	_combat_view = CombatView.new()
	_combat_view.setup(_card_db, _enemy_db)
	_combat_view.return_to_draft_requested.connect(_on_return_to_draft_requested)
	_combat_view.retry_battle_requested.connect(_on_retry_battle_requested)
	_combat_view.visible = false
	add_child(_combat_view)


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


func _on_start_battle_requested(deck_ids: Array, hero_title: String) -> void:
	_last_deck_ids.clear()
	for cid in deck_ids:
		_last_deck_ids.append(str(cid))
	_last_hero_title = hero_title
	_battle_seed_counter += 1

	_draft_view.visible = false
	_combat_view.visible = true
	_combat_view.start_encounter(_last_deck_ids, ["ironmaw_sentinel"], _battle_seed_counter, _last_hero_title)


func _on_retry_battle_requested() -> void:
	_battle_seed_counter += 1
	_combat_view.start_encounter(_last_deck_ids, ["ironmaw_sentinel"], _battle_seed_counter, _last_hero_title)


func _on_return_to_draft_requested() -> void:
	_combat_view.visible = false
	_draft_view.visible = true
