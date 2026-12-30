extends SceneTree
## Test the actual entry scene. A display is required only for --shots and --frames.
const Board = preload("res://scripts/board.gd")
const Grid = preload("res://scripts/iso/iso_grid_math.gd")
const ROUTE := [Vector2i(10,7),Vector2i(10,6),Vector2i(10,5),Vector2i(10,4),
	Vector2i(9,8),Vector2i(9,9),Vector2i(9,10),Vector2i(7,8),Vector2i(11,7)]
const HOMES := [Vector2i(5,8),Vector2i(12,6)]
var game
var total := 0
var failed := 0
var frames := 0
var output := ""
var movie := false

func _initialize() -> void:
	_run.call_deferred()

func expect(value: bool, message: String) -> void:
	total += 1
	if not value:
		failed += 1
		push_error(message)

func logic() -> void:
	var b := Board.new()
	expect(b.linked.size()==1 and b.left()==10,"initial graph")
	for x in Board.SIDE:
		for y in Board.SIDE:
			var p := Vector2i(x,y)
			expect(Grid.world_to_grid(Grid.grid_to_world(p))==p,"projection inverse %s"%p)
	for at in [Vector2i(-1,7),Vector2i(3,4),Vector2i(0,6),Vector2i(13,8),Vector2i(7,6),
			Vector2i(5,5),Vector2i(12,2)]:
		expect(not b.place("house",at),"Footprint rejection %s"%at)
	expect(not b.place("erase",Vector2i(6,6)) and not b.place("erase",Board.CENTER),"protected starts")
	expect(not b.place("house",HOMES[0],"unknown") and not b.undo(),"no invalid edits")
	expect(b.place("road",Vector2i(10,8)) and not b.reached.has(Vector2i(10,8)),"no diagonal")
	expect(b.undo() and b.left()==10,"undo isolated road")
	for i in 10:
		expect(b.place("road",Vector2i(5+i%5,2+i/5)),"use road %d"%i)
	expect(not b.place("road",Vector2i(10,6)) and b.left()==0,"tile limit")
	expect(b.place("erase",Vector2i(5,2)) and b.left()==1,"erase refunds tile")
	b = Board.new()
	for p in HOMES: expect(b.place("house",p),"place house")
	expect(not b.place("house",Vector2i(11,8)),"house limit")
	for p in ROUTE: expect(b.place("road",p),"route %s"%p)
	expect(b.won() and b.left()==1,"winning route")
	expect(b.place("erase",ROUTE[0]) and not b.won(),"sever road")
	expect(b.undo() and b.won(),"undo restores graph")
	expect(b.place("erase",HOMES[1]+Vector2i.ONE) and not b.won(),"erase via other corner")
	expect(b.undo() and b.won(),"undo restores house")

func settle() -> void:
	for i in 3: await process_frame

func key(code: Key) -> void:
	for pressed in [true,false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
		root.push_input(e,true)
		await process_frame

func mouse(pos: Vector2, click: bool) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = pos
	root.push_input(motion,true)
	await process_frame
	if click:
		for pressed in [true,false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.position = pos
			e.pressed = pressed
			root.push_input(e,true)
			await process_frame

func at(cell: Vector2i, click := true) -> void:
	var pos: Vector2 = game.get_canvas_transform()*Grid.grid_to_world(cell)
	await mouse(pos,click)

func capture(label: String, count := 1) -> void:
	if not movie:
		game.overlay.advance(1.0)
		game.hud.advance(1.0)
	if output.is_empty(): return
	await settle()
	for i in (count if movie else 1):
		var stamp := frames/12.0 if movie else 1.0
		game.view.pose(int(stamp*4.0))
		game.view._time(stamp)
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		var name := "frame%04d"%frames if movie else label
		expect(shot.get_size()==Vector2i(1280,720),"unexpected capture size")
		expect(shot.save_png(output.path_join(name+".png"))==OK,"write capture "+name)
		frames += 1
		game.overlay.advance(1.0/12.0)
		game.hud.advance(1.0/12.0)

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	movie = "--frames" in args
	if movie or "--shots" in args:
		if DisplayServer.get_name()=="headless" or args.size()!=2 or not args[1].is_absolute_path():
			push_error("Supply --shots or --frames and an absolute new directory on a display")
			quit(2)
			return
		output = args[1]
		if DirAccess.dir_exists_absolute(output) or DirAccess.make_dir_recursive_absolute(output)!=OK:
			push_error("Use a fresh output directory")
			quit(2)
			return
	logic()
	game = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	await settle()
	expect(game.view.clock_s > 0,"live scene clock")
	await key(KEY_SPACE)
	var stopped: float = game.view.clock_s
	await settle()
	expect(game.view.clock_s == stopped,"pause stops animation")
	await key(KEY_SPACE)
	game.view.set_process(false)
	game.overlay.set_process(false)
	game.hud.set_process(false)
	await key(KEY_RIGHT)
	await key(KEY_RIGHT)
	await key(KEY_ENTER)
	expect(game.board.roads.has(Vector2i(10,7)),"keyboard placement")
	await key(KEY_Z)
	await key(KEY_R)
	await key(KEY_ESCAPE)
	expect(not game.confirming,"cancel restart")
	await settle()
	await mouse(Vector2(20,330),false)
	expect(game.view.faces.size()>80 and game.view.lights.size()==3,"art mounted")
	expect(game.view.textures.size()==24,"all 24 renderer maps")
	for face in [game.hud.type,game.hud.strong]:
		expect(face.glyphs.size()==95,"complete printable ASCII")
		for message in game.hud.TIPS.values():
			if face == game.hud.type:
				expect(face.width(message) <= 478,"hint fits: "+message)
	expect(game.hud.type.glyphs["65"].h==11,"native 11 pixel lettering")
	expect(game.hud.TRAY.size == Vector2(512,110),"compact tray")
	var mask := (game.view.textures["tiles/diorama_river_mask"] as Texture2D).get_image()
	var overlap := 0
	for y in 320:
		for x in 512:
			if mask.get_pixel(x,y).a > 0.5:
				var tile := Grid.world_to_grid(Vector2(x+0.5,y+0.5)+game.view.ORIGIN)
				if Board.inside(tile) and tile.x >= 4: overlap += 1
	expect(overlap==0,"river outside all buildable diamonds")
	await capture("start",18)
	await mouse(game.hud.controls.clock.get_global_rect().get_center(),true)
	await create_timer(0.26).timeout
	expect(game.hud.controls.light.visible and game.hud.controls.pause.visible,"clock expands")
	if not movie: await capture("clock")
	await mouse(game.hud.controls.pause.get_global_rect().get_center(),true)
	expect(game.view.frozen,"pause via clock")
	await mouse(game.hud.controls.pause.get_global_rect().get_center(),true)
	await key(KEY_T)
	await create_timer(0.2).timeout
	expect(not game.hud.controls.light.visible and not game.view.frozen,"clock folds")
	await at(Vector2i(3,4))
	expect(game.board.history.is_empty() and game.hud.help.text.contains("water"),"water input rejected")
	await mouse(game.hud.controls.house.get_global_rect().get_center(),true)
	expect(game.tool=="house","tray click")
	expect(game.pointer == game.overlay.NONE and not game.overlay.ghost.visible,"tray clears stale ghost")
	await capture("tray",10)
	await at(HOMES[0],false)
	expect(game.overlay.ghost.visible and game.overlay.valid,"valid preview")
	await capture("placement",14)
	await at(HOMES[0])
	await mouse(Vector2(20,330),false)
	expect(game.overlay.feedback_age==0 and not game.overlay.lifting,"place responds in same input")
	expect(game.overlay.changed==Rect2i(HOMES[0],Board.HOME),"placed lot marked")
	await capture("placed",8)
	await mouse(game.hud.controls.undo.get_global_rect().get_center(),true)
	expect(game.board.houses.size()==3 and game.board.history.is_empty(),"undo from tray")
	expect(game.overlay.lifting and game.overlay.feedback_age==0,"undo responds in same input")
	expect(game.overlay.changed==Rect2i(HOMES[0],Board.HOME),"undo marks original footprint")
	await capture("undo",10)
	expect(game.overlay.feedback_age==1.0,"feedback clears")
	await at(HOMES[0])
	await key(KEY_V)
	if movie:
		await at(HOMES[1],false)
		await capture("second",10)
	expect(game.style=="new_england","roof toggle")
	await at(HOMES[1])
	expect(game.board.houses.size()==5 and game.view.lights.size()==5,"input placed two models")
	await key(KEY_Z)
	expect(game.board.houses.size()==4 and game.view.lights.size()==4,"undo frees render batch")
	await at(HOMES[1])
	await key(KEY_1)
	for p in ROUTE:
		if movie:
			await at(p,false)
			await capture("here",4)
		await at(p)
		if movie:
			await mouse(Vector2(20,330),false)
			await capture("step",4)
		if p==ROUTE[3]:
			expect(game.board.linked.size()==2 and game.board.left()==6,"four-road branch linked")
			await key(KEY_G)
			expect(game.hud.help.text.contains("through roofs"),"route hint")
			expect(game.overlay.show_grid and game.view.faces[0].modulate.a<0.5,"through-roof fade")
			await capture("route",14)
			await key(KEY_G)
	await mouse(Vector2(20,330),false)
	expect(game.board.won() and game.board.left()==1,"input wins game")
	await capture("linked",14)
	await key(KEY_G)
	await capture("plan",14)
	await key(KEY_G)
	await key(KEY_L)
	await capture("dusk",22)
	await key(KEY_L)
	await capture("night",22)
	expect(game.view.light==2,"lighting control")
	await key(KEY_G)
	expect(game.overlay.show_grid,"grid control")
	await key(KEY_3)
	await at(HOMES[0])
	expect(game.board.houses.size()==4 and not game.board.won(),"erase control")
	await key(KEY_SPACE)
	expect(game.view.frozen,"pause control")
	for i in 2: await mouse(game.hud.controls.reset.get_global_rect().get_center(),true)
	expect(game.board.history.is_empty() and game.board.left()==10,"restart button")
	print("PAPER TOWN  checks=",total," failed=",failed," captures=",frames)
	quit(1 if failed else 0)
