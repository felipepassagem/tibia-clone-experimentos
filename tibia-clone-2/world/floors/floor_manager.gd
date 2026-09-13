extends Node
class_name FloorManager


@export var floor00_z: int = 1000
@export var floor_z_step: int = 100
@export var floor_layer_bit_base: int = 15
@export var floors_root_path: NodePath = NodePath("../Floors")


var floors: Array = []
var _floors_hidden_by_debug := false


# ============================================================
# READY
# ============================================================

func _ready() -> void:
	refresh_floors()


# ============================================================
# FLOORS
# ============================================================

func refresh_floors() -> Array:
	floors.clear()

	var floors_root := get_node_or_null(floors_root_path)

	if floors_root == null:
		print(
			"[FloorManager] ERRO: floors_root_path inválido -> ",
			floors_root_path
		)
		return floors

	for child in floors_root.get_children():
		if (
			child is CanvasItem
			and String(child.name).to_lower().begins_with("floor")
		):
			floors.append(child)

	floors.sort_custom(
		func(a, b):
			return (
				(a as CanvasItem).z_index
				< (b as CanvasItem).z_index
			)
	)

	return floors


func get_floors() -> Array:
	if floors.is_empty():
		refresh_floors()

	return floors


# ============================================================
# CONVERSÃO DE ANDAR / Z
# ============================================================

func z_to_floor_logical(floor_z: int) -> int:
	return int(
		float(floor_z - floor00_z)
		/ float(floor_z_step)
	)


func floor_to_layer_bit(floor_logical: int) -> int:
	return floor_layer_bit_base + floor_logical


func floor_to_layer_mask(floor_logical: int) -> int:
	var bit := floor_to_layer_bit(floor_logical)

	if bit < 0 or bit > 31:
		return 0

	return 1 << bit


# ============================================================
# COLISÃO
# ============================================================

func apply_collision_for_floor(
	player: CharacterBody2D,
	floor_logical: int
) -> void:
	var mask := floor_to_layer_mask(floor_logical)

	if mask == 0:
		print(
			"[FloorManager] ERRO: mask inválida para floor=",
			floor_logical
		)
		return

	player.collision_layer = mask
	player.collision_mask = mask


# ============================================================
# BUSCA DE ANDAR
# ============================================================

func get_floor_index_for_global_z(global_z: int) -> int:
	if floors.is_empty():
		refresh_floors()

	if floors.is_empty():
		return -1

	var best_idx := -1
	var best_z := -INF

	for i in range(floors.size()):
		var f := floors[i] as CanvasItem

		if (
			f.z_index <= global_z
			and f.z_index > best_z
		):
			best_z = f.z_index
			best_idx = i

	if best_idx == -1:
		best_idx = 0

	return best_idx


func get_floor_by_logical(
	floor_logical: int
) -> CanvasItem:
	if floors.is_empty():
		refresh_floors()

	for f in floors:
		var ci := f as CanvasItem

		if (
			z_to_floor_logical(ci.z_index)
			== floor_logical
		):
			return ci

	return null


# ============================================================
# TROCA DE ANDAR DO PLAYER
# ============================================================

func change_floor_for_player(
	player: CharacterBody2D,
	delta_idx: int,
	player_visual: Node2D,
	remote_to_visual: RemoteTransform2D
) -> int:
	if player == null:
		return -1

	if floors.is_empty():
		refresh_floors()

	var old_logical: int = player.current_floor
	var new_logical: int = old_logical + delta_idx

	var old_floor := get_floor_by_logical(
		old_logical
	)

	var new_floor := get_floor_by_logical(
		new_logical
	)

	if old_floor == null or new_floor == null:
		return -1

	var delta_off: Vector2 = (
		(new_floor as Node2D).global_position
		- (old_floor as Node2D).global_position
	)

	player.global_position += delta_off
	player.target_position += delta_off
	player.current_floor = new_logical

	if player.has_method("update_ground_layer"):
		player.update_ground_layer()

	player.z_index = new_floor.z_index

	apply_collision_for_floor(
		player,
		new_logical
	)

	ensure_visual_on_current_floor(
		player,
		player_visual,
		remote_to_visual
	)

	return new_logical


# ============================================================
# PLAYER VISUAL
# ============================================================

func ensure_visual_on_current_floor(
	player: Node,
	player_visual: Node2D,
	remote_to_visual: RemoteTransform2D
) -> void:
	if player == null or player_visual == null:
		return

	if floors.is_empty():
		refresh_floors()

	var pf := player.get_parent() as CanvasItem

	var player_global_z: int = (
		(pf.z_index if pf != null else 0)
		+ int(player.get("z_index"))
	)

	var idx := get_floor_index_for_global_z(
		player_global_z
	)

	if idx == -1:
		return

	var target_floor := floors[idx] as Node

	if target_floor == null:
		return

	# Procura a estrutura atual de renderização do andar.
	var renderables := target_floor.get_node_or_null(
		"Renderables"
	)

	var player_sort: Node = null

	if renderables != null:
		player_sort = renderables.get_node_or_null(
			"PlayerSort"
		)

	# PlayerVisual deve permanecer dentro de PlayerSort.
	# Se o andar ainda não tiver essa estrutura,
	# mantém o comportamento antigo.
	var target_parent: Node = (
		player_sort
		if player_sort != null
		else target_floor
	)

	if player_visual.get_parent() != target_parent:
		var old_global := player_visual.global_position

		player_visual.reparent(
			target_parent,
			false
		)

		player_visual.global_position = old_global

	if remote_to_visual != null:
		remote_to_visual.remote_path = (
			player_visual.get_path()
		)

	player_visual.visible = true
	target_floor.visible = true


# ============================================================
# VISIBILIDADE DOS ANDARES
# ============================================================

func set_floors_above_visible_by_player(
	player: CanvasItem,
	visible: bool,
	player_visual: Node2D = null
) -> void:
	if player == null:
		return

	if floors.is_empty():
		refresh_floors()

	var parent_floor := (
		player.get_parent() as CanvasItem
	)

	var player_global_z := (
		(
			parent_floor.z_index
			if parent_floor != null
			else 0
		)
		+ player.z_index
	)

	var visual_floor: CanvasItem = null

	if (
		player_visual != null
		and player_visual.get_parent() is CanvasItem
	):
		visual_floor = (
			player_visual.get_parent()
			as CanvasItem
		)

	for f in floors:
		var ci := f as CanvasItem

		if ci.z_index > player_global_z:
			if (
				visual_floor != null
				and ci == visual_floor
			):
				ci.visible = true
			else:
				ci.visible = visible
		else:
			ci.visible = true

	if player_visual != null:
		player_visual.visible = true

		if visual_floor != null:
			visual_floor.visible = true


# ============================================================
# DEBUG DE VISIBILIDADE
# ============================================================

func toggle_hide_floors_above_player(
	player: Node
) -> void:
	if player == null:
		return

	if floors.is_empty():
		refresh_floors()

	var player_floor_logical: int = int(
		player.get("current_floor")
	)

	_floors_hidden_by_debug = (
		not _floors_hidden_by_debug
	)

	for f in floors:
		var ci := f as CanvasItem

		var floor_logical := (
			z_to_floor_logical(ci.z_index)
		)

		if floor_logical > player_floor_logical:
			ci.visible = (
				not _floors_hidden_by_debug
			)
		else:
			ci.visible = true


func show_all_floors() -> void:
	if floors.is_empty():
		refresh_floors()

	for f in floors:
		(f as CanvasItem).visible = true


# ============================================================
# Z ATUAL DO PLAYER
# ============================================================

func get_current_floor_z_for_player(
	player: CanvasItem
) -> int:
	if player == null:
		return 0

	var idx := get_floor_index_for_global_z(
		player.z_index
	)

	if idx == -1:
		return player.z_index

	return (
		floors[idx] as CanvasItem
	).z_index


# ============================================================
# VISIBILIDADE A PARTIR DE UM Z
# ============================================================

func set_floors_visible_from_z(
	from_floor_z: int,
	visible: bool,
	player_visual: Node2D = null
) -> void:
	if floors.is_empty():
		refresh_floors()

	var visual_floor: CanvasItem = null

	if (
		player_visual != null
		and player_visual.get_parent() is CanvasItem
	):
		visual_floor = (
			player_visual.get_parent()
			as CanvasItem
		)

	for f in floors:
		var ci := f as CanvasItem

		if ci.z_index >= from_floor_z:
			if (
				visual_floor != null
				and ci == visual_floor
			):
				ci.visible = true
			else:
				ci.visible = visible
		else:
			ci.visible = true

	if player_visual != null:
		player_visual.visible = true

		if visual_floor != null:
			visual_floor.visible = true
