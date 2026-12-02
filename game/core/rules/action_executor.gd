class_name ActionExecutor
extends RefCounted

## ECA 动作层：所有通用原子动作的唯一实现，彻底隔离于具体卡牌 ID。


static func execute_actions(actions: Array, controller: CombatController, ctx: Dictionary, events: Array[Dictionary]) -> bool:
	## 返回 true 表示进入挂起交互状态（如玩家需手动选择 1 张手牌消耗/升级）
	for i in range(actions.size()):
		if controller.state.is_combat_over():
			return false
		var raw: Variant = actions[i]
		if not (raw is Dictionary):
			continue
		var eff: Dictionary = raw
		var remaining: Array = actions.slice(i + 1)
		var suspended: bool = _execute_single(eff, remaining, controller, ctx, events)
		if suspended:
			return true
	return false


static func _execute_single(eff: Dictionary, remaining_actions: Array, controller: CombatController, ctx: Dictionary, events: Array[Dictionary]) -> bool:
	var st: CombatState = controller.state
	var etype: String = str(eff.get("type", ""))
	var target_enemy: UnitState = ctx.get("target_enemy", st.get_primary_enemy())
	var card: CardInstance = ctx.get("card", null)

	match etype:
		"damage":
			var base_amt: int = ValueResolver.resolve_int(eff.get("amount", 0), st, ctx)
			if card != null and not bool(eff.get("ignore_card_bonus", false)):
				# 若表达式未显式包含 card_bonus_damage，则默认叠加升级/暴走/痛殴带来的本牌额外伤害
				var spec: Variant = eff.get("amount", 0)
				if not (spec is Dictionary and str((spec as Dictionary).get("source", "")) == "card_bonus_damage"):
					base_amt += card.bonus_damage
			var hits: int = maxi(0, ValueResolver.resolve_int(eff.get("hits", 1), st, ctx))
			var tgt_mode: String = str(eff.get("target", "enemy"))
			var on_kill: Array = eff.get("on_kill_actions", [])

			for _h in range(hits):
				if st.is_combat_over():
					break
				var victims: Array[UnitState] = _resolve_damage_targets(tgt_mode, target_enemy, controller, ctx)
				for victim in victims:
					if not victim.is_alive():
						continue
					var was_alive: bool = victim.is_alive()
					var final_dmg: int = DamageCalculator.calculate_attack_damage(base_amt, st.player, victim)
					controller.apply_attack_damage(st.player, victim, final_dmg, events)
					if was_alive and not victim.is_alive():
						if not on_kill.is_empty():
							execute_actions(on_kill, controller, ctx, events)
						controller.dispatch_trigger("on_enemy_killed", {
							"enemy_id": victim.id,
							"card_uid": card.uid if card != null else -1
						}, events)

		"block":
			var base_blk: int = ValueResolver.resolve_int(eff.get("amount", 0), st, ctx)
			var from_card: bool = (card != null)
			var final_blk: int = DamageCalculator.calculate_block_gain(base_blk, st.player)
			# 坚定不移（unmovable）：每回合第一次从卡牌获得护甲翻倍
			if from_card and st.player.get_status("unmovable") > 0 and not st.first_card_block_used_this_turn and final_blk > 0:
				st.first_card_block_used_this_turn = true
				final_blk *= 2
			if final_blk > 0:
				st.player.block += final_blk
				events.append({
					"type": "block_gained",
					"unit_id": st.player.id,
					"amount": final_blk,
					"total_block": st.player.block
				})
				controller.dispatch_trigger("on_block_gained", {
					"amount": final_blk,
					"from_card": from_card
				}, events)

		"apply_status":
			var sid: String = str(eff.get("status", ""))
			var amt: int = ValueResolver.resolve_int(eff.get("amount", 0), st, ctx)
			var tgt_str: String = str(eff.get("target", "self"))
			if amt == 0:
				return false
			if tgt_str == "self":
				controller.apply_status_to_unit(st.player, sid, amt, str(ctx.get("rule_id", "")), events)
			elif tgt_str == "all_enemies":
				for e in st.enemies:
					if e.is_alive():
						controller.apply_status_to_unit(e, sid, amt, str(ctx.get("rule_id", "")), events)
			else:
				if target_enemy != null and target_enemy.is_alive():
					controller.apply_status_to_unit(target_enemy, sid, amt, str(ctx.get("rule_id", "")), events)

		"multiply_status":
			var sid: String = str(eff.get("status", ""))
			var factor: int = maxi(2, int(eff.get("factor", 2)))
			var tgt_str: String = str(eff.get("target", "self"))
			var unit: UnitState = st.player if tgt_str == "self" else target_enemy
			if unit != null and unit.is_alive():
				var cur_v: int = unit.get_status(sid)
				if cur_v > 0:
					var delta: int = cur_v * (factor - 1)
					controller.apply_status_to_unit(unit, sid, delta, str(ctx.get("rule_id", "")), events)

		"lose_hp":
			var loss: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 0), st, ctx))
			var from_card: bool = bool(eff.get("from_card", true))
			controller.apply_direct_hp_loss(st.player, loss, from_card, events)

		"heal_hp":
			var heal: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 0), st, ctx))
			if heal > 0 and st.player.is_alive():
				var before: int = st.player.hp
				st.player.hp = mini(st.player.max_hp, st.player.hp + heal)
				events.append({
					"type": "hp_healed",
					"unit_id": st.player.id,
					"amount": st.player.hp - before,
					"unit_hp": st.player.hp
				})

		"gain_max_hp":
			var inc: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 0), st, ctx))
			if inc > 0:
				st.player.max_hp += inc
				st.player.hp += inc
				events.append({
					"type": "max_hp_gained",
					"unit_id": st.player.id,
					"amount": inc,
					"max_hp": st.player.max_hp,
					"unit_hp": st.player.hp
				})

		"gain_energy":
			var gain: int = ValueResolver.resolve_int(eff.get("amount", 0), st, ctx)
			if gain != 0:
				st.energy = maxi(0, st.energy + gain)
				events.append({
					"type": "energy_changed",
					"delta": gain,
					"energy": st.energy
				})

		"draw":
			var cnt: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 0), st, ctx))
			controller.draw_cards(cnt, events)

		"draw_until_non_attack":
			var guard: int = 0
			while guard < CombatState.MAX_HAND_SIZE and st.hand.size() < CombatState.MAX_HAND_SIZE:
				guard += 1
				var drawn: CardInstance = controller.draw_single_card(events)
				if drawn == null:
					break
				if drawn.definition.type != "attack":
					break

		"exhaust_hand_and_draw":
			## 兼容 Phase 1 简写语法：转为标准选牌消耗 + 抽牌
			var draw_cnt: int = int(eff.get("draw_count", 2))
			var followup: Array = [{"type": "draw", "amount": draw_cnt}]
			followup.append_array(remaining_actions)
			return _handle_exhaust_hand("choose", 1, false, followup, controller, ctx, events)

		"exhaust_hand":
			var mode: String = str(eff.get("mode", "choose")) # choose | random | all | non_attack | random_attack
			var cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var inherit_dmg: bool = bool(eff.get("add_damage_to_self", false))
			return _handle_exhaust_hand(mode, cnt, inherit_dmg, remaining_actions, controller, ctx, events)

		"play_top_draw":
			var cnt: int = maxi(0, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var force_exhaust: bool = bool(eff.get("exhaust_played", false))
			for _k in range(cnt):
				if st.is_combat_over():
					break
				controller.play_top_draw_card(force_exhaust, events)

		"add_copy_to_pile":
			var pile: String = str(eff.get("pile", "discard")) # discard | hand | draw
			var copy_def: CardDefinition = null
			if eff.has("card_id"):
				copy_def = controller.card_db.get_card(str(eff["card_id"]))
			elif card != null:
				copy_def = card.definition
			elif ctx.has("event") and (ctx["event"] as Dictionary).has("card_id"):
				copy_def = controller.card_db.get_card(str((ctx["event"] as Dictionary)["card_id"]))
			if copy_def != null:
				controller.create_card_into_pile(copy_def, pile, bool(eff.get("free_this_turn", false)), events)

		"generate_random_card":
			var filter_type: String = str(eff.get("card_type", "any"))
			var cnt: int = maxi(0, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var free_turn: bool = bool(eff.get("free_this_turn", false))
			var gen_upg: bool = bool(eff.get("upgraded", false))
			var pile: String = str(eff.get("pile", "hand"))
			for _k in range(cnt):
				var picked: CardDefinition = controller.pick_random_card_def(filter_type)
				if picked != null:
					controller.create_card_into_pile(picked, pile, free_turn, events, gen_upg)

		"transform_hand_cards":
			var match_type: String = str(eff.get("match_type", "attack"))
			var into_id: String = str(eff.get("into_card_id", "giant_rock"))
			var into_upg: bool = bool(eff.get("upgraded", false))
			var into_def: CardDefinition = controller.card_db.get_card(into_id)
			if into_def != null:
				for i in range(st.hand.size()):
					if st.hand[i].definition.type == match_type:
						var old_uid: int = st.hand[i].uid
						var old_name: String = st.hand[i].get_display_name()
						var new_inst := CardInstance.new(old_uid, into_def, into_upg)
						st.hand[i] = new_inst
						events.append({
							"type": "card_transformed",
							"card_uid": old_uid,
							"from_card_name": old_name,
							"into_card_id": into_def.id,
							"into_card_name": new_inst.get_display_name()
						})

		"move_discard_to_top_draw":
			if not st.discard_pile.is_empty():
				var picked: CardInstance = st.discard_pile.pop_back()
				st.draw_pile.append(picked)
				events.append({
					"type": "card_moved_to_draw_top",
					"card_id": picked.definition.id,
					"card_name": picked.definition.name
				})

		"move_discard_random_to_hand":
			var match_type: String = str(eff.get("card_type", "attack"))
			var do_upgrade: bool = bool(eff.get("upgrade", false))
			var candidates: Array[CardInstance] = []
			for c in st.discard_pile:
				if match_type == "any" or c.definition.type == match_type:
					candidates.append(c)
			if not candidates.is_empty() and st.hand.size() < CombatState.MAX_HAND_SIZE:
				var idx: int = controller.rng.randi_range(0, candidates.size() - 1)
				var chosen: CardInstance = candidates[idx]
				st.discard_pile.erase(chosen)
				if do_upgrade:
					chosen.upgrade_in_combat()
				st.hand.append(chosen)
				events.append({
					"type": "card_drawn",
					"card_id": chosen.definition.id,
					"card_name": chosen.get_display_name(),
					"card_uid": chosen.uid
				})

		"upgrade_hand":
			var mode: String = str(eff.get("mode", "choose"))
			var upgradable: Array[CardInstance] = []
			for c in st.hand:
				if not c.upgraded:
					upgradable.append(c)
			if upgradable.is_empty():
				return false
			if mode == "all":
				for c in upgradable:
					c.upgrade_in_combat()
			else:
				# 优先弹窗让玩家选 1 张手牌升级（仅 1 张可升级时直接升级免多点）
				if upgradable.size() == 1:
					upgradable[0].upgrade_in_combat()
				else:
					st.phase = CombatState.Phase.PENDING_HAND_CHOICE
					st.pending_hand_choice = {
						"choice_kind": "upgrade",
						"source_card": card,
						"remaining_actions": remaining_actions.duplicate(true),
						"ctx": ctx.duplicate(false),
						"prompt": "请选择 1 张手牌进行本场升级（伤害/护甲提升）"
					}
					events.append({"type": "hand_choice_required", "choice_kind": "upgrade"})
					return true

		"modify_self_bonus_damage":
			if card != null:
				card.bonus_damage += ValueResolver.resolve_int(eff.get("amount", 5), st, ctx)

		"register_rule":
			controller.rule_engine.register_rule(eff)
			var status_mirror: String = str(eff.get("status_icon", ""))
			if not status_mirror.is_empty():
				controller.apply_status_to_unit(st.player, status_mirror, maxi(1, int(eff.get("stacks", 1))), "rule", events)

		"conditional":
			var conds: Array = eff.get("conditions", [])
			if ConditionEvaluator.evaluate_all(conds, st, ctx):
				return execute_actions(eff.get("then_actions", []), controller, ctx, events)
			else:
				var else_acts: Array = eff.get("else_actions", [])
				if not else_acts.is_empty():
					return execute_actions(else_acts, controller, ctx, events)

		"play_random_hand_attack":
			var attacks: Array[CardInstance] = []
			for c in st.hand:
				if c.definition.type == "attack":
					attacks.append(c)
			if not attacks.is_empty():
				var picked: CardInstance = attacks[controller.rng.randi_range(0, attacks.size() - 1)]
				controller.play_card_free_from_hand(picked, events)

		"play_triggered_card":
			var ev_data: Dictionary = ctx.get("event", {})
			var trig_card: CardInstance = ev_data.get("card_instance", null)
			if trig_card != null and st.hand.has(trig_card):
				controller.play_card_free_from_hand(trig_card, events)

		"repeat_triggered_card":
			var ev_data: Dictionary = ctx.get("event", {})
			var trig_card: CardInstance = ev_data.get("card_instance", null)
			if trig_card != null and not bool(ev_data.get("is_repeat", false)):
				var rep_ctx: Dictionary = {
					"card": trig_card,
					"target_enemy": target_enemy,
					"x_paid": int(ev_data.get("x_paid", 0)),
					"is_repeat": true
				}
				execute_actions(trig_card.get_active_effects(), controller, rep_ctx, events)

	return false


static func _handle_exhaust_hand(
		mode: String,
		count: int,
		inherit_damage: bool,
		remaining_actions: Array,
		controller: CombatController,
		ctx: Dictionary,
		events: Array[Dictionary]
	) -> bool:
	var st: CombatState = controller.state
	var source_card: CardInstance = ctx.get("card", null)

	if mode == "choose":
		if st.hand.is_empty():
			ctx["last_exhausted_count"] = 0
			return false
		st.phase = CombatState.Phase.PENDING_HAND_CHOICE
		st.pending_hand_choice = {
			"choice_kind": "exhaust",
			"source_card": source_card,
			"remaining_actions": remaining_actions.duplicate(true),
			"ctx": ctx.duplicate(false),
			"prompt": "请选择 1 张手牌进行消耗"
		}
		events.append({
			"type": "hand_choice_required",
			"choice_kind": "exhaust",
			"source_card_name": source_card.definition.name if source_card != null else ""
		})
		return true

	var to_exhaust: Array[CardInstance] = []
	match mode:
		"all":
			to_exhaust = st.hand.duplicate()
		"non_attack":
			for c in st.hand:
				if c.definition.type != "attack":
					to_exhaust.append(c)
		"random":
			var pool: Array[CardInstance] = st.hand.duplicate()
			for _k in range(mini(count, pool.size())):
				var idx: int = controller.rng.randi_range(0, pool.size() - 1)
				to_exhaust.append(pool[idx])
				pool.remove_at(idx)
		"random_attack":
			var attacks: Array[CardInstance] = []
			for c in st.hand:
				if c.definition.type == "attack":
					attacks.append(c)
			for _k in range(mini(count, attacks.size())):
				var idx: int = controller.rng.randi_range(0, attacks.size() - 1)
				to_exhaust.append(attacks[idx])
				attacks.remove_at(idx)

	var exhausted_cnt: int = 0
	for c in to_exhaust:
		if inherit_damage and source_card != null:
			source_card.bonus_damage += c.definition.get_base_damage(c.upgraded) + c.bonus_damage
		controller.exhaust_card_from_hand(c, mode, events)
		exhausted_cnt += 1

	ctx["last_exhausted_count"] = exhausted_cnt
	return false


static func _resolve_damage_targets(mode: String, preferred: UnitState, controller: CombatController, ctx: Dictionary = {}) -> Array[UnitState]:
	var alive: Array[UnitState] = []
	for e in controller.state.enemies:
		if e.is_alive():
			alive.append(e)
	if alive.is_empty():
		return []
	match mode:
		"all_enemies":
			return alive
		"random_enemy":
			var idx: int = controller.rng.randi_range(0, alive.size() - 1)
			return [alive[idx]]
		"attacker":
			var ev: Variant = ctx.get("event", {})
			if ev is Dictionary and (ev as Dictionary).has("attacker_id"):
				var aid: String = str((ev as Dictionary)["attacker_id"])
				for e in alive:
					if e.id == aid:
						return [e]
			return [alive[0]]
		_:
			if preferred != null and preferred.is_alive():
				return [preferred]
			return [alive[0]]
