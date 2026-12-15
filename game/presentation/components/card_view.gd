class_name CardView
extends Control

## 《杀戮尖塔 2》风格手绘卡牌视图组件：
## 温暖立体色框 + 突出左上角多边形红橙费用徽章 + 大幅彩色卡面插画 + 压边类型胶囊 + 下半部清晰文案区 + 选中时旁侧机制关键词气泡。
signal card_clicked(card_view: CardView)
signal card_press_started(card_view: CardView, global_pos: Vector2)
signal card_hover_started(card_view: CardView)
signal card_hover_ended(card_view: CardView)

const DEFAULT_SIZE: Vector2 = Vector2(186.0, 298.0)
const HOVER_ZOOM_SCALE: float = 1.18

var card_def: CardDefinition = null
var card_uid: int = -1
var is_selected: bool = false
var is_playable: bool = true
var is_ready_to_play: bool = false
var is_dragging: bool = false
var is_bonus_highlighted: bool = false
var is_upgraded: bool = false
var is_cost_reduced: bool = false
var _is_hovered: bool = false
var _pre_hover_z: int = 0
var _hover_z_boosted: bool = false
var _bonus_pulse_t: float = 0.0
var show_keyword_tooltip_on_select: bool = true
var enable_hover_zoom: bool = false
var scroll_friendly_click: bool = false
var _press_global_pos: Vector2 = Vector2.ZERO
var _press_tracking: bool = false

const KEYWORD_HIGHLIGHT_COLOR: String = "#fde047"
const KEYWORD_GLOSSARY: Array[Dictionary] = [
	{"term": "断剑残片", "aliases": ["《断剑残片》"], "id": "broken_blade", "title": "断剑残片", "desc": "0 费【保留】【消耗】技能牌：获得 4 点活力；同回合每打出 2 张，重铸 1 把飞剑并抽 1 张牌。"},
	{"term": "出鞘", "aliases": [], "id": "unsheathe", "title": "出鞘", "desc": "将剑匣中的飞剑拔出悬空；每打出 1 张攻击牌，每把出鞘飞剑自动追击造成 2 点伤害（受易伤加成）。"},
	{"term": "归鞘", "aliases": [], "id": "sheathe", "title": "归鞘", "desc": "将空中出鞘的飞剑收回剑匣；回合结束时，剑匣中每把飞剑自动为你提供 2 点格挡。"},
	{"term": "碎剑", "aliases": [], "id": "shatter", "title": "碎剑", "desc": "折断 1 把飞剑（优先折断已出鞘飞剑）换取强力效果，并生成 1 张《断剑残片》。"},
	{"term": "铸剑", "aliases": [], "id": "forge_sword", "title": "铸剑", "desc": "锻造 1 把新飞剑补入剑匣（飞剑上限最高可扩充至 6 把）。"},
	{"term": "剑匣", "aliases": ["匣中"], "id": "swordbox", "title": "剑匣", "desc": "藏锋开局装有 3 把飞剑（上限 6 把）；回合结束时，留在匣中的每把飞剑自动提供 2 点格挡。"},
	{"term": "剑痕", "aliases": [], "id": "sword_mark", "title": "剑痕", "desc": "敌人叠满 5 层时立刻崩裂：无视格挡直伤 12 点，并立刻回复 1 点能量！"},
	{"term": "活力", "aliases": [], "id": "vigor", "title": "活力", "desc": "下一次打出的攻击牌额外造成对应数值的伤害，攻击后清零。"},
	{"term": "易伤", "aliases": [], "id": "vulnerable", "title": "易伤", "desc": "受到的攻击伤害提高 50%，每回合结束减少 1 层。"},
	{"term": "虚弱", "aliases": [], "id": "weak", "title": "虚弱", "desc": "造成的攻击伤害降低 25%，每回合结束减少 1 层。"},
	{"term": "力量", "aliases": [], "id": "strength", "title": "力量", "desc": "每次攻击造成的伤害永久增加对应数值。"},
	{"term": "敏捷", "aliases": [], "id": "dexterity", "title": "敏捷", "desc": "从卡牌获得的格挡永久增加对应数值。"},
	{"term": "中毒", "aliases": [], "id": "poison", "title": "中毒", "desc": "回合开始时无视格挡失去等量生命，随后层数减 1。"},
	{"term": "灾厄", "aliases": [], "id": "doom", "title": "灾厄", "desc": "敌人回合结束时，若灾厄层数不少于其当前生命，立即斩杀该敌人。"},
	{"term": "小刀", "aliases": [], "id": "shiv", "title": "小刀", "desc": "0 费造成 4 点伤害的消耗攻击衍生牌。"},
	{"term": "保留", "aliases": [], "id": "retain", "title": "保留", "desc": "回合结束时不会被自动弃置，留在手牌中。"},
	{"term": "消耗", "aliases": [], "id": "exhaust", "title": "消耗", "desc": "移出本场战斗的牌堆循环，进入消耗堆。"},
	{"term": "固有", "aliases": [], "id": "innate", "title": "固有", "desc": "每场战斗开局必定出现在你的起始手牌中。"},
	{"term": "奇巧", "aliases": [], "id": "sly", "title": "奇巧", "desc": "在你的回合内从手牌被丢弃时，自动免费打出。"},
	{"term": "荆棘", "aliases": [], "id": "thorns", "title": "荆棘", "desc": "受到敌人攻击时，对攻击者反击造成等量伤害。"},
	{"term": "失去生命", "aliases": [], "id": "self_damage", "title": "失去生命", "desc": "无视护甲直接扣血，可触发「撕裂」等自残联动。"},
	{"term": "血染", "aliases": [], "id": "blood_stained", "title": "血染", "desc": "能量不足时仍可打出：每缺少 1 点能量，消耗 1 点最大生命。"},
	{"term": "羽箭", "aliases": [], "id": "arrow", "title": "羽箭", "desc": "射出后钉在敌人身上，攻击满 3 次或拔箭即可回收至箭袋。"},
	{"term": "符文", "aliases": [], "id": "rune", "title": "符文", "desc": "铭刻在头顶符文环中，可被锻造强化或激发释放强力效果。"},
	{"term": "预言", "aliases": [], "id": "prophecy", "title": "预言", "desc": "叠满 10 层立刻降下全体神罚并赐予 1 张《启示》。"},
	{"term": "地壳", "aliases": [], "id": "crust", "title": "地壳", "desc": "回合结束时自动获得等同于地壳层数的格挡。"}
]

var _frame_panel: PanelContainer = null
var _frame_style: StyleBoxFlat = null
var _sheen_overlay: _CardSheenOverlay = null
var _hover_tween: Tween = null
var _hover_base_scale: Vector2 = Vector2.ZERO
var _banner_panel: PanelContainer = null
var _banner_style: StyleBoxFlat = null
var _name_label: Label = null
var _art_tex: TextureRect = null
var _fallback_art: _ProceduralCardArt = null
var _type_pill_panel: PanelContainer = null
var _type_pill_label: Label = null
var _desc_label: RichTextLabel = null
var _tags_label: Label = null
var _hint_label: Label = null

var _cost_badge: _CostGemBadge = null
var _star_cost_badge: _StarCostBadge = null
var _blood_stained_badge: _BloodStainedBadge = null
var _poker_suit_badge: _PokerSuitBadge = null
var _charge_bar_badge: _ChargeBarBadge = null
var _upgrade_badge: _UpgradeStarBadge = null
var _tier_badge_panel: PanelContainer = null
var _tier_badge_label: Label = null
var _ai_recommend_panel: PanelContainer = null
var _ai_recommend_label: Label = null
var _ai_recommend_tier: int = 0
var _keyword_popup: VBoxContainer = null
var _keyword_plain_text: String = ""
var _last_raw_desc: String = ""


func _init() -> void:
	custom_minimum_size = DEFAULT_SIZE
	size = DEFAULT_SIZE
	pivot_offset = DEFAULT_SIZE * 0.5
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = false
	resized.connect(_on_resized)
	mouse_entered.connect(_on_card_mouse_entered)
	mouse_exited.connect(_on_card_mouse_exited)
	_build_ui()


func _on_resized() -> void:
	pivot_offset = size * 0.5
	_update_overlay_positions()


func _build_ui() -> void:
	# 1. 主卡框面板（Steam 商业级多层边框描边 + 立体投影）
	_frame_panel = PanelContainer.new()
	_frame_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame_style = StyleBoxFlat.new()
	_frame_style.bg_color = Color("#2e3342")
	_frame_style.border_color = Color("#d8c298")
	_frame_style.set_border_width_all(3)
	_frame_style.set_corner_radius_all(14)
	_frame_style.shadow_color = Color(0.04, 0.03, 0.02, 0.52)
	_frame_style.shadow_size = 12
	_frame_style.shadow_offset = Vector2(0, 6)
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

	# 顶部弧形标题栏（字号加大至 18px + 厚重纯黑描边，手机横屏一眼看清牌名）
	_banner_panel = PanelContainer.new()
	_banner_panel.custom_minimum_size = Vector2(0, 28)
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_style = StyleBoxFlat.new()
	_banner_style.bg_color = Color("#3a4252")
	_banner_style.border_color = Color("#cbd5e1")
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
	_name_label.add_theme_font_size_override("font_size", 18)
	_name_label.add_theme_color_override("font_color", Color("#ffffff"))
	_name_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_name_label.add_theme_constant_override("outline_size", 5)
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_child(_name_label)

	# 上半部彩色卡面插画区（114px，兼顾饱满卡图与下半部宽裕大字正文空间）
	var art_holder := Control.new()
	art_holder.custom_minimum_size = Vector2(0, 114)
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
	_type_pill_label.add_theme_font_size_override("font_size", 12)
	_type_pill_label.add_theme_color_override("font_color", Color("#0f172a"))
	_type_pill_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_type_pill_panel.add_child(_type_pill_label)

	# 下半部商业级暖棕羊皮/黑胡桃木内衬文案面板（柔和内描边 + 极高对比清晰大字，绝不沉闷死黑）
	var desc_panel := PanelContainer.new()
	desc_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var desc_style := StyleBoxFlat.new()
	desc_style.bg_color = Color(0.11, 0.09, 0.11, 0.94)
	desc_style.border_color = Color(0.84, 0.72, 0.52, 0.76)
	desc_style.set_border_width_all(2)
	desc_style.set_corner_radius_all(8)
	desc_style.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	desc_style.shadow_size = 3
	desc_style.shadow_offset = Vector2(0, 1)
	desc_style.content_margin_left = 5
	desc_style.content_margin_right = 5
	desc_style.content_margin_top = 8
	desc_style.content_margin_bottom = 5
	desc_panel.add_theme_stylebox_override("panel", desc_style)
	vbox.add_child(desc_panel)

	# 使用普通 Control 作为裁切隔离层，阻止长描述反撑大外层 PanelContainer，确保 172 张牌尺寸 100% 严格一致
	var desc_clip := Control.new()
	desc_clip.clip_contents = true
	desc_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_clip.custom_minimum_size = Vector2.ZERO
	desc_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_panel.add_child(desc_clip)

	var desc_vbox := VBoxContainer.new()
	desc_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	desc_vbox.add_theme_constant_override("separation", 2)
	desc_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_clip.add_child(desc_vbox)

	var desc_center_wrap := VBoxContainer.new()
	desc_center_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	desc_center_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	desc_center_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_vbox.add_child(desc_center_wrap)

	_desc_label = RichTextLabel.new()
	_desc_label.bbcode_enabled = true
	_desc_label.fit_content = true
	_desc_label.scroll_active = false
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_desc_label.add_theme_font_size_override("normal_font_size", 18)
	_desc_label.add_theme_color_override("default_color", Color("#ffffff"))
	_desc_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	_desc_label.add_theme_constant_override("outline_size", 3)
	_desc_label.add_theme_constant_override("line_separation", 1)
	_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_center_wrap.add_child(_desc_label)

	# 精简卡面空间：底部不再展示多余的黄色 #标签文字，全部空间留给卡图与效果正文
	_tags_label = Label.new()
	_tags_label.text = ""
	_tags_label.visible = false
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

	# 2.2 储君星费专属金色五芒星徽章（紧贴能量徽章下方，仅星费牌显示）
	_star_cost_badge = _StarCostBadge.new()
	_star_cost_badge.position = Vector2(-9, 30)
	_star_cost_badge.visible = false
	add_child(_star_cost_badge)

	# 2.25 邪教徒【血染】专属猩红滴血徽章（紧贴费用徽章下方，表明可靠消耗生命打出）
	_blood_stained_badge = _BloodStainedBadge.new()
	_blood_stained_badge.position = Vector2(-8, 30)
	_blood_stained_badge.visible = false
	add_child(_blood_stained_badge)

	# 2.3 蛇教赌徒【扑克四花色】牌角徽章（♠ / ♥ / ♣ / ♦）
	_poker_suit_badge = _PokerSuitBadge.new()
	_poker_suit_badge.position = Vector2(-7, 31)
	_poker_suit_badge.visible = false
	add_child(_poker_suit_badge)

	# 2.35 工程师【武器充能条】分格电芯徽章
	_charge_bar_badge = _ChargeBarBadge.new()
	_charge_bar_badge.position = Vector2(-8, 32)
	_charge_bar_badge.visible = false
	add_child(_charge_bar_badge)

	# 2.5 升级版专属右上角翡翠金星辉 "+" 徽章（一眼锁定升级牌）
	_upgrade_badge = _UpgradeStarBadge.new()
	_upgrade_badge.visible = false
	add_child(_upgrade_badge)

	# 2.55 聚类来源极简角标（奖励/商店展示【小】【中】【大】，便于实战核验胜率相关性聚类推荐）
	_tier_badge_panel = PanelContainer.new()
	_tier_badge_panel.visible = false
	_tier_badge_panel.z_index = 4
	_tier_badge_panel.custom_minimum_size = Vector2(22, 22)
	_tier_badge_panel.size = Vector2(22, 22)
	_tier_badge_panel.position = Vector2(DEFAULT_SIZE.x - 19.0, -7.0)
	_tier_badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tier_badge_label = Label.new()
	_tier_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tier_badge_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tier_badge_label.add_theme_font_size_override("font_size", 11)
	_tier_badge_label.add_theme_color_override("font_color", Color("#ffffff"))
	_tier_badge_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_tier_badge_label.add_theme_constant_override("outline_size", 2)
	_tier_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tier_badge_panel.add_child(_tier_badge_label)
	add_child(_tier_badge_panel)

	# 2.58 卡牌上方正中间：A10 级选牌 AI 推荐标识（tier=2 猩红强力推荐 / tier=1 琥珀一般推荐 / tier=0 完全隐藏无标识）
	_ai_recommend_panel = PanelContainer.new()
	_ai_recommend_panel.visible = false
	_ai_recommend_panel.z_index = 9
	_ai_recommend_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ai_recommend_label = Label.new()
	_ai_recommend_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ai_recommend_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ai_recommend_label.add_theme_font_size_override("font_size", 12)
	_ai_recommend_label.add_theme_color_override("font_color", Color("#ffffff"))
	_ai_recommend_label.add_theme_color_override("font_outline_color", Color(0.08, 0.02, 0.02, 1.0))
	_ai_recommend_label.add_theme_constant_override("outline_size", 3)
	_ai_recommend_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ai_recommend_panel.add_child(_ai_recommend_label)
	add_child(_ai_recommend_panel)

	# 2.6 升级版与稀有金牌专属克制动态扫光层（增强手绘卡面金属质感）
	_sheen_overlay = _CardSheenOverlay.new()
	_sheen_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sheen_overlay.visible = false
	add_child(_sheen_overlay)

	# 3. 悬停 / 选中检视时旁侧弹出的《杀戮尖塔 2》同款独立堆叠关键词小卡片组（拖拽/打出时自动隐藏）
	_keyword_popup = VBoxContainer.new()
	_keyword_popup.custom_minimum_size = Vector2(256, 0)
	_keyword_popup.size = Vector2(256, 0)
	_keyword_popup.add_theme_constant_override("separation", 6)
	_keyword_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keyword_popup.visible = false
	_keyword_popup.z_index = 20
	add_child(_keyword_popup)

	_update_overlay_positions()


func _update_overlay_positions() -> void:
	if _type_pill_panel != null:
		var pill_w: float = 64.0
		_type_pill_panel.position = Vector2((size.x - 14.0 - pill_w) * 0.5, 103.0)
	if _upgrade_badge != null:
		_upgrade_badge.position = Vector2(size.x - 21.0, -9.0)
	if _ai_recommend_panel != null and _ai_recommend_panel.visible:
		var badge_w: float = maxf(84.0, _ai_recommend_panel.get_combined_minimum_size().x)
		_ai_recommend_panel.size = Vector2(badge_w, 24.0)
		_ai_recommend_panel.position = Vector2((size.x - badge_w) * 0.5, -16.0)
	if _keyword_popup != null:
		_keyword_popup.size = Vector2(256.0, 0.0)
		_keyword_popup.reset_size()
		var popup_sz: Vector2 = _keyword_popup.get_combined_minimum_size()
		var place_left: bool = false
		var y_local: float = 8.0
		if is_inside_tree():
			var vp_sz: Vector2 = get_viewport_rect().size
			var eff_sx: float = maxf(0.5, absf(scale.x))
			var eff_sy: float = maxf(0.5, absf(scale.y))
			if global_position.x + size.x * eff_sx + (popup_sz.x + 14.0) * eff_sx > vp_sz.x - 8.0:
				place_left = true
			var bottom_global: float = global_position.y + (y_local + popup_sz.y) * eff_sy
			if bottom_global > vp_sz.y - 10.0:
				y_local -= (bottom_global - (vp_sz.y - 10.0)) / eff_sy
			var top_global: float = global_position.y + y_local * eff_sy
			if top_global < 56.0:
				y_local += (56.0 - top_global) / eff_sy
		if place_left:
			_keyword_popup.position = Vector2(-(popup_sz.x + 10.0), y_local)
		else:
			_keyword_popup.position = Vector2(size.x + 10.0, y_local)


func setup(
		def: CardDefinition,
		card_db: CardDatabase,
		description_override: String = "",
		p_uid: int = -1,
		p_cost_override: int = -1,
		p_name_override: String = "",
		p_upgraded: bool = false,
		p_cost_reduced: bool = false
	) -> void:
	card_def = def
	card_uid = p_uid
	is_upgraded = p_upgraded or p_name_override.ends_with("+")
	var base_cost_now: int = def.get_cost(is_upgraded)
	var cost_val: int = p_cost_override if p_cost_override >= 0 else base_cost_now
	is_cost_reduced = p_cost_reduced or (not def.is_x_cost and cost_val < def.cost)
	if def.unplayable:
		_cost_badge.set_cost_text("—", false, false)
	elif def.is_x_cost:
		_cost_badge.set_cost_text("X", true, is_upgraded)
	else:
		_cost_badge.set_cost(cost_val, true, is_cost_reduced)
	if _star_cost_badge != null:
		var sc: int = def.get_star_cost(is_upgraded)
		if def.is_x_star_cost:
			_star_cost_badge.set_star_text("X")
			_star_cost_badge.visible = true
		elif sc > 0:
			_star_cost_badge.set_star_text(str(sc))
			_star_cost_badge.visible = true
		else:
			_star_cost_badge.visible = false
	if _blood_stained_badge != null:
		var has_bs: bool = def.is_blood_stained(is_upgraded)
		_blood_stained_badge.visible = has_bs
		if has_bs:
			_blood_stained_badge.set_deficit(0)
	if _poker_suit_badge != null:
		var suit_id: String = def.get_suit(is_upgraded)
		_poker_suit_badge.visible = not suit_id.is_empty()
		if not suit_id.is_empty():
			_poker_suit_badge.set_suit(suit_id)
	if _charge_bar_badge != null:
		var ch_max: int = def.get_charge_max(is_upgraded)
		_charge_bar_badge.visible = ch_max > 0
		if ch_max > 0:
			_charge_bar_badge.set_charge(0, ch_max)
	_layout_left_sub_badges()
	if not p_name_override.is_empty():
		_name_label.text = p_name_override
	else:
		_name_label.text = def.name + ("+" if is_upgraded else "")
	_type_pill_label.text = _type_short_cn(def.type)

	# 经由 AssetRegistry 自动按 ID 匹配 res://assets/cards/<id>.png（缺图平滑回退带统一画框与文字的精致临时卡面，控制台零报错）
	var resolved_art: Texture2D = AssetRegistry.resolve_card_texture(def.id, def.art_path)
	if resolved_art != null:
		_art_tex.texture = resolved_art
		_art_tex.visible = true
		_fallback_art.visible = false
	else:
		_art_tex.texture = null
		_art_tex.visible = false
		_fallback_art.visible = true
		_fallback_art.set_card_meta(def.id, def.type, def.mechanic_tags, _name_label.text)

	var raw_desc: String = description_override
	if raw_desc.is_empty():
		raw_desc = DamageCalculator.format_card_description(def, null, null, null, null, is_upgraded)
	_last_raw_desc = raw_desc
	_set_desc_bbcode(raw_desc)

	_tags_label.text = ""
	_tags_label.visible = false

	_rebuild_keyword_cards(def, raw_desc)
	_refresh_visual_state()


func setup_static(def: CardDefinition, p_upgraded: bool = false, card_db: CardDatabase = null) -> void:
	## 静态展示卡牌快捷入口（用于商店、休息处锻造、卡组查看、奖励页等非战斗场景）
	if def == null:
		return
	var cost_show: int = def.get_cost(p_upgraded)
	var desc_show: String = DamageCalculator.format_card_description(def, null, null, null, null, p_upgraded)
	setup(def, card_db, desc_show, -1, cost_show, def.name + ("+" if p_upgraded else ""), p_upgraded, p_upgraded and cost_show < def.cost)


func set_ai_recommend_badge(tier: int, reason_hint: String = "") -> void:
	## 卡牌上方正中间 A10 选牌 AI 推荐标识：
	## - tier == 2：强力必抓推荐（猩红底 + 亮金边「★ AI强推」）
	## - tier == 1：中等必要推荐（琥珀橙底 + 浅金边「◆ AI推荐」）
	## - tier <= 0：不需要抓，完全不显示任何标识
	_ai_recommend_tier = clampi(tier, 0, 2)
	if _ai_recommend_panel == null or _ai_recommend_label == null:
		return
	if _ai_recommend_tier <= 0:
		_ai_recommend_panel.visible = false
		return
	var st := StyleBoxFlat.new()
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 1
	st.content_margin_bottom = 1
	if _ai_recommend_tier == 2:
		st.bg_color = Color("#dc2626")
		st.border_color = Color("#fde047")
		st.shadow_color = Color(0.95, 0.18, 0.16, 0.65)
		st.shadow_size = 7
		_ai_recommend_label.text = "★ AI强推"
		_ai_recommend_label.add_theme_color_override("font_color", Color("#fffbeb"))
	else:
		st.bg_color = Color("#d97706")
		st.border_color = Color("#fef08a")
		st.shadow_color = Color(0.85, 0.48, 0.05, 0.45)
		st.shadow_size = 5
		_ai_recommend_label.text = "◆ AI推荐"
		_ai_recommend_label.add_theme_color_override("font_color", Color("#fefce8"))
	_ai_recommend_panel.add_theme_stylebox_override("panel", st)
	_ai_recommend_panel.tooltip_text = reason_hint
	_ai_recommend_panel.visible = true
	_update_overlay_positions()


func get_ai_recommend_tier() -> int:
	return _ai_recommend_tier


func set_synergy_rank_badge(rank: int) -> void:
	## 在卡牌奖励与商店页面右上角直接显示该卡牌对当前卡组协同推荐后的【实际排名】（如 1 / 14 / 63 / 218）；
	## 配色随排名区间平滑分级（Top 10 金 / Top 20 蓝 / Top 50 绿 / Top 80 紫 / Top 120 玫 / >120 银灰）
	if _tier_badge_panel == null or _tier_badge_label == null:
		return
	if rank <= 0:
		_tier_badge_panel.visible = false
		return
	var txt: String = str(rank)
	var bg_col := Color("#334155")
	var rim_col := Color("#94a3b8")
	if rank <= 10:
		bg_col = Color("#b45309")
		rim_col = Color("#fde047")
	elif rank <= 20:
		bg_col = Color("#0369a1")
		rim_col = Color("#7dd3fc")
	elif rank <= 50:
		bg_col = Color("#15803d")
		rim_col = Color("#86efac")
	elif rank <= 80:
		bg_col = Color("#6d28d9")
		rim_col = Color("#d8b4fe")
	elif rank <= 120:
		bg_col = Color("#be185d")
		rim_col = Color("#f9a8d4")
	var st := StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = rim_col
	st.set_border_width_all(2)
	st.set_corner_radius_all(11)
	st.content_margin_left = 4
	st.content_margin_right = 4
	st.content_margin_top = 0
	st.content_margin_bottom = 0
	var badge_w: float = 24.0 if txt.length() <= 2 else 32.0
	_tier_badge_panel.custom_minimum_size = Vector2(badge_w, 22.0)
	_tier_badge_panel.size = Vector2(badge_w, 22.0)
	_tier_badge_panel.add_theme_stylebox_override("panel", st)
	_tier_badge_label.text = txt
	_tier_badge_panel.position = Vector2(size.x - badge_w + 3.0, -7.0)
	_tier_badge_panel.visible = true


func set_cluster_tier_badge(source_tier: String) -> void:
	## 兼容旧接口：若仅传入档位字符串则继续映射；推荐使用 set_synergy_rank_badge(rank) 直接展示实际排名
	if _tier_badge_panel == null or _tier_badge_label == null:
		return
	var txt: String = ""
	var bg_col := Color("#b45309")
	var rim_col := Color("#fde047")
	match source_tier:
		"small", "tier1", "1":
			txt = "1"
			bg_col = Color("#b45309")
			rim_col = Color("#fde047")
		"medium", "tier2", "2":
			txt = "2"
			bg_col = Color("#0369a1")
			rim_col = Color("#7dd3fc")
		"large", "tier3", "3":
			txt = "3"
			bg_col = Color("#15803d")
			rim_col = Color("#86efac")
		"xlarge", "tier4", "4":
			txt = "4"
			bg_col = Color("#6d28d9")
			rim_col = Color("#d8b4fe")
		"xxlarge", "tier5", "5":
			txt = "5"
			bg_col = Color("#be185d")
			rim_col = Color("#f9a8d4")
		_:
			_tier_badge_panel.visible = false
			return
	var st := StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = rim_col
	st.set_border_width_all(2)
	st.set_corner_radius_all(11)
	st.content_margin_left = 2
	st.content_margin_right = 2
	st.content_margin_top = 0
	st.content_margin_bottom = 0
	_tier_badge_panel.custom_minimum_size = Vector2(22.0, 22.0)
	_tier_badge_panel.size = Vector2(22.0, 22.0)
	_tier_badge_panel.add_theme_stylebox_override("panel", st)
	_tier_badge_label.text = txt
	_tier_badge_panel.position = Vector2(size.x - 19.0, -7.0)
	_tier_badge_panel.visible = true


func _set_desc_bbcode(raw_text: String) -> void:
	if _desc_label == null:
		return
	# 按纯文案长度与换行段数自适应大字号（底线从 10px 提升至 13px，短文案直达 19px，手机横屏一眼看清！）
	var plain := raw_text
	var re := RegEx.new()
	if re.compile("\\[[^\\]]*\\]") == OK:
		plain = re.sub(plain, "", true)
	var plen: int = plain.length()
	var line_breaks: int = plain.count("\n")
	var visual_len: int = plen + line_breaks * 6
	var fsize: int = 19
	if visual_len > 64 or line_breaks >= 4:
		fsize = 13
	elif visual_len > 46 or line_breaks >= 3:
		fsize = 14
	elif visual_len > 32:
		fsize = 15
	elif visual_len > 20:
		fsize = 17
	_desc_label.add_theme_font_size_override("normal_font_size", fsize)
	_desc_label.add_theme_font_size_override("bold_font_size", fsize)
	var highlighted: String = highlight_keywords_bbcode(raw_text)
	_desc_label.text = "[center]%s[/center]" % highlighted


static func highlight_keywords_bbcode(raw_text: String) -> String:
	## 仅对非 BBCode 标签的纯文本片段进行关键字金黄高亮，绝不破坏已有动态绿/红数值颜色标签
	if raw_text.is_empty():
		return raw_text
	var out: String = ""
	var i: int = 0
	var n: int = raw_text.length()
	while i < n:
		var lb: int = raw_text.find("[", i)
		if lb == -1:
			out += _highlight_plain_segment(raw_text.substr(i))
			break
		if lb > i:
			out += _highlight_plain_segment(raw_text.substr(i, lb - i))
		var rb: int = raw_text.find("]", lb)
		if rb == -1:
			out += _highlight_plain_segment(raw_text.substr(lb))
			break
		out += raw_text.substr(lb, rb - lb + 1)
		i = rb + 1
	return out


static func _highlight_plain_segment(seg: String) -> String:
	if seg.is_empty():
		return seg
	var res: String = ""
	var i: int = 0
	var n: int = seg.length()
	while i < n:
		var matched_str: String = ""
		for item in KEYWORD_GLOSSARY:
			var t: String = str(item["term"])
			if not t.is_empty() and seg.substr(i, t.length()) == t:
				if t.length() > matched_str.length():
					matched_str = t
			var aliases: Array = item.get("aliases", [])
			for al in aliases:
				var al_s: String = str(al)
				if not al_s.is_empty() and seg.substr(i, al_s.length()) == al_s:
					if al_s.length() > matched_str.length():
						matched_str = al_s
		if not matched_str.is_empty():
			res += "[color=%s]%s[/color]" % [KEYWORD_HIGHLIGHT_COLOR, matched_str]
			i += matched_str.length()
		else:
			res += seg.substr(i, 1)
			i += 1
	return res


func update_description(text: String) -> void:
	_last_raw_desc = text
	_set_desc_bbcode(text)
	if card_def != null:
		_rebuild_keyword_cards(card_def, text)


func get_keyword_tooltip_text() -> String:
	return _keyword_plain_text


func get_rendered_desc_bbcode() -> String:
	return _desc_label.text if _desc_label != null else ""


func set_card_state(selected: bool, playable: bool, hint_text: String = "", ready_to_play: bool = false, dragging: bool = false, bonus_highlighted: bool = false) -> void:
	is_selected = selected
	is_playable = playable
	is_ready_to_play = ready_to_play
	is_dragging = dragging
	is_bonus_highlighted = bonus_highlighted
	_hint_label.text = hint_text
	_hint_label.visible = not hint_text.is_empty()
	_refresh_visual_state()


func set_runtime_mechanics_meta(blood_deficit: int = 0, charge_cur: int = 0, enhance_stacks: int = 0) -> void:
	if card_def == null:
		return
	if _blood_stained_badge != null and _blood_stained_badge.visible:
		_blood_stained_badge.set_deficit(maxi(0, blood_deficit))
	if _charge_bar_badge != null and _charge_bar_badge.visible:
		_charge_bar_badge.set_charge(maxi(0, charge_cur), card_def.get_charge_max(is_upgraded))
	if enhance_stacks > 0 and _name_label != null and not _name_label.text.contains("★"):
		_name_label.text = _name_label.text + (" ★×%d" % enhance_stacks if enhance_stacks > 1 else " ★")


func _layout_left_sub_badges() -> void:
	var cur_y: float = 30.0
	for b in [_star_cost_badge, _blood_stained_badge, _poker_suit_badge, _charge_bar_badge]:
		if b != null and b.visible:
			b.position = Vector2(b.position.x, cur_y)
			cur_y += b.size.y - 2.0


func _process(delta: float) -> void:
	if _keyword_popup != null and _keyword_popup.visible:
		_update_overlay_positions()
	if is_bonus_highlighted and is_playable and not is_ready_to_play and _frame_style != null:
		_bonus_pulse_t += delta * 4.5
		var glow: float = 0.5 + 0.5 * sin(_bonus_pulse_t)
		_frame_style.border_color = Color("#facc15").lerp(Color("#fef08a"), glow * 0.55)
		_frame_style.shadow_color = Color(1.0, 0.85, 0.12, 0.52 + 0.34 * glow)


func _refresh_visual_state() -> void:
	if card_def == null:
		return
	var palette: Dictionary = _card_frame_palette(card_def.type, card_def.rarity)
	var body_col: Color = palette["body"]
	var banner_col: Color = palette["banner"]
	var border_col: Color = palette["border"]
	var banner_rim: Color = palette["banner_rim"]

	_banner_style.bg_color = banner_col
	_banner_style.border_color = banner_rim
	_banner_style.set_border_width_all(1)

	# 升级版回归《杀戮尖塔》克制经典风：仅标题采用鲜明亮翠绿字体 + 末尾 "+" 号（降费费用仍保持绿字），不加多余绿框与星章
	var title_fs: int = 16 if _name_label.text.length() >= 7 else 18
	if is_upgraded:
		_name_label.add_theme_font_size_override("font_size", title_fs)
		_name_label.add_theme_color_override("font_color", Color("#4dff79"))
		_name_label.add_theme_color_override("font_outline_color", Color(0.0, 0.05, 0.02, 1.0))
		_name_label.add_theme_constant_override("outline_size", 5)
	else:
		_name_label.add_theme_font_size_override("font_size", title_fs)
		_name_label.add_theme_color_override("font_color", Color("#ffffff"))
		_name_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
		_name_label.add_theme_constant_override("outline_size", 5)
	_desc_label.add_theme_color_override("default_color", Color("#ffffff"))

	if _upgrade_badge != null:
		_upgrade_badge.visible = false
	if _sheen_overlay != null:
		var is_gold: bool = (card_def.rarity == "rare" or card_def.rarity == "ancient")
		_sheen_overlay.configure(false, is_gold)

	_cost_badge.set_playable(is_playable)

	if is_ready_to_play:
		_frame_style.bg_color = body_col.lightened(0.10)
		_frame_style.border_color = Color("#22d3ee") if card_def.target != "enemy" else Color("#ff4d4d")
		_frame_style.set_border_width_all(4)
		_frame_style.shadow_color = Color(0.10, 0.85, 0.95, 0.45) if card_def.target != "enemy" else Color(0.95, 0.25, 0.20, 0.50)
		_frame_style.shadow_size = 16
		modulate = Color(1.0, 1.0, 1.0, 1.0)
	elif is_bonus_highlighted and is_playable:
		# 条件触发时机达成：耀眼金黄流光边框高亮提示（如邪眼本回合消耗过牌格挡翻倍、怨恨失血连击、拆卸目标易伤等）
		_frame_style.bg_color = body_col.lightened(0.08 if is_selected else 0.04)
		_frame_style.border_color = Color("#facc15")
		_frame_style.set_border_width_all(4)
		_frame_style.shadow_color = Color(1.0, 0.86, 0.14, 0.78)
		_frame_style.shadow_size = 18
		modulate = Color(1.0, 1.0, 1.0, 1.0)
	elif is_selected:
		_frame_style.bg_color = body_col.lightened(0.08)
		_frame_style.border_color = Color("#fde047")
		_frame_style.set_border_width_all(4)
		_frame_style.shadow_color = Color(0.98, 0.82, 0.20, 0.45)
		_frame_style.shadow_size = 16
		modulate = Color(1.0, 1.0, 1.0, 1.0)
	elif not is_playable:
		_frame_style.bg_color = body_col.darkened(0.35)
		_frame_style.border_color = Color("#64748b")
		_frame_style.set_border_width_all(2)
		_frame_style.shadow_color = Color(0.02, 0.04, 0.08, 0.40)
		_frame_style.shadow_size = 5
		modulate = Color(0.74, 0.76, 0.82, 1.0)
	else:
		_frame_style.bg_color = body_col
		_frame_style.border_color = border_col
		_frame_style.set_border_width_all(3)
		_frame_style.shadow_color = Color(0.02, 0.04, 0.08, 0.55)
		_frame_style.shadow_size = 10
		modulate = Color(1.0, 1.0, 1.0, 1.0)

	_sync_keyword_popup_visibility()


func _sync_keyword_popup_visibility() -> void:
	if _keyword_popup == null:
		return
	# 悬停或选中静止阅读时弹出旁侧独立关键词解释小卡片；拖拽或准备打出时自动隐藏防遮挡
	var show_kw: bool = (
		(is_selected or _is_hovered)
		and not is_dragging
		and not is_ready_to_play
		and show_keyword_tooltip_on_select
		and not _keyword_plain_text.is_empty()
	)
	_keyword_popup.visible = show_kw
	if show_kw:
		_update_overlay_positions()


func set_scroll_friendly(enabled: bool) -> void:
	scroll_friendly_click = enabled
	mouse_filter = Control.MOUSE_FILTER_PASS if enabled else Control.MOUSE_FILTER_STOP
	if enabled and _frame_style != null:
		_frame_style.shadow_size = 0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if scroll_friendly_click:
				# 滚动容器内触屏友好模式：不拦截按下与滑动，仅在松手且位移很小时判定为点击
				if mb.pressed:
					_press_global_pos = mb.global_position
					_press_tracking = true
				else:
					if _press_tracking and mb.global_position.distance_to(_press_global_pos) <= 14.0:
						card_clicked.emit(self)
					_press_tracking = false
				return
			if mb.pressed:
				card_press_started.emit(self, mb.global_position)
				card_clicked.emit(self)
				accept_event()
	elif scroll_friendly_click and _press_tracking and event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		if mm.global_position.distance_to(_press_global_pos) > 14.0:
			_press_tracking = false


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


func _card_frame_palette(t: String, rarity: String) -> Dictionary:
	## 《杀戮尖塔 2》克制统一卡框风格：
	## 不再按攻击/技能/能力把整张牌涂红涂蓝（卡牌类型已清晰写在卡图下方正中胶囊内），
	## 统一采用高级深炭石板卡身，仅通过稀有度（白卡银铁 / 蓝卡冰蓝 / 金卡鎏金 / 状态诅咒暗紫）区分标题栏与金属边框！
	if t == "status" or t == "curse":
		return {
			"body": Color("#2a2233"),
			"banner": Color("#463854"),
			"border": Color("#8b7ba1"),
			"banner_rim": Color("#c4b5d6")
		}
	match rarity:
		"rare", "ancient":
			return {
				"body": Color("#282524"),
				"banner": Color("#9a6516"),
				"border": Color("#eab308"),
				"banner_rim": Color("#fef08a")
			}
		"uncommon":
			return {
				"body": Color("#212936"),
				"banner": Color("#235d86"),
				"border": Color("#56b4e9"),
				"banner_rim": Color("#bae6fd")
			}
		_:
			return {
				"body": Color("#252a34"),
				"banner": Color("#3d4656"),
				"border": Color("#94a3b8"),
				"banner_rim": Color("#dbe3ee")
			}


func _collect_keyword_entries(def: CardDefinition, raw_desc: String) -> Array[Dictionary]:
	## 自动双重收集关键词条目：既扫描卡面正文里实际出现的中文机制关键字，也读取 def.keywords 与职业特殊徽章
	var entries: Array[Dictionary] = []
	var seen: Dictionary = {}
	var plain_desc: String = raw_desc
	var re := RegEx.new()
	if re.compile("\\[[^\\]]*\\]") == OK:
		plain_desc = re.sub(plain_desc, "", true)

	# 1. 按正文中出现的关键字自动收录（确保任何牌面写了“出鞘/归鞘/碎剑/剑痕/活力”等词就 100% 弹出对应小卡片！）
	for item in KEYWORD_GLOSSARY:
		var kid: String = str(item["id"])
		if seen.has(kid):
			continue
		var matched: bool = false
		var term: String = str(item["term"])
		if not term.is_empty() and plain_desc.contains(term):
			matched = true
		if not matched:
			for al in item.get("aliases", []):
				if plain_desc.contains(str(al)):
					matched = true
					break
		if matched:
			seen[kid] = true
			entries.append({"title": str(item["title"]), "desc": str(item["desc"])})

	# 2. 补充 def.keywords 显式声明的词条（防正文简称漏掉）
	for kw in def.keywords:
		var kw_s: String = str(kw)
		if seen.has(kw_s):
			continue
		for item in KEYWORD_GLOSSARY:
			if str(item["id"]) == kw_s:
				seen[kw_s] = true
				entries.append({"title": str(item["title"]), "desc": str(item["desc"])})
				break

	# 3. 职业特殊角标补充说明
	if def.is_blood_stained(is_upgraded) and not seen.has("blood_stained"):
		seen["blood_stained"] = true
		entries.append({"title": "血染", "desc": "能量不足时仍可打出：每缺少 1 点能量，消耗 1 点最大生命。"})
	if def.requires_arrow_to_play(is_upgraded) and not seen.has("arrow"):
		seen["arrow"] = true
		entries.append({"title": "需箭矢", "desc": "需箭袋中有可用羽箭；射出后钉在敌人身上，攻击满 3 次或拔箭即可回收。"})
	var suit_kw: String = def.get_suit(is_upgraded)
	if not suit_kw.is_empty():
		var suit_desc_map: Dictionary = {
			"spade": {"title": "花色：♠黑桃", "desc": "单回合打出 3 张黑桃触发同花（8点飞牌伤害）；集齐四花色获大满贯彩金！"},
			"heart": {"title": "花色：♥红桃", "desc": "单回合打出 3 张红桃触发同花（+7格挡）；集齐四花色获大满贯彩金！"},
			"club": {"title": "花色：♣梅花", "desc": "单回合打出 3 张梅花触发同花（抽1牌&诡器+2伤）；集齐四花色获大满贯彩金！"},
			"diamond": {"title": "花色：♦方块", "desc": "单回合打出 3 张方块触发同花（+4赌金&+1能量）；集齐四花色获大满贯彩金！"}
		}
		if suit_desc_map.has(suit_kw):
			entries.append(suit_desc_map[suit_kw])
	if def.get_charge_max(is_upgraded) > 0:
		entries.append({"title": "武器充能", "desc": "每消耗 1 份材料，牌库所有充能卡进度 +1；蓄满即可激发超载效果。"})

	# 最多保留 5 张独立小卡片，确保信息聚焦不挡屏
	if entries.size() > 5:
		entries = entries.slice(0, 5)
	return entries


func _rebuild_keyword_cards(def: CardDefinition, raw_desc: String) -> void:
	if _keyword_popup == null:
		return
	for ch in _keyword_popup.get_children():
		ch.queue_free()
	var entries: Array[Dictionary] = _collect_keyword_entries(def, raw_desc)
	var plain_lines: Array[String] = []
	for ent in entries:
		var t: String = str(ent["title"])
		var d: String = str(ent["desc"])
		plain_lines.append("【%s】%s" % [t, d])

		var tip_card := PanelContainer.new()
		tip_card.custom_minimum_size = Vector2(256, 0)
		tip_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tip_st := StyleBoxFlat.new()
		tip_st.bg_color = Color(0.06, 0.08, 0.14, 0.96)
		tip_st.border_color = Color("#eab308")
		tip_st.set_border_width_all(2)
		tip_st.set_corner_radius_all(9)
		tip_st.shadow_color = Color(0.0, 0.0, 0.0, 0.58)
		tip_st.shadow_size = 7
		tip_st.shadow_offset = Vector2(0, 3)
		tip_st.content_margin_left = 11
		tip_st.content_margin_right = 11
		tip_st.content_margin_top = 7
		tip_st.content_margin_bottom = 7
		tip_card.add_theme_stylebox_override("panel", tip_st)

		var tip_vbox := VBoxContainer.new()
		tip_vbox.add_theme_constant_override("separation", 2)
		tip_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tip_card.add_child(tip_vbox)

		var title_lbl := Label.new()
		title_lbl.text = "◆ %s" % t
		title_lbl.add_theme_font_size_override("font_size", 15)
		title_lbl.add_theme_color_override("font_color", Color("#fde047"))
		title_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.02, 1.0))
		title_lbl.add_theme_constant_override("outline_size", 3)
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tip_vbox.add_child(title_lbl)

		var body_lbl := Label.new()
		body_lbl.text = d
		body_lbl.custom_minimum_size = Vector2(230, 0)
		body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body_lbl.add_theme_font_size_override("font_size", 13)
		body_lbl.add_theme_color_override("font_color", Color("#f8fafc"))
		body_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.92))
		body_lbl.add_theme_constant_override("outline_size", 2)
		body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tip_vbox.add_child(body_lbl)

		_keyword_popup.add_child(tip_card)
	_keyword_plain_text = "\n".join(plain_lines)


func play_transform_flip() -> void:
	## 卡牌被变形（如原始力量变巨石）时的原地 3D 感翻转 + 白金高亮弹性演出
	if not is_inside_tree():
		return
	pivot_offset = size * 0.5
	var base_scale: Vector2 = scale
	if base_scale.x <= 0.1 or base_scale.y <= 0.1:
		base_scale = Vector2.ONE
	var tw: Tween = create_tween()
	tw.tween_property(self, "scale", Vector2(0.06, base_scale.y * 1.14), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(self, "modulate", Color(1.65, 1.55, 1.15, 1.0), 0.13)
	tw.tween_property(self, "scale", Vector2(base_scale.x * 1.16, base_scale.y * 1.16), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", base_scale, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "modulate", Color.WHITE, 0.22)


class _CostGemBadge extends Control:
	## 突出卡牌左上角的八角红橙宝石费用徽章（升级降费时亮翠绿数字与翡翠金边）
	var _lbl: Label = null
	var _playable: bool = true
	var _reduced: bool = false

	func _init() -> void:
		custom_minimum_size = Vector2(40, 40)
		size = Vector2(40, 40)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2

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

	func set_cost(v: int, playable: bool, reduced: bool = false) -> void:
		_lbl.text = str(v)
		_playable = playable
		_reduced = reduced
		_sync_text_color()
		queue_redraw()

	func set_cost_text(txt: String, playable: bool, reduced: bool = false) -> void:
		_lbl.text = txt
		_playable = playable
		_reduced = reduced
		_sync_text_color()
		queue_redraw()

	func set_playable(playable: bool) -> void:
		_playable = playable
		_sync_text_color()
		queue_redraw()

	func _sync_text_color() -> void:
		if not _playable:
			_lbl.add_theme_color_override("font_color", Color("#fda4af"))
		elif _reduced:
			_lbl.add_theme_color_override("font_color", Color("#7dff9b"))
		else:
			_lbl.add_theme_color_override("font_color", Color("#ffffff"))

	func _draw() -> void:
		var c := Vector2(20, 20)
		var pts := PackedVector2Array()
		for i in range(8):
			var a: float = (TAU / 8.0) * float(i) + PI * 0.125
			var r: float = 17.5 if (i % 2 == 0) else 15.5
			pts.append(c + Vector2(cos(a) * r, sin(a) * r))
		var fill: Color = Color("#dc4c2e") if _playable else Color("#4b5563")
		var rim: Color = Color("#4ade80") if (_playable and _reduced) else (Color("#fde047") if _playable else Color("#94a3b8"))
		draw_colored_polygon(pts, fill)
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		draw_polyline(closed, rim, 3.0 if _reduced else 2.5, true)


func _on_card_mouse_entered() -> void:
	_is_hovered = true
	card_hover_started.emit(self)
	if not _hover_z_boosted and z_index < 20:
		_pre_hover_z = z_index
		z_index = 45
		_hover_z_boosted = true
	_sync_keyword_popup_visibility()
	if not enable_hover_zoom or not is_inside_tree():
		return
	if _hover_base_scale == Vector2.ZERO:
		_hover_base_scale = scale
	z_index = 45
	pivot_offset = size * 0.5
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	_hover_tween = create_tween()
	_hover_tween.tween_property(self, "scale", _hover_base_scale * HOVER_ZOOM_SCALE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_card_mouse_exited() -> void:
	_is_hovered = false
	card_hover_ended.emit(self)
	_sync_keyword_popup_visibility()
	if _hover_z_boosted:
		z_index = _pre_hover_z
		_hover_z_boosted = false
	if not enable_hover_zoom or not is_inside_tree():
		return
	var restore_scale: Vector2 = _hover_base_scale if _hover_base_scale != Vector2.ZERO else Vector2.ONE
	z_index = 0
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	_hover_tween = create_tween()
	_hover_tween.tween_property(self, "scale", restore_scale, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


class _UpgradeStarBadge extends Control:
	## 升级版卡牌右上角翡翠金四芒星 "+" 印记（极高辨识度）
	func _init() -> void:
		custom_minimum_size = Vector2(28, 28)
		size = Vector2(28, 28)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 3

	func _draw() -> void:
		var c := Vector2(14, 14)
		# 外层翡翠光晕菱形
		var outer := PackedVector2Array([
			c + Vector2(0, -13), c + Vector2(13, 0),
			c + Vector2(0, 13), c + Vector2(-13, 0)
		])
		draw_colored_polygon(outer, Color("#15803d"))
		var edge := PackedVector2Array(outer)
		edge.append(outer[0])
		draw_polyline(edge, Color("#86efac"), 2.4, true)
		# 内部亮白翠绿粗 "+" 号
		draw_line(c + Vector2(-5.5, 0), c + Vector2(5.5, 0), Color("#ecfdf5"), 3.2, true)
		draw_line(c + Vector2(0, -5.5), c + Vector2(0, 5.5), Color("#ecfdf5"), 3.2, true)


class _CardSheenOverlay extends Control:
	## 克制高级的斜向扫光层：升级牌掠过翡翠微光，稀有金牌掠过暖金微光
	var _enabled: bool = false
	var _color: Color = Color(0.50, 1.0, 0.72, 0.22)
	var _phase: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true
		z_index = 1
		_phase = randf_range(0.0, 3.6)

	func configure(upgraded: bool, is_gold: bool) -> void:
		_enabled = upgraded or is_gold
		visible = _enabled
		if upgraded:
			_color = Color(0.55, 1.0, 0.74, 0.22)
		else:
			_color = Color(1.0, 0.90, 0.50, 0.18)

	func _process(delta: float) -> void:
		if not _enabled:
			return
		_phase = fmod(_phase + delta, 3.8)
		if _phase < 0.78:
			queue_redraw()
		elif _phase < 0.85:
			queue_redraw()

	func _draw() -> void:
		if not _enabled or _phase >= 0.78:
			return
		var t: float = _phase / 0.78
		var w: float = size.x
		var h: float = size.y
		var x_center: float = lerpf(-w * 0.45, w * 1.45, t)
		var band_w: float = 28.0
		var tilt: float = 42.0
		var env: float = sin(t * PI)
		var col := Color(_color.r, _color.g, _color.b, _color.a * env)
		var poly := PackedVector2Array([
			Vector2(x_center - band_w * 0.5 + tilt, 0.0),
			Vector2(x_center + band_w * 0.5 + tilt, 0.0),
			Vector2(x_center + band_w * 0.5 - tilt, h),
			Vector2(x_center - band_w * 0.5 - tilt, h)
		])
		draw_colored_polygon(poly, col)


class _ProceduralCardArt extends Control:
	## 暂待生成高清手绘卡面的卡牌，以及标准模式二 500 张原创牌：
	## 按卡牌 ID 确定性哈希 + 主机制标签 + 类型绘制风格化高饱和矢量插画（全程禁用 antialiased=true 以严格兼容 WebGL2）
	var _card_id: String = ""
	var _card_type: String = "attack"
	var _primary_tag: String = "common"
	var _card_title: String = ""

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_card_meta(cid: String, ctype: String, tags: Array[String], title_text: String = "") -> void:
		_card_id = cid
		_card_type = ctype
		_primary_tag = tags[0] if not tags.is_empty() else "common"
		_card_title = title_text
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var c := Vector2(w * 0.5, h * 0.5)
		if _card_id.begins_with("m2_") or _primary_tag in [
			"arrow", "melody", "emotion", "tarot", "ritual", "sacrifice", "blood_stained", "feather",
			"material", "turret", "oil", "element", "rune", "enhance", "gold_bet", "contract", "tool",
			"foresight", "know_fate", "prophecy", "crust", "quake"
		]:
			_draw_mode2_emblem(w, h, c)
			return
		match _card_id:
			"bloodletting":
				draw_rect(Rect2(0, 0, w, h), Color("#2a1026"))
				draw_circle(c, h * 0.52, Color(0.75, 0.10, 0.24, 0.55))
				draw_polyline(PackedVector2Array([Vector2(18, h - 14), c + Vector2(-8, 4), c + Vector2(8, -10), Vector2(w - 16, 12)]), Color("#facc15"), 5.0, false)
				draw_polyline(PackedVector2Array([Vector2(28, 18), c, Vector2(w - 22, h - 18)]), Color("#fb7185"), 7.0, false)
				draw_circle(c + Vector2(-24, 16), 9.0, Color("#f43f5e"))
				draw_circle(c + Vector2(26, -12), 7.0, Color("#fde047"))
				return
			"burning_pact":
				draw_rect(Rect2(0, 0, w, h), Color("#2b1236"))
				draw_circle(c + Vector2(0, 12), h * 0.56, Color(0.88, 0.24, 0.54, 0.55))
				var scroll := Rect2(c.x - 28, c.y - 32, 56, 64)
				draw_rect(scroll, Color("#fef3c7"))
				draw_rect(scroll, Color("#f59e0b"), false, 3.0)
				draw_polyline(PackedVector2Array([c + Vector2(-34, 34), c + Vector2(-18, -26), c, c + Vector2(12, -38), c + Vector2(32, 30)]), Color("#fb923c"), 5.0, false)
				draw_polyline(PackedVector2Array([c + Vector2(-22, 34), c + Vector2(0, -18), c + Vector2(20, 34)]), Color("#fde047"), 4.0, false)
				return
			"limit_break":
				draw_rect(Rect2(0, 0, w, h), Color("#26121b"))
				draw_rect(Rect2(c.x - 24, 0, 48, h), Color(0.98, 0.56, 0.14, 0.72))
				draw_rect(Rect2(c.x - 10, 0, 20, h), Color("#fef08a"))
				draw_circle(c, 34.0, Color(1.0, 0.82, 0.25, 0.65))
				draw_arc(c + Vector2(-36, -6), 14.0, 0.0, TAU, 16, Color("#94a3b8"), 4.5, false)
				draw_arc(c + Vector2(36, 8), 14.0, 0.0, TAU, 16, Color("#94a3b8"), 4.5, false)
				return
			"pommel_strike":
				draw_rect(Rect2(0, 0, w, h), Color("#13294b"))
				draw_arc(c + Vector2(14, 0), 34.0, 0.0, TAU, 24, Color("#38bdf8"), 4.5, false)
				draw_arc(c + Vector2(14, 0), 20.0, 0.0, TAU, 20, Color("#e0f2fe"), 3.0, false)
				draw_line(Vector2(14, h - 18), c + Vector2(8, -2), Color("#fbbf24"), 11.0, false)
				draw_circle(c + Vector2(10, -4), 14.0, Color("#f59e0b"))
				return

		# 通用机制主题高饱和矢量图腾（确保每张牌色彩鲜明、辨识度高）
		match _primary_tag:
			"self_damage":
				draw_rect(Rect2(0, 0, w, h), Color("#381122"))
				draw_circle(c, 38.0, Color(0.92, 0.16, 0.30, 0.50))
				draw_polyline(PackedVector2Array([c + Vector2(-36, 22), c + Vector2(-6, -18), c + Vector2(12, 8), c + Vector2(36, -24)]), Color("#fda4af"), 5.5, false)
			"strength":
				draw_rect(Rect2(0, 0, w, h), Color("#361b12"))
				draw_circle(c, 36.0, Color(0.96, 0.56, 0.12, 0.55))
				var spear := PackedVector2Array([c + Vector2(0, -34), c + Vector2(22, 6), c + Vector2(8, 6), c + Vector2(8, 30), c + Vector2(-8, 30), c + Vector2(-8, 6), c + Vector2(-22, 6)])
				draw_colored_polygon(spear, Color("#fbbf24"))
			"vulnerable":
				draw_rect(Rect2(0, 0, w, h), Color("#2b123a"))
				draw_circle(c, 34.0, Color(0.75, 0.18, 0.85, 0.50))
				draw_polyline(PackedVector2Array([c + Vector2(0, -34), c + Vector2(-10, -8), c + Vector2(10, 8), c + Vector2(0, 34)]), Color("#fae8ff"), 5.0, false)
			"exhaust":
				draw_rect(Rect2(0, 0, w, h), Color("#2d142c"))
				draw_arc(c, 32.0, 0.0, TAU, 24, Color("#f43f5e"), 5.0, false)
				draw_circle(c, 16.0, Color("#fb923c"))
			"block":
				draw_rect(Rect2(0, 0, w, h), Color("#132b47"))
				var sh := PackedVector2Array([c + Vector2(0, -32), c + Vector2(28, -18), c + Vector2(22, 12), c + Vector2(0, 34), c + Vector2(-22, 12), c + Vector2(-28, -18)])
				draw_colored_polygon(sh, Color("#0ea5e9"))
				draw_polyline(PackedVector2Array([sh[0], sh[1], sh[2], sh[3], sh[4], sh[5], sh[0]]), Color("#e0f2fe"), 3.0, false)
			"draw":
				draw_rect(Rect2(0, 0, w, h), Color("#123042"))
				draw_rect(Rect2(c.x - 28, c.y - 22, 26, 38), Color("#38bdf8"))
				draw_rect(Rect2(c.x - 4, c.y - 16, 26, 38), Color("#7dd3fc"))
				draw_rect(Rect2(c.x + 8, c.y - 24, 26, 38), Color("#e0f2fe"))
			"energy":
				draw_rect(Rect2(0, 0, w, h), Color("#2c2210"))
				draw_circle(c, 32.0, Color(0.98, 0.78, 0.14, 0.55))
				draw_polyline(PackedVector2Array([c + Vector2(8, -32), c + Vector2(-12, 2), c + Vector2(4, 2), c + Vector2(-8, 32)]), Color("#fef08a"), 6.0, false)
			"weak":
				draw_rect(Rect2(0, 0, w, h), Color("#123228"))
				draw_arc(c, 28.0, 0.0, TAU, 20, Color("#34d399"), 4.5, false)
				draw_line(c + Vector2(-20, -20), c + Vector2(20, 20), Color("#a7f3d0"), 5.0, false)
			_:
				draw_rect(Rect2(0, 0, w, h), Color("#242b3d"))
				var col: Color = Color("#ef4444") if _card_type == "attack" else (Color("#38bdf8") if _card_type == "skill" else Color("#fbbf24"))
				draw_line(Vector2(20, h - 18), Vector2(w - 20, 18), col, 7.0, false)
				draw_circle(c, 16.0, col.lightened(0.25))

	func _draw_mode2_emblem(w: float, h: float, c: Vector2) -> void:
		## 标准模式二 500 张原创牌专属矢量图腾渲染器：按 card_id 哈希 + 主题标签生成高反差独特构图
		var hv: int = absi(int(_card_id.hash()))
		var palette: Dictionary = _get_mode2_palette(_primary_tag, _card_type)
		var bg_dark: Color = palette["bg"]
		var main_col: Color = palette["main"]
		var hi_col: Color = palette["hi"]

		# 1. 渐变背景底板 + 斜向主题光带
		draw_rect(Rect2(0, 0, w, h), bg_dark)
		var tilt_x: float = float((hv % 5) - 2) * 14.0
		var band := PackedVector2Array([
			Vector2(c.x - w * 0.32 + tilt_x, 0.0),
			Vector2(c.x + w * 0.24 + tilt_x, 0.0),
			Vector2(c.x + w * 0.06 - tilt_x, h),
			Vector2(c.x - w * 0.44 - tilt_x, h)
		])
		draw_colored_polygon(band, Color(main_col.r, main_col.g, main_col.b, 0.22))

		# 2. 外围符文光环与核心晕影
		var r_base: float = minf(w, h) * 0.36
		draw_circle(c, r_base * 1.18, Color(main_col.r, main_col.g, main_col.b, 0.26))
		var ring_mode: int = hv % 3
		if ring_mode == 0:
			draw_arc(c, r_base * 0.96, 0.0, TAU, 24, Color(hi_col.r, hi_col.g, hi_col.b, 0.60), 2.5, false)
		elif ring_mode == 1:
			var hex_pts := PackedVector2Array()
			for i in range(7):
				var a: float = (TAU / 6.0) * float(i) + float(hv % 6) * 0.2
				hex_pts.append(c + Vector2(cos(a) * r_base, sin(a) * r_base))
			draw_polyline(hex_pts, Color(hi_col.r, hi_col.g, hi_col.b, 0.58), 2.4, false)
		else:
			var dia := PackedVector2Array([
				c + Vector2(0, -r_base * 1.04), c + Vector2(r_base * 1.04, 0),
				c + Vector2(0, r_base * 1.04), c + Vector2(-r_base * 1.04, 0),
				c + Vector2(0, -r_base * 1.04)
			])
			draw_polyline(dia, Color(hi_col.r, hi_col.g, hi_col.b, 0.58), 2.4, false)

		# 3. 按类型与哈希选择独特核心图腾（剑刃/重斧/法盾/旋涡/星冠/晶球/镰骨/毒瓶）
		var motif: int = (hv / 7) % 8
		if _card_type == "attack":
			motif = (hv / 7) % 4 # 攻击倾向锋刃/斩击/双刃/烈矛
		elif _card_type == "power":
			motif = 4 + ((hv / 7) % 4) # 能力倾向法阵/王冠/晶核/光轮
		match motif:
			0: # 破空斜斩双刃
				draw_line(c + Vector2(-r_base * 0.85, r_base * 0.72), c + Vector2(r_base * 0.85, -r_base * 0.72), main_col, 7.5, false)
				draw_line(c + Vector2(-r_base * 0.72, r_base * 0.62), c + Vector2(r_base * 0.75, -r_base * 0.64), hi_col, 3.0, false)
				draw_line(c + Vector2(-r_base * 0.45, -r_base * 0.45), c + Vector2(r_base * 0.35, r_base * 0.35), hi_col, 3.5, false)
			1: # 十字锋芒巨剑
				var blade := PackedVector2Array([
					c + Vector2(0, -r_base * 0.92), c + Vector2(12, -r_base * 0.25),
					c + Vector2(8, r_base * 0.38), c + Vector2(-8, r_base * 0.38),
					c + Vector2(-12, -r_base * 0.25)
				])
				draw_colored_polygon(blade, main_col)
				draw_line(c + Vector2(0, -r_base * 0.82), c + Vector2(0, r_base * 0.68), hi_col, 3.2, false)
				draw_line(c + Vector2(-18, r_base * 0.36), c + Vector2(18, r_base * 0.36), hi_col, 4.5, false)
			2: # 弧月连斩波纹
				draw_arc(c + Vector2(-6, 4), r_base * 0.76, -PI * 0.75, PI * 0.35, 18, main_col, 7.0, false)
				draw_arc(c + Vector2(4, -4), r_base * 0.56, -PI * 0.65, PI * 0.42, 16, hi_col, 3.5, false)
				draw_circle(c + Vector2(12, -10), 6.0, hi_col)
			3: # 裂隙雷矛
				var bolt := PackedVector2Array([
					c + Vector2(-r_base * 0.75, r_base * 0.65),
					c + Vector2(-6, -12),
					c + Vector2(10, 6),
					c + Vector2(r_base * 0.78, -r_base * 0.68)
				])
				draw_polyline(bolt, main_col, 7.5, false)
				draw_polyline(bolt, hi_col, 2.8, false)
			4: # 棱晶护盾徽章
				var sh := PackedVector2Array([
					c + Vector2(0, -r_base * 0.84), c + Vector2(r_base * 0.72, -r_base * 0.44),
					c + Vector2(r_base * 0.56, r_base * 0.36), c + Vector2(0, r_base * 0.88),
					c + Vector2(-r_base * 0.56, r_base * 0.36), c + Vector2(-r_base * 0.72, -r_base * 0.44)
				])
				draw_colored_polygon(sh, main_col)
				var sh_edge := PackedVector2Array(sh)
				sh_edge.append(sh[0])
				draw_polyline(sh_edge, hi_col, 2.8, false)
			5: # 八芒星穹圣冠
				var star := PackedVector2Array()
				for i in range(16):
					var a: float = (TAU / 16.0) * float(i) - PI * 0.5
					var rr: float = r_base * (0.86 if i % 2 == 0 else 0.36)
					star.append(c + Vector2(cos(a) * rr, sin(a) * rr))
				draw_colored_polygon(star, main_col)
				draw_circle(c, r_base * 0.24, hi_col)
			6: # 双环元素核芯
				draw_arc(c, r_base * 0.64, 0.0, TAU, 20, main_col, 4.5, false)
				draw_circle(c, r_base * 0.34, main_col)
				draw_circle(c, r_base * 0.16, hi_col)
				draw_circle(c + Vector2(r_base * 0.64, 0), 5.5, hi_col)
				draw_circle(c + Vector2(-r_base * 0.64, 0), 5.5, hi_col)
			_: # 三叶秘术三角阵
				var tri := PackedVector2Array([
					c + Vector2(0, -r_base * 0.86),
					c + Vector2(r_base * 0.78, r_base * 0.54),
					c + Vector2(-r_base * 0.78, r_base * 0.54)
				])
				draw_colored_polygon(tri, Color(main_col.r, main_col.g, main_col.b, 0.82))
				var tri_e := PackedVector2Array([tri[0], tri[1], tri[2], tri[0]])
				draw_polyline(tri_e, hi_col, 2.8, false)
				draw_circle(c + Vector2(0, 4), r_base * 0.22, hi_col)

		# 4. 点缀星屑粒子（按 ID 哈希固定位置）
		for p_i in range(4):
			var ang: float = float((hv + p_i * 73) % 360) * PI / 180.0
			var dist: float = r_base * (0.88 + float((hv / (p_i + 2)) % 35) / 100.0)
			var pt := c + Vector2(cos(ang) * dist, sin(ang) * dist * 0.82)
			draw_circle(pt, 2.6 if p_i % 2 == 0 else 1.8, Color(hi_col.r, hi_col.g, hi_col.b, 0.80))

	static func _get_mode2_palette(tag: String, ctype: String) -> Dictionary:
		match tag:
			"debt":
				return {"bg": Color("#2b0d14"), "main": Color("#ef4444"), "hi": Color("#fde047")}
			"gambit":
				return {"bg": Color("#360e1d"), "main": Color("#fb7185"), "hi": Color("#fef08a")}
			"edge":
				return {"bg": Color("#0b2633"), "main": Color("#06b6d4"), "hi": Color("#cffafe")}
			"tempo":
				return {"bg": Color("#0f2c24"), "main": Color("#2dd4bf"), "hi": Color("#fef9c3")}
			"shuffle":
				return {"bg": Color("#1b133d"), "main": Color("#818cf8"), "hi": Color("#e0e7ff")}
			"alchemy":
				return {"bg": Color("#2b1c0e"), "main": Color("#f59e0b"), "hi": Color("#fef3c7")}
			"detonate":
				return {"bg": Color("#30140c"), "main": Color("#f97316"), "hi": Color("#ffedd5")}
			"evolve":
				return {"bg": Color("#1c1033"), "main": Color("#c084fc"), "hi": Color("#86efac")}
			"strength", "vulnerable":
				return {"bg": Color("#2d1118"), "main": Color("#f97316"), "hi": Color("#fef08a")}
			"weak", "debuff":
				return {"bg": Color("#1d1233"), "main": Color("#a855f7"), "hi": Color("#f3e8ff")}
			"block", "dexterity", "thorns":
				return {"bg": Color("#0f253d"), "main": Color("#38bdf8"), "hi": Color("#e0f2fe")}
			"self_damage", "blood", "heal":
				return {"bg": Color("#330e1c"), "main": Color("#f43f5e"), "hi": Color("#ffe4e6")}
			"exhaust":
				return {"bg": Color("#2c1320"), "main": Color("#fb923c"), "hi": Color("#ffedd5")}
			"shiv", "discard", "sly", "zero_cost":
				return {"bg": Color("#0e2b27"), "main": Color("#14b8a6"), "hi": Color("#ccfbf1")}
			"poison", "doom":
				return {"bg": Color("#112c1c"), "main": Color("#22c55e"), "hi": Color("#dcfce7")}
			"orb", "focus", "lightning", "frost", "dark", "plasma":
				return {"bg": Color("#0f1f3c"), "main": Color("#60a5fa"), "hi": Color("#dbeafe")}
			"star", "forge":
				return {"bg": Color("#261838"), "main": Color("#eab308"), "hi": Color("#fef9c3")}
			"summon", "soul", "osty":
				return {"bg": Color("#1d1433"), "main": Color("#c084fc"), "hi": Color("#fae8ff")}
			"arrow", "melody", "emotion", "tarot":
				return {"bg": Color("#2d1626"), "main": Color("#fb7185"), "hi": Color("#fef08a")}
			"ritual", "sacrifice", "blood_stained", "feather":
				return {"bg": Color("#2a0a18"), "main": Color("#e11d48"), "hi": Color("#ddd6fe")}
			"material", "turret", "oil":
				return {"bg": Color("#281a0b"), "main": Color("#f59e0b"), "hi": Color("#bae6fd")}
			"element", "rune", "enhance":
				return {"bg": Color("#0f2430"), "main": Color("#06b6d4"), "hi": Color("#fde047")}
			"gold_bet", "contract", "tool":
				return {"bg": Color("#261c0b"), "main": Color("#eab308"), "hi": Color("#e9d5ff")}
			"foresight", "know_fate", "prophecy":
				return {"bg": Color("#171338"), "main": Color("#818cf8"), "hi": Color("#fef9c3")}
			"crust", "quake":
				return {"bg": Color("#271b14"), "main": Color("#ea580c"), "hi": Color("#e7e5e4")}
			_:
				if ctype == "attack":
					return {"bg": Color("#2c161c"), "main": Color("#ef4444"), "hi": Color("#fecaca")}
				if ctype == "power":
					return {"bg": Color("#2b2110"), "main": Color("#f59e0b"), "hi": Color("#fef3c7")}
				return {"bg": Color("#14263b"), "main": Color("#38bdf8"), "hi": Color("#e0f2fe")}


class _StarCostBadge extends Control:
	## 储君（Regent）星费专属金色五角星徽章（紧贴能量徽章下方，仅星费牌可见，z_index = 4 不穿模任何弹窗）
	var _lbl: Label = null

	func _init() -> void:
		custom_minimum_size = Vector2(36, 36)
		size = Vector2(36, 36)
		z_index = 4
		mouse_filter = Control.MOUSE_FILTER_IGNORE

		_lbl = Label.new()
		_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lbl.text = "1"
		_lbl.add_theme_font_size_override("font_size", 15)
		_lbl.add_theme_color_override("font_color", Color("#ffffff"))
		_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.24, 1.0))
		_lbl.add_theme_constant_override("outline_size", 4)
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)

	func set_star_text(txt: String) -> void:
		if _lbl != null:
			_lbl.text = txt
		queue_redraw()

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var pts := PackedVector2Array()
		for i in range(10):
			var a: float = -PI * 0.5 + float(i) * (TAU / 10.0)
			var r: float = 17.5 if (i % 2 == 0) else 8.8
			pts.append(c + Vector2(cos(a) * r, sin(a) * r))
		draw_colored_polygon(pts, Color("#f59e0b"))
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		draw_polyline(closed, Color("#fef08a"), 1.8, false)
		draw_circle(c, 7.5, Color(0.16, 0.10, 0.34, 0.82))


class _BloodStainedBadge extends Control:
	## 邪教徒（Cultist）【血染】专属猩红滴血标志（紧贴左上角费用徽章正下方，缺费透支时高亮显示扣血点数）
	var _deficit: int = 0
	var _lbl: Label = null
	var _pulse_t: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(32, 36)
		size = Vector2(32, 36)
		z_index = 4
		mouse_filter = Control.MOUSE_FILTER_IGNORE

		_lbl = Label.new()
		_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_lbl.offset_top = 7.0
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lbl.add_theme_font_size_override("font_size", 12)
		_lbl.add_theme_color_override("font_color", Color("#fff1f2"))
		_lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.01, 0.04, 1.0))
		_lbl.add_theme_constant_override("outline_size", 3)
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lbl.visible = false
		add_child(_lbl)

	func set_deficit(v: int) -> void:
		_deficit = maxi(0, v)
		if _lbl != null:
			_lbl.visible = _deficit > 0
			_lbl.text = "-%d" % _deficit
		queue_redraw()

	func _process(delta: float) -> void:
		if visible and _deficit > 0:
			_pulse_t += delta * 5.0
			queue_redraw()

	func _draw() -> void:
		var cx: float = size.x * 0.5
		# 正在靠血染透支生命上限时，外层浮现搏动猩红血晕
		if _deficit > 0:
			var g: float = 0.28 + 0.18 * (0.5 + 0.5 * sin(_pulse_t))
			draw_circle(Vector2(cx, 21.0), 14.5, Color(0.96, 0.15, 0.28, g))
		# 经典饱满水滴/血滴几何轮廓（上尖锥 + 下半圆弧）
		var outer := PackedVector2Array([
			Vector2(cx, 2.0),
			Vector2(cx + 8.5, 13.5),
			Vector2(cx + 11.5, 20.5),
			Vector2(cx + 10.0, 27.5),
			Vector2(cx + 5.2, 31.8),
			Vector2(cx, 33.0),
			Vector2(cx - 5.2, 31.8),
			Vector2(cx - 10.0, 27.5),
			Vector2(cx - 11.5, 20.5),
			Vector2(cx - 8.5, 13.5)
		])
		draw_colored_polygon(outer, Color("#450a0a"))
		var inner := PackedVector2Array()
		for pt in outer:
			inner.append(Vector2(cx, 20.0).lerp(pt, 0.84))
		draw_colored_polygon(inner, Color("#ef4444") if _deficit > 0 else Color("#dc2626"))
		var rim := PackedVector2Array(outer)
		rim.append(outer[0])
		draw_polyline(rim, Color("#fda4af") if _deficit > 0 else Color("#fca5a5"), 1.8, false)
		# 立体月牙血滴高光（无数字时更显晶莹通透）
		if _deficit <= 0:
			draw_circle(Vector2(cx - 3.5, 19.5), 2.6, Color(1.0, 0.85, 0.88, 0.78))
			draw_circle(Vector2(cx + 9.0, 32.5), 2.2, Color("#dc2626"))


class _PokerSuitBadge extends Control:
	## 蛇教赌徒（Gambler）扑克四花色牌角徽章（纯矢量几何绘制 ♠ ♥ ♣ ♦，零字体缺字风险）
	var _suit: String = "spade"

	func _init() -> void:
		custom_minimum_size = Vector2(30, 32)
		size = Vector2(30, 32)
		z_index = 4
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_suit(suit_id: String) -> void:
		_suit = suit_id
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.5)
		var is_red: bool = (_suit == "heart" or _suit == "diamond")
		# 扑克牌羊皮白金小牌角底座
		var card_bg := Rect2(2.0, 2.0, size.x - 4.0, size.y - 4.0)
		draw_rect(card_bg, Color("#fefce8") if is_red else Color("#f1f5f9"), true)
		draw_rect(card_bg, Color("#eab308") if is_red else Color("#64748b"), false, 2.0)
		match _suit:
			"heart":
				var hc := Color("#dc2626")
				draw_circle(c + Vector2(-4.0, -3.0), 4.6, hc)
				draw_circle(c + Vector2(4.0, -3.0), 4.6, hc)
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-8.4, -1.2),
					c + Vector2(8.4, -1.2),
					c + Vector2(0.0, 9.5)
				]), hc)
			"diamond":
				var dc := Color("#e11d48")
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0.0, -9.5),
					c + Vector2(7.8, 0.0),
					c + Vector2(0.0, 9.5),
					c + Vector2(-7.8, 0.0)
				]), dc)
			"club":
				var cc := Color("#0f172a")
				draw_circle(c + Vector2(0.0, -4.5), 4.1, cc)
				draw_circle(c + Vector2(-4.4, 1.2), 4.1, cc)
				draw_circle(c + Vector2(4.4, 1.2), 4.1, cc)
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-1.5, 2.0),
					c + Vector2(1.5, 2.0),
					c + Vector2(4.0, 9.2),
					c + Vector2(-4.0, 9.2)
				]), cc)
			_: # "spade"
				var sc := Color("#0f172a")
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(0.0, -9.6),
					c + Vector2(8.2, -0.5),
					c + Vector2(-8.2, -0.5)
				]), sc)
				draw_circle(c + Vector2(-3.8, 1.4), 4.2, sc)
				draw_circle(c + Vector2(3.8, 1.4), 4.2, sc)
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-1.4, 3.0),
					c + Vector2(1.4, 3.0),
					c + Vector2(4.0, 9.4),
					c + Vector2(-4.0, 9.4)
				]), sc)


class _ChargeBarBadge extends Control:
	## 工程师（Engineer）武器/护盾分格充能电池条（紧贴左上角费用下方）
	var _cur: int = 0
	var _max: int = 3

	func _init() -> void:
		custom_minimum_size = Vector2(32, 20)
		size = Vector2(32, 20)
		z_index = 4
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_charge(cur_v: int, max_v: int) -> void:
		_max = maxi(1, max_v)
		_cur = clampi(cur_v, 0, _max)
		queue_redraw()

	func _draw() -> void:
		var full: bool = (_cur >= _max)
		var box := Rect2(1.0, 2.0, 28.0, 16.0)
		draw_rect(box, Color("#0f172a"), true)
		draw_rect(box, Color("#fde047") if full else Color("#94a3b8"), false, 1.8)
		# 电池正极凸起头
		draw_rect(Rect2(29.0, 6.0, 2.5, 8.0), Color("#fde047") if full else Color("#94a3b8"), true)
		var segs: int = mini(_max, 6)
		var inner_w: float = 24.0
		var gap: float = 1.5
		var seg_w: float = (inner_w - gap * float(segs - 1)) / float(segs)
		for i in range(segs):
			var filled: bool = (float(i + 1) / float(segs)) <= (float(_cur) / float(_max) + 0.001) and _cur > 0
			var r := Rect2(3.0 + float(i) * (seg_w + gap), 4.5, seg_w, 11.0)
			draw_rect(r, Color("#fde047") if full else (Color("#38bdf8") if filled else Color("#1e293b")), true)
