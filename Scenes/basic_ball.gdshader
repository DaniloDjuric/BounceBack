shader_type canvas_item;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	if(COLOR.a > 0.0){
		COLOR = vec4(UV, cos(TIME), 0.3);
	}
}