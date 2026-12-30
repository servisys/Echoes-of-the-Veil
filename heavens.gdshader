shader_type sky;
#include "clouds.gdshaderinc"
// Colours and signs of the hour come from heavens.gd, which reads what the
// lands say of themselves (age, hour, far_*, daylight, ember, beyond).
uniform float stars;
// How much of a silk of light hangs up there, how high and of what colour.
uniform float silk;
uniform float silk_high = .33;
uniform vec3 silk_hue = vec3(.10,.62,.42);
// 0 nothing, below it the ember of an eclipse, above it a sun or a moon.
uniform float disc;
uniform sampler2D grain : repeat_enable, filter_linear;
void sky(){
	float h=max(.01,EYEDIR.y);
	float soft=texture(grain,EYEDIR.xz*.043/(h+.08)+TIME*.0004).r-.5;
	// The edges of the clouds never quite rest.
	vec3 veil=cloud_at(EYEDIR,vec2(soft*.0035,soft*.004));
	COLOR=heaven(EYEDIR,veil);
	float open=1.-veil.g*much;
	if(stars>0.&&!AT_CUBEMAP_PASS){
		vec2 cell=EYEDIR.xz/(h+.25)*46.;
		vec2 at=floor(cell);
		float pick=fract(sin(dot(at,vec2(127.1,311.7)))*43758.5);
		vec2 away=fract(cell)-.5-.3*vec2(fract(pick*57.),fract(pick*91.))+.15;
		COLOR+=vec3(.82,.88,1.)*stars*step(.93,pick)*exp(-dot(away,away)*90.)*(.3+fract(pick*331.))*smoothstep(.06,.28,h)*open*open;
	}
	if(silk>0.){
		// Curtains that hang and slowly fold.
		float fold=sin(EYEDIR.x*5.+TIME*.05)*.10+sin(EYEDIR.z*7.-TIME*.037+soft*3.)*.07;
		float rays=.55+.45*texture(grain,vec2(atan(EYEDIR.x,EYEDIR.z)*2.4+TIME*.004,.3)).r;
		COLOR+=silk*exp(-abs(h-silk_high-fold)*7.5)*rays*mix(silk_hue,silk_hue.zxy,smoothstep(.3,.8,h))*(1.-.6*veil.g*much);
	}
	if(disc!=0.){
		float away=length(EYEDIR-west);
		if(disc<0.){
			// An eclipsed ember behind torn layers of cloud.
			float crown=exp(-abs(away-.066)*215.)+.34*exp(-away*9.);
			float shown=.25+.75*open;
			COLOR=mix(COLOR,vec3(.016,.010,.018),(1.-smoothstep(.058,.066,away))*(.55+.45*open));
			COLOR+=vec3(1.9,.50,.12)*crown*shown*-disc;
		}else{
			float near_sun=max(0.,dot(EYEDIR,west));
			COLOR+=disc*mix(blaze,vec3(1.),.35)*(smoothstep(.9984,.9991,near_sun)*1.6+.30*pow(near_sun,160.))*(.12+.88*open);
		}
	}
	if(AT_CUBEMAP_PASS){
		// What falls on things is the paler light of the whole sky: a wet
		// stone would show single red clouds as if they were stains.
		COLOR=mix(vec3(dot(COLOR,vec3(.3,.5,.2))),COLOR,.45);
	}
}
