extends RefCounted

# Life in the open lands beside the road: camps of enemies, four people with
# an errand each, four signal towers and eight chests. The ground is in
# lande_terra.gd, what stands on it in lande_scena.gd, the enemies in branco.gd.
const Foe = preload("res://branco.gd")
const Terra = preload("res://lande_terra.gd")
const Scene = preload("res://lande_scena.gd")
const Ridge = preload("res://observatory.gd")
const Foley = preload("res://foley.gd")
const FIRST := 7000
const LAST := 7999
const NEAR := 36.
const FORGET := 52.
# The fallen of a camp come back after this many seconds.
const REST := 420.
const VISION := 72.
const THIN := .0125
# Place and families. The third entry says that they wait in the mud.
const CAMPS := [
	[Vector2(-104,-17),[Foe.ALPHA,Foe.WOLF,Foe.WOLF,Foe.WOLF],false],
	[Vector2(-80,-20),[Foe.WOLF,Foe.WOLF],false],
	[Vector2(-62,-15),[Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(112,-11),[Foe.CHIEF,Foe.TOLL,Foe.TOLL,Foe.TOLL],false],
	[Vector2(39.5,-16),[Foe.TOLL,Foe.TOLL],false],
	[Vector2(-97,71),[Foe.FERRYMAN,Foe.DROWNED,Foe.DROWNED],true],
	[Vector2(-128,65),[Foe.DROWNED,Foe.DROWNED],true],
	[Vector2(-60,95),[Foe.DROWNED,Foe.DROWNED,Foe.DROWNED],true],
	[Vector2(102,95),[Foe.WEEPER,Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(125,51),[Foe.TOLL,Foe.TOLL,Foe.TOLL],false],
	[Vector2(78,104),[Foe.FALLEN,Foe.FALLEN],false],
]
const PACK := 0
const CHURCH := 6
const CHOIR := 8
const WAVES := FIRST+500
const LOOKOUTS := ["Vedetta dei pini","Vedetta dei campi","Vedetta delle acque","Vedetta delle vigne"]
const PEOPLE := ["Bastiano","Berta","Neri","Ottavia"]
const TRADES := ["CARBONAIO","MUGNAIA","PESCATORE","VIGNAIOLA"]
const HOMES := [Vector2(-43.6,10.4),Vector2(57.6,6.6),Vector2(-43.4,58.8),Vector2(50.4,84.4)]
const TASKS := ["Il capobranco","La farina di Berta","La campana sommersa","Il canto tra i filari"]
const ICONS := ["paw","sack","bell","flower"]
const TINTS := ["7a5a3a","b08a3a","3a7f86","7a3f5a"]
const SACKS := [Vector2(105.6,-13.2),Vector2(117.6,-16.4),Vector2(114.4,-20.2)]
const BELL := Vector2(-126.6,61.4)
const ASKS := [
	"«Senti? No, appunto. Quando il bosco tace, il branco gira.»\n\nBastiano conta i pali intorno alla carbonaia. Ne manca uno.\n\n«Li guida uno grosso, con gli occhi rossi. La tana è a ovest, dove il sentiero finisce nella roccia. Senza di lui gli altri tornano a essere soltanto lupi.»",
	"«Il mulino gira. A vuoto, ma gira. I Gabellieri mi hanno preso tre sacchi e li hanno chiamati decima.»\n\n«Hanno le tende nei campi a est, vicino al fuoco. I sacchi hanno il mio segno, una spiga. Riportameli. Se poi inciampano mentre scappano, io non ho visto niente.»",
	"«Mio padre suonava quella campana. L’acqua è salita di notte, e lui ha continuato a suonare. Per avvisarci.»\n\n«La chiesa è a ovest, oltre le barche. Resta fuori soltanto il campanile. Suona tre volte. Quelli là sotto si sveglieranno arrabbiati, ma è l’unico modo di dirgli che siamo salvi.»",
	"«Le mie vigne le lavorano ancora. Di notte, senza di me. Li ho sepolti io tra i filari, e lei li chiama.»\n\n«C’è una Prefica in fondo al sentiero. Finché canta, chi cade si rialza. Falla smettere. L’uva la vendemmio da sola, grazie.»"]
const HINTS := ["Il branco ti gira intorno e morde un lupo alla volta. Se il capobranco cade, gli altri fuggono.","I Gabellieri rubano corone e scappano. Chi raggiungi restituisce tutto.","A ogni rintocco si alzano due Annegati. I loro colpi ti trascinano verso l’acqua.","Finché la Prefica canta, i caduti si rialzano. Colpisci prima lei."]
const WAITS := ["«La tana è a ovest, dove il sentiero finisce nella roccia.»","«Tre sacchi, con una spiga sopra. Nel campo a est.»","«Il campanile, a ovest. Tre rintocchi.»","«In fondo al sentiero, tra i filari. La sentirai.»"]
const THANKS := [
	"Bastiano ascolta il bosco. Da qualche parte, un gufo.\n\n«Ecco. Adesso fa rumore. Stanotte dormo.»",
	"Berta affonda una mano nella farina e la guarda scendere tra le dita.\n\n«È poca. Ma il primo pane lo faccio lo stesso, e lo brucio. Per i santi.»",
	"«L’ho sentita. Tre rintocchi. E poi un quarto, piano, che non hai suonato tu.»\n\nNeri si volta verso l’acqua, e ci resta un po’.",
	"«Silenzio. Non me lo ricordavo più, che rumore fa.»\n\nOttavia ti versa un bicchiere. «È dell’anno in cui erano vivi. Bevilo piano.»"]
const LATER := ["«I pini ricrescono. Anche gli uomini, se li lasci stare.»","«Se passi di sera, il forno è acceso.»","«Oggi l’acqua è bassa. Si vede il tetto.»","«Quest’anno l’uva è nera come si deve.»"]
const FIELDS := [Vector3(34,0,2),Vector3(70,0,-18),Vector3(130,0,14),Vector3(-34,0,6),Vector3(-52,0,74),Vector3(-112,0,46),Vector3(28,0,92),Vector3(122,0,74),Vector3(-120,0,-4)]
var scene
var terra
# One bit for each tower and each chest.
var lit := 0
var opened := 0
# 0 unknown, 1 taken, 2 done and not yet told, 3 closed.
var tasks := [0,0,0,0]
var carried := 0
var tracked := -1
var rings := 0
var rests := {}
var calls := []
var pack_wait := 0.
var haze := 0.
var clock := 0.
var sung := 0.
var flock := -1
var startled := -1.
var quiet := 0.
var actors: Array[Node3D] = []
var plates := []
var bags := []

func store(data):
	for key in ["lit","opened","tasks","carried","tracked"]:
		data.set_value("lande",key,get(key))

func restore(data):
	for spec in [["lit",15],["opened",255],["carried",7]]:
		var v = data.get_value("lande",spec[0],0)
		set(spec[0],clampi(v,0,spec[1]) if v is int else 0)
	var list = data.get_value("lande","tasks",[])
	if list is Array and list.size()==4:
		for i in 4:
			tasks[i] = clampi(list[i],0,3) if list[i] is int else 0
	if tasks[1]!=1:
		carried = 0
	var t = data.get_value("lande","tracked",-1)
	tracked = t if t is int and t>=0 and t<4 and tasks[t] in [1,2] else -1

static func outside(at: Vector3) -> bool:
	return Terra.within(at) and not Ridge.upon(at)

func calm(g) -> bool:
	return not g.party and not g.spirit and not g.descent.level and not g.archive.inside(g) and not g.cloister.inside(g) and not g.isle.within(g.hero.position) and not g.sea.within(g.hero.position)

# -------------------------------------------------------------- the place

func build(g):
	scene = g.land.open
	terra = g.land.terra
	for i in 4:
		var plan: Array = [["smith",Color(.62,.55,.5),Color(.5,.45,.42)],["mira",Color(1.2,1.12,1.),Color("8a7a6a")],["ferry",Color(.7,.9,.95),Color(1.5,1.5,1.5)],["mira",Color(.95,.55,.62),Color("2a2024")]][i]
		var actor: Node3D = g.land.figure(terra.on(HOMES[i].x,HOMES[i].y),"3a4450","79e8ff")
		actor.look = preload("res://champion.gd").attach(actor,plan[0],plan[1],"",plan[2])
		actor.rotation.y = [-.6,.3,-1.2,.2][i]
		actors.append(actor)
		var plate := Label3D.new()
		actor.add_child(plate)
		plate.position.y = 2.45
		plate.font_size = 36
		plate.outline_size = 9
		plate.pixel_size = .0009
		plate.fixed_size = true
		plate.modulate = Color("ffe2a8")
		plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		plates.append(plate)
	for p in SACKS:
		var bag := Node3D.new()
		g.land.add_child(bag)
		bag.position = terra.on(p.x,p.y)
		var joiner = Scene.Joiner.new()
		joiner.blob("sack",Vector3(0,.36,0),Vector3(.72,.82,.6))
		joiner.blob("sack",Vector3(0,.82,0),Vector3(.24,.24,.22))
		joiner.bar("dark",Vector3(0,.72,0),Vector3(0,.77,0),.13)
		joiner.finish(bag)
		bags.append(bag)

func refresh(g):
	if not scene:
		return
	for i in 4:
		actors[i].visible = not g.spirit
		var news: String = ["!","","?",""][tasks[i]]
		plates[i].text = (news+"\n" if news else "")+PEOPLE[i]
		plates[i].visibility_range_end = 30. if news else 14.
		scene.fires[i].visible = lit&(1<<i)!=0
	for i in bags.size():
		bags[i].visible = tasks[1]==1 and not carried&(1<<i) and not g.spirit
	for i in scene.chests.size():
		scene.chests[i][1].rotation.x = -1.9 if opened&(1<<i) else 0.
	if g.spirit:
		scene.crows.hide()

# Awake again beside the last fire one has lit, or in the village.
func refuge(at: Vector3) -> Vector3:
	var best := Vector3(0,0,10)
	var least := best.distance_to(at)
	for i in 4:
		var p: Vector3 = terra.on(Scene.BEACONS[i].x,Scene.BEACONS[i].y+3.4)
		if lit&(1<<i) and p.distance_to(at)<least:
			best = p
			least = p.distance_to(at)
	return best

# ------------------------------------------------------------------ time

func tick(g,dt: float):
	if not scene:
		return
	clock += dt
	air(g,dt)
	scene.sails.rotation.z += dt*.34
	for key in rests:
		rests[key] -= dt
	if not calm(g):
		return
	attend(g,dt)
	crows(g,dt)
	if absf(g.hero.position.x)<=9. or g.hero.position.z>190. or g.hero.position.z< -60.:
		sweep(g,80.)
		return
	settle_camps(g)
	hunt(g,dt)
	choir(g,dt)
	for key in g.foes.keys():
		if key>=FIRST and key<=LAST and g.foes[key].gone:
			if g.foes[key].purse:
				g.say("Il Gabelliere è sparito • Le corone sono perse")
			rests[key] = REST
			g.land.road.remove(g,key)

# Out in the open the eye goes further.
func air(g,_dt: float):
	var at: Vector3 = g.hero.position
	var now := smoothstep(14.,40.,absf(at.x)) if outside(at) and calm(g) else 0.
	if now!=haze:
		haze = now
		g.land.atmosphere.fog_density = lerpf(g.land.HAZE,THIN,haze)

func sweep(g,beyond:=0.):
	for key in g.foes.keys():
		if key>=FIRST and key<=LAST and g.foes[key].actor.position.distance_to(g.hero.position)>=beyond:
			g.land.road.remove(g,key)

func add(g,key: int,sort: int,at: Vector3):
	var spot: Vector3 = g.land.walkable(at,at)
	var foe = Foe.new(g.land,key,sort,spot,key,g.isle.strength(g))
	g.foes[key] = foe
	g.remaining[key] = foe.vital
	return foe

func settle_camps(g):
	for c in CAMPS.size():
		var plan: Array = CAMPS[c]
		var gap: float = Vector2(g.hero.position.x,g.hero.position.z).distance_to(plan[0])
		if gap>FORGET+20.:
			continue
		var base := FIRST+c*10
		var reach := 9.5 if plan[2] else NEAR
		var rose := false
		for i in plan[1].size():
			var key: int = base+i
			if g.foes.has(key):
				if gap>FORGET and not g.foes[key].alert:
					g.land.road.remove(g,key)
			elif gap<reach and rests.get(key,0.)<=0. and (plan[2] or gap>16. or not rests.has(key)):
				if plan[2] and rests.has(key) and gap<5.:
					continue
				rests.erase(key)
				var turn: float = i*TAU/plan[1].size()+c
				var foe = add(g,key,plan[1][i],terra.on(plan[0].x+sin(turn)*2.8,plan[0].y+cos(turn)*2.8))
				if plan[2]:
					foe.alert = true
					rose = true
		if rose:
			Foley.play(g.land,"gush",-3.,.6)
			g.impact.sparks(g.land,terra.on(plan[0].x,plan[0].y)+Vector3.UP*.5,Color("6fd8c0"))

# One wolf at a time leaves the ring and bites, better from behind.
func hunt(g,dt: float):
	pack_wait -= dt
	var ring := []
	for key in g.foes:
		var foe = g.foes[key]
		if key<FIRST or key>LAST or not foe.wolf or not foe.alert or foe.fled:
			continue
		if foe.turn:
			return
		ring.append(foe)
	if ring.is_empty() or pack_wait>0.:
		return
	pack_wait = 1.15 if ring.size()>2 else .7
	var best = ring[0]
	var least := INF
	for foe in ring:
		var score: float = g.facing.dot((foe.actor.position-g.hero.position).normalized())+randf()*.5
		if score<least:
			least = score
			best = foe
	best.turn = true
	best.wait = 0.

# While she sings, the fallen of her rows stand up again, once each.
func choir(g,dt: float):
	var weeper = g.foes.get(FIRST+CHOIR*10)
	if not weeper:
		calls.clear()
		return
	sung -= dt
	if sung<=0. and weeper.alert:
		sung = 7.
		Foley.at(g.land,weeper.actor.position,"echo",-7.,1.7)
	for call_ in calls.duplicate():
		call_[0] -= dt
		if call_[0]<=0.:
			calls.erase(call_)
			var foe = add(g,call_[1],Foe.FALLEN,call_[2])
			foe.vital = int(foe.vital*.6)
			g.remaining[call_[1]] = foe.vital
			foe.rising = 1.
			foe.alert = true
			foe.set_meta("raised",true)
			g.impact.sparks(g.land,call_[2]+Vector3.UP*.4,Color("d8e8ff"))
			g.say("La Prefica canta • Un caduto si rialza")

# ------------------------------------------------------------- the fallen

func fell(g,key: int,foe) -> bool:
	if key<FIRST or key>LAST:
		return false
	var at: Vector3 = foe.actor.position
	rests[key] = REST
	if foe.purse:
		g.satchel.coins = mini(9999,g.satchel.coins+foe.purse)
		g.say("Ripreso il maltolto • +%d corone"%foe.purse)
		Foley.play(g.land,"coins",-5.)
	var chief: bool = foe.family in [Foe.ALPHA,Foe.CHIEF,Foe.FERRYMAN,Foe.WEEPER]
	if chief:
		g.path.renown += 1
		g.say(foe.title+" cade   •   Fama +1")
		g.loot.spoils(g,g.loot.CHOSEN,at,12+randi()%6,g.loot.SOME,[],[0,1,2])
	elif not foe.has_meta("raised"):
		# They come in groups and come back: they carry little.
		g.loot.spoils(g,g.loot.COMMON,at,0 if foe.wolf or randf()<.5 else 1+randi()%3,g.loot.SCANT)
	match foe.family:
		Foe.ALPHA:
			Foley.at(g.land,at,"howl",0.,.8)
			for other in g.foes.values():
				if other is Foe and other.wolf:
					other.fled = true
					other.flight = 0.
			finish_task(g,0)
		Foe.WEEPER:
			calls.clear()
			finish_task(g,3)
		Foe.FALLEN:
			if key/10==(FIRST+CHOIR*10)/10 and g.foes.has(FIRST+CHOIR*10) and not foe.has_meta("raised"):
				calls.append([5.,key,at])
	if key>=WAVES and rings==3 and not g.foes.keys().any(func(k): return k>=WAVES and k<=LAST):
		finish_task(g,2)
	return true

func finish_task(g,i: int):
	if tasks[i]!=1:
		return
	tasks[i] = 2
	Foley.play(g.land,"bell",-7.,1.1)
	g.say(TASKS[i]+" • Fatto. Torna da "+PEOPLE[i])
	refresh(g)
	g.save.call_deferred()

# An Echo inside the ring of stones opens what they keep.
func listen(g):
	if scene and calm(g) and not opened&8 and not stones_awake and g.hero.position.distance_to(terra.on(Scene.CIRCLE.x,Scene.CIRCLE.y))<6.:
		stones_awake = true
		Foley.play(g.land,"bell",-2.,.5)
		for i in 7:
			var p: Vector2 = Scene.CIRCLE+Vector2(sin(i*TAU/7.),cos(i*TAU/7.))*5.4
			g.impact.sparks(g.land,terra.on(p.x,p.y)+Vector3.UP*2.4,Color("8f7bff"))
		g.say("Le pietre rispondono • Il forziere dietro di loro si apre")

var stones_awake := false

# --------------------------------------------------------------- talking

func at(g) -> int:
	for i in 4:
		if g.near(actors[i].position,2.8):
			return i
	return -1

func beacon(g) -> int:
	for i in 4:
		if not lit&(1<<i) and g.near(terra.on(Scene.BEACONS[i].x,Scene.BEACONS[i].y),3.7):
			return i
	return -1

func chest(g) -> int:
	for i in scene.chests.size():
		if not opened&(1<<i) and g.near(scene.chests[i][2],2.2):
			return i
	return -1

func sack(g) -> int:
	if tasks[1]==1:
		for i in 3:
			if not carried&(1<<i) and g.near(bags[i].position,2.):
				return i
	return -1

func at_bell(g) -> bool:
	return tasks[2]==1 and rings<3 and g.near(terra.on(BELL.x,BELL.y),2.6)

func verb(g) -> String:
	if not scene or not outside(g.hero.position) or not calm(g):
		return ""
	if at(g)>=0:
		return "Parla"
	if sack(g)>=0:
		return "Prendi"
	if at_bell(g):
		return "Suona"
	if chest(g)>=0:
		return "Apri"
	return "Accendi" if beacon(g)>=0 else ""

func interact(g,alt: bool) -> bool:
	if alt or verb(g)=="":
		return false
	if at(g)>=0:
		talk(g,at(g))
	elif sack(g)>=0:
		carried |= 1<<sack(g)
		Foley.play(g.land,"cloth",-3.,.7)
		if carried==7:
			finish_task(g,1)
		else:
			g.say("Un sacco con la spiga • %d di 3"%[0,1,1,2,1,2,2,3][carried])
	elif at_bell(g):
		toll(g)
	elif chest(g)>=0:
		unlock(g,chest(g))
	else:
		kindle(g,beacon(g))
	return true

func toll(g):
	if g.foes.keys().any(func(k): return k>=WAVES and k<=LAST):
		g.say("Prima gli Annegati • Poi un altro rintocco")
		return
	rings += 1
	Foley.play(g.land,"bell",2.,.55+.06*rings)
	g.say("Un rintocco • %d di 3   •   L’acqua si muove"%rings)
	for i in 2:
		var turn := rings*1.3+i*PI
		var foe = add(g,WAVES+rings*10+i,Foe.DROWNED,terra.on(BELL.x+4.6*sin(turn),BELL.y+4.6*cos(turn)))
		foe.alert = true
		g.impact.sparks(g.land,foe.actor.position+Vector3.UP*.4,Color("6fd8c0"))

func unlock(g,i: int):
	if i==3 and not stones_awake:
		g.say("Il coperchio non si muove • Usa Eco tra le pietre antiche")
		return
	opened |= 1<<i
	Foley.play(g.land,"open",-2.)
	var coins := 14+3*i
	g.satchel.coins = mini(9999,g.satchel.coins+coins)
	var more := ""
	# Every second chest holds a thing to wear. Never more than rare.
	if i%2:
		var id: int = g.loot.choose(g.loot.CHOSEN)
		more = "   •   %s"%g.loot.FINDS[id][0]
		g.loot.gain(g,id)
	elif g.satchel.tonics<9:
		g.satchel.tonics += 1
		more = "   •   Un tonico"
	g.say("Forziere • +%d corone%s"%[coins,more])
	refresh(g)

func kindle(g,i: int):
	lit |= 1<<i
	g.path.renown += 1
	var p: Vector3 = terra.on(Scene.BEACONS[i].x,Scene.BEACONS[i].y)
	g.atlas.reveal(p,VISION)
	Foley.play(g.land,"gush",-3.,.6)
	Foley.play(g.land,"bell",-6.,.8)
	for k in 4:
		g.impact.sparks(g.land,p+Vector3.UP*(4.4+k*.5),Color("ffb45a"))
	var n := 0
	for k in 4:
		n += lit>>k&1
	g.say("%s • Il fuoco si vede da lontano   •   Mappa rivelata   •   Fama +1"%LOOKOUTS[i] if n<4 else "Quattro fuochi, uno per ogni terra • Fama +4")
	if n==4:
		g.path.renown += 3
	refresh(g)

func talk(g,i: int):
	var head: String = PEOPLE[i].to_upper()+"   •   "+TRADES[i]
	var leave := ["Riprendi il cammino",g.close]
	match tasks[i]:
		0:
			g.land.road.sheet(g,head,ASKS[i],[["Ci penso io",take.bind(g,i)],leave])
		1:
			g.land.road.sheet(g,head,WAITS[i],[["Vado",g.close],["Lascia l’incarico",drop.bind(g,i)]])
		2:
			tasks[i] = 3
			if tracked==i:
				tracked = -1
			g.path.renown += 2
			g.satchel.coins = mini(9999,g.satchel.coins+45)
			g.satchel.tonics = mini(9,g.satchel.tonics+1)
			g.health = 100
			Foley.play(g.land,"coins",-6.)
			g.land.road.sheet(g,head,THANKS[i]+"\n\nFama +2   •   45 corone   •   Un tonico",[leave])
		3:
			g.health = 100
			g.say(PEOPLE[i]+" • "+LATER[i])

func take(g,i: int):
	tasks[i] = 1
	if i==0:
		rests.erase(FIRST)
	elif i==3:
		rests.erase(FIRST+CHOIR*10)
	carried = 0 if i==1 else carried
	rings = 0 if i==2 else rings
	follow(g,i)
	Foley.play(g.land,"page",-5.)
	g.say("Incarico • "+TASKS[i])
	finish(g)

func drop(g,i: int):
	tasks[i] = 0
	if tracked==i:
		tracked = -1
	finish(g)

func follow(g,i: int):
	tracked = i
	if i<0:
		return
	if g.bane.want:
		g.bane.end(g)
	g.isle.tracked = false
	g.sides.tracked = false
	g.sea.tracked = false
	g.seeking = 0
	g.land.ridge.tracked = false
	g.land.ridge.leaving = Ridge.upon(g.hero.position)
	g.satchel.destination = -1

func finish(g):
	g.close()
	g.refresh()
	g.save()
	g.view()

# --------------------------------------------------------------- guidance

func guiding(g) -> bool:
	return scene and tracked>=0 and calm(g) and tasks[tracked] in [1,2]

func target(g) -> Vector3:
	var i := tracked
	if tasks[i]==2:
		return actors[i].position
	if i==1:
		var best := INF
		var goal: Vector3 = bags[0].position
		for k in 3:
			var gap: float = g.hero.position.distance_to(bags[k].position)
			if not carried&(1<<k) and gap<best:
				best = gap
				goal = bags[k].position
		return goal
	if i==2:
		return terra.on(BELL.x,BELL.y)
	var key := FIRST+(0 if i==0 else CHOIR*10)
	if g.foes.has(key):
		return g.foes[key].actor.position
	var p: Vector2 = CAMPS[PACK if i==0 else CHOIR][0]
	return terra.on(p.x,p.y)

func guide(g,q):
	var i := tracked
	var goal := target(g)
	var stop := " Per lasciare l’incarico, parla di nuovo con %s."%PEOPLE[i]
	if tasks[i]==2:
		return q.step(g,TASKS[i],goal,2.8,"Torna da "+PEOPLE[i],"T Parla a "+PEOPLE[i],[KEY_E],"Hai fatto quello che serviva. Torna a raccontarlo.")
	var help: String = HINTS[i]+stop
	var combat = preload("res://combat_guide.gd")
	if i==1:
		if combat.focus(g):
			return combat.describe(q,g,"La farina di Berta",goal,"Prendi i sacchi con la spiga",help)
		return q.step(g,TASKS[1]+" • %d/3"%[0,1,1,2,1,2,2,3][carried],goal,2.,"Raggiungi i sacchi nel campo dei Gabellieri","T Prendi il sacco",[KEY_E],help)
	if i==2 and not combat.focus(g):
		return q.step(g,TASKS[2]+" • %d/3"%rings,goal,2.6,"Raggiungi il campanile a ovest" if rings<3 else "Affronta gli Annegati","T Suona la campana" if rings<3 else "Affronta gli Annegati",[KEY_E] if rings<3 else [],help)
	return combat.describe(q,g,TASKS[i],goal,["Segui il sentiero fino alla tana, a ovest","","Difenditi vicino al campanile","Cerca la Prefica in fondo ai filari"][i],help)

static func bits(n: int) -> int:
	var sum := 0
	while n:
		sum += n&1
		n >>= 1
	return sum

# Lines of the diary: the lands as a whole, then every errand in hand.
func entries(g) -> Array:
	var whole := bits(lit)==4 and bits(opened)==8 and tasks.all(func(t): return t==3)
	var list := [{"id":"Lande","icon":"forest","tint":"5a7a46","title":"Terre aperte","line":"Vedette %d/4 • Forzieri %d/8 • Incarichi %d/4"%[bits(lit),bits(opened),tasks.count(3)],"more":"A ovest la pineta e le paludi, a est i campi e le vigne. Dalle vedette accese si vede lontano: la mappa si apre tutto intorno.","on":whole,"pips":[0 if whole else bits(lit),0 if whole else 4]}]
	for i in 4:
		if tasks[i] in [1,2]:
			var entry := {"id":"Lande%d"%i,"icon":ICONS[i],"tint":TINTS[i],"title":TASKS[i],"line":"Torna da "+PEOPLE[i] if tasks[i]==2 else HINTS[i].get_slice(". ",0).trim_suffix(".")+".","on":false,"badge":"!","pips":[0,0]}
			if calm(g):
				entry.verb = "Lascia" if tracked==i else "Segui"
				entry.act = func():
					follow(g,-1 if tracked==i else i)
					finish(g)
			list.append(entry)
	return list

# ------------------------------------------------------------------- life

func attend(g,dt: float):
	for actor in actors:
		if not actor.visible:
			continue
		var way: Vector3 = g.hero.position-actor.position
		var gap := way.length()
		if gap>30.:
			continue
		if gap<6. and gap>.3:
			actor.rotation.y = lerp_angle(actor.rotation.y,atan2(-way.x,-way.z),1.-exp(-dt*2.4))
		actor.look.play("Talk" if gap<3.2 else "Wait",.45)
		actor.look.player.advance(dt)

func crows(g,dt: float):
	quiet -= dt
	var here: Vector3 = g.hero.position
	if startled>=0.:
		startled += dt
		scene.fly(startled)
		if startled>9.:
			startled = -1.
			scene.crows.hide()
			flock = -1
			quiet = 25.
		return
	if flock<0:
		if quiet>0. or not outside(here):
			return
		for i in FIELDS.size():
			var gap: float = FIELDS[i].distance_to(here.slide(Vector3.UP))
			if gap>22. and gap<60.:
				flock = i
				scene.settle_crows(terra.on(FIELDS[i].x,FIELDS[i].z))
				scene.fly(-1.)
				break
		return
	var gap: float = scene.crows.position.distance_to(here)
	if gap<11.:
		startled = 0.
		Foley.at(g.land,scene.crows.position,"cloth",0.,1.8)
	elif gap>75.:
		scene.crows.hide()
		flock = -1
