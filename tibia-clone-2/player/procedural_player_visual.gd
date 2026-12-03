class_name ProceduralPlayerVisual
extends Node2D

const OUTLINE := Color("#202236")
const BOOT := Color("#604761")
const COAT := Color("#357f80")
const COAT_LIGHT := Color("#57b5a5")
const HOOD := Color("#b05268")
const HOOD_LIGHT := Color("#e57c7a")
const FACE := Color("#f2bd8b")
const GOLD := Color("#ffd17c")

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
	var behind := facing == Vector2.UP

	_pixel_rect(-7, -1, 14, 3, Color(0.08, 0.08, 0.15, 0.28))
	_draw_dust()
	_draw_boot(-4, swing, side)
	_draw_boot(1, -swing, side)

	_pixel_rect(-6, -14 + bob, 12, 11, OUTLINE)
	_pixel_rect(-5, -13 + bob, 10, 8, COAT)
	_pixel_rect(-5, -13 + bob, 10, 2, COAT_LIGHT)
	var arm_x := 5 if side >= 0 else -8
	_pixel_rect(arm_x, -11 + bob + roundi(swing), 3, 6, OUTLINE)
	_pixel_rect(arm_x, -10 + bob + roundi(swing), 2, 3, COAT_LIGHT)

	var head_x := side * 2
	_pixel_rect(head_x - 4, -24 + bob, 8, 2, OUTLINE)
	_pixel_rect(head_x - 6, -22 + bob, 12, 8, OUTLINE)
	_pixel_rect(head_x - 5, -21 + bob, 10, 7, HOOD)
	_pixel_rect(head_x - 3, -23 + bob, 6, 2, HOOD_LIGHT)
	if behind:
		_pixel_rect(-2, -15 + bob, 4, 9, HOOD)
		_pixel_rect(-2, -15 + bob, 2, 7, HOOD_LIGHT)
	else:
		var visor_width := 8 if side == 0 else 4
		var visor_x := head_x - 4 if side <= 0 else head_x + 1
		_pixel_rect(visor_x, -18 + bob, visor_width, 4, FACE)
		_pixel_rect(visor_x + 1, -17 + bob, 1, 1, OUTLINE)
		if side == 0:
			_pixel_rect(visor_x + 6, -17 + bob, 1, 1, OUTLINE)
		_pixel_rect(side * 2 - 1, -11 + bob, 2, 2, GOLD)


func _draw_boot(x: int, swing: float, side: int) -> void:
	var foot_x := x + roundi(side * swing * 3.0)
	var foot_y := -6 - roundi(maxf(0.0, swing) * 3.0)
	_pixel_rect(foot_x, foot_y, 4, 6, OUTLINE)
	_pixel_rect(foot_x + 1, foot_y + 1, 2, 3, BOOT)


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
