extends CharacterBody2D

@onready var collision_shape: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
@onready var floor_controller: PlayerFloorController = get_node_or_null("FloorController") as PlayerFloorController
@onready var player_visual: Node2D = get_node_or_null("PlayerVisual") as Node2D
@onready var movement: PlayerMovement = get_node_or_null("Movement") as PlayerMovement
@onready var occlusion_controller: OcclusionController = get_node_or_null("OcclusionController") as OcclusionController
@onready var player_animation: PlayerAnimation = get_node_or_null("PlayerAnimation") as PlayerAnimation
@onready var floor_manager: FloorManager = get_node_or_null("../../FloorManager") as FloorManager

const AppearanceMenu = preload("res://ui/appearance_menu.gd")
const TILE_SIZE := 32
const DIAG_FACTOR := 0.5

enum ActionState {
	IDLE,
	WALKING,
	ATTACKING
}

@export var tiles_per_second := 6.0
@export var speed_mult := 1.0

var appearance_open := false
var action_state: ActionState = ActionState.IDLE
var target_position := Vector2.ZERO
var inventory: Inventory
var equipment: Equipment


func _ready() -> void:
	inventory = Inventory.new()
	equipment = Equipment.new()
	if get_viewport() == get_tree().root:
		install_appearance_menu(self)

	if floor_manager == null:
		push_warning("[PLAYER] FloorManager não encontrado.")
		return

	if floor_controller == null:
		push_warning("[PLAYER] FloorController não encontrado.")
		return

	floor_manager.refresh_floors()
	floor_controller.set_player(self)

	if movement != null:
		movement.set_player(self)

	if occlusion_controller != null:
		occlusion_controller.set_player(self)

	floor_controller.update_ground_layer()

	if floor_controller.ground_layer == null:
		push_warning("[PLAYER] GroundLayer não encontrado para floor %d." % floor_controller.current_floor)
		return

	target_position = global_position

	var current_floor_node: CanvasItem = floor_manager.get_floor_by_logical(floor_controller.current_floor)

	if current_floor_node == null:
		push_warning("[PLAYER] Floor atual %d não encontrado." % floor_controller.current_floor)
		return

	z_index = current_floor_node.z_index
	floor_manager.apply_collision_for_floor(self, floor_controller.current_floor)

	if occlusion_controller != null:
		occlusion_controller.update_occlusion()


func _physics_process(delta: float) -> void:
	if movement != null:
		movement.tick_physics(delta)


func _process(_delta: float) -> void:
	if not can_start_action() or player_animation == null:
		return

	if Input.is_action_pressed("ui_shift"):
		if Input.is_action_just_pressed("ui_up"):
			player_animation.rotate_in_place(Vector2.UP)
		elif Input.is_action_just_pressed("ui_down"):
			player_animation.rotate_in_place(Vector2.DOWN)
		elif Input.is_action_just_pressed("ui_left"):
			player_animation.rotate_in_place(Vector2.LEFT)
		elif Input.is_action_just_pressed("ui_right"):
			player_animation.rotate_in_place(Vector2.RIGHT)


func install_appearance_menu(host: Node) -> void:
	var menu := AppearanceMenu.new()
	menu.name = "AppearanceMenu"
	menu.target = player_animation.anim
	menu.editing_changed.connect(func(editing: bool) -> void: appearance_open = editing)
	host.add_child(menu)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and floor_controller != null:
		if not can_start_action():
			return

		match event.keycode:
			KEY_PAGEUP:
				floor_controller.change_floor(1)
			KEY_PAGEDOWN:
				floor_controller.change_floor(-1)


func get_collision_center_offset() -> Vector2:
	if collision_shape == null:
		return Vector2.ZERO

	return collision_shape.position


func get_effective_tps() -> float:
	return tiles_per_second * speed_mult


func get_pixels_per_second(is_diagonal: bool) -> float:
	var px := TILE_SIZE * get_effective_tps()
	return px * DIAG_FACTOR if is_diagonal else px


func can_start_action() -> bool:
	return action_state == ActionState.IDLE and not appearance_open


func on_step_finished() -> void:
	if occlusion_controller != null:
		occlusion_controller.update_occlusion()

	if floor_controller != null:
		floor_controller.check_floor_transition()
