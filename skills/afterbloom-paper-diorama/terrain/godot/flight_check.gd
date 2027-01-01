extends SceneTree
var checks := 0
var failures := 0
func check(x:bool,n:String):
	checks+=1
	if not x:
		print("FAILED ",n)
		failures+=1
func _initialize(): run.call_deferred()
func key(w,code):
	var k:=InputEventKey.new()
	k.keycode=code
	k.pressed=true
	w._unhandled_input(k)
func run():
	var w=load("res://terrain.tscn").instantiate()
	root.add_child(w)
	w.set_process(false)
	await process_frame
	var world=w.sim.grid
	var saved:={}
	for i in 4:
		if not w.orbit.active: key(w,KEY_Z)
		check(w.orbit.active,"start")
		w.orbit.step(w,.9)
		key(w,KEY_ESCAPE)
		w.orbit.step(w,1.7)
		check(not w.orbit.active,"interrupt")
		key(w,KEY_Z)
		w.orbit.step(w,2.7)
		check(w.orbit.progress==1.0,"finish")
		for cell in [Vector2i(114,225),Vector2i(307,115),Vector2i(257,123),Vector2i(245,195)]:
			var plane=w.project(cell)
			var pixel=w.orbit.pose.project(plane)
			var back=w.orbit.pose.unproject(pixel)
			check(plane.distance_to(back)<.025,"inverse")
			var found=w.orbit.pick(w,pixel)
			check(found==cell,"tile "+str(cell)+" -> "+str(found))
			# Compare fixed geography at sea level. Elevated terrain has parallax.
			# The surface point is checked independently by the inverse and pick tests above.
			var ground=w.Grid.grid_to_world(Vector2(cell),384,384,i)
			var reference=w.orbit.pose.project(ground)
			if i==0: saved[cell]=reference
			else: check(reference.distance_to(saved[cell])<.01,"north "+str(cell))
		for water in [Vector2i(331,331),Vector2i(332,222),Vector2i(58,195)]:
			var mouse=w.orbit.pose.project(w.project(water))
			check(w.orbit.pick(w,mouse).x<0,"water "+str(water)+" turn "+str(i))
		check(w.orbit.pick(w,Vector2.ZERO).x<0,"space")
		var mb:=InputEventMouseButton.new()
		mb.pressed=true
		mb.button_index=MOUSE_BUTTON_LEFT
		mb.position=w.orbit.pose.project(w.project(Vector2(307,115)))
		w._unhandled_input(mb)
		w.orbit.step(w,2.0)
		check(not w.orbit.active and w.camera.position.distance_to(w.project(Vector2(307,115)))<2,"land")
		check(w.sim.grid==world,"same world")
		await process_frame
		print("Turn ",i," checked.")
		if i<3: w.turn(1)
		await process_frame
	w.jump(19)
	check(not w.enter_orbit(),"valley")
	w.queue_free()
	for i in 4: await process_frame
	check(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)==0,"leaks")
	print("Live atlas: ",checks," checks, ",failures," failed")
	quit(int(failures>0))
