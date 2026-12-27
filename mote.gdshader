shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
// A drifting cinder: a small round light that flickers.
varying vec4 tint;
varying flat float own;
void vertex(){
	float size=length(MODEL_MATRIX[0].xyz);
	vec3 at=MODEL_MATRIX[3].xyz;
	POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(at,1.)+vec4(VERTEX.xy*size,0.,0.));
	tint=COLOR;
	own=float(INSTANCE_ID);
}
void fragment(){
	float r=length(UV-.5)*2.;
	float heart=smoothstep(.42,.12,r);
	float halo=max(0.,1.-r);
	ALBEDO=mix(tint.rgb,vec3(1.,.93,.75),heart*.5)*1.6;
	ALPHA=clamp(heart+halo*halo*.45,0.,1.)*tint.a*(.72+.28*sin(TIME*9.+own*2.4));
}
