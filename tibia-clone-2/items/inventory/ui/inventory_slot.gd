class_name InventorySlot
extends PanelContainer

@onready var item_icon: TextureRect = $ItemIcon

var item: ItemInstance
var slot_index: int = -1

signal context_requested(
	item: ItemInstance,
	slot_index: int,
	screen_position: Vector2
)


func _ready() -> void:
	update_visual()


# Define qual item este slot deve exibir.
func set_item(new_item: ItemInstance) -> void:
	item = new_item

	if is_node_ready():
		update_visual()


# Atualiza a aparência do slot.
func update_visual() -> void:
	if item == null or item.data == null:
		_clear_visual()
		return

	if item.data.texture == null:
		_clear_visual()
		return

	# AtlasTexture permite mostrar somente a região do item
	# quando vários itens compartilham uma spritesheet.
	var atlas_texture := AtlasTexture.new()

	atlas_texture.atlas = item.data.texture
	atlas_texture.region = Rect2(
		item.data.texture_region.position,
		item.data.texture_region.size
	)

	item_icon.texture = atlas_texture


func _clear_visual() -> void:
	item_icon.texture = null
	
func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return

	if event.button_index != MOUSE_BUTTON_RIGHT:
		return

	if not event.pressed:
		return

	# Slot vazio não abre menu.
	if item == null:
		return

	context_requested.emit(
		item,
		slot_index,
		get_global_mouse_position()
	)

	accept_event()
