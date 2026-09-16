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

	var physical_local_pos: Vector2 = ground_layer.to_local(player.global_position)
	var physical_cell: Vector2i = ground_layer.local_to_map(physical_local_pos)

	var sort_position: Vector2 = player.global_position + SORT_OFFSET
	var sort_local_pos: Vector2 = ground_layer.to_local(sort_position)
	var sort_cell: Vector2i = ground_layer.local_to_map(sort_local_pos)

	var visual_offset_left: bool = false
	var floor_node: Node = ground_layer.get_parent()

	if floor_node != null:
		var structures := floor_node.get_node_or_null("Renderables/Structures") as TileMapLayer
		var transitions := floor_node.get_node_or_null("Transitions") as TileMapLayer

		if structures != null:
			var tile_data := structures.get_cell_tile_data(physical_cell)

			if tile_data != null:
				var value = tile_data.get_custom_data("visual_offset_left")

				if value != null:
					visual_offset_left = value

		if not visual_offset_left and transitions != null:
			var tile_data := transitions.get_cell_tile_data(physical_cell)

			if tile_data != null:
				var value = tile_data.get_custom_data("visual_offset_left")

				if value != null:
					visual_offset_left = value

	z_index = RenderOrder.get_z(sort_cell)
	position.y = RenderOrder.get_sort_y(sort_cell, RenderOrder.Category.CREATURE)

	var visual_position: Vector2 = player.global_position

	if visual_offset_left:
		visual_position += OFFSET_LEFT

	visual.global_position = visual_position
