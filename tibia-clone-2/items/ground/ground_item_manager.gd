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

# Cada célula pode possuir no máximo um GroundItem.
#
# Chave:
#   Vector2i -> célula
#
# Valor:
#   GroundItem -> item presente naquela célula
var items_by_cell: Dictionary[Vector2i, GroundItem] = {}


# ============================================================
# CONSULTAS
# ============================================================

func has_item(cell: Vector2i) -> bool:
	return items_by_cell.has(cell)


func get_item(cell: Vector2i) -> GroundItem:
	return items_by_cell.get(cell)


# ============================================================
# COLOCA ITEM NO CHÃO
# ============================================================

# ============================================================
# COLOCA ITEM NO CHÃO
# ============================================================

func place_item(
	item: ItemInstance,
	cell: Vector2i,
	ground_layer: TileMapLayer,
	renderables: Node2D
) -> GroundItem:

	# ========================================================
	# VALIDAÇÕES
	# ========================================================

	# Não permite dois itens no mesmo SQM.
	if has_item(cell):
		push_warning(
			"[GROUND ITEM] Já existe um item em %s." % cell
		)
		return null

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


	# ========================================================
	# CRIAÇÃO DO GROUND ITEM
	# ========================================================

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


	# ========================================================
	# REGISTRO
	# ========================================================

	items_by_cell[cell] = ground_item

	return ground_item
#func place_item(
	#item_data: ItemData,
	#cell: Vector2i,
	#ground_layer: TileMapLayer,
	#renderables: Node2D
#) -> GroundItem:
#
	## Não permite dois itens no mesmo SQM.
	#if has_item(cell):
		#print(
		#"[GROUND ITEM] BLOQUEADO: já existe item em ",
		#cell
	#)
		#return null
#
	#if item_data == null:
		#push_warning(
			#"[GROUND ITEM] ItemData inválido."
		#)
		#return null
#
	#if ground_layer == null:
		#push_warning(
			#"[GROUND ITEM] GroundLayer inválido."
		#)
		#return null
#
	#if renderables == null:
		#push_warning(
			#"[GROUND ITEM] Renderables inválido."
		#)
		#return null
#
#
	## ========================================================
	## CRIAÇÃO
	## ========================================================
#
	#var ground_item := (
		#GROUND_ITEM_SCENE.instantiate() as GroundItem
	#)
#
	#if ground_item == null:
		#push_warning(
			#"[GROUND ITEM] Falha ao criar GroundItem."
		#)
		#return null
#
	#ground_item.item_data = item_data
	#ground_item.cell = cell
	#ground_item.ground_layer = ground_layer
#
	#renderables.add_child(ground_item)
#
#
	## ========================================================
	## REGISTRO
	## ========================================================
#
	#items_by_cell[cell] = ground_item
#
	#return ground_item
	#
# ============================================================
# REMOVE ITEM DO CHÃO
# ============================================================

func remove_item(cell: Vector2i) -> ItemInstance:
	if not has_item(cell):
		return null

	var ground_item: GroundItem = items_by_cell[cell]

	if ground_item == null:
		items_by_cell.erase(cell)
		return null


	# ========================================================
	# GUARDA A INSTÂNCIA
	# ========================================================

	var item: ItemInstance = ground_item.item


	# ========================================================
	# REMOVE DO REGISTRO
	# ========================================================

	items_by_cell.erase(cell)


	# ========================================================
	# REMOVE DO MAPA
	# ========================================================

	ground_item.queue_free()

	return item
# ============================================================

#func remove_item(cell: Vector2i) -> ItemData:
	## Não existe item nessa célula.
	#if not has_item(cell):
		#return null
#
	#var ground_item: GroundItem = items_by_cell[cell]
#
	#if ground_item == null:
		#items_by_cell.erase(cell)
		#return null
#
#
	## ========================================================
	## GUARDA OS DADOS DO ITEM
	## ========================================================
	##
	## Precisamos guardar o ItemData antes de destruir
	## o GroundItem.
	## ========================================================
#
	#var item_data: ItemData = ground_item.item_data
#
#
	## ========================================================
	## REMOVE DO REGISTRO
	## ========================================================
#
	#items_by_cell.erase(cell)
#
#
	## ========================================================
	## REMOVE DO MAPA
	## ========================================================
#
	#ground_item.queue_free()
#
	#return item_data
	# ============================================================
# TESTE TEMPORÁRIO
# ============================================================

#func _ready() -> void:
	#call_deferred("_test_place_item")


#func _test_place_item() -> void:
	#var world: Node = get_parent()
#
	#var floor_manager := world.get_node_or_null(
		#"FloorManager"
	#) as FloorManager
#
	#if floor_manager == null:
		#push_warning(
			#"[GROUND ITEM TEST] FloorManager não encontrado."
		#)
		#return
#
		## Por enquanto usamos o B01 diretamente no teste.
	#var floor_node := floor_manager.get_floor_by_logical(-1)
#
	#if floor_node == null:
		#push_warning(
			#"[GROUND ITEM TEST] Floor não encontrado."
		#)
		#return
#
	#var ground := floor_node.get_node_or_null(
		#"GroundBase"
	#) as TileMapLayer
#
	#var renderables := floor_node.get_node_or_null(
		#"Renderables"
	#) as Node2D
#
	#if ground == null or renderables == null:
		#push_warning(
			#"[GROUND ITEM TEST] Floor inválido."
		#)
		#return
#
	#var sword_data: ItemData = preload(
		#"res://items/data/definitions/iron_sword.tres"
	#)
#
	#place_item(
		#sword_data,
		#Vector2i(18, 8),
		#ground,
		#renderables
	#)
	#
	#place_item(
	#sword_data,
	#Vector2i(18, 8),
	#ground,
	#renderables
#)
