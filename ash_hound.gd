extends "res://stride.gd"

# Local forward is -Z. The contact patch stays at the simulated feet.
var fur := ShaderMaterial.new()
var smith = preload("res://wanderer.gd").new()
var chest: Node3D
var skull: Node3D
var jaw: Node3D
var tail: Node3D
var limbs := []
var landing := 0.
var airborne := false

func part(parent,id,rows,origin:=Vector3.ZERO,along:=false):
	smith.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for profile in rows:
		smith.loft(profile,8)
	var piece = smith.finish(parent,id,origin)
	piece.material_override = fur if id in ["Chest","Brush","Mantle"] or id.begins_with("Haunch") else smith.paint
	if along:
		piece.rotation.x = PI/2
	return piece

func build(land):
	land.add_child(self)
	fur.shader = preload("res://bristle.gdshader")
	$Contact.scale = Vector3(.84,1.,1.62)
	# Cross sections along the spine. Offset the belly towards the sternum.
	chest = part(self,"Chest",[[[-.96,.07,.07,0,-.17],[-.79,.31,.4,0,-.09,"453438"],
		[-.54,.395,.52,0,.01,"393138"],[-.23,.35,.47,0,.045,"504145"],
		[.17,.249,.335,0,-.01,"352932"],[.52,.29,.327,0,-.04,"4a373a"],
		[.74,.34,.34,0,.01,"382932"],[.97,.2,.24,0,.03,"2c242c"],[1.07,.01,.03,0,.08,"282229"]]],Vector3.ZERO,true)
	var ruff := Node3D.new()
	chest.add_child(ruff)
	ruff.rotation.x = -PI/2
	var mane := [[[.02,.37,.45,0,-.59],[.25,.408,.43,0,-.69,"332936"],
		[.44,.32,.39,0,-.84,"514046"],[.64,.225,.245,0,-.98,"302831"]]]
	for j in 8:
		var z := -.86+.175*j
		var h := .41-.19*j/7.+.059*sin(4.2*j)
		mane.append([[h-.23,.16,.17,0,z],[h+.08,.121,.137,0,z+.065,"4d3834"],
			[h+.18,.06,.093,0,z+.16,"8d4a39"],[h+.395-.025*j,.002,.003,0,z+.33,"e4ad73"]])
	for s in [-1,1]:
		for i in 4:
			mane.append([[.01,.094,.1,s*.31,-.85+i*.13],[.23,.094,.15,s*.32,-.74+i*.13,"59484a"],
				[.48-i*.053,.003,.001,s*.52,-.55+i*.16,"927464"]])
		for j in 9:
			var z := -.77+.15*j
			var x: float = s*(.33+.045*cos(3.*z))
			var y := .195-.17*j/9.+.027*cos(j*2.7)
			mane.append([[y-.23,.001,.001,x*1.12,z+.19],[y,.051,.133,x,z,"624743"],
				[y+.15,.041,.086,x*.73,z-.068,"392c34"]])
	part(ruff,"Mantle",mane)
	skull = Node3D.new()
	ruff.add_child(skull)
	skull.position = Vector3(0,.39,-1.03)
	part(skull,"Muzzle",[[[-.765,.077,.055,0,.095],[-.706,.145,.096,0,.09,"201b23"],
		[-.61,.153,.104,0,.09,"33252b"],[-.4,.136,.133,0,.048,"73534a"],
		[-.24,.226,.217,0,.01,"b08a68"],[-.096,.28,.249,0,-.02,"7e5946"],
		[.108,.28,.236,0,-.015,"51393c"],[.256,.08,.105,0,.01,"342632"]]],Vector3.ZERO,true)
	jaw = part(skull,"Jaw",[[[-.66,.08,.03,0,.08],[-.59,.119,.054,0,.08,"af8061"],
		[-.33,.115,.07,0,.06,"785754"],[0,.162,.09,0,0,"352731"]]],Vector3(0,-.157,0),true)
	var mask := []
	for s in [-1,1]:
		mask.append([[.06,.122,.17,s*.14,.005],[.26,.123,.116,s*.195,.08,"30232a"],
			[.38,.074,.08,s*.22,.143,"70463e"],[.563,.002,.003,s*.295,.19,"1a151c"]])
		mask.append([[.03,.095,.15,s*.172,-.246],[.12,.084,.144,s*.19,-.19,"d1a37c"],
			[.18,.013,.087,s*.234,-.048,"e9c692"]])
		for i in 4:
			var z := -.545+i*.081
			mask.append([[-.31+.075*min(i,1),.002,.002,s*.134,z-.02],
				[-.13,.027,.035,s*.119,z,"efcb9d"]])
		var eye = land.shape(skull,Vector3(s*.191,.012,-.309),Vector3(.099,.057,.089),"ff554d","sphere")
		eye.rotation.z = .4*s
		land.shape(skull,eye.position+Vector3(s*.014,.002,-.033),Vector3(.053,.035,.047),"ffcb78","sphere")
	part(skull,"Ears",mask)
	tail = part(ruff,"Brush",[[[0,.127,.14,0,0],[.28,.116,.153,0,.065,"352831"],
		[.6,.147,.165,0,.29,"48363d"],[.87,.114,.113,0,.36,"674138"],
		[1.1,.005,.008,0,.295,"c3875e"]]],Vector3(0,.15,.86),true)
	for end in [-1,1]:
		for s in [-1,1]:
			var id := str(limbs.size())
			var upper = part(self,"Haunch"+id,[[[-1.,.112,.105,0,0],[-.63,.15,.18,0,0,"40313a"],
				[-.12,.19,.246,0,0,"5a4446"],[.23,.165,.196,0,0,"413238"],[.38,.01,.01,0,0,"372a32"]]])
			var shin = part(self,"Shin"+id,[[[-1.,.075,.072,0,0],[-.79,.079,.081,0,0,"261e26"],
				[-.28,.11,.12,0,0,"584448"],[.18,.097,.113,0,0,"463236"]]])
			var wrist = part(self,"Hock"+id,[[[-1.1,.08,.086,0,0],[-.77,.067,.067,0,0,"332532"],
				[-.31,.074,.078,0,0,"462f2c"],[-.21,.088,.09,0,0,"b0814e"],[.17,.072,.077,0,0,"392a2d"]]])
			var toes := [[[0.,.11,.145,0,-.058],[.085,.129,.19,0,-.062,"473439"],[.177,.075,.094,0,0,"362b35"]]]
			for i in [-1,0,1]:
				toes.append([[.008,.005,.008,i*.072,-.31],[.068,.034,.079,i*.072,-.217,"e4c195"]])
			var paw = part(self,"Paw"+id,toes)
			limbs.append([s,end,upper,shin,wrist,paw])
	pose(0.,0.,0.,0.,0.)

func segment(node: Node3D,a: Vector3,b: Vector3):
	var delta := b-a
	node.position = a
	node.rotation.x = atan2(-delta.z,-delta.y)
	node.scale.y = delta.length()

func pose(dt: float,travel: float,_strike: float,_echo: float,_rush: float,_jump:=0.,_roll:=0.,_pace:=0.):
	animate(dt,travel,0.)

func bound(dt: float,t: float):
	animate(dt,0.,0.)
	var hop := .23*sin(PI*t)
	chest.position.y += hop
	for leg in limbs:
		for i in range(2,6):
			leg[i].position.y += hop

func animate(dt: float,travel: float,t: float):
	phase = fmod(phase+travel*4.8,TAU)
	breathing += dt
	weight = move_toward(weight,1. if travel>.0001 else 0.,dt*10.)
	recoil = maxf(0.,recoil-dt)
	var spring := smoothstep(.49,1.,t)
	var air := 4.*spring*(1.-spring)
	if airborne and (t==0. or t>=1.):
		landing = .2
	airborne = air>0.
	landing = maxf(0.,landing-dt)
	var crouch := smoothstep(.04,.44,t)*(1.-smoothstep(.44,.62,t))+.68*sin(PI*landing/.2)
	var flinch := sin(PI*recoil/.3)
	var rise := 1.16*air
	var bob := .021*sin(breathing*3.2)+.052*weight*absf(sin(phase))
	chest.position = Vector3(0,1.03+rise+bob-.31*crouch,.18*crouch+.08*flinch)
	chest.rotation.x = PI/2-.155*crouch+.16*air*(1.-2.*spring)
	skull.rotation.x = -.11-.2*crouch+.16*flinch+.052*sin(phase)*weight
	jaw.rotation.x = PI/2-.07-.38*air-.13*crouch-.045*sin(breathing*4.)
	tail.rotation.y = .28*sin(breathing*3.)+.13*sin(phase)
	tail.rotation.x = PI/2+.24+.24*air-.29*crouch
	for leg in limbs:
		var side: int = leg[0]
		var end: int = leg[1]
		var step := fmod(phase+(PI if end*side==1 else 0.),TAU)
		# In stance, cancel the root travel so the toe stays planted.
		var stride := (PI*.5-absf(step-PI))/4.8
		var x := side*(.267 if end<0 else .226)
		var hip := chest.position+Vector3(x,.05,.59*end)
		var foot := Vector3(x,rise+.16*weight*maxf(0.,sin(step))+.4*air,
			.69*end-stride*weight+.43*air*end)
		var ankle := foot+Vector3(0,.24,.055 if end<0 else .17)
		# Two equal links fold at the elbow or stifle in opposite directions.
		var bone := .497 if end<0 else .542
		var axis := ankle-hip
		var bend := sqrt(maxf(0.,bone*bone-.25*axis.length_squared()))
		var knee := hip.lerp(ankle,.5)+Vector3.RIGHT.cross(axis).normalized()*end*bend
		segment(leg[2],hip,knee)
		segment(leg[3],knee,ankle)
		segment(leg[4],ankle,foot+Vector3.UP*.1)
		leg[5].position = foot
		leg[5].rotation.x = -.52*air-.32*weight*maxf(0.,sin(step))
