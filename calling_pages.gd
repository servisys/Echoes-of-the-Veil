extends RefCounted

# Everything the menus say about a class: the choice of one of the twenty-one
# when a character is created, and two pages of the character sheet, "Classe"
# with its growth and its three paths, "Velo" with disciplines and evolutions.
# The words come from the pages in classes/, evolutions/ and disciplines.gd.
const Folio = preload("res://folio.gd")
const Emblem = preload("res://emblem.gd")
const Glass = preload("res://glass.gd")
const Look = preload("res://visage_page.gd")
const Vocations = preload("res://vocations.gd")
const Evolutions = preload("res://evolutions.gd")
const Disciplines = preload("res://disciplines.gd")
const Lessons = preload("res://lessons.gd")
const Talents = preload("res://talents.gd")
const Dice = preload("res://dice.gd")
const Races = preload("res://races.gd")
const CLASS := 10
const VEIL := 11
# Ways to look for a class: where it comes from, or what it does in a fight.
const ROLES := {"Tank":["Resistere","shield"],"Mischia":["Da vicino","sword-cross"],"Distanza":["Da lontano","crosshairs"],"Magia":["Magia","wizard-hat"],"Guaritore":["Curare","heart-plus"],"Evocatore":["Evocare","account-group"],"Controllo":["Bloccare","link-variant"]}
const HARD := ["","Facile","Media","Impegnativa"]

static func filters() -> Dictionary:
	var all := {}
	for id in Vocations.GROUPS:
		all[id] = [Vocations.GROUPS[id][0],Vocations.GROUPS[id][1],Vocations.group(id)]
	for role in ROLES:
		all[role] = [ROLES[role][0],ROLES[role][1],Vocations.ALL.keys().filter(func(v): return role in Vocations.page(v).roles)]
	return all

static func pips(value: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",2)
	for i in 3:
		row.add_child(Emblem.glyph("star",20*Emblem.big,Color("ffcf70") if i<value else Color("4d4038")))
	row.add_child(Folio.words(HARD[value],16,"c9bda6"))
	row.get_child(-1).autowrap_mode = TextServer.AUTOWRAP_OFF
	return row

static func line(parent: Control,symbol: String,tint: String,title: String,text: String,pixels:=17):
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	parent.add_child(row)
	var sign := Emblem.glyph(symbol,30*Emblem.big,Color(tint))
	sign.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(sign)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",-2)
	row.add_child(body)
	var name_ := Folio.words(title,pixels,Color(tint).lerp(Color("ffe7b8"),.5).to_html(false))
	name_.add_theme_font_override("font",Emblem.BOLD)
	body.add_child(name_)
	body.add_child(Folio.words(text,pixels,"d2c9b8"))

# ----------------------------------------------------------- the creation

# "view" keeps what is being looked at: {vocation, shelf, side, trade}. "again"
# draws the page once more after a touch. Four families, or with "trade" the
# ways to fight: a few large words at a time.
static func shelves(g,parent: Control,view: Dictionary,again: Callable):
	var all := filters()
	if not all.has(view.get("shelf","")):
		view.shelf = Vocations.page(view.vocation).group
	view.trade = not Vocations.GROUPS.has(view.shelf)
	var ids: Array = ROLES.keys() if view.trade else Vocations.GROUPS.keys()
	var grid := GridContainer.new()
	grid.name = "Shelves"
	grid.columns = 4 if view.trade else 5
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",8)
	parent.add_child(grid)
	for id in ids+["turn"]:
		var turn: bool = id=="turn"
		var text: String = ("Famiglie" if view.trade else "Per ruolo") if turn else ("Proibiti" if id=="morte" else (all[id][0].get_slice(" ",0) if not view.trade else all[id][0]))
		var tab: Button = Look.press(g,text,func():
			view.shelf = id if not turn else (Vocations.page(view.vocation).group if view.trade else Vocations.page(view.vocation).roles.filter(func(r): return r in ROLES)[0])
			again.call(),Emblem.big*(.9 if view.trade else 1.))
		tab.name = "Shelf_"+id
		tab.tooltip_text = text if turn else all[id][0]
		tab.custom_minimum_size = Vector2(60,50 if view.trade else 58)
		Look.dress(g,tab,view.shelf==id)
		if turn:
			tab.add_theme_color_override("font_color",Color("9fd0ff"))
		grid.add_child(tab)

static func medals(parent: Control,view: Dictionary,again: Callable,wide: float):
	var row := HFlowContainer.new()
	row.name = "Classes"
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation",10)
	row.add_theme_constant_override("v_separation",8)
	parent.add_child(row)
	var ids: Array = filters()[view.shelf][2]
	# One row as large as the page allows.
	var side := clampf(wide/ids.size()-26.,56.*Emblem.big,88.*Emblem.big)
	for id in ids:
		var p := Vocations.page(id)
		var b := Emblem.new()
		b.name = "Class_"+id
		b.symbol = p.icon
		b.tint = Color(p.tint).darkened(.25)
		b.side = side
		b.caption = {"tessitore":"Tessitore","branco":"Branco","forgiatore":"Forgiatore","architetto":"Architetto","cartografo":"Cartografo"}.get(id,p.name)
		b.tooltip_text = p.name+" • "+p.line
		# In the creation, the classes of other peoples stay in the shade.
		if view.has("origin"):
			b.locked = not Races.allows(view.origin,id)
		b.on = id==view.vocation
		b.lit = b.on
		b.pressed.connect(func():
			view.vocation = id
			view.side = ""
			again.call())
		row.add_child(b)

static func about(g,parent: Control,view: Dictionary,again: Callable):
	var p := Vocations.page(view.vocation)
	var frame := PanelContainer.new()
	frame.name = "About"
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box: StyleBoxFlat = g.style("1a1513f5")
	box.set_content_margin_all(12)
	box.border_color = Color(p.tint).darkened(.4)
	frame.add_theme_stylebox_override("panel",box)
	parent.add_child(frame)
	var whole := VBoxContainer.new()
	whole.add_theme_constant_override("separation",6)
	frame.add_child(whole)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation",14)
	whole.add_child(top)
	var title := Folio.words(p.name,25,Color(p.tint).lerp(Color("ffe7b8"),.5).to_html(false))
	title.name = "ClassName"
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.add_theme_font_override("font",g.skin.TITLE)
	top.add_child(title)
	var role := Folio.words(" • ".join(p.roles),18,"e9dcc2")
	role.name = "Roles"
	role.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	role.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top = HBoxContainer.new()
	whole.add_child(top)
	top.add_child(role)
	top.add_child(pips(p.hard))
	# The class itself, or one of its three paths.
	var parts := HBoxContainer.new()
	parts.name = "Parts"
	parts.add_theme_constant_override("separation",8)
	whole.add_child(parts)
	for key in [""]+p.specs.keys():
		var b: Button = g.button("La classe" if key=="" else p.specs[key].name,func():
			view.side = key
			again.call())
		b.name = "Part_"+(key if key else "class")
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 46
		# Four equal buttons, a long name on two lines.
		b.custom_minimum_size = Vector2(60,66)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD
		b.add_theme_constant_override("line_spacing",-6)
		b.add_theme_font_size_override("font_size",roundi(14*Emblem.big))
		var lit: bool = view.get("side","")==key
		var skin: StyleBoxFlat = g.style("3a2517" if lit else "15110f")
		skin.border_color = Color("f0c878") if lit else Color("5d4629")
		skin.set_content_margin_all(6)
		b.add_theme_stylebox_override("normal",skin)
		parts.add_child(b)
	var scroll := ScrollContainer.new()
	scroll.name = "Words"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	whole.add_child(scroll)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation",7)
	# A finger on the words scrolls them.
	words.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(words)
	var side: String = view.get("side","")
	if side and p.specs.has(side):
		var s: Dictionary = p.specs[side]
		line(words,s.icon,p.tint,"%s • %s"%[s.name,s.role],s.text,18)
		line(words,s.art.icon,s.art.tint,s.art.title,s.art.text)
		line(words,"timer-sand","c9bda6","Quando usarla",s.art.when)
		line(words,"crown","ffcf70","Al livello 5",s.apex)
		words.add_child(Folio.words("Il percorso si sceglie al livello %d, nella pagina Classe."%Vocations.PATH_LEVEL,15,"a99c88"))
		return
	words.add_child(Folio.words(p.line+" "+p.story,18,"e9dcc2"))
	line(words,p.pool.icon,p.pool.tint,"Risorsa • "+p.pool.name,p.pool.text)
	line(words,p.icon,p.tint,"Solo sua • "+p["trait"].name,p["trait"].text)
	line(words,p.duel.weapon,"e9dcc0","%s • %s"%[p.duel.role,"da lontano" if p.duel.far else "corpo a corpo"],p.duel.how)
	for blow in [p.duel.open,p.duel.burst]:
		line(words,blow[1],blow[2],blow[0],blow[5])
	for a in p.arts:
		line(words,a.icon,a.tint,a.title,a.text)
	line(words,"check-bold","9be08a","Forte",p.strong)
	line(words,"close-thick","ff9f7c","Debole",p.weak)
	line(words,"handshake","9ad0ff","In compagnia",p.bond)
	line(words,"sack","d9b26a","Equipaggiamento",p.gear)

# On a phone a page shows one of its parts at a time, chosen on top.
static var leaf := {0:0,3:0,6:0,CLASS:0,VEIL:0}

static func leaves(g,main: Control,page: int,names: Array,always:=false) -> int:
	if not always and not g.panel.find_child("Halves",true,false):
		return -1
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	main.add_child(row)
	for i in names.size():
		var b := Look.press(g,names[i],func():
			leaf[page] = i
			g.CharacterSheet.open(g,page),Emblem.big)
		b.name = "Leaf%d"%i
		b.custom_minimum_size.y = 48 if always and not g.skin.touch else 66
		Look.dress(g,b,leaf[page]==i)
		row.add_child(b)
	return leaf[page]

# ---------------------------------------------------------- the class page

static func vocation(g,main: Control):
	var p = g.path
	var page: Dictionary = p.page()
	var lv: int = p.level()
	var calm: bool = g.rise.peace(g) and not g.descent.level
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation",14)
	main.add_child(top)
	var title := Folio.words(page.name,24,Color(page.tint).lerp(Color("ffe7b8"),.5).to_html(false))
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.add_theme_font_override("font",g.skin.TITLE)
	top.add_child(title)
	var role := Folio.words(" • ".join(page.roles)+("   •   "+page.specs[p.spec].name if p.spec else ""),18,"e9dcc2")
	role.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	role.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if g.panel.find_child("Halves",true,false):
		role.free()
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else:
		top.add_child(role)
		top.add_child(Folio.amount(page.pool.icon,page.pool.name,page.pool.tint,roundi(18*Folio.Emblem.big)))
	top.add_child(Folio.amount("crown",str(lv),"ffcf70",roundi(20*Folio.Emblem.big)))
	var at := leaves(g,main,CLASS,["Abilità","Percorsi","Crescita"])
	var side := 62. if at<0 else 72.*Emblem.big
	# What the hands know now.
	var known := [
		{"id":"Pool","icon":page.pool.icon,"tint":page.pool.tint,"title":"Risorsa • "+page.pool.name,"line":page.pool.text,"on":true,"caption":page.pool.name},
		{"id":"Trait","icon":page.icon,"tint":page.tint,"title":"Solo tua • "+page["trait"].name,"line":page["trait"].text,"more":page.strong+" "+page.weak,"on":true,"caption":page["trait"].name}]
	var fight: Dictionary = g.duel.Lore.stance(g)
	for i in 2:
		var blow: Array = [fight.open,fight.burst][i]
		known.append(ranked(p,["open","burst"][i],{"id":"Blow%d"%i,"icon":blow[1],"tint":blow[2],"title":blow[0]+" • Quando: "+blow[6],"line":blow[5],"on":true,"caption":blow[0]}))
	for i in 2:
		known.append(ranked(p,"art%d"%i,skill("Art%d"%i,page.arts[i],true)))
	if p.spec:
		known.append(ranked(p,"path",skill("ArtPath",page.specs[p.spec].art,true)))
	if p.vocation:
		for i in 2:
			var spell := skill("Spell%d"%i,Talents.Spells.plan(p.vocation,i),p.rank("new%d"%i)>0)
			if p.rank("new%d"%i):
				known.append(ranked(p,"new%d"%i,spell))
			else:
				spell.locked = true
				spell.more = "La insegna un maestro della tua famiglia, dal livello %d."%Talents.SPELLS[i]
				known.append(spell)
	if p.rise and Evolutions.page(p.rise).get("art",{}):
		known.append(skill("ArtRise",Evolutions.page(p.rise).art,true))
	if at<0:
		Folio.heading(main,"Le tue abilità")
		Folio.shelf(g,CLASS,main,"sword-cross",known,side,18)
		Folio.heading(main,"I tre percorsi")
	elif at==0:
		Folio.row(g,CLASS,main,known,side,14)
	var ways := []
	for id in page.specs:
		var s: Dictionary = page.specs[id]
		var mine: bool = p.spec==id
		var entry := {"id":"Spec_"+id,"icon":s.icon,"tint":page.tint,"title":"%s • %s"%[s.name,s.role],"line":s.text+" "+s.art.title+": "+s.art.text,"more":"Al livello 5: "+s.apex,"on":mine,"locked":lv<Vocations.PATH_LEVEL,"caption":s.name}
		if not mine:
			entry.act = follow.bind(g,id)
			entry.verb = "Cambia" if p.spec else "Scegli"
			entry.off = lv<Vocations.PATH_LEVEL or not calm or p.vocation==""
			entry.why = "Si apre al livello %d."%Vocations.PATH_LEVEL if lv<Vocations.PATH_LEVEL else "Prima allontanati dai nemici."
		ways.append(entry)
	if at<0:
		Folio.shelf(g,CLASS,main,"map-marker-path",ways,side,40)
		Folio.heading(main,"La crescita")
	elif at==1:
		Folio.row(g,CLASS,main,ways,side,14)
	var steps := []
	var growth := Vocations.growth(p.vocation if p.vocation else Vocations.TRUNKS[p.job],p.spec)
	var signs := [page.icon,page.arts[0].icon,"map-marker-path",page.arts[1].icon,"crown",page.pool.icon,"timer-sand","sword","map-marker-path","shield",page.pool.icon,"star-four-points"]
	for i in growth.size():
		steps.append([Talents.STEPS[i],signs[i],growth[i]])
	if p.vocation:
		var t = Talents.trade(p.vocation)
		for i in 5:
			steps.append([Talents.DEEDS[i],"star-four-points","Privilegio • %s: %s"%[t.DEEDS[i][0],Talents.tell(p.vocation,0,t.DEEDS[i][1])]])
			steps.append([Dice.RISES[i],"star","Due punti caratteristica da assegnare, nella pagina Talenti"])
			steps.append([Talents.GRADES[i+1],"book-open-variant","I maestri insegnano il grado %d dei tuoi colpi e delle tue abilità"%(i+2)])
		for i in 2:
			steps.append([Talents.SPELLS[i],"creation","Un maestro può insegnarti %s"%Talents.Spells.plan(p.vocation,i).title])
	steps.sort_custom(func(a,b): return a[0]<b[0])
	var reached: int = steps.filter(func(s): return s[0]<=lv).size()
	for i in steps.size():
		var s: Array = steps[i]
		steps[i] = {"id":"Level%d"%i,"icon":s[1],"tint":page.tint,"title":"Livello %d"%s[0],"line":s[2],"on":lv>=s[0],"locked":lv<s[0],"caption":"Liv. %d"%s[0]}
	if at<0:
		# One line on the computer: the last things learnt and those to come.
		steps = steps.slice(clampi(reached-3,0,maxi(0,steps.size()-12)),clampi(reached-3,0,maxi(0,steps.size()-12))+12)
	if at<0:
		Folio.shelf(g,CLASS,main,"star",steps,52.,20)
	elif at==2:
		Folio.row(g,CLASS,main,steps,side,14)
	Folio.footer(g,CLASS,main,"Spec_"+page.specs.keys()[0] if lv>=Vocations.PATH_LEVEL and not p.spec else "Trait")

# A blow or an art with the rank a master has brought it to.
static func ranked(p,slot: String,entry: Dictionary) -> Dictionary:
	if p.vocation=="":
		return entry
	var r: int = p.rank(slot)
	var says := "Grado %d di %d"%[r,Talents.GRADES.size()]
	if r>1:
		says += " • effetto +%d%%"%roundi(Talents.GRADE*(r-1)*100.)
	if r<Talents.GRADES.size():
		says += " • il prossimo da un maestro"+("" if p.level()>=Talents.GRADES[r] else ", al livello %d"%Talents.GRADES[r])
	entry.more = says+("\n"+entry.more if entry.get("more","") else "")
	entry.pips = [r,Talents.GRADES.size()]
	# The mark of what is known would cover the last of the ranks.
	entry.on = false
	return entry

static func skill(id: String,a: Dictionary,on: bool) -> Dictionary:
	return {"id":id,"icon":a.icon,"tint":a.tint,"title":a.title,"line":a.text,"more":"Quando • "+a.when,"on":on,"caption":a.cap}

static func follow(g,id: String):
	if g.rise.peace(g) and g.path.follow(id):
		g.say(g.path.page().specs[id].name+" • Percorso scelto")
		g.refresh()
		g.save()
	g.CharacterSheet.open(g,CLASS)

# ----------------------------------------------------------- the Veil page

static func veil(g,main: Control):
	var p = g.path
	var calm: bool = g.rise.peace(g)
	var at := leaves(g,main,VEIL,["Discipline","Evoluzioni"])
	if at!=1:
		Folio.heading(main,"Discipline secondarie • %d attive su %d"%[p.study.size(),Disciplines.ACTIVE])
	var list := []
	for d in Disciplines.ALL:
		var a: Array = Disciplines.ALL[d]
		var known: bool = p.lore.has(d)
		var fits: bool = Disciplines.fits(d,p.page())
		var active: bool = d in p.study
		var entry := {"id":"Disc_"+d,"icon":a[1] if known else "help-circle","tint":a[2],"title":Disciplines.title(d),"on":active,"locked":not known,"off":false}
		if known:
			var r: int = p.rank_of(d)
			entry.line = Disciplines.tell(d,r)
			entry.pips = [r,3]
			entry.more = "Grado %d di 3"%r+(" • Usata %d volte, il prossimo a %d"%[int(p.lore[d]),Disciplines.RANKS[r]] if r<3 else "")
			entry.verb = "Riponi" if active else "Studia"
			entry.act = study.bind(g,d)
			entry.off = not calm or (not active and (not fits or p.study.size()>=Disciplines.ACTIVE))
			entry.why = "Prima allontanati dai nemici." if not calm else ("La tua classe vive già di questo." if not fits else "Ne hai già due attive: riponine una.")
		elif not fits:
			entry.icon = a[1]
			entry.line = "La tua classe vive già di questo: non ha niente da insegnarti."
		else:
			var open: bool = g.rise.open(g) and g.rise.lesson_open(g,d)
			entry.line = Lessons.ALL[d].rumor
			if not g.rise.lesson_open(g,d):
				entry.more = "Serve ancora: "+g.rise.tell(g,Lessons.ALL[d].needs)
			seek(g,entry,"disc:"+d,open)
		list.append(entry)
	if at<0:
		Folio.shelf(g,VEIL,main,"book-open-variant",list,62.,12)
	elif at==0:
		Folio.row(g,VEIL,main,list,66.*Emblem.big,14)
		Folio.footer(g,VEIL,main)
		return
	Folio.heading(main,"Voci dal Velo")
	var voices := []
	for e in g.rise.clues(g):
		var page: Dictionary = Evolutions.page(e)
		var mine: bool = e in p.risen
		var ready: bool = g.rise.ready(g,e)
		var entry := {"id":"Rise_"+e,"tint":page.tint,"icon":page.icon if mine or ready else "help-circle","title":page.name if mine or ready else "Una voce senza nome","on":p.rise==e,"locked":not mine}
		if mine:
			entry.line = page.line+" "+page.gift
			entry.more = "Prezzo • "+page.price
			entry.verb = "Lascia" if p.rise==e else "Accogli"
			entry.act = shift.bind(g,"" if p.rise==e else e)
			entry.off = not calm
			entry.why = "Prima allontanati dai nemici."
		else:
			entry.line = page.whisper
			entry.more = "\n".join(page.needs.map(func(n): return ("✓ " if g.rise.met(g,n) else "•  ")+g.rise.tell(g,n)))
			if ready:
				seek(g,entry,"rise:"+e,g.rise.open(g))
		voices.append(entry)
	if voices:
		Folio.shelf(g,VEIL,main,"ghost",voices,74.*Emblem.big,14)
	else:
		main.add_child(Folio.words("Il Velo tace. Studia, combatti, esplora: quando qualcosa in te comincerà a cambiare, qui comparirà una voce.",18,"a99c88"))
	Folio.footer(g,VEIL,main,"Rise_"+p.rise if p.rise else "")

static func seek(g,entry: Dictionary,what: String,open: bool):
	var followed: bool = g.rise.want==what and g.rise.guiding(g)
	entry.verb = "Abbandona" if followed else "Cerca"
	entry.act = g.rise.track.bind(g,what)
	entry.off = not open or (not followed and not g.rise.can_track(g,what))
	entry.badge = "!" if followed else ""
	entry.why = "Si apre dopo la scelta alla campana dell’abbazia." if g.stage<3 else "Non è ancora il momento."

static func study(g,d: String):
	if g.rise.peace(g) and g.path.examine(d):
		g.refresh()
		g.save()
	g.CharacterSheet.open(g,VEIL)

static func shift(g,e: String):
	if g.rise.change(g,e):
		g.CharacterSheet.open(g,VEIL)
