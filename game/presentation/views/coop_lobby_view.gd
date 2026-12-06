class_name CoopLobbyView
extends Control

## Phase 8.1 局域网联机大厅（仅支持标准模式 12 角色开局，1:1 对齐《杀戮尖塔 2》2~4 人联机房）：
## - 创建房间：立即开启局域网房主监听并醒目反馈本机局域网 IP + 端口（支持一键复制）；
## - 加入房间：输入房主提供的 IP 与端口即可直连进房；
## - 浏览器端兜底：支持一键开启 2/3/4 人 AI 队友演练房，手机浏览器零门槛体验全部《杀戮尖塔 2》联机规则；
## - 房内所有玩家从 12 位涌现角色中选择角色（允许重复选角）、切换准备态，房主选定难度后发车！

signal back_to_home_requested()
signal coop_run_started(roster: Array[Dictionary], difficulty_level: int, run_seed: int)

var _card_db: CardDatabase = null
var _synergy_svc: CardSynergyService = null
var _net: LanNetworkService = null
var _roles: Array[Dictionary] = []

var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0

var _name_input: LineEdit = null
var _host_port_input: LineEdit = null
var _join_ip_input: LineEdit = null
var _join_port_input: LineEdit = null
var _host_btn: Button = null
var _join_btn: Button = null
var _sim_2p_btn: Button = null
var _sim_3p_btn: Button = null
var _sim_4p_btn: Button = null
var _copy_addr_btn: Button = null
var _leave_room_btn: Button = null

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
	_refresh_lobby_state()


func _process(delta: float) -> void:
	if not visible:
		FullscreenHelper.sync_web_button_hotspot("coop_lobby", _fullscreen_btn, false)
		return
	FullscreenHelper.sync_web_button_hotspot("coop_lobby", _fullscreen_btn, true)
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
	root_margin.add_theme_constant_override("margin_left", 18)
	root_margin.add_theme_constant_override("margin_right", 18)
	root_margin.add_theme_constant_override("margin_top", 12)
	root_margin.add_theme_constant_override("margin_bottom", 12)
	add_child(root_margin)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 10)
	root_margin.add_child(main_vbox)

	# 1. 顶部标题与返回/全屏栏
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	main_vbox.add_child(top_bar)

	var back_btn := _make_btn("← 返回首页", Vector2(106, 36), Color("#1e293b"), Color("#94a3b8"))
	back_btn.pressed.connect(func() -> void:
		if _net != null:
			_net.close_room()
		_refresh_lobby_state()
		back_to_home_requested.emit()
	)
	top_bar.add_child(back_btn)

	var title := Label.new()
	title.text = "局域网联机大厅（2~4 人标准模式 · 《杀戮尖塔 2》合作规则）"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#fef3c7"))
	top_bar.add_child(title)

	_fullscreen_btn = _make_btn("全屏", Vector2(76, 34), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.button_down.connect(_on_fullscreen_pressed)
	top_bar.add_child(_fullscreen_btn)

	# 2. 局域网 IP + 端口直连控制区
	var conn_panel := PanelContainer.new()
	var cp_st := StyleBoxFlat.new()
	cp_st.bg_color = Color("#0f172a")
	cp_st.border_color = Color("#334155")
	cp_st.set_border_width_all(1)
	cp_st.set_corner_radius_all(8)
	cp_st.content_margin_left = 12
	cp_st.content_margin_right = 12
	cp_st.content_margin_top = 8
	cp_st.content_margin_bottom = 8
	conn_panel.add_theme_stylebox_override("panel", cp_st)
	main_vbox.add_child(conn_panel)

	var conn_vbox := VBoxContainer.new()
	conn_vbox.add_theme_constant_override("separation", 8)
	conn_panel.add_child(conn_vbox)

	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 8)
	conn_vbox.add_child(row1)

	var n_lbl := Label.new()
	n_lbl.text = "昵称:"
	row1.add_child(n_lbl)
	_name_input = LineEdit.new()
	_name_input.text = "旅者"
	_name_input.custom_minimum_size = Vector2(90, 32)
	row1.add_child(_name_input)

	var hp_lbl := Label.new()
	hp_lbl.text = "  开房端口:"
	row1.add_child(hp_lbl)
	_host_port_input = LineEdit.new()
	_host_port_input.text = str(LanNetworkService.DEFAULT_PORT)
	_host_port_input.custom_minimum_size = Vector2(76, 32)
	row1.add_child(_host_port_input)

	_host_btn = _make_btn("创建房间", Vector2(100, 34), Color("#b45309"), Color("#fde047"))
	_host_btn.pressed.connect(_on_host_pressed)
	row1.add_child(_host_btn)

	var sep_lbl := Label.new()
	sep_lbl.text = "   |   房主 IP:"
	row1.add_child(sep_lbl)
	_join_ip_input = LineEdit.new()
	_join_ip_input.placeholder_text = "例如 192.168.1.25"
	_join_ip_input.custom_minimum_size = Vector2(150, 32)
	row1.add_child(_join_ip_input)

	var jp_lbl := Label.new()
	jp_lbl.text = "端口:"
	row1.add_child(jp_lbl)
	_join_port_input = LineEdit.new()
	_join_port_input.text = str(LanNetworkService.DEFAULT_PORT)
	_join_port_input.custom_minimum_size = Vector2(72, 32)
	row1.add_child(_join_port_input)

	_join_btn = _make_btn("加入房间", Vector2(96, 34), Color("#1d4ed8"), Color("#93c5fd"))
	_join_btn.pressed.connect(_on_join_pressed)
	row1.add_child(_join_btn)

	_leave_room_btn = _make_btn("解散/离开", Vector2(88, 34), Color("#7f1d1d"), Color("#fca5a5"))
	_leave_room_btn.visible = false
	_leave_room_btn.pressed.connect(func() -> void:
		if _net != null:
			_net.close_room()
		_local_ready = false
		_refresh_lobby_state()
	)
	row1.add_child(_leave_room_btn)

	# 房主 IP:端口反馈横幅 + 浏览器 AI 队友演练快捷入口
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 10)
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
	_endpoint_label.text = "点击「创建房间」获取本机局域网 IP 与端口，或输入好友的 IP + 端口加入。"
	_endpoint_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_endpoint_label.add_theme_font_size_override("font_size", 15)
	_endpoint_label.add_theme_color_override("font_color", Color("#fef08a"))
	ep_hbox.add_child(_endpoint_label)

	_copy_addr_btn = _make_btn("复制 IP:端口", Vector2(104, 28), Color("#334155"), Color("#fde047"))
	_copy_addr_btn.visible = false
	_copy_addr_btn.pressed.connect(func() -> void:
		if _net != null:
			DisplayServer.clipboard_set(_net.get_endpoint_display())
			_status_label.text = "已复制房间地址到剪贴板：%s" % _net.get_endpoint_display()
	)
	ep_hbox.add_child(_copy_addr_btn)

	# 快捷演练按钮（手机浏览器/单机立即可测 2/3/4 人全套《杀戮尖塔 2》联机规则）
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
	_status_label.text = "状态：未加入房间（支持 2~4 人标准模式合作爬塔，允许重复选择角色）"
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", Color("#94a3b8"))
	conn_vbox.add_child(_status_label)

	# 3. 队伍 4 席位实时展示栏
	_roster_box = HBoxContainer.new()
	_roster_box.add_theme_constant_override("separation", 10)
	_roster_box.custom_minimum_size = Vector2(0, 74)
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
	FullscreenHelper.sync_web_button_hotspot("coop_lobby", _fullscreen_btn, visible)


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
