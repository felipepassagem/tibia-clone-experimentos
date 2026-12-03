extends CharacterBody2D

@onready var floor_controller: PlayerFloorController = get_node_or_null("FloorController") as PlayerFloorController
@onready var player_visual: Node2D = get_node_or_null("PlayerVisual") as Node2D
@onready var movement: PlayerMovement = get_node_or_null("Movement") as PlayerMovement
@onready var occlusion_controller: OcclusionController = get_node_or_null("OcclusionController") as OcclusionController
@onready var player_animation: PlayerAnimation = get_node_or_null("PlayerAnimation") as PlayerAnimation
@onready var floor_manager: FloorManager = get_node_or_null("../../FloorManager") as FloorManager

const AppearanceMenu = preload("res://ui/appearance_menu.gd")
const TILE_SIZE := 32
const DIAG_FACTOR := 0.5

@export var tiles_per_second := 6.0
@export var speed_mult := 1.0

var appearance_open := false
var is_moving := false
var target_position := Vector2.ZERO
var inventory: Inventory

var current_floor: int:
	get:
		if floor_controller == null:
			return -1
		return floor_controller.current_floor
	set(value):
		if floor_controller != null:
			floor_controller.current_floor = value

var ground_layer: TileMapLayer:
	get:
		if floor_controller == null:
			return null
		return floor_controller.ground_layer

func _ready() -> void:
	inventory = Inventory.new()
	if get_viewport() == get_tree().root:
		install_appearance_menu(self)

	if floor_manager == null:
		push_warning("[PLAYER] FloorManager não encontrado.")
		return

	floor_manager.refresh_floors()

	if floor_controller == null:
		push_warning("[PLAYER] FloorController não encontrado.")
		return

	floor_controller.set_player(self)

	if movement != null:
		movement.set_player(self)

	if occlusion_controller != null:
		occlusion_controller.set_player(self)

	floor_controller.update_ground_layer()

	if floor_controller.ground_layer == null:
		push_warning("[PLAYER] GroundLayer não encontrado para floor %d." % current_floor)
		return

	global_position = global_position.snapped(Vector2(TILE_SIZE, TILE_SIZE))
	target_position = global_position

	var current_floor_node: CanvasItem = floor_manager.get_floor_by_logical(current_floor)

	if current_floor_node == null:
		push_warning("[PLAYER] Floor atual %d não encontrado." % current_floor)
		return

	z_index = current_floor_node.z_index
	floor_manager.apply_collision_for_floor(self, current_floor)
	update_floors_by_occlusion()


func _physics_process(delta: float) -> void:
	if movement != null:
		movement.tick_physics(delta)


func _process(_delta: float) -> void:
	if is_moving or appearance_open:
		return

	if Input.is_action_pressed("ui_shift"):
		if Input.is_action_just_pressed("ui_up"):
			rotate_in_place(Vector2.UP)
		elif Input.is_action_just_pressed("ui_down"):
			rotate_in_place(Vector2.DOWN)
		elif Input.is_action_just_pressed("ui_left"):
			rotate_in_place(Vector2.LEFT)
		elif Input.is_action_just_pressed("ui_right"):
			rotate_in_place(Vector2.RIGHT)


func install_appearance_menu(host: Node) -> void:
	var menu := AppearanceMenu.new()
	menu.name = "AppearanceMenu"
	menu.target = player_animation.anim
	menu.editing_changed.connect(func(editing: bool) -> void: appearance_open = editing)
	host.add_child(menu)


func _input(event: InputEvent) -> void:
	if appearance_open:
		return
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_PAGEUP:
				change_floor(1)
			KEY_PAGEDOWN:
				change_floor(-1)


func get_effective_tps() -> float:
	return tiles_per_second * speed_mult


func get_pixels_per_second(is_diagonal: bool) -> float:
	var px := TILE_SIZE * get_effective_tps()
	return px * DIAG_FACTOR if is_diagonal else px


func on_step_finished() -> void:
	update_floors_by_occlusion()

	if floor_controller != null:
		floor_controller.check_floor_transition()


func set_facing(dir: Vector2) -> void:
	if player_animation != null:
		player_animation.set_facing(dir)


func rotate_in_place(dir: Vector2) -> void:
	if player_animation != null:
		player_animation.rotate_in_place(dir)


func _anim_play_walk(dir: Vector2) -> void:
	if player_animation != null:
		player_animation.play_walk(dir)


func _anim_play_idle(dir: Vector2) -> void:
	if player_animation != null:
		player_animation.play_idle(dir)


func get_facing_direction() -> Vector2i:
	if player_animation == null:
		return Vector2i.DOWN

	return player_animation.get_facing_direction()


func change_floor(delta: int) -> void:
	if floor_controller != null:
		floor_controller.change_floor(delta)


func update_floors_by_occlusion() -> void:
	if occlusion_controller != null:
		occlusion_controller.update_occlusion()
