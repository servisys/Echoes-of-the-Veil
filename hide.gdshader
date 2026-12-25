shader_type spatial;
render_mode cull_back;
// Coat, leather and hair of the horse: colour from the mesh, sheen in its alpha.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 cast : source_color = vec3(1.);
varying vec3 root;
varying vec3 bent;
void vertex() {
	root = VERTEX;
	bent = NORMAL;
}
void fragment() {
	vec3 n = abs(bent);
	vec2 at = n.x>max(n.y,n.z) ? root.zy : (n.y>n.z ? root.xz : root.xy);
	float hair = texture(grain,at*vec2(2.3,5.1)).r;
	float cloud = texture(grain,at*.7).r;
	vec3 tint = COLOR.rgb*cast*(.62+.42*hair+.34*cloud);
	ALBEDO = tint;
	ROUGHNESS = clamp(COLOR.a+.22*(hair-.5),.05,1.);
	SPECULAR = .42;
	RIM = .5;
	RIM_TINT = .55;
	EMISSION = tint*vec3(.17,.18,.215);
}
