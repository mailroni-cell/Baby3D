shader_type canvas_item;
uniform float speed = 0.28;
uniform float strength = 0.55;
uniform float width = 0.09;
uniform float phase = 0.0;
uniform float wob = 0.0;
uniform float outline = 3.0;
void fragment() {
	vec2 uv = UV;
	uv.y += sin(UV.x * 12.0 + TIME * 2.4 + phase * 6.0) * wob;
	uv.x += cos(UV.y * 10.0 + TIME * 2.0 + phase * 4.0) * wob;
	vec4 c = texture(TEXTURE, uv) * COLOR;
	float p = UV.x * 0.8 + UV.y * 0.55;
	float pos = mod(TIME * speed + phase, 2.4) - 0.5;
	float d = (p - pos) / width;
	float band = exp(-d * d);
	float soft = 0.5 + 0.5 * sin(TIME * 1.6 + UV.y * 5.0 + phase * 7.0);
	c.rgb += vec3(1.0, 0.98, 0.9) * band * strength * c.a;
	c.rgb += vec3(1.0) * soft * 0.05 * c.a;
	float a = 0.0;
	vec2 px = TEXTURE_PIXEL_SIZE * outline;
	for (int i = 0; i < 8; i++) {
		float ang = float(i) * 0.7853982;
		a = max(a, texture(TEXTURE, uv + vec2(cos(ang), sin(ang)) * px).a);
	}
	float ring = clamp(a - c.a, 0.0, 1.0);
	vec3 oc = vec3(0.12, 0.08, 0.05);
	c.rgb = mix(c.rgb, oc, ring);
	c.a = max(c.a, ring * 0.9);
	COLOR = c;
}
