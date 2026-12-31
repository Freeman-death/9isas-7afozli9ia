shader_type spatial;
uniform vec4 tint : source_color;
uniform bool tiled = false;
varying vec3 w;
void vertex(){
	w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}
float grain(vec2 n){
	vec3 p = fract(n.xyx * vec3(.1031,.11369,.13787));
	p += dot(p,p.yzx + 19.19);
	return fract((p.x + p.y) * p.z);
}
void fragment(){
	vec2 uv = w.xz + w.y * vec2(.37,1.0);
	float detail = grain(floor(uv * 22.0)) * .12 + grain(floor(uv * 3.0)) * .08;
	vec2 cell = floor(uv);
	float tile = mod(cell.x + cell.y,2.);
	ALBEDO = tint.rgb * (0.90 + detail) * (tiled ? .82 + tile * .18 : 1.0);
	ROUGHNESS = .92;
}
