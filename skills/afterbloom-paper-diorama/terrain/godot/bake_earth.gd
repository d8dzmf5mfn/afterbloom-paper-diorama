extends SceneTree
## Run in a fresh assembled Terrain Atlas with an actual renderer.
## Draw the same masks in the same map window. The coast never follows a wave.
var world
var output: String
const Size := Vector2i(3200,1728)

func _initialize() -> void:
	bake.call_deferred()

func bake() -> void:
	world=load("res://terrain.tscn").instantiate()
	root.add_child(world)
	world.set_process(false)
	output=world.option("out", "")
	if not output.is_absolute_path() or DirAccess.dir_exists_absolute(output):
		push_error("Pass --out=/new/absolute/folder")
		quit(1)
		return
	if world.layout!=3 or world._rot_index!=0 or world.light!=0 or world.winter:
		push_error("Use the daylight Atlantic map at turn 0")
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:
		quit(1)
		return
	var water := SubViewport.new()
	water.disable_3d=true
	water.transparent_bg=true
	water.world_2d=World2D.new()
	water.size=Size
	water.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(water)
	water.canvas_transform=Transform2D(Vector2(0.25,0),Vector2(0,0.25),Vector2(Size)*0.5)
	for plate in world._chunk_renderer._water_slab_plates:
		var stamp:=Sprite2D.new()
		stamp.texture=plate.river_mask_tex
		stamp.centered=false
		stamp.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		stamp.position=plate.position+plate.water_sprite.position
		water.add_child(stamp)
	for i in 4: await RenderingServer.frame_post_draw
	if not world.orbit.active: world.enter_orbit()
	world.orbit.progress=1.0
	world.orbit.step(world,0.0)
	for i in 5: await RenderingServer.frame_post_draw
	var ocean:=water.get_texture().get_image()
	ocean.convert(Image.FORMAT_RGBA8)
	var alpha:=Image.create_empty(Size.x,Size.y,false,Image.FORMAT_L8)
	var src:=ocean.get_data()
	var bits:=PackedByteArray()
	bits.resize(Size.x*Size.y)
	for i in bits.size(): bits[i]=src[i*4+3]
	alpha.set_data(Size.x,Size.y,false,Image.FORMAT_L8,bits)
	var surfaces := {"plate.png":world.orbit._ground.get_texture().get_image(),
		"coast.png":world.orbit._coast.get_texture().get_image(),"water.png":alpha}
	for name in surfaces:
		if surfaces[name].save_png(output.path_join(name))!=OK:
			quit(1)
			return
	var land:=PackedByteArray()
	for t in world.sim.grid.terrain: land.append(int(t!=CityGrid.TERRAIN_RIVER))
	var file:=FileAccess.open(output.path_join("land.bin"),FileAccess.WRITE)
	if not file: quit(1);return
	file.store_buffer(land)
	file.close()
	world.orbit.close(world,true)
	world.queue_free()
	water.queue_free()
	await process_frame
	await process_frame
	print("Baked Atlantic terrain, coast, water and ",land.size()," pick cells")
	quit()
