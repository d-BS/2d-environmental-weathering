shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform float bloom_spread = 1;
uniform float bloom_intensity = 2;

const float quantization_amt = 16.0;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	
	ivec2 size = textureSize(screen_texture, 0);

    float uv_x = SCREEN_UV.x * float(size.x);
    float uv_y = SCREEN_UV.y * float(size.y);

    vec4 sum = vec4(0.0);
    for (int n = 0; n < 9; ++n) {
        uv_y = (SCREEN_UV.y * float(size.y)) + float(bloom_spread * float(n - 4));
        vec4 h_sum = vec4(0.0);
        h_sum += texelFetch(screen_texture, ivec2(int(uv_x) - int(4.0 * bloom_spread), int(uv_y)), 0);
        h_sum += texelFetch(screen_texture, ivec2(int(uv_x) - int(3.0 * bloom_spread), int(uv_y)), 0);
        h_sum += texelFetch(screen_texture, ivec2(int(uv_x) - int(2.0 * bloom_spread), int(uv_y)), 0);
        h_sum += texelFetch(screen_texture, ivec2(int(uv_x) - int(bloom_spread), int(uv_y)), 0);
        h_sum += texelFetch(screen_texture, ivec2(int(uv_x), int(uv_y)), 0);
        h_sum += texelFetch(screen_texture, ivec2(int(uv_x) + int(bloom_spread), int(uv_y)), 0);
        h_sum += texelFetch(screen_texture, ivec2(int(uv_x) + int(2.0 * bloom_spread), int(uv_y)), 0);
        h_sum += texelFetch(screen_texture, ivec2(int(uv_x) + int(3.0 * bloom_spread), int(uv_y)), 0);
        h_sum += texelFetch(screen_texture, ivec2(int(uv_x) + int(4.0 * bloom_spread), int(uv_y)), 0);
        sum += h_sum / 9.0;
    }
	
	
	
	// Called for every pixel the material is visible on.
	vec3 screen_color = texture(screen_texture, UV).rgb + ((sum / 9.0) * bloom_intensity).rgb;
	
	vec3 quantized_color = floor(screen_color * quantization_amt) / quantization_amt;
	
	
	COLOR = vec4(quantized_color, 1);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
