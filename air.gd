extends Node3D

# What hangs in the air: dust and cinders, blades of light, the unsteady light
# of the lamps, and the one light that a spell or a blow throws around itself.
const GRAINS := 170
const COLD := Color(.50,.62,.92)
const GOLD := Color(1.,.72,.40)
const EMBER := Color(1.,.38,.10)
const REST := 2.45
const NEAR := 22.
var land
var dust := MultiMeshInstance3D.new()
var paint := ShaderMaterial.new()
var blades := []
var beams := {}
var torches := []
# The light of a spell: one lamp for the whole game, without shadows.
var flash := OmniLight3D.new()
var power := 0.
var fade := 1.
# Weak devices do without it.
var spare := true
var clock := 0.

func setup(valley):
	land = valley
	name = "Air"
	land.add_child(self)
	var card := QuadMesh.new()
	card.size = Vector2.ONE*2.
	var grains := MultiMesh.new()
	grains.transform_format = MultiMesh.TRANSFORM_3D
	grains.mesh = card
	grains.instance_count = GRAINS
	var rng := RandomNumberGenerator.new()
	rng.seed = 60
	for i in GRAINS:
		grains.set_instance_transform(i,Transform3D(Basis(),Vector3(rng.randf()*18.,rng.randf()*7.,rng.randf()*18.)))
	paint.shader = preload("res://dust.gdshader")
	dust.multimesh = grains
	dust.material_override = paint
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The cloud follows the eye, wherever its own points stand.
	dust.custom_aabb = AABB(Vector3.ONE*-4000.,Vector3.ONE*8000.)
	add_child(dust)
	flash.shadow_enabled = false
	flash.omni_attenuation = 1.1
	flash.light_specular = .8
	flash.hide()
	add_child(flash)
	# The great windows of the abbey, seen from the road.
	for side in [-1,1]:
		blade(self,Vector3(side*2.6,7.1,-43.4),Vector3(side*3.6,.2,-34.5),1.5,Color("2fa6a8"),.30)
	blade(self,Vector3(0,10.,-34.6),Vector3(0,.3,-24.5),2.3,Color("3f9fae"),.26)
	# The moon between the pines.
	for row in [[-9.5,-11.,1.7],[8.8,-17.,2.1],[-7.8,-27.5,1.8],[10.5,-2.,1.6],[-11.,20.5,1.9],[9.5,47.,2.],[-10.5,64.,1.8],[10.8,79.5,1.7],[-11.,101.,2.]]:
		var foot := Vector3(row[0],0.,row[1])
		blade(self,foot+land.moon.global_basis.z*13.,foot,row[2],Color("6f8fd0"),.20)

# From the window to the ground.
func blade(parent: Node3D,from: Vector3,to: Vector3,wide: float,tint: Color,strength: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if not beams.has("card"):
		var card := QuadMesh.new()
		card.subdivide_depth = 6
		beams.card = card
	node.mesh = beams.card
	var key := str(tint)+str(strength)
	if not beams.has(key):
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaft.gdshader")
		m.set_shader_parameter("tint",tint)
		m.set_shader_parameter("strength",strength)
		m.set_shader_parameter("grain",land.scenery.lit.get_shader_parameter("grain"))
		beams[key] = m
	node.material_override = beams[key]
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var along := from-to
	var side := along.cross(Vector3.UP if absf(along.normalized().y)<.98 else Vector3.RIGHT).normalized()
	node.transform = Transform3D(Basis(side*wide,along,side.cross(along).normalized()*wide),(from+to)*.5)
	node.custom_aabb = AABB(Vector3(-1.5,-.5,-1.5),Vector3(3,1,3))
	node.visibility_range_end = 60.
	parent.add_child(node)
	blades.append(node)
	return node

# A lamp of the street burns unevenly, each in its own time.
func torch(light: OmniLight3D):
	torches.append(light)

# How much a device can carry, from quality.gd.
func thin(share: float):
	dust.multimesh.visible_instance_count = ceili(GRAINS*share)
	spare = share>.4
	if not spare:
		flash.hide()

func burst(at: Vector3,tint: Color,strength: float,reach: float,seconds: float):
	if not spare or strength<power*.6:
		return
	flash.position = at
	flash.light_color = tint
	flash.omni_range = reach
	power = strength
	fade = seconds
	flash.light_energy = strength
	flash.show()

func _process(dt: float):
	clock += dt
	if flash.visible:
		power -= power*dt/fade*3.
		flash.light_energy = power
		if power<.06:
			power = 0.
			flash.hide()
	var eye := get_viewport().get_camera_3d()
	if not eye:
		return
	var at := eye.global_position
	var ash := smoothstep(-42.,-52.,at.z) if at.z>-520. else 0.
	var hall := absf(at.z+1000.)<60.
	paint.set_shader_parameter("tint",GOLD if hall else COLD.lerp(EMBER,ash))
	paint.set_shader_parameter("fire",0. if hall else ash)
	paint.set_shader_parameter("strength",1.15 if hall else .85)
	for i in torches.size():
		var lamp: OmniLight3D = torches[i]
		if lamp.global_position.distance_squared_to(at)<NEAR*NEAR:
			var t := clock+i*7.3
			lamp.light_energy = REST*(1.+.10*sin(t*9.1)+.07*sin(t*14.7+1.)+.11*sin(t*2.3))
