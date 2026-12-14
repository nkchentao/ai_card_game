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
		"x_cost_double_if_4":
			var xp: int = int(ctx.get("x_paid", state.energy if state != null else 0))
			dynamic_count = xp * 2 if xp >= 4 else xp
		"x_star_cost":
			dynamic_count = int(ctx.get("x_star_paid", state.stars if state != null else 0))
		"exhaust_pile_count":
			dynamic_count = state.exhaust_pile.size() if state != null else 0
		"deck_name_contains":
			var kw: String = str(d.get("keyword", ""))
			dynamic_count = _count_cards_name_contains(state, kw)
		"target_status":
			var sid: String = str(d.get("status", ""))
			dynamic_count = target.get_status(sid) if target != null else 0
		"target_status_div":
			var sid: String = str(d.get("status", ""))
			var dv: int = maxi(1, int(d.get("divisor", 10)))
			dynamic_count = (target.get_status(sid) / dv) if target != null else 0
		"self_status":
			var sid: String = str(d.get("status", ""))
			dynamic_count = state.player.get_status(sid) if (state != null and state.player != null) else 0
		"hp_loss_count_combat":
			dynamic_count = state.hp_loss_count_combat if state != null else 0
		"card_bonus_damage":
			dynamic_count = card.bonus_damage if card != null else 0
		"card_bonus_block":
			dynamic_count = card.bonus_block if card != null else 0
		"last_exhausted_count":
			dynamic_count = int(ctx.get("last_exhausted_count", 0))
		"last_discarded_count":
			dynamic_count = int(ctx.get("last_discarded_count", 0))
		"discards_this_turn":
			dynamic_count = state.discards_this_turn if state != null else 0
		"attacks_played_this_turn":
			dynamic_count = state.attacks_played_this_turn if state != null else 0
		"skills_played_this_turn":
			dynamic_count = state.skills_played_this_turn if state != null else 0
		"cards_drawn_this_turn":
			dynamic_count = state.cards_drawn_this_turn if state != null else 0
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
		"alive_enemy_count":
			if state != null:
				for e in state.enemies:
					if e.is_alive():
						dynamic_count += 1
		"orb_count":
			dynamic_count = state.orbs.size() if state != null else 0
		"unique_orb_types":
			dynamic_count = state.get_unique_orb_types_count() if state != null else 0
		"lightning_channeled_combat":
			dynamic_count = state.lightning_channeled_combat if state != null else 0
		"energy_spent_this_turn":
			dynamic_count = state.energy_spent_this_turn if state != null else 0
		"energy_current":
			dynamic_count = state.energy if state != null else 0
		"stars":
			dynamic_count = state.stars if state != null else 0
		"stars_gained_this_turn":
			dynamic_count = state.stars_gained_this_turn if state != null else 0
		"stars_spent_this_turn":
			dynamic_count = state.stars_spent_this_turn if state != null else 0
		"deck_star_cost_count":
			dynamic_count = _count_star_cost_cards(state)
		"cards_generated_combat":
			dynamic_count = state.cards_generated_combat if state != null else 0
		"enemy_hits_this_turn":
			if state != null and target != null:
				dynamic_count = int(state.enemy_hits_this_turn.get(target.id, 0))
		"osty_hp":
			dynamic_count = state.osty_hp if (state != null and state.is_osty_alive()) else 0
		"osty_max_hp":
			dynamic_count = state.osty_max_hp if (state != null and state.osty_summoned) else 0
		"osty_attacks_this_turn":
			dynamic_count = state.osty_attacks_this_turn if state != null else 0
		"osty_attack_cards_in_deck":
			dynamic_count = _count_osty_attack_cards(state)
		"ethereal_played_combat":
			dynamic_count = state.ethereal_played_combat if state != null else 0
		"exhausted_souls_count":
			if state != null:
				for ec in state.exhaust_pile:
					if ec.definition.id == "soul":
						dynamic_count += 1
		"target_debuff_types":
			if target != null:
				for sid_k in target.statuses.keys():
					var sv_k: int = int(target.statuses[sid_k])
					if sv_k != 0 and StatusBadgeBar.is_debuff_status(str(sid_k), sv_k):
						dynamic_count += 1
		"target_all_debuffs_sum":
			if target != null:
				for d_sid in ["vulnerable", "weak", "frail", "poison", "doom", "debilitate", "strangle"]:
					dynamic_count += maxi(0, target.get_status(d_sid))
		"self_buff_types":
			if state != null and state.player != null:
				for sid_b in state.player.statuses.keys():
					var sb_s: String = str(sid_b)
					var sv_b: int = int(state.player.statuses[sid_b])
					if sv_b > 0 and not StatusBadgeBar.is_hidden_status(sb_s) and not StatusBadgeBar.is_debuff_status(sb_s, sv_b):
						dynamic_count += 1
		"missing_hp_div":
			if state != null and state.player != null:
				var miss_hp: int = maxi(0, state.player.max_hp - state.player.hp)
				var dv_m: int = maxi(1, int(d.get("divisor", 10)))
				dynamic_count = miss_hp / dv_m
		"zero_cost_played_this_turn":
			dynamic_count = state.zero_cost_played_this_turn if state != null else 0
		"self_debt":
			dynamic_count = state.player.get_status("debt") if (state != null and state.player != null) else 0
		"debts_taken_combat":
			dynamic_count = state.debts_taken_combat if state != null else 0
		"shuffles_this_combat":
			dynamic_count = state.shuffles_this_combat if state != null else 0
		"alt_chain_this_turn":
			dynamic_count = state.alt_chain_this_turn if state != null else 0
		"cards_played_this_turn":
			dynamic_count = state.cards_played_this_turn if state != null else 0
		"draw_pile_size":
			dynamic_count = state.draw_pile.size() if state != null else 0
		"discard_pile_size":
			dynamic_count = state.discard_pile.size() if state != null else 0
		"hand_total_cost":
			if state != null:
				for hc_t in state.hand:
					if hc_t != card and not hc_t.definition.unplayable:
						dynamic_count += maxi(0, hc_t.get_effective_cost(state))
		"leftmost_hand_cost":
			if state != null and not state.hand.is_empty():
				dynamic_count = maxi(0, state.hand[0].get_effective_cost(state))
		"rightmost_hand_cost":
			if state != null and not state.hand.is_empty():
				dynamic_count = maxi(0, state.hand[state.hand.size() - 1].get_effective_cost(state))
		"last_played_cost":
			dynamic_count = state.last_played_cost if state != null else 0
		"last_exhausted_cost":
			dynamic_count = int(ctx.get("last_exhausted_cost", 0))
		"last_discarded_cost":
			dynamic_count = int(ctx.get("last_discarded_cost", 0))
		"delayed_count":
			dynamic_count = state.delayed_effects.size() if state != null else 0
		"unbroken_block_last_turn":
			dynamic_count = state.unbroken_block_last_turn if state != null else 0
		"poker_pairs_this_turn":
			dynamic_count = state.poker_pairs_this_turn if state != null else 0
		"poker_straights_this_turn":
			dynamic_count = state.poker_straights_this_turn if state != null else 0
		"target_intent_damage":
			if target != null and state != null:
				var acts_ti: Variant = target.current_intent.get("actions", [])
				if acts_ti is Array:
					for ia_t in acts_ti:
						if ia_t is Dictionary and str((ia_t as Dictionary).get("type", "")) == "damage":
							var ph_t: int = DamageCalculator.calculate_attack_damage(int((ia_t as Dictionary).get("amount", 0)), target, state.player, null, state)
							var hn_t: int = maxi(1, int((ia_t as Dictionary).get("hits", 1)))
							dynamic_count += ph_t * hn_t
		"self_debuff_count":
			if state != null and state.player != null:
				for sk_d in state.player.statuses.keys():
					var sv_d: int = int(state.player.statuses[sk_d])
					if sv_d != 0 and StatusBadgeBar.is_debuff_status(str(sk_d), sv_d):
						dynamic_count += 1
		"arrows_available":
			dynamic_count = state.arrows_available if state != null else 0
		"max_arrows":
			dynamic_count = state.max_arrows if state != null else 1
		"target_impaled_arrows":
			dynamic_count = target.get_status("impaled_arrows") if target != null else 0
		"all_impaled_arrows_sum":
			if state != null:
				for e_ia in state.enemies:
					if e_ia.is_alive():
						dynamic_count += e_ia.get_status("impaled_arrows")
		"active_melodies_count":
			dynamic_count = state.get_active_melodies_count() if state != null else 0
		"arrows_dislodged_combat":
			dynamic_count = state.arrows_dislodged_combat if state != null else 0
		"ritual_consumed_combat":
			dynamic_count = state.ritual_consumed_combat if state != null else 0
		"blood_stained_paid_combat":
			dynamic_count = state.blood_stained_paid_combat if state != null else 0
		"hand_materials_count":
			dynamic_count = state.count_materials(false) if state != null else 0
		"stock_materials_count":
			dynamic_count = state.count_materials(true) if state != null else 0
		"materials_consumed_this_turn":
			dynamic_count = state.materials_consumed_this_turn if state != null else 0
		"materials_consumed_combat":
			dynamic_count = state.materials_consumed_combat if state != null else 0
		"card_charge":
			dynamic_count = card.charge_current if card != null else 0
		"active_runes_count":
			dynamic_count = state.runes.size() if state != null else 0
		"total_elements_sum":
			if state != null and state.player != null:
				dynamic_count = state.player.get_status("elem_ignis") + state.player.get_status("elem_terra") + state.player.get_status("elem_aqua")
		"runes_broken_combat":
			dynamic_count = state.runes_broken_combat if state != null else 0
		"combat_gold":
			dynamic_count = state.player.get_status("combat_gold") if (state != null and state.player != null) else 0
		"gold_spent_this_turn":
			dynamic_count = state.gold_spent_this_turn if state != null else 0
		"contracts_fulfilled_combat":
			dynamic_count = state.contracts_fulfilled_combat if state != null else 0
		"tools_in_deck_count":
			dynamic_count = _count_cards_by_id(state, "gambler_tool")
		"foresight_this_turn":
			dynamic_count = state.foresight_count_this_turn if state != null else 0
		"foresight_combat":
			dynamic_count = state.foresight_count_combat if state != null else 0
		"crust_consumed_combat":
			dynamic_count = state.crust_consumed_combat if state != null else 0
		"sheathed_swords":
			dynamic_count = state.sheathed_swords if state != null else 0
		"unsheathed_swords":
			dynamic_count = state.unsheathed_swords if state != null else 0
		"total_swords":
			dynamic_count = state.get_total_intact_swords() if state != null else 0
		"swords_shattered_combat":
			dynamic_count = state.swords_shattered_combat if state != null else 0
		"swords_unsheathed_turn":
			dynamic_count = state.swords_unsheathed_turn if state != null else 0
		"broken_blades_played_turn":
			dynamic_count = state.broken_blades_played_turn if state != null else 0
		"last_shattered_count":
			dynamic_count = int(ctx.get("last_shattered_count", 0))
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


static func _count_star_cost_cards(state: CombatState) -> int:
	if state == null:
		return 0
	var total: int = 0
	for pile in [state.draw_pile, state.hand, state.discard_pile, state.exhaust_pile]:
		for item in pile:
			var ci: CardInstance = item
			if ci.definition.star_cost > 0 or ci.definition.is_x_star_cost:
				total += 1
	return total


static func _count_osty_attack_cards(state: CombatState) -> int:
	if state == null:
		return 0
	var total: int = 0
	for pile in [state.draw_pile, state.hand, state.discard_pile, state.exhaust_pile]:
		for item in pile:
			var ci: CardInstance = item
			if ci.definition.is_osty_attack:
				total += 1
	return total


static func _count_cards_by_id(state: CombatState, target_id: String) -> int:
	if state == null or target_id.is_empty():
		return 0
	var total: int = 0
	for pile in [state.draw_pile, state.hand, state.discard_pile]:
		for item in pile:
			var ci: CardInstance = item
			if ci.definition.id == target_id:
				total += 1
	return total
