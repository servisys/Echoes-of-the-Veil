shader_type spatial;
render_mode depth_draw_never,shadows_disabled;
// Blood on the ground. Every stain is one instance: seed, birth, seconds it
// takes to spread, and how much of it is loose drops.
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
uniform float clock;
varying flat vec4 life;
void vertex(){ life=INSTANCE_CUSTOM; }
void fragment(){
	vec2 p=UV*2.-1.;
	float age=clock-life.y;
	if(age<0.) discard;
	float grow=life.z>0. ? mix(.12,1.,1.-pow(1.-min(1.,age/life.z),2.2)) : 1.;
	float r=length(p);
	vec2 at=UV*.55+vec2(life.x*7.13,life.x*3.71);
	float n=texture(grain,at).r,b=texture(grain,at*2.3).b;
	float ragged=texture(grain,at*3.1+.17).r-.5;
	float body=grow*(.26+.62*n+.34*ragged)*(1.-life.w*.55)-r;
	float drops=texture(grain,at*1.7+.31).g-.18-smoothstep(.35,1.,r)*.7-(1.-life.w)*.22;
	float a=max(smoothstep(0.,.035,body),smoothstep(0.,.10,drops)*step(r,grow));
	a*=1.-smoothstep(70.,95.,age);
	if(a<.02) discard;
	float dry=smoothstep(8.,45.,age);
	float rim=1.-smoothstep(0.,.10,body);
	ALBEDO=mix(vec3(.30,.006,.008),vec3(.11,.004,.004),clamp(.55*rim+.4*b+.35*dry,0.,1.));
	EMISSION=ALBEDO*.20;
	NORMAL=normalize(NORMAL+(b-.5)*.22*(1.-dry)*vec3(1.,1.,0.));
	ROUGHNESS=mix(.10,.62,dry);
	SPECULAR=.7;
	ALPHA=a*.94;
}
