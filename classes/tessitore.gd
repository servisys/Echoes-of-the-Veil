extends "res://classes/base.gd"

# Souls of three kinds, and an order: the first one woven decides the shape,
# the others what it carries.
const KINDS := {"ira":["Ira","ff6a4a","fuoco"],"quiete":["Quiete","8ab8ff","gelo"],"fame":["Fame","8ae07a","morte"]}
var souls := []
var case_ := []
var ghost := ""
var blows := 0

func _init():
	page = {"id":"tessitore","name":"Tessitore di Anime","trunk":5,"group":"morte","roles":["Magia","Evocatore"],"hard":3,"tint":"9ad0ff","icon":"creation",
		"line":"Raccoglie anime e le intreccia: l’ordine cambia l’incantesimo.",
		"story":"Dove gli altri vedono il Velo strappato, il Tessitore vede fili sciolti. Ne tira uno, e all’altro capo c’è sempre qualcuno.",
		"pool":{"name":"Anime","icon":"creation","tint":"9ad0ff","max":3.,"pips":true,"text":"Fino a 3: Ira da chi sta attaccando, Quiete da chi è bloccato, Fame da tutti gli altri. Ogni quattro colpi ne strappi una."},
		"trait":{"name":"Intreccio","text":"La prima anima decide la forma: Ira esplode, Quiete protegge e blocca, Fame divora. Le altre aggiungono forza e il loro effetto."},
		"gear":"Bastoni e lanterne, vesti","blow":{"reach":8.5,"tempo":.7,"power":1.25,"tag":"anima"},
		"duel":{"role":"Caster","far":13.,"strength":1.,"soak":1.,"ease":8.5,"rhythm":2.2,"weapon":"gesture-tap","how":"Raccogli anime diverse secondo quello che il nemico sta facendo, e le intrecci nell’ordine che scegli.",
			"open":["Lamento","ghost","9ad0ff",30.,1.,"Si lancia da fermo in un secondo. Apre una crepa, fino a tre. Se il nemico è fermo ne apre due.","Ha meno di tre crepe e la terra sotto di te è sicura.",{"still":2}],
			"burst":["Dissolvenza","circle-double","c8e8ff",40.,0.,"Fa esplodere le crepe da lontano. Ogni crepa ti dà 7 energia per l’Intreccio.","Le tre crepe sono accese.",{"energy":7.}]},
		"arts":[art("Strappo","Strappo","link-variant","b8e0ff",12.,4.,0.,"anima","Strappi un’anima al nemico. Quale, dipende da cosa sta facendo.","Mentre attacca per l’Ira, mentre è bloccato per la Quiete.","colpo","strappagli un’anima"),
			art("Intreccio","Intreccio","creation","d8ecff",15.,3.,1.,"anima","Intrecci tutte le anime raccolte. La prima decide la forma.","Con 3 anime nell’ordine che vuoi.","spende","intreccia le anime")],
		"growth":["Lo Strappo prende due anime da chi è sotto metà vita","Tre anime diverse insieme: l’Intreccio colpisce due volte"],
		"strong":"Si adatta a ogni scontro; potente quando pianifica.","weak":"Lento a partire; sbaglia chi preme a caso.",
		"bond":"Chi blocca i nemici gli dà Quiete, chi li fa infuriare gli dà Ira.",
		"specs":{
			"collezionista":{"name":"Collezionista","role":"Preparazione","icon":"treasure-chest","text":"Mette da parte anime e le usa quando servono.","art":art("Teca","Teca","treasure-chest","ffe0a0",0.,5.,0.,"anima","Chiudi le anime che porti in una teca e riprendi quelle che c’erano dentro.","Con 3 anime già pronte: raccogline altre 3.","nutre","metti da parte le anime"),"apex":"Puoi portarne 5; dalla quarta in poi l’Intreccio vale di più."},
			"posseduto":{"name":"Posseduto","role":"Mischia magica","icon":"ghost","text":"Lascia entrare l’anima e combatte con lei.","art":art("Possesso","Possessione","ghost","ff9ad8",0.,11.,1.,"anima","Consumi la prima anima e per 9 secondi diventi lei: Ira forza e rapidità, Quiete difesa, Fame vita dai colpi.","Scegli l’anima giusta per il momento.","nutre","diventa l’anima che porti"),"apex":"Quando la possessione finisce, l’anima esce e colpisce tutti intorno."},
			"echi":{"name":"Evocatore degli Echi","role":"Evocatore","icon":"account-group","text":"Fa combattere gli spiriti al posto suo.","art":art("Echi","Coro degli echi","account-group","a8fff0",0.,12.,1.,"anima","Ogni anima raccolta diventa uno spirito per 12 secondi, con i modi della sua specie.","Con 3 anime.","nutre","libera gli spiriti"),"apex":"Quando uno spirito svanisce la sua anima torna a te."}}}

func start(_c):
	souls = []
	ghost = ""

func top(c) -> int: return 5 if c.spec=="collezionista" and c.level>=5 else 3

func take(c,kind: String):
	if souls.size()>=top(c):
		souls.pop_front()
	souls.append(kind)
	c.cap = float(top(c))
	c.pool = float(souls.size())
	c.deed("anime",1.)

func kind_of(c,k) -> String:
	return "ira" if c.a.casting(k) else ("quiete" if c.a.stuck(k) else "fame")

func act(c,slot,k) -> bool:
	match slot:
		0:
			c.fx("beam",c.a.at(k)+Vector3.UP,"anima",.4,c.a.me()+Vector3.UP)
			for i in 2 if c.level>=2 and c.a.share(k)<.5 else 1:
				take(c,kind_of(c,k))
			c.hit(k,.9,"anima")
		1:
			weave(c,k)
			if c.level>=4 and souls.size()>=3 and "ira" in souls and "fame" in souls and "quiete" in souls:
				var again := souls.duplicate()
				c.later(.6,func():
					if c.alive(k):
						souls = again
						weave(c,k,.6)
						souls = [])
			souls = []
			c.pool = 1.
		2:
			match c.spec:
				"collezionista":
					if souls.is_empty() and case_.is_empty():
						return false
					var out := case_
					case_ = souls
					souls = out
					c.cap = float(top(c))
					c.pool = float(souls.size())
					c.fx("ring",c.a.me(),"anima",1.6)
				"posseduto":
					ghost = souls.pop_front()
					match ghost:
						"ira":
							c.buff("might.anima",9.,.3)
							c.buff("haste.anima",9.,.3)
						"quiete":
							c.buff("guard.anima",9.,.35)
							c.ward(20.,9.)
						"fame": c.buff("fame",9.)
					c.buff("posseduto",9.)
					c.a.tell("Possessione • "+KINDS[ghost][0])
				"echi":
					for s in souls:
						var plan := {"look":"spirit","left":12.,"hp":35.,"tag":"anima","tint":KINDS[s][1],"soul":s,"power":.42}
						plan.merge({"ira":{"power":.6,"every":1.},"quiete":{"guard":.3,"hp":70.},"fame":{"reach":8.,"every":1.3}}[s],true)
						c.summon("eco",plan)
					souls = []
					c.pool = 1.
	return true

func weave(c,k,part:=1.):
	if souls.is_empty():
		return
	var n: int = souls.size()
	var m: float = part*(1.+.45*(n-1)+(.2*(n-3) if n>3 else 0.))
	var rest: Array = souls.slice(1)
	var at: Vector3 = c.a.at(k)
	match souls[0]:
		"ira": c.blast(at,3.6,1.25*m,"fuoco")
		"quiete":
			c.ward(14.*m,9.)
			for f in c.near(at,4.5):
				c.halt(f,1.5)
				c.hit(f,.75*m,"gelo")
		"fame":
			c.fx("beam",at+Vector3.UP,"morte",.6,c.a.me()+Vector3.UP)
			c.hit(k,1.15*m,"morte")
			c.heal(9.*m)
	for s in rest:
		match s:
			"ira": c.dot(k,"ira",.18,4,.8,"fuoco")
			"quiete": c.ward(6.)
			"fame": c.heal(4.)

func strike(c,k,_heavy):
	blows += 1
	if blows>=4:
		blows = 0
		take(c,kind_of(c,k))
	if c.has("fame"):
		c.heal(5.)

func slew(c,_k,_at): take(c,"fame")

func parted(c,m):
	if m.id=="eco" and c.level>=5 and m.left<=0.:
		take(c,m.soul)

func tick(c,_dt):
	c.pool = float(souls.size())
	if ghost and not c.has("posseduto"):
		if c.level>=5:
			c.blast(c.a.me(),4.5,1.3,KINDS[ghost][2],.5)
		ghost = ""

func status(_c) -> String:
	return " · ".join(souls.map(func(s): return KINDS[s][0]))+("   Teca %d"%case_.size() if case_ else "")

func advise(c) -> int:
	if c.spec=="posseduto" and c.ready(2) and souls and not c.has("posseduto") and c.fighting():
		return 2
	if c.spec=="echi" and c.ready(2) and souls.size()>=3:
		return 2
	if c.spec=="collezionista" and c.ready(2) and souls.size()>=3 and case_.size()<3:
		return 2
	if c.ready(1) and souls.size()>=3:
		return 1
	return 0 if c.ready(0) else -1
