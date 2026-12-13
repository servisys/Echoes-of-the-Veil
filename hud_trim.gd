extends Control

# Draw behind the existing labels so text and touch ownership stay unchanged.
var last_health := -1
var tint := Color("eabf77")
var peak := 0.0
var fraction := 1.0

func _init():
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func attach(parent,accent: Color):
	parent.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint = accent

func health(value: int):
	if value!=last_health:
		last_health = value
		queue_redraw()

func cooldown(left: float):
	peak = maxf(peak,left) if left>0 else 0.0
	var ratio := 1.0-left/peak if peak>0 else 1.0
	if not is_equal_approx(ratio,fraction):
		fraction = ratio
		queue_redraw()

func gem(center: Vector2,r: float):
	var a := Vector2.RIGHT*r
	var b := Vector2.DOWN*r
	draw_colored_polygon([center-a,center-b,center+a,center+b],Color("f6c575"))
	draw_colored_polygon([center-a*.69,center-b*.69,center+a*.69,center+b*.69],tint)
	draw_line(center-a*.44,center-b*.44,Color("ffffd6"),1.0)

func _draw():
	if last_health>=0:
		var mid := size.x*.5
		var span := minf(236,mid-10)
		var y := size.y+1
		var border := Color("ce9d54")
		var top := Color("0d1421eb")
		var fade := Color("10142200")
		draw_polygon([Vector2(0,-8),Vector2(size.x,-8),Vector2(size.x,y+37),Vector2(0,y+37)],[top,top,fade,fade])
		draw_rect(Rect2(mid-span,y-3,span*2,7),Color("0a1221"))
		draw_rect(Rect2(mid-span,y-2,span*2*clampf(last_health*.01,0,1),4),Color("cd373c" if last_health<=30 else "40c994"))
		draw_rect(Rect2(mid-span,y-3,span*2,7),border,false,1)
		for side in [-1,1]:
			gem(Vector2(mid+side*span,y),6)
		return
	var mid := size.x*.5
	var y := size.y-7.
	draw_line(Vector2(12,6),Vector2(size.x-12,6),Color("98734e"),1)
	gem(Vector2(mid,6),4)
	draw_line(Vector2(12,y),Vector2(size.x-12,y),Color("553f34"),3)
	draw_line(Vector2(12,y),Vector2(12+(size.x-24)*fraction,y),tint,2)
