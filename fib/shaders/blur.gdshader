shader_type canvas_item;

uniform float blur_amount : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	vec4 base = texture(screen_tex, SCREEN_UV);
	if (blur_amount <= 0.001) {
		COLOR = base;
	} else {
		vec2 px = SCREEN_PIXEL_SIZE * (2.0 + blur_amount * 6.0);
		vec4 acc = base;
		acc += texture(screen_tex, SCREEN_UV + vec2(px.x, 0.0));
		acc += texture(screen_tex, SCREEN_UV - vec2(px.x, 0.0));
		acc += texture(screen_tex, SCREEN_UV + vec2(0.0, px.y));
		acc += texture(screen_tex, SCREEN_UV - vec2(0.0, px.y));
		acc += texture(screen_tex, SCREEN_UV + vec2(px.x, px.y));
		acc += texture(screen_tex, SCREEN_UV - vec2(px.x, px.y));
		acc += texture(screen_tex, SCREEN_UV + vec2(px.x, -px.y));
		acc += texture(screen_tex, SCREEN_UV + vec2(-px.x, px.y));
		acc /= 9.0;
		vec4 col = mix(base, acc, blur_amount);
		col.rgb = mix(col.rgb, vec3(dot(col.rgb, vec3(0.299, 0.587, 0.114))), blur_amount * 0.35);
		COLOR = col;
	}
}