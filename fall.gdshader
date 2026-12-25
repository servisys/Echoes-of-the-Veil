shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Water that drops from a ledge. UV.y runs down the stream in metres, UV.x
// across it; the red of the corners is 1 where it falls freely.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
void fragment(){
	float drop=COLOR.r;
	float pace=mix(1.1,6.5,drop);
	float run=UV.y*mix(.12,.028,drop)-TIME*pace*mix(.12,.028,drop);
	float a=texture(grain,vec2(UV.x*mix(.31,1.1,drop),run)).r;
	float b=texture(grain,vec2(UV.x*mix(.83,2.7,drop)+.3,run*2.3)).r;
	float foam=smoothstep(mix(.62,.30,drop),mix(.8,.62,drop),a*.6+b*.42);
	float edge=abs(UV.x-.5)*2.;
	if(edge+.55*(a-.4)>.98) discard;
	ALBEDO=mix(mix(vec3(.075,.13,.165),vec3(.035,.10,.115),drop),vec3(.62,.70,.74),foam);
	EMISSION=vec3(.16,.20,.23)*foam*drop;
	ROUGHNESS=mix(.55,.8,foam);
	SPECULAR=.25;
	if(!FRONT_FACING) NORMAL=-NORMAL;
}
