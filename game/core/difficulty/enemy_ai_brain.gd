class_name EnemyAIBrain
extends RefCounted

## 敌人确定性意图决策器：严格按照《杀戮尖塔 2》各怪物与 Boss 多形态的精确招式序列推进。


static func roll_next_intent(enemy_def: EnemyDefinition, action_index: int, rng: SeededRNG, unit: UnitState = null) -> Dictionary:
	# 1. 若处于假死/等待重生状态，直接返回对应的休眠/接续/重生意图
	if unit != null and unit.is_dormant:
		if unit.get_status("adaptable") > 0:
			return {
				"id": "respawn",
				"name": "重生进化",
				"intent_type": "buff",
				"actions": [{"type": "boss_respawn"}]
			}
		if unit.dormant_turns_left <= 1:
			return {
				"id": "reattach",
				"name": "接续复活",
				"intent_type": "buff",
				"actions": [{"type": "reattach_revive", "amount": unit.get_status("reattach")}]
			}
		return {
			"id": "dormant",
			"name": "节段休眠",
			"intent_type": "buff",
			"actions": [{"type": "dormant_wait"}]
		}

	# 1.5 若处于沉睡态（如乐加维林族母），显示沉睡意图不攻击
	if unit != null and unit.get_status("asleep") > 0:
		return {
			"id": "sleep",
			"name": "沉睡中",
			"intent_type": "stun",
			"actions": []
		}

	# 2. 若是多形态 Boss 的复活后阶段，使用对应阶段的招式循环
	var opening: Array[String] = enemy_def.pattern_opening
	var loop: Array[String] = enemy_def.pattern_loop
	if unit != null and unit.respawn_count > 0 and unit.respawn_count <= enemy_def.respawn_phases.size():
		var ph: Dictionary = enemy_def.respawn_phases[unit.respawn_count - 1]
		opening = []
		loop = []
		for mid in ph.get("pattern_opening", []):
			opening.append(str(mid))
		for mid in ph.get("pattern_loop", []):
			loop.append(str(mid))

	var move_id: String = ""
	if action_index < opening.size():
		move_id = opening[action_index]
	elif not loop.is_empty():
		var loop_idx: int = (action_index - opening.size()) % loop.size()
		if not enemy_def.strict_cycle and rng != null and loop.size() >= 3 and action_index >= 6 and rng.randf() < 0.25:
			loop_idx = (loop_idx + 1) % loop.size()
		move_id = loop[loop_idx]
	elif not enemy_def.moves_by_id.is_empty():
		move_id = str(enemy_def.moves_by_id.keys()[0])

	var move: Dictionary = enemy_def.get_move(move_id)
	if move.is_empty():
		return {
			"id": "idle",
			"name": "蓄势观察",
			"intent_type": "buff",
			"actions": []
		}
	return move
