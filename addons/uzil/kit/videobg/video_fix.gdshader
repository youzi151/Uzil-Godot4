shader_type canvas_item;
uniform vec4  color_additive = vec4(0.0, 0.0, 0.0, 0.0);

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
  vec4 curr_color = texture(TEXTURE, UV); // Get current pixel color
  if (curr_color.a > 0.0) {
    curr_color = curr_color + color_additive;
  }
  COLOR = curr_color;
}

//void light() {
	// Called for every pixel for every light affecting the material.
	// Uncomment to replace the default light processing function with this one.
//}
