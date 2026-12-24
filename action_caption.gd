extends Button

var last_caption := ""

func _process(_delta):
	if last_caption==text or not visible:
		return
	last_caption = text
	var available := size.x-get_theme_stylebox("normal").get_minimum_size().x-2
	var font := get_theme_font("font")
	var pixels := 21 if size.y>40. else 16
	while pixels>12 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>available:
		pixels -= 1
	if pixels!=get_theme_font_size("font_size"):
		add_theme_font_size_override("font_size",pixels)
