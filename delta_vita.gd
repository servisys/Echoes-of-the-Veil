extends "res://contrada.gd"

# The living delta: a village that lives by giving back what the river brings
# down, and a man who has closed the river with nets. The data of contrada.gd;
# the words are in delta_vita_testi.gd, what is seen in delta_vita_scena.gd,
# the ground in valle_terra.gd.
const WEIR := Vector2(-222,98)
var wet := 0.
var told := false

func _init():
	id = "delta"
	title = "Delta"
	icon = "waves"
	tint = "3f7f8a"
	first = 29000
	zone = "alta"
	hearth = Vector2(-277.,99.6)
	day = 1.
	herb_name = "canna dolce"
	TAKEN = []
	KIN = []
	FORT = {"name":"Le Reti","at":WEIR,"stores":[Vector2(-230.4,95.),Vector2(-222.,89.6),Vector2(-213.8,96.)],"verb":"Taglia la rete","count":"reti",
		"burnt":"Una rete va via con la corrente • %d su 3","weak":"Il fiume passa di nuovo • Metà dei retieri lo segue, Osvaldo resta","away":44.,"build":1200.,"peace":1500.,"story":"reti","again":"ritorno_delta",
		"back":"Il fiume si è abbassato di colpo • Qualcuno ha rimesso le reti","defended":"Il fiume passa, per la seconda volta","song":["Tira a riva",3]}
	BLOWS = [
		["fan",false,5.2,0.,1.2,false,"Lancio di rete • Passa alle spalle"],
		["ring",true,2.9,0.,1.2,true,"Pianta il palo • Esci: resterà nel fango"],
		["ring",false,7.6,2.8,1.4,false,"Giro di gomena • Entra accanto a lui"],
	]
	STUCK_WORD = "Il palo è nel fango • Osvaldo è scoperto: colpisci!"
	SECOND = {"say":"Osvaldo • «Tirate su tutto quello che avete preso!»   Qualcuno si alza dalle reti",
		"call":[[Foe.BLADE,Vector2(-3.,2.),"Ripescato",Beast.DROWNED],[Foe.BLADE,Vector2(3.4,2.),"Ripescato",Beast.DROWNED]],"pools":0}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-222.,99.),"unico","held",[],"Osvaldo Tramaglio",Beast.FERRYMAN,1],
		[1,Foe.HEAD,Vector2(-217.,101.6),"banditi","held",[],"Capo retiere",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-227.,102.),"banditi","held",[],"Retiere",Beast.TOLL],
		[3,Foe.SINGER,Vector2(-221.6,104.),"banditi","held",[],"Chi chiama i pesci",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-229.6,98.6),"banditi","full",[],"Retiere",Beast.TOLL],
		[5,Foe.BLADE,Vector2(-214.4,99.6),"banditi","full",[],"Retiere",Beast.TOLL],
		[6,Foe.BLADE,Vector2(-218.,93.),"banditi","full",[],"Retiere",Beast.TOLL],
		[100,Foe.BLADE,Vector2(-300.,60.),"velo","",[],"Annegato di canna",Beast.DROWNED],
		[101,Foe.BLADE,Vector2(-303.,57.),"velo","night",[],"Annegato di canna",Beast.DROWNED],
		[110,Foe.PREY,Vector2(-198.,84.),"predatore","",[Vector2(-198,84),Vector2(-206,82)],"Strige dei canneti",Beast.STRIGE],
		[111,Foe.PREY,Vector2(-195.,81.),"predatore","night",[Vector2(-195,81),Vector2(-203,79)],"Strige dei canneti",Beast.STRIGE],
		[120,Foe.BLADE,Vector2(-262.,62.),"banditi","held",[Vector2(-262,62),Vector2(-272,60)],"Retiere",Beast.TOLL],
		[121,Foe.HEAD,Vector2(-265.,64.),"banditi","held",[Vector2(-265,64),Vector2(-275,62)],"Chi rivende le cose",Beast.CHIEF],
		[130,Foe.BURIED,Vector2(-318.,78.),"velo","",[],"Legno alla deriva",Beast.MOULD],
		[131,Foe.BURIED,Vector2(-322.,81.),"velo","night",[],"Legno alla deriva",Beast.MOULD],
		[140,Foe.BLADE,Vector2(-192.,64.),"velo","",[],"Chi risale la corrente",Beast.DROWNED],
		[141,Foe.SINGER,Vector2(-189.,67.),"velo","",[],"Prefica dei canali",Beast.WEEPER],
		[200,Foe.BLADE,Vector2(-326.,58.),"unico","",[Vector2(-326,58),Vector2(-322,52)],"Il Pescatore Pescato",Beast.FERRYMAN,2,[Ranks.ARMOUR,Ranks.CALLER]],
		[600,Foe.HEAD,Vector2(-222.,99.),"unico","again",[],"Il nuovo capo retiere",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(-227.,102.),"unico","again",[],"Retiere",Beast.TOLL],
		[602,Foe.SINGER,Vector2(-221.6,104.),"unico","again",[],"Chi chiama i pesci",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-217.,101.6),"unico","again",[],"Retiere",Beast.TOLL],
	]
	EVENTS = {
		"piena":{"kind":"air","time":90.,"mist":.4,"at":[],"begin":"Il fiume si gonfia • Cammina sugli argini e sulle strade, non nel basso","good":{"say":"La piena è passata • Ha lasciato qualcosa per tutti","love":1,"coins":10},"sound":"gush","pitch":.4},
		"annegati":{"kind":"foes","time":170.,"at":[Vector2(-300.,96.),Vector2(-258.,92.)],"begin":"Qualcuno sale dall’acqua vicino a Tornacqua • Vuole indietro le sue cose, tutte insieme","foes":[[Foe.BLADE,Vector2.ZERO,"Annegato impaziente",Beast.DROWNED],[Foe.BLADE,Vector2(2.4,1.),"Annegato impaziente",Beast.DROWNED]],
			"good":{"love":5,"coins":15,"say":"L’acqua si richiude • Oddo restituisce due stivali, per sicurezza"},"bad":{"love":-2,"say":"Se ne sono andati con la biancheria stesa"},"pitch":.6},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(-236.,68.),Vector2(-296.,78.)],"prop":"carro","begin":"Un carro di roba ripescata va al mercato • Una delle ceste bussa da dentro","foes":[[Foe.BLADE,Vector2(2.6,1.),"Retiere",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Chi rivende le cose",Beast.CHIEF]],
			"good":{"love":7,"coins":30,"mark":["cesta_aperta"],"say":"Nella cesta c’era un cane, molto offeso • Il resto torna a chi l’aveva perso"},"bad":{"love":-3,"say":"Il carro è passato • Domani venderanno qualcosa che era tuo"}},
		"luci":{"kind":"foes","time":200.,"if":"night","at":[Vector2(-252.,58.),Vector2(-316.,88.)],"begin":"Lumini che scendono il delta contro corrente • Qualcosa li sta mangiando","foes":[[Foe.PREY,Vector2.ZERO,"Falena d’acqua",Beast.STRIGE],[Foe.PREY,Vector2(3.,1.),"Falena d’acqua",Beast.STRIGE],[Foe.SINGER,Vector2(1.,-2.),"Chi soffia sui lumi",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"I lumini riprendono a scendere, in fila"},"bad":{"say":"I lumini si spengono, uno alla volta"},"pitch":.7},
		"teo":{"kind":"lost","time":260.,"who":"teo","at":[Vector2(-250.,86.),Vector2(-306.,82.)],"home":Vector2(-277.,98.),"begin":"A Tornacqua chiamano Teo • Era a pesca di cose","found":"Teo • «Ho pescato un ombrello! E poi l’ombrello ha pescato me.»   Riportalo al paese",
			"good":{"love":8,"find":true,"mark":["teo_salvo"],"say":"Teo è a casa • Asciutto dal collo in su"},"bad":{"say":"Teo è tornato da solo • L’ha riportato la corrente, come tutto"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Una donna risale il fiume guardando ogni cosa che scende","good":{}},
	}
	HIDDEN = [
		["Il baule galleggiante",Vector2(-312.,68.),"Apri",{"coins":40},"Quaranta corone bagnate e un paio di mutande lunghe • Le mutande le lasci","Verso ponente un baule è arrivato e nessuno l’ha ancora visto"],
		["La bottiglia col messaggio",Vector2(-262.,72.),"Leggi",{"love":2,"fame":1},"«Se leggi, sto bene. Se non leggi, anche.» • Senza firma","Vicino ai relitti c’è una bottiglia che aspetta di essere letta"],
		["L’anello del pesce",Vector2(-200.,58.),"Raccogli",{"find":true},"Un pesce secco con un anello in bocca • Aveva deciso lui a chi darlo","Dietro la capanna dell’eremita un pesce ha qualcosa da dirti"],
		["La zattera degli innamorati",Vector2(-234.,84.),"Siediti",{"heal":60,"fame":1},"Due cuscini e una fiasca vuota • Si dondola appena","Lungo la strada delle Reti c’è una zattera dove si sta bene in due"],
		["La cassetta del medico",Vector2(-292.,62.),"Raccogli",{"tonics":2},"Due tonici sigillati bene • Il resto è acqua di fiume","Dalle parti del guado vecchio è arrivata la cassetta di un medico"],
		["Il palo delle piene",Vector2(-322.,92.),"Osserva",{"fame":2,"reveal":[Vector2(-290,80),45.]},"Tacche e date • L’ultima è più in alto di te, e porta la data di domani","Accanto alla Vedetta del delta un palo ricorda tutte le piene"],
	]
	HERBS = [Vector2(-184.,60.),Vector2(-190.,76.),Vector2(-212.,76.),Vector2(-216.,56.),Vector2(-228.,68.),Vector2(-244.,64.),Vector2(-256.,84.),Vector2(-276.,70.),Vector2(-284.,58.),Vector2(-296.,90.),Vector2(-306.,76.),Vector2(-314.,104.),Vector2(-324.,70.),Vector2(-262.,112.)]
	NOTES = ["Nel Delta, alle Reti, Osvaldo Tramaglio ha chiuso il fiume e rivende quello che la corrente riportava a casa. Si può vincere con la forza, tagliare le tre reti, o far passare il fiume da un’altra parte.","Le reti sono tagliate e metà dei retieri se n’è andata. Osvaldo resta.","Il fiume passa. A Tornacqua la gente torna a prendersi le sue cose.","Dove c’erano le reti c’è un traghetto, e non costa niente.","Alle Reti hanno chiuso di nuovo il fiume."]
	learn(preload("res://delta_vita_testi.gd"))

func within(p: Vector3) -> bool:
	return p.x> -332. and p.x< -170. and p.z>38. and p.z<118.5

func daylight(_p: Vector3) -> float:
	return day

# In a flood the low ground pulls: banks and roads are safe.
func low(g) -> bool:
	var p: Vector3 = g.hero.position
	return event=="piena" and land.terra.at(p.x,p.z)<.25 and land.terra.track(p.x,p.z)<.2 and flat(p).distance_to(hearth)>14.

func moments(g,dt: float):
	if g.panel or not low(g):
		wet = maxf(0.,wet-dt)
		return
	wet += dt
	if wet>2.2:
		wet = 1.
		g.health = maxi(1,g.health-6)
		g.skin.wound = .5
		Foley.play(g.land,"gush",-8.,.8)

func order(g) -> String:
	return "Sali sull’argine: l’acqua tira" if low(g) else super(g)
