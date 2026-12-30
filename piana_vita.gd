extends "res://contrada.gd"

# The living plain of the reapers: a village that gives a tenth of everything
# to the tower of the toll, and the tenth is never only wheat. The data of
# contrada.gd; the words are in piana_vita_testi.gd, what is seen in
# piana_vita_scena.gd, the ground in valle_terra.gd.
const TOWER := Vector2(262,-17)
var haste := 0.
var seen := false

func _init():
	id = "piana"
	title = "Piana dei Mietitori"
	icon = "white-balance-sunny"
	tint = "b08a3a"
	first = 28000
	zone = "alta"
	hearth = Vector2(219.,-22.2)
	day = 1.
	herb_name = "papavero grigio"
	TAKEN = [14]
	KIN = [3]
	FORT = {"name":"Torre del dazio","at":TOWER,"stores":[Vector2(269.6,-22.),Vector2(254.4,-12.),Vector2(270.,-10.6)],"verb":"Rovescia la bilancia","count":"bilance",
		"burnt":"Una bilancia è a terra • %d su 3","weak":"Senza bilance nessuno sa quanto prendere • Metà dei Gabellieri se ne va, Fulgenzio resta","away":40.,"build":1200.,"peace":1500.,"story":"decima","again":"ritorno_piana",
		"back":"Un rintocco a levante, poi altri nove • Alla torre si conta di nuovo","defended":"La torre smette di contare per la seconda volta","song":["Conto alla rovescia",3]}
	BLOWS = [
		["ring",false,7.6,2.8,1.4,false,"Giro di stadera • Entra accanto a lui"],
		["ring",true,2.9,0.,1.2,true,"Pesata • Esci: il piatto resterà a terra"],
		["fan",false,5.2,0.,1.2,false,"Riscossione • Passa alle spalle"],
	]
	STUCK_WORD = "La stadera è a terra • Fulgenzio è scoperto: colpisci!"
	SECOND = {"say":"Fulgenzio • «Uno ogni dieci. Oggi il decimo sei tu.»   Arrivano due esattori",
		"call":[[Foe.BLADE,Vector2(-3.,2.),"Esattore",Beast.TOLL],[Foe.BLADE,Vector2(3.4,2.),"Esattore",Beast.TOLL]],"pools":0}
	ROLL = [
		[0,Foe.OFFICER,Vector2(262.,-9.6),"unico","held",[],"Fulgenzio della Decima",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(268.,-14.),"banditi","held",[],"Capo esattore",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(257.,-8.),"banditi","held",[],"Gabelliere",Beast.TOLL],
		[3,Foe.SINGER,Vector2(265.6,-6.),"banditi","held",[],"Chi legge le quote",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(252.,-15.),"banditi","full",[],"Gabelliere",Beast.TOLL],
		[5,Foe.BLADE,Vector2(272.6,-15.),"banditi","full",[],"Gabelliere",Beast.TOLL],
		[6,Foe.BLADE,Vector2(266.,-25.),"banditi","full",[],"Gabelliere",Beast.TOLL],
		[100,Foe.PREY,Vector2(170.,-30.),"predatore","night",[Vector2(170,-30),Vector2(178,-32)],"Lupo del grano",Beast.WOLF],
		[101,Foe.PREY,Vector2(173.,-33.),"predatore","night",[Vector2(173,-33),Vector2(180,-30)],"Lupo del grano",Beast.WOLF],
		[110,Foe.BLADE,Vector2(196.,12.),"banditi","held",[Vector2(196,12),Vector2(206,14)],"Gabelliere",Beast.TOLL],
		[111,Foe.HEAD,Vector2(199.,14.),"banditi","held",[Vector2(199,14),Vector2(209,12)],"Chi tiene la lista",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(284.,-26.),"velo","",[],"Spaventapasseri"],
		[121,Foe.BURIED,Vector2(288.,-23.),"velo","",[],"Spaventapasseri"],
		[122,Foe.BURIED,Vector2(292.,-27.),"velo","night",[],"Spaventapasseri"],
		[130,Foe.BURIED,Vector2(240.,15.),"velo","",[],"Mietitore in piedi"],
		[131,Foe.SINGER,Vector2(244.,16.),"velo","",[],"Spigolatrice",Beast.WEEPER],
		[140,Foe.PREY,Vector2(318.,-6.),"predatore","",[Vector2(318,-6),Vector2(312,-2)],"Strige dei campi",Beast.STRIGE],
		[141,Foe.PREY,Vector2(315.,-9.),"predatore","night",[Vector2(315,-9),Vector2(320,-2)],"Strige dei campi",Beast.STRIGE],
		[200,Foe.BLADE,Vector2(320.,16.),"unico","",[Vector2(320,16),Vector2(314,18)],"Il Primo Spaventapasseri",Beast.FALLEN,2,[Ranks.ARMOUR,Ranks.FURY]],
		[600,Foe.HEAD,Vector2(262.,-9.6),"unico","again",[],"Il nuovo esattore",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(257.,-8.),"unico","again",[],"Gabelliere",Beast.TOLL],
		[602,Foe.SINGER,Vector2(265.6,-6.),"unico","again",[],"Chi legge le quote",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(268.,-14.),"unico","again",[],"Gabelliere",Beast.TOLL],
	]
	EVENTS = {
		"controra":{"kind":"air","time":100.,"mist":.25,"if":"day","at":[],"begin":"È la controra, e il grano non fa rumore • Cammina piano: la Mezzogiorna sente chi corre","good":{"say":"Il grano ricomincia a frusciare • La Mezzogiorna è passata","love":2},"sound":"echo","pitch":.4},
		"lupi":{"kind":"foes","time":170.,"at":[Vector2(196.,-24.),Vector2(240.,-26.)],"begin":"Ululati intorno a Nonaspiga • Vanno alle pecore di Livia","foes":[[Foe.PREY,Vector2.ZERO,"Lupo affamato",Beast.WOLF],[Foe.PREY,Vector2(2.4,1.),"Lupo affamato",Beast.WOLF]],
			"good":{"love":5,"coins":15,"say":"I lupi se ne vanno • Le pecore non se ne sono accorte"},"bad":{"love":-2,"say":"Manca una pecora • Livia lo sa già"},"sound":"howl"},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(240.,2.),Vector2(168.,4.)],"prop":"carro","begin":"Il carro della decima è sulla strada • Sotto il grano c’è qualcosa che respira","foes":[[Foe.BLADE,Vector2(2.6,1.),"Gabelliere",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Carrettiere della decima",Beast.CHIEF]],
			"good":{"love":7,"coins":35,"mark":["carro_reso"],"say":"Sotto il grano c’erano due agnelli e un orologio • Tornano tutti a casa"},"bad":{"love":-3,"say":"Il carro è arrivato alla torre"}},
		"sagra":{"kind":"foes","time":200.,"if":"night","at":[Vector2(290.,14.),Vector2(284.,-20.)],"begin":"Lumi nel campo degli spaventapasseri • Stanno festeggiando qualcosa","foes":[[Foe.BURIED,Vector2.ZERO,"Spaventapasseri"],[Foe.BURIED,Vector2(3.,1.),"Spaventapasseri"],[Foe.SINGER,Vector2(1.,-2.),"Chi porta la torta",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"I lumi si spengono in un soffio solo, come candeline"},"bad":{"say":"La festa è finita • Sull’erba, briciole"},"pitch":.7},
		"dino":{"kind":"lost","time":260.,"who":"dino","at":[Vector2(190.,-12.),Vector2(246.,-4.)],"home":Vector2(219.,-22.6),"if":"-dieci_compiuti","begin":"A Nonaspiga chiamano Dino • Era a giocare nel grano","found":"Dino • «Contavo per nascondino. Dopo il nove non mi viene.»   Riportalo al pozzo",
			"good":{"love":8,"find":true,"mark":["dino_salvo"],"say":"Dino è a casa • Palmira conta le dita, tutte"},"bad":{"say":"Dino è tornato da solo • Dice che gli spaventapasseri lo salutano per nome"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Un uomo attraversa la piana contando i passi ad alta voce","good":{}},
	}
	HIDDEN = [
		["Il covone dell’amante",Vector2(168.4,-6.),"Fruga",{"coins":30,"love":1},"Una borsa e una lettera: «Domenica, sempre qui» • È di molte domeniche fa","All’inizio della piana c’è un covone dove ci si dava appuntamento"],
		["La falce del nonno",Vector2(204.,-18.),"Raccogli",{"find":true},"Una falce consumata fino a un’unghia • E quello che ci aveva legato al manico","Dietro l’ovile di Livia un vecchio ha lasciato la sua falce"],
		["L’ombra della quercia",Vector2(236.,-2.),"Riposa",{"heal":60,"fame":1},"L’unica ombra in mezz’ora di strada • Vale una locanda","A metà strada tra il paese e la torre c’è un’ombra che vale una locanda"],
		["Il sacco del nono",Vector2(276.,-6.),"Scava",{"coins":20,"tonics":1},"Un sacco nascosto ai Gabellieri • «Il decimo se lo cerchino»","Sotto la torre qualcuno ha nascosto il decimo sacco"],
		["Il corvo di pezza",Vector2(309.4,4.),"Osserva",{"find":true,"love":2},"Un corvo cucito a mano, tra le braccia di uno spaventapasseri • Gli teneva compagnia","Tra gli spaventapasseri ce n’è uno che culla qualcosa"],
		["La pietra del decimo",Vector2(302.,-26.),"Osserva",{"fame":2,"reveal":[Vector2(290,-10),40.]},"Dieci tacche, e la decima raschiata via • Sotto, la pianta della piana","Prima della Vedetta dei mietitori una pietra conta fino a nove"],
	]
	HERBS = [Vector2(162.,-2.),Vector2(172.,10.),Vector2(190.,-6.),Vector2(200.,10.),Vector2(196.,-34.),Vector2(238.,-34.),Vector2(230.,-6.),Vector2(248.,10.),Vector2(256.,-32.),Vector2(278.,-14.),Vector2(280.,14.),Vector2(294.,-12.),Vector2(310.,14.),Vector2(318.,-18.)]
	NOTES = ["Nella Piana dei Mietitori i Gabellieri prendono la decima parte di tutto, non soltanto del grano. La Torre del dazio si può prendere con la forza, rovesciare bilancia per bilancia, o vincere con il primo registro.","Le bilance sono a terra e metà dei Gabellieri se n’è andata. Fulgenzio resta.","La torre non riscuote più. A Nonaspiga hanno infornato il decimo pane.","La torre è un granaio. Chi ha fame entra, chi ne ha troppo lascia.","Alla Torre del dazio si conta di nuovo."]
	learn(preload("res://piana_vita_testi.gd"))

func within(p: Vector3) -> bool:
	return p.x>150. and p.x<334. and p.z>-47. and p.z<25.

func daylight(_p: Vector3) -> float:
	return day

# In the dead hour of noon something walks the wheat. It hears who runs.
func moments(g,dt: float):
	if event!="controra":
		haste = 0.
		seen = false
		return
	if seen or g.duel.fighting or g.panel or flat(g.hero.position).distance_to(hearth)<18.:
		haste = 0.
		return
	haste = clampf(haste+(dt*.3 if g.pace>.5 and g.travel().length()>.1 else -dt*.6),0.,1.)
	if haste>=1.:
		seen = true
		g.say("La Mezzogiorna • «Dove corri, con questo sole?»")
		Foley.play(g.land,"echo",-3.,.5)
		company(g,EVENT+40,[[Foe.HEAD,Vector2.ZERO,"La Mezzogiorna",Beast.WEEPER,1]],flat(g.hero.position+g.facing*7.),true)

func order(g) -> String:
	if event=="controra" and haste>.45 and not seen:
		return "Rallenta: il grano ti ascolta"
	return super(g)
