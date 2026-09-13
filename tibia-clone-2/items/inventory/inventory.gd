class_name Inventory
extends RefCounted
signal changed
const SLOT_COUNT: int = 8

var slots: Array[ItemInstance] = []


func _init() -> void:
	slots.resize(SLOT_COUNT)


func get_item(slot_index: int) -> ItemInstance:
	if not is_valid_slot(slot_index):
		return null

	return slots[slot_index]


func set_item(
	slot_index: int,
	item: ItemInstance
) -> bool:
	if not is_valid_slot(slot_index):
		return false

	slots[slot_index] = item
	changed.emit()

	return true


func remove_item(slot_index: int) -> ItemInstance:
	if not is_valid_slot(slot_index):
		return null

	var item: ItemInstance = slots[slot_index]

	if item == null:
		return null

	slots[slot_index] = null
	changed.emit()

	return item


func find_empty_slot() -> int:
	for i in range(slots.size()):
		if slots[i] == null:
			return i

	return -1


func add_item(item: ItemInstance) -> bool:
	if item == null:
		return false

	var empty_slot: int = find_empty_slot()

	if empty_slot == -1:
		return false

	slots[empty_slot] = item
	changed.emit()
	return true


func is_valid_slot(slot_index: int) -> bool:
	return (
		slot_index >= 0
		and slot_index < slots.size()
	)
