extends "res://classes/base.gd"

func _init():
	page = {"id":"ascendente","name":"Emomante Ascendente","icon":"heart","tint":"ff4a6a",
		"line":"Il sangue non è più il prezzo. È diventato la strada.",
		"whisper":"Dicono che il calice dei vampiri si possa rifiutare, bere, o capire. Pochi hanno provato la terza.",
		"art":art("Inverti","Inversione","sync","ff6a80",0.,18.,0.,"sangue","Scambi la vita con la risorsa: se ne hai poca di una e molta dell’altra, il conto si ribalta. Lo scarto ferisce chi ti sta vicino.","Quando hai poca vita e molta risorsa.","spende","scambia vita e risorsa"),
		"gift":"Le cure in eccesso diventano risorsa. Sotto il 40% di vita colpisci un quinto più forte.","price":"Ogni abilità di classe costa 2 vita.",
		"needs":[["lore","sangue",3],["deed","sacrificio",200],["any",["known",1],["fact","king"]],["level",5]],
		"rite":{"place":"cripta","foe":"thief","name":"La Vena aperta","life":900,"harm":24,"text":"Il pavimento dell’abbazia è bagnato, e il battito che senti non è il tuo. Non ancora."}}

func act(c,_slot,_k) -> bool:
	var life: float = c.a.life()/100.
	var pool: float = c.pool/c.cap
	var gap := absf(life-pool)
	if pool>life:
		c.a.mend(c.a.self_id(),(pool-life)*100.*.8)
	else:
		c.pay((life-pool)*45.)
	if c.vocation not in ["tessitore","burattinaio","monaco","bardo"]:
		c.pool = life*c.cap
	c.blast(c.a.me(),5.,.9+2.4*gap,"sangue",.4)
	return true

func mended(c,_n,over):
	if over>0. and c.vocation not in ["tessitore","burattinaio","monaco","bardo"]:
		c.gain(over*.5*c.cap/100.)

func tune(c,_k,m,_tag) -> float: return m*(1.2 if c.a.life()<40. else 1.)

func used(c,slot,_k):
	if slot<3 and c.a.life()>12.:
		c.pay(2.)

func advise(c) -> int: return 3 if c.a.life()<45. and c.pool/c.cap>.6 or c.a.life()>85. and c.pool/c.cap<.2 and c.near(c.a.me(),5.) else -1
