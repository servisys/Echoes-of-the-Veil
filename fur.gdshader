shader_type spatial;
render_mode cull_back;
// Layers of the same skin, each a little further out, with the hairs thinning.
uniform float reach = .035;
uniform float grain = 70.;
uniform float layers = 8.;
uniform vec3 comb = vec3(0.,-.35,.75);
uniform float ghost = 0.;
uniform float lift = 1.;
uniform vec3 dye = vec3(1.);
// How much of its own colour the coat loses before it is dyed.
uniform float fade = 0.;
varying vec3 root;
varying float layer;
varying float fleece;
float hash(vec3 p) {
	p = fract(p*vec3(.1031,.1030,.0973));
	p += dot(p,p.yxz+33.33);
	return fract((p.x+p.y)*p.z);
}
void vertex() {
	layer = float(INSTANCE_ID)/layers;
	root = VERTEX;
	fleece = COLOR.a;
	VERTEX += (NORMAL+comb*layer)*reach*layer*COLOR.a;
}
void fragment() {
	vec3 spot = root*grain;
	vec3 cell = floor(spot);
	float tall = hash(cell);
	float wide = length(fract(spot)-.5);
	if (layer>0. && (fleece<.05 || tall<layer*.92 || wide>.72-.5*layer)) {
		discard;
	}
	vec3 skin = mix(COLOR.rgb,vec3(dot(COLOR.rgb,vec3(.45,.45,.10))),fade)*dye;
	vec3 tint = skin*lift*mix(.42,1.12,layer)*(.82+.36*tall);
	ALBEDO = mix(tint,skin,step(fleece,.05));
	ROUGHNESS = .82;
	SPECULAR = .25;
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.5);
	EMISSION = skin*UV.x*1.6+vec3(.25,.75,.85)*ghost*rim;
}
