class_name LanNetworkService
extends RefCounted

## Phase 8.1 局域网 IP + 端口直连房主权威通信服务（Godot 4.3 原生 ENetMultiplayerPeer，零外部依赖）：
## - 房主（Host）：监听指定端口并自动识别本机局域网私有 IPv4，反馈 IP:Port 供好友输入加入；
## - 队员（Client）：输入房主 IP + 端口一键直连进房，采用纯 JSON Packet 收发（不受场景节点路径切换影响！）；
## - 跨平台兜底：原生端（Android/Windows/Linux）启用真局域网直连；Web 浏览器端支持 2~4 人 AI 队友演练房间；
## - 测试支持：内置内存双端环回（link_loopback_peer）供无头自动化测试端到端验收 Host <-> Client 协议。

signal connection_status_changed(status: String, detail: String)
signal roster_updated(roster: Array[Dictionary])
signal message_received(sender_peer_id: int, msg: Dictionary)
signal lan_rooms_discovered(rooms: Array[Dictionary])

const DEFAULT_PORT: int = 24789
const DISCOVERY_PORT: int = 24790
const DISCOVERY_MAGIC: String = "aicard_coop_v1"
const MAX_PLAYERS: int = 4

enum Mode {
	NONE,
	HOST,
	CLIENT,
	LOCAL_SIM
}

var mode: int = Mode.NONE
var is_connected: bool = false
var local_peer_id: int = 1
var host_ip: String = "127.0.0.1"
var host_port: int = DEFAULT_PORT
var difficulty_level: int = 3
var roster: Array[Dictionary] = [] # [{peer_id, seat_idx, name, role_id, ready, is_host, is_ai_bot}]

var _enet: ENetMultiplayerPeer = null
var _client_conn_emitted: bool = false
var _pending_join_name: String = "队友"
var _pending_join_role: String = "plague_alchemist"

# 纯内存环回通道（自动化集成测试用，零端口占用验证完整双端协议）
var _loopback_peers: Array = [] # Array[LanNetworkService]
var _loopback_inbox: Array[Dictionary] = []

# 局域网 UDP 广播与自动房间发现（辅助移动端免输 IP 一键进房）
var _udp_broadcaster: PacketPeerUDP = null
var _udp_listener: PacketPeerUDP = null
var _broadcast_accum: float = 0.0
var _discovered_rooms: Dictionary = {} # "ip:port" -> {ip, port, host_name, players, max_players, last_seen_ms}


static func is_web_platform() -> bool:
	return OS.has_feature("web")


static func get_all_lan_ipv4s() -> Array[String]:
	var private_192: Array[String] = []
	var private_10: Array[String] = []
	var private_172: Array[String] = []
	var others: Array[String] = []
	for addr in IP.get_local_addresses():
		var s: String = str(addr).strip_edges()
		if s.contains(":") or s.begins_with("127.") or s.begins_with("169.254.") or s.is_empty():
			continue
		if s.begins_with("192.168."):
			private_192.append(s)
		elif s.begins_with("10."):
			private_10.append(s)
		elif s.begins_with("172."):
			private_172.append(s)
		else:
			others.append(s)
	var out: Array[String] = []
	out.append_array(private_192)
	out.append_array(private_10)
	out.append_array(private_172)
	out.append_array(others)
	if out.is_empty():
		out.append("127.0.0.1")
	return out


static func get_preferred_lan_ip() -> String:
	var all_ips: Array[String] = get_all_lan_ipv4s()
	return all_ips[0] if not all_ips.is_empty() else "127.0.0.1"


static func get_lan_subnet_prefix() -> String:
	var ip: String = get_preferred_lan_ip()
	var parts: PackedStringArray = ip.split(".")
	if parts.size() == 4 and ip != "127.0.0.1":
		return "%s.%s.%s." % [parts[0], parts[1], parts[2]]
	return "192.168.1."


static func parse_endpoint_text(raw: String) -> Dictionary:
	## 从剪贴板或用户输入文本中智能提取 IPv4 与可选端口（如 "房主地址：192.168.1.25 : 24789" 或 "192.168.31.8:25000"）
	var txt: String = raw.strip_edges().replace("：", ":").replace(" ", "")
	var rx := RegEx.new()
	rx.compile("(\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3})(?::(\\d{2,5}))?")
	var m: RegExMatch = rx.search(txt)
	if m == null:
		return {"ok": false, "ip": "", "port": DEFAULT_PORT}
	var found_ip: String = m.get_string(1)
	var found_port: int = DEFAULT_PORT
	var port_s: String = m.get_string(2)
	if not port_s.is_empty():
		var pv: int = int(port_s)
		if pv >= 1024 and pv <= 65535:
			found_port = pv
	return {"ok": true, "ip": found_ip, "port": found_port}


func get_endpoint_display() -> String:
	return "%s:%d" % [host_ip, host_port]


func host_room(port: int = DEFAULT_PORT, host_name: String = "房主", default_role_id: String = "cinder_breaker") -> Dictionary:
	## 启动局域网房主监听，并立即返回 {ok, ip, port, all_ips, error} 供界面展示给房主
	close_room()
	host_port = clampi(port, 1024, 65535)
	var ips: Array[String] = get_all_lan_ipv4s()
	host_ip = ips[0]

	if is_web_platform():
		return {
			"ok": false,
			"ip": host_ip,
			"port": host_port,
			"all_ips": ips,
			"error": "浏览器安全沙箱不支持直接监听原生局域网端口；请使用 Android/Windows 原生端开房直连，或在下方点击「浏览器演练房（AI队友）」体验完整联机！"
		}

	_enet = ENetMultiplayerPeer.new()
	var err: int = _enet.create_server(host_port, MAX_PLAYERS - 1)
	if err != OK:
		_enet = null
		return {
			"ok": false,
			"ip": host_ip,
			"port": host_port,
			"all_ips": ips,
			"error": "端口 %d 启动失败（错误码 %d），请更换端口号重试。" % [host_port, err]
		}

	_enet.peer_connected.connect(_on_enet_peer_connected)
	_enet.peer_disconnected.connect(_on_enet_peer_disconnected)
	mode = Mode.HOST
	is_connected = true
	local_peer_id = 1
	roster = [{
		"peer_id": 1,
		"seat_idx": 0,
		"name": host_name.strip_edges() if not host_name.strip_edges().is_empty() else "房主",
		"role_id": default_role_id,
		"ready": true,
		"is_host": true,
		"is_ai_bot": false
	}]
	connection_status_changed.emit("hosting", "房间已创建，请把 %s:%d 发给局域网好友加入" % [host_ip, host_port])
	roster_updated.emit(roster.duplicate(true))
	_start_host_udp_broadcaster()
	return {
		"ok": true,
		"ip": host_ip,
		"port": host_port,
		"all_ips": ips,
		"error": ""
	}


func join_room(ip: String, port: int = DEFAULT_PORT, player_name: String = "队友", default_role_id: String = "plague_alchemist") -> Dictionary:
	## 客户端输入房主 IP 与端口直连加入房间
	close_room()
	var clean_ip: String = ip.strip_edges()
	var clean_port: int = clampi(port, 1024, 65535)
	if clean_ip.is_empty():
		return {"ok": false, "error": "请输入房主提供的局域网 IP 地址"}
	if is_web_platform():
		return {
			"ok": false,
			"error": "浏览器沙箱不支持直连原生 ENet 局域网端口；请使用 Android/Windows 原生版联机，或点击「浏览器演练房」体验！"
		}

	_enet = ENetMultiplayerPeer.new()
	var err: int = _enet.create_client(clean_ip, clean_port)
	if err != OK:
		_enet = null
		return {"ok": false, "error": "无法连接 %s:%d（错误码 %d）" % [clean_ip, clean_port, err]}

	host_ip = clean_ip
	host_port = clean_port
	_pending_join_name = player_name.strip_edges() if not player_name.strip_edges().is_empty() else "队友"
	_pending_join_role = default_role_id
	_client_conn_emitted = false
	mode = Mode.CLIENT
	is_connected = false
	connection_status_changed.emit("connecting", "正在连接房主 %s:%d ..." % [clean_ip, clean_port])
	return {"ok": true, "error": ""}


func start_local_sim_room(host_name: String = "我", ai_count: int = 1, role_ids: Array[String] = []) -> void:
	## 浏览器 / 单机演练用 2~4 人完整联机房（1 名本地玩家 + 1~3 名 AI 队友，完整走全部 STS2 联机规则！）
	close_room()
	mode = Mode.LOCAL_SIM
	is_connected = true
	local_peer_id = 1
	host_ip = get_preferred_lan_ip()
	host_port = DEFAULT_PORT
	var default_roles: Array[String] = ["cinder_breaker", "sovereign_smith", "frost_automaton", "ashen_lich"]
	var bot_names: Array[String] = ["星锻战友", "极寒智械", "骸骨召灵"]
	var total_n: int = clampi(1 + ai_count, 2, MAX_PLAYERS)
	roster.clear()
	for i in range(total_n):
		var rid: String = role_ids[i] if i < role_ids.size() else default_roles[i % default_roles.size()]
		roster.append({
			"peer_id": i + 1,
			"seat_idx": i,
			"name": host_name if i == 0 else bot_names[(i - 1) % bot_names.size()],
			"role_id": rid,
			"ready": true,
			"is_host": (i == 0),
			"is_ai_bot": (i > 0)
		})
	connection_status_changed.emit("local_sim", "已开启 %d 人局域网联机演练房（%s:%d）" % [total_n, host_ip, host_port])
	roster_updated.emit(roster.duplicate(true))


func link_loopback_peer(client_svc: LanNetworkService, host_name: String = "房主", client_name: String = "队员") -> void:
	## 自动化集成测试专用：内存直连 Host 与 Client 两个 LanNetworkService，零端口验证双端协议
	close_room()
	client_svc.close_room()
	mode = Mode.HOST
	is_connected = true
	local_peer_id = 1
	host_ip = "192.168.1.100"
	host_port = DEFAULT_PORT
	roster = [
		{"peer_id": 1, "seat_idx": 0, "name": host_name, "role_id": "cinder_breaker", "ready": true, "is_host": true, "is_ai_bot": false},
		{"peer_id": 2, "seat_idx": 1, "name": client_name, "role_id": "sovereign_smith", "ready": false, "is_host": false, "is_ai_bot": false}
	]
	_loopback_peers = [client_svc]

	client_svc.mode = Mode.CLIENT
	client_svc.is_connected = true
	client_svc.local_peer_id = 2
	client_svc.host_ip = host_ip
	client_svc.host_port = host_port
	client_svc.roster = roster.duplicate(true)
	client_svc._loopback_peers = [self]


func close_room() -> void:
	_stop_host_udp_broadcaster()
	if _enet != null:
		_enet.close()
		_enet = null
	_loopback_peers.clear()
	_loopback_inbox.clear()
	mode = Mode.NONE
	is_connected = false
	_client_conn_emitted = false
	roster.clear()


func start_lan_discovery() -> void:
	if is_web_platform() or _udp_listener != null:
		return
	var u := PacketPeerUDP.new()
	if u.bind(DISCOVERY_PORT) == OK:
		_udp_listener = u


func stop_lan_discovery() -> void:
	if _udp_listener != null:
		_udp_listener.close()
		_udp_listener = null
	_discovered_rooms.clear()


func get_discovered_rooms() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for k in _discovered_rooms.keys():
		out.append((_discovered_rooms[k] as Dictionary).duplicate(true))
	return out


func _start_host_udp_broadcaster() -> void:
	_stop_host_udp_broadcaster()
	if is_web_platform():
		return
	var u := PacketPeerUDP.new()
	u.set_broadcast_enabled(true)
	_udp_broadcaster = u
	_broadcast_accum = 1.0


func _stop_host_udp_broadcaster() -> void:
	if _udp_broadcaster != null:
		_udp_broadcaster.close()
		_udp_broadcaster = null


func _poll_udp_discovery(delta_sec: float = 0.016) -> void:
	if mode == Mode.HOST and _udp_broadcaster != null and is_connected:
		_broadcast_accum += delta_sec
		if _broadcast_accum >= 1.0:
			_broadcast_accum = 0.0
			var host_nm: String = str(roster[0].get("name", "房主")) if not roster.is_empty() else "房主"
			var pkt: PackedByteArray = JSON.stringify({
				"magic": DISCOVERY_MAGIC,
				"ip": host_ip,
				"port": host_port,
				"host_name": host_nm,
				"players": roster.size(),
				"max_players": MAX_PLAYERS
			}).to_utf8_buffer()
			_udp_broadcaster.set_dest_address("255.255.255.255", DISCOVERY_PORT)
			_udp_broadcaster.put_packet(pkt)
			var prefix: String = get_lan_subnet_prefix()
			if not prefix.is_empty():
				_udp_broadcaster.set_dest_address(prefix + "255", DISCOVERY_PORT)
				_udp_broadcaster.put_packet(pkt)

	if _udp_listener != null:
		var changed: bool = false
		var now_ms: int = Time.get_ticks_msec()
		while _udp_listener.get_available_packet_count() > 0:
			var raw: PackedByteArray = _udp_listener.get_packet()
			var sender_ip: String = _udp_listener.get_packet_ip()
			var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8())
			if parsed is Dictionary and str((parsed as Dictionary).get("magic", "")) == DISCOVERY_MAGIC:
				var pd: Dictionary = parsed as Dictionary
				var real_ip: String = sender_ip if (not sender_ip.is_empty() and not sender_ip.begins_with("0.")) else str(pd.get("ip", ""))
				var r_port: int = int(pd.get("port", DEFAULT_PORT))
				if real_ip.is_empty() or (mode == Mode.HOST and real_ip == host_ip and r_port == host_port):
					continue
				var key: String = "%s:%d" % [real_ip, r_port]
				var prev: Dictionary = _discovered_rooms.get(key, {})
				var entry: Dictionary = {
					"ip": real_ip,
					"port": r_port,
					"host_name": str(pd.get("host_name", "房主")),
					"players": int(pd.get("players", 1)),
					"max_players": int(pd.get("max_players", MAX_PLAYERS)),
					"last_seen_ms": now_ms
				}
				if prev.is_empty() or int(prev.get("players", 0)) != int(entry["players"]) or str(prev.get("host_name", "")) != str(entry["host_name"]):
					changed = true
				_discovered_rooms[key] = entry
		var expired: Array[String] = []
		for k in _discovered_rooms.keys():
			if now_ms - int((_discovered_rooms[k] as Dictionary).get("last_seen_ms", 0)) > 5500:
				expired.append(str(k))
		for ek in expired:
			_discovered_rooms.erase(ek)
			changed = true
		if changed:
			lan_rooms_discovered.emit(get_discovered_rooms())


func poll() -> void:
	## 每帧调用，驱动 ENet、UDP 房间发现与环回收包分发
	_poll_udp_discovery()
	if not _loopback_inbox.is_empty():
		var batch: Array[Dictionary] = _loopback_inbox.duplicate(true)
		_loopback_inbox.clear()
		for item in batch:
			_handle_incoming_message(int(item.get("sender", 1)), item.get("msg", {}))

	if _enet == null:
		return
	_enet.poll()

	if mode == Mode.CLIENT and not _client_conn_emitted:
		var st: int = _enet.get_connection_status()
		if st == MultiplayerPeer.CONNECTION_CONNECTED:
			_client_conn_emitted = true
			is_connected = true
			local_peer_id = _enet.get_unique_id()
			connection_status_changed.emit("connected", "已成功连接房主 %s:%d！" % [host_ip, host_port])
			send_to_host({
				"cmd": "lobby_hello",
				"name": _pending_join_name,
				"role_id": _pending_join_role
			})
		elif st == MultiplayerPeer.CONNECTION_DISCONNECTED:
			connection_status_changed.emit("error", "连接房主 %s:%d 失败或已断开" % [host_ip, host_port])
			close_room()
			return

	while _enet != null and _enet.get_available_packet_count() > 0:
		var sender_id: int = _enet.get_packet_peer()
		var raw_bytes: PackedByteArray = _enet.get_packet()
		var txt: String = raw_bytes.get_string_from_utf8()
		var parsed: Variant = JSON.parse_string(txt)
		if parsed is Dictionary:
			_handle_incoming_message(sender_id, parsed as Dictionary)


func is_host() -> bool:
	return mode == Mode.HOST or mode == Mode.LOCAL_SIM


func get_local_seat_index() -> int:
	for r in roster:
		if int(r.get("peer_id", -1)) == local_peer_id:
			return int(r.get("seat_idx", 0))
	return 0


func set_local_role(role_id: String) -> void:
	if is_host():
		_apply_role_change(local_peer_id, role_id)
	else:
		send_to_host({"cmd": "lobby_select_role", "role_id": role_id})


func set_local_ready(ready_val: bool) -> void:
	if is_host():
		_apply_ready_change(local_peer_id, ready_val)
	else:
		send_to_host({"cmd": "lobby_set_ready", "ready": ready_val})


func set_difficulty(diff: int) -> void:
	if not is_host():
		return
	difficulty_level = clampi(diff, 1, 5)
	broadcast_message({"cmd": "lobby_roster", "roster": roster, "difficulty": difficulty_level})


func send_to_host(msg: Dictionary) -> void:
	if is_host():
		_handle_incoming_message(local_peer_id, msg)
		return
	_send_raw_packet(1, msg)


func broadcast_message(msg: Dictionary, include_self: bool = false) -> void:
	if not _loopback_peers.is_empty():
		for lp in _loopback_peers:
			(lp as LanNetworkService)._loopback_inbox.append({"sender": local_peer_id, "msg": msg.duplicate(true)})
	elif _enet != null and is_connected:
		var bytes: PackedByteArray = JSON.stringify(msg).to_utf8_buffer()
		_enet.set_target_peer(MultiplayerPeer.TARGET_PEER_BROADCAST)
		_enet.put_packet(bytes)
	if include_self:
		message_received.emit(local_peer_id, msg.duplicate(true))


func _send_raw_packet(target_peer_id: int, msg: Dictionary) -> void:
	if not _loopback_peers.is_empty():
		for lp in _loopback_peers:
			if (lp as LanNetworkService).local_peer_id == target_peer_id or target_peer_id == 0:
				(lp as LanNetworkService)._loopback_inbox.append({"sender": local_peer_id, "msg": msg.duplicate(true)})
		return
	if _enet == null or not is_connected:
		return
	var bytes: PackedByteArray = JSON.stringify(msg).to_utf8_buffer()
	_enet.set_target_peer(target_peer_id)
	_enet.put_packet(bytes)


func _on_enet_peer_connected(peer_id: int) -> void:
	if mode != Mode.HOST:
		return
	if roster.size() >= MAX_PLAYERS:
		return
	roster.append({
		"peer_id": peer_id,
		"seat_idx": roster.size(),
		"name": "队友 %d" % roster.size(),
		"role_id": "sovereign_smith",
		"ready": false,
		"is_host": false,
		"is_ai_bot": false
	})
	_reindex_roster_and_broadcast()


func _on_enet_peer_disconnected(peer_id: int) -> void:
	if mode != Mode.HOST:
		return
	var kept: Array[Dictionary] = []
	for r in roster:
		if int(r.get("peer_id", -1)) != peer_id:
			kept.append(r)
	roster = kept
	_reindex_roster_and_broadcast()


func _handle_incoming_message(sender_id: int, msg: Dictionary) -> void:
	var cmd: String = str(msg.get("cmd", ""))
	if mode == Mode.HOST:
		match cmd:
			"lobby_hello":
				var found: bool = false
				for r in roster:
					if int(r.get("peer_id", -1)) == sender_id:
						r["name"] = str(msg.get("name", r["name"]))
						r["role_id"] = str(msg.get("role_id", r["role_id"]))
						found = true
						break
				if not found and roster.size() < MAX_PLAYERS:
					roster.append({
						"peer_id": sender_id,
						"seat_idx": roster.size(),
						"name": str(msg.get("name", "队友")),
						"role_id": str(msg.get("role_id", "sovereign_smith")),
						"ready": false,
						"is_host": false,
						"is_ai_bot": false
					})
				_reindex_roster_and_broadcast()
				return
			"lobby_select_role":
				_apply_role_change(sender_id, str(msg.get("role_id", "cinder_breaker")))
				return
			"lobby_set_ready":
				_apply_ready_change(sender_id, bool(msg.get("ready", false)))
				return
	elif mode == Mode.CLIENT:
		if cmd == "lobby_roster":
			var raw_r: Variant = msg.get("roster", [])
			if raw_r is Array:
				roster.clear()
				for item in raw_r:
					if item is Dictionary:
						roster.append((item as Dictionary).duplicate(true))
				difficulty_level = int(msg.get("difficulty", difficulty_level))
				roster_updated.emit(roster.duplicate(true))
			return

	message_received.emit(sender_id, msg)


func _apply_role_change(peer_id: int, role_id: String) -> void:
	for r in roster:
		if int(r.get("peer_id", -1)) == peer_id:
			r["role_id"] = role_id
			break
	_reindex_roster_and_broadcast()


func _apply_ready_change(peer_id: int, ready_val: bool) -> void:
	for r in roster:
		if int(r.get("peer_id", -1)) == peer_id:
			r["ready"] = ready_val
			break
	_reindex_roster_and_broadcast()


func _reindex_roster_and_broadcast() -> void:
	for i in range(roster.size()):
		roster[i]["seat_idx"] = i
	roster_updated.emit(roster.duplicate(true))
	if mode == Mode.HOST:
		broadcast_message({"cmd": "lobby_roster", "roster": roster, "difficulty": difficulty_level})
