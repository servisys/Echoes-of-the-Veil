shader_type spatial;
#include "res://echo_light.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
// Colour of the ground it came from, and how much moss it bears.
uniform vec3 cast = vec3(1.);
uniform float green = 1.;
// What lies on it: moss, or snow.
uniform vec3 cover = vec3(.085,.105,.05);
varying vec3 at;
varying vec3 up;
// A rock lying in the open: grey faces, moss on what looks at the sky.
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec2 uv=vec2(at.z+.6*at.x,at.y+.3*at.z);
	float broad=texture(grain,uv*.16).r;
	float fine=texture(grain,uv*vec2(.7,1.1)).r;
	float pit=texture(grain,uv*3.1).r;
	vec3 stone=mix(vec3(.13,.125,.145),vec3(.42,.42,.46),broad*.6+fine*.4)*(.7+.6*pit)*cast;
	float moss=smoothstep(.45,.85,up.y+.5*(fine-.5))*smoothstep(.35,.6,broad+.2*pit);
	ALBEDO=mix(stone,cover*(.6+.9*pit),moss*.85*green);
	ROUGHNESS=.93;
	EMISSION+=ALBEDO*echo_light(at);
}
