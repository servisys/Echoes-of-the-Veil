shader_type spatial;
// Skin of the sculpted heads, see skin() in visage.gd. Blue of the relief,
// that follows from red and green, holds how rough the skin is: beside the
// colour, as an alpha, it took twice the memory.
uniform sampler2D colour : source_color,filter_linear_mipmap;
uniform sampler2D relief : filter_linear_mipmap;
uniform vec3 tint = vec3(1.);
uniform float fade = 0.;

void fragment(){
	vec3 skin=texture(colour,UV).rgb;
	vec3 bent=texture(relief,UV).rgb;
	ALBEDO=mix(skin,vec3(dot(skin,vec3(.45,.45,.10))),fade)*tint;
	ROUGHNESS=bent.b;
	SPECULAR=.45;
	NORMAL_MAP=vec3(bent.xy,1.);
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
