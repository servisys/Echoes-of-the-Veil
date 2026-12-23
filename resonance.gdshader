shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform float age;
uniform vec3 tint : source_color;
uniform bool echo;
uniform bool overhead;
uniform bool hybrid;
uniform bool charged;
void vertex(){
	if(echo){
		float a=UV.x*6.283185;
		VERTEX.y+=.13*sin(9.*a+age*9.)+.078*sin(17.*a-age*12.);
	}else if(overhead){
		float arc=UV.x*2.15-.95;
		VERTEX=vec3((UV.y-.5)*.24,-sin(arc)*1.12,-cos(arc)*.96);
	}
}
void fragment(){
	float ridge=abs(UV.y-.5);
	float center=1.-smoothstep(.0,.48,ridge);
	float strength=center*center+.18*center;
	if(echo){
		float lace=.5+.5*sin(UV.x*119.38+age*7.+sin(UV.x*43.98+age*11.)*3.);
		strength*=.55+.45*lace;
	}else{
		float head=age*1.65;
		strength*=smoothstep(head-.63,head-.11,UV.x)*(1.-smoothstep(head-.1,head,UV.x));
		strength*=smoothstep(0.,.15,UV.x)*(1.-smoothstep(.85,1.,UV.x));
	}
	ALBEDO=mix(tint,vec3(1.),center*center*.22);
	if(overhead){
		ALBEDO=mix(vec3(1.,.24,.035),vec3(1.,.94,.63),center);
		strength*=1.6;
	}
	if(echo && (charged || hybrid)){
		float edge = abs(UV.y-.82+.055*sin(UV.x*75.398+age*9.));
		float strand = 1.-smoothstep(.012,.085,edge);
		ALBEDO = mix(ALBEDO,charged ? vec3(1.,.51,.06) : vec3(.6,.33,1.),strand);
		strength += strand*.93;
	}
	ALPHA=.78*strength*(1.-smoothstep(.45,1.,age));
}
