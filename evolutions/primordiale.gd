extends "res://classes/base.gd"

func _init():
	page = {"id":"primordiale","name":"Predatore Primordiale","icon":"paw","tint":"ff9a4a",
		"line":"Prima dei lupi e degli uomini c’era qualcosa che era entrambe le cose. È tornato.",
		"whisper":"La maledizione del lupo ha una forma. Chi la doma invece di subirla ne trova un’altra, più antica.",
		"art":art("Primordio","Forma primordiale","paw","ffb060",0.,26.,0.,"natura","Per 9 secondi sei la bestia di prima: più forte, più duro, più rapido, e ogni colpo dilania tutti davanti a te. Ogni vittima la allunga di 2 secondi.","Quando i nemici sono molti e vicini.","nutre","libera la bestia"),
		"gift":"Le ferite che sanguinano ti attirano: +12% contro chi si consuma.","price":"Quando la forma finisce, per 6 secondi sei esausto: subisci un quinto di danni in più.",
		"needs":[["curse",2],["lore","selvatica",3],["deed","vittorie",40],["level",5]],
		"rite":{"place":"selva","foe":"digger","name":"L’Antenato","life":1100,"harm":26,"text":"Nella radura c’è un’orma grande come un letto. È ancora calda. Dietro di te, qualcosa annusa."}}

var on := false

func start(c):
	on = false
	c.a.shape("")

func act(c,_slot,_k) -> bool:
	on = true
	c.buff("primordio",9.)
	c.buff("might.primordio",9.,.3)
	c.buff("guard.primordio",9.,.2)
	c.buff("swift.primordio",9.,.2)
	c.a.reach(3.4)
	c.a.shape("beast")
	c.blast(c.a.me(),6.,.8,"natura",.8)
	return true

func strike(c,_k,_heavy):
	if on:
		c.cone(3.8,.1,.55,"natura")

func slew(c,_k,_at):
	if on:
		for id in ["primordio","might.primordio","guard.primordio","swift.primordio"]:
			c.buffs[id].left += 2.

func tune(c,k,m,_tag) -> float: return m*(1.12 if c.festering(k) else 1.)

func tick(c,_dt):
	if on and not c.has("primordio"):
		on = false
		c.a.reach(0.)
		c.a.shape("")
		c.buff("frail",6.,.2)

func advise(c) -> int: return 3 if c.near(c.a.me(),5.) else -1
