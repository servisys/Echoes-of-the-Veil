shader_type spatial;
render_mode cull_disabled;
void vertex(){
	float hem=smoothstep(.45,1.1,1.58-VERTEX.y);
	float flutter=sin(TIME*2.7+VERTEX.x*6.+VERTEX.y*3.);
	VERTEX.z+=hem*(.062+.065*flutter);
	VERTEX.x+=hem*.028*sin(TIME*2.2+VERTEX.y*2.);
}
void fragment(){
	vec2 panel=vec2(abs(UV.x),UV.y);
	float edge=abs(panel.x-.74);
	float stitch=abs(fract(panel.y*10.)-.5)*.10+edge;
	float hem=abs(panel.y-.807+.052*abs(fract(UV.x*3.)-.5));
	float ring=abs(length(vec2(UV.x*1.32,(UV.y-.405)*3.94))-.725);
	float trim=min(min(hem*3.,ring),min(edge,abs(stitch-.113)));
	float thread=1.-smoothstep(.013,.041,trim);
	thread*=1.-smoothstep(.81,.85,panel.y);
	vec3 gold=mix(vec3(.64,.36,.13),vec3(1.,.86,.42),.5+.5*sin(UV.x*14.+UV.y*1.6));
	ALBEDO=mix(COLOR.rgb,gold,thread*.92);
	ROUGHNESS=.93;
}
