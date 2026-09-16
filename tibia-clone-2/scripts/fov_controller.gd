extends Node
class_name FovController


@export var floor_manager_path: NodePath = NodePath("../FloorManager")

@onready var floor_manager: Node = (
	get_node_or_null(floor_manager_path)
)


# Opcional: fallback pelo Inspector.
@export var player_visual_path: NodePath


const FOV_OFFSETS := [
	Vector2i(0, 0),
	Vector2i(0, -1),
	Vector2i(0, 1),
	Vector2i(-1, 0),
	Vector2i(1, 0),
]
#
