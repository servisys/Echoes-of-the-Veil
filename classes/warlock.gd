extends "res://classes/base.gd"

# Borrowed power. Every spell is written down as a debt; the patron collects
# when it is full, unless somebody else has paid.
var gaze := 0
var watched := 0

func _init():
	page = {"id":"warlock","name":"Warlock","trunk":5,"group":"arcano","roles":["Magia","Danno nel tempo"],"hard":2,"tint":"8dff6a","icon":"script-text",
		"line":"Magie potenti, subito. Il conto arriva dopo.",
		"story":"Qualcosa sotto il lago accetta firme. Il Warlock ha firmato con il nome di un altro, e il creditore non è uno sciocco.",
		"pool":{"name":"Debito","icon":"script-text","tint":"8dff6a","max":100.,"debt":true,"text":"Sale con ogni magia. A 100 il patrono riscuote 22 vita. Ogni nemico ucciso ne cancella 45, ogni maledizione che ferisce ne cancella un po’."},
		"trait":{"name":"Il patto","text":"Le magie tornano in pochi secondi, ma ogni magia è un prestito. Uccidi prima che scada."},
		"gear":"Libri, bacchette e lame rituali, vesti","blow":{"reach":8.5,"tempo":.7,"power":1.2,"tag":"ombra"},
		"duel":{"role":"Caster","far":13.,"strength":1.02,"soak":1.,"ease":8.,"rhythm":2.2,"weapon":"script-text","how":"Colpisci a credito: ogni magia forte alza il Debito. Tienilo basso, o sarà il patrono a riscuotere.",
			"open":["Dardo oscuro","ghost","9dff8a",30.,1.1,"Si lancia da fermo in un secondo. Apre una crepa, fino a tre, e cancella 4 Debito.","Ha meno di tre crepe e la terra sotto di te è sicura.",{"gain":-4.}],
			"burst":["Riscossione","hand-coin","6dff6a",40.,0.,"Fa esplodere le crepe da lontano. Ogni crepa cancella 8 Debito e ti dà 2 vita.","Le tre crepe sono accese, meglio con il Debito alto.",{"gain":-8.,"mend":2.}]},
		"arts":[art("Maledici","Maledizione","eye","a0ff80",15.,2.,0.,"ombra","Marchi un nemico: per 9 secondi si consuma e ripaga il tuo Debito. Debito +8.","Su ogni nemico, prima di tutto il resto.","nutre","maledicilo"),
			art("Folgore","Folgore occulta","flash","c8ff9a",16.,2.6,0.,"ombra","Un colpo violento che ferisce di più i maledetti. Debito +24.","Finché il Debito è sotto 75.","colpo","è maledetto: colpisci")],
		"growth":["La Maledizione passa a un vicino quando il nemico muore","La Folgore contro i maledetti ti cura un poco"],
		"strong":"Magie quasi continue; più nemici maledetti, meno paga.","weak":"Contro un nemico solo e resistente il patrono riscuote spesso.",
		"bond":"I nemici maledetti cadono prima per tutti; il Chierico paga gli interessi.",
		"specs":{
			"abisso":{"name":"Patto dell’Abisso","role":"Controllo","icon":"waves","text":"Chiama ciò che dorme sotto il lago.","art":art("Tentacoli","Tentacoli","waves","5ad8c8",15.,13.,0.,"vuoto","Per 6 secondi tentacoli afferrano chi è nel cerchio, lo trascinano al centro e lo colpiscono. Debito +20.","Su un gruppo, o su chi non deve muoversi.","spende","trattienilo"),"apex":"Quando il patrono riscuote, manda anche i tentacoli sui tuoi nemici."},
			"demone":{"name":"Patto del Demone","role":"Compagno","icon":"bat","text":"Un famiglio combatte per lui e può pagare al posto suo.","art":art("Famiglio","Famiglio","bat","ff7a5a",0.,8.,0.,"fuoco","Evochi un famiglio che lancia fuoco. Premi ancora per sacrificarlo: esplode e cancella 60 Debito.","All’inizio; poi sacrificalo quando il Debito passa 75.","nutre","chiama il famiglio"),"apex":"Il famiglio attacca al doppio della velocità quando il Debito supera 50."},
			"occhio":{"name":"Patto dell’Occhio","role":"Danno costante","icon":"eye","text":"Fissa un nemico finché non resta niente.","art":art("Sguardo","Sguardo","eye","ffe05a",16.,10.,0.,"arcano","Per 3 secondi un raggio segue il bersaglio e cresce a ogni istante. Se ti muovi si spezza. Debito +20.","Quando sei al sicuro e puoi stare fermo.","colpo","resta fermo e guardalo"),"apex":"Chi è stato guardato subisce un quinto di danni in più da tutti per 6 secondi."}}}

func owe(c,n: float):
	c.gain(n)

func act(c,slot,k) -> bool:
	match slot:
		0:
			c.dot(k,"maledetto",.24,9,1.,"ombra")
			c.mark(k,"maledetto",1.,1.,9.5)
			owe(c,8.)
		1:
			c.fx("bolt",c.a.me()+Vector3.UP,"ombra",1.,c.a.at(k))
			var cursed: bool = c.marked(k,"maledetto")>0.
			c.hit(k,1.55 if cursed else 1.15,"ombra")
			if cursed and c.level>=4:
				c.heal(3.)
			owe(c,24.)
		2:
			match c.spec:
				"abisso":
					tentacles(c,c.a.at(k))
					owe(c,20.)
				"demone":
					var imp: Array = c.company("famiglio")
					if imp:
						var at: Vector3 = imp[0].pos
						c.part(imp[0])
						c.blast(at,4.5,2.1,"fuoco",.4)
						c.gain(-60.)
						return true
					c.summon("famiglio",{"look":"imp","left":30.,"hp":35.,"reach":9.,"power":.45,"every":1.2,"tag":"fuoco","tint":"ff7a5a","size":.55})
					c.again(2,30.)
				"occhio":
					gaze = 6
					watched = k
					beam(c)
					owe(c,20.)
	return true

func tentacles(c,at: Vector3):
	c.zone("tentacoli",at,4.,6.,1.,"vuoto")

func beam(c):
	if gaze<=0 or not c.alive(watched) or c.flat(c.a.at(watched)-c.a.me()).length()>20.:
		return
	if gaze<6 and c.still<.2:
		c.a.tell("Lo Sguardo si spezza")
		gaze = 0
		return
	c.fx("beam",c.a.me()+Vector3.UP,"arcano",.5,c.a.at(watched)+Vector3.UP)
	c.hit(watched,.4+.17*(6-gaze),"arcano")
	gaze -= 1
	if gaze>0:
		c.later(.5,func(): beam(c))
	elif c.level>=5:
		c.mark(watched,"esposto",20.,20.,6.)

func used(c,_slot,k):
	if c.pool<99.5:
		return
	c.drain()
	c.a.tell("Il patrono riscuote")
	c.fx("burst",c.a.me(),"ombra",1.8)
	c.pay(22.)
	if c.spec=="abisso" and c.level>=5:
		tentacles(c,c.a.at(k) if c.alive(k) else c.a.me())

func wounded(c,_k,_n,_tag):
	if c.by=="maledetto":
		c.gain(-5.)

func pulse(c,z,keys):
	if z.id=="tentacoli":
		for f in keys:
			c.pull(f,z.pos,1.6)
			c.hit(f,.42,"vuoto",.5)

func bite(c,m,_k):
	if m.id=="famiglio" and c.level>=5 and c.pool>50.:
		m.wait *= .5

func slew(c,k,at):
	c.gain(-45.)
	if c.level>=2 and c.marked(k,"maledetto"):
		for f in c.near(at,9.):
			if f!=k and not c.marked(f,"maledetto"):
				c.dot(f,"maledetto",.24,7,1.,"ombra")
				c.mark(f,"maledetto",1.,1.,7.5)
				return

func tick(c,dt):
	if not c.fighting():
		c.gain(-8.*dt)

func status(c) -> String: return "Il patrono si avvicina" if c.pool>=75. else ""

func advise(c) -> int:
	var k: int = c.a.chosen()
	if c.spec=="demone" and c.ready(2) and (c.company("famiglio").is_empty() or c.pool>75.):
		return 2
	if c.ready(0) and k and not c.marked(k,"maledetto"):
		return 0
	if c.spec in ["abisso","occhio"] and c.ready(2) and c.pool<75.:
		return 2
	return 1 if c.ready(1) and c.pool<76. else -1
