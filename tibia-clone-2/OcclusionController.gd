extends Node
class_name OcclusionController

var player: CharacterBody2D


func set_player(p: CharacterBody2D) -> void:
	player = p


func update_occlusion() -> void:
	if player == null:
		return

	if player.floor_manager == null:
		return

	var hit_floor := _get_lowest_hit_upper_floor()

	if hit_floor == null:
		player.floor_manager.set_floors_above_visible_by_player(player, true, player.player_visual)
		return

	var hit_logical: int = player.floor_manager.z_to_floor_logical(hit_floor.z_index)

	for f in player.floor_manager.get_floors():
		var ci := f as CanvasItem
		var logical: int = player.floor_manager.z_to_floor_logical(ci.z_index)
		ci.visible = logical < hit_logical

	if player.player_visual != null:
		player.player_visual.visible = true

		if player.player_visual.get_parent() is CanvasItem:
			(player.player_visual.get_parent() as CanvasItem).visible = true


func _get_lowest_hit_upper_floor() -> CanvasItem:
	
	var cast := player.get_node_or_null("OcclusionCast") as ShapeCast2D
	if cast == null:
		return null
	
	cast.force_shapecast_update()
	#print("[OCC] count=", cast.get_collision_count())

	for i in range(cast.get_collision_count()):
		var col := cast.get_collider(i)
		var floor_ci := _resolve_floor_from_collider(col)

		#print("   collider=", col)
		#print("   floor=", floor_ci.name if floor_ci else "NULL")
	if not cast.is_colliding():
		return null

	var current_floor_ci := player.get_parent() as CanvasItem
	var best_floor: CanvasItem = null
	var best_logical := 999999

	for i in range(cast.get_collision_count()):
		var col := cast.get_collider(i)
		var floor_ci := _resolve_floor_from_collider(col)
		

		if floor_ci == null:
			continue

		if floor_ci == current_floor_ci:
			continue

		var logical: int = player.floor_manager.z_to_floor_logical(floor_ci.z_index)

		if logical <= player.current_floor:
			continue

		if logical < best_logical:
			best_logical = logical
			best_floor = floor_ci
	#print("[OCC] colliding=", cast.is_colliding(), " count=", cast.get_collision_count())
	return best_floor


func _resolve_floor_from_collider(col: Object) -> CanvasItem:
	if col == null:
		return null

	var n := col as Node

	while n != null:
		if n is CanvasItem and String(n.name).to_lower().begins_with("floor"):
			return n as CanvasItem

		n = n.get_parent()

	return null
