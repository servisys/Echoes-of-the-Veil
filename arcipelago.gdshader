shader_type spatial;
#include "res://echo_light.gdshaderinc"
// Ground of Le Affiorate: pale sand at the water, low green above it, and on
// one island the plates of a shell under the moss. The corners say track,
// moss and shell.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec2 seat;
varying vec3 at;
varying vec3 up;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=NORMAL;
}
// Distance from the seam between two plates.
float seam(vec2 p){
	vec2 cell=floor(p);
	float a=9.;
	float b=9.;
	for(int j=-1;j<2;j++){
		for(int i=-1;i<2;i++){
			vec2 c=cell+vec2(float(i),float(j));
			vec2 o=c+.5+.34*sin(vec2(c.x*12.7+c.y*31.1,c.x*26.9+c.y*18.3));
			float d=distance(p,o);
			if(d<a){b=a;a=d;}else{b=min(b,d);}
		}
	}
	return b-a;
}
void fragment(){
	vec2 uv=at.xz-seat;
	float broad=texture(grain,uv*.033).r;
	float patch=texture(grain,uv*.18).r;
	float speck=texture(grain,uv*.93).r;
	float grit=texture(grain,uv*2.8).r;
	vec3 sand=mix(vec3(.42,.36,.27),vec3(.68,.61,.48),patch*.5+speck*.5)*(.75+.45*broad);
	vec3 green=mix(vec3(.075,.12,.06),vec3(.23,.29,.13),patch*.55+speck*.5)*(.65+.75*broad);
	vec3 dry=mix(vec3(.24,.21,.11),vec3(.42,.36,.19),speck*.6+grit*.4);
	vec3 rock=mix(vec3(.17,.17,.16),vec3(.40,.39,.36),speck*.6+grit*.4);
	float high=smoothstep(.55,1.35,at.y+.8*(patch-.5));
	vec3 color=mix(sand,mix(dry,green,smoothstep(.25,.62,COLOR.g*.7+patch*.4)),high);
	color=mix(color,rock,smoothstep(.86,.70,up.y+.12*(patch-.5)));
	float line=1.;
	if(COLOR.b>.02){
		line=smoothstep(.03,.16,seam(uv/6.4+.12*(patch-.5)));
		vec3 plate=mix(vec3(.13,.15,.12),vec3(.36,.34,.23),speck*.4+grit*.25+.35*smoothstep(.0,.6,seam(uv/6.4)));
		color=mix(color,mix(vec3(.03,.045,.035),mix(plate,green,.45*smoothstep(.45,.7,patch)),line),COLOR.b*smoothstep(.8,1.8,at.y));
	}
	color=mix(color,mix(sand*.92,vec3(.33,.26,.17)*(.8+.4*grit),high),smoothstep(.42,.75,COLOR.r+.5*(patch-.5)+.2*(grit-.5))*.8);
	float wet=smoothstep(.10,-.35,at.y+.25*(patch-.5));
	color*=1.-.45*wet;
	ALBEDO=color;
	ROUGHNESS=mix(.94,.2,wet);
	SPECULAR=.25+.3*wet;
	vec3 n=normalize(up+vec3((speck-.5)*.34+(grit-.5)*.2,0.,(patch-.5)*.34+(grit-.5)*.22)*(1.-.6*wet));
	NORMAL=normalize((VIEW_MATRIX*vec4(n,0.)).xyz);
	EMISSION=ALBEDO*echo_light(at)+vec3(.05,.30,.24)*COLOR.b*(1.-line)*smoothstep(1.2,2.2,at.y)*(.35+.3*sin(TIME*.5));
}
