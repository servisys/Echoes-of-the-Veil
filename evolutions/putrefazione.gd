extends "res://classes/base.gd"

func _init():
	page = {"id":"putrefazione","name":"Druido della Putrefazione","icon":"mushroom","tint":"a8c84a",
		"line":"Il bosco morto è ancora un bosco. Qualcuno deve pur prendersene cura.",
		"whisper":"La Selva marcisce, ma non muore. Sull’isola un maestro chiamava questo «la seconda primavera».",
		"art":art("Fioritura","Fioritura marcia","mushroom","c0e05a",0.,16.,0.,"natura","Tutte le ferite che si consumano nel tempo si copiano su ogni nemico entro 7 metri, e dal suolo escono spore per 6 secondi.","Quando un nemico ha addosso più ferite e gli altri nessuna.","nutre","spargi le ferite"),
		"gift":"Chi si consuma per una tua ferita ti colpisce un sesto più piano.","price":"Tutte le cure, date e ricevute, valgono il 15% in meno.",
		"needs":[["any",["master",3],["lore","selvatica",2]],["deed","natura",1500],["level",4]],
		"rite":{"place":"selva","foe":"statue","name":"La Radice nera","life":800,"harm":20,"text":"Un tronco caduto respira. Quando ti avvicini si alza, e ha il viso di qualcuno che il bosco non ha digerito."}}

func act(c,_slot,_k) -> bool:
	var close: Array = c.near(c.a.me(),7.)
	if close.is_empty():
		return false
	var seen := {}
	for d in c.dots:
		if not seen.has(d.id):
			seen[d.id] = d.duplicate()
	for f in close:
		for id in seen:
			if not c.festering(f,id):
				c.dot(f,id,seen[id].m,maxi(3,seen[id].times),seen[id].every,seen[id].tag)
	c.zone("spore",c.a.me(),7.,6.,1.,"natura")
	return true

func pulse(c,z,keys):
	if z.id=="spore":
		for f in keys:
			c.hit(f,.3,"natura")
			c.dot(f,"spore",.12,3,1.,"natura")

func suffer(c,k,n) -> float: return n*(.84 if c.festering(k) else 1.)

func care(_c,n,_tag) -> float: return n*.85

func advise(c) -> int: return 3 if c.near(c.a.me(),6.5) else -1
