extends RefCounted

# The top of the tower, the Nameless King and the three endings.
# Fourth and last part of "Il Re Senza Nome".
const Husk = preload("res://husk.gd")
const CENTER := Vector3(0,0,-500)
const ENTRY := Vector3(0,0,-490.6)
const EXIT := Vector3(0,0,-488.9)
const POST := Vector3(0,0,-506.6)
# Where the player stands again in the court.
const BELOW := Vector3(0,1.7,-233.6)
const ROOM := 11.4
const KING := 2000
const SHADE := 2001
const VOICE := 2004
# Share of life at which the king kneels and calls the guardians.
const KNEEL := .25
const HIGH_BELL := 9.4
const LOW_BELL := .16
const FAME := 15
const PURSE := 120
enum {NONE,BREAK,WATCH,WEAVE}
const ENDINGS := ["","Spezzare","Vegliare","Intrecciare"]
# What each ending adds for good: found-item bonuses with the same names.
const GIFTS := [{},{"eco":6},{"difesa":2},{"cura":4,"colpo":3}]
const GIFT_TEXT := ["","Eco +6","Difesa +2","Cura +4 per ogni nemico e Colpo +3"]
const SPIRITS := [
	["Agnese","mira",Vector3(-2.7,0,-1.5),"Agnese • Ho ritrovato la strada di casa. Era più corta di come la ricordavo."],
	["Bruno, figlio di Bruno","ferry",Vector3(3.,0,18.5),"Bruno • Mio padre è laggiù, vicino al ponte. Litighiamo ancora. Che meraviglia."],
	["Caterina del mulino","mira",Vector3(-3.6,0,95),"Caterina • Il mulino gira. Non macina niente, ma gira."],
	["Ilario","ferry",Vector3(3.3,0,81),"Ilario • Avevo una barca. Adesso guardo passare quelle degli altri."],
	["Tobia","smith",Vector3(2.8,0,-136),"Tobia • Ho riempito tutte le fosse. Con la terra, questa volta."]]
var depth := 0
var greeted := false
var fallen := false
var ending := NONE
var pause := 0.
var called := false
var clock := 0.
var inside := false
var king
var stage: Node3D
var bell: Node3D
var shards: Node3D
var ghosts := []
var met := []
# The terraces of cielo_vita.gd, and what they take away: the near crags, two
# stretches of parapet.
var wider = null
var closed: Node3D
var veil: ShaderMaterial
var cloud: ShaderMaterial
var living_ := Vector2.ZERO
var link: WeakRef
var road:
	get:
		return link.get_ref()

func store(data: ConfigFile):
	for key in ["depth","greeted","fallen","ending"]:
		data.set_value("torre",key,get(key))

func restore(data: ConfigFile):
	if not road.court.seen:
		return
	greeted = data.get_value("torre","greeted",false)==true
	fallen = data.get_value("torre","fallen",false)==true
	var d = data.get_value("torre","depth",0)
	depth = clampi(d,0,2) if d is int else 0
	var e = data.get_value("torre","ending",0)
	ending = clampi(e,0,3) if fallen and e is int else NONE

func bonus(key: String) -> int:
	return GIFTS[ending].get(key,0)

# With the terraces that come up around it, see cielo_vita.gd.
static func within(at: Vector3) -> bool:
	return absf(at.z-CENTER.z)<75. and absf(at.x)<95.

# A save made up here reopens at the door of the tower, until somebody lives here.
func shelter(at: Vector3) -> Vector3:
	return BELOW if within(at) and not wider else at

func hold(target: Vector3) -> Vector3:
	var top := summit(target)
	if wider:
		return wider.hold(target,top)
	# Reopened out on the terraces, a moment before they are there.
	return target if ending and (target-CENTER).slide(Vector3.UP).length()>ROOM+3. else top

func summit(target: Vector3) -> Vector3:
	var v := (target-CENTER).slide(Vector3.UP).limit_length(ROOM)
	if depth==2 and ending!=BREAK and v.length()<1.75:
		v = (v if v.length()>.01 else Vector3.BACK).normalized()*1.75
	for post in FIRES:
		var away: Vector3 = v-post
		if away.length()<.65:
			v = post+away.normalized()*.65
	return CENTER+v

func witnesses(g) -> bool:
	return g.village.heard==7 and road.town.given()==3

# ---------------------------------------------------------------- the fight

func heed(g):
	# What was decided along the way weighs up here.
	if g.stage==3:
		g.heal(40)
		g.say("Le anime che hai liberato ti sostengono   •   +40 vita")
		g.impact.sparks(g.land,g.hero.position+Vector3.UP,Color("9ff0ff"))

func raise(g,key: int,kind: int,at: Vector3):
	var foe = road.add(g,key,kind,at)
	if key==KING and g.stage==4:
		# The king hesitates before somebody who bound the Veil as he did.
		foe.vital = foe.vital*3/4
	g.remaining[key] = foe.vital
	return foe

func tick(g,dt: float) -> bool:
	var now: bool = within(g.hero.position) and not g.descent.level
	if now!=inside:
		inside = now
		scene(g)
	haunt(g,dt)
	if not inside:
		return false
	clock += dt
	var embers: CPUParticles3D = road.embers
	embers.emitting = not wider or g.hero.position.distance_to(CENTER)<14.
	embers.position = g.hero.position+Vector3(0,2.6,0)
	closed.visible = not wider
	if wider:
		lofty(g)
	var goal := LOW_BELL if depth==2 else HIGH_BELL
	var before := bell.position.y
	bell.position.y = move_toward(bell.position.y,goal,dt*(3.+(HIGH_BELL-bell.position.y)*3.2))
	if before>goal+.001 and is_equal_approx(bell.position.y,goal):
		g.impact.play(g.land,3)
		preload("res://foley.gd").at(g.land,CENTER,"bell",5.,.4)
		for i in 5:
			g.impact.sparks(g.land,CENTER+Vector3(sin(i*TAU/5.),.3,cos(i*TAU/5.))*1.9,Color("ffb45e"))
	var swing: float = g.foes[VOICE].actor.recoil*.28 if g.foes.has(VOICE) else 0.
	bell.rotation = Vector3(sin(clock*1.3)*(.05 if depth<2 else .012)+swing*sin(clock*34.),0,sin(clock*.9)*(.03 if depth<2 else .01))
	if fallen:
		return true
	match depth:
		0:
			if not g.foes.has(KING):
				raise(g,KING,Husk.KING,POST).actor.rotation.y = PI
			elif g.remaining[KING]<=g.foes[KING].vital*KNEEL:
				kneel(g)
		1:
			if not king:
				bow(g,POST)
			if king.look.player.current_animation_position<KNEE:
				king.look.player.advance(minf(dt,KNEE-king.look.player.current_animation_position))
			pause -= dt
			if not called and pause<=0.:
				called = true
				for i in 3:
					var spot := CENTER+Vector3(-7. if i==0 else (7. if i==1 else 0.),0,-1.5 if i<2 else -7.)
					raise(g,SHADE+i,Husk.SHADE,spot).alert = true
					g.impact.sparks(g.land,spot+Vector3.UP,Color("86b8ff"))
				g.say("Il re • Alzatevi. Quando chiamo io, si risponde.")
			elif called and not range(3).any(func(i): return g.foes.has(SHADE+i)):
				empty(g)
		2:
			if is_equal_approx(bell.position.y,LOW_BELL) and not g.foes.has(VOICE):
				var voice = raise(g,VOICE,Husk.VOICE,CENTER)
				voice.alert = true
				voice.wait = 1.
				if g.fate==2:
					voice.slack = 1.18
	return true

# Seconds into the falling clip where the figure is down on its knees.
const KNEE := .62

func bow(g,at: Vector3):
	var foe = Husk.new(g.land,KING,Husk.KING,at,1)
	foe.actor.rotation.y = PI
	seat(foe)

func seat(foe):
	king = foe.actor
	foe.warning.hide()
	king.threatened = false
	king.look.play("Death",.15,0.)

func kneel(g):
	var foe = g.foes[KING]
	g.foes.erase(KING)
	g.remaining.erase(KING)
	seat(foe)
	depth = 1
	pause = 2.6
	called = false
	g.path.renown += 3
	g.clear_attacks()
	g.say("L’armatura cede • Sotto non c’è nessuno.")
	heed(g)
	g.save()

# The armour falls apart. Only the voice is left, inside the bell.
func empty(g):
	depth = 2
	if king:
		var look = king.look
		g.impact.defeat(king)
		look.player.seek(KNEE,true)
		king = null
	g.path.renown += 3
	g.say("La voce del re • La prima campana scende. Colpiscila.")
	heed(g)
	if g.fate==1:
		g.heal(25)
	g.save()

func fell(g,key: int,at: Vector3) -> bool:
	if key<KING:
		return false
	match key:
		KING:
			depth = 1
			pause = 2.6
			called = false
		VOICE:
			fallen = true
			g.path.renown += FAME
			g.health = 100
			g.say("Il re • Adesso ricordo. Mi chiamavo Aurelio.   Fama +%d"%FAME)
			road.spoils(g,at+Vector3(0,0,2.4),2,1.,PURSE)
	return true

# Called when the player is defeated, travels or enters another place.
func clear(_g):
	if king:
		king.queue_free()
		king = null
	called = false
	pause = 1.6

func scene(g):
	stage.visible = inside
	for id in ["Keep","KeepLights","AshGround","AshRoad"]:
		g.land.get_node(id).visible = not inside
	for peak in g.land.peaks:
		peak.visible = not inside
	if inside:
		lofty(g)
		bell.position.y = LOW_BELL if depth==2 else HIGH_BELL
		bell.visible = ending!=BREAK
		shards.visible = ending==BREAK
	else:
		for key in g.foes.keys():
			if key>=KING and key<g.bane.HUNTER:
				road.remove(g,key)
		clear(g)
		preload("res://approdo.gd").open_up(g.land,Vector2.ZERO,veil)
		g.land.atmosphere.ambient_light_energy = g.land.FILL_FORCE
		road.embers.emitting = false
		g.land.atmosphere.fog_density = g.land.HAZE
		air(g)

# The air up here: that of the story, or the hour of whoever lives here now.
func lofty(g):
	var a: Environment = g.land.atmosphere
	a.fog_density = .011
	a.fog_light_color = Color("4a2c30")
	a.ambient_light_color = Color("c9a79c")
	if wider and not g.spirit:
		g.vite.called("cielo").shade(a,veil)
	else:
		preload("res://approdo.gd").open_up(g.land,Vector2.ZERO,veil)
	var open_ = a.sky.sky_material.get_shader_parameter("open_sky")
	var now := Vector2(1.,open_.y) if open_ is Vector2 and open_.x else Vector2.ZERO
	if now!=living_:
		living_ = now
		cloud.set_shader_parameter("living",now)

func air(g):
	g.land.atmosphere.fog_light_color = g.land.mist
	g.land.atmosphere.ambient_light_color = g.land.fill

func climb(g):
	g.close()
	g.cancel_motion()
	road.clear(g)
	g.hero.position = ENTRY
	g.yaw = 0.
	g.hero.rotation.y = 0.
	g.facing = Vector3.FORWARD
	if depth==0 and not greeted:
		greeted = true
		var words := "«Hai aperto l’abbazia. Le anime sono scese a valle e ripetono il mio nome, ognuna a modo suo, e lo sbagliano tutte. Lo senti, quanto fa male?»"
		if g.stage==4:
			words = "«Tu hai legato il Velo, come feci io. Allora capisci. Abbassa la lama. Quassù c’è posto per due.»\n\nPer un momento esita."
		road.sheet(g,"IL RE SENZA NOME","In cima alla torre il vento non fa rumore. Sotto, soltanto nuvole. La prima campana pende da una corona di pietra.\n\n"+words+"\n\nPoi si alza. Nell’elmo non c’è un volto.",[["Avanza",g.close]])
	g.refresh()
	g.save()
	g.view()

func descend(g):
	g.close()
	g.cancel_motion()
	g.hero.position = BELOW
	g.yaw = PI
	g.hero.rotation.y = PI
	g.refresh()
	g.save()
	g.view()

# ---------------------------------------------------------------- guidance

func target(g) -> Vector3:
	if not within(g.hero.position):
		return road.court.TOWER
	if fallen:
		return EXIT if ending else CENTER
	var best := POST if depth<2 else CENTER
	var gap := INF
	for key in g.foes:
		var at: Vector3 = g.foes[key].actor.position
		if key>=KING and g.hero.position.distance_to(at)<gap:
			gap = g.hero.position.distance_to(at)
			best = at
	return best

func describe(g,q):
	var chapter := "Il Re Senza Nome"
	if not within(g.hero.position):
		var help := "Il re aspetta in cima. Se cadi, riparti da questa porta e dal punto dello scontro a cui eri arrivato."
		if fallen:
			help = "Il re è libero. La prima campana aspetta la tua scelta."
		return q.step(g,"La torre del re",road.court.TOWER,3.2,"Raggiungi la porta della torre","F Sali sulla torre",[KEY_E],help)
	if fallen:
		return q.step(g,"La prima campana",CENTER,3.4,"Torna alla prima campana","F Decidi la sorte della campana",[KEY_E],"La scelta cambia la valle per sempre. Puoi scendere, parlare con chi vuoi e tornare quando hai deciso.")
	var combat = preload("res://combat_guide.gd")
	match depth:
		0:
			return combat.describe(q,g,chapter,target(g),"Affronta il re in fondo alla terrazza","Due falciate di seguito, poi un cerchio e un anello. Dopo la prima falciata non rientrare subito. Per l’anello stai vicino al re oppure salta.")
		1:
			return combat.describe(q,g,"Le ombre dei custodi",target(g),"Abbatti le ombre dei custodi","Il re è in ginocchio e chiama i custodi che hai già sconfitto. Abbatti prima la Tessitrice, che colpisce da lontano.")
	return combat.describe(q,g,"La voce del re",target(g),"Colpisci la prima campana","La campana alterna un cerchio stretto, da cui uscire, e un anello largo, in cui entrare. Quando la voce chiede il tuo nome, non colpire e non usare Eco: se taci resta scoperta.")

func identify(g,s) -> bool:
	if not within(g.hero.position):
		return false
	if g.near(EXIT,1.9):
		s.verb = "Scendi"
	elif fallen and g.near(CENTER,3.4):
		s.verb = "Osserva" if ending else "Scegli"
	return true

func interact(g) -> bool:
	if not within(g.hero.position):
		return false
	if g.near(EXIT,1.9):
		descend(g)
	elif fallen and g.near(CENTER,3.4):
		if ending:
			g.say(["","Restano i pezzi. Alcuni suonano ancora, se li tocchi.","La campana tace. Dentro, inciso di fresco, c’è un nome solo.","Sul bronzo i nomi sono tornati. Nessuno è scritto da solo."][ending])
		else:
			choose(g)
	return true

func door(g):
	var court = road.court
	var first: bool = not court.seen
	court.seen = true
	var rows := [["Sali sulla torre",climb.bind(g)],["Torna alla corte",g.close]]
	if ending:
		road.sheet(g,"LA TORRE DELLA PRIMA CAMPANA","La porta è aperta. "+("Dall’alto scende il vento, e con il vento un odore di pane." if g.vite.called("cielo").open(g) else "Dall’alto scende soltanto il vento."),rows)
	elif fallen:
		road.sheet(g,"LA TORRE DELLA PRIMA CAMPANA","La campana aspetta la tua scelta.\n\n"+advice(g),rows)
	elif first:
		road.sheet(g,"LA TORRE DELLA PRIMA CAMPANA","Sulla porta c’è un registro di ferro, con migliaia di righe raschiate. Oda ti ha seguito fin qui. Passa un dito sull’ultima.\n\n«L’ho scritta io, questa. Lui mi ha chiesto di cancellarla, e io ho obbedito. Lassù non troverai un mostro. Troverai uno che non sa più a chi chiedere scusa.»\n\n"+advice(g),rows)
	else:
		road.sheet(g,"LA TORRE DELLA PRIMA CAMPANA",["Il re ti aspetta in cima.","Il re è in ginocchio. Le ombre dei custodi sono ancora in piedi.","Dell’armatura non resta nulla. La voce è ancora nella campana."][depth]+"\n\n"+advice(g),rows)

func advice(g) -> String:
	if witnesses(g):
		return "«Toma, Ari e Nilo ti hanno prestato il loro racconto, e qui tre persone ti devono un nome. Lassù ricordatene: la campana non va per forza spezzata o servita.»"
	return "«A Valbruma c’è chi non hai ancora ascoltato: il forno, la scuola, il mulino. Voci raccolte %d su 3. Puoi andarci adesso, la torre non scappa. Con loro ci sarebbe una terza strada.»"%road.town.count(g.village.heard)

# ---------------------------------------------------------------- endings

func choose(g):
	var rows := [["Spezza la campana",confirm.bind(g,BREAK)],["Prendi il posto del re e veglia",confirm.bind(g,WATCH)]]
	var tail := "\n\nOltre a queste due, una terza strada chiede testimoni che non hai ancora ascoltato."
	if witnesses(g):
		rows.append(["Intreccia i nomi di chi è disposto a prestarli",confirm.bind(g,WEAVE)])
		tail = "\n\nQualcuno sale le scale. Toma, Ari, Nilo. Marta, Corrado, Vieri."
	rows.append(["Scendi a pensarci",descend.bind(g)])
	road.sheet(g,"LA PRIMA CAMPANA","Il bronzo è ancora caldo. Dentro, uno sull’altro, ci sono tutti i nomi della valle. Senza qualcuno che la tenga, il Velo si aprirà."+tail,rows)

func confirm(g,which: int):
	road.sheet(g,ENDINGS[which].to_upper(),["",
		"Tutti i nomi torneranno a chi li ha persi. Il Velo cadrà: vivi e morti divideranno la stessa valle, e con loro potrebbe tornare anche chi dormiva da più tempo.\n\nÈ una scelta definitiva.",
		"Darai il tuo nome al Velo. La valle sarà al sicuro, e nessuno ricorderà chi l’ha salvata.\n\nÈ una scelta definitiva.",
		"Ognuno presterà il proprio nome senza perderlo. Il Velo diventerà una soglia, da attraversare soltanto se lo si vuole.\n\nÈ una scelta definitiva."][which],
		[[["","Colpisci la campana","Pronuncia il tuo nome","Chiedi a tutti di parlare"][which],seal.bind(g,which)],["Torna indietro",choose.bind(g)]])

func seal(g,which: int):
	ending = which
	g.path.renown += 10
	g.impact.play(g.land,3)
	scene(g)
	g.refresh()
	g.save()
	road.sheet(g,ENDINGS[which].to_upper(),["",
		"Colpisci una volta sola. La crepa sale come un ramo, e la campana si apre senza rumore.\n\nPoi il rumore arriva, ed è fatto di voci. Migliaia. Ognuna dice il proprio nome, e lo dice giusto.\n\nTra quelle voci ce n’è una che ride. «Aurelio» ripete. «Aurelio. Che nome ridicolo, per un re.»",
		"Lo dici piano, perché basta. La campana lo prende con delicatezza, una lettera alla volta.\n\nAurelio ti guarda finché può. «Io l’ho cancellato per paura» dice. «Tu lo stai regalando. Forse è questo che non avevo capito.»\n\nIl Velo si richiude. Tutto è al suo posto, tranne te.",
		"Toma comincia. Poi Ari, poi Nilo. Marta canta il suo. Corrado lo scrive. Vieri lo grida dalle mura.\n\nNessuno dei nomi si consuma. Passano di voce in voce, e il Velo si tesse intorno a loro come intorno a un telaio.\n\nL’ultimo a parlare è Aurelio. Oda lo aggiunge in fondo alla pagina, e questa volta non cancella."][which],
		[["Scendi a valle",homecoming.bind(g)]])

func homecoming(g):
	g.close()
	g.cancel_motion()
	g.hero.position = g.land.START
	g.yaw = 0.
	g.hero.rotation.y = 0.
	g.facing = Vector3.FORWARD
	g.health = 100
	g.refresh()
	g.save()
	g.view()
	road.sheet(g,"LA VALLE, DOPO",fate_of_ivo(g)+"\n\n"+fate_of_valbruma(g)+"\n\n"+fate_of_souls(g),[["Continua",curtain.bind(g)]])

func fate_of_ivo(g) -> String:
	if g.fate==1:
		return ["","Ivo ha rimesso in acqua la barca. A volte la riporta a riva piena, e i passeggeri non bagnano le assi.","Ivo ripara la barca davanti a casa. Ti saluta come si saluta chiunque passi.","Ivo traghetta chi vuole andare a trovare qualcuno. Li aspetta sempre, per il ritorno."][ending]
	return ["","Al guado le luci restano accese. Adesso sono in molti a tenerle, e Ivo ha finalmente qualcuno con cui parlare.","Al guado le luci restano accese. Ivo non sa più per chi le tiene, ma non le spegne.","Al guado le luci segnano la soglia. Ivo chiede a ognuno se è sicuro, e poi lo lascia passare."][ending]

func fate_of_valbruma(g) -> String:
	if g.village.choice==1:
		return ["","A Valbruma si apparecchia per tutti, anche per chi non mangia più.","A Valbruma il forno è acceso. Una statua in piazza non ha volto: nessuno ricorda chi raffiguri.","A Valbruma la porta della scuola resta aperta la notte. Ogni tanto entra una classe che non è di quest’anno."][ending]
	return ["","Leda e i suoi figli sono tornati dal pozzo. Camminano per Valbruma in silenzio, tenendosi per mano.","Valbruma riposa. Di là dal Velo, Leda racconta ai figli di qualcuno. Il nome non le viene, ma sorride.","Una sera l’anno il pozzo di Valbruma si illumina. Leda sale con i figli, saluta e torna giù."][ending]

func fate_of_souls(g) -> String:
	var mira: String = ["","Mira ha messo un secondo bicchiere sul davanzale. Non è mai vuoto al mattino.","Mira ti vede arrivare e si ferma. «Una faccia nuova. Entra, il fuoco è acceso. Come ti chiami?»","Mira ti corre incontro e ti chiama per nome. Dietro di lei, tutti gli altri."][ending]
	return ("Le anime dell’abbazia hanno scelto dove stare. " if g.stage==3 else "Le catene dell’abbazia si sono sciolte da sole. ")+mira

func curtain(g):
	road.sheet(g,"IL RE SENZA NOME","Fine   •   "+ENDINGS[ending]+"\n\nLa valle resta aperta, e resta cambiata. Il tuo dono: "+GIFT_TEXT[ending]+"."+("" if g.party else "\n\nDa stanotte, sopra la torre del re, si vedono delle finestre accese.")+"\n\nGrazie per aver percorso questa strada.",[["Torna nella valle",g.close]])

# Lines people say once the story is over. Empty means nothing new.
func word(who: String) -> String:
	if not ending:
		return ""
	return {
		"mira":["","Mira • Stanotte ha bussato mia nonna. Riposa, qui c’è posto per tutti.","Mira • Non ci conosciamo, vero? Riposa pure, viandante.","Mira • Eccoti. Riposa: di là ti salutano tutti."],
		"oda":["","«Il registro è vuoto. Ognuno il suo nome se l’è ripreso. Non ho mai avuto così poco da fare.»","«C’è una riga nuova, nel registro. La grafia è mia, ma non ricordo di averla scritta. Tu ne sai qualcosa?»","«Scrivo ancora, ma in un altro modo. Adesso sotto ogni nome c’è spazio, e chi vuole aggiunge qualcosa.»"],
		"town":["","«La sera siamo il doppio. Bisogna imparare a farsi da parte.»","«Chi va là? Una faccia nuova. È la prima volta che passi da Senzavolto?»","«Ieri ho attraversato la soglia. Un’ora soltanto. Mi aspettavano.»"]}[who][ending]

func journal() -> String:
	if ending:
		return "LA PRIMA CAMPANA   •   %s   •   Dono: %s"%[ENDINGS[ending],GIFT_TEXT[ending]]
	if fallen:
		return "LA PRIMA CAMPANA   •   Il re ha ritrovato il suo nome: Aurelio. La campana aspetta la tua scelta."
	return "LA TORRE   •   "+["Il re ti aspetta in cima.","Il re è in ginocchio. Restano le ombre dei custodi.","Dell’armatura non resta nulla. La voce è nella campana."][depth]

# ---------------------------------------------------------------- the valley, after

const LIGHTS := [.61,.66,.72,.95]
# The light from above that each ending leaves, and how the night dims it.
func shine(moon: DirectionalLight3D,dark: float):
	moon.light_color = [Color("c1d0e7"),Color("b4e2dc"),Color("c4d4ff"),Color("ffd2a0")][ending].lerp(Color("8fa4d8"),.8*dark)
	moon.light_energy = LIGHTS[ending]*lerpf(1.,.55,dark)

func refresh(g):
	var land = g.land
	land.mist = [land.MIST,Color("30484c"),Color("2c3650"),Color("6a4e44")][ending]
	land.fill = [land.FILL,Color("9fc4c4"),Color("93a9d4"),Color("d9b493")][ending]
	shine(land.moon,0.)
	if ending:
		land.atmosphere.sky.sky_material.set_shader_parameter("age",ending)
		land.get_node("KeepLights").material_override.set_shader_parameter("hearth",[Vector3.ONE,Vector3(.16,.62,.56),Vector3(.55,.66,1.),Vector3(1.,.68,.26)][ending])
	if not inside and not g.spirit and (g.hero.position.z>-40. or not road.here(g)) and not g.cloister.inside(g):
		air(g)
	if ending in [BREAK,WEAVE] and ghosts.is_empty():
		summon(land)
	for ghost in ghosts:
		ghost.visible = road.open(g) and ending in [BREAK,WEAVE]

# Those who came back. Built only once the story has let them in.
func summon(land):
	var mist := StandardMaterial3D.new()
	mist.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mist.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mist.albedo_color = Color(.42,.78,.8,.34) if ending==BREAK else Color(1.,.8,.5,.34)
	mist.rim_enabled = true
	mist.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	for plan in SPIRITS:
		var ghost = land.figure(plan[2],"5a6a70","79fff1")
		var look = preload("res://champion.gd").attach(ghost,plan[1])
		ghost.look = look
		for mesh: MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
			mesh.material_override = mist
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mesh.visible = String(mesh.name) not in ["Eyes","Brows"]
		var plate := Label3D.new()
		ghost.add_child(plate)
		plate.text = plan[0]
		plate.position.y = 2.45
		plate.font_size = 36
		plate.outline_size = 9
		plate.pixel_size = .0009
		plate.fixed_size = true
		plate.modulate = Color("a9e6e2")
		plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		plate.visibility_range_end = 14.
		ghosts.append(ghost)

func haunt(g,dt: float):
	for i in ghosts.size():
		var ghost = ghosts[i]
		var gap: float = ghost.position.distance_to(g.hero.position)
		if not ghost.visible or gap>32.:
			continue
		ghost.position.y = .1+.05*sin(g.gesture_time*1.4+i)
		var way: Vector3 = g.hero.position-ghost.position
		if gap<7.:
			ghost.rotation.y = lerp_angle(ghost.rotation.y,atan2(-way.x,-way.z),1.-exp(-dt*2.))
		ghost.look.play("Talk" if gap<3.4 else "Wait",.45)
		ghost.look.player.advance(dt)
		if gap<3.2 and i not in met:
			met.append(i)
			g.say(SPIRITS[i][3])

# ---------------------------------------------------------------- scenery

const GAPS := [10,11,12,32,33,34]
const FIRES := [Vector3(-7.6,0,6.6),Vector3(7.6,0,6.6),Vector3(-7.6,0,-6.6),Vector3(7.6,0,-6.6)]

func build(land):
	var rng := RandomNumberGenerator.new()
	rng.seed = 2004
	for gx in range(-3,4):
		for gz in range(-3,4):
			var at := Vector3(gx*4.1,0,gz*4.1)
			if at.length()<13.5:
				land.shape(land,CENTER+at+Vector3(0,-.86-.02*((gx+gz)%2),0),Vector3(4.1,1.6,4.1),"5a5868")
	for ring in range(2,15):
		var radius := ring*.86
		var n := int(TAU*radius/1.15)
		for i in n:
			var a := TAU*(i+.5*(ring%2))/n
			if rng.randf()<.06:
				continue
			var slab = land.shape(land,CENTER+Vector3(sin(a)*radius,-.04+rng.randf()*.02,cos(a)*radius),Vector3(1.07,.1,.79),["6b6878","5a5868","625c68"][rng.randi()%3])
			slab.rotation.y = a
	land.shape(land,CENTER+Vector3(0,-.02,0),Vector3(2.5,.1,2.5),"74707e",1)
	# The rim: a round course of stone and a broken parapet.
	for i in 44:
		var a := TAU*i/44.
		var out := Vector3(sin(a),0,cos(a))
		var course = land.shape(land,CENTER+out*12.9+Vector3.UP*-.6,Vector3(1.95,1.7,1.7),"515164")
		course.rotation.y = a
		if absf(angle_difference(a,0.))<.2:
			continue
		var tall := rng.randf_range(.35,1.25)
		# East and west the stone is loose: plant() closes the gap.
		if i in GAPS:
			rng.randf()
			rng.randf()
			continue
		var wall = land.shape(land,CENTER+out*13.+Vector3.UP*(tall*.5+.2),Vector3(1.88,tall,.8),"515164")
		wall.rotation = Vector3(rng.randf_range(-.03,.03),a,0)
		if i%2 and tall>.7:
			land.shape(land,CENTER+out*13.+Vector3.UP*(tall+.55),Vector3(.95,.8,.78),"49576c").rotation.y = a
	# Eight ribs rise like a crown and hold the bell.
	for i in 8:
		var a := TAU*(i+.5)/8.
		var out := Vector3(sin(a),0,cos(a))
		var broken := i in [1,6]
		var last := Vector3.ZERO
		for j in 13:
			var t := j/12.
			var arc := t*PI*.5
			var point := CENTER+out*(13.4*cos(arc)+1.3*sin(arc))+Vector3.UP*(15.4*sin(arc)-.4)
			if j and not (broken and j>7):
				var mid := (last+point)*.5
				var part = land.shape(land,mid,Vector3(1.5-.8*t,last.distance_to(point)*1.06,1.2-.6*t),"454256" if j%3 else "646072")
				var up := (point-last).normalized()
				var side := Vector3.UP.cross(out).normalized()
				part.basis = Basis(side,up,side.cross(up))*Basis.from_scale(part.scale)
			last = point
		var foot = land.shape(land,CENTER+out*13.5+Vector3.UP*.7,Vector3(2.1,2.6,1.9),"454256")
		foot.rotation.y = a
		land.shape(land,CENTER+out*13.2+Vector3.UP*2.2,Vector3(2.3,.3,2.1),"646072").rotation.y = a
	land.shape(land,CENTER+Vector3.UP*15.1,Vector3(3.4,.7,3.4),"454256",1)
	# A seat with nobody's crest, at the far edge.
	for i in 3:
		land.shape(land,CENTER+Vector3(0,.1+i*.18,-10.9-i*.35),Vector3(5.2-i*.8,.2,2.6-i*.5),"646072")
	land.shape(land,CENTER+Vector3(0,2.9,-12.2),Vector3(2.1,4.9,.5),"454256")
	land.shape(land,CENTER+Vector3(0,1.05,-11.5),Vector3(1.6,.9,1.),"515164")
	for side in [-1,1]:
		land.shape(land,CENTER+Vector3(side*.95,1.5,-11.4),Vector3(.32,1.1,1.1),"515164")
		land.shape(land,CENTER+Vector3(side*1.25,3.3,-12.2),Vector3(.4,6.,.5),"49576c")
		land.shape(land,CENTER+Vector3(side*1.25,6.7,-12.2),Vector3(.6,1.5,.6),"393748",0)
	for i in 5:
		land.shape(land,CENTER+Vector3(-.7+i*.35,5.7+.18*(2-absi(i-2)),-12.2),Vector3(.24,1.1,.24),"9a7554",0).rotation.z = (2-i)*.13
	# The way down.
	land.shape(land,EXIT+Vector3(0,.01,0),Vector3(1.9,.08,1.5),"232032")
	for i in 5:
		land.shape(land,EXIT+Vector3(-.72+i*.36,.07,0),Vector3(.33,.07,1.4),"392b30" if i%2 else "422f30")
	for post in FIRES:
		road.court.brazier(land,CENTER+post)

# Parts that exist only while somebody is up here.
func plant(land,wilds,grain: Texture2D):
	stage = Node3D.new()
	stage.name = "Tower"
	land.add_child(stage)
	stage.position = CENTER
	stage.visible = false
	var sea := MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(620,620)
	sheet.subdivide_width = 26
	sheet.subdivide_depth = 26
	sea.mesh = sheet
	cloud = ShaderMaterial.new()
	cloud.shader = preload("res://cloudsea.gdshader")
	cloud.set_shader_parameter("grain",grain)
	sea.material_override = cloud
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sea.position.y = -11.
	stage.add_child(sea)
	# Crags and lesser towers pierce the clouds. The nearest give way to
	# the terraces, when there are any.
	var st := SurfaceTool.new()
	var near_ := SurfaceTool.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var crag := SurfaceTool.new()
	crag.create_from(preload("res://wilds.gd").new().peak_mesh(44),0)
	crag.index()
	var stone := crag.commit()
	for i in 15:
		var a := TAU*i/15.+rng.randf_range(-.12,.12)
		var far := rng.randf_range(70.,150.)
		var high := rng.randf_range(16.,40.)
		(near_ if far<118. else st).append_from(stone,0,Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3(34,high,30)),Vector3(sin(a)*far,-14.+high*.3,cos(a)*far)))
	for i in 7:
		var a := TAU*(i+.35)/7.
		var far := 34.+9.*(i%3)
		var shaft := CylinderMesh.new()
		shaft.radial_segments = 9
		shaft.rings = 0
		shaft.top_radius = .42
		shaft.height = 1.
		var tall := 15.+6.*(i%3)
		var at := Vector3(sin(a)*far,-13.+tall*.5,cos(a)*far)
		near_.append_from(shaft,0,Transform3D(Basis.from_scale(Vector3(7,tall,7)),at))
		for j in 2:
			var band := CylinderMesh.new()
			band.radial_segments = 9
			band.rings = 0
			band.top_radius = .54
			band.height = 1.
			near_.append_from(band,0,Transform3D(Basis.from_scale(Vector3(6.9,1.1,6.9)),at+Vector3.UP*tall*(.48-.3*j)))
		var cap := CylinderMesh.new()
		cap.radial_segments = 9
		cap.rings = 0
		cap.top_radius = 0.
		cap.height = 1.
		near_.append_from(cap,0,Transform3D(Basis.from_scale(Vector3(6.6,7,6.6)),at+Vector3.UP*(tall*.5+3.5)))
	var spires := MeshInstance3D.new()
	spires.mesh = st.commit()
	veil = ShaderMaterial.new()
	veil.shader = preload("res://keep.gdshader")
	veil.set_shader_parameter("grain",grain)
	veil.set_shader_parameter("foot",Vector2(4.,-11.))
	spires.material_override = veil
	spires.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(spires)
	closed = Node3D.new()
	stage.add_child(closed)
	var crags := MeshInstance3D.new()
	crags.mesh = near_.commit()
	crags.material_override = veil
	crags.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	closed.add_child(crags)
	for i in GAPS:
		var a: float = TAU*i/44.
		var tall: float = .8+.35*sin(i*2.6)
		land.shape(closed,Vector3(sin(a)*13.,tall*.5+.2,cos(a)*13.),Vector3(1.88,tall,.8),"515164").rotation.y = a
	cast(land)

static func bronze_bell() -> ArrayMesh:
	var smith = preload("res://wanderer.gd").new()
	smith.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	smith.loft([[.9,.04,.04,0,0],[.7,.95,.95,0,0,"140d0b"],
		[.1,1.38,1.38,0,0,"1d1310"],[0.,1.5,1.5,0,0,"39271c"],
		[.02,1.66,1.66,0,0,"7d4d2c"],[.12,1.67,1.67,0,0,"b07a40"],
		[.24,1.52,1.52,0,0,"5c3621"],[.62,1.31,1.31,0,0,"82522f"],
		[.7,1.34,1.34,0,0,"c79a55"],[.79,1.27,1.27,0,0,"60402a"],
		[1.5,1.08,1.08,0,0,"6f482b"],[1.57,1.11,1.11,0,0,"b98d4e"],
		[1.65,1.06,1.06,0,0,"57392a"],[2.4,.95,.95,0,0,"654a35"],
		[2.5,.99,.99,0,0,"b98a52"],[2.6,.93,.93,0,0,"6d4429"],
		[2.86,.7,.7,0,0,"8d6238"],[3.02,.3,.3,0,0,"7a5130"],[3.06,.01,.01,0,0,"5d3c24"]])
	return smith.surface.commit()

static func bronze() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(1.5,1.35,1.2)
	m.metallic = .82
	m.metallic_specular = .7
	m.roughness = .36
	return m

func cast(land):
	bell = Node3D.new()
	stage.add_child(bell)
	bell.position.y = HIGH_BELL
	var body := MeshInstance3D.new()
	body.name = "FirstBell"
	body.mesh = bronze_bell()
	body.material_override = bronze()
	bell.add_child(body)
	land.shape(bell,Vector3(0,7.2,0),Vector3(.13,8.6,.13),"392b30",1)
	land.shape(bell,Vector3(0,3.3,0),Vector3(.5,.7,.24),"9a7554",1)
	# Names burn through the bronze.
	var line := StandardMaterial3D.new()
	line.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line.albedo_color = Color(1.5,.52,.13)
	var st := SurfaceTool.new()
	for row in 3:
		var y: float = [1.02,1.27,2.02][row]
		var radius: float = [1.215,1.15,1.012][row]
		for i in 30:
			if (i*7+row*5)%11<3:
				continue
			var a := TAU*i/30.
			var seat := Transform3D(Basis(Vector3.UP,a),Vector3(sin(a)*radius,y,cos(a)*radius))
			for j in 3:
				var box := BoxMesh.new()
				box.size = Vector3(.016,.15 if j==0 else .085,.02)
				var kind := (i*5+row*3)%7
				var lean: float = 0. if j==0 else [.7,-.8,1.57,.45,-.5,1.1,-1.2][(kind+j*2)%7]
				st.append_from(box,0,seat*Transform3D(Basis(Vector3.BACK,lean),Vector3(.03*float((kind%3)-1) if j else 0.,.05*(1.5-j)*float(j>0),0)))
	var names := MeshInstance3D.new()
	names.mesh = st.commit()
	names.material_override = line
	names.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bell.add_child(names)
	var light := OmniLight3D.new()
	bell.add_child(light)
	light.position.y = -.3
	light.light_color = Color("ff9c48")
	light.light_energy = 2.2
	light.omni_range = 9.
	# Cold light from the hole in the clouds, so that the dark armour reads.
	var gleam := OmniLight3D.new()
	stage.add_child(gleam)
	gleam.position = Vector3(3.5,7.5,1.)
	gleam.light_color = Color("b9ccff")
	gleam.light_energy = 3.4
	gleam.omni_range = 17.
	gleam.omni_attenuation = .7
	# What is left of it, for whoever chose to strike.
	shards = Node3D.new()
	stage.add_child(shards)
	shards.visible = false
	for i in 9:
		var a := i*2.4
		var piece = land.shape(shards,Vector3(sin(a)*(.5+.17*i),.16,cos(a)*(.5+.17*i)),Vector3(.9-.05*i,.16,.7),"9a7554" if i%3 else "7a3634")
		piece.rotation = Vector3(.3*sin(i*3.),a,.35*cos(i*2.))
