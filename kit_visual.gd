extends RefCounted

static func part(parent,at: Vector3,size: Vector3,tint: String,metal:=false):
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.scale = size
	mesh.position = at
	var finish := StandardMaterial3D.new()
	finish.albedo_color = Color(tint)
	finish.roughness = .5 if metal else .9
	finish.metallic = .65 if metal else 0.
	mesh.material_override = finish
	parent.add_child(mesh)
	return mesh

static func blade(held,iron: bool):
	var smith = preload("res://wanderer.gd").new()
	smith.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var length := .68 if iron else .56
	var width := .053 if iron else .042
	var steel := Color("bdc6cc" if iron else "899399")
	# Diamond cross section with a raised ridge, a short ricasso and a point.
	var previous := PackedVector3Array()
	for section in [[0.,.78],[.10,1.],[.79,.65],[1.,.001]]:
		var y: float = -.15-length*section[0]
		var w: float = width*section[1]
		var ring := PackedVector3Array([Vector3(-w,y,0),Vector3(0,y,-.35*w),Vector3(w,y,0),Vector3(0,y,.35*w)])
		if not previous.is_empty():
			for i in 4:
				var j := (i+1)%4
				var normal := (previous[j]-previous[i]).cross(ring[i]-previous[i]).normalized()
				for p in [previous[i],previous[j],ring[j],ring[j],ring[i],previous[i]]:
					smith.point(p,normal,steel if p.z==0 else steel.darkened(.32))
		previous = ring
	smith.finish(held,"Blade",Vector3.ZERO)

static func dress(actor,weapon: int,boots: bool,charm:=0):
	var signature := weapon+(4 if boots else 0)+charm*8
	if actor.get_meta("kit",-1)==signature:
		return
	actor.set_meta("kit",signature)
	var chest = actor.get_node("Armour")
	if chest.has_node("Amulet"):
		chest.get_node("Amulet").free()
	if charm:
		var jewel := Node3D.new()
		jewel.name = "Amulet"
		chest.add_child(jewel)
		for side in [-1,1]:
			var chain = part(jewel,Vector3(.089*side,1.484,-.296),Vector3(.015,.265,.014),"bf995e",true)
			chain.rotation.z = -side*.74
		var setting = part(jewel,Vector3(0,1.364,-.301),Vector3(.12,.12,.038),"bd894a",true)
		setting.rotation.z = PI/4
		var gem = part(jewel,Vector3(0,1.364,-.329),Vector3(.078,.078,.032),["65c8cd","cf293b","ffbb34"][charm-1])
		gem.rotation.z = PI/4
		gem.material_override.emission_enabled = true
		gem.material_override.emission = gem.material_override.albedo_color*.68
	var hand = actor.get_node("Arm1/Elbow")
	if hand.has_node("HeldWeapon"):
		hand.get_node("HeldWeapon").free()
	var held := Node3D.new()
	held.name = "HeldWeapon"
	hand.add_child(held)
	held.position = Vector3(0,-.31,-.1)
	held.rotation.x = -.49 if weapon==2 else .61
	var smith = preload("res://wanderer.gd").new()
	smith.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	if weapon==2:
		smith.loft([[-.62,.021,.021,0,0],[-.54,.029,.029,0,0,"937c58"],
			[.72,.035,.035,.01,0,"694630"],[.88,.046,.046,0,0,"46372b"],
			[.93,.044,.044,0,0,"be995b"],[.98,.077,.077,0,0,"65533f"]])
		smith.finish(held,"Ash",Vector3.ZERO)
		var stone = part(held,Vector3(0,1.06,0),Vector3(.1,.17,.1),"778d8d")
		stone.rotation.z = PI/4
	else:
		smith.loft([[-.13,.033,.033,0,0],[.12,.029,.029,0,0,"553424"],
			[.14,.033,.033,0,0,"c4a26a"]])
		smith.finish(held,"Grip",Vector3.ZERO)
		smith.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		smith.loft([[.14,.03,.03,0,0],[.18,.05,.05,0,0,"99805a"],[.23,.001,.001,0,0,"c2b393"]])
		smith.finish(held,"Pommel",Vector3.ZERO)
		part(held,Vector3(0,-.13,0),Vector3(.29,.042,.08),"927855",true)
		blade(held,weapon==1)
	for side in [-1,1]:
		var knee = actor.get_node("Leg%d/Knee"%side)
		if knee.has_node("BootStrap"):
			knee.get_node("BootStrap").free()
		if boots:
			var strap = part(knee,Vector3(0,-.29,-.01),Vector3(.182,.055,.22),"9c8968")
			strap.name = "BootStrap"
