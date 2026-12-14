shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform float age;
uniform vec3 tint : source_color;
uniform bool echo;
void vertex(){
	if(echo){
		float a=UV.x*6.283185;
		VERTEX.y+=.13*sin(9.*a+age*9.)+.078*sin(17.*a-age*12.);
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
	ALPHA=.78*strength*(1.-smoothstep(.45,1.,age));
}
