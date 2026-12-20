shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float lane;
uniform vec2 axis;
uniform float threshold;
varying vec2 plane;
varying vec2 floor_pos;
uniform bool in_chapel;
uniform vec4 slabs[7];
void vertex(){
	plane=VERTEX.xz;
	floor_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
uniform float progress;
uniform float hollow;
uniform int pattern;
uniform bool perfect;
uniform bool frozen;

float line(float dist,float width){
	return 1.-smoothstep(width,width+.009,abs(dist));
}
void fragment(){
	vec2 p=UV*2.-1.;
	float d=length(p);
	if(d>1. || d<hollow){ discard; }
	if(in_chapel){
		bool on_floor=false;
		for(int i=0;i<7;i++){
			vec4 rect=slabs[i];
			if(all(greaterThanEqual(floor_pos,rect.xy)) && all(lessThan(floor_pos,rect.zw))) on_floor=true;
		}
		if(!on_floor) discard;
	}
	float t=(d-hollow)/(1.-hollow);
	float a=atan(p.y,p.x+.00001);
	float edge=max(step(.968,d),step(d,hollow+.025)*step(.01,hollow));
	float wave=line(t-progress,.018);
	float mark=0.;
	if(pattern==5 || pattern==6){
		float facing=dot(plane,axis)/max(d,.00001);
		if(d>=.0001111111 && ((pattern==5 && facing<threshold) || (pattern==6 && facing>=threshold))){discard;}
		edge=max(edge,line((facing-threshold)*d,.01));
		mark=line(fract(d*4.-progress)-.5,.04)*step(.12,d);
	}else if(pattern>=3){
		vec2 axes=pattern==3 ? p : vec2(p.x-p.y,p.x+p.y)*.70710678;
		float gap=min(abs(axes.x),abs(axes.y));
		if(gap>lane){discard;}
		edge=max(edge,step(lane-.018,gap));
		mark=line(gap-.045,.009)*step(.45,fract(d*8.-progress*3.));
	}else if(pattern==0){
		// Broken sun with twelve widening rays.
		float tooth=abs(fract(a*1.90986)-.5);
		mark=line(d-.64-.48*tooth,.015);
		mark=max(mark,line(tooth,.038)*step(.42,d)*step(d,.87));
	}else if(pattern==1){
		// Two interlaced squares inscribe the rune.
		vec2 q=abs(p);
		float frame=max(q.x,q.y);
		float tilt=(q.x+q.y)*.707107;
		mark=max(line(frame-.61,.013),line(tilt-.61,.013));
		mark=max(mark,line(d-.41,.014));
	}else{
		// Point the chevrons inward, leaving the eye of the ring clear.
		float tooth=abs(fract(a*2.54648)-.5);
		mark=line(t-.22-.55*tooth,.027)*step(tooth,.34);
		mark=max(mark,line(t-.69,.012));
	}
	float trim=max(edge,max(mark,wave));
	vec3 ink=pattern==1 ? vec3(.79,.045,.36) : vec3(.80,.038,.09);
	vec3 gold=perfect ? vec3(1.,.98,.72) : vec3(1.,.59,.15);
	if(frozen){ink=vec3(.18,.22,.52);gold=vec3(.47,.86,1.);}
	ALBEDO=mix(ink,gold,trim);
	ALPHA=clamp(.24+.23*step(t,progress)+trim,0.,1.);
}
