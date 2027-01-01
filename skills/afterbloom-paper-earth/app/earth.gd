extends Node
## Offline hemisphere. The large live Atlas uses the same Pose and shader.
const Pose = preload("res://pose.gd")
const Globe = preload("res://globe.gdshader")
const HELP := {
	"en":"Paper Earth   Click land   Drag to tilt   Z / Esc return   Space pause",
	"ja":"地球    陸地をクリック    ドラッグで傾ける    Z / Esc 戻る    スペース 停止",
	"ko":"지구    육지 클릭    드래그 기울이기    Z / Esc 복귀    스페이스 정지",
	"zh-CN":"地球    单击陆地    拖动倾斜    Z / Esc 返回    空格暂停"
}
var pose := Pose.new()
var globe := ShaderMaterial.new()
var sky := TextureRect.new()
var land := FileAccess.get_file_as_bytes("res://land.bin")
var focus := Vector2.ZERO
var tilt := Vector2.ZERO
var start := Vector2.INF
var dragged := false
var elapsed := 0.0
var zooming_out := true
var paused := false
var water_motion := true
var marker: Polygon2D
var destination := Vector2i(-1,-1)
var progress := 1.0
var locale := "en"
var selected := Vector2i(-1,-1)

static func texture(path: String) -> ImageTexture:
	var image := Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes("res://"+path))!=OK:
		push_error("Cannot decode "+path)
	return ImageTexture.create_from_image(image)

static func world(cell: Vector2) -> Vector2:
	return Vector2(16*(cell.x-cell.y),8*(cell.x+cell.y-383))

static func tile(point: Vector2) -> Vector2i:
	return Vector2i(Vector2(point.y/16.0+point.x/32.0+191.5,point.y/16.0-point.x/32.0+191.5).round())

func pick(at: Vector2) -> Vector2i:
	var p := pose.unproject(at)
	if not p.is_finite(): return Vector2i(-1,-1)
	var cell := tile(p)
	if not Rect2i(0,0,384,384).has_point(cell) or land[cell.y*384+cell.x]==0:
		return Vector2i(-1,-1)
	return cell

func _ready() -> void:
	if land.size()!=384*384:
		push_error("Land mask must have one byte per logical cell")
		get_tree().quit(1)
		return
	locale = OS.get_locale_language()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--lang="): locale=arg.get_slice("=",1)
		if arg.begins_with("--pin="):
			var parts:=arg.get_slice("=",1).split(",")
			if parts.size()!=2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
				push_error("Expected --pin=x,y");get_tree().quit(1);return
			destination=Vector2i(int(parts[0]),int(parts[1]))
			if not Rect2i(0,0,384,384).has_point(destination) or not land[destination.y*384+destination.x]:
				push_error("Pin must be on surveyed land");get_tree().quit(1);return
	if locale=="zh": locale="zh-CN"
	if not HELP.has(locale): locale="en"
	get_window().title=HELP[locale]
	sky.texture=texture("plate.png")
	sky.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	sky.mouse_filter=Control.MOUSE_FILTER_IGNORE
	globe.shader=Globe
	globe.set_shader_parameter("ground_map",sky.texture)
	globe.set_shader_parameter("coast",texture("coast.png"))
	globe.set_shader_parameter("water_mask",texture("water.png"))
	globe.set_shader_parameter("skyline",ImageTexture.create_from_image(Image.create_empty(2,2,false,Image.FORMAT_RGBA8)))
	globe.set_shader_parameter("source_offset",Vector2(1600,864))
	globe.set_shader_parameter("ground_density",0.25)
	sky.material=globe
	add_child(sky)
	if destination.x>=0:
		marker=Polygon2D.new()
		marker.color=Color("2c1d17")
		marker.polygon=PackedVector2Array([Vector2(0,0),Vector2(-8,-12),Vector2(-8,-20),Vector2(-4,-24),Vector2(4,-24),Vector2(8,-20),Vector2(8,-12)])
		var centre:=Polygon2D.new()
		centre.color=Color("ffd066")
		centre.polygon=PackedVector2Array([Vector2(0,-5),Vector2(-6,-13),Vector2(-6,-19),Vector2(-3,-22),Vector2(3,-22),Vector2(6,-19),Vector2(6,-13)])
		marker.add_child(centre)
		add_child(marker)
	redraw()

func redraw() -> void:
	sky.size=get_viewport().get_visible_rect().size
	var travel:=pose.pose(focus,0.58,progress,sky.size,0)
	pose.angle=Basis(Vector3.UP,tilt.x*travel)*Basis(Vector3.RIGHT,tilt.y*travel)*pose.angle
	if marker:
		var point:=world(destination)
		marker.position=pose.project(point).round()
		marker.visible=progress>=.96 and pose.point(point).z>0
	pose.bind(globe)
	globe.set_shader_parameter("travel",travel)
	globe.set_shader_parameter("elapsed",elapsed)
	globe.set_shader_parameter("view_size",sky.size)

func _process(delta: float) -> void:
	if not paused: elapsed+=delta
	progress=clampf(progress+delta*(1.0/2.6 if zooming_out else -1.0/1.7),0,1)
	redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and not event.is_command_or_control_pressed():
		match event.keycode:
			KEY_ESCAPE: zooming_out=true
			KEY_Z: zooming_out=not zooming_out
			KEY_SPACE: paused=not paused
			KEY_W:
				water_motion=not water_motion
				globe.set_shader_parameter("water_motion",water_motion)
			KEY_HOME:
				tilt=Vector2.ZERO
				zooming_out=true
	elif event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed:
				start=event.position
				dragged=false
			elif start.is_finite():
				start=Vector2.INF
				if not dragged and progress>=1:
					var cell:=pick(event.position)
					if marker and marker.visible and Geometry2D.is_point_in_polygon(event.position-marker.position,marker.polygon):
						cell=destination
					if cell.x>=0:
						selected=cell
						focus=world(cell)
						zooming_out=false
						get_window().title=HELP[locale]+"   (%d,%d)" % [cell.x,cell.y]
		elif event.pressed and event.button_index==MOUSE_BUTTON_WHEEL_DOWN: zooming_out=true
	elif event is InputEventMouseMotion and start.is_finite() and progress>=1:
		if start.distance_squared_to(event.position)>9: dragged=true
		if dragged:
			tilt=(tilt+Vector2(event.relative.x,-event.relative.y)*0.003).clamp(Vector2(-0.24,-0.18),Vector2(.24,.18))
