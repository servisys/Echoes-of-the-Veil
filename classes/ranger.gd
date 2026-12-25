extends "res://classes/base.gd"

# A steady hand far from the enemy: focus grows with stillness and distance,
# and a full one is a shot that goes through.
func _init():
	page = {"id":"ranger","name":"Ranger","trunk":3,"group":"natura","roles":["Distanza","Controllo"],"hard":1,"tint":"93d78b","icon":"crosshairs",
		"line":"Sta lontano, respira, e il colpo giusto attraversa tutto.",
		"story":"Prima si chiamavano Custodi, e sorvegliavano i boschi della valle. Ora che i boschi camminano, sorvegliano le persone.",
		"pool":{"name":"Mira","icon":"crosshairs","tint":"93d78b","max":100.,"text":"Cresce stando fermo e colpendo da oltre 6 metri. Un colpo subito la spezza."},
		"trait":{"name":"Tiro perfetto","text":"Con la Mira piena il prossimo colpo raddoppia e trapassa chi sta dietro."},
		"gear":"Archi e bastoni, cuoio","blow":{"reach":11.,"tempo":.7,"power":1.4,"tag":"natura"},
		"duel":{"role":"Ranged","far":14.,"strength":.92,"soak":1.,"ease":8.,"rhythm":2.1,"weapon":"axe","how":"Colpisci da lontano anche mentre cammini. Più sei distante, più fai male.",
			"open":["Spina","leaf","9be8b0",28.,0.,"Una spina scagliata da lontano, anche in cammino. Apre una crepa, e oltre 7 metri fa più male.","Ha meno di tre crepe. Meglio se resti distante.",{"far":1.2}],
			"burst":["Rovo","flower","ffb0c8",40.,0.,"Fa esplodere le crepe da lontano. Ogni crepa ti restituisce 8 energia.","Le tre crepe sono accese.",{"energy":8.}]},
		"arts":[art("Radici","Radici","tree","93d78b",0.,12.,0.,"natura","Radici dal terreno bloccano per 1,4 secondi chi è entro 6 metri.","Quando ti raggiungono: bloccali e allontanati."),
			art("Lupo","Spirito del lupo","paw","9be8b0",16.,18.,0.,"natura","Un lupo spettrale combatte con te per 14 secondi.","All’inizio: il lupo tiene occupato il nemico.")],
		"growth":["Le Radici danno 40 Mira","Finché il lupo combatte la Mira cresce più in fretta"],
		"strong":"Colpisce da lontano senza pagare nulla; ottimo controllo.","weak":"In mischia la Mira si spezza di continuo.",
		"bond":"Ogni nemico bloccato dai compagni è un bersaglio fermo per il Tiro perfetto.",
		"specs":{
			"cecchino":{"name":"Cecchino","role":"Distanza","icon":"crosshairs","text":"Fermo da un secondo si apposta: tira fino a 16 metri e ferisce di più.","art":art("Perfora","Colpo perforante","crosshairs","d8ffb0",24.,7.,50.,"natura","Un tiro fino a 24 metri che attraversa tutti. Più il bersaglio è lontano, più ferisce.","Da lontano, con metà Mira.","colpo","la mira è pronta"),"apex":"Contro un nemico bloccato fa metà danno in più."},
			"trappolista":{"name":"Trappolista","role":"Controllo","icon":"cog","text":"Prepara il terreno prima dello scontro.","art":art("Tagliola","Tagliola","cog","c8b070",0.,5.,0.,"ferro","Nascondi una trappola ai tuoi piedi (fino a 3). Il primo nemico che la calpesta è bloccato e ferito.","Prima che arrivino, sulla loro strada.","nutre","prepara la trappola"),"apex":"Quando ne scatta una scattano anche le vicine."},
			"guardaboschi":{"name":"Guardaboschi","role":"Compagno","icon":"paw","text":"Non è mai solo: un lupo vero resta sempre con lui.","art":art("Assalto","Assalto","paw","e8c890",16.,9.,0.,"natura","Il tuo lupo salta sul bersaglio, lo inchioda e lo espone ai tuoi tiri. Se è caduto, torna.","Appena scegli il bersaglio.","ferma","il lupo lo inchioda",16.),"apex":"Il lupo si prende un quarto dei danni al posto tuo."}}}

func wolf(c):
	return c.summon("compagno",{"look":"wolf","left":INF,"hp":90.,"power":.3,"every":1.3,"speed":7.5,"tint":"c9a878","size":1.1,"guard":.25 if c.level>=5 else 0.})

func act(c,slot,k) -> bool:
	match slot:
		0:
			var keys: Array = c.near(c.a.me(),6.)
			if keys.is_empty():
				return false
			c.fx("ring",c.a.me(),"natura",6.)
			for f in keys:
				c.halt(f,1.4)
		1:
			c.summon("lupo",{"left":14.,"power":.5,"every":1.,"speed":8.})
		2:
			match c.spec:
				"cecchino":
					var far: float = c.flat(c.a.at(k)-c.a.me()).length()
					var m: float = 1.5+far*.075
					if c.level>=5 and c.a.stuck(k):
						m *= 1.5
					c.line(c.a.me(),c.a.me()+c.flat(c.a.at(k)-c.a.me()).normalized()*26.,1.1,m,"natura")
				"trappolista":
					var traps: Array = c.area("tagliola")
					if traps.size()>=3:
						c.zones.erase(traps[0])
					c.zone("tagliola",c.a.me(),2.7,40.,.15,"ferro")
				"guardaboschi":
					var mine: Array = c.company("compagno")
					var w: Dictionary = mine[0] if mine else wolf(c)
					w.hp = w.max
					w.prey = k
					w.pos = c.a.at(k)+c.flat(c.a.me()-c.a.at(k)).normalized()*1.5
					c.hit(k,.9,"natura",1.)
					c.mark(k,"esposto",20.,20.,6.)
	return true

func used(c,slot,_k):
	if slot==0 and c.level>=2:
		c.gain(40.)

func strike(c,k,_heavy):
	if c.pool>=c.cap-.5:
		c.drain()
		c.line(c.a.me(),c.a.me()+c.flat(c.a.at(k)-c.a.me()).normalized()*14.,1.1,1.3,"natura")
	elif c.flat(c.a.at(k)-c.a.me()).length()>6.:
		c.gain(12.)

func suffer(c,_k,n) -> float:
	c.gain(-35.)
	return n

func pulse(c,z,keys):
	if z.id!="tagliola" or keys.is_empty():
		return
	var set_off := [z]
	if c.level>=5:
		set_off += c.area("tagliola").filter(func(o): return o!=z and o.pos.distance_to(z.pos)<6.)
	for t in set_off:
		t.left = 0.
		c.blast(t.pos,2.6,1.8,"ferro",1.8)

func tick(c,dt):
	if c.spec=="cecchino":
		# A lookout: whoever does not move sees further.
		if c.still>1.2:
			c.buff("might.appostato",.3,.12)
			c.a.reach(16.)
		else:
			c.a.reach(0.)
	if c.still>.4 and c.fighting():
		c.gain(dt*(28. if c.level>=4 and c.company("lupo") else 20.))
	if c.spec=="guardaboschi" and c.company("compagno").is_empty() and not c.has("lutto"):
		wolf(c)

func parted(c,m):
	if m.id=="compagno":
		c.buff("lutto",12.)

func status(c) -> String: return "Tiro perfetto" if c.pool>=c.cap-.5 else ""

func advise(c) -> int:
	if c.spec and c.ready(2) and (c.spec!="trappolista" or c.area("tagliola").size()<2):
		return 2
	if c.ready(0) and c.near(c.a.me(),4.5):
		return 0
	return 1 if c.ready(1) else -1
