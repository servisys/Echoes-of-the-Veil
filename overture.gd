extends CanvasLayer

# The first use of an effect makes a browser stop and prepare it. Show each
# one once behind a curtain, so nothing has to be prepared during a fight.
const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const Husk = preload("res://husk.gd")
const Look = preload("res://champion.gd")
var g
var stage := Node3D.new()
# The engine forgets a shader as soon as no material uses it. One material of
# each short-lived effect stays, so that the first blow finds it ready.
static var kept := []
var bar := ColorRect.new()
var acts: Array[Callable] = []
var done := 0
var lamps := []
# The page of the browser shows its own bar over this curtain, see
# scripts/load.html. Without it, as in Echoes.html, the bar here is seen.
var page: JavaScriptObject

static func wanted() -> bool:
	return OS.has_feature("web") or (preload("res://native.gd").on() and DisplayServer.get_name()!="headless")

func setup(game):
	g = game
	layer = 50
	var curtain := ColorRect.new()
	curtain.color = Color("101522")
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(curtain)
	var title := Label.new()
	title.text = "Echoes of the Veil"
	title.add_theme_font_override("font",TITLE)
	title.add_theme_font_size_override("font_size",44)
	title.add_theme_color_override("font_color",Color("ffdfaa"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	curtain.add_child(title)
	bar.color = Color("e6bd77")
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar.position = Vector2(-180,-120)
	bar.size = Vector2(0,5)
	curtain.add_child(bar)
	g.add_child(self)
	if OS.has_feature("web"):
		page = JavaScriptBridge.get_interface("veilLoad")
	g.set_physics_process(false)
	g.land.add_child(stage)
	var ahead: Vector3 = Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	stage.position = g.hero.position+ahead*2.
	plan()
	if page:
		page.step(0,acts.size())
	run()

func plan():
	for kind in ["hero"]+Look.FOES.keys()+Look.FOLK:
		acts.append(func():
			var body := figure(acts.size())
			Look.attach(body,kind,Color(.9,.9,.9)))
	acts.append(func():
		var foe = Husk.new(g.land,-900001,Husk.HUSK,spot(0),1)
		foe.actor.reparent(stage)
		foe.warning.show()
		foe.warning.global_position = spot(2)
		foe.warning.scale = Vector3.ONE*3.
		g.heft.flash(foe.actor,Color(1.,.8,.55,.42),2.)
		for role in [Husk.MOURNER,Husk.THIEF]:
			Husk.new(g.land,-900001,role,spot(1),1).actor.reparent(stage))
	acts.append(func():
		var foe = Husk.new(g.land,-900002,Husk.HUSK,spot(1),0)
		foe.actor.reparent(stage)
		var mark: Dictionary = g.gore.touch(foe.actor.look,spot(1)+Vector3(-.5,1.2,.2),spot(1)+Vector3(.5,1.2,.2),Vector3.BACK)
		g.gore.cut(foe.actor.look,mark,Vector3.RIGHT,.15)
		foe.actor.look.kindle(.9)
		# Kept still here: in play drops and sheets are gone in a blink, which on
		# a slow device is before the lamps below are lit.
		var drops := MultiMeshInstance3D.new()
		drops.multimesh = MultiMesh.new()
		drops.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		drops.multimesh.use_colors = true
		drops.multimesh.use_custom_data = true
		drops.multimesh.mesh = g.gore.drop()
		drops.multimesh.instance_count = 1
		drops.multimesh.set_instance_transform(0,Transform3D(Basis(),Vector3.UP))
		stage.add_child(drops)
		var motes := drops.duplicate()
		motes.multimesh = drops.multimesh.duplicate()
		motes.multimesh.mesh = g.land.road.embers.mesh
		stage.add_child(motes)
		var veil := MeshInstance3D.new()
		veil.mesh = g.gore.sheet()
		veil.material_override = g.gore.veil()
		veil.material_override.set_shader_parameter("age",.3)
		stage.add_child(veil)
		veil.position = Vector3.UP
		var puff := MeshInstance3D.new()
		puff.mesh = QuadMesh.new()
		puff.material_override = g.gore.haze()
		puff.material_override.set_shader_parameter("age",.3)
		stage.add_child(puff)
		puff.position = Vector3(.5,1.,0)
		g.hero.look.soil(.3)
		var Hearth = preload("res://hearth.gd")
		Hearth.flame(stage,Vector3(.8,.6,0),Vector2.ONE)
		Hearth.coals(stage,Vector3(.8,.6,0),.4)
		g.Passage.light(stage,Vector3(-.5,1.,0),Vector2.ONE,Color.WHITE,false)
		for id in ["husk_Head","Stump","Entrails"]:
			var part := MeshInstance3D.new()
			part.mesh = g.gore.shape(id)
			for i in part.mesh.get_surface_count():
				part.set_surface_override_material(i,g.gore.meat() if i or not id.begins_with("husk") else foe.actor.look.skin())
			stage.add_child(part)
		g.hero.look.stain(.05)
		g.gore.stain(spot(0),1.))
	acts.append(func():
		var beasts := Node3D.new()
		stage.add_child(beasts)
		for id in ["FoxBody","WolfBody"]:
			g.forms.Beasts.part(beasts,id)
		g.forms.Pinions.pair(beasts)
		g.forms.Beasts.eye(beasts,Vector3.UP,.02,Color.WHITE))
	acts.append(func():
		for id in [-1,-2,5]:
			var prize: Node3D = g.loot.figure(g,{"id":id})
			prize.reparent(stage)
			prize.position = Vector3(id*.2,0,0))
	acts.append(func():
		var trunk := MultiMeshInstance3D.new()
		trunk.multimesh = MultiMesh.new()
		trunk.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		trunk.multimesh.mesh = BoxMesh.new()
		trunk.multimesh.instance_count = 1
		trunk.material_override = g.land.road.ash
		stage.add_child(trunk))
	acts.append(func():
		# Gear of the six classes and the light of the arts.
		var Arts = preload("res://arts.gd")
		for id in ["Back0","Weapon2"]:
			Look.Calling.put(stage,id,Color.WHITE)
		var shade := MeshInstance3D.new()
		shade.mesh = Look.Calling.shape("Weapon0")
		shade.material_override = Arts.ghostly(Color.WHITE)
		stage.add_child(shade)
		g.arts.light(stage,Vector3.UP,Vector2.ONE,Color.WHITE,true,.5)
		g.arts.ground(g,spot(1),2.,Color("ffce8d"))
		preload("res://hearth.gd").flame(stage,Vector3(.8,1.2,0),Vector2.ONE,"warm",true)
		g.Foley.take("howl"))
	acts.append(func():
		# The horse and the two paints of the cart.
		var steed = preload("res://steed.gd").new()
		stage.add_child(steed)
		steed.build()
		steed.position = spot(2)-stage.position
		var Cart = preload("res://cart.gd")
		var planks = Cart.Joiner.new()
		planks.box("wood",Vector3.UP,Vector3.ONE*.2)
		planks.box("iron",Vector3(.3,1,0),Vector3.ONE*.2)
		planks.finish(stage)
		g.Foley.take("whistle"))
	acts.append(func(): g.Foley.ready_fight())
	acts.append(func():
		var at := spot(1)
		for tint in [Color("ffce8d")]:
			g.heft.spray(g.land,at,Vector3.UP,tint,true)
			g.heft.star(g.land,at,tint,2.)
			g.heft.release(g.land,at,tint,1.)
			g.impact.sparks(g.land,at,tint)
		g.impact.number(g.land,g.hero,88,true)
		g.impact.number(g.land,g.hero,12,false)
		for echo in [false,true]:
			g.impact.cast(g.land,g.hero,maxi(0,g.path.job),echo,3.)
		g.impact.sigils.burst(g.land,at,maxi(0,g.path.job),Color("ffce8d"),1.,false)
		g.skin.peril.show()
		g.battle_bar.ring.show())
	acts.append(func():
		for i in 2:
			var lamp := OmniLight3D.new()
			lamp.omni_range = 9.
			lamp.position = Vector3(i*2-1,2,0)
			stage.add_child(lamp)
			lamps.append(lamp))
	acts.append(keep)
	# A few frames with the lamps, then without.
	for i in 4:
		acts.append(func(): play(1./30))
	acts.append(func():
		for lamp in lamps:
			lamp.hide()
		# High and far from every lamp in the valley.
		stage.position += (stage.position-g.hero.position).normalized()*30.+Vector3.UP*9.)
	for i in 3:
		acts.append(func(): play(1./30))
	acts.append(func(): g.CharacterSheet.open(g))
	acts.append(func(): pass)
	acts.append(func(): g.close())

func keep():
	for thing: GeometryInstance3D in g.land.find_children("*","GeometryInstance3D",true,false):
		if not stage.is_ancestor_of(thing) and not thing is CPUParticles3D:
			continue
		var worn := [thing.material_override,thing.material_overlay]
		if thing is CPUParticles3D and thing.mesh:
			worn.append(thing.mesh.surface_get_material(0))
		if thing is MeshInstance3D and thing.mesh:
			for i in thing.mesh.get_surface_count():
				worn.append(thing.get_active_material(i))
		for m in worn:
			if m is StandardMaterial3D and not m.albedo_texture and not kept.has(m):
				kept.append(m)
			elif m is ShaderMaterial and not kept.has(m.shader):
				kept.append(m.shader)

func play(dt: float):
	for wave in g.impact.waves:
		wave.fx.material_override.set_shader_parameter("age",.4)
		if wave.echo:
			wave.sigil.material_override.set_shader_parameter("age",.4)
	g.heft.tick(dt)

func spot(i: int) -> Vector3:
	return stage.position+Vector3((i%5-2)*.7,0,-(i/5)*.8)

func figure(i: int) -> Node3D:
	var body := Node3D.new()
	stage.add_child(body)
	body.position = spot(stage.get_child_count())-stage.position
	return body

func run():
	for act in acts:
		act.call()
		done += 1
		bar.size.x = 360.*done/acts.size()
		if page:
			page.step(done,acts.size())
		await get_tree().process_frame
		await get_tree().process_frame
	g.impact.clear()
	g.gore.clear()
	g.hero.look.stain(-1.)
	g.hero.look.soil(-1.)
	g.skin.peril.hide()
	g.battle_bar.ring.hide()
	stage.queue_free()
	g.set_physics_process(true)
	g.welcome()
	if page:
		page.done()
	queue_free()
