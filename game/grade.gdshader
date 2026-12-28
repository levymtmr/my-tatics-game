shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D scene : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D air : filter_linear, repeat_disable;
uniform sampler2D relief : filter_linear, repeat_disable;
uniform vec2 source;
uniform vec3 warmth;
uniform float sun_strength;
uniform float intensity : hint_range(0.0,1.5)=1.0;
uniform float flare_strength : hint_range(0.0,1.5)=0.85;

float ghost(vec2 d,float r) {
	float dist=length(d)/r;
	return (1.0-smoothstep(0.77,1.0,dist))*(0.26+0.74*smoothstep(0.60,0.89,dist));
}

void fragment(){
	vec2 uv=UV;
	vec3 orig=texture(scene,SCREEN_UV).rgb;
	vec3 mask=texture(relief,uv).rgb;
	if(mask.g>0.95){discard;}
	vec3 vol=texture(air,uv).rgb;
	vec2 aspect=vec2(1.889,1.0);
	vec2 ray=(uv-source)*aspect;
	float radius=length(ray);
	// Single Rayleigh scattering, wavelength dependence proportional to 1/lambda^4.
	vec3 beta=pow(vec3(440.0)/vec3(680.0,550.0,440.0),vec3(4.0));
	float mu=inversesqrt(1.0+dot(ray,ray));
	float phase=0.0596831*(1.0+mu*mu);
	float distance_air=clamp(1.0-uv.y-mask.r*0.7,0.0,1.0);
	vec3 transmission=exp(-beta*(0.12*distance_air+0.28*vol.g));
	vec3 sky=vec3(0.58,0.72,0.93)*(0.72+phase*3.0);
	// Split-tone grade with a soft shoulder, preserving illustrated ink outlines.
	float luma=dot(orig,vec3(0.2126,0.7152,0.0722));
	vec3 film=mix(vec3(luma),orig,1.06);
	film=(film-0.43)*1.065+0.415;
	film+=vec3(-0.013,0.007,0.034)*(1.0-luma)+0.38*(warmth-vec3(1.0))*luma;
	vec3 color=mix(sky,film,transmission);
	color+=vol.r*0.24*warmth*sun_strength+vol.b*vec3(0.45,0.49,0.52);
	// Optical ghosts lie on the axis through the light and the lens centre.
	vec2 axis=(source-0.5)*aspect;
	vec2 p=(uv-0.5)*aspect;
	float halo=0.27/(1.0+48.0*radius*radius);
	float streak=0.15*exp(-abs(ray.y)*120.0-abs(ray.x)*6.0);
	vec3 flare=warmth*(halo+streak);
	flare+=vec3(0.066,0.049,0.014)*ghost(p-axis*0.78,0.048);
	flare+=vec3(0.10,0.052,0.018)*ghost(p+axis*0.66,0.067);
	flare+=vec3(0.022,0.066,0.078)*ghost(p+axis*0.42,0.032);
	flare+=vec3(0.06,0.046,0.023)*ghost(p-axis*0.56,0.105);
	color+=flare*sun_strength*flare_strength;
	color*=1.0-0.15*smoothstep(0.53,1.06,length(p));
	color-=max(color-0.87,vec3(0.0))*0.38;
	float protect=max(smoothstep(0.04,0.7,mask.g),mask.r*0.52);
	COLOR=vec4(mix(orig,color,clamp(intensity*(1.0-protect),0.0,1.0)),1.0);
}
