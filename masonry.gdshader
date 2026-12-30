shader_type spatial;
#include "res://echo_light.gdshaderinc"
#include "res://surfaces.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 world;
varying vec3 face;
varying flat float kind;
varying vec3 grain_at;
// Where the point lies on its own piece, which way that side faces and how
// large the piece is: worn corners and painted light follow from these.
varying vec3 spot;
varying vec3 side;
varying flat vec3 span;
varying flat float tone;
// Light of the lamps and shade of the walls, worked out once: see pools.gd.
#include "res://pools.gdshaderinc"

// Light that has bounced through the archive, worked out by art/bounce.py: a
// reading each metre, six deep, one for each way a side can face.
uniform sampler3D bounce : filter_linear,repeat_disable;
uniform float bounced = 0.;
vec3 bounce_at(vec3 p,vec3 n){
	vec3 at=(p+n*.55-vec3(-22.,0.,-1021.))/vec3(44.,17.,42.);
	float z=clamp(at.z*42.,.5,41.5);
	vec3 w=n*n;
	vec3 sum=textureLod(bounce,vec3(at.xy,((n.x>0.?0.:42.)+z)/252.),0.).rgb*w.x;
	sum+=textureLod(bounce,vec3(at.xy,((n.y>0.?84.:126.)+z)/252.),0.).rgb*w.y;
	return sum+textureLod(bounce,vec3(at.xy,((n.z>0.?168.:210.)+z)/252.),0.).rgb*w.z;
}

// 1 on the chipped border of a flat side, 0 inside it and on anything round.
float chipped(vec2 uv){
	vec3 a=abs(side);
	if(max(a.x,max(a.y,a.z))<.9995) return 0.;
	vec3 gap=(.5-abs(spot))*span+a*9.;
	float rim=min(gap.x,min(gap.y,gap.z));
	float least=min(span.x,min(span.y,span.z));
	float wide=clamp(.2*max(least,.12),.010,.055);
	float bite=texture(grain,uv*1.9).r;
	return 1.-smoothstep(wide*.25,wide*(.45+1.5*bite),rim);
}

void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	kind=INSTANCE_CUSTOM.x;
	// Lay the wood grain along the longest side of each beam.
	vec3 size=vec3(length(MODEL_MATRIX[0]),length(MODEL_MATRIX[1]),length(MODEL_MATRIX[2]));
	vec3 local=VERTEX*size;
	spot=VERTEX;
	side=NORMAL;
	span=size;
	tone=fract(sin(dot(MODEL_MATRIX[3].xyz,vec3(12.98,78.23,37.71)))*437.58);
	vec3 origin=MODEL_MATRIX[3].xyz;
	grain_at=size.x>max(size.y,size.z) ? vec3(local.y+local.z,local.x,0.) : (size.z>size.y ? vec3(local.x+local.y,local.z,1.) : vec3(local.x+local.z,local.y,2.));
	grain_at.xy+=vec2(dot(origin,vec3(.37,.71,.53)),dot(origin,vec3(.61,.23,.41)));
}

void fragment(){
	vec2 uv=abs(face.y)>.82 ? world.xz : vec2(abs(face.x)>abs(face.z)?world.z:world.x,world.y);
	float mottling=texture(grain,uv*.18).r;
	float fleck=texture(grain,uv*1.73).r;
	vec3 paint=COLOR.rgb*(.58+.52*mottling+.39*fleck);
	float chip=chipped(uv);
	if(kind>1.5){
		// Wax: pale, with the light of the wick inside the upper part.
		float up=spot.y+.5;
		ALBEDO=COLOR.rgb*(.55+.35*fleck);
		EMISSION=vec3(1.,.50,.18)*.55*up*up;
		ROUGHNESS=.5;
	}else if(kind>1.3){
		// Black iron: rust in the hollows, bare metal on the corners.
		float rust=smoothstep(.46,.66,mottling*.5+fleck*.5);
		ALBEDO=mix(vec3(.050,.052,.062),vec3(.20,.085,.035)*(.6+.7*fleck),rust*.75);
		ALBEDO=mix(ALBEDO,vec3(.34,.36,.40),chip*.8);
		METALLIC=mix(.65,.0,rust*.8);
		ROUGHNESS=mix(.42,.9,rust);
		SPECULAR=.6;
	}else if(kind>1.1){
		// Bone: ivory above, brown where it lies in the earth.
		float low=smoothstep(-.35,.8,normalize(face).y);
		float line=smoothstep(.52,.44,texture(grain,uv*vec2(3.7,1.1)).r);
		ALBEDO=mix(vec3(.115,.082,.058),COLOR.rgb*(.62+.42*fleck),low)*(1.-.35*line);
		ROUGHNESS=.72;
	}else if(kind>.02 && kind<=.08){
		// Dressed gravestones, .06, and the heaps of earth beside them, .04.
		vec3 n=normalize(face);
		vec3 t=abs(n.y)>.82 ? vec3(1.,0.,0.) : (abs(n.x)>abs(n.z)?vec3(0.,0.,1.):vec3(1.,0.,0.));
		vec3 b=abs(n.y)>.82 ? vec3(0.,0.,1.) : vec3(0.,1.,0.);
		bool slab=kind>.05;
		vec2 at=uv*(slab ? .55 : .5)+vec2(.31,.17);
		at.y=-at.y;
		vec3 relief=texture(surface_relief,vec3(at,slab ? 3. : 5.)).rgb;
		if(slab){
			float worn=texture(grain,uv*.7).r;
			float pit=texture(grain,uv*3.1).r;
			paint=COLOR.rgb*(.34+.75*worn+.35*pit);
			// Lichen above, soot climbing from the ground.
			paint=mix(paint,vec3(.25,.25,.19),smoothstep(.56,.70,texture(grain,uv*.41+.3).r)*.55);
			paint*=mix(.42,1.,smoothstep(.0,.85,world.y+.4*worn));
		}else{
			paint=texture(surface_color,vec3(at,5.)).rgb*vec3(.42,.37,.36)*(.6+.7*mottling);
		}
		// Trodden flags shine a little where feet and damp have smoothed them.
		float smooth_=slab ? smoothstep(.45,.7,texture(grain,uv*.13+.2).r)*smoothstep(.8,.95,n.y) : 0.;
		if(slab) paint=mix(paint,paint*2.3+vec3(.035,.037,.042),chip*.85);
		ALBEDO=paint*(.84+.32*tone)*(1.-.10*smooth_);
		ROUGHNESS=mix(.93,.42,smooth_);
		vec3 bent=relieve(n,t,-b,relief.xy*2.-1.,slab ? .8 : 1.);
		NORMAL=normalize((VIEW_MATRIX*vec4(bent,0.)).xyz);
	}else if(kind>.08){
		vec3 n=normalize(face);
		vec3 t=abs(n.y)>.82 ? vec3(1.,0.,0.) : (abs(n.x)>abs(n.z)?vec3(0.,0.,1.):vec3(1.,0.,0.));
		vec3 b=abs(n.y)>.82 ? vec3(0.,0.,1.) : vec3(0.,1.,0.);
		float layer=1.;
		vec2 at=uv*.36;
		float depth=1.;
		if(kind>.75){
			layer=4.;
			at=abs(n.y)>.82 ? uv*.42 : uv*vec2(.42,.56);
		}else if(kind>.45){
			layer=1.;
		}else if(kind>.15){
			layer=2.;
			at=grain_at.xy*vec2(1.5,.55);
			depth=.8;
		}else{
			layer=3.;
			at=uv*.3+vec2(.13,.4);
		}
		at.y=-at.y;
		vec3 relief=texture(surface_relief,vec3(at,layer)).rgb;
		vec2 tilt=relief.xy*2.-1.;
		if(kind>.15 && kind<=.45){tilt=grain_at.z<.5 ? tilt.yx : tilt;}
		paint=texture(surface_color,vec3(at,layer)).rgb;
		vec3 tint=COLOR.rgb/max(.05,dot(COLOR.rgb,vec3(.33)));
		paint*=mix(vec3(1.),tint,.42)*(layer==3.? .72 : (layer==2.? .85 : 1.));
		// Broad weathering breaks up the repeat, damp climbs from the ground.
		paint*=.66+.62*mottling;
		// Painted light: each piece a tone of its own, brighter towards the top,
		// a dark line and a pale chipped border at its corners.
		paint*=(.80+.40*tone)*mix(.80,1.16,abs(n.y)>.82 ? .8 : spot.y+.5);
		paint=mix(paint,paint*1.9+(layer==2. ? vec3(.045,.033,.022) : vec3(.040,.043,.050)),chip*(layer==4. ? .45 : .85));
		float damp=1.-smoothstep(.1,1.5,world.y+mottling);
		paint=mix(paint,paint*vec3(.5,.55,.42),damp*.7);
		ALBEDO=paint;
		// Rain lies in patches on whatever looks up.
		float rain=layer==1. || layer==4. ? smoothstep(.50,.66,texture(grain,uv*.21+.4).r)*smoothstep(.35,.8,n.y) : 0.;
		ALBEDO*=1.-.3*rain;
		ROUGHNESS=mix(mix(relief.b,.52,damp*.4+(layer==4.?.25:0.)),.16,rain*.85);
		SPECULAR=.45;
		vec3 bent=relieve(n,t,-b,vec2(tilt.x,tilt.y),depth);
		NORMAL=normalize((VIEW_MATRIX*vec4(bent,0.)).xyz);
	}else{
		float stain=texture(grain,uv*vec2(.82,.057)).r;
		paint=mix(paint,vec3(dot(paint,vec3(.27,.61,.12))),.29);
		paint*=.64+.46*stain+.16*(fleck-.5);
		ALBEDO=paint*mix(.35,1.,smoothstep(.0,1.8,world.y+.58*stain));
		ALBEDO=mix(ALBEDO,ALBEDO*1.9+vec3(.03),chip*.6);
		ROUGHNESS=.55+.35*stain;
	}
	vec2 pool=pooled(world);
	ALBEDO*=1.-.55*pool.y*(1.-smoothstep(.0,1.6,world.y));
	EMISSION+=ALBEDO*POOL_LIGHT*pool.x*.45;
	EMISSION+=ALBEDO*echo_light(world);
	if(bounced>0. && world.z<-970.){
		// The even light of everywhere makes room for the one that was followed.
		AO=.35;
		vec3 back=bounce_at(world,normalize(face))*bounced;
		// Edges close to a window would burn otherwise.
		EMISSION+=ALBEDO*back/(1.+.35*max(back.r,max(back.g,back.b)));
	}
}
