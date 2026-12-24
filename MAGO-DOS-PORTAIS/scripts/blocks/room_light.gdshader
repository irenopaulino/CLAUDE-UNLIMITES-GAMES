shader_type canvas_item;
// O desenho da sala e chapado, sem luz. A luz e macia e vem por cima:
// o mapa da sala (tocha, lua, runa) mais o que muda (jato, lava, tiro, portal).
const int MAX = 8;
uniform sampler2D light_map : filter_linear, repeat_disable;
uniform vec4 spots[MAX];   // x, y, alcance, forca
uniform vec3 tints[MAX];
uniform float tall[MAX];   // quanto a luz se alonga para cima (jato)
uniform int count = 0;

void fragment() {
	vec3 base = texture(TEXTURE, UV).rgb;
	vec2 at = UV / TEXTURE_PIXEL_SIZE;
	vec3 stored = texture(light_map, at / (vec2(textureSize(light_map, 0)) * 4.0)).rgb;
	vec3 light = stored * stored * 4.0;
	for (int i = 0; i < count; i++) {
		vec2 away = (at - spots[i].xy) / spots[i].z;
		away.y /= tall[i];
		float d = clamp(1.0 - length(away), 0.0, 1.0);
		light += tints[i] * (d * d * spots[i].w);
	}
	vec3 lit = base * max(light, vec3(0.0));
	// perto do branco a cor cede devagar, para papel e osso nao estourarem
	lit = mix(lit, 1.0 - exp(-(lit - 0.7) / 0.3) * 0.3, step(0.7, lit));
	COLOR = vec4(lit, 1.0);
}
