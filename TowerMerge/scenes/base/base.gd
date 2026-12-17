class_name Base
extends Node2D

@export var max_hp: int = 20

var hp: int
var _destroyed: bool = false

func _ready() -> void:
	hp = max_hp
	EventBus.enemy_reached_base.connect(_on_enemy_reached_base)
	EventBus.base_hp_changed.emit.call_deferred(hp)

func _on_enemy_reached_base(_enemy: Node, damage: int) -> void:
	if _destroyed:
		return
	hp = maxi(hp - damage, 0)
	EventBus.base_damaged.emit(damage, hp)
	EventBus.base_hp_changed.emit(hp)
	if hp == 0:
		_destroyed = true
		EventBus.base_destroyed.emit()
