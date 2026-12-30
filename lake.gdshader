shader_type spatial;
render_mode unshaded,shadows_disabled;
// The black lake around the island of the Six. Almost still: it carries the
// moon, a few slow rings and the line where it meets the shore.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec3 heart;
#include "mirror.gdshaderinc"
varying vec3 at;
void vertex(){ at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec2 p=at.xz-heart.xz;
	float slow=TIME*.017;
	float broad=texture(grain,p*.018+vec2(slow,-slow*.6)).r;
	float fine=texture(grain,p*.13-vec2(slow*2.3,slow)).r;
	vec3 n=normalize(vec3((broad-.5)*.16+(fine-.5)*.11,1.,(fine-.5)*.15));
	vec3 eye=normalize(CAMERA_POSITION_WORLD-at);
	vec3 back=reflect(-eye,n);
	float graze=pow(1.-clamp(dot(eye,n),0.,1.),2.6);
	vec3 color=mix(vec3(.006,.013,.018),repeated(back,n,SCREEN_UV,distance(CAMERA_POSITION_WORLD,at)),.10+.80*graze);
	// Moonlight breaks into a road of splinters.
	vec3 moon=normalize(vec3(-.42,.36,-.83));
	float gleam=pow(max(0.,dot(back,moon)),46.);
	color+=vec3(.50,.62,.78)*gleam*smoothstep(.50,.66,fine+.12*broad)*1.5;
	color+=vec3(.09,.12,.16)*pow(max(0.,dot(back,moon)),7.);
	// Pale scum rests along the shore.
	float r=length(p*vec2(1.28,1.));
	float shore=smoothstep(36.,29.,r+3.*(broad-.5));
	color+=vec3(.10,.12,.12)*shore*smoothstep(.47,.60,texture(grain,p*.31+vec2(0.,slow)).r);
	ALBEDO=color;
}
