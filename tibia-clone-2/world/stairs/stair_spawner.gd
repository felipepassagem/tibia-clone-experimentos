extends Node
class_name StairSpawner

@export var stair_scene: PackedScene
@export var tile_size: int = 32

@onready var stairs_container: Node2D = get_parent().get_node("Stairs")

var stairs_data = [
	{
		"floor": 1,
		"cell": Vector2i(9, 10),
		"floor_delta": 1,
		"offset": Vector2i(0, 0)
	},
	{
		"floor": 0,
		"cell": Vector2i(3, 3),
		"floor_delta": 1,
		"offset": Vector2i(0, -1)
	},
	#{
		#"floor": -1,
		#"cell": Vector2i(18, 10),
		#"floor_delta": 1,
		#"offset": Vector2i(-1, -1)
	#},
]


func _ready() -> void:
	call_deferred("spawn_stairs")


func spawn_stairs() -> void:
	#if stair_scene == null:
		#print("[STAIR SPAWNER] stair_scene não definida")
		#return
#
	#if stairs_container == null:
		#print("[STAIR SPAWNER] Stairs container não encontrado")
		#return

	for i in range(stairs_data.size()):
		var data = stairs_data[i]

		var floor_logical: int = data["floor"]
		var cell: Vector2i = data["cell"]

		var stair: StairTeleport = stair_scene.instantiate() as StairTeleport

		# configura ANTES do add_child, porque _ready roda no add_child
		stair.setup(floor_logical, data["floor_delta"], data["offset"])

		stairs_container.add_child(stair)

		stair.global_position = Vector2(
			cell.x * tile_size,
			cell.y * tile_size
		)

		stair.z_index = 999999
		stair.z_as_relative = false

		stair.name = "Stair_%s_floor_%s_cell_%s_%s" % [
			i,
			floor_logical,
			cell.x,
			cell.y
		]
#
		#print(
			#"[STAIR SPAWNER] criada #", i,
			#" name=", stair.name,
			#" floor=", floor_logical,
			#" cell=", cell,
			#" pos=", stair.global_position,
			#" delta=", stair.floor_delta,
			#" offset=", stair.cell_offset
		#)
