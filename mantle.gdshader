shader_type spatial;
render_mode cull_disabled;
uniform sampler2D color_map : source_color,filter_linear_mipmap;
uniform sampler2D normal_map : hint_normal,filter_linear_mipmap;
uniform sampler2D orm_map : filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.);
uniform float dyed = 0.;
uniform float speed = 0.;
// Colour of the embers or frost creeping up from the hem.
uniform vec3 fringe : source_color = vec3(0.);
// Class of the wearer: it decides the hem, the border and the sign. -1 is plain.
uniform int cut = -1;
uniform vec3 trim : source_color = vec3(1.);
uniform sampler2D signs : filter_linear_mipmap;
uniform vec4 patch_ = vec4(0.,0.,1.,1.);
// How far the clothes underneath push the cloth.
uniform float clear = 0.;
varying float height;

// How far a point of the resting cloak lies above its hem.
float room(vec2 p){
	float x=abs(p.x);
	if(cut==0) return p.y-.42;
	if(cut==1) return p.y-.27-.05*abs(sin(p.x*18.));
	// Short on one side, long on the other.
	if(cut==2) return p.y-.72-.9*p.x-.05*abs(fract(p.x*9.)-.5);
	// Rounded leaves.
	if(cut==3) return p.y-.50-.12*(1.-sqrt(max(0.,1.-pow(2.*fract(p.x*6.+.5)-1.,2.))));
	// Two straight tails.
	if(cut==4) return min(p.y-.30,max(x-.055,p.y-.92));
	// Rags.
	if(cut==5) return p.y-.30-.42*pow(abs(fract(p.x*7.3+.31*sin(p.x*31.))-.5)*2.,2.)-.1*sin(p.x*47.);
	return 1.;
}

void vertex(){
	height=VERTEX.y;
	// Skinning runs first, so the sway follows the body. The hem moves most.
	float hem=1.-smoothstep(.25,1.35,VERTEX.y);
	float wave=sin(TIME*2.3+VERTEX.x*7.+VERTEX.y*3.)+.4*sin(TIME*5.1+VERTEX.x*13.);
	VERTEX.z-=hem*(.02+.026*wave+speed*(.34+.07*sin(TIME*9.+VERTEX.x*9.)));
	VERTEX.y+=hem*speed*(.12+.03*wave);
	// Clear the shoulder blades when an arm is raised.
	VERTEX.z-=.022*smoothstep(1.1,1.35,height);
	VERTEX.z-=clear*smoothstep(1.15,.45,height);
	VERTEX.x+=hem*.014*sin(TIME*1.9+VERTEX.y*4.);
}
void fragment(){
	float spare=room(UV2);
	if(spare<0.) discard;
	vec3 base=texture(color_map,UV).rgb;
	float value=dot(base,vec3(.6,.3,.1));
	ALBEDO=mix(base,cut<0 ? value*tint*1.5 : tint*(.22+2.6*value),dyed);
	float thread=0.;
	if(cut>=0){
		thread=smoothstep(.012,.018,spare)*smoothstep(.052,.046,spare)*(cut==5 ? .35 : 1.);
		vec2 q=(vec2(-UV2.x,.86-UV2.y)/vec2(.34)+.5);
		if(cut==2) q=(vec2(-UV2.x+.03,1.02-UV2.y)/vec2(.26)+.5);
		if(cut==4) q=(vec2(-UV2.x,1.10-UV2.y)/vec2(.26)+.5);
		if(all(greaterThan(q,vec2(.08)))&&all(lessThan(q,vec2(.92)))) thread=max(thread,textureLod(signs,patch_.xy+q*patch_.zw,1.).a*.95);
		ALBEDO=mix(ALBEDO,trim*(.55+.6*value),thread);
	}
	NORMAL_MAP=texture(normal_map,UV).rgb;
	ROUGHNESS=texture(orm_map,UV).g;
	BACKLIGHT=ALBEDO*.25;
	// A low glow along the torn hem with a few drifting sparks above it.
	float torn=height+.045*sin(UV.x*61.)+.03*sin(UV.x*143.);
	float edge=1.-smoothstep(.27,.46,torn);
	vec2 cell=vec2(UV.x*46.,height*52.-TIME*.8);
	float seed=fract(sin(dot(floor(cell),vec2(12.9,78.2)))*43758.5);
	float spark=step(.95,seed)*smoothstep(.45,.1,length(fract(cell)-.5))*(1.-smoothstep(.4,.85,torn));
	EMISSION=trim*thread*.10+fringe*(edge*edge*.55*(.8+.2*sin(TIME*2.+UV.x*25.))+spark*1.5);
}
