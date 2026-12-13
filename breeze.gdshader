shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
void vertex(){
	vec2 tuft=MODEL_MATRIX[3].xz;
	float gust=sin(dot(tuft,vec2(.73,.41))+TIME*1.6);
	float rustle=sin(dot(tuft,vec2(1.7,-.83))+TIME*3.2);
	float height=max(0.,VERTEX.y-MODEL_MATRIX[3].y);
	VERTEX.y-=height*smoothstep(14.,21.,distance(CAMERA_POSITION_WORLD.xz,tuft));
	VERTEX.xz+=height*height*vec2(.25*gust+.12*rustle,.13*gust);
	COLOR.rgb*=mix(vec3(.64,.79,.77),vec3(1.07,1.,.71),.5+.5*sin(tuft.x*.6+tuft.y*.89));
}
void fragment(){
	ALBEDO=COLOR.rgb;
	ROUGHNESS=1.;
}
