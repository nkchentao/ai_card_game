class_name RestSiteView
extends Control

## Phase 3.3 营火休息处视图（纯横屏设计）：
## - 复刻《杀戮尖塔》篝火二选一体验：【营火休息（恢复 30% 最大生命）】或【铁砧锻造（选择 1 张未升级卡牌预览对比并永久升级为 +）】；
## - 完成后点击【前进（返回地图）→】回到单线地图推进下一节点。
signal rest_completed(new_hp: int, new_deck_ids: Array[String])

var _card_db: CardDatabase = null

var _deck_ids: Array[String] = []
var _hp: int = 80
var _max_hp: int = 80
var _gold: int = 99
var _title_str: String = "营火休息处"
var _action_done: bool = false
var _selected_upgrade_deck_idx: int = -1

var _title_label: Label = null
var _hp_label: Label = null
var _gold_label: Label = null
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0

var _main_choice_box: HBoxContainer = null
var _rest_desc_label: Label = null
var _rest_btn: Button = null
var _smith_desc_label: Label = null
var _smith_btn: Button = null
var _done_box: VBoxContainer = null
var _done_msg_label: Label = null
var _proceed_btn: Button = null

# 全屏无框锻造选牌层 + 原版/升级版对比确认层
var _smith_overlay: ColorRect = null
var _smith_grid: GridContainer = null
var _smith_compare_box: VBoxContainer = null
var _smith_compare_cards: HBoxContainer = null
var _smith_confirm_btn: Button = null


func setup(card_db: CardDatabase) -> void:
	_card_db = card_db
	_build_ui()


func open_rest_site(title_str: String, deck_ids: Array[String], cur_hp: int, max_hp: int, gold: int) -> void:
	_title_str = title_str
	_deck_ids = deck_ids.duplicate()
	_max_hp = maxi(1, max_hp)
	_hp = clampi(cur_hp, 1, _max_hp)
	_gold = gold
	_action_done = false
	_selected_upgrade_deck_idx = -1
	_smith_overlay.visible = false
	_refresh_view()


func _process(delta: float) -> void:
	var has_modal: bool = (_smith_overlay != null and _smith_overlay.visible)
	if not visible or has_modal:
		FullscreenHelper.sync_web_button_hotspot("rest", _fullscreen_btn, false)
		if not visible:
			return
	else:
		FullscreenHelper.sync_web_button_hotspot("rest", _fullscreen_btn, true)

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

	var warm_shade := ColorRect.new()
	warm_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	warm_shade.color = Color(0.11, 0.06, 0.05, 0.84)
	add_child(warm_shade)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 18)
	add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 16)
	margin.add_child(root_vbox)

	# 1. 顶部栏
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	root_vbox.add_child(top_bar)

	_title_label = Label.new()
	_title_label.text = "营火休息处"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.add_theme_font_size_override("font_size", 24)
	_title_label.add_theme_color_override("font_color", Color("#fed7aa"))
	top_bar.add_child(_title_label)

	_hp_label = _make_stat_pill("生命 80 / 80", Color(0.24, 0.08, 0.11, 0.92), Color("#f87171"), Color("#fecaca"), top_bar)
	_gold_label = _make_stat_pill("金币 99 G", Color(0.24, 0.18, 0.06, 0.92), Color("#facc15"), Color("#fef08a"), top_bar)

	_fullscreen_btn = _make_btn("全屏", Vector2(88, 36), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	top_bar.add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)

	# 2. 中央篝火微光 + 左右二选一卡片
	var center_stage := VBoxContainer.new()
	center_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_stage.alignment = BoxContainer.ALIGNMENT_CENTER
	center_stage.add_theme_constant_override("separation", 18)
	root_vbox.add_child(center_stage)

	var fire_holder := CenterContainer.new()
	center_stage.add_child(fire_holder)
	var fire_art := _CampfireEmblem.new()
	fire_holder.add_child(fire_art)

	_main_choice_box = HBoxContainer.new()
	_main_choice_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_main_choice_box.add_theme_constant_override("separation", 36)
	center_stage.add_child(_main_choice_box)

	# 左侧：休息回血卡片
	var rest_card := _make_option_card(Color(0.10, 0.20, 0.16, 0.95), Color("#4ade80"))
	_main_choice_box.add_child(rest_card)
	var rest_v := VBoxContainer.new()
	rest_v.alignment = BoxContainer.ALIGNMENT_CENTER
	rest_v.add_theme_constant_override("separation", 10)
	rest_card.add_child(rest_v)
	var rt := Label.new()
	rt.text = "营火休息"
	rt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rt.add_theme_font_size_override("font_size", 24)
	rt.add_theme_color_override("font_color", Color("#86efac"))
	rest_v.add_child(rt)
	_rest_desc_label = Label.new()
	_rest_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rest_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rest_desc_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rest_desc_label.add_theme_font_size_override("font_size", 15)
	_rest_desc_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	rest_v.add_child(_rest_desc_label)
	_rest_btn = _make_btn("休息恢复生命", Vector2(230, 48), Color("#15803d"), Color("#86efac"))
	_rest_btn.add_theme_font_size_override("font_size", 17)
	_rest_btn.pressed.connect(_do_rest_heal)
	rest_v.add_child(_rest_btn)

	# 右侧：锻造升级卡片
	var smith_card := _make_option_card(Color(0.22, 0.14, 0.09, 0.95), Color("#fb923c"))
	_main_choice_box.add_child(smith_card)
	var smith_v := VBoxContainer.new()
	smith_v.alignment = BoxContainer.ALIGNMENT_CENTER
	smith_v.add_theme_constant_override("separation", 10)
	smith_card.add_child(smith_v)
	var st_lbl := Label.new()
	st_lbl.text = "铁砧锻造"
	st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st_lbl.add_theme_font_size_override("font_size", 24)
	st_lbl.add_theme_color_override("font_color", Color("#fdba74"))
	smith_v.add_child(st_lbl)
	_smith_desc_label = Label.new()
	_smith_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_smith_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_smith_desc_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_smith_desc_label.add_theme_font_size_override("font_size", 15)
	_smith_desc_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	smith_v.add_child(_smith_desc_label)
	_smith_btn = _make_btn("选择 1 张牌升级 (+)", Vector2(230, 48), Color("#c2410c"), Color("#fde047"))
	_smith_btn.add_theme_font_size_override("font_size", 17)
	_smith_btn.pressed.connect(_open_smith_overlay)
	smith_v.add_child(_smith_btn)

	# 3. 完成后反馈 + 前进按钮
	_done_box = VBoxContainer.new()
	_done_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_done_box.add_theme_constant_override("separation", 16)
	_done_box.visible = false
	center_stage.add_child(_done_box)

	_done_msg_label = Label.new()
	_done_msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_done_msg_label.add_theme_font_size_override("font_size", 22)
	_done_msg_label.add_theme_color_override("font_color", Color("#4dff79"))
	_done_box.add_child(_done_msg_label)

	var proc_center := CenterContainer.new()
	_done_box.add_child(proc_center)
	_proceed_btn = _make_btn("前进（返回地图）→", Vector2(260, 52), Color("#15803d"), Color("#fde047"))
	_proceed_btn.add_theme_font_size_override("font_size", 18)
	_proceed_btn.pressed.connect(func() -> void: rest_completed.emit(_hp, _deck_ids.duplicate()))
	proc_center.add_child(_proceed_btn)

	# 4. 全屏无大框「锻造升级选牌 & 前后对比确认」覆盖层
	_smith_overlay = ColorRect.new()
	_smith_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_smith_overlay.color = Color(0.03, 0.04, 0.08, 0.92)
	_smith_overlay.visible = false
	_smith_overlay.z_index = 40
	add_child(_smith_overlay)

	var sm := MarginContainer.new()
	sm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sm.add_theme_constant_override("margin_left", 24)
	sm.add_theme_constant_override("margin_right", 24)
	sm.add_theme_constant_override("margin_top", 16)
	sm.add_theme_constant_override("margin_bottom", 16)
	_smith_overlay.add_child(sm)

	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 12)
	sm.add_child(sv)

	var sh := HBoxContainer.new()
	sv.add_child(sh)
	var stitle := Label.new()
	stitle.text = "铁砧锻造：点击任意未升级卡牌预览升级效果"
	stitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stitle.add_theme_font_size_override("font_size", 20)
	stitle.add_theme_color_override("font_color", Color("#fed7aa"))
	sh.add_child(stitle)

	var cancel_smith_btn := _make_btn("取消返回营火", Vector2(142, 38), Color("#475569"), Color("#cbd5e1"))
	cancel_smith_btn.pressed.connect(func() -> void: _smith_overlay.visible = false)
	sh.add_child(cancel_smith_btn)

	var sscroll := TouchScrollContainer.new()
	sscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sv.add_child(sscroll)

	_smith_grid = GridContainer.new()
	_smith_grid.columns = 6
	_smith_grid.add_theme_constant_override("h_separation", 8)
	_smith_grid.add_theme_constant_override("v_separation", 10)
	_smith_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sscroll.add_child(_smith_grid)

	# 选中某张卡后的并排原版 -> 升级版(+) 直观对比确认区
	_smith_compare_box = VBoxContainer.new()
	_smith_compare_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_smith_compare_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_smith_compare_box.add_theme_constant_override("separation", 16)
	_smith_compare_box.visible = false
	sv.add_child(_smith_compare_box)

	_smith_compare_cards = HBoxContainer.new()
	_smith_compare_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	_smith_compare_cards.add_theme_constant_override("separation", 28)
	_smith_compare_box.add_child(_smith_compare_cards)

	var cmp_btns := HBoxContainer.new()
	cmp_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	cmp_btns.add_theme_constant_override("separation", 20)
	_smith_compare_box.add_child(cmp_btns)

	var back_list_btn := _make_btn("重选其他卡牌", Vector2(160, 46), Color("#334155"), Color("#94a3b8"))
	back_list_btn.pressed.connect(func() -> void:
		_smith_compare_box.visible = false
		sscroll.visible = true
	)
	cmp_btns.add_child(back_list_btn)

	_smith_confirm_btn = _make_btn("确认锻造升级 (+)", Vector2(220, 46), Color("#15803d"), Color("#fde047"))
	_smith_confirm_btn.add_theme_font_size_override("font_size", 17)
	_smith_confirm_btn.pressed.connect(_confirm_smith_upgrade)
	cmp_btns.add_child(_smith_confirm_btn)

	# 存引用以便切换
	_smith_compare_box.set_meta("scroll_ref", sscroll)


func _refresh_view() -> void:
	_title_label.text = _title_str
	_hp_label.text = "生命 %d / %d" % [_hp, _max_hp]
	_gold_label.text = "金币 %d G" % _gold

	var heal_amt: int = RunMapService.calc_rest_heal_amount(_max_hp)
	var after_hp: int = mini(_max_hp, _hp + heal_amt)
	_rest_desc_label.text = "在营火旁休整，恢复 30%% 最大生命（+%d HP）。\n当前 %d → 恢复后 %d / %d" % [heal_amt, _hp, after_hp, _max_hp]

	var upgradable_cnt: int = _get_upgradable_indices().size()
	if upgradable_cnt > 0:
		_smith_desc_label.text = "挑选卡组中任意 1 张未升级卡牌进行锻造。\n当前有 %d 张卡牌可升级为 (+)" % upgradable_cnt
		_smith_btn.disabled = false
	else:
		_smith_desc_label.text = "你卡组中的所有卡牌均已升级至完全体！"
		_smith_btn.disabled = true

	_main_choice_box.visible = not _action_done
	_done_box.visible = _action_done


func _get_upgradable_indices() -> Array[int]:
	var out: Array[int] = []
	for i in range(_deck_ids.size()):
		var raw: String = _deck_ids[i]
		if raw.ends_with("+"):
			continue
		var def: CardDefinition = _card_db.get_card(raw)
		if def != null and def.has_upgrade():
			out.append(i)
	return out


func _do_rest_heal() -> void:
	if _action_done:
		return
	var heal_amt: int = RunMapService.calc_rest_heal_amount(_max_hp)
	var before: int = _hp
	_hp = mini(_max_hp, _hp + heal_amt)
	_action_done = true
	_done_msg_label.text = "营火休息完成！恢复 %d 点生命（当前 %d / %d）" % [_hp - before, _hp, _max_hp]
	_refresh_view()


func _open_smith_overlay() -> void:
	if _action_done:
		return
	_smith_overlay.visible = true
	_smith_compare_box.visible = false
	var sscroll: Control = _smith_compare_box.get_meta("scroll_ref") as Control
	if sscroll != null:
		sscroll.visible = true
	for child in _smith_grid.get_children():
		child.queue_free()

	var vp_w: float = get_viewport_rect().size.x
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_smith_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.98, 1.28)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 16.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)

	for deck_idx in _get_upgradable_indices():
		var cid: String = _deck_ids[deck_idx]
		var def: CardDefinition = _card_db.get_card(cid)
		if def == null:
			continue
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_smith_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.enable_hover_zoom = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 10.0)
		var desc_show: String = DamageCalculator.format_card_description(def, null, null, null, null, false)
		cv.setup(def, _card_db, desc_show, -1, def.cost, def.name, false, false)
		var captured_idx: int = deck_idx
		cv.card_clicked.connect(func(_v: CardView) -> void: _show_upgrade_preview(captured_idx))
		slot.add_child(cv)


func _show_upgrade_preview(deck_idx: int) -> void:
	if deck_idx < 0 or deck_idx >= _deck_ids.size():
		return
	var cid: String = _deck_ids[deck_idx]
	var def: CardDefinition = _card_db.get_card(cid)
	if def == null:
		return
	_selected_upgrade_deck_idx = deck_idx
	var sscroll: Control = _smith_compare_box.get_meta("scroll_ref") as Control
	if sscroll != null:
		sscroll.visible = false
	_smith_compare_box.visible = true

	for child in _smith_compare_cards.get_children():
		child.queue_free()

	var preview_scale: float = 1.24
	var sw: float = ceil(CardView.DEFAULT_SIZE.x * preview_scale + 16.0)
	var sh: float = ceil(CardView.DEFAULT_SIZE.y * preview_scale + 16.0)

	# 原版卡
	var h1 := Control.new()
	h1.custom_minimum_size = Vector2(sw, sh)
	var cv1 := CardView.new()
	cv1.show_keyword_tooltip_on_select = false
	cv1.custom_minimum_size = CardView.DEFAULT_SIZE
	cv1.size = CardView.DEFAULT_SIZE
	cv1.pivot_offset = Vector2.ZERO
	cv1.scale = Vector2(preview_scale, preview_scale)
	cv1.position = Vector2(8.0, 8.0)
	cv1.setup(def, _card_db, DamageCalculator.format_card_description(def, null, null, null, null, false), -1, def.cost, def.name, false, false)
	h1.add_child(cv1)
	_smith_compare_cards.add_child(h1)

	var arrow := Label.new()
	arrow.text = "  →  "
	arrow.add_theme_font_size_override("font_size", 36)
	arrow.add_theme_color_override("font_color", Color("#4dff79"))
	_smith_compare_cards.add_child(arrow)

	# 升级版(+)卡
	var h2 := Control.new()
	h2.custom_minimum_size = Vector2(sw, sh)
	var cv2 := CardView.new()
	cv2.show_keyword_tooltip_on_select = false
	cv2.custom_minimum_size = CardView.DEFAULT_SIZE
	cv2.size = CardView.DEFAULT_SIZE
	cv2.pivot_offset = Vector2.ZERO
	cv2.scale = Vector2(preview_scale, preview_scale)
	cv2.position = Vector2(8.0, 8.0)
	var u_cost: int = def.get_cost(true)
	cv2.setup(def, _card_db, DamageCalculator.format_card_description(def, null, null, null, null, true), -1, u_cost, def.name + "+", true, u_cost < def.cost)
	cv2.set_card_state(true, true, "锻造升级后", false, false, true)
	h2.add_child(cv2)
	_smith_compare_cards.add_child(h2)

	_smith_confirm_btn.text = "确认锻造：%s+" % def.name


func _confirm_smith_upgrade() -> void:
	if _selected_upgrade_deck_idx < 0 or _selected_upgrade_deck_idx >= _deck_ids.size():
		return
	var cid: String = _deck_ids[_selected_upgrade_deck_idx]
	var def: CardDefinition = _card_db.get_card(cid)
	var cname: String = def.name if def != null else cid
	_deck_ids[_selected_upgrade_deck_idx] = cid + "+"
	_smith_overlay.visible = false
	_action_done = true
	_done_msg_label.text = "铁砧锻造完成！已将【%s】永久升级为【%s+】" % [cname, cname]
	_refresh_view()


func _on_fullscreen_pressed() -> void:
	if OS.has_feature("web"):
		call_deferred("_refresh_fullscreen_btn_text")
		return
	FullscreenHelper.toggle_fullscreen()
	call_deferred("_refresh_fullscreen_btn_text")


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = "退出全屏" if FullscreenHelper.is_fullscreen() else "全屏"
	var has_modal: bool = (_smith_overlay != null and _smith_overlay.visible)
	FullscreenHelper.sync_web_button_hotspot("rest", _fullscreen_btn, visible and not has_modal)


func _make_option_card(bg: Color, border: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(340, 236)
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(3)
	st.set_corner_radius_all(16)
	st.content_margin_left = 20
	st.content_margin_right = 20
	st.content_margin_top = 18
	st.content_margin_bottom = 18
	p.add_theme_stylebox_override("panel", st)
	return p


func _make_stat_pill(txt: String, bg: Color, border: Color, font_col: Color, parent: Control) -> Label:
	var p := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 4
	st.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", st)
	parent.add_child(p)
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", font_col)
	p.add_child(lbl)
	return lbl


func _make_btn(text_str: String, min_sz: Vector2, bg_col: Color, border_col: Color) -> Button:
	var btn := Button.new()
	btn.text = text_str
	btn.custom_minimum_size = min_sz
	var st := StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = border_col
	st.set_border_width_all(2)
	st.set_corner_radius_all(9)
	btn.add_theme_stylebox_override("normal", st)
	var st_h := st.duplicate() as StyleBoxFlat
	st_h.bg_color = bg_col.lightened(0.14)
	btn.add_theme_stylebox_override("hover", st_h)
	btn.add_theme_stylebox_override("pressed", st_h)
	btn.add_theme_color_override("font_color", Color("#ffffff"))
	btn.add_theme_font_size_override("font_size", 15)
	return btn


class _CampfireEmblem extends Control:
	var _t: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(140, 108)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_t += delta * 5.0
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.62)
		var sway: float = sin(_t) * 5.0
		# 暖橙篝火光晕
		draw_circle(c + Vector2(0, -10), 48.0 + sin(_t * 1.3) * 4.0, Color(1.0, 0.45, 0.12, 0.18))
		# 交叉木柴
		draw_line(c + Vector2(-40, 24), c + Vector2(40, 8), Color("#78350f"), 10.0, true)
		draw_line(c + Vector2(-40, 8), c + Vector2(40, 24), Color("#92400e"), 10.0, true)
		# 外焰与内焰
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(sway, -48), c + Vector2(28, -4), c + Vector2(20, 18),
			c + Vector2(-20, 18), c + Vector2(-28, -4)
		]), Color("#f97316"))
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(sway * 0.6, -32), c + Vector2(16, 0), c + Vector2(10, 16),
			c + Vector2(-10, 16), c + Vector2(-16, 0)
		]), Color("#fde047"))
