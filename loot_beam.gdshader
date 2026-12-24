shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec3 tint : source_color;
uniform bool pool;
uniform float power;
uniform float open;
void vertex(){
	if(!pool){
		vec3 side=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
		MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(side,0.),vec4(0.,1.,0.,0.),vec4(cross(side,vec3(0.,1.,0.)),0.),MODEL_MATRIX[3]);
	}
}
void fragment(){
	float light;
	if(pool){
		float r=length(UV-.5)*2.;
		float ring=exp(-pow((r-.62-.03*sin(TIME*2.))*13.,2.));
		light=(exp(-r*r*5.)*.75+ring*.4)*smoothstep(1.,.7,r);
	}else{
		float x=abs(UV.x-.5)*2.;
		float up=1.-UV.y;
		float mist=.8+.2*sin(up*17.-TIME*3.1)*sin(up*7.3+TIME*1.3);
		light=(exp(-x*x*190.)*1.1+exp(-x*x*16.)*.32*mist)*pow(1.-up,1.4)*smoothstep(1.,.75,x)*smoothstep(0.,.03,up);
		light*=smoothstep(0.,.25,open-up*.7);
	}
	light*=power*open;
	ALBEDO=mix(tint,vec3(1.),clamp(light-.55,0.,.6))*light;
	ALPHA=clamp(light,0.,1.);
}
