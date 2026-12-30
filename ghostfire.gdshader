shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;
// Mane and tail of the horse of bones. The red of the mesh runs from the root
// to the tip.
uniform vec3 tint : source_color = vec3(.4,.8,1.);
// A soft ball of light: eyes and heart.
uniform float orb = 0.;
varying float along;
void vertex() {
	along = COLOR.r;
	float beat = TIME*4.+VERTEX.y*9.+VERTEX.x*31.;
	VERTEX += (1.-orb)* vec3(sin(beat),.5*cos(beat*1.3),.6*sin(beat*.7))*.035*along*along;
}
void fragment() {
	if (orb>.5) {
		float core = clamp(dot(NORMAL,VIEW),0.,1.);
		ALBEDO = tint*(.7+1.3*pow(core,5.))*(.85+.15*sin(TIME*2.3));
		ALPHA = pow(core,2.2);
	} else {
		float lick = .75+.25*sin(TIME*7.+along*9.);
		ALBEDO = mix(tint*1.25,tint*tint*.7,along)*lick;
		ALPHA = (1.-smoothstep(.35,1.,along))*.8;
	}
}
