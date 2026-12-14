extends Label

const WIDTH := 812
const MAX_SIZE := 24
var previous := ""

func _process(_dt):
	if previous==text or not visible:
		return
	previous = text
	var font := get_theme_font("font")
	var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,MAX_SIZE).x
	var pixels := clampi(floori(MAX_SIZE*(WIDTH-8)/maxf(1.,width)),15,MAX_SIZE)
	while pixels>15 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>WIDTH-8:
		pixels -= 1
	if pixels!=get_theme_font_size("font_size"):
		add_theme_font_size_override("font_size",pixels)
