extends RefCounted

# The stories of living Valbruma. A story is a line of TALES and, for each
# stage, what plan() returns: somebody to talk to ("who"), things to touch
# ("spots"), somebody to face ("fight"). The guide on the screen, the button,
# the diary and the marks over the heads all read the same plan, so a new
# story needs no other code: a line, its stages, its pages.
#
# A story with a "trade" is only for that class (id of vocations.gd). The
# others never see it and nothing waits for it. "need" keeps a story hidden
# until another one is over.
const T = preload("res://valbruma_terra.gd")
const Scena = preload("res://valbruma_scena.gd")
const Foe = preload("res://valbruma_foe.gd")
const Foley = preload("res://foley.gd")
const DONE := 100
const LOST := Vector2(-50.6,107.6)
const GATEWAY := Vector2(13,80)
const NOTICE := Vector2(104.5,92)
const SEAL := Vector2(19.6,80.6)
const OATH := Vector2(5.6,112.6)
const TALES := {
	"notte":{"title":"Chi suona di notte?","icon":"bell","tint":"b5803f","giver":"rosalba"},
	"dogana":{"title":"La Dogana sulla collina","icon":"castle","tint":"8a3a3e","giver":"nives"},
	"campana":{"title":"La campana capovolta","icon":"bell","tint":"4f86b4","giver":"oria"},
	"spiriti":{"title":"Tre che non passano","icon":"skull","tint":"6a5a9a","giver":"oria","trade":"negromante"},
	"giuramento":{"title":"Chi resta tiene la porta","icon":"shield","tint":"c0a050","giver":"nives","trade":"paladino"},
	"sigillo":{"title":"Il sigillo di ceralacca","icon":"key","tint":"5a4a6a","giver":"sabina","trade":"ladro"},
	"ritorno":{"title":"Sono tornati","icon":"castle","tint":"a03a2a","giver":""},
}
const GRAVES := [Vector2(-8.6,113.4),Vector2(-44.5,104.5),Vector2(-73,90.2)]
const GRAVE_NAMES := ["Il mugnaio annegato","La balia sotto la quercia","Il figlio di nessuno"]
const NEAR := 2.5
var keeper
var viva:
	set(v):
		keeper = v
	get:
		return keeper.get_ref()
var stage := {}
var marks := {}
var picks := {}
var tracked := ""
var suspicion := 0.
var caught := 0.
var wave := 0.
var wrong := 0
var lamps := 0
var wake := 0.

# --------------------------------------------------------------- the save

func store() -> Dictionary:
	return {"stage":plainly(stage),"marks":plainly(marks),"picks":plainly(picks),"tracked":tracked}

# A character taken out to a file may only hold plain words as names, and
# "stage.notte = 1" would write another kind of word.
static func plainly(from: Dictionary) -> Dictionary:
	var out := {}
	for id in from:
		out[String(id)] = from[id]
	return out

func restore(data):
	stage = {}
	marks = {}
	picks = {}
	tracked = ""
	suspicion = 0.
	lamps = 0
	wrong = 0
	if not data is Dictionary:
		return
	for spec in [["stage",stage],["marks",marks]]:
		var from = data.get(spec[0],{})
		if from is Dictionary:
			for id in from:
				if TALES.has(id) and from[id] is int:
					spec[1][id] = clampi(from[id],0,1000)
	var chosen = data.get("picks",{})
	if chosen is Dictionary:
		for id in chosen:
			if id is String and chosen[id] is int and picks.size()<40:
				picks[id] = chosen[id]
	var led = data.get("tracked","")
	if led is String and active(led):
		tracked = led

func at(id: String) -> int:
	return stage.get(id,0)

func pick(id: String) -> int:
	return picks.get(id,0)

func active(id: String) -> bool:
	return TALES.has(id) and at(id)>0 and at(id)<DONE

static func bits(n: int) -> int:
	var sum := 0
	while n:
		sum += n&1
		n >>= 1
	return sum

func seen(id: String,i: int) -> bool:
	return marks.get(id,0)&(1<<i)!=0

func lit(i: int) -> bool:
	return lamps&(1<<i)!=0 or at("campana")>=4

func go(g,id: String,to: int):
	stage[id] = to
	marks[id] = 0
	if to>=DONE:
		if tracked==id:
			tracked = ""
		Foley.play(g.land,"open",-4.,.8)
	viva.dress(g)
	viva.folk.refresh(g)
	g.save.call_deferred()

func begin(g,id: String):
	g.close()
	go(g,id,1)
	follow(g,id)
	g.say("Nuova missione • "+TALES[id].title)

func reward(g,coins: int,fame: int,love: int,find:=false) -> String:
	g.satchel.coins = mini(9999,g.satchel.coins+coins)
	g.path.renown += fame
	viva.praise(love)
	var out := "+%d corone • Fama +%d"%[coins,fame]
	if find:
		var id: int = g.loot.choose(g.loot.CHOSEN)
		g.loot.gain(g,id)
		out += " • "+g.loot.FINDS[id][0]
	return out

func page(g,who: String,text: String,rows: Array):
	g.land.road.sheet(g,who,text,rows)

# ------------------------------------------------------------ what to do now

# spots: [place, word on the button, what it does, bit or -1, reach]
func plan(g,id: String) -> Dictionary:
	var n := at(id)
	match id:
		"notte":
			match n:
				1: return {"help":"Di notte suona una campanella, e al mattino dalla dispensa manca del cibo. Cerca tre tracce: alla dispensa, sotto il tiglio, sulla strada a nord.","travel":"Cerca le tracce","tally":true,"spots":[[Vector2(21.4,106.),"Osserva",clue.bind(g,0),0,2.8],[Vector2(-14.2,100.6),"Osserva",clue.bind(g,1),1,2.8],[Vector2(0,70.6),"Osserva",clue.bind(g,2),2,3.]]}
				2: return {"help":"Le impronte vanno e vengono dalla dispensa di Duilio. Ha le chiavi, e non dorme bene.","who":"duilio"}
				3: return {"help":"Dietro la dispensa, a sud est, c’è un capanno. Dentro c’è un uomo che ha paura.","who":"ennio"}
				4: return {"help":"Racconta a Rosalba chi suonava la campanella.","who":"rosalba"}
		"dogana":
			match n:
				1: return {"help":"Prima di combattere, guarda. Dall’altura a ovest della Dogana si vede dentro lo steccato.","travel":"Sali sull’altura, a ovest della Dogana","spots":[[T.SPY,"Osserva",spy.bind(g),-1,3.6]]}
				2:
					var spots := [[T.BREACH+Vector2(-2.8,-2.6),"Prendi il registro",take_book.bind(g),-1,2.4]] if not viva.has("registro") else []
					if spots and "ledger" in viva.scene:
						var l: Vector3 = viva.scene.ledger.position
						spots[0][0] = Vector2(l.x,l.z)
					return {"help":"Tre strade: batti Vidone Lamanera; brucia le tre scorte per dimezzare i suoi uomini; oppure ruba il registro dal leggio dietro la tenda e fallo riscrivere. A sud est c’è un varco nello steccato"+(", Ennio dice di passare da lì." if viva.has("ennio_nascosto") else "."),"travel":"Libera la Dogana a modo tuo","fight":true,"goal":T.CAMP if not viva.has("ennio_nascosto") else T.BREACH,"spots":spots,"count":"scorte %d/3"%bits(viva.burnt) if viva.burnt and viva.camp==viva.HELD else ""}
				3:
					if not viva.has("falso"):
						return {"help":"Hai il registro della Dogana. "+("Ennio conosce la loro scrittura." if viva.has("ennio_nascosto") else "Sabina sa imitare qualunque firma, compresa la tua."),"who":"ennio" if viva.has("ennio_nascosto") else "sabina"}
					return {"help":"Il registro ora dice che la concessione è scaduta. Appendilo al cippo sulla strada, a ovest del cancello.","travel":"Porta l’avviso al cippo davanti alla Dogana","spots":[[NOTICE,"Appendi l’avviso",hang.bind(g),-1,3.]]}
				4: return {"help":"La Dogana è libera. Dillo a Nives, prima che lo faccia qualcun altro.","who":"nives"}
		"campana":
			match n:
				1: return {"help":"In fondo al bosco c’è una cappella senza tetto e una campana con la bocca in su. Oria dice che risponde.","travel":"Raggiungi la rovina, in fondo al bosco","spots":[[T.RUIN+Vector2(0,1.2),"Ascolta",hear.bind(g),-1,3.4]]}
				2: return {"help":"La voce ha perso tre nomi. Sono sugli alberi dei nati: Agnese, Bruno, Elio. Leggi ogni targa e ascolta.","travel":"Trova l’albero col nome","tally":true,"spots":[[T.NAMED[0]+Vector2(0,1.6),"Leggi",tag.bind(g,0),0,2.8],[T.NAMED[1]+Vector2(0,1.6),"Leggi",tag.bind(g,1),1,2.8],[T.NAMED[2]+Vector2(0,1.6),"Leggi",tag.bind(g,2),2,2.8]]}
				3:
					var spots := []
					for i in 3:
						if not lamps&(1<<i):
							spots.append([Scena.stone(i),"Tocca "+["la neve *","il grano §","il disgelo ~"][i],touch.bind(g,i),-1,2.])
					return {"help":"Tre pietre intorno alla campana: neve, grano, disgelo. «L’anno nasce bianco, si scioglie, e finisce in pane.»"+(" Comincia dalla neve, poi il disgelo." if wrong>1 else ""),"travel":"Torna alle pietre intorno alla campana","spots":spots,"count":"%d/3"%bits(lamps),"goal":T.RUIN,"any":true}
				4: return {"help":"La quarta voce non ha un nome, e nemmeno un corpo: i colpi le passano attraverso. Interrompi il suo canto con V, o fai esplodere due crepe: allora si può ferire.","travel":"Affronta la Quarta Voce","fight":true,"goal":T.RUIN,"spots":[] if g.foes.has(viva.RITE) else [[T.RUIN+Vector2(0,1.2),"Chiama la voce",call_voice.bind(g),-1,3.6]]}
				5: return {"help":"La voce è calma. Puoi darle un nome, o lasciarla dormire.","travel":"Avvicinati alla campana","spots":[[T.RUIN+Vector2(0,1.2),"Parla alla voce",choose_voice.bind(g),-1,3.6]]}
				6: return {"help":"Oria aspetta da settant’anni di sapere com’è finita.","who":"oria"}
		"spiriti":
			match n:
				1: return {"help":"Tre morti sono rimasti attaccati a Valbruma: vicino al pozzo, alla quercia grande, all’albero di Elio. Solo tu li senti.","travel":"Cerca chi non è passato oltre","tally":true,"spots":[[GRAVES[0],"Evoca",raise_.bind(g,0),0,2.8],[GRAVES[1],"Evoca",raise_.bind(g,1),1,2.8],[GRAVES[2],"Evoca",raise_.bind(g,2),2,2.8]]}
				2: return {"help":"Il figlio di nessuno non vuole essere chiamato. Interrompi il suo canto, o spezzalo con due crepe.","travel":"Calma lo spirito","fight":true,"goal":GRAVES[2],"spots":[] if g.foes.has(viva.RITE+1) else [[GRAVES[2],"Evoca",angry.bind(g),-1,3.]]}
				3: return {"help":"I tre ti aspettano sotto la quercia grande. Decidi tu che cosa farne.","travel":"Raggiungi la quercia grande","spots":[[Vector2(-40,105.4),"Parla ai tre",choose_dead.bind(g),-1,3.4]]}
				4: return {"help":"Torna da Oria.","who":"oria"}
		"giuramento":
			match n:
				1: return {"help":"Accanto al pozzo c’è una pietra mezza interrata. Le guardie di una volta ci giuravano sopra.","travel":"Raggiungi la pietra accanto al pozzo","spots":[[OATH+Vector2(-.6,1.),"Giura",swear.bind(g),-1,3.]]}
				2: return {"help":"Hai giurato: chi resta tiene la porta. I predoni arrivano dalla strada delle vigne. Non allontanarti dal passaggio a est.","travel":"Tieni la porta a est del villaggio","fight":true,"goal":GATEWAY,"count":"ondata %d di 2"%maxi(1,marks.get(id,0)),"spots":[] if wave>0. or besieged(g) else [[GATEWAY,"Tieni la porta",hold.bind(g),-1,4.]]}
				3: return {"help":"L’ultimo predone ha gettato le armi. Decidi che cosa ne sarà.","travel":"Torna al passaggio a est","spots":[[GATEWAY,"Il prigioniero",prisoner.bind(g),-1,4.5]]}
				4: return {"help":"Nives deve sapere come è andata.","who":"nives"}
		"sigillo":
			match n:
				1: return {"help":"Il sigillo è dietro il posto di guardia. Di notte le guardie girano: non farti vedere. Fermo si nota meno che di corsa, e la nebbia aiuta."+("" if dark() else " Aspetta la notte, o riposa alla locanda."),"travel":"Entra dietro il posto di guardia" if dark() else "Aspetta che faccia notte","spots":[[SEAL,"Prendi il sigillo",steal.bind(g),-1,1.9]] if dark() else [],"goal":SEAL,"count":"sospetto %d%%"%int(suspicion*100.) if suspicion>0. else ""}
				2: return {"help":"Hai il sigillo. Puoi portarlo a Sabina, come d’accordo, o renderlo a Nives e dirle chi lo voleva.","who":"sabina","also":"nives"}
		"ritorno":
			return {"help":"I Gabellieri hanno rialzato le bandiere. Finché stanno lì, nessuno lavora alla Dogana.","travel":"Riprendi la Dogana","fight":true,"goal":T.CAMP}
	return {}

func dark() -> bool:
	return viva.clock.between(19.,5.5) or viva.fog>.5

func places(g,id: String) -> Array:
	return plan(g,id).get("spots",[]).filter(func(s): return s[3]<0 or not seen(id,s[3]))

func goal(g,id: String) -> Vector3:
	var p := plan(g,id)
	if p.has("who"):
		return viva.folk.where(p.who)
	var here := Vector2(g.hero.position.x,g.hero.position.z)
	var best: Vector2 = p.get("goal",T.LIME)
	if not p.has("goal") or p.get("any",false):
		var least := INF
		for s in places(g,id):
			if here.distance_to(s[0])<least:
				least = here.distance_to(s[0])
				best = s[0]
	return viva.scene.at(best)

func at_hand(g) -> Array:
	if not viva.open(g):
		return []
	for id in TALES:
		if active(id):
			for s in places(g,id):
				if g.near(viva.scene.at(s[0]),s[4]):
					return s
	return []

func verb(g) -> String:
	var s = at_hand(g)
	# With somebody at the throat only the book can still be snatched.
	if s and g.duel.fighting and g.battle_bar.current() and s[1]!="Prendi il registro":
		return ""
	return s[1] if s else ""

func interact(g):
	if verb(g):
		at_hand(g)[2].call()

# The Echo answers at the bell as the button does.
func listen(g):
	if viva.ready and viva.calm(g) and at("campana")==1 and g.near(viva.scene.at(T.RUIN),5.):
		hear(g)

func see(g,id: String,i: int,text: String) -> bool:
	marks[id] = marks.get(id,0)|1<<i
	Foley.play(g.land,"cloth",-6.,.9)
	g.say(text)
	g.save.call_deferred()
	return bits(marks[id])>=3

# ----------------------------------------------------------- talking to people

func waits(g,id: String,who: String) -> bool:
	var p := plan(g,id) if active(id) else {}
	return p.get("who","")==who or p.get("also","")==who

func offered(g,id: String,who: String) -> bool:
	var one: Dictionary = TALES[id]
	if one.giver!=who or at(id)!=0 or one.get("trade",g.path.vocation)!=g.path.vocation:
		return false
	return true

func news(g,who: String) -> String:
	for id in TALES:
		if waits(g,id,who):
			return "?"
	for id in TALES:
		if offered(g,id,who):
			return "!"
	return ""

# Who is needed waits outside at any hour, so that no story stops at night.
func summons(g,who: String) -> String:
	if at("sigillo")==1 and dark():
		var turn := int(viva.folk.clock/14.)
		match who:
			"tullio": return ["cancello","posto","strada nord"][turn%3]
			"dina": return ["strada","cancello"][turn%2]
			"nives": return "dietro fucina"
	if viva.clock.between(20.5,7.5) and who!="ennio":
		for id in TALES:
			if waits(g,id,who):
				return {"rosalba":"locanda","sabina":"panca","nives":"posto","oria":"tiglio","duilio":"dispensa"}.get(who,"")
	return ""

func speech(g,who: String) -> Dictionary:
	var rows := []
	for id in TALES:
		if waits(g,id,who):
			rows.append([TALES[id].title,answer.bind(g,id,who)])
		elif offered(g,id,who):
			rows.append([TALES[id].title,offer.bind(g,id)])
	if who=="ennio" and at("notte")==3:
		return {"say":"Un uomo magro si alza di scatto. Ha le mani di chi scrive e la giacca di chi obbedisce.","rows":rows}
	return {"rows":rows}

func offer(g,id: String):
	var yes := ["Ci penso io",begin.bind(g,id)]
	var no := ["Non ora",g.close]
	var trade: String = g.path.vocation
	match id:
		"notte":
			var aside := "«Tu vedi meglio di noi, al buio.»" if g.path.origin in [1,3] else ("«Tu di chi gira di notte te ne intendi, no?»" if trade in ["ladro","ranger"] else "«Le guardie hanno già altro da guardare.»")
			page(g,"ROSALBA   •   LOCANDIERA","Rosalba abbassa la voce, anche se non c’è nessuno.\n\n«Da sei notti suona una campanella. Tre colpi piccoli. Chi si alza a guardare non trova nessuno. E la mattina, dalla dispensa, manca del pane.»\n\n"+aside+"\n\n«Io non credo ai fantasmi che mangiano. Mi trovi chi è?»",[yes,no])
		"dogana":
			if viva.camp in [viva.FREED,viva.REBUILT,viva.THREATENED]:
				stage[id] = 4
				answer(g,id,"nives")
				return
			page(g,"NIVES   •   SERGENTE DELLE GUARDIE","Nives disegna un cerchio nella polvere con la punta della lancia.\n\n«La vecchia Dogana. La tiene Vidone Lamanera, coi suoi. Fermano i carri, contano le persone, scrivono i nomi. Sempre i nomi.»\n\nCancella il cerchio col piede.\n\n«Io ho tre lance e novanta persone da proteggere. Non posso attaccare. Tu non sei nessuno, qui: e per una volta è un vantaggio.»\n\n«Comincia dall’altura a ovest. Guarda, prima.»",[["Vado a vedere",begin.bind(g,id)],no])
		"campana":
			page(g,"ORIA   •   LA PIÙ VECCHIA","Oria parla guardando il bosco.\n\n«Per ogni bambino si pianta un albero e si suona la campana. L’anno della nebbia nacquero quattro bambini. La campana suonò tre volte. Al quarto rintocco cadde.»\n\n«Nessuno ha mai scritto il quarto nome. Io ero la levatrice.»\n\nTi prende la mano. La sua è leggera come una foglia.\n\n«Sta ancora là, con la bocca in su. E la notte chiama.»",[["Andrò alla campana",begin.bind(g,id)],no])
		"spiriti":
			page(g,"ORIA   •   LA PIÙ VECCHIA","Oria non abbassa gli occhi, come fanno gli altri con te.\n\n«Lo so, che cosa fai. Li senti anche tu, allora. Il mugnaio. La balia. E quello piccolo, che non parla.»\n\n«Tutti mi dicono che sono vecchia. Io dico che sono in tre, e che non riescono ad andarsene.»",[["Li cercherò",begin.bind(g,id)],no])
		"giuramento":
			page(g,"NIVES   •   SERGENTE DELLE GUARDIE","Nives guarda come tieni lo scudo, e poi come tieni la testa.\n\n«Una volta le guardie di Valbruma giuravano. C’è una pietra, accanto al pozzo. Diceva: chi resta tiene la porta.»\n\n«L’ultimo che ha giurato è rimasto. Per questo adesso il sergente sono io.»\n\n«Stasera i predoni provano il passaggio a est. Io non ti chiedo di giurare. Ti dico dov’è la pietra.»",[["Vado alla pietra",begin.bind(g,id)],no])
		"sigillo":
			page(g,"SABINA   •   MERCANTE GIROVAGA","Sabina mette una mela sul banco, la fa sparire, la rimette.\n\n«Le guardie mi hanno sequestrato un sigillo. Ceralacca, un’ape sopra. È mio. Più o meno.»\n\n«Sta dietro il posto di guardia, vicino alla fucina. Di notte girano in due, e la sergente dorme con un occhio solo.»\n\n«Non voglio feriti. Voglio che domattina non sappiano nemmeno che ci sei passato.»",[["Consideralo già tuo",begin.bind(g,id)],no])

func answer(g,id: String,who: String):
	match id:
		"notte":
			night_talk(g,who)
		"dogana":
			if at(id)==4:
				freed_talk(g)
			else:
				viva.mark("falso")
				page(g,"ENNIO   •   EX SCRIVANO" if who=="ennio" else "SABINA   •   MERCANTE GIROVAGA",("Ennio apre il registro e gli tremano le mani, ma solo all’inizio.\n\n«Questa è la mia scrittura. L’ultima riga l’ho scritta io.»" if who=="ennio" else "Sabina annusa la carta, come si fa col formaggio.\n\n«Inchiostro di galla. Sigillo a secco. Ci vogliono dieci minuti e un po’ di faccia tosta.»")+"\n\nScrive, soffia, piega.\n\n«Ecco. Da oggi la Dogana di Valbruma è chiusa per ordine di chi l’ha aperta. Quella gente non ha paura delle spade: ha paura della carta. Appendilo al cippo sulla strada.»",[["Lo appendo",g.close]])
				g.save()
		"campana":
			oria_end(g)
		"spiriti":
			var free: bool = viva.has("spiriti_liberi")
			var got := reward(g,40,3,6 if free else 1,free)
			go(g,id,DONE)
			page(g,"ORIA   •   LA PIÙ VECCHIA",("«Stanotte ho dormito. Da sola, finalmente. È una bella parola, sola, quando la scegli.»\n\nTi mette in mano un involto. «Era della balia. Lei voleva così.»" if free else "Oria ti guarda a lungo. Guarda anche dietro di te.\n\n«Ce li hai addosso. Li senti anche tu che camminano?»\n\nNon ti rimprovera. «Trattali bene. Erano gente.»")+"\n\n"+got,[["Addio, Oria",g.close]])
		"giuramento":
			var spared: bool = viva.has("predone_graziato")
			var got := reward(g,50,4,10,true)
			go(g,id,DONE)
			page(g,"NIVES   •   SERGENTE DELLE GUARDIE",("«Ha chiesto un martello. Dice che sa fare i tetti. Io gli ho dato un martello e una guardia.»\n\nQuasi sorride. «Un voto che tiene la porta è facile. Il tuo l’ha anche aperta.»" if spared else "«Andrà a Pontescuro, davanti a un giudice. Sarà una cosa lunga, noiosa e giusta.»\n\nBatte due volte la lancia a terra. «La legge non è bella. Ma sta in piedi anche quando noi siamo stanchi.»")+"\n\n«Il tuo nome va sulla pietra. Sotto il mio.»\n\n"+got,[["Chi resta tiene la porta",g.close]])
		"sigillo":
			seal_talk(g,who)

func night_talk(g,who: String):
	match at("notte"):
		2:
			page(g,"DUILIO   •   DISPENSIERE","Duilio sta contando. Quando ti vede, perde il conto.\n\n«Il pane? I topi.»\n\nGli mostri un topo che lascia impronte di stivali.\n\n«…Non l’ho rubato. L’ho regalato, che è diverso. Solo che quello che ho regalato non era mio.»",[["«Chi stai nascondendo?»",duilio.bind(g,1)],["«Dimmelo, o lo dico a Nives.»",duilio.bind(g,2)]])
		3:
			var rows := [["Consegnalo a Nives",ennio.bind(g,0)],["Tieni il segreto",ennio.bind(g,1)]]
			if viva.esteem>=10:
				rows.append(["Garantisci tu per lui",ennio.bind(g,2)])
			page(g,"ENNIO   •   DISERTORE","«Ero lo scrivano della Dogana. Scrivevo i nomi di chi pagava. Poi di chi non pagava. Poi mi hanno detto di scrivere quelli dei bambini, e sono scappato.»\n\n«La campanella la suono io. Tre colpi, quando dall’altura vedo che si muovono. È l’unica cosa buona che ho fatto. Mangio il pane di Duilio, lo so.»\n\n"+("«Se mi riprendono, mi appendono al mio stesso registro.»" if pick("duilio")!=2 else "«Duilio ha detto che verrà la sergente. È vero?»"),rows)
		4:
			var text := ""
			var got := ""
			if viva.has("ennio_consegnato"):
				got = reward(g,60,2,4)
				text = "«Uno dei loro. Sotto la mia finestra.» Rosalba si siede. «Hai fatto bene. Credo. Duilio stanotte dorme al posto di guardia anche lui.»\n\nGuarda fuori. «È che adesso la campanella non suona più. E io sto sveglia lo stesso.»"
			elif viva.has("ennio_garante"):
				got = reward(g,40,3,12)
				text = "«Uno di loro che lavora per noi, e la sergente d’accordo?» Rosalba ride, e dentro la locanda qualcuno si volta. «Allora il mondo può ancora cambiare di mercoledì.»\n\n«Domani gli metto un piatto. Uno suo.»"
			else:
				got = reward(g,30,2,7)
				text = "Le dici che la campanella non farà del male a nessuno. Rosalba ti guarda, poi guarda la pentola.\n\n«Va bene. Vuol dire che stasera ne faccio una porzione in più, e che la lascio fuori. Per i fantasmi.»"
			picks["notte_giorno"] = viva.clock.days
			go(g,"notte",DONE)
			page(g,"ROSALBA   •   LOCANDIERA",text+"\n\n"+got,[["Buona notte, Rosalba",g.close]])

func duilio(g,how: int):
	picks["duilio"] = how
	go(g,"notte",3)
	page(g,"DUILIO   •   DISPENSIERE",("«Un uomo. Non un ladro: un uomo.» Si siede su un sacco. «Sta nel capanno qui dietro. Parlaci tu, che io so solo contare.»" if how==1 else "Il colore gli va via dalla faccia. «Nel capanno. Qui dietro.» Poi, piano: «Credevo che fossi diverso da quelli della collina.»"),[["Vado al capanno",g.close]])

func ennio(g,how: int):
	if how==0:
		viva.mark("ennio_consegnato")
		viva.lasting *= 1.3
		picks["notte_giorno"] = viva.clock.days
	else:
		viva.mark("ennio_nascosto")
		if how==2:
			viva.mark("ennio_garante")
		g.atlas.reveal(viva.scene.at(T.BREACH),18.)
	go(g,"notte",4)
	page(g,"ENNIO   •   DISERTORE",["Non scappa. Cammina davanti a te fino al posto di guardia, con le mani bene in vista.\n\nNives lo guarda, guarda te. «Avrà un processo.» Dietro la fucina, qualcuno sta già piantando un palo.\n\nLe guardie sapranno da dove arrivano i Gabellieri: la prossima volta ci metteranno di più a tornare.","Lascia uscire il fiato che teneva da sei notti.\n\n«Allora ti devo una cosa. Nello steccato della Dogana c’è un varco, a sud est, dietro la tenda. L’ho segnato sulla tua mappa. E se trovi il registro, portalo a me: quella scrittura è la mia.»","Lo accompagni tu da Nives. Parli per primo. Dici che ne rispondi.\n\nNives ci pensa il tempo di tre rintocchi. «Se sparisce una forchetta, vengo a cercare te.»\n\nEnnio ti stringe la mano con tutte e due le sue. «C’è un varco nello steccato, a sud est. E se trovi il registro, portalo a me: quella scrittura è la mia.»"][how],[["Torna da Rosalba",g.close]])

func freed_talk(g):
	var how := "La collina è libera, e io non so nemmeno chi ringraziare."
	if viva.has("carta"):
		how = "«Sono usciti in fila, col cappello in mano. Vidone leggeva il foglio e muoveva le labbra. Nessun morto.» Scuote la testa. «Però Vidone cammina ancora. E sa leggere: prima o poi rilegge.»"
	elif viva.has("dogana_affamata"):
		how = "«Prima il fumo, poi la fame, poi tu.» Nives annuisce piano. «Metà di quelli sono tornati a casa loro. È il modo migliore di vincere: averne meno da seppellire.»"
	else:
		how = "«Dalla porta davanti. Hai preso Vidone dalla porta davanti.» Nives guarda la tua arma, poi te. «Ricordami di non farti mai pagare il pedaggio.»"
	var got := reward(g,80,4,10,true)
	go(g,"dogana",DONE)
	page(g,"NIVES   •   SERGENTE DELLE GUARDIE",how+"\n\n«Adesso tocca a noi. Lapo e Fosco dicono che lì ci può stare un mulino. Se i Gabellieri tornano, e torneranno, ti faccio sapere.»\n\n"+got,[["A presto, sergente",g.close]])

func oria_end(g):
	var named: bool = viva.has("voce_nome")
	var got := reward(g,60,5,10,true)
	go(g,"campana",DONE)
	page(g,"ORIA   •   LA PIÙ VECCHIA",("«Quattro.» Oria conta sulle dita. «Ho sentito quattro colpi.»\n\nPiange senza fare rumore, come chi ha avuto tempo di imparare.\n\n«Domani pianto un albero. Il novantaduesimo. No: il quarto.»\n\nDa oggi la voce copre i tuoi passi: nella regione ti sentono più tardi." if named else "«Dorme?»\n\n«Dorme.»\n\nOria chiude gli occhi. «Allora non svegliamola con le nostre ragioni. Volevo darle un nome per me, non per lei.»\n\nDove dorme una voce l’erba cresce: le erbe di luna rendono il doppio.")+"\n\n"+got,[["Riposa, Oria",g.close]])

func seal_talk(g,who: String):
	if who=="sabina":
		page(g,"SABINA   •   MERCANTE GIROVAGA","«Senza un graffio e senza un urlo. Sei sprecato, per l’onestà.»\n\nTende la mano. L’ape di ceralacca, vista da vicino, è la stessa che i Gabellieri mettono sui lasciapassare.",[["Dalle il sigillo",seal_end.bind(g,true)],["Tienilo ancora",g.close]])
	else:
		page(g,"NIVES   •   SERGENTE DELLE GUARDIE","Le metti il sigillo in mano. Nives guarda il gancio vuoto, poi il sigillo, poi te.\n\n«Stanotte sei entrato lì dentro.» Una pausa. «E me lo riporti.»",[["Restituiscilo",seal_end.bind(g,false)],["Tienilo ancora",g.close]])

func seal_end(g,sold: bool):
	var got := ""
	if sold:
		viva.mark("sigillo_sabina")
		viva.mark("carro_salvato")
		got = reward(g,110,2,-2)
	else:
		viva.mark("sigillo_reso")
		got = reward(g,30,4,14,true)
	go(g,"sigillo",DONE)
	page(g,"SABINA   •   MERCANTE GIROVAGA" if sold else "NIVES   •   SERGENTE DELLE GUARDIE",("«Con questo passo da qualunque cancello. E tu, da oggi, paghi il prezzo degli amici.»" if sold else "«Allora mi serve sapere da dove sei entrato, così chiudo il buco. E mi serve uno che sappia entrare.» Ti dà una pacca che è quasi un arresto. «Non dirlo a Tullio.»")+"\n\n"+got,[["Non mi hai visto",g.close]])

# ------------------------------------------------------ things done on the way

func clue(g,i: int):
	if see(g,"notte",i,["Il lucchetto è intatto • Chi entra ha la chiave","Una campanella appesa al tiglio, col filo consumato • Chi la suona è alto, e si nasconde qui","Impronte di stivali chiodati, da soldato • Vengono da est, si fermano, tornano verso la dispensa"][i]):
		go(g,"notte",2)
		g.say("Le tracce portano a una chiave • Parla con Duilio")

func spy(g):
	go(g,"dogana",2)
	g.atlas.reveal(viva.scene.at(T.CAMP),34.)
	page(g,"L’ALTURA","Da qui la Dogana sembra un giocattolo rotto.\n\nTre cataste di scorte, lontane tra loro. Una tenda grande, e dietro un leggio con un libro. Vidone passeggia, enorme: dopo ogni colpo di maglio l’arma gli resta un momento piantata a terra.\n\nLa voce sta sempre dietro una lama. Quando canta, gli altri guariscono.\n\nPuoi entrare dalla porta davanti. Puoi affamarli, bruciando le scorte. O puoi togliere loro il libro: senza carte, quella gente è solo gente.",[["Ho visto abbastanza",g.close]])

func take_book(g):
	viva.mark("registro")
	go(g,"dogana",3)
	Foley.play(g.land,"cloth",-3.,.8)
	g.say("Hai il registro della Dogana • Qualcuno può riscriverlo: "+("cerca Ennio" if viva.has("ennio_nascosto") else "cerca Sabina"))

func hang(g):
	viva.mark("vidone_via")
	viva.free_camp(g,"carta")
	page(g,"IL CIPPO SULLA STRADA","Appendi il foglio e ti metti dietro una vite.\n\nUna guardia lo legge. Ne chiama un’altra. Poi arriva Vidone, e legge tre volte, seguendo le righe col dito.\n\nNon urla. Si toglie il cappello.\n\nAl tramonto la Dogana è vuota, e il cancello batte nel vento.",[["Torna da Nives",g.close]])

# Whichever way it became free, seen by the story.
func freed(g):
	if active("dogana"):
		go(g,"dogana",4)
		g.say("La Dogana è libera • Torna da Nives")

func hear(g):
	go(g,"campana",2)
	Foley.play(g.land,"bell",-3.,.5)
	page(g,"LA CAMPANA CAPOVOLTA","L’acqua nella campana trema, anche se non c’è vento.\n\n«Eravamo quattro» dice qualcosa. Non è una voce: è il punto in cui dovrebbe esserci una voce.\n\n«Agnese. Bruno. Elio. E…»\n\nL’acqua si ferma.\n\n«Dimmi i loro nomi. Forse dopo mi viene il mio.»",[["Cerco gli alberi dei nati",g.close]])

func tag(g,i: int):
	if see(g,"campana",i,["Agnese, nata con la neve • «Era bianco, quando sono arrivata.»","Bruno, nato al raccolto • «C’era odore di pane. Era la fine dell’anno.»","Elio, nato col disgelo • «L’acqua correva dappertutto.»"][i]):
		go(g,"campana",3)
		g.say("Hai i tre nomi • Torna alla campana e tocca le pietre nell’ordine dell’anno")

func touch(g,i: int):
	const ORDER := [0,2,1]
	if ORDER[bits(lamps)]!=i:
		lamps = 0
		wrong += 1
		viva.dress(g)
		g.health = maxi(1,g.health-6)
		Foley.play(g.land,"echo",-2.,.4)
		g.say("Le luci si spengono • Non era quello l’ordine dell’anno")
		return
	lamps |= 1<<i
	viva.dress(g)
	Foley.play(g.land,"bell",-4.,.8+.15*bits(lamps))
	if lamps==7:
		go(g,"campana",4)
		call_voice(g)

func call_voice(g):
	g.say("La Quarta Voce • Non ha corpo: interrompi il canto con V, o spezzala con due crepe")
	Foley.play(g.land,"bell",0.,.4)
	var foe = viva.summon(g,viva.RITE,Foe.ECHO,T.RUIN+Vector2(1.,-4.2),[],1,"Quarta Voce")
	foe.alert = true

func choose_voice(g):
	page(g,"LA QUARTA VOCE","«Non mi avete scritta» dice. Adesso è una voce vera, piccola.\n\n«La levatrice lo sapeva. Nessuno ha pagato per me, nessuno mi ha contata. Quelli che portano via i nomi non mi hanno trovata, perché non c’era niente da portare via.»\n\n«Se mi dai un nome, esisto. Se non me lo dai, dormo. Non so quale delle due fa meno male.»",[["«Ti chiami Alba.»",voice.bind(g,true)],["«Dormi. Resto io, qui, finché ti addormenti.»",voice.bind(g,false)]])

func voice(g,named: bool):
	viva.mark("voce_nome" if named else "voce_dorme")
	go(g,"campana",6)
	Foley.play(g.land,"bell",0.,1. if named else .5)
	page(g,"LA QUARTA VOCE","La campana suona. Una, due, tre volte.\n\nQuattro.\n\nIn tutta Valbruma la gente smette di fare quello che stava facendo." if named else "Resti. L’acqua si ferma a poco a poco, come un respiro.\n\nQuando ti alzi, sulla superficie c’è una foglia. Non si muove più.",[["Torna da Oria",g.close]])

func raise_(g,i: int):
	if see(g,"spiriti",i,["Il mugnaio annegato • «La ruota gira ancora? Allora posso aspettare.»","La balia sotto la quercia • «Ne ho cullati cento. Nessuno ha cullato me.»","Il figlio di nessuno • Non risponde. L’aria diventa fredda"][i]):
		go(g,"spiriti",2)
		if i==2:
			angry(g)
		else:
			g.say("Il figlio di nessuno si agita • Torna all’albero di Elio")

func angry(g):
	var foe = viva.summon(g,viva.RITE+1,Foe.ECHO,GRAVES[2]+Vector2(0,4.2),[],0,"Il figlio di nessuno")
	foe.alert = true
	g.say("Il figlio di nessuno • Non vuole essere chiamato")

func choose_dead(g):
	page(g,"I TRE SOTTO LA QUERCIA","Il mugnaio gocciola. La balia tiene per mano il piccolo, che guarda le tue mani.\n\n«Tu puoi mandarci via» dice la balia. «O puoi tenerci. Abbiamo ancora un po’ di forza, e tu ne avrai bisogno.»\n\nNon è una minaccia. È quasi un’offerta.",[["Lasciali andare",dead.bind(g,true)],["Legali a te",dead.bind(g,false)]])

func dead(g,free: bool):
	viva.mark("spiriti_liberi" if free else "spiriti_legati")
	go(g,"spiriti",4)
	page(g,"I TRE SOTTO LA QUERCIA","Dici le parole al contrario, come si slaccia un nodo.\n\nIl mugnaio va per primo. La balia si volta una volta sola. Il piccolo ti fa ciao, con la mano di chi l’ha appena imparato." if free else "Stringi il nodo. Il mugnaio abbassa la testa, la balia copre gli occhi al piccolo.\n\nDa adesso, a Valbruma, ogni nemico che cade ti restituisce un po’ di vita: sono loro, che lavorano.",[["Torna da Oria",g.close]])

func swear(g):
	page(g,"LA PIETRA DEL GIURAMENTO","CHI RESTA TIENE LA PORTA.\n\nSotto, nomi. L’ultimo è inciso peggio degli altri, come da qualcuno che aveva fretta.\n\nNon ti chiede di vincere. Ti chiede di esserci.",[["Giura",sworn.bind(g)],["Non ancora",g.close]])

func sworn(g):
	g.close()
	go(g,"giuramento",2)
	Foley.play(g.land,"bell",-3.,.8)
	g.say("Hai giurato • Raggiungi il passaggio a est e tieni la porta")

func besieged(g) -> bool:
	return g.foes.keys().any(func(k): return k>=viva.RITE+10 and k<viva.RITE+20)

func hold(g):
	marks["giuramento"] = 1
	raiders(g,0)

func raiders(g,n: int):
	g.say(["Predoni sulla strada delle vigne • Tieni la porta","Seconda ondata • Con loro c’è un caporale"][n])
	Foley.play(g.land,"bell",-4.,1.2)
	for i in 2:
		var foe = viva.summon(g,viva.RITE+10+n*2+i,Foe.HEAD if n and i==0 else Foe.BLADE,Vector2(64+i*2,82+i*2.6),[],0,"Capo dei predoni" if n and i==0 else "Predone")
		foe.post = viva.scene.at(GATEWAY+Vector2(4,i*2-1))
		foe.leash = 70.
		foe.alert = true

func prisoner(g):
	page(g,"IL PRIGIONIERO","È seduto contro il muretto, con le mani sulla testa. Avrà diciott’anni.\n\n«Mi hanno detto: o vieni con noi, o paghi. Non avevo da pagare.»\n\nDietro di te le case hanno ancora le porte chiuse. Qualcuno, da una finestra, ti guarda e aspetta di vedere che cosa vale un giuramento.",[["Offrigli un posto a Valbruma",mercy.bind(g,true)],["Consegnalo alla legge",mercy.bind(g,false)]])

func mercy(g,spare: bool):
	g.close()
	viva.mark("predone_graziato" if spare else "predone_giudicato")
	if not spare:
		viva.lasting *= 1.2
	go(g,"giuramento",4)
	g.say("«Io so fare i tetti» • Torna da Nives" if spare else "Si alza senza una parola • Torna da Nives")

func steal(g):
	go(g,"sigillo",2)
	suspicion = 0.
	g.path.renown += 1
	Foley.play(g.land,"cloth",-6.,1.2)
	g.say("Il sigillo è tuo • Portalo a Sabina, o rendilo a Nives")

# --------------------------------------------------------------- every frame

func tick(g,dt: float):
	wake -= dt
	if wake<=0.:
		wake = 1.
		# The defence of the custom house enters the diary by itself.
		var wanted: bool = viva.camp==viva.THREATENED
		if wanted!=active("ritorno"):
			stage["ritorno"] = 1 if wanted else 0
			if not wanted and tracked=="ritorno":
				tracked = ""
	if at("giuramento")==2 and marks.get("giuramento",0)>0:
		if wave>0.:
			wave -= dt
			if wave<=0.:
				raiders(g,1)
		elif not besieged(g):
			# Left halfway, or beaten: the gate waits, nothing is lost.
			marks["giuramento"] = 0
	if at("sigillo")==1:
		sneak(g,dt)
	else:
		suspicion = 0.

# How much the guards have noticed. Standing still, the dark, the mist and
# their backs help; nobody ever fights: whoever is seen is sent away.
func sneak(g,dt: float):
	caught = maxf(0.,caught-dt)
	var here := Vector2(g.hero.position.x,g.hero.position.z)
	var most := 0.
	if dark() and here.distance_to(SEAL)<16.:
		for who in viva.folk.GUARDS:
			if not viva.folk.shown(who):
				continue
			var way: Vector2 = here-viva.folk.spot(who)
			var gap := way.length()
			if gap>9.5:
				continue
			var actor: Node3D = viva.folk.actors[who]
			var ahead := -actor.global_basis.z
			var front: float = Vector2(ahead.x,ahead.z).normalized().dot(way.normalized())
			if front>.2 or gap<2.2:
				most = maxf(most,(1.-gap/11.)*viva.cover(g))
	suspicion = clampf(suspicion+(most*.62*dt if most>0. else -.22*dt),0.,1.)
	if suspicion>=1. and caught<=0.:
		caught = 6.
		suspicion = 0.
		var fine: int = mini(10,g.satchel.coins)
		g.satchel.coins -= fine
		viva.praise(-1)
		g.hero.position = viva.scene.at(Vector2(0,88.5))
		g.say("«Fermo lì!» Ti riaccompagnano in strada • Multa: %d corone • Puoi riprovare"%fine)

func fell(g,key: int,foe):
	if viva.has("spiriti_legati"):
		g.health = mini(100,g.health+5)
	if key==viva.RITE and at("campana")==4:
		go(g,"campana",5)
		g.say("La Quarta Voce si calma • Parlale")
	elif key==viva.RITE+1 and at("spiriti")==2:
		go(g,"spiriti",3)
		g.say("Il piccolo smette di piangere • I tre ti aspettano sotto la quercia grande")
	elif key>=viva.RITE+10 and key<viva.RITE+20 and at("giuramento")==2 and not besieged(g):
		if marks.get("giuramento",0)==1:
			marks["giuramento"] = 2
			wave = 5.
			g.say("La porta tiene • Ne arrivano altri")
		else:
			go(g,"giuramento",3)
			g.say("La porta ha tenuto • L’ultimo ha gettato le armi")

# ------------------------------------------------------- guide and diary

func guiding(g) -> bool:
	return tracked!="" and active(tracked) and viva.calm(g)

func follow(g,id: String):
	if active(id):
		g.quest.quiet(g)
		tracked = id
		g.refresh()

func target(g) -> Vector3:
	return aim(g,tracked)

func aim(g,id: String) -> Vector3:
	var p := plan(g,id)
	if p.get("fight",false):
		var spots := places(g,id)
		if spots and id!="dogana":
			return viva.scene.at(spots[0][0])
		var foe = nearest(g)
		if foe:
			return foe.actor.position
	return goal(g,id)

func nearest(g):
	var best = null
	var least := 26.
	for key in g.foes:
		if key>=viva.FIRST and key<=viva.LAST:
			var gap: float = g.foes[key].actor.position.distance_to(g.hero.position)
			if gap<least:
				least = gap
				best = g.foes[key]
	return best

func tally(g,id: String) -> String:
	var p := plan(g,id)
	return "%d/3"%bits(marks.get(id,0)) if p.get("tally",false) else p.get("count","")

func guide(g,q):
	var p := plan(g,tracked)
	var title: String = TALES[tracked].title
	var count := tally(g,tracked)
	if count:
		title += " • "+count
	var to := target(g)
	var combat = preload("res://combat_guide.gd")
	var close = combat.focus(g)
	if close and (p.get("fight",false) or close.alert):
		return combat.describe(q,g,title,to,p.get("travel","Difenditi"),p.help)
	if p.has("who"):
		var name_: String = viva.folk.PEOPLE[p.who][0]
		return q.step(g,title,to,viva.folk.REACH,"Raggiungi "+name_,"T Parla con "+name_,[KEY_E],p.help)
	var s = at_hand(g)
	return q.step(g,title,to,s[4] if s else 2.,p.travel,"T "+s[1] if s else p.travel,[KEY_E] if s else [],p.help)

func errands(g) -> Array:
	var list := []
	if not viva.ready:
		return list
	for id in TALES:
		if active(id):
			var one: Dictionary = TALES[id]
			var p := plan(g,id)
			var entry := {"id":"Viva"+id,"icon":one.icon,"tint":one.tint,"title":one.title,"line":p.help.get_slice(". ",0).trim_suffix(".")+".","on":false,"badge":"!" if p.has("who") else "","tally":tally(g,id)}
			if at(id)==1 and id!="ritorno":
				entry.quit = drop.bind(g,id)
			list.append(entry)
	return list

func drop(g,id: String):
	stage[id] = 0
	marks[id] = 0
	if tracked==id:
		tracked = ""
	viva.folk.refresh(g)
	g.save()
