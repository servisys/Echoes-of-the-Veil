shader_type spatial;
#include "res://echo_light.gdshaderinc"
#include "res://surfaces.gdshaderinc"
// Ground of the island: soaked earth, black moss, a worn path to the circle.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec3 heart;
varying vec3 at;
varying vec3 up;
void vertex(){ at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; up=NORMAL; }
void fragment(){
	vec2 uv=at.xz;
	vec2 p=uv-heart.xz;
	float moss=texture(grain,uv*.041).r;
	float patch=texture(grain,uv*.21).r;
	float grit=texture(grain,uv*2.3).r;
	vec3 floor_at=vec3(uv*.29,5.);
	vec3 earth=texture(surface_color,floor_at).rgb*(.42+.5*moss);
	vec3 low=texture(surface_relief,floor_at).rgb;
	vec3 stone_at=vec3(uv*.36+.05*vec2(patch,moss),0.);
	vec3 slate=texture(surface_color,stone_at).rgb*(.42+.5*patch);
	vec3 high=texture(surface_relief,stone_at).rgb;
	float ring=abs(length(p-vec2(0.,-3.))-1.2)-5.4;
	float path=p.y>3. ? abs(p.x-.8*sin(p.y*.21)) : (p.y<-9. ? abs(p.x+.7*sin(p.y*.3)) : 9.);
	float paved=1.-smoothstep(1.2,2.1,min(path,max(0.,ring+1.6))+1.1*(patch-.5)+.7*(grit-.5));
	paved*=smoothstep(.26,.46,patch*.6+moss*.4);
	vec3 relief=mix(low,high,paved);
	vec3 color=mix(earth*mix(vec3(.62,.72,.74),vec3(.48,.70,.42),smoothstep(.45,.62,moss)),slate*vec3(.78,.86,.95),paved);
	// The water has just left: everything near it is dark and shines.
	float wet=smoothstep(.0,-.32,at.y)+.8*smoothstep(.52,.36,patch+.16*high.b);
	wet=clamp(wet,0.,1.);
	color*=1.-.5*wet;
	ALBEDO=color;
	ROUGHNESS=mix(relief.b,.10,wet*.9);
	SPECULAR=.4+.35*wet;
	vec2 tilt=(relief.xy*2.-1.)*(1.-.7*wet);
	NORMAL=normalize((VIEW_MATRIX*vec4(relieve(normalize(up),vec3(1.,0.,0.),vec3(0.,0.,1.),tilt,.95),0.)).xyz);
	EMISSION=ALBEDO*echo_light(at);
}
