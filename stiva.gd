extends RefCounted

# The hold of Saverna's ship and the fight for the sea kept in it.
const Husk = preload("res://husk.gd")
const Foley = preload("res://foley.gd")
const Scene = preload("res://stiva_scena.gd")
const Look = preload("res://champion.gd")
const Coast = preload("res://mare_scena.gd")
const C := Scene.C
const FIRST := 8500
const TWIN := 8520
const HELPER := 8530
const HELM := 8600
const CREWS := [[Husk.REFLECTION,Husk.REFLECTION],[Husk.REFLECTION,Husk.HARPOONER,Husk.REFLECTION]]
# Shares of life at which she raises the tide, and what it takes from whoever
# is still on the floor.
const TIDES := [.7,.36]
const WAVE := 42
const RISE := 4.4
const OPEN := 3.6
const RETURN := 1
const KEEP := 2
const SHARE := 3
const ENDINGS := ["","Il mare restituito","Il mare custodito","Il mare diviso"]
const GIFTS := [{},{"cura":5},{"difesa":2},{"colpo":2,"eco":3}]
const GIFT_TEXT := ["","Cura +5 per ogni nemico","Difesa +2","Colpo +2 ed Eco +3"]
var glass := 0
var cleared := 0
var tides := 0
# Seconds until the wave, negative when the floor is quiet.
var tide := -1.
var level := 0.
var saverna: Node3D
var spoken := false
var warned := 0.
var scene := Scene.new()
var ripples := {}

func store(data):
	data.set_value("stiva","glass",glass)

func restore(data):
	var n = data.get_value("stiva","glass",0)
	n = clampi(n,0,7) if n is int else 0
	# Sluices open in order.
	glass = 7 if n==7 else (3 if n&3==3 else n&1)

func clear(g):
	cleared = 0
	tides = 0
	tide = -1.
	spoken = false
	for key: int in ripples:
		if is_instance_valid(ripples[key]):
			ripples[key].queue_free()
	ripples.clear()
	if saverna and g.sea.step!=g.sea.CHOICE and not (g.sea.step==g.sea.DONE and g.sea.ending==KEEP):
		saverna.queue_free()
		saverna = null

# ---------------------------------------------------------------- fighting

# A figure that lives under the water. The blade finds it only when it rises.
func immerse(g,f,down: bool):
	if f.sunk==down:
		return
	f.sunk = down
	f.actor.look.visible = not down
	if not ripples.has(f.key) or not is_instance_valid(ripples[f.key]):
		var mark := MeshInstance3D.new()
		var quad := PlaneMesh.new()
		quad.size = Vector2(2.6,2.6)
		mark.mesh = quad
		mark.material_override = eddy()
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.actor.add_child(mark)
		mark.position.y = .06
		ripples[f.key] = mark
	ripples[f.key].visible = down
	if not down:
		f.actor.look.position.y = -1.5
		g.impact.sparks(g.land,f.actor.position+Vector3.UP*.3,Color("8af0d8"))
		Foley.at(g.land,f.actor.position,"gush",-9.,1.3)

static var swirl: ShaderMaterial
static func eddy() -> ShaderMaterial:
	if not swirl:
		swirl = ShaderMaterial.new()
		swirl.shader = preload("res://ripple.gdshader")
	return swirl

static var film: ShaderMaterial
static func wet(look):
	if not film:
		film = ShaderMaterial.new()
		film.shader = preload("res://ghost.gdshader")
		film.set_shader_parameter("tint",Color("2f9c86"))
	for mesh: MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
		mesh.material_overlay = film
	look.set_meta("ghost",true)

func surface(dt: float,f):
	var look = f.actor.look
	look.position.y = move_toward(look.position.y,0.,dt*3.6)

# Called for every reflection, wherever it is.
func breathe(g,dt: float):
	for f in g.foes.values():
		if not f is Husk or f.kind!=Husk.REFLECTION:
			continue
		if f.sunk:
			if f.wind>0. or f.root>.3:
				immerse(g,f,false)
		else:
			surface(dt,f)
			if f.wind<=0. and f.root<=0. and f.wait<.2:
				immerse(g,f,true)
				f.wait = 1.1

func struck(g,z: int,special: bool,damage: int) -> int:
	var f = g.foes[z]
	if f.kind==Husk.REFLECTION and f.sunk:
		if special:
			# The Echo reaches under the water and pulls it out.
			immerse(g,f,false)
			f.wait = 2.4
			return maxi(1,damage/2)
		if warned<=0.:
			warned = 5.
			g.say("È sotto l’acqua • Aspetta che esca, o tiralo su con Eco")
		return mini(1,g.remaining[z]-1)
	if z==HELM:
		if tide>0.:
			return mini(1,g.remaining[z]-1)
		# She is never killed by the last blow: she kneels.
		return mini(damage,g.remaining[z]-1)
	return damage

func twin(g):
	var f = g.sea.foe(g,TWIN,Husk.TWIN,C+Scene.GLASSES[2]+Vector3(2.6,0,.4))
	f.actor.look.outfit(g)
	f.school = clampi(g.path.job,0,5)
	wet(f.actor.look)
	f.alert = true
	f.wait = 1.3
	g.impact.sparks(g.land,f.actor.position+Vector3.UP,Color("8af0d8"))
	Foley.play(g.land,"gush",-3.,.8)
	g.say("Dallo specchio esci tu • Combatte con il tuo mestiere")

func tick(g,dt: float,here: bool):
	warned = maxf(0.,warned-dt)
	breathe(g,dt)
	if not here:
		return
	flood(g,dt)
	for i in 3:
		var goal := -3.6 if glass&(1<<i) else 0.
		scene.sluices[i].position.y = move_toward(scene.sluices[i].position.y,goal,dt*1.6)
	if saverna and saverna.look:
		var look = saverna.look
		if g.sea.step==g.sea.CHOICE:
			if look.player.current_animation_position<.62:
				look.player.advance(minf(dt,.62-look.player.current_animation_position))
		else:
			look.play("Wait" if look.player.has_animation("Wait") else "Idle",.4)
			look.player.advance(dt)
	if g.spirit:
		return
	if glass<7:
		var room := 0 if not glass&1 else (1 if not glass&2 else 2)
		if g.hero.position.z-C.z<Scene.GLASSES[room].z+13. and not cleared&(1<<room):
			if room==2:
				if not g.foes.has(TWIN):
					twin(g)
			else:
				for j in CREWS[room].size():
					var key: int = FIRST+room*10+j
					if g.foes.has(key) or fallen_in(room).has(key):
						continue
					var side := -1. if j%2 else 1.
					var f = g.sea.foe(g,key,CREWS[room][j],C+Vector3(side*(1.6+j*.7),0,Scene.GLASSES[room].z+1.+j*1.3))
					f.alert = true
					f.wait = .6+.7*j
	elif g.sea.step==g.sea.HELM:
		duel(g,dt)

var dead := {}
func fallen_in(room: int) -> Dictionary:
	return dead.get(room,{})

func duel(g,dt: float):
	var near: bool = g.hero.position.distance_to(C+Scene.HEART)<Scene.RADIUS+1.
	if not g.foes.has(HELM):
		if not near:
			return
		if saverna:
			saverna.queue_free()
			saverna = null
		tides = 0
		tide = -1.
		var f = g.sea.foe(g,HELM,Husk.HELM,C+Scene.HEART+Vector3(0,0,-2.5))
		f.alert = true
		f.wait = 1.8
		helm_wheel(f.actor)
		g.say("Saverna • «Nove anni che tengo il timone. Non lo lascio a te.»")
		Foley.play(g.land,"bell",0.,.38)
		return
	var f = g.foes[HELM]
	if tide>0.:
		var before := tide
		tide -= dt
		f.root = maxf(f.root,.2)
		if before>1.6 and tide<=1.6 and not Scene.dry(g.hero.position-C):
			g.say("La marea arriva • Sulle casse, adesso!")
		if tide<=0.:
			crash(g,f)
		return
	if tides<TIDES.size() and g.remaining[HELM]<=f.vital*TIDES[tides] and g.remaining[HELM]>f.vital*.07:
		tides += 1
		tide = RISE
		f.stagger()
		f.root = RISE
		g.say("Saverna • «Alta marea.»   Sali su una cassa illuminata")
		Foley.play(g.land,"bell",2.,.45)
		for i in tides:
			var a := PI*(i+.5)
			var r = g.sea.foe(g,HELPER+tides*2+i,Husk.REFLECTION,C+Scene.HEART+Vector3(sin(a)*8.,0,cos(a)*3.))
			r.alert = true
			r.wait = RISE+1.5+i
		return
	if g.remaining[HELM]<=maxi(1,int(f.vital*.03)):
		kneel(g)

# The wave passes. Crates are the only dry place.
func crash(g,f):
	tide = -1.
	g.impact.play(g.land,3)
	Foley.play(g.land,"gush",2.,.5)
	for i in 6:
		var a := TAU*i/6.
		g.impact.sparks(g.land,C+Scene.HEART+Vector3(sin(a)*6.,.6,cos(a)*6.),Color("bff7ea"))
	if not Scene.dry(g.hero.position-C):
		f.surge = WAVE
	f.root = OPEN
	var crew: Array = g.sea.town.NAMES
	g.say(("«%s!»   Mani dall’acqua la tengono ferma. Colpisci ora"%crew[(tides-1)%3].get_slice(",",0)) if g.sea.town.done&4 else "Il mare la lascia senza fiato • Colpisci ora")

func flood(g,dt: float):
	var goal := 0.
	if tide>0.:
		goal = smoothstep(RISE,.0,tide)
	level = move_toward(level,goal,dt*(3. if goal>level else .9))
	scene.bilge.position.y = .035+level*.62
	g.sea.scene.water.set_shader_parameter("swell",level)
	for sign_ in scene.beacons:
		sign_.visible = tide>0.

func kneel(g):
	var f = g.foes[HELM]
	g.foes.erase(HELM)
	g.remaining.erase(HELM)
	for key in g.foes.keys():
		if key>=HELPER and key<HELM:
			g.land.road.remove(g,key)
	f.warning.hide()
	saverna = f.actor
	saverna.threatened = false
	saverna.look.play("Death",.15,0.)
	g.clear_attacks()
	g.sea.step = g.sea.CHOICE
	g.path.renown += 6
	g.heal(100)
	g.impact.play(g.land,2)
	g.say("Saverna • «Il timone… è tuo. Non so più da che parte girarlo.»   Fama +6")
	g.land.road.spoils(g,f.actor.position+Vector3(0,0,2.5),2,1.,60)
	g.refresh()
	g.save()

func fell(g,key: int,at: Vector3):
	if key==TWIN:
		cleared |= 4
		g.path.renown += 2
		g.say("Il riflesso si scioglie • Spezza l’ultimo specchio")
		g.land.road.spoils(g,at,1,g.loot.SOME,18)
	elif key>=HELPER:
		g.land.road.spoils(g,at,0,g.loot.SCANT,3)
	else:
		var room := (key-FIRST)/10
		if not dead.has(room):
			dead[room] = {}
		dead[room][key] = true
		g.land.road.spoils(g,at,0,g.loot.CHANCE,4+randi()%5)
		if dead[room].size()==CREWS[room].size():
			cleared |= 1<<room
			dead.erase(room)
			g.say("Lo specchio è rimasto solo • Spezzalo")

# ----------------------------------------------------------------- talking

func glass_near(g) -> int:
	for i in 3:
		if not glass&(1<<i) and cleared&(1<<i) and g.near(C+Scene.GLASSES[i],3.):
			return i
	return -1

func verb(g) -> String:
	if g.near(C+Scene.ENTRY,2.3):
		return "Scendi"
	if glass_near(g)>=0:
		return "Spezza"
	if saverna and not g.foes.has(HELM) and g.near(saverna.position,3.2):
		return "Decidi" if g.sea.step==g.sea.CHOICE else "Parla"
	return ""

func interact(g):
	if g.near(C+Scene.ENTRY,2.3):
		g.sea.travel(g,g.sea.town.C+g.sea.town.Scene.QUAY+Vector3(0,0,1.6),PI)
		return
	var i := glass_near(g)
	if i>=0:
		smash(g,i)
	elif g.sea.step==g.sea.CHOICE:
		choose(g)
	else:
		g.land.road.sheet(g,"SAVERNA","Tiene il timone con due dita, come si tiene la mano a chi dorme.\n\n«Trentuno. Li ho contati anche stamattina. Dormono bene.»\n\n«A volte uno di loro sorride, e l’acqua, da qualche parte, si alza di un dito. Lo senti anche tu, a valle?»",[["Lasciala al suo mare",g.close]])

func smash(g,i: int):
	glass |= 1<<i
	Foley.at(g.land,C+Scene.GLASSES[i],"sever",2.,.8)
	Foley.play(g.land,"gush",0.,.7)
	for j in 4:
		g.heft.spray(g.land,C+Scene.GLASSES[i]+Vector3.UP*(.6+j*.6),Vector3(1. if Scene.GLASSES[i].x<0. else -1.,.4,sin(j*2.)),Color("8af0d8"),true)
	g.impact.play(g.land,2)
	if glass==7:
		g.sea.step = g.sea.HELM
		g.path.renown += 1
	g.refresh()
	g.save()
	g.say(["L’acqua cala di un palmo • La prima chiusa si apre","Da sotto, qualcuno batte tre colpi • La seconda chiusa si apre","L’ultima chiusa si apre • Davanti a te c’è il mare, in piedi"][i])

func choose(g):
	g.land.road.sheet(g,"SAVERNA, LA NOCCHIERA","Il cappuccio è caduto. Sotto c’è una donna stanca, con le mani rovinate dal timone.\n\n«Ho chiesto al mare di ridarmeli. Lui non sa ridare: sa solo venire. È venuto tutto, e loro dentro. Se lo lascio, li perdo due volte.»\n\nLa ruota gira piano, da sola. Aspetta una mano.",
		[["Restituisci il mare",confirm.bind(g,RETURN)],["Lascia il mare a Saverna",confirm.bind(g,KEEP)],["Dividi il mare con la marea",confirm.bind(g,SHARE)],["Pensaci ancora",g.close]])

func confirm(g,which: int):
	g.land.road.sheet(g,ENDINGS[which].to_upper(),["",
		"L’acqua tornerà sulla riva, e l’equipaggio andrà dove vanno i marinai. Le statue si scioglieranno. Secca dovrà imparare a galleggiare.\n\nÈ una scelta definitiva.",
		"La riva resterà asciutta e Secca al sicuro. Saverna veglierà sui suoi, da sola, finché vorrà.\n\nÈ una scelta definitiva.",
		"Il mare verrà la mattina e se ne andrà la sera. Una metà per i vivi, una metà per chi dorme là dentro.\n\nÈ una scelta definitiva."][which],
		[[["","Gira la ruota fino in fondo","Rimettile la mano sul timone","Girate la ruota insieme"][which],seal.bind(g,which)],["Torna indietro",choose.bind(g)]])

func seal(g,which: int):
	g.sea.ending = which
	g.sea.step = g.sea.DONE
	g.sea.tracked = false
	g.path.renown += 10
	g.satchel.coins = mini(9999,g.satchel.coins+120)
	g.impact.play(g.land,3)
	Foley.play(g.land,"bell",4.,.5)
	if which!=KEEP and saverna:
		saverna.queue_free()
		saverna = null
	g.refresh()
	g.save()
	g.view()
	var roll_: String = "\n\nLe dici i nomi del foglio. Li ripete tutti e trentuno, senza sbagliarne uno." if g.sea.town.done&4 else ""
	g.land.road.sheet(g,ENDINGS[which].to_upper(),["",
		"La ruota gira, e gira, e gira."+roll_+"\n\nIl muro d’acqua si piega come chi si inginocchia, e passa. Non fa male. Per un istante, accanto a te, passano anche loro, e uno si tocca il berretto.\n\nSaverna va con lui.",
		"Le chiudi le dita sul legno."+roll_+"\n\n«Allora posso?» chiede. È la prima volta che chiede invece di comandare.\n\nLa luce verde si fa dorata. Il mare, intorno, smette di premere.",
		"Quattro mani su una ruota sola."+roll_+"\n\nMetà del mare scivola via, con un sospiro. L’altra metà resta, bassa, tranquilla. «Mattina e sera» dice Saverna. «Così li saluto e li ritrovo.»\n\nScende a terra. Zoppica. Non se lo ricordava."][which]+"\n\nIl tuo dono: "+GIFT_TEXT[which]+"   •   Fama +10   •   120 corone",
		[["Torna sulla riva",homecoming.bind(g)]])

func homecoming(g):
	g.sea.travel(g,Coast.C+Coast.GATE+Vector3(0,0,3.),PI)
	g.health = 100
	g.land.road.sheet(g,"LA RIVA, DOPO",["",
		"Il mare è tornato, e arriva alle caviglie. Domani arriverà alle ginocchia, dice Tullio, e poi si vedrà.\n\nLe statue non ci sono più. Dove stava ognuna, l’acqua fa un piccolo giro su se stessa.",
		"La riva è asciutta come sempre. Ma la luce, laggiù, ha cambiato colore, e Tullio l’ha salutata con la mano.\n\nQualcuno, a Secca, ha appeso i panni sulla scala della nave.",
		"L’acqua viene e va, sottile, come un respiro. Tullio segna le ore sul muro del faro. È già in ritardo di dodici minuti ed è felicissimo."][g.sea.ending]+"\n\nIL MARE SENZA ACQUA   •   Fine\n%s"%ENDINGS[g.sea.ending],[["Continua",g.close]])

# ---------------------------------------------------------------- guidance

func target(g) -> Vector3:
	for key in g.foes:
		if key>=TWIN and key<=HELM and key<HELPER or key==HELM:
			return g.foes[key].actor.position
	if tide>0.:
		return refuge(g)
	for i in 3:
		if not glass&(1<<i):
			return C+Scene.GLASSES[i]
	if g.sea.step==g.sea.DONE:
		return C+Scene.ENTRY
	return saverna.position if saverna else C+Scene.HEART

func refuge(g) -> Vector3:
	var best := INF
	var spot := Vector3.ZERO
	for rock: Vector3 in Scene.ROCKS:
		var gap: float = g.hero.position.distance_to(C+rock)
		if gap<best:
			best = gap
			spot = C+rock
	return spot

func guide(g,q):
	var combat = preload("res://combat_guide.gd")
	if tide>0.:
		var safe := Scene.dry(g.hero.position-C)
		return q.step(g,"Alta marea",refuge(g),1.1,"Sali sulla cassa illuminata","Al sicuro • Resta sulla cassa",[],"Quando la marea si rompe, Saverna resta scoperta." if safe else "Solo le casse restano fuori dall’acqua.")
	if g.sea.step==g.sea.DONE:
		return q.step(g,"La nave di Saverna",C+Scene.ENTRY,2.2,"La scala riporta a Secca","T Scendi",[KEY_E],ENDINGS[g.sea.ending]+".")
	if g.sea.step==g.sea.CHOICE:
		return q.step(g,"La Nocchiera",target(g),3.,"Torna da Saverna","T Decidi la sorte del mare",[KEY_E],"La scelta cambia la riva per sempre. Puoi scendere, parlare con chi vuoi e tornare.")
	var i := glass_near(g)
	if i>=0:
		return q.step(g,"Specchi • %d/3"%g.sea.town.bits(glass),C+Scene.GLASSES[i],2.9,"","T Spezza lo specchio",[KEY_E],"Ogni specchio tiene chiusa una paratia.")
	if g.sea.step==g.sea.HELM:
		return combat.describe(q,g,"La Nocchiera",target(g),"Scendi dov’è tenuto il mare","Due falciate di seguito, un getto dritto, un anello, un colpo a terra. Quando chiama la marea, sali su una cassa illuminata: dopo l’onda resta scoperta.")
	return combat.describe(q,g,"Specchi • %d/3"%g.sea.town.bits(glass),target(g),"Raggiungi lo specchio d’acqua","I riflessi camminano sotto l’acqua, dove la lama non arriva. Togliti dal cerchio e colpiscili mentre sono fuori. Eco li tira su.")

# ---------------------------------------------------------------- the place

# The ship's wheel she never let go, carried on her back.
static var wheel: ArrayMesh
static func helm_mesh() -> ArrayMesh:
	if not wheel:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var tone := Color(1.05,.8,.55)
		for ring in [[.62,.09],[.16,.13]]:
			for i in 20:
				var a := TAU*i/20.
				var b := TAU*(i+1)/20.
				Coast.beam_box(st,Vector3(sin(a),cos(a),0)*ring[0],Vector3(sin(b),cos(b),0)*ring[0],ring[1],.09,tone,Vector3.BACK)
		for i in 8:
			var a := TAU*i/8.
			Coast.beam_box(st,Vector3(sin(a),cos(a),0)*.12,Vector3(sin(a),cos(a),0)*.92,.055,.06,tone*Color(1.15,1.15,1.15))
		st.generate_normals()
		wheel = st.commit()
	return wheel

static var rudder: ArrayMesh
static func rudder_mesh() -> ArrayMesh:
	if not rudder:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		Coast.beam_box(st,Vector3(0,-.8,0),Vector3(0,1.5,0),.07,.07,Color(.6,.45,.36))
		for i in 4:
			Coast.beam_box(st,Vector3(0,.75+.03*i,-.05+i*.1),Vector3(0,1.75-.09*i,-.05+i*.1),.105,.05,Color(.75,.62,.5)*(1. if i%2 else .85),Vector3.RIGHT)
		for y in [.95,1.4]:
			Coast.beam_box(st,Vector3(0,y,-.12),Vector3(0,y,.34),.09,.075,Color(1.2,1.2,1.25))
		st.generate_normals()
		rudder = st.commit()
	return rudder

func helm_wheel(actor: Node3D):
	var hook := BoneAttachment3D.new()
	actor.look.skeleton.add_child(hook)
	hook.bone_name = "spine_03"
	var item := MeshInstance3D.new()
	item.mesh = helm_mesh()
	item.set_meta("shown",true)
	item.material_override = preload("res://mare.gd").iron()
	actor.add_child(item)
	item.position = Vector3(0,1.42,.34)
	hook.free()

func populate(g):
	if saverna or g.sea.step not in [g.sea.CHOICE,g.sea.DONE] or g.sea.step==g.sea.DONE and g.sea.ending!=KEEP:
		return
	var f = Husk.new(g.land,HELM,Husk.HELM,C+Scene.HEART+Vector3(0,0,-2.5),1)
	f.warning.hide()
	saverna = f.actor
	saverna.threatened = false
	saverna.rotation.y = PI
	g.sea.wield(f,rudder_mesh())
	helm_wheel(saverna)
	if g.sea.step==g.sea.CHOICE:
		saverna.look.play("Death",.15,0.)

func refresh(g):
	for i in 3:
		var root: Node3D = scene.mirrors[i]
		var gone := bool(glass&(1<<i))
		root.get_node("Shine").visible = not gone
		root.get_node("Glass").material_override.set_shader_parameter("broken",1. if gone else 0.)
	var ending: int = g.sea.ending
	scene.veil.set_shader_parameter("level",[1.,.0,1.,.42][ending])
	scene.wall.visible = ending!=RETURN
	scene.veil.set_shader_parameter("glow",Color("c9a45a") if ending==KEEP else Color("299e8c"))

func bonus(g,key: String) -> int:
	return GIFTS[g.sea.ending].get(key,0)
