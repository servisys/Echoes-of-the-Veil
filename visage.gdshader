shader_type spatial;
// Skin of the sculpted heads, see hide() in visage.gd. The picture holds the
// colour and, in place of the alpha, how rough the skin is.
uniform sampler2D colour : source_color,filter_linear_mipmap;
uniform sampler2D relief : hint_normal,filter_linear_mipmap;
uniform vec3 tint = vec3(1.);

void fragment(){
	vec4 skin=texture(colour,UV);
	ALBEDO=skin.rgb*tint;
	ROUGHNESS=skin.a;
	SPECULAR=.45;
	NORMAL_MAP=texture(relief,UV).rgb;
	// The faint light of its own that the whole figure has.
	EMISSION=ALBEDO*vec3(.17,.18,.215);
}
void light(){
	// Blood carries the light a little way past the edge of the shadow.
	float facing=dot(NORMAL,LIGHT);
	vec3 wrap=clamp((vec3(facing)+vec3(.30,.16,.12))/vec3(1.30,1.16,1.12),0.,1.);
	vec3 got=LIGHT_COLOR*ATTENUATION;
	DIFFUSE_LIGHT+=wrap*got/PI;
	vec3 h=normalize(LIGHT+VIEW);
	float a=ROUGHNESS*ROUGHNESS;
	float d=max(dot(NORMAL,h),0.);
	float k=d*d*(a*a-1.)+1.;
	float shine=a*a/(PI*k*k)*.25*(.04+.96*pow(1.-max(dot(h,VIEW),0.),5.));
	// A cold edge parts the head from the dark behind.
	float edge=pow(1.-max(dot(NORMAL,VIEW),0.),4.)*.20;
	SPECULAR_LIGHT+=(shine+edge*ALBEDO*.5)*clamp(facing*1.4+.1,0.,1.)*got;
}
