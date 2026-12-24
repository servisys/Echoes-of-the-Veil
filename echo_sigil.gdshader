shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
// Red is the light of the facet, green the pulse of each piece.
uniform vec3 tint : source_color;
uniform float age;
uniform bool charged;
varying float own;
varying float tall;
void vertex() {
	// Every piece breaks out of the ground in its own moment.
	own=clamp(age-.1*COLOR.g,0.,1.);
	float lift=smoothstep(.04,.24,own);
	lift*=1.+.22*sin(clamp((own-.04)/.3,0.,1.)*PI);
	tall=VERTEX.y;
	VERTEX.y*=lift*(charged ? 1.4 : 1.);
	VERTEX.y-=.5*smoothstep(.6,1.,own);
}
void fragment() {
	float fade=smoothstep(.04,.14,own)*(1.-smoothstep(.55,.98,own));
	vec3 core=charged ? vec3(1.,.8,.38) : vec3(.92,.98,1.);
	// Glass: thin at the face, bright where it turns away from the eye.
	float rim=pow(1.-abs(dot(normalize(NORMAL),VIEW)),2.2);
	float root=exp(-max(0.,tall)*3.2);
	float light=COLOR.r*(.34+.5*root)+rim*.75;
	ALBEDO=mix(tint,core,clamp(rim*.6+root*.35+pow(COLOR.r,5.)*.25,0.,.9));
	ALPHA=clamp(fade*light,0.,1.);
}
