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
	call_deferred("_test_place_item")


func _test_place_item() -> void:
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


	# --------------------------------------------------------
	# Cria Iron Sword temporariamente para os testes
	# --------------------------------------------------------

	var sword_data: ItemData = preload(
		"res://items/data/definitions/iron_sword.tres"
	)

	var sword := ItemInstance.new(sword_data)

	place_item(
		sword,
		Vector2i(18, 8),
		ground,
		renderables
	)
