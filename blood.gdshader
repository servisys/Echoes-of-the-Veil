shader_type spatial;
render_mode depth_draw_never;
// Blood over a body: up to four cuts that open, soak the cloth around them and
// run downward. Cuts are in the space of the drawn mesh and follow the bones.
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
uniform vec4 at[4];
uniform vec4 along[4];
// xyz points to the ground in the same space.
uniform vec3 down = vec3(0.,-1.,0.);
uniform float soak;
uniform float scale = 1.;
uniform vec4 flare : source_color = vec4(0.);
varying vec3 spot;
void vertex(){ spot=VERTEX; }
void fragment(){
	vec3 n=texture(grain,UV*vec2(5.)).rgb;
	vec3 fine=texture(grain,UV*vec2(17.)).rgb;
	float wet=0.,open=0.;
	for(int i=0;i<4;i++){
		float age=at[i].w;
		if(age<=0.) continue;
		vec3 v=(spot-at[i].xyz)*scale;
		vec3 dir=along[i].xyz;
		float size=along[i].w;
		float t=clamp(dot(v,dir),-size,size);
		vec3 rest=v-dir*t;
		float fall=dot(rest,down);
		// What is below the cut is reached by the runs, more and more of it.
		float run=min(.55,.10+.26*sqrt(age))*(.35+.95*n.b);
		vec3 side=rest-down*fall;
		float lower=fall>0. ? fall/max(.001,run)*.13 : -fall;
		float d=length(vec2(length(side),lower));
		float reach=(.085+.06*min(1.,age))*(.45+1.1*n.r);
		wet=max(wet,1.-smoothstep(reach*.72,reach,d));
		float gash=(.017+.010*n.r)*sqrt(max(0.,1.-t*t/(size*size)));
		open=max(open,1.-smoothstep(gash*.6,gash,length(rest)));
	}
	wet=max(wet,smoothstep(.98-soak*.72,1.04-soak*.72,n.r*.55+fine.b*.25+n.b*.2)*step(.01,soak));
	vec3 red=mix(vec3(.30,.004,.006),vec3(.11,.0,.003),clamp(n.b*1.3-.2,0.,1.));
	red=mix(red,mix(vec3(.05,.0,.0),vec3(.42,.05,.04),fine.r),open);
	ALBEDO=mix(red,flare.rgb,flare.a);
	EMISSION=red*.16*wet+flare.rgb*flare.a*.7;
	ROUGHNESS=mix(.22,.5,n.b);
	SPECULAR=.6;
	ALPHA=max(max(wet*.93,open),flare.a);
	if(ALPHA<.02) discard;
}
