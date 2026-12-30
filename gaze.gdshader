shader_type spatial;
// Eyes of an animal: white of the mesh takes the colour, black is the pupil.
// A mesh with dark eyes glows faintly all over.
uniform vec3 tint : source_color = vec3(1.,.8,.3);
void fragment() {
	float iris = COLOR.r;
	ALBEDO = tint*iris*.6;
	ROUGHNESS = .08;
	SPECULAR = .7;
	EMISSION = tint*(iris*.75+.12*step(iris,.02)*step(.0005,iris));
}
