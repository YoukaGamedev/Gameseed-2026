shader_type canvas_item;

// ini pengganti SCREEN_TEXTURE lama
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

uniform float contrast : hint_range(0.5, 2.0) = 1.15;
uniform float brightness : hint_range(0.5, 2.0) = 1.0;

void fragment() {
	vec4 screen_color = texture(screen_texture, SCREEN_UV);

	// brightness
	screen_color.rgb *= brightness;

	// contrast (bright brighter, dark darker)
	screen_color.rgb = (screen_color.rgb - 0.5) * contrast + 0.5;

	COLOR = screen_color;
}