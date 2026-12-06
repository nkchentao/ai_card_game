class_name CoopRunRules
extends RefCounted

## Phase 8.1 《杀戮尖塔 2》联机大局纯逻辑规则仲裁器（零 UI 依赖，100% 确定性）：
## 1. 共享地图投票选路与平票确定性随机裁决；
## 2. 营火休息处【治疗队友 Mend】：回复目标队友 30% 最大生命（向下取整）；
## 3. 遗迹宝箱 N 份奖励冲突检测 + 【石头剪刀布（Rock-Paper-Scissors）】多轮仲裁直到每人各得 1 份不重复宝物。

const RPS_ROCK: String = "rock"
const RPS_PAPER: String = "paper"
const RPS_SCISSORS: String = "scissors"


static func resolve_map_votes(votes_by_player: Dictionary, allowed_node_ids: Array[int], seed_val: int) -> Dictionary:
	## votes_by_player: { player_idx -> node_id }
	## 返回 { chosen_node_id: int, was_tie: bool, top_candidates: Array[int], tally: Dictionary }
	var tally: Dictionary = {}
	for nid in allowed_node_ids:
		tally[nid] = 0
	for k in votes_by_player.keys():
		var nid: int = int(votes_by_player[k])
		if nid in allowed_node_ids:
			tally[nid] = int(tally.get(nid, 0)) + 1

	var max_votes: int = -1
	var top_candidates: Array[int] = []
	for nid in allowed_node_ids:
		var vc: int = int(tally.get(nid, 0))
		if vc > max_votes:
			max_votes = vc
			top_candidates = [nid]
		elif vc == max_votes:
			top_candidates.append(nid)

	if top_candidates.is_empty():
		return {"chosen_node_id": -1, "was_tie": false, "top_candidates": [], "tally": tally}

	top_candidates.sort()
	var was_tie: bool = top_candidates.size() > 1
	var chosen: int = top_candidates[0]
	if was_tie:
		var rng := SeededRNG.new(seed_val)
		chosen = top_candidates[rng.randi_range(0, top_candidates.size() - 1)]
	return {
		"chosen_node_id": chosen,
		"was_tie": was_tie,
		"top_candidates": top_candidates,
		"tally": tally
	}


static func calc_mend_heal_amount(ally_max_hp: int) -> int:
	## 1:1 《杀戮尖塔 2》营火 Mend（治疗队友）：回复目标队友 30% 最大生命（向下取整，最低 1）
	return maxi(1, int(floor(float(ally_max_hp) * 0.30)))


static func apply_mend_to_ally(ally_hp: int, ally_max_hp: int) -> Dictionary:
	var heal: int = calc_mend_heal_amount(ally_max_hp)
	var new_hp: int = mini(ally_max_hp, ally_hp + heal)
	return {
		"heal_amount": new_hp - ally_hp,
		"new_hp": new_hp
	}


static func analyze_treasure_picks(picks_by_player: Dictionary) -> Dictionary:
	## picks_by_player: { player_idx -> reward_idx }
	## 返回 { assigned: Dictionary(player_idx -> reward_idx), conflicts: Dictionary(reward_idx -> Array[int]) }
	var by_reward: Dictionary = {}
	for p_key in picks_by_player.keys():
		var pi: int = int(p_key)
		var ri: int = int(picks_by_player[p_key])
		if not by_reward.has(ri):
			by_reward[ri] = []
		(by_reward[ri] as Array).append(pi)

	var assigned: Dictionary = {}
	var conflicts: Dictionary = {}
	for ri_k in by_reward.keys():
		var ri: int = int(ri_k)
		var claimants: Array = by_reward[ri_k]
		claimants.sort()
		if claimants.size() == 1:
			assigned[int(claimants[0])] = ri
		elif claimants.size() > 1:
			var arr_i: Array[int] = []
			for c in claimants:
				arr_i.append(int(c))
			conflicts[ri] = arr_i
	return {
		"assigned": assigned,
		"conflicts": conflicts
	}


static func resolve_rps_round(moves_by_player: Dictionary) -> Dictionary:
	## 1:1 《杀戮尖塔 2》宝箱争抢「石头剪刀布」裁决（支持 2 人、3 人、4 人同场出拳！）：
	## - 若所有出拳种类仅 1 种或 3 种齐出（石头+剪刀+布）：平局，全部重出；
	## - 若恰好 2 种出拳（如石头 vs 剪刀）：胜方全部晋级（若仅 1 名胜者则直接夺宝成功！）。
	var distinct: Dictionary = {}
	for k in moves_by_player.keys():
		var mv: String = str(moves_by_player[k])
		if mv in [RPS_ROCK, RPS_PAPER, RPS_SCISSORS]:
			distinct[mv] = true

	var keys: Array = distinct.keys()
	if keys.size() != 2:
		var all_p: Array[int] = []
		for k in moves_by_player.keys():
			all_p.append(int(k))
		all_p.sort()
		return {
			"status": "tie",
			"winners": all_p,
			"losers": []
		}

	var winning_move: String = ""
	if distinct.has(RPS_ROCK) and distinct.has(RPS_SCISSORS):
		winning_move = RPS_ROCK
	elif distinct.has(RPS_SCISSORS) and distinct.has(RPS_PAPER):
		winning_move = RPS_SCISSORS
	else:
		winning_move = RPS_PAPER

	var winners: Array[int] = []
	var losers: Array[int] = []
	for k in moves_by_player.keys():
		var pi: int = int(k)
		if str(moves_by_player[k]) == winning_move:
			winners.append(pi)
		else:
			losers.append(pi)
	winners.sort()
	losers.sort()

	return {
		"status": "decided" if winners.size() == 1 else "narrowed",
		"winning_move": winning_move,
		"winners": winners,
		"losers": losers
	}


static func assign_remaining_rewards(
		already_assigned: Dictionary,
		all_player_indices: Array[int],
		total_rewards: int
	) -> Dictionary:
	## 当石头剪刀布胜者拿走目标宝物后，若剩余未分配宝物仅剩对应空位，可按顺序/选择自动补全
	var out: Dictionary = already_assigned.duplicate(true)
	var taken_rewards: Dictionary = {}
	for k in out.keys():
		taken_rewards[int(out[k])] = true
	var free_rewards: Array[int] = []
	for ri in range(total_rewards):
		if not taken_rewards.has(ri):
			free_rewards.append(ri)
	var free_idx: int = 0
	for pi in all_player_indices:
		if not out.has(pi) and free_idx < free_rewards.size():
			out[pi] = free_rewards[free_idx]
			free_idx += 1
	return out
