extends CanvasLayer

const CARD_SCENE: PackedScene = preload("res://scenes/ui/unit_card.tscn")

@export var available_units: Array[UnitData] = []

@onready var cards: HBoxContainer = $Panel/Margin/Cards

var _current: UnitData = null

func _ready() -> void:
	EventBus.unit_card_selected.connect(func(d: UnitData): _current = d)
	EventBus.unit_card_deselected.connect(func(): _current = null)
	for d in available_units:
		var card: UnitCard = CARD_SCENE.instantiate()
		card.setup(d)
		card.card_pressed.connect(_on_card_pressed)
		cards.add_child(card)

func _on_card_pressed(data: UnitData) -> void:
	if _current == data:
		EventBus.unit_card_deselected.emit()   # clicking the active card cancels
	else:
		EventBus.unit_card_selected.emit(data)
