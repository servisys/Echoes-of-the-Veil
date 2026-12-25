extends "res://classes/base.gd"

# Three beasts, one leader at a time. Who leads gives the whole pack its gift.
const BEASTS := {"lupo":{"look":"wolf","tint":"c0c8d8","power":.42,"every":1.1,"speed":8.,"hp":60.},
	"cinghiale":{"look":"boar","tint":"b08058","power":.34,"every":1.7,"speed":5.4,"hp":110.,"guard":.3,"size":.95},
	"falco":{"look":"hawk","tint":"f0d090","power":.3,"every":.9,"speed":10.,"hp":35.,"reach":2.2,"size":.8}}
const NAMES := {"lupo":"Lupo","cinghiale":"Cinghiale","falco":"Falco"}
const GIFT := {"lupo":["might.capo",.12],"cinghiale":["guard.capo",.15],"falco":["haste.capo",.2]}
var next := 0

func _init():
	page = {"id":"branco","name":"Signore del Branco","trunk":3,"group":"natura","roles":["Evocatore","Mischia"],"hard":2,"tint":"e0a860","icon":"paw",
		"line":"Lupo, cinghiale e falco: chi guida cambia tutto il branco.",
		"story":"È cresciuto tra gli animali che fuggivano dal Velo. Loro lo sentono arrivare prima delle campane, e lui sente loro.",
		"pool":{"name":"Legame","icon":"link-variant","tint":"e0a860","max":100.,"text":"Cresce quando tu e una bestia colpite lo stesso nemico. Gli ordini lo spendono."},
		"trait":{"name":"Capobranco","text":"L’ultima bestia chiamata guida: il Lupo dà forza, il Cinghiale difesa, il Falco rapidità, a te e ai compagni vicini."},
		"gear":"Lance, asce e bastoni, pelli","blow":{"reach":3.,"tempo":.48,"power":1.05,"tag":"natura"},
		"duel":{"role":"Melee","far":0.,"strength":1.,"soak":.95,"ease":9.,"rhythm":2.1,"weapon":"axe","how":"Combatti insieme alle bestie. Quando tu e loro colpite lo stesso nemico il Legame cresce, e il Legame diventa ordini.",
			"open":["Zanna","paw","e0a860",26.,0.,"Apre una crepa nel nemico, fino a tre. Il Legame cresce di 6.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{"gain":6.}],
			"burst":["Morsa","sword-cross","ffb45a",40.,0.,"Fa esplodere le crepe intorno a te. Ogni crepa dà 6 Legame e 3 vita.","Le tre crepe sono accese.",{"gain":6.,"mend":3.}]},
		"arts":[art("Richiamo","Richiamo","paw","e8b870",0.,5.,0.,"natura","Chiami la bestia seguente: Lupo, Cinghiale, Falco. Diventa la guida. Due possono restare insieme.","Per avere accanto la bestia giusta e il suo dono.","nutre","chiama una bestia"),
			art("Ordine","Ordine d’attacco","crosshairs","ffb060",16.,6.,25.,"natura","Tutte le bestie saltano sul bersaglio nello stesso istante. Più sono, più ferisce.","Con almeno due bestie e il Legame a 25.","colpo","tutte insieme su di lui")],
		"growth":["Una bestia chiamata arriva con un assalto","Possono restare tre bestie insieme"],
		"strong":"Non combatte mai da solo; sceglie difesa o attacco al volo.","weak":"Se le bestie cadono perde metà della forza.",
		"bond":"I doni del capobranco valgono anche per i compagni.",
		"specs":{
			"alfa":{"name":"Alfa","role":"Mischia","icon":"paw","text":"Diventa per metà bestia e guida lui.","art":art("Artigli","Artigli dell’Alfa","paw","ff8a5a",0.,16.,30.,"natura","Per 8 secondi hai artigli e zanne: colpi più forti, più rapidi, e ogni colpo chiama il morso di una bestia.","Quando sei in mischia con il branco vicino.","nutre","caccia con il branco"),"apex":"Durante gli Artigli valgono i doni di tutte e tre le bestie."},
			"muta":{"name":"Muta di caccia","role":"Danno","icon":"account-group","text":"Tutto il branco su una sola preda.","art":art("Caccia","Caccia aperta","map-marker-path","ffd070",18.,15.,30.,"natura","Marchi una preda: per 8 secondi le bestie colpiscono al doppio della velocità e la preda è esposta.","Sul nemico più pericoloso.","nutre","marca la preda"),"apex":"Se la preda muore, la Caccia passa alla più vicina senza finire."},
			"custode":{"name":"Custode delle bestie","role":"Difesa","icon":"heart-plus","text":"Lui e il branco sono una cosa sola.","art":art("Vincolo","Vincolo di sangue","link-variant","9be070",0.,14.,20.,"natura","Curi le bestie, e per 8 secondi metà dei danni che ricevi si divide tra loro.","Prima di una raffica di colpi.","spende","dividi i colpi con il branco"),"apex":"Quando una bestia cade durante il Vincolo ti cura di 18 e torna dopo 4 secondi."}}}

func start(c):
	next = 0
	call_(c,"lupo")

func pack(c) -> Array:
	return c.minions.filter(func(m): return m.id in BEASTS)

func call_(c,kind: String) -> Dictionary:
	for m in c.company(kind):
		c.part(m)
	while pack(c).size()>=(3 if c.level>=4 else 2):
		c.part(pack(c)[0])
	var p: Dictionary = BEASTS[kind].duplicate()
	p.left = INF
	return c.summon(kind,p)

func leader(c) -> String:
	var p := pack(c)
	return p.back().id if p else ""

func act(c,slot,k) -> bool:
	match slot:
		0:
			next = (next+1)%3
			var kind: String = BEASTS.keys()[next]
			var m := call_(c,kind)
			c.a.tell("Guida il "+NAMES[kind])
			var foe: int = c.a.chosen()
			if c.level>=2 and foe and c.flat(c.a.at(foe)-c.a.me()).length()<14.:
				m.pos = c.a.at(foe)+c.flat(c.a.me()-c.a.at(foe)).normalized()*1.5
				c.hit(foe,.8,"natura",.4)
		1:
			var p := pack(c)
			if p.is_empty():
				c.a.tell("Nessuna bestia • Richiamo")
				return false
			for i in p.size():
				var m: Dictionary = p[i]
				m.prey = k
				c.later(.12*i,func():
					if c.alive(k) and m in c.minions:
						m.pos = c.a.at(k)+Vector3.FORWARD.rotated(Vector3.UP,TAU*i/3.)*1.5
						m.act = .4
						c.hit(k,.85,"natura",.4 if m.id=="cinghiale" else 0.))
		2:
			match c.spec:
				"alfa":
					c.buff("artigli",8.)
					c.buff("might.artigli",8.,.25)
					c.buff("swift.artigli",8.,.2)
					if c.level>=5:
						for g in GIFT.values():
							c.buff(g[0]+"tre",8.,g[1])
					c.fx("burst",c.a.me(),"natura",1.6)
				"muta": hunt(c,k,8.)
				"custode":
					for m in pack(c):
						m.hp = m.max
					c.buff("vincolo",8.)
					c.fx("ring",c.a.me(),"natura",3.)
	return true

func hunt(c,k,seconds: float):
	c.mark(k,"preda",1.,1.,seconds)
	c.mark(k,"esposto",15.,15.,seconds)
	for m in pack(c):
		m.prey = k

func strike(c,k,_heavy):
	for m in pack(c):
		if m.prey==k or c.flat(m.pos-c.a.at(k)).length()<3.:
			c.gain(6.)
		if c.has("artigli") and c.flat(m.pos-c.a.at(k)).length()<4.:
			m.act = .4
			c.hit(k,.3,"natura")
			break

func bite(c,m,k):
	if m.id in BEASTS:
		if k==c.a.chosen():
			c.gain(4.)
		if c.marked(k,"preda"):
			m.wait *= .5

func suffer(c,_k,n) -> float:
	var p := pack(c)
	if c.has("vincolo") and p:
		for m in p:
			c.hurt(m,n*.5/p.size())
		return n*.5
	return n

func parted(c,m):
	if m.id in BEASTS and m.hp<=0. and c.spec=="custode" and c.level>=5 and c.has("vincolo"):
		c.heal(18.)
		c.later(4.,func(): call_(c,m.id))

func slew(c,k,at):
	if c.spec=="muta" and c.level>=5 and c.marked(k,"preda"):
		for f in c.near(at,14.):
			if f!=k:
				hunt(c,f,maxf(4.,c.marks[k]["preda"].left))
				return

func tick(c,_dt):
	var g: String = leader(c)
	if g:
		for who in c.friends(8.):
			c.a.bless(who,GIFT[g][0],.4,GIFT[g][1])

func status(c) -> String:
	var g := leader(c)
	return "Guida: "+NAMES[g] if g else "Branco disperso"

func advise(c) -> int:
	if c.ready(0) and pack(c).size()<2:
		return 0
	if c.spec and c.ready(2) and c.fighting() and (c.spec!="custode" or c.a.menaced() or c.a.life()<70.):
		return 2
	return 1 if c.ready(1) and pack(c) and (c.wait[2]>4. or c.pool>=55. or not c.spec) else -1
