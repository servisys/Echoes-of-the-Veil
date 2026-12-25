extends "res://classes/base.gd"

# Care given becomes faith, also the part that was not needed, and faith
# becomes judgement.
var remembered := 0.

func _init():
	page = {"id":"chierico","name":"Chierico","trunk":4,"group":"natura","roles":["Guaritore","Supporto"],"hard":1,"tint":"ffe08a","icon":"cross-celtic",
		"line":"Ogni cura diventa fede, e la fede diventa giudizio.",
		"story":"A Valbruma si crede che chi cura un vivo tolga un nome al re. Il Chierico tiene il conto, e il conto è lungo.",
		"pool":{"name":"Fede","icon":"cross-celtic","tint":"ffe08a","max":100.,"text":"Cresce con ogni cura, anche quella in eccesso."},
		"trait":{"name":"Giudizio pieno","text":"Con la Fede piena il prossimo Giudizio colpisce una seconda volta e cura i compagni."},
		"gear":"Mazze e bastoni, vesti e maglie","blow":{"reach":2.8,"tempo":.4,"power":1.,"tag":"luce"},
		"duel":{"role":"Healer","far":12.,"strength":.75,"soak":.9,"ease":8.5,"rhythm":2.1,"weapon":"hammer","how":"Con te combatte Oreste, lo scudiero. Lui tiene i nemici su di sé, tu lo tieni in vita. Se cade, vengono da te.",
			"open":["Raggio","star-four-points","ffe08a",30.,1.1,"Si lancia da fermo in un secondo. Apre una crepa, fino a tre, e ridà 3 vita a Oreste.","Ha meno di tre crepe e la terra sotto di te è sicura.",{"mate":3.}],
			"burst":["Alba","candelabra","ffd45a",40.,0.,"Fa esplodere le crepe da lontano. Ogni crepa ridà 7 vita a te e a Oreste.","Le tre crepe sono accese.",{"mend":7.,"mate":7.}]},
		"arts":[art("Grazia","Grazia","heart-plus","ffe08a",0.,12.,0.,"luce","Una luce restituisce 32 vita a chi ne ha più bisogno, anche in combattimento.","Quando qualcuno è sotto metà vita."),
			art("Giudizio","Giudizio","white-balance-sunny","ffd45a",15.,10.,0.,"luce","Una colonna di luce cade sul nemico fino a 15 metri e lo stordisce.","Con la Fede piena, o per fermare un canto.")],
		"growth":["Grazia lascia 4 secondi di guarigione","Giudizio riduce i danni del nemico colpito"],
		"strong":"Tiene in piedi chiunque; da solo dura quanto vuole.","weak":"Danni bassi senza Fede.",
		"bond":"Rende quasi immortali Guerriero e Barbaro; chi paga con la vita (Emomante, Warlock) ha bisogno di lui.",
		"specs":{
			"guaritore":{"name":"Guaritore","role":"Guaritore","icon":"heart-plus","text":"Traccia un cerchio e nessuno lì dentro cade.","art":art("Cerchio","Cerchio di grazia","circle-double","fff0b0",0.,14.,0.,"luce","Per 8 secondi chi è nel cerchio recupera 5 vita al secondo. La cura in eccesso diventa scudo.","Prima che la vita scenda, non dopo.","salva","cura chi è nel cerchio"),"apex":"Chi è nel cerchio subisce un quinto di danni in meno."},
			"esorcista":{"name":"Esorcista","role":"Danno sacro","icon":"candelabra","text":"Caccia ciò che non dovrebbe camminare.","art":art("Esilio","Esilio","candelabra","ffffff",13.,9.,0.,"luce","Spingi un nemico fuori dal mondo per un istante: fermo, e quando torna prende tutta la tua Fede.","Con la Fede sopra metà.","ferma","mandalo fuori dal mondo",13.),"apex":"Un nemico ucciso dall’Esilio ricarica Giudizio e scoppia in luce."},
			"oracolo":{"name":"Oracolo","role":"Prevenzione","icon":"star-crescent","text":"Vede il colpo prima che arrivi.","art":art("Presagio","Presagio","star-crescent","c8d8ff",0.,18.,0.,"anima","Per 6 secondi, se la tua vita crolla torni a com’eri adesso. Se non serve, diventa Fede e scudo.","Prima di uno scontro duro, quando sei sano.","regge","ricorda la vita che hai adesso"),"apex":"Il Presagio protegge anche i compagni con uno scudo."}}}

func act(c,slot,k) -> bool:
	match slot:
		0:
			var who: int = c.weakest(14.)
			c.fx("column",c.a.mate_at(who),"luce",.9)
			c.aid(who,32.,"luce")
		1:
			c.fx("column",c.a.at(k),"luce",1.5)
			c.hit(k,1.9,"luce",1.4)
		2:
			match c.spec:
				"guaritore": c.zone("grazia",c.a.me(),6.,8.,1.,"luce")
				"esorcista":
					c.fx("column",c.a.at(k),"luce",1.2)
					c.halt(k,1.8)
					var faith: float = c.drain()
					c.later(1.2,func():
						c.mark(k,"esilio",1.,1.,.5)
						c.hit(k,1.3+faith*.017,"luce"))
				"oracolo":
					remembered = c.a.life()
					c.buff("presagio",6.)
					if c.level>=5:
						c.ward_all(14.,8.,8.)
					c.later(6.05,func():
						if remembered>0.:
							remembered = 0.
							c.gain(45.)
							c.ward(18.))
	return true

func used(c,slot,k):
	if slot==0 and c.level>=2:
		c.buff("regen.grazia",4.,3.)
	elif slot==1:
		if c.level>=4 and c.alive(k):
			c.mark(k,"fiacco",1.,1.,5.)
		if c.pool>=c.cap-.5:
			c.drain()
			c.later(.45,func(): c.hit(k,1.5,"luce",.5))
			c.aid_all(12.,9.,"luce")

func mended(c,n,over): c.gain(n*1.1+over*.6)

func strike(c,_k,_heavy): c.gain(3.)

func suffer(c,k,n) -> float:
	if c.marked(k,"fiacco"):
		n *= .75
	if remembered>0. and c.a.life()-n<30.:
		var back: float = remembered
		remembered = 0.
		c.drop("presagio")
		c.a.tell("Presagio • Era già successo")
		c.fx("ring",c.a.me(),"anima",3.)
		c.heal(maxf(0.,back-c.a.life()))
		return 0.
	return n

func pulse(c,z,_keys):
	if z.id!="grazia":
		return
	for who in c.a.mates():
		if c.flat(c.a.mate_at(who)-z.pos).length()<=z.r:
			var over: float = c.aid(who,5.,"luce")
			if over>0.:
				c.a.shelter(who,over*.6,5.)
			if c.level>=5:
				c.a.bless(who,"guard.grazia",1.3,.2)

func slew(c,k,at):
	if c.spec=="esorcista" and c.level>=5 and c.marked(k,"esilio"):
		c.hasten(1,99.)
		c.blast(at,4.,1.,"luce")

func status(c) -> String: return "Giudizio pieno" if c.pool>=c.cap-.5 else ("Presagio attivo" if c.has("presagio") else "")

func advise(c) -> int:
	var worst: float = c.a.mate_life(c.weakest(14.))
	if c.ready(0) and worst<62.:
		return 0
	if c.spec=="guaritore" and c.ready(2) and worst<82.:
		return 2
	if c.spec=="esorcista" and c.ready(2) and c.pool>=55.:
		return 2
	if c.spec=="oracolo" and c.ready(2) and c.fighting() and c.a.life()>55.:
		return 2
	return 1 if c.ready(1) else -1
