shader_type canvas_item;

uniform float radius = 0.4;
uniform float softness = 0.3;
uniform float strength = 0.1;
uniform float bottom_darkness = 0.9; // tambahan gelap bawah
uniform vec4 color : source_color = vec4(0.0, 0.0, 0.0, 1.0);

void fragment() {
    vec2 center = vec2(0.5);

    // vignette (lingkaran)
    float dist = distance(UV, center);
    float vignette = smoothstep(radius, radius + softness, dist);

    // gradient bawah (UV.y makin besar = makin ke bawah)
    float bottom = UV.y * bottom_darkness;

    // gabungkan
    float final_alpha = vignette * strength + bottom;

    COLOR = vec4(color.rgb, final_alpha);
}