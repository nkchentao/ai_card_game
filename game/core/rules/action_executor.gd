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
		# 每完成一步原子动作（且斩杀回调 on_kill 已在 _execute_single 内执行完毕）后立即检查胜负，
		# 避免击杀最后一只怪后还继续触发选牌弃置/消耗挂起或抽牌导致卡死在死怪画面！
		if controller.check_combat_end(events):
			return false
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
			# 刀扇（fan_of_knives）：小刀目标动态切换为全体敌人
			if card != null and card.get_effective_target(st) == "all_enemies" and tgt_mode == "enemy":
				tgt_mode = "all_enemies"
			var on_kill: Array = eff.get("on_kill_actions", [])

			for _h in range(hits):
				if st.is_combat_over():
					break
				var victims: Array[UnitState] = _resolve_damage_targets(tgt_mode, target_enemy, controller, ctx)
				var aoe_meta: Dictionary = {}
				if tgt_mode == "all_enemies":
					aoe_meta = {
						"is_aoe": true,
						"aoe_wave": _h,
						"aoe_card_id": card.definition.id if card != null else str(ctx.get("rule_id", ""))
					}
				for victim in victims:
					if not victim.is_alive():
						continue
					var was_alive: bool = victim.is_alive()
					var final_dmg: int = DamageCalculator.calculate_attack_damage(base_amt, st.player, victim, card, st)
					var prev_hp: int = victim.hp
					controller.apply_attack_damage(st.player, victim, final_dmg, events, aoe_meta)
					var dealt_hp: int = maxi(0, prev_hp - victim.hp)
					st.enemy_hits_this_turn[victim.id] = int(st.enemy_hits_this_turn.get(victim.id, 0)) + 1
					if bool(eff.get("apply_doom_equal_damage", false)) and final_dmg > 0 and victim.is_alive():
						controller.apply_status_to_unit(victim, "doom", final_dmg, "blight_strike", events)
					if st.player.get_status("reaper_form") > 0 and dealt_hp > 0 and victim.is_alive():
						controller.apply_status_to_unit(victim, "doom", dealt_hp, "reaper_form", events)
					if st.player.get_status("monarchs_gaze") > 0 and victim.is_alive():
						controller.apply_status_to_unit(victim, "temp_strength_down", st.player.get_status("monarchs_gaze"), "monarchs_gaze", events)
					if was_alive and not victim.is_alive():
						if not on_kill.is_empty():
							execute_actions(on_kill, controller, ctx, events)
						controller.dispatch_trigger("on_enemy_killed", {
							"enemy_id": victim.id,
							"card_uid": card.uid if card != null else -1
						}, events)
			if card != null and not card.definition.is_osty_attack and st.player.get_status("vigor") > 0:
				var cur_vig: int = st.player.get_status("vigor")
				var kept_vig: int = int(cur_vig / 2) if st.player.get_status("half_vigor_retain") > 0 else 0
				st.player.set_status("vigor", kept_vig)
				events.append({"type": "status_changed", "unit_id": st.player.id, "status": "vigor", "delta": kept_vig - cur_vig, "value": kept_vig, "trigger": "vigor_consumed"})

		"block":
			var base_blk: int = ValueResolver.resolve_int(eff.get("amount", 0), st, ctx)
			var from_card: bool = (card != null)
			if from_card and not bool(eff.get("ignore_card_bonus", false)):
				var bspec: Variant = eff.get("amount", 0)
				if not (bspec is Dictionary and str((bspec as Dictionary).get("source", "")) == "card_bonus_block"):
					base_blk += card.bonus_block
			if from_card and card.enhance_stacks > 0:
				base_blk = int(round(float(base_blk) * (1.0 + 0.5 * float(card.enhance_stacks))))
			# 《杀戮尖塔》核心规则：只有从打出的卡牌自身获得的格挡才受敏捷(Dexterity)/脆弱(Frail)/双倍格挡加成；
			# 能力与被动规则触发的格挡（如余像、无惧疼痛、狂怒、绯红披风等，from_card == false）不受敏捷与脆弱影响，精确获得原始数值！
			var final_blk: int = DamageCalculator.calculate_block_gain(base_blk, st.player) if from_card else maxi(0, base_blk)
			# 坚定不移（unmovable）：每回合第一次从卡牌获得护甲翻倍；臂甲/佩尔的士兵翻倍
			if from_card and st.player.get_status("unmovable") > 0 and not st.first_card_block_used_this_turn and final_blk > 0:
				st.first_card_block_used_this_turn = true
				final_blk *= 2
			if from_card and final_blk > 0 and RelicEffectEngine.consume_card_block_double(st, events):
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
			elif tgt_str == "random_enemy":
				var reps: int = maxi(1, ValueResolver.resolve_int(eff.get("hits", 1), st, ctx))
				for _r in range(reps):
					var rnd_e: UnitState = controller._pick_random_alive_enemy()
					if rnd_e != null and rnd_e.is_alive():
						controller.apply_status_to_unit(rnd_e, sid, amt, str(ctx.get("rule_id", "")), events)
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
			controller.begin_draw_batch()
			while guard < CombatState.MAX_HAND_SIZE and st.hand.size() < CombatState.MAX_HAND_SIZE:
				guard += 1
				var drawn: CardInstance = controller.draw_single_card(events)
				if drawn == null:
					break
				if drawn.definition.type != "attack":
					break
			controller.end_draw_batch(events)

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
						controller.on_card_generated_in_combat(into_def, events)

		"move_discard_to_top_draw":
			if st.discard_pile.is_empty():
				return false
			if st.discard_pile.size() == 1:
				var picked: CardInstance = st.discard_pile.pop_back()
				st.draw_pile.append(picked)
				events.append({
					"type": "card_moved_to_draw_top",
					"card_id": picked.definition.id,
					"card_name": picked.get_display_name()
				})
			else:
				st.phase = CombatState.Phase.PENDING_HAND_CHOICE
				st.pending_hand_choice = {
					"choice_source": "discard",
					"choice_kind": "discard_to_top_draw",
					"select_count": 1,
					"source_card": card,
					"remaining_actions": remaining_actions.duplicate(true),
					"ctx": ctx.duplicate(false),
					"prompt": "请从弃牌堆中选择 1 张牌放回抽牌堆顶"
				}
				events.append({"type": "hand_choice_required", "choice_source": "discard", "choice_kind": "discard_to_top_draw", "select_count": 1})
				return true

		"move_discard_random_to_hand":
			var match_type: String = str(eff.get("card_type", "attack"))
			var do_upgrade: bool = bool(eff.get("upgrade", false))
			var move_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			for _mc in range(move_cnt):
				if st.hand.size() >= CombatState.MAX_HAND_SIZE:
					break
				var candidates: Array[CardInstance] = []
				for c in st.discard_pile:
					if match_type == "any" or c.definition.type == match_type:
						candidates.append(c)
				if candidates.is_empty():
					break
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
						"select_count": 1,
						"filter_upgradable": true,
						"source_card": card,
						"remaining_actions": remaining_actions.duplicate(true),
						"ctx": ctx.duplicate(false),
						"prompt": "请从手牌中选择 1 张进行本场升级"
					}
					events.append({"type": "hand_choice_required", "choice_kind": "upgrade"})
					return true

		"modify_self_bonus_damage":
			if card != null:
				card.bonus_damage += ValueResolver.resolve_int(eff.get("amount", eff.get("delta", 5)), st, ctx)

		"register_rule":
			var reg_spec: Dictionary = eff.duplicate(true)
			if card != null:
				reg_spec["created_by_card_uid"] = card.uid
			controller.rule_engine.register_rule(reg_spec)
			controller.sync_rule_status_icons(events)

		"conditional":
			var conds: Array = eff.get("conditions", [])
			if ConditionEvaluator.evaluate_all(conds, st, ctx):
				return execute_actions(eff.get("then_actions", eff.get("then", [])), controller, ctx, events)
			else:
				var else_acts: Array = eff.get("else_actions", eff.get("else", []))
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
				controller.queue_or_play_triggered_card(trig_card, events)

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
				execute_actions(trig_card.get_active_effects(st), controller, rep_ctx, events)

		"discard_hand":
			var d_mode: String = str(eff.get("mode", "choose")) # choose | random | all
			var d_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			return _handle_discard_hand(d_mode, d_cnt, remaining_actions, controller, ctx, events)

		"add_named_card_to_hand":
			var cid_add: String = str(eff.get("card_id", "shiv"))
			var cnt_add: int = maxi(0, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var upg_add: bool = bool(eff.get("upgraded", false))
			var free_add: bool = bool(eff.get("free_this_turn", false))
			var add_def: CardDefinition = controller.card_db.get_card(cid_add)
			if add_def != null:
				for _a in range(cnt_add):
					controller.create_card_into_pile(add_def, "hand", free_add, events, upg_add)

		"trigger_poison":
			var p_tgt: String = str(eff.get("target", "all_enemies"))
			if p_tgt == "all_enemies":
				var p_meta: Dictionary = {
					"is_aoe": true,
					"aoe_wave": 0,
					"aoe_card_id": card.definition.id if card != null else "outbreak"
				}
				for e in st.enemies:
					if e.is_alive() and e.get_status("poison") > 0:
						controller.trigger_enemy_poison_once(e, false, events, p_meta)
			elif target_enemy != null and target_enemy.is_alive() and target_enemy.get_status("poison") > 0:
				controller.trigger_enemy_poison_once(target_enemy, false, events)

		"strip_block":
			if target_enemy != null and target_enemy.is_alive():
				target_enemy.block = 0

		"make_hand_free_turn":
			for hc in st.hand:
				hc.free_this_turn = true

		"play_exhausted_by_name":
			var kw_name: String = str(eff.get("keyword", "小刀"))
			var do_upg: bool = bool(eff.get("upgrade_first", false))
			var matches: Array[CardInstance] = []
			for ec in st.exhaust_pile:
				if ec.definition.name.contains(kw_name):
					matches.append(ec)
			for mc in matches:
				if st.is_combat_over() or target_enemy == null or not target_enemy.is_alive():
					break
				if do_upg:
					mc.upgrade_in_combat()
				var mctx: Dictionary = {"card": mc, "target_enemy": target_enemy, "x_paid": 0}
				execute_actions(mc.get_active_effects(st), controller, mctx, events)

		"draw_and_retain":
			var dr_cnt: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 1), st, ctx))
			controller.begin_draw_batch()
			for _di in range(dr_cnt):
				var drawn_c: CardInstance = controller.draw_single_card(events)
				if drawn_c != null:
					drawn_c.retain_this_turn = true
			controller.end_draw_batch(events)

		"draw_and_if_type":
			var want_type: String = str(eff.get("card_type", "skill"))
			controller.begin_draw_batch()
			var drawn_one: CardInstance = controller.draw_single_card(events)
			if drawn_one != null and drawn_one.definition.type == want_type:
				execute_actions(eff.get("then_actions", []), controller, ctx, events)
			controller.end_draw_batch(events)

		"modify_self_cost":
			if card != null:
				card.combat_cost_modifier += int(eff.get("delta", -1))

		"grant_hand_sly":
			var want_t: String = str(eff.get("card_type", "skill"))
			var cands: Array[CardInstance] = []
			for hc in st.hand:
				if (want_t == "any" or hc.definition.type == want_t) and not hc.is_sly(st):
					cands.append(hc)
			if cands.size() == 1:
				cands[0].sly_this_turn = true
			elif cands.size() > 1:
				st.phase = CombatState.Phase.PENDING_HAND_CHOICE
				st.pending_hand_choice = {
					"choice_kind": "grant_sly",
					"select_count": 1,
					"filter_type": want_t,
					"source_card": card,
					"remaining_actions": remaining_actions.duplicate(true),
					"ctx": ctx.duplicate(false),
					"prompt": "请从手牌中选择 1 张技能牌在本回合赋予【奇巧】"
				}
				events.append({"type": "hand_choice_required", "choice_kind": "grant_sly"})
				return true

		"grant_triggered_card_sly":
			var ev_d: Dictionary = ctx.get("event", {})
			var tc: CardInstance = ev_d.get("card_instance", null)
			if tc != null:
				tc.sly_combat = true

		"schedule_copy_next_turn":
			var copy_cnt: int = maxi(1, int(eff.get("count", 3)))
			if st.hand.is_empty():
				return false
			if st.hand.size() == 1:
				var only_c: CardInstance = st.hand[0]
				st.next_turn_pending_cards.append({"card_id": only_c.definition.id, "upgraded": only_c.upgraded, "count": copy_cnt})
			else:
				st.phase = CombatState.Phase.PENDING_HAND_CHOICE
				st.pending_hand_choice = {
					"choice_kind": "nightmare",
					"select_count": 1,
					"copy_count": copy_cnt,
					"source_card": card,
					"remaining_actions": remaining_actions.duplicate(true),
					"ctx": ctx.duplicate(false),
					"prompt": "请从手牌中选择 1 张：下回合将 %d 张复制品加入手牌" % copy_cnt
				}
				events.append({"type": "hand_choice_required", "choice_kind": "nightmare"})
				return true

		"echo_on_kill":
			var e_amt: int = ValueResolver.resolve_int(eff.get("amount", 10), st, ctx)
			if card != null:
				e_amt += card.bonus_damage
			var wave_guard: int = 0
			var pending_waves: int = 1
			while pending_waves > 0 and wave_guard < 8 and not st.is_combat_over():
				pending_waves -= 1
				wave_guard += 1
				var kills_this_wave: int = 0
				for v in st.enemies:
					if not v.is_alive():
						continue
					var fd: int = DamageCalculator.calculate_attack_damage(e_amt, st.player, v, card, st)
					controller.apply_attack_damage(st.player, v, fd, events)
					if not v.is_alive():
						kills_this_wave += 1
				pending_waves += kills_this_wave

		# === 故障机器人（Defect）：充能球与通用动作 ===
		"channel_orb":
			var orb_t: String = str(eff.get("orb_type", "lightning"))
			var orb_cnt: int = maxi(0, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			for _oc in range(orb_cnt):
				if st.is_combat_over():
					break
				var resolved_t: String = orb_t
				if resolved_t == "random":
					var pool_o: Array[String] = ["lightning", "frost", "dark", "plasma", "glass"]
					resolved_t = pool_o[controller.rng.randi_range(0, pool_o.size() - 1)]
				controller.channel_orb(resolved_t, events)

		"evoke_orb":
			var ev_times: int = maxi(0, ValueResolver.resolve_int(eff.get("times", 1), st, ctx))
			var from_left: bool = bool(eff.get("from_left", false))
			if ev_times > 0:
				controller.evoke_front_orb(ev_times, events, from_left)

		"evoke_all_orbs":
			var ev_all_times: int = maxi(1, ValueResolver.resolve_int(eff.get("times", 1), st, ctx))
			controller.evoke_all_orbs(ev_all_times, events)

		"add_orb_slots":
			var delta_slots: int = ValueResolver.resolve_int(eff.get("amount", 1), st, ctx)
			controller.modify_orb_slots(delta_slots, events)

		"trigger_orb_passives":
			var filter_o: String = str(eff.get("orb_type", eff.get("filter", "front"))) # front | all | lightning | dark | frost
			var t_times: int = maxi(1, ValueResolver.resolve_int(eff.get("times", 1), st, ctx))
			for _tt in range(t_times):
				if st.is_combat_over():
					break
				controller.trigger_orb_passives(filter_o, target_enemy, events)

		"double_energy":
			if st.energy > 0:
				var d_en: int = st.energy
				st.energy += d_en
				events.append({"type": "energy_changed", "delta": d_en, "energy": st.energy})

		"reboot_deck":
			var rb_draw: int = maxi(0, ValueResolver.resolve_int(eff.get("draw_count", 4), st, ctx))
			var rb_moved: int = st.hand.size() + st.discard_pile.size()
			while not st.hand.is_empty():
				st.draw_pile.append(st.hand.pop_back())
			while not st.discard_pile.is_empty():
				st.draw_pile.append(st.discard_pile.pop_back())
			controller.rng.shuffle_array(st.draw_pile)
			st.shuffles_this_combat += 1
			events.append({"type": "deck_reshuffled", "draw_pile_size": st.draw_pile.size(), "shuffles": st.shuffles_this_combat})
			if not st.is_combat_over():
				controller.dispatch_trigger("on_deck_shuffled", {"shuffles": st.shuffles_this_combat, "moved": rb_moved}, events)
				RelicEffectEngine.on_deck_shuffled(controller, events)
			controller.draw_cards(rb_draw, events)

		"return_zero_cost_from_discard":
			var moved_z: Array[CardInstance] = []
			for dc in st.discard_pile:
				if dc.get_effective_cost(st) == 0 and not dc.definition.unplayable:
					moved_z.append(dc)
			for mc in moved_z:
				if st.hand.size() >= CombatState.MAX_HAND_SIZE:
					break
				st.discard_pile.erase(mc)
				st.hand.append(mc)
				events.append({"type": "card_drawn", "card_id": mc.definition.id, "card_name": mc.get_display_name(), "card_uid": mc.uid})

		"scrape_draw":
			var sc_cnt: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 4), st, ctx))
			controller.begin_draw_batch()
			for _si in range(sc_cnt):
				var dr: CardInstance = controller.draw_single_card(events)
				if dr == null:
					break
				if dr.get_effective_cost(st) != 0 and st.hand.has(dr):
					controller.discard_card_from_hand(dr, events)
			controller.end_draw_batch(events)

		"play_random_draw_attack":
			var draw_atks: Array[CardInstance] = []
			for c in st.draw_pile:
				if c.definition.type == "attack":
					draw_atks.append(c)
			if not draw_atks.is_empty():
				var pa: CardInstance = draw_atks[controller.rng.randi_range(0, draw_atks.size() - 1)]
				st.draw_pile.erase(pa)
				var r_tgt: UnitState = controller._pick_random_alive_enemy()
				controller._execute_card_play_pipeline(pa, r_tgt, 0, st.energy if pa.definition.is_x_cost else 0, false, events)

		"exhaust_all_status_and_damage":
			var per_dmg: int = ValueResolver.resolve_int(eff.get("amount", 8), st, ctx)
			var ex_cnt: int = 0
			for pile_idx in range(3):
				var pile_ref: Array[CardInstance] = st.hand if pile_idx == 0 else (st.draw_pile if pile_idx == 1 else st.discard_pile)
				var to_rm: Array[CardInstance] = []
				for pc in pile_ref:
					if pc.definition.type == "status" or pc.definition.id in ["m2_tok_slag", "m2_tok_omen"]:
						to_rm.append(pc)
				for rc in to_rm:
					pile_ref.erase(rc)
					controller._move_card_to_exhaust(rc, "flak_cannon", events)
					ex_cnt += 1
			for _fi in range(ex_cnt):
				if st.is_combat_over():
					break
				var rv: UnitState = controller._pick_random_alive_enemy()
				if rv != null and rv.is_alive():
					var fd2: int = DamageCalculator.calculate_attack_damage(per_dmg, st.player, rv, card, st)
					controller.apply_attack_damage(st.player, rv, fd2, events)

		"transform_status_in_hand":
			var into_st_id: String = str(eff.get("into_card_id", "fuel"))
			var into_st_def: CardDefinition = controller.card_db.get_card(into_st_id)
			var into_st_upg: bool = bool(eff.get("upgraded", false))
			if into_st_def != null:
				for i in range(st.hand.size()):
					if st.hand[i].definition.type == "status" or st.hand[i].definition.id in ["m2_tok_slag", "m2_tok_omen"]:
						var old_uid: int = st.hand[i].uid
						var old_name: String = st.hand[i].get_display_name()
						var ni := CardInstance.new(old_uid, into_st_def, into_st_upg)
						st.hand[i] = ni
						events.append({"type": "card_transformed", "card_uid": old_uid, "from_card_name": old_name, "into_card_id": into_st_def.id, "into_card_name": ni.get_display_name()})
						controller.on_card_generated_in_combat(into_st_def, events)

		"add_self_zero_copy_discard":
			if card != null:
				var zc: CardInstance = controller.create_card_into_pile(card.definition, "discard", false, events, card.upgraded)
				if zc != null:
					zc.combat_cost_modifier = -zc.get_base_cost(st)

		"modify_self_bonus_block":
			if card != null:
				card.bonus_block += ValueResolver.resolve_int(eff.get("amount", eff.get("delta", 3)), st, ctx)

		"add_claw_bonus":
			st.claw_bonus_combat += ValueResolver.resolve_int(eff.get("amount", 2), st, ctx)

		# === 储君（Regent）：星星与铸造君王之剑动作 ===
		"gain_stars":
			var g_stars: int = ValueResolver.resolve_int(eff.get("amount", 1), st, ctx)
			if g_stars != 0:
				controller.gain_stars(g_stars, events)

		"forge":
			var f_amt: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 5), st, ctx))
			if f_amt > 0:
				controller.forge_sovereign_blade(f_amt, events)

		"summon_sovereign_blade":
			controller.bring_sovereign_blade_to_hand(events)

		"return_self_to_hand":
			if card != null:
				ctx["return_self_to_hand"] = true

		"put_self_to_top_draw":
			if card != null:
				ctx["put_self_to_top_draw"] = true

		"put_hand_to_top_draw":
			if st.hand.is_empty():
				return false
			var cd_put: int = int(eff.get("cost_delta", 0))
			if st.hand.size() == 1:
				var top_c: CardInstance = st.hand.pop_back()
				if cd_put != 0 and not top_c.definition.unplayable:
					top_c.combat_cost_modifier += cd_put
				st.draw_pile.append(top_c)
				events.append({"type": "card_moved_to_draw_top", "card_id": top_c.definition.id, "card_name": top_c.get_display_name()})
				controller.dispatch_trigger("on_card_put_on_top_draw", {"card_id": top_c.definition.id, "card_uid": top_c.uid}, events)
			else:
				st.phase = CombatState.Phase.PENDING_HAND_CHOICE
				st.pending_hand_choice = {
					"choice_source": "hand",
					"choice_kind": "put_to_top_draw",
					"select_count": 1,
					"cost_delta": cd_put,
					"source_card": card,
					"remaining_actions": remaining_actions.duplicate(true),
					"ctx": ctx.duplicate(false),
					"prompt": "请从手牌中选择 1 张放回抽牌堆顶"
				}
				events.append({"type": "hand_choice_required", "choice_source": "hand", "choice_kind": "put_to_top_draw", "select_count": 1})
				return true

		"copy_hand_card":
			var copy_cnt_h: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			if st.hand.is_empty():
				return false
			var colorless_only: bool = bool(eff.get("colorless_only", false)) or (card != null and card.definition.id == "heirloom_hammer")
			var copy_cands: Array[CardInstance] = []
			if colorless_only:
				for hc in st.hand:
					if hc.definition.card_pool in ["neutral", "token"] or hc.definition.id == "sovereign_blade":
						copy_cands.append(hc)
			if copy_cands.is_empty() and not colorless_only:
				copy_cands = st.hand.duplicate()
			if copy_cands.is_empty():
				return false
			if copy_cands.size() == 1:
				var target_copy: CardInstance = copy_cands[0]
				for _ci in range(copy_cnt_h):
					controller.create_card_into_pile(target_copy.definition, "hand", false, events, target_copy.upgraded)
			else:
				st.phase = CombatState.Phase.PENDING_HAND_CHOICE
				st.pending_hand_choice = {
					"choice_source": "hand",
					"choice_kind": "copy_to_hand",
					"select_count": 1,
					"copy_count": copy_cnt_h,
					"filter_colorless": colorless_only,
					"source_card": card,
					"remaining_actions": remaining_actions.duplicate(true),
					"ctx": ctx.duplicate(false),
					"prompt": "请从手牌中选择 1 张%s复制加入手牌" % ("无色牌" if colorless_only else "牌")
				}
				events.append({"type": "hand_choice_required", "choice_source": "hand", "choice_kind": "copy_to_hand", "select_count": 1})
				return true

		"play_hand_skill_times":
			var rep_sk: int = maxi(1, ValueResolver.resolve_int(eff.get("times", 3), st, ctx))
			var skill_cands: Array[CardInstance] = []
			for hc in st.hand:
				if hc.definition.type == "skill" and not hc.definition.unplayable:
					skill_cands.append(hc)
			if skill_cands.is_empty():
				return false
			if skill_cands.size() == 1:
				var sk_pick: CardInstance = skill_cands[0]
				st.hand.erase(sk_pick)
				for _rs in range(rep_sk):
					if st.is_combat_over():
						break
					var rctx: Dictionary = {"card": sk_pick, "target_enemy": controller._pick_random_alive_enemy(), "x_paid": st.energy if sk_pick.definition.is_x_cost else 0, "is_repeat": true}
					execute_actions(sk_pick.get_active_effects(st), controller, rctx, events)
				controller._finalize_played_card_destination(sk_pick, false, events)
			else:
				st.phase = CombatState.Phase.PENDING_HAND_CHOICE
				st.pending_hand_choice = {
					"choice_source": "hand",
					"choice_kind": "play_skill_times",
					"select_count": 1,
					"filter_type": "skill",
					"play_times": rep_sk,
					"source_card": card,
					"remaining_actions": remaining_actions.duplicate(true),
					"ctx": ctx.duplicate(false),
					"prompt": "请从手牌中选择 1 张技能牌连续打出 %d 次" % rep_sk
				}
				events.append({"type": "hand_choice_required", "choice_source": "hand", "choice_kind": "play_skill_times", "select_count": 1})
				return true

		"transform_draw_cards":
			var td_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var td_into: String = str(eff.get("into_card_id", "minion_dive_bomb"))
			var td_upg: bool = bool(eff.get("upgraded", false))
			var td_def: CardDefinition = controller.card_db.get_card(td_into)
			if td_def == null or st.draw_pile.is_empty():
				return false
			var actual_td: int = mini(td_cnt, st.draw_pile.size())
			if st.draw_pile.size() <= actual_td:
				for idx_d in range(st.draw_pile.size()):
					var old_d: CardInstance = st.draw_pile[idx_d]
					st.draw_pile[idx_d] = CardInstance.new(old_d.uid, td_def, td_upg)
					events.append({"type": "card_transformed", "card_uid": old_d.uid, "from_card_name": old_d.get_display_name(), "into_card_id": td_def.id, "into_card_name": st.draw_pile[idx_d].get_display_name()})
					controller.on_card_generated_in_combat(td_def, events)
			else:
				var td_disp: String = td_def.name + ("+" if td_upg else "")
				st.phase = CombatState.Phase.PENDING_HAND_CHOICE
				st.pending_hand_choice = {
					"choice_source": "draw",
					"choice_kind": "transform_draw",
					"select_count": actual_td,
					"into_card_id": td_into,
					"into_upgraded": td_upg,
					"source_card": card,
					"remaining_actions": remaining_actions.duplicate(true),
					"ctx": ctx.duplicate(false),
					"prompt": "请从抽牌堆中选择 %d 张牌变化为「%s」" % [actual_td, td_disp]
				}
				events.append({"type": "hand_choice_required", "choice_source": "draw", "choice_kind": "transform_draw", "select_count": actual_td})
				return true

		"transform_hand_one":
			var th_into: String = str(eff.get("into_card_id", "minion_strike"))
			var th_upg: bool = bool(eff.get("upgraded", false))
			var th_def: CardDefinition = controller.card_db.get_card(th_into)
			if th_def == null or st.hand.is_empty():
				return false
			if st.hand.size() == 1:
				var old_h: CardInstance = st.hand[0]
				st.hand[0] = CardInstance.new(old_h.uid, th_def, th_upg)
				events.append({"type": "card_transformed", "card_uid": old_h.uid, "from_card_name": old_h.get_display_name(), "into_card_id": th_def.id, "into_card_name": st.hand[0].get_display_name()})
				controller.on_card_generated_in_combat(th_def, events)
			else:
				var th_disp: String = th_def.name + ("+" if th_upg else "")
				st.phase = CombatState.Phase.PENDING_HAND_CHOICE
				st.pending_hand_choice = {
					"choice_source": "hand",
					"choice_kind": "transform",
					"select_count": 1,
					"into_card_id": th_into,
					"into_upgraded": th_upg,
					"source_card": card,
					"remaining_actions": remaining_actions.duplicate(true),
					"ctx": ctx.duplicate(false),
					"prompt": "请从手牌中选择 1 张变化为「%s」" % th_disp
				}
				events.append({"type": "hand_choice_required", "choice_source": "hand", "choice_kind": "transform", "select_count": 1})
				return true

		"transform_hand_any_all":
			var tha_into: String = str(eff.get("into_card_id", "minion_sacrifice"))
			var tha_upg: bool = bool(eff.get("upgraded", false))
			var tha_def: CardDefinition = controller.card_db.get_card(tha_into)
			if tha_def != null:
				for i in range(st.hand.size()):
					var old_h2: CardInstance = st.hand[i]
					st.hand[i] = CardInstance.new(old_h2.uid, tha_def, tha_upg)
					events.append({"type": "card_transformed", "card_uid": old_h2.uid, "from_card_name": old_h2.get_display_name(), "into_card_id": tha_def.id, "into_card_name": st.hand[i].get_display_name()})
					controller.on_card_generated_in_combat(tha_def, events)

		"fill_hand_with_card":
			var fh_id: String = str(eff.get("card_id", "debris"))
			var fh_def: CardDefinition = controller.card_db.get_card(fh_id)
			if fh_def != null:
				while st.hand.size() < CombatState.MAX_HAND_SIZE:
					controller.create_card_into_pile(fh_def, "hand", false, events)

		"retain_hand_turn":
			st.retain_hand_this_turn = true
			if st.player != null:
				controller.apply_status_to_unit(st.player, "retain_hand_turn", 1, "card", events)

		"end_turn_now":
			ctx["end_turn_after_play"] = true

		"schedule_next_turn_stars":
			st.next_turn_stars += maxi(0, ValueResolver.resolve_int(eff.get("amount", 1), st, ctx))
			st.stars_ui_unlocked = true

		"schedule_next_turn_summon":
			st.next_turn_summon += maxi(0, ValueResolver.resolve_int(eff.get("amount", 2), st, ctx))

		"schedule_next_turn_choose_draw":
			st.next_turn_choose_draw += maxi(0, ValueResolver.resolve_int(eff.get("amount", 2), st, ctx))

		# === 亡灵契约师（Necrobinder）：奥斯提骷髅手与灾厄动作 ===
		"summon_osty":
			var sum_amt: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 5), st, ctx))
			var sum_times: int = maxi(1, ValueResolver.resolve_int(eff.get("times", 1), st, ctx))
			for _st_i in range(sum_times):
				if sum_amt > 0:
					controller.summon_osty(sum_amt, events)

		"heal_osty":
			var ho_amt: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 5), st, ctx))
			if ho_amt > 0 and st.osty_summoned:
				controller.heal_osty(ho_amt, events)

		"kill_osty":
			if st.is_osty_alive():
				controller.kill_osty(events)

		"osty_damage":
			var o_base: int = ValueResolver.resolve_int(eff.get("amount", 6), st, ctx)
			if card != null:
				o_base += card.bonus_damage
			var o_hits: int = maxi(0, ValueResolver.resolve_int(eff.get("hits", 1), st, ctx))
			var o_tgt: String = str(eff.get("target", "enemy"))
			var req_alive: bool = bool(eff.get("require_osty_alive", false))
			if req_alive and not st.is_osty_alive():
				return false
			# 若奥斯提尚未召唤或已死但非强制存活（如直接抽到戳击/出击），奥斯提以基础攻击结算（若存活则标记本回合奥斯提已攻击）
			st.osty_attacked_this_turn = true
			st.osty_attacks_this_turn += 1
			RelicEffectEngine.on_osty_attack(controller, events)
			for _oh in range(o_hits):
				if st.is_combat_over():
					break
				var o_victims: Array[UnitState] = _resolve_damage_targets(o_tgt, target_enemy, controller, ctx)
				var o_meta: Dictionary = {"is_osty_attack": true}
				if o_tgt == "all_enemies":
					o_meta["is_aoe"] = true
					o_meta["aoe_wave"] = _oh
					o_meta["aoe_card_id"] = card.definition.id if card != null else "osty"
				for ov in o_victims:
					if not ov.is_alive():
						continue
					var fd_o: int = DamageCalculator.calculate_attack_damage(o_base, st.player, ov, card, st)
					controller.apply_attack_damage(st.player, ov, fd_o, events, o_meta)
					if ov.is_alive() and ov.get_status("sic_em") > 0:
						controller.summon_osty(ov.get_status("sic_em"), events)
					if st.player.get_status("reaper_form") > 0 and fd_o > 0 and ov.is_alive():
						controller.apply_status_to_unit(ov, "doom", fd_o, "reaper_form", events)
					if not ov.is_alive():
						controller.dispatch_trigger("on_enemy_killed", {"enemy_id": ov.id, "card_uid": card.uid if card != null else -1}, events)

		"trigger_doom_execute":
			controller.check_doom_executions(events)

		"enemy_lose_hp":
			var el_amt: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 3), st, ctx))
			var el_tgt: String = str(eff.get("target", "enemy"))
			var el_victims: Array[UnitState] = _resolve_damage_targets(el_tgt, target_enemy, controller, ctx)
			for ev_u in el_victims:
				if ev_u.is_alive() and el_amt > 0:
					ev_u.hp = maxi(0, ev_u.hp - el_amt)
					events.append({
						"type": "damage_dealt",
						"source_id": st.player.id,
						"target_id": ev_u.id,
						"raw_amount": el_amt,
						"blocked": 0,
						"hp_damage": el_amt,
						"target_hp": ev_u.hp,
						"target_block": ev_u.block
					})
					if ev_u.hp <= 0:
						controller._handle_enemy_zero_hp(ev_u, events)

		"spread_debuffs":
			if target_enemy != null:
				var debuff_ids: Array[String] = ["vulnerable", "weak", "poison", "doom", "strangle", "debilitate"]
				for e_other in st.enemies:
					if e_other == target_enemy or not e_other.is_alive():
						continue
					for did in debuff_ids:
						var dv: int = target_enemy.get_status(did)
						if dv > 0:
							controller.apply_status_to_unit(e_other, did, dv, "misery", events)

		"double_hang_on_target":
			if target_enemy != null:
				st.hang_multipliers[target_enemy.id] = int(st.hang_multipliers.get(target_enemy.id, 0)) + 1

		"grant_hand_retain":
			for hc in st.hand:
				if not hc.is_retain(st):
					hc.retain_combat = true
					break

		"grant_hand_ethereal":
			for hc in st.hand:
				if not hc.is_ethereal(st):
					hc.ethereal_combat = true
					break

		"grant_hand_replay":
			for hc in st.hand:
				if not hc.definition.unplayable:
					hc.replay_count += 1
					hc.combat_cost_modifier += int(eff.get("cost_delta", 1))
					break

		"upgrade_random_discard":
			var u_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 2), st, ctx))
			var cands_u: Array[CardInstance] = []
			for dc in st.discard_pile:
				if not dc.upgraded:
					cands_u.append(dc)
			for _ui in range(mini(u_cnt, cands_u.size())):
				var pick_u: int = controller.rng.randi_range(0, cands_u.size() - 1)
				cands_u[pick_u].upgrade_in_combat()
				cands_u.remove_at(pick_u)

		"exhaust_random_draw":
			if st.draw_pile.is_empty():
				return false
			if st.draw_pile.size() == 1:
				var ex_c: CardInstance = st.draw_pile.pop_back()
				controller._move_card_to_exhaust(ex_c, "cleanse", events)
			else:
				st.phase = CombatState.Phase.PENDING_HAND_CHOICE
				st.pending_hand_choice = {
					"choice_source": "draw",
					"choice_kind": "exhaust_draw",
					"select_count": 1,
					"source_card": card,
					"remaining_actions": remaining_actions.duplicate(true),
					"ctx": ctx.duplicate(false),
					"prompt": "请从抽牌堆中选择 1 张牌将其消耗"
				}
				events.append({"type": "hand_choice_required", "choice_source": "draw", "choice_kind": "exhaust_draw", "select_count": 1})
				return true

		"move_discard_cards_to_hand":
			var m_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var hand_room: int = maxi(0, CombatState.MAX_HAND_SIZE - st.hand.size())
			var can_take: int = mini(m_cnt, mini(st.discard_pile.size(), hand_room))
			if can_take <= 0:
				return false
			if st.discard_pile.size() <= can_take:
				for _mi in range(can_take):
					if st.discard_pile.is_empty() or st.hand.size() >= CombatState.MAX_HAND_SIZE:
						break
					var picked_d: CardInstance = st.discard_pile.pop_back()
					st.hand.append(picked_d)
					events.append({"type": "card_drawn", "card_id": picked_d.definition.id, "card_name": picked_d.get_display_name(), "card_uid": picked_d.uid})
			else:
				st.phase = CombatState.Phase.PENDING_HAND_CHOICE
				st.pending_hand_choice = {
					"choice_source": "discard",
					"choice_kind": "discard_to_hand",
					"select_count": can_take,
					"source_card": card,
					"remaining_actions": remaining_actions.duplicate(true),
					"ctx": ctx.duplicate(false),
					"prompt": "请从弃牌堆中选择 %d 张牌放入你的手牌" % can_take
				}
				events.append({"type": "hand_choice_required", "choice_source": "discard", "choice_kind": "discard_to_hand", "select_count": can_take})
				return true

		"play_exhausted_ethereal":
			var snap_eth: Array[CardInstance] = []
			for ec in st.exhaust_pile:
				if ec.is_ethereal(st) and not ec.definition.unplayable:
					snap_eth.append(ec)
			for ec in snap_eth:
				if st.is_combat_over():
					break
				var ectx: Dictionary = {"card": ec, "target_enemy": controller._pick_random_alive_enemy(), "x_paid": 0, "is_repeat": true}
				execute_actions(ec.get_active_effects(st), controller, ectx, events)

		# === 标准模式二 v2 全新规则玩具原语（8大高张力玩法体系） ===
		"borrow_energy":
			var gain_e: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 2), st, ctx))
			var debt_add: int = maxi(0, ValueResolver.resolve_int(eff.get("debt", 1), st, ctx))
			if gain_e > 0:
				st.energy += gain_e
				events.append({"type": "energy_changed", "delta": gain_e, "energy": st.energy})
			if debt_add > 0 and st.player != null:
				st.debts_taken_combat += debt_add
				controller.apply_status_to_unit(st.player, "debt", debt_add, "borrow_energy", events)
				controller.dispatch_trigger("on_debt_gained", {"amount": debt_add, "total_debt": st.player.get_status("debt")}, events)

		"clear_debt":
			if st.player != null:
				var cur_d: int = st.player.get_status("debt")
				if cur_d > 0:
					st.player.set_status("debt", 0)
					events.append({"type": "status_changed", "unit_id": st.player.id, "status": "debt", "delta": -cur_d, "value": 0, "trigger": "clear_debt"})
					var per_blk: int = int(eff.get("block_per_debt", 0))
					if per_blk > 0:
						var gb_d: int = DamageCalculator.calculate_block_gain(cur_d * per_blk, st.player)
						st.player.block += gb_d
						events.append({"type": "block_gained", "unit_id": st.player.id, "amount": gb_d, "total_block": st.player.block})
					var per_dr: int = int(eff.get("draw_per_debt", 0))
					if per_dr > 0:
						controller.draw_cards(cur_d * per_dr, events)
					var per_dmg: int = int(eff.get("damage_per_debt", 0))
					if per_dmg > 0:
						var dtgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
						if dtgt != null:
							var dd_f: int = DamageCalculator.calculate_attack_damage(cur_d * per_dmg, st.player, dtgt, card, st)
							controller.apply_attack_damage(st.player, dtgt, dd_f, events)

		"play_leftmost_hand":
			if not st.hand.is_empty() and not st.is_combat_over():
				var c_left: CardInstance = st.hand[0]
				if not c_left.definition.unplayable:
					controller.play_card_free_from_hand(c_left, events, bool(eff.get("exhaust", false)))

		"play_rightmost_hand":
			if not st.hand.is_empty() and not st.is_combat_over():
				var c_right: CardInstance = st.hand[st.hand.size() - 1]
				if not c_right.definition.unplayable:
					controller.play_card_free_from_hand(c_right, events, bool(eff.get("exhaust", false)))

		"exhaust_leftmost_hand":
			if not st.hand.is_empty():
				var el_c: CardInstance = st.hand[0]
				ctx["last_exhausted_cost"] = maxi(0, el_c.get_effective_cost(st))
				ctx["last_exhausted_count"] = 1
				controller.exhaust_card_from_hand(el_c, "edge_exhaust", events)

		"exhaust_rightmost_hand":
			if not st.hand.is_empty():
				var er_c: CardInstance = st.hand[st.hand.size() - 1]
				ctx["last_exhausted_cost"] = maxi(0, er_c.get_effective_cost(st))
				ctx["last_exhausted_count"] = 1
				controller.exhaust_card_from_hand(er_c, "edge_exhaust", events)

		"copy_edge_hand":
			if not st.hand.is_empty() and st.hand.size() < CombatState.MAX_HAND_SIZE:
				var edge_side: String = str(eff.get("side", "left"))
				var src_ec: CardInstance = st.hand[0] if edge_side == "left" else st.hand[st.hand.size() - 1]
				var copy_cnt: int = maxi(1, int(eff.get("count", 1)))
				var free_c: bool = bool(eff.get("free_this_turn", false))
				for _ci in range(copy_cnt):
					if st.hand.size() >= CombatState.MAX_HAND_SIZE:
						break
					controller.create_card_into_pile(src_ec.definition, "hand", free_c, events, src_ec.upgraded)

		"discount_adjacent_hand":
			var p_idx: int = int(ctx.get("played_hand_idx", -1))
			var disc_amt: int = maxi(1, int(eff.get("amount", 1)))
			if p_idx >= 0 and not st.hand.is_empty():
				# 移除 p_idx 后，原左邻为 p_idx - 1，原右邻顺移至 p_idx
				var adj_idxs: Array[int] = []
				if p_idx - 1 >= 0 and p_idx - 1 < st.hand.size():
					adj_idxs.append(p_idx - 1)
				if p_idx >= 0 and p_idx < st.hand.size():
					adj_idxs.append(p_idx)
				for ai in adj_idxs:
					var ac: CardInstance = st.hand[ai]
					if not ac.definition.unplayable:
						ac.temp_cost_modifier -= disc_amt
						events.append({"type": "card_cost_changed", "card_uid": ac.uid, "delta": -disc_amt})

		"mill_draw_pile":
			var mill_n: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 2), st, ctx))
			var milled: int = 0
			for _mi in range(mill_n):
				if st.draw_pile.is_empty():
					if not st.discard_pile.is_empty():
						controller.force_shuffle_discard_into_draw(events)
					else:
						break
				if st.draw_pile.is_empty():
					break
				var mc: CardInstance = st.draw_pile.pop_back()
				st.discard_pile.append(mc)
				st.discards_this_turn += 1
				milled += 1
				events.append({"type": "card_discarded", "card_id": mc.definition.id, "card_name": mc.get_display_name(), "card_uid": mc.uid, "sly_triggered": false})
				controller.dispatch_trigger("on_card_discarded", {"card_id": mc.definition.id, "card_uid": mc.uid, "card_type": mc.definition.type}, events)
			ctx["last_discarded_count"] = milled

		"force_shuffle":
			controller.force_shuffle_discard_into_draw(events)

		"both_apply_status":
			var b_sid: String = str(eff.get("status", "strength"))
			var b_amt: int = ValueResolver.resolve_int(eff.get("amount", 2), st, ctx)
			var b_tgt: String = str(eff.get("enemy_target", "all_enemies"))
			if st.player != null and st.player.is_alive():
				controller.apply_status_to_unit(st.player, b_sid, b_amt, "both_apply", events)
			if b_tgt == "all_enemies":
				for be in st.enemies:
					if be.is_alive():
						controller.apply_status_to_unit(be, b_sid, b_amt, "both_apply", events)
			elif target_enemy != null and target_enemy.is_alive():
				controller.apply_status_to_unit(target_enemy, b_sid, b_amt, "both_apply", events)

		"steal_enemy_intent_block":
			var ib_tgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
			var intent_dmg: int = 0
			if ib_tgt != null:
				var acts_i: Variant = ib_tgt.current_intent.get("actions", [])
				if acts_i is Array:
					for ia in acts_i:
						if ia is Dictionary and str((ia as Dictionary).get("type", "")) == "damage":
							var per_h: int = DamageCalculator.calculate_attack_damage(int((ia as Dictionary).get("amount", 0)), ib_tgt, st.player)
							var h_n: int = maxi(1, int((ia as Dictionary).get("hits", 1)))
							intent_dmg += per_h * h_n
			var base_b: int = int(eff.get("base", 0))
			var mult_f: float = float(eff.get("mult", 1.0))
			var raw_ib: int = base_b + int(round(float(intent_dmg) * mult_f))
			if raw_ib > 0 and st.player != null:
				var fin_ib: int = DamageCalculator.calculate_block_gain(raw_ib, st.player)
				st.player.block += fin_ib
				events.append({"type": "block_gained", "unit_id": st.player.id, "amount": fin_ib, "total_block": st.player.block})

		"steal_enemy_strength":
			var ss_tgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
			var ss_amt: int = maxi(1, ValueResolver.resolve_int(eff.get("amount", 2), st, ctx))
			if ss_tgt != null and ss_tgt.is_alive() and st.player != null:
				controller.apply_status_to_unit(ss_tgt, "strength", -ss_amt, "steal_strength", events)
				controller.apply_status_to_unit(st.player, "strength", ss_amt, "steal_strength", events)

		"detonate_block":
			if st.player != null and st.player.block > 0:
				var spent_blk: int = st.player.block
				st.player.block = 0
				events.append({"type": "block_gained", "unit_id": st.player.id, "amount": -spent_blk, "total_block": 0})
				var d_mult: float = float(eff.get("mult", 1.5))
				var det_tgt: String = str(eff.get("target", "all_enemies"))
				var det_base: int = maxi(1, int(round(float(spent_blk) * d_mult)))
				var victims_d: Array[UnitState] = _resolve_damage_targets(det_tgt, target_enemy, controller, ctx)
				for vd in victims_d:
					if vd.is_alive():
						var fd_b: int = DamageCalculator.calculate_attack_damage(det_base, st.player, vd, card, st)
						controller.apply_attack_damage(st.player, vd, fd_b, events, {"is_aoe": det_tgt == "all_enemies", "aoe_wave": 0, "aoe_card_id": card.definition.id if card != null else "detonate_block"})
				controller.dispatch_trigger("on_block_detonated", {"spent_block": spent_blk, "damage": det_base}, events)

		"randomize_hand_costs":
			var min_c: int = int(eff.get("min_cost", 0))
			var max_c: int = maxi(min_c, int(eff.get("max_cost", 3)))
			for hc_r in st.hand:
				if hc_r.definition.unplayable or hc_r.definition.is_x_cost:
					continue
				var rolled_c: int = controller.rng.randi_range(min_c, max_c)
				var base_c_r: int = hc_r.get_base_cost(st) + hc_r.combat_cost_modifier
				hc_r.temp_cost_modifier = rolled_c - base_c_r
				hc_r.free_this_turn = (rolled_c == 0)
				events.append({"type": "card_cost_changed", "card_uid": hc_r.uid, "new_cost": rolled_c})

		"discount_highest_cost_in_hand":
			var dh_amt: int = maxi(1, int(eff.get("amount", 1)))
			var make_zero: bool = bool(eff.get("set_zero", false))
			var best_hc: CardInstance = null
			var best_c: int = -1
			for hc_h in st.hand:
				if hc_h.definition.unplayable or hc_h.definition.is_x_cost:
					continue
				var ec_h: int = hc_h.get_effective_cost(st)
				if ec_h > best_c:
					best_c = ec_h
					best_hc = hc_h
			if best_hc != null and best_c > 0:
				if make_zero:
					best_hc.free_this_turn = true
				else:
					best_hc.temp_cost_modifier -= dh_amt
				events.append({"type": "card_cost_changed", "card_uid": best_hc.uid, "delta": -dh_amt})

		"discard_highest_and_damage":
			var best_d: CardInstance = null
			var best_dc: int = -1
			for hc_d in st.hand:
				var ec_d: int = maxi(0, hc_d.get_effective_cost(st))
				if ec_d > best_dc:
					best_dc = ec_d
					best_d = hc_d
			if best_d != null:
				ctx["last_discarded_cost"] = best_dc
				ctx["last_discarded_count"] = 1
				controller.discard_card_from_hand(best_d, events)
				var mult_d: int = maxi(1, int(eff.get("mult", 8)))
				var base_d_h: int = int(eff.get("base", 0))
				var raw_dh: int = base_d_h + best_dc * mult_d
				var dt_h: String = str(eff.get("target", "enemy"))
				var vics_h: Array[UnitState] = _resolve_damage_targets(dt_h, target_enemy, controller, ctx)
				for vh in vics_h:
					if vh.is_alive():
						var fdh: int = DamageCalculator.calculate_attack_damage(raw_dh, st.player, vh, card, st)
						controller.apply_attack_damage(st.player, vh, fdh, events)

		"exhaust_and_gain_cost_energy":
			var ex_side: String = str(eff.get("side", "highest")) # highest | left | right | random
			var pick_ex: CardInstance = null
			if not st.hand.is_empty():
				if ex_side == "left":
					pick_ex = st.hand[0]
				elif ex_side == "right":
					pick_ex = st.hand[st.hand.size() - 1]
				elif ex_side == "random":
					pick_ex = st.hand[controller.rng.randi_range(0, st.hand.size() - 1)]
				else:
					var top_ec: int = -1
					for hx in st.hand:
						var ec_x: int = maxi(0, hx.get_effective_cost(st))
						if ec_x > top_ec:
							top_ec = ec_x
							pick_ex = hx
			if pick_ex != null:
				var ex_cost: int = maxi(0, pick_ex.get_effective_cost(st))
				ctx["last_exhausted_cost"] = ex_cost
				ctx["last_exhausted_count"] = 1
				controller.exhaust_card_from_hand(pick_ex, "cost_alchemy", events)
				var gain_en_x: int = ex_cost + int(eff.get("bonus_energy", 0))
				if gain_en_x > 0:
					st.energy += gain_en_x
					events.append({"type": "energy_changed", "delta": gain_en_x, "energy": st.energy})
				var ex_draw: int = int(eff.get("draw", 0))
				if ex_draw > 0:
					controller.draw_cards(ex_draw, events)

		"add_card_to_pile":
			var cid_p: String = str(eff.get("card_id", "m2_tok_slag"))
			var pile_p: String = str(eff.get("pile", "discard")) # hand | draw | draw_top | discard
			var cnt_p: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var free_p: bool = bool(eff.get("free_this_turn", false))
			var upg_p: bool = bool(eff.get("upgraded", false))
			var pdef_c: CardDefinition = controller.card_db.get_card(cid_p)
			if pdef_c != null:
				for _ap in range(cnt_p):
					controller.create_card_into_pile(pdef_c, pile_p, free_p, events, upg_p)

		# === 标准模式二 4 大原创角色（溯光 / 裂音 / 幻戏 / 墨枢）专属原子动作 ===
		"queue_delayed":
			var q_turns: int = maxi(1, int(eff.get("turns", 2)))
			var q_kind: String = str(eff.get("kind", "damage"))
			var q_amt: int = maxi(1, ValueResolver.resolve_int(eff.get("amount", 16), st, ctx))
			var q_tid: String = target_enemy.id if (target_enemy != null and target_enemy.is_alive()) else ""
			controller.queue_delayed_effect(q_turns, q_kind, q_amt, q_tid, events)

		"advance_delayed":
			var adv_t: int = maxi(1, int(eff.get("turns", 1)))
			var adv_b: int = ValueResolver.resolve_int(eff.get("bonus_amount", 0), st, ctx)
			controller.advance_delayed_effects(adv_t, adv_b, events)

		"clear_deferred_dmg":
			if st.player != null:
				var cur_def: int = st.player.get_status("deferred_dmg")
				if cur_def > 0:
					var clr_req: int = ValueResolver.resolve_int(eff.get("amount", 999), st, ctx)
					var cleared: int = mini(cur_def, maxi(0, clr_req))
					if cleared > 0:
						var left_def: int = st.player.add_status("deferred_dmg", -cleared)
						events.append({"type": "status_changed", "unit_id": st.player.id, "status": "deferred_dmg", "delta": -cleared, "value": left_def, "trigger": "clear_deferred"})
						var dmg_mult: float = float(eff.get("to_damage_mult", 0.0))
						if dmg_mult > 0.0:
							var ref_dmg: int = maxi(1, int(round(float(cleared) * dmg_mult)))
							var rtgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
							if rtgt != null:
								var f_ref: int = DamageCalculator.calculate_attack_damage(ref_dmg, st.player, rtgt, card, st)
								controller.apply_attack_damage(st.player, rtgt, f_ref, events)
						var blk_mult: float = float(eff.get("to_block_mult", 0.0))
						if blk_mult > 0.0:
							var ref_blk: int = DamageCalculator.calculate_block_gain(maxi(1, int(round(float(cleared) * blk_mult))), st.player)
							st.player.block += ref_blk
							events.append({"type": "block_gained", "unit_id": st.player.id, "amount": ref_blk, "total_block": st.player.block})

		"rewind_last_played":
			if not st.last_non_power_played_id.is_empty():
				var found_idx: int = -1
				for di in range(st.discard_pile.size() - 1, -1, -1):
					var dc_r: CardInstance = st.discard_pile[di]
					if card != null and dc_r.uid == card.uid:
						continue
					if dc_r.definition.id == st.last_non_power_played_id:
						found_idx = di
						break
				if found_idx < 0 and not st.discard_pile.is_empty():
					found_idx = st.discard_pile.size() - 1
				if found_idx >= 0:
					var rew_c: CardInstance = st.discard_pile[found_idx]
					st.discard_pile.remove_at(found_idx)
					var rew_cd: int = int(eff.get("cost_delta", 0))
					if rew_cd != 0 and not rew_c.definition.unplayable:
						rew_c.combat_cost_modifier += rew_cd
					if bool(eff.get("free_this_turn", false)):
						rew_c.free_this_turn = true
					st.draw_pile.append(rew_c)
					events.append({"type": "card_moved_to_draw_top", "card_id": rew_c.definition.id, "card_name": rew_c.get_display_name()})
					controller.dispatch_trigger("on_card_put_on_top_draw", {"card_id": rew_c.definition.id, "card_uid": rew_c.uid}, events)

		"buff_adjacent_hand":
			var p_idx_b: int = int(ctx.get("played_hand_idx", -1))
			var b_dmg_a: int = int(eff.get("bonus_damage", 0))
			var b_blk_a: int = int(eff.get("bonus_block", 0))
			var b_cd_a: int = int(eff.get("cost_delta", 0))
			if p_idx_b >= 0 and not st.hand.is_empty():
				var adj_list: Array[int] = []
				if p_idx_b - 1 >= 0 and p_idx_b - 1 < st.hand.size():
					adj_list.append(p_idx_b - 1)
				if p_idx_b >= 0 and p_idx_b < st.hand.size():
					adj_list.append(p_idx_b)
				for a_i in adj_list:
					var adj_c: CardInstance = st.hand[a_i]
					adj_c.bonus_damage += b_dmg_a
					adj_c.bonus_block += b_blk_a
					if b_cd_a != 0 and not adj_c.definition.unplayable:
						adj_c.temp_cost_modifier += b_cd_a

		"play_both_edges":
			if not st.hand.is_empty() and not st.is_combat_over():
				var left_e: CardInstance = st.hand[0]
				var right_e: CardInstance = st.hand[st.hand.size() - 1] if st.hand.size() >= 2 else null
				var ex_both: bool = bool(eff.get("exhaust", false))
				if left_e != null and not left_e.definition.unplayable:
					controller.play_card_free_from_hand(left_e, events, ex_both)
				if right_e != null and st.hand.has(right_e) and not right_e.definition.unplayable and not st.is_combat_over():
					controller.play_card_free_from_hand(right_e, events, ex_both)

		"convert_block_to_resonance":
			if st.player != null and st.player.block > 0:
				var frac: float = clampf(float(eff.get("fraction", 0.5)), 0.1, 1.0)
				var used_b: int = maxi(1, int(ceil(float(st.player.block) * frac)))
				used_b = mini(st.player.block, used_b)
				st.player.block -= used_b
				events.append({"type": "block_gained", "unit_id": st.player.id, "amount": -used_b, "total_block": st.player.block})
				var res_mult: float = float(eff.get("mult", 1.0))
				var res_gain: int = maxi(1, int(round(float(used_b) * res_mult)))
				var r_tgt_mode: String = str(eff.get("target", "enemy"))
				if r_tgt_mode == "all_enemies":
					for re_e in st.enemies:
						if re_e.is_alive():
							controller.apply_status_to_unit(re_e, "resonance", res_gain, "convert_block", events)
				else:
					var rt_one: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
					if rt_one != null:
						controller.apply_status_to_unit(rt_one, "resonance", res_gain, "convert_block", events)

		"adjust_hand_cost":
			var adj_mode: String = str(eff.get("mode", "highest")) # highest | lowest | leftmost | rightmost | all | random
			var delta_c: int = int(eff.get("delta", -1))
			var set_to_c: int = int(eff.get("set_to", -1))
			var cands_ac: Array[CardInstance] = []
			for hc_ac in st.hand:
				if not hc_ac.definition.unplayable and not hc_ac.definition.is_x_cost:
					cands_ac.append(hc_ac)
			if not cands_ac.is_empty():
				var targets_ac: Array[CardInstance] = []
				match adj_mode:
					"all":
						targets_ac = cands_ac
					"leftmost":
						targets_ac = [cands_ac[0]]
					"rightmost":
						targets_ac = [cands_ac[cands_ac.size() - 1]]
					"random":
						targets_ac = [cands_ac[controller.rng.randi_range(0, cands_ac.size() - 1)]]
					"lowest":
						var best_low: CardInstance = cands_ac[0]
						for c_l in cands_ac:
							if c_l.get_effective_cost(st) < best_low.get_effective_cost(st):
								best_low = c_l
						targets_ac = [best_low]
					_:
						var best_hi: CardInstance = cands_ac[0]
						for c_h in cands_ac:
							if c_h.get_effective_cost(st) > best_hi.get_effective_cost(st):
								best_hi = c_h
						targets_ac = [best_hi]
				for tc in targets_ac:
					if set_to_c >= 0:
						var cur_base_tc: int = (tc.confused_cost_override if tc.confused_cost_override >= 0 else tc.get_base_cost(st)) + tc.combat_cost_modifier
						tc.temp_cost_modifier = set_to_c - cur_base_tc
					else:
						tc.temp_cost_modifier += delta_c
					events.append({"type": "card_cost_changed", "card_uid": tc.uid, "new_cost": tc.get_effective_cost(st)})

		"detonate_trick_bomb":
			var tb_mult: int = maxi(1, int(eff.get("mult", 1)))
			if str(eff.get("target", "enemy")) == "all_enemies":
				for te in st.enemies:
					if te.is_alive():
						controller.detonate_enemy_trick_bombs(te, events, tb_mult)
			else:
				var tt_one: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
				if tt_one != null:
					controller.detonate_enemy_trick_bombs(tt_one, events, tb_mult)

		"swap_junk_to_trick":
			var trick_per_card: int = maxi(1, int(eff.get("trick_per_card", 2)))
			var draw_per_card: int = int(eff.get("draw_per_card", 1))
			var max_swap: int = maxi(1, int(eff.get("max_cards", 99)))
			var junk_list: Array[CardInstance] = []
			for hj in st.hand:
				if junk_list.size() >= max_swap:
					break
				if hj.definition.type == "status" or hj.definition.rarity in ["curse", "status"] or hj.definition.unplayable:
					junk_list.append(hj)
			if junk_list.is_empty():
				for hj2 in st.hand:
					if junk_list.size() >= mini(1, max_swap):
						break
					if hj2.definition.rarity == "basic" or hj2.definition.id in ["strike", "defend"]:
						junk_list.append(hj2)
			if junk_list.is_empty() and not st.hand.is_empty() and bool(eff.get("fallback_leftmost", true)):
				junk_list.append(st.hand[0])
			var swapped_n: int = 0
			var sj_tgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
			for jc in junk_list:
				if st.hand.has(jc):
					controller.exhaust_card_from_hand(jc, "swap_junk", events)
					swapped_n += 1
					if sj_tgt != null and sj_tgt.is_alive():
						controller.apply_status_to_unit(sj_tgt, "trick_bomb", trick_per_card, "swap_junk", events)
			if swapped_n > 0 and draw_per_card > 0 and not st.is_combat_over():
				controller.draw_cards(swapped_n * draw_per_card, events)

		"purge_self_debuffs":
			if st.player != null:
				var purged_types: int = 0
				var transfer_e: bool = bool(eff.get("transfer_to_enemy", false))
				var ptgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
				var snap_keys: Array = st.player.statuses.keys()
				for sk_p in snap_keys:
					var sid_p: String = str(sk_p)
					var sv_p: int = int(st.player.statuses.get(sid_p, 0))
					if sv_p == 0 or not StatusBadgeBar.is_debuff_status(sid_p, sv_p):
						continue
					purged_types += 1
					if sid_p in ["strength", "dexterity", "focus"] and sv_p < 0:
						st.player.set_status(sid_p, 0)
						events.append({"type": "status_changed", "unit_id": st.player.id, "status": sid_p, "delta": -sv_p, "value": 0})
					else:
						st.player.set_status(sid_p, 0)
						events.append({"type": "status_changed", "unit_id": st.player.id, "status": sid_p, "delta": -sv_p, "value": 0})
						if transfer_e and ptgt != null and ptgt.is_alive() and sid_p in ["vulnerable", "weak", "poison", "burn_mark", "frost_mark", "stasis", "resonance", "trick_bomb"]:
							controller.apply_status_to_unit(ptgt, sid_p, sv_p, "purge_transfer", events)
						elif transfer_e and ptgt != null and ptgt.is_alive() and sid_p in ["deferred_dmg", "debt"]:
							var tr_dmg: int = sv_p * (4 if sid_p == "debt" else 1)
							controller.apply_attack_damage(st.player, ptgt, tr_dmg, events)
				var blk_per_p: int = int(eff.get("block_per_debuff", 0))
				if purged_types > 0 and blk_per_p > 0:
					var pb_gain: int = DamageCalculator.calculate_block_gain(purged_types * blk_per_p, st.player)
					st.player.block += pb_gain
					events.append({"type": "block_gained", "unit_id": st.player.id, "amount": pb_gain, "total_block": st.player.block})

		"plunder_enemy_strength":
			var pl_tgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
			if pl_tgt != null and pl_tgt.is_alive() and st.player != null:
				var max_take: int = maxi(1, ValueResolver.resolve_int(eff.get("max_amount", 99), st, ctx))
				var e_pos_str: int = maxi(0, pl_tgt.get_status("strength"))
				var take_s: int = mini(max_take, maxi(int(eff.get("min_steal", 1)), e_pos_str))
				controller.apply_status_to_unit(pl_tgt, "strength", -take_s, "plunder_strength", events)
				controller.apply_status_to_unit(st.player, "strength", take_s, "plunder_strength", events)

		"spend_block":
			if st.player != null and st.player.block > 0:
				var spend_all: bool = bool(eff.get("all", false))
				var req_b: int = st.player.block if spend_all else maxi(1, ValueResolver.resolve_int(eff.get("amount", 6), st, ctx))
				var require_full: bool = bool(eff.get("require_full", false))
				if not require_full or st.player.block >= req_b:
					var paid_b: int = mini(st.player.block, req_b)
					if paid_b > 0:
						st.player.block -= paid_b
						events.append({"type": "block_gained", "unit_id": st.player.id, "amount": -paid_b, "total_block": st.player.block})
						var sb_en: int = int(eff.get("gain_energy", 0))
						if sb_en > 0:
							st.energy += sb_en
							events.append({"type": "energy_changed", "delta": sb_en, "energy": st.energy})
						var sb_dr: int = int(eff.get("draw", 0))
						if sb_dr > 0:
							controller.draw_cards(sb_dr, events)
						var bm_div: int = int(eff.get("burn_mark_divisor", 0))
						if bm_div > 0:
							var bm_add: int = maxi(1, int(paid_b / bm_div))
							var sbt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
							if sbt != null:
								controller.apply_status_to_unit(sbt, "burn_mark", bm_add, "spend_block", events)
						var fm_div: int = int(eff.get("frost_mark_divisor", 0))
						if fm_div > 0:
							var fm_add: int = maxi(1, int(paid_b / fm_div))
							var sft: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
							if sft != null:
								controller.apply_status_to_unit(sft, "frost_mark", fm_add, "spend_block", events)
						var dmg_mult_sb: float = float(eff.get("damage_mult", 0.0))
						if dmg_mult_sb > 0.0:
							var sb_dmg: int = maxi(1, int(round(float(paid_b) * dmg_mult_sb)))
							var sdt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
							if sdt != null:
								var f_sb_d: int = DamageCalculator.calculate_attack_damage(sb_dmg, st.player, sdt, card, st)
								controller.apply_attack_damage(st.player, sdt, f_sb_d, events)
						controller.dispatch_trigger("on_block_spent", {"amount": paid_b}, events)

		"coat_hand_oil":
			var oil_scope: String = str(eff.get("scope", "leftmost_attack")) # leftmost_attack | attacks | skills | leftmost | all
			var candidates_oil: Array[CardInstance] = []
			for ho in st.hand:
				if ho.definition.unplayable:
					continue
				if oil_scope in ["leftmost_attack", "attacks"] and ho.definition.type != "attack":
					continue
				if oil_scope == "skills" and ho.definition.type != "skill":
					continue
				candidates_oil.append(ho)
				if oil_scope in ["leftmost_attack", "leftmost"]:
					break
			if candidates_oil.is_empty() and oil_scope == "leftmost_attack":
				for ho2 in st.hand:
					if not ho2.definition.unplayable:
						candidates_oil.append(ho2)
						break
			for oc in candidates_oil:
				oc.bonus_damage += int(eff.get("bonus_damage", 0))
				oc.bonus_block += int(eff.get("bonus_block", 0))
				var o_cd: int = int(eff.get("cost_delta", 0))
				if o_cd != 0:
					oc.combat_cost_modifier += o_cd
				oc.oil_burn_mark += int(eff.get("burn_mark", 0))
				oc.oil_frost_mark += int(eff.get("frost_mark", 0))
				oc.oil_block_on_play += int(eff.get("block_on_play", 0))

		# === Phase 18.0 《愚者》与六大经典角色 Mod 忠实复刻原子动作 ===
		"shoot_arrow":
			st.arrows_ui_unlocked = true
			var free_arr: bool = bool(eff.get("free_arrow", false))
			var arr_cost: int = 0 if free_arr else maxi(1, int(eff.get("arrow_cost", 1)))
			if not free_arr and st.arrows_available < arr_cost:
				controller._sync_arrows_badge(events)
				return false
			if arr_cost > 0:
				st.arrows_available = maxi(0, st.arrows_available - arr_cost)
				controller._sync_arrows_badge(events)
			var arr_base: int = ValueResolver.resolve_int(eff.get("amount", 8), st, ctx)
			if card != null:
				arr_base += card.bonus_damage
			var arr_hits: int = maxi(1, ValueResolver.resolve_int(eff.get("hits", 1), st, ctx))
			var arr_tgt_mode: String = str(eff.get("target", "enemy"))
			var arr_impaled_placed: bool = false
			var arr_on_kill: Array = eff.get("on_kill_actions", [])
			for _ah in range(arr_hits):
				if st.is_combat_over():
					break
				var avics: Array[UnitState] = _resolve_damage_targets(arr_tgt_mode, target_enemy, controller, ctx)
				for av in avics:
					if not av.is_alive():
						continue
					var f_admg: int = DamageCalculator.calculate_attack_damage(arr_base, st.player, av, card, st)
					controller.apply_attack_damage(st.player, av, f_admg, events, {"is_aoe": arr_tgt_mode == "all_enemies", "aoe_wave": _ah, "aoe_card_id": card.definition.id if card != null else "shoot_arrow"})
					if not free_arr and not arr_impaled_placed and av.is_alive() and arr_cost > 0:
						arr_impaled_placed = true
						events.append({"type": "arrow_shot", "target_id": av.id, "returned_immediately": false})
						controller.apply_status_to_unit(av, "impaled_arrows", arr_cost, "shoot_arrow", events)
					elif not free_arr and not arr_impaled_placed and not av.is_alive() and arr_cost > 0:
						# 射箭直接一击毙命时立即回收该支箭矢！
						arr_impaled_placed = true
						events.append({"type": "arrow_shot", "target_id": av.id, "returned_immediately": true})
						events.append({"type": "arrow_returned", "from_enemy_id": av.id, "count": arr_cost, "reason": "kill"})
						st.arrows_available = mini(st.max_arrows, st.arrows_available + arr_cost)
						controller._sync_arrows_badge(events)
					if not av.is_alive():
						if not arr_on_kill.is_empty():
							execute_actions(arr_on_kill, controller, ctx, events)
						controller.dispatch_trigger("on_enemy_killed", {"enemy_id": av.id, "card_uid": card.uid if card != null else -1}, events)

		"dislodge_arrows":
			var d_tgt_mode: String = str(eff.get("target", "enemy"))
			var d_max_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 99), st, ctx))
			var dmg_per_a: int = int(eff.get("damage_per_arrow", 0))
			var blk_per_a: int = int(eff.get("block_per_arrow", 0))
			var drw_per_a: int = int(eff.get("draw_per_arrow", 0))
			var vul_per_a: int = int(eff.get("vuln_per_arrow", 0))
			var total_pulled: int = 0
			var targets_d: Array[UnitState] = _resolve_damage_targets(d_tgt_mode, target_enemy, controller, ctx)
			for dt in targets_d:
				if dt == null or not dt.is_alive():
					continue
				var pulled_i: int = controller.dislodge_arrows_from_enemy(dt, d_max_cnt, events, "card")
				if pulled_i > 0:
					total_pulled += pulled_i
					if dmg_per_a > 0 and dt.is_alive():
						var f_pdmg: int = DamageCalculator.calculate_attack_damage(pulled_i * dmg_per_a, st.player, dt, card, st)
						controller.apply_attack_damage(st.player, dt, f_pdmg, events)
					if vul_per_a > 0 and dt.is_alive():
						controller.apply_status_to_unit(dt, "vulnerable", pulled_i * vul_per_a, "dislodge", events)
			if total_pulled > 0 and st.player != null and st.player.is_alive():
				if blk_per_a > 0:
					var f_pblk: int = DamageCalculator.calculate_block_gain(total_pulled * blk_per_a, st.player)
					st.player.block += f_pblk
					events.append({"type": "block_gained", "unit_id": st.player.id, "amount": f_pblk, "total_block": st.player.block})
				if drw_per_a > 0:
					controller.draw_cards(total_pulled * drw_per_a, events)

		"gain_quiver":
			var q_inc: int = maxi(1, ValueResolver.resolve_int(eff.get("amount", 1), st, ctx))
			st.arrows_ui_unlocked = true
			st.max_arrows += q_inc
			st.arrows_available = mini(st.max_arrows, st.arrows_available + q_inc)
			if st.player != null:
				controller.apply_status_to_unit(st.player, "quiver_max", q_inc, "quiver", events)
			controller._sync_arrows_badge(events)

		"convert_sadness_to_joy":
			var joy_def: CardDefinition = controller.card_db.get_card("fool_joy")
			var joy_upg: bool = bool(eff.get("upgraded", false))
			var inc_disc: bool = bool(eff.get("include_discard", false))
			var converted_n: int = 0
			if joy_def != null:
				for i_s in range(st.hand.size()):
					var hc_s: CardInstance = st.hand[i_s]
					if hc_s.definition.id == "fool_sadness" or (bool(eff.get("any_status", false)) and hc_s.definition.type == "status"):
						var old_sn: String = hc_s.get_display_name()
						var new_joy := CardInstance.new(hc_s.uid, joy_def, joy_upg)
						st.hand[i_s] = new_joy
						converted_n += 1
						events.append({"type": "card_transformed", "card_uid": hc_s.uid, "from_card_name": old_sn, "into_card_id": "fool_joy", "into_card_name": new_joy.get_display_name()})
						controller.on_card_generated_in_combat(joy_def, events)
				if inc_disc:
					for j_s in range(st.discard_pile.size()):
						if st.discard_pile[j_s].definition.id == "fool_sadness":
							st.discard_pile[j_s] = CardInstance.new(st.discard_pile[j_s].uid, joy_def, joy_upg)
							converted_n += 1
			if converted_n > 0 and st.player != null and st.player.is_alive():
				var je_s: int = st.player.get_status("joyful_echo")
				if je_s > 0:
					st.player.block += je_s * converted_n
					events.append({"type": "block_gained", "unit_id": st.player.id, "amount": je_s * converted_n, "total_block": st.player.block})
				var dmg_per_s: int = int(eff.get("damage_per_converted", 0))
				if dmg_per_s > 0:
					var stgt: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
					if stgt != null:
						var f_sd: int = DamageCalculator.calculate_attack_damage(converted_n * dmg_per_s, st.player, stgt, card, st)
						controller.apply_attack_damage(st.player, stgt, f_sd, events)
				var blk_per_s: int = int(eff.get("block_per_converted", 0))
				if blk_per_s > 0:
					var f_sb2: int = DamageCalculator.calculate_block_gain(converted_n * blk_per_s, st.player)
					st.player.block += f_sb2
					events.append({"type": "block_gained", "unit_id": st.player.id, "amount": f_sb2, "total_block": st.player.block})

		"melody_strike":
			var mel_cnt: int = st.get_active_melodies_count()
			var m_base: int = ValueResolver.resolve_int(eff.get("amount", 6), st, ctx)
			if card != null:
				m_base += card.bonus_damage
			var base_h: int = maxi(1, int(eff.get("base_hits", 1)))
			var per_m_h: int = int(eff.get("hits_per_melody", 1))
			var total_mh: int = maxi(1, base_h + mel_cnt * per_m_h)
			var m_tgt_mode: String = str(eff.get("target", "enemy"))
			for _mh in range(total_mh):
				if st.is_combat_over():
					break
				var mvics: Array[UnitState] = _resolve_damage_targets(m_tgt_mode, target_enemy, controller, ctx)
				for mv in mvics:
					if mv.is_alive():
						var f_md: int = DamageCalculator.calculate_attack_damage(m_base, st.player, mv, card, st)
						controller.apply_attack_damage(st.player, mv, f_md, events, {"is_aoe": m_tgt_mode == "all_enemies", "aoe_wave": _mh, "aoe_card_id": card.definition.id if card != null else "melody_strike"})
			if mel_cnt >= 3 and bool(eff.get("consume_full_chord", false)) and st.player != null:
				st.player.set_status("melody_wah", 0)
				st.player.set_status("melody_cho", 0)
				st.player.set_status("melody_ki", 0)
				var chord_en: int = int(eff.get("chord_energy", 2))
				if chord_en > 0:
					st.energy += chord_en
					events.append({"type": "energy_changed", "delta": chord_en, "energy": st.energy})
				var chord_dr: int = int(eff.get("chord_draw", 2))
				if chord_dr > 0:
					controller.draw_cards(chord_dr, events)

		"generate_tarot_card":
			var t_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var t_upg: bool = bool(eff.get("upgraded", false))
			var t_free: bool = bool(eff.get("free_this_turn", false))
			var tarot_pool: Array[String] = ["tarot_chariot", "tarot_tower", "tarot_star", "tarot_judgement"]
			for _ti in range(t_cnt):
				var t_id: String = tarot_pool[controller.rng.randi_range(0, tarot_pool.size() - 1)]
				var tdef: CardDefinition = controller.card_db.get_card(t_id)
				if tdef != null:
					controller.create_card_into_pile(tdef, "hand", t_free, events, t_upg)

		"consume_ritual":
			if st.player != null:
				var cur_rit: int = st.player.get_status("ritual")
				if cur_rit > 0:
					var max_c_r: int = maxi(1, ValueResolver.resolve_int(eff.get("max_consume", 99), st, ctx))
					var used_r: int = mini(cur_rit, max_c_r)
					controller.apply_status_to_unit(st.player, "ritual", -used_r, "consume_ritual", events)
					st.ritual_consumed_combat += used_r
					var r_dmg: int = int(eff.get("damage_per_stack", 0))
					if r_dmg > 0:
						var rt_mode: String = str(eff.get("target", "enemy"))
						var rvics: Array[UnitState] = _resolve_damage_targets(rt_mode, target_enemy, controller, ctx)
						for rv_u in rvics:
							if rv_u.is_alive():
								var f_rd: int = DamageCalculator.calculate_attack_damage(used_r * r_dmg, st.player, rv_u, card, st)
								controller.apply_attack_damage(st.player, rv_u, f_rd, events, {"is_aoe": rt_mode == "all_enemies", "aoe_wave": 0, "aoe_card_id": card.definition.id if card != null else "consume_ritual"})
					var r_blk: int = int(eff.get("block_per_stack", 0))
					if r_blk > 0:
						var f_rb: int = DamageCalculator.calculate_block_gain(used_r * r_blk, st.player)
						st.player.block += f_rb
						events.append({"type": "block_gained", "unit_id": st.player.id, "amount": f_rb, "total_block": st.player.block})
					var r_en: int = int(eff.get("energy_per_stack", 0))
					if r_en > 0:
						st.energy += used_r * r_en
						events.append({"type": "energy_changed", "delta": used_r * r_en, "energy": st.energy})
					var r_dr: int = int(eff.get("draw_per_stack", 0))
					if r_dr > 0:
						controller.draw_cards(used_r * r_dr, events)

		"unsheathe_sword":
			var u_cnt: int = maxi(0, ValueResolver.resolve_int(eff.get("amount", 1), st, ctx))
			if u_cnt > 0:
				controller.unsheathe_swords(u_cnt, events)

		"sheathe_sword":
			var raw_s_amt: int = ValueResolver.resolve_int(eff.get("amount", -1), st, ctx)
			var pulled_s: int = controller.sheathe_swords(raw_s_amt, events)
			if pulled_s > 0:
				var blk_ps: int = int(eff.get("block_per_sword", 0))
				if blk_ps > 0 and st.player != null:
					var f_sblk: int = DamageCalculator.calculate_block_gain(pulled_s * blk_ps, st.player)
					st.player.block += f_sblk
					events.append({"type": "block_gained", "unit_id": st.player.id, "amount": f_sblk, "total_block": st.player.block})
				var dmg_ps: int = int(eff.get("damage_per_sword", 0))
				if dmg_ps > 0:
					var s_tmode: String = str(eff.get("target", "enemy"))
					var s_vics: Array[UnitState] = _resolve_damage_targets(s_tmode, target_enemy, controller, ctx)
					for sv in s_vics:
						if sv.is_alive():
							var f_sdmg: int = DamageCalculator.calculate_attack_damage(pulled_s * dmg_ps, st.player, sv, card, st)
							controller.apply_attack_damage(st.player, sv, f_sdmg, events, {"is_aoe": s_tmode == "all_enemies", "aoe_wave": 0, "aoe_card_id": card.definition.id if card != null else "sheathe_sword"})
				var vig_ps: int = int(eff.get("vigor_per_sword", 0))
				if vig_ps > 0 and st.player != null:
					controller.apply_status_to_unit(st.player, "vigor", pulled_s * vig_ps, "sheathe_sword", events)
				var en_ps: int = int(eff.get("energy_per_sword", 0))
				if en_ps > 0:
					st.energy += pulled_s * en_ps
					events.append({"type": "energy_changed", "delta": pulled_s * en_ps, "energy": st.energy})
				var dr_ps: int = int(eff.get("draw_per_sword", 0))
				if dr_ps > 0:
					controller.draw_cards(pulled_s * dr_ps, events)
				var if_dr: int = int(eff.get("if_sheathed_draw", 0))
				if if_dr > 0:
					controller.draw_cards(if_dr, events)
				var if_en: int = int(eff.get("if_sheathed_energy", 0))
				if if_en > 0:
					st.energy += if_en
					events.append({"type": "energy_changed", "delta": if_en, "energy": st.energy})

		"shatter_sword":
			var sh_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("amount", 1), st, ctx))
			var frag_pile: String = str(eff.get("fragment_pile", "discard"))
			var frag_n: int = int(eff.get("fragment_count", 1))
			var broken_n: int = controller.shatter_swords(sh_cnt, frag_pile, frag_n, events)
			ctx["last_shattered_count"] = broken_n
			if broken_n > 0:
				var then_sh: Array = eff.get("then_actions", [])
				if not then_sh.is_empty():
					if execute_actions(then_sh, controller, ctx, events):
						return true
			else:
				var else_sh: Array = eff.get("else_actions", [])
				if not else_sh.is_empty():
					if execute_actions(else_sh, controller, ctx, events):
						return true

		"forge_sword":
			var fg_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("amount", 1), st, ctx))
			var unsh_now: bool = bool(eff.get("unsheathe_now", false))
			controller.forge_new_swords(fg_cnt, unsh_now, events)

		"damage_vigor_mult":
			var vm_base: int = ValueResolver.resolve_int(eff.get("amount", 10), st, ctx)
			if card != null:
				vm_base += card.bonus_damage
			var vm_hits: int = maxi(1, ValueResolver.resolve_int(eff.get("hits", 1), st, ctx))
			var vm_tmode: String = str(eff.get("target", "enemy"))
			var vm_on_kill: Array = eff.get("on_kill_actions", [])
			for _vh in range(vm_hits):
				if st.is_combat_over():
					break
				var vvics: Array[UnitState] = _resolve_damage_targets(vm_tmode, target_enemy, controller, ctx)
				for vv in vvics:
					if not vv.is_alive():
						continue
					var was_a_v: bool = vv.is_alive()
					var f_vdmg: int = DamageCalculator.calculate_attack_damage(vm_base, st.player, vv, card, st)
					controller.apply_attack_damage(st.player, vv, f_vdmg, events, {"is_aoe": vm_tmode == "all_enemies", "aoe_wave": _vh, "aoe_card_id": card.definition.id if card != null else "damage_vigor_mult"})
					if was_a_v and not vv.is_alive():
						if not vm_on_kill.is_empty():
							execute_actions(vm_on_kill, controller, ctx, events)
						controller.dispatch_trigger("on_enemy_killed", {"enemy_id": vv.id, "card_uid": card.uid if card != null else -1}, events)
			if st.player != null and st.player.get_status("vigor") > 0:
				var cur_v2: int = st.player.get_status("vigor")
				var kept_v2: int = int(cur_v2 / 2) if st.player.get_status("half_vigor_retain") > 0 else 0
				st.player.set_status("vigor", kept_v2)
				events.append({"type": "status_changed", "unit_id": st.player.id, "status": "vigor", "delta": kept_v2 - cur_v2, "value": kept_v2, "trigger": "vigor_consumed"})
					var r_str: int = int(eff.get("str_per_stack", 0))
					if r_str > 0:
						controller.apply_status_to_unit(st.player, "strength", used_r * r_str, "consume_ritual", events)
					var ba_r: int = st.player.get_status("blood_altar")
					if ba_r > 0:
						for e_bar in st.enemies:
							if e_bar.is_alive():
								controller.apply_attack_damage(st.player, e_bar, ba_r, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "blood_altar"})

		"perform_sacrifice":
			if st.player != null:
				if bool(eff.get("consume", false)):
					var cur_sac: int = st.player.get_status("sacrifice_rite")
					if cur_sac > 0:
						controller.apply_status_to_unit(st.player, "sacrifice_rite", -cur_sac, "consume_sacrifice", events)
						var s_dmg: int = int(eff.get("damage_per_stack", 0))
						if s_dmg > 0:
							var st_mode: String = str(eff.get("target", "all_enemies"))
							for sv_u in _resolve_damage_targets(st_mode, target_enemy, controller, ctx):
								if sv_u.is_alive():
									var f_sac_d: int = DamageCalculator.calculate_attack_damage(cur_sac * s_dmg, st.player, sv_u, card, st)
									controller.apply_attack_damage(st.player, sv_u, f_sac_d, events, {"is_aoe": st_mode == "all_enemies", "aoe_wave": 0, "aoe_card_id": "sacrifice"})
						var s_blk: int = int(eff.get("block_per_stack", 0))
						if s_blk > 0:
							var f_sac_b: int = DamageCalculator.calculate_block_gain(cur_sac * s_blk, st.player)
							st.player.block += f_sac_b
							events.append({"type": "block_gained", "unit_id": st.player.id, "amount": f_sac_b, "total_block": st.player.block})
				else:
					var add_sac: int = maxi(1, ValueResolver.resolve_int(eff.get("amount", 1), st, ctx))
					controller.apply_status_to_unit(st.player, "sacrifice_rite", add_sac, "sacrifice", events)

		"add_feathers":
			var f_mode: String = str(eff.get("mode", "random"))
			var f_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var f_upg: bool = bool(eff.get("upgraded", false))
			var f_pool: Array[String] = ["feather_black", "feather_blue", "feather_gold"]
			if f_mode == "all_three":
				for fid in f_pool:
					var fd_a: CardDefinition = controller.card_db.get_card(fid)
					if fd_a != null:
						controller.create_card_into_pile(fd_a, "hand", false, events, f_upg)
			else:
				for _fi in range(f_cnt):
					var pick_fid: String = "feather_" + f_mode if ("feather_" + f_mode) in f_pool else f_pool[controller.rng.randi_range(0, f_pool.size() - 1)]
					var fd_p: CardDefinition = controller.card_db.get_card(pick_fid)
					if fd_p != null:
						controller.create_card_into_pile(fd_p, "hand", false, events, f_upg)

		"produce_material":
			var pm_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var pm_pile: String = str(eff.get("pile", "hand"))
			controller.produce_engineer_material(pm_cnt, pm_pile, events)

		"consume_material":
			var cm_max: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var cm_stock: bool = bool(eff.get("allow_stock", true))
			var req_full_m: bool = bool(eff.get("require_full", false))
			if req_full_m and st.count_materials(cm_stock) < cm_max:
				var else_m: Array = eff.get("else_actions", [])
				if not else_m.is_empty():
					return execute_actions(else_m, controller, ctx, events)
				return false
			var used_m: int = controller.consume_engineer_materials(cm_max, cm_stock, events)
			if used_m > 0:
				var dm_per: int = int(eff.get("damage_per_mat", 0))
				if dm_per > 0:
					var mt_mode: String = str(eff.get("target", "enemy"))
					for mv_m in _resolve_damage_targets(mt_mode, target_enemy, controller, ctx):
						if mv_m.is_alive():
							var f_md2: int = DamageCalculator.calculate_attack_damage(used_m * dm_per, st.player, mv_m, card, st)
							controller.apply_attack_damage(st.player, mv_m, f_md2, events, {"is_aoe": mt_mode == "all_enemies", "aoe_wave": 0, "aoe_card_id": card.definition.id if card != null else "consume_mat"})
				var bm_per: int = int(eff.get("block_per_mat", 0))
				if bm_per > 0 and st.player != null:
					var f_mb: int = DamageCalculator.calculate_block_gain(used_m * bm_per, st.player)
					st.player.block += f_mb
					events.append({"type": "block_gained", "unit_id": st.player.id, "amount": f_mb, "total_block": st.player.block})
				var em_per: int = int(eff.get("energy_per_mat", 0))
				if em_per > 0:
					st.energy += used_m * em_per
					events.append({"type": "energy_changed", "delta": used_m * em_per, "energy": st.energy})
				var drm_per: int = int(eff.get("draw_per_mat", 0))
				if drm_per > 0:
					controller.draw_cards(used_m * drm_per, events)
				var oil_per: int = int(eff.get("oil_per_mat", 0))
				if oil_per > 0:
					var ot_mode: String = str(eff.get("target", "enemy"))
					for ov_m in _resolve_damage_targets(ot_mode, target_enemy, controller, ctx):
						if ov_m.is_alive():
							controller.apply_status_to_unit(ov_m, "oil", used_m * oil_per, "consume_mat", events)
				var then_m: Array = eff.get("then_actions", [])
				if not then_m.is_empty():
					return execute_actions(then_m, controller, ctx, events)
			else:
				var else_m2: Array = eff.get("else_actions", [])
				if not else_m2.is_empty():
					return execute_actions(else_m2, controller, ctx, events)

		"consume_card_charge":
			if card != null:
				var req_ch_c: int = maxi(1, int(eff.get("min", maxi(1, card.get_charge_max(st)))))
				if card.charge_current >= req_ch_c:
					if bool(eff.get("spend_all", false)):
						card.charge_current = 0
					else:
						card.charge_current = maxi(0, card.charge_current - req_ch_c)
					var then_ch: Array = eff.get("then_actions", [])
					if not then_ch.is_empty():
						return execute_actions(then_ch, controller, ctx, events)
				else:
					var else_ch: Array = eff.get("else_actions", [])
					if not else_ch.is_empty():
						return execute_actions(else_ch, controller, ctx, events)

		"detonate_oil":
			var oil_tgt_mode: String = str(eff.get("target", "enemy"))
			var dmg_per_o: int = maxi(1, int(eff.get("dmg_per_oil", 4)))
			var keep_half: bool = bool(eff.get("keep_half", false))
			for ov_o in _resolve_damage_targets(oil_tgt_mode, target_enemy, controller, ctx):
				if ov_o == null or not ov_o.is_alive():
					continue
				var cur_oil: int = ov_o.get_status("oil")
				if cur_oil <= 0:
					continue
				var next_oil: int = int(cur_oil / 2) if keep_half else 0
				ov_o.set_status("oil", next_oil)
				events.append({"type": "status_changed", "unit_id": ov_o.id, "status": "oil", "delta": next_oil - cur_oil, "value": next_oil, "trigger": "oil_detonate"})
				var f_od: int = DamageCalculator.calculate_attack_damage(cur_oil * dmg_per_o, st.player, ov_o, card, st)
				controller.apply_attack_damage(st.player, ov_o, f_od, events, {"is_aoe": oil_tgt_mode == "all_enemies", "aoe_wave": 0, "aoe_card_id": card.definition.id if card != null else "detonate_oil"})

		"gain_elements":
			if st.player != null:
				var gi_e: int = int(eff.get("ignis", 0))
				var gt_e: int = int(eff.get("terra", 0))
				var ga_e: int = int(eff.get("aqua", 0))
				var gr_e: int = int(eff.get("random", 0))
				if gi_e != 0:
					controller.apply_status_to_unit(st.player, "elem_ignis", gi_e, "elements", events)
				if gt_e != 0:
					controller.apply_status_to_unit(st.player, "elem_terra", gt_e, "elements", events)
				if ga_e != 0:
					controller.apply_status_to_unit(st.player, "elem_aqua", ga_e, "elements", events)
				var e_ids: Array[String] = ["elem_ignis", "elem_terra", "elem_aqua"]
				for _ri in range(gr_e):
					var r_eid: String = e_ids[controller.rng.randi_range(0, 2)]
					controller.apply_status_to_unit(st.player, r_eid, 1, "elements", events)

		"craft_rune":
			var r_type: String = str(eff.get("rune_type", "firestone"))
			var r_pot: int = maxi(1, ValueResolver.resolve_int(eff.get("potency", 4), st, ctx))
			var ic_r: int = maxi(0, int(eff.get("ignis_cost", 0)))
			var tc_r: int = maxi(0, int(eff.get("terra_cost", 0)))
			var ac_r: int = maxi(0, int(eff.get("aqua_cost", 0)))
			var fbi_r: int = maxi(0, int(eff.get("fallback_ignis", ic_r)))
			var fbt_r: int = maxi(0, int(eff.get("fallback_terra", tc_r)))
			var fba_r: int = maxi(0, int(eff.get("fallback_aqua", ac_r)))
			controller.craft_runesmith_rune(r_type, r_pot, ic_r, tc_r, ac_r, fbi_r, fbt_r, fba_r, card, events)

		"break_rune":
			var br_mode: String = str(eff.get("mode", "front")) # front | back | all
			var br_cnt: int = maxi(1, ValueResolver.resolve_int(eff.get("count", 1), st, ctx))
			var br_mult: int = maxi(1, int(eff.get("mult", 2)))
			controller.break_runesmith_runes(br_mode, br_cnt, br_mult, target_enemy, events)

		"enhance_hand":
			var eh_mode: String = str(eff.get("mode", "leftmost")) # leftmost | random | all | attacks | skills
			var eh_cnt: int = maxi(1, int(eff.get("count", 1)))
			var eh_stacks: int = maxi(1, int(eff.get("stacks", 1)))
			var eh_stasis: bool = bool(eff.get("grant_stasis", false))
			var eh_cands: Array[CardInstance] = []
			for hc_e in st.hand:
				if hc_e.definition.unplayable:
					continue
				if eh_mode == "attacks" and hc_e.definition.type != "attack":
					continue
				if eh_mode == "skills" and hc_e.definition.type != "skill":
					continue
				eh_cands.append(hc_e)
			if eh_mode in ["all", "attacks", "skills"]:
				for ec_i in eh_cands:
					ec_i.enhance_stacks += eh_stacks
					if eh_stasis:
						ec_i.stasis_locked = true
			elif eh_mode == "leftmost":
				for k_e in range(mini(eh_cnt, eh_cands.size())):
					eh_cands[k_e].enhance_stacks += eh_stacks
					if eh_stasis:
						eh_cands[k_e].stasis_locked = true
			else:
				for _re in range(mini(eh_cnt, eh_cands.size())):
					var r_idx: int = controller.rng.randi_range(0, eh_cands.size() - 1)
					eh_cands[r_idx].enhance_stacks += eh_stacks
					if eh_stasis:
						eh_cands[r_idx].stasis_locked = true
					eh_cands.remove_at(r_idx)

		"downgrade_hand":
			var dg_cnt: int = maxi(1, int(eff.get("count", 1)))
			var downgraded_n: int = 0
			for _dgi in range(dg_cnt):
				var pick_dg: CardInstance = null
				for hc_dg in st.hand:
					if hc_dg.stasis_locked:
						pick_dg = hc_dg
						break
				if pick_dg == null:
					for hc_dg2 in st.hand:
						if hc_dg2.enhance_stacks > 0:
							pick_dg = hc_dg2
							break
				if pick_dg == null:
					for hc_dg3 in st.hand:
						if hc_dg3.upgraded:
							pick_dg = hc_dg3
							break
				if pick_dg != null:
					downgraded_n += 1
					if pick_dg.stasis_locked:
						pick_dg.stasis_locked = false
					elif pick_dg.enhance_stacks > 0:
						pick_dg.enhance_stacks = maxi(0, pick_dg.enhance_stacks - 1)
					elif pick_dg.upgraded:
						pick_dg.upgraded = false
			if downgraded_n > 0 and bool(eff.get("bonus_on_downgrade", false)):
				var dg_en: int = int(eff.get("bonus_energy", 0))
				if dg_en > 0:
					st.energy += dg_en
					events.append({"type": "energy_changed", "delta": dg_en, "energy": st.energy})
				var dg_dr: int = int(eff.get("bonus_draw", 0))
				if dg_dr > 0:
					controller.draw_cards(dg_dr, events)

		"gain_combat_gold":
			var g_gold: int = maxi(1, ValueResolver.resolve_int(eff.get("amount", 4), st, ctx))
			if st.player != null:
				controller.apply_status_to_unit(st.player, "combat_gold", g_gold, "gambler", events)

		"spend_combat_gold":
			if st.player != null:
				var cur_gold: int = st.player.get_status("combat_gold")
				var spend_all_g: bool = bool(eff.get("all", false))
				var req_g: int = cur_gold if spend_all_g else maxi(1, ValueResolver.resolve_int(eff.get("cost", 4), st, ctx))
				var req_full_g: bool = bool(eff.get("require_full", true))
				if cur_gold <= 0 or (req_full_g and not spend_all_g and cur_gold < req_g):
					var else_g: Array = eff.get("else_actions", [])
					if not else_g.is_empty():
						return execute_actions(else_g, controller, ctx, events)
					return false
				var paid_g: int = mini(cur_gold, req_g)
				controller.apply_status_to_unit(st.player, "combat_gold", -paid_g, "spend_gold", events)
				st.gold_spent_this_turn += paid_g
				st.gold_spent_combat += paid_g
				var he_g: int = st.player.get_status("house_edge")
				if he_g > 0:
					for ehe2 in st.enemies:
						if ehe2.is_alive():
							controller.apply_attack_damage(st.player, ehe2, he_g, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "house_edge"})
				controller.advance_gambler_contracts("gold_spent", paid_g, events)
				var dmg_pg: int = int(eff.get("damage_per_gold", 0))
				if dmg_pg > 0:
					var gt_mode: String = str(eff.get("target", "enemy"))
					for gv_g in _resolve_damage_targets(gt_mode, target_enemy, controller, ctx):
						if gv_g.is_alive():
							var f_gd: int = DamageCalculator.calculate_attack_damage(paid_g * dmg_pg, st.player, gv_g, card, st)
							controller.apply_attack_damage(st.player, gv_g, f_gd, events, {"is_aoe": gt_mode == "all_enemies", "aoe_wave": 0, "aoe_card_id": card.definition.id if card != null else "spend_gold"})
				var blk_pg: int = int(eff.get("block_per_gold", 0))
				if blk_pg > 0:
					var f_gb: int = DamageCalculator.calculate_block_gain(paid_g * blk_pg, st.player)
					st.player.block += f_gb
					events.append({"type": "block_gained", "unit_id": st.player.id, "amount": f_gb, "total_block": st.player.block})
				var then_g: Array = eff.get("then_actions", [])
				if not then_g.is_empty():
					return execute_actions(then_g, controller, ctx, events)

		"sign_contract":
			var ct_cond: String = str(eff.get("cond", "cards_played"))
			var ct_val: int = maxi(1, int(eff.get("target_val", 3)))
			var ct_rk: String = str(eff.get("reward_kind", "damage_all"))
			var ct_amt: int = maxi(1, ValueResolver.resolve_int(eff.get("reward_amt", 14), st, ctx))
			controller.sign_gambler_contract(ct_cond, ct_val, ct_rk, ct_amt, events)

		"animate_tools":
			var sp_tools: int = int(eff.get("spawn_count", 0))
			var tool_upg: bool = bool(eff.get("upgraded", false))
			var buff_t: int = int(eff.get("buff_damage", 0))
			var fire_all: bool = bool(eff.get("auto_fire", false))
			var tool_def: CardDefinition = controller.card_db.get_card("gambler_tool")
			if tool_def != null and sp_tools > 0:
				for _sti in range(sp_tools):
					controller.create_card_into_pile(tool_def, "hand", false, events, tool_upg)
			if buff_t > 0:
				for p_tl in [st.hand, st.draw_pile, st.discard_pile]:
					for ct_l in p_tl:
						if (ct_l as CardInstance).definition.id == "gambler_tool":
							(ct_l as CardInstance).bonus_damage += buff_t
			if fire_all:
				var all_tools: Array[CardInstance] = []
				for ht_l in st.hand:
					if ht_l.definition.id == "gambler_tool":
						all_tools.append(ht_l)
				for dt_l in st.discard_pile:
					if dt_l.definition.id == "gambler_tool":
						all_tools.append(dt_l)
				for tl_inst in all_tools:
					if st.is_combat_over():
						break
					var ttgt_a: UnitState = target_enemy if (target_enemy != null and target_enemy.is_alive()) else controller._pick_random_alive_enemy()
					if ttgt_a != null:
						var t_ctx: Dictionary = {"card": tl_inst, "target_enemy": ttgt_a, "x_paid": 0, "is_repeat": true}
						execute_actions(tl_inst.get_active_effects(st), controller, t_ctx, events)

		"foresight_scry":
			var scry_amt: int = maxi(1, ValueResolver.resolve_int(eff.get("amount", 3), st, ctx))
			controller.perform_prophet_foresight(scry_amt, events)

		"trigger_prophecy":
			if st.player != null:
				var pr_gain: int = int(eff.get("gain", 0))
				if pr_gain > 0:
					controller.apply_status_to_unit(st.player, "prophecy", pr_gain, "prophecy", events)
				var cur_pr: int = st.player.get_status("prophecy")
				var thresh_pr: int = maxi(1, int(eff.get("threshold", 1)))
				if cur_pr >= thresh_pr and bool(eff.get("consume", true)):
					st.player.set_status("prophecy", 0)
					events.append({"type": "status_changed", "unit_id": st.player.id, "status": "prophecy", "delta": -cur_pr, "value": 0, "trigger": "finality"})
					var pr_dmg: int = int(eff.get("dmg_per_stack", 5))
					if pr_dmg > 0:
						var pt_mode: String = str(eff.get("target", "all_enemies"))
						for pv_p in _resolve_damage_targets(pt_mode, target_enemy, controller, ctx):
							if pv_p.is_alive():
								var f_prd: int = DamageCalculator.calculate_attack_damage(cur_pr * pr_dmg, st.player, pv_p, card, st)
								controller.apply_attack_damage(st.player, pv_p, f_prd, events, {"is_aoe": pt_mode == "all_enemies", "aoe_wave": 0, "aoe_card_id": card.definition.id if card != null else "finality"})
					var pr_blk: int = int(eff.get("block_per_stack", 0))
					if pr_blk > 0:
						var f_prb: int = DamageCalculator.calculate_block_gain(cur_pr * pr_blk, st.player)
						st.player.block += f_prb
						events.append({"type": "block_gained", "unit_id": st.player.id, "amount": f_prb, "total_block": st.player.block})

		"quake_shatter":
			if st.player != null:
				var cur_cr: int = st.player.get_status("crust")
				var spend_all_cr: bool = bool(eff.get("all", false))
				var req_cr: int = cur_cr if spend_all_cr else mini(cur_cr, maxi(0, ValueResolver.resolve_int(eff.get("consume_crust", 2), st, ctx)))
				var blk_div: int = int(eff.get("include_block_div", 0))
				var extra_waves_from_blk: int = 0
				if blk_div > 0 and st.player.block >= blk_div:
					extra_waves_from_blk = int(st.player.block / blk_div)
					st.player.block = 0
					events.append({"type": "block_gained", "unit_id": st.player.id, "amount": 0, "total_block": 0})
				if req_cr > 0:
					controller.apply_status_to_unit(st.player, "crust", -req_cr, "quake_shatter", events)
					st.crust_consumed_combat += req_cr
					var sc_q: int = st.player.get_status("seismic_core")
					if sc_q > 0:
						for esq in st.enemies:
							if esq.is_alive():
								controller.apply_attack_damage(st.player, esq, sc_q * req_cr, events, {"is_aoe": true, "aoe_wave": 0, "aoe_card_id": "seismic_core"})
					controller.dispatch_trigger("on_crust_consumed", {"amount": req_cr}, events)
				var total_q_stacks: int = req_cr + extra_waves_from_blk
				var base_q_dmg: int = int(eff.get("base_damage", 0))
				var per_cr_dmg: int = int(eff.get("dmg_per_crust", 6))
				var raw_qd: int = base_q_dmg + total_q_stacks * per_cr_dmg
				var add_trem: int = int(eff.get("apply_tremor", 0))
				var qt_mode: String = str(eff.get("target", "all_enemies"))
				if raw_qd > 0 or add_trem > 0:
					for qv in _resolve_damage_targets(qt_mode, target_enemy, controller, ctx):
						if not qv.is_alive():
							continue
						var trem_bonus: int = qv.get_status("tremor") * 4 if total_q_stacks > 0 else 0
						if raw_qd + trem_bonus > 0:
							var f_qd: int = DamageCalculator.calculate_attack_damage(raw_qd + trem_bonus, st.player, qv, card, st)
							controller.apply_attack_damage(st.player, qv, f_qd, events, {"is_aoe": qt_mode == "all_enemies", "aoe_wave": 0, "aoe_card_id": card.definition.id if card != null else "quake"})
						if add_trem > 0 and qv.is_alive():
							controller.apply_status_to_unit(qv, "tremor", add_trem, "quake", events)

	return false


static func _handle_discard_hand(
		mode: String,
		count: int,
		remaining_actions: Array,
		controller: CombatController,
		ctx: Dictionary,
		events: Array[Dictionary]
	) -> bool:
	var st: CombatState = controller.state
	var source_card: CardInstance = ctx.get("card", null)
	if st.hand.is_empty():
		ctx["last_discarded_count"] = 0
		return false

	if mode == "all":
		var snap: Array[CardInstance] = st.hand.duplicate()
		ctx["last_discarded_count"] = snap.size()
		for c in snap:
			if st.hand.has(c):
				controller.discard_card_from_hand(c, events)
		return false

	if mode == "random":
		var disc_n: int = 0
		for _i in range(count):
			if st.hand.is_empty():
				break
			var idx: int = controller.rng.randi_range(0, st.hand.size() - 1)
			controller.discard_card_from_hand(st.hand[idx], events)
			disc_n += 1
		ctx["last_discarded_count"] = disc_n
		return false

	# mode == "choose"：若剩余手牌数 <= 需丢弃张数，直接全部丢弃；否则在原位手牌一次选满 count 张并确认
	if st.hand.size() <= count:
		var snap2: Array[CardInstance] = st.hand.duplicate()
		ctx["last_discarded_count"] = snap2.size()
		for c in snap2:
			if st.hand.has(c):
				controller.discard_card_from_hand(c, events)
		return false

	st.phase = CombatState.Phase.PENDING_HAND_CHOICE
	st.pending_hand_choice = {
		"choice_kind": "discard",
		"select_count": count,
		"source_card": source_card,
		"remaining_actions": remaining_actions.duplicate(true),
		"ctx": ctx.duplicate(false),
		"prompt": "请从手牌中选择 %d 张牌丢弃" % count
	}
	events.append({"type": "hand_choice_required", "choice_kind": "discard", "select_count": count})
	return true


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
		var need_ex: int = mini(maxi(1, count), st.hand.size())
		st.phase = CombatState.Phase.PENDING_HAND_CHOICE
		st.pending_hand_choice = {
			"choice_kind": "exhaust",
			"select_count": need_ex,
			"source_card": source_card,
			"remaining_actions": remaining_actions.duplicate(true),
			"ctx": ctx.duplicate(false),
			"prompt": "请从手牌中选择 %d 张牌消耗" % need_ex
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
