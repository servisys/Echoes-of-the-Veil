extends RefCounted

# Two rites that change the hero. Vampire: fill the countess's chalice and
# carry it through the dark, away from every lantern. Wolf: hunt the old wolf
# along its own blood. Both end with a choice that can be refused.
const Husk = preload("res://husk.gd")
const Wolf = preload("res://wolf.gd")
const Foley = preload("res://foley.gd")
const TOMB := Vector3(-10.4,0,-24.2)
const ALTAR := Vector3(9.8,0,-4.6)
const HUNTER := 3000
const BEAST := 3010
const GLARE := 4.2
const BOIL := 1.3
# Where the wolf stands, and the ways it runs between them.
const LAIRS := [Vector3(7.6,0,-27.4),Vector3(0,0,-5),Vector3(-8.6,0,-30.6)]
const RUNS := [
	[Vector3(7.6,0,-27.4),Vector3(2,0,-28),Vector3(.4,0,-19),Vector3(0,0,-5)],
	[Vector3(0,0,-5),Vector3(-.8,0,-13),Vector3(.3,0,-21),Vector3(-3.6,0,-28.2),Vector3(-8.6,0,-30.6)]
]
const PACE := 10.5
enum {VAMPIRE=1,WOLF=2}
const TITLES := ["","Il calice di Ysolde","La caccia al Vecchio Morso"]
var want := 0
# Whether the screen leads there. A rite put aside waits where it was.
var followed := true
var step := 0
var chalice := 0
var refused := 0
var heat := 0.
var hot := false
var beat := 0.
var clock := 0.
var seen := 0
var way := []
var trace := 0
var dash := 0.
var running := false
var before := Vector3.ZERO
var stage: Node3D
var wolf: Node3D
var cup: Node3D
var drops: MultiMeshInstance3D

func store(data):
	for key in ["want","followed","step","chalice","refused"]:
		data.set_value("bane",key,get(key))

func restore(data):
	var values := {}
	for spec in [["want",2],["step",6],["chalice",3],["refused",3]]:
		var v = data.get_value("bane",spec[0],0)
		values[spec[0]] = clampi(v,0,spec[1]) if v is int else 0
	want = values.want
	refused = values.refused
	followed = data.get_value("bane","followed",true)!=false
	step = mini(values.step,3 if want==VAMPIRE else 6) if want else 0
	chalice = values.chalice if want==VAMPIRE else 0
	if want==VAMPIRE and step==1:
		step = 0
		chalice = 0
	running = false
	trace = 0
	way = []

func can_start(g) -> bool:
	return g.stage>=3 and not g.party and not g.spirit and not g.descent.level and not g.archive.inside(g) and g.chorus.remaining<=0 and g.foes.is_empty() and not g.isle.within(g.hero.position) and not g.sea.within(g.hero.position) and not g.land.abroad(g.hero.position) and not g.raid.on()

func track(g,kind: int):
	if want==kind and not guiding(g):
		resume(g)
		return
	var stop := want==kind
	end(g)
	if not stop:
		if not can_start(g):
			return
		want = kind
		g.quest.quiet(g)
		followed = true
		g.land.ridge.leaving = g.land.Ridge.upon(g.hero.position)
		g.say("Una voce fredda • «Vieni dove la terra è smossa.»" if kind==VAMPIRE else "Un ululato lontano, a est del sentiero.")
		Foley.play(g.land,"heart" if kind==VAMPIRE else "howl",-6.)
	g.close()
	g.save()
	g.refresh()
	g.view()

# Back to the rite where it was left.
func resume(g):
	g.quest.quiet(g)
	followed = true
	g.land.ridge.leaving = g.land.Ridge.upon(g.hero.position)
	g.close()
	g.save()
	g.refresh()
	g.view()

func guiding(g) -> bool:
	return want>0 and followed and not g.spirit

func end(g):
	sweep(g)
	want = 0
	step = 0
	chalice = 0
	heat = 0.
	hot = false
	running = false
	trace = 0
	way = []

func sweep(g):
	for key in g.foes.keys():
		if key>=HUNTER and key<g.isle.FIRST:
			g.foes[key].actor.queue_free()
			g.foes.erase(key)
			g.remaining.erase(key)

# After a defeat the present fight starts again.
func fallback(g):
	sweep(g)
	if want==VAMPIRE and step==1:
		step = 0
		chalice = 0

func target(g) -> Vector3:
	if want==VAMPIRE:
		return ALTAR if step>=2 else TOMB
	if step in [1,3,5] and g.foes.has(BEAST):
		return g.foes[BEAST].actor.position
	if step in [2,4] and way.size():
		return way[mini(trace+3,way.size()-1)]
	return LAIRS[mini(step/2,2)]

func at_choice(g) -> bool:
	return want>0 and not g.spirit and ((want==VAMPIRE and step==2 and g.near(ALTAR,2.6)) or (want==WOLF and step==6 and g.near(LAIRS[2],3.4)))

func verb(g) -> String:
	if not want or g.spirit:
		return ""
	if want==VAMPIRE and step==0 and g.near(TOMB,3.):
		return "Apri"
	return ("Bevi" if want==VAMPIRE else "Avvicinati") if at_choice(g) else ""

func interact(g,alt: bool) -> bool:
	if alt or not want or g.spirit:
		return false
	if want==VAMPIRE and step==0 and g.near(TOMB,3.):
		if chalice==3:
			step = 2
			heat = 0.
			g.say("Il calice è di nuovo pieno • Resta al buio")
			return true
		step = 1
		Foley.play(g.land,"heart",0.)
		g.say("Ysolde • «Tre uomini mi cercano. Il loro sangue nel mio calice.»")
		for i in 3:
			var spot: Vector3 = TOMB+[Vector3(4.6,0,3.2),Vector3(5.4,0,-2.4),Vector3(1.4,0,5.4)][i]
			var foe = g.land.road.add(g,HUNTER+i,Husk.HUSK,g.land.walkable(spot,spot))
			foe.title = "Cacciatore di Ysolde"
			foe.vital = 80
			g.remaining[HUNTER+i] = 80
			foe.harm = 12
			foe.alert = true
			foe.wait = .8+i*.7
		return true
	if at_choice(g):
		offer(g)
		return true
	return false

func offer(g):
	if want==VAMPIRE:
		g.land.road.sheet(g,"YSOLDE","Il sangue nel calice è diventato nero, e non si muove più.\n\n«Bevi, e la notte ti porterà. Aprirai le ali e ciò che ferisci ti nutrirà. Ma le lanterne ti riconosceranno sempre.»\n\n«Oppure versalo, e dimenticami. Non te ne farò una colpa.»",
			[["Bevi • Diventa vampiro",accept.bind(g)],["Versa il calice • Resta mortale",refuse.bind(g)]])
	else:
		g.land.road.sheet(g,"IL VECCHIO MORSO","Il lupo è a terra e respira piano. Ti guarda come si guarda un pari, non una preda.\n\nSolleva appena il labbro. Non è una minaccia. È un’offerta: la sua corsa, la sua forza, la sua fame.\n\nPuoi porgergli il braccio, oppure mettere fine al suo dolore.",
			[["Porgi il braccio • Diventa licantropo",accept.bind(g)],["Finiscilo • Resta mortale",refuse.bind(g)]])

func accept(g):
	var kind := want
	g.close()
	end(g)
	g.path.known[kind] = true
	g.path.curse = kind
	g.path.renown += 3
	g.forms.choose(kind)
	g.forms.charge = 3
	var chest: Vector3 = g.hero.position+Vector3.UP*1.3
	g.gore.spray(chest,Vector3.UP,26,4.6,g.hero.position.y,60.)
	g.gore.splash(chest,Vector3.UP,1.)
	g.gore.stain(g.hero.position,1.3,0.,.2,3.)
	g.gore.close = 1.
	g.forms.toggle()
	Foley.play(g.land,"heart" if kind==VAMPIRE else "howl",0.)
	Foley.play(g.land,"gush",-4.)
	g.say(("Sei un vampiro" if kind==VAMPIRE else "Sei un licantropo")+" • Fama +3 • Tre colpi a segno, poi Muta")
	g.refresh()
	g.save()
	g.view()

func refuse(g):
	var kind := want
	g.close()
	if kind==WOLF:
		g.gore.spray(LAIRS[2]+Vector3.UP*.6,Vector3.UP,22,3.6,0.)
		g.gore.stain(LAIRS[2],1.5,0.,.1,5.)
		Foley.play(g.land,"flesh",0.)
	else:
		g.gore.stain(ALTAR+Vector3(-1.2,0,.4),1.2,0.,0.,3.)
		Foley.play(g.land,"gush",-3.)
	end(g)
	var first := not refused&kind
	refused |= kind
	if first:
		g.path.renown += 3
	g.say(("Il sangue torna alla terra" if kind==VAMPIRE else "Il bosco tace")+" • Resti mortale"+(" • Fama +3" if first else ""))
	g.refresh()
	g.save()
	g.view()

# Called for every fallen enemy of the rites.
func fell(g,key: int,at: Vector3) -> bool:
	if key<HUNTER:
		return false
	if key<BEAST and want==VAMPIRE:
		chalice = mini(3,chalice+1)
		g.gore.spray(at+Vector3.UP,(TOMB-at).normalized()+Vector3.UP*.5,20,5.,0.,14.)
		Foley.play(g.land,"gush",-4.)
		if chalice==3:
			step = 2
			heat = 0.
			g.say("Il calice è pieno • Portalo all’altare a est, lontano dalle lanterne")
			g.refresh.call_deferred()
		else:
			g.say("Il calice si riempie • %d/3"%chalice)
	return true

# The wolf never dies under the blade: it breaks away, bleeding.
func slips(g,key: int) -> bool:
	if key!=BEAST:
		return false
	var foe = g.foes[key]
	before = foe.actor.position
	foe.actor.queue_free()
	g.foes.erase(key)
	g.remaining.erase(key)
	step += 1
	if step==6:
		g.say("Il Vecchio Morso cade • Avvicinati")
	else:
		lay(step/2-1,before)
		running = true
		dash = 0.
		g.say("Il lupo fugge ferito • Segui il sangue")
	Foley.at(g.land,before,"howl",0.,1.15)
	g.refresh.call_deferred()
	return true

func lay(run: int,from:=Vector3.INF):
	way = []
	trace = 0
	var path: Array = RUNS[run].duplicate()
	if from.is_finite():
		path[0] = from
	for i in path.size()-1:
		var gap: float = path[i].distance_to(path[i+1])
		var n := maxi(1,roundi(gap/1.7))
		for j in n:
			way.append(path[i].lerp(path[i+1],float(j)/n)+Vector3(.35*sin(way.size()*2.3),0,.35*cos(way.size()*1.7)))
	way.append(path[-1])

func guide(g,q):
	var stop := " Per abbandonare il rito, apri il Diario."
	var name: String = TITLES[want]
	if want==VAMPIRE:
		if step==0:
			return q.step(g,name,TOMB,3.,"Raggiungi il sepolcro a ovest","F Riempi di nuovo il calice" if chalice==3 else "F Apri il sepolcro",[KEY_E],"Ysolde dorme vicino all’abbazia. Vuole il sangue di chi le dà la caccia."+stop)
		if step==1:
			return preload("res://combat_guide.gd").describe(q,g,name,nearest(g),"Raggiungi i cacciatori • Calice %d/3"%chalice,"Abbatti i tre cacciatori. Il loro sangue riempie il calice."+stop)
		if hot:
			return q.step(g,name,ALTAR,2.6,"Il sangue ribolle • Allontanati dalla lanterna!","F Bevi o versa il calice",[KEY_E],"La luce fa evaporare il sangue."+stop)
		return q.step(g,name,ALTAR,2.6,"Porta il calice all’altare a est • Evita le lanterne","F Bevi o versa il calice",[KEY_E],"Cammina fuori dal sentiero e attraversalo solo nei tratti bui, tra una lanterna e l’altra. Se il sangue ribolle troppo, torni a riempirlo."+stop)
	if step in [1,3,5] and g.foes.has(BEAST):
		return preload("res://combat_guide.gd").describe(q,g,name,g.foes[BEAST].actor.position,"Raggiungi il lupo","Il Vecchio Morso cede e fugge due volte. Alla terza non ha più forze."+stop)
	if step in [2,4]:
		return q.step(g,name,target(g),1.,"Segui le tracce di sangue","Segui le tracce di sangue",[],"Il lupo perde sangue mentre corre. Le macchie portano dove si è fermato."+stop)
	if step==6:
		return q.step(g,name,LAIRS[2],3.4,"Raggiungi il lupo ferito","F Avvicinati al lupo",[KEY_E],"Il Vecchio Morso non può più correre. Decidi tu come finisce."+stop)
	return q.step(g,name,LAIRS[mini(step/2,2)],3.,"Segui l’ululato a est del sentiero" if step==0 else "Trova il lupo","",[],"Un lupo antico gira intorno all’abbazia. Trovalo."+stop)

func nearest(g) -> Vector3:
	var goal := TOMB
	var least := INF
	for key in g.foes:
		var gap: float = g.hero.position.distance_to(g.foes[key].actor.position)
		if key>=HUNTER and gap<least:
			least = gap
			goal = g.foes[key].actor.position
	return goal

# ------------------------------------------------------------- the places

func build(land):
	for y in 2:
		land.shape(land,TOMB+Vector3.UP*(.12+.2*y),Vector3(3.1-.5*y,.22,2.-.4*y),"454256")
	land.shape(land,TOMB+Vector3.UP*.75,Vector3(2.2,.75,1.1),"515164")
	land.shape(land,TOMB+Vector3(.35,1.2,.28),Vector3(2.35,.17,1.25),"646072").rotation = Vector3(.12,.2,0)
	land.shape(land,TOMB+Vector3(.35,1.32,.28),Vector3(1.3,.05,.13),"872f41").rotation = Vector3(.12,.2,0)
	for side in [-1,1]:
		var post := TOMB+Vector3(side*1.75,0,-1.25)
		land.shape(land,post+Vector3.UP*1.3,Vector3(.36,2.6,.36),"494453",.8)
		land.shape(land,post+Vector3.UP*2.75,Vector3(.5,.6,.5),"872f41",0)
	land.shape(land,ALTAR+Vector3.UP*.1,Vector3(2.8,.2,2.8),"454256",.95)
	land.shape(land,ALTAR+Vector3.UP*.55,Vector3(.75,.9,.75),"494453",.75)
	land.shape(land,ALTAR+Vector3.UP*1.05,Vector3(1.5,.16,1.05),"515164")
	for i in 5:
		var a := TAU*i/5.+.3
		land.shape(land,ALTAR+Vector3(sin(a)*1.9,.75+.25*sin(i*2.4),cos(a)*1.9),Vector3(.42,1.5+.5*sin(i*2.4),.3),"3c3a48","stone").rotation.z = .16*sin(i*5.)

func carried(g) -> bool:
	return want==VAMPIRE and step==2 and not g.spirit

func refresh(g):
	if want==VAMPIRE and not cup:
		var hook := BoneAttachment3D.new()
		g.hero.look.skeleton.add_child(hook)
		hook.bone_name = "hand_l"
		cup = Node3D.new()
		hook.add_child(cup)
		cup.position = Vector3(0,.09,0)
		for part in [[Vector3(0,.10,.05),Vector3(.11,.10,.11),"d7ac62",1.35],[Vector3(0,.03,.05),Vector3(.03,.09,.03),"b48749",1],[Vector3(0,-.02,.05),Vector3(.09,.02,.09),"b48749",1],[Vector3(0,.146,.05),Vector3(.12,.012,.12),"872f41",1]]:
			g.land.shape(cup,part[0],part[1],part[2],part[3])
	if cup:
		cup.visible = carried(g) and not g.forms.beast()
	if want==WOLF and not g.spirit:
		if step in [2,4] and way.is_empty():
			lay(step/2-1)
		show_wolf(g)
	elif wolf:
		wolf.hide()
	paint(g)

func show_wolf(g):
	if not wolf:
		wolf = Wolf.new()
		g.land.add_child(wolf)
		wolf.build(Color("ff5a34"))
		wolf.scale = Vector3.ONE*1.18
	wolf.visible = running or step==6
	if step==6:
		# On its side, breathing.
		wolf.position = LAIRS[2]+Vector3(0,.32,0)
		wolf.rotation = Vector3(0,.7,PI*.46)

# Blood on the ground along the run. It keeps its own marks, because the
# common ones are few and dry.
func paint(g):
	var shown: bool = want==WOLF and step in [2,4] and way.size()>0 and not g.spirit
	if not shown:
		if drops:
			drops.hide()
		return
	if not drops:
		drops = MultiMeshInstance3D.new()
		drops.multimesh = MultiMesh.new()
		drops.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		drops.multimesh.use_custom_data = true
		var tile := PlaneMesh.new()
		tile.size = Vector2.ONE*2.
		drops.multimesh.mesh = tile
		drops.multimesh.instance_count = 60
		drops.material_override = g.gore.stuff.stain
		drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drops.custom_aabb = AABB(Vector3(-20,-2,-50),Vector3(40,4,60))
		g.land.add_child(drops)
	drops.show()
	for i in 60:
		var there := i<way.size()
		var size := .34+.26*absf(sin(i*2.7))
		var at: Vector3 = way[i] if there else Vector3.DOWN*50.
		drops.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,i*1.9).scaled(Vector3(size,1.,size)),at+Vector3.UP*(.07+i*.0004)))
	freshen(g)

func freshen(g):
	if not drops:
		return
	beat = 20.
	for i in 60:
		drops.multimesh.set_instance_custom_data(i,Color(fmod(i*.37,1.),g.gore.clock-3. if not running or i*1.7<dash else 1e6,0.,.45))

func tick(g,dt: float):
	if not want or g.spirit:
		return
	clock += dt
	if want==VAMPIRE:
		if step==1 and not g.foes.has(HUNTER) and not g.foes.has(HUNTER+1) and not g.foes.has(HUNTER+2) and chalice<3:
			step = 0
			chalice = 0
		if step==2:
			carry(g,dt)
		return
	if step in [2,4]:
		follow(g,dt)
	elif step==6:
		wolf.body.scale.y = 1.+.018*sin(clock*2.6)
	else:
		fight(g,dt)

func carry(g,dt: float):
	var glare := false
	for lamp in g.land.lamps:
		if Vector2(g.hero.position.x-lamp.x,g.hero.position.z-lamp.z).length()<GLARE:
			glare = true
			break
	hot = glare
	heat = maxf(0.,heat+(dt if glare else -dt*.6))
	if cup:
		# The cup stays level whatever the hand does.
		cup.global_basis = Basis.from_scale(g.hero.global_basis.get_scale())
	beat -= dt
	if glare and beat<=0.:
		beat = .35
		Foley.play(g.land,"heart",-3.,1.7)
		var brim: Vector3 = cup.global_position if cup else g.hero.position+Vector3.UP
		g.gore.mist(brim+Vector3.UP*.15,.5)
		g.gore.spray(brim,Vector3.UP,5,1.6,g.hero.position.y)
	if heat>=BOIL:
		heat = 0.
		hot = false
		step = 0
		g.gore.stain(g.hero.position,.8,0.,0.,1.)
		Foley.play(g.land,"gush",-3.,1.3)
		g.say("La luce ha bruciato il sangue • Torna al sepolcro")
		g.refresh()
		g.save()

func fight(g,dt: float):
	var lair: Vector3 = LAIRS[mini(step/2,2)]
	if not g.foes.has(BEAST):
		if g.hero.position.distance_to(lair)>15.:
			return
		if step%2==0:
			step += 1
		var foe = g.land.road.add(g,BEAST,Husk.HUSK,lair)
		foe.title = "Vecchio Morso"
		foe.vital = [90,110,140][mini(step/2,2)]
		g.remaining[BEAST] = foe.vital
		foe.harm = 14
		foe.haste = 1.8
		foe.bite = true
		# Only the wolf is drawn. The figure keeps the timing of its blows.
		foe.actor.look.get_child(0).hide()
		foe.actor.look.set_meta("ghost",true)
		var shape = Wolf.new()
		foe.actor.add_child(shape)
		shape.build(Color("ff5a34"))
		shape.scale = Vector3.ONE*1.18
		foe.actor.set_meta("wolf",shape)
		before = lair
		seen = foe.vital
		Foley.at(g.land,lair,"howl",2.)
		return
	var foe = g.foes[BEAST]
	var at: Vector3 = foe.actor.position
	var speed := at.distance_to(before)/maxf(dt,.0001)
	before = at
	var shape = foe.actor.get_meta("wolf")
	# Crouch while it prepares, spring when it bites.
	var ready: float = 1.-foe.wind/foe.duration if foe.wind>0. else 0.
	shape.position = Vector3(0,-.16*ready,.35*ready)
	shape.run(clock,minf(1.,speed/3.))
	if g.remaining[BEAST]<seen:
		var way_: Vector3 = (at-g.hero.position).normalized()
		g.gore.spray(at+Vector3.UP*.9,way_+Vector3.UP*.4,20,4.4,0.)
		g.gore.splash(at+Vector3.UP*.9,way_+Vector3.UP*.3,.8)
		g.gore.stain(at,.6,.3,.3)
		Foley.at(g.land,at,"flesh",0.,.9)
	seen = g.remaining[BEAST]

func follow(g,dt: float):
	if running:
		dash += dt*PACE
		var i := mini(int(dash/1.7),way.size()-2)
		var at: Vector3 = way[i].lerp(way[i+1],clampf(dash/1.7-i,0.,1.))
		var course: Vector3 = way[i+1]-way[i]
		wolf.position = at
		wolf.rotation = Vector3(0,lerp_angle(wolf.rotation.y,atan2(-course.x,-course.z),minf(1.,dt*9.)),0)
		wolf.run(clock,1.)
		if i>=way.size()-2 or g.hero.position.distance_to(at)>34.:
			running = false
			wolf.hide()
		freshen(g)
	else:
		beat -= dt
		if beat<=0.:
			freshen(g)
	while trace<way.size()-1 and g.hero.position.distance_to(way[trace])<4.5:
		trace += 1
	# Cutting across the wood also counts once the lair is in sight.
	if not running and (trace>=way.size()-3 or g.hero.position.distance_to(way[-1])<9.):
		step += 1
		way = []
		g.refresh()
		g.save()
