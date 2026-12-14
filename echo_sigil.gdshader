shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform vec3 tint : source_color;
uniform float age;
uniform bool charged;
void vertex() {
	float lift = smoothstep(0.06, 0.41, age);
	VERTEX.y *= lift * (charged ? 1.45 : 1.0);
	VERTEX.y += 0.24 * age * age;
}
void fragment() {
	float fade = smoothstep(0.06, 0.23, age) * (1.0 - smoothstep(0.46, 1.0, age));
	vec3 core = charged ? vec3(1.,.78,.32) : vec3(.91,.99,1.);
	ALBEDO = mix(tint, core, pow(COLOR.r, 4.) * 0.8);
	ALPHA = fade * COLOR.r * (charged ? .94 : .74);
}
