extends CanvasLayer

@onready var wave_label: Label = $TopBar/WaveLabel
@onready var hp_label: Label = $TopBar/HPLabel
@onready var gold_label: Label = $TopBar/GoldLabel
@onready var start_button: Button = $StartButton

func _ready() -> void:
	EventBus.wave_changed.connect(_on_wave_changed)
	EventBus.base_hp_changed.connect(func(hp: int): hp_label.text = "Base HP: %d" % hp)
	EventBus.gold_changed.connect(func(g: int): gold_label.text = "Gold: %d" % g)
	EventBus.game_state_changed.connect(_on_state_changed)
	start_button.pressed.connect(func(): EventBus.start_wave_requested.emit())
	_on_state_changed(GameManager.state)

func _on_wave_changed(current: int, total: int) -> void:
	wave_label.text = "Wave: %d / %d" % [current, total]

func _on_state_changed(state: Enums.GameState) -> void:
	start_button.visible = (state == Enums.GameState.PREP)
