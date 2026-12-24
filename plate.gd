extends SubViewport

# Curved strokes are costly to redraw on a phone: each one is a separate order
# to the graphics chip, with buffers of its own. A plate paints them once into
# a picture; the interface then shows pieces of that picture, many at a time.
class Brush extends Control:
	var paint: Callable
	func _draw():
		paint.call(self)

var units := Vector2.ONE

func setup(host: Node,extent: Vector2):
	units = extent
	transparent_bg = true
	disable_3d = true
	gui_disable_input = true
	size_2d_override_stretch = true
	render_target_update_mode = SubViewport.UPDATE_ONCE
	host.add_child(self)
	fit()
	get_tree().root.size_changed.connect(fit)

func brush(paint: Callable) -> Brush:
	var b := Brush.new()
	b.paint = paint
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.size = units
	add_child(b)
	return b

func fit():
	var root := get_tree().root
	var grain := clampf(root.size.y/maxf(1.,root.get_visible_rect().size.y),1.,2.2)
	size = Vector2i((units*grain).ceil())
	size_2d_override = Vector2i(units)
	refresh()

func refresh():
	for b in get_children():
		b.queue_redraw()
	render_target_update_mode = SubViewport.UPDATE_ONCE

# The picture already carries its transparency in the colours.
static func veneer() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	return m

func show(on: CanvasItem,piece: Rect2,at: Rect2,tint := Color.WHITE):
	var grain := Vector2(size)/units
	on.draw_texture_rect_region(get_texture(),at,Rect2(piece.position*grain,piece.size*grain),Color(tint.r*tint.a,tint.g*tint.a,tint.b*tint.a,tint.a))
