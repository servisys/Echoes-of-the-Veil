extends SceneTree

# Screenshots of gloves, trousers, jewels, the bag and the tonic button.
# godot --script res://tests/capture_gear.gd -- /tmp/out soft hide plate dusk ember bag market field
const SETS := {"soft":[-1,-1,-1,15,19,23,-1],"hide":[-1,-1,-1,16,20,24,25],"plate":[-1,-1,11,16,21,25,26],"dusk":[-1,-1,12,17,22,26,25],"ember":[-1,-1,14,18,22,27,24],"abyss":[-1,-1,12,28,29,25,26],"herald":[31,-1,36,37,38,39,25],"tide":[32,35,-1,28,21,25,39],"vesper":[33,34,12,17,21,39,25]}
var g

func _initialize():
	run.call_deferred()

func shoot(path: String):
	for i in 3:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)

func settle(frames: int):
	for i in frames:
		g.hero.pose(1./60,0.,g.strike,g.echo,g.rush,g.jump,g.roll,0.)

func run():
	var args := OS.get_cmdline_user_args()
	g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.stage = 2
	g.satchel.delivered = 3
	g.satchel.forged = true
	g.lantern = true
	g.satchel.coins = 60
	g.satchel.tonics = 4
	g.hero.threatened = true
	for shot in args.slice(1):
		g.close()
		if SETS.has(shot.rstrip("b")):
			g.loot.owned.fill(1)
			g.loot.worn = SETS[shot.rstrip("b")].duplicate()
			var many: bool = shot.rstrip("b") in ["dusk","ember"]
			g.satchel.ring = 3 if many else -1
			g.satchel.ring2 = 4 if many else -1
			g.hud.hide()
			g.hero.position = Vector3(0,0,8)
			g.hero.rotation.y = 0.
			g.view()
			g.satchel.apply(g)
			g.hero.look.outfit(g)
			settle(40)
			var way := Vector3(-.5,0,1.) if shot.ends_with("b") else Vector3(.5,0,-1.)
			g.camera.position = g.hero.position+way.normalized()*3.1+Vector3.UP*1.5
			g.camera.look_at(g.hero.position+Vector3.UP*1.05)
		else:
			g.hud.show()
			g.skin.touch = true
			g.health = 55
			g.battle_bar.refresh()
			g.view()
			for i in 3:
				g._physics_process(1./60)
				await process_frame
			match shot:
				"bag","bagring","bagglove":
					g.CharacterSheet.open(g)
					var id: String = {"bag":"DropSlot8","bagring":"Ring0","bagglove":"DrinkTonic"}[shot]
					g.panel.find_child(id,true,false).pressed.emit()
				"worn": g.outfit()
				"wornfull":
					g.loot.owned.fill(1)
					g.loot.worn = SETS.dusk.duplicate()
					g.satchel.ring = 3
					g.satchel.ring2 = 4
					g.satchel.owned.fill(true)
					g.satchel.boots = true
					g.satchel.charm = 2
					g.path.owned.fill(true)
					g.path.worn = [0,2]
					g.outfit()
				"market": g.CharacterSheet.open(g,2)
				"market2":
					g.land.road.town.met = true
					g.CharacterSheet.open(g,2)
				"shop":
					g.hero.position = g.satchel.SITES[0]
					g.CharacterSheet.open(g,2,0)
				# One thing of each quality on the ground, and the notice of a legend.
				"spoils":
					g.hero.position = Vector3(0,0,6)
					for i in 5:
						g.loot.lay(g,{"id":[0,20,2,13,14][i],"coins":0,"at":Vector3((i-2)*1.9,0,1.5-absf(i-2.)*.5),"level":0},Vector3(0,0,2))
					for i in 90:
						g.loot.tick(g,.016)
					g.battle_bar.found("Armatura di brace","Leggendario  •  Indossato • Colpo +6 • Difesa 5",4)
					g.yaw = 0.
					for i in 6:
						g._physics_process(1./60)
						await process_frame
				"baglegend":
					g.loot.owned.fill(2)
					g.CharacterSheet.open(g)
					g.panel.find_child("Find14",true,false).pressed.emit()
				"thirst":
					g.satchel.wait = 13.
					g._physics_process(1./60)
		await shoot("%s/%s.png"%[args[0],shot])
	DirAccess.remove_absolute(g.file)
	quit()
