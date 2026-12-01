shader_type canvas_item;

uniform float radius : hint_range(0.0, 0.5) = 0.425;
uniform float softness : hint_range(0.0, 0.1) = 0.01;

void fragment() {
    float dist = distance(UV, vec2(0.5));
    float alpha = 1.0 - smoothstep(radius - softness, radius, dist);
    vec4 tex_color = texture(TEXTURE, UV);
    COLOR = vec4(tex_color.rgb, tex_color.a * alpha);
}
