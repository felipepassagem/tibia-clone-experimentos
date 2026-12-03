extends Node2D

var player: CharacterBody2D
var visual: Node2D

const SORT_OFFSET := Vector2(12.0, 0.0)
const OFFSET_LEFT := Vector2(-12.0, -12.0)


func _ready() -> void:
	process_physics_priority = 100


func set_player(player_node: CharacterBody2D) -> void:
	player = player_node
	if player == null:
		push_warning("[PLAYER SORT] Player inválido.")


func set_visual(player_visual: Node2D) -> void:
	visual = player_visual
	if visual == null:
		push_warning("[PLAYER SORT] PlayerVisual inválido.")


func _physics_process(_delta: float) -> void:
	if player == null or visual == null or player.floor_controller == null:
		return

	var ground_layer: TileMapLayer = player.floor_controller.ground_layer
	if ground_layer == null:
		return

	var logical_position: Vector2 = player.global_position + player.get_collision_center_offset()
	var physical_cell: Vector2i = ground_layer.local_to_map(ground_layer.to_local(logical_position))

	var sort_position: Vector2 = logical_position + SORT_OFFSET
	var sort_cell: Vector2i = ground_layer.local_to_map(ground_layer.to_local(sort_position))

	var floor_node: Node = ground_layer.get_parent()
	var visual_offset_left := _has_visual_offset_left(floor_node, physical_cell)

	z_index = RenderOrder.get_z(sort_cell)
	position.y = RenderOrder.get_sort_y(sort_cell, RenderOrder.Category.PLAYER)

	var visual_position: Vector2 = player.global_position
	if visual_offset_left:
		visual_position += OFFSET_LEFT

	visual.global_position = visual_position


func _has_visual_offset_left(floor_node: Node, cell: Vector2i) -> bool:
	if floor_node == null:
		return false

	var structures := floor_node.get_node_or_null("Renderables/Structures") as TileMapLayer
	var transitions := floor_node.get_node_or_null("Transitions") as TileMapLayer

	return _tile_has_visual_offset(structures, cell) or _tile_has_visual_offset(transitions, cell)


func _tile_has_visual_offset(tilemap: TileMapLayer, cell: Vector2i) -> bool:
	if tilemap == null:
		return false

	var tile_data := tilemap.get_cell_tile_data(cell)
	if tile_data == null:
		return false

	return tile_data.get_custom_data("visual_offset_left") == true
