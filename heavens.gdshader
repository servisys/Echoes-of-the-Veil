shader_type sky;
uniform bool beyond;
uniform sampler2D grain : repeat_enable, filter_linear;
void sky(){
	float h=max(.01,EYEDIR.y);
	vec2 uv=EYEDIR.xz*.043/(h+.08);
	float n=texture(grain,uv).r*.68+texture(grain,uv*2.4).r*.22+texture(grain,uv*6.).r*.10;
	vec3 blue=mix(vec3(.83,.932,1.),vec3(.11,.47,.797),smoothstep(.0,.48,h));
	vec3 cloud=mix(vec3(.47,.662,.855),vec3(1.,.989,.92),smoothstep(.42,.64,n));
	COLOR=mix(blue,cloud,smoothstep(.43,.51,n)*smoothstep(.01,.12,h));
	if(beyond){
		vec3 night=mix(vec3(.095,.12,.25),vec3(.014,.019,.082),smoothstep(.0,.54,h));
		float silk=sin(7.*EYEDIR.x+4.*EYEDIR.z+n*4.)*.14+.3;
		float veil=exp(-abs(h-silk)*9.)*smoothstep(.33,.64,n);
		COLOR=night+vec3(.055,.74,.62)*veil+vec3(.21,.105,.35)*n*n;
	}
}
