shader_type spatial;
#include "res://echo_light.gdshaderinc"
#include "res://surfaces.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 world;
varying vec3 face;
varying flat float kind;
varying vec3 grain_at;

void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	kind=INSTANCE_CUSTOM.x;
	// Lay the wood grain along the longest side of each beam.
	vec3 size=vec3(length(MODEL_MATRIX[0]),length(MODEL_MATRIX[1]),length(MODEL_MATRIX[2]));
	vec3 local=VERTEX*size;
	vec3 origin=MODEL_MATRIX[3].xyz;
	grain_at=size.x>max(size.y,size.z) ? vec3(local.y+local.z,local.x,0.) : (size.z>size.y ? vec3(local.x+local.y,local.z,1.) : vec3(local.x+local.z,local.y,2.));
	grain_at.xy+=vec2(dot(origin,vec3(.37,.71,.53)),dot(origin,vec3(.61,.23,.41)));
}

void fragment(){
	vec2 uv=abs(face.y)>.82 ? world.xz : vec2(abs(face.x)>abs(face.z)?world.z:world.x,world.y);
	float mottling=texture(grain,uv*.18).r;
	float fleck=texture(grain,uv*1.73).r;
	vec3 paint=COLOR.rgb*(.58+.52*mottling+.39*fleck);
	if(kind>.02 && kind<=.08){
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
		ALBEDO=paint;
		ROUGHNESS=.93;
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
		float damp=1.-smoothstep(.1,1.5,world.y+mottling);
		paint=mix(paint,paint*vec3(.5,.55,.42),damp*.7);
		ALBEDO=paint;
		ROUGHNESS=mix(relief.b,.52,damp*.4+(layer==4.?.25:0.));
		SPECULAR=.45;
		vec3 bent=relieve(n,t,-b,vec2(tilt.x,tilt.y),depth);
		NORMAL=normalize((VIEW_MATRIX*vec4(bent,0.)).xyz);
	}else{
		float stain=texture(grain,uv*vec2(.82,.057)).r;
		paint=mix(paint,vec3(dot(paint,vec3(.27,.61,.12))),.29);
		paint*=.64+.46*stain+.16*(fleck-.5);
		ALBEDO=paint*mix(.35,1.,smoothstep(.0,1.8,world.y+.58*stain));
		ROUGHNESS=.55+.35*stain;
	}
	EMISSION+=ALBEDO*echo_light(world);
}
