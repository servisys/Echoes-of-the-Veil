extends RefCounted

# Fondocorvo as one sees it: walls of cut stone, the great furnace, the anvil,
# the hall where every name has its stone, the mine and the door.
const Hearth = preload("res://hearth.gd")
const Look = preload("res://champion.gd")
# Which stone a colour becomes is written in scenery.gd: blocks and flags.
const STONE := ["515164","676379","515164","514655"]
const FLAGS := ["5a5868","625c68","5a5868","6b6878"]
const FOLK := [["Borla",Vector2(6.2,-3),"rune",Color(.9,.62,.42),Color("a5583a")],["Dorno",Vector2(-15,-34),"smith",Color(.7,.66,.6),Color(.5,.42,.36)],
	["Ghisa",Vector2(16,-45),"mira",Color(.8,.55,.45),Color("4a3428")],["Il vecchio Tufo",Vector2(36.5,-31),"ferry",Color(.75,.72,.7),Color(1.6,1.6,1.6)]]
var stage: Node3D
# The walls where one day there will be a passage.
var shut: Node3D
var land
var fire: Node3D
var cold: Node3D
var people := []
var Deep

func put(at: Vector3,size: Vector3,tint: String,kind="box",turn:=Vector3.ZERO) -> MeshInstance3D:
	var part: MeshInstance3D = land.shape(stage,at,size,tint,kind)
	part.rotation = turn
	return part

func build(of):
	land = of
	Deep = load("res://fondocorvo.gd")
	stage = Node3D.new()
	land.add_child(stage)
	stage.position = Vector3(0,0,Deep.MIDDLE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 300
	shut = Node3D.new()
	stage.add_child(shut)
	for i in Deep.ROOMS.size():
		chamber(rng,Deep.ROOMS,i,i in [1,3,5,7])
	hall(rng)
	names(rng)
	mine(rng)
	gate()
	home()
	land.scenery.settle(stage)
	land.scenery.settle(shut)
	fire = Node3D.new()
	stage.add_child(fire)
	cold = Node3D.new()
	stage.add_child(cold)
	lamps()
	for one in FOLK:
		var actor: Node3D = land.figure(Vector3(one[1].x,0,one[1].y+Deep.MIDDLE),"3a3430","ffb060")
		actor.look = Look.attach(actor,one[2],one[3],"",one[4])
		actor.scale = Vector3(.98,.76,.98)
		var plate := Label3D.new()
		actor.add_child(plate)
		plate.text = one[0]
		plate.position.y = 2.5
		plate.font_size = 36
		plate.outline_size = 9
		plate.pixel_size = .0009
		plate.fixed_size = true
		plate.modulate = Color("ffe2a8")
		plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		plate.visibility_range_end = 22.
		people.append(actor)

# The door seen from the mountain, for everybody: an arch in the rock.
func outside(of) -> Node3D:
	land = of
	Deep = load("res://fondocorvo.gd")
	var p: Vector2 = Deep.DOOR
	var here: Vector3 = land.terra.on(p.x,p.y)
	var side := 0.
	var most := -INF
	for i in 16:
		var q := p+Vector2.from_angle(i*TAU/16.)*7.
		if land.terra.on(q.x,q.y).y>most:
			most = land.terra.on(q.x,q.y).y
			side = i*TAU/16.
	# As far as the foot of the wall.
	var out := 3.
	while out<8. and land.terra.on(p.x+cos(side)*(out+.5),p.y+sin(side)*(out+.5)).y<here.y+1.2:
		out += .5
	var n := Node3D.new()
	land.add_child(n)
	n.position = Vector3(p.x+cos(side)*out,here.y,p.y+sin(side)*out)
	n.rotation.y = -side-PI*.5
	stage = n
	for x in [-2.3,2.3]:
		put(Vector3(x,2.2,0),Vector3(1.,5.,1.6),"74707e")
		for h in [.8,2.4,4.]:
			put(Vector3(x,h,.05),Vector3(1.2,.24,1.8),"9a7554")
	put(Vector3(0,4.9,0),Vector3(6.2,.9,1.8),"6b6878")
	for x in [-.92,.92]:
		put(Vector3(x,2.2,-.1),Vector3(1.8,4.6,.5),"4a3332")
		for h in [.8,2.4,4.]:
			put(Vector3(x,h,.2),Vector3(1.76,.2,.12),"9a7554")
	land.scenery.settle(n,false)
	for x in [-2.3,2.3]:
		Hearth.flame(n,Vector3(x,5.35,.4),Vector2(.2,.34),"warm",true)
		land.open.light(n,Vector3(x,5.75,.4),Color("ffc070"),1.5,7.)
	return n

# Floor, ceiling and the walls, open where another room begins.
func chamber(rng: RandomNumberGenerator,rooms: Array,i: int,low: bool):
	var r: Rect2 = rooms[i][0]
	var tall: float = rooms[i][1]
	var wide := r.grow(.7)
	var c := r.get_center()
	put(Vector3(c.x,-.3-.02*float(low),c.y),Vector3(wide.size.x,.5,wide.size.y),"2f2a2c")
	# A passage keeps its ceiling to itself: nothing of it hangs in the halls.
	var lid := Vector2(wide.size.x+2.,wide.size.y+2.)
	if low:
		lid[int(r.size.y>r.size.x)] -= 5.3
	put(Vector3(c.x,tall+.4,c.y),Vector3(lid.x,.8,lid.y),"35313c")
	var step := 2.4
	var nx := roundi(r.size.x/step)
	var nz := roundi(r.size.y/step)
	for x in nx:
		for z in nz:
			put(Vector3(r.position.x+(x+.5)*r.size.x/nx,-.07+rng.randf()*.02,r.position.y+(z+.5)*r.size.y/nz),Vector3(r.size.x/nx*.985,.12,r.size.y/nz*.985),FLAGS[rng.randi()%4])
	# The corners, unless they stand in the next room.
	for q in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
		var p: Vector2 = c+q*(r.size*.5+Vector2.ONE*.8)
		if not range(rooms.size()).any(func(j): return j!=i and rooms[j][0].grow(.8).has_point(p)):
			put(Vector3(p.x,tall*.5,p.y),Vector3(1.1,tall,1.1),"514655")
	for side in 4:
		var long: float = r.size.x if side<2 else r.size.y
		var many := maxi(2,roundi(long/2.2))
		for k in many:
			var t := (k+.5)*long/many
			var p: Vector2 = [Vector2(r.position.x+t,r.position.y),Vector2(r.position.x+t,r.end.y),Vector2(r.position.x,r.position.y+t),Vector2(r.end.x,r.position.y+t)][side]
			var out: Vector2 = [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT][side]
			var base := 0.
			for j in rooms.size():
				if j!=i and rooms[j][0].grow(.3).has_point(p+out*.3):
					# Over a lower room the wall goes on above its arch.
					base = maxf(base,rooms[j][1])
			if base>=tall:
				continue
			if shut and base==0. and i<Deep.ROOMS.size():
				for one in Deep.LOWER:
					if one[0].grow(.3).has_point(p+out*.3):
						# Stone for now, up to the height of the arch.
						var stop: float = one[1]
						put(Vector3(p.x+out.x*.75,stop*.5,p.y+out.y*.75),Vector3(long/many+.04,stop,.98),STONE[k%4],"box",Vector3(0,PI*.5 if side>1 else 0.,0)).reparent(shut)
						base = stop
						break
			if base>=tall:
				continue
			var at := p+out*.75
			var size := Vector3(long/many+.04,tall-base,.9+rng.randf()*.16)
			put(Vector3(at.x,base+(tall-base)*.5,at.y),size,STONE[rng.randi()%4],"box",Vector3(0,PI*.5 if side>1 else 0.,0))
			if base==0. and not low:
				put(Vector3(at.x,.35,at.y)-Vector3(out.x,0,out.y)*.3,Vector3(size.x,.7,.9),"454256","box",Vector3(0,PI*.5 if side>1 else 0.,0))
				put(Vector3(at.x,tall-.6,at.y)-Vector3(out.x,0,out.y)*.3,Vector3(size.x,.4,.9),"6b6878","box",Vector3(0,PI*.5 if side>1 else 0.,0))

func hall(_rng):
	for s in Deep.SOLID.slice(0,6):
		var p := Vector3(s.x,0,s.y)
		put(p+Vector3.UP*.4,Vector3(2.7,.8,2.7),"5a5868")
		put(p+Vector3.UP*5.8,Vector3(1.8,10.4,1.8),"625c68","box",Vector3(0,PI*.25,0))
		put(p+Vector3.UP*5.8,Vector3(1.7,10.4,1.7),"74707e")
		for h in [2.,5.4,9.]:
			put(p+Vector3.UP*h,Vector3(2.1,.3,2.1),"9a7554")
		put(p+Vector3.UP*11.3,Vector3(3.,1.,3.),"5a5868")
	# The furnace: a face in the northern wall, its mouth is the fire.
	var f := Vector3(0,0,-55.4)
	put(f+Vector3(0,3.2,-.6),Vector3(8.6,6.4,2.6),"4a4656")
	for x in [-3.2,3.2]:
		put(f+Vector3(x,3.4,.4),Vector3(1.5,6.8,2.),"6b6878")
	put(f+Vector3(0,5.3,.5),Vector3(7.8,1.1,2.1),"74707e")
	put(f+Vector3(0,1.9,.75),Vector3(4.6,3.6,.2),"1c1618")
	put(f+Vector3(0,.4,1.2),Vector3(5.2,.8,1.6),"5a5868")
	for x in [-1.5,1.5]:
		put(f+Vector3(x,7.4,.3),Vector3(1.3,.7,.5),"1c1618")
	put(f+Vector3(0,9.4,-.4),Vector3(4.4,5.6,2.2),"4a4656")
	# The anvil on three steps.
	var a := Vector3(0,0,-38)
	put(a+Vector3.UP*.12,Vector3(3.,.3,3.),"5a5868",1)
	put(a+Vector3.UP*.45,Vector3(1.1,.6,.8),"3a363c")
	put(a+Vector3.UP*.95,Vector3(1.9,.42,.8),"5f6068")
	put(a+Vector3(1.2,.98,0),Vector3(.6,.3,.5),"5f6068",.3,Vector3(0,0,-PI*.5))
	# Benches, tongs, ingots.
	for spec in [[-16.5,-26.],[16.5,-26.],[-16.5,-51.],[16.5,-51.]]:
		var b := Vector3(spec[0],0,spec[1])
		put(b+Vector3.UP*.8,Vector3(1.4,.2,4.),"633e32")
		for z in [-1.6,1.6]:
			put(b+Vector3(0,.4,z),Vector3(1.1,.8,.3),"4a3332")
		for k in 5:
			put(b+Vector3(.1*(k%2),1.,-1.4+k*.7),Vector3(.5,.18,.24),"9a7554" if k%2 else "74707e","box",Vector3(0,k*.7,0))

func home():
	put(Vector3(0,.42,6.6),Vector3(4.6,.16,1.3),"633e32")
	for x in [-1.9,1.9]:
		put(Vector3(x,.2,6.6),Vector3(.2,.4,1.1),"4a3332")
	put(Vector3(8.4,.35,3.),Vector3(2.2,.5,4.),"4a3332")
	put(Vector3(8.4,.68,3.2),Vector3(2.,.26,3.4),"6e3a30")
	put(Vector3(8.4,.85,4.5),Vector3(1.6,.24,.7),"cfc4a4","stone")
	for k in 3:
		put(Vector3(-8.6,.55,2.+k*1.6),Vector3(1.1,1.1,1.1),"633e32",.86)

# A wall of names: one small stone for each, in rows.
func names(rng: RandomNumberGenerator):
	for row in 4:
		for k in 9:
			for side in [-48.,-28.1]:
				var one := put(Vector3(35.4+k*2.45,1.1+row*1.5,side),Vector3(1.7,1.1,.34),["a08f84","a3957f","8a8073"][rng.randi()%3] if rng.randf()>.12 else "d8d2c4")
				if side<-40. and k in [2,3,4] or side>-40. and k in [5,6,7]:
					one.reparent(shut)
	for p in [Vector2(38,-45),Vector2(52,-45),Vector2(45,-31)]:
		put(Vector3(p.x,.7,p.y),Vector3(1.2,1.4,.5),"74707e")
		put(Vector3(p.x,1.5,p.y),Vector3(1.4,.24,.7),"9a7554")
	put(Vector3(45,.25,-38),Vector3(5.,.5,5.),"5a5868",1)
	put(Vector3(45,2.1,-38),Vector3(1.,3.4,1.),"6b6878",.7)

func mine(rng: RandomNumberGenerator):
	for i in 26:
		var a := rng.randf()*TAU
		var p := Vector2(-45.5+cos(a)*12.6,-38+sin(a)*12.2)
		if absf(p.y+38.)<3.4 and p.x>-40.:
			continue
		if absf(p.x+49.7)<4.2:
			# The way north and the way south.
			continue
		var s := rng.randf_range(.9,2.4)
		put(Vector3(p.x,s*.25,p.y),Vector3(s,s,s),STONE[rng.randi()%4],"stone",Vector3(rng.randf(),rng.randf()*3.,0))
	for x in [-39.,-46.,-53.]:
		for z in [-48.6,-27.4]:
			put(Vector3(x,3.6,z),Vector3(.4,7.2,.4),"4a3332")
		put(Vector3(x,6.9,-38),Vector3(.5,.5,21.6),"4a3332")
	for z in [-38.7,-37.3]:
		put(Vector3(-41,.06,z),Vector3(17,.08,.1),"74707e")
	for k in 14:
		put(Vector3(-49.+k*1.2,.02,-38),Vector3(.22,.08,2.),"4a3332")
	put(Vector3(-50.6,.75,-38),Vector3(2.,1.,1.4),"4a4656")
	put(Vector3(-50.6,1.3,-38),Vector3(1.7,.6,1.1),"5a5868","stone")

func gate():
	for x in [-4.4,4.4]:
		put(Vector3(10+x,3.6,-88.6),Vector3(1.6,7.2,1.6),"74707e")
		for h in [1.4,3.8,6.2]:
			put(Vector3(10+x,h,-88.5),Vector3(1.9,.34,1.9),"9a7554")
	put(Vector3(10,6.9,-88.6),Vector3(10.4,1.2,1.7),"6b6878")
	for s in [-1.,1.]:
		put(Vector3(10+s*1.85,3.1,-88.9),Vector3(3.6,6.2,.4),"4a3332")
		for h in [1.,3.1,5.2]:
			put(Vector3(10+s*1.85,h,-88.6),Vector3(3.5,.3,.2),"9a7554")
	for s in [-1.,1.]:
		put(Vector3(10+s*7.6,2.6,-87.6),Vector3(2.8,.5,2.8),"9a7554",1,Vector3(PI*.5,0,0))
		put(Vector3(10+s*7.6,2.6,-87.3),Vector3(.7,.7,.7),"4a4656",1,Vector3(PI*.5,0,0))

func light(to: Node3D,at: Vector3,tint: String,force: float,reach: float):
	var one := OmniLight3D.new()
	to.add_child(one)
	one.position = at
	one.light_color = Color(tint)
	one.light_energy = force
	one.omni_range = reach
	one.omni_attenuation = .8
	one.distance_fade_enabled = true
	one.distance_fade_begin = 38.
	one.distance_fade_length = 10.

func lamps():
	# With the great fire: warm. Without it, only the lamps of the miners.
	Hearth.flame(fire,Vector3(0,.7,-53.9),Vector2(3.6,3.6),"warm")
	light(fire,Vector3(0,3.4,-51),"ff8a40",9.,28.)
	light(fire,Vector3(0,7.,-34),"ffa860",7.,26.)
	light(fire,Vector3(0,4.4,-1),"ffa860",6.,17.)
	light(cold,Vector3(0,6.,-46),"9fb8d8",5.,25.)
	light(cold,Vector3(0,6.,-30),"9fb8d8",5.,25.)
	light(cold,Vector3(0,4.4,-1),"e8b888",5.,17.)
	for p in [Vector3(-9.,2.6,-6.6),Vector3(9.,2.6,-6.6),Vector3(-1.7,2.4,-14),Vector3(-26,2.4,-39.7),Vector3(26,2.4,-39.7),Vector3(8.3,2.4,-63),Vector3(3,3,-69.4),Vector3(17,3,-69.4),Vector3(-42,3.,-27.4),Vector3(-54,3.,-48.6),Vector3(45,4.,-38),Vector3(4.4,2.8,-87.4),Vector3(15.6,2.8,-87.4)]:
		put(p-Vector3.UP*.1,Vector3(.34,.12,.34),"9a7554")
		Hearth.flame(stage,p,Vector2(.34,.6),"warm",true)
	for p in [Vector3(0,2.8,-14),Vector3(-26,2.8,-38),Vector3(26,2.8,-38),Vector3(10,2.8,-63),Vector3(10,5,-76),Vector3(10,4.4,-84),Vector3(-46,5,-33),Vector3(-48,5,-44),Vector3(45,5.4,-34),Vector3(45,5.4,-43)]:
		light(stage,p,"ffb070",5.,16.)

func tick(g):
	var lit: bool = g.onset.relit()
	fire.visible = lit
	cold.visible = not lit
