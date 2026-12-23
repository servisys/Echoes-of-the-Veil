extends SceneTree

func _initialize():
	run.call_deferred()

func capture(name):
	for i in 5:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/"+name+".png")

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-character-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.view()
	await capture("village")
	g.CharacterSheet.open(g)
	await capture("character")
	g.CharacterSheet.open(g,3)
	await capture("talents")
	g.CharacterSheet.open(g,1)
	await capture("satchel")
	g.CharacterSheet.open(g,2)
	await capture("shops")
	g.close()
	g.hero.position = Vector3(0,0,15.5)
	g.yaw = PI
	g.view()
	await capture("market")
	for i in 2:
		g.camera.position = g.satchel.SITES[i]+Vector3(3.2 if i==0 else -3.2,1.58,-1.7)
		g.camera.look_at(g.satchel.stalls[i].position+Vector3.UP*1.35)
		g.hud.hide()
		await capture("stall%d"%i)
	g.hud.show()
	g.hero.position = g.satchel.SITES[0]
	g.hero.position.x += 1.65
	g.satchel.owned = [true,true,true,true]
	g.satchel.boots = true
	g.satchel.tonics = 3
	g.view()
	await capture("trade_hud")
	g.action(KEY_E)
	await capture("merchant")
	g.satchel.owned = [true,false,false,false]
	g.satchel.boots = false
	g.CharacterSheet.open(g,2,0)
	await capture("merchant_start")
	g.stage = 2
	g.satchel.fragments = 5
	g.CharacterSheet.open(g,4)
	await capture("loot")
	g.satchel.owned = [true,true,true,true]
	g.CharacterSheet.open(g,2,0)
	await capture("turn_in")
	g.CharacterSheet.open(g,2)
	await capture("commissions")
	g.stage = 0
	g.close()
	g.hud.hide()
	g.camera.position = Vector3(5,2.1,25)
	g.camera.look_at(Vector3(1,.1,33))
	await capture("river")
	g.hud.show()
	g.hero.position = Vector3(0,0,-7)
	g.yaw = 0.
	g.remaining = {-5:g.wave()[-5]}
	g.spawn()
	g.view()
	await capture("guard_before")
	g.land.sightline.advance(.25,g)
	g.view()
	await capture("guard_after")
	g.hero.position = Vector3(0,0,-3.5)
	g.combat_zoom = 9.2
	g.stage = 1
	g.land.sightline.advance(.25,g)
	g.land.sightline.advance(.6,g)
	var pine = g.foes[-5]
	g.hero.threatened = true
	pine.actor.threatened = true
	for frame in 24:
		g.hero.pose(1./60,0.,0.,0.,0.)
		pine.actor.pose(1./60,0.,0.,0.,0.)
	g.view()
	await capture("stance")
	pine.prepare(g.hero.position)
	pine.wind = .18
	g.battle_bar.activate(0)
	g.view()
	await capture("parry")
	g.action(KEY_V)
	g.hero.pose(.08,0.,0.,0.,0.)
	g.view()
	await capture("riposte")
	g.free()
	quit()
