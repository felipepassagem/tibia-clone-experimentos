extends Node
class_name OcclusionController

var player: CharacterBody2D


func set_player(p: CharacterBody2D) -> void:
	player = p


func update_occlusion() -> void:
	if player == null or player.floor_manager == null:
		return

	var hit_floor := _get_lowest_hit_upper_floor()

	if hit_floor == null:
		player.floor_manager.set_floors_above_visible_by_player(player, true, player.player_visual)
		return

	var hit_logical: int = player.floor_manager.z_to_floor_logical(hit_floor.z_index)

	for f in player.floor_manager.get_floors():
		var floor_ci := f as CanvasItem
		var logical: int = player.floor_manager.z_to_floor_logical(floor_ci.z_index)
		floor_ci.visible = logical < hit_logical

	if player.player_visual != null:
		player.player_visual.visible = true

		if player.player_visual.get_parent() is CanvasItem:
			(player.player_visual.get_parent() as CanvasItem).visible = true


func _get_lowest_hit_upper_floor() -> CanvasItem:
	if player == null or player.floor_manager == null or player.floor_controller == null:
		return null

	var best_floor: CanvasItem = null
	var best_logical: int = 999999
	var current_floor: int = player.floor_controller.current_floor

	for f in player.floor_manager.get_floors():
		var floor_ci := f as CanvasItem
		var logical: int = player.floor_manager.z_to_floor_logical(floor_ci.z_index)

		if logical <= current_floor:
			continue

		if not _floor_occludes_player(floor_ci):
			continue

		if logical < best_logical:
			best_logical = logical
			best_floor = floor_ci

	return best_floor


func _floor_occludes_player(floor_node: Node) -> bool:
	for node in get_tree().get_nodes_in_group("occlusion_layer"):
		if not node is TileMapLayer:
			continue

		if not floor_node.is_ancestor_of(node):
			continue

		var tilemap := node as TileMapLayer
		var local_pos: Vector2 = tilemap.to_local(player.global_position)
		var cell: Vector2i = tilemap.local_to_map(local_pos)

		if tilemap.get_cell_source_id(cell) != -1:
			return true

	return false
