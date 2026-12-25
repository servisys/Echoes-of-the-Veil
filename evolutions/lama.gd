extends "res://classes/base.gd"

func _init():
	page = {"id":"lama","name":"Lama Arcana","icon":"fencing","tint":"9ab0ff",
		"line":"Per lui un taglio e un incantesimo sono la stessa frase.",
		"whisper":"Uno dei Sei scriveva formule sul filo della spada. Chi ha impugnato entrambe le cose può leggerle.",
		"art":art("Lama","Lama evocata","fencing","b0c0ff",0.,20.,0.,"arcano","Per 9 secondi ogni tuo colpo lascia partire una lama di luce che taglia tutto entro 8 metri, e avvicina le abilità di mezzo secondo.","Quando puoi colpire a lungo senza fermarti.","nutre","accendi la lama"),
		"gift":"Dopo ogni abilità il colpo seguente ferisce due terzi in più.","price":"Le abilità di classe colpiscono il 10% in meno.",
		"needs":[["any",["master",1],["lore","marziale",2]],["lore","arcana",1],["level",4]],
		"rite":{"place":"abbazia","foe":"helm","name":"Il Settimo taglio","life":880,"harm":22,"text":"Nell’abbazia una lama si muove da sola, scrivendo nell’aria. Il punto alla fine della frase sei tu."}}

func act(c,_slot,_k) -> bool:
	c.buff("lama",9.)
	c.fx("burst",c.a.me(),"arcano",1.6)
	return true

func used(c,slot,_k):
	if slot<3:
		c.buff("filo",6.)

func strike(c,k,_heavy):
	if c.has("filo"):
		c.drop("filo")
		c.hit(k,.72,"arcano")
	if c.has("lama"):
		c.cone(8.,.75,.42,"arcano")
		for i in 3:
			c.hasten(i,.5)

func tune(c,_k,m,_tag) -> float: return m*(.9 if not c.has("lama") else 1.)

func advise(c) -> int: return 3 if c.near(c.a.me(),7.) else -1
