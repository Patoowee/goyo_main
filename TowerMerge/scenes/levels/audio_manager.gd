class_name AudioManager
extends Node

@export var shoot: AudioStream
@export var place: AudioStream
@export var merge: AudioStream
@export var sell: AudioStream
@export var enemy_killed: AudioStream
@export var base_hit: AudioStream
@export var wave_start: AudioStream
@export var victory: AudioStream
@export var defeat: AudioStream

const VOICES := 8
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # so end-screen jingles play while paused
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

	EventBus.unit_fired.connect(func(_u): play(shoot, -10.0))
	EventBus.unit_placed.connect(func(_u): play(place))
	EventBus.unit_merged.connect(func(_u): play(merge))
	EventBus.unit_sold.connect(func(_u): play(sell))
	EventBus.enemy_killed.connect(func(_e, _r): play(enemy_killed, -4.0))
	EventBus.base_damaged.connect(func(_d, _hp): play(base_hit))
	EventBus.game_state_changed.connect(_on_state_changed)

func _on_state_changed(state: Enums.GameState) -> void:
	match state:
		Enums.GameState.WAVE: play(wave_start)
		Enums.GameState.VICTORY: play(victory)
		Enums.GameState.DEFEAT: play(defeat)

func play(stream: AudioStream, volume_db: float = 0.0, pitch_jitter: float = 0.06) -> void:
	if stream == null:
		return   # unassigned sounds are silently skipped
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()
