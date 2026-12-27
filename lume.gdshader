shader_type spatial;
render_mode cull_disabled;
// Mushrooms tall as houses: the corners say the colour, and how much of it is
// light. What touches the lens gives way, as in the woods.
uniform float force = 1.;
varying vec3 at;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	float dither=fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.00584))));
	ALPHA=step(1.-smoothstep(2.6,5.2,distance(at,CAMERA_POSITION_WORLD)),dither);
	ALPHA_SCISSOR_THRESHOLD=.5;
	ALBEDO=COLOR.rgb*(1.-.6*COLOR.a);
	NORMAL=FRONT_FACING?NORMAL:-NORMAL;
	ROUGHNESS=.7;
	EMISSION=COLOR.rgb*COLOR.a*force*(.85+.15*sin(TIME*.9+at.x*.31+at.z*.23));
}
