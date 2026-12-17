class_name Enemy
extends PathFollow2D

@export var data: EnemyData

var hp: int
var is_dead: bool = false
var blocker: Unit = null
var _finished: bool = false
var _attack_cooldown: float = 0.0

func _ready() -> void:
	assert(data != null, "Enemy needs EnemyData assigned before entering the tree")
	loop = false
	rotates = false
	hp = data.max_hp
	$Body.self_modulate = data.tint
	add_to_group("enemies")
	$Hitbox.area_entered.connect(_on_hitbox_area_entered)

func _process(delta: float) -> void:
	if _finished or is_dead:
		return

	# Our blocker was destroyed / sold / merged away: look for another one we're touching
	if blocker != null and (not is_instance_valid(blocker) or blocker.is_queued_for_deletion()):
		blocker = null
		_find_new_blocker()

	# Blocked: fight the blocker instead of walking
	if blocker != null:
		_attack_cooldown -= delta
		if _attack_cooldown <= 0.0:
			_attack_cooldown = data.attack_interval
			blocker.take_damage(data.attack_damage)
		return

	progress += data.speed * delta
	if progress_ratio >= 1.0:
		_reach_base()

func _find_new_blocker() -> void:
	for area in $Hitbox.get_overlapping_areas():
		var unit := area.get_parent() as Unit
		if unit and not unit.is_queued_for_deletion() and unit.try_block(self):
			blocker = unit
			_attack_cooldown = 0.0
			return

func _on_hitbox_area_entered(area: Area2D) -> void:
	if blocker != null or is_dead:
		return
	var unit := area.get_parent() as Unit
	if unit and unit.try_block(self):
		blocker = unit
		_attack_cooldown = 0.0   # first hit lands right away

func take_damage(amount: int) -> void:
	if is_dead or _finished:
		return
	hp -= amount
	if hp <= 0:
		_die()
	else:
		_flash()

func _flash() -> void:
	modulate = Color(1.8, 1.8, 1.8)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.1)

func _die() -> void:
	is_dead = true
	if is_instance_valid(blocker):
		blocker.release(self)
	EventBus.enemy_killed.emit(self, data.reward)
	$Hitbox.set_deferred("monitorable", false)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.2)
	t.tween_callback(queue_free)

func _reach_base() -> void:
	_finished = true
	EventBus.enemy_reached_base.emit(self, data.damage)
	queue_free()
