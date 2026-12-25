shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
// One blade of light from the lighthouse: narrow at the lamp, lost far away.
void fragment(){
	float far=1.-UV.y;
	float wide=mix(.05,.5,far);
	float body=1.-smoothstep(0.,wide,abs(UV.x-.5));
	ALBEDO=vec3(1.,.80,.52)*body*body*pow(1.-far,1.6)*.34;
}
