class_name InteractionController
extends Node

signal context_requested(
	target_type: StringName,
	target: Variant,
	viewport_position: Vector2
)
# ============================================================
# REFERÊNCIAS
# ============================================================

@onready var player: CharacterBody2D = (
	$"../Entities/Player"
)

@onready var ground_item_manager: GroundItemManager = (
	$"../GroundItemManager"
)


# ============================================================
# INPUT
# ============================================================

func _input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return

	if event.button_index != MOUSE_BUTTON_RIGHT:
		return

	if not event.pressed:
		return

	_handle_right_click()


# ============================================================
# CLIQUE DIREITO NO MAPA
# ============================================================
func _handle_right_click() -> void:
	if player == null:
		return

	if player.ground_layer == null:
		return

	var ground_layer: TileMapLayer = player.ground_layer

	var mouse_world_position: Vector2 = (
		ground_layer.get_global_mouse_position()
	)

	var clicked_cell: Vector2i = (
		TileQuery.cell_for_tm_world(
			ground_layer,
			mouse_world_position
		)
	)

	var floor_node: Node = ground_layer.get_parent()

	if floor_node == null:
		return

	var viewport_position: Vector2 = (
		get_viewport().get_mouse_position()
	)


	# ========================================================
	# 1. GROUND ITEM
	# ========================================================

	if ground_item_manager != null:
		var ground_item: GroundItem = (
			ground_item_manager.get_item(clicked_cell)
		)

		if (
			ground_item != null
			and ground_item.item != null
			and ground_item.item.data != null
		):
			print(
				"[CONTEXT REQUEST] GroundItem: ",
				ground_item.item.data.display_name
			)

			var target := {
			"item": ground_item.item,
			"cell": clicked_cell
		}

			context_requested.emit(
				&"ground_item",
				target,
				viewport_position
			)

			return


	# ========================================================
	# 2. STRUCTURE
	# ========================================================

	var structures := floor_node.get_node_or_null(
		"Renderables/Structures"
	)

	if _request_tile_context(
		structures,
		clicked_cell,
		&"structure",
		viewport_position
	):
		return


	# ========================================================
	# 3. GROUND DETAIL
	# ========================================================

	var ground_detail := floor_node.get_node_or_null(
		"GroundDetail"
	)

	if _request_tile_context(
		ground_detail,
		clicked_cell,
		&"ground_detail",
		viewport_position
	):
		return


	# ========================================================
	# 4. GROUND BASE
	# ========================================================

	var ground_base := floor_node.get_node_or_null(
		"GroundBase"
	)

	_request_tile_context(
		ground_base,
		clicked_cell,
		&"ground_base",
		viewport_position
	)
	
#func _print_look(
	#look_name: String,
	#look_description: String
#) -> void:
	#print("[LOOK] ", look_name)
#
	#if look_description != "":
		#print("[LOOK] ", look_description)
		
func _request_tile_context(
	tilemap: Node,
	cell: Vector2i,
	target_type: StringName,
	viewport_position: Vector2
) -> bool:
	if tilemap == null:
		return false

	if not TileQuery.cell_has_any_tile(
		tilemap,
		cell
	):
		return false

	var look_name: String = (
		TileQuery.get_look_name(
			tilemap,
			cell
		)
	)

	# Structure e GroundDetail sem dados de Look
	# não bloqueiam a busca pelas camadas inferiores.
	#
	# GroundBase é diferente: se existe chão,
	# sempre existe algo para observar.
	if look_name == "":
		if target_type != &"ground_base":
			return false

		look_name = "Ground"

	var target := {
		"tilemap": tilemap,
		"cell": cell,
		"fallback_name": look_name
	}

	context_requested.emit(
		target_type,
		target,
		viewport_position
	)

	return true
