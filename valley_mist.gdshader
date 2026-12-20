shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying float seed;
varying float fade;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	seed=fract(p.z*.237+p.x*.471);
	vec4 view=VIEW_MATRIX*vec4(p,1.);
	fade=smoothstep(6.,14.,-view.z)*(1.-smoothstep(22.,36.,-view.z));
	view.xy+=VERTEX.xy;
	POSITION=PROJECTION_MATRIX*view;
}
void fragment(){
	vec2 uv=UV+vec2(seed+TIME*.008,seed);
	float billow=texture(grain,uv*vec2(.65,.22)).r;
	float wisps=texture(grain,uv*vec2(1.8,.47)+vec2(.0,TIME*.013)).r;
	float soft=1.-smoothstep(.06,.49,length(UV-.5));
	ALBEDO=vec3(.46,.51,.6);
	ALPHA=.39*soft*fade*smoothstep(.22,.74,billow*.65+wisps*.35);
}
