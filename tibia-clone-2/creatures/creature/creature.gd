class_name Creature
extends CharacterBody2D

signal died(creature: Creature)

enum ActionState {
	IDLE,
	WALKING,
	ATTACKING,
	CASTING,
	DEAD
}

@export var current_floor: int = -1
@export var data: CreatureData

@onready var creature_sort: CreatureSort = $CreatureSort
@onready var creature_visual: Node2D = $CreatureSort/CreatureVisual
@onready var anim: AnimatedSprite2D = $CreatureSort/CreatureVisual/Anim
@onready var movement: CreatureMovement = $Movement
@onready var creature_animation: CreatureAnimation = $Animation

var action_state: ActionState = ActionState.IDLE
var current_health: int = 0
var target_position := Vector2.ZERO
var spawn_point: CreatureSpawner


func _ready() -> void:
	if data == null:
		push_warning("[CREATURE] CreatureData não definido.")
		return

	current_health = data.max_health
	target_position = global_position

	if creature_sort != null:
		creature_sort.set_creature(self)
		creature_sort.set_visual(creature_visual)

	if anim == null:
		push_warning("[CREATURE] Anim não encontrado.")
		return

	if data.sprite_frames == null:
		push_warning("[CREATURE] SpriteFrames não definido para %s." % data.display_name)
		return

	anim.sprite_frames = data.sprite_frames

	if creature_animation != null:
		creature_animation.play_idle()


func _physics_process(delta: float) -> void:
	if movement != null:
		movement.tick_physics(delta)


func _input(event: InputEvent) -> void:
	if movement == null:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_Y:
				movement.start_step(Vector2.UP)
			KEY_G:
				movement.start_step(Vector2.LEFT)
			KEY_H:
				movement.start_step(Vector2.DOWN)
			KEY_J:
				movement.start_step(Vector2.RIGHT)


func can_start_action() -> bool:
	return action_state == ActionState.IDLE


func start_action(new_state: ActionState) -> bool:
	if not can_start_action():
		return false

	action_state = new_state
	return true


func finish_action() -> void:
	if action_state == ActionState.DEAD:
		return

	action_state = ActionState.IDLE


func take_damage(amount: int) -> void:
	if action_state == ActionState.DEAD or amount <= 0:
		return

	current_health = maxi(current_health - amount, 0)

	if current_health == 0:
		die()


func heal(amount: int) -> void:
	if action_state == ActionState.DEAD or amount <= 0:
		return

	current_health = mini(current_health + amount, data.max_health)


func die() -> void:
	if action_state == ActionState.DEAD:
		return

	action_state = ActionState.DEAD
	velocity = Vector2.ZERO

	if creature_animation != null:
		creature_animation.play_death()

	died.emit(self)
