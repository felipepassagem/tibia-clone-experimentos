extends Panel
class_name EquipmentPanel

@onready var helmet_slot: EquipmentSlot = %HelmetSlot
@onready var armor_slot: EquipmentSlot = %ArmorSlot
@onready var gloves_slot: EquipmentSlot = %GlovesSlot
@onready var boots_slot: EquipmentSlot = %BootsSlot
@onready var trinket_slot: EquipmentSlot = %TrinketSlot
@onready var main_hand_slot: EquipmentSlot = %MainHandSlot
@onready var off_hand_slot: EquipmentSlot = %OffHandSlot

@onready var potion_slot_1: EquipmentSlot = %PotionSlot1
@onready var potion_slot_2: EquipmentSlot = %PotionSlot2
@onready var potion_slot_3: EquipmentSlot = %PotionSlot3
@onready var potion_slot_4: EquipmentSlot = %PotionSlot4

var helmet_placeholder: Texture2D = preload("res://assets/ui/equipment/placeholders/helmet_placeholder.png")
var armor_placeholder: Texture2D = preload("res://assets/ui/equipment/placeholders/armor_placeholder.png")
var mainhand_placeholder: Texture2D = preload("res://assets/ui/equipment/placeholders/mainhand_placeholder.png")
var offhand_placeholder: Texture2D = preload("res://assets/ui/equipment/placeholders/offhand_placeholder.png")
var gloves_placeholder: Texture2D = preload("res://assets/ui/equipment/placeholders/gloves_placeholder.png")
var boots_placeholder: Texture2D = preload("res://assets/ui/equipment/placeholders/boots_placeholder.png")
var trinket_placeholder: Texture2D = preload("res://assets/ui/equipment/placeholders/trinket_placeholder.png")
var potion_placeholder: Texture2D = preload("res://assets/ui/equipment/placeholders/potion_placeholder.png")

var equipment: Equipment

signal item_context_requested(
	slot: EquipmentSlot,
	item: ItemInstance,
	screen_position: Vector2
)

func _ready() -> void:
	helmet_slot.set_placeholder(helmet_placeholder)
	armor_slot.set_placeholder(armor_placeholder)
	main_hand_slot.set_placeholder(mainhand_placeholder)
	off_hand_slot.set_placeholder(offhand_placeholder)
	gloves_slot.set_placeholder(gloves_placeholder)
	boots_slot.set_placeholder(boots_placeholder)
	trinket_slot.set_placeholder(trinket_placeholder)

	for slot in _get_potion_slots():
		slot.set_placeholder(potion_placeholder)

	for slot in _get_all_slots():
		slot.context_requested.connect(_on_slot_context_requested)

	refresh()


func set_equipment(new_equipment: Equipment) -> void:
	if equipment != null and equipment.changed.is_connected(_on_equipment_changed):
		equipment.changed.disconnect(_on_equipment_changed)

	equipment = new_equipment

	if equipment != null:
		equipment.changed.connect(_on_equipment_changed)

	refresh()


func _on_equipment_changed() -> void:
	refresh()


func refresh() -> void:
	if equipment == null:
		_clear_slots()
		return

	helmet_slot.set_item(equipment.get_item(Equipment.SlotType.HELMET))
	armor_slot.set_item(equipment.get_item(Equipment.SlotType.ARMOR))
	gloves_slot.set_item(equipment.get_item(Equipment.SlotType.GLOVES))
	boots_slot.set_item(equipment.get_item(Equipment.SlotType.BOOTS))
	trinket_slot.set_item(equipment.get_item(Equipment.SlotType.TRINKET))
	main_hand_slot.set_item(equipment.get_item(Equipment.SlotType.MAIN_HAND))
	off_hand_slot.set_item(equipment.get_item(Equipment.SlotType.OFF_HAND))

	potion_slot_1.set_item(equipment.get_item(Equipment.SlotType.POTION_1))
	potion_slot_2.set_item(equipment.get_item(Equipment.SlotType.POTION_2))
	potion_slot_3.set_item(equipment.get_item(Equipment.SlotType.POTION_3))
	potion_slot_4.set_item(equipment.get_item(Equipment.SlotType.POTION_4))
	_update_off_hand_state()

func set_potion_slot_count(count: int) -> void:
	var slots := _get_potion_slots()
	count = clampi(count, 0, slots.size())

	for i in range(slots.size()):
		slots[i].set_enabled(i < count)


func _clear_slots() -> void:
	helmet_slot.clear_item()
	armor_slot.clear_item()
	gloves_slot.clear_item()
	boots_slot.clear_item()
	trinket_slot.clear_item()
	main_hand_slot.clear_item()
	off_hand_slot.clear_item()

	for slot in _get_potion_slots():
		slot.clear_item()


func _get_potion_slots() -> Array[EquipmentSlot]:
	return [
		potion_slot_1,
		potion_slot_2,
		potion_slot_3,
		potion_slot_4
	]
	
func _on_slot_context_requested(
	slot: EquipmentSlot,
	item: ItemInstance,
	screen_position: Vector2
) -> void:
	item_context_requested.emit(
		slot,
		item,
		screen_position
	)
	
func _get_all_slots() -> Array[EquipmentSlot]:
	return [
		helmet_slot,
		armor_slot,
		gloves_slot,
		boots_slot,
		trinket_slot,
		main_hand_slot,
		off_hand_slot,
		potion_slot_1,
		potion_slot_2,
		potion_slot_3,
		potion_slot_4
	]
	
func _update_off_hand_state() -> void:
	if equipment == null:
		off_hand_slot.set_enabled(true)
		return

	var main_hand_item: ItemInstance = equipment.get_item(
		Equipment.SlotType.MAIN_HAND
	)

	var blocked := (
		main_hand_item != null
		and main_hand_item.data != null
		and main_hand_item.data.two_handed
	)

	off_hand_slot.set_enabled(not blocked)
