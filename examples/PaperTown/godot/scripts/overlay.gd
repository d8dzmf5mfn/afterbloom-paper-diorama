extends Node2D
const Grid = preload("res://scripts/iso/iso_grid_math.gd")
const Board = preload("res://scripts/board.gd")
const INK := Color("433437")
const PAPER := Color("fff4d4")
const MINT := Color("a6dfa0")
const CORAL := Color("ff7054")
const GOLD := Color("ffcd55")
const NONE := Vector2i(-100,-100)

var view
var cell := NONE
var tool := "road"
var style := "algarve"
var show_grid := false
var ghost: Sprite2D
var valid := false
const FEEDBACK_SECONDS := 0.245
var feedback_age := 1.0
var changed := Rect2i()
var lifting := false

func indicate(area: Rect2i, reverse: bool) -> void:
	# A new edit replaces the previous drawing immediately. No input is queued.
	changed = area
	lifting = reverse
	feedback_age = 0.0
	queue_redraw()

func _process(delta: float) -> void:
	advance(delta)

func advance(delta: float) -> void:
	if feedback_age >= 1.0: return
	feedback_age = minf(1.0,feedback_age + delta/FEEDBACK_SECONDS)
	queue_redraw()

func _edit_marks() -> void:
	if feedback_age >= 1.0: return
	var corners := Grid.footprint_diamond_points(changed.position,changed.size)
	var center := Grid.footprint_center_world(changed.position,changed.size)
	var opacity := 1.0 - feedback_age*feedback_age
	var color := GOLD if lifting else PAPER
	var distance := feedback_age if lifting else pow(1.0-feedback_age,2)
	for i in 4:
		var tip := corners[i]
		var outward := (tip-center).normalized()
		var offset := (outward*distance*5).round()
		for side in [-1,1]:
			var end := tip.lerp(corners[posmod(i+side,4)],0.27)
			draw_line(tip+offset+Vector2.DOWN,end+offset+Vector2.DOWN,Color(INK,opacity*0.75),1.5)
			draw_line(tip+offset,end+offset,Color(color,opacity),1.25)

func _route(board: Board) -> void:
	# Connect centers once per shared edge. Isolated pavers stay red.
	for p in board.reached:
		for step in [Vector2i.RIGHT,Vector2i.DOWN]:
			var q: Vector2i = p+step
			if not board.reached.has(q): continue
			var a := Grid.grid_to_world(p)
			var b := Grid.grid_to_world(q)
			draw_line(a,b,Color("f8edc0"),2.6)
			draw_line(a,b,Color("36704e"),1.45)


func _ready() -> void:
	z_index = 2050
	ghost = Sprite2D.new()
	ghost.centered = false
	ghost.offset = -Vector2(40,74)
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ghost.show_behind_parent = true
	add_child(ghost)

func preview(p: Vector2i, choice: String, roof: String) -> void:
	cell = p
	tool = choice
	style = roof
	valid = view.board.check(tool,p).is_empty()
	ghost.visible = tool == "house" and Board.inside(p) and p.x >= 4
	if ghost.visible:
		ghost.texture = view._tex(view.HOME+"cottage_"+style)
		ghost.position = Grid.footprint_bottom_world(p,Board.HOME)
		ghost.modulate = Color(1,1,1,0.66) if valid else Color(1,0.47,0.42,0.41)
	# Fade only overlapping artwork. The board and its occlusion maps stay intact.
	var focus := Grid.grid_to_world(p)
	for s: Sprite2D in view.faces:
		var obscures := s.position.y > focus.y and s.is_pixel_opaque(s.to_local(focus))
		s.modulate.a = 0.32 if (obscures and tool != "erase") or show_grid else 1.0
	queue_redraw()

func _outline(p: Vector2i, size: Vector2i, tint: Color, fill: float) -> void:
	var corners := Grid.footprint_diamond_points(p,size)
	draw_colored_polygon(corners,Color(tint,fill))
	corners.append(corners[0])
	draw_polyline(corners,tint,0.74)

func _draw() -> void:
	if not view: return
	var b: Board = view.board
	if show_grid:
		for x in range(4,Board.SIDE):
			for y in Board.SIDE:
				_outline(Vector2i(x,y),Vector2i.ONE,Color(INK,0.38),0.02)
	for p in b.roads:
		if not b.reached.has(p):
			_outline(p,Vector2i.ONE,CORAL,0.24)
		elif show_grid:
			_outline(p,Vector2i.ONE,MINT,0.27)
	if show_grid: _route(b)
	_edit_marks()
	# The centre tile has a gold diamond, linked roofs have a tick.
	var hub := Grid.grid_to_world(Board.CENTER)
	for r in [7,5,2]:
		var corners := PackedVector2Array([hub+Vector2(-r,0),hub+Vector2(0,-r*0.67),
			hub+Vector2(r,0),hub+Vector2(0,r*0.67)])
		draw_colored_polygon(corners,GOLD if r == 5 else INK)
	for p in b.houses:
		var center := Grid.footprint_bottom_world(p,Board.HOME)-Vector2(0,77)
		if show_grid:
			center = Grid.footprint_center_world(p,Board.HOME)
			_outline(p,Board.HOME,INK,0.36)
			_outline(p,Board.HOME,PAPER,0.22)
		var linked := b.linked.has(p)
		if linked and not show_grid: continue
		_badge(center,linked)
	if not Board.inside(cell): return
	var size := Board.HOME if tool == "house" else Vector2i.ONE
	var first := cell
	if tool == "erase" and b.house_at(cell).x >= 0:
		first = b.house_at(cell)
		size = Board.HOME
	var color := MINT if valid else CORAL
	if valid and tool == "erase": color = GOLD
	_outline(first,size,color,0.36)
	if not valid:
		var point := Grid.grid_to_world(cell)
		for sign_x in [-1,1]:
			var d := Vector2(3*sign_x,3)
			draw_line(point-d,point+d,INK,2)
			draw_line(point-d,point+d,PAPER,1)

func _badge(center: Vector2, linked: bool) -> void:
	# One art pixel per step, with a warm rim and a downward pointer.
	var shape := ["..#####..",".#hhhhh#.","#hhhhhhh#","#.......#","#.......#",
		"#.......#","#.......#",".#.....#.","..##.##..","...#.#...","....#...."]
	var marks := [".........",".........","....x....","....x....","....x....",
		".........","....x...."] if not linked else [".........",".........",".........",
		"......x..",".....x...","..x.x....","...x....."]
	for y in shape.size():
		for x in 9:
			var token: String = shape[y][x]
			var shade := INK if token == "#" else PAPER
			if token == ".":
				if (x<2 or x>6) and (y<2 or y>=7): continue
				if y>=8 and x!=4: continue
				shade = MINT if linked else GOLD
			if y<marks.size() and marks[y][x]=="x": shade = INK
			draw_rect(Rect2(center+Vector2(x-4,y-4),Vector2.ONE),shade)
