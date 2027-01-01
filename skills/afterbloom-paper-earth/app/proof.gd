extends SceneTree
const DIR="res://frames/"
func _initialize():
	run.call_deferred()
func run():
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(DIR)):
		push_error("Choose a clean copy for capture")
		quit(1)
		return
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))!=OK:
		quit(1)
		return
	var e=load("res://earth.tscn").instantiate()
	root.add_child(e)
	e.set_process(false)
	if not e.marker:
		push_error("Specify --pin=114,225")
		quit(1)
		return
	var base:Image
	var changed:=0
	for _n in 5:await RenderingServer.frame_post_draw
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	for i in 192:
		if i==25:
			click.position=e.marker.position+Vector2(0,-10)
			click.pressed=true;e._unhandled_input(click)
			click.pressed=false;e._unhandled_input(click)
			print("Clicked ",e.selected)
		if i==100:e.zooming_out=true
		e._process(1.0/24)
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		if e.destination==Vector2i(114,225) and img.get_size()==Vector2i(1280,720):
			if i==70: base=img
			elif i in [78,88,98]:
				for box in [Rect2i(225,380,135,104),Rect2i(553,60,161,46)]:
					if img.get_region(box).get_data()!=base.get_region(box).get_data():
						push_error("Land moved at rest");quit(1);return
				for box in [Rect2i(662,424,119,10),Rect2i(1040,350,200,170)]:
					if img.get_region(box).get_data()==base.get_region(box).get_data():
						push_error("Water did not change");quit(1);return
				changed+=1
		if img.save_png(DIR+"orbit-%03d.png"%i)!=OK:quit(2);return
	e.free()
	await process_frame
	print("192 frames done. Land and water comparisons: ",changed)
	quit()
