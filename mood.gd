extends CanvasLayer

# The look of the picture as a whole: film-like response, light that spills
# from fires, runes and eyes, cold shadows and warm lights, darker corners.
# Everything here passes over the finished picture once, so its price does not
# depend on what is in sight. quality.gd says how much of it a device can bear.
const FINISH = preload("res://finish.gdshader")
var sky: Environment
var film := ColorRect.new()
# Rays from the sun over the picture, on a computer at its best.
const BEAMS = preload("res://sunbeams.gdshader")
var beams := ColorRect.new()
var rayed := false
var land
var curve: Gradient
var tones := []
var clock := 0.

# Shadows lean to blue and lights to amber, one curve for each channel.
static func grade() -> GradientTexture1D:
	var curve := Gradient.new()
	curve.offsets = PackedFloat32Array([0.,.12,.32,.62,1.])
	curve.colors = PackedColorArray([Color(.0,.004,.012),Color(.094,.112,.142),Color(.306,.318,.334),Color(.640,.618,.590),Color(1.,.985,.95)])
	var strip := GradientTexture1D.new()
	strip.width = 256
	strip.gradient = curve
	return strip

func setup(valley):
	land = valley
	sky = land.atmosphere
	sky.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	sky.tonemap_exposure = 1.32
	sky.tonemap_white = 3.2
	sky.adjustment_enabled = true
	sky.adjustment_contrast = 1.04
	sky.adjustment_saturation = .96
	sky.adjustment_color_correction = grade()
	curve = sky.adjustment_color_correction.gradient
	tones = Array(curve.colors)
	sky.glow_enabled = true
	sky.glow_intensity = .55
	sky.glow_strength = 1.
	if preload("res://full.gd").on():
		# There the glow spreads wider.
		sky.glow_intensity = .32
	sky.glow_bloom = 0.
	sky.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	sky.glow_hdr_threshold = .95
	sky.glow_hdr_scale = 2.
	sky.ssao_radius = 1.1
	sky.ssao_intensity = 1.6
	# Cold mist lies in the hollows and thins out above the roofs.
	sky.fog_height = .4
	sky.fog_height_density = .05
	# Under every other layer, over the world.
	layer = -1
	beams.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	beams.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var light := ShaderMaterial.new()
	light.shader = BEAMS
	beams.material = light
	beams.hide()
	add_child(beams)
	film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paint := ShaderMaterial.new()
	paint.shader = FINISH
	film.material = paint
	add_child(film)

# 0 everything, 1 without the shade in the corners of things, 2 without the
# spill of light as well.
func lean(level: int):
	sky.ssao_enabled = level==0
	sky.glow_enabled = level<2
	rayed = level==0

func _process(dt: float):
	if not land or not land.heavens or not land.heavens.row:
		return
	var from := get_viewport().get_camera_3d()
	if not from:
		return
	var row: Dictionary = land.heavens.row
	var out := not roofed(from.global_position)
	shine(from,row,out)
	clock -= dt
	if clock<=0.:
		clock = .1
		dye(row,out)

# The closed places, each in a corner of its own: the archive, the hold, and at
# the sides the descent and the hall of the great bell. Everywhere else is sky.
static func roofed(at: Vector3) -> bool:
	return absf(at.x)>1200. or at.y<-40. or absf(at.z+1000.)<60. or absf(at.z+2300.)<100.

func shine(from: Camera3D,row: Dictionary,out: bool):
	beams.hide()
	if not rayed or not out or not row.disc:
		return
	var there: Vector3 = from.global_position+row.west*200.
	if from.is_position_behind(there):
		return
	var at := from.unproject_position(there)/get_viewport().get_visible_rect().size
	var off := maxf(absf(at.x-.5),absf(at.y-.5))-.5
	var force := 1.-smoothstep(.0,.35,off)
	if force<=.01:
		return
	beams.show()
	var paint: ShaderMaterial = beams.material
	paint.set_shader_parameter("sun",at)
	var c: Vector3 = row.blaze.normalized()
	paint.set_shader_parameter("tint",c.lerp(Vector3.ONE*.6,.15))
	paint.set_shader_parameter("force",force*(.95 if row.disc<0. else .75))

# Every land has its own cast: shadows lean to the colour of the air above,
# lights to that of what shines on the clouds. Slowly, as one walks.
func dye(row: Dictionary,out: bool):
	var now := curve.colors
	var dark := Vector3.ZERO
	var bright := Vector3.ZERO
	if out:
		dark = row.top.normalized()-Vector3.ONE*.577
		bright = row.blaze.normalized()-Vector3.ONE*.577
	const SHARE := [0.,.030,.040,.018,0.]
	const LIGHT := [0.,.0,.014,.034,.022]
	var moved := false
	for i in now.size():
		var goal: Color = tones[i]
		var push: Vector3 = dark*SHARE[i]+bright*LIGHT[i]
		goal = Color(goal.r+push.x,goal.g+push.y,goal.b+push.z)
		if absf(goal.r-now[i].r)+absf(goal.g-now[i].g)+absf(goal.b-now[i].b)>.002:
			now[i] = now[i].lerp(goal,.12)
			moved = true
	if moved:
		curve.colors = now
