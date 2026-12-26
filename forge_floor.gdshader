shader_type spatial;
#include "res://echo_light.gdshaderinc"
// The floor of the Foundry: soot-black flags, and the channels where bronze
// runs from the furnace to the middle and out to the four bells.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
// 0 a banked fire, 1 the channels are full.
uniform float heat = .3;
varying vec3 world;
varying vec2 at;

float line(vec2 p,vec2 a,vec2 b){
	vec2 d=b-a;
	return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));
}
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	at=VERTEX.xz;
}
void fragment(){
	float r=length(at);
	float soot=texture(grain,at*.13).r;
	float grit=texture(grain,at*1.4).r;
	// Rings of flags, shifted at every ring.
	float ring=floor(r/1.55);
	float round_=max(6.,floor(ring*5.));
	vec2 cell=vec2(fract(r/1.55),fract((atan(at.y,at.x)/TAU+ring*.137)*round_));
	float side=min(cell.y,1.-cell.y)*TAU*max(r,.5)/round_;
	float joint=min(min(cell.x,1.-cell.x)*1.55,side);
	float seam=smoothstep(.07,.02,joint+.03*grit);
	vec3 stone=mix(vec3(.05,.043,.045),vec3(.2,.172,.16),soot)*(.6+.65*grit);
	// Distance from the nearest channel.
	float way=abs(r-5.6);
	way=min(way,line(at,vec2(0.,-16.),vec2(0.,-5.6)));
	for(int i=0;i<4;i++){
		vec2 out_=vec2(i<2 ? 1. : -1.,i%2==0 ? 1. : -1.)*vec2(.779,.627);
		way=min(way,line(at,out_*5.6,out_*9.));
	}
	float bed=smoothstep(.2,.13,way);
	float lip=smoothstep(.36,.3,way)*(1.-bed);
	float flow=texture(grain,at*.55+vec2(TIME*.05,TIME*.08)).r;
	float crust=smoothstep(.75-.55*heat,.95-.35*heat,flow+.18*grit);
	vec3 metal=mix(vec3(.55,.06,.01),vec3(1.3,.44,.07),crust);
	ALBEDO=mix(stone*(1.-.6*seam)+lip*.05,vec3(.02),bed);
	ROUGHNESS=.62+.3*soot;
	EMISSION=metal*bed*(.18+.6*heat)*(.45+.6*crust);
	EMISSION+=vec3(1.,.28,.06)*exp(-max(0.,way-.18)*3.2)*.1*heat*(1.-bed);
	EMISSION+=ALBEDO*echo_light(world);
}
