class_name CreatureMovement
extends Node

var creature: Creature


func _ready() -> void:
	creature = get_parent() as Creature

	if creature == null:
		push_warning("[CREATURE MOVEMENT] Creature não encontrada.")


func start_step(dir: Vector2) -> bool:
	print("[CREATURE MOVE] tentativa dir=", dir)

	if creature == null:
		print("[CREATURE MOVE] BLOQUEADO: creature null")
		return false

	if creature.data == null:
		print("[CREATURE MOVE] BLOQUEADO: data null")
		return false

	if not creature.can_start_action():
		print("[CREATURE MOVE] BLOQUEADO: action_state=", creature.action_state)
		return false

	if dir == Vector2.ZERO:
		print("[CREATURE MOVE] BLOQUEADO: direção zero")
		return false

	var ground_layer: TileMapLayer = _get_ground_layer()
	if ground_layer == null:
		print("[CREATURE MOVE] BLOQUEADO: GroundBase não encontrado")
		return false

	var current_cell: Vector2i = ground_layer.local_to_map(
		ground_layer.to_local(creature.global_position)
	)

	var step := Vector2i(
		int(sign(dir.x)),
		int(sign(dir.y))
	)

	if not creature.data.can_move_diagonal and step.x != 0 and step.y != 0:
		print("[CREATURE MOVE] BLOQUEADO: diagonal desativada")
		return false

	var target_cell: Vector2i = current_cell + step

	print(
		"[CREATURE MOVE] current=", current_cell,
		" target=", target_cell,
		" global=", creature.global_position
	)

	if ground_layer.get_cell_source_id(target_cell) == -1:
		print("[CREATURE MOVE] BLOQUEADO: target sem GroundBase")
		return false

	var target_local: Vector2 = ground_layer.map_to_local(target_cell)
	var target_world: Vector2 = ground_layer.to_global(target_local)
	var motion: Vector2 = target_world - creature.global_position

	print(
		"[CREATURE MOVE] target_world=", target_world,
		" motion=", motion
	)

	if creature.test_move(creature.global_transform, motion):
		print("[CREATURE MOVE] BLOQUEADO: colisão detectada")
		return false

	creature.target_position = target_world

	if not creature.start_action(creature.ActionState.WALKING):
		print("[CREATURE MOVE] BLOQUEADO: start_action falhou")
		return false

	if creature.creature_animation != null:
		creature.creature_animation.play_walk(Vector2(step))

	print("[CREATURE MOVE] PASSO INICIADO")

	return true


func tick_physics(delta: float) -> void:
	if creature == null:
		return

	if creature.action_state != creature.ActionState.WALKING:
		return

	var to_target: Vector2 = creature.target_position - creature.global_position
	var is_diagonal := to_target.x != 0.0 and to_target.y != 0.0
	var pixels_per_second: float = 32.0 * creature.data.tiles_per_second

	if is_diagonal:
		pixels_per_second *= 0.5

	var step_px: float = pixels_per_second * delta

	if to_target.length() <= step_px:
		creature.global_position = creature.target_position
		creature.finish_action()

		if creature.creature_animation != null:
			creature.creature_animation.play_idle()

		print("[CREATURE MOVE] PASSO FINALIZADO pos=", creature.global_position)
		return

	creature.global_position += to_target.normalized() * step_px


func _get_ground_layer() -> TileMapLayer:
	if creature == null:
		return null

	var floor_manager := creature.get_node_or_null("../../FloorManager") as FloorManager

	if floor_manager == null:
		print("[CREATURE MOVE] FloorManager não encontrado")
		return null

	var floor_node: CanvasItem = floor_manager.get_floor_by_logical(creature.current_floor)

	if floor_node == null:
		print("[CREATURE MOVE] Floor não encontrado: ", creature.current_floor)
		return null

	var ground_layer := floor_node.get_node_or_null("GroundBase") as TileMapLayer

	if ground_layer == null:
		print("[CREATURE MOVE] GroundBase não encontrado no floor")

	return ground_layer
