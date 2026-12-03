class_name CreatureSort
extends Node2D

var creature: Creature
var ground_layer: TileMapLayer
var visual: Node2D

const SORT_OFFSET := Vector2(12.0, 0.0)


func set_creature(creature_node: Creature) -> void:
	creature = creature_node


func set_ground_layer(layer: TileMapLayer) -> void:
	ground_layer = layer


func set_visual(visual_node: Node2D) -> void:
	visual = visual_node


func _physics_process(_delta: float) -> void:
	if creature == null or ground_layer == null or visual == null:
		return

	var sort_position: Vector2 = creature.global_position + SORT_OFFSET
	var sort_local_position: Vector2 = ground_layer.to_local(sort_position)
	var sort_cell: Vector2i = ground_layer.local_to_map(sort_local_position)

	z_index = RenderOrder.get_z(sort_cell)
	position.y = RenderOrder.get_sort_y(
		sort_cell,
		RenderOrder.Category.CREATURE
	)
	print(
	"[CREATURE SORT] cell=", sort_cell,
	" z=", RenderOrder.get_z(sort_cell),
	" y=", RenderOrder.get_sort_y(sort_cell, RenderOrder.Category.CREATURE)
)
	visual.global_position = creature.global_position + creature.data.visual_offset
