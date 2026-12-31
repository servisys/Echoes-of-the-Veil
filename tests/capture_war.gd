extends SceneTree

# Pictures of the tactical combat, in its yard.
# godot --script res://tests/capture_war.gd -- FOLDER class:row[:mates]... [touch]
const Guide = preload("res://combat_guide.gd")

func _initialize():
	run.call_deferred()

func shot(name_: String):
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await process_frame
	root.get_texture().get_image().save_jpg(OS.get_cmdline_user_args()[0]+"/"+name_+".jpg",.9)
	RenderingServer.render_loop_enabled = false

func run():
	var args := OS.get_cmdline_user_args()
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://war-look.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"tattica")
	g.file = ""
	if "touch" in args:
		g.skin.touch = true
	g.skin.arrange()
	var d = g.duel
	RenderingServer.render_loop_enabled = false
	for word in args.slice(1):
		if not ":" in word:
			continue
		var plan: PackedStringArray = word.split(":")
		var row := int(plan[1])
		d.yard.pick(g,plan[0],10,false)
		d.company = Array(plan[2].split(",")) if plan.size()>2 else []
		d.yard.restart(g,row)
		g.close()
		var foe = g.foes.values()[0]
		g.hero.position = foe.actor.position+Vector3(0,0,10. if d.far(g) else 3.)
		g.zoom = 7.4
		foe.alert = true
		for i in 420:
			if d.casting.is_empty() and d.advised and i<400:
				var key: int = d.advised
				if key in [KEY_5,KEY_6,KEY_7]:
					g.battle_bar.activate(4+key-KEY_5)
				elif key in [KEY_8,KEY_9]:
					g.battle_bar.activate(key)
				elif key!=KEY_V:
					g.action(key)
			g._physics_process(1./30.)
			if i>240 and g.foes.values().any(func(f): return f.wind>.6 and f==g.battle_bar.current()):
				break
			if i%8==0:
				await process_frame
		await shot("guerra_%s_%d%s"%[plan[0],row,"_tel" if "touch" in args else ""])
	g.free()
	quit()
