shader_type canvas_item;
render_mode unshaded;
// Mist over what nobody has walked yet. "known" is one texel for each cell.
uniform sampler2D known : filter_linear,repeat_disable;
// The part of the map on screen, in the coordinates of "known".
uniform vec2 from;
uniform vec2 span = vec2(1.);
uniform vec2 cells = vec2(18.,12.);
uniform float thick = .87;
float hash(vec2 p){ p=fract(p*vec2(.1031,.1030)); p+=dot(p,p.yx+33.33); return fract((p.x+p.y)*p.x); }
float cloud(vec2 p){
	vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void fragment(){
	vec2 at=from+UV*span;
	vec2 q=at*cells;
	float n=cloud(q*.9+vec2(TIME*.05,0.))*.5+cloud(q*2.1-vec2(TIME*.07,3.))*.3+cloud(q*4.7+7.)*.2;
	vec2 w=(vec2(n,cloud(q*1.3+19.))-.5)*1.1/cells;
	float k=texture(known,at+w).r;
	vec2 rim=step(vec2(0.),at)*step(at,vec2(1.));
	k*=rim.x*rim.y;
	float a=1.-smoothstep(.22,.74,k+(n-.5)*.25);
	COLOR=vec4(mix(vec3(.035,.032,.042),vec3(.115,.108,.122),n*n*1.5),a*thick);
}
