extends "res://contrada.gd"

# Living Monte Corvo: a village around the refuge, an aviary that keeps the
# crows from taking the dead to the top, a mountain that answers too early.
# The data of contrada.gd; the words are in monte_vita_testi.gd, what is seen
# in monte_vita_scena.gd. The door of the city below, at (-431,-25), belongs
# to the first chapter of the Nani: nothing of this land stands within 25 m.
const Ground = preload("res://monte_terra.gd")
const YARD := Vector2(-428,81)
# In a blizzard whoever stands still away from a fire freezes.
const STILL := 5.
var numb := 0.
var warned := false

func _init():
	id = "monte"
	title = "Monte Corvo"
	icon = "axe"
	tint = "5a6c8a"
	first = 23000
	zone = "monte"
	hearth = Vector2(-347.6,-12.2)
	day = .9
	herb_name = "genziana nera"
	TAKEN = []
	KIN = []
	FORT = {"name":"Voliera","at":YARD,"stores":[Vector2(-439.,87.6),Vector2(-417.6,75.4),Vector2(-428.4,86.8)],"verb":"Apri la gabbia","count":"gabbie",
		"burnt":"Una gabbia aperta • %d su 3","weak":"Le gabbie sono vuote • Metà degli uomini scappa dalle beccate, Ugo dell’Uncino resta","build":1200.,"peace":1500.,"story":"voliera","again":"ritorno_monte",
		"back":"Un fischio, in alto • I corvi si zittiscono tutti insieme","defended":"Il cielo è aperto per la seconda volta","song":["Volano ancora",3]}
	BLOWS = [
		["ring",false,7.6,3.,1.3,false,"Giro d’uncino • Entra accanto a lui"],
		["fan",false,5.2,0.,1.05,false,"Lancio di rete • Passa alle spalle"],
		["ring",true,2.9,0.,1.1,true,"Uncino dall’alto • Esci: resterà piantato"],
	]
	STUCK_WORD = "L’uncino è nella roccia • Ugo è scoperto: colpisci!"
	SECOND = {"say":"Ugo • «A me, belle mie!»   Due strigi scendono dal trespolo",
		"call":[[Foe.PREY,Vector2(-3.,2.),"Strige da richiamo",Beast.STRIGE],[Foe.PREY,Vector2(3.4,2.),"Strige da richiamo",Beast.STRIGE]],"pools":2,"cold":true,"word":"Via dal ghiaccio"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-429.,81.),"unico","held",[],"Ugo dell’Uncino",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(-421.,80.),"banditi","held",[],"Capo uccellatore",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-436.,83.),"banditi","held",[],"Uccellatore",Beast.TOLL],
		[3,Foe.SINGER,Vector2(-425.,84.4),"banditi","held",[],"Chi fischia",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-442.,84.6),"banditi","full",[],"Uccellatore",Beast.TOLL],
		[5,Foe.BLADE,Vector2(-414.,77.8),"banditi","full",[],"Uccellatore",Beast.TOLL],
		[6,Foe.BLADE,Vector2(-432.,88.),"banditi","full",[],"Uccellatore",Beast.TOLL],
		# From the refuge upwards, one turn after the other.
		[100,Foe.PREY,Vector2(-376.4,-22.),"predatore","night",[Vector2(-376.4,-22),Vector2(-384,-20)],"Lupo del Corvo",Beast.WOLF],
		[101,Foe.PREY,Vector2(-380.,-21.),"predatore","night",[Vector2(-380,-21),Vector2(-388,-24)],"Lupo del Corvo",Beast.WOLF],
		[110,Foe.BLADE,Vector2(-480.,-30.),"banditi","held",[Vector2(-480,-30),Vector2(-468,-28)],"Uccellatore con le reti",Beast.TOLL],
		[111,Foe.HEAD,Vector2(-483.,-27.),"banditi","held",[Vector2(-483,-27),Vector2(-471,-31)],"Chi tende le reti",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(-546.,-8.),"velo","",[],"Chi cadde"],
		[121,Foe.BURIED,Vector2(-550.,-2.),"velo","",[],"Chi cadde"],
		[130,Foe.PREY,Vector2(-566.,56.),"predatore","",[Vector2(-566,56),Vector2(-560,62)],"Strige del dirupo",Beast.STRIGE],
		[131,Foe.PREY,Vector2(-563.,59.),"predatore","",[Vector2(-563,59),Vector2(-568,52)],"Strige del dirupo",Beast.STRIGE],
		[140,Foe.BURIED,Vector2(-484.,92.),"velo","-ugo_via",[],"Anima ferma sul sentiero"],
		[141,Foe.SINGER,Vector2(-480.,89.),"velo","-ugo_via",[],"Chi piange in salita",Beast.WEEPER],
		[150,Foe.BURIED,Vector2(-402.,22.),"velo","",[],"Alpinista"],
		[151,Foe.BLADE,Vector2(-406.,18.),"velo","",[Vector2(-406,18),Vector2(-398,28)],"La guida di nessuno",Beast.FALLEN],
		[160,Foe.PREY,Vector2(-500.,7.),"predatore","",[Vector2(-500,7),Vector2(-508,13)],"Lupo delle nevi",Beast.WOLF],
		[161,Foe.PREY,Vector2(-504.,10.),"predatore","",[Vector2(-504,10),Vector2(-496,6)],"Lupo delle nevi",Beast.WOLF],
		[200,Foe.PREY,Vector2(-487.,59.),"unico","",[Vector2(-487,59),Vector2(-476,61)],"Il Bianco",Beast.ALPHA,3,[Ranks.ARMOUR,Ranks.FURY]],
		[600,Foe.HEAD,Vector2(-429.,81.),"unico","again",[],"Il nuovo Uccellatore",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(-436.,83.),"unico","again",[],"Uccellatore",Beast.TOLL],
		[602,Foe.SINGER,Vector2(-425.,84.4),"unico","again",[],"Chi fischia",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-421.,80.),"unico","again",[],"Uccellatore",Beast.TOLL],
	]
	EVENTS = {
		"bufera":{"kind":"air","time":110.,"mist":.85,"at":[],"begin":"Arriva la bufera • Non fermarti lontano dal fuoco","good":{"say":"La bufera passa","love":1},"sound":"cloth","pitch":.5},
		"lupi":{"kind":"foes","time":170.,"at":[Vector2(-366.,-20.),Vector2(-346.,3.)],"begin":"I lupi sono scesi fino al rifugio","foes":[[Foe.PREY,Vector2.ZERO,"Lupo affamato",Beast.WOLF],[Foe.PREY,Vector2(2.4,1.),"Lupo affamato",Beast.WOLF],[Foe.PREY,Vector2(-1.6,2.),"Lupo affamato",Beast.WOLF]],
			"good":{"love":5,"coins":25,"say":"I lupi risalgono • Bruna riapre la porta"},"bad":{"love":-2,"say":"I lupi hanno preso la carne appesa"},"sound":"howl"},
		"anime":{"kind":"foes","time":200.,"at":[Vector2(-533.,-15.),Vector2(-538.,76.)],"begin":"Una fila di lucine sul sentiero • Qualcosa le sta seguendo","foes":[[Foe.BURIED,Vector2.ZERO,"Chi non vuole salire"],[Foe.BURIED,Vector2(2.4,1.),"Chi non vuole salire"],[Foe.SINGER,Vector2(-1.,-1.6),"Chi li richiama indietro",Beast.WEEPER]],
			"good":{"love":4,"herbs":2,"tonics":1,"say":"Le lucine riprendono a salire"},"bad":{"say":"Le lucine si spengono, una alla volta"},"pitch":.6},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(-498.,-24.),Vector2(-553.,66.)],"prop":"carro","begin":"Una slitta piena di gabbie sale verso la Voliera","foes":[[Foe.BLADE,Vector2(2.6,1.),"Uccellatore",Beast.TOLL],[Foe.BLADE,Vector2(-2.6,1.),"Uccellatore",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Chi compra corvi",Beast.CHIEF]],
			"good":{"love":7,"coins":40,"mark":["corvi_salvi"],"say":"Dodici corvi volano via • Uno ti gira intorno due volte"},"bad":{"love":-3,"say":"La slitta è arrivata alla Voliera"}},
		"nives":{"kind":"lost","time":260.,"who":"nives","at":[Vector2(-389.,-22.),Vector2(-372.,-8.)],"home":Vector2(-346.,-10.4),"begin":"Al rifugio chiamano Nives • È andata dietro a un corvo","found":"Nives • «Zoppicava. Non potevo lasciarlo andare da solo.»   Riportala al fuoco",
			"good":{"love":8,"find":true,"mark":["nives_salva"],"say":"Nives è a casa • Ha una piuma in più"},"bad":{"say":"Nives è tornata da sola • Il corvo zoppo la seguiva"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Una donna sale il Corvo con un sasso in braccio","good":{}},
	}
	HIDDEN = [
		["La scorta della vecchia guida",Vector2(-371.4,-30.2),"Scava",{"coins":40,"tonics":1},"Corda, corone, una bottiglia • «Per chi arriva dopo di me»","Sopra il rifugio la vecchia guida ha lasciato una scorta"],
		["Il quaderno dell’alpinista",Vector2(-540.6,-13.8),"Raccogli",{"fame":1,"reveal":[Vector2(-527,42),40.]},"Un quaderno • L’ultima pagina è una mappa della parete di ponente","Dopo la prima cengia il vento sfoglia un quaderno"],
		["L’anello nella roccia",Vector2(-563.4,60.8),"Raccogli",{"find":true},"Un anello di ferro, e nell’anello un anello d’oro • Qualcuno si era legato bene","Sotto la miniera, dove volano le strigi, qualcosa luccica nella parete"],
		["La borraccia del Belvedere",Vector2(-380.4,46.6),"Raccogli",{"tonics":2},"Due fiaschette sotto la panca • Chi le ha nascoste guardava la valle","Al Belvedere, sotto la panca, c’è da bere"],
		["La piuma d’argento",Vector2(-519.6,36.4),"Osserva",{"find":true,"love":2},"Una piuma pesante come una chiave • Non è di un corvo","Vicino al nido del vecchio lupo è caduta una piuma che non è di corvo"],
		["La grotta del silenzio",Vector2(-450.6,-10.6),"Riposa",{"fame":1,"heal":60},"Dietro le tende la roccia è tiepida • Dormi un’ora che vale una notte","Dietro al campo gelato c’è una roccia tiepida"],
	]
	HERBS = [Vector2(-366.,-10.),Vector2(-376.,-16.),Vector2(-384.,-29.),Vector2(-398.,-22.),Vector2(-490.,-24.),Vector2(-506.,-20.),Vector2(-530.,-20.),Vector2(-556.,2.),Vector2(-568.,14.),Vector2(-562.,50.),Vector2(-547.,74.),Vector2(-530.,80.),Vector2(-496.,88.),Vector2(-466.,90.),Vector2(-398.,62.),Vector2(-390.,34.)]
	NOTES = ["A metà del Corvo, nella Voliera, Ugo dell’Uncino tiene prigionieri i corvi che portano i morti in cima. Si può aprire con la forza, gabbia per gabbia, o con il fischio giusto.","Le gabbie sono aperte e metà degli uomini è scappata. Ugo dell’Uncino resta.","I corvi volano di nuovo. Al rifugio c’è un uomo che faceva gabbie e adesso fa sedie.","Dove c’era la Voliera ci si riposa, e i corvi rubano il pane.","Alla Voliera hanno rimesso le gabbie."]
	learn(preload("res://monte_vita_testi.gd"))

func within(p: Vector3) -> bool:
	return Ground.within(p)

func daylight(_p: Vector3) -> float:
	return day

func warm(g) -> bool:
	var here := Vector2(g.hero.position.x,g.hero.position.z)
	return here.distance_to(hearth)<16. or here.distance_to(Vector2(-575,31))<6.

# The blizzard: whoever stands still in it, away from a fire, freezes.
func moments(g,dt: float):
	if event!="bufera" or g.duel.fighting or g.travel().length()>.1 or g.panel or warm(g):
		numb = 0.
		warned = false
		return
	numb += dt
	if numb>STILL*.5 and not warned:
		warned = true
		g.say("Non senti più le mani • Muoviti")
	if numb>STILL:
		numb = STILL*.6
		g.health = maxi(1,g.health-7)
		g.skin.wound = .5
