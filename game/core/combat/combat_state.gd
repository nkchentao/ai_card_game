class_name CombatState
extends RefCounted

## 单场战斗唯一权威状态容器（含本回合与本场通用统计计数器，供 ECA 条件与数值层查询）。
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

## 通用战斗统计计数器（供 ECA 条件/动态数值表达式直接引用）
var hp_loss_count_turn: int = 0
var hp_loss_count_combat: int = 0
var exhaust_count_turn: int = 0
var cards_played_this_turn: int = 0
var attacks_played_this_turn: int = 0
var skills_played_this_turn: int = 0
var discards_this_turn: int = 0
var shivs_played_this_turn: int = 0
var cards_drawn_this_combat: int = 0
var first_card_block_used_this_turn: bool = false
var next_turn_pending_cards: Array[Dictionary] = [] # [{card_id, upgraded, count}]

## 挂起的手牌选择上下文（通用：支持消耗 / 升级 / 弃牌 / 夜魇复制 / 赋予奇巧等交互）
var pending_hand_choice: Dictionary = {}


func reset_turn_counters() -> void:
	hp_loss_count_turn = 0
	exhaust_count_turn = 0
	cards_played_this_turn = 0
	attacks_played_this_turn = 0
	skills_played_this_turn = 0
	discards_this_turn = 0
	shivs_played_this_turn = 0
	first_card_block_used_this_turn = false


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


func is_combat_over() -> bool:
	return phase == Phase.VICTORY or phase == Phase.DEFEAT
