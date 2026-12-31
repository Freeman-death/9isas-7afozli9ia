shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform float instability : hint_range(0., 1.) = 0.0;
uniform float danger : hint_range(0., 1.) = 0.0;
void fragment() {
	vec2 uv = SCREEN_UV;
	float row = floor(uv.y * 68.);
	float seed = fract(sin(row * 34.27 + floor(TIME * 16.)) * 573.38);
	uv.x += step(.84,seed) * (seed - .92) * instability * .42;
	vec3 col = texture(screen,uv).rgb;
	col.r = texture(screen,uv + vec2(.009 * instability,0.)).r;
	col.b = texture(screen,uv - vec2(.009 * instability,0.)).b;
	float edge = smoothstep(.25,.68,length(uv-.5));
	col = mix(col, vec3(.41,.015,.05), danger * edge * (.67 + .18*sin(TIME*10.)));
	col *= 1.0 - .1 * instability * mod(floor(FRAGCOORD.y),2.);
	COLOR = vec4(col, 1.);
}
