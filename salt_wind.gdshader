shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Salt driven by the wind: a curtain that is thick below and torn above.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 dust : source_color = vec3(.40,.25,.21);
uniform vec3 ember : source_color = vec3(1.,.42,.16);
uniform float body = .8;
uniform float heat = .8;
varying vec3 world;
varying vec2 at;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	at=VERTEX.xy+.5;
}
void fragment(){
	vec2 uv=vec2(world.x*.021+world.z*.037,world.y*.034);
	float slow=texture(grain,uv+vec2(TIME*.011,-TIME*.006)).r;
	float roll=texture(grain,uv*vec2(2.1,2.9)+vec2(TIME*.034,slow*.35-TIME*.01)).r;
	float fine=texture(grain,vec2(uv.x*3.+TIME*.17,uv.y*17.+slow)).r;
	float cloud=slow*.6+roll*.4;
	float top=smoothstep(1.,.25,at.y+.9*(cloud-.5));
	float foot=smoothstep(0.,.06,at.y+.1*roll);
	float streak=smoothstep(.62,.9,fine)*smoothstep(.45,.75,roll);
	vec3 c=dust*(.25+1.1*smoothstep(.25,.8,cloud))*(.75+.5*at.y);
	ALBEDO=mix(c,ember,streak*heat);
	ALPHA=clamp(body*smoothstep(.12,.66,cloud)+streak*heat*.6,0.,1.)*top*foot;
	// It thins out before it cuts the picture in two.
	ALPHA*=smoothstep(.6,5.,length(VERTEX))*smoothstep(0.,.08,min(at.x,1.-at.x));
}
