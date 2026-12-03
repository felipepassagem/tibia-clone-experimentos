extends RefCounted

var torso: Vector2i
var head: Vector2i
var belt: Vector2i
var shoulders: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO]
var elbows: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO]
var hands: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO]
var hips: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO]
var knees: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO]
var feet: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO]
var width := 12

var _time := 0.0
var _stride := 0.0
var walk_weight := 0.0


func advance(delta: float, walking: bool) -> void:
	_time = fmod(_time + delta, 2.5)
	walk_weight = move_toward(walk_weight, float(walking), delta * 10.0)
	if walk_weight > 0.0:
		_stride = fmod(_stride + delta * 3.0, 1.0)


func pose(facing: Vector2) -> void:
	var side := int(facing.x)
	var swing := sin(_stride * TAU) * walk_weight
	var bob := roundi(lerpf(sin(_time * TAU / 2.5) * 0.65, -absf(swing) * 2.0, walk_weight))
	width = 12 if side == 0 else 9
	torso = Vector2i(-roundi(width * 0.5), -16 + bob)
	head = Vector2i(side * 2 - 3, torso.y - 7)
	belt = torso + Vector2i(width - 5, 8)

	for limb in range(2):
		var sign_x := 2 * limb - 1
		var gait := swing * sign_x
		var step := Vector2i(facing * roundf(gait * 3.0))
		hips[limb] = Vector2i(sign_x * (3 if side == 0 else 2), torso.y + 10)
		feet[limb] = Vector2i(hips[limb].x, -1 - roundi(maxf(0.0, gait) * 2.0)) + step
		knees[limb] = Vector2i(Vector2(hips[limb]).lerp(Vector2(feet[limb]), 0.55).round())

		shoulders[limb] = torso + Vector2i(1 if limb == 0 else width - 1, 2)
		var arm_step := Vector2i(facing * roundf(-gait * 2.0))
		elbows[limb] = shoulders[limb] + Vector2i(sign_x, 4) + arm_step
		hands[limb] = elbows[limb] + Vector2i(0, 3)


func step_age() -> float:
	return fmod(_stride * 2.0, 1.0)
