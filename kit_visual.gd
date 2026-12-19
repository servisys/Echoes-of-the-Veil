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

static func dress(actor,weapon: int,boots: bool):
	var signature := weapon+(4 if boots else 0)
	if actor.get_meta("kit",-1)==signature:
		return
	actor.set_meta("kit",signature)
	var hand = actor.get_node("Arm1/Elbow")
	if hand.has_node("HeldWeapon"):
		hand.get_node("HeldWeapon").free()
	var held := Node3D.new()
	held.name = "HeldWeapon"
	hand.add_child(held)
	held.position = Vector3(0,-.31,-.1)
	held.rotation.x = -.3
	if weapon==2:
		part(held,Vector3(0,.27,0),Vector3(.055,1.52,.055),"65503b")
		part(held,Vector3(0,.96,0),Vector3(.13,.05,.13),"92816a",true)
		var stone = part(held,Vector3(0,1.06,0),Vector3(.1,.17,.1),"778d8d")
		stone.rotation.z = PI/4
	else:
		part(held,Vector3(0,.02,0),Vector3(.065,.24,.065),"49382d")
		part(held,Vector3(0,-.13,0),Vector3(.28,.045,.08),"7a7569",true)
		part(held,Vector3(0,-.49,0),Vector3(.075,.69,.025),"a1a5a1" if weapon==1 else "6a7479",true)
		part(held,Vector3(0,-.49,-.016),Vector3(.012,.65,.012),"b0b4ab",true)
	for side in [-1,1]:
		var knee = actor.get_node("Leg%d/Knee"%side)
		if knee.has_node("BootStrap"):
			knee.get_node("BootStrap").free()
		if boots:
			var strap = part(knee,Vector3(0,-.29,-.01),Vector3(.25,.055,.27),"9c8968")
			strap.name = "BootStrap"
