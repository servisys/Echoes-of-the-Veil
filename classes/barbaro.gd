extends "res://classes/base.gd"

# Furia grows with every wound given or taken and burns away in peace. Above
# 60 the Furore takes over: stronger, and more exposed.
var totem := 0
const TOTEMS := [["Orso","guard.totem",.25],["Aquila","haste.totem",.35],["Lupo","might.totem",.25]]

func _init():
	page = {"id":"barbaro","name":"Barbaro","trunk":0,"group":"acciaio","roles":["Mischia","Tank"],"hard":1,"tint":"ff6a3c","icon":"axe-battle",
		"line":"Più lo scontro dura, più diventa pericoloso.",
		"story":"Nelle Terre Spaccate non ci sono campane: i morti si tengono lontani urlando. Il Barbaro ha portato quell’urlo oltre il fiume, e non sa più farlo tacere.",
		"pool":{"name":"Furia","icon":"flare","tint":"ff6a3c","max":100.,"text":"Cresce colpendo e venendo colpito. Fuori dalla mischia svanisce in fretta."},
		"trait":{"name":"Furore","text":"Sopra 60 Furia colpisci un quarto più forte e sanguini i nemici, ma subisci un sesto di danni in più."},
		"gear":"Asce e armi a due mani, pelli e cuoio","blow":{"reach":3.,"tempo":.58,"power":1.45,"tag":"ferro"},
		"duel":{"role":"Melee","far":0.,"strength":1.12,"soak":.92,"ease":9.,"rhythm":2.6,"weapon":"axe-battle","how":"Colpi lenti e pesanti, addosso al nemico. Più il combattimento è duro, più la Furia sale e più fai male.",
			"open":["Fendente","axe","ff8a4c",32.,0.,"Un colpo dall’alto che apre una crepa, fino a tre, e accende la Furia di 10.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{"gain":10.}],
			"burst":["Macello","axe-battle","ff5a3c",40.,0.,"Fa esplodere le crepe di chi ti sta intorno. Ogni crepa ti ridà 4 vita.","Le tre crepe sono accese, meglio con la Furia alta.",{"mend":4.}]},
		"arts":[art("Squarcio","Squarcio","axe","ff7a4a",0.,6.,0.,"ferro","Un giro d’ascia davanti a te che lascia i nemici sanguinanti. Dà 20 Furia.","Appena hai un nemico addosso: accende la Furia.","apre","fallo sanguinare",3.2),
			art("Balzo","Salto devastante","run-fast","ff9a5a",11.,10.,0.,"ferro","Salti sul nemico fino a 11 metri e fai tremare la terra intorno.","Per raggiungere chi scappa o cadere in mezzo a un gruppo.","muove","piombagli addosso")],
		"growth":["Squarcio ti cura per ogni nemico colpito","Il salto stordisce chi è vicino al punto di caduta"],
		"strong":"Danni enormi nelle lotte lunghe; non teme i gruppi.","weak":"Nel Furore è più fragile; se si ferma perde tutto.",
		"bond":"Il Chierico e il Custode Sanguigno lo tengono nel Furore; il Bardo lo rende ancora più veloce.",
		"specs":{
			"berserker":{"name":"Berserker","role":"Mischia","icon":"heart-pulse","text":"Vive sul bordo: meno vita ha, più fa male.","art":art("Strage","Sete di strage","water","ff3a3a",0.,14.,0.,"sangue","Rinunci a 12 vita. Per 6 secondi colpi e abilità tornano prima e ogni colpo ti ridà vita.","Quando sei a metà vita e hai nemici da mordere.","nutre","scatena la Furia"),"apex":"Sotto un terzo di vita i danni salgono di un altro quarto."},
			"totemico":{"name":"Totemico","role":"Supporto","icon":"paw","text":"Pianta totem di bestie diverse e combatte tra loro.","art":art("Totem","Totem delle bestie","tree","e0b27a",0.,9.,15.,"natura","Pianti a turno Orso (difesa), Aquila (rapidità) e Lupo (forza). Il dono vale per tutti i compagni entro 7 metri.","Tienine sempre uno piantato; scegli il momento per avere quello che serve.","nutre","pianta un totem"),"apex":"Possono restare due totem insieme."},
			"spaccaterra":{"name":"Spaccaterra","role":"Controllo","icon":"hammer","text":"Scarica tutta la Furia nel terreno.","art":art("Faglia","Faglia","bridge","c98a5a",0.,8.,25.,"ferro","Spendi tutta la Furia: una crepa corre per 10 metri, solleva i nemici e li spinge. Più Furia, più danni.","Con la Furia piena e i nemici in fila.","spende","la Furia è piena"),"apex":"Il salto apre una crepa che continua a ferire per 5 secondi."}}}

func hot(c) -> bool: return c.pool>60.

func act(c,slot,k) -> bool:
	match slot:
		0:
			var keys: Array = c.cone(3.5,-.2,1.1,"ferro")
			if keys.is_empty():
				return false
			for f in keys:
				c.dot(f,"squarcio",.22,4,.8,"sangue")
				if c.level>=2:
					c.heal(4.)
			c.gain(20.)
		1:
			c.leap(k)
			c.blast(c.a.at(k),3.4,1.5,"ferro",.9 if c.level>=4 else 0.)
			if c.spec=="spaccaterra" and c.level>=5:
				c.zone("crepa",c.a.at(k),3.,5.,1.,"ferro")
		2:
			match c.spec:
				"berserker":
					c.pay(12.)
					c.buff("haste.strage",6.,.4)
					c.buff("strage",6.)
					c.gain(30.)
				"totemico":
					var t: Array = TOTEMS[totem]
					while c.company("totem").size()>=(2 if c.level>=5 else 1):
						c.part(c.company("totem")[0])
					c.summon("totem",{"look":"totem","left":14.,"hp":60.,"still":true,"reach":7.,"power":.0,"every":99.,"tint":["e0b27a","a8d8ff","ff8a5a"][totem],"gift":t[1],"value":t[2],"tag":"natura"})
					c.a.tell("Totem dell’"+t[0] if totem<2 else "Totem del Lupo")
					totem = (totem+1)%3
				"spaccaterra":
					var force_: float = 1.6+(c.drain()+25.)*.022
					var from: Vector3 = c.a.me()
					var to: Vector3 = from+c.a.heading()*10.
					for f in c.line(from,to,1.9,force_,"ferro",.7):
						c.push(f,from,2.)
	return true

func strike(c,k,_heavy):
	c.gain(9.)
	if hot(c):
		c.dot(k,"squarcio",.18,3,.8,"sangue")
	if c.has("strage"):
		c.heal(3.,"sangue")

func suffer(c,_k,n) -> float:
	c.gain(n*.7)
	return n*(1.17 if hot(c) else 1.)

func tune(c,_k,m,_tag) -> float:
	if hot(c):
		m *= 1.25
	if c.spec=="berserker":
		var gone: float = 1.-c.a.life()/100.
		m *= 1.+.3*gone+(.25 if c.level>=5 and gone>.66 else 0.)
	return m

func pulse(c,z,keys):
	if z.id=="crepa":
		for f in keys:
			c.hit(f,.35,"ferro")

func tick(c,dt):
	if c.calm>2.5:
		c.gain(-9.*dt)
	for m in c.company("totem"):
		for who in c.a.mates():
			if c.flat(c.a.mate_at(who)-m.pos).length()<=7.:
				c.a.bless(who,m.gift,.4,m.value)

func status(c) -> String: return "Furore" if hot(c) else ""

func advise(c) -> int:
	if c.spec and c.ready(2):
		if c.spec=="totemico" and c.company("totem").is_empty():
			return 2
		if c.spec=="spaccaterra" and c.pool>75. and c.ahead(9.,.8):
			return 2
		if c.spec=="berserker" and c.a.life()>30. and c.near(c.a.me(),4.):
			return 2
	if c.ready(0) and c.ahead(3.4,-.2):
		return 0
	return 1 if c.ready(1) else -1
