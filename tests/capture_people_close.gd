extends SceneTree

# One people from every side: godot --script res://tests/capture_people_close.gd -- <origin> <picture.png> [face|body|worn|move|back|hair|brow|page] [sex]
# face: front, three quarters, side, behind, man above and woman below.
# body: the same with the whole figure. worn: three classes of the people,
# front and behind. move: moments of the clips, back: the same from behind.
# hair: every style. brow: where the hair begins, larger.
# page: every choice of the page of the looks, one entry on each line.
const Heroes = preload("res://heroes.gd")
const Visage = preload("res://visage.gd")
const TURNS := [0.,.6,PI/2.,PI]
const POSES := [["Idle",.2],["Walk",.3],["Sprint",.3],["Slash1",.42],["Slash3",.45],["Roll",.45],["Hit",.4],["Parry",.5]]

func _initialize():
	run.call_deferred()

func run():
	var sheet = load("res://character_sheet.gd")
	var a := OS.get_cmdline_user_args()
	var origin := int(a[0])
	var mode: String = a[2] if a.size()>2 else "face"
	var jobs: Array = load("res://races.gd").classes(origin)
	var rows := []
	match mode:
		"face","body":
			for sex in 2:
				for turn in TURNS:
					rows.append({"sex":sex,"turn":turn})
		"worn":
			for turn in [.35,PI+.4]:
				for i in 4:
					rows.append({"sex":i%2,"turn":turn,"job":jobs[i*(jobs.size()-1)/3]})
		"move","back":
			for pose in POSES:
				rows.append({"sex":int(a[3]) if a.size()>3 else 0,"turn":.9 if mode=="move" else PI+.5,"pose":pose,"job":jobs[0]})
		"hair":
			for turn in [.5,PI+.5]:
				for i in 11:
					rows.append({"sex":int(a[3]) if a.size()>3 else 0,"turn":turn,"hair":i+1})
		"brow":
			# Where the hair begins, twice as large: own, shaved sides, plait, long.
			for sex in 2:
				for style in [0,4,9,7]:
					rows.append({"sex":sex,"turn":.55,"hair":style})
		"page":
			for field in range(1,Visage.FIELDS.size()):
				for i in 12:
					var there: bool = i<Visage.count(field,origin,int(a[3]))
					rows.append({"sex":int(a[3]),"turn":.45,"field":[field,i]} if there else {})
	var columns: int = {"hair":11,"page":12}.get(mode,4)
	var near := func(row): return mode in ["face","hair","brow"] or mode=="page" and row.field[0]>Visage.BUILD
	var size := Vector2(300,330) if mode=="page" else Vector2(760,860) if mode=="brow" else Vector2(380,430) if mode in ["face","hair"] else Vector2(330,480)*float(OS.get_environment("BIG") if OS.has_environment("BIG") else "1")
	var grid := GridContainer.new()
	grid.columns = columns
	root.add_child(grid)
	for row in rows:
		if row.is_empty():
			var gap := Control.new()
			gap.custom_minimum_size = size
			grid.add_child(gap)
			continue
		var p := Heroes.Portrait.new()
		p.path.origin = origin
		p.path.choose(row.get("job","guerriero"))
		var look := Visage.plain()
		look[Visage.SEX] = row.sex
		look[Visage.HAIR] = row.get("hair",0)
		if row.has("field"):
			look[row.field[0]] = row.field[1]
		p.path.visage = look
		p.whole = mode in ["worn","move","back"]
		sheet.portrait(p,grid,size)
		var actor: Node3D = grid.get_child(-1).find_child("Preview",true,false)
		if row.has("pose"):
			actor.look.show_pose(row.pose[0],row.pose[1]) if actor.look.has_method("show_pose") else still(actor,row.pose)
		if near.call(row):
			sheet.approach(grid.get_child(-1))
		actor.rotation.y = row.turn
		if near.call(row):
			centre.call_deferred(actor)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(Vector2(columns,ceili(rows.size()/float(columns)))*(size+Vector2(4,4)))
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(a[1])
	quit()

func still(actor: Node3D,pose: Array):
	actor.look.school()
	for player in actor.find_children("*","AnimationPlayer",true,false):
		player.play(pose[0])
		player.seek(pose[1]*player.current_animation_length,true)
		player.pause()

# A bent back carries the head out of the picture seen from the side.
func centre(actor: Node3D):
	for i in 4:
		await process_frame
	var bones: Skeleton3D = actor.look.skeleton
	var off: Vector3 = bones.global_transform*bones.get_bone_global_pose(bones.find_bone("Head"))*Vector3.ZERO-actor.global_position
	# The stance is added after the clip and is not in the pose read here.
	var stoop: float = load("res://posture.gd").RACE.get(int(OS.get_cmdline_user_args()[0]),{}).get("stoop",0.)
	actor.global_position -= Vector3(off.x-sin(actor.rotation.y)*(.05+maxf(0.,stoop)*.30),0.,0.)
