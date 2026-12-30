extends RefCounted
## Draw the bundled printable ASCII alphabet at integral sizes using its own bearings.
const PREFIX := "res://assets/iso/ui/ui_pixel_font_"
var glyphs: Dictionary
var atlas: Texture2D
var native_scale := 1

static func sheet(path: String) -> Texture2D:
	var image := Image.new()
	var result := image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	assert(result == OK, path)
	return ImageTexture.create_from_image(image)

func _init(style: String) -> void:
	native_scale = 2 if style == "bold" else 1
	var file := PREFIX + style
	atlas = sheet(file + ".png")
	glyphs = JSON.parse_string(FileAccess.get_file_as_string(file + ".json")).glyphs

func width(message: String, scale := 0) -> int:
	if scale <= 0: scale = native_scale
	var advance := 0
	for i in message.length():
		var g: Dictionary = glyphs.get(str(message.unicode_at(i)), glyphs["63"])
		advance += int(g.advance)
	return advance * scale

func paint(c: CanvasItem, at: Vector2, message: String, ink: Color, scale := 0) -> void:
	if scale <= 0: scale = native_scale
	var pen := at.round()
	for i in message.length():
		var g: Dictionary = glyphs.get(str(message.unicode_at(i)), glyphs["63"])
		if g.w > 0:
			var dest := Rect2(pen + Vector2(g.ox, g.oy) * scale, Vector2(g.w, g.h) * scale)
			c.draw_texture_rect_region(atlas, dest, Rect2(g.x, g.y, g.w, g.h), ink)
		pen.x += int(g.advance) * scale
