shader_type spatial;
render_mode cull_back;
// The coat of the ash hound: fur.gdshader with embers that breathe at the
// roots of the hairs, and a head that nods and opens its mouth.
uniform float reach = .08;
uniform float grain = 46.;
uniform float layers = 9.;
uniform vec3 comb = vec3(0.,-.25,.8);
uniform vec3 dye = vec3(1.25,1.08,1.05);
uniform float heat = .5;
// The head turns around this point of the neck, the jaw around the other.
uniform float head = 0.;
uniform float nod = 0.;
uniform float gape = 0.;
const vec3 NECK = vec3(0.,1.16,-.70);
const vec3 HINGE = vec3(0.,1.20,-1.04);
varying vec3 root;
varying float layer;
varying float fleece;
float hash(vec3 p) {
	p = fract(p*vec3(.1031,.1030,.0973));
	p += dot(p,p.yxz+33.33);
	return fract((p.x+p.y)*p.z);
}
float cloud(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f*f*(3.-2.*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1.,0.,0.)),f.x),mix(hash(i+vec3(0.,1.,0.)),hash(i+vec3(1.,1.,0.)),f.x),f.y),
		mix(mix(hash(i+vec3(0.,0.,1.)),hash(i+vec3(1.,0.,1.)),f.x),mix(hash(i+vec3(0.,1.,1.)),hash(i+vec3(1.)),f.x),f.y),f.z);
}
vec3 turn(vec3 p,float a) {
	return vec3(p.x,p.y*cos(a)-p.z*sin(a),p.y*sin(a)+p.z*cos(a));
}
void vertex() {
	layer = float(INSTANCE_ID)/layers;
	root = VERTEX;
	fleece = COLOR.a;
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	float jaw = head*smoothstep(-1.06,-1.16,p.z)*(1.-smoothstep(1.155,1.195,p.y))*gape;
	p = HINGE+turn(p-HINGE,jaw);
	n = turn(n,jaw);
	float bend = head*smoothstep(-.60,-.86,p.z)*nod;
	p = NECK+turn(p-NECK,bend);
	n = turn(n,bend);
	VERTEX = p+(n+comb*layer)*reach*layer*COLOR.a;
	NORMAL = n;
}
void fragment() {
	vec3 spot = root*grain;
	float tall = hash(floor(spot));
	float wide = length(fract(spot)-.5);
	if (layer>0. && (fleece<.05 || tall<layer*.92 || wide>.72-.5*layer)) {
		discard;
	}
	vec3 skin = COLOR.rgb*dye;
	vec3 tint = skin*2.*mix(.30,1.15,layer)*(.8+.4*tall);
	// Tips burnt to pale ash.
	tint = mix(tint,vec3(.46,.42,.41),layer*layer*.6*tall);
	ALBEDO = mix(tint,skin,step(fleece,.05));
	ROUGHNESS = .85;
	SPECULAR = .2;
	float glow = cloud(root*7.+vec3(0.,-TIME*.12,0.));
	float vein = 1.-smoothstep(.0,.045,abs(cloud(root*5.3+4.)-.5));
	float ember = vein*smoothstep(.35,.7,glow)*(1.-layer*.8)*step(.05,fleece);
	EMISSION = vec3(1.,.27,.05)*ember*heat*(.8+.2*sin(TIME*2.+root.z*5.))+tint*.22;
}
