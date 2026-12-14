shader_type spatial;
render_mode unshaded, depth_draw_never, world_vertex_coords, fog_disabled;

void vertex(){
	// Match the two slopes built in Observatory.floor_mesh.
	if (VERTEX.z > 38.5 && VERTEX.z < 61.5 && VERTEX.x > 13.) {
		VERTEX.y = .024 + 3.*clamp((VERTEX.x-13.)/11.,0.,1.)
			+ 5.*clamp((VERTEX.x-28.)/14.,0.,1.);
	}
}

void fragment(){
	vec2 p = (UV-.5)*2.;
	float body = 1.-smoothstep(.0,1.,dot(p,p));
	vec2 boot = vec2(abs(p.x)-.2,p.y+.04)*vec2(3.2,2.);
	float feet = 1.-smoothstep(.0,1.,dot(boot,boot));
	ALBEDO = vec3(.01,.012,.04);
	ALPHA = .39*body*body+.39*feet;
}
