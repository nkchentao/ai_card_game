class_name CoopLobbyView
extends Control

## Phase 8.1 & 16.1 局域网联机大厅（仅支持标准模式 12 角色开局，1:1 对齐《杀戮尖塔 2》2~4 人联机房）：
## - 创建房间：立即开启局域网房主监听 + UDP 局域网房间自动广播，醒目反馈本机局域网 IP + 端口（支持一键复制）；
## - 加入房间：高对比双栏独立分区 + 内置全触屏大按键「IP : 端口 数字小键盘」（零依赖安卓系统输入法，支持一键粘贴剪贴板、一键填入本机网段前缀与常见内网段）+ 局域网自动发现房间一键直连；
## - 浏览器端兜底：支持一键开启 2/3/4 人 AI 队友演练房；
## - 房内所有玩家从 12 位涌现角色中选择角色（允许重复选角）、切换准备态，房主选定难度后发车！

signal back_to_home_requested()
signal coop_run_started(roster: Array[Dictionary], difficulty_level: int, run_seed: int)

var _card_db: CardDatabase = null
var _synergy_svc: CardSynergyService = null
var _net: LanNetworkService = null
var _roles: Array[Dictionary] = []

var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0
var _discovery_active: bool = false

var _name_input: LineEdit = null
var _host_port_input: LineEdit = null
var _join_ip_input: LineEdit = null
var _join_port_input: LineEdit = null
var _edit_ip_btn: Button = null
var _host_btn: Button = null
var _join_btn: Button = null
var _sim_2p_btn: Button = null
var _sim_3p_btn: Button = null
var _sim_4p_btn: Button = null
var _copy_addr_btn: Button = null
var _leave_room_btn: Button = null

var _discovered_box: HBoxContainer = null
var _endpoint_banner: PanelContainer = null
var _endpoint_label: Label = null
var _status_label: Label = null
var _roster_box: HBoxContainer = null
var _role_grid: GridContainer = null
var _role_panels: Array[PanelContainer] = []
var _selected_role_hint: Label = null

var _diff_prev_btn: Button = null
var _diff_val_lbl: Label = null
var _diff_next_btn: Button = null
var _ready_btn: Button = null
var _start_btn: Button = null

# 内置全触屏 IP:端口 数字小键盘覆盖层（解决 Android 横屏沉浸模式下系统软键盘不弹出/遮挡问题）
var _ip_keypad_overlay: Control = null
var _keypad_title_lbl: Label = null
var _keypad_ip_slot_btn: Button = null
var _keypad_port_slot_btn: Button = null
var _keypad_hint_lbl: Label = null
var _keypad_connect_btn: Button = null
var _keypad_target_field: String = "join_ip" # "join_ip" | "join_port" | "host_port"
var _keypad_ip_buf: String = ""
var _keypad_port_buf: String = str(LanNetworkService.DEFAULT_PORT)

var _local_selected_role_id: String = "cinder_breaker"
var _local_ready: bool = false
var _selected_difficulty: int = 3


func setup(card_db: CardDatabase, synergy_svc: CardSynergyService, net_svc: LanNetworkService) -> void:
	_card_db = card_db
	_synergy_svc = synergy_svc
	_net = net_svc
	_roles = _synergy_svc.get_roles() if _synergy_svc != null else []
	if not _roles.is_empty():
		_local_selected_role_id = str(_roles[0].get("id", "cinder_breaker"))
	_build_ui()
	if _net != null:
		_net.connection_status_changed.connect(_on_net_status_changed)
		_net.roster_updated.connect(_on_roster_updated)
		_net.message_received.connect(_on_net_message_received)
		_net.lan_rooms_discovered.connect(_on_lan_rooms_discovered)
	_refresh_lobby_state()


func _process(delta: float) -> void:
	if not visible:
		if _discovery_active and _net != null:
			_net.stop_lan_discovery()
			_discovery_active = false
		FullscreenHelper.sync_web_button_hotspot("coop_lobby", _fullscreen_btn, false)
		return
	if not _discovery_active and _net != null and _net.mode == LanNetworkService.Mode.NONE:
		_net.start_lan_discovery()
		_discovery_active = true
	var has_keypad: bool = (_ip_keypad_overlay != null and _ip_keypad_overlay.visible)
	FullscreenHelper.sync_web_button_hotspot("coop_lobby", _fullscreen_btn, not has_keypad)
	_fs_poll_accum += delta
	if _fs_poll_accum >= 0.20:
		_fs_poll_accum = 0.0
		_refresh_fullscreen_btn_text()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#070c16")
	add_child(bg)

	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 16)
	root_margin.add_theme_constant_override("margin_right", 16)
	root_margin.add_theme_constant_override("margin_top", 10)
	root_margin.add_theme_constant_override("margin_bottom", 10)
	add_child(root_margin)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 8)
	root_margin.add_child(main_vbox)

	# 1. 顶部标题与返回/全屏栏
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	main_vbox.add_child(top_bar)

	var back_btn := _make_btn("← 返回首页", Vector2(106, 36), Color("#1e293b"), Color("#94a3b8"))
	back_btn.pressed.connect(func() -> void:
		if _net != null:
			_net.stop_lan_discovery()
			_discovery_active = false
			_net.close_room()
		_refresh_lobby_state()
		back_to_home_requested.emit()
	)
	top_bar.add_child(back_btn)

	var title := Label.new()
	title.text = "局域网联机大厅（2~4 人标准模式 · 《杀戮尖塔 2》合作规则）"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#fef3c7"))
	top_bar.add_child(title)

	_leave_room_btn = _make_btn("解散 / 离开房间", Vector2(124, 34), Color("#7f1d1d"), Color("#fca5a5"))
	_leave_room_btn.visible = false
	_leave_room_btn.pressed.connect(func() -> void:
		if _net != null:
			_net.close_room()
			_net.start_lan_discovery()
			_discovery_active = true
		_local_ready = false
		_refresh_lobby_state()
	)
	top_bar.add_child(_leave_room_btn)

	_fullscreen_btn = _make_btn("全屏", Vector2(76, 34), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	top_bar.add_child(_fullscreen_btn)

	# 2. 双栏高对比「创建房间」与「输入 IP:端口 加入房间」控制区
	var conn_panel := PanelContainer.new()
	var cp_st := StyleBoxFlat.new()
	cp_st.bg_color = Color("#0f172a")
	cp_st.border_color = Color("#334155")
	cp_st.set_border_width_all(1)
	cp_st.set_corner_radius_all(8)
	cp_st.content_margin_left = 10
	cp_st.content_margin_right = 10
	cp_st.content_margin_top = 8
	cp_st.content_margin_bottom = 8
	conn_panel.add_theme_stylebox_override("panel", cp_st)
	main_vbox.add_child(conn_panel)

	var conn_vbox := VBoxContainer.new()
	conn_vbox.add_theme_constant_override("separation", 6)
	conn_panel.add_child(conn_vbox)

	var dual_row := HBoxContainer.new()
	dual_row.add_theme_constant_override("separation", 10)
	conn_vbox.add_child(dual_row)

	# --- 左卡片：创建房间（房主） ---
	var host_box := PanelContainer.new()
	var hb_st := StyleBoxFlat.new()
	hb_st.bg_color = Color("#131c2e")
	hb_st.border_color = Color("#b45309")
	hb_st.set_border_width_all(2)
	hb_st.set_corner_radius_all(6)
	hb_st.content_margin_left = 10
	hb_st.content_margin_right = 10
	hb_st.content_margin_top = 6
	hb_st.content_margin_bottom = 6
	host_box.add_theme_stylebox_override("panel", hb_st)
	dual_row.add_child(host_box)

	var host_row := HBoxContainer.new()
	host_row.add_theme_constant_override("separation", 6)
	host_box.add_child(host_row)

	var n_lbl := Label.new()
	n_lbl.text = "昵称:"
	n_lbl.add_theme_font_size_override("font_size", 14)
	n_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	host_row.add_child(n_lbl)

	_name_input = _make_styled_line_edit("旅者", "输入昵称", Vector2(78, 36), Color("#f59e0b"))
	host_row.add_child(_name_input)

	var hp_lbl := Label.new()
	hp_lbl.text = "端口:"
	hp_lbl.add_theme_font_size_override("font_size", 14)
	hp_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	host_row.add_child(hp_lbl)

	_host_port_input = _make_styled_line_edit(str(LanNetworkService.DEFAULT_PORT), "24789", Vector2(78, 36), Color("#f59e0b"))
	_host_port_input.gui_input.connect(func(ev: InputEvent) -> void:
		if _is_tap_press(ev):
			open_ip_keypad("host_port")
	)
	host_row.add_child(_host_port_input)

	_host_btn = _make_btn("创建房间", Vector2(96, 36), Color("#b45309"), Color("#fde047"))
	_host_btn.pressed.connect(_on_host_pressed)
	host_row.add_child(_host_btn)

	# --- 右卡片：输入房主 IP + 端口 加入房间 ---
	var join_box := PanelContainer.new()
	join_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var jb_st := StyleBoxFlat.new()
	jb_st.bg_color = Color("#0b192c")
	jb_st.border_color = Color("#38bdf8")
	jb_st.set_border_width_all(2)
	jb_st.set_corner_radius_all(6)
	jb_st.content_margin_left = 10
	jb_st.content_margin_right = 10
	jb_st.content_margin_top = 6
	jb_st.content_margin_bottom = 6
	join_box.add_theme_stylebox_override("panel", jb_st)
	dual_row.add_child(join_box)

	var join_row := HBoxContainer.new()
	join_row.add_theme_constant_override("separation", 6)
	join_box.add_child(join_row)

	var j_lbl := Label.new()
	j_lbl.text = "房主IP:"
	j_lbl.add_theme_font_size_override("font_size", 14)
	j_lbl.add_theme_color_override("font_color", Color("#7dd3fc"))
	join_row.add_child(j_lbl)

	_join_ip_input = _make_styled_line_edit("", "点击输入房主 IP", Vector2(168, 36), Color("#38bdf8"))
	_join_ip_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_join_ip_input.gui_input.connect(func(ev: InputEvent) -> void:
		if _is_tap_press(ev):
			open_ip_keypad("join_ip")
	)
	join_row.add_child(_join_ip_input)

	var jp_lbl := Label.new()
	jp_lbl.text = "端口:"
	jp_lbl.add_theme_font_size_override("font_size", 14)
	jp_lbl.add_theme_color_override("font_color", Color("#7dd3fc"))
	join_row.add_child(jp_lbl)

	_join_port_input = _make_styled_line_edit(str(LanNetworkService.DEFAULT_PORT), "24789", Vector2(78, 36), Color("#38bdf8"))
	_join_port_input.gui_input.connect(func(ev: InputEvent) -> void:
		if _is_tap_press(ev):
			open_ip_keypad("join_port")
	)
	join_row.add_child(_join_port_input)

	_edit_ip_btn = _make_btn("✎ 输入IP:端口", Vector2(118, 36), Color("#0369a1"), Color("#7dd3fc"))
	_edit_ip_btn.pressed.connect(func() -> void: open_ip_keypad("join_ip"))
	join_row.add_child(_edit_ip_btn)

	_join_btn = _make_btn("加入房间 →", Vector2(106, 36), Color("#1d4ed8"), Color("#93c5fd"))
	_join_btn.pressed.connect(_on_join_pressed)
	join_row.add_child(_join_btn)

	# 局域网自动发现房间一键加入栏（发现房间时自动显现）
	_discovered_box = HBoxContainer.new()
	_discovered_box.add_theme_constant_override("separation", 8)
	_discovered_box.visible = false
	conn_vbox.add_child(_discovered_box)

	# 房主 IP:端口反馈横幅 + 浏览器 AI 队友演练快捷入口
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 8)
	conn_vbox.add_child(row2)

	_endpoint_banner = PanelContainer.new()
	var ep_st := StyleBoxFlat.new()
	ep_st.bg_color = Color("#1e293b")
	ep_st.border_color = Color("#f59e0b")
	ep_st.set_border_width_all(2)
	ep_st.set_corner_radius_all(6)
	ep_st.content_margin_left = 10
	ep_st.content_margin_right = 10
	ep_st.content_margin_top = 4
	ep_st.content_margin_bottom = 4
	_endpoint_banner.add_theme_stylebox_override("panel", ep_st)
	_endpoint_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row2.add_child(_endpoint_banner)

	var ep_hbox := HBoxContainer.new()
	ep_hbox.add_theme_constant_override("separation", 10)
	_endpoint_banner.add_child(ep_hbox)

	_endpoint_label = Label.new()
	_endpoint_label.text = "房主点左侧「创建房间」获取本机 IP:端口；队员点右侧蓝色框或「✎ 输入IP:端口」即可输入加入。"
	_endpoint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_endpoint_label.add_theme_font_size_override("font_size", 14)
	_endpoint_label.add_theme_color_override("font_color", Color("#fef08a"))
	ep_hbox.add_child(_endpoint_label)

	_copy_addr_btn = _make_btn("复制 IP:端口", Vector2(104, 28), Color("#334155"), Color("#fde047"))
	_copy_addr_btn.visible = false
	_copy_addr_btn.pressed.connect(func() -> void:
		if _net != null:
			DisplayServer.clipboard_set(_net.get_endpoint_display())
			_status_label.text = "已复制房间地址到剪贴板：%s（好友可在输入面板点「粘贴剪贴板」一键填入）" % _net.get_endpoint_display()
	)
	ep_hbox.add_child(_copy_addr_btn)

	_sim_2p_btn = _make_btn("2人演练(AI)", Vector2(96, 30), Color("#065f46"), Color("#6ee7b7"))
	_sim_2p_btn.pressed.connect(func() -> void: _start_sim_room(1))
	row2.add_child(_sim_2p_btn)
	_sim_3p_btn = _make_btn("3人演练", Vector2(74, 30), Color("#065f46"), Color("#6ee7b7"))
	_sim_3p_btn.pressed.connect(func() -> void: _start_sim_room(2))
	row2.add_child(_sim_3p_btn)
	_sim_4p_btn = _make_btn("4人演练", Vector2(74, 30), Color("#065f46"), Color("#6ee7b7"))
	_sim_4p_btn.pressed.connect(func() -> void: _start_sim_room(3))
	row2.add_child(_sim_4p_btn)

	_status_label = Label.new()
	_status_label.text = "状态：未加入房间（同一 Wi-Fi / 手机热点下可自动发现房间，也可点击「✎ 输入IP:端口」手动直连）"
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", Color("#94a3b8"))
	conn_vbox.add_child(_status_label)

	# 3. 队伍 4 席位实时展示栏
	_roster_box = HBoxContainer.new()
	_roster_box.add_theme_constant_override("separation", 10)
	_roster_box.custom_minimum_size = Vector2(0, 68)
	main_vbox.add_child(_roster_box)

	# 4. 12 位涌现角色 2×6 选择网格（允许重复选角）
	var role_title := Label.new()
	role_title.text = "选择你的出战角色（12 大涌现角色 · 允许与队友重复选择）"
	role_title.add_theme_font_size_override("font_size", 14)
	role_title.add_theme_color_override("font_color", Color("#cbd5e1"))
	main_vbox.add_child(role_title)

	_role_grid = GridContainer.new()
	_role_grid.columns = 6
	_role_grid.add_theme_constant_override("h_separation", 6)
	_role_grid.add_theme_constant_override("v_separation", 6)
	_role_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(_role_grid)

	_role_panels.clear()
	for i in range(_roles.size()):
		var r: Dictionary = _roles[i]
		var rid: String = str(r.get("id", ""))
		var tile := PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var wrap := Control.new()
		wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tile.add_child(wrap)

		var tex := TextureRect.new()
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var p_path: String = str(r.get("portrait_path", ""))
		if not p_path.is_empty() and ResourceLoader.exists(p_path):
			tex.texture = load(p_path)
		wrap.add_child(tex)

		var nm := Label.new()
		nm.text = str(r.get("name", rid)).split("·")[-1].strip_edges()
		nm.anchor_left = 0.0
		nm.anchor_right = 1.0
		nm.anchor_top = 1.0
		nm.anchor_bottom = 1.0
		nm.offset_top = -22.0
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.add_theme_font_size_override("font_size", 13)
		nm.add_theme_color_override("font_color", Color("#ffffff"))
		nm.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.98))
		nm.add_theme_constant_override("outline_size", 4)
		wrap.add_child(nm)

		var hit := Button.new()
		hit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hit.flat = true
		var cap_rid: String = rid
		hit.pressed.connect(func() -> void: _on_pick_role(cap_rid))
		wrap.add_child(hit)

		_role_grid.add_child(tile)
		_role_panels.append(tile)

	# 5. 底部发车栏（当前所选角色详情 + 难度 + 准备 + 开始联机）
	var bottom_bar := HBoxContainer.new()
	bottom_bar.add_theme_constant_override("separation", 12)
	main_vbox.add_child(bottom_bar)

	_selected_role_hint = Label.new()
	_selected_role_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_selected_role_hint.add_theme_font_size_override("font_size", 15)
	_selected_role_hint.add_theme_color_override("font_color", Color("#fde68a"))
	bottom_bar.add_child(_selected_role_hint)

	_diff_prev_btn = _make_btn("◀", Vector2(34, 34), Color("#1e293b"), Color("#d97706"))
	_diff_prev_btn.pressed.connect(func() -> void:
		_selected_difficulty = maxi(1, _selected_difficulty - 1)
		if _net != null and _net.is_host():
			_net.set_difficulty(_selected_difficulty)
		_refresh_lobby_state()
	)
	bottom_bar.add_child(_diff_prev_btn)

	_diff_val_lbl = Label.new()
	_diff_val_lbl.text = "难度 3"
	_diff_val_lbl.custom_minimum_size = Vector2(66, 34)
	_diff_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_diff_val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bottom_bar.add_child(_diff_val_lbl)

	_diff_next_btn = _make_btn("▶", Vector2(34, 34), Color("#1e293b"), Color("#d97706"))
	_diff_next_btn.pressed.connect(func() -> void:
		_selected_difficulty = mini(5, _selected_difficulty + 1)
		if _net != null and _net.is_host():
			_net.set_difficulty(_selected_difficulty)
		_refresh_lobby_state()
	)
	bottom_bar.add_child(_diff_next_btn)

	_ready_btn = _make_btn("准备就绪", Vector2(106, 40), Color("#0f766e"), Color("#5eead4"))
	_ready_btn.pressed.connect(_on_toggle_ready)
	bottom_bar.add_child(_ready_btn)

	_start_btn = _make_btn("开始联机爬塔 →", Vector2(156, 42), Color("#b91c1c"), Color("#fde047"))
	_start_btn.pressed.connect(_on_start_coop_pressed)
	bottom_bar.add_child(_start_btn)

	# 6. 内置全触屏大按钮「IP : 端口 数字小键盘」覆盖层
	_build_ip_keypad_overlay()


func _build_ip_keypad_overlay() -> void:
	_ip_keypad_overlay = Control.new()
	_ip_keypad_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ip_keypad_overlay.z_index = 220
	_ip_keypad_overlay.visible = false
	add_child(_ip_keypad_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.04, 0.08, 0.92)
	_ip_keypad_overlay.add_child(dim)

	var center_vbox := VBoxContainer.new()
	center_vbox.anchor_left = 0.5
	center_vbox.anchor_right = 0.5
	center_vbox.anchor_top = 0.5
	center_vbox.anchor_bottom = 0.5
	center_vbox.offset_left = -360.0
	center_vbox.offset_right = 360.0
	center_vbox.offset_top = -275.0
	center_vbox.offset_bottom = 245.0
	center_vbox.add_theme_constant_override("separation", 12)
	_ip_keypad_overlay.add_child(center_vbox)

	_keypad_title_lbl = Label.new()
	_keypad_title_lbl.text = "输入房主局域网 IP 地址与端口"
	_keypad_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_keypad_title_lbl.add_theme_font_size_override("font_size", 24)
	_keypad_title_lbl.add_theme_color_override("font_color", Color("#fef3c7"))
	center_vbox.add_child(_keypad_title_lbl)

	# 顶部双焦点显示槽（点击切换输入 IP 或 端口）
	var slot_row := HBoxContainer.new()
	slot_row.add_theme_constant_override("separation", 12)
	center_vbox.add_child(slot_row)

	_keypad_ip_slot_btn = _make_btn("房主 IP：", Vector2(440, 56), Color("#0f172a"), Color("#38bdf8"))
	_keypad_ip_slot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_keypad_ip_slot_btn.add_theme_font_size_override("font_size", 22)
	_keypad_ip_slot_btn.pressed.connect(func() -> void:
		if _keypad_target_field != "host_port":
			_keypad_target_field = "join_ip"
			_refresh_keypad_display()
	)
	slot_row.add_child(_keypad_ip_slot_btn)

	_keypad_port_slot_btn = _make_btn("端口：24789", Vector2(240, 56), Color("#0f172a"), Color("#38bdf8"))
	_keypad_port_slot_btn.add_theme_font_size_override("font_size", 22)
	_keypad_port_slot_btn.pressed.connect(func() -> void:
		if _keypad_target_field != "host_port":
			_keypad_target_field = "join_port"
		_refresh_keypad_display()
	)
	slot_row.add_child(_keypad_port_slot_btn)

	# 快捷工具排（粘贴剪贴板 / 填入本机同网段 / 默认端口 / 清空）
	var tool_row := HBoxContainer.new()
	tool_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tool_row.add_theme_constant_override("separation", 10)
	center_vbox.add_child(tool_row)

	var paste_btn := _make_btn("📋 粘贴剪贴板 IP:端口", Vector2(188, 40), Color("#1e3a8a"), Color("#93c5fd"))
	paste_btn.pressed.connect(_on_keypad_paste_clipboard)
	tool_row.add_child(paste_btn)

	var subnet_prefix: String = LanNetworkService.get_lan_subnet_prefix()
	var subnet_btn := _make_btn("⚡ 本机网段 %s" % subnet_prefix, Vector2(196, 40), Color("#065f46"), Color("#6ee7b7"))
	subnet_btn.pressed.connect(func() -> void:
		if _keypad_target_field != "host_port":
			_keypad_target_field = "join_ip"
			_keypad_ip_buf = LanNetworkService.get_lan_subnet_prefix()
			_refresh_keypad_display()
	)
	tool_row.add_child(subnet_btn)

	var def_port_btn := _make_btn("默认端口 %d" % LanNetworkService.DEFAULT_PORT, Vector2(150, 40), Color("#334155"), Color("#cbd5e1"))
	def_port_btn.pressed.connect(func() -> void:
		_keypad_port_buf = str(LanNetworkService.DEFAULT_PORT)
		_refresh_keypad_display()
	)
	tool_row.add_child(def_port_btn)

	var clr_btn := _make_btn("清空当前框", Vector2(120, 40), Color("#7f1d1d"), Color("#fca5a5"))
	clr_btn.pressed.connect(func() -> void:
		if _keypad_target_field == "join_ip":
			_keypad_ip_buf = ""
		else:
			_keypad_port_buf = ""
		_refresh_keypad_display()
	)
	tool_row.add_child(clr_btn)

	# 4×4 大号触屏数字键盘网格
	var pad_grid := GridContainer.new()
	pad_grid.columns = 4
	pad_grid.add_theme_constant_override("h_separation", 10)
	pad_grid.add_theme_constant_override("v_separation", 10)
	center_vbox.add_child(pad_grid)

	var keys: Array[Dictionary] = [
		{"label": "1", "tok": "1", "bg": "#1e293b", "bd": "#64748b"},
		{"label": "2", "tok": "2", "bg": "#1e293b", "bd": "#64748b"},
		{"label": "3", "tok": "3", "bg": "#1e293b", "bd": "#64748b"},
		{"label": "⌫ 退格", "tok": "BACK", "bg": "#7c2d12", "bd": "#fdba74"},
		{"label": "4", "tok": "4", "bg": "#1e293b", "bd": "#64748b"},
		{"label": "5", "tok": "5", "bg": "#1e293b", "bd": "#64748b"},
		{"label": "6", "tok": "6", "bg": "#1e293b", "bd": "#64748b"},
		{"label": ". 点号", "tok": ".", "bg": "#0f766e", "bd": "#5eead4"},
		{"label": "7", "tok": "7", "bg": "#1e293b", "bd": "#64748b"},
		{"label": "8", "tok": "8", "bg": "#1e293b", "bd": "#64748b"},
		{"label": "9", "tok": "9", "bg": "#1e293b", "bd": "#64748b"},
		{"label": ": 切到端口", "tok": "PORT_FOCUS", "bg": "#1d4ed8", "bd": "#93c5fd"},
		{"label": "192.168.", "tok": "192.168.", "bg": "#312e81", "bd": "#a5b4fc"},
		{"label": "0", "tok": "0", "bg": "#1e293b", "bd": "#64748b"},
		{"label": "10.", "tok": "10.", "bg": "#312e81", "bd": "#a5b4fc"},
		{"label": "172.", "tok": "172.", "bg": "#312e81", "bd": "#a5b4fc"}
	]
	for kd in keys:
		var kb := _make_btn(str(kd["label"]), Vector2(168, 56), Color(str(kd["bg"])), Color(str(kd["bd"])))
		kb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kb.add_theme_font_size_override("font_size", 22)
		var cap_tok: String = str(kd["tok"])
		kb.pressed.connect(func() -> void: keypad_press_token(cap_tok))
		pad_grid.add_child(kb)

	_keypad_hint_lbl = Label.new()
	_keypad_hint_lbl.text = "提示：输入房主屏幕上显示的局域网 IP（如 192.168.1.25）与端口（默认 24789），点击右下角即可加入！"
	_keypad_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_keypad_hint_lbl.add_theme_font_size_override("font_size", 14)
	_keypad_hint_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	center_vbox.add_child(_keypad_hint_lbl)

	# 底部左右标准操作按钮（左下取消，右下保存/立即连接加入）
	var cancel_btn := _make_btn("← 取消", Vector2(136, 48), Color("#7f1d1d"), Color("#fca5a5"))
	cancel_btn.anchor_left = 0.0
	cancel_btn.anchor_right = 0.0
	cancel_btn.anchor_top = 1.0
	cancel_btn.anchor_bottom = 1.0
	cancel_btn.offset_left = 24.0
	cancel_btn.offset_right = 160.0
	cancel_btn.offset_top = -66.0
	cancel_btn.offset_bottom = -18.0
	cancel_btn.add_theme_font_size_override("font_size", 18)
	cancel_btn.pressed.connect(func() -> void: _ip_keypad_overlay.visible = false)
	_ip_keypad_overlay.add_child(cancel_btn)

	var save_only_btn := _make_btn("保存地址", Vector2(136, 48), Color("#1e293b"), Color("#94a3b8"))
	save_only_btn.anchor_left = 1.0
	save_only_btn.anchor_right = 1.0
	save_only_btn.anchor_top = 1.0
	save_only_btn.anchor_bottom = 1.0
	save_only_btn.offset_left = -384.0
	save_only_btn.offset_right = -248.0
	save_only_btn.offset_top = -66.0
	save_only_btn.offset_bottom = -18.0
	save_only_btn.add_theme_font_size_override("font_size", 18)
	save_only_btn.pressed.connect(func() -> void:
		_commit_keypad_buffers(false)
	)
	_ip_keypad_overlay.add_child(save_only_btn)

	_keypad_connect_btn = _make_btn("确认并加入房间 →", Vector2(212, 48), Color("#059669"), Color("#fde047"))
	_keypad_connect_btn.anchor_left = 1.0
	_keypad_connect_btn.anchor_right = 1.0
	_keypad_connect_btn.anchor_top = 1.0
	_keypad_connect_btn.anchor_bottom = 1.0
	_keypad_connect_btn.offset_left = -236.0
	_keypad_connect_btn.offset_right = -24.0
	_keypad_connect_btn.offset_top = -66.0
	_keypad_connect_btn.offset_bottom = -18.0
	_keypad_connect_btn.add_theme_font_size_override("font_size", 18)
	_keypad_connect_btn.pressed.connect(func() -> void:
		_commit_keypad_buffers(true)
	)
	_ip_keypad_overlay.add_child(_keypad_connect_btn)


func open_ip_keypad(target_field: String = "join_ip") -> void:
	if _ip_keypad_overlay == null:
		return
	_keypad_target_field = target_field
	if target_field == "host_port":
		_keypad_ip_buf = LanNetworkService.get_preferred_lan_ip()
		_keypad_port_buf = _host_port_input.text.strip_edges() if _host_port_input != null else str(LanNetworkService.DEFAULT_PORT)
	else:
		_keypad_ip_buf = _join_ip_input.text.strip_edges() if _join_ip_input != null else ""
		_keypad_port_buf = _join_port_input.text.strip_edges() if _join_port_input != null else str(LanNetworkService.DEFAULT_PORT)
	if _keypad_port_buf.is_empty():
		_keypad_port_buf = str(LanNetworkService.DEFAULT_PORT)
	_ip_keypad_overlay.visible = true
	move_child(_ip_keypad_overlay, get_child_count() - 1)
	_refresh_keypad_display()


func keypad_press_token(tok: String) -> void:
	var editing_ip: bool = (_keypad_target_field == "join_ip")
	match tok:
		"BACK":
			if editing_ip:
				if not _keypad_ip_buf.is_empty():
					_keypad_ip_buf = _keypad_ip_buf.substr(0, _keypad_ip_buf.length() - 1)
			else:
				if not _keypad_port_buf.is_empty():
					_keypad_port_buf = _keypad_port_buf.substr(0, _keypad_port_buf.length() - 1)
		"PORT_FOCUS":
			if _keypad_target_field == "join_ip":
				_keypad_target_field = "join_port"
		".":
			if editing_ip and _keypad_ip_buf.count(".") < 3 and not _keypad_ip_buf.ends_with(".") and not _keypad_ip_buf.is_empty():
				_keypad_ip_buf += "."
		"192.168.", "10.", "172.":
			if _keypad_target_field != "host_port":
				_keypad_target_field = "join_ip"
				_keypad_ip_buf = tok
		_:
			if editing_ip:
				if _keypad_ip_buf.length() < 15:
					_keypad_ip_buf += tok
			else:
				if tok.is_valid_int() and _keypad_port_buf.length() < 5:
					_keypad_port_buf += tok
	_refresh_keypad_display()


func _on_keypad_paste_clipboard() -> void:
	var clip: String = DisplayServer.clipboard_get()
	var parsed: Dictionary = LanNetworkService.parse_endpoint_text(clip)
	if bool(parsed.get("ok", false)):
		if _keypad_target_field != "host_port":
			_keypad_ip_buf = str(parsed["ip"])
		_keypad_port_buf = str(parsed["port"])
		if _keypad_hint_lbl != null:
			_keypad_hint_lbl.text = "已从剪贴板识别填入：%s : %s" % [_keypad_ip_buf, _keypad_port_buf]
	else:
		if _keypad_hint_lbl != null:
			_keypad_hint_lbl.text = "剪贴板中未检测到有效 IPv4 地址（当前内容：%s）" % clip.substr(0, 32)
	_refresh_keypad_display()


func _commit_keypad_buffers(auto_action: bool) -> void:
	var clean_port: int = int(_keypad_port_buf.strip_edges())
	if clean_port < 1024 or clean_port > 65535:
		clean_port = LanNetworkService.DEFAULT_PORT
	if _keypad_target_field == "host_port":
		if _host_port_input != null:
			_host_port_input.text = str(clean_port)
		_ip_keypad_overlay.visible = false
		if auto_action:
			_on_host_pressed()
		return

	if _join_ip_input != null:
		_join_ip_input.text = _keypad_ip_buf.strip_edges()
	if _join_port_input != null:
		_join_port_input.text = str(clean_port)
	if auto_action and _keypad_ip_buf.strip_edges().is_empty():
		if _keypad_hint_lbl != null:
			_keypad_hint_lbl.text = "请先输入房主的局域网 IP 地址（例如 192.168.1.25）再点击加入！"
		return
	_ip_keypad_overlay.visible = false
	if auto_action:
		_on_join_pressed()


func _refresh_keypad_display() -> void:
	if _ip_keypad_overlay == null:
		return
	var is_host_mode: bool = (_keypad_target_field == "host_port")
	var ip_active: bool = (_keypad_target_field == "join_ip")
	var port_active: bool = (_keypad_target_field == "join_port" or _keypad_target_field == "host_port")

	if _keypad_title_lbl != null:
		_keypad_title_lbl.text = "设置开房监听端口" if is_host_mode else "输入房主局域网 IP 地址与端口"
	if _keypad_ip_slot_btn != null:
		_keypad_ip_slot_btn.visible = not is_host_mode
		var ip_disp: String = _keypad_ip_buf if not _keypad_ip_buf.is_empty() else "（未输入）"
		_keypad_ip_slot_btn.text = "房主 IP：%s%s" % [ip_disp, ("_" if ip_active else "")]
		_apply_slot_focus_style(_keypad_ip_slot_btn, ip_active)
	if _keypad_port_slot_btn != null:
		var p_disp: String = _keypad_port_buf if not _keypad_port_buf.is_empty() else "（默认24789）"
		_keypad_port_slot_btn.text = "端口：%s%s" % [p_disp, ("_" if port_active else "")]
		_apply_slot_focus_style(_keypad_port_slot_btn, port_active)
	if _keypad_connect_btn != null:
		_keypad_connect_btn.text = "确认并创建房间 →" if is_host_mode else "确认并加入房间 →"


func _apply_slot_focus_style(btn: Button, active: bool) -> void:
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#172554") if active else Color("#0f172a")
	st.border_color = Color("#fde047") if active else Color("#334155")
	st.set_border_width_all(3 if active else 2)
	st.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", st)
	btn.add_theme_stylebox_override("hover", st)
	btn.add_theme_color_override("font_color", Color("#fef08a") if active else Color("#cbd5e1"))


func _on_lan_rooms_discovered(rooms: Array[Dictionary]) -> void:
	if _discovered_box == null:
		return
	for ch in _discovered_box.get_children():
		ch.queue_free()
	var in_room: bool = (_net != null and _net.mode != LanNetworkService.Mode.NONE)
	if rooms.is_empty() or in_room:
		_discovered_box.visible = false
		return
	_discovered_box.visible = true
	var tag_lbl := Label.new()
	tag_lbl.text = "📡 发现附近房间："
	tag_lbl.add_theme_font_size_override("font_size", 14)
	tag_lbl.add_theme_color_override("font_color", Color("#4ade80"))
	_discovered_box.add_child(tag_lbl)

	for rm in rooms:
		var r_ip: String = str(rm.get("ip", ""))
		var r_port: int = int(rm.get("port", LanNetworkService.DEFAULT_PORT))
		var h_nm: String = str(rm.get("host_name", "房主"))
		var p_cnt: int = int(rm.get("players", 1))
		var p_max: int = int(rm.get("max_players", 4))
		var b_txt: String = "%s 的房间 (%s:%d · %d/%d人) 点击一键加入 →" % [h_nm, r_ip, r_port, p_cnt, p_max]
		var r_btn := _make_btn(b_txt, Vector2(320, 34), Color("#065f46"), Color("#4ade80"))
		r_btn.pressed.connect(func() -> void:
			_join_ip_input.text = r_ip
			_join_port_input.text = str(r_port)
			_on_join_pressed()
		)
		_discovered_box.add_child(r_btn)


func _on_host_pressed() -> void:
	if _net == null:
		return
	var port: int = int(_host_port_input.text.strip_edges())
	if port < 1024 or port > 65535:
		port = LanNetworkService.DEFAULT_PORT
	var res: Dictionary = _net.host_room(port, _name_input.text, _local_selected_role_id)
	if bool(res.get("ok", false)):
		_local_ready = true
		var all_ips: Array = res.get("all_ips", [])
		var extra: String = ""
		if all_ips.size() > 1:
			extra = "（备选 IP: %s）" % ", ".join(all_ips.slice(1))
		_endpoint_label.text = "房主局域网地址：%s : %d  %s" % [str(res["ip"]), int(res["port"]), extra]
		_copy_addr_btn.visible = true
	else:
		_status_label.text = str(res.get("error", "开房失败"))
	_refresh_lobby_state()


func _on_join_pressed() -> void:
	if _net == null:
		return
	var ip: String = _join_ip_input.text.strip_edges()
	if ip.is_empty():
		# 若尚未填写房主 IP，直接弹出内置全触屏 IP:端口 数字小键盘引导玩家输入！
		open_ip_keypad("join_ip")
		return
	# 支持玩家在 IP 框里直接粘入 "192.168.1.25:24789"
	if ip.contains(":"):
		var parsed: Dictionary = LanNetworkService.parse_endpoint_text(ip)
		if bool(parsed.get("ok", false)):
			ip = str(parsed["ip"])
			_join_ip_input.text = ip
			_join_port_input.text = str(parsed["port"])
	var port: int = int(_join_port_input.text.strip_edges())
	if port < 1024 or port > 65535:
		port = LanNetworkService.DEFAULT_PORT
	var res: Dictionary = _net.join_room(ip, port, _name_input.text, _local_selected_role_id)
	if not bool(res.get("ok", false)):
		_status_label.text = str(res.get("error", "连接失败"))
	_refresh_lobby_state()


func _start_sim_room(ai_cnt: int) -> void:
	if _net == null:
		return
	_net.start_local_sim_room(_name_input.text.strip_edges() if not _name_input.text.strip_edges().is_empty() else "我", ai_cnt)
	_local_ready = true
	_net.set_local_role(_local_selected_role_id)
	_endpoint_label.text = "已开启 %d 人联机演练房（本机参考局域网 IP：%s:%d）" % [1 + ai_cnt, _net.host_ip, _net.host_port]
	_copy_addr_btn.visible = true
	_refresh_lobby_state()


func _on_pick_role(rid: String) -> void:
	_local_selected_role_id = rid
	if _net != null and _net.is_connected:
		_net.set_local_role(rid)
	_refresh_lobby_state()


func _on_toggle_ready() -> void:
	_local_ready = not _local_ready
	if _net != null and _net.is_connected:
		_net.set_local_ready(_local_ready)
	_refresh_lobby_state()


func _on_start_coop_pressed() -> void:
	if _net == null or not _net.is_host() or _net.roster.size() < 2:
		return
	var run_seed: int = int(Time.get_unix_time_from_system()) % 900000 + 100000
	var payload: Dictionary = {
		"cmd": "coop_start_run",
		"roster": _net.roster.duplicate(true),
		"difficulty": _selected_difficulty,
		"seed": run_seed
	}
	_net.broadcast_message(payload, false)
	coop_run_started.emit(_net.roster.duplicate(true), _selected_difficulty, run_seed)


func _on_net_status_changed(_st: String, detail: String) -> void:
	if _status_label != null:
		_status_label.text = "状态：%s" % detail
	_refresh_lobby_state()


func _on_roster_updated(_r: Array[Dictionary]) -> void:
	if _net != null:
		_selected_difficulty = _net.difficulty_level
	_refresh_lobby_state()


func _on_net_message_received(_sender: int, msg: Dictionary) -> void:
	if str(msg.get("cmd", "")) == "coop_start_run":
		var r_arr: Array[Dictionary] = []
		var raw_r: Variant = msg.get("roster", [])
		if raw_r is Array:
			for it in raw_r:
				if it is Dictionary:
					r_arr.append((it as Dictionary).duplicate(true))
		coop_run_started.emit(r_arr, int(msg.get("difficulty", 3)), int(msg.get("seed", 20261206)))


func _refresh_lobby_state() -> void:
	var in_room: bool = (_net != null and _net.mode != LanNetworkService.Mode.NONE)
	var is_host_v: bool = (_net != null and _net.is_host())
	if _leave_room_btn != null:
		_leave_room_btn.visible = in_room
	if in_room and _discovered_box != null:
		_discovered_box.visible = false
	if _diff_val_lbl != null:
		_diff_val_lbl.text = "难度 %d" % _selected_difficulty
	if _diff_prev_btn != null:
		_diff_prev_btn.disabled = (not is_host_v) or (_selected_difficulty <= 1)
	if _diff_next_btn != null:
		_diff_next_btn.disabled = (not is_host_v) or (_selected_difficulty >= 5)

	# 刷新 4 个席位卡
	if _roster_box != null:
		for ch in _roster_box.get_children():
			ch.queue_free()
		var r_list: Array[Dictionary] = _net.roster if _net != null else []
		for seat in range(LanNetworkService.MAX_PLAYERS):
			var sp := PanelContainer.new()
			sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var st := StyleBoxFlat.new()
			st.set_corner_radius_all(6)
			st.set_border_width_all(2)
			st.content_margin_left = 10
			st.content_margin_right = 10
			st.content_margin_top = 6
			st.content_margin_bottom = 6
			if seat < r_list.size():
				var rd: Dictionary = r_list[seat]
				var r_info: Dictionary = _synergy_svc.get_role(str(rd.get("role_id", ""))) if _synergy_svc != null else {}
				var col := Color(str(r_info.get("theme_color", "#38bdf8")))
				st.bg_color = Color("#111827")
				st.border_color = col
				sp.add_theme_stylebox_override("panel", st)
				var vb := VBoxContainer.new()
				sp.add_child(vb)
				var tag: String = " [房主]" if bool(rd.get("is_host", false)) else (" [AI]" if bool(rd.get("is_ai_bot", false)) else "")
				var l1 := Label.new()
				l1.text = "%s%s" % [str(rd.get("name", "玩家")), tag]
				l1.add_theme_font_size_override("font_size", 15)
				l1.add_theme_color_override("font_color", Color("#f8fafc"))
				vb.add_child(l1)
				var l2 := Label.new()
				var ready_str: String = "✓ 已准备" if bool(rd.get("ready", false)) else "等待准备..."
				l2.text = "%s · %s" % [str(r_info.get("name", "")), ready_str]
				l2.add_theme_font_size_override("font_size", 12)
				l2.add_theme_color_override("font_color", Color("#4ade80") if bool(rd.get("ready", false)) else Color("#fbbf24"))
				vb.add_child(l2)
			else:
				st.bg_color = Color(0.06, 0.09, 0.14, 0.55)
				st.border_color = Color("#1e293b")
				sp.add_theme_stylebox_override("panel", st)
				var emp := Label.new()
				emp.text = "空席位 %d（等待局域网好友加入）" % (seat + 1)
				emp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				emp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				emp.add_theme_font_size_override("font_size", 12)
				emp.add_theme_color_override("font_color", Color("#475569"))
				sp.add_child(emp)
			_roster_box.add_child(sp)

	# 刷新 12 角色选中边框与底部代表牌提示
	for i in range(_role_panels.size()):
		var rid: String = str(_roles[i].get("id", ""))
		var col := Color(str(_roles[i].get("theme_color", "#fde047")))
		var pst := StyleBoxFlat.new()
		pst.bg_color = Color("#020617")
		if rid == _local_selected_role_id:
			pst.border_color = col.lightened(0.2)
			pst.set_border_width_all(4)
		else:
			pst.border_color = Color("#1e293b")
			pst.set_border_width_all(1)
		_role_panels[i].add_theme_stylebox_override("panel", pst)

	if _selected_role_hint != null and _synergy_svc != null:
		var sel_r: Dictionary = _synergy_svc.get_role(_local_selected_role_id)
		var sigs: PackedStringArray = PackedStringArray()
		for sc in sel_r.get("signature_cards", []):
			var cdef: CardDefinition = _card_db.get_card(str(sc)) if _card_db != null else null
			sigs.append(cdef.name if cdef != null else str(sc))
		_selected_role_hint.text = "当前角色：%s（起始：4打4防 + %s）" % [str(sel_r.get("name", "")), " + ".join(sigs)]

	var all_ready: bool = in_room and _net.roster.size() >= 2
	if all_ready:
		for rd in _net.roster:
			if not bool(rd.get("ready", false)):
				all_ready = false
				break
	if _ready_btn != null:
		_ready_btn.disabled = not in_room
		_ready_btn.text = "取消准备" if _local_ready else "准备就绪"
	if _start_btn != null:
		_start_btn.disabled = not (is_host_v and all_ready)


func _on_fullscreen_pressed() -> void:
	FullscreenHelper.toggle_fullscreen()
	_refresh_fullscreen_btn_text()


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = FullscreenHelper.get_button_text()
	var has_keypad: bool = (_ip_keypad_overlay != null and _ip_keypad_overlay.visible)
	FullscreenHelper.sync_web_button_hotspot("coop_lobby", _fullscreen_btn, visible and not has_keypad)


static func _is_tap_press(ev: InputEvent) -> bool:
	if ev is InputEventMouseButton:
		var mb: InputEventMouseButton = ev
		return mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	if ev is InputEventScreenTouch:
		var st: InputEventScreenTouch = ev
		return st.pressed
	return false


func _make_styled_line_edit(init_txt: String, placeholder: String, min_sz: Vector2, border_col: Color) -> LineEdit:
	var le := LineEdit.new()
	le.text = init_txt
	le.placeholder_text = placeholder
	le.custom_minimum_size = min_sz
	le.add_theme_font_size_override("font_size", 16)
	le.add_theme_color_override("font_color", Color("#f8fafc"))
	le.add_theme_color_override("font_placeholder_color", Color("#7dd3fc") if border_col.b > 0.7 else Color("#cbd5e1"))
	var st := StyleBoxFlat.new()
	st.bg_color = Color("#020617")
	st.border_color = border_col
	st.set_border_width_all(2)
	st.set_corner_radius_all(6)
	st.content_margin_left = 8
	st.content_margin_right = 8
	st.content_margin_top = 4
	st.content_margin_bottom = 4
	le.add_theme_stylebox_override("normal", st)
	var foc := st.duplicate()
	foc.border_color = Color("#fde047")
	foc.set_border_width_all(3)
	le.add_theme_stylebox_override("focus", foc)
	return le


func _make_btn(txt: String, min_sz: Vector2, bg_col: Color, border_col: Color) -> Button:
	var btn := Button.new()
	btn.text = txt
	btn.custom_minimum_size = min_sz
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var st := StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = border_col
	st.set_border_width_all(2)
	st.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("normal", st)
	var hov := st.duplicate()
	hov.bg_color = bg_col.lightened(0.14)
	btn.add_theme_stylebox_override("hover", hov)
	var dis := st.duplicate()
	dis.bg_color = Color("#1e293b")
	dis.border_color = Color("#334155")
	btn.add_theme_stylebox_override("disabled", dis)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	return btn
