extends RefCounted

## All pins, terrain samples and clicks use the same orthographic camera.
## The radial compression keeps even the two widest tips inside the horizon.
const WORLD_SCALE := preload("res://scripts/sim/atlantic_world.gd").SCALE
const SCALE := 933.0 * WORLD_SCALE
const CURVE := 1.85
var yscale := 1.0
var angle := Basis.IDENTITY
var north := 0.0
var planet_size := 0.0
var aim := Vector2.ZERO
var zoom := 1.0
var bend := 0.0
var view := Vector2(1280, 720)

func point(pos: Vector2) -> Vector3:
	var q := Vector2(pos.x, pos.y * 2.0).rotated(north) * bend / SCALE
	q.y *= yscale * 0.5
	var d := CURVE * atan(q.length() / CURVE)
	var axis := q.normalized() * sin(d)
	return angle * Vector3(axis.x, axis.y, cos(d))

func project(pos: Vector2) -> Vector2:
	var n := point(pos)
	return view * 0.5 + (Vector2(n.x, n.y) - aim) * planet_size

func unproject(pixel: Vector2) -> Vector2:
	var p := (pixel - view * 0.5) / planet_size + aim
	if p.length_squared() >= 1.0:
		return Vector2.INF
	var local := angle.transposed() * Vector3(p.x, p.y, sqrt(1.0 - p.length_squared()))
	var direction := Vector2(local.x, local.y)
	var theta := atan2(direction.length(), local.z)
	if theta >= PI * 0.5:
		return Vector2.INF
	var q := direction.normalized() * (CURVE * tan(theta / CURVE) * SCALE / bend)
	q.y *= 2.0 / yscale
	return q.rotated(-north) / Vector2(1, 2)

## Elapsed time drives the sky only. Reversing the shot retraces the same arc.
func pose(origin: Vector2, source_zoom: float, progress: float, size: Vector2, turn := 0) -> float:
	view = size
	var u := smoothstep(0.0, 0.84, progress)
	var settle := smoothstep(0.46, 1.0, progress)
	# Quarter turns belong to the local camera. Settle on a fixed north-up atlas.
	north = -float(turn if turn < 3 else turn - 4) * PI * 0.5 * smoothstep(0.32, 0.93, progress)
	bend = lerpf(0.001, 1.0, smoothstep(0.08, 0.86, u))
	var end_zoom := minf(view.x, view.y) * 0.427 / SCALE
	zoom = exp(lerpf(log(source_zoom), log(end_zoom), u))
	planet_size = zoom * SCALE / bend
	yscale = lerpf(1.0, 1.52, smoothstep(0.15, 0.83, u))
	var r := smoothstep(0.17, 1.0, u)
	var angle_y := r * lerpf(-0.49, 0.055, settle)
	var angle_x := r * lerpf(1.04, 0.106, settle)
	var bank := r * lerpf(0.064, -0.052, settle)
	angle = Basis(Vector3.BACK, bank) * Basis(Vector3.RIGHT, angle_x) * Basis(Vector3.UP, angle_y)
	var center := point(origin * (1.0 - smoothstep(0.25, 0.96, u)))
	aim = Vector2(center.x, center.y) * (1.0 - smoothstep(0.55, 1.0, u))
	aim.y -= 0.08 * smoothstep(0.51, 0.68, u) * (1.0 - settle)
	return u

func bind(shader: ShaderMaterial) -> void:
	shader.set_shader_parameter("spin", angle)
	shader.set_shader_parameter("north", north)
	shader.set_shader_parameter("aim", aim)
	shader.set_shader_parameter("bend", bend)
	shader.set_shader_parameter("yscale", yscale)
	shader.set_shader_parameter("zoom", zoom)
	shader.set_shader_parameter("radius", planet_size)
	shader.set_shader_parameter("curve", CURVE)
	shader.set_shader_parameter("world_scale", float(WORLD_SCALE))
