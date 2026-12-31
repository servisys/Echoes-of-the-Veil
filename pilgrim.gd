extends RefCounted

# The Guide who waits among the columns beyond the Veil: one of those who keep
# the border, hooded and robed, with a lantern in the hand. Body, clothes and
# light are those already in the game, sewn and dyed for this figure alone.
const Look = preload("res://champion.gd")
const Garb = preload("res://garb.gd")
const Visage = preload("res://visage.gd")
const Figure = preload("res://figure.gd")
const Kin = preload("res://kin.gd")
# The sign on the cloak is that of the mapmaker: a compass rose.
const TRADE := 20
const PIECES := ["LegSlim","BootSoft","HandBare","ArmBell","TopRobe","LowRobe","WaSash","WaRope","HdHood"]
# Main cloth, second cloth, trim, metal, leather, skin, fur, own colour, light, lining.
const DYES := ["4a5a60","26343c","c8b484","b8c0c4","4a4038","ffffff","ffffff","efe6d0","7dffe6","141a20"]
const REACH := 16.
const SIZE := .5

static func build(land,at: Vector3) -> Node3D:
	# The machine of a group has no shapes to sew: reading them stops it.
	if OS.has_feature("dedicated_server"):
		var place := Node3D.new()
		land.add_child(place)
		place.position = at
		return place
	var actor := preload("res://stride.gd").new()
	land.add_child(actor)
	actor.position = at
	var who := Visage.plain()
	who[Visage.SEX] = 1
	who[Visage.HAIR] = Visage.BALD
	who[Visage.HEIGHT] = 3
	var look = Look.attach(actor,"hero")
	actor.look = look
	look.dress([0,0,0,-1,-1,-1,TRADE])
	look.bear([])
	Kin.wear(look,Kin.DEAD,false,2,who)
	var body: MeshInstance3D = look.pieces.Hero
	Garb.piece("HdHood")
	var dyes := []
	for hue in DYES:
		var dye := Color(hue)
		dyes.append(Color(pow(dye.r,Garb.DEEP),pow(dye.g,Garb.DEEP),pow(dye.b,Garb.DEEP)))
	dyes[Garb.SKIN] = Visage.bareness(who,Kin.DEAD)
	dyes[Garb.GLOW].a = 0.
	body.mesh = Garb.sew(PIECES,dyes,true)
	body.skin = look.bound("garb",Garb.skin_)
	body.material_override = null
	for id in ["Skirt","Shoes","Boots"]:
		look.pieces[id].visible = false
	look.weapon.hide()
	look.staff.hide()
	look.cape.show()
	look.cape.material_override.set_shader_parameter("clear",.13)
	look.cape.material_override.set_shader_parameter("trim",Color("c8b484"))
	Figure.wear(look,Kin.DEAD,who)
	# The lantern of the border hangs from the hand, not from the belt.
	Kin.lantern(look)
	var lamp: Node3D = look.find_child("Lantern",true,false)
	lamp.reparent(actor,false)
	actor.set_meta("lamp",lamp)
	# The people of the valley have the clips for standing and talking.
	var scene: Node3D = Look.read("mira").instantiate()
	var clips: AnimationLibrary = scene.find_children("*","AnimationPlayer",true,false)[0].get_animation_library("")
	for id in ["Wait","Talk"]:
		clips.get_animation(id).loop_mode = Animation.LOOP_LINEAR
	look.player.add_animation_library("folk",clips)
	scene.free()
	look.play("folk/Wait",0.)
	look.player.advance(0.)
	hang(actor,0.)
	return actor

# Turns to whoever comes near and speaks. Called every frame.
static func attend(actor: Node3D,hero: Vector3,dt: float):
	if not actor.has_meta("lamp"):
		return
	var way := hero-actor.position
	var gap := Vector2(way.x,way.z).length()
	if not actor.visible or gap>REACH:
		return
	if gap<6. and gap>.4:
		actor.rotation.y = lerp_angle(actor.rotation.y,atan2(-way.x,-way.z),1.-exp(-dt*3.2))
	actor.look.play("folk/Talk" if gap<3.4 else "folk/Wait",.45)
	actor.look.player.advance(dt)
	hang(actor,sin(Time.get_ticks_msec()*.0013)*.07)

# Whatever the hand does, the lantern hangs straight down, swinging a little.
static func hang(actor: Node3D,swing: float):
	var lamp: Node3D = actor.get_meta("lamp")
	var bones: Skeleton3D = actor.look.skeleton
	var palm := bones.global_transform*bones.get_bone_global_pose(bones.find_bone("hand_r"))*Vector3(0.,.085,0.)
	lamp.basis = Basis.from_euler(Vector3(swing,0.,swing*.6)).scaled(Vector3.ONE*SIZE)
	# The ring at its top is what the fingers hold.
	lamp.position = actor.to_local(palm)-lamp.basis*Vector3(0.,.46,0.)
