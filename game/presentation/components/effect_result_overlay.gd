class_name EffectResultOverlay
extends ColorRect

## 全场景通用“宝物 / 先古赐福 / 神秘事件”实体卡牌与战利品结果展示屏：
## - 覆盖：磨刀石(随机升2攻击)、战纹(随机升2技能)、先古宝物(随机升级/变化/加牌/删牌/多宝物)、
##   商店购宝、精英/Boss战利品拾宝、宝箱开宝、神秘事件结算；
## - 所有卡牌变动使用实体 CardView 对照展示（原卡 ➜ 升级+/新卡，或获得新牌/已移除/代价牌）；
## - 支持多张变动自动横向滚动，手机端绝不溢出裁切。

var _card_db: CardDatabase = null
var _title_lbl: Label = null
var _summary_lbl: Label = null
var _body_box: HBoxContainer = null
var _scroll: ScrollContainer = null
var _continue_btn: Button = null
var _on_continue_cb: Callable = Callable()


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color(0.04, 0.06, 0.11, 0.84)
	visible = false
	z_index = 260
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func setup(card_db: CardDatabase) -> void:
	_card_db = card_db


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 94)
	add_child(margin)

	var frame := PanelContainer.new()
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var fst := StyleBoxFlat.new()
	fst.bg_color = Color(0.09, 0.13, 0.21, 0.96)
	fst.border_color = Color("#eab308")
	fst.set_border_width_all(2)
	fst.set_corner_radius_all(16)
	fst.content_margin_left = 22
	fst.content_margin_right = 22
	fst.content_margin_top = 18
	fst.content_margin_bottom = 18
	frame.add_theme_stylebox_override("panel", fst)
	margin.add_child(frame)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	frame.add_child(vb)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 26)
	_title_lbl.add_theme_color_override("font_color", Color("#fef08a"))
	vb.add_child(_title_lbl)

	_summary_lbl = Label.new()
	_summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary_lbl.add_theme_font_size_override("font_size", 16)
	_summary_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
	vb.add_child(_summary_lbl)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(_scroll)

	var center_wrap := CenterContainer.new()
	center_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.add_child(center_wrap)

	_body_box = HBoxContainer.new()
	_body_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_body_box.add_theme_constant_override("separation", 22)
	center_wrap.add_child(_body_box)

	_continue_btn = Button.new()
	_continue_btn.text = "继续 →"
	_continue_btn.custom_minimum_size = Vector2(184, 52)
	_continue_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_continue_btn.add_theme_font_size_override("font_size", 19)
	_continue_btn.add_theme_color_override("font_color", Color("#f8fafc"))
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#15803d")
	st.border_color = Color("#86efac")
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	_continue_btn.add_theme_stylebox_override("normal", st)
	var st_h: StyleBoxFlat = st.duplicate()
	st_h.bg_color = Color("#16a34a")
	_continue_btn.add_theme_stylebox_override("hover", st_h)
	_continue_btn.anchor_left = 1.0
	_continue_btn.anchor_right = 1.0
	_continue_btn.anchor_top = 1.0
	_continue_btn.anchor_bottom = 1.0
	_continue_btn.offset_left = -212.0
	_continue_btn.offset_right = -28.0
	_continue_btn.offset_top = -78.0
	_continue_btn.offset_bottom = -26.0
	_continue_btn.pressed.connect(close_overlay)
	add_child(_continue_btn)


func open_result(title_text: String, detail: Dictionary, on_continue: Callable = Callable()) -> void:
	_title_lbl.text = title_text
	_summary_lbl.text = str(detail.get("summary", ""))
	_on_continue_cb = on_continue
	for c in _body_box.get_children():
		c.queue_free()

	var changes: Array = detail.get("card_changes", [])
	var card_scale: float = 0.96 if changes.size() <= 1 else (0.82 if changes.size() <= 3 else 0.72)

	for ch_v in changes:
		if not (ch_v is Dictionary):
			continue
		var ch: Dictionary = ch_v
		var kind: String = str(ch.get("kind", ""))
		var before_id: String = str(ch.get("before_id", ""))
		var after_id: String = str(ch.get("after_id", ""))
		var pair_box := HBoxContainer.new()
		pair_box.alignment = BoxContainer.ALIGNMENT_CENTER
		pair_box.add_theme_constant_override("separation", 12)
		_body_box.add_child(pair_box)

		if kind == "removed":
			pair_box.add_child(_make_card_block("已移除", before_id, Color("#f87171"), card_scale))
		elif kind == "duplicated":
			pair_box.add_child(_make_card_block("镜像复制获得", after_id, Color("#818cf8"), card_scale))
		elif kind == "added":
			pair_box.add_child(_make_card_block("获得新牌", after_id, Color("#4ade80"), card_scale))
		elif kind == "cursed":
			pair_box.add_child(_make_card_block("塞入代价牌", after_id, Color("#e879f9"), card_scale))
		elif kind in ["transformed", "upgraded"]:
			var lbl_l: String = "原卡牌"
			var lbl_r: String = "嬗变新卡" if kind == "transformed" else "强化升级+"
			pair_box.add_child(_make_card_block(lbl_l, before_id, Color("#94a3b8"), card_scale))
			var arr := Label.new()
			arr.text = "➜"
			arr.add_theme_font_size_override("font_size", 30 if card_scale >= 0.80 else 24)
			arr.add_theme_color_override("font_color", Color("#fde047"))
			pair_box.add_child(arr)
			pair_box.add_child(_make_card_block(lbl_r, after_id, Color("#4ade80"), card_scale))

	var all_relics: Array = []
	var single_rel: Variant = detail.get("gained_relic", {})
	if single_rel is Dictionary and not (single_rel as Dictionary).is_empty():
		all_relics.append(single_rel)
	var extra_rels: Variant = detail.get("gained_relics", [])
	if extra_rels is Array:
		for er in (extra_rels as Array):
			if er is Dictionary and not (er as Dictionary).is_empty():
				all_relics.append(er)
	for rv in all_relics:
		var rel: Dictionary = rv
		_body_box.add_child(_make_relic_card(rel))

	var pots_v: Variant = detail.get("gained_potions", [])
	if pots_v is Array:
		for pv in (pots_v as Array):
			if pv is Dictionary and not (pv as Dictionary).is_empty():
				_body_box.add_child(_make_potion_card(pv as Dictionary))

	if get_parent() != null:
		get_parent().move_child(self, get_parent().get_child_count() - 1)
	visible = true


func close_overlay() -> void:
	visible = false
	var cb: Callable = _on_continue_cb
	_on_continue_cb = Callable()
	if cb.is_valid():
		cb.call()


func _make_card_block(tag_txt: String, raw_id: String, tag_col: Color, sc: float) -> VBoxContainer:
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6)

	var tag := Label.new()
	tag.text = tag_txt
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 15)
	tag.add_theme_color_override("font_color", tag_col)
	vb.add_child(tag)

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(ceil(CardView.DEFAULT_SIZE.x * sc + 8.0), ceil(CardView.DEFAULT_SIZE.y * sc + 8.0))
	vb.add_child(holder)

	var is_upg: bool = raw_id.ends_with("+")
	var clean_id: String = raw_id.trim_suffix("+")
	var def: CardDefinition = _card_db.get_card(clean_id) if _card_db != null else null
	if def != null:
		var cv := CardView.new()
		cv.enable_hover_zoom = false
		cv.custom_minimum_size = CardView.DEFAULT_SIZE
		cv.size = CardView.DEFAULT_SIZE
		cv.pivot_offset = Vector2.ZERO
		cv.scale = Vector2(sc, sc)
		cv.position = Vector2(4.0, 4.0)
		cv.setup_static(def, is_upg)
		holder.add_child(cv)
	return vb


func _make_relic_card(rel: Dictionary) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(246, 200)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.11, 0.08, 0.17, 0.96)
	st.border_color = Color("#e879f9")
	st.set_border_width_all(2)
	st.set_corner_radius_all(12)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 14
	st.content_margin_bottom = 14
	p.add_theme_stylebox_override("panel", st)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8)
	p.add_child(vb)

	var badge_center := CenterContainer.new()
	vb.add_child(badge_center)
	var badge := RelicBadgeWidget.new(rel)
	badge.custom_minimum_size = Vector2(54.0, 54.0)
	badge.size = Vector2(54.0, 54.0)
	badge_center.add_child(badge)

	var tl := Label.new()
	tl.text = "获得宝物 · %s" % str(rel.get("name", "遗物"))
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.add_theme_font_size_override("font_size", 15)
	tl.add_theme_color_override("font_color", Color("#f5d0fe"))
	vb.add_child(tl)

	var dl := Label.new()
	dl.text = str(rel.get("description", ""))
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.add_theme_font_size_override("font_size", 12)
	dl.add_theme_color_override("font_color", Color("#cbd5e1"))
	vb.add_child(dl)
	return p


func _make_potion_card(pot: Dictionary) -> PanelContainer:
	var pcol := Color(str(pot.get("color", "#38bdf8")))
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(226, 170)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.12, 0.19, 0.96)
	st.border_color = pcol
	st.set_border_width_all(2)
	st.set_corner_radius_all(12)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 14
	st.content_margin_bottom = 14
	p.add_theme_stylebox_override("panel", st)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8)
	p.add_child(vb)

	var tl := Label.new()
	tl.text = "获得药水 · %s" % str(pot.get("name", "药水"))
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl.add_theme_font_size_override("font_size", 15)
	tl.add_theme_color_override("font_color", pcol.lightened(0.28))
	vb.add_child(tl)

	var dl := Label.new()
	dl.text = str(pot.get("description", ""))
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.add_theme_font_size_override("font_size", 12)
	dl.add_theme_color_override("font_color", Color("#cbd5e1"))
	vb.add_child(dl)
	return p
