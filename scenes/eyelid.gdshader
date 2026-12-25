shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float openness : hint_range(0.0, 1.0) = 1.0;
uniform float blackout : hint_range(0.0, 1.0) = 0.0;
uniform float defocus : hint_range(0.0, 1.0) = 0.0;
uniform float blur_strength : hint_range(0.0, 6.0) = 3.5;
uniform float curvature : hint_range(0.0, 0.5) = 0.24;
uniform float softness : hint_range(0.001, 0.15) = 0.045;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float closed = 1.0 - openness;
	// The upper lid travels farther. Both lids meet below the center.
	float seam = closed * (0.18 - 0.08 * p.x * p.x);
	float gap = openness * (1.0 + softness) - closed * softness;
	float arch = curvature * p.x * p.x * (4.0 * openness * closed);
	float upper = seam - gap + arch;
	float lower = seam + gap - 0.6 * arch;
	float distance_inside = min(p.y - upper, lower - p.y);
	float aperture = smoothstep(-softness, softness, distance_inside);
	float vignette = 1.0 - 0.23 * max(closed, defocus) * smoothstep(0.22, 2.0, dot(p, p));
	vec3 scene = textureLod(screen_tex, SCREEN_UV, defocus * blur_strength).rgb;
	COLOR = vec4(scene * aperture * vignette * (1.0 - blackout), 1.0);
}
