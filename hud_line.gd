extends Label

const WIDTH := 812
const MAX_SIZE := 24
# On a phone a sentence is larger and takes a second line instead of shrinking.
const LARGE := 32
const LARGE_MIN := 27
var large := false
var previous := ""

func enlarge():
	if large:
		return
	large = true
	previous = ""
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vertical_alignment = VERTICAL_ALIGNMENT_TOP
	add_theme_constant_override("outline_size",10)
	offset_bottom = offset_top+124

func _process(_dt):
	if previous==text or not visible:
		return
	previous = text
	if large:
		var face := get_theme_font("font")
		var fit := LARGE
		while fit>LARGE_MIN and face.get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_CENTER,WIDTH,fit).y>face.get_height(fit)*2.5:
			fit -= 1
		add_theme_font_size_override("font_size",fit)
		return
	var font := get_theme_font("font")
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,MAX_SIZE).x
	var pixels := clampi(floori(MAX_SIZE*(WIDTH-8)/maxf(1.,width)),15,MAX_SIZE)
	while pixels>15 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>WIDTH-8:
		pixels -= 1
	if pixels!=get_theme_font_size("font_size"):
		add_theme_font_size_override("font_size",pixels)
