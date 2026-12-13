shader_type spatial;
render_mode cull_disabled;
void vertex(){
	float hem=smoothstep(.45,1.1,1.58-VERTEX.y);
	float flutter=sin(TIME*2.7+VERTEX.x*6.+VERTEX.y*3.);
	VERTEX.z+=hem*(.062+.065*flutter);
	VERTEX.x+=hem*.028*sin(TIME*2.2+VERTEX.y*2.);
}
void fragment(){
	ALBEDO=COLOR.rgb;
	ROUGHNESS=.93;
}
