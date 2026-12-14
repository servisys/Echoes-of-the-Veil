shader_type spatial;
render_mode unshaded;
void fragment(){
	vec2 point=(UV-.5)*102.;
	float d=length(point);
	float angle=atan(point.y,point.x+.0001);
	float tide=sin(point.x*.86+TIME*.6)+sin(point.y*1.6+TIME*.9);
	float ripple=.5+.5*sin(d*6.+tide*.73-TIME*1.9);
	vec3 water=mix(vec3(.031,.063,.17),vec3(.11,.39,.45),.51+.21*tide+.08*ripple);
	float spokes=step(.992,cos(angle*24.))*smoothstep(12.,16.,d);
	float orbit=1.-smoothstep(.01,.08,abs(d-15.5));
	float wave=pow(ripple,8.)*(.25+.75*smoothstep(-1.,1.8,tide));
	ALBEDO=water+vec3(.09,.23,.26)*wave+vec3(.53,.4,.21)*max(spokes,orbit)*(1.-step(17.,d));
}
