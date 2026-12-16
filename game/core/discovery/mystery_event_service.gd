class_name MysteryEventService
extends RefCounted

## Phase 21.1：《杀戮尖塔 2》原版风格 `? 神秘事件（Event）` 统一服务（纯逻辑，零 UI 依赖，确定性种子可复现）
## - 覆盖 12 个经典尖塔神秘奇遇事件（删基础牌、锻造升级、最大生命与回复、药水补给、遗物祭坛、变化牌、复制核心牌等）；
## - 与 RunMapService 15层分支地图无缝整合，使每幕真实战斗密度回归原版平均水平（每幕 4~5 小怪 + 1~2 精英 + 3~4 事件 + 3~4 营火 + 1~2 商店 + 1 宝箱 + 1 Boss）；
## - 每个事件选项均由 AI 实时评估推荐优先级（★ AI强推 / ◆ AI推荐），玩家与 AI 托管共享同一套透明规则。


static func roll_event(act_num: int, rng: SeededRNG, hp: int, max_hp: int, gold: int, deck_ids: Array) -> Dictionary:
	var pool: Array[String] = [
		"purifier_shrine",
		"ancient_anvil",
		"living_fountain",
		"mist_alchemist",
		"golden_altar",
		"relic_cache",
		"transmogrifier",
		"duplicator_shrine",
		"astral_library",
		"caravan_supply",
		"spire_prayer"
	]
	if act_num >= 2:
		pool.append("blood_altar")
		pool.append("relic_cache")
		pool.append("duplicator_shrine")

	var idx: int = rng.randi_range(0, pool.size() - 1) if rng != null else 0
	var eid: String = pool[idx]
	return build_event_by_id(eid, act_num, hp, max_hp, gold, deck_ids)


static func build_event_by_id(eid: String, act_num: int, hp: int, max_hp: int, gold: int, deck_ids: Array) -> Dictionary:
	var heal_30: int = maxi(8, int(round(float(maxi(1, max_hp)) * 0.30)))
	var heal_25: int = maxi(6, int(round(float(maxi(1, max_hp)) * 0.25)))
	var cost_hp_small: int = mini(maxi(1, hp - 5), 6)
	var cost_hp_med: int = mini(maxi(1, hp - 5), 10)
	var has_basic: bool = _find_basic_card_index(deck_ids) >= 0

	match eid:
		"purifier_shrine":
			return {
				"id": eid,
				"title": "净化圣坛",
				"subtitle": "幽蓝圣火在残破的石钵中无声摇曳，仿佛能焚尽牌组中的冗杂执念。",
				"color": "#38bdf8",
				"options": [
					{
						"id": "remove_basic",
						"title": "净化仪式",
						"desc": "免费从牌组中选择移除 1 张牌（显著提纯抽牌质量）。" if deck_ids.size() > 5 else "免费从牌组中选择升级 1 张牌。",
						"color": "#38bdf8",
						"action": "remove_basic_or_upgrade"
					},
					{
						"id": "take_gold",
						"title": "取走祭金",
						"desc": "带走圣坛前的 45 枚金币，稳健扩充商店预算。",
						"color": "#f59e0b",
						"action": "gain_gold",
						"amount": 45
					}
				]
			}
		"ancient_anvil":
			return {
				"id": eid,
				"title": "远古铁砧",
				"subtitle": "一座余温犹存的先古锻炉矗立在苔藓石室中央，锤印仍泛着金辉。",
				"color": "#f59e0b",
				"options": [
					{
						"id": "forge_best",
						"title": "精工锻造",
						"desc": "免费从牌组中选择升级 1 张未升级的牌。",
						"color": "#f59e0b",
						"action": "upgrade_best",
						"count": 1
					},
					{
						"id": "warm_rest",
						"title": "炉边小憩",
						"desc": "借余温恢复 %d 点生命（25%% 最大生命）。" % heal_25,
						"color": "#22c55e",
						"action": "heal",
						"amount": heal_25
					}
				]
			}
		"living_fountain":
			return {
				"id": eid,
				"title": "生命古泉",
				"subtitle": "清澈微光的泉水从藤蔓缠绕的雕像掌心倾泻而出，令人精神一振。",
				"color": "#22c55e",
				"options": [
					{
						"id": "drink_vigor",
						"title": "畅饮灵泉",
						"desc": "永久最大生命 +8，并立即回复 8 点生命。",
						"color": "#22c55e",
						"action": "gain_max_hp",
						"amount": 8
					},
					{
						"id": "bathe_heal",
						"title": "沐浴疗伤",
						"desc": "回复 %d 点生命（30%% 最大生命），快速稳住爬塔血线。" % heal_30,
						"color": "#34d399",
						"action": "heal",
						"amount": heal_30
					}
				]
			}
		"mist_alchemist":
			return {
				"id": eid,
				"title": "迷雾药剂师",
				"subtitle": "披着玻璃瓶披风的旅人掀开斗篷：「来一瓶保命的奇效药水吗？」",
				"color": "#a855f7",
				"options": [
					{
						"id": "free_potion",
						"title": "接受赠药",
						"desc": "免费获得 1 瓶随机职业/通用药水（若药水槽已满则折算 +45 金币）。",
						"color": "#a855f7",
						"action": "gain_potion",
						"count": 1
					},
					{
						"id": "buy_bundle",
						"title": "买下双瓶行囊",
						"desc": "花费 45 金币，立即获得 2 瓶随机药水（金币不足则免费拿 30 金币）。" if gold >= 45 else "兜里拮据，旅人顺手赠你 30 金币。",
						"color": "#38bdf8",
						"action": "buy_two_potions" if gold >= 45 else "gain_gold",
						"amount": 30
					}
				]
			}
		"golden_altar":
			return {
				"id": eid,
				"title": "黄金神像祭坛",
				"subtitle": "浮雕机关守卫着一尊熠熠生辉的金像，强取豪夺难免被机关擦伤。",
				"color": "#eab308",
				"options": [
					{
						"id": "seize_gold",
						"title": "强取重金",
						"desc": "失去 %d 点生命，直接夺走 95 枚金币！" % cost_hp_small,
						"color": "#f59e0b",
						"action": "hp_for_gold",
						"hp_cost": cost_hp_small,
						"gold_gain": 95
					},
					{
						"id": "safe_coins",
						"title": "谨慎拾荒",
						"desc": "无伤拾取散落在台阶上的 45 枚金币。",
						"color": "#94a3b8",
						"action": "gain_gold",
						"amount": 45
					}
				]
			}
		"relic_cache":
			return {
				"id": eid,
				"title": "秘宝遗龛",
				"subtitle": "荆棘封锁的石龛里散发着古老宝物的微光，强行伸手会被倒刺割伤。",
				"color": "#e879f9",
				"options": [
					{
						"id": "grab_relic",
						"title": "破棘取宝",
						"desc": "失去 %d 点生命，立即获得 1 件随机强力宝物！" % cost_hp_med,
						"color": "#e879f9",
						"action": "hp_for_relic",
						"hp_cost": cost_hp_med
					},
					{
						"id": "rest_outside",
						"title": "绕道休整",
						"desc": "避开荆棘，安全回复 12 点生命。",
						"color": "#22c55e",
						"action": "heal",
						"amount": 12
					}
				]
			}
		"transmogrifier":
			return {
				"id": eid,
				"title": "嬗变之镜",
				"subtitle": "镜面如水银般流动，能将平庸的初始牌重塑为全新形态。",
				"color": "#06b6d4",
				"options": [
					{
						"id": "transform_basic",
						"title": "重塑卡牌",
						"desc": "从牌组中选择 1 张牌，变化为随机已升级(+)职业牌！",
						"color": "#06b6d4",
						"action": "transform_basic_upgraded"
					},
					{
						"id": "upgrade_one",
						"title": "映照淬炼",
						"desc": "免费从牌组中选择升级 1 张未升级牌。",
						"color": "#f59e0b",
						"action": "upgrade_best",
						"count": 1
					}
				]
			}
		"duplicator_shrine":
			return {
				"id": eid,
				"title": "双生神像",
				"subtitle": "两尊一模一样的白玉雕像相对而立，令你的王牌产生镜像共鸣。",
				"color": "#818cf8",
				"options": [
					{
						"id": "dup_best",
						"title": "镜像复制卡牌",
						"desc": "从牌组中选择复制 1 张卡牌加入你的牌组。",
						"color": "#818cf8",
						"action": "duplicate_best_card"
					},
					{
						"id": "take_coins",
						"title": "折现祈福",
						"desc": "保持卡组精简，直接获得 55 枚金币。",
						"color": "#f59e0b",
						"action": "gain_gold",
						"amount": 55
					}
				]
			}
		"astral_library":
			return {
				"id": eid,
				"title": "星界典藏室",
				"subtitle": "悬浮在半空的羊皮卷轴记载着高阶战技，翻阅它们需要耗费少许精力。",
				"color": "#c084fc",
				"options": [
					{
						"id": "study_two",
						"title": "潜心研读",
						"desc": "失去 %d 点生命，免费升级牌组中 2 张核心牌！" % cost_hp_small,
						"color": "#c084fc",
						"action": "hp_for_upgrade_two",
						"hp_cost": cost_hp_small
					},
					{
						"id": "sleep_library",
						"title": "静心冥想",
						"desc": "安稳回复 %d 点生命（30%% 最大生命）。" % heal_30,
						"color": "#22c55e",
						"action": "heal",
						"amount": heal_30
					}
				]
			}
		"caravan_supply":
			return {
				"id": eid,
				"title": "商队遗落补给车",
				"subtitle": "一辆半掩在碎石后的行商马车里仍留着完好的药瓶与工具。",
				"color": "#fb923c",
				"options": [
					{
						"id": "loot_supply",
						"title": "打包补给",
						"desc": "免费获得 1 瓶随机药水 + 35 枚金币。",
						"color": "#fb923c",
						"action": "potion_and_gold",
						"gold_gain": 35
					},
					{
						"id": "trim_deck",
						"title": "轻装简行",
						"desc": "利用商队工具免费从牌组中选择移除 1 张牌。",
						"color": "#38bdf8",
						"action": "remove_basic_or_upgrade"
					}
				]
			}
		"blood_altar":
			return {
				"id": eid,
				"title": "血誓战坛",
				"subtitle": "猩红符文镌刻在黑曜石台上，献祭微末精血可换取永恒战力。",
				"color": "#ef4444",
				"options": [
					{
						"id": "blood_oath",
						"title": "立下血誓",
						"desc": "失去 6 点最大生命，永久获得每战开局 +1 力量与 +1 敏捷！",
						"color": "#ef4444",
						"action": "max_hp_for_str_dex",
						"max_hp_cost": 6
					},
					{
						"id": "refuse_heal",
						"title": "拒绝献祭",
						"desc": "拂袖而去，回复 %d 点生命。" % heal_25,
						"color": "#22c55e",
						"action": "heal",
						"amount": heal_25
					}
				]
			}
		_:
			return {
				"id": "spire_prayer",
				"title": "尖塔祈祷台",
				"subtitle": "一束穿透云层的阳光照亮了古老祭台，令手中兵器熠熠生辉。",
				"color": "#facc15",
				"options": [
					{
						"id": "bless_two",
						"title": "双刃祈福",
						"desc": "免费随机升级牌组中 1 张攻击牌与 1 张技能牌。",
						"color": "#facc15",
						"action": "upgrade_atk_and_skill"
					},
					{
						"id": "gold_offering",
						"title": "收下贡金",
						"desc": "直接获得 65 枚金币。",
						"color": "#f59e0b",
						"action": "gain_gold",
						"amount": 65
					}
				]
			}


static func evaluate_event_options(event_data: Dictionary, run_state: Dictionary, card_db: CardDatabase) -> Array[Dictionary]:
	## AI 评估神秘事件各选项价值，返回与 options 等长的 [{"tier": 0|1|2, "score": float}]
	var opts: Array = event_data.get("options", [])
	var out: Array[Dictionary] = []
	if opts.is_empty():
		return out
	var hp: int = int(run_state.get("hp", 80))
	var max_hp: int = maxi(1, int(run_state.get("max_hp", 80)))
	var hp_ratio: float = float(hp) / float(max_hp)
	var deck_ids: Array = run_state.get("deck_ids", [])
	var potions: Array = run_state.get("potions", [])
	var bonuses: Dictionary = run_state.get("bonuses", {})
	var owned_relics: Array = bonuses.get("relics", []) if (bonuses.get("relics", []) is Array) else []
	var max_pots: int = PotionDatabase.calc_max_potion_slots(owned_relics)
	var has_basic: bool = _find_basic_card_index(deck_ids) >= 0

	var scores: Array[float] = []
	for opt_v in opts:
		var opt: Dictionary = opt_v as Dictionary
		var act: String = str(opt.get("action", ""))
		var sc: float = 15.0
		match act:
			"remove_basic_or_upgrade":
				sc = 34.0 if has_basic else 26.0
			"upgrade_best":
				sc = 29.0 if hp_ratio >= 0.55 else 20.0
			"upgrade_atk_and_skill":
				sc = 36.0
			"heal":
				var amt: int = int(opt.get("amount", 15))
				var miss: int = maxi(0, max_hp - hp)
				var eff_h: int = mini(amt, miss)
				sc = float(eff_h) * (2.9 if hp_ratio < 0.62 else (1.55 if hp_ratio < 0.80 else 0.4))
			"gain_max_hp":
				sc = 27.0 if hp_ratio >= 0.65 else 18.0
			"gain_potion":
				sc = 28.0 if potions.size() < max_pots else 17.0
			"buy_two_potions":
				sc = 31.0 if potions.size() <= max_pots - 2 else 18.0
			"potion_and_gold":
				sc = 32.0 if potions.size() < max_pots else 22.0
			"hp_for_gold":
				sc = 29.0 if hp_ratio >= 0.70 else 10.0
			"hp_for_relic":
				sc = 38.0 if hp_ratio >= 0.52 else 12.0
			"hp_for_upgrade_two":
				sc = 35.0 if hp_ratio >= 0.60 else 12.0
			"transform_basic_upgraded":
				sc = 31.0 if has_basic else 18.0
			"duplicate_best_card":
				sc = 28.0 if deck_ids.size() <= 21 else 16.0
			"max_hp_for_str_dex":
				sc = 42.0 if max_hp >= 62 else 16.0
			"gain_gold":
				sc = float(int(opt.get("amount", 45))) * 0.42
		scores.append(sc)

	var best_i: int = 0
	for i in range(1, scores.size()):
		if scores[i] > scores[best_i]:
			best_i = i
	# 严格“AI 真正会选的那唯一 1 项才打标”，其余全部零标记！
	for i in range(scores.size()):
		var t_lvl: int = DeckDraftAdvisor.TIER_STRONG if i == best_i else DeckDraftAdvisor.TIER_NONE
		out.append({"tier": t_lvl, "score": scores[i]})
	return out


static func get_option_card_pick_spec(option: Dictionary, deck_ids: Array[String], card_db: CardDatabase) -> Dictionary:
	## 判断该神秘事件选项是否需要玩家亲手从牌组中挑 1 张牌（移除 / 变化 / 升级 / 复制），
	## 并返回可选索引列表及 AI 唯一推荐索引（needs_pick=false 表示无需选牌，可直接结算并展示结果）！
	var act: String = str(option.get("action", ""))
	if deck_ids.is_empty():
		return {"needs_pick": false}
	match act:
		"remove_basic_or_upgrade":
			if deck_ids.size() > 5:
				var all_i: Array[int] = []
				for i in range(deck_ids.size()):
					all_i.append(i)
				var ai_rm: int = DeckDraftAdvisor.find_worst_card_to_remove(deck_ids)
				if ai_rm < 0:
					ai_rm = 0
				return {"needs_pick": true, "mode": "remove", "title": "选择 1 张牌永久移除", "subtitle": "被移除的牌将离开你的牌组（红标为 AI 推荐优先移除）", "eligible_indices": all_i, "ai_pick_idx": ai_rm}
			else:
				var upg_i: Array[int] = _get_upgradeable_indices(deck_ids, card_db)
				if upg_i.is_empty():
					return {"needs_pick": false}
				var ai_u: int = _find_best_upgrade_index(deck_ids, card_db)
				return {"needs_pick": true, "mode": "upgrade", "title": "选择 1 张牌免费升级", "subtitle": "牌组已足够精简，请选择 1 张牌升级强化（红标为 AI 推荐）", "eligible_indices": upg_i, "ai_pick_idx": ai_u}
		"transform_basic_upgraded":
			var all_t: Array[int] = []
			for i in range(deck_ids.size()):
				all_t.append(i)
			var ai_tr: int = DeckDraftAdvisor.find_worst_card_to_remove(deck_ids)
			if ai_tr < 0:
				ai_tr = 0
			return {"needs_pick": true, "mode": "transform", "title": "选择 1 张牌进行嬗变", "subtitle": "选中卡牌将随机变化为 1 张已升级(+)的职业牌（红标为 AI 推荐）", "eligible_indices": all_t, "ai_pick_idx": ai_tr}
		"upgrade_best":
			var upg_i2: Array[int] = _get_upgradeable_indices(deck_ids, card_db)
			if upg_i2.is_empty():
				return {"needs_pick": false}
			var ai_u2: int = _find_best_upgrade_index(deck_ids, card_db)
			return {"needs_pick": true, "mode": "upgrade", "title": "选择 1 张牌精工锻造升级", "subtitle": "请选择要升级的卡牌（红标为 AI 推荐最优升级）", "eligible_indices": upg_i2, "ai_pick_idx": ai_u2}
		"duplicate_best_card":
			var all_d: Array[int] = []
			for i in range(deck_ids.size()):
				all_d.append(i)
			var ai_dp: int = _find_best_duplicate_index(deck_ids, card_db)
			return {"needs_pick": true, "mode": "duplicate", "title": "选择 1 张牌镜像复制", "subtitle": "选中卡牌将被复制一份加入你的牌组（红标为 AI 推荐）", "eligible_indices": all_d, "ai_pick_idx": ai_dp}
		_:
			return {"needs_pick": false}


static func apply_event_option(
		option: Dictionary,
		run_state: Dictionary,
		card_db: CardDatabase,
		relic_db: RelicDatabase,
		potion_db: PotionDatabase,
		rng: SeededRNG,
		allowed_pools: Array[String],
		chosen_deck_idx: int = -1
	) -> String:
	var det: Dictionary = apply_event_option_detailed(option, run_state, card_db, relic_db, potion_db, rng, allowed_pools, chosen_deck_idx)
	return str(det.get("summary", ""))


static func apply_event_option_detailed(
		option: Dictionary,
		run_state: Dictionary,
		card_db: CardDatabase,
		relic_db: RelicDatabase,
		potion_db: PotionDatabase,
		rng: SeededRNG,
		allowed_pools: Array[String],
		chosen_deck_idx: int = -1
	) -> Dictionary:
	## 执行所选神秘事件选项，直接就地修改 run_state，并返回包含全部卡牌变化对照、遗物/药水/血金明细的结构化结果！
	var act: String = str(option.get("action", ""))
	var hp0: int = int(run_state.get("hp", 80))
	var max_hp0: int = maxi(1, int(run_state.get("max_hp", 80)))
	var gold0: int = int(run_state.get("gold", 0))
	var hp: int = hp0
	var max_hp: int = max_hp0
	var gold: int = gold0
	var deck: Array[String] = []
	for cid in run_state.get("deck_ids", []):
		deck.append(str(cid))
	var bonuses: Dictionary = (run_state.get("bonuses", {}) as Dictionary).duplicate(true)
	var relics_arr: Array = (bonuses.get("relics", []) as Array).duplicate(true) if (bonuses.get("relics", []) is Array) else []
	var potions: Array[Dictionary] = []
	for p in run_state.get("potions", []):
		if p is Dictionary:
			potions.append((p as Dictionary).duplicate(true))
	var max_pots: int = PotionDatabase.calc_max_potion_slots(relics_arr)
	var note: String = ""
	var card_changes: Array[Dictionary] = []
	var gained_relic: Dictionary = {}
	var gained_potions: Array[Dictionary] = []

	match act:
		"remove_basic_or_upgrade":
			if deck.size() > 5:
				var b_idx: int = chosen_deck_idx if (chosen_deck_idx >= 0 and chosen_deck_idx < deck.size()) else DeckDraftAdvisor.find_worst_card_to_remove(deck)
				if b_idx < 0:
					b_idx = _find_basic_card_index(deck)
				if b_idx >= 0 and b_idx < deck.size():
					var rm_id: String = deck[b_idx]
					deck.remove_at(b_idx)
					card_changes.append({"kind": "removed", "before_id": rm_id, "after_id": ""})
					note = "已永久移除卡牌【%s】" % _card_display_name(rm_id, card_db)
				else:
					var u_res: Dictionary = _upgrade_card_at_or_best(deck, card_db, chosen_deck_idx)
					if not u_res.is_empty():
						card_changes.append(u_res)
						note = "已升级【%s】→【%s】" % [_card_display_name(str(u_res["before_id"]), card_db), _card_display_name(str(u_res["after_id"]), card_db)]
			else:
				var u_res0: Dictionary = _upgrade_card_at_or_best(deck, card_db, chosen_deck_idx)
				if not u_res0.is_empty():
					card_changes.append(u_res0)
					note = "已升级【%s】→【%s】" % [_card_display_name(str(u_res0["before_id"]), card_db), _card_display_name(str(u_res0["after_id"]), card_db)]
		"upgrade_best":
			var u_res2: Dictionary = _upgrade_card_at_or_best(deck, card_db, chosen_deck_idx)
			if not u_res2.is_empty():
				card_changes.append(u_res2)
				note = "已锻造升级【%s】→【%s】" % [_card_display_name(str(u_res2["before_id"]), card_db), _card_display_name(str(u_res2["after_id"]), card_db)]
			else:
				note = "牌组中暂无可升级卡牌"
		"upgrade_atk_and_skill":
			var r_atk: Dictionary = _upgrade_by_type_detail(deck, card_db, "attack", rng)
			var r_skl: Dictionary = _upgrade_by_type_detail(deck, card_db, "skill", rng)
			var u_parts: Array[String] = []
			if not r_atk.is_empty():
				card_changes.append(r_atk)
				u_parts.append("【%s+】" % _card_display_name(str(r_atk["before_id"]), card_db))
			if not r_skl.is_empty():
				card_changes.append(r_skl)
				u_parts.append("【%s+】" % _card_display_name(str(r_skl["before_id"]), card_db))
			note = "双刃祈福：随机升级了 %s" % (" 与 ".join(u_parts) if not u_parts.is_empty() else "无可用牌")
		"heal":
			var h_amt: int = int(option.get("amount", 15))
			hp = mini(max_hp, hp + h_amt)
			note = "回复 +%d 生命（当前 %d/%d）" % [hp - hp0, hp, max_hp]
		"gain_max_hp":
			var m_amt: int = int(option.get("amount", 8))
			max_hp += m_amt
			hp = mini(max_hp, hp + m_amt)
			note = "最大生命 +%d，并回复 +%d 生命（当前 %d/%d）" % [m_amt, hp - hp0, hp, max_hp]
		"gain_gold":
			var g_amt: int = int(option.get("amount", 45))
			gold += g_amt
			note = "获得 +%d 金币（当前 %dG）" % [g_amt, gold]
		"gain_potion":
			if potion_db != null and not PotionDatabase.has_sozu(relics_arr) and potions.size() < max_pots:
				var np: Dictionary = potion_db.roll_random_potion(rng, allowed_pools)
				if not np.is_empty():
					potions.append(np)
					gained_potions.append(np.duplicate(true))
					note = "获得药水【%s】" % str(np.get("name", "药水"))
			else:
				gold += 45
				note = "药水槽已满，折算获得 +45 金币"
		"buy_two_potions":
			gold = maxi(0, gold - 45)
			var names: Array[String] = []
			if potion_db != null and not PotionDatabase.has_sozu(relics_arr):
				for _pi in range(2):
					if potions.size() < max_pots:
						var np2: Dictionary = potion_db.roll_random_potion(rng, allowed_pools)
						if not np2.is_empty():
							potions.append(np2)
							gained_potions.append(np2.duplicate(true))
							names.append(str(np2.get("name", "药水")))
			note = "花费 45 金购得 %s" % ("、".join(names) if not names.is_empty() else "行囊补给")
		"potion_and_gold":
			var gg: int = int(option.get("gold_gain", 35))
			gold += gg
			var p_txt: String = ""
			if potion_db != null and not PotionDatabase.has_sozu(relics_arr) and potions.size() < max_pots:
				var np3: Dictionary = potion_db.roll_random_potion(rng, allowed_pools)
				if not np3.is_empty():
					potions.append(np3)
					gained_potions.append(np3.duplicate(true))
					p_txt = " + 【%s】" % str(np3.get("name", "药水"))
			note = "获得 +%d 金币%s" % [gg, p_txt]
		"hp_for_gold":
			var hc: int = int(option.get("hp_cost", 6))
			var gg2: int = int(option.get("gold_gain", 95))
			hp = maxi(1, hp - hc)
			gold += gg2
			note = "失去 %d 生命，夺得 +%d 金币" % [hp0 - hp, gg2]
		"hp_for_relic":
			var hc2: int = int(option.get("hp_cost", 10))
			hp = maxi(1, hp - hc2)
			run_state["hp"] = hp
			run_state["max_hp"] = max_hp
			run_state["gold"] = gold
			run_state["deck_ids"] = deck
			bonuses["relics"] = relics_arr
			run_state["bonuses"] = bonuses
			run_state["potions"] = potions
			if relic_db != null:
				var own_ids: Array[String] = []
				for rr in relics_arr:
					if rr is Dictionary:
						own_ids.append(str((rr as Dictionary).get("id", "")))
				var new_r: Dictionary = relic_db.roll_elite_relic(rng, own_ids, deck, card_db)
				if not new_r.is_empty():
					gained_relic = new_r.duplicate(true)
					relics_arr.append(new_r.duplicate(true))
					bonuses["relics"] = relics_arr
					run_state["bonuses"] = bonuses
					var rel_notes: Array[String] = RelicEffectEngine.apply_pickup_effects(new_r, run_state, card_db, relic_db, rng, allowed_pools)
					var pdet: Variant = run_state.get("pickup_detail", {})
					var extra_relics: Array = []
					if pdet is Dictionary:
						for ch_item in (pdet as Dictionary).get("card_changes", []):
							card_changes.append(ch_item)
						for er_item in (pdet as Dictionary).get("gained_relics", []):
							extra_relics.append(er_item)
					note = "失去 %d 生命，获得秘宝【%s】" % [hp0 - hp, str(new_r.get("name", "遗物"))]
					if not rel_notes.is_empty():
						note += "（%s）" % " · ".join(rel_notes)
					return {
						"summary": note,
						"card_changes": card_changes,
						"gained_relic": gained_relic,
						"gained_relics": extra_relics,
						"gained_potions": gained_potions,
						"hp_delta": int(run_state["hp"]) - hp0,
						"max_hp_delta": int(run_state["max_hp"]) - max_hp0,
						"gold_delta": int(run_state["gold"]) - gold0
					}
			note = "失去 %d 生命" % (hp0 - hp)
			return {
				"summary": note,
				"card_changes": card_changes,
				"gained_relic": gained_relic,
				"gained_potions": gained_potions,
				"hp_delta": hp - hp0,
				"max_hp_delta": max_hp - max_hp0,
				"gold_delta": gold - gold0
			}
		"hp_for_upgrade_two":
			var hc3: int = int(option.get("hp_cost", 6))
			hp = maxi(1, hp - hc3)
			var ra: Dictionary = _upgrade_card_at_or_best(deck, card_db, -1)
			var rb: Dictionary = _upgrade_card_at_or_best(deck, card_db, -1)
			var u2_parts: Array[String] = []
			if not ra.is_empty():
				card_changes.append(ra)
				u2_parts.append("【%s+】" % _card_display_name(str(ra["before_id"]), card_db))
			if not rb.is_empty():
				card_changes.append(rb)
				u2_parts.append("【%s+】" % _card_display_name(str(rb["before_id"]), card_db))
			note = "失去 %d 生命，升级了 %s" % [hp0 - hp, " 与 ".join(u2_parts) if not u2_parts.is_empty() else "无可用牌"]
		"transform_basic_upgraded":
			var b_idx2: int = chosen_deck_idx if (chosen_deck_idx >= 0 and chosen_deck_idx < deck.size()) else DeckDraftAdvisor.find_worst_card_to_remove(deck)
			if b_idx2 < 0:
				b_idx2 = _find_basic_card_index(deck)
			if b_idx2 < 0 and not deck.is_empty():
				b_idx2 = 0
			if b_idx2 >= 0 and b_idx2 < deck.size() and card_db != null:
				var before_tid: String = deck[b_idx2]
				var before_clean: String = before_tid.trim_suffix("+")
				var cands: Array[CardDefinition] = []
				for cd in card_db.get_all_cards(false):
					if cd.id != before_clean and CardSynergyService.is_eligible_offer_card(cd, allowed_pools):
						cands.append(cd)
				if not cands.is_empty():
					var rep: CardDefinition = cands[rng.randi_range(0, cands.size() - 1) if rng != null else 0]
					var after_tid: String = rep.id + ("+" if rep.has_upgrade() else "")
					deck[b_idx2] = after_tid
					card_changes.append({"kind": "transformed", "before_id": before_tid, "after_id": after_tid})
					note = "【%s】已嬗变为【%s】" % [_card_display_name(before_tid, card_db), _card_display_name(after_tid, card_db)]
		"duplicate_best_card":
			var dup_id: String = ""
			if chosen_deck_idx >= 0 and chosen_deck_idx < deck.size():
				dup_id = deck[chosen_deck_idx]
			else:
				dup_id = _find_best_non_basic_card(deck, card_db)
			if not dup_id.is_empty():
				deck.append(dup_id)
				card_changes.append({"kind": "duplicated", "before_id": dup_id, "after_id": dup_id})
				note = "已镜像复制【%s】加入牌组" % _card_display_name(dup_id, card_db)
			else:
				gold += 55
				note = "获得 +55 金币"
		"max_hp_for_str_dex":
			var m_cost: int = int(option.get("max_hp_cost", 6))
			max_hp = maxi(20, max_hp - m_cost)
			hp = mini(hp, max_hp)
			bonuses["start_strength"] = int(bonuses.get("start_strength", 0)) + 1
			bonuses["start_dexterity"] = int(bonuses.get("start_dexterity", 0)) + 1
			note = "最大生命 -%d，永久每战开局 +1 力量 +1 敏捷" % (max_hp0 - max_hp)

	bonuses["relics"] = relics_arr
	run_state["hp"] = hp
	run_state["max_hp"] = max_hp
	run_state["gold"] = gold
	run_state["deck_ids"] = deck
	run_state["bonuses"] = bonuses
	run_state["potions"] = potions
	return {
		"summary": note,
		"card_changes": card_changes,
		"gained_relic": gained_relic,
		"gained_potions": gained_potions,
		"hp_delta": hp - hp0,
		"max_hp_delta": max_hp - max_hp0,
		"gold_delta": gold - gold0
	}


static func _card_display_name(raw_id: String, card_db: CardDatabase) -> String:
	var is_upg: bool = raw_id.ends_with("+")
	var clean: String = raw_id.trim_suffix("+")
	if card_db != null:
		var d: CardDefinition = card_db.get_card(clean)
		if d != null:
			return d.name + ("+" if is_upg else "")
	return raw_id


static func _get_upgradeable_indices(deck: Array[String], card_db: CardDatabase) -> Array[int]:
	var out: Array[int] = []
	if card_db == null:
		return out
	for i in range(deck.size()):
		if deck[i].ends_with("+"):
			continue
		var d: CardDefinition = card_db.get_card(deck[i])
		if d != null and d.has_upgrade():
			out.append(i)
	return out


static func _find_best_upgrade_index(deck: Array[String], card_db: CardDatabase) -> int:
	if card_db == null:
		return -1
	var best_i: int = -1
	var best_gain: float = -999.0
	var prof: Dictionary = DeckDraftAdvisor.analyze_deck(deck, card_db, [])
	for i in range(deck.size()):
		if deck[i].ends_with("+"):
			continue
		var def: CardDefinition = card_db.get_card(deck[i])
		if def == null or not def.has_upgrade():
			continue
		var m0: Dictionary = DeckDraftAdvisor.estimate_card_metrics(def, false, prof)
		var m1: Dictionary = DeckDraftAdvisor.estimate_card_metrics(def, true, prof)
		var gain: float = (float(m1["v"]) - float(m0["v"])) + (float(m0["c"]) - float(m1["c"])) * 6.0 + (float(m1["d"]) - float(m0["d"])) * 4.5
		if def.rarity == "rare":
			gain += 2.5
		elif def.rarity == "basic":
			gain -= 4.0
		if gain > best_gain:
			best_gain = gain
			best_i = i
	return best_i


static func _find_best_duplicate_index(deck: Array[String], card_db: CardDatabase) -> int:
	var best_id: String = _find_best_non_basic_card(deck, card_db)
	if not best_id.is_empty():
		for i in range(deck.size()):
			if deck[i] == best_id:
				return i
	return 0 if not deck.is_empty() else -1


static func _upgrade_card_at_or_best(deck: Array[String], card_db: CardDatabase, chosen_idx: int) -> Dictionary:
	if card_db == null:
		return {}
	var target_i: int = -1
	if chosen_idx >= 0 and chosen_idx < deck.size() and not deck[chosen_idx].ends_with("+"):
		var cd: CardDefinition = card_db.get_card(deck[chosen_idx])
		if cd != null and cd.has_upgrade():
			target_i = chosen_idx
	if target_i < 0:
		target_i = _find_best_upgrade_index(deck, card_db)
	if target_i >= 0 and target_i < deck.size():
		var before_id: String = deck[target_i]
		var after_id: String = before_id + "+"
		deck[target_i] = after_id
		return {"kind": "upgraded", "before_id": before_id, "after_id": after_id}
	return {}


static func _upgrade_by_type_detail(deck: Array[String], card_db: CardDatabase, target_type: String, rng: SeededRNG) -> Dictionary:
	if card_db == null:
		return {}
	var cands: Array[int] = []
	for i in range(deck.size()):
		if deck[i].ends_with("+"):
			continue
		var def: CardDefinition = card_db.get_card(deck[i])
		if def != null and def.has_upgrade() and def.type == target_type and def.rarity != "basic":
			cands.append(i)
	if cands.is_empty():
		for i in range(deck.size()):
			if deck[i].ends_with("+"):
				continue
			var def2: CardDefinition = card_db.get_card(deck[i])
			if def2 != null and def2.has_upgrade() and def2.type == target_type:
				cands.append(i)
	if cands.is_empty():
		return _upgrade_card_at_or_best(deck, card_db, -1)
	var pick_i: int = cands[rng.randi_range(0, cands.size() - 1) if rng != null else 0]
	var before_id: String = deck[pick_i]
	var after_id: String = before_id + "+"
	deck[pick_i] = after_id
	return {"kind": "upgraded", "before_id": before_id, "after_id": after_id}


static func _find_basic_card_index(deck: Array) -> int:
	for i in range(deck.size()):
		var clean: String = str(deck[i]).trim_suffix("+")
		if clean.begins_with("strike") or clean == "m2_strike":
			return i
	for i in range(deck.size()):
		var clean2: String = str(deck[i]).trim_suffix("+")
		if clean2.begins_with("defend") or clean2 == "m2_defend":
			return i
	return -1


static func _upgrade_best_card(deck: Array[String], card_db: CardDatabase) -> String:
	if card_db == null:
		return ""
	var best_i: int = -1
	var best_gain: float = -1.0
	var prof: Dictionary = DeckDraftAdvisor.analyze_deck(deck, card_db, [])
	for i in range(deck.size()):
		if deck[i].ends_with("+"):
			continue
		var def: CardDefinition = card_db.get_card(deck[i])
		if def == null or not def.has_upgrade():
			continue
		var m0: Dictionary = DeckDraftAdvisor.estimate_card_metrics(def, false, prof)
		var m1: Dictionary = DeckDraftAdvisor.estimate_card_metrics(def, true, prof)
		var gain: float = (float(m1["v"]) - float(m0["v"])) + (float(m0["c"]) - float(m1["c"])) * 6.0 + (float(m1["d"]) - float(m0["d"])) * 4.5
		if def.rarity == "rare":
			gain += 2.5
		elif def.rarity == "basic":
			gain -= 4.0
		if gain > best_gain:
			best_gain = gain
			best_i = i
	if best_i >= 0:
		var cdef: CardDefinition = card_db.get_card(deck[best_i])
		deck[best_i] = deck[best_i] + "+"
		return cdef.name if cdef != null else deck[best_i]
	return ""


static func _upgrade_by_type(deck: Array[String], card_db: CardDatabase, target_type: String, rng: SeededRNG) -> String:
	if card_db == null:
		return ""
	var cands: Array[int] = []
	for i in range(deck.size()):
		if deck[i].ends_with("+"):
			continue
		var def: CardDefinition = card_db.get_card(deck[i])
		if def != null and def.has_upgrade() and def.type == target_type and def.rarity != "basic":
			cands.append(i)
	if cands.is_empty():
		for i in range(deck.size()):
			if deck[i].ends_with("+"):
				continue
			var def2: CardDefinition = card_db.get_card(deck[i])
			if def2 != null and def2.has_upgrade() and def2.type == target_type:
				cands.append(i)
	if cands.is_empty():
		return _upgrade_best_card(deck, card_db)
	var pick_i: int = cands[rng.randi_range(0, cands.size() - 1) if rng != null else 0]
	var cdef: CardDefinition = card_db.get_card(deck[pick_i])
	deck[pick_i] = deck[pick_i] + "+"
	return cdef.name if cdef != null else deck[pick_i]


static func _find_best_non_basic_card(deck: Array[String], card_db: CardDatabase) -> String:
	if card_db == null:
		return ""
	var id_cnts: Dictionary = {}
	for r0 in deck:
		var c0: String = r0.trim_suffix("+")
		id_cnts[c0] = int(id_cnts.get(c0, 0)) + 1
	var prof: Dictionary = DeckDraftAdvisor.analyze_deck(deck, card_db, [])
	var best_id: String = ""
	var best_sc: float = -99.0
	for raw_id in deck:
		var is_upg: bool = raw_id.ends_with("+")
		var cid: String = raw_id.trim_suffix("+")
		# 绝不复制牌组中已有 >=2 张的牌，防止双生神像刷出 4~5 张同名牌污染牌组！
		if int(id_cnts.get(cid, 0)) >= 2:
			continue
		var def: CardDefinition = card_db.get_card(cid)
		if def == null or def.rarity in ["basic", "status", "curse", "token"] or def.type == "power":
			continue
		var m: Dictionary = DeckDraftAdvisor.estimate_card_metrics(def, is_upg, prof)
		var sc: float = float(m["v"]) / maxf(0.8, float(m["c"])) + (3.0 if is_upg else 0.0) + (3.0 if def.rarity == "rare" else 0.0)
		if sc > best_sc:
			best_sc = sc
			best_id = raw_id
	return best_id
