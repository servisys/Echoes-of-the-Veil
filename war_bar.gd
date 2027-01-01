extends Control

# The second row of the action bar on the computer: the six abilities of the
# class in the tactical combat, Maiusc+1 to Maiusc+6. Click, touch, tooltip.
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const Emblem = preload("res://emblem.gd")
const Rounds = preload("res://rounds.gd")
const WIDTH := 64.
const BOX := Vector2(61,48)
# On a phone they are six rounds above the others, under the same thumb.
const ROUND := 34.
const FIRST := Vector2(-52,-330)
const APART := 75.
var g
var hovered := -1
var drawn := []
var held := -1

func setup(game):
	g = game
	name = "WarBar"
	mouse_filter = Control.MOUSE_FILTER_STOP
	arrange()
	mouse_exited.connect(func(): hovered = -1)
	if phone():
		# Ready before the first fight, see disc().
		Rounds.ring_of(0.)
		for wide in [[ROUND,4.],[ROUND-1.,4.],[ROUND-1.,2.2]]:
			Rounds.ring_of(Rounds.hollow(wide[0],wide[1]))
		for hollow in [Rounds.hollow(g.deck.WIDE_,4.),Rounds.hollow(g.deck.WIDE_-1.,2.2),.89]:
			Rounds.ring_of(hollow)

func phone() -> bool:
	return g.skin.arranged==1

var placed := -1
func arrange():
	# Also before the screen is laid out, as in ?prova=tattica: outside the tree
	# nothing would ever call this again.
	if get_parent()==null:
		g.hud.add_child(self)
	if placed==g.skin.arranged:
		return
	placed = g.skin.arranged
	if phone():
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		mouse_filter = Control.MOUSE_FILTER_STOP
		set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		offset_left = -WIDTH*3.
		offset_right = WIDTH*3.
		offset_top = -g.battle_bar.TALL-56.
		offset_bottom = offset_top+BOX.y

func center(i: int) -> Vector2:
	return Vector2(size.x-g.deck.margin.y,size.y)+FIRST-Vector2(APART*i,0)

func close() -> bool:
	return phone() and g.deck.close()

func spot(i: int) -> Vector2:
	return Vector2(size.x-g.deck.margin.y,size.y)+(g.deck.THIRD if i==0 else g.deck.FOURTH)

# The ability under a finger, 0 for none.
func under(point: Vector2,finger:=false) -> int:
	if visible and close():
		for i in 2:
			if point.distance_to(spot(i))<g.deck.WIDE_+4.:
				return g.duel.few_key(g,i)
	elif visible and phone():
		for i in 6:
			if point.distance_to(center(i))<ROUND+4.:
				return g.duel.slot_key(g,i)
	elif visible and finger and get_global_rect().has_point(point):
		return g.duel.slot_key(g,at(point.x-global_position.x))
	return 0

func _process(_dt):
	arrange()
	visible = g.duel.on and not g.duel.neat(g) and not g.panel and g.craft.active and not g.forms.beast() and (g.deck.visible and (close() or g.duel.fighting or g.battle_bar.current()!=null and not g.deck.offered(KEY_E)) if phone() else g.battle_bar.visible)
	if not visible:
		return
	var d = g.duel
	var now := [close(),snappedf(g.deck.clock,.05) if close() else 0.,g.held_keys.size(),hovered,g.path.vocation,g.path.level(),d.advised,held,d.slots.get(g.path.vocation),snappedf(d.gcd,.05)]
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
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.device!=InputEvent.DEVICE_ID_EMULATION:
		# A click uses it, dragging it onto another changes their places.
		if event.pressed:
			held = at(event.position.x)
		elif held>=0:
			var there := at(event.position.x)
			if there==held:
				g.action(g.duel.slot_key(g,there))
			elif Rect2(Vector2(0,-20),size+Vector2(0,40)).has_point(event.position):
				g.duel.swap(g,held,there)
			held = -1
		queue_redraw()
		accept_event()

func _get_tooltip(where: Vector2) -> String:
	var d = g.duel
	var key: int = d.slot_key(g,at(where.x))
	var r: Array = d.row(g,key)
	if not d.known(g,key):
		return "%s • La impari al livello %d"%[r[d.Kits.NAME],r[d.Kits.LV]]
	return "Maiusc+%d • %s%s\n%s\n%s\nTrascinala su un’altra per scambiarle"%[at(where.x)+1,r[d.Kits.NAME],d.hud.price_words(key),r[d.Kits.WHAT],d.words(g,key)[1]]

func _draw():
	if not g.craft.active:
		return
	var d = g.duel
	if close():
		for i in 2:
			if d.few_key(g,i): plain(d.few_key(g,i),spot(i))
		return
	if phone():
		for i in 6:
			disc(d.slot_key(g,i),center(i))
		return
	for i in 6:
		paint(self,d.slot_key(g,i),Rect2(Vector2(i*WIDTH+2.,-4. if held==i else 0.),BOX),str(i+1),hovered==i)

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
	var side := 32.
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
	var pixels := 12
	while pixels>9 and BOLD.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>box.size.x+2.:
		pixels -= 1
	if BOLD.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>box.size.x+4.:
		word = word.get_slice(" ",0)
	on.draw_string_outline(BOLD,box.position+Vector2(3,11),"M"+letter,HORIZONTAL_ALIGNMENT_LEFT,28,11,4,Color(0,0,0,.8))
	on.draw_string(BOLD,box.position+Vector2(3,11),"M"+letter,HORIZONTAL_ALIGNMENT_LEFT,28,11,Color("fff1cb") if not shut else Color("6f675e"))
	on.draw_string_outline(BOLD,box.position+Vector2(-2,box.size.y-4),word,HORIZONTAL_ALIGNMENT_CENTER,box.size.x+4,pixels,4,Color(0,0,0,.8))
	on.draw_string(BOLD,box.position+Vector2(-2,box.size.y-4),word,HORIZONTAL_ALIGNMENT_CENTER,box.size.x+4,pixels,Color("e8dcc4") if not shut else Color("7a7168"))

# One round of the phone: symbol, name, price or pause.
func disc(key: int,where: Vector2):
	var d = g.duel
	var r: Array = d.row(g,key)
	var shut: bool = not d.known(g,key)
	var good: bool = d.check(g,key,true)==""
	var lit: bool = not shut and (d.free_(g,key) or d.advised==key)
	var c := Color(r[d.Kits.TINT]) if not shut else Color("5d5650")
	Rounds.disc(self,where+Vector2(0,3),ROUND+2.,Color(0,0,0,.42))
	Rounds.disc(self,where,ROUND,Color(Color("241f26").lerp(c,.5 if lit else (.26 if good else .12)),.88))
	Rounds.ring(self,where,ROUND,4.,Color("120d0b"))
	Rounds.ring(self,where,ROUND-1.,4. if d.free_(g,key) and not shut else 2.2,Color("ffe39a") if lit else Color("8a6a3f"))
	var side := 34.
	draw_texture_rect_region(Emblem.SHEET,Rect2(where-Vector2(side*.5,side*.5+5.),Vector2.ONE*side),Emblem.piece("lock" if shut else r[d.Kits.ICON]),c if good or shut else c.lerp(Color("6d655c"),.7))
	var left: float = d.waits(g,key)
	if not shut and left>.05:
		Rounds.disc(self,where,ROUND-3.,Color("060508b8"))
		say_(where+Vector2(0,8),"%d"%ceili(left) if left>=3. else "%.1f"%left,24,Color("f3e9d6"))
	elif not shut and d.gcd>.05 and d.pause_of(g,key)>0.:
		draw_arc(where,ROUND-5.,-PI*.5,-PI*.5+TAU*clampf(d.gcd/d.PAUSE,0.,1.),30,Color(1,1,1,.6),4.,true)
	var word: String = r[d.Kits.NAME] if not shut else "Liv. %d"%r[d.Kits.LV]
	if word.length()>11:
		var short := word.get_slice(" ",0)
		# Two that begin alike are told apart by how they end.
		var twin: bool = d.BAR.any(func(k): return k!=key and d.row(g,k)[d.Kits.NAME].get_slice(" ",0)==short)
		word = word.get_slice(" ",word.get_slice_count(" ")-1).capitalize() if twin else short
	# One name above and the next below: side by side they would touch.
	var high: bool = where.x!=center(0).x and roundi(absf(where.x-center(0).x)/APART)%2==1
	say_(where+Vector2(0,-ROUND-4. if high else ROUND+3.),word,20 if word.length()<11 else 18,Color("f3e9d6") if not shut else Color("9a9088"))

func say_(where: Vector2,text: String,pixels: int,tint: Color):
	# Never past the edge of the screen.
	where.x = minf(where.x,size.x-4.-BOLD.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x*.5)
	draw_string_outline(BOLD,where-Vector2(80,0),text,HORIZONTAL_ALIGNMENT_CENTER,160,pixels,6,Color(0,0,0,.85))
	draw_string(BOLD,where-Vector2(80,0),text,HORIZONTAL_ALIGNMENT_CENTER,160,pixels,tint)

# One of the two rounds of a fight with few keys, like those of touch_deck.gd:
# dark while it is useless, lit when it is the one to press.
func plain(key: int,where: Vector2):
	var d = g.duel
	var deck = g.deck
	var wide: float = deck.WIDE_
	var r: Array = d.row(g,key)
	var c := Color(r[d.Kits.TINT])
	var good: bool = d.check(g,key,true)==""
	var lit := 1. if d.advised==key else 0.
	# The same plate as round_plate there, out of pictures: these two are drawn
	# again many times a second.
	Rounds.disc(self,where+Vector2(0,3),wide+2.,Color(0,0,0,.42))
	Rounds.dome(self,where,wide,Color(Color("241f26").lerp(c,.24+.3*lit),.86),deck.disc)
	Rounds.ring(self,where,wide,4.,Color("120d0b"))
	Rounds.ring(self,where,wide-1.,2.2,Color("8a6a3f").lerp(Color("ffe3a0"),lit))
	if d.advised==key:
		var pulse := .5+.5*sin(deck.clock*7.)
		# One ring stretched, not a new one for each size.
		Rounds.stamp(self,Rounds.ring_of(.89),where,wide+8.5+3.*pulse,Color(c.lightened(.3),.6+.4*pulse))
	var side := 50.
	draw_texture_rect_region(Emblem.SHEET,Rect2(where-Vector2(side*.5,side*.5+7.),Vector2.ONE*side),Emblem.piece(r[d.Kits.ICON]),c.lightened(.12) if good else c.lerp(Color("6d655c"),.65))
	var left: float = d.waits(g,key)
	if left>.05:
		Rounds.disc(self,where,wide-3.,Color("060508b8"))
		say_(where+Vector2(0,10),"%d"%ceili(left),28,Color("f3e9d6"))
	say_(where+Vector2(0,wide-12.),d.short(g,key),20,Color("f3e9d6"))
