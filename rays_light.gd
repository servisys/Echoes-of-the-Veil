extends CompositorEffect

# Light that travels: for every point of the picture rays leave towards the
# world, bounce on what they meet and bring back its colour, the glow of a
# window, the sky. Runs on the ray units of the graphics card; rays.gd says
# what the rays may meet and where the lamps are.
# Four passes: rays, joining with the past pictures, smoothing, adding.
const HEAD := "#version 460
layout(std140,set=0,binding=3) uniform View{
	mat4 back;mat4 past;mat4 eye;vec4 past_eye;
	vec4 low;vec4 mid;vec4 top;vec4 sun_way;vec4 sun;
	ivec4 how;vec4 fog;vec4 fog_low;
	vec4 lamp_at[24];vec4 lamp[24];};
layout(set=0,binding=4) uniform sampler2D depth;
layout(set=0,binding=5) uniform sampler2D skin;
vec3 place(vec2 uv,float d){vec4 p=back*vec4(uv.x*2.-1.,uv.y*2.-1.,d,1.);return p.xyz/p.w;}
vec4 facing(vec2 uv){vec4 s=textureLod(skin,uv,0.);float r=s.a>.5?1.-s.a:s.a;return vec4(normalize(mat3(eye)*(s.xyz*2.-1.)),r*255./127.);}
"
const THINGS := "struct Thing{vec4 paint;vec4 glow;};
layout(std430,set=0,binding=1) restrict readonly buffer Things{Thing things[];};
layout(std430,set=0,binding=2) restrict readonly buffer Sides{vec4 sides[];};
"
const RAYS := "
#extension GL_EXT_ray_tracing : require
layout(set=0,binding=0) uniform accelerationStructureEXT world;
layout(rgba16f,set=0,binding=6) restrict writeonly uniform image2D soft;
layout(rgba16f,set=0,binding=7) restrict writeonly uniform image2D sharp;
layout(rgba16f,set=0,binding=8) restrict writeonly uniform image2D gone;
struct Meeting{vec3 way;float far;int id;};
layout(location=0) rayPayloadEXT Meeting met;
uint seed;
float dice(){seed=seed*747796405u+2891336453u;uint w=((seed>>((seed>>28u)+4u))^seed)*277803737u;return float((w>>22u)^w)/4294967296.;}
vec3 around(vec3 n){float a=6.2831853*dice(),u=2.*dice()-1.;return normalize(n*1.0002+vec3(sqrt(1.-u*u)*vec2(cos(a),sin(a)),u));}
void look(vec3 from,vec3 way,float far){met.far=-1.;met.id=-1;traceRayEXT(world,gl_RayFlagsNoneEXT,0xFF,0,0,0,from,.002,way,far,0);}
bool open_to(vec3 from,vec3 way,float far){
	met.far=1.;met.id=-1;
	traceRayEXT(world,gl_RayFlagsTerminateOnFirstHitEXT|gl_RayFlagsSkipClosestHitShaderEXT,0xFF,0,0,0,from,.03,way,far,0);
	return met.far<0.;
}
vec3 sky(vec3 way){
	float h=max(0.,way.y);
	return mix(mix(low.rgb,mid.rgb,smoothstep(0.,.22,h)),top.rgb,smoothstep(.14,.75,h));
}
// What the lamps and the sun give to a point, one lamp drawn by lot.
vec3 given(vec3 p,vec3 n){
	vec3 sum=vec3(0.);
	float s=dot(n,sun_way.xyz);
	if(sun.a>0.&&s>0.&&open_to(p,normalize(sun_way.xyz+.03*(vec3(dice(),dice(),dice())-.5)),200.)) sum+=sun.rgb*s;
	float all=0.;float chosen=0.;int which=-1;
	for(int i=0;i<how.y;i++){
		vec3 d=lamp_at[i].xyz-p;float far=length(d);
		float r=far*lamp_at[i].w;
		if(r>=1.) continue;
		float a=1.-r*r*r*r;a=a*a*pow(max(far,.05),-lamp[i].a)*max(0.,dot(n,d)/max(far,.001));
		float w=a*dot(lamp[i].rgb,vec3(.333));
		all+=w;
		if(w>0.&&dice()*all<w){which=i;chosen=w;}
	}
	if(which>=0){
		vec3 d=lamp_at[which].xyz-p;float far=length(d);
		// A lamp stands in its own lantern: the last bit is not looked at.
		if(far<.5||open_to(p,d/far,far-.45)) sum+=lamp[which].rgb/dot(lamp[which].rgb,vec3(.333))*all;
	}
	return sum;
}
// The picture already holds the lamps, but as if nothing stood before them:
// here is what has to be taken away.
vec3 denied(vec3 p,vec3 n){
	float all=0.;float chosen=0.;int which=-1;
	for(int i=0;i<how.y;i++){
		vec3 d=lamp_at[i].xyz-p;float far=length(d);
		float r=far*lamp_at[i].w;
		if(r>=1.) continue;
		float a=1.-r*r*r*r;a=a*a*pow(max(far,.05),-lamp[i].a)*max(0.,dot(n,d)/max(far,.001));
		float w=a*dot(lamp[i].rgb,vec3(.333));
		all+=w;
		if(w>0.&&dice()*all<w){which=i;chosen=w;}
	}
	if(which<0) return vec3(0.);
	vec3 d=lamp_at[which].xyz+.16*(vec3(dice(),dice(),dice())*2.-1.)-p;float far=length(d);
	if(far<.6||open_to(p,d/far,far-.5)) return vec3(0.);
	return -lamp[which].rgb/dot(lamp[which].rgb,vec3(.333))*all;
}
vec4 bring(vec3 from,vec3 way,int steps){
	vec3 sum=vec3(0.),left=vec3(1.);float first=60.;
	for(int i=0;i<steps;i++){
		look(from,way,90.);
		if(met.id<0){sum+=left*sky(way);break;}
		if(i==0) first=met.far;
		Thing t=things[met.id];
		vec3 n=met.way;vec3 p=from+way*met.far+n*.012;
		sum+=left*t.glow.rgb;
		left*=t.paint.rgb;
		sum+=left*given(p,n);
		from=p;way=around(n);
	}
	// A single very bright find would stay as a spark in the picture.
	float most=max(sum.r,max(sum.g,sum.b));
	return vec4(sum*min(1.,6./max(most,.001)),first);
}
void main(){
	ivec2 at=ivec2(gl_LaunchIDEXT.xy);
	vec2 uv=(vec2(at)+.5)/vec2(gl_LaunchSizeEXT.xy);
	float d=textureLod(depth,uv,0.).r;
	if(d<=0.){imageStore(soft,at,vec4(0.));imageStore(sharp,at,vec4(0.));imageStore(gone,at,vec4(0.));return;}
	seed=uint(at.x)*1973u+uint(at.y)*9277u+uint(how.x)*26699u;dice();
	vec3 p=place(uv,d);vec4 n=facing(uv);
	vec3 view=normalize(p-eye[3].xyz);
	p+=n.xyz*(.02+.0012*distance(p,eye[3].xyz))+view*-.012;
	vec4 sum=vec4(0.);
	for(int i=0;i<how.z;i++) sum+=bring(p,around(n.xyz),how.w);
	imageStore(soft,at,sum/float(how.z));
	imageStore(gone,at,vec4((denied(p,n.xyz)+denied(p,n.xyz))*.5,1.));
	// Wet stone and metal show the world, not only its light.
	vec4 glint=vec4(0.);
	if(n.w<.45){
		vec3 way=reflect(view,normalize(n.xyz+n.w*n.w*.7*(vec3(dice(),dice(),dice())-.5)));
		if(dot(way,n.xyz)>0.){
			glint=bring(p,way,2);
			float f=.04+.96*pow(1.-max(0.,dot(-view,n.xyz)),5.);
			glint=vec4(glint.rgb*f*(1.-smoothstep(.25,.45,n.w)),1.);
		}
	}
	imageStore(sharp,at,glint);
}"
const MEET := "
#extension GL_EXT_ray_tracing : require
struct Meeting{vec3 way;float far;int id;};
layout(location=0) rayPayloadInEXT Meeting met;
void main(){
	met.id=gl_InstanceCustomIndexEXT;met.far=gl_HitTEXT;
	vec3 n=sides[floatBitsToInt(things[met.id].glow.a)+gl_PrimitiveID].xyz;
	n=normalize(n*mat3(gl_WorldToObjectEXT));
	met.way=dot(n,gl_WorldRayDirectionEXT)>0.?-n:n;
}"
const LOST := "#version 460
#extension GL_EXT_ray_tracing : require
struct Meeting{vec3 way;float far;int id;};
layout(location=0) rayPayloadInEXT Meeting met;
void main(){met.id=-1;met.far=-1.;}"
# Light of the pictures before this one, found again where the point was.
const JOIN := "
layout(local_size_x=8,local_size_y=8) in;
layout(set=0,binding=6) uniform sampler2D fresh;
layout(set=0,binding=7) uniform sampler2D old;
layout(rgba16f,set=0,binding=8) restrict writeonly uniform image2D joined;
layout(set=0,binding=9) uniform sampler2D old_far;
layout(r32f,set=0,binding=10) restrict writeonly uniform image2D far_now;
void main(){
	ivec2 at=ivec2(gl_GlobalInvocationID.xy);ivec2 size=imageSize(joined);
	if(at.x>=size.x||at.y>=size.y) return;
	vec2 uv=(vec2(at)+.5)/vec2(size);
	float d=textureLod(depth,uv,0.).r;
	if(d<=0.){imageStore(joined,at,vec4(0.));imageStore(far_now,at,vec4(0.));return;}
	vec3 p=place(uv,d);
	imageStore(far_now,at,vec4(distance(p,eye[3].xyz)));
	vec3 now=texelFetch(fresh,at,0).rgb;
	vec4 c=past*vec4(p,1.);vec2 was=vec2(c.x/c.w*.5+.5,.5+.5*c.y/c.w);
	float then=distance(p,past_eye.xyz);
	float length_=1.;vec3 kept=now;
	if(c.w>0.&&all(greaterThan(was,vec2(0.)))&&all(lessThan(was,vec2(1.)))){
		// Only neighbours that were at the same distance speak.
		vec2 f=was*vec2(size)-.5;ivec2 b=ivec2(floor(f));f-=vec2(b);
		vec4 sum=vec4(0.);float all_=0.;
		for(int i=0;i<4;i++){
			ivec2 o=ivec2(i&1,i>>1);ivec2 q=clamp(b+o,ivec2(0),size-1);
			float w=(o.x==1?f.x:1.-f.x)*(o.y==1?f.y:1.-f.y);
			w*=step(abs(texelFetch(old_far,q,0).r-then),.05+.025*then);
			sum+=w*texelFetch(old,q,0);all_+=w;
		}
		if(all_>.05){
			sum/=all_;
			// Light that has changed is let go: the old may not lie far from
			// what its surroundings say now.
			vec3 m=vec3(0.),s=vec3(0.);
			for(int y=-2;y<=2;y++)for(int x=-2;x<=2;x++){vec3 v=texelFetch(fresh,clamp(at+ivec2(x,y),ivec2(0),size-1),0).rgb;m+=v;s+=v*v;}
			m/=25.;s=sqrt(max(vec3(0.),s/25.-m*m));
			vec3 held=clamp(sum.rgb,m-s*1.6-.01,m+s*1.6+.01);
			length_=min(sum.a+1.,40.);
			kept=mix(held,now,1./length_);
		}
	}
	imageStore(joined,at,vec4(kept,length_));
}"
const EASE := "
layout(local_size_x=8,local_size_y=8) in;
layout(set=0,binding=6) uniform sampler2D from;
layout(rgba16f,set=0,binding=7) restrict writeonly uniform image2D to;
layout(push_constant) uniform Push{int wide;int a;int b;int c;};
void main(){
	ivec2 at=ivec2(gl_GlobalInvocationID.xy);ivec2 size=imageSize(to);
	if(at.x>=size.x||at.y>=size.y) return;
	vec2 uv=(vec2(at)+.5)/vec2(size);
	float d=textureLod(depth,uv,0.).r;vec4 here=texelFetch(from,at,0);
	if(d<=0.){imageStore(to,at,here);return;}
	vec3 p=place(uv,d);vec3 n=facing(uv).xyz;float far=distance(p,eye[3].xyz);
	const float k[3]=float[3](.375,.25,.0625);
	vec3 sum=vec3(0.);float all_=0.;
	for(int y=-2;y<=2;y++)for(int x=-2;x<=2;x++){
		ivec2 q=at+ivec2(x,y)*wide;
		if(q.x<0||q.y<0||q.x>=size.x||q.y>=size.y) continue;
		vec2 u=(vec2(q)+.5)/vec2(size);
		float e=textureLod(depth,u,0.).r;
		if(e<=0.) continue;
		float w=k[abs(x)]*k[abs(y)];
		w*=pow(max(0.,dot(n,facing(u).xyz)),24.);
		w*=exp(-abs(dot(place(u,e)-p,n))/(.012*far+.01));
		sum+=w*texelFetch(from,q,0).rgb;all_+=w;
	}
	imageStore(to,at,vec4(all_>0.?sum/all_:here.rgb,here.a));
}"
# The light is added to every sample of the picture, before its edges are
# smoothed: laid on the smoothed picture it would leave each blade of grass
# with a stair of pixels.
const COVER := "#version 460
void main(){gl_Position=vec4(vec2(gl_VertexIndex==1?3.:-1.,gl_VertexIndex==2?3.:-1.),0.,1.);}"
const LAY := "
layout(location=0) out vec4 light_;
layout(set=0,binding=6) uniform sampler2D light;
layout(set=0,binding=7) uniform sampler2D paint;
layout(set=0,binding=8) uniform sampler2D glint;
layout(set=0,binding=9) uniform sampler2D picture;
layout(set=0,binding=10) uniform sampler2D gone;
layout(push_constant) uniform Push{int show;int a;int b;int c;};
void main(){
	light_=vec4(0.);
	ivec2 at=ivec2(gl_FragCoord.xy);ivec2 size=textureSize(picture,0);
	vec2 uv=(vec2(at)+.5)/vec2(size);
	float d=textureLod(depth,uv,0.).r;
	if(d<=0.) return;
	vec3 p=place(uv,d);vec3 n=facing(uv).xyz;float far=distance(p,eye[3].xyz);
	// The light is coarser than the picture: take what lies on the same side.
	ivec2 less=textureSize(light,0);vec2 f=uv*vec2(less)-.5;ivec2 b=ivec2(floor(f));f-=vec2(b);
	vec3 sum=vec3(0.),bright=vec3(0.),away=vec3(0.);float all_=0.;
	for(int i=0;i<4;i++){
		ivec2 o=ivec2(i&1,i>>1);ivec2 q=clamp(b+o,ivec2(0),less-1);
		vec2 u=(vec2(q)+.5)/vec2(less);
		float w=(o.x==1?f.x:1.-f.x)*(o.y==1?f.y:1.-f.y)+.001;
		w*=exp(-abs(dot(place(u,textureLod(depth,u,0.).r)-p,n))/(.01*far+.01))*max(.02,dot(n,facing(u).xyz))+1e-5;
		sum+=w*texelFetch(light,q,0).rgb;away+=w*texelFetch(gone,q,0).rgb;bright+=w*texelFetch(glint,q,0).rgb;all_+=w;
	}
	sum/=all_;bright/=all_;away/=all_;
	// Mist lies over this light as over the rest.
	float mist=exp(-fog.a*far);
	vec4 was=texelFetch(picture,at,0);
	vec3 base=textureLod(paint,uv,0.).rgb;
	// The even light that stood for the bounces gives way to the true one.
	vec3 add=(base*max(max(sum*1.7,fog_low.rgb*.3)-fog_low.rgb,-was.rgb/max(base*mist,vec3(.0001)))+bright)*mist;
	// What a wall hides is taken away in all three colours by the same part, or
	// the foot of a lamp would be left green.
	vec3 less_=max(vec3(0.),-away*base*mist);vec3 room=max(vec3(0.),was.rgb+add)/max(less_,vec3(1e-6));
	add-=less_*min(1.,.94*min(room.r,min(room.g,room.b)));
	if(show==1) add=sum-was.rgb;
	if(show==2) add=base-was.rgb;
	if(show==3) add=n*.5+.5-was.rgb;
	if(show==4) add=fract(p)-was.rgb;
	light_=vec4(add,0.);
}"
const SCOPE := &"rays"
const LAMPS := 24
var rd: RenderingDevice
var shaders := {}
var pipes := {}
var sbt: RID
var range_ := 0
var near_: RID
var smooth_: RID
var tlas: RID
var things: RID
var sides: RID
var view: RID
# Set by rays.gd.
var paint: RID
var low := Vector3.ZERO
var mid := Vector3.ZERO
var top := Vector3.ZERO
var sun_way := Vector3.UP
var sun := Vector3.ZERO
var fog := 0.
# The ambient light to take away.
var even := Vector3.ZERO
var lamps := []
var rays := 2
var steps := 3
var coarse := 2
var show := 0
var frame := 0
var past := Projection()
var past_eye := Vector3.ZERO
var said := ""
var lay_kind := -1

static func able() -> bool:
	var card := RenderingServer.get_rendering_device()
	return card!=null and card.has_feature(RenderingDevice.SUPPORTS_RAYTRACING_PIPELINE)

func _init():
	effect_callback_type = EFFECT_CALLBACK_TYPE_POST_OPAQUE
	needs_normal_roughness = true
	access_resolved_color = true
	access_resolved_depth = true
	rd = RenderingServer.get_rendering_device()
	near_ = rd.sampler_create(RDSamplerState.new())
	var state := RDSamplerState.new()
	state.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	state.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	smooth_ = rd.sampler_create(state)
	view = rd.uniform_buffer_create(16*(4*3+1+3+2+1+2+LAMPS*2))
	for one in [["join",JOIN],["ease",EASE]]:
		var source := RDShaderSource.new()
		source.source_compute = HEAD+one[1]
		shaders[one[0]] = made(source,one[0])
		pipes[one[0]] = rd.compute_pipeline_create(shaders[one[0]])
	var over := RDShaderSource.new()
	over.source_vertex = COVER
	over.source_fragment = HEAD+LAY
	shaders.lay = made(over,"lay")
	var source := RDShaderSource.new()
	source.source_raygen = HEAD.replace("#version 460","#version 460\n#extension GL_EXT_ray_tracing : require")+THINGS+RAYS
	source.source_closest_hit = HEAD.replace("#version 460","#version 460\n#extension GL_EXT_ray_tracing : require")+THINGS+MEET
	source.source_miss = LOST
	shaders.rays = made(source,"rays")
	var part := RDPipelineShader.new()
	part.shader = shaders.rays
	var group := RDHitGroup.new()
	group.closest_hit_shader = part
	pipes.rays = rd.raytracing_pipeline_create([part],[part],[group],1)
	sbt = rd.hit_sbt_create(pipes.rays,1)
	range_ = rd.hit_sbt_range_alloc(sbt,1)
	rd.hit_sbt_range_update(sbt,range_,0,PackedInt32Array([0]))

func made(source: RDShaderSource,name: String) -> RID:
	var code := rd.shader_compile_spirv_from_source(source)
	for wrong in [code.compile_error_compute,code.compile_error_vertex,code.compile_error_fragment,code.compile_error_raygen,code.compile_error_closest_hit,code.compile_error_miss]:
		if wrong:
			said = name+": "+wrong
			push_error(said)
	return rd.shader_create_from_spirv(code)

func _notification(what):
	if what==NOTIFICATION_PREDELETE and rd:
		for one in [sbt]+pipes.values()+shaders.values()+[view,near_,smooth_]:
			if one.is_valid():
				rd.free_rid(one)

func uniform(kind: int,binding: int,ids: Array) -> RDUniform:
	var one := RDUniform.new()
	one.uniform_type = kind
	one.binding = binding
	for id in ids:
		one.add_id(id)
	return one

func seen(binding: int,picture: RID,soft:=false) -> RDUniform:
	return uniform(RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE,binding,[smooth_ if soft else near_,picture])

func written(binding: int,picture: RID) -> RDUniform:
	return uniform(RenderingDevice.UNIFORM_TYPE_IMAGE,binding,[picture])

static func column(into: PackedFloat32Array,m: Projection):
	for v in [m.x,m.y,m.z,m.w]:
		into.append_array([v.x,v.y,v.z,v.w])

func _render_callback(_kind,data: RenderData):
	if not tlas.is_valid() or not things.is_valid():
		return
	var buffers: RenderSceneBuffersRD = data.get_render_scene_buffers()
	var scene := data.get_render_scene_data()
	var wide := buffers.get_internal_size()
	if not wide.x or not wide.y or not buffers.has_texture("forward_clustered","normal_roughness"):
		return
	var small := Vector2i(maxi(1,ceili(float(wide.x)/coarse)),maxi(1,ceili(float(wide.y)/coarse)))
	if buffers.has_texture(SCOPE,"soft") and buffers.get_texture_slice_size(SCOPE,"soft",0)!=small:
		buffers.clear_context(SCOPE)
	if not buffers.has_texture(SCOPE,"soft"):
		var use := RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT|RenderingDevice.TEXTURE_USAGE_STORAGE_BIT|RenderingDevice.TEXTURE_USAGE_CAN_COPY_TO_BIT
		for name in ["soft","sharp","a","b","keep0","keep1","shine0","shine1","cast","cast0","cast1","c"]:
			buffers.create_texture(SCOPE,name,RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT,use,RenderingDevice.TEXTURE_SAMPLES_1,small,1,1,true,false)
			rd.texture_clear(buffers.get_texture(SCOPE,name),Color(0,0,0,0),0,1,0,1)
		for name in ["far0","far1"]:
			buffers.create_texture(SCOPE,name,RenderingDevice.DATA_FORMAT_R32_SFLOAT,use,RenderingDevice.TEXTURE_SAMPLES_1,small,1,1,true,false)
			rd.texture_clear(buffers.get_texture(SCOPE,name),Color(0,0,0,0),0,1,0,1)
	var at := scene.get_cam_transform()
	var lens := scene.get_cam_projection()
	var ahead := lens*Projection(at.affine_inverse())
	if frame==0:
		past = ahead
		past_eye = at.origin
	var row := PackedFloat32Array()
	column(row,ahead.inverse())
	column(row,past)
	column(row,Projection(at))
	row.append_array([past_eye.x,past_eye.y,past_eye.z,0.])
	for v in [low,mid,top,sun_way]:
		row.append_array([v.x,v.y,v.z,0.])
	row.append_array([sun.x,sun.y,sun.z,1. if sun.length()>0. else 0.])
	var numbers := PackedInt32Array([frame,mini(LAMPS,lamps.size()),rays,steps]).to_byte_array()
	var tail := PackedFloat32Array([0.,0.,0.,fog,even.x,even.y,even.z,0.])
	for i in LAMPS:
		var l: Array = lamps[i] if i<lamps.size() else [Vector4.ZERO,Vector4.ZERO]
		tail.append_array([l[0].x,l[0].y,l[0].z,l[0].w])
	for i in LAMPS:
		var l: Array = lamps[i] if i<lamps.size() else [Vector4.ZERO,Vector4.ZERO]
		tail.append_array([l[1].x,l[1].y,l[1].z,l[1].w])
	var bytes := row.to_byte_array()+numbers+tail.to_byte_array()
	rd.buffer_update(view,0,bytes.size(),bytes)
	var depth := buffers.get_depth_texture()
	var skin := buffers.get_texture("forward_clustered","normal_roughness")
	var pic := func(name): return buffers.get_texture(SCOPE,name)
	var base := [uniform(RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER,1,[things]),uniform(RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER,2,[sides]),
		uniform(RenderingDevice.UNIFORM_TYPE_UNIFORM_BUFFER,3,[view]),seen(4,depth),seen(5,skin)]
	var now := frame%2
	var old := 1-now
	var set_ := UniformSetCacheRD.get_cache(shaders.rays,0,[uniform(RenderingDevice.UNIFORM_TYPE_ACCELERATION_STRUCTURE,0,[tlas])]+base+[written(6,pic.call("soft")),written(7,pic.call("sharp")),written(8,pic.call("cast"))])
	rd.draw_command_begin_label("Rays",Color.ORANGE)
	var list := rd.raytracing_list_begin()
	rd.raytracing_list_bind_raytracing_pipeline(list,pipes.rays)
	rd.raytracing_list_bind_uniform_set(list,set_,0)
	rd.raytracing_list_trace_rays(list,0,sbt,small.x,small.y,1)
	rd.raytracing_list_end()
	work("join",base.slice(2)+[seen(6,pic.call("soft")),seen(7,pic.call("keep%d"%old)),written(8,pic.call("keep%d"%now)),seen(9,pic.call("far%d"%old)),written(10,pic.call("far%d"%now))],small)
	work("join",base.slice(2)+[seen(6,pic.call("sharp")),seen(7,pic.call("shine%d"%old)),written(8,pic.call("shine%d"%now)),seen(9,pic.call("far%d"%old)),written(10,pic.call("far%d"%now))],small)
	work("join",base.slice(2)+[seen(6,pic.call("cast")),seen(7,pic.call("cast%d"%old)),written(8,pic.call("cast%d"%now)),seen(9,pic.call("far%d"%old)),written(10,pic.call("far%d"%now))],small)
	work("ease",base.slice(2)+[seen(6,pic.call("cast%d"%now)),written(7,pic.call("c"))],small,1)
	var from: String = "keep%d"%now
	for i in 4:
		var to: String = ["a","b"][i%2]
		work("ease",base.slice(2)+[seen(6,pic.call(from)),written(7,pic.call(to))],small,[1,2,4,8][i])
		from = to
	# With no samples there is nothing to lay it on: rays.gd asks for them.
	if buffers.get_msaa_3d()!=RenderingServer.VIEWPORT_MSAA_DISABLED:
		lay(buffers.get_color_texture(true),base.slice(2)+[seen(6,pic.call(from)),seen(7,paint,true),seen(8,pic.call("shine%d"%now)),seen(9,buffers.get_color_texture()),seen(10,pic.call("c"))])
	rd.draw_command_end_label()
	past = ahead
	past_eye = at.origin
	frame += 1

func lay(on: RID,given: Array):
	var frame_ := FramebufferCacheRD.get_cache_multipass([on],[],1)
	var kind := rd.framebuffer_get_format(frame_)
	if lay_kind!=kind:
		lay_kind = kind
		if pipes.has("lay"):
			rd.free_rid(pipes.lay)
		var many := RDPipelineMultisampleState.new()
		many.sample_count = rd.framebuffer_format_get_texture_samples(kind)
		var plus := RDPipelineColorBlendStateAttachment.new()
		plus.enable_blend = true
		plus.src_color_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
		plus.dst_color_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
		plus.src_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ZERO
		plus.dst_alpha_blend_factor = RenderingDevice.BLEND_FACTOR_ONE
		var mix := RDPipelineColorBlendState.new()
		mix.attachments = [plus]
		pipes.lay = rd.render_pipeline_create(shaders.lay,kind,-1,RenderingDevice.RENDER_PRIMITIVE_TRIANGLES,RDPipelineRasterizationState.new(),many,RDPipelineDepthStencilState.new(),mix)
	var set_ := UniformSetCacheRD.get_cache(shaders.lay,0,given)
	var list := rd.draw_list_begin(frame_)
	rd.draw_list_bind_render_pipeline(list,pipes.lay)
	rd.draw_list_bind_uniform_set(list,set_,0)
	rd.draw_list_set_push_constant(list,PackedInt32Array([show,0,0,0]).to_byte_array(),16)
	rd.draw_list_draw(list,false,1,3)
	rd.draw_list_end()

func work(name: String,given: Array,size: Vector2i,push:=-1):
	var set_ := UniformSetCacheRD.get_cache(shaders[name],0,given)
	var list := rd.compute_list_begin()
	rd.compute_list_bind_compute_pipeline(list,pipes[name])
	rd.compute_list_bind_uniform_set(list,set_,0)
	if push>=0:
		rd.compute_list_set_push_constant(list,PackedInt32Array([push,0,0,0]).to_byte_array(),16)
	rd.compute_list_dispatch(list,ceili(size.x/8.),ceili(size.y/8.),1)
	rd.compute_list_end()
