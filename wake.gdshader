shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
uniform float age;
uniform bool dash;

void fragment(){
	vec2 p = 2.*(UV-.5);
	float d = length(p);
	float angle = atan(p.y,p.x+.0001);
	float chop = sin(angle*6.+age*4.)*.009+sin(angle*13.-age*3.)*.006;
	float offset = d-(.09+.83*age)+chop;
	float edge = max(.012,fwidth(offset));
	float crest = 1.-smoothstep(.009,.028+edge,abs(offset));
	float trailing = 1.-smoothstep(.0,.034+edge,abs(offset+.095));
	float spray = smoothstep(.3,.9,sin(angle*27.+d*12.));
	ALBEDO = dash ? vec3(1.,.69,.28) : vec3(.35,.91,1.);
	ALPHA = (crest+trailing*(.23+.46*spray))*(1.-age)*.88;
}
