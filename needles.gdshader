shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
#include "res://echo_light.gdshaderinc"
uniform sampler2D bough : filter_linear_mipmap;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 player_chest;
// Birches: white bark, and no rime on their gold.
uniform float pale = 0.;
// Snow lying on the boughs.
uniform float snow = 0.;
varying vec3 branch_position;
varying float living;
void vertex(){
	vec2 base=MODEL_MATRIX[3].xz;
	living=COLOR.a;
	float gust=sin(dot(base,vec2(.73,.41))+TIME*1.6);
	float flutter=sin(dot(VERTEX.xz,vec2(1.9,2.3))+TIME*2.7);
	VERTEX.xz+=vec2(.065,.027)*gust*UV.x*UV.x*living;
	VERTEX.y+=.03*flutter*UV.x*UV.x*living;
	branch_position=VERTEX;
	COLOR.rgb*=mix(vec3(.8,.92,1.),vec3(1.12,1.04,.8),.5+.5*sin(dot(base,vec2(.48,.91))));
}
void fragment(){
	// Only thin needles between the eye and the player. Keep the distant canopy.
	vec3 ray=player_chest-CAMERA_POSITION_WORLD;
	vec3 offset=branch_position-CAMERA_POSITION_WORLD;
	float t=clamp(dot(offset,ray)/max(dot(ray,ray),.001),0.,1.);
	float radius=mix(.36,1.04,t);
	float cover=1.-smoothstep(.48*radius,radius,length(offset-ray*t));
	// In a wood the camera stands inside a tree: what touches the lens gives way.
	cover=max(cover,1.-smoothstep(mix(2.,3.6,living),mix(4.6,6.6,living),length(offset)));
	float dither=fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.00584))));
	if(living>.5){
		vec4 leaf=texture(bough,UV);
		// Smaller mip levels lose coverage, so ask less of them.
		float far=smoothstep(8.,45.,-VERTEX.z);
		ALPHA=step(mix(.42,.2,far),leaf.a)*step(cover,dither);
		// A cold rime on whatever faces the sky.
		float rime=smoothstep(.55,.95,leaf.r)*.55;
		ALBEDO=mix(COLOR.rgb*(.35+1.35*leaf.r),vec3(.42,.49,.54),rime*(1.-pale));
		ALBEDO=mix(ALBEDO,vec3(.70,.78,.88)*(.45+.65*leaf.r),snow*smoothstep(.28,.62,leaf.r));
		NORMAL=normalize(FRONT_FACING?NORMAL:-NORMAL);
		BACKLIGHT=COLOR.rgb*.35;
		ROUGHNESS=.9;
	}else{
		float ridge=texture(grain,vec2(UV.x*3.,branch_position.y*.12)).r;
		float fine=texture(grain,vec2(UV.x*9.,branch_position.y*.7)).r;
		ALPHA=step(cover,dither);
		ALBEDO=mix(vec3(.035,.026,.022),vec3(.20,.155,.125),smoothstep(.3,.72,ridge*.6+fine*.4));
		ALBEDO=mix(ALBEDO,vec3(.085,.10,.05),smoothstep(.55,.7,texture(grain,branch_position.xz*.3+branch_position.y*.1).r)*smoothstep(2.6,.2,branch_position.y)*.7*(1.-pale));
		ALBEDO=mix(ALBEDO,mix(vec3(.55,.50,.47),vec3(.07,.055,.05),smoothstep(.60,.70,texture(grain,vec2(UV.x*1.3,branch_position.y*.55)).r)),pale);
		ROUGHNESS=.96;
	}
	ALPHA_SCISSOR_THRESHOLD=.5;
	EMISSION+=ALBEDO*echo_light(branch_position);
}
