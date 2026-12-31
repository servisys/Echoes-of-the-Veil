shader_type spatial;
render_mode unshaded;
#include "res://crystal.gdshaderinc"
varying vec3 world;
varying vec2 local;
varying flat float pane;
void vertex(){
	local=VERTEX.xy*2.;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	pane=length(MODEL_MATRIX[1].xyz);
}
void fragment(){
	vec3 glass=COLOR.rgb;
	float glow=1.12;
	if(abs(pane-2.72)<.01 && glass.g>glass.r){
		vec2 p=local;
		float r=length(p);
		float angle=atan(p.y,p.x+.00001);
		float petal=abs(sin(6.*angle))*r;
		float lead=min(min(abs(r-.29),abs(r-.82)),min(petal,abs(r-.54-.19*cos(angle*12.))));
		glow=1.35;
		glass=mix(vec3(.12,.08,.08),mix(vec3(.13,.5,.56),vec3(.39,.93,.85),petal),smoothstep(.017,.046,lead));
		if(r<.23 || (r>.88 && r<.93)) glass=vec3(1.,.66,.25);
		if(r>.96) discard;
	}else if(abs(pane-4.23)<.01 && glass.g>glass.r){
		vec2 p=local;
		float lead=abs(fract(p.y*4.+abs(p.x)*.5)-.5);
		glow=1.5;
		glass=mix(vec3(.09,.07,.07),vec3(.13,.60,.62)*(.62+.3*sin(floor(p.y*4.+abs(p.x)*.5)*5.3+world.x+world.z)+.35*p.y),smoothstep(.015,.09,lead)*smoothstep(.03,.14,abs(p.x)));
		if(abs(p.y)+.22*abs(p.x)>1.) glass=vec3(.08,.063,.071);
	}else if(pane>1. && pane<1.3 && glass.r>glass.b){
		// Dark lead cames and amber light behind imperfect glass.
		vec2 uv=vec2(world.x+world.z,world.y);
		vec2 lead=abs(fract(vec2(uv.x*3.4+uv.y*2.,uv.x*3.4-uv.y*2.))-.5);
		float lattice=smoothstep(.011,.078,min(lead.x,lead.y));
		float seed=dot(floor(world.xz*0.52),vec2(2.14,4.7));
		float flicker=.035*sin(TIME*3.+seed)+.024*sin(TIME*5.7+seed*3.);
		float warmth=.49+.43*(1.-smoothstep(1.05,2.4,world.y))+flicker+.12*cos(seed);
		warmth+=.11*sin(floor(uv.x*3.4+uv.y*2.)*4.+floor(uv.x*3.4-uv.y*2.));
		glow=1.45;
		glass=mix(vec3(.20,.112,.08),vec3(1.,.61,.26)*warmth,lattice);
	}
	else if((abs(pane-.52)<.004 || abs(pane-.342)<.002) && glass.r>glass.b){
		// Street lanterns: a flame behind sooty horn panes.
		float seed=dot(floor(world.xz),vec2(2.14,4.7));
		float height=local.y*.5+.5;
		float flame=exp(-3.2*pow(length(vec2(local.x*.9,(height-.38)*1.5)),2.)*2.);
		flame*=.9+.07*sin(TIME*7.+seed)+.05*sin(TIME*12.3+seed*3.);
		float soot=.75+.25*sin(world.x*31.+world.y*17.)*sin(world.z*29.-world.y*11.);
		glow=1.9;
		// The small ones of the villages are seen from far away.
		if(pane<.4) {flame=mix(flame,1.,.35);glow=2.3;}
		glass=mix(vec3(.42,.13,.03),vec3(1.,.55,.16),smoothstep(.05,.6,flame))*soot+vec3(1.,.72,.36)*pow(flame,3.)*.75;
	}
	else if(abs(pane-4.23)<.01){
		// Lancet with amber lozenges, darker towards the sill.
		vec2 p=local;
		vec2 lead=abs(fract(vec2(p.x*1.5+p.y*4.5,p.x*1.5-p.y*4.5))-.5);
		float seed=sin(floor(p.x*1.5+p.y*4.5)*4.+floor(p.x*1.5-p.y*4.5)*7.);
		glow=1.6;
		glass=mix(vec3(.09,.06,.05),vec3(1.,.55,.2)*(.55+.2*seed+.25*p.y),smoothstep(.02,.1,min(lead.x,lead.y))*smoothstep(1.,.86,abs(p.x)));
		if(abs(p.y)+.22*abs(p.x)>1.) glass=vec3(.08,.063,.071);
	}else{
		glass=crystal(COLOR.rgb,VERTEX,world,(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz);
	}
	// Fire and enchanted glass go beyond white, so that mood.gd lets them spill.
	ALBEDO=glass*glow;
}
