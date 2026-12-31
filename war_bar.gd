extends Control

# The second row of the action bar on the computer: the six abilities of the
# class in the tactical combat, Maiusc+1 to Maiusc+6. Click, touch, tooltip.
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const Emblem = preload("res://emblem.gd")
const WIDTH := 48.
const BOX := Vector2(44,46)
var g
var hovered := -1
var drawn := []

func setup(game):
	g = game
	name = "WarBar"
	mouse_filter = Control.MOUSE_FILTER_STOP
	g.place(self,-WIDTH*3.,-g.battle_bar.TALL-54.,WIDTH*6.,BOX.y,.5,1.)
	mouse_exited.connect(func(): hovered = -1)

func _process(_dt):
	visible = g.duel.on and g.battle_bar.visible and g.craft.active and not g.forms.beast()
	if not visible:
		return
	var d = g.duel
	var now := [hovered,g.path.vocation,g.path.level(),d.advised,snappedf(d.gcd,.05)]
	for key in d.BAR:
		now.append([d.known(g,key),snappedf(d.waits(g,key),.1),d.free_(g,key),d.check(g,key,true)==""])
	if now!=drawn:
		drawn = now
		queue_redraw()

func at(x: float) -> int:
	return clampi(int(x/WIDTH),0,5)

func _gui_input(event):
	if event is InputEventMouseMotion:
		hovered = at(event.position.x)
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and event.device!=InputEvent.DEVICE_ID_EMULATION:
		g.action(g.duel.BAR[at(event.position.x)])
		accept_event()

func _get_tooltip(where: Vector2) -> String:
	var d = g.duel
	var key: int = d.BAR[at(where.x)]
	var r: Array = d.row(g,key)
	if not d.known(g,key):
		return "%s • La impari al livello %d"%[r[d.Kits.NAME],r[d.Kits.LV]]
	return "Maiusc+%d • %s%s\n%s\n%s"%[at(where.x)+1,r[d.Kits.NAME],d.hud.price_words(key),r[d.Kits.WHAT],d.words(g,key)[1]]

func _draw():
	if not g.craft.active:
		return
	var d = g.duel
	for i in 6:
		paint(self,d.BAR[i],Rect2(Vector2(i*WIDTH+2.,0),BOX),str(i+1),hovered==i)

func paint(on: CanvasItem,key: int,box: Rect2,letter: String,over: bool):
	var d = g.duel
	var r: Array = d.row(g,key)
	var shut: bool = not d.known(g,key)
	var good: bool = d.check(g,key,true)==""
	var lit: bool = d.free_(g,key) and not shut
	var c := Color(r[d.Kits.TINT]) if not shut else Color("5d5650")
	var ink := c if good or shut else c.lerp(Color("6d655c"),.7)
	var glow: bool = lit or d.advised==key
	var top := Color("17141a").lerp(c,.5 if glow else (.34 if over else .2))
	var low := Color("070608").lerp(c,.14 if glow else .04)
	on.draw_polygon([box.position,box.position+Vector2(box.size.x,0),box.end,box.position+Vector2(0,box.size.y)],[top,top,low,low])
	var middle := box.position+Vector2(box.size.x*.5,20)
	var side := 30.
	on.draw_texture_rect_region(Emblem.SHEET,Rect2(middle-Vector2.ONE*side*.5,Vector2.ONE*side),Emblem.piece("lock" if shut else r[d.Kits.ICON]),ink)
	var left: float = d.waits(g,key)
	if not shut and left<=0. and d.gcd>.05 and d.pause_of(g,key)>0.:
		# The shared pause, going down.
		var part: float = clampf(d.gcd/d.PAUSE,0.,1.)
		on.draw_rect(Rect2(box.position,Vector2(box.size.x,box.size.y*part)),Color("06050890"))
	if not shut and left>.05:
		on.draw_rect(box.grow(-1.),Color("060508c4"))
		on.draw_string(BOLD,box.position+Vector2(0,28),"%d"%ceili(left) if left>=3. else "%.1f"%left,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,18)
	on.draw_rect(box,Color("ffe39a") if glow else (Color("e0b977") if over else Color("5a4730")),false,3. if lit else (2. if glow else 1.))
	var word: String = r[d.Kits.NAME]
	var pixels := 11
	while pixels>7 and BOLD.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>box.size.x+2.:
		pixels -= 1
	if BOLD.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>box.size.x+4.:
		word = word.get_slice(" ",0)
	on.draw_string_outline(BOLD,box.position+Vector2(3,11),"M"+letter,HORIZONTAL_ALIGNMENT_LEFT,28,11,4,Color(0,0,0,.8))
	on.draw_string(BOLD,box.position+Vector2(3,11),"M"+letter,HORIZONTAL_ALIGNMENT_LEFT,28,11,Color("fff1cb") if not shut else Color("6f675e"))
	on.draw_string_outline(BOLD,box.position+Vector2(-2,box.size.y-4),word,HORIZONTAL_ALIGNMENT_CENTER,box.size.x+4,pixels,4,Color(0,0,0,.8))
	on.draw_string(BOLD,box.position+Vector2(-2,box.size.y-4),word,HORIZONTAL_ALIGNMENT_CENTER,box.size.x+4,pixels,Color("e8dcc4") if not shut else Color("7a7168"))
