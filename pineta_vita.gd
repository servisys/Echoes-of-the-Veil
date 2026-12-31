extends "res://contrada.gd"

# The living old pinewood: a village that gathers resin, where a drop can keep
# a minute, and a man who saws the oldest trees and sells their years. The data
# of contrada.gd; the words are in pineta_vita_testi.gd, what is seen in
# pineta_vita_scena.gd, the ground in valle_terra.gd.
const MILL := Vector2(-44,-17)
var still := 0.
var stood := Vector2.ZERO

func _init():
	id = "pineta"
	title = "Pineta Vecchia"
	icon = "forest"
	tint = "c08a3a"
	first = 33000
	zone = "valle"
	hearth = Vector2(-79.,12.)
	day = 1.
	herb_name = "erba pinocchina"
	TAKEN = []
	KIN = []
	FORT = {"name":"Segheria degli Anni","at":MILL,"stores":[Vector2(-52.2,-20.4),Vector2(-44.,-25.4),Vector2(-35.8,-20.4)],"verb":"Spezza la lama","count":"lame",
		"burnt":"Una lama è in due pezzi • %d su 3","weak":"Senza lame non si taglia più niente • Metà dei segantini va a casa, Anselmo resta","away":40.,"build":1200.,"peace":1500.,"story":"segheria","again":"ritorno_pineta",
		"back":"Una lama che canta, a levante • Alla Segheria si taglia di nuovo","defended":"La Segheria tace per la seconda volta","song":["Conta gli anelli",3]}
	BLOWS = [
		["fan",false,5.2,0.,1.2,false,"Sega a due mani • Passa alle spalle"],
		["ring",true,2.9,0.,1.2,true,"Colpo d’ascia • Esci: resterà nel ceppo"],
		["ring",false,7.6,2.8,1.4,false,"Tronco che rotola • Entra accanto a lui"],
	]
	STUCK_WORD = "L’ascia è nel ceppo • Anselmo è scoperto: colpisci!"
	SECOND = {"say":"Anselmo • «Vi do un anno a testa! Uno buono!»   Arrivano due segantini",
		"call":[[Foe.BLADE,Vector2(-3.,2.),"Segantino",Beast.TOLL],[Foe.BLADE,Vector2(3.4,2.),"Segantino",Beast.TOLL]],"pools":0}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-44.,-15.),"unico","held",[],"Anselmo Tagliacorto",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(-38.6,-14.),"banditi","held",[],"Capo segantino",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-49.,-13.),"banditi","held",[],"Segantino",Beast.TOLL],
		[3,Foe.SINGER,Vector2(-43.6,-10.6),"banditi","held",[],"Chi conta gli anelli",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-51.6,-16.4),"banditi","full",[],"Segantino",Beast.TOLL],
		[5,Foe.BLADE,Vector2(-36.4,-16.8),"banditi","full",[],"Segantino",Beast.TOLL],
		[6,Foe.BLADE,Vector2(-47.4,-21.),"banditi","full",[],"Segantino",Beast.TOLL],
		[100,Foe.PREY,Vector2(-116.,2.),"predatore","night",[Vector2(-116,2),Vector2(-108,0)],"Lupo magro",Beast.WOLF],
		[101,Foe.PREY,Vector2(-113.,-1.),"predatore","night",[Vector2(-113,-1),Vector2(-105,-3)],"Lupo magro",Beast.WOLF],
		[110,Foe.BLADE,Vector2(-128.,9.),"banditi","held",[Vector2(-128,9),Vector2(-119,8)],"Taglialegna a cottimo",Beast.TOLL],
		[111,Foe.HEAD,Vector2(-131.,11.),"banditi","held",[Vector2(-131,11),Vector2(-122,8)],"Chi segna i tronchi",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(-124.,-20.),"velo","",[],"Ceppo che cammina",Beast.MOULD],
		[121,Foe.BURIED,Vector2(-128.,-23.),"velo","night",[],"Ceppo che cammina",Beast.MOULD],
		[130,Foe.BLADE,Vector2(-58.,19.),"velo","",[],"Chi è rimasto nella resina",Beast.WAX],
		[131,Foe.SINGER,Vector2(-54.,21.),"velo","night",[],"Voce nella resina",Beast.WEEPER],
		[140,Foe.PREY,Vector2(-88.,-30.),"predatore","",[Vector2(-88,-30),Vector2(-94,-32)],"Strige dei pini",Beast.STRIGE],
		[141,Foe.PREY,Vector2(-91.,-33.),"predatore","night",[Vector2(-91,-33),Vector2(-86,-31)],"Strige dei pini",Beast.STRIGE],
		[200,Foe.BLADE,Vector2(-144.,-26.),"unico","",[Vector2(-144,-26),Vector2(-138,-28)],"Il Ceppo Vecchio",Beast.MOULD,2,[Ranks.ARMOUR,Ranks.FURY]],
		[600,Foe.HEAD,Vector2(-44.,-15.),"unico","again",[],"Il nuovo capo segantino",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(-49.,-13.),"unico","again",[],"Segantino",Beast.TOLL],
		[602,Foe.SINGER,Vector2(-43.6,-10.6),"unico","again",[],"Chi conta gli anelli",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-38.6,-14.),"unico","again",[],"Segantino",Beast.TOLL],
	]
	EVENTS = {
		"resina":{"kind":"air","time":90.,"mist":.3,"at":[],"begin":"I pini colano • Non fermarti nel bosco: la resina prende chi sta fermo","good":{"say":"La resina si è indurita • Ha lasciato qualche goccia buona per terra","love":1,"coins":10},"sound":"gush","pitch":.3},
		"lupi":{"kind":"foes","time":170.,"at":[Vector2(-100.,12.),Vector2(-66.,-6.)],"begin":"Ululati a due passi da Goccialenta • Hanno sentito la zuppa","foes":[[Foe.PREY,Vector2.ZERO,"Lupo magro",Beast.WOLF],[Foe.PREY,Vector2(2.4,1.),"Lupo magro",Beast.WOLF]],
			"good":{"love":5,"coins":15,"say":"I lupi tornano nel bosco • Zita ne lascia comunque una ciotola"},"bad":{"love":-2,"say":"Hanno mangiato la zuppa • E la pentola non si trova"},"sound":"howl"},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(-56.,8.5),Vector2(-108.,7.5)],"prop":"carro","begin":"Un carro di assi va al mercato • A ogni buca invecchia un po’","foes":[[Foe.BLADE,Vector2(2.6,1.),"Segantino",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Chi vende gli anni",Beast.CHIEF]],
			"good":{"love":7,"coins":30,"mark":["assi_rese"],"say":"Sotto le assi c’era una culla • Dentro, un anno ancora tutto intero"},"bad":{"love":-3,"say":"Il carro è passato • Qualcuno comprerà un tavolo e diventerà nonno"}},
		"lucciole":{"kind":"foes","time":200.,"if":"night","at":[Vector2(-66.,18.),Vector2(-92.,-10.)],"begin":"Lucciole nella resina, accese da cent’anni • Qualcosa le sta succhiando","foes":[[Foe.PREY,Vector2.ZERO,"Falena di resina",Beast.STRIGE],[Foe.PREY,Vector2(3.,1.),"Falena di resina",Beast.STRIGE],[Foe.BLADE,Vector2(1.,-2.),"Chi è rimasto nella resina",Beast.WAX]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"Le lucciole restano accese • Altri cent’anni, minimo"},"bad":{"say":"Le lucciole si spengono, una ogni secolo"},"pitch":.7},
		"berto":{"kind":"lost","time":260.,"who":"berto","at":[Vector2(-102.,4.),Vector2(-64.,8.)],"home":Vector2(-79.,11.),"begin":"A Goccialenta chiamano Berto • Ha nove anni, ma chi lo incontra gli dà del lei","found":"Berto • «Un signore mi ha chiesto consiglio. Gli ho detto di mangiare le verdure.»   Riportalo al paese",
			"good":{"love":8,"find":true,"mark":["berto_salvo"],"say":"Berto è a casa • Tosca gli pettina la barba"},"bad":{"say":"Berto è tornato da solo • Con tre inviti a cena e un debito di gioco"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Una donna cammina tra i pini appoggiando l’orecchio a ogni tronco","good":{}},
	}
	HIDDEN = [
		["La pigna d’oro",Vector2(-108.,12.),"Raccogli",{"coins":40},"Quaranta corone dentro una pigna cava • Uno scoiattolo ti guarda malissimo","Sulla strada della Vedetta uno scoiattolo fa da banca"],
		["L’altalena nel bosco",Vector2(-70.,-12.),"Siediti",{"heal":60,"fame":1},"Cigola, ma tiene • Qualcuno, dietro, ti dà una spinta leggera","Tra la strada e la cappella un’altalena si muove anche senza vento"],
		["Le iniziali",Vector2(-56.,-4.),"Leggi",{"love":2,"fame":1},"«B + A», e sotto, più recente: «B» • Bastiano ha la calligrafia precisa","Vicino al sentiero della cappella un pino porta due iniziali"],
		["Il fungo gigante",Vector2(-120.,-10.),"Raccogli",{"tonics":2},"Ne basta una fetta per due tonici • Il resto lo lasci agli gnomi, per prudenza","Dietro la tana del branco cresce un fungo grande come un tavolo"],
		["Lo stivale appeso",Vector2(-100.,-30.),"Raccogli",{"find":true},"Uno stivale legato a un ramo, con dentro un regalo • Il biglietto dice: «Per chi guarda in su»","Sopra la tana del branco c’è uno stivale che non ha perso nessuno"],
		["Il pino dei nomi",Vector2(-134.,18.),"Osserva",{"fame":2,"reveal":[Vector2(-100,0),50.]},"Tutti i nomi della valle, uno sopra l’altro • Il tuo è più in alto di dove arrivi, e la corteccia è già vecchia","Sotto la Vedetta dei pini un tronco porta i nomi di tutti"],
	]
	HERBS = [Vector2(-52.,14.),Vector2(-66.,-8.),Vector2(-86.,-10.),Vector2(-92.,-22.),Vector2(-104.,14.),Vector2(-110.,-6.),Vector2(-116.,12.),Vector2(-126.,-10.),Vector2(-132.,4.),Vector2(-146.,8.),Vector2(-60.,14.),Vector2(-74.,-32.),Vector2(-50.,-6.),Vector2(-114.,-28.)]
	NOTES = ["Nella Pineta Vecchia, alla Segheria, Anselmo Tagliacorto sega i pini più antichi e ne vende gli anni. Si può vincere con la forza, spezzare le tre lame, o piantargli in casa la pigna del pino più vecchio.","Le lame sono spezzate e metà dei segantini se n’è andata. Anselmo resta.","La Segheria tace. A Goccialenta gli anni tornano ciascuno al suo.","Dove c’era la Segheria c’è un vivaio: ogni bambino ci pianta un pino.","Alla Segheria si taglia di nuovo."]
	learn(preload("res://pineta_vita_testi.gd"))

func within(p: Vector3) -> bool:
	# The bank beyond the ford belongs to the borgo.
	return p.x> -150. and p.x< -20. and p.z>-47. and p.z<62. and not (p.z>38. and p.x> -54.)

func daylight(_p: Vector3) -> float:
	return day

# While the pines weep whoever stands still among them gets stuck.
func sticky(g) -> bool:
	return event=="resina" and not g.panel and not g.duel.fighting and flat(g.hero.position).distance_to(hearth)>14. and g.hero.position.z<28.

func moments(g,dt: float):
	var here := flat(g.hero.position)
	if not sticky(g) or here.distance_to(stood)>.8:
		stood = here
		still = 0.
		return
	still += dt
	if still>3.4:
		still = 1.6
		g.health = maxi(1,g.health-6)
		g.skin.wound = .5
		Foley.play(g.land,"gush",-10.,.5)

func order(g) -> String:
	return "Muoviti: la resina ti sta prendendo" if sticky(g) and still>1.2 else super(g)
