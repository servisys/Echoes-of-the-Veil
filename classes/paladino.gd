extends "res://classes/base.gd"

# Light is counted, not poured: five charges, and a verdict that spends them.
var stored := 0.

func _init():
	page = {"id":"paladino","name":"Paladino","trunk":0,"group":"acciaio","roles":["Tank","Guaritore"],"hard":2,"tint":"ffe08a","icon":"shield-sun",
		"line":"Raccoglie luce colpo dopo colpo, poi emette il verdetto.",
		"story":"Quando le campane tacquero, l’ordine del Paladino giurò di essere la voce che mancava. Ogni nemico giudicato è un rintocco che torna.",
		"pool":{"name":"Luce","icon":"white-balance-sunny","tint":"ffe08a","max":5.,"pips":true,"text":"Fino a 5 cariche: una per ogni colpo pesante, una per ogni colpo subito, due con il Sigillo."},
		"trait":{"name":"Verdetto","text":"Il Verdetto spende tutta la Luce: ogni carica aggiunge danno e ti cura."},
		"gear":"Spada o martello e scudo, corazze pesanti","blow":{"reach":2.8,"tempo":.46,"power":1.1,"tag":"ferro"},
		"duel":{"role":"Tank","far":0.,"strength":.88,"soak":.78,"ease":8.5,"rhythm":2.2,"weapon":"shield-sun","how":"Combatti addosso al nemico e reggi per tutti. Ogni colpo pesante accende una Luce, e la Luce diventa giudizio o riparo.",
			"open":["Martellata","hammer","f0c878",26.,0.,"Apre una crepa, fino a tre, e ti copre con uno scudo che assorbe 4 danni.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{"shell":4.}],
			"burst":["Consacrazione","shield-sun","ffe08a",40.,0.,"Fa esplodere le crepe intorno a te. Ogni crepa ti ridà 4 vita e una Luce.","Le tre crepe sono accese e la Luce non è piena.",{"mend":4.,"gain":1.}]},
		"arts":[art("Sigillo","Sigillo di luce","creation","ffe9a8",9.,8.,0.,"luce","Marchi un nemico per 8 secondi: chi lo colpisce recupera vita. Dà 2 Luce.","Subito, sul nemico più duro.","apre","marchialo",9.),
			art("Verdetto","Verdetto","hammer","ffd45a",10.,5.,1.,"luce","Un martello di luce cade sul nemico. Spende tutte le cariche: più ne hai, più ferisce e ti cura.","Con 4 o 5 Luce.","spende","hai Luce da spendere")],
		"growth":["Il Sigillo di luce passa a un nemico vicino se il marchiato cade","Il Verdetto con 5 Luce stordisce"],
		"strong":"Difende e cura mentre combatte; regge a lungo da solo.","weak":"Senza Luce colpisce poco; poca mobilità.",
		"bond":"Il Sigillo cura anche Barbaro, Ladro e chiunque colpisca il marchiato.",
		"specs":{
			"protettore":{"name":"Protettore","role":"Tank","icon":"shield-sun","text":"Copre i compagni con scudi di luce.","art":art("Egida","Egida","shield-sun","fff0b8",0.,14.,1.,"luce","Uno scudo di luce copre te e i compagni entro 8 metri. Più Luce hai, più è spesso.","Un attimo prima di un colpo che prende tutti.","regge","copriti prima del colpo"),"apex":"Quando l’Egida si rompe esplode e ferisce chi ti circonda."},
			"vendicatore":{"name":"Vendicatore","role":"Mischia","icon":"scale-balance","text":"Condanna un nemico e gli presenta il conto.","art":art("Condanna","Condanna","scale-balance","ffb84a",12.,15.,0.,"luce","Per 5 secondi il nemico accumula una parte dei danni che riceve, poi li subisce tutti insieme.","Prima di Verdetto ed Eco, mai dopo.","nutre","condannalo prima di colpire"),"apex":"Anche i colpi che subisci entrano nella Condanna."},
			"luminare":{"name":"Luminare","role":"Guaritore","icon":"lighthouse-on","text":"Accende un faro che cura gli amici e brucia i morti.","art":art("Faro","Faro","lighthouse-on","fff6cc",0.,15.,2.,"luce","Per 9 secondi una luce entro 6 metri cura i compagni e brucia i nemici.","Dove il gruppo combatte.","nutre","accendi il faro"),"apex":"Il Verdetto dentro il Faro cura il doppio, e cura tutti."}}}

func start(_c): stored = 0.

func act(c,slot,k) -> bool:
	match slot:
		0:
			c.mark(k,"sigillo",1.,1.,8.)
			c.hit(k,.6,"luce")
			c.gain(2.)
		1:
			var n: float = 1.+c.drain()
			c.fx("column",c.a.at(k),"luce",1.4)
			c.hit(k,.7+.42*n,"luce",1.2 if n>=5. and c.level>=4 else 0.)
			var good: float = 3.*n*(2. if c.level>=5 and c.within("faro",c.a.me()) else 1.)
			if c.level>=5 and c.within("faro",c.a.me()):
				c.aid_all(good,8.,"luce")
			else:
				c.heal(good,"luce")
		2:
			match c.spec:
				"protettore":
					c.ward_all(16.+7.*c.drain(),8.,8.)
					c.buff("egida",8.)
				"vendicatore":
					stored = 0.
					c.mark(k,"condanna",1.,1.,6.)
					c.later(5.,func(): settle(c,k))
				"luminare": c.zone("faro",c.a.me(),6.,9.,1.,"luce")
	return true

func settle(c,k):
	if c.unmark(k,"condanna") and stored>0.:
		c.fx("column",c.a.at(k),"luce",1.8)
		c.hit(k,minf(5.,stored),"luce",.6)
	stored = 0.

func strike(c,k,heavy):
	if heavy:
		c.gain(1.)
	if c.marked(k,"sigillo"):
		c.heal(3.,"luce")

func wounded(c,k,n,_tag):
	if c.marked(k,"condanna"):
		stored += .4*n/c.a.force()

func suffer(c,k,n) -> float:
	c.gain(1.)
	if c.spec=="vendicatore" and c.level>=5 and c.bearing("condanna"):
		stored += n*.03
	return n

func tick(c,_dt):
	if c.has("egida") and c.shield<=0.:
		c.drop("egida")
		if c.level>=5 and c.fighting():
			c.blast(c.a.me(),4.5,1.4,"luce",.5)

func pulse(c,z,keys):
	if z.id=="faro":
		for who in c.a.mates():
			if c.flat(c.a.mate_at(who)-z.pos).length()<=z.r:
				c.aid(who,3.,"luce")
		for f in keys:
			c.hit(f,.3,"luce")

func slew(c,k,at):
	if c.level>=2 and c.marked(k,"sigillo"):
		for f in c.near(at,8.):
			if f!=k:
				c.mark(f,"sigillo",1.,1.,6.)
				return

func advise(c) -> int:
	if c.spec=="vendicatore" and c.ready(2) and c.pool>=3.:
		return 2
	if c.spec=="luminare" and c.ready(2) and (c.a.life()<90. or c.near(c.a.me(),5.).size()>1):
		return 2
	if c.spec=="protettore" and c.ready(2) and c.a.menaced():
		return 2
	if c.ready(0) and c.pool<=3.:
		return 0
	return 1 if c.ready(1) and c.pool>=4. else -1
