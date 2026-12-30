// The sky as every shader sees it: air in three bands and over it the clouds
// of art/clouds.py, dyed by the hour. heavens.gd gives the colours, to the sky
// and to the water that repeats it.
uniform sampler2D clouds : repeat_enable,filter_linear;
uniform vec3 air_low = vec3(.20,.10,.09);
uniform vec3 air_mid = vec3(.075,.055,.09);
uniform vec3 air_top = vec3(.014,.020,.050);
// What the sun gives the clouds, and what they have without it.
uniform vec3 blaze = vec3(1.9,.42,.13);
uniform vec3 wool = vec3(.055,.062,.10);
// Where the sun is, and how much cloud there is.
uniform vec3 west = vec3(-.40,.13,-.91);
uniform float much = 1.;

vec3 air_at(float h){
	return mix(mix(air_low,air_mid,smoothstep(0.,.22,h)),air_top,smoothstep(.14,.75,h));
}
// Light, cover and shade of the clouds in one direction.
vec3 cloud_at(vec3 way,vec2 push){
	float h=clamp(way.y,.0015,1.);
	float turn=atan(way.x,-way.z)-atan(west.x,-west.z);
	return textureLod(clouds,vec2(.5+turn*.1591549,1.-pow(asin(h)*.6366198,.6896552))+push,0.).rgb;
}
vec3 heaven(vec3 way,vec3 veil){
	vec3 air=air_at(max(0.,way.y));
	float glow=pow(max(0.,dot(way,west)),14.);
	air+=blaze*glow*.16;
	vec3 color=air*(1.-veil.g*much)+(blaze*veil.r*veil.r*1.2+wool*veil.b*1.9)*much;
	return mix(air,color,smoothstep(0.,.05,way.y));
}
