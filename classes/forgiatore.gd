extends "res://classes/base.gd"

# Work heats the forge. A hot smith hits harder; an overheated one has to let
# everything out at once.
const RUNES := [["Brace","fuoco","ff7a3a"],["Brina","gelo","9adcff"],["Tuono","fulmine","ffe86a"]]
var rune := -1
var previous := -1

func _init():
	page = {"id":"forgiatore","name":"Forgiatore di Reliquie","trunk":0,"group":"morte","roles":["Costrutti","Mischia"],"hard":2,"tint":"ffa040","icon":"anvil",
		"line":"Torrette, rune sull’arma e una forgia che non deve scoppiare.",
		"story":"Le reliquie della prima campana erano rotte da cent’anni. Il Forgiatore non le ripara: le convince a funzionare un’altra volta.",
		"pool":{"name":"Calore","icon":"torch","tint":"ffa040","max":100.,"text":"Sale lavorando, cala da solo. Sopra 70 tutto è più forte; a 100 la forgia sfiata, ti ustiona e ferisce chi ti è vicino."},
		"trait":{"name":"Runa sull’arma","text":"L’arma cambia natura per 12 secondi: Brace brucia, Brina blocca, Tuono salta sul vicino. Il colpo pesante la libera."},
		"gear":"Martelli e asce, grembiali e piastre","blow":{"reach":2.9,"tempo":.55,"power":1.3,"tag":"ferro"},
		"duel":{"role":"Tank","far":0.,"strength":.86,"soak":.82,"ease":8.5,"rhythm":2.5,"weapon":"hammer","how":"Lavori in prima linea: torrette alle spalle, rune sul martello, e una corazza fatta del tuo stesso Calore.",
			"open":["Maglio","hammer","ffa040",28.,0.,"Un colpo di martello che apre una crepa, fino a tre, e libera la runa incisa sull’arma.","Ha meno di tre crepe. Meglio con una runa accesa.",{}],
			"burst":["Colata","anvil","ff7a30",40.,0.,"Fa esplodere le crepe intorno a te. Ogni crepa diventa una piastra che assorbe 6 danni.","Le tre crepe sono accese.",{"shell":6.}]},
		"arts":[art("Torretta","Torretta runica","cog","ffc070",0.,9.,0.,"ferro","Monti una torretta che spara per 15 secondi (fino a 2). Calore +20.","Prima dello scontro, un po’ indietro.","nutre","monta la torretta"),
			art("Runa","Runa sull’arma","hammer","ffb050",0.,7.,0.,"fuoco","Incidi la runa seguente sull’arma: Brace, Brina, Tuono. Calore +15.","Appena la runa si spegne, o per cambiare effetto.","nutre","incidi la runa")],
		"growth":["Le torrette sparano la runa che hai sull’arma","La Runa sull’arma ferisce già chi ti è vicino quando la incidi"],
		"strong":"Prepara il terreno e regge la posizione.","weak":"Poco mobile; senza preparazione parte in svantaggio.",
		"bond":"Le sue rune innescano le reazioni del Mago; le torrette coprono chi cura.",
		"specs":{
			"artificiere":{"name":"Artificiere","role":"Costrutti","icon":"cog","text":"Più torrette, più rumore.","art":art("Sovraccarico","Sovraccarico","flash","ffe080",0.,14.,0.,"fuoco","Per 5 secondi le torrette sparano al triplo della velocità, poi esplodono. Se non ne hai, ne monti due. Calore +25.","Quando i nemici sono vicini alle torrette.","spende","le torrette sono vicine"),"apex":"Puoi tenere 3 torrette."},
			"runista":{"name":"Runista","role":"Magia","icon":"pentagram","text":"Scrive sul terreno ciò che gli altri scrivono sulle armi.","art":art("Cerchio","Cerchio runico","pentagram","c8a0ff",0.,13.,0.,"arcano","Fondi le ultime due rune in un cerchio di 5 metri per 7 secondi: ogni coppia fa una cosa diversa. Calore +20.","Dopo aver inciso due rune diverse.","nutre","fondi le rune"),"apex":"Dentro il cerchio la tua runa non si spegne e ferisce di più."},
			"corazza":{"name":"Corazza viva","role":"Tank","icon":"shield","text":"Indossa le proprie reliquie, ancora calde.","art":art("Corazza","Corazza viva","shield","ff9060",0.,16.,0.,"ferro","Consumi tutto il Calore e le torrette: diventano uno scudo che restituisce i colpi.","Con molto Calore, prima di farti circondare.","spende","indossa il Calore"),"apex":"Quando la corazza si rompe una torretta si rimonta da sola."}}}

func start(_c):
	rune = -1
	previous = -1

func hot(c) -> bool: return c.pool>70.

func heat(c,n: float):
	c.gain(n)
	if c.pool>=99.5:
		c.a.tell("La forgia sfiata")
		c.drain()
		c.pay(7.)
		c.blast(c.a.me(),4.5,1.8,"fuoco",.5)

func turret(c,at: Vector3):
	while c.company("torretta").size()>=(3 if c.spec=="artificiere" and c.level>=5 else 2):
		c.part(c.company("torretta")[0])
	c.summon("torretta",{"look":"turret","pos":at,"left":15.,"hp":60.,"still":true,"reach":11.,"power":.36,"every":1.1,"tag":RUNES[rune][1] if rune>=0 and c.level>=2 else "ferro","tint":"ffc070"})

func act(c,slot,_k) -> bool:
	match slot:
		0:
			turret(c,c.a.me()-c.a.heading()*.6+c.a.heading().rotated(Vector3.UP,PI/2)*1.4)
			heat(c,20.)
		1:
			previous = rune
			rune = (rune+1)%3
			c.buff("runa",12.)
			c.a.tell("Runa di "+RUNES[rune][0])
			c.fx("burst",c.a.me(),RUNES[rune][1],1.2)
			if c.level>=4:
				c.blast(c.a.me(),3.4,.7,RUNES[rune][1])
			heat(c,15.)
		2:
			match c.spec:
				"artificiere":
					if c.company("torretta").is_empty():
						turret(c,c.a.me()+c.a.heading().rotated(Vector3.UP,1.4)*1.8)
						turret(c,c.a.me()+c.a.heading().rotated(Vector3.UP,-1.4)*1.8)
					for m in c.company("torretta"):
						m.every = .37
						m.left = 5.
						m.boom = true
					heat(c,25.)
				"runista":
					if rune<0:
						c.a.tell("Prima incidi una runa")
						return false
					var pair := [rune,previous if previous>=0 else rune]
					c.zone("rune",c.a.me()+c.a.heading()*1.5,5.,7.,1.,RUNES[rune][1],{"pair":pair})
					heat(c,20.)
				"corazza":
					var n: float = c.drain()*.35
					for m in c.company("torretta"):
						n += 10.
						c.minions.erase(m)
					c.ward(14.+n,10.)
					c.buff("corazza",10.)
	return true

func rune_hit(c,k,m: float):
	var id: String = RUNES[rune][1]
	c.hit(k,m,id)
	match rune:
		0: c.dot(k,"brace",.18,4,.8,"fuoco")
		1: c.halt(k,.8)
		2:
			for f in c.near(c.a.at(k),5.):
				if f!=k:
					c.hit(f,m*.7,id)
					break

func strike(c,k,heavy):
	heat(c,4.)
	if rune>=0 and c.has("runa"):
		if heavy:
			rune_hit(c,k,1.1 if c.spec=="runista" and c.level>=5 and c.within("rune",c.a.me()) else .8)
		else:
			c.hit(k,.18,RUNES[rune][1])

func tune(c,_k,m,_tag) -> float: return m*(1.25 if hot(c) else 1.)

func suffer(c,k,n) -> float:
	if c.has("corazza") and c.shield>0.:
		c.hit(k,.4+n*.02,"fuoco")
	return n

func pulse(c,z,keys):
	if z.id!="rune":
		return
	for f in keys:
		c.hit(f,.42,RUNES[z.pair[0]][1])
		if 1 in z.pair:
			c.halt(f,.4)
		if 0 in z.pair:
			c.dot(f,"brace",.15,3,.8,"fuoco")
	if 2 in z.pair and keys:
		c.fx("column",c.a.at(keys[0]),"fulmine",.8)
		c.hit(keys[0],.6,"fulmine")
	if z.pair[0]==z.pair[1] and keys:
		c.hit(keys[0],.4,RUNES[z.pair[0]][1])
	if c.level>=5 and c.within("rune",c.a.me()):
		c.buff("runa",3.)

func parted(c,m):
	if m.id=="torretta" and m.get("boom",false):
		c.blast(m.pos,4.,1.3,"fuoco",.3)

func tick(c,dt):
	c.gain(-(3.5 if c.fighting() else 10.)*dt)
	if c.has("corazza") and c.shield<=0.:
		c.drop("corazza")
		c.fx("shatter",c.a.me(),"fuoco",1.6)
		if c.level>=5:
			turret(c,c.a.me()+c.a.heading()*1.5)

func status(c) -> String:
	return ("Runa di "+RUNES[rune][0] if rune>=0 and c.has("runa") else "")+("   Incandescente" if hot(c) else "")

func advise(c) -> int:
	if c.ready(1) and not c.has("runa") and c.pool<84.:
		return 1
	if c.spec=="corazza" and c.ready(2) and (c.pool>50. or c.a.menaced()):
		return 2
	if c.spec=="runista" and c.ready(2) and rune>=0 and c.pool<79. and c.near(c.a.me(),6.):
		return 2
	if c.spec=="artificiere" and c.ready(2) and c.pool<74. and c.near(c.a.me(),10.):
		return 2
	return 0 if c.ready(0) and c.pool<79. else -1
