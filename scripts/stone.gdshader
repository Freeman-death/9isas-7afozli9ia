shader_type spatial;
uniform vec4 tint : source_color;
uniform bool tiled = false;
varying vec3 w;
varying vec3 orientation;
void vertex(){
	w = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	orientation = abs(MODEL_NORMAL_MATRIX * NORMAL);
}

float grain(vec2 n){
	vec3 p = fract(n.xyx * vec3(.1031,.11369,.13787));
	p += dot(p,p.yzx + 19.19);
	return fract((p.x + p.y) * p.z);
}
float mottling(vec2 uv){
	vec2 p = floor(uv);
	vec2 t = smoothstep(vec2(0.),vec2(1.),fract(uv));
	return mix(mix(grain(p),grain(p+vec2(1,0)),t.x),
		mix(grain(p+vec2(0,1)),grain(p+vec2(1,1)),t.x),t.y);
}
void fragment(){
	vec2 uv = orientation.y > .5 ? w.xz : vec2(orientation.x > .5 ? w.z : w.x,w.y);
	float detail = grain(floor(uv * 30.0)) * .085 + mottling(uv * 2.0)*.12 + mottling(uv*.49)*.11;
	vec2 cell = floor(uv);
	float tile = mod(cell.x + cell.y,2.);
	float glaze = 1.;
	if(tiled){
		vec2 edge = min(fract(uv),1.-fract(uv));
		float seam = min(edge.x,edge.y);
		float width = max(fwidth(seam),.003);
		float bevel = smoothstep(.009-width,.009+width,seam);
		glaze = mix(.60,.80+tile*.19+grain(cell)*.055,bevel);
		glaze += .095*bevel*(1.-smoothstep(.018,.037,seam));
	}
	ALBEDO = tint.rgb * (.835 + detail) * glaze;
	ROUGHNESS = tiled ? .68+grain(cell)*.1 : .91;
	SPECULAR = tiled ? .36 : .20;
}
