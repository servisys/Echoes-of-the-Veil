extends SceneTree

# Pictures of the looks one can choose, in build/. Whole figures of the five
# origins, then faces. Run with a display: -s tests/capture_visage.gd
const Heroes = preload("res://heroes.gd")
const Visage = preload("res://visage.gd")
var CharacterSheet
var lean := 0.

func _initialize():
	run.call_deferred()

func look(origin: int,sex: int,more:={}) -> Array:
	var list := Visage.plain()
	list[Visage.SEX] = sex
	for key in more:
		list[key] = more[key]
	return Visage.tidy(list,origin)

func sheet(name_: String,rows: Array,columns: int,size: Vector2,close: bool):
	var grid := GridContainer.new()
	grid.columns = columns
	root.add_child(grid)
	for row in rows:
		var p := Heroes.Portrait.new()
		p.path.origin = row[0]
		p.path.choose(row[2] if row.size()>2 else "guerriero")
		p.path.visage = row[1]
		p.whole = row.size()>3
		CharacterSheet.portrait(p,grid,size)
		if name_ in ["hair","noses"]:
			grid.get_child(-1).find_child("Preview",true,false).rotation.y = 0.
		if name_=="race_behind":
			grid.get_child(-1).find_child("Preview",true,false).rotation.y = PI
		if close:
			CharacterSheet.approach(grid.get_child(-1))
			if lean>0.:
				var eye: Camera3D = grid.get_child(-1).find_child("Preview",true,false).get_viewport().get_camera_3d()
				var aim: Vector3 = eye.position-eye.basis.z*eye.position.distance_to(grid.get_child(-1).find_child("Preview",true,false).position*Vector3(1,0,1)+Vector3(0,eye.position.y,0))
				eye.position = aim+(eye.position-aim).rotated(Vector3.RIGHT,lean)
				eye.look_at(aim)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(Vector2(columns,ceili(rows.size()/float(columns)))*(size+Vector2(4,4)))
	for i in 14:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/visage_%s.png"%name_)
	grid.free()

func run():
	CharacterSheet = load("res://character_sheet.gd")
	DirAccess.make_dir_recursive_absolute("res://build")
	var only := OS.get_cmdline_user_args()
	# "races": the later peoples alone, whole and close.
	if "races" in only:
		for shot in [["race_bodies",Vector2(300,480),false],["race_faces",Vector2(300,360),true]]:
			var some := []
			for sex in 2:
				for origin in [8,9,10,11]:
					some.append([origin,look(origin,sex)])
			await sheet(shot[0],some,4,shot[1],shot[2])
	# "scalps": the hair of every people, from the front and from above.
	if "scalps" in only:
		for tilt in [0.,.62]:
			var some := []
			for sex in 2:
				for origin in 12:
					some.append([origin,look(origin,sex)])
			lean = tilt
			await sheet("scalps%d"%int(tilt>0.),some,12,Vector2(230,280),true)
		# Every style on the two heads that differ most from a man's.
		var many := []
		for origin in [8,11]:
			for i in range(1,11):
				many.append([origin,look(origin,i%2,{Visage.HAIR:i})])
		await sheet("scalps2",many,10,Vector2(230,280),true)
		lean = 0.
	# Two heads, large.
	if "curl" in only:
		lean = .62
		await sheet("curl",[[0,look(0,1)],[7,look(7,1)],[11,look(11,1)],[10,look(10,0)]],2,Vector2(900,900),true)
		lean = 0.
	# Dressed, from the front and from behind, bare and under a helm.
	if "dressed" in only:
		var some := []
		for spec in [[8,"guerriero"],[9,"ranger"],[10,"monaco"],[11,"barbaro"],[8,"negromante"],[9,"mago"],[10,"paladino"],[11,"druido"]]:
			some.append([spec[0],look(spec[0],int(some.size()>3)),spec[1],true])
		await sheet("race_dressed",some,8,Vector2(230,400),false)
		await sheet("race_behind",some,8,Vector2(230,400),false)
	var rows := []
	for sex in 2:
		for origin in 5:
			rows.append([origin,look(origin,sex)])
	if only.is_empty() or "bodies" in only:
		await sheet("bodies",rows,5,Vector2(300,480),false)
	if only.is_empty() or "faces" in only:
		await sheet("faces",rows,5,Vector2(300,360),true)
	for spec in [["noses",Visage.NOSE,7],["mouths",Visage.MOUTH,7],["eyes",Visage.EYES,7],["hair",Visage.HAIR,12]]:
		if only.size() and not spec[0] in only:
			continue
		rows = []
		for sex in 2:
			for i in spec[2]:
				rows.append([0,look(0,sex,{spec[1]:i,Visage.HAIR:i if spec[0]=="hair" else (4 if sex==0 else 8)})])
		await sheet(spec[0],rows,spec[2] if spec[2]<8 else 6,Vector2(240,280),true)
	if only.is_empty() or "beards" in only:
		rows = []
		for i in 4:
			for origin in [0,2,4,5,8,10]:
				rows.append([origin,look(origin,0,{Visage.BEARD:i})])
		await sheet("beards",rows,6,Vector2(240,280),true)
	if only.is_empty() or "builds" in only:
		rows = []
		for origin in [0,2]:
			for sex in 2:
				for i in 5:
					rows.append([origin,look(origin,sex,{Visage.BUILD:i,Visage.HEIGHT:i})])
		await sheet("builds",rows,10,Vector2(150,260),false)
	if only.is_empty() or "colours" in only:
		rows = []
		for origin in 5:
			for i in 6:
				rows.append([origin,look(origin,i%2,{Visage.SKIN:i%5,Visage.DYE:i+1,Visage.IRIS:i,Visage.HAIR:[2,8,5,9,10,6][i],Visage.BEARD:i/2})])
		await sheet("colours",rows,6,Vector2(240,280),true)
	quit()
