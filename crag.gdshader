shader_type spatial;
#include "res://echo_light.gdshaderinc"
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 rock;
void vertex(){
	rock=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 uv=vec2(rock.z+.45*rock.x,rock.y+.17*rock.z);
	float fold=texture(grain,uv*vec2(.047,.021)).r;
	float seams=texture(grain,uv*vec2(.19,.07)+fold*.12).r;
	float strata=texture(grain,uv*vec2(.08,.57)+fold*.27).r;
	float veins=smoothstep(.22,.62,seams);
	vec3 stone=mix(vec3(.051,.042,.063),vec3(.28,.296,.36),fold*veins+.25*strata);
	ALBEDO=stone*mix(.36,1.,smoothstep(1.,12.,rock.y+fold*4.));
	ROUGHNESS=.94;
	EMISSION+=ALBEDO*echo_light(rock);
}
