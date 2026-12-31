extends "res://approdo.gd"

# Under Monte Corvo. Once the aviary of the mountain is free the dwarves of
# Fondocorvo open their door to everybody, and the lower quarter with it:
# Bassavolta, where the ceilings are low and the guests are not. Beyond the
# old mine somebody has been digging for nineteen years, always one metre
# more. The data of contrada.gd, from the middle of the great hall; the words
# are in fondo_vita_testi.gd, what is seen in fondo_vita_scena.gd. The rooms
# themselves are LOWER in fondocorvo.gd.
const Deep = preload("res://fondocorvo.gd")
# The pit of the dig, the black lake, the great pillar: place and radius.
const PIT := [Vector2(-57.4,-47.6),6.6]
const LAKE := [Vector2(54.4,46.),7.4]
const PILLAR := [Vector2(-41.6,40.),2.]
# Stones from the ceiling: how often, how long one has to step away, how wide,
# how many before the mountain has said what it had to say.
const EVERY := 3.4
const FALL := 1.7
const WIDE := 2.4
const ENOUGH := 7
var pause_ := 2.
var drops := []
var dodged := 0
var struck_ := false

func _init():
	settle_at(Vector3(0,0,Deep.MIDDLE-40.))
	id = "fondo"
	title = "Bassavolta"
	icon = "axe"
	tint = "b0703c"
	first = 40000
	zone = "fondo"
	hearth = Vector2(-31.6,38.6)
	herb_name = "muschio lucente"
	FORT = {"name":"Lo Scavo","at":Vector2(-44,-37),"stores":[Vector2(-61.,-28.6),Vector2(-33.,-51.),Vector2(-33.,-25.4)],"verb":"Sgancia l’argano","count":"argani",
		"burnt":"Un argano in meno • %d su 3","weak":"Senza argani la terra resta dov’è • Metà della squadra si sveglia, si guarda le mani e va a casa","build":1200.,"peace":1500.,"story":"scavo","again":"ritorno_fondo",
		"back":"Un colpo di piccone, da settentrione • Poi un altro. Qualcuno ha detto «ancora uno»","defended":"I picconi tacciono • Il monte si sistema sulla schiena","song":["Ancora un metro",3]}
	BLOWS = [
		["spear",false,9.,0.,1.25,false,"Galleria dritta • Scansati di lato"],
		["fan",false,5.4,0.,1.1,false,"Palata larga • Passa alle spalle"],
		["ring",true,3.,0.,1.15,true,"Colpo in profondità • Esci: il piccone resterà nella roccia"],
	]
	STUCK_WORD = "Il piccone è entrato fino al manico • Mastro Ancora è scoperto: colpisci!"
	SECOND = {"say":"Mastro Ancora • «Turno di notte!»   Due picconieri si alzano senza aprire gli occhi",
		"call":[[Foe.BLADE,Vector2(-3.2,2.),"Picconiere che dorme",Beast.FALLEN],[Foe.BLADE,Vector2(3.4,2.),"Picconiere che dorme",Beast.FALLEN]],"pools":2,"word":"Via dalle braci"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-46.,-38.),"unico","held",[],"Mastro Ancora",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(-39.,-34.),"banditi","held",[],"Caposquadra",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-52.,-33.),"banditi","held",[],"Picconiere che dorme",Beast.FALLEN],
		[3,Foe.SINGER,Vector2(-41.,-46.),"banditi","held",[],"Chi conta i metri",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-34.,-41.),"banditi","full",[],"Picconiere che dorme",Beast.FALLEN],
		[5,Foe.BLADE,Vector2(-60.,-36.),"banditi","full",[],"Picconiere che dorme",Beast.FALLEN],
		[6,Foe.BLADE,Vector2(-44.,-26.),"banditi","full",[],"Picconiere che dorme",Beast.FALLEN],
		[100,Foe.PREY,Vector2(34.,50.),"predatore","night",[Vector2(34,50),Vector2(41,52)],"Cane da miniera, senza miniera",Beast.WOLF],
		[101,Foe.PREY,Vector2(38.,53.),"predatore","night",[Vector2(38,53),Vector2(31,48)],"Cane da miniera, senza miniera",Beast.WOLF],
		[110,Foe.BLADE,Vector2(-40.,-5.),"banditi","held",[Vector2(-40,-5),Vector2(-52,5)],"Chi cerca altre braccia",Beast.TOLL],
		[111,Foe.HEAD,Vector2(-53.,7.),"banditi","held",[Vector2(-53,7),Vector2(-41,-3)],"Caposquadra",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(40.,-27.),"velo","",[],"Chi ha scavato troppo"],
		[121,Foe.BURIED,Vector2(56.,-29.),"velo","night",[],"Chi ha scavato troppo"],
		[130,Foe.BLADE,Vector2(60.,27.),"velo","night",[],"Minatore sonnambulo",Beast.FALLEN],
		[131,Foe.SINGER,Vector2(37.,-46.),"velo","held",[],"Chi chiama il turno",Beast.WEEPER],
		[200,Foe.BLADE,Vector2(47.,-44.),"unico","",[Vector2(47,-44),Vector2(41,-37)],"Il Grisù",Beast.BURNER,2,[Ranks.FURY,Ranks.BLOOD]],
		[600,Foe.HEAD,Vector2(-46.,-38.),"unico","again",[],"Mastra Ancorauno",Beast.WEEPER,1],
		[601,Foe.BLADE,Vector2(-53.,-34.),"unico","again",[],"Picconiere richiamato",Beast.TOLL],
		[602,Foe.SINGER,Vector2(-41.,-45.),"unico","again",[],"Chi conta i metri",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-38.,-34.),"unico","again",[],"Picconiere richiamato",Beast.TOLL],
	]
	EVENTS = {
		"assesto":{"kind":"air","time":75.,"mist":.1,"at":[],"begin":"Il monte si sistema sulla schiena • Quando per terra si fa scuro, spostati: arriva un pezzo di soffitto","good":{"say":"Il monte ha trovato la posizione • Russa"},"sound":"gush","pitch":.4},
		"turno":{"kind":"foes","time":190.,"at":[Vector2(-49.6,27.),Vector2(-52.,46.),Vector2(-45.,3.)],"prop":"carrello","begin":"Il Turno di Notte gira per Bassavolta con un carrello di picconi • Li mettono in mano a chi dorme","foes":[[Foe.BLADE,Vector2(2.6,1.),"Picconiere che dorme",Beast.FALLEN],[Foe.HEAD,Vector2(0,2.6),"Caposquadra",Beast.CHIEF]],"if":"!free",
			"good":{"love":7,"coins":35,"mark":["picconi"],"say":"Il carrello resta al paese • Ghiera ci fa gli spiedini"},"bad":{"love":-3,"say":"Quattro persone si sono svegliate con le mani sporche • Una aveva anche fatto un bel lavoro"}},
		"polvere":{"kind":"foes","time":200.,"if":"night","at":[Vector2(36.,34.),Vector2(51.,2.),Vector2(-54.,32.)],"begin":"Dalle crepe esce chi è rimasto sotto • Bussano sui caschi, per educazione","foes":[[Foe.BLADE,Vector2.ZERO,"Chi è rimasto sotto",Beast.FALLEN],[Foe.BLADE,Vector2(3.,1.),"Chi è rimasto sotto",Beast.FALLEN],[Foe.SINGER,Vector2(1.,-2.),"Il canarino",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"La polvere si posa • Sul pavimento, impronte che vanno a casa"},"bad":{"say":"All’alba sono rientrati nelle crepe • Hanno lasciato un casco. È pulito"},"pitch":.5},
		"cani":{"kind":"foes","time":180.,"at":[Vector2(32.,28.),Vector2(-54.,46.),Vector2(44.,-26.)],"begin":"I cani da miniera hanno preso il prosciutto di Ghiera • Non c’è più il prosciutto, ma c’è ancora l’osso","foes":[[Foe.PREY,Vector2.ZERO,"Cane col prosciutto",Beast.WOLF],[Foe.PREY,Vector2(3.,1.),"Cane da miniera",Beast.WOLF],[Foe.PREY,Vector2(-2.6,1.6),"Cane da miniera",Beast.WOLF]],
			"good":{"love":5,"coins":25,"say":"L’osso è salvo • Ghiera ci farà il brodo fino a primavera"},"bad":{"love":-2,"say":"L’osso è sepolto da qualche parte • In una miniera. Buona fortuna"}},
		"perso":{"kind":"lost","time":260.,"who":"scintilla","at":[Vector2(58.,34.),Vector2(-53.,-6.)],"home":Vector2(-34.,33.),"begin":"A Bassavolta non si trova Scintilla • Manca anche il metro","found":"Scintilla • «Volevo vedere quant’è lungo il buio. È finito il metro.»   Riportala al paese",
			"good":{"love":8,"find":true,"mark":["scintilla_salva"],"say":"Scintilla è a casa • Il buio, scrive, è più di un metro"},"bad":{"say":"Scintilla è tornata da sola • Ha misurato anche la sgridata: quattro minuti"}},
		"gita":{"kind":"air","time":240.,"at":[],"begin":"Un signore con lo zaino chiede a Bassavolta dov’è la vetta • Nessuno ha cuore di dirglielo","good":{}},
	}
	HIDDEN = [
		["Il primo piccone",Vector2(-64.,-54.),"Raccogli",{"fame":1,"coins":30},"Un piccone piccolo, da ragazzo, col nome grattato via • Il manico è consumato da una mano sola, la sinistra","In fondo allo Scavo, dietro il pozzo, c’è l’attrezzo da cui è cominciato tutto"],
		["La bottiglia della galleria",Vector2(-26.,-40.),"Fruga",{"tonics":2},"Due tonici e un biglietto: «per chi scava nell’altro senso» • Non sono ancora passati","Fra lo Scavo e la porta grande qualcuno ha nascosto da bere"],
		["Il fungo educato",Vector2(29.,53.6),"Ascolta",{"herbs":3,"love":2},"Ti accosti. Il fungo dice: «Prego, dopo di lei» • L’ha sentito dire una volta sola, si vede che gli è piaciuto","Nel giardino, in un angolo a mezzogiorno, c’è un fungo con delle maniere"],
		["La moneta sul fondo",Vector2(46.,43.4),"Pesca",{"coins":60},"Sessanta corone, buttate nel lago un desiderio alla volta • Una era per te. Non dice da chi","Dalla riva del lago nero si vede brillare qualcosa"],
		["La lapide allegra",Vector2(55.6,-5.6),"Leggi",{"love":2,"fame":1},"«Bullone, figlio di Dado. Non doveva finire così, ma quanto ho riso» • Dietro, incisa piccola, la barzelletta","Nella Sala dei Nomi una pietra fa ridere, se la giri"],
		["Il cristallo che canta",Vector2(58.,-47.6),"Tocca",{"find":true},"Suona una nota sola, bassa • È la stessa del martello grande. L’avevano accordato qui","In fondo alla Vena, verso levante, c’è una pietra intonata"],
		["Il letto della misura giusta",Vector2(-25.,55.6),"Stenditi",{"heal":60,"love":2},"È lungo un metro e quaranta • I piedi restano fuori, ma il cuscino capisce","A Bassavolta, in un angolo a mezzogiorno, c’è un letto che aspetta un ospite alto"],
	]
	HERBS = [Vector2(-57.6,54.),Vector2(-26.,30.),Vector2(-50.,54.6),Vector2(-50.4,19.),Vector2(-36.,-8.),Vector2(-55.,12.),Vector2(28.4,24.6),Vector2(44.,53.6),Vector2(61.6,33.),Vector2(51.6,17.),Vector2(36.,6.),Vector2(43.4,-19.),Vector2(35.6,-31.),Vector2(27.,-39.)]
	NOTES = ["Nello Scavo Mastro Ancora fa scavare chi dorme: ancora un metro, da diciannove anni. Si può vincere con la forza, sganciare i tre argani, oppure mostrargli che il fondo qualcuno l’aveva già trovato: il fondatore ci lasciò una targa, e di lì a poco andò a cena. Forse è nella Vena.","Gli argani sono fermi e metà della squadra si è svegliata. Mastro Ancora resta.","Lo Scavo è chiuso. A Bassavolta si dorme con gli occhi chiusi e le mani ferme.","Sul bordo del pozzo hanno messo un parapetto, due panche e un cartello: «Fondo». Ci si va la domenica, a non fare niente.","Mastra Ancorauno ha riaperto lo Scavo."]
	learn(preload("res://fondo_vita_testi.gd"))

func place(g):
	return g.deep

# The dwarves open to whoever freed the mountain, once their own first chapter
# is told; and what has been opened stays open.
func grown(g) -> bool:
	if not has("porta") and not g.onset.on(g) and g.vite.called("monte").one_holds("free"):
		mark("porta")
	return has("porta")

func make_ground():
	var out = preload("res://fondo_terra.gd").new()
	for one in [PIT,LAKE,PILLAR]:
		out.block(out.spot(one[0]),one[1])
	return out

func make_scene():
	return preload("res://fondo_vita_scena.gd").new()

func within(p: Vector3) -> bool:
	return Deep.within(p)

# The whole of it is behind one door: outside, that is where one must go.
func door_of(g) -> Vector3:
	return g.land.terra.on(Deep.DOOR.x,Deep.DOOR.y)

# For who starts from here, to try it.
func rehearse(g):
	mark("porta")
	g.vite.called("monte").camp = REBUILT

# Lamps are turned down at night: the only sign of it down here.
func glow(a: Environment):
	if not ready or not inside:
		return
	var dark := clock.night()
	a.fog_density = lerpf(.010,.016,dark)+.02*mist()
	a.ambient_light_color = Color("c0a08c").lerp(Color("6a6488"),dark)

# ------------------------------------------------- the ceiling, a bit at a time

func moments(g,dt: float):
	for one in drops.duplicate():
		one[1] -= dt
		Omen.ripen(one[2],true,1.-maxf(0.,one[1])/FALL)
		if one[1]>0.:
			continue
		drops.erase(one)
		one[2].queue_free()
		land_(g,one[0])
	if event!="assesto" or g.panel or g.duel.fighting:
		if event!="assesto":
			dodged = 0
		return
	pause_ -= dt
	if pause_<=0.:
		pause_ = EVERY
		crack(g)

# One under the hero, one where nobody is.
func crack(g):
	struck_ = false
	var here: Vector3 = g.hero.position
	var beside: Vector3 = here+Vector3(5.+clock.rng.randf()*4.,0,0).rotated(Vector3.UP,clock.rng.randf()*TAU)
	for p in [here,g.land.walkable(here,beside)]:
		var ring: MeshInstance3D = Omen.field(g.land,Vector3(p.x,.1,p.z),WIDE,Omen.FIRE)
		ring.show()
		drops.append([Vector3(p.x,0,p.z),FALL,ring])
	Foley.at(g.land,here,"gush",-10.,.35)

func land_(g,p: Vector3):
	Foley.at(g.land,p,"blow_body",-2.,.45)
	for k in 3:
		g.impact.sparks(g.land,p+Vector3.UP*(.2+k*.4),Color("a09488"))
	if event!="assesto":
		return
	if g.hero.position.distance_to(p)<WIDE:
		struck_ = true
		if g.guard<=0.:
			g.health = maxi(1,g.health-g.arts.ward(9))
			g.skin.wound = .5
		g.say("Un pezzo di soffitto • Quando per terra si fa scuro, togliti di lì")
		return
	if struck_ or drops:
		# Of each pair only the last one counts.
		return
	dodged += 1
	if dodged<ENOUGH:
		return
	dodged = 0
	var gain := apply(g,{"love":4,"herbs":1,"coins":20,"mark":["assesto"]})
	g.say("Dal soffitto cade un’ultima cosa: un sacchetto, vecchio di cent’anni • "+gain)
	end_event(g,false)

func leave(g):
	for one in drops:
		one[2].queue_free()
	drops.clear()
	dodged = 0
	super(g)

func order(g) -> String:
	if event=="assesto" and calm(g) and drops.any(func(one): return g.hero.position.distance_to(one[0])<WIDE):
		return "Spostati: cade un pezzo di soffitto"
	return super(g)
