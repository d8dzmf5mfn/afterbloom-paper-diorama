extends Node2D

## A single anchored relief. Camera turns select authored sheets, never rotated pixels.
const FRAME := Vector2i(960,600)
const ORIGIN := Vector2(-480,-310)
const FPS := 24
const Grade = preload("res://shaders/iso_diorama_grade.gdshader")
const Water = preload("res://shaders/iso_water_reflection.gdshader")
const Shadow = preload("res://shaders/iso_shadow_composite.gdshader")
var turns: Array
var angle := 3
var clock := 0.0
var paused := false
var evening := false
var mirror_on := true
var falls: Sprite2D
var water: ShaderMaterial
var stage: Node2D
var cache := {}
var invalid := false
var cast: SubViewport
var mirror: SubViewport
var tree_count := 0

func read(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string("res://"+path))

func tex(key: String) -> Texture2D:
	if not cache.has(key):
		var im := Image.new()
		if im.load_png_from_buffer(FileAccess.get_file_as_bytes("res://"+key+".png"))!=OK:
			push_error("Missing "+key)
			invalid=true
			return null
		cache[key]=ImageTexture.create_from_image(im)
	return cache[key]

func material(shader: Shader, pairs: Dictionary) -> ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=shader
	for key in pairs: m.set_shader_parameter(key,pairs[key])
	m.set_shader_parameter("dusk_amount",0.74 if evening else 0.11)
	m.set_shader_parameter("sun_dir",Vector3(-0.78,0.48,0.40).normalized() if evening else Vector3(-0.60,0.72,0.35).normalized())
	return m

func grade(normal: String, finish: String = "") -> Material:
	var opts: Dictionary={}
	if normal!="":
		opts["normal_tex"]=tex(normal)
		opts["has_normal"]=1.0
	if finish!="": opts[finish+"_finish"]=true
	return material(Grade,opts)

func plate(parent: Node,key: String,point: Vector2,depth: int,paint: Material) -> Sprite2D:
	var s:=Sprite2D.new()
	s.texture=tex(key)
	s.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	s.centered=false
	s.position=point
	s.material=paint
	s.z_index=depth
	parent.add_child(s)
	return s

func buffer() -> SubViewport:
	var v:=SubViewport.new()
	v.transparent_bg=true
	v.disable_3d=true
	v.world_2d=World2D.new()
	v.size=FRAME
	v.render_target_update_mode=SubViewport.UPDATE_ONCE
	stage.add_child(v)
	v.canvas_transform=Transform2D(0,-ORIGIN)
	return v

func stand(r: int, ground: String, rock: String, river: String) -> void:
	var dry:=tex(ground).get_image()
	var cliff:=tex(rock).get_image()
	var wet:=tex(river).get_image()
	var pine_paints: Array[Material]=[grade("shore/pine0_n","foliage"),grade("shore/pine1_n","foliage")]
	tree_count=0
	# One local tree sample per candidate. Exclude the channel and exposed rock.
	for tree in read("grove.json"):
		var a:=int(tree[0])
		var b:=int(tree[1])
		var kind:=int(tree[2])
		var x:=a-b
		var y:=a+b
		for turn in r:
			var t:=x
			x=-y
			y=t
		var p:=Vector2(x*16,y*8)
		var q:=Vector2i(p-ORIGIN)
		if not Rect2i(Vector2i(6,5),FRAME-Vector2i(12,10)).has_point(q): continue
		var ok:=true
		for d in [Vector2i.ZERO,Vector2i(4,0),Vector2i(-4,0),Vector2i(0,3),Vector2i(0,-3)]:
			if dry.get_pixelv(q+d).a<0.9 or wet.get_pixelv(q+d).a>0.1 or cliff.get_pixelv(q+d).a>0.1: ok=false
		if not ok: continue
		var key:="shore/pine%d"%kind
		var z:=int(p.y)+420
		var slots:=tex(key).get_width()>>6
		for slot in [1,0]+range(2,slots):
			var shown:=plate(stage,key,p,z,pine_paints[kind])
			var shade:=plate(cast,key,p,z,null)
			var echo:=plate(mirror,key,p,z,pine_paints[kind])
			shade.transform=Transform2D(Vector2.RIGHT,Vector2(-1.03,-0.41) if evening else Vector2(-0.72,-0.35),p+Vector2.DOWN)
			echo.transform=Transform2D(Vector2.RIGHT,Vector2(0,-0.84),p+Vector2(0,6))
			for s in [shown,shade,echo]:
				s.offset=Vector2(-32,-56)
				s.region_enabled=true
				s.region_rect=Rect2(64*slot,0,64,64)
		tree_count+=1

func show_turn(r: int) -> void:
	if stage: stage.free()
	cache.clear()
	angle=r
	stage=Node2D.new()
	add_child(stage)
	cast=buffer()
	mirror=buffer()
	var n:=str(r)
	var pin: Dictionary=read("art/pin"+n+".json")
	var distances: Array=read("shore/scales.json")
	var land:="shore/ground"+n
	var river:="shore/river_mask"+n
	var ridge:="art/rock"+n
	var flow:="art/falls"+n
	var reflection:="art/reflection"+n
	for key in ["shore/depth"+n,land,"shore/ground_n"+n,river,"shore/river_bed"+n,ridge,ridge+"_n",reflection]:
		if tex(key)==null or tex(key).get_size()!=Vector2(FRAME): invalid=true
	if int(pin.count)!=FPS or tex(flow)==null or tex(flow).get_size()!=Vector2(pin.width*FPS,pin.height): invalid=true
	if invalid:
		push_error("Incompatible planes or waterfall registration")
		get_tree().quit(1)
		return
	plate(mirror,reflection,ORIGIN,0,null)
	plate(stage,"shore/river_bed"+n,ORIGIN,-32,grade(""))
	water=material(Water,{"reflection_tex":mirror.get_texture(),"has_reflection":float(mirror_on),
			"ice_map":tex("shore/depth"+n),"has_ice_map":1.0,"ice_dist_scale":float(distances[r]),
			"river_mask":tex(river),"canvas_size":Vector2(FRAME),"local_river_optics":true})
	plate(stage,river,ORIGIN,-28,water)
	plate(stage,land,ORIGIN,-24,grade("shore/ground_n"+n,"ground"))
	plate(stage,land,ORIGIN,-14,material(Shadow,{"shadow_tex":cast.get_texture(),"island_clip_tex":tex(land)}))
	plate(stage,ridge,ORIGIN,0,grade(ridge+"_n"))
	falls=plate(stage,flow,Vector2(pin.x,pin.y),1,grade(""))
	falls.hframes=FPS
	stand(r,land,ridge,river)
	sample(clock)
	print("Fjord ",r,"  frame ",falls.frame,"  shore pines ",tree_count,"  pivot ",falls.position)

func sample(t: float) -> void:
	clock=t
	falls.frame=floori(t*FPS+0.00001)%FPS
	water.set_shader_parameter("time_sec",clock)

func _ready() -> void:
	turns=read("turns.json")
	var cam:=Camera2D.new()
	cam.zoom=Vector2(2,2)
	cam.position=Vector2(0,-54)
	add_child(cam)
	show_turn(int(turns.back()))
	if "--verify" in OS.get_cmdline_user_args():
		paused=true
		verify.call_deferred()

func _process(dt: float) -> void:
	if not paused and not invalid: sample(clock+dt)

func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo): return
	match e.keycode:
		KEY_SPACE: paused=not paused
		KEY_L:
			evening=not evening
			show_turn(angle)
		KEY_M:
			mirror_on=not mirror_on
			water.set_shader_parameter("has_reflection",float(mirror_on))
		KEY_RIGHT,KEY_LEFT:
			var i:=turns.find(float(angle))
			show_turn(int(turns[posmod(i+(1 if e.keycode==KEY_RIGHT else -1),turns.size())]))

func verify() -> void:
	var captures:=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="): captures=arg.trim_prefix("--capture=")
	if captures!="" and DisplayServer.get_name()=="headless":
		push_error("Use a real display for PNG capture")
		get_tree().quit(1)
		return
	for r in turns:
		show_turn(int(r))
		if invalid: return
		for frame in FPS*2:
			sample(float(frame)/FPS)
			if falls.frame!=frame%FPS or tree_count<1:
				get_tree().quit(1)
				return
		sample(13.0/FPS)
		if captures!="":
			for f in 4: await RenderingServer.frame_post_draw
			var im:=get_viewport().get_texture().get_image()
			if im==null or im.get_size()!=Vector2i(1600,900) or im.save_png(captures.path_join("fjord%d.png"%int(r)))!=OK:
				get_tree().quit(1)
				return
		else: await get_tree().process_frame
	print("PASS  ",turns.size()," directions, registered sheets and two complete water cycles each")
	get_tree().quit()
