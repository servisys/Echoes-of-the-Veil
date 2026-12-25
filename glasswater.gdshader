shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
// Water standing in a frame, with somebody on the other side.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform float broken = 0.;
varying float seed;
void vertex(){ seed=fract(MODEL_MATRIX[3].z*.137); }
void fragment(){
	vec2 p=(UV-.5)*2.;
	float r=length(p);
	if(r>.98) discard;
	float slow=texture(grain,UV*.3+vec2(seed,TIME*.013)).r;
	float fine=texture(grain,UV*.8+vec2(-TIME*.02,seed)+slow*.2).r;
	float ring=.5+.5*sin(r*24.-TIME*2.6+slow*6.);
	vec3 color=mix(vec3(.01,.06,.065),vec3(.11,.42,.38),slow*slow*1.4);
	color+=vec3(.25,.7,.6)*pow(ring,8.)*.22;
	vec2 q=p+vec2(.06*sin(TIME*.5+p.y*4.),-.05);
	float head=length(q-vec2(0.,-.24))-.13;
	float trunk=length(vec2(max(abs(q.x)-.12,0.),max(abs(q.y-.38)-.34,0.)))-.15;
	float who=smoothstep(.06,-.05,min(head,trunk));
	color=mix(color,vec3(.004,.018,.022),who*.85);
	color+=vec3(.5,1.,.85)*who*smoothstep(.022,.0,abs(abs(q.x)-.045)+abs(q.y+.25)*1.6)*2.;
	color+=vec3(.6,1.,.9)*smoothstep(.86,.98,r)*.35;
	ALBEDO=mix(color,vec3(.012,.02,.02)+.04*fine,broken);
}
