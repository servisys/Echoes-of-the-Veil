extends "res://contrada.gd"

# The living salt lands behind the Passo del Sale: mills that grind whoever
# looked back, a hamlet that digs out its own doors, a sea to be asked. The
# data of contrada.gd; the words are in sale_vita_testi.gd, what is seen in
# sale_vita_scena.gd.
const Ground = preload("res://sale_terra.gd")
const YARD := Vector2(-117,168.6)
# The wind of the salt: seconds between two gusts, the warning, the gust.
const LULL := 13.
const WARN := 1.8
const GUST := 1.5
var gust := LULL
var stung := false

func _init():
	id = "sale"
	title = "Terre del Sale"
	icon = "waves"
	tint = "6f8fa0"
	first = 22000
	zone = "sale"
	hearth = Vector2(-233.4,165.)
	day = .85
	herb_name = "fiore di sale"
	TAKEN = [39,41]
	KIN = []
	FORT = {"name":"Cataste bianche","at":YARD,"stores":[Vector2(-126.4,168.4),Vector2(-108.4,170.),Vector2(-119.,162.6)],"verb":"Spezza la macina","count":"macine",
		"burnt":"Una macina in meno • %d su 3","weak":"Le macine tacciono • Metà degli uomini se ne va, Bianca Pesamorti resta","build":1200.,"peace":1500.,"story":"macine","again":"ritorno_sale",
		"back":"Un rumore di pietra su pietra, a est • Le macine girano di nuovo","defended":"Le macine sono ferme per la seconda volta","song":["Il conto finale",3]}
	BLOWS = [
		["ring",false,7.8,3.,1.3,false,"Giro di stadera • Entra accanto a lei"],
		["fan",false,5.,0.,1.05,false,"Contrappeso • Passa alle spalle"],
		["ring",true,2.9,0.,1.1,true,"Getta il peso • Esci: resterà senza arma"],
	]
	STUCK_WORD = "La stadera è piantata nel sale • Bianca è scoperta: colpisci!"
	SECOND = {"say":"Bianca • «Pesatelo vivo!»   Due dei sacchi si alzano in piedi",
		"call":[[Foe.BLADE,Vector2(-3.,2.),"Mezzo macinato",Beast.SALT],[Foe.SINGER,Vector2(3.4,2.),"Chi era qualcuno",Beast.WEEPER]],"pools":2,"cold":true,"word":"Via dal sale vivo"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-117.,167.6),"unico","held",[],"Bianca Pesamorti",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(-111.,166.4),"banditi","held",[],"Capo delle macine",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-122.6,166.),"banditi","held",[],"Gabelliere del sale",Beast.TOLL],
		[3,Foe.SINGER,Vector2(-113.2,171.6),"banditi","held",[],"Contabile",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-126.6,171.6),"banditi","full",[],"Gabelliere del sale",Beast.TOLL],
		[5,Foe.BLADE,Vector2(-108.,166.),"banditi","full",[],"Gabelliere del sale",Beast.TOLL],
		[6,Foe.BLADE,Vector2(-117.4,160.),"banditi","full",[],"Gabelliere del sale",Beast.TOLL],
		# West: pans, statues, dogs that learnt to wait.
		[100,Foe.PREY,Vector2(-92.,147.),"predatore","",[Vector2(-92,147),Vector2(-98,140),Vector2(-86,142)],"Cane di sale",Beast.WOLF],
		[101,Foe.PREY,Vector2(-95.,144.),"predatore","",[Vector2(-95,144),Vector2(-100,148),Vector2(-88,139)],"Cane di sale",Beast.WOLF],
		[102,Foe.PREY,Vector2(-89.,141.),"predatore","night",[Vector2(-89,141),Vector2(-97,138),Vector2(-94,149)],"Cane di sale",Beast.WOLF],
		[110,Foe.BURIED,Vector2(-168.,172.),"velo","",[],"Chi si è voltato",Beast.SALT],
		[111,Foe.BURIED,Vector2(-172.,168.),"velo","",[],"Chi si è voltato",Beast.SALT],
		[112,Foe.BURIED,Vector2(-160.,170.),"velo","night",[],"Chi si è voltato",Beast.SALT],
		[120,Foe.BLADE,Vector2(-160.,148.),"banditi","held",[Vector2(-160,148),Vector2(-172,146)],"Cercatore di statue",Beast.TOLL],
		[121,Foe.HEAD,Vector2(-163.,145.),"banditi","held",[Vector2(-163,145),Vector2(-175,143)],"Caposquadra",Beast.CHIEF],
		[130,Foe.BURIED,Vector2(-262.,164.),"velo","",[],"Invitato in ritardo",Beast.SALT],
		[131,Foe.SINGER,Vector2(-266.,168.),"velo","",[],"Damigella",Beast.WEEPER],
		[200,Foe.PREY,Vector2(-258.,142.),"unico","",[Vector2(-258,142),Vector2(-268,140),Vector2(-250,146)],"Il Cane di Sale",Beast.ALPHA,3,[Ranks.ARMOUR,Ranks.FURY]],
		# East: badlands, bones, monks who sleep.
		[140,Foe.BURIED,Vector2(86.,142.),"velo","",[],"Carrettiere",Beast.SALT],
		[141,Foe.BURIED,Vector2(90.,145.),"velo","",[],"Carrettiere",Beast.SALT],
		[150,Foe.PREY,Vector2(166.,142.),"predatore","",[Vector2(166,142),Vector2(174,140),Vector2(158,144)],"Cane dei calanchi",Beast.WOLF],
		[151,Foe.PREY,Vector2(169.,145.),"predatore","",[Vector2(169,145),Vector2(177,143),Vector2(161,141)],"Cane dei calanchi",Beast.WOLF],
		[160,Foe.BLADE,Vector2(268.,162.),"velo","",[Vector2(268,162),Vector2(262,166)],"Converso che dorme",Beast.FALLEN],
		[161,Foe.SINGER,Vector2(271.,165.),"velo","",[],"Chi canta i turni",Beast.WEEPER],
		[170,Foe.BURIED,Vector2(212.,140.),"velo","",[],"Cercatore d’ossa"],
		[171,Foe.BURIED,Vector2(208.,137.),"velo","night",[],"Cercatore d’ossa"],
		[600,Foe.HEAD,Vector2(-117.,167.6),"unico","again",[],"Il nuovo pesatore",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(-122.6,166.),"unico","again",[],"Gabelliere del sale",Beast.TOLL],
		[602,Foe.SINGER,Vector2(-113.6,171.6),"unico","again",[],"Contabile",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-111.,166.4),"unico","again",[],"Gabelliere del sale",Beast.TOLL],
	]
	EVENTS = {
		"vento":{"kind":"air","time":120.,"mist":.6,"at":[],"begin":"Si alza il vento del sale • Quando chiama il tuo nome, fermati","good":{"say":"Il vento cala","love":1},"sound":"echo","pitch":.5},
		"cani":{"kind":"foes","time":170.,"at":[Vector2(-212.,165.),Vector2(-251.,157.)],"begin":"Latrati intorno al Borgo di sale • Qualcuno si è voltato","foes":[[Foe.PREY,Vector2.ZERO,"Cane affamato",Beast.WOLF],[Foe.PREY,Vector2(2.4,1.),"Cane affamato",Beast.WOLF],[Foe.PREY,Vector2(-1.6,2.),"Cane affamato",Beast.WOLF]],
			"good":{"love":5,"coins":25,"say":"I cani si allontanano • Il borgo riapre le finestre"},"bad":{"love":-2,"say":"I cani hanno preso le provviste"},"sound":"howl"},
		"risveglio":{"kind":"foes","time":200.,"at":[Vector2(-146.,158.),Vector2(110.,152.)],"begin":"Il sale scricchiola • Qualcuno si è svegliato male","foes":[[Foe.BURIED,Vector2.ZERO,"Svegliato male",Beast.SALT],[Foe.BURIED,Vector2(3.,1.),"Svegliato male",Beast.SALT],[Foe.HEAD,Vector2(1.,-2.),"Chi si è voltato per primo",Beast.TURNED]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"Tornano a riposare"},"bad":{"say":"Il sale li ricopre di nuovo"},"pitch":.6},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(-180.,158.),Vector2(80.,151.)],"prop":"carro","begin":"Un carro porta via quattro statue • Una muove le dita","foes":[[Foe.BLADE,Vector2(2.6,1.),"Ladro di statue",Beast.TOLL],[Foe.BLADE,Vector2(-2.6,1.),"Ladro di statue",Beast.TOLL],[Foe.HEAD,Vector2(0,3.4),"Chi paga a peso",Beast.CHIEF]],
			"good":{"love":7,"coins":40,"mark":["statue_salve"],"say":"Quattro persone chiedono da bere, tutte insieme"},"bad":{"love":-3,"say":"Il carro è arrivato alle macine"}},
		"gino":{"kind":"lost","time":260.,"who":"gino","at":[Vector2(-205.,164.),Vector2(-262.,154.)],"home":Vector2(-233.,167.),"begin":"Al Borgo di sale chiamano Gino • Gli rispondono in cinque, e nessuno è lui","found":"Gino • «Una statua faceva la mia voce. Meglio di me.»   Riportalo al fuoco",
			"good":{"love":8,"find":true,"mark":["gino_salvo"],"say":"Gino è a casa • Nerina lo sgrida con la voce di Rocca"},"bad":{"say":"Gino è tornato da solo • Per un giorno parla piano"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Un uomo cammina da solo tra le vasche • Non si volta","good":{}},
	}
	HIDDEN = [
		["La paga dell’ultimo giorno",Vector2(-82.8,177.8),"Scava",{"coins":40,"tonics":1},"Sotto la tettoia, la paga dell’ultimo giorno di lavoro • Nessuno è tornato a prenderla","Dietro le tettoie delle saline morte c’è una paga che aspetta"],
		["La bussola della barca",Vector2(-206.6,146.4),"Raccogli",{"fame":1,"reveal":[Vector2(-196,150),40.]},"Una bussola • Indica ancora il mare, a ovest e in basso","Tra le barche in secca una bussola segna ancora qualcosa"],
		["Il secondo anello",Vector2(-296.8,155.6),"Raccogli",{"find":true},"Un anello di sale, della misura giusta • Era il secondo","Alle nozze manca un anello, e non l’ha nessuno degli invitati"],
		["La fiaschetta del carovaniere",Vector2(70.4,141.),"Raccogli",{"tonics":2},"Due fiaschette piene, cucite nella tela • Si è voltato prima di bere","Vicino alla carovana ferma qualcuno ha nascosto da bere"],
		["Il dente della balena",Vector2(98.,157.6),"Osserva",{"find":true,"love":2},"Un dente lungo un braccio, inciso • «Tornate presto»","Davanti alla balena cerca un dente con una scritta"],
		["La cella vuota",Vector2(299.6,156.4),"Entra",{"fame":1,"heal":60},"Una cella senza porta, un giaciglio • Dormi un’ora che vale una notte","All’abbazia c’è una cella dove si dorme ancora bene"],
	]
	HERBS = [Vector2(-34.,146.),Vector2(-60.,158.),Vector2(-94.,161.),Vector2(-130.,154.),Vector2(-152.,166.),Vector2(-178.,164.),Vector2(-212.,172.),Vector2(-250.,164.),Vector2(-272.,160.),Vector2(36.,148.),Vector2(84.,156.),Vector2(118.,162.),Vector2(160.,162.),Vector2(214.,158.),Vector2(240.,166.),Vector2(262.,158.)]
	NOTES = ["Alle cataste bianche tre macine riducono in sale chi si è voltato. Si possono fermare con la forza, spezzare una a una, o fermare con una bilancia onesta.","Le macine sono spezzate e metà degli uomini se n’è andata. Bianca Pesamorti resta.","Le macine sono ferme. Al Borgo di sale qualcuno si è svegliato.","Alle cataste si raccoglie sale onesto, e si sveglia chi dorme.","Alle cataste bianche si macina di nuovo."]
	learn(preload("res://sale_vita_testi.gd"))

func within(p: Vector3) -> bool:
	return Ground.within(p) and absf(p.x)>Ground.CLIFF-1.

func daylight(p: Vector3) -> float:
	return day*smoothstep(26.,42.,absf(p.x))*smoothstep(Ground.NEAR-1.,Ground.NEAR+6.,p.z)

# The wind calls: whoever keeps walking when it does is bitten by the salt.
func moments(g,dt: float):
	if event!="vento":
		gust = LULL*.6
		return
	var was := gust
	gust -= dt
	if was>0. and gust<=0.:
		stung = false
		g.say("Il vento dice il tuo nome • Fermati")
		Foley.play(g.land,"whistle",-6.,.5)
	if gust<-WARN and not stung and not g.duel.fighting and (g.travel().length()>.1 or g.ride.active()):
		stung = true
		g.health = maxi(1,g.health-9)
		g.skin.wound = .6
		g.say("Ti sei mosso • Il sale morde")
	if gust<-WARN-GUST:
		if not stung:
			g.health = mini(100,g.health+4)
		gust = LULL
