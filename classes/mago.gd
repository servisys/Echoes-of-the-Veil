extends "res://classes/base.gd"

# An element left on the enemy meets another one and something new happens.
var last := -1
var repeats := 0

func _init():
	page = {"id":"mago","name":"Mago","trunk":1,"group":"arcano","roles":["Magia","Controllo"],"hard":2,"tint":"98dcff","icon":"wizard-hat",
		"line":"Un elemento prepara, l’altro fa reazione.",
		"story":"L’Archivio delle campane custodiva i nomi degli elementi. Il Mago ne ha letti tre prima che le pagine si bagnassero.",
		"pool":{"name":"Flusso","icon":"star-four-points","tint":"98dcff","max":100.,"text":"Cresce con ogni reazione. Pieno, la prossima abilità torna subito pronta."},
		"trait":{"name":"Reazioni","text":"Fuoco sul gelo: Vapore, esplode intorno. Gelo sul fuoco: Schianto, danno e blocco. Il colpo arcano consuma un elemento e ferisce di più."},
		"gear":"Bastoni e bacchette, vesti","blow":{"reach":9.,"tempo":.7,"power":1.4,"tag":"arcano"},
		"duel":{"role":"Caster","far":14.,"strength":1.,"soak":1.,"ease":8.,"rhythm":2.1,"weapon":"gesture-tap","how":"Colpisci da lontano, ma il Dardo si lancia da fermo: se cammini si interrompe. Scegli quando fermarti.",
			"open":["Dardo","creation","9fb6ff",30.,1.3,"Si lancia da fermo in poco più di un secondo. Fa molto male e apre una crepa, fino a tre.","Ha meno di tre crepe e la terra sotto di te è sicura.",{}],
			"burst":["Nova","flare","50d2ef",40.,0.,"Fa esplodere le crepe da lontano, e investe chi è vicino al bersaglio.","Le tre crepe sono accese. È immediata: puoi usarla anche in corsa.",{"splash":5.}]},
		"arts":[art("Gelo","Gelo","snowflake","98dcff",12.,12.,0.,"gelo","Blocca il bersaglio per 2 secondi entro 12 metri. Eco torna 2 secondi prima.","Prima del fuoco, o per fermare chi arriva."),
			art("Fuoco","Globo di fuoco","flare","ff8a3a",18.,7.,0.,"fuoco","Scagli un globo che esplode fino a 18 metri e continua a bruciare.","Su un nemico gelato: scatena il Vapore.")],
		"growth":["Il gelo passa anche a un nemico vicino","Il Vapore lascia i nemici esposti"],
		"strong":"Grandi danni a gruppi; tiene lontani i nemici.","weak":"Fragile; senza l’ordine giusto rende la metà.",
		"bond":"Qualunque gelo o fuoco di un compagno prepara una reazione.",
		"specs":{
			"piromante":{"name":"Piromante","role":"Danno ad area","icon":"flare","text":"Fa piovere fuoco dove i nemici si raccolgono.","art":art("Meteora","Meteora","flare","ff6a2a",18.,13.,0.,"fuoco","Dopo un secondo una meteora cade sul punto scelto. Chi già brucia prende un’altra fiammata.","Su un gruppo fermo o gelato.","spende","cade su chi non si muove"),"apex":"Ogni reazione sparge il fuoco ai vicini."},
			"criomante":{"name":"Criomante","role":"Controllo","icon":"snowflake","text":"Congela, poi frantuma.","art":art("Cuspide","Cuspide di gelo","snowflake","c8f0ff",14.,8.,0.,"gelo","Una lancia di ghiaccio. Contro un nemico bloccato lo frantuma con danno più che doppio.","Subito dopo il Gelo.","spende","è bloccato: frantumalo"),"apex":"Ogni frantumazione ti copre con uno scudo di ghiaccio."},
			"arcanista":{"name":"Arcanista","role":"Magia","icon":"sync","text":"Ripete ciò che ha appena fatto.","art":art("Ripeti","Eco arcana","sync","c8a8ff",16.,9.,0.,"arcano","Ripete l’ultima abilità usata, senza toccarne la ricarica.","Dopo la magia che ti serve di più.","spende","ripeti l’ultima magia"),"apex":"Ogni ripetizione rende la successiva più forte, fino a metà in più."}}}

func start(_c):
	last = -1

# Fire and frost remember each other. Returns true when something happened.
func element(c,k: int,id: String) -> bool:
	var other := "fuoco" if id=="gelo" else "gelo"
	if c.unmark(k,"el."+other)<=0.:
		c.mark(k,"el."+id,1.,1.,7.)
		return false
	c.gain(34.)
	var at: Vector3 = c.a.at(k)
	if id=="fuoco":
		c.a.tell("Vapore")
		c.blast(at,3.8,1.1,"fuoco")
		if c.level>=4:
			for f in c.near(at,3.8):
				c.mark(f,"esposto",15.,15.,5.)
	else:
		c.a.tell("Schianto")
		c.hit(k,1.,"gelo",1.2)
	if c.spec=="piromante" and c.level>=5:
		for f in c.near(at,5.):
			c.dot(f,"fuoco",.2,4,.8,"fuoco")
	return true

func act(c,slot,k) -> bool:
	match slot:
		0:
			c.halt(k,2.)
			c.fx("ring",c.a.at(k),"gelo",1.9)
		1:
			c.fx("bolt",c.a.me()+Vector3.UP,"fuoco",1.2,c.a.at(k))
			c.blast(c.a.at(k),3.2,1.7,"fuoco")
			c.dot(k,"fuoco",.2,3,.8,"fuoco")
		2:
			match c.spec:
				"piromante":
					var at: Vector3 = c.a.at(k)
					c.zone("presagio",at,4.5,1.1,9.,"fuoco")
					c.later(1.,func():
						c.fx("column",at,"fuoco",2.2)
						for f in c.blast(at,4.5,2.2,"fuoco"):
							if c.festering(f,"fuoco"):
								c.hit(f,.6,"fuoco")
							element(c,f,"fuoco"))
				"criomante":
					c.fx("bolt",c.a.me()+Vector3.UP,"gelo",1.,c.a.at(k))
					if c.a.stuck(k):
						c.fx("shatter",c.a.at(k),"gelo",1.6)
						c.hit(k,3.2,"gelo")
						if c.level>=5:
							c.ward(20.,8.)
					else:
						c.hit(k,1.3,"gelo")
					element(c,k,"gelo")
				"arcanista":
					if last<0:
						c.a.tell("Prima usa Gelo o Fuoco")
						return false
					repeats = mini(5,repeats+1) if c.level>=5 else 0
					c.buff("might.ripeti",.3,.1*repeats)
					act(c,last,k)
					used(c,last,k)
	return true

func used(c,slot,k):
	if slot>1:
		return
	last = slot
	element(c,k,"gelo" if slot==0 else "fuoco")
	if slot==0 and c.level>=2 and c.alive(k):
		for f in c.near(c.a.at(k),5.):
			if f!=k:
				c.halt(f,1.2)
				element(c,f,"gelo")
				break
	if c.pool>=c.cap-.5:
		c.drain()
		c.again(slot,8.)
		c.a.tell("Flusso pieno • Abilità di nuovo pronta")

func strike(c,k,_heavy):
	if c.unmark(k,"el.gelo")+c.unmark(k,"el.fuoco")>0.:
		c.hit(k,.6,"arcano")
		c.gain(12.)

func status(c) -> String:
	var k: int = c.a.chosen()
	return "Gelato: usa il Fuoco" if c.marked(k,"el.gelo") else ("In fiamme: usa il Gelo" if c.marked(k,"el.fuoco") else "")

func advise(c) -> int:
	var k: int = c.a.chosen()
	if c.spec=="criomante" and c.ready(2) and c.a.stuck(k):
		return 2
	if c.spec=="arcanista" and c.ready(2) and last>=0 and c.wait[last]>1.:
		return 2
	if c.spec=="piromante" and c.ready(2):
		return 2
	if c.ready(1) and (c.marked(k,"el.gelo") or c.wait[0]>2.):
		return 1
	if c.ready(0):
		return 0
	return 1 if c.ready(1) else -1
