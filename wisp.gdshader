shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
// A light of the other side: a drifting flame, or a tall ray over the body.
uniform vec3 tint : source_color = vec3(1.,.8,.45);
uniform bool ray;
void vertex(){
	vec3 at=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;
	vec3 side=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
	float wide=length(MODEL_MATRIX[0].xyz),tall=length(MODEL_MATRIX[1].xyz);
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(side*wide,0.),vec4(0.,tall,0.,0.),vec4(cross(side,vec3(0.,1.,0.)),0.),vec4(at,1.));
}
void fragment(){
	vec2 p=UV*2.-1.;
	float a;
	vec3 c=tint;
	if(ray){
		a=exp(-p.x*p.x*(14.+5.*sin(TIME*1.3+UV.y*7.)))*smoothstep(0.,.55,UV.y)*(.55+.45*smoothstep(1.,.8,UV.y));
		a=a*.55+.25*exp(-abs(p.x)*22.)*UV.y;
	}else{
		// Narrow and swaying above, round below.
		p.x+=.16*sin(TIME*3.1+p.y*3.)*(1.-UV.y);
		float w=mix(.10,.42,smoothstep(0.,.78,UV.y));
		float d=length(vec2(p.x/w,(p.y-.28)/(p.y<.28 ? 1.15 : .52)));
		a=exp(-d*d*2.6)*1.1+.34*exp(-dot(p-vec2(0.,.25),p-vec2(0.,.25))*5.);
		c=mix(tint,vec3(1.),smoothstep(.55,1.15,a));
		a*=smoothstep(1.,.75,length(p));
	}
	ALBEDO=c;
	ALPHA=clamp(a,0.,1.);
}
