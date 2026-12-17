class_name Projectile
extends Node2D

@export var speed: float = 400.0

var target: Enemy
var damage: int = 0
var _active: bool = false

func launch(from: Vector2, new_target: Enemy, new_damage: int) -> void:
	global_position = from
	target = new_target
	damage = new_damage
	_active = true

func _process(delta: float) -> void:
	if not _active:
		return
	if not is_instance_valid(target) or target.is_dead:
		_recycle()
		return
	var to_target: Vector2 = target.global_position - global_position
	var step: float = speed * delta
	if to_target.length() <= step:
		target.take_damage(damage)
		_recycle()
	else:
		global_position += to_target.normalized() * step

func _recycle() -> void:
	_active = false
	target = null
	Pool.release(self)
