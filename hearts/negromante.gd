extends "res://hearts/heart.gd"

# Negromante: a small company of dead, each with its trade. The hero hardly
# fights: he raises, orders, moves and spends them. Whoever stands is paid with
# a part of the Essenza that does not come back until he falls.
#
# In the fights of the pilot rules (d.strict) the company is small and lasts:
# the Guardiano, who stands in front and is hated, and one who strikes. Nobody
# takes Essenza by standing. PILOT are those servants; KINDS the older ones,
# still used in raids and in groups.
const KEEP := 15.
const KINDS := {
	"guardiano":["Guardiano","shield","8fd0c0",{"look":"knight","hp":85.,"power":.16,"every":1.6,"speed":5.6,"guard":0.,"size":1.1}],
	"lama":["Lama","sword","8fffc0",{"look":"bones","hp":38.,"power":.36,"every":1.2,"speed":6.4,"guard":0.}],
	"spettro":["Spettro","ghost","cf92ff",{"look":"shade","hp":24.,"power":.3,"every":1.7,"reach":12.,"speed":5.,"guard":0.}]}
const PILOT := {
	"guardiano":{"look":"knight","hp":120.,"power":.3,"every":1.6,"speed":5.6,"guard":0.,"size":1.15},
	"lama":{"look":"bones","hp":50.,"power":.36,"every":1.2,"speed":6.4,"guard":0.},
	"spettro":{"look":"shade","hp":40.,"power":.3,"every":1.7,"reach":12.,"speed":5.,"guard":0.}}
# What the armour of the Guardiano takes away, and how soon he can be told to
# call somebody on himself again.
const ARMOUR := .25
const CALL := 12.
# Essenza that comes back each second, what an order asks.
const BREATH := 3.
const ORDER := 12.
# From this level an Evocatore keeps a third one.
const THIRD := 15
const PAGE := {
	"heart":["Servitori","Non combatti tu: comandi. Evoca chi ti serve, dai l’ordine, e sacrificali prima che cadano da soli. Ognuno in piedi trattiene 15 Essenza."],
	"specs":{"evocatore":"Ne reggi cinque invece di quattro, e ognuno di loro trattiene meno Essenza. Un tipo per ogni mestiere rende tutti più forti.","pestifero":"I servitori sono malati: contagiano chi toccano, e marciscono. Falli morire in mezzo ai nemici.","mietitore":"Prendi la falce: l’Assalto diventa un tuo colpo da vicino, tanto più forte quanti più servitori hai accanto, e li consuma."},
	"pilot":{"guardiano":"Un morto in armatura, 120 vita: si fa odiare e prende i colpi al posto tuo. Quando è in piedi questo tasto diventa Provoca.","lama":"Un morto armato, 50 vita: colpisce da vicino il nemico che scegli. Prende il posto dello Spettro.","spettro":"Un’ombra, 40 vita: colpisce da lontano, e il nemico ferisce il 10% in meno. Prende il posto della Lama.","sacrificio":"Il servitore più malconcio esplode sul bersaglio: ferisce tutti lì attorno e spezza un lancio. Non costa nulla, ma lo perdi.","cerchia":"Ordine: per 6 secondi tutti si stringono intorno a te e prendono loro i colpi diretti a te, anche la Lancia d’ombra."},
	"call":["provoca_g","Provoca","shield","8fd0c0",2,"provoca",0.,12.,0.,0.,20.,{},[],"Ordine: il Guardiano sfida il nemico che hai scelto, che per 4 secondi guarda solo lui.","sta guardando te: fallo voltare",[]],
	"world":"Evochi in anticipo: i servitori ti seguono sulla strada.",
	"res":["Essenza","candle","a8e0c0","energia",7.],
	"J":["assalto","Assalto","skull","cf92ff",1,"colpo",0.,0.,0.,1.5,22.,{"moving":true},[["hit",.2,"morte"]],"Ordine: tutti i servitori si gettano sul bersaglio e colpiscono subito. Da solo vali poco.","mandali all’assalto",[]],
	"K":["lama","Evoca Lama","bone","8fffc0",1,"segno",25.,1.,1.2,1.5,0.,{},[],"Un morto armato: colpisce svelto e cade presto. Al massimo quattro servitori.","ti manca chi colpisce",[]],
	"arts":[
		["guardiano","Evoca Guardiano","shield","8fd0c0",2,"segno",30.,4.,1.2,1.5,0.,{},[],"Un morto in armatura: i nemici vicini a lui colpiscono lui invece di te.","ti serve chi prende i colpi",[]],
		["spettro","Evoca Spettro","ghost","b89cff",4,"segno",25.,3.,1.2,1.5,0.,{},[],"Un’ombra che colpisce da lontano e indebolisce: il nemico ferisce il 10% in meno.","ti manca uno Spettro",[]],
		["cerchia","Cerchia","circle-double","c8ffe0",6,"difesa",0.,20.,0.,0.,0.,{},[],"Ordine: per 6 secondi tutti si stringono intorno a te e prendono loro i colpi. Intanto non attaccano.","stringili intorno a te",["pericolo"]],
		["armata","Marcia dei morti","account-group","ffe0a0",8,"slancio",0.,45.,0.,0.,0.,{"pool":2.},[],"Spende tutti i Resti: i servitori tornano interi e per 8 secondi colpiscono al doppio della velocità.","la schiera è pronta",[]],
		["sacrificio","Sacrificio","grave-stone","ff9ac0",3,"controllo",0.,3.,0.,1.,22.,{},[],"Il servitore più malconcio esplode sul bersaglio: ferisce tutti lì attorno, spezza un lancio e ti ridà 20 Essenza.","fanne esplodere uno",[]],
		["tributo","Tributo","heart-pulse","ff7a9a",10,"cura",0.,9.,0.,1.,0.,{},[],"Prendi la vita di un servitore: ti cura di quanta ne ha, fino a 35.","prendi la loro vita",[]]],
	"faces":{"peste_s":["Contagio","mushroom","a8d84a"]}}
var circle := 0.
var march := 0.
var fallen := 0

# With few keys there is one to raise them all: whoever is missing stands up.
func guise(r: Array) -> Array:
	if r[0]=="guardiano" and lean() and not d.few(g) and servants("guardiano"): return PAGE.call
	if PAGE.pilot.has(r[0]) and lean():
		var told := r.duplicate()
		told[13] = PAGE.pilot[r[0]]
		r = told
	if r[0]!="lama" or not d.few(g): return r
	var id := missing()
	var it: Array = r
	for one in PAGE.arts:
		if one[0]==id: it = one
	it = it.duplicate()
	it[1] = "Evoca"
	return it
func knows(id) -> bool:
	if not d.few(g) or not id in KINDS: return super.knows(id)
	return id=="lama" or PAGE.arts.any(func(r): return r[0]==id and g.path.level()>=r[4])
# One key for everybody is easier: taking their life back has to wait longer.
func rest(id,n) -> float:
	if not d.few(g): return n
	return minf(n,1.) if id in KINDS else (22. if id=="tributo" else n)

func start(_c):
	circle = 0.
	march = 0.

# The small company that lasts.
func lean() -> bool: return d.strict(g)
func most(id: String) -> int:
	return 1 if id=="guardiano" else top()-1
func strikers() -> Array: return servants().filter(func(m): return m.id!="s_guardiano")
func price(id,n) -> float: return (ORDER if id=="assalto" else (25. if id=="guardiano" else n)) if lean() else n
func breath_(n: float) -> float: return BREATH if lean() and d.fighting else n

func top() -> int:
	if lean(): return 3 if spec=="evocatore" and g.path.level()>=THIRD else 2
	return 5 if spec=="evocatore" else 4
func servants(id:="") -> Array:
	return c.minions.filter(func(m): return m.id.begins_with("s_") and (id=="" or m.id=="s_"+id))
func upkeep() -> float: return 0. if lean() else (10. if spec=="evocatore" else KEEP)*servants().size()

# More bodies would be more confusion: the two arts that raised them mend and
# strike instead, as long as the company is small.
const MENDS := ["Ossa","Ricuci le ossa","skull-crossbones","8fffc0",0.,18.,"Ridai 45 vita al Guardiano, o al servitore più malconcio.","Il Guardiano è sotto metà vita."]
const SPINES := {"title":"Spine d’ossa","text":"Spendi fino a 4 Resti: ossa escono da terra sotto il bersaglio, e feriscono chi è entro 4 metri.","when":"Con 3 o più Resti, meglio se i nemici sono vicini fra loro.","kind":"spende","why":"hai Resti da spendere","reach":18.}
func own_art(slot: int) -> Array: return MENDS if slot==1 and lean() else []
func hurt_one():
	var list := servants("guardiano") if servants("guardiano") and servants("guardiano")[0].hp<servants("guardiano")[0].max*.7 else servants()
	list = list.filter(func(m): return m.hp<m.max-1.)
	list.sort_custom(func(a,b): return a.hp/a.max<b.hp/b.max)
	return list[0] if list else null
func does_art() -> bool:
	var m = hurt_one()
	if m==null:
		g.say("Nessun servitore è ferito")
		return false
	m.hp = minf(m.max,m.hp+45.)
	c.fx("rise",m.pos,"morte",1.)
	return true
func art_moment() -> String:
	return "il Guardiano è malconcio" if servants("guardiano") and servants("guardiano")[0].hp<servants("guardiano")[0].max*.55 else ""

func weapon() -> float: return .5 if spec!="mietitore" else 1.
func fed() -> bool: return false
func brim() -> float: return 100.-upkeep()
func walks(_id) -> bool: return false
func span(id,n) -> float: return 3.6 if id=="assalto" and spec=="mietitore" else n

func block(id) -> String:
	if lean():
		if id in KINDS and servants(id): return "%s è già in piedi"%KINDS[id][0]
		if id=="provoca_g" and servants("guardiano").is_empty(): return "Il Guardiano non c’è"
	elif id in KINDS and servants().size()>=top():
		return "Più di %d servitori non li reggi"%top()
	if id in ["sacrificio","tributo","cerchia","armata"] and servants().is_empty():
		return "Non hai servitori"
	return ""

func raise(id: String,free:=false):
	var plan: Dictionary = (PILOT[id] if lean() else KINDS[id][3]).duplicate()
	if lean() and id!="guardiano":
		# Another one who strikes takes the place of the first.
		var old := strikers()
		if old.size()>=most(id):
			fallen -= 1
			c.part(old[0])
	plan.merge({"left":9999.,"tag":"morte","tint":KINDS[id][2],"rot":0.})
	if spec=="pestifero":
		plan.hp *= .7 if not lean() else .85
		plan.power *= 1.1
	var m: Dictionary = c.summon("s_"+id,plan)
	if free:
		m.hp = m.max*.6
	if lean() and id=="guardiano":
		for f in fighters(14.): Rules.anger(g,f,Rules.SERVANT+m.n,30.)
	return m

# A blow that was for one of them.
func struck_servant(f,m,hurt_: float):
	if m==null: return
	var n: float = d.Director.pain_servant(g,f,hurt_)
	var less: float = n*(ARMOUR if m.id=="s_guardiano" else 0.)
	c.fx("spark",m.pos,"morte",1.)
	d.ledger.add("servants",n-less)
	d.ledger.add("avoided",less)
	c.hurt(m,n-less)

func does(id,k):
	match id:
		"lama","guardiano","spettro":
			raise(id)
			if d.fighting: d.ledger.add("raised")
		"provoca_g":
			var f = foe(k)
			var m: Dictionary = servants("guardiano")[0]
			Rules.provoke(g,f,Rules.SERVANT+m.n)
			m.prey = k
			c.fx("shield",m.pos,"morte",1.2)
			g.heft.star(g.land,f.actor.position+Vector3.UP*1.8,Color("8fd0c0"),2.)
			pop(f,"Guarda il Guardiano","8fd0c0")
		"assalto":
			circle = 0.
			if spec=="mietitore":
				var near_: Array = servants().filter(func(m): return c.flat(m.pos-g.hero.position).length()<7.)
				hit(k,.75+.4*near_.size(),"morte")
				c.fx("fan",g.hero.position,"morte",3.6,g.hero.position+g.facing*3.6)
				for m in near_:
					c.hurt(m,5.)
				if near_:
					c.heal(3.*near_.size())
				return
			for m in servants():
				m.prey = k
				if c.flat(m.pos-c.a.at(k)).length()<maxf(5.,m.reach+1.):
					m.act = .4
					c.by = m.id
					c.by_n = m.n
					hit(k,.3 if m.id=="s_guardiano" else .62,"morte")
					c.by = ""
					c.by_n = 0
					c.fx("spark",c.a.at(k),"morte",1.)
		"cerchia":
			circle = 6.
			c.fx("shield",g.hero.position,"morte",1.6)
		"armata":
			march = 8.
			c.drain()
			for m in servants():
				m.hp = m.max
				c.fx("rise",m.pos,"morte",1.)
		"sacrificio":
			var list := servants()
			list.sort_custom(func(a,b): return a.hp/a.max<b.hp/b.max)
			var m: Dictionary = list[0]
			var at: Vector3 = c.a.at(k)
			m.pos = at
			if g.foes.has(k) and g.foes[k].singing() and not g.foes[k].firm:
				d.cut(g,g.foes[k])
			c.part(m)
			c.blast(at,4.5,1.+.7*m.hp/m.max+(.6 if spec=="pestifero" else 0.),"morte")
			if spec=="pestifero":
				for o in c.near(at,5.):
					infect(o)
			if not lean(): d.energy = minf(brim(),d.energy+20.)
		"tributo":
			var list := servants()
			list.sort_custom(func(a,b): return a.hp>b.hp)
			var m: Dictionary = list[0]
			var n := minf(35.,m.hp)
			c.fx("beam",m.pos,"morte",.6,g.hero.position)
			c.heal(n)
			c.hurt(m,n)

func infect(k: int):
	c.dot(k,"peste_s",.17,5,1.2,"natura")

func bite(_c,m,k):
	if not m.id.begins_with("s_"):
		return
	if m.id=="s_spettro" and g.foes.has(k):
		g.foes[k].held.fiacco_t = [2.4,.1,2.4]
	if m.id=="s_guardiano" and lean():
		# He stands in front of all of them, not only of the one he strikes.
		for f in fighters(20.):
			if c.flat(f.actor.position-m.pos).length()<7.: Rules.anger(g,f,Rules.SERVANT+m.n,5.)
	if spec=="pestifero":
		infect(k)

func parted(_c,m):
	if m.id.begins_with("s_"):
		fallen += 1
		if d.fighting: d.ledger.add("lost")
		c.gain(1.)
		say("Caduto: "+KINDS[m.id.trim_prefix("s_")][0],"cf92ff")

func tune(_c,_k,m,_tag) -> float:
	if lean():
		return m*1.15 if c.by.begins_with("s_") and spec=="evocatore" and servants().size()>=top() else m
	if c.by.begins_with("s_") and spec=="evocatore" and KINDS.keys().all(func(id): return servants(id).size()>0):
		return m*1.25
	return m

func alter():
	if not lean():
		c.altered.clear()
	elif spec=="evocatore" and not c.altered.has(c.PATH):
		var p: Dictionary = c.trade.data().specs.evocatore.art.duplicate()
		p.merge(SPINES,true)
		c.altered[c.PATH] = p

func tick(_c,dt):
	alter()
	circle = maxf(0.,circle-dt)
	march = maxf(0.,march-dt)
	for m in servants():
		if circle>0.:
			m.post = g.hero.position+c.a.heading().rotated(Vector3.UP,m.n*1.6)*1.5
			m.idle = false
		else:
			m.erase("post")
		if march>0.:
			m.wait -= dt
		if spec=="pestifero" and d.fighting:
			m.hp -= dt*(1.1 if not lean() else .5)
			if m.hp<=0.:
				c.blast(m.pos,3.5,.7,"natura")
				c.part(m)
		elif not d.fighting and m.hp<m.max:
			m.hp = minf(m.max,m.hp+dt*4.)

# Whoever wants the hero finds the dead in between.
func fooled(f,hurt_) -> bool:
	var list := servants()
	if list.is_empty():
		return false
	if lean():
		# With true hate nobody needs to guess: only the circle stands in between.
		if circle<=0.: return false
		var front := servants("guardiano")
		c.fx("beam",g.hero.position,"morte",.5,(front if front else list)[0].pos)
		d.ledger.add("avoided",d.director.pain(g,f,Rules.harm(f)))
		struck_servant(f,(front if front else list)[0],hurt_*.7)
		return true
	var who = null
	if circle>0.:
		who = list[randi()%list.size()]
	else:
		for m in servants("guardiano"):
			if c.flat(m.pos-f.actor.position).length()<5.5:
				who = m
	if who==null:
		return false
	c.fx("spark",who.pos,"morte",1.2)
	c.hurt(who,float(Rules.harm(f))*hurt_*(.7 if circle<=0. else .55)*(d.yard.wear if d.yard else 1.))
	return true

func ripe(f) -> bool: return servants().any(func(m): return m.prey==f.key)

func missing() -> String:
	if servants().size()>=top() or spec=="mietitore" and servants().size()>=3:
		return ""
	for id in ["guardiano","lama","spettro"]:
		if lean() and id!="guardiano" and strikers().size()>=most(id): continue
		if knows(id) and servants(id).is_empty():
			return id
	return "lama" if not lean() else ""

# What is worth doing with the small company.
func lead(f) -> Array:
	var list := servants()
	var blow = coming(2.)
	if can("cerchia") and list and (blow and grave(blow) and not (blow.singing() and not blow.firm and g.parry_wait<=0.) or g.health<35):
		return ["cerchia","stringili intorno a te",true]
	if can("tributo") and g.health<45 and list: return ["tributo","prendi la loro vita",true]
	if servants("guardiano").is_empty() and knows("guardiano"):
		if can("guardiano"): return ["guardiano","serve chi prende i colpi",true]
		if d.energy<25.: return [null,"Tieni l’Essenza per il Guardiano",true]
	if can("guardiano") and servants("guardiano") and Rules.quarry(g,f)==0 and not f.weave=="lancia_o":
		return ["guardiano",PAGE.call[14],true]
	if can("sacrificio") and f.singing() and not f.firm and grave(f) and g.parry_wait>0. and strikers(): return ["sacrificio","spezza il lancio",true]
	if can("sacrificio") and strikers().any(func(m): return m.hp<m.max*.25): return ["sacrificio","sta per cadere: usalo adesso",true]
	if art_moment() and d.art_check(g,KEY_6)=="" and d.Lore.rest(g,KEY_6)<=0. and d.known(g,KEY_6): return []
	var need := missing()
	if need and can(need): return [need,"ti manca: "+KINDS[need][0],true]
	if need and d.energy<25. and knows(need) and d.known(g,KEY_J): return [null,"Tieni l’Essenza: ti manca "+KINDS[need][0],true]
	if can("armata") and c.pool>=3. and list.any(func(m): return m.hp<m.max*.5): return ["armata","tornano interi",true]
	return ["assalto","mandali all’assalto"] if can("assalto") else [null,"L’Essenza torna da sé: i servitori colpiscono intanto"]

func think(f) -> Array:
	if lean() and not d.few(g): return lead(f)
	var list := servants()
	var weak: bool = list.any(func(m): return m.hp<m.max*.35)
	if can("tributo") and g.health<55 and list:
		return ["tributo","prendi la loro vita",true]
	if can("cerchia") and list.size()>1 and (coming(1.4) and grave(coming(1.4)) or g.health<45):
		return ["cerchia","stringili intorno a te",true]
	if can("sacrificio") and weak and circle<=0.:
		return ["sacrificio","uno sta per cadere: usalo adesso",true]
	if can("armata") and list.size()>=mini(3,top()-1) and c.pool>=3.:
		return ["armata","la schiera è pronta"]
	var need := missing()
	if need and can(need) and not d.Lore.threat(g,1.4):
		return [need,{"guardiano":"serve un Guardiano che prenda i colpi","lama":"serve una Lama che colpisca","spettro":"serve uno Spettro che lo indebolisca"}[need] if d.few(g) else "ti manca: "+KINDS[need][0],true]
	if can("sacrificio") and c.near(f.actor.position,4.5).size()>2 and list.size()>=3:
		return ["sacrificio","sono vicini fra loro"]
	return ["assalto","mandali all’assalto"] if can("assalto") else []

func moment(id,f) -> String:
	if id=="provoca_g":
		return PAGE.call[14] if f and Rules.quarry(g,f)==0 and f.weave!="lancia_o" else ""
	if id in KINDS:
		return "ti manca: "+KINDS[id][0] if missing()==id else ""
	var t: Array = think(f) if f else []
	return t[1] if t and t[0]==id else ""

func panel() -> Array:
	var list := []
	for m in servants():
		var kind: Array = KINDS[m.id.trim_prefix("s_")]
		list.append([kind[1],kind[2],"",m.hp/m.max,march>0. or circle>0.])
	for i in top()-list.size():
		list.append(["","6a6070","",1.,false])
	return [slots("Cerchia %d"%ceili(circle) if circle>0. else ("Marcia %d"%ceili(march) if march>0. else ""),list)]

func brand(f) -> Array:
	var n := servants().filter(func(m): return m.prey==f.key).size()
	return [float(n)/top(),"8fffc0","%d addosso"%n] if n else []

# The dead can be called before the fight, when there is time to choose them.
func roam(_g):
	if servants().size()>=top():
		g.say("La schiera è al completo")
		return
	var id := missing()
	if not id:
		g.say("La schiera è al completo")
		return
	if d.energy<25. or d.gcd>0.:
		g.say("Serve Essenza • Aspetta un momento" if d.energy<25. else "")
		return
	d.gcd = 1.5
	d.energy -= 25.
	raise(id)
	g.say("%s si alza e ti segue"%KINDS[id][0])
