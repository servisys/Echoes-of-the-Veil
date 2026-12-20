shader_type spatial;
render_mode cull_disabled;
uniform float charge;
void fragment(){
	vec2 p=UV;
	float shaft=p.y-.4+.16*sin(p.x*3.1);
	float bar=abs(fract(p.x*7.-abs(shaft)*.83)-.5);
	float vein=1.-smoothstep(.008,.023,min(abs(shaft),bar*.2));
	float fleck=sin(317.*p.x+sin(54.*p.y))*sin(103.*p.y);
	float d=length((p-vec2(.73,.59))*vec2(1.45,1.));
	float edge=1.-smoothstep(.028,.075,min(p.y,1.-p.y));
	float ring=1.-smoothstep(.011,.026,abs(d-.145));
	vec3 hue=mix(vec3(.095,.052,.145),vec3(.11,.46,.51),p.x+.12*fleck);
	hue=mix(hue,vec3(.042,.023,.085),max(vein,.94*(1.-smoothstep(.12,.14,d))));
	ALBEDO=mix(hue,vec3(.76,.55,.3),max(edge,ring));
	EMISSION=vec3(.17,.91,.85)*(.14+.24*charge)*p.x*(1.-vein)+vec3(.45,1.,.86)*(ring+edge*.29+1.-smoothstep(.036,.054,d))*(.48+charge);
	ROUGHNESS=.57;
}
