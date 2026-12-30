extends Node2D
const Board = preload("res://scripts/board.gd")
const Grid = preload("res://scripts/iso/iso_grid_math.gd")
const Renderer = preload("res://scripts/renderer.gd")
const HUD = preload("res://scripts/hud.gd")
const Overlay = preload("res://scripts/overlay.gd")
const SHORTCUTS := {KEY_1:"road",KEY_2:"house",KEY_3:"erase",KEY_V:"roof",KEY_Z:"undo",
	KEY_T:"clock",KEY_L:"light",KEY_G:"grid",KEY_SPACE:"pause",KEY_ESCAPE:"cancel"}

var board := Board.new()
var view := Renderer.new()
var hud := HUD.new()
var overlay := Overlay.new()
var tool := "road"
var style := "algarve"
var confirming := false
var pointer := Overlay.NONE
var keyboard_cell := Board.CENTER

func _ready() -> void:
	add_child(view)
	view.sync(board)
	overlay.view = view
	add_child(overlay)
	add_child(hud)
	hud.action.connect(act)
	hud.over_controls.connect(hover.bind(Overlay.NONE))
	refresh()

func act(id: String) -> void:
	if id != "reset": confirming = false
	match id:
		"road","house","erase": tool = id
		"undo":
			if board.undo():
				view.sync(board)
				overlay.indicate(board.edited,true)
		"reset":
			if confirming:
				board = Board.new()
				view.sync(board)
				tool = "road"
				overlay.show_grid = false
				overlay.advance(1.0)
				style = "algarve"
			confirming = not confirming
		"clock": hud.toggle_clock()
		"light": view.lighting((view.light+1)%3)
		"pause": view.frozen = not view.frozen
		"grid": overlay.show_grid = not overlay.show_grid
		"roof":
			tool = "house"
			style = "new_england" if style == "algarve" else "algarve"
		"cancel": tool = "road"
	refresh()

func refresh() -> void:
	hud.sync(board,tool,style,view.light,overlay.show_grid,view.frozen,confirming)
	hover(pointer)

func hover(p: Vector2i) -> void:
	pointer = p
	overlay.preview(pointer,tool,style)
	var error := board.check(tool,pointer)
	if confirming: hud.hint("Reset the board? Confirm or press Esc.")
	elif board.won() and not overlay.show_grid: hud.hint("All five linked!  %d roads used." % (Board.BUDGET - board.left()))
	elif Board.inside(pointer) and error: hud.hint(error)
	elif overlay.show_grid: hud.hint("Trace the green route through roofs. G returns to town.")
	elif tool == "house": hud.hint("Place a 2x2 cottage by a road. V swaps roofs.")
	elif tool == "erase": hud.hint("Lift a piece you placed. Starter pieces stay put.")
	elif board.linked.size() == board.houses.size():
		hud.hint("Select Cottage to add a home next to a road.")
	elif board.history.is_empty(): hud.hint("Add two cottages. Link all five to the gold plaza.")
	else: hud.hint("Join roads edge to edge. Press G to see through roofs.")

func pick(screen: Vector2) -> Vector2i:
	return Grid.world_to_grid(get_canvas_transform().affine_inverse() * screen)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var arrows := {KEY_LEFT:Vector2i.LEFT, KEY_RIGHT:Vector2i.RIGHT, KEY_UP:Vector2i.UP, KEY_DOWN:Vector2i.DOWN}
		if event.keycode in SHORTCUTS:
			act(SHORTCUTS[event.keycode])
		elif event.keycode in arrows:
			if Board.inside(pointer): keyboard_cell = pointer
			keyboard_cell = (keyboard_cell + Vector2i(arrows[event.keycode])).clamp(Vector2i.ZERO,Vector2i.ONE*(Board.SIDE-1))
			hover(keyboard_cell)
		elif event.keycode in [KEY_ENTER,KEY_KP_ENTER]:
			if Board.inside(pointer): commit_at(pointer)
		elif event.keycode == KEY_R:
			act("reset")
	elif event is InputEventMouseMotion:
		var cell := pick(event.position)
		if cell != pointer: hover(cell)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			act("cancel")
		elif event.button_index == MOUSE_BUTTON_LEFT:
			commit_at(pick(event.position))

func commit_at(p: Vector2i) -> void:
	pointer = p
	if confirming:
		confirming = false
	elif board.place(tool,p,style):
		view.sync(board)
		overlay.indicate(board.edited,tool == "erase")
		keyboard_cell = p
		pointer = Overlay.NONE
	refresh()
