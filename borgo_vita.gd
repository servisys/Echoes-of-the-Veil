extends "res://contrada.gd"

# The living Borgo di Mira: Rivastorta, the lane of the river that nobody had
# counted, and beyond the ford a pawnbroker who lends money on memories. The
# data of contrada.gd; the words are in borgo_vita_testi.gd, what is seen in
# borgo_vita_scena.gd, the ground in valle_terra.gd. The road between the old
# houses stays as it was, with its own light.
const BANK := Vector2(-28,50)
# Where the lamps of the lane stand: in the fog one keeps near them.
const LAMPS := [Vector2(21.4,16.),Vector2(29.,15.6),Vector2(37.4,16.),Vector2(45.6,13.6),Vector2(35.,9.)]
const NEAR_LAMP := 9.
var dark := 0.

func _init():
	id = "borgo"
	title = "Borgo di Mira"
	icon = "candelabra"
	tint = "c08a4a"
	first = 35000
	zone = "valle"
	hearth = Vector2(33.4,13.6)
	day = 1.
	herb_name = "erba memorina"
	TAKEN = [4]
	KIN = []
	FORT = {"name":"Banco dei Pegni","at":BANK,"stores":[Vector2(-35.6,45.),Vector2(-33.6,57.),Vector2(-20.6,56.6)],"verb":"Forza il baule","count":"bauli",
		"burnt":"Un baule è aperto • %d su 3","weak":"Senza bauli non c’è più niente da prestare • Metà degli esattori si ricorda di avere una casa, Ser Cauto resta","build":1200.,"peace":1500.,"story":"pegni","again":"ritorno_borgo",
		"back":"Un campanello da bottega, oltre il guado • Il Banco ha riaperto","defended":"Il Banco chiude per la seconda volta","song":["Firmi qui, e qui",3]}
	BLOWS = [
		["fan",false,5.2,0.,1.2,false,"Ricevuta a mano aperta • Passa alle spalle"],
		["ring",true,2.9,0.,1.2,true,"Timbro • Esci: resterà attaccato al bancone"],
		["ring",false,7.4,2.8,1.4,false,"Tutto in saldo • Entra accanto a lui"],
	]
	STUCK_WORD = "Il timbro è incollato • Ser Cauto è scoperto: colpisci!"
	SECOND = {"say":"Ser Cauto • «Signori, un cliente insoddisfatto!»   Arrivano due esattori",
		"call":[[Foe.BLADE,Vector2(-3.,2.),"Esattore",Beast.TOLL],[Foe.BLADE,Vector2(3.4,2.),"Esattore",Beast.TOLL]],"pools":0}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-28.,50.),"unico","held",[],"Ser Cauto",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(-22.4,48.),"banditi","held",[],"Primo commesso",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-33.4,47.6),"banditi","held",[],"Esattore",Beast.TOLL],
		[3,Foe.SINGER,Vector2(-28.6,44.6),"banditi","held",[],"Chi legge le clausole",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-24.,43.4),"banditi","full",[],"Esattore",Beast.TOLL],
		[5,Foe.BLADE,Vector2(-37.,50.6),"banditi","full",[],"Esattore",Beast.TOLL],
		[6,Foe.BLADE,Vector2(-26.6,56.),"banditi","full",[],"Esattore",Beast.TOLL],
		[100,Foe.PREY,Vector2(48.,-26.),"predatore","night",[Vector2(48,-26),Vector2(43,-28)],"Lupo smemorato",Beast.WOLF],
		[101,Foe.PREY,Vector2(51.,-29.),"predatore","night",[Vector2(51,-29),Vector2(46,-31)],"Lupo smemorato",Beast.WOLF],
		[110,Foe.BLADE,Vector2(51.,-14.),"banditi","held",[Vector2(51,-14),Vector2(46,-17)],"Esattore in giro",Beast.TOLL],
		[111,Foe.HEAD,Vector2(53.,-17.),"banditi","held",[Vector2(53,-17),Vector2(48,-20)],"Chi bussa due volte",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(23.6,-34.),"velo","",[],"Chi non ricorda di essere morto"],
		[121,Foe.BURIED,Vector2(18.,-35.),"velo","night",[],"Chi non ricorda di essere morto"],
		[130,Foe.BLADE,Vector2(-50.,44.),"velo","night",[],"Annegato del guado",Beast.DROWNED],
		[140,Foe.PREY,Vector2(24.,-8.),"predatore","night",[Vector2(24,-8),Vector2(25,-14)],"Strige dei comignoli",Beast.STRIGE],
		[200,Foe.PREY,Vector2(40.,-31.),"unico","",[Vector2(40,-31),Vector2(46,-33)],"Il Lupo Senza Branco",Beast.ALPHA,2,[Ranks.FURY]],
		[600,Foe.HEAD,Vector2(-28.,50.),"unico","again",[],"Il nipote di Ser Cauto",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(-33.4,47.6),"unico","again",[],"Esattore",Beast.TOLL],
		[602,Foe.SINGER,Vector2(-28.6,44.6),"unico","again",[],"Chi legge le clausole",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-22.4,48.),"unico","again",[],"Esattore",Beast.TOLL],
	]
	EVENTS = {
		"nebbia":{"kind":"air","time":80.,"mist":.8,"at":[],"begin":"Sale la nebbia che fa dimenticare la strada • Resta vicino ai lumi","good":{"say":"La nebbia torna nel fiume • Qualcuno ha dimenticato un debito, e nessuno glielo dice","love":1,"coins":10},"sound":"gush","pitch":.3},
		"esattori":{"kind":"foes","time":180.,"at":[Vector2(46.,-6.),Vector2(48.,10.)],"prop":"carretto","begin":"Gli esattori scendono a Rivastorta col carretto • Oggi scade qualcosa a tutti","foes":[[Foe.BLADE,Vector2(2.6,1.),"Esattore",Beast.TOLL],[Foe.HEAD,Vector2(0,2.8),"Chi bussa due volte",Beast.CHIEF]],"if":"!free",
			"good":{"love":7,"coins":25,"mark":["carretto_fermo"],"say":"Sul carretto c’erano sei ricordi in vasetti • Uno sapeva di minestra"},"bad":{"love":-3,"say":"Il carretto è ripartito pieno • Fabrizio non si ricorda perché piange"}},
		"lupi":{"kind":"foes","time":170.,"if":"night","at":[Vector2(25.,-17.),Vector2(46.,3.)],"begin":"Lupi sopra Rivastorta • Hanno dimenticato di avere paura del fuoco","foes":[[Foe.PREY,Vector2.ZERO,"Lupo smemorato",Beast.WOLF],[Foe.PREY,Vector2(2.4,1.),"Lupo smemorato",Beast.WOLF]],
			"good":{"love":4,"coins":15,"say":"I lupi risalgono la costa • Si sono ricordati tutto insieme"},"bad":{"love":-1,"say":"Hanno mangiato la minestra di Silvana • Uno è tornato a chiedere il bis"},"sound":"howl"},
		"guado":{"kind":"foes","time":180.,"at":[Vector2(-18.,40.6),Vector2(-46.,42.)],"begin":"Qualcuno esce dal fiume a valle del ponte • Cercava solo casa","foes":[[Foe.BLADE,Vector2.ZERO,"Annegato del guado",Beast.DROWNED],[Foe.BLADE,Vector2(2.6,1.),"Annegato del guado",Beast.DROWNED]],
			"good":{"love":3,"herbs":1,"tonics":1,"say":"Il fiume se li riprende con delicatezza • Resta una borraccia, mezza piena"},"bad":{"say":"Hanno bussato a una porta che non c’è più • Poi sono tornati giù"},"pitch":.6},
		"pinuccia":{"kind":"lost","time":260.,"who":"pinuccia","at":[Vector2(22.,-14.6),Vector2(34.,-9.)],"home":Vector2(32.6,15.),"begin":"A Rivastorta non si trova Pinuccia • Era uscita a contare i lumi, e i lumi sono finiti","found":"Pinuccia • «Sono arrivata a quarantuno! Poi è cominciato il buio, e quello non so contarlo.»   Riportala al rione",
			"good":{"love":8,"find":true,"mark":["pinuccia_salva"],"say":"Pinuccia è a casa • I lumi sono quarantadue: uno era il tuo"},"bad":{"say":"Pinuccia è tornata da sola • Ha contato anche i passi"}},
		"candela":{"kind":"air","time":240.,"at":[],"begin":"Una donna passa sulla strada con una candela spenta, riparandola dal vento","good":{}},
	}
	HIDDEN = [
		["Il salvadanaio del ponte",Vector2(21.,23.),"Raccogli",{"coins":30},"Trenta corone in un calzino, sotto una pietra • Il calzino lo lasci: è caldo","Vicino all’acqua, a ponente di Rivastorta, una pietra è stata spostata spesso"],
		["Il sasso del pescatore",Vector2(50.6,22.6),"Siediti",{"heal":60,"fame":1},"Un sasso con la forma di chi ci si è seduto per quarant’anni • Ti sta un po’ largo","Sulla riva a levante c’è un sasso più comodo degli altri"],
		["Il muro delle altezze",Vector2(26.,-29.),"Leggi",{"love":2,"fame":1},"Tacche col nome accanto, sempre più in alto • L’ultima è così alta che è uno scherzo, o un albero","A nord del borgo un muretto porta i nomi di chi cresceva"],
		["La bisaccia del postino",Vector2(-43.,41.6),"Apri",{"tonics":2},"Due tonici e una lettera per «chi trova» • «Bravo», dice","Oltre il ponte, verso ponente, il fiume ha restituito una bisaccia"],
		["Il nido della gazza",Vector2(57.,-31.),"Raccogli",{"find":true},"Bottoni, un cucchiaio, un anello vero • Ti lascia scegliere, poi ti insegue lo stesso","Sul pianoro sopra il borgo una gazza tiene bottega"],
		["La pietra di confine",Vector2(58.,-8.),"Osserva",{"fame":2,"reveal":[Vector2(20,5),50.]},"«DI QUA: BORGO. DI LÀ: SI VEDRÀ.» • Sotto, un’altra mano: «Visto. Sono tornato.»","Sul pianoro, prima dei campi, c’è una pietra che dà indicazioni sincere"],
	]
	HERBS = [Vector2(18.,18.),Vector2(20.,8.),Vector2(48.,17.),Vector2(53.,20.),Vector2(45.,2.),Vector2(27.,1.),Vector2(23.,-12.),Vector2(25.,-24.),Vector2(16.,-34.),Vector2(36.,-29.),Vector2(55.,-22.),Vector2(-17.,43.),Vector2(-40.,46.),Vector2(-48.,48.)]
	NOTES = ["Oltre il guado Ser Cauto presta denaro su pegno, e in pegno prende ricordi. Si può vincere con la forza, forzare i tre bauli, o riscattare il primo pegno della bottega: il suo.","I bauli sono aperti e metà degli esattori è tornata a casa. Ser Cauto resta.","Il Banco dei Pegni è chiuso. A Rivastorta ognuno si riprende le sue cose, e qualcuna in più.","Dove c’era il Banco si restituisce e basta: Remigio tiene lo sportello.","Il nipote di Ser Cauto ha riaperto il Banco oltre il guado."]
	learn(preload("res://borgo_vita_testi.gd"))

func within(p: Vector3) -> bool:
	return p.x<=63. and p.z>-47. and p.z<62. and (p.x>-20. or p.z>38. and p.x>-54.)

# The story has rites and duels of its own along the road. While one of them is
# being fought nobody of this land joins in, and whoever is far away withdraws.
func settle(g):
	var here: Vector3 = g.hero.position
	# Whoever has only just arrived learns to fight with the enemies of the road.
	if g.stage<1:
		return
	# The night of the three banners is called on the road, by whoever steps in.
	if g.land.sides.war in [1,2] and here.z<36. and here.x<10.:
		for key in g.foes.keys():
			if mine(key) and not g.foes[key].alert:
				g.land.road.remove(g,key)
		return
	if not g.foes.keys().any(func(k): return not mine(k) and busy(g.foes[k],here)):
		super(g)
		return
	for key in g.foes.keys():
		if mine(key) and not g.foes[key].alert and g.foes[key].actor.position.distance_to(here)>24.:
			g.land.road.remove(g,key)

# The guardians of the story have no rest to be woken from: near is enough.
func busy(foe,here: Vector3) -> bool:
	var gap: float = foe.actor.position.distance_to(here)
	return gap<34. and foe.alert if "alert" in foe else gap<20.

# The road keeps the light it always had, the lane and the bank live by hours.
func daylight(p: Vector3) -> float:
	return day*(smoothstep(10.,17.,p.x) if p.z<36. else 0.)+day*smoothstep(-11.,-20.,p.x)

# In the fog, far from every lamp, one forgets the way.
func astray(g) -> bool:
	if event!="nebbia" or g.panel or g.duel.fighting:
		return false
	var here := flat(g.hero.position)
	if LAMPS.any(func(p): return p.distance_to(here)<NEAR_LAMP) or here.distance_to(hearth)<NEAR_LAMP or here.distance_to(BANK)<14.:
		return false
	return not land.lamps.any(func(p): return Vector2(p.x,p.z).distance_to(here)<NEAR_LAMP)

func moments(g,dt: float):
	if not astray(g):
		dark = 0.
		return
	dark += dt
	if dark>5.5:
		dark = 1.
		g.health = maxi(1,g.health-4)
		g.skin.wound = .4
		g.say("Per un momento non ricordi da che parte stavi andando")

func order(g) -> String:
	return "Raggiungi un lume: la nebbia ti confonde" if calm(g) and astray(g) and dark>1.5 else super(g)
