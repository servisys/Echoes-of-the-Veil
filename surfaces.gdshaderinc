// Shared material layers. 0 cobbles, 1 rubble wall, 2 timber, 3 plaster, 4 slate, 5 forest floor.
uniform sampler2DArray surface_color : source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2DArray surface_relief : repeat_enable,filter_linear_mipmap;

// Tilt the geometric normal by a relief sample laid along two world axes.
vec3 relieve(vec3 n,vec3 t,vec3 b,vec2 tilt,float strength){
	return normalize(n+(t*tilt.x+b*tilt.y)*strength);
}
