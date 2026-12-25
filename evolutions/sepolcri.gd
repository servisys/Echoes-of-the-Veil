extends "res://classes/base.gd"

func _init():
	page = {"id":"sepolcri","name":"Re dei Sepolcri","icon":"crown","tint":"c8f0b0",
		"line":"Il re senza nome ha lasciato un trono. I morti hanno già scelto chi ci siederà.",
		"whisper":"Sotto l’abbazia c’è una corte che aspetta. Ha avuto tre re, e li hai incontrati.",
		"art":art("Corte","La corte si alza","crown","d8ffc0",0.,24.,0.,"morte","Ogni nemico caduto negli ultimi scontri (fino a 5) si alza come guardia del re per 14 secondi. Almeno uno risponde sempre.","Dopo alcune vittorie, contro un avversario forte.","nutre","chiama la corte"),
		"gift":"Ogni alleato evocato ti protegge del 5%.","price":"Un re senza corte: se combatti da solo colpisci il 10% in meno.",
		"needs":[["fact","depths"],["lore","morte",2],["deed","evocazioni",40],["level",5]],
		"rite":{"place":"cripta","foe":"herald","name":"Il Reggente","life":1150,"harm":24,"text":"La corte è in piedi. Uno solo resta seduto: il Reggente, che non ha intenzione di restituire la corona."}}

var graves := 0

func act(c,_slot,_k) -> bool:
	for i in clampi(graves,1,5):
		c.summon("guardia",{"look":"knight","left":14.,"hp":55.,"power":.34,"every":1.3,"speed":5.4,"tag":"morte","tint":"c8f0b0"})
	graves = 0
	return true

func slew(_c,_k,_at): graves = mini(5,graves+1)

func tick(c,_dt):
	if c.minions:
		c.buff("guard.corte",.3,minf(.25,.05*c.minions.size()))

func tune(c,_k,m,_tag) -> float: return m*(.9 if c.minions.is_empty() else 1.)

func advise(c) -> int: return 3 if c.fighting() and (graves>=2 or c.a.chosen() and c.a.boss(c.a.chosen())) else -1
