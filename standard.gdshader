shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
// Cloth of a banner: hangs from the top, moves at the bottom, ends in points.
uniform sampler2D sheet : filter_linear_mipmap;
uniform vec4 cell;
uniform vec3 tint : source_color;
uniform vec3 thread : source_color;

void vertex() {
	float low = UV.y*UV.y;
	float beat = TIME*2.1+(MODEL_MATRIX[3].x+MODEL_MATRIX[3].z)*.7;
	VERTEX.z += low*(.13*sin(beat+UV.y*4.)+.06*sin(beat*2.3+UV.x*3.));
	VERTEX.x += low*.05*sin(beat*.8);
}

void fragment() {
	float tail = .9+.1*abs(fract(UV.x*2.)-.5)*2.;
	if (UV.y>tail) discard;
	float edge = min(min(UV.x,1.-UV.x)*.86,min(UV.y,tail-UV.y)*1.9);
	float hem = smoothstep(.055,.04,edge)*smoothstep(.018,.03,edge);
	vec2 mark = vec2((UV.x-.5)*1.25,(UV.y-.4)*2.76)+.5;
	float sign = 0.;
	if (mark.x>.02 && mark.x<.98 && mark.y>.02 && mark.y<.98) {
		sign = texture(sheet,cell.xy+mark*cell.zw).a;
	}
	float weave = .88+.12*sin(UV.x*190.)*sin(UV.y*420.);
	float fold = .8+.2*cos(UV.x*11.+UV.y*2.);
	ALBEDO = mix(tint*fold,thread*.75,max(sign,hem))*weave;
	EMISSION = ALBEDO*.12;
	ROUGHNESS = .9;
}
