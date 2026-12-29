shader_type spatial;
#include "res://echo_light.gdshaderinc"
// Ground of the Bassa dei Lumi: moss, black mud, and the wet edge where it
// goes under. The corners say track, and where the moss gives light.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec2 seat;
uniform vec3 lume = vec3(.10,.52,.46);
varying vec3 at;
varying vec3 up;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=NORMAL;
}
void fragment(){
	vec2 uv=at.xz;
	float broad=texture(grain,uv*.037).r;
	float patch=texture(grain,uv*.19).r;
	float speck=texture(grain,uv*.95).r;
	float grit=texture(grain,uv*2.8).r;
	float trail=smoothstep(.42,.75,COLOR.r+.5*(patch-.5)+.2*(grit-.5));
	vec3 moss=mix(vec3(.055,.085,.050),vec3(.17,.22,.11),patch*.6+speck*.5)*(.6+.8*broad);
	vec3 mud=mix(vec3(.045,.038,.034),vec3(.15,.125,.10),speck*.6+grit*.4);
	vec3 worn=mix(vec3(.13,.105,.08),vec3(.29,.235,.17),speck*.6+grit*.4)*(.75+.5*broad);
	vec3 color=mix(mud,moss,smoothstep(.40,.58,patch*.55+broad*.45));
	color=mix(color,worn,trail);
	float wet=smoothstep(.18,-.40,at.y+.3*(patch-.5));
	color*=1.-.55*wet;
	ALBEDO=color;
	ROUGHNESS=mix(.93,.12,wet*.9);
	SPECULAR=.3+.3*wet;
	vec3 n=normalize(up+vec3((speck-.5)*.35+(grit-.5)*.2,0.,(patch-.5)*.35+(grit-.5)*.25)*(1.-.75*wet));
	NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
	// Threads of light in the moss, slow as breath.
	float thread=smoothstep(.045,.0,abs(texture(grain,uv*.12+vec2(.4,.1)).r-.5))*smoothstep(.4,.7,speck);
	EMISSION=ALBEDO*echo_light(at)+lume*COLOR.g*thread*(1.-trail)*(.35+.25*sin(TIME*.7+at.x*.2+at.z*.13));
}
