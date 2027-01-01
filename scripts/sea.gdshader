shader_type spatial;
render_mode cull_disabled;
varying vec2 coord;

void vertex() {
	coord = VERTEX.xz;
	VERTEX.y += 0.085 * sin(coord.x * 1.5 + TIME) + 0.045 * cos(coord.y * 2.3 + TIME * 1.5);
}

void fragment() {
	vec2 p = coord + vec2(.28, .12)*TIME;
	float cross_ripple = sin(p.x * 1.7 + cos(p.y*.73 + TIME*.64)*1.7);
	float swell = sin(p.y * 3.8 + cross_ripple*1.8) + cos(p.x*2.4 - TIME*1.37 + sin(p.y*2.1));
	float glint = smoothstep(1.84, 1.98, swell);
	float fresnel = pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
	vec3 water = mix(vec3(.01,.16,.23),vec3(.03,.45,.41),swell*.15+cross_ripple*.18+.5);
	ALBEDO = mix(water,vec3(.14,.44,.57),fresnel) + glint*.27;
	ROUGHNESS = .30;
	SPECULAR = .36;
}
