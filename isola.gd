extends RefCounted

# The island of the Six. It came up from the lake after the abbey bell was
# answered. Six masters of two trades lie there: the one who shares the hero's
# calling teaches the hybrid path. The seventh grave carries the hero's name.
const Husk = preload("res://husk.gd")
const Ranks = preload("res://ranks.gd")
const Foley = preload("res://foley.gd")
const Scene = preload("res://isola_scena.gd")
const C := Scene.C
const BOAT := Vector3(9.4,0,23.6)
const LAND := C+Scene.PIER
const FIRST := 4000
const PUPIL := 4050
const MASTER := 4100
const OTHER := 4110
const FAME := 3
enum {CALL,BELLS,STONE,LESSON,DUEL,CHOICE,GRAVE,SEVENTH,MERCY,DONE}
const NAMES := ["Ser Aldric","Isaura","Senzapasso","Madre Edera","Fra Ottone","Dama Cinabro"]
const NEED := [5,4,3,4,4,4]
const WORDS := [
	"«Ho difeso una porta finché dietro non c’è stato più niente. Poi ho continuato a difenderla.»\n\n«Quelli che cadevano davanti a me restavano. Ho imparato a chiamarli per nome. Resta nel cerchio, e lascia che vengano.»",
	"«Mi dicevano di stare lontana dalle lame. Così sono diventata una lama.»\n\n«L’Eco che lanci da lontano è educazione. Quella che senti sulla pelle è magia. Falli avvicinare. Ancora. Adesso.»",
	"«Nessuno mi ha mai visto arrivare, e nessuno mi ha visto andare via. È stato un buon mestiere. Il funerale, un po’ vuoto.»\n\n«Non scappare. Aspetta che il colpo sia già partito, e poi non farti trovare.»",
	"«La gente crede che marcire sia la fine. Chiedilo a un bosco.»\n\n«Le radici non hanno fretta. Tieni fermi quelli che corrono, e vedrai che la terra fa il resto.»",
	"«Ho benedetto tanti morti. Nessuno mi ha detto grazie, finché non ho imparato ad ascoltarli.»\n\n«La lama li ferma e basta. È la voce che li accompagna. Fa’ che l’ultima cosa che sentono sia la tua.»",
	"«Tutti i medici sanno che il sangue serve per vivere. Io ho chiesto: quanto?»\n\n«Dammene un po’. Non aver paura, te lo restituiranno loro. Con gli interessi.»"]
const RULES := ["Abbatti cinque Annegati restando nel cerchio","Colpisci quattro volte con Eco un nemico a due passi da te","Tre schivate perfette • Schiva mentre il colpo arriva",
	"Blocca gli Annegati con Eco e abbattine quattro prima che si liberino","Quattro Annegati devono cadere sotto il tuo Eco","Abbattine quattro con meno di 60 vita • Eco costa 10 vita"]
const DARES := ["Adesso difendi la tua porta da me.","Vieni più vicino. Così non fa male.","Prova a trovarmi.","Vediamo quanto sono profonde le tue radici.","Fammi sentire la voce.","Un ultimo prelievo."]
const PARTS := [
	"Ser Aldric si inginocchia, e per una volta non si rialza subito.\n\n«La porta la lascio a te. Non importa quale. Ne troverai una.»",
	"Isaura abbassa la mano. La luce le resta tra le dita come vetro caldo.\n\n«Vicino, hai capito. Tutti hanno paura di chi non ha paura di stare vicino.»",
	"Senzapasso ride, seduto sulla propria tomba. Non l’hai visto sedersi.\n\n«Mi hai trovato. Allora il mestiere è tuo. Io ho finito di nascondermi.»",
	"Dove Madre Edera è caduta cresce già qualcosa di verde.\n\n«Vedi? Non finisce. Cambia solo di mano. Tieni.»",
	"Fra Ottone chiude gli occhi. Intorno a voi sembra che molti trattengano il fiato.\n\n«Dicono che con te andrebbero. Non lo dicono spesso.»",
	"Dama Cinabro guarda la propria ferita con interesse professionale.\n\n«Ottima incisione. Il resto si impara con la pratica. E con i pazienti.»"]
var step := CALL
var rung := 0
var mercy := 0
var rested := false
var tracked := false
var tally := 0
var clock := 0.
var pause := 0.
var spawned := 0
var previous := Vector2.ZERO
var respite := 0.
var inside := false
# The ground that came up when the story was over, see isola_vita.gd.
var wider = null
var solid := []
var scene := Scene.new()
var nives: Node3D
var skiff: Node3D
var six := []

func store(data):
	for key in ["step","rung","mercy","rested","tracked"]:
		data.set_value("isola",key,get(key))

func restore(data):
	var s = data.get_value("isola","step",0)
	step = clampi(s,0,DONE) if s is int else CALL
	step = {LESSON:STONE,SEVENTH:GRAVE}.get(step,step)
	var r = data.get_value("isola","rung",0)
	rung = clampi(r,0,7) if r is int else 0
	if step>BELLS:
		rung = 7
	var m = data.get_value("isola","mercy",0)
	mercy = clampi(m,0,2) if step==DONE and m is int else 0
	if step==DONE and mercy==0:
		step = MERCY
	rested = data.get_value("isola","rested",false)==true
	tracked = data.get_value("isola","tracked",false)==true and step<DONE

static func within(at: Vector3) -> bool:
	# The crypt of the pacts lies 50 m south of here.
	return at.z-C.z>-52. and at.z-C.z<42. and absf(at.x)<84.

func open(g) -> bool:
	return g.stage>=3 and not g.party and (step>CALL or g.path.renown>=FAME)

func hold(target: Vector3) -> Vector3:
	var older := bounds(target)
	return stay_out(wider.hold(target,older) if wider else older)

# The shore of the first island.
func bounds(target: Vector3) -> Vector3:
	var v := target-C
	v.y = 0.
	var pier: bool = absf(v.x)<1.6 and v.z>22.
	if pier:
		v.x = clampf(v.x,-1.15,1.15) if v.z>26.2 else v.x
		v.z = minf(v.z,32.2)
	else:
		v = v.limit_length(Scene.shore(atan2(v.x,v.z))-.7)
	return C+v

# Out of stones, trunks and the open grave.
func stay_out(target: Vector3) -> Vector3:
	var v := target-C
	if solid.is_empty():
		for block in scene.stage.get_parent().blockers:
			if within(Vector3(block.x,0,block.z)):
				solid.append(Vector3(block.x-C.x,block.y,block.z-C.z))
	for block in solid:
		var away := Vector3(v.x-block.x,0,v.z-block.z)
		if away.length()<block.y:
			v = Vector3(block.x,0,block.z)+(away.normalized() if away.length()>.001 else Vector3.BACK)*block.y
	# The seventh grave stays open.
	var hole: Vector3 = v-Scene.GRAVE
	if absf(hole.x)<1.05 and absf(hole.z)<1.65:
		if absf(hole.x)/1.05>absf(hole.z)/1.65:
			v.x = Scene.GRAVE.x+1.05*signf(hole.x)
		else:
			v.z = Scene.GRAVE.z+1.65*(signf(hole.z) if hole.z else 1.)
	return C+v

# ------------------------------------------------------------- the crossing

func track(g):
	tracked = not tracked
	if tracked:
		g.quest.quiet(g)
		tracked = true
		g.say("Sei rintocchi, dal lago • Uno non risponde.")
		Foley.play(g.land,"bell",-6.,.7)
	g.close()
	g.save()
	g.refresh()
	g.view()

func sail(g,out: bool):
	g.close()
	g.cancel_motion()
	clear(g)
	if out and step==CALL:
		step = BELLS
		g.path.renown += 1
		tracked = true
	# The crossing itself, over the river and out of the fog, is in ride.gd.
	g.ride.sail(g,out)
	g.save()

# The boat goes back to its place on the river, the other one shows again.
func moor():
	skiff.position = Vector3(BOAT.x+.2,-.42,26.6)
	skiff.rotation = Vector3(0,1.4,.03)
	scene.ferry.show()

func clear(g):
	for key in g.foes.keys():
		if key>=FIRST and key<g.sides.FIRST:
			g.land.road.remove(g,key)
	tally = 0
	spawned = 0
	pause = 0.
	if step==LESSON:
		step = STONE
	elif step==SEVENTH:
		step = GRAVE

# ---------------------------------------------------------------- fighting

func foe(g,key: int,kind: int,at: Vector3,title: String,vital: int):
	var f = g.land.road.add(g,key,kind,C+at)
	f.title = title
	f.vital = vital
	f.rank = Ranks.level(g,"isola")
	g.remaining[key] = vital
	g.impact.sparks(g.land,C+at+Vector3.UP,Color("79e8ff"))
	return f

func drowned(g,key: int,at: Vector3,awake:=false):
	var weeper: bool = key%4==3
	var f = foe(g,key,Husk.MOURNER if weeper else Husk.HUSK,at,"Annegata" if weeper else "Annegato",80 if weeper else 105)
	if key>=PUPIL and key<MASTER:
		# They come for as long as the lesson lasts.
		f.set_meta("raised",true)
	f.alert = awake
	f.wait = .6+.35*(key%3)
	return f

func strength(g) -> float:
	return Ranks.force(Ranks.level(g,"isola"))

func tick(g,dt: float):
	var now: bool = within(g.hero.position) and not g.descent.level
	if now!=inside:
		inside = now
		show(g)
	respite = maxf(0.,respite-dt)
	if skiff and skiff.visible:
		sway(skiff,-.42)
	if not inside:
		return
	clock += dt
	air(g)
	sway(scene.ferry,-.42)
	for i in 3:
		scene.bells[i].rotation.x = .035*sin(clock*1.1+i)+(.5*sin(clock*5.2)*exp(-.55*fmod(clock+i*2.7,8.)) if step==BELLS and not (rung>>i)&1 else 0.)
	attend(g,dt)
	if g.spirit:
		return
	pause = maxf(0.,pause-dt)
	match step:
		BELLS:
			for i in 3:
				if (rung>>i)&1 or g.hero.position.distance_to(C+Scene.BELLS[i])>15.:
					continue
				if not (spawned>>i)&1:
					spawned |= 1<<i
					for j in 3:
						var a := TAU*j/3.+i
						drowned(g,FIRST+i*10+j,hold(C+Scene.BELLS[i]+Vector3(sin(a),0,cos(a))*2.7)-C)
		LESSON:
			lesson(g)
		DUEL:
			if not g.foes.has(MASTER+g.path.job) and pause<=0. and g.hero.position.distance_to(C+Scene.RING)<9.:
				var m = foe(g,MASTER+g.path.job,Husk.MASTER,Scene.RING+Vector3(0,0,-4.),NAMES[g.path.job],int(620*strength(g)))
				m.alert = true
				m.wait = 1.4
				g.say(NAMES[g.path.job]+" • «"+DARES[g.path.job]+"»")
		SEVENTH:
			if not g.foes.has(OTHER) and pause<=0.:
				var o = foe(g,OTHER,Husk.OTHER,Scene.GRAVE+Vector3(0,0,4.2),"Il Settimo",int(1050*strength(g)))
				o.actor.look.outfit(g)
				o.actor.look.soil(.5)
				o.alert = true
				o.wait = 1.6
				o.slack = 1.12
			elif g.foes.has(OTHER) and not g.foes[OTHER].called and g.remaining[OTHER]<=g.foes[OTHER].vital/2:
				g.foes[OTHER].called = true
				g.foes[OTHER].slack = .94
				g.foes[OTHER].haste = 1.25
				g.say("Il Settimo • «Perché tu sì, e io no?»")

func lesson(g):
	var job: int = g.path.job
	var now := Vector2(g.riposte,g.echo)
	if job==2 and now.x>previous.x+1.:
		count(g)
	if job==5 and now.y>previous.y+.6:
		g.health = maxi(1,g.health-10)
		g.gore.mist(g.hero.position+Vector3.UP*1.2,.7)
		g.gore.stain(g.hero.position,.5,.4)
	previous = now
	if step!=LESSON:
		return
	var alive := 0
	for key in g.foes:
		alive += int(key>=PUPIL and key<MASTER)
	if alive<(2 if job==2 else 3) and pause<=0.:
		pause = .9
		var a := spawned*2.4+.4
		drowned(g,PUPIL+spawned%50,Scene.RING+Vector3(sin(a),0,cos(a))*5.1,true)
		spawned += 1

func count(g):
	tally += 1
	Foley.play(g.land,"bell",-9.,1.1+.12*tally)
	if tally<NEED[g.path.job]:
		g.say("%s • %d di %d"%[NAMES[g.path.job],tally,NEED[g.path.job]])
		return
	for key in g.foes.keys():
		if key>=PUPIL and key<MASTER:
			var f = g.foes[key]
			f.warning.hide()
			g.impact.defeat(f.actor)
			g.foes.erase(key)
			g.remaining.erase(key)
	step = DUEL
	pause = 2.4
	tally = 0
	g.heal(60)
	g.say(NAMES[g.path.job]+" • «Hai capito. Quasi.»")
	g.refresh()
	g.save()

# Every blow that lands during the lesson. The lesson decides what counts.
func struck(g,z: int,special: bool,distance: float,dead: bool):
	if step!=LESSON or z<PUPIL or z>=MASTER:
		return
	match g.path.job:
		0:
			if dead and g.hero.position.distance_to(C+Scene.RING)<=Scene.REACH+.6:
				count(g)
		1:
			if special and distance<=2.6:
				count(g)
		3:
			if dead and (special or g.foes[z].root>0.):
				count(g)
		4:
			if dead and special:
				count(g)
		5:
			if dead and g.health<60:
				count(g)

# The Custodian's Echo grows roots here, before the path is learned.
func roots(g) -> bool:
	return step==LESSON and g.path.job==3

func fell(g,key: int,at: Vector3) -> bool:
	if key<FIRST or key>=g.sides.FIRST:
		return false
	if key==MASTER+g.path.job and step==DUEL:
		step = CHOICE
		g.path.renown += 3
		g.heal(100)
		g.say(NAMES[g.path.job]+" • «Basta così.»   Fama +3")
	elif key==OTHER:
		step = MERCY
		g.path.renown += 6
		g.heal(100)
		g.say("Il Settimo • «Allora eri tu, quello buono.»   Fama +6")
		g.land.road.spoils(g,at,2,1.,60)
	elif key<PUPIL:
		var i := (key-FIRST)/10
		if not range(3).any(func(j): return g.foes.has(FIRST+i*10+j)):
			g.say("La campana è libera • Suonala")
		g.land.road.spoils(g,at,0,g.loot.SCANT,2+randi()%4)
	g.refresh()
	g.save()
	return true

# A blow that would kill. Whoever took the seventh back breathes once more.
func breath(g) -> bool:
	if mercy!=1 or respite>0.:
		return false
	respite = 90.
	g.health = 1
	g.guard = 2.
	g.impact.sparks(g.land,g.hero.position+Vector3.UP,Color("79e8ff"))
	Foley.play(g.land,"heart",2.,.8)
	g.say("Ultimo respiro • Non oggi.")
	return true

func fallback(g):
	clear(g)

# ----------------------------------------------------------------- talking

func guarded(g,i: int) -> bool:
	return not (spawned>>i)&1 or range(3).any(func(j): return g.foes.has(FIRST+i*10+j))

func bell_near(g) -> int:
	if step==BELLS:
		for i in 3:
			if not (rung>>i)&1 and g.near(C+Scene.BELLS[i],2.6):
				return i
	return -1

func stone_near(g) -> bool:
	return g.near(C+Scene.seat(g.path.job),3.4)

func verb(g) -> String:
	if g.spirit or not open(g):
		return ""
	if not within(g.hero.position):
		return "Salpa" if g.near(BOAT,2.4) else ""
	if g.near(LAND,2.2):
		return "Torna"
	if bell_near(g)>=0:
		return "Suona"
	if g.near(C+Scene.NIVES,2.8):
		return "Parla"
	if stone_near(g):
		if step in [STONE,CHOICE]:
			return "Ascolta"
		if step>=GRAVE and not g.path.hybrid:
			return "Ascolta"
	if g.near(C+Scene.GRAVE,3.4) and step in [GRAVE,MERCY]:
		return "Leggi" if step==GRAVE else "Avvicinati"
	return ""

func interact(g,alt: bool) -> bool:
	if alt or verb(g)=="":
		return false
	if not within(g.hero.position):
		if g.alba.open(g):
			g.alba.dock(g)
		elif step==CALL:
			g.land.road.sheet(g,"LA BARCA NERA","Una barca è ferma sulla riva, e l’acqua intorno non fa onde. A prua arde un lume turchese.\n\nDal lago arrivano dei rintocchi. Sei, uno dopo l’altro, e poi un silenzio lungo quanto un settimo.\n\nIeri là in mezzo non c’era niente. Adesso c’è un’isola.",[["Sali sulla barca",sail.bind(g,true)],["Resta a riva",g.close]])
		else:
			sail(g,true)
		return true
	if g.near(LAND,2.2):
		sail(g,false)
		return true
	var i := bell_near(g)
	if i>=0:
		ring(g,i)
	elif g.near(C+Scene.NIVES,2.8):
		talk(g)
	elif stone_near(g):
		stone(g)
	elif step==GRAVE:
		g.land.road.sheet(g,"LA SETTIMA TOMBA","La lapide è più bassa delle altre, e qualcuno l’ha tenuta pulita. La terra è smossa. Dall’interno.\n\nSopra c’è un nome. Ci metti un momento a capire perché ti manca il fiato.\n\nÈ il tuo. E la data è di cento anni fa.",[["Tocca il nome",wake.bind(g)],["Fai un passo indietro",g.close]])
	else:
		mercy_page(g)
	return true

func ring(g,i: int):
	if guarded(g,i):
		g.say("Gli Annegati la tengono ferma • Liberala")
		return
	rung |= 1<<i
	Foley.play(g.land,"bell",3.,[.55,.62,.7][i])
	g.impact.sparks(g.land,C+Scene.BELLS[i]+Vector3.UP*1.6,Color("79e8ff"))
	var n: int = (rung&1)+((rung>>1)&1)+((rung>>2)&1)
	if n==3:
		step = STONE
		spawned = 0
		g.say("Le tre campane suonano insieme • Nel cerchio si accende una pietra")
	else:
		g.say(["","Un rintocco • Sotto l’acqua qualcosa si gira nel sonno","Due rintocchi • Le pietre rispondono piano"][n])

func talk(g):
	var leave := [["Riprendi il cammino",g.close]]
	if step>=GRAVE and step<DONE:
		g.land.road.sheet(g,"NIVES",["«La settima è in fondo al sentiero, oltre il cerchio. Io ci porto i fiori. Non leggo mai il nome ad alta voce: quello sta a te.»","«È uscito? Allora vai. Parlagli tu. Io lo faccio da cent’anni e non mi ha mai risposto.»"][int(step==MERCY)],leave)
		return
	if step==DONE:
		g.land.road.sheet(g,"NIVES",["","«Cammini in un altro modo. Come lui. Lui saliva sempre per primo, e si girava a contare gli altri.»\n\n«Bentornato. La barca sa la strada, ogni volta che vuoi.»","«L’ho visto addormentarsi. Non lo faceva mai, nemmeno da vivo.»\n\n«Tu invece hai ancora da fare. La barca sa la strada, ogni volta che vuoi.»"][mercy],leave)
		return
	if step in [STONE,LESSON,DUEL,CHOICE]:
		g.land.road.sheet(g,"NIVES","«Li hai svegliati. Uno di loro faceva il tuo stesso mestiere, prima di impararne un altro. È quello che ti guarda.»\n\n«Siediti vicino alla sua pietra. Non essere educato: non lo erano nemmeno loro.»",leave)
		return
	var brother: String = "«Ivo è tornato a casa, mi dicono. Bene. Uno dei due doveva riuscirci.»" if g.fate==1 else "«Mio fratello Ivo veglia sul guado. Io su questo. In famiglia siamo fatti così.»"
	var mark: String = ["","\n\nTi guarda la bocca. «Ysolde ti ha dato da bere, vedo. Qui non ci sono lanterne. Puoi stare tranquillo.»","\n\nTi annusa quasi. «Il Vecchio Morso ha trovato un erede. Non spaventarmi le anatre.»"][g.path.curse]
	g.land.road.sheet(g,"NIVES",brother+mark+"\n\n«Qui ci sono sei maestri. Salirono alla torre per spezzare la prima campana. Nessuno bastava da solo, così ognuno imparò il mestiere di un altro. Non bastò lo stesso.»\n\n«Il re non li uccise. Li rimandò indietro, e il lago se li tenne. Tre campane li svegliano. Gli Annegati le tengono ferme.»",leave)

func stone(g):
	var job: int = g.path.job
	if step==STONE:
		g.land.road.sheet(g,NAMES[job].to_upper(),WORDS[job]+"\n\n"+RULES[job]+".",[["Accetta la prova",begin.bind(g)],["Non ancora",g.close]])
	else:
		offer(g)

func begin(g):
	g.close()
	step = LESSON
	tally = 0
	spawned = 0
	pause = 1.2
	previous = Vector2(g.riposte,g.echo)
	if g.path.job==5:
		g.health = mini(g.health,50)
	g.hero.position = hold(C+Scene.RING)
	Foley.play(g.land,"bell",0.,.6)
	g.say(RULES[g.path.job])
	g.refresh()
	g.view()

func offer(g):
	var job: int = g.path.job
	g.land.road.sheet(g,NAMES[job].to_upper(),PARTS[job]+"\n\n"+g.path.HYBRIDS[job].to_upper()+"\n"+g.path.ARTS[job]+". Eco +10, Colpo −6.",
		[["Impara il suo mestiere",learn.bind(g,true)],["Lascia che riposi",learn.bind(g,false)]])

func learn(g,yes: bool):
	g.close()
	if step==CHOICE:
		step = GRAVE
	if yes:
		g.path.taught = true
		g.path.hybrid = true
		g.path.secret = false
		g.say("Nuovo cammino • "+g.path.HYBRIDS[g.path.job])
		g.impact.cast(g.land,g.hero,g.path.job,true,5.,true,true)
	else:
		if not rested:
			g.path.renown += 3
		rested = true
		g.say(NAMES[g.path.job]+" riposa   •   Potrai tornare")
	g.refresh()
	g.save()
	g.view()

func wake(g):
	g.close()
	step = SEVENTH
	pause = 1.6
	Foley.play(g.land,"heart",2.)
	g.hero.position = hold(C+Scene.GRAVE+Vector3(0,0,6.6))
	g.yaw = 0.
	g.impact.play(g.land,3)
	g.say("Dalla terra esce una mano. Porta il tuo guanto.")
	g.refresh()
	g.view()

func mercy_page(g):
	var ending: int = g.land.road.tower.ending
	var king := "«Il re disse che uno solo poteva tornare, e gli altri restare. Io dissi: allora torno io. Ma sulla barca non salì nessuno dei due per intero.»"
	if ending:
		king = "«E così sei salito di nuovo, e questa volta l’hai finita. Io ero rimasto a metà della scala.»"
	g.land.road.sheet(g,"IL SETTIMO","Ha il tuo viso, e adesso che è a terra non ti fa più paura. Fa solo impressione vederlo stanco.\n\n"+king+"\n\n«Ti sei svegliato nel borgo di Mira senza ricordare. Quello che manca ce l’ho io. È pesante. Lo vuoi?»",
		[["Accoglilo • Ricorda tutto",settle.bind(g,1)],["Lascialo dormire • Resta chi sei",settle.bind(g,2)]])

func settle(g,choice: int):
	g.close()
	mercy = choice
	step = DONE
	tracked = false
	Foley.play(g.land,"bell",3.,.8)
	g.say(["","Ultimo respiro • Un colpo mortale ogni 90 s ti lascia in piedi","Passo leggero • Tornando al tuo corpo riavrai tutta la vita"][choice])
	g.refresh()
	g.save()
	g.view()

# ---------------------------------------------------------------- guidance

func guiding(g) -> bool:
	return not g.spirit and open(g) and (within(g.hero.position) and not (step==DONE and g.vite.leading(g)) or tracked)

func target(g) -> Vector3:
	if not within(g.hero.position):
		return BOAT
	return aim(g)

# The same from anywhere: the map asks as well.
func aim(g) -> Vector3:
	var best := INF
	var spot := Vector3.ZERO
	for key in g.foes:
		var gap: float = g.hero.position.distance_to(g.foes[key].actor.position)
		if key>=FIRST and gap<minf(best,18.):
			best = gap
			spot = g.foes[key].actor.position
	if best<INF:
		return spot
	match step:
		BELLS:
			for i in 3:
				var gap: float = g.hero.position.distance_to(C+Scene.BELLS[i])
				if not (rung>>i)&1 and gap<best:
					best = gap
					spot = C+Scene.BELLS[i]
			return spot
		STONE,CHOICE:
			return C+Scene.seat(g.path.job).lerp(Scene.RING,.25)
		LESSON,DUEL:
			return C+Scene.RING
		GRAVE,MERCY,SEVENTH:
			return C+Scene.GRAVE+Vector3(0,0,2.2)
	return LAND

func guide(g,q):
	var chapter := "L’isola dei Sei"
	var goal := target(g)
	if not within(g.hero.position):
		return q.step(g,chapter,BOAT,2.4,"Raggiungi la barca nera sulla riva, a est del ponte","F Salpa verso l’isola",[KEY_E],"Un’isola è riemersa dal lago. Sei maestri vi sono sepolti, e uno di loro faceva il tuo mestiere.")
	var combat = preload("res://combat_guide.gd")
	var job: int = g.path.job
	match step:
		BELLS:
			var i := bell_near(g)
			if i>=0 and not guarded(g,i):
				return q.step(g,"Le campane del lago",goal,2.6,"","F Suona la campana",[KEY_E],"Suona le tre campane per svegliare i maestri.")
			return combat.describe(q,g,"Le campane del lago • %d/3"%((rung&1)+((rung>>1)&1)+((rung>>2)&1)),goal,"Libera una campana e suonala","Tre campane dondolano da sole sull’isola. Gli Annegati le tengono ferme. Abbattili e poi suona. Nives, vicino al molo, sa perché.")
		STONE,CHOICE:
			return q.step(g,"Il cerchio dei Sei",goal,3.,"Raggiungi la pietra accesa","F Ascolta "+NAMES[job],[KEY_E],"Nel cerchio di pietre si è accesa quella del tuo mestiere.")
		LESSON:
			return combat.describe(q,g,"%s • %d/%d"%[NAMES[job],tally,NEED[job]],goal,RULES[job],RULES[job]+".")
		DUEL:
			return combat.describe(q,g,NAMES[job],goal,"Torna nel cerchio e affronta "+NAMES[job],"Il maestro combatte come te, ma meglio. Guarda la terra che si spacca: ventaglio, cerchio e anello arrivano sempre nello stesso ordine.")
		GRAVE:
			return q.step(g,"La settima tomba",goal,3.4,"Segui il sentiero oltre il cerchio","F Leggi la lapide",[KEY_E],"Sei rintocchi e un silenzio. In fondo all’isola c’è una settima tomba.")
		SEVENTH:
			return combat.describe(q,g,"Il Settimo",goal,"Affronta il Settimo","Cambia mestiere a ogni serie di colpi, come se fossero sei. A metà vita diventa più veloce.")
		MERCY:
			return q.step(g,"Il Settimo",goal,3.4,"Avvicinati al Settimo","F Decidi",[KEY_E],"Tiene i ricordi che ti mancano. Accoglierli dona un ultimo respiro. Lasciarlo dormire rende più leggero il ritorno dalla morte.")
	return q.step(g,chapter,LAND,2.2,"Il molo riporta a valle","F Torna a valle",[KEY_E],"I sei maestri riposano. Puoi tornare sull’isola quando vuoi.")

func journal(g) -> String:
	if step==CALL:
		return "Sei rintocchi arrivano dal lago. Una barca aspetta a est del ponte."
	if step==DONE:
		return ["","Hai ripreso i tuoi ricordi. Un colpo mortale ogni 90 secondi ti lascia in piedi.","Il Settimo dorme. Quando torni al tuo corpo riavrai tutta la vita."][mercy]
	return ["","Tre campane da liberare sull’isola.","Il maestro del tuo mestiere aspetta nel cerchio.","La prova di "+NAMES[g.path.job]+".","Il duello con "+NAMES[g.path.job]+".",NAMES[g.path.job]+" ti offre il suo mestiere.","Una settima tomba, in fondo all’isola.","Il Settimo si è svegliato.","Il Settimo aspetta una risposta."][step]

# ---------------------------------------------------------------- the place

func build(land):
	scene.build(land)

func plant(land,wilds,grain,road):
	scene.plant(land,wilds,grain,road)
	skiff = scene.boat(land,Vector3(BOAT.x+.2,-.42,26.6),Vector3(0,1.4,.03))
	skiff.hide()

func sway(boat: Node3D,level: float):
	boat.position.y = level+.045*sin(clock*1.3)
	boat.rotation.z = .035*sin(clock*.9+1.)
	if not inside:
		clock += .016

func populate(g):
	nives = g.land.figure(C+Scene.NIVES,"3a4450","79e8ff")
	var look = preload("res://champion.gd").attach(nives,"mira",Color(.55,.72,.86),"",Color(1.7,1.75,1.8))
	nives.look = look
	nives.rotation.y = PI
	var plate := Label3D.new()
	nives.add_child(plate)
	plate.text = "Nives"
	plate.position.y = 2.45
	plate.font_size = 36
	plate.outline_size = 9
	plate.pixel_size = .0009
	plate.fixed_size = true
	plate.modulate = Color("a9e6e2")
	plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plate.visibility_range_end = 14.

func attend(g,dt: float):
	if not nives:
		return
	nives.visible = not g.spirit
	var way: Vector3 = g.hero.position-nives.position
	var gap := way.length()
	if gap>26.:
		return
	if gap<7. and gap>.3:
		nives.rotation.y = lerp_angle(nives.rotation.y,atan2(-way.x,-way.z),1.-exp(-dt*2.4))
	nives.look.play("Talk" if gap<3.4 else "Wait",.45)
	nives.look.player.advance(dt)

func show(g):
	scene.stage.visible = inside
	for id in ["Keep","KeepLights","AshGround","AshRoad"]:
		g.land.get_node(id).visible = not inside
	for peak in g.land.peaks:
		peak.visible = not inside
	g.land.road.ash.set_shader_parameter("fire",0. if inside else 1.)
	# The island lies halfway: it has the sky of the other side.
	g.land.atmosphere.sky.sky_material.set_shader_parameter("beyond",inside or g.spirit)
	if inside:
		if not nives:
			populate(g)
		air(g)
	else:
		clear(g)
		preload("res://approdo.gd").open_up(g.land,Vector2.ZERO,scene.shore_paint)
		g.land.atmosphere.fog_density = g.land.HAZE
		g.land.atmosphere.ambient_light_energy = g.land.FILL_FORCE
		if not g.spirit:
			g.land.road.tower.air(g)

func air(g):
	var a: Environment = g.land.atmosphere
	a.fog_density = .022
	a.fog_light_color = Color("2a7480") if g.spirit else Color("39434f")
	a.ambient_light_energy = g.land.FILL_FORCE
	a.ambient_light_color = Color("7f95ab")
	if wider and not g.spirit:
		g.vite.called("isola").shade(a,scene.shore_paint)
	else:
		preload("res://approdo.gd").open_up(g.land,Vector2.ZERO,scene.shore_paint)

func refresh(g):
	if skiff:
		skiff.visible = open(g)
	var job: int = g.path.job
	for i in 6:
		var lit: bool = i==job and step>=STONE or step>=GRAVE and i!=job
		scene.marks[i].set_shader_parameter("tint",Color(Scene.TINTS[i]))
		scene.marks[i].set_shader_parameter("power",0. if not lit else (1.25 if i==job else .3))
		scene.rays[i].visible = i==job and step in [STONE,LESSON,DUEL,CHOICE]
	for i in 3:
		scene.flames[i].visible = (rung>>i)&1==1
	if nives:
		nives.visible = not g.spirit
	if within(g.hero.position) and inside:
		show(g)
