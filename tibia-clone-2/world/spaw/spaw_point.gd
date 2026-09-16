extends Node
class_name SpawnPoint

@export var player_path: NodePath
@export var floor_manager_path: NodePath
@export var spawn_floor_logical: int = 0
@export var spawn_cell: Vector2i = Vector2i(15, 9)
@export var tile_size: int = 32


func _ready() -> void:
	call_deferred("_spawn_now")


func _spawn_now() -> void:
	var player := get_node_or_null(player_path) as CharacterBody2D

	if player == null:
		player = get_tree().current_scene.find_child("Player", true, false) as CharacterBody2D

	if player == null:
		push_warning("[SPAWN] Player não encontrado.")
		return

	var floor_manager := get_node_or_null(floor_manager_path) as FloorManager

	if floor_manager == null:
		floor_manager = get_tree().current_scene.find_child("FloorManager", true, false) as FloorManager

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

	player.current_floor = spawn_floor_logical
	player.floor_controller.update_ground_layer()

	var ground_layer: TileMapLayer = player.floor_controller.ground_layer

	if ground_layer == null:
		push_warning("[SPAWN] GroundLayer não encontrado para floor %d." % spawn_floor_logical)
		return

	var local_position := Vector2(spawn_cell.x * tile_size, spawn_cell.y * tile_size)
	var world_position := (target_floor as Node2D).to_global(local_position)

	player.global_position = world_position.snapped(Vector2(tile_size, tile_size))
	player.target_position = player.global_position
	player.is_moving = false
	player.z_index = target_floor.z_index

	floor_manager.apply_collision_for_floor(player, spawn_floor_logical)
	floor_manager.player_floor_changed.emit(player, target_floor)

	print(
		"[SPAWN] ok -> floor=", spawn_floor_logical,
		" cell=", spawn_cell,
		" world=", player.global_position,
		" ground=", ground_layer
	)
