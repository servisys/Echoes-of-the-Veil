shader_type spatial;
render_mode unshaded,depth_draw_never,shadows_disabled,blend_add;
// Something walks under the water.
void fragment(){
	vec2 p=(UV-.5)*2.;
	float r=length(p);
	float wave=.5+.5*sin(r*17.-TIME*7.);
	float eyes=smoothstep(.055,.02,length(vec2(abs(p.x)-.09,p.y+.06)));
	ALBEDO=vec3(.35,.95,.8)*(pow(wave,3.)*.75+.25*(1.-r))+vec3(.9,1.,.95)*eyes*1.6;
	ALPHA=(1.-smoothstep(.55,1.,r))*(.35+.65*max(pow(wave,3.),eyes));
}
