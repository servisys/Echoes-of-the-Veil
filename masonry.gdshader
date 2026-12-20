shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 world;
varying vec3 face;
varying flat float kind;

void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	kind=INSTANCE_CUSTOM.x;
}

void fragment(){
	vec2 uv=abs(face.y)>.82 ? world.xz : vec2(abs(face.x)>abs(face.z)?world.z:world.x,world.y);
	float mottling=texture(grain,uv*.18).r;
	float fleck=texture(grain,uv*1.73).r;
	vec3 paint=COLOR.rgb*(.58+.52*mottling+.39*fleck);
	if(kind>.75){
		// Split slate courses follow the roof slope.
		vec2 tile=vec2(world.z*2.15,world.y*3.48);
		tile.x+=floor(tile.y)*.5;
		vec2 f=fract(tile);
		float seam=min(min(f.x,1.-f.x),f.y);
		float grain_tile=texture(grain,floor(tile)*.14).r;
		paint*=mix(.45,1.0,smoothstep(.0,.065,seam))*(.84+grain_tile*.78-f.y*.33);
		paint+=vec3(.09,.12,.17)*(1.-smoothstep(.05,.17,f.y))*smoothstep(.01,.05,seam);
	}else if(kind>.45){
		vec2 blocks=uv*vec2(1.05,2.1)+.055*fleck;
		blocks.x+=floor(blocks.y)*.5;
		vec2 d=abs(fract(blocks)-.5);
		float joint=max(d.x,d.y);
		float mortar=smoothstep(.434,.49,joint);
		paint*=.71+.52*texture(grain,floor(blocks)*.22).r;
		paint+=vec3(.097)*(1.-smoothstep(.0,.064,abs(fract(blocks.y)-.9)));
		paint=mix(paint,paint*.38,mortar);
		paint=mix(paint,vec3(.16,.23,.09),smoothstep(.52,.84,mottling)*(1.-smoothstep(.0,2.6,world.y)));
	}else if(kind>.15){
		vec2 timber=uv*vec2(2.4,.15)+.025*mottling;
		float streak=texture(grain,timber).r;
		float ring=sin(184.*uv.x+streak*24.+fleck*1.8);
		paint*=1.+.11*ring*(1.-smoothstep(.2,2.,fwidth(uv.x)*184.));
		paint*=vec3(1.12,1.,.92)*(.53+.94*streak);
	}
	if(kind>.08 && kind<.15){
		// Crumbling lime exposes irregular brickwork near the sill.
		float wet=1.-smoothstep(.52,1.6,world.y+fleck*.21);
		float spall=1.-smoothstep(.32,.43,mottling+.21*fleck-.26*wet);
		vec2 bed=uv*vec2(2.45,5.6)+.047*fleck;
		bed.x+=floor(bed.y)*.5;
		vec2 q=abs(fract(bed)-.5);
		vec3 brick=vec3(.27,.16,.13)*(.53+texture(grain,floor(bed)*.17).r);
		brick*=1.-.62*smoothstep(.403,.475,max(q.x,q.y));
		paint=mix(paint*(.78+.26*fleck),brick,spall);
		paint*=1.-.32*wet;
	}
	float stain=texture(grain,uv*vec2(.82,.057)).r;
	paint=mix(paint,vec3(dot(paint,vec3(.27,.61,.12))),.29);
	paint*=.64+.46*stain+.16*(fleck-.5);
	ALBEDO=paint*mix(.35,1.,smoothstep(.0,1.8,world.y+.58*stain));
	ROUGHNESS=.55+.35*stain;
}
