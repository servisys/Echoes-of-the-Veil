shader_type spatial;
render_mode cull_back;
// Hair, eyes and teeth of whatever carries a rider: colour from the mesh,
// sheen in its alpha. A coat of its own keeps only how light the mesh is and
// goes from "deep" through "middle" to "bright".
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 cast : source_color = vec3(1.);
uniform float dyed = 0.;
// Black hair in the mesh is lifted before it takes a colour.
uniform float gain = 1.;
uniform vec3 deep : source_color = vec3(0.);
uniform vec3 middle : source_color = vec3(.5);
uniform vec3 bright : source_color = vec3(1.);
varying vec3 root;
varying vec3 bent;
void vertex() {
	root = VERTEX;
	bent = NORMAL;
}
void fragment() {
	vec3 n = abs(bent);
	vec2 at = n.x>max(n.y,n.z) ? root.zy : (n.y>n.z ? root.xz : root.xy);
	float hair = texture(grain,at*vec2(2.3,5.1)).r;
	float cloud = texture(grain,at*.7).r;
	vec3 base = COLOR.rgb*cast;
	if (dyed>.5) {
		float light = dot(COLOR.rgb,vec3(.2126,.7152,.0722))*gain;
		float t = light<.095 ? .5*pow(light/.095,.62) : .5+.5*min(1.,(light-.095)/.27);
		base = t<.5 ? mix(deep,middle,t*2.) : mix(middle,bright,t*2.-1.);
		base *= mix(.45,1.,smoothstep(0.,.03,light));
	}
	vec3 tint = base*(.62+.42*hair+.34*cloud);
	ALBEDO = tint;
	ROUGHNESS = clamp(COLOR.a+.22*(hair-.5),.05,1.);
	SPECULAR = .42;
	RIM = .5;
	RIM_TINT = .55;
	EMISSION = tint*vec3(.17,.18,.215);
}
