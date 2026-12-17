extends CanvasLayer

@onready var title_label: Label = $Center/VBox/TitleLabel
@onready var restart_button: Button = $Center/VBox/RestartButton

func _ready() -> void:
	visible = false
	EventBus.game_state_changed.connect(_on_state_changed)
	restart_button.pressed.connect(GameManager.restart)

func _on_state_changed(state: Enums.GameState) -> void:
	match state:
		Enums.GameState.VICTORY:
			title_label.text = "Victory!"
			visible = true
		Enums.GameState.DEFEAT:
			title_label.text = "Defeat"
			visible = true
