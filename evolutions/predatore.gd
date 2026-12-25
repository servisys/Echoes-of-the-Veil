extends "res://classes/base.gd"

func _init():
	page = {"id":"predatore","name":"Predatore del Velo","icon":"domino-mask","tint":"a88cff",
		"line":"Il Velo non lo ferma più: ci passa attraverso per arrivare prima della preda.",
		"whisper":"Qualcuno, sull’isola, insegna a chi sa restare alle spalle. Altri ci arrivano inseguendo ombre.",
		"art":art("Caccia","Caccia nel Velo","domino-mask","b89aff",18.,14.,0.,"ombra","Attraversi il Velo e compari alle spalle del nemico più ferito entro 18 metri. Meno vita ha, più il colpo è forte. Se muore, puoi ripeterlo subito.","Quando un nemico è sotto metà vita.","colpo","è ferito: dagli la caccia"),
		"gift":"Ogni vittoria avvicina di 3 secondi le abilità; +20% contro chi è sotto metà vita.","price":"Contro un nemico quasi illeso colpisci il 12% in meno.",
		"needs":[["any",["master",2],["lore","ombra",2]],["deed","vittorie",25],["level",4]],
		"rite":{"place":"abbazia","foe":"thief","name":"La Preda che torna","life":620,"harm":20,"text":"Tra le colonne dell’abbazia c’è un’ombra che ti segue da giorni. Stanotte sei tu a seguire lei."}}

func act(c,_slot,k) -> bool:
	for f in c.near(c.a.me(),18.):
		if c.a.share(f)<c.a.share(k)-.01:
			k = f
	c.fx("burst",c.a.me(),"ombra",1.2)
	c.behind(k)
	c.fx("slash",c.a.at(k),"ombra",1.6)
	if c.hit(k,1.5+1.7*(1.-c.a.share(k)),"ombra"):
		c.again(3,4.)
	return true

func tune(c,k,m,_tag) -> float:
	var s: float = c.a.share(k)
	return m*(1.2 if s<.5 else (.88 if s>.9 else 1.))

func slew(c,_k,_at):
	for i in 3:
		c.hasten(i,3.)

func advise(c) -> int: return 3 if c.a.chosen() and c.a.share(c.a.chosen())<.5 else -1
