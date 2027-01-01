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
	"guerriero":["Para, rispondi, finisci","Colpisci con Scudata. Quando si accende Parata, premila: il nemico perde l’equilibrio. Quando si accende Affondo, finiscilo."],
	"mago":["Tre glifi, poi Lancia","Scrivi tre glifi e premi Lancia, da fermo. Tre di Fuoco feriscono molto. Tre di Gelo bloccano chi ti è addosso."],
	"negromante":["Gli altri combattono per te","Evoca alza un servitore, da fermo. Assalto li manda tutti sul nemico scelto. Cerchia li mette davanti a te quando arriva un colpo grande."]}
# kind, duty, part of its usual life, name
const TRIO := [
	[Husk.HUSK,Tactics.BRUTE,.9,"Combattente"],
	[Husk.HUSK,Tactics.CAST,.72,"Incantatore"],
	[Husk.MOURNER,Tactics.HEAL,.9,"Guaritore"]]
# Far enough apart to be told from one another, and clear of the thumb.
const PLACES := [Vector3(0,0,2.5),Vector3(-5.,0,-5.),Vector3(1.5,0,-8.)]
# They come forward one at a time: seconds of fight before each of them. Who is
# struck first comes at once.
const COMES := [0.,12.,26.]
# The fights of this sitting, for the page that compares them.
static var tries: Array = []

# Three at once are met by who still has to learn the class: a few mistakes are
# allowed, not a whole fight of them. The servants already take their share for
# the Necromancer. Measured with tests/anti_spam.gd.
const BITE := {"guerriero":.48,"mago":.38,"negromante":1.45}
# With one key to raise them all the servants are easily replaced: here they
# fall as quickly as whoever wastes them deserves.
const WEAR := 5.
const WEAR_ALL := 4.
# The one spell that must be broken: four seconds to see it, and it hurts who
# lets it through. Without it the same keys over and over would be enough.
const GRAVE := {"guerriero":1.5,"mago":5.,"negromante":2.6}
# The same for a whole hand of abilities, with which there is more to answer.
const KEEN := {"mago":1.55,"negromante":1.3}

var joined := 0.
# Who goes along, chosen on the page before the fight.
var along := []
var who_ := "guerriero"
func pick(g,who: String,lv: int,again_:=true):
	bite = BITE[who]
	wear = 1.
	grave = GRAVE[who]
	wear = WEAR if d.sparse==1 else WEAR_ALL
	if d.sparse!=1: bite *= KEEN.get(who,1.)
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
	g.land.road.sheet(g,"BANCO DI PROVA","Tre nemici, uno alla volta. Con chi vuoi combattere?",rows)

func brief(g,id: String):
	who_ = id
	var rule: String = "Tocca un nemico per sceglierlo. Le magie stanno nelle caselle in basso: tieni premuta una casella per spostarle." if g.skin.arranged==1 else "Scegli il nemico con un clic o con Tab. Le magie stanno nelle caselle in basso: trascinale dove vuoi, o apri Magie. Interrompi vale solo su chi hai scelto mentre lancia, e a vuoto si spreca."
	g.land.road.sheet(g,d.Lore.Vocations.page(id).name.to_upper(),WHO[id][1]+"\n\n"+rule,[
		["Comincia",start_.bind(g,id,[])],["Comincia in gruppo\nCon Ilde, che cura, e Nerio, che colpisce",start_.bind(g,id,["ilde","nerio"])],["Altra classe",welcome.bind(g)]])

func start_(g,id: String,band: Array):
	along = band
	pick(g,id,LEVEL)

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
	d.company = along.duplicate()
	joined = 0.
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

# The first one begins, the others come forward after him.
func tick(g):
	var list: Array = g.foes.values().filter(func(f): return f.get_meta("yard",-1)==0)
	if not list.any(func(f): return f.alert):
		joined = 0.
		return
	joined += g.get_physics_process_delta_time() if not quiet else 1./30.
	for f in list:
		var late: float = COMES[clampi(f.key-FIRST,0,2)]
		# With the one before him fallen there is no reason to wait.
		if joined>=late or list.size()<=TRIO.size()-clampi(f.key-FIRST,0,2): f.alert = true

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
