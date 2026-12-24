shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, shadows_disabled, depth_draw_never;
// The ground under an Echo: a bright front runs outward, the veins it wakes
// go on glowing behind it, and motes rise where it has passed.
uniform sampler2D cracks : filter_linear_mipmap,repeat_enable;
uniform vec3 tint : source_color;
uniform vec3 second : source_color;
uniform float clock;
uniform float reach;
varying vec2 plane;
varying vec2 floor_pos;
varying vec4 spark;

// The same course as impact.gd extent().
float front(float t){
	float u=clamp((t-.09)/.48,0.,1.);
	return mix(.3,reach,u*(2.-u));
}
void vertex(){
	plane=VERTEX.xz*reach;
	floor_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
	spark=vec4(0.);
	if(COLOR.a>.5){
		float a=COLOR.r*TAU;
		float d=reach*mix(.12,1.,sqrt(COLOR.g));
		float u=1.-sqrt(max(0.,1.-(d-.3)/(reach-.3)));
		float life=(clock-.09-.48*u)/(.45+.5*COLOR.b);
		float on=step(0.,life)*step(life,1.);
		float ease=1.-(1.-life)*(1.-life);
		vec3 at=vec3(cos(a)*(d+.7*ease),.05+(.35+1.7*COLOR.b)*ease,sin(a)*(d+.7*ease));
		at.xz+=.1*sin(vec2(life*7.+COLOR.b*30.,life*6.+COLOR.r*30.));
		at+=MODEL_MATRIX[3].xyz;
		// Motes stretch along their rise while they are fast.
		vec2 corner=(UV*2.-1.)*vec2(.022,.022+.09*(1.-life))*on*(1.-life*life)*(.6+COLOR.b);
		at+=INV_VIEW_MATRIX[0].xyz*corner.x+vec3(0.,1.,0.)*corner.y;
		VERTEX=(inverse(MODEL_MATRIX)*vec4(at,1.)).xyz;
		spark=vec4(1.,UV*2.-1.,1.-life);
	}
}
void fragment(){
	if(spark.x>.5){
		float r=1.-clamp(length(spark.yz),0.,1.);
		ALBEDO=mix(tint,vec3(1.),r*r);
		ALPHA=r*1.6*spark.w;
	}else{
		float d=length(plane);
		if(d>reach) discard;
		float r=front(clock);
		vec4 broken=texture(cracks,floor_pos*.27);
		float cloud=texture(cracks,floor_pos*.13+.37).b;
		// The front is ragged, as if the ground resisted it.
		float gap=r+(cloud-.5)*.55-d;
		float passed=step(0.,gap);
		float fade=1.-smoothstep(.5,1.4,clock);
		float moving=1.-smoothstep(.45,.72,clock);
		float line=.8*exp(-abs(gap)*13.)+.3*exp(-abs(gap)*2.8);
		float trail=passed*exp(-gap*.62);
		// They wake everywhere, then live on only in a few places.
		float few=smoothstep(.42,.72,cloud);
		float veins=max(broken.r,broken.g*.4)*passed*(exp(-gap*1.15)*1.1+.55*few*exp(-gap*.2)+.07)*fade;
		// Two weaker rings follow, like a struck bell.
		float rings=exp(-abs(gap-1.05)*9.)*.36+exp(-abs(gap-1.95)*7.)*.2;
		float heart=exp(-d*1.5)*exp(-clock*7.)*1.6;
		float light=(line+rings)*moving*(.5+.8*cloud)+trail*.1*(.4+cloud)*fade+heart;
		vec3 hue=mix(tint,second,smoothstep(.35,.95,cloud)*.6);
		ALBEDO=mix(hue,vec3(1.),clamp(line*moving*.35+broken.r*trail*.25,0.,.6));
		ALPHA=clamp((light+veins)*(1.-smoothstep(.72,1.,d/reach+(cloud-.5)*.2)),0.,1.);
	}
}
