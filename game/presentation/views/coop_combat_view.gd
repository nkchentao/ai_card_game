class_name CoopCombatView
extends Control

## Phase 8.1 《杀戮尖塔 2》1:1 局域网联机合作全流程视图：
## 完整集成：
## 1. 共享地图投票选路 + 多人彩色画笔涂鸦（CoopMapDrawLayer）；
## 2. 2~4 人同步出牌战场（独立手牌/能量/星星/奥斯提/充能球 + 同屏队友血条/格挡/能量/就绪勾标 + 指向队友支援 + 快捷 Ping + 查看队友卡组）；
## 3. 战后 1 HP 自动复活播报 + 各自独立 5 选 1 奖励（含全 5 职业 + 20 张联机专属协作卡，严禁先古牌）；
## 4. 营火休息处（自回 30% / 锻造升级 / 联机专属 Mend 治疗指定队友 30% 最大生命）；
## 5. 遗迹宝箱（N 份奖励点选 + 多人抢同一宝物触发【石头剪刀布】实时决胜）；
## 6. 神秘商店（各自独立金币与购买/删牌，互不锁死）。

signal exit_coop_requested()

class _MapDrawCanvas extends Control:
	var strokes: Array[Dictionary] = [] # [{color: Color, points: Array[Vector2], seat: int}]
	var active_drawing: bool = false
	var draw_enabled: bool = false
	var my_color: Color = Color("#fde047")
	var my_seat: int = 0
	var _cur_points: Array[Vector2] = []
	signal stroke_finished(stroke: Dictionary)

	func _gui_input(event: InputEvent) -> void:
		if not draw_enabled:
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				active_drawing = true
				_cur_points = [event.position]
				queue_redraw()
			elif active_drawing:
				active_drawing = false
				if _cur_points.size() >= 2:
					var st: Dictionary = {"color": my_color.to_html(), "points": _cur_points.duplicate(), "seat": my_seat}
					strokes.append(st)
					stroke_finished.emit(st)
				_cur_points.clear()
				queue_redraw()
		elif event is InputEventMouseMotion and active_drawing:
			if _cur_points.is_empty() or _cur_points[-1].distance_to(event.position) >= 6.0:
				_cur_points.append(event.position)
				queue_redraw()

	func _draw() -> void:
		for st in strokes:
			var col := Color(str(st.get("color", "#fde047")))
			var pts: Array = st.get("points", [])
			for i in range(pts.size() - 1):
				draw_line(pts[i], pts[i + 1], col, 3.5, true)
		for i in range(_cur_points.size() - 1):
			draw_line(_cur_points[i], _cur_points[i + 1], my_color, 3.5, true)


var _card_db: CardDatabase = null
var _enemy_db: EnemyDatabase = null
var _synergy_svc: CardSynergyService = null
var _net: LanNetworkService = null
var _ctrl: CoopCombatController = null

var _run_seed: int = 20261206
var _difficulty: int = 3
var _act_idx: int = 0
var _act_id: String = "overgrowth"
var _act_graph: Dictionary = {}
var _visited_nodes: Array[int] = []
var _last_cleared_node: int = -1
var _active_node_id: int = -1

# 全队持久数据：[{peer_id, seat_idx, name, role_id, theme_color, is_ai_bot, deck_ids, hp, max_hp, gold, bonuses}]
var _party: Array[Dictionary] = []
var _local_seat: int = 0

# 联机子界面状态：map | combat | reward | rest | treasure | shop | gameover
var _sub_mode: String = "map"
var _map_votes: Dictionary = {}        # seat_idx -> node_id
var _rest_done_seats: Dictionary = {}  # seat_idx -> true
var _shop_done_seats: Dictionary = {}  # seat_idx -> true
var _treasure_rewards: Array[Dictionary] = []
var _treasure_picks: Dictionary = {}   # seat_idx -> reward_idx
var _rps_contestants: Array[int] = []
var _rps_target_reward_idx: int = -1
var _rps_moves: Dictionary = {}        # seat_idx -> rock|paper|scissors
var _treasure_assigned: Dictionary = {}

# UI 节点
var _fullscreen_btn: Button = null
var _fs_poll_accum: float = 0.0
var _top_title_lbl: Label = null
var _ping_toast_lbl: Label = null
var _teammates_bar: HBoxContainer = null

var _map_panel: Control = null
var _map_nodes_box: HBoxContainer = null
var _map_draw_canvas: _MapDrawCanvas = null
var _draw_toggle_btn: Button = null
var _map_status_lbl: Label = null

var _combat_panel: Control = null
var _allies_stage_box: HBoxContainer = null
var _enemies_stage_box: HBoxContainer = null
var _hand_box: HBoxContainer = null
var _combat_info_lbl: Label = null
var _energy_lbl: Label = null
var _end_turn_btn: Button = null
var _selected_hand_uid: int = -1
var _selected_enemy_idx: int = 0
var _selected_ally_idx: int = -1

var _overlay_panel: PanelContainer = null
var _overlay_title: Label = null
var _overlay_body: VBoxContainer = null
var _inspect_deck_overlay: PanelContainer = null
var _inspect_deck_lbl: Label = null


func setup(card_db: CardDatabase, enemy_db: EnemyDatabase, synergy_svc: CardSynergyService, net_svc: LanNetworkService) -> void:
	_card_db = card_db
	_enemy_db = enemy_db
	_synergy_svc = synergy_svc
	_net = net_svc
	_ctrl = CoopCombatController.new(_card_db, _enemy_db)
	_build_ui()
	if _net != null:
		_net.message_received.connect(_on_net_message)


func _process(delta: float) -> void:
	if not visible:
		FullscreenHelper.sync_web_button_hotspot("coop_combat", _fullscreen_btn, false)
		return
	FullscreenHelper.sync_web_button_hotspot("coop_combat", _fullscreen_btn, true)
	_fs_poll_accum += delta
	if _fs_poll_accum >= 0.20:
		_fs_poll_accum = 0.0
		_refresh_fullscreen_btn_text()


func start_coop_run(roster: Array[Dictionary], difficulty_level: int, run_seed: int) -> void:
	_difficulty = clampi(difficulty_level, 1, 5)
	_run_seed = run_seed
	_act_idx = 0
	_act_id = "overgrowth"
	_party.clear()
	_local_seat = _net.get_local_seat_index() if _net != null else 0

	for i in range(roster.size()):
		var rd: Dictionary = roster[i]
		var rid: String = str(rd.get("role_id", "cinder_breaker"))
		var r_info: Dictionary = _synergy_svc.get_role(rid) if _synergy_svc != null else {}
		var starter: Array[String] = _synergy_svc.get_role_starter_deck(rid) if _synergy_svc != null else ["strike", "strike", "strike", "strike", "defend", "defend", "defend", "defend", "bash", "shrug_it_off"]
		_party.append({
			"peer_id": int(rd.get("peer_id", i + 1)),
			"seat_idx": i,
			"name": str(rd.get("name", "玩家 %d" % (i + 1))),
			"role_id": rid,
			"theme_color": str(r_info.get("theme_color", "#38bdf8")),
			"is_ai_bot": bool(rd.get("is_ai_bot", false)),
			"deck_ids": starter,
			"hp": 80,
			"max_hp": 80,
			"gold": RunMapService.STARTING_GOLD,
			"bonuses": {"max_energy": 3, "start_strength": 0, "start_dexterity": 0, "bonus_draw": 0}
		})

	if _map_draw_canvas != null and _local_seat < _party.size():
		_map_draw_canvas.my_seat = _local_seat
		_map_draw_canvas.my_color = Color(str(_party[_local_seat]["theme_color"]))
		_map_draw_canvas.strokes.clear()

	_init_act_map("overgrowth")
	_open_map_phase()


func _init_act_map(act_id: String) -> void:
	_act_id = act_id
	_act_graph = RunMapService.generate_act_graph(act_id, _enemy_db, _run_seed + _act_idx * 313)
	_visited_nodes.clear()
	_last_cleared_node = -1
	_active_node_id = -1


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#060a13")
	add_child(bg)

	var main_vbox := VBoxContainer.new()
	main_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main_vbox.add_theme_constant_override("separation", 6)
	add_child(main_vbox)

	# 1. 顶部联机全局栏（幕数 + 队友速览 + Ping 快捷键 + 全屏 + 退出）
	var top_bar := HBoxContainer.new()
	top_bar.custom_minimum_size = Vector2(0, 44)
	top_bar.add_theme_constant_override("separation", 8)
	main_vbox.add_child(top_bar)

	var exit_btn := _make_btn("← 退出联机", Vector2(96, 34), Color("#7f1d1d"), Color("#fca5a5"))
	exit_btn.pressed.connect(func() -> void:
		if _net != null:
			_net.close_room()
		exit_coop_requested.emit()
	)
	top_bar.add_child(exit_btn)

	_top_title_lbl = Label.new()
	_top_title_lbl.text = "联机爬塔 · 第 1 幕"
	_top_title_lbl.add_theme_font_size_override("font_size", 16)
	_top_title_lbl.add_theme_color_override("font_color", Color("#fef08a"))
	top_bar.add_child(_top_title_lbl)

	_teammates_bar = HBoxContainer.new()
	_teammates_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_teammates_bar.add_theme_constant_override("separation", 6)
	top_bar.add_child(_teammates_bar)

	for ping_txt in ["集火!", "堆防!", "救命!", "等等"]:
		var pb := _make_btn(ping_txt, Vector2(54, 30), Color("#1e293b"), Color("#fbbf24"))
		pb.add_theme_font_size_override("font_size", 12)
		var cap_p: String = ping_txt
		pb.pressed.connect(func() -> void: _send_ping(cap_p))
		top_bar.add_child(pb)

	_fullscreen_btn = _make_btn("全屏", Vector2(68, 32), Color("#1e293b"), Color("#94a3b8"))
	_fullscreen_btn.button_down.connect(func() -> void:
		FullscreenHelper.toggle_fullscreen()
		_refresh_fullscreen_btn_text()
	)
	top_bar.add_child(_fullscreen_btn)

	_ping_toast_lbl = Label.new()
	_ping_toast_lbl.text = ""
	_ping_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ping_toast_lbl.add_theme_font_size_override("font_size", 14)
	_ping_toast_lbl.add_theme_color_override("font_color", Color("#fde047"))
	main_vbox.add_child(_ping_toast_lbl)

	# 2. 中央内容容器（在 地图投票 / 联机战场 / 营火宝箱商店浮层 间切换）
	var stage_holder := Control.new()
	stage_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(stage_holder)

	# --- 2A. 共享地图投票 + 画线涂鸦面板 ---
	_map_panel = Control.new()
	_map_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_holder.add_child(_map_panel)

	var map_vb := VBoxContainer.new()
	map_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map_vb.add_theme_constant_override("separation", 10)
	_map_panel.add_child(map_vb)

	var map_tools := HBoxContainer.new()
	map_tools.alignment = BoxContainer.ALIGNMENT_CENTER
	map_tools.add_theme_constant_override("separation", 12)
	map_vb.add_child(map_tools)

	_map_status_lbl = Label.new()
	_map_status_lbl.text = "共享地图投票：点击下方可达节点投票（平票随机裁决）"
	_map_status_lbl.add_theme_font_size_override("font_size", 16)
	_map_status_lbl.add_theme_color_override("font_color", Color("#bae6fd"))
	map_tools.add_child(_map_status_lbl)

	_draw_toggle_btn = _make_btn("画笔：关", Vector2(96, 32), Color("#1e293b"), Color("#38bdf8"))
	_draw_toggle_btn.pressed.connect(func() -> void:
		_map_draw_canvas.draw_enabled = not _map_draw_canvas.draw_enabled
		_map_draw_canvas.mouse_filter = Control.MOUSE_FILTER_STOP if _map_draw_canvas.draw_enabled else Control.MOUSE_FILTER_IGNORE
		_draw_toggle_btn.text = "画笔：开(涂鸦)" if _map_draw_canvas.draw_enabled else "画笔：关"
	)
	map_tools.add_child(_draw_toggle_btn)

	var clear_draw_btn := _make_btn("清除画线", Vector2(88, 32), Color("#334155"), Color("#94a3b8"))
	clear_draw_btn.pressed.connect(func() -> void:
		_map_draw_canvas.strokes.clear()
		_map_draw_canvas.queue_redraw()
		if _net != null:
			_net.broadcast_message({"cmd": "coop_map_clear_draw"})
	)
	map_tools.add_child(clear_draw_btn)

	var map_area := Control.new()
	map_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_vb.add_child(map_area)

	_map_nodes_box = HBoxContainer.new()
	_map_nodes_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map_nodes_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_map_nodes_box.add_theme_constant_override("separation", 16)
	map_area.add_child(_map_nodes_box)

	_map_draw_canvas = _MapDrawCanvas.new()
	_map_draw_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map_draw_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_draw_canvas.stroke_finished.connect(func(st: Dictionary) -> void:
		if _net != null:
			var ser_pts: Array = []
			for p in st.get("points", []):
				ser_pts.append([p.x, p.y])
			_net.broadcast_message({"cmd": "coop_map_draw", "color": st["color"], "seat": st["seat"], "points": ser_pts})
	)
	map_area.add_child(_map_draw_canvas)

	# --- 2B. 2~4 人同步出牌战场面板 ---
	_combat_panel = VBoxContainer.new()
	_combat_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_combat_panel.visible = false
	_combat_panel.add_theme_constant_override("separation", 8)
	stage_holder.add_child(_combat_panel)

	var arena_row := HBoxContainer.new()
	arena_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena_row.add_theme_constant_override("separation", 14)
	_combat_panel.add_child(arena_row)

	_allies_stage_box = HBoxContainer.new()
	_allies_stage_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_allies_stage_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_allies_stage_box.add_theme_constant_override("separation", 10)
	arena_row.add_child(_allies_stage_box)

	_enemies_stage_box = HBoxContainer.new()
	_enemies_stage_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_enemies_stage_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_enemies_stage_box.add_theme_constant_override("separation", 12)
	arena_row.add_child(_enemies_stage_box)

	var ctrl_bar := HBoxContainer.new()
	ctrl_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	ctrl_bar.add_theme_constant_override("separation", 16)
	_combat_panel.add_child(ctrl_bar)

	_energy_lbl = Label.new()
	_energy_lbl.text = "⚡ 3/3"
	_energy_lbl.add_theme_font_size_override("font_size", 20)
	_energy_lbl.add_theme_color_override("font_color", Color("#fde047"))
	ctrl_bar.add_child(_energy_lbl)

	_combat_info_lbl = Label.new()
	_combat_info_lbl.text = "同步出牌阶段：单击手牌选中，再点击目标敌人或队友即可释放"
	_combat_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_combat_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combat_info_lbl.add_theme_font_size_override("font_size", 14)
	_combat_info_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
	ctrl_bar.add_child(_combat_info_lbl)

	_end_turn_btn = _make_btn("结束回合 (0/2)", Vector2(168, 42), Color("#b45309"), Color("#fde047"))
	_end_turn_btn.pressed.connect(_on_toggle_end_turn)
	ctrl_bar.add_child(_end_turn_btn)

	var hand_scroll := ScrollContainer.new()
	hand_scroll.custom_minimum_size = Vector2(0, 210)
	_combat_panel.add_child(hand_scroll)

	_hand_box = HBoxContainer.new()
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_hand_box.add_theme_constant_override("separation", 8)
	hand_scroll.add_child(_hand_box)

	# --- 2C. 联机通用房间浮层（战后奖励 / 营火 Mend / 宝箱石头剪刀布 / 独立商店 / 结算） ---
	_overlay_panel = PanelContainer.new()
	_overlay_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay_panel.visible = false
	var ost := StyleBoxFlat.new()
	ost.bg_color = Color(0.05, 0.08, 0.14, 0.96)
	ost.border_color = Color("#f59e0b")
	ost.set_border_width_all(2)
	ost.content_margin_left = 20
	ost.content_margin_right = 20
	ost.content_margin_top = 16
	ost.content_margin_bottom = 16
	_overlay_panel.add_theme_stylebox_override("panel", ost)
	stage_holder.add_child(_overlay_panel)

	var ov_vb := VBoxContainer.new()
	ov_vb.add_theme_constant_override("separation", 12)
	_overlay_panel.add_child(ov_vb)

	_overlay_title = Label.new()
	_overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_title.add_theme_font_size_override("font_size", 24)
	_overlay_title.add_theme_color_override("font_color", Color("#fef08a"))
	ov_vb.add_child(_overlay_title)

	_overlay_body = VBoxContainer.new()
	_overlay_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_overlay_body.add_theme_constant_override("separation", 10)
	ov_vb.add_child(_overlay_body)

	# --- 2D. 查看队友完整主卡组弹窗 ---
	_inspect_deck_overlay = PanelContainer.new()
	_inspect_deck_overlay.anchor_left = 0.15
	_inspect_deck_overlay.anchor_right = 0.85
	_inspect_deck_overlay.anchor_top = 0.15
	_inspect_deck_overlay.anchor_bottom = 0.85
	_inspect_deck_overlay.visible = false
	_inspect_deck_overlay.z_index = 60
	_inspect_deck_overlay.add_theme_stylebox_override("panel", ost.duplicate())
	add_child(_inspect_deck_overlay)

	var id_vb := VBoxContainer.new()
	_inspect_deck_overlay.add_child(id_vb)
	_inspect_deck_lbl = Label.new()
	_inspect_deck_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inspect_deck_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	id_vb.add_child(_inspect_deck_lbl)
	var id_close := _make_btn("关闭卡组预览", Vector2(120, 36), Color("#334155"), Color("#94a3b8"))
	id_close.pressed.connect(func() -> void: _inspect_deck_overlay.visible = false)
	id_vb.add_child(id_close)


func _open_map_phase() -> void:
	_sub_mode = "map"
	_map_votes.clear()
	_map_panel.visible = true
	_combat_panel.visible = false
	_overlay_panel.visible = false
	_refresh_top_teammates_bar()
	_render_map_vote_choices()


func _get_reachable_node_ids() -> Array[int]:
	var out: Array[int] = []
	var nodes: Array = _act_graph.get("nodes", [])
	if _last_cleared_node == -1:
		for sid in _act_graph.get("start_ids", []):
			out.append(int(sid))
	elif _last_cleared_node >= 0 and _last_cleared_node < nodes.size():
		for nid in (nodes[_last_cleared_node] as Dictionary).get("next_ids", []):
			out.append(int(nid))
	return out


func _render_map_vote_choices() -> void:
	for ch in _map_nodes_box.get_children():
		ch.queue_free()
	var reachable: Array[int] = _get_reachable_node_ids()
	var nodes: Array = _act_graph.get("nodes", [])
	var act_name: String = "第 %d 幕" % (_act_idx + 1)
	_top_title_lbl.text = "联机爬塔 · %s（%d 人小队）" % [act_name, _party.size()]

	if reachable.is_empty():
		_advance_to_next_act()
		return

	for nid in reachable:
		if nid < 0 or nid >= nodes.size():
			continue
		var nd: Dictionary = nodes[nid]
		var kind: String = str(nd.get("kind", "combat"))
		var tier: String = str(nd.get("tier", "normal"))
		var label_map: Dictionary = {
			"combat": "⚔ 普通战斗" if tier == "normal" else ("💀 精英战斗" if tier == "elite" else "👑 守关 Boss"),
			"rest": "🔥 营火休息处(含Mend)",
			"shop": "💰 神秘商店(独立钱包)",
			"treasure": "🎁 遗迹宝箱(石头剪刀布)"
		}
		var voters: PackedStringArray = PackedStringArray()
		for sk in _map_votes.keys():
			if int(_map_votes[sk]) == nid and int(sk) < _party.size():
				voters.append(str(_party[int(sk)]["name"]))

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(200, 150)
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#111827")
		st.border_color = Color("#f59e0b") if not voters.is_empty() else Color("#475569")
		st.set_border_width_all(3 if not voters.is_empty() else 2)
		st.set_corner_radius_all(10)
		st.content_margin_left = 12
		st.content_margin_right = 12
		st.content_margin_top = 12
		st.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", st)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 8)
		card.add_child(vb)

		var tl := Label.new()
		tl.text = "%s\n第 %d 层" % [str(label_map.get(kind, kind)), int(nd.get("floor", nd.get("col", 0))) + 1]
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 16)
		vb.add_child(tl)

		var vl := Label.new()
		vl.text = ("票数 %d：%s" % [voters.size(), ", ".join(voters)]) if not voters.is_empty() else "暂无投票"
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vl.add_theme_font_size_override("font_size", 12)
		vl.add_theme_color_override("font_color", Color("#4ade80") if not voters.is_empty() else Color("#64748b"))
		vb.add_child(vl)

		var btn := _make_btn("投此路线", Vector2(120, 34), Color("#1d4ed8"), Color("#93c5fd"))
		var cap_nid: int = nid
		btn.pressed.connect(func() -> void: _cast_map_vote(cap_nid))
		vb.add_child(btn)
		_map_nodes_box.add_child(card)


func _cast_map_vote(node_id: int) -> void:
	if _net != null and not _net.is_host():
		_net.send_to_host({"cmd": "coop_map_vote", "seat": _local_seat, "node_id": node_id})
		return
	_host_record_map_vote(_local_seat, node_id)


func _host_record_map_vote(seat: int, node_id: int) -> void:
	_map_votes[seat] = node_id
	var reachable: Array[int] = _get_reachable_node_ids()
	# 自动补齐 AI 演练队友投票（若有）
	for i in range(_party.size()):
		if bool(_party[i]["is_ai_bot"]) and not _map_votes.has(i) and not reachable.is_empty():
			var pick_idx: int = (_run_seed + _visited_nodes.size() + i) % reachable.size()
			_map_votes[i] = reachable[pick_idx]

	if _net != null and _net.is_host():
		_net.broadcast_message({"cmd": "coop_map_votes_sync", "votes": _map_votes.duplicate(true)})
	_render_map_vote_choices()

	if _map_votes.size() >= _party.size():
		var res: Dictionary = CoopRunRules.resolve_map_votes(_map_votes, reachable, _run_seed + _visited_nodes.size() * 97)
		var chosen: int = int(res.get("chosen_node_id", -1))
		if chosen >= 0:
			var note: String = "平票随机选定节点 #%d" % chosen if bool(res.get("was_tie", false)) else "全员投票通过节点 #%d" % chosen
			_ping_toast_lbl.text = note
			if _net != null and _net.is_host():
				_net.broadcast_message({"cmd": "coop_enter_node", "node_id": chosen, "note": note})
			_enter_map_node(chosen)


func _enter_map_node(node_id: int) -> void:
	_active_node_id = node_id
	var nodes: Array = _act_graph.get("nodes", [])
	if node_id < 0 or node_id >= nodes.size():
		return
	var nd: Dictionary = nodes[node_id]
	var kind: String = str(nd.get("kind", "combat"))
	match kind:
		"combat":
			_start_coop_battle_node(nd)
		"rest":
			_open_rest_site_phase()
		"treasure":
			_open_treasure_phase()
		"shop":
			_open_shop_phase()
		_:
			_finish_current_node()


func _start_coop_battle_node(nd: Dictionary) -> void:
	_sub_mode = "combat"
	_map_panel.visible = false
	_overlay_panel.visible = false
	_combat_panel.visible = true
	_selected_hand_uid = -1
	_selected_enemy_idx = 0
	_selected_ally_idx = -1

	var e_ids: Array[String] = []
	for eid in nd.get("enemy_ids", ["seapunk"]):
		e_ids.append(str(eid))
	var is_boss: bool = (str(nd.get("tier", "")) == "boss")
	_ctrl.start_coop_combat(_party, e_ids, _run_seed + _active_node_id * 173, _difficulty, _act_idx, is_boss)
	_refresh_combat_ui()


func _refresh_combat_ui() -> void:
	_refresh_top_teammates_bar()
	if _ctrl == null or _ctrl.state == null:
		return

	# 1. 渲染全体队员战场状态卡（本地玩家 + 队友；选中 ally 指向牌时高亮存活队友！）
	for ch in _allies_stage_box.get_children():
		ch.queue_free()
	var sel_card: CardInstance = _get_local_selected_card()
	var need_ally: bool = (sel_card != null and sel_card.definition.target == "ally")

	for i in range(_ctrl.state.players.size()):
		var ps: CoopPlayerState = _ctrl.state.players[i]
		var u: UnitState = ps.get_unit()
		var pcard := PanelContainer.new()
		pcard.custom_minimum_size = Vector2(148, 198)
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#0f172a") if ps.is_alive() else Color("#1c1917")
		var is_ally_pickable: bool = need_ally and i != _local_seat and ps.is_alive()
		st.border_color = Color("#fde047") if is_ally_pickable else Color(ps.theme_color)
		st.set_border_width_all(4 if is_ally_pickable or i == _local_seat else 2)
		st.set_corner_radius_all(8)
		st.content_margin_left = 8
		st.content_margin_right = 8
		st.content_margin_top = 8
		st.content_margin_bottom = 8
		pcard.add_theme_stylebox_override("panel", st)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		pcard.add_child(vb)

		var nm := Label.new()
		var tag: String = " (我)" if i == _local_seat else ""
		nm.text = "%s%s" % [ps.player_name, tag]
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.add_theme_font_size_override("font_size", 14)
		vb.add_child(nm)

		var status_line := Label.new()
		if ps.is_downed:
			status_line.text = "☠ 阵亡倒地\n(获胜后1血复活)"
			status_line.add_theme_color_override("font_color", Color("#f87171"))
		else:
			var extra_res: String = ""
			if ps.ctrl.state.star_ui_unlocked:
				extra_res += " ★%d" % ps.ctrl.state.stars
			if ps.ctrl.state.osty_summoned:
				extra_res += " 🦴%d" % ps.ctrl.state.osty_hp
			if ps.ctrl.state.orb_ui_unlocked:
				extra_res += " ◉%d/%d" % [ps.ctrl.state.orbs.size(), ps.ctrl.state.orb_slots]
			var rdy: String = " ✓已结束" if ps.turn_ended else ""
			status_line.text = "♥ %d/%d  🛡 %d\n⚡ %d/%d  🃏%d%s%s" % [
				u.hp, u.max_hp, u.block, ps.ctrl.state.energy, ps.ctrl.state.max_energy, ps.ctrl.state.hand.size(), extra_res, rdy
			]
			status_line.add_theme_color_override("font_color", Color("#e2e8f0"))
		status_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status_line.add_theme_font_size_override("font_size", 12)
		vb.add_child(status_line)

		if is_ally_pickable:
			var cast_ally_btn := _make_btn("支援该队友", Vector2(110, 30), Color("#047857"), Color("#fde047"))
			var cap_ally: int = i
			cast_ally_btn.pressed.connect(func() -> void: _trigger_play_selected_card(0, cap_ally))
			vb.add_child(cast_ally_btn)
		else:
			var deck_btn := _make_btn("查看卡组", Vector2(96, 26), Color("#1e293b"), Color("#64748b"))
			deck_btn.add_theme_font_size_override("font_size", 11)
			var cap_pi: int = i
			deck_btn.pressed.connect(func() -> void: _show_teammate_deck(cap_pi))
			vb.add_child(deck_btn)

		_allies_stage_box.add_child(pcard)

	# 2. 渲染共享敌人（展示官方联机人数缩放后的 HP/护甲/防御层数/意图）
	for ch in _enemies_stage_box.get_children():
		ch.queue_free()
	var need_enemy: bool = (sel_card != null and sel_card.definition.target == "enemy")
	for ei in range(_ctrl.state.enemies.size()):
		var eu: UnitState = _ctrl.state.enemies[ei]
		if not eu.is_still_in_fight():
			continue
		var ecard := PanelContainer.new()
		ecard.custom_minimum_size = Vector2(182, 198)
		var est := StyleBoxFlat.new()
		est.bg_color = Color("#1f1016")
		est.border_color = Color("#ef4444") if need_enemy else Color("#7f1d1d")
		est.set_border_width_all(3 if need_enemy else 2)
		est.set_corner_radius_all(8)
		est.content_margin_left = 8
		est.content_margin_right = 8
		est.content_margin_top = 8
		est.content_margin_bottom = 8
		ecard.add_theme_stylebox_override("panel", est)

		var evb := VBoxContainer.new()
		evb.add_theme_constant_override("separation", 5)
		ecard.add_child(evb)

		var enm := Label.new()
		enm.text = eu.name
		enm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		enm.add_theme_font_size_override("font_size", 15)
		enm.add_theme_color_override("font_color", Color("#fecaca"))
		evb.add_child(enm)

		var intent_name: String = str(eu.current_intent.get("name", "蓄力"))
		var ehp := Label.new()
		ehp.text = "♥ %d/%d  🛡 %d\n意图(全员)：%s" % [eu.hp, eu.max_hp, eu.block, intent_name]
		ehp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ehp.add_theme_font_size_override("font_size", 12)
		evb.add_child(ehp)

		var st_parts: PackedStringArray = PackedStringArray()
		for sk in eu.statuses.keys():
			if int(eu.statuses[sk]) != 0:
				st_parts.append("%s:%d" % [str(sk), int(eu.statuses[sk])])
		if not st_parts.is_empty():
			var sl := Label.new()
			sl.text = " ".join(st_parts)
			sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sl.add_theme_font_size_override("font_size", 11)
			sl.add_theme_color_override("font_color", Color("#fde68a"))
			evb.add_child(sl)

		var atk_btn := _make_btn("攻击此目标" if need_enemy else "选定目标", Vector2(120, 30), Color("#b91c1c"), Color("#fca5a5"))
		var cap_ei: int = ei
		atk_btn.pressed.connect(func() -> void:
			_selected_enemy_idx = cap_ei
			if _selected_hand_uid != -1:
				_trigger_play_selected_card(cap_ei, -1)
		)
		evb.add_child(atk_btn)
		_enemies_stage_box.add_child(ecard)

	# 3. 渲染本地玩家手牌与能量、同步结束回合计数
	for ch in _hand_box.get_children():
		ch.queue_free()
	var my_ps: CoopPlayerState = _ctrl.state.players[_local_seat] if _local_seat < _ctrl.state.players.size() else null
	if my_ps != null:
		_energy_lbl.text = "⚡ %d/%d" % [my_ps.ctrl.state.energy, my_ps.ctrl.state.max_energy]
		var ended_cnt: int = 0
		var living_cnt: int = 0
		for p in _ctrl.state.players:
			if p.is_alive():
				living_cnt += 1
				if p.turn_ended:
					ended_cnt += 1
		if my_ps.is_downed:
			_end_turn_btn.disabled = true
			_end_turn_btn.text = "已阵亡(等待队友)"
		else:
			_end_turn_btn.disabled = false
			_end_turn_btn.text = ("取消结束 (%d/%d)" if my_ps.turn_ended else "结束回合 (%d/%d)") % [ended_cnt, living_cnt]

		for hc in my_ps.ctrl.state.hand:
			var playable: bool = _ctrl.can_player_play_card(_local_seat, hc.uid)
			var is_sel: bool = (hc.uid == _selected_hand_uid)
			var c_btn := _make_btn(
				"[%d费] %s%s\n%s" % [_ctrl.get_card_effective_cost_for_player(_local_seat, hc), hc.definition.name, ("+" if hc.upgraded else ""), hc.definition.get_description_template(hc.upgraded)],
				Vector2(158, 176),
				Color("#1e3a8a") if is_sel else (Color("#1e293b") if playable else Color("#0f172a")),
				Color("#fde047") if is_sel else (Color("#38bdf8") if playable else Color("#334155"))
			)
			c_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			c_btn.add_theme_font_size_override("font_size", 12)
			c_btn.disabled = not playable
			var cap_uid: int = hc.uid
			var cap_tgt: String = hc.definition.target
			c_btn.pressed.connect(func() -> void:
				if cap_tgt in ["self", "all_enemies", "random_enemy", "all_allies"]:
					_selected_hand_uid = cap_uid
					_trigger_play_selected_card(_selected_enemy_idx, -1)
				else:
					_selected_hand_uid = cap_uid
					_combat_info_lbl.text = "请点击要支援的存活队友！" if cap_tgt == "ally" else "请点击要攻击的敌人！"
					_refresh_combat_ui()
			)
			_hand_box.add_child(c_btn)


func _get_local_selected_card() -> CardInstance:
	if _ctrl == null or _ctrl.state == null or _local_seat >= _ctrl.state.players.size():
		return null
	for hc in _ctrl.state.players[_local_seat].ctrl.state.hand:
		if hc.uid == _selected_hand_uid:
			return hc
	return null


func _trigger_play_selected_card(enemy_idx: int, ally_idx: int) -> void:
	if _selected_hand_uid == -1:
		return
	var uid_to_play: int = _selected_hand_uid
	_selected_hand_uid = -1
	if _net != null and not _net.is_host():
		_net.send_to_host({"cmd": "coop_play_card", "seat": _local_seat, "uid": uid_to_play, "enemy_idx": enemy_idx, "ally_idx": ally_idx})
		return
	_host_execute_play_card(_local_seat, uid_to_play, enemy_idx, ally_idx)


func _host_execute_play_card(seat: int, uid: int, enemy_idx: int, ally_idx: int) -> void:
	_ctrl.play_card(seat, uid, enemy_idx, ally_idx)
	_broadcast_combat_state()
	_check_post_combat_transition()


func _on_toggle_end_turn() -> void:
	if _ctrl == null or _ctrl.state == null or _local_seat >= _ctrl.state.players.size():
		return
	var next_ended: bool = not _ctrl.state.players[_local_seat].turn_ended
	if _net != null and not _net.is_host():
		_net.send_to_host({"cmd": "coop_end_turn", "seat": _local_seat, "ended": next_ended})
		return
	_host_set_end_turn(_local_seat, next_ended)


func _host_set_end_turn(seat: int, ended: bool) -> void:
	_ctrl.set_player_turn_ended(seat, ended)
	if ended and _ctrl.state.phase == CoopCombatState.Phase.PLAYER_TURN:
		_ctrl.run_ai_teammate_turns()
	_broadcast_combat_state()
	_check_post_combat_transition()


func _broadcast_combat_state() -> void:
	if _net != null and _net.is_host() and _ctrl != null and _ctrl.state != null:
		_net.broadcast_message({"cmd": "coop_combat_sync", "snapshot": _ctrl.state.to_snapshot_dict()})
	_refresh_combat_ui()


func _check_post_combat_transition() -> void:
	if _ctrl == null or _ctrl.state == null or not _ctrl.state.is_combat_over():
		return
	# 写回每位队员血量（含战后 1 HP 自动复活结果！）
	for i in range(mini(_party.size(), _ctrl.state.players.size())):
		var u: UnitState = _ctrl.state.players[i].get_unit()
		_party[i]["hp"] = u.hp
		_party[i]["max_hp"] = u.max_hp

	if _ctrl.state.phase == CoopCombatState.Phase.DEFEAT:
		_open_gameover_overlay(false)
		return

	# 胜利：独立发金币 + 打开本地 5 选 1 奖励（含联机专属协作卡）
	for i in range(_party.size()):
		_party[i]["gold"] = int(_party[i]["gold"]) + 22
	_open_reward_overlay()


func _open_reward_overlay() -> void:
	_sub_mode = "reward"
	_combat_panel.visible = false
	_overlay_panel.visible = true
	_clear_overlay_body()

	var rev_names: PackedStringArray = PackedStringArray()
	for ri in _ctrl.state.revived_player_indices:
		if ri < _party.size():
			rev_names.append(str(_party[ri]["name"]))
	var rev_hint: String = ("（✨ 阵亡队友 %s 已以 1 HP 自动复活！）" % ", ".join(rev_names)) if not rev_names.is_empty() else ""
	_overlay_title.text = "联机战斗胜利！+22 金币 %s" % rev_hint

	var my_deck: Array[String] = _party[_local_seat]["deck_ids"]
	var rng := SeededRNG.new(_run_seed + _active_node_id * 53 + _local_seat * 19)
	var rewards: Array[Dictionary] = CardRewardService.roll_reward_cards(
		_card_db, rng, _act_idx, _difficulty, 5, my_deck, _synergy_svc, str(_party[_local_seat]["role_id"]),
		false, false, CardSynergyService.COOP_ALLOWED_POOLS
	)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	_overlay_body.add_child(row)

	for it in rewards:
		var cdef: CardDefinition = it["def"]
		var upg: bool = bool(it.get("upgraded", false))
		var coop_tag: String = "【联机专属】\n" if cdef.multiplayer_only else ""
		var btn := _make_btn(
			"%s[%d费] %s%s\n%s" % [coop_tag, cdef.get_cost(upg), cdef.name, ("+" if upg else ""), cdef.get_description_template(upg)],
			Vector2(180, 180),
			Color("#064e3b") if cdef.multiplayer_only else Color("#1e293b"),
			Color("#34d399") if cdef.multiplayer_only else Color("#60a5fa")
		)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.add_theme_font_size_override("font_size", 12)
		var cap_eid: String = cdef.id + ("+" if upg else "")
		btn.pressed.connect(func() -> void:
			(_party[_local_seat]["deck_ids"] as Array).append(cap_eid)
			_finish_current_node()
		)
		row.add_child(btn)

	var skip_btn := _make_btn("跳过选牌，返回地图 →", Vector2(200, 40), Color("#334155"), Color("#94a3b8"))
	skip_btn.pressed.connect(_finish_current_node)
	_overlay_body.add_child(skip_btn)


func _open_rest_site_phase() -> void:
	## 1:1 《杀戮尖塔 2》联机营火休息处：保留休息/锻造，新增【治疗队友 Mend（恢复目标队友 30% 最大生命）】！
	_sub_mode = "rest"
	_rest_done_seats.clear()
	_map_panel.visible = false
	_combat_panel.visible = false
	_overlay_panel.visible = true
	_clear_overlay_body()
	_overlay_title.text = "🔥 联机营火休息处（休息 / 锻造 / 治疗队友 Mend）"

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	_overlay_body.add_child(row)

	var my_p: Dictionary = _party[_local_seat]
	var rest_heal: int = CoopRunRules.calc_mend_heal_amount(int(my_p["max_hp"]))
	var self_rest_btn := _make_btn("休息\n恢复自己 +%d 生命 (30%%)" % rest_heal, Vector2(220, 110), Color("#065f46"), Color("#6ee7b7"))
	self_rest_btn.pressed.connect(func() -> void:
		my_p["hp"] = mini(int(my_p["max_hp"]), int(my_p["hp"]) + rest_heal)
		_finish_current_node()
	)
	row.add_child(self_rest_btn)

	var smith_btn := _make_btn("锻造\n随机升级卡组中 1 张牌", Vector2(220, 110), Color("#9a3412"), Color("#fdba74"))
	smith_btn.pressed.connect(func() -> void:
		var d_arr: Array = my_p["deck_ids"]
		for di in range(d_arr.size()):
			var cid: String = str(d_arr[di])
			if not cid.ends_with("+"):
				d_arr[di] = cid + "+"
				break
		_finish_current_node()
	)
	row.add_child(smith_btn)

	# 联机专属 Mend：为任意队友恢复 30% 最大生命！
	for ti in range(_party.size()):
		if ti == _local_seat:
			continue
		var ally: Dictionary = _party[ti]
		var a_heal: int = CoopRunRules.calc_mend_heal_amount(int(ally["max_hp"]))
		var mend_btn := _make_btn(
			"治疗队友 Mend\n%s (%d/%d)\n恢复 +%d 生命 (30%%)" % [str(ally["name"]), int(ally["hp"]), int(ally["max_hp"]), a_heal],
			Vector2(220, 110),
			Color("#1d4ed8"),
			Color("#fde047")
		)
		var cap_ti: int = ti
		mend_btn.pressed.connect(func() -> void:
			var res: Dictionary = CoopRunRules.apply_mend_to_ally(int(_party[cap_ti]["hp"]), int(_party[cap_ti]["max_hp"]))
			_party[cap_ti]["hp"] = int(res["new_hp"])
			_ping_toast_lbl.text = "✨ 你使用 Mend 治疗了 %s (+%d HP)！" % [str(_party[cap_ti]["name"]), int(res["heal_amount"])]
			if _net != null:
				_net.broadcast_message({"cmd": "coop_mend_ally", "target_seat": cap_ti, "new_hp": int(res["new_hp"])})
			_finish_current_node()
		)
		row.add_child(mend_btn)


func _open_treasure_phase() -> void:
	## 1:1 《杀戮尖塔 2》联机宝箱：生成 N 份宝物（等于人数），冲突即触发【石头剪刀布】！
	_sub_mode = "treasure"
	_treasure_picks.clear()
	_treasure_assigned.clear()
	_map_panel.visible = false
	_combat_panel.visible = false
	_overlay_panel.visible = true
	var templates: Array[Dictionary] = [
		{"title": "黄金圣杯", "desc": "立即获得 +75 金币", "kind": "gold", "val": 75},
		{"title": "星辉战印", "desc": "每场战斗开局 +1 力量", "kind": "str", "val": 1},
		{"title": "翡翠护符", "desc": "最大生命 +12 并等额回血", "kind": "max_hp", "val": 12},
		{"title": "秘法羽翼", "desc": "每场战斗开局 +1 敏捷", "kind": "dex", "val": 1}
	]
	_treasure_rewards.clear()
	for i in range(_party.size()):
		_treasure_rewards.append(templates[i % templates.size()].duplicate(true))
	_render_treasure_picker()


func _render_treasure_picker() -> void:
	_clear_overlay_body()
	_overlay_title.text = "🎁 联机遗迹宝箱（%d 份宝物 · 撞选即触发石头剪刀布！）" % _treasure_rewards.size()

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	_overlay_body.add_child(row)

	for ri in range(_treasure_rewards.size()):
		var tr: Dictionary = _treasure_rewards[ri]
		var btn := _make_btn("%s\n%s" % [str(tr["title"]), str(tr["desc"])], Vector2(190, 120), Color("#78350f"), Color("#fde047"))
		var cap_ri: int = ri
		btn.pressed.connect(func() -> void: _submit_treasure_pick(cap_ri))
		row.add_child(btn)


func _submit_treasure_pick(reward_idx: int) -> void:
	_treasure_picks[_local_seat] = reward_idx
	# 为演练 AI 队友生成选择（刻意制造一定概率撞选，方便体验石头剪刀布！）
	for i in range(_party.size()):
		if bool(_party[i]["is_ai_bot"]) and not _treasure_picks.has(i):
			_treasure_picks[i] = reward_idx if (i == 1 and ((_run_seed + _active_node_id) % 2 == 0)) else (i % _treasure_rewards.size())

	var analysis: Dictionary = CoopRunRules.analyze_treasure_picks(_treasure_picks)
	_treasure_assigned = analysis["assigned"]
	var conflicts: Dictionary = analysis["conflicts"]
	if not conflicts.is_empty():
		var first_r: int = int(conflicts.keys()[0])
		_rps_target_reward_idx = first_r
		_rps_contestants = conflicts[first_r]
		_rps_moves.clear()
		_render_rps_duel()
		return
	_finalize_treasure_rewards()


func _render_rps_duel() -> void:
	_clear_overlay_body()
	var tr: Dictionary = _treasure_rewards[_rps_target_reward_idx]
	_overlay_title.text = "✊✋✌️ 宝物撞选！石头剪刀布争夺【%s】" % str(tr["title"])

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	_overlay_body.add_child(row)

	for spec in [["✊ 石头", CoopRunRules.RPS_ROCK], ["✋ 布", CoopRunRules.RPS_PAPER], ["✌️ 剪刀", CoopRunRules.RPS_SCISSORS]]:
		var b := _make_btn(spec[0], Vector2(140, 80), Color("#4c1d95"), Color("#e9d5ff"))
		var cap_mv: String = spec[1]
		b.pressed.connect(func() -> void: _submit_rps_move(cap_mv))
		row.add_child(b)


func _submit_rps_move(mv: String) -> void:
	_rps_moves[_local_seat] = mv
	var opts: Array[String] = [CoopRunRules.RPS_ROCK, CoopRunRules.RPS_PAPER, CoopRunRules.RPS_SCISSORS]
	for pi in _rps_contestants:
		if pi != _local_seat and not _rps_moves.has(pi):
			_rps_moves[pi] = opts[(_run_seed + pi + int(Time.get_ticks_msec())) % 3]
	var res: Dictionary = CoopRunRules.resolve_rps_round(_rps_moves)
	if str(res.get("status", "tie")) == "tie":
		_ping_toast_lbl.text = "石头剪刀布平局！请再次出拳！"
		_rps_moves.clear()
		_render_rps_duel()
		return
	var winner: int = int((res["winners"] as Array)[0])
	_treasure_assigned[winner] = _rps_target_reward_idx
	var all_seats: Array[int] = []
	for i in range(_party.size()):
		all_seats.append(i)
	_treasure_assigned = CoopRunRules.assign_remaining_rewards(_treasure_assigned, all_seats, _treasure_rewards.size())
	_ping_toast_lbl.text = "🏆 %s 赢得石头剪刀布夺得【%s】！" % [str(_party[winner]["name"]), str(_treasure_rewards[_rps_target_reward_idx]["title"])]
	_finalize_treasure_rewards()


func _finalize_treasure_rewards() -> void:
	for sk in _treasure_assigned.keys():
		var pi: int = int(sk)
		var ri: int = int(_treasure_assigned[sk])
		if pi < _party.size() and ri < _treasure_rewards.size():
			var tr: Dictionary = _treasure_rewards[ri]
			match str(tr.get("kind", "")):
				"gold":
					_party[pi]["gold"] = int(_party[pi]["gold"]) + int(tr["val"])
				"max_hp":
					_party[pi]["max_hp"] = int(_party[pi]["max_hp"]) + int(tr["val"])
					_party[pi]["hp"] = int(_party[pi]["hp"]) + int(tr["val"])
				"str":
					(_party[pi]["bonuses"] as Dictionary)["start_strength"] = int((_party[pi]["bonuses"] as Dictionary).get("start_strength", 0)) + int(tr["val"])
				"dex":
					(_party[pi]["bonuses"] as Dictionary)["start_dexterity"] = int((_party[pi]["bonuses"] as Dictionary).get("start_dexterity", 0)) + int(tr["val"])
	_finish_current_node()


func _open_shop_phase() -> void:
	_sub_mode = "shop"
	_shop_done_seats.clear()
	_map_panel.visible = false
	_combat_panel.visible = false
	_overlay_panel.visible = true
	_clear_overlay_body()
	var my_p: Dictionary = _party[_local_seat]
	_overlay_title.text = "💰 联机神秘商店（各自独立钱包 · 你的金币：%d）" % int(my_p["gold"])

	var rng := SeededRNG.new(_run_seed + _active_node_id * 71)
	var stock: Array[Dictionary] = RunMapService.roll_shop_cards(
		_card_db, rng, _difficulty, RunMapService.DEFAULT_SHOP_CARD_COUNT, my_p["deck_ids"], _synergy_svc, str(my_p["role_id"]), CardSynergyService.COOP_ALLOWED_POOLS
	)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_overlay_body.add_child(grid)

	for it in stock:
		var cdef: CardDefinition = it["def"]
		var price: int = int(it.get("price", 60))
		var coop_tag: String = "[联机] " if cdef.multiplayer_only else ""
		var btn := _make_btn("%s%s\n%d 金币\n%s" % [coop_tag, cdef.name, price, cdef.description_template], Vector2(165, 130), Color("#1e293b"), Color("#f59e0b"))
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.add_theme_font_size_override("font_size", 11)
		btn.disabled = int(my_p["gold"]) < price
		var cap_cid: String = cdef.id
		var cap_price: int = price
		btn.pressed.connect(func() -> void:
			if int(my_p["gold"]) >= cap_price:
				my_p["gold"] = int(my_p["gold"]) - cap_price
				(my_p["deck_ids"] as Array).append(cap_cid)
				btn.disabled = true
				btn.text = "已购入"
				_overlay_title.text = "💰 联机神秘商店（各自独立钱包 · 你的金币：%d）" % int(my_p["gold"])
		)
		grid.add_child(btn)

	var leave_btn := _make_btn("离开商店，返回地图 →", Vector2(200, 42), Color("#047857"), Color("#6ee7b7"))
	leave_btn.pressed.connect(_finish_current_node)
	_overlay_body.add_child(leave_btn)


func _finish_current_node() -> void:
	if _active_node_id >= 0 and not (_active_node_id in _visited_nodes):
		_visited_nodes.append(_active_node_id)
		_last_cleared_node = _active_node_id
	var nodes: Array = _act_graph.get("nodes", [])
	if _active_node_id == int(_act_graph.get("boss_node_id", -2)):
		_advance_to_next_act()
		return
	_open_map_phase()


func _advance_to_next_act() -> void:
	var nxt: String = RunMapService.get_next_act_id(_act_id)
	if nxt.is_empty():
		_open_gameover_overlay(true)
		return
	_act_idx += 1
	for p in _party:
		var heal: int = RunMapService.calc_act_transition_heal(int(p["hp"]), int(p["max_hp"]))
		p["hp"] = mini(int(p["max_hp"]), int(p["hp"]) + heal)
	_init_act_map(nxt)
	_open_map_phase()


func _open_gameover_overlay(victory: bool) -> void:
	_sub_mode = "gameover"
	_map_panel.visible = false
	_combat_panel.visible = false
	_overlay_panel.visible = true
	_clear_overlay_body()
	_overlay_title.text = "🏆 联机全员通关尖塔！" if victory else "💀 全队阵亡，爬塔终结"
	var btn := _make_btn("返回首页", Vector2(180, 46), Color("#b91c1c"), Color("#fde047"))
	btn.pressed.connect(func() -> void:
		if _net != null:
			_net.close_room()
		exit_coop_requested.emit()
	)
	_overlay_body.add_child(btn)


func _send_ping(ping_txt: String) -> void:
	var nm: String = str(_party[_local_seat]["name"]) if _local_seat < _party.size() else "队友"
	var msg: String = "📣 %s：%s" % [nm, ping_txt]
	_ping_toast_lbl.text = msg
	if _net != null:
		_net.broadcast_message({"cmd": "coop_ping", "text": msg})


func _show_teammate_deck(seat_idx: int) -> void:
	if seat_idx < 0 or seat_idx >= _party.size():
		return
	var p: Dictionary = _party[seat_idx]
	var names: PackedStringArray = PackedStringArray()
	for cid in p["deck_ids"]:
		var clean: String = CardSynergyService.strip_upgrade_suffix(str(cid))
		var cdef: CardDefinition = _card_db.get_card(clean) if _card_db != null else null
		names.append((cdef.name if cdef != null else clean) + ("+" if str(cid).ends_with("+") else ""))
	_inspect_deck_lbl.text = "【%s 的主卡组（共 %d 张）】\n\n%s" % [str(p["name"]), names.size(), "  |  ".join(names)]
	_inspect_deck_overlay.visible = true


func _refresh_top_teammates_bar() -> void:
	for ch in _teammates_bar.get_children():
		ch.queue_free()
	for i in range(_party.size()):
		var p: Dictionary = _party[i]
		var hp_s: int = int(p["hp"])
		var mhp_s: int = int(p["max_hp"])
		if _sub_mode == "combat" and _ctrl != null and _ctrl.state != null and i < _ctrl.state.players.size():
			hp_s = _ctrl.state.players[i].get_unit().hp
			mhp_s = _ctrl.state.players[i].get_unit().max_hp
		var b := _make_btn("%s ♥%d/%d 💰%d" % [str(p["name"]), hp_s, mhp_s, int(p["gold"])], Vector2(142, 30), Color("#0f172a"), Color(str(p["theme_color"])))
		b.add_theme_font_size_override("font_size", 12)
		var cap_i: int = i
		b.pressed.connect(func() -> void: _show_teammate_deck(cap_i))
		_teammates_bar.add_child(b)


func _on_net_message(_sender: int, msg: Dictionary) -> void:
	var cmd: String = str(msg.get("cmd", ""))
	match cmd:
		"coop_ping":
			_ping_toast_lbl.text = str(msg.get("text", ""))
		"coop_map_draw":
			var pts: Array[Vector2] = []
			for rp in msg.get("points", []):
				if rp is Array and (rp as Array).size() >= 2:
					pts.append(Vector2(float(rp[0]), float(rp[1])))
			_map_draw_canvas.strokes.append({"color": str(msg.get("color", "#fde047")), "seat": int(msg.get("seat", 0)), "points": pts})
			_map_draw_canvas.queue_redraw()
		"coop_map_clear_draw":
			_map_draw_canvas.strokes.clear()
			_map_draw_canvas.queue_redraw()
		"coop_map_vote":
			if _net != null and _net.is_host():
				_host_record_map_vote(int(msg.get("seat", 0)), int(msg.get("node_id", -1)))
		"coop_map_votes_sync":
			_map_votes = (msg.get("votes", {}) as Dictionary).duplicate(true)
			_render_map_vote_choices()
		"coop_enter_node":
			_ping_toast_lbl.text = str(msg.get("note", ""))
			_enter_map_node(int(msg.get("node_id", -1)))
		"coop_play_card":
			if _net != null and _net.is_host():
				_host_execute_play_card(int(msg.get("seat", 0)), int(msg.get("uid", -1)), int(msg.get("enemy_idx", 0)), int(msg.get("ally_idx", -1)))
		"coop_end_turn":
			if _net != null and _net.is_host():
				_host_set_end_turn(int(msg.get("seat", 0)), bool(msg.get("ended", true)))
		"coop_combat_sync":
			if _net != null and not _net.is_host():
				var snap: Variant = msg.get("snapshot", {})
				if snap is Dictionary:
					_apply_remote_combat_snapshot(snap as Dictionary)
		"coop_mend_ally":
			var ts: int = int(msg.get("target_seat", -1))
			if ts >= 0 and ts < _party.size():
				_party[ts]["hp"] = int(msg.get("new_hp", _party[ts]["hp"]))
				_refresh_top_teammates_bar()


func _apply_remote_combat_snapshot(snap: Dictionary) -> void:
	## 客户端接收到房主权威战斗快照时，精确同步全体队员与共享敌人的实时状态并刷新界面
	if _ctrl == null or _ctrl.state == null:
		return
	_ctrl.state.phase = int(snap.get("phase", _ctrl.state.phase))
	_ctrl.state.turn_number = int(snap.get("turn_number", _ctrl.state.turn_number))
	_ctrl.state.team_exhaust_count = int(snap.get("team_exhaust_count", 0))
	_ctrl.state.team_turn_attack_damage = int(snap.get("team_turn_attack_damage", 0))
	var rev_raw: Variant = snap.get("revived_player_indices", [])
	_ctrl.state.revived_player_indices.clear()
	if rev_raw is Array:
		for ri in rev_raw:
			_ctrl.state.revived_player_indices.append(int(ri))

	var e_raw: Variant = snap.get("enemies", [])
	if e_raw is Array:
		for ei in range(mini((e_raw as Array).size(), _ctrl.state.enemies.size())):
			var ed: Dictionary = (e_raw as Array)[ei]
			var eu: UnitState = _ctrl.state.enemies[ei]
			eu.hp = int(ed.get("hp", eu.hp))
			eu.max_hp = int(ed.get("max_hp", eu.max_hp))
			eu.block = int(ed.get("block", eu.block))
			eu.is_dormant = bool(ed.get("is_dormant", eu.is_dormant))
			if ed.get("statuses", {}) is Dictionary:
				eu.statuses = (ed["statuses"] as Dictionary).duplicate(true)
			if ed.get("current_intent", {}) is Dictionary:
				eu.current_intent = (ed["current_intent"] as Dictionary).duplicate(true)

	var p_raw: Variant = snap.get("players", [])
	if p_raw is Array:
		for pi in range(mini((p_raw as Array).size(), _ctrl.state.players.size())):
			var pd: Dictionary = (p_raw as Array)[pi]
			var ps: CoopPlayerState = _ctrl.state.players[pi]
			var u: UnitState = ps.get_unit()
			u.hp = int(pd.get("hp", u.hp))
			u.max_hp = int(pd.get("max_hp", u.max_hp))
			u.block = int(pd.get("block", u.block))
			if pd.get("statuses", {}) is Dictionary:
				u.statuses = (pd["statuses"] as Dictionary).duplicate(true)
			ps.is_downed = bool(pd.get("is_downed", false))
			ps.turn_ended = bool(pd.get("turn_ended", false))
			ps.ctrl.state.energy = int(pd.get("energy", ps.ctrl.state.energy))
			ps.ctrl.state.max_energy = int(pd.get("max_energy", ps.ctrl.state.max_energy))
			ps.ctrl.state.stars = int(pd.get("stars", ps.ctrl.state.stars))
			ps.ctrl.state.star_ui_unlocked = bool(pd.get("star_ui_unlocked", ps.ctrl.state.star_ui_unlocked))
			ps.ctrl.state.orb_ui_unlocked = bool(pd.get("orb_ui_unlocked", ps.ctrl.state.orb_ui_unlocked))
			ps.ctrl.state.orb_slots = int(pd.get("orb_slots", ps.ctrl.state.orb_slots))
			if pd.get("orbs", []) is Array:
				ps.ctrl.state.orbs = (pd["orbs"] as Array).duplicate(true)
			ps.ctrl.state.osty_summoned = bool(pd.get("osty_summoned", ps.ctrl.state.osty_summoned))
			ps.ctrl.state.osty_hp = int(pd.get("osty_hp", ps.ctrl.state.osty_hp))
			ps.ctrl.state.osty_max_hp = int(pd.get("osty_max_hp", ps.ctrl.state.osty_max_hp))
			# 精确还原本地手牌列表，确保远程出牌响应丝滑无偏差
			if pi == _local_seat and pd.get("hand", []) is Array:
				var rebuilt: Array[CardInstance] = []
				for h_item in pd["hand"]:
					if h_item is Dictionary:
						var cdef: CardDefinition = _card_db.get_card(str(h_item.get("id", "")))
						if cdef != null:
							rebuilt.append(CardInstance.new(int(h_item.get("uid", 0)), cdef, bool(h_item.get("upgraded", false))))
				ps.ctrl.state.hand = rebuilt

	_refresh_combat_ui()
	_check_post_combat_transition()


func _clear_overlay_body() -> void:
	for ch in _overlay_body.get_children():
		ch.queue_free()


func _refresh_fullscreen_btn_text() -> void:
	if _fullscreen_btn != null:
		_fullscreen_btn.text = FullscreenHelper.get_button_text()
	FullscreenHelper.sync_web_button_hotspot("coop_combat", _fullscreen_btn, visible)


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
	dis.bg_color = Color("#0f172a")
	dis.border_color = Color("#334155")
	btn.add_theme_stylebox_override("disabled", dis)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	return btn
