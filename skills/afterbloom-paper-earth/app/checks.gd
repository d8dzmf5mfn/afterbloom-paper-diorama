extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var e=load("res://earth.tscn").instantiate()
	root.add_child(e)
	await process_frame
	e.set_process(false)
	var failures:=0
	var count:=0
	for tilt in [Vector2.ZERO,Vector2(0.22,-0.14),Vector2(-0.15,0.16)]:
		e.tilt=tilt
		e.redraw()
		for y in range(0,384,3):
			for x in range(0,384,3):
				var c:=Vector2i(x,y)
				var p:Vector2=e.world(c)
				var pos:Vector2=e.pose.project(p)
				if e.pose.point(p).z<0.05: continue
				count+=1
				var expected:= c if e.land[y*384+x] else Vector2i(-1,-1)
				if e.pick(pos)!=expected: failures+=1
	if e.pick(Vector2.ZERO)!=Vector2i(-1,-1): failures+=1
	print("Earth inverse checks: ",count," sampled, ",failures," failed")
	e.free()
	quit(1 if failures else 0)
