extends "res://contrada.gd"

# The living Selva Alta: a village where a tree is planted for whoever is
# born, and a charcoal burner who burns those trees because they last as long
# as a life. The data of contrada.gd; the words are in selva_vita_testi.gd,
# what is seen in selva_vita_scena.gd, the ground in valle_terra.gd.
const Ground = preload("res://lande_terra.gd")
const KILN := Vector2(-282,-27)
var gust := 0.

func _init():
	id = "selva"
	title = "Selva Alta"
	icon = "tree"
	tint = "4a6a44"
	first = 27000
	zone = "alta"
	hearth = Vector2(-184.,-25.6)
	day = 1.
	herb_name = "muschio d’argento"
	TAKEN = [13]
	KIN = [12]
	FORT = {"name":"Carbonaia","at":KILN,"stores":[Vector2(-290.,-30.),Vector2(-281.,-35.),Vector2(-273.4,-30.)],"verb":"Soffoca la catasta","count":"cataste",
		"burnt":"Una catasta è spenta • %d su 3","weak":"Senza fumo hanno freddo anche loro • Metà dei carbonai se ne va, Elvio resta","build":1200.,"peace":1500.,"story":"carbonaia","again":"ritorno_selva",
		"back":"Fumo dritto a ponente • Qualcuno ha riacceso le cataste","defended":"Le cataste sono spente per la seconda volta","song":["Nona notte",3]}
	BLOWS = [
		["fan",false,4.8,0.,1.2,false,"Badilata di braci • Passa alle spalle"],
		["ring",true,2.9,0.,1.2,true,"Pianta la forca • Esci: resterà incastrata"],
		["ring",false,7.6,2.8,1.4,false,"Soffio della catasta • Entra accanto a lui"],
	]
	STUCK_WORD = "La forca è piantata nella terra • Elvio è scoperto: colpisci!"
	SECOND = {"say":"Elvio • «Allora bruciate anche voi. Piano, come loro.»   Le braci cadono dove ti fermi",
		"call":[[Foe.BLADE,Vector2(-3.,2.),"Carbonaio",Beast.BURNER]],"pools":1,"rain":7.,"word":"Via dalle braci"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-282.,-26.),"unico","held",[],"Elvio Nove Notti",Beast.FOUNDER,1],
		[1,Foe.HEAD,Vector2(-276.,-23.),"banditi","held",[],"Capocatasta",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-288.,-23.6),"banditi","held",[],"Carbonaio",Beast.BURNER],
		[3,Foe.SINGER,Vector2(-279.4,-29.6),"banditi","held",[],"Chi veglia il fumo",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-292.,-26.4),"banditi","full",[],"Carbonaio",Beast.BURNER],
		[5,Foe.BLADE,Vector2(-272.4,-26.4),"banditi","full",[],"Carbonaio",Beast.BURNER],
		[6,Foe.BLADE,Vector2(-285.4,-33.4),"banditi","full",[],"Carbonaio",Beast.BURNER],
		# Along the road, from the pines to the old oak.
		[100,Foe.PREY,Vector2(-160.,-32.),"predatore","night",[Vector2(-160,-32),Vector2(-154,-26)],"Lupo della selva",Beast.WOLF],
		[101,Foe.PREY,Vector2(-157.,-34.),"predatore","night",[Vector2(-157,-34),Vector2(-153,-30)],"Lupo della selva",Beast.WOLF],
		[110,Foe.BURIED,Vector2(-214.,12.),"velo","",[],"Boscaiolo mai tornato"],
		[111,Foe.BURIED,Vector2(-209.,14.),"velo","",[],"Boscaiolo mai tornato"],
		[112,Foe.SINGER,Vector2(-212.,16.),"velo","night",[],"Chi lo aspettava",Beast.WEEPER],
		[120,Foe.BLADE,Vector2(-226.,-34.),"banditi","held",[Vector2(-226,-34),Vector2(-232,-30)],"Tagliatore di frodo",Beast.TOLL],
		[121,Foe.HEAD,Vector2(-229.,-36.),"banditi","held",[Vector2(-229,-36),Vector2(-235,-32)],"Chi sceglie gli alberi",Beast.CHIEF],
		[130,Foe.PREY,Vector2(-274.,16.),"predatore","",[Vector2(-274,16),Vector2(-280,19)],"Strige dei pini",Beast.STRIGE],
		[131,Foe.PREY,Vector2(-278.,14.),"predatore","night",[Vector2(-278,14),Vector2(-272,19)],"Strige dei pini",Beast.STRIGE],
		[140,Foe.BURIED,Vector2(-318.,-8.),"velo","",[],"Radice che cammina",Beast.MOULD],
		[141,Foe.BURIED,Vector2(-314.,-5.),"velo","night",[],"Radice che cammina",Beast.MOULD],
		[200,Foe.PREY,Vector2(-322.,18.),"unico","",[Vector2(-322,18),Vector2(-316,20)],"Corteccia",Beast.ALPHA,2,[Ranks.ARMOUR,Ranks.BLOOD]],
		[600,Foe.HEAD,Vector2(-282.,-26.),"unico","again",[],"Il nuovo capocatasta",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(-288.,-23.6),"unico","again",[],"Carbonaio",Beast.BURNER],
		[602,Foe.SINGER,Vector2(-279.4,-29.6),"unico","again",[],"Chi veglia il fumo",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-276.,-23.),"unico","again",[],"Carbonaio",Beast.BURNER],
	]
	EVENTS = {
		"schianto":{"kind":"air","time":80.,"mist":.3,"at":[],"begin":"Il vento entra nella selva • I rami vecchi cadono: non restare dove scricchiola","good":{"say":"Il vento è passato • A terra c’è legna per tutti","love":1},"sound":"cloth","pitch":.5},
		"lupi":{"kind":"foes","time":170.,"at":[Vector2(-203.,-24.),Vector2(-164.,-24.)],"begin":"Ululati vicino a Ceppovivo • Hanno sentito odore di zuppa","foes":[[Foe.PREY,Vector2.ZERO,"Lupo affamato",Beast.WOLF],[Foe.PREY,Vector2(2.4,1.),"Lupo affamato",Beast.WOLF]],
			"good":{"love":5,"coins":15,"say":"I lupi tornano nel folto • Cosimo ti tiene da parte una scodella"},"bad":{"love":-2,"say":"I lupi se ne vanno con la pentola"},"sound":"howl"},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(-248.,7.),Vector2(-178.,-2.)],"prop":"carro","begin":"Un carro di tronchi va verso la Carbonaia • Ogni tronco ha una targhetta","foes":[[Foe.BLADE,Vector2(2.6,1.),"Carbonaio",Beast.BURNER],[Foe.HEAD,Vector2(0,3.),"Carrettiere di Elvio",Beast.CHIEF]],
			"good":{"love":7,"coins":30,"mark":["tronchi_salvi"],"say":"I tronchi tornano al paese • Fulvia li conta e piange su uno solo"},"bad":{"love":-3,"say":"Il carro è passato • Stanotte qualcuno avrà freddo"}},
		"radici":{"kind":"foes","time":200.,"at":[Vector2(-244.,-4.),Vector2(-160.,8.)],"begin":"Le radici escono dalla strada • Cercano chi le ha tagliate","foes":[[Foe.BURIED,Vector2.ZERO,"Radice che cammina",Beast.MOULD],[Foe.SINGER,Vector2(1.,-2.),"Voce del ceppo",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"Le radici tornano sotto • Dove erano è cresciuto del muschio"},"bad":{"say":"Le radici rientrano da sole"},"pitch":.5},
		"rina":{"kind":"lost","time":260.,"who":"rina","at":[Vector2(-218.,-10.),Vector2(-156.,-4.)],"home":Vector2(-184.,-26.),"begin":"A Ceppovivo chiamano Rina • È andata a portare da bere a un albero","found":"Rina • «Aveva sete. Non sapevo la strada, ma lui sì.»   Riportala al fuoco",
			"good":{"love":8,"find":true,"mark":["rina_salva"],"say":"Rina è a casa • Olga le dà un secchio più piccolo"},"bad":{"say":"Rina è tornata da sola • Ha le foglie nei capelli e non è stanca"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Un uomo cammina nella selva con un alberello in spalla","good":{}},
	}
	HIDDEN = [
		["L’accetta nel tronco",Vector2(-222.,-22.),"Tira",{"find":true},"L’accetta viene via con un sospiro • Il tronco le era cresciuto intorno","Sulla strada della tana vecchia un albero si è tenuto un’accetta"],
		["Il nido della gazza",Vector2(-246.,-2.),"Fruga",{"coins":35},"Trentacinque corone e un bottone • La gazza ti guarda malissimo","Dopo la tana vecchia una gazza fa il nido basso, ed è ricca"],
		["La panca dei boscaioli",Vector2(-162.4,-12.),"Siediti",{"heal":60,"fame":1},"Quattro posti consumati • Il tuo è il quinto","Tra l’edicola e la strada c’è una panca per chi torna tardi"],
		["Le provviste di Corrado",Vector2(-208.,-16.),"Scava",{"tonics":2},"Due tonici e un biglietto: «Se sei un lupo, complimenti»","Corrado ha seppellito le provviste dietro casa, e poi se n’è scordato"],
		["L’anello degli sposi",Vector2(-268.,2.),"Osserva",{"love":3,"find":true},"Due alberi cresciuti uno nell’altro • In mezzo, stretto, un anello","Prima del ponte vecchio due alberi si sono sposati"],
		["Il ceppo delle tacche",Vector2(-304.,-30.),"Osserva",{"fame":2,"reveal":[Vector2(-290,-10),40.]},"Un ceppo con una mappa incisa • Chi l’ha fatta non voleva perdersi più","Vicino alla Vedetta alta un ceppo sa tutte le strade"],
	]
	HERBS = [Vector2(-160.,-6.),Vector2(-172.,6.),Vector2(-190.,8.),Vector2(-206.,-20.),Vector2(-216.,-30.),Vector2(-226.,6.),Vector2(-236.,-24.),Vector2(-244.,14.),Vector2(-262.,-6.),Vector2(-270.,8.),Vector2(-284.,-6.),Vector2(-300.,-20.),Vector2(-306.4,13.),Vector2(-322.,-14.)]
	NOTES = ["Nella Selva Alta, alla Carbonaia, Elvio Nove Notti brucia gli alberi dei nomi. Si può vincere con la forza, soffocare le tre cataste, o portargli una foglia del suo albero.","Le cataste sono spente e metà dei carbonai se n’è andata. Elvio resta.","La Carbonaia è fredda. A Ceppovivo si piantano di nuovo alberi.","Dove c’erano le cataste crescono alberelli, ognuno con il suo nome.","Alla Carbonaia hanno riacceso le cataste."]
	learn(preload("res://selva_vita_testi.gd"))

func within(p: Vector3) -> bool:
	return p.x> -332. and p.x< -150. and p.z>-47. and p.z<25.

func daylight(_p: Vector3) -> float:
	return day

# In the wind old branches fall: first the creak, then the branch.
func moments(g,dt: float):
	if event!="schianto" or g.panel or flat(g.hero.position).distance_to(hearth)<15.:
		return
	gust -= dt
	if gust<=0.:
		gust = 5.
		Foley.play(g.land,"echo",-6.,1.6)
		spill(g,g.hero.position+g.travel()*1.5,1.5,1.2)

func order(g) -> String:
	if event=="schianto" and pools.any(func(one): return g.hero.position.distance_to(one[0])<2.3):
		return "Spostati: sta cadendo un ramo"
	return super(g)
