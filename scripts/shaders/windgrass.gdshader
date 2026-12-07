shader_type canvas_item;
uniform sampler2D wind;

vec2 get_noise_loc(vec2 vertex){
	
	vertex.x += TIME * 100.0;
	if(vertex.x > 256.0)
		vertex.x -= floor(vertex.x / 256.0);
	return vertex;
}

void vertex() {
	
	VERTEX.x += (texture(wind, get_noise_loc(VERTEX)).r - 1.0) * 5.0;
	
	
	// Called for every vertex the material is visible on.
}

void fragment() {
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
