extends RefCounted

# The pages of what makes one class different from another: its three trees of
# talents, the sheet with the six abilities and the privileges, and the record
# of the fight, where the rolls that the game makes by itself can be read. The
# grid that spends the points of the abilities is the same that a new character
# meets in creation.gd.
const Folio = preload("res://folio.gd")
const Emblem = preload("res://emblem.gd")
const Glass = preload("res://glass.gd")
const Look = preload("res://visage_page.gd")
const Vocations = preload("res://vocations.gd")
const Talents = preload("res://talents.gd")
const Dice = preload("res://dice.gd")
const PAGE := 3
enum {TREES,SHEET,RECORD}
# Which tree a phone shows, and whether the abilities are being spent again.
static var tree := 0
static var spending := false

static func safe(g) -> bool:
	return not g.descent.level and g.satchel.safe(g)

static func draw(g,main: Control):
	if g.path.vocation=="":
		main.add_child(Folio.words("I talenti appartengono a una classe: prima scegline una.",19,"d2c9b8"))
		Folio.footer(g,PAGE,main)
		return
	var phone: bool = Folio.paired(g)
	var at: int = g.CharacterSheet.Calls.leaves(g,main,PAGE,["Talenti","Valori" if phone else "Caratteristiche","Registro"],true)
	match at:
		SHEET: sheet(g,main,phone)
		RECORD: record(g,main,phone)
		_: talents(g,main,phone)

# --------------------------------------------------------------- the trees

static func talents(g,main: Control,phone: bool):
	var p = g.path
	var page: Dictionary = p.page()
	var calm := safe(g)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation",12)
	main.add_child(top)
	var left := Folio.words("Punti: %d"%p.available()+("" if phone else "   •   %s   •   uno a ogni livello"%p.progress()),19,"ffe9a8" if p.available() else "a99c88")
	left.name = "Points"
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(left)
	for b in [["Advice","Consigliati",advise.bind(g),p.available()<=0],["Refund","Riassegna",invest.bind(g,-1,0),p.spent()==0]]:
		var key: Button = g.button(b[1],b[2])
		key.name = b[0]
		key.disabled = b[3] or not calm
		key.custom_minimum_size = Vector2(150*Emblem.big,60 if phone else 38)
		key.add_theme_font_size_override("font_size",roundi(17*Emblem.big))
		top.add_child(key)
	if p.renewed:
		main.add_child(Folio.words("I talenti ora sono solo della tua classe. I punti che avevi sono tornati tutti: «Consigliati» li assegna per te.",17,"ffe9a8"))
	if not calm:
		main.add_child(Folio.words("Torna in un luogo sicuro e allontanati dai nemici per cambiare i talenti.",16,"ff9f7c"))
	var ways: Array = page.specs.keys()
	if phone:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",6)
		main.add_child(row)
		for i in 3:
			var b := Look.press(g,"%s\n%d"%[page.specs[ways[i]].name,p.planted(i)],func():
				tree = i
				g.CharacterSheet.open(g,PAGE),Emblem.big*.92)
			b.name = "Tree%d"%i
			b.custom_minimum_size = Vector2(60,72)
			b.autowrap_mode = TextServer.AUTOWRAP_WORD
			b.add_theme_constant_override("line_spacing",-6)
			Look.dress(g,b,i==tree)
			row.add_child(b)
	for i in ([tree] if phone else range(3)):
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation",10)
		main.add_child(line)
		if not phone:
			var head := VBoxContainer.new()
			head.custom_minimum_size.x = 190
			head.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			head.add_theme_constant_override("separation",0)
			line.add_child(head)
			var name_ := Folio.words(page.specs[ways[i]].name,18,Color(page.tint).lerp(Color("ffe7b8"),.5).to_html(false))
			name_.add_theme_font_override("font",Emblem.BOLD)
			head.add_child(name_)
			head.add_child(Folio.words("%d punti%s"%[p.planted(i)," • il tuo percorso" if p.spec==ways[i] else ""],15,"a99c88"))
		var grid := GridContainer.new()
		grid.columns = 4 if phone else 8
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation",10 if phone else 6)
		grid.add_theme_constant_override("v_separation",8 if phone else 4)
		line.add_child(grid)
		for n in Talents.RANKS.size():
			var coin: Control = Folio.medal(g,PAGE,Folio.named([entry(g,i,n,calm)])[0],64.*Emblem.big if phone else 58.)
			coin.size_flags_horizontal = Control.SIZE_EXPAND|Control.SIZE_SHRINK_CENTER
			coin.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			grid.add_child(coin)
	var next := Talents.advice(p)
	Folio.footer(g,PAGE,main,"Node%d%d"%[next[0],next[1]] if next else "Node00")

static func entry(g,i: int,n: int,calm: bool) -> Dictionary:
	var p = g.path
	var node := Talents.node(p.vocation,i,n)
	var r: int = p.talent(i,n)
	var most: int = Talents.RANKS[n]
	var bar: String = p.barred(i,n)
	var e := {"id":"Node%d%d"%[i,n],"icon":node[1],"tint":Color(p.page().tint).darkened(.2).to_html(false),"title":"%s   •   %d di %d"%[node[0],r,most],"caption":node[0],
		"line":Talents.tell(p.vocation,i,node[2],maxi(1,r)),"on":r>0,"locked":r==0 and p.planted(i)<Talents.NEED[n],"pips":[r,most]}
	var more := []
	if r and r<most:
		more.append("Con un altro punto: "+Talents.tell(p.vocation,i,node[2],r+1))
	if node[2].any(Talents.bound) and p.spec!=p.page().specs.keys()[i]:
		more.append("Vale solo mentre segui %s."%p.page().specs.values()[i].name)
	e.more = "\n".join(more)
	if r<most:
		e.verb = "Impara"
		e.act = invest.bind(g,i,n)
		e.off = bar!="" or not calm
		e.why = bar if bar else "Prima allontanati dai nemici."
	return e

# Tree -1 gives every point back.
static func invest(g,i: int,n: int):
	if not safe(g):
		return
	var old: Dictionary = g.path.talents.duplicate()
	if i<0:
		g.path.talents = {}
	elif not g.path.learn(i,n):
		return
	keep(g,func(): g.path.talents = old)

# For whoever would rather play: the points go down the tree of the path.
static func advise(g):
	if not safe(g):
		return
	var old: Dictionary = g.path.talents.duplicate()
	Talents.plant(g.path)
	keep(g,func(): g.path.talents = old)

static func keep(g,undo: Callable):
	g.path.renewed = false
	if not g.save():
		undo.call()
	g.refresh()
	g.CharacterSheet.open(g,PAGE)

# --------------------------------------------------------------- the sheet

static func sheet(g,main: Control,phone: bool):
	var p = g.path
	var t = Talents.trade(p.vocation)
	var calm := safe(g)
	if spending and calm:
		spend(g,main,{"vocation":p.vocation,"origin":p.origin,"scores":p.scores if p.scores else Dice.suggested(p.vocation)},func(scores: Array):
			p.scores = scores
			keep(g,func(): pass))
		var done: Button = g.button("Fatto",func():
			spending = false
			g.CharacterSheet.open(g,PAGE))
		done.name = "Done"
		done.custom_minimum_size.y = 62
		main.add_child(done)
		if phone:
			Folio.footer(g,PAGE,main)
		return
	spending = false
	var side := 62.*Emblem.big if phone else 62.
	var list := []
	var left: int = p.rises()
	for i in 6:
		var s := Dice.score(p,i)
		var e := {"id":"Ability%d"%i,"icon":Dice.ICONS[i],"tint":"b5762f" if i==t.KEY else "5f6a7a","title":"%s %d   •   bonus %s"%[Dice.NAMES[i],s,Dice.plus(Dice.bonus(s))],"caption":"%s %d"%[Dice.SHORT[i],s],"line":use(p,i),"on":true,
			"more":"Base %d, razza %s, crescita %s.%s"%[(p.scores if p.scores else Dice.suggested(p.vocation))[i],Dice.plus(Dice.kin(p.origin)[i]),Dice.plus(p.raised[i])," Il bonus cresce ogni due punti."]}
		if left>0:
			e.verb = "Aumenta"
			e.act = raise.bind(g,i)
			e.off = not calm or s>=Dice.TOP
			e.why = "Prima allontanati dai nemici." if not calm else "Più di %d non si può."%Dice.TOP
			e.badge = "+"
		list.append(e)
	if left>0:
		main.add_child(Folio.words("Hai %d punti caratteristica da assegnare."%left,18,"ffe9a8"))
	# On a computer the numbers of the fight stand beside the abilities.
	var first: Control = main
	if not phone:
		first = HBoxContainer.new()
		first.add_theme_constant_override("separation",26)
		main.add_child(first)
	Folio.row(g,PAGE,first,list,side,14)
	var again: Button = g.button("Ridistribuisci le caratteristiche",func():
		spending = true
		g.CharacterSheet.open(g,PAGE))
	again.name = "Spend"
	again.disabled = not calm
	again.custom_minimum_size.y = 60 if phone else 44
	again.add_theme_font_size_override("font_size",roundi(17*Emblem.big))
	if phone:
		main.add_child(again)
		Folio.heading(main,"In combattimento")
	var lv: int = p.level()
	var saves := " e ".join(t.SAVES.map(func(i): return Dice.NAMES[i]))
	Folio.row(g,PAGE,first,[
		{"id":"Armour","icon":"shield","tint":"6f7c8c","title":"Classe Armatura %d"%Dice.armour(p),"caption":"CA %d"%Dice.armour(p),"line":"I colpi leggeri dei nemici devono superarla con un dado da 20, altrimenti ti mancano.","more":Dice.WORDS[t.ARMOUR].capitalize()+(" e scudo" if t.SHIELD else "")+".","on":true},
		{"id":"Attack","icon":"sword","tint":"a5522f","title":"Tiro per colpire %s"%Dice.plus(Dice.attack(p)),"caption":"Tiro %s"%Dice.plus(Dice.attack(p)),"line":"I colpi automatici dell’arma tirano un dado da 20: se non superano l’armatura del nemico colpiscono di striscio, per metà. Le abilità che scegli tu non falliscono mai.","more":"%s %s, competenza %s."%[Dice.NAMES[t.KEY],Dice.plus(Dice.modifier(p,t.KEY)),Dice.plus(Dice.proficiency(lv))],"on":true},
		{"id":"Saves","icon":"shield-sun","tint":"7a6fb0","title":"Tiri salvezza","caption":"Salvezze","line":"Contro i colpi pesanti e i canti: se riesce, il danno si dimezza. La tua classe è addestrata in %s."%saves,"more":", ".join(range(6).map(func(i): return "%s %s"%[Dice.SHORT[i],Dice.plus(Dice.save_bonus(p,i))])),"on":true},
		{"id":"Die","icon":"heart","tint":"9c3a3a","title":"Dado vita d%d"%t.DIE,"caption":"Vita d%d"%t.DIE,"line":"Più è grande il dado, meno pesano le ferite: con il d8 contano per intero, con il d12 l’8%% in meno, con il d6 il 5%% in più."%[],"more":"La Costituzione sopra quella consigliata alleggerisce ogni ferita.","on":true}],side,14)
	if not phone:
		main.add_child(again)
	Folio.heading(main,"Privilegi di classe")
	var deeds := []
	for i in 5:
		var d: Array = t.DEEDS[i]
		var need: int = Talents.DEEDS[i]
		deeds.append({"id":"Deed%d"%i,"icon":"star-four-points","tint":p.page().tint,"title":"%s   •   livello %d"%[d[0],need],"caption":d[0],"line":Talents.tell(p.vocation,0,d[1]),"on":lv>=need,"locked":lv<need})
	Folio.row(g,PAGE,main,Folio.named(deeds),side,14)
	Folio.footer(g,PAGE,main,"Ability%d"%t.KEY)

# What an ability does for this class.
static func use(p,i: int) -> String:
	var t = Talents.trade(p.vocation)
	var parts := []
	if i==t.KEY:
		parts.append("È la tua caratteristica principale: ogni punto di bonus oltre quello consigliato vale il %s%% di danni in più, e +1 al tiro per colpire"%Talents.num(Dice.MIGHT*100.))
	if i==1 and t.ARMOUR!="pesante":
		parts.append("Alza la Classe Armatura")
	if i==1:
		parts.append("Tiro salvezza contro i colpi pesanti e la terra che brucia")
	if i==2:
		parts.append("Ogni punto di bonus oltre quello consigliato toglie il %s%% alle ferite"%Talents.num(Dice.HARDY*100.)+(" e alza la Classe Armatura" if t.ARMOUR=="furia" else ""))
	if i==4:
		parts.append("Tiro salvezza contro i canti"+(" e Classe Armatura" if t.ARMOUR=="monaco" else ""))
	if parts.is_empty():
		parts.append("Per la tua classe conta poco: è il posto giusto da cui togliere punti")
	return ". ".join(parts)+"."

static func raise(g,i: int):
	if safe(g) and g.path.raise(i):
		keep(g,func(): g.path.raised[i] -= 1)

# Twenty-seven points for six scores. "view" has vocation, origin and scores;
# "done" gets the new list after every touch.
static func spend(g,parent: Control,view: Dictionary,done: Callable):
	var t = Talents.trade(view.vocation)
	var scores: Array = view.scores.duplicate()
	var free: int = Dice.PURSE-Dice.spent(scores)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation",12)
	parent.add_child(top)
	var say := Folio.words("Punti da spendere: %d"%free,20,"ffe9a8" if free else "a99c88")
	say.name = "Free"
	say.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	say.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(say)
	var usual: Button = g.button("Consigliata",func(): done.call(Dice.suggested(view.vocation)))
	usual.name = "Suggested"
	usual.disabled = scores==Dice.suggested(view.vocation)
	usual.custom_minimum_size = Vector2(170*Emblem.big,58)
	usual.add_theme_font_size_override("font_size",roundi(17*Emblem.big))
	top.add_child(usual)
	var grid := GridContainer.new()
	grid.name = "Scores"
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",16)
	grid.add_theme_constant_override("v_separation",10)
	parent.add_child(grid)
	for i in 6:
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation",6)
		grid.add_child(row)
		var names := VBoxContainer.new()
		names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		names.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		names.add_theme_constant_override("separation",-4)
		row.add_child(names)
		var name_ := Folio.words(Dice.NAMES[i],17,"ffcf70" if i==t.KEY else "e9dcc2")
		name_.autowrap_mode = TextServer.AUTOWRAP_OFF
		names.add_child(name_)
		var kin: int = Dice.kin(view.origin)[i]
		var total: int = scores[i]+kin
		var hint := "principale" if i==t.KEY else ("salvezza" if i in t.SAVES else "")
		names.add_child(Folio.words(" • ".join(["bonus %s"%Dice.plus(Dice.bonus(total))]+([hint] if hint and not Folio.paired(g) and Emblem.big<1.2 else [])),16,"a99c88"))
		for side in [-1,1]:
			if side==1:
				var value := Folio.words(str(total),23,"fff0d0")
				value.name = "Score%d"%i
				value.autowrap_mode = TextServer.AUTOWRAP_OFF
				value.custom_minimum_size.x = 34*Emblem.big
				value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(value)
			var to: int = scores[i]+side
			var b: Button = g.button("+" if side>0 else "−",func():
				scores[i] = to
				done.call(scores))
			b.name = ("More%d" if side>0 else "Less%d")%i
			b.disabled = not Dice.PRICE.has(to) or Dice.PRICE[to]-Dice.PRICE[scores[i]]>free
			b.custom_minimum_size = Vector2(58,62)
			b.add_theme_font_size_override("font_size",roundi(22*Emblem.big))
			row.add_child(b)

# --------------------------------------------------------------- the record

static func record(g,main: Control,_phone: bool):
	var how := {"id":"Record","icon":"script-text","tint":"7a5a34","title":"Registro dello scontro","line":"Il gioco tira i dadi da solo, come in un gioco di ruolo da tavolo, e qui scrive com’è andata. In cima c’è l’ultima cosa successa.","on":true,
		"more":"d20 è il dado da venti facce, CA la Classe Armatura. «Di striscio» vale metà danno. «Salvezza» è il tiro che dimezza un colpo pesante. Le abilità che scegli tu non falliscono mai."}
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(row)
	var coin := Folio.medal(g,PAGE,how,54.)
	coin.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(coin)
	var scroll := ScrollContainer.new()
	scroll.name = "Rolls"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = 200
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",3)
	body.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(body)
	if Dice.record.is_empty():
		body.add_child(Folio.words("Ancora nessuno scontro da quando hai aperto il gioco.",18,"a99c88"))
	for i in range(Dice.record.size()-1,-1,-1):
		var said: String = Dice.record[i]
		var tint := "ffd070" if "critico" in said else ("9be08a" if "mancato" in said or "riuscita" in said else ("ff9f7c" if "contro la tua CA" in said or "fallita" in said else "d2c9b8"))
		body.add_child(Folio.words(said,17,tint))
	Folio.footer(g,PAGE,main,"Record")
