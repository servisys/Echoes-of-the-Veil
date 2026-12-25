shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,shadows_disabled;
// The outline of a spirit, brighter where the body turns away from the eye.
uniform vec3 tint : source_color = vec3(.37,.77,.81);
void fragment(){
	float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),1.8);
	ALBEDO=mix(tint*.75,tint*.5+vec3(.55),edge);
	ALPHA=.10+.75*edge*(.85+.15*sin(TIME*2.2));
}
