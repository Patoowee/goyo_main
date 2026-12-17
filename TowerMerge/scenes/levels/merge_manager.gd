class_name MergeManager
extends Node

const CELL_HALF := Vector2(32, 32)   # half of the 64x64 cell

@export var grid_cells: Node
@export var placement: PlacementManager

var _drag_cell: GridCell = null
var _ghost: ColorRect

func _ready() -> void:
	assert(grid_cells != null and placement != null, "Assign GridCells and Placement")
	_ghost = ColorRect.new()
	_ghost.size = Vector2(32, 32)
	_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ghost.z_index = 100
	_ghost.visible = false
	add_child(_ghost)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_begin_drag()
	elif _drag_cell != null and event.is_action_pressed("ui_cancel"):
		_stop_drag()

func _process(_delta: float) -> void:
	if _drag_cell == null:
		return
	# Polling the button means a release over the HUD can't leave a stuck drag
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_finish_drag()
		return
	var mouse := _mouse_world()
	_ghost.global_position = mouse - _ghost.size * 0.5
	_ghost.color = Color(0.3, 1.0, 0.3, 0.7) if _can_merge(_drag_cell, _cell_at(mouse)) \
		else Color(1, 1, 1, 0.5)

func _mouse_world() -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_mouse_position()

# ---- Drag ----

func _begin_drag() -> void:
	if _game_ended() or placement.is_placing():
		return
	var cell := _cell_at(_mouse_world())
	# Only start a drag from a unit that has something to merge into
	if cell == null or not cell.occupied or not is_instance_valid(cell.unit):
		return
	if cell.unit.data.merge_result == null:
		return
	_drag_cell = cell
	_ghost.visible = true

func _finish_drag() -> void:
	var target := _cell_at(_mouse_world())
	if _can_merge(_drag_cell, target):
		_merge(_drag_cell, target)
	_stop_drag()

func _stop_drag() -> void:
	_drag_cell = null
	_ghost.visible = false

# ---- Rules: change merge behavior here ----

func _can_merge(from: GridCell, to: GridCell) -> bool:
	if _game_ended() or from == null or to == null or from == to:
		return false
	if not from.occupied or not to.occupied:
		return false
	if not is_instance_valid(from.unit) or not is_instance_valid(to.unit):
		return false
	var d: UnitData = from.unit.data
	return d.merge_result != null \
		and d == to.unit.data \
		and d.merge_result.placement_zone == to.zone

func _merge(from: GridCell, to: GridCell) -> void:
	var result_data: UnitData = to.unit.data.merge_result
	var old_a: Unit = from.unit
	var old_b: Unit = to.unit
	from.vacate()
	to.vacate()
	old_a.queue_free()
	old_b.queue_free()
	var merged := placement.spawn_unit(result_data, to)
	merged.modulate = Color(3, 3, 3)
	merged.create_tween().tween_property(merged, "modulate", result_data.tint, 0.3)
	EventBus.unit_merged.emit(merged)

# ---- Helpers ----

func _cell_at(pos: Vector2) -> GridCell:
	for child in grid_cells.get_children():
		var cell := child as GridCell
		if cell and Rect2(cell.global_position - CELL_HALF, CELL_HALF * 2.0).has_point(pos):
			return cell
	return null

func _game_ended() -> bool:
	return GameManager.state == Enums.GameState.VICTORY or GameManager.state == Enums.GameState.DEFEAT
