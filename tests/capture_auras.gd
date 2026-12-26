extends SceneTree

# Pictures of the effects with their time, on the hero and on two enemies.
# godot --fixed-fps 60 --script res://tests/capture_auras.gd -- FOLDER [mouse] class/path...
func _initialize():
	run.call_deferred()

func run():
	# Only the frames to be saved are drawn. Needs --fixed-fps, and must go if
	# the game ever uses GPU particles.
	RenderingServer.render_loop_enabled = false
	var args := OS.get_cmdline_user_args()
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://auras-look.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"scontro")
	g.file = ""
	var phone := not "mouse" in args
	if phone:
		g.skin.touch = true
		g.skin.arrange()
	var d = g.duel
	for row in args.slice(1):
		if not "/" in row:
			continue
		var way: PackedStringArray = row.split("/")
		g.path.renown = 38
		d.choose(g,way[0])
		g.path.spec = way[1]
		g.close()
		g.refresh()
		d.restart(g,1)
		d.lessons = 4
		for key in [KEY_J,KEY_K,KEY_V,KEY_L,KEY_H,KEY_5,KEY_6,KEY_7]:
			d.seen[d.Lore.shown(g,key)] = true
		var pack: Array = g.foes.values().filter(func(f): return f.pack==1)
		g.hero.position = pack[0].actor.position+Vector3(0,0,7. if d.far(g) else 2.4)
		g.battle_bar.selected = pack[0].actor.get_instance_id()
		for f in pack:
			f.vital = 4000
			g.remaining[f.key] = 4000
		var c = g.craft.c
		for i in 150:
			g.health = maxi(g.health,70)
			if i in [40,70,100]:
				var slot: int = [40,70,100].find(i)
				c.pool = c.cap
				if g.craft.owns([0,1,3][slot]):
					c.trade.act(c,slot,pack[0].key)
				else:
					g.arts.use(g,[0,1,3][slot])
			if i==120:
				# The second enemy carries something too.
				c.dot(pack[1].key,"brace",.1,6,.8,"fuoco")
				c.mark(pack[1].key,"esposto",15.,15.,6.)
			elif d.casting.is_empty() and d.advised in [KEY_J,KEY_K]:
				g.action(d.advised)
			g._physics_process(1./30.)
			if i%10==0:
				await process_frame
		RenderingServer.render_loop_enabled = true
		for i in 5:
			await process_frame
		root.get_texture().get_image().save_jpg("%s/effetti_%s_%s.jpg"%[args[0],way[0],"telefono" if phone else "computer"],.9)
		RenderingServer.render_loop_enabled = false
	quit()
