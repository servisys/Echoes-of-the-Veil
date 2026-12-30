extends RefCounted

# What each menu page holds. A page is a list of medallions: their symbols,
# states and what the card says and does. folio.gd draws them.
const Quests = preload("res://quests.gd")
const Folio = preload("res://folio.gd")
const Emblem = preload("res://emblem.gd")
const Bag = preload("res://satchel.gd")
const Gear = preload("res://relics.gd")
const Vocations = preload("res://vocations.gd")
const ORIGIN := ["human-male","leaf","pickaxe","cat","eye"]
const JOB := ["sword-cross","wizard-hat","domino-mask","tree","cross-celtic","skull"]
const JOB_TINT := ["b5532f","3f74c4","6f4a9c","4d8a3c","c79a3a","4f9a86"]
const CURSE := ["heart","bat","paw"]
const SECRET := ["shield","flare","waves","star-crescent","music-note","skull-crossbones"]
const HYBRID := ["coffin","fencing","knife","mushroom","ghost","water"]
const BRANCH := [["sword","axe-battle","fencing","skull","flare"],["circle-double","waves","timer-sand","sync","creation"],["heart-pulse","shield","flash","shield-sun","candle"]]
const BRANCH_TINT := ["b5532f","2f8fa8","4d8f55"]
const TRAIN := ["hammer","creation","heart-plus"]

# ------------------------------------------------------------------ pact

static func pact(g,main: Control):
	var p = g.path
	var editable: bool = g.stage==0 and not g.descent.level
	var altar: bool = g.stage>=3 and g.near(g.Valley.ABBEY) and not g.spirit and not g.descent.level
	var sides := HBoxContainer.new()
	sides.add_theme_constant_override("separation",18)
	main.add_child(sides)
	var figure := VBoxContainer.new()
	figure.add_theme_constant_override("separation",4)
	sides.add_child(figure)
	g.CharacterSheet.portrait(g,figure,Vector2(240,300))
	var name_ := Folio.words("%s • %s"%[g.who,p.title()] if g.who else p.title(),20,"f0d6a0")
	name_.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	figure.add_child(name_)
	var powers := HBoxContainer.new()
	powers.alignment = BoxContainer.ALIGNMENT_CENTER
	powers.add_theme_constant_override("separation",12)
	figure.add_child(powers)
	powers.add_child(Folio.amount("sword",str(p.damage(false,g.stage)),"f0a070",18))
	powers.add_child(Folio.amount("creation",str(p.damage(true,g.stage)+(8 if g.archive.choice==2 else 0)),"8fd0ff",18))
	var reach := Folio.amount("circle-double","%.1f m"%g.echo_radius(),"8fd0ff",18)
	reach.get_child(1).name = "EchoPower"
	powers.add_child(reach)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation",8)
	sides.add_child(rows)
	for spec in [["origin",p.ORIGINS,p.ROOTS,ORIGIN,editable,"human-male"],["job",p.CLASSES if p.vocation=="" else [],p.GIFTS,JOB,editable,"sword-cross"],["curse",p.CURSES,p.PRICES,CURSE,editable or altar,"water"]]:
		var list := []
		for i in spec[1].size():
			var mine: bool = p.get(spec[0])==i
			var entry := {"id":"%s%d"%[spec[0].capitalize(),i],"icon":spec[3][i],"title":spec[1][i],"line":spec[2][i],"on":mine,"locked":not mine and not spec[4]}
			entry.tint = JOB_TINT[i] if spec[0]=="job" else (["8a8f98","a5262e","a06a35"][i] if spec[0]=="curse" else "8c6a3c")
			if spec[0]!="curse":
				entry.more = g.arts.tell(spec[0]=="origin",i)
			if spec[0]=="curse" and i:
				entry.more = g.forms.GIFTS[i]
			if not mine:
				entry.act = g.pick.bind(spec[0],i)
				entry.off = not spec[4]
				entry.why = "Si cambia solo alla campana dell’abbazia, dopo la scelta." if spec[0]=="curse" else "Si sceglie prima di parlare a Mira."
			if spec[0]=="curse" and not p.known[i]:
				rite(g,entry,i)
			list.append(entry)
		if spec[0]=="job" and p.vocation:
			list = trades(g,editable)
		Folio.shelf(g,5,rows,spec[5],list,84. if list.size()<8 else 50.,24 if list.size()<8 else 8)
	var ready: bool = altar and g.discovered and p.renown>=3
	var need := "Incontra la Guida oltre il Velo, raggiungi 3 fama e torna alla campana."
	var ways := [{"id":"Hybrid","icon":HYBRID[p.job],"tint":"7a3f86","title":p.HYBRIDS[p.job],"line":p.ARTS[p.job],"on":p.hybrid,"locked":not p.hybrid and not (altar and p.taught),
		"verb":"Lascia" if p.hybrid else "Scegli","off":not altar,"why":"Si cambia alla campana dell’abbazia.","act":func():
			p.hybrid = not p.hybrid
			p.secret = false
			p.align()
			g.save()
			g.menu(true)}]
	if not p.taught:
		master(g,ways[0])
	var open: bool = p.verses==4
	ways.append({"id":"Secret","icon":SECRET[p.job] if open else "help-circle","tint":"2f8f9c","title":p.SECRETS[p.job] if open else "Via segreta","line":p.COSTS[p.job] if open else "Dorme nel Chiostro sommerso, oltre il Velo.","on":p.secret,"locked":not p.secret and not (open and ready),
		"verb":"Lascia" if p.secret else "Scegli","off":not (open and ready),"why":need if open else "","act":func():
			p.secret = not p.secret
			p.hybrid = false
			p.align()
			g.save()
			g.menu(true)})
	for branch in [2,3]:
		var art: PackedStringArray = p.MASTERIES[p.job][branch-2].split(" • ")
		var chosen: bool = p.mastery==branch
		ways.append({"id":"Mastery%d"%branch,"icon":"white-balance-sunny" if branch==2 else "shield","tint":"c78a2a","title":art[0] if p.mastery else "Maestria del sole","line":art[1] if p.mastery else "Si apre vincendo la Meridiana nera.","on":chosen,"locked":not p.mastery,
			"verb":"Lascia" if chosen else "Scegli","off":not p.mastery or not g.satchel.safe(g) or g.descent.level>0,"why":"Prima allontanati dai nemici." if p.mastery else "","act":g.specialize.bind(branch)})
	Folio.shelf(g,5,rows,"star-four-points",ways,84.,24)
	Folio.footer(g,5,main,"Class_"+p.vocation if p.vocation else "Job%d"%p.job)

# The class: all of them before the story begins, then only its own.
static func trades(g,editable: bool) -> Array:
	var list := []
	for id in (Vocations.ALL.keys() if editable else [g.path.vocation]):
		var page := Vocations.page(id)
		var mine: bool = g.path.vocation==id
		var entry := {"id":"Class_"+id,"icon":page.icon,"tint":Color(page.tint).darkened(.25).to_html(false),"title":"%s • %s"%[page.name," • ".join(page.roles)],"line":page.line,"more":page["trait"].name+": "+page["trait"].text,"on":mine}
		entry.verb = "Apri" if mine else "Scegli"
		entry.act = g.CharacterSheet.open.bind(g,10) if mine else g.pick.bind("vocation",id)
		list.append(entry)
	return list

# The hybrid path is taught on the island of the Six.
static func master(g,entry: Dictionary):
	var isle = g.isle
	entry.line = "Il cammino di %s, sepolto su un’isola del lago."%isle.NAMES[g.path.job]
	entry.more = g.path.ARTS[g.path.job]
	entry.locked = not isle.tracked
	entry.verb = "Non seguire" if isle.tracked else "Cerca"
	entry.act = isle.track.bind(g)
	entry.off = not isle.open(g) or g.spirit or isle.within(g.hero.position)
	entry.badge = "!" if isle.tracked else ""
	entry.why = "Prima scegli la sorte della campana." if g.stage<3 else ("Servono 3 fama." if not isle.open(g) else "Sei già sull’isola.")

# A curse is earned with its rite. Until then its medallion leads there.
static func rite(g,entry: Dictionary,i: int):
	var tracked: bool = g.bane.want==i
	entry.line = ("Rito in corso. "+g.words(g.quest.instruction) if g.bane.guiding(g) else "Rito in corso, messo da parte.") if tracked else ["","Una contessa dorme vicino all’abbazia. Ha sete.","Un lupo antico gira intorno all’abbazia."][i]
	entry.verb = "Abbandona" if tracked and g.bane.guiding(g) else ("Segui" if tracked else "Cerca")
	entry.act = g.bane.track.bind(g,i)
	entry.locked = not tracked
	entry.off = not tracked and not g.bane.can_start(g)
	entry.badge = "!" if tracked else ""
	entry.why = "Il rito si apre dopo la scelta alla campana dell’abbazia." if g.stage<3 else "Prima sconfiggi o lascia i nemici."

# --------------------------------------------------------------- talents

static func talents(g,main: Control):
	var p = g.path
	var safe: bool = not g.descent.level and g.satchel.safe(g)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation",14)
	main.add_child(top)
	var lv: int = p.level()
	top.add_child(Folio.amount("crown",str(lv),"ffcf70",24))
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.custom_minimum_size.y = 14
	var top_level: bool = lv==p.THRESHOLDS.size()
	bar.value = 100. if top_level else 100.*(p.xp()-p.THRESHOLDS[lv-1])/(p.THRESHOLDS[lv]-p.THRESHOLDS[lv-1])
	var groove = g.style("08070a")
	groove.border_color = Color("6a5030")
	groove.set_content_margin_all(0)
	bar.add_theme_stylebox_override("background",groove)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("b98a35")
	fill.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("fill",fill)
	top.add_child(bar)
	top.add_child(Folio.amount("star-four-points",str(p.available()),"ffe9a8" if p.available() else "7d766d",24))
	top.add_child(Folio.medal(g,3,{"id":"Refund","icon":"undo-variant","title":"Riassegna","line":"Restituisce tutti i punti, gratis.","verb":"Riassegna",
		"act":g.CharacterSheet.invest.bind(g,-1,0),"off":not safe or (p.available()==lv-1 and p.ranks==[0,0,0]),"why":"" if safe else "Torna in valle e allontanati dai nemici."},46.))
	var at: int = g.CharacterSheet.Calls.leaves(g,main,3,["Talenti","Allenamento"])
	var side := 92.
	if at>=0:
		# Three rows with their names fit between the tabs and the edge.
		side = clampf((Folio.Glass.room(g).size.y-215.)/3.-30.*Emblem.big,64.,110.)
		main.add_theme_constant_override("separation",10)
	var tree := HBoxContainer.new()
	tree.alignment = BoxContainer.ALIGNMENT_CENTER
	tree.add_theme_constant_override("separation",64 if at<0 else 40)
	main.add_child(tree)
	# Each branch is a row, read from left to right.
	var rows := GridContainer.new()
	rows.columns = p.NODES[0].size()*2-1
	rows.add_theme_constant_override("h_separation",4)
	rows.add_theme_constant_override("v_separation",18 if at<0 else 6)
	rows.visible = at<1
	tree.add_child(rows)
	for i in (3 if at<1 else 0):
		for tier in p.NODES[i].size():
			var known: bool = p.branches[i]>tier
			var next: bool = p.branches[i]==tier
			if tier:
				link(rows,Color(BRANCH_TINT[i]).lightened(.35) if known else Color("3b332c"),side)
			var art: PackedStringArray = p.NODES[i][tier].split("\n")
			var entry := {"id":"Node%d%d"%[i,tier],"icon":BRANCH[i][tier],"tint":BRANCH_TINT[i],"title":"%s   •   %s"%[art[0],p.BRANCHES[i]],"line":art[1],"on":known,"locked":not known and not next}
			if not known:
				entry.verb = "Impara"
				entry.act = g.CharacterSheet.invest.bind(g,i,tier)
				entry.off = not safe or not p.available() or not next
				entry.why = "Prima impara il talento che viene prima." if not next else ("Torna in valle e allontanati dai nemici." if not safe else "Serve un punto: arriva con il prossimo livello.")
			if at==0:
				Folio.named([entry])
				entry.caption = entry.caption.replace("\n"," ")
			var coin: Control = Folio.medal(g,3,entry,side)
			coin.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			rows.add_child(coin)
	var bar_ := ColorRect.new()
	bar_.color = Color("4a3a26")
	bar_.custom_minimum_size.x = 1
	tree.add_child(bar_)
	bar_.visible = at<0
	var drill: BoxContainer = VBoxContainer.new() if at<0 else HBoxContainer.new()
	drill.add_theme_constant_override("separation",18 if at<0 else 30)
	tree.add_child(drill)
	for i in (3 if at!=0 else 0):
		var art: PackedStringArray = p.TALENTS[i].split("   ")
		var full: bool = p.ranks[i]>=3
		var exercise := {"id":"Train%d"%i,"icon":TRAIN[i],"tint":"96702f","title":art[0]+"   •   Allenamento %d/3"%p.ranks[i],"line":art[1]+" per ogni grado","more":"Punti: %d   •   uno ogni 3 fama"%p.points(),"on":full,"pips":[p.ranks[i],3],
			"verb":"Allena","act":g.spend.bind(i),"off":full or p.points()<=0 or not safe,"why":"Grado massimo." if full else ("Torna in valle e allontanati dai nemici." if not safe else "Nessun punto da spendere.")}
		drill.add_child(Folio.medal(g,3,exercise if at<0 else Folio.named([exercise])[0],92. if at<0 else 84.*Emblem.big))
	var first := "Node00"
	for i in 3:
		if p.branches[i]<p.NODES[i].size():
			first = "Node%d%d"%[i,p.branches[i]]
			break
	Folio.footer(g,3,main,first if at<1 else "Train0")

# Between two medallions, at the height of their middle.
static func link(rows: Control,color: Color,side: float):
	var line := ColorRect.new()
	line.color = color
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(22,side)
	line.position = Vector2(0,side/2.-2.)
	line.size = Vector2(22,5)
	gap.add_child(line)
	rows.add_child(gap)

# --------------------------------------------------------------- journal

static func bare(value: String) -> String:
	return value.get_slice("   •   ",1) if "   •   " in value.get_slice("\n",0) else value

static func journal(g,main: Control):
	var q = g.quest
	var now: String = g.words(g.objective())
	var phone: bool = g.panel.find_child("Halves",true,false)!=null
	var at: int = g.CharacterSheet.Calls.leaves(g,main,6,["Missioni","Luoghi","Sfide"] if not g.descent.level else ["Missioni"],not phone)
	if g.descent.level:
		at = 0
	if at>0 and not phone:
		var space := Control.new()
		space.custom_minimum_size.y = 10
		main.add_child(space)
		Folio.row(g,6,main,Folio.named(places(g) if at==1 else trials(g)),88.,22)
		Folio.footer(g,6,main)
		return
	if at>0:
		Folio.row(g,6,main,Folio.named(places(g) if at==1 else trials(g)),70.*Emblem.big,14)
		Folio.footer(g,6,main)
		return
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation",16)
	main.add_child(top)
	top.add_child(Folio.medal(g,6,{"id":"Quest","icon":"script-text","tint":"a8752f","title":q.chapter if not g.descent.level else g.descent.NAMES[g.descent.level-1],"line":q.detail,"caption":"Compito" if phone else "","on":false},72.))
	var step := VBoxContainer.new()
	step.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	step.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	step.add_theme_constant_override("separation",0)
	top.add_child(step)
	step.add_child(Folio.words(q.chapter,17,"a8967a"))
	var help := Folio.words(now,24,"ffdc96")
	help.name = "CurrentQuest"
	step.add_child(help)
	var here: bool = g.archive.inside(g)
	if g.descent.level:
		top.add_child(Folio.medal(g,6,{"id":"LeaveDescent","icon":"door-open","tint":"8a3a2c","title":"Torna in valle","line":"Abbandoni questa sala. Dovrai rifarla dall’inizio.","verb":"Esci","act":g.descent.leave.bind(g)},84.))
	elif here:
		top.add_child(Folio.medal(g,6,{"id":"LeaveArchive","icon":"door-open","tint":"8a3a2c","title":"Esci dall’Archivio","line":"Le voci già accordate restano.","verb":"Esci","act":func():
			g.close()
			g.archive.leave(g)
			g.refresh()
			g.save()
			g.view()},84.))
	if not q.ready_here:
		var orient := Emblem.new()
		orient.name = "QuestOrient"
		orient.symbol = "compass-rose"
		orient.tint = Color("2f8f86")
		orient.side = 72.
		if phone:
			orient.caption = "Orienta"
		orient.tooltip_text = "Orienta la visuale verso la meta"
		orient.pressed.connect(func():
			g.close()
			g.action(KEY_N)
			g.view())
		top.add_child(orient)
	var hand := Quests.list(g) if not g.descent.level else []
	# The story alone is already written above.
	if hand.size()>1 or hand.size()==1 and not hand[0].followed:
		Folio.heading(main,"MISSIONI IN CORSO   •   %d"%hand.size()).name = "InHand"
		var rows := GridContainer.new()
		rows.name = "Quests"
		rows.columns = 1 if phone else 2
		rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rows.add_theme_constant_override("h_separation",8)
		rows.add_theme_constant_override("v_separation",6)
		if phone:
			main.add_child(rows)
		else:
			var scroll := ScrollContainer.new()
			scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
			scroll.size_flags_stretch_ratio = 40.
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			main.add_child(scroll)
			scroll.add_child(rows)
		for entry in hand:
			Folio.line(g,6,rows,entry)
	Folio.footer(g,6,main,"Quest")

static func places(g) -> Array:
	var ridge = g.land.ridge
	var road = g.land.road
	var town = road.town
	var court = road.court
	var tower = road.tower
	var v = g.village
	var story: String = v.journal(g)
	var list := [
		{"id":"TrackRidge","icon":"lighthouse-on","tint":"3d6fa0","title":"Osservatorio","line":ridge.journal(),"on":ridge.choice!=0},
		{"id":"Valbruma","icon":"water-well","tint":"3a7f86","title":"Valbruma","line":v.objective(g) if v.choice else "Il registro dei sommersi","more":story.substr(story.find("\n")+1),"on":v.choice!=0,"locked":not v.started,"pips":[count(v.heard if v.choice else v.found),3]},
		{"id":"Passo","icon":"waves","tint":"5a8fb0","title":"Passo del sale","line":bare(g.salt.journal(g)),"on":g.salt.complete,"locked":not v.choice,"pips":[2 if g.salt.complete else count(g.salt.found),2]},
		{"id":"Archivio","icon":"bell","tint":"b08a3a","title":"Archivio delle campane","line":bare(g.archive.journal()),"on":g.archive.choice!=0,"locked":not g.salt.complete,"pips":[3 if g.archive.choice else mini(3,g.archive.notes),3]},
		{"id":"Strada","icon":"grave-stone","tint":"6f7f95","title":"Strada delle lapidi","line":bare(road.journal().get_slice("\n",0)),"on":road.knocked,"locked":not g.archive.choice,"badge":"" if road.knocked or not g.archive.choice else "%d/%d"%[road.names,road.NEED]},
		{"id":"Senzavolto","icon":"drama-masks","tint":"8a5fa0","title":"Senzavolto","line":"Nomi restituiti %d/3"%town.given(),"more":town.journal().replace(court.journal(),"").substr((town.journal()+"\n").find("\n")+1).strip_edges(),"on":town.thanked,"locked":not road.knocked,"pips":[town.given(),3]},
		{"id":"Corte","icon":"castle","tint":"8c4a3a","title":"Corte della Cittadella","line":bare(court.journal().get_slice("\n",0)),"on":court.seen,"locked":not town.thanked},
		{"id":"Torre","icon":"crown","tint":"c79a3a","title":"La prima campana","line":bare(tower.journal()),"on":tower.ending!=0,"locked":not court.seen},
		{"id":"Isola","icon":"grave-stone","tint":"3f7f8c","title":"L’isola dei Sei","line":g.isle.journal(g),"on":g.isle.step==g.isle.DONE,"locked":not g.isle.open(g)},
		{"id":"Mare","icon":"waves","tint":"7f98a4","title":"Il mare senza acqua","line":g.sea.journal(g),"on":g.sea.step==g.sea.DONE,"locked":not g.sea.open(g),"pips":[g.sea.count(),3]}]
	for entry in list:
		if entry.get("locked",false):
			veil(entry)
		elif entry.on:
			entry.pips = [0,0]
	if not ridge.choice and not g.spirit and not g.archive.inside(g):
		var tracked: bool = ridge.tracked or (g.land.Ridge.upon(g.hero.position) and not ridge.leaving)
		list[0].verb = "Non seguire" if tracked else "Segui"
		list[0].act = g.track_ridge
	if g.isle.open(g) and g.isle.step<g.isle.DONE and not g.spirit and not g.archive.inside(g) and not g.isle.within(g.hero.position):
		list[-2].verb = "Non seguire" if g.isle.tracked else "Segui"
		list[-2].act = g.isle.track.bind(g)
	if g.sea.open(g) and g.sea.step<g.sea.DONE and not g.spirit and not g.archive.inside(g) and not g.sea.within(g.hero.position):
		# It can wait behind something else: then the touch brings it forward.
		var leads := Quests.now(g)=="SeaQuest"
		list[-1].verb = "Non seguire" if leads else "Segui"
		list[-1].act = Quests.rest.bind(g) if leads else Quests.follow.bind(g,"SeaQuest")
	for realm in g.land.realms:
		list += realm.entries(g)
	for entry in list:
		if entry.id in ["Alba","Nevi","Palude"] and entry.get("locked",false):
			veil(entry)
	return [g.viva.journal(g)]+g.lands.entries(g)+list if g.lands.scene else list

static func count(bits: int) -> int:
	return (bits&1)+((bits>>1)&1)+((bits>>2)&1)

# A place still unknown keeps its symbol but not its story.
static func veil(entry: Dictionary):
	entry.title = "Non ancora scoperto"
	entry.line = "Segui la storia principale."
	entry.more = ""
	entry.badge = ""
	entry.pips = [0,0]

static func trials(g) -> Array:
	var d = g.descent
	var inside: bool = g.archive.inside(g)
	var calm: bool = g.satchel.safe(g) and g.chorus.remaining<=0 and not g.spirit and not inside and not g.raid.on()
	var list := []
	for i in 3:
		var shut: bool = d.completed<i
		list.append({"id":"Descent%d"%(i+1),"icon":["skull-crossbones","coffin","white-balance-sunny"][i],"tint":["8a4a2c","a02a34","b8862a"][i],"title":d.NAMES[i],"line":"Discesa %d. In fondo c’è un amuleto."%(i+1) if not shut else "Prima supera la sala precedente.","on":d.completed>i,"locked":shut,
			"verb":"Scendi","act":d.enter.bind(g,i+1),"off":shut or not calm,"why":"" if shut else "Prima lascia lo scontro e termina il Coro."})
	list.append({"id":"Urns","icon":"candle","tint":"a86a2c","title":"Via delle urne","line":"Una benedizione per il Trono del Sangue.","locked":d.completed<1,"verb":"Scendi","act":d.enter.bind(g,d.TRAIL),"off":d.completed<1 or not calm,"why":"Prima supera l’Ossario." if d.completed<1 else "Prima lascia lo scontro e termina il Coro."})
	var fighting: bool = g.foes.has(g.Collector.KEY)
	var third: bool = g.foes.has(g.Vesper.KEY)
	var debt := {"id":"Collector","icon":"hand-coin","tint":"9c3b2f","title":"Esattore dei Nomi","line":"Sfida a Valbruma." if not g.lantern else "Lanterna dei nomi: Eco a segno riduce di 0,5 s la ricarica di Schiva.","on":g.lantern,"locked":not g.village.choice}
	if not g.lantern and g.village.choice and not g.spirit and not inside:
		debt.verb = "Lascia" if fighting else "Sfida"
		debt.act = g.toggle_collector
		debt.off = third or (not fighting and g.chorus.remaining>0)
		debt.why = "Una sfida alla volta."
		if fighting:
			debt.more = "Se lasci, recupera tutta la vita."
	list.append(debt)
	var dusk := {"id":"Vesper","icon":"feather","tint":"8f5fb5","title":"Serafide del Vespro","line":"Scende a sud della campana." if not g.feather else "Piuma del vespro: ogni schivata perfetta restituisce 8 vita.","on":g.feather,"locked":not g.archive.choice}
	if g.archive.choice and not g.feather and not g.spirit:
		dusk.verb = "Invoca"
		dusk.act = g.call_vesper
		dusk.off = third or fighting
		dusk.why = "Una sfida alla volta."
	list.append(dusk)
	list.append({"id":"Coro","icon":"music-note","tint":"3f8a7a","title":"Coro di Valbruma","line":"G al pozzo, poi Eco al mulino, alla scuola e al forno.","locked":not g.salt.complete})
	list.append({"id":"Chiostro","icon":"star-crescent","tint":"3c6fb0","title":"Chiostro sommerso","line":g.path.SECRETS[g.path.job]+" è tua: scegli la via nel Patto." if g.path.verses==4 else "G alla campana, poi cerca la Guida e il sigillo lunare.","on":g.path.verses==4,"locked":g.stage<3,"pips":[mini(3,g.path.verses),3]})
	var gift: PackedStringArray = g.brina.GIFTS[g.brina.bond].split(" • ")
	list.append({"id":"Brina","icon":"paw","tint":"4f9fb8","title":"Brina","line":gift[1] if g.brina.bond else "Segui le orme turchesi nella neve.","on":g.brina.bond!=0,"locked":g.brina.step==0 and not g.brina.bond})
	var raid := {"id":"Raid","icon":"anvil","tint":"c2662a","title":"Raid • La Fonderia","line":g.raid.journal(),"on":g.raid.wins>0,"locked":not g.raid.open(g)}
	if g.raid.open(g) and not g.raid.on() and not g.spirit and not inside:
		raid.verb = "Non seguire" if g.raid.tracked else "Segui"
		raid.act = g.raid.track.bind(g)
		raid.badge = "!" if g.raid.tracked else ""
	list.append(raid)
	for entry in list.slice(4):
		if entry.locked:
			veil(entry)
	return list

# ------------------------------------------------------------- merchants

# Everything on sale, seen from anywhere. The walk to the counter is one touch.
static func market(g,main: Control):
	var bag = g.satchel
	var town = g.land.road.town
	var at: int = bag.nearby(g)
	var guide: bool = bag.can_guide(g)
	var side := 100.
	var ground: Control = main
	for i in 2:
		var there := at==i
		var follow := {"verb":"Entra" if there else ("Annulla" if bag.destination==i else "Mostra la via"),"act":g.CharacterSheet.open.bind(g,2,i) if there else bag.track.bind(g,i),"off":not there and not guide,"why":"Torna in valle e allontanati dai nemici."}
		var gap: float = g.hero.position.distance_to(Bag.SITES[i])
		var shop := {"id":"Trader%d"%i,"icon":["anvil","mortar-pestle"][i],"tint":["9a4f2c","3f8a52"][i],"title":Bag.NAMES[i],"line":"Sei davanti al banco: entra per comprare e vendere." if there else "Raggiungi il banco per comprare e vendere.","more":"Compra anche i tuoi oggetti.","caption":["Rugo","Ada"][i]+"  %.0f m"%gap}
		shop.merge(follow)
		var list := [shop]
		for id in Bag.OFFERS[i]:
			var item = Bag.STOCK[id]
			var sold: bool = id>0 and bag.owned[id]
			var ware := {"id":"See%d"%id,"item":11 if id==0 else id,"tint":"5c4a34","title":item[0],"line":"+35 vita, anche in battaglia" if id==0 else item[1],"more":"Già tuo." if sold else "%d corone, da %s."%[item[2],["Rugo","Ada"][i]],"on":sold,"price":item[2],"caption":brief(item[0])}
			if not sold:
				ware.merge(follow)
			list.append(ware)
		for id in Bag.WARES[i]:
			var ware := find_ware(g,"SeeFind%d"%id,id)
			ware.more = "Già tuo." if ware.on else "%d corone, da %s."%[ware.price,["Rugo","Ada"][i]]
			if not ware.on:
				ware.merge(follow)
			list.append(ware)
		var done: bool = bag.delivered & (1<<i)
		var errand := {"id":"Errand%d"%i,"icon":["bone","creation"][i],"tint":"8a7a5a","title":Bag.JOBS[i][3],"line":bag.commission(g,i),"on":done,"badge":"!" if bag.has_trophy(g,i) else "","caption":"Richiesta"}
		if not done:
			errand.merge(follow)
		list.append(errand)
		if i==1:
			var ready: bool = bag.safe(g) and at>=0 and bag.delivered==3 and bag.fragments>=3
			var ring := {"id":"Forge","icon":"ring","tint":"b08a3a","title":"Patto delle botteghe","line":"Anello: Colpo +3 ed Eco +6","on":bag.forged,"locked":not bag.forged and bag.delivered!=3,"pips":[3 if bag.forged else mini(3,bag.fragments),3],"caption":"Anello"}
			if not bag.forged:
				ring.verb = "Forgia"
				ring.off = not ready
				ring.why = "Servono i due trofei, 3 pezzi d’argento e un banco vicino."
				ring.act = func():
					if bag.forge(g):
						g.CharacterSheet.open(g,2)
			list.append(ring)
		if i==1 and town.met:
			# The ragman shares the row of Ada, so that the card stays on the screen.
			ground = HBoxContainer.new()
			ground.add_theme_constant_override("separation",24)
			main.add_child(ground)
		var part := VBoxContainer.new()
		part.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ground.add_child(part)
		Folio.heading(part,Bag.NAMES[i]+", sulla strada per il ponte")
		Folio.shelf(g,2,part,["anvil","mortar-pestle"][i],list,88. if ground!=main else side,14 if ground!=main else 20)
	if town.met:
		town.fill(g)
		var list := []
		for slot in 3:
			var id: int = town.wares[slot]
			var find: Array = g.loot.FINDS[id]
			var facts: Dictionary = g.loot.amounts(id)
			list.append({"id":"Rag%d"%slot,"item":100+id,"title":find[0]+"   •   "+g.loot.GRADES[find[2]],"line":"   ".join(facts.keys().map(func(k): return "%s +%d"%[g.CharacterSheet.Wardrobe.NAMES[k],facts[k]])),"more":"%d corone, dal rigattiere nella piazza di Senzavolto."%town.price(id),"price":town.price(id),"tint":g.CharacterSheet.QUALITY_COLOR[find[2]],"caption":brief(find[0])})
		var part := VBoxContainer.new()
		part.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ground.add_child(part)
		part.size_flags_stretch_ratio = .52
		Folio.heading(part,"Il rigattiere, a Senzavolto")
		Folio.shelf(g,2,part,"sack",list,88.,14)
	Folio.footer(g,2,main,"Trader%d"%maxi(0,at))

# A find on a counter of the village.
static func find_ware(g,name_: String,id: int) -> Dictionary:
	var find: Array = g.loot.FINDS[id]
	var facts: Dictionary = find[3]
	return {"id":name_,"item":100+id,"tint":g.CharacterSheet.QUALITY_COLOR[find[2]],"title":find[0]+"   •   "+g.loot.GRADES[find[2]],"line":"   ".join(facts.keys().map(func(k): return "%s +%d"%[g.CharacterSheet.Wardrobe.NAMES[k],facts[k]])),"on":g.loot.owned[id]>0,"price":Bag.COST[find[2]],"caption":brief(find[0])}

# The first word is enough under a picture.
static func brief(title: String) -> String:
	return title.get_slice(" ",0)

# What the hero can sell here, with the price under each name. The things in
# use stand last and say why they stay.
static func belongings(g,merchant: int) -> Array:
	var bag = g.satchel
	var safe: bool = bag.safe(g)
	var free := []
	var used := []
	var ids := range(Bag.STOCK.size())+[Bag.SHARD]
	var finds: Array = range(g.loot.FINDS.size())
	# The plainest things first: they are the ones to get rid of.
	finds.sort_custom(func(a,b): return [g.loot.FINDS[a][2],a]<[g.loot.FINDS[b][2],b])
	for id in ids+finds.map(func(i): return Bag.FIND+i):
		var price: int = bag.worth(g,id)
		if price==0:
			continue
		var worn: bool = bag.using(g,id)
		var entry := {"id":"TradeItem%d"%id,"stock":id,"item":11 if id==0 else id,"tint":"3f4a52","line":"Vale %d corone"%price,"price":price,"on":worn,"verb":"Vendi","off":bag.offer(g,merchant,id)==0,
			"why":"In uso: prima riponi questo oggetto nello Zaino." if worn else ("Prima allontanati dai nemici." if not safe else "La tua borsa di corone è piena.")}
		if id==Bag.SHARD:
			entry.merge({"id":"TradeSilver","icon":"diamond-stone","item":-1,"tint":"8296a8","title":"Frammento d’argento","caption":"Argento","line":"Vale 3 corone. Ne servono 3 per l’anello delle botteghe.","badge":"×%d"%bag.fragments},true)
		elif id>=Bag.FIND:
			var find: Array = g.loot.FINDS[id-Bag.FIND]
			var copies: int = g.loot.owned[id-Bag.FIND]
			entry.merge({"tint":g.CharacterSheet.QUALITY_COLOR[find[2]],"title":find[0]+"   •   "+g.loot.GRADES[find[2]],"caption":find[0],"line":g.loot.describe(id-Bag.FIND),"more":"Vale %d corone."%price+(" Vendi anche la tempra +%d."%(copies-1) if copies>1 else ""),"badge":"+%d"%(copies-1) if copies>1 else ""},true)
			# One more touch before something hard to find again goes away.
			entry.dear = find[2]>=2 or copies>1
		else:
			entry.merge({"title":Bag.STOCK[id][0],"caption":["Tonico","Lama","Bastone","Stivali"][id],"badge":"×%d"%bag.tonics if id==0 else ""})
		(used if worn else free).append(entry)
	return Folio.named(free+used)

# Sells a thing of the counter. It looks at the medallions on the page: an
# entry that held its own list would never leave the memory.
static func part_with(id: int,g,page: int,merchant: int,again: Callable):
	var bag = g.satchel
	var medals: Array = g.panel.find_child("Belongings",true,false).find_children("*","Button",true,false)
	var mine := medals.map(func(b): return b.get_meta("entry"))
	var here := mine.find_custom(func(e): return e.stock==id)
	if here<0 or mine[here].off:
		return
	var entry: Dictionary = mine[here]
	if entry.get("dear",false) and not entry.has("asked"):
		entry.asked = true
		entry.verb = "Sì, vendi"
		entry.more = "Vuoi davvero vendere per %d corone? Non si torna indietro."%entry.price
		Folio.show(g,page,medals[here])
		return
	if bag.sell(g,merchant,id):
		g.Foley.play(g.land,"coins",-6.,1.)
		if bag.worth(g,id)==0:
			# The next thing to sell is already chosen.
			var after := mine.slice(here+1).filter(func(e): return not e.off)
			var rest: Array = after if after else mine.slice(0,here).filter(func(e): return not e.off)
			if rest:
				Folio.picked[page] = rest[0 if after else -1].id
		again.call()

# The lower half of every shop: the hero's things and the open hand.
static func counter(g,page: int,main: Control,merchant: int,again: Callable):
	var bag = g.satchel
	var mine := belongings(g,merchant)
	# When the phone turns or the window changes, stay at this counter.
	for child in g.panel.get_children():
		if child is Folio.Glass:
			child.again = again
	var sell: Callable = part_with.bind(g,page,merchant,again)
	for entry in mine:
		entry.act = sell.bind(entry.stock)
	Folio.heading(main,"I tuoi oggetti   •   Tocca un oggetto, poi Vendi" if mine else "I tuoi oggetti   •   Non hai niente da vendere")
	var line := HBoxContainer.new()
	line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# The empty space above the card belongs to the bag.
	line.size_flags_stretch_ratio = 40.
	line.add_theme_constant_override("separation",14)
	main.add_child(line)
	var scroll := ScrollContainer.new()
	scroll.name = "Belongings"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 14
	line.add_child(scroll)
	var row := Folio.shelf(g,page,scroll,"sack",mine,72.,20)
	row.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Things can also be dragged onto the open hand.
	var target := Emblem.new()
	target.name = "SellTarget"
	target.symbol = "hand-coin"
	target.tint = Color("2f7a5c")
	target.side = 92.
	target.caption = "Vendi"
	target.tooltip_text = "Trascina qui per vendere"
	target.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(target)
	target.pressed.connect(func():
		var chosen = g.panel.find_child(Folio.picked.get(page,""),true,false)
		if chosen and chosen.get_meta("entry").has("stock"):
			sell.call(chosen.get_meta("entry").stock))
	target.set_drag_forwarding(Callable(),func(_at,data): return data is Dictionary and data.get("vendor")==merchant and bag.offer(g,merchant,data.get("stock"))>0,func(_at,data): sell.call(data.stock))
	for b in row.get_children():
		var id: int = b.get_meta("entry").stock
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		if b.name==Folio.picked.get(page,""):
			g.get_tree().process_frame.connect(scroll.ensure_control_visible.bind(b),CONNECT_ONE_SHOT)
		# A finger that moves scrolls the bag; only a mouse carries things.
		if g.skin.touch:
			continue
		b.set_drag_forwarding(func(_at):
			if bag.offer(g,merchant,id)<=0:
				return null
			var ghost := Emblem.new()
			ghost.symbol = b.symbol
			ghost.item = b.item
			ghost.tint = b.tint
			ghost.side = 90.
			ghost.position = Vector2(-45,-45)
			var holder := Control.new()
			holder.add_child(ghost)
			target.lit = true
			target.queue_redraw()
			holder.tree_exiting.connect(func():
				if is_instance_valid(target):
					target.lit = false
					target.queue_redraw())
			b.set_drag_preview(holder)
			return {"vendor":merchant,"stock":id},Callable(),Callable())

static func shop(g,main: Control,merchant: int):
	var bag = g.satchel
	var page := 20+merchant
	if bag.destination==merchant:
		bag.destination = -1
	var again: Callable = g.CharacterSheet.open.bind(g,2,merchant)
	var safe: bool = bag.safe(g)
	var goods := []
	for i in Bag.OFFERS[merchant]:
		var item = Bag.STOCK[i]
		var sold: bool = bag.tonics>=9 if i==0 else bag.owned[i]
		var entry := {"id":"Buy%d"%i,"item":11 if i==0 else i,"tint":"5c4a34","title":item[0],"line":"+35 vita, anche in battaglia" if i==0 else item[1],"on":sold,"price":item[2],"caption":brief(item[0])}
		if not sold:
			entry.verb = "Compra"
			entry.off = bag.coins<item[2] or not safe
			entry.why = "Prima allontanati dai nemici." if not safe else "Non hai abbastanza corone."
			entry.act = func():
				if bag.buy(g,merchant,i):
					g.Foley.play(g.land,"coins",-6.,1.)
				again.call()
		goods.append(entry)
	for id in Bag.WARES[merchant]:
		var entry := find_ware(g,"BuyFind%d"%id,id)
		if not entry.on:
			entry.verb = "Compra"
			entry.off = bag.coins<entry.price or not safe
			entry.why = "Prima allontanati dai nemici." if not safe else "Non hai abbastanza corone."
			entry.act = func():
				if bag.acquire(g,merchant,id):
					g.Foley.play(g.land,"coins",-6.,1.)
				again.call()
		goods.append(entry)
	if bag.has_trophy(g,merchant):
		var full: bool = bag.coins+Bag.PURSE>9999
		goods.append({"id":"DeliverTrophy","icon":["bone","creation"][merchant],"tint":"a8752f","title":Bag.JOBS[merchant][0],"line":"+%d corone e +1 fama"%Bag.PURSE,"badge":"!","caption":"Richiesta","verb":"Consegna","off":full or not safe,"why":"Spendi prima alcune corone." if full else "Prima allontanati dai nemici.","act":func():
			if bag.deliver(g,merchant):
				g.Foley.play(g.land,"coins",-6.,1.)
				again.call()
				g.say(["Rugo • Con questo corno rifarò il manico del martello.","Ada • Ora posso preparare la cura per il borgo."][merchant])})
	else:
		goods.append({"id":"Errand%d"%merchant,"icon":["bone","creation"][merchant],"tint":"8a7a5a","title":Bag.JOBS[merchant][3],"line":bag.commission(g,merchant),"caption":"Richiesta","on":bool(bag.delivered & (1<<merchant))})
	Folio.heading(main,"%s vende   •   Tocca un oggetto, poi Compra"%["Rugo","Ada"][merchant])
	Folio.shelf(g,page,main,["anvil","mortar-pestle"][merchant],goods,92.,28)
	counter(g,page,main,merchant,again)
	var first := "Buy%d"%Bag.OFFERS[merchant][0]
	for entry in goods:
		if entry.id.begins_with("Buy") and entry.get("act") and not entry.off:
			first = entry.id
			break
	Folio.footer(g,page,main,first)

# The ragman of Senzavolto. Wares: [name, item, line, price, act, badge, tint].
static func ragman(g,wares: Array):
	var main := Folio.shell(g,2)
	var list := []
	for i in wares.size():
		var w: Array = wares[i]
		list.append({"id":"Ware%d"%i,"item":w[1],"title":w[0],"line":w[2],"price":w[3],"badge":w[5],"caption":brief(w[0]),"tint":w[6],"verb":"Compra","act":w[4],"off":g.satchel.coins<w[3],"why":"Non hai abbastanza corone."})
	Folio.heading(main,"Il rigattiere vende   •   Tocca un oggetto, poi Compra")
	Folio.shelf(g,22,main,"sack",list,92.,44)
	counter(g,22,main,Bag.RAGMAN,g.land.road.town.shop.bind(g))
	Folio.footer(g,22,main,"Ware0")

# ----------------------------------------------------------------- bonds

static func bonds(g,main: Control):
	var p = g.path
	var items := []
	for i in 4:
		var worn: bool = i in p.worn
		var tracked: bool = i!=0 and g.seeking==i
		var near: bool = Gear.available(g,i)
		var entry := {"id":"Item%d"%i,"item":4+i,"tint":Gear.TINTS[i],"title":p.ITEMS[i][0],"on":worn,"locked":not p.owned[i]}
		if p.owned[i]:
			entry.line = Gear.TRAITS[i]
			entry.verb = "Riponi" if worn else "Indossa"
			entry.act = g.equip.bind(i)
		else:
			entry.line = ["","Nel Velo a est dell’abbazia","A ovest, prima del ponte","A est del guado"][i] if near else Gear.HINTS[i]
			if tracked:
				entry.badge = "!"
			if near or tracked:
				entry.verb = "Non seguire" if tracked else "Segui"
				entry.act = Gear.track.bind(g,i)
		items.append(entry)
	var pairs := []
	var current: int = Gear.active(p)
	for i in range(1,5):
		var pair: Array = Gear.PAIRS[i]
		var ready: bool = p.owned[pair[0]] and p.owned[pair[1]]
		var entry := {"id":"Pair%d"%(i-1),"icon":["shield","waves","snowflake","sync"][i-1],"tint":Gear.TINTS[i-1],"title":Gear.NAMES[i],"line":Gear.EFFECTS[i],"more":"%s con %s"%[p.ITEMS[pair[0]][0],p.ITEMS[pair[1]][0].to_lower()],"on":current==i,"locked":not ready}
		if current!=i:
			entry.verb = "Attiva"
			entry.act = Gear.choose.bind(g,i)
			entry.off = not ready
			entry.why = "Ti manca uno dei due oggetti."
		pairs.append(entry)
	var room := Control.new()
	room.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(room)
	Folio.shelf(g,8,main,"account-group",g.sides.entries(g),96.,60)
	for shelf in [["necklace",items],["link-variant",pairs]]:
		var space := Control.new()
		space.custom_minimum_size.y = 8
		main.add_child(space)
		Folio.shelf(g,8,main,shelf[0],shelf[1],88.,50)
	Folio.footer(g,8,main,"Item0")

# --------------------------------------------------------------- options

static func options(g,main: Control):
	var q = g.quality
	var again: Callable = g.CharacterSheet.open.bind(g,7)
	var tools := [
		{"id":"Quality","icon":"image-size-select-actual","tint":"3f74a4","title":"Grafica   •   "+q.NAMES[q.choice],"line":["Si adatta da sola al tuo dispositivo.","Tutto acceso.","Meno dettagli, più fluida.","La più leggera."][q.choice],"caption":q.NAMES[q.choice],"verb":"Cambia","act":func():
			q.cycle()
			again.call()},
		{"id":"Music","icon":"music-note","tint":"8a6a34","title":"Musica   •   "+g.score.LEVELS[g.score.level],"line":["Accompagna luoghi e scontri.","Resta in sottofondo.","Solo i suoni del mondo."][g.score.level],"caption":g.score.LEVELS[g.score.level],"on":g.score.level<2,"verb":"Cambia","act":func():
			g.score.cycle()
			again.call()},
		{"id":"Gauge","icon":"speedometer","tint":"5a8a4a","title":"Diagnosi","line":"Mostra a schermo quanto lavora il telefono.","caption":"Accesa" if g.gauge.visible else "Spenta","on":g.gauge.visible,"verb":"Spegni" if g.gauge.visible else "Accendi","act":func():
			g.gauge.turn(not g.gauge.visible)
			again.call()},
		{"id":"Company","icon":"account-group","tint":"8a5a9c","title":"Compagnia privata","line":"Gioca con amici che ti hanno mandato un invito.","caption":"Amici","verb":"Entra","act":g.invite_menu,"off":g.descent.level>0,"why":"Prima torna in valle."}]
	var screen = Folio.Glass.page()
	if screen and screen.can():
		var full: bool = screen.on()
		tools.insert(1,{"id":"Full","icon":"image-size-select-actual","tint":"5a6a8a","title":"Schermo intero   •   "+("Acceso" if full else "Spento"),"line":"Anche con F11. In finestra il gioco occupa parte dello schermo." if g.Native.desk() else "Toglie le barre del telefono e del browser: il gioco è più grande.","caption":"Schermo","on":full,"verb":"Esci" if full else "Accendi","act":func():
			screen.turn()
			g.get_tree().create_timer(.6).timeout.connect(func():
				if g.panel and g.panel.find_child("Full",true,false):
					again.call())})
	if g.Full.offered():
		var lit: bool = g.Full.wanted()
		tools.insert(1,{"id":"Rays","icon":"white-balance-sunny","tint":"b0762c","title":"Luce a raggi   •   "+("Accesa" if lit else "Spenta"),"line":"La luce rimbalza su muri e oggetti. Chiede una scheda video recente (RTX, Radeon RX 6000, Arc). Il gioco si chiude e si riapre.","caption":"Accesa" if lit else "Spenta","on":lit,"verb":"Spegni e riapri" if lit else "Accendi e riapri","act":func():
			g.Full.turn(g,not lit)})
	var moves := [
		["door-open","F","Agisci","Parla, apre e raccoglie ciò che hai vicino."],["run-fast","CTRL","Schiva","Una capriola. All’ultimo istante è una schivata perfetta."],
		["compass-rose","Inizio","Orienta","Gira la visuale verso la meta."],["sword","Clic","Attacca","Il sinistro sceglie un nemico, il destro lo attacca."],
		["gesture-swipe-horizontal","A  D","Gira","Girano il personaggio. Q ed E fanno un passo di lato."],["human-male","W  S","Cammina","Avanti e indietro. Spazio salta, Y alterna corsa e passo, Bloc Num va da solo."],
		["eye","Mouse","Guarda","Destro premuto: guidi. Sinistro premuto: ti guardi attorno. Insieme: corri."]]
	if g.skin.arranged==1:
		moves = [
			["run-fast","Cammina","Pollice sinistro","Trascina per camminare. Oltre il bordo del cerchio corri."],["gesture-swipe-horizontal","Guarda","Pollice destro","Trascina per guardarti attorno."],
			["gesture-pinch","Zoom","Due dita","Avvicinano o allontanano la visuale."],["gesture-tap","Scegli","Un tocco","Tocca un nemico per sceglierlo."],
			["compass-rose","Orienta","La bussola","Toccala: la visuale gira verso la meta."],["door-open","Agisci","I pulsanti d’oro","Per parlare, aprire e salire sul carro. Appaiono solo quando servono."]]
	var hands := []
	for i in moves.size():
		hands.append({"id":"Move%d"%i,"icon":moves[i][0],"tint":"6a5236","title":moves[i][2],"line":moves[i][3],"caption":moves[i][1]})
	main.add_child(g.Roster.ways_out(g))
	var room := Control.new()
	room.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(room)
	# Seven in one row are smaller: a second row would push the card out.
	var many: bool = tools.size()>6
	Folio.shelf(g,7,main,"cog",tools,100. if many else 116.,30 if many else 44)
	var space := Control.new()
	space.custom_minimum_size.y = 14
	main.add_child(space)
	Folio.shelf(g,7,main,"gesture-tap",hands,100.,30)
	Folio.footer(g,7,main,"Quality")
