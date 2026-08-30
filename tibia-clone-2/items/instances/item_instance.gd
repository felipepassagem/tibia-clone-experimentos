class_name ItemInstance
extends RefCounted


var data: ItemData
var quantity: int = 1


func _init(
	item_data: ItemData,
	item_quantity: int = 1
) -> void:
	data = item_data
	quantity = item_quantity
