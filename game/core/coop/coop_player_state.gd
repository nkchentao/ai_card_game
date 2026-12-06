class_name CoopPlayerState
extends RefCounted

## Phase 8.1 联机单名队员的完整独立战斗状态：
## 复用 CombatController 承载该队员的独立牌堆/能量/充能球/星星/奥斯提/全 447 卡 ECA 规则，
## 同时维护联机专属字段（阵亡倒地、结束回合就绪、灵魂绑定目标、席位主题色与统计）。

var player_index: int = 0
var peer_id: int = 1
var player_name: String = "旅者"
var role_id: String = "cinder_breaker"
var theme_color: String = "#f97316"
var is_ai_bot: bool = false

var ctrl: CombatController = null
var is_downed: bool = false
var turn_ended: bool = false
var revived_after_battle: bool = false
var soulbound_ally_idx: int = -1
var turn_attack_damage_dealt: int = 0


func get_unit() -> UnitState:
	if ctrl == null or ctrl.state == null:
		return null
	return ctrl.state.player


func is_alive() -> bool:
	var u: UnitState = get_unit()
	return (not is_downed) and u != null and u.hp > 0


func to_snapshot_dict() -> Dictionary:
	var u: UnitState = get_unit()
	var hand_arr: Array[Dictionary] = []
	if ctrl != null and ctrl.state != null:
		for hc in ctrl.state.hand:
			hand_arr.append({
				"uid": hc.uid,
				"id": hc.definition.id,
				"upgraded": hc.upgraded,
				"cost": hc.get_effective_cost()
			})
	return {
		"player_index": player_index,
		"peer_id": peer_id,
		"player_name": player_name,
		"role_id": role_id,
		"theme_color": theme_color,
		"is_ai_bot": is_ai_bot,
		"hp": u.hp if u != null else 0,
		"max_hp": u.max_hp if u != null else 80,
		"block": u.block if u != null else 0,
		"energy": ctrl.state.energy if (ctrl != null and ctrl.state != null) else 0,
		"max_energy": ctrl.state.max_energy if (ctrl != null and ctrl.state != null) else 3,
		"stars": ctrl.state.stars if (ctrl != null and ctrl.state != null) else 0,
		"star_ui_unlocked": ctrl.state.star_ui_unlocked if (ctrl != null and ctrl.state != null) else false,
		"orb_ui_unlocked": ctrl.state.orb_ui_unlocked if (ctrl != null and ctrl.state != null) else false,
		"orb_slots": ctrl.state.orb_slots if (ctrl != null and ctrl.state != null) else 0,
		"orbs": ctrl.state.orbs.duplicate(true) if (ctrl != null and ctrl.state != null) else [],
		"osty_summoned": ctrl.state.osty_summoned if (ctrl != null and ctrl.state != null) else false,
		"osty_hp": ctrl.state.osty_hp if (ctrl != null and ctrl.state != null) else 0,
		"osty_max_hp": ctrl.state.osty_max_hp if (ctrl != null and ctrl.state != null) else 0,
		"statuses": u.statuses.duplicate(true) if u != null else {},
		"hand_count": hand_arr.size(),
		"draw_count": ctrl.state.draw_pile.size() if (ctrl != null and ctrl.state != null) else 0,
		"discard_count": ctrl.state.discard_pile.size() if (ctrl != null and ctrl.state != null) else 0,
		"exhaust_count": ctrl.state.exhaust_pile.size() if (ctrl != null and ctrl.state != null) else 0,
		"hand": hand_arr,
		"is_downed": is_downed,
		"turn_ended": turn_ended,
		"revived_after_battle": revived_after_battle,
		"soulbound_ally_idx": soulbound_ally_idx
	}
