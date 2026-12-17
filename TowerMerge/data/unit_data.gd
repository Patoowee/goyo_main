class_name UnitData
extends Resource

@export var display_name: String = "Unit"
@export var damage: int = 10
@export var attack_range: float = 150.0
@export var attack_interval: float = 1.0
@export var cost: int = 50
@export var placement_zone: Enums.PlacementZone = Enums.PlacementZone.OFF_PATH
@export var merge_result: UnitData          # null = this unit can't merge
@export var tint: Color = Color.WHITE       # visual difference between levels
@export var icon: Texture2D                 # optional; card shows text only if empty

@export_group("Blocker (ON_PATH only)")
@export var blocker_hp: int = 100
@export var max_blocked: int = 2            # how many enemies it can hold at once
