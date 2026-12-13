shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float progress;
uniform float hollow;
void fragment(){
	vec2 p = UV*2.-1.;
	float d = length(p);
	if(d>1. || d<hollow){ discard; }
	float t = (d-hollow)/(1.-hollow);
	float edge = max(step(.966,d),step(d,hollow+.025)*step(.01,hollow));
	float wave = 1.-smoothstep(.005,.039,abs(t-progress));
	float marks = step(.87,d)*step(.89,cos(atan(p.y,p.x)*32.));
	ALBEDO = mix(vec3(.78,.024,.10),vec3(1.,.74,.19),max(wave,marks));
	ALPHA = clamp(.24+.23*step(t,progress)+wave+edge+marks,0.,1.);
}
