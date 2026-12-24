shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec3 tint : source_color;
uniform float age;
uniform float turn;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	vec2 p=(UV-.5)*2.;
	p=mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn)))*p;
	float r=length(p);
	float reach=mix(.5,1.,sqrt(age));
	float ray=.012/(abs(p.x)+.012)*smoothstep(reach,.0,abs(p.y))+.012/(abs(p.y)+.012)*smoothstep(reach*.7,.0,abs(p.x));
	vec2 q=mat2(vec2(.7071),vec2(-.7071,.7071))*p;
	ray+=.4*(.01/(abs(q.x)+.01)*smoothstep(reach*.5,.0,abs(q.y))+.01/(abs(q.y)+.01)*smoothstep(reach*.5,.0,abs(q.x)));
	float core=exp(-r*r*38.);
	float power=(ray+core*1.4)*(1.-age)*smoothstep(1.,.6,r);
	ALBEDO=mix(tint,vec3(1.),clamp(core+ray*.4,0.,1.))*power;
	ALPHA=clamp(power,0.,1.);
}
