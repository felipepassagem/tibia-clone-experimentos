extends Control

# Tamanho visual mínimo e máximo da área do jogo.
# A resolução interna do GameViewport continua sempre 544x544.
const MIN_GAME_SIZE: float = 400.0
const MAX_GAME_SIZE: float = 544.0

@onready var resize_handle: Button = $ResizeHandle

var resizing: bool = false
var drag_start_mouse: Vector2
var drag_start_size: Vector2


func _ready() -> void:
	resize_handle.button_down.connect(_on_resize_started)
	resize_handle.button_up.connect(_on_resize_finished)


func _input(event: InputEvent) -> void:
	if not resizing:
		return

	if event is InputEventMouseMotion:
		_resize_game_area()

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if not event.pressed:
				_on_resize_finished()


func _on_resize_started() -> void:
	resizing = true
	drag_start_mouse = get_global_mouse_position()
	drag_start_size = size


func _on_resize_finished() -> void:
	resizing = false


func _resize_game_area() -> void:
	var current_mouse: Vector2 = get_global_mouse_position()
	var drag_delta: Vector2 = current_mouse - drag_start_mouse

	# Como a área é quadrada, usamos o eixo que teve
	# maior movimento durante o arraste.
	var delta: float

	if abs(drag_delta.x) > abs(drag_delta.y):
		delta = drag_delta.x
	else:
		delta = drag_delta.y

	var new_size: float = clampf(
		drag_start_size.x + delta,
		MIN_GAME_SIZE,
		MAX_GAME_SIZE
	)

	# O CenterContainer continuará centralizando o GameWrapper.
	# GameDisplay está em Full Rect e acompanhará este tamanho.
	custom_minimum_size = Vector2(new_size, new_size)
