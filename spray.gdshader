shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
// What a waterfall throws up at its foot: each card is one puff of drops that
// rises, spreads and falls back. All the motion is here, none in a script.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
varying flat float seed;
varying float age;
void vertex(){
	seed=fract(sin(float(INSTANCE_ID)*12.9898)*43758.545);
	float speed=mix(.28,.52,fract(seed*7.3));
	age=fract(TIME*speed+seed);
	vec3 at=MODEL_MATRIX[3].xyz;
	vec2 out_=vec2(fract(seed*31.7),fract(seed*91.3)*2.-1.);
	at+=vec3(1.2+2.6*out_.x,0.,out_.y*1.7)*age;
	at.y+=(.5+4.2*pow(fract(seed*17.1),2.))*(age-age*age*.85);
	float s=mix(.8,3.4,age)*(.7+.6*fract(seed*53.));
	at.y+=s*.08-.25;
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*s,INV_VIEW_MATRIX[1]*s,INV_VIEW_MATRIX[2]*s,vec4(at,1.));
}
void fragment(){
	float d=length(UV*2.-1.);
	float n=texture(grain,UV*.09+vec2(seed,seed*3.+age*.03)).r;
	float drops=smoothstep(.42,.62,texture(grain,UV*.32+seed*5.).r);
	float soft=smoothstep(1.,.0,d);
	float a=soft*(.75+1.1*n)*(1.-age)*smoothstep(0.,.08,age);
	ALBEDO=mix(vec3(.46,.60,.72),vec3(.76,.88,.98),drops);
	ALPHA=clamp(a*(.42+.5*drops),0.,.7);
}
