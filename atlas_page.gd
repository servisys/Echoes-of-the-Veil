extends PanelContainer

# The map on the whole screen. One finger moves it, two change the distance,
# a touch on a symbol says what it is. Nothing here moves the hero.
const Emblem = preload("res://emblem.gd")
const Folio = preload("res://folio.gd")
const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const MIST = preload("res://atlas_mist.gdshader")
const FOLDER := "res://assets/atlas/%s.webp"
const NIGHT := Color("0b090b")
const GOLD := Color("ffdf9e")
const TEAL := Color("7df0dc")
const NEAREST := 26.
const FARTHEST := 5.2
# The mainland is wide: one may step further back.
const WIDEST := 3.4
const SLACK := 12.
# Cells of the mist on the picture of the world.
const WIDE := Vector2i(128,59)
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
var pins := []
var chosen := {}
var fingers := {}
var travelled := 0.
var pressed := false
var clock := 0.
var goal := Vector3.INF
var here := Vector3.ZERO

static func open(game,book):
	game.close()
	game.reset_touch()
	var page = load("res://atlas_page.gd").new()
	page.g = game
	page.atlas = book
	page.name = "Atlas"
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
	goal = find_goal()
	var side: Vector2 = g.deck.margin if g.skin.arranged==1 else Vector2.ZERO
	for spec in [["AtlasWorld","image-size-select-actual","Mondo",true],["AtlasRegion","map-marker-path","Regione",false]]:
		var b := Emblem.new()
		b.name = spec[0]
		b.symbol = "compass-rose" if spec[3] else spec[1]
		b.caption = spec[2]
		b.tooltip_text = spec[2]
		b.side = 70.
		b.pressed.connect(look.bind(spec[3]))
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
	desk.resized.connect(move.bind(Vector2.ZERO))
	# The valley behind the page need not be drawn.
	get_viewport().disable_3d = true
	look(false)

func _exit_tree():
	get_viewport().disable_3d = false

func find_goal() -> Vector3:
	if g.descent.level or g.archive.inside(g) or g.cloister.inside(g) or g.raid.on():
		return Vector3.INF
	var at: Vector3 = g.satchel.SITES[g.satchel.destination] if g.satchel.destination>=0 else g.waypoint()
	return Vector3.INF if at.distance_to(g.hero.position)<1. else atlas.surface(g,at)

# The whole world, or the stretch where the hero stands.
func look(world: bool,at:=Vector3.INF):
	whole = world
	choose({})
	if whole:
		scale_ = cover()
		middle = atlas.globe(here)
	else:
		var to: Vector3 = here if at==Vector3.INF else at
		space = atlas.space_at(to)
		middle = Vector2(to.x,to.z)
		scale_ = [8.,11.,11.,11.,11.,6.,6.,6.,6.][space]
	for i in 2:
		tabs[i].lit = whole==(i==0)
		tabs[i].on = false
		tabs[i].tint = Color("a8752f") if tabs[i].lit else Color("4d4038")
		tabs[i].queue_redraw()
	pictures.clear()
	for name_ in (["mondo"] if whole else atlas.SPACES[space][0]):
		pictures[name_] = load(FOLDER%name_)
	veil()
	move(Vector2.ZERO)

func cover() -> float:
	return maxf(.05,maxf(desk.size.x/atlas.WORLD.x,desk.size.y/atlas.WORLD.y))

func extent() -> Rect2:
	return Rect2(Vector2.ZERO,atlas.WORLD) if whole else atlas.bounds(space)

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

func move(by: Vector2,zoom:=1.,around:=Vector2.INF):
	if desk.size.x<8.:
		return
	middle -= by/scale_
	if zoom!=1.:
		var fixed := to_map(around)
		var low := cover() if whole else (WIDEST if space==0 or space>=atlas.MONTE else FARTHEST)
		scale_ = clampf(scale_*zoom,low,cover()*3. if whole else NEAREST)
		middle += fixed-to_map(around)
	if whole:
		scale_ = maxf(scale_,cover())
	# Never lose the paper from sight.
	var box := extent()
	var half := desk.size*.5/scale_
	for axis in 2:
		var low: float = box.position[axis]+half[axis]
		var high: float = box.end[axis]-half[axis]
		middle[axis] = clampf(middle[axis],low,high) if low<high else box.get_center()[axis]
	var m: ShaderMaterial = mist.material
	m.set_shader_parameter("from",(to_map(Vector2.ZERO)-box.position)/box.size)
	m.set_shader_parameter("span",desk.size/scale_/box.size)
	gather()
	art.queue_redraw()
	over.queue_redraw()

# ------------------------------------------------------------------ mist

func veil():
	var img: Image
	if whole:
		img = Image.create_empty(WIDE.x,WIDE.y,false,Image.FORMAT_L8)
		var unit: float = atlas.WORLD.x/WIDE.x
		var clear := PackedVector2Array()
		for s in atlas.SPACES.size():
			for row in atlas.SPACES[s][2]:
				if not atlas.touched(s,row):
					continue
				var z: float = atlas.SPACES[s][1]+(row+.5)*atlas.CELL
				clear.append(atlas.globe(Vector3(-470. if s==atlas.MONTE else 0.,0,z)))
				if s==0 and z>39. and z<62. and atlas.lit(0,row,38):
					clear.append(atlas.globe(Vector3(46,0,z)))
				if s==0 and row%3==0:
					for column in [2,7,12,17,22,27,40,45,50,55,60,65]:
						if atlas.lit(0,row,column):
							clear.append(atlas.globe(Vector3((column+.5)*atlas.CELL-atlas.HALF,0,z)))
		for y in WIDE.y:
			for x in WIDE.x:
				var at := Vector2(x+.5,y+.5)*unit
				var near := INF
				for c in clear:
					near = minf(near,at.distance_squared_to(c))
				# The world beyond is a shadow in the mist, not a black hole.
				img.set_pixel(x,y,Color(1,1,1)*maxf(.3,smoothstep(165.,60.,sqrt(near))))
	else:
		var rows: int = atlas.SPACES[space][2]
		var from: int = 0 if space in [0,atlas.MONTE] else (int((atlas.DAWN.x+atlas.HALF)/atlas.CELL) if space>=atlas.ALBA else atlas.ASIDE)
		var many: int = int(atlas.PEAK.y/atlas.CELL) if space==atlas.MONTE else atlas.COLUMNS-2*from
		img = Image.create_empty(many,rows,false,Image.FORMAT_L8)
		for row in rows:
			for column in many:
				img.set_pixel(column,row,Color.WHITE if atlas.lit(space,row,column+from) else Color.BLACK)
	var m: ShaderMaterial = mist.material
	m.set_shader_parameter("known",ImageTexture.create_from_image(img))
	m.set_shader_parameter("cells",Vector2(26,12) if whole else Vector2(img.get_width(),atlas.SPACES[space][2]))

# ------------------------------------------------------------------ signs

# What can be touched, the weightier first; names that would overlap wait
# until one looks closer.
func gather():
	pins.clear()
	if whole:
		for i in atlas.REGIONS.size():
			var r: Array = atlas.REGIONS[i]
			var open_: bool = atlas.visited(i)
			pins.append({"at":to_screen(r[6]),"icon":r[4] if open_ else "help-circle","tint":"8a6a3f" if open_ else "3a3436","title":r[0] if open_ else "Terra sconosciuta","line":"Tocca di nuovo per guardarla da vicino." if open_ else "Nessuno ci ha ancora messo piede.","side":60. if open_ else 40.,"weight":9 if open_ else 1,"region":i if open_ else -1,"dim":not open_})
	else:
		for p in atlas.PLACES:
			if p[1]==space and atlas.known(p[2]):
				pins.append({"at":place_of(p[2]),"icon":p[3],"tint":p[4],"title":p[0],"line":p[5],"side":46.,"weight":p[6],"spot":p[2]})
		var stops: Array = atlas.stops()
		for i in stops.size():
			var s: Array = stops[i]
			var boat: bool = s[2]=="barca"
			if atlas.space_at(s[1])==space and atlas.known(s[1]) and g.ride.open(g,i):
				pins.append({"at":place_of(s[1]),"icon":s[2],"tint":"3f7f8a" if boat else "8a6236","title":"Barca" if boat else "Carro","line":"%s • Da qui parte %s."%[s[0],"la barca" if boat else "il carro"],"side":36.,"weight":5,"spot":s[1]})
	pins.sort_custom(func(a,b): return a.weight>b.weight)
	var taken := []
	var spoken := []
	for pin in pins:
		var half: float = pin.side*.5
		var disc := Rect2(pin.at-Vector2(half,half),Vector2(half,half)*2.)
		# The strip of the heading stays free.
		pin.shown = pin.at.y>92.+half and not taken.any(func(other): return other.get_center().distance_to(pin.at)<(other.size.x*.5+half)*.72)
		pin.named = false
		if not pin.shown:
			continue
		var wide := BOLD.get_string_size(pin.title,HORIZONTAL_ALIGNMENT_LEFT,-1,20 if whole else 18).x
		var words := Rect2(pin.at.x-wide*.5,pin.at.y+half+1.,wide,20.)
		pin.named = not pin.get("dim",false) and not (taken+spoken).any(func(box): return box.intersects(words))
		taken.append(disc)
		if pin.named:
			spoken.append(words)

func draw_art():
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

func draw_pins():
	for i in range(pins.size()-1,-1,-1):
		var pin: Dictionary = pins[i]
		if not pin.shown:
			continue
		var r: float = pin.side*.5
		var box := Rect2(pin.at-Vector2(r,r),Vector2(r,r)*2.)
		var tint := Color(pin.tint)
		var dim: bool = pin.get("dim",false)
		for k in 2:
			over.draw_texture_rect_region(Emblem.SHEET,box,Rect2(k*256.,Emblem.LOW,256,256),(Color(.6,.57,.55) if dim else Color(1.05,1.,.92)) if k==0 else tint.darkened(.35))
		var ink := Color("8d857b") if dim else tint.lerp(Color("fff0cd"),.78)
		if pin.icon in ["carro","barca"]:
			vehicle(over,pin.at,r*.052,pin.icon,ink)
		else:
			over.draw_texture_rect_region(Emblem.SHEET,Rect2(pin.at-Vector2(r,r)*.68,Vector2(r,r)*1.36),Emblem.piece(pin.icon).grow(-4),ink)
		if chosen and chosen.get("title")==pin.title and chosen.get("icon")==pin.icon:
			over.draw_texture_rect_region(Emblem.SHEET,box.grow(r*.1),Rect2(512,Emblem.LOW,256,256),Color("ffd27a"))
		if pin.named:
			letters(over,BOLD,pin.at+Vector2(0,r+17.),pin.title,20 if whole else 18,Color("ffeecb"))
	# Which land this is, and where in it one stands.
	over.draw_polygon([Vector2.ZERO,Vector2(desk.size.x,0),Vector2(desk.size.x,112),Vector2(0,112)],[Color(NIGHT,.94),Color(NIGHT,.94),Color(NIGHT,0.),Color(NIGHT,0.)])
	var head := "Il mondo" if whole else String(atlas.REGIONS[atlas.region_of(space,middle.y)][0])
	letters(over,TITLE,Vector2(desk.size.x*.5,46.),head,34,Color("f3dcae"))
	letters(over,BOLD,Vector2(desk.size.x*.5,74.),"Sei qui: "+atlas.title(atlas.area_of(g))[0],19,Color("cdbf9f"))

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
	if on_page(goal):
		var where := place_of(goal)
		var at := edge(where)
		live.draw_arc(at,13.+14.*beat,0,TAU,32,Color(GOLD,.7*(1.-beat)),2.,true)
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
		live.draw_arc(at,16.+20.*beat,0,TAU,36,Color(1,1,1,.75*(1.-beat)),2.5,true)
		live.draw_circle(at,17.,Color("120d10d0"),true,-1,true)
		live.draw_arc(at,17.,0,TAU,36,Color("f6e3b8"),2.2,true)
		var turn: float = -g.hero.rotation.y if at==where else Vector2.UP.angle_to(where-at)
		var arrow := PackedVector2Array()
		for p in [Vector2(0,-12),Vector2(8.5,9),Vector2(0,4),Vector2(-8.5,9)]:
			arrow.append(at+p.rotated(turn))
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
				travelled = 0.
			elif pressed:
				pressed = false
				if travelled<SLACK:
					touch(event.position)
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			move(Vector2.ZERO,1.15 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1./1.15,event.position)
	elif event is InputEventMouseMotion and pressed:
		drag(event.relative)

func drag(by: Vector2):
	var before := travelled
	travelled += by.length()
	if travelled>=SLACK:
		move(by if before>=SLACK else by.normalized()*(travelled-SLACK))

func touch(at: Vector2):
	var best := {}
	var gap := 40.
	for pin in pins:
		if pin.shown and at.distance_to(pin.at)<maxf(gap if best.is_empty() else 0.,minf(gap,pin.side*.7)):
			best = pin
			gap = at.distance_to(pin.at)
	if best and whole and best.region>=0:
		if chosen.get("title")==best.title:
			var r: Array = atlas.REGIONS[best.region]
			look(false,here if atlas.space_at(here)==r[1] and atlas.region_of(r[1],here.z)==best.region else r[5])
			return
	if best.is_empty():
		# The goal and one's own sign can be asked as well.
		if on_page(goal) and at.distance_to(edge(place_of(goal)))<34.:
			best = {"icon":"star-four-points","tint":"a8752f","title":g.quest.chapter if g.quest.chapter else "La tua meta","line":g.words(g.quest.instruction),"spot":goal,"goal":true}
		elif atlas.marked and on_page(atlas.mark) and at.distance_to(edge(place_of(atlas.mark))-Vector2(0,14))<34.:
			best = {"icon":"map-marker-path","tint":"2f8f86","title":"Il tuo segno","line":"La bussola lo mostra in turchese.","spot":atlas.mark}
		elif not whole and not chosen:
			var p := to_map(at)
			var spot := Vector3(p.x,0,p.y)
			if atlas.known(spot) and (absf(p.x)<14. or space>=atlas.ALBA and absf(p.x)<206. and absf(p.y-atlas.Reame.MIDDLES[space-atlas.ALBA].z)<166. or space==atlas.MONTE and p.x>-600. and p.y>-36. and p.y<112. and not g.land.terra.sheer(p.x,p.y) or space==0 and (atlas.Ridge.upon(spot) and p.x<55. or atlas.Lande.outside(spot) and absf(p.x)<326. and (p.y>-38. and p.y<114. or p.y>-147. and p.y< -54. or p.y>129. and p.y<187.))):
				best = {"icon":"map-marker-path","tint":"2f8f86","title":"Un punto del monte" if space==atlas.MONTE else "Un punto lontano" if space>=atlas.ALBA else "Un punto della strada" if absf(p.x)<14. else "Un punto delle terre aperte","line":"Lascia un segno per ritrovarlo.","spot":spot,"free":true}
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
	if what.get("region",-1)>=0:
		verb = "Guarda"
	elif what.has("spot") and not what.get("goal",false):
		verb = "Togli" if atlas.marked and atlas.mark.distance_to(Vector3(what.spot.x,0,what.spot.z))<1. else "Segna"
	if verb:
		var act = g.button(verb,func():
			match verb:
				"Guarda": touch(chosen.at)
				"Segna": atlas.pin(what.spot)
				"Togli": atlas.unpin()
			if verb!="Guarda":
				g.save()
				choose({}))
		act.name = "Act"
		act.custom_minimum_size = Vector2(124,62)
		act.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var hot = g.style("6a2b1a")
		hot.border_color = Color("e0b26a")
		act.add_theme_stylebox_override("normal",hot)
		line.add_child(act)
