class_name Equipment
extends RefCounted

enum SlotType {
	HELMET,
	ARMOR,
	GLOVES,
	BOOTS,
	TRINKET,
	MAIN_HAND,
	OFF_HAND,
	POTION_1,
	POTION_2,
	POTION_3,
	POTION_4
}

signal changed

var slots: Dictionary = {}


func _init() -> void:
	for slot_type in SlotType.values():
		slots[slot_type] = null


func get_item(slot_type: SlotType) -> ItemInstance:
	return slots.get(slot_type)


func set_item(slot_type: SlotType, item: ItemInstance) -> void:
	slots[slot_type] = item
	changed.emit()


func remove_item(slot_type: SlotType) -> ItemInstance:
	var item: ItemInstance = slots.get(slot_type)
	slots[slot_type] = null
	changed.emit()
	return item


func is_empty(slot_type: SlotType) -> bool:
	return slots.get(slot_type) == null
