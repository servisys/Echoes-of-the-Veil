shader_type spatial;
render_mode unshaded,blend_premul_alpha,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
// Living fire on one upright card: tongues torn by rising noise, a hot heart
// over the wood, smoke-dark tips and a few sparks that climb out of it.
uniform vec3 core : source_color = vec3(1.,.93,.66);
uniform vec3 body : source_color = vec3(1.,.47,.08);
uniform vec3 edge : source_color = vec3(.72,.09,.015);
uniform float sparks = 1.;
varying flat float seed;
void vertex(){
	vec3 at=MODEL_MATRIX[3].xyz;
	seed=fract(at.x*.731+at.z*.417+at.y*.13)*17.;
	vec3 side=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z)+vec3(1e-5,0.,0.));
	// Seen from above the card leans back a little and keeps its height.
	vec3 up=normalize(vec3(0.,1.,0.)+.35*vec3(INV_VIEW_MATRIX[1].x,0.,INV_VIEW_MATRIX[1].z));
	float wide=length(MODEL_MATRIX[0].xyz),tall=length(MODEL_MATRIX[1].xyz);
	vec3 p=at+side*VERTEX.x*wide+up*(VERTEX.y+.5)*tall;
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
float hash(vec2 p){ return fract(sin(dot(p,vec2(12.989,78.233)))*43758.545); }
float noise(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
void fragment(){
	float h=1.-UV.y;
	vec2 p=vec2(UV.x*2.-1.,h);
	float t=TIME+seed*3.;
	// The card is taller than the fire, sparks need the room above.
	float y=h/.74;
	float drift=(noise(vec2(p.x*1.4+seed,h*2.2-t*1.5))-.5);
	float x=p.x+drift*(.15+.75*y)*min(1.,y*2.);
	float coarse=noise(vec2(x*2.6+seed,y*2.5-t*2.3));
	float fine=noise(vec2(x*6.5-seed,y*5.2-t*3.7));
	float n=coarse*.68+fine*.32;
	// Wide bed, narrow and broken above.
	float wide=.70*pow(max(0.,1.-y*.92),.62)*smoothstep(-.12,.16,y)+.02;
	float dome=1.-abs(x)/wide;
	float v=dome*1.05+(n-.56)*(.55+1.75*y)-y*.40+.14;
	v*=smoothstep(0.,.05,h)*smoothstep(1.25,.8,y);
	float a=smoothstep(.02,.26,v);
	float heat=clamp(v*1.35+.18*(1.-y)-.12,0.,1.);
	vec3 c=mix(edge,body,smoothstep(.04,.40,heat));
	c=mix(c,core,smoothstep(.46,.98,heat));
	// Deep folds stay red, so the fire is not one bright shape.
	c*=.72+.5*n;
	vec3 light=c*a;
	float cover=a*mix(.38,.8,smoothstep(.1,.7,heat));
	// Warm air around the bed.
	light+=body*.17*exp(-dot(vec2(p.x*1.25,(h-.2)*1.7),vec2(p.x*1.25,(h-.2)*1.7))*4.6)*smoothstep(1.,.72,abs(p.x))*smoothstep(0.,.12,h);
	if(sparks>0.){
		for(int i=0;i<4;i++){
			float k=float(i)*7.3+seed;
			float life=t*(.42+.13*fract(k*.37))+k;
			float age=fract(life);
			float turn=hash(vec2(floor(life),k));
			vec2 q=vec2((turn-.5)*.7+.20*sin(age*7.+k)*age,.18+age*.82);
			vec2 d=(p-q)*vec2(1.,1.35);
			float ember=smoothstep(.030,.004,length(d))*(1.-age)*smoothstep(0.,.1,age);
			light+=mix(body,core,.45)*ember*1.6*sparks;
		}
	}
	ALBEDO=light*1.55;
	ALPHA=cover;
}
