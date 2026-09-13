extends CharacterBody2D

#@export var anim_path: NodePath
@export var player_visual_path: NodePath
@export var remote_to_visual_path: NodePath
@export var floor_manager_path: NodePath

@onready var movement: Node = find_child("Movement", true, false)
@onready var player_visual: Node2D = get_node_or_null(player_visual_path) as Node2D
@onready var remote_to_visual: RemoteTransform2D = get_node_or_null(remote_to_visual_path) as RemoteTransform2D
@onready var floor_manager: FloorManager = get_node_or_null(floor_manager_path)
@onready var occlusion_controller: OcclusionController = get_node_or_null("OcclusionController") as OcclusionController
@onready var player_animation: PlayerAnimation = (get_node_or_null("PlayerAnimation") as PlayerAnimation)
const TILE_SIZE := 32
const DIAG_FACTOR := 0.5



@export var tiles_per_second := 6.0
@export var speed_mult := 1.0
@export var current_floor: int = 24
@export var ground_layer: TileMapLayer
@export var ground_layers: Array[TileMapLayer]

var current_floor_index: int = -1
var is_moving := false
var target_position := Vector2.ZERO
var last_dir: Vector2 = Vector2.DOWN

var is_facing_up := false
var is_facing_down := false
var is_facing_left := false
var is_facing_right := false
var inventory: Inventory


#const IRON_SWORD_DATA: ItemData = preload(
	#"res://items/data/definitions/iron_sword.tres"
#)




func _ready() -> void:
	# ========================================================
	# INVENTÁRIO
	# ========================================================

	inventory = Inventory.new()


	# ========================================================
	# SISTEMAS DO PLAYER
	# ========================================================

	update_ground_layer()

	if movement != null and movement.has_method("set_player"):
		movement.set_player(self)

	if occlusion_controller != null:
		occlusion_controller.set_player(self)



	# ========================================================
# ANIMAÇÃO
# ========================================================
	print(
	"[PLAYER] PlayerAnimation: ",
	player_animation
	)

	print(
		"[PLAYER] PlayerVisual: ",
		player_visual
	)
	if player_animation != null:
		player_animation.setup(
			player_visual
		)

	# ========================================================
	# POSIÇÃO
	# ========================================================

	global_position = global_position.snapped(
		Vector2(TILE_SIZE, TILE_SIZE)
	)

	target_position = global_position


	# ========================================================
	# FLOOR
	# ========================================================

	if floor_manager == null:
		return

	floor_manager.refresh_floors()

	_sync_floor_from_z()

	floor_manager.ensure_visual_on_current_floor(
		self,
		player_visual,
		remote_to_visual
	)

	floor_manager.apply_collision_for_floor(
		self,
		current_floor
	)


	# ========================================================
	# OCCLUSION
	# ========================================================

	update_floors_by_occlusion()


func update_ground_layer():
	var array_index := current_floor + 25

	if array_index >= 0 and array_index < ground_layers.size():
		if ground_layers[array_index] != null:
			ground_layer = ground_layers[array_index]
			#print("Ground atualizado para andar:", current_floor, " index:", array_index)

# =========================
# PROCESS
# =========================
func _physics_process(delta: float) -> void:
	if movement != null and movement.has_method("tick_physics"):
		movement.tick_physics(delta)


func _process(_delta):
	if Input.is_action_just_pressed("ui_accept"):
		print("PLAYER global: ", global_position)
		print("PLAYER VISUAL local: ", player_visual.position)
		print("PLAYER VISUAL global: ", player_visual.global_position)
		print("PLAYER SORT local: ", player_visual.get_parent().position)
		print("PLAYER SORT global: ", player_visual.get_parent().global_position)
		#print("ANIM local: ", anim.position)
		#print("ANIM global: ", anim.global_position)
	#print("andar:", current_floor, 
	#  " cell:", cell, 
	 # " ground_layer:", ground_layer.name)
	
	
	if is_moving:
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
			
	
func has_ground(cell: Vector2i) -> bool:
	return ground_layer.get_cell_source_id(cell) != -1
	
func can_walk(cell: Vector2i) -> bool:
	if not has_ground(cell):
		return false

	return true

# =========================
# INPUT
# =========================
func _input(event: InputEvent) -> void:
	# ========================================================
	# TECLADO
	# ========================================================

	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_P:
				debug_position()

			KEY_PAGEUP:
				change_floor(1)

			KEY_PAGEDOWN:
				change_floor(-1)




# =========================
# MOVEMENT SUPPORT
# =========================
func get_effective_tps() -> float:
	return tiles_per_second * speed_mult


func get_pixels_per_second(is_diagonal: bool) -> float:
	var px := TILE_SIZE * get_effective_tps()
	return px * (DIAG_FACTOR if is_diagonal else 1.0)


func _dir8_to_cardinal(dir: Vector2) -> Vector2:
	if dir == Vector2.ZERO:
		return last_dir

	if dir.x != 0 and dir.y == 0:
		return Vector2.RIGHT if dir.x > 0 else Vector2.LEFT

	if dir.y != 0 and dir.x == 0:
		return Vector2.DOWN if dir.y > 0 else Vector2.UP

	if abs(dir.x) >= abs(dir.y):
		return Vector2.RIGHT if dir.x > 0 else Vector2.LEFT

	return Vector2.DOWN if dir.y > 0 else Vector2.UP


func on_step_finished() -> void:
	update_floors_by_occlusion()

# =========================
# ANIMATION / FACING
# =========================

func set_facing(dir: Vector2) -> void:
	if player_animation == null:
		return

	player_animation.set_facing(dir)


func rotate_in_place(dir: Vector2) -> void:
	if player_animation == null:
		return

	player_animation.rotate_in_place(dir)


func _anim_play_walk(dir: Vector2) -> void:
	if player_animation == null:
		return

	player_animation.play_walk(dir)


func _anim_play_idle(dir: Vector2) -> void:
	if player_animation == null:
		return

	player_animation.play_idle(dir)


func get_facing_direction() -> Vector2i:
	if player_animation == null:
		return Vector2i.DOWN

	return player_animation.get_facing_direction()
	

# =========================
# ANIMATION / FACING
## =========================

func debug_position() -> void:
	var tile_size := 32

	var cell := Vector2i(
		floori(global_position.x / tile_size),
		floori(global_position.y / tile_size)
	)

	print(
		"[DEBUG] floor=", current_floor,
		" layer=", collision_layer,
		" cell=", cell,
		" world=", global_position
	)
# =========================
# FLOORS
# =========================
func change_floor(delta: int) -> void:
	if floor_manager == null:
		return

	var new_logical := floor_manager.change_floor_for_player(self, delta, player_visual, remote_to_visual)
	if new_logical == -1:
		return

	_sync_floor_from_z()
	floor_manager.apply_collision_for_floor(self, current_floor)

	update_floors_by_occlusion()


func get_global_z() -> int:
	var pf := get_parent() as CanvasItem
	return (pf.z_index if pf != null else 0) + z_index


func _sync_floor_from_z() -> void:
	var idx := _get_current_floor_index()
	if idx == -1:
		return

	var floors := floor_manager.get_floors()
	var floor_ci := floors[idx] as CanvasItem

	current_floor = floor_manager.z_to_floor_logical(floor_ci.z_index)
	current_floor_index = idx


func _get_current_floor_index() -> int:
	return floor_manager.get_floor_index_for_global_z(get_global_z())


#func _get_floors() -> Array:
	#return floor_manager.get_floors()


# =========================
# OCCLUSION (AGORA LIMPO)
# =========================
func update_floors_by_occlusion() -> void:
	if occlusion_controller != null:
		occlusion_controller.update_occlusion()
