shader_type spatial;
#include "res://echo_light.gdshaderinc"
#include "res://surfaces.gdshaderinc"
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
	vec3 floor_at=vec3(uv*.31,5.);
	vec3 meadow=texture(surface_color,floor_at).rgb*(.62+.8*moss);
	vec3 low=texture(surface_relief,floor_at).rgb;
	vec3 road_at=vec3(uv*.40+.05*vec2(patch,moss),0.);
	vec3 slate=texture(surface_color,road_at).rgb*(.62+.55*moss+.2*patch);
	vec3 high=texture(surface_relief,road_at).rgb;
	// Paving breaks up into earth where the road is worn through.
	float worn=smoothstep(.22,.44,patch*.5+moss*.3+speck*.2);
	float paved=trail*worn;
	vec3 relief=mix(low,high,paved);
	float shade=smoothstep(.29,.76,texture(grain,uv*.051+vec2(.51,.28)).r);
	ALBEDO=mix(meadow,slate,paved)*(.72+.42*shade);
	float sand = smoothstep(115.,127.,p.z+patch*3.);
	ALBEDO=mix(ALBEDO,mix(vec3(.48,.16,.09),vec3(.99,.69,.34),moss*.42+speck*.22+patch*.33+.14*trail)*(.79+.32*grit),sand);
	// Burnt earth north of the abbey: soot, pale ash and a few live embers.
	float burnt=smoothstep(-41.,-50.,p.z+patch*4.);
	float pale=smoothstep(.40,.62,moss*.6+patch*.4);
	vec3 soot=mix(vec3(.030,.026,.026),vec3(.17,.155,.15),pale)*(.6+.8*grit);
	ALBEDO=mix(ALBEDO,mix(soot,ALBEDO*vec3(.62,.58,.60),paved),burnt);
	float vein=smoothstep(.035,.0,abs(speck-.5))*smoothstep(.56,.68,texture(grain,uv*.071+vec2(.2,.7)).r)*(1.-pale)*(1.-trail)*smoothstep(-172.,-154.,p.z);
	EMISSION=vec3(1.,.24,.04)*vein*burnt*(.7+.3*sin(TIME*1.1+p.x*1.7+p.z));
	// Water pools between the stones and along the wheel ruts.
	float rut=1.-smoothstep(.0,.34,abs(abs(p.x-.62*sin(p.z*.27))-.82));
	float wet=trail*(1.-sand)*(1.-.75*burnt)*clamp((1.-smoothstep(.30,.52,patch+.2*high.b*worn+.06*grit))+.35*rut,0.,1.);
	ALBEDO*=1.-.45*wet;
	ROUGHNESS=mix(mix(relief.b,.92,sand),.12,wet*.9);
	SPECULAR=.4+.3*wet;
	vec2 tilt=(relief.xy*2.-1.)*(1.-.75*wet)*(1.-sand);
	NORMAL=normalize((VIEW_MATRIX*vec4(relieve(vec3(0.,1.,0.),vec3(1.,0.,0.),vec3(0.,0.,1.),tilt,.95),0.)).xyz);
	EMISSION+=ALBEDO*echo_light(p);
}
