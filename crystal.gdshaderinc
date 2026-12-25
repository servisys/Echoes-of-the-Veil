// A light held inside glass, horn or crystal: deep in the body, bright on the
// edges, with veins. Facets come from the shape itself.
vec3 crystal(vec3 tint,vec3 view_at,vec3 world_at,vec3 up){
	vec3 n=normalize(cross(dFdx(view_at),dFdy(view_at)));
	vec3 v=normalize(-view_at);
	if(dot(n,v)<0.) n=-n;
	float face=dot(n,v);
	float edge=pow(1.-face,2.2);
	float key=max(0.,dot(n,normalize(up+vec3(.55,.1,.35))));
	float vein=sin(world_at.x*9.+sin(world_at.y*6.+world_at.z*5.)*1.6)*sin(world_at.y*4.3+world_at.z*8.);
	vec3 deep=tint*tint*.5;
	vec3 c=mix(deep,tint*1.05,.28+.6*key*key+.2*smoothstep(.55,.95,vein));
	c+=tint*edge*.75+vec3(.9)*pow(key,14.)*.5;
	return c;
}
