shader_type spatial;
// The ball of an eye: UV runs from the pupil outwards, the vertex colour is
// the shade of the lids. iris: its colour. glow: how much it shines by itself.
uniform vec3 iris = vec3(.4,.3,.2);
uniform float glow = 0.;
// The pupil of a cat, narrow and tall.
uniform float slit = 0.;

float grain(float a,float n){ return fract(sin(floor(a*n)*91.7)*4375.5); }
void fragment(){
	vec2 at=UV-.5;
	float r=length(at)*2.;
	float turn=atan(at.y,at.x)/TAU+.5;
	// How far one step on the screen goes, so that edges stay soft from afar.
	float soft=max(fwidth(r),.012);
	float ring=smoothstep(.345+soft,.345-soft,r);
	float wide=length(at*mix(vec2(1.),vec2(3.2,.72),slit))*2.;
	float hole=smoothstep(.125+soft,.125-soft,wide);
	float ray=mix(grain(turn,90.),grain(turn+.013,37.),.5);
	vec3 white=mix(vec3(.80,.77,.72),vec3(.62,.36,.32),smoothstep(.5,1.,r)*.55);
	vec3 hue=iris*(.55+.75*ray*smoothstep(.12,.36,r))*mix(1.25,.35,smoothstep(.27,.345,r));
	float shade=COLOR.r*COLOR.r;
	vec3 base=mix(white,hue,ring);
	base=mix(base,vec3(.012),hole);
	ALBEDO=base*mix(.12,1.,shade);
	ROUGHNESS=.08;
	SPECULAR=.7;
	EMISSION=base*mix(.12,1.,shade)*(vec3(.13)+iris*glow*ring*(1.-hole)*1.3);
}
