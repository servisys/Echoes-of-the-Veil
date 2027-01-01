extends Control

# The slots of the ordered screen, filled by the player as in World of
# Warcraft: two rows of twelve on the computer, two rows of six on a phone.
# Any ability goes into any slot. On the computer one drags with the mouse, on
# a phone one holds a slot (or opens the page from Opzioni, Combattimento) and
# drags with the finger. Each class keeps its own, and the two screens theirs.
#
# An ability is known here by a name that never changes ("scudata", "arte1",
# "interrompi"), never by the key that plays it.
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const Icons = preload("res://spell_icons.gd")
const Rounds = preload("res://rounds.gd")
const Kits = preload("res://war_kits.gd")
const DEVICE := ["pc","tel"]
const ROWS := 2
const WIDE := [12,6]
const BOX := [40.,83.]
const GAP := [3.,6.]
# The digits of an Italian keyboard, by place: after 0 come ' and ì.
const DIGITS := [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_MINUS,KEY_EQUAL]
const SIGNS := ["1","2","3","4","5","6","7","8","9","0","'","ì"]
# name: key it plays, title, symbol, colour, what it does
const PLAIN := {
	"interrompi":[KEY_V,"Interrompi","hammer","ffd24a","Spezza ciò che il nemico scelto sta lanciando, quando la sua barra è gialla. Se non lancia nulla è sprecato."],
	"schiva":[KEY_L,"Schiva","run-fast","7fa8ff","Uno scatto fuori dalla terra che brucia."],
	"tonico":[KEY_H,"Tonico","bottle-tonic-plus","ff6a5a","Bevi e recuperi vita."],
	"arma":[KEY_U,"Arma","sword","e0d8c8","Comincia o smetti di colpire con l’arma. Colpisce da sola."],
	"salta":[KEY_SPACE,"Salta","feather","a8e0c0","Un salto."],
	"cavalca":[KEY_X,"Cavalca","horseshoe","c89a62","Chiami o lasci la cavalcatura."],
	"muta":[KEY_R,"Muta","paw","d25a74","Prendi l’altra tua forma."]}
# What the slots hold before anybody has touched them: the lower row first,
# then the upper one. What is not learnt yet leaves its slot empty.
const FIRST := {
	"guerriero":{"pc":["scudata","parata","affondo","contrattacco","interrompi","provoca","guardia","spazzata","arte1","arte2","","tonico","arte0","arte3","grido","schiva","arma","salta","cavalca"],
		"tel":["scudata","tonico","parata","interrompi","contrattacco","affondo","guardia","schiva","arte1","provoca","spazzata","arte3"]},
	"mago":{"pc":["g_fuoco","g_gelo","g_arcano","lancia","interrompi","memoria","specchio","agnello","arte1","doppia","","tonico","arte0","arte3","arte2","schiva","arma","salta","cavalca"],
		"tel":["lancia","tonico","g_fuoco","interrompi","g_gelo","g_arcano","specchio","schiva","memoria","agnello","arte1","doppia"]},
	"negromante":{"pc":["assalto","lama","guardiano","spettro","interrompi","sacrificio","cerchia","tributo","arte0","armata","","tonico","arte1","arte3","arte2","schiva","arma","salta","cavalca"],
		"tel":["assalto","tonico","lama","interrompi","guardiano","spettro","cerchia","schiva","sacrificio","tributo","arte0","armata"]}}
var g
var d:
	get: return g.duel
var clock := 0.
var due := 0.
var shown := []
var placed := []
# Where each slot stands, in the units of the screen.
var spots: Array[Rect2] = []
var flash := {}
# The page with all the abilities.
var book := false
var page := Rect2()
var entries := []
var buttons_ := []
# What is being carried: name, slot it comes from (-1 from the page), finger.
var carry := {}
var point := Vector2.ZERO
# The slot under a finger that may become a long hold.
var hold := {}
var hovered := -1
var hovering := 0.
var over := Control.new()

func setup(game):
	g = game
	name = "SpellBars"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.hud.add_child(self)
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	over.draw.connect(paint_over)
	add_child(over)
	hide()

func phone() -> bool: return g.skin.arranged==1
func mode() -> int: return 1 if phone() else 0
func count() -> int: return WIDE[mode()]*ROWS

# ------------------------------------------------------ what is in the slots

# Only what can be an arrangement: another version may have written it.
static func sane(rows) -> Dictionary:
	var out := {}
	if not rows is Dictionary:
		return out
	for who in rows:
		if not who is String or not rows[who] is Dictionary:
			continue
		for i in 2:
			var one = rows[who].get(DEVICE[i])
			if one is Array and one.size()==WIDE[i]*ROWS and one.all(func(x): return x is String and x.length()<24):
				var met = rows[who].get(DEVICE[i]+"_viste",[])
				out.get_or_add(who,{})[DEVICE[i]] = one.duplicate()
				out[who][DEVICE[i]+"_viste"] = met.filter(func(x): return x is String and x.length()<24) if met is Array else []
	return out

func key_of(id: String) -> int:
	if PLAIN.has(id):
		return PLAIN[id][0]
	if id.begins_with("arte"):
		return KEY_5+int(id.trim_prefix("arte"))
	var kit: Dictionary = d.kit(g)
	if kit.J[Kits.ID]==id: return KEY_J
	if kit.K[Kits.ID]==id: return KEY_K
	for i in kit.arts.size():
		if kit.arts[i][Kits.ID]==id: return d.BAR[i]
	return 0

# Everything this character can do now, in the order of the page.
func owned() -> Array:
	var kit: Dictionary = d.kit(g)
	var list := []
	for r in [kit.J,kit.K]+kit.arts:
		if g.path.level()>=r[Kits.LV]:
			list.append(r[Kits.ID])
	for i in 7:
		if g.arts.spec(g,i) and d.known(g,KEY_5+i) and (i<3 or g.craft.offers(i)):
			list.append("arte%d"%i)
	for id in PLAIN:
		if {"cavalca":g.ride.offered(g) and not d.trial,"muta":g.path.curse>0}.get(id,d.known(g,PLAIN[id][0])):
			list.append(id)
	return list

func mine() -> Array:
	var who: String = g.path.vocation
	var kind: String = DEVICE[mode()]
	var all: Dictionary = d.bars.get_or_add(who,{})
	if not all.has(kind):
		var empty := []
		empty.resize(count())
		empty.fill("")
		all[kind] = empty
		all[kind+"_viste"] = []
	var row: Array = all[kind]
	# What has just been learnt takes its usual slot, or the first free one. What
	# the player took away stays away.
	var met: Array = all[kind+"_viste"]
	var first: Array = FIRST.get(who,{}).get(kind,[])
	for id in owned():
		if id in met:
			continue
		met.append(id)
		if id in row:
			continue
		var usual := first.find(id)
		if usual<0 or row[usual]:
			usual = -1
			# Never in the slot that waits for an ability still to be learnt.
			for i in row.size():
				if not row[i] and (i>=first.size() or not first[i] or first[i] in met) and not PLAIN.has(id):
					usual = i
					break
		if usual>=0:
			row[usual] = id
	return row

func again():
	d.bars.erase(g.path.vocation)
	keep()

func keep():
	shown = []
	if not d.trial:
		g.save()

func put(id: String,to: int,from:=-1):
	var row := mine()
	var was: String = row[to]
	if from>=0:
		row[from] = was
	else:
		# One ability, one slot.
		var old := row.find(id)
		if old>=0: row[old] = was
	row[to] = id
	keep()

# ----------------------------------------------------------------- the look

func title(id: String) -> String:
	return PLAIN[id][1] if PLAIN.has(id) else d.label(g,key_of(id))

func face(id: String) -> Array:
	if PLAIN.has(id):
		return [id,PLAIN[id][2],Color(PLAIN[id][3])]
	if id.begins_with("arte"):
		var plan: Array = g.arts.spec(g,int(id.trim_prefix("arte")))
		return [Icons.ARTS.get(plan[0],""),plan[2],Color(plan[3])] if plan else ["","star",Color("8a7a66")]
	var r: Array = d.row(g,key_of(id))
	return [r[Kits.ID],r[Kits.ICON],Color(r[Kits.TINT])]

func what(id: String) -> String:
	if PLAIN.has(id):
		return PLAIN[id][4]
	if id.begins_with("arte"):
		var plan: Array = g.arts.spec(g,int(id.trim_prefix("arte")))
		return plan[6] if plan else ""
	return d.row(g,key_of(id))[Kits.WHAT]

# How a slot looks now: seconds left, part of the rest, colour, lit, number.
func state(id: String) -> Array:
	var key := key_of(id)
	var left := 0.
	var full := 1.
	var why := ""
	var n := -1
	match id:
		"interrompi":
			left = g.parry_wait
			full = d.INTERRUPT
		"schiva":
			left = g.dash
			full = d.DODGE_REST
		"tonico":
			left = g.satchel.wait
			full = g.satchel.THIRST
			n = g.satchel.tonics
			why = "vuoto" if n<=0 else ""
		"arma","salta","cavalca","muta":
			why = "vuoto" if g.buttons[key].disabled else ""
		_:
			if id.begins_with("arte"):
				left = d.Lore.rest(g,key)
				full = g.arts.full(g,key-KEY_5)
				why = d.art_check(g,key) if left<=0. else ""
			elif key==KEY_K and d.worldly(g,key):
				left = g.echo
				full = 4.
				why = "" if g.echo>0. or g.echo_available() else "vuoto"
			else:
				left = d.waits(g,key)
				full = d.full_wait(g,key)
				if left>=99.:
					left = 0.
					why = "vuoto"
				elif left<=0.:
					why = d.check(g,key,true)
	var shade := Color.WHITE
	if left>.05 or "insufficiente" in why or why.begins_with("Serve "):
		shade = Color(.55,.58,.8) if left<=.05 else Color(.62,.62,.66)
	elif "lontano" in why or "Non lo vedi" in why or "Girati" in why:
		shade = Color(1.,.42,.38)
	elif why and not "Scegli" in why and not "Fermati" in why:
		shade = Color(.42,.42,.45)
	var part := clampf(left/maxf(full,.1),0.,1.) if left>.05 else 0.
	if part<=0. and not PLAIN.has(id) and d.gcd>.05 and d.pause_of(g,key)>0.:
		# The breath between two acts: a shade that goes round, without a number.
		part = clampf(d.gcd/d.PAUSE,0.,1.)
		left = 0.
	var lit: bool = d.fighting and key!=0 and (d.advised==key or d.rowed(g,key) and d.free_(g,key)) and left<=.05
	return [ceili(left) if left>=1. else (.1 if left>.05 else 0.),ceili(part*Icons.STEPS),shade,lit,n]

func hint(i: int) -> String:
	if phone():
		return ""
	var id: String = mine()[i]
	if i>=WIDE[0] and id in ["schiva","arma","salta","cavalca","muta"]:
		return {"schiva":"Ctrl","arma":"T","salta":"Spaz","cavalca":"X","muta":"R"}[id]
	return SIGNS[i] if i<WIDE[0] else "M"+SIGNS[i-WIDE[0]]

func lay():
	var now := [size,mode(),g.deck.margin]
	if now==placed:
		return
	placed = now
	spots.clear()
	var box: float = BOX[mode()]
	var gap: float = GAP[mode()]
	var many: int = WIDE[mode()]
	var wide := many*box+(many-1)*gap
	var left: float = size.x-g.deck.margin.y-14.-wide if phone() else (size.x-wide)*.5
	var low := size.y-(16. if phone() else 12.)-box
	for row in ROWS:
		for i in many:
			# On a phone the first ones lie under the thumb, at the right.
			var x: int = many-1-i if phone() else i
			spots.append(Rect2(left+x*(box+gap),low-row*(box+gap),box,box))
	shown = []

func field() -> Rect2:
	return spots[0].merge(spots[-1]) if spots else Rect2()

func usable() -> bool:
	return d.on and d.neat(g) and not g.panel and not g.spirit and not g.archive.inside(g) and not g.ride.passive()

func _process(dt):
	clock += dt
	var was := visible
	visible = usable()
	if not visible:
		if was: shut()
		return
	lay()
	for i in flash.keys():
		flash[i] -= dt
		if flash[i]<=0.: flash.erase(i)
	if hold and phone() and not book and not d.fighting and Time.get_ticks_msec()-hold.when>550:
		hold = {}
		open()
	if not phone() and not carry:
		var at := slot_at(get_global_mouse_position())
		hovering = hovering+dt if at==hovered and at>=0 else 0.
		hovered = at
	due -= dt
	if due>0.:
		return
	due = .066
	var now := [book,hovered,flash.keys(),carry.get("id",""),g.path.level()]
	for id in mine():
		now.append([id]+state(id) if id else 0)
	if now!=shown:
		shown = now
		queue_redraw()
	over.queue_redraw()

# The sixth of the small buttons in the corner: the others are those of the game.
func corner() -> Rect2:
	return Rect2(size.x-98.,size.y-36.,88.,26.)

func letters(on: CanvasItem,at: Vector2,text: String,wide: float,pixels: int,tint: Color,align:=HORIZONTAL_ALIGNMENT_LEFT,font: Font=BOLD):
	on.draw_string_outline(font,at,text,align,wide,pixels,4 if pixels<18 else 7,Color(0,0,0,.95))
	on.draw_string(font,at,text,align,wide,pixels,tint)

func cell(on: CanvasItem,id: String,box: Rect2,key: String,s: Array,pressed:=false):
	var look := face(id)
	if pressed: box = box.grow(-box.size.x*.04)
	Icons.put(on,look[0],look[1],look[2],box,s[2])
	Icons.sweep(on,box,float(s[1])/Icons.STEPS,.68 if s[0]>0. else .45)
	var side := box.size.x
	if s[3]:
		var k := 2.5 if side<50. else 4.
		Rounds.frame(on,box.grow(k*.2),Color("ffe27a"),k)
		Rounds.frame(on,box.grow(k*1.2),Color(1.,.8,.3,.45),k)
	if s[0]>0.:
		letters(on,Vector2(box.position.x,box.get_center().y+side*.17),str(int(s[0])) if s[0]>=1. else "1",side,int(side*.48),Color("fff2c8"),HORIZONTAL_ALIGNMENT_CENTER)
	if key:
		letters(on,box.position+Vector2(0,side*.27),key,side-side*.09,int(side*.26),Color("f6ead0"),HORIZONTAL_ALIGNMENT_RIGHT)
	if s[4]>=0:
		letters(on,box.position+Vector2(0,side*.92),str(s[4]),side-side*.1,int(side*.3),Color("ffffff"),HORIZONTAL_ALIGNMENT_RIGHT)

func _draw():
	if not spots:
		return
	var row := mine()
	for i in spots.size():
		var box := spots[i]
		if not row[i] or carry and carry.from==i:
			Icons.empty(self,box)
			if hint(i) and not row[i]:
				letters(self,box.position+Vector2(0,box.size.x*.27),hint(i),box.size.x*.91,int(box.size.x*.26),Color("a89878"),HORIZONTAL_ALIGNMENT_RIGHT)
			continue
		cell(self,row[i],box,hint(i),state(row[i]),flash.has(i))
		if hovered==i and not carry:
			draw_rect(box.grow(-box.size.x*.05),Color(1,1,1,.14))
	# What one still has to learn, along the foot of the bars of the computer.
	if not phone():
		var f := field()
		var lv: int = g.path.level()
		var steps: Array = g.Path.THRESHOLDS
		var fill: float = float(g.path.xp()-steps[lv-1])/(steps[lv]-steps[lv-1]) if lv<steps.size() else 1.
		draw_rect(Rect2(f.position.x,f.end.y+3.,f.size.x,4.),Color("0a0706d0"))
		draw_rect(Rect2(f.position.x,f.end.y+3.,f.size.x*clampf(fill,0.,1.),4.),Color("8d5fd0"))

# ------------------------------------------------------------------ the page

func open():
	book = true
	carry = {}
	g.clear_attacks()
	shown = []

func shut():
	if book or carry:
		book = false
		carry = {}
		hold = {}
		shown = []
	over.queue_redraw()

const OTHER := {"attacca":"Attacca","difendi":"Difendi","segui":"Seguimi","tieni":"Fermi","concentra":"Tutti lì"}
func paint_over():
	entries.clear()
	buttons_.clear()
	if book:
		sheet()
	elif not phone():
		knob(corner(),"Magie",13,open)
	if book:
		pass
	elif hovered>=0 and hovering>.35 and mine()[hovered] and not carry:
		tip(mine()[hovered],spots[hovered])
	if carry:
		if slot_at(point)>=0:
			Rounds.frame(over,spots[slot_at(point)].grow(2.),Color("fff0b8"),3.)
		var side: float = BOX[mode()]*1.12
		var lift := Vector2(0,-side*.55) if phone() else Vector2.ZERO
		cell(over,carry.id,Rect2(point+lift-Vector2.ONE*side*.5,Vector2.ONE*side),"",[0.,0,Color.WHITE,false,-1])

func plate(box: Rect2):
	over.draw_rect(box,Color("17100bf5"))
	Rounds.frame(over,box,Color("b8914f"),2.)
	Rounds.frame(over,box.grow(-3.),Color("4a3820"),1.)

func knob(box: Rect2,text: String,pixels: int,does: Callable,lit:=false):
	over.draw_rect(box,Color("3a2a18") if not lit else Color("6b4a22"))
	Rounds.frame(over,box,Color("b8914f"),1.5)
	letters(over,Vector2(box.position.x,box.get_center().y+pixels*.35),text,box.size.x,pixels,Color("ffe3ae"),HORIZONTAL_ALIGNMENT_CENTER)
	buttons_.append([box,does])

func sheet():
	var tel := phone()
	var list := owned()
	var row := mine()
	var f := field()
	var side := 62. if tel else 30.
	var many := 2
	var wide := 372.
	var head := 34.
	if tel:
		# Only what is not in a slot yet: the rest is right below.
		list = list.filter(func(id): return not id in row)
		many = 6
		wide = f.size.x+32.
		head = 56.
	var step := Vector2((wide-32.)/many,side+(24. if tel else 4.))
	var lines := maxi(1,ceili(float(list.size())/many))
	var mates: bool = not d.squad.is_empty()
	var tall := head+lines*step.y+(18. if tel else 62.)+(34. if mates and not tel else 0.)+(50. if mates and tel else 0.)
	page = Rect2(f.end.x-wide+16.,f.position.y-tall-10.,wide,tall) if tel else Rect2(14.,minf(size.y-tall-110.,f.position.y-tall-6.),wide,tall)
	plate(page)
	var x := page.position.x+16.
	var y := page.position.y
	letters(over,Vector2(x,y+(37. if tel else 25.)),"Le altre tue magie" if tel else "Le tue magie",-1,25 if tel else 18,Color("ffdf9e"),HORIZONTAL_ALIGNMENT_LEFT,TITLE)
	if tel:
		knob(Rect2(page.end.x-116.,y+9.,104.,42.),"Fatto",22,shut)
		knob(Rect2(page.end.x-292.,y+9.,168.,42.),"Come all’inizio",19,again)
		if list.is_empty():
			letters(over,Vector2(x,y+head+40.),"Sono già tutte nelle caselle. Trascinane una su un’altra per scambiarle.",wide-32.,19,Color("e8dcc4"))
	for i in list.size():
		var at := Vector2(x+i%many*step.x,y+head+i/many*step.y)
		if tel: at.x += (step.x-side)*.5
		var box := Rect2(at,Vector2.ONE*side)
		if carry and carry.id==list[i] and carry.from<0:
			Icons.empty(over,box)
		else:
			cell(over,list[i],box,"",[0.,0,Color.WHITE,false,-1])
		if tel:
			letters(over,at+Vector2(-20.,side+17.),short(list[i]),side+40.,17,Color("f0e4cc"),HORIZONTAL_ALIGNMENT_CENTER)
		else:
			letters(over,at+Vector2(side+8.,side*.5+5.),title(list[i]),step.x-side-10.,15,Color("f0e4cc") if list[i] in row else Color("ffdf9e"))
		entries.append([box if tel else Rect2(at,Vector2(step.x-6.,side)),list[i],box])
	y += head+lines*step.y
	if mates:
		var w := (wide-32.-16.)/5.
		for i in d.ORDERS.size():
			knob(Rect2(x+i*(w+4.),y+(8. if tel else 2.),w,38. if tel else 24.),OTHER[d.ORDERS[i]],18 if tel else 13,d.command.bind(g,d.ORDERS[i]),d.order_==d.ORDERS[i])
		y += 50. if tel else 34.
	if not tel:
		letters(over,Vector2(x,y+14.),"Trascina un’icona in una casella. Fuori dalle caselle la togli.",wide-32.,13,Color("cdbd9c"))
		knob(Rect2(page.end.x-96.,y+24.,82.,26.),"Chiudi",15,shut)
		knob(Rect2(page.end.x-226.,y+24.,122.,26.),"Come all’inizio",15,again)

func short(id: String) -> String:
	var t := title(id)
	return t if t.length()<12 else (t.get_slice(" ",t.get_slice_count(" ")-1).capitalize() if t.begins_with("Glifo") or t.begins_with("Evoca") else t.get_slice(" ",0))

func tip(id: String,near_: Rect2):
	var words := what(id)
	var key := key_of(id)
	d.price(g)
	var price: String = d.hud.price_words(key).trim_prefix("   •   ") if not PLAIN.has(id) else ""
	var wide := 270.
	var tall := BOLD.get_multiline_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,wide-24.,14).y
	var box := Rect2(clampf(near_.get_center().x-wide*.5,10.,size.x-wide-10.),0,wide,tall+(56. if price else 38.))
	box.position.y = field().position.y-box.size.y-10.
	plate(box)
	letters(over,box.position+Vector2(12,23),title(id),wide-24.,18,Color("ffdf9e"))
	if price:
		letters(over,box.position+Vector2(12,41),price,wide-24.,14,Color("a8c8ff"))
	over.draw_multiline_string(BOLD,box.position+Vector2(12,59. if price else 41.),words,HORIZONTAL_ALIGNMENT_LEFT,wide-24.,14,-1,Color("efe3cb"))

# ------------------------------------------------------------- hand and mouse

func slot_at(at: Vector2) -> int:
	for i in spots.size():
		if spots[i].grow(GAP[mode()]*.5).has_point(at): return i
	return -1

func strike(i: int):
	if i<0 or i>=count() or book:
		return
	var id: String = mine()[i]
	if not id:
		return
	flash[i] = .12
	g.action(key_of(id))

# The digits of the keyboard, alone or with Maiusc.
func digit(event: InputEventKey) -> bool:
	var i := DIGITS.find(event.physical_keycode)
	if i<0 or not visible or phone():
		return false
	strike(i+(WIDE[0] if event.shift_pressed else 0))
	return true

func _input(event):
	if not visible or not g or g.skin.arranged==2:
		return
	var down := false
	var up := false
	var drag := false
	var id := -1
	if event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE and book:
		shut()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch:
		id = event.index
		down = event.pressed
		up = not event.pressed
	elif event is InputEventScreenDrag:
		id = event.index
		drag = true
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.device!=InputEvent.DEVICE_ID_EMULATION and not phone():
		down = event.pressed
		up = not event.pressed
	elif event is InputEventMouseMotion and event.device!=InputEvent.DEVICE_ID_EMULATION and not phone():
		drag = true
	if not (down or up or drag):
		return
	if event is InputEventScreenTouch and not phone():
		# A first finger on a computer: world.gd turns the screen into a phone's.
		return
	if carry and carry.finger==id:
		point = event.position
		over.queue_redraw()
		if up:
			drop(slot_at(point))
		get_viewport().set_input_as_handled()
		return
	if hold and hold.finger==id:
		if up:
			if hold.late and not book: strike(hold.slot)
			hold = {}
			if event is InputEventMouseButton: get_viewport().set_input_as_handled()
		elif drag and event.position.distance_to(hold.at)>(24. if phone() else 12.):
			if phone() and not book:
				hold = {}
			else:
				begin(hold.id,hold.slot,id,event.position)
			get_viewport().set_input_as_handled()
		return
	if not down:
		return
	var i := slot_at(event.position)
	for b in buttons_:
		if b[0].grow(3.).has_point(event.position):
			get_viewport().set_input_as_handled()
			b[1].call()
			return
	if book:
		for e in entries:
			if e[0].has_point(event.position):
				begin(e[1],-1,id,event.position)
				get_viewport().set_input_as_handled()
				return
		if i>=0 and mine()[i]:
			begin(mine()[i],i,id,event.position)
		if i>=0 or page.has_point(event.position):
			get_viewport().set_input_as_handled()
		return
	if i<0:
		return
	get_viewport().set_input_as_handled()
	if not mine()[i]:
		return
	# In a fight the finger plays at once. A click, and a finger in peace, play
	# when they leave the slot: they may be the beginning of a drag or of a hold.
	var late: bool = not phone() or not d.fighting
	hold = {"finger":id,"slot":i,"id":mine()[i],"at":event.position,"when":Time.get_ticks_msec(),"late":late}
	if not late: strike(i)

func begin(id: String,from: int,finger: int,at: Vector2):
	hold = {}
	carry = {"id":id,"from":from,"finger":finger}
	point = at
	shown = []

func drop(to: int):
	var it := carry
	carry = {}
	shown = []
	if to>=0:
		if to!=it.from: put(it.id,to,it.from)
	elif it.from>=0 and book:
		mine()[it.from] = ""
		keep()
