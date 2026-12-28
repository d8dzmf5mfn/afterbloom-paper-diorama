extends Node2D
## Tidepost | North Spit, a fixed 15 x 15 paper harbor
const ORIGIN := Vector2(-256, -144)
const SIZE := Vector2i(512, 320)
const TILES := "tiles/diorama_"
const GROVE := "weather_maps/trees/grove/"
const HOME := "buildings/bldg_"
const VIEWS := ["day", "dusk", "night"]
const WOOD := [
	[-16,-94,"spire"],[18,-92,"shield_tall"],[31,-80,"fjord_short"],
	[-50,-81,"lee"],[-91,-66,"fjord_tall"],[-108,-52,"shield_short"],
	[-7,-67,"copper_maple"],[23,-64,"crown"],[102,-60,"spire"],
	[97,-45,"slope"],[151,-31,"fjord_tall"],[163,-26,"shield_short"],
	[179,-14,"lee"],[201,-6,"copper_maple"],[157,5,"lake_maple"],
	[-168,-25,"shield_tall"],[-189,-11,"slope"],[-206,0,"lee"],
	[-164,-2,"copper_maple"],[-102,-34,"lake_maple"],[-26,-45,"shield_short"],[11,-50,"copper_maple"]]
const Motion = preload("res://motion.gd")
var traffic := Motion.new()
var clock_s := 0.0
var frozen := false
var light := 1
var shadow: SubViewport
var mirror: SubViewport
var world: Node2D
var layers: Array[ShaderMaterial] = []
var timed: Array[ShaderMaterial] = []
var casters: Array[Dictionary] = []
var leaves: Array[Dictionary] = []
var lights := PackedVector4Array()
var previous_pose := -1
var textures := {}
var lens: ShaderMaterial

func _tex(key: String) -> Texture2D:
	if not textures.has(key):
		var path := "res://assets/iso/" + key + ".png"
		if key == "shore_distance": path = "res://assets/data/shore_distance.png"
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
	camera.position = Vector2(0,-5)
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
	shadow = _surface("Silhouette")
	mirror = _surface("BankMirror")
	_sheet(self,TILES+"river_bed",ORIGIN,-32,_grade("","ground"))
	var water := _shader("water_reflection")
	water.set_shader_parameter("reflection_tex",mirror.get_texture())
	water.set_shader_parameter("river_mask",_tex(TILES+"river_mask"))
	water.set_shader_parameter("local_river_optics",true)
	water.set_shader_parameter("has_ice_map",1.0)
	water.set_shader_parameter("ice_map",_tex("shore_distance"))
	water.set_shader_parameter("ice_dist_scale",3.0)
	_sheet(self,TILES+"river_mask",ORIGIN,-28,water)
	_sheet(self,TILES+"ground_day",ORIGIN,-24,_grade(TILES+"ground","ground"))
	var shade := _shader("shadow_composite")
	shade.set_shader_parameter("shadow_tex",shadow.get_texture())
	shade.set_shader_parameter("island_clip_tex",_tex(TILES+"island_clip"))
	_sheet(self,TILES+"island_clip",ORIGIN,-14,shade)
	var air := _shader("atmosphere_overlay")
	air.set_shader_parameter("slab_half_extents",Vector2(240,120))
	_sheet(self,TILES+"island_clip",ORIGIN,2020,air)
	_harbor()
	if "--proof" in OS.get_cmdline_user_args() or "--sequence" in OS.get_cmdline_user_args():
		frozen = true
		_proof.call_deferred()

func _harbor() -> void:
	world = Node2D.new()
	add_child(world)
	var sites := [[-131,0,"cottage_new_england"],[-58,-33,"return_e2_cottage_new_england"],
		[125,-13,"return_e1_cottage_new_england"]]
	for site in sites:
		var foot := Vector2(site[0],site[1])
		var key: String = HOME + site[2]
		_object(key,foot,Vector2(40,74),roundi(foot.y)+165,_grade(key,"architectural",true))
		lights.append(Vector4(foot.x-5,foot.y-15,48,1.0))
	var tower := "harbor/north_light"
	lens = _grade(tower,"architectural",true)
	_object(tower,Vector2(57,-19),Vector2(40,120),192,lens)
	lights.append(Vector4(55,-107,44,1.0))
	lights.append(Vector4(51,-16,36,.95))
	for x in [-138,39]:
		for part in ["pier","rail"]:
			var k: String = "harbor/"+part
			_wharf(k,x,300 if part=="pier" else 328)
		lights.append(Vector4(x+65,14,39,1.12))
	for cell in WOOD:
		var foot := Vector2(cell[0],cell[1])
		var z := roundi(foot.y)+180
		var key := GROVE + String(cell[2])
		var paint := _grade(key,"foliage")
		for slot in [1,0]+range(2,_tex(key).get_width() >> 6):
			_object(key,foot,Vector2(32,56),z,paint,slot,z >> 3)
	traffic.mount(self)
	lighting(light)
	pose(int(clock_s*4))

# Mirror each strip around its own near toe. On the SW long face,
# j=9, so y=floor(x/2)+9. At the SE head i=56 and y=56-ceil(x/2).
func _wharf(key: String, start: int, z: int) -> void:
	var paint := _grade(key,"architectural",key!="harbor/rail")
	var origin := Vector2(start,9)
	var offset := Vector2(18,30)
	_sheet(world,key,origin-offset,z,paint)
	for x in range(-12,69):
		var toe_y := minf(floorf(x*.5)+9,56-ceilf(x*.5))
		var toe := origin+Vector2(x,toe_y+7)
		var cast := _sheet(shadow,key,toe,z,null)
		var echo := _sheet(mirror,key,toe,z,paint)
		for strip in [cast,echo]:
			strip.region_enabled = true
			strip.region_rect = Rect2(x+18,0,1,84)
			strip.offset = Vector2(0,-37-toe_y)
		echo.transform = Transform2D(Vector2.RIGHT,Vector2(0,-.82),toe)
		casters.append({"node":cast,"foot":toe,"tree":true})

func _object(key: String, foot: Vector2, anchor: Vector2, z: int, paint: Material,
		slot := -1, phase := 0) -> void:
	var front := _sheet(world,key,foot,z,paint)
	var cast := _sheet(shadow,key,foot,z,null)
	var echo := _sheet(mirror,key,foot,z,paint)
	# The fixed study uses a simple compressed reflection at the foot.
	var extra := 12
	echo.transform = Transform2D(Vector2.RIGHT,Vector2(0,-0.82),foot+Vector2(0,extra))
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
	traffic.sample(self,clock_s)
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
	traffic.sample(self,clock_s)

func _time(t: float) -> void:
	# Two unequal sweeps of the Fresnel lens every four seconds.
	var angle := t*TAU/4.0
	var power := pow(maxf(cos(angle),0.0),12.0)+.65*pow(maxf(-cos(angle),0.0),18.0)
	lens.set_shader_parameter("beacon", .32+.68*power)
	for m in timed:
		m.set_shader_parameter("time_sec",t)

func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo): return
	if event.is_command_or_control_pressed() or event.alt_pressed: return
	match event.keycode:
		KEY_L: lighting((light+1)%3)
		KEY_SPACE: frozen = not frozen
		KEY_R: seek(0.0)

func seek(t: float) -> void:
	clock_s = t
	pose(int(t*4))
	_time(t)
	traffic.sample(self,t)

func _proof() -> void:
	var sequence := "--sequence" in OS.get_cmdline_user_args()
	var count := 391 if sequence else 7
	print("Capturing ",count," frames")
	var where := "res://../proof/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(where))
	var start := 0
	for arg in OS.get_cmdline_user_args():
		if sequence and arg.begins_with("--from="):
			start = clampi(arg.trim_prefix("--from=").to_int(),0,383)+7
	for i in range(start,count):
		if i%48==0: print("Frame ",i)
		if i<7: lighting(i if i<3 else 1)
		seek((i-7)/24.0 if i>=7 else [3.15,3.15,3.15,0.0,4.75,6.5,10.25][i])
		for frame in (2 if i>=7 else 4): await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var name := ("frame_%03d" % (i-7)) if i>=7 else String(["day","dusk","night","west","approach","east","home"][i])
		if img == null or img.get_size()!=Vector2i(1280,720) or img.save_png(where+name+".png") != OK:
			push_error("Cannot capture a proof")
			get_tree().quit(1)
			return
	print("Native 1280 x 720 frames saved ",count)
	get_tree().quit()
