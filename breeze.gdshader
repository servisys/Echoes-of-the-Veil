shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
uniform vec4 collector_zone;
uniform vec4 vesper_zone;
uniform vec4 pine_zone;
uniform vec4 rune_zone;
uniform vec4 bell_zone;
uniform float ash;

float flatten(vec2 pos,vec4 zone){
	if(zone.z<=0.){return 0.;}
	float d=distance(pos,zone.xy);
	return 1.-smoothstep(.42,.85,max(d-zone.z,zone.w-d));
}
void vertex(){
	vec2 tuft=MODEL_MATRIX[3].xz;
	float gust=sin(dot(tuft,vec2(.73,.41))+TIME*1.6);
	float rustle=sin(dot(tuft,vec2(1.7,-.83))+TIME*3.2);
	float height=max(0.,VERTEX.y-MODEL_MATRIX[3].y);
	float clear=max(flatten(tuft,pine_zone),max(flatten(tuft,rune_zone),flatten(tuft,bell_zone)));
	clear=max(clear,flatten(tuft,vesper_zone));
	clear=max(clear,flatten(tuft,collector_zone));
	VERTEX.y-=height*max(clear,smoothstep(14.,21.,distance(CAMERA_POSITION_WORLD.xz,tuft)));
	VERTEX.xz+=height*height*vec2(.25*gust+.12*rustle,.13*gust);
	COLOR.rgb*=mix(vec3(.64,.79,.77),vec3(1.07,1.,.71),.5+.5*sin(tuft.x*.6+tuft.y*.89));
}
void fragment(){
	// The engine turns the normal of a face seen from behind: half the blades
	// looked at the ground and stayed black. All of them look up, like the soil.
	if(!FRONT_FACING) NORMAL=-NORMAL;
	float luma=dot(COLOR.rgb,vec3(.26,.65,.09));
	// Darker at the foot, paler at the tip than the soil: a blade stands out.
	ALBEDO=mix(COLOR.rgb,luma*vec3(.83,.755,.54),.62)*mix(.62,1.12,smoothstep(.12,.45,luma))*mix(1.,.62,smoothstep(.45,.8,luma));
	ALBEDO=mix(ALBEDO,vec3(.20,.165,.135)*(.35+1.5*luma),ash);
	ROUGHNESS=1.;
}
