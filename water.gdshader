shader_type spatial;
render_mode unshaded;
// Water that stayed: still, dark, with the light of what stands above it.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec3 deep : source_color = vec3(.02,.075,.075);
uniform vec3 shine : source_color = vec3(.20,.42,.40);
uniform float swell = 0.;
#include "mirror.gdshaderinc"
// Under a roof there is no sky to repeat.
uniform float roofed = 0.;
varying vec3 at;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX.y+=swell*.09*(sin(at.x*.9+TIME*2.1)+sin(at.z*1.3-TIME*1.7));
}
void fragment(){
	vec2 p=at.xz;
	float slow=texture(grain,p*.021+vec2(TIME*.008,TIME*.005)).r;
	float a=texture(grain,p*.075+vec2(-TIME*.013,TIME*.010)+slow*.16).r;
	float b=texture(grain,p*.19+vec2(TIME*.021,-TIME*.017)+a*.09).r;
	vec3 n=normalize(vec3((a-.5)*.42+(b-.5)*.2,1.,(b-.5)*.42-(a-.5)*.2));
	vec3 eye=normalize(CAMERA_POSITION_WORLD-at);
	float grazing=pow(1.-clamp(dot(eye,n),0.,1.),3.);
	// Veins of light, as on the bottom of a pool: soft, and only in places.
	float vein=(1.-smoothstep(.0,.10,abs(a*.6+b*.4-.5)))*smoothstep(.42,.68,slow);
	vec3 above=mix(repeated(reflect(-eye,n),n,SCREEN_UV,distance(CAMERA_POSITION_WORLD,at)),shine,max(.35,roofed*(1.-twinned)));
	vec3 color=mix(deep,above,clamp(.05+.85*grazing,0.,1.));
	color+=shine*vein*(.16+.35*swell);
	color+=shine*smoothstep(.62,.80,b)*(.12+.3*grazing);
	ALBEDO=color;
}
