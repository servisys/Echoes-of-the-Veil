shader_type spatial;
render_mode cull_disabled;
varying vec3 local;
void vertex(){
	local=VERTEX;
}
void fragment(){
	// Scored surfaces and rubbed edges follow the pose of each joint.
	float band=sin(dot(local,vec3(19.,196.,23.))+2.*sin(local.x*62.));
	float nick=sin(dot(local,vec3(57.,-13.,91.)));
	float scuff=smoothstep(.86,1.,band)*smoothstep(.05,.87,nick);
	float edge=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
	float luma=dot(COLOR.rgb,vec3(.27,.59,.14));
	float plate=smoothstep(.20,.45,luma);
	vec3 steel=mix(COLOR.rgb,vec3(luma),.48)*vec3(.77,.76,.76);
	float tarnish=.5+.5*sin(local.z*62.+sin(local.y*28.)*3.+cos(local.x*35.));
	float brass=smoothstep(.04,.19,COLOR.r-COLOR.b);
	steel=mix(steel,COLOR.rgb*vec3(.98,.89,.73),brass*.69);
	ALBEDO=steel*(.95+.065*nick+.22*scuff-.10*tarnish)+edge*.043;
	ROUGHNESS=mix(.79,.33,plate)+.12*tarnish-.085*scuff;
	METALLIC=.55*plate;
	// Armour receives the scene lighting; only actual spell effects emit light.
	EMISSION=vec3(0.);
}
