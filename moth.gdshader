shader_type spatial;
render_mode cull_disabled;
// Wing of the blind cantor: dusty scales, fine veins from the root, one eye
// that sees nothing, and a hem worn to rags.
uniform float charge;
uniform float hind = 0.;
float hash(vec2 p){
	p=fract(p*vec2(.1031,.1030));
	p+=dot(p,p.yx+33.33);
	return fract((p.x+p.y)*p.x);
}
float cloud(vec2 p){
	vec2 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void fragment(){
	vec2 p=UV;
	float dust=cloud(p*vec2(90.,60.))*.5+cloud(p*vec2(240.,170.))*.5;
	float blot=cloud(p*vec2(7.,5.)+hind*9.);
	// Rags: the hem is eaten away and a few holes open before it.
	float hem=min(p.y,1.-p.y)+.30*smoothstep(.2,0.,p.x);
	float worn=cloud(p*vec2(17.,9.)+3.);
	float hole=cloud(p*vec2(11.,8.)+21.+hind*5.);
	if(p.y>.5&&1.-p.y<.10*worn*worn||p.x>.45&&hole>.86) discard;
	// Veins open like a fan and bend with the wing.
	float fan=(p.y-.42+.10*p.x*p.x)/(.10+.62*p.x);
	float line=abs(fract(fan*4.2+.5)-.5)/4.2*(.10+.62*p.x);
	float vein=1.-smoothstep(.003,.010,line);
	float cross_=1.-smoothstep(.0,.05,abs(fract(p.x*9.+floor(fan*4.2+.5)*.37)-.5));
	vein=max(vein,cross_*.35*step(.3,p.x));
	vec3 hue=mix(vec3(.17,.12,.12),vec3(.34,.26,.21),dust*.7+blot*.4);
	// Fur at the root, two wavy bands, a pale margin.
	hue=mix(vec3(.11,.075,.085),hue,smoothstep(.04,.34,p.x+.1*blot));
	float wave=p.x+.045*sin(p.y*19.+blot*4.)+.03*blot;
	float band=smoothstep(.33,.35,wave)*(1.-smoothstep(.36,.40,wave));
	float rim_=smoothstep(.86,.90,wave);
	hue=mix(hue,vec3(.52,.42,.32),band*.75);
	hue=mix(hue,vec3(.075,.05,.06),smoothstep(.40,.44,wave)*(1.-smoothstep(.44,.54,wave))*.7);
	hue=mix(hue,vec3(.45,.37,.30)*(.7+.5*dust),rim_*.7);
	// The eye on the wing.
	float d=length((p-vec2(.66,.52))*vec2(1.35,.95))+.012*blot;
	float disc=1.-smoothstep(.150,.165,d);
	hue=mix(hue,vec3(.035,.025,.035),disc);
	hue=mix(hue,vec3(.60,.42,.20),smoothstep(.095,.105,d)*(1.-smoothstep(.125,.135,d)));
	float moon=(1.-smoothstep(.080,.090,d))*smoothstep(.050,.075,length((p-vec2(.685,.50))*vec2(1.35,.95)));
	float pupil=1.-smoothstep(.018,.03,d);
	hue=mix(hue,vec3(.16,.62,.60),moon);
	hue*=mix(1.,.45,vein*.8);
	ALBEDO=hue*(.75+.5*dust);
	ROUGHNESS=.92;
	SPECULAR=.15;
	// The song shines through the veins and the eyes.
	vec3 light=vec3(.20,.95,.86);
	EMISSION=hue*.30+light*(moon*(.35+.8*charge)+pupil*(.4+charge)+vein*(.03+.75*charge)*smoothstep(.05,.3,p.x)*smoothstep(-.05,.1,hem));
}
