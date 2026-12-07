class_name ConditionEvaluator
extends RefCounted

## ECA 条件层：通用求值器，判断卡牌出牌条件、条件动作分支与触发规则匹配条件。


static func evaluate_all(conditions: Array, state: CombatState, ctx: Dictionary = {}) -> bool:
	for cond in conditions:
		if cond is Dictionary:
			if not evaluate_one(cond, state, ctx):
				return false
	return true


static func evaluate_one(cond: Dictionary, state: CombatState, ctx: Dictionary = {}) -> bool:
	var ctype: String = str(cond.get("type", ""))
	var ev: Dictionary = ctx.get("event", {})
	var target: UnitState = ctx.get("target_enemy", null)
	if target == null and state != null:
		target = state.get_primary_enemy()

	match ctype:
		"event_equals":
			var key: String = str(cond.get("key", ""))
			return ev.get(key, null) == cond.get("value", null)
		"event_name_contains":
			var key: String = str(cond.get("key", "card_name"))
			var kw: String = str(cond.get("keyword", ""))
			return str(ev.get(key, "")).contains(kw)
		"event_card_uid_equals_source":
			var src_uid: int = int(ctx.get("source_card_uid", -1))
			return src_uid != -1 and int(ev.get("card_uid", -2)) == src_uid
		"event_cost_gte":
			return int(ev.get("cost", 0)) >= int(cond.get("min", 2))
		"event_cost_eq":
			return int(ev.get("cost", -1)) == int(cond.get("value", 0))
		"event_is_ethereal":
			return bool(ev.get("is_ethereal", false))
		"event_is_status":
			return str(ev.get("card_type", "")) == "status"
		"target_has_status":
			var sid: String = str(cond.get("status", ""))
			var min_v: int = int(cond.get("min", 1))
			return target != null and target.get_status(sid) >= min_v
		"self_has_status":
			var sid: String = str(cond.get("status", ""))
			var min_v: int = int(cond.get("min", 1))
			return state != null and state.player != null and state.player.get_status(sid) >= min_v
		"lost_hp_this_turn":
			return state != null and state.hp_loss_count_turn > 0
		"exhausted_this_turn":
			return state != null and state.exhaust_count_turn > 0
		"exhaust_pile_gte":
			return state != null and state.exhaust_pile.size() >= int(cond.get("min", 1))
		"draw_pile_empty":
			return state != null and state.draw_pile.is_empty()
		"hand_has_card":
			return state != null and not state.hand.is_empty()
		"is_player_turn":
			return state != null and (state.phase == CombatState.Phase.PLAYER_TURN or state.phase == CombatState.Phase.PENDING_HAND_CHOICE)
		"enemy_intent_is_attack":
			if target == null:
				return false
			var actions: Variant = target.current_intent.get("actions", [])
			if actions is Array:
				for act in actions:
					if act is Dictionary and str(act.get("type", "")) == "damage":
						return true
			return false
		"turn_card_type_count_eq":
			var ttype: String = str(cond.get("card_type", "attack"))
			var eq_val: int = int(cond.get("value", 3))
			if ttype == "attack":
				return state != null and state.attacks_played_this_turn == eq_val
			if ttype == "skill":
				return state != null and state.skills_played_this_turn == eq_val
			return false
		"cards_played_lt":
			var max_v: int = int(cond.get("max", 3))
			return state != null and state.cards_played_this_turn <= max_v
		"cards_played_gte":
			var min_v: int = int(cond.get("min", 5))
			return state != null and state.cards_played_this_turn >= min_v
		"has_orb_type":
			var ot: String = str(cond.get("orb_type", "frost"))
			return state != null and state.has_orb_type(ot)
		"osty_alive":
			return state != null and state.is_osty_alive()
		"doom_applied_this_turn":
			return state != null and state.doom_applied_this_turn
		"card_first_play_this_turn":
			var ci: CardInstance = ctx.get("card", null)
			return ci != null and ci.played_count_this_turn <= 1
		"first_status_drawn_this_turn":
			return state != null and state.status_drawn_this_turn == 1
		"target_debuff_types_gte":
			if target == null:
				return false
			var dt_cnt: int = 0
			for sid_dt in target.statuses.keys():
				var sv_dt: int = int(target.statuses[sid_dt])
				if sv_dt != 0 and StatusBadgeBar.is_debuff_status(str(sid_dt), sv_dt):
					dt_cnt += 1
			return dt_cnt >= int(cond.get("min", 2))
		"self_block_gte":
			return state != null and state.player != null and state.player.block >= int(cond.get("min", 10))
		"hand_size_lte":
			return state != null and state.hand.size() <= int(cond.get("max", 3))
		"hand_size_gte":
			return state != null and state.hand.size() >= int(cond.get("min", 6))
		"always":
			return true
		_:
			return true
