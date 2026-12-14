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
		"enemy_intent_is_not_attack":
			if target == null:
				return false
			var actions_na: Variant = target.current_intent.get("actions", [])
			if actions_na is Array:
				for act_na in actions_na:
					if act_na is Dictionary and str(act_na.get("type", "")) == "damage":
						return false
			return true
		"played_is_pair":
			if ctx.has("played_is_pair"):
				return bool(ctx["played_is_pair"])
			return state != null and state.last_play_was_pair
		"played_is_straight":
			if ctx.has("played_is_straight"):
				return bool(ctx["played_is_straight"])
			return state != null and state.last_play_was_straight
		"has_delayed_effect":
			return state != null and state.delayed_effects.size() >= int(cond.get("min", 1))
		"self_has_any_debuff":
			if state == null or state.player == null:
				return false
			for sk_db in state.player.statuses.keys():
				var sv_db: int = int(state.player.statuses[sk_db])
				if sv_db != 0 and StatusBadgeBar.is_debuff_status(str(sk_db), sv_db):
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
		"self_has_debt":
			return state != null and state.player != null and state.player.get_status("debt") >= int(cond.get("min", 1))
		"played_was_edge":
			if ctx.has("played_was_edge"):
				return bool(ctx["played_was_edge"])
			if state != null and ctx.has("card") and ctx["card"] != null:
				var c_edge: CardInstance = ctx["card"]
				var h_idx: int = state.hand.find(c_edge)
				if h_idx >= 0:
					return h_idx == 0 or h_idx == state.hand.size() - 1
			return state != null and state.last_played_was_edge
		"draw_pile_lte":
			return state != null and state.draw_pile.size() <= int(cond.get("max", 3))
		"discard_pile_gte":
			return state != null and state.discard_pile.size() >= int(cond.get("min", 6))
		"last_played_type":
			return state != null and state.last_played_type == str(cond.get("card_type", "attack"))
		"is_first_card_this_turn":
			if ctx.has("prev_cards_played"):
				return int(ctx["prev_cards_played"]) == 0
			return state != null and state.cards_played_this_turn == 0
		"hand_only_attacks":
			if state == null:
				return false
			var self_c: CardInstance = ctx.get("card", null)
			for hc_a in state.hand:
				if hc_a == self_c:
					continue
				if hc_a.definition.type != "attack":
					return false
			return true
		"alt_chain_gte":
			return state != null and state.alt_chain_this_turn >= int(cond.get("min", 2))
		"deck_size_lte":
			if state == null:
				return false
			return (state.draw_pile.size() + state.hand.size() + state.discard_pile.size()) <= int(cond.get("max", 12))
		"has_arrow":
			return state != null and state.arrows_available >= int(cond.get("min", 1))
		"target_is_impaled":
			return target != null and target.get_status("impaled_arrows") >= int(cond.get("min", 1))
		"active_melodies_gte":
			return state != null and state.get_active_melodies_count() >= int(cond.get("min", 1))
		"has_material":
			var inc_st: bool = bool(cond.get("allow_stock", true))
			return state != null and state.count_materials(inc_st) >= int(cond.get("min", 1))
		"card_is_charged":
			var ci_ch: CardInstance = ctx.get("card", null)
			if ci_ch == null:
				return false
			var req_ch: int = int(cond.get("min", maxi(1, ci_ch.get_charge_max(state))))
			return ci_ch.charge_current >= req_ch
		"has_active_rune":
			return state != null and state.runes.size() >= int(cond.get("min", 1))
		"has_elements_for":
			if state == null or state.player == null:
				return false
			return (
				state.player.get_status("elem_ignis") >= int(cond.get("ignis", 0))
				and state.player.get_status("elem_terra") >= int(cond.get("terra", 0))
				and state.player.get_status("elem_aqua") >= int(cond.get("aqua", 0))
			)
		"combat_gold_gte":
			return state != null and state.player != null and state.player.get_status("combat_gold") >= int(cond.get("min", 1))
		"foresight_this_turn_gte":
			return state != null and state.foresight_count_this_turn >= int(cond.get("min", 1))
		"self_crust_gte":
			return state != null and state.player != null and state.player.get_status("crust") >= int(cond.get("min", 1))
		"has_unsheathed_sword":
			return state != null and state.unsheathed_swords >= int(cond.get("min", 1))
		"has_sheathed_sword":
			return state != null and state.sheathed_swords >= int(cond.get("min", 1))
		"has_any_sword":
			return state != null and state.get_total_intact_swords() >= int(cond.get("min", 1))
		"no_unsheathed_swords":
			return state != null and state.unsheathed_swords == 0
		"shattered_this_turn":
			return state != null and state.swords_shattered_turn >= int(cond.get("min", 1))
		"broken_blades_played_gte":
			var step_n: int = maxi(1, int(cond.get("min", 2)))
			return state != null and state.broken_blades_played_turn > 0 and (state.broken_blades_played_turn % step_n == 0)
		"always":
			return true
		_:
			return true
