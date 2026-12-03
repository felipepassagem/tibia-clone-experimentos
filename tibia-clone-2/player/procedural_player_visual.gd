class_name ProceduralPlayerVisual
extends Node2D

const INK := Color("#262538")
const PLUM := Color("#52394f")
const LINEN := Color("#d7c4a8")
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

const Rig = preload("res://player/player_rig.gd")
const OUTFITS := ["Agrimensora", "Guarda da Estrada"]
const PALETTES := [
	[LINEN, INDIGO, WRAPS],
	[Color("#79968c"), Color("#424a59"), Color("#bc8b60")],
]
const COLOR_NAMES := ["Traje", "Ombreira", "Faixa"]

var outfit := 0
var colors: Array = PALETTES[0].duplicate()
var rig := Rig.new()


func select_outfit(index: int) -> void:
	outfit = clampi(index, 0, OUTFITS.size() - 1)
	colors = PALETTES[outfit].duplicate()


func _process(delta: float) -> void:
	rig.advance(delta, walking)
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	rig.pose(facing)
	var side := int(facing.x)
	var back := facing == Vector2.UP
	var near_arm := 0 if side < 0 or back else 1
	var far_arm := 1 - near_arm
	var near_foot := 0 if rig.feet[0].y > rig.feet[1].y else 1

	_pixel_rect(-7, -1, 14, 2, Color(0.08, 0.08, 0.15, 0.28))
	_draw_dust()
	_draw_leg(1 - near_foot)
	_draw_leg(near_foot)
	_draw_arm(far_arm, back)
	_draw_torso(rig.torso, rig.width, back, side)
	_draw_arm(near_arm, back)

	if show_compass and side != -1:
		_draw_compass(Vector2(rig.belt), back)
	_draw_head(rig.head, side, back)


func _draw_torso(origin: Vector2i, width: int, back: bool, side: int) -> void:
	var x := origin.x
	var y := origin.y
	_draw_block(Vector2(x - 1, y), Vector2(width + 2, 10), 3, INK)
	_draw_block(Vector2(x, y), Vector2(width, 9), 3, PLUM)

	# O tabardo se abre abaixo do cinto. Em perfil aparece apenas um painel.
	var panel_x := x + (2 if side == 0 else 1)
	var panel_width := width - 4
	var cloth: Color = colors[0]
	var cloth_shade := cloth.darkened(0.24)
	var trim: Color = colors[2]
	if outfit == 0:
		_pixel_rect(panel_x, y + 1, panel_width, 6, cloth)
		_pixel_rect(panel_x, y + 1, 1, 6, cloth_shade)
		_pixel_rect(panel_x, y + 8, panel_width, 3, cloth_shade)
		_pixel_rect(panel_x + 1, y + 8, panel_width - 2, 3, cloth)
		if side == 0:
			_pixel_rect(panel_x + 2, y + 10, 2, 1, PLUM)
	else:
		_draw_block(Vector2(x, y), Vector2(width, 10), 3, cloth_shade)
		_pixel_rect(x + 1, y + 1, width - 2, 5, cloth)
		_pixel_rect(x - 1, y + 9, width + 2, 2, cloth)
		_pixel_rect(x + 1, y + 10, width - 2, 1, trim)

	_pixel_rect(x, y + 7, width, 2, LEATHER)
	if back:
		_pixel_rect(panel_x + 1, y + 1, 1, 5, colors[1])
		_pixel_rect(panel_x + panel_width - 2, y + 1, 1, 5, colors[1])
	else:
		_pixel_rect(panel_x + 1, y + 7, 2, 1, BRASS)
		_pixel_rect(panel_x + 1, y + 4, 2, 1, trim)

func _draw_head(origin: Vector2i, side: int, back: bool) -> void:
	var x := origin.x
	var y := origin.y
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


func _draw_leg(limb: int) -> void:
	var foot := rig.feet[limb]
	draw_line(Vector2(rig.hips[limb]), Vector2(rig.knees[limb]), INK, 4)
	draw_line(Vector2(rig.knees[limb]), Vector2(foot - Vector2i(0, 2)), PLUM, 3)
	_draw_block(Vector2(foot - Vector2i(2, 3)), Vector2(4, 4), 2, INK)
	_pixel_rect(foot.x - 1, foot.y - 3, 2, 2, LEATHER)
	_pixel_rect(foot.x - 1, foot.y - 1, 3, 1, LEATHER_LIGHT)


func _draw_arm(limb: int, back: bool) -> void:
	var shoulder := rig.shoulders[limb]
	var elbow := rig.elbows[limb]
	var hand := rig.hands[limb]
	draw_line(Vector2(shoulder), Vector2(elbow), INK, 4)
	draw_line(Vector2(elbow), Vector2(hand), colors[2], 3)
	_pixel_rect(hand.x - 1, hand.y, 2, 2, SKIN)
	var padded := limb == (1 if back else 0)
	if padded or outfit == 1:
		var color: Color = colors[1]
		_draw_block(Vector2(shoulder - Vector2i(2, 2)), Vector2(4, 4), 2, color)
		_pixel_rect(shoulder.x - 2, shoulder.y + 1, 3, 1, color.lightened(0.24))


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
	if rig.walk_weight <= 0.0:
		return
	var age := rig.step_age()
	for i in range(3):
		var spread := float(i - 1) * (2.0 + age * 3.0)
		var point := -facing * (3.0 + age * 5.0) + Vector2(spread, -age * 2.0)
		var opacity := (1.0 - age) * rig.walk_weight * 0.7
		_pixel_rect(roundi(point.x), roundi(point.y), 2, 1, Color(0.9, 0.79, 0.63, opacity))


func _pixel_rect(x: int, y: int, width: int, height: int, color: Color) -> void:
	draw_rect(Rect2(x, y, width, height), color)
