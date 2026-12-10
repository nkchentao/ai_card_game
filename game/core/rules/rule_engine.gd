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
	## 若已有同 rule_id + duration + 完全一致的 actions 且允许叠加（默认 stackable = true），合并层数；
	## 若动作数值不同（例如普通凶恶 draw 1 与凶恶+ draw 2 同时存在），则作为独立条目共存，保证叠加数值 100% 精确！
	var rid: String = str(spec.get("rule_id", "rule_%d" % _next_rule_uid))
	var duration: String = str(spec.get("duration", "combat")) # combat | turn | until_next_turn | next_play
	var stackable: bool = bool(spec.get("stackable", true))
	var is_unique: bool = bool(spec.get("unique", false))
	var add_stacks: int = maxi(1, int(spec.get("stacks", 1)))
	var new_actions: Array = (spec.get("actions", []) as Array).duplicate(true)
	var act_sig: String = JSON.stringify(new_actions)

	if is_unique:
		for existing_u in _rules:
			if str(existing_u["rule_id"]) == rid and str(existing_u["duration"]) == duration:
				return existing_u

	if stackable:
		for existing in _rules:
			if str(existing["rule_id"]) == rid and str(existing["duration"]) == duration and str(existing.get("action_sig", "")) == act_sig:
				existing["stacks"] = int(existing["stacks"]) + add_stacks
				return existing

	var icon_id: String = str(spec.get("status_icon", ""))
	if icon_id.is_empty() and not bool(spec.get("hide_status_icon", false)):
		icon_id = rid

	var rule: Dictionary = {
		"uid": _next_rule_uid,
		"rule_id": rid,
		"status_icon": icon_id,
		"hide_status_icon": bool(spec.get("hide_status_icon", false)),
		"status_value": int(spec.get("status_value", 0)),
		"display_name": str(spec.get("display_name", rid)),
		"trigger": str(spec.get("trigger", "")),
		"conditions": (spec.get("conditions", []) as Array).duplicate(true),
		"actions": new_actions,
		"action_sig": act_sig,
		"duration": duration,
		"stacks": add_stacks,
		"trigger_per_stack": bool(spec.get("trigger_per_stack", true)),
		"max_triggers_per_turn": int(spec.get("max_triggers_per_turn", 0)),
		"triggers_this_turn": 0,
		"created_by_card_uid": int(spec.get("created_by_card_uid", -1))
	}
	_next_rule_uid += 1
	_rules.append(rule)
	return rule


func get_status_icon_summary() -> Dictionary:
	## 纯通用汇总所有活跃能力规则的状态栏图标与核心叠加数值：
	## 返回 { icon_id: { "value": int, "name": String } }，自动支持同能力叠加与不同升级态精准累加（如 1+2=3、2+2=4）。
	var out: Dictionary = {}
	for r in _rules:
		if bool(r.get("hide_status_icon", false)):
			continue
		var icon_id: String = str(r.get("status_icon", ""))
		if icon_id.is_empty():
			continue
		var rid_str: String = str(r.get("rule_id", ""))
		# 标准模式二（m2_）原创能力规则采用独立 m2_rule: 命名空间，严防复用旧图标名时意外触发模式一引擎硬编码状态！
		var out_key: String = ("m2_rule:" + rid_str) if rid_str.begins_with("m2_") else icon_id
		var unit_val: int = _extract_rule_core_value(r)
		var total_add: int = unit_val * maxi(1, int(r.get("stacks", 1)))
		if not out.has(out_key):
			var clean_name: String = str(r.get("display_name", icon_id)).replace("+", "")
			out[out_key] = {"value": total_add, "name": clean_name, "icon_template": icon_id}
		else:
			out[out_key]["value"] = int(out[out_key]["value"]) + total_add
	return out


static func _extract_rule_core_value(rule: Dictionary) -> int:
	var explicit_v: int = int(rule.get("status_value", 0))
	if explicit_v > 0:
		return explicit_v
	var actions: Variant = rule.get("actions", [])
	if actions is Array:
		# 优先提取核心正向数值动作（跳过附带自残 lose_hp，例如绯红披风取格挡 7/10 而非自残 1）
		for act in actions:
			if not (act is Dictionary):
				continue
			var at: String = str((act as Dictionary).get("type", ""))
			if at in ["draw", "damage", "block", "apply_status", "gain_energy", "heal_hp"]:
				var amt: Variant = (act as Dictionary).get("amount", 0)
				if amt is int or amt is float:
					var iv: int = int(amt)
					if iv != 0:
						return absi(iv)
	return 1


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
		# 刚由某张牌注册的 on_card_played 规则不触发该注册源卡牌本身（如爆发、余像、群蛇形态）
		if trigger_name == "on_card_played":
			var src_uid: int = int(rule.get("created_by_card_uid", -1))
			if src_uid != -1 and src_uid == int(event_payload.get("card_uid", -2)):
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


func clone() -> RuleEngine:
	var c := RuleEngine.new()
	c._next_rule_uid = _next_rule_uid
	c._current_depth = 0
	for r in _rules:
		c._rules.append(r.duplicate(true))
	return c
