extends "res://contrada_scena.gd"

# What life adds to the eastern shore: an inn table, a loom, a cot and a map
# in the square of Quasigiorno; the bank where minutes are pawned; and what
# each story leaves standing.
const Land = preload("res://alba_terra.gd")

func herb(p: Vector2) -> Node3D:
	return bloom(p,"5a6a4a","e8a0b8")

func parts(life) -> Array:
	return [square,func():
		for p in life.FORT.stores:
			s.wall(p,1.2)
			store(chest(p,false),chest(p,true)),bank,signs]

# A clock face, standing or lying down.
func face(r: Node3D,p: Vector3,size: float,turn:=Vector3.ZERO,at_six:=false):
	var b := Basis.from_euler(turn)
	s.put(r,p,Vector3(size,size*.1,size),"b28a54",1,turn+Vector3.ZERO)
	s.put(r,p+b*Vector3(0,size*.05,0),Vector3(size*.86,size*.08,size*.86),"e4d8be",1,turn)
	for i in 12:
		var a := i*TAU/12.
		s.put(r,p+b*Vector3(sin(a)*size*.36,size*.1,cos(a)*size*.36),Vector3(size*.035,size*.02,size*(.1 if i%3 else .15)),"2c2026","box",(b*Basis(Vector3.UP,a)).get_euler())
	for spec in [[.05,.2,0. if at_six else .06],[.035,.32,PI if at_six else PI-.1]]:
		s.put(r,p+b*(Basis(Vector3.UP,spec[2])*Vector3(0,size*.12,size*spec[1]*.5)),Vector3(size*spec[0],size*.02,size*spec[1]),"2c2026","box",(b*Basis(Vector3.UP,spec[2])).get_euler())

func chest(p: Vector2,open: bool) -> Node3D:
	var r: Node3D = s.root(p,p.x)
	s.put(r,Vector3(0,.55,0),Vector3(1.9,1.1,1.2),"5a3f36")
	for q in [-1,1]:
		s.put(r,Vector3(q*.7,.56,0),Vector3(.12,1.14,1.26),"3a3438")
	s.put(r,Vector3(0,1.2 if not open else 1.5,-.0 if not open else -.72),Vector3(1.96,.2,1.26),"6b4a3e","box",Vector3.ZERO if not open else Vector3(-1.3,0,0))
	if open:
		s.put(r,Vector3(0,1.02,0),Vector3(1.6,.1,.95),"1a1216")
	else:
		face(r,Vector3(0,.6,.63),.62,Vector3(PI*.5,0,0))
		for i in 5:
			s.put(r,Vector3(-.6+i*.3,1.36,.1*sin(i*3.)),Vector3(.2,.2,.2),"ffcf74","sphere")
		s.light(r,Vector3(0,1.7,.5),Color("ffc070"),1.3,5.)
	s.seal(r,110.)
	return r

func square():
	for p in [Vector2(-90.,25.6),Vector2(-66.6,8.4),Vector2(-60.6,-1.)]:
		lantern(p,"ffb870")
	# The table of the inn, laid for a dinner that is always ready.
	var t: Node3D = s.root(Vector2(-85.6,20.8),.1)
	s.put(t,Vector3(0,.82,0),Vector3(3.2,.1,1.1),"8a6a4a")
	for q in [-1,1]:
		s.put(t,Vector3(q*1.3,.4,0),Vector3(.12,.8,.9),"5a4038")
		s.put(t,Vector3(0,.46,q*.95),Vector3(2.8,.08,.36),"795641")
		for k in [-1,1]:
			s.put(t,Vector3(k*1.1,.22,q*.95),Vector3(.1,.44,.3),"5a4038")
	for i in 4:
		s.put(t,Vector3(-1.1+i*.72,.9,.22*(1-2*(i%2))),Vector3(.34,.04,.34),"d8cbb0",1)
		s.put(t,Vector3(-.8+i*.72,.98,-.2*(1-2*(i%2))),Vector3(.12,.22,.12),"9a8a5a",1)
	s.put(t,Vector3(.1,1.02,0),Vector3(.08,.26,.08),"efe6d0",1)
	dusk(t,Vector3(.1,1.4,0),1.5,5.)
	s.wall(Vector2(-86.4,20.8),1.)
	s.wall(Vector2(-84.8,20.8),1.)
	s.seal(t,70.)
	# Vasco's stall: minutes in small jars, each with its ticket.
	var b: Node3D = s.root(Vector2(-76.4,-6.6),PI)
	s.put(b,Vector3(0,.85,0),Vector3(2.4,.1,.9),"8a6a4a")
	for q in [-1,1]:
		s.put(b,Vector3(q*1.05,1.2,.36),Vector3(.1,2.4,.1),"5a4038")
		s.put(b,Vector3(q*.9,.42,0),Vector3(.1,.84,.7),"5a4038")
	s.put(b,Vector3(0,2.35,.1),Vector3(2.7,.08,1.5),"8a5a2e","box",Vector3(-.2,0,0))
	for i in 6:
		s.put(b,Vector3(-.95+i*.38,1.02,.06*sin(i*3.)),Vector3(.2,.26,.2),["ffcf74","e8a060","ffe0a0","d89050","ffd890","c87a40"][i],1)
	s.wall(Vector2(-76.4,-6.6),1.1)
	s.seal(b,70.)
	# The loom of Zita.
	var l: Node3D = s.root(Vector2(-66.4,11.6),-PI*.5)
	for q in [-1,1]:
		s.put(l,Vector3(q*1.1,1.1,0),Vector3(.14,2.2,.14),"5a4038")
		s.put(l,Vector3(q*1.1,.1,0),Vector3(.18,.2,1.),"5a4038")
	for y in [.5,2.1]:
		s.put(l,Vector3(0,y,0),Vector3(2.4,.14,.16),"795641")
	for i in 15:
		s.put(l,Vector3(-.92+i*.13,1.3,.03),Vector3(.02,1.5,.02),"e4dccb")
	for i in 7:
		s.put(l,Vector3(0,.64+i*.1,.05),Vector3(1.86,.09,.03),["6a8fc0","c08a9a","e0a860","4a5a8a","d8c0b0","8a6aa0","e0784a"][i])
	s.wall(Vector2(-66.4,11.6),1.1)
	s.seal(l,70.)
	# The cot of Lucio, out of doors like the watch he keeps.
	var c: Node3D = s.root(Vector2(-79.4,-13.4),.3)
	s.put(c,Vector3(0,.4,0),Vector3(1.1,.12,2.1),"795641")
	s.put(c,Vector3(0,.54,0),Vector3(1.04,.18,2.),"c8c0d0")
	s.put(c,Vector3(0,.66,.3),Vector3(1.1,.1,1.3),"5a4a8a")
	s.put(c,Vector3(0,.7,-.78),Vector3(.8,.18,.4),"efe6e0")
	for q in 4:
		s.put(c,Vector3(-.46+.92*(q%2),.2,-.92+1.84*(q/2)),Vector3(.1,.4,.1),"5a4038")
	s.wall(Vector2(-79.4,-13.4),1.)
	s.seal(c,60.)
	# The table of Ermete: maps of the same place, none like the others.
	var m: Node3D = s.root(Vector2(-99.2,9.6),1.4)
	s.put(m,Vector3(0,.9,0),Vector3(2.2,.08,1.2),"8a6a4a","box",Vector3(.18,0,0))
	for q in [-1,1]:
		s.put(m,Vector3(q*.95,.44,0),Vector3(.1,.88,1.),"5a4038")
	for i in 4:
		s.put(m,Vector3(-.7+i*.46,.99+.012*i-.05*sin(i*2.),.16*sin(i*2.)),Vector3(.62,.012,.5),["e4d8be","d8c8a4","ece2cc","cdbb94"][i],"box",Vector3(.18,.5*sin(i*5.),0))
	for i in 5:
		s.put(m,Vector3(1.25,.3+.02*i,-.3+i*.15),Vector3(.1,.1,1.),"d8c8a4","box",Vector3(.9,.3*i,0))
	s.wall(Vector2(-99.2,9.6),1.05)
	s.seal(m,60.)

func bank():
	var q := Land.BANK
	# A long clock lying on its side, like something that will not get up.
	var r: Node3D = s.root(q+Vector2(0.,-9.),.12)
	s.put(r,Vector3(0,.9,0),Vector3(8.,1.8,2.2),"4a302a")
	s.put(r,Vector3(-4.6,1.1,0),Vector3(1.6,2.4,2.8),"5a3a30")
	s.put(r,Vector3(4.5,.8,0),Vector3(1.2,1.6,2.6),"5a3a30")
	s.put(r,Vector3(.4,.9,1.12),Vector3(5.,1.,.06),"1a1216")
	s.put(r,Vector3(-.6,.8,1.18),Vector3(3.2,.12,.06),"b28a54")
	s.put(r,Vector3(1.4,.8,1.18),Vector3(.9,.08,.9),"d0a040",1,Vector3(PI*.5,0,0))
	face(r,Vector3(-4.6,1.2,1.42),2.,Vector3(PI*.5,0,0))
	for i in 7:
		s.wall(q+Vector2(-4.8+i*1.6,-9.),1.5)
	s.seal(r,170.)
	for word in ["held","again"]:
		when(word,func():
			# The counter in the middle of a meadow, and the queue before it.
			var b: Node3D = s.root(q+Vector2(-1.,-4.6))
			s.put(b,Vector3(0,.6,0),Vector3(4.2,1.2,.8),"5a3a30")
			s.put(b,Vector3(0,1.24,0),Vector3(4.5,.1,1.),"b28a54")
			for i in 9:
				s.put(b,Vector3(-2.+i*.5,1.9,0),Vector3(.05,1.3,.05),"b28a54")
			s.put(b,Vector3(0,2.6,0),Vector3(4.5,.3,.3),"5a3a30")
			words(b,Vector3(0,2.52,.12),"SI PRESTANO MINUTI",46,"e8c880")
			s.light(b,Vector3(0,2.,1.2),Color("ffc070"),2.,8.)
			s.seal(b,130.)
			s.campfire(q+Vector2(5.,3.),.5)
			s.tent(q+Vector2(10.4,-1.),-1.2)
			for i in 5:
				# Posts with chains, for a line of people who are not there.
				var p: Node3D = s.root(q+Vector2(-6.+i*1.7,-1.4+.4*(i%2)))
				s.put(p,Vector3(0,.5,0),Vector3(.1,1.,.1),"b28a54",1)
				if i<4:
					s.put(p,Vector3(.85,.8,.2 if i%2==0 else -.2),Vector3(1.7,.05,.05),"8a6a3a","box",Vector3(0,-.23 if i%2==0 else .23,0))
				s.seal(p,60.))
	when("built",func():
		for spec in [[Vector2(0,0),0.],[Vector2(5.4,2.6),-1.],[Vector2(-5.6,2.2),1.]]:
			var b: Node3D = s.root(q+spec[0],spec[1])
			for y in 2:
				s.put(b,Vector3(0,.48,-.14+.28*y),Vector3(2.4,.08,.24),"9e8170")
				s.put(b,Vector3(0,.8+.26*y,-.38),Vector3(2.4,.2,.07),"9e8170")
			for k in [-1,1]:
				s.put(b,Vector3(k*.95,.45,-.1),Vector3(.12,.9,.6),"4a4448")
			s.seal(b,80.)
		for i in 9:
			var a := i*TAU/9.
			var f: Node3D = s.root(q+Vector2(sin(a),cos(a))*4.4,a)
			s.put(f,Vector3(0,.3,0),Vector3(1.1,.5,.8),"4a6a48","stone")
			for k in 4:
				s.put(f,Vector3(-.36+.24*k,.6+.06*(k%2),.1*sin(k*4.)),Vector3(.16,.14,.16),["f0a8c0","ffd890","d8d0ff"][(i+k)%3],"sphere")
			s.seal(f,60.)
		var o: Node3D = s.root(q+Vector2(1.4,-1.8))
		s.light(o,Vector3(0,2.6,0),Color("ffd9a0"),1.7,9.))

func signs():
	when("@minuti",func():
		var r: Node3D = s.root(Vector2(-40.,2.))
		var glow := StandardMaterial3D.new()
		glow.albedo_color = Color("fff0c0")
		glow.emission_enabled = true
		glow.emission = Color("ffd070")
		glow.emission_energy_multiplier = 2.4
		var ball := SphereMesh.new()
		ball.radius = .17
		ball.height = .34
		var disc := CylinderMesh.new()
		disc.top_radius = .36
		disc.bottom_radius = .36
		disc.height = .03
		for i in 6:
			var b := Node3D.new()
			r.add_child(b)
			b.position = Vector3(3.*sin(i*1.05),1.1,3.*cos(i*1.05))
			for mesh in [ball,disc]:
				var part := MeshInstance3D.new()
				part.mesh = mesh
				part.material_override = glow
				part.rotation = Vector3(.5,i,.3)
				part.visibility_range_end = 160.
				b.add_child(part)
		s.light(r,Vector3(0,1.6,0),Color("ffd080"),1.4,12.)
		props["minuti"] = r)
	when("@carro",func():
		props["carro"] = cart("ffcf74"))
	# Ribbons over the square, from the tower to the arch of flowers.
	when("+nozze_fatte",func():
		var r: Node3D = s.root(Vector2(-82.,6.))
		for i in 5:
			var a := -.9+i*.9
			var far := Vector3(sin(a)*11.,2.9,2.+cos(a)*9.)
			var line := func(u: float) -> Vector3: return Vector3(0,6.4,-6.1).lerp(far,u)-Vector3.UP*sin(u*PI)*.9
			var way := atan2(far.x,far.z+6.1)
			for k in 18:
				var p: Vector3 = line.call(k/18.)
				var to: Vector3 = line.call((k+1)/18.)
				var flat_ := Vector2(to.x-p.x,to.z-p.z).length()
				s.put(r,(p+to)*.5,Vector3(.035,.035,p.distance_to(to)+.03),"efe2cc","box",Vector3(-atan2(to.y-p.y,flat_),way,0))
				s.put(r,(p+to)*.5-Vector3.UP*.2,Vector3(.03,.34,.3),["f0a8c0","fff2dc","d8b0e0"][(i+k)%3],"box",Vector3(.78,way,0))
			s.put(r,far-Vector3.UP*1.45,Vector3(.1,2.9,.1),"795641")
		s.seal(r,110.))
	# The cloth of Zita, hung on the way out: the sky of tomorrow.
	when("+tela_cielo",func():
		var r: Node3D = s.root(Vector2(-63.4,9.),-PI*.5)
		for q in [-1,1]:
			s.put(r,Vector3(q*1.9,1.7,0),Vector3(.14,3.4,.14),"5a4038")
		s.put(r,Vector3(0,3.3,0),Vector3(4.,.12,.12),"5a4038")
		for y in 9:
			for x in 12:
				s.put(r,Vector3(-1.62+x*.295,.8+y*.28,0),Vector3(.3,.29,.04),Color("ffb46a").lerp(Color("4a78c0"),clampf(y/8.+.09*sin(x*1.7+y),0.,1.)).lerp(Color("fff0d0"),.8 if Vector2(x-8.,y-2.).length()<1.6 else 0.).to_html(false))
		s.seal(r,80.))
	# A window with nobody around it, and a light behind.
	when("+finestra_aperta",func():
		var r: Node3D = s.root(Vector2(-88.6,23.2),.5)
		for q in [-1,1]:
			s.put(r,Vector3(q*.62,1.6,0),Vector3(.1,1.4,.12),"795641")
		for y in [.95,2.25]:
			s.put(r,Vector3(0,y,0),Vector3(1.34,.1,.14),"795641")
		s.put(r,Vector3(0,1.6,0),Vector3(1.2,1.2,.02),"e8d8c0")
		words(r,Vector3(0,1.6,0),"Sono qui",50,"6a5a58")
		s.light(r,Vector3(0,1.6,.6),Color("ffd9a0"),1.4,5.)
		s.seal(r,60.))
	# The surveyor's chair and his small flag, where the map says.
	when("+carta_vera",func():
		var r: Node3D = s.root(Vector2(74.,-10.),.6)
		s.put(r,Vector3(0,1.2,0),Vector3(.08,2.4,.08),"795641")
		s.put(r,Vector3(.45,2.1,0),Vector3(.9,.5,.04),"b05a4a")
		s.put(r,Vector3(1.4,.45,.3),Vector3(.6,.08,.6),"9e8170")
		for k in 4:
			s.put(r,Vector3(1.15+.5*(k%2),.22,.05+.5*(k/2)),Vector3(.07,.44,.07),"5a4038")
		s.seal(r,90.))
