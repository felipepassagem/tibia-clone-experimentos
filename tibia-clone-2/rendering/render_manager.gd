class_name RenderManager
extends Node

@onready var player: CharacterBody2D = $"../Entities/Player"
@onready var floor_manager: FloorManager = $"../FloorManager"


func _ready() -> void:
	if not floor_manager.player_floor_changed.is_connected(_on_player_floor_changed):
		floor_manager.player_floor_changed.connect(_on_player_floor_changed)

	call_deferred("_setup_rendering")


func _setup_rendering() -> void:
	create_all_floor_renderables()

	var floor_node: CanvasItem = floor_manager.get_floor_by_logical(player.current_floor)

	if floor_node == null:
		push_warning("[RENDER] Floor atual do Player não encontrado.")
		return

	var player_visual: Node2D = player.player_visual

	if player_visual == null:
		push_warning("[RENDER] PlayerVisual não encontrado.")
		return

	if not attach_player_visual(player_visual, floor_node):
		push_warning("[RENDER] Falha ao anexar PlayerVisual.")


func _on_player_floor_changed(changed_player: CharacterBody2D, floor_node: CanvasItem) -> void:
	if changed_player != player:
		return

	var player_visual: Node2D = changed_player.player_visual

	if player_visual == null:
		push_warning("[RENDER] PlayerVisual inválido após troca de andar.")
		return

	attach_player_visual(player_visual, floor_node)


func create_all_floor_renderables() -> void:
	var floors: Array = floor_manager.refresh_floors()

	for floor_node in floors:
		create_floor_renderables(floor_node)


func create_floor_renderables(floor_node: Node) -> void:
	if floor_node == null:
		return

	var renderables := floor_node.get_node_or_null("Renderables")

	if renderables == null:
		return

	var structures := floor_node.get_node_or_null("Renderables/Structures") as TileMapLayer

	if structures != null:
		create_tilemap_renderables(structures, renderables, "Structure")
		structures.visible = false
		structures.collision_enabled = true

	var transitions := floor_node.get_node_or_null("Transitions") as TileMapLayer

	if transitions != null:
		create_tilemap_renderables(transitions, renderables, "Transition")
		transitions.visible = false


func create_tilemap_renderables(tilemap: TileMapLayer, renderables: Node, name_prefix: String) -> void:
	for cell: Vector2i in tilemap.get_used_cells():
		create_tile_renderable(tilemap, renderables, cell, name_prefix)


func create_tile_renderable(tilemap: TileMapLayer, renderables: Node, cell: Vector2i, name_prefix: String) -> void:
	var source_id := tilemap.get_cell_source_id(cell)

	if source_id == -1:
		return

	var atlas_coords := tilemap.get_cell_atlas_coords(cell)
	var tile_data := tilemap.get_cell_tile_data(cell)

	if tile_data == null:
		return

	var source := tilemap.tile_set.get_source(source_id) as TileSetAtlasSource

	if source == null:
		return

	var texture: Texture2D = source.texture
	var region: Rect2i = source.get_tile_texture_region(atlas_coords)

	var sort_node := Node2D.new()
	sort_node.name = "%s_%d_%d" % [name_prefix, cell.x, cell.y]
	sort_node.z_index = RenderOrder.get_z(cell)
	sort_node.position.y = RenderOrder.get_sort_y(cell, RenderOrder.Category.STRUCTURE)
	renderables.add_child(sort_node)

	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.region_enabled = true
	sprite.region_rect = Rect2(region.position, region.size)
	sprite.centered = true
	sort_node.add_child(sprite)

	var real_local_position := tilemap.map_to_local(cell)
	var visual_global_position := tilemap.to_global(real_local_position - Vector2(tile_data.texture_origin))
	sprite.global_position = visual_global_position


func attach_player_visual(player_visual: Node2D, floor_node: Node) -> bool:
	if player == null or player_visual == null or floor_node == null:
		return false

	var player_sort := floor_node.get_node_or_null("Renderables/PlayerSort") as Node2D

	if player_sort == null:
		push_warning("[RENDER] PlayerSort não encontrado.")
		return false

	if not player_sort.has_method("set_player") or not player_sort.has_method("set_visual"):
		push_warning("[RENDER] PlayerSort inválido.")
		return false

	player_sort.set_player(player)

	if player_visual.get_parent() != player_sort:
		player_visual.reparent(player_sort, true)

	player_sort.set_visual(player_visual)
	return true
