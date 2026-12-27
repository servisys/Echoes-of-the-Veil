shader_type spatial;
render_mode diffuse_lambert,shadows_disabled;
// The bed of a fire: cracked black lumps, red light breathing between them.
uniform vec3 glow : source_color = vec3(1.,.27,.04);
varying vec3 at;
void vertex(){ at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
vec2 hash(vec2 p){ return fract(sin(vec2(dot(p,vec2(127.1,311.7)),dot(p,vec2(269.5,183.3))))*43758.545); }
void fragment(){
	vec2 p=at.xz*11.,cell=floor(p),f=fract(p);
	float a=9.,b=9.;
	float id=0.;
	for(int y=-1;y<=1;y++) for(int x=-1;x<=1;x++){
		vec2 o=vec2(float(x),float(y)),r=o+hash(cell+o)-f;
		float d=dot(r,r);
		if(d<a){ b=a; a=d; id=hash(cell+o).x; } else if(d<b) b=d;
	}
	float gap=smoothstep(.34,.03,sqrt(b)-sqrt(a));
	float r=length(UV-.5)*2.;
	float live=.55+.45*sin(TIME*1.3+id*20.)*sin(TIME*.7+at.x*3.);
	float middle=smoothstep(1.05,.25,r);
	ALBEDO=vec3(.022,.018,.017)*(.6+.8*id);
	ROUGHNESS=.95;
	EMISSION=glow*(gap*1.7+.32*id*live)*(.25+.95*middle)*(.75+.35*live)+vec3(1.,.75,.4)*pow(gap,4.)*middle*.35*glow.r;
	EMISSION*=1.5;
	ALPHA=smoothstep(1.,.93,r+.08*id);
	ALPHA_SCISSOR_THRESHOLD=.5;
}
