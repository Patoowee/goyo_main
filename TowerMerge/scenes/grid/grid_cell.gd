class_name GridCell
extends Area2D

signal clicked(cell: GridCell)
signal right_clicked(cell: GridCell)

@export var zone: Enums.PlacementZone = Enums.PlacementZone.OFF_PATH

const COLOR_NORMAL := Color(1, 1, 1, 0.12)
const COLOR_NORMAL_PATH := Color(1.0, 0.6, 0.1, 0.25)
const COLOR_HOVER_FREE := Color(0.3, 1.0, 0.3, 0.45)
const COLOR_HOVER_BLOCKED := Color(1.0, 0.3, 0.3, 0.45)
const COLOR_OCCUPIED := Color(1, 1, 1, 0.0)

var occupied: bool = false
var unit: Unit = null
var _hovered: bool = false

@onready var visual: ColorRect = $Visual

func _ready() -> void:
	input_pickable = true
	mouse_entered.connect(func(): _set_hovered(true))
	mouse_exited.connect(func(): _set_hovered(false))
	_refresh()

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit(self)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			right_clicked.emit(self)

func occupy(new_unit: Unit) -> void:
	occupied = true
	unit = new_unit
	_refresh()

func vacate() -> void:
	occupied = false
	unit = null
	_refresh()

## Only vacates if this unit is still the cell's current unit.
func release_unit(u: Object) -> void:
	if unit == u:
		vacate()

func _set_hovered(value: bool) -> void:
	_hovered = value
	_refresh()

func _refresh() -> void:
	if _hovered:
		visual.color = COLOR_HOVER_BLOCKED if occupied else COLOR_HOVER_FREE
	elif occupied:
		visual.color = COLOR_OCCUPIED
	else:
		visual.color = COLOR_NORMAL_PATH if zone == Enums.PlacementZone.ON_PATH else COLOR_NORMAL
