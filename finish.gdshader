shader_type canvas_item;
render_mode blend_mul;
// Darker corners and a breath of film grain. It multiplies what is already on
// the screen, so nothing has to be read back.
void fragment(){
	vec2 at=UV*2.-1.;
	float corner=smoothstep(.55,1.55,length(at*vec2(.92,.86)));
	float speck=fract(sin(dot(floor(FRAGCOORD.xy)+fract(TIME*7.)*61.,vec2(12.9898,78.233)))*43758.545);
	COLOR=vec4(mix(vec3(1.),vec3(.44,.48,.60),corner)*(1.-.035*speck),1.);
}
