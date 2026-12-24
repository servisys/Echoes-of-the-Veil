extends "res://plate.gd"

# The fixed drawings of the field interface, on one sheet: map, thumb stick,
# markers and arrows.
const GOLD := Color("f5cd79")
const LAMP := Color("ffda78")
const INK := Color("241429")
const DIAL := Rect2(0,0,140,140)
const GROUND := Rect2(140,0,140,140)
const TICKS := Rect2(280,0,140,140)
const BASE := Rect2(0,140,180,180)
const PUSHED := Rect2(180,140,180,180)
const KNOB := Rect2(360,140,64,64)
const ARROW := Rect2(424,140,20,20)
const AIM := Rect2(424,164,20,20)
const NORTH := Rect2(426,186,22,20)
const BIG := Rect2(420,0,28,28)
const SMALL := Rect2(420,30,12,12)
const MARK := Rect2(360,206,48,56)
const LEAD := Rect2(410,206,50,50)
const TRAIL := Rect2(410,256,50,50)
const FLEE := Rect2(360,262,48,58)

func lay(host: Node):
	name = "Ornaments"
	setup(host,Vector2(460,320))
	brush(paint)

func ring(c: CanvasItem,at: Vector2,r: float,tint: Color,wide: float):
	c.draw_arc(at,r,0,TAU,80,tint,wide,true)

func paint(c: CanvasItem):
	var mid := DIAL.get_center()
	c.draw_circle(mid,65,Color("11151de8"),true,-1,true)
	mid = GROUND.get_center()
	c.draw_circle(mid,58,Color.WHITE,true,-1,true)
	mid = TICKS.get_center()
	ring(c,mid,64,GOLD,1.3)
	ring(c,mid,59,Color("997248"),2)
	for i in 16:
		var dir := Vector2.UP.rotated(i*TAU/16)
		c.draw_line(mid+dir*56,mid+dir*62,GOLD,2 if i%4==0 else 1,true)
	for pushed in [false,true]:
		mid = (PUSHED if pushed else BASE).get_center()
		c.draw_circle(mid,84,Color("10172476"),true,-1,true)
		ring(c,mid,84,Color("ff9a4c") if pushed else Color("fbdba7"),4. if pushed else 2.)
		for i in 4:
			var dir := Vector2.UP.rotated(i*PI/2)
			var side := dir.orthogonal()*7
			var point := mid+dir*74.
			c.draw_polyline(PackedVector2Array([point-dir*7-side,point,point-dir*7+side]),Color("fbdba7"),3,true)
	mid = KNOB.get_center()
	c.draw_circle(mid,27,Color("492d38de"),true,-1,true)
	ring(c,mid,27,Color("fbdba7"),3)
	mid = ARROW.get_center()
	c.draw_colored_polygon(PackedVector2Array([mid+Vector2(0,-7),mid+Vector2(5,6),mid+Vector2(0,1),mid+Vector2(-5,6)]),Color.WHITE)
	mid = AIM.get_center()
	for r in [7,5]:
		c.draw_colored_polygon(PackedVector2Array([mid+Vector2.UP*r,mid+Vector2.RIGHT*r,mid+Vector2.DOWN*r,mid+Vector2.LEFT*r]),GOLD if r==5 else Color("503112"))
	c.draw_string(ThemeDB.fallback_font,NORTH.get_center()+Vector2(-6,6),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
	c.draw_circle(BIG.get_center(),12,Color.WHITE,true,-1,true)
	c.draw_circle(SMALL.get_center(),4,Color.WHITE,true,-1,true)
	mid = MARK.get_center()
	var points := PackedVector2Array([mid+Vector2.UP*17,mid+Vector2.RIGHT*13,mid+Vector2.DOWN*17,mid+Vector2.LEFT*13,mid+Vector2.UP*17])
	c.draw_colored_polygon(points.slice(0,4),INK)
	c.draw_polyline(points,INK,8,true)
	c.draw_polyline(points,LAMP,4,true)
	c.draw_circle(mid,4,LAMP)
	# Arrows point right and are turned where they are shown.
	for piece in [LEAD,TRAIL]:
		mid = piece.get_center()
		var arrow := PackedVector2Array([mid+Vector2(-11,13),mid,mid+Vector2(-11,-13)])
		c.draw_polyline(arrow,INK,10,true)
		c.draw_polyline(arrow,LAMP if piece==LEAD else Color("da9846"),5,true)
	mid = FLEE.get_center()
	var out := PackedVector2Array([mid+Vector2(-18,-19),mid,mid+Vector2(-18,19)])
	c.draw_polyline(out,INK,14,true)
	c.draw_polyline(out,Color("79ffdb"),8,true)

func dot(on: CanvasItem,at: Vector2,r: float,tint: Color):
	var piece := BIG if r>5. else SMALL
	var half := Vector2.ONE*(piece.size.x*.5*r/(12. if r>5. else 4.))
	show(on,piece,Rect2(at-half,half*2.),tint)

func put(on: CanvasItem,piece: Rect2,at: Vector2,turn := 0.,tint := Color.WHITE):
	if turn!=0.:
		on.draw_set_transform(at,turn)
		show(on,piece,Rect2(-piece.size*.5,piece.size),tint)
		on.draw_set_transform(Vector2.ZERO)
	else:
		show(on,piece,Rect2(at-piece.size*.5,piece.size),tint)
