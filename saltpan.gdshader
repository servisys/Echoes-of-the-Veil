shader_type spatial;
#include "res://echo_light.gdshaderinc"
// Bed of the sea that left: plates of salt with raised edges, dark mud where
// the crust is thin, and a few pools that never dried.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform sampler2D cracks : repeat_enable,filter_linear_mipmap;
uniform vec3 heart;
varying vec3 at;
varying vec3 up;
void vertex(){ at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; up=NORMAL; }
void fragment(){
	vec2 uv=at.xz;
	vec2 p=uv-heart.xz;
	float broad=texture(grain,uv*.023).r;
	float patch=texture(grain,uv*.13).r;
	float grit=texture(grain,uv*1.7).r;
	vec4 plate=texture(cracks,uv*.17);
	float ridge=plate.g;
	float worn=1.-smoothstep(.9,2.6,abs(p.x-1.6*sin(p.y*.09))+2.*(patch-.5));
	// Mud shows through where the salt is thin, and along the trodden way.
	float mud=smoothstep(.50,.66,broad*.55+patch*.45+.16*worn);
	vec3 salt=mix(vec3(.40,.43,.46),vec3(.66,.69,.71),.35*grit+.65*patch);
	salt*=.82+.30*plate.b;
	vec3 clay=mix(vec3(.105,.090,.082),vec3(.20,.175,.16),grit);
	vec3 color=mix(salt,clay,mud*.86);
	color=mix(color,vec3(.80,.84,.86),smoothstep(.35,.95,ridge)*(.6-.35*mud));
	color*=1.-.35*smoothstep(.3,.8,plate.r)*(1.-ridge);
	float pool=smoothstep(.60,.68,broad)*smoothstep(.02,.0,at.y);
	color=mix(color,vec3(.03,.045,.05),pool*(1.-.8*ridge));
	ALBEDO=color;
	ROUGHNESS=mix(.78-.15*grit,.22,pool*(1.-ridge));
	SPECULAR=.3;
	float e=.012;
	vec2 slope=vec2(texture(cracks,(uv+vec2(e,0.)*8.)*.17).g-ridge,texture(cracks,(uv+vec2(0.,e)*8.)*.17).g-ridge)*(1.-pool);
	NORMAL=normalize((VIEW_MATRIX*vec4(normalize(up-vec3(slope.x,0.,slope.y)*.8),0.)).xyz);
	EMISSION=ALBEDO*echo_light(at);
}
