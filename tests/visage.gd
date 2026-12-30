extends SceneTree

# The looks: what is saved, what an old or a broken save becomes, that every
# choice changes the figure, and that every body stands on its feet.
const Visage = preload("res://visage.gd")
const Figure = preload("res://figure.gd")
const Heroes = preload("res://heroes.gd")
const Roster = preload("res://roster.gd")
var g

func _initialize():
	run.call_deferred()

func pick(field: int,i: int):
	g.panel.find_child("Pick%d_%d"%[field,i],true,false).pressed.emit()

func shelf(i: int):
	g.panel.find_child("Shelf%d"%i,true,false).pressed.emit()

func actor() -> Node3D:
	return g.panel.find_child("Preview",true,false)

# Height of the lower foot over the ground, in metres.
func sole(look) -> float:
	var bones: Skeleton3D = look.skeleton
	var low := INF
	for side in ["ball_l","ball_r"]:
		low = minf(low,(bones.global_transform*bones.get_bone_global_pose(bones.find_bone(side))).origin.y)
	return low/look.stature

func run():
	Heroes.folder = "user://visage-%d"%Time.get_ticks_usec()
	Heroes.ancient = Heroes.folder+"-old.cfg"
	# A look from outside is corrected entry by entry.
	assert(Visage.tidy(null,0)==Visage.plain() and Visage.tidy(["x",2,-1,99,3.5,1],0)==[0,2,0,0,0,1,0,0,0,0,0])
	assert(Visage.tidy([1,0,0,0,0,0,0,0,0,0,1],0)[Visage.BEARD]==0 and Visage.tidy([0,0,0,0,0,0,0,0,0,0,3],2)[Visage.BEARD]==3)
	for i in 200:
		var origin := i%5
		var list := Visage.any(origin)
		assert(Visage.tidy(list,origin)==list and Heroes.finite(list))
	# Each feature moves some of the face, never far, and leaves the first mesh alone.
	for origin in Visage.SKINS.size():
		for sex in 2:
			var plain := Visage.plain()
			plain[Visage.SEX] = sex
			var own: PackedVector3Array = Visage.part("Skin",origin,plain).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for field in [Visage.EYES,Visage.NOSE,Visage.MOUTH]:
				for i in range(1,Visage.count(field,origin)):
					var list := plain.duplicate()
					list[field] = i
					var next: PackedVector3Array = Visage.part("Skin",origin,list).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					var far := 0.
					for v in own.size():
						far = maxf(far,own[v].distance_to(next[v]))
					assert(far>.0008 and far<.036,"%d %d %d %d: %f"%[origin,sex,field,i,far])
	# Every colour of the skin is seen: as a material of its own, and far enough
	# from the others to be told apart.
	for origin in Visage.SKINS.size():
		assert(Visage.twin(origin,0)==0 or not Visage.SCULPTED.has(origin))
		for i in Visage.SKINS[origin].size():
			for j in i:
				var one := Color(Visage.SKINS[origin][i])
				var other := Color(Visage.SKINS[origin][j])
				assert(Vector3(one.r-other.r,one.g-other.g,one.b-other.b).length()>.07,str([origin,i,j]))
	assert(not Visage.dyed(Visage.plain(),Visage.BEAST) and Visage.dyed([1,0,0,0,0,0,0,0,0,0,0],Visage.BEAST) and Visage.dyed(Visage.plain(),0))
	for i in range(1,Visage.BALD):
		assert(Visage.hair(i,0)!=Visage.hair(i,1) and Visage.hair(i,1).get_aabb().size.length()<1.6)
	# No bare patch on the top of any head: what covers the skin under the
	# locks lies outside it, whatever the shape of the skull.
	for origin in Visage.SKINS.size():
		if origin==Visage.BEAST:
			continue
		for sex in 2:
			var bare: PackedVector3Array = Visage.shelf("heads")["Skin%d%d"%[sex,origin]].arrays[Mesh.ARRAY_VERTEX]
			var cover := []
			for v in Visage.hair(7,sex,origin).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if v.y>1.67:
					cover.append(v-Visage.MIDDLE)
			var out := 0
			var all := 0
			for p in bare:
				if p.y<1.705 or absf(p.x)>.055 or p.z<-.05 or p.z>.07:
					continue
				var way: Vector3 = p-Visage.MIDDLE
				var above := 0.
				for lock in cover:
					if lock.angle_to(way)<.20:
						above = maxf(above,lock.length())
				all += 1
				out += int(above<way.length()-.0005)
			assert(all>20 and out<=all/20,str([origin,sex,out,all]))

	# A woman in the same clothes has a waist: the outline itself changes.
	assert(Figure.cut(Vector3(.16,1.07,0.)).x<.16*.9 and Figure.cut(Vector3(.3,1.7,0.))==Vector3(.3,1.7,0.))

	g = preload("res://world.tscn").instantiate()
	g.file = "user://visage-world-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	current_scene = g
	await process_frame
	g.set_physics_process(false)
	# Every body keeps its feet where the first one has them, in every clip.
	var look = g.hero.look
	g.path.visage = Visage.plain()
	look.outfit(g)
	for clip in ["Idle","Jog","Guard"]:
		look.play(clip,0.,0.)
		look.player.advance(0.)
		g.path.origin = 0
		g.path.visage = Visage.plain()
		look.outfit(g)
		var first := sole(look)
		for origin in Visage.SKINS.size():
			for list in [[0,0,0],[1,0,0],[0,1,1],[1,4,4]]:
				g.path.origin = origin
				g.path.visage = Visage.tidy(list,origin)
				look.outfit(g)
				assert(absf(sole(look)-Figure.tread(look.skeleton,Figure.plan(origin,g.path.visage))-first)<.045,"%s %d %s: %f"%[clip,origin,list,sole(look)-first])
				for mesh in look.skeleton.get_children():
					if mesh is MeshInstance3D and mesh.skin:
						assert(mesh.has_meta("cut"))
	# Clothes found later are cut for the same body, an unchanged look costs nothing.
	g.path.origin = 2
	look.outfit(g)
	g.loot.worn[3] = 16
	look.outfit(g)
	assert(look.garb.size()==1 and look.garb[0].get_meta("cut")==look.get_meta("figure"))
	var worn: Skin = look.garb[0].skin
	look.outfit(g)
	assert(look.garb[0].skin==worn)
	g.loot.worn[3] = -1

	# A character from before the looks opens as it was; a new one keeps its own.
	assert(Heroes.create(0,"Prima",3,2,"ladro"))
	var data := Heroes.read(Heroes.path(0))
	data.erase_section_key("path","visage")
	assert(Heroes.write(Heroes.path(0),data) and Heroes.portrait(Heroes.read(Heroes.path(0))).path.visage==Visage.plain())
	Roster.picked = 1
	Roster.draft = {"name":"Vesna","origin":2,"vocation":"ranger","step":1}
	Roster.forge(g)
	for i in 2:
		g.panel.find_child("Next",true,false).pressed.emit()
	var figure := actor()
	pick(Visage.SEX,1)
	pick(Visage.HEIGHT,4)
	shelf(1)
	pick(Visage.SKIN,2)
	shelf(0)
	assert(actor()==figure and g.panel.find_child("Shelf6",true,false).disabled)
	pick(Visage.SEX,0)
	shelf(6)
	pick(Visage.BEARD,1)
	shelf(5)
	pick(Visage.HAIR,8)
	pick(Visage.DYE,3)
	assert(figure.look.find_child("Hair",true,false).mesh==Visage.hair(8,0,2))
	# The picture has the lines of the screen, not those of the interface.
	var frame: Control = g.panel.find_child("Portrait",true,false)
	var lines: int = figure.get_viewport().size.y
	assert(lines==ceili(frame.size.y*maxf(1.,frame.get_viewport_transform().get_scale().y)),str(lines))
	assert(figure.get_viewport().msaa_3d!=Viewport.MSAA_DISABLED)
	shelf(2)
	pick(Visage.EYES,2)
	shelf(3)
	pick(Visage.NOSE,4)
	shelf(4)
	pick(Visage.MOUTH,6)
	# Going back to the class and on again loses nothing.
	g.panel.find_child("Back",true,false).pressed.emit()
	g.panel.find_child("Next",true,false).pressed.emit()
	g.panel.find_child("Next",true,false).pressed.emit()
	g.panel.find_child("Begin",true,false).pressed.emit()
	var wanted := [0,4,0,2,2,0,4,6,8,3,1]
	assert(Heroes.portrait(Heroes.read(Heroes.path(1))).path.visage==wanted)
	await process_frame
	await process_frame
	g = current_scene
	g.set_physics_process(false)
	assert(g.path.visage==wanted and g.save())
	# The same page changes who already travels, in the file and in the world.
	Roster.reshape(g,1)
	shelf(6)
	pick(Visage.BEARD,0)
	g.panel.find_child("Begin",true,false).pressed.emit()
	wanted[Visage.BEARD] = 0
	assert(g.path.visage==wanted and Heroes.portrait(Heroes.read(Heroes.path(1))).path.visage==wanted)
	# To another device and back; a wrong kind of value is refused as a whole.
	var text := Heroes.encode(Heroes.read(Heroes.path(1)))
	assert(Heroes.inspect(text,g.snapshot()).get_value("path","visage")==wanted)
	var broken := Heroes.read(Heroes.path(1))
	broken.set_value("path","visage","x")
	assert(not Heroes.inspect(Heroes.encode(broken),g.snapshot()))
	for seat in Heroes.SEATS:
		Heroes.erase(seat)
	g.close()
	g.queue_free()
	await create_timer(.5).timeout
	print("PASS visage")
	quit()
