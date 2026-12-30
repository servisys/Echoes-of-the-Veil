extends "res://lontana.gd"

# The living Nevi Mute: the whispering village by day and by night, a quarry
# where frozen words are cut and sold, a word that no mouth can say. The data
# of contrada.gd, from the middle of the land; the words are in
# nevi_vita_testi.gd, what is seen in nevi_vita_scena.gd.
const Land = preload("res://nevi_terra.gd")
# While the mountain listens, whoever runs brings ice down on themselves.
var noise := 0.

func _init():
	settle_down(1)
	id = "nevi"
	title = "Nevi Mute"
	icon = "snowflake"
	tint = "5a7fa8"
	first = 24000
	zone = "nevi"
	hearth = Vector2(-91.5,53.6)
	quiet = Land.CHOIR
	herb_name = "bucaneve muto"
	FORT = {"name":"Cava delle Voci","at":Land.QUARRY,"stores":[Vector2(99.,90.),Vector2(117.,89.),Vector2(110.,74.)],"verb":"Spezza la cassa","count":"casse",
		"burnt":"Una cassa di parole aperta • %d su 3","weak":"Le parole sono scappate • Metà dei cavatori ha sentito la voce di casa e se n’è andata, Ser Ottavio resta","build":1200.,"peace":1500.,"story":"parole","again":"ritorno_nevi",
		"back":"Un rumore di seghe, piano, da levante • Tagliano di nuovo","defended":"La cava tace per la seconda volta","song":["Fate silenzio",3]}
	BLOWS = [
		["ring",true,3.3,0.,1.2,true,"Piccone a terra • Esci: resterà piantato nel ghiaccio"],
		["fan",false,5.5,0.,1.1,false,"Sega larga • Passa alle spalle"],
		["ring",false,8.,3.,1.35,false,"Cerchio di schegge • Entra accanto a lui"],
	]
	STUCK_WORD = "Il piccone è nel ghiaccio • Ottavio è scoperto: colpisci!"
	SECOND = {"say":"Ottavio • «Silenzio, ho detto!»   Il ghiaccio gli risponde: non fermarti",
		"call":[[Foe.SINGER,Vector2(-3.4,2.),"Voce venduta",Beast.WEEPER],[Foe.BURIED,Vector2(3.4,2.),"Chi dormiva nel blocco"]],"pools":1,"rain":7.,"cold":true,"word":"Via dal ghiaccio che cade"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(107.,83.),"unico","held",[],"Ser Ottavio Cavavoci",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(114.,80.),"banditi","held",[],"Capocava",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(101.,86.),"banditi","held",[],"Tagliaparole",Beast.TOLL],
		[3,Foe.SINGER,Vector2(111.,88.),"banditi","held",[],"Chi prova la merce",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(98.,79.),"banditi","full",[],"Tagliaparole",Beast.TOLL],
		[5,Foe.BLADE,Vector2(118.,84.),"banditi","full",[],"Tagliaparole",Beast.TOLL],
		[6,Foe.BLADE,Vector2(106.,94.),"banditi","full",[],"Tagliaparole",Beast.TOLL],
		[100,Foe.PREY,Vector2(-62.,68.),"predatore","night",[Vector2(-62,68),Vector2(-56,74)],"Lupo senza voce",Beast.WOLF],
		[101,Foe.PREY,Vector2(-59.,72.),"predatore","night",[Vector2(-59,72),Vector2(-64,64)],"Lupo senza voce",Beast.WOLF],
		[110,Foe.BLADE,Vector2(60.,65.),"banditi","held",[Vector2(60,65),Vector2(72,54)],"Portatore di blocchi",Beast.TOLL],
		[111,Foe.HEAD,Vector2(56.,68.),"banditi","held",[Vector2(56,68),Vector2(68,57)],"Chi conta le sillabe",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(-84.,14.),"velo","",[],"Dormiente inquieto"],
		[121,Foe.BURIED,Vector2(-78.,9.),"velo","",[],"Dormiente inquieto"],
		[130,Foe.PREY,Vector2(-28.,-44.),"predatore","",[Vector2(-28,-44),Vector2(-20,-38)],"Strige bianca",Beast.STRIGE],
		[131,Foe.PREY,Vector2(-24.,-48.),"predatore","",[Vector2(-24,-48),Vector2(-30,-38)],"Strige bianca",Beast.STRIGE],
		[140,Foe.BLADE,Vector2(-142.,2.),"velo","",[Vector2(-142,2),Vector2(-134,10)],"Corista disperso",Beast.FALLEN],
		[141,Foe.SINGER,Vector2(-146.,5.),"velo","",[],"Chi tiene la nota",Beast.WEEPER],
		[150,Foe.BURIED,Vector2(28.,-88.),"velo","",[],"Chi scendeva in chiesa"],
		[151,Foe.SINGER,Vector2(33.,-94.),"velo","",[],"Chi tiene la nota",Beast.WEEPER],
		[160,Foe.PREY,Vector2(120.,-84.),"predatore","",[Vector2(120,-84),Vector2(130,-86)],"Lupo delle canne",Beast.WOLF],
		[161,Foe.PREY,Vector2(124.,-88.),"predatore","",[Vector2(124,-88),Vector2(134,-82)],"Lupo delle canne",Beast.WOLF],
		[162,Foe.PREY,Vector2(127.,-80.),"predatore","night",[Vector2(127,-80),Vector2(137,-88)],"Lupo delle canne",Beast.WOLF],
		[170,Foe.BLADE,Vector2(-172.,66.),"velo","",[Vector2(-172,66),Vector2(-164,72)],"Boscaiolo di ghiaccio",Beast.FALLEN],
		[171,Foe.BURIED,Vector2(-166.,60.),"velo","",[],"Chi si perse nel bosco"],
		[200,Foe.PREY,Vector2(44.,-34.),"unico","",[Vector2(44,-34),Vector2(36,-22)],"La Civetta Muta",Beast.MOTHER,3,[Ranks.BLOOD,Ranks.FURY]],
		[600,Foe.HEAD,Vector2(107.,83.),"unico","again",[],"Il nuovo padrone della cava",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(101.,86.),"unico","again",[],"Tagliaparole",Beast.TOLL],
		[602,Foe.SINGER,Vector2(111.,88.),"unico","again",[],"Chi prova la merce",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(114.,80.),"unico","again",[],"Tagliaparole",Beast.TOLL],
	]
	EVENTS = {
		"ascolto":{"kind":"air","time":95.,"mist":.7,"at":[],"begin":"La montagna sta ascoltando • Cammina, non correre","good":{"say":"La montagna ha sentito abbastanza","love":1},"sound":"echo","pitch":.4},
		"lupi":{"kind":"foes","time":170.,"at":[Vector2(-64.,56.),Vector2(-90.,28.)],"begin":"Al paese tutti indicano la stessa porta • Lupi","foes":[[Foe.PREY,Vector2.ZERO,"Lupo senza voce",Beast.WOLF],[Foe.PREY,Vector2(2.4,1.),"Lupo senza voce",Beast.WOLF],[Foe.PREY,Vector2(-1.6,2.),"Lupo senza voce",Beast.WOLF]],
			"good":{"love":5,"coins":30,"say":"I lupi se ne vanno • In paese battono le mani, con i guanti"},"bad":{"love":-2,"say":"I lupi hanno preso due pecore • Nessuno ha gridato"},"sound":"cloth"},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(20.,78.),Vector2(-34.,64.),Vector2(56.,-28.)],"prop":"carro","begin":"Una slitta carica di blocchi attraversa la neve • Dentro il ghiaccio qualcuno parla","foes":[[Foe.BLADE,Vector2(2.6,1.),"Portatore di blocchi",Beast.TOLL],[Foe.BLADE,Vector2(-2.6,1.),"Portatore di blocchi",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Compratore del Vespro",Beast.CHIEF]],
			"good":{"love":7,"coins":45,"mark":["carico_perso"],"say":"I blocchi si aprono • Trenta voci dicono grazie, ognuna a modo suo"},"bad":{"love":-3,"say":"La slitta è passata • Qualcuno, lontano, ha comprato una ninna nanna"}},
		"coro":{"kind":"foes","time":200.,"at":[Vector2(116.,30.),Vector2(-104.,96.),Vector2(-52.,54.)],"begin":"Una nota sola, tenuta troppo a lungo • Viene da qualcuno in cammino","foes":[[Foe.SINGER,Vector2.ZERO,"Chi non riprende fiato",Beast.WEEPER],[Foe.BURIED,Vector2(2.4,1.),"Chi lo segue"],[Foe.BURIED,Vector2(-2.,1.6),"Chi lo segue"]],
			"good":{"love":4,"herbs":2,"tonics":1,"say":"La nota finisce • Era un la"},"bad":{"say":"La nota si allontana, sempre uguale"},"pitch":.6},
		"cecco":{"kind":"lost","time":260.,"who":"cecco","at":[Vector2(-42.,60.),Vector2(-126.,78.)],"home":Vector2(-93.,55.),"begin":"Amalia scrive un nome sulla lavagna, in grande • Cecco non è tornato","found":"Cecco • «Volevo gridare lontano. Così non cadeva su nessuno.»   Riportalo in paese",
			"good":{"love":8,"find":true,"mark":["cecco_salvo"],"say":"Cecco è a casa • Sulla lavagna qualcuno disegna un cuore storto"},"bad":{"say":"Cecco è tornato da solo • Ha gridato in un guanto"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Un uomo con una scala attraversa la neve verso il paese","good":{}},
	}
	HIDDEN = [
		["Il guanto pieno",Vector2(-54.,30.),"Raccogli",{"coins":60,"tonics":1},"Un guanto da uomo, pieno di corone • «Per il ritorno»","Tra il paese e il lago c’è un guanto che non è vuoto"],
		["La risata sepolta",Vector2(-6.,-40.),"Scava",{"heal":80,"love":2},"Una risata intera, di cinquant’anni fa • Ti scalda fino ai piedi","Dove la pista gira verso le canne qualcuno rise così forte che cadde in un pezzo solo"],
		["La corda del campanaro",Vector2(54.,-112.),"Raccogli",{"find":true},"Una corda tagliata di netto • Nel nodo c’era qualcosa","A levante del priorato c’è una corda senza campana"],
		["Il binocolo della vedetta",Vector2(-150.,-74.),"Osserva",{"fame":1,"reveal":[Vector2(-140,-60),50.]},"Le lenti sono intere • Vedi tutto il ghiaione, e chi ci dorme","Chi stava di vedetta sul ghiaione ha lasciato gli occhi lassù"],
		["La cassa del trovarobe",Vector2(170.,70.),"Apri",{"find":true},"Costumi da coro, taglia bambino • In una manica c’è un anello","Dietro al coro c’è la cassa dei costumi"],
		["La panca calda",Vector2(-58.,112.),"Siediti",{"tonics":2},"Sotto la panca, due fiaschette • Chi le ha messe sapeva che saresti stato stanco","Sul giro lungo a mezzogiorno del paese c’è una panca"],
	]
	HERBS = [Vector2(-72.,44.),Vector2(-60.,58.),Vector2(-44.,52.),Vector2(-112.,92.),Vector2(-140.,92.),Vector2(-96.,20.),Vector2(-120.,16.),Vector2(-60.,-14.),Vector2(-18.,-22.),Vector2(34.,-28.),Vector2(70.,-10.),Vector2(92.,16.),Vector2(40.,72.),Vector2(6.,88.),Vector2(-60.,134.),Vector2(12.,-74.)]
	NOTES = ["A levante del lago c’è una cava dove tagliano le parole gelate e le vendono. Ser Ottavio la comanda. Si può chiudere con la forza, cassa per cassa, o con la parola che Ottavio non ha mai detto.","Le casse sono aperte e metà dei cavatori se n’è andata. Ser Ottavio resta.","La cava è ferma. In paese c’è un uomo che tagliava parole e adesso le restituisce.","Dove c’era la cava si va ad ascoltare chi non c’è più. Si entra uno alla volta.","Alla cava si sentono di nuovo le seghe."]
	learn(preload("res://nevi_vita_testi.gd"))

# The mountain listens: walking is safe, running calls the ice down.
func moments(g,dt: float):
	if event!="ascolto" or g.duel.fighting or g.panel:
		noise = 0.
		return
	noise = clampf(noise+(dt*.45 if g.pace>.5 and g.travel().length()>.1 else -dt*.6),0.,1.)
	if noise>=1.:
		noise = .35
		g.say("Troppo rumore • Spostati!")
		Foley.play(g.land,"echo",-3.,.5)
		spill(g,g.hero.position+g.facing*2.,1.3,2.5)
