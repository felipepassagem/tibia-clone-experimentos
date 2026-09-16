class_name PlayerFloorController
extends Node

@export var current_floor: int = -1

var player: CharacterBody2D
var ground_layer: TileMapLayer


func set_player(player_node: CharacterBody2D) -> void:
	player = player_node


func update_ground_layer() -> void:
	if player == null or player.floor_manager == null:
		ground_layer = null
		return

	var floor_node: CanvasItem = player.floor_manager.get_floor_by_logical(current_floor)

	if floor_node == null:
		ground_layer = null
		return

	ground_layer = floor_node.get_node_or_null("GroundBase") as TileMapLayer


func has_ground(cell: Vector2i) -> bool:
	if player == null or ground_layer == null:
		return false

	var floor_node: Node = ground_layer.get_parent()
	if floor_node == null:
		return false

	for node in get_tree().get_nodes_in_group("walkable_layer"):
		if not node is TileMapLayer:
			continue

		if not floor_node.is_ancestor_of(node):
			continue

		var tilemap := node as TileMapLayer

		if tilemap.get_cell_source_id(cell) != -1:
			return true

	return false


func can_walk(cell: Vector2i) -> bool:
	return has_ground(cell)


func change_floor(delta: int) -> void:
	if player == null or player.floor_manager == null:
		return

	var new_logical: int = player.floor_manager.change_floor_for_player(player, delta)

	if new_logical == -1:
		return

	current_floor = new_logical
	update_ground_layer()

	if player.has_method("update_floors_by_occlusion"):
		player.update_floors_by_occlusion()


func check_floor_transition() -> void:
	var tile_data := _get_current_transition_tile()

	if tile_data == null:
		return

	if tile_data.get_custom_data("transition_on_enter") != true:
		return

	var floor_delta: int = int(tile_data.get_custom_data("floor_delta"))

	if floor_delta != 0:
		change_floor(floor_delta)


func try_floor_transition(dir: Vector2) -> bool:
	var tile_data := _get_current_transition_tile()

	if tile_data == null:
		return false

	if tile_data.get_custom_data("transition_on_enter") == true:
		return false

	var floor_delta: int = int(tile_data.get_custom_data("floor_delta"))

	if floor_delta == 0:
		return false

	var transition_dir = tile_data.get_custom_data("transition_dir")

	if transition_dir == null or Vector2i(dir) != transition_dir:
		return false

	change_floor(floor_delta)
	return true


func _get_current_transition_tile() -> TileData:
	if player == null or ground_layer == null:
		return null

	var floor_node: Node = ground_layer.get_parent()
	if floor_node == null:
		return null

	var transitions := floor_node.get_node_or_null("Transitions") as TileMapLayer
	if transitions == null:
		return null

	var local_pos: Vector2 = transitions.to_local(player.global_position)
	var current_cell: Vector2i = transitions.local_to_map(local_pos)

	return transitions.get_cell_tile_data(current_cell)
