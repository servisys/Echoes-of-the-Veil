shader_type spatial;
render_mode unshaded,shadows_disabled;
// Water that has forgotten how to move: a mirror for the sky of the east. It
// wakes up when the hour does.
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform sampler2D chart : filter_linear,repeat_disable;
uniform float flow = 0.;
uniform vec3 low : source_color = vec3(.93,.60,.42);
uniform vec3 high : source_color = vec3(.42,.40,.56);
// Middle of the land, colour of the low light and of what the edge is made of.
uniform vec2 seat = vec2(0.,-2700.);
uniform vec3 glow = vec3(1.,.62,.32);
uniform vec3 bed = vec3(.30,.22,.17);
uniform vec3 foam = vec3(.55,.40,.30);
uniform vec3 deep : source_color = vec3(.10,.15,.20);
varying vec3 at;
void vertex(){ at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec2 p=at.xz;
	float slow=TIME*.02*flow;
	float broad=texture(grain,p*.017+vec2(slow,-slow*.6)).r;
	float fine=texture(grain,p*.15-vec2(slow*2.,slow)).r;
	float push=.05+.11*flow;
	vec3 n=normalize(vec3((broad-.5)*push+(fine-.5)*push*.6,1.,(fine-.5)*push));
	vec3 eye=normalize(CAMERA_POSITION_WORLD-at);
	vec3 back=reflect(-eye,n);
	float graze=pow(1.-clamp(dot(eye,n),0.,1.),2.2);
	vec3 sky=mix(low,high,smoothstep(.02,.55,back.y));
	// The road of the light, from the east.
	float sun=pow(max(0.,dot(back,normalize(vec3(1.,.09,-.12)))),30.);
	vec3 color=mix(deep*(.7+.5*broad),sky,.16+.72*graze)+glow*sun*.6;
	float height=texture(chart,((p-seat+vec2(220.,180.))/2.+.5)/vec2(221.,181.)).r;
	float edge=smoothstep(-1.1,-.58,height+.25*(broad-.5)+.12*(fine-.5));
	color=mix(color,mix(bed,color,.45),edge);
	color+=foam*smoothstep(.62,.72,texture(grain,p*.33+vec2(0.,slow*3.)).r)*edge*.35;
	float far=distance(CAMERA_POSITION_WORLD,at);
	ALBEDO=mix(color,low*.62,smoothstep(120.,330.,far));
}
