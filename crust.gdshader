shader_type spatial;
#include "res://echo_light.gdshaderinc"
// Those who turned round. Rough salt: soft hollows, crystals that catch light.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
varying vec3 own;
varying vec3 at;
void vertex(){ own=VERTEX; at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	// Whatever stands between the eye and the hero thins out.
	float close=smoothstep(2.4,4.1,length(VERTEX));
	if(close<fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))) discard;
	float broad=texture(grain,vec2(own.x+own.z*.7,own.y)*.34).r;
	float fine=texture(grain,vec2(own.x-own.z,own.y+own.z*.3)*2.1).r;
	float glint=smoothstep(.70,.80,texture(grain,vec2(own.x+own.z,own.y)*5.3).r);
	float low=smoothstep(.9,.0,at.y);
	ALBEDO=mix(vec3(.50,.53,.56),vec3(.74,.77,.79),smoothstep(.3,.7,.6*broad+.4*fine))*(1.-.22*low);
	ROUGHNESS=mix(.8,.25,glint);
	SPECULAR=.4+.4*glint;
	RIM=.35;
	RIM_TINT=.3;
	EMISSION=ALBEDO*(vec3(.05,.06,.075)+echo_light(at));
}
