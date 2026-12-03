extends Node
class_name SpawnPoint

@export var spawn_floor_logical: int = -1
@export var spawn_cell: Vector2i = Vector2i(15, 9)

@onready var player: CharacterBody2D = $"../Entities/Player"
@onready var floor_manager: FloorManager = $"../FloorManager"


func _ready() -> void:
	call_deferred("_spawn_now")


func _spawn_now() -> void:
	if player == null:
		push_warning("[SPAWN] Player não encontrado.")
		return

	if floor_manager == null:
		push_warning("[SPAWN] FloorManager não encontrado.")
		return

	if player.floor_controller == null:
		push_warning("[SPAWN] PlayerFloorController não encontrado.")
		return

	floor_manager.refresh_floors()

	var target_floor: CanvasItem = floor_manager.get_floor_by_logical(spawn_floor_logical)
	if target_floor == null:
		push_warning("[SPAWN] Floor lógico %d não encontrado." % spawn_floor_logical)
		return

	player.floor_controller.current_floor = spawn_floor_logical
	player.floor_controller.update_ground_layer()

	var ground_layer: TileMapLayer = player.floor_controller.ground_layer
	if ground_layer == null:
		push_warning("[SPAWN] GroundLayer não encontrado para floor %d." % spawn_floor_logical)
		return

	var local_position: Vector2 = ground_layer.map_to_local(spawn_cell)
	var cell_world_position: Vector2 = ground_layer.to_global(local_position)
	var collision_offset: Vector2 = player.get_collision_center_offset()
	var player_position: Vector2 = cell_world_position - collision_offset

	player.global_position = player_position
	player.target_position = player_position
	player.action_state = player.ActionState.IDLE
	player.z_index = target_floor.z_index

	floor_manager.apply_collision_for_floor(player, spawn_floor_logical)
	floor_manager.player_floor_changed.emit(player, target_floor)
