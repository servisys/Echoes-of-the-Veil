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
	"guerriero":["Aspetta il colpo e rispondi","Scudata riempie la Furia. Quando un nemico sta per colpire premi Parata: se riesce si accende il Contrattacco e lui perde Equilibrio. A Equilibrio finito usa Affondo. Guardia alta è per quando i colpi sono troppi."],
	"mago":["Prepara la formula, poi fermati","Scrivi tre glifi camminando, poi fermati e premi Lancia: la mescolanza decide l’incanto. Tre di Gelo bloccano chi ti è addosso, Forma d’agnello toglie un nemico di mezzo. Da vicino ti fai male: tieni le distanze."],
	"negromante":["Comanda chi combatte per te","Evoca da fermo: il Guardiano attira i colpi, lo Spettro indebolisce, le Lame feriscono. Assalto li manda tutti sul bersaglio. Cerchia li stringe intorno a te prima di un colpo grande. L’Essenza spesa male lascia soli."]}
# kind, duty, part of its usual life, name
const TRIO := [
	[Husk.HUSK,Tactics.BRUTE,1.,"Combattente"],
	[Husk.HUSK,Tactics.CAST,.8,"Incantatore"],
	[Husk.MOURNER,Tactics.HEAL,1.,"Guaritore"]]
const PLACES := [Vector3(0,0,2.5),Vector3(-3.4,0,-2.6),Vector3(3.4,0,-3.4)]
# The fights of this sitting, for the page that compares them.
static var tries: Array = []

# Three at once are met by who still has to learn the class: a few mistakes are
# allowed, not a whole fight of them. The servants already take their share for
# the Necromancer. Measured with tests/anti_spam.gd.
const BITE := {"guerriero":.48,"mago":.48,"negromante":1.05}

var joined := false
var who_ := "guerriero"
func pick(g,who: String,lv: int,again_:=true):
	bite = BITE[who]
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
	g.land.road.sheet(g,"BANCO DI PROVA","Tre nemici. Prova premendo tutto, poi ragionando: alla fine confronti i tentativi.",rows)

func brief(g,id: String):
	who_ = id
	g.land.road.sheet(g,d.Lore.Vocations.page(id).name.to_upper(),WHO[id][1]+"\n\nPer tutti: %s Interrompi vale solo su chi hai scelto mentre lancia, e a vuoto si spreca. Un solo tonico per scontro."%("tocca un nemico per sceglierlo, oppure la sua barra in alto per passare al prossimo." if g.skin.arranged==1 else "scegli il bersaglio con un clic o con Tab."),[
		["Comincia",pick.bind(g,id,LEVEL)],["Altra classe",welcome.bind(g)]])

# Opzioni, Combattimento, while one is here.
func pause(g):
	var rows := [["Continua",g.close],["Ricomincia lo scontro",again.bind(g)],["Cambia classe",welcome.bind(g)]]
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
	d.company = []
	joined = false
	over = false
	d.ledger.clear()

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

# Three who fight together: whoever sees the hero calls the others.
func tick(g):
	var list: Array = g.foes.values().filter(func(f): return f.get_meta("yard",-1)==0)
	if list.any(func(f): return f.alert) and not joined:
		for f in list: f.alert = true
	joined = list.any(func(f): return f.alert)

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
	tries.append({"class":who_,"won":won,"by":by,"time":n.kept,"hurt":n.hurt,"healed":n.healed,"cuts":n.cuts,"through":n.through,"wasted":d.ledger.wasted(),"invalid":n.invalid,"broken":n.broken,"moved":n.moved,"wounds":d.ledger.by.duplicate(),"why":d.ledger.why.duplicate()})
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
