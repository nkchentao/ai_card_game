class_name ValueResolver
extends RefCounted

## ECA 数值层：将 JSON 中的常量或动态数值表达式求值为精确整数（彻底解耦公式与具体卡牌）。


static func resolve_int(spec: Variant, state: CombatState, ctx: Dictionary = {}) -> int:
	if spec is int:
		return spec
	if spec is float:
		return int(spec)
	if not (spec is Dictionary):
		return 0

	var d: Dictionary = spec
	var src: String = str(d.get("source", "const"))
	var base_val: int = int(d.get("base", d.get("value", 0)))
	var mult: int = int(d.get("mult", 1))
	var card: CardInstance = ctx.get("card", null)
	var target: UnitState = ctx.get("target_enemy", null)
	if target == null and state != null and not bool(ctx.get("no_fallback_target", false)):
		target = state.get_primary_enemy()

	var dynamic_count: int = 0
	match src:
		"const":
			return base_val
		"self_block":
			dynamic_count = state.player.block if (state != null and state.player != null) else 0
		"x_cost":
			dynamic_count = int(ctx.get("x_paid", state.energy if state != null else 0))
		"exhaust_pile_count":
			dynamic_count = state.exhaust_pile.size() if state != null else 0
		"deck_name_contains":
			var kw: String = str(d.get("keyword", ""))
			dynamic_count = _count_cards_name_contains(state, kw)
		"target_status":
			var sid: String = str(d.get("status", ""))
			dynamic_count = target.get_status(sid) if target != null else 0
		"self_status":
			var sid: String = str(d.get("status", ""))
			dynamic_count = state.player.get_status(sid) if (state != null and state.player != null) else 0
		"hp_loss_count_combat":
			dynamic_count = state.hp_loss_count_combat if state != null else 0
		"card_bonus_damage":
			dynamic_count = card.bonus_damage if card != null else 0
		"last_exhausted_count":
			dynamic_count = int(ctx.get("last_exhausted_count", 0))
		"last_discarded_count":
			dynamic_count = int(ctx.get("last_discarded_count", 0))
		"discards_this_turn":
			dynamic_count = state.discards_this_turn if state != null else 0
		"attacks_played_this_turn":
			dynamic_count = state.attacks_played_this_turn if state != null else 0
		"cards_drawn_this_combat":
			dynamic_count = state.cards_drawn_this_combat if state != null else 0
		"hand_size":
			dynamic_count = state.hand.size() if state != null else 0
		"hand_skill_count":
			if state != null:
				for h in state.hand:
					if h.definition.type == "skill":
						dynamic_count += 1
		"all_enemies_poison_sum":
			if state != null:
				for e in state.enemies:
					if e.is_alive():
						dynamic_count += e.get_status("poison")
		"event_value":
			var key: String = str(d.get("key", "amount"))
			var ev: Dictionary = ctx.get("event", {})
			dynamic_count = int(ev.get(key, 0))
		_:
			return base_val

	var total: int = base_val + dynamic_count * mult
	if bool(d.get("add_card_bonus", false)) and card != null:
		total += card.bonus_damage
	if bool(d.get("allow_negative", false)):
		return total
	return maxi(0, total)


static func _count_cards_name_contains(state: CombatState, keyword: String) -> int:
	if state == null or keyword.is_empty():
		return 0
	var total: int = 0
	for pile in [state.draw_pile, state.hand, state.discard_pile, state.exhaust_pile]:
		for item in pile:
			var ci: CardInstance = item
			if ci.definition.name.contains(keyword):
				total += 1
	return total
