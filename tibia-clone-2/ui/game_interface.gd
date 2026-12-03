extends Control


const MIN_WINDOW_SIZE := Vector2i(1600, 752)


# ============================================================
# REFERÊNCIAS
# ============================================================

@onready var inventory_panel: InventoryPanel = (
	$MainLayout/TopArea/RightSidebar/InventoryPanel
)

@onready var player = (
	$MainLayout/TopArea/GameArea/GameCenter/
	GameWrapper/GameViewport/World/Entities/Player
)

@onready var game_viewport: SubViewport = (
	$MainLayout/TopArea/GameArea/GameCenter/
	GameWrapper/GameViewport
)

@onready var game_display: TextureRect = (
	$MainLayout/TopArea/GameArea/GameCenter/
	GameWrapper/GameDisplay
)

@onready var context_menu: PopupMenu = $ContextMenu

@onready var interaction_controller: InteractionController = (
	$MainLayout/TopArea/GameArea/GameCenter/GameWrapper/GameViewport/World/InteractionController
)

@onready var game_message_manager: GameMessageManager = (
	$GameMessageManager
)

@onready var look_message: Label = (
	$MainLayout/TopArea/GameArea/GameCenter/GameWrapper/LookMessage
)

@onready var look_message_timer: Timer = (
	$LookMessageTimer
)

@onready var ground_item_manager: GroundItemManager = (
	$MainLayout/TopArea/GameArea/GameCenter/GameWrapper/GameViewport/World/GroundItemManager
)

var current_context_type: StringName = &""
var current_context_target: Variant = null
# ============================================================
# INICIALIZAÇÃO
# ============================================================

func _ready() -> void:
	inventory_panel.item_context_requested.connect(
	_on_inventory_item_context_requested
)
	game_message_manager.message_added.connect(
		_on_game_message_added
	)
	look_message_timer.timeout.connect(
	_on_look_message_timeout
	)
	look_message.text = ""
	look_message.visible = false
	get_window().min_size = MIN_WINDOW_SIZE
	interaction_controller.context_requested.connect(
	_on_context_requested
	)
	
	inventory_panel.set_inventory(player.inventory)
	player.install_appearance_menu(self)
	context_menu.id_pressed.connect(
	_on_context_menu_id_pressed
	)
	

func _on_inventory_item_context_requested(
	item: ItemInstance,
	slot_index: int,
	screen_position: Vector2
) -> void:
	if item == null:
		return

	if item.data == null:
		return

	current_context_type = &"inventory_item"

	current_context_target = {
		"item": item,
		"slot_index": slot_index
	}

	show_inventory_item_context_menu(
		item.data.display_name,
		screen_position
	)
func show_inventory_item_context_menu(
	item_name: String,
	screen_position: Vector2
) -> void:
	context_menu.clear()

	context_menu.add_item(
		"Look",
		0
	)

	context_menu.add_item(
		"Drop",
		2
	)

	context_menu.position = Vector2i(
		screen_position
	)

	context_menu.popup()
# ============================================================
# INPUT DO MAPA
# ============================================================

func _input(event: InputEvent) -> void:
	if player.appearance_open:
		return
	# Por enquanto só precisamos encaminhar eventos do mouse.
	if not event is InputEventMouse:
		return

	# Ignora eventos fora da área visual do jogo.
	if not game_display.get_global_rect().has_point(event.position):
		return

	# Posição do mouse relativa ao GameDisplay.
	var local_position: Vector2 = (
		event.position
		- game_display.global_position
	)

	# Converte as coordenadas do GameDisplay para
	# a resolução interna fixa do SubViewport.
	var scale_factor := Vector2(
		float(game_viewport.size.x) / game_display.size.x,
		float(game_viewport.size.y) / game_display.size.y
	)

	var viewport_position: Vector2 = (
		local_position * scale_factor
	)

	# Duplica o evento para não modificar o evento
	# original utilizado pela interface.
	var viewport_event := (
		event.duplicate() as InputEventMouse
	)

	if viewport_event == null:
		return

	viewport_event.position = viewport_position
	viewport_event.global_position = viewport_position

	# Encaminha o mouse para o mundo renderizado
	# dentro do SubViewport.
	game_viewport.push_input(viewport_event, true)
	
func show_ground_item_context_menu(
	item_name: String,
	screen_position: Vector2
) -> void:
	context_menu.clear()

	context_menu.add_item(
		"Look",
		0
	)

	context_menu.add_item(
		"Send to inventory",
		1
	)

	context_menu.position = Vector2i(
		screen_position
	)

	context_menu.popup()


func show_static_context_menu(
	object_name: String,
	screen_position: Vector2
) -> void:
	context_menu.clear()

	context_menu.add_item(
		"Look",
		0
	)

	context_menu.position = Vector2i(
		screen_position
	)

	context_menu.popup()


func _on_context_menu_id_pressed(id: int) -> void:
	match id:
		0:
			_execute_look()

		1:
			_send_to_inventory()

		2:
			_drop_inventory_item()
			
func _on_context_requested(
	target_type: StringName,
	target: Variant,
	viewport_position: Vector2
) -> void:
	current_context_type = target_type
	current_context_target = target
	# Converte a posição do SubViewport para
	# a posição correspondente na interface.
	var scale_factor := Vector2(
		game_display.size.x / float(game_viewport.size.x),
		game_display.size.y / float(game_viewport.size.y)
	)

	var screen_position: Vector2 = (
		game_display.global_position
		+ viewport_position * scale_factor
	)

	match target_type:
		&"ground_item":
			var ground_target: Dictionary = target

			var item: ItemInstance = ground_target.get(
				"item"
			)

			if item == null:
				return

			if item.data == null:
				return

			show_ground_item_context_menu(
				item.data.display_name,
				screen_position
			)

		&"structure", &"ground_detail", &"ground_base":
			show_static_context_menu(
				"",
				screen_position
			)
			
func _on_game_message_added(
	message: String,
	type: GameMessageManager.MessageType
) -> void:
	if type != GameMessageManager.MessageType.LOOK:
		return

	look_message.text = message
	look_message.visible = true

	# start() também reinicia o Timer caso
	# outra mensagem chegue antes da anterior sumir.
	look_message_timer.start()
	
func _execute_look() -> void:
	if current_context_target == null:
		return

	match current_context_type:

		# ====================================================
		# GROUND ITEM
		# ====================================================

		&"ground_item":
			var ground_target: Dictionary = current_context_target

			var item: ItemInstance = ground_target.get(
				"item"
			)

			if item == null:
				return

			if item.data == null:
				return

			var message: String = item.data.look_description

			if message.is_empty():
				message = "You see %s." % item.data.display_name

			game_message_manager.add_message(
				message,
				GameMessageManager.MessageType.LOOK
			)


		# ====================================================
		# TILES ESTÁTICOS
		# ====================================================

# ====================================================
# TILES ESTÁTICOS
# ====================================================

		&"structure", &"ground_detail", &"ground_base":
			var target: Dictionary = current_context_target

			var tilemap: Node = target.get(
				"tilemap"
			)

			var cell: Vector2i = target.get(
				"cell",
				Vector2i.ZERO
			)

			if tilemap == null:
				return

			# Busca a descrição configurada no Custom Data.
			var description: String = (
				TileQuery.get_look_description(
					tilemap,
					cell
				)
			)

			# Busca o nome configurado no Custom Data.
			var look_name: String = (
				TileQuery.get_look_name(
					tilemap,
					cell
				)
			)

			# GroundBase sem look_name pode ter recebido
			# um nome genérico durante a seleção do contexto.
			if look_name.is_empty():
				look_name = target.get(
					"fallback_name",
					""
				)

			# Se não houver descrição específica,
			# cria uma descrição usando o nome.
			if description.is_empty():
				if look_name.is_empty():
					return

				description = "You see %s." % look_name

			game_message_manager.add_message(
				description,
				GameMessageManager.MessageType.LOOK
			)
		# ====================================================
		# INVENTORY ITEM
		# ====================================================

		&"inventory_item":
			var inventory_target: Dictionary = current_context_target

			var item: ItemInstance = inventory_target.get(
				"item"
			)

			if item == null:
				return

			if item.data == null:
				return

			var message: String = item.data.look_description

			if message.is_empty():
				message = "You see %s." % item.data.display_name

			game_message_manager.add_message(
				message,
				GameMessageManager.MessageType.LOOK
			)
func _on_look_message_timeout() -> void:
	look_message.text = ""
	look_message.visible = false
	
func _send_to_inventory() -> void:
	# ========================================================
	# VALIDA CONTEXTO
	# ========================================================

	# Esta ação só existe para GroundItem.
	if current_context_type != &"ground_item":
		return

	if current_context_target == null:
		return

	var target: Dictionary = current_context_target

	var item: ItemInstance = target.get("item")
	var cell: Vector2i = target.get(
		"cell",
		Vector2i.ZERO
	)

	if item == null:
		return

	if item.data == null:
		return


	# ========================================================
	# VALIDA ALCANCE
	# ========================================================

	if player == null:
		return

	if player.ground_layer == null:
		return

	var player_cell: Vector2i = (
		TileQuery.cell_for_tm_world(
			player.ground_layer,
			player.global_position
		)
	)

	var distance_x: int = abs(
		cell.x - player_cell.x
	)

	var distance_y: int = abs(
		cell.y - player_cell.y
	)

	# Pode pegar no próprio SQM ou nos 8 SQMs adjacentes.
	if distance_x > 1 or distance_y > 1:
		game_message_manager.add_message(
			"You are too far away.",
			GameMessageManager.MessageType.WARNING
		)
		return


	# ========================================================
	# CONFIRMA QUE O ITEM AINDA ESTÁ NO CHÃO
	# ========================================================

	var ground_item: GroundItem = (
		ground_item_manager.get_item(cell)
	)

	if ground_item == null:
		return

	# Garante que estamos pegando exatamente
	# o item que abriu o menu.
	if ground_item.item != item:
		return


	# ========================================================
	# ADICIONA AO INVENTÁRIO
	# ========================================================

	var added: bool = player.inventory.add_item(item)

	if not added:
		game_message_manager.add_message(
			"Your inventory is full.",
			GameMessageManager.MessageType.WARNING
		)
		return


	# ========================================================
	# REMOVE DO CHÃO
	# ========================================================

	# Só remove depois que o inventário aceitou.
	ground_item_manager.remove_item(cell)

	game_message_manager.add_message(
		"You picked up %s." % item.data.display_name,
		GameMessageManager.MessageType.INFO
	)


	# ========================================================
	# LIMPA O CONTEXTO
	# ========================================================

	current_context_type = &""
	current_context_target = null
	
func _drop_inventory_item() -> void:
	# ========================================================
	# VALIDA CONTEXTO
	# ========================================================

	if current_context_type != &"inventory_item":
		return

	if current_context_target == null:
		return

	var target: Dictionary = current_context_target

	var item: ItemInstance = target.get("item")
	var slot_index: int = target.get(
		"slot_index",
		-1
	)

	if item == null:
		return

	if item.data == null:
		return

	if player == null:
		return

	if not player.inventory.is_valid_slot(slot_index):
		return

	# Confirma que o item ainda está naquele slot.
	if player.inventory.get_item(slot_index) != item:
		return


	# ========================================================
	# DESCOBRE O SQM E O ANDAR DO PLAYER
	# ========================================================

	if player.ground_layer == null:
		return

	var ground_layer: TileMapLayer = player.ground_layer

	var floor_node: Node = ground_layer.get_parent()

	if floor_node == null:
		return

	var player_cell: Vector2i = (
		TileQuery.cell_for_tm_world(
			ground_layer,
			player.global_position
		)
	)


	# ========================================================
	# DESCOBRE O SQM À FRENTE
	# ========================================================

	var facing_direction: Vector2i = (
		player.get_facing_direction()
	)

	var front_cell: Vector2i = (
		player_cell + facing_direction
	)


	# ========================================================
	# ESCOLHE O DESTINO
	# ========================================================

	var drop_cell: Vector2i

	# Prioridade 1:
	# tenta deixar o item no SQM à frente.
	if _can_drop_item_at(
		front_cell,
		floor_node
	):
		drop_cell = front_cell

	# Prioridade 2:
	# se a frente estiver bloqueada, tenta o SQM do player.
	elif _can_drop_item_at(
		player_cell,
		floor_node
	):
		drop_cell = player_cell

	# Nenhum dos dois SQMs aceita GroundItem.
	else:
		game_message_manager.add_message(
			"There is no room to drop this item.",
			GameMessageManager.MessageType.WARNING
		)
		return


	# ========================================================
	# DESCOBRE O RENDERABLES DO ANDAR
	# ========================================================

	var renderables := floor_node.get_node_or_null(
		"Renderables"
	)

	if renderables == null:
		return


	# ========================================================
	# COLOCA NO CHÃO
	# ========================================================

	# Primeiro coloca no chão.
	# O inventário só será alterado se isso funcionar.
	var ground_item: GroundItem = (
		ground_item_manager.place_item(
			item,
			drop_cell,
			ground_layer,
			renderables
		)
	)

	if ground_item == null:
		game_message_manager.add_message(
			"You cannot drop this item here.",
			GameMessageManager.MessageType.WARNING
		)
		return


	# ========================================================
	# REMOVE DO INVENTÁRIO
	# ========================================================

	var removed_item: ItemInstance = (
		player.inventory.remove_item(slot_index)
	)

	if removed_item == null:
		# Segurança contra perda/duplicação:
		# se a remoção do inventário falhar,
		# desfaz o GroundItem recém-criado.
		ground_item_manager.remove_item(drop_cell)
		return


	# ========================================================
	# MENSAGEM
	# ========================================================

	game_message_manager.add_message(
		"You dropped %s." % item.data.display_name,
		GameMessageManager.MessageType.INFO
	)


	# ========================================================
	# LIMPA O CONTEXTO
	# ========================================================

	current_context_type = &""
	current_context_target = null
	
func _can_drop_item_at(
	cell: Vector2i,
	floor_node: Node
) -> bool:
	# ========================================================
	# PRECISA EXISTIR GROUND BASE
	# ========================================================

	var ground_base := floor_node.get_node_or_null(
		"GroundBase"
	)

	if ground_base == null:
		return false

	if not TileQuery.cell_has_any_tile(
		ground_base,
		cell
	):
		return false


	# ========================================================
	# GROUND BASE PODE BLOQUEAR DROP EXPLICITAMENTE
	# ========================================================

	if TileQuery.blocks_item_drop(
		ground_base,
		cell
	):
		return false


	# ========================================================
	# NÃO PODE EXISTIR OUTRO GROUND ITEM
	# ========================================================

	if ground_item_manager.has_item(cell):
		return false


	# ========================================================
	# STRUCTURES BLOQUEIAM DROP
	# ========================================================

	var structures := floor_node.get_node_or_null(
		"Renderables/Structures"
	)

	if (
		structures != null
		and TileQuery.cell_has_any_tile(
			structures,
			cell
		)
	):
		return false


	# ========================================================
	# GROUND DETAIL TAMBÉM PODE BLOQUEAR EXPLICITAMENTE
	# ========================================================

	var ground_detail := floor_node.get_node_or_null(
		"GroundDetail"
	)

	if (
		ground_detail != null
		and TileQuery.cell_has_any_tile(
			ground_detail,
			cell
		)
		and TileQuery.blocks_item_drop(
			ground_detail,
			cell
		)
	):
		return false


	return true
