extends "res://classes/base.gd"

func _init():
	page = {"id":"silenzio","name":"Cantore del Silenzio","icon":"bell","tint":"d8d8e8",
		"line":"Conosce la nota che mancava alle campane: quella che le fa tacere.",
		"whisper":"Nel Chiostro sommerso tre voci cantano. La quarta non si sente, ed è la più importante.",
		"art":art("Silenzio","Silenzio","bell","e8e8ff",0.,20.,0.,"anima","Per 6 secondi, entro 7 metri, nessun nemico riesce a preparare un colpo: chi ci prova viene interrotto e ferito.","Quando i nemici stanno per colpire tutti insieme.","ferma","togli loro la voce",6.5),
		"gift":"Chi viene interrotto o tenuto fermo subisce il 18% in più.","price":"Contro chi è libero di agire colpisci l’8% in meno.",
		"needs":[["fact","cloister"],["any",["lore","sogno",2],["lore","sacra",2]],["level",4]],
		"rite":{"place":"chiostro","foe":"mourner","name":"La Quarta Voce","life":640,"harm":20,"text":"Al centro della riva, dove nessuna campana arriva, una prefica apre la bocca. Il mondo smette di fare rumore."}}

func act(c,_slot,_k) -> bool:
	c.zone("silenzio",c.a.me(),7.,6.,.25,"anima")
	return true

func pulse(c,z,keys):
	if z.id=="silenzio":
		for f in keys:
			if c.interrupt(f):
				c.hit(f,.7,"anima",.8)

func tune(c,k,m,_tag) -> float: return m*(1.18 if c.a.stuck(k) or c.within("silenzio",c.a.at(k)) else .92)

func advise(c) -> int: return 3 if c.a.menaced() else -1
