extends SceneTree

const Gear = preload("res://relics.gd")

func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func run():
	var file = "user://relics-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	g.action(KEY_B)
	g.panel.find_child("Equipment",true,false).pressed.emit()
	assert(g.panel.find_child("Item0",true,false).disabled)
	g.panel.find_child("SwitchRelics",true,false).pressed.emit()
	assert(g.panel.find_child("Pair0",true,false).disabled)
	Gear.choose(g,1)
	assert(Gear.active(g.path)==Gear.NONE)
	g.stage = 4
	g.path.owned = [true,true,true,true]
	g.remaining = {-30:500}
	g.spawn()
	g.hero.position = Vector3(1,0,-30)
	Gear.open(g,true)
	for link in range(1,5):
		g.panel.find_child("Pair%d"%(link-1),true,false).pressed.emit()
		assert(Gear.active(g.path)==link)
		assert(g.panel.find_child("ActiveEffect",true,false).text==Gear.EFFECTS[link])
		var cloth = g.hero.get_node("Cloak").material_override
		assert(cloth.get_shader_parameter("mantle")==g.path.worn[1])
		assert(cloth.get_shader_parameter("seal")==g.path.worn[0])
		g.close()
		g.dash = .9
		g.guard = 0
		if link in [Gear.BASTION,Gear.CURRENT]:
			for i in 3:
				g.strike = 0
				g.action(KEY_J)
				if i==2:
					# Changing gear after launch cannot change the pending hit.
					g.action(KEY_I)
				g.impact.advance(g,.42)
			assert((g.guard==.65 and g.dash==.9) if link==Gear.BASTION else (g.dash==0 and g.guard==0))
		elif link==Gear.FROST:
			g.action(KEY_K)
			g.impact.advance(g,.75)
			assert(g.foes[-30].root==2.5)
		else:
			var boss = g.foes[-30]
			boss.root = 0
			g.hero.position.z = -29
			boss.prepare(g.hero.position)
			boss.tick(g,.6)
			g.dash = 0
			g.echo = 6.
			g.evade()
			assert(g.echo==0)
		Gear.open(g,true)
	g.free()
	g = start(file)
	assert(Gear.active(g.path)==Gear.REFLUX)
	Gear.open(g)
	g.panel.find_child("Item3",true,false).pressed.emit()
	assert(g.path.worn==[1,-1] and Gear.active(g.path)==Gear.NONE)
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.3).timeout
	print("PASS relics")
	quit()
