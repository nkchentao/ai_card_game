class_name CardView
extends PanelContainer

## 统一暗黑奇幻风格卡牌视图组件（复用于选牌池、手牌区与手牌消耗选择弹窗）。
signal card_clicked(card_view: CardView)

var card_def: CardDefinition = null
var card_uid: int = -1
var is_selected: bool = false
var is_playable: bool = true

var _bg_style: StyleBoxFlat = null
var _cost_label: Label = null
var _name_label: Label = null
var _type_label: Label = null
var _desc_label: Label = null
var _tags_label: Label = null
var _hint_label: Label = null
var _accent_bar: ColorRect = null


func _init() -> void:
	custom_minimum_size = Vector2(158, 214)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	_bg_style = StyleBoxFlat.new()
	_bg_style.bg_color = Color("#1b1f2a")
	_bg_style.border_color = Color("#5b6478")
	_bg_style.set_border_width_all(2)
	_bg_style.set_corner_radius_all(10)
	_bg_style.content_margin_left = 10
	_bg_style.content_margin_right = 10
	_bg_style.content_margin_top = 8
	_bg_style.content_margin_bottom = 8
	add_theme_stylebox_override("panel", _bg_style)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vbox)

	# 顶部费用与名称栏
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(header)

	var cost_panel := PanelContainer.new()
	var cost_style := StyleBoxFlat.new()
	cost_style.bg_color = Color("#d97706")
	cost_style.set_corner_radius_all(14)
	cost_style.content_margin_left = 8
	cost_style.content_margin_right = 8
	cost_style.content_margin_top = 2
	cost_style.content_margin_bottom = 2
	cost_panel.add_theme_stylebox_override("panel", cost_style)
	cost_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(cost_panel)

	_cost_label = Label.new()
	_cost_label.text = "1"
	_cost_label.add_theme_font_size_override("font_size", 16)
	_cost_label.add_theme_color_override("font_color", Color("#fff8e1"))
	_cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost_panel.add_child(_cost_label)

	_name_label = Label.new()
	_name_label.text = "卡牌"
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_label.add_theme_font_size_override("font_size", 16)
	_name_label.add_theme_color_override("font_color", Color("#f3f4f6"))
	_name_label.clip_text = true
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(_name_label)

	# 类型色条
	_accent_bar = ColorRect.new()
	_accent_bar.custom_minimum_size = Vector2(0, 4)
	_accent_bar.color = Color("#dc2626")
	_accent_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_accent_bar)

	# 类型 + 关键字行
	_type_label = Label.new()
	_type_label.text = "攻击"
	_type_label.add_theme_font_size_override("font_size", 12)
	_type_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	_type_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_type_label)

	# 效果描述区
	_desc_label = Label.new()
	_desc_label.text = ""
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_desc_label.add_theme_font_size_override("font_size", 14)
	_desc_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_desc_label)

	# 机制标签行
	_tags_label = Label.new()
	_tags_label.text = ""
	_tags_label.add_theme_font_size_override("font_size", 11)
	_tags_label.add_theme_color_override("font_color", Color("#94a3b8"))
	_tags_label.clip_text = true
	_tags_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_tags_label)

	# 选中确认提示
	_hint_label = Label.new()
	_hint_label.text = ""
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_size_override("font_size", 12)
	_hint_label.add_theme_color_override("font_color", Color("#fde047"))
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_hint_label)


func setup(def: CardDefinition, card_db: CardDatabase, description_override: String = "", p_uid: int = -1, p_cost_override: int = -1) -> void:
	card_def = def
	card_uid = p_uid
	var cost_val: int = p_cost_override if p_cost_override >= 0 else def.cost
	_cost_label.text = str(cost_val)
	_name_label.text = def.name

	var type_text: String = _type_cn(def.type)
	if def.exhaust_self:
		type_text += " · 消耗"
	_type_label.text = type_text

	if description_override.is_empty():
		_desc_label.text = DamageCalculator.format_card_description(def, null, null)
	else:
		_desc_label.text = description_override

	var tag_names: Array[String] = []
	for tid in def.mechanic_tags:
		tag_names.append("#" + card_db.get_tag_name(tid))
	_tags_label.text = " ".join(tag_names)

	_accent_bar.color = _type_color(def.type)
	_refresh_visual_state()


func set_card_state(selected: bool, playable: bool, hint_text: String = "") -> void:
	is_selected = selected
	is_playable = playable
	_hint_label.text = hint_text
	_refresh_visual_state()


func _refresh_visual_state() -> void:
	if card_def == null:
		return
	var base_color: Color = _type_color(card_def.type)
	if is_selected:
		_bg_style.bg_color = Color("#282438")
		_bg_style.border_color = Color("#facc15")
		_bg_style.set_border_width_all(3)
		modulate = Color(1.0, 1.0, 1.0, 1.0)
	elif not is_playable:
		_bg_style.bg_color = Color("#141720")
		_bg_style.border_color = Color("#374151")
		_bg_style.set_border_width_all(2)
		modulate = Color(0.68, 0.70, 0.76, 1.0)
	else:
		_bg_style.bg_color = Color("#1b1f2a")
		_bg_style.border_color = base_color.lerp(Color("#64748b"), 0.35)
		_bg_style.set_border_width_all(2)
		modulate = Color(1.0, 1.0, 1.0, 1.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			card_clicked.emit(self)
			accept_event()


func _type_cn(t: String) -> String:
	match t:
		"attack":
			return "攻击牌"
		"skill":
			return "技能牌"
		"power":
			return "能力牌"
		_:
			return t


func _type_color(t: String) -> Color:
	match t:
		"attack":
			return Color("#dc2626")
		"skill":
			return Color("#2563eb")
		"power":
			return Color("#d97706")
		_:
			return Color("#64748b")
