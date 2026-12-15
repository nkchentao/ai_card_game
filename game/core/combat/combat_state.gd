class_name CombatState
extends RefCounted

## 单场战斗唯一权威状态容器（含铁甲/静默/故障机器人充能球/储君星星与君王之剑/亡灵契约师奥斯提与灾厄全量权威字段）。
enum Phase {
	NOT_STARTED,
	PLAYER_TURN,
	PENDING_HAND_CHOICE,
	ENEMY_TURN,
	VICTORY,
	DEFEAT
}

const MAX_HAND_SIZE: int = 10
const DEFAULT_HAND_DRAW: int = 5
const DEFAULT_ORB_SLOTS: int = 1
const MAX_ORB_SLOTS: int = 10
const MAX_RUNE_SLOTS: int = 7
const DEFAULT_SWORDBOX_SLOTS: int = 3
const MAX_SWORDBOX_SLOTS: int = 6

var phase: Phase = Phase.NOT_STARTED
var turn_number: int = 0
var max_energy: int = 3
var energy: int = 3
var base_turn_draw: int = DEFAULT_HAND_DRAW

var player: UnitState = null
var enemies: Array[UnitState] = []

var draw_pile: Array[CardInstance] = []
var hand: Array[CardInstance] = []
var discard_pile: Array[CardInstance] = []
var exhaust_pile: Array[CardInstance] = []
var active_powers: Array[CardDefinition] = []
var active_relics: Array[Dictionary] = []
var active_potions: Array[Dictionary] = []
var max_potion_slots: int = 3
var allowed_card_pools: Array[String] = []
var post_combat_relics_applied: bool = false
var encounter_tier: String = "normal" # "normal" | "elite" | "boss"
var relic_counters: Dictionary = {}
var hp_lost_this_turn_amount: int = 0
var took_damage_this_turn: bool = false
var took_damage_last_turn: bool = false
var extra_turn_queued: bool = false
var next_turn_relic_energy: int = 0
var next_turn_relic_draw: int = 0
var attacks_played_combat: int = 0
var skills_played_combat: int = 0
var exhaust_count_combat: int = 0
var pen_nib_double_ready: bool = false
var low_hp_relic_str_applied: int = 0

## === 故障机器人（Defect）：充能球系统 ===
var orb_ui_unlocked: bool = false
var orb_slots: int = 0
var orbs: Array[Dictionary] = [] # [{type: "lightning"|"frost"|"dark"|"plasma"|"glass", charge: int}]
var channeled_orbs_combat: int = 0
var lightning_channeled_combat: int = 0
var claw_bonus_combat: int = 0

## === 储君（Regent）：星星与铸造君王之剑系统 ===
var stars_ui_unlocked: bool = false
var stars: int = 0
var stars_gained_this_turn: int = 0
var stars_spent_this_turn: int = 0
var stars_spent_this_combat: int = 0
var sovereign_blade_bonus: int = 0
var forge_count_combat: int = 0
var cards_generated_combat: int = 0
var energy_spent_this_turn: int = 0
var energy_spent_orbit_acc: int = 0
var enemy_hits_this_turn: Dictionary = {} # enemy_id -> int
var free_plays_left_this_turn: int = 0
var retain_hand_this_turn: bool = false
var bonus_gold_at_end: int = 0
var next_turn_stars: int = 0
var next_turn_choose_draw: int = 0

## === 亡灵契约师（Necrobinder）：奥斯提骷髅手与灾厄/虚无系统 ===
var osty_summoned: bool = false # 严格按需显现：首次打出召唤牌后才置为 true 并在界面显现骷髅手！
var osty_hp: int = 0
var osty_max_hp: int = 0
var osty_attacked_this_turn: bool = false
var osty_attacks_this_turn: int = 0
var doom_applied_this_turn: bool = false
var ethereal_played_combat: int = 0
var any_death_combat: int = 0
var next_turn_summon: int = 0
var hang_multipliers: Dictionary = {} # enemy_id -> int (times doubled)

## 通用战斗统计计数器（供 ECA 条件/动态数值表达式直接引用）
var hp_loss_count_turn: int = 0
var hp_loss_count_combat: int = 0
var exhaust_count_turn: int = 0
var cards_played_this_turn: int = 0
var zero_cost_played_this_turn: int = 0
var attacks_played_this_turn: int = 0
var skills_played_this_turn: int = 0
var powers_played_this_turn: int = 0
var discards_this_turn: int = 0
var shivs_played_this_turn: int = 0
var cards_drawn_this_turn: int = 0
var cards_drawn_this_combat: int = 0
var status_drawn_this_turn: int = 0
var shuffles_this_combat: int = 0
var debts_taken_combat: int = 0
var alt_chain_this_turn: int = 0
var last_played_type: String = ""
var last_played_cost: int = 0
var last_played_was_edge: bool = false
var last_played_hand_index: int = -1
var feral_used_this_turn: bool = false
var first_card_block_used_this_turn: bool = false
var next_turn_pending_cards: Array[Dictionary] = [] # [{card_id, upgraded, count}]

## === 标准模式二 4 大原创角色核心机制状态 ===
var delayed_effects: Array[Dictionary] = [] # [{turns_left, kind, amount, target_id, is_echo}]
var unbroken_block_last_turn: int = 0
var last_non_power_played_id: String = ""
var last_non_power_played_upg: bool = false
var recent_played_costs: Array[int] = []
var poker_pairs_this_turn: int = 0
var poker_straights_this_turn: int = 0
var last_play_was_pair: bool = false
var last_play_was_straight: bool = false
var time_loop_used_this_turn: bool = false

## === Phase 18.0 《愚者》与六大经典角色 Mod 权威状态字段 ===
var max_arrows: int = 1
var arrows_available: int = 1
var arrows_ui_unlocked: bool = false
var melody_ui_unlocked: bool = false
var enemy_impaled_hit_counter: Dictionary = {} # enemy_id -> int (累计受击每满 3 次自动震落归还 1 支箭)
var arrows_dislodged_this_turn: int = 0
var arrows_dislodged_combat: int = 0

var ritual_consumed_combat: int = 0
var blood_stained_paid_combat: int = 0

var materials_consumed_this_turn: int = 0
var materials_consumed_combat: int = 0

var runes_ui_unlocked: bool = false
var runes: Array[Dictionary] = [] # [{type: "firestone"|"protectio"|"spiculum"|"industria"|"medicina", potency: int}]
var runes_broken_combat: int = 0

var gambler_ui_unlocked: bool = false
var suits_played_this_turn: Array[String] = [] # ["spade"|"heart"|"club"|"diamond"]
var flushed_suits_this_turn: Dictionary = {} # suit -> true
var royal_suits_triggered_turn: bool = false
var contracts: Array[Dictionary] = [] # [{cond, target_val, progress, reward_kind, reward_amt}]
var gold_spent_this_turn: int = 0
var gold_spent_combat: int = 0
var contracts_fulfilled_combat: int = 0

var foresight_count_this_turn: int = 0
var foresight_count_combat: int = 0
var foresight_discarded_this_turn: int = 0
var divine_scale_procs_this_turn: int = 0

var crust_consumed_combat: int = 0

## === Phase 19.0 标准模式二【剑匣剑尊 · 藏锋】剑匣权威状态字段 ===
var swordbox_ui_unlocked: bool = false
var max_swords: int = DEFAULT_SWORDBOX_SLOTS
var sheathed_swords: int = DEFAULT_SWORDBOX_SLOTS
var unsheathed_swords: int = 0
var swords_unsheathed_turn: int = 0
var swords_sheathed_turn: int = 0
var swords_shattered_turn: int = 0
var swords_shattered_combat: int = 0
var broken_blades_played_turn: int = 0
var resonance_draws_this_turn: int = 0

## 挂起的手牌选择上下文（通用：支持消耗 / 升级 / 弃牌 / 夜魇复制 / 赋予奇巧等交互）
var pending_hand_choice: Dictionary = {}


func reset_turn_counters() -> void:
	took_damage_last_turn = took_damage_this_turn
	took_damage_this_turn = false
	hp_lost_this_turn_amount = 0
	hp_loss_count_turn = 0
	exhaust_count_turn = 0
	cards_played_this_turn = 0
	zero_cost_played_this_turn = 0
	attacks_played_this_turn = 0
	skills_played_this_turn = 0
	powers_played_this_turn = 0
	discards_this_turn = 0
	shivs_played_this_turn = 0
	cards_drawn_this_turn = 0
	status_drawn_this_turn = 0
	alt_chain_this_turn = 0
	last_played_type = ""
	last_played_cost = 0
	last_played_was_edge = false
	last_played_hand_index = -1
	feral_used_this_turn = false
	first_card_block_used_this_turn = false
	recent_played_costs.clear()
	poker_pairs_this_turn = 0
	poker_straights_this_turn = 0
	last_play_was_pair = false
	last_play_was_straight = false
	time_loop_used_this_turn = false
	stars_gained_this_turn = 0
	stars_spent_this_turn = 0
	energy_spent_this_turn = 0
	enemy_hits_this_turn.clear()
	retain_hand_this_turn = false
	osty_attacked_this_turn = false
	osty_attacks_this_turn = 0
	doom_applied_this_turn = false
	arrows_dislodged_this_turn = 0
	materials_consumed_this_turn = 0
	gold_spent_this_turn = 0
	suits_played_this_turn.clear()
	flushed_suits_this_turn.clear()
	royal_suits_triggered_turn = false
	foresight_count_this_turn = 0
	foresight_discarded_this_turn = 0
	divine_scale_procs_this_turn = 0
	swords_unsheathed_turn = 0
	swords_sheathed_turn = 0
	swords_shattered_turn = 0
	broken_blades_played_turn = 0
	resonance_draws_this_turn = 0
	for pile in [draw_pile, hand, discard_pile, exhaust_pile]:
		for item in pile:
			var ci: CardInstance = item
			ci.played_count_this_turn = 0


func is_osty_alive() -> bool:
	return osty_summoned and osty_hp > 0


func get_total_intact_swords() -> int:
	return maxi(0, sheathed_swords) + maxi(0, unsheathed_swords)


func get_relic_effect_int(effect_key: String) -> int:
	var total: int = 0
	for relic in active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Variant = (relic as Dictionary).get("effects", {})
		if effs is Dictionary:
			total += int((effs as Dictionary).get(effect_key, 0))
	return total


func get_relic_effect_float(effect_key: String) -> float:
	var total: float = 0.0
	for relic in active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Variant = (relic as Dictionary).get("effects", {})
		if effs is Dictionary:
			total += float((effs as Dictionary).get(effect_key, 0.0))
	return total


func has_relic_effect_flag(effect_key: String) -> bool:
	for relic in active_relics:
		if not (relic is Dictionary):
			continue
		var effs: Variant = (relic as Dictionary).get("effects", {})
		if effs is Dictionary and bool((effs as Dictionary).get(effect_key, false)):
			return true
	return false


func get_unique_orb_types_count() -> int:
	var seen: Dictionary = {}
	for orb in orbs:
		var ot: String = str(orb.get("type", ""))
		if not ot.is_empty():
			seen[ot] = true
	return seen.size()


func has_orb_type(orb_type: String) -> bool:
	for orb in orbs:
		if str(orb.get("type", "")) == orb_type:
			return true
	return false


func get_active_melodies_count() -> int:
	if player == null:
		return 0
	var cnt: int = 0
	if player.get_status("melody_wah") > 0:
		cnt += 1
	if player.get_status("melody_cho") > 0:
		cnt += 1
	if player.get_status("melody_ki") > 0:
		cnt += 1
	return cnt


func count_materials(include_stock: bool = true) -> int:
	var cnt: int = 0
	for hc in hand:
		if hc.definition.id == "eng_material":
			cnt += 1
	if include_stock:
		for dc in discard_pile:
			if dc.definition.id == "eng_material":
				cnt += 1
		for drc in draw_pile:
			if drc.definition.id == "eng_material":
				cnt += 1
	return cnt


func get_primary_enemy() -> UnitState:
	for enemy in enemies:
		if enemy.is_targetable():
			return enemy
	for enemy in enemies:
		if enemy.is_still_in_fight():
			return enemy
	if not enemies.is_empty():
		return enemies[0]
	return null


func find_hand_card(card_uid: int) -> CardInstance:
	for c in hand:
		if c.uid == card_uid:
			return c
	return null


func find_discard_card(card_uid: int) -> CardInstance:
	for c in discard_pile:
		if c.uid == card_uid:
			return c
	return null


func find_draw_card(card_uid: int) -> CardInstance:
	for c in draw_pile:
		if c.uid == card_uid:
			return c
	return null


func find_card_in_source(source: String, card_uid: int) -> CardInstance:
	match source:
		"discard":
			return find_discard_card(card_uid)
		"draw":
			return find_draw_card(card_uid)
		_:
			return find_hand_card(card_uid)


func is_combat_over() -> bool:
	return phase == Phase.VICTORY or phase == Phase.DEFEAT


func clone() -> CombatState:
	var c := CombatState.new()
	c.phase = phase
	c.turn_number = turn_number
	c.max_energy = max_energy
	c.energy = energy
	c.base_turn_draw = base_turn_draw
	c.player = player.clone() if player != null else null
	for e in enemies:
		c.enemies.append(e.clone())
	for ci in draw_pile:
		c.draw_pile.append(ci.clone())
	for ci in hand:
		c.hand.append(ci.clone())
	for ci in discard_pile:
		c.discard_pile.append(ci.clone())
	for ci in exhaust_pile:
		c.exhaust_pile.append(ci.clone())
	c.active_powers = active_powers.duplicate()
	for r in active_relics:
		c.active_relics.append(r.duplicate(true))
	for pot in active_potions:
		c.active_potions.append(pot.duplicate(true))
	c.max_potion_slots = max_potion_slots
	c.allowed_card_pools = allowed_card_pools.duplicate()
	c.post_combat_relics_applied = post_combat_relics_applied
	c.encounter_tier = encounter_tier
	c.relic_counters = relic_counters.duplicate(true)
	c.hp_lost_this_turn_amount = hp_lost_this_turn_amount
	c.took_damage_this_turn = took_damage_this_turn
	c.took_damage_last_turn = took_damage_last_turn
	c.extra_turn_queued = extra_turn_queued
	c.next_turn_relic_energy = next_turn_relic_energy
	c.next_turn_relic_draw = next_turn_relic_draw
	c.attacks_played_combat = attacks_played_combat
	c.skills_played_combat = skills_played_combat
	c.exhaust_count_combat = exhaust_count_combat
	c.pen_nib_double_ready = pen_nib_double_ready
	c.low_hp_relic_str_applied = low_hp_relic_str_applied
	c.orb_ui_unlocked = orb_ui_unlocked
	c.orb_slots = orb_slots
	for o in orbs:
		c.orbs.append(o.duplicate(true))
	c.channeled_orbs_combat = channeled_orbs_combat
	c.lightning_channeled_combat = lightning_channeled_combat
	c.claw_bonus_combat = claw_bonus_combat
	c.stars_ui_unlocked = stars_ui_unlocked
	c.stars = stars
	c.stars_gained_this_turn = stars_gained_this_turn
	c.stars_spent_this_turn = stars_spent_this_turn
	c.stars_spent_this_combat = stars_spent_this_combat
	c.sovereign_blade_bonus = sovereign_blade_bonus
	c.forge_count_combat = forge_count_combat
	c.cards_generated_combat = cards_generated_combat
	c.energy_spent_this_turn = energy_spent_this_turn
	c.energy_spent_orbit_acc = energy_spent_orbit_acc
	c.enemy_hits_this_turn = enemy_hits_this_turn.duplicate(true)
	c.free_plays_left_this_turn = free_plays_left_this_turn
	c.retain_hand_this_turn = retain_hand_this_turn
	c.bonus_gold_at_end = bonus_gold_at_end
	c.next_turn_stars = next_turn_stars
	c.next_turn_choose_draw = next_turn_choose_draw
	c.osty_summoned = osty_summoned
	c.osty_hp = osty_hp
	c.osty_max_hp = osty_max_hp
	c.osty_attacked_this_turn = osty_attacked_this_turn
	c.osty_attacks_this_turn = osty_attacks_this_turn
	c.doom_applied_this_turn = doom_applied_this_turn
	c.ethereal_played_combat = ethereal_played_combat
	c.any_death_combat = any_death_combat
	c.next_turn_summon = next_turn_summon
	c.hang_multipliers = hang_multipliers.duplicate(true)
	c.hp_loss_count_turn = hp_loss_count_turn
	c.hp_loss_count_combat = hp_loss_count_combat
	c.exhaust_count_turn = exhaust_count_turn
	c.cards_played_this_turn = cards_played_this_turn
	c.zero_cost_played_this_turn = zero_cost_played_this_turn
	c.attacks_played_this_turn = attacks_played_this_turn
	c.skills_played_this_turn = skills_played_this_turn
	c.powers_played_this_turn = powers_played_this_turn
	c.discards_this_turn = discards_this_turn
	c.shivs_played_this_turn = shivs_played_this_turn
	c.cards_drawn_this_turn = cards_drawn_this_turn
	c.cards_drawn_this_combat = cards_drawn_this_combat
	c.status_drawn_this_turn = status_drawn_this_turn
	c.shuffles_this_combat = shuffles_this_combat
	c.debts_taken_combat = debts_taken_combat
	c.alt_chain_this_turn = alt_chain_this_turn
	c.last_played_type = last_played_type
	c.last_played_cost = last_played_cost
	c.last_played_was_edge = last_played_was_edge
	c.last_played_hand_index = last_played_hand_index
	c.feral_used_this_turn = feral_used_this_turn
	c.first_card_block_used_this_turn = first_card_block_used_this_turn
	for pc in next_turn_pending_cards:
		c.next_turn_pending_cards.append(pc.duplicate(true))
	for de in delayed_effects:
		c.delayed_effects.append(de.duplicate(true))
	c.unbroken_block_last_turn = unbroken_block_last_turn
	c.last_non_power_played_id = last_non_power_played_id
	c.last_non_power_played_upg = last_non_power_played_upg
	c.recent_played_costs = recent_played_costs.duplicate()
	c.poker_pairs_this_turn = poker_pairs_this_turn
	c.poker_straights_this_turn = poker_straights_this_turn
	c.last_play_was_pair = last_play_was_pair
	c.last_play_was_straight = last_play_was_straight
	c.time_loop_used_this_turn = time_loop_used_this_turn
	c.max_arrows = max_arrows
	c.arrows_available = arrows_available
	c.arrows_ui_unlocked = arrows_ui_unlocked
	c.melody_ui_unlocked = melody_ui_unlocked
	c.enemy_impaled_hit_counter = enemy_impaled_hit_counter.duplicate(true)
	c.arrows_dislodged_this_turn = arrows_dislodged_this_turn
	c.arrows_dislodged_combat = arrows_dislodged_combat
	c.ritual_consumed_combat = ritual_consumed_combat
	c.blood_stained_paid_combat = blood_stained_paid_combat
	c.materials_consumed_this_turn = materials_consumed_this_turn
	c.materials_consumed_combat = materials_consumed_combat
	c.runes_ui_unlocked = runes_ui_unlocked
	for rn in runes:
		c.runes.append(rn.duplicate(true))
	c.runes_broken_combat = runes_broken_combat
	c.gambler_ui_unlocked = gambler_ui_unlocked
	c.suits_played_this_turn = suits_played_this_turn.duplicate()
	c.flushed_suits_this_turn = flushed_suits_this_turn.duplicate(true)
	c.royal_suits_triggered_turn = royal_suits_triggered_turn
	for ct in contracts:
		c.contracts.append(ct.duplicate(true))
	c.gold_spent_this_turn = gold_spent_this_turn
	c.gold_spent_combat = gold_spent_combat
	c.contracts_fulfilled_combat = contracts_fulfilled_combat
	c.foresight_count_this_turn = foresight_count_this_turn
	c.foresight_count_combat = foresight_count_combat
	c.foresight_discarded_this_turn = foresight_discarded_this_turn
	c.divine_scale_procs_this_turn = divine_scale_procs_this_turn
	c.crust_consumed_combat = crust_consumed_combat
	c.swordbox_ui_unlocked = swordbox_ui_unlocked
	c.max_swords = max_swords
	c.sheathed_swords = sheathed_swords
	c.unsheathed_swords = unsheathed_swords
	c.swords_unsheathed_turn = swords_unsheathed_turn
	c.swords_sheathed_turn = swords_sheathed_turn
	c.swords_shattered_turn = swords_shattered_turn
	c.swords_shattered_combat = swords_shattered_combat
	c.broken_blades_played_turn = broken_blades_played_turn
	c.resonance_draws_this_turn = resonance_draws_this_turn
	c.pending_hand_choice = pending_hand_choice.duplicate(true)
	return c
