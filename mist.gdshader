shader_type spatial;
render_mode cull_disabled,depth_draw_never,shadows_disabled,unshaded;
// A puff of fine blood that hangs for a moment where the blow landed.
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
uniform float age;
uniform float seed;
void vertex(){
	float s=mix(.35,1.25,1.-pow(1.-age,3.));
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*s,INV_VIEW_MATRIX[1]*s,INV_VIEW_MATRIX[2]*s,MODEL_MATRIX[3]);
}
void fragment(){
	float d=length(UV*2.-1.);
	float n=texture(grain,UV*.55+vec2(seed,seed*2.3-age*.08)).r*.65+texture(grain,UV*1.3+seed).b*.35;
	float a=smoothstep(1.,.15,d)*smoothstep(.12+.35*age,.80,n+.25*(1.-d))*(1.-age);
	ALBEDO=mix(vec3(.36,.008,.014),vec3(.15,.003,.006),n);
	ALPHA=clamp(a*1.05,0.,.82);
}
