class_name GroundItem
extends Node2D


var item: ItemInstance

@export var cell: Vector2i
@export var ground_layer: TileMapLayer


@onready var sprite: Sprite2D = $Sprite2D




# ============================================================
# CONFIGURA O VISUAL
# ============================================================

func setup_visual() -> void:
	if item == null:
		push_warning("GroundItem sem ItemInstance.")
		return

	if item.data == null:
		push_warning("GroundItem sem ItemData.")
		return

	if item.data.texture == null:
		push_warning(
			"Item '%s' sem textura." % item.data.display_name
		)
		return

	sprite.texture = item.data.texture

	sprite.region_enabled = true
	sprite.region_rect = Rect2(
		item.data.texture_region.position,
		item.data.texture_region.size
	)

	sprite.centered = true


# ============================================================
# PAINTER ORDER
# ============================================================

func update_render_order() -> void:
	z_index = RenderOrder.get_z(cell)

	position.y = RenderOrder.get_sort_y(
		cell,
		RenderOrder.Category.BOTTOM_ITEM
	)


# ============================================================
# POSIÇÃO VISUAL REAL
# ============================================================

func update_visual_position() -> void:
	if ground_layer == null:
		push_warning("GroundItem sem GroundLayer.")
		return

	var cell_local_position: Vector2 = (
		ground_layer.map_to_local(cell)
	)

	var cell_global_position: Vector2 = (
		ground_layer.to_global(cell_local_position)
	)

	# O GroundItem usa uma posição falsa para painter order.
	# Sprite e área de clique precisam permanecer visualmente
	# no centro real do SQM.
	sprite.global_position = cell_global_position
	
func _ready() -> void:
	setup_visual()
	update_render_order()
	update_visual_position()


func _process(_delta: float) -> void:
	pass
