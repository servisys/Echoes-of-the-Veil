shader_type canvas_item;

// Glass globe with a liquid that drains from the top.
uniform float level = 1.;
uniform vec4 tint : source_color = vec4(.62,.03,.04,1.);
uniform float pulse = 0.;

float hash(vec2 p){return fract(sin(dot(p,vec2(41.3,289.1)))*45758.5);}
float noise(vec2 p){
	vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void fragment(){
	vec2 p=UV*2.-1.;
	float r=length(p);
	float inside=1.-smoothstep(.835,.86,r);
	vec3 n=vec3(p/.86,sqrt(max(0.,1.-r*r/.74)));
	float swirl=noise(p*2.6+vec2(TIME*.16,-TIME*.22)+noise(p*4.+TIME*.1)*1.3);
	float line=1.-2.*level+.018*sin(p.x*9.+TIME*2.2)+.012*sin(p.x*17.-TIME*3.1);
	line=mix(line,-2.,step(.995,level));
	float fluid=smoothstep(line*.86-.012,line*.86+.012,p.y);
	vec3 deep=tint.rgb*(.16+1.05*pow(swirl,1.6))*(.42+.75*n.z);
	deep+=tint.rgb*pulse*(.35+.35*sin(TIME*6.));
	vec3 empty=vec3(.016,.015,.02)+.05*tint.rgb*n.z;
	vec3 c=mix(empty,deep,fluid);
	c+=tint.rgb*1.3*fluid*(1.-smoothstep(0.,.05,abs(p.y-line*.86)));
	c+=vec3(1.,.95,.88)*(.36*smoothstep(.34,0.,length((p-vec2(-.3,-.42))*vec2(1.,1.7)))+.10*smoothstep(.12,0.,abs(r-.77))*smoothstep(.2,.9,p.y));
	// Iron rim with a bevel lit from the upper left.
	float rim=smoothstep(.835,.86,r)*(1.-smoothstep(.975,.995,r));
	float bevel=1.-abs((r-.917)/.075);
	float light=.35+.65*clamp(dot(normalize(p),normalize(vec2(-.6,-.8)))*sign(r-.917)*.8+.5,0.,1.);
	float notch=.72+.28*smoothstep(.02,.05,abs(fract(atan(p.y,p.x)/TAU*24.)-.5));
	vec3 iron=mix(vec3(.10,.08,.07),vec3(.62,.47,.28),light*bevel)*notch;
	COLOR=vec4(mix(c,iron,rim),max(inside,rim));
}
