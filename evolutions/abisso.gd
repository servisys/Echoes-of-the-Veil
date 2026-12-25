extends "res://classes/base.gd"

func _init():
	page = {"id":"abisso","name":"Cavaliere dell’Abisso","icon":"waves","tint":"5ad0c8",
		"line":"È sceso dove il mare non ha più acqua, e la marea è risalita con lui.",
		"whisper":"In fondo al mare senza acqua c’è una nave che non è affondata del tutto. Chi ne ha deciso la sorte sente ancora la marea.",
		"art":art("Marea","Marea nera","waves","6ae0d8",0.,20.,0.,"vuoto","Per 7 secondi un’acqua scura ti circonda: trascina i nemici verso di te e li schiaccia. Ognuno che trattiene ti rende più duro.","In mezzo a molti nemici.","nutre","chiama la marea"),
		"gift":"Un decimo dei danni che infliggi diventa scudo.","price":"L’armatura d’acqua pesa: ti muovi un decimo più piano.",
		"needs":[["fact","sea"],["lore","abisso",2],["deed","riparo",250],["level",5]],
		"rite":{"place":"riva","foe":"boatswain","name":"La Sentinella annegata","life":1000,"harm":22,"text":"Dal guado sale acqua che non dovrebbe esserci. Qualcuno in armatura ne esce, e porge la mano per trascinarti giù."}}

func act(c,_slot,_k) -> bool:
	c.zone("marea",c.a.me(),6.,7.,.8,"vuoto",{"follow":true})
	return true

func pulse(c,z,keys):
	if z.id!="marea":
		return
	for f in keys:
		c.pull(f,c.a.me(),1.4)
		c.hit(f,.34,"vuoto")
	if keys:
		c.buff("guard.marea",1.2,minf(.35,.09*keys.size()))

func wounded(c,_k,n,_tag):
	c.shield = minf(c.SHIELD*.7,c.shield+n*.1) if c.shield<c.SHIELD*.7 else c.shield
	c.shield_left = maxf(c.shield_left,6.)

func tick(c,_dt): c.buff("swift.marea",.3,-.1)

func advise(c) -> int: return 3 if c.near(c.a.me(),6.) else -1
