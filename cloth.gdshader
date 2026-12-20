shader_type spatial;
render_mode cull_disabled;
uniform int mantle = -1;
uniform float speed = 0.;
uniform int seal = -1;
void vertex(){
	float hem=smoothstep(.45,1.1,1.58-VERTEX.y);
	float flutter=sin(TIME*2.7+VERTEX.x*6.+VERTEX.y*3.);
	float trail=hem*speed;
	VERTEX.z+=hem*(.062+.065*flutter)+trail*(.32+.08*sin(TIME*9.+VERTEX.x*13.));
	VERTEX.y+=trail*(.13+.036*flutter);
	NORMAL.y+=trail*.45;
	VERTEX.x+=hem*.028*sin(TIME*2.2+VERTEX.y*2.);
}
void fragment(){
	vec2 panel=vec2(abs(UV.x),UV.y);
	float edge=abs(panel.x-.74);
	float stitch=abs(fract(panel.y*10.)-.5)*.10+edge;
	float hem=abs(panel.y-.807+.052*abs(fract(UV.x*3.)-.5));
	float ring=abs(length(vec2(UV.x*1.32,(UV.y-.405)*3.94))-.725);
	float trim=min(min(hem*3.,ring),min(edge,abs(stitch-.113)));
	float thread=1.-smoothstep(.013,.041,trim);
	thread*=1.-smoothstep(.81,.85,panel.y);
	vec3 gold=mix(vec3(.28,.155,.066),vec3(.78,.584,.319),.5+.5*sin(UV.x*14.+UV.y*1.6));
	vec3 cloth=COLOR.rgb;
	if(mantle>=2){
		float fold=.78+.22*sin(UV.x*14.+UV.y*1.6);
		float scallop=abs(fract(UV.x*2.5)-.5);
		float motif=mantle==2 ? scallop*.14 : .032*sin(UV.x*13.+UV.y*3.);
		float stripe=abs(UV.y-.68+motif);
		float stitch2=1.-smoothstep(.007,.02,stripe);
		vec3 dye=mantle==2 ? vec3(.32,.038,.016) : vec3(.016,.16,.28);
		cloth=dye*fold*(1.15-.4*UV.y);
		thread=max(thread,stitch2);
	}
	if(seal==1){
		gold=mix(vec3(.16,.42,.6),vec3(.75,1.,1.),.5+.5*cos(UV.x*9.));
	}
	if(seal>=0){
		float glint=.08+.035*sin(TIME*2.);
		EMISSION=gold*thread*glint;
	}
	// Curving twin borders and tarnished embroidery around the sun clasp.
	float arch=abs(length(vec2(UV.x,2.1*(UV.y-.365)))-.43);
	float filigree=abs(panel.x-.58-.053*sin(UV.y*42.));
	float cord=1.-smoothstep(.005,.017,min(arch,filigree));
	thread=max(thread,.64*cord*(1.-smoothstep(.61,.74,UV.y)));
	float weave=sin(UV.y*573.)*cos(UV.x*254.);
	float wear=.87+.05*sin(UV.y*239.)+.05*cos(UV.x*165.)+.06*weave;
	EMISSION+=cloth*vec3(.025,.02,.015)*(1.-.6*panel.y);
	ALBEDO=mix(cloth*wear,gold,thread*.73)*(.69+.32*smoothstep(.02,.45,panel.y))*(1.-.52*smoothstep(.68,1.,panel.y));
	ROUGHNESS=mix(.96,.5,thread);
	METALLIC=.32*thread;
}
