shader_type spatial;
render_mode unshaded,depth_draw_never,shadows_disabled;
// A sign cut by hand into the standing stone: worn edges, light in the groove.
uniform sampler2D sheet : filter_linear_mipmap;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec4 cell;
uniform vec3 tint : source_color;
uniform float power;
void fragment(){
	vec2 rough=vec2(texture(grain,UV*.16).r,texture(grain,UV*.16+.4).r)-.5;
	vec2 uv=clamp(UV+rough*.09,0.,1.);
	float a=texture(sheet,cell.xy+uv*cell.zw).a;
	float lip=texture(sheet,cell.xy+clamp(uv+vec2(.02,.028),0.,1.)*cell.zw).a;
	float wear=smoothstep(.34,.56,texture(grain,UV*.34+.2).r);
	float cut=smoothstep(.4,.6,a)*(.35+.65*wear);
	float edge=smoothstep(.4,.6,a)*(1.-smoothstep(.35,.65,lip));
	vec3 dark=vec3(.022,.026,.030);
	vec3 pale=vec3(.16,.18,.20);
	float pulse=.8+.2*sin(TIME*1.7);
	vec3 glow=tint*power*pulse*(.25+.6*wear);
	ALBEDO=mix(dark,pale,edge*.8)+glow;
	ALPHA=max(cut,edge*.6);
}
