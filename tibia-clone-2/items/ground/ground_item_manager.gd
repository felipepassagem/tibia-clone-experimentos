class_name GroundItemManager
extends Node


# ============================================================
# CENA DO ITEM NO CHÃO
# ============================================================

const GROUND_ITEM_SCENE: PackedScene = preload(
	"res://items/ground/ground_item.tscn"
)


# ============================================================
# ITENS NO CHÃO
# ============================================================

# Cada SQM pode possuir no máximo UM GroundItem.
#
# Isso não significa que o SQM possui apenas um objeto.
# Outros elementos podem existir no mesmo SQM:
#
# GroundBase    -> chão
# GroundDetail  -> flor, detalhe etc.
# Structures    -> mesa, placa, árvore etc.
# GroundItem    -> espada, mochila etc.
# Creature      -> player/monstro
#
# A composição completa do SQM será consultada pelo TileQuery.

var items_by_cell: Dictionary[Vector2i, GroundItem] = {}


# ============================================================
# CONSULTAS
# ============================================================

func has_item(cell: Vector2i) -> bool:
	return items_by_cell.has(cell)


func get_item(cell: Vector2i) -> GroundItem:
	if not has_item(cell):
		return null

	return items_by_cell[cell]


# ============================================================
# COLOCA ITEM NO CHÃO
# ============================================================

func place_item(
	item: ItemInstance,
	cell: Vector2i,
	ground_layer: TileMapLayer,
	renderables: Node2D
) -> GroundItem:

	# --------------------------------------------------------
	# Validações
	# --------------------------------------------------------

	if item == null:
		push_warning(
			"[GROUND ITEM] ItemInstance inválido."
		)
		return null

	if item.data == null:
		push_warning(
			"[GROUND ITEM] ItemData inválido."
		)
		return null

	if ground_layer == null:
		push_warning(
			"[GROUND ITEM] GroundLayer inválido."
		)
		return null

	if renderables == null:
		push_warning(
			"[GROUND ITEM] Renderables inválido."
		)
		return null


	# --------------------------------------------------------
	# Só pode existir um GroundItem por SQM
	# --------------------------------------------------------

	if has_item(cell):
		push_warning(
			"[GROUND ITEM] Já existe um item no SQM %s."
			% cell
		)
		return null


	# --------------------------------------------------------
	# Cria o GroundItem
	# --------------------------------------------------------

	var ground_item := (
		GROUND_ITEM_SCENE.instantiate() as GroundItem
	)

	if ground_item == null:
		push_warning(
			"[GROUND ITEM] Falha ao criar GroundItem."
		)
		return null

	ground_item.item = item
	ground_item.cell = cell
	ground_item.ground_layer = ground_layer

	renderables.add_child(ground_item)


	# --------------------------------------------------------
	# Registra o item naquele SQM
	# --------------------------------------------------------

	items_by_cell[cell] = ground_item

	return ground_item


# ============================================================
# REMOVE ITEM DO CHÃO
# ============================================================

func remove_item(cell: Vector2i) -> ItemInstance:
	if not has_item(cell):
		return null

	var ground_item: GroundItem = items_by_cell[cell]

	# Remove imediatamente do registro lógico.
	items_by_cell.erase(cell)

	if ground_item == null:
		return null


	# Guarda o ItemInstance antes de destruir o GroundItem.
	var item: ItemInstance = ground_item.item

	ground_item.queue_free()

	return item


# ============================================================
# TESTE TEMPORÁRIO
# ============================================================

func _ready() -> void:
	call_deferred("_test_place_items")

#
func _test_place_items() -> void:
	var world: Node = get_parent()

	var floor_manager := world.get_node_or_null(
		"FloorManager"
	) as FloorManager

	if floor_manager == null:
		push_warning(
			"[GROUND ITEM TEST] FloorManager não encontrado."
		)
		return

	var floor_node := floor_manager.get_floor_by_logical(-1)

	if floor_node == null:
		push_warning(
			"[GROUND ITEM TEST] Floor não encontrado."
		)
		return

	var ground := floor_node.get_node_or_null(
		"GroundBase"
	) as TileMapLayer

	var renderables := floor_node.get_node_or_null(
		"Renderables"
	) as Node2D

	if ground == null or renderables == null:
		push_warning(
			"[GROUND ITEM TEST] Floor inválido."
		)
		return

	var sword_data: ItemData = preload(
		"res://items/data/definitions/iron_sword.tres"
	)

	var shield_data: ItemData = preload(
		"res://items/data/definitions/iron_shield.tres"
	)

	var greatsword_data: ItemData = preload(
		"res://items/data/definitions/iron_greatsword.tres"
	)

	var test_items := [
		{
			"data": sword_data,
			"cell": Vector2i(19, 8)
		},
		{
			"data": sword_data,
			"cell": Vector2i(18, 10)
		},
		{
			"data": shield_data,
			"cell": Vector2i(18, 9)
		},
		{
			"data": greatsword_data,
			"cell": Vector2i(18, 8)
		},
		{
			"data": greatsword_data,
			"cell": Vector2i(18, 11)
		},
		{
			"data": greatsword_data,
			"cell": Vector2i(18, 12)
		},
		{
			"data": greatsword_data,
			"cell": Vector2i(18, 13)
		},
				{
			"data": greatsword_data,
			"cell": Vector2i(18, 14)
		},
				{
			"data": greatsword_data,
			"cell": Vector2i(18, 15)
		},
				{
			"data": greatsword_data,
			"cell": Vector2i(18, 16)
		},
	]

	for test_item in test_items:
		var data: ItemData = test_item["data"]
		var cell: Vector2i = test_item["cell"]
		var item := ItemInstance.new(data)

		place_item(
			item,
			cell,
			ground,
			renderables
		)
