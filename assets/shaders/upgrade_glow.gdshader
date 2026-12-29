shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 glow_color : source_color = vec4(0.45, 0.72, 1.0, 1.0);
uniform float emission_strength : hint_range(0.0, 8.0) = 0.0;
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.0;
uniform int upgrade_level : hint_range(0, 9) = 0;
uniform float pulse_speed : hint_range(0.0, 8.0) = 2.0;

void fragment() {
	float level_ratio = float(upgrade_level) / 9.0;
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), fresnel_power);
	float pulse = 0.82 + 0.18 * sin(TIME * pulse_speed);
	float level_glow = level_ratio * emission_strength * pulse;
	ALBEDO = vec3(0.16, 0.19, 0.23) + glow_color.rgb * fresnel * level_ratio * 0.22;
	ROUGHNESS = mix(0.72, 0.28, level_ratio);
	METALLIC = 0.65;
	EMISSION = glow_color.rgb * (fresnel * level_glow);
}
