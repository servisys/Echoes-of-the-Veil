extends "res://duelist.gd"

# Who fights in the Foundry: the Founder and the slag that comes to his call.
# They keep the time of the slow fight (duelist.gd) but choose among the whole
# company, and one blow of his reaches everybody who is not behind a bell.
const Scene = preload("res://raid_scena.gd")
const Coast = preload("res://mare_scena.gd")
# Same columns as BOOK in duelist.gd.
const BLOWS := {
	"martellata":["Martellata",GROUND,FAN,6.4,0.,2.3,58,0],
	"colata":["Colata",GROUND,UNDER,2.9,0.,2.2,40,0],
	"soffio":["Soffio del mantice",CHANT,AROUND,0.,0.,3.2,30,0],
	"crogiolo":["Crogiolo rovesciato",GROUND,RING,15.5,5.2,3.4,64,0],
	"stormo":["Rintocco a stormo",GROUND,AROUND,15.6,0.,5.2,120,0]
}
# Same columns as FOLK.
const RANKS := {
	"ferrante":["Mastro Ferrante",DIGGER,19000,15,2.2,2.9,4.8,["martellata"]],
	"scoria":["Scoria viva",HUSK,480,8,2.4,1.9,99.,["martellata"]]
}
# The blow of this moment finds also whoever is dodging.
var sheer := false
# A piece of slag that has reached him: raid.gd melts it.
var home_again := false
var whom = null

func row(who: String) -> Array:
	return RANKS[who]

func blow(id: String) -> Array:
	return BLOWS[id]

func _init(land,id: int,who: String,place: Vector3,seed_value: int):
	super(land,id,who,place,seed_value,0)
	alert = true
	leash = 999.
	if who=="ferrante":
		strong = true
		actor.scale = Vector3.ONE*1.95
		dress()
	else:
		glaze(actor.look,Color(1.,.34,.06,.5))
		actor.scale = Vector3.ONE*1.12
		wait = 99.

static func glaze(look,tint: Color):
	var film := StandardMaterial3D.new()
	film.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	film.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	film.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	film.albedo_color = tint
	for mesh: MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
		mesh.material_overlay = film
	look.set_meta("ghost",true)

# His hammer is the clapper of a bell on a beam.
static var maul: ArrayMesh
func dress():
	var look = actor.look
	if not maul:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		Coast.beam_box(st,Vector3(0,-.55,0),Vector3(0,1.25,0),.075,.075,Color(.55,.4,.32))
		for part in [[-.42,.42,.3,Color(.95,.62,.34)],[-.5,-.4,.36,Color(1.4,.95,.5)],[.4,.5,.36,Color(1.4,.95,.5)],[-.06,.06,.34,Color(1.2,.8,.42)]]:
			Coast.beam_box(st,Vector3(0,1.18,part[0]),Vector3(0,1.18,part[1]),part[2],part[2],part[3],Vector3.UP)
		st.generate_normals()
		maul = st.commit()
	for child in look.weapon.get_children():
		child.free()
	var item := MeshInstance3D.new()
	item.mesh = maul
	item.set_meta("shown",true)
	item.material_override = preload("res://mare.gd").iron()
	look.weapon.add_child(item)
	var glow := OmniLight3D.new()
	actor.add_child(glow)
	glow.position = Vector3(0,1.4,-.7)
	glow.light_color = Color("ff7a30")
	glow.light_energy = 1.6
	glow.omni_range = 4.

# The peal is for who stands in the open: neither legs nor will take it away.
func sure() -> bool:
	return not move.is_empty() and move[0]==BLOWS.stormo[0]

func ringing() -> bool:
	return wind>0. and not move.is_empty() and move[0]==BLOWS.stormo[0]

func contains(point: Vector3) -> bool:
	return super.contains(point) and not (ringing() and hall.sheltered(point))
var hall

func perfect_window(point: Vector3) -> bool:
	return not ringing() and super.perfect_window(point)

func cue() -> String:
	if ringing():
		return move[0]+" • "+("Riparati dietro una campana" if hall.standing else "Nessuna campana è rimasta")
	return super.cue()

func stagger():
	if ringing():
		return
	super.stagger()

func strike(g,victim,amount: int) -> bool:
	if victim==null:
		harm = roundi(harm*g.Ranks.edge(g,rank))
		return true
	victim.wound(g,amount)
	return false

# True on the frame a blow lands on the player.
func tick(g,dt: float) -> bool:
	light = false
	sheer = false
	actor.visible = true
	actor.threatened = true
	fading = maxf(0.,fading-dt)
	if fading<=0.:
		cracks = 0
	if ringing():
		root = 0.
	if root>0.:
		var paused := minf(root,dt)
		root -= paused
		dt -= paused
		paint.set_shader_parameter("frozen",root>0.)
		if dt<=0.:
			actor.look.follow(actor,paused,0.,0.,0.,0.,0.)
			actor.recoil = maxf(0.,actor.recoil-paused)
			return false
	if wind>0.:
		return windup(g,dt)
	whom = hall.prey(g,self)
	var aim: Vector3 = hall.spot(g,whom)
	var gap: float = actor.position.distance_to(aim)
	if swing>0.:
		var had := swing
		swing = maxf(0.,swing-dt)
		actor.pose(dt,0.,swing,0.,0.)
		if had>LANDING and swing<=LANDING and gap<=plan[5]+1.6:
			harm = plan[3]
			light = true
			return strike(g,whom,harm)
		return false
	if folk=="scoria":
		return creep(g,dt)
	wait -= dt
	beat -= dt
	face(aim,dt)
	if wait<=0. and gap<=plan[5]+3.:
		var next: String = hall.next(self)
		begin(next,hall.spot(g,hall.lot(g)) if next=="colata" else aim)
		return false
	if gap<=plan[5]+.6 and beat<=0.:
		beat = plan[4]
		actor.hand = -actor.hand if actor.hand else 1
		swing = SWING
		return false
	go(g,dt,aim,plan[5],3.6 if gap<7. else 5.4)
	return false

func go(g,dt: float,goal: Vector3,stop: float,speed: float):
	var before := actor.position
	var stride := (goal-before).slide(Vector3.UP)
	if stride.length()>stop:
		actor.position = g.land.walkable(before,before+stride.normalized()*minf(speed*dt,stride.length()-stop))
	actor.pose(dt,before.distance_to(actor.position),0.,0.,0.)

# The slag only wants to go back into the metal.
func creep(g,dt: float) -> bool:
	var home = hall.boss
	if home==null:
		return false
	face(home.actor.position,dt)
	go(g,dt,home.actor.position,1.4,1.2)
	if actor.position.distance_to(home.actor.position)<2.9:
		home_again = true
	return false

# To the middle, to pull the rope of the great bell.
func toll(g):
	actor.position = Scene.C
	root = 0.
	swing = 0.
	begin("stormo",Scene.C+Vector3.BACK)
	move = move.duplicate()
	if not hall.standing:
		move[6] = 400
	harm = move[6]

func windup(g,dt: float) -> bool:
	wind = maxf(0.,wind-dt)
	var progress := 1.-wind/duration
	actor.look.sweeping = fan
	actor.look.casting = progress if wind>0. else -1.
	paint.set_shader_parameter("progress",progress)
	paint.set_shader_parameter("perfect",wind>0. and wind<=.42 and not ringing())
	actor.pose(dt,0.,0.,0.,0.)
	if singing() and wind<.7:
		hall.cut(g,self)
	if wind>0.:
		return false
	wait = plan[6]*(.8 if hurried else 1.)
	beat = maxf(beat,.9)
	var bell: bool = move[0]==BLOWS.stormo[0]
	sheer = bell
	if move[1]==CHANT:
		g.impact.sparks(g.land,actor.position+Vector3.UP*2.,Color("ffd070"))
		for m in hall.company():
			m.wound(g,move[6])
		return true
	if bell:
		hall.rung(g)
	else:
		Omen.strike(g.land,warning)
	warning.hide()
	for m in hall.company():
		if struck_at(m.body.position,bell):
			m.wound(g,move[6])
	var hit := struck_at(g.hero.position,bell)
	if move[0]==BLOWS.colata[0]:
		hall.spill(g,center)
	if bell:
		hall.crack(g)
	return hit

func struck_at(point: Vector3,bell: bool) -> bool:
	return not hall.sheltered(point) if bell else super.contains(point)
