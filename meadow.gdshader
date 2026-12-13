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
	float path=abs(p.x-.62*sin(p.z*.27));
	if(p.x>2. && p.z>38. && p.z<62.){path=min(path,abs(p.z-50.-.58*sin(p.x*.43)));}
	float border=path+.85*patch+.46*speck+.33*grit;
	float trail=1.-smoothstep(1.88,2.52,border+.28*moss);
	vec3 meadow=mix(vec3(.085,.17,.052),vec3(.47,.626,.125),smoothstep(.2,.87,moss*.55+patch*.33+speck*.22));
	vec3 soil=mix(vec3(.256,.18,.146),vec3(.64,.545,.375),.36*moss+.34*patch+.3*speck);
	// Broken paving with worn edges and patches of earth showing through.
	vec2 road=uv*vec2(1.63,2.38)+vec2(speck,grit)*.19;
	road.x+=floor(road.y)*.5;
	vec2 d=abs(fract(road)-.5);
	float stone=1.-smoothstep(.415,.49,max(d.x,d.y)+.075*length(d));
	float worn=smoothstep(.35,.68,patch*.45+moss*.25+speck*.3);
	vec3 slate=mix(vec3(.32,.273,.23),vec3(.62,.56,.47),texture(grain,floor(road)*.178).r);
	slate+=.095*smoothstep(.25,.43,d.y);
	soil=mix(soil,mix(soil*.59,slate,stone),worn);
	float shade=smoothstep(.29,.76,texture(grain,uv*.051+vec2(.51,.28)).r);
	ALBEDO=mix(meadow,soil,trail)*(.61+.45*grit+.25*speck)*(.76+.36*shade);
	float sand = smoothstep(115.,127.,p.z+patch*3.);
	ALBEDO=mix(ALBEDO,mix(vec3(.48,.16,.09),vec3(.99,.69,.34),moss*.42+speck*.22+patch*.33+.14*trail)*(.79+.32*grit),sand);
	ROUGHNESS=1.;
}
