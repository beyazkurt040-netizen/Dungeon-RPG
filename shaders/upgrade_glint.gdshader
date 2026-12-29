shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool normal_enabled = false;
uniform sampler2D roughness_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform int upgrade_level : hint_range(0, 9) = 0;
uniform float time_scale : hint_range(0.0, 4.0) = 1.0;
uniform vec4 rim_color : source_color = vec4(0.45, 0.72, 1.0, 1.0);
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;
uniform float pulse_speed : hint_range(0.0, 8.0) = 1.5;
uniform float uv_scale : hint_range(0.01, 16.0) = 1.0;

void fragment() {
	vec2 uv = UV * uv_scale;
	vec4 base = texture(albedo_tex, uv);
	ALBEDO = base.rgb;
	if (normal_enabled) { NORMAL_MAP = texture(normal_tex, uv).rgb; }
	ROUGHNESS = texture(roughness_tex, uv).r;
	float level = float(upgrade_level) / 9.0;
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), rim_power);
	float pulse = 0.5 + 0.5 * sin(TIME * time_scale * pulse_speed);
	float energy = level * (0.10 + 0.45 * pulse) * (0.25 + fresnel);
	EMISSION = rim_color.rgb * fresnel * energy * (1.0 + level * 1.5);
}
