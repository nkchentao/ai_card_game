class_name CombatState
extends RefCounted

## 单场战斗唯一权威状态容器（Single Source of Truth）。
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

var player: UnitState = null
var enemies: Array[UnitState] = []

var draw_pile: Array[CardInstance] = []
var hand: Array[CardInstance] = []
var discard_pile: Array[CardInstance] = []
var exhaust_pile: Array[CardInstance] = []
var active_powers: Array[CardDefinition] = []

## 挂起的手牌选择上下文（例如燃烧契约需要玩家点选 1 张手牌消耗）
var pending_hand_choice: Dictionary = {}


func get_primary_enemy() -> UnitState:
	for enemy in enemies:
		if enemy.is_alive():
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
