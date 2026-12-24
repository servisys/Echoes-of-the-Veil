shader_type canvas_item;
// Blood at the edges: a pulse when life runs low, a flash on each wound.
uniform float low;
uniform float wound;
void fragment(){
	vec2 p=(UV-.5)*2.;
	float rim=smoothstep(.55,1.45,length(p*vec2(.86,1.)));
	float beat=.72+.28*pow(.5+.5*sin(TIME*5.2),3.);
	COLOR=vec4(.42,.01,.008,rim*clamp(low*beat*.8+wound*.85,0.,.9));
}
