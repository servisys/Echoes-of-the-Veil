shader_type spatial;
render_mode cull_disabled;
#include "res://echo_light.gdshaderinc"
#include "res://surfaces.gdshaderinc"
// Weathered timber of the stranded ships. Vertex colour carries the salt that
// climbed the planks; the first axis of UV runs along each piece.
varying vec3 at;
varying vec3 face;
void vertex(){ at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; face=normalize(mat3(MODEL_MATRIX)*NORMAL); }
void fragment(){
	// Whatever stands between the eye and the hero thins out.
	float close=smoothstep(2.4,4.1,length(VERTEX));
	if(close<fract(52.9829189*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))) discard;
	vec3 where=vec3(UV.y*.62,UV.x*.33,2.);
	vec3 wood=texture(surface_color,where).rgb;
	vec3 low=texture(surface_relief,where).rgb;
	float bleach=smoothstep(.75,1.5,COLOR.g);
	float grey=dot(wood,vec3(.35,.45,.2));
	vec3 dry=mix(wood*vec3(1.05,1.,.98),vec3(grey)*vec3(1.5,1.47,1.42),.45);
	// Salt sits in the hollows and along the edges, thick near the ground.
	float crust=clamp(bleach*(.55+1.1*low.z),0.,1.);
	ALBEDO=mix(dry*COLOR.rgb*1.35,vec3(.62,.65,.67)*(.7+.5*grey),crust*.8);
	ROUGHNESS=mix(.86,.66,crust);
	SPECULAR=.3;
	vec3 n=FRONT_FACING ? face : -face;
	vec3 side=normalize(cross(n,vec3(.02,1.,.03)));
	NORMAL=normalize((VIEW_MATRIX*vec4(relieve(n,side,cross(side,n),low.xy*2.-1.,.8),0.)).xyz);
	EMISSION=ALBEDO*echo_light(at);
}
