extends Node
class_name PlayerMovement

var player: CharacterBody2D


func set_player(p: CharacterBody2D) -> void:
	player = p


func _ready() -> void:
	if player == null:
		player = get_parent() as CharacterBody2D

	if player == null:
		player = get_tree().current_scene.find_child("Player", true, false) as CharacterBody2D

	if player == null:
		print("[MOVEMENT] ERRO: Player não encontrado.")


func tick_physics(delta: float) -> void:
	if player == null:
		return

	if player.appearance_open:
		if player.is_moving:
			_move_towards_target(delta)
		return

	if Input.is_action_pressed("ui_shift"):
		player.velocity = Vector2.ZERO
		player.move_and_slide()
		return

	if player.is_moving:
		_move_towards_target(delta)
		return

	var dir := _get_input_direction_8()

	if dir != Vector2.ZERO:
		_start_step(dir)


func _get_input_direction_8() -> Vector2:
	var x := int(Input.is_action_pressed("ui_right")) - int(Input.is_action_pressed("ui_left"))
	var y := int(Input.is_action_pressed("ui_down")) - int(Input.is_action_pressed("ui_up"))
	return Vector2(sign(x), sign(y))


func _start_step(dir: Vector2) -> void:
	if player.floor_controller == null:
		return

	var ground_layer: TileMapLayer = player.floor_controller.ground_layer

	if ground_layer == null:
		return

	if player.floor_controller.try_floor_transition(dir):
		return

	var motion: Vector2 = dir * float(player.TILE_SIZE)
	var target_pos: Vector2 = player.global_position + motion
	var local_pos: Vector2 = ground_layer.to_local(target_pos)
	var target_cell: Vector2i = ground_layer.local_to_map(local_pos)

	if not player.floor_controller.can_walk(target_cell):
		return

	if player.test_move(player.global_transform, motion):
		return

	player.target_position = target_pos

	var face_dir := _dir8_to_cardinal(dir)

	if player.has_method("set_facing"):
		player.set_facing(face_dir)

	if player.has_method("_anim_play_walk"):
		player._anim_play_walk(face_dir)

	player.is_moving = true


func _move_towards_target(delta: float) -> void:
	var to_target: Vector2 = player.target_position - player.global_position
	var is_diagonal := to_target.x != 0.0 and to_target.y != 0.0
	var step_px: float

	if player.has_method("get_pixels_per_second"):
		step_px = player.get_pixels_per_second(is_diagonal) * delta
	else:
		var tps: float = player.tiles_per_second * player.speed_mult
		var base: float = float(player.TILE_SIZE) * tps
		step_px = base * (player.DIAG_FACTOR if is_diagonal else 1.0) * delta

	if to_target.length() <= step_px:
		player.global_position = player.target_position
		player.is_moving = false

		if player.has_method("on_step_finished"):
			player.on_step_finished()

		if player.has_method("_anim_play_idle"):
			player._anim_play_idle(_get_current_facing_direction())

		return

	player.global_position += to_target.normalized() * step_px


func _dir8_to_cardinal(dir: Vector2) -> Vector2:
	if dir == Vector2.ZERO:
		return _get_current_facing_direction()

	if dir.x != 0 and dir.y == 0:
		return Vector2.RIGHT if dir.x > 0 else Vector2.LEFT

	if dir.y != 0 and dir.x == 0:
		return Vector2.DOWN if dir.y > 0 else Vector2.UP

	if abs(dir.x) >= abs(dir.y):
		return Vector2.RIGHT if dir.x > 0 else Vector2.LEFT

	return Vector2.DOWN if dir.y > 0 else Vector2.UP


func _get_current_facing_direction() -> Vector2:
	if player != null and player.has_method("get_facing_direction"):
		return Vector2(player.get_facing_direction())

	return Vector2.DOWN
