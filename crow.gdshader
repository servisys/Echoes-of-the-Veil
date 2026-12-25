shader_type spatial;
render_mode cull_disabled;
// Seconds since the flock was startled, negative while it feeds.
uniform float since = -1.;
void vertex(){
	float late=INSTANCE_CUSTOM.x*.7;
	float air=max(0.,since-late);
	float up=smoothstep(0.,.25,air);
	float beat=sin(TIME*(15.+4.*INSTANCE_CUSTOM.y)+INSTANCE_CUSTOM.x*20.);
	VERTEX.y+=COLOR.r*abs(VERTEX.x)*(mix(-.15,.95*beat,up));
	VERTEX.x*=mix(1.,mix(.35,1.,up),COLOR.r);
	// Pecking.
	VERTEX.y+=(1.-up)*.05*max(0.,sin(TIME*3.+INSTANCE_CUSTOM.x*30.))*step(VERTEX.z,-.2)*-2.;
	VERTEX+=vec3(0.,1.,0.)*(air*2.3+air*air*.25)+vec3(sin(air*1.6+INSTANCE_CUSTOM.y*6.)*air*.5,0.,-air*(4.+2.*INSTANCE_CUSTOM.y));
}
void fragment(){
	ALBEDO=vec3(.018,.018,.024);
	ROUGHNESS=.55;
}
