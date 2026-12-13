shader_type spatial;
render_mode unshaded, cull_disabled;
void fragment(){
	float streak = sin(UV.y*57.+sin(UV.x*18.+TIME*3.)*1.7-TIME*6.);
	ALBEDO=mix(vec3(.86,.12,.08),vec3(1.,.68,.22),streak*.5+.5);
	ALPHA=(.26+.48*smoothstep(.72,1.,streak))*(1.-smoothstep(.1,1.,UV.y));
}
