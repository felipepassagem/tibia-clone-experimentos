class_name CreatureAttackData
extends Resource

@export var key: StringName
@export var display_name: String = ""

@export var damage: int = 10
@export var range_tiles: int = 1

@export var cooldown: float = 2.0
@export var cast_time: float = 0.4
@export var recovery_time: float = 0.3

@export var weight: float = 1.0
@export var requires_line_of_sight: bool = true
