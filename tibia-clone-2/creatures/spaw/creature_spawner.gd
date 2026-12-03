class_name CreatureSpawner
extends Node

@export var creature_scene: PackedScene
@export var creature_data: CreatureData
@export var spawn_floor_logical: int = -1
@export var spawn_cell: Vector2i = Vector2i(17, 9)
@export var spawn_on_start: bool = true
@export var respawn_enabled: bool = true
@export_range(0.0, 3600.0, 1.0) var respawn_time: float = 30.0

@onready var world: Node = find_parent("World")
@onready var entities: Node = world.get_node_or_null("Entities") if world != null else null
@onready var floor_manager: FloorManager = world.get_node_or_null("FloorManager") as FloorManager if world != null else null
@onready var render_manager: RenderManager = world.get_node_or_null("RenderManager") as RenderManager if world != null else null

var current_creature: Creature
var respawn_pending := false


func _ready() -> void:
	print("[CREATURE SPAWNER] READY ", name)
	print("[CREATURE SPAWNER] spawn_on_start=", spawn_on_start)

	if spawn_on_start:
		call_deferred("_spawn")


func _spawn() -> void:
	print("[SPAWN] 1 - chamado ", name)

	if current_creature != null:
		print("[SPAWN] bloqueado: current_creature != null")
		return

	if entities == null:
		print("[SPAWN] bloqueado: entities null")
		push_warning("[CREATURE SPAWNER] Entities não encontrado.")
		return

	if floor_manager == null:
		print("[SPAWN] bloqueado: floor_manager null")
		push_warning("[CREATURE SPAWNER] FloorManager não encontrado.")
		return

	if render_manager == null:
		print("[SPAWN] bloqueado: render_manager null")
		push_warning("[CREATURE SPAWNER] RenderManager não encontrado.")
		return

	if creature_scene == null:
		print("[SPAWN] bloqueado: creature_scene null")
		push_warning("[CREATURE SPAWNER] CreatureScene não definida.")
		return

	if creature_data == null:
		print("[SPAWN] bloqueado: creature_data null")
		push_warning("[CREATURE SPAWNER] CreatureData não definido.")
		return

	print("[SPAWN] 2 - dependências OK")

	var floor_node: CanvasItem = floor_manager.get_floor_by_logical(spawn_floor_logical)

	print("[SPAWN] floor_node=", floor_node)

	if floor_node == null:
		print("[SPAWN] bloqueado: floor null")
		push_warning("[CREATURE SPAWNER] Floor %d não encontrado." % spawn_floor_logical)
		return

	var ground_layer: TileMapLayer = floor_node.get_node_or_null("GroundBase") as TileMapLayer

	print("[SPAWN] ground_layer=", ground_layer)

	if ground_layer == null:
		print("[SPAWN] bloqueado: ground null")
		push_warning("[CREATURE SPAWNER] GroundBase não encontrado.")
		return

	var creature: Creature = creature_scene.instantiate() as Creature

	print("[SPAWN] creature=", creature)

	if creature == null:
		print("[SPAWN] bloqueado: instantiate falhou")
		push_warning("[CREATURE SPAWNER] Falha ao instanciar Creature.")
		return

	creature.data = creature_data
	creature.current_floor = spawn_floor_logical
	creature.spawn_point = self

	entities.add_child(creature)

	print("[SPAWN] 3 - creature adicionada em Entities")

	var local_position: Vector2 = ground_layer.map_to_local(spawn_cell)
	var world_position: Vector2 = ground_layer.to_global(local_position)

	print("[SPAWN] cell=", spawn_cell)
	print("[SPAWN] local_position=", local_position)
	print("[SPAWN] world_position=", world_position)

	creature.global_position = world_position
	creature.target_position = world_position

	print("[SPAWN] creature.global_position=", creature.global_position)

	current_creature = creature

	creature.died.connect(_on_creature_died)

	floor_manager.apply_collision_for_floor(creature, spawn_floor_logical)

	print("[SPAWN] 4 - antes do attach_creature")

	render_manager.attach_creature(creature)

	print("[SPAWN] 5 - fim")


func _on_creature_died(creature: Creature) -> void:
	if creature != current_creature:
		return

	current_creature = null

	if is_instance_valid(creature):
		creature.queue_free()

	if respawn_enabled:
		_schedule_respawn()


func _schedule_respawn() -> void:
	if respawn_pending:
		return

	respawn_pending = true

	await get_tree().create_timer(respawn_time).timeout

	respawn_pending = false

	if respawn_enabled and current_creature == null:
		_spawn()


func get_spawn_world_position() -> Vector2:
	if floor_manager == null:
		return Vector2.ZERO

	var floor_node: CanvasItem = floor_manager.get_floor_by_logical(spawn_floor_logical)

	if floor_node == null:
		return Vector2.ZERO

	var ground_layer: TileMapLayer = floor_node.get_node_or_null("GroundBase") as TileMapLayer

	if ground_layer == null:
		return Vector2.ZERO

	return ground_layer.to_global(ground_layer.map_to_local(spawn_cell))
