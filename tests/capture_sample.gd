extends SceneTree

# Native screenshots of the sample stretch: village, road and first guardian.
# godot --script res://tests/capture_sample.gd -- /tmp/out village guard slash
var g

func _initialize():
	run.call_deferred()

func shoot(path: String):
	for i in 3:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func settle(frames: int,travel:=0.,pace:=0.):
	for i in frames:
		g.hero.pose(1./60,travel,g.strike,g.echo,g.rush,g.jump,g.roll,pace)

func run():
	var args := OS.get_cmdline_user_args()
	var out := args[0]
	g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	for shot in args.slice(1):
		match shot:
			"village":
				settle(40)
			"mira":
				g.hero.position = g.land.MIRA+Vector3(-1.2,0,1.9)
				g.zoom = 3.4
				g.yaw = -.9
				settle(40)
			"run":
				g.hero.position = Vector3(0,0,1)
				settle(47,.09)
			"guard","slash","wind":
				if g.stage==0:
					g.stage = 1
					g.remaining = g.wave()
					g.spawn()
				g.hero.position = Vector3(.7,0,-2.9)
				g.hero.rotation.y = .35
				g.yaw = .75
				for i in 30:
					g.foes[-5].actor.threatened = true
					g.foes[-5].actor.look.casting = .7 if shot=="wind" else -1.
					g.foes[-5].actor.pose(.016,0.,0.,0.,0.)
				g.hero.threatened = true
				if shot=="slash":
					settle(20)
					g.attack(false)
					for i in 8:
						g.strike -= 1./60
						settle(1)
				else:
					settle(40)
			"strafe","back","diagonal":
				g.hero.position = Vector3(0,0,1)
				g.yaw = .5
				g.hero.rotation.y = .5
				g.hero.look.course = {"strafe":Vector3.RIGHT,"back":Vector3.BACK,"diagonal":Vector3(-.7,0,-.7)}[shot]
				settle(47,.09 if shot!="back" else .058)
			"gear0","gear1","gear2","gear3","gear0b","gear1b","gear2b","gear3b":
				# From the starting kit to three complete outfits, front and back.
				var set_id := int(shot[4])
				g.satchel.weapon = [0,1,2,1][set_id]
				g.satchel.boots = set_id>1
				g.satchel.charm = [0,0,1,3][set_id]
				g.path.worn = [[-1,-1],[-1,-1],[1,3],[0,2]][set_id]
				g.path.ring = [-1,0,1,4][set_id]
				g.hud.hide()
				g.hero.look.outfit(g)
				g.hero.position = Vector3(0,0,8)
				g.hero.rotation.y = 0.
				g.hero.threatened = true
				settle(40)
				g.view()
				var way := Vector3(.5,0,-1.) if not shot.ends_with("b") else Vector3(-.5,0,1.)
				g.camera.position = g.hero.position+way.normalized()*3.1+Vector3.UP*1.5
				g.camera.look_at(g.hero.position+Vector3.UP*1.05)
				await shoot("%s/%s.png"%[out,shot])
				continue
			"set0","set1","set2","set3","set4","set0b","set1b","set2b","set3b","set4b":
				# Weapon, helm and armour found in the field.
				g.loot.owned.fill(1)
				g.loot.worn = [[0,6,10],[1,7,11],[2,7,12],[3,8,13],[5,9,14]][int(shot[3])]
				if int(shot[3])==4:
					g.path.worn = [0,2]
					g.satchel.boots = true
				g.hud.hide()
				g.hero.look.outfit(g)
				g.hero.position = Vector3(0,0,8)
				g.hero.rotation.y = 0.
				g.hero.threatened = true
				settle(40)
				g.view()
				var way := Vector3(.5,0,-1.) if not shot.ends_with("b") else Vector3(-.5,0,1.)
				g.camera.position = g.hero.position+way.normalized()*3.1+Vector3.UP*1.6
				g.camera.look_at(g.hero.position+Vector3.UP*1.15)
				await shoot("%s/%s.png"%[out,shot])
				continue
			"strike","kill","ground":
				# A live blow, the killing one, then the spoils on the grass.
				if g.stage==0:
					g.stage = 1
					g.remaining = g.wave()
					g.spawn()
				g.zoom = 7.
				g.hero.position = Vector3(.7,0,-2.9)
				g.yaw = .75
				g.travel_yaw = .75
				if g.foes.has(-5):
					g.foes[-5].wait = 9.
				if shot!="ground":
					g.strike = 0.
					g.combo = 2
					g.chain_left = .5
					if shot=="kill":
						g.remaining[-5] = 1
					g.attack(false)
				for i in 11 if shot!="ground" else 80:
					g._physics_process(1./60)
					await process_frame
			"loot":
				g.loot.owned = [1,2,0,1,3,1,1,1,0,1,1,0,2,0,1]
				g.loot.worn = [4,7,12]
				g.satchel.apply(g)
				g.CharacterSheet.open(g,4)
				await process_frame
				await process_frame
			"f16","f30","f90","f23","k30","k40","k51","k52","w16","w30","w90","w23":
				# Every guardian from the front, idle or winding up.
				var id := -int(shot.substr(1)) if shot.substr(1)!="90" else 90
				var foe = preload("res://guardian.gd").new(g.land,id,shot[0]=="k")
				if id in [-51,-52]:
					foe.dress_warden(g.land,Vector3.ZERO)
				if id==-40:
					foe.dress_reaper(g.land)
				g.hud.hide()
				var stage := Vector3(0,0,1)
				foe.actor.position = stage
				foe.actor.rotation.y = 0.
				g.hero.position = stage+Vector3(1.7,0,.6)
				g.hero.rotation.y = 0.
				settle(30)
				for i in 40:
					foe.clock = i*.02
					if foe.vesper:
						foe.vesper.pose(foe.clock,.0)
					if foe.collector:
						foe.collector.pose(foe.clock,0.)
					foe.actor.look.casting = .8 if shot[0]=="w" else -1.
					foe.actor.pose(.016,0.,0.,0.,0.)
				g.view()
				g.camera.position = stage+Vector3(-1.3,2.1,-5.2)
				g.camera.look_at(stage+Vector3(.4,1.55,0))
				await shoot("%s/%s.png"%[out,shot])
				foe.actor.free()
				continue
			"p1","p2","p3","p4","p5","p0":
				# Residents by role, seen as in a conversation.
				var who = g.land.resident(Vector3(0,0,1),int(shot[1]))
				who.rotation.y = 0.
				g.hud.hide()
				g.hero.position = Vector3(3.4,0,3)
				for i in 50:
					who.get_meta("look").converse(who,.03,3.)
				g.view()
				g.camera.position = Vector3(-.5,1.75,-1.7)
				g.camera.look_at(Vector3(.1,1.35,1))
				await shoot("%s/%s.png"%[out,shot])
				g.land.sightline.residents.pop_back()
				who.free()
				continue
			"r0","r1","r2","r3","r4","r5","r6","r7":
				# The grave road, from the gate to the walls.
				g.archive.choice = 1
				g.refresh()
				g.hero.position = [Vector3(0,0,-28),Vector3(0,0,-52),Vector3(0,0,-57),Vector3(0,0,-89),Vector3(0,0,-101),Vector3(0,0,-133.6),Vector3(0,0,-142),Vector3(0,0,-2)][int(shot[1])]
				if shot=="r5":
					g.land.road.names = 6
				if shot=="r6":
					g.land.road.names = 6
					g.land.road.keeper = true
					g.land.road.rests[1900] = 99.
				g.yaw = 0.
				g.hero.rotation.y = 0.
				g.look_pitch = INF
				g.zoom = 5.6
				for i in 50:
					g.land.road.tick(g,.03)
					g.enemies(.0 if shot=="r0" else .016)
					g.health = 100
				settle(40)
				g.hud.visible = shot in ["r2","r5"]
			"v0","v1","v2","v3","v4","v5","v6","v7","v8","v9":
				# Senzavolto, its people and the stair to the court.
				var town = g.land.road.town
				g.archive.choice = 1
				g.land.road.names = 9
				g.land.road.keeper = true
				g.land.road.knocked = true
				g.land.road.rests[1900] = 99.
				town.met = true
				if shot in ["v5","v6","v9"]:
					town.tasks = [3,3,3]
				g.refresh()
				g.hero.position = [Vector3(0,0,-146.5),Vector3(0,0,-157.5),Vector3(.9,0,-166),Vector3(0,0,-189),Vector3(2.4,0,-168.8),Vector3(-2.6,0,-171),Vector3(2.5,0,-178.6),Vector3(-1.4,0,-164.4),Vector3(-2.4,0,-158.6),Vector3(-3.4,0,-177.9)][int(shot[1])]
				g.yaw = [0.,0.,0.,0.,-.25,-.35,-.7,1.1,1.5,.75][int(shot[1])]
				g.hero.rotation.y = g.yaw
				g.look_pitch = INF
				g.zoom = 5.6 if shot in ["v0","v1","v2","v3","v5"] else 3.6
				for i in 60:
					g._physics_process(1./60)
				g.hud.visible = shot in ["v4","v8"]
				if shot=="v4":
					g.action(KEY_E)
			"m0","m1","m2","m3","m4","m5","m6","m7","m8":
				# Faces of Senzavolto. The even ones wear their wax.
				if shot=="m8":
					var h = g.land.road.add(g,1990,4,Vector3(0,0,-60))
					h.actor.rotation.y = 0.
					g.hud.hide()
					g.hero.position = Vector3(3,0,-58)
					for i in 40:
						h.actor.pose(.016,0.,0.,0.,0.)
					g.view()
					g.camera.position = Vector3(-1.3,2.2,-64.)
					g.camera.look_at(Vector3(.1,1.75,-60))
					await shoot("%s/%s.png"%[out,shot])
					continue
				if shot=="m7":
					g.land.road.clear(g)
					var thief = g.land.road.add(g,1960,3,Vector3(0,0,-60))
					g.hero.position = Vector3(1.2,0,-56.8)
					g.yaw = .35
					g.zoom = 3.4
					thief.alert = true
					for i in 34:
						thief.tick(g,.016)
					settle(30)
					g.view()
					await shoot("%s/%s.png"%[out,shot])
					continue
				var town = g.land.road.town
				g.archive.choice = 1
				g.land.road.knocked = true
				town.met = true
				town.tasks = [3,3,3] if shot in ["m1","m3","m5"] else [0,0,0]
				town.thanked = shot=="m5"
				g.refresh()
				g.hud.hide()
				var who = town.actors[int(shot[1])/2 if shot!="m5" else 3] if shot!="m6" else town.actors[4]
				g.hero.position = who.position+Vector3(0,0,9)
				g.view()
				for i in 30:
					who.get_meta("look").converse(who,.03,3.)
				var way: Vector3 = -who.global_basis.z
				var eye := 1.55 if shot in ["m0","m1","m5"] else 1.75
				g.camera.position = who.position+way.rotated(Vector3.UP,.35)*1.25+Vector3.UP*eye
				g.camera.look_at(who.position+Vector3.UP*(eye-.03))
				await shoot("%s/%s.png"%[out,shot])
				continue
			"c0","c1","c2","c3","c4","c5","c6":
				# The court, from the stair to the tower.
				g.land.road.rehearse(g,"corte")
				g.land.road.court.opened = shot!="c0"
				g.land.road.court.silenced = shot in ["c5"]
				g.refresh()
				g.hero.position = g.land.walkable(Vector3(0,0,-212),[Vector3(0,0,-192),Vector3(0,0,-199),Vector3(0,0,-209.5),Vector3(2.6,0,-224),Vector3(-2,0,-224.6),Vector3(0,0,-231),Vector3(0,0,-226)][int(shot[1])])
				g.yaw = [0.,0.,0.,.45,-.5,0.,PI][int(shot[1])]
				g.hero.rotation.y = g.yaw
				g.look_pitch = INF
				g.zoom = 5.6
				for i in {"c3":32,"c4":150}.get(shot,26):
					if shot in ["c3","c4"] and g.foes.has(1990):
						for key in [1980,1981,1982]:
							if g.foes.has(key):
								g.land.road.remove(g,key)
								g.land.road.rests[key] = 99.
						if shot=="c4" and i==27:
							g.foes[1990].wind = 0.
							g.foes[1990].sequence = 3
							g.foes[1990].prepare(g.hero.position)
					g.health = 100
					g._physics_process(1./60)
				g.hud.visible = shot in ["c3","c4"]
			"k0","k1","k2","k3","k4","k5","k6":
				# The tower: arrival, the king, the shades, the voice, the choice.
				g.land.road.rehearse(g,"finale")
				var tower = g.land.road.tower
				g.land.road.court.seen = true
				tower.greeted = true
				tower.depth = {"k3":1,"k4":2,"k5":2,"k6":2}.get(shot,0)
				tower.fallen = shot=="k5"
				g.refresh()
				tower.climb(g)
				g.hero.position = tower.CENTER+[Vector3(0,0,9),Vector3(0,0,-3.4),Vector3(-1.5,0,-3.),Vector3(0,0,4.4),Vector3(.6,0,2.4),Vector3(0,0,2.6),Vector3(0,0,3.2)][int(shot[1])]
				g.yaw = [0.,.35,-.5,.2,.3,0.,PI*.8][int(shot[1])]
				g.hero.rotation.y = g.yaw
				g.look_pitch = INF
				g.zoom = 5.6
				for i in {"k0":20,"k1":12,"k2":70,"k3":190,"k4":190,"k5":120,"k6":150}[shot]:
					g.health = 100
					g._physics_process(1./60)
				if shot=="k5":
					g.action(KEY_E)
				g.hud.visible = shot in ["k2","k3","k4","k5"]
			"k7":
				# The king and the shades up close.
				g.land.road.rehearse(g,"finale")
				g.land.road.court.seen = true
				g.land.road.tower.greeted = true
				g.refresh()
				g.land.road.tower.climb(g)
				g._physics_process(.016)
				g.hud.hide()
				var line := []
				for i in 4:
					var who = g.land.road.tower.raise(g,2000+i,5 if i==0 else 6,g.land.road.tower.CENTER+Vector3([0.,-2.4,2.3,4.2][i],0,-5.5 if i==0 else -6.))
					who.actor.rotation.y = PI
					line.append(who)
				for i in 40:
					for who in line:
						who.actor.pose(.016,0.,0.,0.,0.)
				g.view()
				g.camera.position = g.land.road.tower.CENTER+Vector3(1.4,1.7,-1.1)
				g.camera.look_at(g.land.road.tower.CENTER+Vector3(.6,1.75,-5.5))
				await shoot("%s/%s.png"%[out,shot])
				continue
			"n1","n2","n3","n4":
				# Pages of the ending.
				g.land.road.rehearse(g,"finale")
				g.land.road.court.seen = true
				var end = g.land.road.tower
				end.fallen = true
				end.depth = 2
				g.village.heard = 1 if shot=="n1" else 7
				g.refresh()
				end.climb(g)
				if shot=="n1":
					end.choose(g)
				elif shot=="n2":
					end.confirm(g,1)
				elif shot=="n3":
					end.seal(g,1)
				else:
					g.stage = 4
					end.seal(g,3)
					end.homecoming(g)
			"e1","e2","e3","e4","e5","e6":
				# The valley after each ending.
				g.land.road.rehearse(g,"finale")
				g.land.road.court.seen = true
				g.land.road.tower.fallen = true
				g.land.road.tower.ending = (int(shot[1])-1)%3+1
				g.hero.position = Vector3(0,0,3) if int(shot[1])<4 else Vector3(0,0,-56)
				g.refresh()
				g.yaw = 0.
				g.hero.rotation.y = 0.
				g.look_pitch = INF
				g.zoom = 5.6
				for i in 40:
					g.health = 100
					g._physics_process(1./60)
				g.hud.visible = false
			"b0","b1","b2","b3","b4":
				# Collar, ruff, wolf and fox at close range.
				g.land.road.rehearse(g,"strada")
				g.hud.visible = false
				g.forms.choose(1 if shot=="b0" else 2)
				if shot=="b2":
					g.forms.charge = 3
					g.forms.toggle()
				if shot in ["b3","b4"]:
					g.feather = true
					g.brina.step = 4
					g.brina.bond = 1
					g.brina.refresh(g)
				g.hero.position = Vector3(1.4,0,8.5)
				g.yaw = [2.5,2.5,2.3,2.1,-.4][int(shot[1])]
				g.zoom = 3.4 if shot!="b2" else 5.
				if shot=="b2":
					g.hero.position = Vector3(0,0,9)
				for i in 30:
					g._physics_process(1./60)
				if shot in ["b3","b4"]:
					g.hero.visible = false
					g.brina.fox.position = g.hero.position
					g.brina.fox.rotation.y = 0.
			"q0","q1","q2","q3","q4":
				g.land.road.rehearse(g,"strada")
				g.skin.fingers()
				g.hero.position = Vector3(0,0,4)
				if shot!="q3":
					for i in [0,2,4,5,7,8,10,12,13,14]:
						g.loot.owned[i] = 1+i%3
					g.loot.worn = [2,7,-1]
					g.satchel.owned = [true,true,true,true]
					g.path.owned = [true,true,true,false]
					g.path.worn = [0,2]
					g.descent.completed = 2
					g.satchel.boots = true
				g.refresh()
				g.CharacterSheet.open(g,[0,0,0,0,2][int(shot[1])])
				if shot=="q0":
					g.CharacterSheet.Wardrobe.select(g,105,-1)
				if shot=="q1":
					g.CharacterSheet.Wardrobe.select(g,-1,7)
			"z0","z1","z2","z3","z4","z5","z6","z7","z8","z9":
				# Every menu page, early and late in the story.
				var page := int(shot[1])
				if page in [1,2,3,4,5,6,8,9]:
					g.land.road.rehearse(g,"corte")
					g.path.branches = [2,1,0]
					g.path.ranks = [1,0,2]
					g.path.owned = [true,true,true,false]
					g.path.worn = [0,2]
					g.satchel.owned = [true,true,false,true]
					g.satchel.fragments = 2
					g.descent.completed = 2
				if page in [4,8]:
					g.land.road.clear(g)
					g.hero.position = g.satchel.SITES[0]
				if page==8:
					g.land.road.town.stones = true
					g.land.road.town.journey(g,1)
				elif page==9:
					g.land.road.town.shop(g)
				else:
					g.CharacterSheet.open(g,[5,5,3,6,2,2,8,7][page],0 if page==4 else -1)
			"x0","x1":
				g.land.road.rehearse(g,"finale")
				if shot=="x0":
					g.land.road.tower.fallen = true
					g.land.road.tower.choose(g)
				else:
					g.skin.touch = true
					g.skin.arrange()
					g.CharacterSheet.open(g,7)
			"onda0","onda1","onda2","onda3","onda4","onda5","onda6","onda7":
				# The Echo at four moments, then other classes.
				var turn := int(shot[4])
				g.land.road.rehearse(g,"strada")
				g.impact.clear()
				g.path.job = [0,0,0,0,1,2,4,5][turn]
				preload("res://wanderer.gd").dress_class(g.hero,g.path.job)
				g.hero.position = Vector3(0,0,-60)
				g.yaw = 0.
				g.zoom = 5.6
				g.refresh()
				for i in 30:
					g.health = 100
					g._physics_process(1./60)
				for key in g.foes:
					if key==g.foes.keys()[0]:
						g.foes[key].actor.position = g.hero.position+Vector3(1.6,0,-2.6)
				g.echo = 0.
				g.attack(true)
				for i in [8,16,26,38,24,24,24,24][turn]:
					g.health = 100
					g._physics_process(1./60)
				g.hud.visible = false
			"y0","y1","y2","y3":
				g.land.road.rehearse(g,"strada")
				g.hud.visible = false
				var kinds := [1,0,2,3]
				var prop = g.land.debris.props.filter(func(p): return p.kind==kinds[int(shot[1])] and p.at.z>-40. and p.at.z<24.)
				prop = prop[0] if prop else g.land.debris.props.filter(func(p): return p.kind==kinds[int(shot[1])])[0]
				g.hero.position = Vector3(prop.at.x-1.1*signf(prop.at.x),0,prop.at.z+1.6)
				g.yaw = 0.
				g.zoom = 4.
				for i in 20:
					g._physics_process(1./60)
				if shot!="y0":
					g.land.debris.shatter(g,prop,(prop.at-g.hero.position).normalized())
					for i in [0,13,9,75][int(shot[1])]:
						g._physics_process(1./60)
				g.hud.visible = false
			"o0","o1","o2","o3","o4":
				# Blows on their way: fan, circle, ring, the moment after, cold light.
				g.land.road.rehearse(g,"strada")
				g.hero.position = Vector3(0,0,-66)
				g.yaw = 0.
				g.zoom = 6.
				var Husk = preload("res://husk.gd")
				for f in g.foes.values():
					f.actor.queue_free()
				g.foes.clear()
				var role: int = [Husk.HUSK,Husk.DIGGER,Husk.DIGGER,Husk.DIGGER,Husk.MOURNER][int(shot[1])]
				var id := 1990
				var foe = Husk.new(g.land,id,role,Vector3(.6,0,-69.2),1)
				g.foes[id] = foe
				g.remaining[id] = foe.vital
				foe.alert = true
				foe.face(g.hero.position,9.)
				foe.sequence = [0,1,2,1,0][int(shot[1])]
				foe.prepare(g.hero.position)
				var steps := int(foe.duration*60.*[.6,.8,.7,1.,.75][int(shot[1])])+(5 if shot=="o3" else 0)
				for i in steps:
					foe.tick(g,1./60)
				g.view()
				if shot=="o3":
					await create_timer(.12).timeout
			"w0","w1","w2":
				g.land.road.rehearse(g,"strada")
				g.path.curse = 1
				g.forms.choose(1)
				g.refresh()
				g.hero.position = Vector3(0,0,4)
				g.yaw = [0.,2.6,.8][int(shot[1])]
				g.zoom = [4.6,3.6,3.][int(shot[1])]
				g.forms.left = 0.
				g.forms.charge = 3
				g.forms.toggle()
				for i in 40:
					g._physics_process(1./60)
				g.hud.visible = false
			"t0","t1","t2","t3":
				# Phone: 19.5 by 9, a finger already on the glass.
				g.land.road.rehearse(g,"strada" if shot!="t2" else "corte")
				g.path.curse = 1
				g.refresh()
				g.hero.position = [Vector3(0,0,4),Vector3(0,0,8.5),Vector3(0,1.7,-224),Vector3(0,0,-31)][int(shot[1])]
				g.yaw = 0. if shot!="t1" else -.5
				g.look_pitch = INF
				g.zoom = 5.6
				g.skin.fingers()
				if shot=="t2":
					g.land.road.court.opened = true
					g.refresh()
				for i in 70 if shot=="t2" else 20:
					g.health = 82
					g._physics_process(1./60)
				g.hud.visible = true
				if shot=="t0":
					g.pad.engage(Vector2(150,500))
					g.pad.move(Vector2(190,420))
			"trade":
				g.hero.position = g.satchel.SITES[0]+Vector3(1.8 if g.satchel.SITES[0].x<0 else -1.8,0,1.)
				g.hero.threatened = false
				g.yaw = .9 if g.satchel.SITES[0].x<0 else -.9
				settle(40)
			"sheet":
				g.CharacterSheet.open(g)
				await process_frame
				await process_frame
			"face","foe","swing","fall":
				var actor = g.land.mira if shot=="face" else g.foes[-5].actor
				var look = actor.get_meta("look") if shot=="face" else actor.look
				g.hud.hide()
				g.hero.position = Vector3(3,0,12)
				look.casting = .97 if shot=="swing" else -1.
				for i in 40:
					if shot=="face":
						look.converse(actor,.016,3.)
					else:
						actor.pose(.016,0.,0.,0.,0.)
				g.view()
				var front: Vector3 = -actor.global_basis.z.normalized()
				if shot=="fall":
					look.fall(g.land)
					look.player.advance(1.1)
				g.camera.position = actor.global_position+front.rotated(Vector3.UP,.5)*(1.5 if shot=="face" else 4.)+Vector3.UP*(1.75 if shot=="face" else 1.8)
				g.camera.look_at(actor.global_position+Vector3.UP*(1.6 if shot=="face" else 1.1))
				await shoot("%s/%s.png"%[out,shot])
				continue
		g.view()
		await shoot("%s/%s.png"%[out,shot])
	print("primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	quit()
