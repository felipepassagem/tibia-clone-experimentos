extends Node2D
class_name StairTeleport

@export var floor: int = 0
@export var floor_delta: int = 1
@export var cell_offset: Vector2i = Vector2i(0, -1)
@export var tile_size: int = 32
@export var debug_visible: bool = true
var can_trigger := true


func setup(p_floor: int, p_floor_delta: int, p_offset: Vector2i) -> void:
	floor = p_floor
	floor_delta = p_floor_delta
	cell_offset = p_offset
	setup_collision_layer()


func _ready() -> void:
	z_index = 999999
	z_as_relative = false
	setup_collision_layer()
	create_debug_marker()
	#print("[STAIR READY] path=", get_path(), " name=", name, " floor=", floor, " pos=", global_position)


func create_debug_marker() -> void:
	if not debug_visible:
		return

	var label := Label.new()
	label.text = "STAIR\nF:%s" % floor
	label.position = Vector2(-8, -32)
	label.z_index = 999999
	label.z_as_relative = false
	add_child(label)

	var marker := ColorRect.new()
	marker.size = Vector2(32, 32)
	marker.color = Color(1, 0, 0, 0.6)
	marker.z_index = 999998
	marker.z_as_relative = false
	add_child(marker)
	
func setup_collision_layer() -> void:
	var physics_layer: int = 16 + floor

	var area := $Area2D as Area2D
	area.collision_layer = 1 << (physics_layer - 1)
	area.collision_mask = 1 << (physics_layer - 1)
	#area.collision_mask = 0xFFFFFFFF

	#print("[STAIR MASK] floor=", floor, " physics_layer=", physics_layer)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if not can_trigger:
		return

	var body_floor = body.get("current_floor")
	if body_floor == null:
		return

	#if body_floor != floor:
		#print("[STAIR] ignorada. body_floor=", body_floor, " stair_floor=", floor)
		#return

	can_trigger = false

	var current_cell := Vector2i(
		floori(body.global_position.x / tile_size),
		floori(body.global_position.y / tile_size)
	)

	var target_cell := current_cell + cell_offset
	var target_pos := Vector2(target_cell.x * tile_size, target_cell.y * tile_size)

	body.global_position = target_pos

	if "target_position" in body:
		body.target_position = target_pos

	if "is_moving" in body:
		body.is_moving = false

	if body.has_method("change_floor"):
		body.change_floor(floor_delta)
	else:
		body.set("current_floor", body_floor + floor_delta)

	#print("[STAIR] entidade=", body.name, " floor_delta=", floor_delta, " target_cell=", target_cell)

	await get_tree().create_timer(0.2).timeout
	can_trigger = true
