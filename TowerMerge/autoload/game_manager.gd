extends Node

var state: Enums.GameState = Enums.GameState.PREP

func _ready() -> void:
	EventBus.start_wave_requested.connect(_on_start_wave_requested)
	EventBus.wave_cleared.connect(_on_wave_cleared)
	EventBus.base_destroyed.connect(_on_base_destroyed)

func change_state(new_state: Enums.GameState) -> void:
	if new_state == state:
		return
	state = new_state
	# Freeze the world on the end screens (the end screen runs while paused)
	get_tree().paused = (state == Enums.GameState.VICTORY or state == Enums.GameState.DEFEAT)
	EventBus.game_state_changed.emit(state)

func restart() -> void:
	get_tree().paused = false
	state = Enums.GameState.PREP   # set directly: the reloaded scene reads this in _ready
	get_tree().reload_current_scene()

func _on_start_wave_requested() -> void:
	if state == Enums.GameState.PREP:
		change_state(Enums.GameState.WAVE)

func _on_wave_cleared(current: int, total: int) -> void:
	if state != Enums.GameState.WAVE:
		return
	change_state(Enums.GameState.VICTORY if current >= total else Enums.GameState.PREP)

func _on_base_destroyed() -> void:
	if state == Enums.GameState.WAVE or state == Enums.GameState.PREP:
		change_state(Enums.GameState.DEFEAT)
