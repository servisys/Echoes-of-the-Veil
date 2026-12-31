shader_type spatial;
#include "res://echo_light.gdshaderinc"
// The bottom of the open sea: ripples of sand, crusts of salt in the hollows,
// dead weed on the banks and black silt down in the trench. The corners say
// track, weed and depth.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec2 seat;
varying vec3 at;
varying vec3 up;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=NORMAL;
}
void fragment(){
	vec2 uv=at.xz-seat;
	float broad=texture(grain,uv*.031).r;
	float patch=texture(grain,uv*.17).r;
	float speck=texture(grain,uv*.9).r;
	float grit=texture(grain,uv*2.7).r;
	float bend=broad*9.+patch*2.4;
	float comb=.5+.5*sin(uv.x*1.9+uv.y*3.7+bend);
	float near=1.-smoothstep(28.,70.,distance(CAMERA_POSITION_WORLD,at));
	vec3 sand=mix(vec3(.27,.235,.185),vec3(.50,.45,.355),patch*.5+speck*.3+comb*.22*near)*(.68+.62*broad);
	vec3 salt=mix(vec3(.55,.55,.54),vec3(.80,.79,.76),speck);
	vec3 weed=mix(vec3(.13,.10,.075),vec3(.27,.17,.11),speck*.7+grit*.4);
	vec3 silt=mix(vec3(.055,.065,.075),vec3(.15,.165,.17),speck*.6+grit*.4);
	vec3 worn=mix(vec3(.30,.265,.21),vec3(.46,.41,.32),grit*.6+speck*.4)*(.8+.4*broad);
	float crust=smoothstep(.60,.70,patch*.5+broad*.55)*(1.-COLOR.g);
	float line=smoothstep(.035,.0,abs(texture(grain,uv*.21+vec2(.3)).r-.5));
	vec3 color=mix(sand,salt*(1.-.45*line),crust*.72);
	color=mix(color,weed,COLOR.g*smoothstep(.36,.56,patch*.6+speck*.4)*.85);
	color=mix(color,worn,smoothstep(.42,.75,COLOR.r+.5*(patch-.5)+.2*(grit-.5)));
	color=mix(color,silt,smoothstep(.25,.85,COLOR.b+.3*(patch-.5)));
	ALBEDO=color;
	float damp=smoothstep(.7,1.,COLOR.b);
	ROUGHNESS=mix(.94,.42,damp);
	SPECULAR=.25+.25*damp;
	vec3 n=normalize(up+vec3((speck-.5)*.3+(grit-.5)*.2+cos(uv.x*1.9+uv.y*3.7+bend)*.10*near*(1.-COLOR.b),0.,(patch-.5)*.3+(grit-.5)*.2+cos(uv.x*1.9+uv.y*3.7+bend)*.17*near*(1.-COLOR.b)));
	NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
	EMISSION=ALBEDO*echo_light(at);
}
