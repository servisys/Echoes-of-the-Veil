extends Control

const RADIUS := 84.0
const DEAD_ZONE := 0.13
var axis := Vector2.ZERO
var held := false
# Pushed past the rim: run.
var pushed := false
var inset := 0.
var sheet: Node:
	set(value):
		sheet = value
		material = value.veneer()
		queue_redraw()

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2.ONE*RADIUS*2

func engage(at: Vector2):
	held = true
	position = at-size/2
	show()
	move(at)

func move(at: Vector2):
	pushed = at.distance_to(position+size/2)>RADIUS*1.08
	var offset := ((at-position-size/2)/RADIUS).limit_length()
	axis = offset.normalized()*maxf(0,(offset.length()-DEAD_ZONE)/(1-DEAD_ZONE))
	queue_redraw()

func release():
	held = false
	axis = Vector2.ZERO
	pushed = false
	position = Vector2(44+inset,get_viewport_rect().size.y-216)
	visible = DisplayServer.is_touchscreen_available()
	queue_redraw()

func _draw():
	if not sheet:
		return
	var tint := Color(1,1,1,1. if held else .72)
	sheet.put(self,sheet.PUSHED if pushed else sheet.BASE,size/2,0.,tint)
	sheet.put(self,sheet.KNOB,size/2+axis*RADIUS*.68,0.,tint)
