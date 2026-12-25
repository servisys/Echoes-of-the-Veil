shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
#include "res://echo_light.gdshaderinc"
// Burnt trunks. Fire still lives in the deepest cracks near the roots.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 player_chest;
// The island's trees drowned, they never burnt.
uniform float fire=1.;
varying vec3 at;
varying float height;
void vertex(){
	at=VERTEX;
	height=VERTEX.y;
}
void fragment(){
	vec2 bark=vec2(UV.x*2.,at.y*.16);
	float ridge=texture(grain,bark).r;
	float fine=texture(grain,vec2(UV.x*7.,at.y*.9)).r;
	float crack=smoothstep(.46,.36,ridge*.65+fine*.35);
	ALBEDO=mix(vec3(.075,.068,.068),vec3(.012,.011,.013),crack);
	ALBEDO=mix(ALBEDO,vec3(.24,.225,.22),smoothstep(.55,.7,texture(grain,at.xz*.4+at.y*.07).r)*.7);
	float live=smoothstep(2.7,.2,height)*smoothstep(.45,.6,texture(grain,at.xz*.045).r+.1*sin(TIME*.9+at.x*2.+at.z));
	EMISSION=vec3(1.,.27,.05)*crack*live*1.6*fire;
	// Open a hole when a trunk stands between the eye and the player.
	vec3 ray=player_chest-CAMERA_POSITION_WORLD;
	vec3 offset=at-CAMERA_POSITION_WORLD;
	float t=clamp(dot(offset,ray)/max(dot(ray,ray),.001),0.,1.);
	float radius=mix(.36,1.04,t);
	float cover=1.-smoothstep(.48*radius,radius,length(offset-ray*t));
	float dither=fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.00584))));
	ALPHA=step(cover,dither);
	ALPHA_SCISSOR_THRESHOLD=.5;
	ROUGHNESS=.95;
	EMISSION+=ALBEDO*echo_light(at);
}
