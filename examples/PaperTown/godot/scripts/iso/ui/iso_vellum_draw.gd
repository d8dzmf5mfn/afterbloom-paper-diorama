extends RefCounted

## Shared native Aseprite 2-pass Translucent Vellum 9-Slice & Pictogram helper.
## Draws godot/assets/iso/ui/ui_vellum_plate.png (96 x 48) at exact 2x integer pixel scale:
##   - Row 0 (y=0..23):
##       (0,0)  24x24 Day Fill   | (24,0) 24x24 Day Frame
##       (48,0) 24x24 Night Fill | (72,0) 24x24 Night Frame
##   - Row 1 (y=24..39): 6 x 16x16 UI & Tutorial Pictograms:
##       0: Brass Pocket Clock   | 1: Fold Chevrons (L=16..23, R=24..31)
##       2: Mouse LMB Click Cue  | 3: Cobblestone Road Drag Cue
##       4: Compass Rotate Cue   | 5: Bouncing World Target Pointer Arrow
## Strictly ZERO StyleBoxFlat, ZERO PanelContainer, ZERO partial-alpha PNGs.

const TEX_UI_VELLUM_PLATE: String = "res://assets/iso/ui/ui_vellum_plate.png"

const CORNER_ART_PX: float = 8.0
const PLATE_SCALE: float = 2.0
const CORNER_SCREEN_PX: float = 16.0

const CUE_MOUSE: int = 2
const CUE_ROAD: int = 3
const CUE_ROTATE: int = 4
const CUE_POINTER: int = 5


static func draw_vellum_plate(
	c: CanvasItem,
	tex: Texture2D,
	rect: Rect2,
	is_night: bool,
	fill_alpha: float = -1.0,
	frame_alpha: float = 0.96
) -> void:
	if c == null or tex == null or rect.size.x <= 1.0 or rect.size.y <= 1.0:
		return
	var fa: float = fill_alpha if fill_alpha >= 0.0 else (0.84 if is_night else 0.80)
	var sx: float = 48.0 if is_night else 0.0
	var fx: float = 72.0 if is_night else 24.0
	var cw: float = CORNER_SCREEN_PX
	var ch: float = CORNER_SCREEN_PX
	var x0: float = floorf(rect.position.x)
	var y0: float = floorf(rect.position.y)
	var w: float = maxf(cw * 2.0, floorf(rect.size.x))
	var h: float = maxf(ch * 2.0, floorf(rect.size.y))
	var mw: float = maxf(0.0, w - cw * 2.0)
	var mh: float = maxf(0.0, h - ch * 2.0)

	for pass_i in range(2):
		var ox: float = sx if pass_i == 0 else fx
		var mod := Color(1.0, 1.0, 1.0, fa if pass_i == 0 else frame_alpha)
		# Corners (8x8 -> 16x16 crisp integer nearest)
		c.draw_texture_rect_region(tex, Rect2(x0, y0, cw, ch), Rect2(ox, 0.0, 8.0, 8.0), mod)
		c.draw_texture_rect_region(tex, Rect2(x0 + cw + mw, y0, cw, ch), Rect2(ox + 16.0, 0.0, 8.0, 8.0), mod)
		c.draw_texture_rect_region(tex, Rect2(x0, y0 + ch + mh, cw, ch), Rect2(ox, 16.0, 8.0, 8.0), mod)
		c.draw_texture_rect_region(tex, Rect2(x0 + cw + mw, y0 + ch + mh, cw, ch), Rect2(ox + 16.0, 16.0, 8.0, 8.0), mod)
		# Edges
		if mw > 0.0:
			c.draw_texture_rect_region(tex, Rect2(x0 + cw, y0, mw, ch), Rect2(ox + 8.0, 0.0, 8.0, 8.0), mod)
			c.draw_texture_rect_region(tex, Rect2(x0 + cw, y0 + ch + mh, mw, ch), Rect2(ox + 8.0, 16.0, 8.0, 8.0), mod)
		if mh > 0.0:
			c.draw_texture_rect_region(tex, Rect2(x0, y0 + ch, cw, mh), Rect2(ox, 8.0, 8.0, 8.0), mod)
			c.draw_texture_rect_region(tex, Rect2(x0 + cw + mw, y0 + ch, cw, mh), Rect2(ox + 16.0, 8.0, 8.0, 8.0), mod)
		# Uniform center fill (pass 0 only)
		if pass_i == 0 and mw > 0.0 and mh > 0.0:
			c.draw_texture_rect_region(tex, Rect2(x0 + cw, y0 + ch, mw, mh), Rect2(ox + 8.0, 8.0, 8.0, 8.0), mod)


static func draw_clock_icon(c: CanvasItem, tex: Texture2D, rect: Rect2, mod: Color = Color.WHITE) -> void:
	if c == null or tex == null:
		return
	c.draw_texture_rect_region(tex, rect, Rect2(0.0, 24.0, 16.0, 16.0), mod)


static func draw_chevron(c: CanvasItem, tex: Texture2D, rect: Rect2, point_right: bool, mod: Color = Color.WHITE) -> void:
	if c == null or tex == null:
		return
	var sx: float = 24.0 if point_right else 16.0
	c.draw_texture_rect_region(tex, rect, Rect2(sx, 24.0, 8.0, 16.0), mod)


static func draw_tutorial_cue(c: CanvasItem, tex: Texture2D, cue_slot: int, rect: Rect2, mod: Color = Color.WHITE) -> void:
	if c == null or tex == null:
		return
	var clamped: int = clampi(cue_slot, 0, 5)
	c.draw_texture_rect_region(tex, rect, Rect2(float(clamped) * 16.0, 24.0, 16.0, 16.0), mod)
