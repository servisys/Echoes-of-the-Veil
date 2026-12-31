extends PanelContainer

# The map on the whole screen. It opens on the world, divided in zones; a touch
# on a zone, or coming close enough, goes into it, and stepping back leads
# out again. One finger moves the paper, two change the distance, a touch on a
# symbol says what it is. Nothing here moves the hero.
const Emblem = preload("res://emblem.gd")
const Folio = preload("res://folio.gd")
const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const MIST = preload("res://atlas_mist.gdshader")
const Tasks = preload("res://quest_places.gd")
const FOLDER := "res://assets/atlas/%s.webp"
const NIGHT := Color("0b090b")
const GOLD := Color("ffdf9e")
const TEAL := Color("7df0dc")
const NEAREST := 26.
const SLACK := 12.
# Cells of the mist on the picture of the world.
const WIDE := Vector2i(256,118)
var g
var atlas
var desk := Control.new()
var art := Control.new()
var mist := ColorRect.new()
var over := Control.new()
var live := Control.new()
var tabs := []
var card: PanelContainer
# The world, or one stretch of it.
var whole := false
var space := 0
var middle := Vector2.ZERO
var scale_ := 9.
var pictures := {}
var around: Texture2D
var pins := []
var labels := []
var chosen := {}
var fingers := {}
var travelled := 0.
var pressed := false
var clock := 0.
var goal := Vector3.INF
# Everything in hand and where it is, then what of it one sees together.
var tasks := []
var flags := []
var here := Vector3.ZERO
# One for each zone: has one been there, how many places were found.
var been := []
var count := []
# Every border on the picture of the world.
static var lines := []
var flight: Tween
var landing := Callable()

static func open(game,book):
	game.close()
	game.reset_touch()
	var page = load("res://atlas_page.gd").new()
	page.g = game
	page.atlas = book
	page.name = "Atlas"
	page.set_meta("page",9)
	game.panel = page
	game.hud.add_child(page)

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back := StyleBoxFlat.new()
	back.bg_color = NIGHT
	add_theme_stylebox_override("panel",back)
	desk.clip_contents = true
	add_child(desk)
	for layer in [art,mist,over,live]:
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		desk.add_child(layer)
	mist.material = ShaderMaterial.new()
	mist.material.shader = MIST
	art.draw.connect(draw_art)
	over.draw.connect(draw_pins)
	live.draw.connect(draw_live)
	here = atlas.spot(g)
	tasks = Tasks.all(g)
	goal = find_goal()
	var home: int = atlas.zone_of(here)
	for i in atlas.ZONES.size():
		been.append(i==home or atlas.visited(i))
		count.append(atlas.places(i))
		if lines.size()<=i:
			var line := PackedVector2Array()
			for p in atlas.border(i):
				line.append(atlas.onto(atlas.ZONES[i][1],p))
			line.append(line[0])
			lines.append(line)
	var side: Vector2 = g.deck.margin if g.skin.arranged==1 else Vector2.ZERO
	for spec in [["AtlasWorld","image-size-select-actual","Mondo",true],["AtlasRegion","crosshairs","Dove sei",false]]:
		var b := Emblem.new()
		b.name = spec[0]
		b.symbol = "compass-rose" if spec[3] else spec[1]
		b.caption = spec[2]
		b.tooltip_text = spec[2]
		b.side = 70.
		b.pressed.connect(away if spec[3] else home_)
		desk.add_child(b)
		b.position = Vector2(18.+side.x,16.+tabs.size()*104.)
		tabs.append(b)
	var leave := Emblem.new()
	leave.name = "AtlasClose"
	leave.symbol = "close-thick"
	leave.tint = Color("8a2c20")
	leave.side = 70.
	leave.tooltip_text = "Chiudi"
	leave.pressed.connect(g.close)
	desk.add_child(leave)
	leave.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	leave.offset_left = -88.-side.y
	leave.offset_top = 16.
	for near in [true,false]:
		var b := Emblem.new()
		b.name = "AtlasNear" if near else "AtlasFar"
		b.symbol = ""
		b.tint = Color("4d4038")
		b.side = 70.
		b.tooltip_text = "Avvicina" if near else "Allontana"
		b.pressed.connect(step.bind(1.7 if near else 1./1.7))
		var cross := Control.new()
		cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cross.draw.connect(func():
			cross.draw_line(Vector2(22,35),Vector2(48,35),Color("f3d9a4"),5.)
			if near:
				cross.draw_line(Vector2(35,22),Vector2(35,48),Color("f3d9a4"),5.))
		b.add_child(cross)
		desk.add_child(b)
		b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		b.offset_left = -88.-side.y
		b.offset_top = -186. if near else -98.
		b.offset_right = -18.-side.y
		b.offset_bottom = b.offset_top+70.
	desk.resized.connect(move.bind(Vector2.ZERO))
	# The valley behind the page need not be drawn.
	get_viewport().disable_3d = true
	look(true)

func _exit_tree():
	get_viewport().disable_3d = false

func find_goal() -> Vector3:
	if g.descent.level or g.archive.inside(g) or g.cloister.inside(g) or g.raid.on():
		return Vector3.INF
	var at: Vector3 = g.satchel.SITES[g.satchel.destination] if g.satchel.destination>=0 else g.waypoint()
	# These two lead the hero without the usual point.
	if g.satchel.destination<0:
		for task in tasks:
			if task.followed and task.id in ["RidgeQuest","Relic"]:
				at = task.at
	return Vector3.INF if at.distance_to(g.hero.position)<1. else atlas.surface(g,at)

# The whole world, or the stretch where the hero stands.
func look(world: bool,at:=Vector3.INF):
	rest()
	choose({})
	var to: Vector3 = here if at==Vector3.INF else at
	space = atlas.space_at(to)
	whole = world
	if whole:
		scale_ = cover()
		middle = atlas.globe(to)
	else:
		middle = Vector2(to.x,to.z)
		scale_ = usual(space)
	dress()

# Pictures, mist and medallions for what is on the table now.
func dress():
	for i in 2:
		tabs[i].lit = whole and i==0
		tabs[i].tint = Color("a8752f") if tabs[i].lit else Color("4d4038")
		tabs[i].queue_redraw()
	pictures.clear()
	for name_ in (["mondo"] if whole else atlas.SPACES[space][0]):
		pictures[name_] = load(FOLDER%name_)
	# Around the smaller lands one sees where they lie.
	around = null if whole or space==atlas.TERRA else load(FOLDER%"mondo")
	veil()
	move(Vector2.ZERO)

func usual(of: int) -> float:
	return clampf(4. if atlas.broad(of) else 11. if of==atlas.CIELO else [8.,11.,11.,11.,11.,6.][of],lowest(of),NEAREST)

func cover() -> float:
	return maxf(.05,maxf(desk.size.x/atlas.WORLD.x,desk.size.y/atlas.WORLD.y))

func extent() -> Rect2:
	return Rect2(Vector2.ZERO,atlas.WORLD) if whole else atlas.bounds(space)

# At which distance a zone fills the screen, between the medallions.
func fit(zone: int) -> float:
	var box: Rect2 = atlas.frame(zone)
	return clampf(minf((desk.size.x-250.)/box.size.x,(desk.size.y-150.)/box.size.y),1.,12.)

# Further away than this a stretch is left for the world.
func lowest(of: int) -> float:
	if of==atlas.TERRA:
		return 2.9
	for i in atlas.ZONES.size():
		if atlas.ZONES[i][1]==of:
			return fit(i)*.8
	return 3.

# Nearer than this a zone of the world opens.
func gate(zone: int) -> float:
	return maxf(lowest(atlas.ZONES[zone][1])*1.12,minf(fit(zone)*.95,4.2))

# The same view, seen as world or as land: nothing moves on the screen.
func enter(of: int):
	middle = atlas.ground(of,middle)
	scale_ *= atlas.BOARD[of][2]
	space = of
	whole = false
	choose({})
	dress()

func leave():
	middle = atlas.onto(space,middle)
	scale_ /= atlas.BOARD[space][2]
	whole = true
	choose({})
	dress()

# ---------------------------------------------------------------- flights

func rest():
	if flight:
		flight.kill()
		flight = null

# To another view of the same picture, closer or further, in a short glide.
func fly(to: Vector2,scale_to: float,then:=Callable()):
	rest()
	landing = func():
		flight = null
		middle = to
		scale_ = scale_to
		if then:
			then.call()
		else:
			move(Vector2.ZERO)
	var from := middle
	var near := scale_
	flight = create_tween()
	flight.tween_method(func(t: float):
		scale_ = near*pow(scale_to/near,t)
		middle = from.lerp(to,t if absf(scale_to/near-1.)<.01 else (1./near-1./scale_)/(1./near-1./scale_to))
		place()
	,0.,1.,.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_callback(landing)

# A finger does not wait for the end of it.
func land():
	if flight:
		rest()
		landing.call()

func visit(zone: int):
	land()
	var of: int = atlas.ZONES[zone][1]
	var near := maxf(fit(zone),lowest(of))
	fly_into(of,atlas.frame(zone).get_center()-Vector2(0,32./near),near)

func fly_into(of: int,at: Vector2,near: float):
	if not whole:
		if space==of:
			fly(at,near)
			return
		leave()
	choose({})
	fly(atlas.onto(of,at),near/atlas.BOARD[of][2],enter.bind(of))

func home_():
	land()
	var of: int = atlas.space_at(here)
	fly_into(of,Vector2(here.x,here.z),usual(of))

func away():
	land()
	if not whole:
		leave()
	choose({})
	fly(atlas.WORLD*.5,cover())

func step(by: float):
	land()
	var done := [1.]
	var centre := desk.size*.5
	flight = create_tween()
	landing = func():
		flight = null
		if done[0]!=by:
			move(Vector2.ZERO,by/done[0],centre)
	flight.tween_method(func(t: float):
		var now := pow(by,t)
		var part: float = now/done[0]
		done[0] = now
		move(Vector2.ZERO,part,centre)
	,0.,1.,.22)
	flight.tween_callback(landing)

func to_screen(p: Vector2) -> Vector2:
	return (p-middle)*scale_+desk.size*.5

func to_map(p: Vector2) -> Vector2:
	return (p-desk.size*.5)/scale_+middle

func place_of(at: Vector3) -> Vector2:
	if whole:
		return to_screen(atlas.globe(at))
	# A boat on the river leaves the picture: its sign stays at the edge.
	var box: Rect2 = extent()
	return to_screen(Vector2(at.x,at.z).clamp(box.position,box.end))

func on_page(at: Vector3) -> bool:
	return at!=Vector3.INF and (whole or atlas.space_at(at)==space)

func move(by: Vector2,zoom:=1.,focus:=Vector2.INF):
	if desk.size.x<8.:
		return
	middle -= by/scale_
	if zoom!=1.:
		if not whole and zoom<1. and scale_*zoom<lowest(space):
			leave()
		var fixed := to_map(focus)
		var zone: int = atlas.zone_on(fixed) if whole else -1
		scale_ *= zoom
		if whole:
			scale_ = clampf(scale_,cover(),maxf(cover(),4.2))
		else:
			scale_ = clampf(scale_,lowest(space),NEAREST)
		middle += fixed-to_map(focus)
		if zoom>1. and zone>=0 and been[zone] and scale_*atlas.BOARD[atlas.ZONES[zone][1]][2]>=gate(zone):
			enter(atlas.ZONES[zone][1])
			return
	if whole:
		scale_ = maxf(scale_,cover())
	# Never lose the paper from sight.
	var box := extent()
	var half := desk.size*.5/scale_
	for axis in 2:
		var low: float = box.position[axis]+half[axis]
		var high: float = box.end[axis]-half[axis]
		middle[axis] = clampf(middle[axis],low,high) if low<high else box.get_center()[axis]
	place()

func place():
	var box := extent()
	var m: ShaderMaterial = mist.material
	m.set_shader_parameter("from",(to_map(Vector2.ZERO)-box.position)/box.size)
	m.set_shader_parameter("span",desk.size/scale_/box.size)
	gather()
	art.queue_redraw()
	over.queue_redraw()

# ------------------------------------------------------------------ mist

# Red: seen. Green: how thick the mist is where it was not. A zone where one
# has been shows its ground through a thin veil, the others are only a shadow.
func veil():
	var img: Image
	if whole:
		img = Image.create_empty(WIDE.x,WIDE.y,false,Image.FORMAT_RG8)
		img.fill(Color(0,.12,0))
		var unit: float = atlas.WORLD.x/WIDE.x
		for i in atlas.ZONES.size():
			var of: int = atlas.ZONES[i][1]
			var line: PackedVector2Array = lines[i]
			var box: Rect2 = atlas.frame(i)
			var from := Vector2i((atlas.onto(of,box.position)/unit).floor())
			var to := Vector2i((atlas.onto(of,box.end)/unit).ceil())
			for y in range(from.y,to.y):
				for x in range(from.x,to.x):
					if Geometry2D.is_point_in_polygon((Vector2(x,y)+Vector2(.5,.5))*unit,line):
						img.set_pixel(x,y,Color(1,0,0) if been[i] else Color(0,1,0))
	else:
		var rows: int = atlas.SPACES[space][2]
		var from: int = 0 if space in [0,atlas.MONTE] else (int((atlas.DAWN.x+atlas.HALF)/atlas.CELL) if atlas.broad(space) else atlas.ASIDE)
		var many: int = int(atlas.PEAK.y/atlas.CELL) if space==atlas.MONTE else atlas.COLUMNS-2*from
		img = Image.create_empty(many,rows,false,Image.FORMAT_RG8)
		img.fill(Color(0,.6,0))
		for i in atlas.ZONES.size():
			if atlas.ZONES[i][1]==space:
				for cell in atlas.plot(i):
					if cell.x>=from and cell.x<from+many:
						img.set_pixel(cell.x-from,cell.y,Color(0,.18 if been[i] else 1.,0))
		for row in rows:
			for column in many:
				if atlas.lit(space,row,column+from):
					img.set_pixel(column,row,Color(1,0,0))
	var m: ShaderMaterial = mist.material
	m.set_shader_parameter("known",ImageTexture.create_from_image(img))
	m.set_shader_parameter("seam",0. if around==null else 9.*atlas.BOARD[space][2])
	m.set_shader_parameter("ground",Vector2.ONE if whole else extent().size)
	m.set_shader_parameter("cells",Vector2(52,24) if whole else Vector2(img.get_width(),atlas.SPACES[space][2]))

# ------------------------------------------------------------------ signs

# What can be touched, the weightier first; names that would overlap wait
# until one looks closer.
func gather():
	pins.clear()
	raise_flags()
	var near: float = scale_*(1.25 if whole else 1.)
	for p in atlas.PLACES:
		if (whole or p[1]==space) and atlas.known(p[2]) and (not whole or near>=1.7 and p[6]>=(6 if near<2.6 else 4)):
			pins.append({"at":place_of(p[2]),"icon":p[3],"tint":p[4],"title":p[0],"line":p[5],"side":30. if whole else 46.,"weight":p[6],"spot":p[2]})
	var stops: Array = atlas.stops() if not whole else []
	for i in stops.size():
		var s: Array = stops[i]
		var boat: bool = s[2]=="barca"
		if atlas.space_at(s[1])==space and atlas.known(s[1]) and g.ride.open(g,i):
			pins.append({"at":place_of(s[1]),"icon":s[2],"tint":"3f7f8a" if boat else "8a6236","title":"Barca" if boat else "Carro","line":"%s • Da qui parte %s."%[s[0],"la barca" if boat else "il carro"],"side":36.,"weight":5,"spot":s[1]})
	name_zones()
	pins.sort_custom(func(a,b): return a.weight>b.weight)
	var taken := []
	var spoken: Array = labels.map(func(l): return l.box)
	for flag_ in flags:
		flag_.name = ""
		if whole:
			continue
		var text: String = flag_.tasks[0].title if flag_.tasks.size()==1 else "%d missioni"%flag_.tasks.size()
		var long := BOLD.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		# Below the point, or above the head where a place is in the way.
		for y in [flag_.at.y+2.,cover_of(flag_).position.y-21.]:
			var words := Rect2(flag_.at.x-long*.5,y,long,20.)
			if y>100. and not spoken.any(func(box): return box.intersects(words)) and not pins.any(func(p): return words.grow(p.side*.4).has_point(p.at)):
				flag_.name = text
				flag_.words = Vector2(flag_.at.x,y+16.)
				spoken.append(words)
				break
		spoken.append(cover_of(flag_))
	for pin in pins:
		var half: float = pin.side*.5
		var disc := Rect2(pin.at-Vector2(half,half),Vector2(half,half)*2.)
		# The strip of the heading stays free.
		pin.shown = pin.at.y>92.+half and not taken.any(func(other): return other.get_center().distance_to(pin.at)<(other.size.x*.5+half)*.72) and not (whole and spoken.any(func(box): return box.intersects(disc)))
		pin.named = false
		if not pin.shown:
			continue
		var wide := BOLD.get_string_size(pin.title,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		var words := Rect2(pin.at.x-wide*.5,pin.at.y+half+1.,wide,20.)
		pin.named = not whole and not (taken+spoken).any(func(box): return box.intersects(words))
		taken.append(disc)
		if pin.named:
			spoken.append(words)

# The tasks of the page. Those that would cover each other share one sign with
# their number, and part when one looks closer.
func raise_flags():
	flags.clear()
	for task in tasks:
		if not on_page(task.at):
			continue
		var at := place_of(task.at)
		var home: Array = flags.filter(func(f): return f.at.distance_to(at)<(27. if whole else 34.))
		if home:
			home[0].tasks.append(task)
		else:
			flags.append({"at":at,"tasks":[task]})

# The room a sign takes on the page.
func cover_of(flag_: Dictionary) -> Rect2:
	var r := size_of_flag()+3.
	return Rect2(flag_.at-Vector2(r,r*2.4),Vector2(r*2.,r*2.4))

func size_of_flag() -> float:
	return 14. if whole else 20.

# A golden drop with its point on the place, so that it is never taken for one
# of the round places. Brighter is what the screen follows.
func draw_flags():
	var r := size_of_flag()
	for flag_ in flags:
		var first: Dictionary = flag_.tasks[0]
		var lead: bool = flag_.tasks.any(func(t): return t.followed)
		var mid: Vector2 = flag_.at-Vector2(0,r*1.55)
		var gold := Color("ffd35e") if lead else Color("e0a53c")
		for pair in [[r+3.,Color("140d08")],[r,gold]]:
			var k: float = pair[0]
			live.draw_colored_polygon(PackedVector2Array([mid+Vector2(-k*.86,k*.5),flag_.at+Vector2(0,k-r),mid+Vector2(k*.86,k*.5)]),pair[1])
			live.draw_circle(mid,k,pair[1],true,-1,true)
		live.draw_circle(mid,r*.78,Color(first.tint).darkened(.45),true,-1,true)
		if flag_.tasks.size()>1:
			letters(live,BOLD,mid+Vector2(0,r*.42),str(flag_.tasks.size()),roundi(r*1.25),Color("fff3d6"))
		else:
			live.draw_texture_rect_region(Emblem.SHEET,Rect2(mid-Vector2(r,r)*.62,Vector2(r,r)*1.24),Emblem.piece(first.icon).grow(-4),Color("fff0cd"))
		if flag_.name:
			letters(live,BOLD,flag_.words,flag_.name,18,Color("ffd98a"))
		# Done, one only has to go back and tell.
		if flag_.tasks.any(func(t): return t.ready):
			var spot := mid+Vector2(r*.8,-r*.75)
			live.draw_circle(spot,r*.46,Color("140d08"),true,-1,true)
			live.draw_circle(spot,r*.36,Color("7fe08a"),true,-1,true)

# The names of the zones, broken in short lines to stay inside them.
func name_zones():
	labels.clear()
	var near: float = scale_/cover()
	for i in atlas.ZONES.size():
		var z: Array = atlas.ZONES[i]
		if not whole and (z[1]!=space or been[i]):
			continue
		var box: Rect2 = atlas.frame(i)
		var from := to_screen(atlas.onto(z[1],box.position) if whole else box.position)
		var room: Vector2 = box.size*scale_*(atlas.BOARD[z[1]][2] if whole else 1.)
		if not Rect2(Vector2.ZERO,desk.size).intersects(Rect2(from,room)):
			continue
		var pixels := int(clampf(15.+near*2.,17.,26.)) if whole else 24
		var parts := []
		for word in z[0].split(" "):
			var longer: String = parts[-1]+" "+word if parts else word
			if parts and (BOLD.get_string_size(longer,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x<room.x-10. or parts[-1].length()<4):
				parts[-1] = longer
			else:
				parts.append(word)
		var wide := 0.
		for part in parts:
			wide = maxf(wide,BOLD.get_string_size(part,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x)
		var size_ := Vector2(wide,parts.size()*pixels*.98)
		var at := from+room*.5
		# The signs of the hero and of the goal are not to be written over: the
		# name moves aside, and waits for a closer look where it has no room.
		var room_left := true
		for sign_ in ([here,goal,atlas.mark if atlas.marked else Vector3.INF] if whole else []):
			if not on_page(sign_):
				continue
			var me := place_of(sign_)
			if Rect2(at-size_*.5,size_).grow(15.).has_point(me):
				at.y = me.y+20.+size_.y*.5 if me.y<=at.y else me.y-20.-size_.y*.5
				room_left = room_left and at.y-size_.y*.5>from.y-4. and at.y+size_.y*.5<from.y+room.y+4.
		if not room_left:
			continue
		# Nor are the tasks: below them or above, if the zone has the room.
		for flag_ in flags if whole else []:
			var sign_ := cover_of(flag_)
			if sign_.intersects(Rect2(at-size_*.5,size_)):
				for y in [sign_.end.y+size_.y*.5+2.,sign_.position.y-size_.y*.5-2.]:
					if y-size_.y*.5>from.y-9. and y+size_.y*.5<from.y+room.y+9.:
						at.y = y
						break
		labels.append({"box":Rect2(at-size_*.5,size_),"parts":parts,"pixels":pixels,"dim":not been[i],"zone":i,"floor":from.y+room.y})

func draw_art():
	if around:
		var k: float = scale_/atlas.BOARD[space][2]
		art.draw_texture_rect(around,Rect2(to_screen(atlas.ground(space,Vector2.ZERO)),atlas.WORLD*k),false)
	if whole:
		art.draw_texture_rect(pictures.mondo,Rect2(to_screen(Vector2.ZERO),atlas.WORLD*scale_),false)
		return
	var box := extent()
	var i := 0
	var strip := box.size.y/pictures.size()
	for name_ in pictures:
		var at := to_screen(box.position+Vector2(0,i*strip))
		var piece := Rect2(at,Vector2(box.size.x,strip)*scale_+Vector2(0,.6))
		if piece.end.y>0. and at.y<desk.size.y:
			art.draw_texture_rect(pictures[name_],piece,false)
		i += 1

func letters(on: Control,font: Font,at: Vector2,text: String,pixels: int,color: Color):
	var from := at-Vector2(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x*.5,0)
	on.draw_string_outline(font,from,text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,7,Color(0,0,0,.85))
	on.draw_string(font,from,text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,color)

# Borders: gold where one has been, grey elsewhere, brightest around the hero.
func draw_borders():
	var home: int = atlas.zone_of(here)
	var to := Transform2D(0.,Vector2(scale_,scale_),0.,desk.size*.5-middle*scale_)
	if not whole:
		var k: float = 1./atlas.BOARD[space][2]
		to = to*Transform2D(0.,Vector2(k,k),0.,atlas.ground(space,Vector2.ZERO))
	for pass_ in 2:
		for i in atlas.ZONES.size():
			if not whole and atlas.ZONES[i][1]!=space or (pass_==1)!=(been[i] and (whole and i==home)):
				continue
			var line: PackedVector2Array = to*lines[i]
			if whole:
				over.draw_polyline(line,Color(0,0,0,.55),5.)
			var ink := Color("ffe3a0") if pass_==1 else (Color("d9b56e",.85) if been[i] else Color("8c8494",.75))
			over.draw_polyline(line,ink if whole else Color(ink,.4),3. if pass_==1 else 1.8,true)

func draw_pins():
	draw_borders()
	for l in labels:
		for i in l.parts.size():
			letters(over,BOLD,Vector2(l.box.get_center().x,l.box.position.y+(i+.8)*l.pixels*.98),l.parts[i],l.pixels,Color("a59dab") if l.dim else Color("ffeecb"))
		# Under the name, where it fits, the levels: red too hard, grey too easy.
		var small := int(l.pixels*.82)
		if whole and l.box.end.y+small<l.floor:
			var of: Array = g.Ranks.band(g.Ranks.BANDS[atlas.ZONES[l.zone][0]])
			var lv: int = g.path.level()
			letters(over,BOLD,Vector2(l.box.get_center().x,l.box.end.y+small*.86),"%d-%d"%of,small,Color("e07a62") if lv<of[0] else (Color("8f8a86") if g.Ranks.part(lv,of)<1. else Color("e8c266")))
	for i in range(pins.size()-1,-1,-1):
		var pin: Dictionary = pins[i]
		if not pin.shown:
			continue
		var r: float = pin.side*.5
		var box := Rect2(pin.at-Vector2(r,r),Vector2(r,r)*2.)
		var tint := Color(pin.tint)
		for k in 2:
			over.draw_texture_rect_region(Emblem.SHEET,box,Rect2(k*256.,Emblem.LOW,256,256),Color(1.05,1.,.92) if k==0 else tint.darkened(.35))
		var ink := tint.lerp(Color("fff0cd"),.78)
		if pin.icon in ["carro","barca"]:
			vehicle(over,pin.at,r*.052,pin.icon,ink)
		else:
			over.draw_texture_rect_region(Emblem.SHEET,Rect2(pin.at-Vector2(r,r)*.68,Vector2(r,r)*1.36),Emblem.piece(pin.icon).grow(-4),ink)
		if chosen and chosen.get("title")==pin.title and chosen.get("icon")==pin.icon:
			over.draw_texture_rect_region(Emblem.SHEET,box.grow(r*.1),Rect2(512,Emblem.LOW,256,256),Color("ffd27a"))
		if pin.named:
			letters(over,BOLD,pin.at+Vector2(0,r+17.),pin.title,18,Color("ffeecb"))
	# Which land this is, and where in it one stands.
	over.draw_polygon([Vector2.ZERO,Vector2(desk.size.x,0),Vector2(desk.size.x,112),Vector2(0,112)],[Color(NIGHT,.94),Color(NIGHT,.94),Color(NIGHT,0.),Color(NIGHT,0.)])
	var now := -1 if whole else current()
	var head: String = "Il mondo" if whole else atlas.ZONES[now][0]
	var note := "Zone visitate: %d di %d"%[been.count(true),been.size()]
	if tasks:
		note += "   •   Missioni: %d"%tasks.size()
	if not whole:
		note = ("Luoghi trovati: %d di %d"%[count[now].x,count[now].y] if been[now] else "Mai visitata")+"   •   "+levels(now)
	letters(over,TITLE,Vector2(desk.size.x*.5,46.),head,34,Color("f3dcae"))
	letters(over,BOLD,Vector2(desk.size.x*.5,74.),"Sei qui: "+atlas.title(atlas.area_of(g))[0]+"   •   "+note,19,Color("cdbf9f"))

# For whom a zone is: the levels of who lives there.
func levels(zone: int) -> String:
	var of: Array = g.Ranks.band(g.Ranks.BANDS[atlas.ZONES[zone][0]])
	return "Livelli %d-%d"%of+(", facile per te" if g.Ranks.part(g.path.level(),of)<1. else (", dura per te" if g.path.level()<of[0] else ""))

# The zone in the middle of the page.
func current() -> int:
	return atlas.zone_at(space,to_map(desk.size*.5+Vector2(0,32)))

# A wheel or a hull, for the places where one can get on.
func vehicle(on: Control,at: Vector2,k: float,kind: String,ink: Color):
	if kind=="carro":
		on.draw_arc(at,10.*k,0,TAU,28,ink,2.4*k,true)
		on.draw_circle(at,2.6*k,ink,true,-1,true)
		for i in 8:
			on.draw_line(at,at+Vector2.UP.rotated(i*PI/4.)*9.*k,ink,1.5*k,true)
	else:
		var hull := PackedVector2Array()
		for p in [Vector2(-11,3),Vector2(11,3),Vector2(7,10),Vector2(-7,10)]:
			hull.append(at+p*k)
		on.draw_colored_polygon(hull,ink)
		on.draw_colored_polygon(PackedVector2Array([at+Vector2(-1,-11)*k,at+Vector2(-1,1)*k,at+Vector2(-9,1)*k]),ink)
		on.draw_colored_polygon(PackedVector2Array([at+Vector2(1,-8)*k,at+Vector2(8,1)*k,at+Vector2(1,1)*k]),ink)

# A sign outside the page waits at its edge and points there.
func edge(at: Vector2) -> Vector2:
	var room := Rect2(Vector2(40,104),desk.size-Vector2(80,144))
	if room.has_point(at):
		return at
	var mid := room.get_center()
	var way := at-mid
	var fit := minf(room.size.x*.5/maxf(.01,absf(way.x)),room.size.y*.5/maxf(.01,absf(way.y)))
	return mid+way*fit

func diamond(at: Vector2,r: float,color: Color):
	for pair in [[r+4.,Color("1c1014")],[r,color],[r*.42,Color("3a2410")]]:
		live.draw_colored_polygon(PackedVector2Array([at+Vector2(0,-pair[0]),at+Vector2(pair[0]*.78,0),at+Vector2(0,pair[0]),at+Vector2(-pair[0]*.78,0)]),pair[1])

func pointer(at: Vector2,target: Vector2,color: Color):
	if at==target:
		return
	var way := (target-at).normalized()
	var tip := at+way*32.
	live.draw_colored_polygon(PackedVector2Array([tip,tip-way*12.+way.orthogonal()*8.,tip-way*12.-way.orthogonal()*8.]),color)

func draw_live():
	var beat := fmod(clock,1.8)/1.8
	draw_flags()
	if on_page(goal):
		var where := place_of(goal)
		var at := edge(where)
		live.draw_arc(at,13.+14.*beat,0,TAU,32,Color(GOLD,.7*(1.-beat)),2.,true)
		# Where the task that leads has its sign already, one is enough.
		if not flags.any(func(f): return f.at.distance_to(at)<20. and f.tasks.any(func(t): return t.followed)):
			diamond(at+Vector2(0,-1.5*sin(clock*3.)),13.,Color("ffcf5c"))
		pointer(at,where,Color("ffcf5c"))
	if atlas.marked and on_page(atlas.mark):
		var where := place_of(atlas.mark)
		var at := edge(where)
		flag(at)
		pointer(at,where,TEAL)
	if on_page(here):
		var where := place_of(here)
		var at := edge(where)
		var k := .8 if whole else 1.
		live.draw_arc(at,16.+20.*beat,0,TAU,36,Color(1,1,1,.75*(1.-beat)),2.5,true)
		live.draw_circle(at,17.*k,Color("120d10d0"),true,-1,true)
		live.draw_arc(at,17.*k,0,TAU,36,Color("f6e3b8"),2.2,true)
		var turn: float = -g.hero.rotation.y if at==where else Vector2.UP.angle_to(where-at)
		var arrow := PackedVector2Array()
		for p in [Vector2(0,-12),Vector2(8.5,9),Vector2(0,4),Vector2(-8.5,9)]:
			arrow.append(at+p.rotated(turn)*k)
		live.draw_colored_polygon(arrow,Color.WHITE)

func flag(at: Vector2):
	live.draw_line(at,at+Vector2(0,-30),Color("10201e"),6.,true)
	live.draw_line(at,at+Vector2(0,-30),TEAL,2.6,true)
	live.draw_colored_polygon(PackedVector2Array([at+Vector2(0,-32),at+Vector2(21,-24),at+Vector2(0,-15)]),TEAL)
	live.draw_circle(at,4.,TEAL,true,-1,true)

func _process(dt):
	clock += dt
	live.queue_redraw()

# ------------------------------------------------------------------ fingers

func on_control(at: Vector2) -> bool:
	for b in desk.get_children():
		if (b is Emblem or b==card) and b.get_global_rect().has_point(at):
			return true
	return false

func _input(event):
	if event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if not on_control(event.position) and fingers.size()<2:
				land()
				if fingers.is_empty():
					travelled = 0.
				fingers[event.index] = event.position
		elif fingers.has(event.index):
			var alone: bool = fingers.size()==1
			fingers.erase(event.index)
			if alone and travelled<SLACK and not event.canceled:
				touch(event.position)
	elif event is InputEventScreenDrag and fingers.has(event.index):
		var before: Vector2 = fingers[event.index]
		fingers[event.index] = event.position
		if fingers.size()==1:
			drag(event.position-before)
		else:
			travelled = INF
			var still: Vector2 = fingers.values()[0] if fingers.keys()[1]==event.index else fingers.values()[1]
			var centre: Vector2 = (still+event.position)*.5
			move(centre-(still+before)*.5,still.distance_to(event.position)/maxf(8.,still.distance_to(before)),centre)
	elif event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed:
				pressed = not on_control(event.position)
				if pressed:
					land()
				travelled = 0.
			elif pressed:
				pressed = false
				if travelled<SLACK:
					touch(event.position)
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			land()
			move(Vector2.ZERO,1.15 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1./1.15,event.position)
	elif event is InputEventMouseMotion and pressed:
		drag(event.relative)

func drag(by: Vector2):
	var before := travelled
	travelled += by.length()
	if travelled>=SLACK:
		move(by if before>=SLACK else by.normalized()*(travelled-SLACK))

# A finger is wider than the smallest zones.
func zone_under(at: Vector2) -> int:
	var best: int = atlas.zone_on(to_map(at))
	var gap := 26.
	if best<0:
		for i in atlas.ZONES.size():
			var box: Rect2 = atlas.frame(i)
			var of: int = atlas.ZONES[i][1]
			var from := to_screen(atlas.onto(of,box.position))
			var to := to_screen(atlas.onto(of,box.end))
			if at.distance_to(at.clamp(from,to))<gap:
				gap = at.distance_to(at.clamp(from,to))
				best = i
	return best

# What one has to do in a zone, by name.
func errands_of(zone: int) -> String:
	var names := tasks.filter(func(t): return atlas.zone_of(t.at)==zone).map(func(t): return t.title)
	return " Da fare qui: %s."%", ".join(names) if names else ""

# The card of a sign: one task with what it asks, or the names of all.
func paper(flag_: Dictionary) -> Dictionary:
	var first: Dictionary = flag_.tasks[0]
	if flag_.tasks.size()>1:
		return {"at":flag_.at,"icon":"script-text","tint":"a8752f","title":"%d missioni qui"%flag_.tasks.size(),"line":" • ".join(flag_.tasks.map(func(t): return t.title)),"spot":first.at,"goal":true}
	return {"at":flag_.at,"icon":first.icon,"tint":first.tint,"title":first.title,"line":first.line,"spot":first.at,"goal":true,"task":first}

# A zone where nobody has been says only how wide it is and where it lies.
func stranger(zone: int) -> Dictionary:
	var box: Rect2 = atlas.frame(zone)
	return {"icon":"lock","tint":"4d4038","title":atlas.ZONES[zone][0],"zone":zone,"line":"Mai visitata, circa %d × %d metri. %s. %s."%[roundi(box.size.x/10.)*10,roundi(box.size.y/10.)*10,atlas.ZONES[zone][4],levels(zone)]+errands_of(zone)}

func touch(at: Vector2):
	if whole:
		var zone := zone_under(at)
		if zone<0:
			choose({})
		elif been[zone]:
			visit(zone)
		else:
			choose(stranger(zone))
		return
	# The tasks lie over the places.
	var r := size_of_flag()
	for flag_ in flags:
		if at.distance_to(flag_.at-Vector2(0,r*1.55))<r+7.:
			choose(paper(flag_))
			return
	var best := {}
	var gap := 40.
	for pin in pins:
		if pin.shown and at.distance_to(pin.at)<maxf(gap if best.is_empty() else 0.,minf(gap,pin.side*.7)):
			best = pin
			gap = at.distance_to(pin.at)
	if best.is_empty():
		# The goal and one's own sign can be asked as well.
		if on_page(goal) and at.distance_to(edge(place_of(goal)))<34.:
			best = {"icon":"star-four-points","tint":"a8752f","title":g.quest.chapter if g.quest.chapter else "La tua meta","line":g.words(g.quest.instruction),"spot":goal,"goal":true}
		elif atlas.marked and on_page(atlas.mark) and at.distance_to(edge(place_of(atlas.mark))-Vector2(0,14))<34.:
			best = {"icon":"map-marker-path","tint":"2f8f86","title":"Il tuo segno","line":"La bussola lo mostra in turchese.","spot":atlas.mark}
		elif not chosen:
			var p := to_map(at)
			var spot := Vector3(p.x,0,p.y)
			if atlas.known(spot) and (absf(p.x)<14. or space==atlas.CIELO and g.land.walkable(spot,spot).distance_to(spot)<.3 or atlas.broad(space) and absf(p.x)<206. and absf(p.y-atlas.Reame.MIDDLES[space-atlas.ALBA].z)<166. or space==atlas.MONTE and p.x>-600. and p.y>-36. and p.y<112. and not g.land.terra.sheer(p.x,p.y) or space==0 and (atlas.Ridge.upon(spot) and p.x<55. or atlas.Lande.outside(spot) and absf(p.x)<326. and (p.y>-38. and p.y<114. or p.y>-147. and p.y< -54. or p.y>129. and p.y<187.))):
				best = {"icon":"map-marker-path","tint":"2f8f86","title":"Un punto del monte" if space==atlas.MONTE else "Un punto fra le nuvole" if space==atlas.CIELO else "Un punto lontano" if space>=atlas.ALBA else "Un punto della strada" if absf(p.x)<14. else "Un punto delle terre aperte","line":"Lascia un segno per ritrovarlo.","spot":spot,"free":true}
			elif not been[atlas.zone_at(space,p)]:
				best = stranger(atlas.zone_at(space,p))
	choose(best)

# ------------------------------------------------------------------ card

func choose(what: Dictionary):
	chosen = what
	if card:
		desk.remove_child(card)
		card.queue_free()
		card = null
	over.queue_redraw()
	if what.is_empty():
		return
	# Keep what was touched clear of the card.
	if what.has("at") and what.at.y>desk.size.y-190.:
		move(Vector2(0,desk.size.y-200.-what.at.y))
	card = PanelContainer.new()
	card.name = "Card"
	var look_ = g.style("1a1513f5")
	look_.set_content_margin_all(12)
	look_.border_color = Color("8a6a3f")
	card.add_theme_stylebox_override("panel",look_)
	desk.add_child(card)
	card.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	card.offset_left = -320.
	card.offset_right = 320.
	card.offset_top = -122.
	card.offset_bottom = -18.
	card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation",16)
	card.add_child(line)
	var picture: Control
	if what.icon in ["carro","barca"]:
		picture = Control.new()
		picture.custom_minimum_size = Vector2(72,72)
		picture.draw.connect(func(): vehicle(picture,Vector2(36,40),2.,what.icon,Color("f0d6a0")))
	else:
		picture = Folio.Emblem.glyph(what.icon,72,Color(what.tint).lerp(Color("ffe7b8"),.7))
	line.add_child(picture)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation",0)
	line.add_child(body)
	var away := ""
	if what.has("spot") and not whole and atlas.space_at(here)==space:
		away = "   •   %d m"%roundi(Vector2(here.x-what.spot.x,here.z-what.spot.z).length())
	body.add_child(Folio.words(what.title+away,23,"f6dfae"))
	body.add_child(Folio.words(what.line,18,"cfc2ab"))
	var verb := ""
	if what.has("task"):
		if not what.task.followed and not what.task.off and what.task.act:
			verb = "Segui"
	elif what.has("spot") and not what.get("goal",false):
		verb = "Togli" if atlas.marked and atlas.mark.distance_to(Vector3(what.spot.x,0,what.spot.z))<1. else "Segna"
	if verb:
		var act = g.button(verb,func():
			match verb:
				"Segui":
					# It closes the page and saves, as the diary does.
					what.task.act.call()
					return
				"Segna": atlas.pin(what.spot)
				"Togli": atlas.unpin()
			g.save()
			choose({}))
		act.name = "Act"
		act.custom_minimum_size = Vector2(124,62)
		act.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var hot = g.style("6a2b1a")
		hot.border_color = Color("e0b26a")
		act.add_theme_stylebox_override("normal",hot)
		line.add_child(act)
