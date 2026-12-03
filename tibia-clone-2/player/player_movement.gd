extends Node
class_name PlayerMovement

var player: CharacterBody2D


func set_player(p: CharacterBody2D) -> void:
	player = p


func _ready() -> void:
	if player == null:
		player = get_parent() as CharacterBody2D

	if player == null:
		push_warning("[MOVEMENT] Player não encontrado.")


func tick_physics(delta: float) -> void:
	if player == null:
		return

	if player.action_state == player.ActionState.WALKING:
		_move_towards_target(delta)
		return

	if Input.is_action_pressed("ui_shift"):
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

	if not player.can_start_action():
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
	player.action_state = player.ActionState.WALKING

	var face_dir := _dir8_to_cardinal(dir)

	if player.player_animation != null:
		player.player_animation.play_walk(face_dir)


func _move_towards_target(delta: float) -> void:
	var to_target: Vector2 = player.target_position - player.global_position
	var is_diagonal := to_target.x != 0.0 and to_target.y != 0.0
	var step_px: float = player.get_pixels_per_second(is_diagonal) * delta

	if to_target.length() <= step_px:
		player.global_position = player.target_position
		player.action_state = player.ActionState.IDLE

		player.on_step_finished()

		if player.player_animation != null:
			player.player_animation.play_idle(_get_current_facing_direction())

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
	if player == null or player.player_animation == null:
		return Vector2.DOWN

	return Vector2(player.player_animation.get_facing_direction())
