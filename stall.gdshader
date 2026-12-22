shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;

void fragment(){
	float patchiness=texture(grain,UV*.63).r;
	float speck=texture(grain,UV*4.1).r;
	vec3 base=COLOR.rgb;
	ROUGHNESS=.88;
	if(UV2.x<.5){
		float streak=texture(grain,UV*vec2(.31,4.7)+patchiness*.08).r;
		float rings=sin(270.*UV.y+streak*14.+patchiness*7.);
		base*=.48+.85*streak+.26*patchiness+.12*rings*(1.-smoothstep(.6,3.,fwidth(UV.y)*270.));
		base*=.63+.37*smoothstep(.04,.75,UV2.y);
		ROUGHNESS=.92-.26*streak;
	}else if(UV2.x<1.5){
		float seam=abs(fract(UV.x/.16)-.5);
		base*=.64+.48*patchiness+.23*speck-.13*(1.-smoothstep(.0,.038,seam));
		base=mix(base,vec3(.39,.29,.19),.23*(1.-smoothstep(1.94,2.23,UV2.y)));
	}else if(UV2.x<2.5){
		METALLIC=.66;
		ROUGHNESS=.27+.37*patchiness;
		base*=.58+.52*speck+.33*patchiness;
	}else{
		ROUGHNESS=.29+.21*speck;
		base*=.79+.31*patchiness;
	}
	ALBEDO=base;
}
