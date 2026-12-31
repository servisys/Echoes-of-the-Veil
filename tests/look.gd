extends Node

# Always the same pictures of the game, to compare one version with another.
# On the web tests/look.sh puts this in place of the main scene; natively:
# godot res://tests/look.tscn -- FOLDER [name...]
const SHOTS := ["borgo","abbazia","archivio","scontro"]
var g
var shown := ""

func _ready():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://look.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://look.cfg"))
	add_child(g)
	g.file = ""
	g.set_physics_process(false)
	for node in g.get_children():
		if node is CanvasLayer and node!=g.hud and node.get_script()==preload("res://overture.gd"):
			node.queue_free()
	if not OS.has_feature("web"):
		var args := OS.get_cmdline_user_args()
		get_viewport().msaa_3d = Viewport.MSAA_2X
		if args.size()>1 and args[1]=="low":
			g.quality.choice = 3
			g.quality.steps = g.quality.STEPS
			g.quality.begin()
			args.remove_at(1)
		else:
			# As on a good computer.
			g.quality.choice = 1
			g.quality.desk()
			g.quality.begin()
		if OS.has_environment("LOOK_RAYS"):
			var rays = preload("res://rays.gd").begin(g)
			if rays:
				rays.light.show = int(OS.get_environment("LOOK_RAYS"))-1
			else:
				print("no rays on this card")
		for one in (args.slice(1) if args.size()>1 else SHOTS):
			# Nothing is drawn while the place is prepared. The waits count frames:
			# run with --fixed-fps 60.
			RenderingServer.render_loop_enabled = false
			await arrange(one)
			for i in 20:
				await get_tree().process_frame
			RenderingServer.render_loop_enabled = true
			for i in int(OS.get_environment("LOOK_FRAMES")) if OS.has_environment("LOOK_FRAMES") else 8:
				await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s.png"%[args[0],one])
			print(one," ",tally())
		get_tree().quit()

func tally() -> String:
	var info := RenderingServer
	return JSON.stringify({"draws":info.get_rendering_info(info.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),"triangles":info.get_rendering_info(info.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		"textures_mb":snappedf(info.get_rendering_info(info.RENDERING_INFO_TEXTURE_MEM_USED)/1048576.,.1),"buffers_mb":snappedf(info.get_rendering_info(info.RENDERING_INFO_BUFFER_MEM_USED)/1048576.,.1)})

func _process(_dt):
	if OS.has_feature("web"):
		var want := str(JavaScriptBridge.eval("window.lookWant||''",true))
		if want and want!=shown:
			shown = want
			await arrange(want)
			for i in 6:
				await RenderingServer.frame_post_draw
			JavaScriptBridge.eval("window.lookDone=%s"%JSON.stringify({"shot":want,"info":tally()}),true)

func rest(frames: int):
	for i in frames:
		g.hero.pose(1./60.,0.,g.strike,g.echo,g.rush,g.jump,g.roll,0.)

func arrange(shot: String):
	g.hud.visible = shot in ["scontro","eco","colpo"]
	g.zoom = 7.4
	match shot:
		"strada","corte","finale","isola","mare","secca","stiva","lande","monte","cenere","sale","alba","quadrante","raid","largo":
			g.land.road.rehearse(g,shot)
			g.close()
			g.refresh()
			for i in 30:
				g._physics_process(1./30.)
			g.close()
		"ponte","fiume":
			g.hero.position = Vector3(-1.5,0,41.5) if shot=="ponte" else g.land.terra.on(-34.,42.)
			g.yaw = .35 if shot=="ponte" else -.5
			g.hero.rotation.y = g.yaw
			rest(40)
		"cascata":
			g.hero.position = g.land.terra.on(-355.,29.)
			g.yaw = 1.45
			g.hero.rotation.y = g.yaw
			rest(40)
		"borgo":
			g.hero.position = Vector3(.4,0,13)
			g.yaw = 0.
			g.hero.rotation.y = 0.
			rest(40)
		"abbazia":
			g.hero.position = Vector3(0,0,-20)
			g.yaw = 0.
			g.hero.rotation.y = 0.
			rest(40)
		"archivio":
			g.land.road.rehearse(g,"archivio")
			g.close()
			g.refresh()
			g.hero.position = g.archive.CENTER+Vector3(0,0,9)
			g.yaw = .1
			g.hero.rotation.y = 0.
			rest(40)
		"scontro","eco","colpo":
			seed(7)
			g.land.road.rehearse(g,"scontro")
			g.close()
			g.refresh()
			g.duel.restart(g,1)
			g.duel.lessons = 4
			g.close()
			g.hero.position = g.foes.values()[0].actor.position+Vector3(0,0,2.6)
			for i in 40:
				if g.duel.casting.is_empty() and g.duel.advised and i<38:
					g.action(g.duel.advised)
				g._physics_process(1./30.)
				if i%7==0:
					await get_tree().process_frame
			if shot!="scontro":
				# The light of a spell, or of a heavy blow, at its height. It lives
				# in real time, and software drawing is slower than the light.
				g.land.air.set_process(false)
				var foe = g.foes.values()[0]
				if shot=="eco":
					g.impact.cast(g.land,g.hero,maxi(0,g.path.job),true,5.)
				else:
					g.heft.contact(g,foe.actor,true,false,Color("ffce68"),false)
				for i in (7 if shot=="eco" else 3):
					g._physics_process(1./60.)
	for i in 30:
		g.view()
