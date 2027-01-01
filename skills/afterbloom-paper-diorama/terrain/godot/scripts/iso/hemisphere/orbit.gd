extends RefCounted

## A temporary second view of the live continent. No second simulation,
## map edits or saved camera state. The ordinary camera stays put until landing.
const Gen := preload("res://scripts/sim/biome_world_gen.gd")
const Pose := preload("res://scripts/iso/hemisphere/pose.gd")
const Relief := preload("res://scripts/iso/hemisphere/relief.gd")
const Globe := preload("res://shaders/iso/hemisphere/globe.gdshader")
const Coast := preload("res://shaders/iso/hemisphere/coast.gdshader")
const BUFFER := Vector2i(3200, 1728)
const FULL := BUFFER * Pose.WORLD_SCALE
const DEPART := 2.6
const RETURN := 1.7

var active := false
var dirty := false
var progress := 0.0
var pose := Pose.new()
var _returning := false
var _elapsed := 0.0
var _origin: Vector2
var _zoom: float
var _ground: SubViewport
var _coast: SubViewport
var _layer: CanvasLayer
var _relief: Relief
var _screen: TextureRect
var _globe: ShaderMaterial
var _canvas: RID
var _pinch := 0.0
var _grid: RefCounted

func available(w) -> bool:
	return not active and w.layout == Gen.Sites.ATLANTIC

# Only a scalar distance field. All visible shores and water come from the
# map's own hand-painted plates. One texel per tile, in logical grid order.
func _depth_map(grid) -> ImageTexture:
	var mask := PackedByteArray()
	for t in grid.terrain:
		mask.append(int(t != Gen.TERRAIN_RIVER))
	var distances := Gen._compute_river_distance(mask, grid.grid_w, grid.grid_h)
	for i in mask.size():
		mask[i] = mini(255, 25 * distances[i])
	return ImageTexture.create_from_image(Image.create_from_data(
			grid.grid_w, grid.grid_h, false, Image.FORMAT_R8, mask))

func _surface(w) -> void:
	_ground = SubViewport.new()
	_ground.disable_3d = true
	_ground.size = BUFFER
	_ground.world_2d = World2D.new()
	_ground.canvas_cull_mask = 1
	_ground.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_ground.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	w.add_child(_ground)
	_canvas = w.get_canvas()
	RenderingServer.viewport_attach_canvas(_ground.get_viewport_rid(), _canvas)

	_coast = SubViewport.new()
	_coast.disable_3d = true
	_coast.transparent_bg = true
	_coast.world_2d = World2D.new()
	_coast.size = Vector2i(2048, 1152)
	_coast.render_target_update_mode = SubViewport.UPDATE_ONCE
	var plate := ColorRect.new()
	plate.size = _coast.size
	var mat := ShaderMaterial.new()
	mat.shader = Coast
	mat.set_shader_parameter("quarter_turn", w._rot_index)
	mat.set_shader_parameter("depth_field", _depth_map(w.sim.grid))
	plate.material = mat
	_coast.add_child(plate)
	w.add_child(_coast)

func _overlay(w) -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 90
	w.add_child(_layer)
	_screen = TextureRect.new()
	_screen.texture = _ground.get_texture()
	_screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_screen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_globe = ShaderMaterial.new()
	_globe.shader = Globe
	_globe.set_shader_parameter("ground_map", _ground.get_texture())
	_globe.set_shader_parameter("coast", _coast.get_texture())
	_screen.material = _globe
	_layer.add_child(_screen)
# Preserve a full-resolution shadow near the departure and landing streets.
# Widen in steps so the reflection and shadow targets can be reused.
func shadow_view() -> Rect2:
	var focus := _origin
	var span := Vector2(1240, 740)
	var u := smoothstep(0.0, 0.84, progress)
	var local_zoom := _zoom * pow(0.083 / _zoom, u)
	if local_zoom < 0.65 or u > 0.33:
		span = Vector2(FULL)
		focus = Vector2.ZERO
	elif local_zoom < 1.25 or u > 0.21:
		span = Vector2(BUFFER)
	return Rect2(focus - span * 0.5, span)


func begin(w) -> bool:
	if not available(w):
		return false
	_origin = w.camera.position
	_zoom = w.camera.zoom.x
	_grid = w.sim.grid
	w.turn_input.cancel_gesture()
	_pinch = 0.0
	_elapsed = 0.0
	progress = 0.0
	active = true
	_returning = false
	w._chunk_renderer.update_frustum_culling(Rect2(-Vector2(FULL)*0.5,Vector2(FULL)))
	_surface(w)
	_overlay(w)
	dirty = true
	step(w, 0.0)
	return true

func _draw(w) -> void:
	if dirty or _relief.changed(w):
		if _relief != null:
			_relief.release()
		_relief = Relief.new()
		_relief.install(w)
		_globe.set_shader_parameter("skyline", _relief.stage.get_texture())
		dirty = false
	var size: Vector2 = w.get_viewport_rect().size
	if size != _screen.size:
		_screen.size = size
		_globe.set_shader_parameter("view_size", size)
	_relief.stage.size = Vector2i((size * minf(2.0, 2880.0 / size.x)).round())
	_relief.camera.size = size.y
	var travel := pose.pose(_origin, _zoom, progress, size, w._rot_index)
	# Follow the lot at 1:1 during the close shot. Widen the same buffer
	# along the camera arc to cover the entire world without a giant texture.
	var density := clampf(pose.zoom, 1.0 / Pose.WORLD_SCALE, 1.0)
	var center := _origin * (1.0 - smoothstep(0.18, 0.65, travel))
	var offset := (Vector2(BUFFER) * 0.5 - center * density).round()
	var transform := Transform2D(Vector2(density, 0), Vector2(0, density), offset)
	RenderingServer.viewport_set_canvas_transform(_ground.get_viewport_rid(), _canvas, transform)
	_globe.set_shader_parameter("source_offset", offset)
	_globe.set_shader_parameter("ground_density", density)
	pose.bind(_globe)
	for ink in _relief.materials:
		pose.bind(ink)
	_globe.set_shader_parameter("travel", travel)
	_globe.set_shader_parameter("elapsed", _elapsed)
	_relief.sync()

func step(w, dt: float) -> void:
	if not active:
		return
	if w.sim.grid != _grid or not w.is_continent_mode():
		close(w)
		return
	if not w.frozen:
		_elapsed += dt
	if _returning:
		progress = maxf(0.0, progress - dt / RETURN)
		if progress <= 0.0:
			close(w)
			w.land(_origin, _zoom)
			return
	else:
		progress = minf(1.0, progress + dt / DEPART)
	_draw(w)

func pick(w, pixel: Vector2) -> Vector2i:
	if not active or progress < 1.0 or _returning:
		return Vector2i(-1, -1)
	var pos := pose.unproject(pixel)
	if not pos.is_finite():
		return Vector2i(-1, -1)
	var cell: Vector2i = w.pick(pos)
	if not w.sim.grid.is_in_bounds(cell.x,cell.y) or w.sim.grid.get_terrain(cell.x, cell.y) == Gen.TERRAIN_RIVER:
		return Vector2i(-1, -1)
	return cell

func handle(w, event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.meta_pressed or event.ctrl_pressed or event.alt_pressed:
			return
		match event.keycode if event.keycode != KEY_NONE else event.physical_keycode:
			KEY_Z:
				_returning = not _returning
			KEY_ESCAPE:
				_returning = true
			KEY_SPACE:
				w.frozen = not w.frozen
	elif event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				_returning = true
			MOUSE_BUTTON_WHEEL_DOWN:
				_returning = false
			MOUSE_BUTTON_LEFT:
				var cell := pick(w, event.position)
				if cell.x >= 0:
					_origin = w.project(Vector2(cell))
					_zoom = maxf(2.0, _zoom)
					_returning = true
	elif event is InputEventMagnifyGesture:
		_pinch += event.factor - 1.0
		if absf(_pinch) >= 0.14:
			_returning = _pinch > 0
			_pinch = 0.0

func close(w, exiting := false) -> void:
	if not active:
		return
	active = false
	_grid = null
	RenderingServer.viewport_remove_canvas(_ground.get_viewport_rid(), _canvas)
	_screen.texture = null
	_globe.set_shader_parameter("ground_map", null)
	_globe.set_shader_parameter("skyline", null)
	_globe.set_shader_parameter("coast", null)
	_globe = null
	_relief.release()
	_relief = null
	_layer.queue_free()
	_coast.queue_free()
	_ground.queue_free()
	if not exiting:
		w._chunk_renderer.update_frustum_culling(w._last_cull_rect)
