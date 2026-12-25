shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled,fog_disabled;
// The sea held upright. Light comes from behind it, and with it the outline
// of those who are still inside.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec3 heart;
uniform float level = 1.;
uniform vec3 glow : source_color = vec3(.16,.62,.55);
varying vec3 at;
void vertex(){ at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float limb(vec2 p,vec2 a,vec2 b,float r0,float r1){
	vec2 d=b-a;
	float t=clamp(dot(p-a,d)/dot(d,d),0.,1.);
	return length(p-a-d*t)-mix(r0,r1,t);
}
float sailor(vec2 p,float way){
	// Head bowed, arms lifted by the water, legs trailing.
	float drift=.07*sin(TIME*.6+way*4.);
	float d=length((p-vec2(.03,.60))*vec2(1.12,1.))-.095;
	d=min(d,limb(p,vec2(0.,.42),vec2(-.02,.02),.135,.10));
	d=min(d,limb(p,vec2(-.11,.40),vec2(-.33,.47+drift),.05,.038));
	d=min(d,limb(p,vec2(-.33,.47+drift),vec2(-.45,.70+drift),.038,.022));
	d=min(d,limb(p,vec2(.11,.40),vec2(.30,.36-drift),.05,.038));
	d=min(d,limb(p,vec2(.30,.36-drift),vec2(.47,.52-drift),.038,.022));
	d=min(d,limb(p,vec2(-.05,.0),vec2(-.10,-.36),.072,.045));
	d=min(d,limb(p,vec2(-.10,-.36),vec2(-.04-drift,-.70),.045,.028));
	d=min(d,limb(p,vec2(.04,.0),vec2(.13,-.33),.072,.045));
	d=min(d,limb(p,vec2(.13,-.33),vec2(.19+drift,-.62),.045,.028));
	return smoothstep(.07,-.05,d);
}
void fragment(){
	vec3 v=at-heart;
	// The way in is cut out of the wall.
	if(v.z>0. && abs(v.x)<7.2 && v.y<7.6) discard;
	float a=atan(v.x,v.z);
	vec2 uv=vec2(a*2.8,v.y*.17);
	float slow=texture(grain,uv*.5+vec2(TIME*.008,TIME*.02)).r;
	float body=texture(grain,uv*vec2(.9,.6)+vec2(slow*.3,TIME*.035)).r;
	float fine=texture(grain,uv*vec2(2.6,1.3)+vec2(-TIME*.02,TIME*.07)).r;
	float vein=1.-smoothstep(0.,.07,abs(body*.6+fine*.4-.5));
	float up=clamp(v.y/14.,0.,1.);
	vec3 color=mix(vec3(.008,.05,.055),glow*.55,pow(up,1.5)*.9+.32*body*body);
	color+=glow*vein*(.16+.35*up);
	// Eight of the crew, drifting.
	float cell=floor(a/TAU*11.+11.);
	float turn=(a/TAU*11.+11.-cell-.5)*5.2;
	float lift=3.2+1.6*sin(cell*2.3)+.5*sin(TIME*.35+cell);
	vec2 q=vec2(turn+.25*sin(TIME*.22+cell*1.7),v.y-lift)*.62;
	float lean=.4*sin(cell*3.1+TIME*.13);
	q=mat2(vec2(cos(lean),sin(lean)),vec2(-sin(lean),cos(lean)))*q;
	color=mix(color,vec3(.006,.03,.034),.78*sailor(q,cell)*level*(.55+.45*sin(cell*5.1)*sin(cell*5.1)));
	float top=14.*level+.35*sin(a*9.+TIME)+.5*fine;
	if(v.y>top) discard;
	color+=vec3(.55,.8,.75)*smoothstep(.8,0.,top-v.y)*.6;
	ALBEDO=color;
}
