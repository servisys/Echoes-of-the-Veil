extends RefCounted

# Secca: people who have waited years for the tide and fear it may come.
# Three errands open the ladder to Saverna's ship.
const Husk = preload("res://husk.gd")
const Foley = preload("res://foley.gd")
const Scene = preload("res://secca_scena.gd")
const Shore = preload("res://mare_scena.gd")
const Look = preload("res://champion.gd")
const C := Scene.C
const REFLECTED := 8300
const GUARDS := 8400
# Berto stands on the shore, turned toward Valbruma.
const BERTO := Vector3(-5.6,0,-23.)
const SHEETS := [Vector3(7.4,0,19.5),Vector3(-6.6,0,-4.5)]
const NAMES := ["Berto Lanza, cambusiere","Livia Sorgo, gabbiera","Sante e Maso, mozzi"]
enum {WELL,HUSBAND,CREW}
const TONIC := 8
const CHEST := 60
const FOLK := [
	["Orsola","mira",Color(.62,.72,.95),"b9b2a8",Scene.ORSOLA],["Agata","mira",Color(1.2,.62,.5),"2a1b16",Scene.AGATA],
	["Nilde","mira",Color(.7,1.05,.9),"6a4a34",Scene.NILDE],["Fosco","smith",Color(1.05,.85,.6),"4a4038",Scene.FOSCO],
	["","ferry",Color(.8,.9,1.05),"6b5a4c",Scene.IDLERS[0]],["","mira",Color(1.05,.95,.6),"8c8791",Scene.IDLERS[1]],["","ferry",Color(1.1,.8,.75),"2c2622",Scene.IDLERS[2]]]
var met := false
var asked := 0
var done := 0
var pages := 0
# 1 woken, 2 left as he is.
var berto := 0
# The fight at the well and the one beside Berto are under way.
var fight := -1
# The ground outside the two hulls, see secca_vita.gd.
var wider = null
var scene := Scene.new()
var actors := []
var husband: Node3D
var sheets := []

func store(data):
	for key in ["met","asked","done","pages","berto"]:
		data.set_value("secca",key,get(key))

func restore(data):
	met = data.get_value("secca","met",false)==true
	for spec in [["asked",7],["done",7],["pages",7],["berto",2]]:
		var n = data.get_value("secca",spec[0],0)
		set(spec[0],clampi(n,0,spec[1]) if n is int else 0)
	done &= asked
	if done&(1<<HUSBAND) and not berto:
		berto = 2

static func bits(n: int) -> int:
	return (n&1)+((n>>1)&1)+((n>>2)&1)

func active(job: int) -> bool:
	return bool(asked&(1<<job)) and not done&(1<<job)

func finish(g,job: int,fame:=2,coins:=25):
	done |= 1<<job
	g.path.renown += fame
	g.satchel.coins = mini(9999,g.satchel.coins+coins)
	Foley.play(g.land,"coins",-6.,1.)
	g.refresh()
	g.save()
	g.view()

func hold(v: Vector3) -> Vector3:
	var street: Vector3 = C+scene.hold(v-C)
	return wider.hold(v,street) if wider else street

# ---------------------------------------------------------------- fighting

func tick(g,dt: float,town: bool):
	if town:
		attend(g,dt)
	if g.spirit or fight<0:
		return
	if not g.foes.keys().any(func(k): return k>=REFLECTED and k<GUARDS+10):
		return
	# Whoever walks far away gives the fight up.
	var heart: Vector3 = C+Scene.WELL if fight==WELL else Shore.C+BERTO
	if g.hero.position.distance_to(heart)>30.:
		stop(g)

func stop(g):
	fight = -1
	for key in g.foes.keys():
		if key>=REFLECTED and key<GUARDS+10:
			g.land.road.remove(g,key)

func ambush(g,job: int):
	fight = job
	if job==WELL:
		Foley.play(g.land,"gush",-4.,.7)
		g.say("Dal pozzo salgono tre volti, e sono i vostri")
		for i in 3:
			var a := TAU*i/3.+.7
			var f = g.sea.foe(g,REFLECTED+i,Husk.REFLECTION,C+Scene.WELL+Vector3(sin(a),0,cos(a))*3.)
			f.alert = true
			f.wait = .7+.8*i
	else:
		g.say("Arpionieri • «Quello è nostro. Lo teniamo da anni.»")
		for i in 3:
			var a := TAU*i/3.+.5
			var f = g.sea.foe(g,GUARDS+i,[Husk.HARPOONER,Husk.HARPOONER,Husk.STATUE][i],Shore.C+BERTO+Vector3(sin(a),0,cos(a))*6.)
			f.alert = true
			f.wait = .8+.5*i

func fell(g,key: int,at: Vector3):
	g.land.road.spoils(g,at,0,g.loot.CHANCE,3+randi()%5)
	if g.foes.keys().any(func(k): return k>=REFLECTED and k<GUARDS+10):
		return
	if fight==WELL:
		g.say("L’acqua del pozzo è tornata ferma • Dillo a Nilde")
	else:
		g.say("Nessuno lo tiene più • Decidi per Berto")
	fight = -1
	calm |= 1<<(0 if key<GUARDS else 1)

# What has been cleared since the hero arrived. A reload asks for it again.
var calm := 0

# ----------------------------------------------------------------- the town

func near_person(g) -> int:
	for i in 4:
		if g.near(C+FOLK[i][4],2.5):
			return i
	return -1

func verb(g) -> String:
	if g.near(C+Scene.ENTRY,2.3):
		return "Esci"
	if near_person(g)>=0:
		return "Commercia" if near_person(g)==3 else "Parla"
	if active(CREW) and not pages&1 and g.near(C+Scene.ROLL,2.4):
		return "Leggi"
	if active(WELL) and not calm&1 and fight<0 and g.near(C+Scene.WELL,3.1):
		return "Affacciati"
	if g.near(C+Scene.QUAY,2.6):
		return "Sali"
	return ""

func interact(g):
	if g.near(C+Scene.ENTRY,2.3):
		g.sea.travel(g,Shore.C+Shore.GATE+Vector3(0,0,2.),PI)
		return
	var who := near_person(g)
	if who>=0:
		[orsola,agata,nilde,fosco][who].call(g)
	elif verb(g)=="Leggi":
		read(g,0)
	elif verb(g)=="Affacciati":
		g.land.road.sheet(g,"IL POZZO","L’acqua è ferma e nera. Ci trovi la tua faccia.\n\nPoi trovi quella di chi ti sta dietro. Ma dietro di te non c’è nessuno.",[["Tocca l’acqua",func():
			g.close()
			ambush(g,WELL)],["Allontanati",g.close]])
	elif g.sea.step==g.sea.TOWN:
		g.land.road.sheet(g,"LA SCALA DI CORDA","Sale nel buio, fino al fianco di una nave più grande delle altre. In cima, la luce verde.\n\nOrsola ti ferma con una mano. «Prima i vivi. Poi vai a trovare lei.»\n\nIncarichi di Secca: %d su 3."%bits(done),[["Torna in paese",g.close]])
	else:
		var words := "I pioli sono bagnati. È la prima acqua che tocchi da quando hai passato l’arco."
		if g.sea.step==g.sea.DONE:
			words = ["","La nave è vuota e profuma di mare aperto.","Saverna è lassù. La senti canticchiare.","La nave è vuota a metà. L’altra metà è mare."][g.sea.ending]
		g.land.road.sheet(g,"LA SCALA DI CORDA",words,[["Sali sulla nave",func(): g.sea.travel(g,g.sea.ship.C+g.sea.ship.Scene.ENTRY,0.)],["Non ancora",g.close]])

func ask(g,job: int):
	asked |= 1<<job
	g.close()
	g.refresh()
	g.save()
	g.view()

func orsola(g):
	var leave := [["Riprendi il cammino",g.close]]
	var sea = g.sea
	if sea.step==sea.DONE:
		g.land.road.sheet(g,"ORSOLA",["",
			"Ha i piedi nell’acqua e non se n’è ancora accorta. O forse sì.\n\n«Le case galleggiano. Nove anni a dire: quando torna il mare. È tornato, e io non so nuotare. Rido da stamattina.»",
			"«Allora resta lassù, e il mare con lei. Va bene. Abbiamo tolto le corde dalle scale: chi vuole le porta il pane.»\n\n«Una che tiene in braccio il mare intero avrà pur fame.»",
			"«Sale la mattina e scende la sera. Stamattina ho pescato una scarpa. Domani, forse, un pesce.»\n\nGuarda il segno dell’acqua sul fasciame. «Mezzo mare. È la prima cosa giusta che vedo divisa.»"][sea.ending],leave)
		return
	if not met:
		met = true
		g.save()
		var news: String = ["","«Da quando è suonata quella crepa, di notte, l’acqua del pozzo parla. Hai rotto qualcosa di grosso, vero?»","«Tullio dice che ti conosce e non sa da dove. Succede anche a me. Accomodati, chiunque tu sia.»","«Le voci sono arrivate prima di te. Dicono che sai mettere d’accordo chi non si parla. Ci servirebbe.»"][g.land.road.tower.ending]
		g.land.road.sheet(g,"ORSOLA, CAPITANA DI PORTO","Il porto è una strada di assi fra due navi che non sono mai cadute. Alle finestre, facce. Nessuno scende.\n\n«Sono la capitana di un porto senza mare. Prima di ridere, sappi che qui mi obbediscono.»\n\n"+news+"\n\n«La luce verde è Saverna. Vuoi salire da lei, lo vedo. Però qui c’è gente che ha paura: Agata, Nilde e Fosco. Aiuta loro e la scala è tua.»",leave)
		return
	if sea.step>sea.TOWN:
		g.land.road.sheet(g,"ORSOLA","«La scala è in fondo alla strada. Nella stiva l’acqua è rimasta: non fidarti di quello che ci vedi riflesso.»\n\n«E se lei ti parla dell’equipaggio, ascoltala fino in fondo. Nessuno l’ha mai fatto.»",leave)
	elif done==7:
		sea.step = sea.HOLD
		g.path.renown += 1
		g.refresh()
		g.save()
		g.land.road.sheet(g,"ORSOLA","«Tre su tre. Alle finestre hanno ricominciato a litigare, è un buon segno.»\n\nTi mette in mano un gancio di ferro, consumato. «Era di mia madre. Serve a tenersi alla scala quando si ha voglia di scendere.»\n\n«Vai. E se puoi, non farle male. Era la migliore di tutti noi.»\n\nLa scala verso la nave di Saverna è aperta.",leave)
	else:
		g.land.road.sheet(g,"ORSOLA","«Agata sta vicino alla porta e guarda fuori. Nilde non si allontana dal pozzo. Fosco è al suo banco, e finge di non aver bisogno di niente.»\n\nIncarichi di Secca: %d su 3."%bits(done),leave)

func nilde(g):
	var leave := [["Riprendi il cammino",g.close]]
	if done&1:
		g.land.road.sheet(g,"NILDE","«Stamattina ci ho visto dentro solo me. Coi capelli in disordine. Non sono mai stata così contenta di trovarmi brutta.»",leave)
	elif calm&1:
		finish(g,WELL)
		g.land.road.sheet(g,"NILDE","Si affaccia piano, poi del tutto.\n\n«Sono io. Soltanto io.»\n\n«Escono dai riflessi, quelli. Sotto l’acqua la lama non li trova: bisogna aspettare che vengano su. Nella nave di Saverna ce n’è pieno.»\n\nFama +2   •   25 corone",leave)
	elif asked&1:
		g.land.road.sheet(g,"NILDE","«Affacciati al pozzo, se hai coraggio. Vengono su sotto i piedi: togliti, e colpisci mentre sono fuori. Poi tornano giù.»",leave)
	else:
		g.land.road.sheet(g,"NILDE","«È l’unico pozzo che abbiamo. Da un mese, chi beve si vede accanto uno che non c’è. Ieri quello ha bevuto per primo.»\n\n«Io non mi affaccio più. Tu sì?»",[["Ci penso io",ask.bind(g,WELL)],["Non ora",g.close]])

func agata(g):
	var leave := [["Riprendi il cammino",g.close]]
	if done&2:
		g.land.road.sheet(g,"AGATA",["","«Ha chiesto se avevo chiuso la porta. Quindici secondi di vita e chiede della porta. Era proprio lui.»","«Vado a trovarlo la sera. Gli racconto chi è nato. Non risponde, ma non rispondeva neanche prima.»"][berto],leave)
	elif berto:
		finish(g,HUSBAND)
		g.land.road.sheet(g,"AGATA",["","Le racconti tutto. Anche della porta.\n\nRide, e poi smette, e poi ride ancora. «L’avevo chiusa. Diglielo, se lo rivedi. L’avevo chiusa.»","Le dici che è ancora là, e che guarda verso casa.\n\n«Allora non si è pentito. Si è solo voltato a salutare.» Si asciuga le mani, che sono asciutte. «Hai fatto bene a chiedere a me prima che alla spada.»"][berto]+"\n\nFama +2   •   25 corone",leave)
	elif asked&2:
		g.land.road.sheet(g,"AGATA","«È sulla riva, dopo le costole della nave, verso il faro. Ha una mano sugli occhi. Lo riconosci perché è l’unico che sorride.»",leave)
	else:
		g.land.road.sheet(g,"AGATA","Guarda la porta del paese, non te.\n\n«Mio marito portava me, il bambino e una pentola. Ha detto: aspetta, ho lasciato aperto. E si è voltato.»\n\n«Berto è là fuori. Di sale. Si dice che chi ha una voce come la tua possa svegliarli per un momento. Un momento solo, poi si disfano.»\n\n«Non so che cosa voglio. Vai a vederlo, e decidi tu quello che io non riesco.»",[["Vado da Berto",ask.bind(g,HUSBAND)],["Non ora",g.close]])

func fosco(g):
	var rows := []
	if g.satchel.tonics<9:
		rows.append(["Tonico di achillea • %d corone"%TONIC,buy.bind(g,0)])
	rows.append(["Cassa di mare chiusa • %d corone"%CHEST,buy.bind(g,1)])
	var words := "«Merce ripescata. Cioè, raccolta: qui non si pesca. La cassa non l’ho aperta, parola mia. Dentro c’è di che vestirsi o di che picchiare.»\n\nHai %d corone."%g.satchel.coins
	if active(CREW):
		words = "«Un foglio è qui in paese, inchiodato in fondo alla strada. Gli altri due sono sulla riva: uno presso la prima nave, uno presso quella coricata, dopo la seconda lanterna.»\n\nFogli trovati: %d su 3.   Hai %d corone."%[bits(pages),g.satchel.coins]
	if not asked&4:
		words = "Un uomo grosso conta bottoni. Quando ti avvicini ricomincia da capo.\n\n«Navigavo con lei. Con Saverna. La notte della tempesta avevo la febbre e sono rimasto a terra. Trentuno uomini, e il ruolo d’equipaggio strappato in tre.»\n\n«Se le portassi i nomi, forse si ricorderebbe che erano persone. Trovali. I fogli li ha sparsi il vento, uno è qui in fondo alla strada.»"
		rows.push_front(["Cerco i fogli",ask.bind(g,CREW)])
	elif pages==7 and not done&4:
		finish(g,CREW)
		words = "Legge i nomi ad alta voce, uno per uno. Al sesto si ferma. Riprende.\n\n«Sante e Maso avevano dodici anni in due. Così dicevano, per far ridere.»\n\n«Tienili tu. Quando lei alzerà la marea, chiamali: chi è là dentro li sente, e la terrà ferma per te.»\n\nFama +2   •   25 corone"
	rows.append(["Riprendi il cammino",g.close])
	g.land.road.sheet(g,"FOSCO, RIGATTIERE",words,rows)

func buy(g,what: int):
	var price: int = [TONIC,CHEST][what]
	if g.satchel.coins<price:
		g.close()
		g.say("Fosco • «Con quelle, al massimo, un bottone.»")
		return
	if what==0 and g.satchel.tonics>=9:
		return
	g.satchel.coins -= price
	Foley.play(g.land,"coins",-6.,1.)
	if what==0:
		g.satchel.tonics += 1
		g.save()
		fosco(g)
		return
	g.close()
	var at: Vector3 = g.hero.position
	g.loot.lay(g,{"id":g.loot.choose(1),"coins":0,"at":g.loot.clear(g,at,Vector3.FORWARD.rotated(Vector3.UP,g.yaw)*1.5),"level":0},C+Scene.FOSCO)
	g.save()
	g.say("La cassa si apre con un colpo di tacco")

# ---------------------------------------------------------------- the shore

func shore_verb(g) -> String:
	if active(CREW):
		for i in 2:
			if not pages&(2<<i) and g.near(Shore.C+SHEETS[i],2.5):
				return "Leggi"
	if active(HUSBAND) and not berto and fight<0 and g.near(Shore.C+BERTO,2.7):
		return "Decidi" if calm&2 else "Tocca"
	return ""

func shore_act(g):
	if shore_verb(g)=="Leggi":
		for i in 2:
			if not pages&(2<<i) and g.near(Shore.C+SHEETS[i],2.5):
				read(g,i+1)
				return
	if not calm&2:
		g.land.road.sheet(g,"BERTO","Un uomo di sale con una mano sugli occhi. Sorride. Ai suoi piedi il sale è pieno di impronte, e girano tutte intorno a lui.\n\nQualcuno lo sta usando come esca.",[["Avvicinati",func():
			g.close()
			ambush(g,HUSBAND)],["Allontanati",g.close]])
		return
	g.land.road.sheet(g,"BERTO","Adesso c’è silenzio. Potresti chiamarlo: si sveglierebbe, per il tempo di un respiro, e poi più niente.\n\nOppure potresti lasciarlo lì, voltato verso casa.",[["Chiamalo per nome",judge.bind(g,1)],["Lascialo guardare",judge.bind(g,2)],["Pensaci ancora",g.close]])

func judge(g,which: int):
	berto = which
	if which==1:
		g.sea.burst(g,Shore.C+BERTO)
	g.refresh()
	g.save()
	g.land.road.sheet(g,"BERTO",["","Il sale si apre come un guscio. Un uomo respira, ti guarda e non capisce chi sei.\n\n«Agata. Ha chiuso la porta?»\n\nGli dici di sì. Annuisce, sollevato. Il vento se lo porta via tutto in una volta, piano, dalla parte del mare.","Gli togli dalle spalle le reti degli arpionieri. Non cambia niente, tranne che adesso sembra soltanto uno che si è fermato a guardare.\n\nE ha una bella vista: da qui si vede il faro acceso."][which]+"\n\nTorna da Agata, a Secca.",[["Riprendi il cammino",g.close]])

func read(g,i: int):
	pages |= 1<<i
	g.refresh()
	g.save()
	g.view()
	Foley.play(g.land,"gush",-16.,1.9)
	g.land.road.sheet(g,"RUOLO D’EQUIPAGGIO","La carta è rigida di sale. Molti nomi si leggono ancora. In cima a questa parte del foglio, più grande degli altri:\n\n«%s»\n\nFogli trovati: %d su 3."%[NAMES[i],bits(pages)]+("\n\nRiportali a Fosco, a Secca." if pages==7 else ""),[["Conserva il foglio",g.close]])

# ---------------------------------------------------------------- guidance

# Where the story points while the errands are open.
# From inside the town, or as if one were there.
func target(g,inside=null) -> Vector3:
	var home: bool = inside if inside!=null else g.sea.place(g.hero.position)==g.sea.TOWNSHIP
	var gate: Vector3 = Shore.C+Shore.GATE
	var out: Vector3 = C+Scene.ENTRY
	if not met:
		return C+Scene.ORSOLA if home else gate
	if done==7:
		return C+Scene.ORSOLA if home else gate
	var spots := []
	for i in 3:
		var folk: Vector3 = C+[Scene.NILDE,Scene.AGATA,Scene.FOSCO][i]
		if done&(1<<i):
			continue
		if not asked&(1<<i):
			spots.append(folk)
		elif i==WELL:
			spots.append(folk if calm&1 else C+Scene.WELL)
		elif i==HUSBAND:
			spots.append(folk if berto else Shore.C+BERTO)
		elif pages==7:
			spots.append(folk)
		else:
			if not pages&1:
				spots.append(C+Scene.ROLL)
			for j in 2:
				if not pages&(2<<j):
					spots.append(Shore.C+SHEETS[j])
	var best := INF
	var goal := Vector3.ZERO
	for spot: Vector3 in spots:
		var here: bool = (g.sea.place(spot)==g.sea.TOWNSHIP)==home
		var gap: float = g.hero.position.distance_to(spot) if here else 500.
		if gap<best:
			best = gap
			goal = spot if here else (out if home else gate)
	return goal

func guide(g,q):
	var combat = preload("res://combat_guide.gd")
	var goal := target(g)
	if combat.focus(g):
		return combat.describe(q,g,"Secca",goal,"","I riflessi camminano sotto l’acqua, dove la lama non arriva. Togliti dal cerchio e colpiscili mentre sono fuori. Eco li tira su. Gli arpionieri tirano dritto.")
	var home: bool = g.sea.place(g.hero.position)==g.sea.TOWNSHIP
	var title := "Secca • Incarichi %d/3"%bits(done)
	if goal==Shore.C+Shore.GATE:
		return q.step(g,title,goal,3.2,"Torna alla porta di Secca","F Entra",[KEY_E],"Secca è il paese fra le due navi, oltre il faro.")
	if goal==C+Scene.ENTRY:
		return q.step(g,title,goal,2.2,"Esci sulla riva","F Esci",[KEY_E],"Quello che manca è fuori, sulla riva.")
	if not home:
		if goal==Shore.C+BERTO:
			return q.step(g,"L’uomo di sale",goal,2.6,"Cerca Berto oltre la nave sventrata","F "+("Decidi" if calm&2 else "Tocca la statua"),[KEY_E],"Berto si è voltato per controllare la porta di casa. Agata aspetta di sapere.")
		return q.step(g,"Il ruolo d’equipaggio • %d/3"%bits(pages),goal,2.4,"Cerca il foglio vicino alla nave","F Leggi",[KEY_E],"Tre fogli con i nomi dell’equipaggio di Saverna.")
	if goal==C+Scene.WELL:
		return q.step(g,"Il pozzo",goal,3.,"Vai al pozzo di Secca","F Affacciati",[KEY_E],"Qualcosa esce dai riflessi. Colpiscilo mentre è fuori dall’acqua.")
	if goal==C+Scene.ROLL:
		return q.step(g,"Il ruolo d’equipaggio • %d/3"%bits(pages),goal,2.3,"Un foglio è inchiodato in fondo alla strada","F Leggi",[KEY_E],"Tre fogli con i nomi dell’equipaggio di Saverna.")
	for person in 4:
		if goal==C+FOLK[person][4]:
			return q.step(g,title,goal,2.4,"Parla con "+FOLK[person][0],"F Parla con "+FOLK[person][0],[KEY_E],"Aiuta Agata, Nilde e Fosco. Poi Orsola ti lascerà salire sulla nave di Saverna.")
	return q.step(g,title,goal,2.4,"Segui il rombo","F Parla",[KEY_E],"")

# ---------------------------------------------------------------- the place

# People come to life the first time the hero is here.
func populate(g):
	for i in FOLK.size():
		var plan: Array = FOLK[i]
		var actor = g.land.figure(C+plan[4],"4a4038","ffb060")
		actor.look = Look.attach(actor,plan[1],plan[2],"",Color(plan[3]))
		actor.rotation.y = atan2(plan[4].x,0.) if absf(plan[4].x)>.1 else 0.
		actor.set_meta("rest",actor.rotation.y)
		actors.append(actor)
		if plan[0]:
			label(actor,plan[0])

static func label(actor: Node3D,name_: String):
	var plate := Label3D.new()
	actor.add_child(plate)
	plate.text = name_
	plate.position.y = 2.45
	plate.font_size = 36
	plate.outline_size = 9
	plate.pixel_size = .0009
	plate.fixed_size = true
	plate.modulate = Color("ffdf92")
	plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plate.visibility_range_end = 14.

func attend(g,dt: float):
	for actor in actors:
		actor.visible = not g.spirit
		var way: Vector3 = g.hero.position-actor.position
		var gap := way.length()
		if gap>24.:
			continue
		var turn: float = atan2(-way.x,-way.z) if gap<5. and gap>.3 else actor.get_meta("rest")
		actor.rotation.y = lerp_angle(actor.rotation.y,turn,1.-exp(-dt*2.4))
		actor.look.play("Talk" if gap<2.8 else "Wait",.45)
		actor.look.player.advance(dt)

# Berto and the two sheets that belong to the shore.
func shore(coast,land):
	husband = Node3D.new()
	coast.stage.add_child(husband)
	husband.position = BERTO
	var body := MeshInstance3D.new()
	body.mesh = coast.turned_mesh
	body.material_override = coast.crust_of()
	husband.add_child(body)
	husband.rotation.y = PI
	preload("res://passage.gd").light(husband,Vector3(0,1.7,.2),Vector2(2.2,2.2),Color("ffcf7a"),false)
	for i in 2:
		var post := MeshInstance3D.new()
		var pole := BoxMesh.new()
		pole.size = Vector3(.12,1.9,.12)
		post.mesh = pole
		post.material_override = land.materials["392b30"]
		coast.stage.add_child(post)
		post.position = SHEETS[i]+Vector3(0,.95,-.06)
		var side := 0.
		var leaf: Node3D = Scene.page(coast.stage,SHEETS[i]+Vector3(0,1.5,.03),side)
		sheets.append([post,leaf])

func refresh():
	if husband:
		husband.visible = berto!=1 and asked&(1<<HUSBAND)!=0
		for i in 2:
			for node in sheets[i]:
				node.visible = active(CREW) and not pages&(2<<i)
	if scene.roll:
		scene.roll.visible = active(CREW) and not pages&1
