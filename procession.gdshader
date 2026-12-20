shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
void vertex(){
	float t=UV.y;
	float wave=VERTEX.x*13.+TIME*2.+t*3.+MODEL_MATRIX[3].z;
	VERTEX.z+=t*(.13*sin(wave)+.08*cos(4.*t+TIME));
	VERTEX.x+=t*t*.085*sin(1.33*TIME+MODEL_MATRIX[3].x);
	VERTEX.y+=pow(t,6.)*(.54*abs(VERTEX.x)+.05*sin(VERTEX.x*31.));
	NORMAL.x-=.85*t*cos(wave);
}
void fragment(){
	vec2 p=vec2(abs(UV.x-.5),UV.y-.55);
	float fleck=texture(grain,UV*vec2(1.2,3.8)).r;
	if(UV.y>.91 && fleck<.28) discard;
	float band=abs(p.x-.425);
	float crest=abs(p.x+.69*abs(p.y)-.19);
	float crossbar=min(abs(p.x-.012)+max(0.,abs(p.y)-.35),abs(p.y-.04)+max(0.,p.x-.28));
	float moon=abs(length(vec2(p.x,p.y*2.35))-.266);
	float embroidery=1.-smoothstep(.007,.023,min(min(crest,moon),min(crossbar,band)));
	vec3 velvet=mix(vec3(.135,.009,.021),vec3(.55,.05,.058),fleck);
	ALBEDO=mix(velvet,vec3(.91,.64,.26),embroidery);
	EMISSION=ALBEDO*(.075+.16*embroidery);
	ROUGHNESS=.88-embroidery*.39;
	METALLIC=embroidery*.35;
}
