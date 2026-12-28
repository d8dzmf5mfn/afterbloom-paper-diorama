extends RefCounted
## Tidepost timetable. One 16-second return trip. A step is interpolated in
## map space and snapped only when committed to the three drawing passes.
const PERIOD := 16.0
const WALK := [Vector2(45,-10),Vector2(23,1),Vector2(93,36)]
const FERRY := Vector2(40,43)
const PIN := Vector2(8,22)
var parts := []

static func walk(delta: Vector2, t: float, moving: bool) -> Rect2:
	var heading := (0 if delta.x >= 0 else 1) + (0 if delta.y >= 0 else 2)
	var column := int(t*5.6)%4 if moving else 0
	return Rect2(column*16,heading*24,16,24)

static func sample_route(t: float) -> Dictionary:
	var cycle := fposmod(t, PERIOD)
	var forward := cycle < 8.0
	var leg := cycle if forward else cycle-8.0
	var boat_elapsed := minf(leg,6.0)
	var d := (1.0 - cos(PI*boat_elapsed/6.0))*.5
	var boat_x := lerpf(-68,61,d if forward else 1.0-d)
	var spin := posmod(floori((boat_x+68.0)*.48),8)
	var packet := Vector2(boat_x,54)
	var k := clampf((leg-(1.0 if forward else 0.0))/5.0,0.0,1.0)
	var metres := (k if forward else 1.0-k)*92
	var near_door := metres < 22.0
	var feet: Vector2 = WALK[0].lerp(WALK[1],metres/22.0) if near_door else WALK[1].lerp(WALK[2],(metres-22)/70.0)
	var going := k>0 and k<1
	var delta := (Vector2(-2,1) if near_door else Vector2(2,1)) * (1 if forward else -1)
	if not going: delta = Vector2(-2,1)
	return {"packet":packet,"wheel":spin,"feet":feet,"npc":walk(delta,k*5,going)}

func mount(bank) -> void:
	for i in 2:
		var key := "harbor/packet" if i == 0 else "sprites/iso_villager_a"
		var mat: ShaderMaterial = bank._grade(key if i==0 else "", "architectural", i==0)
		if i==1: mat.set_shader_parameter("architectural_finish", false)
		var nodes := []
		for parent in [bank.world,bank.shadow,bank.mirror]:
			var sprite: Sprite2D = bank._sheet(parent,key,Vector2.ZERO,0,null if parent==bank.shadow else mat)
			sprite.offset = -FERRY if i==0 else -PIN
			sprite.region_enabled = true
			nodes.append(sprite)
		parts.append(nodes)

func _show(i: int, foot: Vector2, z: int, rect: Rect2, light: int) -> void:
	var sprites: Array = parts[i]
	for item in sprites:
		item.region_rect = rect
		item.z_index = z
	sprites[0].position = foot.round()
	var axis: Vector2 = [Vector2(-0.76,-0.36),Vector2(-1.06,-0.42),Vector2(.28,-.16)][light]
	sprites[1].transform = Transform2D(Vector2.RIGHT,axis,foot.round())
	var base := foot.round()+Vector2(0,7 if i==0 else 10)
	sprites[2].transform = Transform2D(Vector2.RIGHT,Vector2(0,-0.82),base)

func sample(bank, time: float) -> void:
	var state := sample_route(time)
	_show(0,state.packet,360,Rect2(state.wheel*80,0,80,56),bank.light)
	_show(1,state.feet,312,state.npc,bank.light)
	bank.refresh()
