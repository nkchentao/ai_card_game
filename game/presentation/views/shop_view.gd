class_name ShopView
extends Control

## Phase 3.3 神秘商店视图（纯横屏设计）：
## - 展示 6 张在售卡牌（含第 1 张「今日特惠 7 折」与随机升级+卡）、【卡组移除服务（75G 起）】与【疗伤秘药（45G 回 20 HP）】；
## - 购物完后点击【离开商店（返回地图）→】回到单线地图推进下一节点。
signal shop_closed(new_gold: int, new_hp: int, new_deck_ids: Array[String], remove_used: bool)

var _card_db: CardDatabase = null

var _deck_ids: Array[String] = []
var _gold: int = 99
var _hp: int = 80
var _max_hp: int = 80
var _remove_cost: int = RunMapService.BASE_CARD_REMOVE_COST
var _remove_used: bool = false
var _heal_bought: bool = false
var _stock: Array[Dictionary] = []

var _hp_label: Label = null
var _gold_label: Label = null
var _toast_label: Label = null
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0

var _cards_hbox: HBoxContainer = null
var _remove_btn: Button = null
var _heal_btn: Button = null

# 全屏无框删牌选择层
var _remove_overlay: ColorRect = null
var _remove_grid: GridContainer = null


func setup(card_db: CardDatabase) -> void:
	_card_db = card_db
	_build_ui()


func open_shop(
		deck_ids: Array[String],
		cur_gold: int,
		cur_hp: int,
		max_hp: int,
		remove_cost: int,
		seed_value: int,
		difficulty_level: int = 3
	) -> void:
	_deck_ids = deck_ids.duplicate()
	_gold = cur_gold
	_max_hp = maxi(1, max_hp)
	_hp = clampi(cur_hp, 1, _max_hp)
	_remove_cost = remove_cost
	_remove_used = false
	_heal_bought = false
	_remove_overlay.visible = false
	var rng := SeededRNG.new(seed_value)
	_stock = RunMapService.roll_shop_cards(_card_db, rng, difficulty_level, 6)
	_toast_label.text = "欢迎光临！消费金币强化你的构筑，随时可点击右上角离开商店"
	_rebuild_shelf()


func _process(delta: float) -> void:
	var has_modal: bool = (_remove_overlay != null and _remove_overlay.visible)
	if not visible or has_modal:
		FullscreenHelper.sync_web_button_hotspot("shop", _fullscreen_btn, false)
		if not visible:
			return
	else:
		FullscreenHelper.sync_web_button_hotspot("shop", _fullscreen_btn, true)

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
	shade.color = Color(0.05, 0.07, 0.13, 0.86)
	add_child(shade)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 12)
	margin.add_child(root_vbox)

	# 1. 顶部栏
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	root_vbox.add_child(top_bar)

	var title := Label.new()
	title.text = "地精神秘商店"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("#fde047"))
	top_bar.add_child(title)

	_hp_label = _make_stat_pill("生命 80 / 80", Color(0.24, 0.08, 0.11, 0.92), Color("#f87171"), Color("#fecaca"), top_bar)
	_gold_label = _make_stat_pill("金币 99 G", Color(0.24, 0.18, 0.06, 0.92), Color("#facc15"), Color("#fef08a"), top_bar)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	var leave_btn := _make_btn("离开商店（返回地图）→", Vector2(216, 40), Color("#15803d"), Color("#fde047"))
	leave_btn.add_theme_font_size_override("font_size", 16)
	leave_btn.pressed.connect(func() -> void: shop_closed.emit(_gold, _hp, _deck_ids.duplicate(), _remove_used))
	top_bar.add_child(leave_btn)

	_fullscreen_btn = _make_btn("全屏", Vector2(84, 40), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	top_bar.add_child(_fullscreen_btn)
	visibility_changed.connect(_refresh_fullscreen_btn_text)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_size_override("font_size", 15)
	_toast_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	root_vbox.add_child(_toast_label)

	# 2. 中央 6 张在售卡牌横向可滑货架
	var shelf_scroll := TouchScrollContainer.new()
	shelf_scroll.enable_vertical_drag = false
	shelf_scroll.enable_horizontal_drag = true
	shelf_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shelf_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shelf_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(shelf_scroll)

	var shelf_center := CenterContainer.new()
	shelf_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shelf_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shelf_scroll.add_child(shelf_center)

	_cards_hbox = HBoxContainer.new()
	_cards_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards_hbox.add_theme_constant_override("separation", 14)
	shelf_center.add_child(_cards_hbox)

	# 3. 底部特色服务栏（删牌 + 治疗药剂）
	var svc_bar := HBoxContainer.new()
	svc_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	svc_bar.add_theme_constant_override("separation", 24)
	root_vbox.add_child(svc_bar)

	_remove_btn = _make_btn("移除 1 张卡牌（75 G）", Vector2(280, 50), Color("#4c1d95"), Color("#c084fc"))
	_remove_btn.add_theme_font_size_override("font_size", 16)
	_remove_btn.pressed.connect(_open_remove_overlay)
	svc_bar.add_child(_remove_btn)

	_heal_btn = _make_btn("疗伤秘药：+%d HP（%d G）" % [RunMapService.SHOP_HEAL_AMOUNT, RunMapService.SHOP_HEAL_COST], Vector2(280, 50), Color("#115e59"), Color("#5eead4"))
	_heal_btn.add_theme_font_size_override("font_size", 16)
	_heal_btn.pressed.connect(_buy_heal_potion)
	svc_bar.add_child(_heal_btn)

	# 4. 全屏无大框「移除 1 张卡牌」覆盖层
	_remove_overlay = ColorRect.new()
	_remove_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_remove_overlay.color = Color(0.03, 0.04, 0.08, 0.92)
	_remove_overlay.visible = false
	_remove_overlay.z_index = 40
	add_child(_remove_overlay)

	var rm := MarginContainer.new()
	rm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rm.add_theme_constant_override("margin_left", 24)
	rm.add_theme_constant_override("margin_right", 24)
	rm.add_theme_constant_override("margin_top", 16)
	rm.add_theme_constant_override("margin_bottom", 16)
	_remove_overlay.add_child(rm)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 10)
	rm.add_child(rv)

	var rh := HBoxContainer.new()
	rv.add_child(rh)
	var rtitle := Label.new()
	rtitle.text = "点击任意 1 张卡牌将其永久移出卡组（费用 %d G）" % _remove_cost
	rtitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rtitle.add_theme_font_size_override("font_size", 20)
	rtitle.add_theme_color_override("font_color", Color("#f0abfc"))
	rh.add_child(rtitle)

	var rcancel := _make_btn("取消返回商店", Vector2(140, 38), Color("#475569"), Color("#cbd5e1"))
	rcancel.pressed.connect(func() -> void: _remove_overlay.visible = false)
	rh.add_child(rcancel)

	var rscroll := TouchScrollContainer.new()
	rscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(rscroll)

	_remove_grid = GridContainer.new()
	_remove_grid.columns = 6
	_remove_grid.add_theme_constant_override("h_separation", 8)
	_remove_grid.add_theme_constant_override("v_separation", 10)
	_remove_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rscroll.add_child(_remove_grid)


func _rebuild_shelf() -> void:
	_hp_label.text = "生命 %d / %d" % [_hp, _max_hp]
	_gold_label.text = "金币 %d G" % _gold

	for child in _cards_hbox.get_children():
		child.queue_free()

	var c_scale: float = 1.06
	var slot_w: float = ceil(CardView.DEFAULT_SIZE.x * c_scale + 12.0)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * c_scale + 14.0)

	for i in range(_stock.size()):
		var item: Dictionary = _stock[i]
		var def: CardDefinition = item["def"]
		var is_upg: bool = bool(item["upgraded"])
		var price: int = int(item["price"])
		var on_sale: bool = bool(item["on_sale"])
		var sold: bool = bool(item["sold"])

		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 6)
		_cards_hbox.add_child(col)

		var badge_lbl := Label.new()
		badge_lbl.text = "特惠 7 折!" if on_sale else ("升级+" if is_upg else " ")
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge_lbl.add_theme_font_size_override("font_size", 13)
		badge_lbl.add_theme_color_override("font_color", Color("#fb7185") if on_sale else Color("#4dff79"))
		col.add_child(badge_lbl)

		var holder := Control.new()
		holder.custom_minimum_size = Vector2(slot_w, slot_h)
		col.add_child(holder)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.enable_hover_zoom = not sold
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(c_scale, c_scale)
		cv.position = Vector2(6.0, 7.0)
		var cost_show: int = def.get_cost(is_upg)
		var desc_show: String = DamageCalculator.format_card_description(def, null, null, null, null, is_upg)
		cv.setup(def, _card_db, desc_show, -1, cost_show, def.name + ("+" if is_upg else ""), is_upg, is_upg and cost_show < def.cost)
		if sold:
			cv.modulate = Color(0.45, 0.45, 0.50, 0.42)
		var captured_idx: int = i
		cv.card_clicked.connect(func(_v: CardView) -> void: _buy_card(captured_idx))
		holder.add_child(cv)

		var afford: bool = (_gold >= price)
		var buy_btn := _make_btn(
			"已售罄" if sold else ("%d G 购买" % price),
			Vector2(150, 38),
			Color("#334155") if sold else (Color("#b45309") if afford else Color("#3b1d28")),
			Color("#64748b") if sold else (Color("#fde047") if afford else Color("#f87171"))
		)
		buy_btn.disabled = sold or not afford
		buy_btn.pressed.connect(func() -> void: _buy_card(captured_idx))
		col.add_child(buy_btn)

	# 刷新删牌与疗伤服务状态
	var can_remove: bool = (not _remove_used) and (_gold >= _remove_cost) and (_deck_ids.size() > 5)
	_remove_btn.disabled = not can_remove
	if _remove_used:
		_remove_btn.text = "卡组移除服务（本商店已用）"
	elif _deck_ids.size() <= 5:
		_remove_btn.text = "牌组已达下限 5 张（不可再删）"
	else:
		_remove_btn.text = "移除 1 张卡牌（%d G）" % _remove_cost

	var can_heal: bool = (not _heal_bought) and (_gold >= RunMapService.SHOP_HEAL_COST) and (_hp < _max_hp)
	_heal_btn.disabled = not can_heal
	if _heal_bought:
		_heal_btn.text = "疗伤秘药（已售罄）"
	elif _hp >= _max_hp:
		_heal_btn.text = "生命已满（无需疗伤）"
	else:
		_heal_btn.text = "疗伤秘药：+%d HP（%d G）" % [RunMapService.SHOP_HEAL_AMOUNT, RunMapService.SHOP_HEAL_COST]


func _buy_card(idx: int) -> void:
	if idx < 0 or idx >= _stock.size():
		return
	var item: Dictionary = _stock[idx]
	if bool(item["sold"]):
		return
	var price: int = int(item["price"])
	if _gold < price:
		_toast_label.text = "金币不足！需要 %d G，当前仅 %d G" % [price, _gold]
		return
	_gold -= price
	item["sold"] = true
	var entry_id: String = str(item["entry_id"])
	_deck_ids.append(entry_id)
	var def: CardDefinition = item["def"]
	var dname: String = def.name + ("+" if bool(item["upgraded"]) else "")
	_toast_label.text = "购买成功！已花费 %d G 将【%s】收入卡组（当前共 %d 张）" % [price, dname, _deck_ids.size()]
	_rebuild_shelf()


func _buy_heal_potion() -> void:
	if _heal_bought or _gold < RunMapService.SHOP_HEAL_COST or _hp >= _max_hp:
		return
	_gold -= RunMapService.SHOP_HEAL_COST
	_heal_bought = true
	var before: int = _hp
	_hp = mini(_max_hp, _hp + RunMapService.SHOP_HEAL_AMOUNT)
	_toast_label.text = "饮下疗伤秘药！恢复 %d 点生命（当前 %d / %d）" % [_hp - before, _hp, _max_hp]
	_rebuild_shelf()


func _open_remove_overlay() -> void:
	if _remove_used or _gold < _remove_cost or _deck_ids.size() <= 5:
		return
	_remove_overlay.visible = true
	for child in _remove_grid.get_children():
		child.queue_free()

	var vp_w: float = get_viewport_rect().size.x
	var avail_w: float = maxf(vp_w - 64.0, 960.0)
	var h_sep: float = 8.0
	var cols: int = clampi(int(floor((avail_w + h_sep) / (196.0 + h_sep))), 5, 8)
	_remove_grid.columns = cols
	var slot_w: float = floor((avail_w - float(cols - 1) * h_sep) / float(cols))
	var card_scale: float = clampf(slot_w / (CardView.DEFAULT_SIZE.x + 12.0), 0.98, 1.28)
	var slot_h: float = ceil(CardView.DEFAULT_SIZE.y * card_scale + 16.0)
	var pad_x: float = floor((slot_w - CardView.DEFAULT_SIZE.x * card_scale) * 0.5)

	for i in range(_deck_ids.size()):
		var raw: String = _deck_ids[i]
		var is_upg: bool = raw.ends_with("+")
		var cid: String = raw.substr(0, raw.length() - 1) if is_upg else raw
		var def: CardDefinition = _card_db.get_card(cid)
		if def == null:
			continue
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(slot_w, slot_h)
		slot.size = Vector2(slot_w, slot_h)
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		_remove_grid.add_child(slot)

		var cv := CardView.new()
		cv.show_keyword_tooltip_on_select = false
		cv.enable_hover_zoom = false
		cv.set_scroll_friendly(true)
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(card_scale, card_scale)
		cv.position = Vector2(pad_x, 10.0)
		var c_show: int = def.get_cost(is_upg)
		cv.setup(def, _card_db, DamageCalculator.format_card_description(def, null, null, null, null, is_upg), -1, c_show, def.name + ("+" if is_upg else ""), is_upg, is_upg and c_show < def.cost)
		var captured_i: int = i
		cv.card_clicked.connect(func(_v: CardView) -> void: _confirm_remove_card(captured_i))
		slot.add_child(cv)


func _confirm_remove_card(deck_idx: int) -> void:
	if _remove_used or deck_idx < 0 or deck_idx >= _deck_ids.size() or _gold < _remove_cost:
		return
	var raw: String = _deck_ids[deck_idx]
	var is_upg: bool = raw.ends_with("+")
	var cid: String = raw.substr(0, raw.length() - 1) if is_upg else raw
	var def: CardDefinition = _card_db.get_card(cid)
	var dname: String = (def.name + ("+" if is_upg else "")) if def != null else raw
	_deck_ids.remove_at(deck_idx)
	_gold -= _remove_cost
	_remove_used = true
	_remove_overlay.visible = false
	_toast_label.text = "卡组提纯完成！已花费 %d G 永久移除【%s】（剩余 %d 张）" % [_remove_cost, dname, _deck_ids.size()]
	_rebuild_shelf()


func _on_fullscreen_pressed() -> void:
	if OS.has_feature("web"):
		call_deferred("_refresh_fullscreen_btn_text")
		return
	FullscreenHelper.toggle_fullscreen()
	call_deferred("_refresh_fullscreen_btn_text")


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = "退出全屏" if FullscreenHelper.is_fullscreen() else "全屏"
	var has_modal: bool = (_remove_overlay != null and _remove_overlay.visible)
	FullscreenHelper.sync_web_button_hotspot("shop", _fullscreen_btn, visible and not has_modal)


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
