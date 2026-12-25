extends "res://classes/base.gd"

func _init():
	page = {"id":"incubi","name":"Signore degli Incubi","icon":"eye","tint":"b07aff",
		"line":"Ha smesso di svegliarsi. Ora sono i sogni degli altri a non poterlo fare.",
		"whisper":"A Senzavolto si dorme male. Chi ha letto tutte le lettere sa anche il perché.",
		"art":art("Paure","Corteo delle paure","ghost","c08aff",0.,20.,0.,"sogno","La paura di ogni nemico entro 9 metri prende corpo per 9 secondi e lo combatte. Finché dura, quel nemico ti colpisce molto meno.","Contro tre o più nemici, o contro un capo da solo.","nutre","dai corpo alle loro paure"),
		"gift":"Chi ti ferisce ti teme: per 6 secondi i suoi colpi valgono il 15% in meno.","price":"Sogni leggeri: subisci il 10% in più da chi non ha paura di te.",
		"needs":[["fact","letters"],["lore","sogno",2],["deed","sogno",1200],["level",5]],
		"rite":{"place":"senzavolto","foe":"shade","name":"Ciò che temi tu","life":950,"harm":24,"text":"La piazza è vuota. C’è un viso su ogni muro, ed è sempre lo stesso: il tuo, spaventato."}}

func act(c,_slot,_k) -> bool:
	var close: Array = c.near(c.a.me(),9.).slice(0,5)
	if close.is_empty():
		return false
	for f in close:
		c.halt(f,.8)
		c.mark(f,"paura",1.,1.,9.)
		c.summon("paura",{"look":"shade","pos":c.a.at(f)+Vector3.RIGHT.rotated(Vector3.UP,float(f%7))*1.3,"left":9.,"hp":40.,"power":.42 if close.size()>1 else .7,"every":1.1,"speed":7.,"tag":"sogno","tint":"b07aff","prey":f})
	return true

func suffer(c,k,n) -> float:
	var wary: bool = c.marked(k,"timore")>0.
	c.mark(k,"timore",1.,1.,6.)
	return n*(.6 if c.marked(k,"paura") else (.85 if wary else 1.1))

func advise(c) -> int: return 3 if c.near(c.a.me(),8.5) else -1
