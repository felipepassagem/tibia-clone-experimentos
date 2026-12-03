class_name ProceduralPlayerVisual
extends Node2D

const INK := Color("#262538")
const PLUM := Color("#52394f")
const LINEN := Color("#d7c4a8")
const LINEN_SHADE := Color("#9b8190")
const LEATHER := Color("#6d4945")
const LEATHER_LIGHT := Color("#9c6953")
const INDIGO := Color("#515578")
const WRAPS := Color("#9c4b45")
const SKIN := Color("#985f48")
const HAIR := Color("#c4bec1")
const BRASS := Color("#cca35d")

@export var show_compass := true

var facing := Vector2.DOWN
var walking := false

var _time := 0.0
var _stride := 0.0
var _walk_weight := 0.0


func _process(delta: float) -> void:
	_time = fmod(_time + delta, 2.5)
	_walk_weight = move_toward(_walk_weight, float(walking), delta * 14.0)
	if _walk_weight > 0.0:
		_stride = fmod(_stride + delta * 3.5, 1.0)
	queue_redraw()


func _draw() -> void:
	var swing := sin(_stride * TAU) * _walk_weight
	var bob := roundi(lerpf(sin(_time * TAU / 2.5), -absf(swing) * 2.0, _walk_weight))
	var side := int(facing.x)
	var profile := side != 0
	var back := facing == Vector2.UP
	var body_width := 9 if profile else 12

	_pixel_rect(-7, -1, 14, 2, Color(0.08, 0.08, 0.15, 0.28))
	_draw_dust()
	_draw_boot(-4, swing)
	_draw_boot(1, -swing)

	var torso_x := -int(body_width / 2.0)
	var arm_swing := roundi(swing * 2.0)
	var near_x := torso_x - 3 if side == -1 else torso_x + body_width - 1
	if side != -1:
		_draw_arm(torso_x - 3, -15 + bob + arm_swing, true)

	_draw_torso(torso_x, bob, body_width, back, side)
	_draw_arm(near_x, -15 + bob - arm_swing, side == -1)

	if show_compass and side != -1:
		_draw_compass(Vector2(torso_x + body_width - 5, -8 + bob - roundi(swing)), back)
	_draw_head(side, bob, back)


func _draw_torso(x: int, bob: int, width: int, back: bool, side: int) -> void:
	var y := -15 + bob
	_draw_block(Vector2(x - 1, y), Vector2(width + 2, 10), 3, INK)
	_draw_block(Vector2(x, y), Vector2(width, 9), 3, PLUM)

	# O tabardo se abre abaixo do cinto. Em perfil aparece apenas um painel.
	var panel_x := x + (2 if side == 0 else 1)
	var panel_width := width - 4
	_pixel_rect(panel_x, y + 1, panel_width, 6, LINEN)
	_pixel_rect(panel_x, y + 1, 1, 6, LINEN_SHADE)
	_pixel_rect(panel_x, y + 8, panel_width, 3, LINEN_SHADE)
	_pixel_rect(panel_x + 1, y + 8, panel_width - 2, 3, LINEN)
	if side == 0:
		_pixel_rect(panel_x + 2, y + 10, 2, 1, PLUM)

	_pixel_rect(x, y + 7, width, 2, LEATHER)
	if back:
		_pixel_rect(panel_x + 1, y + 1, 1, 5, INDIGO)
		_pixel_rect(panel_x + panel_width - 2, y + 1, 1, 5, INDIGO)
	else:
		_pixel_rect(panel_x + 1, y + 7, 2, 1, BRASS)
		_pixel_rect(panel_x + 1, y + 4, 2, 1, WRAPS)


func _draw_head(side: int, bob: int, back: bool) -> void:
	var x := side * 2 - 3
	var y := -21 + bob
	_draw_block(Vector2(x - 1, y), Vector2(8, 6), 2, INK)
	_pixel_rect(x + 1, y + 5, 4, 2, HAIR.darkened(0.28) if back else SKIN.darkened(0.24))

	if not back:
		_pixel_rect(x, y + 2, 6, 3, SKIN)
		_pixel_rect(x + 1, y + 2, 4, 1, SKIN.lightened(0.15))
		var eye_x := x + 2 + side * 2
		_pixel_rect(eye_x, y + 3, 1, 1, INK)
		if side == 0:
			_pixel_rect(x + 4, y + 3, 1, 1, INK)

	var hair_height := 5 if back else 2
	_draw_block(Vector2(x, y), Vector2(6, hair_height), 3, HAIR)
	_pixel_rect(x + 1, y - 2, 3, 1, LINEN.lightened(0.32))


func _draw_boot(x: int, swing: float) -> void:
	var step := facing * roundf(swing * 3.0)
	var lift := roundf(maxf(0.0, swing) * 2.0)
	var origin := Vector2(x, -6 - lift) + step
	_draw_block(origin, Vector2(4, 5), 2, INK)
	_pixel_rect(int(origin.x) + 1, int(origin.y), 2, 3, LEATHER)
	_pixel_rect(int(origin.x) + 1, int(origin.y) + 3, 3, 1, LEATHER_LIGHT)


func _draw_arm(x: int, y: int, padded: bool) -> void:
	_draw_block(Vector2(x, y + 1), Vector2(4, 7), 2, INK)
	_draw_block(Vector2(x, y), Vector2(4, 4), 2, INDIGO if padded else PLUM)
	if padded:
		_pixel_rect(x, y + 3, 3, 1, LINEN_SHADE)
	_pixel_rect(x + 1, y + 4, 2, 2, WRAPS)
	_pixel_rect(x + 1, y + 6, 2, 1, SKIN)


func _draw_compass(at: Vector2, back: bool) -> void:
	var strap_x := int(at.x) + (1 if back else 0)
	var y := int(at.y)
	_pixel_rect(strap_x + 1, y - 2, 1, 3, INDIGO)
	_pixel_rect(strap_x, y, 4, 4, INK)
	_pixel_rect(strap_x + 1, y + 1, 2, 2, BRASS)
	_pixel_rect(strap_x + 2, y + 2, 1, 1, LEATHER)


func _draw_block(origin: Vector2, size: Vector2, depth: int, color: Color) -> void:
	# A profundidade recua em diagonal. A altura permanece vertical.
	var top_right := origin + Vector2(size.x, 0)
	var bottom_right := origin + size
	var recede := Vector2(depth, -depth)
	draw_colored_polygon(PackedVector2Array([
		origin, origin + recede, top_right + recede, top_right
	]), color.lightened(0.16))
	draw_colored_polygon(PackedVector2Array([
		top_right, top_right + recede, bottom_right + recede, bottom_right
	]), color.darkened(0.25))
	draw_rect(Rect2(origin, size), color)


func _draw_dust() -> void:
	if _walk_weight <= 0.0:
		return
	var age := fmod(_stride * 2.0, 1.0)
	for i in range(3):
		var spread := float(i - 1) * (2.0 + age * 3.0)
		var point := -facing * (3.0 + age * 5.0) + Vector2(spread, -age * 2.0)
		var opacity := (1.0 - age) * _walk_weight * 0.7
		_pixel_rect(roundi(point.x), roundi(point.y), 2, 1, Color(0.9, 0.79, 0.63, opacity))


func _pixel_rect(x: int, y: int, width: int, height: int, color: Color) -> void:
	draw_rect(Rect2(x, y, width, height), color)
