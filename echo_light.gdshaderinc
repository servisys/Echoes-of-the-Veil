// Light of a passing Echo on whatever stands near its front. Written by
// impact.gd once per frame: centre and current radius, then colour.
global uniform vec4 echo_at;
global uniform vec4 echo_glow;

vec3 echo_light(vec3 p){
	if(echo_glow.a<=0.) return vec3(0.);
	float d=distance(p.xz,echo_at.xz);
	float ahead=d-echo_at.w;
	float front=exp(-abs(ahead)*(ahead>0. ? 1.7 : .95));
	float height=exp(-max(0.,p.y-echo_at.y-.4)*.75);
	return echo_glow.rgb*front*height*echo_glow.a;
}
