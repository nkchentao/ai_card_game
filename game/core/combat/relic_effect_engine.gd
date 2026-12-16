class_name RelicEffectEngine
extends RefCounted

## 《杀戮尖塔 2》全量宝物（遗物）统一执行引擎：
## - 100% 纯数据驱动，覆盖全部 70+ 个局外拾起、房间交互、战斗开始、回合起止、出牌/消耗/弃牌/洗牌/受伤/击杀/充能/耗星/战后钩子；
## - 所有触发均发射标准 `relic_triggered` 事件以驱动顶栏宝物徽章金光脉冲与飘字提示；
## - 完全向后兼容原有 12 位经典涌现英雄与 10 位标准模式二英雄的初始宝物配置。


static func _emit_relic(relic: Dictionary, text: String, events: Array[Dictionary]) -> void:
	events.append({
		"type": "relic_triggered",
		"relic_id": str(relic.get("id", "")),
		"relic_name": str(relic.get("name", "宝物")),
		"text": text
	})


## ==================== 一、局外查询与拾起/房间钩子 ====================

static func get_run_relic_int(relics: Array, key: String) -> int:
	var total: int = 0
	for item in relics:
		if item is Dictionary:
			var effs: Variant = (item as Dictionary).get("effects", {})
			if effs is Dictionary:
				total += int((effs as Dictionary).get(key, 0))
	return total


static func has_run_relic_flag(relics: Array, key: String) -> bool:
	for item in relics:
		if item is Dictionary:
			var effs: Variant = (item as Dictionary).get("effects", {})
			if effs is Dictionary and bool((effs as Dictionary).get(key, false)):
				return true
	return false


static func get_shop_discount_mult(relics: Array) -> float:
	var pct: int = clampi(get_run_relic_int(relics, "shop_discount_pct"), 0, 75)
	return maxf(0.25, 1.0 - float(pct) / 100.0)


static func get_card_remove_discount(relics: Array) -> int:
	return maxi(0, get_run_relic_int(relics, "shop_remove_discount"))


static func should_auto_upgrade_card(relics: Array, cdef: CardDefinition) -> bool:
	if cdef == null:
		return false
	for item in relics:
		if not (item is Dictionary):
			continue
		var effs: Variant = (item as Dictionary).get("effects", {})
		if not (effs is Dictionary):
			continue
		var t: String = str((effs as Dictionary).get("auto_upgrade_reward_type", ""))
		if t.is_empty():
			continue
		if t == "all" or t == cdef.type:
			return true
	return false


static func apply_card_added_relics(
		entry_id: String,
		run_state: Dictionary,
		include_duplicate: bool = true
	) -> Array[String]:
	## 向牌组新增 1 张卡牌时的统一权威宝物联动钩子（覆盖战后选牌、商店购牌、宝物赠牌/塞牌）：
	## - 宾邦（on_card_added_duplicate）：额外复制 N 张同款卡牌入牌组（诅咒/状态塞牌不复制）；
	## - 黑石护符（on_card_added_max_hp）：永久提升最大生命并等量回血；
	## - 招财异鱼（on_card_added_gold）：获得金币（自动联动火龙果 on_gold_gained_max_hp）；
	## - 五轮书（on_card_added_heal_every_5）：累计每添加 5 张牌回复生命。
	var notes: Array[String] = []
	var hp: int = int(run_state.get("hp", 80))
	var max_hp: int = int(run_state.get("max_hp", 80))
	var gold: int = int(run_state.get("gold", 0))
	var deck_ids: Array[String] = []
	for cid in run_state.get("deck_ids", []):
		deck_ids.append(str(cid))
	var bonuses: Dictionary = (run_state.get("bonuses", {}) as Dictionary).duplicate(true)
	var relics_arr: Array = bonuses.get("relics", []) if bonuses.get("relics", []) is Array else []

	if include_duplicate and not entry_id.is_empty():
		var dup_cnt: int = get_run_relic_int(relics_arr, "on_card_added_duplicate")
		for _di in range(mini(2, dup_cnt)):
			deck_ids.append(entry_id)
		if dup_cnt > 0:
			notes.append("额外复制 %d 张" % mini(2, dup_cnt))

	var add_mhp: int = get_run_relic_int(relics_arr, "on_card_added_max_hp")
	if add_mhp > 0:
		max_hp += add_mhp
		hp = mini(max_hp, hp + add_mhp)
		notes.append("最大生命 +%d" % add_mhp)

	var add_gold: int = get_run_relic_int(relics_arr, "on_card_added_gold")
	if add_gold > 0:
		gold += add_gold
		notes.append("金币 +%d" % add_gold)
		var g_mhp: int = get_run_relic_int(relics_arr, "on_gold_gained_max_hp")
		if g_mhp > 0:
			max_hp += g_mhp
			hp = mini(max_hp, hp + g_mhp)

	bonuses["_cards_added_cnt"] = int(bonuses.get("_cards_added_cnt", 0)) + 1
	var h5: int = get_run_relic_int(relics_arr, "on_card_added_heal_every_5")
	if h5 > 0 and (int(bonuses["_cards_added_cnt"]) % 5 == 0):
		hp = mini(max_hp, hp + h5)
		notes.append("五轮书回复 +%d 生命" % h5)

	run_state["hp"] = hp
	run_state["max_hp"] = max_hp
	run_state["gold"] = gold
	run_state["deck_ids"] = deck_ids
	run_state["bonuses"] = bonuses
	return notes


static func apply_pickup_effects(
		relic: Dictionary,
		run_state: Dictionary,
		card_db: CardDatabase,
		relic_db: RelicDatabase,
		rng: SeededRNG,
		allowed_pools: Array[String] = []
	) -> Array[String]:
	## 拾起新宝物时立即执行的局外效果：修改 run_state（hp, max_hp, gold, deck_ids, bonuses, relics），返回可读摘要列表。
	var notes: Array[String] = []
	var effs: Variant = relic.get("effects", {})
	if not (effs is Dictionary):
		return notes
	var e: Dictionary = effs
	var hp: int = int(run_state.get("hp", 80))
	var max_hp: int = int(run_state.get("max_hp", 80))
	var gold: int = int(run_state.get("gold", 0))
	var deck_ids: Array[String] = []
	for cid in run_state.get("deck_ids", []):
		deck_ids.append(str(cid))
	var bonuses: Dictionary = (run_state.get("bonuses", {}) as Dictionary).duplicate(true)
	var relics_arr: Array = []
	if bonuses.get("relics", []) is Array:
		relics_arr = (bonuses.get("relics", []) as Array).duplicate(true)
	var detail: Dictionary = run_state.get("pickup_detail", {})
	if not (detail is Dictionary) or detail.is_empty():
		detail = {
			"card_changes": [],
			"gained_relics": [],
			"gained_potions": [],
			"notes": []
		}
	var d_changes: Array = detail.get("card_changes", [])
	var d_relics: Array = detail.get("gained_relics", [])
	var d_notes: Array = detail.get("notes", [])

	# 1. 最大生命变化
	var d_mhp: int = int(e.get("pickup_max_hp", 0))
	if d_mhp != 0:
		max_hp = maxi(10, max_hp + d_mhp)
		if d_mhp > 0:
			hp = mini(max_hp, hp + d_mhp)
			notes.append("最大生命 +%d" % d_mhp)
		else:
			hp = clampi(hp, 1, max_hp)
			notes.append("最大生命 %d" % d_mhp)

	# 2. 固定或百分比生命回复/损失
	var p_heal_pct: int = int(e.get("pickup_heal_pct", 0))
	if p_heal_pct > 0:
		var h_amt: int = maxi(1, int(ceil(float(max_hp) * float(p_heal_pct) / 100.0)))
		hp = mini(max_hp, hp + h_amt)
		notes.append("生命回复至 %d/%d" % [hp, max_hp])
	var p_heal: int = int(e.get("pickup_heal", 0))
	if p_heal > 0:
		hp = mini(max_hp, hp + p_heal)
		notes.append("回复 +%d 生命" % p_heal)
	elif p_heal < 0:
		hp = maxi(1, hp + p_heal)
		notes.append("失去 %d 生命" % absi(p_heal))

	# 3. 金币变化
	var p_gold: int = int(e.get("pickup_gold", 0))
	if p_gold <= -9000:
		gold = 0
		notes.append("失去全部金币")
	elif p_gold > 0:
		gold += p_gold
		notes.append("获得 +%d 金币" % p_gold)
		var g_mhp: int = get_run_relic_int(relics_arr, "on_gold_gained_max_hp")
		if g_mhp > 0:
			max_hp += g_mhp
			hp = mini(max_hp, hp + g_mhp)
	elif p_gold < 0:
		gold = maxi(0, gold + p_gold)
		notes.append("花费 %d 金币" % absi(p_gold))

	# 4. 永久局外属性加成（+1 能量 / +1 抽牌 / 力量 / 敏捷）
	var p_eng: int = int(e.get("pickup_max_energy", 0))
	if p_eng != 0:
		bonuses["max_energy"] = maxi(1, int(bonuses.get("max_energy", 3)) + p_eng)
		notes.append("每回合能量 %+d" % p_eng)
	var p_draw: int = int(e.get("pickup_bonus_draw", 0))
	if p_draw != 0:
		bonuses["bonus_draw"] = int(bonuses.get("bonus_draw", 0)) + p_draw
		notes.append("每回合抽牌 %+d" % p_draw)
	var p_str: int = int(e.get("pickup_start_strength", 0))
	if p_str != 0:
		bonuses["start_strength"] = int(bonuses.get("start_strength", 0)) + p_str
		notes.append("开局力量 %+d" % p_str)
	var p_dex: int = int(e.get("pickup_start_dexterity", 0))
	if p_dex != 0:
		bonuses["start_dexterity"] = int(bonuses.get("start_dexterity", 0)) + p_dex
		notes.append("开局敏捷 %+d" % p_dex)

	# 5. 随机升级 N 张牌
	var upg_cfg: Variant = e.get("pickup_upgrade_random", null)
	if upg_cfg is Dictionary and card_db != null:
		var u_type: String = str((upg_cfg as Dictionary).get("type", "any"))
		var u_cnt: int = maxi(1, int((upg_cfg as Dictionary).get("count", 1)))
		var cand_idxs: Array[int] = []
		for i in range(deck_ids.size()):
			var entry: String = deck_ids[i]
			if entry.ends_with("+"):
				continue
			var cdef: CardDefinition = card_db.get_card(entry)
			if cdef == null or not cdef.has_upgrade():
				continue
			if u_type == "any" or cdef.type == u_type:
				cand_idxs.append(i)
		var upgraded_cnt: int = 0
		var upgraded_names: Array[String] = []
		while upgraded_cnt < u_cnt and not cand_idxs.is_empty():
			var pick_i: int = rng.randi_range(0, cand_idxs.size() - 1) if rng != null else 0
			var d_idx: int = cand_idxs[pick_i]
			cand_idxs.remove_at(pick_i)
			var old_id: String = deck_ids[d_idx]
			var new_id: String = old_id + "+"
			deck_ids[d_idx] = new_id
			d_changes.append({"kind": "upgraded", "before_id": old_id, "after_id": new_id})
			var ucdef: CardDefinition = card_db.get_card(old_id)
			upgraded_names.append((ucdef.name + "+") if ucdef != null else new_id)
			upgraded_cnt += 1
		if upgraded_cnt > 0:
			notes.append("升级 %s" % "、".join(upgraded_names))

	# 6. 移除 N 张初始基础牌（优先移除各职业基础打击，其次移除基础防御）
	var rm_starter: int = int(e.get("pickup_remove_random_starter", 0))
	if rm_starter > 0:
		var removed: int = 0
		var rm_names: Array[String] = []
		for _ri in range(rm_starter):
			var rm_idx: int = -1
			for i in range(deck_ids.size()):
				var clean: String = deck_ids[i].trim_suffix("+")
				if clean.begins_with("strike") or clean == "m2_strike":
					rm_idx = i
					break
			if rm_idx < 0:
				for i in range(deck_ids.size()):
					var clean2: String = deck_ids[i].trim_suffix("+")
					if clean2.begins_with("defend") or clean2 == "m2_defend":
						rm_idx = i
						break
			if rm_idx >= 0 and deck_ids.size() > 5:
				var rm_id: String = deck_ids[rm_idx]
				deck_ids.remove_at(rm_idx)
				d_changes.append({"kind": "removed", "before_id": rm_id, "after_id": ""})
				if card_db != null:
					var rdef: CardDefinition = card_db.get_card(rm_id.trim_suffix("+"))
					rm_names.append((rdef.name + ("+" if rm_id.ends_with("+") else "")) if rdef != null else rm_id)
				removed += 1
		if removed > 0:
			notes.append("移除 %s" % ("、".join(rm_names) if not rm_names.is_empty() else "%d 张基础牌" % removed))

	# 7. 随机变化 N 张牌
	var tr_cfg: Variant = e.get("pickup_transform_random", null)
	if tr_cfg is Dictionary and card_db != null:
		var t_cnt: int = maxi(1, int((tr_cfg as Dictionary).get("count", 1)))
		var t_upg: bool = bool((tr_cfg as Dictionary).get("upgraded", false))
		var pool_cards: Array[CardDefinition] = _collect_pool_cards(card_db, allowed_pools, "any")
		if not pool_cards.is_empty():
			var cands: Array[int] = []
			for i in range(deck_ids.size()):
				cands.append(i)
			var done_t: int = 0
			var tr_names: Array[String] = []
			while done_t < t_cnt and not cands.is_empty():
				var pi: int = rng.randi_range(0, cands.size() - 1) if rng != null else 0
				var di: int = cands[pi]
				cands.remove_at(pi)
				var old_tr: String = deck_ids[di]
				var rep: CardDefinition = pool_cards[rng.randi_range(0, pool_cards.size() - 1) if rng != null else 0]
				var new_tr: String = rep.id + ("+" if (t_upg and rep.has_upgrade()) else "")
				deck_ids[di] = new_tr
				d_changes.append({"kind": "transformed", "before_id": old_tr, "after_id": new_tr})
				var odef: CardDefinition = card_db.get_card(old_tr.trim_suffix("+"))
				var oname: String = (odef.name + ("+" if old_tr.ends_with("+") else "")) if odef != null else old_tr
				var nname: String = rep.name + ("+" if new_tr.ends_with("+") else "")
				tr_names.append("%s→%s" % [oname, nname])
				done_t += 1
			if done_t > 0:
				notes.append("变化 %s" % "、".join(tr_names))

	# 8. 随机获得 N 张牌（自动触发加牌类宝物钩子）
	var add_cfg: Variant = e.get("pickup_add_random_cards", null)
	if add_cfg is Dictionary and card_db != null:
		var a_rar: String = str((add_cfg as Dictionary).get("rarity", "any"))
		var a_cnt: int = maxi(1, int((add_cfg as Dictionary).get("count", 1)))
		var a_upg: bool = bool((add_cfg as Dictionary).get("upgraded", false))
		var pool_a: Array[CardDefinition] = _collect_pool_cards(card_db, allowed_pools, a_rar)
		if not pool_a.is_empty():
			bonuses["relics"] = relics_arr
			var tmp_rs: Dictionary = {"hp": hp, "max_hp": max_hp, "gold": gold, "deck_ids": deck_ids, "bonuses": bonuses}
			var added_names: Array[String] = []
			for _ai in range(a_cnt):
				var picked_c: CardDefinition = pool_a[rng.randi_range(0, pool_a.size() - 1) if rng != null else 0]
				var make_upg: bool = a_upg or should_auto_upgrade_card(relics_arr, picked_c)
				var new_entry: String = picked_c.id + ("+" if (make_upg and picked_c.has_upgrade()) else "")
				var cur_deck: Array = tmp_rs["deck_ids"]
				var len_before_add: int = cur_deck.size()
				cur_deck.append(new_entry)
				tmp_rs["deck_ids"] = cur_deck
				d_changes.append({"kind": "added", "before_id": "", "after_id": new_entry})
				added_names.append(picked_c.name + ("+" if new_entry.ends_with("+") else ""))
				apply_card_added_relics(new_entry, tmp_rs, true)
				var after_deck: Array = tmp_rs["deck_ids"]
				for extra_i in range(len_before_add + 1, after_deck.size()):
					d_changes.append({"kind": "duplicated", "before_id": "", "after_id": str(after_deck[extra_i])})
			hp = int(tmp_rs["hp"])
			max_hp = int(tmp_rs["max_hp"])
			gold = int(tmp_rs["gold"])
			deck_ids.clear()
			for cid2 in tmp_rs["deck_ids"]:
				deck_ids.append(str(cid2))
			bonuses = tmp_rs["bonuses"]
			relics_arr = bonuses.get("relics", relics_arr)
			notes.append("获得 %s" % "、".join(added_names))

	# 9. 塞入负面/诅咒代价牌（触发黑石护符/五轮书/异鱼，但不触发宾邦复制）
	var curse_cnt: int = int(e.get("pickup_curse_count", 0))
	if curse_cnt > 0 and card_db != null:
		var c_id: String = "wound" if card_db.get_card("wound") != null else "dazed"
		if card_db.get_card(c_id) != null:
			bonuses["relics"] = relics_arr
			var tmp_rs2: Dictionary = {"hp": hp, "max_hp": max_hp, "gold": gold, "deck_ids": deck_ids, "bonuses": bonuses}
			for _ci in range(curse_cnt):
				var cur_deck2: Array = tmp_rs2["deck_ids"]
				cur_deck2.append(c_id)
				tmp_rs2["deck_ids"] = cur_deck2
				d_changes.append({"kind": "cursed", "before_id": "", "after_id": c_id})
				apply_card_added_relics(c_id, tmp_rs2, false)
			hp = int(tmp_rs2["hp"])
			max_hp = int(tmp_rs2["max_hp"])
			gold = int(tmp_rs2["gold"])
			deck_ids.clear()
			for cid3 in tmp_rs2["deck_ids"]:
				deck_ids.append(str(cid3))
			bonuses = tmp_rs2["bonuses"]
			relics_arr = bonuses.get("relics", relics_arr)
			var cdef_c: CardDefinition = card_db.get_card(c_id)
			notes.append("塞入 %d 张【%s】" % [curse_cnt, cdef_c.name if cdef_c != null else c_id])

	for nt in notes:
		d_notes.append(nt)
	detail["card_changes"] = d_changes
	detail["gained_relics"] = d_relics
	detail["notes"] = d_notes

	bonuses["relics"] = relics_arr
	run_state["hp"] = hp
	run_state["max_hp"] = max_hp
	run_state["gold"] = gold
	run_state["deck_ids"] = deck_ids
	run_state["bonuses"] = bonuses
	run_state["pickup_detail"] = detail

	# 10. 额外赠送 N 件随机未拥有 STS2 宝物（防递归爆栈：过滤套娃宝物，并对获赠子宝物递归执行拾起效果！）
	var bonus_rel_cnt: int = int(e.get("pickup_bonus_relics", 0))
	if bonus_rel_cnt > 0 and relic_db != null and not bool(run_state.get("_in_bonus_relic_roll", false)):
		var exclude_set: Array[String] = []
		for r0 in relics_arr:
			if r0 is Dictionary:
				exclude_set.append(str((r0 as Dictionary).get("id", "")))
		for sr in relic_db.get_all_sts2_relics():
			var sef: Variant = sr.get("effects", {})
			if sef is Dictionary and int((sef as Dictionary).get("pickup_bonus_relics", 0)) > 0:
				var srid: String = str(sr.get("id", ""))
				if not exclude_set.has(srid):
					exclude_set.append(srid)
		var gained_names: Array[String] = []
		run_state["_in_bonus_relic_roll"] = true
		for _bi in range(mini(3, bonus_rel_cnt)):
			var cur_d: Array[String] = []
			for d_it in run_state.get("deck_ids", []):
				cur_d.append(str(d_it))
			var extra_r: Dictionary = relic_db.roll_elite_relic(rng, exclude_set, cur_d, card_db)
			if not extra_r.is_empty():
				var eid: String = str(extra_r.get("id", ""))
				exclude_set.append(eid)
				var cur_b: Dictionary = (run_state.get("bonuses", {}) as Dictionary).duplicate(true)
				var cur_r_arr: Array = (cur_b.get("relics", []) as Array).duplicate(true)
				cur_r_arr.append(extra_r)
				cur_b["relics"] = cur_r_arr
				run_state["bonuses"] = cur_b
				var cur_det: Dictionary = run_state.get("pickup_detail", detail)
				var cur_dr: Array = cur_det.get("gained_relics", [])
				cur_dr.append(extra_r.duplicate(true))
				cur_det["gained_relics"] = cur_dr
				run_state["pickup_detail"] = cur_det
				var sub_notes: Array[String] = apply_pickup_effects(extra_r, run_state, card_db, relic_db, rng, allowed_pools)
				var r_disp: String = str(extra_r.get("name", eid))
				if not sub_notes.is_empty():
					r_disp += "(%s)" % "·".join(sub_notes)
				gained_names.append(r_disp)
		run_state.erase("_in_bonus_relic_roll")
		if not gained_names.is_empty():
			var bonus_txt: String = "额外获得宝物：%s" % "、".join(gained_names)
			notes.append(bonus_txt)
			var fin_det: Dictionary = run_state.get("pickup_detail", detail)
			var fin_n: Array = fin_det.get("notes", [])
			fin_n.append(bonus_txt)
			fin_det["notes"] = fin_n
			run_state["pickup_detail"] = fin_det

	return notes


static func _collect_pool_cards(card_db: CardDatabase, allowed_pools: Array[String], rarity_filter: String) -> Array[CardDefinition]:
	var out: Array[CardDefinition] = []
	for c in card_db.get_all_cards(false):
		if c.rarity in ["basic", "status", "curse", "token"] or c.multiplayer_only:
			continue
		if not allowed_pools.is_empty() and not allowed_pools.has(c.get_card_pool()):
			continue
		if rarity_filter != "any" and c.rarity != rarity_filter:
			continue
		out.append(c)
	if out.is_empty() and rarity_filter != "any":
		return _collect_pool_cards(card_db, allowed_pools, "any")
	return out


## ==================== 二、战斗开始钩子 ====================

static func on_combat_start_pre_draw(ctrl: CombatController, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	if p == null:
		return

	# 精英战降敌生命（保存完好的昆虫等）
	if st.encounter_tier == "elite":
		var red_pct: int = clampi(st.get_relic_effect_int("elite_enemy_hp_reduce_pct"), 0, 50)
		if red_pct > 0:
			for e in st.enemies:
				var new_hp: int = maxi(1, int(floor(float(e.hp) * (1.0 - float(red_pct) / 100.0))))
				e.hp = new_hp
			for r in st.active_relics:
				var ef: Dictionary = r.get("effects", {})
				if int(ef.get("elite_enemy_hp_reduce_pct", 0)) > 0:
					_emit_relic(r, "精英敌人生命 -%d%%" % red_pct, events)

	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var tags: Array[String] = []

		# 充能球槽位
		var min_slots: int = int(effs.get("orb_slots_min", 0))
		if min_slots > 0:
			st.orb_ui_unlocked = true
			st.orb_slots = maxi(st.orb_slots, min_slots)
			events.append({"type": "orbs_changed", "orb_slots": st.orb_slots, "orbs": st.orbs.duplicate(true)})
			tags.append("%d 球槽" % st.orb_slots)
		var bonus_slots: int = int(effs.get("orb_slots_bonus", 0))
		if bonus_slots > 0:
			st.orb_ui_unlocked = true
			st.orb_slots = mini(CombatState.MAX_ORB_SLOTS, maxi(1, st.orb_slots) + bonus_slots)
			events.append({"type": "orbs_changed", "orb_slots": st.orb_slots, "orbs": st.orbs.duplicate(true)})
			tags.append("+%d 球槽" % bonus_slots)

		# 开局充能球
		var start_orb: String = str(effs.get("start_orb", ""))
		if not start_orb.is_empty():
			var orb_cnt: int = maxi(1, int(effs.get("start_orb_count", 1)))
			st.orb_ui_unlocked = true
			if st.orb_slots < orb_cnt:
				st.orb_slots = maxi(3, orb_cnt)
			for _oi in range(orb_cnt):
				ctrl.channel_orb(start_orb, events)
			tags.append("生成%d充能球" % orb_cnt)

		# 开局星星 / 铸造 / 召唤奥斯提
		var s_stars: int = int(effs.get("start_stars", 0))
		if s_stars > 0:
			ctrl.gain_stars(s_stars, events)
			tags.append("+%d 星星" % s_stars)
		var s_forge: int = int(effs.get("start_forge", 0))
		if s_forge > 0:
			ctrl.forge_sovereign_blade(s_forge, events)
			tags.append("铸造 %d" % s_forge)
		var s_osty: int = int(effs.get("start_summon_osty", 0))
		if s_osty > 0:
			ctrl.summon_osty(s_osty, events)
			tags.append("召唤 %d" % s_osty)

		# 开局格挡 / 回血 / 失血 / Boss战回血 / 精英开局力量
		var s_blk: int = int(effs.get("start_block", 0))
		if s_blk > 0:
			p.block += s_blk
			events.append({"type": "block_gained", "unit_id": p.id, "amount": s_blk, "total_block": p.block, "block": p.block})
			tags.append("+%d 格挡" % s_blk)
		var s_heal: int = int(effs.get("start_heal", 0))
		if s_heal > 0:
			var prev: int = p.hp
			p.hp = mini(p.max_hp, p.hp + s_heal)
			if p.hp > prev:
				events.append({"type": "hp_healed", "unit_id": p.id, "amount": p.hp - prev, "unit_hp": p.hp})
			tags.append("+%d 生命" % s_heal)
		var s_loss: int = int(effs.get("start_hp_loss", 0))
		if s_loss > 0:
			p.hp = maxi(1, p.hp - s_loss)
			events.append({"type": "hp_lost", "unit_id": p.id, "amount": s_loss, "unit_hp": p.hp, "hp": p.hp})
			tags.append("-%d 生命" % s_loss)
		if st.encounter_tier == "boss":
			var b_heal: int = int(effs.get("boss_start_heal", 0))
			if b_heal > 0:
				var prev_b: int = p.hp
				p.hp = mini(p.max_hp, p.hp + b_heal)
				if p.hp > prev_b:
					events.append({"type": "hp_healed", "unit_id": p.id, "amount": p.hp - prev_b, "unit_hp": p.hp})
				tags.append("首领战 +%d 生命" % b_heal)
		if st.encounter_tier == "elite":
			var e_str: int = int(effs.get("elite_start_strength", 0))
			if e_str > 0:
				ctrl.apply_status_to_unit(p, "strength", e_str, "relic", events)
				tags.append("精英战 +%d 力量" % e_str)

		# 无药水敏捷（腰带扣：在本游戏常驻激活）
		var no_pot_dex: int = int(effs.get("no_potion_dexterity", 0))
		if no_pot_dex > 0:
			ctrl.apply_status_to_unit(p, "dexterity", no_pot_dex, "relic", events)
			tags.append("+%d 敏捷" % no_pot_dex)

		# 开局玩家状态
		var sp_status: Variant = effs.get("start_player_status", {})
		if sp_status is Dictionary and not (sp_status as Dictionary).is_empty():
			for sk in (sp_status as Dictionary).keys():
				var sv: int = int((sp_status as Dictionary)[sk])
				if sv != 0:
					var norm_sk: String = "plating" if str(sk) == "plated_armor" else str(sk)
					ctrl.apply_status_to_unit(p, norm_sk, sv, "relic", events)
			tags.append("开局增益")

		# 开局全敌状态
		var ae_status: Variant = effs.get("start_all_enemies_status", {})
		if ae_status is Dictionary and not (ae_status as Dictionary).is_empty():
			for sk in (ae_status as Dictionary).keys():
				var sv: int = int((ae_status as Dictionary)[sk])
				if sv != 0:
					var norm_esk: String = "plating" if str(sk) == "plated_armor" else str(sk)
					for enemy in st.enemies:
						if enemy.is_alive():
							ctrl.apply_status_to_unit(enemy, norm_esk, sv, "relic", events)
			tags.append("全敌施压")

		# 开局全敌直伤（节日拉炮）
		var ae_dmg: int = int(effs.get("start_all_enemies_damage", 0))
		if ae_dmg > 0:
			for enemy in st.enemies:
				if enemy.is_alive():
					ctrl.deal_direct_damage(enemy, ae_dmg, events, "relic")
			tags.append("全敌 %d 伤" % ae_dmg)

		# 开局随机升级抽牌堆 N 张牌（碎石钻）
		var upg_dp: int = int(effs.get("start_upgrade_draw_pile", 0))
		if upg_dp > 0 and not st.draw_pile.is_empty():
			var cands: Array[CardInstance] = []
			for c in st.draw_pile:
				if not c.upgraded and c.definition.has_upgrade():
					cands.append(c)
			var cnt: int = 0
			while cnt < upg_dp and not cands.is_empty():
				var idx: int = ctrl.rng.randi_range(0, cands.size() - 1)
				cands[idx].upgraded = true
				cands.remove_at(idx)
				cnt += 1
			if cnt > 0:
				tags.append("升级%d张牌" % cnt)

		# 开局塞晕眩进抽牌堆（无礼之茶）
		var dazed_n: int = int(effs.get("start_dazed_in_draw", 0))
		if dazed_n > 0:
			var d_def: CardDefinition = ctrl.card_db.get_card("dazed")
			if d_def != null:
				for _di in range(dazed_n):
					ctrl.create_card_into_pile(d_def, "draw", false, events)
				tags.append("塞入%d晕眩" % dazed_n)

		if not tags.is_empty():
			_emit_relic(relic, " · ".join(tags), events)

	# 红头骨低血力量检查
	check_low_hp_relics(ctrl, events)


static func on_combat_start_post_draw(ctrl: CombatController, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var tags: Array[String] = []

		# 首手全部升级（风箱/骨茶）
		if bool(effs.get("start_upgrade_first_hand", false)):
			var u_cnt: int = 0
			for hc in st.hand:
				if not hc.upgraded and hc.definition.has_upgrade():
					hc.upgraded = true
					u_cnt += 1
			if u_cnt > 0:
				tags.append("首手升级%d张" % u_cnt)

		# 从抽牌堆抽出 N 张 0 费牌（能量电池）
		var draw_zero: int = int(effs.get("start_draw_zero_cost_cards", 0))
		if draw_zero > 0:
			var pulled: int = 0
			for i in range(st.draw_pile.size() - 1, -1, -1):
				if pulled >= draw_zero or st.hand.size() >= CombatState.MAX_HAND_SIZE:
					break
				var ci: CardInstance = st.draw_pile[i]
				if ci.get_effective_cost(st) == 0 and not ci.definition.is_x_cost:
					st.draw_pile.remove_at(i)
					st.hand.append(ci)
					pulled += 1
			if pulled > 0:
				tags.append("检索%d张0费牌" % pulled)

		# 开局塞指定手牌（忍术卷轴 / 隐刃袖囊等）
		var sh_cards: Variant = effs.get("start_hand_cards", [])
		if sh_cards is Array and not (sh_cards as Array).is_empty():
			var added: int = 0
			for cid in (sh_cards as Array):
				var cdef: CardDefinition = ctrl.card_db.get_card(str(cid))
				if cdef != null and st.hand.size() < CombatState.MAX_HAND_SIZE:
					ctrl.create_card_into_pile(cdef, "hand", false, events)
					added += 1
			if added > 0:
				tags.append("+%d张手牌" % added)

		# 开局随机 0 费手牌（万花星镜 / 工具箱 / 橙色团块）
		var rand_free: int = int(effs.get("start_hand_random_free", 0))
		if rand_free > 0:
			var added_f: int = 0
			for _fi in range(rand_free):
				if st.hand.size() >= CombatState.MAX_HAND_SIZE:
					break
				var rdef: CardDefinition = ctrl.pick_random_card_def("any")
				if rdef != null:
					var ci: CardInstance = ctrl.create_card_into_pile(rdef, "hand", false, events)
					if ci != null:
						ci.free_this_turn = true
						added_f += 1
			if added_f > 0:
				tags.append("+%d张0费随机牌" % added_f)

		# 开局随机虚无牌（大帽子）
		var rand_eth: int = int(effs.get("start_hand_random_ethereal", 0))
		if rand_eth > 0:
			var added_e: int = 0
			for _ei in range(rand_eth):
				if st.hand.size() >= CombatState.MAX_HAND_SIZE:
					break
				var edef: CardDefinition = ctrl.pick_random_card_def("any")
				if edef != null:
					ctrl.create_card_into_pile(edef, "hand", false, events, false, true)
					added_e += 1
			if added_e > 0:
				tags.append("+%d张虚无牌" % added_e)

		if not tags.is_empty():
			_emit_relic(relic, " · ".join(tags), events)


## ==================== 三、回合开始 / 回合结束钩子 ====================

static func on_turn_start_energy_and_draw_bonus(ctrl: CombatController, events: Array[Dictionary]) -> Dictionary:
	## 返回 {"energy": int, "draw": int}，并在回合初触发能量/格挡/伤害/召唤/情感芯片等宝物效果
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	var extra_energy: int = st.next_turn_relic_energy
	var extra_draw: int = st.next_turn_relic_draw
	st.next_turn_relic_energy = 0
	st.next_turn_relic_draw = 0
	var tn: int = st.turn_number

	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var tags: Array[String] = []

		# 每回合固定能量/抽牌
		var ts_e: int = int(effs.get("turn_start_energy", 0))
		if ts_e != 0:
			extra_energy += ts_e
			tags.append("%+d能量" % ts_e)
		var ts_d: int = int(effs.get("turn_start_draw", 0))
		if ts_d != 0:
			extra_draw += ts_d
			tags.append("%+d抽牌" % ts_d)

		# 第 1 回合能量 / 抽牌
		if tn == 1:
			var ft_e: int = int(effs.get("first_turn_energy", 0))
			if ft_e != 0:
				extra_energy += ft_e
				tags.append("首回%+d能量" % ft_e)
			var ft_d: int = int(effs.get("first_turn_extra_draw", 0))
			if ft_d != 0:
				extra_draw += ft_d
				tags.append("首回%+d抽" % ft_d)

		# 前 N 回合额外抽牌（长蛇戒指）
		var fn_d: Variant = effs.get("first_n_turns_extra_draw", null)
		if fn_d is Dictionary and tn <= int((fn_d as Dictionary).get("turns", 0)):
			var dd: int = int((fn_d as Dictionary).get("draw", 0))
			if dd != 0:
				extra_draw += dd
				tags.append("+%d抽" % dd)

		# 从第 N 回合起每回合+能量（面包 / 佩尔之肉）
		var from_e: Variant = effs.get("turn_start_energy_from_turn", null)
		if from_e is Dictionary and tn >= int((from_e as Dictionary).get("from_turn", 99)):
			var fe: int = int((from_e as Dictionary).get("energy", 0))
			if fe != 0:
				extra_energy += fe
				tags.append("+%d能量" % fe)

		# 第 N 回合获得能量（烛台 / 吊灯）
		var on_e: Variant = effs.get("turn_start_energy_on_turn", null)
		if on_e is Dictionary and tn == int((on_e as Dictionary).get("turn", -1)):
			var oe: int = int((on_e as Dictionary).get("energy", 0))
			if oe != 0:
				extra_energy += oe
				tags.append("第%d回+%d能量" % [tn, oe])

		# 每 N 回合获得能量（开心小花）
		var ev_e: Variant = effs.get("turn_start_energy_every_n", null)
		if ev_e is Dictionary:
			var n_e: int = maxi(1, int((ev_e as Dictionary).get("n", 3)))
			if tn % n_e == 0:
				var ee: int = int((ev_e as Dictionary).get("energy", 1))
				extra_energy += ee
				tags.append("+%d能量" % ee)

		# 每 N 回合抽牌（摆动球 / 花粉核心）
		var ev_d: Variant = effs.get("turn_start_draw_every_n", null)
		if ev_d is Dictionary:
			var n_d: int = maxi(1, int((ev_d as Dictionary).get("n", 3)))
			if tn % n_d == 0:
				var ed: int = int((ev_d as Dictionary).get("draw", 1))
				extra_draw += ed
				tags.append("+%d抽牌" % ed)

		# 第 N 回合获得格挡（船夹板 / 船长舵轮）
		var on_blk: Variant = effs.get("turn_start_block_on_turn", null)
		if on_blk is Dictionary and tn == int((on_blk as Dictionary).get("turn", -1)) and p != null:
			var ob: int = int((on_blk as Dictionary).get("block", 0))
			if ob > 0:
				p.block += ob
				events.append({"type": "block_gained", "unit_id": p.id, "amount": ob, "total_block": p.block, "block": p.block})
				tags.append("+%d格挡" % ob)

		# 第 N 回合获得状态（闪亮口红）
		var on_st: Variant = effs.get("turn_start_status_on_turn", null)
		if on_st is Dictionary and tn == int((on_st as Dictionary).get("turn", -1)) and p != null:
			var smap: Variant = (on_st as Dictionary).get("status", {})
			if smap is Dictionary:
				for sk in (smap as Dictionary).keys():
					var sv: int = int((smap as Dictionary)[sk])
					if sv != 0:
						ctrl.apply_status_to_unit(p, str(sk), sv, "relic", events)
				tags.append("第%d回增益" % tn)

		# 每回合初全敌固定/回合递增伤害（水银沙漏 / 抱抱先生）
		var aoe_d: int = int(effs.get("turn_start_aoe_damage", 0))
		var aoe_sc: int = int(effs.get("turn_start_aoe_damage_turn_scaled", 0))
		var total_aoe: int = aoe_d + aoe_sc * tn
		if total_aoe > 0:
			for enemy in st.enemies:
				if enemy.is_alive():
					ctrl.deal_direct_damage(enemy, total_aoe, events, "relic")
			tags.append("全敌%d伤" % total_aoe)

		# 每回合加 0 费随机攻击牌（十字弓）
		var free_atk: int = int(effs.get("turn_start_add_free_attack", 0))
		if free_atk > 0:
			for _ai in range(free_atk):
				if st.hand.size() < CombatState.MAX_HAND_SIZE:
					var adef: CardDefinition = ctrl.pick_random_card_def("attack")
					if adef != null:
						var ci: CardInstance = ctrl.create_card_into_pile(adef, "hand", false, events)
						if ci != null:
							ci.free_this_turn = true
			tags.append("+%d张0费攻击" % free_atk)

		# 情感芯片：上回合受过伤则触发所有充能球被动
		if bool(effs.get("turn_start_evoke_if_damaged_last_turn", false)) and st.took_damage_last_turn and not st.orbs.is_empty():
			ctrl.trigger_orb_passives("all", null, events)
			tags.append("触发全充能球")

		# 佩尔的士兵：冷却倒计时
		var blk_cd: int = int(effs.get("periodic_block_double_cd", 0))
		if blk_cd > 0:
			var ck: String = "blk_dbl_cd_" + str(relic.get("id", ""))
			var cur_cd: int = int(st.relic_counters.get(ck, 0))
			if cur_cd > 0:
				st.relic_counters[ck] = cur_cd - 1

		if not tags.is_empty():
			_emit_relic(relic, " · ".join(tags), events)

	return {"energy": extra_energy, "draw": extra_draw}


static func on_turn_end(ctrl: CombatController, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	if p == null:
		return

	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var tags: Array[String] = []

		# 奥利哈钢：0 格挡得甲
		var zero_blk: int = int(effs.get("turn_end_block_if_zero", 0))
		if zero_blk > 0 and p.block == 0:
			p.block += zero_blk
			events.append({"type": "block_gained", "unit_id": p.id, "amount": zero_blk, "total_block": p.block, "block": p.block})
			tags.append("+%d格挡" % zero_blk)

		# 招架盾：格挡≥X对随机敌造成伤害
		var parry: Variant = effs.get("turn_end_random_dmg_if_block_gte", null)
		if parry is Dictionary and p.block >= int((parry as Dictionary).get("min_block", 10)):
			var pdmg: int = int((parry as Dictionary).get("damage", 6))
			var tgt: UnitState = ctrl.pick_random_alive_enemy_public()
			if tgt != null and pdmg > 0:
				ctrl.deal_direct_damage(tgt, pdmg, events, "relic")
				tags.append("招架反击%d" % pdmg)

		# 波纹水盆 / 孙子兵法：本回合未打攻击牌
		if st.attacks_played_this_turn == 0:
			var na_blk: int = int(effs.get("turn_end_block_if_no_attack", 0))
			if na_blk > 0:
				p.block += na_blk
				events.append({"type": "block_gained", "unit_id": p.id, "amount": na_blk, "total_block": p.block, "block": p.block})
				tags.append("+%d格挡" % na_blk)
			var na_eng: int = int(effs.get("turn_end_next_energy_if_no_attack", 0))
			if na_eng > 0:
				st.next_turn_relic_energy += na_eng
				tags.append("下回+%d能量" % na_eng)

		# 怀表：出牌≤X下回多抽
		var pw: Variant = effs.get("turn_end_next_draw_if_cards_lte", null)
		if pw is Dictionary and st.cards_played_this_turn <= int((pw as Dictionary).get("max_cards", 3)):
			var pw_d: int = int((pw as Dictionary).get("draw", 3))
			if pw_d > 0:
				st.next_turn_relic_draw += pw_d
				tags.append("下回+%d抽" % pw_d)

		# 历石：第 N 回合末全敌大伤
		var sc_cfg: Variant = effs.get("turn_end_aoe_damage_on_turn", null)
		if sc_cfg is Dictionary and st.turn_number == int((sc_cfg as Dictionary).get("turn", 7)):
			var sdmg: int = int((sc_cfg as Dictionary).get("damage", 52))
			for enemy in st.enemies:
				if enemy.is_alive():
					ctrl.deal_direct_damage(enemy, sdmg, events, "relic")
			tags.append("历石天降%d伤" % sdmg)

		# 月亮糕点：回合末获得星星
		var te_stars: int = int(effs.get("turn_end_gain_stars", 0))
		if te_stars > 0:
			ctrl.gain_stars(te_stars, events)
			tags.append("+%d星星" % te_stars)

		# 佩尔之泪：剩余未花费能量则下回合+2能
		var unspent_e: int = int(effs.get("turn_end_next_energy_if_unspent", 0))
		if unspent_e > 0 and st.energy > 0:
			st.next_turn_relic_energy += unspent_e
			tags.append("下回+%d能量" % unspent_e)

		# 书签：随机令 1 张保留牌减费
		var disc_ret: int = int(effs.get("turn_end_discount_retained", 0))
		if disc_ret > 0:
			var ret_cands: Array[CardInstance] = []
			for hc in st.hand:
				if hc.is_retain(st) and hc.get_effective_cost(st) > 0:
					ret_cands.append(hc)
			if not ret_cands.is_empty():
				var picked_r: CardInstance = ret_cands[ctrl.rng.randi_range(0, ret_cands.size() - 1)]
				picked_r.combat_cost_modifier -= disc_ret
				tags.append("%s-%d费" % [picked_r.definition.name, disc_ret])

		# 佩尔之眼：每场首次 0 出牌结束回合则消耗手牌并获得额外回合
		if bool(effs.get("extra_turn_if_zero_cards_once", false)) and st.cards_played_this_turn == 0:
			var ek: String = "extra_turn_used_" + str(relic.get("id", ""))
			if not bool(st.relic_counters.get(ek, false)):
				st.relic_counters[ek] = true
				st.extra_turn_queued = true
				tags.append("获得额外回合！")

		if not tags.is_empty():
			_emit_relic(relic, " · ".join(tags), events)


## ==================== 四、出牌 / 消耗 / 弃牌 / 洗牌 / 击杀 / 受伤钩子 ====================

static func on_card_played(ctrl: CombatController, card: CardInstance, paid_cost: int, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	if p == null or card == null:
		return
	var ctype: String = card.definition.type
	if ctype == "attack":
		st.attacks_played_combat += 1
	elif ctype == "skill":
		st.skills_played_combat += 1

	# 刷新钢笔尖状态（如果本张刚用掉双倍，则重置；若下一张是第 10 张则预备）
	st.pen_nib_double_ready = false
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var tags: Array[String] = []

		# 同回合每 N 张攻击牌（手里剑 / 苦无 / 精致折扇 / 锁镰）
		var na_cfg: Variant = effs.get("every_n_attacks_same_turn", null)
		if ctype == "attack" and na_cfg is Dictionary:
			var n_req: int = maxi(1, int((na_cfg as Dictionary).get("n", 3)))
			if st.attacks_played_this_turn > 0 and st.attacks_played_this_turn % n_req == 0:
				var s_add: int = int((na_cfg as Dictionary).get("strength", 0))
				var d_add: int = int((na_cfg as Dictionary).get("dexterity", 0))
				var b_add: int = int((na_cfg as Dictionary).get("block", 0))
				var rd_add: int = int((na_cfg as Dictionary).get("random_damage", 0))
				if s_add > 0:
					ctrl.apply_status_to_unit(p, "strength", s_add, "relic", events)
					tags.append("+%d力量" % s_add)
				if d_add > 0:
					ctrl.apply_status_to_unit(p, "dexterity", d_add, "relic", events)
					tags.append("+%d敏捷" % d_add)
				if b_add > 0:
					p.block += b_add
					events.append({"type": "block_gained", "unit_id": p.id, "amount": b_add, "total_block": p.block, "block": p.block})
					tags.append("+%d格挡" % b_add)
				if rd_add > 0:
					var tgt_a: UnitState = ctrl.pick_random_alive_enemy_public()
					if tgt_a != null:
						ctrl.deal_direct_damage(tgt_a, rd_add, events, "relic")
						tags.append("随机%d伤" % rd_add)

		# 同回合每 N 张技能牌（开信刀）
		var ns_cfg: Variant = effs.get("every_n_skills_same_turn", null)
		if ctype == "skill" and ns_cfg is Dictionary:
			var n_req_s: int = maxi(1, int((ns_cfg as Dictionary).get("n", 3)))
			if st.skills_played_this_turn > 0 and st.skills_played_this_turn % n_req_s == 0:
				var aoe_s: int = int((ns_cfg as Dictionary).get("aoe_damage", 0))
				var blk_s: int = int((ns_cfg as Dictionary).get("block", 0))
				var drw_s: int = int((ns_cfg as Dictionary).get("draw", 0))
				if aoe_s > 0:
					for enemy in st.enemies:
						if enemy.is_alive():
							ctrl.deal_direct_damage(enemy, aoe_s, events, "relic")
					tags.append("全敌%d伤" % aoe_s)
				if blk_s > 0:
					p.block += blk_s
					events.append({"type": "block_gained", "unit_id": p.id, "amount": blk_s, "total_block": p.block, "block": p.block})
					tags.append("+%d格挡" % blk_s)
				if drw_s > 0:
					ctrl.draw_cards(drw_s, events)
					tags.append("+%d抽" % drw_s)

		# 钢笔尖：每第 N 张攻击双倍（当已打出 N-1 张后为下一张激活！）
		var pen_n: int = int(effs.get("every_n_attacks_combat_double", 0))
		if pen_n > 1 and (st.attacks_played_combat % pen_n) == (pen_n - 1):
			st.pen_nib_double_ready = true
			if ctype == "attack":
				tags.append("下张攻击双倍！")

		# 音叉：每第 N 张技能得甲
		var tf_cfg: Variant = effs.get("every_n_skills_combat_block", null)
		if ctype == "skill" and tf_cfg is Dictionary:
			var tf_n: int = maxi(1, int((tf_cfg as Dictionary).get("n", 10)))
			var tf_b: int = int((tf_cfg as Dictionary).get("block", 7))
			if st.skills_played_combat > 0 and st.skills_played_combat % tf_n == 0 and tf_b > 0:
				p.block += tf_b
				events.append({"type": "block_gained", "unit_id": p.id, "amount": tf_b, "total_block": p.block, "block": p.block})
				tags.append("+%d格挡" % tf_b)

		# 风的女儿：每打攻击 +N 格挡
		if ctype == "attack":
			var ab: int = int(effs.get("on_play_attack_block", 0))
			if ab > 0:
				p.block += ab
				events.append({"type": "block_gained", "unit_id": p.id, "amount": ab, "total_block": p.block, "block": p.block})
				tags.append("+%d格挡" % ab)

		# 能力牌触发：永冻冰晶 / 迷失鬼火 / 干瘪之手
		if ctype == "power":
			var fp_b: int = int(effs.get("first_power_block", 0))
			if fp_b > 0 and not bool(st.relic_counters.get("first_power_used_" + str(relic.get("id", "")), false)):
				st.relic_counters["first_power_used_" + str(relic.get("id", ""))] = true
				p.block += fp_b
				events.append({"type": "block_gained", "unit_id": p.id, "amount": fp_b, "total_block": p.block, "block": p.block})
				tags.append("+%d格挡" % fp_b)
			var p_aoe: int = int(effs.get("on_play_power_aoe_damage", 0))
			if p_aoe > 0:
				for enemy in st.enemies:
					if enemy.is_alive():
						ctrl.deal_direct_damage(enemy, p_aoe, events, "relic")
				tags.append("全敌%d伤" % p_aoe)
			if bool(effs.get("on_play_power_random_free", false)):
				var cands_f: Array[CardInstance] = []
				for hc in st.hand:
					if hc != card and hc.get_effective_cost(st) > 0 and not hc.definition.is_x_cost:
						cands_f.append(hc)
				if not cands_f.is_empty():
					var chosen_f: CardInstance = cands_f[ctrl.rng.randi_range(0, cands_f.size() - 1)]
					chosen_f.free_this_turn = true
					tags.append("%s免费" % chosen_f.definition.name)

		# 象牙麻将牌：打出 ≥X 费牌回能量
		var hc_cfg: Variant = effs.get("on_play_high_cost_energy", null)
		if hc_cfg is Dictionary and paid_cost >= int((hc_cfg as Dictionary).get("min_cost", 3)):
			var he: int = int((hc_cfg as Dictionary).get("energy", 1))
			if he > 0:
				st.energy += he
				events.append({"type": "energy_changed", "delta": he, "energy": st.energy})
				tags.append("+%d能量" % he)

		# 剃刀牙：打出攻击/技能牌时本场战斗内将其升级
		if bool(effs.get("on_play_upgrade_card", false)) and (ctype == "attack" or ctype == "skill"):
			if not card.upgraded and card.definition.has_upgrade():
				card.upgraded = true
				tags.append("%s升级+" % card.definition.name)

		# 彩虹戒指：同回合攻+技+能各 ≥1 首次触发 +1力 +1敏
		var rb_v: int = int(effs.get("rainbow_ring_bonus", 0))
		if rb_v > 0 and st.attacks_played_this_turn >= 1 and st.skills_played_this_turn >= 1 and st.powers_played_this_turn >= 1:
			var rbk: String = "rainbow_%d_%s" % [st.turn_number, str(relic.get("id", ""))]
			if not bool(st.relic_counters.get(rbk, false)):
				st.relic_counters[rbk] = true
				ctrl.apply_status_to_unit(p, "strength", rb_v, "relic", events)
				ctrl.apply_status_to_unit(p, "dexterity", rb_v, "relic", events)
				tags.append("+%d力+%d敏" % [rb_v, rb_v])

		if not tags.is_empty():
			_emit_relic(relic, " · ".join(tags), events)

	# 不休陀螺：手牌为空且当前无未完成的批次抽牌/自动出牌队列时抽牌（防死循环上限每回合 10 次）
	if st.hand.is_empty() and not ctrl.has_pending_draws_or_auto_plays() and (not st.draw_pile.is_empty() or not st.discard_pile.is_empty()):
		var top_key: String = "uncesing_top_%d" % st.turn_number
		var top_cnt: int = int(st.relic_counters.get(top_key, 0))
		if top_cnt < 10:
			var top_draw: int = st.get_relic_effect_int("empty_hand_draw")
			if top_draw > 0:
				st.relic_counters[top_key] = top_cnt + 1
				ctrl.draw_cards(top_draw, events)
				for r in st.active_relics:
					if int((r.get("effects", {}) as Dictionary).get("empty_hand_draw", 0)) > 0:
						_emit_relic(r, "空手抽%d" % top_draw, events)
						break


static func on_card_exhausted(ctrl: CombatController, card: CardInstance, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	st.exhaust_count_combat += 1
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var tags: Array[String] = []
		var aoe: int = int(effs.get("on_exhaust_aoe_damage", 0))
		if aoe > 0:
			for enemy in st.enemies:
				if enemy.is_alive():
					ctrl.deal_direct_damage(enemy, aoe, events, "relic")
			tags.append("全敌%d伤" % aoe)
		var rnd: int = int(effs.get("on_exhaust_random_damage", 0))
		if rnd > 0:
			var tgt: UnitState = ctrl.pick_random_alive_enemy_public()
			if tgt != null:
				ctrl.deal_direct_damage(tgt, rnd, events, "relic")
				tags.append("随机%d伤" % rnd)
		var exh_d: Variant = effs.get("every_n_exhaust_draw", null)
		if exh_d is Dictionary:
			var n_ex: int = maxi(1, int((exh_d as Dictionary).get("n", 5)))
			if st.exhaust_count_combat % n_ex == 0:
				var d_ex: int = int((exh_d as Dictionary).get("draw", 1))
				ctrl.draw_cards(d_ex, events)
				tags.append("+%d抽" % d_ex)
		if bool(effs.get("first_exhaust_skill_copy", false)) and card != null and card.definition.type == "skill":
			var fk: String = "first_exh_sk_" + str(relic.get("id", ""))
			if not bool(st.relic_counters.get(fk, false)) and st.hand.size() < CombatState.MAX_HAND_SIZE:
				st.relic_counters[fk] = true
				ctrl.create_card_into_pile(card.definition, "hand", card.upgraded, events)
				tags.append("复制%s" % card.definition.name)
		if not tags.is_empty():
			_emit_relic(relic, " · ".join(tags), events)


static func on_card_discarded(ctrl: CombatController, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var tags: Array[String] = []
		var rd: int = int(effs.get("on_discard_random_damage", 0))
		if rd > 0:
			var tgt: UnitState = ctrl.pick_random_alive_enemy_public()
			if tgt != null:
				ctrl.deal_direct_damage(tgt, rd, events, "relic")
				tags.append("随机%d伤" % rd)
		var blk: int = int(effs.get("on_discard_block", 0))
		if blk > 0 and p != null:
			p.block += blk
			events.append({"type": "block_gained", "unit_id": p.id, "amount": blk, "total_block": p.block, "block": p.block})
			tags.append("+%d格挡" % blk)
		if not tags.is_empty():
			_emit_relic(relic, " · ".join(tags), events)


static func on_deck_shuffled(ctrl: CombatController, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var tags: Array[String] = []
		var sb: int = int(effs.get("on_shuffle_block", 0))
		if sb > 0 and p != null:
			p.block += sb
			events.append({"type": "block_gained", "unit_id": p.id, "amount": sb, "total_block": p.block, "block": p.block})
			tags.append("+%d格挡" % sb)
		var se: Variant = effs.get("every_n_shuffles_energy", null)
		if se is Dictionary:
			var sn: int = maxi(1, int((se as Dictionary).get("n", 3)))
			if st.shuffles_this_combat > 0 and st.shuffles_this_combat % sn == 0:
				var add_e: int = int((se as Dictionary).get("energy", 2))
				st.energy += add_e
				events.append({"type": "energy_changed", "delta": add_e, "energy": st.energy})
				tags.append("+%d能量" % add_e)
		if not tags.is_empty():
			_emit_relic(relic, " · ".join(tags), events)


static func on_enemy_killed(ctrl: CombatController, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var gh: Variant = effs.get("on_enemy_death_energy_draw", null)
		if gh is Dictionary:
			var ge: int = int((gh as Dictionary).get("energy", 0))
			var gd: int = int((gh as Dictionary).get("draw", 0))
			var parts: Array[String] = []
			if ge > 0:
				st.energy += ge
				events.append({"type": "energy_changed", "delta": ge, "energy": st.energy})
				parts.append("+%d能量" % ge)
			if gd > 0:
				ctrl.draw_cards(gd, events)
				parts.append("+%d抽" % gd)
			if not parts.is_empty():
				_emit_relic(relic, " · ".join(parts), events)


static func on_enemy_block_broken(ctrl: CombatController, enemy: UnitState, events: Array[Dictionary]) -> void:
	if enemy == null or not enemy.is_alive():
		return
	var st: CombatState = ctrl.state
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var v: int = int(effs.get("on_break_enemy_block_vulnerable", 0))
		if v > 0:
			ctrl.apply_status_to_unit(enemy, "vulnerable", v, "relic", events)
			_emit_relic(relic, "破甲+%d易伤" % v, events)


static func on_player_hp_lost(ctrl: CombatController, amount: int, events: Array[Dictionary]) -> void:
	if amount <= 0:
		return
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	st.took_damage_this_turn = true
	st.hp_lost_this_turn_amount += amount

	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var tags: Array[String] = []

		# 百年积木：每场战斗首次失血抽 3
		var fh_d: int = int(effs.get("first_hp_loss_draw", 0))
		if fh_d > 0:
			var fk: String = "first_hp_draw_" + str(relic.get("id", ""))
			if not bool(st.relic_counters.get(fk, false)):
				st.relic_counters[fk] = true
				ctrl.draw_cards(fh_d, events)
				tags.append("+%d抽牌" % fh_d)

		# 恶魔之舌：玩家回合内首次失血立即回复等量生命
		if bool(effs.get("first_turn_hp_loss_heal", false)) and st.phase == CombatState.Phase.PLAYER_TURN and p != null and p.is_alive():
			var dtk: String = "demon_tongue_%d_%s" % [st.turn_number, str(relic.get("id", ""))]
			if not bool(st.relic_counters.get(dtk, false)):
				st.relic_counters[dtk] = true
				var prev: int = p.hp
				p.hp = mini(p.max_hp, p.hp + amount)
				if p.hp > prev:
					events.append({"type": "hp_healed", "unit_id": p.id, "amount": p.hp - prev, "unit_hp": p.hp})
					tags.append("回血+%d" % (p.hp - prev))

		if not tags.is_empty():
			_emit_relic(relic, " · ".join(tags), events)

	check_low_hp_relics(ctrl, events)


static func check_low_hp_relics(ctrl: CombatController, events: Array[Dictionary]) -> void:
	## 红头骨等低血常驻力量检查（可自动开关）
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	if p == null or p.max_hp <= 0:
		return
	var hp_pct: float = float(p.hp) * 100.0 / float(p.max_hp)
	var target_str: int = 0
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var cfg: Variant = effs.get("low_hp_strength", null)
		if cfg is Dictionary:
			if hp_pct <= float((cfg as Dictionary).get("pct", 50)):
				target_str += int((cfg as Dictionary).get("strength", 3))
	var delta: int = target_str - st.low_hp_relic_str_applied
	if delta != 0:
		st.low_hp_relic_str_applied = target_str
		p.add_status("strength", delta)
		events.append({"type": "status_changed", "unit_id": p.id, "status": "strength", "delta": delta, "value": p.get_status("strength")})


static func on_orb_channeled(ctrl: CombatController, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var met: Variant = effs.get("every_n_orbs_aoe_damage", null)
		if met is Dictionary:
			var n_req: int = maxi(1, int((met as Dictionary).get("n", 7)))
			var dmg: int = int((met as Dictionary).get("damage", 30))
			if st.channeled_orbs_combat > 0 and (st.channeled_orbs_combat % n_req) == 0:
				for enemy in st.enemies:
					if enemy.is_alive():
						ctrl.deal_direct_damage(enemy, dmg, events, "relic")
				_emit_relic(relic, "节拍爆发%d伤" % dmg, events)


static func on_star_spent(ctrl: CombatController, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	if p == null:
		return
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var s_val: int = int(effs.get("first_spend_star_strength", 0))
		if s_val > 0:
			var sk: String = "star_str_%d_%s" % [st.turn_number, str(relic.get("id", ""))]
			if not bool(st.relic_counters.get(sk, false)):
				st.relic_counters[sk] = true
				ctrl.apply_status_to_unit(p, "strength", s_val, "relic", events)
				_emit_relic(relic, "+%d力量" % s_val, events)


static func on_osty_attack(ctrl: CombatController, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	if p == null:
		return
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var blk: int = int(effs.get("on_osty_attack_block", 0))
		if blk > 0:
			p.block += blk
			events.append({"type": "block_gained", "unit_id": p.id, "amount": blk, "total_block": p.block, "block": p.block})
			_emit_relic(relic, "+%d格挡" % blk, events)


static func on_post_combat_victory(ctrl: CombatController, events: Array[Dictionary]) -> void:
	var st: CombatState = ctrl.state
	var p: UnitState = st.player
	if p == null or not p.is_alive():
		return
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var tags: Array[String] = []
		var ph: int = int(effs.get("post_combat_heal", 0))
		if ph > 0:
			var prev: int = p.hp
			p.hp = mini(p.max_hp, p.hp + ph)
			if p.hp > prev:
				events.append({"type": "hp_healed", "unit_id": p.id, "amount": p.hp - prev, "unit_hp": p.hp})
			tags.append("+%d生命" % ph)
		var lhp: Variant = effs.get("post_combat_low_hp_heal", null)
		if lhp is Dictionary and p.max_hp > 0:
			var pct: float = float(p.hp) * 100.0 / float(p.max_hp)
			if pct <= float((lhp as Dictionary).get("pct", 50)):
				var lh: int = int((lhp as Dictionary).get("heal", 12))
				var prev2: int = p.hp
				p.hp = mini(p.max_hp, p.hp + lh)
				if p.hp > prev2:
					events.append({"type": "hp_healed", "unit_id": p.id, "amount": p.hp - prev2, "unit_hp": p.hp})
				tags.append("低血+%d生命" % lh)
		var pmhp: int = int(effs.get("post_combat_max_hp", 0))
		if pmhp > 0:
			p.max_hp += pmhp
			p.hp = mini(p.max_hp, p.hp + pmhp)
			tags.append("最大生命+%d" % pmhp)
		if not tags.is_empty():
			_emit_relic(relic, " · ".join(tags), events)


## ==================== 五、伤害 / 格挡 / 护盾 / 负面状态实时修正 ====================

static func consume_card_block_double(st: CombatState, events: Array[Dictionary]) -> bool:
	## 臂甲（首张格挡翻倍）与佩尔的士兵（冷却 2 回合翻倍）
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		var rid: String = str(relic.get("id", ""))
		if bool(effs.get("first_block_double", false)):
			var fk: String = "first_blk_dbl_" + rid
			if not bool(st.relic_counters.get(fk, false)):
				st.relic_counters[fk] = true
				_emit_relic(relic, "格挡翻倍！", events)
				return true
		var cd: int = int(effs.get("periodic_block_double_cd", 0))
		if cd > 0:
			var ck: String = "blk_dbl_cd_" + rid
			if int(st.relic_counters.get(ck, 0)) <= 0:
				st.relic_counters[ck] = cd + 1
				_emit_relic(relic, "格挡翻倍！", events)
				return true
	return false


static func consume_first_strength_double(st: CombatState, events: Array[Dictionary]) -> bool:
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		if bool(effs.get("first_strength_double", false)):
			var fk: String = "first_str_dbl_" + str(relic.get("id", ""))
			if not bool(st.relic_counters.get(fk, false)):
				st.relic_counters[fk] = true
				_emit_relic(relic, "首次力量翻倍！", events)
				return true
	return false


static func consume_first_debuff_double(st: CombatState, events: Array[Dictionary]) -> bool:
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Dictionary = relic.get("effects", {})
		if bool(effs.get("first_debuff_card_double", false)):
			var fk: String = "first_deb_dbl_" + str(relic.get("id", ""))
			if not bool(st.relic_counters.get(fk, false)):
				st.relic_counters[fk] = true
				_emit_relic(relic, "首次负面翻倍！", events)
				return true
	return false


static func clamp_player_hp_loss(st: CombatState, raw_loss: int) -> int:
	## 律动残余：单回合最大失血上限（如 20 点）
	if raw_loss <= 0 or st == null:
		return raw_loss
	var cap: int = 0
	for relic in st.active_relics:
		if not (relic is Dictionary):
			continue
		var v: int = int((relic.get("effects", {}) as Dictionary).get("max_hp_loss_per_turn", 0))
		if v > 0:
			cap = v if cap == 0 else mini(cap, v)
	if cap <= 0:
		return raw_loss
	var remain: int = maxi(0, cap - st.hp_lost_this_turn_amount)
	return mini(raw_loss, remain)
