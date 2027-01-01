extends "res://classes/base.gd"

# The dead are the resource. Remains gather where enemies fall, and also while
# a long fight chips them away.
var chips := 0

func _init():
	page = {"id":"negromante","name":"Negromante","trunk":5,"group":"morte","roles":["Magia","Evocatore"],"hard":2,"tint":"cf92ff","icon":"skull-crossbones",
		"line":"Ogni nemico caduto combatte la battaglia seguente.",
		"story":"Tutti chiedono ai morti di tacere. Il Negromante ha chiesto loro cosa volessero, e da allora gli devono un favore.",
		"pool":{"name":"Resti","icon":"grave-stone","tint":"cf92ff","max":6.,"pips":true,"text":"Uno per ogni nemico ucciso, uno ogni quattro colpi, uno quando un’evocazione si spezza."},
		"trait":{"name":"Niente va perso","text":"Le evocazioni che cadono lasciano Resti. Il Sifone con almeno 3 Resti ne spende uno e cura il doppio."},
		"gear":"Falci e bastoni, vesti","blow":{"reach":8.,"tempo":.7,"power":1.3,"tag":"morte"},
		"duel":{"role":"Caster","far":13.,"strength":1.,"soak":1.,"ease":8.,"rhythm":2.1,"weapon":"skull","how":"Maledici il nemico anche in cammino, e lasci che marcisca. Poi ti fermi a mietere.",
			"open":["Maledizione","pentagram","cf92ff",30.,0.,"Apre una crepa, fino a tre, e il nemico marcisce per 6 secondi. Si lancia anche in cammino.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{"rot":.22}],
			"burst":["Mietitura","coffin","8fffc0",40.,1.,"Si lancia da fermo in un secondo. Fa esplodere le crepe, e ogni crepa ti dà 4 vita.","Le tre crepe sono accese e la terra sotto di te è sicura.",{"mend":4.}]},
		"arts":[art("Sifone","Sifone","heart-pulse","cf92ff",10.,12.,0.,"morte","Strappi energia al nemico entro 10 metri. Recuperi 20 vita e 2 secondi di Eco.","Quando sei ferito e il nemico è a portata."),
			art("Ossa","Evoca ossa","skull-crossbones","8fffc0",16.,18.,0.,"morte","Un morto si alza e combatte per te 14 secondi. I suoi colpi ti curano.","All’inizio: tiene il nemico lontano da te.")],
		"growth":["Il Sifone dà anche un Resto","Il morto evocato ne porta un secondo"],
		"strong":"Più nemici ci sono, più è forte; sempre accompagnato.","weak":"Contro un avversario solo parte piano; fragile da vicino.",
		"bond":"Ogni uccisione dei compagni vicini gli lascia Resti; l’Architetto d’Ossa lavora sullo stesso materiale.",
		"specs":{
			"evocatore":{"name":"Evocatore","role":"Evocatore","icon":"account-group","text":"Un piccolo esercito.","art":art("Schiera","Schiera dei morti","account-group","8fffc0",0.,12.,1.,"morte","Spende fino a 4 Resti: ognuno diventa uno scheletro per 14 secondi.","Con 3 o più Resti.","nutre","hai Resti da rianimare"),"apex":"Gli scheletri che scadono scoppiano in schegge."},
			"pestifero":{"name":"Pestifero","role":"Danno nel tempo","icon":"mushroom","text":"Una malattia che passa di corpo in corpo.","art":art("Peste","Peste","mushroom","a8d84a",14.,8.,0.,"natura","Il nemico si ammala per 8 secondi e contagia chi gli sta vicino. Premuta su un malato, scoppia.","Sul nemico al centro del gruppo.","colpo","fallo ammalare"),"apex":"Chi muore malato esplode e contagia tutti."},
			"mietitore":{"name":"Mietitore","role":"Mischia","icon":"skull","text":"Lascia le retrovie e prende la falce.","art":art("Falce","Falce","skull","e8d8ff",0.,7.,1.,"morte","Una falciata larga 4 metri che spende tutti i Resti. I nemici comuni sotto un quarto di vita muoiono.","In mezzo ai nemici feriti.","spende","mieti i feriti"),"apex":"Ogni vita presa dalla Falce ti restituisce 10 vita e un Resto."}}}

func act(c,slot,k) -> bool:
	match slot:
		0:
			c.hit(k,.6,"morte")
			c.heal(20.*maxf(c.mercy,.6))
		1: bone(c)
		2:
			match c.spec:
				"evocatore" when c.altered.has(c.PATH):
					var n: int = mini(4,1+int(c.pool))
					c.gain(-float(n-1))
					c.fx("shatter",c.a.at(k),"morte",2.2)
					c.blast(c.a.at(k),4.,.5+.4*n,"morte")
				"evocatore":
					var n: int = mini(4,1+int(c.pool))
					c.gain(-float(n-1))
					for i in n:
						bone(c,"schiera",.32,30.)
				"pestifero":
					if c.festering(k,"peste"):
						var m: float = c.ripen(k,"peste")
						c.blast(c.a.at(k),4.,.6+m,"natura")
					else:
						plague(c,k)
				"mietitore":
					if c.near(c.a.me(),4.2).is_empty():
						return false
					var n: float = 1.+c.drain()
					var keys: Array = c.ahead(4.2,-.1)
					c.fx("fan",c.a.me(),"morte",4.2,c.a.me()+c.a.heading()*4.)
					for f in keys:
						var doomed: bool = c.a.share(f)<.25 and not c.a.boss(f)
						if c.hit(f,20. if doomed else 1.2+.28*n,"morte") and c.level>=5:
							c.heal(10.*maxf(c.mercy,.6))
							c.gain(1.)
	return true

func bone(c,id:="ossa",power:=.45,hp:=45.):
	c.summon(id,{"look":"bones","left":14.,"hp":hp,"power":power,"every":1.25,"speed":5.4,"tag":"morte","tint":"8fffc0","guard":.2 if id=="ossa" else .0})

func plague(c,k):
	c.dot(k,"peste",.3,8,1.,"natura")

func used(c,slot,_k):
	if slot==0:
		if c.pool>=3.:
			c.gain(-1.)
			c.heal(18.*maxf(c.mercy,.6))
		elif c.level>=2:
			c.gain(1.)
	elif slot==1 and c.level>=4 and not c.altered:
		bone(c,"secondo",.3,30.)

func strike(c,_k,_heavy):
	chips += 1
	if chips>=4:
		chips = 0
		c.gain(1.)

func wounded(c,k,_n,_tag):
	if c.by=="peste":
		for f in c.near(c.a.at(k),3.5) if c.alive(k) else []:
			if f!=k and not c.festering(f,"peste"):
				plague(c,f)
				return

func bite(c,m,_k):
	if m.id in ["ossa","secondo"]:
		c.heal(3.*c.mercy)

func parted(c,m):
	if m.look!="bones":
		return
	c.gain(1. if m.id!="schiera" else .34)
	if m.id=="schiera" and c.level>=5:
		c.blast(m.pos,3.,.6,"morte")

func slew(c,k,at):
	c.gain(1.)
	if c.spec=="pestifero" and c.level>=5 and c.festering(k,"peste"):
		c.fx("burst",at,"natura",1.8)
		for f in c.near(at,5.):
			if f!=k:
				c.hit(f,.9,"natura")
				plague(c,f)

func advise(c) -> int:
	if c.ready(0) and c.a.life()<70. and c.a.chosen():
		return 0
	if c.spec=="evocatore" and c.ready(2) and c.pool>=3.:
		return 2
	if c.spec=="pestifero" and c.ready(2):
		return 2
	if c.spec=="mietitore" and c.ready(2) and c.pool>=2. and c.near(c.a.me(),4.):
		return 2
	return 1 if c.ready(1) else -1
