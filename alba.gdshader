shader_type spatial;
#include "res://echo_light.gdshaderinc"
#include "res://surfaces.gdshaderinc"
// Ground of the eastern shore: dry gold grass, sand around the hourglass, the
// worn cobbles of Quasigiorno. The corners say track, sand and paving.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
varying vec3 at;
varying vec3 up;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=NORMAL;
}
void fragment(){
	vec2 uv=at.xz;
	float broad=texture(grain,uv*.037).r;
	float patch=texture(grain,uv*.18).r;
	float speck=texture(grain,uv*.93).r;
	float grit=texture(grain,uv*2.7).r;
	float trail=smoothstep(.42,.72,COLOR.r+.55*(patch-.5)+.25*(grit-.5));
	float sand=smoothstep(.35,.65,COLOR.g+.4*(patch-.5));
	float stone=smoothstep(.4,.62,COLOR.b+.5*(patch-.5)+.2*(speck-.5));
	vec3 floor_at=vec3(uv*.31,5.);
	vec3 low=texture(surface_relief,floor_at).rgb;
	vec3 meadow=texture(surface_color,floor_at).rgb*(.7+.75*broad);
	meadow=mix(meadow*vec3(1.25,1.2,.8),meadow*vec3(1.9,1.35,.72)+vec3(.045,.028,.006),smoothstep(.38,.62,broad*.6+patch*.4));
	vec3 trodden=mix(vec3(.16,.115,.08),vec3(.33,.25,.175),speck*.6+grit*.4)*(.75+.5*broad);
	vec3 color=mix(meadow,trodden,trail);
	vec3 road_at=vec3(uv*.42+.05*vec2(patch,broad),0.);
	vec3 slab=texture(surface_color,road_at).rgb*vec3(1.12,1.02,.94)*(.8+.5*broad);
	vec3 high=texture(surface_relief,road_at).rgb;
	color=mix(color,slab,stone);
	// Ripples of sand, all leaning the same way: there is no wind to change them.
	float ripple=.5+.5*sin(dot(uv,vec2(1.7,2.3))+7.*patch+3.*broad);
	vec3 dust=mix(vec3(.40,.29,.19),vec3(.62,.48,.33),.45*ripple+.35*speck+.2*grit);
	color=mix(color,dust*(.75+.4*broad),sand*(1.-stone));
	float steep=smoothstep(.90,.76,up.y+.1*(patch-.5))*(1.-sand);
	color=mix(color,mix(vec3(.11,.09,.09),vec3(.33,.28,.27),patch*.7+grit*.3),steep);
	// Wet earth where the ground goes under.
	float wet=smoothstep(.10,-.45,at.y+.25*(patch-.5));
	color*=1.-.55*wet;
	vec3 relief=mix(low,high,stone);
	ALBEDO=color;
	ROUGHNESS=mix(mix(relief.b,.95,max(sand,trail)*(1.-stone)),.16,wet*.85);
	SPECULAR=.35+.35*wet;
	vec2 tilt=(relief.xy*2.-1.)*(1.-.8*sand*(1.-stone))*(1.-.6*wet);
	tilt+=vec2(.25,.34)*(ripple-.5)*sand*(1.-stone);
	NORMAL=normalize((VIEW_MATRIX*vec4(relieve(normalize(up),vec3(1.,0.,0.),vec3(0.,0.,1.),tilt,.95),0.)).xyz);
	EMISSION=ALBEDO*echo_light(at);
}
