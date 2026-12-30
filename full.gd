extends RefCounted

# The game is drawn for the Compatibility renderer. There a shader of ours
# thinks in the colours of the screen, and they become light only at its end;
# in the full renderer it must think in light from the start. So that every
# place keeps its colours, each shader is told here to do as in the other one:
# its colours come in as they are written and turn into light at the end.
const TURN := "vec3 to_light(vec3 c){return mix(pow((max(c,vec3(0.))+.055)/1.055,vec3(2.4)),c/12.92,lessThan(c,vec3(.04045)));}\n"
const Native = preload("res://native.gd")
static var kept := []

# ------------------------------------------------- the choice of the player

const FILE := "user://raggi.cfg"
const ASKED := ["--rendering-method","forward_plus","--rendering-driver","vulkan"]
# What tests put in place of closing the game and opening it again.
static var opened_again := Callable()
static var feigned := false

# Only the game installed on Windows can change renderer.
static func offered() -> bool:
	return Native.desk() and (OS.has_feature("windows") or Native.trial=="windows")

static func said() -> ConfigFile:
	var data := ConfigFile.new()
	data.load(FILE)
	return data

static func wanted() -> bool:
	return offered() and said().get_value("raggi","acceso",false)==true

# Why the light of the rays went off by itself, once.
static func excuse() -> String:
	var data := said()
	var why := str(data.get_value("raggi","perche",""))
	if why:
		data.set_value("raggi","perche","")
		data.save(FILE)
	return why

static func choose(yes: bool,why:=""):
	var data := said()
	data.set_value("raggi","acceso",yes)
	data.set_value("raggi","prova",false)
	data.set_value("raggi","chiuse",0)
	data.set_value("raggi","perche",why)
	data.save(FILE)

# From the options: the last changes of the character are kept first.
static func turn(g,yes: bool):
	choose(yes)
	g.save()
	if g.Cloud.one and g.Cloud.one.state!="out" and g.Cloud.one.pending():
		await g.Cloud.one.deliver(4.)
	again([])

static func again(args: Array):
	if opened_again.is_valid():
		opened_again.call(args)
		return
	OS.set_restart_on_exit(true,PackedStringArray(args))
	Engine.get_main_loop().quit()

# The game always opens with the simple renderer, which works everywhere, and
# goes on to the full one by itself. A start that did not come to its end is
# seen at the next one, and the choice is taken back. True when this start
# is over.
static func switch() -> bool:
	if not wanted():
		return false
	if on():
		if preload("res://rays.gd").able():
			return false
		choose(false,"La tua scheda video non segue i raggi di luce: la grafica è tornata quella di prima.")
		again([])
		return true
	var data := said()
	if data.get_value("raggi","prova",false)==true:
		choose(false,"La luce a raggi non è partita su questo computer: la grafica è tornata quella di prima.")
		return false
	data.set_value("raggi","prova",true)
	data.save(FILE)
	again(ASKED)
	return true

# The light of the rays, when the player asked for it and the card follows.
static func light_up(g):
	var why := excuse() if offered() else ""
	if why:
		g.say(why)
	if not wanted() or not on():
		return
	preload("res://rays.gd").begin(g)
	g.get_tree().create_timer(8.).timeout.connect(trusted)

# Closed by its owner before that: no fault of the rays, the first time. The
# second in a row may be somebody who sees nothing on the screen: the mark
# stays, and the next start takes the choice back.
static func left():
	if not on() and not feigned:
		return
	var data := said()
	if data.get_value("raggi","prova",false)!=true:
		return
	var times: int = data.get_value("raggi","chiuse",0)+1
	data.set_value("raggi","chiuse",times)
	data.set_value("raggi","prova",times>1)
	data.save(FILE)

# The full renderer has drawn long enough to be trusted.
static func trusted():
	var data := said()
	data.set_value("raggi","prova",false)
	data.set_value("raggi","chiuse",0)
	data.save(FILE)

static func on() -> bool:
	return RenderingServer.get_current_rendering_method()=="forward_plus"

# Pale things that one sees through cover much more there: they are thinned.
const VAPOURS := ["valley_mist.gdshader","salt_wind.gdshader","blizzard.gdshader","spray.gdshader"]

static func fit():
	if not on() or kept:
		return
	for file in ResourceLoader.list_directory("res://"):
		if file.ends_with(".gdshader"):
			var shader: Shader = load("res://"+file)
			# A leftover .uid makes a shader appear in the list that is no more.
			if not shader:
				continue
			shader.code = turned(shader.code,file in VAPOURS)
			kept.append(shader)

# With its includes inside, without marks of colour, and with the last step.
static func turned(code: String,thin:=false) -> String:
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
	if thin:
		last += "ALPHA=pow(clamp(ALPHA,0.,1.),1.6);"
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
