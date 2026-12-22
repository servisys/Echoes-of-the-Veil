shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
varying float detail;
uniform vec3 player_chest;
varying vec3 branch_position;
void vertex(){
	vec2 base=MODEL_MATRIX[3].xz;
	float gust=sin(dot(base,vec2(.73,.41))+TIME*1.6);
	VERTEX.xz+=vec2(.065,.027)*gust*UV.x*UV.x;
	branch_position=VERTEX;
	detail=1.-smoothstep(14.,29.,distance(CAMERA_POSITION_WORLD,VERTEX));
	COLOR.rgb*=mix(vec3(.82,.94,1.),vec3(1.13,1.05,.72),.5+.5*sin(dot(base,vec2(.48,.91))));
}
void fragment(){
	// Each row of needles branches outward from the central rib.
	float branch=(UV.x-.29*UV.y)*8.;
	float fork=abs(fract(branch)-.5);
	float fringe=abs(fract(branch*4.+UV.y*1.8)-.5);
	float tip=.97-detail*(fork*.79+fringe*.27);
	// Only thin needles between the eye and the player. Keep the distant canopy.
	vec3 ray=player_chest-CAMERA_POSITION_WORLD;
	vec3 offset=branch_position-CAMERA_POSITION_WORLD;
	float t=clamp(dot(offset,ray)/max(dot(ray,ray),.001),0.,1.);
	float radius=mix(.36,1.04,t);
	float cover=1.-smoothstep(.48*radius,radius,length(offset-ray*t));
	float dither=fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.00584))));
	ALPHA=step(UV.y,tip)*step(cover,dither);
	ALPHA_SCISSOR_THRESHOLD=.5;
	float ridges=1.-smoothstep(.0,.45,fork);
	ALBEDO=mix(COLOR.rgb,vec3(COLOR.g)*vec3(.56,.65,.66),.7)*(.65+.38*ridges+.23*fringe);
	ROUGHNESS=.93;
}
