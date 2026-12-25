extends "res://classes/base.gd"

func _init():
	page = {"id":"echi","name":"Mietitore di Echi","icon":"sync","tint":"8af0ff",
		"line":"Ogni gesto lascia un’eco. Lui torna a raccoglierle.",
		"whisper":"L’Archivio conserva i suoni, non le parole. Chi ci ha ascoltato a lungo ne porta fuori qualcuno.",
		"art":art("Replica","Raccolta degli echi","sync","a0f4ff",16.,22.,0.,"anima","Le ultime tre abilità usate si ripetono da sole, una dopo l’altra, a due terzi della forza.","Subito dopo le tue tre abilità migliori.","spende","ripeti le tue tre abilità"),
		"gift":"Quando Eco colpisce, avvicina di 2 secondi l’abilità che manca di più.","price":"Le abilità di classe, da sole, colpiscono il 12% in meno.",
		"needs":[["fact","archive"],["lore","arcana",2],["deed","uso",150],["level",5]],
		"rite":{"place":"archivio","foe":"voice","name":"L’Eco che non se ne va","life":900,"harm":18,"text":"Una voce ripete la tua ultima parola. Poi quella prima. Poi una che non hai ancora detto."}}

var kept := []
var busy := false

func start(_c): kept = []

func used(c,slot,_k):
	if slot<3 and not busy:
		kept.append(slot)
		if kept.size()>3:
			kept.pop_front()
	c.deed("uso",1.)

func act(c,_slot,k) -> bool:
	if kept.is_empty():
		c.a.tell("Nessuna eco da raccogliere")
		return false
	var row := kept.duplicate()
	kept = []
	for i in row.size():
		c.later(.35*i+.05,func():
			var f: int = k if c.alive(k) else c.a.chosen()
			if not f:
				return
			busy = true
			c.fx("ring",c.a.me(),"anima",1.5)
			var left: Array = c.window.duplicate()
			c.trade.act(c,row[i],f)
			c.window = left
			busy = false)
	return true

func tune(_c,_k,m,_tag) -> float: return m*(.67 if busy else .88)

func echo(c,_k):
	var worst := 0
	for i in 3:
		if c.wait[i]>c.wait[worst]:
			worst = i
	c.hasten(worst,2.)

func advise(c) -> int: return 3 if kept.size()>=3 and c.a.chosen() else -1
