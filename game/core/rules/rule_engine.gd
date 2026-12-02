class_name RuleEngine
extends RefCounted

## ECA 触发层：通用事件-条件-动作规则注册表与派发器。
## 引擎完全不认识任何具体卡牌 ID，所有能力牌、回合 Buff 与被动均以通用规则实例运行。
const MAX_TRIGGER_DEPTH: int = 12

var _rules: Array[Dictionary] = []
var _next_rule_uid: int = 1
var _current_depth: int = 0


func clear() -> void:
	_rules.clear()
	_next_rule_uid = 1
	_current_depth = 0


func register_rule(spec: Dictionary) -> Dictionary:
	## 若已有同 rule_id +同 duration 且允许叠加（默认 stackable = true），合并层数；否则新增规则
	var rid: String = str(spec.get("rule_id", "rule_%d" % _next_rule_uid))
	var duration: String = str(spec.get("duration", "combat")) # combat | turn | next_play
	var stackable: bool = bool(spec.get("stackable", true))
	var add_stacks: int = maxi(1, int(spec.get("stacks", 1)))

	if stackable:
		for existing in _rules:
			if str(existing["rule_id"]) == rid and str(existing["duration"]) == duration:
				existing["stacks"] = int(existing["stacks"]) + add_stacks
				return existing

	var rule: Dictionary = {
		"uid": _next_rule_uid,
		"rule_id": rid,
		"display_name": str(spec.get("display_name", rid)),
		"trigger": str(spec.get("trigger", "")),
		"conditions": (spec.get("conditions", []) as Array).duplicate(true),
		"actions": (spec.get("actions", []) as Array).duplicate(true),
		"duration": duration,
		"stacks": add_stacks,
		"trigger_per_stack": bool(spec.get("trigger_per_stack", true)),
		"max_triggers_per_turn": int(spec.get("max_triggers_per_turn", 0)),
		"triggers_this_turn": 0
	}
	_next_rule_uid += 1
	_rules.append(rule)
	return rule


func get_active_rules() -> Array[Dictionary]:
	return _rules.duplicate()


func get_rule_stacks(rule_id: String) -> int:
	var total: int = 0
	for r in _rules:
		if str(r["rule_id"]) == rule_id:
			total += int(r["stacks"])
	return total


func on_turn_started() -> void:
	var i: int = _rules.size() - 1
	while i >= 0:
		if str(_rules[i]["duration"]) == "until_next_turn":
			_rules.remove_at(i)
		else:
			_rules[i]["triggers_this_turn"] = 0
		i -= 1


func on_turn_ended() -> void:
	var i: int = _rules.size() - 1
	while i >= 0:
		var dur: String = str(_rules[i]["duration"])
		if dur == "turn" or dur == "next_play":
			_rules.remove_at(i)
		i -= 1


func dispatch(trigger_name: String, event_payload: Dictionary, controller: CombatController, events: Array[Dictionary]) -> void:
	if _current_depth >= MAX_TRIGGER_DEPTH:
		return
	_current_depth += 1

	# 快照当前规则列表，防止触发过程中新增/移除规则影响遍历安全
	var snapshot: Array[Dictionary] = _rules.duplicate()
	var to_consume_uids: Array[int] = []

	for rule in snapshot:
		if controller.state.is_combat_over():
			break
		if str(rule["trigger"]) != trigger_name:
			continue
		var max_per_turn: int = int(rule["max_triggers_per_turn"])
		if max_per_turn > 0 and int(rule["triggers_this_turn"]) >= max_per_turn:
			continue

		var ctx: Dictionary = {
			"event": event_payload,
			"target_enemy": controller.state.get_primary_enemy(),
			"rule_id": str(rule["rule_id"]),
			"rule_name": str(rule["display_name"])
		}
		if not ConditionEvaluator.evaluate_all(rule["conditions"], controller.state, ctx):
			continue

		rule["triggers_this_turn"] = int(rule["triggers_this_turn"]) + 1
		var repeat_times: int = int(rule["stacks"]) if bool(rule["trigger_per_stack"]) else 1

		if str(rule["duration"]) == "next_play":
			# 消耗 1 层单次触发规则（如连环拳）
			repeat_times = 1
			rule["stacks"] = int(rule["stacks"]) - 1
			if int(rule["stacks"]) <= 0:
				to_consume_uids.append(int(rule["uid"]))

		for _s in range(repeat_times):
			if controller.state.is_combat_over():
				break
			events.append({
				"type": "rule_triggered",
				"rule_id": str(rule["rule_id"]),
				"rule_name": str(rule["display_name"]),
				"trigger": trigger_name
			})
			ActionExecutor.execute_actions(rule["actions"], controller, ctx, events)

	if not to_consume_uids.is_empty():
		var idx: int = _rules.size() - 1
		while idx >= 0:
			if to_consume_uids.has(int(_rules[idx]["uid"])):
				_rules.remove_at(idx)
			idx -= 1

	_current_depth -= 1
