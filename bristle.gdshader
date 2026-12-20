shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){
	p=VERTEX;
}
void fragment(){
	float strand=dot(p,vec3(192.,87.,34.))+3.*sin(23.*p.x+9.*p.y);
	float clump=sin(dot(p,vec3(61.,24.,16.))+sin(p.z*18.));
	float mask=1.-smoothstep(.45,2.4,fwidth(strand));
	float lint=mask*sin(strand)*sin(strand*.39+clump);
	float rim=pow(clamp(1.-abs(dot(NORMAL,VIEW)),0.,1.),3.);
	ALBEDO=COLOR.rgb*(.85+.17*clump+.28*lint)+rim*vec3(.078,.056,.045);
	ROUGHNESS=.86+.09*clump;
}
