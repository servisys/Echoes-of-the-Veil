extends RefCounted

# The game is drawn for the Compatibility renderer. There a shader of ours
# thinks in the colours of the screen, and they become light only at its end;
# in the full renderer it must think in light from the start. So that every
# place keeps its colours, each shader is told here to do as in the other one:
# its colours come in as they are written and turn into light at the end.
const TURN := "vec3 to_light(vec3 c){return mix(pow((max(c,vec3(0.))+.055)/1.055,vec3(2.4)),c/12.92,lessThan(c,vec3(.04045)));}\n"
static var kept := []

static func on() -> bool:
	return RenderingServer.get_current_rendering_method()=="forward_plus"

static func fit():
	if not on() or kept:
		return
	for file in ResourceLoader.list_directory("res://"):
		if file.ends_with(".gdshader"):
			var shader: Shader = load("res://"+file)
			shader.code = turned(shader.code)
			kept.append(shader)

# With its includes inside, without marks of colour, and with the last step.
static func turned(code: String) -> String:
	var all := opened(code)
	all = RegEx.create_from_string("(:|,)\\s*source_color\\s*,").sub(all,"$1",true)
	all = RegEx.create_from_string(":\\s*source_color\\s*(?=[;=])").sub(all,"",true)
	all = RegEx.create_from_string(",\\s*source_color").sub(all,"",true)
	var sky := all.contains("shader_type sky")
	if not sky and not all.contains("shader_type spatial"):
		return code
	var name := "void sky()" if sky else "void fragment()"
	var from := all.find(name)
	if from<0:
		return all
	var start := all.find("{",from)
	var end := start
	var deep := 0
	while end<all.length():
		if all[end]=="{":
			deep += 1
		elif all[end]=="}":
			deep -= 1
			if deep==0:
				break
		end += 1
	var last := "COLOR=to_light(COLOR);" if sky else "ALBEDO=to_light(ALBEDO);"
	if all.contains("blend_add"):
		# Added light is added there to the colours of the screen: between the two.
		last = "ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(1.45));"
	var body := all.substr(start+1,end-start-1)
	if not sky and body.contains("EMISSION"):
		last += "EMISSION=to_light(EMISSION);"
	body = body.replace("return;","{"+last+"return;}")
	return all.substr(0,from)+TURN+all.substr(from,start-from+1)+body+last+all.substr(end)

static func opened(code: String) -> String:
	var mark := RegEx.create_from_string("#include\\s+\"([^\"]+)\"")
	var seen := {}
	while true:
		var found := mark.search(code)
		if not found:
			return code
		var file := found.get_string(1)
		if not file.begins_with("res://"):
			file = "res://"+file
		var inside := ""
		if not seen.has(file):
			seen[file] = true
			inside = load(file).code
		code = code.substr(0,found.get_start())+inside+code.substr(found.get_end())
	return code
