shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
// Grass of the open lands. One carpet follows the eye: every tuft stands still
// on the ground and reappears on the other side when it is left behind.
uniform sampler2D chart : filter_linear, repeat_disable;
uniform float side = 48.;
// The finer carpet covers the middle, so the coarse one leaves it free.
uniform float inner = 0.;
uniform float outer = 21.;
void vertex(){
	vec2 seat=MODEL_MATRIX[3].xz;
	vec2 eye=CAMERA_POSITION_WORLD.xz;
	vec2 home=eye+mod(seat-eye+side*.5,side)-side*.5;
	vec4 land=textureLod(chart,(vec2(home.x+614.,home.y+162.)/2.+.5)/vec2(475.,181.),0.);
	float pick=fract(sin(dot(seat,vec2(12.98,78.23)))*437.58);
	float gap=max(abs(home.x-eye.x),abs(home.y-eye.y));
	float grows=step(pick,land.b)*step(14.6,abs(home.x))*step(home.x,333.)*step(-612.,home.x)*step(-155.,home.y)*step(home.y,117.5);
	grows*=step(inner,gap)*(1.-smoothstep(outer*.72,outer,distance(eye,home)));
	vec3 stem=VERTEX-vec3(seat.x,0.,seat.y);
	// Kind: 0 meadow, up to 1 ripe wheat or reeds.
	float tall=land.a*step(fract(pick*7.3),.85);
	stem*=mix(vec3(1.),vec3(.8,2.7,.8),tall);
	stem*=grows*mix(1.,.55,smoothstep(.2,.6,land.g));
	float gust=sin(dot(home,vec2(.73,.41))+TIME*1.6);
	float rustle=sin(dot(home,vec2(1.7,-.83))+TIME*3.2);
	float bend=min(stem.y*stem.y,.5);
	VERTEX=vec3(home.x,land.r-.03,home.y)+stem;
	VERTEX.xz+=bend*vec2(.25*gust+.12*rustle,.13*gust);
	if(grows<.01) VERTEX=vec3(home.x,-30.,home.y);
	COLOR.rgb*=mix(vec3(.64,.79,.77),vec3(1.07,1.,.71),.5+.5*sin(home.x*.6+home.y*.89));
	vec3 ripe=home.y>31. ? vec3(.62,.60,.40) : vec3(1.55,1.18,.58);
	COLOR.rgb*=mix(vec3(1.),ripe,tall);
	// Straw without colour in the ash lands.
	COLOR.rgb=mix(COLOR.rgb,vec3(dot(COLOR.rgb,vec3(.3,.6,.1)))*vec3(1.12,1.,.9),smoothstep(-44.,-52.,home.y)*.85);
}
void fragment(){
	float luma=dot(COLOR.rgb,vec3(.26,.65,.09));
	ALBEDO=mix(COLOR.rgb,luma*vec3(.83,.755,.54),.62)*.78;
	ROUGHNESS=1.;
}
