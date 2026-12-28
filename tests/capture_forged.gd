extends SceneTree

# The first gear of a class, made by art/forged.py:
# godot --script res://tests/capture_forged.gd -- <looks|gear|poses> <picture.png> [turn] [class]
# looks: every origin, man and woman. gear: with things found on the road.
# poses: moments of the animations.
const Heroes = preload("res://heroes.gd")
const Visage = preload("res://visage.gd")
const POSES := [["Idle",.2],["Walk",.3],["Sprint",.2],["Slash1",.35],["Slash2",.4],["Slash3",.45],["Thrust",.35],["Guard",.3],["Roll",.35],["Jump",.3],["Cast",.4],["Topple",.8],["Death",1.2],["Hit",.15]]
# what is worn: boots, ring, mantle and shoulders, helm, armour, gloves, trousers
const GEAR := [[0,-1,-1,-1,-1,-1,-1],[1,-1,-1,-1,-1,-1,-1],[0,1,-1,-1,-1,-1,-1],[0,-1,0,-1,-1,-1,-1],[0,-1,-1,7,-1,-1,-1],[0,-1,-1,6,10,-1,-1],[0,-1,-1,-1,11,-1,-1],
	[0,-1,-1,-1,12,-1,-1],[0,-1,-1,-1,13,-1,-1],[0,-1,-1,-1,14,-1,-1],[0,-1,-1,-1,-1,16,-1],[0,-1,-1,-1,-1,-1,19],[0,-1,-1,-1,-1,-1,21],[1,1,0,8,14,18,21]]
func _initialize(): run.call_deferred()
func run():
	var CS = load("res://character_sheet.gd")
	var a := OS.get_cmdline_user_args()
	var mode: String = a[0]
	var job: String = a[3] if a.size()>3 else "guerriero"
	var count := 10 if mode=="looks" else 14
	var columns := 5 if mode=="looks" else 7
	var size := Vector2(360,520)
	var grid := GridContainer.new(); grid.columns = columns; root.add_child(grid)
	for i in count:
		var p := Heroes.Portrait.new()
		if mode=="looks": p.path.origin = i%5
		p.path.choose(job)
		var face = Visage.plain(); face[Visage.SEX] = i/5 if mode=="looks" else i%2
		p.path.visage = face
		if mode=="gear":
			var worn: Array = GEAR[i]
			p.satchel.boots = worn[0]; p.path.ring = worn[1]; p.path.worn = [worn[2],3 if worn[2]>=0 else -1]
			for k in 4: p.loot.worn[k+1] = worn[k+3]
		CS.portrait(p,grid,size)
		var actor: Node3D = grid.get_child(-1).find_child("Preview",true,false)
		if mode=="poses":
			for tree in actor.find_children("*","AnimationTree",true,false): tree.active = false
			for player in actor.find_children("*","AnimationPlayer",true,false):
				player.play(POSES[i][0]); player.seek(POSES[i][1],true); player.pause()
		if a.size()>2: actor.rotation.y = float(a[2])
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(Vector2(columns,ceili(count/float(columns)))*(size+Vector2(4,4)))
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(a[1])
	quit()
