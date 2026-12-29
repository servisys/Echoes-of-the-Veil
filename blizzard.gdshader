shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// A wall of snow that runs in a circle, thick below and torn above.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
void fragment(){
	float run=texture(grain,vec2(UV.x*5.+TIME*.35,UV.y*.35+.12*sin(TIME*.7))).r;
	float fine=texture(grain,vec2(UV.x*14.+TIME*.8,UV.y*.9)).r;
	float thick=smoothstep(.34,.60,run*.6+fine*.4+.3*UV.y);
	ALBEDO=mix(vec3(.62,.72,.88),vec3(1.),fine);
	ALPHA=thick*smoothstep(0.,.3,UV.y)*.88;
}
