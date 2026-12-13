shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 p;
void vertex(){ p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec2 uv=p.xz;
	float moss=texture(grain,uv*.038).r;
	float patch=texture(grain,uv*.19).r;
	float speck=texture(grain,uv*.94).r;
	float grit=texture(grain,uv*2.7).r;
	float border=abs(p.x-.62*sin(p.z*.27))+.85*patch+.46*speck+.33*grit;
	float trail=1.-smoothstep(1.88,2.52,border+.28*moss);
	vec3 meadow=mix(vec3(.105,.235,.096),vec3(.48,.61,.163),smoothstep(.2,.87,moss*.55+patch*.33+speck*.22));
	vec3 soil=mix(vec3(.256,.18,.146),vec3(.64,.545,.375),.36*moss+.34*patch+.3*speck);
	ALBEDO=mix(meadow,soil,trail)*(.65+.45*grit+.29*speck);
	ROUGHNESS=1.;
}
