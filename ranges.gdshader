shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Mountains nobody reaches. Their feet are lost in the mist of cloudsea.gdshader.
varying float high;
void vertex(){
	high=(MODEL_MATRIX*vec4(VERTEX,1.)).y;
}
void fragment(){
	float ridge=dot(normalize(NORMAL),normalize(vec3(.6,.5,.3)));
	vec3 body=mix(vec3(.105,.066,.08),vec3(.135,.082,.09),smoothstep(-.2,.7,ridge));
	ALBEDO=mix(vec3(.258,.129,.116),body,smoothstep(2.,75.,high));
}
