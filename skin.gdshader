shader_type spatial;
render_mode cull_back;
// Hide and tack of the animals made by art/ready.py: colour from a picture.
// "cast" lightens or tints it; a coat of its own keeps only how light the
// picture is and goes from "deep" through "middle" to "bright".
uniform sampler2D skin : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform vec3 cast : source_color = vec3(1.);
uniform float dyed = 0.;
// How light the picture is on the whole.
// Pictures arrive here as they are stored, not as light.
uniform float usual = .3;
uniform vec3 deep : source_color = vec3(0.);
uniform vec3 middle : source_color = vec3(.5);
uniform vec3 bright : source_color = vec3(1.);
// Lower legs and muzzle (red of the mesh) and horns (green of it).
uniform vec3 sock : source_color = vec3(0.);
uniform float socks = 0.;
uniform float horned = 0.;
uniform vec3 horn_deep : source_color = vec3(.1);
uniform vec3 horn : source_color = vec3(.5);
uniform vec3 horn_bright : source_color = vec3(1.);
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float fur = 1.;
// Bones have no picture: only the light that reaches them (blue).
uniform float bone = 0.;
// Stripes and dapples in the first and third channel, over a hide without its
// own marks.
uniform sampler2D figure : repeat_enable, filter_linear_mipmap, hint_default_black;
uniform int pattern = 0;
uniform vec3 mark : source_color = vec3(0.);
uniform float rough = .62;
uniform float metal = 0.;
void fragment() {
	vec3 base = mix(pattern==1 ? textureLod(skin,UV,mix(4.7,3.3,smoothstep(1.02,1.2,-UV2.x))).rgb : texture(skin,UV).rgb,vec3(1.),bone);
	float shade = mix(1.,COLOR.b,step(.001,fur+bone));
	float hair = texture(grain,UV*vec2(17.,41.)).r;
	float light = dot(base,vec3(.2126,.7152,.0722))/usual;
	if (bone>.5) {
		light = 1.25*shade*shade;
	}
	if (dyed>.5) {
		float t = light;
		vec3 low = mix(deep,middle,smoothstep(.12,1.,t));
		base = mix(low,bright,smoothstep(1.05,1.9,t));
	}
	if (pattern>0) {
		vec2 at = vec2(UV2.x,1.-UV2.y);
		float leg = 1.-smoothstep(.72,.9,at.y);
		float ink = (1.-COLOR.g)*(pattern==1 ? (1.-.35*smoothstep(1.05,1.25,-at.x))*mix(texture(figure,at*vec2(1.1,.8)).r,texture(figure,vec2(at.y*1.9,at.x*.7)).r,leg) : texture(figure,at*1.1).b*smoothstep(.75,1.05,at.y));
		base = mix(base,mark*(.5+.5*smoothstep(0.,.8,light)),ink*(pattern==1 ? 1.-.5*smoothstep(1.3,2.,light) : .8));
	}
	base *= cast;
	base = mix(base,sock*(.6+.4*min(light,2.)),COLOR.r*socks*step(.001,fur));
	if (horned>.5) {
		vec3 tine = mix(mix(horn_deep,horn,smoothstep(.1,.9,light)),horn_bright,smoothstep(.9,2.4,light));
		base = mix(base,tine,COLOR.g);
	}
	base *= mix(1.,mix(.8,.62,bone)+mix(.4,.76,bone)*hair,fur)*(.45+.55*shade);
	NORMAL_MAP = texture(relief,UV).rgb;
	ALBEDO = base;
	ROUGHNESS = clamp(rough+.3*fur*(hair-.5),.05,1.);
	METALLIC = metal;
	SPECULAR = .42;
	RIM = .35;
	RIM_TINT = .6;
	EMISSION = base*vec3(.17,.18,.215);
}
