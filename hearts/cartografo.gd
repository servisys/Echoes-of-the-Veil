extends "res://hearts/heart.gd"

# Cartografo del Vuoto: two doors on the field, and whatever goes in from one
# comes out of the other: blows, enemies, the hero himself. The damage is in
# the distance between them, so the ground is the weapon.
const NEAR := 3.2
const PAGE := {
	"heart":["Varchi","Apri due varchi e tienili lontani fra loro. Ciò che entra da uno esce dall’altro: i tuoi colpi, i nemici, tu. Più strada saltano, più fanno male."],
	"specs":{"viandante":"Ogni attraversamento ti dà tre Passi: la Linea parte due volte. I varchi si consumano dopo tre passaggi, e ne servono sempre di nuovi.","geometra":"I varchi sono tre. Chi sta dentro il triangolo subisce la Linea insieme al bersaglio, e fatica a uscirne.","fratturatore":"I varchi diventano instabili e crescono. Falli collassare al momento giusto: dopo dodici secondi scoppiano da soli, anche su di te."},
	"world":"Segni un punto: premendo ancora ci torni, da 90 metri.",
	"res":["Vuoto","radar","6ae0ff","energia",8.],
	"J":["linea","Linea","map-marker-path","6ae0ff",1,"colpo",12.,0.,0.,1.5,15.,{"moving":true},[],"Una riga tracciata nell’aria, anche camminando. Se sei accanto a un varco esce dall’altro: più sono lontani, più ferisce.","tira attraverso il varco",[]],
	"K":["varco","Apri varco","door-open","b0f4ff",1,"segno",10.,1.2,0.,0.,0.,{},[],"Apri un varco dove sei. Al massimo due: il terzo cancella il più vecchio.","apri un varco qui",[]],
	"arts":[
		["lontano","Varco lontano","radar","8ae8ff",2,"segno",15.,4.,0.,1.,18.,{},[],"Apri un varco sotto i piedi del nemico.","mettigli un varco sotto i piedi",[]],
		["attraversa","Attraversa","run-fast","c8f4ff",4,"difesa",0.,6.,0.,0.,0.,{},[],"Passi al varco più lontano da te. Per 2 secondi subisci la metà.","cambia posto",[]],
		["devia","Devia","undo-variant","a8b8ff",6,"difesa",10.,14.,0.,0.,0.,{},[],"Per 3 secondi il prossimo colpo diretto a te entra in un varco ed esce sul nemico più vicino all’altro.","fai tornare indietro il colpo",["pericolo"]],
		["collasso","Collasso","star-four-points","3ab8ff",8,"slancio",30.,9.,0.,1.5,0.,{"span":22.},[],"I due varchi si chiudono di colpo: ferisce chi sta ai due capi e lungo la linea che li unisce. Più sono lontani, più fa male.","sono sulla linea dei varchi",[]],
		["spinta","Spinta nel varco","waves","8ab0ff",3,"controllo",12.,8.,0.,1.,15.,{},[],"Un nemico vicino a un varco viene buttato fuori dall’altro: perde il lancio e resta stordito. I più grandi restano, ma si feriscono.","buttalo nell’altro varco",[]],
		["scambio","Scambio","sync","d0c0ff",10,"controllo",15.,16.,0.,0.,16.,{},[],"Tu e il nemico vi scambiate di posto. Chi stava preparando un colpo lo lancia nel vuoto.","scambiati di posto",[]]],
	"faces":{"devia_c":["Colpo deviato","undo-variant","a8b8ff"]}}
var doors := []
var deflect := 0.
var steps := 0
var crossed := 0
var home := Vector3.INF

func start(_c):
	doors.clear()
	deflect = 0.
	steps = 0

func weapon() -> float: return .7
func most() -> int: return 3 if spec=="geometra" else 2

func open(at: Vector3):
	var z: Dictionary = c.zone("varco",Vector3(at.x,g.hero.position.y,at.z),1.6,60.,99.,"vuoto",{"age":0.,"used":0})
	doors.append(z)
	while doors.size()>most():
		c.zones.erase(doors.pop_front())

func shut(z):
	doors.erase(z)
	c.zones.erase(z)

func door(at: Vector3,r:=NEAR):
	var best = null
	for z in doors:
		var n: float = flat(z.pos-at).length()
		if n<=r and (not best or n<flat(best.pos-at).length()):
			best = z
	return best

# The other end of a door: the farthest from it.
func other(z):
	var best = null
	for o in doors:
		if o!=z and (not best or flat(o.pos-z.pos).length()>flat(best.pos-z.pos).length()):
			best = o
	return best

func reach_() -> float:
	return flat(doors[0].pos-other(doors[0]).pos).length() if doors.size()>1 else 0.

func inside(p: Vector3) -> bool:
	return doors.size()==3 and Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),PackedVector2Array(doors.map(func(z): return Vector2(z.pos.x,z.pos.z))))

func on_line() -> Array:
	if doors.size()<2:
		return []
	var a: Vector3 = doors[0].pos
	var b: Vector3 = other(doors[0]).pos
	return fighters(26.).filter(func(f): return flat(Geometry3D.get_closest_point_to_segment(f.actor.position,a,b)-f.actor.position).length()<2.4)

func block(id) -> String:
	if id in ["attraversa","collasso"] and doors.size()<2:
		return "Servono due varchi aperti"
	if id=="devia" and doors.is_empty():
		return "Serve un varco aperto"
	if id=="spinta":
		var f = g.battle_bar.current()
		if doors.size()<2:
			return "Servono due varchi aperti"
		if f and not door(f.actor.position,4.2):
			return "Il nemico deve essere vicino a un varco"
	return ""

func does(id,k):
	var f = foe(k)
	match id:
		"varco": open(g.hero.position)
		"lontano":
			open(f.actor.position)
			hit(k,.35,"vuoto")
		"linea": line(k)
		"attraversa": cross()
		"devia":
			deflect = 3.
			c.fx("shield",g.hero.position,"vuoto",1.2)
		"collasso": collapse()
		"spinta":
			var a = door(f.actor.position,4.2)
			var b = other(a)
			var long: float = flat(a.pos-b.pos).length()
			if f.singing() and not f.firm:
				d.cut(g,f)
			if not boss(f):
				f.actor.position = Vector3(b.pos.x,f.actor.position.y,b.pos.z)
				d.hold(g,f,"stordito",1.6)
				c.fx("burst",b.pos,"vuoto",1.4)
			hit(k,.7+.09*minf(14.,long)*(1.4 if boss(f) else 1.),"vuoto")
			wear(a)
		"scambio":
			var here: Vector3 = g.hero.position
			var there: Vector3 = f.actor.position
			f.stagger()
			if boss(f):
				c.a.go(there+flat(there-here).normalized()*2.4)
			elif c.a.go(there):
				f.actor.position = Vector3(here.x,there.y,here.z)
				d.hold(g,f,"rallentato",4.,.5)

func line(k: int):
	var from: Vector3 = g.hero.position
	var m := .8
	var a = door(from)
	var b = other(a) if a else null
	if b:
		m += .055*minf(16.,flat(a.pos-b.pos).length())
		c.fx("beam",from,"vuoto",.6,a.pos)
		from = b.pos
		for o in c.near(b.pos,2.6):
			if o!=k:
				hit(o,m*.5,"vuoto")
	c.fx("beam",from,"vuoto",.7,c.a.at(k))
	var also := []
	if inside(c.a.at(k)):
		also = fighters(24.).filter(func(o): return o.key!=k and inside(o.actor.position)).map(func(o): return o.key)
		m *= 1.2
	hit(k,m,"vuoto")
	for o in also:
		hit(o,m*.7,"vuoto")
	if steps>0:
		steps -= 1
		c.later(.2,func(): hit(k,m*.55,"vuoto"))

func wear(z):
	z.used += 1
	if spec=="viandante" and z.used>=3:
		shut(z)

func cross():
	var from: Vector3 = g.hero.position
	var far = null
	for z in doors:
		if not far or flat(z.pos-from).length()>flat(far.pos-from).length():
			far = z
	if not c.a.go(far.pos):
		return
	crossed += 1
	c.gain(flat(far.pos-from).length()*3.)
	c.buff("guard.varco",2.,.5)
	if spec=="viandante":
		steps = 3
		d.rests.attraversa = 2.5
	wear(far)

func collapse():
	var a = doors[0]
	var b = other(a)
	var long := minf(16.,flat(a.pos-b.pos).length())
	var grown: float = (a.age+b.age)*.5 if spec=="fratturatore" else 0.
	var m: float = .9+.13*long+grown*.1
	c.fx("beam",a.pos,"vuoto",2.4,b.pos)
	for o in on_line():
		var end: bool = door(o.actor.position,2.8+grown*.12)!=null
		hit(o.key,m*(1.3 if end else 1.),"vuoto")
	for z in [a,b]:
		c.fx("burst",z.pos,"vuoto",2.)
		shut(z)

func tick(_c,dt):
	deflect = maxf(0.,deflect-dt)
	for z in doors.duplicate():
		z.age += dt
		if not z in c.zones or flat(z.pos-g.hero.position).length()>45.:
			doors.erase(z)
			continue
		z.left = 30.
		if spec=="fratturatore":
			z.r = 1.6+z.age*.12
			if z.age>12.:
				# It bursts by itself, on everybody.
				c.blast(z.pos,z.r+.6,1.3,"vuoto")
				if flat(z.pos-g.hero.position).length()<z.r+.6:
					c.a.bleed(10.)
					say("Il varco ti è scoppiato addosso","ff9a7a")
				shut(z)
	if doors.size()==3:
		for f in fighters(24.):
			if inside(f.actor.position) and not boss(f):
				f.held.rallentato = [.4,.35,.4]

func fooled(f,hurt_) -> bool:
	if deflect<=0. or doors.is_empty():
		return false
	deflect = 0.
	var out = other(door(g.hero.position,99.)) if doors.size()>1 else doors[0]
	var near_: Array = c.near(out.pos,7.)
	var k: int = near_[0] if near_ else f.key
	c.fx("beam",f.actor.position,"vuoto",.8,out.pos)
	c.fx("beam",out.pos,"vuoto",.8,c.a.at(k))
	hit(k,1.1+hurt_*.7,"vuoto")
	say("Deviato","a8b8ff")
	return true

func ripe(f) -> bool: return f in on_line()

func think(f) -> Array:
	var here = door(g.hero.position)
	var long := reach_()
	if can("devia") and deflect<=0. and coming(1.2) and doors:
		return ["devia","fai tornare indietro il colpo",true]
	if can("spinta") and (f.singing() or gap(f)<5.):
		return ["spinta","buttalo nell’altro varco",true]
	if can("scambio") and f.wind>0. and f.wind<1.2 and f.firm and gap(f)<6.:
		return ["scambio","scambiati di posto e il colpo va a vuoto",true]
	if doors.size()<2:
		if can("lontano") and gap(f)>7.5 and (doors.is_empty() or flat(doors[0].pos-f.actor.position).length()>6.):
			return ["lontano","mettigli un varco sotto i piedi",true]
		if can("varco") and (doors.is_empty() or flat(doors[0].pos-g.hero.position).length()>7.):
			return ["varco","apri un varco qui, l’altro lontano",true]
	elif doors.size()<most() and can("varco") and not here and flat(doors[0].pos-g.hero.position).length()>5.:
		return ["varco","chiudi il triangolo"]
	if can("collasso") and f in on_line() and (long>7. or d.Rules.share(g,f)<.25) and (spec!="fratturatore" or doors[0].age>6.):
		return ["collasso","è sulla linea dei varchi"]
	if can("attraversa") and steps==0 and (gap(f)<3.6 and long>6. and (d.gcd>.3 or spec!="viandante") or d.Lore.threat(g,1.2)):
		return ["attraversa","allontanati: lui dovrà rifare la strada"]
	if can("linea"):
		return ["linea","tira attraverso il varco" if here and long>4. else "tieni la distanza"]
	return []

# The anchors of the class are another way of moving, not part of this one.
func shy(key: int) -> bool: return key==KEY_5

# Next to the door that is farther from the enemy.
func stand(f) -> Vector3:
	if doors.size()<2:
		if doors and flat(doors[0].pos-g.hero.position).length()<8. and gap(f)<13.:
			return spot(g.hero.position+flat(g.hero.position-doors[0].pos+Vector3(.1,0,.1)).normalized()*3.)
		return Vector3.INF
	var best = null
	for z in doors:
		if not best or flat(z.pos-f.actor.position).length()>flat(best.pos-f.actor.position).length():
			best = z
	return best.pos if flat(best.pos-g.hero.position).length()>2.4 and flat(best.pos-g.hero.position).length()<9. else Vector3.INF

func moment(id,f) -> String:
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var long := reach_()
	var list := [gauge("Distanza fra i varchi",long/16.,"6ae0ff","%d m"%roundi(long) if doors.size()>1 else ("un varco solo" if doors else "nessun varco"),[[.45,1.,"ffffff"]])]
	if spec=="viandante":
		list.append(dots("Passi",steps,3,"c8f4ff"))
	if spec=="fratturatore" and doors:
		list.append(gauge("Instabilità",doors[0].age/12.,"d08aff","",[[.5,.92,"ffe39a"]]))
	return list

func brand(f) -> Array:
	return [1.,"6ae0ff","Sulla linea"] if f in on_line() else []

# A door kept open: the first press marks the place, the second brings back.
func roam(_g):
	if home==Vector3.INF or home.distance_to(g.hero.position)>90. or home.distance_to(g.hero.position)<3.:
		home = g.hero.position
		c.fx("rise",home,"vuoto",1.4)
		g.say("Varco di ritorno • Da qui a 90 metri, premi ancora e torni in questo punto")
		return
	var from := home
	home = Vector3.INF
	if g.sea.place(g.hero.position)==g.sea.place(from) and g.descent.level==0 and not g.archive.inside(g):
		c.a.go(from)
	g.say("Varco di ritorno • Sei tornato indietro")
