shader_type spatial;
#include "res://echo_light.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool throne;
uniform bool dial;
varying vec3 p;
varying vec3 n;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-vec3(-160.,0.,0.);
	n=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	bool ground=normalize(n).y>.8 && p.y<.1;
	vec2 uv=ground?p.xz:vec2(atan(p.z,p.x)*10.,p.y*1.7);
	float soot=texture(grain,uv*.14).r;
	float grit=texture(grain,uv*1.5).r;
	vec2 block=uv*.86+grit*.04;
	block.x+=.5*mod(floor(block.y),2.);
	vec2 d=abs(fract(block)-.5);
	float mortar=smoothstep(.445,.498,max(d.x,d.y));
	vec3 slate=mix(vec3(.085,.075,.09),vec3(.39,.36,.33),soot)*(.7+.6*grit);
	ALBEDO=slate*(1.-.7*mortar);
	ROUGHNESS=.42+.45*soot;
	if(ground){
		float r=length(p.xz);
		float a=atan(p.x,p.z);
		float edge=min(abs(r-5.8),abs(r-6.2));
		float marks=step(.96,cos(a*48.))*step(abs(r-6.),.19);
		float seal=max(1.-smoothstep(.015,.056,edge),marks);
		vec3 ember=throne?vec3(.78,.045,.009):vec3(.83,.39,.09);
		EMISSION=ember*seal*(.25+.75*soot);
		if(dial){
			float rays=step(.994,cos(a*12.))*smoothstep(1.3,1.4,r)*(1.-smoothstep(5.5,5.6,r));
			float rim=1.-smoothstep(.028,.06,min(abs(r-1.3),abs(r-5.5)));
			EMISSION=vec3(.07,.53,.74)*seal+vec3(.74,.42,.09)*(rays+rim)*soot;
			ALBEDO*=vec3(.45,.59,.78);
		}
		if(throne) ALBEDO=mix(ALBEDO,vec3(.23,.015,.022),1.-smoothstep(1.45,1.52,abs(p.x)));
	}
	EMISSION+=ALBEDO*echo_light(p+vec3(-160.,0.,0.));
}
