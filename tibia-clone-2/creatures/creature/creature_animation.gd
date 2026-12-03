class_name CreatureAnimation
extends Node

var creature: CharacterBody2D
var anim: AnimatedSprite2D
var facing_direction: Vector2 = Vector2.DOWN


func _ready() -> void:
	creature = get_parent() as CharacterBody2D

	if creature == null:
		push_warning("[CREATURE ANIMATION] Creature não encontrada.")
		return

	anim = creature.get_node_or_null("CreatureSort/CreatureVisual/Anim") as AnimatedSprite2D

	if anim == null:
		push_warning("[CREATURE ANIMATION] Anim não encontrado.")
		return

	play_idle()


func set_facing(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return

	facing_direction = _to_cardinal(direction)


func get_facing_direction() -> Vector2i:
	return Vector2i(facing_direction)


func play_idle(direction: Vector2 = facing_direction) -> void:
	set_facing(direction)
	_play_directional("idle")


func play_walk(direction: Vector2 = facing_direction) -> void:
	set_facing(direction)
	_play_directional("walk")


func play_attack(direction: Vector2 = facing_direction) -> void:
	set_facing(direction)
	_play_directional("attack")


func play_death() -> void:
	if anim == null:
		return

	if anim.sprite_frames.has_animation("death"):
		anim.play("death")


func _play_directional(prefix: String) -> void:
	if anim == null:
		return

	var animation_name := _get_animation_name(prefix, facing_direction)

	if animation_name.is_empty():
		return

	if not anim.sprite_frames.has_animation(animation_name):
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
