shader_type spatial;
render_mode unshaded;
#include "res://crystal.gdshaderinc"
uniform vec3 tint : source_color = vec3(1.);
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	ALBEDO=crystal(tint,VERTEX,world,(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz);
}
