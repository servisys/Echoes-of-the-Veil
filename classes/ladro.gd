extends "res://classes/base.gd"

# Points gathered blow by blow, more from behind, and one stroke that spends
# them all.
var double := {}

func _init():
	page = {"id":"ladro","name":"Ladro","trunk":2,"group":"acciaio","roles":["Mischia","Controllo"],"hard":2,"tint":"b58cff","icon":"domino-mask",
		"line":"Aspetta il momento, poi chiude in un colpo solo.",
		"story":"A Senzavolto si rubano i nomi. Il Ladro ha rubato il proprio prima che lo facesse il re, e da allora nessuno riesce a trattenerlo.",
		"pool":{"name":"Occasioni","icon":"knife","tint":"b58cff","max":5.,"pips":true,"text":"Una per ogni colpo, due se colpisci alle spalle. Fino a 5."},
		"trait":{"name":"Affondo finale","text":"Il colpo pesante con almeno 3 Occasioni le spende tutte: ognuna aggiunge un terzo di forza."},
		"gear":"Pugnali e lame leggere, cuoio","blow":{"reach":2.8,"tempo":.4,"power":1.,"tag":"ferro"},
		"duel":{"role":"Melee","far":0.,"strength":1.1,"soak":1.,"ease":9.5,"rhythm":2.1,"weapon":"knife","how":"Combatti addosso al nemico, veloce e fragile. Rendi al massimo quando lui è fermo.",
			"open":["Stoccata","fencing","d5c2ff",25.,0.,"Apre una crepa nel nemico, fino a tre. Se è fermo ne apre due.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{"still":2}],
			"burst":["Esecuzione","skull","ff6f8a",40.,0.,"Fa esplodere le crepe. Su chi ha meno di un terzo di vita vale molto di più.","Le tre crepe sono accese, oppure sono due e lui è quasi morto.",{"execute":1.6}]},
		"arts":[art("Agguato","Agguato","domino-mask","b58cff",10.,12.,0.,"ombra","Sparisci e ricompari alle spalle del nemico. Per 3 secondi il prossimo colpo è una Risposta.","Per prendere un nemico da dietro o uscire dai guai."),
			art("Lame","Ventaglio di lame","knife","d5c2ff",9.,8.,0.,"ferro","Lanci cinque pugnali davanti a te. Chi è colpito sanguina.","Contro più nemici o mentre ti allontani.")],
		"growth":["Agguato dà 2 Occasioni","Il ventaglio dà un’Occasione per nemico colpito"],
		"strong":"Il colpo singolo più forte in mischia; sfuggente.","weak":"Fragile; rende poco se resta davanti al nemico.",
		"bond":"Chi tiene fermo il nemico (Guerriero, Ragnatela) gli regala le spalle.",
		"specs":{
			"assassino":{"name":"Assassino","role":"Mischia","icon":"skull","text":"Finisce chi è già ferito.","art":art("Grazia","Colpo di grazia","skull","ff7a9a",2.8,9.,2.,"ombra","Un affondo che raddoppia sotto un terzo della vita del nemico. Se uccide, torna subito pronto.","Quando il nemico è quasi finito.","spende","finiscilo"),"apex":"Alle spalle, il Colpo di grazia vale sempre doppio."},
			"avvelenatore":{"name":"Avvelenatore","role":"Danno nel tempo","icon":"bottle-tonic-plus","text":"Intinge le lame, poi fa scoppiare il veleno.","art":art("Veleno","Veleno di tasso","bottle-tonic-plus","9fe05a",0.,14.,0.,"natura","Per 10 secondi ogni colpo lascia una dose di veleno (fino a 5). Premi ancora per farle agire tutte insieme.","Prima di attaccare; poi di nuovo con 5 dosi.","nutre","intingi le lame"),"apex":"Se un avvelenato muore, il veleno passa ai vicini."},
			"ombra":{"name":"Ombra","role":"Controllo","icon":"ghost","text":"Lascia un doppio e combatte da due posti insieme.","art":art("Doppio","Doppio d’ombra","ghost","8f7bff",0.,14.,0.,"ombra","Lasci qui un doppio che attira i nemici. Entro 6 secondi premi ancora per scambiarti di posto con lui.","Quando ti sono addosso: lascia il doppio, spostati, torna alle spalle.","muove","lascia il doppio e spostati"),"apex":"Dopo lo scambio il doppio scoppia, e il colpo seguente conta come alle spalle."}}}

func act(c,slot,k) -> bool:
	match slot:
		0:
			c.behind(k)
			c.buff("agguato",3.)
		1:
			for f in c.cone(9.,.8,.9,"ferro"):
				c.dot(f,"lama",.2,4,.7,"sangue")
		2:
			match c.spec:
				"assassino":
					var low: bool = c.a.share(k)<.34 or (c.level>=5 and c.a.back(k))
					c.fx("slash",c.a.at(k),"ombra",2. if low else 1.5)
					if c.hit(k,(1.2+.3*c.drain())*(2. if low else 1.),"ombra"):
						c.again(2,5.)
						c.gain(3.)
				"avvelenatore":
					if c.has("intinto"):
						c.drop("intinto")
						for f in c.bearing("veleno"):
							var n: float = c.unmark(f,"veleno")
							c.ripen(f,"veleno")
							c.fx("burst",c.a.at(f),"natura",1.2)
							c.hit(f,.42*n,"natura")
						return true
					c.buff("intinto",10.)
					c.again(2,10.)
				"ombra":
					if double and double in c.minions:
						var here: Vector3 = c.a.me()
						if not c.a.go(double.pos):
							return false
						double.pos = here
						if c.level>=5:
							c.buff("spalle",3.)
							c.part(double)
						return true
					double = c.summon("doppio",{"look":"double","pos":c.a.me(),"left":7.,"hp":45.,"still":true,"reach":2.6,"power":.35,"every":1.,"tag":"ombra","tint":"8f7bff","guard":.5})
					c.a.lure(double.pos,7.,2.5)
					c.again(2,6.)
	return true

func used(c,slot,k):
	if slot==0 and c.level>=2:
		c.gain(2.)
	elif slot==1 and c.level>=4:
		c.gain(float(c.ahead(9.,.8).size()))

func strike(c,k,heavy):
	var back: bool = c.a.back(k) or c.has("agguato") or c.has("spalle")
	c.drop("agguato")
	c.drop("spalle")
	if c.has("intinto"):
		var n: float = c.mark(k,"veleno",1.,5.,8.)
		c.ripen(k,"veleno")
		c.dot(k,"veleno",.07*n,6,1.,"natura")
	if heavy and c.pool>=3.:
		var n: float = c.drain()
		c.fx("slash",c.a.at(k),"ombra",1.3)
		c.hit(k,.34*n*(1.3 if back else 1.),"ferro")
	else:
		c.gain(2. if back else 1.)

func parted(c,m):
	if m.id=="doppio" and c.spec=="ombra" and c.level>=5:
		c.blast(m.pos,3.4,1.2,"ombra")

func slew(c,k,at):
	if c.spec=="avvelenatore" and c.level>=5 and c.marked(k,"veleno"):
		for f in c.near(at,6.):
			if f!=k:
				c.mark(f,"veleno",3.,5.,8.)
				c.dot(f,"veleno",.21,6,1.,"natura")

func status(c) -> String: return "Affondo finale pronto" if c.pool>=3. else ""

func advise(c) -> int:
	if c.spec=="assassino" and c.ready(2) and c.a.chosen() and (c.a.share(c.a.chosen())<.34 or c.pool>=5.):
		return 2
	if c.spec=="avvelenatore" and c.ready(2) and (not c.has("intinto") or c.marked(c.a.chosen(),"veleno")>=5.):
		return 2
	if c.spec=="ombra" and c.ready(2) and c.near(c.a.me(),4.) and (not double in c.minions or c.a.menaced()):
		return 2
	if c.ready(1) and c.ahead(8.,.8):
		return 1
	return 0 if c.ready(0) else -1
