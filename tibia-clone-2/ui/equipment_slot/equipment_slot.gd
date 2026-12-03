extends Panel
class_name EquipmentSlot

enum SlotType {
	HELMET,
	ARMOR,
	GLOVES,
	BOOTS,
	TRINKET,
	MAIN_HAND,
	OFF_HAND,
	POTION
}

signal context_requested(
	slot: EquipmentSlot,
	item: ItemInstance,
	screen_position: Vector2
)

@export var slot_type: SlotType

@onready var slot_background: TextureRect = $SlotBackground
@onready var placeholder_icon: TextureRect = $PlaceholderIcon
@onready var item_icon: TextureRect = $ItemIcon

var item: ItemInstance
var is_enabled := true


func set_placeholder(texture: Texture2D) -> void:
	placeholder_icon.texture = texture


func set_item(new_item: ItemInstance) -> void:
	if not is_enabled:
		return

	item = new_item

	if item == null or item.data == null:
		clear_item()
		return

	if item.data.texture == null:
		clear_item()
		return

	var atlas_texture := AtlasTexture.new()
	atlas_texture.atlas = item.data.texture
	atlas_texture.region = Rect2(
		item.data.texture_region.position,
		item.data.texture_region.size
	)

	item_icon.texture = atlas_texture
	item_icon.visible = true
	placeholder_icon.visible = false
	slot_background.visible = true


func clear_item() -> void:
	item = null
	item_icon.texture = null
	item_icon.visible = false
	placeholder_icon.visible = true
	slot_background.visible = true


func set_enabled(value: bool) -> void:
	is_enabled = value
	mouse_filter = Control.MOUSE_FILTER_STOP if value else Control.MOUSE_FILTER_IGNORE
	modulate.a = 1.0 if value else 0.35
		
func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return

	if event.button_index != MOUSE_BUTTON_RIGHT or not event.pressed:
		return

	if not is_enabled or item == null:
		return

	context_requested.emit(
		self,
		item,
		get_global_mouse_position()
	)

	accept_event()
