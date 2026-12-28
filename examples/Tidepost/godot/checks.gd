extends SceneTree
## Physical timing and registration checks for the fixed Tidepost shot.
const Harbor = preload("res://bank.tscn")
const Motion = preload("res://motion.gd")
var passed := 0
var failed := 0

func _initialize() -> void:
	check_harbor.call_deferred()

func verify(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		if failed < 10: push_error(label)

func check_harbor() -> void:
	var harbor = Harbor.instantiate()
	root.add_child(harbor)
	harbor.frozen = true
	for idx in 3:
		harbor.lighting(idx)
		verify(harbor.light == idx,"light")
	var wheel := {}
	var poses := {}
	var last := Motion.sample_route(0)
	var sea: Image = harbor._tex("tiles/diorama_river_mask").get_image()
	for i in 385:
		var t := i / 24.0
		harbor.seek(t)
		var state := Motion.sample_route(t)
		verify(last.packet.distance_to(state.packet)<1.5,"jump in passage")
		verify(last.feet.distance_to(state.feet)<1.0,"jump at path turn")
		var x := roundi(state.packet.x)
		for off in [-30,-15,0,15,30]:
			verify(sea.get_pixel(x+256+off,198).a==1.0,"dry keel")
		var nodes: Array = harbor.traffic.parts
		for triplet in nodes:
			verify(triplet[0].region_rect==triplet[1].region_rect and triplet[1].region_rect==triplet[2].region_rect,"atlas phase differs")
			verify(triplet[0].position==triplet[1].position and triplet[0].position.x==triplet[2].position.x,"cast or reflection detached")
		if (t>=6 and t<8) or t>=14:
			verify(last.wheel==state.wheel,"paddle running at berth")
		if t>=6 and t<=8:
			verify(state.feet==Vector2(93,36) and state.packet==Vector2(61,54),"missed arrival")
		wheel[state.wheel]=true
		poses[state.npc.position.x]=true
		last=state
	verify(wheel.size()==8,"paddle poses")
	verify(poses.size()==4,"walking poses")
	verify(last==Motion.sample_route(0.0),"loop boundary")
	harbor.seek(3.15)
	var face: Sprite2D = harbor.traffic.parts[1][0]
	var hold := face.position
	harbor._process(1.0)
	verify(face.position==hold and harbor.clock_s==3.15,"pause")
	harbor.frozen = false
	harbor._process(.75)
	verify(face.position!=hold,"resume")
	harbor.free()
	await process_frame
	print("Tidepost 385 samples, ",passed," passed, ",failed," failed")
	quit(int(failed>0))
