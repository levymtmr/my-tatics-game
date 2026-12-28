shader_type canvas_item;
render_mode unshaded, blend_disabled;

// R = projected height, G = interface, B = water or mist.
uniform sampler2D relief : filter_linear, repeat_disable;
uniform sampler2D clouds : filter_linear, repeat_enable;
uniform vec2 source;
uniform float seconds;
uniform float humidity;
uniform int steps = 7;
uniform vec2 impact;
uniform float burst;

float noise_at(vec2 p) {
	return texture(clouds,p).r;
}

void fragment(){
	vec2 uv=UV;
	vec3 terrain=texture(relief,uv).rgb;
	vec2 aspect=vec2(1.889,1.0);
	vec2 light=(uv-source)*aspect;
	float range_to_light=length(light);
	vec2 wind=vec2(seconds*0.012,-seconds*0.004);
	float bearing=atan(light.y,light.x);
	float shafts=noise_at(vec2(bearing*0.31+wind.x*0.45,0.44+wind.y));
	float opening=smoothstep(0.37,0.68,shafts);
	float depth=clamp(0.98-0.46*uv.y-0.44*terrain.r,0.09,1.0);
	// The projected camera ray ends at the first terrain or sprite proxy.
	float ds=depth/float(steps);
	float visibility=1.0;
	float scatter=0.0;
	float dust=0.0;
	float plume=burst*exp(-length((uv-impact)*aspect)*8.0)*4.0;
	float fog=0.0;
	float t=0.5*ds;
	for(int i=0;i<12;i++){
		if(i>=steps){break;}
		float h=depth-t;
		vec2 loc=uv*aspect+vec2(0.0,t*0.24);
		vec2 toward=mix(uv,source,0.07+0.80*h);
		float blocker=texture(relief,clamp(toward,vec2(0.0),vec2(1.0))).r;
		float lit=1.0-smoothstep(0.03,0.45,blocker-h*0.66-terrain.r*0.5);
		float canopy=noise_at(vec2((toward.x-0.45*toward.y)*2.0,toward.y*0.65)+wind);
		float density=noise_at(loc*0.88+wind+vec2(0.0,t*0.18));
		float haze=(0.14+0.9*smoothstep(0.34,0.76,density))*humidity;
		float beam=lit*(0.22+0.78*opening)*(0.35+0.65*smoothstep(0.36,0.63,canopy));
		scatter+=visibility*ds*beam*(0.6+haze);
		fog+=visibility*ds*haze;
		// Soft airborne puffs. Fade before the intersection with the depth surface.
		float softness=smoothstep(0.0,0.10,h);
		vec2 cell=loc*vec2(7.0,9.0)+wind*5.0;
		float seed=fract(dot(floor(cell),vec2(0.3217,0.7413)));
		vec3 delta=vec3(fract(cell)-0.5,t*2.5-seed*2.0);
		float puff=1.0-smoothstep(0.02,0.46,length(delta));
		dust+=ds*softness*puff*(0.14+terrain.b+plume);
		visibility*=exp(-haze*ds*0.66);
		t+=ds;
	}
	float glow=1.0/(1.0+3.8*range_to_light*range_to_light);
	COLOR=vec4(scatter*(0.24+glow*1.21),fog,dust,1.0);
}
