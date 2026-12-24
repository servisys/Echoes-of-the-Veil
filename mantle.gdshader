shader_type spatial;
render_mode cull_disabled;
uniform sampler2D color_map : source_color,filter_linear_mipmap;
uniform sampler2D normal_map : hint_normal,filter_linear_mipmap;
uniform sampler2D orm_map : filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.);
uniform float dyed = 0.;
uniform float speed = 0.;

void vertex(){
	// Skinning runs first, so the sway follows the body. The hem moves most.
	float hem=1.-smoothstep(.25,1.35,VERTEX.y);
	float wave=sin(TIME*2.3+VERTEX.x*7.+VERTEX.y*3.)+.4*sin(TIME*5.1+VERTEX.x*13.);
	VERTEX.z-=hem*(.02+.026*wave+speed*(.34+.07*sin(TIME*9.+VERTEX.x*9.)));
	VERTEX.y+=hem*speed*(.12+.03*wave);
	VERTEX.x+=hem*.014*sin(TIME*1.9+VERTEX.y*4.);
}
void fragment(){
	vec3 base=texture(color_map,UV).rgb;
	float value=dot(base,vec3(.6,.3,.1));
	ALBEDO=mix(base,value*tint*1.5,dyed);
	NORMAL_MAP=texture(normal_map,UV).rgb;
	ROUGHNESS=texture(orm_map,UV).g;
	BACKLIGHT=ALBEDO*.25;
}
