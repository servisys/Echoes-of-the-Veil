extends "res://classes/base.gd"

# Points nailed to the void. Between two of them the distance is whatever the
# one who drew them decides.
var pins := []
var walked := 0.
var before := Vector3.INF
var hops := 0

func _init():
	page = {"id":"cartografo","name":"Cartografo del Vuoto","trunk":1,"group":"arcano","roles":["Controllo","Mobilità"],"hard":3,"tint":"6ae0ff","icon":"compass-rose",
		"line":"Pianta ancore nel vuoto e decide lui quanto sono lontane.",
		"story":"La mappa del Velo cambia ogni notte. Il Cartografo ha smesso di seguirla, e ha cominciato a correggerla.",
		"pool":{"name":"Rotta","icon":"compass-rose","tint":"6ae0ff","max":100.,"text":"Cresce con la strada che fai, a piedi o attraverso le ancore. Rende più forti Piega e abilità del vuoto."},
		"trait":{"name":"Ancore","text":"Puoi avere due ancore. Con due piantate, l’Ancora ti porta alla più lontana e ferisce chi sta ai due capi."},
		"gear":"Bastoni, compassi e lame sottili, vesti","blow":{"reach":8.5,"tempo":.7,"power":1.25,"tag":"vuoto"},
		"duel":{"role":"Ranged","far":12.,"strength":.95,"soak":1.,"ease":9.,"rhythm":2.1,"weapon":"compass-rose","how":"Combatti spostandoti: ogni passo riempie la Rotta, e le ancore decidono dove il nemico andrà a finire.",
			"open":["Linea","map-marker-path","6ae0ff",26.,0.,"Una riga tracciata nell’aria, anche in cammino. Apre una crepa, fino a tre, e oltre 7 metri fa più male.","Ha meno di tre crepe. Meglio se resti distante.",{"far":1.15}],
			"burst":["Collasso","radar","3ab8ff",40.,0.,"Fa esplodere le crepe da lontano. Ogni crepa dà 6 Rotta, e la Schivata torna pronta.","Le tre crepe sono accese.",{"gain":6.,"dash":true}]},
		"arts":[art("Ancora","Ancora","map-marker-path","8ae8ff",0.,4.,0.,"vuoto","Pianti un’ancora dove sei. Con due ancore attraversi fino alla più lontana: entrambe scoppiano.","Una vicino ai nemici, una al sicuro.","nutre","pianta un’ancora"),
			art("Piega","Piega","waves","a8b8ff",14.,6.,0.,"vuoto","Pieghi lo spazio sotto il nemico: lo trascini verso l’ancora più vicina, o lontano da te. Più strada fa, più si ferisce.","Per togliertelo di dosso o portarlo dove vuoi.","colpo","piega lo spazio sotto di lui")],
		"growth":["Attraversare dà uno scudo","La Piega interrompe e lascia il nemico esposto"],
		"strong":"Non sta mai dove il nemico colpisce; sposta il campo.","weak":"Richiede spazio e preparazione; nelle stanze strette rende meno.",
		"bond":"Porta i nemici dentro Meteora, Tela e Faglia dei compagni.",
		"specs":{
			"viandante":{"name":"Viandante","role":"Mobilità","icon":"door-open","text":"Passa da un punto all’altro senza la strada in mezzo.","art":art("Passaggio","Passaggio","door-open","b0f4ff",0.,9.,0.,"vuoto","Salti 8 metri in avanti e ferisci chi attraversi. Hai due salti di fila.","Per entrare, colpire e uscire.","muove","attraversalo"),"apex":"Ogni salto riduce di 2 secondi Ancora e Piega."},
			"geometra":{"name":"Geometra","role":"Controllo","icon":"pentagram","text":"Chiude i nemici dentro una figura.","art":art("Figura","Figura chiusa","pentagram","8ab0ff",0.,14.,0.,"vuoto","Le ancore e la tua posizione diventano i vertici di una figura: per 6 secondi chi è dentro è ferito e trattenuto. Senza ancore è un cerchio.","Con due ancore piantate intorno ai nemici.","nutre","chiudi la figura"),"apex":"Chi esce dalla figura viene riportato al centro."},
			"fratturatore":{"name":"Fratturatore","role":"Danno","icon":"diamond-stone","text":"Non piega lo spazio: lo rompe.","art":art("Frattura","Frattura","diamond-stone","d08aff",14.,11.,0.,"vuoto","Apri una crepa sotto il nemico che cresce per 6 secondi e poi collassa. Ogni volta che attraversi, si allarga.","Dopo una Piega, sul gruppo raccolto.","colpo","apri la frattura"),"apex":"Il collasso trascina i nemici e colpisce una seconda volta."}}}

func start(_c):
	pins = []
	hops = 0
	before = Vector3.INF

func strength(c) -> float: return 1.+c.pool*.004

func act(c,slot,k) -> bool:
	match slot:
		0:
			if pins.size()<2:
				pins.append(c.a.me())
				c.zone("ancora",c.a.me(),.9,45.,9.,"vuoto")
				c.blast(c.a.me(),3.,.5,"vuoto")
				return true
			var far: Vector3 = pins[0] if pins[0].distance_to(c.a.me())>pins[1].distance_to(c.a.me()) else pins[1]
			var from: Vector3 = c.a.me()
			if far.distance_to(from)>40. or not c.a.go(far):
				c.a.tell("Le ancore si sono perse")
			else:
				c.blast(from,3.6,1.3*strength(c),"vuoto")
				c.blast(far,3.6,1.3*strength(c),"vuoto",.4)
				crossed(c,from.distance_to(far))
			pins = []
			for z in c.area("ancora"):
				c.zones.erase(z)
		1:
			var at: Vector3 = c.a.at(k)
			var goal := Vector3.INF
			for p in pins:
				if p.distance_to(at)<16. and (goal==Vector3.INF or p.distance_to(at)<goal.distance_to(at)):
					goal = p
			if c.level>=4:
				c.interrupt(k)
			var made: float = c.pull(k,goal,9.) if goal!=Vector3.INF else c.push(k,c.a.me(),5.)
			c.fx("beam",at,"vuoto",.8,c.a.at(k))
			c.hit(k,(1.15+.13*made+(.45 if c.a.boss(k) else 0.))*strength(c),"vuoto",.7)
			if c.level>=4:
				c.mark(k,"esposto",15.,15.,5.)
			c.gain(-20.)
		2:
			match c.spec:
				"viandante":
					var from: Vector3 = c.a.me()
					if not c.blink(8.) and not c.blink(4.):
						return false
					c.line(from,c.a.me(),1.8,1.25*strength(c),"vuoto")
					crossed(c,from.distance_to(c.a.me()))
					hops += 1
					if hops%2==1:
						c.again(2,5.)
					if c.level>=5:
						c.hasten(0,2.)
						c.hasten(1,2.)
				"geometra":
					var mid: Vector3 = c.a.me()
					var r := 4.5
					if pins:
						for p in pins:
							mid += p
						mid /= pins.size()+1.
						r = clampf(maxf(mid.distance_to(c.a.me()),mid.distance_to(pins[0]))+1.,4.5,9.)
					elif c.a.chosen():
						mid = c.a.at(c.a.chosen())
					c.zone("figura",mid,r,6.,1.,"vuoto",{"inside":[],"many":1.+.25*pins.size()})
				"fratturatore": c.zone("frattura",c.a.at(k),2.6,6.,1.,"vuoto",{"grown":0})
	return true

func crossed(c,metres: float):
	c.gain(metres*3.)
	if c.level>=2:
		c.ward(12.,5.)
	for z in c.area("frattura"):
		z.r += 1.
		z.grown += 1

func pulse(c,z,keys):
	match z.id:
		"figura":
			if c.level>=5:
				for f in z.inside:
					if c.alive(f) and not f in keys:
						c.pull(f,z.pos,8.)
						c.hit(f,.6,"vuoto")
			z.inside = keys.duplicate()
			for f in keys:
				c.halt(f,.45)
				c.hit(f,.42*z.many*strength(c),"vuoto")
		"frattura":
			z.r += .3
			for f in keys:
				c.hit(f,(.36+.12*z.grown)*strength(c),"vuoto")
			if z.left<=1.05 and not z.has("gone"):
				z.gone = true
				var at: Vector3 = z.pos
				var r: float = z.r
				c.later(.9,func():
					c.blast(at,r,1.3*strength(c),"vuoto",.5)
					if c.level>=5:
						for f in c.near(at,r+3.):
							c.pull(f,at,4.)
							c.hit(f,.7,"vuoto"))

func tick(c,_dt):
	var here: Vector3 = c.a.me()
	if before!=Vector3.INF:
		var d: float = minf(1.,before.distance_to(here))
		c.gain(d*2.2)
	before = here
	if pins and pins[0].distance_to(here)>45.:
		pins = []

func strike(c,_k,_heavy): c.gain(4.)

func status(_c) -> String: return "%d ancore"%pins.size() if pins.size()!=1 else "1 ancora"

func advise(c) -> int:
	if c.spec=="geometra" and c.ready(2) and c.near(c.a.me(),8.):
		return 2
	if c.spec and c.ready(2) and (c.spec!="viandante" or c.ahead(7.,.7)):
		return 2
	if c.ready(1) and c.a.chosen():
		return 1
	return 0 if c.ready(0) and (pins.size()<2 or c.near(c.a.me(),3.6).size()+c.near(pins[0],3.6).size()+c.near(pins[1],3.6).size()>0) else -1
