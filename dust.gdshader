shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
// Dust, or cinders, in the air around the eye. One cloud follows the camera:
// a grain that is left behind comes back on the other side. See air.gd.
uniform vec3 tint : source_color = vec3(.62,.72,.95);
uniform float strength = 1.;
// 0 dust that floats, 1 cinders that rise.
uniform float fire = 0.;
const vec3 ROOM = vec3(18.,7.,18.);
varying float seen;
varying flat float own;
void vertex(){
	vec3 seat=MODEL_MATRIX[3].xyz;
	own=fract(seat.x*7.13+seat.z*3.71);
	vec3 drift=vec3(.16*sin(TIME*.31+own*40.),mix(-.05,.55,fire)*TIME*(.5+own)+.12*sin(TIME*.5+own*70.),.11*TIME*(own-.3));
	vec3 eye=CAMERA_POSITION_WORLD;
	vec3 at=eye+mod(seat+drift-eye+ROOM*.5,ROOM)-ROOM*.5;
	vec4 view=VIEW_MATRIX*vec4(at,1.);
	float far=-view.z;
	// Never against the lens, never at the walls of its own box.
	seen=smoothstep(1.2,3.,far)*(1.-smoothstep(6.,8.8,length(at.xz-eye.xz)));
	seen*=.35+.65*pow(.5+.5*sin(TIME*(.7+own)+own*60.),2.);
	view.xy+=VERTEX.xy*mix(.026,.044,fract(own*17.))*mix(1.,.8,fire);
	POSITION=PROJECTION_MATRIX*view;
}
void fragment(){
	float r=length(UV-.5)*2.;
	float soft=max(0.,1.-r);
	ALBEDO=tint*soft*soft*seen*strength*mix(.55,2.2,fire);
}
