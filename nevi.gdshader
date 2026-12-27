shader_type spatial;
#include "res://echo_light.gdshaderinc"
// Ground of the Nevi Mute: snow with the wind in it, trodden paths, bare rock
// where it is steep, and the glass of the lake. The corners say track and ice.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec2 seat;
// The endings change the snow a little: 0 frozen, 1 thawing.
uniform float thaw = 0.;
varying vec3 at;
varying vec3 up;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=NORMAL;
}
void fragment(){
	vec2 uv=at.xz;
	float broad=texture(grain,uv*.031).r;
	float patch=texture(grain,uv*.17).r;
	float speck=texture(grain,uv*.9).r;
	float grit=texture(grain,uv*2.9).r;
	float trail=smoothstep(.45,.8,COLOR.r+.5*(patch-.5)+.2*(grit-.5));
	float ice=smoothstep(.42,.58,COLOR.b+.18*(patch-.5));
	// Waves the wind has cut, all the same way.
	float wave=.5+.5*sin(dot(uv,vec2(.9,1.6))+6.*broad+3.*patch);
	vec3 snow=mix(vec3(.44,.52,.66),vec3(.80,.86,.93),.35+.45*wave*broad+.4*patch);
	snow*=.86+.22*grit;
	vec3 worn=mix(vec3(.36,.39,.46),vec3(.58,.62,.69),speck*.6+grit*.4);
	vec3 color=mix(snow,worn,trail*.8);
	vec3 earth=mix(vec3(.13,.13,.09),vec3(.24,.26,.13),speck);
	color=mix(color,earth,thaw*smoothstep(.50,.62,patch*.6+broad*.4+.25*trail));
	float steep=smoothstep(.86,.70,up.y+.14*(patch-.5));
	color=mix(color,mix(vec3(.09,.10,.13),vec3(.30,.32,.38),patch*.7+grit*.3),steep*(1.-ice));
	// Ice: deep, with white veins and snow blown over it.
	float vein=smoothstep(.035,.0,abs(texture(grain,uv*.085+vec2(.3,.7)).r-.5))+.7*smoothstep(.02,.0,abs(texture(grain,uv*.21).r-.52));
	vec3 glass=mix(vec3(.05,.13,.20),vec3(.14,.29,.38),broad)+vec3(.40,.50,.56)*vein*.5;
	glass=mix(glass,snow*.9,smoothstep(.58,.72,patch*.6+broad*.4)*.7);
	color=mix(color,glass,ice);
	ALBEDO=color;
	float bare=ice*(1.-smoothstep(.58,.72,patch*.6+broad*.4)*.7);
	ROUGHNESS=mix(.82,.09,bare);
	SPECULAR=mix(.3,.6,bare);
	vec3 n=normalize(up+vec3((wave-.5)*.10+(speck-.5)*.10,0.,(wave-.5)*.16+(grit-.5)*.08)*(1.-bare)*(1.-.5*trail));
	NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
	// Single crystals that catch the light.
	float spark=step(.985,fract(sin(dot(floor(uv*26.),vec2(12.98,78.23)))*43758.5))*smoothstep(26.,6.,distance(CAMERA_POSITION_WORLD,at));
	EMISSION=ALBEDO*echo_light(at)+vec3(.5,.6,.75)*spark*(1.-trail)*(1.-ice)*.55;
}
