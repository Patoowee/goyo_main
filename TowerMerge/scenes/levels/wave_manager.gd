class_name WaveManager
extends Node

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/enemy.tscn")

@export var path: Path2D
@export var waves: Array[WaveData] = []

var _wave_index: int = 0     # how many waves have been started
var _alive: int = 0          # enemies spawned and not yet dead / arrived
var _spawning: bool = false

func _ready() -> void:
	assert(path != null and not waves.is_empty(), "Assign EnemyPath and at least one WaveData")
	EventBus.game_state_changed.connect(_on_state_changed)
	EventBus.enemy_killed.connect(_on_enemy_gone)
	EventBus.enemy_reached_base.connect(_on_enemy_gone)
	EventBus.wave_changed.emit.call_deferred(_wave_index, waves.size())

func _on_state_changed(new_state: Enums.GameState) -> void:
	if new_state == Enums.GameState.WAVE:
		_start_next_wave()

func _start_next_wave() -> void:
	if _wave_index >= waves.size():
		return
	var wave: WaveData = waves[_wave_index]
	_wave_index += 1
	_spawning = true
	EventBus.wave_changed.emit(_wave_index, waves.size())
	await _spawn_wave(wave)
	_spawning = false
	_check_cleared()

func _spawn_wave(wave: WaveData) -> void:
	for group in wave.groups:
		if not await _wait(group.delay_before):
			return
		for i in group.count:
			if i > 0 and not await _wait(group.spawn_interval):
				return
			_spawn_enemy(group.enemy_data)

## Waits, then returns false if the wave was aborted (e.g. defeat) in the meantime.
func _wait(seconds: float) -> bool:
	if seconds > 0.0:
		# process_always = false so the timer respects get_tree().paused
		await get_tree().create_timer(seconds, false).timeout
	return GameManager.state == Enums.GameState.WAVE

func _spawn_enemy(data: EnemyData) -> void:
	var enemy: Enemy = ENEMY_SCENE.instantiate()
	enemy.data = data               # before add_child
	path.add_child(enemy)
	_alive += 1
	EventBus.enemy_spawned.emit(enemy)

# Connected to both enemy_killed and enemy_reached_base (same signature shape)
func _on_enemy_gone(_enemy: Node, _value: int) -> void:
	_alive -= 1
	# Deferred so base_destroyed (same frame) is processed first and wins over a "clear"
	_check_cleared.call_deferred()

func _check_cleared() -> void:
	if _spawning or _alive > 0 or GameManager.state != Enums.GameState.WAVE:
		return
	EventBus.wave_cleared.emit(_wave_index, waves.size())
