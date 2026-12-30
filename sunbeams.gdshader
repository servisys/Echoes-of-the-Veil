shader_type canvas_item;
render_mode blend_add,unshaded;
// Rays that leave the sun, or the ring of the eclipse, where trees and towers
// stand before it: the light of the sky is drawn out along the line towards it.
uniform sampler2D seen : hint_screen_texture,filter_linear,repeat_disable;
uniform vec2 sun = vec2(.5);
uniform vec3 tint = vec3(1.,.5,.2);
uniform float force = 0.;
void fragment(){
	vec2 way=(sun-SCREEN_UV)*.55/14.;
	vec2 at=SCREEN_UV+way*fract(sin(dot(floor(FRAGCOORD.xy),vec2(12.9898,78.233)))*43758.545);
	float sum=0.,left=1.;
	for(int i=0;i<14;i++){
		vec3 c=textureLod(seen,clamp(at,vec2(.001),vec2(.999)),0.).rgb;
		// Warm or white and bright: sky, not a lit wall far from the sun.
		float near=smoothstep(.62,.05,length((at-sun)*vec2(1.6,1.)));
		sum+=smoothstep(.30,.85,max(c.r,max(c.g,c.b)))*near*left;
		left*=.93;at+=way;
	}
	COLOR=vec4(tint*sum/14.*force,1.);
}
