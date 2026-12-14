class_name DeckDraftView
extends Control

## Phase 3.0 纯横屏无顶栏选牌界面（只面向横屏设计）：
## - 移除顶部通栏导航条，左侧全高铺满大尺寸高卡面卡牌池（极细牌间距、触屏在卡牌上丝滑滚动）；
## - 右侧上方为独立菜单区（英雄演化形态 + 全屏按钮 + 卡组/卡包统计），右侧下方为大字体、大行高、大操作按钮的购物车与 1~5 级难度选择。
signal start_battle_requested(deck_ids: Array, hero_title: String, start_stage_idx: int, difficulty_level: int)
signal back_to_home_requested()

const RIGHT_SIDEBAR_WIDTH: float = 344.0
const MIN_POOL_SLOT_W: float = 198.0
const POOL_GRID_H_SEP: int = 0
const POOL_GRID_V_SEP: int = 2

var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _synergy_svc: CardSynergyService = null
var _draft_service: DeckDraftService = null
var _role_preset_dropdown: OptionButton = null
var _dropdown_roles: Array[Dictionary] = []

var _filter_pool: String = "ironclad" # all | ironclad | silent | defect | regent | necrobinder（默认铁甲战士，可一键切换五职业或全部）
var _filter_type: String = "all" # all | attack | skill | power
var _filter_tag: String = "all"
var _preview_upgraded: bool = false
var _pool_released: bool = false
var _selected_difficulty: int = 3
var _diff_buttons: Array[Button] = []
var _last_added_entry_id: String = ""
var _current_card_scale: float = 1.18
var _last_pool_layout_w: float = -1.0

var _identity_title_label: Label = null
var _pool_title_label: Label = null
var _pool_scroll: TouchScrollContainer = null
var _pool_grid: GridContainer = null
var _pool_entries: Array[Dictionary] = [] # [{slot, cv, badge}]
var _deck_count_label: Label = null
var _deck_breakdown_label: Label = null
var _pack_count_label: Label = null
var _diff_info_label: Label = null
var _deck_scroll: TouchScrollContainer = null
var _deck_list_box: VBoxContainer = null
var _start_button: Button = null
var _upgrade_toggle_btn: Button = null
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0
var _card_badge_panels: Dictionary = {} # entry_id -> PanelContainer
var _card_badge_labels: Dictionary = {} # entry_id -> Label
var _pool_buttons: Dictionary = {}
var _type_buttons: Dictionary = {}
var _tag_buttons: Dictionary = {}


func setup(card_db: CardDatabase, enemy_db: EnemyDatabase = null, synergy_svc: CardSynergyService = null) -> void:
	_card_db = card_db
	_enemy_db = enemy_db
	_synergy_svc = synergy_svc
	if _enemy_db == null:
		_enemy_db = EnemyDatabase.new()
		_enemy_db.load_default_data()
	if _synergy_svc == null:
		_synergy_svc = CardSynergyService.new()
		_synergy_svc.load_from_file()
	_draft_service = DeckDraftService.new(card_db)
	if not _card_db.packs_changed.is_connected(_on_packs_changed):
		_card_db.packs_changed.connect(_on_packs_changed)
	_build_ui()
	_rebuild_card_pool()
	_refresh_all()
	call_deferred("_relayout_pool_grid", true)


func apply_role_starter_preset(role_index: int) -> bool:
	## 供套牌模式角色初始卡牌下拉框或测试调用：按角色索引一键加载对应角色的 10 张初始牌
	if role_index < 0 or role_index >= _dropdown_roles.size():
		return false
	var role: Dictionary = _dropdown_roles[role_index]
	var role_id: String = str(role.get("id", ""))
	if _synergy_svc == null or role_id.is_empty():
		return false
	var starter: Array[String] = _synergy_svc.get_role_starter_deck(role_id)
	if starter.is_empty():
		return false
	_last_added_entry_id = ""
	_draft_service.set_deck_ids(starter)
	if _role_preset_dropdown != null and (role_index + 1) < _role_preset_dropdown.item_count:
		_role_preset_dropdown.select(role_index + 1)
	_refresh_all()
	return true


func get_role_dropdown() -> OptionButton:
	return _role_preset_dropdown


func get_draft_deck_ids() -> Array[String]:
	return _draft_service.get_deck_ids() if _draft_service != null else []


func _on_packs_changed() -> void:
	if _pool_grid != null and not _pool_released:
		_rebuild_card_pool()
		_refresh_all()


func release_pool_cards() -> void:
	## 离开选牌页进入地图/战斗时释放卡池大批量预览 CardView，显著降低移动端 WebGL2 显存压力
	if _pool_released or _pool_grid == null:
		return
	_pool_released = true
	for child in _pool_grid.get_children():
		child.queue_free()
	_pool_entries.clear()
	_card_badge_panels.clear()
	_card_badge_labels.clear()


func ensure_pool_built() -> void:
	## 返回选牌页时按需恢复卡池预览
	if _pool_released and _pool_grid != null:
		_pool_released = false
		_rebuild_card_pool()
		_refresh_all()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 1. 尖塔大厅背景 + 轻柔和石板暗调遮罩
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg_spire_arena.jpg"):
		bg.texture = load("res://assets/art/bg_spire_arena.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.05, 0.08, 0.14, 0.54)
	add_child(shade)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 8)
	root_margin.add_theme_constant_override("margin_right", 8)
	root_margin.add_theme_constant_override("margin_top", 8)
	root_margin.add_theme_constant_override("margin_bottom", 8)
	add_child(root_margin)

	# 2. 纯横屏无顶栏左右双分屏：左全高大卡牌池 + 右(上菜单区 + 下大字大按钮购物车)
	var body_hbox := HBoxContainer.new()
	body_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_hbox.add_theme_constant_override("separation", 8)
	root_margin.add_child(body_hbox)

	# === 左侧：全高无框大卡牌展示区 ===
	var left_panel := PanelContainer.new()
	var left_st := StyleBoxEmpty.new()
	left_st.content_margin_left = 6
	left_st.content_margin_right = 6
	left_st.content_margin_top = 4
	left_st.content_margin_bottom = 4
	left_panel.add_theme_stylebox_override("panel", left_st)
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hbox.add_child(left_panel)

	var left_vbox := VBoxContainer.new()
	left_vbox.add_theme_constant_override("separation", 5)
	left_panel.add_child(left_vbox)

	# 筛选行 1：角色筛选（全部 12 职业横向丝滑滑动）+ 数量 + 升级版(+)预览开关
	var filter_row_1 := HBoxContainer.new()
	filter_row_1.add_theme_constant_override("separation", 4)
	left_vbox.add_child(filter_row_1)

	var pool_scroll := TouchScrollContainer.new()
	pool_scroll.enable_vertical_drag = false
	pool_scroll.enable_horizontal_drag = true
	pool_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pool_scroll.custom_minimum_size = Vector2(0, 32)
	pool_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	filter_row_1.add_child(pool_scroll)

	var pool_btn_row := HBoxContainer.new()
	pool_btn_row.add_theme_constant_override("separation", 4)
	pool_scroll.add_child(pool_btn_row)

	for rpair in [
		["all", "全部", Color("#1e293b"), Color("#94a3b8")],
		["ironclad", "铁甲战士", Color("#3b1a1c"), Color("#f87171")],
		["silent", "静默猎手", Color("#11382c"), Color("#34d399")],
		["defect", "故障机器人", Color("#102c42"), Color("#38bdf8")],
		["regent", "储君", Color("#3b2a10"), Color("#fbbf24")],
		["necrobinder", "亡灵契约师", Color("#2d163b"), Color("#c084fc")],
		["fool", "愚者", Color("#361626"), Color("#fb7185")],
		["cultist", "邪教徒", Color("#330d1d"), Color("#f43f5e")],
		["engineer", "工程师", Color("#301e0c"), Color("#f59e0b")],
		["runesmith", "符文铁匠", Color("#0f2a36"), Color("#22d3ee")],
		["gambler", "蛇教赌徒", Color("#2e220c"), Color("#eab308")],
		["prophet", "先知", Color("#1b153b"), Color("#818cf8")],
		["geowalker", "地壳行者", Color("#2c1d14"), Color("#fb923c")]
	]:
		var pid: String = rpair[0]
		var btn_w: float = 54.0 if pid == "all" else (86.0 if str(rpair[1]).length() >= 5 else (74.0 if str(rpair[1]).length() >= 4 else 58.0))
		var rbtn := _make_styled_button(rpair[1], Vector2(btn_w, 30), rpair[2], rpair[3])
		rbtn.add_theme_font_size_override("font_size", 12)
		rbtn.pressed.connect(func() -> void:
			_filter_pool = pid
			_rebuild_card_pool()
			_refresh_all()
		)
		pool_btn_row.add_child(rbtn)
		_pool_buttons[pid] = rbtn

	_pool_title_label = Label.new()
	_pool_title_label.text = "卡牌池"
	_pool_title_label.custom_minimum_size = Vector2(88, 0)
	_pool_title_label.clip_text = true
	_pool_title_label.add_theme_font_size_override("font_size", 12)
	_pool_title_label.add_theme_color_override("font_color", Color("#fef3c7"))
	filter_row_1.add_child(_pool_title_label)

	_upgrade_toggle_btn = _make_styled_button("[+] 升级版", Vector2(90, 30), Color("#143624"), Color("#4ade80"))
	_upgrade_toggle_btn.add_theme_font_size_override("font_size", 12)
	_upgrade_toggle_btn.pressed.connect(func() -> void:
		_preview_upgraded = not _preview_upgraded
		_rebuild_card_pool()
		_refresh_all()
	)
	filter_row_1.add_child(_upgrade_toggle_btn)

	# 筛选行 2：卡牌类型（全部/攻击/技能/能力）+ 机制标签横向滚条（支持手指左右拖拽）
	var filter_row_2 := HBoxContainer.new()
	filter_row_2.add_theme_constant_override("separation", 5)
	left_vbox.add_child(filter_row_2)

	for pair in [["all", "全部"], ["attack", "攻击"], ["skill", "技能"], ["power", "能力"]]:
		var tid: String = pair[0]
		var btn := _make_styled_button(pair[1], Vector2(48, 26), Color("#182538"), Color("#4b6484"))
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(func() -> void:
			_filter_type = tid
			_rebuild_card_pool()
			_refresh_all()
		)
		filter_row_2.add_child(btn)
		_type_buttons[tid] = btn

	var tag_scroll := TouchScrollContainer.new()
	tag_scroll.enable_vertical_drag = false
	tag_scroll.enable_horizontal_drag = true
	tag_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tag_scroll.custom_minimum_size = Vector2(0, 28)
	tag_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	filter_row_2.add_child(tag_scroll)

	var tag_row := HBoxContainer.new()
	tag_row.add_theme_constant_override("separation", 5)
	tag_scroll.add_child(tag_row)

	var all_tag_btn := _make_styled_button("全部机制", Vector2(74, 24), Color("#182538"), Color("#4b6484"))
	all_tag_btn.add_theme_font_size_override("font_size", 12)
	all_tag_btn.pressed.connect(func() -> void:
		_filter_tag = "all"
		_rebuild_card_pool()
		_refresh_all()
	)
	tag_row.add_child(all_tag_btn)
	_tag_buttons["all"] = all_tag_btn

	for tag_id in _card_db.get_all_tag_ids():
		if tag_id in ["swordbox", "sword_mark", "shatter"]:
			continue
		var tbtn := _make_styled_button(_card_db.get_tag_name(tag_id), Vector2(68, 24), Color("#182538"), Color("#4b6484"))
		tbtn.add_theme_font_size_override("font_size", 12)
		var captured_id: String = tag_id
		tbtn.pressed.connect(func() -> void:
			_filter_tag = captured_id
			_rebuild_card_pool()
			_refresh_all()
		)
		tag_row.add_child(tbtn)
		_tag_buttons[tag_id] = tbtn

	_pool_scroll = TouchScrollContainer.new()
	_pool_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pool_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pool_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_pool_scroll.resized.connect(func() -> void: _relayout_pool_grid(false))
	left_vbox.add_child(_pool_scroll)

	_pool_grid = GridContainer.new()
	_pool_grid.columns = 5
	_pool_grid.add_theme_constant_override("h_separation", POOL_GRID_H_SEP)
	_pool_grid.add_theme_constant_override("v_separation", POOL_GRID_V_SEP)
	_pool_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pool_grid.mouse_filter = Control.MOUSE_FILTER_PASS
	_pool_scroll.add_child(_pool_grid)

	# === 右侧竖栏：上方菜单区 + 下方大字大按钮购物车区 ===
	var right_col := VBoxContainer.new()
	right_col.custom_minimum_size = Vector2(RIGHT_SIDEBAR_WIDTH, 0)
	right_col.size_flags_horizontal = Control.SIZE_SHRINK_END
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 6)
	body_hbox.add_child(right_col)

	# --- 右侧上方：无粗框菜单与英雄构筑状态区 ---
	var menu_panel := PanelContainer.new()
	var menu_st := StyleBoxFlat.new()
	menu_st.bg_color = Color(0.05, 0.08, 0.14, 0.76)
	menu_st.border_color = Color(0.28, 0.35, 0.46, 0.45)
	menu_st.border_width_left = 1
	menu_st.content_margin_left = 10
	menu_st.content_margin_right = 8
	menu_st.content_margin_top = 8
	menu_st.content_margin_bottom = 8
	menu_panel.add_theme_stylebox_override("panel", menu_st)
	right_col.add_child(menu_panel)

	var menu_vbox := VBoxContainer.new()
	menu_vbox.add_theme_constant_override("separation", 6)
	menu_panel.add_child(menu_vbox)

	var menu_top_row := HBoxContainer.new()
	menu_top_row.add_theme_constant_override("separation", 6)
	menu_vbox.add_child(menu_top_row)

	var home_btn := _make_styled_button("← 首页", Vector2(68, 32), Color("#1e293b"), Color("#64748b"))
	home_btn.add_theme_font_size_override("font_size", 12)
	home_btn.pressed.connect(func() -> void: back_to_home_requested.emit())
	menu_top_row.add_child(home_btn)

	_identity_title_label = Label.new()
	_identity_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_identity_title_label.clip_text = true
	_identity_title_label.add_theme_font_size_override("font_size", 15)
	_identity_title_label.add_theme_color_override("font_color", Color("#fef3c7"))
	menu_top_row.add_child(_identity_title_label)

	_fullscreen_btn = _make_styled_button("全屏", Vector2(74, 32), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.add_theme_font_size_override("font_size", 13)
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	menu_top_row.add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)
	_refresh_fullscreen_btn_text()

	var tool_row := HBoxContainer.new()
	tool_row.add_theme_constant_override("separation", 6)
	menu_vbox.add_child(tool_row)

	# 推荐卡牌下拉框：点开为各宏观聚类角色的初始卡牌（4打击+4防御+2张代表性白卡）
	_role_preset_dropdown = OptionButton.new()
	_role_preset_dropdown.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_role_preset_dropdown.custom_minimum_size = Vector2(0, 34)
	_role_preset_dropdown.clip_text = true
	_role_preset_dropdown.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_role_preset_dropdown.add_theme_font_size_override("font_size", 13)
	_role_preset_dropdown.add_theme_color_override("font_color", Color("#fef3c7"))
	var dd_st := StyleBoxFlat.new()
	dd_st.bg_color = Color("#1e3450")
	dd_st.border_color = Color("#60a5fa")
	dd_st.set_border_width_all(2)
	dd_st.set_corner_radius_all(7)
	dd_st.content_margin_left = 10
	dd_st.content_margin_right = 10
	var dd_hover := dd_st.duplicate() as StyleBoxFlat
	dd_hover.bg_color = Color("#27466b")
	_role_preset_dropdown.add_theme_stylebox_override("normal", dd_st)
	_role_preset_dropdown.add_theme_stylebox_override("hover", dd_hover)
	_role_preset_dropdown.add_theme_stylebox_override("pressed", dd_hover)
	_role_preset_dropdown.add_item("推荐套牌：选角色初始牌", 0)
	_dropdown_roles = _synergy_svc.get_roles() if _synergy_svc != null else []
	for ri in range(_dropdown_roles.size()):
		var role: Dictionary = _dropdown_roles[ri]
		var rname: String = str(role.get("name", "角色"))
		var sigs: Array = role.get("signature_cards", [])
		var s_names: Array[String] = []
		for sid in sigs:
			var sd: CardDefinition = _card_db.get_card(str(sid)) if _card_db != null else null
			if sd != null:
				s_names.append(sd.name)
		var label_txt: String = "%s（%s）" % [rname, "+".join(s_names)] if not s_names.is_empty() else rname
		_role_preset_dropdown.add_item(label_txt, ri + 1)
	_role_preset_dropdown.item_selected.connect(func(sel_idx: int) -> void:
		if sel_idx > 0:
			apply_role_starter_preset(sel_idx - 1)
	)
	tool_row.add_child(_role_preset_dropdown)

	var clear_btn := _make_styled_button("清空", Vector2(66, 34), Color("#3b1d28"), Color("#f87171"))
	clear_btn.add_theme_font_size_override("font_size", 13)
	clear_btn.pressed.connect(func() -> void:
		_last_added_entry_id = ""
		_draft_service.clear_deck()
		if _role_preset_dropdown != null:
			_role_preset_dropdown.select(0)
		_refresh_all()
	)
	tool_row.add_child(clear_btn)

	# --- 右侧下方：无粗框购物车 + 难度选择 + 开战区 ---
	var cart_panel := PanelContainer.new()
	var cart_st := StyleBoxFlat.new()
	cart_st.bg_color = Color(0.05, 0.08, 0.14, 0.76)
	cart_st.border_color = Color(0.28, 0.35, 0.46, 0.45)
	cart_st.border_width_left = 1
	cart_st.content_margin_left = 10
	cart_st.content_margin_right = 8
	cart_st.content_margin_top = 8
	cart_st.content_margin_bottom = 8
	cart_panel.add_theme_stylebox_override("panel", cart_st)
	cart_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_child(cart_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 6)
	cart_panel.add_child(right_vbox)

	var cart_head := HBoxContainer.new()
	cart_head.add_theme_constant_override("separation", 6)
	right_vbox.add_child(cart_head)

	_deck_count_label = Label.new()
	_deck_count_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_deck_count_label.add_theme_font_size_override("font_size", 16)
	_deck_count_label.add_theme_color_override("font_color", Color("#fef3c7"))
	cart_head.add_child(_deck_count_label)

	_deck_breakdown_label = Label.new()
	_deck_breakdown_label.add_theme_font_size_override("font_size", 12)
	_deck_breakdown_label.add_theme_color_override("font_color", Color("#bae6fd"))
	cart_head.add_child(_deck_breakdown_label)

	_pack_count_label = Label.new()
	_pack_count_label.add_theme_font_size_override("font_size", 11)
	_pack_count_label.add_theme_color_override("font_color", Color("#86efac"))
	cart_head.add_child(_pack_count_label)

	_deck_scroll = TouchScrollContainer.new()
	_deck_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_deck_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_deck_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_vbox.add_child(_deck_scroll)

	_deck_list_box = VBoxContainer.new()
	_deck_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_deck_list_box.mouse_filter = Control.MOUSE_FILTER_PASS
	_deck_list_box.add_theme_constant_override("separation", 5)
	_deck_scroll.add_child(_deck_list_box)

	# 唯一 1~5 级难度选择（大按钮，固定第 1 关海洋混混起打至三头蜥蜴）
	_diff_info_label = Label.new()
	_diff_info_label.text = "难度：3级·标准（血100% / 攻100%）"
	_diff_info_label.clip_text = true
	_diff_info_label.add_theme_font_size_override("font_size", 13)
	_diff_info_label.add_theme_color_override("font_color", Color("#fde68a"))
	right_vbox.add_child(_diff_info_label)

	var diff_row := HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 5)
	right_vbox.add_child(diff_row)
	for lvl in range(1, 6):
		var db_btn := _make_styled_button("%d级" % lvl, Vector2(0, 32), Color("#261926"), Color("#9f5570"))
		db_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		db_btn.add_theme_font_size_override("font_size", 13)
		var captured_lvl: int = lvl
		db_btn.pressed.connect(func() -> void:
			_selected_difficulty = captured_lvl
			_refresh_all()
		)
		diff_row.add_child(db_btn)
		_diff_buttons.append(db_btn)

	_start_button = _make_styled_button("开始挑战 →", Vector2(0, 44), Color("#b91c1c"), Color("#fde047"))
	_start_button.add_theme_font_size_override("font_size", 16)
	_start_button.pressed.connect(_on_start_battle_pressed)
	right_vbox.add_child(_start_button)


func _compute_pool_metrics() -> Dictionary:
	## 纯横屏极细间距铺满算法：统一使用拉高后的 CardView.DEFAULT_SIZE，最小化牌间缝隙并放大卡面清晰度
	var avail_w: float = 920.0
	if _pool_scroll != null and _pool_scroll.size.x > 120.0:
		avail_w = _pool_scroll.size.x - 10.0
	var cols: int = clampi(int(floor((avail_w + float(POOL_GRID_H_SEP)) / (MIN_POOL_SLOT_W + float(POOL_GRID_H_SEP)))), 4, 6)
	var slot_w: float = floor((avail_w - float(cols - 1) * float(POOL_GRID_H_SEP)) / float(cols))
	# 极细间距：仅给左上角费用徽章留 8px*s，右侧留 2px*s，让牌和牌紧密舒展排列
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 10.0), 1.02, 1.44)
	var pad_left: float = ceil(8.0 * card_scale)
	var pad_top: float = ceil(9.0 * card_scale)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + pad_top + 4.0)
	return {
		"cols": cols,
		"slot_size": Vector2(slot_w, slot_h),
		"scale": card_scale,
		"card_pos": Vector2(pad_left, pad_top),
		"avail_w": avail_w,
	}


func _relayout_pool_grid(force: bool = false) -> void:
	if _pool_grid == null or _pool_scroll == null:
		return
	var cur_w: float = _pool_scroll.size.x
	if not force and cur_w > 120.0 and absf(cur_w - _last_pool_layout_w) < 4.0:
		return
	_last_pool_layout_w = cur_w

	var m: Dictionary = _compute_pool_metrics()
	var cols: int = int(m["cols"])
	var slot_size: Vector2 = m["slot_size"]
	var s: float = float(m["scale"])
	var card_pos: Vector2 = m["card_pos"]

	_current_card_scale = s
	_pool_grid.columns = cols

	for entry in _pool_entries:
		var slot: Control = entry["slot"]
		var cv: CardView = entry["cv"]
		var badge: PanelContainer = entry["badge"]
		if not is_instance_valid(slot) or not is_instance_valid(cv):
			continue
		slot.custom_minimum_size = slot_size
		slot.size = slot_size
		cv.scale = Vector2(s, s)
		cv.position = card_pos
		if is_instance_valid(badge):
			badge.position = Vector2(card_pos.x + CardView.DEFAULT_SIZE.x * s - 46.0, card_pos.y + CardView.DEFAULT_SIZE.y * s - 28.0)


func _rebuild_card_pool() -> void:
	for child in _pool_grid.get_children():
		child.queue_free()
	_pool_entries.clear()
	_card_badge_panels.clear()
	_card_badge_labels.clear()

	var m: Dictionary = _compute_pool_metrics()
	var slot_size: Vector2 = m["slot_size"]
	var s: float = float(m["scale"])
	var card_pos: Vector2 = m["card_pos"]
	_current_card_scale = s
	_pool_grid.columns = int(m["cols"])

	var all_cards: Array[CardDefinition] = _draft_service.get_available_cards()
	var shown: int = 0
	for def in all_cards:
		if _filter_pool != "all" and def.get_card_pool() != _filter_pool:
			continue
		if _filter_type != "all" and def.type != _filter_type:
			continue
		if _filter_tag != "all" and not def.has_tag(_filter_tag):
			continue
		shown += 1

		var entry_id: String = def.id + ("+" if _preview_upgraded else "")
		var cost_show: int = def.get_cost(_preview_upgraded)
		var desc_show: String = DamageCalculator.format_card_description(def, null, null, null, null, _preview_upgraded)

		var slot := Control.new()
		slot.custom_minimum_size = slot_size
		slot.size = slot_size
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_pool_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.enable_hover_zoom = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(s, s)
		cv.position = card_pos
		cv.setup(def, _card_db, desc_show, -1, cost_show, def.name + ("+" if _preview_upgraded else ""), _preview_upgraded, _preview_upgraded and cost_show < def.cost)
		var captured_cv: CardView = cv
		cv.card_clicked.connect(func(_v: CardView) -> void:
			if _draft_service.add_card(entry_id):
				_last_added_entry_id = entry_id
				_pulse_pool_card(captured_cv)
				_refresh_all()
		)
		slot.add_child(cv)

		# 已选计数角标（>= 1 张时在卡面右下角清晰亮出 ×N）
		var badge := PanelContainer.new()
		badge.position = Vector2(card_pos.x + CardView.DEFAULT_SIZE.x * s - 46.0, card_pos.y + CardView.DEFAULT_SIZE.y * s - 28.0)
		badge.custom_minimum_size = Vector2(42, 24)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.z_index = 25
		var bstyle := StyleBoxFlat.new()
		bstyle.bg_color = Color("#15803d") if _preview_upgraded else Color("#b45309")
		bstyle.border_color = Color("#86efac") if _preview_upgraded else Color("#fde047")
		bstyle.set_border_width_all(2)
		bstyle.set_corner_radius_all(11)
		bstyle.content_margin_left = 6
		bstyle.content_margin_right = 6
		badge.add_theme_stylebox_override("panel", bstyle)
		badge.visible = false
		slot.add_child(badge)

		var blbl := Label.new()
		blbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		blbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		blbl.add_theme_font_size_override("font_size", 13)
		blbl.add_theme_color_override("font_color", Color("#ffffff"))
		blbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(blbl)

		_pool_entries.append({"slot": slot, "cv": cv, "badge": badge})
		_card_badge_panels[entry_id] = badge
		_card_badge_labels[entry_id] = blbl

	_pool_title_label.text = "%s%d/%d" % ["[+] " if _preview_upgraded else "", shown, all_cards.size()]
	call_deferred("_relayout_pool_grid", true)


func _pulse_pool_card(cv: CardView) -> void:
	if not is_inside_tree() or not is_instance_valid(cv):
		return
	var base := Vector2(_current_card_scale, _current_card_scale)
	cv.scale = base * 0.94
	var tw: Tween = create_tween()
	tw.tween_property(cv, "scale", base * 1.03, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(cv, "scale", base, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _refresh_all() -> void:
	var deck_ids: Array[String] = _draft_service.get_deck_ids()
	var profile: BuildProfile = _draft_service.analyze_build()

	_identity_title_label.text = "【%s】" % profile.identity_title
	_deck_count_label.text = "已选 %d/%d" % [deck_ids.size(), DeckDraftService.MAX_DECK_SIZE]
	_pack_count_label.text = "卡包:%d" % _card_db.get_loaded_packs().size()

	var atk_n: int = 0
	var skl_n: int = 0
	var pwr_n: int = 0
	for raw_id in deck_ids:
		var cid: String = raw_id.substr(0, raw_id.length() - 1) if raw_id.ends_with("+") else raw_id
		var d: CardDefinition = _card_db.get_card(cid)
		if d == null:
			continue
		if d.type == "attack":
			atk_n += 1
		elif d.type == "skill":
			skl_n += 1
		else:
			pwr_n += 1
	_deck_breakdown_label.text = "攻%d 技%d 能%d" % [atk_n, skl_n, pwr_n]

	for pid in _pool_buttons.keys():
		var pb: Button = _pool_buttons[pid]
		var is_cur_p: bool = (str(pid) == _filter_pool)
		if is_cur_p:
			pb.modulate = Color("#4dff79") if str(pid) == "silent" else (Color("#fca5a5") if str(pid) == "ironclad" else Color("#fde047"))
		else:
			pb.modulate = Color(0.84, 0.88, 0.94, 0.92)
	for tid in _type_buttons.keys():
		var b: Button = _type_buttons[tid]
		b.modulate = Color("#fde047") if str(tid) == _filter_type else Color.WHITE
	if _upgrade_toggle_btn != null:
		_upgrade_toggle_btn.text = "[+] 升级版:开" if _preview_upgraded else "[+] 升级版"
		_upgrade_toggle_btn.modulate = Color("#4dff79") if _preview_upgraded else Color.WHITE
	for gid in _tag_buttons.keys():
		var tb: Button = _tag_buttons[gid]
		tb.modulate = Color("#7dd3fc") if str(gid) == _filter_tag else Color.WHITE

	for eid in _card_badge_panels.keys():
		var cnt: int = _draft_service.get_card_count(str(eid))
		var panel: PanelContainer = _card_badge_panels[eid]
		var lbl: Label = _card_badge_labels[eid]
		panel.visible = (cnt > 0)
		lbl.text = "×%d" % cnt

	# 刷新右侧大字体大行高购物车列表
	for child in _deck_list_box.get_children():
		child.queue_free()

	if deck_ids.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "尚未选牌\n点击左侧任意卡牌即可加入"
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.add_theme_font_size_override("font_size", 15)
		empty_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
		_deck_list_box.add_child(empty_lbl)
	else:
		for def in _draft_service.get_available_cards():
			for is_upg in [false, true]:
				var entry_id: String = def.id + ("+" if is_upg else "")
				var cnt: int = _draft_service.get_card_count(entry_id)
				if cnt <= 0:
					continue
				var row_panel: PanelContainer = _build_cart_row(def, is_upg, entry_id, cnt)
				_deck_list_box.add_child(row_panel)
				if entry_id == _last_added_entry_id and is_inside_tree():
					row_panel.modulate = Color(1.36, 1.30, 0.96, 1.0)
					var tw: Tween = create_tween()
					tw.tween_property(row_panel, "modulate", Color.WHITE, 0.26)

	for i in range(_diff_buttons.size()):
		var is_cur: bool = (i + 1 == _selected_difficulty)
		_diff_buttons[i].modulate = Color("#fde047") if is_cur else Color.WHITE
	if _diff_info_label != null and _enemy_db != null:
		var dcfg: Dictionary = _enemy_db.get_difficulty_config(_selected_difficulty)
		var dname: String = str(dcfg.get("name", "标准"))
		var hp_pct: int = int(round(float(dcfg.get("hp_mult", 1.0)) * 100.0))
		var atk_pct: int = int(round(float(dcfg.get("atk_mult", 1.0)) * 100.0))
		_diff_info_label.text = "难度：%d级·%s（血%d%% / 攻%d%%）" % [_selected_difficulty, dname, hp_pct, atk_pct]

	_last_added_entry_id = ""
	_start_button.disabled = not _draft_service.can_start_battle()
	if _draft_service.can_start_battle():
		_start_button.text = "%d级难度 开战（%d张）→" % [_selected_difficulty, deck_ids.size()]
	else:
		_start_button.text = "再选 %d 张牌开战" % (DeckDraftService.MIN_DECK_SIZE - deck_ids.size())


func _build_cart_row(def: CardDefinition, is_upg: bool, entry_id: String, cnt: int) -> PanelContainer:
	## 右侧高清晰大行高购物车单行（42px高、16px大字、32~40px 好按操作按钮）
	var accent: Color = Color("#ef4444") if def.type == "attack" else (Color("#38bdf8") if def.type == "skill" else Color("#fbbf24"))
	var row := PanelContainer.new()
	row.custom_minimum_size = Vector2(0, 42)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.20, 0.17, 0.96) if is_upg else Color(0.14, 0.19, 0.29, 0.96)
	style.border_color = Color("#4ade80") if is_upg else accent.darkened(0.15)
	style.border_width_left = 5
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.set_corner_radius_all(7)
	style.content_margin_left = 7
	style.content_margin_right = 5
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	row.add_theme_stylebox_override("panel", style)

	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_PASS
	hbox.add_theme_constant_override("separation", 5)
	row.add_child(hbox)

	# 大号清晰费用
	var cost_val: int = def.get_cost(is_upg)
	var cost_lbl := Label.new()
	cost_lbl.text = "X" if def.is_x_cost else str(cost_val)
	cost_lbl.custom_minimum_size = Vector2(22, 32)
	cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cost_lbl.add_theme_font_size_override("font_size", 16)
	cost_lbl.add_theme_color_override("font_color", Color("#4dff79") if (is_upg and cost_val < def.cost) else Color("#fde68a"))
	hbox.add_child(cost_lbl)

	# 大号清晰卡名（升级版亮翠绿 + "+"）
	var name_lbl := Label.new()
	name_lbl.text = def.name + ("+" if is_upg else "")
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_lbl.clip_text = true
	name_lbl.add_theme_font_size_override("font_size", 16)
	name_lbl.add_theme_color_override("font_color", Color("#4dff79") if is_upg else Color("#ffffff"))
	hbox.add_child(name_lbl)

	# 大号清晰数量
	var cnt_lbl := Label.new()
	cnt_lbl.text = "×%d" % cnt
	cnt_lbl.custom_minimum_size = Vector2(28, 32)
	cnt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cnt_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cnt_lbl.add_theme_font_size_override("font_size", 15)
	cnt_lbl.add_theme_color_override("font_color", Color("#fde047"))
	hbox.add_child(cnt_lbl)

	# 好按的一键升级 / 还原按钮
	var captured_eid: String = entry_id
	var upg_btn := _make_styled_button(
		"已+" if is_upg else "升",
		Vector2(40, 32),
		Color("#15803d") if is_upg else Color("#153226"),
		Color("#86efac") if is_upg else Color("#4ade80")
	)
	upg_btn.mouse_filter = Control.MOUSE_FILTER_PASS
	upg_btn.add_theme_font_size_override("font_size", 13)
	upg_btn.tooltip_text = "点击还原为普通版" if is_upg else "点击升级其中 1 张为升级版(+)"
	upg_btn.pressed.connect(func() -> void:
		if _deck_scroll != null and _deck_scroll.is_currently_dragging():
			return
		var new_eid: String = _draft_service.toggle_upgrade_card(captured_eid)
		if not new_eid.is_empty():
			_last_added_entry_id = new_eid
			_refresh_all()
	)
	hbox.add_child(upg_btn)

	# 大号好按 - / + 按钮
	var minus_btn := _make_styled_button("-", Vector2(32, 32), Color("#3b1d28"), Color("#f87171"))
	minus_btn.mouse_filter = Control.MOUSE_FILTER_PASS
	minus_btn.add_theme_font_size_override("font_size", 16)
	minus_btn.pressed.connect(func() -> void:
		if _deck_scroll != null and _deck_scroll.is_currently_dragging():
			return
		_draft_service.remove_card(captured_eid)
		_refresh_all()
	)
	hbox.add_child(minus_btn)

	var plus_btn := _make_styled_button("+", Vector2(32, 32), Color("#173a29"), Color("#4ade80"))
	plus_btn.mouse_filter = Control.MOUSE_FILTER_PASS
	plus_btn.add_theme_font_size_override("font_size", 16)
	plus_btn.pressed.connect(func() -> void:
		if _deck_scroll != null and _deck_scroll.is_currently_dragging():
			return
		if _draft_service.add_card(captured_eid):
			_last_added_entry_id = captured_eid
			_refresh_all()
	)
	hbox.add_child(plus_btn)

	return row


func _process(delta: float) -> void:
	if not visible:
		FullscreenHelper.sync_web_button_hotspot("draft", _fullscreen_btn, false)
		return
	FullscreenHelper.sync_web_button_hotspot("draft", _fullscreen_btn, true)
	_fs_poll_accum += delta
	if _fs_poll_accum >= 0.20:
		_fs_poll_accum = 0.0
		_refresh_fullscreen_btn_text()


func _on_fullscreen_pressed() -> void:
	# Web 端主走原生 DOM 透明热区，Godot 侧作为统一兜底入口（JS 侧 380ms 防抖锁严防双触发反转）
	FullscreenHelper.toggle_fullscreen()
	call_deferred("_refresh_fullscreen_btn_text")


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = "退出全屏" if FullscreenHelper.is_fullscreen() else "全屏"
	FullscreenHelper.sync_web_button_hotspot("draft", _fullscreen_btn, visible)


func _on_start_battle_pressed() -> void:
	if not _draft_service.can_start_battle():
		return
	var profile: BuildProfile = _draft_service.analyze_build()
	start_battle_requested.emit(_draft_service.get_deck_ids(), profile.identity_title, 0, _selected_difficulty)


func _make_panel(bg_color: Color, border_color: Color, pad_x: int = 10, pad_y: int = 8) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = pad_x
	style.content_margin_right = pad_x
	style.content_margin_top = pad_y
	style.content_margin_bottom = pad_y
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _make_styled_button(txt: String, min_sz: Vector2, bg: Color, rim: Color) -> Button:
	var btn := Button.new()
	btn.text = txt
	btn.custom_minimum_size = min_sz
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = rim
	st.set_border_width_all(2)
	st.set_corner_radius_all(7)
	st.content_margin_left = 4
	st.content_margin_right = 4
	btn.add_theme_stylebox_override("normal", st)
	var hov: StyleBoxFlat = st.duplicate()
	hov.bg_color = bg.lightened(0.14)
	hov.border_color = Color("#fde047")
	btn.add_theme_stylebox_override("hover", hov)
	var prs: StyleBoxFlat = st.duplicate()
	prs.bg_color = bg.darkened(0.12)
	btn.add_theme_stylebox_override("pressed", prs)
	var dis: StyleBoxFlat = st.duplicate()
	dis.bg_color = Color("#1e293b")
	dis.border_color = Color("#475569")
	btn.add_theme_stylebox_override("disabled", dis)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	return btn
