shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;

uniform sampler2D field : source_color, filter_nearest_mipmap, repeat_disable;
uniform sampler2D biomes : source_color, filter_nearest_mipmap, repeat_disable;
uniform float region = -1.0;
uniform vec2 origin;
uniform vec2 axis_x;
uniform vec2 axis_z;
uniform float snap_pixels : hint_range(0.0, 5.0) = 1.5;
uniform float affine_strength : hint_range(0.0, 1.0) = 0.82;
uniform float elevation_tint : hint_range(0.0, 0.3) = 0.10;
uniform vec3 sun = vec3(-0.6, 0.8, -0.4);
uniform vec3 ambient_blue : source_color = vec3(0.53,0.64,0.83);
varying vec3 weighted_uv;
varying vec3 shade;

void vertex() {
	vec2 screen = origin + axis_x * VERTEX.x + axis_z * VERTEX.z;
	if (snap_pixels > 0.001) {
		screen = round(screen / snap_pixels) * snap_pixels;
	}
	// Keep tile contacts orthographic while interpolating with a virtual camera depth.
	float w = clamp(1.0 + (360.0 - screen.y) / 1500.0, 0.55, 1.6);
	POSITION = vec4(screen / vec2(680.0,-360.0) + vec2(-1.0,1.0),0.0,1.0) * w;
	weighted_uv = vec3(UV,1.0) * w;
	float diffuse = 0.5 + 0.5 * dot(normalize(NORMAL), normalize(sun));
	shade = mix(ambient_blue,vec3(1.08,1.03,0.94),diffuse*diffuse) + VERTEX.y * elevation_tint;
}

void fragment() {
	vec2 coord = mix(UV,weighted_uv.xy / weighted_uv.z,affine_strength);
	vec2 folded = abs(mod(coord + 1.0, 2.0) - 1.0);
	vec2 atlas = vec2(0.02 + folded.x * 0.96, (UV2.x + 0.055 + folded.y * 0.89) * 0.25);
	ALBEDO = texture(field,atlas).rgb * COLOR.rgb * shade;
	if (region >= 0.0 && UV2.y < 1.0) {
		atlas.y = (region + 0.06 + folded.y * 0.88) * 0.2;
		ALBEDO = texture(biomes,atlas).rgb * shade * 0.87;
	}
	ALPHA = COLOR.a;
}
