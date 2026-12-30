extends Node2D
## Adapted from the public fixed-camera bank study. Board state is injected by the host.
const Board = preload("res://scripts/board.gd")
const TILES := "tiles/diorama_"
const Grid = preload("res://scripts/iso/iso_grid_math.gd")
const ORIGIN := Vector2(-256, -144)
const SIZE := Vector2i(512, 320)
const GROVE := "weather_maps/trees/grove/"
const DETAILS := "sprites/meadow"
# Decorative tufts grow back on removal. They never invalidate a build.
const PLANTS := {
	# Groups of reeds and low grass on three bends.
	Vector2i(1,8): Vector3i(1,3,-2), Vector2i(1,7): Vector3i(5,-7,0),
	Vector2i(3,12): Vector3i(0,-1,0), Vector2i(3,11): Vector3i(1,-4,0),
	Vector2i(4,7): Vector3i(0,-4,-1), Vector2i(4,6): Vector3i(5,-6,0),
	Vector2i(3,3): Vector3i(1,-3,2), Vector2i(1,4): Vector3i(6,-5,-1),
	# Lower stems gather near shade, leaving the middle for construction.
	Vector2i(0,12): Vector3i(4,2,0), Vector2i(0,10): Vector3i(6,-3,1),
	Vector2i(5,1): Vector3i(2,0,-1), Vector2i(6,1): Vector3i(5,-5,-3),
	Vector2i(8,12): Vector3i(3,-4,0), Vector2i(8,13): Vector3i(5,3,-1),
	Vector2i(10,1): Vector3i(4,-4,-1), Vector2i(9,1): Vector3i(6,2,1),
	Vector2i(7,4): Vector3i(3,1,0), Vector2i(7,5): Vector3i(6,4,-1),
	Vector2i(11,9): Vector3i(5,-3,2), Vector2i(12,9): Vector3i(4,-2,-1),
	Vector2i(12,12): Vector3i(2,-2,1), Vector2i(11,12): Vector3i(6,5,2),
	Vector2i(5,11): Vector3i(4,0,-2), Vector2i(5,12): Vector3i(5,6,0),
	Vector2i(12,5): Vector3i(3,-4,0), Vector2i(13,5): Vector3i(5,-7,-1),
	Vector2i(13,6): Vector3i(6,3,1), Vector2i(12,3): Vector3i(6,5,-1),
}
const HOME := "buildings/bldg_"
const VIEWS := ["day", "dusk", "night"]

const TILESET := "tiles/terrain_tiles"
var board: Board
var faces: Array[Sprite2D] = []
var ink: ShaderMaterial
var clock_s := 0.0
var frozen := false
var light := 0
var slab := Node2D.new()
var shadow: SubViewport
var mirror: SubViewport
var world: Node2D
var layers: Array[ShaderMaterial] = []
var timed: Array[ShaderMaterial] = []
var casters: Array[Dictionary] = []
var leaves: Array[Dictionary] = []
var lights := PackedVector4Array()
var shared_count := 0
var previous_pose := -1
var textures := {}

func _tex(key: String) -> Texture2D:
	if not textures.has(key):
		var path := "res://assets/iso/" + key + ".png"
		# Also works before PNG import or without editor caches.
		var img := Image.new()
		var result := img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
		assert(result == OK, "Missing or invalid PNG " + key)
		textures[key] = ImageTexture.create_from_image(img)
	return textures[key]

func _shader(key: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/iso/iso_" + key + ".gdshader")
	layers.append(m)
	if key in ["paper_backdrop","water_reflection","atmosphere_overlay"]: timed.append(m)
	return m

func _grade(key: String, finish: String, emit := false) -> ShaderMaterial:
	var m := _shader("diorama_grade")
	m.set_shader_parameter(finish + "_finish",true)
	if key != "":
		m.set_shader_parameter("normal_tex",_tex(key + "_n"))
		m.set_shader_parameter("has_normal",1.0)
	if emit:
		m.set_shader_parameter("emit_tex",_tex(key + "_emit"))
		m.set_shader_parameter("has_emit",1.0)
	return m

func _sheet(parent: Node, key: String, pos: Vector2, z: int, mat: Material) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _tex(key)
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = pos
	s.z_index = z
	s.material = mat
	parent.add_child(s)
	return s

func _surface(label: String) -> SubViewport:
	var v := SubViewport.new()
	v.name = label
	v.size = SIZE
	v.disable_3d = true
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(v)
	v.canvas_transform = Transform2D(0, -ORIGIN)
	return v

func _ready() -> void:
	var camera := Camera2D.new()
	camera.zoom = Vector2(2,2)
	camera.position = Vector2(0,26)
	add_child(camera)
	var paper := ColorRect.new()
	var backdrop := CanvasLayer.new()
	backdrop.layer = -10
	add_child(backdrop)
	backdrop.add_child(paper)
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.z_index = -100
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.material = _shader("paper_backdrop")
	slab.z_index = -50
	slab.draw.connect(_draw_slab_shadow)
	add_child(slab)
	shadow = _surface("Silhouette")
	mirror = _surface("BankMirror")

	_sheet(self,TILES+"river_bed",ORIGIN,-32,_grade("","ground"))
	var water := _shader("water_reflection")
	water.set_shader_parameter("reflection_tex",mirror.get_texture())
	water.set_shader_parameter("river_mask",_tex(TILES+"river_mask"))
	water.set_shader_parameter("local_river_optics",true)
	_sheet(self,TILES+"river_mask",ORIGIN,-28,water)
	_sheet(self,TILES+"ground_day",ORIGIN,-24,_grade(TILES+"ground","ground"))
	var shade := _shader("shadow_composite")
	shade.set_shader_parameter("shadow_tex",shadow.get_texture())
	shade.set_shader_parameter("island_clip_tex",_tex(TILES+"island_clip"))
	_sheet(self,TILES+"island_clip",ORIGIN,-14,shade)
	_sheet(self,TILES+"island_clip",ORIGIN,2020,_shader("atmosphere_overlay"))
	ink = _grade("","ground")

	shared_count = layers.size()

func sync(model: Board) -> void:
	board = model
	if world:
		world.free()
		for v in [shadow,mirror]:
			for n in v.get_children(): n.free()
		layers.resize(shared_count)
		leaves.clear()
		casters.clear()
	world = Node2D.new()
	add_child(world)
	lights.clear()

	faces.clear()
	for cell in board.roads:
		if cell in Board.SQUARE: continue
		var road := _sheet(world,TILESET,Grid.grid_to_world(cell)-Vector2(16,8),-20,ink)
		road.region_enabled = true
		road.region_rect = Rect2(board.road_tile(cell)*32,0,32,32)
	var meadow := _grade(DETAILS,"foliage")
	for cell in PLANTS:
		if board.roads.has(cell) or board.house_at(cell).x >= 0: continue
		var foot := Grid.grid_to_world(cell)
		var mark := _sheet(world,DETAILS,foot,Grid.cell_sort_y(cell),meadow)
		var detail: Vector3i = PLANTS[cell]
		mark.offset = Vector2(detail.y,detail.z) - Vector2(16,26)
		mark.region_enabled = true
		mark.region_rect = Rect2(detail.x*32,0,32,32)
		faces.append(mark)
	for cell in board.houses:
		var foot := Grid.footprint_bottom_world(cell,Board.HOME)
		var z := Grid.footprint_sort_y(cell,Board.HOME)
		var key := HOME+"cottage_"+str(board.houses[cell])
		_object(key,foot,Vector2(40,74),z,_grade(key,"architectural",true))
		lights.append(Vector4(foot.x-5,foot.y-15,48,1.0))
	for cell in Board.TREES:
		var foot := Grid.grid_to_world(Vector2(cell))
		var z := Grid.cell_sort_y(Vector2(cell))
		var key := GROVE + String(Board.TREES[cell])
		var paint := _grade(key,"foliage")
		for slot in [1,0]+range(2,_tex(key).get_width() >> 6):
			_object(key,foot,Vector2(32,56),z,paint,slot,z >> 3)
	previous_pose = -1
	lighting(light)
	pose(int(clock_s*4))

func _object(key: String, foot: Vector2, anchor: Vector2, z: int, paint: Material,
		slot := -1, phase := 0) -> void:
	var front := _sheet(world,key,foot,z,paint)
	faces.append(front)
	var cast := _sheet(shadow,key,foot,z,null)
	var echo := _sheet(mirror,key,foot,z,paint)
	# The fixed study uses a simple compressed reflection at the foot.
	echo.transform = Transform2D(Vector2.RIGHT,Vector2(0,-0.82),foot+Vector2(0,4))
	for s in [front,cast,echo]:
		s.offset = -anchor
		if slot >= 0:
			s.region_enabled = true
			s.region_rect = Rect2(slot*64,0,64,64)
	casters.append({"node":cast,"foot":foot,"tree":slot>=0})
	if slot >= 2:
		leaves.append({"copies":[front,cast,echo],"slot":slot,"phase":phase})

func refresh() -> void:
	for v in [shadow,mirror]: v.render_target_update_mode = SubViewport.UPDATE_ONCE

func lighting(index: int) -> void:
	light = index
	slab.queue_redraw()
	var dusk := 1.0 if index == 1 else 0.0
	var night := 1.0 if index == 2 else 0.0
	var sun: Vector3 = [Vector3(-0.60,0.72,0.35),Vector3(-0.78,0.48,0.40),Vector3(0.42,0.72,0.55)][index]
	var lamps := lights.duplicate()
	for i in lamps.size(): lamps[i].w *= 0.48*dusk+night
	for m in layers:
		m.set_shader_parameter("night_amount",night)
		m.set_shader_parameter("dusk_amount",dusk)
		m.set_shader_parameter("sun_dir",sun.normalized())
		m.set_shader_parameter("point_lights",lamps)
		m.set_shader_parameter("point_light_count",lamps.size())
	for part in casters:
		var foot: Vector2 = part.foot
		var sweep := Vector2(0.76,0.36).lerp(Vector2(1.06,0.42),dusk)
		if night > 0:
			var best := INF
			for lamp in lamps:
				var delta := foot-Vector2(lamp.x,lamp.y)
				if delta.length_squared() < best:
					best = delta.length_squared()
					sweep = delta.normalized()*Vector2(0.6,0.32)
		var base := foot + Vector2(0,1 if part.tree else -6)
		part.node.transform = Transform2D(Vector2.RIGHT,-sweep,base)
	refresh()

func pose(frame: int) -> void:
	var tick := frame % 16
	if tick == previous_pose: return
	previous_pose = tick
	for leaf in leaves:
		var row := 0
		if tick%8 in [2,3,4,5]:
			row = 1 + int(tick>=8)*2 + (tick+leaf.phase+leaf.slot)%2
		for copy in leaf.copies:
			copy.region_rect = Rect2(leaf.slot*64,row*64,64,64)
	refresh()

func _process(delta: float) -> void:
	if frozen: return
	clock_s += delta
	pose(int(clock_s*4))
	_time(clock_s)

func _time(t: float) -> void:
	for m in timed:
		m.set_shader_parameter("time_sec",t)

func _draw_slab_shadow() -> void:
	var pts: PackedVector2Array = Grid.slab_diamond_points(Board.SIDE, Board.SIDE)
	var dark_paper: bool = light == 2
	var outer_col: Color = Color(0.05, 0.07, 0.14, 0.18) if dark_paper else Color(0.28, 0.21, 0.14, 0.068)
	var inner_col: Color = Color(0.04, 0.06, 0.12, 0.26) if dark_paper else Color(0.26, 0.19, 0.13, 0.11)

	var outer_pts := PackedVector2Array()
	var inner_pts := PackedVector2Array()
	for p in pts:
		outer_pts.append(p * Vector2(1.025, 1.025) + Vector2(3.0, 22.0))
		inner_pts.append(p * Vector2(0.995, 0.995) + Vector2(1.5, 19.0))
	slab.draw_colored_polygon(outer_pts, outer_col)
	slab.draw_colored_polygon(inner_pts, inner_col)
