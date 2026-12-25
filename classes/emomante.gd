extends "res://classes/base.gd"

# Life is the currency. Little of it left makes the blood run faster.
func _init():
	page = {"id":"emomante","name":"Emomante","trunk":5,"group":"morte","roles":["Magia","Danno esplosivo"],"hard":3,"tint":"ff3a52","icon":"water",
		"line":"Paga con la propria vita, incassa con quella altrui.",
		"story":"Il primo Emomante cercava di ricordare il nome della figlia. Lo trovò scritto nel sangue, e da allora legge soltanto quello.",
		"pool":{"name":"Sangue","icon":"water","tint":"ff3a52","max":100.,"text":"Lo ottieni ferendoti o facendo sanguinare i nemici."},
		"trait":{"name":"Pressione","text":"Meno vita hai, più le magie di sangue feriscono: fino a due quinti in più."},
		"gear":"Lame rituali, vesti scure","blow":{"reach":7.5,"tempo":.65,"power":1.15,"tag":"sangue"},
		"duel":{"role":"Caster","far":12.,"strength":1.,"soak":1.,"ease":8.5,"rhythm":2.1,"weapon":"knife","how":"La tua vita è la tua moneta. La spendi per far sanguinare il nemico, e te la riprendi quando le crepe scoppiano.",
			"open":["Taglio vivo","water","ff5a6a",24.,0.,"Si lancia anche in cammino. Apre una crepa, fino a tre, e il nemico sanguina per 6 secondi.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{"rot":.22,"tint":"ff3a52"}],
			"burst":["Emorragia","heart-pulse","ff3a52",38.,.9,"Si lancia da fermo in meno di un secondo. Fa esplodere le crepe: ognuna ti dà 5 vita e 6 Sangue.","Le tre crepe sono accese e la terra sotto di te è sicura.",{"mend":5.,"gain":6.}]},
		"arts":[art("Incisione","Incisione","knife","ff5a6a",12.,4.,0.,"sangue","Rinunci a 8 vita: il nemico sanguina a lungo e guadagni 30 Sangue.","Quando hai vita da spendere e poco Sangue.","colpo","fallo sanguinare"),
			art("Lancia","Lancia di sangue","water","ff2a42",14.,3.5,35.,"sangue","Una lancia che trapassa tutti fino a 14 metri e ti restituisce parte della vita tolta.","Con 35 Sangue, meglio se il nemico già sanguina.","spende","hai Sangue per la lancia")],
		"growth":["L’Incisione colpisce anche un secondo nemico","La Lancia ferisce di più chi sanguina"],
		"strong":"Danni altissimi al limite della vita; si cura ferendo.","weak":"Un errore e il limite diventa la fine; con la luce guarisce male se vampiro.",
		"bond":"Il Chierico gli permette di osare; il Custode Sanguigno protegge chi osa.",
		"specs":{
			"sovrano":{"name":"Sovrano Cremisi","role":"Controllo","icon":"crown","text":"Il sangue degli altri gli obbedisce.","art":art("Dominio","Dominio cremisi","crown","ff4a5a",13.,12.,25.,"sangue","Chi sanguina entro 8 metri dal bersaglio viene bloccato e trascinato; le ferite scoppiano tutte insieme.","Dopo aver fatto sanguinare più nemici.","spende","fai scoppiare le ferite"),"apex":"Ogni nemico dominato ti dà 10 Sangue e colpisce il suo vicino."},
			"martire":{"name":"Martire","role":"Sacrificio","icon":"heart","text":"Si svuota perché gli altri non cadano.","art":art("Offerta","Offerta","heart","ff8a8a",0.,13.,0.,"sangue","Rinunci a 22 vita: tu e i compagni colpite molto più forte per 7 secondi, e loro guariscono di 18.","Prima di un attacco deciso di tutto il gruppo.","nutre","offri il tuo sangue"),"apex":"Un colpo mortale durante l’Offerta ti lascia in piedi con 25 vita."},
			"custode":{"name":"Custode Sanguigno","role":"Protezione","icon":"heart-plus","text":"Sposta la vita da chi ne ha a chi ne manca.","art":art("Trasfusione","Trasfusione","heart-pulse","ff6a7a",12.,10.,20.,"sangue","Strappi vita al nemico: cura chi ne ha più bisogno e il resto diventa scudo per tutti.","Quando un compagno, o tu, è sotto metà vita.","salva","riprenditi la sua vita"),"apex":"Metà dei colpi che ricevi con lo scudo torna come Sangue."}}}

func act(c,slot,k) -> bool:
	match slot:
		0:
			c.pay(8.)
			c.gain(30.)
			var keys: Array = c.near(c.a.at(k),5.).slice(0,2 if c.level>=2 else 1)
			for f in keys:
				c.hit(f,.7,"sangue")
				c.dot(f,"emorragia",.24,6,1.,"sangue")
		1:
			var way: Vector3 = c.flat(c.a.at(k)-c.a.me()).normalized()
			var keys: Array = c.line(c.a.me(),c.a.me()+way*14.,1.1,1.9,"sangue")
			for f in keys:
				if c.level>=4 and c.festering(f,"emorragia"):
					c.hit(f,.5,"sangue")
			c.heal(8.+3.*mini(3,keys.size()),"sangue")
		2:
			match c.spec:
				"sovrano":
					var bleeding: Array = c.near(c.a.at(k),8.).filter(func(f): return c.festering(f))
					if bleeding.is_empty():
						c.a.tell("Nessuno sanguina • Prima Incisione")
						return false
					for f in bleeding:
						c.pull(f,c.a.at(k),4.)
						c.halt(f,1.8)
						var due: float = c.ripen(f,"emorragia")
						c.fx("burst",c.a.at(f),"sangue",1.3)
						c.hit(f,.8+due*1.15,"sangue")
						if c.level>=5:
							c.gain(10.)
							var by_: Array = c.near(c.a.at(f),4.)
							if by_.size()>1:
								c.hit(by_[1],.6,"sangue")
				"martire":
					if c.a.life()<=24.:
						c.a.tell("Non ti resta abbastanza vita")
						return false
					c.pay(22.)
					c.gain(35.)
					c.rally("might.offerta",7.,.35,10.)
					c.buff("offerta",7.)
					for who in c.friends(10.):
						if who!=c.a.self_id():
							c.aid(who,18.,"sangue")
				"custode":
					c.fx("beam",c.a.at(k)+Vector3.UP,"sangue",.5,c.a.me()+Vector3.UP)
					c.hit(k,1.5,"sangue")
					var over: float = c.aid(c.weakest(12.),26.,"sangue")
					c.ward_all(10.+over*.6,9.,9.)
	return true

func strike(c,_k,_heavy): c.gain(6.)

func wounded(c,_k,_n,tag):
	if c.by=="emorragia" and tag=="sangue":
		c.gain(3.)

func tune(c,_k,m,tag) -> float:
	return m*(1.+.4*(1.-c.a.life()/100.)) if tag=="sangue" else m

func suffer(c,_k,n) -> float:
	if c.spec=="custode" and c.level>=5 and c.shield>0.:
		c.gain(n*.5)
	return n

func spare(c) -> bool:
	if c.spec=="martire" and c.level>=5 and c.has("offerta"):
		c.drop("offerta")
		c.a.revive(25.)
		c.a.tell("Offerta • Il sangue ti tiene in piedi")
		return true
	return false

func advise(c) -> int:
	var life: float = c.a.life()
	var k: int = c.a.chosen()
	if c.spec=="custode" and c.ready(2) and c.a.mate_life(c.weakest(12.))<65.:
		return 2
	if c.spec=="sovrano" and c.ready(2) and k and c.festering(k,"emorragia"):
		return 2
	if c.spec=="martire" and c.ready(2) and life>50. and c.fighting():
		return 2
	if c.ready(1):
		return 1
	return 0 if c.ready(0) and life>35. else -1
