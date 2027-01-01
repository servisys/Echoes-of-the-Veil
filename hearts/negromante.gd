extends "res://hearts/heart.gd"

# Negromante: a small company of dead, each with its trade. The hero hardly
# fights: he raises, orders, moves and spends them. Whoever stands is paid with
# a part of the Essenza that does not come back until he falls.
const KEEP := 15.
const KINDS := {
	"guardiano":["Guardiano","shield","8fd0c0",{"look":"knight","hp":85.,"power":.16,"every":1.6,"speed":5.6,"guard":0.,"size":1.1}],
	"lama":["Lama","sword","8fffc0",{"look":"bones","hp":38.,"power":.36,"every":1.2,"speed":6.4,"guard":0.}],
	"spettro":["Spettro","ghost","cf92ff",{"look":"shade","hp":24.,"power":.3,"every":1.7,"reach":12.,"speed":5.,"guard":0.}]}
const PAGE := {
	"heart":["Servitori","Non combatti tu: comandi. Evoca chi ti serve, dai l’ordine, e sacrificali prima che cadano da soli. Ognuno in piedi trattiene 15 Essenza."],
	"specs":{"evocatore":"Ne reggi cinque invece di quattro, e ognuno di loro trattiene meno Essenza. Un tipo per ogni mestiere rende tutti più forti.","pestifero":"I servitori sono malati: contagiano chi toccano, e marciscono. Falli morire in mezzo ai nemici.","mietitore":"Prendi la falce: l’Assalto diventa un tuo colpo da vicino, tanto più forte quanti più servitori hai accanto, e li consuma."},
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

func top() -> int: return 5 if spec=="evocatore" else 4
func servants(id:="") -> Array:
	return c.minions.filter(func(m): return m.id.begins_with("s_") and (id=="" or m.id=="s_"+id))
func upkeep() -> float: return (10. if spec=="evocatore" else KEEP)*servants().size()

func weapon() -> float: return .5 if spec!="mietitore" else 1.
func fed() -> bool: return false
func brim() -> float: return 100.-upkeep()
func walks(_id) -> bool: return false
func span(id,n) -> float: return 3.6 if id=="assalto" and spec=="mietitore" else n

func block(id) -> String:
	if id in KINDS and servants().size()>=top():
		return "Più di %d servitori non li reggi"%top()
	if id in ["sacrificio","tributo","cerchia","armata"] and servants().is_empty():
		return "Non hai servitori"
	return ""

func raise(id: String,free:=false):
	var plan: Dictionary = KINDS[id][3].duplicate()
	plan.merge({"left":9999.,"tag":"morte","tint":KINDS[id][2],"rot":0.})
	if spec=="pestifero":
		plan.hp *= .7
		plan.power *= 1.1
	var m: Dictionary = c.summon("s_"+id,plan)
	if free:
		m.hp = m.max*.6
	return m

func does(id,k):
	match id:
		"lama","guardiano","spettro": raise(id)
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
					hit(k,.3 if m.id=="s_guardiano" else .62,"morte")
					c.by = ""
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
			d.energy = minf(brim(),d.energy+20.)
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
	if spec=="pestifero":
		infect(k)

func parted(_c,m):
	if m.id.begins_with("s_"):
		fallen += 1
		c.gain(1.)
		say("Caduto: "+KINDS[m.id.trim_prefix("s_")][0],"cf92ff")

func tune(_c,_k,m,_tag) -> float:
	if c.by.begins_with("s_") and spec=="evocatore" and KINDS.keys().all(func(id): return servants(id).size()>0):
		return m*1.25
	return m

func tick(_c,dt):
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
			m.hp -= dt*1.1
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
		if knows(id) and servants(id).is_empty():
			return id
	return "lama"

func think(f) -> Array:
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
	if d.energy<25. or d.gcd>0.:
		g.say("Serve Essenza • Aspetta un momento" if d.energy<25. else "")
		return
	d.gcd = 1.5
	d.energy -= 25.
	raise(id)
	g.say("%s si alza e ti segue"%KINDS[id][0])
