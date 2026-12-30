shader_type spatial;
render_mode cull_back;
// Coat, leather and hair of whatever carries a rider: colour from the mesh,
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
// Stripes, rosettes and dapples in the three channels.
uniform sampler2D figure : repeat_enable, filter_linear_mipmap, hint_default_black;
uniform int pattern = 0;
uniform vec3 mark : source_color = vec3(0.);
varying vec3 root;
varying vec3 bent;
varying vec3 still;
void vertex() {
	root = VERTEX;
	bent = NORMAL;
	still = vec3(UV2.x,UV.y,UV.x);
}
void fragment() {
	vec3 n = abs(bent);
	vec2 at = n.x>max(n.y,n.z) ? root.zy : (n.y>n.z ? root.xz : root.xy);
	float hair = texture(grain,at*vec2(2.3,5.1)).r;
	float cloud = texture(grain,at*.7).r;
	vec3 base = COLOR.rgb*cast;
	if (dyed>.5) {
		float light = dot(COLOR.rgb,vec3(.2126,.7152,.0722))*gain;
		if (dyed>1.5) {
			// Cloth: the hem keeps its brightness.
			base = middle*light/.021;
		} else {
			float t = light<.095 ? .5*pow(light/.095,.62) : .5+.5*min(1.,(light-.095)/.27);
			base = t<.5 ? mix(deep,middle,t*2.) : mix(middle,bright,t*2.-1.);
			base *= mix(.45,1.,smoothstep(0.,.03,light));
			if (pattern>0) {
				vec2 flat_ = vec2(still.z,still.y+.55*abs(still.x));
				// On the legs the stripes lie across.
				float leg = 1.-smoothstep(.72,.84,still.y);
				vec3 ink = pattern==1 ? mix(texture(figure,flat_*vec2(1.1,.8)).rrr,texture(figure,vec2(still.y*1.9,(still.z+still.x)*.7)).rrr,leg) : (pattern==2 ? texture(figure,flat_*vec2(1.55,1.55)).ggg : texture(figure,flat_*1.1).bbb);
				// Breast and brow face forward.
				if (pattern<3) {
					vec3 ahead = texture(figure,vec2(still.y*1.6,still.x*1.1)).rgb;
					if (pattern==2) {
						ahead = texture(figure,vec2(still.x,still.y)*1.55+.37).ggg;
					}
					ink = mix(ink,ahead,smoothstep(.55,.8,n.z)*(1.-leg));
				}
				float over = pattern==3 ? smoothstep(.75,1.05,still.y) : smoothstep(.02,.2,still.y);
				// The pale belly and the face carry less of it.
				over *= pattern==3 ? 1. : 1.-.55*smoothstep(.6,.95,t);
				base = mix(base,mark*(.5+.5*smoothstep(0.,.1,light)),ink.r*over);
			}
		}
	}
	vec3 tint = base*(.62+.42*hair+.34*cloud);
	ALBEDO = tint;
	ROUGHNESS = clamp(COLOR.a+.22*(hair-.5),.05,1.);
	SPECULAR = .42;
	RIM = .5;
	RIM_TINT = .55;
	EMISSION = tint*vec3(.17,.18,.215);
}
