class_name EconomyManager
extends Node

@export var starting_gold: int = 100

var gold: int = 0

func _ready() -> void:
	gold = starting_gold
	EventBus.enemy_killed.connect(_on_enemy_killed)
	# Deferred so the HUD/cards have connected no matter what order nodes become ready
	EventBus.gold_changed.emit.call_deferred(gold)

func can_afford(cost: int) -> bool:
	return gold >= cost

## Returns true if the purchase went through.
func spend(cost: int) -> bool:
	if not can_afford(cost):
		return false
	gold -= cost
	EventBus.gold_changed.emit(gold)
	return true

func add(amount: int) -> void:
	gold += amount
	EventBus.gold_changed.emit(gold)

func _on_enemy_killed(_enemy: Node, reward: int) -> void:
	add(reward)
