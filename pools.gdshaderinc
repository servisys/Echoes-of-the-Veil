// The light that lamps and windows leave around them (x) and the shade at the
// foot of walls, trees and pillars (y), worked out once by pools.gd.
uniform sampler2D pools : filter_linear, repeat_disable, hint_default_black;
// Corner on the ground, then width and length in metres.
uniform vec4 pools_at = vec4(0.,0.,1.,1.);
const vec3 POOL_LIGHT = vec3(1.,.43,.13)*3.2;

vec2 pooled(vec3 p){
	vec2 at=(p.xz-pools_at.xy)/pools_at.zw;
	if(at.x<=0. || at.y<=0. || at.x>=1. || at.y>=1.) return vec2(0.);
	vec2 v=textureLod(pools,at,0.).xy;
	// Brightest as high as the lamp, nothing left above the eaves.
	v.x*=exp(-.16*(p.y-1.6)*(p.y-1.6))*.75+.25*step(p.y,.3);
	return v;
}
