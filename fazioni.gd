extends RefCounted

# Three sides want the valley after the abbey bell was answered. Each one
# remembers what the hero chose in the story, offers three errands and, to
# those it trusts, an oath. The oath brings a power, enemies on the road and
# the night of the three banners.
const Husk = preload("res://husk.gd")
const Foley = preload("res://foley.gd")
const FIRST := 5000
const HUNT := 5600
const CAPTAIN := 90
enum {BELL,WAX,SHORE}
const NAMES := ["Custodi della Campana","Popolo di cera","Riva Nera"]
const PEOPLE := ["Suor Dorotea","Cerasa","Capitan Sauro"]
const TINTS := ["d9a441","e2cfa4","35a3a0"]
const ICONS := ["bell","drama-masks","waves"]
const MEN := ["Penitente dei Custodi","Volto di cera","Uomo della Riva"]
const CHIEFS := ["Fra Martello","La Senza Lacrime","Il Doganiere"]
const RANKS := ["Straniero","Conosciuto","Amico","Fidato","Giurato"]
const STEPS := [20,45,70]
const PLACES := [Vector3(3.9,0,-3.2),Vector3(5.2,0,-175.6),Vector3(-6.4,0,40.6)]
const WANTS := ["Vogliono che le campane suonino e che ogni morto passi oltre.","Vogliono indietro i volti che il re ha rubato, e li cercano sotto ogni maschera.","Vendono ciò che resta delle anime, in bottiglia. Pagano bene."]
const POWERS := ["Rintocco • Ogni nemico abbattuto interrompe i colpi di chi gli sta vicino","Volto di cera • I nemici comuni ti notano solo da vicino, e il primo colpo a sorpresa fa il doppio","Pedaggio • Ogni nemico abbattuto ti rende 4 vita e 3 corone"]
const STRONG := ["Rintocco • Torna ogni 3 secondi","Volto di cera • Il primo colpo a sorpresa fa il triplo","Pedaggio • Ogni nemico abbattuto rende 8 vita e 6 corone"]
const TASKS := [["Una fiamma per i dimenticati","La fossa sul fiume","La tomba senza strada"],["Il ladro alla porta","Tre volti uguali","L’ultima maschera"],["Carico nero","La bottiglia che canta","Merce del re"]]
const VIGILS := [Vector3(-8.4,0,-13.5),Vector3(8.8,0,71),Vector3(-7.4,0,-68)]
const VIGIL := 26.
const RING := 5.2
# How far the voice of one of the three carries.
const EARSHOT := 2.8
const LINE := [Vector3(-2.7,0,-143.4),Vector3(0,0,-144.4),Vector3(2.7,0,-143.4)]
const STASH := Vector3(5.6,0,101)
const WATCH := [Vector3(0,0,90),Vector3(0,0,74),Vector3(0,0,56)]
const ARENA := Vector3(0,0,-20)
const ASKS := [
	["«Hai liberato una valle intera e non sai accendere una candela? Bene. Si impara.»\n\n«A ovest della strada per l’abbazia c’è una fossa che nessuno veglia. Accendi la lampada e resta con lei. Verranno in tanti: la luce la sentono tutti, anche quelli che non dovrebbero.»",
	"«La seconda è sul fiume, a sud del guado. Li hanno sepolti dove l’acqua arriva. Ogni primavera si svegliano bagnati e di cattivo umore.»\n\n«Accendi e resta. Se ti allontani la fiamma si perde, e si perdono anche loro.»",
	"«L’ultima è oltre il cancello, sulla strada delle lapidi. È mia madre. Non te lo dico per farti pena: te lo dico perché picchia forte.»\n\n«Accendi, resta, e non lasciare che spengano quella fiamma. Per favore.»"],
	["«Guardami. No, guardami bene. Questa bocca l’ho scolpita io, l’altra me l’hanno presa.»\n\n«Un ladro di volti prova a uscire dalla città insieme a due dei nostri. Sono fuori dalla porta. Parla con tutti e tre. Chi ha rubato una faccia non sa che cosa c’è dietro.»",
	"«Ne abbiamo fermati altri tre. Si somigliano tutti: è il problema di quando i volti li fa la stessa persona. Io.»\n\n«Il ladro sa copiare le parole. Non sa copiare quello che fa male.»",
	"«L’ultimo è il più bravo. Porta in giro una faccia che conosco.»\n\nCerasa si tocca la guancia di cera, dove non c’è niente.\n\n«È la mia. Smascheralo, e riportamela.»"],
	["«Tu mi piaci: arrivi, combatti, non fai domande. Ne farai una adesso, quindi ti rispondo prima. Sì, sono anime.»\n\n«Tre bottiglie, nascoste in fondo a Valbruma. I Custodi pattugliano la strada con le lanterne. Portamele intere. Ogni colpo che prendi ne rompe una.»",
	"«Questa volta ce n’è una che canta. Non ascoltarla: è una ninna nanna, e tu devi camminare.»\n\n«Stesso posto, stessa strada. I Custodi hanno raddoppiato gli uomini. Lo prendo come un complimento.»",
	"«Ultimo carico. Sono uomini del re. Generali, credo. Valgono più di questo borgo e di quello dopo.»\n\n«Non chiedermi chi li compra. Portali qui, e avrai un posto alla mia tavola.»"]]
const THANKS := [
	["«Li ho sentiti passare. Uno ha detto grazie, un altro ha detto finalmente.»","«Il fiume è più silenzioso. Stanotte dormono asciutti.»","Dorotea ascolta a lungo. Poi si asciuga le mani sul grembiule, anche se sono asciutte.\n\n«Mi ha chiesto se mangio. Sì, mamma. Mangio.»"],
	["«Una faccia in meno in giro senza padrone. La metto con le altre. Un giorno qualcuno verrà a chiederla.»","«Hai orecchio. Io ho solo dita. Insieme facciamo quasi una persona.»","Cerasa prende il volto con due mani, come si prende un uccello.\n\nNon lo indossa. «È più giovane di me», dice. «Lasciamola dormire.»"],
	["«Tintinnano. Senti? Vuol dire che sono fresche.»","«Ha smesso di cantare appena l’ho messa in cassa. Peccato. O per fortuna, non so mai.»","Sauro alza la bottiglia contro la luna. Dentro, qualcosa fa il saluto militare.\n\n«Benvenuto a tavola.»"]]
# What the three at the gate say. The thief is the one who has nothing inside.
const VOICES := [
	[["«Mia madre? Rosa. Faceva il pane, e bruciava sempre il primo. Diceva che era per i santi.»",false],["«Mia madre era una donna buona. Come tutte le madri. Aveva due occhi.»",true],["«Non me la ricordo. Ci provo ogni sera. Mi resta solo l’odore del sapone.»",false]],
	[["«Il giorno che me l’hanno preso pioveva. Mi sono coperto la faccia con le mani e non c’era niente da coprire.»",false],["«Non ne parlo. Se ne parlo mi si scioglie la cera sotto gli occhi, e poi Cerasa si arrabbia.»",false],["«È stato molto triste. Ho pianto lacrime. Così si dice, no? Lacrime.»",true]],
	[["«Cerasa? La conosco benissimo. Che cosa vuoi sapere? Dimmi tu, e io ti dico se è giusto.»",true],["«Mi ha rifatto il naso tre volte. Gridava ogni volta. Ma non a me: al naso.»",false],["«Cantava, prima. Adesso muove la bocca e non esce niente. Noi facciamo finta di sentirla.»",false]]]
const OATHS := ["«Una campana non si possiede. Si serve. Suona per chi ami e per chi hai ucciso, con la stessa mano.»\n\nTi porge la corda. È consumata da mani che non ci sono più.",
	"«Ti metterò la cera sul viso una volta sola. Dopo non ti vedranno, finché non sarà tardi. Ma tu saprai sempre chi c’è sotto.»\n\nLe sue dita sono calde.",
	"«Niente mani sul cuore. Da noi si beve. Chi cade per mano tua paga il pedaggio: un po’ di fiato, qualche moneta. Funziona così dappertutto, noi lo diciamo.»\n\nTi versa da bere. Il bicchiere è vuoto e pesa."]
var esteem := [0,0,0]
var done := [0,0,0]
var met := 0
var sworn := 0
var war := 0
var ending := 0
# One errand for each side: -1 not taken, 0 taken, 1 under way, 2 to be told.
var stage := [-1,-1,-1]
# What the screen follows: the errand of a side, or -1 for the banners.
var job := -1
var tracked := false
var time := 0.
var flame := 1.
var wave := 0
# The patrols that already came out against the bottles.
var patrols := 0
var flasks := 0
var life := 0
var heard := 0
var toll := 0.
var prowl := 150.
var clock := 0.
var round := 0
var pause := 0.
var actors: Array[Node3D] = []
var plates := []
var props := {}
var suspects := []
var banners := []

func store(data):
	for key in ["esteem","done","met","sworn","war","ending","job","stage","tracked"]:
		data.set_value("fazioni",key,get(key))
	# Older versions of the game know one errand only.
	data.set_value("fazioni","phase",maxi(0,stage[job]) if job>=0 else 0)

func restore(data):
	for key in ["esteem","done"]:
		var list = data.get_value("fazioni",key,[])
		if list is Array and list.size()==3:
			for i in 3:
				if list[i] is int:
					get(key)[i] = clampi(list[i],-40 if key=="esteem" else 0,100 if key=="esteem" else 3)
	for spec in [["met",7],["sworn",3],["war",3],["ending",2]]:
		var v = data.get_value("fazioni",spec[0],0)
		set(spec[0],clampi(v,0,spec[1]) if v is int else 0)
	var j = data.get_value("fazioni","job",-1)
	job = clampi(j,-1,2) if j is int else -1
	stage = [-1,-1,-1]
	var list = data.get_value("fazioni","stage",[])
	if list is Array and list.size()==3:
		for i in 3:
			stage[i] = clampi(list[i],-1,2) if list[i] is int else -1
	elif job>=0:
		# A journey saved when only one errand could be taken.
		var p = data.get_value("fazioni","phase",0)
		stage[job] = clampi(p,0,2) if p is int else 0
	for i in 3:
		if done[i]>2:
			stage[i] = -1
		elif stage[i]==1 or i==SHORE and stage[i]==2:
			stage[i] = 0
	if job>=0 and stage[job]<0:
		job = -1
	if not sworn:
		war = 0
	elif war==0 or war==2:
		war = 1
	if war<3:
		ending = 0
	elif not ending:
		ending = 1
	tracked = data.get_value("fazioni","tracked",false)==true and (job>=0 or war==1)

func open(g) -> bool:
	return g.archive.choice!=0 and not g.party

func known(g,i: int) -> bool:
	return open(g) and (i!=WAX or g.land.road.town.met)

func calm(g) -> bool:
	return open(g) and not g.spirit and not g.descent.level and not g.archive.inside(g) and not g.isle.within(g.hero.position) and not g.sea.within(g.hero.position) and not g.land.abroad(g.hero.position) and not g.raid.on()

func rank(i: int) -> int:
	return 4 if sworn==i+1 else STEPS.filter(func(s): return esteem[i]>=s).size()

# What this side thinks of the story so far, told once at the first meeting.
func opinion(g,i: int) -> Array:
	match i:
		BELL:
			return [18,"«Hai liberato le anime dell’abbazia. Qui dentro si è sentito.»"] if g.stage==3 else [6,"«Hai legato i morti alla campana. Non dirò che capisco. Ti guardo e aspetto.»"]
		WAX:
			var n: int = g.land.road.town.given()
			return [8+4*n,"«Hai ridato il nome a %s dei nostri. Io ho ridato loro la faccia. Siamo colleghi.»"%["nessuno","uno","due","tre"][n] if n else "«Non ti conosco. Qui, di solito, è un complimento.»"]
	return [18,"«Hai tenuto le anime sotto chiave. Finalmente qualcuno che capisce il valore delle cose.»"] if g.stage==4 else [6,"«Quello che ha liberato mezza valle gratis. Gratis! Mi hai quasi rovinato.»"]

func change(i: int,n: int):
	esteem[i] = clampi(esteem[i]+n,-40,100)

func text(i: int) -> String:
	var r := rank(i)
	var goal: int = STEPS[r] if r<3 else 100
	return "%s   •   Stima %d di %d"%[RANKS[r],esteem[i],goal]

# ------------------------------------------------------------- the errands

func take(g,i: int):
	halt(g,i)
	stage[i] = 0
	follow(g,i)
	Foley.play(g.land,"bell",-8.,[.8,1.3,.6][i])
	g.say("Incarico • "+TASKS[i][done[i]])
	finish(g)

# The errand of a side, or -1 for the night of the banners.
func follow(g,i: int):
	g.quest.quiet(g)
	job = i
	tracked = true
	g.land.ridge.leaving = g.land.Ridge.upon(g.hero.position)

func finish(g):
	g.close()
	g.refresh()
	g.save()
	g.view()

# The first and the last key of the enemies of an errand.
const KEYS := [[0,49],[50,99],[300,399]]

func dismiss(g,first: int,last: int):
	for key in g.foes.keys():
		if key>=FIRST+first and key<=FIRST+last:
			g.land.road.remove(g,key)

# Leaves an errand halfway. It starts again from its first step.
func halt(g,i: int):
	if stage[i]==1:
		dismiss(g,KEYS[i][0],KEYS[i][1])
		stage[i] = 0
	match i:
		BELL:
			time = 0.
			flame = 1.
			wave = 0
		WAX:
			heard = 0
		SHORE:
			flasks = 0
			patrols = 0

func retreat(g):
	if war==2:
		dismiss(g,0,299)
		war = 1
	round = 0
	pause = 0.

func drop(g):
	for i in 3:
		halt(g,i)
	retreat(g)

# The errand is over, told or given up.
func clear(g,i: int):
	halt(g,i)
	stage[i] = -1
	if job==i:
		job = -1
		tracked = false

func fallback(g):
	drop(g)
	for key in g.foes.keys():
		if key>=HUNT and key<g.lands.FIRST:
			g.land.road.remove(g,key)
	prowl = maxf(prowl,120.)

func place(i: int) -> Vector3:
	return PLACES[i]

func post(i:=job) -> Vector3:
	match i:
		BELL:
			return VIGILS[mini(done[BELL],2)]
		WAX:
			return LINE[1]
	return STASH

func arrived(i: int) -> bool:
	return stage[i]==2 or i==SHORE and stage[i]==1

func target(g) -> Vector3:
	if war in [1,2] and job<0:
		return nearest(g,ARENA)
	if job<0:
		return g.hero.position
	if arrived(job):
		return PLACES[job]
	if stage[job]==1:
		return post() if job==BELL else nearest(g,post())
	return unheard(g) if job==WAX else post()

func nearest(g,fallback_: Vector3) -> Vector3:
	var goal := fallback_
	var least := 30.
	for key in g.foes:
		var gap: float = g.hero.position.distance_to(g.foes[key].actor.position)
		if key>=FIRST and key<g.lands.FIRST and gap<least:
			least = gap
			goal = g.foes[key].actor.position
	return goal

func foe(g,key: int,kind: int,at: Vector3,vital:=0,awake:=true):
	var spot: Vector3 = g.land.walkable(at,at)
	var f = g.land.road.add(g,key,kind,spot)
	if vital:
		f.vital = vital
	else:
		f.vital = int(f.vital*maxf(1.,g.isle.strength(g)/g.isle.Ranks.force(g.isle.Ranks.GROWN)))
	g.remaining[key] = f.vital
	f.rank = g.isle.Ranks.level(g,"isola")
	f.alert = awake
	f.wait = .5+.45*(key%3)
	return f

func soldier(g,key: int,side: int,at: Vector3,awake:=true):
	var f = foe(g,key,Husk.SOLDIER,at,0,awake)
	f.title = MEN[side]
	return f

func tick(g,dt: float):
	clock += dt
	toll = maxf(0.,toll-dt)
	pause = maxf(0.,pause-dt)
	attend(g,dt)
	if not calm(g):
		return
	if stage[BELL]==1:
		watch(g,dt)
	if stage[SHORE]>=0:
		smuggle(g,dt)
	if war==2:
		battle(g)
	ambush(g,dt)

func watch(g,dt: float):
	var at := post(BELL)
	var gap: float = g.hero.position.distance_to(at)
	if gap<RING:
		time += dt
		flame = minf(1.,flame+dt*.35)
	else:
		flame -= dt/7.
	if props.has("flame"):
		props.flame.scale = Vector3.ONE*(.45+.75*maxf(0.,flame))*(1.+.06*sin(clock*11.))
		props.light.light_energy = 2.2*maxf(.1,flame)*(1.+.08*sin(clock*13.))
	if flame<=0.:
		halt(g,BELL)
		g.say("La fiamma si è spenta • Riaccendi la lampada")
		Foley.play(g.land,"gush",-6.,1.6)
		g.refresh()
		return
	var plan := [0.,8.,16.]
	if wave<3 and time>=plan[wave]:
		for i in 2+int(wave==2)+int(done[BELL]==2):
			var a: float = TAU*i/3.+wave*1.9
			var weeper := i==1 and wave>0
			var f = foe(g,FIRST+wave*10+i,Husk.MOURNER if weeper else Husk.HUSK,at+Vector3(sin(a),0,cos(a))*6.4,70 if weeper else 95)
			f.title = "Dimenticata" if weeper else "Dimenticato"
			g.impact.sparks(g.land,f.actor.position+Vector3.UP,Color("ffd68a"))
		wave += 1
	if time>=VIGIL and not mine(g,KEYS[BELL]):
		stage[BELL] = 2
		for i in 3:
			g.impact.sparks(g.land,at+Vector3.UP*(1.+i*.7),Color("ffe2a0"))
		Foley.play(g.land,"bell",2.,.7)
		g.say("La fiamma regge da sola • Torna da "+PEOPLE[BELL])
		g.heal(40)
		g.refresh()
		g.save()

func mine(g,keys:=[0,299]) -> bool:
	return g.foes.keys().any(func(k): return k>=FIRST+keys[0] and k<=FIRST+keys[1])

func smuggle(g,dt: float):
	# The patrols walk only while the errand is on.
	for i in WATCH.size():
		var key := FIRST+300+i
		var gap: float = g.hero.position.distance_to(WATCH[i])
		if stage[SHORE]==1 and gap<34. and not g.foes.has(key) and not patrols&(1<<i):
			patrols |= 1<<i
			var f = soldier(g,key,BELL,WATCH[i],false)
			f.notice = 5.8
			f.walk = 7.2
			lantern(f)
			if done[SHORE]>0:
				var other = soldier(g,key+10,BELL,WATCH[i]+Vector3(0,0,2.),false)
				other.notice = 5.
				other.walk = -7.2
	if stage[SHORE]!=1:
		return
	if g.health<life-1:
		flasks -= 1
		g.impact.sparks(g.land,g.hero.position+Vector3.UP*1.2,Color("79e8ff"))
		Foley.play(g.land,"gush",-4.,1.7)
		if flasks<=0:
			halt(g,SHORE)
			g.say("L’ultima bottiglia si è rotta • Ce ne sono altre in fondo a Valbruma")
			g.refresh()
			return
		g.say("Una bottiglia si rompe • Qualcuno, libero, ti sfiora • %d intere"%flasks if flasks>1 else "Una bottiglia si rompe • Ne resta una")
		carry(g)
	life = g.health

func lantern(f):
	var lamp := Node3D.new()
	f.actor.add_child(lamp)
	lamp.position = Vector3(-.45,1.15,-.35)
	var glass := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = .1
	ball.height = .24
	glass.mesh = ball
	glass.material_override = preload("res://champion.gd").ember(Color("ffc060"))
	lamp.add_child(glass)
	var light := OmniLight3D.new()
	lamp.add_child(light)
	light.light_color = Color("ffb45a")
	light.light_energy = 2.4
	light.omni_range = 5.8

# ------------------------------------------------------------- the enemies

# Someone has noticed on which side the hero stands.
func rival(g) -> int:
	if ending==2:
		return -1
	var worst := -1
	for i in 3:
		if sworn and sworn!=i+1 or not sworn and esteem[i]<=-15:
			if worst<0 or esteem[i]<esteem[worst]:
				worst = i
	return worst

func ambush(g,dt: float):
	for key in g.foes.keys():
		if key>=HUNT and key<g.lands.FIRST and not g.foes[key].alert:
			g.land.road.remove(g,key)
	var side := rival(g)
	if side<0 or war in [1,2] or 1 in stage or g.bane.guiding(g) or g.panel:
		return
	var at: Vector3 = g.hero.position
	if absf(at.x)>13. or at.z< -140. or at.z>112. or not g.foes.values().all(func(f): return f.actor.position.distance_to(at)>24.):
		return
	if g.land.MIRA.distance_to(at)<16. or PLACES.any(func(p): return p.distance_to(at)<9.):
		return
	prowl -= dt
	if prowl>0.:
		return
	prowl = 240.
	for i in 2:
		var back: Vector3 = g.facing.rotated(Vector3.UP,PI+(.5 if i else -.5))*7.5
		soldier(g,HUNT+side*100+i,side,at+back)
	Foley.play(g.land,"heart",-2.,1.2)
	g.say(["I Custodi • «Chi spegne una fiamma ne risponde.»","Popolo di cera • «Quella faccia non la meriti.»","Riva Nera • «Il pedaggio, prego.»"][side])

func struck(g,f,damage: int) -> int:
	if sworn!=WAX+1 or not f is Husk or f.alert or f.kind in [Husk.VOICE,Husk.KING]:
		return damage
	f.alert = true
	g.say("Colpo a sorpresa")
	return damage*(3 if ending==1 else 2)

# How far common enemies see the hero.
func veil() -> float:
	return .34 if sworn==WAX+1 else 1.

# Every enemy that falls, whoever it was.
func slain(g,at: Vector3):
	if sworn==BELL+1 and toll<=0.:
		var rung := false
		for f in g.foes.values():
			if f.wind>0. and f.actor.position.distance_to(at)<7. and f.has_method("stagger"):
				f.stagger()
				rung = true
		if rung:
			toll = 3. if ending==1 else 6.
			Foley.at(g.land,at,"bell",-1.,1.1)
			g.impact.sparks(g.land,at+Vector3.UP,Color(TINTS[BELL]))
	elif sworn==SHORE+1:
		g.heal(8 if ending==1 else 4)
		g.satchel.coins = mini(9999,g.satchel.coins+(6 if ending==1 else 3))

func fell(g,key: int,at: Vector3) -> bool:
	if key<FIRST:
		return false
	if key>=HUNT:
		change((key-HUNT)/100,-2)
		g.land.road.spoils(g,at,0,g.loot.CHANCE,5+randi()%5)
		return true
	if war==2:
		if key%100==CAPTAIN:
			g.path.renown += 3
			g.say(CHIEFS[(key-FIRST)/100]+" cade   •   Fama +3")
			g.land.road.spoils(g,at,2,1.,30)
	elif key==FIRST+KEYS[WAX][0] and stage[WAX]==1:
		stage[WAX] = 2
		g.say("Il volto è intatto • Riportalo a "+PEOPLE[WAX])
		g.refresh.call_deferred()
	elif key>=FIRST+KEYS[SHORE][0]:
		g.land.road.spoils(g,at,0,g.loot.SCANT,4)
	return true

# -------------------------------------------------- the night of the banners

func others() -> Array:
	return range(3).filter(func(i): return i!=sworn-1)

func battle(g):
	if g.hero.position.distance_to(ARENA)>27.:
		retreat(g)
		g.say("Hai lasciato il tuo stendardo • Torna a piantarlo")
		g.refresh()
		return
	if mine(g) or pause>0.:
		return
	if round==4:
		war = 3
		g.path.renown += 4
		choice_page(g)
		return
	var side: int = others()[round/2]
	var from := Vector3(0,0,-9) if side!=BELL else Vector3(0,0,-31)
	if round%2==0:
		for i in 3:
			soldier(g,FIRST+side*100+i,side,from+Vector3((i-1)*2.6,0,absf(i-1.)))
		g.say("%s • Arrivano dal %s"%[NAMES[side],"nord" if side==BELL else "sud"])
	else:
		var c = foe(g,FIRST+side*100+CAPTAIN,Husk.CAPTAIN,from,int(560*g.isle.strength(g)))
		c.title = CHIEFS[side]
		c.wait = 1.5
		g.say(CHIEFS[side]+" • "+["«Io suono una volta sola.»","«Non ho lacrime. Usa le tue.»","«Dichiara la merce.»"][side])
	Foley.play(g.land,"bell",0.,.55+.1*round)
	round += 1
	pause = 1.2

func plant_banner(g):
	war = 2
	round = 0
	pause = 2.
	follow(g,-1)
	g.cancel_motion()
	Foley.play(g.land,"bell",3.,.5)
	g.impact.play(g.land,3)
	g.say("Lo stendardo è piantato • Nessuno dormirà stanotte")
	finish(g)

func choice_page(g):
	var own: String = ["I Custodi ti guardano.","Le maschere di cera sono tutte girate verso di te.","Gli uomini della Riva ti guardano."][sworn-1]
	var pair := others()
	g.land.road.sheet(g,"TRE STENDARDI","L’alba è ancora lontana. A terra ci sono due stendardi, e davanti a te due capi in ginocchio, vivi per miracolo o per calcolo.\n\n%s Vogliono vedere a chi hanno creduto.\n\n«%s e %s non hanno più chi li guidi», dice %s. «Puoi piegare le loro bandiere e tenerle. Oppure restituirle.»"%[own,["I Custodi","I volti di cera","Quelli della Riva"][pair[0]],["i Custodi","i volti di cera","quelli della Riva"][pair[1]],PEOPLE[sworn-1]],
		[["Un solo stendardo • Il tuo potere cresce",settle.bind(g,1)],["Tre stendardi • Una tregua per tutti",settle.bind(g,2)]])

func settle(g,which: int):
	ending = which
	war = 3
	if job<0:
		tracked = false
	if which==1:
		change(sworn-1,30)
		for i in others():
			change(i,-30)
		g.say("Un solo stendardo • "+STRONG[sworn-1].get_slice(" • ",1))
	else:
		for i in 3:
			esteem[i] = maxi(esteem[i],STEPS[1])
		g.satchel.coins = mini(9999,g.satchel.coins+60)
		g.satchel.tonics = mini(9,g.satchel.tonics+3)
		g.say("La tregua • Nessuno ti darà più la caccia   •   60 corone, 3 tonici")
	Foley.play(g.land,"bell",3.,.8)
	finish(g)

func swear(g,i: int):
	sworn = i+1
	war = 1
	change(i,10)
	for j in others():
		change(j,-20)
	follow(g,-1)
	Foley.play(g.land,"bell",2.,.6)
	g.impact.sparks(g.land,g.hero.position+Vector3.UP,Color(TINTS[i]))
	g.say(POWERS[i])
	finish(g)

# --------------------------------------------------------------- talking

func at(g) -> int:
	for i in 3:
		if known(g,i) and g.near(PLACES[i],2.7):
			return i
	return -1

# The closest of the three, when close enough to be heard.
func suspect(g) -> int:
	var best := -1
	if stage[WAX]==0:
		var least := EARSHOT
		for i in 3:
			var gap: float = g.hero.position.distance_to(LINE[i])
			if gap<=least:
				least = gap
				best = i
	return best

# Whom to hear next: the closest who has not spoken yet, then anyone.
func unheard(g) -> Vector3:
	var goal: Vector3 = LINE[1]
	var least := INF
	for i in 3:
		var gap: float = g.hero.position.distance_to(LINE[i])
		if (heard==7 or not heard&(1<<i)) and gap<least:
			least = gap
			goal = LINE[i]
	return goal

func verb(g) -> String:
	if not calm(g):
		return ""
	if at(g)>=0:
		return "Parla"
	if war==2:
		return ""
	if stage[BELL]==0 and g.near(post(BELL),2.4):
		return "Accendi"
	if suspect(g)>=0:
		return "Ascolta"
	if stage[SHORE]==0 and g.near(STASH,2.4):
		return "Prendi"
	if war==1 and g.near(ARENA,2.6):
		return "Pianta"
	return ""

func interact(g,alt: bool) -> bool:
	if alt or verb(g)=="":
		return false
	var i := at(g)
	if i>=0:
		talk(g,i)
	elif war==1 and g.near(ARENA,2.6):
		if 1 in stage:
			g.say("Prima finisci l’incarico in corso • "+TASKS[stage.find(1)][done[stage.find(1)]])
		else:
			plant_banner(g)
	elif stage[BELL]==0 and g.near(post(BELL),2.4):
		stage[BELL] = 1
		follow(g,BELL)
		time = 0.
		flame = 1.
		wave = 0
		Foley.play(g.land,"echo",-3.,.6)
		g.say("La lampada è accesa • Resta nella sua luce")
		g.refresh()
	elif suspect(g)>=0:
		question(g,suspect(g))
	else:
		stage[SHORE] = 1
		follow(g,SHORE)
		flasks = 3
		patrols = 0
		life = g.health
		g.say("Tre bottiglie, tiepide • Evita le lanterne dei Custodi")
		g.refresh()
	return true

func question(g,i: int):
	heard |= 1<<i
	var line: Array = VOICES[done[WAX]][i]
	g.land.road.sheet(g,["IL PRIMO","IL SECONDO","IL TERZO"][i],line[0]+"\n\nLa cera del suo viso non ti dice niente. La voce, forse.",
		[["Smascheralo",accuse.bind(g,i)],["Ascolta gli altri",g.close]])

func accuse(g,i: int):
	g.close()
	var right: bool = VOICES[done[WAX]][i][1]
	var thief := 0
	for j in 3:
		if VOICES[done[WAX]][j][1]:
			thief = j
	stage[WAX] = 1
	follow(g,WAX)
	var f = foe(g,FIRST+50,Husk.THIEF,LINE[thief],int((230 if right else 420)*(1.+.2*done[WAX])))
	f.wait = 1.6 if right else .2
	if right:
		f.root = 1.4
		g.say("Ladro di volti • «Come hai fatto?»")
	else:
		change(WAX,-6)
		heavy(g,f)
		g.say("Non era lui • Il ladro ti è già addosso")
	Foley.play(g.land,"flesh",-2.,.8)
	g.impact.sparks(g.land,LINE[thief]+Vector3.UP*1.6,Color("e8d0a0"))
	g.refresh()
	g.view()

func heavy(g,f):
	f.actor.position = g.land.walkable(LINE[1],g.hero.position-g.facing*2.4)

func talk(g,i: int):
	var leave := ["Riprendi il cammino",g.close]
	var head: String = PEOPLE[i].to_upper()+"   •   "+NAMES[i].to_upper()
	if not met&(1<<i):
		met |= 1<<i
		var view_: Array = opinion(g,i)
		change(i,view_[0])
		g.land.road.sheet(g,head,view_[1]+"\n\n"+["Ha le mani nere di corda e una voce che non ha bisogno di essere alta.\n\n«Io tengo il conto dei morti. Non dei nomi: dei morti. Qualcuno deve dire loro che è finita.»","Il suo viso è una maschera dorata, bellissima e immobile. La voce viene da dietro, un po’ in ritardo.\n\n«Il re se n’è presi tanti. I ladri rivendono quello che resta. Io rifaccio le facce, tu trova chi le porta senza diritto.»","È seduto su una cassa che ogni tanto si muove.\n\n«Trasporto cose fragili per gente triste. I Custodi dicono che è un peccato. Il peccato è lo spreco.»"][i],
			[["«Che cosa ti serve?»",talk.bind(g,i)],leave])
		g.save()
		return
	if stage[i]>=0 and arrived(i):
		if i==SHORE:
			g.land.road.sheet(g,head,"Sauro guarda le bottiglie, poi te. %s\n\n«Dammele, e siamo pari. Oppure fai quello che stai pensando. Ce l’hai scritto in faccia.»"%["","Ne è rimasta una sola.","Ne mancano all’appello.","Ci sono tutte."][flasks],
				[["Consegna le bottiglie",deliver.bind(g,i)],["Aprile • Lascia andare le anime",betray.bind(g)],leave])
		else:
			deliver(g,i)
		return
	if stage[i]>=0:
		g.land.road.sheet(g,head,ASKS[i][done[i]],[["Vado",g.close],["Lascia l’incarico",abandon.bind(g,i)]])
		return
	if sworn==i+1:
		if war==1:
			g.land.road.sheet(g,head,"«Gli altri lo sanno già. Stanotte si presentano tutti e due davanti all’abbazia, con le bandiere, come se fosse una festa.»\n\n«Pianta il nostro stendardo sulla strada, prima della campana. E resta in piedi.»",[["Segui il cammino",march.bind(g)],leave])
		else:
			g.land.road.sheet(g,head,["","«Una bandiera sola. Si dorme meglio, dicono. Io ancora no.»","«Tre bandiere al vento, e nessuno che si ammazza. Non pensavo di vederlo da questa parte.»"][ending],[leave])
		return
	if done[i]<3:
		g.land.road.sheet(g,head,ASKS[i][done[i]],[["Accetta • "+TASKS[i][done[i]],take.bind(g,i)],leave])
	elif not sworn and rank(i)==3:
		g.land.road.sheet(g,head,OATHS[i]+"\n\n"+POWERS[i]+".\nPuoi giurare a una sola fazione, e le altre due verranno a chiedertene conto.",[["Giura",swear.bind(g,i)],["Non ancora",g.close]])
	elif not sworn:
		g.land.road.sheet(g,head,"«Hai fatto la tua parte. Ma ho sentito che fai la tua parte anche per gli altri.»\n\nServe più stima per giurare: "+text(i)+".\nPuoi ancora dare una mano.",[["Offri 40 corone • Stima +8",gift.bind(g,i)],leave])
	else:
		g.land.road.sheet(g,head,"«Hai scelto. Anch’io ho scelto, una volta. Parliamo d’altro, finché si può.»" if ending!=2 else "«Tregua. Strana parola. La sto ancora imparando.»",[leave])

func gift(g,i: int):
	if g.satchel.coins<40:
		g.close()
		g.say("Ti mancano %d corone."%(40-g.satchel.coins))
		return
	g.satchel.coins -= 40
	change(i,8)
	Foley.play(g.land,"coins",-6.)
	g.save()
	talk(g,i)

func march(g):
	follow(g,-1)
	finish(g)

func abandon(g,i: int):
	clear(g,i)
	finish(g)

func deliver(g,i: int):
	var n: int = done[i]
	var before := rank(i)
	var share := 18
	if i==SHORE:
		share = 12+3*flasks
		change(BELL,-7)
		change(WAX,-4)
	else:
		change(SHORE,-5)
	reward(g,i,share)
	var extra := ""
	if rank(i)>before:
		extra = "\n\n"+["","Da oggi ti conoscono: 40 corone.","Da oggi sei loro amico: un dono dalle loro casse.","Ora si fidano. Puoi chiedere di giurare."][rank(i)]
		if rank(i)==1:
			g.satchel.coins = mini(9999,g.satchel.coins+40)
		elif rank(i)==2:
			var id: int = g.loot.choose(1)
			extra += "\n"+g.loot.FINDS[id][0]+"   •   "+g.loot.gain(g,id)
	g.land.road.sheet(g,PEOPLE[i].to_upper(),THANKS[i][n]+"\n\n"+text(i)+extra,[["Parla ancora",talk.bind(g,i)],["Riprendi il cammino",g.close]])

func reward(g,i: int,share: int):
	done[i] += 1
	change(i,share)
	clear(g,i)
	g.path.renown += 2
	g.satchel.coins = mini(9999,g.satchel.coins+20+10*done[i])
	Foley.play(g.land,"coins",-6.)
	g.refresh()
	g.save()

# The bottles are opened in front of their owner.
func betray(g):
	var freed := flasks
	done[SHORE] += 1
	change(SHORE,-15)
	change(BELL,6+3*freed)
	clear(g,SHORE)
	g.path.renown += 3
	for i in 4:
		g.impact.sparks(g.land,g.hero.position+Vector3(0,1.+i*.6,0),Color("79e8ff"))
	Foley.play(g.land,"bell",0.,1.2)
	g.refresh()
	g.save()
	g.land.road.sheet(g,"LE BOTTIGLIE","Il tappo salta con un sospiro. Poi un altro. Per un attimo intorno a te c’è gente, in piedi sull’acqua, che si guarda le mani.\n\nSauro non si muove. «Bello», ammette. «Costoso, ma bello.»\n\nI Custodi lo sapranno presto.",[["Riprendi il cammino",g.close]])

# --------------------------------------------------------------- guidance

func guiding(g) -> bool:
	return tracked and calm(g) and (job>=0 or war in [1,2])

func guide(g,q):
	var goal := target(g)
	var combat = preload("res://combat_guide.gd")
	var stop := " Per abbandonarlo, apri il Diario."
	if job<0:
		if war==1:
			return q.step(g,"La notte dei tre stendardi",ARENA,2.6,"Vai sulla strada davanti all’abbazia","F Pianta lo stendardo",[KEY_E],"Le altre due fazioni arriveranno una dopo l’altra, ognuna con il suo capo. Porta qualche tonico.")
		return combat.describe(q,g,"La notte dei tre stendardi • %d/4"%round,goal,"Difendi lo stendardo","Prima gli uomini, poi il capo. Resta vicino allo stendardo.")
	var name: String = TASKS[job][done[job]]
	if arrived(job):
		return q.step(g,name+("" if job!=SHORE else " • %d/3"%flasks),PLACES[job],2.7,"Torna da "+PEOPLE[job]+("" if job!=SHORE else " • Evita le lanterne"),"F Parla a "+PEOPLE[job],[KEY_E],["Riferisci a Suor Dorotea, al borgo.","Riporta il volto a Cerasa, dentro Senzavolto.","Ogni colpo che prendi rompe una bottiglia. Passa lungo i bordi della strada, lontano dalle lanterne."][job]+stop)
	match job:
		BELL:
			if stage[job]==0:
				return q.step(g,name,goal,2.4,"Raggiungi la lampada spenta","F Accendi la lampada",[KEY_E],"Accendi la lampada e difendila finché non arde da sola."+stop)
			var gone: bool = g.hero.position.distance_to(goal)>RING
			return combat.describe(q,g,name+" • %d%%"%mini(99,int(100.*time/VIGIL)),goal,"La fiamma si spegne • Torna nella luce!" if gone else "Resta nella luce della lampada","La fiamma cresce solo se le stai vicino. Se ti allontani si spegne in pochi secondi."+stop)
		WAX:
			if stage[job]==0:
				return q.step(g,name+" • %d/3"%[0,1,1,2,1,2,2,3][heard],goal,EARSHOT,"Raggiungi i tre davanti alla porta di Senzavolto" if not heard else ("Avvicinati a chi non hai ancora ascoltato" if heard!=7 else "Torna da chi vuoi smascherare"),"F Ascolta" if heard!=7 else "F Ascolta e smaschera il ladro",[KEY_E],"Uno dei tre è un ladro di volti. Ascoltali tutti, poi smaschera quello che parla senza ricordare. Se sbagli, il ladro sarà più forte."+stop)
			return combat.describe(q,g,name,goal,"Raggiungi il ladro di volti","Tre colpi di fila, poi un lungo respiro."+stop)
	return q.step(g,name,STASH,2.4,"Raggiungi le bottiglie in fondo a Valbruma","F Prendi le bottiglie",[KEY_E],"Tre bottiglie piene di anime, a sud del pozzo."+stop)

# The three medallions of the page of bonds.
func entries(g) -> Array:
	var list := []
	for i in 3:
		var there := known(g,i)
		var entry := {"id":"Side%d"%i,"icon":ICONS[i],"tint":TINTS[i],"title":NAMES[i],"line":text(i) if met&(1<<i) else "%s ti aspetta %s."%[PEOPLE[i],["al borgo, sulla strada a nord","nella piazza di Senzavolto","al guado, sulla riva sud"][i]],"more":WANTS[i],
			"on":sworn==i+1,"locked":not there,"pips":[mini(3,rank(i)),3]}
		if not there:
			entry.title = "Non ancora scoperto"
			entry.line = "Segui la storia principale."
			entry.more = ""
			entry.pips = [0,0]
		elif sworn==i+1:
			entry.more = STRONG[i] if ending==1 else POWERS[i]
			entry.pips = [0,0]
		if there and stage[i]>=0:
			entry.badge = "!"
			entry.line = TASKS[i][done[i]]
		elif there and sworn==i+1 and war in [1,2]:
			entry.badge = "!"
			entry.line = "La notte dei tre stendardi"
			entry.more = "La trovi nel Diario, tra le missioni in corso."
		list.append(entry)
	return list

func tally(i: int) -> String:
	if stage[i]<0 or stage[i]==2:
		return ""
	if i==BELL:
		return "%d%%"%mini(99,int(100.*time/VIGIL)) if stage[i]==1 else ""
	if i==WAX:
		return "" if stage[i] else "%d/3"%[0,1,1,2,1,2,2,3][heard]
	return "%d/3"%flasks if stage[i]==1 else ""

# The errands in hand and the banners, for the list of the diary.
func errands(g) -> Array:
	var list := []
	if not open(g):
		return list
	for i in 3:
		if stage[i]>=0:
			var told: bool = stage[i]==2
			list.append({"id":"Task%d"%i,"icon":ICONS[i],"tint":TINTS[i],"title":TASKS[i][done[i]],"line":"Torna da "+PEOPLE[i] if arrived(i) else ["Accendi la lampada e restale vicino.","Trova il ladro di volti davanti alla porta di Senzavolto.","Prendi le bottiglie in fondo a Valbruma."][i],"more":NAMES[i],"badge":"!" if told else "","tally":tally(i),"quit":abandon.bind(g,i)})
	if war in [1,2]:
		list.append({"id":"Banners","icon":"sword-cross","tint":TINTS[sworn-1],"title":"La notte dei tre stendardi","line":"Pianta lo stendardo sulla strada davanti all’abbazia.","more":NAMES[sworn-1],"tally":"%d/4"%round if war==2 else ""})
	return list

# --------------------------------------------------------------- the place

# The same marks as every other resident: something to ask, something to give.
func sign_of(i: int) -> String:
	if stage[i]>=0:
		return "?" if arrived(i) else ""
	if sworn and sworn!=i+1:
		return ""
	return "!" if not met&(1<<i) or done[i]<3 or sworn==i+1 and war==1 or not sworn and rank(i)==3 else ""

func shown(g,i: int) -> bool:
	return known(g,i) and not g.spirit

func populate(g):
	for i in 3:
		var plan: Array = [["mira",Color(.82,.66,.42),Color(.5,.42,.36)],["mira",Color(1.25,1.12,.85),Color(1.7,1.5,1.1)],["ferry",Color(.5,.95,.95),Color("20242a")]][i]
		var actor: Node3D = g.land.figure(PLACES[i],"3a4450","79e8ff")
		actor.look = preload("res://champion.gd").attach(actor,plan[0],plan[1],"",plan[2])
		if i==WAX:
			g.land.road.town.wax(actor.look,true,true)
		actor.rotation.y = [PI*.5,PI*.5,-PI*.5][i]
		actors.append(actor)
		var plate := Label3D.new()
		actor.add_child(plate)
		plate.text = PEOPLE[i]
		plate.position.y = 2.45
		plate.font_size = 36
		plate.outline_size = 9
		plate.pixel_size = .0009
		plate.fixed_size = true
		plate.modulate = Color(TINTS[i]).lightened(.3)
		plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		plate.visibility_range_end = 14.
		plates.append(plate)
		banners.append(standard(g.land,PLACES[i]+[Vector3(1.5,0,-1.1),Vector3(1.2,0,-1.),Vector3(-1.5,0,.9)][i],i))
	banners.append(standard(g.land,ARENA+Vector3(2.7,0,-1.2),0))
	# The lamp of the vigils and the hidden crate share one place each.
	var lamp := Node3D.new()
	g.land.add_child(lamp)
	g.land.shape(lamp,Vector3(0,.22,0),Vector3(.9,.44,.9),"676379","stone")
	g.land.shape(lamp,Vector3(0,.62,0),Vector3(.3,.6,.3),"515164")
	g.land.shape(lamp,Vector3(0,.95,0),Vector3(.62,.1,.62),"594031",1)
	for s in [-1,1]:
		g.land.shape(lamp,Vector3(s*1.25,.36,-.5),Vector3(.5,.95,.16),"565468").rotation.z = s*.09
	var fire: Node3D = preload("res://hearth.gd").bed(g.land,lamp,Vector3(0,1.,0),.27,1.3)
	var glow := OmniLight3D.new()
	lamp.add_child(glow)
	glow.position.y = 1.7
	glow.light_color = Color("ffb45a")
	glow.omni_range = RING+1.6
	var box := Node3D.new()
	g.land.add_child(box)
	box.position = STASH
	g.land.shape(box,Vector3(0,.3,0),Vector3(1.1,.6,.75),"4a382c")
	for y in [.12,.48]:
		g.land.shape(box,Vector3(0,y,0),Vector3(1.16,.07,.81),"372b32")
	bottles(g,box,Vector3(0,.68,0),1.)
	props = {"lamp":lamp,"flame":fire,"light":glow,"box":box}

func bottles(g,parent: Node3D,at_: Vector3,size: float) -> Array:
	var list := []
	for i in 3:
		var b := Node3D.new()
		parent.add_child(b)
		b.position = at_+Vector3((i-1)*.24,0,.05*(i%2))*size
		b.scale = Vector3.ONE*size
		g.land.shape(b,Vector3(0,.1,0),Vector3(.17,.24,.17),"79fff1",1)
		g.land.shape(b,Vector3(0,.27,0),Vector3(.07,.12,.07),"515164",1)
		g.land.shape(b,Vector3(0,.34,0),Vector3(.09,.05,.09),"594031",1)
		list.append(b)
	return list

# A pole with a cloth that moves in the wind.
static func standard(land,at_: Vector3,side: int) -> Node3D:
	var node := Node3D.new()
	land.add_child(node)
	node.position = at_
	land.shape(node,Vector3(0,1.7,0),Vector3(.09,3.4,.09),"392b30",1)
	land.shape(node,Vector3(0,3.44,0),Vector3(.17,.26,.17),"d7ac62",0)
	land.shape(node,Vector3(.42,3.2,0),Vector3(1.,.06,.06),"594031")
	var cloth := MeshInstance3D.new()
	cloth.name = "Cloth"
	var sheet := PlaneMesh.new()
	sheet.orientation = PlaneMesh.FACE_Z
	sheet.size = Vector2(.86,1.9)
	sheet.subdivide_depth = 12
	sheet.subdivide_width = 4
	cloth.mesh = sheet
	cloth.position = Vector3(.45,2.22,0)
	var m := ShaderMaterial.new()
	m.shader = preload("res://standard.gdshader")
	cloth.material_override = m
	cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(cloth)
	dye(node,side)
	return node

static func dye(node: Node3D,side: int):
	var m: ShaderMaterial = node.get_node("Cloth").material_override
	var Emblem = preload("res://emblem.gd")
	var box: Rect2 = Emblem.piece(ICONS[side])
	var size: Vector2 = Emblem.SHEET.get_size()
	m.set_shader_parameter("sheet",Emblem.SHEET)
	m.set_shader_parameter("cell",Vector4(box.position.x/size.x,box.position.y/size.y,box.size.x/size.x,box.size.y/size.y))
	m.set_shader_parameter("tint",[Color("5a1f1c"),Color("4a3a4c"),Color("123c42")][side])
	m.set_shader_parameter("thread",Color(TINTS[side]))

func attend(g,dt: float):
	for i in actors.size():
		var actor := actors[i]
		if not actor.visible:
			continue
		var way: Vector3 = g.hero.position-actor.position
		var gap := way.length()
		if gap>24.:
			continue
		if gap<6. and gap>.3:
			actor.rotation.y = lerp_angle(actor.rotation.y,atan2(-way.x,-way.z),1.-exp(-dt*2.4))
		actor.look.play("Talk" if gap<3.2 else "Wait",.45)
		actor.look.player.advance(dt)
	for i in suspects.size():
		var s: Node3D = suspects[i]
		if s.visible and g.near(s.position,20.):
			s.look.play("Talk" if g.near(s.position,2.2) else "Wait",.45)
			s.look.player.advance(dt*(1.+.13*i))

func refresh(g):
	if not open(g):
		for a in actors:
			a.hide()
		return
	if actors.is_empty():
		populate(g)
	for i in 3:
		actors[i].visible = shown(g,i)
		var news := sign_of(i)
		plates[i].text = (news+"\n" if news else "")+PEOPLE[i]
		plates[i].visibility_range_end = 26. if news else 14.
		# After a night without a truce one colour hangs everywhere.
		dye(banners[i],sworn-1 if ending==1 else i)
		banners[i].visible = known(g,i)
	banners[3].visible = war>=2
	if sworn:
		dye(banners[3],sworn-1)
	props.lamp.visible = stage[BELL]>=0 and not g.spirit
	props.lamp.position = g.land.walkable(VIGILS[mini(done[BELL],2)],VIGILS[mini(done[BELL],2)])
	props.flame.visible = stage[BELL]>0
	props.light.visible = stage[BELL]>0
	props.box.visible = stage[SHORE]==0 and not g.spirit
	line_up(g)
	carry(g)

func line_up(g):
	var now: bool = stage[WAX]==0 and not g.spirit
	if now and suspects.is_empty():
		for i in 3:
			var s: Node3D = g.land.figure(LINE[i],"3a4450","79e8ff")
			s.look = preload("res://champion.gd").attach(s,["ferry","mira","smith"][i],[Color(.8,.74,.66),Color(.7,.66,.72),Color(.72,.78,.7)][i],"",Color(.3,.26,.24))
			g.land.road.town.wax(s.look,i==1)
			s.rotation.y = 0.
			suspects.append(s)
	for s in suspects:
		s.visible = now
		s.rotation.y = PI

func carry(g):
	var holding: bool = stage[SHORE]==1 and not g.spirit
	if holding and not props.has("bag"):
		var hook := BoneAttachment3D.new()
		g.hero.look.skeleton.add_child(hook)
		hook.bone_name = "hand_l"
		var bag := Node3D.new()
		hook.add_child(bag)
		bag.position = Vector3(0,.1,.02)
		props.bag = bag
		props.flasks = bottles(g,bag,Vector3.ZERO,.62)
	if props.has("bag"):
		props.bag.visible = holding and not g.forms.beast()
		for i in 3:
			props.flasks[i].visible = i<flasks
