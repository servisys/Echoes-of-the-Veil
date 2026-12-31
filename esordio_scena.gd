extends RefCounted

# What stands only in the first chapters: the white stone and the three graves
# outside the wall, the leaves of the oak, its shoots, the fires in the pines
# and the white stag; and for the later chapters whatever their steps ask for by
# name ("thing"). Made only for whoever has walked that chapter.
const T = preload("res://esordio_testi.gd")
const R = preload("res://esordio_ritorni.gd")
const Arts = preload("res://arts.gd")
const Look = preload("res://champion.gd")
const DONE := 100
const Hearth = preload("res://hearth.gd")
const Wolf = preload("res://wolf.gd")
const Steed = preload("res://steed.gd")
const LEAVES := 260
const FALL := 6.
const NET := Vector2(-152,5)
var land
var race := -1
var name_: Label3D
var ghosts := []
var candle: Node3D
var rings := []
var lamps := []
var rope: Node3D
var cart: Node3D
var snares := []
var shoots := []
var fires := []
var leaves: MultiMeshInstance3D
var rests := []
var falling := -1.
# What the steps of the later chapters put down: node, step, which of its
# places, when it is seen, and what shows only once that place is done.
var things := []
var wolf: Node3D
var phase := 0.
var embers := []
# Who came back, person or wolf: they turn to whoever comes near.
var souls := []
# The face of the hero: a twin has the same.
var mine := []
# People of a chapter, lanterns of who keeps watch, bells of a tune, the banner
# of a march and what floats while one fishes.
var folk := []
# Words over things, read only while their step lasts.
var signs := []
var lanterns := []
var bells := []
var banners := []
var floats := []
var friend: Node3D
var net: Node3D
var goal := Vector3.ZERO
var still := true

func ground(x: float,z: float) -> Vector3:
	return preload("res://esordio.gd").ground_of(land.terra,Vector2(x,z))

func root(p: Vector2,turn:=0.) -> Node3D:
	var node := Node3D.new()
	land.add_child(node)
	node.position = ground(p.x,p.y)
	node.rotation.y = turn
	return node

func put(node: Node3D,at: Vector3,size: Vector3,tint: String,kind="box",turn:=Vector3.ZERO) -> MeshInstance3D:
	var part: MeshInstance3D = land.shape(node,at,size,tint,kind)
	part.rotation = turn
	part.visibility_range_end = 90.
	return part

func plan(id: String) -> Dictionary:
	return (T.RACES[race].steps+returns()).filter(func(s): return s.get("id","")==id)[0]

func returns() -> Array:
	return R.RACES[race].steps if R.RACES.has(race) else []

func build(g,who: int):
	land = g.land
	race = who
	mine = g.path.visage.duplicate()
	if mine:
		mine[0] = 0
	if race==T.DEAD:
		graveyard()
	elif race==T.ELF:
		wood()
	else:
		for one in T.RACES[race].steps:
			if one.kind=="watch":
				hoop(one)
		if race==T.FERAL:
			grey()
	for one in T.RACES[race].get("folk",[]):
		person(one)
	for one in T.RACES[race].get("stuff",[]):
		var n := root(one[1],one[1].x)
		thing(n,one[0],"").show()
	for one in returns():
		if one.get("id","")=="vigil":
			hoop(one)
	setting(T.RACES[race].steps,0)
	setting(returns(),DONE)

func setting(all: Array,first: int):
	for i in all.size():
		if all[i].kind=="sneak":
			for one in all[i].lamps:
				lanterns.append([patrol(),first+i+1,one])
		elif all[i].kind=="march":
			standard(first+i+1,all[i].ring)
		if all[i].has("prop"):
			var spots: Array = all[i].get("marks",[all[i].get("spot",all[i].get("at"))])
			for k in spots.size():
				var n := root(spots[k],spots[k].x)
				things.append([n,first+i+1,k,all[i].show,thing(n,all[i].prop,all[i].get("names",["","",""])[k%3]),all[i].get("since",0)])

# The old she-wolf who walks ahead.
func grey():
	friend = Node3D.new()
	land.add_child(friend)
	wolf = Wolf.new()
	friend.add_child(wolf)
	wolf.build(Color("cfe0ff"))
	wolf.scale = Vector3.ONE*1.15
	var silver: ShaderMaterial = wolf.Beasts.coat(false).duplicate()
	silver.set_shader_parameter("dye",Vector3(4.2,3.9,3.4))
	for fur in wolf.find_children("*","MultiMeshInstance3D",true,false):
		fur.material_override = silver
	var glow: OmniLight3D = land.open.light(friend,Vector3(0,2.4,0),Color("d6e6ff"),1.5,7.)
	glow.distance_fade_begin = 45.

# One thing of a step. Gives back what is seen only once it is done.
func thing(n: Node3D,what: String,word: String) -> Node3D:
	if word and what in ["chest","shield","book"]:
		var words := label(n,word)
		words.font_size = 34
		words.outline_size = 9
		words.pixel_size = .0009
		words.fixed_size = true
		words.position.y = 2.5
		signs.append(words)
	var done := Node3D.new()
	n.add_child(done)
	match what:
		"beds":
			n.rotation.y = 0.
			for i in 7:
				var a := i*TAU/6.
				var p: Vector3 = ground(n.position.x+(sin(a)*1.9 if i else 0.),n.position.z+(cos(a)*1.9 if i else 0.))-n.position
				put(n,p+Vector3(0,.05,0),Vector3(1.25,.2,1.05),"6a5a34" if i else "cfc8b8","stone",Vector3(0,a*1.7,0))
		"scent":
			Hearth.flame(n,Vector3(0,.12,0),Vector2(.42,.9),"cold")
			for i in 4:
				put(n,Vector3(.16-.32*(i%2),.03,-.9+i*.55),Vector3(.2,.03,.26),"9fd0d8","stone")
			land.open.light(n,Vector3(0,.8,0),Color("9fe0ff"),1.2,5.)
		"horn":
			put(n,Vector3(0,.2,0),Vector3(.95,.44,.7),"74707e","stone")
			var from := Vector3(-.34,.5,0)
			for i in 6:
				var to := from+Vector3(.13,.02+i*.018,.03*i)
				horn(n,from,to,.05+.022*i,"c9b48a")
				from = to
			land.open.light(n,Vector3(0,.9,0),Color("ffe0a8"),1.2,4.)
		"cage":
			for i in 5:
				for side in [-.6,.6]:
					put(n,Vector3(-.8+i*.4,.6,side),Vector3(.05,1.2,.05),"3c3a40")
					if i in [1,2,3]:
						put(n,Vector3(side*1.33,.6,-.8+i*.4),Vector3(.05,1.2,.05),"3c3a40")
			for y in [.05,1.2]:
				put(n,Vector3(0,y,0),Vector3(1.75,.08,1.3),"4a3a28")
			put(n,Vector3(0,.35,0),Vector3(.75,.45,.45),"8a5a34","stone")
			lamp_on(n,Vector3(.9,1.24,.6))
		"spill":
			for i in 5:
				put(n,Vector3(sin(i*2.4)*.13*i,.02,cos(i*2.4)*.13*i),Vector3(.7-.09*i,.03,.55-.06*i),"d8d2c0","stone",Vector3(0,i*1.1,0))
			land.open.light(n,Vector3(0,.9,0),Color("fff0d0"),.9,4.)
		"lever":
			put(n,Vector3(0,.55,0),Vector3(.3,1.1,.3),"4a3a28")
			put(n,Vector3(0,1.25,.22),Vector3(.09,.95,.09),"8a7a60","box",Vector3(.7,0,0))
			lamp_on(done,Vector3(0,1.12,-.05))
			label(n,word)
		"camp":
			for k in 7:
				put(n,Vector3(sin(k*TAU/7.)*.62,.1,cos(k*TAU/7.)*.62),Vector3(.32,.26,.3),"57525c","stone",Vector3(k,k,0))
			for k in 3:
				put(n,Vector3(0,.16,0),Vector3(.14,.9,.14),"3a2a1e",1,Vector3(PI*.5,k*TAU/3.,0))
			Hearth.flame(n,Vector3(0,.12,0),Vector2(1.2,1.5),"warm")
			land.open.light(n,Vector3(0,1.5,0),Color("ff9a50"),2.6,13.)
		"torch":
			put(n,Vector3(0,1.05,0),Vector3(.1,2.1,.1),"3a2a1e",1)
			Hearth.flame(n,Vector3(0,2.05,0),Vector2(.4,.7),"warm")
			land.open.light(n,Vector3(0,2.3,0),Color("ffb060"),1.8,9.)
		"pot":
			for k in 5:
				put(n,Vector3(sin(k*TAU/5.)*.55,.08,cos(k*TAU/5.)*.55),Vector3(.18,.16,.8),"2a2220",1,Vector3(PI*.5,k*TAU/5.,0))
			for k in 3:
				horn(n,Vector3(sin(k*TAU/3.)*.95,0,cos(k*TAU/3.)*.95),Vector3(0,2.1,0),.05,"4a3a28")
			put(n,Vector3(0,.85,0),Vector3(1.1,.8,1.1),"2c2826","stone")
			put(n,Vector3(0,1.2,0),Vector3(.9,.06,.9),"6a4c30",1)
			Hearth.flame(done,Vector3(0,.1,0),Vector2(.9,.8),"warm")
			land.open.light(done,Vector3(0,1.2,.9),Color("ff9a50"),1.8,8.)
		"heap":
			for k in 9:
				put(n,Vector3(sin(k*2.4)*.09*k,.1+.09*(9-k)*.5,cos(k*2.4)*.09*k),Vector3(.34,.24,.3),["c79a3a","8a6a3a","b8bcc4"][k%3],"stone",Vector3(k,k*1.7,0))
			land.open.light(n,Vector3(0,1.1,0),Color("ffd890"),1.1,4.)
		"chest":
			put(n,Vector3(0,.34,0),Vector3(1.2,.62,.75),"5a4028")
			put(n,Vector3(0,.72,0),Vector3(1.24,.2,.8),"6a4c30")
			for x in [-.42,.42]:
				put(n,Vector3(x,.45,0),Vector3(.09,.86,.84),"8a7a60")
			lamp_on(n,Vector3(.95,0,.2))
		"sapling":
			horn(n,Vector3.ZERO,Vector3(.05,1.5,.02),.06,"d8d2c4" if word else "4a3a2c")
			for k in 7:
				var a := k*TAU/7.
				put(n,Vector3(sin(a)*.34,1.3+.09*(k%4),cos(a)*.34),Vector3(.3,.05,.44),"e8e4d8" if word else "7fbf5a","stone",Vector3(-.4,a,0))
			land.open.light(n,Vector3(0,1.7,0),Color("e8f0ff") if word else Color("b8f0a0"),1.2,5.)
		"bucket":
			put(n,Vector3(0,.3,0),Vector3(.55,.6,.55),"5a4630",1)
			put(n,Vector3(0,.56,0),Vector3(.46,.05,.46),"5f8fb0",1)
			lamp_on(n,Vector3(.5,0,.3))
		"barrier":
			n.rotation.y = 0.
			for k in 4:
				put(n,Vector3(-.75+k*.5,.7,0),Vector3(.2,1.5+.2*(k%2),.2),"4a3a28",1,Vector3(.1*(k%3)-.1,0,.12*(k%2)))
			for y in [.5,1.05]:
				put(n,Vector3(0,y,.12),Vector3(2.2,.22,.12),"5a4630","box",Vector3(0,0,.06))
			land.open.light(n,Vector3(0,1.4,1.),Color("ffe0a8"),1.1,5.)
		"rubble":
			for k in 7:
				put(n,Vector3(sin(k*2.1)*.75,.3+.12*(k%3),cos(k*2.1)*.6),Vector3(.9,.75,.8),["74707e","6b6878","8a8073"][k%3],"stone",Vector3(k,k*2.,0))
			land.open.light(n,Vector3(0,1.5,.6),Color("cfe0ff"),1.2,5.)
		"gong":
			for x in [-.7,.7]:
				put(n,Vector3(x,1.1,0),Vector3(.14,2.2,.14),"4a3a28",1)
			put(n,Vector3(0,2.2,0),Vector3(1.8,.16,.18),"5a4630")
			var cup := Node3D.new()
			n.add_child(cup)
			cup.position.y = 2.1
			var big: float = [1.25,.95,.7][bells.size()%3]
			put(cup,Vector3(0,-.5*big,0),Vector3(.62,.7,.62)*big,"9a7554",1)
			put(cup,Vector3(0,-.86*big,0),Vector3(.86,.14,.86)*big,"b08a4a",1)
			var glow: OmniLight3D = land.open.light(n,Vector3(0,1.5,1.),Color("ffe0a8"),.7,5.)
			bells.append([cup,glow,0.,n])
		"float":
			for k in 3:
				put(n,Vector3(-.8+k*.8,.12,.9),Vector3(.72,.12,2.2),"5a4630")
			horn(n,Vector3(.5,.4,.9),Vector3(.1,2.2,-.9),.03,"8a7a60")
			floats.append([put(n,Vector3(0,.05,-1.9),Vector3(.22,.3,.22),"c0402a","stone"),n])
			lamp_on(n,Vector3(-.9,.18,1.7))
		"book":
			put(n,Vector3(0,.45,0),Vector3(.7,.9,.6),"5a4630")
			put(n,Vector3(-.17,.95,0),Vector3(.34,.07,.48),"e8e0c8","box",Vector3(0,0,.12))
			put(n,Vector3(.17,.95,0),Vector3(.34,.07,.48),"e8e0c8","box",Vector3(0,0,-.12))
			lamp_on(n,Vector3(.5,0,.4))
		"basket":
			put(n,Vector3(0,.22,0),Vector3(.8,.42,.6),"8a6a3a",1)
			for k in 4:
				put(n,Vector3(-.22+.15*k,.48,.06-.12*(k%2)),Vector3(.26,.2,.24),"b08048","stone")
			lamp_on(n,Vector3(.7,0,.2))
		"stool":
			put(n,Vector3(0,.4,0),Vector3(.6,.1,.6),"6a4c30",1)
			for k in 3:
				horn(n,Vector3(sin(k*TAU/3.)*.26,0,cos(k*TAU/3.)*.26),Vector3(sin(k*TAU/3.)*.2,.4,cos(k*TAU/3.)*.2),.05,"4a3422")
			land.open.light(n,Vector3(0,1.2,0),Color("ffe0a8"),1.1,4.)
		"shield":
			n.rotation.y = .3
			put(n,Vector3(0,1.05,0),Vector3(1.6,2.1,.16),"5f6068","box",Vector3(-.25,0,0))
			for z in [-.1,.1]:
				put(n,Vector3(0,1.15,z),Vector3(.55,.55,.16),"8a2a20","box",Vector3(-.25,0,PI*.25))
			land.open.light(n,Vector3(0,1.3,.9),Color("ffd0a0"),1.1,5.)
		"slab":
			n.rotation.y = .3
			put(n,Vector3(0,1.,0),Vector3(2.4,2.1,.4),"77747e","box",Vector3(-.08,0,.04))
			put(n,Vector3(-.8,1.7,.24),Vector3(.44,.05,.44),"e8d8a0",1,Vector3(PI*.5,0,0))
			put(n,Vector3(-.25,1.78,.24),Vector3(.24,.05,.24),"cfd8e0",1,Vector3(PI*.5,0,0))
			for k in 6:
				put(n,Vector3(-.85+k*.34,.42+.05*(k%2),.26),Vector3(.36,.06,.05),"9fc0d8","box",Vector3(0,0,.4-.8*(k%2)))
			# Somebody big and somebody small, side by side.
			for one in [[.35,1.],[.85,.5]]:
				put(n,Vector3(one[0],.68+.36*one[1],.26),Vector3(.3*one[1],.62*one[1],.05),"e8e4d8")
				put(n,Vector3(one[0],.7+.86*one[1],.26),Vector3(.26,.26,.05)*one[1],"e8e4d8","box",Vector3(0,0,PI*.25))
			land.open.light(n,Vector3(0,1.5,1.2),Color("ffe0a8"),1.3,6.)
		"tent":
			for k in 2:
				put(n,Vector3(-.75+1.5*k,1.,0),Vector3(.1,2.5,3.2),"6a4a3a","box",Vector3(0,0,.62-1.24*k))
			lamp_on(n,Vector3(1.9,0,1.9))
		"sign":
			label(n,word)
		"soul":
			soul(n)
		"shewolf":
			var beast = Wolf.new()
			n.add_child(beast)
			souls.append(n)
			beast.build(Color("cfe0ff"))
			beast.scale = Vector3.ONE*1.15
			beast.run(0.,0.)
			for part in beast.find_children("*","GeometryInstance3D",true,false):
				if part is MultiMeshInstance3D:
					part.multimesh.visible_instance_count = 1
					part.material_override = Arts.ghostly(Color("d6e6ff"))
					part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			land.open.light(n,Vector3(0,1.6,0),Color("d6e6ff"),1.6,6.)
		"rack":
			n.rotation.y = 0.
			put(n,Vector3(0,1.3,-.5),Vector3(3.6,2.2,.16),"633e32")
			for y in [.5,2.1]:
				put(n,Vector3(0,y,-.36),Vector3(3.8,.14,.2),"4a3332")
			for i in 7:
				var x := -1.5+i*.5
				put(n,Vector3(x,1.15,-.26),Vector3(.07,1.2,.07),"9a7554" if i<6 else "d8d2c4")
				put(n,Vector3(x,1.8,-.24),Vector3(.34,.22,.24),"5f6068")
		"embers":
			land.open.light(n,Vector3(0,1.9,1.4),Color("ff8a40"),2.6,7.)
			embers.append(put(n,Vector3(0,1.18,0),Vector3(1.6,.06,.6),"ffcb78"))
		"rope":
			# A niche lined with felt, as long as an arm, and nothing in it.
			n.rotation.y = .9
			for x in [-.85,.85]:
				put(n,Vector3(x,1.1,0),Vector3(.4,2.2,.9),"6b6878")
			for y in [.12,2.2]:
				put(n,Vector3(0,y,0),Vector3(2.1,.36,.95),"74707e")
			put(n,Vector3(0,1.1,-.34),Vector3(1.4,1.9,.12),"5c1f22")
			put(n,Vector3(0,1.15,-.27),Vector3(.3,1.3,.05),"2a1012")
			for x in [-.62,.62]:
				put(n,Vector3(x,.42,.1),Vector3(.1,.24,.1),"cfc4a4",1)
				Hearth.flame(n,Vector3(x,.54,.1),Vector2(.12,.22),"warm",true)
			land.open.light(n,Vector3(0,1.6,.6),Color("ffe0a8"),1.4,5.)
		"lamp":
			lamp(n,done)
		"cart":
			wagon(n)
			for i in 3:
				put(n,Vector3(-.3+i*.35,1.3,-.8+i*.6),Vector3(.6,.5,.75),"cfc4a4","stone")
		"table":
			n.rotation.y = .3
			put(n,Vector3(0,.78,0),Vector3(2.2,.09,1.1),"6a4c30")
			for x in [-.95,.95]:
				for z in [-.42,.42]:
					put(n,Vector3(x,.38,z),Vector3(.1,.76,.1),"4a3422")
			for i in 3:
				var at: Vector3 = [Vector3(-.75,0,.95),Vector3(.75,0,.95),Vector3(0,0,-.95)][i]
				var face: float = signf(at.z)
				put(n,at+Vector3(0,.45,0),Vector3(.46,.07,.44),"5a4028")
				put(n,at+Vector3(0,.8,face*.2),Vector3(.46,.65,.06),"5a4028")
				for leg in [[-.18,-.17],[.18,-.17],[-.18,.17],[.18,.17]]:
					put(n,at+Vector3(leg[0],.22,leg[1]),Vector3(.06,.44,.06),"4a3422")
				put(n,Vector3(at.x,.84,face*.3),Vector3(.34,.03,.34),"d8d2c4",1)
				put(n,Vector3(at.x-.26,.835,face*.3),Vector3(.04,.015,.26),"a8a4a0")
			lamp_on(n,Vector3(.2,.83,0))
	return done

# Somebody of the same people: the body of a hero with a face of its own.
# name, place, look (visage.gd), class of the clothes or -1 for the first ones,
# and what they look at.
func person(one: Array):
	var n := root(one[1])
	var actor: Node3D = dressed(n,one[2],one[3],one[5] if one.size()>5 else race)
	var way: Vector2 = one[4]-one[1]
	n.rotation.y = atan2(-way.x,-way.y)
	if one.size()>6:
		actor.scale *= one[6]
	var plate := Label3D.new()
	n.add_child(plate)
	plate.text = one[0]
	plate.position.y = 2.6
	plate.font_size = 34
	plate.outline_size = 9
	plate.pixel_size = .0009
	plate.fixed_size = true
	plate.modulate = Color("ffe2a8")
	plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plate.visibility_range_end = 18.
	folk.append(n)
	souls.append(n)

func dressed(n: Node3D,visage: Array,job: int,origin: int) -> Node3D:
	var actor: Node3D = land.body(n.position)
	actor.reparent(n)
	actor.position = Vector3.ZERO
	var look = Look.attach(actor,"hero")
	actor.look = look
	var list: Array = preload("res://visage.gd").tidy(visage,origin)
	var clothed := job>=0
	look.clad = [clothed,clothed,clothed,clothed,false]
	look.dress([0,int(clothed),0,-1,-1,-1,maxi(0,job)])
	Look.Kin.wear(look,origin,false,0,list)
	Look.Garb.wear(look,maxi(0,job),origin,list,false)
	Look.Figure.wear(look,origin,list)
	n.set_meta("actor",actor)
	return actor

func patrol() -> Node3D:
	var n := Node3D.new()
	land.add_child(n)
	put(n,Vector3(.5,1.3,0),Vector3(.09,2.6,.09),"3a3230",1)
	Hearth.flame(n,Vector3(.5,2.5,0),Vector2(.4,.6),"warm",true)
	land.open.light(n,Vector3(.5,2.6,0),Color("ffb060"),3.2,11.)
	var actor: Node3D = land.figure(n.position,"3a3430","c06a3a")
	actor.reparent(n)
	actor.position = Vector3.ZERO
	var ring := disc(preload("res://esordio.gd").SEEN,Color(1.,.55,.3,.75))
	n.add_child(ring)
	return n

func disc(r: float,tint: Color) -> MeshInstance3D:
	var ring := MeshInstance3D.new()
	var shape_ := TorusMesh.new()
	shape_.inner_radius = r-.07
	shape_.outer_radius = r+.07
	shape_.rings = 64
	shape_.ring_segments = 4
	ring.mesh = shape_
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = tint
	ring.material_override = glow
	ring.position.y = .12
	ring.scale.y = .4
	return ring

func standard(step: int,ring: float):
	var banner := Node3D.new()
	land.add_child(banner)
	put(banner,Vector3(0,1.7,0),Vector3(.1,3.4,.1),"4a3a28",1)
	put(banner,Vector3(.5,2.75,0),Vector3(.95,1.2,.05),"8a2a20")
	put(banner,Vector3(.5,2.75,.04),Vector3(.3,.3,.05),"d8d2c4","box",Vector3(0,0,PI*.25))
	lamp_on(banner,Vector3(0,3.4,0))
	banner.add_child(disc(ring,Color(1.,.76,.42,.6)))
	banners.append([banner,step])

# A bell of the tune has been struck.
func swing(at: Vector2):
	for b in bells:
		if beside(b[3],at):
			b[2] = 1.

func beside(n: Node3D,at: Vector2) -> bool:
	return Vector2(n.position.x-at.x,n.position.z-at.y).length()<.5

# The company walks behind its banner and waits where the march ended; at home
# it stands where it always does. On the way back only who was lost walks.
func escort(o,g,dt: float):
	var list: Array = o.steps() if o.going() else []
	var now: int = (o.step-1)%DONE if list else -1
	var centre = null
	var ahead := Vector2.RIGHT
	for i in mini(now+1,list.size()):
		if list[i].kind=="march":
			var path: Array = list[i].marks
			centre = o.walker if i==now else (null if o.back() else path[-1])
			var next: int = clampi(o.marks,1,path.size()-1) if i==now else path.size()-1
			ahead = (path[next]-path[next-1]).normalized()
	var lost := things.filter(func(t): return t[3]=="soul").map(func(t): return t[0])
	var row := 0
	for n: Node3D in folk+lost:
		if not n.has_meta("post"):
			n.set_meta("post",Vector2(n.position.x,n.position.z))
		var to: Vector2 = n.get_meta("post")
		if centre!=null and (n in lost or not o.back()):
			var side: Vector2 = ahead.orthogonal()
			to = centre-ahead*(1.7+1.5*(row/2))+side*(1.4 if row%2 else -1.4)
		elif n in lost and o.back() and now>=0 and list.slice(now).any(func(s): return s.kind=="march"):
			var start: Vector2 = list.filter(func(s): return s.kind=="march")[0].marks[0]
			to = start+Vector2(-1.4,-1.2)
		row += 1
		var here := Vector2(n.position.x,n.position.z)
		var gap := here.distance_to(to)
		if gap>45.:
			here = to
			n.position = ground(to.x,to.y)
		elif gap<.05 and not n.get_meta("walks",false):
			continue
		var next := here.move_toward(to,6.*dt)
		var moved := here.distance_to(next)
		n.position = ground(next.x,next.y)
		n.set_meta("walks",moved>.001)
		if moved>.001:
			var way := to-here
			n.rotation.y = lerp_angle(n.rotation.y,atan2(-way.x,-way.y),1.-exp(-dt*7.))
		if n.position.distance_to(g.hero.position)<60.:
			var actor = n.get_meta("actor")
			actor.look.follow(actor,dt,moved,0.,0.,0.,0.)

func label(n: Node3D,word: String) -> Label3D:
	var one := Label3D.new()
	one.text = word
	one.font = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
	one.font_size = 56
	one.pixel_size = .006
	one.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	one.modulate = Color("f0d6a0")
	one.visibility_range_end = 26.
	n.add_child(one)
	one.position.y = 2.2
	return one

# Who came back from the abbey: a person, seen through a veil of light.
func soul(n: Node3D):
	souls.append(n)
	if not R.SOULS.has(race):
		var who: Array = R.spirit(race)
		var twin: Node3D = dressed(n,who[0] if who[0] else mine,who[1],who[2] if who.size()>2 else race)
		veil(twin)
		land.open.light(n,Vector3(0,1.8,.8),Color("b8e4ff"),1.6,6.)
		return
	var kind: Array = R.SOULS[race]
	var actor: Node3D = land.figure(n.position,"3a3430","9fe0ff")
	actor.reparent(n)
	actor.look = Look.attach(actor,kind[0],kind[1],"",Color(kind[2]))
	if race==T.DWARF:
		actor.scale = Vector3(.98,.76,.98)
	veil(actor)
	land.open.light(n,Vector3(0,1.8,.8),Color("b8e4ff"),1.6,6.)

func veil(actor: Node3D):
	for part in actor.look.find_children("*","MeshInstance3D",true,false):
		part.material_overlay = Arts.ghostly(Color("9fd8ff"))

func lamp_on(n: Node3D,at: Vector3):
	Hearth.flame(n,at,Vector2(.2,.34),"warm",true)
	land.open.light(n,at+Vector3.UP*.4,Color("ffc070"),1.5,7.)

func graveyard():
	var at: Vector2 = T.RACES[race].stone
	var s := root(at)
	put(s,Vector3(0,.78,0),Vector3(1.05,1.6,.24),"a9a69e")
	put(s,Vector3(0,1.6,0),Vector3(1.05,.24,1.05),"a9a69e",1,Vector3(PI*.5,0,0))
	put(s,Vector3(0,.1,0),Vector3(1.4,.24,.6),"8d8279")
	put(s,Vector3(0,.07,-1.1),Vector3(1.05,.16,1.7),"3a3230")
	land.terra.block(Vector3(at.x,0,at.y),.5)
	name_ = Label3D.new()
	name_.text = "Il\ncampanaro"
	name_.font = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
	name_.font_size = 44
	name_.pixel_size = .0044
	name_.outline_size = 0
	name_.modulate = Color("3a2a20")
	name_.shaded = false
	name_.double_sided = false
	name_.visibility_range_end = 18.
	s.add_child(name_)
	# The front looks at the gate, to the north.
	name_.position = Vector3(0,1.15,-.13)
	name_.rotation.y = PI
	var marks: Array = plan("graves").marks
	for i in 3:
		var n := root(marks[i],[.3,-.5,2.2][i])
		put(n,Vector3(0,.5,-.8),Vector3(.72,1.15,.2),"74707e","box",Vector3(.12,0,[.1,-.14,.06][i]))
		put(n,Vector3(0,.05,.2),Vector3(.9,.12,1.6),"3a3230")
		ghosts.append(Hearth.flame(n,Vector3(0,.5,.1),Vector2(.6,1.),"cold"))
	candle = root(plan("watch").at)
	put(candle,Vector3(0,.2,0),Vector3(.16,.4,.16),"f2e6c8",1)
	Hearth.flame(candle,Vector3(0,.42,0),Vector2(.3,.55),"warm")
	land.open.light(candle,Vector3(0,1.,0),Color("ffc070"),1.8,10.)
	hoop(plan("watch"))
	rope = root(plan("rope").at,.6)
	for i in 3:
		var coil := MeshInstance3D.new()
		var turnings := TorusMesh.new()
		turnings.inner_radius = .32-.04*i
		turnings.outer_radius = .44-.04*i
		turnings.rings = 24
		turnings.ring_segments = 8
		coil.mesh = turnings
		coil.material_override = StandardMaterial3D.new()
		coil.material_override.albedo_color = Color("4a3826")
		coil.material_override.roughness = 1.
		rope.add_child(coil)
		coil.position.y = .07+.1*i
	put(rope,Vector3(.8,.1,.1),Vector3(.42,.2,.24),"a0603f")
	for p in plan("lamps").marks:
		var n := root(p,p.y)
		var lit := Node3D.new()
		n.add_child(lit)
		lamp(n,lit)
		lamps.append(lit)

func lamp(n: Node3D,lit: Node3D):
	put(n,Vector3(0,.8,0),Vector3(.1,1.6,.1),"3a3230",1)
	put(n,Vector3(0,1.62,0),Vector3(.34,.06,.34),"2c2826")
	put(n,Vector3(0,2.1,0),Vector3(.4,.08,.4),"2c2826")
	for c in [[-1,-1],[1,-1],[-1,1],[1,1]]:
		put(n,Vector3(c[0]*.14,1.85,c[1]*.14),Vector3(.03,.46,.03),"2c2826")
	lamp_on(lit,Vector3(0,1.64,0))

func wagon(n: Node3D):
	put(n,Vector3(0,.85,0),Vector3(1.5,.12,2.5),"5a4630")
	for side in [-1.,1.]:
		put(n,Vector3(side*.74,1.1,0),Vector3(.08,.45,2.5),"4a3a28")
		put(n,Vector3(side*.95,.62,.2),Vector3(1.24,.1,1.24),"3a2d20",1,Vector3(0,0,PI*.5))
		put(n,Vector3(side*.4,.72,-2.1),Vector3(.08,.08,1.9),"4a3a28","box",Vector3(-.2,0,0))
	put(n,Vector3(.74,1.62,1.2),Vector3(.06,.7,.06),"3a2d20")
	lamp_on(n,Vector3(.74,1.95,1.2))

# The edge of a watch: a thin line of light on the ground, which follows it.
func hoop(one: Dictionary):
	var n := root(one.at)
	var tool := ImmediateMesh.new()
	tool.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 97:
		var a := i*TAU/96.
		for r in [one.ring-.09,one.ring+.09]:
			tool.surface_add_vertex(ground(one.at.x+sin(a)*r,one.at.y+cos(a)*r)-n.position+Vector3.UP*.09)
	tool.surface_end()
	var ring := MeshInstance3D.new()
	ring.mesh = tool
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color = Color(.66,1.,.55,.6) if race==T.ELF else Color(1.,.76,.42,.6)
	ring.material_override = glow
	n.add_child(ring)
	rings.append([ring,one.id])

func wood():
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	# A leaf is a kite folded along its rib.
	var blade := ImmediateMesh.new()
	blade.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [Vector3(0,-.17,0),Vector3(-.08,.02,.03),Vector3(0,.15,0),Vector3(0,-.17,0),Vector3(0,.15,0),Vector3(.08,.02,.03)]:
		blade.surface_set_normal(Vector3.BACK)
		blade.surface_add_vertex(v)
	blade.surface_end()
	var paint := StandardMaterial3D.new()
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.vertex_color_use_as_albedo = true
	paint.roughness = .8
	leaves = MultiMeshInstance3D.new()
	leaves.multimesh = MultiMesh.new()
	leaves.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	leaves.multimesh.use_colors = true
	leaves.multimesh.mesh = blade
	leaves.multimesh.instance_count = LEAVES
	leaves.material_override = paint
	leaves.custom_aabb = AABB(Vector3(-12,-4,-12),Vector3(24,20,24))
	land.add_child(leaves)
	var middle: Vector2 = T.RACES[race].stone
	leaves.position = ground(middle.x,middle.y)
	for i in LEAVES:
		var a := rng.randf()*TAU
		var out := rng.randf_range(1.6,7.)
		var high := Vector3(sin(a)*out,rng.randf_range(7.4,10.6),cos(a)*out)
		var b := a+rng.randf_range(-.4,.4)
		var wide := out+rng.randf_range(.6,3.)
		var low: Vector3 = ground(middle.x+sin(b)*wide,middle.y+cos(b)*wide)-leaves.position+Vector3.UP*.05
		rests.append([high,low,rng.randf()*TAU,rng.randf_range(0.,.4)])
		leaves.multimesh.set_instance_color(i,[Color("c8a24a"),Color("a8742c"),Color("8f9a4a"),Color("d8c070")][i%4])
	for p in plan("shoots").marks:
		var n := root(p,p.x)
		put(n,Vector3(0,.3,0),Vector3(.07,.7,.07),"4a3a2c",1,Vector3(.1,0,.08))
		var bud := Node3D.new()
		n.add_child(bud)
		bud.position.y = .62
		for i in 5:
			var turn := i*TAU/5.
			put(bud,Vector3(sin(turn)*.2,.1,cos(turn)*.2),Vector3(.16,.05,.4),"7fbf5a","stone",Vector3(-.5,turn,0))
		shoots.append([bud,land.open.light(n,Vector3(0,1.,0),Color("a8ff8a"),1.3,5.)])
	for p in plan("fires").marks:
		var n := root(p)
		for i in 5:
			var turn := i*TAU/5.
			put(n,Vector3(sin(turn)*.5,.12,cos(turn)*.5),Vector3(.16,.16,1.),"2a2220",1,Vector3(PI*.5,turn,0))
		var blaze := Node3D.new()
		n.add_child(blaze)
		Hearth.flame(blaze,Vector3(0,.2,0),Vector2(1.5,2.3),"warm")
		land.open.light(blaze,Vector3(0,1.4,0),Color("ff8a40"),2.,9.)
		fires.append(blaze)
	hoop(plan("watch"))
	hoop(plan("drink"))
	for p in plan("snares").marks:
		var n := root(p,p.x)
		put(n,Vector3(0,.35,0),Vector3(.09,.75,.09),"5a4630",1,Vector3(0,0,.25))
		var loop := MeshInstance3D.new()
		var wire := TorusMesh.new()
		wire.inner_radius = .36
		wire.outer_radius = .41
		wire.rings = 24
		wire.ring_segments = 6
		loop.mesh = wire
		loop.material_override = StandardMaterial3D.new()
		loop.material_override.albedo_color = Color("b8bcc4")
		loop.material_override.metallic = .7
		loop.material_override.roughness = .35
		n.add_child(loop)
		loop.position = Vector3(.45,.42,0)
		loop.rotation.x = PI*.5
		loop.material_override.emission_enabled = true
		loop.material_override.emission = Color("6f86a8")
		put(n,Vector3(-.1,.78,0),Vector3(.22,.16,.03),"a03028")
		snares.append(n)
	var spot: Vector2 = plan("cart").at
	cart = root(spot+Vector2(-1.2,1.6),.5)
	wagon(cart)
	put(cart,Vector3(-.2,1.15,.5),Vector3(.9,.45,.8),"7a6248","stone")
	put(cart,Vector3(.25,1.1,-.5),Vector3(.7,.4,.7),"8a7a60","stone")
	beast()

# The white stag of mounts.gd without its tack, with a light of its own.
func beast():
	friend = Node3D.new()
	land.add_child(friend)
	var body = Steed.new()
	friend.add_child(body)
	body.build(true,1,preload("res://mounts.gd").COATS[1][1])
	body.name = "Stag"
	body.scale = Vector3.ONE*.8
	body.quiet = true
	var seat := BoneAttachment3D.new()
	body.skeleton.add_child(seat)
	seat.bone_name = "head"
	# Upright whatever the rest of the head is: the frame of the bone is undone.
	var crown := Node3D.new()
	seat.add_child(crown)
	var rest: Transform3D = body.skeleton.get_bone_global_rest(body.bones.head)
	crown.transform = Transform3D(rest.basis.orthonormalized().inverse(),Vector3.ZERO)
	leaf(crown)
	# A breath of light goes with it, so that it can be followed in the dark.
	var glow: OmniLight3D = land.open.light(friend,Vector3(0,2.6,0),Color("d6e6ff"),1.7,7.)
	glow.distance_fade_begin = 45.
	net = root(NET)
	for i in 9:
		var a := i*PI/9.
		var arc := Vector3(sin(a),0,cos(a))
		horn(net,arc*1.7+Vector3.UP*.05,Vector3(0,2.3,0),.03,"6a5a40")
		horn(net,-arc*1.7+Vector3.UP*.05,Vector3(0,2.3,0),.03,"6a5a40")
	for h in 3:
		for i in 9:
			var r: float = 1.7*(1.-(.25+h*.22))
			var a := i*TAU/9.
			var b := (i+1)*TAU/9.
			horn(net,Vector3(sin(a)*r,(.25+h*.22)*2.3,cos(a)*r),Vector3(sin(b)*r,(.25+h*.22)*2.3,cos(b)*r),.022,"6a5a40")

func horn(node: Node3D,a: Vector3,b: Vector3,thick: float,tint:="e8dfc8"):
	var part := put(node,(a+b)*.5,Vector3.ONE,tint,1)
	var up := (b-a).normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z)<.9 else Vector3.RIGHT).normalized()
	part.basis = Basis(side*thick,up*a.distance_to(b),side.cross(up)*thick)

var last_leaf: MeshInstance3D
func leaf(crown: Node3D):
	last_leaf = put(crown,Vector3(0,.62,.02),Vector3(.2,.04,.28),"ffcb78","stone",Vector3(.7,0,0))

# ------------------------------------------------------------ by the step

func dress(o):
	for r in rings:
		r[0].visible = o.step==o.turn(r[1])
	for one in things:
		var doing: bool = o.step==one[1]
		var past: bool = o.step>one[1] or doing and o.plan().has("marks") and o.seen(one[2])
		match one[3]:
			"todo": one[0].visible = doing and not past
			"both": one[0].visible = doing or o.step==one[1]+1
			"from": one[0].visible = o.step>=one[1]-1
			"meet": one[0].visible = o.step in [one[1]-1,one[1]]
			"soul": one[0].visible = o.step>=one[1]-one[5] and o.step<=one[1] or o.step==o.HOMED and o.home_==2
		one[4].visible = past
		for words in signs:
			if one[0].is_ancestor_of(words):
				words.visible = doing
	if race==T.FERAL and leading(o):
		var next: Vector2 = o.plan().marks[o.marks]
		goal = ground(next.x,next.y)
		if o.marks==0:
			friend.position = goal
	if race==T.DEAD:
		name_.visible = o.pick==1
		for i in 3:
			ghosts[i].visible = o.step==o.turn("graves") and not o.seen(i)
			lamps[i].visible = o.step>o.turn("lamps") or o.step==o.turn("lamps") and o.seen(i)
		candle.visible = o.step in [o.turn("watch"),o.turn("vigil")]
		candle.get_child(1).visible = o.burning>=0.
		candle.get_child(2).visible = o.burning>=0.
		rope.visible = o.step>=o.turn("rope")-1
	if race!=T.ELF:
		return
	if falling<0.:
		scatter(1. if o.told else 0.)
	var woken: int = o.turn("shoots")
	var hunt: int = o.turn("snares")
	var blaze: int = o.turn("fires")
	for i in 3:
		var up: bool = o.step>woken or o.step==woken and o.seen(i)
		shoots[i][0].scale = Vector3.ONE*(1.7 if up else .7)
		shoots[i][1].visible = up
		snares[i].visible = o.step<hunt or o.step==hunt and not o.seen(i)
		fires[i].visible = o.step in [blaze-1,blaze] and not (o.step==blaze and o.seen(i))
	last_leaf.visible = o.pick!=1
	net.visible = o.step in [o.turn("net")-1,o.turn("net")]
	cart.visible = o.step>=blaze
	# The stag is there from when the oak is sung to until the door of Mira.
	var p := NET
	if o.step>=blaze:
		p = plan("drink").at
	if leading(o):
		p = o.plan().marks[o.marks]
	goal = ground(p.x,p.y)
	if leading(o) and o.marks==0 or not leading(o) and not about(o) or friend.position==Vector3.ZERO:
		friend.position = goal
	elif o.step>=hunt and not leading(o):
		friend.position = goal

func leading(o) -> bool:
	return o.going() and o.plan().kind=="lead"

# Is the stag somewhere to be seen?
func about(o) -> bool:
	return leading(o) if race==T.FERAL or o.back() else o.step<o.DONE and o.step>o.turn("watch")

func shed():
	if race==T.ELF and falling<0.:
		falling = 0.

func scatter(t: float):
	for i in LEAVES:
		var r: Array = rests[i]
		var k := clampf((t-r[3])/(1.-.4),0.,1.)
		var sway := sin(k*9.+r[2])*(1.-k)*k*2.4
		var at: Vector3 = r[0].lerp(r[1],k)+Vector3(sway,0,cos(k*7.+r[2])*(1.-k)*k*2.)
		var tilt := Basis(Vector3.UP,r[2]+k*5.)*Basis(Vector3.RIGHT,-PI*.5*k+(1.-k)*(.6*sin(r[2]*3.)+k*4.*sin(k*11.+r[2])))
		leaves.multimesh.set_instance_transform(i,Transform3D(tilt,at))

func tick(o,g,dt: float):
	for one in lanterns:
		one[0].visible = o.step==one[1]
		if one[0].visible:
			var p: Vector2 = o.lantern(one[2])
			var gone := Vector2(p.x-one[0].position.x,p.y-one[0].position.z)
			if gone.length()>.01:
				one[0].rotation.y = lerp_angle(one[0].rotation.y,atan2(-gone.x,-gone.y),minf(1.,dt*6.))
			one[0].position = ground(p.x,p.y)
	for b in bells:
		b[2] = maxf(0.,b[2]-dt*1.3)
		b[0].rotation.x = sin(b[2]*16.)*.45*b[2]
		b[1].light_energy = .7+5.*b[2]
	for one in banners:
		one[0].visible = o.step==one[1]
		if one[0].visible:
			one[0].position = ground(o.walker.x,o.walker.y)
	if o.going() and o.plan().kind=="fish":
		for one in floats:
			if beside(one[1],o.plan().at):
				one[0].position.y = -.28 if o.in_time() else .05+.03*sin(o.pulse*5.)
	for ember in embers:
		# The anvil lights up when it wants the blow.
		ember.scale = Vector3(1.6,.06,.6)*(1. if o.in_time() else .12)
	if T.RACES[race].get("escort",false):
		escort(o,g,dt)
	for n in souls:
		var gap: Vector3 = g.hero.position-n.position
		if n.visible and gap.length()<14. and gap.length()>.3:
			n.rotation.y = lerp_angle(n.rotation.y,atan2(-gap.x,-gap.z),1.-exp(-dt*3.))
	if not friend:
		return
	if falling>=0. and falling<FALL:
		falling = minf(FALL,falling+dt)
		scatter(falling/FALL)
	if not about(o):
		friend.hide()
		return
	if leading(o):
		var p: Vector2 = o.plan().marks[o.marks]
		goal = ground(p.x,p.y)
	var way: Vector3 = (goal-friend.position).slide(Vector3.UP)
	still = way.length()<.3
	friend.visible = not g.spirit and friend.position.distance_to(g.hero.position)<110.
	if not friend.visible and still:
		return
	var moved := 0.
	var steer := 0.
	if not still:
		moved = minf(way.length(),9.5*dt)
		var turn := angle_difference(friend.rotation.y,atan2(-way.x,-way.z))
		steer = clampf(turn,-3.*dt,3.*dt)*2.
		friend.rotation.y += steer
		var at := friend.position+way.normalized()*moved
		friend.position = ground(at.x,at.z)
	elif leading(o):
		# It waits, looking back at whoever follows.
		var back: Vector3 = g.hero.position-friend.position
		steer = clampf(angle_difference(friend.rotation.y,atan2(-back.x,-back.z)),-1.4*dt,1.4*dt)
		friend.rotation.y += steer
	if wolf:
		phase += dt
		wolf.run(phase,clampf(moved/maxf(dt,.001)/4.,0.,1.))
		return
	friend.get_node("Stag").pose(dt,moved/.8,steer/maxf(dt,.001))
