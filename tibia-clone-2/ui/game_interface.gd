extends Control

const MIN_WINDOW_SIZE := Vector2i(1600, 752)

@onready var inventory_panel: InventoryPanel = $MainLayout/TopArea/RightSidebar/SidebarContent/InventoryPanel
@onready var player = $MainLayout/TopArea/GameArea/GameCenter/GameWrapper/GameViewport/World/Entities/Player
@onready var game_viewport: SubViewport = $MainLayout/TopArea/GameArea/GameCenter/GameWrapper/GameViewport
@onready var game_display: TextureRect = $MainLayout/TopArea/GameArea/GameCenter/GameWrapper/GameDisplay
@onready var context_menu: PopupMenu = $ContextMenu
@onready var interaction_controller: InteractionController = $MainLayout/TopArea/GameArea/GameCenter/GameWrapper/GameViewport/World/InteractionController
@onready var game_message_manager: GameMessageManager = $GameMessageManager
@onready var look_message: Label = $MainLayout/TopArea/GameArea/GameCenter/GameWrapper/LookMessage
@onready var look_message_timer: Timer = $LookMessageTimer
@onready var ground_item_manager: GroundItemManager = $MainLayout/TopArea/GameArea/GameCenter/GameWrapper/GameViewport/World/GroundItemManager
@onready var equipment_panel: EquipmentPanel = $MainLayout/TopArea/RightSidebar/SidebarContent/EquipmentPanel


var current_context_type: StringName = &""
var current_context_target: Variant = null


func _ready() -> void:
	inventory_panel.item_context_requested.connect(_on_inventory_item_context_requested)
	equipment_panel.set_equipment(player.equipment)
	game_message_manager.message_added.connect(_on_game_message_added)
	look_message_timer.timeout.connect(_on_look_message_timeout)
	interaction_controller.context_requested.connect(_on_context_requested)
	context_menu.id_pressed.connect(_on_context_menu_id_pressed)
	equipment_panel.item_context_requested.connect(_on_equipment_item_context_requested)
	context_menu.hide()

	look_message.text = ""
	look_message.visible = false
	get_window().min_size = MIN_WINDOW_SIZE
	inventory_panel.set_inventory(player.inventory)
	player.install_appearance_menu(self)


func _input(event: InputEvent) -> void:
	if player.appearance_open:
		return
	if event is InputEventKey and event.keycode in [KEY_PAGEUP, KEY_PAGEDOWN]:
		game_viewport.push_input(event)
		return
	if not event is InputEventMouse:
		return

	if not game_display.get_global_rect().has_point(event.position):
		return

	var local_position: Vector2 = event.position - game_display.global_position
	var scale_factor := Vector2(float(game_viewport.size.x) / game_display.size.x, float(game_viewport.size.y) / game_display.size.y)
	var viewport_position: Vector2 = local_position * scale_factor
	var viewport_event := event.duplicate() as InputEventMouse

	if viewport_event == null:
		return

	viewport_event.position = viewport_position
	viewport_event.global_position = viewport_position
	game_viewport.push_input(viewport_event, true)


func _on_inventory_item_context_requested(item: ItemInstance, slot_index: int, screen_position: Vector2) -> void:
	if item == null or item.data == null:
		return

	current_context_type = &"inventory_item"
	current_context_target = {
		"item": item,
		"slot_index": slot_index
	}

	show_inventory_item_context_menu(item.data, screen_position)


func show_inventory_item_context_menu(item_data: ItemData, screen_position: Vector2) -> void:
	context_menu.clear()
	context_menu.add_item("Look", 0)

	if item_data != null and item_data.equippable:
		context_menu.add_item("Equip", 3)

	context_menu.add_item("Drop", 2)
	context_menu.position = Vector2i(screen_position)
	context_menu.popup()


func show_ground_item_context_menu(screen_position: Vector2) -> void:
	context_menu.clear()
	context_menu.add_item("Look", 0)
	context_menu.add_item("Send to inventory", 1)
	context_menu.position = Vector2i(screen_position)
	context_menu.popup()


func show_static_context_menu(screen_position: Vector2) -> void:
	context_menu.clear()
	context_menu.add_item("Look", 0)
	context_menu.position = Vector2i(screen_position)
	context_menu.popup()


func _on_context_menu_id_pressed(id: int) -> void:
	match id:
		0:
			_execute_look()
		1:
			_send_to_inventory()
		2:
			_drop_inventory_item()
		3:
			_equip_inventory_item()
		4:
			_unequip_item()

func _unequip_item() -> void:
	if current_context_type != &"equipment_item" or current_context_target == null:
		return

	if player == null or player.equipment == null or player.inventory == null:
		return

	var target: Dictionary = current_context_target
	var slot: EquipmentSlot = target.get("slot")
	var item: ItemInstance = target.get("item")

	if slot == null or item == null or item.data == null:
		return

	var equipment_slot: int = _get_equipment_slot_from_ui_slot(slot)

	if equipment_slot == -1:
		return

	if player.equipment.get_item(equipment_slot) != item:
		return

	if not player.inventory.add_item(item):
		game_message_manager.add_message(
			"Your inventory is full.",
			GameMessageManager.MessageType.WARNING
		)
		return

	player.equipment.remove_item(equipment_slot)

	game_message_manager.add_message(
		"You unequipped %s." % item.data.display_name,
		GameMessageManager.MessageType.INFO
	)

	_clear_context()
	
func _get_equipment_slot_from_ui_slot(slot: EquipmentSlot) -> int:
	match slot.slot_type:
		EquipmentSlot.SlotType.HELMET:
			return Equipment.SlotType.HELMET

		EquipmentSlot.SlotType.ARMOR:
			return Equipment.SlotType.ARMOR

		EquipmentSlot.SlotType.GLOVES:
			return Equipment.SlotType.GLOVES

		EquipmentSlot.SlotType.BOOTS:
			return Equipment.SlotType.BOOTS

		EquipmentSlot.SlotType.TRINKET:
			return Equipment.SlotType.TRINKET

		EquipmentSlot.SlotType.MAIN_HAND:
			return Equipment.SlotType.MAIN_HAND

		EquipmentSlot.SlotType.OFF_HAND:
			return Equipment.SlotType.OFF_HAND

	return -1	
	
func _equip_inventory_item() -> void:
	if current_context_type != &"inventory_item" or current_context_target == null:
		return

	if player == null or player.equipment == null or player.inventory == null:
		return

	var target: Dictionary = current_context_target
	var item: ItemInstance = target.get("item")
	var slot_index: int = target.get("slot_index", -1)

	if item == null or item.data == null:
		return

	if not item.data.equippable:
		return

	if not player.inventory.is_valid_slot(slot_index):
		return

	if player.inventory.get_item(slot_index) != item:
		return
	var equipment_slot: int = _get_equipment_slot(item.data)

	if equipment_slot == -1:
		game_message_manager.add_message(
			"This item cannot be equipped here.",
			GameMessageManager.MessageType.WARNING
		)
		return

	if equipment_slot == Equipment.SlotType.OFF_HAND:
		var main_hand_item: ItemInstance = player.equipment.get_item(
			Equipment.SlotType.MAIN_HAND
		)

		if (
			main_hand_item != null
			and main_hand_item.data != null
			and main_hand_item.data.two_handed
		):
			game_message_manager.add_message(
				"You cannot equip an off-hand item while using a two-handed weapon.",
				GameMessageManager.MessageType.WARNING
			)
			return

	if item.data.two_handed:
		if not _equip_two_handed_item(item, slot_index):
			return
	else:
		if not _equip_single_slot_item(item, slot_index, equipment_slot):
			return
	
func _equip_single_slot_item(
	item: ItemInstance,
	inventory_slot: int,
	equipment_slot: int
) -> bool:
	var equipped_item: ItemInstance = player.equipment.get_item(equipment_slot)

	if equipped_item != null:
		if not player.inventory.set_item(inventory_slot, equipped_item):
			return false
	else:
		if player.inventory.remove_item(inventory_slot) == null:
			return false

	player.equipment.set_item(equipment_slot, item)
	return true

func _equip_two_handed_item(
	item: ItemInstance,
	inventory_slot: int
) -> bool:
	var main_hand_item: ItemInstance = player.equipment.get_item(
		Equipment.SlotType.MAIN_HAND
	)

	var off_hand_item: ItemInstance = player.equipment.get_item(
		Equipment.SlotType.OFF_HAND
	)

	if off_hand_item != null:
		var empty_slot: int = player.inventory.find_empty_slot()

		if empty_slot == -1:
			game_message_manager.add_message(
				"Your inventory is full.",
				GameMessageManager.MessageType.WARNING
			)
			return false

		player.inventory.set_item(empty_slot, off_hand_item)
		player.equipment.remove_item(Equipment.SlotType.OFF_HAND)

	if main_hand_item != null:
		player.inventory.set_item(inventory_slot, main_hand_item)
	else:
		if player.inventory.remove_item(inventory_slot) == null:
			return false

	player.equipment.set_item(
		Equipment.SlotType.MAIN_HAND,
		item
	)

	return true
	
func _get_equipment_slot(item_data: ItemData) -> int:
	match item_data.equipment_slot:
		ItemData.EquipmentSlotType.HELMET:
			return Equipment.SlotType.HELMET

		ItemData.EquipmentSlotType.ARMOR:
			return Equipment.SlotType.ARMOR

		ItemData.EquipmentSlotType.GLOVES:
			return Equipment.SlotType.GLOVES

		ItemData.EquipmentSlotType.BOOTS:
			return Equipment.SlotType.BOOTS

		ItemData.EquipmentSlotType.TRINKET:
			return Equipment.SlotType.TRINKET

		ItemData.EquipmentSlotType.MAIN_HAND:
			return Equipment.SlotType.MAIN_HAND

		ItemData.EquipmentSlotType.OFF_HAND:
			return Equipment.SlotType.OFF_HAND

	return -1
	
	
func _on_context_requested(target_type: StringName, target: Variant, viewport_position: Vector2) -> void:
	current_context_type = target_type
	current_context_target = target

	var scale_factor := Vector2(game_display.size.x / float(game_viewport.size.x), game_display.size.y / float(game_viewport.size.y))
	var screen_position: Vector2 = game_display.global_position + viewport_position * scale_factor

	match target_type:
		&"ground_item":
			var ground_target: Dictionary = target
			var item: ItemInstance = ground_target.get("item")

			if item == null or item.data == null:
				return

			show_ground_item_context_menu(screen_position)

		&"structure", &"ground_detail", &"ground_base":
			show_static_context_menu(screen_position)


func _on_game_message_added(message: String, type: GameMessageManager.MessageType) -> void:
	if type != GameMessageManager.MessageType.LOOK:
		return

	look_message.text = message
	look_message.visible = true
	look_message_timer.start()


func _on_look_message_timeout() -> void:
	look_message.text = ""
	look_message.visible = false


func _execute_look() -> void:
	if current_context_target == null:
		return

	match current_context_type:
		&"ground_item":
			var target: Dictionary = current_context_target
			var item: ItemInstance = target.get("item")

			if item == null or item.data == null:
				return

			var message: String = item.data.look_description

			if message.is_empty():
				message = "You see %s." % item.data.display_name

			game_message_manager.add_message(
				message,
				GameMessageManager.MessageType.LOOK
			)

		&"structure", &"ground_detail", &"ground_base":
			var target: Dictionary = current_context_target
			var tilemap: Node = target.get("tilemap")
			var cell: Vector2i = target.get("cell", Vector2i.ZERO)

			if tilemap == null:
				return

			var description: String = TileQuery.get_look_description(tilemap, cell)
			var look_name: String = TileQuery.get_look_name(tilemap, cell)

			if look_name.is_empty():
				look_name = target.get("fallback_name", "")

			if description.is_empty():
				if look_name.is_empty():
					return

				description = "You see %s." % look_name

			game_message_manager.add_message(
				description,
				GameMessageManager.MessageType.LOOK
			)

		&"inventory_item", &"equipment_item":
			var target: Dictionary = current_context_target
			var item: ItemInstance = target.get("item")

			if item == null or item.data == null:
				return

			var message: String = item.data.look_description

			if message.is_empty():
				message = "You see %s." % item.data.display_name

			game_message_manager.add_message(
				message,
				GameMessageManager.MessageType.LOOK
			)

func _send_to_inventory() -> void:
	if current_context_type != &"ground_item" or current_context_target == null:
		return

	var target: Dictionary = current_context_target
	var item: ItemInstance = target.get("item")
	var cell: Vector2i = target.get("cell", Vector2i.ZERO)

	if item == null or item.data == null:
		return

	var ground_layer: TileMapLayer = _get_player_ground_layer()

	if ground_layer == null:
		return

	var player_cell: Vector2i = TileQuery.cell_for_tm_world(ground_layer, player.global_position)
	var distance_x: int = abs(cell.x - player_cell.x)
	var distance_y: int = abs(cell.y - player_cell.y)

	if distance_x > 1 or distance_y > 1:
		game_message_manager.add_message("You are too far away.", GameMessageManager.MessageType.WARNING)
		return

	var ground_item: GroundItem = ground_item_manager.get_item(cell)

	if ground_item == null or ground_item.item != item:
		return

	if not player.inventory.add_item(item):
		game_message_manager.add_message("Your inventory is full.", GameMessageManager.MessageType.WARNING)
		return

	ground_item_manager.remove_item(cell)
	game_message_manager.add_message("You picked up %s." % item.data.display_name, GameMessageManager.MessageType.INFO)
	_clear_context()


func _drop_inventory_item() -> void:
	if current_context_type != &"inventory_item" or current_context_target == null:
		return

	var target: Dictionary = current_context_target
	var item: ItemInstance = target.get("item")
	var slot_index: int = target.get("slot_index", -1)

	if item == null or item.data == null or player == null:
		return

	if player.player_animation == null:
		return

	if not player.inventory.is_valid_slot(slot_index):
		return

	if player.inventory.get_item(slot_index) != item:
		return

	var ground_layer: TileMapLayer = _get_player_ground_layer()

	if ground_layer == null:
		return

	var floor_node: Node = ground_layer.get_parent()

	if floor_node == null:
		return

	var player_cell: Vector2i = TileQuery.cell_for_tm_world(ground_layer, player.global_position)
	var facing_direction: Vector2i = player.player_animation.get_facing_direction()
	var front_cell: Vector2i = player_cell + facing_direction
	var drop_cell: Vector2i

	if _can_drop_item_at(front_cell, floor_node):
		drop_cell = front_cell
	elif _can_drop_item_at(player_cell, floor_node):
		drop_cell = player_cell
	else:
		game_message_manager.add_message("There is no room to drop this item.", GameMessageManager.MessageType.WARNING)
		return

	var renderables := floor_node.get_node_or_null("Renderables")

	if renderables == null:
		return

	var ground_item: GroundItem = ground_item_manager.place_item(item, drop_cell, ground_layer, renderables)

	if ground_item == null:
		game_message_manager.add_message("You cannot drop this item here.", GameMessageManager.MessageType.WARNING)
		return

	var removed_item: ItemInstance = player.inventory.remove_item(slot_index)

	if removed_item == null:
		ground_item_manager.remove_item(drop_cell)
		return

	game_message_manager.add_message("You dropped %s." % item.data.display_name, GameMessageManager.MessageType.INFO)
	_clear_context()


func _can_drop_item_at(cell: Vector2i, floor_node: Node) -> bool:
	var ground_base := floor_node.get_node_or_null("GroundBase")

	if ground_base == null or not TileQuery.cell_has_any_tile(ground_base, cell):
		return false

	if TileQuery.blocks_item_drop(ground_base, cell):
		return false

	if ground_item_manager.has_item(cell):
		return false

	var structures := floor_node.get_node_or_null("Renderables/Structures")

	if structures != null and TileQuery.cell_has_any_tile(structures, cell):
		return false

	var ground_detail := floor_node.get_node_or_null("GroundDetail")

	if ground_detail != null and TileQuery.cell_has_any_tile(ground_detail, cell) and TileQuery.blocks_item_drop(ground_detail, cell):
		return false

	return true


func _get_player_ground_layer() -> TileMapLayer:
	if player == null or player.floor_controller == null:
		return null

	return player.floor_controller.ground_layer


func _clear_context() -> void:
	current_context_type = &""
	current_context_target = null

func _on_equipment_item_context_requested(
	slot: EquipmentSlot,
	item: ItemInstance,
	screen_position: Vector2
) -> void:
	if item == null or item.data == null:
		return

	current_context_type = &"equipment_item"
	current_context_target = {
		"slot": slot,
		"item": item
	}

	show_equipment_item_context_menu(screen_position)
	
func show_equipment_item_context_menu(screen_position: Vector2) -> void:
	context_menu.clear()
	context_menu.add_item("Look", 0)
	context_menu.add_item("Unequip", 4)
	context_menu.position = Vector2i(screen_position)
	context_menu.popup()
