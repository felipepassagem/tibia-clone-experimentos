extends Node
class_name FloorManager

signal player_floor_changed(player: CharacterBody2D, floor_node: CanvasItem)

@export var floor00_z: int = 1000
@export var floor_z_step: int = 100
@export var floor_layer_bit_base: int = 15

var floors: Array = []
var _floors_hidden_by_debug := false


func _ready() -> void:
	refresh_floors()


func refresh_floors() -> Array:
	floors.clear()
	var floors_root := get_node_or_null("../Floors")

	if floors_root == null:
		push_warning("[FloorManager] Floors não encontrado.")
		return floors

	for child in floors_root.get_children():
		if child is CanvasItem and String(child.name).to_lower().begins_with("floor"):
			floors.append(child)

	floors.sort_custom(func(a, b): return (a as CanvasItem).z_index < (b as CanvasItem).z_index)
	return floors


func get_floors() -> Array:
	if floors.is_empty():
		refresh_floors()

	return floors


func z_to_floor_logical(floor_z: int) -> int:
	return int(float(floor_z - floor00_z) / float(floor_z_step))


func floor_to_layer_bit(floor_logical: int) -> int:
	return floor_layer_bit_base + floor_logical


func floor_to_layer_mask(floor_logical: int) -> int:
	var bit := floor_to_layer_bit(floor_logical)
	return 0 if bit < 0 or bit > 31 else 1 << bit


func apply_collision_for_floor(player: CharacterBody2D, floor_logical: int) -> void:
	if player == null:
		return

	var mask := floor_to_layer_mask(floor_logical)

	if mask == 0:
		push_warning("[FloorManager] Mask inválida para floor %d." % floor_logical)
		return

	player.collision_layer = mask
	player.collision_mask = mask


func get_floor_index_for_global_z(global_z: int) -> int:
	if floors.is_empty():
		refresh_floors()

	if floors.is_empty():
		return -1

	var best_idx := -1
	var best_z := -INF

	for i in range(floors.size()):
		var floor_item := floors[i] as CanvasItem

		if floor_item.z_index <= global_z and floor_item.z_index > best_z:
			best_z = floor_item.z_index
			best_idx = i

	return 0 if best_idx == -1 else best_idx


func get_floor_by_logical(floor_logical: int) -> CanvasItem:
	if floors.is_empty():
		refresh_floors()

	for floor_item in floors:
		var canvas_item := floor_item as CanvasItem

		if z_to_floor_logical(canvas_item.z_index) == floor_logical:
			return canvas_item

	return null


func change_floor_for_player(player: CharacterBody2D, delta_idx: int) -> int:
	if player == null or player.floor_controller == null:
		return -1

	if floors.is_empty():
		refresh_floors()

	var old_logical: int = player.floor_controller.current_floor
	var new_logical: int = old_logical + delta_idx
	var old_floor := get_floor_by_logical(old_logical)
	var new_floor := get_floor_by_logical(new_logical)

	if old_floor == null or new_floor == null:
		return -1

	var delta_offset: Vector2 = (new_floor as Node2D).global_position - (old_floor as Node2D).global_position

	player.global_position += delta_offset
	player.target_position += delta_offset
	player.floor_controller.current_floor = new_logical
	player.floor_controller.update_ground_layer()
	player.z_index = new_floor.z_index

	apply_collision_for_floor(player, new_logical)
	player_floor_changed.emit(player, new_floor)

	return new_logical


func set_floors_above_visible_by_player(player: CanvasItem, visible: bool, player_visual: Node2D = null) -> void:
	if player == null:
		return

	if floors.is_empty():
		refresh_floors()

	var parent_floor := player.get_parent() as CanvasItem
	var player_global_z := (parent_floor.z_index if parent_floor != null else 0) + player.z_index
	var visual_floor: CanvasItem = null

	if player_visual != null and player_visual.get_parent() is CanvasItem:
		visual_floor = player_visual.get_parent() as CanvasItem

	for floor_item in floors:
		var canvas_item := floor_item as CanvasItem

		if canvas_item.z_index > player_global_z:
			canvas_item.visible = true if visual_floor != null and canvas_item == visual_floor else visible
		else:
			canvas_item.visible = true

	if player_visual != null:
		player_visual.visible = true

		if visual_floor != null:
			visual_floor.visible = true


func toggle_hide_floors_above_player(player: CharacterBody2D) -> void:
	if player == null or player.floor_controller == null:
		return

	if floors.is_empty():
		refresh_floors()

	var player_floor_logical: int = player.floor_controller.current_floor
	_floors_hidden_by_debug = not _floors_hidden_by_debug

	for floor_item in floors:
		var canvas_item := floor_item as CanvasItem
		var floor_logical := z_to_floor_logical(canvas_item.z_index)
		canvas_item.visible = floor_logical <= player_floor_logical or not _floors_hidden_by_debug


func show_all_floors() -> void:
	if floors.is_empty():
		refresh_floors()

	for floor_item in floors:
		(floor_item as CanvasItem).visible = true


func get_current_floor_z_for_player(player: CanvasItem) -> int:
	if player == null:
		return 0

	var idx := get_floor_index_for_global_z(player.z_index)

	if idx == -1:
		return player.z_index

	return (floors[idx] as CanvasItem).z_index


func set_floors_visible_from_z(from_floor_z: int, visible: bool, player_visual: Node2D = null) -> void:
	if floors.is_empty():
		refresh_floors()

	var visual_floor: CanvasItem = null

	if player_visual != null and player_visual.get_parent() is CanvasItem:
		visual_floor = player_visual.get_parent() as CanvasItem

	for floor_item in floors:
		var canvas_item := floor_item as CanvasItem

		if canvas_item.z_index >= from_floor_z:
			canvas_item.visible = true if visual_floor != null and canvas_item == visual_floor else visible
		else:
			canvas_item.visible = true

	if player_visual != null:
		player_visual.visible = true

		if visual_floor != null:
			visual_floor.visible = true
