shader_type canvas_item;
uniform bool deity = false;
uniform bool blurred = false;
uniform float glow = 0.0;
uniform float loss = 0.0;

void fragment() {
	vec2 uv = UV;
	if (deity) {
		uv.x += 0.018 * loss * sin(40.0 * uv.y + loss * 12.0);
		COLOR = texture(TEXTURE, uv);
	} else if (blurred) {
		vec2 cell = floor(uv * vec2(85.0, 48.0));
		float shard = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 4375.5);
		uv.y += loss * loss * shard * 0.2;
		vec2 d = TEXTURE_PIXEL_SIZE * 5.0;
		vec4 mist = texture(TEXTURE, uv) * 0.2;
		mist += (texture(TEXTURE, uv + d) + texture(TEXTURE, uv - d)
			+ texture(TEXTURE, uv + vec2(d.x,-d.y)) + texture(TEXTURE, uv - vec2(d.x,-d.y))) * 0.2;
		COLOR = vec4(mix(mist.rgb * 0.28, vec3(1.0), glow + loss * 0.5),
			mist.a * smoothstep(loss - 0.08, loss + 0.01, shard));
	}
	COLOR.a *= 1.0 - loss;
}
