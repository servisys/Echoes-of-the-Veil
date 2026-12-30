extends CanvasLayer

# The look of the picture as a whole: film-like response, light that spills
# from fires, runes and eyes, cold shadows and warm lights, darker corners.
# Everything here passes over the finished picture once, so its price does not
# depend on what is in sight. quality.gd says how much of it a device can bear.
const FINISH = preload("res://finish.gdshader")
var sky: Environment
var film := ColorRect.new()

# Shadows lean to blue and lights to amber, one curve for each channel.
static func grade() -> GradientTexture1D:
	var curve := Gradient.new()
	curve.offsets = PackedFloat32Array([0.,.12,.32,.62,1.])
	curve.colors = PackedColorArray([Color(.0,.004,.012),Color(.094,.112,.142),Color(.306,.318,.334),Color(.640,.618,.590),Color(1.,.985,.95)])
	var strip := GradientTexture1D.new()
	strip.width = 256
	strip.gradient = curve
	return strip

func setup(land):
	sky = land.atmosphere
	sky.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	sky.tonemap_exposure = 1.32
	sky.tonemap_white = 3.2
	sky.adjustment_enabled = true
	sky.adjustment_contrast = 1.04
	sky.adjustment_saturation = .96
	sky.adjustment_color_correction = grade()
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
