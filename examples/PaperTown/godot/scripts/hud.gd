extends CanvasLayer
## Neutral controls. Only the host commits edits and owns the puzzle.
signal action(id: String)
signal over_controls
const Type = preload("res://scripts/iso/ui/pixel_type.gd")
const Paper = preload("res://scripts/iso/ui/iso_vellum_draw.gd")
const Motion = preload("res://scripts/iso/ui/iso_tray_motion.gd")
const Shelf = preload("res://scripts/iso/ui/iso_hud_shelf_state.gd")
const DARK := Color("3b2820")
const LIGHT := Color("fff8df")
const TERRA := Color("a95439")
const GOLD := Color("ffd066")
const MOSS := Color("385e38")
const TRAY := Rect2(384,603,512,110)
const CLOCK := Rect2(1092,16,174,42)
const LABELS := ["ROAD","COTTAGE","ERASE"]
const TIPS := {
	"road":"1   Lay a road. Only shared edges connect.",
	"house":"2   Add a cottage. Leave space for a road.",
	"erase":"3   Remove a piece you placed.",
	"roof":"V   Switch between clay and slate cottages.",
	"undo":"Z   Take back your last edit.",
	"reset":"R   Start over. Select twice to confirm.",
	"grid":"G   Show the route through trees and roofs.",
	"clock":"T   Open or close the daylight controls.",
	"light":"L   Switch between daylight, dusk and night.",
	"pause":"Space   Hold or resume the scenery."
}

var controls := {}
var help := {"text":""}
var paper := Control.new()
var type := Type.new("reg")
var strong := Type.new("bold")
var plate := Type.sheet(Paper.TEX_UI_VELLUM_PLATE)
var stamps := Type.sheet("res://assets/iso/ui/ui_tools.png")
var state := Shelf.new()
var motion := Motion.new()
var board
var active := ""
var hovered := ""
var roof := ""
var time := ""
var ink := DARK
var accent := TERRA
var night := false
var grid := false
var paused := false
var confirm := false
var rise := 1.0

func _process(delta: float) -> void:
	advance(delta)

func advance(delta: float) -> void:
	if rise >= 1.0: return
	rise = minf(1.0,rise+delta/0.16)
	paper.queue_redraw()

func _ready() -> void:
	layer = 10
	paper.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)
	paper.draw.connect(_paint)
	_button("clock",CLOCK)
	_button("light",Rect2(870,18,106,36))
	_button("pause",Rect2(978,18,98,36))
	_button("road",Rect2(396,629,86,76))
	_button("house",Rect2(484,629,92,76))
	_button("erase",Rect2(578,629,86,76))
	_button("roof",Rect2(684,636,96,30))
	_button("grid",Rect2(684,669,96,30))
	_button("undo",Rect2(786,636,96,30))
	_button("reset",Rect2(786,669,96,30))
	_pose(0.0)

func _button(id: String, rect: Rect2) -> void:
	var b := Button.new()
	b.position = rect.position
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for style in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
		b.add_theme_stylebox_override(style,StyleBoxEmpty.new())
	b.pressed.connect(func(): action.emit(id))
	b.mouse_entered.connect(_enter.bind(id))
	b.mouse_exited.connect(_enter.bind(""))
	controls[id] = b
	add_child(b)

func _enter(id: String) -> void:
	hovered = id
	if id != "": over_controls.emit()
	paper.queue_redraw()

func _pose(amount: float) -> void:
	for id in ["light","pause"]:
		controls[id].visible = state.clock_expanded and amount > 0.96
	paper.queue_redraw()

func toggle_clock() -> void:
	motion.play(self,state.toggle_clock(),_pose)

func hint(message: String) -> void:
	help.text = message
	paper.queue_redraw()

func sync(b, tool: String, style: String, light: int, plan: bool, frozen: bool, confirming: bool) -> void:
	board = b
	if active != tool and not active.is_empty(): rise = 0.0
	active = tool
	roof = "Clay" if style == "algarve" else "Slate"
	time = ["DAYLIGHT","DUSK","NIGHT"][light]
	night = light == 2
	ink = LIGHT if night else DARK
	accent = GOLD if night else TERRA
	grid = plan
	paused = frozen
	confirm = confirming
	controls.undo.disabled = b.history.is_empty()
	paper.queue_redraw()

func _surface(rect: Rect2) -> void:
	Paper.draw_vellum_plate(paper,plate,rect,night,0.96 if night else 0.94,0.97)

func _center(rect: Rect2, label: String, tint: Color, bold := false) -> void:
	var face: Type = strong if bold else type
	var origin := rect.get_center() + Vector2(-face.width(label)*0.5,6)
	face.paint(paper,origin,label,tint)

func _stamp(slot: int, at: Vector2, scale: int) -> void:
	paper.draw_texture_rect_region(stamps,Rect2(at,Vector2.ONE*32*scale),Rect2(slot*32,0,32,32))

func _line(x: int, y: int, length: int, vertical := true) -> void:
	var size := Vector2(1,length) if vertical else Vector2(length,1)
	paper.draw_rect(Rect2(Vector2(x,y),size),Color(ink,0.30))

func _highlight(id: String, selected: bool) -> Color:
	var r: Rect2 = controls[id].get_rect()
	if controls[id].disabled: return Color(ink,0.50)
	if hovered == id and not selected:
		paper.draw_rect(r.grow(-2),Color(accent,0.095))
		paper.draw_rect(Rect2(r.position.x+10,r.end.y-2,r.size.x-20,1),Color(accent,0.70))
	if selected:
		# Keep the stamp on clean paper. A colored rule and marker carry selection.
		var left := int(r.position.x)+8
		var width := int(r.size.x)-16
		if id in board.TOOLS:
			var inset := roundi(width*0.45*pow(1.0-rise,2))
			left += inset
			width -= 2*inset
		paper.draw_rect(Rect2(left,r.end.y-1,width,2),accent)
		paper.draw_rect(Rect2(left,r.end.y-3,2,2),accent)
		paper.draw_rect(Rect2(left+width-2,r.end.y-3,2,2),accent)
		return accent
	return ink

func _utility(id: String, title: String, key: String, selected := false) -> void:
	var rect: Rect2 = controls[id].get_rect()
	var tint := _highlight(id,selected)
	var origin := rect.position + Vector2(7,20)
	type.paint(paper,origin,title,tint)
	var mark := Rect2(rect.end.x-27,rect.position.y+6,18,18)
	var quiet := Color(tint,tint.a*0.78)
	paper.draw_rect(Rect2(mark.position.x+4,mark.end.y,10,1),Color(quiet,quiet.a*0.54))
	_center(mark,key,quiet)

func _small(id: String, text: String, selected := false) -> void:
	_center(controls[id].get_rect(),text,_highlight(id,selected))

func _paint() -> void:
	if not board: return
	# The counters and clock sit directly on the paper, marked only at the edges.
	for x in [14,1265]:
		var step := 1 if x==14 else -1
		paper.draw_rect(Rect2(x,15,step*23,1).abs(),ink)
		paper.draw_rect(Rect2(x,15,1,18),ink)
		paper.draw_rect(Rect2(x+step*4,19,2,2),accent)
	_stamp(1,Vector2(26,21),1)
	strong.paint(paper,Vector2(66,44),"%d/5"%board.houses.size(),ink)
	type.paint(paper,Vector2(112,41),"homes",ink)
	_line(162,29,16)
	strong.paint(paper,Vector2(176,44),"%d/5"%board.linked.size(),GOLD if night else MOSS)
	type.paint(paper,Vector2(222,41),"linked",ink)
	_line(279,29,16)
	_stamp(0,Vector2(290,21),1)
	strong.paint(paper,Vector2(326 if board.left()>9 else 338,44),str(board.left()),ink)
	type.paint(paper,Vector2(361,41),"roads" if board.left()!=1 else "road",ink)
	Paper.draw_clock_icon(paper,plate,Rect2(1118,28,16,16))
	_center(Rect2(1144,14,112,44),time,accent if hovered=="clock" else ink,true)
	Paper.draw_chevron(paper,plate,Rect2(1102,28,8,16),state.clock_expanded)
	paper.draw_rect(Rect2(1106,54,146,1),Color(accent,0.40))
	if motion.amount > 0.01:
		var span := roundf(46+176*motion.amount)
		_surface(Rect2(1084-span,16,span,42))
		if controls.light.visible:
			_small("light","Light  L")
			_small("pause","Resume" if paused else "Freeze",paused)

	_surface(TRAY)
	var message: String = help.text if hovered.is_empty() or confirm else TIPS[hovered]
	if hovered == "undo" and controls.undo.disabled: message = "Nothing left to undo."
	_center(Rect2(390,606,500,19),message,accent if confirm or (board.won() and not grid) else ink)
	_line(398,627,484,false)
	for i in 3:
		var id: String = board.TOOLS[i]
		var r: Rect2 = controls[id].get_rect()
		var tint := _highlight(id,active == id)
		var lift := roundf(2.0*sin(rise*PI)) if active == id else 0.0
		_stamp(i,r.get_center()-Vector2(32,41+lift),2)
		var header := Rect2(r.position+Vector2(0,54),Vector2(r.size.x,18))
		_center(header,LABELS[i],tint)
		if active == id:
			_center(Rect2(header.position+Vector2.RIGHT,header.size),LABELS[i],tint)
	_line(673,638,59)
	_utility("roof",roof,"V")
	_utility("grid","Grid","G",grid)
	_utility("undo","Undo","Z")
	_utility("reset","Confirm" if confirm else "Reset","R",confirm)
