extends "res://classes/base.gd"

func _init():
	page = {"id":"morte","name":"Cavaliere della Morte","icon":"sword","tint":"9ad8ff",
		"line":"Ha chiesto alla morte un cavallo. La morte gli ha dato anche una spada.",
		"whisper":"Un maestro sepolto sull’isola serviva la morte con la spada. Il suo mestiere non è andato perso.",
		"art":art("Caduto","Richiamo del caduto","coffin","a8e0ff",0.,22.,0.,"morte","L’ultimo nemico che hai abbattuto si rialza al tuo servizio per 18 secondi, con metà dei tuoi colpi e uno scudo per te.","All’inizio dello scontro seguente.","nutre","fai rialzare il caduto"),
		"gift":"I tuoi colpi portano il gelo della tomba: rallentano i nemici e ti ridanno 2 vita.","price":"La luce non ti riconosce: le cure di luce valgono la metà.",
		"needs":[["any",["master",0],["lore","morte",2]],["deed","ferite",600],["level",4]],
		"rite":{"place":"strada","foe":"captain","name":"Il Cavaliere senza cavallo","life":850,"harm":24,"text":"Sulla strada delle lapidi un’armatura vuota ti saluta con la spada. Aspetta che tu risponda."}}

func act(c,_slot,_k) -> bool:
	c.summon("caduto",{"look":"knight","left":18.,"hp":110.,"power":.5,"every":1.3,"speed":5.6,"tag":"morte","tint":"9ad8ff","size":1.12,"guard":.35})
	return true

func strike(c,k,heavy):
	c.a.mend(c.a.self_id(),2.)
	c.dot(k,"tomba",.12,3,1.,"gelo")
	if heavy:
		c.halt(k,.5)

func care(_c,n,tag) -> float: return n*.5 if tag=="luce" else n

func advise(c) -> int: return 3 if c.fighting() else -1
