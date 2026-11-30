shader_type canvas_item;
uniform float speed = 0.22;
uniform float strength = 0.6;
uniform float width = 70.0;
uniform float phase = 0.0;
varying vec2 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}
void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float p = wp.x * 0.7 + wp.y * 0.5;
	float pos = mod(TIME * speed * 1400.0 + phase * 900.0, 2600.0) - 300.0;
	float d = (p - pos) / width;
	float band = exp(-d * d);
	c.rgb += vec3(1.0, 0.98, 0.9) * band * strength * c.a;
	COLOR = c;
}
