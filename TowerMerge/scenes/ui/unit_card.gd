class_name UnitCard
extends Button

signal card_pressed(data: UnitData)

var data: UnitData

## Call before add_child.
func setup(d: UnitData) -> void:
	data = d
	text = "%s\n%d g" % [d.display_name, d.cost]
	if d.icon != null:
		icon = d.icon
		expand_icon = true
	pressed.connect(func(): card_pressed.emit(data))

func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	EventBus.gold_changed.connect(func(g: int): disabled = g < data.cost)
	EventBus.unit_card_selected.connect(func(d: UnitData): _set_selected(d == data))
	EventBus.unit_card_deselected.connect(func(): _set_selected(false))

func _set_selected(value: bool) -> void:
	modulate = Color(1.0, 1.0, 0.4) if value else Color.WHITE
