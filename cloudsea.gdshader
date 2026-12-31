shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// The clouds below the tower. They meet the sky at the horizon.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 at;
uniform float rim=110.;
// Once somebody lives up here: x how much, y how much day there is.
uniform vec2 living;
void vertex(){
	// The far edge rises to eye level and closes the horizon.
	VERTEX.y+=15.*smoothstep(rim,rim+190.,length(VERTEX.xz));
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 uv=at.xz*.0085;
	float slow=TIME*.0021;
	float n=texture(grain,uv+vec2(slow,0.)).r*.6+texture(grain,uv*2.7-vec2(0.,slow*2.)).r*.28+texture(grain,uv*7.1).r*.12;
	float body=smoothstep(.3,.72,n);
	vec3 way=normalize(at-CAMERA_POSITION_WORLD);
	float ember=pow(max(0.,dot(normalize(vec3(way.x,0.,way.z)),normalize(vec3(-.44,0.,-1.)))),7.);
	vec3 tone=mix(vec3(.022,.021,.036),vec3(.115,.092,.115),body);
	tone+=vec3(.46,.105,.035)*ember*body*(.35+.65*smoothstep(.45,.8,n));
	float far=smoothstep(55.,190.,distance(at.xz,CAMERA_POSITION_WORLD.xz));
	vec3 edge=vec3(.30,.15,.135)*.86+vec3(.35,.085,.03)*ember;
	if(living.x>0.){
		float crest=smoothstep(.45,.8,n);
		vec3 night=mix(vec3(.030,.040,.075),vec3(.150,.185,.290),body)+vec3(.10,.12,.17)*crest;
		vec3 noon=mix(vec3(.300,.360,.460),vec3(.700,.700,.710),body)+vec3(.20,.15,.09)*crest*(.5+.8*ember);
		tone=mix(tone,mix(night,noon,living.y),living.x);
		edge=mix(edge,mix(vec3(.085,.100,.165),vec3(.70,.62,.55),living.y),living.x);
	}
	ALBEDO=mix(tone,edge,far*.85);
}
