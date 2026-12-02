class_name EnemyAIBrain
extends RefCounted

## 敌人确定性意图决策器：保证提前预报的意图与敌人回合实际执行动作完全一致。


static func roll_next_intent(enemy_def: EnemyDefinition, action_index: int, rng: SeededRNG) -> Dictionary:
	var move_id: String = ""
	if action_index < enemy_def.pattern_opening.size():
		move_id = enemy_def.pattern_opening[action_index]
	elif not enemy_def.pattern_loop.is_empty():
		var loop_idx: int = (action_index - enemy_def.pattern_opening.size()) % enemy_def.pattern_loop.size()
		# 在循环中保持清晰节奏，同时允许利用确定性 RNG 做轻微变招预留
		if rng != null and enemy_def.pattern_loop.size() >= 3 and action_index >= 6 and rng.randf() < 0.25:
			loop_idx = (loop_idx + 1) % enemy_def.pattern_loop.size()
		move_id = enemy_def.pattern_loop[loop_idx]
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
