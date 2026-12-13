class_name CardInstance
extends RefCounted

## 战斗内单张卡牌运行时实例（支持纯 JSON 升级态覆写、魔法骑士抑制降级、幽灵骑士恶咒虚无、星费、重放、动态降费与本场成长）。
var uid: int = 0
var definition: CardDefinition = null
var upgraded: bool = false
var bonus_damage: int = 0
var bonus_block: int = 0
var temp_cost_modifier: int = 0
var combat_cost_modifier: int = 0
var confused_cost_override: int = -1
var free_this_turn: bool = false
var retain_this_turn: bool = false
var retain_combat: bool = false
var ethereal_combat: bool = false
var sly_this_turn: bool = false
var sly_combat: bool = false
var replay_count: int = 0
var played_count_this_turn: int = 0
var oil_burn_mark: int = 0
var oil_frost_mark: int = 0
var oil_block_on_play: int = 0
var enhance_stacks: int = 0
var stasis_locked: bool = false
var charge_current: int = 0


func _init(p_uid: int, p_definition: CardDefinition, p_upgraded: bool = false) -> void:
	uid = p_uid
	definition = p_definition
	upgraded = p_upgraded


func is_effectively_upgraded(state: CombatState = null) -> bool:
	if not upgraded:
		return false
	# 魔法骑士「抑制」光环存活时，玩家卡牌被临时降级
	if state != null and state.player != null and state.player.get_status("dampen") > 0:
		return false
	return true


func get_display_name(state: CombatState = null) -> String:
	return definition.name + ("+" if is_effectively_upgraded(state) else "")


func get_base_cost(state: CombatState = null) -> int:
	return definition.get_cost(is_effectively_upgraded(state))


func get_effective_star_cost(state: CombatState = null) -> int:
	if definition.unplayable:
		return 0
	if definition.is_x_star_cost:
		return state.stars if state != null else 0
	if free_this_turn:
		return 0
	if state != null and state.free_plays_left_this_turn > 0:
		return 0
	return maxi(0, definition.get_star_cost(is_effectively_upgraded(state)))


func is_cost_reduced_by_upgrade(state: CombatState = null) -> bool:
	var eff_upg: bool = is_effectively_upgraded(state)
	return eff_upg and definition.get_cost(true) < definition.cost


func is_exhaust_self(state: CombatState = null) -> bool:
	return definition.is_exhaust_self(is_effectively_upgraded(state))


func is_innate(state: CombatState = null) -> bool:
	return definition.is_innate(is_effectively_upgraded(state))


func is_ethereal(state: CombatState = null) -> bool:
	if ethereal_combat or definition.is_ethereal(is_effectively_upgraded(state)):
		return true
	# 幽灵骑士「恶咒」光环存活时，玩家所有手牌获得虚无
	if state != null and state.player != null and state.player.get_status("hex") > 0:
		return true
	return false


func is_retain(state: CombatState = null) -> bool:
	if retain_this_turn or retain_combat or definition.is_retain(is_effectively_upgraded(state)):
		return true
	if state != null:
		if state.retain_hand_this_turn:
			return true
		if state.player != null and (state.player.get_status("well_laid_plans") > 0 or state.player.get_status("retain_hand_turn") > 0):
			return true
		# 幻影之刃（phantom_blades）：所有小刀获得保留
		if state.player != null and state.player.get_status("phantom_blades") > 0 and definition.name.contains("小刀"):
			return true
	return false


func is_sly(state: CombatState = null) -> bool:
	return sly_this_turn or sly_combat or definition.is_sly(is_effectively_upgraded(state))


func is_blood_stained(state: CombatState = null) -> bool:
	return definition.is_blood_stained(is_effectively_upgraded(state))


func requires_arrow(state: CombatState = null) -> bool:
	return definition.requires_arrow_to_play(is_effectively_upgraded(state))


func get_charge_max(state: CombatState = null) -> int:
	return definition.get_charge_max(is_effectively_upgraded(state))


func is_charged(state: CombatState = null) -> bool:
	var cm: int = get_charge_max(state)
	return cm > 0 and charge_current >= cm


func get_effective_target(state: CombatState = null) -> String:
	# 刀扇（fan_of_knives）：所有小刀改为攻击全体敌人
	if state != null and state.player != null and state.player.get_status("fan_of_knives") > 0 and definition.name.contains("小刀"):
		return "all_enemies"
	# 追踪之刃（seeking_edge）：君王之剑改为攻击全体敌人
	if state != null and state.player != null and state.player.get_status("seeking_edge") > 0 and definition.id == "sovereign_blade":
		return "all_enemies"
	return definition.target


func get_active_effects(state: CombatState = null) -> Array[Dictionary]:
	return definition.get_effects(is_effectively_upgraded(state))


func get_active_passive_rules(state: CombatState = null) -> Array[Dictionary]:
	return definition.get_passive_rules(is_effectively_upgraded(state))


func get_effective_cost(state: CombatState = null) -> int:
	if definition.unplayable:
		return 0
	if definition.is_x_cost:
		return state.energy if state != null else 0
	if free_this_turn:
		return 0
	if state != null and state.free_plays_left_this_turn > 0:
		return 0
	if state != null and state.player != null:
		# 腐化状态：所有技能牌耗能变为 0
		if definition.type == "skill" and state.player.get_status("corruption") > 0:
			return 0
		# 下一张攻击牌免费（如无情猛攻）
		if definition.type == "attack" and state.player.get_status("next_attack_free") > 0:
			return 0
		# 下一张技能牌免费（如猛扑）
		if definition.type == "skill" and state.player.get_status("next_skill_free") > 0:
			return 0
		# 下一张能力牌免费（人工合成）
		if definition.type == "power" and state.player.get_status("next_power_free") > 0:
			return 0
		# 下一张虚无牌免费（刺破帷幕）
		if is_ethereal(state) and state.player.get_status("next_ethereal_free") > 0:
			return 0

	var base_c: int = confused_cost_override if confused_cost_override >= 0 else get_base_cost(state)
	var cost_val: int = base_c + temp_cost_modifier + combat_cost_modifier
	if state != null and state.player != null and state.player.get_status("borrowed_time_cost") > 0:
		cost_val += state.player.get_status("borrowed_time_cost")
	if state != null and not definition.cost_modifiers.is_empty():
		for mod in definition.cost_modifiers:
			var src: String = str(mod.get("source", ""))
			var per_unit: int = int(mod.get("per_unit", -1))
			match src:
				"attacks_played_this_turn":
					cost_val += state.attacks_played_this_turn * per_unit
				"skills_played_this_turn":
					cost_val += state.skills_played_this_turn * per_unit
				"exhaust_pile_count":
					cost_val += state.exhaust_pile.size() * per_unit
				"hp_loss_count_combat":
					cost_val += state.hp_loss_count_combat * per_unit
				"ethereal_played_combat":
					cost_val += state.ethereal_played_combat * per_unit
				"any_death_combat":
					cost_val += state.any_death_combat * per_unit
				"osty_attacked_this_turn":
					if state.osty_attacked_this_turn:
						return 0
				"shuffles_this_combat":
					cost_val += state.shuffles_this_combat * per_unit
				"alt_chain_this_turn":
					cost_val += state.alt_chain_this_turn * per_unit
				"discards_this_turn":
					cost_val += state.discards_this_turn * per_unit
				"energy_spent_this_turn":
					cost_val += state.energy_spent_this_turn * per_unit
				"self_debt":
					if state.player != null:
						cost_val += state.player.get_status("debt") * per_unit
				"hand_size":
					cost_val += state.hand.size() * per_unit
				"cards_played_this_turn":
					cost_val += state.cards_played_this_turn * per_unit
				"debts_taken_combat":
					cost_val += state.debts_taken_combat * per_unit
				"crust_stacks":
					if state.player != null:
						cost_val += state.player.get_status("crust") * per_unit
				"materials_consumed_combat":
					cost_val += state.materials_consumed_combat * per_unit
				"foresight_this_turn":
					cost_val += state.foresight_count_this_turn * per_unit
				"impaled_arrows_target":
					var pe_a: UnitState = state.get_primary_enemy()
					if pe_a != null:
						cost_val += pe_a.get_status("impaled_arrows") * per_unit
				"active_runes_count":
					cost_val += state.runes.size() * per_unit
	return maxi(0, cost_val)


func upgrade_in_combat() -> void:
	if not upgraded:
		upgraded = true
		if not definition.has_upgrade() and definition.type == "attack":
			bonus_damage += 3


func clone() -> CardInstance:
	var c := CardInstance.new(uid, definition, upgraded)
	c.bonus_damage = bonus_damage
	c.bonus_block = bonus_block
	c.temp_cost_modifier = temp_cost_modifier
	c.combat_cost_modifier = combat_cost_modifier
	c.confused_cost_override = confused_cost_override
	c.free_this_turn = free_this_turn
	c.retain_this_turn = retain_this_turn
	c.retain_combat = retain_combat
	c.ethereal_combat = ethereal_combat
	c.sly_this_turn = sly_this_turn
	c.sly_combat = sly_combat
	c.replay_count = replay_count
	c.played_count_this_turn = played_count_this_turn
	c.oil_burn_mark = oil_burn_mark
	c.oil_frost_mark = oil_frost_mark
	c.oil_block_on_play = oil_block_on_play
	c.enhance_stacks = enhance_stacks
	c.stasis_locked = stasis_locked
	c.charge_current = charge_current
	return c
