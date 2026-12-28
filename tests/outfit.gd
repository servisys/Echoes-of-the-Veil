extends SceneTree

# Every piece of equipment must change the visible hero and the portrait.
func _initialize():
	run.call_deferred()

func seen(look) -> Array:
	var list := []
	for id in look.pieces:
		if id not in ["Hero","Helm","Skirt"] and look.pieces[id].visible:
			list.append(String(id))
	list.sort()
	return list

# The weapon of the class, in a hand that found nothing better.
func own(look) -> MeshInstance3D:
	return look.grip.find_child("WpForged" if look.gear[6]==0 else "Weapon%d"%look.gear[6],true,false)

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://outfit-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.view()
	var look = g.hero.look
	assert(seen(look)==[] and own(look) and not look.weapon.visible and not look.staff.visible)
	var dull: float = own(look).get_parent().scale.y
	g.stage = 2
	g.remaining = {}
	g.path.owned = [true,true,true,true]
	g.satchel.owned = [true,true,true,true]
	g.descent.completed = 3
	assert(g.satchel.wear_ring(g,0))
	g.view()
	assert(seen(look)==["ArmGem","Arms"])
	# Two rings show one stone on each arm.
	assert(g.satchel.wear_ring(g,1,true))
	g.view()
	assert(seen(look)==["Arms"] and look.gems[0].visible and look.gems[1].visible)
	assert(g.satchel.wear_ring(g,-1,true))
	g.view()
	assert(seen(look)==["ArmGem","Arms"] and not look.gems[0].visible)
	# Gloves and trousers are skinned to the hero, earrings hide under a helm.
	for id in g.loot.FINDS.size():
		if g.loot.FINDS[id][1]<3:
			continue
		g.loot.worn.fill(-1)
		g.loot.worn[g.loot.FINDS[id][1]] = id
		g.view()
		assert(not look.extras.is_empty())
		for piece in look.garb:
			assert(piece.mesh and piece.layers!=0 and piece.skin.get_bind_count()>0)
			for i in piece.skin.get_bind_count():
				assert(look.skeleton.find_bone(piece.skin.get_bind_name(i))>=0)
		g.loot.worn[1] = 7
		g.view()
		if g.loot.FINDS[id][1]==g.loot.EAR:
			assert(look.extras.size()==1)
	g.loot.worn.fill(-1)
	g.satchel.wear(g,3)
	g.view()
	assert(seen(look)==["ArmGem","Arms","Boots"])
	g.equip(0)
	g.equip(2)
	g.view()
	assert(seen(look)==["ArmGem","Arms","Boots","Mantle","Shoulders"])
	var bronze: Color = look.pieces.Shoulders.material_override.albedo_color
	g.equip(1)
	g.satchel.equip_charm(g,3)
	g.view()
	assert(look.pieces.Shoulders.material_override.albedo_color!=bronze)
	assert(look.pieces.Amulet.visible and look.pieces.Gem.visible)
	g.satchel.wear(g,1)
	g.view()
	assert(own(look).get_parent().scale.y>dull)
	g.satchel.wear(g,2)
	g.view()
	assert(look.staff.visible and not look.weapon.visible and not own(look))
	g.CharacterSheet.open(g)
	await process_frame
	var portrait = g.panel.find_child("Preview",true,false).look
	assert(seen(portrait)==seen(look) and portrait.staff.visible)
	g.close()
	assert(g.satchel.wear_ring(g,-1))
	g.view()
	assert(not look.pieces.Arms.visible)
	DirAccess.remove_absolute(g.file)
	# Every origin has a build, a head and a trait that survives a helm.
	g.close()
	g.land.road.rehearse(g,"origini")
	var builds := []
	for origin in 5:
		g.path.origin = origin
		for helm in [-1,6]:
			g.loot.worn[1] = helm
			look.outfit(g)
			var parts := []
			for node in look.traits:
				for part in node.find_children("*","GeometryInstance3D",true,false):
					assert(part.layers!=0)
					parts.append(part)
			assert(not look.pieces.Helm.visible)
			assert(parts.size()>=(3 if helm<0 else 1))
		assert(look.scale not in builds)
		builds.append(look.scale)
	g.loot.worn[1] = -1
	look.outfit(g)
	# Every class is dressed in its own way, and a woman's chest is covered.
	var Garb = preload("res://garb.gd")
	var Vocations = preload("res://vocations.gd")
	var clothes := []
	assert(Garb.SETS.size()==Vocations.ALL.size())
	for id in Vocations.ALL:
		g.path.choose(id)
		for sex in 2:
			g.path.visage[0] = sex
			look.outfit(g)
			var body: MeshInstance3D = look.pieces.Hero
			assert(body.mesh.get_surface_count()>0 and body.mesh not in clothes)
			assert(body.skin.get_bind_count()>0 and body.mesh.get_faces().size()/3<30000)
			clothes.append(body.mesh)
			for piece in Garb.choice(look,g.path.attire(),sex==1,false):
				assert(Garb.piece(piece))
			assert(sex==0 or not "TopStrap" in Garb.SETS[g.path.attire()][0] or "Bind" in Garb.choice(look,g.path.attire(),true,false))
	# The forged steel of the warrior hangs on the bones of the other clothes, and
	# gives way to the plate of old under what is found on the road.
	g.path.choose("guerriero")
	look.outfit(g)
	var forged := ["TopForged","ShForged","ArmForged","LegForged","BootForged"]
	var had: Array = look.gear.duplicate()
	look.gear[1] = 0
	look.gear[3] = -1
	look.gear[5] = -1
	var bare_: Array = Garb.choice(look,0,false,false)
	assert(forged.all(func(id): return id in bare_ and Garb.painted(id)=="forged"))
	var scene_: Node3D = load("res://assets/characters/forged.glb").instantiate()
	for part: MeshInstance3D in scene_.find_children("*","MeshInstance3D",true,false):
		if part.skin:
			assert(part.skin.get_bind_count()==Garb.skin_.get_bind_count())
			for i in part.skin.get_bind_count():
				assert(part.skin.get_bind_name(i)==Garb.skin_.get_bind_name(i) and part.skin.get_bind_pose(i).is_equal_approx(Garb.skin_.get_bind_pose(i)))
	scene_.free()
	look.gear[1] = 1
	look.gear[3] = 0
	look.gear[5] = 0
	var over: Array = Garb.choice(look,0,false,false)
	assert("LegPlate" in over and "ArmPlate" in over and "TopForged" in over)
	assert(not over.any(func(id): return id in ["LegForged","BootForged","ArmForged","ShForged"]))
	# The leather of the thief and the coat of the mage hang on the same bones,
	# and give way in the same places.
	for row in [["ladro",2,"Thief","TopJerkin"],["mago",1,"Mage","TopRobe"]]:
		g.path.choose(row[0])
		look.outfit(g)
		assert(g.path.attire()==row[1])
		look.gear[1] = 0
		look.gear[3] = -1
		look.gear[5] = -1
		var kept: Array = look.trophies.duplicate()
		look.trophies = [-1,-1,-1,-1,-1]
		var own_: Array = Garb.choice(look,row[1],false,false)
		for start in ["Top","Sh","Cuff","Boot"]:
			assert(start+row[2] in own_ and Garb.painted(start+row[2])==row[2].to_lower())
		assert(Garb.piece("Wp"+row[2]))
		var file: Node3D = load("res://assets/characters/%s.glb"%row[2].to_lower()).instantiate()
		for part: MeshInstance3D in file.find_children("*","MeshInstance3D",true,false):
			if part.skin:
				assert(part.skin.get_bind_count()==Garb.skin_.get_bind_count())
				for i in part.skin.get_bind_count():
					assert(part.skin.get_bind_name(i)==Garb.skin_.get_bind_name(i) and part.skin.get_bind_pose(i).is_equal_approx(Garb.skin_.get_bind_pose(i)))
		file.free()
		look.gear[1] = 1
		look.gear[3] = 0
		look.gear[5] = 0
		look.trophies = [-1,-1,0,-1,-1]
		var changed: Array = Garb.choice(look,row[1],false,false)
		assert(row[3] in changed and not changed.any(func(id): return id.ends_with(row[2])))
		look.trophies = kept
		look.gear = had.duplicate()
	look.gear = had
	# Armour is larger than life, with the same points, and clears the neck.
	var Bulk = preload("res://bulk.gd")
	var made: Node3D = load("res://assets/characters/garb.glb").instantiate()
	var found := 0
	for part: MeshInstance3D in made.find_children("*","MeshInstance3D",true,false):
		var id := String(part.name)
		if not Bulk.SHOULDERS.has(id):
			assert(Bulk.ARMS.has(id) or Bulk.LEGS.has(id) or Garb.piece(id)==part.mesh)
			continue
		found += 1
		var large: Mesh = Garb.piece(id)
		assert(large.surface_get_array_len(0)==part.mesh.surface_get_array_len(0))
		assert(large.get_aabb().end.x>part.mesh.get_aabb().end.x+.01 and large.get_aabb().end.y>part.mesh.get_aabb().end.y+.01)
		var points: PackedVector3Array = part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var after: PackedVector3Array = large.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for i in points.size():
			assert(absf(points[i].x)>.09 or after[i].is_equal_approx(points[i]))
	made.free()
	assert(found==Bulk.SHOULDERS.size()-1)
	# Found armour is seen over them.
	var before: Mesh = look.pieces.Hero.mesh
	g.loot.worn[2] = 11
	look.outfit(g)
	assert(look.pieces.Hero.mesh!=before)
	g.loot.worn[2] = -1
	look.outfit(g)
	g.forms.choose(2)
	g.forms.charge = 3
	g.forms.toggle()
	assert(not look.visible)
	g.forms.toggle()
	assert(look.visible)
	g.free()
	await create_timer(.5).timeout
	print("PASS outfit")
	quit()
