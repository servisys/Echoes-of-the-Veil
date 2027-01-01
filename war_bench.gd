extends "res://war_yard.gd"

# ?prova=banco, or Opzioni, Combattimento, Banco di prova: always the same three
# enemies, for the three classes on which the tactical rules are tried. Fight
# once running and pressing everything, once thinking, and look at the columns
# of the last page side by side. Nothing is saved.
const Report = preload("res://war_report.gd")
const Pages = preload("res://war_pages.gd")
const Road = preload("res://lapidi.gd")
const SPOT := Vector3(0,0,-92)
const START := Vector3(0,0,-76)
const LEVEL := 10
# How each of the three fights, in the words of whoever has never tried.
const WHO := {
	"guerriero":["Para, rispondi, finisci","Un solo nemico alla volta ti viene addosso. Colpisci con Scudata; quando prepara un colpo premi Parata a fine barra: perde l’equilibrio, e Affondo lo finisce."],
	"mago":["Tre glifi, poi Lancia","Scrivi tre glifi e premi Lancia, da fermo. Tre di Fuoco feriscono molto, tre di Gelo bloccano chi ti è addosso. Tieni Specchio per la Lancia d’ombra."],
	"negromante":["Gli altri combattono per te","Hai due servitori: il Guardiano prende i colpi, la Lama ferisce. Assalto li manda sul nemico scelto. Se uno guarda te, Provoca lo gira sul Guardiano. Cerchia ferma i colpi diretti a te."]}
# kind, duty, part of its usual life, name
const TRIO := [
	[Husk.HUSK,Tactics.BRUTE,.9,"Combattente"],
	[Husk.HUSK,Tactics.CAST,.72,"Incantatore"],
	[Husk.MOURNER,Tactics.HEAL,.9,"Guaritore"]]
# Far enough apart to be told from one another, and clear of the thumb.
const PLACES := [Vector3(0,0,1.5),Vector3(-4.5,0,-4.),Vector3(3.5,0,-6.)]
# The fights of this sitting, for the page that compares them.
static var tries: Array = []

# Who goes along, chosen on the page before the fight.
var along := []
var who_ := "guerriero"
func pick(g,who: String,lv: int,again_:=true):
	who_ = who
	super.pick(g,who,lv,again_)

# The bots count by themselves and want no pages.
var quiet := false
var over := false

func welcome(g):
	var rows := []
	for id in WHO:
		rows.append([d.Lore.Vocations.page(id).name+"\n"+WHO[id][0],brief.bind(g,id)])
	if tries: rows.append(["I tuoi tentativi\nRivedi il confronto",Report.open.bind(g,self)])
	if Road.chosen: rows.append(["Torna al gioco\nAl tuo personaggio",Pages.leave.bind(g)])
	g.land.road.sheet(g,"BANCO DI PROVA","Un Combattente, un Incantatore e un Guaritore: sempre gli stessi, per provare le tre classi. Con chi vuoi combattere?",rows)

func brief(g,id: String):
	who_ = id
	var rule: String = "Tocca un nemico per sceglierlo. Le magie stanno nelle caselle in basso: tieni premuta una casella per spostarle. Un riquadro in alto dice l’unica cosa urgente, quando c’è: puoi anche toccarlo." if g.skin.arranged==1 else "Scegli il nemico con un clic o con Tab. Le magie stanno nelle caselle in basso: trascinale dove vuoi, o apri Magie. Un riquadro in alto dice l’unica cosa urgente, quando c’è."
	g.land.road.sheet(g,d.Lore.Vocations.page(id).name.to_upper(),WHO[id][1]+"\n\n"+rule,[
		["Comincia",start_.bind(g,id,[])],["Comincia in gruppo\nCon Ilde, che cura, e Nerio, che colpisce",start_.bind(g,id,["ilde","nerio"])],["Altra classe",welcome.bind(g)]])

func start_(g,id: String,band: Array):
	along = band
	pick(g,id,LEVEL)

# Opzioni, Combattimento, while one is here.
func pause(g):
	var rows := [["Continua",g.close],["Ricomincia lo scontro",again.bind(g)],["Cambia classe",welcome.bind(g)],["Cosa vedi",Pages.looks.bind(g,pause.bind(g))]]
	if Road.chosen: rows.append(["Torna al gioco",Pages.leave.bind(g)])
	g.land.road.sheet(g,"BANCO DI PROVA","Lo scontro è fermo. Se ricominci, questo tentativo non viene contato.",rows)

func again(g):
	g.close()
	restart(g)

func restart(g,_done:=0):
	super.restart(g,0)
	g.hero.position = START
	d.clock = 0.
	d.casting = {}
	d.company = along.duplicate()
	over = false
	d.ledger.clear()
	# As on the road, a Necromancer does not arrive alone.
	if d.heart and who_=="negromante" and d.heart_of==who_:
		for id in ["guardiano","lama"]: d.heart.raise(id)

func place(g,_p: int):
	for i in TRIO.size():
		var plan: Array = TRIO[i]
		var foe := Husk.new(g.land,FIRST+i,plan[0],SPOT+PLACES[i],i)
		foe.enlisted = true
		foe.duty = plan[1]
		foe.vital = int((100 if plan[0]!=Husk.MOURNER else 85)*plan[2])
		foe.title = plan[3]
		if foe.duty==Tactics.BRUTE:
			Tactics.bear(foe)
			foe.plate_.hide()
		enter(g,foe,0,1.)
		foe.leash = 90.

# They are one group: who wakes one wakes them all. How many of them press at
# once is decided by combat_director.gd, here as in the open world.
func tick(g):
	var list: Array = g.foes.values().filter(func(f): return f.get_meta("yard",-1)==0)
	if list.any(func(f): return f.alert):
		for f in list: f.alert = true

func fell(g,foe):
	if foe.get_meta("yard",-1)<0 or g.foes.values().any(func(f): return f.get_meta("yard",-1)==0):
		return
	beaten.append(0)
	ended(g,true,"")

func lost(g,by: String):
	d.falls += 1
	if quiet:
		return
	g.health = 1
	ended(g,false,by)

func ended(g,won: bool,by: String):
	if quiet or over:
		return
	over = true
	var n: Dictionary = d.ledger.n
	tries.append(n.duplicate())
	tries[-1].merge({"class":who_,"won":won,"by":by,"time":n.kept,"wasted":d.ledger.wasted(),"wounds":d.ledger.by.duplicate(),"why":d.ledger.why.duplicate()})
	if won:
		g.get_tree().create_timer(1.6).timeout.connect(func():
			if is_instance_valid(g) and over and not g.panel: Report.open(g,self))
	else:
		restart(g)
		Report.open(g,self)

func next() -> int: return 0
func target(_g) -> Vector3: return SPOT

func guide(g,q) -> String:
	var tip := "Raggiungi i tre nemici"
	if over: tip = "Scontro finito"
	elif d.fighting: tip = "Tocca un nemico o la barra in alto per cambiare bersaglio" if g.skin.arranged==1 else "Tab o un clic per cambiare bersaglio"
	return q.step(g,"Banco di prova • "+d.Lore.Vocations.page(who_).name,target(g),60. if d.fighting or over else 0.,tip,tip,[],"Batti prima chi cura. Interrompi la Lancia d’ombra. Difenditi dai colpi grandi.")
