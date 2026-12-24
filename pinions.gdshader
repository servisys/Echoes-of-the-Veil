shader_type spatial;
render_mode cull_disabled;
// 0 folded on the back, 1 spread.
uniform float spread = 1.;
uniform float beat = 0.;

float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){
	vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}

void vertex(){
	float side=VERTEX.x<0.?-1.:1.;
	float away=max(0.,abs(VERTEX.x)-.055);
	// Fold like a fan: the far end turns most, and lags behind the beat.
	float turn=(1.-spread)*1.25+(.2+.26*sin(beat-away*1.1))*smoothstep(0.,.5,away);
	float c=cos(turn),s=sin(turn);
	float x=away,z=VERTEX.z-.13;
	VERTEX.x=side*(.055+x*c-z*s*.35);
	VERTEX.z=.13+z*c+x*s;
	VERTEX.y+=.07*sin(beat-.9-away*1.3)*away-(1.-spread)*away*.35;
	// Loose skin trembles.
	VERTEX.z+=.012*COLOR.b*COLOR.g*sin(TIME*11.+UV.x*9.+UV.y*7.);
	NORMAL.xz=mat2(vec2(c,side*s),vec2(-side*s,c))*NORMAL.xz;
}

void fragment(){
	float bone=step(.5,COLOR.r);
	float t=COLOR.g,middle=COLOR.b;
	// Fine vessels branch out from the wrist.
	float warp=noise(UV*vec2(5.,6.))*.9;
	float vein=1.-smoothstep(0.,.13,abs(fract(UV.x*3.+warp*t)-.5)*(.6+t));
	vein=max(vein*.8,1.-smoothstep(0.,.07,abs(fract(UV.x*7.+UV.y*3.+warp*2.)-.5)));
	float grain=noise(UV*vec2(38.,46.));
	vec3 hide=mix(vec3(.105,.018,.024),vec3(.25,.03,.036),middle*(1.-.45*t));
	hide*=.72+.5*grain;
	hide=mix(hide,vec3(.05,.006,.014),vein*.6);
	hide*=mix(1.,.38,smoothstep(.86,1.,t));
	vec3 horn=mix(vec3(.1,.055,.05),vec3(.27,.2,.165),t)*(.75+.4*grain);
	ALBEDO=mix(hide,horn,bone);
	ROUGHNESS=mix(.62,.42,bone);
	SPECULAR=.4;
	// Light from behind glows through the thin skin.
	BACKLIGHT=(1.-bone)*vec3(.5,.05,.05)*(.35+.65*middle)*(1.-.5*vein);
	float rim=pow(1.-abs(dot(NORMAL,VIEW)),3.);
	EMISSION=(1.-bone)*vec3(.2,.012,.02)*(.13+.3*rim)*middle*(1.-.7*vein);
}
