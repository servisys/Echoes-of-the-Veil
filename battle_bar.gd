extends Control

const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const RANGE := 28.
const ART := ["Fermezza","Gelo","Agguato","Radici","Grazia","Sifone"]
const EFFECT := [
	"Resisti ai danni per 1,6 s.",
	"Blocca il bersaglio per 2 s entro 12 m e riduci di 2 s il recupero di Eco.",
	"Prepara una Risposta potenziata per 3 s e ricarica Schiva.",
	"Blocca per 1,4 s i nemici entro 6 m.",
	"Recupera 32 vita anche in combattimento.",
	"Assorbi energia dal bersaglio entro 10 m. Recuperi 20 vita e 2 s di Eco."
]
const LABELS := ["Auto","Eco","Para","Schiva","","Punta"]
const COLORS := ["eb984b","50d2ef","efc45c","85aeff","90d889","f47c6d"]
const WIDTH := 60
var selected := 0
var auto := false
var cooldown := 0.
var ring := MeshInstance3D.new()
var hovered := -1
var last_xp := -1
var notice := ""
var notice_time := 0.
var loot_time := 0.
var loot_button: Button

# The key that opens the bag, where there is a keyboard.
func key() -> String:
	return "" if g.skin.arranged==1 else "   •   O"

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
	g.place(self,-180,-88,360,88,.5,1.)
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
	if selected and not g.party and not g.spirit:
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

func pick(point: Vector2) -> bool:
	var found := false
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
	return found

func activate(i: int):
	if g.party or g.panel or g.spirit or g.archive.inside(g):
		return
	match i:
		0:
			if auto:
				auto = false
				return
			if not current():
				cycle()
			auto = current()!=null
		1: g.action(KEY_K)
		2: g.action(KEY_V)
		3: g.action(KEY_L)
		4: technique()
		5: cycle()

func technique():
	if cooldown>0 or g.roll>0:
		return
	var job: int = g.path.job
	if job in [1,5]:
		if not current():
			cycle()
		var f = current()
		var reach := 12. if job==1 else 10.
		if not f or not g.near(f.actor.position,reach):
			g.say("Seleziona un nemico entro %d m"%reach)
			return
		g.echo = maxf(0.,g.echo-2.)
		if job==1:
			f.root = maxf(f.root,2.)
		else:
			g.heal(20)
		g.impact.sparks(g.land,f.actor.position,Color("98dcff" if job==1 else "cf92ff"))
	elif job==0:
		g.guard = maxf(g.guard,1.6)
	elif job==2:
		g.riposte = 3.
		g.counter_target = selected
		g.dash = 0.
	elif job==3:
		var caught := false
		for foe in g.foes.values():
			if valid(foe) and g.near(foe.actor.position,6.):
				foe.root = maxf(1.4,foe.root)
				g.impact.sparks(g.land,foe.actor.position,Color("93d78b"))
				caught = true
		if not caught:
			g.say("Avvicinati entro 6 m")
			return
	elif job==4:
		if g.health>=100:
			g.say("Vita già al massimo")
			return
		g.heal(32)
	cooldown = 9. if g.path.branches[2]==3 else 12.
	g.impact.sparks(g.land,g.hero.position,Color("9fe5b4"))
	g.impact.play(g.land,2+job)
	g.say(ART[job]+" • "+EFFECT[job])

func tick(dt: float):
	loot_time = maxf(0.,loot_time-dt)
	notice_time = maxf(0.,notice_time-dt)
	cooldown = maxf(0.,cooldown-dt)
	g.satchel.wait = maxf(0.,g.satchel.wait-dt)
	var f = current()
	if f and auto and g.strike<=.00001 and g.roll<=0 and g.hero.brace<=.12 and g.near(f.actor.position,g.melee_radius()):
		g.strike = 0.
		g.attack(false)

func refresh():
	var xp: int = g.path.xp()
	if last_xp>=0 and xp>last_xp:
		notice = "+%d PE"%(xp-last_xp)
		if g.path.level()>g.Path.THRESHOLDS.bsearch(last_xp,false):
			notice += "   •   Livello %d   •   Nuovi talenti!"%g.path.level()
		notice_time = 3.
	last_xp = xp
	var open: bool = not g.party and not g.spirit and not g.archive.inside(g) and not g.panel
	visible = open and not g.skin.touch
	loot_button.visible = open and loot_time>0
	var f = current()
	ring.visible = f!=null and open
	if ring.visible:
		ring.position = f.actor.position+Vector3.UP*.1
		ring.scale = Vector3.ONE*clampf(f.actor.scale.x,.85,1.6)
		ring.material_override.albedo_color = Color("ff7452" if auto else "ffc563")
	if visible:
		queue_redraw()

func press(at: Vector2):
	if at.y>=69:
		g.CharacterSheet.open(g,3)
	else:
		activate(int(at.x/WIDTH))

func _gui_input(event):
	if event is InputEventMouseMotion:
		hovered = clampi(int(event.position.x/WIDTH),0,5)
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and event.device!=InputEvent.DEVICE_ID_EMULATION:
		press(event.position)
		accept_event()

func _get_tooltip(at: Vector2) -> String:
	if at.y>=69:
		return "Apri i talenti • "+g.path.progress()
	var i := clampi(int(at.x/WIDTH),0,5)
	return ["1 o clic destro • Attacco automatico sul bersaglio","2 • Eco ad area","3 • Para al lampo dorato","4 • Schiva nella direzione di marcia","5 • "+ART[g.path.job]+"  "+EFFECT[g.path.job],"Tab • Cambia bersaglio. Esc lo rimuove."][i]

# Also drawn by the touch controls, on their own canvas.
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
		4:
			for j in 6:
				on.draw_line(Vector2.ZERO,Vector2.UP.rotated(j*PI/3.)*15,c,3,true)
			on.draw_circle(Vector2.ZERO,6,Color("e1ffe8"))
		5:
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
	draw_rect(Rect2(-6,-5,372,79),Color("08070ad9"))
	draw_rect(Rect2(-6,-5,372,79),Color("6e5637"),false,1.)
	draw_rect(Rect2(0,67,360,4),Color("1a1420"))
	draw_rect(Rect2(0,67,360*fill,4),Color("a06be0"))
	for i in range(1,10):
		draw_line(Vector2(36*i,67),Vector2(36*i,71),Color("08070a"),1.)
	var label: String = g.path.progress()
	if g.path.available():
		label += "    •    Talenti +%d"%g.path.available()
	draw_string_outline(font,Vector2(0,85),notice if notice_time>0 else label,HORIZONTAL_ALIGNMENT_CENTER,360,14,4,Color(0,0,0,.8))
	draw_string(font,Vector2(0,85),notice if notice_time>0 else label,HORIZONTAL_ALIGNMENT_CENTER,360,14,Color("ffe5a0" if notice_time>0 else "b9ab95"))
	var timers := [g.strike,g.echo,g.parry_wait,g.dash,cooldown,0.]
	for i in 6:
		var x := i*WIDTH
		var glow: bool = (i==0 and auto) or (i==2 and g.encounter.can_parry)
		var c := Color(COLORS[i])
		var box := Rect2(x+2,0,56,64)
		var top := Color("17141a").lerp(c,.46 if glow else (.34 if hovered==i else .2))
		var low := Color("070608").lerp(c,.12 if glow else .04)
		draw_polygon([box.position,box.position+Vector2(box.size.x,0),box.end,box.position+Vector2(0,box.size.y)],[top,top,low,low])
		draw_line(box.position+Vector2(2,2),box.position+Vector2(box.size.x-2,2),Color(1,1,1,.13),1.)
		draw_set_transform(Vector2(x+30,28),0.,Vector2.ONE*1.12)
		draw_set_transform(Vector2(x+31,30),0.,Vector2.ONE*1.12)
		icon(i,Color(0,0,0,.6))
		draw_set_transform(Vector2(x+30,28),0.,Vector2.ONE*1.12)
		icon(i,c)
		draw_set_transform(Vector2.ZERO)
		if timers[i]>.05:
			draw_rect(Rect2(x+3,1,54,62),Color("060508c4"))
			draw_string(font,Vector2(x,38),"%.1f"%timers[i],HORIZONTAL_ALIGNMENT_CENTER,60,22)
		draw_rect(box,Color("ffe39a") if glow else (Color("e0b977") if hovered==i else Color("5a4730")),false,2. if glow else 1.)
		var key := str(i+1) if i<5 else "Tab"
		draw_string_outline(font,Vector2(x+6,14),key,HORIZONTAL_ALIGNMENT_LEFT,28,14,4,Color(0,0,0,.8))
		draw_string(font,Vector2(x+6,14),key,HORIZONTAL_ALIGNMENT_LEFT,28,14,Color("fff1cb"))
		draw_string_outline(font,Vector2(x,60),ART[g.path.job] if i==4 else LABELS[i],HORIZONTAL_ALIGNMENT_CENTER,60,13,4,Color(0,0,0,.8))
		draw_string(font,Vector2(x,60),ART[g.path.job] if i==4 else LABELS[i],HORIZONTAL_ALIGNMENT_CENTER,60,13,Color("e8dcc4"))
