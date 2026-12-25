extends "res://classes/base.gd"

func _init():
	page = {"id":"spezza","name":"Spezzagiuramenti","icon":"handshake","tint":"ff9a5a",
		"line":"Una promessa tradita ha un peso. Ha imparato a colpire con quello.",
		"whisper":"Le tre compagnie chiedono di giurare. Prima o poi qualcuno chiederà di scegliere, e un giuramento cadrà.",
		"art":art("Spezza","Spezzare il giuramento","sword-cross","ffb070",4.,13.,0.,"ferro","Rompi tutto ciò che ti sostiene: ogni dono, scudo o segno attivo diventa danno in un colpo solo.","Quando hai molti effetti addosso, un attimo prima che finiscano.","spende","spezza ciò che ti sostiene"),
		"gift":"Ogni effetto spezzato avvicina di 1 secondo le abilità di classe.","price":"Gli scudi su di te non superano mai 25.",
		"needs":[["fact","oath"],["lore","marziale",2],["level",4]],
		"rite":{"place":"mira","foe":"captain","name":"Chi ha creduto in te","life":820,"harm":22,"text":"Sulla strada di Mira ti aspetta un capitano. Porta il giuramento che gli avevi fatto, scritto e firmato."}}

const OWN := ["might","guard","haste","swift","regen"]

func act(c,_slot,k) -> bool:
	var n := 0
	for id in c.buffs.keys():
		if id.get_slice(".",0) in OWN and c.buffs[id].value>0. and c.buffs[id].left<100.:
			c.drop(id)
			n += 1
	var held: float = c.shield
	c.shield = 0.
	for id in c.marks.get(k,{}).keys():
		c.unmark(k,id)
		n += 1
	c.leap(k)
	c.fx("shatter",c.a.at(k),"fuoco",1.8)
	c.hit(k,1.3+.5*mini(6,n)+held*.03,"ferro",.6)
	for i in 3:
		c.hasten(i,float(n))
	return true

func tick(c,_dt): c.shield = minf(25.,c.shield)

func advise(c) -> int: return 3 if c.a.chosen() and c.buffs.size()+c.marks.get(c.a.chosen(),{}).size()>=2 else -1
