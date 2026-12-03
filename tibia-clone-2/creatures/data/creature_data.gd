class_name CreatureData
extends Resource

@export var id: int = 0
@export var key: StringName
@export var display_name: String = ""

@export var sprite_frames: SpriteFrames
@export var visual_offset: Vector2 = Vector2(-8, -8)

@export var max_health: int = 100
@export var attack: int = 10
@export var defense: int = 0
@export var experience: int = 0

@export var tiles_per_second: float = 4.0
@export var can_move_diagonal: bool = true

@export var hostile: bool = true
@export var aggro_range: int = 5
@export var chase_range: int = 8
@export var return_range: int = 12

@export var global_attack_cooldown: float = 0.8
@export var attack_delay_min: float = 0.15
@export var attack_delay_max: float = 0.45

@export var attacks: Array[CreatureAttackData] = []
@export var loot_table: Array[LootEntry] = []
