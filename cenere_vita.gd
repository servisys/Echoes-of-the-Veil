extends "res://contrada.gd"

# The living ash lands, on both sides of the grave road: a foundry that melts
# bells into masks, a village of glass, a king without a face. The data of
# contrada.gd; the words are in cenere_vita_testi.gd, what is seen in
# cenere_vita_scena.gd.
const Ground = preload("res://cenere_terra.gd")
const WORKS := Vector2(-112,-86)

func _init():
	id = "cenere"
	title = "Terre di Cenere"
	icon = "fire"
	tint = "a04a26"
	first = 21000
	zone = "cenere"
	hearth = Vector2(211.,-101.4)
	day = .5
	herb_name = "fiore di cenere"
	TAKEN = [27]
	KIN = [31]
	FORT = {"name":"Fonderia","at":WORKS,"stores":[Vector2(-121.6,-86.4),Vector2(-101.8,-85.2),Vector2(-117.4,-79.6)],"verb":"Squarcia il mantice","count":"mantici",
		"burnt":"Un mantice in meno • %d su 3","weak":"Il forno non respira più • Metà degli uomini se ne va, Ilario resta","build":1200.,"peace":1500.,"story":"fonderia","again":"ritorno",
		"back":"Una colonna di fumo a ovest • Qualcuno ha riacceso la fonderia","defended":"Il forno è spento per la seconda volta","song":["Colata lunga",3]}
	BLOWS = [
		["fan",false,5.2,0.,1.05,false,"Mestolata • Passa alle spalle"],
		["ring",true,3.1,0.,1.1,true,"Rovescia il crogiolo • Esci: resterà sbilanciato"],
		["ring",false,7.6,2.8,1.3,false,"Vampata • Entra accanto a lui"],
	]
	STUCK_WORD = "Il crogiolo è vuoto • Ilario è scoperto: colpisci!"
	SECOND = {"say":"Ilario • «Se il forno muore, brucia tutto con lui!»   Non fermarti: il fuoco cade dove sei",
		"call":[[Foe.BLADE,Vector2(-3.,2.),"Fornaciaio",Beast.BURNER],[Foe.BLADE,Vector2(3.,2.),"Fornaciaio",Beast.BURNER]],"pools":1,"rain":4.2,"word":"Via dal bronzo fuso"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-111.6,-84.6),"unico","held",[],"Ilario Mantice",Beast.FOUNDER,1],
		[1,Foe.HEAD,Vector2(-105.6,-83.),"banditi","held",[],"Capo dei mantici",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-117.6,-83.),"banditi","held",[],"Fornaciaio",Beast.BURNER],
		[3,Foe.SINGER,Vector2(-108.2,-87.),"banditi","held",[],"Colatrice",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-120.,-89.4),"banditi","full",[],"Fornaciaio",Beast.BURNER],
		[5,Foe.BLADE,Vector2(-103.2,-87.6),"banditi","full",[],"Fornaciaio",Beast.BURNER],
		[6,Foe.BLADE,Vector2(-113.6,-78.6),"banditi","full",[],"Fornaciaio",Beast.BURNER],
		# West: dunes, wolves, and whoever was buried in a hurry.
		[100,Foe.PREY,Vector2(-72.,-99.),"predatore","",[Vector2(-72,-99),Vector2(-84,-108),Vector2(-66,-110)],"Lupo di cenere",Beast.WOLF],
		[101,Foe.PREY,Vector2(-75.4,-101.),"predatore","",[Vector2(-75,-101),Vector2(-86,-105),Vector2(-69,-108)],"Lupo di cenere",Beast.WOLF],
		[102,Foe.PREY,Vector2(-70.,-103.),"predatore","night",[Vector2(-70,-103),Vector2(-80,-111),Vector2(-64,-106)],"Lupo di cenere",Beast.WOLF],
		[110,Foe.BURIED,Vector2(-32.,-92.),"velo","",[],"Sepolto in fretta"],
		[111,Foe.BURIED,Vector2(-36.4,-96.),"velo","",[],"Sepolto in fretta"],
		[120,Foe.BURIED,Vector2(-222.,-124.),"velo","",[],"Fante della trincea"],
		[121,Foe.BURIED,Vector2(-245.4,-122.4),"velo","",[],"Fante della trincea"],
		[122,Foe.SINGER,Vector2(-246.8,-112.),"velo","night",[],"Vivandiera",Beast.WEEPER],
		[130,Foe.BLADE,Vector2(-150.,-96.),"banditi","held",[Vector2(-150,-96),Vector2(-160,-90)],"Cercatore di bronzo",Beast.TOLL],
		[131,Foe.HEAD,Vector2(-153.,-93.),"banditi","held",[Vector2(-153,-93),Vector2(-163,-87)],"Caposquadra",Beast.CHIEF],
		[200,Foe.PREY,Vector2(-208.,-76.),"unico","-fuliggine_morta -fuliggine_viva fuliggine<1",[Vector2(-208,-76),Vector2(-218,-82),Vector2(-202,-84)],"Madre Fuliggine",Beast.ALPHA,3,[Ranks.FURY,Ranks.BLOOD]],
		# East: broken ground, and those who still queue for a mask.
		[140,Foe.BURIED,Vector2(74.,-98.),"velo","",[],"Sepolto in fretta"],
		[141,Foe.BURIED,Vector2(80.,-101.),"velo","night",[],"Sepolto in fretta"],
		[150,Foe.BLADE,Vector2(130.,-104.),"velo","",[Vector2(130,-104),Vector2(137,-110)],"Questuante",Beast.FALLEN],
		[151,Foe.SINGER,Vector2(134.,-101.),"velo","",[],"Chi chiede una faccia",Beast.WEEPER],
		[160,Foe.PREY,Vector2(178.,-116.),"predatore","",[Vector2(178,-116),Vector2(188,-122),Vector2(172,-124)],"Lupo di cenere",Beast.WOLF],
		[161,Foe.PREY,Vector2(181.,-119.),"predatore","night",[Vector2(181,-119),Vector2(191,-120),Vector2(174,-121)],"Lupo di cenere",Beast.WOLF],
		[170,Foe.BURIED,Vector2(276.,-101.),"velo","",[],"Lapicida"],
		[171,Foe.BURIED,Vector2(282.,-97.),"velo","",[],"Lapicida"],
		[600,Foe.HEAD,Vector2(-111.6,-84.6),"unico","again",[],"Il nuovo capoforno",Beast.FOUNDER,1],
		[601,Foe.BLADE,Vector2(-117.6,-83.),"unico","again",[],"Fornaciaio",Beast.BURNER],
		[602,Foe.SINGER,Vector2(-107.,-86.),"unico","again",[],"Colatrice",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-104.6,-83.),"unico","again",[],"Fornaciaio",Beast.BURNER],
	]
	EVENTS = {
		"pioggia":{"kind":"air","time":130.,"mist":.75,"at":[],"begin":"Comincia a piovere cenere • Si vede poco, e ti vedono meno","good":{"say":"La pioggia di cenere è passata"},"sound":"wind"},
		"lupi":{"kind":"foes","time":170.,"at":[Vector2(190.,-95.),Vector2(232.,-97.)],"begin":"Ululati vicino al villaggio di vetro • Le guardie sono in due","foes":[[Foe.PREY,Vector2.ZERO,"Lupo affamato",Beast.WOLF],[Foe.PREY,Vector2(2.4,1.),"Lupo affamato",Beast.WOLF],[Foe.PREY,Vector2(-1.6,2.),"Lupo affamato",Beast.WOLF]],
			"good":{"love":5,"coins":20,"say":"Le guardie abbassano le lance • Il villaggio è salvo"},"bad":{"love":-2,"say":"I lupi se ne vanno con le provviste di due giorni"},"sound":"howl"},
		"fenditura":{"kind":"foes","time":200.,"if":"","at":[Vector2(150.,-92.)],"begin":"La terra si apre vicino alla Fenditura • Qualcosa ne esce","foes":[[Foe.BURIED,Vector2.ZERO,"Nato dalla brace",Beast.BURNER],[Foe.BURIED,Vector2(3.,1.),"Nato dalla brace",Beast.BURNER],[Foe.SINGER,Vector2(1.,-2.),"Voce sotterranea",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"La crepa si richiude"},"bad":{"say":"La crepa si richiude da sola, sazia"},"pitch":.5},
		"convoglio":{"kind":"foes","time":180.,"at":[Vector2(82.,-88.),Vector2(-136.,-77.)],"prop":"carro","begin":"Un carro è fermo sulla strada • Gli tolgono le campane, e non solo quelle","foes":[[Foe.BLADE,Vector2(2.,1.),"Predone",Beast.TOLL],[Foe.BLADE,Vector2(-2.,1.),"Predone",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Capo dei predoni",Beast.CHIEF]],
			"good":{"love":5,"coins":45,"mark":["carro_salvo"],"say":"Il carrettiere ti riempie la borsa e scappa"},"bad":{"love":-2,"say":"Il carro è vuoto"}},
		"lucetta":{"kind":"lost","time":260.,"who":"lucetta","at":[Vector2(243.,-90.),Vector2(182.,-96.)],"home":Vector2(211,-100),"begin":"Dal villaggio di vetro chiamano Lucetta • Nessuno risponde","found":"Lucetta • «Ho seguito uno senza faccia. Era gentile.»   Riportala al pozzo",
			"good":{"love":8,"find":true,"mark":["lucetta_salva"],"say":"Lucetta è a casa • Tutti la sgridano, tutti la abbracciano"},"bad":{"say":"Lucetta è tornata da sola • Non dice dove è stata"}},
		"pellegrina":{"kind":"air","time":240.,"at":[],"begin":"Qualcuno cammina da solo sulla strada delle lapidi, verso est","good":{}},
	}
	HIDDEN = [
		["La cassetta del fuochista",Vector2(-124.2,-98.4),"Scava",{"coins":35,"tonics":1},"Sotto la cenere, la cassetta del fuochista • Tre paghe mai spese","C’è una cassetta sepolta dietro la fonderia, verso ponente"],
		["Il sasso con le tacche",Vector2(-52.4,-92.6),"Osserva",{"fame":2,"reveal":[Vector2(-60,-100),30.]},"Un sasso con dodici tacche • Qualcuno ha contato i giorni, e poi ha smesso","Sul sentiero dello scalpellino c’è un sasso che conta"],
		["La fiasca sotto le croci",Vector2(-240.4,-126.),"Raccogli",{"tonics":2},"Due fiasche, legate insieme • «Per chi torna»","Nella trincea qualcuno ha lasciato da bere, dietro le croci"],
		["La culla di vetro",Vector2(221.6,-108.8),"Osserva",{"find":true,"love":3},"Una culla, colata intera nel vetro • Dentro, un dono mai dato","Dietro la casa più a est del villaggio c’è una culla"],
		["Il posto del re",Vector2(303.8,-109.6),"Siediti",{"fame":3,"heal":40},"Da qui il colosso guardava la strada • Resti un poco","Vicino al colosso c’è una pietra dove si sta bene seduti"],
		["Il chiodo del campanaro",Vector2(98.6,-111.),"Raccogli",{"find":true},"Un chiodo lungo un braccio, e quello che reggeva","Davanti alla chiesa cerca il chiodo del campanaro"],
	]
	HERBS = [Vector2(-28.,-74.),Vector2(-58.,-90.),Vector2(-88.,-94.),Vector2(-140.,-82.),Vector2(-172.,-92.),Vector2(-200.,-100.),Vector2(-270.,-94.),Vector2(34.,-88.),Vector2(88.,-84.),Vector2(118.,-98.),Vector2(150.,-112.),Vector2(186.,-104.),Vector2(236.,-106.),Vector2(262.,-96.),Vector2(290.,-100.)]
	NOTES = ["A ovest la fonderia cola maschere con il bronzo delle campane. Si può prendere con la forza, spegnere mantice per mantice, o far suonare l’ultima campana.","Senza mantici metà degli uomini se n’è andata. Ilario Mantice resta.","La fonderia è spenta. Chi ci lavorava sta tornando a casa.","Alla fonderia si colano di nuovo campane, e al villaggio di vetro i tetti stanno su.","Qualcuno ha riacceso il forno della fonderia."]
	learn(preload("res://cenere_vita_testi.gd"))

func within(p: Vector3) -> bool:
	return Ground.within(p)

# The sky of the ash stays heavy: the hours are seen, never quite clear.
func daylight(p: Vector3) -> float:
	return day*smoothstep(16.,34.,absf(p.x))*smoothstep(Ground.NEAR+1.,Ground.NEAR-8.,p.z)
