extends "res://foe.gd"

# Common enemies of the grave road. They answer to the same questions as a
# guardian, so target, parry, dodge and danger marker need no special case.
const Look = preload("res://champion.gd")
const Ranks = preload("res://ranks.gd")
# The chant that takes the place of a heavy blow in the slow fight, and every
# how many blows. The Herald and the voice of the king have their roll call.
const CHANTS := {MOURNER:["Lamento funebre",2],DIGGER:["Nome sepolto",3],KING:["Decreto del Re",5],SHADE:["Canto d’ombra",3],MASTER:["Parola del maestro",4],
	OTHER:["Settima parola",4],CAPTAIN:["Ordine di guerra",3],BOATSWAIN:["Richiamo della ciurma",3],TWIN:["Il tuo nome",4],HELM:["Canto della marea",4]}
enum {HUSK,MOURNER,DIGGER,THIEF,HERALD,KING,SHADE,VOICE,MASTER,OTHER,CAPTAIN,SOLDIER,STATUE,HARPOONER,BOATSWAIN,REFLECTION,TWIN,HELM}
const TITLES := ["Svuotato","Prefica senza voce","Becchino","Ladro di volti","Araldo del Re","Il Re Senza Nome","Ombra","La voce del re","Maestro","Il Settimo","Capo","Soldato","Statua di sale","Arpioniere","Il Nostromo","Riflesso","Il tuo riflesso","Saverna, la Nocchiera"]
# The guardians the king calls back, in the order of their keys.
const SHADES := [["Ombra della Guardia dei pini","pine"],["Ombra della Tessitrice","rune"],["Ombra del Campanaro","bell"]]
# The king kneels with a quarter of his life left.
const LIFE := [130,95,1250,720,3400,5000,620,3000,900,1500,560,115,150,150,1700,210,1000,2500]
const HARM := [13,15,24,18,25,27,17,26,18,20,19,13,17,14,18,16,17,22]
const SPEED := [2.9,2.2,2.6,4.1,3.1,3.3,2.7,0.,3.5,3.8,3.4,3.3,2.5,2.7,2.9,4.,3.6,3.2]
# Distance at which the figure starts to prepare a blow.
const REACH := [1.95,8.,2.9,2.6,3.3,3.4,2.4,30.,3.,3.,3.1,2.2,2.1,8.2,3.3,1.5,3.,3.6]
# The six trades: shape (0 around, 1 on the target, 2 ring, 3 fan, 4 line), reach,
# hollow, warning and breath of each blow, always in the same order.
const SCHOOLS := [
	[[3,3.6,0.,.88,.25],[3,3.6,0.,.58,.7],[1,2.6,0.,.95,1.1]],
	[[1,2.,0.,.95,.12],[1,2.,0.,.62,.12],[1,2.3,0.,.7,.9],[2,6.,2.4,1.3,1.1]],
	[[3,3.,0.,.6,.1],[3,3.,0.,.48,.1],[1,1.9,0.,.55,1.7]],
	[[0,3.4,0.,1.05,.45],[2,6.4,2.2,1.35,.5],[1,2.3,0.,.9,1.2]],
	[[1,2.4,0.,1.,.4],[0,4.,0.,1.2,.5],[2,7.,2.6,1.4,1.1]],
	[[1,2.1,0.,.85,.1],[3,3.6,0.,.8,.4],[0,3.6,0.,1.,1.2]],
	# The sea: statue, harpooner, boatswain.
	[[3,2.6,0.,.8,1.2]],
	[[4,9.,0.,1.15,1.5],[3,2.9,0.,.72,1.1]],
	[[0,4.2,0.,1.1,.4],[4,11.,0.,1.05,.5],[2,7.2,2.5,1.4,.5],[1,2.5,0.,.85,1.2]],
	# The hold: reflection, helmswoman.
	[[0,2.5,0.,1.05,2.6]],
	[[3,4.6,0.,.98,.12],[3,4.6,0.,.62,.6],[4,12.,0.,1.05,.5],[2,7.6,2.6,1.4,.5],[1,2.7,0.,.88,1.15]]
]
# Weapon, helm and armour each master was buried with.
const RELICS := [[0,7,13],[2,6,12],[5,6,13],[3,8,10],[1,9,11],[3,9,14]]
const AURAS := ["8f7bff","6fc8ff","b06bff","8fe06a","ffd98a","ff4a5e"]
# The roll call: length, wound for whoever answers, life he takes back and
# seconds he stays open when nobody does.
const CALL := 2.7
const ANSWER := 32
const DRINK := 90
const HUSH := 2.2
const NOTICE := 9.5
const LEASH := 19.
# The Herald and the king keep to their halls.
const COURT := 34.
var key: int
var kind: int
var post := Vector3.ZERO
var title: String
var vital: int
var harm: int
const Omen = preload("res://omen.gd")
var warning := MeshInstance3D.new()
var paint := ShaderMaterial.new()
var duration := 1.
var radius := 0.
var inner := 0.
var center := Vector3.ZERO
var cut := Vector2.RIGHT
var fan := false
var sequence := 0
var alert := false
var called := false
# Stretches every warning. Above one it gives more time.
var slack := 1.
var shade := 0
# The old wolf of the rite: faster, and it bites.
var haste := 1.
# How far it sees, and the length of its round when it keeps watch.
var notice := NOTICE
var walk := 0.
var bite := false
# Whether a long thin blow is something thrown, as a harpoon.
var throws := true
var idle := 0.
var school := 0
# Half the opening of a frontal blow, as a cosine. A line is almost closed.
var edge := .38
# Salt around a statue of the sea, and how far a figure strays from its post.
var crust := false
var leash := 0.
# Under the water, where a blade does not reach. And the wound of a tide.
var sunk := false
var surge := 0
var usual := 0
# Roll call of the Herald.
var calling := false
var answered := false
var resume := false
var voice := Vector2.ZERO
var roll := 0
# Guardians use these to select their own rules.
var underworld := false
var collector = null
var vesper = null

func _init(land,id: int,role: int,place: Vector3,seed_value: int):
	key = id
	kind = role
	post = place
	title = TITLES[kind]
	vital = LIFE[kind]
	harm = HARM[kind]
	idle = seed_value*1.7
	actor = land.body(place)
	var look
	match kind:
		HUSK:
			look = Look.attach(actor,"husk",[Color.WHITE,Color(.86,.8,.74),Color(.72,.76,.84)][seed_value%3])
			look.scale = Vector3.ONE*(1.02+.05*(seed_value%3))
			if seed_value%3==1:
				look.arm("Spade")
		MOURNER:
			look = Look.attach(actor,"rune",Color(.62,.6,.62),"d8e8ff")
			look.scale = Vector3.ONE*1.03
		DIGGER:
			look = Look.attach(actor,"grave")
			look.scale = Vector3.ONE*1.06
			actor.scale *= 1.32
		THIEF:
			look = Look.attach(actor,"husk",Color(.62,.5,.5))
			look.scale = Vector3.ONE*1.12
			preload("res://senzavolto.gd").wax(look,false).material_override.albedo_color = Color("d59a78")
		HERALD:
			look = Look.attach(actor,"herald")
			look.scale = Vector3.ONE*1.1
			actor.scale *= 1.42
		KING:
			look = Look.attach(actor,"king")
			var heart := OmniLight3D.new()
			actor.add_child(heart)
			heart.position = Vector3(0,1.5,-1.1)
			heart.light_color = Color("ff8a4a")
			heart.light_energy = 1.5
			heart.omni_range = 3.4
			look.scale = Vector3.ONE*1.1
			actor.scale *= 1.5
		SHADE:
			shade = clampi(id-2001,0,2)
			title = SHADES[shade][0]
			look = Look.attach(actor,SHADES[shade][1],Color.WHITE,"86b8ff")
			var veil := StandardMaterial3D.new()
			veil.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			veil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			veil.albedo_color = Color(.2,.42,.95,.45)
			for mesh: MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
				mesh.material_overlay = veil
			look.scale = Vector3.ONE*1.08
			look.set_meta("ghost",true)
			actor.scale *= 1.12
		MASTER,OTHER:
			look = Look.attach(actor,"hero")
			look.scale = Vector3.ONE*1.12
			if kind==MASTER:
				school = clampi(id-4100,0,5)
				look.dress([2 if school in [1,4,5] else 1,1,0,-1,-1,-1,school])
				look.bear(RELICS[school])
				actor.scale *= 1.16
				var glow := ShaderMaterial.new()
				glow.shader = preload("res://ghost.gdshader")
				glow.set_shader_parameter("tint",Color(AURAS[school]))
				for mesh: MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
					mesh.material_overlay = glow
				look.set_meta("ghost",true)
		CAPTAIN,SOLDIER:
			# Three sides: the bell, the wax and the black shore.
			var side := (id-5000)/100%6%3
			var chief := kind==CAPTAIN
			look = Look.attach(actor,[["pine","husk","husk"],["bell","rune","name"]][int(chief)][side],[Color(1.15,.95,.7),Color(1.25,1.1,.85),Color(.5,.9,.92)][side])
			look.scale = Vector3.ONE*(1.12 if chief else 1.05)
			if side==1:
				preload("res://senzavolto.gd").wax(look,false,chief)
			elif side==2 and not chief:
				look.arm("Spade")
			if chief:
				actor.scale *= 1.2
			school = [[0,1,2],[3,4,5]][int(chief)][side]
		STATUE:
			look = Look.attach(actor,["husk","rune"][seed_value%2],Color(.8,.86,.9))
			look.scale = Vector3.ONE*(1.04+.04*(seed_value%3))
			school = 6
		HARPOONER:
			look = Look.attach(actor,"husk",Color(.5,.72,.74))
			look.scale = Vector3.ONE*1.1
			school = 7
		BOATSWAIN:
			look = Look.attach(actor,"bell",Color(.6,.82,.86),"8af0d8")
			look.scale = Vector3.ONE*1.1
			actor.scale *= 1.4
			school = 8
		REFLECTION:
			look = Look.attach(actor,"husk",Color(.3,.5,.5))
			look.scale = Vector3.ONE*1.08
			preload("res://stiva.gd").wet(look)
			school = 9
		TWIN:
			look = Look.attach(actor,"hero")
			look.scale = Vector3.ONE*1.12
			actor.scale *= 1.08
		HELM:
			look = Look.attach(actor,"rune",Color(.42,.72,.7),"8af0d8")
			look.scale = Vector3.ONE*1.1
			actor.scale *= 1.45
			school = 10
		VOICE:
			# The bell itself is scenery. This body only takes the blows.
			look = Look.attach(actor,"husk")
			look.hide()
	if kind in [THIEF,CAPTAIN,SOLDIER,HARPOONER]:
		actor.set_meta("throat","man")
	elif kind==MOURNER:
		actor.set_meta("throat","breath")
	elif kind in [STATUE,VOICE]:
		actor.set_meta("throat","none")
	actor.look = look
	actor.rotation.y = fmod(seed_value*2.4,TAU)
	Omen.lay(actor,warning,paint,Omen.COLD if kind in [MOURNER,SHADE,MASTER,STATUE,REFLECTION,TWIN,HELM] else Omen.FIRE)

func stagger():
	if stone:
		return
	weave = ""
	firm = false
	wind = 0.
	swing = 0.
	chant = ""
	calling = false
	actor.look.casting = -1.
	warning.hide()
	wait = maxf(wait,.85)
	root = maxf(root,.45)

# Whether it notices a companion struck at that point. Salt and those under the
# water sleep on, and the great ones do not come for the others.
func heeds(g,at: Vector3) -> bool:
	return not crust and not sunk and kind not in [HERALD,KING,VOICE,HELM] and actor.position.distance_to(at)<notice*g.land.sides.veil()

# The burnt ground has no tall grass to flatten.
func clear_ground(_active: bool):
	pass

func contains(point: Vector3) -> bool:
	if chant:
		return false
	if calling:
		return answered
	var v := Vector2(point.x-center.x,point.z-center.z)
	if v.length()<inner or v.length()>radius:
		return false
	return not fan or v.length()<.001 or cut.dot(v.normalized())>=edge

func perfect_window(point: Vector3) -> bool:
	return root<=0. and wind>0. and wind<=.24 and contains(point)

func cue() -> String:
	if calling:
		return ("La voce chiede il tuo nome" if kind==VOICE else "Appello")+" • Non colpire, non usare Eco"
	if kind==VOICE:
		return "Rintocco • Avvicinati alla campana" if inner>0. else "Rintocco • Esci dal cerchio"
	if fan and edge>.9:
		return ("Getto" if kind==HELM else "Arpione")+" • Un passo di lato"
	if kind==REFLECTION:
		return "Sale sotto di te • Esci dal cerchio, poi colpisci"
	if kind>=MASTER:
		return "Onda • Entra al centro o salta" if inner>0. else ("Fendente • Passa alle spalle" if fan else "La terra cede • Esci dal cerchio")
	if inner>0.:
		return "Terra smossa • Entra al centro o salta"
	if fan:
		return "Morso • Passa alle spalle" if bite else "Falciata • Passa alle spalle"
	return "Lamento • Esci dal cerchio" if kind==MOURNER else "Vangata • Esci dal cerchio"

func prepare(target: Vector3):
	center = actor.position
	inner = 0.
	calling = false
	fan = kind==HUSK
	radius = 2.55
	duration = .74
	match kind:
		MOURNER:
			center = target
			radius = 1.75
			duration = 1.3
		DIGGER:
			sequence = sequence%3+1
			fan = sequence==1
			radius = 4.2
			duration = 1.02
			if sequence==2:
				center = target
				radius = 2.3
				duration = .95
			elif sequence==3:
				inner = 2.2
				radius = 6.6
				duration = 1.4
		THIEF:
			# Three blows in a row, then a long breath.
			sequence = sequence%3+1
			fan = sequence==1
			radius = 3.3
			duration = .66
			if sequence==2:
				center = target
				radius = 2.
				duration = .62
			elif sequence==3:
				inner = 1.7
				radius = 5.2
				duration = 1.1
		HERALD:
			sequence = sequence%4+1
			fan = sequence==1
			radius = 4.7
			duration = .95
			if sequence==2:
				center = target
				radius = 2.5
				duration = .85
			elif sequence==3:
				inner = 2.5
				radius = 7.4
				duration = 1.4
			elif sequence==4:
				calling = true
				answered = false
				radius = 11.
				duration = CALL
		KING:
			# Two cuts in a row, a blow on the ground, then the ring.
			sequence = sequence%4+1
			fan = sequence<=2
			radius = 4.9
			duration = 1. if sequence==1 else .62
			if sequence==3:
				center = target
				radius = 2.7
				duration = .88
			elif sequence==4:
				inner = 2.7
				radius = 8.
				duration = 1.4
		SHADE:
			fan = shade==0
			radius = 3.
			duration = .85
			if shade==1:
				center = target
				radius = 1.9
				duration = 1.25
			elif shade==2:
				inner = 1.6
				radius = 4.6
				duration = 1.3
		VOICE:
			sequence = sequence%5+1
			radius = 5.
			duration = 1.45
			if sequence in [2,4]:
				inner = 4.1
				radius = 11.6
				duration = 1.75
			elif sequence==3:
				center = target
				radius = 2.5
				duration = .95
			elif sequence==5:
				calling = true
				answered = false
				radius = 11.6
				duration = 2.4
	if kind>=MASTER:
		var plan: Array = SCHOOLS[school]
		if kind==HARPOONER:
			sequence = 0 if actor.position.distance_to(target)>3.2 else 1
		var blow: Array = plan[sequence%plan.size()]
		sequence += 1
		fan = blow[0]>=3
		edge = .983 if blow[0]==4 else .38
		center = target if blow[0]==1 else actor.position
		radius = blow[1]
		inner = blow[2]
		duration = blow[3]
	duration *= slack
	cut = Vector2(target.x-actor.position.x,target.z-actor.position.z).normalized()
	if cut==Vector2.ZERO:
		cut = Vector2.RIGHT
	wind = duration
	paint.set_shader_parameter("pattern",5 if fan else (2 if inner>0. else (1 if kind==MOURNER or kind==SHADE else 0)))
	paint.set_shader_parameter("axis",cut)
	paint.set_shader_parameter("threshold",edge)
	paint.set_shader_parameter("hollow",inner/radius)
	paint.set_shader_parameter("progress",0.)
	paint.set_shader_parameter("perfect",false)
	paint.set_shader_parameter("frozen",false)
	warning.position = center+Vector3.UP*.075
	warning.scale = Vector3(radius,1.,radius)
	warning.visible = not calling

# A blow or an Echo during the call counts as an answer.
func attend(g):
	var now := Vector2(g.strike,g.echo)
	if wind==duration:
		voice = now
		roll += 1
		resume = g.battle_bar.auto
		g.battle_bar.auto = false
		if kind==VOICE:
			g.say("La voce • «Come ti chiami?»   Non rispondere.")
		else:
			g.say("Araldo • «%s?»   Non rispondere."%["Marta","Corrado","Vieri","Tobia"][(roll-1)%4])
		preload("res://foley.gd").at(g.land,actor.global_position,"bell",2.,.62)
	elif wind<duration*.8 and (now.x>voice.x+.02 or now.y>voice.y+.02):
		answered = true
		wind = minf(wind,.05)
	voice = now

func sing(id: String):
	chant = id
	fan = false
	inner = 0.
	calling = false
	radius = .1
	duration = SONG
	wind = SONG
	center = actor.position
	warning.hide()

func dismiss(g):
	calling = false
	if resume and not g.battle_bar.auto and g.battle_bar.current():
		g.battle_bar.auto = true
	if answered:
		g.remaining[key] = mini(vital,g.remaining[key]+DRINK)
		g.say("La voce • «Bel nome. Adesso è mio.»" if kind==VOICE else "Araldo • «Presente.» Hai risposto, e lui riprende vita.")
	else:
		root = HUSH
		g.say("Silenzio • La voce gli si spezza. Colpisci ora.")
		g.impact.sparks(g.land,actor.position+Vector3.UP*1.4,Color("d2e6ff"))

func face(point: Vector3,dt: float):
	var way := point-actor.position
	if way.length_squared()>.0001:
		actor.rotation.y = rotate_toward(actor.rotation.y,atan2(-way.x,-way.z),dt*9.)

# True on the frame a blow lands on the player.
func tick(g,dt: float) -> bool:
	if gifts:
		Ranks.tick(g,self,dt)
	var mark: Vector3 = g.craft.decoy(self)
	var gap: float = actor.position.distance_to(mark)
	actor.visible = gap<46.
	actor.threatened = alert
	break_wait = maxf(0.,break_wait-dt)
	age(dt)
	# The squire of a healer draws the enemies on himself.
	var aim: Vector3 = g.duel.prey(g,self) if mark==g.hero.position else mark
	var span: float = actor.position.distance_to(aim)
	var pace: float = g.duel.pace(self)
	if usual:
		harm = usual
		usual = 0
	if surge:
		usual = harm
		harm = surge
		surge = 0
		return true
	if crust:
		# Salt stands still under the eyes of the living.
		var held: bool = g.sea.watched(g,actor.position)
		paint.set_shader_parameter("frozen",held)
		if held or not alert and gap>notice:
			actor.recoil = maxf(0.,actor.recoil-dt)
			return false
	if root>0.:
		var paused := minf(root,dt)
		root -= paused
		dt -= paused
		paint.set_shader_parameter("frozen",root>0.)
		if dt<=0.:
			actor.look.follow(actor,paused,0.,0.,0.,0.,0.)
			actor.recoil = maxf(0.,actor.recoil-paused)
			return false
	if g.duel.tactical and g.duel.mind(g,self,dt):
		return false
	wait -= dt*pace
	if swing>0. and wind<=0.:
		return g.duel.swinging(g,self,dt)
	if wind>0.:
		if calling:
			attend(g)
		wind = maxf(0.,wind-dt*(1. if chant else pace))
		var progress := 1.-wind/duration
		actor.look.sweeping = fan
		actor.look.casting = progress if wind>0. else -1.
		paint.set_shader_parameter("progress",progress)
		paint.set_shader_parameter("perfect",wind>0. and wind<=.24)
		actor.pose(dt,0.,0.,0.,0.)
		if wind>0.:
			return false
		if warning.visible:
			Omen.strike(g.land,warning)
		warning.hide()
		if calling:
			wait = .5
			dismiss(g)
			return answered
		wait = (1.2 if kind!=DIGGER else (.55 if called else .95))+.5*absf(sin(idle+actor.position.x))
		if kind==THIEF:
			wait = .18 if sequence<3 else 1.9
		if kind==HERALD:
			wait = .8 if g.remaining[key]>vital/2 else .45
		if kind==KING:
			wait = .1 if sequence==1 else (.75 if g.remaining[key]>vital*.6 else .4)
		if kind==VOICE:
			wait = .7 if g.remaining[key]>vital/2 else .35
			preload("res://foley.gd").at(g.land,actor.global_position,"bell",-1.,.5)
		if kind>=MASTER:
			var plan: Array = SCHOOLS[school]
			wait = plan[(sequence-1)%plan.size()][4]*slack+(.75 if kind==SOLDIER else 0.)
			# The seventh was all six of them, one after the other.
			if kind==OTHER and sequence>=plan.size():
				sequence = 0
				school = (school+1)%6
		if kind in [DIGGER,HERALD,KING,VOICE,MASTER,OTHER,CAPTAIN,BOATSWAIN,REFLECTION,TWIN,HELM] and not fan:
			g.impact.sparks(g.land,center,Color("cfe4ff"))
		if fan and edge>.9 and throws:
			g.sea.hurl(g,self)
			if contains(g.hero.position) and g.guard<=0.:
				g.sea.hook(self)
		var hit: bool = g.duel.landed(g,self,contains(g.hero.position))
		if hit and gifts:
			Ranks.landed(g,self)
		return hit
	var arm: float = g.duel.Tactics.arm(self,REACH[kind] if kind!=SHADE or shade!=1 else 8.)
	if g.duel.tactical:
		arm = g.duel.arm_of(g,self,arm,aim)
	var stray := (leash if leash else (LEASH if kind<HERALD else COURT))*(2.2 if pressed>0. else 1.)
	if not alert:
		alert = gap<notice*g.land.sides.veil()*g.ride.hush()*g.duel.quiet() and actor.position.distance_to(post)<stray
	elif actor.position.distance_to(post)>stray or gap>maxf(NOTICE*2.,stray-6.) and kind!=SOLDIER:
		# Too far from the grave: walk back and forget the wounds.
		alert = false
		g.remaining[key] = vital
	var before := actor.position
	var goal := actor.position
	var speed: float = SPEED[kind]*haste*(1.3 if hurry else 1.)
	if kind==VOICE:
		if wait<=0.:
			g.duel.compose(g,self,g.hero.position)
	elif alert:
		face(aim,dt)
		if g.duel.far(g) and span>arm+1.:
			speed = maxf(speed,4.7)
		if g.duel.tactical:
			speed = g.duel.gait(g,self,speed,span)
		if span<=arm:
			if wait<=0. and g.duel.turn(g,self):
				g.duel.compose(g,self,aim)
			elif g.duel.jab(g,self,span):
				return true
			elif (kind==MOURNER or duty in [1,2] or kind==SHADE and shade==1) and span<4.:
				goal = actor.position+aim.direction_to(actor.position)*3.
		else:
			goal = aim
		var place: Array = g.duel.post(g,self,aim,span,arm) if wind<=0. and swing<=0. else []
		if place:
			goal = place[0]
			speed = g.duel.Rules.stride(g,self,place[1],0.) if g.duel.tactical else place[1]
	else:
		# Wander slowly around the grave.
		idle += dt
		goal = post+Vector3(sin(idle*.31),0,cos(idle*.23))*1.9
		speed = .8
		if walk:
			goal = post+Vector3.RIGHT*walk*sin(idle*.24)
			speed = 2.
		elif actor.position.distance_to(post)>4.:
			speed = 3.4
	var step := (goal-actor.position).slide(Vector3.UP)
	if step.length()>(.12 if not alert else .05):
		actor.position = g.land.walkable(actor.position,actor.position+step.limit_length(speed*dt))
		if not alert:
			face(goal,dt*.5)
	# Bodies do not share the same spot.
	for foe in g.foes.values():
		if foe==self or not foe.actor.visible:
			continue
		var away: Vector3 = (actor.position-foe.actor.position).slide(Vector3.UP)
		if away.length()<1.15 and away.length()>.001:
			actor.position = g.land.walkable(actor.position,actor.position+away.normalized()*dt*1.6)
	if actor.visible:
		actor.pose(dt,before.distance_to(actor.position),0.,0.,0.)
	return false
