extends Node2D

# Draws a visible road along the Path2D (the Path2D itself is invisible in-game)
func _ready() -> void:
	$PathLine.points = $EnemyPath.curve.get_baked_points()
