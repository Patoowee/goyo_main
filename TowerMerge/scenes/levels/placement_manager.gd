class_name PlacementManager
extends Node

const UNIT_SCENE: PackedScene = preload("res://scenes/units/unit.tscn")

@export var grid_cells: Node
@export var units_parent: Node
@export var economy: EconomyManager

var _selected: UnitData = null
var _cancel_frame: int = -1   # frame in which a right-click already cancelled a selection

func _ready() -> void:
	assert(grid_cells != null and units_parent != null and economy != null, "Assign GridCells, Units and Economy")
	EventBus.unit_card_selected.connect(func(d: UnitData): _selected = d)
	EventBus.unit_card_deselected.connect(func(): _selected = null)
	for child in grid_cells.get_children():
		if child is GridCell:
			child.clicked.connect(_on_cell_clicked)
			child.right_clicked.connect(_on_cell_right_clicked)

func is_placing() -> bool:
	return _selected != null

func spawn_unit(data: UnitData, cell: GridCell) -> Unit:
	var unit: Unit = UNIT_SCENE.instantiate()
	unit.data = data               # before add_child
	units_parent.add_child(unit)
	unit.global_position = cell.global_position
	cell.occupy(unit)
	unit.tree_exited.connect(cell.release_unit.bind(unit))
	return unit

func _on_cell_clicked(cell: GridCell) -> void:
	if _game_ended() or _selected == null or cell.occupied:
		return
	if cell.zone != _selected.placement_zone:
		return
	if not economy.spend(_selected.cost):
		return
	var unit := spawn_unit(_selected, cell)
	EventBus.unit_placed.emit(unit)
	# Keep the card active for repeat placement; drop it when we can't afford another
	if not economy.can_afford(_selected.cost):
		EventBus.unit_card_deselected.emit()

func _on_cell_right_clicked(cell: GridCell) -> void:
	# The same right-click that cancelled a selection must not also sell a unit
	if _game_ended() or _cancel_frame == Engine.get_process_frames():
		return
	if _selected != null:
		EventBus.unit_card_deselected.emit()
		return
	if not cell.occupied or not is_instance_valid(cell.unit):
		return
	var unit := cell.unit
	economy.add(roundi(unit.data.cost * 0.5))
	cell.vacate()
	EventBus.unit_sold.emit(unit)
	unit.queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if _selected == null:
		return
	var cancel: bool = event.is_action_pressed("ui_cancel") \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT)
	if cancel:
		_cancel_frame = Engine.get_process_frames()
		EventBus.unit_card_deselected.emit()

func _game_ended() -> bool:
	return GameManager.state == Enums.GameState.VICTORY or GameManager.state == Enums.GameState.DEFEAT
