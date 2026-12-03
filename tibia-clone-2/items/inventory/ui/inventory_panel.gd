class_name InventoryPanel
extends PanelContainer

const INVENTORY_SLOT_SCENE: PackedScene = preload(
	"res://items/inventory/ui/inventory_slot.tscn"
)

const INVENTORY_PLACEHOLDER: Texture2D = preload(
	"res://assets/ui/inventory/placeholders/inventory_placeholder.png"
)

@onready var inventory_grid: GridContainer = $InventoryGrid

var inventory: Inventory
var slot_nodes: Array[InventorySlot] = []

signal item_context_requested(
	item: ItemInstance,
	slot_index: int,
	screen_position: Vector2
)


func _ready() -> void:
	create_slots()


func set_inventory(new_inventory: Inventory) -> void:
	if inventory != null and inventory.changed.is_connected(_on_inventory_changed):
		inventory.changed.disconnect(_on_inventory_changed)

	inventory = new_inventory

	if inventory != null:
		inventory.changed.connect(_on_inventory_changed)

	create_slots()


func _on_inventory_changed() -> void:
	refresh()


func create_slots() -> void:
	for child in inventory_grid.get_children():
		child.queue_free()

	slot_nodes.clear()

	var slot_count: int = 8

	if inventory != null:
		slot_count = inventory.slots.size()

	for i in range(slot_count):
		var slot := INVENTORY_SLOT_SCENE.instantiate() as InventorySlot

		if slot == null:
			push_warning("[INVENTORY UI] Falha ao criar slot %d." % i)
			continue

		slot.slot_index = i
		slot.set_placeholder(INVENTORY_PLACEHOLDER)

		inventory_grid.add_child(slot)
		slot_nodes.append(slot)

		slot.context_requested.connect(_on_slot_context_requested)

	refresh()


func refresh() -> void:
	if inventory == null:
		for slot in slot_nodes:
			slot.set_item(null)
		return

	for i in range(slot_nodes.size()):
		var item: ItemInstance = inventory.get_item(i)
		slot_nodes[i].set_item(item)


func _on_slot_context_requested(
	item: ItemInstance,
	slot_index: int,
	screen_position: Vector2
) -> void:
	item_context_requested.emit(
		item,
		slot_index,
		screen_position
	)
