shader_type sky;
uniform bool beyond;
uniform sampler2D grain : repeat_enable, filter_linear;
void sky(){
	float h=max(.01,EYEDIR.y);
	vec2 uv=EYEDIR.xz*.043/(h+.08);
	float n=texture(grain,uv).r*.68+texture(grain,uv*2.4).r*.22+texture(grain,uv*6.).r*.10;
	vec3 blue=mix(vec3(.58,.47,.398),vec3(.076,.097,.14),smoothstep(.0,.48,h));
	vec3 cloud=mix(vec3(.31,.32,.35),vec3(.066,.075,.093),smoothstep(.42,.64,n));
	COLOR=mix(blue,cloud,smoothstep(.43,.51,n)*smoothstep(.01,.12,h));
	// A broken bank of cloud catches the last copper light in the west.
	float light=pow(max(0.,dot(EYEDIR,normalize(vec3(-.44,.14,-1.)))),12.);
	COLOR+=vec3(.56,.28,.107)*light*smoothstep(.34,.55,1.-n);
	COLOR*=.75+.39*texture(grain,uv*4.).r;
	if(beyond){
		vec3 night=mix(vec3(.095,.12,.25),vec3(.014,.019,.082),smoothstep(.0,.54,h));
		float silk=sin(7.*EYEDIR.x+4.*EYEDIR.z+n*4.)*.14+.3;
		float veil=exp(-abs(h-silk)*9.)*smoothstep(.33,.64,n);
		COLOR=night+vec3(.055,.74,.62)*veil+vec3(.21,.105,.35)*n*n;
	}
}
