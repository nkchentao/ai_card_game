class_name ShopView
extends Control

## Phase 5.7：1:1 复刻《杀戮尖塔 2》无外框全屏直铺商店 UI 与统一交互流程：
## - 彻底移除最外层黄色大框，上排 5 张在售大卡 + 下排 4 张在售大卡与「卡牌移除服务」组成对称 5×2 货架直接悬浮铺展于暗色画幅；
## - 单击任意商品卡进入全屏放大预览确认层（左下【取消】/ 右下【确认购买】），防误触；
## - 卡牌移除服务严格遵循两步确认：全屏牌组选牌网格（左下【取消】）→ 中央放大确认屏（左下【取消】/ 右下【确认】）；
## - 右下角固定全站统一的【离开 →】大按钮返回地图。
signal shop_closed(new_gold: int, new_hp: int, new_deck_ids: Array[String], remove_used: bool)
signal relic_purchased(relic_data: Dictionary, cost: int)
signal potion_purchased(potion_data: Dictionary, cost: int)
signal card_purchased(entry_id: String, cost: int)
signal retry_shop_requested()

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _synergy_svc: CardSynergyService = null
var _relic_db: RelicDatabase = null
var _potion_db: PotionDatabase = null
var _active_role_id: String = ""
var _difficulty_level: int = 3
var _deck_ids: Array[String] = []
var _allowed_card_pools: Array[String] = CardSynergyService.STANDARD_ALLOWED_POOLS.duplicate()
var _act_boss_enemy_ids: Array[String] = []
var _gold: int = 99
var _hp: int = 80
var _max_hp: int = 80
var _base_remove_cost: int = RunMapService.BASE_CARD_REMOVE_COST
var _remove_cost: int = RunMapService.BASE_CARD_REMOVE_COST
var _remove_used: bool = false
var _stock: Array[Dictionary] = []
var _shop_ai_advice: Array[Dictionary] = []
var _shop_ai_plan: Dictionary = {}
var _relic_stock: Array[Dictionary] = []
var _potion_stock: Array[Dictionary] = []
var _owned_relics: Array = []
var _owned_potions_count: int = 0
var _local_cards_added_cnt: int = 0
var _pending_remove_deck_idx: int = -1
var _relic_shelf_row: HBoxContainer = null
var _potion_shelf_row: HBoxContainer = null
var _relics_bar: HBoxContainer = null
var _relic_toast_panel: PanelContainer = null
var _relic_toast_label: Label = null

var _hp_label: Label = null
var _gold_label: Label = null
var _ai_plan_label: Label = null
var _retry_btn: Button = null
var _deck_btn: Button = null
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0

var _top_shelf_row: HBoxContainer = null
var _bottom_shelf_row: HBoxContainer = null
var _leave_btn: Button = null

# 购牌两步确认层
var _buy_confirm_overlay: ColorRect = null
var _buy_confirm_holder: Control = null
var _buy_confirm_price_lbl: Label = null
var _buy_confirm_btn: Button = null
var _pending_buy_idx: int = -1

# 删牌两步确认层
var _remove_overlay: ColorRect = null
var _remove_grid: GridContainer = null
var _remove_confirm_overlay: ColorRect = null
var _remove_confirm_holder: Control = null

# 当前卡组只读查看层
var _deck_overlay: ColorRect = null
var _deck_grid: GridContainer = null


func setup(card_db: CardDatabase, synergy_svc: CardSynergyService = null, enemy_db: EnemyDatabase = null) -> void:
	_card_db = card_db
	_synergy_svc = synergy_svc
	_enemy_db = enemy_db
	_build_ui()


func set_allowed_card_pools(pools: Array[String]) -> void:
	_allowed_card_pools = pools.duplicate()


func set_act_boss_enemy_ids(eids: Array[String]) -> void:
	_act_boss_enemy_ids = eids.duplicate()


func set_synergy_service(synergy_svc: CardSynergyService) -> void:
	_synergy_svc = synergy_svc


func set_relic_database(relic_db: RelicDatabase) -> void:
	_relic_db = relic_db


func set_potion_database(potion_db: PotionDatabase) -> void:
	_potion_db = potion_db


func set_owned_potions_count(cnt: int) -> void:
	_owned_potions_count = maxi(0, cnt)


func open_shop(
		deck_ids: Array[String],
		gold: int,
		hp: int,
		max_hp: int,
		remove_cost: int,
		seed_value: int,
		difficulty_level: int = 3,
		role_id: String = "",
		owned_relics: Array = []
	) -> void:
	_deck_ids = deck_ids.duplicate()
	_active_role_id = role_id
	_difficulty_level = clampi(difficulty_level, 1, 5)
	_owned_relics = owned_relics.duplicate(true)
	_gold = maxi(0, gold)
	_max_hp = maxi(1, max_hp)
	_hp = clampi(hp, 1, _max_hp)
	_base_remove_cost = maxi(25, remove_cost)
	_remove_used = false
	_local_cards_added_cnt = 0
	_pending_remove_deck_idx = -1
	_pending_buy_idx = -1
	var rng := SeededRNG.new(seed_value)
	_stock = RunMapService.roll_shop_cards(_card_db, rng, difficulty_level, RunMapService.DEFAULT_SHOP_CARD_COUNT, _deck_ids, _synergy_svc, _active_role_id, _allowed_card_pools)
	for si in range(_stock.size()):
		var it: Dictionary = _stock[si]
		it["base_price"] = maxi(10, int(it.get("price", 50)))
		it["base_upgraded"] = bool(it.get("upgraded", false))
		_stock[si] = it
	_relic_stock.clear()
	if _relic_db != null and _relic_db.get_sts2_relic_count() > 0:
		var owned_ids: Array[String] = []
		for rr in _owned_relics:
			if rr is Dictionary:
				owned_ids.append(str((rr as Dictionary).get("id", "")))
		var r_rng := SeededRNG.new(seed_value * 19 + 7)
		var rolled_r: Array[Dictionary] = _relic_db.roll_shop_relics(r_rng, owned_ids, 3, _deck_ids, _card_db)
		for rel in rolled_r:
			var raw_mp: int = int(rel.get("merchant_price", rel.get("price", 0)))
			if raw_mp <= 0:
				var r_rar: String = str(rel.get("rarity", "common"))
				raw_mp = 300 if r_rar == "rare" else (225 if r_rar == "uncommon" else (175 if r_rar == "shop" else 150))
			_relic_stock.append({"relic": rel, "base_price": raw_mp, "price": raw_mp, "sold": false})
	_potion_stock.clear()
	if _potion_db != null and _potion_db.get_potion_count() > 0:
		var p_rng := SeededRNG.new(seed_value * 31 + 13)
		_potion_stock = _potion_db.roll_shop_potions(p_rng, 3, _allowed_card_pools)
	_recompute_shelf_discounts_and_upgrades()
	_buy_confirm_overlay.visible = false
	_remove_overlay.visible = false
	_remove_confirm_overlay.visible = false
	_deck_overlay.visible = false
	if _relic_toast_panel != null:
		_relic_toast_panel.visible = false
	_rebuild_relics_bar()
	_refresh_ui()
	_refresh_fullscreen_btn_text()


func _recompute_shelf_discounts_and_upgrades() -> void:
	## 根据当前最新的 _owned_relics 即时重算所有尚未售出卡牌、宝物与删牌服务的折后价与自动升级状态（支持店中买下会员卡/送货员/三颗蛋当场生效！）
	var disc_mult: float = RelicEffectEngine.get_shop_discount_mult(_owned_relics)
	var rm_disc: int = RelicEffectEngine.get_card_remove_discount(_owned_relics)
	_remove_cost = maxi(25, int(round(float(maxi(25, _base_remove_cost - rm_disc)) * disc_mult)))
	for si in range(_stock.size()):
		var it: Dictionary = _stock[si]
		if bool(it.get("sold", false)):
			continue
		var bp: int = int(it.get("base_price", it.get("price", 50)))
		it["price"] = maxi(10, int(round(float(bp) * disc_mult)))
		var cdef: CardDefinition = it.get("def", null)
		var b_upg: bool = bool(it.get("base_upgraded", it.get("upgraded", false)))
		if cdef != null and cdef.has_upgrade() and (b_upg or RelicEffectEngine.should_auto_upgrade_card(_owned_relics, cdef)):
			it["upgraded"] = true
			it["entry_id"] = CardSynergyService.strip_upgrade_suffix(cdef.id) + "+"
		_stock[si] = it
	for ri in range(_relic_stock.size()):
		var rit: Dictionary = _relic_stock[ri]
		if bool(rit.get("sold", false)):
			continue
		var rbp: int = int(rit.get("base_price", rit.get("price", 180)))
		rit["price"] = maxi(50, int(round(float(rbp) * disc_mult)))
		_relic_stock[ri] = rit


func sync_after_relic_purchase(
		new_gold: int,
		new_hp: int,
		new_max_hp: int,
		new_deck_ids: Array[String],
		new_owned_relics: Array = []
	) -> void:
	_gold = maxi(0, new_gold)
	_max_hp = maxi(1, new_max_hp)
	_hp = clampi(new_hp, 1, _max_hp)
	_deck_ids = new_deck_ids.duplicate()
	if not new_owned_relics.is_empty():
		_owned_relics = new_owned_relics.duplicate(true)
	_recompute_shelf_discounts_and_upgrades()
	_rebuild_relics_bar()
	_refresh_ui()


func reopen_existing_state() -> void:
	## 从地图返回尚未离开的商店：保留当前已购/未购状态方便继续逛店，且随时可点顶栏【重选】撤销全部操作重头再选
	_pending_remove_deck_idx = -1
	_pending_buy_idx = -1
	_buy_confirm_overlay.visible = false
	_remove_overlay.visible = false
	_remove_confirm_overlay.visible = false
	_deck_overlay.visible = false
	_refresh_ui()
	_refresh_fullscreen_btn_text()


func should_enable_fullscreen_hotspot() -> bool:
	# 商店所有子遮罩均 offset_top = 46，顶栏 [全屏] 按钮始终暴露可点，只要页面可见即保持热区启用
	return visible


func _process(delta: float) -> void:
	FullscreenHelper.sync_web_button_hotspot("shop", _fullscreen_btn, should_enable_fullscreen_hotspot())
	if not visible:
		return

	_fs_poll_accum += delta
	if _fs_poll_accum >= 0.20:
		_fs_poll_accum = 0.0
		_refresh_fullscreen_btn_text()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg_spire_arena.jpg"):
		bg.texture = load("res://assets/art/bg_spire_arena.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.05, 0.05, 0.09, 0.86)
	add_child(shade)

	# 顶部统一精简状态条
	var top_bar_bg := PanelContainer.new()
	top_bar_bg.anchor_left = 0.0
	top_bar_bg.anchor_right = 1.0
	top_bar_bg.offset_bottom = 46.0
	var tb_st := StyleBoxFlat.new()
	tb_st.bg_color = Color(0.07, 0.09, 0.14, 0.94)
	tb_st.border_color = Color("#475569")
	tb_st.border_width_bottom = 1
	tb_st.content_margin_left = 16
	tb_st.content_margin_right = 16
	tb_st.content_margin_top = 6
	tb_st.content_margin_bottom = 6
	top_bar_bg.add_theme_stylebox_override("panel", tb_st)
	add_child(top_bar_bg)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	top_bar_bg.add_child(top_bar)

	var title_lbl := Label.new()
	title_lbl.text = "商店"
	title_lbl.add_theme_font_size_override("font_size", 18)
	title_lbl.add_theme_color_override("font_color", Color("#fef08a"))
	top_bar.add_child(title_lbl)

	_hp_label = _make_pill("生命 80 / 80", Color(0.24, 0.08, 0.11, 0.92), Color("#f87171"), Color("#fecaca"), top_bar)
	_gold_label = _make_pill("金币 99 G", Color(0.24, 0.18, 0.06, 0.92), Color("#facc15"), Color("#fef08a"), top_bar)
	_ai_plan_label = _make_pill("★ AI建议：计算中...", Color(0.32, 0.07, 0.09, 0.94), Color("#fde047"), Color("#ffffff"), top_bar)

	var relic_scroll := ScrollContainer.new()
	relic_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	relic_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	relic_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	relic_scroll.custom_minimum_size = Vector2(80, 32)
	top_bar.add_child(relic_scroll)

	_relics_bar = HBoxContainer.new()
	_relics_bar.alignment = BoxContainer.ALIGNMENT_BEGIN
	_relics_bar.add_theme_constant_override("separation", 6)
	relic_scroll.add_child(_relics_bar)

	_retry_btn = _make_btn("重开", Vector2(78, 32), Color("#78350f"), Color("#fbbf24"))
	_retry_btn.pressed.connect(func() -> void: retry_shop_requested.emit())
	top_bar.add_child(_retry_btn)

	_deck_btn = _make_btn("卡组 (12)", Vector2(114, 32), Color("#1e3450"), Color("#60a5fa"))
	_deck_btn.pressed.connect(_open_deck_modal)
	top_bar.add_child(_deck_btn)

	_fullscreen_btn = _make_btn("全屏", Vector2(78, 32), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	top_bar.add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)

	# 中央无外框全屏直铺货架（彻底去除黄色粗边大框，商品直接舒展陈列于暗色背景之上）
	var rug_margin := MarginContainer.new()
	rug_margin.anchor_left = 0.0
	rug_margin.anchor_right = 1.0
	rug_margin.anchor_top = 0.0
	rug_margin.anchor_bottom = 1.0
	rug_margin.offset_top = 58.0
	rug_margin.offset_bottom = -16.0
	rug_margin.add_theme_constant_override("margin_left", 28)
	rug_margin.add_theme_constant_override("margin_right", 28)
	add_child(rug_margin)

	var rug_scroll := TouchScrollContainer.new()
	rug_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rug_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rug_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rug_margin.add_child(rug_scroll)

	var rug_vb := VBoxContainer.new()
	rug_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rug_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	rug_vb.add_theme_constant_override("separation", 14)
	rug_scroll.add_child(rug_vb)

	_top_shelf_row = HBoxContainer.new()
	_top_shelf_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_top_shelf_row.add_theme_constant_override("separation", 14)
	rug_vb.add_child(_top_shelf_row)

	_bottom_shelf_row = HBoxContainer.new()
	_bottom_shelf_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_bottom_shelf_row.add_theme_constant_override("separation", 14)
	rug_vb.add_child(_bottom_shelf_row)

	# 商店宝物货架（3 件在售《杀戮尖塔 2》官方宝物，含 1 件商店专属宝物）
	_relic_shelf_row = HBoxContainer.new()
	_relic_shelf_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_relic_shelf_row.add_theme_constant_override("separation", 14)
	rug_vb.add_child(_relic_shelf_row)

	# Phase 21.0：商店药水货架（3 瓶在售《杀戮尖塔 2》官方药水，对齐原版商店布局！）
	_potion_shelf_row = HBoxContainer.new()
	_potion_shelf_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_potion_shelf_row.add_theme_constant_override("separation", 14)
	rug_vb.add_child(_potion_shelf_row)

	# 严格对齐《杀戮尖塔 2》全站统一：右下角悬浮【离开 →】大按钮（与营火/战利品【前进 →】完全同位）
	_leave_btn = _make_btn("离开 →", Vector2(180, 52), Color("#166534"), Color("#fde047"))
	_leave_btn.anchor_left = 1.0
	_leave_btn.anchor_right = 1.0
	_leave_btn.anchor_top = 1.0
	_leave_btn.anchor_bottom = 1.0
	_leave_btn.offset_left = -208.0
	_leave_btn.offset_right = -28.0
	_leave_btn.offset_top = -78.0
	_leave_btn.offset_bottom = -26.0
	_leave_btn.add_theme_font_size_override("font_size", 19)
	_leave_btn.pressed.connect(func() -> void: shop_closed.emit(_gold, _hp, _deck_ids.duplicate(), _remove_used))
	add_child(_leave_btn)

	_build_buy_confirm_overlay()
	_build_remove_overlay()
	_build_remove_confirm_overlay()
	_build_deck_overlay()
	_build_relic_toast()


func _build_relic_toast() -> void:
	_relic_toast_panel = PanelContainer.new()
	_relic_toast_panel.anchor_left = 0.5
	_relic_toast_panel.anchor_right = 0.5
	_relic_toast_panel.offset_left = -220.0
	_relic_toast_panel.offset_right = 220.0
	_relic_toast_panel.offset_top = 54.0
	_relic_toast_panel.offset_bottom = 124.0
	_relic_toast_panel.z_index = 180
	_relic_toast_panel.visible = false
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.06, 0.08, 0.14, 0.96)
	st.border_color = Color("#fbbf24")
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	_relic_toast_panel.add_theme_stylebox_override("panel", st)
	_relic_toast_panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			_relic_toast_panel.visible = false
	)
	add_child(_relic_toast_panel)

	_relic_toast_label = Label.new()
	_relic_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_relic_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_relic_toast_label.add_theme_font_size_override("font_size", 13)
	_relic_toast_label.add_theme_color_override("font_color", Color("#fef3c7"))
	_relic_toast_panel.add_child(_relic_toast_label)


func _rebuild_relics_bar() -> void:
	if _relics_bar == null:
		return
	for c in _relics_bar.get_children():
		c.queue_free()
	for item in _owned_relics:
		if not (item is Dictionary):
			continue
		var rw := RelicBadgeWidget.new(item as Dictionary)
		rw.custom_minimum_size = Vector2(30, 30)
		rw.size = Vector2(30, 30)
		rw.relic_clicked.connect(_on_shop_relic_badge_clicked)
		_relics_bar.add_child(rw)


func _on_shop_relic_badge_clicked(relic_data: Dictionary) -> void:
	if _relic_toast_panel == null or _relic_toast_label == null:
		return
	var rar_lbl: String = RelicDatabase.get_rarity_label(str(relic_data.get("rarity", "starter")))
	_relic_toast_label.text = "【%s · %s】\n%s" % [rar_lbl, str(relic_data.get("name", "宝物")), str(relic_data.get("description", ""))]
	_relic_toast_panel.visible = true


func _build_buy_confirm_overlay() -> void:
	## 商店购牌两步确认层：点击货架任意卡牌居中放大预览（含小/中/大角标与价格），点击【确认购买】再扣费收入卡组，防误触！
	_buy_confirm_overlay = ColorRect.new()
	_buy_confirm_overlay.anchor_left = 0.0
	_buy_confirm_overlay.anchor_right = 1.0
	_buy_confirm_overlay.anchor_top = 0.0
	_buy_confirm_overlay.anchor_bottom = 1.0
	_buy_confirm_overlay.offset_top = 46.0
	_buy_confirm_overlay.color = Color(0.02, 0.04, 0.08, 0.90)
	_buy_confirm_overlay.visible = false
	_buy_confirm_overlay.z_index = 90
	add_child(_buy_confirm_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_buy_confirm_overlay.add_child(center)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	center.add_child(vb)

	_buy_confirm_holder = Control.new()
	_buy_confirm_holder.custom_minimum_size = Vector2(236, 372)
	_buy_confirm_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(_buy_confirm_holder)

	_buy_confirm_price_lbl = Label.new()
	_buy_confirm_price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_buy_confirm_price_lbl.add_theme_font_size_override("font_size", 22)
	_buy_confirm_price_lbl.add_theme_color_override("font_color", Color("#fef08a"))
	_buy_confirm_price_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
	_buy_confirm_price_lbl.add_theme_constant_override("outline_size", 4)
	vb.add_child(_buy_confirm_price_lbl)

	# 全站统一《杀戮尖塔 2》两角悬浮按钮：左下角【取消】 + 右下角【确认购买】
	var cancel_btn := _make_btn("取消", Vector2(154, 50), Color("#7f1d1d"), Color("#fca5a5"))
	cancel_btn.anchor_left = 0.0
	cancel_btn.anchor_right = 0.0
	cancel_btn.anchor_top = 1.0
	cancel_btn.anchor_bottom = 1.0
	cancel_btn.offset_left = 26.0
	cancel_btn.offset_right = 180.0
	cancel_btn.offset_top = -76.0
	cancel_btn.offset_bottom = -26.0
	cancel_btn.add_theme_font_size_override("font_size", 18)
	cancel_btn.pressed.connect(func() -> void:
		_pending_buy_idx = -1
		_buy_confirm_overlay.visible = false
	)
	_buy_confirm_overlay.add_child(cancel_btn)

	_buy_confirm_btn = _make_btn("确认购买", Vector2(180, 52), Color("#15803d"), Color("#86efac"))
	_buy_confirm_btn.anchor_left = 1.0
	_buy_confirm_btn.anchor_right = 1.0
	_buy_confirm_btn.anchor_top = 1.0
	_buy_confirm_btn.anchor_bottom = 1.0
	_buy_confirm_btn.offset_left = -208.0
	_buy_confirm_btn.offset_right = -28.0
	_buy_confirm_btn.offset_top = -78.0
	_buy_confirm_btn.offset_bottom = -26.0
	_buy_confirm_btn.add_theme_font_size_override("font_size", 19)
	_buy_confirm_btn.pressed.connect(func() -> void:
		if _pending_buy_idx >= 0:
			var buy_i: int = _pending_buy_idx
			_pending_buy_idx = -1
			_buy_confirm_overlay.visible = false
			_buy_card(buy_i)
	)
	_buy_confirm_overlay.add_child(_buy_confirm_btn)


func _build_remove_overlay() -> void:
	_remove_overlay = ColorRect.new()
	_remove_overlay.anchor_left = 0.0
	_remove_overlay.anchor_right = 1.0
	_remove_overlay.anchor_top = 0.0
	_remove_overlay.anchor_bottom = 1.0
	_remove_overlay.offset_top = 46.0
	_remove_overlay.color = Color(0.03, 0.05, 0.09, 0.92)
	_remove_overlay.visible = false
	_remove_overlay.z_index = 40
	add_child(_remove_overlay)

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_right", 24)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 84)
	_remove_overlay.add_child(m)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	m.add_child(vb)

	var tl := Label.new()
	tl.text = "选择一张要从牌组中移除的牌"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 26)
	tl.add_theme_color_override("font_color", Color("#fef3c7"))
	vb.add_child(tl)

	var scroll := TouchScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(scroll)

	_remove_grid = GridContainer.new()
	_remove_grid.columns = 5
	_remove_grid.add_theme_constant_override("h_separation", 16)
	_remove_grid.add_theme_constant_override("v_separation", 16)
	scroll.add_child(_remove_grid)

	# 严格还原《杀戮尖塔》左下角【取消】
	var cancel_btn := _make_btn("取消", Vector2(154, 48), Color("#7f1d1d"), Color("#fca5a5"))
	cancel_btn.anchor_left = 0.0
	cancel_btn.anchor_right = 0.0
	cancel_btn.anchor_top = 1.0
	cancel_btn.anchor_bottom = 1.0
	cancel_btn.offset_left = 26.0
	cancel_btn.offset_right = 180.0
	cancel_btn.offset_top = -74.0
	cancel_btn.offset_bottom = -26.0
	cancel_btn.add_theme_font_size_override("font_size", 18)
	cancel_btn.pressed.connect(func() -> void: _remove_overlay.visible = false)
	_remove_overlay.add_child(cancel_btn)


func _build_remove_confirm_overlay() -> void:
	_remove_confirm_overlay = ColorRect.new()
	_remove_confirm_overlay.anchor_left = 0.0
	_remove_confirm_overlay.anchor_right = 1.0
	_remove_confirm_overlay.anchor_top = 0.0
	_remove_confirm_overlay.anchor_bottom = 1.0
	_remove_confirm_overlay.offset_top = 46.0
	_remove_confirm_overlay.color = Color(0.02, 0.04, 0.08, 0.94)
	_remove_confirm_overlay.visible = false
	_remove_confirm_overlay.z_index = 90
	add_child(_remove_confirm_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_remove_confirm_overlay.add_child(center)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 18)
	center.add_child(vb)

	var tl := Label.new()
	tl.text = "确认永久移除这张牌？"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 26)
	tl.add_theme_color_override("font_color", Color("#fecaca"))
	vb.add_child(tl)

	_remove_confirm_holder = Control.new()
	_remove_confirm_holder.custom_minimum_size = Vector2(214, 340)
	_remove_confirm_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(_remove_confirm_holder)

	# 左下角【取消】 + 右下角【确认】
	var cancel_btn := _make_btn("取消", Vector2(154, 50), Color("#7f1d1d"), Color("#fca5a5"))
	cancel_btn.anchor_left = 0.0
	cancel_btn.anchor_right = 0.0
	cancel_btn.anchor_top = 1.0
	cancel_btn.anchor_bottom = 1.0
	cancel_btn.offset_left = 26.0
	cancel_btn.offset_right = 180.0
	cancel_btn.offset_top = -76.0
	cancel_btn.offset_bottom = -26.0
	cancel_btn.add_theme_font_size_override("font_size", 18)
	cancel_btn.pressed.connect(func() -> void: _remove_confirm_overlay.visible = false)
	_remove_confirm_overlay.add_child(cancel_btn)

	var confirm_btn := _make_btn("确认", Vector2(180, 52), Color("#15803d"), Color("#86efac"))
	confirm_btn.anchor_left = 1.0
	confirm_btn.anchor_right = 1.0
	confirm_btn.anchor_top = 1.0
	confirm_btn.anchor_bottom = 1.0
	confirm_btn.offset_left = -208.0
	confirm_btn.offset_right = -28.0
	confirm_btn.offset_top = -78.0
	confirm_btn.offset_bottom = -26.0
	confirm_btn.add_theme_font_size_override("font_size", 19)
	confirm_btn.pressed.connect(func() -> void:
		if _pending_remove_deck_idx >= 0:
			_confirm_remove_card(_pending_remove_deck_idx)
	)
	_remove_confirm_overlay.add_child(confirm_btn)


func _build_deck_overlay() -> void:
	_deck_overlay = ColorRect.new()
	_deck_overlay.anchor_left = 0.0
	_deck_overlay.anchor_right = 1.0
	_deck_overlay.anchor_top = 0.0
	_deck_overlay.anchor_bottom = 1.0
	_deck_overlay.offset_top = 46.0
	_deck_overlay.color = Color(0.03, 0.05, 0.09, 0.92)
	_deck_overlay.visible = false
	_deck_overlay.z_index = 140
	add_child(_deck_overlay)

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 24)
	m.add_theme_constant_override("margin_right", 24)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 84)
	_deck_overlay.add_child(m)

	var scroll := TouchScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m.add_child(scroll)

	_deck_grid = GridContainer.new()
	_deck_grid.columns = 5
	_deck_grid.add_theme_constant_override("h_separation", 14)
	_deck_grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(_deck_grid)

	var close_btn := _make_btn("← 返回", Vector2(154, 48), Color("#7f1d1d"), Color("#fca5a5"))
	close_btn.anchor_left = 0.0
	close_btn.anchor_right = 0.0
	close_btn.anchor_top = 1.0
	close_btn.anchor_bottom = 1.0
	close_btn.offset_left = 26.0
	close_btn.offset_right = 180.0
	close_btn.offset_top = -74.0
	close_btn.offset_bottom = -26.0
	close_btn.add_theme_font_size_override("font_size", 18)
	close_btn.pressed.connect(func() -> void: _deck_overlay.visible = false)
	_deck_overlay.add_child(close_btn)


func _refresh_ui() -> void:
	_hp_label.text = "生命 %d / %d" % [_hp, _max_hp]
	_gold_label.text = "金币 %d G" % _gold
	_deck_btn.text = "卡组 (%d)" % _deck_ids.size()

	for c in _top_shelf_row.get_children():
		c.queue_free()
	for c in _bottom_shelf_row.get_children():
		c.queue_free()
	if _relic_shelf_row != null:
		for c in _relic_shelf_row.get_children():
			c.queue_free()
	if _potion_shelf_row != null:
		for c in _potion_shelf_row.get_children():
			c.queue_free()

	# 先同步药水折后实时价格，再一次性计算商店全局 AI 消费计划（只给 AI 真正会买/会删的项目打标！）
	var disc_pct_now: int = clampi(RelicEffectEngine.get_run_relic_int(_owned_relics, "shop_discount_pct"), 0, 75)
	for pi_p in range(_potion_stock.size()):
		var p_it: Dictionary = _potion_stock[pi_p]
		var bp_p: int = int(p_it.get("base_price", 50))
		p_it["price"] = maxi(10, int(round(float(bp_p) * (1.0 - float(disc_pct_now) / 100.0))))
		_potion_stock[pi_p] = p_it

	# 实时基于最新卡组、金币、血量与遗物执行 A10 级选牌 AI 评估（买卡或删牌后自动重算！）
	_shop_ai_advice = DeckDraftAdvisor.evaluate_offer_cards(
		_stock,
		_deck_ids,
		_card_db,
		_synergy_svc,
		{
			"is_shop": true,
			"gold": _gold,
			"hp": _hp,
			"max_hp": _max_hp,
			"stage_index": maxi(3, _deck_ids.size() - 8),
			"difficulty_level": _difficulty_level,
			"owned_relics": _owned_relics,
			"enemy_db": _enemy_db,
			"act_boss_enemy_ids": _act_boss_enemy_ids,
			"sim_budget_ms": 360,
			"role_id": _active_role_id
		}
	)
	_shop_ai_plan = DeckDraftAdvisor.compute_shop_ai_plan(
		_gold, _deck_ids, _stock, _shop_ai_advice, _relic_stock, _potion_stock,
		_owned_relics, _owned_potions_count, _remove_used, _remove_cost, _card_db,
		{"act_num": 1 if _deck_ids.size() < 16 else (2 if _deck_ids.size() < 21 else 3), "role_id": _active_role_id, "hp": _hp, "max_hp": _max_hp}
	)
	if _ai_plan_label != null:
		var steps_txt: Array[String] = []
		if not (_shop_ai_plan.get("buy_potion_indices", []) as Array).is_empty():
			steps_txt.append("买标红药水")
		if bool(_shop_ai_plan.get("should_remove_card", false)):
			steps_txt.append("删牌")
		if not (_shop_ai_plan.get("buy_card_tiers", {}) as Dictionary).is_empty():
			steps_txt.append("买标红/橙卡牌")
		if not (_shop_ai_plan.get("buy_relic_indices", []) as Array).is_empty():
			steps_txt.append("买标红宝物")
		if steps_txt.is_empty():
			_ai_plan_label.text = "✓ AI建议：无必买项，可直接离开"
		else:
			_ai_plan_label.text = "★ AI建议：" + " → ".join(steps_txt)

	# 上排：5 张商品大卡
	for i in range(mini(5, _stock.size())):
		_top_shelf_row.add_child(_build_shop_card_slot(i))

	# 下排：其余 4 张商品大卡（共 9 张）+ 右侧《杀戮尖塔》经典「卡牌移除服务」大卡，组成对称 5×2 货架
	for i in range(5, _stock.size()):
		_bottom_shelf_row.add_child(_build_shop_card_slot(i))
	_bottom_shelf_row.add_child(_build_purge_service_slot())

	# 底部宝物货架：3 件在售 STS2 宝物（点击直接购入并立即生效！）
	if _relic_shelf_row != null:
		for ri in range(_relic_stock.size()):
			_relic_shelf_row.add_child(_build_shop_relic_slot(ri))
	# 底部药水货架：3 瓶在售 STS2 药水
	if _potion_shelf_row != null:
		for pi in range(_potion_stock.size()):
			_potion_shelf_row.add_child(_build_shop_potion_slot(pi))


func _build_shop_relic_slot(idx: int) -> PanelContainer:
	var item: Dictionary = _relic_stock[idx]
	var rel: Dictionary = item.get("relic", {})
	var price: int = int(item.get("price", 180))
	var sold: bool = bool(item.get("sold", false))
	var can_afford: bool = (not sold and _gold >= price)
	var rar: String = str(rel.get("rarity", "common"))
	var rcol: Color = RelicDatabase.get_rarity_color(rar)

	var buy_relics: Array = _shop_ai_plan.get("buy_relic_indices", [])
	var is_ai_relic: bool = (not sold and can_afford and buy_relics.has(idx))

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(292, 86)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.16, 0.10, 0.20, 0.96) if is_ai_relic else (Color(0.11, 0.09, 0.17, 0.94) if not sold else Color(0.08, 0.08, 0.11, 0.55))
	st.border_color = Color("#fde047") if is_ai_relic else (rcol if can_afford else Color("#475569"))
	st.set_border_width_all(3 if is_ai_relic else 2)
	st.set_corner_radius_all(10)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	card.add_theme_stylebox_override("panel", st)

	var wrap := Control.new()
	wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.add_child(wrap)

	var hb := HBoxContainer.new()
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.add_theme_constant_override("separation", 10)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(hb)

	var badge := RelicBadgeWidget.new(rel)
	badge.custom_minimum_size = Vector2(40, 40)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if sold:
		badge.modulate = Color(0.45, 0.45, 0.50, 0.7)
	hb.add_child(badge)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(vb)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 6)
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(title_row)

	var tl := Label.new()
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.text = ("%s · %dG" % [str(rel.get("name", "宝物")), price]) if not sold else ("%s（已售出）" % str(rel.get("name", "宝物")))
	tl.add_theme_font_size_override("font_size", 14)
	tl.add_theme_color_override("font_color", Color("#fef08a") if can_afford else (Color("#64748b") if sold else Color("#f87171")))
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_child(tl)

	if is_ai_relic:
		title_row.add_child(_make_shop_ai_pill("★ AI强推"))

	var dl := Label.new()
	dl.text = str(rel.get("description", ""))
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.add_theme_font_size_override("font_size", 11)
	dl.add_theme_color_override("font_color", Color("#cbd5e1") if not sold else Color("#475569"))
	dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(dl)

	if not sold:
		var hit := Button.new()
		hit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hit.flat = true
		hit.disabled = not can_afford
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if can_afford else Control.CURSOR_ARROW
		var emp := StyleBoxEmpty.new()
		hit.add_theme_stylebox_override("normal", emp)
		hit.add_theme_stylebox_override("hover", emp)
		hit.add_theme_stylebox_override("pressed", emp)
		hit.add_theme_stylebox_override("disabled", emp)
		hit.add_theme_stylebox_override("focus", emp)
		var cap_ri: int = idx
		hit.pressed.connect(func() -> void: _buy_relic(cap_ri))
		wrap.add_child(hit)
	return card


func _buy_relic(idx: int) -> void:
	if idx < 0 or idx >= _relic_stock.size():
		return
	var item: Dictionary = _relic_stock[idx]
	if bool(item.get("sold", false)):
		return
	var price: int = int(item.get("price", 180))
	if _gold < price:
		return
	_gold -= price
	item["sold"] = true
	_relic_stock[idx] = item
	var rel: Dictionary = (item.get("relic", {}) as Dictionary).duplicate(true)
	_owned_relics.append(rel)
	_recompute_shelf_discounts_and_upgrades()
	_rebuild_relics_bar()
	relic_purchased.emit(rel, price)
	_refresh_ui()


func _build_shop_potion_slot(idx: int) -> PanelContainer:
	var item: Dictionary = _potion_stock[idx]
	var pot: Dictionary = item.get("potion", {})
	var base_p: int = int(item.get("base_price", 50))
	var disc_pct: int = clampi(RelicEffectEngine.get_run_relic_int(_owned_relics, "shop_discount_pct"), 0, 75)
	var price: int = maxi(10, int(round(float(base_p) * (1.0 - float(disc_pct) / 100.0))))
	item["price"] = price
	_potion_stock[idx] = item
	var sold: bool = bool(item.get("sold", false))
	var max_slots: int = PotionDatabase.calc_max_potion_slots(_owned_relics)
	var slot_full: bool = (_owned_potions_count >= max_slots)
	var can_buy: bool = (not sold and _gold >= price and not slot_full and not PotionDatabase.has_sozu(_owned_relics))
	var pcol := Color(str(pot.get("color", "#38bdf8")))

	var buy_pots: Array = _shop_ai_plan.get("buy_potion_indices", [])
	var is_ai_pot: bool = (not sold and can_buy and buy_pots.has(idx))

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(292, 72)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.14, 0.14, 0.24, 0.96) if is_ai_pot else (Color(0.08, 0.12, 0.19, 0.94) if not sold else Color(0.08, 0.08, 0.11, 0.55))
	st.border_color = Color("#fde047") if is_ai_pot else (pcol if can_buy else Color("#475569"))
	st.set_border_width_all(3 if is_ai_pot else 2)
	st.set_corner_radius_all(10)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 5
	st.content_margin_bottom = 5
	card.add_theme_stylebox_override("panel", st)

	var wrap := Control.new()
	wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.add_child(wrap)

	var hb := HBoxContainer.new()
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.add_theme_constant_override("separation", 8)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(hb)

	var icon_lbl := Label.new()
	icon_lbl.text = str(pot.get("name", "药")).substr(0, 1)
	icon_lbl.custom_minimum_size = Vector2(32, 32)
	icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	icon_lbl.add_theme_font_size_override("font_size", 16)
	icon_lbl.add_theme_color_override("font_color", Color.WHITE)
	var ic_bg := StyleBoxFlat.new()
	ic_bg.bg_color = pcol.darkened(0.32) if not sold else Color(0.25, 0.25, 0.30, 0.7)
	ic_bg.border_color = pcol
	ic_bg.set_border_width_all(2)
	ic_bg.set_corner_radius_all(8)
	icon_lbl.add_theme_stylebox_override("normal", ic_bg)
	icon_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(icon_lbl)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 1)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(vb)

	var pot_title_row := HBoxContainer.new()
	pot_title_row.add_theme_constant_override("separation", 6)
	pot_title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(pot_title_row)

	var title_lbl := Label.new()
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var status_s: String = "已售罄" if sold else ("槽已满" if slot_full else "%d G" % price)
	title_lbl.text = "%s · %s" % [str(pot.get("name", "药水")), status_s]
	title_lbl.add_theme_font_size_override("font_size", 13)
	title_lbl.add_theme_color_override("font_color", pcol.lightened(0.28) if can_buy else Color("#94a3b8"))
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pot_title_row.add_child(title_lbl)

	if is_ai_pot:
		pot_title_row.add_child(_make_shop_ai_pill("★ AI必买"))

	var desc_lbl := Label.new()
	desc_lbl.text = str(pot.get("description", ""))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_font_size_override("font_size", 11)
	desc_lbl.add_theme_color_override("font_color", Color("#cbd5e1") if not sold else Color("#64748b"))
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(desc_lbl)

	if not sold:
		var hit := Button.new()
		hit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hit.flat = true
		hit.disabled = not can_buy
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if can_buy else Control.CURSOR_ARROW
		var emp := StyleBoxEmpty.new()
		hit.add_theme_stylebox_override("normal", emp)
		hit.add_theme_stylebox_override("hover", emp)
		hit.add_theme_stylebox_override("pressed", emp)
		hit.add_theme_stylebox_override("disabled", emp)
		hit.add_theme_stylebox_override("focus", emp)
		var cap_pi: int = idx
		hit.pressed.connect(func() -> void: _buy_potion(cap_pi))
		wrap.add_child(hit)
	return card


func _buy_potion(idx: int) -> void:
	if idx < 0 or idx >= _potion_stock.size():
		return
	var item: Dictionary = _potion_stock[idx]
	if bool(item.get("sold", false)):
		return
	var max_slots: int = PotionDatabase.calc_max_potion_slots(_owned_relics)
	if _owned_potions_count >= max_slots or PotionDatabase.has_sozu(_owned_relics):
		return
	var price: int = int(item.get("price", 50))
	if _gold < price:
		return
	_gold -= price
	item["sold"] = true
	_potion_stock[idx] = item
	_owned_potions_count += 1
	var pot: Dictionary = (item.get("potion", {}) as Dictionary).duplicate(true)
	potion_purchased.emit(pot, price)
	_refresh_ui()


func _build_shop_card_slot(idx: int) -> VBoxContainer:
	var item: Dictionary = _stock[idx]
	var sold: bool = bool(item.get("sold", false))
	var price: int = int(item.get("price", 50))
	var on_sale: bool = bool(item.get("on_sale", false))
	var can_afford: bool = (_gold >= price)
	var def: CardDefinition = item["def"]
	var is_upg: bool = bool(item.get("upgraded", false))

	var s: float = 0.80
	var slot_w: float = ceil(CardView.DEFAULT_SIZE.x * s + 10.0)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * s + 22.0)

	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 4)

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(slot_w, slot_h)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(holder)

	if not sold:
		var cv := CardView.new()
		cv.set_scroll_friendly(true)
		cv.enable_hover_zoom = can_afford
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(s, s)
		cv.position = Vector2(5.0, 16.0)
		cv.setup_static(def, is_upg)
		cv.set_synergy_rank_badge(int(item.get("synergy_rank", 0)))
		var buy_cards_map: Dictionary = _shop_ai_plan.get("buy_card_tiers", {})
		var plan_tier: int = int(buy_cards_map.get(idx, DeckDraftAdvisor.TIER_NONE))
		var plan_reason: String = str(_shop_ai_advice[idx].get("reason", "")) if (plan_tier > 0 and idx < _shop_ai_advice.size()) else ""
		cv.set_ai_recommend_badge(plan_tier, plan_reason)
		if not can_afford:
			cv.modulate = Color(0.70, 0.70, 0.75, 0.88)
		var cap_idx: int = idx
		cv.card_clicked.connect(func(_v: CardView) -> void: _show_buy_confirm(cap_idx))
		holder.add_child(cv)

		if on_sale:
			var sale_badge := PanelContainer.new()
			sale_badge.position = Vector2(slot_w - 50.0, slot_h - 26.0)
			sale_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var sb_st := StyleBoxFlat.new()
			sb_st.bg_color = Color("#dc2626")
			sb_st.border_color = Color("#fef08a")
			sb_st.set_border_width_all(2)
			sb_st.set_corner_radius_all(6)
			sb_st.content_margin_left = 6
			sb_st.content_margin_right = 6
			sale_badge.add_theme_stylebox_override("panel", sb_st)
			var slbl := Label.new()
			slbl.text = "特价"
			slbl.add_theme_font_size_override("font_size", 12)
			slbl.add_theme_color_override("font_color", Color("#ffffff"))
			sale_badge.add_child(slbl)
			holder.add_child(sale_badge)

	var price_lbl := Label.new()
	price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price_lbl.add_theme_font_size_override("font_size", 16)
	price_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	price_lbl.add_theme_constant_override("outline_size", 3)
	if sold:
		price_lbl.text = ""
	else:
		price_lbl.text = "%d 金币" % price
		price_lbl.add_theme_color_override("font_color", Color("#fef08a") if can_afford else Color("#f87171"))
	col.add_child(price_lbl)
	return col


func _build_purge_service_slot() -> VBoxContainer:
	var can_use: bool = (not _remove_used and _gold >= _remove_cost and _deck_ids.size() > 1)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 4)

	var is_ai_rm: bool = (can_use and bool(_shop_ai_plan.get("should_remove_card", false)))
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(159, 249)
	btn.disabled = not can_use
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.24, 0.09, 0.16, 0.96) if is_ai_rm else (Color(0.18, 0.08, 0.14, 0.94) if not _remove_used else Color(0.10, 0.11, 0.14, 0.72))
	st.border_color = Color("#fde047") if is_ai_rm else (Color("#f472b6") if can_use else Color("#475569"))
	st.set_border_width_all(3)
	st.set_corner_radius_all(12)
	var st_h := st.duplicate() as StyleBoxFlat
	st_h.bg_color = Color(0.28, 0.11, 0.20, 0.98)
	btn.add_theme_stylebox_override("normal", st)
	btn.add_theme_stylebox_override("hover", st_h)
	btn.add_theme_stylebox_override("pressed", st_h)
	btn.add_theme_stylebox_override("disabled", st)
	btn.pressed.connect(_open_remove_overlay)
	col.add_child(btn)

	var vb := VBoxContainer.new()
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	if is_ai_rm:
		var rm_pill: PanelContainer = _make_shop_ai_pill("★ AI必删")
		rm_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		vb.add_child(rm_pill)

	var tl := Label.new()
	tl.text = "卡牌移除服务" if not _remove_used else "已售罄"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 18)
	tl.add_theme_color_override("font_color", Color("#fbcfe8") if not _remove_used else Color("#64748b"))
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(tl)

	var dl := Label.new()
	dl.text = "从你的牌组中\n永久移除 1 张牌" if not _remove_used else "本商店限用 1 次"
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dl.add_theme_font_size_override("font_size", 13)
	dl.add_theme_color_override("font_color", Color("#e2e8f0") if not _remove_used else Color("#64748b"))
	dl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(dl)

	var price_lbl := Label.new()
	price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	price_lbl.add_theme_font_size_override("font_size", 16)
	price_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	price_lbl.add_theme_constant_override("outline_size", 3)
	if _remove_used:
		price_lbl.text = ""
	else:
		price_lbl.text = "%d 金币" % _remove_cost
		price_lbl.add_theme_color_override("font_color", Color("#fef08a") if can_use else Color("#f87171"))
	col.add_child(price_lbl)
	return col


func _show_buy_confirm(idx: int) -> void:
	if idx < 0 or idx >= _stock.size():
		return
	var item: Dictionary = _stock[idx]
	if bool(item.get("sold", false)):
		return
	var def: CardDefinition = item["def"]
	var is_upg: bool = bool(item.get("upgraded", false))
	var price: int = int(item.get("price", 50))
	var can_afford: bool = (_gold >= price)

	_pending_buy_idx = idx
	for c in _buy_confirm_holder.get_children():
		c.queue_free()

	var cv := CardView.new()
	cv.enable_hover_zoom = false
	cv.show_keyword_tooltip_on_select = true
	cv.custom_minimum_size = CardView.DEFAULT_SIZE
	cv.size = CardView.DEFAULT_SIZE
	cv.pivot_offset = CardView.DEFAULT_SIZE * 0.5
	cv.scale = Vector2(1.22, 1.22)
	cv.position = Vector2((236.0 - CardView.DEFAULT_SIZE.x) * 0.5, (372.0 - CardView.DEFAULT_SIZE.y) * 0.5)
	cv.setup_static(def, is_upg)
	cv.set_synergy_rank_badge(int(item.get("synergy_rank", 0)))
	var buy_cards_map2: Dictionary = _shop_ai_plan.get("buy_card_tiers", {})
	var plan_tier2: int = int(buy_cards_map2.get(idx, DeckDraftAdvisor.TIER_NONE))
	var plan_reason2: String = str(_shop_ai_advice[idx].get("reason", "")) if (plan_tier2 > 0 and idx < _shop_ai_advice.size()) else ""
	cv.set_ai_recommend_badge(plan_tier2, plan_reason2)
	cv.set_card_state(true, true)
	_buy_confirm_holder.add_child(cv)

	_buy_confirm_price_lbl.text = "%d 金币" % price if can_afford else "%d 金币（金币不足）" % price
	_buy_confirm_price_lbl.add_theme_color_override("font_color", Color("#fef08a") if can_afford else Color("#f87171"))
	_buy_confirm_btn.disabled = not can_afford
	move_child(_buy_confirm_overlay, get_child_count() - 1)
	_buy_confirm_overlay.visible = true


func _buy_card(idx: int) -> void:
	if idx < 0 or idx >= _stock.size():
		return
	var item: Dictionary = _stock[idx]
	if bool(item.get("sold", false)):
		return
	var price: int = int(item.get("price", 50))
	if _gold < price:
		return
	var entry_id: String = str(item["entry_id"])
	item["sold"] = true
	_stock[idx] = item
	if card_purchased.get_connections().size() > 0:
		card_purchased.emit(entry_id, price)
	else:
		_gold -= price
		_deck_ids.append(entry_id)
		var local_rs: Dictionary = {
			"hp": _hp,
			"max_hp": _max_hp,
			"gold": _gold,
			"deck_ids": _deck_ids.duplicate(),
			"bonuses": {"relics": _owned_relics, "_cards_added_cnt": _local_cards_added_cnt}
		}
		RelicEffectEngine.apply_card_added_relics(entry_id, local_rs, true)
		_hp = int(local_rs["hp"])
		_max_hp = int(local_rs["max_hp"])
		_gold = int(local_rs["gold"])
		_local_cards_added_cnt = int((local_rs["bonuses"] as Dictionary).get("_cards_added_cnt", _local_cards_added_cnt))
		_deck_ids.clear()
		for cid in local_rs["deck_ids"]:
			_deck_ids.append(str(cid))
		_refresh_ui()


func _open_remove_overlay() -> void:
	if _remove_used or _gold < _remove_cost or _deck_ids.size() <= 1:
		return
	for c in _remove_grid.get_children():
		c.queue_free()
	var vp_w: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_remove_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.98, 1.32)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 16.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)
	var ai_rm_idx: int = DeckDraftAdvisor.find_worst_card_to_remove(_deck_ids)
	for i in range(_deck_ids.size()):
		var raw_id: String = _deck_ids[i]
		var is_upg: bool = raw_id.ends_with("+")
		var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if is_upg else raw_id
		var def: CardDefinition = _card_db.get_card(clean_id)
		if def == null:
			continue
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_remove_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 10.0)
		cv.setup_static(def, is_upg)
		if i == ai_rm_idx:
			cv.set_ai_recommend_badge(DeckDraftAdvisor.TIER_STRONG, "AI推荐优先移除此牌")
		var cap_i: int = i
		cv.card_clicked.connect(func(_v: CardView) -> void: _show_remove_confirm(cap_i))
		slot.add_child(cv)
	move_child(_remove_overlay, get_child_count() - 1)
	_remove_overlay.visible = true


func _make_shop_ai_pill(txt: String) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.z_index = 25
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#dc2626")
	st.border_color = Color("#fef08a")
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.content_margin_left = 7
	st.content_margin_right = 7
	st.content_margin_top = 1
	st.content_margin_bottom = 1
	pill.add_theme_stylebox_override("panel", st)
	var lb := Label.new()
	lb.text = txt
	lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lb.add_theme_font_size_override("font_size", 11)
	lb.add_theme_color_override("font_color", Color("#ffffff"))
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(lb)
	return pill


func _show_remove_confirm(deck_idx: int) -> void:
	if deck_idx < 0 or deck_idx >= _deck_ids.size():
		return
	var raw_id: String = _deck_ids[deck_idx]
	var is_upg: bool = raw_id.ends_with("+")
	var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if is_upg else raw_id
	var def: CardDefinition = _card_db.get_card(clean_id)
	if def == null:
		return
	_pending_remove_deck_idx = deck_idx
	for c in _remove_confirm_holder.get_children():
		c.queue_free()
	var cv := CardView.new()
	cv.setup_static(def, is_upg)
	cv.scale = Vector2(1.12, 1.12)
	cv.position = Vector2(4, 4)
	_remove_confirm_holder.add_child(cv)
	move_child(_remove_confirm_overlay, get_child_count() - 1)
	_remove_confirm_overlay.visible = true


func _confirm_remove_card(deck_idx: int) -> void:
	if _remove_used or _gold < _remove_cost or deck_idx < 0 or deck_idx >= _deck_ids.size():
		return
	_gold -= _remove_cost
	_remove_used = true
	_deck_ids.remove_at(deck_idx)
	_pending_remove_deck_idx = -1
	_remove_confirm_overlay.visible = false
	_remove_overlay.visible = false
	_refresh_ui()


func _open_deck_modal() -> void:
	for c in _deck_grid.get_children():
		c.queue_free()
	var vp_w: float = get_viewport_rect().size.x if is_inside_tree() else 1280.0
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_deck_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.98, 1.32)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 16.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)
	for raw_id in _deck_ids:
		var is_upg: bool = raw_id.ends_with("+")
		var clean_id: String = raw_id.substr(0, raw_id.length() - 1) if is_upg else raw_id
		var def: CardDefinition = _card_db.get_card(clean_id)
		if def == null:
			continue
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_deck_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 10.0)
		cv.setup_static(def, is_upg)
		slot.add_child(cv)
	move_child(_deck_overlay, get_child_count() - 1)
	_deck_overlay.visible = true


func _on_fullscreen_pressed() -> void:
	FullscreenHelper.toggle_fullscreen()
	_refresh_fullscreen_btn_text()


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = "退出全屏" if FullscreenHelper.is_fullscreen() else "全屏"
	FullscreenHelper.sync_web_button_hotspot("shop", _fullscreen_btn, should_enable_fullscreen_hotspot())


func _make_pill(txt: String, bg_c: Color, rim_c: Color, txt_c: Color, parent: Control) -> Label:
	var box := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = bg_c
	st.border_color = rim_c
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 3
	st.content_margin_bottom = 3
	box.add_theme_stylebox_override("panel", st)
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", txt_c)
	box.add_child(lbl)
	parent.add_child(box)
	return lbl


func _make_btn(txt: String, min_sz: Vector2, bg_c: Color, rim_c: Color) -> Button:
	var btn := Button.new()
	btn.text = txt
	btn.custom_minimum_size = min_sz
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	var st := StyleBoxFlat.new()
	st.bg_color = bg_c
	st.border_color = rim_c
	st.set_border_width_all(2)
	st.set_corner_radius_all(9)
	var st_h := st.duplicate() as StyleBoxFlat
	st_h.bg_color = bg_c.lightened(0.14)
	var st_dis := st.duplicate() as StyleBoxFlat
	st_dis.bg_color = Color(0.12, 0.15, 0.22, 0.86)
	st_dis.border_color = Color("#475569")
	btn.add_theme_stylebox_override("normal", st)
	btn.add_theme_stylebox_override("hover", st_h)
	btn.add_theme_stylebox_override("pressed", st)
	btn.add_theme_stylebox_override("disabled", st_dis)
	btn.add_theme_color_override("font_disabled_color", Color("#64748b"))
	return btn
