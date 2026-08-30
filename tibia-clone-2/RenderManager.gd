class_name RenderManager
extends Node


@onready var player: CharacterBody2D = $"../Entities/Player"
@onready var floor_manager: FloorManager = $"../FloorManager"


# ============================================================
# READY
# ============================================================

func _ready() -> void:
	call_deferred("create_all_structures")


# ============================================================
# CONVERSÃO DO TILEMAP DE STRUCTURES
# ============================================================

func create_all_structures() -> void:
	var floor := floor_manager.get_floor_by_logical(
		player.current_floor
	)

	if floor == null:
		print("[RENDER] Floor não encontrado")
		return

	var structures := floor.get_node_or_null(
		"Renderables/Structures"
	) as TileMapLayer

	if structures == null:
		print("[RENDER] Structures não encontrado")
		return

	var renderables: Node = structures.get_parent()
	var cells: Array[Vector2i] = structures.get_used_cells()

	print(
		"[RENDER] Convertendo ",
		cells.size(),
		" structures..."
	)

	for cell: Vector2i in cells:
		create_structure_renderable(
			structures,
			renderables,
			cell
		)


	# ========================================================
	# TILEMAP ORIGINAL
	# ========================================================
	#
	# O TileMapLayer continua existindo como fonte de:
	#
	# - dados dos tiles
	# - Custom Data
	# - colisões
	#
	# Porém não participa mais da renderização visual.
	# ========================================================

	structures.visible = false
	structures.collision_enabled = true

	print("[RENDER] Structures convertidas.")

	# Teste temporário.
	#create_test_item(floor)


# ============================================================
# CRIA O RENDERABLE DE UMA STRUCTURE
# ============================================================

func create_structure_renderable(
	structures: TileMapLayer,
	renderables: Node,
	cell: Vector2i
) -> void:

	# ========================================================
	# DADOS DO TILE
	# ========================================================

	var source_id: int = structures.get_cell_source_id(cell)

	if source_id == -1:
		return

	var atlas_coords: Vector2i = (
		structures.get_cell_atlas_coords(cell)
	)

	var tile_data: TileData = (
		structures.get_cell_tile_data(cell)
	)

	if tile_data == null:
		return


	# ========================================================
	# ATLAS / TEXTURA
	# ========================================================

	var source := structures.tile_set.get_source(
		source_id
	) as TileSetAtlasSource

	if source == null:
		print(
			"[RENDER] Source inválido em ",
			cell
		)
		return

	var texture: Texture2D = source.texture

	var region: Rect2i = (
		source.get_tile_texture_region(
			atlas_coords
		)
	)


	# ========================================================
	# SORT NODE
	# ========================================================
	#
	# Este Node2D não representa a posição visual real.
	#
	# Sua transformação existe exclusivamente para participar
	# do painter order.
	# ========================================================

	var sort_node := Node2D.new()

	sort_node.name = "Structure_%d_%d" % [
		cell.x,
		cell.y
	]


	# ========================================================
	# PAINTER ORDER
	# ========================================================
	#
	# Prioridade:
	#
	# 1. Linha Y
	# 2. Coluna X
	# 3. Categoria
	#
	# Todo tile deste TileMapLayer é uma STRUCTURE.
	# ========================================================

	sort_node.z_index = RenderOrder.get_z(
		cell
	)

	sort_node.position.y = RenderOrder.get_sort_y(
		cell,
		RenderOrder.Category.STRUCTURE
	)

	renderables.add_child(sort_node)


	# ========================================================
	# SPRITE VISUAL
	# ========================================================

	var sprite := Sprite2D.new()

	sprite.texture = texture
	sprite.region_enabled = true

	sprite.region_rect = Rect2(
		region.position,
		region.size
	)

	sprite.centered = true

	sort_node.add_child(sprite)


	# ========================================================
	# POSIÇÃO VISUAL REAL
	# ========================================================

	var real_local_position: Vector2 = (
		structures.map_to_local(
			cell
		)
	)


	# ========================================================
	# TEXTURE ORIGIN
	# ========================================================
	#
	# O Texture Origin configurado no TileSet precisa ser
	# aplicado no sentido inverso para reproduzir exatamente
	# o posicionamento visual original do TileMapLayer.
	# ========================================================

	var visual_global_position: Vector2 = (
		structures.to_global(
			real_local_position
			- Vector2(tile_data.texture_origin)
		)
	)


	# ========================================================
	# POSICIONAMENTO DO SPRITE
	# ========================================================
	#
	# O Sprite fica na posição visual verdadeira.
	#
	# O pai "sort_node" permanece na posição falsa utilizada
	# exclusivamente pelo painter order.
	# ========================================================

	sprite.global_position = visual_global_position


# ============================================================
# TESTE TEMPORÁRIO DE ITEM NO CHÃO
# ============================================================

#func create_test_item(floor: Node) -> void:
	#var ground := floor.get_node_or_null(
		#"GroundBase"
	#) as TileMapLayer
#
	#var renderables := floor.get_node_or_null(
		#"Renderables"
	#) as Node2D
#
	#if ground == null or renderables == null:
		#push_warning(
			#"[ITEM TEST] GroundBase ou Renderables não encontrado."
		#)
		#return


	# ========================================================
	# CENA DO ITEM
	# ========================================================
	#
	# IMPORTANTE:
	# Aqui carregamos a cena .tscn, e não o script .gd.
	# PackedScene possui o método instantiate().
	# ========================================================

	#var ground_item_scene: PackedScene = preload(
		#"res://items/ground/ground_item.tscn"
	#)
#
#
	## ========================================================
	## DADOS DA ESPADA
	## ========================================================
#
	#var sword_data: ItemData = preload(
		#"res://items/data/definitions/iron_sword.tres"
	#)
#
#
	## ========================================================
	## CRIAÇÃO DO ITEM
	## ========================================================
#
	#var ground_item := (
		#ground_item_scene.instantiate() as GroundItem
	#)
#
	#if ground_item == null:
		#push_warning(
			#"[ITEM TEST] Falha ao instanciar GroundItem."
		#)
		#return
#
	#ground_item.item_data = sword_data
	#ground_item.cell = Vector2i(18, 8)
	#ground_item.ground_layer = ground
#
	#renderables.add_child(ground_item)
#
	#print(
		#"[ITEM TEST] Iron Sword criada em ",
		#ground_item.cell
	#)
