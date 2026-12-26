shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// The distant citadel: aerial haze instead of the valley's dense fog.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool lit;
// Least share of air over the stone.
uniform float thick=.18;
uniform vec3 hearth=vec3(1.,.36,.10);
// Heights between which the stone melts into the mist.
uniform vec2 foot=vec2(26.,-2.);
// Colour of the air near the ground.
uniform vec3 breath=vec3(.105,.050,.055);
// And high up.
uniform vec3 loft=vec3(.062,.052,.072);
varying vec3 at;
varying vec3 face;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(mat3(MODEL_MATRIX)*NORMAL);
}
void fragment(){
	float far=distance(CAMERA_POSITION_WORLD,at);
	float haze=smoothstep(40.,330.,far);
	if(lit){
		ALBEDO=mix(hearth,hearth*vec3(.62,.44,.9),haze)*(.88+.12*sin(TIME*2.3+at.x));
	}else{
		float seam=texture(grain,vec2(at.x+at.z*.4,at.y*.6)*.03).r;
		float moon=max(0.,dot(face,normalize(vec3(-.5,.5,.55))));
		vec3 stone=vec3(.030,.030,.045)*(.5+seam)+vec3(.10,.115,.16)*moon*(.45+.8*seam);
		vec3 air=mix(breath,loft,smoothstep(10.,60.,at.y));
		// The foot of the mountain dissolves into the mist.
		float low=smoothstep(foot.x,foot.y,at.y)*.85;
		ALBEDO=mix(stone,air,max(thick+.42*haze*(1.-thick),low));
	}
}
