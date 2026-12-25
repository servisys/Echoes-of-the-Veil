extends "res://classes/base.gd"

# Torpor gathers on the enemy until it sleeps; whoever strikes a sleeper wakes
# its nightmare, which is the real wound.
var lucid := 0.

func _init():
	page = {"id":"onironauta","name":"Onironauta","trunk":1,"group":"arcano","roles":["Controllo","Magia"],"hard":3,"tint":"b89aff","icon":"star-crescent",
		"line":"Addormenta i nemici, poi sveglia i loro incubi.",
		"story":"Chi dorme a Senzavolto sogna tutto lo stesso corridoio. L’Onironauta ha imparato ad aprirne le porte dall’altra parte.",
		"pool":{"name":"Sogno","icon":"star-crescent","tint":"b89aff","max":100.,"text":"Cresce quando un nemico si addormenta o un’illusione viene spezzata. Rafforza gli incubi."},
		"trait":{"name":"Torpore","text":"Ogni magia lascia Torpore. A 5 il nemico dorme; il primo colpo lo sveglia in un Incubo che ferisce tre volte tanto."},
		"gear":"Lanterne e bastoni, vesti","blow":{"reach":9.,"tempo":.75,"power":1.2,"tag":"sogno"},
		"duel":{"role":"Caster","far":13.,"strength":.95,"soak":1.,"ease":8.5,"rhythm":2.2,"weapon":"star-crescent","how":"Riempi il nemico di Torpore finché dorme, poi lo svegli nel modo peggiore.",
			"open":["Sussurro","star-crescent","b89aff",28.,0.,"Si lancia anche in cammino. Apre una crepa, fino a tre, e lascia Torpore.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{}],
			"burst":["Risveglio","eye","d8b8ff",40.,1.,"Si lancia da fermo in un secondo. Fa esplodere le crepe e lascia il nemico fermo per un attimo.","Le tre crepe sono accese e la terra sotto di te è sicura.",{"hold":1.6}]},
		"arts":[art("Polvere","Polvere di sogno","creation","cbb4ff",0.,4.5,0.,"sogno","Una nube davanti a te fino a 8 metri: ferisce poco e lascia 2 Torpore a tutti.","Appena vedi i nemici, più volte.","apre","riempilo di Torpore",7.5),
			art("Miraggio","Miraggio","drama-masks","e0b0ff",0.,10.,0.,"sogno","Un’altra copia di te attira i nemici per 6 secondi. Chi la colpisce si riempie di Torpore.","Quando ti raggiungono: lascia la copia e spostati.","muove","lascia la copia e spostati")],
		"growth":["La Polvere rallenta chi ha già 3 Torpore","Il Miraggio, svanendo, scoppia in polvere"],
		"strong":"Può spegnere un gruppo intero e scegliere chi affrontare.","weak":"I capi dormono poco; se tutti colpiscono i dormienti a caso spreca tutto.",
		"bond":"Un colpo pesante di Guerriero o Ladro su un dormiente scatena l’Incubo più forte.",
		"specs":{
			"illusioni":{"name":"Tessitore di illusioni","role":"Controllo","icon":"drama-masks","text":"Nessuno sa più quale sia quello vero.","art":art("Specchi","Sala degli specchi","drama-masks","e8c8ff",0.,17.,0.,"sogno","Tre copie combattono con te per 9 secondi. Ogni 2 secondi un colpo che ti raggiunge trova una copia: vi scambiate di posto e non ti ferisce.","Quando sei circondato.","regge","confondili con le copie"),"apex":"Ogni copia spezzata lascia 2 Torpore a chi le sta vicino."},
			"incubo":{"name":"Incubo","role":"Danno","icon":"ghost","text":"Dà un corpo alle paure degli altri.","art":art("Terrore","Terrore notturno","ghost","9a5aff",13.,13.,30.,"sogno","Dalla paura del nemico nasce una creatura che lo insegue per 10 secondi. Più Torpore ha, più è forte.","Su un nemico con 3 o più Torpore.","nutre","dai corpo alla sua paura"),"apex":"Ogni Incubo svegliato fa nascere un piccolo terrore."},
			"lucido":{"name":"Sognatore lucido","role":"Mobilità","icon":"eye","text":"Sa di sognare, e cambia le regole.","art":art("Lucido","Sogno lucido","eye","fff0ff",0.,19.,0.,"sogno","Per 5 secondi i danni sono per metà un sogno e le abilità tornano molto prima. Al risveglio tutti i vicini prendono Torpore.","Quando vuoi lanciare tutto di fila.","nutre","entra nel sogno"),"apex":"Durante il Sogno lucido ogni abilità ti sposta alle spalle del nemico scelto o lontano da lui."}}}

func start(_c): lucid = 0.

func drowse(c,k,n: float):
	if not c.alive(k) or c.marked(k,"dorme"):
		return
	if c.mark(k,"torpore",n,5.,10.)>=5.:
		c.unmark(k,"torpore")
		var s: float = maxf(1.,c.halt(k,3.2))
		c.mark(k,"dorme",1.,1.,s+.3)
		c.gain(25.)
		c.fx("sleep",c.a.at(k),"sogno",1.2)

func act(c,slot,k) -> bool:
	match slot:
		0:
			var keys: Array = c.ahead(8.,.35)
			if keys.is_empty():
				return false
			c.fx("fan",c.a.me(),"sogno",8.,c.a.me()+c.a.heading()*8.)
			for f in keys:
				if c.marked(f,"dorme"):
					continue
				if c.level>=2 and c.marked(f,"torpore")>=3.:
					c.halt(f,.5)
				c.hit(f,.75,"sogno")
				drowse(c,f,2.)
		1:
			var m := image(c,c.a.me(),6.)
			c.a.lure(m.pos,8.,3.)
		2:
			match c.spec:
				"illusioni":
					for i in 3:
						image(c,c.a.me()+Vector3.FORWARD.rotated(Vector3.UP,TAU*i/3.)*1.8,9.,false)
					c.buff("specchi",9.)
				"incubo":
					terror(c,k,.5+.14*c.marked(k,"torpore")+(.4 if c.marked(k,"dorme") else 0.),10.,1.3)
				"lucido":
					lucid = 5.
					c.buff("haste.lucido",5.,.6)
					c.buff("guard.lucido",5.,.5)
	if c.spec=="lucido" and c.level>=5 and lucid>0. and slot<2 and c.a.chosen():
		var f: int = c.a.chosen()
		if c.flat(c.a.at(f)-c.a.me()).length()<4.:
			c.a.go(c.a.me()+c.flat(c.a.me()-c.a.at(f)).normalized()*6.)
		else:
			c.behind(f)
	return true

func image(c,at: Vector3,seconds: float,still:=true) -> Dictionary:
	return c.summon("copia",{"look":"double","pos":at,"left":seconds,"hp":35.,"power":.26,"every":1.2,"still":still,"reach":8.,"tag":"sogno","tint":"b89aff","guard":.45})

func terror(c,k,power: float,seconds: float,size: float):
	c.summon("terrore",{"look":"shade","pos":c.a.at(k)+Vector3.RIGHT*1.4,"left":seconds,"hp":40.,"power":power,"every":1.1,"speed":6.5,"tag":"sogno","tint":"9a5aff","size":size,"prey":k})

func strike(c,k,_heavy): drowse(c,k,1.)

func bite(c,m,k):
	if m.id=="copia":
		drowse(c,k,.5)

# The sleeper wakes: only a real blow does it, not a wound over time.
func tune(c,k,m,tag) -> float:
	if m>=.5 and c.unmark(k,"dorme"):
		c.a.tell("Incubo")
		c.fx("burst",c.a.at(k),"sogno",1.8)
		if c.spec=="incubo" and c.level>=5:
			terror(c,k,.35,6.,.8)
		var bonus: float = 1.5+c.pool*.008
		c.later(.01,func(): c.hit(k,bonus,"sogno"))
	return m

func suffer(c,_k,n) -> float:
	var copies: Array = c.company("copia")
	if c.spec=="illusioni" and c.has("specchi") and copies and not c.has("scambio"):
		var m: Dictionary = copies[0]
		var here: Vector3 = c.a.me()
		if c.a.go(m.pos):
			m.pos = here
		c.buff("scambio",2.)
		c.hurt(m,20.)
		return 0.
	return n

func parted(c,m):
	if m.id!="copia":
		return
	c.gain(10.)
	if c.level>=4 and m.still or c.spec=="illusioni" and c.level>=5:
		c.fx("ring",m.pos,"sogno",3.5)
		for f in c.near(m.pos,3.5):
			drowse(c,f,2.)

func tick(c,dt):
	if lucid>0.:
		lucid -= dt
		if lucid<=0.:
			for f in c.near(c.a.me(),7.):
				drowse(c,f,3.)

func status(c) -> String:
	var k: int = c.a.chosen()
	return "Dorme: colpisci" if c.marked(k,"dorme") else ("Torpore %d"%c.marked(k,"torpore") if c.marked(k,"torpore")>=1. else "")

func advise(c) -> int:
	var k: int = c.a.chosen()
	if c.marked(k,"dorme"):
		return -1
	if c.spec=="incubo" and c.ready(2) and k and c.marked(k,"torpore")>=3.:
		return 2
	if c.spec=="lucido" and c.ready(2) and c.fighting() and c.wait[0]>1.:
		return 2
	if c.spec=="illusioni" and c.ready(2) and c.near(c.a.me(),7.):
		return 2
	if c.ready(1) and c.near(c.a.me(),5.):
		return 1
	return 0 if c.ready(0) and c.ahead(7.5,.35) else -1
