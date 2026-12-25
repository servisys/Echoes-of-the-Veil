shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;
uniform sampler2D cracks : filter_linear_mipmap,repeat_enable;
uniform float age;
uniform vec3 tint : source_color;
uniform bool echo;
uniform bool overhead;
uniform bool hybrid;
uniform bool charged;
void vertex(){
	if(echo){
		// A curtain of force: it stands up fast, leans forward and sinks.
		float h=1.-UV.y;
		float up=smoothstep(0.,.3,age)*(1.-.55*smoothstep(.55,1.,age));
		VERTEX.y=h*up*(charged ? 1.75 : 1.35);
		VERTEX.xz*=1.-.13*h*h;
	}else if(overhead){
		float arc=UV.x*2.15-.95;
		VERTEX=vec3((UV.y-.5)*.24,-sin(arc)*1.12,-cos(arc)*.96);
	}
}
void fragment(){
	float ridge=abs(UV.y-.5);
	float center=1.-smoothstep(.0,.48,ridge);
	float strength=center*center+.18*center;
	if(echo){
		float h=1.-UV.y;
		float slow=texture(cracks,vec2(UV.x*4.,h*.22-age*.55)).b;
		float fast=texture(cracks,vec2(UV.x*9.+.3,h*.35-age*1.1)).b;
		float torn=slow*.6+fast*.5;
		// Tongues of light with an uneven top, and lightning inside them.
		float body=smoothstep(h*.95-.04,h*.95+.34,torn*1.05-.12)*(1.-h);
		vec4 bolt=texture(cracks,vec2(UV.x*7.+age*.4,h*.4+age*.2));
		float wire=bolt.r*(1.-h)*(1.-h)*1.3;
		float base=exp(-h*13.);
		vec3 second=charged ? vec3(1.,.5,.08) : (hybrid ? vec3(.58,.28,1.) : tint);
		strength=body*body*1.15+wire+base*(.4+.5*fast);
		ALBEDO=mix(mix(tint,second,smoothstep(.15,.6,h+torn*.3)*(charged || hybrid ? 1. : 0.)),vec3(1.),clamp(base*.45+wire*.35,0.,.6));
		ALPHA=clamp(strength,0.,1.)*(1.-smoothstep(.5,1.,age));
	}else{
		float head=age*1.65;
		strength*=smoothstep(head-.63,head-.11,UV.x)*(1.-smoothstep(head-.1,head,UV.x));
		strength*=smoothstep(0.,.15,UV.x)*(1.-smoothstep(.85,1.,UV.x));
		ALBEDO=mix(tint,vec3(1.),center*center*.22);
		if(overhead){
			ALBEDO=mix(vec3(.62,.66,.72),vec3(.95,.95,.92),center);
			strength*=.42;
		}
		else{
			// A thin line of steel, brightest where the point has just passed.
			strength=pow(center,6.)*.34*smoothstep(head-.42,head-.05,UV.x)*(1.-smoothstep(head-.05,head,UV.x))*smoothstep(0.,.1,UV.x)*(1.-smoothstep(.9,1.,UV.x));
		}
		ALPHA=.78*strength*(1.-smoothstep(.45,1.,age));
	}
}
