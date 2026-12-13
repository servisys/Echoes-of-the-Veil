extends Control

const RADIUS := 77.0
const DEAD_ZONE := 0.13
var axis := Vector2.ZERO
var held := false

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2.ONE*RADIUS*2

func engage(at: Vector2):
	held = true
	position = at-size/2
	show()
	move(at)

func move(at: Vector2):
	var offset := ((at-position-size/2)/RADIUS).limit_length()
	axis = offset.normalized()*maxf(0,(offset.length()-DEAD_ZONE)/(1-DEAD_ZONE))
	queue_redraw()

func release():
	held = false
	axis = Vector2.ZERO
	position = Vector2(49,get_viewport_rect().size.y-209)
	visible = DisplayServer.is_touchscreen_available()
	queue_redraw()

func _draw():
	var center := size/2
	var gold := Color("fbdba7")
	gold.a = 0.9 if held else 0.58
	draw_circle(center,RADIUS,Color("10172476"),true,-1,true)
	draw_arc(center,RADIUS,0,TAU,64,gold,2,true)
	for i in 4:
		var dir := Vector2.UP.rotated(i*PI/2)
		var side := dir.orthogonal()*7
		var point := center+dir*(RADIUS-10)
		draw_polyline(PackedVector2Array([point-dir*7-side,point,point-dir*7+side]),gold,3,true)
	draw_circle(center+axis*RADIUS*0.68,27,Color("492d38de"),true,-1,true)
	draw_arc(center+axis*RADIUS*0.68,27,0,TAU,36,gold,3,true)
