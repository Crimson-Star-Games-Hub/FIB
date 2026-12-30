shader_type canvas_item;
render_mode blend_mix, unshaded;
// Gra de pel·lícula molt subtil per sobre de la imatge 3D. No llegeix la
// pantalla: només pinta soroll translúcid, així no afegeix una còpia de framebuffer.

uniform float strength : hint_range(0.0, 0.12) = 0.016;
uniform float scale = 1.6;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 p = floor(UV * vec2(1920.0, 1080.0) * scale);
	float n = hash(p + fract(TIME) * 97.0);
	vec3 tint = mix(vec3(0.65), vec3(1.0), n);
	COLOR = vec4(tint, strength * (0.35 + n * 0.65));
}
