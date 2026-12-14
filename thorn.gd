extends RefCounted

# Bare, wind-twisted boughs share the existing trunk colliders and sector batches.
static func limb(land,a: Vector3,b: Vector3,width: float):
	var d := b-a
	var wood = land.shape(land,(a+b)*.5,Vector3(width,d.length()+.038,width),"342730",.6)
	wood.quaternion = Quaternion(Vector3.UP,d.normalized())

static func grow(land,pos: Vector3,seed_value: int):
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var tip := pos
	for i in 5:
		var start := tip
		tip += Vector3(rng.randf_range(-.59,.48),1.08,rng.randf_range(-.53,.61))
		limb(land,start,tip,.61-i*.101)
		if i<1:
			continue
		for j in 2:
			var dir := Vector3.RIGHT.rotated(Vector3.UP,2.36*i+j*PI+rng.randf_range(-.3,.3))
			var elbow := tip+dir*1.1+Vector3.UP*rng.randf_range(.15,.83)
			var fork := elbow+dir*.54+Vector3.UP*.94
			limb(land,tip,elbow,.21-i*.028)
			limb(land,elbow,fork,.122-i*.014)
			limb(land,fork,fork+dir*.6+Vector3.UP*.46,.043)
			limb(land,fork,fork-dir*.23+Vector3.UP*.86,.036)
			limb(land,elbow,elbow+dir*.92-Vector3.UP*.2,.05)
