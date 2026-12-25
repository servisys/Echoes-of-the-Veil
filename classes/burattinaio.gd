extends "res://classes/base.gd"

# Threads tie enemies to one another: what happens to one happens to all. A
# puppet does the work that gets hands dirty.
var tense := false

func _init():
	page = {"id":"burattinaio","name":"Burattinaio","trunk":2,"group":"morte","roles":["Controllo","Compagno"],"hard":3,"tint":"f0c8a0","icon":"link-variant",
		"line":"Lega i nemici tra loro e colpiscine uno per ferirli tutti.",
		"story":"Il re ha tolto i volti alla gente di Senzavolto. Il Burattinaio ha trovato dove finivano i fili.",
		"pool":{"name":"Fili","icon":"link-variant","tint":"f0c8a0","max":4.,"pips":true,"text":"I nemici legati in questo momento, fino a 4."},
		"trait":{"name":"Un corpo solo","text":"Un terzo di ogni danno a un nemico legato arriva a tutti gli altri. Se ne hai legato uno solo, la marionetta lo colpisce due volte."},
		"gear":"Fili, aghi e lame corte, abiti di scena","blow":{"reach":7.,"tempo":.6,"power":1.05,"tag":"ombra"},
		"duel":{"role":"Ranged","far":11.,"strength":.95,"soak":1.,"ease":8.5,"rhythm":1.9,"weapon":"link-variant","how":"Tieni i nemici sui fili e li fai pagare l’uno per l’altro, sempre in movimento.",
			"open":["Ago","fencing","f0c8a0",25.,0.,"Un ago tirato da lontano, anche in cammino. Apre una crepa, fino a tre.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{"far":1.12}],
			"burst":["Taglio dei fili","link-variant","ffa07a",40.,0.,"Fa esplodere le crepe da lontano e ferisce chi è vicino al bersaglio. Ogni crepa ti ridà 4 energia.","Le tre crepe sono accese.",{"splash":5.,"energy":4.}]},
		"arts":[art("Filo","Filo","link-variant","ffe0c0",14.,2.5,0.,"ombra","Leghi il nemico scelto e quello a lui più vicino per 12 secondi.","Su due o più nemici, prima di colpire.","colpo","legalo"),
			art("Strattone","Strattone","undo-variant","f0b080",0.,8.,1.,"ombra","Tiri tutti i fili insieme: i legati vengono trascinati verso il centro, feriti e fermati.","Con 2 o più nemici legati.","spende","tira i fili")],
		"growth":["Il Filo ferisce chi lega","Lo Strattone interrompe chi sta per colpire"],
		"strong":"Più nemici ci sono, più controlla il campo.","weak":"Contro un nemico solo dipende dalla marionetta.",
		"bond":"I danni di tutta la compagnia corrono lungo i suoi fili.",
		"specs":{
			"marionettista":{"name":"Marionettista","role":"Tank a distanza","icon":"human-male","text":"Una marionetta grande come una porta.","art":art("Colosso","Grande marionetta","human-male","e0a878",0.,20.,0.,"ferro","Per 16 secondi la marionetta diventa enorme: colpisce in largo e si prende metà dei danni al tuo posto.","Prima che ti raggiungano.","nutre","fatti riparare dalla marionetta"),"apex":"Quando la grande marionetta si spezza, le schegge feriscono tutti e la piccola torna subito."},
			"ragnatela":{"name":"Ragnatela","role":"Controllo","icon":"circle-multiple","text":"Tesse il pavimento della battaglia.","art":art("Tela","Tela","circle-multiple","fff0e0",0.,14.,0.,"ombra","Una tela di 5 metri per 8 secondi: chi la tocca è legato e rallentato.","Dove i nemici devono passare.","nutre","tendi la tela"),"apex":"I legati dentro la tela si passano metà dei danni invece di un terzo."},
			"regista":{"name":"Regista","role":"Controllo dei nemici","icon":"drama-masks","text":"Assegna le parti: oggi i nemici si combattono tra loro.","art":art("Scena","Colpo di scena","drama-masks","ff9ab0",0.,11.,1.,"ombra","Ogni nemico legato colpisce il legato più vicino. Uno solo colpisce se stesso.","Con 2 o più legati forti.","spende","falli combattere fra loro"),"apex":"Chi recita la scena resta fermo un secondo, e la scena si ripete più piano."}}}

func start(c): puppet(c)

func puppet(c):
	c.summon("marionetta",{"look":"puppet","left":INF,"hp":55.,"power":.42,"every":1.2,"speed":6.,"tag":"ferro","tint":"f0c8a0","size":.8,"guard":.1})

func bound(c) -> Array: return c.bearing("filo")

func tie(c,k):
	var b := bound(c)
	if b.size()>=4 and not k in b:
		c.unmark(b[0],"filo")
	c.mark(k,"filo",1.,1.,12.)

func act(c,slot,k) -> bool:
	match slot:
		0:
			for f in c.near(c.a.at(k),9.).slice(0,2):
				tie(c,f)
				c.fx("beam",c.a.me()+Vector3.UP*1.4,"ombra",.15,c.a.at(f)+Vector3.UP)
				if c.level>=2:
					c.hit(f,.5,"ombra")
		1:
			var b := bound(c)
			if b.is_empty():
				return false
			var mid := Vector3.ZERO
			for f in b:
				mid += c.a.at(f)/b.size()
			for f in b:
				if c.level>=4:
					c.interrupt(f)
				c.fx("beam",c.a.at(f)+Vector3.UP,"ombra",.2,mid+Vector3.UP*2.)
				c.pull(f,mid,4.)
				c.hit(f,1.1 if b.size()>1 else 1.7,"ombra",.8)
		2:
			match c.spec:
				"marionettista":
					for m in c.company("marionetta"):
						c.minions.erase(m)
					c.summon("gigante",{"look":"puppet","left":16.,"hp":160.,"power":.85,"every":1.5,"speed":5.,"tag":"ferro","tint":"e0a878","size":1.55,"guard":.5,"reach":2.4})
				"ragnatela": c.zone("tela",c.a.me()+c.a.heading()*2.5,5.,8.,.8,"ombra")
				"regista":
					if bound(c).is_empty():
						return false
					scene(c,1.)
					if c.level>=5:
						c.later(1.2,func(): scene(c,.55))
	return true

func scene(c,part: float):
	var b := bound(c)
	c.fx("ring",c.a.me(),"ombra",3.)
	for f in b:
		var foe: int = f
		var gap := INF
		for o in b:
			if o!=f and c.a.at(o).distance_to(c.a.at(f))<gap:
				gap = c.a.at(o).distance_to(c.a.at(f))
				foe = o
		c.interrupt(f)
		c.fx("beam",c.a.at(f)+Vector3.UP,"ombra",.3,c.a.at(foe)+Vector3.UP)
		c.hit(foe,(1.7 if foe!=f else 1.9)*part,"ferro",1. if c.level>=5 else 0.)

func wounded(c,k,n,tag):
	if tense or not c.marked(k,"filo"):
		return
	tense = true
	var share: float = .5 if c.spec=="ragnatela" and c.level>=5 and c.within("tela",c.a.at(k)) else .33
	for f in bound(c):
		if f!=k:
			c.a.wound(f,n*share,tag)
	tense = false

func pulse(c,z,keys):
	if z.id=="tela":
		for f in keys:
			tie(c,f)
			c.halt(f,.35)
			c.hit(f,.12,"ombra")

func bite(c,m,k):
	if m.id in ["marionetta","gigante"]:
		if bound(c).size()==1 and c.marked(k,"filo"):
			c.hit(k,m.power*.8,"ferro")
		if m.id=="gigante":
			for f in c.near(c.a.at(k),3.):
				if f!=k:
					c.hit(f,m.power*.7,"ferro")

func parted(c,m):
	if m.id=="gigante":
		if c.level>=5:
			c.blast(m.pos,4.,1.3,"ferro")
			puppet(c)
		else:
			c.later(4.,func(): puppet(c))
	elif m.id=="marionetta":
		c.later(6.,func():
			if c.company("marionetta").is_empty() and c.company("gigante").is_empty(): puppet(c))

func tick(c,_dt): c.pool = float(bound(c).size())

func status(c) -> String:
	var n := bound(c).size()
	return "%d legati"%n if n>1 else ("1 legato: la marionetta raddoppia" if n else "Lega un nemico")

func advise(c) -> int:
	var k: int = c.a.chosen()
	if c.ready(0) and k and not c.marked(k,"filo"):
		return 0
	if c.spec=="marionettista" and c.ready(2) and c.near(c.a.me(),9.):
		return 2
	if c.spec=="ragnatela" and c.ready(2) and c.ahead(7.,.3):
		return 2
	if c.spec=="regista" and c.ready(2) and bound(c):
		return 2
	return 1 if c.ready(1) and bound(c) else -1
