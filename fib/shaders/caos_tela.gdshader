shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// Tela de Ciudad Caos: el color va al vèrtex (cada retall té el seu to) i la
// textura de teixit es projecta en triplanar món, com la resta de materials
// de caos_facade. Oneig suau sway_mode 3 (vent de teles del camp) perquè
// tendals, faldons i roba estesa es moguin sense desfer els plecs cuits.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float texture_scale = 2.2;
uniform float roughness = 0.95;
uniform float sway_strength = 0.05;
uniform float sway_speed = 1.42;
uniform int sway_mode = 3;
uniform float sway_length = 3.8;
uniform float sway_flutter = 0.3;
uniform float sway_anchor_y = 0.0;

varying vec3 world_pos;

vec3 _tri(sampler2D tex, vec3 p, vec3 bw) {
	vec3 x = texture(tex, p.zy * texture_scale).rgb;
	vec3 y = texture(tex, p.xz * texture_scale).rgb;
	vec3 z = texture(tex, p.xy * texture_scale).rgb;
	return x * bw.x + y * bw.y + z * bw.z;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (sway_strength > 0.0001 && sway_mode == 3) {
		float weight = clamp((world_pos.y - 0.25) / 2.35, 0.22, 1.15);
		float wc = min(weight, 1.0);
		weight = wc * wc * (3.0 - 2.0 * wc) + max(weight - 1.0, 0.0) * 0.35;
		float ph = world_pos.x * 0.55 + world_pos.z * 0.47 + world_pos.y * 0.38;
		float t = TIME * sway_speed + ph;
		float billow = sin(t) + 0.45 * sin(t * 2.13 + world_pos.x * 1.7 + world_pos.z * 0.9);
		float ripple = cos(t * 0.87 + 1.2 + world_pos.z * 2.3 + world_pos.y * 2.1)
			+ 0.35 * sin(t * 1.9 + world_pos.x * 2.4);
		float lift = sin(t * 1.35 + world_pos.x * 1.8 + world_pos.z * 1.1);
		VERTEX.x += billow * sway_strength * weight;
		VERTEX.z += ripple * sway_strength * 0.85 * weight;
		VERTEX.y += lift * sway_strength * 0.35 * weight;
	}
}

void fragment() {
	vec3 bw = pow(abs(NORMAL), vec3(4.0));
	bw = normalize(bw + vec3(0.0001));
	vec3 tex = _tri(albedo_tex, world_pos, bw);
	ALBEDO = COLOR.rgb * tex;
	ROUGHNESS = roughness;
	SPECULAR = 0.25;
}
