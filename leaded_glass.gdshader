shader_type spatial;
render_mode unshaded;
varying vec3 world;
varying flat float pane;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	pane=length(MODEL_MATRIX[1].xyz);
}
void fragment(){
	vec3 glass=COLOR.rgb;
	if(pane>1. && pane<1.3 && glass.r>glass.b){
		// Dark lead cames and amber light behind imperfect glass.
		vec2 uv=vec2(world.x+world.z,world.y);
		vec2 lead=abs(fract(vec2(uv.x*3.4+uv.y*2.,uv.x*3.4-uv.y*2.))-.5);
		float lattice=smoothstep(.011,.078,min(lead.x,lead.y));
		float warmth=.54+.42*(1.-smoothstep(1.05,2.4,world.y));
		glass=mix(vec3(.20,.112,.08),vec3(1.,.61,.26)*warmth,lattice);
	}
	ALBEDO=glass;
}
