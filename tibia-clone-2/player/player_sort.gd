extends Node2D


@export var player_path: NodePath


# ============================================================
# PAINTER ORDER
# ============================================================

# Ponto visual utilizado apenas para determinar a posição
# do personagem no painter order.
const SORT_OFFSET := Vector2(12.0, 0.0)


# ============================================================
# OFFSETS VISUAIS
# ============================================================

# Offset aplicado aos tiles com:
# visual_offset_left = true
const OFFSET_LEFT := Vector2(-12.0, -12.0)


@onready var player: CharacterBody2D = (
	get_node_or_null(player_path) as CharacterBody2D
)

@onready var visual: Node2D = (
	get_node_or_null("PlayerVisual") as Node2D
)


# ============================================================
# READY
# ============================================================

func _ready() -> void:
	# Executa depois da movimentação do Player dentro
	# do mesmo ciclo de física.
	process_physics_priority = 100


# ============================================================
# PHYSICS PROCESS
# ============================================================

func _physics_process(_delta: float) -> void:
	if player == null:
		return

	if visual == null:
		return

	if player.ground_layer == null:
		return


	# ========================================================
	# CÉLULA FÍSICA DO PLAYER
	# ========================================================
	#
	# Representa onde o CharacterBody2D realmente está.
	#
	# É esta célula que deve ser usada para consultar
	# propriedades do mapa, rampas, offsets etc.
	# ========================================================

	var physical_local_pos: Vector2 = (
		player.ground_layer.to_local(
			player.global_position
		)
	)

	var physical_cell: Vector2i = (
		player.ground_layer.local_to_map(
			physical_local_pos
		)
	)


	# ========================================================
	# CÉLULA DO PAINTER ORDER
	# ========================================================
	#
	# Esta posição é deslocada propositalmente.
	#
	# Ela serve SOMENTE para decidir quando o personagem
	# deve passar para frente ou para trás de outros objetos.
	# ========================================================

	var sort_position: Vector2 = (
		player.global_position + SORT_OFFSET
	)

	var sort_local_pos: Vector2 = (
		player.ground_layer.to_local(
			sort_position
		)
	)

	var sort_cell: Vector2i = (
		player.ground_layer.local_to_map(
			sort_local_pos
		)
	)


	# ========================================================
	# DETECÇÃO DE OFFSET VISUAL
	# ========================================================

	var visual_offset_left: bool = false

	var floor_node: Node = (
		player.ground_layer.get_parent()
	)

	if floor_node != null:
		var structures := floor_node.get_node_or_null(
			"Renderables/Structures"
		) as TileMapLayer

		if structures != null:
			var tile_data: TileData = (
				structures.get_cell_tile_data(
					physical_cell
				)
			)

			if tile_data != null:
				visual_offset_left = bool(
					tile_data.get_custom_data(
						"visual_offset_left"
					)
				)


	# ========================================================
	# PAINTER ORDER
	# ========================================================
	#
	# Aqui usamos exclusivamente sort_cell.
	# ========================================================

	z_index = RenderOrder.get_z(
		sort_cell
	)

	position.y = RenderOrder.get_sort_y(
		sort_cell,
		RenderOrder.Category.CREATURE
	)


	# ========================================================
	# POSIÇÃO VISUAL
	# ========================================================

	var visual_position: Vector2 = (
		player.global_position
	)

	if visual_offset_left:
		visual_position += OFFSET_LEFT

	visual.global_position = visual_position
