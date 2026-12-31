shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
// Grass of the open lands. One carpet follows the eye: every tuft stands still
// on the ground and reappears on the other side when it is left behind.
uniform sampler2D chart : filter_linear, repeat_disable;
uniform float side = 48.;
// The finer carpet covers the middle, so the coarse one leaves it free.
uniform float inner = 0.;
uniform float outer = 21.;
// The eastern shore has a chart of its own, and gold in its grass: alba_scena.gd.
uniform vec2 origin = vec2(614.,162.);
uniform vec2 cells = vec2(475.,181.);
uniform float dawn = 0.;
uniform vec3 tone = vec3(1.75,1.28,.62);
void vertex(){
	vec2 seat=MODEL_MATRIX[3].xz;
	vec2 eye=CAMERA_POSITION_WORLD.xz;
	vec2 home=eye+mod(seat-eye+side*.5,side)-side*.5;
	vec4 land=textureLod(chart,((home+origin)/2.+.5)/cells,0.);
	float pick=fract(sin(dot(seat,vec2(12.98,78.23)))*437.58);
	float gap=max(abs(home.x-eye.x),abs(home.y-eye.y));
	float grows=step(14.6,abs(home.x))*step(home.x,333.)*step(-612.,home.x)*step(-155.,home.y)*step(home.y,117.5);
	vec2 room=(cells-1.)*2.;
	vec2 inside=step(vec2(4.),home+origin)*step(home+origin,room-4.);
	grows=step(pick,land.b)*mix(grows,inside.x*inside.y,dawn);
	grows*=step(inner,gap)*(1.-smoothstep(outer*.72,outer,distance(eye,home)));
	vec3 stem=VERTEX-vec3(seat.x,0.,seat.y);
	// Kind: 0 meadow, up to 1 ripe wheat or reeds.
	float tall=land.a*step(fract(pick*7.3),.85);
	stem*=mix(vec3(1.),vec3(.8,2.7,.8),tall);
	stem*=grows*mix(1.,.55,smoothstep(.2,.6,land.g));
	float gust=sin(dot(home,vec2(.73,.41))+TIME*1.6);
	float rustle=sin(dot(home,vec2(1.7,-.83))+TIME*3.2);
	float bend=min(stem.y*stem.y,.5)*(1.-.85*dawn);
	VERTEX=vec3(home.x,land.r-.03,home.y)+stem;
	VERTEX.xz+=bend*vec2(.25*gust+.12*rustle,.13*gust);
	if(grows<.01) VERTEX=vec3(home.x,-30.,home.y);
	COLOR.rgb*=mix(vec3(.64,.79,.77),vec3(1.07,1.,.71),.5+.5*sin(home.x*.6+home.y*.89));
	vec3 ripe=home.y>31. ? vec3(.62,.60,.40) : vec3(1.55,1.18,.58);
	COLOR.rgb*=mix(vec3(1.),tone,dawn*(.55+.45*sin(home.x*.05)*sin(home.y*.043)));
	COLOR.rgb*=mix(vec3(1.),ripe,tall);
	// Straw without colour in the ash lands.
	COLOR.rgb=mix(COLOR.rgb,vec3(dot(COLOR.rgb,vec3(.3,.6,.1)))*vec3(1.12,1.,.9),smoothstep(-44.,-52.,home.y)*.85*(1.-dawn));
}
void fragment(){
	// The engine turns the normal of a face seen from behind: half the blades
	// looked at the ground and stayed black. All of them look up, like the soil.
	if(!FRONT_FACING) NORMAL=-NORMAL;
	float luma=dot(COLOR.rgb,vec3(.26,.65,.09));
	// Darker at the foot, paler at the tip than the soil: a blade stands out.
	ALBEDO=mix(COLOR.rgb,luma*vec3(.83,.755,.54),.62)*mix(.62,1.12,smoothstep(.12,.45,luma))*mix(1.,.62,smoothstep(.45,.8,luma));
	ROUGHNESS=1.;
}
