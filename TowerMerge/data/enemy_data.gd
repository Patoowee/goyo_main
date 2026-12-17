class_name EnemyData
extends Resource

@export var display_name: String = "Enemy"
@export var max_hp: int = 50
@export var speed: float = 60.0
@export var damage: int = 1                 # damage dealt to the base on arrival
@export var reward: int = 10                # gold on kill
@export var attack_damage: int = 5          # damage dealt to a blocker
@export var attack_interval: float = 1.0    # seconds between hits on a blocker
@export var tint: Color = Color.WHITE        # sprite colour per enemy type
