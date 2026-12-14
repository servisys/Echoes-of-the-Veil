shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;
void vertex(){
	vec4 center=VIEW_MATRIX*vec4(MODEL_MATRIX[3].xyz,1.);
	center.z+=.26;
	center.xy+=VERTEX.xy;
	POSITION=PROJECTION_MATRIX*center;
}
void fragment(){
	float r=length(UV-.5)*2.;
	float heat=max(0.,1.-r);
	ALBEDO=vec3(1.,.51,.115);
	ALPHA=heat*heat*(.54+.03*sin(TIME*9.+MODEL_MATRIX[3].z));
}
