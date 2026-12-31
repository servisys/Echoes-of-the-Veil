shader_type spatial;
// Clothes of a class, see garb.gd. The pictures are pale, the vertex colour
// holds the dye of each zone and no alpha where the zone shines by itself.
uniform sampler2D color_map : source_color,filter_linear_mipmap;
uniform sampler2D normal_map : hint_normal,filter_linear_mipmap;
uniform sampler2D orm_map : filter_linear_mipmap;
// Woven cloth that repeats: relief in red and green, shade in blue.
uniform sampler2D weave : filter_linear_mipmap,repeat_enable;
// How often it repeats over the picture: more where the picture is spread wider
// on the body, or a thread is as thick as a finger and looks like a pixel.
uniform float threads = 70.;

// Under a cloak what lies on the back of the legs is taken nearer to the middle
// of the body, for the depth alone: it looks the same, but skirts and tails
// swung by a step no longer come through the cloak. Not the feet: taken away
// from who looks down on them, they would go under the ground.
uniform float under = 0.;

void vertex(){
	vec3 far=VERTEX;
	if(under>0.){
		vec3 eye=(inverse(MODELVIEW_MATRIX)*vec4(0.,0.,0.,1.)).xyz;
		vec3 way=VERTEX-eye;
		float back=max(0.,-VERTEX.z)*under*smoothstep(1.12,.98,VERTEX.y)*smoothstep(.12,.5,VERTEX.y)*smoothstep(0.,.35,-eye.z/max(length(eye),.001));
		// Along the line of sight, until it is that much nearer to the front.
		far+=way*back/max(way.z,.35*length(way));
	}
	// To be written in every case: a shader that names it gets no other.
	POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(far,1.);
}

// The sides of the picture as they lie on the bent surface. The tangents that
// come out of the bones in this renderer point the wrong way on part of the
// triangles, and light then breaks along every seam.
void frame(vec3 place,vec2 spot,vec3 up,out vec3 along,out vec3 across){
	vec3 p=dFdx(place);
	vec3 q=dFdy(place);
	vec2 a=dFdx(spot);
	vec2 b=dFdy(spot);
	float turn=a.x*b.y-b.x*a.y<0. ? -1. : 1.;
	along=(p*b.y-q*a.y)*turn;
	along-=up*dot(up,along);
	along/=max(length(along),1e-12);
	across=cross(up,along);
	across*=dot(across,(q*a.x-p*b.x)*turn)>0. ? -1. : 1.;
}

void fragment(){
	vec3 dye=COLOR.rgb;
	vec3 base=texture(color_map,UV).rgb*1.5;
	vec3 orm=texture(orm_map,UV).rgb;
	// Only what is rough and is not metal is cloth.
	float woven=smoothstep(.74,.86,orm.g)*(1.-orm.b);
	vec3 yarn=texture(weave,UV*threads).rgb;
	ALBEDO=base*dye*mix(1.,.45+yarn.b*1.05,woven);
	ROUGHNESS=orm.g;
	METALLIC=orm.b*.8;
	vec3 relief=texture(normal_map,UV).rgb;
	relief.xy+=(yarn.rg-.5)*.55*woven;
	vec3 along;
	vec3 across;
	frame(VERTEX,UV,NORMAL,along,across);
	TANGENT=along;
	BINORMAL=across;
	NORMAL_MAP=relief;
	RIM=.4;
	RIM_TINT=.5;
	// A faint light of its own, as on the rest of the figure.
	EMISSION=ALBEDO*vec3(.20,.21,.25)+dye*(1.-COLOR.a)*1.7;
}
