shader_type spatial;
render_mode cull_disabled;
// Hair modelled in locks (art/manes.py). The picture holds single hairs; red
// of the vertex colour is the shade between the locks, green 0 is iron, half of
// it the bare skin inside an ear. Alpha says how many hairs there are: where
// the hair begins they thin out one by one, and from afar into the skin.
uniform sampler2D strands : source_color,filter_linear_mipmap_anisotropic;
uniform vec3 dye : source_color = vec3(.3,.15,.08);
uniform vec3 skin = vec3(.40,.215,.170);
// Nothing above this height is drawn: a hat or a helm is there.
uniform float below = 9.;
varying vec3 along;
varying float high;
varying float tone;
varying float iron;

void vertex(){
	high=VERTEX.y;
	// The ends of long hair are never quite still.
	float loose=smoothstep(1.60,1.36,VERTEX.y)*smoothstep(-.02,.06,-VERTEX.z);
	VERTEX.x+=loose*.007*sin(TIME*1.5+VERTEX.y*7.);
	VERTEX.z+=loose*.006*sin(TIME*1.2+VERTEX.x*12.);
	along=(MODELVIEW_MATRIX*vec4(BINORMAL,0.)).xyz;
}
void fragment(){
	vec4 hair=texture(strands,UV);
	iron=step(COLOR.g,.25);
	if((hair.a<.38 && iron<.5) || high>below) discard;
	// Every hair ends at a place of its own.
	float line=UV.x*110.;
	float one=floor(line);
	float reach=fract(sin(one*12.9898)*43758.547);
	float thin=smoothstep(reach*.92,reach*.92+.10,COLOR.a)*(1.-smoothstep(.22,.5,abs(fract(line)-.5))*(1.-COLOR.a));
	float there=mix(thin,COLOR.a*COLOR.a*(3.-2.*COLOR.a),smoothstep(.4,1.,fwidth(line)));
	if(there<.22) discard;
	tone=hair.r;
	float root=mix(.72,1.12,smoothstep(0.,.6,UV.y));
	// Even black hair has a lighter strand here and there.
	vec3 lock=(dye*(.42+1.25*hair.r)+vec3(.020,.018,.016)*hair.r)*root*COLOR.r;
	ALBEDO=mix(lock,vec3(.27,.255,.245)*(.65+.35*COLOR.r),iron);
	ALBEDO=mix(skin*1.22,ALBEDO,max(iron,there*step(.75,COLOR.g)));
	METALLIC=iron*.75;
	ROUGHNESS=mix(.62,.42,iron);
	SPECULAR=mix(.2,.5,iron);
	if(!FRONT_FACING) NORMAL=-NORMAL;
	EMISSION=ALBEDO*vec3(.14,.15,.18);
}
float shine(vec3 t,vec3 h,float power){
	float d=dot(t,h);
	return pow(sqrt(max(0.,1.-d*d)),power)*smoothstep(-1.,0.,d);
}
void light(){
	float wrap=clamp((dot(NORMAL,LIGHT)+.30)/1.30,0.,1.);
	vec3 got=LIGHT_COLOR*ATTENUATION;
	DIFFUSE_LIGHT+=wrap*wrap*got/PI*mix(1.,.45,iron);
	vec3 h=normalize(LIGHT+VIEW);
	vec3 t=normalize(normalize(along)+NORMAL*(tone-.6)*.5);
	float white=shine(normalize(t+NORMAL*.10),h,70.)*.055*tone;
	float warm=shine(normalize(t-NORMAL*.14),h,18.)*.26;
	vec3 silk=white*mix(vec3(1.),ALBEDO*3.,.5)+warm*ALBEDO*1.5;
	float glint=pow(max(dot(NORMAL,h),0.),38.)*.55+pow(max(dot(NORMAL,h),0.),7.)*.10;
	SPECULAR_LIGHT+=mix(silk,vec3(glint)*vec3(.95,.92,.88),iron)*wrap*got;
}
