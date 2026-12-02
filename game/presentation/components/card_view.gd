class_name CardView
extends Control

## 《杀戮尖塔 2》风格手绘卡牌视图组件：
## 温暖立体色框 + 突出左上角多边形红橙费用徽章 + 大幅彩色卡面插画 + 压边类型胶囊 + 下半部清晰文案区 + 选中时旁侧机制关键词气泡。
signal card_clicked(card_view: CardView)
signal card_press_started(card_view: CardView, global_pos: Vector2)

const DEFAULT_SIZE: Vector2 = Vector2(168.0, 246.0)

var card_def: CardDefinition = null
var card_uid: int = -1
var is_selected: bool = false
var is_playable: bool = true
var is_ready_to_play: bool = false
var is_dragging: bool = false
var show_keyword_tooltip_on_select: bool = true

var _frame_panel: PanelContainer = null
var _frame_style: StyleBoxFlat = null
var _banner_panel: PanelContainer = null
var _banner_style: StyleBoxFlat = null
var _name_label: Label = null
var _art_tex: TextureRect = null
var _fallback_art: _ProceduralCardArt = null
var _type_pill_panel: PanelContainer = null
var _type_pill_label: Label = null
var _desc_label: Label = null
var _tags_label: Label = null
var _hint_label: Label = null

var _cost_badge: _CostGemBadge = null
var _keyword_popup: PanelContainer = null
var _keyword_label: Label = null


func _init() -> void:
	custom_minimum_size = DEFAULT_SIZE
	size = DEFAULT_SIZE
	pivot_offset = DEFAULT_SIZE * 0.5
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = false
	resized.connect(_on_resized)
	_build_ui()


func _on_resized() -> void:
	pivot_offset = size * 0.5
	_update_overlay_positions()


func _build_ui() -> void:
	# 1. 主卡框面板
	_frame_panel = PanelContainer.new()
	_frame_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_style = StyleBoxFlat.new()
	_frame_style.bg_color = Color("#7f2c22")
	_frame_style.border_color = Color("#ea9867")
	_frame_style.set_border_width_all(3)
	_frame_style.set_corner_radius_all(13)
	_frame_style.shadow_color = Color(0.02, 0.04, 0.08, 0.55)
	_frame_style.shadow_size = 10
	_frame_style.shadow_offset = Vector2(0, 5)
	_frame_style.content_margin_left = 7
	_frame_style.content_margin_right = 7
	_frame_style.content_margin_top = 6
	_frame_style.content_margin_bottom = 6
	_frame_panel.add_theme_stylebox_override("panel", _frame_style)
	add_child(_frame_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_panel.add_child(vbox)

	# 顶部弧形标题栏
	_banner_panel = PanelContainer.new()
	_banner_panel.custom_minimum_size = Vector2(0, 26)
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_style = StyleBoxFlat.new()
	_banner_style.bg_color = Color("#b84c35")
	_banner_style.border_color = Color("#fde4c4")
	_banner_style.set_border_width_all(1)
	_banner_style.set_corner_radius_all(9)
	_banner_style.content_margin_left = 18
	_banner_style.content_margin_right = 6
	_banner_style.content_margin_top = 1
	_banner_style.content_margin_bottom = 1
	_banner_panel.add_theme_stylebox_override("panel", _banner_style)
	vbox.add_child(_banner_panel)

	_name_label = Label.new()
	_name_label.text = "卡牌"
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_label.clip_text = true
	_name_label.add_theme_font_size_override("font_size", 15)
	_name_label.add_theme_color_override("font_color", Color("#ffffff"))
	_name_label.add_theme_color_override("font_outline_color", Color(0.10, 0.05, 0.04, 0.95))
	_name_label.add_theme_constant_override("outline_size", 4)
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_child(_name_label)

	# 上半部大幅彩色卡面插画区（4:3 黄金视窗）
	var art_holder := Control.new()
	art_holder.custom_minimum_size = Vector2(0, 102)
	art_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(art_holder)

	var art_frame := PanelContainer.new()
	art_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art_frame_style := StyleBoxFlat.new()
	art_frame_style.bg_color = Color("#162030")
	art_frame_style.border_color = Color("#e2d4be")
	art_frame_style.set_border_width_all(2)
	art_frame_style.set_corner_radius_all(6)
	art_frame_style.content_margin_left = 1
	art_frame_style.content_margin_right = 1
	art_frame_style.content_margin_top = 1
	art_frame_style.content_margin_bottom = 1
	art_frame.add_theme_stylebox_override("panel", art_frame_style)
	art_holder.add_child(art_frame)

	var art_clip := Control.new()
	art_clip.clip_contents = true
	art_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_frame.add_child(art_clip)

	_fallback_art = _ProceduralCardArt.new()
	_fallback_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art_clip.add_child(_fallback_art)

	_art_tex = TextureRect.new()
	_art_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_art_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_clip.add_child(_art_tex)

	# 压在插画底边正中的类型小胶囊（攻击 / 技能 / 能力）
	_type_pill_panel = PanelContainer.new()
	_type_pill_panel.custom_minimum_size = Vector2(58, 19)
	_type_pill_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pill_style := StyleBoxFlat.new()
	pill_style.bg_color = Color("#c8d6e5")
	pill_style.border_color = Color("#4a5568")
	pill_style.set_border_width_all(2)
	pill_style.set_corner_radius_all(9)
	pill_style.content_margin_left = 8
	pill_style.content_margin_right = 8
	pill_style.content_margin_top = 0
	pill_style.content_margin_bottom = 0
	_type_pill_panel.add_theme_stylebox_override("panel", pill_style)
	art_holder.add_child(_type_pill_panel)

	_type_pill_label = Label.new()
	_type_pill_label.text = "攻击"
	_type_pill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_type_pill_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_type_pill_label.add_theme_font_size_override("font_size", 11)
	_type_pill_label.add_theme_color_override("font_color", Color("#1e293b"))
	_type_pill_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_type_pill_panel.add_child(_type_pill_label)

	# 下半部清晰文案面板（暖深炭底 + 明亮白字）
	var desc_panel := PanelContainer.new()
	desc_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var desc_style := StyleBoxFlat.new()
	desc_style.bg_color = Color(0.14, 0.12, 0.14, 0.90)
	desc_style.border_color = Color(0.55, 0.45, 0.40, 0.45)
	desc_style.set_border_width_all(1)
	desc_style.set_corner_radius_all(7)
	desc_style.content_margin_left = 6
	desc_style.content_margin_right = 6
	desc_style.content_margin_top = 8
	desc_style.content_margin_bottom = 4
	desc_panel.add_theme_stylebox_override("panel", desc_style)
	vbox.add_child(desc_panel)

	var desc_vbox := VBoxContainer.new()
	desc_vbox.add_theme_constant_override("separation", 2)
	desc_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_panel.add_child(desc_vbox)

	_desc_label = Label.new()
	_desc_label.text = ""
	_desc_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_desc_label.add_theme_font_size_override("font_size", 14)
	_desc_label.add_theme_color_override("font_color", Color("#f8fafc"))
	_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_vbox.add_child(_desc_label)

	_tags_label = Label.new()
	_tags_label.text = ""
	_tags_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tags_label.clip_text = true
	_tags_label.add_theme_font_size_override("font_size", 10)
	_tags_label.add_theme_color_override("font_color", Color("#fbbf24"))
	_tags_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_vbox.add_child(_tags_label)

	_hint_label = Label.new()
	_hint_label.text = ""
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_size_override("font_size", 10)
	_hint_label.add_theme_color_override("font_color", Color("#fde047"))
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_vbox.add_child(_hint_label)

	# 2. 突出左上角的多边形红橙能量徽章（神还原《杀戮尖塔 2》突出角标）
	_cost_badge = _CostGemBadge.new()
	_cost_badge.position = Vector2(-11, -11)
	add_child(_cost_badge)

	# 3. 选中静止检视时旁侧弹出的精巧机制关键词气泡（拖拽/打出时自动隐藏）
	_keyword_popup = PanelContainer.new()
	_keyword_popup.custom_minimum_size = Vector2(204, 0)
	_keyword_popup.size = Vector2(204, 0)
	_keyword_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keyword_popup.visible = false
	_keyword_popup.z_index = 20
	var kw_style := StyleBoxFlat.new()
	kw_style.bg_color = Color(0.10, 0.15, 0.22, 0.92)
	kw_style.border_color = Color("#7dd3fc")
	kw_style.set_border_width_all(2)
	kw_style.set_corner_radius_all(8)
	kw_style.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	kw_style.shadow_size = 6
	kw_style.content_margin_left = 10
	kw_style.content_margin_right = 10
	kw_style.content_margin_top = 7
	kw_style.content_margin_bottom = 7
	_keyword_popup.add_theme_stylebox_override("panel", kw_style)
	add_child(_keyword_popup)

	_keyword_label = Label.new()
	_keyword_label.custom_minimum_size = Vector2(184, 0)
	_keyword_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_keyword_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_keyword_label.add_theme_font_size_override("font_size", 12)
	_keyword_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	_keyword_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keyword_popup.add_child(_keyword_label)

	_update_overlay_positions()


func _update_overlay_positions() -> void:
	if _type_pill_panel != null:
		var pill_w: float = 58.0
		_type_pill_panel.position = Vector2((size.x - 14.0 - pill_w) * 0.5, 91.0)
	if _keyword_popup != null:
		# 紧贴文字重新收紧尺寸，杜绝纵向拉伸成大长框
		_keyword_popup.size = Vector2(204.0, 0.0)
		_keyword_popup.reset_size()
		# 默认弹出在卡牌右侧；若靠近视口右缘则自动换至左侧防裁切
		var place_left: bool = false
		if is_inside_tree():
			var vp_w: float = get_viewport_rect().size.x
			if global_position.x + size.x * scale.x + 216.0 > vp_w:
				place_left = true
		if place_left:
			_keyword_popup.position = Vector2(-212.0, 34.0)
		else:
			_keyword_popup.position = Vector2(size.x + 8.0, 34.0)


func setup(def: CardDefinition, card_db: CardDatabase, description_override: String = "", p_uid: int = -1, p_cost_override: int = -1) -> void:
	card_def = def
	card_uid = p_uid
	var cost_val: int = p_cost_override if p_cost_override >= 0 else def.cost
	_cost_badge.set_cost(cost_val, true)
	_name_label.text = def.name
	_type_pill_label.text = _type_short_cn(def.type)

	# 优先加载手绘卡面插画，缺失时展示高饱和风格化矢量卡面
	if not def.art_path.is_empty() and ResourceLoader.exists(def.art_path):
		_art_tex.texture = load(def.art_path)
		_art_tex.visible = true
		_fallback_art.visible = false
	else:
		_art_tex.texture = null
		_art_tex.visible = false
		_fallback_art.visible = true
		_fallback_art.set_card_id(def.id)

	if description_override.is_empty():
		_desc_label.text = DamageCalculator.format_card_description(def, null, null)
	else:
		_desc_label.text = description_override

	var tag_names: Array[String] = []
	for tid in def.mechanic_tags:
		if tid != "common":
			tag_names.append("#" + card_db.get_tag_name(tid))
	_tags_label.text = " ".join(tag_names)
	_tags_label.visible = not tag_names.is_empty()

	_keyword_label.text = _build_keyword_text(def)
	_refresh_visual_state()


func update_description(text: String) -> void:
	_desc_label.text = text


func set_card_state(selected: bool, playable: bool, hint_text: String = "", ready_to_play: bool = false, dragging: bool = false) -> void:
	is_selected = selected
	is_playable = playable
	is_ready_to_play = ready_to_play
	is_dragging = dragging
	_hint_label.text = hint_text
	_hint_label.visible = not hint_text.is_empty()
	_refresh_visual_state()


func _refresh_visual_state() -> void:
	if card_def == null:
		return
	var palette: Dictionary = _type_palette(card_def.type)
	var body_col: Color = palette["body"]
	var banner_col: Color = palette["banner"]
	var border_col: Color = palette["border"]

	_banner_style.bg_color = banner_col
	_cost_badge.set_playable(is_playable)

	if is_ready_to_play:
		_frame_style.bg_color = body_col.lightened(0.10)
		_frame_style.border_color = Color("#22d3ee") if card_def.target != "enemy" else Color("#ff4d4d")
		_frame_style.set_border_width_all(4)
		_frame_style.shadow_size = 16
		modulate = Color(1.0, 1.0, 1.0, 1.0)
	elif is_selected:
		_frame_style.bg_color = body_col.lightened(0.08)
		_frame_style.border_color = Color("#fde047")
		_frame_style.set_border_width_all(4)
		_frame_style.shadow_size = 16
		modulate = Color(1.0, 1.0, 1.0, 1.0)
	elif not is_playable:
		_frame_style.bg_color = body_col.darkened(0.35)
		_frame_style.border_color = Color("#64748b")
		_frame_style.set_border_width_all(2)
		_frame_style.shadow_size = 5
		modulate = Color(0.74, 0.76, 0.82, 1.0)
	else:
		_frame_style.bg_color = body_col
		_frame_style.border_color = border_col
		_frame_style.set_border_width_all(3)
		_frame_style.shadow_size = 10
		modulate = Color(1.0, 1.0, 1.0, 1.0)

	# 仅在静止选中阅读时显示精巧关键词气泡；拖拽或准备打出时绝不弹出
	var show_kw: bool = (
		is_selected
		and not is_dragging
		and not is_ready_to_play
		and show_keyword_tooltip_on_select
		and not _keyword_label.text.is_empty()
	)
	_keyword_popup.visible = show_kw
	if show_kw:
		_update_overlay_positions()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			card_press_started.emit(self, mb.global_position)
			card_clicked.emit(self)
			accept_event()


func _type_short_cn(t: String) -> String:
	match t:
		"attack":
			return "攻击"
		"skill":
			return "技能"
		"power":
			return "能力"
		_:
			return t


func _type_palette(t: String) -> Dictionary:
	match t:
		"attack":
			return {"body": Color("#8b3022"), "banner": Color("#bd4a32"), "border": Color("#f2a679")}
		"skill":
			return {"body": Color("#28557a"), "banner": Color("#3878a8"), "border": Color("#89d0fa")}
		"power":
			return {"body": Color("#7d4f1c"), "banner": Color("#b87a24"), "border": Color("#fde047")}
		_:
			return {"body": Color("#475569"), "banner": Color("#64748b"), "border": Color("#cbd5e1")}


func _build_keyword_text(def: CardDefinition) -> String:
	var lines: Array[String] = []
	for kw in def.keywords:
		match kw:
			"vulnerable":
				lines.append("【易伤】受到的攻击伤害提高 50%，每回合结束减少 1 层。")
			"strength":
				lines.append("【力量】每次攻击造成的伤害永久增加对应数值。")
			"exhaust":
				lines.append("【消耗】移出本场战斗的牌堆循环，进入消耗堆。")
			"power":
				lines.append("【能力】打出后在本场战斗中持续生效，不进弃牌堆。")
			"self_damage":
				lines.append("【失去生命】无视护甲直接扣血，可触发「撕裂」等自残联动。")
			"block":
				lines.append("【护甲】在下次回合开始前抵挡等量攻击伤害。")
	return "\n".join(lines)


class _CostGemBadge extends Control:
	## 突出卡牌左上角的八角红橙宝石费用徽章
	var _lbl: Label = null
	var _playable: bool = true

	func _init() -> void:
		custom_minimum_size = Vector2(40, 40)
		size = Vector2(40, 40)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 15

		_lbl = Label.new()
		_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lbl.add_theme_font_size_override("font_size", 20)
		_lbl.add_theme_color_override("font_color", Color("#ffffff"))
		_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.02, 1.0))
		_lbl.add_theme_constant_override("outline_size", 5)
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)

	func set_cost(v: int, playable: bool) -> void:
		_lbl.text = str(v)
		_playable = playable
		queue_redraw()

	func set_playable(playable: bool) -> void:
		_playable = playable
		_lbl.add_theme_color_override("font_color", Color("#ffffff") if playable else Color("#fda4af"))
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(20, 20)
		var pts := PackedVector2Array()
		for i in range(8):
			var a: float = (TAU / 8.0) * float(i) + PI * 0.125
			var r: float = 17.5 if (i % 2 == 0) else 15.5
			pts.append(c + Vector2(cos(a) * r, sin(a) * r))
		var fill: Color = Color("#dc4c2e") if _playable else Color("#4b5563")
		var rim: Color = Color("#fde047") if _playable else Color("#94a3b8")
		draw_colored_polygon(pts, fill)
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		draw_polyline(closed, rim, 2.5, true)


class _ProceduralCardArt extends Control:
	## 暂待生成高清手绘卡面的卡牌，渲染风格化高饱和矢量插画（后续放入 JPG 自动无缝切换）
	var _card_id: String = ""

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_card_id(cid: String) -> void:
		_card_id = cid
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var c := Vector2(w * 0.5, h * 0.5)
		match _card_id:
			"bloodletting":
				# 放血：深紫夜幕 + 猩红斜刃 + 耀眼金红能量闪电
				draw_rect(Rect2(0, 0, w, h), Color("#2a1026"))
				draw_circle(c, h * 0.52, Color(0.75, 0.10, 0.24, 0.55))
				draw_polyline(PackedVector2Array([Vector2(18, h - 14), c + Vector2(-8, 4), c + Vector2(8, -10), Vector2(w - 16, 12)]), Color("#facc15"), 5.0, true)
				draw_polyline(PackedVector2Array([Vector2(28, 18), c, Vector2(w - 22, h - 18)]), Color("#fb7185"), 7.0, true)
				draw_circle(c + Vector2(-24, 16), 9.0, Color("#f43f5e"))
				draw_circle(c + Vector2(26, -12), 7.0, Color("#fde047"))
			"burning_pact":
				# 燃烧契约：炽烈紫红火焰 + 漂浮金边发光卷轴
				draw_rect(Rect2(0, 0, w, h), Color("#2b1236"))
				draw_circle(c + Vector2(0, 12), h * 0.56, Color(0.88, 0.24, 0.54, 0.55))
				var scroll := Rect2(c.x - 28, c.y - 32, 56, 64)
				draw_rect(scroll, Color("#fef3c7"))
				draw_rect(scroll, Color("#f59e0b"), false, 3.0)
				draw_polyline(PackedVector2Array([c + Vector2(-34, 34), c + Vector2(-18, -26), c, c + Vector2(12, -38), c + Vector2(32, 30)]), Color("#fb923c"), 5.0, true)
				draw_polyline(PackedVector2Array([c + Vector2(-22, 34), c + Vector2(0, -18), c + Vector2(20, 34)]), Color("#fde047"), 4.0, true)
			"limit_break":
				# 突破：冲天金红超新星光柱 + 崩断铁链
				draw_rect(Rect2(0, 0, w, h), Color("#26121b"))
				draw_rect(Rect2(c.x - 24, 0, 48, h), Color(0.98, 0.56, 0.14, 0.72))
				draw_rect(Rect2(c.x - 10, 0, 20, h), Color("#fef08a"))
				draw_circle(c, 34.0, Color(1.0, 0.82, 0.25, 0.65))
				draw_arc(c + Vector2(-36, -6), 14.0, 0.0, TAU, 16, Color("#94a3b8"), 4.5, true)
				draw_arc(c + Vector2(36, 8), 14.0, 0.0, TAU, 16, Color("#94a3b8"), 4.5, true)
				draw_line(c + Vector2(-24, -6), c + Vector2(-10, -14), Color("#e2e8f0"), 4.0, true)
				draw_line(c + Vector2(24, 8), c + Vector2(10, 16), Color("#e2e8f0"), 4.0, true)
			"pommel_strike":
				# 剑柄打击：明亮靛蓝疾风 + 蓝白震击环 + 金色剑柄重击
				draw_rect(Rect2(0, 0, w, h), Color("#13294b"))
				draw_arc(c + Vector2(14, 0), 34.0, 0.0, TAU, 24, Color("#38bdf8"), 4.5, true)
				draw_arc(c + Vector2(14, 0), 20.0, 0.0, TAU, 20, Color("#e0f2fe"), 3.0, true)
				draw_line(Vector2(14, h - 18), c + Vector2(8, -2), Color("#fbbf24"), 11.0, true)
				draw_circle(c + Vector2(10, -4), 14.0, Color("#f59e0b"))
				draw_circle(c + Vector2(10, -4), 7.0, Color("#fef08a"))
			_:
				draw_rect(Rect2(0, 0, w, h), Color("#1e3a5f"))
				draw_circle(c, 28.0, Color("#38bdf8"))
