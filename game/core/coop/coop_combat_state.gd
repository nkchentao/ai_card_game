class_name CoopCombatState
extends RefCounted

## Phase 8.1 2~4 人同步合作战斗总状态容器（纯数据，房主权威持有，支持完整快照序列化）。
enum Phase {
	PLAYER_TURN,
	ENEMY_TURN,
	VICTORY,
	DEFEAT
}

var phase: int = Phase.PLAYER_TURN
var turn_number: int = 1
var act_index: int = 0
var is_boss_encounter: bool = false
var difficulty_level: int = 3
var battle_seed: int = 20261206

var players: Array[CoopPlayerState] = []
var enemies: Array[UnitState] = []
var rng: SeededRNG = null

# 全队协同统计（驱动 Midnight 午夜全队消耗减费、Underworld 冥界回响等《杀戮尖塔 2》联机专属卡）
var team_exhaust_count: int = 0
var team_turn_attack_damage: int = 0
var revived_player_indices: Array[int] = []
var event_log: Array[Dictionary] = []


func get_living_player_count() -> int:
	var n: int = 0
	for p in players:
		if p.is_alive():
			n += 1
	return n


func get_living_enemies() -> Array[UnitState]:
	var out: Array[UnitState] = []
	for e in enemies:
		if e != null and e.is_still_in_fight():
			out.append(e)
	return out


func is_combat_over() -> bool:
	return phase == Phase.VICTORY or phase == Phase.DEFEAT


func to_snapshot_dict() -> Dictionary:
	var p_arr: Array[Dictionary] = []
	for p in players:
		p_arr.append(p.to_snapshot_dict())
	var e_arr: Array[Dictionary] = []
	for e in enemies:
		e_arr.append({
			"id": e.id,
			"name": e.name,
			"hp": e.hp,
			"max_hp": e.max_hp,
			"block": e.block,
			"is_dormant": e.is_dormant,
			"statuses": e.statuses.duplicate(true),
			"current_intent": e.current_intent.duplicate(true)
		})
	return {
		"phase": phase,
		"turn_number": turn_number,
		"act_index": act_index,
		"is_boss_encounter": is_boss_encounter,
		"player_count": players.size(),
		"team_exhaust_count": team_exhaust_count,
		"team_turn_attack_damage": team_turn_attack_damage,
		"revived_player_indices": revived_player_indices.duplicate(),
		"players": p_arr,
		"enemies": e_arr
	}
