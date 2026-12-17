class_name Unit
extends Node2D

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectiles/projectile.tscn")

@export var data: UnitData
@export var priority: Enums.TargetPriority = Enums.TargetPriority.FIRST

@onready var range_area: Area2D = $RangeArea
@onready var attack_timer: Timer = $AttackTimer

var hp: int = 0                       # only meaningful for blockers
var _in_range: Array[Enemy] = []
var _blocked: Array[Enemy] = []

func _ready() -> void:
	assert(data != null, "Unit needs UnitData assigned")
	modulate = data.tint

	# Unique shape per instance so towers with different ranges don't share one
	var circle := CircleShape2D.new()
	circle.radius = data.attack_range
	$RangeArea/CollisionShape2D.shape = circle

	range_area.area_entered.connect(_on_area_entered)
	range_area.area_exited.connect(_on_area_exited)

	attack_timer.wait_time = data.attack_interval
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	attack_timer.start()

	_setup_blocker()

	# Pop-in
	scale = Vector2(0.3, 0.3)
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.15) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func is_blocker() -> bool:
	return data.placement_zone == Enums.PlacementZone.ON_PATH

func _setup_blocker() -> void:
	if not is_blocker():
		# Off-path units have no HP and can't be hit: remove the parts they don't use
		$BlockArea.queue_free()
		$HPBar.queue_free()
		return
	hp = data.blocker_hp
	$HPBar.max_value = data.blocker_hp
	$HPBar.value = hp

# ---- Blocking ----

## Called by an enemy that touches this unit. Returns true if it is now held.
func try_block(enemy: Enemy) -> bool:
	if not is_blocker() or _blocked.size() >= data.max_blocked:
		return false
	if not _blocked.has(enemy):
		_blocked.append(enemy)
	return true

func release(enemy: Enemy) -> void:
	_blocked.erase(enemy)

func take_damage(amount: int) -> void:
	if not is_blocker() or hp <= 0:
		return
	hp = maxi(hp - amount, 0)
	$HPBar.value = hp
	if hp == 0:
		_destroy()

func _destroy() -> void:
	_blocked.clear()
	EventBus.unit_destroyed.emit(self)
	queue_free()

# ---- Targeting / shooting ----

func _on_area_entered(area: Area2D) -> void:
	var enemy := area.get_parent() as Enemy
	if enemy and not _in_range.has(enemy):
		_in_range.append(enemy)

func _on_area_exited(area: Area2D) -> void:
	var enemy := area.get_parent() as Enemy
	if enemy:
		_in_range.erase(enemy)

func _on_attack_timer_timeout() -> void:
	if data.damage <= 0:
		return
	var target := _pick_target()
	if target:
		_shoot(target)

func _pick_target() -> Enemy:
	var best: Enemy = null
	var best_score: float = -INF
	for enemy in _in_range:
		if not is_instance_valid(enemy) or enemy.is_dead:
			continue
		var score: float
		match priority:
			Enums.TargetPriority.FIRST:
				score = enemy.progress
			Enums.TargetPriority.STRONGEST:
				score = enemy.hp
			Enums.TargetPriority.CLOSEST:
				score = -global_position.distance_to(enemy.global_position)
		if score > best_score:
			best_score = score
			best = enemy
	return best

func _shoot(target: Enemy) -> void:
	var proj := Pool.acquire(PROJECTILE_SCENE, get_tree().current_scene) as Projectile
	proj.launch(global_position, target, data.damage)
	EventBus.unit_fired.emit(self)
