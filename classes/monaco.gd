extends "res://classes/base.gd"

# The last three gestures decide which Form closes the sequence: P is a blow,
# V the step of the wind, R the open palm.
var steps := []
var forms := 0
var owed := 0.

func _init():
	page = {"id":"monaco","name":"Monaco","trunk":2,"group":"acciaio","roles":["Mischia","Mobilità"],"hard":3,"tint":"8fe0d0","icon":"run-fast",
		"line":"Tre gesti di fila compongono una Forma, ogni ordine la cambia.",
		"story":"I monaci del Chiostro sommerso parlavano solo con le mani. Il Chiostro è sott’acqua, la lingua no.",
		"pool":{"name":"Sequenza","icon":"sync","tint":"8fe0d0","max":3.,"pips":true,"text":"Gli ultimi gesti: Pugno, Vento, Palmo. Al terzo parte la Forma."},
		"trait":{"name":"Forme","text":"Tre Pugni: Tigre, un colpo in più. Con un Vento: Gru, ti cura e ricarica la Schivata. Con un Palmo: Serpente, blocca. Con entrambi: Drago, colpisce tutto intorno."},
		"gear":"Mani, bastoni e lame corte, vesti leggere","blow":{"reach":2.7,"tempo":.34,"power":.85,"tag":"ferro"},
		"duel":{"role":"Melee","far":0.,"strength":.95,"soak":1.,"ease":10.5,"rhythm":1.6,"weapon":"gesture-tap","how":"Colpi rapidi e leggeri. Ogni gesto conta: al terzo parte una Forma, e quale dipende da te.",
			"open":["Pugno","gesture-tap","8fe0d0",20.,0.,"Un pugno rapido che costa poco. Apre una crepa, fino a tre. Se il nemico è fermo ne apre due.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{"still":2}],
			"burst":["Onda","waves","5fd0e8",36.,0.,"Fa esplodere le crepe. Ogni crepa ti ridà 5 energia, e la Schivata torna pronta.","Le tre crepe sono accese.",{"energy":5.,"dash":true}]},
		"arts":[art("Vento","Passo del vento","run-fast","a8f0e0",0.,4.,0.,"ferro","Scivoli in avanti di 6 metri colpendo chi attraversi. Gesto: Vento.","Per attraversare i nemici e comporre Gru o Drago.","muove","attraversalo"),
			art("Palmo","Palmo aperto","handshake","ffd9a0",3.,5.,0.,"ferro","Colpisci e respingi il nemico, spezzando il suo attacco. Gesto: Palmo.","Quando il nemico prepara un colpo, o come terzo gesto.","ferma","spezza il suo gesto",3.)],
		"growth":["Il Passo del vento rende intoccabile per mezzo secondo","Il Drago arriva più lontano e stordisce"],
		"strong":"Veloce, sempre in movimento, interrompe spesso.","weak":"Pochi danni se le Forme sono casuali; poca vita da perdere.",
		"bond":"Il Bardo gli dà il tempo; il Serpente tiene fermi i nemici per chi lancia da lontano.",
		"specs":{
			"millemani":{"name":"Mille Mani","role":"Mischia","icon":"account-group","text":"Una pioggia di pugni che completa Forme da sola.","art":art("Cento","Cento pugni","flash","ffe0a0",3.,11.,0.,"ferro","Otto pugni in un secondo e mezzo. Ognuno conta come gesto.","Quando il nemico è bloccato.","colpo","è fermo: non smettere"),"apex":"La Tigre colpisce due volte."},
			"acqua":{"name":"Via dell’Acqua","role":"Tank e supporto","icon":"waves","text":"I colpi gli scorrono addosso e se ne vanno con le Forme.","art":art("Flusso","Flusso","waves","7fd0ff",0.,16.,0.,"natura","Per 7 secondi metà dei danni resta sospesa. Ogni Forma ne lava via una parte; il resto torna alla fine.","Quando sta per arrivare una raffica di colpi.","regge","lascia scorrere i colpi"),"apex":"Ogni Forma cura i compagni vicini."},
			"palmo":{"name":"Palmo vibrante","role":"Danno ritardato","icon":"bell-ring","text":"Un tocco che uccide dopo.","art":art("Vibra","Palmo vibrante","bell-ring","ffb0d0",3.,14.,0.,"anima","Lasci una vibrazione nel nemico: ogni tuo colpo la carica, dopo 6 secondi esplode.","All’inizio, poi colpisci più che puoi.","nutre","lascia la vibrazione"),"apex":"Quando esplode salta sul nemico più vicino."}}}

func start(_c):
	steps = []
	owed = 0.

func act(c,slot,k) -> bool:
	match slot:
		0:
			var from: Vector3 = c.a.me()
			if not c.blink(6.):
				c.blink(2.5)
			c.line(from,c.a.me(),1.7,.8,"ferro")
			if c.level>=2:
				c.buff("guard.vento",.5,.65)
		1:
			c.interrupt(k)
			c.hit(k,1.,"ferro",.3)
			c.push(k,c.a.me(),1.6)
		2:
			match c.spec:
				"millemani":
					c.buff("cento",1.6)
					for i in 8:
						c.later(.18*i,func():
							if c.alive(k) and c.flat(c.a.at(k)-c.a.me()).length()<4.:
								c.hit(k,.24,"ferro")
								gesture(c,"P",k))
				"acqua":
					c.buff("flusso",7.)
					owed = 0.
					c.later(7.05,func():
						if owed>0.: c.pay(owed)
						owed = 0.)
				"palmo":
					c.mark(k,"vibra",1.,12.,7.)
					c.later(6.,func(): ring(c,k))
	return true

func ring(c,k):
	var n: float = c.unmark(k,"vibra")
	if n<=0.:
		return
	var at: Vector3 = c.a.at(k)
	c.fx("burst",at,"anima",1.5)
	c.blast(at,2.5,.7+.3*n,"anima")
	if c.level>=5:
		for f in c.near(at,8.):
			if f!=k:
				c.mark(f,"vibra",n*.4,12.,5.)
				c.later(4.,func(): ring(c,f))
				return

func used(c,slot,k):
	if slot<2:
		gesture(c,"VR"[slot],k)

func strike(c,k,_heavy):
	if c.marked(k,"vibra"):
		# A blow charges it, and does not put off the moment it rings.
		c.mark(k,"vibra",1.,12.,c.marks[k].vibra.left)
	gesture(c,"P",k)

func gesture(c,g: String,k: int):
	steps.append(g)
	c.pool = float(steps.size())
	if steps.size()<3:
		return
	var wind: bool = "V" in steps
	var palm: bool = "R" in steps
	steps = []
	c.pool = 0.
	forms += 1
	var at: Vector3 = c.a.at(k) if c.alive(k) else c.a.me()
	if wind and palm:
		c.a.tell("Forma del Drago")
		c.blast(c.a.me(),5. if c.level>=4 else 3.8,1.5,"ferro",.8 if c.level>=4 else 0.)
	elif wind:
		c.heal(8.)
		c.a.refresh_dash()
		c.fx("ring",c.a.me(),"natura",2.)
	elif palm:
		c.hit(k,.7,"ferro",1.4)
		c.fx("ring",at,"ombra",1.6)
	else:
		for i in 2 if c.spec=="millemani" and c.level>=5 else 1:
			c.hit(k,.8,"ferro")
		c.fx("slash",at,"fuoco",1.2)
	if c.has("flusso"):
		owed = maxf(0.,owed-9.)
	if c.spec=="acqua" and c.level>=5:
		c.aid_all(4.,7.)

func suffer(c,_k,n) -> float:
	if c.has("flusso"):
		owed += n*.5
		return n*.5
	return n

func status(c) -> String:
	var names := {"P":"Pugno","V":"Vento","R":"Palmo"}
	return " · ".join(steps.map(func(s): return names[s]))+("   Sospesi %d"%owed if owed>=1. else "")

func advise(c) -> int:
	if c.spec=="acqua":
		if c.ready(2) and c.a.menaced():
			return 2
	elif c.spec and c.ready(2) and c.near(c.a.me(),3.):
		return 2
	if c.ready(1) and (c.a.menaced() or "V" in steps):
		return 1
	return 0 if c.ready(0) and not "V" in steps and c.ahead(6.,.5) else -1
