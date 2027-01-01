extends Control

const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const RANGE := 28.
const Emblem = preload("res://emblem.gd")
const LABELS := ["Auto","Eco","Para","Schiva","","","","Punta"]
const COLORS := ["eb984b","50d2ef","efc45c","85aeff","","","","f47c6d"]
# Kept small, so that the world stays in sight and other rows can stand above.
# TALL is what the bar takes from the bottom of the screen: whatever lies over
# it (hud_skin.gd, pool_bar.gd, duel_hud.gd) is measured from there.
const WIDTH := 48
# The spells of the masters: see duel_lore.gd.
const NEW0 := KEY_5+5
const NEW1 := KEY_5+6
const BOX := Vector2(44,46)
const STRIP := 50
const TALL := 72
# The cells shown: the path and the evolution add theirs once earned.
var cells := [0,1,2,3,4,5,6,7]
var wide := WIDTH*8
var selected := 0
var auto := false
var cooldown := 0.
var ring := MeshInstance3D.new()
var hovered := -1
var drawn := []
var last_xp := -1
var notice := ""
var notice_time := 0.
var loot_time := 0.
var loot_button: Button

# The key that opens the bag, where there is a keyboard.
func key() -> String:
	return "" if g.skin.arranged==1 else "   •   B"

func loot(title: String,count: int,quality: int):
	loot_button.text = title+key()+"\n"+("+%d argento"%count if count else "Argento al limite")
	loot_button.add_theme_color_override("font_color",Color(g.CharacterSheet.QUALITY_COLOR[quality]))
	loot_time = 5.

func found(title: String,line: String,quality: int):
	loot_button.text = title+key()+"\n"+line
	loot_button.add_theme_color_override("font_color",Color(g.loot.COLORS[quality]))
	loot_time = 6.
var g

func setup(game):
	g = game
	name = "BattleBar"
	loot_button = g.button("",func(): g.CharacterSheet.open(g,4))
	loot_button.name = "LootNotice"
	loot_button.hide()
	g.place(loot_button,14,259,268,67,0,0)
	g.place(self,-wide/2,-TALL,wide,TALL,.5,1.)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var mesh := TorusMesh.new()
	mesh.inner_radius = .79
	mesh.outer_radius = .86
	mesh.rings = 48
	mesh.ring_segments = 6
	ring.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ffc563")
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.hide()
	g.land.add_child(ring)
	mouse_exited.connect(func(): hovered = -1)

func clear():
	selected = 0
	auto = false
	ring.hide()

func valid(f) -> bool:
	return f!=null and is_instance_valid(f.actor) and f.actor.is_visible_in_tree() and not f.actor.is_queued_for_deletion() and g.near(f.actor.position,RANGE)

func current():
	if selected and (not g.party or g.duel.on) and not g.spirit:
		for f in g.foes.values():
			if valid(f) and f.actor.get_instance_id()==selected:
				return f
	if selected:
		clear()
	return null

func cycle(reverse:=false):
	var list := []
	for f in g.foes.values():
		if valid(f):
			list.append(f)
	if list.is_empty():
		clear()
		g.say("Nessun bersaglio entro 28 m")
		return
	list.sort_custom(func(a,b): return g.hero.position.distance_squared_to(a.actor.position)<g.hero.position.distance_squared_to(b.actor.position))
	var i := list.find(current())
	i = (list.size()-1 if reverse else 0) if i<0 else posmod(i+(-1 if reverse else 1),list.size())
	selected = list[i].actor.get_instance_id()

# With some slack the nearest enemy to a finger that missed them all.
func pick(point: Vector2,slack:=0.) -> bool:
	var found := false
	var beside := 0
	var gap := slack
	var best := INF
	for f in g.foes.values():
		if not valid(f):
			continue
		var center: Vector3 = f.actor.global_position+Vector3.UP*f.actor.scale.y
		if not g.camera.is_position_in_frustum(center):
			continue
		var pixel: Vector2 = g.camera.unproject_position(center)
		var h := maxf(22.,pixel.distance_to(g.camera.unproject_position(f.actor.global_position)))
		var offset := (point-pixel)/Vector2(.62*h,h*1.25)
		if offset.length_squared()<=1. and offset.length_squared()<best:
			best = offset.length_squared()
			selected = f.actor.get_instance_id()
			found = true
		elif point.distance_to(pixel)<gap:
			gap = point.distance_to(pixel)
			beside = f.actor.get_instance_id()
	if not found and beside:
		selected = beside
		return true
	return found

func activate(i: int):
	if g.party:
		# The host plays the key.
		var key: int = i if i>7 else [KEY_J,KEY_K,KEY_V,KEY_L,KEY_5,KEY_6,KEY_7,0][i]
		if key and not g.panel:
			g.action(key)
		return
	if g.panel or g.spirit or g.archive.inside(g):
		return
	# With nobody to strike the second key is the Echo of the story, learnt or not.
	if locked(i) and not (i==1 and g.duel.worldly(g,KEY_K)):
		g.say(promise(i))
		return
	match i:
		0:
			if g.duel.on:
				g.action(KEY_J)
				return
			if auto:
				auto = false
				return
			if not current():
				cycle()
			auto = current()!=null
		1: g.action(KEY_K)
		2: g.action(KEY_V)
		3: g.action(KEY_L)
		4,5,6: g.arts.use(g,i-4)
		7: cycle()
		KEY_8,KEY_9,NEW0,NEW1: g.arts.use(g,i-KEY_5)

func key_of(i: int) -> int:
	return i if i>7 else [KEY_J,KEY_K,KEY_V,KEY_L,KEY_5,KEY_6,KEY_7,0][i]

# Not learnt yet: the slow fight teaches the abilities a few at a time.
func locked(i: int) -> bool:
	return key_of(i)!=0 and g.duel.on and not g.duel.known(g,key_of(i))

func title(i: int) -> String:
	return g.duel.Lore.title(g,key_of(i))

func promise(i: int) -> String:
	var left: int = g.duel.wins(g,key_of(i))
	return title(i)+" • "+("La impari al primo nemico" if left<=0 else ("La impari vincendo il prossimo scontro" if left==1 else "La impari dopo altre %d vittorie"%left))

func tick(dt: float):
	loot_time = maxf(0.,loot_time-dt)
	notice_time = maxf(0.,notice_time-dt)
	cooldown = maxf(0.,cooldown-dt)
	g.satchel.wait = maxf(0.,g.satchel.wait-dt)
	var f = current()
	if f and auto and not g.duel.on and g.strike<=.00001 and g.rest_left<=.00001 and g.roll<=0 and g.hero.brace<=.12 and g.near(f.actor.position,g.melee_radius()):
		g.strike = 0.
		g.attack(false)

func refresh():
	var xp: int = g.path.xp()
	if last_xp>=0 and xp>last_xp and not g.party:
		notice = "+%d PE"%(xp-last_xp)
		if g.path.level()>g.Path.THRESHOLDS.bsearch(last_xp,false):
			notice += "   •   Livello %d"%g.path.level()+("   •   Nuovi talenti!" if g.path.available()>0 else "")
			if g.vite.calls(g).any(func(c): return c[0].tales.TALES[c[1]].level==g.path.level()):
				notice += "   •   Qualcuno ti cerca: vedi il Diario"
		notice_time = 3.
	last_xp = xp
	var open: bool = (not g.party or g.duel.on and g.path.job>=0) and not g.spirit and not g.archive.inside(g) and not g.panel
	visible = open and not g.skin.touch and not g.duel.neat(g)
	measure()
	loot_button.visible = open and loot_time>0
	var f = current()
	ring.visible = f!=null and open
	if ring.visible:
		ring.position = f.actor.position+Vector3.UP*.1
		ring.scale = Vector3.ONE*clampf(f.actor.scale.x,.85,1.6)
		ring.material_override.albedo_color = Color("ff7452" if auto else "ffc563")
	if visible:
		var now := sight()
		if now!=drawn:
			drawn = now
			queue_redraw()

# All that _draw reads. Drawing the bar anew costs a browser hundreds of small
# buffers, so it happens only when something on it changes.
func sight() -> Array:
	var now := [wide,last_xp,g.path.level(),g.path.available(),g.path.progress(),g.path.job,notice if notice_time>0 else "",hovered,auto,g.encounter.can_parry,g.arts.power>=0,g.pool.hint,g.duel.on]
	if g.duel.on:
		now.append(g.duel.advised)
		now.append(g.duel.answer(g))
		for key in [KEY_J,KEY_K]:
			now.append([g.duel.label(g,key),g.duel.hud.tint_of(key),g.duel.worldly(g,key)] if g.path.job>=0 else null)
	for i in cells:
		var slot: int = i-KEY_5 if i>7 else (i-4 if i in [4,5,6] else -1)
		var left := waiting(i,slot)
		now.append(snappedf(left,.1) if left>.05 else 0.)
		now.append(locked(i))
		if slot>=0:
			now.append(g.arts.spec(g,slot))
	return now

func waiting(i: int,slot: int) -> float:
	if i==2 and g.duel.on and g.duel.answer(g)=="Isola":
		return 0.
	return g.arts.wait(g,slot) if slot>=0 else [g.strike,g.echo,g.parry_wait,g.dash,0.,0.,0.,0.][i]

func press(at: Vector2):
	if at.y>=STRIP:
		if not g.party:
			g.CharacterSheet.open(g,3)
	else:
		activate(cell(at.x))

func _gui_input(event):
	if event is InputEventMouseMotion:
		hovered = cell(event.position.x)
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and event.device!=InputEvent.DEVICE_ID_EMULATION:
		press(event.position)
		accept_event()

func cell(x: float) -> int:
	return cells[clampi(int(x/WIDTH),0,cells.size()-1)]

func measure():
	var now := [0,1,2,3,4,5,6]
	for key in [KEY_8,KEY_9,NEW0,NEW1]:
		if g.craft.offers(key-KEY_5):
			now.append(key)
	now.append(7)
	if now!=cells:
		cells = now
		wide = WIDTH*cells.size()
		g.skin.widen(wide)

func about(key: int) -> String:
	var plan: Array = g.arts.spec(g,key-5)
	return "%s • %s  %s"%[digit(key),plan[1],plan[6]]

# After 9 come 0 and the key on its right.
static func digit(n: int) -> String:
	return str(n) if n<10 else ("0" if n==10 else "'")

# The symbol of an art, from the sheet of the menus.
func rune(slot: int,c: Color,on: CanvasItem=self):
	emblem(g.arts.spec(g,slot)[2],c,on)

func emblem(id: String,c: Color,on: CanvasItem=self):
	on.draw_texture_rect_region(Emblem.SHEET,Rect2(-17,-17,34,34),Emblem.piece(id),c)

func _get_tooltip(at: Vector2) -> String:
	if at.y>=STRIP:
		return "Apri i talenti • "+g.path.progress()
	var i := cell(at.x)
	if locked(i):
		return promise(i)
	if i>7:
		return about(i-KEY_5+5)
	return ["1 o clic destro • Attacco automatico sul bersaglio","2 • Seconda abilità della classe. Senza nemici, Eco" if g.duel.on else "2 • Eco ad area","3 • Interrompe il canto del nemico. Se nessuno canta, isola uno di quelli che non stai colpendo" if g.duel.on else "3 • Para al lampo dorato","Ctrl o 4 • Schiva nella direzione di marcia",about(5),about(6),about(7),"Tab • Cambia bersaglio. Esc lo rimuove."][i]

# Also drawn by the touch controls, on their own canvas.
# In the slow fight the first two symbols belong to the class.
func mark(i: int,c: Color):
	if g.duel.on and i<2 and g.path.job>=0 and not g.duel.worldly(g,[KEY_J,KEY_K][i]):
		emblem(g.duel.Lore.main_(g,[KEY_J,KEY_K][i])[1],c)
	else:
		icon(i,c)

func icon(i: int,c: Color,on: CanvasItem=self):
	match i:
		0:
			on.draw_colored_polygon(PackedVector2Array([Vector2(-7,4),Vector2(7,-12),Vector2(15,-15),Vector2(12,-7),Vector2(-4,8)]),c)
			on.draw_line(Vector2(-12,0),Vector2(0,12),c,3,true)
			on.draw_line(Vector2(-5,5),Vector2(-13,13),c,4,true)
		1:
			for j in 3:
				on.draw_arc(Vector2.ZERO,5+j*5,j*.8,5.1+j*.8,28,c,2.4,true)
		2:
			on.draw_colored_polygon(PackedVector2Array([Vector2(-13,-10),Vector2(0,-14),Vector2(13,-10),Vector2(11,5),Vector2(0,15),Vector2(-11,5)]),c)
			on.draw_line(Vector2(0,-10),Vector2(0,10),Color("59442b"),3)
		3:
			for x in [-10,1]:
				on.draw_polyline(PackedVector2Array([Vector2(x,-11),Vector2(x+10,0),Vector2(x,11)]),c,4,true)
		4,5,6: rune(i-4,c,on)
		KEY_8,KEY_9,NEW0,NEW1: rune(i-KEY_5,c,on)
		7:
			on.draw_arc(Vector2.ZERO,11,0,TAU,32,c,2,true)
			for j in 4:
				var d := Vector2.UP.rotated(j*PI/2.)
				on.draw_line(d*7,d*16,c,2,true)
			on.draw_circle(Vector2.ZERO,3,c)

func _draw():
	var font := BOLD
	var lv: int = g.path.level()
	var thresholds: Array = g.Path.THRESHOLDS
	var fill := 1.
	if lv<thresholds.size():
		fill = float(last_xp-thresholds[lv-1])/(thresholds[lv]-thresholds[lv-1])
	draw_rect(Rect2(-5,-4,wide+10,STRIP+8),Color("08070ad9"))
	draw_rect(Rect2(-5,-4,wide+10,STRIP+8),Color("6e5637"),false,1.)
	draw_rect(Rect2(0,STRIP,wide,3),Color("1a1420"))
	draw_rect(Rect2(0,STRIP,wide*fill,3),Color("a06be0"))
	for i in range(1,10):
		draw_line(Vector2(wide*i/10.,STRIP),Vector2(wide*i/10.,STRIP+3),Color("08070a"),1.)
	var label: String = g.path.progress()
	if g.path.available():
		label += "    •    Talenti +%d"%g.path.available()
	label = notice if notice_time>0 else label
	draw_string_outline(font,Vector2(0,TALL-4),label,HORIZONTAL_ALIGNMENT_CENTER,wide,12,4,Color(0,0,0,.8))
	draw_string(font,Vector2(0,TALL-4),label,HORIZONTAL_ALIGNMENT_CENTER,wide,12,Color("ffe5a0" if notice_time>0 else "b9ab95"))
	for n in cells.size():
		var i: int = cells[n]
		var x := n*WIDTH
		var slot: int = i-KEY_5 if i>7 else (i-4 if i in [4,5,6] else -1)
		var left := waiting(i,slot)
		var glow: bool = (i==0 and auto) or (i==2 and g.encounter.can_parry)
		var art: Array = g.arts.spec(g,slot) if slot>=0 else []
		var c := Color(art[3] if art else COLORS[i])
		if g.duel.on and g.duel.advised and g.duel.advised==key_of(i):
			glow = true
		if slot>=0 and slot==g.pool.hint and not g.duel.on:
			glow = true
		if i==6 and g.arts.power>=0:
			glow = true
		var word: String = art[0] if art else LABELS[i]
		if g.duel.on and i<2 and g.path.job>=0 and not g.duel.worldly(g,[KEY_J,KEY_K][i]):
			c = g.duel.hud.tint_of([KEY_J,KEY_K][i])
			word = g.duel.label(g,[KEY_J,KEY_K][i])
		elif g.duel.on and i==2:
			word = g.duel.answer(g)
		var shut := locked(i)
		if shut:
			c = Color("5d5650")
			glow = false
			left = 0.
		var box := Rect2(Vector2(x+(WIDTH-BOX.x)*.5,0),BOX)
		var top := Color("17141a").lerp(c,.46 if glow else (.34 if hovered==i else .2))
		var low := Color("070608").lerp(c,.12 if glow else .04)
		if shut:
			top = Color("121013")
			low = Color("0a090b")
		draw_polygon([box.position,box.position+Vector2(box.size.x,0),box.end,box.position+Vector2(0,box.size.y)],[top,top,low,low])
		draw_line(box.position+Vector2(2,2),box.position+Vector2(box.size.x-2,2),Color(1,1,1,.05 if shut else .13),1.)
		var middle := Vector2(x+WIDTH*.5,20)
		if shut:
			draw_set_transform(middle,0.,Vector2.ONE*.66)
			emblem("lock",c.lightened(.1))
		else:
			draw_set_transform(middle+Vector2(1,2),0.,Vector2.ONE*.84)
			mark(i,Color(0,0,0,.6))
			draw_set_transform(middle,0.,Vector2.ONE*.84)
			mark(i,c)
		draw_set_transform(Vector2.ZERO)
		if left>.05:
			draw_rect(box.grow(-1.),Color("060508c4"))
			draw_string(font,Vector2(x,28),"%.1f"%left,HORIZONTAL_ALIGNMENT_CENTER,WIDTH,18)
		draw_rect(box,Color("ffe39a") if glow else (Color("e0b977") if hovered==i and not shut else Color("2f2820" if shut else "5a4730")),false,2. if glow else 1.)
		var key := ("Ctrl" if i==3 else str(i+1)) if i<7 else ("Tab" if i==7 else digit(i-KEY_0))
		var pixels := 11
		while pixels>8 and font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>BOX.x-1.:
			pixels -= 1
		draw_string_outline(font,Vector2(x+5,11),key,HORIZONTAL_ALIGNMENT_LEFT,28,11,4,Color(0,0,0,.8))
		draw_string(font,Vector2(x+5,11),key,HORIZONTAL_ALIGNMENT_LEFT,28,11,Color("6f675e" if shut else "fff1cb"))
		draw_string_outline(font,Vector2(x-6,BOX.y-4),word,HORIZONTAL_ALIGNMENT_CENTER,WIDTH+12,pixels,4,Color(0,0,0,.8))
		draw_string(font,Vector2(x-6,BOX.y-4),word,HORIZONTAL_ALIGNMENT_CENTER,WIDTH+12,pixels,Color("7a7168" if shut else "e8dcc4"))
