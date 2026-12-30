extends RefCounted
## An invented connection puzzle. Coordinates are logical cells, independent of the view.
const SIDE := 14
const GOAL := 5
const BUDGET := 10
const CENTER := Vector2i(8,7)
const CARDINAL := [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
const HOME := Vector2i(2,2)
const TOOLS := ["road", "house", "erase"]
const TREES := {
	Vector2i(0,3): "spire",
	Vector2i(0,5): "oak",
	Vector2i(0,8): "willow",
	Vector2i(0,11): "blush",
	Vector2i(1,13): "slope",
	Vector2i(4,2): "oak",
	Vector2i(5,0): "spire",
	Vector2i(7,0): "blush",
	Vector2i(11,0): "oak",
	Vector2i(13,2): "spire",
	Vector2i(4,10): "willow",
	Vector2i(5,13): "spire",
	Vector2i(6,13): "slope",
	Vector2i(13,12): "oak",
	Vector2i(13,10): "blush",
}

const FIXED := {
	Vector2i(5,5): "new_england", Vector2i(10,2): "algarve", Vector2i(9,11): "new_england"
}
const SQUARE := [CENTER, Vector2i(8,6), Vector2i(8,8), Vector2i(7,7), Vector2i(9,7), Vector2i(7,6)]
var houses := FIXED.duplicate()
var roads := {}
var reached := {}
var linked := {}
var history: Array[Dictionary] = []
var edited := Rect2i()

func _init() -> void:
	for p in SQUARE:
		roads[p] = true
	_connect()

static func inside(p: Vector2i) -> bool:
	return Rect2i(0,0,SIDE,SIDE).has_point(p)

static func river(p: Vector2i) -> bool:
	return p.x in [2,3]

func left() -> int:
	return BUDGET - (roads.size() - SQUARE.size())

func won() -> bool:
	return linked.size() == GOAL

func house_at(p: Vector2i) -> Vector2i:
	for corner in houses:
		if Rect2i(corner, HOME).has_point(p):
			return corner
	return Vector2i(-1,-1)

func _connect() -> void:
	# Only side-sharing roads lead back to the starter plaza.
	var queue: Array[Vector2i] = [CENTER]
	reached = {CENTER: true}
	linked.clear()
	var i := 0
	while i < queue.size():
		var p := queue[i]
		i += 1
		for step in CARDINAL:
			var q: Vector2i = p + step
			if roads.has(q) and not reached.has(q):
				reached[q] = true
				queue.append(q)
			var corner := house_at(q)
			if corner.x >= 0:
				linked[corner] = true

func check(tool: String, at: Vector2i) -> String:
	if tool not in TOOLS: return "Choose a tool"
	if not inside(at): return "Stay on the board"
	if tool == "erase":
		var origin := house_at(at)
		if at in SQUARE or FIXED.has(origin): return "Starter pieces stay in place"
		if origin.x >= 0 or roads.has(at): return ""
		return "Pick one of your pieces"
	if tool == "road" and left() == 0: return "Out of roads. Erase a tile to reuse it"
	if tool == "house" and houses.size() >= GOAL: return "All cottages placed. Connect them with roads"
	var size := HOME if tool == "house" else Vector2i.ONE
	for x in size.x:
		for y in size.y:
			var p := at + Vector2i(x,y)
			if not inside(p): return "The whole site must fit"
			if river(p): return "Keep the water clear"
			if p.x < 4: return "Build on the plaza side of the stream"
			if TREES.has(p): return "A tree stands here"
			if roads.has(p): return "A road crosses this site"
			if house_at(p).x >= 0: return "Occupied by a cottage"
	return ""

func place(tool: String, at: Vector2i, style := "algarve") -> bool:
	if not check(tool,at).is_empty(): return false
	if tool == "house" and style not in ["algarve","new_england"]: return false
	var target := house_at(at)
	edited = Rect2i(at, HOME if tool == "house" else Vector2i.ONE)
	if tool == "erase" and target.x >= 0: edited = Rect2i(target, HOME)
	history.append({"houses": houses.duplicate(), "roads": roads.duplicate(), "edited": edited})
	if history.size() > 64: history.pop_front()
	match tool:
		"house": houses[at] = style
		"road": roads[at] = true
		"erase":
			if not roads.erase(at): houses.erase(house_at(at))
	_connect()
	return true

func undo() -> bool:
	if history.is_empty(): return false
	var before: Dictionary = history.pop_back()
	edited = before.edited
	houses = before.houses
	roads = before.roads
	_connect()
	return true

func road_tile(p: Vector2i) -> int:
	# Both straight runs have a dedicated stamp. Ends and joins use full paving.
	var mask := 0
	for i in CARDINAL.size():
		if roads.has(p + CARDINAL[i]): mask |= 1 << i
	if p == CENTER: return 7
	if mask == 5: return 5
	if mask == 10: return 4
	return 3
