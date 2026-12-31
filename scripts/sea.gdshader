shader_type spatial;
render_mode cull_disabled;
varying vec2 coord;

void vertex() {
	coord = VERTEX.xz;
	VERTEX.y += 0.085 * sin(coord.x * 1.5 + TIME) + 0.045 * cos(coord.y * 2.3 + TIME * 1.5);
}

void fragment() {
	float swell = sin(1.5 * coord.x + TIME + 0.4 * sin(coord.y * 4.0)) + cos(coord.y * 3.2 - TIME);
	float glint = smoothstep(1.75, 1.9, swell);
	ALBEDO = mix(vec3(0.012, 0.29, 0.31), vec3(0.12, 0.59, 0.57), swell * .22 + .5) + glint * 0.38;
	ROUGHNESS = 0.35;
}
