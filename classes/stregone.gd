extends "res://classes/base.gd"

# Power without a book: the more it is used the stronger and the less steady it
# gets, until it breaks loose in a surge nobody chose.
const WILD := ["fuoco","gelo","fulmine"]

func _init():
	page = {"id":"stregone","name":"Stregone","trunk":1,"group":"arcano","roles":["Magia","Danno esplosivo"],"hard":2,"tint":"ff7ad0","icon":"flash",
		"line":"Più osa, più è forte. Finché la magia non fa di testa sua.",
		"story":"Il Velo non gli ha insegnato niente: gli è passato dentro da bambino, e ogni tanto ripassa.",
		"pool":{"name":"Instabilità","icon":"flash","tint":"ff7ad0","max":100.,"text":"Sale con ogni magia e aumenta i danni fino a due quinti in più. A 100 scoppia un’Ondata."},
		"trait":{"name":"Ondata","text":"A Instabilità piena succede una cosa a caso tra quattro: esplosione, cura, balzo o ritorno di fiamma. Poi si riparte da zero."},
		"gear":"Bacchette e bastoni, vesti","blow":{"reach":9.,"tempo":.6,"power":1.15,"tag":"arcano"},
		"duel":{"role":"Caster","far":13.,"strength":1.02,"soak":1.,"ease":8.5,"rhythm":2.,"weapon":"gesture-tap","how":"Ogni magia ti rende più forte e più instabile. Decidi fin dove salire prima che scoppi un’Ondata.",
			"open":["Scintilla","flash","ff9ae0",26.,.9,"Si lancia da fermo in meno di un secondo. Apre una crepa, fino a tre. Instabilità +5.","Ha meno di tre crepe e la terra sotto di te è sicura.",{"gain":5.}],
			"burst":["Detonazione","flare","ff5ac0",40.,0.,"Fa esplodere le crepe da lontano e investe chi è vicino. Ogni crepa alza l’Instabilità di 6.","Le tre crepe sono accese. È immediata: puoi usarla anche in corsa.",{"splash":4.5,"gain":6.}]},
		"arts":[art("Caos","Dardo del caos","star-four-points","ff8ae0",15.,3.5,0.,"arcano","Un dardo che nasce fuoco, gelo o fulmine: brucia, blocca o salta sul vicino. Instabilità +20.","Sempre: è il modo per salire.","apre","lancia il caos",15.),
			art("Scarica","Scarica","flash","ffd0ff",0.,7.,0.,"fulmine","Un ventaglio di energia davanti a te fino a 7 metri. Instabilità +25.","Con più nemici davanti e l’Instabilità già alta.","apre","colpisci in largo",6.5)],
		"growth":["Il Dardo del caos porta due elementi insieme","La Scarica respinge i nemici"],
		"strong":"Il danno più alto tra chi lancia, quando rischia.","weak":"L’Ondata può fargli male; nessuna difesa stabile.",
		"bond":"Il Custode Sanguigno e il Chierico coprono i ritorni di fiamma; i suoi elementi innescano le reazioni del Mago.",
		"specs":{
			"drago":{"name":"Sangue di drago","role":"Mischia magica","icon":"flare","text":"Si avvicina e soffia fuoco, coperto di scaglie.","art":art("Soffio","Soffio del drago","flare","ff8a3a",0.,9.,0.,"fuoco","Un cono di fuoco di 8 metri. Per 5 secondi le scaglie fermano un terzo dei danni.","Quando i nemici ti vengono addosso.","apre","brucialo da vicino",7.5),"apex":"L’Ondata diventa sempre Forma di drago: 6 secondi di forza e scaglie."},
			"tempesta":{"name":"Tempesta","role":"Danno a catena","icon":"flash","text":"I fulmini saltano da un nemico all’altro.","art":art("Catena","Catena di fulmini","flash","a8d8ff",16.,8.,0.,"fulmine","Un fulmine che salta fino a 5 nemici. Su un nemico solo torna indietro tre volte.","Con i nemici vicini tra loro.","apre","il fulmine salta e torna",16.),"apex":"Camminare carica: ogni 8 metri la Catena torna un secondo prima."},
			"selvaggia":{"name":"Magia selvaggia","role":"Azzardo","icon":"drama-masks","text":"Tira i dadi con il Velo.","art":art("Dado","Dado del Velo","drama-masks","ff9adf",16.,9.,0.,"arcano","Tiri un dado: da 1, una scintilla, a 6, un cataclisma. Il tiro decide danni, area ed effetto.","Quando vuoi provarci. Con l’Instabilità alta il dado vale di più.","spende","tira il dado"),"apex":"Tiri due dadi e tieni il migliore."}}}

func act(c,slot,k) -> bool:
	match slot:
		0:
			for i in 2 if c.level>=2 else 1:
				var id: String = WILD[c.roll(3)-1]
				c.fx("bolt",c.a.me()+Vector3.UP,id,.8,c.a.at(k))
				c.hit(k,1.15 if i==0 else .5,id)
				spark(c,k,id)
			c.gain(20.)
		1:
			for f in c.cone(7.,.4,1.35,"fulmine"):
				if c.level>=4:
					c.push(f,c.a.me(),2.)
			c.gain(25.)
		2:
			match c.spec:
				"drago":
					for f in c.cone(8.,.55,1.2,"fuoco"):
						c.dot(f,"fuoco",.2,4,.8,"fuoco")
					c.buff("guard.scaglie",5.,.33)
				"tempesta":
					var at: Vector3 = c.a.me()+Vector3.UP
					var hitten := []
					var f: int = k
					for i in 5:
						c.fx("bolt",at,"fulmine",.6,c.a.at(f))
						at = c.a.at(f)
						c.hit(f,1.25*pow(.85,i),"fulmine")
						hitten.append(f)
						var next: Array = c.near(at,7.).filter(func(o): return not o in hitten)
						if next.is_empty():
							for j in 3:
								c.hit(k,.35,"fulmine")
							break
						f = next[0]
				"selvaggia":
					var n: int = c.roll(6)
					if c.level>=5:
						n = maxi(n,c.roll(6))
					c.a.tell("Il dado dice %d"%n)
					match n:
						1: c.hit(k,.7,"fuoco")
						2: c.hit(k,1.2,"gelo",1.2)
						3:
							c.hit(k,1.4,"natura")
							c.heal(15.)
						4: c.blast(c.a.at(k),4.,1.6,"fulmine")
						5:
							c.hit(k,2.2,"arcano",.8)
							c.ward(18.)
						6:
							c.fx("column",c.a.at(k),"arcano",2.4)
							c.blast(c.a.at(k),6.,2.6,"arcano",1.)
			c.gain(15.)
	return true

func spark(c,k,id: String):
	match id:
		"fuoco": c.dot(k,"fuoco",.16,3,.8,"fuoco")
		"gelo": c.halt(k,.6)
		"fulmine":
			for f in c.near(c.a.at(k),5.):
				if f!=k:
					c.hit(f,.6,"fulmine")
					return

func used(c,_slot,_k):
	if c.pool>=99.5:
		surge(c)

func surge(c):
	c.drain()
	if c.spec=="drago" and c.level>=5:
		c.a.tell("Ondata • Forma di drago")
		c.buff("might.drago",6.,.35)
		c.buff("guard.drago",6.,.25)
		c.blast(c.a.me(),5.,1.2,"fuoco",.5)
		return
	match c.roll(4):
		1:
			c.a.tell("Ondata • Tutto esplode")
			c.blast(c.a.me(),6.,2.,"arcano",.6)
		2:
			c.a.tell("Ondata • Il Velo ti ricuce")
			c.heal(28.)
		3:
			c.a.tell("Ondata • Sei altrove")
			c.blink(-7.)
			c.ward(18.)
			for i in 3:
				c.hasten(i,4.)
		4:
			c.a.tell("Ondata • Ritorno di fiamma")
			c.pay(10.)
			c.blast(c.a.me(),5.,2.4,"fuoco")

func tune(c,_k,m,_tag) -> float: return m*(1.+c.pool*.004)

func strike(c,_k,_heavy): c.gain(5.)

var trod := 0.
var before := Vector3.INF
func tick(c,dt):
	if not c.fighting():
		c.gain(-10.*dt)
	if c.spec=="tempesta" and c.level>=5:
		if before!=Vector3.INF:
			trod += minf(2.,before.distance_to(c.a.me()))
		before = c.a.me()
		if trod>8.:
			trod = 0.
			c.hasten(2,1.)

func status(c) -> String: return "Ondata vicina" if c.pool>=75. else ""

func advise(c) -> int:
	if c.spec and c.ready(2) and (c.spec!="drago" or c.ahead(7.5,.55)):
		return 2
	if c.ready(1) and c.ahead(6.5,.4):
		return 1
	return 0 if c.ready(0) else -1
