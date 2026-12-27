shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;
// A blade of light from a window or through the trees. It turns around its own
// length towards the eye, so that one card is enough; dust swims in it.
uniform vec3 tint : source_color = vec3(.35,.55,.8);
uniform float strength = 1.;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 at;
varying float near_;
void vertex(){
	vec3 foot=MODEL_MATRIX[3].xyz;
	vec3 along=MODEL_MATRIX[1].xyz;
	vec3 middle=foot+along*VERTEX.y;
	vec3 side=normalize(cross(along,CAMERA_POSITION_WORLD-middle));
	// Wider at the end that touches the ground.
	float wide=length(MODEL_MATRIX[0].xyz)*mix(1.35,.75,VERTEX.y+.5);
	vec3 p=middle+side*VERTEX.x*wide;
	at=UV;
	near_=smoothstep(1.,5.,distance(p,CAMERA_POSITION_WORLD))*(1.-smoothstep(38.,60.,distance(p,CAMERA_POSITION_WORLD)));
	POSITION=PROJECTION_MATRIX*(VIEW_MATRIX*vec4(p,1.));
}
void fragment(){
	float across=1.-abs(at.x-.5)*2.;
	float body=smoothstep(0.,.75,across);
	float streak=.55+.75*texture(grain,vec2(at.x*.9+TIME*.004,.3+TIME*.006)).r;
	float dust=.62+.6*texture(grain,vec2(at.x*.5+TIME*.008,at.y*.9-TIME*.014)).r;
	// Full at the window, lost before the ground.
	float length_=smoothstep(1.,.45,at.y)*smoothstep(0.,.05,at.y);
	ALBEDO=tint*body*body*streak*dust*length_*near_*strength;
}
