// What still water repeats. On a phone the sky that is above it
// (clouds.gdshaderinc); on a computer the land and the people as well, from the
// second eye of mirror.gd, which looks up from under the surface.
#include "clouds.gdshaderinc"
uniform sampler2D twin : source_color,filter_linear,repeat_disable;
uniform float twinned = 0.;
vec3 repeated(vec3 back,vec3 n,vec2 screen,float away){
	vec3 way=normalize(vec3(back.x,abs(back.y)+.015,back.z));
	vec3 sky=heaven(way,cloud_at(way,vec2(0.)));
	// Low down there would be a bank and its trees, not the open sky.
	sky=mix(mix(air_low,wool,.5)*.55,sky,smoothstep(.10,.42,way.y));
	if(twinned>0.){
		// Ripples pull the picture mostly up and down, as they do in a lake.
		vec2 pull=vec2(n.x*.10,n.z*.10+abs(n.x)*.16)*clamp(9./(away+3.),.12,1.);
		vec2 at=vec2(1.-screen.x,screen.y)+pull;
		// Past the rim the picture turns back.
		at=1.-abs(1.-abs(at));
		sky=mix(sky,textureLod(twin,clamp(at,vec2(.002),vec2(.998)),0.).rgb,twinned);
	}
	return sky;
}
