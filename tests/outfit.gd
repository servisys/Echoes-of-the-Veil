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
	return look.grip.find_child("WpForged" if look.gear[6]==0 and look.clad[4] else "Weapon%d"%look.gear[6],true,false)

func run():
	var Garb = preload("res://garb.gd")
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
		# The warrior has greaves of their own to wear under that name.
		assert(look.extras.is_empty()==Garb.suits(look.gear[6],g.loot.FINDS[id][1],g.loot.FINDS[id][4]))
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
	assert(seen(look)==["ArmGem","Arms"])
	g.equip(0)
	g.equip(2)
	g.view()
	assert(seen(look)==["ArmGem","Arms","Mantle","Shoulders"])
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
	for origin in g.path.ORIGINS.size():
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
	var Vocations = preload("res://vocations.gd")
	var clothes := []
	# Nobody starts dressed: linen, wool and shoes, no hat, cloak or shield. Each
	# thing found then shows the part of the class that it covers.
	g.loot.worn.fill(-1)
	g.path.worn = [-1,-1]
	g.satchel.weapon = 0
	g.satchel.boots = false
	g.path.ring = -1
	g.path.ring2 = -1
	for id in Vocations.ALL:
		g.path.choose(id)
		look.outfit(g)
		var poor: Array = Garb.choice(look,g.path.attire(),false,false)
		assert(look.clad==[false,false,false,false,false] and not look.cape.visible)
		assert("TopHuman" in poor and "LegHuman" in poor and ("BootHuman" in poor or "FootBare" in poor or "FootLean" in poor),str(poor))
		assert(not poor.any(func(piece): return not piece.ends_with("Human") and piece.substr(0,2) in ["Sh","Hd","Ne","Bk","Lo","Cu"]))
		assert(look.badges.size()<=2)
		# A blade brings a blade: nothing hangs on a back, but the bow of the ranger.
		g.satchel.weapon = 1
		look.outfit(g)
		for piece in Garb.choice(look,g.path.attire(),false,false):
			assert(not piece.begins_with("Bk") or id=="ranger")
		for badge in look.badges:
			assert(not badge is BoneAttachment3D or badge.bone_name!="spine_03")
		g.satchel.weapon = 0
		g.loot.worn[2] = 10
		look.outfit(g)
		assert(look.clad==[true,false,false,false,false])
		var better: Array = Garb.choice(look,g.path.attire(),false,false)
		assert(not "TopHuman" in better and "LegHuman" in better)
		# The chest brings no hat and no cloak, and the plain one no shoulders.
		assert(not look.cape.visible and not better.any(func(piece): return piece.substr(0,2) in ["Hd","Sh"]))
		var leather: Mesh = look.pieces.Hero.mesh
		g.loot.worn[2] = 11
		look.outfit(g)
		assert(Garb.choice(look,g.path.attire(),false,false).any(func(piece): return piece.begins_with("Sh")))
		var iron: Mesh = look.pieces.Hero.mesh
		g.loot.worn[2] = 36
		look.outfit(g)
		assert(look.pieces.Hero.mesh!=iron and iron!=leather)
		g.path.worn[1] = 2
		look.outfit(g)
		assert(look.cape.visible)
		g.path.worn[1] = -1
		g.loot.worn[2] = -1
	# A hat is shown by who found it.
	g.path.choose("ladro")
	g.loot.worn[1] = 6
	look.outfit(g)
	assert("HdHood" in Garb.choice(look,2,false,false) and look.extras.is_empty())
	g.loot.worn[1] = 7
	look.outfit(g)
	assert(look.hat=="" and look.extras.size()==1)
	g.loot.worn[1] = -1
	g.path.choose("guerriero")
	g.path.job = 0
	# The headgear of the nine classes: worn by its own class or by another, and
	# light enough to leave the ears free. It never falls to the wrong class.
	assert(Garb.CAPS.keys()==g.loot.CAPS.values() and not g.loot.CAPS.keys().any(func(at): return Garb.CAPS[g.loot.CAPS[at]]!=(Garb.SETS[at][1] if at!=1 else "Head1")))
	for at in g.loot.CAPS:
		var id: int = g.loot.CAPS[at]
		assert(g.loot.FINDS[id][1]==1 and g.loot.FINDS[id][2]==1)
		for own_class in [true,false]:
			g.path.choose(Vocations.ALL.keys()[at if own_class else 0])
			g.loot.worn[1] = id
			look.outfit(g)
			var shown: bool = Garb.CAPS[id] in Garb.choice(look,g.path.attire(),false,false) or look.badges.any(func(b): return b.find_child(Garb.CAPS[id],true,false))
			assert(shown and look.extras.is_empty())
			assert(g.loot.cap()==(id if own_class else -1))
			assert((id in g.satchel.wares(g,0))==own_class and not id in g.satchel.wares(g,1))
			var fell := {}
			for i in 600:
				fell[g.loot.choose(g.loot.CHOSEN)] = true
			for other in g.loot.CAPS.values():
				assert(not other in fell or other==id and own_class)
			assert(not own_class or id in fell)
	g.path.choose("ladro")
	g.loot.worn[1] = -1
	look.outfit(g)
	assert(look.hat=="" and not Garb.choice(look,2,false,false).any(func(id): return id.begins_with("Hd")))
	# Leather gloves are gloves: the bracers come with better ones.
	g.loot.worn[3] = 15
	look.outfit(g)
	assert(not look.clad[1] and not "ArmForged" in Garb.choice(look,0,false,false))
	g.loot.worn[3] = -1
	for step in [["LegForged",4,21],["ArmForged",3,16],["TopForged",2,11]]:
		assert(not step[0] in Garb.choice(look,0,false,false))
		g.loot.worn[step[1]] = step[2]
		look.outfit(g)
		assert(step[0] in Garb.choice(look,0,false,false))
	assert(not "BootForged" in Garb.choice(look,0,false,false))
	g.satchel.boots = true
	look.outfit(g)
	assert("BootForged" in Garb.choice(look,0,false,false) and not look.pieces.Boots.visible)
	g.satchel.boots = false
	g.loot.worn.fill(-1)
	# In a group everybody wears the clothes of the class.
	var mate = preload("res://party_look.gd").figure({"job":1,"vocation":"mago"},[0,[],""])
	look.outfit(mate)
	assert(look.clad==[true,true,true,true,true] and "TopMage" in Garb.choice(look,1,false,false))
	look.outfit(g)
	assert(Garb.SETS.size()==Vocations.ALL.size())
	for id in Vocations.ALL:
		var full = preload("res://heroes.gd").Portrait.new()
		full.whole = true
		full.path.choose(id)
		g.path.choose(id)
		for sex in 2:
			full.path.visage[0] = sex
			look.outfit(full)
			var body: MeshInstance3D = look.pieces.Hero
			assert(body.mesh.get_surface_count()>0 and body.mesh not in clothes)
			assert(body.skin.get_bind_count()>0 and body.mesh.get_faces().size()/3<30000)
			clothes.append(body.mesh)
			for piece in Garb.choice(look,g.path.attire(),sex==1,false):
				assert(Garb.piece(piece))
			assert(sex==0 or not "TopStrap" in Garb.SETS[g.path.attire()][0] or "Bind" in Garb.choice(look,g.path.attire(),true,false))
	# The forged steel of the warrior hangs on the bones of the other clothes, and
	# gives way to the plate of old under the bracer of a ring.
	g.path.choose("guerriero")
	look.outfit(g)
	var forged := ["TopForged","ShForged","ArmForged","LegForged","BootForged"]
	var had: Array = look.gear.duplicate()
	look.clad.fill(true)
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
	assert("LegForged" in over and "BootForged" in over and "ArmPlate" in over and "TopForged" in over)
	assert(not over.any(func(id): return id in ["ArmForged","ShForged"]))
	# What the other five of the beginning wear hangs on the same bones, and
	# gives way in the same places.
	for row in [["ladro",2,"Thief","TopJerkin"],["mago",1,"Mage","TopRobe"],["ranger",3,"Warden","TopJerkin"],["chierico",4,"Cleric","TopMail"],["negromante",5,"Necro","TopBone"],["warlock",10,"Warlock","TopRobe"],["barbaro",6,"Barbarian","TopStrap"],["paladino",7,"Paladin","TopPlate"],["monaco",8,"Monk","TopGi"],["bardo",12,"Bard","TopDoublet"],["architetto",19,"Ossuary","TopBone"],["cartografo",20,"Mapmaker","TopCoat"],["forgiatore",18,"Forgeman","TopStrap"],["onironauta",16,"Dreamer","TopVest"],["burattinaio",17,"Puppeteer","TopDoublet"],["branco",15,"Pack","TopFur"],["druido",11,"Druid","TopFur"],["emomante",13,"Hemomancer","TopCoat"],["tessitore",14,"Weaver","TopGi"],["stregone",9,"Sorcerer","TopVest"]]:
		g.path.choose(row[0])
		look.outfit(g)
		look.clad.fill(true)
		assert(g.path.attire()==row[1])
		look.gear[1] = 0
		look.gear[3] = -1
		look.gear[5] = -1
		var kept: Array = look.trophies.duplicate()
		look.trophies = [-1,-1,-1,-1,-1]
		var own_: Array = Garb.choice(look,row[1],false,false)
		for start in ["Top","Sh","Cuff","Boot"]:
			assert(start+row[2] in own_ and Garb.painted(start+row[2])==row[2].to_lower())
		assert(Garb.piece(("Bk" if row[1]==3 else "Wp")+row[2]))
		if row[1]==3:
			# The bow comes with the weapon, whatever covers the chest.
			look.clad = [false,true,true,true,true]
			assert("BkWarden" in Garb.choice(look,3,false,false) and "TopHuman" in Garb.choice(look,3,false,false))
			look.clad = [true,true,true,true,false]
			assert(not "BkWarden" in Garb.choice(look,3,false,false) and not "BkQuiver" in Garb.choice(look,3,false,false))
			look.clad.fill(true)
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
		look.trophies = [-1,-1,12,-1,-1]
		var changed: Array = Garb.choice(look,row[1],false,false)
		assert(row[3] in changed and not changed.any(func(id): return id in ["Top"+row[2],"Sh"+row[2],"Cuff"+row[2]]))
		look.trophies = [-1,-1,10,-1,-1]
		assert("Top"+row[2] in Garb.choice(look,row[1],false,false))
		look.trophies = kept
		look.gear = had.duplicate()
	look.gear = had
	# No shin is missing between trousers and boots, whoever finds one of the two.
	var had_clad: Array = look.clad
	for people in Garb.RAGS:
		for job in Garb.SETS.size():
			for legs in [false,true]:
				for feet in [false,true]:
					look.clad = [legs,true,legs,feet,true]
					look.gear[1] = int(feet)
					var hem := 9.
					var brim := -9.
					for id in Garb.choice(look,job,false,false,people):
						if id.begins_with("Leg"):
							hem = minf(hem,Garb.piece(id).get_aabb().position.y)
						elif id.begins_with("Boot") or id.begins_with("Foot"):
							brim = maxf(brim,Garb.piece(id).get_aabb().end.y)
					assert(hem<brim,"%d %d %s %s"%[people,job,legs,feet])
	look.clad = had_clad
	look.gear = had.duplicate()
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
