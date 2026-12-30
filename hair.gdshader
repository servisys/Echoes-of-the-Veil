shader_type spatial;
render_mode cull_disabled;
// Locks of hair made by art/hair.py. The picture holds single hairs, the
// vertex colour the shade of each lock; light runs along the strands.
uniform sampler2D strands : source_color,filter_linear_mipmap;
uniform vec3 dye : source_color = vec3(.3,.15,.08);
// Nothing above this height is drawn: a hat or a helm is there.
uniform float below = 9.;
varying vec3 along;
varying float high;
varying float tone;
// What lies on the skin has no strands to shine along.
varying float flat_;

void vertex(){
	high=VERTEX.y;
	// The tips of long hair are never quite still.
	float loose=smoothstep(1.56,1.36,VERTEX.y);
	VERTEX.x+=loose*.008*sin(TIME*1.7+VERTEX.y*9.);
	VERTEX.z+=loose*.007*sin(TIME*1.3+VERTEX.x*20.);
	along=(MODELVIEW_MATRIX*vec4(BINORMAL,0.)).xyz;
}
void fragment(){
	vec4 hair=texture(strands,UV);
	float seen=hair.a*COLOR.a;
	// A lock ends in a point, not in a torn edge. The fourth part of the picture
	// is the hair that lies on the skin, and has no end.
	float part=UV.x*4.;
	if(part<3.) seen*=1.-smoothstep(-.10,.10,abs(fract(part)-.5)*2.-mix(1.15,.0,smoothstep(.45,1.,UV.y)));
	if(high>below) discard;
	// The edge is as wide as a pixel, whatever the distance. What it covers in
	// part is left to a second pass, see locks() in visage.gd.
	float cover=clamp((seen-.36)/max(fwidth(seen),.0001)+.5,0.,1.);
	if(cover<.98) discard;
	// Roots are darker, tips a little burnt by the sun.
	float shade=COLOR.r*mix(.62,1.18,smoothstep(0.,.75,UV.y));
	tone=hair.r;
	flat_=step(part,3.);
	ALBEDO=dye*shade*(.30+1.55*hair.r);
	ROUGHNESS=.6;
	SPECULAR=.2;
	if(!FRONT_FACING) NORMAL=-NORMAL;
	EMISSION=ALBEDO*vec3(.16,.17,.20);
}
float shine(vec3 t,vec3 h,float power){
	float d=dot(t,h);
	return pow(sqrt(max(0.,1.-d*d)),power)*smoothstep(-1.,0.,d);
}
void light(){
	float wrap=clamp((dot(NORMAL,LIGHT)+.35)/1.35,0.,1.);
	vec3 got=LIGHT_COLOR*ATTENUATION;
	DIFFUSE_LIGHT+=wrap*wrap*got/PI;
	vec3 h=normalize(LIGHT+VIEW);
	vec3 t=normalize(normalize(along)+NORMAL*(tone-.55)*.35);
	float white=shine(normalize(t+NORMAL*.08),h,90.)*.05*flat_;
	float warm=shine(normalize(t-NORMAL*.12),h,22.)*.24*flat_;
	SPECULAR_LIGHT+=(white*mix(vec3(1.),ALBEDO*2.,.6)+warm*ALBEDO*1.4)*wrap*got;
}
