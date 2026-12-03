class_name InventorySlot
extends PanelContainer

@onready var item_icon: TextureRect = $ItemIcon

var item: ItemInstance
var slot_index: int = -1
var placeholder_texture: Texture2D

signal context_requested(
	item: ItemInstance,
	slot_index: int,
	screen_position: Vector2
)


func _ready() -> void:
	update_visual()


func set_placeholder(texture: Texture2D) -> void:
	placeholder_texture = texture

	if is_node_ready():
		update_visual()


func set_item(new_item: ItemInstance) -> void:
	item = new_item

	if is_node_ready():
		update_visual()


func update_visual() -> void:
	if item == null or item.data == null:
		_show_placeholder()
		return

	if item.data.texture == null:
		_show_placeholder()
		return

	var atlas_texture := AtlasTexture.new()
	atlas_texture.atlas = item.data.texture
	atlas_texture.region = Rect2(
		item.data.texture_region.position,
		item.data.texture_region.size
	)

	item_icon.texture = atlas_texture
	item_icon.modulate = Color.WHITE


func _show_placeholder() -> void:
	item_icon.texture = placeholder_texture
	item_icon.modulate = Color(1.0, 1.0, 1.0, 0.45)


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return

	if event.button_index != MOUSE_BUTTON_RIGHT or not event.pressed:
		return

	if item == null:
		return

	context_requested.emit(
		item,
		slot_index,
		get_global_mouse_position()
	)

	accept_event()
