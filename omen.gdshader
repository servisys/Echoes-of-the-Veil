shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform sampler2D cracks : filter_linear_mipmap,repeat_enable;
uniform vec3 ember : source_color = vec3(1.,.29,.07);
uniform vec3 core : source_color = vec3(1.,.77,.42);
uniform float lane;
uniform vec2 axis;
uniform float threshold;
uniform bool in_chapel;
uniform vec4 slabs[7];
uniform float progress;
uniform float hollow;
uniform int pattern;
uniform bool perfect;
uniform bool frozen;
// 0 while the blow is coming, then up to 1 as the ground cools.
uniform float spent;
varying vec2 plane;
varying vec2 floor_pos;
varying vec3 spark;
varying float size;

// Distance in metres inside the struck area, negative outside it.
float depth_inside(vec2 p,float radius){
	float d=length(p);
	// 7 is a rectangle, its half sides in axis.
	if(pattern==7) return min(axis.x-abs(p.x),axis.y-abs(p.y))*radius;
	float inside=1.-d;
	if(hollow>.001) inside=min(inside,d-hollow);
	if(pattern==5 || pattern==6){
		float facing=dot(p,axis)/max(d,.0001)-threshold;
		inside=min(inside,(pattern==5 ? facing : -facing)*max(d,.03));
	}else if(pattern>=3){
		vec2 q=pattern==3 ? p : vec2(p.x-p.y,p.x+p.y)*.70710678;
		inside=min(inside,lane-min(abs(q.x),abs(q.y)));
	}
	return inside*radius;
}

void vertex(){
	size=length(MODEL_MATRIX[0].xyz);
	plane=VERTEX.xz;
	floor_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
	spark=vec3(0.);
	if(COLOR.a>.5){
		// An ember rises where the ground has already opened.
		float a=COLOR.r*TAU;
		vec2 p=vec2(cos(a),sin(a))*sqrt(mix(hollow*hollow,1.,COLOR.g));
		float life=fract(TIME*(.55+.5*COLOR.r)+COLOR.b);
		float on=step(.12,depth_inside(p,size))*smoothstep(0.,.15,progress*1.3-length(p))*sin(life*PI)*(1.-spent);
		vec3 at=(MODEL_MATRIX*vec4(p.x,0.,p.y,1.)).xyz;
		at.y+=life*(.5+1.1*COLOR.b)+spent*.8;
		at.xz+=.12*sin(vec2(TIME*2.3+COLOR.b*30.,TIME*1.9+COLOR.r*30.))*life;
		vec2 corner=(UV*2.-1.)*.035*on*(1.+progress);
		at+=INV_VIEW_MATRIX[0].xyz*corner.x+INV_VIEW_MATRIX[1].xyz*corner.y*1.7;
		VERTEX=(inverse(MODEL_MATRIX)*vec4(at,1.)).xyz;
		spark=vec3(1.,UV*2.-1.);
	}
}

void fragment(){
	vec3 hot=perfect ? vec3(1.,.97,.86) : core;
	vec3 low=ember;
	if(frozen){hot=vec3(.72,.95,1.);low=vec3(.12,.4,.75);}
	if(spark.x>.5){
		float r=1.-clamp(length(spark.yz),0.,1.);
		ALBEDO=mix(low,hot,r);
		ALPHA=r*r*1.4;
	}else{
		vec4 broken=texture(cracks,floor_pos*.29);
		float cloud=texture(cracks,floor_pos*.11+.37).b;
		float inside=depth_inside(plane,size)+(broken.b-.5)*.16;
		if(inside<0.) discard;
		if(in_chapel){
			bool on_floor=false;
			for(int i=0;i<7;i++){
				vec4 rect=slabs[i];
				if(all(greaterThanEqual(floor_pos,rect.xy)) && all(lessThan(floor_pos,rect.zw))) on_floor=true;
			}
			if(!on_floor) discard;
		}
		// The cracks run outward from the middle and fill the area early.
		float way=(length(plane)-hollow)/(1.-hollow);
		float open=smoothstep(way-.12,way+.2,progress*1.45+.08+(cloud-.5)*.3);
		float pulse=.86+.14*sin(TIME*9.+cloud*14.);
		float vein=max(broken.r,broken.g*.55*smoothstep(.35,.9,progress));
		float heat=vein*open*(.55+.6*progress)*pulse;
		// The border smoulders from the first moment: this is where to leave.
		float near=1.-smoothstep(0.,.55+.3*cloud,inside);
		float rim=near*(.18+.95*max(broken.r,broken.g*.8))+.5*(1.-smoothstep(0.,.13,inside))*smoothstep(.3,.7,broken.b+.25*sin(TIME*3.+cloud*20.));
		heat=max(heat,rim*pulse);
		// Glow of the fire below, only around the cracks and near the blow.
		heat+=open*progress*progress*.2*smoothstep(.45,.95,cloud);
		if(perfect) heat=heat*1.35+.06;
		float burst=exp(-spent*9.)*step(.0005,spent);
		heat=heat*(1.-smoothstep(.1,.85,spent))+burst*(.2+.3*cloud);
		float soot=(.42+.36*open)*(.7+.4*cloud)*smoothstep(0.,.3,inside)*(1.-smoothstep(.45,1.,spent));
		vec3 fire=mix(low*1.05,hot*1.15,smoothstep(.5,1.1,heat));
		ALBEDO=mix(vec3(.012,.008,.009),fire,smoothstep(.12,.55,heat));
		ALPHA=clamp(max(soot,smoothstep(.1,.7,heat)),0.,1.);
	}
}
