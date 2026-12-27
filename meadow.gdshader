shader_type spatial;
#include "res://echo_light.gdshaderinc"
#include "res://surfaces.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
#include "res://pools.gdshaderinc"
varying vec3 p;
varying vec3 up;
// Distance from the nearest border of the polygons that drying salt forms.
vec3 pan(vec2 at){
	vec2 cell=floor(at),f=at-cell;
	vec2 near_to=vec2(0.);
	float best=9.,rim=9.,seed=0.;
	for(int j=-1;j<2;j++) for(int i=-1;i<2;i++){
		vec2 o=vec2(float(i),float(j));
		vec2 h=fract(sin(vec2(dot(cell+o,vec2(127.1,311.7)),dot(cell+o,vec2(269.5,183.3))))*437.585);
		vec2 d=o+h-f;
		if(dot(d,d)<best){best=dot(d,d);near_to=d;seed=h.x;}
	}
	for(int j=-1;j<2;j++) for(int i=-1;i<2;i++){
		vec2 o=vec2(float(i),float(j));
		vec2 h=fract(sin(vec2(dot(cell+o,vec2(127.1,311.7)),dot(cell+o,vec2(269.5,183.3))))*437.585);
		vec2 d=o+h-f,gap=d-near_to;
		if(dot(gap,gap)>.0001) rim=min(rim,dot(.5*(d+near_to),normalize(gap)));
	}
	return vec3(rim,seed,best);
}
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec2 uv=p.xz;
	float moss=texture(grain,uv*.038).r;
	float patch=texture(grain,uv*.19).r;
	float speck=texture(grain,uv*.94).r;
	float grit=texture(grain,uv*2.7).r;
	float path=abs(p.x-.62*sin(p.z*.27));
	if(p.x>2. && p.x<58. && p.z>38. && p.z<62.){path=min(path,abs(p.z-50.-.58*sin(p.x*.43)));}
	// The open lands (lande_terra.gd) say in the colour of their corners where a
	// track runs, where the ground is mud and where a dry field. White is plain.
	vec3 land=1.-COLOR.rgb;
	if(abs(p.x)<14.5){
		// The first steps of those tracks, beside the road.
		path=min(path,p.x<0. ? min(abs(p.z-22.6),abs(p.z-50.)) : abs(p.z-19.6));
		path=min(path,abs(p.z-79.5));
	}else{
		path=max(path,14.);
	}
	path=mix(path,1.6-1.6*smoothstep(.45,1.,land.r),smoothstep(.02,.35,land.r));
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
	float shade=smoothstep(.29,.76,texture(grain,uv*.051+vec2(.51,.28)).r);
	// Far from the road nobody laid stones: bare earth, trodden by feet.
	float wild=smoothstep(13.,19.,abs(p.x));
	vec3 trodden=mix(vec3(.105,.078,.055),vec3(.205,.158,.112),speck*.6+grit*.4)*(.7+.6*moss);
	slate=mix(slate,trodden,wild);
	vec3 relief=mix(low,high,paved*(1.-wild));
	meadow=mix(meadow,meadow*vec3(1.75,1.42,.82)+vec3(.035,.024,.004),land.b*smoothstep(.25,.6,moss*.6+patch*.4));
	meadow=mix(meadow,mix(vec3(.030,.034,.026),vec3(.085,.082,.055),speck),land.g*smoothstep(.30,.62,patch*.6+moss*.4));
	// Rock comes through where the ground is steep.
	float steep=smoothstep(.90,.74,up.y+.10*(patch-.5));
	meadow=mix(meadow,mix(vec3(.07,.066,.075),vec3(.24,.235,.25),patch*.7+grit*.3),steep);
	ALBEDO=mix(meadow,slate,paved)*(.72+.42*shade);
	float sand = smoothstep(115.,127.,p.z+patch*3.);
	if(sand>.004){
		// A dry salt pan: pale plates, raised white seams, rust where feet pass.
		vec3 plate=pan(uv*.62+.35*vec2(patch,speck));
		float seam=1.-smoothstep(.02,.11,plate.x+.05*(grit-.5));
		float crack=1.-smoothstep(.0,.04,plate.x+.02*(grit-.5));
		vec3 clay=mix(vec3(.085,.052,.047),vec3(.21,.135,.115),speck*.6+grit*.4);
		vec3 salt=mix(vec3(.25,.215,.20),vec3(.50,.465,.44),moss*.5+grit*.5)*(.72+.45*plate.y);
		float cover=smoothstep(.30,.58,moss*.55+patch*.45+.14*plate.y)*(1.-.72*trail);
		vec3 ground=mix(clay,salt,cover);
		ground=mix(ground,vec3(.60,.57,.55)*(.7+.5*grit),seam*(1.-.6*trail)*.8);
		ground*=1.-.6*crack;
		// The badlands: layers of clay laid bare by old rain.
		float cut=smoothstep(.965,.86,up.y)*smoothstep(26.,40.,abs(p.x));
		float level=p.y*1.15+1.4*patch+.35*speck;
		float layer=fract(level);
		vec3 band=mix(vec3(.25,.125,.10),vec3(.36,.24,.20),step(.5,fract(level*.5)));
		band=mix(band,vec3(.42,.38,.35),smoothstep(.80,.9,layer)*(1.-smoothstep(.96,1.,layer)));
		ground=mix(ground,band*(.55+.6*moss+.25*grit),cut);
		// Tracks are trodden down to the red clay, dark and smooth.
		ground=mix(ground,vec3(.17,.105,.085)*(.7+.5*moss+.3*grit),paved*wild*.8);
		ALBEDO=mix(ALBEDO,ground*(.72+.42*shade),sand);
	}
	// Burnt earth north of the abbey: soot, pale ash and a few live embers.
	float burnt=smoothstep(-41.,-50.,p.z+patch*4.);
	float pale=smoothstep(.40,.62,moss*.6+patch*.4);
	vec3 soot=mix(vec3(.030,.026,.026),vec3(.17,.155,.15),pale)*(.6+.8*grit);
	// Out there the tracks are the pale part: feet and wind keep them clean.
	vec3 beaten=mix(ALBEDO*vec3(.62,.58,.60),vec3(.235,.205,.185)*(.62+.5*moss+.3*grit),wild);
	ALBEDO=mix(ALBEDO,mix(soot*(1.+.35*wild),beaten,paved),burnt);
	float vein=smoothstep(.035,.0,abs(speck-.5))*smoothstep(.56,.68,texture(grain,uv*.071+vec2(.2,.7)).r)*(1.-pale)*(1.-trail)*smoothstep(-172.,-154.,p.z);
	// Away from the road the fire lives only here and there, and on level ground.
	vein*=mix(1.,smoothstep(.50,.62,texture(grain,uv*.009+vec2(.37,.11)).r)*smoothstep(.86,.95,up.y),wild);
	EMISSION=vec3(1.,.24,.04)*vein*burnt*(.7+.3*sin(TIME*1.1+p.x*1.7+p.z));
	// Snow on the mountain in the west: whole on level ground, none on the walls.
	float frost=step(p.x,-334.)*smoothstep(50.,63.,p.y+patch*9.)*smoothstep(.58,.80,up.y+.16*(grit-.5));
	ALBEDO=mix(ALBEDO,vec3(.40,.44,.53)*(.75+.4*moss+.2*grit)*(1.-.42*trail),frost);
	// Water pools between the stones and along the wheel ruts.
	float rut=1.-smoothstep(.0,.34,abs(abs(p.x-.62*sin(p.z*.27))-.82));
	float wet=trail*(1.-.8*wild)*(1.-sand)*(1.-.75*burnt)*clamp((1.-smoothstep(.36,.56,patch+.2*high.b*worn+.06*grit))+.35*rut,0.,1.);
	ALBEDO*=1.-.52*wet;
	ROUGHNESS=mix(mix(relief.b,.92,sand),.07,wet*.92);
	SPECULAR=.4+.3*wet;
	vec2 tilt=(relief.xy*2.-1.)*(1.-.75*wet)*(1.-sand);
	NORMAL=normalize((VIEW_MATRIX*vec4(relieve(up,vec3(1.,0.,0.),vec3(0.,0.,1.),tilt,.95),0.)).xyz);
	// Lamps and walls: see pools.gd.
	vec2 pool=pooled(p);
	ALBEDO*=1.-.62*pool.y;
	EMISSION+=ALBEDO*POOL_LIGHT*pool.x*1.15;
	// What the lamps leave on the water, brighter the lower one looks.
	float skim=pow(1.-clamp(dot(normalize(VIEW),NORMAL),0.,1.),2.5);
	EMISSION+=vec3(1.,.40,.11)*wet*pool.x*(.10+.9*skim);
	EMISSION+=ALBEDO*echo_light(p);
}
