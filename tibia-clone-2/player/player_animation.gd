class_name PlayerAnimation
extends Node

var anim: ProceduralPlayerVisual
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

	anim = player_visual.get_node_or_null("Anim") as ProceduralPlayerVisual

	if anim == null:
		push_warning("[PLAYER ANIMATION] Anim não encontrado.")
		return

	play_idle()


func set_facing(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return

	facing_direction = _to_cardinal(direction)
	if anim != null:
		anim.facing = facing_direction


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
	if anim != null:
		anim.walking = true


func play_idle(direction: Vector2 = facing_direction) -> void:
	set_facing(direction)
	if anim != null:
		anim.walking = false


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
