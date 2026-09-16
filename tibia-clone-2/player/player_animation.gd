class_name PlayerAnimation
extends Node

var anim: AnimatedSprite2D
var facing_direction: Vector2 = Vector2.DOWN


func _ready() -> void:
	var player := get_parent()

	if player == null:
		push_warning("[PLAYER ANIMATION] Player não encontrado.")
		return

	var player_visual := player.get_node_or_null("PlayerVisual") as Node2D

	if player_visual == null:
		push_warning("[PLAYER ANIMATION] PlayerVisual não encontrado.")
		return

	setup(player_visual)


func setup(player_visual: Node2D) -> void:
	if player_visual == null:
		push_warning("[PLAYER ANIMATION] PlayerVisual inválido.")
		return

	anim = player_visual.get_node_or_null("Anim") as AnimatedSprite2D

	if anim == null:
		push_warning("[PLAYER ANIMATION] Anim não encontrado.")
		return

	play_idle()


func set_facing(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return

	facing_direction = _to_cardinal(direction)


func rotate_in_place(direction: Vector2) -> void:
	var new_direction := _to_cardinal(direction)

	if new_direction == facing_direction:
		return

	facing_direction = new_direction
	play_idle()


func get_facing_direction() -> Vector2i:
	return Vector2i(facing_direction)


func get_facing_vector() -> Vector2:
	return facing_direction


func play_walk(direction: Vector2 = facing_direction) -> void:
	set_facing(direction)
	_play_animation("walk")


func play_idle(direction: Vector2 = facing_direction) -> void:
	set_facing(direction)
	_play_animation("idle")


func _play_animation(prefix: String) -> void:
	if anim == null:
		return

	var animation_name := _get_animation_name(prefix, facing_direction)

	if animation_name.is_empty():
		return

	if not anim.sprite_frames.has_animation(animation_name):
		push_warning("[PLAYER ANIMATION] Animação '%s' não existe." % animation_name)
		return

	if anim.animation != animation_name:
		anim.play(animation_name)


func _get_animation_name(prefix: String, direction: Vector2) -> String:
	if direction == Vector2.DOWN:
		return prefix + "_down"

	if direction == Vector2.UP:
		return prefix + "_up"

	if direction == Vector2.LEFT:
		return prefix + "_left"

	if direction == Vector2.RIGHT:
		return prefix + "_right"

	return ""


func _to_cardinal(direction: Vector2) -> Vector2:
	if direction == Vector2.ZERO:
		return facing_direction

	if direction.x != 0 and direction.y == 0:
		return Vector2.RIGHT if direction.x > 0 else Vector2.LEFT

	if direction.y != 0 and direction.x == 0:
		return Vector2.DOWN if direction.y > 0 else Vector2.UP

	if abs(direction.x) >= abs(direction.y):
		return Vector2.RIGHT if direction.x > 0 else Vector2.LEFT

	return Vector2.DOWN if direction.y > 0 else Vector2.UP
