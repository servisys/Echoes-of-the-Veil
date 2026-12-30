extends "res://approdo.gd"

# The living island. When the seventh has his answer the lake goes down, and
# around the first island comes up what it had kept: Rimasciutta, a village of
# people who drowned a hundred years ago and are still drying, and the school
# of a master who was never the eighth. The data of contrada.gd, from the
# middle of the island; the words are in isola_vita_testi.gd, what is seen in
# isola_vita_scena.gd.
const Isle = preload("res://isola_scena.gd")
const PLOTS := [
	[Vector2(-44,-4),Vector2(-56,-2),19.],[Vector2(-14,-2),Vector2(-30,-3),6.],
	[Vector2(46,-6),Vector2(54,-10),19.],[Vector2(14,-6),Vector2(32,-6),6.],
	[Vector2(-44,-18),Vector2(-30,-36),6.5],[Vector2(-30,-37),Vector2(30,-38),8.],[Vector2(30,-37),Vector2(44,-20),6.5],[Vector2(0,-25.5),Vector2(0,-36),5.],
]
# The seventh toll: how long between two strokes, and how long the silence.
const STROKE := .75
const ROUND := 9.5
var toll := 0.
var struck_ := 0
var still := Vector3.INF
var bitten := false

func _init():
	settle_at(Isle.C)
	id = "isola"
	title = "Isola dei Sei"
	icon = "cross-celtic"
	tint = "5f9a9a"
	first = 36000
	zone = "isola"
	hearth = Vector2(-48.6,-5.4)
	herb_name = "giunco dolce"
	FORT = {"name":"Scuola dell’Ottavo","at":Vector2(50,-9),"stores":[Vector2(38.6,-13.4),Vector2(53.,-22.4),Vector2(64.6,-13.)],"verb":"Strappa il registro","count":"registri",
		"burnt":"Un registro in pezzi • %d su 3","weak":"Senza registri nessuno è promosso • Metà degli allievi si ricorda che mestiere faceva, il Maestro resta","build":1200.,"peace":1500.,"story":"scuola","again":"ritorno_isola",
		"back":"Una campanella, da levante • La Scuola ha riaperto le iscrizioni","defended":"La campanella tace per la seconda volta","song":["Ripetete con me",3]}
	BLOWS = [
		["fan",false,5.6,0.,1.1,false,"Lezione frontale • Passa alle spalle"],
		["ring",false,7.6,2.9,1.35,false,"Interrogazione a tappeto • Entra accanto a lui"],
		["ring",true,3.,0.,1.2,true,"Compito in classe • Esci: la bacchetta resterà nel banco"],
	]
	STUCK_WORD = "La bacchetta è incastrata nel banco • Il Maestro è scoperto: colpisci!"
	SECOND = {"say":"Il Maestro • «Chi non ha capito venga alla lavagna!»   Ne vengono due",
		"call":[[Foe.BLADE,Vector2(-3.2,2.),"Allievo promosso",Beast.TOLL],[Foe.SINGER,Vector2(3.4,2.),"Prima della classe",Beast.WEEPER]],"pools":0}
	ROLL = [
		[0,Foe.OFFICER,Vector2(50.,-9.),"unico","held",[],"Prospero detto l’Ottavo",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(56.4,-7.4),"banditi","held",[],"Capoclasse",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(44.2,-6.),"banditi","held",[],"Allievo promosso",Beast.TOLL],
		[3,Foe.SINGER,Vector2(50.6,-3.),"banditi","held",[],"Prima della classe",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(41.4,-10.6),"banditi","full",[],"Allievo promosso",Beast.TOLL],
		[5,Foe.BLADE,Vector2(60.6,-10.6),"banditi","full",[],"Allievo promosso",Beast.TOLL],
		[6,Foe.BLADE,Vector2(47.,-18.6),"banditi","full",[],"Allievo promosso",Beast.TOLL],
		[100,Foe.PREY,Vector2(-22.,-37.),"predatore","night",[Vector2(-22,-37),Vector2(-30,-36)],"Oca del lago",Beast.STRIGE],
		[101,Foe.PREY,Vector2(-26.,-40.),"predatore","night",[Vector2(-26,-40),Vector2(-18,-40)],"Oca del lago",Beast.STRIGE],
		[110,Foe.BLADE,Vector2(34.,-33.),"banditi","held",[Vector2(34,-33),Vector2(27,-37)],"Allievo in gita",Beast.TOLL],
		[111,Foe.HEAD,Vector2(37.,-30.),"banditi","held",[Vector2(37,-30),Vector2(30,-36)],"Chi fa l’appello",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(9.,-41.),"velo","",[],"Chi non sa di essere annegato"],
		[121,Foe.BURIED,Vector2(4.,-39.),"velo","night",[],"Chi non sa di essere annegato"],
		[130,Foe.BLADE,Vector2(-68.,-10.),"velo","night",[],"Annegata che bussa",Beast.DROWNED],
		[140,Foe.PREY,Vector2(20.,-41.),"predatore","",[Vector2(20,-41),Vector2(26,-40)],"Oca del lago",Beast.STRIGE],
		[200,Foe.BLADE,Vector2(66.,-2.),"unico","",[Vector2(66,-2),Vector2(62,1)],"Il Bidello",Beast.FALLEN,2,[Ranks.ARMOUR,Ranks.FURY]],
		[600,Foe.HEAD,Vector2(50.,-9.),"unico","again",[],"Il supplente",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(44.2,-6.),"unico","again",[],"Allievo ripetente",Beast.TOLL],
		[602,Foe.SINGER,Vector2(50.6,-3.),"unico","again",[],"Prima della classe",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(56.4,-7.4),"unico","again",[],"Allievo ripetente",Beast.TOLL],
	]
	EVENTS = {
		"rintocchi":{"kind":"air","time":70.,"mist":.3,"at":[],"begin":"Le campane suonano da sole • Sei rintocchi, poi un silenzio: nel silenzio non muoverti","good":{"say":"Il settimo silenzio è passato • Il lago ha contato, e ci siete tutti","love":2,"coins":15},"sound":"bell","pitch":.6},
		"onda":{"kind":"foes","time":170.,"at":[Vector2(-34.,-31.),Vector2(-20.,-3.)],"begin":"Qualcuno esce dal lago verso Rimasciutta • Non è venuto ad asciugarsi","foes":[[Foe.BLADE,Vector2.ZERO,"Annegato",Beast.DROWNED],[Foe.BLADE,Vector2(2.4,1.),"Annegato",Beast.DROWNED],[Foe.SINGER,Vector2(.6,-2.),"Annegata",Beast.WEEPER]],
			"good":{"love":5,"coins":15,"say":"Uno di loro, prima di cadere, ha chiesto un asciugamano • Cesira glielo ha messo addosso"},"bad":{"love":-2,"say":"Hanno preso gli stracci stesi • Volevano solo essere asciutti anche loro"}},
		"gita":{"kind":"foes","time":180.,"at":[Vector2(27.,-37.),Vector2(-18.,-37.)],"prop":"cartella","begin":"Gita scolastica: la Scuola viene a iscrivere i bambini di Rimasciutta","foes":[[Foe.BLADE,Vector2(2.6,1.),"Allievo in gita",Beast.TOLL],[Foe.HEAD,Vector2(0,2.6),"Chi fa l’appello",Beast.CHIEF]],"if":"!free",
			"good":{"love":7,"coins":30,"mark":["gita_fermata"],"say":"Nella cartella c’erano nove nomi • Li riporti a chi li portava"},"bad":{"love":-3,"say":"Due ragazzi sono partiti cantando l’alfabeto • Non sanno più chi gliel’ha insegnato"}},
		"serale":{"kind":"foes","time":200.,"if":"night","at":[Vector2(9.,-37.),Vector2(-14.,-38.)],"begin":"Lumi sul sentiero a nord • I corsi serali li tengono i morti","foes":[[Foe.BLADE,Vector2.ZERO,"Studente fuori corso",Beast.FALLEN],[Foe.BLADE,Vector2(3.,1.),"Studente fuori corso",Beast.FALLEN],[Foe.SINGER,Vector2(1.,-2.),"Chi suggerisce",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"Resta un quaderno • Sull’ultima pagina c’è scritto: «Capito. Finalmente.»"},"bad":{"say":"La lezione è finita • Nessuno ha preso appunti"},"pitch":.7},
		"santo":{"kind":"lost","time":260.,"who":"santo","at":[Vector2(14.,-36.),Vector2(8.,-38.)],"home":Vector2(-49.,-4.),"begin":"A Rimasciutta non si trova Santo • È andato a vedere se il lago ha finito","found":"Santo • «Ho tirato un sasso e me l’hanno ritirato!»   Riportalo al paese",
			"good":{"love":8,"find":true,"mark":["santo_salvo"],"say":"Santo è a casa, asciutto fino alle caviglie • Per lui è un record"},"bad":{"say":"Santo è tornato da solo • Con lo stesso sasso"}},
		"scalza":{"kind":"air","time":240.,"at":[],"begin":"Una donna cammina sul sentiero a nord con le scarpe in mano","good":{}},
	}
	HIDDEN = [
		["La scarpa galleggiante",Vector2(-69.,-1.),"Raccogli",{"find":true},"Una scarpa portata dall’acqua, e dentro qualcosa che non è un piede • Meglio così","A ponente del paese, sulla riva, è arrivata una scarpa che pesa troppo"],
		["Il salvadanaio dell’anatra",Vector2(-27.,-38.),"Raccogli",{"coins":45},"Quarantacinque corone sotto un nido • L’anatra fa finta di non conoscerti","All’angolo del sentiero a nord un’anatra cova qualcosa che luccica"],
		["La panca dei sei",Vector2(-7.,-37.),"Siediti",{"heal":60,"fame":1},"Ci sono sei incavi, tutti larghi uguali • In mezzo c’è posto per uno in più","Oltre la settima tomba i maestri avevano una panca"],
		["Il compito di Prospero",Vector2(66.6,-16.6),"Leggi",{"love":2,"fame":1},"«Tema: che cosa so fare. Svolgimento: » • Il resto del foglio è bianco, e consumato a forza di cancellare","Dietro la Scuola qualcuno ha seppellito un tema non finito"],
		["Il vaso di fiato",Vector2(36.,4.),"Apri",{"tonics":2},"Un vasetto tappato con cera: dentro c’è un respiro di cent’anni fa, e due tonici","Sulla riva sotto la Scuola il lago ha lasciato un vasetto chiuso"],
		["Il conto delle onde",Vector2(26.,-42.),"Osserva",{"fame":2,"reveal":[Vector2(0,0),60.]},"Tacche su un masso, a centinaia, a gruppi di sei • L’ultima è larga il doppio","A nord-est c’è un masso su cui uno ha contato le onde per cent’anni"],
	]
	HERBS = [Vector2(-22.,-6.),Vector2(-33.,4.),Vector2(-40.,8.),Vector2(-70.,4.),Vector2(-64.,-15.),Vector2(-38.,-28.),Vector2(-33.,-39.),Vector2(-12.,-42.),Vector2(2.,-32.),Vector2(17.,-34.),Vector2(40.,-26.),Vector2(24.,-3.),Vector2(48.,8.),Vector2(60.,5.)]
	NOTES = ["Sull’isola Prospero, detto l’Ottavo, insegna tutti i mestieri in una lezione: chi esce promosso non sa più il suo. Si può vincere con la forza, strappare i tre registri, o fare l’appello con la sua vecchia pagella.","I registri sono strappati e metà degli allievi è tornata a casa. Il Maestro resta.","La Scuola dell’Ottavo è chiusa. A Rimasciutta ognuno ha ripreso il suo mestiere, o ne cerca uno.","Alla Scuola adesso insegna Eufemia. Prospero è seduto in prima fila.","Un supplente ha riaperto la Scuola dell’Ottavo."]
	learn(preload("res://isola_vita_testi.gd"))

func place(g):
	return g.isle

func grown(g) -> bool:
	return g.isle.step==g.isle.DONE

func make_ground():
	return preload("res://approdo_terra.gd").new(Isle.C,PLOTS)

func make_scene():
	return preload("res://isola_vita_scena.gd").new()

func within(p: Vector3) -> bool:
	return preload("res://isola.gd").within(p)

# For who starts from here, to try it.
func rehearse(g):
	g.isle.step = g.isle.DONE
	g.isle.rung = 7
	g.isle.mercy = 2
	g.isle.tracked = false

# ------------------------------------------------- the silence of the seventh

func moments(g,dt: float):
	if event!="rintocchi" or g.panel or g.duel.fighting:
		toll = 0.
		struck_ = 0
		still = Vector3.INF
		return
	toll += dt
	var n := int(toll/STROKE)
	if n>struck_ and struck_<6:
		struck_ += 1
		Foley.play(land,"bell",-5.,.5+.06*struck_)
	if silent():
		if still==Vector3.INF:
			still = g.hero.position
			bitten = false
			g.say("…")
		elif not bitten and flat(g.hero.position).distance_to(flat(still))>.45:
			bitten = true
			g.health = maxi(1,g.health-9)
			g.skin.wound = .5
			g.say("Il lago ha sentito un passo in più")
			Foley.play(land,"gush",-4.,.5)
	elif toll>ROUND:
		if still!=Vector3.INF and not bitten:
			g.health = mini(100,g.health+6)
		toll = 0.
		struck_ = 0
		still = Vector3.INF

# After the sixth stroke, with half a second to come to rest.
func silent() -> bool:
	return toll>STROKE*6.+.9 and toll<ROUND

func order(g) -> String:
	if event=="rintocchi" and calm(g) and not g.duel.fighting:
		if silent():
			return "Fermo: è il silenzio del settimo"
		if struck_>=4:
			return "Tra poco tace: preparati a fermarti"
	return super(g)

func change_place(g):
	g.isle.scene.rim.hide()
