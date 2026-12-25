shader_type spatial;
render_mode cull_disabled,depth_draw_never,shadows_disabled;
// A sheet of blood thrown along the cut. It tears into strands and falls.
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
uniform float age;
uniform float seed;
void vertex(){
	float t=UV.x;
	float throw_=1.-pow(1.-age,2.6);
	VERTEX=vec3((UV.y-.5)*mix(.12,.75,t*throw_)*1.2,(.38*sin(t*2.4)*throw_-1.5*age*age*(.35+t))+(UV.y-.5)*.22*t,-(.05+1.75*t)*throw_);
}
void fragment(){
	vec2 at=vec2(UV.x*.35-age*.16+seed,UV.y*.8+seed*3.1);
	float strand=texture(grain,at*vec2(2.6,1.9)).b*.85+texture(grain,at*vec2(3.4,2.6)).g*.55;
	float edge=smoothstep(0.,.18,UV.y)*(1.-smoothstep(.82,1.,UV.y))*(1.-smoothstep(.7,1.,UV.x));
	float cut=mix(.26,1.0,pow(age,.8));
	float a=smoothstep(cut,cut+.05,strand*(.42+.78*edge));
	if(a<.02) discard;
	ALBEDO=mix(vec3(.56,.006,.012),vec3(.22,.002,.006),strand);
	EMISSION=ALBEDO*.34;
	ROUGHNESS=.16;
	SPECULAR=.7;
	ALPHA=a;
}
