extends "res://classes/base.gd"

# A creature built piece by piece from what the fight leaves on the ground.
# Which pieces, and in which order, is the plan of who builds.
const PIECES := {"artigli":"Artigli","costole":"Costole","ali":"Ali"}
const PLANS := {"Predatore":["artigli","ali","artigli","artigli","costole"],"Baluardo":["costole","costole","artigli","costole","ali"],"Rapace":["ali","artigli","ali","artigli","ali"]}
var parts := []
var plan := "Predatore"
var armed := []

func _init():
	page = {"id":"architetto","name":"Architetto d’Ossa","trunk":5,"group":"morte","roles":["Costrutti","Evocatore"],"hard":3,"tint":"e8e0c8","icon":"bone",
		"line":"Una creatura sola, costruita un osso alla volta.",
		"story":"Le ossa ricordano la forma che avevano. L’Architetto le ascolta, poi propone qualcosa di meglio.",
		"pool":{"name":"Ossa","icon":"bone","tint":"e8e0c8","max":10.,"pips":true,"text":"Una ogni due colpi, tre per ogni nemico ucciso. Servono per costruire."},
		"trait":{"name":"Cantiere","text":"Ogni Innesto aggiunge un pezzo alla creatura: Artigli per ferire, Costole per proteggerti, Ali per la rapidità. Fino a 5 pezzi."},
		"gear":"Seghe, scalpelli e bastoni, vesti da lavoro","blow":{"reach":7.,"tempo":.65,"power":1.15,"tag":"morte"},
		"duel":{"role":"Caster","far":12.,"strength":.95,"soak":1.,"ease":8.5,"rhythm":2.1,"weapon":"pickaxe","how":"Costruisci una creatura pezzo per pezzo mentre combatti, e decidi quando mandarla avanti.",
			"open":["Scheggia","bone","e8e0c8",27.,0.,"Una scheggia d’osso, anche in cammino. Apre una crepa, fino a tre.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{}],
			"burst":["Crollo","grave-stone","d8c8a0",40.,.9,"Si lancia da fermo in meno di un secondo. Fa esplodere le crepe, e ogni crepa ti lascia un Osso.","Le tre crepe sono accese e la terra sotto di te è sicura.",{"gain":1.}]},
		"arts":[art("Innesto","Innesto","bone","f0e8d0",0.,1.5,2.,"morte","Aggiungi il pezzo seguente del progetto. Se non c’è creatura, nasce ora.","Ogni volta che hai 2 Ossa, all’inizio.","nutre","aggiungi un pezzo"),
			art("Carica","Carica d’ossa","skull","fff4d8",14.,6.,0.,"morte","La creatura si scaglia sul nemico: ogni pezzo aggiunge il suo effetto. Senza creatura lanci una costola appuntita.","Con 3 o più pezzi.","colpo","manda la creatura")],
		"growth":["La creatura nasce già con due pezzi","La Carica d’ossa rende un Osso per nemico colpito"],
		"strong":"Costruisce la soluzione che serve; cresce durante lo scontro.","weak":"I primi secondi è quasi disarmato; perdere la creatura costa metà del lavoro.",
		"bond":"Il Negromante lascia Resti dove lui raccoglie Ossa; chi tiene fermi i nemici protegge il cantiere.",
		"specs":{
			"costruttore":{"name":"Costruttore","role":"Costrutti","icon":"cog","text":"Cambia progetto a scontro iniziato.","art":art("Progetto","Nuovo progetto","script-text","ffe8b0",0.,8.,0.,"morte","Passi da Predatore (danno) a Baluardo (difesa) a Rapace (rapidità). La creatura si rimonta subito e colpisce intorno.","Quando lo scontro cambia: difesa se ti attaccano, danno se è fermo.","nutre","cambia progetto"),"apex":"La creatura può avere 7 pezzi."},
			"colosso":{"name":"Colosso","role":"Evocatore","icon":"castle","text":"Mette tutto in un gigante, per poco.","art":art("Colosso","Colosso d’ossa","castle","f8f0d8",0.,20.,4.,"morte","Tutte le Ossa e i pezzi diventano un gigante per 14 secondi: schiaccia in largo e ti protegge.","Con molte Ossa e molti nemici.","nutre","alza il gigante"),"apex":"Quando il Colosso cade, ogni pezzo diventa una scheggia che ferisce."},
			"osteomante":{"name":"Osteomante","role":"Mischia","icon":"sword","text":"Smonta la creatura e la indossa.","art":art("Vestire","Vestire le ossa","sword-cross","ffffff",0.,14.,0.,"morte","Per 12 secondi i pezzi passano su di te: Artigli ai colpi, Costole alla difesa, Ali ai passi. Poi la creatura si ricompone.","Con 3 o più pezzi, quando vuoi colpire tu.","nutre","vestiti di ossa"),"apex":"Ogni colpo pesante lancia schegge d’osso davanti a te."}}}

func start(_c):
	parts = []
	armed = []

func top(c) -> int: return 7 if c.spec=="costruttore" and c.level>=5 else 5

func body(c) -> Dictionary:
	var b: Array = c.company("creatura")
	return b[0] if b else {}

func count(list: Array,id: String) -> int: return list.count(id)

func build(c):
	var b := body(c)
	var n: int = parts.size()
	var fit := {"power":.3+.17*count(parts,"artigli"),"every":maxf(.6,1.4-.17*count(parts,"ali")),"speed":5.+1.2*count(parts,"ali"),"guard":minf(.5,.08+.13*count(parts,"costole")),"size":.8+.09*n}
	var life: float = 70.+35.*count(parts,"costole")
	if b.is_empty():
		fit.merge({"look":"skeleton","left":INF,"hp":life,"tag":"morte","tint":"f0e8d0"})
		c.summon("creatura",fit)
	else:
		b.merge(fit,true)
		b.hp = minf(life,b.hp+life-b.max+15.)
		b.max = life

func graft(c):
	if parts.size()>=top(c):
		return false
	parts.append(PLANS[plan][parts.size()%5])
	return true

func act(c,slot,k) -> bool:
	match slot:
		0:
			if armed:
				c.a.tell("La creatura è su di te")
				return false
			var fresh: bool = body(c).is_empty()
			if fresh:
				parts = []
			if not graft(c):
				var b := body(c)
				if b.hp>=b.max:
					c.a.tell("La creatura è completa")
					return false
				b.hp = b.max
				return true
			if fresh and c.level>=2:
				graft(c)
			c.a.tell("Innesto • "+PIECES[parts.back()])
			build(c)
		1:
			var b := body(c)
			if b.is_empty():
				c.fx("bolt",c.a.me()+Vector3.UP,"morte",.7,c.a.at(k))
				c.hit(k,1.25+.2*armed.size(),"morte")
			else:
				b.pos = c.a.at(k)+c.flat(b.pos-c.a.at(k)).normalized()*1.4
				b.act = .4
				var keys: Array = c.blast(c.a.at(k),2.4+.3*count(parts,"ali"),.8+.33*count(parts,"artigli"),"morte",.45*count(parts,"costole"))
				if c.level>=4:
					c.gain(float(keys.size()))
		2:
			match c.spec:
				"costruttore":
					var names := PLANS.keys()
					plan = names[(names.find(plan)+1)%3]
					c.a.tell("Progetto: "+plan)
					for i in parts.size():
						parts[i] = PLANS[plan][i%5]
					if parts:
						build(c)
						c.blast(body(c).pos,3.5,.45+.17*parts.size(),"morte")
				"colosso":
					var n: float = c.drain()+4.+2.*parts.size()
					for m in c.company("creatura"):
						c.minions.erase(m)
					parts = []
					c.summon("colosso",{"look":"skeleton","left":14.,"hp":90.+12.*n,"power":.55+.05*n,"every":1.8,"speed":4.2,"reach":3.,"tag":"morte","tint":"f8f0d8","size":1.5+.05*minf(n,14.),"guard":.45,"mass":n})
				"osteomante":
					if parts.is_empty():
						c.a.tell("Prima costruisci")
						return false
					armed = parts.duplicate()
					for m in c.company("creatura"):
						c.minions.erase(m)
					c.buff("ossa",12.)
					c.buff("guard.ossa",12.,minf(.5,.12*count(armed,"costole")))
					c.buff("might.ossa",12.,.14*count(armed,"artigli"))
					c.buff("swift.ossa",12.,.09*count(armed,"ali"))
					c.buff("haste.ossa",12.,.12*count(armed,"ali"))
					c.a.reach(3.2)
	return true

var half := false
func strike(c,k,heavy):
	half = not half
	if half:
		c.gain(1.)
	if armed:
		c.hit(k,.35+.16*count(armed,"artigli"),"morte")
		if heavy and c.level>=5:
			c.cone(6.,.6,.8,"morte")

func bite(c,m,k):
	if m.id=="colosso":
		c.fx("ring",c.a.at(k),"morte",3.4)
		for f in c.near(c.a.at(k),3.4):
			if f!=k:
				c.hit(f,m.power*.8,"morte")

func parted(c,m):
	if m.id=="creatura":
		c.gain(2.+parts.size())
		parts = []
	elif m.id=="colosso":
		c.gain(3.)
		if c.level>=5:
			c.blast(m.pos,5.,.8+.08*m.mass,"morte")

func slew(c,_k,_at): c.gain(3.)

func tick(c,_dt):
	if armed and not c.has("ossa"):
		parts = armed
		armed = []
		c.a.reach(0.)
		build(c)

func status(c) -> String:
	if armed:
		return "Indossi %d pezzi"%armed.size()
	return "%s   %d pezzi"%[plan,parts.size()] if body(c) else "Costruisci"

func advise(c) -> int:
	if armed:
		return 1 if c.ready(1) else -1
	if c.spec=="osteomante" and c.ready(2) and parts.size()>=3:
		return 2
	if c.spec=="colosso" and c.ready(2) and c.pool+2.*parts.size()>=9.:
		return 2
	if c.spec=="costruttore" and c.ready(2) and parts.size()>=3 and c.near(body(c).pos,3.4):
		return 2
	if c.ready(0) and (parts.size()<top(c)) and c.company("colosso").is_empty():
		return 0
	return 1 if c.ready(1) else -1
