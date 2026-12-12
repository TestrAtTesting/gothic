shader_type canvas_item;

void fragment() {
	float color = 77.0 / 255.0;
	if (COLOR == vec4(color, color, color,1.0)){
		COLOR = vec4(0.0,0.0,0.0,0.0);
	}
}


