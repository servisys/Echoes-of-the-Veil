extends RefCounted

# Who teaches a blow, an art and the two spells of a class, and to what rank.
# Each settlement of SCHOOLS has four masters, one for each family of classes,
# and a limit: whoever wants more goes farther. A place is added with one more
# row, and nothing else in the game needs to know.
const Folio = preload("res://folio.gd")
const Emblem = preload("res://emblem.gd")
const Look = preload("res://champion.gd")
const Talents = preload("res://talents.gd")
const Vocations = preload("res://vocations.gd")
const Foley = preload("res://foley.gd")
const PAGE := 12
const REACH := 2.6
const ARM := 1.3
const FAMILIES := ["acciaio","natura","arcano","morte"]
const TINTS := ["ffb074","9be070","9ab8ff","d08aff"]
# Crowns for each rank. The first is that of a spell never heard before.
const FEE := [120,60,140,280,480,750]
# name of the place, highest level it teaches, and for each family: where it
# stands (x, z and the way it faces), name, body, dye, hair, what it says.
const SCHOOLS := [
	["Borgo di Mira",12,[
		[Vector2(-14,20),1.9,"Rinaldo","smith",Color(.62,.5,.45),Color("6a4a30"),"«La spada la sai tenere. Adesso ti insegno a non pensarci.»"],
		[Vector2(8.,22.6),-2.4,"Agnese","mira",Color(.6,.85,.55),Color("b08a5a"),"«Le mani calde non bastano. Bisogna sapere dove metterle.»"],
		[Vector2(11.,19.6),-1.9,"Quirino","ferry",Color(.55,.62,1.),Color("c8c4c0"),"«Hai imparato una formula? Bene. Ora impara perché funziona.»"],
		[Vector2(-15,16),1.6,"La Zoppa","mira",Color(.42,.36,.48),Color("e0dcd8"),"«Nessuno ti ha visto venire qui. Nemmeno io.»"]]],
	["Valbruma",20,[
		[Vector2(-22,86),1.2,"Brando","smith",Color(.5,.56,.7),Color("2a2024"),"«A Mira ti hanno insegnato a colpire. Qui si impara a finire.»"],
		[Vector2(-22,90),1.9,"Fiorenza","mira",Color(.7,.95,.6),Color("8a3a1e"),"«La nebbia ascolta. Parla piano, e lascia che faccia lei.»"],
		[Vector2(-18,91.6),2.6,"Ottavio","ferry",Color(.7,.68,.95),Color(1.7,1.7,1.7),"«La campana suona sempre la stessa nota. Il resto lo mettiamo noi.»"],
		[Vector2(-17,84.4),.4,"Senzanome","ferry",Color(.4,.34,.42),Color("1c1618"),"«Il prezzo è in corone. L’altro prezzo lo conosci già.»"]]],
	["Villaggio di vetro",28,[
		[Vector2(201,-95),2.,"Corrada","smith",Color(.75,.62,.5),Color("a5583a"),"«Il vetro si rompe, il ferro si piega. Tu che cosa fai?»"],
		[Vector2(213,-96),0.,"Fra Lino","ferry",Color(.75,.8,.6),Color("4a3a2a"),"«Anche sotto la cenere c’è un seme. Ci vuole pazienza, e un po’ di fuoco.»"],
		[Vector2(219,-95),0.,"Isaura","mira",Color(.6,.7,1.1),Color("3a241c"),"«Guarda attraverso questa lente. Adesso guarda senza. È la seconda che conta.»"],
		[Vector2(224.4,-97),-1.6,"L’Ultimo","ferry",Color(.36,.3,.34),Color("9a948c"),"«Sono l’ultimo che lo insegna. Spero di restarlo.»"]]],
	["Borgo di sale",40,[
		[Vector2(-238,158),2.4,"Gavina","smith",Color(.8,.78,.74),Color("e0dcd8"),"«Qui il ferro arrugginisce in un mese. Quello che sai, no.»"],
		[Vector2(-232,158),3.1,"Zi’ Peppe","ferry",Color(.6,.75,.65),Color(1.7,1.7,1.7),"«Il sale tiene lontano il marcio. Il resto tocca a te.»"],
		[Vector2(-228,157),-2.8,"Ottilia","mira",Color(.8,.75,1.15),Color("c8c4c0"),"«Ho scritto tutto sul sale. Poi è piovuto. Per fortuna lo so a memoria.»"],
		[Vector2(-224,165),-1.6,"Il Creditore","ferry",Color(.34,.3,.36),Color("1c1618"),"«Tutti pagano. Tu almeno impari qualcosa.»"]]]]
var actors := {}
var talking := ""
var told := -1

static func at(g,row: Array) -> Vector3:
	return g.land.terra.on(row[0].x,row[0].y)

func open(g) -> bool:
	return not g.party and not g.spirit and not g.descent.level and not g.archive.inside(g) and not g.duel.trial and not g.raid.on() and g.path.vocation!=""

# The master within a few steps: [school, family], or nothing.
func near(g) -> Array:
	if open(g):
		for s in SCHOOLS.size():
			for f in 4:
				if g.near(at(g,SCHOOLS[s][2][f]),REACH):
					return [s,f]
	return []

# In a living village somebody often stops beside a master: within arm's reach
# the key is the master's, a step farther it is the neighbour's.
func first(g) -> bool:
	var who := near(g)
	if who.is_empty():
		return false
	var land = g.vite.here(g)
	return g.near(at(g,SCHOOLS[who[0]][2][who[1]]),ARM) or land==null or land.verb(g)==""

func verb(g) -> String:
	return "Impara" if first(g) else ""

func interact(g,alt: bool) -> bool:
	var who := near(g)
	if alt or not first(g):
		return false
	var row: Array = SCHOOLS[who[0]][2][who[1]]
	var actor = actors.get(who[0]*4+who[1])
	if actor:
		var way: Vector3 = g.hero.position-actor.position
		actor.rotation.y = atan2(-way.x,-way.z)
	Foley.play(g.land,"cloth",-8.,1.1)
	talking = row[6]
	g.CharacterSheet.open(g,PAGE)
	return true

# ------------------------------------------------------------- the lessons

static func family(p) -> int:
	return FAMILIES.find(p.page().group)

# The rank a master of this place can give now, 0 when there is none, and why.
static func lesson(p,slot: String,limit: int) -> Array:
	var now: int = p.rank(slot)
	if now>=Talents.GRADES.size():
		return [0,"Non c’è altro da imparare."]
	var need: int = maxi(Talents.GRADES[now],Talents.SPELLS[int(slot[3])]) if slot.begins_with("new") else Talents.GRADES[now]
	if need>limit:
		return [0,"Qui non lo insegnano: serve un maestro più lontano."]
	if p.level()<need:
		return [0,"Torna al livello %d."%need]
	return [now+1,""]

static func price(rank: int) -> int:
	return FEE[rank-1]

static func slots(p) -> Array:
	return Talents.SKILLS.filter(func(s): return s!="path" or p.spec!="")

# Whether a visit is worth the walk.
static func due(p,limit: int) -> int:
	return slots(p).filter(func(s): return lesson(p,s,limit)[0]>0).size() if p.vocation else 0

func learn(g,slot: String):
	var who := near(g)
	if who.is_empty() or who[1]!=family(g.path):
		return
	var next: int = lesson(g.path,slot,SCHOOLS[who[0]][1])[0]
	if next==0 or g.satchel.coins<price(next):
		return
	var before: Dictionary = g.path.skills.duplicate()
	g.satchel.coins -= price(next)
	g.path.skills[slot] = next
	if not g.save():
		g.path.skills = before
		g.satchel.coins += price(next)
	else:
		Foley.play(g.land,"echo",-6.,1.3)
		g.say("%s • Grado %d"%[title(g.path,slot),next] if next>1 else "Nuova magia • "+title(g.path,slot))
	g.refresh()
	g.CharacterSheet.open(g,PAGE)

static func title(p,slot: String) -> String:
	return Talents.called(p.vocation,slot,maxi(0,p.page().specs.keys().find(p.spec)))

static func plan(g,slot: String) -> Dictionary:
	var p = g.path
	var page: Dictionary = p.page()
	match slot:
		"open","burst":
			var b: Array = page.duel[slot]
			return {"icon":b[1],"tint":b[2],"title":b[0],"text":b[5],"cap":b[0]}
		"art0","art1": return page.arts[int(slot[3])]
		"path": return page.specs[p.spec].art
	return Talents.Spells.plan(p.vocation,int(slot[3]))

func draw(g,main: Control):
	var who := near(g)
	var p = g.path
	if who.is_empty():
		main.add_child(Folio.words("Qui non c’è nessun maestro.",19,"d2c9b8"))
		Folio.footer(g,PAGE,main)
		return
	var school: Array = SCHOOLS[who[0]]
	var row: Array = school[2][who[1]]
	var group: Array = Vocations.GROUPS[FAMILIES[who[1]]]
	var name_ := Folio.words("%s • %s"%[row[2],group[0]],23,Color(TINTS[who[1]]).lerp(Color("ffe7b8"),.5).to_html(false))
	name_.name = "Master"
	name_.add_theme_font_override("font",Emblem.BOLD)
	main.add_child(name_)
	main.add_child(Folio.words(row[6],18,"e9dcc2"))
	if who[1]!=family(p):
		var mine: Array = school[2][family(p)]
		main.add_child(Folio.words("Insegna a: %s."%", ".join(Vocations.group(FAMILIES[who[1]]).map(func(v): return Vocations.page(v).name)),17,"a99c88"))
		main.add_child(Folio.words("Per la tua classe cerca %s, a pochi passi da qui."%mine[2],19,"ffe9a8"))
		Folio.footer(g,PAGE,main)
		return
	var calm: bool = g.satchel.safe(g)
	var list := []
	var first := ""
	for slot in slots(p):
		var a := plan(g,slot)
		var now: int = p.rank(slot)
		var next := lesson(p,slot,school[1])
		var e := {"id":"Learn_"+slot,"icon":a.icon,"tint":a.tint,"caption":a.cap,"title":"%s   •   %s"%[a.title,"grado %d di 6"%now if now else "nuova magia"],"line":a.text,"locked":now==0 and next[0]==0,"pips":[now,Talents.GRADES.size()]}
		if next[0]:
			var cost := price(next[0])
			e.more = "Grado %d: danni e cure da +%d%% a +%d%%."%[next[0],roundi(Talents.GRADE*(now-1)*100.),roundi(Talents.GRADE*now*100.)] if now else "La userai con un tasto suo, accanto alle altre abilità."
			e.verb = "Impara • %d corone"%cost
			e.act = learn.bind(g,slot)
			e.off = g.satchel.coins<cost or not calm
			e.why = "Ti servono %d corone."%cost if calm else "Prima allontanati dai nemici."
			e.badge = "!"
			if not first:
				first = e.id
		else:
			e.more = next[1]
		list.append(e)
	main.add_child(Folio.words("Insegna fino al livello %d. Ogni grado rende più forte ciò che conosci già."%school[1],17,"a99c88"))
	Folio.row(g,PAGE,main,Folio.named(list),(76. if Folio.paired(g) else 78.)*Emblem.big,18)
	Folio.footer(g,PAGE,main,first)

# ------------------------------------------------------------- how it looks

func tick(g):
	var shown: bool = open(g) or g.path.vocation=="" and not g.spirit and not g.descent.level and not g.party
	for s in SCHOOLS.size():
		var gap: float = Vector2(g.hero.position.x,g.hero.position.z).distance_to(SCHOOLS[s][2][0][0])
		for f in 4:
			var key := s*4+f
			if gap<60. and shown and not actors.has(key):
				# One face a step: each takes a moment to make.
				actors[key] = body(g,SCHOOLS[s][2][f],f)
				return
			if actors.has(key):
				actors[key].visible = shown and gap<70.
	if not open(g):
		return
	var f := family(g.path)
	for s in SCHOOLS.size():
		if actors.has(s*4+f):
			var plate: Label3D = actors[s*4+f].get_node("Sign")
			plate.visible = due(g.path,SCHOOLS[s][1])>0
	# Said once at each level that opens a lesson.
	if told!=g.path.level():
		if told>=0 and g.path.level()>told and (g.path.level() in Talents.GRADES or g.path.level() in Talents.SPELLS):
			for s in SCHOOLS.size():
				if due(g.path,SCHOOLS[s][1]):
					g.say("%s ti può insegnare qualcosa di nuovo • %s"%[SCHOOLS[s][2][f][2],SCHOOLS[s][0]])
					break
		told = g.path.level()

func body(g,row: Array,f: int) -> Node3D:
	var actor: Node3D = g.land.body(at(g,row))
	actor.look = Look.attach(actor,row[3],row[4],"",row[5])
	actor.rotation.y = row[1]
	for spec in [["Plate",2.4,34,TINTS[f],"%s\nMaestro • %s"%[row[2],Vocations.GROUPS[FAMILIES[f]][0]],16.],["Sign",3.0,82,"ffce54","!",24.]]:
		var l := Label3D.new()
		l.name = spec[0]
		l.text = spec[4]
		l.position.y = spec[1]
		l.font_size = spec[2]
		l.outline_size = 9 if spec[0]=="Plate" else 15
		l.pixel_size = .0009 if spec[0]=="Plate" else .006
		l.fixed_size = spec[0]=="Plate"
		l.modulate = Color(spec[3])
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.visibility_range_end = spec[5]
		actor.add_child(l)
	actor.get_node("Sign").hide()
	return actor
