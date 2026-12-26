extends "res://tests/client.gd"

# Pictures of a group in the slow fight, from the screen of one of its members.
# Start a host, then a member for the camera and others with "--headless":
# xvfb-run godot --rendering-driver opengl3 --resolution 1408x648 --script res://tests/capture_party.gd -- --join --slot=1 --out=FOLDER --class=mago --touch
const NAMES := ["Alda","Bruno","Cloe","Dario"]

func option(key: String) -> String:
	for word in OS.get_cmdline_user_args():
		if word.begins_with("--"+key+"="):
			return word.get_slice("=",1)
	return ""

func shot(name_: String):
	if option("out")=="":
		return
	RenderingServer.render_loop_enabled = true
	for i in 5:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(option("out")+"/"+name_+".jpg",.92)
	RenderingServer.render_loop_enabled = false
	print("SHOT ",name_)

func run():
	var game = preload("res://world.tscn").instantiate()
	root.add_child(game)
	var party = game.party
	var seat: int = party.slot
	# Without a graphics card a drawn frame is slow: only those of the album are.
	RenderingServer.render_loop_enabled = false
	if "--touch" in OS.get_cmdline_user_args():
		game.skin.touch = true
	while not party.players.has(seat):
		await process_frame
	party.present.rpc_id(1,seat%5,preload("res://visage.gd").any(seat%5),NAMES[seat-1])
	await walk(game,game.land.MIRA+Vector3(-1.4,0,seat*.7-1.))
	party.calling.rpc_id(1,"vocation",option("class"))
	while party.players[seat].vocation!=option("class") or party.players.size()<int(option("party")):
		await process_frame
	if option("out"):
		await create_timer(2.).timeout
		await shot("villaggio")
		game.action(KEY_G)
		await create_timer(.6).timeout
		await shot("compagnia")
		preload("res://party_look.gd").open(game)
		await create_timer(.6).timeout
		await shot("stirpi")
		preload("res://party_look.gd").face(game,2)
		await create_timer(.8).timeout
		await shot("volto")
		preload("res://party_look.gd").shut(game)
		game.duel.explain(game)
		await create_timer(.6).timeout
		await shot("spiegazione")
		game.close()
		game.choosing = false
		game.set_physics_process(true)
	else:
		await create_timer(float(option("wait"))).timeout
	create_timer(4.).timeout.connect(album.bind(game))
	await combat(game)
	await shot("vittoria")
	await create_timer(1.5).timeout
	await shot("vittoria2")
	quit()

func album(game):
	var party = game.party
	for i in 14:
		var foe = game.duel.foe
		print(i," war ",game.duel.fighting," foe ",foe.at," cracks ",foe.cracks," wind ",foe.wind," life ",party.boss)
		await shot("scontro%02d"%i)
		await create_timer(2.).timeout
