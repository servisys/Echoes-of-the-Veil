shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
// One flying spark: a thin streak along its own flight, white at the head.
varying vec3 tint;
void vertex(){
	vec3 at=MODEL_MATRIX[3].xyz;
	float tall=length(MODEL_MATRIX[1].xyz);
	vec3 along=MODEL_MATRIX[1].xyz/max(tall,.0001);
	vec3 side=normalize(cross(along,CAMERA_POSITION_WORLD-at)+vec3(1e-5,0.,0.));
	vec3 p=at+side*VERTEX.x*tall+along*VERTEX.y*tall;
	POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
	tint=COLOR.rgb;
}
void fragment(){
	vec2 p=vec2(UV.x*2.-1.,1.-UV.y);
	float body=exp(-p.x*p.x*9.)*smoothstep(0.,.75,p.y)*smoothstep(1.,.86,p.y);
	ALBEDO=mix(tint,vec3(1.),smoothstep(.55,1.,body)*.8);
	ALPHA=clamp(body*1.25,0.,1.);
}
