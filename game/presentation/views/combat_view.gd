class_name CombatView
extends Control

## Phase 1.2 单关战斗表现层：
## 全屏支持 + 通透战场 + UnitStageCard 舞台动画/矢量状态与意图图标 + CombatVFXLayer 斩击/护盾/破盾碎裂/屏震 + 半弧形手牌双模出牌。
signal return_to_draft_requested()
signal retry_battle_requested()
signal next_stage_requested()
signal reward_card_chosen(entry_id: String)
signal gold_reward_claimed(amount: int)
signal relic_reward_claimed(relic_data: Dictionary)
signal potion_reward_claimed(potion_data: Dictionary)
signal proceed_to_map_requested()
signal open_map_requested()

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _vfx_db: VfxDatabase = null
var _synergy_svc: CardSynergyService = null
var _relic_db: RelicDatabase = null
var _potion_db: PotionDatabase = null
var _potion_drop_chance_in: int = PotionDatabase.BASE_DROP_CHANCE
var _potion_drop_chance_out: int = PotionDatabase.BASE_DROP_CHANCE
var _potion_reward_item: Dictionary = {}
var _potion_reward_claimed: bool = true
var _potions_bar: HBoxContainer = null
var _controller: CombatController = null
var _deck_ids_snapshot: Array[String] = []
var _active_role_id: String = ""
var _hero_combat_style: String = "melee_cleave"
var _hero_theme_color: Color = Color("#d97706")

const ROLE_BATTLE_VISUALS: Dictionary = {
	# 老 6 位经典涌现角色（复用精修无脸面具全身战斗立绘：key_mode 0=绿幕 / 1=品红幕）
	"cinder_breaker": {"sprite": "res://assets/art/heroes/battle_raine.jpg", "fallback_svg": "res://assets/art/heroes/battle_raine.svg", "key_mode": 0, "style": "melee_cleave", "color": "#f97316"},
	"plague_alchemist": {"sprite": "res://assets/art/heroes/battle_morpheus.jpg", "fallback_svg": "res://assets/art/heroes/battle_morpheus.svg", "key_mode": 1, "style": "ranged_poison", "color": "#22c55e"},
	"serpent_reaper": {"sprite": "res://assets/art/heroes/battle_rinya.jpg", "fallback_svg": "res://assets/art/heroes/battle_rinya.svg", "key_mode": 0, "style": "ranged_dagger", "color": "#a855f7"},
	"aegis_phantom": {"sprite": "res://assets/art/heroes/battle_cangqiong.jpg", "fallback_svg": "res://assets/art/heroes/battle_cangqiong.svg", "key_mode": 0, "style": "ranged_dagger", "color": "#38bdf8"},
	"inferno_warden": {"sprite": "res://assets/art/heroes/battle_asura.jpg", "fallback_svg": "res://assets/art/heroes/battle_asura.svg", "key_mode": 0, "style": "melee_heavy", "color": "#ef4444"},
	"demon_blademaster": {"sprite": "res://assets/art/heroes/battle_setsuna.jpg", "fallback_svg": "res://assets/art/heroes/battle_setsuna.svg", "key_mode": 0, "style": "melee_slash", "color": "#06b6d4"},
	# 新 6 位全职业融合涌现角色（全新手绘纯黑底全身战斗立绘：key_mode 2=纯黑底软抠图）
	"sovereign_smith": {"sprite": "res://assets/art/heroes/battle_augustus.jpg", "fallback_svg": "res://assets/art/heroes/battle_raine.svg", "key_mode": 2, "style": "melee_cleave", "color": "#f59e0b"},
	"frost_automaton": {"sprite": "res://assets/art/heroes/battle_zero.jpg", "fallback_svg": "res://assets/art/heroes/battle_cangqiong.svg", "key_mode": 2, "style": "ranged_arcane", "color": "#0ea5e9"},
	"doom_harbinger": {"sprite": "res://assets/art/heroes/battle_mora.jpg", "fallback_svg": "res://assets/art/heroes/battle_rinya.svg", "key_mode": 2, "style": "ranged_arcane", "color": "#9333ea"},
	"astral_conjurer": {"sprite": "res://assets/art/heroes/battle_selene.jpg", "fallback_svg": "res://assets/art/heroes/battle_cangqiong.svg", "key_mode": 2, "style": "ranged_arcane", "color": "#eab308"},
	"star_nomad": {"sprite": "res://assets/art/heroes/battle_lyra.jpg", "fallback_svg": "res://assets/art/heroes/battle_setsuna.svg", "key_mode": 2, "style": "melee_slash", "color": "#ec4899"},
	"ashen_lich": {"sprite": "res://assets/art/heroes/battle_viktor.jpg", "fallback_svg": "res://assets/art/heroes/battle_morpheus.svg", "key_mode": 2, "style": "ranged_poison", "color": "#10b981"},
	# 历史别名兼容
	"shadow_blade": {"sprite": "res://assets/art/heroes/battle_setsuna.jpg", "fallback_svg": "res://assets/art/heroes/battle_setsuna.svg", "key_mode": 0, "style": "melee_slash", "color": "#06b6d4"},
	# 标准模式二 10 位全新原创涌现角色（透明底高精暗黑奇幻矢量全身战斗立绘）
	"m2_role_01": {"sprite": "res://assets/art/heroes_mode2/battle_m2_01.svg", "fallback_svg": "res://assets/art/heroes/battle_cangqiong.svg", "key_mode": 0, "style": "ranged_arcane", "color": "#38bdf8"},
	"m2_role_02": {"sprite": "res://assets/art/heroes_mode2/battle_m2_02.svg", "fallback_svg": "res://assets/art/heroes/battle_raine.svg", "key_mode": 0, "style": "melee_heavy", "color": "#fb923c"},
	"m2_role_03": {"sprite": "res://assets/art/heroes_mode2/battle_m2_03.svg", "fallback_svg": "res://assets/art/heroes/battle_rinya.svg", "key_mode": 0, "style": "ranged_dagger", "color": "#c084fc"},
	"m2_role_04": {"sprite": "res://assets/art/heroes_mode2/battle_m2_04.svg", "fallback_svg": "res://assets/art/heroes/battle_morpheus.svg", "key_mode": 0, "style": "ranged_arcane", "color": "#10b981"},
	"m2_role_05": {"sprite": "res://assets/art/heroes_mode2/battle_m2_05.svg", "fallback_svg": "res://assets/art/heroes/battle_cangqiong.svg", "key_mode": 0, "style": "ranged_arcane", "color": "#60a5fa"},
	"m2_role_06": {"sprite": "res://assets/art/heroes_mode2/battle_m2_06.svg", "fallback_svg": "res://assets/art/heroes/battle_asura.svg", "key_mode": 0, "style": "melee_slash", "color": "#f43f5e"},
	"m2_role_07": {"sprite": "res://assets/art/heroes_mode2/battle_m2_07.svg", "fallback_svg": "res://assets/art/heroes/battle_raine.svg", "key_mode": 0, "style": "melee_heavy", "color": "#fb923c"},
	"m2_role_08": {"sprite": "res://assets/art/heroes_mode2/battle_m2_08.svg", "fallback_svg": "res://assets/art/heroes/battle_morpheus.svg", "key_mode": 0, "style": "ranged_poison", "color": "#10b981"},
	"m2_role_09": {"sprite": "res://assets/art/heroes_mode2/battle_m2_09.svg", "fallback_svg": "res://assets/art/heroes/battle_setsuna.svg", "key_mode": 0, "style": "ranged_dagger", "color": "#14b8a6"},
	"m2_role_10": {"sprite": "res://assets/art/heroes_mode2/battle_m2_10.svg", "fallback_svg": "res://assets/art/heroes/battle_cangqiong.svg", "key_mode": 0, "style": "ranged_arcane", "color": "#eab308"},
	# 标准模式二 · 全新单精品原创角色【剑匣剑尊 · 藏锋】
	"m2_role_swordbox": {"sprite": "res://assets/art/heroes_mode2/battle_m2_swordbox.svg", "fallback_svg": "res://assets/art/heroes/battle_setsuna.svg", "key_mode": 0, "style": "melee_slash", "color": "#2dd4bf"},
	# 标准模式一 · 12 位原有职业角色（全部统一走单张高完成度鲜亮静态手绘立绘 + 通用程序化战斗控制器）
	"classic_ironclad": {"sprite": "res://assets/characters/classic_ironclad.jpg", "fallback_svg": "res://assets/art/heroes_classic/battle_classic_ironclad.svg", "key_mode": 3, "style": "melee_cleave", "color": "#ef4444"},
	"classic_silent": {"sprite": "res://assets/art/heroes_classic/battle_classic_silent.svg", "fallback_svg": "res://assets/art/heroes/battle_rinya.svg", "key_mode": 0, "style": "ranged_dagger", "color": "#22c55e"},
	"classic_defect": {"sprite": "res://assets/art/heroes_classic/battle_classic_defect.svg", "fallback_svg": "res://assets/art/heroes/battle_cangqiong.svg", "key_mode": 0, "style": "ranged_arcane", "color": "#38bdf8"},
	"classic_regent": {"sprite": "res://assets/art/heroes_classic/battle_classic_regent.svg", "fallback_svg": "res://assets/art/heroes/battle_raine.svg", "key_mode": 0, "style": "melee_cleave", "color": "#f59e0b"},
	"classic_necrobinder": {"sprite": "res://assets/art/heroes_classic/battle_classic_necrobinder.svg", "fallback_svg": "res://assets/art/heroes/battle_morpheus.svg", "key_mode": 0, "style": "ranged_arcane", "color": "#a855f7"},
	"classic_fool": {"sprite": "res://assets/art/heroes_classic/battle_classic_fool.svg", "fallback_svg": "res://assets/art/heroes/battle_setsuna.svg", "key_mode": 0, "style": "ranged_dagger", "color": "#34d399"},
	"classic_cultist": {"sprite": "res://assets/art/heroes_classic/battle_classic_cultist.svg", "fallback_svg": "res://assets/art/heroes/battle_morpheus.svg", "key_mode": 0, "style": "melee_slash", "color": "#e879f9"},
	"classic_engineer": {"sprite": "res://assets/art/heroes_classic/battle_classic_engineer.svg", "fallback_svg": "res://assets/art/heroes/battle_raine.svg", "key_mode": 0, "style": "melee_heavy", "color": "#fb923c"},
	"classic_runesmith": {"sprite": "res://assets/art/heroes_classic/battle_classic_runesmith.svg", "fallback_svg": "res://assets/art/heroes/battle_raine.svg", "key_mode": 0, "style": "melee_heavy", "color": "#facc15"},
	"classic_gambler": {"sprite": "res://assets/art/heroes_classic/battle_classic_gambler.svg", "fallback_svg": "res://assets/art/heroes/battle_rinya.svg", "key_mode": 0, "style": "ranged_dagger", "color": "#f43f5e"},
	"classic_prophet": {"sprite": "res://assets/art/heroes_classic/battle_classic_prophet.svg", "fallback_svg": "res://assets/art/heroes/battle_cangqiong.svg", "key_mode": 0, "style": "ranged_arcane", "color": "#818cf8"},
	"classic_geowalker": {"sprite": "res://assets/art/heroes_classic/battle_classic_geowalker.svg", "fallback_svg": "res://assets/art/heroes/battle_asura.svg", "key_mode": 0, "style": "melee_heavy", "color": "#d97706"}
}

const SPECIAL_FORM_CARDS: Array[String] = [
	"demon_form", "wraith_form", "serpent_form", "corruption", "barricade",
	"inferno", "noxious_fumes", "infinite_blades", "afterimage", "accuracy", "juggernaut",
	"echo_form", "creative_ai", "biased_cognition", "buffer", "electrodynamics",
	"void_form", "divine_right", "the_sealed_throne", "furnace", "orbit",
	"demesne", "reaper_form", "forbidden_grimoire", "debilitate"
]
const SPECIAL_AOE_CARDS: Array[String] = [
	"whirlwind", "grand_finale", "fiend_fire", "fan_of_knives", "storm_of_steel",
	"outbreak", "thunderclap", "corrosive_wave", "dagger_spray", "echoing_slash",
	"pacts_end", "howl_from_beyond", "conflagration", "breakthrough", "stomp", "inferno",
	"hyperbeam", "sweeping_beam", "thunder_strike", "hailstorm", "tempest",
	"meteor_shower", "seven_stars", "gamma_blast", "supermassive", "starfall", "radiate",
	"end_of_days", "reap", "blight_strike", "dirge", "scourge"
]
const SPECIAL_BLOOD_CARDS: Array[String] = [
	"offering", "bloodletting", "hemokinesis", "brand", "rupture", "pacts_end",
	"deaths_door", "bone_shards", "soul_storm", "sacrifice"
]
const SPECIAL_HEAVY_SLAM_CARDS: Array[String] = [
	"bash", "bludgeon", "body_slam", "thrash", "uppercut", "mangle", "giant_rock", "stomp", "break", "feed",
	"carnage", "clothesline", "heavy_blade", "perfected_strike", "sever_soul", "hemokinesis", "immolate", "fiend_fire",
	"sunder", "meteor_strike", "sovereign_blade", "kingly_kick", "crash_landing", "bury", "rattle"
]
const SPECIAL_FLASH_DASH_CARDS: Array[String] = [
	"backstab", "assassinate", "finisher", "skewer", "slice", "dash", "pounce", "precise_cut", "murder", "shadow_step",
	"claw", "ftl", "beam_cell", "hidden_cache", "astral_pulse", "snap"
]

var _stage_title: String = "第 1 关"
var _next_stage_title: String = ""
var _encounter_tier: String = ""
var _allowed_card_pools: Array[String] = CardSynergyService.STANDARD_ALLOWED_POOLS.duplicate()
var _act_boss_enemy_ids: Array[String] = []
var _has_next_stage: bool = false
var _stage_index: int = 0
var _battle_seed: int = 12345
var _difficulty_level: int = 3
var _difficulty_name: String = "标准"
var _fx_generation: int = 0
var _last_targeted_enemy_idx: int = 0

var _log_lines: Array[String] = []
var _is_targeting_drag: bool = false
var _targeting_card_uid: int = -1
var _last_preview_enemy_idx: int = -2
var _last_selected_non_target_uid: int = -1
var _pending_card_snaps: Dictionary = {} # uid -> snapshot dict
var _pending_source_card_snap: Dictionary = {}
var _manual_exhausted_uid: int = -1
var _next_draw_delay: float = 0.0

# 顶部成熟暗金状态栏与图标按钮
var _hero_name_label: Label = null
var _hp_pill: PanelContainer = null
var _hp_badge_label: Label = null
var _last_hero_hp_hud: int = -1
var _turn_badge_label: Label = null
var _deck_pile_btn: CombatHudWidgets.PileBadgeWidget = null
var _ai_auto_btn: CombatHudWidgets.TopIconButton = null
var _ai_auto_enabled: bool = false
var _ai_step_cooldown: float = 0.0
var _fullscreen_btn: CombatHudWidgets.TopIconButton = null
var _relics_bar: HBoxContainer = null
var _relic_widgets_by_id: Dictionary = {}
var _fs_poll_accum: float = 0.0
var _map_peek_open: bool = false

# 主战斗 Camera2D 微震与全局顿帧控制
var _battle_camera: Camera2D = null
var _shake_root: Control = null
var _shake_tween: Tween = null
var _hit_stop_token: int = 0
var _vfx_player_layer: Node2D = null
var _arena_bg_tex: TextureRect = null

# 战场释放提示与状态说明气泡
var _arena_click_catcher: Control = null
var _play_zone_panel: PanelContainer = null
var _play_zone_label: Label = null
var _status_toast_panel: PanelContainer = null
var _status_toast_label: Label = null
var _unit_inspect_panel: Control = null
var _unit_inspect_flow: VFlowContainer = null
var _inspected_unit_id: String = ""
var _toast_tween: Tween = null

# 英雄与多敌人舞台组件
var _arena_stage: HBoxContainer = null
var _center_col: VBoxContainer = null
var _hero_stage: UnitStageCard = null
var _osty_widget: CombatHudWidgets.OstyCompanionWidget = null
var _orb_slots_widget: CombatHudWidgets.OrbSlotsWidget = null
var _fool_quiver_widget: CombatHudWidgets.FoolQuiverWidget = null
var _fool_melody_widget: CombatHudWidgets.FoolMelodyWidget = null
var _runesmith_runes_widget: CombatHudWidgets.RunesmithRunesWidget = null
var _gambler_table_widget: CombatHudWidgets.GamblerTableWidget = null
var _swordbox_widget: CombatHudWidgets.SwordboxWidget = null
var _star_counter: CombatHudWidgets.StarCounterWidget = null
var _enemies_box: HBoxContainer = null
var _enemy_stages: Array[UnitStageCard] = []
var _enemy_stage_by_id: Dictionary = {}

# 四角成熟手绘风 HUD：焰轮能量球、立体叠卡抽/弃牌堆、紫焰消耗堆、金属斜切结束回合铭牌
var _energy_orb: CombatHudWidgets.EnergyOrbWidget = null
var _draw_pile_btn: CombatHudWidgets.PileBadgeWidget = null
var _discard_pile_btn: CombatHudWidgets.PileBadgeWidget = null
var _exhaust_pile_btn: CombatHudWidgets.PileBadgeWidget = null
var _end_turn_btn: CombatHudWidgets.EndTurnMetalButton = null

var _hand_arc: HandArcLayout = null
var _flight_layer: CardFlightLayer = null
var _vfx_layer: CombatVFXLayer = null
var _floating_text: FloatingTextLayer = null
var _targeting_arrow: TargetingArrow = null
var _atmosphere_layer: ArenaAtmosphereLayer = null
var _turn_banner: TurnBannerOverlay = null

# 遮罩与《杀戮尖塔》无弹窗原位手牌选择确认层
var _choice_overlay: ColorRect = null
var _choice_prompt_label: Label = null
var _choice_slots_box: HBoxContainer = null
var _choice_confirm_bar: CenterContainer = null
var _choice_confirm_btn: Button = null
var _choice_required_count: int = 1
var _choice_current_kind: String = "discard"

# 弃牌堆 / 抽牌堆全屏选牌网格（如坟冢爆射、全息影像、清淤、头槌、冲锋！！、洁净、既定事项）
var _pile_choice_overlay: ColorRect = null
var _pile_choice_title_label: Label = null
var _pile_choice_subtitle_label: Label = null
var _pile_choice_grid: GridContainer = null
var _pile_choice_confirm_btn: Button = null
var _pile_choice_selected_uids: Array[int] = []
var _pile_choice_card_views: Dictionary = {} # uid -> CardView
var _pile_choice_card_badges: Dictionary = {} # uid -> PanelContainer

var _pile_overlay: ColorRect = null
var _pile_panel: PanelContainer = null
var _pile_title_label: Label = null
var _pile_subtitle_label: Label = null
var _pile_cards_grid: GridContainer = null
var _pile_empty_label: Label = null
var _pile_content_label: Label = null
var _close_pile_btn: Button = null

var _result_overlay: ColorRect = null
var _result_panel: PanelContainer = null
var _result_title_label: Label = null
var _result_detail_label: Label = null
var _loot_section: VBoxContainer = null
var _loot_list_box: VBoxContainer = null
var _loot_claimed_label: Label = null
var _reward_section: VBoxContainer = null
var _reward_cards_box: HBoxContainer = null
var _reward_hint_label: Label = null
var _reward_confirm_btn: Button = null
var _reward_skip_btn: Button = null
var _reward_view_deck_btn: Button = null
var _next_stage_btn: Button = null
var _retry_result_btn: Button = null
var _draft_result_btn: Button = null
var _result_shown_for_this_battle: bool = false
var _pending_result_delay: float = 0.0
var _result_delay_scheduled: bool = false
var _result_fallback_countdown: float = -1.0
var _vital_timeline_gen: int = 0
var _defer_vitals_this_refresh: bool = false
var _pending_authoritative_sync: bool = false
var _pending_showcase_hand_delays: Dictionary = {} # card_uid -> delay_sec（状态牌中央亮相飞入手牌时的无缝交接延迟）
var _reward_packs: Array[Dictionary] = [] # [{id, label, cards, claimed, claimed_name}]
var _gold_reward_amount: int = 0
var _gold_reward_claimed: bool = false
var _relic_reward_item: Dictionary = {}
var _relic_reward_claimed: bool = false
var _run_bonuses_snapshot: Dictionary = {}
var _active_reward_pack_idx: int = -1
var _selected_reward_idx: int = -1
var _reward_card_views: Array[CardView] = []


func set_relic_database(relic_db: RelicDatabase) -> void:
	_relic_db = relic_db


func set_potion_database(potion_db: PotionDatabase) -> void:
	_potion_db = potion_db


func set_potion_drop_chance(chance: int) -> void:
	_potion_drop_chance_in = clampi(chance, 0, 100)
	_potion_drop_chance_out = _potion_drop_chance_in


func get_next_potion_drop_chance() -> int:
	return _potion_drop_chance_out


func get_remaining_potions() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if _controller != null and _controller.state != null:
		for p in _controller.state.active_potions:
			out.append(p.duplicate(true))
	return out


func sync_relics_bar(run_bonuses: Dictionary, hp: int = -1, max_hp: int = -1) -> void:
	_run_bonuses_snapshot = run_bonuses.duplicate(true)
	_rebuild_relics_bar(_run_bonuses_snapshot)
	_rebuild_potions_bar()
	if hp > 0 and max_hp > 0 and _controller != null and _controller.state != null and _controller.state.player != null:
		_controller.state.player.max_hp = max_hp
		_controller.state.player.hp = clampi(hp, 1, max_hp)
		if _hp_badge_label != null:
			_hp_badge_label.text = "%d/%d" % [_controller.state.player.hp, _controller.state.player.max_hp]


func setup(card_db: CardDatabase, enemy_db: EnemyDatabase, vfx_db: VfxDatabase = null, synergy_svc: CardSynergyService = null) -> void:
	_card_db = card_db
	_enemy_db = enemy_db
	_vfx_db = vfx_db
	_synergy_svc = synergy_svc
	if _vfx_db == null:
		_vfx_db = VfxDatabase.new()
		_vfx_db.load_default_data()
	if _card_db != null:
		_card_db.sync_pack_vfx_to(_vfx_db)
	_controller = CombatController.new(card_db, enemy_db)
	_controller.events_emitted.connect(_on_combat_events)
	_build_ui()


func get_player_hp() -> int:
	if _controller != null and _controller.state != null and _controller.state.player != null:
		return _controller.state.player.hp
	return 80


func get_player_max_hp() -> int:
	if _controller != null and _controller.state != null and _controller.state.player != null:
		return _controller.state.player.max_hp
	return 80


func start_encounter(
		deck_ids: Array[String],
		enemy_ids: Array[String],
		seed_value: int,
		hero_title: String,
		stage_title: String = "第 1 关",
		has_next: bool = false,
		next_title: String = "",
		difficulty_level: int = 3,
		stage_index: int = 0,
		initial_hp: int = -1,
		initial_max_hp: int = -1,
		run_bonuses: Dictionary = {},
		encounter_tier: String = "",
		role_id: String = ""
	) -> void:
	_deck_ids_snapshot = deck_ids.duplicate()
	_active_role_id = role_id
	_apply_hero_role_visuals(role_id, deck_ids)
	_stage_title = stage_title
	_has_next_stage = has_next
	_next_stage_title = next_title
	_stage_index = stage_index
	_encounter_tier = encounter_tier
	_battle_seed = seed_value
	_difficulty_level = clampi(difficulty_level, 1, 5)
	var dcfg: Dictionary = _enemy_db.get_difficulty_config(_difficulty_level) if _enemy_db != null else {}
	_difficulty_name = str(dcfg.get("name", "标准"))
	_fx_generation += 1
	_set_ai_auto_combat(false)
	_result_shown_for_this_battle = false
	_last_targeted_enemy_idx = 0
	_last_hero_hp_hud = -1
	_log_lines.clear()
	_is_targeting_drag = false
	_targeting_card_uid = -1
	_pending_card_snaps.clear()
	_pending_source_card_snap.clear()
	_pending_showcase_hand_delays.clear()
	_pending_authoritative_sync = false
	_next_draw_delay = 0.08
	_result_shown_for_this_battle = false
	_pending_result_delay = 0.0
	_result_delay_scheduled = false
	_result_fallback_countdown = -1.0
	_vital_timeline_gen += 1
	_defer_vitals_this_refresh = false
	_hand_arc.reset_hand()
	_hand_arc.z_index = 0
	_targeting_arrow.stop_arrow()
	_choice_overlay.visible = false
	if _choice_confirm_bar != null:
		_choice_confirm_bar.visible = false
	_pile_overlay.visible = false
	_result_overlay.visible = false
	_play_zone_panel.visible = false
	_status_toast_panel.visible = false
	_hide_unit_inspect()
	_refresh_fullscreen_btn_text()
	_run_bonuses_snapshot = run_bonuses.duplicate(true)
	_rebuild_relics_bar(run_bonuses)
	_rebuild_potions_bar()
	var combat_bonuses: Dictionary = run_bonuses.duplicate(true)
	combat_bonuses["encounter_tier"] = encounter_tier if not encounter_tier.is_empty() else "normal"
	if not _allowed_card_pools.is_empty():
		combat_bonuses["allowed_card_pools"] = _allowed_card_pools.duplicate()
	_controller.start_combat(deck_ids, enemy_ids, seed_value, hero_title, _difficulty_level, initial_hp, initial_max_hp, combat_bonuses)
	_rebuild_enemy_stages()
	_refresh_all()
	var bgm_tier: String = _encounter_tier if not _encounter_tier.is_empty() else "normal"
	SoundManager.bgm("combat_boss" if (bgm_tier == "elite" or bgm_tier == "boss") else "combat_normal", 0.70)


func _exit_tree() -> void:
	# 兜底确保离场时绝不残留顿帧时间缩放或镜头微震偏移
	_hit_stop_token += 1
	Engine.time_scale = 1.0
	if _battle_camera != null:
		_battle_camera.offset = Vector2.ZERO
	if _shake_root != null:
		_shake_root.position = Vector2.ZERO


func get_battle_camera() -> Camera2D:
	return _battle_camera


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 主战斗 Camera2D（锚点锁定左上角避免界面偏移，命中瞬间执行 6px / 0.12s 微震并精准归零）
	_battle_camera = Camera2D.new()
	_battle_camera.name = "BattleCamera2D"
	_battle_camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	_battle_camera.position = Vector2.ZERO
	_battle_camera.offset = Vector2.ZERO
	_battle_camera.enabled = true
	add_child(_battle_camera)

	# 可震动战场根节点（与主 Camera2D 协同工作）
	_shake_root = Control.new()
	_shake_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shake_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shake_root)

	# 1. 对标《杀戮尖塔 2》鲜亮明快手绘战斗舞台背景（自动从 res://assets/backgrounds/ 绑定）
	_arena_bg_tex = TextureRect.new()
	_arena_bg_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_arena_bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_arena_bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var bg_tex: Texture2D = AssetRegistry.resolve_background_texture("overgrowth_bright")
	if bg_tex != null:
		_arena_bg_tex.texture = bg_tex
	_shake_root.add_child(_arena_bg_tex)

	# 极轻柔和暖阳景深压光层（保持明快通透同时让前景鲜亮角色与卡牌稳居视觉重心）
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(1.0, 0.96, 0.88, 0.05)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shake_root.add_child(shade)

	# 1.5 战场 2D 活态天光光束与微尘余烬氛围层
	_atmosphere_layer = ArenaAtmosphereLayer.new()
	_shake_root.add_child(_atmosphere_layer)

	# 2. 战场空白点击捕获层
	_arena_click_catcher = Control.new()
	_arena_click_catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_arena_click_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_arena_click_catcher.gui_input.connect(_on_arena_background_input)
	_shake_root.add_child(_arena_click_catcher)

	# 3. 顶部《杀戮尖塔 2》风格成熟暗金石板顶栏（左：英雄/血量/回合勋章，右：完整卡组图标+战报/重开/选牌/全屏）
	var top_bar_bg := PanelContainer.new()
	top_bar_bg.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar_bg.offset_bottom = 52
	var top_style := StyleBoxFlat.new()
	top_style.bg_color = Color(0.08, 0.11, 0.17, 0.92)
	top_style.border_color = Color("#b58938")
	top_style.border_width_bottom = 2
	top_style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	top_style.shadow_size = 8
	top_style.content_margin_left = 10
	top_style.content_margin_right = 10
	top_style.content_margin_top = 4
	top_style.content_margin_bottom = 4
	top_bar_bg.add_theme_stylebox_override("panel", top_style)
	add_child(top_bar_bg)

	var top_hbox := HBoxContainer.new()
	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.add_theme_constant_override("separation", 6)
	top_bar_bg.add_child(top_hbox)

	_hero_name_label = Label.new()
	_hero_name_label.text = "无名旅者"
	_hero_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hero_name_label.clip_text = true
	_hero_name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hero_name_label.custom_minimum_size = Vector2(210, 0)
	_hero_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hero_name_label.size_flags_stretch_ratio = 1.8
	_hero_name_label.add_theme_font_size_override("font_size", 15)
	_hero_name_label.add_theme_color_override("font_color", Color("#fef3c7"))
	_hero_name_label.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02, 1.0))
	_hero_name_label.add_theme_constant_override("outline_size", 3)
	top_hbox.add_child(_hero_name_label)

	_hp_pill = _make_pill(Color(0.28, 0.08, 0.12, 0.90), Color("#f43f5e"))
	top_hbox.add_child(_hp_pill)
	_hp_badge_label = Label.new()
	_hp_badge_label.text = "♥ 80 / 80"
	_hp_badge_label.add_theme_font_size_override("font_size", 15)
	_hp_badge_label.add_theme_color_override("font_color", Color("#ffe4e6"))
	_hp_pill.add_child(_hp_badge_label)

	var turn_pill := _make_pill(Color(0.11, 0.20, 0.32, 0.90), Color("#d4a24c"))
	top_hbox.add_child(turn_pill)
	_turn_badge_label = Label.new()
	_turn_badge_label.text = "第 1 回合"
	_turn_badge_label.add_theme_font_size_override("font_size", 14)
	_turn_badge_label.add_theme_color_override("font_color", Color("#fde68a"))
	turn_pill.add_child(_turn_badge_label)

	# Phase 21.0：STS2 顶栏药水腰带（3~5 槽位，悬停看详情，玩家回合点击即饮！）
	_potions_bar = HBoxContainer.new()
	_potions_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_potions_bar.add_theme_constant_override("separation", 3)
	top_hbox.add_child(_potions_bar)

	var relics_scroll := ScrollContainer.new()
	relics_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	relics_scroll.custom_minimum_size = Vector2(72, 36)
	relics_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	relics_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	top_hbox.add_child(relics_scroll)

	_relics_bar = HBoxContainer.new()
	_relics_bar.alignment = BoxContainer.ALIGNMENT_BEGIN
	_relics_bar.add_theme_constant_override("separation", 5)
	relics_scroll.add_child(_relics_bar)

	# 右上角成熟叠卡牌组列表入口（点击展开完整卡组实体卡墙！）
	_deck_pile_btn = CombatHudWidgets.PileBadgeWidget.new("deck")
	_deck_pile_btn.pressed.connect(_show_full_deck_modal)
	top_hbox.add_child(_deck_pile_btn)

	# 顶部菜单栏右上角【AI托管】自动战斗开关（A10 No SL 级束搜索自动出牌，点击开启/再次点击暂停）
	_ai_auto_btn = CombatHudWidgets.TopIconButton.new("ai", "AI托管")
	_ai_auto_btn.pressed.connect(_toggle_ai_auto_combat)
	top_hbox.add_child(_ai_auto_btn)

	var map_btn := CombatHudWidgets.TopIconButton.new("map", "地图")
	map_btn.pressed.connect(func() -> void: open_map_requested.emit())
	top_hbox.add_child(map_btn)

	var log_btn := CombatHudWidgets.TopIconButton.new("log", "战报")
	log_btn.pressed.connect(_show_combat_log_modal)
	top_hbox.add_child(log_btn)

	var retry_btn := CombatHudWidgets.TopIconButton.new("retry", "重开")
	retry_btn.pressed.connect(func() -> void: retry_battle_requested.emit())
	top_hbox.add_child(retry_btn)

	var back_btn := CombatHudWidgets.TopIconButton.new("draft", "放弃")
	back_btn.pressed.connect(func() -> void: return_to_draft_requested.emit())
	top_hbox.add_child(back_btn)

	_fullscreen_btn = CombatHudWidgets.TopIconButton.new("fullscreen", "全屏")
	_fullscreen_btn.pressed_down.connect(_on_fullscreen_pressed)
	top_hbox.add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)

	# 4. 中央战场双雄对峙舞台（无相框全身角色直接站立尖塔地板，支持 1~5 只怪物自适应排版不重叠）
	_arena_stage = HBoxContainer.new()
	_arena_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_arena_stage.offset_left = 48
	_arena_stage.offset_right = -48
	_arena_stage.offset_top = 46
	_arena_stage.offset_bottom = -196
	_arena_stage.alignment = BoxContainer.ALIGNMENT_CENTER
	_arena_stage.add_theme_constant_override("separation", 28)
	_arena_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shake_root.add_child(_arena_stage)

	# 左侧英雄舞台（全身去背景形象，支持点击查看名号与全部正负面状态解释）
	_hero_stage = UnitStageCard.new()
	_hero_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hero_stage.setup(true, "res://assets/art/hero_wanderer_body.jpg", Color("#d97706"))
	_hero_stage.unit_clicked.connect(_on_hero_stage_clicked)
	_hero_stage.status_tapped.connect(_show_status_toast)
	_arena_stage.add_child(_hero_stage)

	# 挂载到英雄舞台自由定位锚点（非 VBoxContainer，杜绝被垂直挤压到血条下方！）：
	var hero_anchor: Control = _hero_stage.get_stage_anchor()

	# 故障机器人充能球周身环绕轨道（环绕英雄身体上方与左右两侧，默认初始 1 槽位，平时隐藏）
	_orb_slots_widget = CombatHudWidgets.OrbSlotsWidget.new()
	_orb_slots_widget.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_orb_slots_widget.z_index = 8
	hero_anchor.add_child(_orb_slots_widget)

	# 亡灵契约师奥斯提骷髅手（精确定位于英雄正前方、挡在英雄与右侧怪物之间的前排护卫位，首次打出「召唤」牌后显现！）
	_osty_widget = CombatHudWidgets.OstyCompanionWidget.new()
	_osty_widget.position = Vector2(216.0, 62.0)
	_osty_widget.size = Vector2(124.0, 176.0)
	_osty_widget.z_index = 10
	hero_anchor.add_child(_osty_widget)

	# 愚者专属实体羽箭箭袋（位于英雄左侧腰肩旁，清晰展示当前箭在袋中还是已射出钉在怪物身上，平时隐藏）
	_fool_quiver_widget = CombatHudWidgets.FoolQuiverWidget.new()
	_fool_quiver_widget.position = Vector2(-34.0, 72.0)
	_fool_quiver_widget.size = Vector2(68.0, 96.0)
	_fool_quiver_widget.z_index = 9
	hero_anchor.add_child(_fool_quiver_widget)

	# 愚者专属「哇·啾·叽」三音符旋律灯谱架（位于英雄左上方，按需显现）
	_fool_melody_widget = CombatHudWidgets.FoolMelodyWidget.new()
	_fool_melody_widget.position = Vector2(-24.0, -18.0)
	_fool_melody_widget.size = Vector2(132.0, 42.0)
	_fool_melody_widget.z_index = 9
	hero_anchor.add_child(_fool_melody_widget)

	# 符文铁匠专属 7 槽发光几何符文环（位于英雄头顶弧线，按需显现）
	_runesmith_runes_widget = CombatHudWidgets.RunesmithRunesWidget.new()
	_runesmith_runes_widget.position = Vector2(24.0, -34.0)
	_runesmith_runes_widget.size = Vector2(216.0, 48.0)
	_runesmith_runes_widget.z_index = 9
	hero_anchor.add_child(_runesmith_runes_widget)

	# 蛇教赌徒专属扑克四花色赌桌进度槽（位于英雄右上方，按需显现）
	_gambler_table_widget = CombatHudWidgets.GamblerTableWidget.new()
	_gambler_table_widget.position = Vector2(114.0, -18.0)
	_gambler_table_widget.size = Vector2(156.0, 52.0)
	_gambler_table_widget.z_index = 9
	hero_anchor.add_child(_gambler_table_widget)

	# 剑匣剑尊 · 藏锋专属青铜剑匣与出鞘悬浮飞剑阵（左侧剑匣负于英雄背后，右侧出鞘飞剑悬于肩前空中，按需显现）
	_swordbox_widget = CombatHudWidgets.SwordboxWidget.new()
	_swordbox_widget.position = Vector2(-50.0, 2.0)
	_swordbox_widget.size = Vector2(290.0, 210.0)
	_swordbox_widget.z_index = 9
	hero_anchor.add_child(_swordbox_widget)

	# 中间：释放区动态光环提示 + 状态说明气泡
	_center_col = VBoxContainer.new()
	_center_col.custom_minimum_size = Vector2(260, 0)
	_center_col.alignment = BoxContainer.ALIGNMENT_CENTER
	_center_col.add_theme_constant_override("separation", 12)
	_center_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arena_stage.add_child(_center_col)

	_play_zone_panel = _make_panel(Color(0.06, 0.24, 0.30, 0.88), Color("#22d3ee"))
	_play_zone_panel.visible = false
	_play_zone_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_col.add_child(_play_zone_panel)

	_play_zone_label = Label.new()
	_play_zone_label.text = "松手立即打出"
	_play_zone_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_play_zone_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_play_zone_label.add_theme_font_size_override("font_size", 17)
	_play_zone_label.add_theme_color_override("font_color", Color("#ecfeff"))
	_play_zone_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_play_zone_panel.add_child(_play_zone_label)

	_status_toast_panel = _make_panel(Color(0.05, 0.07, 0.13, 0.97), Color("#d8b4fe"))
	_status_toast_panel.visible = false
	_status_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center_col.add_child(_status_toast_panel)

	_status_toast_label = Label.new()
	_status_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_toast_label.add_theme_font_size_override("font_size", 16)
	_status_toast_label.add_theme_color_override("font_color", Color("#ffffff"))
	_status_toast_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_status_toast_label.add_theme_constant_override("outline_size", 3)
	_status_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_toast_panel.add_child(_status_toast_label)

	# 右侧多敌人同屏舞台容器（支持 1~5 只怪物自适应排布，5 只史莱姆/4 只外骨骼虫/4 只蠕虫清晰不重叠）
	_enemies_box = HBoxContainer.new()
	_enemies_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_enemies_box.size_flags_stretch_ratio = 1.65
	_enemies_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_enemies_box.add_theme_constant_override("separation", 10)
	_enemies_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arena_stage.add_child(_enemies_box)

	# 5. 左下角：《杀戮尖塔 2》锻铁焰轮能量球 + 立体叠卡红金抽牌堆
	var left_corner := VBoxContainer.new()
	left_corner.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left_corner.offset_left = 18
	left_corner.offset_right = 138
	left_corner.offset_top = -220
	left_corner.offset_bottom = -12
	left_corner.alignment = BoxContainer.ALIGNMENT_END
	left_corner.add_theme_constant_override("separation", 6)
	left_corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(left_corner)

	var orb_center := CenterContainer.new()
	orb_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_corner.add_child(orb_center)

	_energy_orb = CombatHudWidgets.EnergyOrbWidget.new()
	orb_center.add_child(_energy_orb)

	# 储君星星动态计数器（紧贴能量球右上侧，默认隐藏，角色首次拿到星星牌或获得星星后立即显现！）
	_star_counter = CombatHudWidgets.StarCounterWidget.new()
	_star_counter.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_star_counter.offset_left = 122
	_star_counter.offset_right = 194
	_star_counter.offset_top = -208
	_star_counter.offset_bottom = -136
	add_child(_star_counter)

	var draw_center := CenterContainer.new()
	draw_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_corner.add_child(draw_center)

	_draw_pile_btn = CombatHudWidgets.PileBadgeWidget.new("draw")
	_draw_pile_btn.pressed.connect(func() -> void: _show_pile_modal("抽牌堆", "剩余待抽卡牌（乱序展示）", _controller.state.draw_pile))
	draw_center.add_child(_draw_pile_btn)

	# 6. 右下角：金属斜切六角「结束回合」铭牌 + 并排幽紫消耗堆与立体叠卡弃牌堆
	var right_corner := VBoxContainer.new()
	right_corner.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right_corner.offset_left = -196
	right_corner.offset_right = -18
	right_corner.offset_top = -176
	right_corner.offset_bottom = -12
	right_corner.alignment = BoxContainer.ALIGNMENT_END
	right_corner.add_theme_constant_override("separation", 10)
	right_corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(right_corner)

	var end_btn_row := HBoxContainer.new()
	end_btn_row.alignment = BoxContainer.ALIGNMENT_END
	end_btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_corner.add_child(end_btn_row)

	_end_turn_btn = CombatHudWidgets.EndTurnMetalButton.new()
	_end_turn_btn.pressed.connect(_on_end_turn_pressed)
	end_btn_row.add_child(_end_turn_btn)

	var right_piles_row := HBoxContainer.new()
	right_piles_row.alignment = BoxContainer.ALIGNMENT_END
	right_piles_row.add_theme_constant_override("separation", 10)
	right_piles_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_corner.add_child(right_piles_row)

	_exhaust_pile_btn = CombatHudWidgets.PileBadgeWidget.new("exhaust")
	_exhaust_pile_btn.pressed.connect(func() -> void: _show_pile_modal("消耗牌堆", "本场战斗已被消耗移出循环的卡牌", _controller.state.exhaust_pile))
	right_piles_row.add_child(_exhaust_pile_btn)

	_discard_pile_btn = CombatHudWidgets.PileBadgeWidget.new("discard")
	_discard_pile_btn.pressed.connect(func() -> void: _show_pile_modal("弃牌堆", "已打出或回合末弃置的卡牌", _controller.state.discard_pile))
	right_piles_row.add_child(_discard_pile_btn)

	# 7. 底部正中：半弧形扇面手牌容器
	_hand_arc = HandArcLayout.new()
	_hand_arc.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hand_arc.offset_top = -340
	_hand_arc.offset_bottom = 0
	_hand_arc.enemy_hit_test = Callable(self, "_hit_test_enemy")
	_hand_arc.card_selected.connect(_on_hand_card_selected)
	_hand_arc.selection_cleared.connect(_on_hand_selection_cleared)
	_hand_arc.card_play_requested.connect(_on_hand_card_play_requested)
	_hand_arc.targeting_started.connect(_on_targeting_started)
	_hand_arc.targeting_moved.connect(_on_targeting_moved)
	_hand_arc.targeting_ended.connect(_on_targeting_ended)
	_hand_arc.play_zone_highlight_changed.connect(_on_play_zone_highlight_changed)
	_hand_arc.card_draw_launched.connect(func() -> void: _pulse_pile_button(_draw_pile_btn))
	_hand_arc.hand_choice_selection_changed.connect(_on_hand_choice_selection_changed)
	add_child(_hand_arc)

	# 8. 通用序列帧/粒子特效层（VFXPlayer）、辅助特效层、浮动飘字层、卡牌全轨迹飞行层与贝塞尔瞄准箭头层
	_vfx_layer = CombatVFXLayer.new()
	_vfx_layer.screen_shake_requested.connect(_shake_screen)
	add_child(_vfx_layer)

	_vfx_player_layer = Node2D.new()
	_vfx_player_layer.name = "VFXPlayerLayer"
	_vfx_player_layer.z_index = 260
	add_child(_vfx_player_layer)

	_floating_text = FloatingTextLayer.new()
	add_child(_floating_text)

	_flight_layer = CardFlightLayer.new()
	add_child(_flight_layer)

	_targeting_arrow = TargetingArrow.new()
	add_child(_targeting_arrow)

	_turn_banner = TurnBannerOverlay.new()
	add_child(_turn_banner)

	# 9. 弹出遮罩与《杀戮尖塔》风格英雄/怪物点击详情浮卡
	_build_unit_inspect_panel()
	_build_overlays()


func _build_overlays() -> void:
	# 1. 《杀戮尖塔》无弹窗原位手牌选择确认层（暗幕必须 MOUSE_FILTER_IGNORE，绝不阻挡底部手牌与中央飞升牌点击！）
	_choice_overlay = ColorRect.new()
	_choice_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_choice_overlay.color = Color(0.02, 0.04, 0.09, 0.72)
	_choice_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_choice_overlay.z_index = 220
	_choice_overlay.visible = false
	add_child(_choice_overlay)

	# 顶部极简提示标题（无外框，居中醒目）
	_choice_prompt_label = Label.new()
	_choice_prompt_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_choice_prompt_label.offset_top = 42
	_choice_prompt_label.offset_bottom = 86
	_choice_prompt_label.text = "请从手牌中选择 1 张牌丢弃"
	_choice_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_choice_prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_choice_prompt_label.add_theme_font_size_override("font_size", 24)
	_choice_prompt_label.add_theme_color_override("font_color", Color("#fef3c7"))
	_choice_prompt_label.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.06, 0.98))
	_choice_prompt_label.add_theme_constant_override("outline_size", 5)
	_choice_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_choice_overlay.add_child(_choice_prompt_label)

	# 中央虚线待选卡槽指示区（精准对齐 HandArcLayout 选中牌飞升位置 y = 36%）
	var slots_center := CenterContainer.new()
	slots_center.anchor_left = 0.0
	slots_center.anchor_right = 1.0
	slots_center.anchor_top = 0.36
	slots_center.anchor_bottom = 0.36
	slots_center.offset_top = -152
	slots_center.offset_bottom = 152
	slots_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_choice_overlay.add_child(slots_center)

	_choice_slots_box = HBoxContainer.new()
	_choice_slots_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_choice_slots_box.add_theme_constant_override("separation", 24)
	_choice_slots_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slots_center.add_child(_choice_slots_box)

	# 独立确认按钮条（锚定右下侧手牌上方，与全站正向【确认】右侧习惯统一，绝不遮挡中央飞升牌与底部手牌）
	_choice_confirm_bar = CenterContainer.new()
	_choice_confirm_bar.anchor_left = 1.0
	_choice_confirm_bar.anchor_right = 1.0
	_choice_confirm_bar.anchor_top = 0.60
	_choice_confirm_bar.anchor_bottom = 0.60
	_choice_confirm_bar.offset_left = -224
	_choice_confirm_bar.offset_right = -24
	_choice_confirm_bar.offset_top = -28
	_choice_confirm_bar.offset_bottom = 28
	_choice_confirm_bar.z_index = 235
	_choice_confirm_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_choice_confirm_bar.visible = false
	add_child(_choice_confirm_bar)

	_choice_confirm_btn = Button.new()
	_choice_confirm_btn.text = "确认"
	_choice_confirm_btn.disabled = true
	_choice_confirm_btn.custom_minimum_size = Vector2(196, 50)
	_choice_confirm_btn.add_theme_font_size_override("font_size", 18)
	var cfm_st := StyleBoxFlat.new()
	cfm_st.bg_color = Color("#15803d")
	cfm_st.border_color = Color("#86efac")
	cfm_st.set_border_width_all(3)
	cfm_st.set_corner_radius_all(10)
	cfm_st.shadow_color = Color(0.10, 0.72, 0.35, 0.45)
	cfm_st.shadow_size = 10
	_choice_confirm_btn.add_theme_stylebox_override("normal", cfm_st)
	var cfm_h := cfm_st.duplicate() as StyleBoxFlat
	cfm_h.bg_color = Color("#16a34a")
	_choice_confirm_btn.add_theme_stylebox_override("hover", cfm_h)
	_choice_confirm_btn.add_theme_stylebox_override("pressed", cfm_h)
	var cfm_dis := StyleBoxFlat.new()
	cfm_dis.bg_color = Color(0.14, 0.18, 0.26, 0.90)
	cfm_dis.border_color = Color("#475569")
	cfm_dis.set_border_width_all(2)
	cfm_dis.set_corner_radius_all(10)
	_choice_confirm_btn.add_theme_stylebox_override("disabled", cfm_dis)
	_choice_confirm_btn.add_theme_color_override("font_color", Color("#ffffff"))
	_choice_confirm_btn.add_theme_color_override("font_disabled_color", Color("#94a3b8"))
	_choice_confirm_btn.pressed.connect(_on_hand_choice_confirmed)
	_choice_confirm_bar.add_child(_choice_confirm_btn)

	# 1.5 《杀戮尖塔》弃牌堆 / 抽牌堆全屏通透大卡选牌网格（无外框，右下角绿底确认，顶栏完整露出）
	_pile_choice_overlay = ColorRect.new()
	_pile_choice_overlay.anchor_left = 0.0
	_pile_choice_overlay.anchor_top = 0.0
	_pile_choice_overlay.anchor_right = 1.0
	_pile_choice_overlay.anchor_bottom = 1.0
	_pile_choice_overlay.offset_top = 46
	_pile_choice_overlay.color = Color(0.02, 0.04, 0.09, 0.90)
	_pile_choice_overlay.z_index = 240
	_pile_choice_overlay.visible = false
	add_child(_pile_choice_overlay)

	var pc_margin := MarginContainer.new()
	pc_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pc_margin.add_theme_constant_override("margin_left", 24)
	pc_margin.add_theme_constant_override("margin_right", 24)
	pc_margin.add_theme_constant_override("margin_top", 14)
	pc_margin.add_theme_constant_override("margin_bottom", 84)
	_pile_choice_overlay.add_child(pc_margin)

	var pc_vbox := VBoxContainer.new()
	pc_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pc_vbox.add_theme_constant_override("separation", 10)
	pc_margin.add_child(pc_vbox)

	_pile_choice_title_label = Label.new()
	_pile_choice_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pile_choice_title_label.add_theme_font_size_override("font_size", 24)
	_pile_choice_title_label.add_theme_color_override("font_color", Color("#fef08a"))
	_pile_choice_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_pile_choice_title_label.add_theme_constant_override("outline_size", 5)
	pc_vbox.add_child(_pile_choice_title_label)

	_pile_choice_subtitle_label = Label.new()
	_pile_choice_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pile_choice_subtitle_label.add_theme_font_size_override("font_size", 14)
	_pile_choice_subtitle_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	pc_vbox.add_child(_pile_choice_subtitle_label)

	var pc_scroll := ScrollContainer.new()
	pc_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pc_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pc_vbox.add_child(pc_scroll)

	var pc_center := CenterContainer.new()
	pc_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pc_scroll.add_child(pc_center)

	_pile_choice_grid = GridContainer.new()
	_pile_choice_grid.columns = 6
	_pile_choice_grid.add_theme_constant_override("h_separation", 10)
	_pile_choice_grid.add_theme_constant_override("v_separation", 14)
	pc_center.add_child(_pile_choice_grid)

	_pile_choice_confirm_btn = Button.new()
	_pile_choice_confirm_btn.text = "确认选择"
	_pile_choice_confirm_btn.disabled = true
	_pile_choice_confirm_btn.anchor_left = 1.0
	_pile_choice_confirm_btn.anchor_right = 1.0
	_pile_choice_confirm_btn.anchor_top = 1.0
	_pile_choice_confirm_btn.anchor_bottom = 1.0
	_pile_choice_confirm_btn.offset_left = -224
	_pile_choice_confirm_btn.offset_right = -24
	_pile_choice_confirm_btn.offset_top = -68
	_pile_choice_confirm_btn.offset_bottom = -18
	_pile_choice_confirm_btn.add_theme_font_size_override("font_size", 18)
	_pile_choice_confirm_btn.add_theme_stylebox_override("normal", cfm_st.duplicate())
	_pile_choice_confirm_btn.add_theme_stylebox_override("hover", cfm_h.duplicate())
	_pile_choice_confirm_btn.add_theme_stylebox_override("pressed", cfm_h.duplicate())
	_pile_choice_confirm_btn.add_theme_stylebox_override("disabled", cfm_dis.duplicate())
	_pile_choice_confirm_btn.add_theme_color_override("font_color", Color("#ffffff"))
	_pile_choice_confirm_btn.add_theme_color_override("font_disabled_color", Color("#94a3b8"))
	_pile_choice_confirm_btn.pressed.connect(_on_pile_choice_confirmed)
	_pile_choice_overlay.add_child(_pile_choice_confirm_btn)

	# 2. 《杀戮尖塔》全屏无大框牌堆实体卡墙 / 战报查看界面（100% 利用横屏空间）
	_pile_overlay = ColorRect.new()
	_pile_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pile_overlay.color = Color(0.02, 0.04, 0.08, 0.88)
	_pile_overlay.z_index = 295
	_pile_overlay.visible = false
	add_child(_pile_overlay)

	var pile_margin := MarginContainer.new()
	pile_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pile_margin.add_theme_constant_override("margin_left", 24)
	pile_margin.add_theme_constant_override("margin_right", 24)
	pile_margin.add_theme_constant_override("margin_top", 16)
	pile_margin.add_theme_constant_override("margin_bottom", 84)
	_pile_overlay.add_child(pile_margin)

	_pile_panel = PanelContainer.new()
	_pile_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pile_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pile_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	pile_margin.add_child(_pile_panel)

	var pile_vbox := VBoxContainer.new()
	pile_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pile_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pile_vbox.add_theme_constant_override("separation", 12)
	_pile_panel.add_child(pile_vbox)

	var pile_header := HBoxContainer.new()
	pile_header.add_theme_constant_override("separation", 12)
	pile_vbox.add_child(pile_header)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	pile_header.add_child(title_box)

	_pile_title_label = Label.new()
	_pile_title_label.add_theme_font_size_override("font_size", 26)
	_pile_title_label.add_theme_color_override("font_color", Color("#fef3c7"))
	_pile_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_pile_title_label.add_theme_constant_override("outline_size", 5)
	title_box.add_child(_pile_title_label)

	_pile_subtitle_label = Label.new()
	_pile_subtitle_label.add_theme_font_size_override("font_size", 14)
	_pile_subtitle_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	title_box.add_child(_pile_subtitle_label)

	var pile_scroll := TouchScrollContainer.new()
	pile_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pile_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pile_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pile_vbox.add_child(pile_scroll)

	var scroll_body := VBoxContainer.new()
	scroll_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_body.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll_body.add_theme_constant_override("separation", 12)
	pile_scroll.add_child(scroll_body)

	_pile_cards_grid = GridContainer.new()
	_pile_cards_grid.columns = 6
	_pile_cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pile_cards_grid.mouse_filter = Control.MOUSE_FILTER_PASS
	_pile_cards_grid.add_theme_constant_override("h_separation", 8)
	_pile_cards_grid.add_theme_constant_override("v_separation", 10)
	scroll_body.add_child(_pile_cards_grid)

	_pile_empty_label = Label.new()
	_pile_empty_label.text = "当前牌堆为空。"
	_pile_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pile_empty_label.add_theme_font_size_override("font_size", 17)
	_pile_empty_label.add_theme_color_override("font_color", Color("#94a3b8"))
	_pile_empty_label.visible = false
	scroll_body.add_child(_pile_empty_label)

	_pile_content_label = Label.new()
	_pile_content_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pile_content_label.add_theme_font_size_override("font_size", 15)
	_pile_content_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	_pile_content_label.visible = false
	scroll_body.add_child(_pile_content_label)

	# 全站统一《杀戮尖塔 2》牌堆查看左下角红底【← 返回】按钮
	_close_pile_btn = Button.new()
	_close_pile_btn.text = "← 返回"
	_close_pile_btn.anchor_left = 0.0
	_close_pile_btn.anchor_right = 0.0
	_close_pile_btn.anchor_top = 1.0
	_close_pile_btn.anchor_bottom = 1.0
	_close_pile_btn.offset_left = 26.0
	_close_pile_btn.offset_right = 180.0
	_close_pile_btn.offset_top = -74.0
	_close_pile_btn.offset_bottom = -26.0
	_close_pile_btn.z_index = 20
	_close_pile_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_close_pile_btn.add_theme_font_size_override("font_size", 18)
	_close_pile_btn.add_theme_color_override("font_color", Color("#ffffff"))
	var close_style := StyleBoxFlat.new()
	close_style.bg_color = Color("#7f1d1d")
	close_style.border_color = Color("#fca5a5")
	close_style.set_border_width_all(2)
	close_style.set_corner_radius_all(9)
	var close_h := close_style.duplicate() as StyleBoxFlat
	close_h.bg_color = Color("#991b1b")
	_close_pile_btn.add_theme_stylebox_override("normal", close_style)
	_close_pile_btn.add_theme_stylebox_override("hover", close_h)
	_close_pile_btn.add_theme_stylebox_override("pressed", close_h)
	_close_pile_btn.pressed.connect(func() -> void:
		_pile_overlay.visible = false
		_sync_hand_interaction_lock()
	)
	_pile_overlay.add_child(_close_pile_btn)

	# 3. 战斗胜负结算 & 1:1 复刻《杀戮尖塔》两段式奖励界面（保留顶栏可见：战利品列表 <-> 选择一张牌 -> 右下前进回地图）
	_result_overlay = ColorRect.new()
	_result_overlay.anchor_left = 0.0
	_result_overlay.anchor_right = 1.0
	_result_overlay.anchor_top = 0.0
	_result_overlay.anchor_bottom = 1.0
	_result_overlay.offset_top = 44.0
	_result_overlay.color = Color(0.02, 0.04, 0.09, 0.84)
	_result_overlay.z_index = 255
	_result_overlay.visible = false
	add_child(_result_overlay)

	var res_center := CenterContainer.new()
	res_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.add_child(res_center)

	_result_panel = PanelContainer.new()
	_result_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_result_panel.custom_minimum_size = Vector2(460, 260)
	res_center.add_child(_result_panel)

	var res_vbox := VBoxContainer.new()
	res_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	res_vbox.add_theme_constant_override("separation", 14)
	_result_panel.add_child(res_vbox)

	_result_title_label = Label.new()
	_result_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_title_label.add_theme_font_size_override("font_size", 32)
	_result_title_label.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.06, 1.0))
	_result_title_label.add_theme_constant_override("outline_size", 6)
	res_vbox.add_child(_result_title_label)

	_result_detail_label = Label.new()
	_result_detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_detail_label.add_theme_font_size_override("font_size", 15)
	_result_detail_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	_result_detail_label.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.06, 0.95))
	_result_detail_label.add_theme_constant_override("outline_size", 3)
	res_vbox.add_child(_result_detail_label)

	# 阶段 A：《杀戮尖塔》战利品纵列条目
	_loot_section = VBoxContainer.new()
	_loot_section.alignment = BoxContainer.ALIGNMENT_CENTER
	_loot_section.add_theme_constant_override("separation", 10)
	_loot_section.visible = false
	res_vbox.add_child(_loot_section)

	_loot_list_box = VBoxContainer.new()
	_loot_list_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_loot_list_box.add_theme_constant_override("separation", 10)
	_loot_section.add_child(_loot_list_box)

	_loot_claimed_label = Label.new()
	_loot_claimed_label.visible = false
	_loot_section.add_child(_loot_claimed_label)

	# 阶段 B：《杀戮尖塔》选择一张牌（无大框并排大卡 + 正下方居中唯一【跳过】按钮，单击任意卡牌即收入卡组）
	_reward_section = VBoxContainer.new()
	_reward_section.alignment = BoxContainer.ALIGNMENT_CENTER
	_reward_section.add_theme_constant_override("separation", 18)
	_reward_section.visible = false
	res_vbox.add_child(_reward_section)

	_reward_hint_label = Label.new()
	_reward_hint_label.visible = false
	_reward_section.add_child(_reward_hint_label)

	_reward_cards_box = HBoxContainer.new()
	_reward_cards_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_reward_cards_box.add_theme_constant_override("separation", 18)
	_reward_section.add_child(_reward_cards_box)

	var res_btns := HBoxContainer.new()
	res_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	res_btns.add_theme_constant_override("separation", 18)
	res_vbox.add_child(res_btns)

	_reward_view_deck_btn = Button.new()
	_reward_view_deck_btn.visible = false
	_reward_view_deck_btn.pressed.connect(_show_full_deck_modal)
	res_btns.add_child(_reward_view_deck_btn)

	_retry_result_btn = Button.new()
	_retry_result_btn.text = "重打本关"
	_retry_result_btn.custom_minimum_size = Vector2(156, 48)
	_retry_result_btn.add_theme_font_size_override("font_size", 17)
	_retry_result_btn.add_theme_color_override("font_color", Color("#fef9c3"))
	var retry_st := StyleBoxFlat.new()
	retry_st.bg_color = Color("#166534")
	retry_st.border_color = Color("#86efac")
	retry_st.set_border_width_all(2)
	retry_st.set_corner_radius_all(10)
	var retry_h := retry_st.duplicate() as StyleBoxFlat
	retry_h.bg_color = Color("#15803d")
	_retry_result_btn.add_theme_stylebox_override("normal", retry_st)
	_retry_result_btn.add_theme_stylebox_override("hover", retry_h)
	_retry_result_btn.add_theme_stylebox_override("pressed", retry_h)
	_retry_result_btn.pressed.connect(func() -> void: retry_battle_requested.emit())
	res_btns.add_child(_retry_result_btn)

	_draft_result_btn = Button.new()
	_draft_result_btn.text = "← 返回"
	_draft_result_btn.custom_minimum_size = Vector2(156, 48)
	_draft_result_btn.add_theme_font_size_override("font_size", 17)
	_draft_result_btn.add_theme_color_override("font_color", Color("#ffffff"))
	var draft_st := StyleBoxFlat.new()
	draft_st.bg_color = Color("#7f1d1d")
	draft_st.border_color = Color("#fca5a5")
	draft_st.set_border_width_all(2)
	draft_st.set_corner_radius_all(10)
	var draft_h := draft_st.duplicate() as StyleBoxFlat
	draft_h.bg_color = Color("#991b1b")
	_draft_result_btn.add_theme_stylebox_override("normal", draft_st)
	_draft_result_btn.add_theme_stylebox_override("hover", draft_h)
	_draft_result_btn.add_theme_stylebox_override("pressed", draft_h)
	_draft_result_btn.pressed.connect(func() -> void: return_to_draft_requested.emit())
	res_btns.add_child(_draft_result_btn)

	# 选牌页全站统一两角悬浮按钮：左下角红底【跳过】 + 右下角绿底【确认】（把中央全部留给 5 张放大卡牌！）
	_reward_skip_btn = Button.new()
	_reward_skip_btn.text = "跳过"
	_reward_skip_btn.anchor_left = 0.0
	_reward_skip_btn.anchor_right = 0.0
	_reward_skip_btn.anchor_top = 1.0
	_reward_skip_btn.anchor_bottom = 1.0
	_reward_skip_btn.offset_left = 26.0
	_reward_skip_btn.offset_right = 180.0
	_reward_skip_btn.offset_top = -76.0
	_reward_skip_btn.offset_bottom = -26.0
	_reward_skip_btn.add_theme_font_size_override("font_size", 18)
	_reward_skip_btn.add_theme_color_override("font_color", Color("#ffffff"))
	var sk_st := StyleBoxFlat.new()
	sk_st.bg_color = Color("#7f1d1d")
	sk_st.border_color = Color("#fca5a5")
	sk_st.set_border_width_all(2)
	sk_st.set_corner_radius_all(10)
	var sk_h := sk_st.duplicate() as StyleBoxFlat
	sk_h.bg_color = Color("#991b1b")
	_reward_skip_btn.add_theme_stylebox_override("normal", sk_st)
	_reward_skip_btn.add_theme_stylebox_override("hover", sk_h)
	_reward_skip_btn.add_theme_stylebox_override("pressed", sk_h)
	_reward_skip_btn.visible = false
	_reward_skip_btn.pressed.connect(_show_loot_screen)
	_result_overlay.add_child(_reward_skip_btn)

	_reward_confirm_btn = Button.new()
	_reward_confirm_btn.text = "确认"
	_reward_confirm_btn.anchor_left = 1.0
	_reward_confirm_btn.anchor_right = 1.0
	_reward_confirm_btn.anchor_top = 1.0
	_reward_confirm_btn.anchor_bottom = 1.0
	_reward_confirm_btn.offset_left = -208.0
	_reward_confirm_btn.offset_right = -28.0
	_reward_confirm_btn.offset_top = -78.0
	_reward_confirm_btn.offset_bottom = -26.0
	_reward_confirm_btn.add_theme_font_size_override("font_size", 19)
	_reward_confirm_btn.add_theme_color_override("font_color", Color("#fef9c3"))
	_reward_confirm_btn.add_theme_color_override("font_disabled_color", Color("#64748b"))
	var cf_st := StyleBoxFlat.new()
	cf_st.bg_color = Color("#15803d")
	cf_st.border_color = Color("#86efac")
	cf_st.set_border_width_all(2)
	cf_st.set_corner_radius_all(10)
	var cf_h := cf_st.duplicate() as StyleBoxFlat
	cf_h.bg_color = Color("#16a34a")
	var cf_dis := cf_st.duplicate() as StyleBoxFlat
	cf_dis.bg_color = Color("#1e293b")
	cf_dis.border_color = Color("#475569")
	_reward_confirm_btn.add_theme_stylebox_override("normal", cf_st)
	_reward_confirm_btn.add_theme_stylebox_override("hover", cf_h)
	_reward_confirm_btn.add_theme_stylebox_override("pressed", cf_h)
	_reward_confirm_btn.add_theme_stylebox_override("disabled", cf_dis)
	_reward_confirm_btn.disabled = true
	_reward_confirm_btn.visible = false
	_reward_confirm_btn.pressed.connect(_confirm_selected_reward_card)
	_result_overlay.add_child(_reward_confirm_btn)

	# 严格还原《杀戮尖塔》右下角【前进 →】按钮位置！
	_next_stage_btn = Button.new()
	_next_stage_btn.text = "前进 →"
	_next_stage_btn.anchor_left = 1.0
	_next_stage_btn.anchor_right = 1.0
	_next_stage_btn.anchor_top = 1.0
	_next_stage_btn.anchor_bottom = 1.0
	_next_stage_btn.offset_left = -226.0
	_next_stage_btn.offset_right = -28.0
	_next_stage_btn.offset_top = -82.0
	_next_stage_btn.offset_bottom = -28.0
	_next_stage_btn.add_theme_font_size_override("font_size", 18)
	_next_stage_btn.add_theme_color_override("font_color", Color("#fef3c7"))
	var nxt_st := StyleBoxFlat.new()
	nxt_st.bg_color = Color("#166534")
	nxt_st.border_color = Color("#fde047")
	nxt_st.set_border_width_all(3)
	nxt_st.set_corner_radius_all(12)
	var nxt_h := nxt_st.duplicate() as StyleBoxFlat
	nxt_h.bg_color = Color("#15803d")
	_next_stage_btn.add_theme_stylebox_override("normal", nxt_st)
	_next_stage_btn.add_theme_stylebox_override("hover", nxt_h)
	_next_stage_btn.add_theme_stylebox_override("pressed", nxt_h)
	_next_stage_btn.pressed.connect(func() -> void: proceed_to_map_requested.emit())
	_result_overlay.add_child(_next_stage_btn)

	# 战利品/选牌/结算全屏覆盖层右上角常驻【重开】按钮（位于顶栏高度，完美避开下方音频胶囊），随时可重打本关！
	var res_top_retry_btn := Button.new()
	res_top_retry_btn.text = "重开"
	res_top_retry_btn.anchor_left = 1.0
	res_top_retry_btn.anchor_right = 1.0
	res_top_retry_btn.anchor_top = 0.0
	res_top_retry_btn.anchor_bottom = 0.0
	res_top_retry_btn.offset_left = -112.0
	res_top_retry_btn.offset_right = -20.0
	res_top_retry_btn.offset_top = 12.0
	res_top_retry_btn.offset_bottom = 46.0
	res_top_retry_btn.add_theme_font_size_override("font_size", 15)
	res_top_retry_btn.add_theme_color_override("font_color", Color("#fef9c3"))
	var rt_st := StyleBoxFlat.new()
	rt_st.bg_color = Color("#78350f")
	rt_st.border_color = Color("#fbbf24")
	rt_st.set_border_width_all(2)
	rt_st.set_corner_radius_all(8)
	var rt_h := rt_st.duplicate() as StyleBoxFlat
	rt_h.bg_color = Color("#92400e")
	res_top_retry_btn.add_theme_stylebox_override("normal", rt_st)
	res_top_retry_btn.add_theme_stylebox_override("hover", rt_h)
	res_top_retry_btn.add_theme_stylebox_override("pressed", rt_h)
	res_top_retry_btn.tooltip_text = "回滚本场战利品并重新挑战本场战斗"
	res_top_retry_btn.pressed.connect(func() -> void: retry_battle_requested.emit())
	_result_overlay.add_child(res_top_retry_btn)

	# 关键：将 _pile_overlay 置于场景树最末尾（晚于 _result_overlay），
	# 防止战利品/选牌期间查看卡组时，_result_overlay 吞掉 _pile_overlay 左下角【← 返回】按钮的点击输入！
	move_child(_pile_overlay, get_child_count() - 1)


# === 全屏与交互处理 ===

func set_allowed_card_pools(pools: Array[String]) -> void:
	_allowed_card_pools = pools.duplicate()


func set_act_boss_enemy_ids(eids: Array[String]) -> void:
	_act_boss_enemy_ids = eids.duplicate()


func set_synergy_service(synergy_svc: CardSynergyService) -> void:
	_synergy_svc = synergy_svc


func set_map_peek_open(is_open: bool) -> void:
	_map_peek_open = is_open
	if is_open:
		FullscreenHelper.sync_web_button_hotspot("combat", _fullscreen_btn, false)
	else:
		_refresh_fullscreen_btn_text()


func should_enable_fullscreen_hotspot() -> bool:
	# 只有页面不可见、地图预览接管热区、或全屏牌堆查看遮盖顶栏时才隐藏战斗热区；
	# _result_overlay（offset_top = 44）与 _choice_overlay（IGNORE）均完整露出顶栏 [全屏] 按钮，必须保持热区常开！
	if not visible or _map_peek_open:
		return false
	if _pile_overlay != null and _pile_overlay.visible:
		return false
	return true


func _process(delta: float) -> void:
	var fs_active: bool = should_enable_fullscreen_hotspot()
	FullscreenHelper.sync_web_button_hotspot("combat", _fullscreen_btn, fs_active)
	if not visible:
		return
	_fs_poll_accum += delta
	if _fs_poll_accum >= 0.20:
		_fs_poll_accum = 0.0
		_refresh_fullscreen_btn_text()

	# A10 级 AI 自动战斗调度：玩家点击顶栏右上角【AI托管】后，每步按优雅可见节奏实时束搜索并出牌
	if _ai_auto_enabled:
		_process_ai_auto_combat(delta)

	# 帧级胜负结算安全兜底：无论何种触发链路/切地图/动画打断，只要所有敌人全灭或战斗已结束，必定时限内弹出战利品/结算界面
	if _controller != null and _controller.state != null and not _result_shown_for_this_battle:
		var st_guard: CombatState = _controller.state
		if not st_guard.is_combat_over():
			var any_fighting: bool = false
			for e_g in st_guard.enemies:
				if e_g.is_still_in_fight():
					any_fighting = true
					break
			if (not any_fighting and not st_guard.enemies.is_empty()) or (st_guard.player != null and not st_guard.player.is_alive()):
				var g_events: Array[Dictionary] = []
				if _controller.check_combat_end(g_events):
					_on_combat_events(g_events)
					_refresh_all()
		if st_guard.is_combat_over():
			if _result_fallback_countdown < 0.0:
				_result_fallback_countdown = clampf(maxf(0.95, _pending_result_delay), 0.95, 2.2)
			else:
				_result_fallback_countdown -= delta
				if _result_fallback_countdown <= 0.0:
					_result_fallback_countdown = -1.0
					_show_result_modal()
					_sync_hand_interaction_lock()


func _on_fullscreen_pressed() -> void:
	# Web 端主走原生 DOM 透明热区，Godot 侧作为统一兜底入口（JS 侧 380ms 防抖锁严防双触发反转）
	FullscreenHelper.toggle_fullscreen()
	call_deferred("_refresh_fullscreen_btn_text")


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.set_label("退出" if FullscreenHelper.is_fullscreen() else "全屏")
	FullscreenHelper.sync_web_button_hotspot("combat", _fullscreen_btn, should_enable_fullscreen_hotspot())


func _rebuild_enemy_stages() -> void:
	for child in _enemies_box.get_children():
		child.queue_free()
	_enemy_stages.clear()
	_enemy_stage_by_id.clear()
	var enemies: Array[UnitState] = _controller.state.enemies
	var visible_cnt: int = 0
	for e in enemies:
		var is_split_corpse: bool = bool(e.status_meta.get("_split_triggered", false)) and not e.is_still_in_fight()
		if not is_split_corpse:
			visible_cnt += 1
	visible_cnt = maxi(1, visible_cnt)
	var compact: bool = (visible_cnt >= 2)
	if _arena_stage != null:
		if visible_cnt >= 5:
			_arena_stage.offset_left = 20
			_arena_stage.offset_right = -20
			_arena_stage.add_theme_constant_override("separation", 10)
		elif visible_cnt == 4:
			_arena_stage.offset_left = 26
			_arena_stage.offset_right = -26
			_arena_stage.add_theme_constant_override("separation", 14)
		elif visible_cnt == 3:
			_arena_stage.offset_left = 36
			_arena_stage.offset_right = -36
			_arena_stage.add_theme_constant_override("separation", 20)
		else:
			_arena_stage.offset_left = 48
			_arena_stage.offset_right = -48
			_arena_stage.add_theme_constant_override("separation", 28)
	if _center_col != null:
		if visible_cnt >= 5:
			_center_col.custom_minimum_size = Vector2(110, 0)
		elif visible_cnt == 4:
			_center_col.custom_minimum_size = Vector2(138, 0)
		elif visible_cnt == 3:
			_center_col.custom_minimum_size = Vector2(190, 0)
		else:
			_center_col.custom_minimum_size = Vector2(260, 0)
	_enemies_box.size_flags_stretch_ratio = 2.45 if visible_cnt >= 5 else (2.15 if visible_cnt == 4 else (1.80 if visible_cnt == 3 else 1.65))
	_enemies_box.add_theme_constant_override("separation", 2 if visible_cnt >= 5 else (4 if visible_cnt == 4 else (6 if visible_cnt == 3 else 18)))
	for i in range(enemies.size()):
		var enemy: UnitState = enemies[i]
		var stg := UnitStageCard.new()
		stg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var art: String = AssetRegistry.resolve_monster_path(enemy.id, enemy.portrait_path)
		stg.setup(false, art, Color("#dc2626"), compact, visible_cnt)
		var is_split_corpse: bool = bool(enemy.status_meta.get("_split_triggered", false)) and not enemy.is_still_in_fight()
		if is_split_corpse:
			stg.visible = false
		var captured_idx: int = i
		stg.unit_clicked.connect(func() -> void: _on_enemy_stage_clicked(captured_idx))
		stg.status_tapped.connect(_show_status_toast)
		_enemies_box.add_child(stg)
		_enemy_stages.append(stg)
		_enemy_stage_by_id[enemy.id] = stg


func _get_stage_by_unit_id(unit_id: String) -> UnitStageCard:
	if unit_id == "player":
		return _hero_stage
	if _enemy_stage_by_id.has(unit_id):
		return _enemy_stage_by_id[unit_id]
	return _get_primary_enemy_stage()


func _get_primary_enemy_stage() -> UnitStageCard:
	if _last_targeted_enemy_idx >= 0 and _last_targeted_enemy_idx < _enemy_stages.size():
		if _last_targeted_enemy_idx < _controller.state.enemies.size() and _controller.state.enemies[_last_targeted_enemy_idx].is_targetable():
			return _enemy_stages[_last_targeted_enemy_idx]
	for i in range(_controller.state.enemies.size()):
		if _controller.state.enemies[i].is_targetable() and i < _enemy_stages.size():
			return _enemy_stages[i]
	if not _enemy_stages.is_empty():
		return _enemy_stages[0]
	return _hero_stage


func _hit_test_enemy(global_pos: Vector2) -> int:
	for i in range(_enemy_stages.size()):
		if i >= _controller.state.enemies.size():
			continue
		var enemy: UnitState = _controller.state.enemies[i]
		if not enemy.is_targetable():
			continue
		if _enemy_stages[i].get_hit_rect_global(28.0).has_point(global_pos):
			return i
	return -1


func _on_arena_background_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event
	if mb.button_index != MOUSE_BUTTON_LEFT or not mb.pressed:
		return
	if _controller.state.phase != CombatState.Phase.PLAYER_TURN:
		return
	var sel: Dictionary = _hand_arc.get_selected_entry()
	if not sel.is_empty() and bool(sel["playable"]) and str(sel["target_type"]) != "enemy":
		if mb.global_position.y < get_viewport_rect().size.y * HandArcLayout.PLAY_LINE_RATIO:
			_hide_unit_inspect()
			_hand_arc.try_play_selected_non_target()
			return
	_hide_unit_inspect()
	_hand_arc.clear_selection()


func _on_hero_stage_clicked() -> void:
	if _controller == null or _controller.state == null or _controller.state.player == null:
		return
	if _controller.state.phase == CombatState.Phase.PENDING_HAND_CHOICE:
		return
	var hero: UnitState = _controller.state.player
	if _unit_inspect_panel != null and _unit_inspect_panel.visible and _inspected_unit_id == hero.id:
		_hide_unit_inspect()
		return
	_show_unit_inspect(hero, true)


func _on_enemy_stage_clicked(enemy_idx: int) -> void:
	if enemy_idx < 0 or enemy_idx >= _controller.state.enemies.size():
		return
	var enemy: UnitState = _controller.state.enemies[enemy_idx]
	if _controller.state.phase == CombatState.Phase.PLAYER_TURN and enemy.is_targetable():
		var sel: Dictionary = _hand_arc.get_selected_entry()
		if not sel.is_empty() and bool(sel["playable"]) and str(sel["target_type"]) == "enemy":
			_hide_unit_inspect()
			_last_targeted_enemy_idx = enemy_idx
			_hand_arc.try_play_selected_on_enemy(enemy_idx)
			return
	if _controller.state.phase == CombatState.Phase.PENDING_HAND_CHOICE:
		return
	if _unit_inspect_panel != null and _unit_inspect_panel.visible and _inspected_unit_id == enemy.id:
		_hide_unit_inspect()
		return
	_show_unit_inspect(enemy, false)


func _build_unit_inspect_panel() -> void:
	## 1:1 对标《杀戮尖塔 2》贴身无框纵列浮标：无外框、无滚动条，从上往下竖列在英雄右侧 / 怪物左侧！
	_unit_inspect_panel = Control.new()
	_unit_inspect_panel.visible = false
	_unit_inspect_panel.z_index = 215
	_unit_inspect_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_unit_inspect_panel)

	_unit_inspect_flow = VFlowContainer.new()
	_unit_inspect_flow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_unit_inspect_flow.add_theme_constant_override("h_separation", 8)
	_unit_inspect_flow.add_theme_constant_override("v_separation", 6)
	_unit_inspect_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_unit_inspect_panel.add_child(_unit_inspect_flow)


func _hide_unit_inspect() -> void:
	_inspected_unit_id = ""
	if _unit_inspect_panel != null:
		_unit_inspect_panel.visible = false


func _show_unit_inspect(unit: UnitState, is_hero: bool) -> void:
	if unit == null or _unit_inspect_panel == null or _unit_inspect_flow == null:
		return
	_inspected_unit_id = unit.id
	for c in _unit_inspect_flow.get_children():
		c.queue_free()

	var item_count: int = 0
	# 0. 永远置顶展示【单位名牌浮标】（清晰显示英雄名或怪物名 + 血量/护甲，点击任何怪物或英雄第一眼就见名字！）
	var hp_info: String = "生命 %d / %d" % [unit.hp, unit.max_hp]
	if unit.block > 0:
		hp_info += "  ·  护甲 %d" % unit.block
	if not is_hero and unit.get_status("plow") > 0:
		hp_info += "\n★ 血量降至 ≤ %d 时立刻破防眩晕！" % unit.get_status("plow")
	_unit_inspect_flow.add_child(_make_inspect_item_card(
		unit.name,
		hp_info,
		Color("#38bdf8") if is_hero else Color("#f97316"),
		Color(0.05, 0.10, 0.18, 0.92) if is_hero else Color(0.16, 0.07, 0.05, 0.92)
	))
	item_count += 1

	# 1. 若是怪物，第二张浮标展示当前意图（无外框，直接浮于怪物左侧）
	if not is_hero and unit.is_still_in_fight():
		var intent_desc: String = _describe_enemy_intent(unit)
		if not intent_desc.is_empty():
			_unit_inspect_flow.add_child(_make_inspect_item_card(
				"意图 · " + str(unit.current_intent.get("name", "行动")),
				intent_desc,
				Color("#fbbf24"),
				Color(0.10, 0.08, 0.03, 0.88)
			))
			item_count += 1

	# 2. 同源拉取全部正面与负面状态（每条附带对应高清状态图标），从上往下竖排在英雄右侧 / 怪物左侧
	var grouped: Dictionary = StatusBadgeBar.collect_unit_status_entries(unit.statuses, unit.status_meta)
	var buffs: Array = grouped.get("buffs", [])
	var debuffs: Array = grouped.get("debuffs", [])

	for b in buffs:
		var bd: Dictionary = b
		var title_s: String = "%s %d" % [str(bd["name"]), int(bd["value"])] if bool(bd.get("show_number", true)) else str(bd["name"])
		_unit_inspect_flow.add_child(_make_inspect_item_card(title_s, str(bd["desc"]), Color("#4ade80"), Color(0.04, 0.11, 0.08, 0.88), str(bd.get("id", "")), int(bd.get("value", 1))))
		item_count += 1

	for d in debuffs:
		var dd: Dictionary = d
		var title_s: String = "%s %d" % [str(dd["name"]), int(dd["value"])] if bool(dd.get("show_number", true)) else str(dd["name"])
		_unit_inspect_flow.add_child(_make_inspect_item_card(title_s, str(dd["desc"]), Color("#fb7185"), Color(0.14, 0.04, 0.06, 0.88), str(dd.get("id", "")), int(dd.get("value", 1))))
		item_count += 1

	# 3. 精准贴身定位：英雄列在英雄右侧，怪物列在该怪物左侧，纵向紧跟角色躯干高度（绝不飞到屏幕顶端）
	var vp: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(1280, 720)
	var target_stage: UnitStageCard = _hero_stage if is_hero else _get_stage_by_unit_id(unit.id)
	var srect: Rect2 = target_stage.get_hit_rect_global(0.0) if (target_stage != null and is_inside_tree()) else Rect2()
	if srect.size.x < 10.0:
		srect = Rect2(140.0, 170.0, 210.0, 250.0) if is_hero else Rect2(840.0, 170.0, 210.0, 250.0)

	var col_w: float = 296.0
	var max_col_h: float = clampf(vp.y - 220.0, 300.0, 470.0)
	var est_item_h: float = 84.0
	var cols: int = maxi(1, int(ceil(float(item_count) * est_item_h / max_col_h)))
	var total_w: float = float(cols) * col_w + float(cols - 1) * 10.0
	var est_h: float = minf(max_col_h, float(item_count) * est_item_h)

	var px: float = 0.0
	if is_hero:
		# 紧贴英雄右侧展开
		px = clampf(srect.end.x + 12.0, 220.0, vp.x - total_w - 16.0)
	else:
		# 紧贴被点击怪物的左侧展开
		px = clampf(srect.position.x - total_w - 12.0, 16.0, vp.x - total_w - 16.0)

	var stage_cy: float = srect.position.y + srect.size.y * 0.48
	var py: float = clampf(stage_cy - est_h * 0.5, 56.0, maxf(56.0, vp.y - 170.0 - est_h))

	_unit_inspect_panel.position = Vector2(px, py)
	_unit_inspect_panel.size = Vector2(total_w, max_col_h)
	_unit_inspect_panel.visible = true


func _make_inspect_item_card(title: String, desc: String, accent: Color, bg_c: Color, status_id: String = "", status_val: int = 1) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(292, 0)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(bg_c.r * 0.72, bg_c.g * 0.72, bg_c.b * 0.72, 0.97)
	st.border_color = accent
	st.border_width_left = 4
	st.border_width_top = 1
	st.border_width_right = 1
	st.border_width_bottom = 1
	st.set_corner_radius_all(8)
	st.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	st.shadow_size = 8
	st.content_margin_left = 12
	st.content_margin_right = 12
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	card.add_theme_stylebox_override("panel", st)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(vb)

	var head_row := HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 8)
	head_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	head_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(head_row)

	if not status_id.is_empty():
		var g_icon: Control = StatusBadgeBar.create_status_glyph(status_id, status_val)
		g_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head_row.add_child(g_icon)

	var tl := Label.new()
	tl.text = title
	tl.add_theme_font_size_override("font_size", 18 if not status_id.is_empty() else 20)
	tl.add_theme_color_override("font_color", accent.lightened(0.35))
	tl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	tl.add_theme_constant_override("outline_size", 4)
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_row.add_child(tl)

	var dl := Label.new()
	dl.text = desc
	dl.custom_minimum_size = Vector2(264, 0)
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.add_theme_font_size_override("font_size", 15)
	dl.add_theme_color_override("font_color", Color("#ffffff"))
	dl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	dl.add_theme_constant_override("outline_size", 3)
	dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(dl)
	return card


func _describe_enemy_intent(enemy: UnitState) -> String:
	var intent: Dictionary = enemy.current_intent
	if intent.is_empty():
		return ""
	var actions: Variant = intent.get("actions", [])
	var parts: Array[String] = []
	if actions is Array:
		for raw_a in actions:
			if not (raw_a is Dictionary):
				continue
			var a: Dictionary = raw_a
			var at: String = str(a.get("type", ""))
			match at:
				"damage":
					var dmg: int = DamageCalculator.calculate_attack_damage(int(a.get("amount", 0)), enemy, _controller.state.player)
					var hits: int = maxi(1, int(a.get("hits", 1)))
					if bool(a.get("scaling_hits", false)):
						hits += enemy.multi_claw_uses
					parts.append("造成 %d×%d 点伤害" % [dmg, hits] if hits > 1 else "造成 %d 点伤害" % dmg)
				"block":
					parts.append("获得 %d 点格挡" % int(a.get("amount", 0)))
				"heal_self":
					parts.append("回复 %d 点生命" % int(a.get("amount", 0)))
				"apply_status":
					var tgt_s: String = "自身获得" if str(a.get("target", "self")) == "self" else "对你施加"
					var tmp_g: Dictionary = StatusBadgeBar.collect_unit_status_entries({str(a.get("status", "")): int(a.get("amount", 1))})
					var st_name: String = str(a.get("status", ""))
					var all_l: Array = []
					all_l.append_array(tmp_g.get("buffs", []))
					all_l.append_array(tmp_g.get("debuffs", []))
					if not all_l.is_empty():
						st_name = str((all_l[0] as Dictionary).get("name", st_name))
					parts.append("%s %d 层【%s】" % [tgt_s, int(a.get("amount", 1)), st_name])
				"add_status_card":
					parts.append("向你的牌堆塞入状态牌")
				"boss_respawn":
					parts.append("即将进化重生进入下一形态")
				"reattach_revive":
					parts.append("即将接续复活")
				"dormant_wait":
					parts.append("正在休眠蓄力")
	if parts.is_empty():
		var itype: String = str(intent.get("intent_type", ""))
		if itype == "sleep":
			return "本回合处于沉睡状态，不会采取攻击。"
		if itype == "stun":
			return "本回合处于眩晕/蓄力状态。"
		return "准备执行特殊行动。"
	return "下回合将：" + "，并".join(parts) + "。"


func _on_hand_card_selected(card_uid: int) -> void:
	_hide_unit_inspect()
	var sel: Dictionary = _hand_arc.get_selected_entry()
	if sel.is_empty():
		_refresh_target_reticle(false, false)
		return
	var playable: bool = bool(sel["playable"])
	var is_enemy_target: bool = (str(sel["target_type"]) == "enemy")
	var def: CardDefinition = sel["def"]

	_restore_last_selected_non_target_preview()
	if playable and is_enemy_target:
		_refresh_target_reticle(true, false)
		_play_zone_panel.visible = false
	elif playable:
		_refresh_target_reticle(false, false)
		_play_zone_label.text = "向上拖入战场 或 点击此处打出【%s】" % def.name
		_play_zone_panel.visible = true
	else:
		_refresh_target_reticle(false, false)
		_play_zone_panel.visible = false
		var reason_s: String = str(sel.get("unplayable_reason", ""))
		if not reason_s.is_empty() and reason_s != "能量不足":
			if reason_s.contains("鸣响"):
				_show_status_toast("【鸣响】限牌效果", "受仪式兽「野兽咆哮」影响，本回合最多只能打出 1 张牌，请点击右下角结束回合。")
			elif reason_s.contains("懒惰"):
				_show_status_toast("【懒惰】限牌效果", "受知识恶魔诅咒影响，本回合最多只能打出 3 张牌，请点击右下角结束回合。")
			elif reason_s.contains("抽牌堆"):
				_show_status_toast("无法打出【%s】" % def.name, "此牌要求抽牌堆必须为空（剩余 %d 张）才能打出。" % _controller.state.draw_pile.size())
			else:
				_show_status_toast("无法打出【%s】" % def.name, reason_s)
	var inst: CardInstance = _controller.state.find_hand_card(card_uid)
	if inst != null:
		# 不需要选择单体目标的牌在选中状态时，卡面上的数字直接显示作用在真实目标上的最终数字（含敌方易伤/缓慢/无实体与自身敏捷/脆弱等）
		var use_actual: bool = (not is_enemy_target)
		if use_actual:
			_last_selected_non_target_uid = card_uid
		_hand_arc.update_card_description(card_uid, _controller.preview_card_description(inst, -1, true, use_actual))
		_hand_arc.update_card_bonus_highlight(card_uid, _controller.is_card_bonus_ready(inst, -1))


func _restore_last_selected_non_target_preview() -> void:
	if _last_selected_non_target_uid == -1:
		return
	var prev_uid: int = _last_selected_non_target_uid
	_last_selected_non_target_uid = -1
	if _controller != null and _controller.state != null:
		var prev_inst: CardInstance = _controller.state.find_hand_card(prev_uid)
		if prev_inst != null:
			_hand_arc.update_card_description(prev_uid, _controller.preview_card_description(prev_inst, -1, true, false))


func _on_hand_selection_cleared() -> void:
	_restore_last_selected_non_target_preview()
	_refresh_target_reticle(false, false)
	_play_zone_panel.visible = false


func _on_hand_card_play_requested(card_uid: int, target_enemy_index: int) -> void:
	_pending_card_snaps = _hand_arc.snapshot_hand_transforms()
	if target_enemy_index >= 0:
		_last_targeted_enemy_idx = target_enemy_index
	_refresh_target_reticle(false, false, -1)
	_play_zone_panel.visible = false
	_targeting_arrow.stop_arrow()
	_is_targeting_drag = false
	_targeting_card_uid = -1
	_last_preview_enemy_idx = -2
	_next_draw_delay = 0.08
	_controller.play_card(card_uid, target_enemy_index)
	_refresh_all()


func _on_targeting_started(card_uid: int, origin_global: Vector2) -> void:
	_is_targeting_drag = true
	_targeting_card_uid = card_uid
	_last_preview_enemy_idx = -2
	_play_zone_panel.visible = false
	var inst: CardInstance = _controller.state.find_hand_card(card_uid)
	var is_bow_card: bool = false
	if inst != null and inst.definition != null:
		is_bow_card = inst.definition.is_arrow_shot_card(inst.is_effectively_upgraded(_controller.state))
	_targeting_arrow.set_bow_mode(is_bow_card)
	var tip_pos: Vector2 = get_viewport().get_mouse_position() if get_viewport() != null else origin_global
	_targeting_arrow.start_arrow(origin_global, tip_pos)
	_refresh_target_reticle(true, false)
	if inst != null:
		_hand_arc.update_card_description(card_uid, _controller.preview_card_description(inst, -1))
		_hand_arc.update_card_bonus_highlight(card_uid, _controller.is_card_bonus_ready(inst, -1))


func _on_targeting_moved(pointer_global: Vector2) -> void:
	if not _is_targeting_drag:
		return
	var hit_idx: int = _hit_test_enemy(pointer_global)
	var locked: bool = (hit_idx >= 0)
	_targeting_arrow.update_arrow(pointer_global, locked)
	_refresh_target_reticle(true, locked, hit_idx)
	# 无论指向敌人 A、滑到敌人 B 还是移出敌人回到空白(-1)，都实时重算该卡伤害数值与红/绿变色
	if hit_idx != _last_preview_enemy_idx:
		_last_preview_enemy_idx = hit_idx
		var inst: CardInstance = _controller.state.find_hand_card(_targeting_card_uid)
		if inst != null:
			_hand_arc.update_card_description(_targeting_card_uid, _controller.preview_card_description(inst, hit_idx))
			_hand_arc.update_card_bonus_highlight(_targeting_card_uid, _controller.is_card_bonus_ready(inst, hit_idx))


func _on_targeting_ended() -> void:
	var prev_uid: int = _targeting_card_uid
	_is_targeting_drag = false
	_targeting_card_uid = -1
	_last_preview_enemy_idx = -2
	_targeting_arrow.stop_arrow()
	_refresh_target_reticle(false, false)
	if prev_uid != -1:
		var inst: CardInstance = _controller.state.find_hand_card(prev_uid)
		if inst != null:
			_hand_arc.update_card_description(prev_uid, _controller.preview_card_description(inst, -1))
			_hand_arc.update_card_bonus_highlight(prev_uid, _controller.is_card_bonus_ready(inst, -1))


func _on_play_zone_highlight_changed(active: bool, card_name: String) -> void:
	if active:
		_play_zone_label.text = "松手立即打出【%s】！" % card_name
		_play_zone_panel.visible = true
	else:
		_play_zone_panel.visible = false


func _refresh_target_reticle(can_target: bool, locked_on: bool, locked_idx: int = -1) -> void:
	for i in range(_enemy_stages.size()):
		if i >= _controller.state.enemies.size():
			continue
		var enemy: UnitState = _controller.state.enemies[i]
		var stg: UnitStageCard = _enemy_stages[i]
		if not enemy.is_targetable():
			stg.set_target_reticle(false, false, "")
		else:
			var is_this_locked: bool = locked_on and (locked_idx == i or locked_idx == -1)
			stg.set_target_reticle(can_target, is_this_locked, enemy.name)


func _toggle_ai_auto_combat() -> void:
	if _controller == null or _controller.state == null or _controller.state.is_combat_over():
		_set_ai_auto_combat(false)
		return
	_set_ai_auto_combat(not _ai_auto_enabled)


func _set_ai_auto_combat(enabled: bool) -> void:
	_ai_auto_enabled = enabled
	_ai_step_cooldown = 0.16 if enabled else 0.0
	if _ai_auto_btn != null:
		_ai_auto_btn.set_label("AI中" if enabled else "AI托管")
		_ai_auto_btn.set_active_highlight(enabled)
	if enabled and is_inside_tree():
		_push_log("【AI自动战斗】已接管本场战斗（再次点击可随时暂停）。")


func is_ai_auto_combat_enabled() -> bool:
	return _ai_auto_enabled


func _process_ai_auto_combat(delta: float) -> void:
	if _controller == null or _controller.state == null:
		_set_ai_auto_combat(false)
		return
	var st: CombatState = _controller.state
	if st.is_combat_over() or _result_overlay.visible:
		_set_ai_auto_combat(false)
		return
	# 等待敌方回合/结算弹窗/卡组或战报浮层关闭后再出牌
	if _pile_overlay.visible:
		return
	if _hand_arc != null and _hand_arc.get_pending_draw_flight_count() > 0:
		return
	_ai_step_cooldown -= delta
	if _ai_step_cooldown > 0.0:
		return
	execute_ai_auto_step()


func execute_ai_auto_step() -> Dictionary:
	## 执行单步 A10 级束搜索 AI 决策（同时支持实机托管与无头自动化测试直接驱动验证）
	if _controller == null or _controller.state == null or _controller.state.is_combat_over():
		_set_ai_auto_combat(false)
		return {"type": "none"}
	var action: Dictionary = CombatAISolver.choose_next_action(_controller)
	var act_type: String = str(action.get("type", "none"))
	match act_type:
		"hand_selection":
			var uids: Array[int] = []
			var raw_u: Variant = action.get("uids", [])
			if raw_u is Array:
				for u in (raw_u as Array):
					uids.append(int(u))
			if not uids.is_empty():
				if not _pending_source_card_snap.is_empty():
					_launch_played_card_flight(_pending_source_card_snap, false, false)
					_pending_source_card_snap.clear()
				_exit_hand_choice_ui()
				_next_draw_delay = 0.14
				_controller.submit_hand_selections(uids)
				_refresh_all()
			_ai_step_cooldown = 0.36
		"play_card":
			var cuid: int = int(action.get("card_uid", -1))
			var tidx: int = int(action.get("target_idx", 0))
			if cuid != -1 and _controller.can_play_card(cuid):
				_on_hand_card_play_requested(cuid, tidx)
			_ai_step_cooldown = 0.42
		"use_potion":
			var p_slot: int = int(action.get("slot_idx", -1))
			var p_tgt: int = int(action.get("target_idx", 0))
			if p_slot >= 0:
				_on_use_potion_slot(p_slot, p_tgt)
			_ai_step_cooldown = 0.46
		"end_turn":
			_on_end_turn_pressed()
			_ai_step_cooldown = 0.85
		_:
			_ai_step_cooldown = 0.25
	return action


func _on_end_turn_pressed() -> void:
	SoundManager.sfx("turn_end")
	_hand_arc.clear_selection()
	_pending_card_snaps = _hand_arc.snapshot_hand_transforms()
	# 精确区分保留牌（retain / well_laid_plans / 幻影之刃小刀）与离手弃牌：
	# 保留牌稳稳留在手牌中不飞去弃牌堆；非保留非虚无牌飞去弃牌堆并立即从扇面移除，彻底杜绝重抽同牌原地不动！
	var retained_uids: Dictionary = {}
	var ethereal_uids: Dictionary = {}
	if _controller != null and _controller.state != null:
		var st_now: CombatState = _controller.state
		var keep_all: bool = (
			st_now.retain_hand_this_turn
			or (st_now.player != null and (st_now.player.get_status("well_laid_plans") > 0 or st_now.player.get_status("retain_hand_turn") > 0))
		)
		for hc in st_now.hand:
			if hc.is_ethereal(st_now):
				ethereal_uids[hc.uid] = true
			elif keep_all or hc.is_retain(st_now):
				retained_uids[hc.uid] = true
	var leftover_snaps: Array[Dictionary] = []
	for snap in _hand_arc.snapshot_all_hand_list():
		var uid_s: int = int(snap.get("uid", -1))
		if retained_uids.has(uid_s) or ethereal_uids.has(uid_s):
			continue
		leftover_snaps.append(snap)
	if not leftover_snaps.is_empty():
		_flight_layer.fly_discard_batch(
			leftover_snaps,
			_card_db,
			_get_pile_center(_discard_pile_btn),
			func() -> void: _pulse_pile_button(_discard_pile_btn)
		)
	_hand_arc.clear_non_retained_cards(retained_uids)
	_next_draw_delay = 0.34
	_controller.end_player_turn()
	_refresh_all()


# === 核心打击感、破盾特效、卡牌全轨迹飞行与飘字事件响应 ===

func _schedule_fx(delay: float, action: Callable) -> void:
	if delay <= 0.005 or not is_inside_tree():
		action.call()
		return
	var gen: int = _fx_generation
	var tw: Tween = create_tween()
	tw.tween_interval(delay)
	tw.tween_callback(func() -> void:
		if gen == _fx_generation and is_inside_tree():
			action.call()
	)


func _on_combat_events(events: Array) -> void:
	# 若上一张牌/上一轮的时间轴动画尚未走完最终权威对齐，先瞬时拉平到当前最新基准状态，防止连续快打串帧
	if _pending_authoritative_sync and is_inside_tree():
		_sync_all_units_authoritative()

	var played_uid: int = -1
	var played_card_type: String = ""
	var played_is_power: bool = false
	var played_is_exhaust_self: bool = false
	var played_is_suspended: bool = false
	var played_had_vfx_preset: bool = false
	var exhaust_burst_idx: int = 0
	var transform_burst_idx: int = 0
	var in_enemy_phase: bool = false
	var enemy_actors_seen: int = 0
	var fx_timeline: float = 0.0
	var player_phase_base_t: float = 0.0
	var auto_play_seq: int = 0
	var player_hit_idx: int = 0
	var last_player_impact_t: float = 0.0
	var cur_enemy_move_name: String = ""
	var max_vital_t: float = 0.0
	var pending_osty_dmg_ev: Dictionary = {}
	var aoe_wave_batches: Dictionary = {} # wave_key -> Array[Dictionary]
	var aoe_wave_order: Array[String] = []
	var aoe_wave_delay: Dictionary = {} # wave_key -> float
	var aoe_wave_meta: Dictionary = {} # wave_key -> {"card_id", "wave_idx"}
	var status_batches: Dictionary = {} # batch_key -> Array[Dictionary]
	var status_batch_order: Array[String] = []
	var status_batch_delay: Dictionary = {} # batch_key -> float

	# 预扫描本批事件：区分每个动作是攻击/防御/施法，并判断是否启用全视觉延迟（彻底根治动作未做完就先扣血/先亮状态/先变意图！）
	var has_player_attack_dmg: bool = false
	var has_player_block_gain: bool = false
	var has_any_vital_event: bool = false
	var player_direct_hit_total: int = 0
	var enemy_has_dmg_or_blk: Dictionary = {} # enemy_action_seq_idx -> bool
	var scan_ea_idx: int = -1
	for raw_e in events:
		if not (raw_e is Dictionary):
			continue
		var ev_d: Dictionary = raw_e
		var tp: String = str(ev_d.get("type", ""))
		if tp == "card_played":
			played_card_type = str(ev_d.get("card_type", ""))
		elif tp == "enemy_action_started":
			has_any_vital_event = true
			scan_ea_idx += 1
			enemy_has_dmg_or_blk[scan_ea_idx] = false
		elif tp == "damage_dealt":
			has_any_vital_event = true
			if str(ev_d.get("source_id", "")) == "player":
				has_player_attack_dmg = true
				if not bool(ev_d.get("is_aoe", false)) and str(ev_d.get("target_id", "")) != "player":
					player_direct_hit_total += 1
			if scan_ea_idx >= 0 and str(ev_d.get("target_id", "")) == "player":
				enemy_has_dmg_or_blk[scan_ea_idx] = true
		elif tp == "block_gained":
			has_any_vital_event = true
			if str(ev_d.get("unit_id", "")) == "player":
				has_player_block_gain = true
			elif scan_ea_idx >= 0:
				enemy_has_dmg_or_blk[scan_ea_idx] = true
		elif tp in ["hp_lost", "hp_healed", "enemy_revived", "status_changed", "osty_damaged", "enemy_turn_started", "unit_block_cleared", "enemy_dormant", "enemies_spawned"]:
			has_any_vital_event = true

	var draw_sfx_idx: int = 0

	var defer_vitals_now: bool = is_inside_tree() and has_any_vital_event
	var sof_hit_count_by_target: Dictionary = {}
	var my_vital_gen: int = _vital_timeline_gen
	if defer_vitals_now:
		_vital_timeline_gen += 1
		my_vital_gen = _vital_timeline_gen
		_defer_vitals_this_refresh = true
		_pending_authoritative_sync = true

	for ev in events:
		if not (ev is Dictionary):
			continue
		var etype: String = str(ev.get("type", ""))
		match etype:
			"enemy_turn_started":
				in_enemy_phase = true
				fx_timeline = maxf(fx_timeline, 0.22)
			"unit_block_cleared":
				var clr_uid: String = str(ev.get("unit_id", ""))
				var clr_delay: float = fx_timeline if in_enemy_phase else 0.0
				max_vital_t = maxf(max_vital_t, clr_delay + 0.05)
				_schedule_fx(clr_delay, func() -> void:
					_apply_unit_visual_vitals(clr_uid, -1, 0)
				)
			"turn_started":
				var tnum: int = int(ev.get("turn", 1))
				_push_log("--- 第 %d 回合开始 ---" % tnum)
				var banner_delay: float = fx_timeline + 0.26 if in_enemy_phase else 0.0
				if in_enemy_phase:
					in_enemy_phase = false
					fx_timeline = banner_delay + 0.16
					player_phase_base_t = banner_delay + 0.24
					last_player_impact_t = maxf(last_player_impact_t, player_phase_base_t)
					_next_draw_delay = maxf(_next_draw_delay, banner_delay + 0.24)
					# 进入玩家新回合后先将英雄旧护甲（若未保留）在回合横幅瞬间刷新同步
					var next_hero_blk: int = _controller.state.player.block if (_controller != null and _controller.state != null and _controller.state.player != null) else 0
					_schedule_fx(banner_delay + 0.04, func() -> void:
						_apply_unit_visual_vitals("player", -1, next_hero_blk)
					)
				if _turn_banner != null:
					_schedule_fx(banner_delay, func() -> void:
						if _turn_banner != null:
							_turn_banner.show_banner("第 %d 回合" % tnum, "你的回合", false)
					)
			"deck_reshuffled":
				var cnt: int = int(ev.get("draw_pile_size", 5))
				_next_draw_delay = maxf(_next_draw_delay, player_phase_base_t + 0.56)
				_flight_layer.fly_reshuffle_discard_to_draw(
					_get_pile_center(_discard_pile_btn),
					_get_pile_center(_draw_pile_btn),
					cnt,
					func() -> void: _pulse_pile_button(_draw_pile_btn),
					player_phase_base_t
				)
			"card_drawn":
				# 抽牌节流翻页音效（避免一回合抽 5 张变成机关枪噪声）
				if draw_sfx_idx < 5:
					var d_idx: int = draw_sfx_idx
					var d_delay: float = _next_draw_delay + float(d_idx) * 0.075
					_schedule_fx(d_delay, func() -> void:
						SoundManager.sfx("card_draw", 1.0 + float(d_idx) * 0.03, -2.5)
					)
				draw_sfx_idx += 1
			"card_played":
				played_uid = int(ev.get("card_uid", -1))
				var ctype: String = str(ev.get("card_type", ""))
				var played_cid: String = str(ev.get("card_id", ""))
				var is_auto_p: bool = bool(ev.get("auto_played", false))
				var play_base_t: float = player_phase_base_t + (float(auto_play_seq) * 0.28 if is_auto_p else 0.0)
				if is_auto_p:
					auto_play_seq += 1
				_last_played_card_id = played_cid
				if is_auto_p:
					_push_log("自动免费打出【%s】！" % str(ev.get("card_name", "")))
					if is_inside_tree() and _card_db != null and not _pending_card_snaps.has(played_uid):
						var auto_def: CardDefinition = _card_db.get_card(played_cid)
						if auto_def != null:
							var auto_upg: bool = str(ev.get("card_name", "")).ends_with("+")
							var auto_desc: String = DamageCalculator.format_card_description(
								auto_def,
								_controller.state.player if (_controller != null and _controller.state != null) else null,
								null, null, null, auto_upg
							)
							var start_g_auto: Vector2 = _get_pile_center(_draw_pile_btn) + Vector2(36.0, -32.0)
							var vp_auto: Vector2 = get_viewport_rect().size
							var tgt_eid_auto: String = str(ev.get("target_enemy_id", ""))
							var tgt_stg_auto: UnitStageCard = _get_stage_by_unit_id(tgt_eid_auto) if not tgt_eid_auto.is_empty() else null
							if tgt_stg_auto == null:
								tgt_stg_auto = _get_primary_enemy_stage()
							var mid_g_auto: Vector2 = Vector2(vp_auto.x * 0.50, vp_auto.y * 0.42)
							if auto_def.target == "enemy" and tgt_stg_auto != null:
								mid_g_auto = tgt_stg_auto.get_vfx_center_global().lerp(Vector2(vp_auto.x * 0.50, vp_auto.y * 0.42), 0.35)
							if bool(ev.get("will_exhaust", false)):
								_flight_layer.fly_to_exhaust(
									auto_def, _card_db, auto_desc, start_g_auto, -10.0, Vector2(0.86, 0.86),
									_get_pile_center(_exhaust_pile_btn),
									func() -> void: _pulse_pile_button(_exhaust_pile_btn),
									play_base_t
								)
							elif ctype == "power":
								_flight_layer.fly_power_to_hero(
									auto_def, _card_db, auto_desc, start_g_auto, -8.0, Vector2(0.86, 0.86),
									_hero_stage.get_vfx_center_global(), Callable(), play_base_t
								)
							else:
								_flight_layer.fly_play_to_discard(
									auto_def, _card_db, auto_desc, start_g_auto, -10.0, Vector2(0.86, 0.86), mid_g_auto,
									_get_pile_center(_discard_pile_btn),
									func() -> void: _pulse_pile_button(_discard_pile_btn),
									play_base_t
								)
				else:
					_push_log("打出【%s】（%d费）" % [str(ev.get("card_name", "")), int(ev.get("cost", 0))])
				_schedule_fx(play_base_t, func() -> void:
					SoundManager.sfx("card_play")
					if ctype == "power" or SPECIAL_FORM_CARDS.has(played_cid):
						SoundManager.sfx("buff_gain", 1.0, -1.0)
					# 特殊卡牌与角色多动作分发：形态觉醒 / 血祭献祭 / 全屏旋风核弹 / 防御举盾 / 奥术施法 / 风格化进攻
					if SPECIAL_FORM_CARDS.has(played_cid):
						_hero_stage.play_special_card_action("form_awaken", _hero_theme_color)
						_vfx_layer.play_power_surge(_hero_stage.get_vfx_center_global(), true)
						_shake_screen(7.0, 0.22)
					elif SPECIAL_BLOOD_CARDS.has(played_cid):
						_hero_stage.play_special_card_action("blood_ritual", Color("#f43f5e"))
						_vfx_layer.play_blood_burst(_hero_stage.get_vfx_center_global())
					elif SPECIAL_AOE_CARDS.has(played_cid):
						if not has_player_attack_dmg:
							_hero_stage.play_special_card_action("aoe_whirl", _hero_theme_color)
					elif ctype == "power":
						_hero_stage.play_cast_motion(true)
					elif ctype == "skill":
						if has_player_block_gain and not has_player_attack_dmg:
							_hero_stage.play_defend_stance()
						elif not has_player_attack_dmg:
							_hero_stage.play_cast_motion(false)
					elif ctype == "attack" and not has_player_attack_dmg:
						_play_hero_attack_motion(played_cid)
				)
				var preset_id: String = str(ev.get("vfx_preset", ""))
				if not preset_id.is_empty() and _vfx_db != null and _vfx_db.has_preset(preset_id):
					played_had_vfx_preset = true
					var card_tgt_str: String = str(ev.get("card_target", "enemy"))
					# 攻击牌大招特效对齐动作命中时刻（不再在 t=0.00s 抢跑在怪物脸上爆炸！）
					var preset_delay: float = play_base_t
					if has_player_attack_dmg and card_tgt_str != "self":
						preset_delay = play_base_t + maxf(0.06, _get_hero_attack_impact_delay(played_cid) - 0.04)
					elif ctype != "attack":
						preset_delay = play_base_t + 0.12
					_play_card_vfx_preset(preset_id, card_tgt_str, preset_delay)
			"hand_choice_required":
				played_is_suspended = true
			"damage_dealt":
				var tgt_id: String = str(ev.get("target_id", ""))
				var src_id_ev: String = str(ev.get("source_id", ""))
				var ind_kind: String = str(ev.get("indirect_kind", ""))
				var ev_copy: Dictionary = ev.duplicate(true)
				if not pending_osty_dmg_ev.is_empty() and tgt_id == "player":
					ev_copy["synced_osty_ev"] = pending_osty_dmg_ev.duplicate(true)
					pending_osty_dmg_ev.clear()

				if ind_kind == "thorns" or ind_kind == "steam_eruption":
					# 荆棘反伤 / 瀑布巨兽亡语自爆：严格在触发攻击命中后再爆出反伤/自爆！
					var ind_delay: float = maxf(fx_timeline, last_player_impact_t + 0.08)
					max_vital_t = maxf(max_vital_t, ind_delay + 0.22)
					_schedule_fx(ind_delay, func() -> void: _handle_damage_vfx(ev_copy))
				elif ind_kind == "sleight_of_flesh" or src_id_ev == "sleight_of_flesh":
					# 血肉戏法：每次给敌方施加负面状态独立触发 1 次（如死亡使者双负面 -> 同怪错峰 0.22s 连跳 2 次紫伤！）
					var prev_sof_n: int = int(sof_hit_count_by_target.get(tgt_id, 0))
					sof_hit_count_by_target[tgt_id] = prev_sof_n + 1
					var sof_base: float = last_player_impact_t + 0.08 if has_player_attack_dmg else 0.14
					var sof_delay: float = sof_base + float(prev_sof_n) * 0.22
					max_vital_t = maxf(max_vital_t, sof_delay + 0.22)
					_schedule_fx(sof_delay, func() -> void: _handle_damage_vfx(ev_copy))
				elif src_id_ev == "poison":
					# 中毒跳伤（敌方回合初怪物掉毒 / 玩家回合初玩家掉毒）：严格走顺序时间轴！
					var pois_delay: float = fx_timeline if in_enemy_phase else (last_player_impact_t + 0.08)
					if in_enemy_phase:
						fx_timeline += 0.34
					max_vital_t = maxf(max_vital_t, pois_delay + 0.22)
					_schedule_fx(pois_delay, func() -> void: _handle_damage_vfx(ev_copy))
				elif tgt_id == "player":
					ev_copy["enemy_move_name"] = cur_enemy_move_name
					if not in_enemy_phase:
						in_enemy_phase = true
						fx_timeline = maxf(fx_timeline, 0.20)
					var hit_delay: float = fx_timeline
					var e_imp: float = UnitStageCard.get_attack_impact_delay("enemy_ranged" if _is_ranged_enemy_move(cur_enemy_move_name) else "melee_lunge")
					fx_timeline += 0.46
					max_vital_t = maxf(max_vital_t, hit_delay + e_imp + 0.14)
					_schedule_fx(hit_delay, func() -> void: _handle_damage_vfx(ev_copy))
				elif bool(ev_copy.get("is_aoe", false)):
					# 群杀波次同步聚合：同一波次(aoe_wave)命中的所有怪物 100% 共享同一时间戳，一次性同步触发专属群杀特效与全体受击！
					var aoe_cid: String = str(ev_copy.get("aoe_card_id", _last_played_card_id))
					var w_idx: int = int(ev_copy.get("aoe_wave", 0))
					var w_key: String = "%s#%d" % [aoe_cid, w_idx]
					if not aoe_wave_batches.has(w_key):
						var w_delay: float = player_phase_base_t + float(player_hit_idx) * 0.28
						player_hit_idx += 1
						aoe_wave_batches[w_key] = []
						aoe_wave_order.append(w_key)
						aoe_wave_delay[w_key] = w_delay
						aoe_wave_meta[w_key] = {"card_id": aoe_cid, "wave_idx": w_idx}
						var aoe_imp: float = _get_aoe_impact_delay(aoe_cid)
						last_player_impact_t = maxf(last_player_impact_t, w_delay + aoe_imp)
						max_vital_t = maxf(max_vital_t, w_delay + aoe_imp + 0.16)
					(aoe_wave_batches[w_key] as Array).append(ev_copy)
				else:
					var cur_hit_seq: int = player_hit_idx
					var p_delay: float = player_phase_base_t + float(player_hit_idx) * 0.30
					player_hit_idx += 1
					ev_copy["hit_seq_idx"] = cur_hit_seq
					ev_copy["is_multi_hit"] = (player_direct_hit_total >= 2)
					var h_imp: float = _get_hero_attack_impact_delay(_last_played_card_id)
					last_player_impact_t = maxf(last_player_impact_t, p_delay + h_imp)
					max_vital_t = maxf(max_vital_t, p_delay + h_imp + 0.16)
					_schedule_fx(p_delay, func() -> void: _handle_damage_vfx(ev_copy))
			"hp_lost":
				var amt: int = int(ev.get("amount", 0))
				var hl_uid: String = str(ev.get("unit_id", "player"))
				var hl_hp: int = int(ev.get("unit_hp", ev.get("hp", get_player_hp())))
				var hl_delay: float = fx_timeline if in_enemy_phase else (player_phase_base_t + (0.14 if SPECIAL_BLOOD_CARDS.has(_last_played_card_id) else 0.10))
				last_player_impact_t = maxf(last_player_impact_t, hl_delay + 0.04)
				max_vital_t = maxf(max_vital_t, hl_delay + 0.18)
				_push_log("自残失去 %d 点生命（无视护甲）" % amt)
				_schedule_fx(hl_delay, func() -> void:
					SoundManager.sfx("player_hurt")
					_apply_unit_visual_vitals(hl_uid, hl_hp, -1)
					var hero_center: Vector2 = _hero_stage.get_vfx_center_global()
					_vfx_layer.play_blood_burst(hero_center)
					if hl_hp <= 0:
						_hero_stage.play_death_animation()
						_vfx_layer.play_exhaust_burn(hero_center)
						_shake_screen(10.0, 0.28)
						_floating_text.spawn_text(hero_center + Vector2(0, -102), "力竭倒下...", Color("#f87171"), 30)
					else:
						_hero_stage.play_hit_shake(false, Color(1.5, 0.40, 0.48, 1.0))
						_pulse_hero_hp_hud(true)
						_shake_screen(6.0, 0.16)
					_floating_text.spawn_text(hero_center + Vector2(0, -68), "-%d 生命" % amt, Color("#fb7185"), 26)
				)
			"hp_healed":
				var heal: int = int(ev.get("amount", 0))
				var heal_uid: String = str(ev.get("unit_id", "player"))
				var heal_hp: int = int(ev.get("unit_hp", -1))
				if heal > 0:
					var h_delay: float = fx_timeline if (in_enemy_phase and heal_uid != "player" and not heal_uid.is_empty()) else 0.14
					if in_enemy_phase and heal_uid != "player" and not heal_uid.is_empty():
						fx_timeline += 0.34
					max_vital_t = maxf(max_vital_t, h_delay + 0.20)
					if heal_uid == "player" or heal_uid.is_empty():
						_push_log("回复 %d 点生命" % heal)
						_schedule_fx(h_delay, func() -> void:
							SoundManager.sfx("buff_gain", 1.06, -1.5)
							if heal_hp >= 0:
								_apply_unit_visual_vitals("player", heal_hp, -1)
							_vfx_layer.play_power_surge(_hero_stage.get_vfx_center_global(), false)
							_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(0, -76), "+%d 生命" % heal, Color("#4ade80"), 26)
						)
					else:
						_push_log("敌人回复 %d 点生命" % heal)
						_schedule_fx(h_delay, func() -> void:
							SoundManager.sfx("buff_gain", 0.94, -2.5)
							var estg: UnitStageCard = _get_stage_by_unit_id(heal_uid)
							if estg != null:
								estg.play_cast_motion(false)
								_vfx_layer.play_power_surge(estg.get_vfx_center_global(), false)
							_schedule_fx(0.14, func() -> void:
								if heal_hp >= 0:
									_apply_unit_visual_vitals(heal_uid, heal_hp, -1)
								if estg != null:
									_floating_text.spawn_text(estg.get_vfx_center_global() + Vector2(0, -76), "+%d 生命" % heal, Color("#4ade80"), 26)
							)
						)
			"max_hp_gained":
				var inc: int = int(ev.get("amount", 0))
				_push_log("最大生命永久 +%d！" % inc)
				_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(0, -96), "最大生命 +%d!" % inc, Color("#86efac"), 26)
			"rule_triggered":
				var rname: String = str(ev.get("rule_name", ""))
				if not rname.is_empty():
					_push_log("触发【%s】" % rname)
			"energy_changed":
				var gain: int = int(ev.get("delta", 0))
				if gain > 0:
					SoundManager.sfx("energy_gain")
					_pulse_energy_orb()
					_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(-50, -34), "+%d 能量!" % gain, Color("#fde047"), 24)
			"stars_changed":
				var s_delta: int = int(ev.get("delta", 0))
				if s_delta > 0:
					SoundManager.sfx("energy_gain", 1.12, -1.0)
					_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(-36, -58), "★ +%d 星星" % s_delta, Color("#fef08a"), 24)
			"blade_forged":
				var f_amt: int = int(ev.get("amount", 0))
				if f_amt > 0:
					var fg_delay: float = last_player_impact_t if has_player_attack_dmg else 0.14
					_schedule_fx(fg_delay, func() -> void:
						_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(0, -82), "铸造 +%d 剑伤!" % f_amt, Color("#fbbf24"), 24)
					)
			"osty_summoned":
				var o_amt: int = int(ev.get("amount", 0))
				var is_first_o: bool = bool(ev.get("first_appear", false))
				var is_rev_o: bool = bool(ev.get("revived", false))
				var os_hp: int = int(ev.get("osty_hp", o_amt))
				var os_max: int = int(ev.get("osty_max_hp", o_amt))
				var os_delay: float = last_player_impact_t if has_player_attack_dmg else 0.12
				_schedule_fx(os_delay, func() -> void:
					if _osty_widget != null:
						_osty_widget.sync_osty(true, os_hp, os_max)
						if is_rev_o:
							_osty_widget.play_summon_pop()
					var o_txt: String = "奥斯提现身! +%d" % o_amt if is_first_o else ("奥斯提复活! +%d" % o_amt if is_rev_o else "召唤 +%d" % o_amt)
					_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(128, -42), o_txt, Color("#d8b4fe"), 24)
				)
			"osty_damaged":
				# 暂存并绑定到紧随其后的那次怪物攻击精准撞击瞬间同步扣奥斯提血条，绝不提前在 t=0 扣血！
				pending_osty_dmg_ev = ev.duplicate(true)
			"orb_channeled":
				var ot_cn: String = str(ev.get("orb_type", ""))
				_push_log("生成充能球：%s" % ot_cn)
			"arrow_shot":
				var arr_tid: String = str(ev.get("target_id", ""))
				var ret_imm: bool = bool(ev.get("returned_immediately", false))
				var shot_delay: float = maxf(0.02, player_phase_base_t)
				_schedule_fx(shot_delay, func() -> void:
					SoundManager.sfx("slash_light", 1.32, -0.5)
					var q_pos: Vector2 = _fool_quiver_widget.get_quiver_global_center() if (_fool_quiver_widget != null and _fool_quiver_widget.visible) else _hero_stage.get_vfx_center_global()
					var t_stg: UnitStageCard = _get_stage_by_unit_id(arr_tid)
					var t_pos: Vector2 = t_stg.get_vfx_center_global() if t_stg != null else (_enemies_box.global_position + _enemies_box.size * 0.5)
					_vfx_layer.play_arrow_flight(q_pos, t_pos, false)
					if not ret_imm and t_stg != null and _controller != null and _controller.state != null:
						var hit_c: int = int(_controller.state.enemy_impaled_hit_counter.get(arr_tid, 0))
						t_stg.set_impaled_hit_counter(hit_c)
				)
			"arrow_returned":
				var from_eid: String = str(ev.get("from_enemy_id", ""))
				var ret_cnt: int = maxi(1, int(ev.get("count", 1)))
				var ret_reason: String = str(ev.get("reason", "pull"))
				var ret_delay: float = maxf(last_player_impact_t + 0.10, 0.22)
				max_vital_t = maxf(max_vital_t, ret_delay + 0.30)
				_schedule_fx(ret_delay, func() -> void:
					SoundManager.sfx("buff_gain", 1.24, -1.0)
					var e_stg: UnitStageCard = _get_stage_by_unit_id(from_eid)
					var e_pos: Vector2 = e_stg.get_vfx_center_global() if e_stg != null else (_enemies_box.global_position + _enemies_box.size * 0.5)
					var q_pos: Vector2 = _fool_quiver_widget.get_quiver_global_center() if (_fool_quiver_widget != null and _fool_quiver_widget.visible) else _hero_stage.get_vfx_center_global()
					_vfx_layer.play_arrow_flight(e_pos, q_pos, true)
					if e_stg != null and _controller != null and _controller.state != null:
						e_stg.set_impaled_hit_counter(int(_controller.state.enemy_impaled_hit_counter.get(from_eid, 0)))
					if _fool_quiver_widget != null and _controller != null and _controller.state != null:
						_fool_quiver_widget.sync_quiver(_controller.state.arrows_ui_unlocked, _controller.state.arrows_available, _controller.state.max_arrows)
						_fool_quiver_widget.play_pulse()
					var reason_tag: String = "震落归袋!" if ret_reason == "hit_shake" else ("击杀归袋!" if ret_reason.begins_with("kill") else "拔箭归袋!")
					_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(-42, -52), "↙ %s +%d箭" % [reason_tag, ret_cnt], Color("#34d399"), 23)
				)
			"poker_suit_bonus":
				var pk_kind: String = str(ev.get("kind", "flush"))
				var pk_lbl: String = str(ev.get("label", "同花彩金！"))
				_push_log("【扑克花色】%s" % pk_lbl)
				var pk_delay: float = maxf(0.10, last_player_impact_t if has_player_attack_dmg else player_phase_base_t + 0.08)
				_schedule_fx(pk_delay, func() -> void:
					SoundManager.sfx("relic_trigger" if pk_kind == "royal_four" else "energy_gain", 1.18, -0.5)
					var p_col: Color = Color("#fde047") if pk_kind == "royal_four" else Color("#fbbf24")
					_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(18, -94), pk_lbl, p_col, 26 if pk_kind == "royal_four" else 23)
				)
			"swordbox_changed":
				var sb_act: String = str(ev.get("action", ""))
				var sb_sh: int = int(ev.get("sheathed", 0))
				var sb_un: int = int(ev.get("unsheathed", 0))
				var sb_mx: int = int(ev.get("max_swords", 3))
				var sb_cnt: int = int(ev.get("count", 1))
				var sb_delay: float = maxf(0.04, player_phase_base_t)
				_schedule_fx(sb_delay, func() -> void:
					if _swordbox_widget != null and _controller != null and _controller.state != null:
						var cb: int = _controller.state.player.get_status("sword_chase_bonus") if _controller.state.player != null else 0
						_swordbox_widget.sync_swordbox(_controller.state.swordbox_ui_unlocked, sb_sh, sb_un, sb_mx, cb)
						_swordbox_widget.play_pulse()
					if sb_act == "shatter":
						SoundManager.sfx("shield_break", 1.25, -0.5)
						_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(-36, -68), "⚔ 碎剑×%d! +断剑残片" % sb_cnt, Color("#fb923c"), 23)
					elif sb_act == "forge":
						SoundManager.sfx("relic_trigger", 1.18, -1.0)
						_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(-36, -68), "⚒ 铸剑+%d (%d/%d)" % [sb_cnt, sb_sh + sb_un, sb_mx], Color("#fde047"), 22)
				)
			"flying_sword_chase":
				var ch_tid: String = str(ev.get("target_id", ""))
				var ch_cnt: int = maxi(1, int(ev.get("swords", 1)))
				var ch_tot: int = int(ev.get("total_damage", ch_cnt * 2))
				_push_log("【出鞘飞剑】%d 把飞剑破空追击（共 %d 穿刺）" % [ch_cnt, ch_tot])
				var ch_delay: float = maxf(0.08, last_player_impact_t + 0.04 if has_player_attack_dmg else player_phase_base_t + 0.06)
				max_vital_t = maxf(max_vital_t, ch_delay + 0.28)
				_schedule_fx(ch_delay, func() -> void:
					SoundManager.sfx("slash_light", 1.42, -1.0)
					var launch_pos: Vector2 = _swordbox_widget.get_unsheathed_launch_global() if (_swordbox_widget != null and _swordbox_widget.visible) else (_hero_stage.get_vfx_center_global() + Vector2(64.0, -48.0))
					var t_stg_c: UnitStageCard = _get_stage_by_unit_id(ch_tid)
					var t_pos_c: Vector2 = t_stg_c.get_vfx_center_global() if t_stg_c != null else (_enemies_box.global_position + _enemies_box.size * 0.5)
					_vfx_layer.play_flying_sword_chase(launch_pos, t_pos_c, ch_cnt)
				)
			"sword_mark_burst":
				var bm_tid: String = str(ev.get("target_id", ev.get("unit_id", "")))
				var bm_dmg: int = int(ev.get("damage", 12))
				var bm_en: int = int(ev.get("energy_gained", 1))
				_push_log("【剑痕崩裂】无视格挡直伤 %d 点，恢复 %d 点能量！" % [bm_dmg, bm_en])
				var bm_delay: float = maxf(0.10, last_player_impact_t + 0.08 if has_player_attack_dmg else player_phase_base_t + 0.08)
				max_vital_t = maxf(max_vital_t, bm_delay + 0.26)
				_schedule_fx(bm_delay, func() -> void:
					SoundManager.sfx("energy_gain", 1.20, -0.5)
					var bm_stg: UnitStageCard = _get_stage_by_unit_id(bm_tid)
					var bm_pos: Vector2 = bm_stg.get_vfx_center_global() if bm_stg != null else (_enemies_box.global_position + _enemies_box.size * 0.5)
					_floating_text.spawn_text(bm_pos + Vector2(0, -66), "⚔ 剑痕崩裂 -%d! +%d能量" % [bm_dmg, bm_en], Color("#22d3ee"), 25)
				)
			"relic_triggered":
				var r_id: String = str(ev.get("relic_id", ""))
				var r_name: String = str(ev.get("relic_name", "宝物"))
				var r_txt: String = str(ev.get("text", ""))
				_push_log("【宝物】%s：%s" % [r_name, r_txt])
				SoundManager.sfx("relic_trigger", 1.0, -1.5)
				var rw: RelicBadgeWidget = _relic_widgets_by_id.get(r_id, null)
				if rw != null and is_instance_valid(rw):
					rw.play_trigger_pulse()
			"block_gained":
				var uid_blk: String = str(ev.get("unit_id", ""))
				var is_player: bool = (uid_blk == "player")
				var blk: int = int(ev.get("amount", 0))
				var total_blk: int = int(ev.get("total_block", ev.get("block", blk)))
				_push_log("%s获得 %d 点护甲" % ["你" if is_player else "敌人", blk])
				var blk_delay: float = fx_timeline if (in_enemy_phase and not is_player) else player_phase_base_t
				if in_enemy_phase and not is_player:
					fx_timeline += 0.34
				max_vital_t = maxf(max_vital_t, blk_delay + 0.22)
				_schedule_fx(blk_delay, func() -> void:
					var stage: UnitStageCard = _get_stage_by_unit_id(uid_blk)
					if stage != null:
						if not is_player or played_card_type != "attack":
							stage.play_defend_stance()
						# 等举盾动作沉身到位瞬间（+0.12s）才跳出护盾光效、标志性铁盾钟鸣与蓝盾数字
						_schedule_fx(0.12, func() -> void:
							SoundManager.sfx("block_gain", 1.0 if is_player else 0.92)
							_apply_unit_visual_vitals(uid_blk, -1, total_blk)
							var center: Vector2 = stage.get_vfx_center_global()
							_vfx_layer.play_shield_gain(center)
							_floating_text.spawn_text(center + Vector2(0, -68), "+%d 护甲" % blk, Color("#38bdf8"), 26)
						)
				)
			"enemy_dormant":
				var d_eid: String = str(ev.get("enemy_id", ""))
				var d_name: String = str(ev.get("enemy_name", "敌人"))
				var d_reason: String = str(ev.get("reason", ""))
				var d_txt: String = "进化重生蓄力中!" if d_reason == "boss_respawn" else "假死休眠(2回合复活)!"
				_push_log("【%s】%s" % [d_name, d_txt])
				var dorm_delay: float = maxf(last_player_impact_t, fx_timeline)
				max_vital_t = maxf(max_vital_t, dorm_delay + 0.24)
				_schedule_fx(dorm_delay, func() -> void:
					var d_stg: UnitStageCard = _get_stage_by_unit_id(d_eid)
					_apply_unit_visual_vitals(d_eid, 0, 0)
					if d_stg != null:
						_floating_text.spawn_text(d_stg.get_vfx_center_global() + Vector2(0, -82), d_txt, Color("#c084fc"), 25)
				)
			"enemies_spawned":
				var sp_src_name: String = str(ev.get("source_name", "敌人"))
				var sp_cnt: int = int(ev.get("count", 0))
				_push_log("【%s】寄生分裂！涌出 %d 只扭动虫！" % [sp_src_name, sp_cnt])
				var sp_delay: float = maxf(last_player_impact_t + 0.14, 0.22)
				max_vital_t = maxf(max_vital_t, sp_delay + 0.30)
				_schedule_fx(sp_delay, func() -> void:
					_rebuild_enemy_stages()
					if _controller != null and _controller.state != null:
						var h_ref: UnitState = _controller.state.player
						for si in range(_controller.state.enemies.size()):
							if si < _enemy_stages.size():
								_enemy_stages[si].sync_unit(_controller.state.enemies[si], h_ref, false)
					var sp_center: Vector2 = _enemies_box.global_position + _enemies_box.size * 0.5
					_vfx_layer.play_power_surge(sp_center, true)
					_floating_text.spawn_text(sp_center + Vector2(0, -72), "寄生爆裂！涌出 %d 只！" % sp_cnt, Color("#d8b4fe"), 28)
				)
			"enemy_revived":
				var r_eid: String = str(ev.get("enemy_id", ""))
				var r_name: String = str(ev.get("enemy_name", "敌人"))
				var r_hp: int = int(ev.get("hp", 0))
				var is_boss_p: bool = bool(ev.get("is_boss_phase", false))
				_push_log("【%s】复活！（生命 %d）" % [r_name, r_hp])
				var rev_delay: float = fx_timeline if in_enemy_phase else 0.0
				if in_enemy_phase:
					fx_timeline += 0.48
				max_vital_t = maxf(max_vital_t, rev_delay + 0.28)
				_schedule_fx(rev_delay, func() -> void:
					var r_stg: UnitStageCard = _get_stage_by_unit_id(r_eid)
					if r_stg != null:
						r_stg.play_cast_motion(true)
						_vfx_layer.play_power_surge(r_stg.get_vfx_center_global(), true)
					_schedule_fx(0.16, func() -> void:
						_apply_unit_visual_vitals(r_eid, r_hp, 0)
						if r_stg != null:
							_floating_text.spawn_text(r_stg.get_vfx_center_global() + Vector2(0, -90), "进化复活 %dHP!" % r_hp if is_boss_p else "接续复活 +%d!" % r_hp, Color("#4ade80"), 28)
					)
				)
			"card_created":
				if str(ev.get("card_type", "")) == "status":
					var bkey: String = ("enemy_%d" % enemy_actors_seen) if in_enemy_phase else "player"
					if not status_batches.has(bkey):
						status_batches[bkey] = []
						status_batch_order.append(bkey)
						var s_base: float = fx_timeline if in_enemy_phase else maxf(0.16, last_player_impact_t)
						status_batch_delay[bkey] = s_base
						if in_enemy_phase:
							fx_timeline += 0.30
							_next_draw_delay = maxf(_next_draw_delay, s_base + 0.56)
					(status_batches[bkey] as Array).append(ev.duplicate(true))
			"status_card_added":
				var sc_name: String = str(ev.get("card_name", "状态牌"))
				var sc_cnt: int = int(ev.get("count", 1))
				var sc_pile: String = str(ev.get("pile", "discard"))
				var pile_cn: String = "抽牌堆" if sc_pile == "draw" else ("手牌" if sc_pile == "hand" else "弃牌堆")
				_push_log("%s被加入 %d 张【%s】！" % [pile_cn, sc_cnt, sc_name])
				var sc_delay: float = fx_timeline if in_enemy_phase else maxf(0.16, last_player_impact_t)
				_schedule_fx(sc_delay, func() -> void:
					_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(0, -104), "+%d张 %s!" % [sc_cnt, sc_name], Color("#fb923c"), 24)
				)
			"artifact_blocked":
				var ab_uid: String = str(ev.get("unit_id", ""))
				_push_log("人工制品抵消了负面状态！")
				var ab_delay: float = fx_timeline if in_enemy_phase else (last_player_impact_t if has_player_attack_dmg else 0.16)
				_schedule_fx(ab_delay, func() -> void:
					var stg: UnitStageCard = _get_stage_by_unit_id(ab_uid)
					if stg != null:
						_floating_text.spawn_text(stg.get_vfx_center_global() + Vector2(0, -86), "人工制品抵消!", Color("#7dd3fc"), 22)
				)
			"status_changed":
				var st_copy: Dictionary = ev.duplicate(true)
				var st_trig: String = str(st_copy.get("trigger", ""))
				var st_delay: float = 0.0
				if in_enemy_phase:
					st_delay = fx_timeline + (0.04 if st_trig == "enemy_action" else 0.02)
					if st_trig in ["ritual", "nemesis"]:
						fx_timeline += 0.24
				elif has_player_attack_dmg:
					# 玩家攻击牌附带的状态（如痛击易伤、涂毒、滑溜抵消、镀层裂纹、惊醒、仪式兽破防眩晕）：严格对齐到攻击命中瞬间！
					st_delay = maxf(player_phase_base_t + 0.14, last_player_impact_t)
				elif st_trig == "rupture":
					st_delay = maxf(player_phase_base_t + 0.22, last_player_impact_t + 0.08)
				else:
					# 纯技能/能力牌状态施加：对齐到施法动作释能瞬间（0.16s）
					st_delay = player_phase_base_t + 0.16
				max_vital_t = maxf(max_vital_t, st_delay + 0.16)
				_schedule_fx(st_delay, func() -> void: _handle_status_vfx(st_copy))
			"enemy_intent_updated":
				var iu_eid: String = str(ev.get("enemy_id", ""))
				var iu_delay: float = fx_timeline + 0.10 if in_enemy_phase else maxf(0.18, last_player_impact_t)
				max_vital_t = maxf(max_vital_t, iu_delay + 0.08)
				_schedule_fx(iu_delay, func() -> void:
					_apply_enemy_visual_intent(iu_eid)
				)
			"card_exhausted":
				var reason: String = str(ev.get("reason", ""))
				var exh_uid: int = int(ev.get("card_uid", -1))
				var exh_name: String = str(ev.get("card_name", ""))
				_push_log("【%s】已被消耗销毁" % exh_name)
				if reason == "exhaust_self":
					played_is_exhaust_self = true
					SoundManager.sfx("card_exhaust")
				elif exh_uid != _manual_exhausted_uid:
					var exh_delay: float = float(exhaust_burst_idx) * 0.06
					exhaust_burst_idx += 1
					_schedule_fx(exh_delay, func() -> void:
						SoundManager.sfx("card_exhaust")
					)
					if _pending_card_snaps.has(exh_uid):
						var esnap: Dictionary = _pending_card_snaps[exh_uid]
						var epos: Vector2 = esnap["center_global"]
						_play_card_pos_vfx_preset("card_exhaust_dissolve", epos, exh_delay)
						_flight_layer.fly_to_exhaust(
							esnap["def"],
							_card_db,
							str(esnap.get("desc", "")),
							epos,
							float(esnap.get("rotation_deg", 0.0)),
							esnap.get("scale", Vector2.ONE),
							_get_pile_center(_exhaust_pile_btn),
							func() -> void: _pulse_pile_button(_exhaust_pile_btn),
							exh_delay
						)
						_floating_text.spawn_text(epos + Vector2(0, -64), "消耗销毁!", Color("#f472b6"), 22)
					else:
						_play_card_pos_vfx_preset("card_exhaust_dissolve", _get_pile_center(_exhaust_pile_btn) + Vector2(-40, -60), exh_delay)
			"card_transformed":
				var tr_uid: int = int(ev.get("card_uid", -1))
				var from_name: String = str(ev.get("from_card_name", "手牌"))
				var into_name: String = str(ev.get("into_card_name", "新牌"))
				_push_log("【%s】变化为【%s】！" % [from_name, into_name])
				var tr_delay: float = float(transform_burst_idx) * 0.07
				transform_burst_idx += 1
				var tr_pos: Vector2 = Vector2(get_viewport_rect().size.x * 0.5, get_viewport_rect().size.y - 165.0)
				if _pending_card_snaps.has(tr_uid):
					tr_pos = _pending_card_snaps[tr_uid]["center_global"]
				_play_card_pos_vfx_preset("card_transform_morph", tr_pos, tr_delay)
				_floating_text.spawn_text(tr_pos + Vector2(0, -78), "变化为【%s】!" % into_name, Color("#fde047"), 23)
			"power_activated":
				played_is_power = true
				var pname: String = str(ev.get("card_name", ""))
				_push_log("能力【%s】已持续生效！" % pname)
				var hc: Vector2 = _hero_stage.get_vfx_center_global()
				if not played_had_vfx_preset:
					_vfx_layer.play_power_surge(hc, true)
				_floating_text.spawn_text(hc + Vector2(0, -84), "【%s】激活!" % pname, Color("#fbbf24"), 26)
			"enemy_action_started":
				in_enemy_phase = true
				var cur_seq: int = enemy_actors_seen
				if enemy_actors_seen == 0:
					fx_timeline = maxf(fx_timeline, 0.28)
				else:
					fx_timeline += 0.42
				enemy_actors_seen += 1
				var ea_id: String = str(ev.get("enemy_id", ""))
				var ea_name: String = str(ev.get("enemy_name", "敌人"))
				var ea_move: String = str(ev.get("move_name", ""))
				cur_enemy_move_name = ea_move
				_push_log("%s 施展【%s】！" % [ea_name, ea_move])
				# 若本怪物施放非攻击/非格挡的纯粹施法招式（强化/削弱/咆哮/塞灼伤/治疗），立刻触发怪物施法动作！
				if not bool(enemy_has_dmg_or_blk.get(cur_seq, false)) and ea_move != "眩晕" and ea_move != "沉睡中":
					var cast_delay: float = fx_timeline
					fx_timeline += 0.34
					_schedule_fx(cast_delay, func() -> void:
						var estg: UnitStageCard = _get_stage_by_unit_id(ea_id)
						if estg != null:
							estg.play_cast_motion(true)
							_vfx_layer.play_power_surge(estg.get_vfx_center_global(), false)
					)
			"combat_ended":
				var res: String = str(ev.get("result", ""))
				_push_log("战斗胜利！" if res == "victory" else "战斗失败...")
				var death_finish_t: float = maxf(fx_timeline, player_phase_base_t + float(player_hit_idx) * 0.28) + 1.35
				_pending_result_delay = maxf(_pending_result_delay, death_finish_t)

	# 统一派发新生成状态牌的《杀戮尖塔》中央亮相 -> 飞入目标牌堆（抽牌堆 / 弃牌堆 / 手牌）演出
	for bkey in status_batch_order:
		var s_items: Array = status_batches.get(bkey, [])
		if s_items.is_empty():
			continue
		var s_base_delay: float = float(status_batch_delay.get(bkey, 0.14))
		var vp_sz: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(1280.0, 720.0)
		var total_n: int = s_items.size()
		var step_x: float = 0.0 if total_n <= 1 else minf(164.0, maxf(68.0, (vp_sz.x - 240.0) / float(total_n - 1)))
		var stagger: float = 0.055 if total_n <= 5 else 0.038
		var show_y: float = vp_sz.y * 0.39
		for k in range(total_n):
			var s_ev: Dictionary = s_items[k]
			var s_cid: String = str(s_ev.get("card_id", ""))
			var s_def: CardDefinition = _card_db.get_card(s_cid) if _card_db != null else null
			if s_def == null:
				continue
			var s_upg: bool = bool(s_ev.get("upgraded", false))
			var s_pile: String = str(s_ev.get("pile", "discard"))
			var s_uid: int = int(s_ev.get("card_uid", -1))
			var offset_x: float = (float(k) - float(total_n - 1) * 0.5) * step_x
			var show_global := Vector2(vp_sz.x * 0.5 + offset_x, show_y)
			var card_delay: float = s_base_delay + float(k) * stagger
			var dest_global: Vector2 = _get_pile_center(_discard_pile_btn)
			var on_arr: Callable = func() -> void: _pulse_pile_button(_discard_pile_btn)
			if s_pile == "draw":
				dest_global = _get_pile_center(_draw_pile_btn)
				on_arr = func() -> void: _pulse_pile_button(_draw_pile_btn)
			elif s_pile == "hand":
				dest_global = _hand_arc.get_hand_drop_center_global()
				on_arr = Callable()
				if s_uid >= 0:
					_pending_showcase_hand_delays[s_uid] = maxf(0.12, card_delay + CardFlightLayer.CREATED_SHOWCASE_DURATION - 0.06)
			var s_desc: String = DamageCalculator.format_card_description(s_def, _controller.state.player if _controller != null and _controller.state != null else null, null, null, null, s_upg)
			_flight_layer.fly_created_card_showcase(s_def, _card_db, s_desc, show_global, dest_global, s_pile, on_arr, card_delay, s_upg)

	# 统一派发聚合后的群杀同步波次（每一波一次性放群杀大特效 + 全怪同一瞬间受击，绝不挨个打击！）
	for w_key in aoe_wave_order:
		var batch_raw: Array = aoe_wave_batches.get(w_key, [])
		if batch_raw.is_empty():
			continue
		var batch_copy: Array[Dictionary] = []
		for b_ev in batch_raw:
			batch_copy.append(b_ev)
		var wm: Dictionary = aoe_wave_meta.get(w_key, {})
		var w_cid: String = str(wm.get("card_id", _last_played_card_id))
		var w_idx: int = int(wm.get("wave_idx", 0))
		var w_delay: float = float(aoe_wave_delay.get(w_key, 0.0))
		_schedule_fx(w_delay, func() -> void: _handle_aoe_damage_wave(batch_copy, w_cid, w_idx))

	# 整条时间轴演完后执行一次最终权威血量/护甲同步（确保回合末清甲、毒伤预测绿段 100% 与逻辑引擎严丝合缝）
	if defer_vitals_now:
		var finalize_delay: float = maxf(max_vital_t, fx_timeline) + 0.18
		_schedule_fx(finalize_delay, func() -> void:
			if my_vital_gen == _vital_timeline_gen:
				_sync_all_units_authoritative()
		)

	# 根据刚打出卡牌的实际去向，发射对应的无缝飞行动画
	if played_uid != -1 and _pending_card_snaps.has(played_uid):
		var snap: Dictionary = _pending_card_snaps[played_uid]
		if played_is_suspended:
			_pending_source_card_snap = snap
		else:
			_launch_played_card_flight(snap, played_is_power, played_is_exhaust_self)
	_pending_card_snaps.clear()
	_manual_exhausted_uid = -1


func _play_card_pos_vfx_preset(preset_id: String, card_pos_global: Vector2, extra_delay: float = 0.0) -> void:
	if _vfx_db == null or not _vfx_db.has_preset(preset_id):
		_vfx_layer.play_exhaust_burn(card_pos_global)
		return
	var preset: Dictionary = _vfx_db.get_preset(preset_id)
	var vp: Vector2 = get_viewport_rect().size
	var primary_e_stage: UnitStageCard = _get_primary_enemy_stage()
	var anchors: Dictionary = {
		"card": card_pos_global,
		"self": _hero_stage.get_vfx_center_global(),
		"self_feet": _hero_stage.get_vfx_center_global() + Vector2(0.0, 96.0),
		"target": primary_e_stage.get_vfx_center_global(),
		"target_feet": primary_e_stage.get_vfx_center_global() + Vector2(0.0, 96.0),
		"arena": Vector2(vp.x * 0.5, vp.y * 0.44)
	}
	_vfx_layer.play_preset(preset, anchors, extra_delay)


func _play_card_vfx_preset(preset_id: String, card_target: String, extra_delay: float = 0.0) -> void:
	var preset: Dictionary = _vfx_db.get_preset(preset_id)
	if preset.is_empty():
		return
	var hero_center: Vector2 = _hero_stage.get_vfx_center_global()
	var enemy_center: Vector2 = _get_primary_enemy_stage().get_vfx_center_global()
	var hero_feet: Vector2 = hero_center + Vector2(0.0, 96.0)
	var enemy_feet: Vector2 = enemy_center + Vector2(0.0, 96.0)
	var vp: Vector2 = get_viewport_rect().size
	var arena_center := Vector2(vp.x * 0.5, vp.y * 0.44)
	# 语义自适应锚点：同一通用特效既可配置给攻击敌人的牌，也可配置给施放自身的技能/能力牌
	var is_self_card: bool = (card_target == "self")
	var anchors: Dictionary = {
		"self": hero_center,
		"self_feet": hero_feet,
		"target": hero_center if is_self_card else enemy_center,
		"target_feet": hero_feet if is_self_card else enemy_feet,
		"arena": arena_center
	}
	_vfx_layer.play_preset(preset, anchors, extra_delay)


func _launch_played_card_flight(snap: Dictionary, is_power: bool, is_exhaust: bool) -> void:
	var def: CardDefinition = snap["def"]
	var desc: String = str(snap.get("desc", ""))
	var start_g: Vector2 = snap["center_global"]
	var start_r: float = float(snap.get("rotation_deg", 0.0))
	var start_s: Vector2 = snap.get("scale", Vector2.ONE)
	var vp: Vector2 = get_viewport_rect().size

	if is_power:
		_flight_layer.fly_power_to_hero(
			def, _card_db, desc, start_g, start_r, start_s,
			_hero_stage.get_vfx_center_global()
		)
	elif is_exhaust:
		_play_card_pos_vfx_preset("card_exhaust_dissolve", start_g + Vector2(0, -32), 0.0)
		_flight_layer.fly_to_exhaust(
			def, _card_db, desc, start_g, start_r, start_s,
			_get_pile_center(_exhaust_pile_btn),
			func() -> void: _pulse_pile_button(_exhaust_pile_btn)
		)
	else:
		var mid_g := Vector2(vp.x * 0.50, vp.y * 0.42)
		if def.target == "enemy":
			mid_g = _get_primary_enemy_stage().get_vfx_center_global().lerp(Vector2(vp.x * 0.5, vp.y * 0.42), 0.45)
		_flight_layer.fly_play_to_discard(
			def, _card_db, desc, start_g, start_r, start_s, mid_g,
			_get_pile_center(_discard_pile_btn),
			func() -> void: _pulse_pile_button(_discard_pile_btn)
		)


func _apply_hero_role_visuals(role_id: String, deck_ids: Array[String]) -> void:
	## Phase 6.1：按所选角色切换战斗英雄专属全身形象与近/远程风格；套牌自由构筑模式也按卡组流派自动选配！
	var resolved_id: String = role_id
	if not ROLE_BATTLE_VISUALS.has(resolved_id):
		# 根据卡组主导流派智能匹配最具代表性的英雄形象与近/远程风格
		var poison_c: int = 0
		var shiv_c: int = 0
		var block_c: int = 0
		var exhaust_c: int = 0
		var silent_c: int = 0
		var ironclad_c: int = 0
		if _card_db != null:
			for raw_id in deck_ids:
				var cid: String = CardSynergyService.strip_upgrade_suffix(raw_id)
				var d: CardDefinition = _card_db.get_card(cid)
				if d == null:
					continue
				if d.get_card_pool() == "ironclad":
					ironclad_c += 1
				if d.get_card_pool() == "silent":
					silent_c += 1
				if d.has_tag("poison"):
					poison_c += 1
				if d.has_tag("shiv") or d.has_tag("discard"):
					shiv_c += 1
				if d.has_tag("block"):
					block_c += 1
				if d.has_tag("exhaust") or d.has_tag("self_damage"):
					exhaust_c += 1
		if poison_c >= 2:
			resolved_id = "plague_alchemist"
		elif shiv_c >= 2:
			resolved_id = "serpent_reaper"
		elif block_c >= 3 and silent_c > deck_ids.size() / 2:
			resolved_id = "aegis_phantom"
		elif ironclad_c > deck_ids.size() / 2:
			resolved_id = "classic_ironclad"
		elif exhaust_c >= 2:
			resolved_id = "inferno_warden"
		elif silent_c > deck_ids.size() / 2:
			resolved_id = "shadow_blade"
		else:
			resolved_id = "classic_ironclad"

	var cfg: Dictionary = ROLE_BATTLE_VISUALS.get(resolved_id, ROLE_BATTLE_VISUALS["cinder_breaker"])
	_hero_combat_style = str(cfg.get("style", "melee_cleave"))
	_hero_theme_color = Color(str(cfg.get("color", "#f97316")))
	if _hero_stage != null:
		var sp_fallback: String = str(cfg.get("sprite", "res://assets/art/heroes/battle_raine.jpg"))
		var sp_path: String = AssetRegistry.resolve_character_path(resolved_id, sp_fallback)
		if sp_path.is_empty():
			sp_path = str(cfg.get("fallback_svg", "res://assets/art/heroes/battle_raine.svg"))
		var km: int = int(cfg.get("key_mode", 0))
		_hero_stage.set_hero_appearance(sp_path, _hero_theme_color, km)


var _last_played_card_id: String = ""


func _get_hero_attack_impact_delay(cid: String) -> float:
	if SPECIAL_AOE_CARDS.has(cid):
		return UnitStageCard.get_attack_impact_delay("aoe_whirl")
	if SPECIAL_HEAVY_SLAM_CARDS.has(cid) or _hero_combat_style == "melee_heavy":
		return UnitStageCard.get_attack_impact_delay("melee_heavy_slam")
	if SPECIAL_FLASH_DASH_CARDS.has(cid) or _hero_combat_style == "melee_slash":
		return UnitStageCard.get_attack_impact_delay("melee_flash_dash")
	if _hero_combat_style.begins_with("ranged"):
		return UnitStageCard.get_attack_impact_delay("ranged_attack")
	return UnitStageCard.get_attack_impact_delay("melee_lunge")


func _get_aoe_impact_delay(card_id: String) -> float:
	var style: String = _resolve_aoe_vfx_style(card_id)
	if style == "dagger_rain" or style == "poison_wave":
		return UnitStageCard.get_attack_impact_delay("ranged_attack")
	return UnitStageCard.get_attack_impact_delay("aoe_whirl")


func _play_hero_attack_motion(cid: String) -> void:
	if _hero_stage == null:
		return
	if SPECIAL_AOE_CARDS.has(cid):
		_hero_stage.play_special_card_action("aoe_whirl", _hero_theme_color)
	elif SPECIAL_HEAVY_SLAM_CARDS.has(cid) or _hero_combat_style == "melee_heavy":
		_hero_stage.play_melee_heavy_slam(1.0, _hero_theme_color)
	elif SPECIAL_FLASH_DASH_CARDS.has(cid) or _hero_combat_style == "melee_slash":
		_hero_stage.play_melee_flash_dash(1.0, _hero_theme_color)
	elif _hero_combat_style.begins_with("ranged"):
		_hero_stage.play_ranged_attack(1.0, _hero_theme_color)
	else:
		_hero_stage.play_attack_lunge(1.0)


func _is_ranged_enemy_move(move_name: String) -> bool:
	for kw in ["激光", "射线", "光束", "炮", "火", "焰", "酸", "毒", "泡", "弹", "咒", "雷", "电", "光", "球", "箭", "喷", "射", "灵", "法", "墨", "风", "啸", "波", "息", "雾", "针", "刺", "孢子", "气", "凝视", "尖叫", "鸣叫", "吐", "蜂", "爆"]:
		if move_name.contains(kw):
			return true
	return false


func _resolve_aoe_vfx_style(card_id: String) -> String:
	var cid: String = CardSynergyService.strip_upgrade_suffix(card_id)
	if cid in ["dagger_spray", "grand_finale", "shiv", "fan_of_knives", "storm_of_steel", "speedster"]:
		return "dagger_rain"
	if cid in ["thunderclap"]:
		return "thunder"
	if cid in ["conflagration", "inferno", "inferno_aoe", "howl_from_beyond", "pacts_end"]:
		return "fire_wave"
	if cid in ["outbreak", "corrosive_wave", "noxious_fumes", "bubble_bubble"]:
		return "poison_wave"
	return "cleave"


func _handle_aoe_damage_wave(wave_events: Array[Dictionary], aoe_card_id: String, wave_idx: int) -> void:
	## Phase 6.3.8 群杀同步波次演出：
	## 1) 英雄做一次霸气群杀挥砍/旋风动作 + 一次性发射整片敌阵专属群杀全屏大特效；
	## 2) 命中瞬间（+0.14s）本波全部怪物 100% 同一帧同步扣血/白闪/震退/飘字，绝不挨个打击！
	if wave_events.is_empty():
		return
	var style: String = _resolve_aoe_vfx_style(aoe_card_id)
	var heavy_wave: bool = false
	var target_centers: Array[Vector2] = []
	for ev in wave_events:
		var tgt_id: String = str(ev.get("target_id", ""))
		var stg: UnitStageCard = _get_stage_by_unit_id(tgt_id)
		if stg != null:
			target_centers.append(stg.get_vfx_center_global())
		var raw_a: int = int(ev.get("raw_amount", 0))
		var hp_d: int = int(ev.get("hp_damage", 0))
		var blk_d: int = int(ev.get("blocked", 0))
		var rem_b: int = int(ev.get("target_block", 0))
		if raw_a >= 12 or hp_d >= 12 or (blk_d > 0 and rem_b == 0):
			heavy_wave = true

	# 群攻同步波次：英雄统一前冲后在所有敌方命中点同步触发 VFXPlayer 序列帧、闪白、顿帧、微震与跳字（保留雷霆/飞刀雨/毒浪专属群杀特写）
	var hero_center: Vector2 = _hero_stage.get_vfx_center_global()
	var impact_delay: float = _get_aoe_impact_delay(aoe_card_id)
	if _hero_stage != null:
		_hero_stage.play_attack_lunge(1.0)
	if style in ["dagger_rain", "thunder", "poison_wave", "fire_wave"]:
		var cap_targets: Array[Vector2] = target_centers.duplicate()
		_schedule_fx(0.02, func() -> void:
			_vfx_layer.play_aoe_sweep(hero_center + Vector2(36.0, -8.0), cap_targets, style, heavy_wave, wave_idx)
		)

	var captured_events: Array[Dictionary] = wave_events.duplicate(true)
	_schedule_fx(impact_delay, func() -> void:
		var any_killed: bool = false
		var any_heavy: bool = heavy_wave
		var any_shield_broken: bool = false
		var any_hp_dmg: bool = false
		var any_blocked_all: bool = false
		for ev in captured_events:
			var tgt_id: String = str(ev.get("target_id", ""))
			var raw_amt: int = int(ev.get("raw_amount", 0))
			var blocked: int = int(ev.get("blocked", 0))
			var hp_dmg: int = int(ev.get("hp_damage", 0))
			var rem_block: int = int(ev.get("target_block", 0))
			var target_hp_after: int = int(ev.get("target_hp", 1))
			var shield_broken: bool = (blocked > 0 and rem_block == 0)
			if shield_broken:
				any_shield_broken = true
			if hp_dmg > 0:
				any_hp_dmg = true
			elif blocked > 0:
				any_blocked_all = true
			var defender_stage: UnitStageCard = _get_stage_by_unit_id(tgt_id)
			var def_center: Vector2 = defender_stage.get_vfx_center_global() if defender_stage != null else Vector2(880.0, 320.0)
			var jitter := Vector2(randf_range(-18.0, 18.0), randf_range(-8.0, 8.0))

			_apply_unit_visual_vitals(tgt_id, target_hp_after, rem_block)
			if target_hp_after <= 0 and defender_stage != null:
				var is_dormant_now: bool = false
				if _controller != null and _controller.state != null:
					for e_chk in _controller.state.enemies:
						if e_chk.id == tgt_id and e_chk.is_dormant:
							is_dormant_now = true
							break
				if not is_dormant_now:
					any_killed = true
					defender_stage.play_death_animation()
					_spawn_combat_vfx("hit_spark", def_center, Color("#fde047"), 1.25)
					_floating_text.spawn_text(def_center + Vector2(0, -102), "击破!", Color("#fde047"), 30)

			if hp_dmg == 0 and blocked > 0:
				_spawn_combat_vfx("shield_burst", def_center + jitter * 0.3, Color("#38bdf8"), 1.0)
				if defender_stage != null:
					defender_stage.play_hit_shake(false, Color(0.75, 0.95, 1.0, 1.0), true)
				_floating_text.spawn_text(def_center + Vector2(jitter.x, -72 + jitter.y), "格挡 %d!" % blocked, Color("#38bdf8"), 26)
			else:
				if shield_broken:
					_spawn_combat_vfx("shield_burst", def_center, Color("#7dd3fc"), 1.2)
					_floating_text.spawn_text(def_center + Vector2(jitter.x * 0.5, -104), "破盾!", Color("#7dd3fc"), 25)
				var vfx_key: String = "poison_burst" if style == "poison_wave" else "heavy_cleave"
				var vfx_tint: Color = Color("#4ade80") if style == "poison_wave" else (Color("#7dd3fc") if style == "thunder" else Color.WHITE)
				_spawn_combat_vfx(vfx_key, def_center + jitter * 0.25, vfx_tint, 1.18 if any_heavy else 1.02)
				if defender_stage != null:
					defender_stage.play_hit_shake(any_heavy or raw_amt >= 12, Color(1.0, 0.99, 0.96, 1.0))
				var dmg_col: Color = Color("#fde047") if style == "thunder" else (Color("#4ade80") if style == "poison_wave" else Color("#fb923c"))
				_floating_text.spawn_text(def_center + Vector2(jitter.x, -68 + jitter.y), "-%d!" % hp_dmg, dmg_col, 34 if any_heavy else 29)

		# 群攻命中瞬间同步一次完整横扫打击音 + 顿帧 + Camera2D 微震
		SoundManager.sfx("hit_aoe", 1.0 + minf(0.24, float(wave_idx) * 0.07))
		if style == "poison_wave":
			SoundManager.sfx("poison_apply", 1.0, -2.0)
		elif style == "thunder" or style == "fire_wave":
			SoundManager.sfx("magic_cast", 1.0, -2.5)
		if any_shield_broken:
			SoundManager.sfx("block_break", 1.0, -0.5)
		elif not any_hp_dmg and any_blocked_all:
			SoundManager.sfx("block_hit")
		if any_killed:
			SoundManager.sfx("enemy_die", 1.0, 0.5)

		_trigger_hit_stop(0.08, 0.04)
		_shake_screen(6.0, 0.12)
	)

	for ev in wave_events:
		var tgt_id: String = str(ev.get("target_id", ""))
		var raw_amt: int = int(ev.get("raw_amount", 0))
		var blocked: int = int(ev.get("blocked", 0))
		var hp_dmg: int = int(ev.get("hp_damage", 0))
		var tgt_name: String = "敌人"
		for e in _controller.state.enemies:
			if e.id == tgt_id:
				tgt_name = e.name
				break
		_push_log("群攻命中%s造成 %d 伤害（格挡 %d，扣血 %d）" % [tgt_name, raw_amt, blocked, hp_dmg])


func _handle_damage_vfx(ev: Dictionary) -> void:
	var src_id: String = str(ev.get("source_id", ""))
	var tgt_id: String = str(ev.get("target_id", ""))
	var target_is_player: bool = (tgt_id == "player")
	var raw_amt: int = int(ev.get("raw_amount", 0))
	var blocked: int = int(ev.get("blocked", 0))
	var hp_dmg: int = int(ev.get("hp_damage", 0))
	var rem_block: int = int(ev.get("target_block", 0))
	var shield_broken: bool = (blocked > 0 and rem_block == 0)
	var heavy: bool = (raw_amt >= 12 or hp_dmg >= 12 or shield_broken)

	var attacker_stage: UnitStageCard = _get_stage_by_unit_id(src_id)
	var defender_stage: UnitStageCard = _get_stage_by_unit_id(tgt_id)
	var lunge_dir: float = -1.0 if target_is_player else 1.0
	var def_center: Vector2 = defender_stage.get_vfx_center_global()
	var att_center: Vector2 = attacker_stage.get_vfx_center_global() if attacker_stage != null else def_center
	var jitter := Vector2(randf_range(-24.0, 24.0), randf_range(-10.0, 10.0))

	var is_poison_dmg: bool = (src_id == "poison")
	var ind_kind: String = str(ev.get("indirect_kind", ""))
	var is_thorns_dmg: bool = (src_id == "thorns" or ind_kind == "thorns")
	var is_steam_boom: bool = (ind_kind == "steam_eruption")
	var is_sleight_dmg: bool = (src_id == "sleight_of_flesh" or ind_kind == "sleight_of_flesh")
	var is_indirect_dmg: bool = is_poison_dmg or is_thorns_dmg or is_steam_boom or is_sleight_dmg or (src_id == "strangle")

	# 1. 全角色通用前冲打击：删除简陋几何飞线，攻击者贴图快速前冲 65px（0.08s）触发命中瞬间再弹性退回（0.15s）
	var impact_delay: float = 0.0
	if src_id != tgt_id and not is_indirect_dmg and attacker_stage != null:
		if target_is_player:
			attacker_stage.play_attack_lunge(lunge_dir)
			impact_delay = UnitCombatAnimator.ATTACK_LUNGE_DURATION_SEC
		else:
			_play_hero_attack_motion(_last_played_card_id)
			impact_delay = _get_hero_attack_impact_delay(_last_played_card_id)

	# 2. 前冲抵达命中点（0.08s）同步触发：受击闪白(flash_modifier=1.0, 0.08s渐隐) + 顿帧(0.08/0.04s) + 主Camera2D微震(6px/0.12s) + VFXPlayer序列帧 + 鲜明伤害跳字
	var target_hp_after: int = int(ev.get("target_hp", 1))
	var synced_osty: Dictionary = ev.get("synced_osty_ev", {})
	var hit_seq_idx: int = int(ev.get("hit_seq_idx", 0))
	var is_multi_hit: bool = bool(ev.get("is_multi_hit", false))
	_schedule_fx(impact_delay, func() -> void:
		if not synced_osty.is_empty():
			var od_amt: int = int(synced_osty.get("amount", 0))
			if _osty_widget != null:
				_osty_widget.sync_osty(true, int(synced_osty.get("osty_hp", 0)), int(synced_osty.get("osty_max_hp", 1)))
				_osty_widget.play_hit_flash()
			if od_amt > 0:
				_floating_text.spawn_text(_hero_stage.get_vfx_center_global() + Vector2(68, -22), "奥斯提代伤 -%d" % od_amt, Color("#f472b6"), 24)
		_apply_unit_visual_vitals(tgt_id, target_hp_after, rem_block)
		var unit_killed_now: bool = false
		if target_hp_after <= 0 and defender_stage != null:
			var is_dormant_now: bool = false
			if not target_is_player and _controller != null and _controller.state != null:
				for e_chk in _controller.state.enemies:
					if e_chk.id == tgt_id and e_chk.is_dormant:
						is_dormant_now = true
						break
			if not is_dormant_now:
				unit_killed_now = true
				defender_stage.play_death_animation()
				_spawn_combat_vfx("hit_spark", def_center, Color("#fde047"), 1.25)
				_floating_text.spawn_text(def_center + Vector2(0, -102), "力竭倒下..." if target_is_player else "击破!", Color("#f87171") if target_is_player else Color("#fde047"), 30)

		if is_poison_dmg:
			SoundManager.sfx("poison_tick")
			_spawn_combat_vfx("poison_burst", def_center, Color("#4ade80"), 0.95)
			defender_stage.play_hit_shake(false, Color(0.65, 1.0, 0.72, 1.0))
			_shake_screen(6.0, 0.12)
			_floating_text.spawn_text(def_center + Vector2(jitter.x, -70 + jitter.y), "毒 -%d" % hp_dmg, Color("#4ade80"), 28)
		elif is_thorns_dmg:
			SoundManager.sfx("block_hit" if (hp_dmg == 0 and blocked > 0) else "slash_light", 1.15)
			_spawn_combat_vfx("slash_arc", def_center, Color("#fb923c"), 0.92, target_is_player)
			defender_stage.play_hit_shake(false, Color(1.0, 0.99, 0.96, 1.0), hp_dmg == 0 and blocked > 0)
			_trigger_hit_stop(0.08, 0.04)
			_shake_screen(6.0, 0.12)
			var th_txt: String = "荆棘格挡 %d" % blocked if (hp_dmg == 0 and blocked > 0) else "荆棘反伤 -%d" % hp_dmg
			_floating_text.spawn_text(def_center + Vector2(jitter.x * 0.4, -76), th_txt, Color("#fb923c"), 26)
		elif is_steam_boom:
			SoundManager.sfx("magic_cast", 0.90)
			if hp_dmg == 0 and blocked > 0:
				SoundManager.sfx("block_hit")
			elif target_is_player and hp_dmg > 0:
				SoundManager.sfx("player_hurt")
			_spawn_combat_vfx("heavy_cleave", def_center, Color("#7dd3fc"), 1.2)
			defender_stage.play_hit_shake(true, Color(1.0, 0.99, 0.96, 1.0), hp_dmg == 0 and blocked > 0)
			_trigger_hit_stop(0.08, 0.04)
			_shake_screen(6.0, 0.12)
			var st_txt: String = "蒸汽爆破格挡 %d" % blocked if (hp_dmg == 0 and blocked > 0) else "蒸汽自爆 -%d!" % hp_dmg
			_floating_text.spawn_text(def_center + Vector2(0, -84), st_txt, Color("#7dd3fc"), 30)
		elif is_sleight_dmg:
			SoundManager.sfx("magic_cast", 1.12)
			_spawn_combat_vfx("power_aura", def_center, Color("#d8b4fe"), 1.0)
			defender_stage.play_hit_shake(false, Color(1.0, 0.99, 0.96, 1.0), hp_dmg == 0 and blocked > 0)
			_shake_screen(6.0, 0.12)
			var sf_txt: String = "血肉戏法格挡 %d" % blocked if (hp_dmg == 0 and blocked > 0) else "血肉戏法 -%d" % hp_dmg
			_floating_text.spawn_text(def_center + Vector2(jitter.x * 0.6, -78 + jitter.y), sf_txt, Color("#d8b4fe"), 27)
		elif hp_dmg == 0 and blocked > 0:
			SoundManager.sfx("block_hit")
			_spawn_combat_vfx("shield_burst", def_center + jitter * 0.35, Color("#38bdf8"), 1.0)
			defender_stage.play_hit_shake(false, Color(0.75, 0.95, 1.0, 1.0), true)
			_trigger_hit_stop(0.08, 0.04)
			_shake_screen(6.0, 0.12)
			_floating_text.spawn_text(def_center + Vector2(jitter.x, -72 + jitter.y), "格挡 %d!" % blocked, Color("#38bdf8"), 26)
		else:
			if shield_broken:
				SoundManager.sfx("block_break")
				_spawn_combat_vfx("shield_burst", def_center, Color("#7dd3fc"), 1.2)
				_floating_text.spawn_text(def_center + Vector2(jitter.x * 0.5, -104), "破盾!", Color("#7dd3fc"), 25)
			if target_is_player and hp_dmg > 0:
				SoundManager.sfx("player_hurt")
			elif not target_is_player:
				if is_multi_hit:
					SoundManager.sfx("hit_multi", 1.0 + minf(0.42, float(hit_seq_idx) * 0.08))
				elif heavy:
					SoundManager.sfx("hit_heavy")
				else:
					SoundManager.sfx("slash_light")
					if hp_dmg > 0:
						SoundManager.sfx("enemy_hurt", 1.0, -3.5)
			var vfx_key: String = "heavy_cleave" if heavy else "slash_arc"
			_spawn_combat_vfx(vfx_key, def_center + jitter * 0.25, Color.WHITE, 1.24 if heavy else 1.04, target_is_player)
			if target_is_player and hp_dmg > 0:
				_pulse_hero_hp_hud(true)
			defender_stage.play_hit_shake(heavy or (target_is_player and hp_dmg > 0), Color(1.0, 0.99, 0.96, 1.0))
			_trigger_hit_stop(0.08, 0.04)
			_shake_screen(6.0, 0.12)
			var dmg_col: Color = Color("#f87171") if target_is_player else Color("#fb923c")
			_floating_text.spawn_text(def_center + Vector2(jitter.x, -68 + jitter.y), "-%d!" % hp_dmg, dmg_col, 34 if heavy else 29)
		if unit_killed_now:
			SoundManager.sfx("enemy_die", 0.92 if target_is_player else 1.0, 0.5)
	)

	if target_is_player:
		_push_log("你受到 %d 伤害（格挡 %d，扣血 %d）" % [raw_amt, blocked, hp_dmg])
	else:
		var tgt_name: String = "敌人"
		for e in _controller.state.enemies:
			if e.id == tgt_id:
				tgt_name = e.name
				break
		_push_log("对%s造成 %d 伤害（格挡 %d，扣血 %d）" % [tgt_name, raw_amt, blocked, hp_dmg])


func _pulse_hero_hp_hud(is_damage: bool) -> void:
	if _hp_pill == null or not is_inside_tree():
		return
	_hp_pill.pivot_offset = _hp_pill.size * 0.5
	_hp_pill.scale = Vector2(1.24, 1.24)
	_hp_pill.modulate = Color(1.55, 0.45, 0.55, 1.0) if is_damage else Color(0.65, 1.5, 0.85, 1.0)
	var hp_tw: Tween = create_tween()
	hp_tw.tween_property(_hp_pill, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hp_tw.parallel().tween_property(_hp_pill, "modulate", Color.WHITE, 0.28)


func _handle_status_vfx(ev: Dictionary) -> void:
	var sid: String = str(ev.get("status", ""))
	var delta: int = int(ev.get("delta", 0))
	var val: int = int(ev.get("value", 0))
	var trig: String = str(ev.get("trigger", ""))
	var uid_st: String = str(ev.get("unit_id", ""))
	var is_p: bool = (uid_st == "player")
	var stage: UnitStageCard = _get_stage_by_unit_id(uid_st)
	if stage == null:
		return
	var center: Vector2 = stage.get_vfx_center_global()

	# 1. 在时间轴抵达本状态的精确时刻，增量刷新对应单位的视觉状态图标（绝不提前剧透！）
	var unit_ref: UnitState = null
	var opp_ref: UnitState = null
	if _controller != null and _controller.state != null:
		opp_ref = null if is_p else _controller.state.player
		if is_p:
			unit_ref = _controller.state.player
		else:
			for e in _controller.state.enemies:
				if e.id == uid_st:
					unit_ref = e
					break
	var meta_d: Dictionary = {}
	if unit_ref != null and unit_ref.status_meta.has(sid):
		var raw_m: Variant = unit_ref.status_meta[sid]
		if raw_m is Dictionary:
			meta_d = raw_m
	stage.apply_visual_status_delta(sid, val, meta_d, opp_ref, unit_ref)

	# 2. 针对特殊事件与全库所有正负面状态播放清晰可感知的中文飘字、光效与状态音效
	if trig == "rupture":
		SoundManager.sfx("buff_gain")
		_push_log("【撕裂】触发！你获得 +%d 力量（当前 %d）" % [delta, val])
		_vfx_layer.play_power_surge(center, false)
		_floating_text.spawn_text(center + Vector2(0, -96), "撕裂 力量 +%d!" % delta, Color("#facc15"), 26)
	elif trig == "plow_stun":
		SoundManager.sfx("block_break")
		_push_log("猛冲护势被击破！敌人陷入眩晕！")
		_vfx_layer.play_shield_shatter(center)
		_shake_screen(10.0, 0.24)
		_floating_text.spawn_text(center + Vector2(0, -98), "破防眩晕!", Color("#fde047"), 30)
	elif trig == "awakened":
		SoundManager.sfx("debuff_apply")
		_push_log("沉睡的敌人被惊醒了！")
		stage.play_cast_motion(true)
		_floating_text.spawn_text(center + Vector2(0, -92), "惊醒!", Color("#f97316"), 28)
	elif trig == "slippery_mitigate":
		SoundManager.sfx("block_hit")
		_floating_text.spawn_text(center + Vector2(0, -92), "滑溜抵消!", Color("#7dd3fc"), 23)
	elif trig == "buffer_blocked":
		SoundManager.sfx("block_hit")
		_vfx_layer.play_block_deflect(center)
		_floating_text.spawn_text(center + Vector2(0, -92), "缓冲免伤!", Color("#7dd3fc"), 26)
	elif trig == "boss_phase_reset":
		return
	elif delta != 0:
		var label_cn: String = DamageCalculator._status_cn_name(sid)
		if label_cn == sid:
			label_cn = _status_cn(sid)
		var unit_label: String = "你" if is_p else "敌人"
		if delta > 0:
			_push_log("%s获得 %s +%d（当前 %d）" % [unit_label, label_cn, delta, val])
		else:
			_push_log("%s的 %s 变化 %d（当前 %d）" % [unit_label, label_cn, delta, val])

		# 跳过普通回合末自然衰减（避免满屏刷 -1）
		if delta < 0 and trig in ["", "sleep_tick", "poison_tick", "plating_crack", "sandpit_tick", "withering_presence", "aura_cleared"]:
			return

		var is_debuff: bool = StatusBadgeBar.is_debuff_status(sid, val) or (delta < 0 and sid in ["strength", "dexterity", "focus"])
		if sid == "poison" and delta > 0:
			SoundManager.sfx("poison_apply")
		elif is_debuff:
			SoundManager.sfx("debuff_apply", 1.0, -1.0)
		elif delta > 0:
			SoundManager.sfx("buff_gain", 1.0, -1.5)
		var txt_show: String = ("%s +%d" if delta > 0 else "%s %d") % [label_cn, delta]
		var col_show: Color = Color("#fde047")
		if sid == "poison":
			col_show = Color("#4ade80")
		elif sid == "doom":
			col_show = Color("#c084fc")
		elif sid in ["vulnerable", "weak", "frail", "ringing", "sloth", "mind_rot", "disintegration", "sandpit", "dampen", "hex"]:
			col_show = Color("#f472b6") if sid in ["ringing", "sloth", "mind_rot", "disintegration", "sandpit"] else Color("#e879f9")
		elif sid in ["intangible", "slippery", "artifact", "metallicize", "plating", "thorns"]:
			col_show = Color("#7dd3fc")
		elif sid == "steam_eruption":
			col_show = Color("#38bdf8")
		elif is_debuff:
			col_show = Color("#f87171")

		if sid in ["strength", "ritual", "enrage", "nemesis", "intangible", "plow", "thorns"] and delta > 0:
			var intense: bool = (delta >= 2 and val >= 4) or sid in ["intangible", "plow", "nemesis"]
			_vfx_layer.play_power_surge(center, intense)
			_floating_text.spawn_text(center + Vector2(0, -86), txt_show + "!", col_show, 28 if intense else 24)
		elif sid in ["ringing", "sloth", "mind_rot", "disintegration", "sandpit"] and delta > 0:
			_vfx_layer.play_power_surge(center, false)
			_floating_text.spawn_text(center + Vector2(0, -92), "诅咒：" + label_cn + "!", col_show, 26)
		else:
			_floating_text.spawn_text(center + Vector2(0, -86), txt_show, col_show, 24)


func _spawn_combat_vfx(vfx_name: String, global_pos: Vector2, tint: Color = Color.WHITE, scale_factor: float = 1.0, flip_h: bool = false) -> void:
	if _vfx_player_layer == null or not is_inside_tree():
		return
	var local_pos: Vector2 = global_pos - global_position
	VFXPlayer.spawn_at(_vfx_player_layer, local_pos, vfx_name, tint, scale_factor, flip_h)


func _trigger_hit_stop(time_scale_val: float = 0.08, duration_sec: float = 0.04) -> void:
	## 商业级命中顿帧：Engine.time_scale 瞬间降至 0.08 持续 0.04s，通过忽略时间缩放的 Timer 精确恢复至 1.0
	if not is_inside_tree():
		return
	_hit_stop_token += 1
	var my_token: int = _hit_stop_token
	Engine.time_scale = clampf(time_scale_val, 0.02, 1.0)
	var timer: SceneTreeTimer = get_tree().create_timer(maxf(0.01, duration_sec), true, false, true)
	timer.timeout.connect(func() -> void:
		if my_token == _hit_stop_token:
			Engine.time_scale = 1.0
	, CONNECT_ONE_SHOT)


func _shake_screen(intensity: float = 6.0, duration: float = 0.12) -> void:
	## 驱动主 Camera2D 振幅 6px / 0.12s 微震（严格忽略黑边且结束精准归零）
	if not is_inside_tree():
		return
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	var amp: float = clampf(intensity, 2.0, 8.0)
	var dur: float = clampf(duration, 0.08, 0.16)
	var steps: int = 5
	var step_dur: float = dur / float(steps)
	_shake_tween = create_tween()
	_shake_tween.set_ignore_time_scale(true)
	if _battle_camera != null:
		for i in range(steps - 1):
			var decay: float = 1.0 - (float(i) / float(steps))
			var off := Vector2(randf_range(-amp, amp), randf_range(-amp * 0.75, amp * 0.75)) * decay
			_shake_tween.tween_property(_battle_camera, "offset", off, step_dur)
		_shake_tween.tween_property(_battle_camera, "offset", Vector2.ZERO, step_dur)
	elif _shake_root != null:
		for i in range(steps - 1):
			var decay: float = 1.0 - (float(i) / float(steps))
			var off := Vector2(randf_range(-amp, amp), randf_range(-amp * 0.75, amp * 0.75)) * decay
			_shake_tween.tween_property(_shake_root, "position", off, step_dur)
		_shake_tween.tween_property(_shake_root, "position", Vector2.ZERO, step_dur)


func _pulse_energy_orb() -> void:
	if _energy_orb != null:
		_energy_orb.play_pulse()


func _pulse_pile_button(btn: Control) -> void:
	if btn == null or not is_inside_tree():
		return
	if btn is CombatHudWidgets.PileBadgeWidget:
		(btn as CombatHudWidgets.PileBadgeWidget).play_pulse()
		return
	btn.pivot_offset = btn.size * 0.5
	btn.scale = Vector2(1.22, 1.22)
	var tw: Tween = create_tween()
	tw.tween_property(btn, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _get_pile_center(btn: Control) -> Vector2:
	if btn != null and btn.is_inside_tree():
		var r: Rect2 = btn.get_global_rect()
		if r.size.x > 4.0 and r.size.y > 4.0:
			return r.position + r.size * 0.5
	var vp: Vector2 = get_viewport_rect().size
	if btn == _draw_pile_btn:
		return Vector2(72.0, vp.y - 54.0)
	if btn == _exhaust_pile_btn:
		return Vector2(vp.x - 140.0, vp.y - 52.0)
	return Vector2(vp.x - 62.0, vp.y - 54.0)


func _rebuild_potions_bar() -> void:
	if _potions_bar == null:
		return
	for c in _potions_bar.get_children():
		c.queue_free()
	var pots: Array = []
	var max_slots: int = PotionDatabase.DEFAULT_POTION_SLOTS
	if _controller != null and _controller.state != null:
		pots = _controller.state.active_potions
		max_slots = _controller.state.max_potion_slots
	for i in range(max_slots):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(26, 28)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var st := StyleBoxFlat.new()
		st.set_corner_radius_all(8)
		st.set_border_width_all(2)
		if i < pots.size() and pots[i] is Dictionary:
			var pd: Dictionary = pots[i] as Dictionary
			var pcol := Color(str(pd.get("color", "#38bdf8")))
			var pname: String = str(pd.get("name", "药水"))
			var pdesc: String = str(pd.get("description", ""))
			var is_passive: bool = (str(pd.get("target", "")) == "passive")
			btn.text = pname.substr(0, 1)
			btn.tooltip_text = "【%s】%s\n%s" % [
				pname,
				"（被动生效）" if is_passive else "（左键点击立即饮用）",
				pdesc
			]
			btn.add_theme_font_size_override("font_size", 13)
			btn.add_theme_color_override("font_color", Color("#ffffff"))
			st.bg_color = pcol.darkened(0.35)
			st.border_color = pcol.lightened(0.25)
			var st_h := st.duplicate() as StyleBoxFlat
			st_h.bg_color = pcol.darkened(0.15)
			st_h.border_color = Color("#fde047")
			btn.add_theme_stylebox_override("normal", st)
			btn.add_theme_stylebox_override("hover", st_h)
			btn.add_theme_stylebox_override("pressed", st_h)
			var cap_idx: int = i
			var cap_pd: Dictionary = pd.duplicate(true)
			btn.pressed.connect(func() -> void:
				if str(cap_pd.get("target", "")) == "passive":
					_show_status_toast("【%s】" % str(cap_pd.get("name", "")), str(cap_pd.get("description", "")))
				else:
					_on_use_potion_slot(cap_idx, _get_default_enemy_target_index())
			)
		else:
			btn.text = "·"
			btn.tooltip_text = "空药水槽位（战斗胜利与商店可获取药水）"
			btn.disabled = true
			btn.add_theme_font_size_override("font_size", 14)
			btn.add_theme_color_override("font_color", Color(0.55, 0.62, 0.72, 0.55))
			st.bg_color = Color(0.08, 0.11, 0.17, 0.65)
			st.border_color = Color(0.28, 0.36, 0.48, 0.45)
			btn.add_theme_stylebox_override("normal", st)
			btn.add_theme_stylebox_override("disabled", st)
		_potions_bar.add_child(btn)


func _get_default_enemy_target_index() -> int:
	if _controller != null and _controller.state != null:
		for ei in range(_controller.state.enemies.size()):
			if _controller.state.enemies[ei].is_targetable():
				return ei
	return 0


func _on_use_potion_slot(slot_idx: int, target_idx: int = 0) -> void:
	if _controller == null or _controller.state == null or _controller.state.is_combat_over():
		return
	if _controller.state.phase != CombatState.Phase.PLAYER_TURN:
		return
	if slot_idx < 0 or slot_idx >= _controller.state.active_potions.size():
		return
	var pot_snap: Dictionary = _controller.state.active_potions[slot_idx].duplicate(true)
	if str(pot_snap.get("target", "")) == "passive":
		return
	SoundManager.sfx("relic_trigger")
	_controller.use_potion(slot_idx, target_idx, _potion_db)
	_show_status_toast("饮用药水 · %s" % str(pot_snap.get("name", "")), str(pot_snap.get("description", "")))
	_rebuild_potions_bar()
	_refresh_all()


func _rebuild_relics_bar(run_bonuses: Dictionary) -> void:
	_relic_widgets_by_id.clear()
	if _relics_bar == null:
		return
	for c in _relics_bar.get_children():
		c.queue_free()
	var raw_relics: Variant = run_bonuses.get("relics", [])
	if not (raw_relics is Array):
		return
	for item in (raw_relics as Array):
		if not (item is Dictionary):
			continue
		var rdict: Dictionary = item
		var rw := RelicBadgeWidget.new(rdict)
		rw.relic_clicked.connect(_on_relic_badge_clicked)
		_relics_bar.add_child(rw)
		var rid: String = str(rdict.get("id", ""))
		if not rid.is_empty():
			_relic_widgets_by_id[rid] = rw


func _on_relic_badge_clicked(relic_data: Dictionary) -> void:
	var rar_lbl: String = RelicDatabase.get_rarity_label(str(relic_data.get("rarity", "starter")))
	var rname: String = "【%s · %s】" % [rar_lbl, str(relic_data.get("name", "宝物"))]
	var rdesc: String = str(relic_data.get("description", ""))
	_show_status_toast(rname, rdesc)


func _show_status_toast(title: String, detail: String) -> void:
	if _status_toast_panel == null or not is_inside_tree():
		return
	_status_toast_label.text = "%s\n%s" % [title, detail]
	_status_toast_panel.visible = true
	_status_toast_panel.modulate.a = 1.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.6)
	_toast_tween.tween_property(_status_toast_panel, "modulate:a", 0.0, 0.35)
	_toast_tween.tween_callback(func() -> void: _status_toast_panel.visible = false)


func _refresh_all() -> void:
	var st: CombatState = _controller.state
	var hero: UnitState = st.player
	var enemy: UnitState = st.get_primary_enemy()

	_hero_name_label.text = "[难度%d·%s] %s · %s" % [_difficulty_level, _difficulty_name, _stage_title, hero.name]
	var defer_now: bool = _defer_vitals_this_refresh and is_inside_tree()
	_defer_vitals_this_refresh = false
	if not defer_now:
		_hp_badge_label.text = "♥ %d / %d" % [hero.hp, hero.max_hp]
		if _last_hero_hp_hud >= 0 and hero.hp != _last_hero_hp_hud:
			_pulse_hero_hp_hud(hero.hp < _last_hero_hp_hud)
		_last_hero_hp_hud = hero.hp
	_turn_badge_label.text = "第 %d 回合" % st.turn_number
	_hero_stage.sync_unit(hero, null, defer_now)
	if not defer_now and _enemy_stages.size() != st.enemies.size():
		_rebuild_enemy_stages()
	for i in range(st.enemies.size()):
		if i < _enemy_stages.size():
			_enemy_stages[i].set_impaled_hit_counter(int(st.enemy_impaled_hit_counter.get(st.enemies[i].id, 0)))
			_enemy_stages[i].sync_unit(st.enemies[i], hero, defer_now)

	_energy_orb.set_energy(st.energy, st.max_energy)
	if _star_counter != null:
		_star_counter.visible = st.stars_ui_unlocked
		if st.stars_ui_unlocked:
			_star_counter.set_stars(st.stars)
	if _osty_widget != null and not defer_now:
		_osty_widget.sync_osty(st.osty_summoned, st.osty_hp, st.osty_max_hp)
	if _orb_slots_widget != null:
		_orb_slots_widget.sync_orbs(st.orb_ui_unlocked, st.orb_slots, st.orbs, hero.get_status("focus"))
	_sync_role_stage_widgets(st, hero)
	_end_turn_btn.set_turn_number(st.turn_number)
	_end_turn_btn.set_disabled_state(st.phase != CombatState.Phase.PLAYER_TURN)
	_draw_pile_btn.set_count(st.draw_pile.size())
	_discard_pile_btn.set_count(st.discard_pile.size())
	_exhaust_pile_btn.set_count(st.exhaust_pile.size())
	_deck_pile_btn.set_count(_deck_ids_snapshot.size())

	var payloads: Array[Dictionary] = []
	for card_inst in st.hand:
		var eff_cost: int = card_inst.get_effective_cost(st)
		var eff_upg: bool = card_inst.is_effectively_upgraded(st)
		var sh_delay: float = float(_pending_showcase_hand_delays.get(card_inst.uid, 0.0))
		var blood_def: int = 0
		if card_inst.is_blood_stained(st) and not card_inst.definition.is_x_cost and st.free_plays_left_this_turn <= 0 and eff_cost > st.energy:
			blood_def = eff_cost - st.energy
		payloads.append({
			"uid": card_inst.uid,
			"def": card_inst.definition,
			"cost": eff_cost,
			"display_name": card_inst.get_display_name(st),
			"description": _controller.preview_card_description(card_inst, -1),
			"playable": _controller.can_play_card(card_inst.uid),
			"unplayable_reason": _controller.get_unplayable_reason(card_inst.uid),
			"upgraded": eff_upg,
			"bonus_highlighted": _controller.is_card_bonus_ready(card_inst, -1),
			"cost_reduced": (not card_inst.definition.is_x_cost) and (eff_cost < card_inst.definition.cost),
			"showcase_delay": sh_delay,
			"blood_deficit": blood_def,
			"charge_current": card_inst.charge_current,
			"enhance_stacks": card_inst.enhance_stacks
		})
	_pending_showcase_hand_delays.clear()
	_hand_arc.set_hand_cards(payloads, _card_db, _get_pile_center(_draw_pile_btn), _next_draw_delay)
	_next_draw_delay = 0.0
	_refresh_target_reticle(false, false)
	_play_zone_panel.visible = false

	if st.phase == CombatState.Phase.PENDING_HAND_CHOICE:
		_show_hand_choice_modal()
	else:
		_exit_hand_choice_ui()

	if not st.is_combat_over():
		var any_alive_or_dormant: bool = false
		for e_chk2 in st.enemies:
			if e_chk2.is_still_in_fight():
				any_alive_or_dormant = true
				break
		if (not any_alive_or_dormant and not st.enemies.is_empty()) or (st.player != null and not st.player.is_alive()):
			var fix_ev: Array[Dictionary] = []
			_controller.check_combat_end(fix_ev)

	if st.is_combat_over():
		if _result_shown_for_this_battle:
			_result_overlay.visible = true
		elif not is_inside_tree():
			_show_result_modal()
		elif not _result_delay_scheduled:
			_result_delay_scheduled = true
			_end_turn_btn.set_enabled(false)
			var wait_sec: float = clampf(maxf(0.95, _pending_result_delay), 0.95, 2.2)
			_result_fallback_countdown = wait_sec + 0.15
			_schedule_fx(wait_sec, func() -> void:
				if _controller != null and _controller.state != null and _controller.state.is_combat_over() and not _result_shown_for_this_battle:
					_result_fallback_countdown = -1.0
					_show_result_modal()
					_sync_hand_interaction_lock()
			)
	else:
		_result_overlay.visible = false

	_sync_hand_interaction_lock()


func _apply_unit_visual_vitals(unit_id: String, vis_hp: int, vis_block: int) -> void:
	## 供时间轴在每一次攻击命中 / 加甲 / 扣血 / 回血瞬间实时驱动血条、蓝盾与顶栏血量数字
	if _controller == null or _controller.state == null:
		return
	var st: CombatState = _controller.state
	var hero: UnitState = st.player
	if unit_id == "player" or unit_id.is_empty():
		var cur_hp: int = vis_hp if vis_hp >= 0 else (_hero_stage._last_hp if _hero_stage._last_hp >= 0 else hero.hp)
		var cur_blk: int = vis_block if vis_block >= 0 else _hero_stage._last_block
		_hero_stage.apply_visual_vitals(cur_hp, hero.max_hp, cur_blk, false, null, hero)
		_hp_badge_label.text = "♥ %d / %d" % [cur_hp, hero.max_hp]
		if _last_hero_hp_hud >= 0 and cur_hp != _last_hero_hp_hud:
			_pulse_hero_hp_hud(cur_hp < _last_hero_hp_hud)
		_last_hero_hp_hud = cur_hp
	else:
		var estg: UnitStageCard = _get_stage_by_unit_id(unit_id)
		if estg == null:
			return
		var eu: UnitState = null
		for e in st.enemies:
			if e.id == unit_id:
				eu = e
				break
		if eu == null:
			return
		var cur_hp: int = vis_hp if vis_hp >= 0 else (estg._last_hp if estg._last_hp >= 0 else eu.hp)
		var cur_blk: int = vis_block if vis_block >= 0 else estg._last_block
		estg.apply_visual_vitals(cur_hp, eu.max_hp, cur_blk, eu.is_dormant and cur_hp <= 0, hero, eu)


func _apply_enemy_visual_intent(enemy_id: String) -> void:
	if _controller == null or _controller.state == null:
		return
	var st: CombatState = _controller.state
	var estg: UnitStageCard = _get_stage_by_unit_id(enemy_id)
	if estg == null:
		return
	for e in st.enemies:
		if e.id == enemy_id:
			estg.apply_visual_intent(e, st.player)
			break


func _sync_all_units_authoritative() -> void:
	_pending_authoritative_sync = false
	if _controller == null or _controller.state == null:
		return
	var st: CombatState = _controller.state
	var hero: UnitState = st.player
	_hp_badge_label.text = "♥ %d / %d" % [hero.hp, hero.max_hp]
	_last_hero_hp_hud = hero.hp
	_hero_stage.sync_unit(hero, null, false)
	for i in range(st.enemies.size()):
		if i < _enemy_stages.size():
			_enemy_stages[i].set_impaled_hit_counter(int(st.enemy_impaled_hit_counter.get(st.enemies[i].id, 0)))
			_enemy_stages[i].sync_unit(st.enemies[i], hero, false)
	if _osty_widget != null:
		_osty_widget.sync_osty(st.osty_summoned, st.osty_hp, st.osty_max_hp)
	if _orb_slots_widget != null:
		_orb_slots_widget.sync_orbs(st.orb_ui_unlocked, st.orb_slots, st.orbs, hero.get_status("focus"))
	_sync_role_stage_widgets(st, hero)


func _sync_role_stage_widgets(st: CombatState, hero: UnitState) -> void:
	if st == null or hero == null:
		return
	if _fool_quiver_widget != null:
		_fool_quiver_widget.sync_quiver(st.arrows_ui_unlocked, st.arrows_available, st.max_arrows)
	if _fool_melody_widget != null:
		_fool_melody_widget.sync_melody(
			st.melody_ui_unlocked,
			hero.get_status("melody_wah"),
			hero.get_status("melody_cho"),
			hero.get_status("melody_ki")
		)
	if _runesmith_runes_widget != null:
		_runesmith_runes_widget.sync_runes(
			st.runes_ui_unlocked,
			st.runes,
			hero.get_status("ignis"),
			hero.get_status("terra"),
			hero.get_status("aqua")
		)
	if _gambler_table_widget != null:
		_gambler_table_widget.sync_gambler_table(
			st.gambler_ui_unlocked,
			st.suits_played_this_turn,
			st.royal_suits_triggered_turn,
			st.contracts
		)
	if _swordbox_widget != null:
		_swordbox_widget.sync_swordbox(
			st.swordbox_ui_unlocked,
			st.sheathed_swords,
			st.unsheathed_swords,
			st.max_swords,
			hero.get_status("sword_chase_bonus")
		)


func _sync_hand_interaction_lock() -> void:
	var blocked: bool = (
		_controller.state.phase != CombatState.Phase.PLAYER_TURN
		or _choice_overlay.visible
		or (_pile_choice_overlay != null and _pile_choice_overlay.visible)
		or _pile_overlay.visible
		or _result_overlay.visible
	)
	_hand_arc.interaction_enabled = not blocked


func _exit_hand_choice_ui() -> void:
	_choice_overlay.visible = false
	if _choice_confirm_bar != null:
		_choice_confirm_bar.visible = false
	if _pile_choice_overlay != null:
		_pile_choice_overlay.visible = false
	_pile_choice_selected_uids.clear()
	_pile_choice_card_views.clear()
	_pile_choice_card_badges.clear()
	_hand_arc.exit_selection_mode()
	_hand_arc.z_index = 0


func _choice_action_verb(kind: String) -> String:
	match kind:
		"discard":
			return "丢弃"
		"upgrade":
			return "升级"
		"nightmare", "copy_to_hand":
			return "复制"
		"grant_sly":
			return "赋予奇巧"
		"transform", "transform_draw":
			return "变化"
		"put_to_top_draw", "discard_to_top_draw":
			return "放回牌顶"
		"play_skill_times":
			return "连打"
		"discard_to_hand", "draw_to_hand":
			return "取回"
		"exhaust_draw":
			return "消耗"
		_:
			return "消耗"


func _show_hand_choice_modal() -> void:
	## 统一选牌分发：手牌选牌走底部原位抬升选择；弃牌堆/抽牌堆选牌走全屏通透大卡选牌网格！
	var pending: Dictionary = _controller.state.pending_hand_choice
	var choice_source: String = str(pending.get("choice_source", "hand"))
	_choice_current_kind = str(pending.get("choice_kind", "discard"))
	if choice_source in ["discard", "draw"]:
		_show_pile_choice_modal(pending, choice_source)
		return

	if _pile_choice_overlay != null:
		_pile_choice_overlay.visible = false
	var verb: String = _choice_action_verb(_choice_current_kind)

	# 筛选可选手牌白名单（如武装只能选未升级牌、抉择/手上技法只能选技能牌、传承之锤选无色牌）
	var filter_type: String = str(pending.get("filter_type", ""))
	var filter_upg: bool = bool(pending.get("filter_upgradable", false))
	var filter_colorless: bool = bool(pending.get("filter_colorless", false))
	var eligible: Dictionary = {}
	for c in _controller.state.hand:
		if not filter_type.is_empty() and filter_type != "any" and c.definition.type != filter_type:
			continue
		if filter_upg and c.upgraded:
			continue
		if filter_colorless and not (c.definition.card_pool in ["neutral", "token"] or c.definition.id == "sovereign_blade"):
			continue
		eligible[c.uid] = true

	var avail_cnt: int = eligible.size() if not eligible.is_empty() else _controller.state.hand.size()
	_choice_required_count = mini(maxi(1, int(pending.get("select_count", 1))), maxi(1, avail_cnt))

	_choice_overlay.visible = true
	_choice_confirm_bar.visible = true
	_choice_prompt_label.text = str(pending.get("prompt", "请从手牌中选择 %d 张牌%s" % [_choice_required_count, verb]))

	# 重建中央待选卡槽指示框（精准提示需选几张牌）
	for child in _choice_slots_box.get_children():
		child.queue_free()
	for _s in range(_choice_required_count):
		var slot_box := PanelContainer.new()
		slot_box.custom_minimum_size = Vector2(188, 296)
		slot_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sst := StyleBoxFlat.new()
		sst.bg_color = Color(0.08, 0.12, 0.20, 0.42)
		sst.border_color = Color(0.98, 0.80, 0.22, 0.65)
		sst.set_border_width_all(2)
		sst.set_corner_radius_all(14)
		slot_box.add_theme_stylebox_override("panel", sst)
		var slbl := Label.new()
		slbl.text = "点击底部手牌\n放入待%s槽" % verb
		slbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slbl.add_theme_font_size_override("font_size", 14)
		slbl.add_theme_color_override("font_color", Color(0.88, 0.90, 0.95, 0.60))
		slbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_box.add_child(slbl)
		_choice_slots_box.add_child(slot_box)

	# 弃牌选择时，自动高亮所有带【奇巧(Sly)】机制的手牌（含原版奇巧牌与本回合「手上技法」赋予奇巧的牌）
	var sly_highlight_uids: Dictionary = {}
	if _choice_current_kind == "discard":
		for hc_sly in _controller.state.hand:
			if hc_sly.is_sly(_controller.state):
				sly_highlight_uids[hc_sly.uid] = true

	# 提升原手牌扇面到暗幕之上并激活原位多选模式
	_hand_arc.z_index = 230
	_hand_arc.enter_selection_mode(_choice_required_count, verb, eligible, sly_highlight_uids)


func _on_hand_choice_selection_changed(selected_uids: Array[int]) -> void:
	if _choice_confirm_btn == null:
		return
	var verb: String = _choice_action_verb(_choice_current_kind)
	var cur_n: int = selected_uids.size()
	var ready: bool = (cur_n >= _choice_required_count)
	_choice_confirm_btn.disabled = not ready
	if ready:
		_choice_confirm_btn.text = "确认%s (%d/%d)" % [verb, cur_n, _choice_required_count]
	else:
		_choice_confirm_btn.text = "还需选择 %d 张 (%d/%d)" % [_choice_required_count - cur_n, cur_n, _choice_required_count]


func _on_hand_choice_confirmed() -> void:
	if _controller == null or _controller.state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
		return
	var chosen_uids: Array[int] = _hand_arc.get_selected_choice_uids()
	if chosen_uids.size() < _choice_required_count:
		return

	var snaps: Dictionary = _hand_arc.snapshot_hand_transforms()
	var choice_kind: String = _choice_current_kind
	var fallback_center: Vector2 = (get_viewport_rect().size if is_inside_tree() else Vector2(1280, 720)) * Vector2(0.5, 0.36)
	var discard_snaps: Array[Dictionary] = []
	for uid in chosen_uids:
		var snap: Dictionary = snaps.get(uid, {})
		var center_pos: Vector2 = snap.get("center_global", fallback_center)
		var cdef: CardDefinition = snap.get("def", null)
		var cdesc: String = str(snap.get("desc", ""))
		if choice_kind == "exhaust" and cdef != null:
			_manual_exhausted_uid = uid
			_play_card_pos_vfx_preset("card_exhaust_dissolve", center_pos, 0.0)
			_flight_layer.fly_to_exhaust(
				cdef,
				_card_db,
				cdesc,
				center_pos,
				0.0,
				Vector2(1.12, 1.12),
				_get_pile_center(_exhaust_pile_btn),
				func() -> void: _pulse_pile_button(_exhaust_pile_btn)
			)
		elif choice_kind == "discard" and cdef != null:
			discard_snaps.append({
				"def": cdef,
				"desc": cdesc,
				"center_global": center_pos,
				"rotation_deg": 0.0,
				"scale": Vector2(1.12, 1.12)
			})
		else:
			_vfx_layer.play_power_surge(center_pos, false)
	if not discard_snaps.is_empty():
		_flight_layer.fly_discard_batch(
			discard_snaps,
			_card_db,
			_get_pile_center(_discard_pile_btn),
			func() -> void: _pulse_pile_button(_discard_pile_btn)
		)

	if not _pending_source_card_snap.is_empty():
		_launch_played_card_flight(_pending_source_card_snap, false, false)
		_pending_source_card_snap.clear()

	_exit_hand_choice_ui()
	_next_draw_delay = 0.16
	_controller.submit_hand_selections(chosen_uids)
	_refresh_all()


func _show_pile_choice_modal(pending: Dictionary, choice_source: String) -> void:
	## 《杀戮尖塔》弃牌堆 / 抽牌堆全屏选牌网格（点选高亮，再点取消，满额点右下角确认）
	_choice_overlay.visible = false
	if _choice_confirm_bar != null:
		_choice_confirm_bar.visible = false
	_hand_arc.exit_selection_mode()
	_hand_arc.z_index = 0

	var raw_pile: Array[CardInstance] = _controller.state.discard_pile if choice_source == "discard" else _controller.state.draw_pile
	var display_pile: Array[CardInstance] = raw_pile.duplicate()
	# 抽牌堆按类型/费用/名称排序展示，绝不剧透下回合抽牌顺序；弃牌堆保持最新弃置在前方便寻找
	if choice_source == "draw":
		display_pile.sort_custom(func(a: CardInstance, b: CardInstance) -> bool:
			if a.definition.type != b.definition.type:
				return a.definition.type < b.definition.type
			if a.get_base_cost() != b.get_base_cost():
				return a.get_base_cost() < b.get_base_cost()
			return a.definition.name < b.definition.name
		)
	else:
		display_pile.reverse()

	var verb: String = _choice_action_verb(_choice_current_kind)
	_choice_required_count = mini(maxi(1, int(pending.get("select_count", 1))), maxi(1, display_pile.size()))
	_pile_choice_selected_uids.clear()
	_pile_choice_card_views.clear()
	_pile_choice_card_badges.clear()

	_pile_choice_title_label.text = str(pending.get("prompt", "请选择 %d 张牌%s" % [_choice_required_count, verb]))
	var src_cn: String = "弃牌堆" if choice_source == "discard" else "抽牌堆（已隐藏真实抽序）"
	_pile_choice_subtitle_label.text = "%s共 %d 张 · 点击卡牌选中（再点取消），选满 %d 张后点击右下角确认" % [src_cn, display_pile.size(), _choice_required_count]

	for child in _pile_choice_grid.get_children():
		child.queue_free()

	var vp_w: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	var avail_w: float = maxf(vp_w - 72.0, 960.0)
	var h_sep: float = 10.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_pile_choice_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 14.0), 0.94, 1.24)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 24.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)

	for c in display_pile:
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_pile_choice_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.enable_hover_zoom = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 14.0)
		var eff_cost: int = c.get_effective_cost(_controller.state)
		var desc: String = _controller.preview_card_description(c, -1)
		cv.setup(
			c.definition,
			_card_db,
			desc,
			c.uid,
			eff_cost,
			c.get_display_name(),
			c.upgraded,
			(not c.definition.is_x_cost) and (eff_cost < c.definition.cost)
		)
		cv.set_card_state(false, true)
		cv.card_clicked.connect(_on_pile_choice_card_clicked)
		slot.add_child(cv)

		# 选中态翡翠勾选徽章（默认隐藏）
		var chk := PanelContainer.new()
		chk.visible = false
		chk.z_index = 12
		chk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chk.position = Vector2(pad_x + CardView.DEFAULT_SIZE.x * card_scale - 34.0, 6.0)
		chk.custom_minimum_size = Vector2(30, 30)
		var chk_st := StyleBoxFlat.new()
		chk_st.bg_color = Color("#16a34a")
		chk_st.border_color = Color("#bbf7d0")
		chk_st.set_border_width_all(2)
		chk_st.set_corner_radius_all(15)
		chk.add_theme_stylebox_override("panel", chk_st)
		var chk_lbl := Label.new()
		chk_lbl.text = "✓"
		chk_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chk_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		chk_lbl.add_theme_font_size_override("font_size", 16)
		chk_lbl.add_theme_color_override("font_color", Color("#ffffff"))
		chk.add_child(chk_lbl)
		slot.add_child(chk)

		_pile_choice_card_views[c.uid] = cv
		_pile_choice_card_badges[c.uid] = chk

	move_child(_pile_choice_overlay, get_child_count() - 1)
	_pile_choice_overlay.visible = true
	_refresh_pile_choice_selection_ui()
	_sync_hand_interaction_lock()


func _on_pile_choice_card_clicked(cv: CardView) -> void:
	if cv == null or _pile_choice_overlay == null or not _pile_choice_overlay.visible:
		return
	var uid: int = cv.card_uid
	if _pile_choice_selected_uids.has(uid):
		_pile_choice_selected_uids.erase(uid)
	else:
		if _choice_required_count == 1:
			_pile_choice_selected_uids.clear()
			_pile_choice_selected_uids.append(uid)
		elif _pile_choice_selected_uids.size() < _choice_required_count:
			_pile_choice_selected_uids.append(uid)
		else:
			# 选满多张时，自动顶替最早选中的那张，手机操作零阻力
			_pile_choice_selected_uids.remove_at(0)
			_pile_choice_selected_uids.append(uid)
	_refresh_pile_choice_selection_ui()


func _refresh_pile_choice_selection_ui() -> void:
	var verb: String = _choice_action_verb(_choice_current_kind)
	for raw_uid in _pile_choice_card_views.keys():
		var uid: int = int(raw_uid)
		var cv: CardView = _pile_choice_card_views[uid]
		var chk: PanelContainer = _pile_choice_card_badges.get(uid, null)
		var picked: bool = _pile_choice_selected_uids.has(uid)
		if cv != null and is_instance_valid(cv):
			cv.set_card_state(picked, true)
			cv.position.y = 4.0 if picked else 14.0
		if chk != null and is_instance_valid(chk):
			chk.visible = picked
	var cur_n: int = _pile_choice_selected_uids.size()
	var ready: bool = (cur_n >= _choice_required_count)
	_pile_choice_confirm_btn.disabled = not ready
	if ready:
		_pile_choice_confirm_btn.text = "确认%s (%d/%d)" % [verb, cur_n, _choice_required_count]
	else:
		_pile_choice_confirm_btn.text = "还需选择 %d 张 (%d/%d)" % [_choice_required_count - cur_n, cur_n, _choice_required_count]


func _on_pile_choice_confirmed() -> void:
	if _controller == null or _controller.state.phase != CombatState.Phase.PENDING_HAND_CHOICE:
		return
	if _pile_choice_selected_uids.size() < _choice_required_count:
		return
	var chosen_uids: Array[int] = _pile_choice_selected_uids.duplicate()
	var src: String = str(_controller.state.pending_hand_choice.get("choice_source", "discard"))
	if not _pending_source_card_snap.is_empty():
		_launch_played_card_flight(_pending_source_card_snap, false, false)
		_pending_source_card_snap.clear()
	_exit_hand_choice_ui()
	_controller.submit_hand_selections(chosen_uids)
	if src == "discard":
		_pulse_pile_button(_discard_pile_btn)
	elif src == "draw":
		_pulse_pile_button(_draw_pile_btn)
	_refresh_all()


func _show_full_deck_modal() -> void:
	## 1:1 对标《杀戮尖塔 2》：顶栏卡组仅展示玩家本局实际持有的持久化主卡组（Master Deck），
	## 严禁混入战斗中临时生成的伤口、灼伤、晕眩、粘液、小刀、幻影小刀等衍生牌！
	var master_cards: Array[CardInstance] = []
	var uid_seq: int = 80000
	for raw_id in _deck_ids_snapshot:
		var is_upg: bool = raw_id.ends_with("+")
		var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if is_upg else raw_id
		var def: CardDefinition = _card_db.get_card(clean_id)
		if def == null:
			continue
		uid_seq += 1
		master_cards.append(CardInstance.new(uid_seq, def, is_upg))
	master_cards.sort_custom(func(a: CardInstance, b: CardInstance) -> bool:
		if a.definition.type != b.definition.type:
			return a.definition.type < b.definition.type
		if a.get_base_cost() != b.get_base_cost():
			return a.get_base_cost() < b.get_base_cost()
		return a.definition.name < b.definition.name
	)
	_show_pile_modal("我的卡组", "本局持有主卡组（不含战斗临时生成牌）", master_cards)


func _show_pile_modal(title: String, subtitle: String, pile: Array[CardInstance]) -> void:
	_hand_arc.clear_selection()
	move_child(_pile_overlay, get_child_count() - 1)
	_pile_overlay.visible = true
	_animate_modal_open(_pile_panel)
	_sync_hand_interaction_lock()
	_pile_title_label.text = "%s（共 %d 张）" % [title, pile.size()]
	_pile_subtitle_label.text = subtitle
	_pile_content_label.visible = false
	_pile_cards_grid.visible = true
	for child in _pile_cards_grid.get_children():
		child.queue_free()

	if pile.is_empty():
		_pile_empty_label.visible = true
		return
	_pile_empty_label.visible = false

	# 按横屏实际视口宽度动态铺满 6~7 列大高卡，100% 充分利用全屏视野
	var vp_w: float = get_viewport_rect().size.x
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_pile_cards_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.98, 1.32)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 16.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)

	for c in pile:
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_pile_cards_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.enable_hover_zoom = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 10.0)
		var eff_cost: int = c.get_effective_cost(_controller.state)
		var desc: String = _controller.preview_card_description(c, -1)
		cv.setup(
			c.definition,
			_card_db,
			desc,
			c.uid,
			eff_cost,
			c.get_display_name(),
			c.upgraded,
			(not c.definition.is_x_cost) and (eff_cost < c.definition.cost)
		)
		cv.set_card_state(false, true)
		slot.add_child(cv)


func _show_combat_log_modal() -> void:
	_hand_arc.clear_selection()
	move_child(_pile_overlay, get_child_count() - 1)
	_pile_overlay.visible = true
	_animate_modal_open(_pile_panel)
	_sync_hand_interaction_lock()
	_pile_title_label.text = "本场战斗记录"
	_pile_subtitle_label.text = "最近 40 条战斗结算事件"
	_pile_cards_grid.visible = false
	_pile_empty_label.visible = false
	_pile_content_label.visible = true
	_pile_content_label.text = "\n".join(_log_lines) if not _log_lines.is_empty() else "暂无战斗记录。"


func _show_result_modal() -> void:
	if _result_shown_for_this_battle:
		_result_overlay.visible = true
		return
	_result_shown_for_this_battle = true
	_result_overlay.visible = true

	var st: CombatState = _controller.state
	var is_win: bool = (st.phase == CombatState.Phase.VICTORY)
	var is_final_win: bool = (is_win and not _has_next_stage)
	var show_rewards: bool = (is_win and _has_next_stage)
	if is_win:
		SoundManager.duck_bgm(-14.0, 0.35)
		SoundManager.sfx("victory", 1.0, 1.5)
	else:
		SoundManager.duck_bgm(-16.0, 0.35)
		SoundManager.sfx("defeat", 1.0, 1.0)

	_result_detail_label.text = "[难度%d·%s] %s  |  耗时 %d 回合  |  剩余生命 %d / %d" % [
		_difficulty_level,
		_difficulty_name,
		_stage_title,
		st.turn_number,
		st.player.hp,
		st.player.max_hp
	]

	if show_rewards:
		# 生成本场战利品包：金币奖励 + 精英/Boss 必掉《杀戮尖塔 2》宝物 + 卡牌奖励
		_reward_packs.clear()
		_active_reward_pack_idx = -1
		_selected_reward_idx = -1
		var gold_rng := SeededRNG.new(_battle_seed * 29 + _stage_index * 61 + 3)
		var enc_tier: String = _encounter_tier if not _encounter_tier.is_empty() else ("elite" if _stage_index >= 1 else "normal")
		var active_relics_list: Array = _run_bonuses_snapshot.get("relics", []) if (_run_bonuses_snapshot.get("relics", []) is Array) else []
		var raw_gold: int = RunMapService.roll_combat_gold_reward(enc_tier, _difficulty_level, gold_rng)
		var gold_bonus: int = RelicEffectEngine.get_run_relic_int(active_relics_list, "combat_gold_bonus")
		var gold_pct: int = RelicEffectEngine.get_run_relic_int(active_relics_list, "combat_gold_pct")
		_gold_reward_amount = maxi(1, int(round(float(raw_gold + gold_bonus) * (1.0 + float(gold_pct) / 100.0))))
		_gold_reward_claimed = false

		# 精英与 Boss 战必掉《杀戮尖塔 2》宝物（自动避开已拥有宝物与无关专属职业遗物）
		_relic_reward_item = {}
		_relic_reward_claimed = true
		if (enc_tier == "elite" or enc_tier == "boss") and _relic_db != null and _relic_db.get_sts2_relic_count() > 0:
			var owned_rids: Array[String] = []
			for rr in active_relics_list:
				if rr is Dictionary:
					owned_rids.append(str((rr as Dictionary).get("id", "")))
			var rel_rng := SeededRNG.new(_battle_seed * 43 + _stage_index * 71 + 19)
			var rolled_rel: Dictionary = _relic_db.roll_boss_combat_relic(rel_rng, owned_rids, _deck_ids_snapshot, _card_db) if enc_tier == "boss" else _relic_db.roll_elite_relic(rel_rng, owned_rids, _deck_ids_snapshot, _card_db)
			if not rolled_rel.is_empty():
				_relic_reward_item = rolled_rel
				_relic_reward_claimed = false

		# Phase 21.0：STS2 药水动态保底掉落（40% 基础，掉 -10% / 没掉 +10%，精英 +15%，白兽必掉，添水禁掉）
		_potion_reward_item = {}
		_potion_reward_claimed = true
		_potion_drop_chance_out = _potion_drop_chance_in
		if _potion_db != null and _potion_db.get_potion_count() > 0:
			var pot_rng := SeededRNG.new(_battle_seed * 53 + _stage_index * 89 + 11)
			var pot_res: Dictionary = _potion_db.roll_combat_potion_drop(pot_rng, _potion_drop_chance_in, enc_tier, active_relics_list, _allowed_card_pools)
			_potion_drop_chance_out = int(pot_res.get("next_chance", _potion_drop_chance_in))
			if bool(pot_res.get("dropped", false)):
				_potion_reward_item = (pot_res.get("potion", {}) as Dictionary).duplicate(true)
				_potion_reward_claimed = false

		var hunt_bonus: int = st.player.get_status("bonus_card_reward") if st.player != null else 0
		var pack_total: int = 1 + mini(2, hunt_bonus)
		var extra_choices: int = clampi(RelicEffectEngine.get_run_relic_int(active_relics_list, "extra_reward_card_choice"), 0, 4)
		var card_choice_cnt: int = 5 + extra_choices
		var no_dmg_upg: bool = RelicEffectEngine.has_run_relic_flag(active_relics_list, "no_damage_upgrade_rewards") and st.hp_loss_count_combat == 0
		for pi in range(pack_total):
			var reward_rng := SeededRNG.new(_battle_seed * 13 + _stage_index * 97 + pi * 31 + 7)
			var rolled: Array[Dictionary] = CardRewardService.roll_reward_cards(
				_card_db,
				reward_rng,
				_stage_index,
				_difficulty_level,
				card_choice_cnt,
				_deck_ids_snapshot,
				_synergy_svc,
				_active_role_id,
				true,
				false,
				_allowed_card_pools,
				enc_tier
			)
			# 熔岩/毒/冻结之蛋 & 熔岩灯无伤自动升级奖励牌
			for ritem in rolled:
				var rdef: CardDefinition = ritem.get("def", null)
				if rdef != null and rdef.has_upgrade() and (no_dmg_upg or RelicEffectEngine.should_auto_upgrade_card(active_relics_list, rdef)):
					ritem["upgraded"] = true
					ritem["entry_id"] = CardSynergyService.strip_upgrade_suffix(rdef.id) + "+"
			var base_pack_lbl: String = "首领全金卡牌奖励（%d 选 1）" % card_choice_cnt if enc_tier == "boss" else ("精英蓝金卡牌奖励（%d 选 1）" % card_choice_cnt if enc_tier == "elite" else "向卡组添加一张牌（%d 选 1）" % card_choice_cnt)
			var label_str: String = base_pack_lbl if pi == 0 else "狩猎额外卡牌奖励（%d 选 1）" % card_choice_cnt
			_reward_packs.append({
				"label": label_str,
				"cards": rolled,
				"claimed": false,
				"claimed_name": ""
			})
		_show_loot_screen()
	else:
		_loot_section.visible = false
		_reward_section.visible = false
		if _reward_confirm_btn != null:
			_reward_confirm_btn.visible = false
		if _reward_skip_btn != null:
			_reward_skip_btn.visible = false
		_reward_view_deck_btn.visible = is_final_win
		_next_stage_btn.visible = is_final_win
		_next_stage_btn.text = "查看征程地图 →"
		_retry_result_btn.visible = not is_final_win
		_draft_result_btn.visible = true
		_result_title_label.visible = true
		_result_detail_label.visible = true
		_result_title_label.text = "【三幕全通 · 尖塔传奇！】" if is_final_win else "战斗失败"
		_result_title_label.add_theme_color_override("font_color", Color("#fde047") if is_win else Color("#f87171"))
		_result_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		_result_panel.custom_minimum_size = Vector2(520, 260)

	_animate_modal_open(_result_panel)


func _show_loot_screen() -> void:
	## 1:1 复刻《杀戮尖塔 2》无外框战利品界面：暗幕直铺居中战利品条目 + 右下角【前进 →】按钮，顶栏保持可见
	_active_reward_pack_idx = -1
	_selected_reward_idx = -1
	_result_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_result_panel.custom_minimum_size = Vector2(430, 320)
	_result_title_label.visible = true
	_result_title_label.text = "战利品！"
	_result_title_label.add_theme_color_override("font_color", Color("#fde047"))
	_result_detail_label.visible = false

	_loot_section.visible = true
	_reward_section.visible = false
	if _reward_confirm_btn != null:
		_reward_confirm_btn.visible = false
	if _reward_skip_btn != null:
		_reward_skip_btn.visible = false
	_reward_view_deck_btn.visible = false
	_next_stage_btn.visible = true
	_retry_result_btn.visible = false
	_draft_result_btn.visible = false

	for child in _loot_list_box.get_children():
		child.queue_free()

	var unclaimed_count: int = 0

	# 第一条战利品：金币（点击即领走并消失）
	if _gold_reward_amount > 0 and not _gold_reward_claimed:
		unclaimed_count += 1
		var gold_btn := Button.new()
		gold_btn.text = "%d 金币" % _gold_reward_amount
		gold_btn.custom_minimum_size = Vector2(360, 52)
		gold_btn.add_theme_font_size_override("font_size", 18)
		gold_btn.add_theme_color_override("font_color", Color("#fef08a"))
		var gst := StyleBoxFlat.new()
		gst.bg_color = Color(0.20, 0.15, 0.06, 0.95)
		gst.border_color = Color("#eab308")
		gst.set_border_width_all(2)
		gst.set_corner_radius_all(8)
		gold_btn.add_theme_stylebox_override("normal", gst)
		var gst_h := gst.duplicate() as StyleBoxFlat
		gst_h.bg_color = Color(0.28, 0.21, 0.08, 0.98)
		gold_btn.add_theme_stylebox_override("hover", gst_h)
		gold_btn.add_theme_stylebox_override("pressed", gst_h)
		gold_btn.pressed.connect(func() -> void:
			_gold_reward_claimed = true
			gold_reward_claimed.emit(_gold_reward_amount)
			_show_loot_screen()
		)
		_loot_list_box.add_child(gold_btn)

	# 第二条战利品：精英 / Boss 必掉《杀戮尖塔 2》宝物（内嵌矢量徽章与效果摘要，点击即收入囊中！）
	if not _relic_reward_item.is_empty() and not _relic_reward_claimed:
		unclaimed_count += 1
		var rel_rar: String = str(_relic_reward_item.get("rarity", "common"))
		var rel_col: Color = RelicDatabase.get_rarity_color(rel_rar)
		var rel_card := PanelContainer.new()
		rel_card.custom_minimum_size = Vector2(400, 68)
		var rst := StyleBoxFlat.new()
		rst.bg_color = Color(0.16, 0.11, 0.24, 0.96)
		rst.border_color = rel_col
		rst.set_border_width_all(2)
		rst.set_corner_radius_all(9)
		rst.content_margin_left = 10
		rst.content_margin_right = 10
		rst.content_margin_top = 6
		rst.content_margin_bottom = 6
		rel_card.add_theme_stylebox_override("panel", rst)

		var rel_wrap := Control.new()
		rel_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rel_card.add_child(rel_wrap)

		var rel_hbox := HBoxContainer.new()
		rel_hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rel_hbox.add_theme_constant_override("separation", 10)
		rel_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		rel_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rel_wrap.add_child(rel_hbox)

		var r_badge := RelicBadgeWidget.new(_relic_reward_item)
		r_badge.custom_minimum_size = Vector2(42, 42)
		r_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rel_hbox.add_child(r_badge)

		var r_txt_vb := VBoxContainer.new()
		r_txt_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r_txt_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		r_txt_vb.add_theme_constant_override("separation", 2)
		r_txt_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rel_hbox.add_child(r_txt_vb)

		var r_title := Label.new()
		r_title.text = "【%s】%s" % [RelicDatabase.get_rarity_label(rel_rar), str(_relic_reward_item.get("name", "宝物"))]
		r_title.add_theme_font_size_override("font_size", 16)
		r_title.add_theme_color_override("font_color", rel_col.lightened(0.22))
		r_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r_txt_vb.add_child(r_title)

		var r_desc := Label.new()
		r_desc.text = str(_relic_reward_item.get("description", ""))
		r_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r_desc.add_theme_font_size_override("font_size", 12)
		r_desc.add_theme_color_override("font_color", Color("#e2e8f0"))
		r_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r_txt_vb.add_child(r_desc)

		var r_hit := Button.new()
		r_hit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		r_hit.flat = true
		r_hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var r_emp := StyleBoxEmpty.new()
		r_hit.add_theme_stylebox_override("normal", r_emp)
		r_hit.add_theme_stylebox_override("hover", r_emp)
		r_hit.add_theme_stylebox_override("pressed", r_emp)
		r_hit.add_theme_stylebox_override("focus", r_emp)
		var cap_relic: Dictionary = _relic_reward_item.duplicate(true)
		r_hit.pressed.connect(func() -> void:
			_relic_reward_claimed = true
			relic_reward_claimed.emit(cap_relic)
			_show_status_toast("获得宝物 · %s" % str(cap_relic.get("name", "")), str(cap_relic.get("description", "")))
			_show_loot_screen()
		)
		rel_wrap.add_child(r_hit)
		_loot_list_box.add_child(rel_card)

	# 第二点五条战利品：《杀戮尖塔 2》动态保底掉落药水（槽满时点击顶栏可清理或跳过）
	if not _potion_reward_item.is_empty() and not _potion_reward_claimed:
		unclaimed_count += 1
		var p_col := Color(str(_potion_reward_item.get("color", "#38bdf8")))
		var p_rar: String = str(_potion_reward_item.get("rarity", "common"))
		var cur_p_cnt: int = _controller.state.active_potions.size() if (_controller != null and _controller.state != null) else 0
		var max_p_cnt: int = _controller.state.max_potion_slots if (_controller != null and _controller.state != null) else PotionDatabase.DEFAULT_POTION_SLOTS
		var is_full: bool = (cur_p_cnt >= max_p_cnt)
		var pot_btn := Button.new()
		pot_btn.custom_minimum_size = Vector2(360, 56)
		pot_btn.text = "【%s】%s%s\n%s" % [
			PotionDatabase.get_rarity_label(p_rar),
			str(_potion_reward_item.get("name", "药水")),
			"（药水槽已满）" if is_full else "（点击拾取）",
			str(_potion_reward_item.get("description", ""))
		]
		pot_btn.add_theme_font_size_override("font_size", 14)
		pot_btn.add_theme_color_override("font_color", p_col.lightened(0.35) if not is_full else Color("#94a3b8"))
		var pst := StyleBoxFlat.new()
		pst.bg_color = Color(0.09, 0.14, 0.22, 0.96)
		pst.border_color = p_col if not is_full else Color("#475569")
		pst.set_border_width_all(2)
		pst.set_corner_radius_all(8)
		pot_btn.add_theme_stylebox_override("normal", pst)
		var pst_h := pst.duplicate() as StyleBoxFlat
		pst_h.bg_color = Color(0.14, 0.20, 0.30, 0.98)
		pot_btn.add_theme_stylebox_override("hover", pst_h)
		pot_btn.add_theme_stylebox_override("pressed", pst_h)
		var cap_pot: Dictionary = _potion_reward_item.duplicate(true)
		pot_btn.pressed.connect(func() -> void:
			if _controller != null and _controller.state != null and _controller.state.active_potions.size() >= _controller.state.max_potion_slots:
				_show_status_toast("药水槽已满（%d/%d）" % [_controller.state.active_potions.size(), _controller.state.max_potion_slots], "已达当前药水携带上限，可继续前进或在战斗中先饮用旧药水。")
				return
			_potion_reward_claimed = true
			if _controller != null and _controller.state != null:
				_controller.state.active_potions.append(cap_pot.duplicate(true))
			_rebuild_potions_bar()
			potion_reward_claimed.emit(cap_pot)
			_show_status_toast("拾取药水 · %s" % str(cap_pot.get("name", "")), str(cap_pot.get("description", "")))
			_show_loot_screen()
		)
		_loot_list_box.add_child(pot_btn)

	for i in range(_reward_packs.size()):
		var pk: Dictionary = _reward_packs[i]
		if bool(pk.get("claimed", false)):
			continue
		unclaimed_count += 1
		var loot_btn := Button.new()
		loot_btn.text = str(pk.get("label", "向卡组添加一张牌"))
		loot_btn.custom_minimum_size = Vector2(400, 52)
		loot_btn.add_theme_font_size_override("font_size", 18)
		loot_btn.add_theme_color_override("font_color", Color("#f8fafc"))
		var lst := StyleBoxFlat.new()
		lst.bg_color = Color(0.11, 0.16, 0.26, 0.95)
		lst.border_color = Color("#60a5fa")
		lst.set_border_width_all(2)
		lst.set_corner_radius_all(8)
		loot_btn.add_theme_stylebox_override("normal", lst)
		var lst_h := lst.duplicate() as StyleBoxFlat
		lst_h.bg_color = Color(0.16, 0.24, 0.38, 0.98)
		loot_btn.add_theme_stylebox_override("hover", lst_h)
		loot_btn.add_theme_stylebox_override("pressed", lst_h)
		var captured_idx: int = i
		loot_btn.pressed.connect(func() -> void: _open_reward_card_picker(captured_idx))
		_loot_list_box.add_child(loot_btn)

	if unclaimed_count == 0:
		var done_lbl := Label.new()
		done_lbl.text = "已领取全部战利品"
		done_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		done_lbl.add_theme_font_size_override("font_size", 16)
		done_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
		_loot_list_box.add_child(done_lbl)
		_next_stage_btn.text = "前进 →"
	else:
		_next_stage_btn.text = "跳过战利品 →"

	_loot_claimed_label.visible = false


func _open_reward_card_picker(pack_idx: int) -> void:
	## 1:1 复刻《杀戮尖塔》选牌界面：居中大卡并排展示，单击任意一张直接收入卡组并返回战利品页，正下方唯一居中【跳过】按钮
	if pack_idx < 0 or pack_idx >= _reward_packs.size():
		return
	_active_reward_pack_idx = pack_idx
	_selected_reward_idx = -1
	_reward_card_views.clear()

	_result_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_result_panel.custom_minimum_size = Vector2(1200, 480)
	# 彻底移除选牌页上方多余的标题与提示文字，将全部垂直空间让给 5 张大卡牌
	_result_title_label.visible = false
	_result_detail_label.visible = false

	_loot_section.visible = false
	_reward_section.visible = true
	if _reward_confirm_btn != null:
		_reward_confirm_btn.visible = true
		_reward_confirm_btn.disabled = true
	if _reward_skip_btn != null:
		_reward_skip_btn.visible = true
	_reward_view_deck_btn.visible = false
	_next_stage_btn.visible = false
	_retry_result_btn.visible = false
	_draft_result_btn.visible = false

	for child in _reward_cards_box.get_children():
		child.queue_free()

	var rewards: Array = _reward_packs[pack_idx].get("cards", [])
	var active_relics_rew: Array = _run_bonuses_snapshot.get("relics", []) if (_run_bonuses_snapshot.get("relics", []) is Array) else []
	var cur_hp_rew: int = _controller.state.player.hp if (_controller != null and _controller.state != null and _controller.state.player != null) else 80
	var max_hp_rew: int = _controller.state.player.max_hp if (_controller != null and _controller.state != null and _controller.state.player != null) else 80
	var ai_advice_list: Array[Dictionary] = DeckDraftAdvisor.evaluate_offer_cards(
		rewards,
		_deck_ids_snapshot,
		_card_db,
		_synergy_svc,
		{
			"is_shop": false,
			"hp": cur_hp_rew,
			"max_hp": max_hp_rew,
			"stage_index": _stage_index,
			"difficulty_level": _difficulty_level,
			"owned_relics": active_relics_rew,
			"run_bonuses": _run_bonuses_snapshot,
			"enemy_db": _enemy_db,
			"act_boss_enemy_ids": _act_boss_enemy_ids,
			"sim_budget_ms": 360,
			"role_id": _active_role_id
		}
	)
	var r_cnt: int = rewards.size()
	var r_scale: float = 1.12
	var sep_px: int = 18
	if r_cnt == 6:
		r_scale = 0.96
		sep_px = 12
	elif r_cnt == 7:
		r_scale = 0.84
		sep_px = 8
	elif r_cnt >= 8:
		r_scale = clampf(1140.0 / (float(r_cnt) * (CardView.DEFAULT_SIZE.x + 10.0)), 0.66, 0.80)
		sep_px = 6
	_reward_cards_box.add_theme_constant_override("separation", sep_px)
	var slot_w: float = ceil(CardView.DEFAULT_SIZE.x * r_scale + 12.0)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * r_scale + 28.0)

	for idx in range(rewards.size()):
		var item: Dictionary = rewards[idx]
		var def: CardDefinition = item["def"]
		var is_upg: bool = bool(item["upgraded"])

		var holder := Control.new()
		holder.custom_minimum_size = Vector2(slot_w, slot_h)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_reward_cards_box.add_child(holder)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = true
		# 禁用 CardView 内部悬停缩放，避免 mouse_entered/exited 覆盖掉选中放大效果（导致选中反而变小！）
		cv.enable_hover_zoom = false
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = CardView.DEFAULT_SIZE * 0.5
		cv.scale = Vector2(r_scale, r_scale)
		cv.position = Vector2((slot_w - CardView.DEFAULT_SIZE.x) * 0.5, (slot_h - CardView.DEFAULT_SIZE.y) * 0.5)
		var cost_show: int = def.get_cost(is_upg)
		var desc_show: String = DamageCalculator.format_card_description(def, null, null, null, null, is_upg)
		cv.setup(def, _card_db, desc_show, -1, cost_show, def.name + ("+" if is_upg else ""), is_upg, is_upg and cost_show < def.cost)
		cv.set_synergy_rank_badge(int(item.get("synergy_rank", 0)))
		if idx < ai_advice_list.size():
			cv.set_ai_recommend_badge(int(ai_advice_list[idx].get("tier", 0)), str(ai_advice_list[idx].get("reason", "")))
		var captured_idx: int = idx
		cv.card_clicked.connect(func(_v: CardView) -> void: _on_reward_card_clicked(captured_idx))
		holder.add_child(cv)
		_reward_card_views.append(cv)

		if is_inside_tree():
			holder.modulate.a = 0.0
			var tw: Tween = create_tween()
			tw.tween_interval(float(idx) * 0.04)
			tw.tween_property(holder, "modulate:a", 1.0, 0.16)


func _on_reward_card_clicked(card_idx: int) -> void:
	## 1:1 对标《杀戮尖塔 2》交互：单击显著放大上浮突出选中卡牌（其余微压暗退后）并激活底部【确认】按钮！
	if _active_reward_pack_idx < 0 or _active_reward_pack_idx >= _reward_packs.size():
		return
	var rewards: Array = _reward_packs[_active_reward_pack_idx].get("cards", [])
	if card_idx < 0 or card_idx >= rewards.size():
		return
	_selected_reward_idx = card_idx
	var r_cnt: int = rewards.size()
	var base_scale: float = 1.12
	if r_cnt == 6:
		base_scale = 0.96
	elif r_cnt == 7:
		base_scale = 0.84
	elif r_cnt >= 8:
		base_scale = clampf(1140.0 / (float(r_cnt) * (CardView.DEFAULT_SIZE.x + 10.0)), 0.66, 0.80)
	var slot_w: float = ceil(CardView.DEFAULT_SIZE.x * base_scale + 12.0)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * base_scale + 28.0)
	var base_pos := Vector2((slot_w - CardView.DEFAULT_SIZE.x) * 0.5, (slot_h - CardView.DEFAULT_SIZE.y) * 0.5)

	for i in range(_reward_card_views.size()):
		var cv: CardView = _reward_card_views[i]
		if cv == null or not is_instance_valid(cv):
			continue
		var is_sel: bool = (i == _selected_reward_idx)
		cv.pivot_offset = CardView.DEFAULT_SIZE * 0.5
		cv.set_card_state(is_sel, true)
		cv.z_index = 20 if is_sel else 1
		var target_scale: Vector2 = Vector2(base_scale * 1.125, base_scale * 1.125) if is_sel else Vector2(base_scale * 0.946, base_scale * 0.946)
		var target_pos: Vector2 = base_pos + (Vector2(0.0, -24.0) if is_sel else Vector2(0.0, 6.0))
		var target_mod: Color = Color.WHITE if is_sel else Color(0.76, 0.78, 0.84, 1.0)
		if is_inside_tree():
			var tw: Tween = create_tween().set_parallel(true)
			tw.tween_property(cv, "scale", target_scale, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(cv, "position", target_pos, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(cv, "modulate", target_mod, 0.14)
		else:
			cv.scale = target_scale
			cv.position = target_pos
			cv.modulate = target_mod
	if _reward_confirm_btn != null:
		_reward_confirm_btn.disabled = false


func _confirm_selected_reward_card() -> void:
	if _active_reward_pack_idx < 0 or _active_reward_pack_idx >= _reward_packs.size():
		return
	var rewards: Array = _reward_packs[_active_reward_pack_idx].get("cards", [])
	if _selected_reward_idx < 0 or _selected_reward_idx >= rewards.size():
		return
	var item: Dictionary = rewards[_selected_reward_idx]
	var def: CardDefinition = item["def"]
	var is_upg: bool = bool(item["upgraded"])
	var entry_id: String = str(item["entry_id"])
	var disp_name: String = def.name + ("+" if is_upg else "")

	# 1. 立即同步将新卡加入本场持久化主卡组快照（点「我的卡组」立刻能看到刚收的牌！）
	_deck_ids_snapshot.append(entry_id)
	_deck_pile_btn.set_count(_deck_ids_snapshot.size())

	# 2. 标记本条战利品已领取并通知 Main 加入持久化卡组（不强制跳关，回到战利品界面让玩家点击【前进】去地图！）
	_reward_packs[_active_reward_pack_idx]["claimed"] = true
	_reward_packs[_active_reward_pack_idx]["claimed_name"] = disp_name
	reward_card_chosen.emit(entry_id)
	_show_loot_screen()


func _push_log(msg: String) -> void:
	_log_lines.append(msg)
	while _log_lines.size() > 40:
		_log_lines.pop_front()


func _status_cn(sid: String) -> String:
	match sid:
		"strength":
			return "力量"
		"vulnerable":
			return "易伤"
		"rupture":
			return "撕裂"
		_:
			return sid


func _make_panel(bg_color: Color, border_color: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _animate_modal_open(panel: PanelContainer) -> void:
	if panel == null or not is_inside_tree():
		return
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.92, 0.92)
	panel.modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.tween_property(panel, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(panel, "modulate:a", 1.0, 0.16)


func _make_pill(bg_color: Color, border_color: Color) -> PanelContainer:
	var pill := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	pill.add_theme_stylebox_override("panel", style)
	return pill
