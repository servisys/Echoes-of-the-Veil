extends Node

# The music. The place chooses the track, a fight takes it over and gives it
# back a few seconds after the last blow. In the browser the page streams the
# files (scripts/public_web.py), because the engine would keep each one whole
# and unpacked in the memory of a phone.
const TRACKS := ["valle","riva","strada","isola","scontro","re"]
const LEVELS := ["Piena","Bassa","Spenta"]
const GAIN := [.42,.2,0.]
const FILE := "user://audio.cfg"
# Seconds a fight keeps its music after the last enemy looks away.
const HOLD := 5.
# Guardians do not leave their post: walking up to one is the start.
const CLOSE := 11.
const Husk = preload("res://husk.gd")
var g
var level := 0
var track := ""
var rest := 0.
var clock := 0.
var web := false
var players: Array[AudioStreamPlayer] = []
var fade: Tween

func setup(game):
	g = game
	name = "Score"
	var data := ConfigFile.new()
	if data.load(FILE)==OK:
		var kept = data.get_value("musica","volume",0)
		level = kept if kept is int and kept in range(LEVELS.size()) else 0
	web = OS.has_feature("web")
	g.add_child(self)

func cycle():
	level = (level+1)%LEVELS.size()
	var data := ConfigFile.new()
	data.set_value("musica","volume",level)
	data.save(FILE)
	sound(.4)

func _process(dt: float):
	clock -= dt
	if clock>0.:
		return
	clock = .25
	var next := wanted(.25)
	if next!=track:
		var fight := next in ["scontro","re"]
		track = next
		sound(.8 if fight else 3.5)

func wanted(dt: float) -> String:
	var threat := danger()
	if threat:
		rest = HOLD
		# A lesser enemy who joins in does not silence the music of a great one.
		return "re" if threat==2 or track=="re" else "scontro"
	rest = maxf(0.,rest-dt)
	if rest>0. and track in ["scontro","re"] and not g.spirit:
		return track
	return place()

# 0 nobody, 1 a common enemy, 2 one with a name.
func danger() -> int:
	if g.spirit or g.party:
		return 0
	var worst := 0
	for key in g.foes:
		var foe = g.foes[key]
		if not is_instance_valid(foe.actor) or not foe.actor.visible:
			continue
		var great: bool = g.descent.level>0 or g.raid.on()
		if foe is Husk:
			if not foe.alert:
				continue
			great = great or foe.kind in [Husk.HERALD,Husk.KING,Husk.SHADE,Husk.VOICE,Husk.MASTER,Husk.OTHER,Husk.CAPTAIN,Husk.BOATSWAIN,Husk.TWIN,Husk.HELM]
		else:
			var gap: Vector3 = foe.actor.global_position-g.hero.global_position
			if Vector2(gap.x,gap.z).length()>CLOSE:
				continue
			great = great or key not in [-5,-16]
		worst = maxi(worst,2 if great else 1)
	return worst

func place() -> String:
	var at: Vector3 = g.hero.position
	if g.sea.within(at) and not g.spirit:
		return ["riva","valle","isola"][g.sea.place(at)]
	var far = g.land.abroad(at)
	if far and far!=g.alba and not g.spirit:
		return far.T.MUSIC[far.ending]
	if far and not g.spirit:
		return "riva" if g.alba.ending in [1,3] else "isola"
	if g.spirit or at.z< -900.:
		return "isola"
	if at.z< -48.:
		return "strada"
	return "riva" if at.z>30. else "valle"

func sound(seconds: float):
	if DisplayServer.get_name()=="headless" or not track:
		return
	if web:
		JavaScriptBridge.eval("window.veilMusic&&veilMusic.play('%s',%.2f,%.2f)"%[track,GAIN[level],seconds],true)
		return
	if players.is_empty():
		for i in 2:
			players.append(AudioStreamPlayer.new())
			players[i].volume_linear = 0.
			add_child(players[i])
	var path := "res://assets/music/%s.mp3"%track
	if players[0].get_meta("track","")!=track:
		players.reverse()
		if ResourceLoader.exists(path):
			var song: AudioStreamMP3 = load(path)
			song.loop = true
			players[0].stream = song
			players[0].set_meta("track",track)
			players[0].play()
	if fade:
		fade.kill()
	fade = create_tween().set_parallel()
	fade.tween_property(players[0],"volume_linear",GAIN[level],seconds)
	fade.tween_property(players[1],"volume_linear",0.,seconds)
	fade.chain().tween_callback(players[1].stop)
