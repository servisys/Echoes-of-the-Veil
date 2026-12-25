extends "res://classes/base.gd"

# Every blow taken becomes Tenacia, and Tenacia becomes the blow given back.
var last := ""
var variety := 0
var standard := 0

func _init():
	page = {"id":"guerriero","name":"Guerriero","trunk":0,"group":"acciaio","roles":["Tank","Mischia"],"hard":1,"tint":"ffb074","icon":"sword",
		"line":"Regge il colpo, poi lo restituisce.",
		"story":"Dopo la caduta della prima campana qualcuno doveva restare in piedi sulla soglia. I Guerrieri di Mira hanno imparato che il Velo rispetta soltanto chi non arretra.",
		"pool":{"name":"Tenacia","icon":"shield","tint":"ffb074","max":100.,"text":"Cresce quando subisci o fermi un colpo. Non cala da sola."},
		"trait":{"name":"Contraccolpo","text":"Con almeno 50 Tenacia il prossimo colpo pesante ne spende 50, colpisce più del doppio e stordisce."},
		"gear":"Spada e scudo, corazze pesanti","blow":{"reach":2.8,"tempo":.4,"power":1.,"tag":"ferro"},
		"duel":{"role":"Tank","far":0.,"strength":.9,"soak":.75,"ease":9.,"rhythm":2.1,"weapon":"sword","how":"Combatti addosso al nemico e reggi più di tutti: ogni ferita che subisci ti dà energia.",
			"open":["Scudata","shield","eb984b",25.,0.,"Apre una crepa nel nemico, fino a tre. Costa poco, e le ferite ti ridanno energia.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{}],
			"burst":["Terremoto","hammer","ff8a5a",40.,0.,"Fa esplodere le crepe di chi ti sta intorno. Ogni crepa ti dà uno scudo che assorbe 6 danni.","Le tre crepe sono accese.",{"shell":6.}]},
		"arts":[art("Fermezza","Fermezza","shield","ffb074",0.,12.,0.,"ferro","Per 1,6 secondi nessun colpo ti ferisce, e chi ti sta addosso viene respinto.","Quando il nemico sta per colpire: ti riempie di Tenacia."),
			art("Carica","Carica dello scudo","run-fast","ff8a5a",12.,9.,0.,"ferro","Ti lanci sul nemico fino a 12 metri: lo colpisci forte e lo stordisci.","Per aprire lo scontro o fermare un canto lontano.")],
		"growth":["Fermezza dà 25 Tenacia anche se nessuno ti colpisce","Carica dello scudo dà 20 Tenacia"],
		"strong":"Regge più di tutti in prima linea; punisce chi lo colpisce.","weak":"Lento a scaldarsi se nessuno lo attacca; fermo contro chi sta lontano.",
		"bond":"Tiene i nemici fermi per Mago e Cartografo; con il Chierico diventa un muro.",
		"specs":{
			"bastione":{"name":"Bastione","role":"Tank","icon":"shield","text":"Pianta un muro e combatte lì dentro.","art":art("Muro","Muro di scudi","castle","ffd9a0",0.,16.,0.,"ferro","Per 7 secondi una cerchia di scudi dimezza i danni a te e ai compagni che ci stanno dentro, e rallenta chi entra.","Quando arrivano più nemici insieme.","regge","riparati fra gli scudi"),"apex":"Nel muro guadagni 8 Tenacia al secondo."},
			"maestro":{"name":"Maestro d’armi","role":"Mischia","icon":"sword-cross","text":"Mai due volte la stessa mossa: ogni mossa diversa dalla precedente rende la successiva più forte.","art":art("Tempo","Tempo rubato","fencing","ff9f6a",3.4,9.,0.,"ferro","Tre tagli diversi in un respiro: affondo, spazzata e fendente. Interrompe il nemico.","Dopo due mosse diverse, per sfruttare la Varietà.","colpo","tre tagli in un respiro",3.4),"apex":"La Varietà arriva a 5 invece di 3."},
			"condottiero":{"name":"Condottiero","role":"Supporto","icon":"flare","text":"Pianta lo stendardo: chi gli sta attorno combatte meglio.","art":art("Vessillo","Stendardo di Mira","lighthouse-on","ffcf74",0.,20.,20.,"ferro","Per 10 secondi, entro 7 metri dallo stendardo, tu e i compagni colpite un quinto più forte e recuperate vita.","All’inizio di uno scontro lungo, dove vuoi combattere.","nutre","combatti attorno allo stendardo"),"apex":"Ogni nemico abbattuto vicino allo stendardo lo fa durare 3 secondi in più."}}}

func start(_c):
	last = ""
	variety = 0

func act(c,slot,k) -> bool:
	match slot:
		0:
			c.buff("guard",1.6,.65)
			for f in c.near(c.a.me(),3.2):
				c.push(f,c.a.me(),1.)
		1:
			c.leap(k)
			c.hit(k,1.5,"ferro",1.3)
		2:
			match c.spec:
				"bastione": c.zone("muro",c.a.me(),4.,7.,.5,"ferro")
				"maestro":
					c.interrupt(k)
					c.hit(k,.9,"ferro")
					c.later(.18,func(): c.cone(3.6,.1,.7,"ferro"))
					c.later(.4,func(): c.hit(k,1.3,"ferro",.4))
				"condottiero": c.zone("stendardo",c.a.me(),7.,10.,1.,"luce")
	return true

func used(c,slot,_k):
	vary(c,"arte%d"%slot)
	if slot==0:
		c.gain(25. if c.level>=2 else 10.)
	elif slot==1 and c.level>=4:
		c.gain(20.)

func vary(c,what: String):
	if c.spec!="maestro":
		return
	variety = mini(5 if c.level>=5 else 3,variety+1) if what!=last else 0
	last = what

func strike(c,k,heavy):
	vary(c,"pesante" if heavy else "colpo")
	if heavy and c.spend(50.):
		c.fx("slash",c.a.at(k),"ferro",1.4)
		c.hit(k,1.6,"ferro",.8)
	else:
		c.gain(3.)

func echo(c,_k): vary(c,"eco")

func tune(c,_k,m,_tag) -> float:
	return m*(1.+.12*variety) if c.spec=="maestro" else m

func suffer(c,_k,n) -> float:
	c.gain(6.+n*.8)
	return n

func pulse(c,z,keys):
	if z.id=="muro":
		c.rally("guard.muro",.8,.5,z.r)
		for f in keys:
			c.halt(f,.35)
		if c.level>=5:
			c.gain(4.)
	elif z.id=="stendardo":
		for who in c.a.mates():
			if c.flat(c.a.mate_at(who)-z.pos).length()<=z.r:
				c.a.bless(who,"might.stendardo",1.4,.2)
				c.aid(who,2.)

func slew(c,_k,at):
	if c.spec=="condottiero" and c.level>=5:
		for z in c.area("stendardo"):
			if c.flat(z.pos-at).length()<=z.r+2.:
				z.left += 3.

func status(c) -> String:
	if c.spec=="maestro" and variety:
		return "Varietà %d"%variety
	return "Contraccolpo pronto" if c.pool>=50. else ""

func advise(c) -> int:
	if c.spec and c.ready(2) and c.fighting():
		return 2
	if c.ready(0) and c.a.menaced():
		return 0
	return 1 if c.ready(1) else -1
