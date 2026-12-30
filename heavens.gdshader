shader_type sky;
uniform bool beyond;
// 0 the eclipse, then the three endings: open Veil, clear night, dawn.
uniform int age;
// The eastern shore: 1 the hour before dawn, 2 the sun, 3 the hour kept for ever, 4 a morning like any other.
uniform int hour;
// 5: the newer lands say their own colours. Stars, a silk of light, the disc
// of a sun or moon, how much cloud.
uniform vec3 far_low;
uniform vec3 far_mid;
uniform vec3 far_top;
uniform vec3 far_silk = vec3(.10,.62,.42);
uniform vec3 far_way = vec3(1.,.4,-.3);
uniform vec4 far_signs;
// Living Valbruma: how much of the day is up there, and how low its sun is.
uniform float daylight = 0.;
uniform float ember = 0.;
uniform sampler2D grain : repeat_enable, filter_linear;
void sky(){
	float h=max(.01,EYEDIR.y);
	vec2 uv=EYEDIR.xz*.043/(h+.08);
	float n=texture(grain,uv).r*.68+texture(grain,uv*2.4).r*.22+texture(grain,uv*6.).r*.10;
	// Clouds stretch into streaks at the horizon, so calm them there.
	n=mix(.46,n,smoothstep(.015,.13,EYEDIR.y));
	vec3 blue=mix(vec3(.185,.135,.158),vec3(.022,.029,.062),smoothstep(.0,.48,h));
	vec3 cloud=mix(vec3(.105,.112,.150),vec3(.024,.027,.044),smoothstep(.42,.64,n));
	COLOR=mix(blue,cloud,smoothstep(.43,.51,n)*smoothstep(.01,.12,h));
	// A broken bank of cloud catches the last copper light in the west.
	float light=pow(max(0.,dot(EYEDIR,normalize(vec3(-.44,.14,-1.)))),20.);
	COLOR+=vec3(.62,.125,.040)*light*smoothstep(.34,.55,1.-n);
	COLOR*=.75+.39*mix(.5,texture(grain,uv*4.).r,smoothstep(.015,.13,EYEDIR.y));
	// An eclipsed ember behind torn layers of cloud.
	float disc=length(EYEDIR-normalize(vec3(-.44,.14,-1.)));
	float crown=exp(-abs(disc-.066)*215.)+.32*exp(-disc*10.);
	COLOR=mix(COLOR,vec3(.026,.019,.03),1.-smoothstep(.058,.066,disc));
	COLOR+=vec3(1.7,.46,.11)*crown*smoothstep(.29,.62,1.-n);
	if(age==1){
		float silk=.32+.13*sin(5.*EYEDIR.x+3.*EYEDIR.z+n*4.);
		float veil=exp(-abs(h-silk)*8.)*smoothstep(.3,.6,n);
		COLOR=COLOR*vec3(.55,.8,.95)+vec3(.05,.52,.46)*veil+vec3(.03,.07,.08);
	}else if(age==2){
		vec3 night=mix(vec3(.10,.135,.235),vec3(.012,.018,.052),smoothstep(0.,.55,h));
		vec2 cell=EYEDIR.xz/(h+.25)*46.;
		vec2 at=floor(cell);
		float pick=fract(sin(dot(at,vec2(127.1,311.7)))*43758.5);
		vec2 away=fract(cell)-.5-.3*vec2(fract(pick*57.),fract(pick*91.))+.15;
		float star=step(.93,pick)*exp(-dot(away,away)*90.)*(.4+fract(pick*331.));
		COLOR=night+vec3(.8,.88,1.)*star*smoothstep(.04,.2,h)+cloud*.5*smoothstep(.55,.7,n)*(1.-h);
	}else if(age==3){
		vec3 dawn=mix(vec3(.86,.47,.24),vec3(.17,.22,.36),smoothstep(0.,.5,h));
		float sun=pow(max(0.,dot(EYEDIR,normalize(vec3(-.44,.14,-1.)))),18.);
		COLOR=mix(dawn,mix(vec3(.44,.29,.27),vec3(.94,.6,.34),light+.25*(1.-h)),smoothstep(.45,.62,n)*.8*smoothstep(.01,.12,h));
		COLOR+=vec3(1.,.62,.26)*sun*.75;
	}
	if(daylight>0.&&hour==0&&!beyond){
		// An overcast day: the sun is a stain behind the wool, never blue.
		vec3 day=mix(mix(vec3(.36,.36,.39),vec3(.47,.33,.26),ember),vec3(.115,.135,.18),smoothstep(0.,.5,h));
		vec3 wool=mix(vec3(.30,.31,.34),vec3(.41,.29,.23),ember*(1.-h));
		day=mix(day,wool,smoothstep(.42,.66,n)*.7*smoothstep(.01,.12,h));
		day+=mix(vec3(.30,.29,.26),vec3(.62,.27,.09),ember)*light*(.4+.6*(1.-n));
		COLOR=mix(COLOR,day,daylight);
	}
	if(hour==5){
		vec3 disc_at=normalize(far_way);
		float near_disc=max(0.,dot(EYEDIR,disc_at));
		vec3 air=mix(mix(far_low,far_mid,smoothstep(0.,.25,h)),far_top,smoothstep(.16,.8,h));
		float bank=smoothstep(.62-.22*far_signs.w,.80-.18*far_signs.w,n)*smoothstep(.015,.14,h)*far_signs.w;
		vec2 cell=EYEDIR.xz/(h+.25)*46.;
		vec2 at=floor(cell);
		float pick=fract(sin(dot(at,vec2(127.1,311.7)))*43758.5);
		vec2 away=fract(cell)-.5-.3*vec2(fract(pick*57.),fract(pick*91.))+.15;
		COLOR=air+vec3(.85,.9,1.)*far_signs.x*step(.92,pick)*exp(-dot(away,away)*90.)*(.3+fract(pick*331.))*smoothstep(.08,.3,h);
		// Curtains that hang and slowly fold.
		float fold=sin(EYEDIR.x*5.+TIME*.05)*.10+sin(EYEDIR.z*7.-TIME*.037+n*3.)*.07;
		float rays=.55+.45*texture(grain,vec2(atan(EYEDIR.x,EYEDIR.z)*2.4+TIME*.004,.3)).r;
		float veil=exp(-abs(h-.34-fold)*7.)*rays;
		COLOR+=far_signs.y*veil*mix(far_silk,far_silk.zxy,smoothstep(.3,.75,h));
		COLOR=mix(COLOR,mix(air*.8,far_low*1.12,.35),bank*.8);
		COLOR+=far_signs.z*mix(far_low,vec3(1.),.45)*(smoothstep(.9982,.9990,near_disc)*1.3+.35*pow(near_disc,140.))*(1.-.7*bank);
	}else if(hour>0){
		vec3 east=normalize(vec3(1.,hour==2 ? .13 : (hour==4 ? .3 : .015),-.12));
		float near_sun=max(0.,dot(EYEDIR,east));
		vec3 low=hour==2 ? vec3(1.,.66,.34) : (hour==3 ? vec3(.62,.34,.46) : (hour==4 ? vec3(.80,.74,.66) : vec3(.88,.50,.36)));
		vec3 mid=hour==2 ? vec3(.62,.56,.56) : (hour==3 ? vec3(.24,.17,.34) : (hour==4 ? vec3(.50,.61,.72) : vec3(.46,.33,.42)));
		vec3 top=hour==2 ? vec3(.24,.36,.55) : (hour==3 ? vec3(.045,.05,.15) : (hour==4 ? vec3(.20,.37,.60) : vec3(.13,.15,.27)));
		vec3 air=mix(mix(low,mid,smoothstep(0.,.22,h)),top,smoothstep(.14,.75,h));
		// Away from the east the night has not quite left.
		air*=mix(hour==4 ? .85 : .62,1.05,smoothstep(-.7,.8,dot(EYEDIR,east)));
		float bank=smoothstep(.45,.62,n)*smoothstep(.015,.14,h);
		vec3 wool=mix(air*.72,low*1.15,.25+.7*pow(near_sun,3.));
		COLOR=mix(air,wool,bank*.75)+low*pow(near_sun,22.)*.55;
		if(hour==2||hour==4) COLOR+=vec3(1.,.86,.62)*(smoothstep(.9985,.9992,near_sun)*1.4+.4*pow(near_sun,180.));
		else{
			vec2 cell=EYEDIR.xz/(h+.25)*46.;
			vec2 at=floor(cell);
			float pick=fract(sin(dot(at,vec2(127.1,311.7)))*43758.5);
			vec2 away=fract(cell)-.5-.3*vec2(fract(pick*57.),fract(pick*91.))+.15;
			COLOR+=vec3(.9,.88,1.)*step(hour==3 ? .90 : .95,pick)*exp(-dot(away,away)*90.)*(.3+fract(pick*331.))*smoothstep(.25,.6,h)*(1.-bank);
		}
	}
	if(beyond){
		vec3 night=mix(vec3(.095,.12,.25),vec3(.014,.019,.082),smoothstep(.0,.54,h));
		float silk=sin(7.*EYEDIR.x+4.*EYEDIR.z+n*4.)*.14+.3;
		float veil=exp(-abs(h-silk)*9.)*smoothstep(.33,.64,n);
		COLOR=night+vec3(.055,.74,.62)*veil+vec3(.21,.105,.35)*n*n;
	}
}
