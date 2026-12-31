extends Control

# One instruction supplies the HUD, journal and touch highlights.
const Combat = preload("res://combat_guide.gd")
var escape := Vector2.ZERO
var chapter := ""
var instruction := ""
var detail := ""
var keys := []
var destination := Vector3.ZERO
var ready_here := false
var diamond := Vector2.ZERO
var show_marker := false
var bearing := Vector2.ZERO
var highlights := []
var clock := 0.
var last := []
# Desktop hides the action cluster, so only visible controls are framed.
var plain := false
var game

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func step(game,title,goal,range_m,travel,action,inputs,help):
	chapter = title
	detail = help
	destination = goal
	ready_here = game.near(goal,range_m)
	keys = inputs if ready_here else []
	instruction = action if ready_here else travel
	if ready_here and keys==[KEY_K]:
		if game.forms.beast():
			keys = [KEY_R]
			instruction = "Premi Muta per tornare umano, poi usa Eco"
		elif game.echo>0:
			keys = []
			instruction = "Resta qui • Eco disponibile tra %.1f s"%(ceilf(game.echo*10)/10)
	return instruction

# The sea without water waits behind anything else that was chosen.
func seaward(g) -> bool:
	return g.sea.guiding(g) and (g.sea.within(g.hero.position) or not (g.sides.guiding(g) or g.bane.guiding(g) or g.rise.guiding(g) or g.viva.tales.guiding(g) or g.vite.leading(g) or g.lands.guiding(g) or g.land.ridge.tracked))

# Nothing chosen: whoever starts to lead calls this first. Tasks and rites
# stay in hand, only the screen stops pointing at them.
func quiet(g):
	g.seeking = 0
	g.satchel.destination = -1
	g.bane.followed = false
	g.rise.followed = false
	g.isle.tracked = false
	g.raid.tracked = false
	for realm in g.land.realms:
		realm.tracked = -1
	g.sides.tracked = false
	g.lands.tracked = -1
	g.viva.tales.tracked = ""
	g.vite.quiet()
	g.land.ridge.tracked = false

func describe(g):
	var v = g.land
	var a = g.archive
	var c = g.cloister
	var r = v.ridge
	var village = g.village
	var salt = g.salt
	var here: Vector3 = g.hero.position
	var both := [KEY_E,KEY_F]
	if g.seeking and g.Relics.available(g,g.seeking):
		return g.Relics.guide(g,self)
	if a.inside(g):
		if a.notes==3:
			return step(g,"Archivio • La scelta",a.ALTAR,2.8,"Vai all’altare centrale",a.caption(g),both,"Custodia riduce di 3 i danni dei custodi. Canto aumenta di 8 i danni di Eco. La scelta è permanente.")
		var name: String = a.NAMES[a.notes]
		return step(g,"Archivio • Campana %d di 3"%(a.notes+1),a.target(),2.8,"Raggiungi la campana di "+name,a.caption(g),both,"Segui il rombo fino alla campana. Giorno e alba indicano Sole. Stelle e notte indicano Luna. Puoi riprovare senza perdere le voci.")
	if g.passage.walking:
		return g.passage.guide(g,self)
	var realm = v.guide_of(g)
	if realm:
		return realm.guide(g,self)
	if g.raid.guiding(g):
		return g.raid.guide(g,self)
	if g.isle.guiding(g):
		return g.isle.guide(g,self)
	if seaward(g):
		return g.sea.guide(g,self)
	if g.sides.guiding(g):
		return g.sides.guide(g,self)
	if g.bane.guiding(g):
		return g.bane.guide(g,self)
	if g.rise.guiding(g):
		return g.rise.guide(g,self)
	if g.viva.tales.guiding(g):
		return g.viva.tales.guide(g,self)
	var living = g.vite.leading(g)
	if living:
		return living.tales.guide(g,self)
	if g.lands.guiding(g):
		return g.lands.guide(g,self)
	if g.spirit:
		if g.path.verses==4:
			return step(g,"Chiostro • Disciplina ritrovata",here,0,"","G Torna alla campana, poi apri Patto",[KEY_F],"Alla campana apri Patto e scegli la nuova disciplina. Servono 3 Fama.")
		if c.inside(g):
			var name: String = "il centro del lago" if g.path.verses==3 else c.NAMES[c.ORDERS[g.path.job][g.path.verses]]
			return step(g,"Chiostro sommerso",c.target(g),2.1,"Segui il rombo verso "+name,c.objective(g),[KEY_E],"Ascolta le tre voci nell’ordine indicato. Dopo la terza, attiva il cristallo al centro. Con G torni alla campana senza perdere i progressi.")
		if not g.discovered:
			return step(g,"Oltre il Velo",v.GUIDE,4,"Raggiungi la Guida tra le colonne","F Parla alla Guida",[KEY_E],"La Guida sblocca il cammino ibrido. Poi segui il rombo verso est fino al forziere.")
		return step(g,"Il sigillo lunare",v.CHESTS[0],2.5,"Vai al varco a est" if g.path.owned[1] else "Cerca il forziere a est","F Entra nel Chiostro" if g.path.owned[1] else "F Apri il forziere",[KEY_E],"Dopo aver raccolto il sigillo, premi di nuovo F sul varco. G ti riporta alla campana.")
	var high: bool = g.land.Ridge.upon(here)
	if high or r.tracked:
		if not high or r.leaving or r.choice:
			return step(g,"Osservatorio",r.RETURN,-1,"Scendi al guado" if high else "Segui il sentiero a est del guado","",[],"Segui il rombo lungo il sentiero. Puoi riprendere la storia dal Diario.")
		if r.found==3:
			return step(g,"Il faro di Alise",r.ORRERY,3,"Raggiungi l’astrolabio in cima",r.objective(g),both,"Scegli chi guiderà il faro. Vivi cura 5 vita per schivata perfetta. Morti riduce il recupero di Schiva di 0,25 s.")
		return step(g,"Le lenti di Alise",r.target(here),2.65,"Raggiungi la lente luminosa • %d/2"%int(r.found!=0),"2 Usa Eco accanto alla lente",[KEY_K],"Attiva entrambe le lenti con Eco, poi prosegui verso il meccanismo in cima.")
	if g.chorus.remaining>0:
		return step(g,"Coro di Valbruma",g.chorus.site(),3,g.chorus.caption(),g.chorus.caption(),[KEY_K],"Usa Eco al mulino, alla scuola e al forno entro 45 secondi. Se scade il tempo, riprova al pozzo.")
	if g.land.road.here(g) and g.hero.position.z<-47. and g.land.road.guiding(g):
		return g.land.road.describe(g,self)
	if salt.complete and here.z>118:
		return step(g,"Ritorno dal Passo",salt.ALTAR,4,"Raggiungi l’arco in fondo al passo","G Carro per il borgo di Mira",[KEY_F],"Sotto l’arco sali sul carro di Ivo, oppure torna al borgo per la strada. Prosegui a nord verso la campana.")
	if g.foes.has(g.Collector.KEY):
		var story := "L’Esattore vuole riprendersi i nomi dei vivi." if village.choice==1 else "L’Esattore vuole spezzare il riposo dei morti."
		return Combat.describe(self,g,"Il debito di Valbruma",g.foes[g.Collector.KEY].actor.position,"Vai dall’Esattore vicino alla scuola",story+" Esci dal ventaglio, poi cerca lo spicchio libero. Sotto metà vita attacca più in fretta. Puoi abbandonare la sfida qui.")
	return tale(g)

# The story in the valley, whatever else is being followed.
func tale(g):
	var v = g.land
	var a = g.archive
	var village = g.village
	var salt = g.salt
	var here: Vector3 = g.hero.position
	var both := [KEY_E,KEY_F]
	if g.onset.on(g):
		return g.onset.guide(g,self)
	if g.foes.has(g.Vesper.KEY) or g.stage==1:
		var target = g.waypoint()
		var boss: bool = g.foes.has(g.Vesper.KEY)
		return Combat.describe(self,g,"Serafide del Vespro" if boss else "Custodi • %d rimasti"%g.wardens(),target,"Raggiungi la Serafide" if boss else "Raggiungi il custode • %d rimasti"%g.wardens(),("L’arma colpisce da sola, tu scegli le abilità. Le barre gialle si interrompono, per quelle grigie serve una difesa. Esci dal terreno che si spacca." if g.duel.tactical else "L’arma colpisce da sola. Apri le crepe con la prima abilità, falle esplodere con la seconda. Esci dal terreno che si spacca.") if g.duel.on else "Tieni premuto Colpo da vicino. Eco colpisce anche a distanza. Esci dal terreno che si spacca. Per l’anello, raggiungi il centro vuoto o esci dal bordo.")
	if g.stage==0:
		return step(g,"Il risveglio",v.MIRA,4,"Vai da Mira al borgo","F Parla a Mira • Fino ad allora puoi cambiare classe in Patto",[KEY_E],"Apri Patto per scegliere origine, classe e maledizione prima di parlare con Mira. Poi premi Parla per iniziare.")
	if g.stage==2:
		return step(g,"La campana dell’abbazia",v.ABBEY,4,"Avvicinati alla grande campana a nord","F Libera le anime • G Vincola il Velo",both,"Libera fa recuperare 25 vita con Eco. Vincola porta la sua potenza base a 75. Dopo la scelta torna da Mira.")
	if g.phase in [0,3]:
		return step(g,"Il ritorno al borgo",v.MIRA,4,"Torna da Mira al borgo","F Parla a Mira per proseguire",[KEY_E],"Lascia l’abbazia e segui la strada per il borgo. Alla campana puoi anche entrare nel Velo con G. È un percorso facoltativo.")
	if g.phase==1:
		var i = g.order()[g.solved]
		var sides := ["ovest","est","sud"]
		var side: String = sides[i]
		var sequence := PackedStringArray()
		for index in g.order():
			sequence.append(sides[index])
		return step(g,"I tre bracieri • %d/3"%g.solved,v.BEACONS[i],2.5,"Vai al braciere a %s • %d/3"%[side,g.solved],"F %s il braciere a %s"%["Spegni" if g.stage==4 else "Accendi",side],[KEY_E],"Attraversa il ponte e usa F solo al braciere indicato. Ordine corretto — "+", ".join(sequence)+". Se sbagli, ricomincia dal primo.")
	if g.phase==2:
		return step(g,"Il destino di Ivo",v.PORT,4,"Raggiungi Ivo vicino al ponte","F Ritorno • G Veglia",both,"Ritorno riporta Ivo al borgo e prolunga la protezione di Schiva. Veglia lo lascia al guado e riduce il recupero di Eco. Poi torna da Mira.")
	if not village.started:
		return step(g,"Valbruma",village.GATE,3,"Vai da Leda a sud del guado","F Parla con Leda",[KEY_E],"Supera il guado e cerca Leda all’ingresso di Valbruma.")
	if not village.choice:
		if village.found==7:
			return step(g,"Il pozzo dei nomi",village.WELL,3,"Vai al pozzo a sud","F Richiama gli abitanti • G Lasciali riposare",both,"Richiama aumenta Colpo di 5. Lascia riposare aggiunge 10 vita a ogni Eco. Poi aggira il pozzo verso sud.")
		var site = village.target(g)
		var place = village.NAMES[village.SITES.find(site)]
		var warning := " • Onda tra %.1f s"%village.tide if village.exposed(g) else ""
		return step(g,"Le memorie di Valbruma",site,3,"Raggiungi "+place+warning,"2 Usa Eco • "+place+warning,[KEY_K],"Usa Eco presso forno, scuola e mulino. I luoghi già ascoltati offrono riparo dall’onda. Dopo la terza voce vai al pozzo.")
	if not salt.complete:
		if salt.found==3:
			return step(g,"Passo del Sale",salt.ALTAR,4,"Accompagna le luci all’arco in fondo al passo","F Riunisci Nera ed Elio",[KEY_E],"Prosegui a sud dopo la seconda pietra. Sotto l’arco premi F e poi G per tornare al borgo.")
		var i := 1 if salt.found==1 else 0
		if here.z<salt.WALLS[i]:
			return step(g,"Passo del Sale",salt.target(g),4,"Segui il rombo verso il varco tra le luci","Passa tra le luci o usa Schiva",[KEY_L],"Aggira il pozzo da un lato. Attraversa la barriera tra le due luci mobili o usa Schiva. Poi cerca la pietra.")
		var name := "Nera" if i==0 else "Elio"
		return step(g,"Le due voci",salt.STONES[i],3,"Vai alla pietra di "+name,"2 Usa Eco alla pietra di "+name,[KEY_K],"Usa Eco prima alla pietra di Nera e poi a quella di Elio. Accompagna le due luci all’arco.")
	if not a.choice:
		return step(g,"Archivio delle campane",v.ABBEY,8,"Vai alla campana dell’abbazia a nord","F Entra nell’Archivio • G Oltre il Velo",[KEY_E],"Dal borgo vai a nord. Alla campana premi Entra. Il Coro al pozzo è facoltativo.")
	if g.land.road.guiding(g):
		return g.land.road.describe(g,self)
	if not g.feather:
		return step(g,"Il Vespro",here,0,"","L Diario • Invoca la Serafide del Vespro",[KEY_B],"Apri il Diario, pagina Sfide, e premi Invoca. La Serafide compare a sud della campana.")
	if not g.brina.bond:
		return g.brina.guide(g,self)
	return step(g,"Esplorazione libera",here,0,"","Archivio concluso • L Diario per le attività",[KEY_B],"Restano le attività facoltative. Al pozzo premi G per il Coro. Alla campana usa G per il Chiostro o F per riaffrontare i custodi.")

func framed(box: Rect2) -> bool:
	for b: Button in game.buttons.values():
		if b.modulate.a>0. and b.is_visible_in_tree() and box.has_point(b.get_global_rect().get_center()):
			return true
	return false

func follow(world,point: Vector3):
	game = world
	plain = game.skin.arranged==0
	escape = Vector2.ZERO
	if not game.party and game.encounter.danger and not game.panel:
		var local_exit := Combat.exit_vector(game).rotated(Vector3.UP,-game.yaw)
		escape = Vector2(local_exit.x,local_exit.z).normalized()
	highlights.clear()
	show_marker = false
	bearing = Vector2.ZERO
	if game.panel:
		hide()
		return
	show()
	for key in keys:
		var b: Button = game.buttons[key]
		if b.visible and not b.disabled:
			highlights.append(b.get_global_rect().grow(3))
	if not ready_here and game.jump<=0 and point.distance_to(game.hero.position)>.8:
		var spot := point+Vector3.UP*1.25
		if game.camera.is_position_in_frustum(spot):
			diamond = game.camera.unproject_position(spot)
			diamond.y = maxf(150,diamond.y-38)
			show_marker = diamond.x>155 and diamond.x<size.x-155 and diamond.y<size.y-42
		if not show_marker:
			var local: Vector3 = (point-game.hero.position).rotated(Vector3.UP,-game.yaw)
			bearing = Vector2(local.x,local.z).normalized()
			highlights.append(game.buttons[KEY_N].get_global_rect().grow(3))
	refresh()

# Nothing to point at: nothing to draw again.
func refresh():
	var frames := [] if game.skin.arranged==1 else highlights
	var now := [show_marker,escape!=Vector2.ZERO,bearing!=Vector2.ZERO,frames,plain]
	if show_marker or escape!=Vector2.ZERO or bearing!=Vector2.ZERO or now!=last:
		last = now.duplicate(true)
		queue_redraw()

func _process(dt):
	if visible:
		clock += dt
		if show_marker or escape!=Vector2.ZERO or bearing!=Vector2.ZERO:
			queue_redraw()

func _draw():
	if not game:
		return
	var gold := Color("ffda78")
	var ink := Color("241429")
	var sheet = game.ornaments
	for box in highlights:
		if game.skin.arranged==1:
			break
		if plain and not framed(box):
			continue
		draw_rect(box,ink,false,6)
		draw_rect(box,gold,false,3)
	if escape!=Vector2.ZERO:
		sheet.put(self,sheet.FLEE,size*Vector2(.5,.53)+escape*(94.+6.*sin(clock*9.)),escape.angle())
	elif bearing!=Vector2.ZERO:
		# Off-screen targets keep a camera-relative bearing outside the avatar.
		var origin := size*Vector2(.5,.53)+bearing*Vector2(size.x*.25,size.y*.29)
		for i in 2:
			sheet.put(self,sheet.TRAIL if i else sheet.LEAD,origin+bearing*(5*sin(clock*3)-i*15),bearing.angle())
	if show_marker:
		sheet.put(self,sheet.MARK,diamond+Vector2.DOWN*4*sin(clock*3))
