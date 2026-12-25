extends "res://classes/base.gd"

# A beat runs under the fight. Whoever acts on it gathers notes; whoever
# ignores it loses them.
const BEAT := 1.2
const EASE := .24
var notes := 0
var solo := 0.

func _init():
	page = {"id":"bardo","name":"Bardo","trunk":4,"group":"natura","roles":["Supporto","Controllo"],"hard":2,"tint":"ffb0d8","icon":"music-note",
		"line":"Combatti a tempo e tutta la compagnia combatte meglio.",
		"story":"Le campane davano il tempo al mondo. Da quando tacciono, il tempo lo tiene il Bardo, e qualcuno comincia a seguirlo.",
		"pool":{"name":"Ritmo","icon":"music-note","tint":"ffb0d8","max":5.,"pips":true,"text":"Agisci quando il cerchio si chiude, ogni 1,2 secondi: guadagni una Nota. Fuori tempo ne perdi una."},
		"trait":{"name":"A tempo","text":"Ogni Nota alza di 7% i danni tuoi e di 3% quelli dei compagni vicini. Con 5 Note ogni gesto a tempo cura tutti."},
		"gear":"Strumenti, bastoni e lame leggere","blow":{"reach":6.,"tempo":.55,"power":1.15,"tag":"anima"},
		"duel":{"role":"Healer","far":10.,"strength":.8,"soak":.92,"ease":9.,"rhythm":2.4,"weapon":"music-note","how":"Suoni accanto a Oreste, lo scudiero, che tiene i nemici su di sé. I gesti sul battito valgono di più per tutti e due.",
			"open":["Strale sonoro","music-note","ffb0d8",27.,0.,"Una nota tagliente, anche in cammino. Apre una crepa, fino a tre, e ridà 3 vita a Oreste.","Ha meno di tre crepe. Meglio sul battito.",{"mate":3.}],
			"burst":["Crescendo","bell-ring","ffd08a",40.,0.,"Fa esplodere le crepe da lontano. Ogni crepa ridà 5 vita a te e a Oreste e 4 energia.","Le tre crepe sono accese.",{"mend":5.,"mate":5.,"energy":4.}]},
		"arts":[art("Accordo","Accordo","music-note","ffc8e4",0.,6.,0.,"anima","Un’onda di suono ferisce i nemici entro 5 metri e cura i compagni. A tempo vale di più.","Sul battito, con nemici e amici vicini.","colpo","suona sul battito"),
			art("Dissonanza","Dissonanza","bell-ring","d08aff",13.,8.,0.,"anima","Una nota sbagliata nel punto giusto: interrompe il nemico e lo ferisce di più per ogni Nota.","Quando il nemico prepara un colpo.","ferma","la nota che lo zittisce",13.)],
		"growth":["L’Accordo a tempo dà due Note","La Dissonanza lascia il nemico più fiacco"],
		"strong":"Migliora tutti e interrompe spesso.","weak":"Fuori tempo vale metà; da solo uccide piano.",
		"bond":"Più compagni ha, più rende; adora chi colpisce veloce.",
		"specs":{
			"guerra":{"name":"Canto di guerra","role":"Supporto","icon":"bell","text":"Un inno che spinge avanti.","art":art("Inno","Inno della campana","bell","ffcf74",0.,18.,0.,"anima","Per 8 secondi la compagnia colpisce più forte e recupera prima le abilità. Più Note, più dura.","All’inizio della parte difficile.","nutre","intona l’inno"),"apex":"Ogni nemico abbattuto durante l’Inno lo allunga di 2 secondi."},
			"ninnananna":{"name":"Ninna nanna","role":"Controllo","icon":"star-crescent","text":"Addormenta la battaglia.","art":art("Ninna","Ninna nanna","star-crescent","b8c0ff",0.,16.,0.,"sogno","I nemici entro 7 metri si addormentano. Il primo colpo su chi dorme fa il doppio.","Quando sono troppi, o per preparare un colpo grosso.","ferma","addormentali",6.5),"apex":"Chi si sveglia resta esposto per 5 secondi."},
			"virtuoso":{"name":"Virtuoso","role":"Danno","icon":"feather","text":"Un assolo dove ogni nota è una lama.","art":art("Assolo","Assolo","feather","ff9ac8",0.,15.,0.,"anima","Per 7 secondi il battito raddoppia e ogni gesto a tempo lancia una nota tagliente sul nemico.","Con 3 o più Note e il nemico vicino.","nutre","comincia l’assolo"),"apex":"A 5 Note durante l’Assolo le note tagliano anche i vicini."}}}

func start(_c):
	notes = 0
	solo = 0.

func beat() -> float: return BEAT*.5 if solo>0. else BEAT

func phase(c) -> float: return fmod(c.time,beat())/beat()

func on_beat(c) -> bool:
	var p := phase(c)*beat()
	return p<EASE or p>beat()-EASE*.6

func gesture(c,extra:=0) -> bool:
	var good := on_beat(c)
	notes = clampi(notes+(1+extra if good else -1),0,5)
	c.pool = float(notes)
	if good:
		c.fx("note",c.a.me(),"anima",1.)
		if notes==5:
			c.aid_all(2.5,8.)
		if solo>0.:
			var close: Array = c.near(c.a.me(),12.)
			for f in close.slice(0,3 if c.level>=5 and notes==5 else 1):
				c.fx("bolt",c.a.me()+Vector3.UP,"anima",.4,c.a.at(f))
				c.hit(f,.6,"anima")
	return good

func act(c,slot,k) -> bool:
	match slot:
		0:
			var good := gesture(c,1 if c.level>=2 else 0)
			c.blast(c.a.me(),5.,1.3 if good else .8,"anima")
			c.aid_all(11. if good else 6.,7.)
		1:
			var good := gesture(c)
			c.interrupt(k)
			c.fx("bolt",c.a.me()+Vector3.UP,"anima",.8,c.a.at(k))
			c.hit(k,(.8+.22*notes)*(1.25 if good else 1.),"anima",.6)
			if c.level>=4:
				c.mark(k,"fiacco",1.,1.,6.)
		2:
			match c.spec:
				"guerra":
					c.rally("might.inno",8.+notes,.18,10.)
					c.rally("haste.inno",8.+notes,.2,10.)
					c.buff("inno",8.+notes)
					c.fx("ring",c.a.me(),"luce",8.)
				"ninnananna":
					var keys: Array = c.near(c.a.me(),7.)
					if keys.is_empty():
						return false
					c.fx("ring",c.a.me(),"sogno",7.)
					for f in keys:
						c.halt(f,3.)
						c.mark(f,"sonno",1.,1.,3.)
				"virtuoso":
					solo = 7.
					c.buff("assolo",7.)
					c.fx("ring",c.a.me(),"anima",2.)
			gesture(c)
	return true

func strike(c,_k,_heavy): gesture(c)

func tune(c,k,m,_tag) -> float:
	if c.unmark(k,"sonno"):
		m *= 2.
		if c.level>=5:
			c.mark(k,"esposto",15.,15.,5.)
	return m*(1.+.07*notes)

func suffer(c,k,n) -> float: return n*(.75 if c.marked(k,"fiacco") else 1.)

func slew(c,_k,_at):
	if c.spec=="guerra" and c.level>=5 and c.has("inno"):
		for id in ["inno","might.inno","haste.inno"]:
			if c.has(id):
				c.buffs[id].left += 2.

func tick(c,dt):
	solo = maxf(0.,solo-dt)
	if notes>0:
		for who in c.friends(8.):
			if who!=c.a.self_id():
				c.a.bless(who,"might.ritmo",.4,.03*notes)
	if not c.fighting() and notes:
		notes = 0
		c.pool = 0.

func status(c) -> String: return "Adesso!" if on_beat(c) and c.fighting() else ("Assolo" if solo>0. else "")

func advise(c) -> int:
	if c.ready(1) and c.a.menaced():
		return 1
	if not on_beat(c):
		return -1
	if c.spec and c.ready(2) and c.fighting() and (c.spec!="ninnananna" or c.near(c.a.me(),6.5)):
		return 2
	if c.ready(0) and c.near(c.a.me(),5.):
		return 0
	return 1 if c.ready(1) else -1
