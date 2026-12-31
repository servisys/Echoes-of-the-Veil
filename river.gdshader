shader_type spatial;
render_mode unshaded;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
#include "mirror.gdshaderinc"
varying vec3 world;
// Height of the open lands beside the road, see lande_terra.gd.
uniform sampler2D chart : filter_linear, repeat_disable;

void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment(){
	vec2 p=world.xz;
	vec2 flow=p-vec2(TIME*.42,0.);
	float current=texture(grain,flow*vec2(.07,.22)).r;
	float chop=texture(grain,flow*vec2(.39,.81)+vec2(current*.21,TIME*.033)).r;
	float foam=texture(grain,p*vec2(.69,1.27)-vec2(TIME*.17,chop*.14)).r;
	vec2 slope=vec2(chop-.5,foam-.5)*.51+vec2(.04,.12)*sin(current*22.+chop*5.);
	vec3 n=normalize(vec3(slope.x,1.,slope.y));
	vec3 eye=normalize(CAMERA_POSITION_WORLD-world);
	vec3 reflected=reflect(-eye,n);
	float grazing=pow(1.-clamp(dot(eye,normalize(vec3(slope.x*.35,1.,slope.y*.35))),0.,1.),2.4);
	// What is repeated trembles less than the surface: water is calm here.
	vec3 still=normalize(vec3(slope.x*.4,1.,slope.y*.4));
	vec3 sky=repeated(reflect(-eye,still),still,SCREEN_UV,distance(CAMERA_POSITION_WORLD,world));
	vec3 water=mix(vec3(.024,.068,.078),vec3(.071,.173,.181),current);
	vec3 color=mix(water*.62,sky,.16+.80*grazing);
	float edge=abs(p.y-31.5)+.46*(current-.5)+.31*(chop-.5);
	float shore=smoothstep(5.47,6.53,edge);
	float open=smoothstep(13.,16.,abs(p.x));
	float height=texture(chart,(vec2(p.x+614.,p.y+162.)/2.+.5)/vec2(475.,181.)).r;
	shore=mix(shore,smoothstep(-1.15,-.72,height+.22*(current-.5)+.16*(chop-.5)),open);
	// In the open lands the edge is wet mud and a thin line of foam, no pale lace.
	vec3 rim=mix(vec3(.34,.43,.4),mix(vec3(.085,.09,.08),vec3(.22,.27,.26),smoothstep(.62,.8,foam)),open);
	color=mix(color,rim,shore*smoothstep(mix(.33,.1,open),mix(.74,.55,open),foam+.19*chop));
	// White water where the fall of the mountain comes down, monte_scena.gd.
	float under=length((p-vec2(-369.8,22.7))*vec2(1.,.72));
	if(under<11.){
		float ring=.5+.5*sin(under*3.4-TIME*4.6+chop*3.);
		float white=(1.-smoothstep(1.2,5.2,under+1.6*(foam-.5)))+.45*ring*(1.-smoothstep(3.,11.,under));
		color=mix(color,vec3(.46,.58,.66),clamp(white*smoothstep(.22,.62,foam+.35*chop),0.,.9));
	}
	color*=mix(.48,1.,smoothstep(2.1,3.35,abs(p.x)+chop*.24));
	// Match the four fixed lanterns without rendering a second camera.
	float glow=0.;
	for(int i=0;i<4;i++){
		vec3 lamp=vec3(i<2 ? -2.35 : 2.35,1.8,i%2==0 ? 25. : 38.);
		vec3 d=lamp-world;
		float alignment=max(0.,dot(normalize(d),reflected));
		float streak=pow(alignment,95.);
		glow+=(streak+.16*pow(alignment,20.))/(1.+.042*dot(d,d));
	}
	ALBEDO=color+vec3(1.,.51,.19)*glow*.92;
}
