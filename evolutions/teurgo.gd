extends "res://classes/base.gd"

func _init():
	page = {"id":"teurgo","name":"Teurgo","icon":"pentagram","tint":"ffe8a0",
		"line":"Non prega e non studia. Ordina alla luce, e la luce obbedisce.",
		"whisper":"Le tre voci del Chiostro dicono un nome a chi sa già leggere. Gli altri devono prima imparare a pregare.",
		"art":art("Miracolo","Miracolo","white-balance-sunny","fff0b8",0.,22.,0.,"luce","Per 6 secondi ogni danno che infliggi cura chi ne ha più bisogno, e ogni cura ferisce il nemico più vicino.","Quando devi curare e colpire nello stesso momento.","nutre","cura mentre colpisci"),
		"gift":"Luce, arcano e anima colpiscono il 12% in più.","price":"Ferro, ombra e morte colpiscono il 15% in meno.",
		"needs":[["any",["verses",1],["lore","sacra",2]],["fact","cloister"],["deed","cura",800],["level",4]],
		"rite":{"place":"chiostro","foe":"voice","name":"La Voce che risponde","life":900,"harm":18,"text":"Hai chiamato la luce per nome. Risponde, e vuole sapere chi ti ha dato il permesso."}}

var loop := false

func act(c,_slot,_k) -> bool:
	c.buff("miracolo",6.)
	c.fx("column",c.a.me(),"luce",1.8)
	return true

func wounded(c,_k,n,_tag):
	if c.has("miracolo") and not loop:
		loop = true
		c.aid(c.weakest(12.),minf(12.,n*.16),"luce")
		loop = false

func strike(c,_k,_heavy):
	if c.has("miracolo"):
		loop = true
		c.aid(c.weakest(12.),3.,"luce")
		loop = false

func mended(c,n,over):
	if c.has("miracolo") and not loop:
		loop = true
		var close: Array = c.near(c.a.me(),12.)
		if close:
			c.hit(close[0],minf(1.6,(n+over)*.05),"luce")
		loop = false

func tune(_c,_k,m,tag) -> float: return m*(1.12 if tag in ["luce","arcano","anima"] else (.85 if tag in ["ferro","ombra","morte"] else 1.))

func advise(c) -> int: return 3 if c.fighting() and c.a.life()<75. else -1
