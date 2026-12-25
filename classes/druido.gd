extends "res://classes/base.gd"

# Three bodies, each with its own hands. Linfa gathers in one shape and is
# spent on the way into the next.
const SHAPES := ["Umano","Orso","Corvo"]
var shape := 0

func _init():
	page = {"id":"druido","name":"Druido","trunk":3,"group":"natura","roles":["Tank","Guaritore","Distanza"],"hard":3,"tint":"b8d86a","icon":"leaf",
		"line":"Uomo, orso, corvo: tre corpi per tre problemi.",
		"story":"Quando la Selva Alta cominciò a marcire, il bosco cercò qualcuno che potesse andarsene. Il Druido è il bosco che cammina.",
		"pool":{"name":"Linfa","icon":"leaf","tint":"b8d86a","max":100.,"text":"Cresce agendo in una forma. Cambiare forma ne spende 30 e la trasforma in cura."},
		"trait":{"name":"Tre forme","text":"Umano cura e pianta, Orso regge e blocca, Corvo colpisce da lontano. La seconda abilità cambia con la forma."},
		"gear":"Bastoni e falcetti, pelli e foglie","blow":{"reach":2.9,"tempo":.5,"power":1.15,"tag":"natura"},
		"duel":{"role":"Healer","far":10.,"strength":.8,"soak":.9,"ease":8.5,"rhythm":2.1,"weapon":"leaf","how":"Tre corpi, tre mestieri. Da umano curi te e Oreste, da orso reggi i colpi, da corvo colpisci da lontano.",
			"open":["Rovo vivo","leaf","b8d86a",28.,0.,"Una spina da lontano, anche in cammino. Apre una crepa, fino a tre, e ridà 3 vita a Oreste.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{"mate":3.}],
			"burst":["Germoglio","flower","d8f08a",40.,0.,"Fa esplodere le crepe da lontano. Ogni crepa ridà 5 vita a te e a Oreste.","Le tre crepe sono accese.",{"mend":5.,"mate":5.}]},
		"bodies":[{"role":"Tank","far":0.,"strength":.92,"soak":.75,"ease":9.,"rhythm":2.3,"weapon":"paw","how":"Da orso i nemici vengono da te: reggi i colpi, e ogni ferita ti dà energia.",
			"open":["Zampata","paw","d8a060",26.,0.,"Una zampata che apre una crepa, fino a tre, e ti copre con uno scudo che assorbe 3 danni.","Ha meno di tre crepe. Le vedi sotto il suo nome.",{"shell":3.}],
			"burst":["Schianto","hammer","e0b070",40.,0.,"Fa esplodere le crepe intorno a te. Ogni crepa ti dà uno scudo che assorbe 5 danni.","Le tre crepe sono accese.",{"shell":5.}]},
			{"role":"Ranged","far":14.,"strength":.95,"soak":1.05,"ease":8.5,"rhythm":1.9,"weapon":"feather","how":"Da corvo voli lontano e veloce: colpisci in movimento e non farti raggiungere.",
			"open":["Penna","feather","a8c8ff",27.,0.,"Una penna affilata, anche in cammino. Apre una crepa, e oltre 7 metri fa più male.","Ha meno di tre crepe. Meglio se resti distante.",{"far":1.2}],
			"burst":["Picchiata","crosshairs","88b0ff",40.,0.,"Fa esplodere le crepe da lontano. Ogni crepa ti ridà 6 energia.","Le tre crepe sono accese.",{"energy":6.}]}],
		"arts":[art("Muta","Muta forma","paw","c8e87a",0.,3.,0.,"natura","Passi da Umano a Orso a Corvo. Con 30 Linfa il cambio ti cura di 14.","Orso quando ti attaccano, Corvo per colpire da lontano, Umano per curare.","nutre","cambia corpo"),
			art("Istinto","Istinto","leaf","9be070",0.,6.,0.,"natura","Umano: un germoglio che cura chi gli sta vicino. Orso: una zampata che blocca. Corvo: una raffica di piume lontano.","Dipende dal corpo che hai adesso.","nutre","usa l’istinto di questo corpo")],
		"growth":["Ogni cambio di forma ricarica l’Istinto","In ogni forma l’Istinto è più forte"],
		"strong":"Sa fare tutto, e passa da un ruolo all’altro in un attimo.","weak":"In ogni ruolo è un passo dietro allo specialista.",
		"bond":"Riempie il ruolo che manca al gruppo.",
		"specs":{
			"orso":{"name":"Orso antico","role":"Tank","icon":"paw","text":"Resta orso e diventa una montagna.","art":art("Ruggito","Ruggito antico","paw","d8a060",0.,14.,20.,"natura","Diventi Orso, un ruggito blocca chi ti circonda e ti copre con una pelle spessa.","Quando hai molti nemici addosso.","ferma","fermali tutti",5.5),"apex":"Da Orso recuperi 2 vita al secondo per ogni nemico vicino."},
			"tempesta":{"name":"Corvo della tempesta","role":"Distanza","icon":"feather","text":"Resta in volo dentro il suo temporale.","art":art("Ciclone","Occhio del ciclone","feather","a8c8ff",0.,15.,20.,"fulmine","Diventi Corvo. Per 8 secondi un temporale ti segue e folgora i nemici entro 7 metri.","Muovendoti in mezzo ai nemici sparsi.","nutre","chiama il temporale"),"apex":"Nel temporale ogni Istinto chiama un fulmine in più."},
			"radici":{"name":"Guardiano delle radici","role":"Supporto","icon":"tree","text":"Resta umano e fa crescere un bosco armato.","art":art("Bosco","Bosco vivo","forest","7ac860",0.,18.,30.,"natura","Un albero si alza e combatte 14 secondi, mentre le radici rallentano i nemici intorno.","Dove vuoi tenere la posizione.","nutre","fai crescere il bosco"),"apex":"L’albero cura i compagni a ogni colpo."}}}

func start(c):
	shape = 0
	c.a.shape("")

func become(c,n: int):
	shape = n
	for id in ["guard.orso","swift.corvo","might.orso"]:
		c.drop(id)
	if n==1:
		c.buff("guard.orso",INF,.3)
		c.buff("might.orso",INF,.1)
	elif n==2:
		c.buff("swift.corvo",INF,.22)
	c.fx("burst",c.a.me(),"natura",1.6)
	c.a.shape(["","bear","crow"][n])
	c.a.tell("Forma: "+SHAPES[n])

func act(c,slot,_k) -> bool:
	var more: float = 1.35 if c.level>=4 else 1.
	match slot:
		0:
			if c.spend(30.):
				c.heal(14.,"natura")
			become(c,(shape+1)%3)
			if c.level>=2:
				c.wait[1] = 0.
		1:
			match shape:
				0: c.zone("germoglio",c.a.me(),4.5,6.,1.,"natura",{"more":more})
				1:
					var keys: Array = c.cone(3.4,0.,1.5*more,"natura",1.)
					if keys.is_empty():
						return false
				2:
					var keys: Array = c.near(c.a.me(),13.).slice(0,3)
					if keys.is_empty():
						return false
					for f in keys:
						c.fx("bolt",c.a.me()+Vector3.UP,"natura",.5,c.a.at(f))
						c.hit(f,(1.7 if keys.size()==1 else 1.1)*more,"natura")
						if c.spec=="tempesta" and c.level>=5 and c.area("ciclone"):
							c.fx("column",c.a.at(f),"fulmine",.8)
							c.hit(f,.7,"fulmine")
			c.gain(15.)
		2:
			match c.spec:
				"orso":
					if shape!=1:
						become(c,1)
					c.blast(c.a.me(),6.,.8,"natura",1.4)
					c.ward(30.,9.)
				"tempesta":
					if shape!=2:
						become(c,2)
					c.zone("ciclone",c.a.me(),7.,8.,.8,"fulmine",{"follow":true})
				"radici":
					c.zone("radici",c.a.me(),5.,10.,1.2,"natura")
					c.summon("albero",{"look":"treant","left":14.,"hp":100.,"power":.6,"every":1.4,"speed":3.4,"reach":2.4,"tint":"8ac860","size":1.25,"guard":.25})
	return true

func strike(c,k,_heavy):
	c.gain(7.)
	if shape==1:
		c.hit(k,.35,"natura")
	elif shape==0:
		c.heal(1.5,"natura")

func pulse(c,z,keys):
	match z.id:
		"germoglio":
			for who in c.a.mates():
				if c.flat(c.a.mate_at(who)-z.pos).length()<=z.r:
					c.aid(who,3.6*z.more,"natura")
		"ciclone":
			if keys:
				var f: int = keys[c.roll(keys.size())-1]
				c.fx("column",c.a.at(f),"fulmine",.9)
				c.hit(f,.6,"fulmine")
		"radici":
			for f in keys:
				c.halt(f,.5)
				c.hit(f,.15,"natura")

func bite(c,m,_k):
	if m.id=="albero" and c.level>=5:
		c.aid_all(2.,9.,"natura")

func tick(c,dt):
	if c.spec=="orso" and c.level>=5 and shape==1:
		c.a.mend(c.a.self_id(),minf(6.,2.*c.near(c.a.me(),5.).size())*dt)
	c.a.reach(9.5 if shape==2 else 0.)

func stance(_c) -> int: return shape

func status(_c) -> String: return "Forma: "+SHAPES[shape]

func advise(c) -> int:
	if c.spec and c.ready(2) and c.fighting():
		return 2
	if c.ready(1):
		if shape==0 and c.a.mate_life(c.weakest(9.))<80. or shape==1 and c.ahead(3.3,0.) or shape==2:
			return 1
	var want: int = {"orso":1,"tempesta":2,"radici":0}.get(c.spec,1)
	return 0 if c.ready(0) and shape!=want and c.fighting() else -1
