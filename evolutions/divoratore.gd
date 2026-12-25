extends "res://classes/base.gd"

func _init():
	page = {"id":"divoratore","name":"Divoratore","icon":"bottle-tonic-plus","tint":"ff7a4a",
		"line":"Ha capito cosa cercano gli Svuotati, e ha cominciato a prenderlo a loro.",
		"whisper":"Gli Svuotati hanno fame di ciò che hanno perso. Dopo averne visti cadere abbastanza, viene fame anche a te.",
		"art":art("Divora","Divorare","skull","ff8a5a",3.6,12.,0.,"morte","Un nemico comune sotto un terzo di vita viene divorato: 25 vita e un’Essenza. Gli altri perdono un gran morso.","Su un nemico quasi finito, per nutrirti.","spende","divoralo"),
		"gift":"Ogni Essenza alza i danni dell’8% per 25 secondi, fino a 4.","price":"Fame: in lotta da 20 secondi senza divorare perdi 1 vita al secondo.",
		"needs":[["deed","vittorie",60],["lore","morte",2],["level",5]],
		"rite":{"place":"strada","foe":"digger","name":"Il Digiuno","life":1050,"harm":24,"text":"Una fossa aperta, vuota. Il becchino che l’ha scavata non mangia da cent’anni, e ha appena sentito il tuo odore."}}

var fed := 0
var hunger := 0.

func start(_c): hunger = 0.

func act(c,_slot,k) -> bool:
	c.fx("slash",c.a.at(k),"sangue",1.7)
	if c.a.share(k)<.34 and not c.a.boss(k):
		c.hit(k,30.,"morte")
		c.heal(25.)
		eat(c)
	else:
		c.hit(k,2.1,"morte")
		c.heal(10.)
	hunger = 0.
	return true

func eat(c):
	fed = mini(4,fed+1) if c.has("essenza") else 1
	c.drop("essenza")
	c.drop("might.essenza")
	c.buff("essenza",25.)
	c.buff("might.essenza",25.,.08*fed)

func tick(c,dt):
	hunger = hunger+dt if c.fighting() else 0.
	if hunger>20. and c.a.life()>15.:
		c.pay(dt)

func advise(c) -> int:
	var k: int = c.a.chosen()
	return 3 if k and (c.a.share(k)<.34 or c.a.boss(k)) else -1
