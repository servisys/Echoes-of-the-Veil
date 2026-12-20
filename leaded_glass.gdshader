shader_type spatial;
render_mode unshaded;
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
	if(abs(pane-2.72)<.01 && glass.g>glass.r){
		vec2 p=local;
		float r=length(p);
		float angle=atan(p.y,p.x+.00001);
		float petal=abs(sin(6.*angle))*r;
		float lead=min(min(abs(r-.29),abs(r-.82)),min(petal,abs(r-.54-.19*cos(angle*12.))));
		glass=mix(vec3(.12,.08,.08),mix(vec3(.13,.5,.56),vec3(.39,.93,.85),petal),smoothstep(.017,.046,lead));
		if(r<.23 || (r>.88 && r<.93)) glass=vec3(1.,.66,.25);
		if(r>.96) discard;
	}else if(abs(pane-4.23)<.01 && glass.g>glass.r){
		vec2 p=local;
		float lead=abs(fract(p.y*4.+abs(p.x)*.5)-.5);
		glass=mix(vec3(.09,.07,.07),vec3(.21,.76,.72),smoothstep(.015,.09,lead)*smoothstep(.03,.14,abs(p.x)));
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
		glass=mix(vec3(.20,.112,.08),vec3(1.,.61,.26)*warmth,lattice);
	}
	ALBEDO=glass;
}
